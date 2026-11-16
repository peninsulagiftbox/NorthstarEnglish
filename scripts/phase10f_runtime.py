#!/usr/bin/env python3
"""Start only owned loopback QA processes; identity-check before returning control."""
from contextlib import contextmanager
import json,subprocess,time,urllib.request
from pathlib import Path
import phase10f as f
import local
r=f.r
@contextmanager
def services(env,web=False,label='qa',jar=None,api_command=None,db_options=''):
 processes=[];streams=[]
 restore = env.get('NORTHSTAR_ALLOW_RESTORE_DB') == 'true'
 if restore:
  import re
  assert re.fullmatch(r'northstar_restore_[0-9]{14}', env['DB_NAME']) and not web
  identity = f.isolated.verify('restore')
  assert str(identity['port']) == env['MYSQL_PORT']
  assert identity['uuid'] == env['NORTHSTAR_IMPORT_DB_UUID']
 assert local.available(int(env['API_PORT']))
 if web:assert local.available(int(env['WEB_PORT']))
 api_command = api_command or [env['JAVA_HOME']+'/bin/java','-jar',str(jar or r.ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')]
 entries=[('api',[*api_command,db_options,'--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],r.ROOT)]
 if web:entries.append(('web',['node',str(r.ROOT/'node_modules/next/dist/bin/next'),'start','--hostname','127.0.0.1','--port',env['WEB_PORT']],r.ROOT/'apps/web'))
 try:
  for name,argv,cwd in entries:
   log=r.OUT/(label+'-'+name+'-'+str(time.time_ns())+'.log');stream=log.open('xb');streams.append(stream)
   p=subprocess.Popen(argv,cwd=cwd,env=env,stdout=stream,stderr=subprocess.STDOUT);processes.append(p)
   with (r.OUT/'owned-processes.jsonl').open('a') as output:output.write(json.dumps(dict(name=name,pid=p.pid,cwd=str(cwd),log=str(log.relative_to(r.ROOT))))+'\n')
  base='http://127.0.0.1:'+env['WEB_PORT' if web else 'API_PORT']
  for _ in range(150):
   assert all(p.poll() is None for p in processes),'Owned process exited; see retained logs'
   try:
    with urllib.request.urlopen(base+'/api/v1/health',timeout=2) as response:
     assert response.headers['X-Northstar-Test-Database'] == ('false' if restore else 'true')
     assert json.load(response)['migrationVersion']==env.get('NORTHSTAR_EXPECTED_TEST_MIGRATION','016.02')
    break
   except OSError:time.sleep(.3)
  else:raise RuntimeError('QA readiness timeout')
  yield base
 finally:
  for p in processes:
   if p.poll() is None:p.terminate()
  for p in processes:
   try:p.wait(timeout=20)
   except subprocess.TimeoutExpired:p.kill();p.wait(timeout=10)
  for stream in streams:stream.close()

def cli():
 for path in sorted((Path.home()/'.npm/_npx').glob('*/node_modules/@playwright/cli/package.json')):
  if json.loads(path.read_text()).get('version')=='0.1.22':return ['node',str(path.parent/'playwright-cli.js'),'--session=phase10f']
 raise RuntimeError('Repository-pinned Playwright CLI 0.1.22 unavailable')
if __name__=='__main__':
 import sys,re
 env=f.target(sys.argv[1]);mode=sys.argv[2];command=cli();(r.ROOT/'output/playwright/phase10f').mkdir(parents=True,exist_ok=True)
 with services(env,True,mode) as base:
  try:
   r.record(mode+'-open',command+['open',base+'/courses'],env=env,cwd=r.ROOT)
   r.record(mode+'-snapshot',command+['snapshot'],env=env,cwd=r.ROOT)
   script={'demo':'scripts/full-learning-loop.js', 'performance':'scripts/phase10f-performance-browser.js', 'microphone':'scripts/phase10f-microphone-browser.js','synthetic-device':'scripts/phase10f-r1-device.js'}.get(mode, 'scripts/phase10f-browser.js')
   code=(r.ROOT/script).read_text().replace('output/playwright/phase10b2-demo/','output/playwright/phase10f/')
   result=r.record(mode+'-browser',command+['run-code',code],env=env,cwd=r.ROOT,timeout=600)
   raw=result.stdout.decode();assert '### Error' not in raw and re.search(r'"passed"\s*:\s*true',raw),raw[-1500:]
   value=json.loads(raw.split('### Result\n',1)[1].split('\n###',1)[0])
   if mode=='synthetic-device':
    from uuid import UUID
    identifier = UUID(value['recordingId'])
    digest = f.isolated.sql(sys.argv[1], f"SELECT sha256 FROM personal_recording WHERE id='{identifier}' AND status='ready'", schema=env['DB_NAME']).decode().strip()
    assert digest == value['sha256'], 'Browser media bytes and database SHA-256 differ'
    value['databaseSha256Verified'] = True
   (r.OUT/(mode+'-browser-'+str(time.time_ns())+'.json')).write_text(json.dumps(value,ensure_ascii=False,indent=2))
  finally:r.record(mode+'-close',command+['close'],env=env,cwd=r.ROOT,expected=(0,1))
