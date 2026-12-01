#!/usr/bin/env python3
"""G3 preparation only: fresh labelled databases; never accepts a personal target."""
from security import require
from security import safe_file
import argparse
import base64
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import secrets
import shutil
import subprocess
import sys
import time
from types import SimpleNamespace
import uuid
import zipfile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'scripts/r3-db-g2'))
import verify as db
from permissions import grant
from candidate import SEAL, verify as verify_candidate


def candidate_identity(source):
    if (source / SEAL).is_file():
        return verify_candidate(source)
    manifest = source / 'docs/qa/phase10f/R3_REL_G2_FROZEN_CANDIDATE_MANIFEST.json'
    require((db.sha(manifest) == 'ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9'), 'SecurityGuardError: rehearse.py:27')
    identity = json.loads(manifest.read_text())
    inputs = source / 'docs/qa/phase10f/r3-rel-g2-evidence/complete-source-manifest.json'
    require((db.sha(inputs) == identity['completeSourceManifestSha256']), 'SecurityGuardError: rehearse.py:30')
    files = json.loads(inputs.read_text())
    for name, digest in files.items():
        require((db.sha(safe_file(source, name)) == digest), name)
    jar = source / 'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'
    require((db.sha(jar) == identity['jarSha256']), 'SecurityGuardError: rehearse.py:35')
    require(((source / 'apps/web/.next/BUILD_ID').read_text().strip() == identity['webBuildId']), 'SecurityGuardError: rehearse.py:36')
    require((db.sha(source / 'apps/web/.next/routes-manifest.json') == identity['webRoutesManifestSha256']), 'SecurityGuardError: rehearse.py:37')
    return dict(manifestSha256=db.sha(manifest), sourceFiles=len(files),
                jarSha256=db.sha(jar), webBuildId=identity['webBuildId'])


def runtime(source):
    run = db.Run.__new__(db.Run)
    run.id = str(time.time_ns())
    run.label = 'northstar-g3-' + run.id
    run.state = ROOT / '.local/g3' / run.id
    run.state.mkdir(mode=0o700)
    run.out = run.state / 'evidence'
    run.out.mkdir(mode=0o700)
    run.java = next((ROOT / '.local/jdk21').glob('*/Contents/Home/bin/java'))
    run.env = dict(os.environ, JAVA_HOME=str(run.java.parent.parent),
                   PATH=str(run.java.parent) + ':/opt/homebrew/opt/node@22/bin:' + os.environ['PATH'],
                   PYTHONDONTWRITEBYTECODE='1', NEXT_TELEMETRY_DISABLED='1')
    run.candidate = source
    run.migrations = source / 'database/r3-g2'
    run.args = SimpleNamespace(predecessor=str(source / 'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'))
    run.runtime = run.state / 'jar'
    with zipfile.ZipFile(run.args.predecessor) as archive:
        for name in archive.namelist():
            if name.startswith('BOOT-INF/lib/'):
                archive.extract(name, run.runtime)
    run.cp = os.pathsep.join(str(p) for p in (run.runtime / 'BOOT-INF/lib').glob('*.jar'))
    run.empty = run.state / 'empty'
    run.empty.mkdir()
    run.identities = {}
    run.counter = 0
    # Keep credentials, SQL dumps and raw logs outside the distributable evidence.
    os.umask(0o077)
    return run


def media_hashes(directory):
    return {str(p.relative_to(directory)): db.sha(p) for p in directory.rglob('*') if p.is_file()}


