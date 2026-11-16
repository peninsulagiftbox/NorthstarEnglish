#!/usr/bin/env python3
"""Capture compiled R2 SQL and compare plans with the frozen R3 query on one isolated schema."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
import phase10f as f

role = sys.argv[1]
assert role.startswith('r3-perftune-')
identity = f.isolated.verify(role)
env = f.target(role)
runtime = f.r.ROOT/'apps/api/target'
classpath = os.pathsep.join((str(runtime/'test-classes'),str(runtime/'classes'),
    (runtime/'import-classpath.txt').read_text().strip()))
out = f.r.OUT/('r3-r2-plans-'+str(time.time_ns()));out.mkdir()
source = Path('/Users/wangshiqi/.codex/worktrees/phase10f-r2/NorthstarEnglish/apps/api/src/main/java/local/northstar/teaching/EvidenceReportController.java').read_text()
(out/'R2-source.java.txt').write_text(source)
with tempfile.TemporaryDirectory(prefix='r3-r2-plans-') as directory:
    reference = Path(directory)/'ReferenceR2EvidenceReportController.java'
    reference.write_text(source.replace('EvidenceReportController','ReferenceR2EvidenceReportController'))
    subprocess.run([env['JAVA_HOME']+'/bin/javac','-cp',classpath,'-d',directory,
        str(reference),str(f.r.ROOT/'scripts/phase10f-r3-capture-sql.java')],check=True,env=env)
    subprocess.run([env['JAVA_HOME']+'/bin/java','-cp',directory+os.pathsep+classpath,
        'local.northstar.teaching.CaptureReportSql','local.northstar.teaching.ReferenceR2EvidenceReportController',
        str(out/'R2-template.json')],check=True,env=env)
captured = json.loads((out/'R2-template.json').read_text())
assert captured['parameterTypes'] == {}
assert f.isolated.sql(role,'SELECT COUNT(DISTINCT owner_key) FROM exercise_attempt',schema='northstar_phase01_test').strip()==b'1'
queries = {'R2':captured['sql'], 'R2-no-hint':re.sub(r'/\*\+.*?\*/','',captured['sql'],flags=re.S),
    'R3-before':(f.r.OUT/'r3-capacity-55991000-objective.sql').read_text()}
for name,query in queries.items():
    (out/(name+'.sql')).write_text(query)
    (out/(name+'-explain.txt')).write_bytes(f.isolated.sql(role,'EXPLAIN ANALYZE '+query,schema='northstar_phase01_test'))
(out/'identity.json').write_text(json.dumps(dict(role=role,identity=identity,
    sourceSha256=hashlib.sha256(source.encode()).hexdigest(),
    conditions='same single-owner 100k dataset and candidate indexes; R2 has zero owner parameters'),indent=2))
print(out)
