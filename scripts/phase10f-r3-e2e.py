#!/usr/bin/env python3
"""Run existing teaching browser regression against the unified authenticated candidate."""
import importlib.util
import hashlib
import json
import os
from pathlib import Path
import shutil
import socket
import sys
import http.cookiejar
import urllib.request
from uuid import UUID, uuid4
import phase10f as f
from phase10f_runtime import cli, services

TEST_PASSWORD = 'SyntheticPerformanceR3_2026'

def module(name, path):
    spec=importlib.util.spec_from_file_location(name,path);value=importlib.util.module_from_spec(spec);spec.loader.exec_module(value);return value


def verify_multiconcept(base, env, role, out):
    cookies=http.cookiejar.CookieJar()
    opener=urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cookies))
    def request(path,body=None):
        headers={'Origin':'http://127.0.0.1:'+env['WEB_PORT'],
            'X-Northstar-Request':'local-workspace','Content-Type':'application/json'}
        data=None if body is None else json.dumps(body).encode()
        with opener.open(urllib.request.Request(base+'/api/v1'+path,data=data,headers=headers),timeout=20) as response:
            assert response.status==200
            return json.load(response)
    request('/auth/login',{'email':'r3-qa@example.invalid','password':TEST_PASSWORD})
    instance=request('/teaching/instances',{'eventId':str(uuid4()),'planId':'plan-b-v4',
        'selectedTaskIds':['plan-b-v4-transfer']})
    session=request('/teaching/assessments',{'eventId':str(uuid4()),'instanceId':instance['id'],'taskId':'plan-b-v4-transfer'})
    submission={'eventId':str(uuid4()),'answers':{item['id']:item['options'][0]['id'] for item in session['questions']}}
    saved=request('/teaching/assessments/'+session['id']+'/submissions',submission)
    replay=request('/teaching/assessments/'+session['id']+'/submissions',submission)
    assert saved==replay
    report=request('/teaching/reports?lessonId=teaching-b&versionId=teaching-b-v4')
    assert report['transfer']['denominator']==1
    identifier=str(UUID(report['transfer']['evidenceIds'][0]))
    concepts=int(f.isolated.sql(role,"SELECT COUNT(DISTINCT concept_id) FROM attempt_knowledge WHERE attempt_id='"+identifier+"' AND role='target'",schema='northstar_phase01_test').decode().strip())
    assert concepts==2
    (out/'mixed-multiconcept.json').write_text(json.dumps({'passed':True,'targetConcepts':concepts,
        'overallDenominator':report['transfer']['denominator'],'report':report,'replayMatched':True},indent=2))