def main():
    require(False, 'LegacyRouteError: retired G3 legacy route; use G3-S1 personal-beta.py with synthetic fixture or human approvals')
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--candidate', type=Path, required=True)
    args = parser.parse_args()
    identity = candidate_identity(args.candidate)
    run = runtime(args.candidate)
    result = dict(status='BLOCKED', candidate=identity, personalTarget='NOT_VERIFIED',
                  deployment='NOT_EXECUTED', campaign=run.label)
    print('Private evidence:', run.out, flush=True)
    try:
        role = run.prepare('source')
        # Retain G2's buffer-pool budget; do not silently validate a smaller one.
        run.sql(role, 'SET GLOBAL innodb_buffer_pool_size=536870912')
        run.migrate(role)
        run.seed(role, '019.03')
        grant(run, role)
        password = secrets.token_urlsafe(24)
        cookie = None
        with run.service(role, '019.03', modern=True) as (base, env):
            account, cookie = run.request(base, '/auth/register', dict(
                email='g3-synthetic@example.invalid', password=password, displayName='G3 synthetic rehearsal'))
            cookie = cookie.split(';')[0]
            common = dict(lessonId='demo-01', versionId='demo-01-v2', sentenceId='demo-01-v2-s06',
                          clientOccurredAt='2026-11-16T00:00:00Z')
            attempt = dict(common, eventId=str(uuid.uuid4()), text='Please put them beside the blue bench.',
                           audioPlayed=True, answerExposed=False)
            first, _ = run.request(base, '/exercises/demo-01-v2-s06-dictation/attempts', attempt, cookie=cookie)
            again, _ = run.request(base, '/exercises/demo-01-v2-s06-dictation/attempts', attempt, cookie=cookie)
            require((first == again), 'SecurityGuardError: rehearse.py:104')
            run.request(base, '/writing/draft', dict(lessonId='demo-01', versionId='demo-01-v2',
                        text='Please put a plant beside the bench.', rowVersion=0), 'PUT', cookie)
            run.request(base, '/writing/revisions', dict(eventId=str(uuid.uuid4()), lessonId='demo-01',
                        versionId='demo-01-v2', text='Please put a plant beside the bench.',
                        draftVersion=1, parentRevisionId=None), cookie=cookie)
            recording = args.candidate / '.local/phase10f-r3/synthetic.webm'
            upload, _ = run.request(base, '/recordings', dict(common, eventId=str(uuid.uuid4()),
                        createdAt='2026-11-16T00:00:00Z', mimeType='audio/webm', durationMs=1000,
                        audioBase64=base64.b64encode(recording.read_bytes()).decode()), cookie=cookie)
            result['syntheticHttp'] = dict(idempotency=True, writingRevision=True, recording=True)
            # Passwords and cookies are never journalled by Run.request.
        before = run.snapshot(role, 'before-backup')
        history = run.history(role, 'before-backup')
        backup = run.backup(role, 'synthetic-backup')
        media = {kind: media_hashes(run.state / role / kind) for kind in ('media', 'recordings')}
        run.docker('stop', run.identities[role]['container'])
        restored = run.prepare('restored')
        run.sql(restored, 'SET GLOBAL innodb_buffer_pool_size=536870912')
        run.restore(restored, backup)
        run.compare(before, run.snapshot(restored, 'restored'), 'restore-exact', False)
        require((run.history(restored, 'restored') == history), 'SecurityGuardError: rehearse.py:125')
        run.integrity(restored, 'restored')
        for kind in media:
            require((media_hashes(run.state / restored / kind) == media[kind]), 'SecurityGuardError: rehearse.py:128')
        run.migrate(restored, 'validate')
        grant(run, restored)
        with run.service(restored, '019.03', modern=True) as (base, env):
            run.request(base, '/auth/session', cookie=cookie)
        stable = run.snapshot(restored, 'before-restart')
        run.docker('stop', run.identities[restored]['container'])
        run.start(restored)
        run.compare(stable, run.snapshot(restored, 'restarted'), 'restart-exact', False)
        with run.service(restored, '019.03', modern=True) as (base, env):
            run.request(base, '/auth/session', cookie=cookie)
        result.update(status='PASS', backupRestore='PASS_SYNTHETIC_ONLY',
                      mediaFiles={k: len(v) for k, v in media.items()},
                      comparison=json.loads((run.out / 'restore-exact-comparison.json').read_text()),
                      foreignKeys=json.loads((run.out / 'restored-integrity.json').read_text()),
                      restart='PASS_SYNTHETIC_ONLY', actualIdentities=json.loads((run.out / 'identities.json').read_text()))
        # All files here are synthetic; publish hashes, never dump contents or credentials.
        result['backupSha256'] = {p.name: db.sha(p) for p in run.out.glob('synthetic-backup*')}
    finally:
        for target in run.identities.values():
            run.docker('stop', target['container'])
        result['privateEvidence'] = str(run.out.relative_to(ROOT))
        db.save(run.out / 'RESULT.json', result)
        db.save(ROOT / 'docs/release/g3/rehearsal-result.json', result)
        print(json.dumps(result, ensure_ascii=False, indent=2), flush=True)


if __name__ == '__main__':
    main()
