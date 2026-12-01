#!/usr/bin/env python3
"""Allowlist fresh-install summaries and technical logs, excluding DB/media/secrets."""
from security import require
import hashlib
import json
from pathlib import Path
import re
import zipfile

ROOT=Path(__file__).resolve().parents[2]
release=ROOT/'docs/release/g3'
paths=[*release.glob('*.md'),*release.glob('*.json'),*release.glob('history/20261116-before-fresh/*.md'),
       ROOT/'docs/progress/PHASE_G3.md',ROOT/'docs/user/NORTHSTAR_PERSONAL_BETA_GUIDE.md',
       *list((ROOT/'scripts/g3').glob('*.py')),*list((ROOT/'scripts/g3').glob('*.java')),
       *list((ROOT/'scripts/g3').glob('*.command')),*list((ROOT/'database/fresh-install').glob('*.sql')),
       ROOT/'output/playwright/g3/fresh-install-lesson.png',ROOT/'.local/g3/fresh-content-validation.log',
       ROOT/'.local/g3/fresh-jvm-heap.log']
result=json.loads((release/'fresh-install-result.json').read_text())
evidence=ROOT/result['privateEvidence']
paths.extend(evidence.glob('*fresh-flyway-None.log'))
paths.extend(evidence/name for name in ('initialized-history.tsv','repeated-history.tsv','restored-history.tsv',
    'restore-exact-comparison.json','restart-exact-comparison.json','repeated-start-exact-comparison.json','restored-integrity.json'))
files={}
for path in paths:
    name=str(path.relative_to(ROOT))
    if path.is_relative_to(ROOT/'.local'):name='technical-evidence/'+path.name
    raw=path.read_bytes()
    if path.suffix!='.png':
        raw=raw.replace(str(Path.home()).encode(),b'<HOME>').replace(b'wangshiqi',b'<USER>')
        require((not re.search(rb'"password"\s*:|"token"\s*:|"cookie"\s*:|^MYSQL_ROOT_PASSWORD=|^-{5}BEGIN [A-Z ]*PRIVATE KEY',raw,re.M|re.I)), name)
    files[name]=raw
files['SHA256SUMS']=''.join(hashlib.sha256(raw).hexdigest()+'  '+name+'\n' for name,raw in sorted(files.items())).encode()
destination=ROOT/'output/review/northstar-g3-fresh-install-sanitized-evidence.zip'
destination.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(destination,'w',zipfile.ZIP_DEFLATED) as archive:
    for name,raw in sorted(files.items()):archive.writestr(name,raw)
with zipfile.ZipFile(destination) as archive:
    require((archive.testzip() is None), 'SecurityGuardError: package-fresh-evidence.py:37')
    for line in archive.read('SHA256SUMS').decode().splitlines():
        digest,name=line.split('  ',1)
        require((hashlib.sha256(archive.read(name)).hexdigest()==digest), 'SecurityGuardError: package-fresh-evidence.py:40')
checksum=hashlib.sha256(destination.read_bytes()).hexdigest()
destination.with_suffix('.zip.sha256').write_text(checksum+'  '+destination.name+'\n')
print(json.dumps(dict(files=len(files),bytes=destination.stat().st_size,sha256=checksum,crc='PASS',allFileHashes='PASS',sensitiveFieldScan='PASS'),indent=2))
