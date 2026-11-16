#!/usr/bin/env python3
import json,subprocess
import phase10f as f
role=next(k for k in json.loads((f.r.OUT/'r3-migration-result.json').read_text())['identities'] if k.startswith('r3-restored-'))
def sql(q):return f.isolated.sql(role,q,schema='northstar_phase01_test')
legacy='00000000-0000-4000-8000-000000000001'
key=sql('SELECT knowledge_point_id FROM vocabulary_favorite ORDER BY knowledge_point_id LIMIT 1').decode().strip()
results=[]
queries={
 'duplicate_owner_rejected':f"INSERT INTO vocabulary_favorite(owner_key,knowledge_point_id,favorite) VALUES('{legacy}','{key}',TRUE)",
 'orphan_rejected':f"INSERT INTO vocabulary_favorite(owner_key,knowledge_point_id,favorite) VALUES('{legacy}','missing-r3-knowledge',TRUE)",
 'referenced_parent_delete_rejected':f"DELETE FROM knowledge_point WHERE id='{key}'",
}
for name,query in queries.items():
 try:sql(query);raise AssertionError(name)
 except subprocess.CalledProcessError as error:
  assert b'ERROR' in error.stderr
  (f.r.OUT/(name+'.log')).write_bytes(error.stderr);results.append({'test':name,'passed':True})
value=sql(f"START TRANSACTION; INSERT INTO vocabulary_favorite(owner_key,knowledge_point_id,favorite) VALUES('00000000-0000-4000-8000-000000000002','{key}',TRUE); SELECT COUNT(*) FROM vocabulary_favorite WHERE knowledge_point_id='{key}'; ROLLBACK;")
assert value.strip()==b'2';results.append({'test':'same_content_two_owners','passed':True})
assert sql(f"SELECT COUNT(*) FROM vocabulary_favorite WHERE owner_key<>'{legacy}'").strip()==b'0'
assert sql("SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND TRIGGER_NAME='plan_instance_no_update'").strip()==b'1'
(f.r.OUT/'r3-sql-checks.json').write_text(json.dumps(results,indent=2))
print(json.dumps(results))
