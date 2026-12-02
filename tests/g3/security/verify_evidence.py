#!/usr/bin/env python3
"""Standalone CRC, exact file set, path and SHA verification; valid under python -OO."""
import argparse
import hashlib
from pathlib import PurePosixPath
import zipfile

def verify(path):
    with zipfile.ZipFile(path) as archive:
        names=archive.namelist()
        if len(names)!=len(set(names)) or archive.testzip() is not None:raise RuntimeError('ArchiveIntegrityError')
        for name in names:
            p=PurePosixPath(name)
            if p.is_absolute() or '..' in p.parts:raise RuntimeError('ArchivePathError')
        manifest={}
        for line in archive.read('SHA256SUMS').decode().splitlines():
            digest,name=line.split('  ',1);manifest[name]=digest
        if set(names)!=set(manifest)|{'SHA256SUMS'}:raise RuntimeError('FileSetError')
        for name,digest in manifest.items():
            if hashlib.sha256(archive.read(name)).hexdigest()!=digest:raise RuntimeError('FileHashError: '+name)
    print('EVIDENCE_INTEGRITY_PASS',len(manifest))
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('zip');verify(p.parse_args().zip)
