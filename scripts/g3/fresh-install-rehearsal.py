#!/usr/bin/env python3
"""Fresh-install qualification. Creates only new campaign-scoped synthetic resources."""
from security import require
import argparse
import contextlib
import re
from security import require, ownership, resource_names_free
import base64
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import secrets
import shutil
import socket
import subprocess
import time
import urllib.request
import uuid
import zipfile
import rehearse as g3

spec = importlib.util.spec_from_file_location('fresh_route', Path(__file__).with_name('fresh-route.py'))
route = importlib.util.module_from_spec(spec)
spec.loader.exec_module(route)
ROOT = g3.ROOT
IMAGE = 'mysql:8.4.9@sha256:c36050afdca850f23cef85703f84c7531a5ae155a11b5ee1c60acb09937c4084'

class FreshRun(g3.db.Run):

    def compare(self,before,after,label,owner_map=True):
        count=0
        for table,old in before.items():
          now=after[table];positions=[now['columns'].index(c) for c in old['columns']];projected=[]
          for line in now['rows']:
           cells=line.split('\t');values=[cells[i] for i in positions]
           if owner_map and 'owner_key' in old['columns']:
            i=old['columns'].index('owner_key')
            if values[i]==LEGACY.encode().hex().upper():values[i]=b'local'.hex().upper()
           projected.append('\t'.join(values))
          require((sorted(projected)==old['rows']), label+': '+table)
          count+=len(old['rows'])*len(old['columns'])
        g3.db.save(self.out/(label+'-comparison.json'),dict(status='PASS',tables=len(before),cells=count,ownerMapping='local -> reserved UUID only' if owner_map else None))

    def integrity(self,role,label):
        raw=self.sql(role,"SELECT TABLE_NAME,CONSTRAINT_NAME,COLUMN_NAME,REFERENCED_TABLE_NAME,REFERENCED_COLUMN_NAME FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND REFERENCED_TABLE_NAME IS NOT NULL ORDER BY TABLE_NAME,CONSTRAINT_NAME,ORDINAL_POSITION")
        (self.out/(label+'-foreign-keys.tsv')).write_bytes(raw);groups={}
        for line in raw.decode().splitlines():
          table,name,col,parent,pcol=line.split('\t');groups.setdefault((table,name,parent),[]).append((col,pcol))
        for (table,name,parent),columns in groups.items():
          condition=' AND '.join('c.`'+a+'`=p.`'+b+'`' for a,b in columns)
          nonnull=' AND '.join('c.`'+a+'` IS NOT NULL' for a,b in columns)
          q=f'SELECT COUNT(*) FROM `{table}` c WHERE {nonnull} AND NOT EXISTS (SELECT 1 FROM `{parent}` p WHERE {condition})'
          require((self.sql(role,q).strip()==b'0'), name)
        (self.out/(label+'-indexes.tsv')).write_bytes(self.sql(role,"SELECT TABLE_NAME,INDEX_NAME,NON_UNIQUE,SEQ_IN_INDEX,COLUMN_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX"))
        g3.db.save(self.out/(label+'-integrity.json'),dict(status='PASS',foreignKeys=len(groups)))

    def restore(self,role,backup):
        dump,triggers,label=backup;deferred=[]
        def remove_checks(raw):
          raw=re.sub(rb'/\*!40014 SET [^;]*FOREIGN_KEY_CHECKS[^;]*\*/;',b'',raw)
          require((b'FOREIGN_KEY_CHECKS' not in raw), 'SecurityGuardError: fresh-install-rehearsal.py:62');return raw
        def defer(match):
          table=match.group(1).decode();kept=[]
          for line in match.group(2).decode().splitlines():
           if 'FOREIGN KEY' in line:deferred.append(f'ALTER TABLE `{table}` ADD '+line.strip().rstrip(',')+';')
           else:kept.append(line)
          return b'CREATE TABLE `'+match.group(1)+b'` ('+'\n'.join(kept).rstrip().rstrip(',').encode()+b'\n) ENGINE='
        restored=re.sub(rb'CREATE TABLE `([^`]+)` \((.*?)\) ENGINE=',defer,remove_checks(dump),flags=re.S)
        restored+=('\n'+'\n'.join(deferred)+'\n').encode()+remove_checks(triggers)
        (self.out/(role+'-checked-restore.sql')).write_bytes(restored)
        require((self.sql(role,'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()').strip()==b'0'), 'SecurityGuardError: fresh-install-rehearsal.py:72')
        self.sql(role,restored.decode())
        for kind in ('media','recordings'):
          with zipfile.ZipFile(self.out/(label+'-'+kind+'.zip')) as z:
            destination=self.state/role/kind
            require(all((destination/name).resolve().is_relative_to(destination.resolve()) for name in z.namelist()), 'BackupIntegrityError: archive traversal')
            z.extractall(destination)

    @contextlib.contextmanager
    def service(self,role,target,modern=False,route='teaching'):
        env=self.env_for(role,route)
        env.update(SPRING_FLYWAY_USER='northstar_app', DB_MIGRATION_PASSWORD=self.credentials[role]['app'])
        env.pop('DB_IMPORT_PASSWORD',None)
        log=(self.out/(role+'-api-'+str(time.time_ns())+'.log')).open('wb')
        jar=str(self.candidate/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar') if modern else self.args.predecessor
        p=subprocess.Popen([str(self.java),'-jar',jar,'--spring.flyway.target='+target],env=env,stdout=log,stderr=subprocess.STDOUT)
        base='http://127.0.0.1:'+env['API_PORT']+'/api/v1'
        try:
          for _ in range(150):
           require((p.poll() is None), 'API exited '+role)
           try:
            with urllib.request.urlopen(base+'/health',timeout=2) as r:health=json.load(r)
            require((health['migrationVersion']==target), health);break
           except OSError:time.sleep(.3)
          else:raise RuntimeError('API not ready')
          yield base,env
        finally:
          p.terminate()
          try:p.wait(timeout=20)
          except subprocess.TimeoutExpired:p.kill();p.wait()
          log.close()

    def request(self,base,path,body=None,method=None,cookie=None):
        headers={'Origin':'http://127.0.0.1:'+str(getattr(self,'web_port',3196)),'Content-Type':'application/json','X-Northstar-Request':'local-workspace'}
        if cookie:headers['Cookie']=cookie
        req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),headers=headers,method=method)
        try: response=urllib.request.urlopen(req,timeout=20)
        except urllib.error.HTTPError as error:
          (self.out/('http-error-'+str(time.time_ns())+'.txt')).write_bytes(error.read());raise
        with response:
          raw=response.read();result=json.loads(raw) if raw else {};cookie_out=response.headers.get('Set-Cookie')
        with (self.out/'http.jsonl').open('a') as out:out.write(json.dumps(dict(path=path,method=method or ('POST' if body else 'GET'),result=result),ensure_ascii=False)+'\n')
        return result,cookie_out

    image = IMAGE

    def cmd(self, label, argv, env=None, input=None, expected=(0,), cwd=None, secret=False):
        self.counter += 1
        stem = f'{self.counter:04d}-{label}'
        result = subprocess.run(argv, input=input, env=env or self.env, cwd=cwd, capture_output=True, timeout=900)
        raw = result.stdout + b'\nSTDERR\n' + result.stderr
        for values in getattr(self, 'credentials', {}).values():
            for value in values.values():
                raw = raw.replace(value.encode(), b'[REDACTED_DB_SECRET]')
        log = self.out / (stem+'.log'); log.write_bytes(raw); log.chmod(0o600)
        with (self.out/'commands.jsonl').open('a') as stream:
            stream.write(json.dumps(dict(id=stem, argv='REDACTED bootstrap' if secret else argv,
                exitCode=result.returncode, log=log.name, sha256=g3.db.sha(log)))+'\n')
        require(result.returncode in expected, 'CommandError: '+stem+'; '+str(log))
        return result

    def sql(self, role, query, expected=(0,), secret=False):
        ident = self.identities[role]
        ownership(self, role)
        schema = getattr(self, 'schema', g3.db.SCHEMA)
        return self.docker('exec','-i',ident['container'],'sh','-c',
            'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot -N --batch --raw '+schema,
            input=query.encode(),expected=expected,secret=secret)

    def env_for(self, role, route='teaching'):
        return dict(super().env_for(role, route), DB_NAME=getattr(self,'schema',g3.db.SCHEMA), DB_PASSWORD=self.credentials[role]['app'], DB_MIGRATION_PASSWORD=self.credentials[role]['migrator'], DB_IMPORT_PASSWORD=self.credentials[role]['importer'])

    def compose(self, role, *args):
        ident = self.identities[role]
        if ident.get('container'):
            ownership(self, role)
        return self.cmd('compose-' + args[0], ['docker', 'compose', '-p', ident['name'], '-f',
                        str(self.state / role / 'compose.json'), *args]).stdout

    def prepare(self, role, resume_empty=False):
        name = self.label + '-' + role
        directory = self.state / role
        resource_names_free(name, name+'-data', resume_empty)
        directory.mkdir(mode=0o700)
        if not hasattr(self, 'credentials'): self.credentials = {}
        self.credentials[role] = {key:secrets.token_hex(32) for key in ('root','app','migrator','importer')}
        password = self.credentials[role]['root']
        credentials_file = directory/'credentials.json'
        credentials_file.write_text(json.dumps(self.credentials[role])); credentials_file.chmod(0o600)
        (directory / 'mysql.env').write_text('MYSQL_ROOT_PASSWORD=' + password + '\n')
        (directory / 'mysql.env').chmod(0o600)
        number = getattr(self, 'mysql_port', None) or g3.db.port()
        self.identities[role] = dict(name=name, port=number, volume=name + '-data', password=password)
        config = dict(services=dict(mysql=dict(image=IMAGE, container_name=name,
            labels={'local.northstar.campaign': self.label}, env_file=[str(directory / 'mysql.env')],
            ports=[f'127.0.0.1:{number}:3306'], volumes=['data:/var/lib/mysql'],
            mem_limit='1200m', cpus=2, restart='no',
            command=['--innodb-buffer-pool-size=536870912', '--max-connections=40',
                     '--log-bin-trust-function-creators=1', '--binlog-expire-logs-seconds=604800'],
            logging=dict(driver='json-file', options={'max-size':'10m','max-file':'3'}))),
            volumes=dict(data=dict(name=name + '-data', labels={'local.northstar.campaign':self.label})))
        test_subnets = getattr(self, 'test_subnets', [])
        if getattr(self, 'dedicated_network', False):
            from security import available_subnet
            config['networks'] = {'default': {'ipam': {'config': [{'subnet': available_subnet()}]}}}
        elif test_subnets:
            config['networks'] = {'default': {'ipam': {'config': [{'subnet': test_subnets[0 if role == 'source' else 1]}]}}}
        (directory / 'compose.json').write_text(json.dumps(config, indent=2))
        self.compose(role, 'config', '--quiet')
        self.compose(role, 'up', '-d', '--pull', 'never')
        self.identities[role]['container'] = self.compose(role, 'ps', '-q', 'mysql').decode().strip()
        self.wait_mysql(role)
        schema = getattr(self, 'schema', g3.db.SCHEMA)
        bootstrap = f'CREATE DATABASE {schema} CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;'
        for user in ('app', 'migrator', 'importer'):
            bootstrap += f"CREATE USER 'northstar_{user}'@'%' IDENTIFIED BY '{self.credentials[role][user]}';"
        bootstrap += f"GRANT SELECT,INSERT,UPDATE,DELETE,TRIGGER,SHOW VIEW ON {schema}.* TO 'northstar_migrator'@'%';"
        self.docker('exec', '-i', name, 'sh', '-c', 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot', input=bootstrap.encode(), secret=True)
        ident = self.identities[role]
        ident['uuid'] = self.sql(role, 'SELECT @@server_uuid').decode().strip()
        ident['version'] = self.sql(role, 'SELECT VERSION()').decode().strip()
        for kind in ('media','recordings'):
            (directory / kind).mkdir()
        g3.db.save(self.out / 'identities.json', {k:{a:b for a,b in v.items() if a != 'password'} for k,v in self.identities.items()})
        return role

    def wait_mysql(self, role):
        for _ in range(180):
            r = subprocess.run(['docker','exec',self.identities[role]['name'],'sh','-c',
                                'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -h127.0.0.1 -uroot -N -e "SELECT 1"'], capture_output=True)
            if r.returncode == 0:
                return
            time.sleep(.4)
        raise RuntimeError('MySQL readiness timeout')

    def backup(self, role, label):
        schema = getattr(self, 'schema', g3.db.SCHEMA)
        container = self.identities[role]['container']
        common = ['exec', container, 'sh', '-c']
        dump = self.docker(*common, 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --single-transaction --skip-triggers --set-gtid-purged=OFF --skip-comments --hex-blob --skip-add-drop-table ' + schema)
        triggers = self.docker(*common, 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot --no-data --no-create-info --triggers --set-gtid-purged=OFF --skip-comments ' + schema)
        (self.out / (label + '.sql')).write_bytes(dump)
        (self.out / (label + '-triggers.sql')).write_bytes(triggers)
        for kind in ('media', 'recordings'):
            shutil.make_archive(str(self.out / (label + '-' + kind)), 'zip', self.state / role / kind)
        return dump, triggers, label

    def start(self, role):
        self.compose(role, 'start', 'mysql')
        self.wait_mysql(role)

    def migrate(self, role, target=None, route='teaching', expected=(0,)):
        require(self.sql(role,'SELECT @@server_uuid').decode().strip() == self.identities[role]['uuid'], 'DatabaseIdentityError: UUID mismatch')
        from security import route_manifest
        manifest = json.loads((self.state/'fresh-route-manifest.json').read_text())
        require(len(manifest) == 71, 'MigrationIntegrityError: expected 71 files')
        from security import safe_file
        require(all(g3.db.sha(safe_file(self.state/'fresh-route', name)) == digest for name,digest in manifest.items()), 'MigrationIntegrityError: SQL SHA mismatch')
        ddl = 'CREATE,ALTER,DROP,INDEX,REFERENCES,CREATE VIEW'
        if target != 'validate':
            self.sql(role, f"GRANT {ddl} ON {getattr(self,'schema',g3.db.SCHEMA)}.* TO 'northstar_migrator'@'%'")
        try:
            return self.cmd('fresh-flyway-' + str(target), [str(self.java), '-cp', self.cp,
                str(ROOT / 'scripts/g3/FreshMigrate.java'), *([target] if target else [])],
                env=self.env_for(role), expected=expected)
        finally:
            self.sql(role, f"REVOKE {ddl} ON {getattr(self,'schema',g3.db.SCHEMA)}.* FROM 'northstar_migrator'@'%'") if target != 'validate' else None

    def seed(self, role, target):
        adapter = type('Grants', (), {'sql':lambda _,r,q:self.sql(r,q.replace(g3.db.SCHEMA,getattr(self,'schema',g3.db.SCHEMA)))})()
        g3.grant(adapter,role)
        env=self.env_for(role)
        shutil.copytree(self.candidate/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
        env.update(SPRING_FLYWAY_USER='northstar_importer',DB_MIGRATION_PASSWORD=self.credentials[role]['importer'])
        schema=getattr(self,'schema',g3.db.SCHEMA)
        # Frozen ContentSeeder locks project_identity; MySQL requires UPDATE for FOR UPDATE.
        self.sql(role, f"GRANT UPDATE(project_key) ON {schema}.project_identity TO 'northstar_importer'@'%'")
        try:
            self.cmd('seed-'+role,[str(self.java),'-jar',self.args.predecessor,'--spring.main.web-application-type=none','--northstar.initialize-content=true'],env=env)
        finally:
            self.sql(role, f"REVOKE UPDATE(project_key) ON {schema}.project_identity FROM 'northstar_importer'@'%'")

    def sample(self, role, label):
        ident = self.identities[role]
        commands = {
            'dockerTotalMemory': ['docker','info','--format','{{.MemTotal}}'],
            'dockerMemory': ['docker','stats','--no-stream','--format','{{json .}}'],
            'mysqlMemory': ['docker','exec',ident['name'],'sh','-c','cat /sys/fs/cgroup/memory.current'],
            'volumeBytes': ['docker','exec',ident['name'],'du','-sk','/var/lib/mysql'],
            'hostProcesses': ['ps','-axo','pid,ppid,rss,comm'],
            'vm': ['vm_stat'], 'swap': ['sysctl','vm.swapusage'],
            'pressure': ['memory_pressure'], 'disk': ['df','-k',str(ROOT)]}
        for key, cmd in commands.items():
            self.cmd('resource-' + label + '-' + key, cmd)
        sizes = {kind:sum(p.stat().st_size for p in (self.state / role / kind).rglob('*') if p.is_file()) for kind in ('media','recordings')}
        sizes['logs'] = sum(p.stat().st_size for p in self.out.glob('*.log'))
        g3.db.save(self.out / ('sizes-' + label + '.json'), sizes)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--candidate', type=Path, required=True)
    args = parser.parse_args()
    identity = g3.candidate_identity(args.candidate)
    run = g3.runtime(args.candidate)
    run.__class__ = FreshRun
    run.label = 'northstar-g3-fresh-' + run.id
    run.route_manifest = route.stage(args.candidate, run.state / 'fresh-route')
    original_env = run.env_for
    run.env_for = lambda role, route='teaching': dict(original_env(role, route),
        R3_MIGRATIONS=str(run.state / 'fresh-route'), SPRING_FLYWAY_LOCATIONS='filesystem:' + str(run.state / 'fresh-route'),
        JAVA_TOOL_OPTIONS='-Xms128m -Xmx512m -XX:MaxMetaspaceSize=256m', API_PORT='51782')
    with zipfile.ZipFile(run.args.predecessor) as archive:
        for name in archive.namelist():
            if name.startswith('BOOT-INF/classes/'):
                archive.extract(name, run.runtime)
    result = dict(status='BLOCKED', decision='FRESH_PERSONAL_INSTALL_CONFIRMED', candidate=identity,
                  campaign=run.label, deploymentAuthorization='NOT_GRANTED', personalBeta='NOT_YET')
    print('Private evidence:', run.out, flush=True)
    try:
        with socket.socket() as sock:
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            sock.bind(('127.0.0.1',51782))
        role = run.prepare('source')
        empty = run.sql(role, 'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()').strip()
        require((empty == b'0'), 'SecurityGuardError: fresh-install-rehearsal.py:267')
        result['beforeBootstrap'] = dict(tables=0, flywayHistory=False)
        run.migrate(role)
        history = run.history(role,'initialized')
        versions = [line.split('\t')[1] for line in history.decode().splitlines()]
        require((versions[0]=='000' and versions[1]=='001' and versions[-1]=='019.03'), 'SecurityGuardError: fresh-install-rehearsal.py:272')
        require((all(line.endswith('\t1') for line in history.decode().splitlines())), 'SecurityGuardError: fresh-install-rehearsal.py:273')
        result['bootstrap'] = dict(status='PASS', migrations=len(versions), first=versions[0], last=versions[-1], route='V000 + G2 teaching only')
        run.integrity(role,'initialized')
        # Compare complete structural constraints with the frozen teaching route's required objects.
        queries = {
            'columns': "SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,ORDINAL_POSITION",
            'constraints': "SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA=DATABASE() ORDER BY TABLE_NAME,CONSTRAINT_NAME",
            'triggers': "SELECT TRIGGER_NAME,ACTION_TIMING,EVENT_MANIPULATION,EVENT_OBJECT_TABLE,ACTION_STATEMENT FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() ORDER BY TRIGGER_NAME"}
        metadata = {}
        for name, query in queries.items():
            raw = run.sql(role,query)
            (run.out / ('schema-' + name + '.tsv')).write_bytes(raw)
            table,field={'columns':('COLUMNS','TABLE_SCHEMA'),'constraints':('TABLE_CONSTRAINTS','CONSTRAINT_SCHEMA'),'triggers':('TRIGGERS','TRIGGER_SCHEMA')}[name]
            count=int(run.sql(role,f'SELECT COUNT(*) FROM information_schema.{table} WHERE {field}=DATABASE()').strip())
            metadata[name] = dict(rows=count, rawTsvLines=len(raw.splitlines()), sha256=hashlib.sha256(raw).hexdigest())
        required = ['user_account','auth_session','learning_plan','learning_step','learning_task','plan_instance','step_progress',
                    'task_evidence','attempt_context','assessment_session','assessment_submission','output_submission',
                    'output_assessment','exercise_attempt','quiz_run','writing_revision','review_result','personal_recording']
        tables = run.sql(role,'SHOW TABLES').decode().splitlines()
        require((set(required) <= set(tables)), 'SecurityGuardError: fresh-install-rehearsal.py:292')
        indexes = run.sql(role,"SELECT INDEX_NAME,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND INDEX_NAME IN ('idx_attempt_owner_exercise','idx_attempt_owner_report','idx_context_purpose_baseline') GROUP BY INDEX_NAME ORDER BY INDEX_NAME").decode()
        require((dict(line.split('\t') for line in indexes.splitlines()) == {
            'idx_attempt_owner_exercise':'owner_key,exercise_id',
            'idx_attempt_owner_report':'owner_key,id,correct',
            'idx_context_purpose_baseline':'purpose,baseline_attempt_id'}), 'SecurityGuardError: fresh-install-rehearsal.py:294')
        result['v019Indexes'] = indexes.splitlines()
        result['schema'] = dict(status='PASS', tables=len(tables), requiredTables=required, metadata=metadata)
        run.seed(role,'019.03')
        # Import original synthetic teaching fixture; synthetic review is never a human signoff.
        run.args.fixtures = str(args.candidate / '.local/phase10f-r3/r3-browser-44089000-bundles')
        run.publish(role)
        g3.grant(run,role)
        run.sample(role,'before-http')
        cookie, media_url = learning(run, role, args.candidate, result)
        # HTTP work is complete; stop writers before consistent backup.
        before = run.snapshot(role,'before-stop')
        history = run.history(role,'before-stop')
        triggers = run.sql(role,queries['triggers'])
        constraints = run.sql(role,queries['constraints'])
        backup = run.backup(role,'fresh-backup')
        result['backupBytes'] = sum(p.stat().st_size for p in run.out.glob('fresh-backup*'))
        run.compose(role,'stop','mysql')
        run.start(role)
        run.compare(before,run.snapshot(role,'restart'),'restart-exact',False)
        run.migrate(role)
        require((run.history(role,'repeated') == history), 'SecurityGuardError: fresh-install-rehearsal.py:318')
        run.compare(before,run.snapshot(role,'repeated'),'repeated-start-exact',False)
        readback(run,role,cookie,media_url)
        run.sample(role,'after-restart')
        run.compose(role,'stop','mysql')
        restored = run.prepare('restore')
        run.restore(restored,backup)
        run.migrate(restored,'validate')
        run.compare(before,run.snapshot(restored,'restored'),'restore-exact',False)
        require((run.history(restored,'restored') == history), 'SecurityGuardError: fresh-install-rehearsal.py:327')
        require((run.sql(restored,queries['triggers']) == triggers), 'SecurityGuardError: fresh-install-rehearsal.py:328')
        require((run.sql(restored,queries['constraints']) == constraints), 'SecurityGuardError: fresh-install-rehearsal.py:329')
        for kind in ('media','recordings'):
            require((g3.media_hashes(run.state/role/kind)==g3.media_hashes(run.state/restored/kind)), 'SecurityGuardError: fresh-install-rehearsal.py:331')
        run.integrity(restored,'restored')
        g3.grant(run,restored)
        readback(run,restored,cookie,media_url)
        run.sample(restored,'restored')
        result.update(status='PASS', restart='PASS', repeatedMigration='PASS_NO_CHANGE',
                      independentRestore='PASS', composeStartStop='PASS',
                      exactComparison=json.loads((run.out/'restore-exact-comparison.json').read_text()),
                      foreignKeys=json.loads((run.out/'restored-integrity.json').read_text()),
                      backupSha256={p.name:g3.db.sha(p) for p in run.out.glob('fresh-backup*')},
                      routeManifestSha256=g3.db.sha(run.state/'fresh-route-manifest.json'))
        shutil.copy2(run.state/'fresh-route-manifest.json', ROOT/'docs/release/g3/fresh-route-manifest.json')
    finally:
        for role, ident in run.identities.items():
            if ident.get('container'):
                run.compose(role,'stop','mysql')
        result['privateEvidence'] = str(run.out.relative_to(ROOT))
        g3.db.save(run.out/'RESULT.json',result)
        g3.db.save(ROOT/'docs/release/g3/fresh-install-result.json',result)
        print(json.dumps(result,ensure_ascii=False,indent=2),flush=True)


def learning(run, role, candidate, result):
    # Real production HTTP requests; all data is synthetic and local-test-only.
    stamp = '2026-11-16T00:00:00Z'
    with run.service(role,'019.03',modern=True) as (base,env):
        def req(path,body=None,method=None,cookie=None):
            return run.request(base,path,body,method,cookie)[0]
        _, raw = run.request(base,'/auth/register',dict(email='fresh-a@example.invalid',password=secrets.token_urlsafe(24),displayName='Fresh synthetic A'))
        cookie = raw.split(';')[0]
        call = lambda path,body=None,method=None: req(path,body,method,cookie)
        common = dict(lessonId='demo-01',versionId='demo-01-v2',sentenceId='demo-01-v2-s06',clientOccurredAt=stamp)
        body = dict(common,eventId=str(uuid.uuid4()),text='Please put them behind the blue bench.',audioPlayed=True,answerExposed=False)
        attempt = call('/exercises/demo-01-v2-s06-dictation/attempts',body)
        require((call('/exercises/demo-01-v2-s06-dictation/attempts',body)==attempt), 'SecurityGuardError: fresh-install-rehearsal.py:365')
        quiz = call('/quiz?lessonId=demo-01&versionId=demo-01-v2')
        answers = {q['id']:q['options'][0]['id'] for q in quiz['questions']}
        call('/quiz/attempts',dict(eventId=str(uuid.uuid4()),lessonId='demo-01',versionId='demo-01-v2',answers=answers,clientOccurredAt=stamp))
        call('/writing/draft',dict(lessonId='demo-01',versionId='demo-01-v2',text='Please put a plant beside the bench.',rowVersion=0),'PUT')
        call('/writing/revisions',dict(eventId=str(uuid.uuid4()),lessonId='demo-01',versionId='demo-01-v2',text='Please put a plant beside the bench.',draftVersion=1,parentRevisionId=None))
        audio = (candidate/'.local/phase10f-r3/synthetic.webm').read_bytes()
        upload = call('/recordings',dict(common,eventId=str(uuid.uuid4()),createdAt=stamp,mimeType='audio/webm',durationMs=1000,audioBase64=base64.b64encode(audio).decode()))
        recording_id = run.sql(role,"SELECT id FROM personal_recording WHERE status='ready' LIMIT 1").decode().strip()
        media_url = '/recordings/' + recording_id + '/audio'
        with urllib.request.urlopen(urllib.request.Request(base+media_url,headers={'Cookie':cookie})) as response:
            require((response.read()==audio), 'SecurityGuardError: fresh-install-rehearsal.py:376')
        playback_event = str(uuid.uuid4())
        call('/recordings/' + recording_id + '/playbacks', dict(eventId=playback_event,
            lessonId='demo-01', versionId='demo-01-v2', sentenceId='demo-01-v2-s06',
            observedMs=1000, selfRating='replay_only'))
        call('/recordings/' + recording_id + '/ratings', dict(eventId=str(uuid.uuid4()),
            lessonId='demo-01', versionId='demo-01-v2', sentenceId='demo-01-v2-s06',
            playbackEventId=playback_event, selfRating='satisfied'))
        cards = call('/reviews/due')
        require((cards), 'SecurityGuardError: fresh-install-rehearsal.py:385')
        card=cards[0]
        call('/reviews/'+card['id']+'/answer')
        call('/reviews/'+card['id']+'/results',dict(eventId=str(uuid.uuid4()),lessonId=card['lessonId'],versionId=card['versionId'],sentenceId=card['sentenceId'],rowVersion=card['rowVersion'],rating='good',answerRevealed=True,clientOccurredAt=stamp))
        instance = call('/teaching/instances',dict(eventId=str(uuid.uuid4()),planId='plan-a',selectedTaskIds=[]))
        assessment = call('/teaching/assessments',dict(eventId=str(uuid.uuid4()),instanceId=instance['id'],taskId='plan-a-quiz'))
        call('/teaching/assessments/'+assessment['id']+'/submissions',dict(eventId=str(uuid.uuid4()),answers={q['id']:q['options'][0]['id'] for q in assessment['questions']}))
        report = call('/teaching/reports')
        require(({'contact','practice','immediate','retention','transfer'} <= report.keys()), 'SecurityGuardError: fresh-install-rehearsal.py:393')
        require((report['practice']['sampleSize'] > 0), 'SecurityGuardError: fresh-install-rehearsal.py:394')
        require((report['practice']['recordingObservations'] == 1), 'SecurityGuardError: fresh-install-rehearsal.py:395')
        # No real elapsed retention interval is claimed by this test.
        _, raw_b=run.request(base,'/auth/register',dict(email='fresh-b@example.invalid',password=secrets.token_urlsafe(24),displayName='Fresh synthetic B'))
        b_cookie=raw_b.split(';')[0]
        other=req('/teaching/reports',cookie=b_cookie)
        require((other['practice']['sampleSize']==0), 'SecurityGuardError: fresh-install-rehearsal.py:400')
        try:
            urllib.request.urlopen(urllib.request.Request(base+media_url,headers={'Cookie':b_cookie}))
            raise AssertionError('B can access A recording')
        except urllib.error.HTTPError as error:
            require((error.code in (403,404)), 'SecurityGuardError: fresh-install-rehearsal.py:405')
        run.sample(role,'http-live')
        result['http'] = dict(account=True,accountIsolation=True,dictationIdempotency=True,quiz=True,
            writing=True,syntheticRecording=True,recordingBytes=True,syntheticPlaybackAndSelfRating=True,review=True,teachingAssessment=True,
            fiveLayerReport=True,retention='not due; no manufactured score')
        return cookie,media_url


def readback(run,role,cookie,media_url):
    with run.service(role,'019.03',modern=True) as (base,env):
        for path in ('/auth/session','/quiz/history?lessonId=demo-01&versionId=demo-01-v2',
                     '/writing?lessonId=demo-01&versionId=demo-01-v2','/reviews/due?all=true','/teaching/reports'):
            run.request(base,path,cookie=cookie)
        with urllib.request.urlopen(urllib.request.Request(base+media_url,headers={'Cookie':cookie})) as response:
            digest=hashlib.sha256(response.read()).hexdigest()
        require((digest==run.sql(role,"SELECT sha256 FROM personal_recording WHERE status='ready' LIMIT 1").decode().strip()), 'SecurityGuardError: fresh-install-rehearsal.py:420')

if __name__ == '__main__':
    main()
