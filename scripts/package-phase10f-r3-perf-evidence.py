#!/usr/bin/env python3
"""Package source and retained QA evidence, replacing known isolated secrets in copies only."""
import hashlib,json,re,subprocess,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1];QA=ROOT/'docs/qa/phase10f';E=QA/'r3-evidence'
OUT=ROOT/'output/review/northstar-r3-perf-sanitized-evidence.zip'
def sha(data):return hashlib.sha256(data).hexdigest()
secrets=set()
for p in (ROOT/'.local/phase10f-r3/database').glob('*/credentials.json'):
 secrets.update(v for v in json.loads(p.read_text()).values() if isinstance(v,str) and v)
files=[]
for directory in ('apps/api/src','apps/web/src','scripts'):
 files.extend(p for p in (ROOT/directory).rglob('*') if p.is_file() and not p.is_symlink() and p.suffix in {'.java','.py','.js','.mjs','.ts','.tsx','.sql','.yml','.json','.css'})
files.extend(p for p in E.rglob('*') if p.is_file() and not p.is_symlink() and 'candidates' not in p.parts and p.suffix in {'.log','.json','.jsonl','.tsv','.txt','.sql','.md','.sha256','.png'})
files.extend(QA.glob('R3_*.md'));files.extend(QA.glob('R3_*.sql'));files.append(ROOT/'docs/progress/PHASE_10F_R3_PERF.md')
files.extend(p for p in (ROOT/'apps/api/pom.xml',ROOT/'package.json',ROOT/'apps/web/package.json',
    ROOT/'apps/api/mvnw',ROOT/'apps/api/.mvn/wrapper/maven-wrapper.properties') if p.is_file())
entries={};sanitized=[]
for p in sorted(set(files)):
 name=p.relative_to(ROOT).as_posix();raw=p.read_bytes();data=raw
 for secret in secrets:data=data.replace(secret.encode(),b'[REDACTED_ISOLATED_SECRET]')
 data=re.sub(rb'(?i)(set-cookie:|authorization: bearer|cookie:) [^\r\n]+',rb'\1 [REDACTED]',data)
 if data!=raw:sanitized.append(name)
 entries[name]=data
source={name:sha(data) for name,data in entries.items() if name.startswith(('apps/','scripts/'))}
entries['SOURCE_SHA256.json']=json.dumps(source,indent=2).encode()
entries['PACKAGE_IDENTITY.json']=json.dumps({'head':subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),'jarSha256':sha((ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()),'redactedCopies':sanitized,'originalLogsPreserved':True,'deploymentApproved':False},indent=2).encode()
entries['verify_sha256.py']=b"import hashlib,json,pathlib\nr=pathlib.Path(__file__).resolve().parent\nm=json.loads((r/'SHA256SUMS.json').read_text())\nfor p,h in m.items(): assert hashlib.sha256((r/p).read_bytes()).hexdigest()==h,p\nprint('PASS',len(m),'files')\n"
entries['SHA256SUMS.json']=json.dumps({name:sha(data) for name,data in entries.items()},indent=2).encode()
OUT.parent.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(OUT,'w',zipfile.ZIP_DEFLATED) as z:
 for name,data in entries.items():z.writestr(name,data)
with zipfile.ZipFile(OUT) as z:
 for name,h in json.loads(z.read('SHA256SUMS.json')).items():assert sha(z.read(name))==h,name
OUT.with_suffix('.zip.sha256').write_text(sha(OUT.read_bytes())+'  '+OUT.name+'\n')
print(json.dumps({'archive':str(OUT),'entries':len(entries),'verified':True,'redactedCopies':len(sanitized)}))
