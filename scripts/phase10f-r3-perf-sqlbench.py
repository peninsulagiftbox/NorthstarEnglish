#!/usr/bin/env python3
"""Thirty independent warm SQL calls per candidate; includes mysql client startup."""
import sys,time,json,subprocess,statistics,math,os
from pathlib import Path
import phase10f as f
role=sys.argv[1];env=f.target(role);identity=f.isolated.verify(role);out=f.r.OUT;stamp=str(time.time_ns());label='r3-perf-sqlbench-'+stamp
client=['mysql','--protocol=TCP','-h','127.0.0.1','-P',str(identity['port']),'-u','northstar_app','-N','-B','northstar_phase01_test']
env['MYSQL_PWD']=env['DB_PASSWORD']
def execute(sql):return subprocess.check_output(client+['-e',sql],env=env,text=True).strip()
assert execute('SELECT @@server_uuid')==identity['uuid']
owner="owner_key='00000000-0000-4000-8000-000000000001'"
queries={}
for name,index in [('original','IGNORE INDEX (idx_attempt_owner_exercise)'),('covering','FORCE INDEX (idx_attempt_owner_exercise)')]:
 queries[name]='SELECT COUNT(DISTINCT exercise_id) FROM exercise_attempt '+index+' WHERE '+owner
 queries[name+'-rewrite']='SELECT COUNT(*) FROM (SELECT exercise_id FROM exercise_attempt '+index+' WHERE '+owner+' AND exercise_id IS NOT NULL GROUP BY exercise_id) x'
queries['covering-prefix-rewrite']='SELECT COUNT(*) FROM (SELECT owner_key,exercise_id FROM exercise_attempt FORCE INDEX (idx_attempt_owner_exercise) WHERE '+owner+' AND exercise_id IS NOT NULL GROUP BY owner_key,exercise_id) x'
result={}
for name,query in queries.items():
 (out/(label+'-'+name+'.sql')).write_text(query)
 (out/(label+'-'+name+'-explain.txt')).write_text(execute('EXPLAIN ANALYZE '+query))
 expected=execute(query);samples=[]
 for i in range(30):
  start=time.perf_counter();value=execute(query);samples.append((time.perf_counter()-start)*1000);assert value==expected
 ordered=sorted(samples);result[name]={'samplesMs':samples,'p50Ms':statistics.median(samples),'p95Ms':ordered[math.ceil(.95*len(samples))-1],'maxMs':max(samples),'value':expected}
 print(name,result[name]['p95Ms'],flush=True)
assert len({x['value'] for x in result.values()})==1
(out/(label+'.json')).write_text(json.dumps({'role':role,'method':'TCP mysql client elapsed, includes client startup and authentication; EXPLAIN outside measurements','results':result},indent=2))
