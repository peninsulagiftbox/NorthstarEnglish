#!/usr/bin/env python3
"""Verify an extracted handoff and optionally apply it to a clean exact baseline."""
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import zipfile


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('package', type=Path)
    parser.add_argument('--apply', type=Path)
    args = parser.parse_args()
    root = args.package.resolve()
    if root.is_file():
        with zipfile.ZipFile(root) as archive:
            names = archive.namelist()
            assert len(names) == len(set(names)), 'duplicate ZIP paths'
            sums = json.loads(archive.read('SHA256SUMS.json'))
            assert set(names) == set(sums) | {'SHA256SUMS.json'}
            for name in names:
                path = PurePosixPath(name)
                assert not path.is_absolute() and '..' not in path.parts and '\\' not in name
                assert (archive.getinfo(name).external_attr >> 16) & 0o170000 != 0o120000
            for name, digest in sums.items():
                assert hashlib.sha256(archive.read(name)).hexdigest() == digest, name
        assert args.apply is None, 'extract verified ZIP before apply'
        print('ZIP_PATH_AND_SHA_PASS', len(sums))
        return
    sums = json.loads((root / 'SHA256SUMS.json').read_text())
    for name, digest in sums.items():
        path = PurePosixPath(name)
        assert not path.is_absolute() and '..' not in path.parts
        assert not (root / name).is_symlink()
        assert hashlib.sha256((root / name).read_bytes()).hexdigest() == digest, name
    manifest = json.loads((root / 'R3_PERF_CHANGE_MANIFEST.json').read_text())
    if args.apply:
        target = args.apply.resolve()
        def git(*command):
            return subprocess.check_output(['git', '-C', str(target), *command])
        assert git('rev-parse', 'HEAD').decode().strip() == manifest['patch_target']
        assert not git('status', '--porcelain'), 'target must be clean'
        for row in manifest['files']:
            path = target / row['path']
            if row['status'] == 'A':
                assert not path.exists(), row['path']
            else:
                assert hashlib.sha256(path.read_bytes()).hexdigest() == row['original_sha256'], row['path']
        for group in ('prerequisite', 'performance'):
            patch = root / f'patches/{group}-tracked.patch'
            if patch.stat().st_size:
                git('apply', '--check', str(patch))
        for group in ('prerequisite', 'performance'):
            patch = root / f'patches/{group}-tracked.patch'
            if patch.stat().st_size:
                git('apply', str(patch))
        for row in manifest['files']:
            path = target / row['path']
            if row['status'] == 'A':
                path.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(root / 'new-files' / row['path'], path)
            path.chmod(int(row['mode'][-3:], 8))
            assert hashlib.sha256(path.read_bytes()).hexdigest() == row['delivery_sha256'], row['path']
        print('SOURCE_BASELINE_APPLY_PASS', len(manifest['files']))
    print('SHA_PASS', len(sums))


if __name__ == '__main__':
    main()
