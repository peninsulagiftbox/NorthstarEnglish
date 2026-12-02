#!/usr/bin/env python3
"""R2 capacity fixtures and exact HTTP comparisons on identified isolated databases."""
from hashlib import sha256
import json
import os
from pathlib import Path
import socket
import statistics
import sys
import time
from urllib.request import urlopen
from zipfile import ZipFile

import phase10f as campaign
from phase10f_runtime import services

ROOT = campaign.r.ROOT
OUT = campaign.r.OUT
SCHEMA = "northstar_phase01_test"
SAMPLE_COUNT = 30
TARGET = 100_000
SEED = 100013


def sql(role, statement):
    return campaign.isolated.sql(role, statement, schema=SCHEMA)


def mixed(role):
    """Add deterministic synthetic rows to a completed A/B browser fixture."""
    initial = int(sql(role, "SELECT COUNT(*) FROM exercise_attempt"))
    assert 0 < initial < 1000 and int(sql(role, "SELECT COUNT(*) FROM plan_instance")) >= 2
    digits = " UNION ALL ".join(f"SELECT {n} AS n" for n in range(10))
    ids = "+".join(f"{10 ** n}*d{n}.n" for n in range(5))
    sources = " CROSS JOIN ".join(f"digit d{n}" for n in range(5))
    row_count = TARGET - initial
    sql(role, f"""
    START TRANSACTION;
    CREATE TEMPORARY TABLE generated_ids (n INT PRIMARY KEY, slot INT NOT NULL);
    INSERT INTO generated_ids
    WITH digit AS ({digits}), ids AS (SELECT 1+{ids} n FROM {sources})
    SELECT n,MOD(n*{SEED},40)+1 FROM ids WHERE n<={row_count};
    CREATE TEMPORARY TABLE generated_course AS
      SELECT n slot, CONCAT('r2m-load-',CEILING(n/2)) lesson_id,
             CONCAT('r2m-load-v-',n) version_id, CONCAT('r2m-load-s-',n) sentence_id,
             CONCAT('r2m-load-e-',n) exercise_id, CONCAT('r2m-load-audio-',n) audio_id,
             1+MOD(n-1,2) version_no FROM generated_ids WHERE n<=40;
    SET @license=(SELECT license_id FROM lesson_version WHERE id='demo-01-v2');
    INSERT INTO lesson(id,slug,kind,availability)
      SELECT DISTINCT lesson_id,lesson_id,'original','draft' FROM generated_course;
    INSERT INTO lesson_version(id,lesson_id,version_no,license_id,content_sha256,manifest_sha256,payload_json)
      SELECT version_id,lesson_id,version_no,@license,SHA2(version_id,256),SHA2(version_id,256),JSON_OBJECT()
      FROM generated_course;
    INSERT INTO audio_asset(id,lesson_version_id,license_id,source_kind,storage_key,mime_type,byte_size,duration_ms,sha256,status)
      SELECT audio_id,version_id,@license,'original_tts',CONCAT('qa/',audio_id,'.mp3'),'audio/mpeg',1,1000,SHA2(audio_id,256),'pending'
      FROM generated_course;
    INSERT INTO paragraph_identity(id,lesson_id,registry_key)
      SELECT DISTINCT CONCAT(lesson_id,'-pi'),lesson_id,'p1' FROM generated_course;
    INSERT INTO sentence_identity(id,lesson_id,registry_key)
      SELECT DISTINCT CONCAT(lesson_id,'-si'),lesson_id,'s1' FROM generated_course;
    INSERT INTO paragraph(id,version_id,stable_key,sequence_no,lesson_id,identity_id)
      SELECT CONCAT(version_id,'-p'),version_id,'p1',1,lesson_id,CONCAT(lesson_id,'-pi') FROM generated_course;
    INSERT INTO sentence(id,lesson_id,lesson_version_id,stable_key,sequence_no,speaker,text,translation,explanation,focus,
                         audio_asset_id,start_ms,end_ms,paragraph_id,identity_id)
      SELECT sentence_id,lesson_id,version_id,'s1',1,'QA','A synthetic sentence.','','','',audio_id,0,1000,
             CONCAT(version_id,'-p'),CONCAT(lesson_id,'-si')
      FROM generated_course;
    INSERT INTO exercise(id,lesson_id,version_id,sentence_id,kind)
      SELECT exercise_id,lesson_id,version_id,sentence_id,'dictation' FROM generated_course;
    INSERT INTO command_receipt(event_id,payload_hash,response_json)
      SELECT CONCAT('r2-e-',LPAD(n,31,'0')),SHA2(n,256),JSON_OBJECT() FROM generated_ids;
    INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,exercise_id,raw_text,
        correct,answer_exposed,algorithm_version,result_json,client_occurred_at,recorded_at)
      SELECT CONCAT('r2-a-',LPAD(n,31,'0')),CONCAT('r2-e-',LPAD(n,31,'0')),lesson_id,version_id,sentence_id,exercise_id,
             'synthetic',MOD(n,3)<>0,MOD(n,13)=0,'english_token_v1',JSON_OBJECT(),'2026-01-01T00:00:00Z','2026-01-01'
      FROM generated_ids JOIN generated_course USING (slot);
    INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,exposure,text_observed,
        answer_observed,hint_used,first_independent,policy_version,measured_at)
      SELECT CONCAT('r2-a-',LPAD(n,31,'0')),'immediate',lesson_id,version_id,
             CASE WHEN MOD(n,13)=0 THEN 'exposed' WHEN MOD(n,5)=0 THEN 'unknown' ELSE 'confirmed' END,
             FALSE,MOD(n,13)=0,FALSE,MOD(n,11)<>0,'local_evidence_v1','2026-01-01'
      FROM generated_ids JOIN generated_course USING (slot) WHERE MOD(n,10)<>0;
    COMMIT;
    """)
    assert int(sql(role, "SELECT COUNT(*) FROM exercise_attempt")) == TARGET
    (OUT / "r2-mixed-fixture.json").write_text(json.dumps({
        "generatorVersion": 2, "seed": SEED, "total": TARGET, "originalE2eAttempts": initial,
        "syntheticAttempts": row_count,
        "byLessonVersion": sql(role, """
          SELECT lesson_id,version_id,COUNT(*) FROM exercise_attempt GROUP BY lesson_id,version_id ORDER BY lesson_id,version_id
        """).decode().splitlines(),
        "byContext": sql(role, """
          SELECT COALESCE(purpose,'legacy'),COALESCE(exposure,'unknown'),first_independent,COUNT(*)
          FROM exercise_attempt LEFT JOIN attempt_context ON attempt_id=id GROUP BY 1,2,3 ORDER BY 1,2,3
        """).decode().splitlines(),
        "relatedRows": sql(role, """
          SELECT (SELECT COUNT(*) FROM learning_plan),(SELECT COUNT(*) FROM plan_instance),
                 (SELECT COUNT(DISTINCT concept_id) FROM attempt_knowledge),(SELECT COUNT(*) FROM writing_revision),
                 (SELECT COUNT(*) FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id
                   WHERE e.recording_event_id IS NOT NULL),
                 (SELECT COUNT(*) FROM concept_review_source)
        """).decode().strip().split("\t"),
        "relatedRowColumns": ["plans","instances","concepts","writingRevisions","recordingOutputs","reviewSources"],
    }, indent=2) + "\n")


