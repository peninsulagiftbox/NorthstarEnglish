#!/usr/bin/env python3
"""Preserve independent fixture universes instead of deleting immutable learning facts."""
import json,sys,os
import phase10f as f
r=f.r
import importlib.util
spec=importlib.util.spec_from_file_location('r3migration',r.ROOT/'scripts/phase10f-r3-migrations.py');migration=importlib.util.module_from_spec(spec);spec.loader.exec_module(migration)
cases=[('teaching','TeachingIntegrationTest,TeachingContractTest,EvidencePolicyTest',{}),('be2','*,!TeachingIntegrationTest,!TeachingContractTest,!MultiCourseIntegrationTest,!ContentImportR1IntegrationTest,!ContentImportBaselineWindowTest,!ContentImportRestoreIntegrationTest,!CatalogIntegrationTest,!KnowledgeNormalizationIntegrationTest,!KnowledgeSourcesIntegrationTest,!ConceptReviewIntegrationTest',{}),
 ('catalog','CatalogIntegrationTest',{}),('normalization','KnowledgeNormalizationIntegrationTest',{}),('sources','KnowledgeSourcesIntegrationTest',{}),('concept','ConceptReviewIntegrationTest',{'WEB_PORT':'3196'}),('multi','MultiCourseIntegrationTest',{}),('r1','ContentImportR1IntegrationTest',{})]
selected=set(sys.argv[1:]);results=[];run_id=str(__import__('time').time_ns())[-8:]
for label,tests,extra in cases:
 if selected and label not in selected:continue
 role='regress-'+label+'-'+run_id
 try:
  migration.prepare(role);env=f.target(role);env.update(extra);env.pop('NORTHSTAR_TEACHING_SAMPLES',None)
  if label=='teaching':
   env['NORTHSTAR_TEACHING_SAMPLES']=str(r.ROOT/'.local/phase10f/samples')
   env['NORTHSTAR_TEACHING_RECORDING']=str(r.STATE/'synthetic.webm')
  cp=str(r.ROOT/'apps/api/target/classes')+os.pathsep+(r.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()
  r.record('migrate-'+role,[env['JAVA_HOME']+'/bin/java','-cp',cp,str(r.ROOT/'scripts/phase10f-r3/Migrate.java')],env=env,cwd=r.ROOT)
  f.isolated.grant(role)
  import shutil
  shutil.copytree(f.original/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
  r.record('seed-'+role,[env['JAVA_HOME']+'/bin/java','-jar',str(r.ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=r.ROOT)
  if label=='r1':
   out=r.OUT/('r1-regression-'+str(__import__('time').time_ns()));out.mkdir();env['NORTHSTAR_R1_EVIDENCE']=str(out)
  r.record('regression-'+label,['apps/api/mvnw','-f','apps/api/pom.xml','-Dtest='+tests,'test'],env=env,cwd=r.ROOT,timeout=1800)
  results.append(dict(case=label,passed=True))
 except Exception as error:results.append(dict(case=label,passed=False,error=str(error)))
 finally:
  try:f.isolated.docker('stop',f.isolated.verify(role)['container'])
  except Exception:pass
(r.OUT/('regression-groups-'+str(__import__('time').time_ns())+'.json')).write_text(json.dumps(results,indent=2));print(json.dumps(results));assert all(x['passed'] for x in results)
