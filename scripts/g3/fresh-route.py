#!/usr/bin/env python3
"""Stage a fresh-only route: additive V000 + unchanged frozen G2 teaching history."""
import hashlib
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[2]

def stage(candidate, destination):
    destination.mkdir()
    sources = [ROOT / 'database/fresh-install/V000__project_identity.sql',
               *sorted((candidate / 'database/r3-g2/teaching').glob('V*.sql'))]
    manifest = {}
    for source in sources:
        shutil.copy2(source, destination / source.name)
        manifest[source.name] = hashlib.sha256(source.read_bytes()).hexdigest()
    versions = [name.split('__')[0] for name in manifest]
    assert len(versions) == len(set(versions)), 'Duplicate migration version'
    (destination.parent / 'fresh-route-manifest.json').write_text(json.dumps(manifest, indent=2))
    return manifest
