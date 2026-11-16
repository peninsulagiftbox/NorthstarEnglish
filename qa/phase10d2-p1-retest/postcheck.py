import json,os,subprocess,hashlib,importlib.util,sys,runpy
from pathlib import Path
root=Path(__file__).resolve().parents[2];main=Path('/Users/wangshiqi/Project/NorthstarEnglish');out=root/'qa/phase10d2-p1-retest/evidence';private=root/'.local/qa-p1-retest'
env=json.loads((private/'env.json').read_text());env['MYSQL_PWD']=env['DB_MIGRATION_PASSWORD']
r=subprocess.run(['/usr/local/mysql/bin/mysql','--protocol=TCP','-h127.0.0.1','-P3374','-unorthstar_migrator','-N','--batch','northstar_phase01_test'],env=env,input="SELECT VERSION(),@@server_uuid; SELECT version,success FROM flyway_schema_history ORDER BY installed_rank; SELECT (SELECT COUNT(*) FROM concept_review_card),(SELECT COUNT(*) FROM concept_review_source),(SELECT COUNT(*) FROM concept_review_result),(SELECT COUNT(*) FROM exercise_attempt);",capture_output=True,text=True)
(out/'db-after.log').write_text(r.stdout+r.stderr)
with (out/'commands.jsonl').open('a') as f:f.write(json.dumps({'label':'db-after','exit_code':r.returncode})+'\n')
assert r.returncode==0
spec=importlib.util.spec_from_file_location('qa_runtime',main/'qa/phase10d2-p1/tools/qa_runtime.py');q=importlib.util.module_from_spec(spec);spec.loader.exec_module(q);sys.modules['qa_runtime']=q;q.OUT=out
before=json.loads((out/'failure-db-read-checks.json').read_text())['before_sha256_by_table']
runpy.run_path(str(main/'qa/phase10d2-p1/tools/verify_failure_db.py'),run_name='__main__')
after=json.loads((out/'failure-db-read-checks.json').read_text())['after_sha256_by_table'];assert before==after
(out/'whole-run-db-unchanged.json').write_text(json.dumps({'result':'PASS','before':before,'after':after},indent=2))
print('PASS whole-run original failure DB unchanged, fresh test cleanup empty')
