#!/usr/bin/env python3
"""Allowlisted G3 summaries only; never recurse into raw logs, backups or media."""
from security import require
import hashlib
import json
from pathlib import Path
import re
import zipfile

ROOT = Path(__file__).resolve().parents[2]


def main():
    paths = sorted((ROOT / 'docs/release/g3').glob('*.md'))
    paths += sorted((ROOT / 'docs/release/g3').glob('*.json'))
    paths += sorted((ROOT / 'scripts/g3').glob('*.py'))
    paths += [ROOT / 'docs/user/NORTHSTAR_PERSONAL_BETA_GUIDE.md', ROOT / 'docs/progress/PHASE_G3.md']
    paths += [ROOT / 'output/playwright/g3/chrome-courses.png']
    rehearsal = json.loads((ROOT / 'docs/release/g3/rehearsal-result.json').read_text())
    evidence = ROOT / rehearsal['privateEvidence']
    paths += [evidence / name for name in ('before-backup-history.tsv', 'restored-history.tsv',
              'restore-exact-comparison.json', 'restart-exact-comparison.json', 'restored-integrity.json')]
    paths += [ROOT / '.local/g3/content-validation.log', ROOT / '.local/g3/history-selector.json']
    files = {}
    for path in paths:
        name = str(path.relative_to(ROOT))
        if path.is_relative_to(ROOT / '.local'):
            name = 'evidence/' + path.name
        raw = path.read_bytes()
        if path.suffix != '.png':
            raw = raw.replace(str(Path.home()).encode(), b'<HOME>').replace(b'wangshiqi', b'<USER>')
        require((not re.search(rb'^-----BEGIN .*PRIVATE KEY-----|^(?:export )?MYSQL_ROOT_PASSWORD=\S+', raw, re.M)), 'SecurityGuardError: package-evidence.py:31')
        files[name] = raw
    files['SHA256SUMS'] = ''.join(hashlib.sha256(raw).hexdigest() + '  ' + name + '\n'
                                 for name, raw in sorted(files.items())).encode()
    destination = ROOT / 'output/review/northstar-g3-personal-beta-sanitized-evidence.zip'
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(destination, 'w', zipfile.ZIP_DEFLATED) as archive:
        for name, raw in files.items():
            archive.writestr(name, raw)
    with zipfile.ZipFile(destination) as archive:
        require((archive.testzip() is None), 'SecurityGuardError: package-evidence.py:41')
        for line in archive.read('SHA256SUMS').decode().splitlines():
            digest, name = line.split('  ', 1)
            require((hashlib.sha256(archive.read(name)).hexdigest() == digest), 'SecurityGuardError: package-evidence.py:44')
    digest = hashlib.sha256(destination.read_bytes()).hexdigest()
    destination.with_suffix('.zip.sha256').write_text(digest + '  ' + destination.name + '\n')
    print(f'{len(files)} allowlisted files; verified ZIP CRC and SHA256SUMS; SHA256 {digest}')


if __name__ == '__main__':
    main()
