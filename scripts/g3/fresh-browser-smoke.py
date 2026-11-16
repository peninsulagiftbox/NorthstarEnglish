#!/usr/bin/env python3
"""Production browser checks in the explicitly installed rehearsal; no hardware emulation."""
from security import require
import json
from pathlib import Path
import subprocess
import time

ROOT=Path(__file__).resolve().parents[2]
NODE='/opt/homebrew/opt/node@22/bin/node'
cli=next(p.parent/'playwright-cli.js' for p in (Path.home()/'.npm/_npx').glob('*/node_modules/@playwright/cli/package.json') if json.loads(p.read_text()).get('version')=='0.1.22')
code='''async page => {
  await page.getByRole('button',{name:'注册新账户'}).click();
  await page.getByLabel('怎么称呼你').fill('Fresh browser synthetic');
  await page.getByLabel('邮箱',{exact:true}).fill('fresh-browser-'''+str(time.time_ns())+'''@example.invalid');
  await page.getByLabel('密码').fill('Fresh-Browser-Synthetic-Only-2026');
  await page.getByRole('button',{name:'创建账户'}).click();
  await page.waitForURL('**/dashboard');
  await page.goto('http://127.0.0.1:3100/courses');
  await page.getByText('The Neighborhood Garden',{exact:true}).first().waitFor();
  await page.goto('http://127.0.0.1:3100/lesson/demo-01');
  const player=page.getByRole('region',{name:'音频播放器'});
  await player.waitFor();
  await page.getByRole('button',{name:'播放',exact:true}).click();
  await page.waitForFunction(()=>document.querySelector('[aria-label="音频播放器"]')?.getAttribute('data-status')==='playing');
  await page.getByRole('button',{name:'暂停播放',exact:true}).click();
  await page.reload();
  await player.waitFor();
  await page.screenshot({path:'output/playwright/g3/fresh-install-lesson.png',fullPage:true});
  const report=await page.request.get('http://127.0.0.1:3100/api/v1/teaching/reports');
  if(report.status()!==200)throw new Error('report');
  await page.context().setOffline(true);
  const offline=await page.evaluate(async()=>{try{await fetch('/api/v1/health');return false;}catch{return true;}});
  await page.context().setOffline(false);
  const online=await page.request.get('http://127.0.0.1:3100/api/v1/health');
  if(!offline||online.status()!==200)throw new Error('network recovery');
  return {passed:true,registered:true,lesson:true,audioEnginePlaying:true,refresh:true,fiveLayerReport:true,offlineRecovery:true,hardware:'PENDING'};
}'''
result=subprocess.run([NODE,str(cli),'--session=g3-fresh-final','run-code',code],capture_output=True,text=True,cwd=ROOT)
(ROOT/'.local/g3/fresh-browser-flow.log').write_text(result.stdout+'\n'+result.stderr)
require((result.returncode==0 and '### Error' not in result.stdout), result.stdout[-1800:])
checks=json.loads(result.stdout.split('### Result\n')[1].split('\n###')[0])
require((checks['passed']), 'SecurityGuardError: fresh-browser-smoke.py:42')
(ROOT/'docs/release/g3/fresh-browser-result.json').write_text(json.dumps(checks,indent=2))
print(json.dumps(checks,indent=2))
