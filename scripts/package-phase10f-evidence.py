#!/usr/bin/env python3
"""Build the review ZIP from approved source paths and synthetic QA evidence."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE = ROOT / 'docs/qa/phase10f/evidence'
OUT = ROOT / 'output/review/northstar-phase10f-sanitized-evidence.zip'
SOURCE_SUFFIXES = {'.java','.ts','.tsx','.js','.mjs','.cjs','.css','.json','.yaml','.yml','.xml','.properties','.sql','.py','.sh','.md','.cmd'}
ROOT_SOURCE = {'.node-version','AGENTS.md','README.md','package.json','package-lock.json','.gitignore','apps/api/mvnw'}
SCREENSHOTS = {'dashboard-1440.png','dictation-diff-1440.png','evidence-report-1440.png',
               'review-scheduled-1440.png','teaching-plan-1440.png','workbench-1440.png','writing-1440.png'}
SECRET_HEADER = re.compile(rb'(?im)^(\s*(?:authorization|cookie|set-cookie)\s*:\s*)[^\r\n]+')
SECRET_ASSIGNMENT = re.compile(rb'(?im)^(\s*[A-Z0-9_]*(?:PASSWORD|API_KEY|ACCESS_TOKEN|SECRET_KEY)\s*=\s*)[^\r\n]+')
TOKEN = re.compile(rb'(?<![\w-])(?:sk-(?:proj-)?[A-Za-z0-9_-]{24,}|gh[pousr]_[A-Za-z0-9]{24,}|github_pat_[A-Za-z0-9_]{24,})')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def allowed_source(name):
    path = Path(name)
    if name in ROOT_SOURCE:
        return True
    if path.suffix not in SOURCE_SUFFIXES or any(part in ('target','node_modules','.next','.local','__pycache__') for part in path.parts):
        return False
    if name.startswith(('apps/api/src/','apps/web/src/','apps/web/tests/','scripts/','infra/')):
        return True
    return (name.startswith(('content/demo-01/','content/teaching-v1/')) and path.suffix == '.json') or (
        name.startswith('apps/api/.mvn/wrapper/') or
        len(path.parts) == 3 and name.startswith(('apps/api/','apps/web/')))


def sanitized(data, known_secrets):
    for value in known_secrets:
        data = data.replace(value, b'<REDACTED>')
    data = SECRET_HEADER.sub(rb'\1<REDACTED>', data)
    data = SECRET_ASSIGNMENT.sub(rb'\1<REDACTED>', data)
    return TOKEN.sub(b'<REDACTED>', data)


def run(r1=False):
    destination = OUT.with_name('northstar-phase10f-r1-sanitized-evidence.zip') if r1 else OUT
    paths = subprocess.check_output(['git','ls-files','-z','--cached','--others','--exclude-standard'],cwd=ROOT).decode().split('\0')
    credentials = ROOT / '.local/phase10f/database'
    known_secrets = {
        value.encode() for file in credentials.glob('*/credentials.json')
        for value in json.loads(file.read_text()).values() if isinstance(value,str) and len(value) >= 20
    }
    source = {}
    for name in sorted(set(paths)):
        file = ROOT/name
        if name and allowed_source(name) and file.is_file() and not file.is_symlink():
            data = file.read_bytes()
            if TOKEN.search(data) or any(value in data for value in known_secrets):
                raise ValueError(f'Credential-shaped value in approved source path {name}')
            source[name] = data

    files = dict(source)
    documents = [*sorted((ROOT/'docs/phase10').glob('10F_*.md')), ROOT/'docs/progress/PHASE_10F.md',
                 ROOT/'docs/qa/phase10f/10F_FINAL_ACCEPTANCE.md', ROOT/'docs/progress/PHASE_10E_R1.md',
                 ROOT/'docs/progress/PHASE_10D_R7_FIX.md']
    evidence = [p for p in EVIDENCE.iterdir() if p.is_file() and p.suffix in {'.log','.json','.jsonl'}]
    evidence.extend((EVIDENCE/'candidates').glob('*.json'))
    for group in EVIDENCE.glob('r1-regression-*'):
        evidence.extend(p for p in group.iterdir() if p.is_file() and p.suffix in {'.log','.json'})
    if r1:
        documents.extend(sorted((ROOT/'docs/qa/phase10f').glob('10F_R1_*.md')))
        documents.extend([
            ROOT/'docs/qa/phase10f/NORTHSTAR_INTEGRATED_RELEASE_GATE.md',
            ROOT/'docs/progress/PHASE_10F_R1.md',
            ROOT/'docs/qa/phase10e/10E_R1_HUMAN_REVIEW_CHECKLIST.md',
            ROOT/'docs/qa/phase10e/10E_R1_PUBLICATION_FAULT_MATRIX.md',
        ])
        evidence = [path for path in EVIDENCE.rglob('*')
                    if path.is_file() and path.suffix in {'.log','.json','.jsonl','.tsv','.txt'}]
    for file in [*documents,*evidence]:
        if file.is_symlink():
            raise ValueError(f'Unexpected symlink at {file.relative_to(ROOT)}')
        files[file.relative_to(ROOT).as_posix()] = sanitized(file.read_bytes(), known_secrets)
    screenshots = set(SCREENSHOTS)
    if r1:
        screenshots.update(path.name for path in (ROOT/'output/playwright/phase10f').glob('r1-*.png'))
    for name in sorted(screenshots):
        file = ROOT/'output/playwright/phase10f'/name
        if file.is_file() and not file.is_symlink():
            files[file.relative_to(ROOT).as_posix()] = file.read_bytes()
    meta = {
        'baselineCommit': subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        'candidateSource': {name:sha(data) for name,data in sorted(source.items())},
        'buildArtifacts': {},
    }
    for name in ('apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar','apps/web/.next/BUILD_ID'):
        path = ROOT/name
        if path.is_file():
            meta['buildArtifacts'][name] = sha(path.read_bytes())
    if r1:
        meta['runId'] = 'northstar-phase10f-r1-1113'
        meta['candidateSha256'] = sha(json.dumps(meta['candidateSource'],sort_keys=True,separators=(',', ':')).encode())
        meta['webBuildId'] = (ROOT/'apps/web/.next/BUILD_ID').read_text().strip()
        files['VERIFY.md'] = (
            '# Phase 10F-R1 审核包\n\n'
            '运行 `python3 scripts/verify-phase10f-r1-evidence.py /path/to/evidence.zip` 校验全包和源码哈希。\n'
            '源码仅包含构建、迁移和 QA 文本。数据库备份、个人设置、密钥、Cookie 及音频文件不入包。\n'
            '基线与最终候选分别见 r1-audit 和 candidate-sha256.json。命令和原始日志仅来自隔离测试。\n'
        ).encode()
    files['candidate-sha256.json'] = json.dumps(meta,indent=2,sort_keys=True).encode()
    files['SHA256SUMS'] = ''.join(f'{sha(data)}  {name}\n' for name,data in sorted(files.items())).encode()

    destination.parent.mkdir(parents=True,exist_ok=True)
    temporary = destination.with_suffix('.tmp')
    with ZipFile(temporary,'w',compression=ZIP_DEFLATED) as archive:
        for name,data in sorted(files.items()):
            archive.writestr(name,data)
    with ZipFile(temporary) as archive:
        assert archive.testzip() is None
        assert set(archive.namelist()) == set(files)
        for name,data in files.items():
            assert archive.read(name) == data
    temporary.replace(destination)
    checksum = sha(destination.read_bytes())
    destination.with_suffix('.zip.sha256').write_text(f'{checksum}  {destination.name}\n')
    print(f'{len(source)} source files, {len(files)} archive entries, SHA-256 {checksum}')


if __name__ == '__main__':
    run(r1=sys.argv[1:] == ["--r1"])
