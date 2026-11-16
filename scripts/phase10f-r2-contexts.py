#!/usr/bin/env python3
"""Run F02 context and review-source checks on an identified synthetic A/B workspace."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import runpy
import shutil
import socket
from urllib.error import HTTPError
from urllib.request import Request, urlopen
from uuid import UUID, uuid4

import phase10f as f
from phase10f_runtime import services

ROLE = "r2-audio"
SCHEMA = "northstar_phase01_test"
ROOT = f.r.ROOT


def variant(bundles, number, group, two_concepts):
    old_version = "teaching-b-v2"
    version = f"teaching-b-v{number}"
    old_plan, plan = "plan-b-v2", f"plan-b-v{number}"
    source, target = bundles / "b2", bundles / f"b{number}"
    for file in source.rglob("*"):
        if file.is_file() and file.name not in {"package.json", "manifest.json"}:
            out = target / str(file.relative_to(source)).replace(old_version, version)
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(file, out)
    content = json.loads((source/"package.json").read_text().replace(old_version, version).replace(old_plan, plan))
    manifest = json.loads((source/"manifest.json").read_text().replace(old_version, version))
    content["version"]["number"] = content["learningPlan"]["planVersion"] = number
    for task in content["learningTasks"]:
        if task.get("assessmentPurpose") == "transfer":
            task["contextGroupId"] = group
            task["scenarioKey"] = f"qa-route-{number}"
    for item in content["exerciseSets"]:
        if item["purpose"] == "transfer":
            item["contextGroupId"] = group
    for exercise in content["exercises"]:
        if exercise["id"] == version + "-transfer-1":
            exercise["prompt"] = {
                3: "The map says to stand beside the gate. Where is the meeting point?",
                4: "The group waited beside a sign. Which location was supported by the route note?",
            }[number]
            exercise["options"][0]["text"] = "Near the marker mentioned in the instruction"
            exercise["options"][1]["text"] = "At the other end of the path"
            if two_concepts:
                exercise["occurrenceIds"].append(version + "-narrative")
        if exercise["id"] == version + "-transfer-2":
            exercise["prompt"] = f"Which part of the original route description supports the observation in case {number}?"
    runpy.run_path(str(ROOT/"scripts/phase10f-r1-fixtures.py"))["save"](target, content, manifest)


def run():
    identity = f.isolated.verify(ROLE)
    env = f.target(ROLE)
    runtime = ROOT/"apps/api/target"
    clock = f.r.STATE/ROLE/"clock.txt"
    assert clock.read_text().strip() == "2026-11-14T00:00:00Z"
    env["NORTHSTAR_R1_TEST_CLOCK"] = str(clock)
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        env["API_PORT"] = str(listener.getsockname()[1])
    command = [str(Path(env["JAVA_HOME"])/"bin/java"), "-cp", os.pathsep.join((
        str(runtime/"test-classes"), str(runtime/"classes"), (runtime/"import-classpath.txt").read_text().strip())),
        "local.northstar.teaching.IsolatedTeachingServer"]
    e2e = runpy.run_path(str(ROOT/"scripts/phase10f-r1-e2e.py"))
    publish = e2e["publish"]
    out = f.r.OUT/"r2-contexts"
    out.mkdir(exist_ok=False)
    publish.__globals__["OUT"] = out
    bundles = clock.parent/"bundles"
    variant(bundles, 3, "repair-room", False)
    variant(bundles, 4, "outdoor-route", True)
    trail = []
    result = dict(database=identity, http=trail)

    def query(statement):
        return f.isolated.sql(ROLE, statement, schema=SCHEMA).decode().splitlines()

    with services(env, label="r2-contexts", api_command=command) as base:
        def request(path, body=None, expected=200):
            headers = {"Origin":"http://127.0.0.1:" + env["WEB_PORT"],
                       "X-Northstar-Request":"local-workspace","Content-Type":"application/json"}
            method = "GET" if body is None else "POST"
            try:
                response = urlopen(Request(base + "/api/v1/" + path, headers=headers,
                    data=None if body is None else json.dumps(body).encode()), timeout=25)
            except HTTPError as error:
                response = error
            with response:
                raw = response.read()
                payload = json.loads(raw) if raw else None
                trail.append(dict(method=method, path=path, body=body, status=response.status, result=payload))
                assert response.status == expected, (path, response.status, payload)
                return payload

        def submit(number):
            plan = "plan-b" if number == 1 else f"plan-b-v{number}"
            task = plan + "-transfer"
            instance = request("teaching/instances", dict(planId=plan, eventId=str(uuid4()), selectedTaskIds=[task]))
            session = request("teaching/assessments", dict(instanceId=instance["id"], taskId=task, eventId=str(uuid4())))
            answers = {q["id"]: q["options"][index == 0]["id"] for index, q in enumerate(session["questions"])}
            submitted = request(f"teaching/assessments/{session['id']}/submissions",
                                dict(eventId=str(uuid4()), answers=answers))
            run_id = str(submitted["runId"])
            assert str(UUID(run_id)) == run_id
            scope = f"?lessonId=teaching-b&versionId=teaching-b-v{number}"
            report = request("teaching/reports" + scope)
            contexts = request("teaching/evidence" + scope)
            attempts = query(f"""SELECT a.id,a.correct,a.version_id,a.sentence_id,a.exercise_id
                  FROM quiz_run_item i JOIN exercise_attempt a ON a.id=i.attempt_id
                  WHERE i.run_id='{run_id}' ORDER BY i.ordinal""")
            return dict(instance=instance["id"], attempts=attempts, report=report, contexts=contexts)

        result["v1"] = submit(1)
        queue = request("concept-reviews/due?all=true&limit=100")["items"]
        card = next(item for item in queue if item["conceptId"] == "sample-beside-location")
        card_id = card["id"]
        source_path = f"concept-reviews/{card_id}/sources"
        old_sources = request(source_path)["items"]
        assert any(source["versionId"] == "teaching-b-v1" for source in old_sources)
        publish(env, bundles, "b2", "teaching-b-v1")
        result["v2"] = submit(2)
        sources = request(source_path)["items"]
        assert {source["versionId"] for source in sources} >= {"teaching-b-v1", "teaching-b-v2"}
        assert all(source in sources for source in old_sources)
        after_card = request(f"concept-reviews/{card_id}")
        for field in ("reps", "dueAt", "rowVersion"):
            assert card[field] == after_card[field]
        publish(env, bundles, "b3", "teaching-b-v2")
        result["sameContext"] = same = submit(3)
        assert same["report"]["transfer"]["denominator"] == 0
        assert any(item["reason"] == "same_context_or_scenario" for item in same["report"]["transfer"]["exclusions"])
        publish(env, bundles, "b4", "teaching-b-v3")
        result["multiConcept"] = multi = submit(4)
        assert multi["report"]["transfer"]["denominator"] == 1
        evidence_id = multi["report"]["transfer"]["evidenceIds"][0]
        assert str(UUID(evidence_id)) == evidence_id
        concepts = query(f"SELECT DISTINCT concept_id FROM attempt_knowledge WHERE attempt_id='{evidence_id}' ORDER BY 1")
        assert concepts == ["original-narrative-evidence", "sample-beside-location"]
        before_rating = request("teaching/reports")["transfer"]
        body = dict(eventId=str(uuid4()), rowVersion=after_card["rowVersion"], rating="good", answerRevealed=True,
                    clientOccurredAt=datetime.now(timezone.utc).isoformat().replace("+00:00","Z"))
        request(f"concept-reviews/{card_id}/results", body)
        request(f"concept-reviews/{card_id}/results", dict(body, eventId=str(uuid4())), expected=409)
        assert request("teaching/reports")["transfer"] == before_rating
        result.update(passed=True, oldSources=old_sources, sources=sources, concepts=concepts, ratingObjectiveUnchanged=True)
    (out/"result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2)+"\n")


if __name__ == "__main__":
    run()
