import hashlib,json,shutil,tempfile,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'qa/phase10d2-p1-retest/evidence'
SOURCE=ROOT/'.local/qa-p1-retest/d02-p1/source'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
candidate=json.loads((SOURCE/'qa/phase10d2-p1/evidence/candidate-inputs.json').read_text())
for name,h in candidate.items():assert sha(SOURCE/name)==h,name
files={str(p.relative_to(ROOT)):p for p in (ROOT/'qa/phase10d2-p1-retest').rglob('*') if p.is_file() and '__pycache__' not in p.parts}
for name in ('docs/qa/phase10d/10D_D02_QA_P1_RETEST.md','docs/qa/phase10d/10D_D02_QA_FINAL_ACCEPTANCE.md','docs/progress/PHASE_10D_2_QA_P1_RETEST.md','docs/qa/phase10d/10D_D02_QA_BUG_REPORT.md','docs/qa/phase10d/10D_D02_QA_EXECUTION.md','docs/qa/phase10d/10D_D02_QA_ACCEPTANCE.md'):files[name]=ROOT/name
for name in candidate:files['source/'+name]=SOURCE/name
for name in ('candidate-inputs.json','candidate-inputs.sha256'):files['source/qa/phase10d2-p1/evidence/'+name]=SOURCE/'qa/phase10d2-p1/evidence'/name
credentials=json.loads((ROOT/'.local/qa-p1-retest/env.json').read_text())
for name,path in files.items():
    assert '.env' not in Path(name).parts and 'credentials.json' not in name
    for k,v in credentials.items():
        if 'PASSWORD' in k and v:assert v.encode() not in path.read_bytes(),'secret in '+name
manifest={name:sha(p) for name,p in sorted(files.items())}
verify=b'''import hashlib,json\nfrom pathlib import Path\nr=Path(__file__).resolve().parent\nm=json.loads((r/'manifest.json').read_text())\nfor n,h in m.items():assert hashlib.sha256((r/n).read_bytes()).hexdigest()==h,n\nprint('PASS',len(m),'files')\n'''
target=ROOT/'output/review/northstar-phase10d2-p1-qa-retest-evidence.zip'
target.parent.mkdir(parents=True,exist_ok=True)
manifest['verify.py']=hashlib.sha256(verify).hexdigest()
with zipfile.ZipFile(target,'w',zipfile.ZIP_DEFLATED) as z:
    for name,p in sorted(files.items()):z.write(p,name)
    z.writestr('verify.py',verify);z.writestr('manifest.json',json.dumps(manifest,indent=2))
with tempfile.TemporaryDirectory(prefix='northstar-qa-p1-verify-') as d:
    with zipfile.ZipFile(target) as z:z.extractall(d)
    import subprocess
    p=subprocess.run(['python3',str(Path(d)/'verify.py')],capture_output=True,text=True)
    assert p.returncode==0,p.stderr
    print(p.stdout.strip())
(target.with_suffix('.zip.sha256')).write_text(sha(target)+'  '+target.name+'\n')
print(sha(target),target)
