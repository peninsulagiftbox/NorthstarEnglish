#!/usr/bin/env python3
"""Reuse the G3 production browser flow in a separate G3-S1 Playwright CLI session."""
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
ROOT=Path(__file__).resolve().parents[3];sys.path.insert(0,str(ROOT/'scripts/g3'))
from security import require
spec=importlib.util.spec_from_file_location('ops',ROOT/'scripts/g3/personal-beta.py');ops=importlib.util.module_from_spec(spec);spec.loader.exec_module(ops)
root=ROOT/'.local/g3-s1/full-20261116-v5/target'
config=json.loads((root/'operations.json').read_text())
cli=next(p.parent/'playwright-cli.js' for p in (Path.home()/'.npm/_npx').glob('*/node_modules/@playwright/cli/package.json') if json.loads(p.read_text()).get('version')=='0.1.22')
command=[ops.NODE,str(cli),'--session=g3-s1-v5']
os.umask(0o077)
(ROOT/'output/playwright/g3-s1').mkdir(parents=True,exist_ok=True)
ops.launch(config)
try:
    for label,args in [('open',['open','http://127.0.0.1:3100/login']),('snapshot',['snapshot'])]:
        result=subprocess.run(command+args,capture_output=True,text=True,cwd=ROOT)
        (root/('browser-'+label+'.log')).write_text(result.stdout+'\n'+result.stderr)
        require(result.returncode==0 and '### Error' not in result.stdout,'BrowserError: '+label)
    source=(ROOT/'scripts/g3/fresh-browser-smoke.py').read_text()
    source=source.replace('--session=g3-fresh-final','--session=g3-s1-v5').replace("ROOT/'.local/g3/fresh-browser-flow.log'", "ROOT/'.local/g3-s1/browser-flow.log'")
    source=source.replace('output/playwright/g3/fresh-install-lesson.png','output/playwright/g3-s1/lesson.png').replace('docs/release/g3/fresh-browser-result.json','docs/release/g3/security-hardening/browser-results.json')
    exec(compile(source,str(ROOT/'scripts/g3/fresh-browser-smoke.py'),'exec'),{'__file__':str(ROOT/'scripts/g3/fresh-browser-smoke.py')})
finally:
    subprocess.run(command+['close'],capture_output=True)
    ops.stop(config)
