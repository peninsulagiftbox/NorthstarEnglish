from pathlib import Path
import sys,os,subprocess,json,shutil,importlib.util
root=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');sys.path.insert(0,str(root/'scripts'));import phase10f as f
f.isolated.LABEL='northstar-r3-rel-g1-02-20261115';f.r.OUT.mkdir(parents=True,exist_ok=True)
spec=importlib.util.spec_from_file_location('migration',root/'scripts/phase10f-r3-migrations.py');migration=importlib.util.module_from_spec(spec);spec.loader.exec_module(migration)
role='receiver-targeted';env=f.environment();env['MAVEN_OPTS']='-Djdk.attach.allowAttachSelf=false';agent=str(Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar')
f.r.record('dependency-classpath',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','dependency:build-classpath','-Dmdep.outputFile=target/import-classpath.txt'],env=env,cwd=root)
identity=migration.prepare(role);env=f.target(role);env.pop('NORTHSTAR_TEACHING_SAMPLES',None)
cp=str(root/'apps/api/target/classes')+os.pathsep+(root/'apps/api/target/import-classpath.txt').read_text().strip()
f.r.record('migrate-receiver',[env['JAVA_HOME']+'/bin/java','-cp',cp,str(root/'scripts/phase10f-r3/Migrate.java')],env=env,cwd=root)
f.isolated.grant(role,schemas=['northstar_phase01_test'])
shutil.copytree(f.original/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
f.r.record('seed-receiver',[env['JAVA_HOME']+'/bin/java','-jar',str(root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=root)
tests='LocalAccessFilterTest,PracticeIntegrationTest,ReportExportIntegrationTest,QuizReportR1IntegrationTest,StudyIntegrationTest,ExerciseIntegrationTest,QuizAtomicIntegrationTest,QuizReviewIntegrationTest,ReadingIntegrationTest,PasswordHasherTest'
f.r.record('receiver-targeted-tests',['apps/api/mvnw','-f','apps/api/pom.xml','-B','-o','-Dtest='+tests,'-DargLine=-javaagent:'+agent,'test'],env=env,cwd=root,timeout=900)
migration.metadata(role,'receiver-targeted-final');print('RECEIVER_TARGETED_TESTS_PASS',flush=True)
