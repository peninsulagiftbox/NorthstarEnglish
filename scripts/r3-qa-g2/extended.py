from pathlib import Path
import sys,json,os,base64
sys.path.insert(0,str(Path(__file__).parent));import run as q
runtime=q.module('qa_runtime',Path(__file__).parent/'runtime.py');e2e=q.module('qa_e2e',q.ROOT/'scripts/phase10f-r3-e2e.py')
identity=json.loads((q.OUT/'r3-browser-result.json').read_text())['identity'];role=identity['name'].removeprefix(q.f.isolated.LABEL+'-');env=q.f.target(role);env.update(json.loads((q.f.r.STATE/'runtime-ports.json').read_text()));env['NORTHSTAR_R1_TEST_CLOCK']=str(q.f.r.STATE/'browser-clock.txt')
cp=os.pathsep.join([str(q.ROOT/'apps/api/target/test-classes'),str(q.ROOT/'apps/api/target/classes'),(q.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()]);app=[env['JAVA_HOME']+'/bin/java','-cp',cp,'local.northstar.teaching.IsolatedTeachingServer'];cli=[x.replace('--session=phase10f','--session=r3-qa-g2-ext') for x in runtime.cli()]
code=(Path(__file__).parent/'extended-browser.js').read_text().replace('QA_PASSWORD',e2e.TEST_PASSWORD).replace('QA_AUDIO',base64.b64encode((q.ROOT/'.local/phase10f-r3/synthetic.webm').read_bytes()).decode()).replace('QA_SCREENSHOT',str(q.OUT/'extended-browser.png'))
with runtime.services(env,True,'qa-extended',api_command=app) as base:
 try:
  q.record('extended-open',cli+['open',base+'/login','--browser=chrome'],env);q.record('extended-snapshot',cli+['snapshot'],env)
  raw=q.record('extended-browser',cli+['run-code',code],env).stdout.decode();assert '### Error' not in raw,raw[-1800:]
  result=json.loads(raw.split('### Result\n',1)[1].split('\n###',1)[0]);result['identity']=identity;result['manifestSha256']=q.MANIFEST;(q.OUT/('extended-results-'+str(__import__('time').time_ns())+'.json')).write_text(json.dumps(result,ensure_ascii=False,indent=2));assert result['passed'],result.get('error');(q.OUT/'extended-results.json').write_text(json.dumps(result,ensure_ascii=False,indent=2))
 finally:q.record('extended-close',cli+['close'],env,expected=(0,1))
