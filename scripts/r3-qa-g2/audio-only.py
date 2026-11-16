from pathlib import Path
import os,sys,json,shutil,hashlib,socket,urllib.request,http.cookiejar
from uuid import uuid4
sys.path.insert(0,str(Path(__file__).parent));import run as q
runtime=q.module('qa_runtime',Path(__file__).parent/'runtime.py');e2e=q.module('qa_e2e',q.ROOT/'scripts/phase10f-r3-e2e.py');prior=q.module('qa_prior',q.ROOT/'scripts/phase10f-r1-e2e.py');fixtures=q.module('qa_fixtures',q.ROOT/'scripts/phase10f-r1-fixtures.py')
identity=json.loads((q.OUT/'r3-browser-result.json').read_text())['identity'];role=identity['name'].removeprefix(q.f.isolated.LABEL+'-');env=q.f.target(role)
for var in ('API_PORT','WEB_PORT'):
 with socket.socket() as s:s.bind(('127.0.0.1',0));env[var]=str(s.getsockname()[1])
# Copy A with unchanged question text/context/scenario; only audio bytes differ, apart from version IDs and transfer-purpose test metadata.
bundles=q.f.r.STATE/('audio-only-bundles-'+str(__import__('time').time_ns()));target=bundles/'a2';source=q.ROOT/'.local/phase10f/samples/a'
target.mkdir(parents=True)
for p in source.rglob('*'):
 if p.is_file():
  t=target/str(p.relative_to(source)).replace('teaching-a-v1','teaching-a-v2');t.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,t)
raw=(source/'package.json').read_text().replace('teaching-a-v1','teaching-a-v2').replace('plan-a','plan-a-v2');content=json.loads(raw);manifest=json.loads((source/'manifest.json').read_text().replace('teaching-a-v1','teaching-a-v2'));content['version']['number']=content['learningPlan']['planVersion']=2
for t in content['learningTasks']:
 if t.get('assessmentPurpose')=='immediate':t['assessmentPurpose']='transfer'
for s in content['exerciseSets']:
 if s.get('purpose')=='immediate':s['purpose']='transfer'
from attenuate_mp3 import attenuate
changes=[]
for asset in content['audioAssets']:
 path=target/asset['storageKey'];old=path.read_bytes();audio=attenuate(old)
 changes.append({'path':str(path.relative_to(target)),'oldSha256':hashlib.sha256(old).hexdigest(),'newSha256':hashlib.sha256(audio).hexdigest(),'change':'Layer III global_gain -4; same frames, duration, speech and transcript'})
 path.write_bytes(audio);asset['sha256']=hashlib.sha256(audio).hexdigest();asset['byteSize']=len(audio);asset['alignment']['audioSha256']=asset['sha256']
 q.record('audio-only-decode',['/usr/bin/afconvert','-f','WAVE','-d','LEI16','-c','1',str(path),str(bundles/'attenuated.wav')],env)
for source_record in content['sources']:
 if source_record.get('medium')=='audio':
  source_record['sha256']=hashlib.sha256((target/source_record['sourceRef']).read_bytes()).hexdigest();manifest['sourceInventory'][source_record['id']]['sha256']=source_record['sha256']
fixtures.save(target,content,manifest)
prior.command=lambda e,n,args:q.record('audio-only-'+n,args,env=e,cwd=q.ROOT).stdout.decode();prior.publish(env,bundles,'a2','teaching-a-v1')
env['NORTHSTAR_R1_TEST_CLOCK']=str(q.f.r.STATE/'browser-clock.txt');cp=os.pathsep.join([str(q.ROOT/'apps/api/target/test-classes'),str(q.ROOT/'apps/api/target/classes'),(q.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()]);app=[env['JAVA_HOME']+'/bin/java','-cp',cp,'local.northstar.teaching.IsolatedTeachingServer']
trail=[];opener=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
with runtime.services(env,label='audio-only',api_command=app) as base:
 def request(path,data=None,expected=200):
  req=urllib.request.Request(base+'/api/v1'+path,data=None if data is None else json.dumps(data).encode(),headers={'Content-Type':'application/json','Origin':'http://127.0.0.1:'+env['WEB_PORT'],'X-Northstar-Request':'local-workspace'})
  try:r=opener.open(req)
  except urllib.error.HTTPError as e:r=e
  with r:
   raw=r.read();v=json.loads(raw) if raw else None;trail.append({'path':path,'status':r.status,'result':v});assert r.status==expected,(path,r.status,v);return v
 request('/auth/login',{'email':'r3-qa@example.invalid','password':e2e.TEST_PASSWORD})
 instance=request('/teaching/instances',{'eventId':str(uuid4()),'planId':'plan-a-v2','selectedTaskIds':[]});session=request('/teaching/assessments',{'eventId':str(uuid4()),'instanceId':instance['id'],'taskId':'plan-a-v2-quiz'});request('/teaching/assessments/'+session['id']+'/submissions',{'eventId':str(uuid4()),'answers':{x['id']:x['options'][0]['id'] for x in session['questions']}})
 report=request('/teaching/reports?lessonId=teaching-a&versionId=teaching-a-v2');assert report['transfer']['denominator']==0;assert all(x['oldSha256']!=x['newSha256'] for x in changes)
 before=request('/teaching/reports');request('/concept-reviews/'+str(uuid4())+'/results',{'eventId':str(uuid4()),'rowVersion':1,'rating':'easy','answerRevealed':True,'clientOccurredAt':'2026-11-14T00:00:00Z'},422);after=request('/teaching/reports');assert before==after
 (q.OUT/'audio-only-results.json').write_text(json.dumps({'passed':True,'checks':['audio-only-not-transfer','easy-rejected-no-report-change'],'identity':identity,'changes':changes,'http':trail},ensure_ascii=False,indent=2))
