#!/usr/bin/env python3
"""Exercise assessment replay and exposure rules over HTTP on the completed R1 fixture."""
import json
import os
from pathlib import Path
import socket
import sys
from urllib.request import Request, urlopen
from uuid import uuid4

import phase10f as campaign
from phase10f_runtime import services


def run(label, role):
    campaign.isolated.LABEL = label
    env = campaign.target(role)
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        env["API_PORT"] = str(listener.getsockname()[1])
    clock = campaign.r.STATE / role / "clock.txt"
    env["NORTHSTAR_R1_TEST_CLOCK"] = str(clock)
    target = campaign.r.ROOT / "apps/api/target"
    cp = os.pathsep.join((str(target / "test-classes"), str(target / "classes"),
                         (target / "import-classpath.txt").read_text().strip()))
    app = [env["JAVA_HOME"] + "/bin/java", "-cp", cp, "local.northstar.teaching.IsolatedTeachingServer"]
    scope = "?lessonId=teaching-b&versionId=teaching-b-v2"
    schema = env["DB_NAME"]
    identity = campaign.isolated.verify(role)

    with services(env, label="r1-negative", api_command=app) as base:
        def request(path, body=None):
            data = json.dumps(body).encode() if body is not None else None
            headers = {"Origin": "http://127.0.0.1:" + env["WEB_PORT"],
                       "X-Northstar-Request": "local-workspace", "Content-Type": "application/json"}
            with urlopen(Request(base + "/api/v1/teaching/" + path, data=data, headers=headers), timeout=15) as response:
                return json.load(response)

        plan = request("instances", dict(eventId=str(uuid4()), planId="plan-b-v2",
                                        selectedTaskIds=["plan-b-v2-transfer"]))

        def session(task):
            value = request("assessments", dict(eventId=str(uuid4()), instanceId=plan["id"], taskId=task))
            assert all("answerKey" not in question for question in value["questions"])
            answers = {q["id"]: q["options"][0]["id"] for q in value["questions"]}
            return "assessments/" + value["id"] + "/submissions", dict(eventId=str(uuid4()), answers=answers)

        def report():
            return request("reports" + scope)

        repeated_path, repeated_body = session("plan-b-v2-transfer")
        submission = request(repeated_path, repeated_body)
        repeated = report()["transfer"]
        assert repeated["denominator"] == 0 and repeated["exclusionCount"] == 2
        assert {ex["reason"] for ex in repeated["exclusions"]} == {"repeated_exercise"}
        before = report()["practice"]
        assert request(repeated_path, repeated_body) == submission
        assert report()["practice"] == before and report()["transfer"] == repeated

        path, body = session("plan-b-v2-transfer")
        request(path, body)
        exposed = report()["transfer"]
        assert exposed["denominator"] == 0 and exposed["exclusionCount"] == 4
        assert sum(ex["reason"] == "exposed_or_prompted" for ex in exposed["exclusions"]) == 2
        sources = request("evidence" + scope)
        assert sum(row["answerObserved"] is True for row in sources) == 2

        # The app currently has no assessment hint UI. Exercise the trusted persisted observation.
        campaign.isolated.sql(role, """
            INSERT INTO assessment_observation(id,version_id,exercise_id,kind)
            VALUES (UUID(),'teaching-b-v2','teaching-b-v2-q2','hint')
            """, schema=schema)
        path, body = session("plan-b-v2-quiz")
        request(path, body)
        hinted = report()["immediate"]
        assert hinted["denominator"] == 0 and hinted["exclusionCount"] == 12
        assert all(ex["reason"] == "exposed_or_prompted" for ex in hinted["exclusions"])
        hints = [row for row in request("evidence" + scope) if row["purpose"] == "immediate"]
        assert all(row["hintUsed"] is True for row in hints)
        result = dict(passed=True, database=identity, version="teaching-b-v2",
                      repeated=repeated, replayIdempotent=True, exposed=exposed, hinted=hinted,
                      hintSource="synthetic SQL observation, real submission and report",
                      sourceContexts=request("evidence" + scope))
    (campaign.r.OUT / "r1-negative-result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    run(*sys.argv[1:])
