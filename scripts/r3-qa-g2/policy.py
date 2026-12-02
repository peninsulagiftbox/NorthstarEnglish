import sys,os
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent));import run as q
role='qa-teaching';env=q.f.target(role)
sys.argv=['phase10f-r3-perf-fixtures.py',role]
import runpy
runpy.run_path(str(q.ROOT/'scripts/phase10f-r3-perf-fixtures.py'),run_name='__main__')
fixture=max(q.OUT.glob('r3-perf-fixtures-*.json'),key=lambda p:p.stat().st_mtime)
cp=os.pathsep.join([str(q.ROOT/'apps/api/target/test-classes'),str(q.ROOT/'apps/api/target/classes'),(q.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()])
q.record('policy-report-probe',[env['JAVA_HOME']+'/bin/java','-cp',cp,str(Path(__file__).parent/'QAG2Probe.java'),str(fixture),str(q.OUT/'policy-results.json')],env)
