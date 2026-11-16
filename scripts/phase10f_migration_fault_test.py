#!/usr/bin/env python3
"""Inject a DDL collision into a disposable synthetic migration target."""
import hashlib
import json
import os
from pathlib import Path
import sys
import time

import phase10f as campaign


def run(evidence_path: Path):
    evidence = json.loads(evidence_path.read_text())
    assert evidence['passed'] and evidence['sourceVersion'] == '008'
    run_id = evidence_path.stem.removeprefix('legacy-v008-')
    assert run_id.isdigit()
    dump = (campaign.r.STATE / ('legacy-'+run_id) / 'synthetic-v008.sql').read_bytes()
    assert hashlib.sha256(dump).hexdigest() == evidence['backupSha256']
    role = 'migration-fault-' + str(time.time_ns())[-8:]
    db = campaign.isolated
    db.prepare(role)
    env = campaign.target(role)
    schema = env['DB_NAME']
    runtime = campaign.r.ROOT/'apps/api/target'
    classpath = str(runtime/'classes') + os.pathsep + (runtime/'import-classpath.txt').read_text().strip()
    migrate = [env['JAVA_HOME']+'/bin/java','-cp',classpath,str(campaign.r.ROOT/'scripts/phase10e/Migrate.java')]
    try:
        db.sql(role,dump.decode(),schema=schema)
        campaign.r.record('fault-predecessor',migrate+['013.04'],env=env,cwd=campaign.r.ROOT)
        checkpoint = 'SELECT lesson_id,version_id,sentence_id,tab_key,row_version FROM study_resume;'
        before = db.sql(role,checkpoint,schema=schema)
        db.sql(role,'CREATE TABLE learning_step (fault_marker INT NOT NULL);',schema=schema)
        campaign.r.record('expected-v014-ddl-failure',migrate,env=env,cwd=campaign.r.ROOT,expected=(1,))
        history = db.sql(role,"SELECT version,success FROM flyway_schema_history ORDER BY installed_rank DESC LIMIT 1;",schema=schema).decode().strip()
        assert history == '014.01\t0', history
        assert db.sql(role,checkpoint,schema=schema) == before
        assert db.sql(role,"SELECT COUNT(*) FROM learning_plan;",schema=schema).decode().strip() == '0'
        result = {'passed':True,'failureVersion':'014.01','failureRecorded':True,'oldCheckpointUnchanged':True,
                  'partialDdlRetained':True,'sameBackupCleanRecovery':evidence_path.name,
                  'backupSha256':evidence['backupSha256']}
        path = campaign.r.OUT/('migration-fault-'+str(time.time_ns())+'.json')
        path.write_text(json.dumps(result,indent=2))
        print(path.name)
    finally:
        db.docker('stop',db.verify(role)['container'])


if __name__ == '__main__':
    run(Path(sys.argv[1]))