def run():
    root=f.r.ROOT;out=f.r.OUT
    migration=module('r3migration',root/'scripts/phase10f-r3-migrations.py')
    prior=module('r1e2e',root/'scripts/phase10f-r1-e2e.py')
    role='r3-browser-'+str(__import__('time').time_ns())[-8:] ;identity=migration.prepare(role);migration.migrate(role,root/'apps/api/target/classes');f.isolated.grant(role)
    env=f.target(role)
    load=os.environ.get('NORTHSTAR_R3_LOAD')=='true'
    for var in ('API_PORT','WEB_PORT'):
        with socket.socket() as sock:sock.bind(('127.0.0.1',0));env[var]=str(sock.getsockname()[1])
    (f.r.STATE/'runtime-ports.json').write_text(json.dumps({k:env[k] for k in ('API_PORT','WEB_PORT')}))
    prior.command=lambda e,n,args:f.r.record('r3-'+n,args,env=e,cwd=root,timeout=1800).stdout.decode()
    command=lambda label,args:f.r.record(label,args,env=env,cwd=root,timeout=1800)
    bundles=f.r.STATE/(role+'-bundles')
    command('r3-fixtures',[sys.executable,'scripts/phase10f-fixtures.py'])
    command('r3-version-fixtures',[sys.executable,'scripts/phase10f-r1-fixtures.py',str(root/'.local/phase10f/samples'),str(bundles)])
    shutil.copytree(root/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
    command('r3-seed',[env['JAVA_HOME']+'/bin/java','-jar',str(root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']])
    if load:
        seed=module('capacity_seed',root/'scripts/phase10f-r1-capacity.py')
        seed.seed_rows(role,'northstar_phase01_test',0,100000)
        index_sql='''CREATE INDEX idx_attempt_owner_exercise ON exercise_attempt(owner_key,exercise_id);
        CREATE INDEX idx_attempt_owner_report ON exercise_attempt(owner_key,id,correct);
        CREATE INDEX idx_context_purpose_baseline ON attempt_context(purpose,baseline_attempt_id);
        SET GLOBAL innodb_buffer_pool_size=536870912;
        ANALYZE TABLE exercise_attempt,attempt_context;'''
        (out/'mixed-environment.tsv').write_bytes(f.isolated.sql(role,index_sql,schema='northstar_phase01_test'))
        (out/'mixed-indexes.sql').write_text(index_sql)
        env['NORTHSTAR_R3_METRICS']='true'
    command('r3-web-build',['npm','run','build'])
    for name in ('a','b'):prior.publish(env,bundles,name,'null')
    runtime=root/'apps/api/target';clock=f.r.STATE/'browser-clock.txt';clock.write_text('2026-11-13T00:00:00Z\n');env['NORTHSTAR_R1_TEST_CLOCK']=str(clock)
    cp=os.pathsep.join((str(runtime/'test-classes'),str(runtime/'classes'),(runtime/'import-classpath.txt').read_text().strip()))
    app=[env['JAVA_HOME']+'/bin/java','-cp',cp,'local.northstar.teaching.IsolatedTeachingServer']
    runtime_env=dict(env)
    if load:runtime_env['JAVA_TOOL_OPTIONS']='-Xms128m -Xmx768m -Xlog:gc'
    command_line=[item.replace('--session=phase10f','--session=phase10f-r3') for item in cli()]
    (root/'output/playwright/phase10f').mkdir(parents=True,exist_ok=True)
    def browser(stage,base):
        try:
            command('r3-'+stage+'-open',command_line+['open',base+'/login','--browser=chrome'])
            command('r3-'+stage+'-snapshot',command_line+['snapshot'])
            code=(root/'scripts/phase10f-r1-browser.js').read_text().replace('R1_STAGE',stage)
            login='''
 await page.context().clearCookies();
 await page.goto(base+'/login');
 if (stage==='baseline') {
   await page.getByRole('button',{name:'注册新账户'}).click();
   await page.getByLabel('怎么称呼你').fill('R3 Synthetic Learner');
 }
 await page.getByLabel('邮箱',{exact:true}).fill('r3-qa@example.invalid');
 await page.getByLabel(/^密码/).fill('R3_TEST_PASSWORD');
 await page.getByRole('button',{name:stage==='baseline'?'创建账户':'登录学习空间'}).click();
 await page.waitForURL(url=>!url.pathname.startsWith('/login'));
'''
            login=login.replace('R3_TEST_PASSWORD',TEST_PASSWORD)
            code=code.replace(" const ready =",login+'\n const ready =')
            if load:
                code=code.replace(' const ready =',(root/'scripts/phase10f-r3-mixed-browser.js').read_text()+'\n const ready =')
                code=code.replace("   await page.goto(base + '/reports');","   await mixedDelayed();\n   await page.goto(base + '/reports');")
                code=code.replace(' return result;',' await finishMixedLoad();\n return result;')
            screenshots=out/'screenshots';screenshots.mkdir(exist_ok=True)
            code=code.replace('output/playwright/phase10f/',str(screenshots)+'/')
            raw=command('r3-'+stage+'-browser',command_line+['run-code',code]).stdout.decode()
            assert '### Error' not in raw,raw[-2000:]
            result=json.loads(raw.split('### Result\n',1)[1].split('\n###',1)[0]);assert result['passed']
            (out/('r3-'+stage+'-browser.json')).write_text(json.dumps(result,ensure_ascii=False,indent=2));return result
        finally:command('r3-'+stage+'-close',command_line+['close'])
    with services(runtime_env,web=True,label='r3-browser',api_command=app) as base:
        baseline=browser('baseline',base)
        clock.write_text('2026-11-14T00:00:00Z\n');transfer=browser('transfer',base)
        prior.publish(env,bundles,'b2','teaching-b-v1')
    with services(runtime_env,web=True,label='r3-browser-restart',api_command=app) as base:
        coexist=browser('coexist',base)
        assert coexist['old']==transfer['instance']
        assert coexist['checkpoint']==transfer['checkpoint']
        assert coexist['oldReport']['transfer']==transfer['report']['transfer']
        if load:
            variants=module('context_variants',root/'scripts/phase10f-r2-contexts.py')
            variants.variant(bundles,4,'outdoor-route',True)
            prior.publish(env,bundles,'b4','teaching-b-v2')
            verify_multiconcept(base,env,role,out)
    (out/'r3-browser-result.json').write_text(json.dumps({'passed':True,'identity':identity,'mixed100k':load,'reportConcurrency':4 if load else 0,'jarSha256':hashlib.sha256((root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()).hexdigest(),'buildId':(root/'apps/web/.next/BUILD_ID').read_text().strip()},indent=2))

if __name__=='__main__':run()
