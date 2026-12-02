#!/usr/bin/env python3
"""R3-QA: immutable source copy, fresh labelled DBs, exit-code/raw-log journal."""
import hashlib,json,os,sys,time,subprocess,shutil,importlib.util,traceback
from pathlib import Path
ROOT=Path(os.environ.get('NORTHSTAR_QA_ROOT','/private/tmp/northstar-r3-qa-g2-20261115'))
OUT=Path(os.environ.get('NORTHSTAR_QA_OUT','/Users/wangshiqi/Project/NorthstarEnglish/docs/qa/phase10f/r3-qa-g2-20261115'))
sys.path.insert(0,str(ROOT/'scripts'));import phase10f as f
f.r.OUT=OUT;f.isolated.LABEL=os.environ.get('NORTHSTAR_QA_LABEL','northstar-r3-qa-g2-20261115')
MANIFEST=json.loads((OUT/'candidate.json').read_text())['manifestSha256']
agent=str(Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar')
def record(name,argv,env=None,cwd=ROOT,expected=(0,),timeout=900):
 env=env or f.environment();start=time.time();log=OUT/(name+'-'+str(time.time_ns())+'.log')
 p=subprocess.run(argv,cwd=cwd,env=env,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=timeout)
 raw=p.stdout
 for k,v in env.items():
  if 'PASSWORD' in k and v:raw=raw.replace(v.encode(),b'<REDACTED>')
 log.write_bytes(raw)
 row=dict(name=name,argv=[str(x) for x in argv],cwd=str(cwd),started=start,seconds=round(time.time()-start,2),exitCode=p.returncode,manifestSha256=MANIFEST,dbUuid=env.get('NORTHSTAR_EXPECTED_DB_UUID'),dbSchema=env.get('DB_NAME'),dbPort=env.get('MYSQL_PORT'),log=log.name,sha256=hashlib.sha256(raw).hexdigest())
 with (OUT/'commands.jsonl').open('a') as h:h.write(json.dumps(row)+'\n')
 print(name,p.returncode,flush=True)
 if p.returncode not in expected:raise RuntimeError(name+' failed: '+log.name)
 return p
f.r.record=record
def module(name,path):
 spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
migration=module('qa_migration',ROOT/'scripts/phase10f-r3-migrations.py')
def build():
 env=f.environment()
 for name,cmd in [('versions',['sh','-c','java -version && node -v && npm -v && python3 --version']),('npm-ci',['npm','ci','--ignore-scripts','--offline']),('typecheck',['npm','run','typecheck']),('node-tests',['npm','test']),('web-build',['npm','run','build']),('java-package',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','-DskipTests','package']),('java-unit',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','-Dtest=!**/*IntegrationTest','-DargLine=-javaagent:'+agent,'test']),('classpath',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','dependency:build-classpath','-Dmdep.outputFile=target/import-classpath.txt']),('python-tests',['python3','-m','unittest','discover','-s','scripts/tests','-p','test_data_transfer.py'])]:
  try:record(name,cmd,env)
  except Exception as e:print(str(e),flush=True)
def group(label,tests):
 role='qa-'+label;identity=migration.prepare(role);env=f.target(role)
 if label=='teaching':
  env['NORTHSTAR_TEACHING_SAMPLES']=str(ROOT/'.local/phase10f/samples');env['NORTHSTAR_TEACHING_RECORDING']=str(ROOT/'.local/phase10f-r3/synthetic.webm')
 else:env.pop('NORTHSTAR_TEACHING_SAMPLES',None)
 cp=str(ROOT/'apps/api/target/classes')+os.pathsep+(ROOT/'apps/api/target/import-classpath.txt').read_text().strip()
 record('migrate-'+label,[env['JAVA_HOME']+'/bin/java','-cp',cp,str(ROOT/'scripts/phase10f-r3/Migrate.java')],env)
 f.isolated.grant(role,schemas=['northstar_phase01_test']);shutil.copytree(ROOT/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
 record('seed-'+label,[env['JAVA_HOME']+'/bin/java','-jar',str(ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env)
 record('tests-'+label,['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','-Dtest='+tests,'-DargLine=-javaagent:'+agent,'test'],env)
 shutil.copytree(ROOT/'apps/api/target/surefire-reports',OUT/('surefire-'+label),dirs_exist_ok=True)
 migration.metadata(role,'qa-'+label+'-final')
if __name__=='__main__':
 action=sys.argv[1]
 if action=='build':build()
 elif action=='group':group(sys.argv[2],sys.argv[3])
 elif action=='browser':
  runtime=module('phase10f_runtime',Path(__file__).parent/'runtime.py');sys.modules['phase10f_runtime']=runtime
  actual=f.r.record
  def browser_record(name,argv,**kw):
   if name=='r3-fixtures':return actual(name,['python3','-c',"from pathlib import Path; assert (Path('.local/phase10f/samples/a/package.json')).is_file(); print('Using frozen fixture copy; source generator is intentionally not rerun')"],**kw)
   return actual(name,argv,**kw)
  f.r.record=browser_record
  module('qa_e2e',ROOT/'scripts/phase10f-r3-e2e.py').run()
