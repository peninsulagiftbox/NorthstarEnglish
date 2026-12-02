from pathlib import Path
import sys,os,importlib.util,shutil
root=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');sys.path.insert(0,str(root/'scripts'));import phase10f as f
f.isolated.LABEL='northstar-r3-rel-g1-02-20261115';f.r.OUT.mkdir(parents=True,exist_ok=True)
spec=importlib.util.spec_from_file_location('migration',root/'scripts/phase10f-r3-migrations.py');m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
role='receiver-teaching';identity=m.prepare(role);env=f.target(role)
fixtures=Path('/Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish/.local');samples=root/'.local/receiver-teaching-samples';shutil.copytree(fixtures/'phase10f/samples',samples,dirs_exist_ok=True);env['NORTHSTAR_TEACHING_SAMPLES']=str(samples)
recording=root/'.local/receiver-synthetic.webm';shutil.copyfile(fixtures/'phase10f-r3/synthetic.webm',recording);env['NORTHSTAR_TEACHING_RECORDING']=str(recording)
cp=str(root/'apps/api/target/classes')+os.pathsep+(root/'apps/api/target/import-classpath.txt').read_text().strip()
f.r.record('migrate-teaching',[env['JAVA_HOME']+'/bin/java','-cp',cp,str(root/'scripts/phase10f-r3/Migrate.java')],env=env,cwd=root);f.isolated.grant(role,schemas=['northstar_phase01_test']);shutil.copytree(f.original/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
f.r.record('seed-teaching',[env['JAVA_HOME']+'/bin/java','-jar',str(root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=root)
f.r.record('receiver-teaching-tests',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','-Dtest=TeachingIntegrationTest,TeachingContractTest,EvidencePolicyTest','-DargLine=-javaagent:'+str(Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar'),'test'],env=env,cwd=root,timeout=600)
print('RECEIVER_TEACHING_TESTS_PASS')
