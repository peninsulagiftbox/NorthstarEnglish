#!/usr/bin/env python3
"""Alternate the frozen R3 runtime implementation and candidate on the same database and pool."""
import json
import math
import os
from pathlib import Path
import statistics
import subprocess
import sys
import tempfile
import time
import phase10f as f

role = sys.argv[1]
identity = f.isolated.verify(role)
env = f.target(role)
runtime = f.r.ROOT/'apps/api/target'
classpath = str(runtime/'classes')+os.pathsep+(runtime/'import-classpath.txt').read_text().strip()
classpath = str(runtime/'test-classes')+os.pathsep+classpath
out = f.r.OUT/('r3-report-compare-'+str(time.time_ns()))
out.mkdir()
source = (f.r.OUT/'r3-capacity-55991000-controller.java.txt').read_text().replace(
    'EvidenceReportController','ReferenceEvidenceReportController')
with tempfile.TemporaryDirectory(prefix='r3-report-compare-') as directory:
    reference = Path(directory)/'ReferenceEvidenceReportController.java'
    reference.write_text(source)
    subprocess.run([env['JAVA_HOME']+'/bin/javac','-cp',classpath,'-d',directory,
        str(reference),str(f.r.ROOT/'scripts/phase10f-r3-report-compare.java')],check=True,env=env)
    result = subprocess.run([env['JAVA_HOME']+'/bin/java','-cp',directory+os.pathsep+classpath,
        'local.northstar.teaching.ReportCompare',identity['uuid'],str(out/'samples.json')],
        env=env,capture_output=True,text=True)
    (out/'run.log').write_text(result.stdout+result.stderr)
    result.check_returncode()
rows = json.loads((out/'samples.json').read_text())
summary = {'role':role,'identity':identity,'method':'same database, same 4-connection pool, read-only snapshot, full controller plus JSON serialization, alternating order, three warmups then 30 samples'}
for field in ('referenceMs','candidateMs'):
    values = sorted(row[field] for row in rows)
    summary[field] = dict(p50=statistics.median(values),p95=values[math.ceil(.95*len(values))-1],max=max(values))
(out/'summary.json').write_text(json.dumps(summary,indent=2))
print(json.dumps(summary))
