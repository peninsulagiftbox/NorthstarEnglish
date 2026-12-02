#!/usr/bin/env python3
"""Read-only reconciliations of synthetic history and R1 restart durability."""
import hashlib
import json
import subprocess
import time
import phase10e_r1 as r1
r=r1.r;iso=r1.isolated

def run():
    transfer=json.loads(sorted(r.OUT.glob('transfer-*.json'))[-1].read_text())
    schema=transfer['schema'];source='lifecycle';target='restore-r1'
    learning=['study_resume','user_setting','command_receipt','study_stage','exercise_draft','exercise_attempt','learning_evidence','study_event','review_item','review_source','vocabulary_favorite','reading_progress','reading_answer','writing_draft','writing_revision','personal_recording','recording_observation','practice_progress','quiz_progress','quiz_run','quiz_answer','quiz_run_item','review_result','attempt_knowledge','concept_review_card','concept_review_source','concept_review_result']
    present=set(iso.sql(source,'SHOW TABLES',schema='northstar_phase01_test').decode().splitlines());results={}
    for table in learning:
        if table not in present:continue
        keys=iso.sql(source,"SELECT column_name FROM information_schema.key_column_usage WHERE table_schema='northstar_phase01_test' AND table_name='"+table+"' AND constraint_name='PRIMARY' ORDER BY ordinal_position").decode().splitlines()
        query='SELECT * FROM `'+table+'` ORDER BY '+','.join('`'+k+'`' for k in keys)
        left=iso.sql(source,query,schema='northstar_phase01_test');right=iso.sql(target,query,schema=schema)
        assert left==right,table+' history changed after new import'
        results[table]={'sourceSha256':hashlib.sha256(left).hexdigest(),'restoredAfterNewImportSha256':hashlib.sha256(right).hexdigest(),'rows':len(left.splitlines())}
    assert results['exercise_attempt']['rows']>0 and results['writing_revision']['rows']>=2
    (r.OUT/'history-protection.json').write_text(json.dumps({'tables':results,'passed':True,'scope':'synthetic Demo plus imported fixture learning records; no personal DB'},indent=2))
    data=json.loads((iso.STATE/'final-r1/state.json').read_text())
    d=json.loads(iso.docker('inspect',data['container']))[0]
    if not d['State']['Running']:r.record('restart-final-r1-for-reconcile',['docker','start',data['container']],cwd=r.ROOT)
    for _ in range(60):
        try:iso.verify('final-r1');break
        except (subprocess.CalledProcessError,AssertionError):time.sleep(.5)
    else:raise RuntimeError('final-r1 restart unavailable')
    durability={}
    for table in ['lesson','lesson_version','publication_audit','import_entry','import_batch']:
        before=(r.OUT/('final-'+table+'.tsv')).read_bytes();after=iso.sql('final-r1','SELECT * FROM '+table,schema='northstar_phase01_test')
        assert before==after,'restart drift: '+table
        durability[table]=hashlib.sha256(after).hexdigest()
    mismatches=iso.sql('final-r1',"SELECT COUNT(*) FROM import_entry e JOIN import_batch b ON b.package_id=e.package_id WHERE e.state<>b.state",schema='northstar_phase01_test').decode().strip()
    assert mismatches=='0'
    (r.OUT/'database-restart-reconcile.json').write_text(json.dumps({'identity':data,'unchangedTables':durability,'batchEntryMismatches':0,'passed':True},indent=2))
    print('PASS: nonempty learning history preserved after restore/new import; R1 publication facts unchanged after actual MySQL restart')

if __name__=='__main__':run()
