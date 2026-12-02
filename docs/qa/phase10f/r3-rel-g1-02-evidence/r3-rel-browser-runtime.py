from pathlib import Path
import sys,os,json,time,socket
root=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');sys.path.insert(0,str(root/'scripts'));import phase10f as f
from phase10f_runtime import services,cli
f.isolated.LABEL='northstar-r3-rel-g1-02-20261115';env=f.target('receiver-targeted')
for k in ('API_PORT','WEB_PORT'):
 with socket.socket() as s:s.bind(('127.0.0.1',0));env[k]=str(s.getsockname()[1])
e=Path('/Users/wangshiqi/Project/NorthstarEnglish/docs/qa/phase10f/r3-rel-g1-02-evidence');command=[x.replace('--session=phase10f','--session=r3-rel-g1-02') for x in cli()]
f.r.record('receiver-browser-web-build',['npm','run','build'],env=env,cwd=root)
with services(env,True,'receiver-browser') as base:
 (e/'browser-ready.json').write_text(json.dumps({'base':base,'apiPort':env['API_PORT'],'webPort':env['WEB_PORT'],'cli':command,'cwd':str(root)}))
 f.r.record('receiver-browser-open',command+['open',base+'/login','--browser=chrome'],env=env,cwd=root)
 f.r.record('receiver-browser-snapshot',command+['snapshot'],env=env,cwd=root)
 print('BROWSER_READY '+base,flush=True)
 for i in range(1200):
  if (e/'browser-stop').exists():break
  time.sleep(.5)
 f.r.record('receiver-browser-close',command+['close'],env=env,cwd=root,expected=(0,1))
