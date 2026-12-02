#!/usr/bin/env python3
"""Verify the delivered archive without extracting or executing it."""
import hashlib,json,sys,zipfile
from pathlib import PurePosixPath
with zipfile.ZipFile(sys.argv[1]) as z:
 names=z.namelist();assert len(names)==len(set(names))
 for name in names:
  p=PurePosixPath(name);assert not p.is_absolute() and '..' not in p.parts
 sums=json.loads(z.read('SHA256SUMS.json'))
 assert set(names)==set(sums)|{'SHA256SUMS.json'}
 for name,digest in sums.items():assert hashlib.sha256(z.read(name)).hexdigest()==digest,name
 print('PASS',len(sums),'archive entries')
