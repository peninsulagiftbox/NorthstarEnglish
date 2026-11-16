#!/usr/bin/env python3
"""Whitelist the synthetic QA evidence; never include credentials, DB backups or audio."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import zipfile
import phase10e_r1 as r1

r=r1.r
OUT=r.ROOT/'output/review'
STAGE=OUT/'northstar-phase10e-r1-sanitized-evidence'

def copy(source,name):
    target=STAGE/name;target.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(source,target)

def build():
    assert not STAGE.exists(),'frozen staging already exists; use a new reviewed run directory'
    STAGE.mkdir(parents=True)
    source_names=set()
    for directory in ['apps/api/src','apps/api/.mvn','apps/web/src','apps/web/tests']:
        for p in sorted((r.ROOT/directory).rglob('*')):
            if p.is_file(): source_names.add(str(p.relative_to(r.ROOT)))
    for pattern in ['scripts/*.py','scripts/*.js','scripts/*.swift','scripts/tests/*.py','scripts/phase10e/*.java']:
        source_names.update(str(p.relative_to(r.ROOT)) for p in r.ROOT.glob(pattern) if p.is_file())
    source_names.update(['AGENTS.md','package.json','package-lock.json','apps/api/pom.xml','apps/api/mvnw','apps/web/package.json','apps/web/next.config.ts','apps/web/tsconfig.json','apps/web/eslint.config.mjs'])
    for name in sorted(source_names):
        if (r.ROOT/name).is_file():copy(r.ROOT/name,Path('source')/name)
    for name in ['docs/progress/PHASE_10E.md','docs/progress/PHASE_10E_R1.md','docs/phase10/10E_IMPORT_USER_GUIDE.md']:
        copy(r.ROOT/name,name)
    for p in (r.ROOT/'docs/qa/phase10e').glob('10E_R1_*.md'):copy(p,Path('docs/qa/phase10e')/p.name)
    for p in (r.ROOT/'docs/qa/phase10e/human-review').glob('*'):
        if p.is_file():copy(p,Path('docs/qa/phase10e/human-review')/p.name)
    for p in r.OUT.rglob('*'):
        if p.is_file():copy(p,Path('evidence')/p.relative_to(r.OUT))
    for directory in ['output/playwright/phase10e','output/playwright/phase10e-r1-demo']:
        for p in (r.ROOT/directory).glob('*.png'):copy(p,Path('screenshots')/Path(directory).name/p.name)
    copy(r.ROOT/'scripts/verify_phase10e_r1_evidence.py','verify-evidence.py')
    copy(r.ROOT/'apps/web/.next/BUILD_ID','artifacts/BUILD_ID')
    identity=dict(head=subprocess.check_output(['git','rev-parse','HEAD'],cwd=r.ROOT,text=True).strip(),jarSha256=hashlib.sha256((r.ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()).hexdigest(),webBuildId=(r.ROOT/'apps/web/.next/BUILD_ID').read_text().strip(),scope='R1 detached candidate; uncommitted source included; no personal deployment',migration='013.04; historical files unchanged')
    (STAGE/'artifacts/build-identity.json').write_text(json.dumps(identity,indent=2))
    (STAGE/'README.md').write_text('# Phase 10E-R1 review evidence\n\nRun `python3 verify-evidence.py .` here, or `python3 verify-evidence.py /path/to/archive.zip`. SHA256SUMS covers every file except itself. Candidate source identities are cross-checked independently.\n\nRaw commands, exit codes, failures and SQL time lines are under evidence/. Local machine paths remain for provenance; no private DB, password, cookie, token, .env, recordings or audio is included. All DB rows are isolated synthetic fixtures. Original source files and sample text are self-authored engineering material.\n\nAudio remains local because redistribution rights are not confirmed. The human-review HTML works in the repository beside the local sample; its audio link is intentionally unavailable in this portable ZIP. Human content review is NOT VERIFIED.\n\nNo Git commit or deployment has been performed. See docs/qa/phase10e/10E_R1_FIX_REPORT.md and fault matrix.\n')
    secrets=[]
    for p in (r.STATE/'database').glob('*/credentials.json'):secrets.extend(json.loads(p.read_text()).values())
    for p in STAGE.rglob('*'):
        if p.is_file():
            raw=p.read_bytes()
            assert all(value.encode() not in raw for value in secrets),'generated secret found: '+str(p)
    hashes={str(p.relative_to(STAGE)):hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(STAGE.rglob('*')) if p.is_file()}
    (STAGE/'SHA256SUMS.json').write_text(json.dumps(hashes,sort_keys=True,indent=2))
    archive=OUT/'northstar-phase10e-r1-sanitized-evidence.zip'
    with zipfile.ZipFile(archive,'x',compression=zipfile.ZIP_DEFLATED) as z:
        for p in sorted(STAGE.rglob('*')):
            if p.is_file():z.write(p,str(p.relative_to(STAGE)))
    print(json.dumps({'zip':str(archive),'sha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'files':len(hashes)+1,'bytes':archive.stat().st_size}))

if __name__=='__main__':build()
