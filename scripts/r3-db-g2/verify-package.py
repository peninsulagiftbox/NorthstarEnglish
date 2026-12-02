#!/usr/bin/env python3
"""Verify frozen package bytes and qualification evidence without starting a database."""
import hashlib,json,sys
from pathlib import Path
root=Path(sys.argv[1]).resolve()
manifest=json.loads((root/'MANIFEST.json').read_text())
for name,digest in manifest.items():
 p=root/name
 assert p.is_relative_to(root) and p.is_file(),name
 assert hashlib.sha256(p.read_bytes()).hexdigest()==digest,name
actual={str(p.relative_to(root)) for p in root.rglob('*') if p.is_file() and p != root/'MANIFEST.json'}
assert actual==set(manifest),'File set differs from sealed manifest'
contract=json.loads((root/'DELIVERY_CONTRACT.json').read_text())
assert contract['status']=='DB_INTEGRATION_READY',contract
for key in ('MYSQL_1553_FIXED','MIGRATION_HISTORY_MATRIX_STATUS','PERF_INDEX_MIGRATIONS_STATUS','NONEMPTY_UPGRADE_STATUS','RESTORE_STATUS'):assert contract[key]=='PASS',key
assert json.loads((root/'evidence/final/RESULT.json').read_text())['DB_INTEGRATION_READY'] is True
assert all(v=='PASS' for v in json.loads((root/'evidence/final/QUALIFICATION.json').read_text()).values())
print(json.dumps(dict(status='PACKAGE_INTEGRITY_PASS',files=len(manifest),manifestSha256=hashlib.sha256((root/'MANIFEST.json').read_bytes()).hexdigest(),receiverAcceptance='PENDING_R3_REL_INDEPENDENT_VERIFICATION'),indent=2))
