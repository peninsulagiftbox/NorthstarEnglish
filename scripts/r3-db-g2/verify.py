#!/usr/bin/env python3
"""Isolated R3 G2 qualification. Creates fresh labelled resources only; no target option.
Run from the handoff: python3 scripts/r3-db-g2/verify.py --candidate SOURCE --predecessor JAR --fixtures DIR --recording FILE
No .env is read. Credentials stay in a private state directory, outside evidence.
"""
import argparse, base64, contextlib, hashlib, json, os, re, secrets, shutil, socket
import subprocess, sys, time, urllib.request, uuid, zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[2]
SCHEMA='northstar_phase01_test'
LEGACY='00000000-0000-4000-8000-000000000001'

def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,obj): p.write_text(json.dumps(obj,ensure_ascii=False,indent=2))
def port():
    with socket.socket() as s:s.bind(('127.0.0.1',0));return s.getsockname()[1]

class Run:
 def __init__(self,args):
    self.args=args; self.id=str(time.time_ns()); self.label='northstar-r3-db-g2-'+self.id
    self.state=ROOT/'.local/r3-db-g2'/self.id;self.state.mkdir(parents=True)
    self.out=ROOT/'docs/qa/phase10f/r3-db-g2'/self.id;self.out.mkdir(parents=True)
    self.java=Path(args.java_home)/'bin/java';self.env=dict(os.environ,JAVA_HOME=args.java_home)
    self.env['PATH']=str(self.java.parent)+':'+self.env['PATH']
    self.identities={};self.counter=0
    save(self.out/'arguments.json',vars(args))
    self.candidate=self.state/'candidate';(self.candidate/'apps').mkdir(parents=True)
    shutil.copytree(Path(args.candidate)/'apps/api',self.candidate/'apps/api',ignore=shutil.ignore_patterns('target'))
    shutil.copytree(Path(args.candidate)/'content',self.candidate/'content')
    shutil.copytree(ROOT/'content',self.candidate/'content',dirs_exist_ok=True)
    dependency=self.candidate/'apps/api/src/main/java/local/northstar/catalog/ContentImport.java'
    code=dependency.read_text().replace('Set.of("013.04","015.05","016.02").contains(version)','Set.of("013.04","015.05","016.02","019.03").contains(version)').replace('Set.of("015.05","016.02").contains(schema())','Set.of("015.05","016.02","019.03").contains(schema())')
    dependency.write_text(code)
    self.migrations=ROOT/'database/r3-g2'
    self.resources=self.candidate/'apps/api/src/main/resources/db/migration'
    shutil.rmtree(self.resources);shutil.copytree(self.migrations/'teaching',self.resources)
    self.runtime=self.state/'predecessor';self.runtime.mkdir()
    with zipfile.ZipFile(args.predecessor) as z:
      for name in z.namelist():
       if name.startswith(('BOOT-INF/lib/','BOOT-INF/classes/')):z.extract(name,self.runtime)
    self.cp=os.pathsep.join(str(p) for p in (self.runtime/'BOOT-INF/lib').glob('*.jar'))
    self.empty=self.state/'empty';self.empty.mkdir()
    save(self.out/'inputs.json',dict(candidate=args.candidate,predecessorSha256=sha(Path(args.predecessor)),java=str(self.java),campaign=self.label))
 def cmd(self,label,argv,env=None,input=None,expected=(0,),cwd=None,secret=False):
    self.counter+=1;stem=f'{self.counter:04d}-{label}'
    result=subprocess.run(argv,input=input,env=env or self.env,cwd=cwd,capture_output=True,timeout=900)
    log=self.out/(stem+'.log'); raw=result.stdout+b'\nSTDERR\n'+result.stderr
    for identity in self.identities.values():
      if 'password' in identity:raw=raw.replace(identity['password'].encode(),b'[REDACTED_ISOLATED_PASSWORD]')
    log.write_bytes(raw)
    with (self.out/'commands.jsonl').open('a') as f:f.write(json.dumps(dict(id=stem,argv='REDACTED bootstrap' if secret else argv,exitCode=result.returncode,log=log.name,sha256=sha(log)))+'\n')
    if result.returncode not in expected:raise RuntimeError(stem+' failed; '+str(log))
    return result
 def docker(self,*args,input=None,expected=(0,),secret=False):return self.cmd('docker-'+args[0],['docker',*args],input=input,expected=expected,secret=secret).stdout
 def sql(self,role,query,expected=(0,),secret=False):
    ident=self.identities[role]
    inspect=json.loads(subprocess.check_output(['docker','inspect',ident['container']]))[0]
    assert inspect['Config']['Labels']['local.northstar.campaign']==self.label
    return self.docker('exec','-i',ident['container'],'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot -N --batch --raw '+SCHEMA,input=query.encode(),expected=expected,secret=secret)
 def prepare(self,role):
    name=self.label+'-'+role;directory=self.state/role;directory.mkdir()
    password=secrets.token_hex(32);envfile=directory/'mysql.env'
    envfile.write_text('MYSQL_ROOT_PASSWORD='+password+'\n');envfile.chmod(0o600)
    number=port();container=self.docker('run','-d','--name',name,'--label','local.northstar.campaign='+self.label,'--env-file',str(envfile),'-p',f'127.0.0.1:{number}:3306','-v',name+'-data:/var/lib/mysql','mysql:8.4.9').decode().strip()
    self.identities[role]=dict(container=container,name=name,port=number,volume=name+'-data')
    for _ in range(180):
      r=subprocess.run(['docker','exec',container,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -N -e "SELECT 1"'],capture_output=True)
      if r.returncode==0:break
      time.sleep(.4)
    else:raise RuntimeError('mysql readiness '+role)
    bootstrap=f"CREATE DATABASE {SCHEMA} CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci; SET GLOBAL log_bin_trust_function_creators=1;"
    for user in ('app','migrator','importer'):bootstrap+=f"CREATE USER 'northstar_{user}'@'%' IDENTIFIED BY '{password}'; GRANT ALL ON {SCHEMA}.* TO 'northstar_{user}'@'%';"
    self.docker('exec','-i',container,'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot',input=bootstrap.encode(),secret=True)
    ident=self.identities[role];ident['uuid']=self.sql(role,'SELECT @@server_uuid').decode().strip()
    ident['version']=self.sql(role,'SELECT VERSION()').decode().strip();ident['password']=password
    for name in ('media','recordings'): (directory/name).mkdir()
    save(self.out/'identities.json',{k:{i:v for i,v in x.items() if i!='password'} for k,x in self.identities.items()})
    return role
 def start(self,role):
    self.docker('start',self.identities[role]['container'])
    for _ in range(180):
      p=subprocess.run(['docker','exec',self.identities[role]['container'],'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "SELECT 1"'],capture_output=True)
      if p.returncode==0:
        self.sql(role,'SET GLOBAL log_bin_trust_function_creators=1');return
      time.sleep(.4)
    raise RuntimeError('restart readiness '+role)
 def env_for(self,role,route='teaching'):
    d=self.identities[role];directory=self.state/role
    return dict(self.env,MYSQL_PORT=str(d['port']),DB_NAME=SCHEMA,DB_PASSWORD=d['password'],DB_MIGRATION_PASSWORD=d['password'],DB_IMPORT_PASSWORD=d['password'],NORTHSTAR_IMPORT_DB_UUID=d['uuid'],NORTHSTAR_EXPECTED_DB_UUID=d['uuid'],NORTHSTAR_DB_TEST='1',NORTHSTAR_CONTENT_ROOT=str(directory/'media'),NORTHSTAR_RECORDING_ROOT=str(directory/'recordings'),NORTHSTAR_IMPORT_MEDIA_ROOT=str(directory/'media'),NORTHSTAR_IMPORT_RUNTIME=str(self.runtime),API_PORT=str(port()),WEB_PORT='3196',SPRING_FLYWAY_LOCATIONS='filesystem:'+str(self.migrations/route),R3_MIGRATIONS=str(self.migrations/route),NORTHSTAR_EMPTY_MIGRATIONS=str(self.empty))
 def migrate(self,role,target=None,route='teaching',expected=(0,)):
    if target!='0' and self.sql(role,'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()').strip()==b'0':
      self.migrate(role,'0',route)
      self.sql(role,"CREATE TABLE project_identity(project_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3))); INSERT INTO project_identity(project_key) VALUES('northstar-english-local-v1')")
    return self.cmd('flyway-'+role+'-'+str(target),[str(self.java),'-cp',self.cp,str(ROOT/'scripts/r3-db-g2/Migrate.java')]+([target] if target else []),env=self.env_for(role,route),expected=expected)
 def history(self,role,label):
    value=self.sql(role,'SELECT installed_rank,version,script,checksum,success FROM flyway_schema_history ORDER BY installed_rank')
    (self.out/(label+'-history.tsv')).write_bytes(value);return value
 def snapshot(self,role,label):
    rows=self.sql(role,"SELECT TABLE_NAME,COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,ORDINAL_POSITION").decode().splitlines();cols={}
    for line in rows:
      table,column=line.split('\t');cols.setdefault(table,[]).append(column)
    result={}
    for table,columns in cols.items():
      if table=='flyway_schema_history':continue
      result[table]={'columns':columns,'rows':sorted(self.sql(role,'SELECT '+','.join('HEX(`'+c+'`)' for c in columns)+' FROM `'+table+'`').decode().splitlines())}
    save(self.out/(label+'-cells.json'),result);return result
 def compare(self,before,after,label,owner_map=True):
    count=0
    for table,old in before.items():
      now=after[table];positions=[now['columns'].index(c) for c in old['columns']];projected=[]
      for line in now['rows']:
       cells=line.split('\t');values=[cells[i] for i in positions]
       if owner_map and 'owner_key' in old['columns']:
        i=old['columns'].index('owner_key')
        if values[i]==LEGACY.encode().hex().upper():values[i]=b'local'.hex().upper()
       projected.append('\t'.join(values))
      assert sorted(projected)==old['rows'],label+': '+table
      count+=len(old['rows'])*len(old['columns'])
    save(self.out/(label+'-comparison.json'),dict(status='PASS',tables=len(before),cells=count,ownerMapping='local -> reserved UUID only' if owner_map else None))
 def integrity(self,role,label):
    raw=self.sql(role,"SELECT TABLE_NAME,CONSTRAINT_NAME,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND REFERENCED_TABLE_NAME IS NOT NULL ORDER BY TABLE_NAME,CONSTRAINT_NAME,ORDINAL_POSITION")
    (self.out/(label+'-foreign-keys.tsv')).write_bytes(raw);groups={}
    for line in raw.decode().splitlines():
      table,name,col,parent,pcol=line.split('\t');groups.setdefault((table,name,parent),[]).append((col,pcol))
    for (table,name,parent),columns in groups.items():
      condition=' AND '.join('c.`'+a+'`=p.`'+b+'`' for a,b in columns)
      nonnull=' AND '.join('c.`'+a+'` IS NOT NULL' for a,b in columns)
      q=f'SELECT COUNT(*) FROM `{table}` c WHERE {nonnull} AND NOT EXISTS (SELECT 1 FROM `{parent}` p WHERE {condition})'
      assert self.sql(role,q).strip()==b'0',name
    (self.out/(label+'-indexes.tsv')).write_bytes(self.sql(role,"SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,SEQ_IN_INDEX,COLUMN_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX"))
    save(self.out/(label+'-integrity.json'),dict(status='PASS',foreignKeys=len(groups)))
 def backup(self,role,label):
    container=self.identities[role]['container'];common=['exec',container,'sh','-c']
    dump=self.docker(*common,'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --single-transaction --skip-triggers --set-gtid-purged=OFF --skip-comments --hex-blob --skip-add-drop-table '+SCHEMA)
    triggers=self.docker(*common,'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --no-data --no-create-info --triggers --set-gtid-purged=OFF --skip-comments '+SCHEMA)
    (self.out/(label+'.sql')).write_bytes(dump);(self.out/(label+'-triggers.sql')).write_bytes(triggers)
    shutil.make_archive(str(self.out/(label+'-media')),'zip',self.state/role/'media')
    shutil.make_archive(str(self.out/(label+'-recordings')),'zip',self.state/role/'recordings')
    return dump,triggers,label
 def restore(self,role,backup):
    dump,triggers,label=backup;deferred=[]
    def remove_checks(raw):
      raw=re.sub(rb'/\*!40014 SET [^;]*FOREIGN_KEY_CHECKS[^;]*\*/;',b'',raw)
      assert b'FOREIGN_KEY_CHECKS' not in raw;return raw
    def defer(match):
      table=match.group(1).decode();kept=[]
      for line in match.group(2).decode().splitlines():
       if 'FOREIGN KEY' in line:deferred.append(f'ALTER TABLE `{table}` ADD '+line.strip().rstrip(',')+';')
       else:kept.append(line)
      return b'CREATE TABLE `'+match.group(1)+b'` ('+'\n'.join(kept).rstrip().rstrip(',').encode()+b'\n) ENGINE='
    restored=re.sub(rb'CREATE TABLE `([^`]+)` \((.*?)\) ENGINE=',defer,remove_checks(dump),flags=re.S)
    restored+=('\n'+'\n'.join(deferred)+'\n').encode()+remove_checks(triggers)
    (self.out/(role+'-checked-restore.sql')).write_bytes(restored)
    assert self.sql(role,'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()').strip()==b'0'
    self.sql(role,restored.decode())
    for kind in ('media','recordings'):
      with zipfile.ZipFile(self.out/(label+'-'+kind+'.zip')) as z:z.extractall(self.state/role/kind)
 def seed(self,role,target):
    env=self.env_for(role);shutil.copytree(ROOT/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
    jar=self.args.predecessor if int(target.split('.')[0])<16 else str(self.candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')
    self.cmd('seed-'+role,[str(self.java),'-jar',jar,'--spring.main.web-application-type=none','--spring.flyway.target='+target,'--northstar.initialize-content=true'],env=env)
 def publish(self,role):
    env=self.env_for(role)
    # Classes and libraries extracted from the immutable predecessor jar.
    cp=str(self.runtime/'BOOT-INF/classes')+os.pathsep+self.cp
    for name in ('a','b'):
      bundle=str(Path(self.args.fixtures)/name);cmd=[str(self.java),'-cp',cp,'local.northstar.catalog.ContentImportCli']
      plan=self.cmd('import-plan-'+name,cmd+['dry-run',bundle],env=env).stdout
      path=self.state/(role+'-'+name+'-plan.json');path.write_bytes(plan)
      planhash=json.loads(plan.decode().splitlines()[-1])['planHash']
      self.cmd('import-apply-'+name,cmd+['apply',bundle,str(path),planhash],env=env)
      self.cmd('import-publish-'+name,cmd+['publish',bundle,str(uuid.uuid4()),'null','synthetic-R3-DB-NOT-human-review'],env=env)
 @contextlib.contextmanager
 def service(self,role,target,modern=False,route='teaching'):
    env=self.env_for(role,route);log=(self.out/(role+'-api-'+str(time.time_ns())+'.log')).open('wb')
    jar=str(self.candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar') if modern else self.args.predecessor
    p=subprocess.Popen([str(self.java),'-jar',jar,'--spring.flyway.target='+target],env=env,stdout=log,stderr=subprocess.STDOUT)
    base='http://127.0.0.1:'+env['API_PORT']+'/api/v1'
    try:
      for _ in range(150):
       assert p.poll() is None,'API exited '+role
       try:
        with urllib.request.urlopen(base+'/health',timeout=2) as r:health=json.load(r)
        assert health['migrationVersion']==target,health;break
       except OSError:time.sleep(.3)
      else:raise RuntimeError('API not ready')
      yield base,env
    finally:
      p.terminate()
      try:p.wait(timeout=20)
      except subprocess.TimeoutExpired:p.kill();p.wait()
      log.close()
 def request(self,base,path,body=None,method=None,cookie=None):
    headers={'Origin':'http://127.0.0.1:3196','Content-Type':'application/json','X-Northstar-Request':'local-workspace'}
    if cookie:headers['Cookie']=cookie
    req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),headers=headers,method=method)
    try: response=urllib.request.urlopen(req,timeout=20)
    except urllib.error.HTTPError as error:
      (self.out/('http-error-'+str(time.time_ns())+'.txt')).write_bytes(error.read());raise
    with response:
      raw=response.read();result=json.loads(raw) if raw else {};cookie_out=response.headers.get('Set-Cookie')
    with (self.out/'http.jsonl').open('a') as out:out.write(json.dumps(dict(path=path,method=method or ('POST' if body else 'GET'),result=result),ensure_ascii=False)+'\n')
    return result,cookie_out
 def historical_business(self,role,target,teaching=False):
    self.sql(role,"INSERT INTO vocabulary_favorite(knowledge_point_id,favorite) SELECT id,TRUE FROM knowledge_point")
    with self.service(role,target) as (base,env):
      common=dict(lessonId='demo-01',versionId='demo-01-v2',sentenceId='demo-01-v2-s06',clientOccurredAt='2026-11-15T00:00:00Z')
      attempt,_=self.request(base,'/exercises/demo-01-v2-s06-dictation/attempts',dict(common,eventId=str(uuid.uuid4()),text='Please put them behind the blue bench.',audioPlayed=True,answerExposed=False))
      self.request(base,'/writing/draft',dict(lessonId='demo-01',versionId='demo-01-v2',text='Please put a plant beside the bench.',rowVersion=0),'PUT')
      revision,_=self.request(base,'/writing/revisions',dict(eventId=str(uuid.uuid4()),lessonId='demo-01',versionId='demo-01-v2',text='Please put a plant beside the bench.',draftVersion=1,parentRevisionId=None))
      audio=Path(self.args.recording).read_bytes()
      upload,_=self.request(base,'/recordings',dict(common,eventId=str(uuid.uuid4()),createdAt='2026-11-15T00:00:00Z',mimeType='audio/webm',durationMs=1000,audioBase64=base64.b64encode(audio).decode()))
      if teaching:
       self.request(base,'/teaching/instances',dict(eventId=str(uuid.uuid4()),planId='plan-b',selectedTaskIds=['plan-b-recording']))
    # Explicit administrative fixture, not a learner mastery claim. Demo has no concept projection.
    self.sql(role,"INSERT INTO knowledge_concept(id,kind,canonical_key,sense_key) VALUES ('r3-db-fixture-concept','vocabulary','r3-db-fixture','restore-only'); INSERT INTO concept_review_card(id,concept_id,prompt_kind,protocol_version) VALUES (UUID(),'r3-db-fixture-concept','meaning_recall','concept_review_v1')")
    counts={table:int(self.sql(role,'SELECT COUNT(*) FROM '+table).strip()) for table in ('exercise_attempt','writing_revision','personal_recording','concept_review_card')}
    if teaching:counts['plan_instance']=int(self.sql(role,'SELECT COUNT(*) FROM plan_instance').strip())
    assert all(counts.values()),counts;save(self.out/(role+'-nonempty.json'),counts)
 def build(self):
    agent=Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar'
    self.cmd('candidate-package',[str(self.candidate/'apps/api/mvnw'),'-o','-f',str(self.candidate/'apps/api/pom.xml'),'-DskipTests','package'],cwd=self.candidate)
    self.agent=agent
 def tests(self,role,route='teaching'):
    from permissions import grant
    grant(self,role)
    env=self.env_for(role,route)
    env.update(NORTHSTAR_TEACHING_SAMPLES=self.args.fixtures,NORTHSTAR_TEACHING_RECORDING=self.args.recording,NORTHSTAR_TEST_AUDIO=str(ROOT/'fixtures/test-tone.mp3' if (ROOT/'fixtures/test-tone.mp3').exists() else ROOT/'.local/phase10b2/audio/original-test-tone.mp3'),NORTHSTAR_AUDIO_FIXTURES=str(ROOT/'fixtures/audio/manifest.json' if (ROOT/'fixtures/audio/manifest.json').exists() else ROOT/'.local/phase10c1/audio/manifest.json'))
    test='TeachingIntegrationTest,TeachingContractTest,EvidencePolicyTest' if role.startswith('teachingtest') else 'ExerciseIntegrationTest,PracticeIntegrationTest,QuizReviewIntegrationTest,RecordingLegacyPathTest,PasswordHasherTest'
    self.cmd('business-'+role,[str(self.candidate/'apps/api/mvnw'),'-o','-f',str(self.candidate/'apps/api/pom.xml'),'-Dtest='+test,'-DargLine=-javaagent:'+str(self.agent),'test'],env=env,cwd=self.candidate)
    dst=self.out/(role+'-surefire-'+str(self.counter));shutil.copytree(self.candidate/'apps/api/target/surefire-reports',dst)
 def run(self):
    self.build()
    a=self.prepare('a-unexecuted');self.migrate(a,'013.04');self.seed(a,'013.04');self.historical_business(a,'013.04')
    before=self.snapshot(a,'a-before');self.history(a,'a-before');backup=self.backup(a,'pre014-backup')
    # Immutable original failure on real nonempty data; retain failed history and partial DDL.
    failure=self.migrate(a,route='account',expected=(1,));assert b'1553' in failure.stdout+failure.stderr
    self.history(a,'d-failed');self.integrity(a,'d-failed');self.snapshot(a,'d-failed')
    assert b'\t0\n' in self.history(a,'d-failed-verified')
    d=self.prepare('d-restored');self.restore(d,backup);self.compare(before,self.snapshot(d,'d-restored-before'),'d-restore-exact',False)
    self.migrate(d);self.compare(before,self.snapshot(d,'d-upgraded'),'d-upgrade');self.migrate(d,'validate');self.migrate(d);self.integrity(d,'d-upgraded')
    # Independent A path: no failed DDL/history is transferred.
    a2=self.prepare('a-supported');self.restore(a2,backup);self.migrate(a2);self.compare(before,self.snapshot(a2,'a-upgraded'),'a-upgrade');self.integrity(a2,'a-upgraded')
    b=self.prepare('b-teaching');self.migrate(b,'015.05');self.seed(b,'015.05');self.publish(b);self.historical_business(b,'015.05',True)
    bbefore=self.snapshot(b,'b-before');self.history(b,'b-before');self.migrate(b);self.compare(bbefore,self.snapshot(b,'b-after'),'b-upgrade');self.integrity(b,'b-upgraded')
    # A legitimately successful original account history requires FK support indexes.
    c=self.prepare('c-account');self.restore(c,backup)
    self.sql(c,'CREATE INDEX ix_favorite_knowledge ON vocabulary_favorite(knowledge_point_id); CREATE INDEX ix_reading_progress_exercise ON reading_progress(exercise_id); CREATE INDEX ix_writing_draft_task ON writing_draft(task_id); CREATE INDEX ix_quiz_progress_version ON quiz_progress(version_id); CREATE INDEX ix_writing_revision_task ON writing_revision(task_id);')
    self.migrate(c,'014.01',route='account');self.history(c,'c-account-original-success');cbefore=self.snapshot(c,'c-before')
    rejected=self.migrate(c,'validate',route='teaching',expected=(1,));assert b'checksum' in rejected.stdout+rejected.stderr
    self.migrate(c,route='account');self.compare(cbefore,self.snapshot(c,'c-after'),'c-upgrade',False);self.integrity(c,'c-upgraded')
    # Back up final canonical nonempty DB, restore all schema/data/media into another new volume.
    final=self.snapshot(b,'final-before-backup');h=self.history(b,'final-before-backup');finalbackup=self.backup(b,'final-backup')
    r=self.prepare('restore-final');self.restore(r,finalbackup);self.compare(final,self.snapshot(r,'final-restored'),'final-restore-exact',False);assert self.history(r,'final-restored')==h
    self.migrate(r,'validate');self.integrity(r,'final-restored');self.docker('restart',self.identities[r]['container'])
    for _ in range(120):
      q=subprocess.run(['docker','exec',self.identities[r]['container'],'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "SELECT 1"'],capture_output=True)
      if q.returncode==0:break
      time.sleep(.5)
    self.compare(final,self.snapshot(r,'final-restarted'),'final-restart-exact',False);self.migrate(r)
    # Existing real integration tests on each supported final lineage.
    for role,route in [('businesstest','teaching'),('teachingtest','teaching'),('accounttest','account')]:
      t=self.prepare(role)
      if route=='account':
       self.restore(t,backup);self.sql(t,'CREATE INDEX ix_favorite_knowledge ON vocabulary_favorite(knowledge_point_id); CREATE INDEX ix_reading_progress_exercise ON reading_progress(exercise_id); CREATE INDEX ix_writing_draft_task ON writing_draft(task_id); CREATE INDEX ix_quiz_progress_version ON quiz_progress(version_id); CREATE INDEX ix_writing_revision_task ON writing_revision(task_id);');self.migrate(t,route=route)
      else:self.migrate(t);self.seed(t,'019.03')
      self.tests(t,route)
      self.docker('stop',self.identities[t]['container'])
    from qualify import qualify
    qualify(self)
    save(self.out/'RESULT.json',dict(MYSQL_1553_FIXED=True,MIGRATION_HISTORY_MATRIX_STATUS='PASS',PERF_INDEX_MIGRATIONS_STATUS='PASS',NONEMPTY_UPGRADE_STATUS='PASS',RESTORE_STATUS='PASS',DB_INTEGRATION_READY=True,TARGET_HISTORY_NOT_VERIFIED=True,evidence=str(self.out)))
    print(self.out,flush=True)

def main():
 p=argparse.ArgumentParser();p.add_argument('--candidate',required=True);p.add_argument('--predecessor',required=True);p.add_argument('--fixtures',required=True);p.add_argument('--recording',required=True);p.add_argument('--java-home',default=os.environ.get('JAVA_HOME',str(next((ROOT/'.local/jdk21').glob('*/Contents/Home'),Path('/missing-jdk21')))));args=p.parse_args()
 r=Run(args);print('Evidence:',r.out,flush=True)
 try:r.run()
 except Exception as error:
    save(r.out/'RESULT.json',dict(DB_INTEGRATION_READY=False,error=str(error),TARGET_HISTORY_NOT_VERIFIED=True));raise
 finally:
    for d in r.identities.values():
      try:r.docker('stop',d['container'])
      except Exception:pass
    # Volumes and failed evidence are deliberately retained.
if __name__=='__main__':main()
