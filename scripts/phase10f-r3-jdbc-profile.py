#!/usr/bin/env python3
"""Record JDBC execution, row transfer, getters, Java remainder, and JSON without parameter values."""
import os
import subprocess
import sys
import tempfile
import time
import phase10f as f

role = sys.argv[1]
identity = f.isolated.verify(role)
env = f.target(role)
runtime = f.r.ROOT/'apps/api/target'
classpath = os.pathsep.join((str(runtime/'test-classes'),str(runtime/'classes'),
    (runtime/'import-classpath.txt').read_text().strip()))
out = f.r.OUT/('r3-jdbc-profile-'+str(time.time_ns()))
out.mkdir()
digest_sql="SELECT DIGEST_TEXT,COUNT_STAR,SUM_TIMER_WAIT/1000000000 AS total_ms,SUM_ROWS_SENT " \
    "FROM performance_schema.events_statements_summary_by_digest WHERE SCHEMA_NAME=DATABASE() AND DIGEST_TEXT LIKE 'SELECT%'"
(out/'mysql-before.tsv').write_bytes(f.isolated.sql(role,digest_sql,schema='northstar_phase01_test'))
with tempfile.TemporaryDirectory(prefix='r3-jdbc-profile-') as directory:
    subprocess.run([env['JAVA_HOME']+'/bin/javac','-cp',classpath,'-d',directory,
        str(f.r.ROOT/'scripts/phase10f-r3-jdbc-profile.java')],check=True,env=env)
    result = subprocess.run([env['JAVA_HOME']+'/bin/java','-cp',directory+os.pathsep+classpath,
        'local.northstar.teaching.JdbcReportProfile',identity['uuid'],str(out/'samples.json')],
        env=env,capture_output=True,text=True)
    (out/'run.log').write_text(result.stdout+result.stderr)
    result.check_returncode()
(out/'mysql-after.tsv').write_bytes(f.isolated.sql(role,digest_sql,schema='northstar_phase01_test'))
print(out)
