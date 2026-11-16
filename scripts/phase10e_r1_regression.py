#!/usr/bin/env python3
"""Separate data-dependent suites, retaining every campaign container and log."""
import sys
import phase10e_r1 as r1
r=r1.r
iso=r1.isolated
role,kind=sys.argv[1:3]
iso.prepare(role)
env=iso.environment(role)
if kind in {'full','knowledge'}: env['WEB_PORT']='3196'
runtime=r.ROOT/'apps/api/target'
cp=str(runtime/'classes')+':'+(runtime/'import-classpath.txt').read_text().strip()
r.record('migrate-'+role,[env['JAVA_HOME']+'/bin/java','-cp',cp,str(r.ROOT/'scripts/phase10e/Migrate.java')],env=env,cwd=r.ROOT)
iso.grant(role)
if kind in {'full','knowledge','lifecycle'}:
    import shutil
    shutil.copytree(r.ROOT/'content',r1.Path(env['NORTHSTAR_CONTENT_ROOT']),dirs_exist_ok=True)
    r.record('seed-'+role,[env['JAVA_HOME']+'/bin/java','-jar',str(runtime/'northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT']],env=env,cwd=r.ROOT)
if kind=='full':
    tests='*,!KnowledgeSourcesIntegrationTest,!ContentImportIntegrationTest,!ContentImportRecoveryIntegrationTest,!ContentImportRestoreIntegrationTest,!ContentImportR1IntegrationTest,!ContentImportBaselineWindowTest'
elif kind=='knowledge':tests='KnowledgeSourcesIntegrationTest'
elif kind=='lifecycle':tests='ContentImportIntegrationTest,ContentImportRecoveryIntegrationTest,CoreContentTest'
elif kind=='r1':
    env['NORTHSTAR_R1_CASE_EVIDENCE']=str(r.OUT/'publication-final')
    (r.OUT/'publication-final').mkdir(exist_ok=True)
    iso.sql(role,"SET GLOBAL log_output='TABLE'; SET GLOBAL general_log=ON;")
    tests='ContentImportR1IntegrationTest'
else:raise SystemExit('full | knowledge | lifecycle | r1')
r.record('java-'+kind+'-'+role,['apps/api/mvnw','-f','apps/api/pom.xml','-Dtest='+tests,'test'],env=env,cwd=r.ROOT,timeout=1800)
if kind=='r1':
    iso.sql(role,'SET GLOBAL general_log=OFF;')
    (r.OUT/'publication-final/publication-sql-timeline.tsv').write_bytes(iso.sql(role,"SELECT event_time,thread_id,command_type,argument FROM mysql.general_log WHERE user_host LIKE '%northstar_importer%' ORDER BY event_time"))
    for table in ['lesson','lesson_version','publication_audit','import_entry','import_batch']:
        (r.OUT/'publication-final'/('final-'+table+'.tsv')).write_bytes(iso.sql(role,'SELECT * FROM '+table,schema='northstar_phase01_test'))
