#!/usr/bin/env python3
"""Build the historical V008 candidate, create synthetic data, then restore and upgrade it."""
import hashlib
import json
import os
import shutil
import subprocess
import time

import phase10f as campaign

LEGACY = '98bfedc8ac43ab68aea5447f2790cd3777b0a764'


def run():
    runner = campaign.r
    run_id = str(time.time_ns())
    workspace = runner.STATE / ('legacy-' + run_id)
    workspace.mkdir()
    archived = subprocess.check_output(['git','archive',LEGACY,'apps/api'], cwd=runner.ROOT)
    subprocess.run(['tar','-xf','-','-C',str(workspace)], input=archived, check=True)
    runner.record('legacy-v008-package', ['apps/api/mvnw','-f','apps/api/pom.xml','-DskipTests','package'],
                  env=campaign.environment(), cwd=workspace)

    db = campaign.isolated
    source = 'v008-source-' + run_id[-8:]
    target = 'v008-target-' + run_id[-8:]
    identity = db.prepare(source)
    env = campaign.target(source)
    schema = env['DB_NAME']
    java = env['JAVA_HOME'] + '/bin/java'
    try:
        current = runner.ROOT/'apps/api/target'
        migration_cp = str(current/'classes') + os.pathsep + (current/'import-classpath.txt').read_text().strip()
        runner.record('legacy-v008-migrate',[java,'-cp',migration_cp,str(runner.ROOT/'scripts/phase10e/Migrate.java'),'008'],env=env,cwd=runner.ROOT)
        db.sql(source, f"GRANT SELECT ON `{schema}`.* TO 'northstar_app'@'%';")
        shutil.copytree(campaign.original/'content', env['NORTHSTAR_CONTENT_ROOT'], dirs_exist_ok=True)
        runner.record('legacy-v008-seed', [java,'-jar',str(workspace/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),
                    '--spring.main.web-application-type=none', '--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],
                    '--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']], env=env,cwd=workspace)
        db.sql(source, "INSERT INTO study_resume(owner_key,session_id,lesson_id,version_id,sentence_id,tab_key,row_version) VALUES('local',UUID(),'demo-01','demo-01-v2','demo-01-v2-s06','dictation',8);",schema=schema)
        tables = [name for name in db.sql(source,'SHOW TABLES;',schema=schema).decode().splitlines()
                  if name not in ('flyway_schema_history','project_identity')]
        selects = {}
        for table in tables:
            columns = [line.split('\t')[0] for line in db.sql(source,f'SHOW COLUMNS FROM `{table}`;',schema=schema).decode().splitlines()]
            fields = ','.join(f'`{name}`' for name in columns)
            selects[table] = f'SELECT JSON_ARRAY({fields}) FROM `{table}` ORDER BY {fields};'
        before = {table:hashlib.sha256(db.sql(source,query,schema=schema)).hexdigest() for table,query in selects.items()}
        dump = db.docker('exec',identity['container'],'sh','-c',
            'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --skip-add-drop-table --no-tablespaces --set-gtid-purged=OFF --ignore-table="$1.project_identity" "$1"','dump',schema)
        (workspace/'synthetic-v008.sql').write_bytes(dump)
    finally:
        db.docker('stop',db.verify(source)['container'])

    db.prepare(target)
    target_env = campaign.target(target)
    try:
        db.sql(target,dump.decode(),schema=schema)
        restored_version = db.sql(target,'SELECT version FROM flyway_schema_history WHERE version IS NOT NULL ORDER BY installed_rank DESC LIMIT 1;',schema=schema).decode().strip()
        assert restored_version == '008', restored_version
        restored = {table:hashlib.sha256(db.sql(target,query,schema=schema)).hexdigest() for table,query in selects.items()}
        assert restored == before
        runtime = runner.ROOT/'apps/api/target'
        classpath = str(runtime/'classes') + os.pathsep + (runtime/'import-classpath.txt').read_text().strip()
        runner.record('legacy-v008-upgrade',[java,'-cp',classpath,str(runner.ROOT/'scripts/phase10e/Migrate.java')],env=target_env,cwd=runner.ROOT)
        after = {table:hashlib.sha256(db.sql(target,query,schema=schema)).hexdigest() for table,query in selects.items()}
        differences = [table for table in tables if before[table] != after[table]]
        checkpoint = db.sql(target,"SELECT version_id,row_version FROM lesson_version_resume;",schema=schema).decode().strip()
        result = {'passed': not differences and checkpoint == 'demo-01-v2\t8','sourceCommit':LEGACY,
                  'backupSha256':hashlib.sha256(dump).hexdigest(),'legacyTables':len(tables),'differences':differences,
                  'checkpoint':checkpoint,'sourceVersion':restored_version}
        path = runner.OUT/('legacy-v008-'+run_id+'.json')
        path.write_text(json.dumps(result,indent=2))
        print(path.name, result)
        assert result['passed']
    finally:
        db.docker('stop',db.verify(target)['container'])


if __name__ == '__main__':
    run()
