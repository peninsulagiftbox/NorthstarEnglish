#!/usr/bin/env python3
"""Measure real report requests on a fresh, UUID-verified, synthetic database."""
import json
import os
from pathlib import Path
import shutil
import socket
import statistics
import subprocess
import sys
import time
from urllib.request import urlopen

import phase10f as campaign
from phase10f_runtime import services

SIZES = (100, 1_000, 10_000, 100_000)
ROOT = campaign.r.ROOT


def seed_rows(role, schema, start, end):
    def select(prefix):
        return f"CONCAT('{prefix}',LPAD(n,34,'0'))"
    attempt, event = select("a-"), select("e-")
    digits = " UNION ALL ".join(f"SELECT {n} AS d" for n in range(10))
    with_digits = "WITH digit AS (" + digits + """), ids AS (
      SELECT a.d+10*b.d+100*c.d+1000*d.d+10000*e.d+1 AS n
      FROM digit a CROSS JOIN digit b CROSS JOIN digit c CROSS JOIN digit d CROSS JOIN digit e
    ), batch AS (SELECT n FROM ids WHERE n > %d AND n <= %d)
    """ % (start, end)
    sql = f"""
    INSERT INTO command_receipt(event_id,payload_hash,response_json)
      {with_digits} SELECT {event}, REPEAT('0',64), JSON_OBJECT() FROM batch;
    INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,exercise_id,raw_text,
        correct,answer_exposed,algorithm_version,result_json,client_occurred_at)
      {with_digits} SELECT {attempt},{event},x.lesson_id,x.version_id,x.sentence_id,x.id,'synthetic',
      MOD(n,2)=0,FALSE,'english_token_v1',JSON_OBJECT(),'2026-01-01T00:00:00Z'
      FROM batch CROSS JOIN (SELECT * FROM exercise WHERE kind='dictation' ORDER BY id LIMIT 1) x;
    INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,exposure,
        text_observed,answer_observed,hint_used,first_independent,policy_version,measured_at)
      {with_digits} SELECT {attempt},'immediate','synthetic','capacity',
      IF(MOD(n,5)=0,'unknown','confirmed'),FALSE,FALSE,FALSE,TRUE,'local_evidence_v1','2026-01-01'
      FROM batch;
    """
    campaign.isolated.sql(role, sql, schema=schema)


def report(base, path):
    started = time.perf_counter()
    with urlopen(base + "/api/v1/teaching/" + path, timeout=15) as response:
        result = json.load(response)
    return result, round((time.perf_counter() - started) * 1000, 3)


def measure(base, count):
    result, warm = report(base, "reports")
    expected = count - count // 5
    immediate = result["immediate"]
    assert immediate["denominator"] == expected
    assert immediate["numerator"] == count // 2 - count // 10
    assert immediate["exclusionCount"] == count // 5
    assert all(window["missing"] == expected for window in result["retention"].values())
    details, _ = report(base, "evidence?limit=100")
    assert len(details) == 100
    samples = sorted(report(base, "reports")[1] for _ in range(30))
    return dict(rows=count, warmMs=warm, samplesMs=samples, p50Ms=statistics.median(samples),
                p95Ms=samples[28], maxMs=samples[-1], immediate=immediate,
                retention=result["retention"], transfer=result["transfer"])


if __name__ == "__main__":
    label, role = sys.argv[1:]
    campaign.isolated.LABEL = label
    identity = campaign.isolated.prepare(role)
    env = campaign.target(role)
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        env["API_PORT"] = str(listener.getsockname()[1])
    env["JAVA_TOOL_OPTIONS"] = "-Xms64m -Xmx384m -Xlog:gc"
    schema = env["DB_NAME"]
    audit = campaign.r.OUT
    audit.mkdir(parents=True, exist_ok=True)
    runtime = ROOT / "apps/api/target"
    java = env["JAVA_HOME"] + "/bin/java"
    cp = str(runtime / "classes") + os.pathsep + (runtime / "import-classpath.txt").read_text().strip()
    def run(name, argv):
        with (audit / (role + "-" + name + ".log")).open("wb") as log:
            result = subprocess.run(argv, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
        print(json.dumps(dict(command=argv, exitCode=result.returncode)), flush=True)
        result.check_returncode()

    run("migrate", [java, "-cp", cp, str(ROOT / "scripts/phase10e/Migrate.java")])
    campaign.isolated.grant(role)
    shutil.copytree(ROOT / "content", env["NORTHSTAR_CONTENT_ROOT"], dirs_exist_ok=True)
    for asset in (campaign.original / "content/demo-01").glob("*/audio/*.mp3"):
        target = Path(env["NORTHSTAR_CONTENT_ROOT"]) / asset.relative_to(campaign.original / "content")
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(asset, target)
    jar = Path(sys.argv[0]).resolve().parent.parent / "apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar"
    jar = Path(os.environ.get("NORTHSTAR_R1_BENCHMARK_JAR", str(jar)))
    run("seed", [java, "-jar", str(jar),
                 "--spring.main.web-application-type=none", "--northstar.initialize-content=true",
                 "--northstar.content-root=" + env["NORTHSTAR_CONTENT_ROOT"],
                 "--northstar.recording-root=" + env["NORTHSTAR_RECORDING_ROOT"]])
    history = campaign.isolated.sql(role, """SELECT installed_rank,version,description,type,script,checksum,
        installed_on,success FROM flyway_schema_history ORDER BY installed_rank""", schema=schema)
    (audit / (role + "-history.tsv")).write_bytes(history)
    previous = 0
    with services(env, label=role, jar=jar) as base:
        for size in SIZES:
            seed_rows(role, schema, previous, size)
            previous = size
            try:
                result = measure(base, size)
            except Exception as exc:
                print(json.dumps(dict(rows=size, failure=repr(exc))), flush=True)
                raise
            (audit / f"{role}-{size}.json").write_text(json.dumps(result, indent=2) + "\n")
            print(json.dumps({key: result[key] for key in ("rows", "p50Ms", "p95Ms", "maxMs")}), flush=True)
            if role == "baseline" and result["p95Ms"] > 1_000:
                break
