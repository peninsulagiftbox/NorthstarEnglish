"""Exercise assessment's trusted hint-observation path; no nonexistent hint UI is claimed."""
from pathlib import Path
import sys,json,os,socket,http.cookiejar,urllib.request
from uuid import uuid4
sys.path.insert(0,str(Path(__file__).parent));import run as q
runtime=q.module('qa_runtime',Path(__file__).parent/'runtime.py');e2e=q.module('qa_e2e',q.ROOT/'scripts/phase10f-r3-e2e.py')
identity=json.loads((q.OUT/'r3-browser-result.json').read_text())['identity'];role=identity['name'].removeprefix(q.f.isolated.LABEL+'-');env=q.f.target(role)
for var in ('API_PORT','WEB_PORT'):
 with socket.socket() as s:s.bind(('127.0.0.1',0));env[var]=str(s.getsockname()[1])
env['NORTHSTAR_R1_TEST_CLOCK']=str(q.f.r.STATE/'browser-clock.txt');cp=os.pathsep.join([str(q.ROOT/'apps/api/target/test-classes'),str(q.ROOT/'apps/api/target/classes'),(q.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()]);app=[env['JAVA_HOME']+'/bin/java','-cp',cp,'local.northstar.teaching.IsolatedTeachingServer'];trail=[];opener=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
with runtime.services(env,label='qa-hint',api_command=app) as base:
 def request(path,data=None):
  with opener.open(urllib.request.Request(base+'/api/v1'+path,data=None if data is None else json.dumps(data).encode(),headers={'Content-Type':'application/json','Origin':'http://127.0.0.1:'+env['WEB_PORT'],'X-Northstar-Request':'local-workspace'})) as r:
   result=json.load(r);trail.append({'path':path,'status':r.status,'result':result});return result
 account=request('/auth/login',{'email':'r3-qa@example.invalid','password':e2e.TEST_PASSWORD})
 sql="INSERT INTO assessment_observation(id,owner_key,version_id,exercise_id,kind) SELECT '%s','%s','teaching-a-v2',exercise_id,'hint' FROM exercise_set_item WHERE set_id='teaching-a-v2-quiz' ORDER BY ordinal LIMIT 1"%(str(uuid4()),account['id'])
 (q.OUT/'hint-observation-fixture.sql').write_text(sql);q.f.isolated.sql(role,sql,schema='northstar_phase01_test')
 instance=request('/teaching/instances',{'eventId':str(uuid4()),'planId':'plan-a-v2','selectedTaskIds':[]});session=request('/teaching/assessments',{'eventId':str(uuid4()),'instanceId':instance['id'],'taskId':'plan-a-v2-quiz'});submit=request('/teaching/assessments/'+session['id']+'/submissions',{'eventId':str(uuid4()),'answers':{x['id']:x['options'][0]['id'] for x in session['questions']}})
 rows=q.f.isolated.sql(role,"SELECT c.attempt_id,c.hint_used FROM attempt_context c JOIN quiz_run_item i ON i.attempt_id=c.attempt_id WHERE i.run_id='%s'"%submit['runId'],schema='northstar_phase01_test').decode().splitlines();assert rows and all(x.endswith('\t1') for x in rows)
 report=request('/teaching/reports?lessonId=teaching-a&versionId=teaching-a-v2');ids={x.split('\t')[0] for x in rows};assert ids<= {x['evidenceId'] for x in report['transfer']['exclusions'] if x['reason']=='exposed_or_prompted'}
 (q.OUT/'hint-results.json').write_text(json.dumps({'passed':True,'checks':['trusted-hint-assessment-propagation'],'identity':identity,'http':trail,'attempts':rows,'limitation':'No assessment hint UI exists; trusted server observation is an explicit synthetic fixture.'},indent=2))
 print('PASS trusted hint -> actual assessment -> persisted hint_used -> report exclusion')
