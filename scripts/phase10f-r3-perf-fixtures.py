#!/usr/bin/env python3
"""Append deterministic synthetic edge cases to a UUID-verified teaching test database."""
from datetime import datetime, timedelta
import json
import sys
import time
from uuid import NAMESPACE_URL, uuid5
import phase10f as f

role = sys.argv[1]
identity = f.isolated.verify(role)
assert str(identity['port']) != '3308'
label = 'r3-perf-fixtures-' + str(time.time_ns())
base_time = datetime(2026, 11, 11)
legacy = '00000000-0000-4000-8000-000000000001'
other = str(uuid5(NAMESPACE_URL, label + '-account'))

def literal(value):
    return "'" + str(value).replace("'", "''") + "'"

queries = [f"INSERT INTO user_account(id,display_name) VALUES({literal(other)},'Synthetic performance account')"]
cases = []

def attempt(name, seconds=0, purpose='immediate', baseline=None, exposure='confirmed',
            text=False, answer=False, hint=False, first=True, context='original',
            scenario='original', knowledge=True, owner=legacy, exercise='target', has_context=True):
    identifier = str(uuid5(NAMESPACE_URL, label + '-' + name))
    event = str(uuid5(NAMESPACE_URL, label + '-event-' + name))
    measured = (base_time + timedelta(seconds=seconds)).isoformat(sep=' ', timespec='milliseconds')
    selection = ("SELECT e.* FROM exercise e WHERE e.kind='dictation' ORDER BY e.id LIMIT 1"
        if exercise == 'legacy' else
        "SELECT e.* FROM exercise e WHERE EXISTS(SELECT 1 FROM exercise_knowledge k "
        "WHERE k.exercise_id=e.id AND k.role='target') ORDER BY e.id LIMIT 1")
    queries.append(f"INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) "
        f"VALUES({literal(event)},REPEAT('0',64),JSON_OBJECT(),{literal(owner)})")
    queries.append(f"""INSERT INTO exercise_attempt(id,event_id,lesson_id,version_id,sentence_id,
        exercise_id,raw_text,correct,answer_exposed,algorithm_version,result_json,client_occurred_at,owner_key)
        SELECT {literal(identifier)},{literal(event)},e.lesson_id,e.version_id,e.sentence_id,e.id,
            'Synthetic performance fixture',{int(len(cases) % 2 == 0)},FALSE,'english_token_v1',
            JSON_OBJECT(),'2026-11-11T00:00:00Z',{literal(owner)} FROM ({selection}) e""")
    if has_context:
        queries.append(f"""INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,
            exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,
            baseline_attempt_id,measured_at) VALUES({literal(identifier)},{literal(purpose)},
            {literal(context)},{literal(scenario)},{literal(exposure)},{int(text)},{int(answer)},
            {int(hint)},{int(first)},'local_evidence_v1',
            {'NULL' if baseline is None else literal(baseline)},{literal(measured)})""")
    if knowledge:
        queries.append(f"""INSERT INTO attempt_knowledge(attempt_id,occurrence_id,exercise_id,version_id,
            concept_id,revision_id,sentence_id,role,source_json,source_sha256)
            SELECT a.id,k.occurrence_id,a.exercise_id,a.version_id,k.concept_id,o.revision_id,
                a.sentence_id,k.role,JSON_OBJECT('kind','synthetic_performance'),REPEAT('0',64)
            FROM exercise_attempt a JOIN exercise_knowledge k ON k.exercise_id=a.exercise_id
            JOIN knowledge_occurrence o ON o.id=k.occurrence_id WHERE a.id={literal(identifier)}""")
    cases.append(dict(name=name,id=identifier,purpose=purpose,baseline=baseline,seconds=seconds,owner=owner))
    return identifier

for index in range(240):
    attempt('ordered-' + str(index), seconds=(index % 7) * 86400,
        exposure='unknown' if index % 5 == 0 else 'confirmed', exercise='legacy', knowledge=False)
attempt('legacy-no-context', has_context=False, knowledge=False, exercise='legacy')
attempt('prompt-text', text=True)
attempt('prompt-answer', answer=True)
attempt('prompt-hint', hint=True)
attempt('repetition', first=False)
attempt('exposed', exposure='exposed')
for seconds in (-1, 23*3600, 86400, 259200, 259201, 432000, 777600, 777601):
    baseline = attempt('baseline-' + str(seconds))
    attempt('delay-' + str(seconds), seconds=seconds, purpose='delayed', baseline=baseline)
baseline = attempt('transfer-baseline')
attempt('transfer-positive', seconds=86400, purpose='transfer', baseline=baseline,
    context='other-room', scenario='other-task')
attempt('transfer-same-context', seconds=86400, purpose='transfer', baseline=baseline, scenario='other-task')
attempt('transfer-same-scenario', seconds=86400, purpose='transfer', baseline=baseline, context='other-room')
attempt('missing-baseline', seconds=86400, purpose='delayed')
no_knowledge = attempt('unqualified-baseline', knowledge=False)
attempt('unqualified-delay', seconds=86400, purpose='delayed', baseline=no_knowledge)
outside = attempt('out-of-scope-baseline', knowledge=False, exercise='legacy')
attempt('out-of-scope-delay', seconds=86400, purpose='delayed', baseline=outside)
attempt('other-owner', owner=other)

sql = 'START TRANSACTION;\n' + ';\n'.join(queries) + ';\nCOMMIT;'
f.isolated.sql(role, sql, schema='northstar_phase01_test')
(f.r.OUT/(label+'.sql')).write_text(sql)
(f.r.OUT/(label+'.json')).write_text(json.dumps(dict(role=role,identity=identity,cases=cases),indent=2))
print(json.dumps(dict(role=role,cases=len(cases),label=label)))
