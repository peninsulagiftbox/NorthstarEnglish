import json,os,subprocess,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2]; private=root/'.local/qa-p1-retest'; out=root/'qa/phase10d2-p1-retest/evidence'; src=private/'d02-p1/source'; main=Path('/Users/wangshiqi/Project/NorthstarEnglish')
env=json.loads((private/'env.json').read_text())
def run(label,args,inp=None,e=env):
 p=subprocess.run(args,input=inp,env=e,text=True,capture_output=True); text=p.stdout+p.stderr
 for k,v in env.items():
  if 'PASSWORD' in k and v:text=text.replace(v,'<REDACTED>')
 (out/(label+'.log')).write_text(text)
 with (out/'commands.jsonl').open('a') as f:f.write(json.dumps({'label':label,'argv':args,'exit_code':p.returncode})+'\n')
 print(label,p.returncode,flush=True)
 if p.returncode:sys.exit(p.returncode)
info=json.loads(subprocess.check_output(['docker','inspect','northstar-qa-p1-retest-20261102']))[0];assert info['Config']['Labels']['northstar.qa']=='p1-retest'
rpw=next(x.split('=',1)[1] for x in info['Config']['Env'] if x.startswith('MYSQL_ROOT_PASSWORD='))
sql="DROP DATABASE northstar_phase01_test; CREATE DATABASE northstar_phase01_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci; CREATE TABLE northstar_phase01_test.project_identity(project_key VARCHAR(64) CHARACTER SET ascii COLLATE ascii_bin PRIMARY KEY,created_at DATETIME(3) NOT NULL DEFAULT (UTC_TIMESTAMP(3))); INSERT INTO northstar_phase01_test.project_identity(project_key) VALUES ('northstar-english-local-v1');"
run('bootstrap-corrected',['/usr/local/mysql/bin/mysql','--protocol=TCP','-h127.0.0.1','-P3374','-uroot'],sql,dict(env,MYSQL_PWD=rpw))
jar=main/'output/review/northstar-phase10d2-p1-candidate.jar'
run('initialize',[''+env['JAVA_HOME']+'/bin/java','-jar',str(jar),'--spring.main.web-application-type=none','--northstar.initialize-content=true'])
run('regression',[str(src/'apps/api/mvnw'),'-f',str(src/'apps/api/pom.xml'),'test','-Dtest=ConceptReviewIntegrationTest,KnowledgeSourcesIntegrationTest,QuizScaleIntegrationTest,QuizReportR1IntegrationTest'])
run('db-after',['/usr/local/mysql/bin/mysql','--protocol=TCP','-h127.0.0.1','-P3374','-uroot','-N','--batch','northstar_phase01_test'],"SELECT VERSION(),@@server_uuid; SELECT version,success FROM flyway_schema_history ORDER BY installed_rank; SELECT (SELECT COUNT(*) FROM concept_review_card),(SELECT COUNT(*) FROM concept_review_source),(SELECT COUNT(*) FROM concept_review_result),(SELECT COUNT(*) FROM exercise_attempt);",dict(env,MYSQL_PWD=rpw))
