#!/usr/bin/env python3
"""Measure real transactional inserts before/after experiment indexes, rolling fixture writes back."""
import json
import math
import os
import statistics
import subprocess
import sys
import time
from uuid import uuid4
import phase10f as f

role = sys.argv[1]
assert role.startswith('r3-perftune-')
identity = f.isolated.verify(role)
assert str(identity['port']) != '3308'
out = f.r.OUT / ('r3-index-cost-' + str(time.time_ns()))
out.mkdir()
env = f.target(role)
env['MYSQL_PWD'] = env['DB_PASSWORD']
client = ['mysql','--protocol=TCP','-h','127.0.0.1','-P',str(identity['port']),
          '-u','northstar_app','-N','-B','northstar_phase01_test']

def execute(query):
    return subprocess.check_output(client + ['-e', query], env=env).decode().strip()

def admin(query):
    return f.isolated.sql(role, query, schema='northstar_phase01_test')

indexes = {
    'idx_attempt_owner_exercise': ('exercise_attempt','owner_key,exercise_id'),
    'idx_attempt_owner_report': ('exercise_attempt','owner_key,id,correct'),
    'idx_context_purpose_baseline': ('attempt_context','purpose,baseline_attempt_id'),
}
before = execute('SELECT COUNT(*) FROM exercise_attempt')
admin('SET GLOBAL innodb_buffer_pool_size=536870912')
for name, (table, columns) in indexes.items():
    admin(f'DROP INDEX {name} ON {table}')

identifiers = [str(uuid4()) for unused in range(100)]
events = [str(uuid4()) for unused in range(100)]
receipt_values = ','.join(f"('{event}',REPEAT('0',64),JSON_OBJECT())" for event in events)
batch = ' UNION ALL '.join(f"SELECT '{identifier}' AS id,'{event}' AS event_id"
    for identifier,event in zip(identifiers,events))
contexts = ','.join(f"('{identifier}','immediate','synthetic-index-cost','synthetic-index-cost',"
    "'confirmed',FALSE,FALSE,FALSE,TRUE,'local_evidence_v1','2026-11-14')" for identifier in identifiers)
query = f"""SET @started=UTC_TIMESTAMP(6);
START TRANSACTION;
INSERT INTO command_receipt(event_id,payload_hash,response_json) VALUES {receipt_values};
INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,exercise_id,raw_text,
 correct,answer_exposed,algorithm_version,result_json,client_occurred_at)
 SELECT b.id,b.event_id,e.lesson_id,e.version_id,e.sentence_id,e.id,'Synthetic index cost',
 FALSE,FALSE,'english_token_v1',JSON_OBJECT(),'2026-11-14T00:00:00Z'
 FROM ({batch}) b CROSS JOIN (SELECT * FROM exercise WHERE kind='dictation' ORDER BY id LIMIT 1) e;
INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,exposure,
 text_observed,answer_observed,hint_used,first_independent,policy_version,measured_at) VALUES {contexts};
ROLLBACK;
SELECT TIMESTAMPDIFF(MICROSECOND,@started,UTC_TIMESTAMP(6))/1000;"""
(out/'insert-100.sql').write_text(query)
results = {}
try:
    for label, names in [('original',[]),('dictation',['idx_attempt_owner_exercise']),
            ('report',['idx_attempt_owner_report','idx_context_purpose_baseline'])]:
        for name in names:
            table, columns = indexes[name]
            admin(f'CREATE INDEX {name} ON {table}({columns})')
        for unused in range(3): execute(query)
        samples = [float(execute(query)) for unused in range(30)]
        ordered = sorted(samples)
        results[label] = dict(samplesMs=samples,p50Ms=statistics.median(samples),
            p95Ms=ordered[math.ceil(.95*len(samples))-1],maxMs=max(samples))
        print(label, results[label]['p50Ms'], results[label]['p95Ms'], flush=True)
finally:
    present = admin("SELECT INDEX_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() "
                    "AND INDEX_NAME IN ('idx_attempt_owner_exercise','idx_attempt_owner_report','idx_context_purpose_baseline')").decode().splitlines()
    for name, (table, columns) in indexes.items():
        if name not in present: admin(f'CREATE INDEX {name} ON {table}({columns})')
    admin('ANALYZE TABLE exercise_attempt,attempt_context')
after = execute('SELECT COUNT(*) FROM exercise_attempt')
assert before == after
(out/'index-sizes.tsv').write_bytes(admin("SELECT table_name,index_name,stat_value*@@innodb_page_size AS bytes "
    "FROM mysql.innodb_index_stats WHERE database_name=DATABASE() AND stat_name='size' "
    "AND index_name IN ('idx_attempt_owner_exercise','idx_attempt_owner_report','idx_context_purpose_baseline')"))
(out/'result.json').write_text(json.dumps(dict(role=role,rowsBefore=int(before),rowsAfter=int(after),
    batchAttempts=100,method='server elapsed per transaction including rollback, three warmups then 30 samples',
    results=results),indent=2))
