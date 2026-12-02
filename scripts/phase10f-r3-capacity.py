#!/usr/bin/env python3
"""100k authenticated reports: fixed-clock, 1/2/4/8 request concurrency and raw metrics."""
import concurrent.futures
import hashlib
import importlib.util
import json
import math
import re
import urllib.error
import os
from pathlib import Path
import shutil
import socket
import statistics
import subprocess
import tempfile
import time
import urllib.request
import http.cookiejar
import phase10f as f
from phase10f_runtime import services


def module(name,path):
    spec=importlib.util.spec_from_file_location(name,path);value=importlib.util.module_from_spec(spec);spec.loader.exec_module(value);return value


def run():
    root=f.r.ROOT;out=f.r.OUT;role='r3-capacity-'+str(time.time_ns())[-8:]
    migrations=module('migration',root/'scripts/phase10f-r3-migrations.py');seed=module('capacity',root/'scripts/phase10f-r1-capacity.py')
    identity=migrations.prepare(role);migrations.migrate(role,root/'apps/api/target/classes');migrations.migrate(role,root/'apps/api/target/classes');f.isolated.grant(role)
    index_sql="""CREATE INDEX idx_attempt_owner_exercise ON exercise_attempt(owner_key,exercise_id);
    CREATE INDEX idx_attempt_owner_report ON exercise_attempt(owner_key,id,correct);
    CREATE INDEX idx_context_purpose_baseline ON attempt_context(purpose,baseline_attempt_id);"""
    f.isolated.sql(role,index_sql,schema='northstar_phase01_test')
    (out/(role+'-experimental-indexes.sql')).write_text(index_sql)
    buffer_pool=int(os.environ.get('R3_BUFFER_POOL_BYTES','134217728'))
    f.isolated.sql(role,f'SET GLOBAL innodb_buffer_pool_size={buffer_pool}',schema='northstar_phase01_test')
    env=f.target(role);shutil.copytree(root/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
    f.r.record('r3-capacity-seed',[env['JAVA_HOME']+'/bin/java','-jar',str(root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=root)
    seed.seed_rows(role,'northstar_phase01_test',0,100000)
    (out/(role+'-analyze.tsv')).write_bytes(f.isolated.sql(role,
        'ANALYZE TABLE exercise_attempt,attempt_context',schema='northstar_phase01_test'))
    with socket.socket() as port:port.bind(('127.0.0.1',0));env['API_PORT']=str(port.getsockname()[1])
    clock=f.r.STATE/(role+'-clock');clock.write_text('2026-11-14T00:00:00Z\n')
    env.update(NORTHSTAR_R1_TEST_CLOCK=str(clock),NORTHSTAR_R3_METRICS='true',JAVA_TOOL_OPTIONS='-Xms128m -Xmx768m -Xlog:gc',SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE=os.environ.get('R3_POOL_SIZE','4'))
    runtime=root/'apps/api/target';cp=os.pathsep.join((str(runtime/'test-classes'),str(runtime/'classes'),(runtime/'import-classpath.txt').read_text().strip()))
    command=[env['JAVA_HOME']+'/bin/java','-cp',cp,'local.northstar.teaching.IsolatedTeachingServer']
    def sql(q):return f.isolated.sql(role,q,schema='northstar_phase01_test')
    def database_metrics(label):
        statements="SELECT DIGEST_TEXT,COUNT_STAR,SUM_TIMER_WAIT/1000000000 AS total_ms,MAX_TIMER_WAIT/1000000000 AS max_ms,SUM_ROWS_EXAMINED,SUM_ROWS_SENT FROM performance_schema.events_statements_summary_by_digest WHERE SCHEMA_NAME=DATABASE() AND (DIGEST_TEXT LIKE 'SELECT%' OR DIGEST_TEXT LIKE 'WITH%') ORDER BY SUM_TIMER_WAIT DESC LIMIT 15; SELECT VARIABLE_NAME,VARIABLE_VALUE FROM performance_schema.global_status WHERE VARIABLE_NAME IN ('Innodb_row_lock_waits','Innodb_row_lock_time','Threads_running','Threads_connected'); SELECT COMMAND,STATE,COUNT(*) FROM information_schema.PROCESSLIST GROUP BY COMMAND,STATE;"
        (out/(role+'-'+label+'-mysql.tsv')).write_bytes(sql(statements))
        (out/(role+'-'+label+'-docker.json')).write_bytes(f.isolated.docker('stats','--no-stream','--format','{{json .}}',identity['container']))
    source=(root/'apps/api/src/main/java/local/northstar/teaching/EvidenceReportController.java').read_text()
    with tempfile.TemporaryDirectory(prefix='r3-queries-') as directory:
        template_env=dict(env)
        template_env.pop('JAVA_TOOL_OPTIONS',None)
        subprocess.run([env['JAVA_HOME']+'/bin/javac','-cp',cp,'-d',directory,
            str(root/'scripts/phase10f-r3-report-queries.java')],check=True,env=template_env)
        explains=json.loads(subprocess.check_output([env['JAVA_HOME']+'/bin/java','-cp',directory+os.pathsep+cp,
            'local.northstar.teaching.ReportQueryTemplates'],env=template_env))
    (out/(role+'-controller.java.txt')).write_text(source)
    independent_source=(root/'apps/api/src/main/java/local/northstar/teaching/IndependentEvidence.java').read_bytes()
    (out/(role+'-IndependentEvidence.java.txt')).write_bytes(independent_source)
    (out/(role+'-candidate.json')).write_text(json.dumps({'head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip(),'sourceSha256':hashlib.sha256(source.encode()).hexdigest(),'independentSourceSha256':hashlib.sha256(independent_source).hexdigest(),'classSha256':hashlib.sha256((root/'apps/api/target/classes/local/northstar/teaching/EvidenceReportController.class').read_bytes()).hexdigest(),'jarSha256':hashlib.sha256((root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()).hexdigest()},indent=2))
    for name,query in explains.items():
        (out/(role+'-'+name+'.sql')).write_text(query)
        (out/(role+'-explain-'+name+'.txt')).write_bytes(sql('EXPLAIN ANALYZE '+query))
    (out/(role+'-environment.tsv')).write_bytes(sql("SELECT VERSION(),@@innodb_buffer_pool_size,@@server_uuid; SELECT version,description,success FROM flyway_schema_history; SHOW CREATE TABLE exercise_attempt; SHOW INDEX FROM exercise_attempt; SHOW CREATE TABLE attempt_context; SELECT COUNT(*) FROM exercise_attempt; SELECT exposure,purpose,COUNT(*) FROM attempt_context GROUP BY exposure,purpose;"))
    results=[];fault_result=None
    socket_timeout=int(os.environ.get('R3_SOCKET_TIMEOUT_MS','3000'))
    with services(env,label=role,api_command=command,db_options='--spring.datasource.url=jdbc:mysql://127.0.0.1:'+str(identity['port'])+'/northstar_phase01_test?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true&characterEncoding=UTF-8&connectTimeout=3000&socketTimeout='+str(socket_timeout)) as base:
        jar=http.cookiejar.CookieJar();opener=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(jar))
        request=urllib.request.Request(base+'/api/v1/auth/register',data=json.dumps({'email':'capacity@example.invalid','password':'Synthetic-Capacity-2026','displayName':'Synthetic capacity'}).encode(),headers={'Content-Type':'application/json','Origin':'http://127.0.0.1:'+env['WEB_PORT'],'X-Northstar-Request':'local-workspace'})
        with opener.open(request) as response:assert response.status==200
        cookie='; '.join(c.name+'='+c.value for c in jar)
        def report(_):
            start=time.perf_counter();req=urllib.request.Request(base+'/api/v1/teaching/reports',headers={'Cookie':cookie})
            try:
                with urllib.request.urlopen(req,timeout=60) as response:raw=response.read()
            except (urllib.error.HTTPError,urllib.error.URLError,TimeoutError) as error:
                failed={'ms':(time.perf_counter()-start)*1000,'status':getattr(error,'code',0),'error':str(error)}
                if isinstance(error,urllib.error.HTTPError):
                    try:
                        problem=json.loads(error.read())
                        failed['problem']={key:problem.get(key) for key in ('status','code','retryable')}
                    except json.JSONDecodeError:
                        pass
                return failed
            body=json.loads(raw)
            if _ == -1:(out/(role+'-reference-report.json')).write_bytes(raw)
            digest=hashlib.sha256(json.dumps(body,sort_keys=True,separators=(',',':')).encode()).hexdigest()
            return {'status':200,'ms':(time.perf_counter()-start)*1000,'bytes':len(raw),'sha256':digest,'immediate':{k:body['immediate'][k] for k in ('numerator','denominator','exclusionCount')}}
        reference=report(-1)
        assert reference['immediate']=={'numerator':40000,'denominator':80000,'exclusionCount':20000}
        for concurrency in (1,2,4,8):
            for _ in range(3):report(0)
            database_metrics(str(concurrency)+'-before');start=time.time()
            with concurrent.futures.ThreadPoolExecutor(max_workers=concurrency) as pool:rows=list(pool.map(report,range(max(30,4*concurrency))))
            elapsed=time.time()-start;database_metrics(str(concurrency)+'-after')
            consistent=all(row.get('sha256')==reference['sha256'] for row in rows)
            samples=sorted(row['ms'] for row in rows)
            result={'consistent':consistent,'http5xx':sum(500<=row['status']<600 for row in rows),'errors':sum(row['status']!=200 for row in rows),'concurrency':concurrency,'requests':len(rows),'durationSeconds':elapsed,'p50Ms':statistics.median(samples),'p95Ms':samples[math.ceil(.95*len(samples))-1],'maxMs':max(samples),'budgetMs':500,'rows':rows,'startEpoch':start,'endEpoch':time.time()}
            results.append(result);(out/(role+'-measurements.json')).write_text(json.dumps(results,indent=2));print(json.dumps({k:v for k,v in result.items() if k!='rows'}),flush=True)
        if os.environ.get('R3_FAULTS')=='true':
            database_metrics('fault-before')
            f.isolated.docker('stop',identity['container'])
            try:
                stopped=report(0)
            finally:
                f.isolated.docker('start',identity['container'])
            deadline=time.monotonic()+45
            while True:
                try:
                    f.isolated.verify(role)
                    break
                except (subprocess.CalledProcessError,RuntimeError):
                    if time.monotonic()>=deadline:raise
                    time.sleep(.5)
            recovered=report(0)
            database_metrics('fault-recovered')
            fault_result={'controlledDatabaseStop':stopped,'recovered':recovered,
                'passed':stopped['status']==503 and stopped.get('problem',{}).get('code')=='DATABASE_UNAVAILABLE'
                    and stopped.get('problem',{}).get('retryable') is True
                    and recovered.get('sha256')==reference['sha256']}
            (out/(role+'-fault.json')).write_text(json.dumps(fault_result,indent=2))
            print(json.dumps({'faultPassed':fault_result['passed'],'stoppedStatus':stopped['status'],
                'recoveredStatus':recovered['status']}),flush=True)
    (out/(role+'-result.json')).write_text(json.dumps({'role':role,'status':'PASS' if all(x['p95Ms']<=500 and x['consistent'] for x in results) else 'NOT_MET','faultRecovery':fault_result,'socketTimeoutMs':socket_timeout,'bufferPoolBytes':buffer_pool,'hikariMaximumPoolSize':env['SPRING_DATASOURCE_HIKARI_MAXIMUM_POOL_SIZE'],'identity':identity,'attempts':100000,'clock':'2026-11-14T00:00:00Z','workload':'single account, reports only; no simultaneous builds or migrations intended','jarSha256':hashlib.sha256((runtime/'northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()).hexdigest(),'results':results},indent=2))

if __name__=='__main__':run()
