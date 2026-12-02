#!/usr/bin/env python3
"""Replay independent delayed submissions from the same synthetic baseline snapshot."""
from datetime import datetime, timedelta, timezone
import json
import os
from pathlib import Path
import shutil
import socket
from urllib.request import Request, urlopen
from uuid import uuid4

import phase10f as f
from phase10f_runtime import services

SOURCE = "r2-chrome"
SCHEMA = "northstar_phase01_test"
SCOPE = "?lessonId=teaching-a&versionId=teaching-a-v1"
BASELINE = datetime(2026, 11, 13, tzinfo=timezone.utc)


def run(hours, snapshot, expected_window):
    role = f"r2-window-{hours}h"
    identity = f.isolated.prepare(role)
    try:
        f.isolated.sql(role, snapshot.decode(), schema=SCHEMA)
        f.isolated.grant(role)
        env = f.target(role)
        shutil.copytree(f.target(SOURCE)["NORTHSTAR_CONTENT_ROOT"], env["NORTHSTAR_CONTENT_ROOT"],
                        dirs_exist_ok=True)
        with socket.socket() as port:
            port.bind(("127.0.0.1", 0))
            env["API_PORT"] = str(port.getsockname()[1])
        runtime = f.r.ROOT / "apps/api/target"
        clock = f.r.STATE / f"clock-{role}.txt"
        instant = (BASELINE + timedelta(hours=hours)).isoformat().replace("+00:00", "Z")
        clock.write_text(instant + "\n")
        env["NORTHSTAR_R1_TEST_CLOCK"] = str(clock)
        classpath = os.pathsep.join((str(runtime/"test-classes"), str(runtime/"classes"),
                                    (runtime/"import-classpath.txt").read_text().strip()))
        command = [str(Path(env["JAVA_HOME"])/"bin/java"), "-cp", classpath,
                   "local.northstar.teaching.IsolatedTeachingServer"]
        trail = []

        def request(base, path, body=None):
            headers = {"Origin":"http://127.0.0.1:" + env["WEB_PORT"],
                       "X-Northstar-Request":"local-workspace","Content-Type":"application/json"}
            data = None if body is None else json.dumps(body).encode()
            with urlopen(Request(base + "/api/v1/teaching/" + path, data=data, headers=headers),
                         timeout=15) as response:
                result = json.load(response)
                trail.append(dict(method="GET" if body is None else "POST", path=path, body=body,
                                  status=response.status, result=result))
                return result

        with services(env, label=role, api_command=command) as base:
            before = request(base, "reports" + SCOPE)
            assert before["asOf"] == instant
            assert before["immediate"]["denominator"] == 5
            expected_before = "notDue" if hours < 24 else "missing"
            if hours < 24 or hours > 72:
                assert before["retention"]["24_72h"][expected_before] == 5
            plan = request(base, "plans" + SCOPE)
            instance = plan["instances"][0]["id"]
            session = request(base, "assessments", dict(
                instanceId=instance, taskId="plan-a-delayed", eventId=str(uuid4())))
            answers = {q["id"]: q["options"][0]["id"] for q in session["questions"]}
            submit_path = "assessments/" + session["id"] + "/submissions"
            body = dict(eventId=str(uuid4()), answers=answers)
            submission = request(base, submit_path, body)
            assert request(base, submit_path, body) == submission
            after = request(base, "reports" + SCOPE)
            contexts = request(base, "evidence" + SCOPE + "&limit=100")
            delayed = [row for row in contexts if row["purpose"] == "delayed"]
            baselines = {row["id"]: row for row in contexts if row["purpose"] == "immediate"}
            eligible_ids = {row["id"] for row in delayed if row["baselineAttemptId"] in baselines}
            assert eligible_ids and all(row["measuredAt"].startswith(instant.removesuffix("Z")) for row in delayed)
            for window, metric in after["retention"].items():
                expected = eligible_ids if window == expected_window else set()
                assert set(metric["evidenceIds"]) == expected
                assert metric["denominator"] == len(expected)
            if expected_window is None:
                assert {row["evidenceId"] for row in after["retention"]["24_72h"]["exclusions"]
                        if row["reason"] == "not_due" and row["delaySeconds"] == hours*3600} == eligible_ids
        with services(env, label=role + "-restart", api_command=command) as base:
            assert request(base, "reports" + SCOPE) == after
        output = dict(passed=True, hours=hours, expectedWindow=expected_window, database=identity,
                      planInstanceId=instance, qualifiedBaselineLinks=len(eligible_ids), http=trail)
        (f.r.OUT / f"{role}.json").write_text(json.dumps(output, ensure_ascii=False, indent=2) + "\n")
    finally:
        f.isolated.docker("stop", f.isolated.verify(role)["container"])


if __name__ == "__main__":
    source = f.isolated.verify(SOURCE)
    dump = f.isolated.docker("exec", source["container"], "sh", "-c",
        'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --skip-add-drop-table '
        '--no-tablespaces --set-gtid-purged=OFF --ignore-table="$1.project_identity" "$1"', "dump", SCHEMA)
    for hours, window in [(23, None), (24, "24_72h"), (72, "24_72h"), (168, "day7")]:
        run(hours, dump, window)
