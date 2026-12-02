#!/usr/bin/env python3
"""Verify every entry and the exact inventory of the R2 evidence zip."""
import hashlib
from pathlib import PurePosixPath
import sys
import zipfile


def verify(path):
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        if len(names) != len(set(names)):
            raise ValueError("duplicate ZIP entry")
        for name in names:
            entry = PurePosixPath(name)
            if entry.is_absolute() or ".." in entry.parts or "\\" in name:
                raise ValueError(f"unsafe entry: {name}")
        checks = {}
        for line in archive.read("SHA256SUMS").decode().splitlines():
            digest, name = line.split("  ", 1)
            if name in checks:
                raise ValueError(f"duplicate checksum: {name}")
            checks[name] = digest
        if set(checks) != set(names) - {"SHA256SUMS"}:
            raise ValueError("checksum inventory differs from ZIP inventory")
        for name, digest in checks.items():
            if hashlib.sha256(archive.read(name)).hexdigest() != digest:
                raise ValueError(f"checksum mismatch: {name}")
        print(f"Verified {len(checks)} entries")


if __name__ == "__main__":
    verify(sys.argv[1])