def capture(base, path):
    started = time.perf_counter()
    with urlopen(base + "/api/v1/teaching/" + path, timeout=15) as response:
        body = json.load(response)
    return body, (time.perf_counter() - started) * 1000


def run(role, before_jar):
    env = campaign.target(role)
    runtime = ROOT / "apps/api/target"
    clock = runtime / ("r2-clock-" + role)
    clock.write_text("2026-11-14T00:00:00Z\n")
    env["NORTHSTAR_R1_TEST_CLOCK"] = str(clock)
    env["JAVA_TOOL_OPTIONS"] = "-Xms64m -Xmx384m -Xlog:gc"
    java = Path(env["JAVA_HOME"]) / "bin/java"
    with socket.socket() as port:
        port.bind(("127.0.0.1", 0))
        env["API_PORT"] = str(port.getsockname()[1])
    before = runtime / "r2-reference"
    before.mkdir(exist_ok=True)
    with ZipFile(before_jar) as jar:
        for name in jar.namelist():
            if name.startswith("BOOT-INF/classes/") and not name.endswith("/"):
                relative = Path(name).relative_to("BOOT-INF/classes")
                assert ".." not in relative.parts
                path = before / relative
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(jar.read(name))
    candidate_jar = runtime / "northstar-api-0.1.0-SNAPSHOT.jar"
    assert (runtime / "classes").is_dir()
    controller = "local/northstar/teaching/EvidenceReportController.class"
    with ZipFile(candidate_jar) as jar:
        assert jar.read("BOOT-INF/classes/" + controller) == (runtime/"classes"/controller).read_bytes()
    dependencies = (runtime / "import-classpath.txt").read_text().strip()

    def launch(classes, name):
        cp = os.pathsep.join(map(str, (runtime / "test-classes", classes, dependencies)))
        return services(env, label=name, api_command=[
            str(java), "-cp", cp, "local.northstar.teaching.IsolatedTeachingServer"])

    scope = "?lessonId=demo-01&versionId=demo-01-v2"
    paths = ["reports", "reports" + scope, "evidence?limit=100",
             "evidence" + scope + "&limit=100", "evidence?limit=100&offset=100"]
    if role == "r2-chrome":
        paths += ["reports?lessonId=teaching-b&versionId=teaching-b-v1",
                  "evidence?lessonId=teaching-b&versionId=teaching-b-v1&limit=100"]
    with launch(before, role + "-reference") as base:
        reference = {path: capture(base, path)[0] for path in paths}
    with launch(runtime / "classes", role + "-candidate") as base:
        after = {path: capture(base, path)[0] for path in paths}
        assert reference == after
        assert after["reports"]["asOf"] == clock.read_text().strip()
        samples = [round(capture(base, "reports")[1], 3) for _ in range(SAMPLE_COUNT)]
    ordered = sorted(samples)
    result = {
        "database": campaign.isolated.verify(role),
        "mysqlVersion": sql(role, "SELECT VERSION()").decode().strip(),
        "rows": int(sql(role, "SELECT COUNT(*) FROM exercise_attempt")),
        "referenceJarSha256": sha256(before_jar.read_bytes()).hexdigest(),
        "candidateJarSha256": sha256(candidate_jar.read_bytes()).hexdigest(),
        "comparisonPaths": paths, "reportsIdentical": True, "asOf": after["reports"]["asOf"],
        "samplesMs": samples, "p50Ms": statistics.median(samples), "p95Ms": ordered[28], "maxMs": ordered[-1],
    }
    (OUT / f"{role}-r2-reference.json").write_text(json.dumps(reference, indent=2) + "\n")
    (OUT / f"{role}-r2-equivalence.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps(result))


if __name__ == "__main__":
    role = sys.argv[1]
    if sys.argv[2] == "mixed":
        assert role == "r2-chrome"
        mixed(role)
    else:
        run(role, Path(sys.argv[2]))
