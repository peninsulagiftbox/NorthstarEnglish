#!/usr/bin/env python3
"""Reproduce immutable 014 failure, preserve it, restore backup into a new volume."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import time
import phase10f as f

ROOT = f.r.ROOT
OUT = f.r.OUT
SCHEMA = 'northstar_phase01_test'
LEGACY = '00000000-0000-4000-8000-000000000001'


def migrate(role, location, target=None, expected=(0,)):
    env = f.target(role)
    empty=f.r.STATE/'empty-migrations';empty.mkdir(parents=True,exist_ok=True)
    env['NORTHSTAR_EMPTY_MIGRATIONS']=str(empty)
    cp = str(location) + os.pathsep + (ROOT/'apps/api/target/import-classpath.txt').read_text().strip()
    return f.r.record('r3-migrate-'+role+'-'+str(target), [env['JAVA_HOME']+'/bin/java','-cp',cp,
        str(ROOT/'scripts/phase10f-r3/Migrate.java'), *([target] if target else [])], env=env,cwd=ROOT,expected=expected)


def sql(role, query):
    return f.isolated.sql(role,query,schema=SCHEMA)


def prepare(role):
    identity = f.isolated.prepare(role, project_identity=False)
    migrate(role, ROOT/'apps/api/target/classes', '0')
    sql(role,"CREATE TABLE project_identity(project_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3))); INSERT INTO project_identity(project_key) VALUES('northstar-english-local-v1')")
    return identity


def metadata(role, label):
    queries = {
        'foreign-keys': "SELECT k.TABLE_NAME,k.CONSTRAINT_NAME,k.COLUMN_NAME,k.ORDINAL_POSITION,k.REFERENCED_TABLE_NAME,k.REFERENCED_COLUMN_NAME,r.UPDATE_RULE,r.DELETE_RULE FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.TABLE_NAME=k.TABLE_NAME AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME WHERE k.TABLE_SCHEMA=DATABASE() ORDER BY k.TABLE_NAME,k.CONSTRAINT_NAME,k.ORDINAL_POSITION",
        'indexes': "SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,SEQ_IN_INDEX,COLUMN_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX",
        'columns': "SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,COLLATION_NAME,IS_NULLABLE,COLUMN_DEFAULT FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,ORDINAL_POSITION",
        'history': 'SELECT installed_rank,version,script,checksum,success FROM flyway_schema_history ORDER BY installed_rank',
    }
    for name, query in queries.items():
        (OUT/(label+'-'+name+'.tsv')).write_bytes(sql(role,query))


def snapshot(role):
    result = {}
    tables=sql(role,"SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME").decode().splitlines()
    for table in tables:
        if table=='flyway_schema_history': continue
        columns=sql(role,f"SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='{table}' ORDER BY ORDINAL_POSITION").decode().splitlines()
        projection=','.join(f'HEX(`{column}`)' for column in columns)
        result[table]={'columns':columns,'rows':sorted(sql(role,f'SELECT {projection} FROM `{table}`').decode().splitlines())}
    return result


def run():
    OUT.mkdir(parents=True,exist_ok=True)
    stamp=str(time.time_ns())[-10:]; source='r3-failure-'+stamp; restored='r3-restored-'+stamp
    identities={source:prepare(source)}
    runtime=ROOT/'apps/api/target/classes'
    migrate(source,runtime,'013.04')
    f.isolated.grant(source)
    env=f.target(source)
    shutil.copytree(f.original/'content', env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
    f.r.record('r3-seed-predecessor',[env['JAVA_HOME']+'/bin/java','-jar',str(f.r.STATE/'predecessor.jar'), '--spring.main.web-application-type=none','--spring.flyway.target=013.04','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT']],env=env,cwd=ROOT)
    sql(source,"INSERT INTO vocabulary_favorite(knowledge_point_id,favorite) SELECT id,TRUE FROM knowledge_point; INSERT INTO reading_progress(exercise_id,current_state) SELECT exercise_id,'in_progress' FROM reading_question; INSERT INTO writing_draft(task_id,raw_text) SELECT id,'Synthetic preserved draft' FROM writing_task; INSERT INTO study_resume(owner_key,session_id,lesson_id,version_id,sentence_id,tab_key,row_version) VALUES('local',UUID(),'demo-01','demo-01-v2','demo-01-v2-s06','dictation',7)")
    before=snapshot(source)
    (OUT/'r3-before-rows.json').write_text(json.dumps(before,indent=2))
    metadata(source,'r3-before')
    container=identities[source]['container']
    backup=f.isolated.docker('exec',container,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --single-transaction --skip-triggers --set-gtid-purged=OFF --skip-comments --hex-blob --skip-add-drop-table '+SCHEMA)
    triggers=f.isolated.docker('exec',container,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --no-data --no-create-info --triggers --set-gtid-purged=OFF --skip-comments '+SCHEMA)
    (OUT/'r3-before-triggers.sql').write_bytes(triggers)
    (OUT/'r3-before-failure.sql').write_bytes(backup)
    overlay=f.r.STATE/('account-overlay-'+stamp)/'db/migration';overlay.mkdir(parents=True)
    for p in (ROOT/'apps/api/src/main/resources/db/migration').glob('V*.sql'):
        if tuple(map(int,p.name.split('__')[0][1:].split('_')))<(14,1):shutil.copy2(p,overlay/p.name)
    original=ROOT/'scripts/phase10f-r3/immutable-account-history/V014_01__accounts_and_auth_sessions.sql'
    assert hashlib.sha256(original.read_bytes()).hexdigest()=='c7895f88b9dc4120dd9a1d56e48c06610eccb972af97cd7f7773fc68eb3d267b'
    shutil.copy2(original,overlay/original.name)
    failure=migrate(source,overlay.parent.parent,expected=(1,))
    assert b"Cannot drop index 'PRIMARY': needed in a foreign key constraint" in failure.stdout
    metadata(source,'r3-failure')
    (OUT/'r3-failure-rows.json').write_text(json.dumps(snapshot(source),indent=2))
    identities[restored]=f.isolated.prepare(restored,project_identity=False)
    # mysql dump restores a new, empty schema. No history repair, baseline or FK disabling is used.
    import re
    def checked_restore(raw):
        raw=re.sub(rb'/\*!40014 SET [^;]*FOREIGN_KEY_CHECKS[^;]*\*/;',b'',raw)
        assert b'FOREIGN_KEY_CHECKS' not in raw
        return raw
    deferred=[]
    def defer_foreign_keys(match):
        table=match.group(1).decode()
        lines=match.group(2).decode().splitlines()
        kept=[]
        for line in lines:
            if 'FOREIGN KEY' in line:
                deferred.append(f'ALTER TABLE `{table}` ADD '+line.strip().rstrip(',')+';')
            else:kept.append(line)
        body='\n'.join(kept).rstrip().rstrip(',')+'\n'
        return b'CREATE TABLE `'+match.group(1)+b'` ('+body.encode()+b') ENGINE='
    # Cyclic schema (lesson/current version) cannot be restored in table order.
    # Create/load only this empty target, then ADD each FK with checks enabled.
    restore=re.sub(rb'CREATE TABLE `([^`]+)` \((.*?)\) ENGINE=',defer_foreign_keys,checked_restore(backup),flags=re.S)
    restore+=('\n'+'\n'.join(deferred)+'\n').encode()+checked_restore(triggers)
    (OUT/'r3-restore-dump.sql').write_bytes(restore)
    f.isolated.docker('exec','-i',identities[restored]['container'],'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot '+SCHEMA,input=restore)
    assert snapshot(restored)==before
    migrate(restored,runtime)
    after=snapshot(restored)
    for table, old in before.items():
        current=after[table]
        positions=[current['columns'].index(c) for c in old['columns']]
        projected=[]
        for row in current['rows']:
            cells=row.split('\t');values=[cells[i] for i in positions]
            if 'owner_key' in old['columns']:
                at=old['columns'].index('owner_key')
                if values[at]==LEGACY.encode().hex().upper():values[at]='local'.encode().hex().upper()
            projected.append('\t'.join(values))
        assert sorted(projected)==old['rows'],table+' legacy values changed'
    metadata(restored,'r3-restored')
    migrate(restored,runtime)
    (OUT/'r3-migration-result.json').write_text(json.dumps({'identities':identities,'failureReproduced':True,'backupSha256':hashlib.sha256(backup).hexdigest(),'restored':True},indent=2))

if __name__=='__main__':run()
