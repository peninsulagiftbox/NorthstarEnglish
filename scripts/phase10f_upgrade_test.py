#!/usr/bin/env python3
"""Upgrade a nonempty synthetic V013.04 schema and compare all legacy rows."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import time
import subprocess
import sys
import uuid

import phase10f as campaign


def apply_legacy_bundle(runner, env, runtime, bundle, state):
    fixture = state / "10e-synthetic"
    shutil.copytree(bundle, fixture)
    content_path = fixture / "package.json"
    manifest_path = fixture / "manifest.json"
    content = json.loads(content_path.read_text())
    manifest = json.loads(manifest_path.read_text())
    assert content["lesson"]["kind"] == "original"
    assert all(source["rightsScope"] == "local_test_only" for source in content["sources"])
    marker = dict(reviewer="synthetic-10f-r1-NOT-human-review", reviewedAt="2026-11-13T00:00:00Z")
    for source in content["sources"]:
        source.update(reviewStatus="confirmed", **marker)
    for asset in content["audioAssets"]:
        asset["alignment"].update(status="verified", **marker)
    manifest["proofreading"].update(status="confirmed", revision=1, **marker)
    payload = json.dumps(content, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode()
    digest = hashlib.sha256(payload).hexdigest()
    manifest.update(rawSha256=digest, contentSha256=digest)
    content_path.write_bytes(payload)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False))
    command = [sys.executable, str(runner.ROOT / "scripts/northstar-content.py")]
    cli_env = dict(env, NORTHSTAR_IMPORT_RUNTIME=str(runtime))
    dry = runner.record("upgrade-10e-dry-run", command + ["dry-run", str(fixture)],
                        env=cli_env, cwd=runner.ROOT)
    plan = state / "10e-plan.json"
    plan.write_bytes(dry.stdout)
    approved = json.loads(dry.stdout.splitlines()[-1])["planHash"]
    apply = command + ["apply", str(fixture), str(plan), approved]
    runner.record("upgrade-10e-apply", apply, env=cli_env, cwd=runner.ROOT)
    runner.record("upgrade-10e-idempotent", apply, env=cli_env, cwd=runner.ROOT)
    runner.record("upgrade-10e-publish",
                  command + ["publish", str(fixture), str(uuid.uuid4()), "null", "synthetic-10e-r1-rehearsal"],
                  env=cli_env, cwd=runner.ROOT)


def run(legacy_runtime=None, legacy_bundle=None):
    runner = campaign.r
    run_id = str(time.time_ns())
    role = 'upgrade-' + run_id[-8:]
    identity = campaign.isolated.prepare(role)
    env = campaign.target(role)
    schema = env['DB_NAME']
    container = identity['container']
    runtime = runner.ROOT / 'apps/api/target'
    classpath = str(runtime/'classes') + os.pathsep + (runtime/'import-classpath.txt').read_text().strip()
    java = env['JAVA_HOME'] + '/bin/java'
    migrate = [java, '-cp', classpath, str(runner.ROOT/'scripts/phase10e/Migrate.java')]
    try:
        runner.record('upgrade-old-schema', migrate + ['013.04'], env=env, cwd=runner.ROOT)
        campaign.isolated.grant(role)
        shutil.copytree(campaign.original/'content', Path(env['NORTHSTAR_CONTENT_ROOT']), dirs_exist_ok=True)
        runner.record('upgrade-old-seed', [java, '-jar', str(runtime/'northstar-api-0.1.0-SNAPSHOT.jar'),
                     '--spring.main.web-application-type=none', '--spring.flyway.target=013.04',
                     '--northstar.initialize-content=true', '--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],
                     '--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']], env=env, cwd=runner.ROOT)
        sql = campaign.isolated.sql
        if legacy_runtime:
            state = campaign.isolated.STATE / role
            apply_legacy_bundle(runner, env, legacy_runtime, legacy_bundle, state)
            assert sql(role, "SELECT COUNT(*) FROM publication_audit", schema=schema).decode().strip() != "0"
        media = Path(env["NORTHSTAR_CONTENT_ROOT"])
        def media_hashes():
            return {str(file.relative_to(media)): hashlib.sha256(file.read_bytes()).hexdigest()
                    for file in sorted(media.rglob("*")) if file.is_file()}
        media_before = media_hashes()
        sql(role, "INSERT INTO study_resume(owner_key,session_id,lesson_id,version_id,sentence_id,tab_key,row_version) VALUES('local',UUID(),'demo-01','demo-01-v2','demo-01-v2-s06','dictation',7);", schema=schema)
        tables = [name for name in sql(role, 'SHOW TABLES;', schema=schema).decode().splitlines() if name != 'flyway_schema_history']
        snapshot = ['docker','exec',container,'sh','-c',
                    'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --no-create-info --compact --skip-triggers --order-by-primary --skip-extended-insert "$@"','dump',schema,*tables]
        before = hashlib.sha256(subprocess.check_output(snapshot)).hexdigest()
        runner.record('upgrade-to-10f', migrate, env=env, cwd=runner.ROOT)
        after = hashlib.sha256(subprocess.check_output(snapshot)).hexdigest()
        assert before == after, (before, after)
        assert media_before == media_hashes()
        checkpoint = sql(role, "SELECT lesson_id,version_id,row_version,JSON_UNQUOTE(JSON_EXTRACT(checkpoint_json,'$.sentenceId')) FROM lesson_version_resume;", schema=schema).decode().strip().split('\t')
        assert checkpoint == ['demo-01','demo-01-v2','7','demo-01-v2-s06'], checkpoint
        history = sql(role, """SELECT installed_rank,version,description,type,script,checksum,installed_on,success
                               FROM flyway_schema_history ORDER BY installed_rank""", schema=schema)
        (runner.OUT / ("upgrade-history-" + run_id + ".tsv")).write_bytes(history)
        (runner.OUT/('upgrade-'+run_id+'.json')).write_text(json.dumps({
            'passed':True, 'from':'013.04', 'to':'015.05', 'legacyTables':len(tables),
            'sha256Before':before, 'sha256After':after, 'copiedCheckpoint':checkpoint,
            'legacyImportFixture':bool(legacy_runtime), 'contentFilesUnchanged':len(media_before),
            'database':identity}, indent=2))
        print('Nonempty V013.04 upgrade and row digest passed')
    finally:
        campaign.isolated.docker('stop', campaign.isolated.verify(role)['container'])


if __name__ == '__main__':
    run(*(Path(arg) for arg in sys.argv[1:]))
