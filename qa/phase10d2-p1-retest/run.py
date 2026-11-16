import hashlib,json,os,secrets,shutil,socket,subprocess,time
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
PRIVATE=ROOT/'.local/qa-p1-retest'
OUT=ROOT/'qa/phase10d2-p1-retest/evidence'
SOURCE=PRIVATE/'d02-p1/source'
MAIN=Path('/Users/wangshiqi/Project/NorthstarEnglish')
NAME='northstar-qa-p1-retest-20261102'
PORT=3374
def run(label,args,env=None,stdin=None):
    p=subprocess.run(args,input=stdin,env=env,capture_output=True,text=True)
    s=p.stdout+p.stderr
    for v in creds.values():s=s.replace(v,'<REDACTED>')
    (OUT/(label+'.log')).write_text(s)
    with (OUT/'commands.jsonl').open('a') as f:f.write(json.dumps({'label':label,'exit_code':p.returncode,'argv':args if label not in ('create','bootstrap') else [label,'credentials omitted']})+'\n')
    print(label,p.returncode,flush=True)
    if p.returncode:raise RuntimeError(label+' failed; see log')
    return p.stdout
creds={k:secrets.token_hex(32) for k in ('root','app','migrator')}
OUT.mkdir(parents=True,exist_ok=True)
existing=subprocess.run(['docker','inspect',NAME],capture_output=True,text=True)
if existing.returncode==0:
    info=json.loads(existing.stdout)[0]
    assert info['Config']['Labels']['northstar.qa']=='p1-retest'
    creds['root']=next(x.split('=',1)[1] for x in info['Config']['Env'] if x.startswith('MYSQL_ROOT_PASSWORD='))
else:
    with socket.socket() as s:s.bind(('127.0.0.1',PORT))
jar=MAIN/'output/review/northstar-phase10d2-p1-candidate.jar'
assert hashlib.sha256(jar.read_bytes()).hexdigest()=='771a72e8ea66304ebfb2e4b5e873d759c60a176fc2dd09fdfe31648da7ff92c6'
if existing.returncode!=0:run('create',['docker','run','-d','--name',NAME,'--label','northstar.qa=p1-retest','-p',f'127.0.0.1:{PORT}:3306','-e','MYSQL_ROOT_PASSWORD='+creds['root'],'-v',NAME+'-data:/var/lib/mysql','sha256:c36050afdca850f23cef85703f84c7531a5ae155a11b5ee1c60acb09937c4084'])
def sql(q):
    e=dict(os.environ,MYSQL_PWD=creds['root'])
    return run('sql-'+str(time.time_ns()),['/usr/local/mysql/bin/mysql','--protocol=TCP','-h127.0.0.1','-P'+str(PORT),'-uroot','-N','--batch','--raw'],e,q)
for _ in range(80):
    p=subprocess.run(['docker','exec',NAME,'mysqladmin','ping','--silent'],capture_output=True)
    if p.returncode==0:
        probe=subprocess.run(['/usr/local/mysql/bin/mysql','--protocol=TCP','-h127.0.0.1','-P'+str(PORT),'-uroot','-N','-e','SELECT 1'],env=dict(os.environ,MYSQL_PWD=creds['root']),capture_output=True)
        if probe.returncode==0:break
    time.sleep(.5)
sql("CREATE DATABASE northstar_phase01_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci; CREATE TABLE northstar_phase01_test.project_identity(project_key VARCHAR(64) PRIMARY KEY,created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3))); INSERT INTO northstar_phase01_test.project_identity(project_key) VALUES ('northstar-english-local-v1'); CREATE USER 'northstar_app'@'%' IDENTIFIED BY '"+creds['app']+"'; CREATE USER 'northstar_migrator'@'%' IDENTIFIED BY '"+creds['migrator']+"'; GRANT ALL ON northstar_phase01_test.* TO 'northstar_migrator'@'%'; GRANT SELECT,INSERT,UPDATE,DELETE ON northstar_phase01_test.* TO 'northstar_app'@'%'; SET GLOBAL log_bin_trust_function_creators=1;")
ident=sql('SELECT VERSION(),@@server_uuid;').strip().split('\t')
identity={'container':NAME,'port':PORT,'schema':'northstar_phase01_test','version':ident[0],'uuid':ident[1]}
(OUT/'identity.json').write_text(json.dumps(identity,indent=2))
content=PRIVATE/'content';content.mkdir(exist_ok=True)
shutil.copytree(ROOT/'.local/qa-r3/content/demo-01',content/'demo-01',dirs_exist_ok=True)
jhome=MAIN/'.local/jdk21/jdk-21.0.12.1+1/Contents/Home'
env={k:v for k,v in os.environ.items() if not k.startswith(('SPRING_','NORTHSTAR_'))}
env.update(JAVA_HOME=str(jhome),DB_NAME=identity['schema'],MYSQL_PORT=str(PORT),DB_PASSWORD=creds['app'],DB_MIGRATION_PASSWORD=creds['migrator'],NORTHSTAR_DB_TEST='1',NORTHSTAR_EXPECTED_DB_UUID=identity['uuid'],NORTHSTAR_CONTENT_ROOT=str(content),NORTHSTAR_RECORDING_ROOT=str(PRIVATE/'recordings'),NORTHSTAR_TEST_AUDIO=str(MAIN/'.local/phase10b2/audio/original-test-tone.mp3'),WEB_PORT='3196',API_PORT='8189')
(PRIVATE/'env.json').write_text(json.dumps(env));(PRIVATE/'env.json').chmod(0o600)
run('initialize',[str(jhome/'bin/java'),'-jar',str(jar),'--spring.main.web-application-type=none','--northstar.initialize-content=true'],env)
run('regression',[str(SOURCE/'apps/api/mvnw'),'-f',str(SOURCE/'apps/api/pom.xml'),'test','-Dtest=ConceptReviewIntegrationTest,KnowledgeSourcesIntegrationTest,QuizScaleIntegrationTest,QuizReportR1IntegrationTest'],env)
sql('USE northstar_phase01_test; SELECT version,success FROM flyway_schema_history ORDER BY installed_rank; SELECT COUNT(*) FROM concept_review_card; SELECT COUNT(*) FROM concept_review_source; SELECT COUNT(*) FROM concept_review_result; SELECT COUNT(*) FROM exercise_attempt;')
