#!/usr/bin/env python3
"""R1 evidence runner; operates only newly labelled campaign containers."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import phase10e_environment as isolated

r = isolated.r
ORIGINAL = Path('/Users/wangshiqi/Project/NorthstarEnglish')
r.STATE = r.ROOT / '.local/phase10e-r1'
r.COPY = r.ROOT
r.OUT = r.ROOT / 'docs/qa/phase10e/r1-evidence'
isolated.STATE = r.STATE / 'database'
isolated.LABEL = 'northstar-phase10e-r1-20261106'


def environment():
    env = dict(os.environ)
    env['JAVA_HOME'] = str(next((ORIGINAL / '.local/jdk21').glob('*/Contents/Home')))
    env['PATH'] = env['JAVA_HOME'] + '/bin:/opt/homebrew/opt/node@22/bin:' + env['PATH']
    env.update(PYTHONDONTWRITEBYTECODE='1', NEXT_TELEMETRY_DISABLED='1')
    return env


r.environment = environment
base_environment = isolated.environment


def target(role, schema='northstar_phase01_test'):
    env = base_environment(role, schema)
    env.update(NORTHSTAR_IMPORT_SAMPLE_ROOT=str(r.STATE / 'samples'),
        NORTHSTAR_TEST_AUDIO=str(ORIGINAL / '.local/phase10b2/audio/original-test-tone.mp3'),
        NORTHSTAR_AUDIO_FIXTURES=str(ORIGINAL / '.local/phase10c1/audio/manifest.json'),
        NORTHSTAR_R1_EVIDENCE=str(r.OUT), API_PORT='18286', WEB_PORT='13286')
    return env


isolated.environment = target


def freeze(name):
    entries = {}
    paths = subprocess.check_output(['git','ls-files','-z','--cached','--others','--exclude-standard'], cwd=r.ROOT).decode().split('\0')
    for name_in_repo in sorted(set(paths)):
        p = r.ROOT / name_in_repo
        if p.is_file() and name_in_repo.startswith(('apps/','scripts/','infra/','content/','docs/phase10/','docs/progress/')):
            entries[name_in_repo] = hashlib.sha256(p.read_bytes()).hexdigest()
    for name_in_repo in ['apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar','apps/web/.next/BUILD_ID']:
        p=r.ROOT/name_in_repo
        if p.is_file(): entries[name_in_repo]=hashlib.sha256(p.read_bytes()).hexdigest()
    (r.OUT / (name + '-sha256.json')).write_text(json.dumps(entries,sort_keys=True,indent=2))
    return hashlib.sha256(json.dumps(entries,sort_keys=True).encode()).hexdigest()


if __name__ == '__main__':
    action=sys.argv[1]
    if action=='prepare':
        for name in ['a','b']:
            dest=r.STATE/'samples'/name
            if not dest.exists(): shutil.copytree(ORIGINAL/'.local/phase10e/samples'/name,dest)
        print(json.dumps(isolated.prepare(sys.argv[2])))
    elif action=='grant': isolated.grant(sys.argv[2])
    elif action=='freeze': print(freeze(sys.argv[2]))
    elif action=='run':
        env=environment() if sys.argv[2]=='offline' else target(sys.argv[2])
        r.record(sys.argv[3],sys.argv[4:],env=env,cwd=r.ROOT,timeout=1800)
    elif action=='migrate':
        env=target(sys.argv[2]); runtime=r.ROOT/'apps/api/target'
        cp=str(runtime/'classes')+os.pathsep+(runtime/'import-classpath.txt').read_text().strip()
        r.record('migrate-'+sys.argv[2],[env['JAVA_HOME']+'/bin/java','-cp',cp,str(r.ROOT/'scripts/phase10e/Migrate.java')],env=env,cwd=r.ROOT)
    elif action=='seed':
        env=target(sys.argv[2]); shutil.copytree(r.ROOT/'content',Path(env['NORTHSTAR_CONTENT_ROOT']),dirs_exist_ok=True)
        r.record('seed-'+sys.argv[2],[env['JAVA_HOME']+'/bin/java','-jar',str(r.ROOT/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'--spring.main.web-application-type=none','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT']],env=env,cwd=r.ROOT)
    else: raise SystemExit('prepare/grant/migrate/seed ROLE | run ROLE NAME COMMAND... | freeze NAME')
