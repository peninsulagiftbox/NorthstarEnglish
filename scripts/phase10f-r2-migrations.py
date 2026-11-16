#!/usr/bin/env python3
"""Test immutable account-side migration on a new synthetic database."""
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import sys
import zlib

import phase10f as f

SCHEMA = "northstar_phase01_test"
ROLE = "r2-account-fork"
ACCOUNTS = "V014_01__accounts_and_auth_sessions.sql"
TEACHING = "V014_01__teaching_plans_and_evidence.sql"
EXPECTED = {
    ACCOUNTS: ("c7895f88b9dc4120dd9a1d56e48c06610eccb972af97cd7f7773fc68eb3d267b", 1429716001),
    TEACHING: ("0e49a5506d0f06a3929aec1c3d178e67c40547f1d25017735f47154d1cca50e6", -1260699009),
}


def signature(path):
    content = path.read_bytes()
    crc = zlib.crc32(b"".join(content.removeprefix(b"\xef\xbb\xbf").splitlines()))
    return sha256(content).hexdigest(), crc if crc < 2**31 else crc - 2**32


def run(account_source):
    root, out = f.r.ROOT, f.r.OUT
    migration = root / "apps/api/src/main/resources/db/migration"
    assert signature(account_source) == EXPECTED[ACCOUNTS]
    assert signature(migration / TEACHING) == EXPECTED[TEACHING]
    identity = f.isolated.prepare(ROLE)
    try:
        env = f.target(ROLE)
        runtime = root / "apps/api/target"
        dependencies = (runtime / "import-classpath.txt").read_text().strip()
        overlay = f.r.STATE / ROLE
        target = overlay / "db/migration"
        target.mkdir(parents=True, exist_ok=False)
        for file in sorted(migration.glob("V*.sql")):
            version = tuple(map(int, file.name.split("__")[0][1:].split("_")))
            if version < (14, 1):
                shutil.copy2(file, target / file.name)
        shutil.copy2(account_source, target / ACCOUNTS)

        java = str(Path(env["JAVA_HOME"]) / "bin/java")
        migrate = root / "scripts/phase10e/Migrate.java"

        def command(name, classes, extra=(), expected=(0,)):
            return f.r.record(name, [java, "-cp", str(classes) + os.pathsep + dependencies,
                                     str(migrate), *extra], env=env, cwd=root, expected=expected)

        def query(statement):
            return f.isolated.sql(ROLE, statement, schema=SCHEMA)

        command("r2-account-predecessor", runtime / "classes", ("013.04",))
        f.isolated.grant(ROLE)
        shutil.copytree(f.original / "content", env["NORTHSTAR_CONTENT_ROOT"], dirs_exist_ok=True)
        f.r.record("r2-account-predecessor-seed", [java, "-jar", str(runtime / "northstar-api-0.1.0-SNAPSHOT.jar"),
            "--spring.main.web-application-type=none", "--spring.flyway.target=013.04",
            "--northstar.initialize-content=true", "--northstar.content-root=" + env["NORTHSTAR_CONTENT_ROOT"],
            "--northstar.recording-root=" + env["NORTHSTAR_RECORDING_ROOT"]], env=env, cwd=root)
        query("""INSERT INTO study_resume(owner_key,session_id,lesson_id,version_id,sentence_id,tab_key,row_version)
                 VALUES('local',UUID(),'demo-01','demo-01-v2','demo-01-v2-s06','dictation',7)""")
        checkpoint = query("SELECT owner_key,lesson_id,version_id,sentence_id,row_version FROM study_resume")
        account_attempt = command("r2-account-exact-014", overlay, expected=(1,))
        assert b"Cannot drop index 'PRIMARY': needed in a foreign key constraint" in account_attempt.stdout
        converted = query("SELECT owner_key,lesson_id,version_id,sentence_id,row_version FROM study_resume")
        assert checkpoint.replace(b"local\t", b"00000000-0000-4000-8000-000000000001\t", 1) == converted
        failed = command("r2-account-teaching-validation", runtime / "classes", expected=(1,))
        assert b"failed migration" in failed.stdout.lower()
        history = query("""SELECT installed_rank,version,description,script,checksum,success
                           FROM flyway_schema_history ORDER BY installed_rank""")
        assert history.rstrip().splitlines()[-1].decode().endswith(f"\t{ACCOUNTS}\t1429716001\t0")
        (out / "r2-account-history.tsv").write_bytes(history)
        tables = "('user_account','auth_session','user_setting','study_resume','exercise_attempt','plan_instance','lesson_version_resume')"
        meta = query(f"""SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT
                    FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE()
                    AND TABLE_NAME IN {tables} ORDER BY TABLE_NAME,ORDINAL_POSITION;
                    SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE FROM information_schema.TABLE_CONSTRAINTS
                    WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN {tables} ORDER BY TABLE_NAME,CONSTRAINT_NAME""")
        (out / "r2-account-schema.tsv").write_bytes(meta)
        result = dict(database=identity, mysqlVersion=query("SELECT VERSION()").decode().strip(),
                      migrationSignatures=EXPECTED, exactAccountMigrationFailed=True,
                      ddlError=1553, validationRejectedTeachingPath=True,
                      studyResumeOwnerRewriteObserved=True, targetHistory="TARGET_FLYWAY_HISTORY_NOT_VERIFIED")
        (out / "r2-account-audit.json").write_text(json.dumps(result, indent=2) + "\n")
    finally:
        f.isolated.docker("stop", f.isolated.verify(ROLE)["container"])


if __name__ == "__main__":
    run(Path(sys.argv[1]))
