import json,subprocess,os,sys
from pathlib import Path
e=Path('/Users/wangshiqi/Project/NorthstarEnglish/docs/qa/phase10f/r3-rel-g1-02-evidence');c=json.loads((e/'browser-ready.json').read_text());env=os.environ.copy();env['PATH']='/opt/homebrew/opt/node@22/bin:'+env['PATH'];name=sys.argv[1];args=sys.argv[2:]
if args and args[0]=='run-file':args=['run-code',Path(args[1]).read_text()]
a=subprocess.run(c['cli']+args,cwd=c['cwd'],env=env,capture_output=True,text=True);(e/('browser-'+name+'.log')).write_text(a.stdout+a.stderr);print(a.stdout+a.stderr);assert a.returncode==0 and '### Error' not in a.stdout
