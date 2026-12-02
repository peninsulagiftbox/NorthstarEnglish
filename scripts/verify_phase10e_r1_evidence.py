#!/usr/bin/env python3
"""Verify an extracted R1 evidence directory or ZIP without extracting archive paths."""
import hashlib
import json
from pathlib import Path, PurePosixPath
import sys
import zipfile


def verify(target):
    archive=zipfile.ZipFile(target) if target.is_file() else None
    names=archive.namelist() if archive else [str(p.relative_to(target)) for p in target.rglob('*') if p.is_file()]
    assert len(names)==len(set(names)), 'duplicate archive entry'
    for name in names:
        path=PurePosixPath(name)
        assert not path.is_absolute() and '..' not in path.parts, 'unsafe archive path'
        assert not any(part in {'.env','credentials.json','mysql.env','node_modules','.git'} for part in path.parts), 'forbidden file'
        assert path.suffix not in {'.mp3','.wav','.webm','.pem','.key'}, 'private or unlicensed media/key'
    read=archive.read if archive else lambda name:(target/name).read_bytes()
    manifest=json.loads(read('SHA256SUMS.json'))
    assert set(manifest)==set(names)-{'SHA256SUMS.json'}, 'manifest coverage'
    for name,expected in manifest.items():
        assert hashlib.sha256(read(name)).hexdigest()==expected, 'hash mismatch: '+name
    candidate=json.loads(read('evidence/final-candidate-sha256.json'))
    count=0
    for name,expected in candidate.items():
        source='source/'+name
        if source in manifest:
            assert hashlib.sha256(read(source)).hexdigest()==expected,'candidate mismatch: '+name
            count+=1
    assert count>100,'incomplete candidate source'
    identity=json.loads(read('artifacts/build-identity.json'))
    assert identity['head']=='76f57d6e07c28830361d1b8c48597fd550a2b8d4'
    assert identity['webBuildId']==read('artifacts/BUILD_ID').decode().strip()
    print(json.dumps({'verifiedFiles':len(manifest),'verifiedCandidateSources':count,'head':identity['head'],'jarSha256':identity['jarSha256'],'webBuildId':identity['webBuildId'],'status':'PASS'}))
    if archive:archive.close()

if __name__=='__main__':verify(Path(sys.argv[1] if len(sys.argv)>1 else '.'))
