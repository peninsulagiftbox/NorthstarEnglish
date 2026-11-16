#!/usr/bin/env python3
"""Run the isolated cross-course and V1/V2 Playwright campaign."""
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import uuid

import phase10f as campaign
from phase10f_runtime import cli, services

ROOT = campaign.r.ROOT
OUT = campaign.r.OUT


def command(env, name, argv):
    result = subprocess.run(argv, cwd=ROOT, env=env, capture_output=True, timeout=150)
    (OUT / (name + ".log")).write_bytes(result.stdout + b"\n" + result.stderr)
    with (OUT / "r1-e2e-commands.jsonl").open("a") as log:
        log.write(json.dumps(dict(command=argv, exitCode=result.returncode)) + "\n")
    result.check_returncode()
    return result.stdout.decode()


def publish(env, bundles, name, old):
    bundle = str(bundles / name)
    program = [sys.executable, "scripts/northstar-content.py"]
    plan = command(env, name + "-dry-run", program + ["dry-run", bundle])
    path = bundles / (name + "-plan.json")
    path.write_text(plan)
    plan_hash = json.loads(plan.splitlines()[-1])["planHash"]
    for operation in ("apply", "idempotent"):
        command(env, name + "-" + operation, program + ["apply", bundle, str(path), plan_hash])
    raw = command(env, name + "-publish", program + [
        "publish", bundle, str(uuid.uuid4()), old, "synthetic-10f-r1-NOT-human-review"])
    assert json.loads(raw.splitlines()[-1])["code"] == "PUBLISHED"


def browser(env, stage, base, engine):
    command_line = [item.replace("--session=phase10f", "--session=phase10f-r1-" + engine) for item in cli()]
    try:
        command(env, stage + "-open", command_line + ["open", base + "/courses", "--browser=" + engine])
        command(env, stage + "-snapshot", command_line + ["snapshot"])
        code = (ROOT / "scripts/phase10f-r1-browser.js").read_text().replace("R1_STAGE", stage)
        raw = command(env, stage + "-browser", command_line + ["run-code", code])
        result = json.loads(raw.split("### Result\n", 1)[1].split("\n###", 1)[0])
        assert result["passed"] is True
        (OUT / (stage + "-browser.json")).write_text(json.dumps(result, ensure_ascii=False, indent=2))
        return result
    finally:
        command(env, stage + "-close", command_line + ["close"])


def run(label, role, input_bundles, engine):
    campaign.isolated.LABEL = label
    global OUT
    OUT = campaign.r.OUT = OUT / role
    OUT.mkdir(parents=True, exist_ok=False)
    identity = campaign.isolated.prepare(role)
    env = campaign.target(role)
    for var in ("API_PORT", "WEB_PORT"):
        with socket.socket() as port:
            port.bind(("127.0.0.1", 0))
            env[var] = str(port.getsockname()[1])
    runtime = ROOT / "apps/api/target"
    java = env["JAVA_HOME"] + "/bin/java"
    cp = str(runtime / "classes") + os.pathsep + (runtime / "import-classpath.txt").read_text().strip()
    clock = campaign.r.STATE / role / "clock.txt"
    clock.parent.mkdir(parents=True, exist_ok=True)
    env["NORTHSTAR_R1_TEST_CLOCK"] = str(clock)
    bundles = clock.parent / "bundles"
    (ROOT / "output/playwright/phase10f").mkdir(parents=True, exist_ok=True)
    command(env, "r1-fixtures", [sys.executable, "scripts/phase10f-r1-fixtures.py", input_bundles, str(bundles)])
    command(env, "r1-e2e-migrate", [java, "-cp", cp, "scripts/phase10e/Migrate.java"])
    campaign.isolated.grant(role)
    shutil.copytree(ROOT / "content", env["NORTHSTAR_CONTENT_ROOT"], dirs_exist_ok=True)
    command(env, "r1-e2e-seed", [java, "-jar", str(runtime / "northstar-api-0.1.0-SNAPSHOT.jar"),
        "--spring.main.web-application-type=none", "--northstar.initialize-content=true",
        "--northstar.content-root=" + env["NORTHSTAR_CONTENT_ROOT"],
        "--northstar.recording-root=" + env["NORTHSTAR_RECORDING_ROOT"]])
    command(env, "r1-e2e-web-build", ["npm", "run", "build"])
    publish(env, bundles, "a", "null")
    publish(env, bundles, "b", "null")
    app = [java, "-cp", str(runtime / "test-classes") + os.pathsep + cp,
           "local.northstar.teaching.IsolatedTeachingServer"]
    clock.write_text("2026-11-13T00:00:00Z\n")
    with services(env, web=True, label="r1-e2e", api_command=app) as base:
        baseline = browser(env, "baseline", base, engine)
        assert baseline["report"]["asOf"] == "2026-11-13T00:00:00Z"
        clock.write_text("2026-11-14T00:00:00Z\n")
        transfer = browser(env, "transfer", base, engine)
        assert transfer["report"]["asOf"] == "2026-11-14T00:00:00Z"
        publish(env, bundles, "b2", "teaching-b-v1")
    with services(env, web=True, label="r1-e2e-restart", api_command=app) as base:
        coexist = browser(env, "coexist", base, engine)
        assert coexist["old"] == transfer["instance"], "old selection, tasks, and progress drifted"
        assert coexist["oldReport"]["transfer"] == transfer["report"]["transfer"], "old report drifted"
        assert coexist["checkpoint"] == transfer["checkpoint"], "old audio checkpoint drifted"
        assert [rev["id"] for rev in coexist["writing"]["revisions"]] == [transfer["revision"]]
        assert coexist["newWriting"]["revisions"] == []
    (OUT / "r1-e2e-result.json").write_text(json.dumps(dict(passed=True, engine=engine, database=identity), indent=2))


if __name__ == "__main__":
    run(*sys.argv[1:])
