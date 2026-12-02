#!/usr/bin/env python3
"""Validate all entries and the candidate source manifest without extracting the archive."""
from hashlib import sha256
import json
from pathlib import PurePosixPath
import sys
from zipfile import ZipFile


def verify(path):
    with ZipFile(path) as archive:
        names = archive.namelist()
        assert len(names) == len(set(names)), "duplicate archive entries"
        for name in names:
            path = PurePosixPath(name)
            assert not path.is_absolute() and ".." not in path.parts, name
            assert not any(part in {".env", "credentials.json", "mysql.env", ".git", "node_modules"}
                           for part in path.parts), name
            assert path.suffix not in {".mp3", ".wav", ".webm", ".m4a", ".pem", ".key", ".jar"}, name

        entries = [line.split("  ", 1) for line in archive.read("SHA256SUMS").decode().splitlines()]
        assert len(entries) == len(names) - 1
        verified = {name: digest for digest, name in entries}
        assert verified.keys() == set(names) - {"SHA256SUMS"}, "manifest coverage"
        for name, digest in verified.items():
            assert sha256(archive.read(name)).hexdigest() == digest, name

        meta = json.loads(archive.read("candidate-sha256.json"))
        source = meta["candidateSource"]
        assert source and all(verified[name] == digest for name, digest in source.items())
        candidate = sha256(json.dumps(source, sort_keys=True, separators=(",", ":")).encode()).hexdigest()
        assert candidate == meta["candidateSha256"]
        print(json.dumps(dict(status="PASS", files=len(verified), candidate=candidate, runId=meta["runId"])))


if __name__ == "__main__":
    verify(sys.argv[1])
