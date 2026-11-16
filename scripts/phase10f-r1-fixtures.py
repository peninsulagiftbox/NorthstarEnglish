#!/usr/bin/env python3
"""Build local_test_only variants of the two original teaching bundles."""
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
import shutil
import sys


def save(destination, content, manifest):
    payload = json.dumps(content, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode()
    digest = sha256(payload).hexdigest()
    manifest.update(rawSha256=digest, contentSha256=digest)
    (destination / "package.json").write_bytes(payload)
    (destination / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False))


def generate(source, destination):
    shutil.copytree(source / "a", destination / "a")
    a = json.loads((destination / "a/package.json").read_text())
    assert a["knowledge"][0]["conceptId"] == "sample-beside-location"

    b1 = destination / "b"
    shutil.copytree(source / "b", b1)
    content = json.loads((b1 / "package.json").read_text())
    manifest = json.loads((b1 / "manifest.json").read_text())
    beside = next(k for k in content["knowledge"] if k["conceptId"] == a["knowledge"][0]["conceptId"])
    narrative = next(k for k in content["knowledge"] if k["conceptId"] == "original-narrative-evidence")
    assert beside["senseKey"] == a["knowledge"][0]["senseKey"]

    model_set = content["exerciseSets"][0]
    template = next(q for q in content["exercises"] if q["id"] == model_set["exerciseIds"][0])
    version = content["version"]["id"]
    transfer = dict(model_set, id=version + "-transfer", purpose="transfer", exerciseIds=[],
                    contextGroupId="riverside-navigation")
    for number, (prompt, answer, distractor, occurrence) in enumerate([
        ("A guide says, 'Wait beside the footbridge.' Where should you stand?",
         "Next to the footbridge", "Far down the path", beside),
        ("Which observation supports the claim that the path is narrow beside the river?",
         "The pupils step aside for a cyclist", "The class writes in notebooks", narrative),
    ], 1):
        eid = f"{version}-transfer-{number}"
        question = dict(template, id=eid, prompt=prompt, sentenceIds=[occurrence["sentenceId"]],
                        occurrenceIds=[occurrence["occurrenceId"]],
                        options=[dict(id=eid + "-a", text=answer), dict(id=eid + "-b", text=distractor)],
                        answerKey=eid + "-a", explanation="原创隔离验收题。")
        content["exercises"].append(question)
        transfer["exerciseIds"].append(eid)
    content["exerciseSets"].append(transfer)
    task = dict(taskId="plan-b-transfer", versionId=version, kind="exercise_set",
                title="河边路线指引迁移", evidenceRule="all_exercises_submitted", setId=transfer["id"],
                assessmentPurpose="transfer", contextGroupId="riverside-navigation",
                scenarioKey="following-river-footpath-directions")
    content["learningTasks"].append(task)
    plan = content["learningPlan"]
    plan["steps"].append(dict(plan["steps"][0], stepId="transfer-practice", required=True,
                              recommended=False, taskRefs=[task["taskId"]]))
    save(b1, content, manifest)

    b2 = destination / "b2"
    for file in b1.rglob("*"):
        if file.is_file() and file.name not in {"package.json", "manifest.json"}:
            target = b2 / str(file.relative_to(b1)).replace("teaching-b-v1", "teaching-b-v2")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(file, target)
    content = json.loads(json.dumps(deepcopy(content)).replace("teaching-b-v1", "teaching-b-v2")
                         .replace("plan-b", "plan-b-v2"))
    manifest = json.loads(json.dumps(manifest).replace("teaching-b-v1", "teaching-b-v2"))
    content["version"]["number"] = 2
    content["learningPlan"]["planVersion"] = 2
    # V2 deliberately requires a different set of steps.
    content["learningPlan"]["steps"][-1]["required"] = False
    save(b2, content, manifest)


if __name__ == "__main__":
    generate(Path(sys.argv[1]), Path(sys.argv[2]))
