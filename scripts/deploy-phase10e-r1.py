#!/usr/bin/env python3
"""Explicit personal deployment: frozen build, fresh backup, isolated restore/upgrade, then install."""
import copy
import datetime
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time
import urllib.request
import local

ROOT=Path(__file__).resolve().parents[1]
PERSONAL=Path('/Users/wangshiqi/Project/NorthstarEnglish')
OLD=PERSONAL/'docs/handoff/evidence/phase10b1'
STATE=ROOT/'.local/phase10e-r1-release'

def load(name,path):
    spec=importlib.util.spec_from_file_location(name,path);module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module);return module

b=load('e1_release_helpers',ROOT/'scripts/deploy-phase10b2.py')
b.STATE=STATE;b.OUT=ROOT/'.local/phase10e-r1-release/evidence'
local.ROOT=PERSONAL;local.LOCAL=PERSONAL/'.local'

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def sources(root):
    paths=[p for prefix in ('apps/api/src','apps/web/src','apps/web/tests') for p in (root/prefix).rglob('*') if p.is_file()]
    paths += [root/p for p in ('package.json','package-lock.json','apps/api/pom.xml','apps/web/package.json','apps/web/next.config.ts')]
    return {str(p.relative_to(root)):sha(p) for p in sorted(paths)}

def env():
    value=b.safe_env()
    value['JAVA_HOME']=str(next((PERSONAL/'.local/jdk21').glob('*/Contents/Home')))
    value['PATH']=value['JAVA_HOME']+'/bin:/opt/homebrew/opt/node@22/bin:'+value['PATH']
    return value

def build():
    run=datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=8))).strftime('%Y%m%dT%H%M%S')
    private=STATE/run;out=b.OUT/run;workspace=private/'source';workspace.mkdir(parents=True);out.mkdir(parents=True)
    for prefix in ('apps/api','apps/web','content'):
        shutil.copytree(ROOT/prefix,workspace/prefix,ignore=shutil.ignore_patterns('target','.next','node_modules','*.tsbuildinfo'))
    for name in ('package.json','package-lock.json'):shutil.copyfile(ROOT/name,workspace/name)
    for name in ('node_modules','apps/web/node_modules'):
        if (ROOT/name).exists():(workspace/name).symlink_to(ROOT/name,target_is_directory=True)
    e=env()
    for name,cmd in [('java-package',['apps/api/mvnw','-f','apps/api/pom.xml','package']),('web-tests',['npm','test']),('web-build',['npm','run','build']),('typecheck',['npm','run','typecheck']),('lint',['npm','run','lint'])]:
        b.command(out,name,cmd,e,workspace)
    routes=json.loads((workspace/'apps/web/.next/routes-manifest.json').read_text())['rewrites']
    routes=routes if isinstance(routes,list) else sum(routes.values(),[])
    assert any(row.get('destination')=='http://127.0.0.1:8085/api/v1/:path*' for row in routes)
    jar=workspace/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'
    assert sources(ROOT)==sources(workspace)
    b.save(out/'release.json',dict(run=run,sourceFiles=sources(ROOT),jarSha256=sha(jar),workspace=str(workspace.relative_to(ROOT))))
    (STATE/'LATEST').write_text(run);print('BUILD READY '+run,flush=True)

def health(port,path='/health'):
    with urllib.request.urlopen(f'http://127.0.0.1:{port}/api/v1'+path,timeout=20) as response:return json.load(response)

