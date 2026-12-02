#!/usr/bin/env python3
"""Prepared personal installer/operations. Formal installation needs separate user approval.
All actions are explicit; stop never deletes volumes. No existing target can be installed over.
"""
from security import require
from security import (approval, content_signoff, installer_manifest, manifest_sha, route_manifest, ownership, runtime_check, disk_check, resource_names_free, safe_file)
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import signal
import socket
import subprocess
import sys
import time
from types import SimpleNamespace
import urllib.request
import zipfile
import rehearse as g3

spec=importlib.util.spec_from_file_location('fresh',Path(__file__).with_name('fresh-install-rehearsal.py'))
fresh=importlib.util.module_from_spec(spec)
spec.loader.exec_module(fresh)
ROOT=g3.ROOT
DEFAULT_ROOT=Path.home()/'Library/Application Support/NorthstarEnglish/personal-beta'
DEFAULT_NODE=shutil.which('node') or '/opt/homebrew/opt/node@22/bin/node'
LEGACY_NODE='/opt/homebrew/opt/node@22/bin/node'


def save(path,value):
    path.write_text(json.dumps(value,indent=2))
    path.chmod(0o600)


def available(port):
    with socket.socket() as sock:
        sock.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
        sock.bind(('127.0.0.1',port))


def open_run(config):
    run=fresh.FreshRun.__new__(fresh.FreshRun)
    run.id=str(time.time_ns());run.counter=0
    run.state=Path(config['state'])
    run.label=config['campaign'];run.schema=config.get('schema',g3.db.SCHEMA)
    run.out=Path(config.get('controlRoot',config['state']))/'logs'/'operations'/run.id
    run.out.mkdir(parents=True,mode=0o700)
    run.candidate=Path(config['candidate'])
    run.dedicated_network=config.get('dedicatedNetwork', False)
    run.test_subnets=config.get('testSubnets', [])
    run.java=Path(config['java'])
    run.env=dict(os.environ,JAVA_HOME=str(run.java.parent.parent),
        PATH=str(run.java.parent)+':/opt/homebrew/opt/node@22/bin:'+os.environ['PATH'])
    run.runtime=Path(config['runtime']);run.empty=run.state/'empty'
    run.cp=os.pathsep.join(str(p) for p in (run.runtime/'BOOT-INF/lib').glob('*.jar'))
    run.migrations=run.state
    run.args=SimpleNamespace(predecessor=str(run.candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'))
    run.identities={k:dict(v) for k,v in config['identities'].items()}
    run.web_port=config['webPort']
    run.credentials = {}
    for role,ident in run.identities.items():
        run.credentials[role] = json.loads((run.state/role/'credentials.json').read_text())
        ident['password'] = run.credentials[role]['root']
    original=run.env_for
    run.env_for=lambda role,route='teaching':dict(original(role,route),
        R3_MIGRATIONS=str(run.state/'fresh-route'),SPRING_FLYWAY_LOCATIONS='filesystem:'+str(run.state/'fresh-route'),
        API_PORT=str(config['apiPort']),WEB_PORT=str(config['webPort']),
        JAVA_TOOL_OPTIONS='-Xms128m -Xmx512m -XX:MaxMetaspaceSize=256m',
        NORTHSTAR_RECORDING_ROOT=str(run.state/role/'recordings'),
        SPRING_FLYWAY_ENABLED='true',NODE_OPTIONS='--max-old-space-size=512')
    return run


def process_alive(record):
    result=subprocess.run(['ps','-p',str(record['pid']),'-o','stat=,command='],capture_output=True,text=True)
    if not result.stdout.strip() or result.stdout.lstrip().startswith('Z'):
        return False
    if str(Path(__file__).with_name('service-runner.py'))+' --log '+record['marker'] not in result.stdout:
        require(False, 'ProcessIdentityError: PID mismatch; refusing to signal process')
    return True


def verify_target(run,role):
    ownership(run,role)


def grants(run,role):
    adapter=SimpleNamespace(sql=lambda r,q:run.sql(r,q.replace(g3.db.SCHEMA,run.schema)))
    g3.grant(adapter,role)


def launch(config):
    run=open_run(config)
    role=config['role']
    state=Path(config.get('controlRoot',config['state']))
    identity=config['candidateIdentity']
    require((g3.db.sha(run.candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')==identity['jarSha256']), 'SecurityGuardError: personal-beta.py:95')
    require(((run.candidate/'apps/web/.next/BUILD_ID').read_text().strip()==identity['webBuildId']), 'SecurityGuardError: personal-beta.py:96')
    if 'webRoutesManifestSha256' in identity:
        require(g3.db.sha(run.candidate/'apps/web/.next/routes-manifest.json')==identity['webRoutesManifestSha256'], 'Web proxy build changed')
    manifest=json.loads((run.state/'fresh-route-manifest.json').read_text())
    require((all(g3.db.sha(safe_file(run.state/'fresh-route',name))==digest for name,digest in manifest.items())), 'SecurityGuardError: personal-beta.py:98')
    records_path=state/'processes.json'
    records=json.loads(records_path.read_text()) if records_path.exists() else {}
    if any(process_alive(record) for record in records.values()):
        raise RuntimeError('Already running or partially running; use status/stop first')
    for number in (config['webPort'],config['apiPort']):
        available(number)
    verify_target(run,role)
    run.start(role)
    require((run.sql(role,'SELECT @@server_uuid').decode().strip()==run.identities[role]['uuid']), 'SecurityGuardError: personal-beta.py:107')
    run.migrate(role,'validate')
    env=run.env_for(role)
    env.update(SPRING_FLYWAY_USER='northstar_app', DB_MIGRATION_PASSWORD=run.credentials[role]['app'])
    env.pop('DB_IMPORT_PASSWORD',None)
    logs=state/'logs';logs.mkdir(exist_ok=True)
    runner=str(Path(__file__).with_name('service-runner.py'))
    commands={
        'api':[str(run.java),'-jar',str(Path(config['candidate'])/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')],
        'web':[config.get('node', LEGACY_NODE),str(Path(config['candidate'])/'node_modules/next/dist/bin/next'),'start','--hostname','127.0.0.1','--port',str(config['webPort'])]}
    try:
        for name,cmd in commands.items():
            logfile=logs/(name+'.log')
            process=subprocess.Popen([sys.executable,runner,'--log',str(logfile),*cmd],env=env,
                cwd=Path(config['candidate'])/'apps/web' if name=='web' else state,
                stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,start_new_session=True)
            records[name]=dict(pid=process.pid,marker=str(logfile))
            save(records_path,records)
            port=config['apiPort'] if name=='api' else config['webPort']
            for _ in range(160):
                require((process.poll() is None), 'Service exited: '+name)
                try:
                    with urllib.request.urlopen(f'http://127.0.0.1:{port}/api/v1/health',timeout=2) as response:
                        require((json.load(response)['migrationVersion']=='019.03'), 'SecurityGuardError: personal-beta.py:128')
                    break
                except OSError:
                    time.sleep(.3)
            else:
                raise RuntimeError('Health timeout: '+name)
    except BaseException:
        stop(config)
        raise
    return dict(status='RUNNING',url=f"http://127.0.0.1:{config['webPort']}")


def stop(config):
    run=open_run(config)
    verify_target(run,config['role'])
    path=Path(config.get('controlRoot',config['state']))/'processes.json'
    records=json.loads(path.read_text()) if path.exists() else {}
    for name in ('web','api'):
        if name not in records:
            continue
        record=records[name]
        if process_alive(record):
            os.kill(record['pid'],signal.SIGTERM)
            for _ in range(100):
                if not process_alive(record):
                    break
                time.sleep(.2)
            else:
                raise RuntimeError('Service did not stop; retaining DB, no forced kill')
    verify_target(run,config['role'])
    run.compose(config['role'],'stop','mysql')
    save(path,{})
    return dict(status='STOPPED',volumePreserved=True)


def status(config):
    run=open_run(config)
    verify_target(run,config['role'])
    path=Path(config.get('controlRoot',config['state']))/'processes.json'
    records=json.loads(path.read_text()) if path.exists() else {}
    return dict(services={name:process_alive(value) for name,value in records.items()},
                database=json.loads(subprocess.check_output(['docker','inspect',run.identities[config['role']]['container']]))[0]['State']['Status'])


def backup(config):
    # Writers are stopped first; do not silently restart the user's services afterwards.
    stop(config)
    run=open_run(config);role=config['role']
    run.start(role)
    try:
        volume_kib=int(run.docker('exec',run.identities[role]['container'],'du','-sk','/var/lib/mysql').decode().split()[0])
        media_bytes=sum(p.stat().st_size for kind in ('media','recordings') for p in (run.state/role/kind).rglob('*') if p.is_file())
        required_bytes=3*(volume_kib*1024+media_bytes)+1024**3
        require((shutil.disk_usage(run.state).free >= required_bytes), 'Insufficient backup and recovery headroom')
        name='backup-'+str(time.time_ns())
        run.backup(role,name)
        folder=Path(config['backupRoot'])/name
        folder.mkdir(parents=True,mode=0o700)
        for source in run.out.glob(name+'*'):
            shutil.copy2(source,folder/source.name)
        save(folder/'identity.json',dict(sourceUuid=run.identities[role]['uuid'],campaign=run.label,
            schema=run.schema,volumeBytes=volume_kib*1024,mediaBytes=media_bytes,requiredFreeBytes=required_bytes,jarSha256=g3.db.sha(Path(config['candidate'])/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')))
        snapshot=run.snapshot(role,'backup-snapshot')
        save(folder/'data-digests.json',{name:hashlib.sha256(json.dumps(data,sort_keys=True).encode()).hexdigest() for name,data in snapshot.items()})
        (folder/'history.tsv').write_bytes(run.history(role,'backup-history'))
        save(folder/'media-digests.json',{kind:g3.media_hashes(run.state/role/kind) for kind in ('media','recordings')})
        with zipfile.ZipFile(folder/'private-configuration.zip','w',zipfile.ZIP_DEFLATED) as archive:
            for path in (run.state/'operations.json',run.state/role/'mysql.env',run.state/role/'credentials.json',run.state/role/'compose.json',run.state/'fresh-route-manifest.json'):
                archive.write(path,path.name)
        save(folder/'SHA256.json',{p.name:g3.db.sha(p) for p in folder.iterdir() if p.is_file()})
        return dict(status='BACKED_UP',folder=str(folder),services='STOPPED')
    finally:
        run.compose(role,'stop','mysql')


def verify_restored_data(digests, expected):
    require(digests == expected, 'RestoreIntegrityError: table data digest mismatch')


def restore(config,folder):
    hashes=json.loads((folder/'SHA256.json').read_text())
    require((all(g3.db.sha(safe_file(folder,name))==digest for name,digest in hashes.items())), 'SecurityGuardError: personal-beta.py:204')
    identity=json.loads((folder/'identity.json').read_text())
    require((shutil.disk_usage(Path(config['state'])).free >= 2*identity['volumeBytes']+identity['mediaBytes']+1024**3), 'Insufficient independent restore headroom')
    # New independent resource identities only. Original source/volume never changes.
    run=open_run(config)
    role='restore-'+str(time.time_ns())
    run.prepare(role)
    try:
        stem=folder.name
        for source in folder.iterdir():
            if source.name.startswith(stem):
                shutil.copy2(source,run.out/source.name)
        run.restore(role,((folder/(stem+'.sql')).read_bytes(),(folder/(stem+'-triggers.sql')).read_bytes(),stem))
        run.migrate(role,'validate');run.integrity(role,'ops-restored')
        snapshot=run.snapshot(role,'restore-snapshot')
        digests={name:hashlib.sha256(json.dumps(data,sort_keys=True).encode()).hexdigest() for name,data in snapshot.items()}
        verify_restored_data(digests,json.loads((folder/'data-digests.json').read_text()))
        require((run.history(role,'restore-history')==(folder/'history.tsv').read_bytes()), 'SecurityGuardError: personal-beta.py:221')
        media=json.loads((folder/'media-digests.json').read_text())
        require((all(g3.media_hashes(run.state/role/kind)==media[kind] for kind in ('media','recordings'))), 'SecurityGuardError: personal-beta.py:223')
        grants(run,role)
        result=dict(status='RESTORED_ISOLATED',campaign=run.label,
                    identities={k:{a:b for a,b in v.items() if a!='password'} for k,v in run.identities.items()},role=role)
        restore_config=dict(config,controlRoot=str(run.state/role),role=role,identities=result['identities'])
        save(run.state/role/'operations.json',restore_config)
        result['operationsRoot']=str(run.state/role)
        result['dataAndMediaDigests']='PASS'
        save(run.state/(role+'-result.json'),result)
        return result
    finally:
        run.compose(role,'stop','mysql')


def installation_identity(identity, candidate, target, label, mysql_port):
    return dict(candidate_manifest_sha=identity['manifestSha256'], jar_sha=identity['jarSha256'],
        web_build_id=identity['webBuildId'], fresh_migration_manifest_sha=manifest_sha(route_manifest(ROOT,candidate)),
        installer_script_manifest_sha=manifest_sha(installer_manifest(ROOT)), docker_project=label+'-source',
        container=label+'-source', volume=label+'-source-data', database='northstar_english',
        ports={'web':3100,'api':51782,'mysql':mysql_port}, target_directory=str(target),
        media_directory=str(target/'source/media'), recording_directory=str(target/'source/recordings'),
        approval_scope='fresh_install_with_reviewed_demo')


def check_interrupted(target, label, identity):
    project = label + '-source'
    volume = project + '-data'
    log = target/'logs/operations/install/0002-compose-up.log'
    require(log.is_file() and 'all predefined address pools have been fully subnetted' in log.read_text(),
            'ResumeError: expected network-allocation failure')
    require(not (target/'operations.json').exists() and not (target/'install-acceptance.json').exists(),
            'ResumeError: installation already advanced')
    jar = target/'release/apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'
    require(g3.db.sha(jar) == identity['jarSha256'] and
            (target/'release/apps/web/.next/BUILD_ID').read_text().strip() == identity['webBuildId'],
            'ResumeError: interrupted release does not match candidate')
    config = json.loads((target/'source/compose.json').read_text())
    require(config['services']['mysql']['container_name'] == project and config['volumes']['data']['name'] == volume,
            'ResumeError: interrupted resource names differ')
    resource_names_free(project, volume, resume_empty=True)
    info = json.loads(subprocess.check_output(['docker','volume','inspect',volume]))[0]
    labels = info.get('Labels') or {}
    require(labels.get('local.northstar.campaign') == label and labels.get('com.docker.compose.project') == project
            and labels.get('com.docker.compose.volume') == 'data', 'ResumeError: volume ownership mismatch')
    subprocess.run(['docker','run','--rm','--network','none','--pull','never','--read-only',
                    '--mount',f'type=volume,src={volume},dst=/var/lib/mysql,readonly,volume-nocopy',
                    '--entrypoint','sh',fresh.IMAGE,'-ec',
                    'entries=$(ls -A /var/lib/mysql); test -z "$entries"'], check=True)


def install(args):
    target=args.root.resolve()
    if args.rehearsal:
        require(target.is_relative_to(ROOT/'.local/g3-s1') and target != ROOT/'.local/g3-s1', 'PathIdentityError: rehearsal must stay in G3-S1 sandbox')
    else:
        require(target==DEFAULT_ROOT.resolve(), 'PathIdentityError: unexpected formal target')
    resume = getattr(args, 'resume_interrupted', False)
    require(resume or not target.exists(), 'TargetExistsError: fresh install refuses an existing directory')
    require(args.candidate is not None and args.candidate.is_dir(), 'CandidatePathError: candidate required')
    identity=g3.candidate_identity(args.candidate)
    mysql_port=53308 if args.rehearsal else 3308
    label='northstar-g3-install-'+str(time.time_ns()) if args.rehearsal else 'northstar-personal-beta-v1'
    if args.rehearsal and getattr(args, 'test_campaign', None):
        label=args.test_campaign
        require(label.startswith('northstar-g3-install-s1-') and label.replace('-','').isalnum(), 'ResourceIdentityError: invalid test campaign')
    expected = installation_identity(identity, args.candidate, target, label, mysql_port)
    approval(args.approval_record,expected,args.rehearsal)
    content_signoff(args.content_signoff,args.candidate,args.rehearsal)
    java=args.java.resolve() if args.java else next((ROOT/'.local/jdk21').glob('*/Contents/Home/bin/java'),None)
    require(java is not None, 'RuntimeError: missing Java21')
    node = args.node.absolute()
    runtime_check(java, node)
    for port in (3100,51782,mysql_port): available(port)
    budget=disk_check(ROOT,args.candidate)
    if resume:
        check_interrupted(target, label, identity)
    else:
        resource_names_free(label+'-source',label+'-source-data')
    subprocess.run(['docker','image','inspect',fresh.IMAGE],check=True,stdout=subprocess.DEVNULL)
    # Freeze runtime artifacts in the installation; do not depend on a mutable worktree.
    if resume:
        target.rename(target.with_name(target.name + '-interrupted-' + str(time.time_ns())))
    target.mkdir(parents=True,mode=0o700)
    candidate=target/'release';candidate.mkdir()
    for relative in ('apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar','apps/web/.next','apps/web/package.json',
                     'apps/web/next.config.ts','apps/web/public','content','node_modules','package.json','package-lock.json'):
        source=args.candidate/relative
        if not source.exists():
            continue
        destination=candidate/relative;destination.parent.mkdir(parents=True,exist_ok=True)
        if source.is_dir():shutil.copytree(source,destination,symlinks=True)
        else:shutil.copy2(source,destination)
    run=fresh.FreshRun.__new__(fresh.FreshRun)
    run.id=str(time.time_ns());run.counter=0
    run.state=target
    run.label=label
    run.out=target/'logs/operations/install';run.out.mkdir(parents=True,mode=0o700)
    run.java=java
    run.env=dict(os.environ,JAVA_HOME=str(run.java.parent.parent),
        PATH=str(run.java.parent)+':/opt/homebrew/opt/node@22/bin:'+os.environ['PATH'],
        JAVA_TOOL_OPTIONS='-Xms128m -Xmx512m -XX:MaxMetaspaceSize=256m')
    run.candidate=candidate;run.migrations=args.candidate/'database/r3-g2'
    run.args=SimpleNamespace(predecessor=str(candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'))
    run.runtime=target/'runtime'
    with zipfile.ZipFile(run.args.predecessor) as archive:
        for name in archive.namelist():
            if name.startswith('BOOT-INF/lib/'):
                archive.extract(name,run.runtime)
    run.cp=os.pathsep.join(str(p) for p in (run.runtime/'BOOT-INF/lib').glob('*.jar'))
    run.empty=target/'empty';run.empty.mkdir()
    run.identities={}
    fresh.route.stage(args.candidate,target/'fresh-route')
    original=run.env_for
    run.env_for=lambda role,route='teaching':dict(original(role,route),R3_MIGRATIONS=str(target/'fresh-route'),
        SPRING_FLYWAY_LOCATIONS='filesystem:'+str(target/'fresh-route'))
    run.schema='northstar_english'
    run.mysql_port=mysql_port
    run.test_subnets=getattr(args, 'test_subnets', []) if args.rehearsal else []
    run.dedicated_network = not args.rehearsal or resume
    role=run.prepare('source', resume_empty=resume)
    config=dict(candidateIdentity=identity,node=str(node),schema=run.schema,java=str(run.java),runtime=str(target/'runtime'),state=str(target),candidate=str(candidate),campaign=run.label,role=role,
                identities={k:{a:b for a,b in v.items() if a!='password'} for k,v in run.identities.items()},
                testSubnets=run.test_subnets, dedicatedNetwork=run.dedicated_network, apiPort=51782,webPort=3100,backupRoot=str(target.parent/'personal-beta-backups'))
    save(target/'operations.json',config)
    try:
        empty_tables=int(run.sql(role, 'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()').strip())
        require(empty_tables==0, 'FreshDatabaseError: initial database must have zero tables and no history')
        run.migrate(role)
        history=run.history(role,'installed')
        require(len(history.splitlines())==71 and all(line.endswith(b'\t1') for line in history.splitlines()), 'MigrationIntegrityError: expected 71 successful migrations')
        shutil.copytree(args.candidate/'content',target/role/'media',dirs_exist_ok=True)
        run.seed(role,'019.03')
        grants(run,role)
        save(target/'install-acceptance.json',dict(status='PASS',candidate=identity,installerBinding=expected,
            approvalSha256=g3.db.sha(args.approval_record),contentSignoffSha256=g3.db.sha(args.content_signoff),
            peakBudget=budget,initialTables=empty_tables,initialFlywayHistory=False,migrations=71,synthetic=args.rehearsal))
    finally:
        run.compose(role,'stop','mysql')
    return dict(status='INSTALLED_STOPPED',config=str(target/'operations.json'),content='SYNTHETIC_REHEARSAL' if args.rehearsal else 'REVIEWED_DEMO_INITIALIZED')


def preflight(args):
    commands={
        'docker':['docker','info','--format','{{.MemTotal}}'],
        'containers':['docker','ps','--format','{{.ID}} {{.Image}} {{.Status}}'],
        'memory':['docker','stats','--no-stream','--format','{{.MemUsage}}'],
        'swap':['sysctl','vm.swapusage'],
        'hostMemory':['memory_pressure'],
        'disk':['df','-k',str(ROOT)],
        'node':[str(args.node),'--version']}
    checks={}
    for name,command in commands.items():
        result=subprocess.run(command,capture_output=True,text=True)
        checks[name]=dict(exitCode=result.returncode,output=result.stdout.strip())
    checks['ports']={}
    for number in (3100,51782,3308):
        try:
            available(number)
            checks['ports'][str(number)]='FREE'
        except OSError:
            checks['ports'][str(number)]='IN_USE'
    checks['freeBytes']=shutil.disk_usage(ROOT).free
    checks['formalRootExists']=DEFAULT_ROOT.exists()
    java=args.java.resolve() if args.java else next((ROOT/'.local/jdk21').glob('*/Contents/Home/bin/java'),None)
    require(java is not None, 'RuntimeError: missing Java21')
    node = args.node.absolute()
    runtime_check(java, node)
    require(args.candidate is not None, 'PreflightError: --candidate is required for peak-space budget')
    identity=g3.candidate_identity(args.candidate)
    checks['peakBudget']=disk_check(ROOT,args.candidate)
    subprocess.run(['docker','image','inspect',fresh.IMAGE],check=True,stdout=subprocess.DEVNULL)
    require(all(v['exitCode']==0 for v in checks.values() if isinstance(v,dict) and 'exitCode' in v), 'PreflightError: required probe failed')
    require(all(v=='FREE' for v in checks['ports'].values()), 'PreflightError: port conflict')
    from security import available_subnet
    checks['availableSubnet'] = available_subnet()
    if args.resume_interrupted:
        check_interrupted(DEFAULT_ROOT, 'northstar-personal-beta-v1', identity)
        checks['interruptedVolumeEmpty'] = True
    else:
        resource_names_free('northstar-personal-beta-v1-source','northstar-personal-beta-v1-source-data')
        require(not DEFAULT_ROOT.exists(), 'TargetExistsError: formal root exists')
    return checks


def main():
    os.umask(0o077)
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action',choices=['preflight','install','start','stop','status','logs','backup','restore'])
    parser.add_argument('--root',type=Path,default=DEFAULT_ROOT)
    parser.add_argument('--candidate',type=Path)
    parser.add_argument('--resume-interrupted', action='store_true')
    parser.add_argument('--rehearsal',action='store_true')
    parser.add_argument('--execute-approved-install',action='store_true')
    parser.add_argument('--initialize-reviewed-demo',action='store_true')
    parser.add_argument('--backup-folder',type=Path)
    parser.add_argument('--approval-record',type=Path)
    parser.add_argument('--content-signoff',type=Path)
    parser.add_argument('--java',type=Path)
    parser.add_argument('--node',type=Path, default=Path(DEFAULT_NODE))
    parser.add_argument('--test-campaign')
    args=parser.parse_args()
    if args.action=='preflight':
        print(json.dumps(preflight(args),indent=2));return
    if args.action=='install':
        print(json.dumps(install(args),indent=2));return
    config=json.loads((args.root/'operations.json').read_text())
    if args.action=='logs':
        for name in ('api','web'):
            path=args.root/'logs'/(name+'.log')
            print(name+': '+str(path))
            if path.exists():print('\n'.join(path.read_text().splitlines()[-25:]))
        return
    actions={'start':launch,'stop':stop,'status':status,'backup':backup}
    result=restore(config,args.backup_folder) if args.action=='restore' else actions[args.action](config)
    print(json.dumps(result,indent=2))

if __name__=='__main__':
    main()
