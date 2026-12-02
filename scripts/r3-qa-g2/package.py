#!/usr/bin/env python3
"""Create once, bind hashes, omit credentials, and verify the immutable QA delivery."""
from pathlib import Path
import json,hashlib,shutil,os,zipfile,subprocess
HERE=Path(__file__).resolve().parent
import sys
sys.path.insert(0,str(HERE));import run as q
base=Path('/Users/wangshiqi/Project/NorthstarEnglish');delivery=base/'output/handoff/r3-qa-to-r3-rel';stage=delivery/'20261115-g2-01';stage.mkdir(parents=True,exist_ok=False)
manifest=json.loads((q.OUT/'source-manifest.json').read_text())
for rel,expected in manifest.items():
 p=q.ROOT/rel;assert hashlib.sha256(p.read_bytes()).hexdigest()==expected['sha256'];t=stage/'candidate-source'/rel;t.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,t)
shutil.copytree(q.OUT,stage/'evidence');shutil.copytree(HERE,stage/'harness',ignore=shutil.ignore_patterns('__pycache__'))
reports=stage/'reports';reports.mkdir()
for rel in ['docs/qa/phase10f/R3_QA_G2_HANDOFF.md','docs/progress/PHASE_10F_R3_QA_G2.md']:shutil.copy2(base/rel,reports/Path(rel).name)
fixtures=stage/'fixtures';fixtures.mkdir()
shutil.copytree(q.ROOT/'.local/phase10f/samples',fixtures/'phase10f/samples')
shutil.copy2(q.ROOT/'.local/phase10f-r3/synthetic.webm',fixtures/'synthetic.webm')
for p in (q.ROOT/'.local/phase10f-r3').iterdir():
 if p.is_dir() and ('bundles' in p.name):shutil.copytree(p,fixtures/p.name)
external=fixtures/'external-readonly'
for rel in ['.local/phase10b2/audio/original-test-tone.mp3','.local/phase10c1/audio/manifest.json']:
 p=base/rel;t=external/rel;t.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,t)
for asset in json.loads((base/'.local/phase10c1/audio/manifest.json').read_text())['assets']:
 p=base/asset['path'];t=external/asset['path'];t.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,t)
# Exact private DB credential values must not occur in the deliverable. Never print them.
secrets=[]
for p in q.f.isolated.STATE.glob('*/credentials.json'):secrets.extend(json.loads(p.read_text()).values())
files=sorted(p for p in stage.rglob('*') if p.is_file())
for p in files:
 raw=p.read_bytes()
 assert not any(value.encode() in raw for value in secrets if value),'Private DB credential in '+str(p.relative_to(stage))
sums={str(p.relative_to(stage)):hashlib.sha256(p.read_bytes()).hexdigest() for p in files};(stage/'SHA256SUMS.json').write_text(json.dumps(sums,sort_keys=True,indent=2))
archive=delivery/'northstar-r3-qa-to-rel-20261115-g2-01.zip'
with zipfile.ZipFile(archive,'x',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for p in sorted(stage.rglob('*')):
  if p.is_file():z.write(p,str(p.relative_to(stage)))
verify=subprocess.run([sys.executable,str(HERE/'verify-handoff.py'),str(archive)],capture_output=True,text=True);assert verify.returncode==0,verify.stdout+verify.stderr
receipt={'status':'QA_HANDOFF_READY','finalUnifiedCandidate':'NOT_FROZEN / NOT_SIGNED','archivePath':str(archive),'archiveSha256':hashlib.sha256(archive.read_bytes()).hexdigest(),'archiveBytes':archive.stat().st_size,'sourceManifestSha256':q.MANIFEST,'acceptancePassed':13,'acceptanceFailed':0,'unresolvedP0':0,'unresolvedP1':0,'innerEntryCount':len(sums),'verificationCommand':[sys.executable,str(HERE/'verify-handoff.py'),str(archive)],'verificationExitCode':verify.returncode,'verificationOutput':verify.stdout,'receiverAcknowledged':False}
(delivery/'20261115-g2-01.receipt.json').write_text(json.dumps(receipt,indent=2))
for p in stage.rglob('*'):
 if p.is_file():p.chmod(p.stat().st_mode & ~0o222)
archive.chmod(0o444);print(json.dumps(receipt,indent=2))
