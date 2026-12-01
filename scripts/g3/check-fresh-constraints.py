#!/usr/bin/env python3
"""Verify metadata and exact MySQL rejection diagnostics on the rehearsal only."""
from security import require
import importlib.util
import json
from pathlib import Path
import sys

path=Path(__file__).with_name('personal-beta.py')
spec=importlib.util.spec_from_file_location('operations',path)
ops=importlib.util.module_from_spec(spec)
spec.loader.exec_module(ops)
root=Path(sys.argv[1]).resolve()
require((root.is_relative_to(ops.ROOT/'.local/g3')), 'SecurityGuardError: check-fresh-constraints.py:13')
config=json.loads((root/'operations.json').read_text())
require((config['campaign'].startswith('northstar-g3-install-')), 'SecurityGuardError: check-fresh-constraints.py:15')
run=ops.open_run(config);role=config['role'];run.start(role)
try:
    counts=run.sql(role,"SELECT CONSTRAINT_TYPE,COUNT(*) FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() GROUP BY CONSTRAINT_TYPE ORDER BY CONSTRAINT_TYPE; SELECT 'TRIGGERS',COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()").decode()
    before=run.snapshot(role,'before-negative-probes')
    probes={
        'duplicate-email':("INSERT INTO user_account(id,email,display_name) SELECT UUID(),email,'duplicate probe' FROM user_account WHERE email IS NOT NULL LIMIT 1",'ERROR 1062'),
        'foreign-key':("INSERT INTO auth_session(token_hash,account_id,expires_at) VALUES (REPEAT('a',64),'ffffffff-ffff-4fff-8fff-ffffffffffff',UTC_TIMESTAMP(3))",'ERROR 1452'),
        'immutable-quiz':("UPDATE exercise_set SET set_hash=set_hash WHERE frozen=TRUE",'Frozen quiz set is immutable')}
    for name,(query,diagnostic) in probes.items():
        run.sql(role,query,expected=(1,))
        log=run.out/f'{run.counter:04d}-docker-exec.log'
        require((diagnostic in log.read_text()), name)
    run.compare(before,run.snapshot(role,'after-negative-probes'),'negative-probes-exact',False)
    result=dict(status='PASS',counts=counts.splitlines(),negativeChecks=list(probes),
                exactDiagnosticsChecked=True,dataUnchanged=True,privateEvidence=str(run.out.relative_to(ops.ROOT)))
    ops.save(ops.ROOT/'docs/release/g3/constraint-checks.json',result)
    print(json.dumps(result,indent=2))
finally:
    run.compose(role,'stop','mysql')