def execute(run):
    private=STATE/run;out=b.OUT/run;release=b.read(out/'release.json');workspace=ROOT/release['workspace'];jar=workspace/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'
    assert sources(ROOT)==sources(workspace)==release['sourceFiles'] and sha(jar)==release['jarSha256']
    m=load('e1_personal_snapshot',OLD/'maintenance_backup.py');c=load('e1_rehearsal',OLD/'isolated_rehearsal.py');media=load('e1_media',OLD/'runtime_media_preflight.py')
    e=env();b.identity(m,c,e)
    version=m.sql('SELECT version FROM flyway_schema_history ORDER BY installed_rank DESC LIMIT 1').strip()
    assert version=='012.07','Personal schema changed; review the fresh version before deploying'
    assert m.sql("SELECT current_version_id FROM lesson WHERE id='demo-01'").strip()=='demo-01-v2'
    processes={}
    for name,port in [('web',3100),('api',8085)]:
        if not local.available(port):
            record=b.read(PERSONAL/'.local'/(name+'.json'));assert local.owns_process(record),'Unowned personal listener'
            processes[name]=record
    assert shutil.disk_usage(ROOT).free>4*1024**3
    paths=dict(content=PERSONAL/'content',recordings=Path.home()/'Library/Application Support/NorthstarEnglish/recordings/northstar_english')
    result=dict(status='BLOCKED',sourceMigrationAttempted=False,fromVersion=version,personalLearningTestSubmissions=0)
    created=False
    def source_write(query):
        b.identity(m,c,e)
        return b.command(out,'personal-privileges',['docker','exec','-i',m.CONTAINER,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot northstar_english'],e,stdin=query.encode(),private=True)
    def app_grants(role=None):
        query="GRANT SELECT ON northstar_english.* TO 'northstar_app'@'%';"
        for table in ['quiz_run_item','attempt_knowledge','concept_review_source','concept_review_result']:
            query+="GRANT INSERT ON northstar_english."+table+" TO 'northstar_app'@'%';"
        query+="GRANT INSERT,UPDATE ON northstar_english.concept_review_card TO 'northstar_app'@'%';"
        if role:c.sql(role,query)
        else:source_write(query)
    def migrate(value,name,content,recordings):
        b.command(out,name,[e['JAVA_HOME']+'/bin/java','-jar',str(jar),'--spring.main.web-application-type=none','--northstar.initialize-content=false','--northstar.content-root='+str(content),'--northstar.recording-root='+str(recordings)],value,workspace/'apps/api',private=True)
    def compare(before,after):
        for table,item in before.items():
            other=after[table];cols=item['columns'];pk=[cols.index(k) for k in item['primaryKey']];ids={tuple(row[i] for i in pk) for row in item['rows']}
            rows=[[row[other['columns'].index(col)] for col in cols] for row in other['rows']]
            if table=='flyway_schema_history':rows=[row for row in rows if tuple(row[i] for i in pk) in ids]
            assert rows==item['rows'],table+': old cells changed'
    def start_personal():
        local.start_process('api',[e['JAVA_HOME']+'/bin/java','-jar',str(PERSONAL/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--northstar.content-root='+str(paths['content']),'--northstar.recording-root='+str(paths['recordings'].parent)],PERSONAL/'apps/api',e,'personal-api')
        local.wait_health('http://127.0.0.1:8085/api/v1/health')
        cli=PERSONAL/'node_modules/next/dist/bin/next'
        local.start_process('web',['/opt/homebrew/opt/node@22/bin/node',str(cli),'start','--hostname','127.0.0.1','--port','3100'],PERSONAL/'apps/web',e,'personal-web')
        local.wait_health('http://127.0.0.1:3100/api/v1/health')
    try:
        for record in processes.values():b.stop_record(record)
        assert all(local.available(p) for p in [3100,8085])
        backup=private/'backup';backup.mkdir(mode=0o700)
        before=m.snapshot();b.save(backup/'source-snapshot.json',before)
        generated={}
        for line in m.sql("SELECT TABLE_NAME,COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND (EXTRA LIKE '%STORED GENERATED%' OR EXTRA LIKE '%VIRTUAL GENERATED%')").splitlines():
            table,column=line.split('\t');generated.setdefault(table,set()).add(column)
        clean=copy.deepcopy(before)
        for table,item in clean.items():
            keep=[i for i,col in enumerate(item['columns']) if col not in generated.get(table,set())]
            item['columns']=[item['columns'][i] for i in keep];item['rows']=[[row[i] for i in keep] for row in item['rows']]
        (backup/'restore.sql').write_text(m.restore_sql(clean))
        dump=b.command(out,'fresh-sql-backup',['docker','exec',m.CONTAINER,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --single-transaction --no-tablespaces --set-gtid-purged=OFF --hex-blob northstar_english'],e,private=True)
        (backup/'source.sql').write_bytes(dump.stdout)
        triggers=json.loads(m.sql("SELECT JSON_ARRAYAGG(JSON_OBJECT('name',TRIGGER_NAME,'timing',ACTION_TIMING,'event',EVENT_MANIPULATION,'table',EVENT_OBJECT_TABLE,'statement',ACTION_STATEMENT)) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()"))
        b.save(backup/'triggers.json',triggers)
        inventories={}
        for name,path in paths.items():
            inventories[name]=media.inventory(path);shutil.copytree(path,backup/name);assert media.inventory(backup/name)==inventories[name]
        b.save(backup/'media-manifest.json',inventories)
        assert m.snapshot()==before
        oldjar=PERSONAL/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'
        if oldjar.exists():shutil.copyfile(oldjar,private/'previous-api.jar')
        c.ROOT=ROOT;c.PRIVATE=private/'rehearsal';c.PRIVATE.mkdir();c.OUT=out/'rehearsal';c.OUT.mkdir();c.NAMESPACE='northstar-e1-release-'+run.lower();c.BACKUP=backup;c.PATCHED_JAR=jar
        port=3380
        while not c.available(port):port+=1
        assert port<3399;c.ROLES=['reserved'+str(i) for i in range(port-3313)]+['fresh']
        c.create('fresh');created=True;c.prepare_files('fresh');c.restore('fresh')
        state=c.verify('fresh');cred=b.read(c.PRIVATE/'fresh/credentials.json')
        c.sql('fresh',"SET GLOBAL log_bin_trust_function_creators=1; GRANT TRIGGER ON northstar_english.* TO 'northstar_migrator'@'%';")
        for trigger in triggers:
            statement='CREATE TRIGGER `'+trigger['name']+'` '+trigger['timing']+' '+trigger['event']+' ON `'+trigger['table']+'` FOR EACH ROW '+trigger['statement']
            c.sql('fresh','DELIMITER //\n'+statement+'//\nDELIMITER ;',private=True)
        compare(before,c.snapshot('fresh','restored'))
        isolated=dict(e,MYSQL_PORT=str(state['port']),DB_PASSWORD=cred['app'],DB_MIGRATION_PASSWORD=cred['migrator'])
        migrate(isolated,'rehearsal-migrate',c.PRIVATE/'fresh/content',c.PRIVATE/'fresh/recordings')
        app_grants('fresh');after_iso=c.snapshot('fresh','upgraded');compare(before,after_iso)
        assert c.sql('fresh','SELECT version FROM flyway_schema_history ORDER BY installed_rank DESC LIMIT 1',readonly=True).stdout.decode().strip()=='013.04'
        handle=c.start_api('fresh',True)
        try:
            assert health(handle[2])['migrationVersion']=='013.04'
            assert health(handle[2],'/lessons/demo-01')['versionId']=='demo-01-v2'
            health(handle[2],'/knowledge/concepts')
        finally:c.end_api('fresh',handle)
        assert c.snapshot('fresh','after-start')==after_iso
        b.save(out/'rehearsal-PASS.json',dict(status='PASS',oldCellsExact=True,oldTriggersRestored=len(triggers),restartExact=True,identity=state))
        assert m.snapshot()==before and all(media.inventory(path)==inventories[name] for name,path in paths.items())
        result['sourceMigrationAttempted']=True
        source_write("SET GLOBAL log_bin_trust_function_creators=1; GRANT TRIGGER ON northstar_english.* TO 'northstar_migrator'@'%';")
        migrate(e,'personal-migrate',paths['content'],paths['recordings'].parent);app_grants()
        after=m.snapshot();compare(before,after);b.save(private/'source-after.json',after)
        assert all(media.inventory(path)==inventories[name] for name,path in paths.items())
        assert m.sql("SELECT current_version_id FROM lesson WHERE id='demo-01'").strip()=='demo-01-v2'
        assert m.sql('SELECT COUNT(*) FROM import_entry').strip()=='0','No synthetic import fixtures on personal DB'
        nextdir=PERSONAL/'apps/web/.next'
        if nextdir.exists():nextdir.rename(private/'previous-web-build')
        shutil.copytree(workspace/'apps/web/.next',nextdir);shutil.copyfile(jar,oldjar)
        start_personal()
        for port in [8085,3100]:
            assert health(port)['migrationVersion']=='013.04'
            for path in ['/books','/lessons','/lessons/demo-01','/quiz?lessonId=demo-01&versionId=demo-01-v2','/reports','/knowledge/concepts']:health(port,path)
        assert m.snapshot()==after
        result.update(status='PASS',toVersion='013.04',oldCellsExact=True,mediaExact=True,demoCurrent='demo-01-v2',jarSha256=sha(oldjar),webBuildId=(nextdir/'BUILD_ID').read_text().strip(),backup=str(backup),services={name:b.read(PERSONAL/'.local'/(name+'.json')) for name in ['api','web']})
    finally:
        if created:c.stop('fresh')
        b.save(out/'result.json',result)
    print(json.dumps(result),flush=True)

if __name__=='__main__':
    os.umask(0o077)
    if sys.argv[1:]==['build']:build()
    elif len(sys.argv)==3 and sys.argv[1]=='execute':execute(sys.argv[2])
    else:raise SystemExit('build | execute RUN')
