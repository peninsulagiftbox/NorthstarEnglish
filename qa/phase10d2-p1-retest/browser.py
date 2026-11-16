import importlib.util,json,os,subprocess,sys,time,hashlib
from pathlib import Path
root=Path(__file__).resolve().parents[2]; main=Path('/Users/wangshiqi/Project/NorthstarEnglish'); private=root/'.local/qa-p1-retest'; out=root/'qa/phase10d2-p1-retest/evidence'; src=private/'d02-p1/source'
spec=importlib.util.spec_from_file_location('qa_runtime',main/'qa/phase10d2-p1/tools/qa_runtime.py');q=importlib.util.module_from_spec(spec);spec.loader.exec_module(q);sys.modules['qa_runtime']=q
q.PRIVATE=private;q.OUT=out
(out/'logs').mkdir(exist_ok=True)
jar=main/'output/review/northstar-phase10d2-p1-candidate.jar';import shutil;shutil.copy2(jar,private/'candidate.jar');(private/'candidate.sha256').write_text(hashlib.sha256(jar.read_bytes()).hexdigest())
p=q.start_api();web=None
try:
 import runpy
 runpy.run_path(str(main/'qa/phase10d2-p1/tools/verify_failure_db.py'),run_name='__main__')
 if not (src/'node_modules').exists():(src/'node_modules').symlink_to(root/'node_modules',target_is_directory=True)
 env=dict(os.environ,API_PORT='8186',PATH='/opt/homebrew/opt/node@22/bin:'+os.environ['PATH'])
 with (out/'browser-build.log').open('w') as f:r=subprocess.run(['npm','run','build'],cwd=src,env=env,stdout=f,stderr=subprocess.STDOUT)
 with (out/'commands.jsonl').open('a') as f:f.write(json.dumps({'label':'browser-build','exit_code':r.returncode})+'\n')
 assert r.returncode==0
 web=subprocess.Popen(['node',str(root/'node_modules/next/dist/bin/next'),'start','--hostname','127.0.0.1','--port','3197'],cwd=src/'apps/web',env=env,stdout=(private/'web.log').open('w'),stderr=subprocess.STDOUT)
 (out/'browser-identity.json').write_text(json.dumps({'buildId':(src/'apps/web/.next/BUILD_ID').read_text().strip(),'jarSha256':hashlib.sha256(jar.read_bytes()).hexdigest(),'db':q.state(),'api':q.API,'web':q.WEB},indent=2))
 print('BROWSER_READY',flush=True)
 for _ in range(900):
  if (private/'stop-browser').exists():break
  assert p.poll() is None and web.poll() is None
  time.sleep(1)
finally:
 if web:q.stop(web)
 q.stop(p)
 print('OWNED_CHILDREN_STOPPED',flush=True)
