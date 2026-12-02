#!/usr/bin/env python3
"""10F isolated resources and append-only command journal; never uses personal credentials."""
import os,sys,json,shutil
from pathlib import Path
import phase10e_environment as isolated
r=isolated.r
r.STATE=r.ROOT/'.local/phase10f-r3';r.COPY=r.ROOT;r.OUT=r.ROOT/'docs/qa/phase10f/r3-evidence'
isolated.STATE=r.STATE/'database';isolated.LABEL=os.environ.get('NORTHSTAR_PHASE10F_ISOLATED_LABEL','northstar-phase10f-r3-20261113')
original=Path('/Users/wangshiqi/Project/NorthstarEnglish')
def environment():
 env=dict(os.environ);env['JAVA_HOME']=str(next((original/'.local/jdk21').glob('*/Contents/Home')))
 env['PATH']=env['JAVA_HOME']+'/bin:/opt/homebrew/opt/node@22/bin:'+env['PATH'];env.update(PYTHONDONTWRITEBYTECODE='1',NEXT_TELEMETRY_DISABLED='1');return env
r.environment=environment
base=isolated.environment
def target(role,schema="northstar_phase01_test"):
 env=base(role,schema);env.update(NORTHSTAR_TEST_AUDIO=str(original/'.local/phase10b2/audio/original-test-tone.mp3'),NORTHSTAR_AUDIO_FIXTURES=str(original/'.local/phase10c1/audio/manifest.json'),API_PORT='18386',WEB_PORT='13386',NORTHSTAR_TEACHING_SAMPLES=str(r.STATE/'samples'),NORTHSTAR_IMPORT_SAMPLE_ROOT=str(original/'.local/phase10e/samples'),NORTHSTAR_TEACHING_RECORDING=str(r.STATE/'synthetic.webm'));return env
if __name__=='__main__':
 action=sys.argv[1]
 if action=='prepare':
  print(json.dumps(isolated.prepare(sys.argv[2])))
 elif action=='grant':isolated.grant(sys.argv[2])
 elif action=='migrate':
  env=target(sys.argv[2]);cp=str(r.ROOT/'apps/api/target/classes')+os.pathsep+(r.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()
  r.record('migrate-'+sys.argv[2],[env['JAVA_HOME']+'/bin/java','-cp',cp,str(r.ROOT/'scripts/phase10e/Migrate.java')],env=env,cwd=r.ROOT)
 elif action=='seed':
  env=target(sys.argv[2]);shutil.copytree(original/'content',Path(env['NORTHSTAR_CONTENT_ROOT']),dirs_exist_ok=True)
  r.record('seed-'+sys.argv[2],[env['JAVA_HOME']+'/bin/java','-jar',str(r.ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=r.ROOT)

 elif action=='run':r.record(sys.argv[3],sys.argv[4:],env=environment() if sys.argv[2]=='offline' else target(sys.argv[2]),cwd=r.ROOT,timeout=1800)
 else:raise SystemExit('prepare/grant ROLE | run offline|ROLE NAME COMMAND...')
