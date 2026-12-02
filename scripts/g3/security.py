"""G3-S1 explicit fail-closed guards; no human signatures are generated here."""
import hashlib
import ipaddress
import json
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
from datetime import datetime, timezone

class SecurityGuardError(RuntimeError):
    pass

def require(condition, message):
    if not condition:
        raise SecurityGuardError(message)

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def safe_file(root, name):
    path = (root / name).resolve()
    require(path.is_relative_to(root.resolve()) and path.is_file(), 'PathIdentityError: invalid manifest path')
    return path

def file_manifest(directory):
    return {str(p.relative_to(directory)): sha(p) for p in sorted(directory.rglob('*')) if p.is_file()}

def installer_manifest(root):
    paths = [*sorted((root/'scripts/g3').glob('*.py')), *sorted((root/'scripts/g3').glob('*.java')),
             *sorted((root/'scripts/g3').glob('*.command')), root/'scripts/r3-db-g2/verify.py',
             root/'scripts/r3-db-g2/permissions.py', root/'database/fresh-install/V000__project_identity.sql']
    return {str(p.relative_to(root)): sha(p) for p in paths}

def manifest_sha(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(',', ':')).encode()).hexdigest()

def route_sources(root, candidate):
    legacy = candidate/'database/r3-g2/teaching'
    migrations = legacy if legacy.is_dir() else candidate/'apps/api/src/main/resources/db/migration'
    return [root/'database/fresh-install/V000__project_identity.sql', *sorted(migrations.glob('V*.sql'))]


def route_manifest(root, candidate):
    sources = route_sources(root, candidate)
    require(len(sources) == 71, 'MigrationIntegrityError: expected 71 migrations')
    return {p.name: sha(p) for p in sources}

def approval(path, expected, rehearsal=False):
    require(path is not None and path.is_file(), 'ApprovalError: approval record required')
    record = json.loads(path.read_text())
    for key in ('approval_id', 'approved_by', 'approval_time', 'approval_scope', 'expires_at'):
        require(isinstance(record.get(key), str) and record[key].strip() not in ('', 'pending', 'unsigned'), 'ApprovalError: missing '+key)
    require(record.get('status') == 'APPROVED', 'ApprovalError: inactive or revoked')
    now = datetime.now(timezone.utc)
    require(datetime.fromisoformat(record['approval_time']) <= now < datetime.fromisoformat(record['expires_at']), 'ApprovalError: expired or future approval')
    require(record.get('human_confirmation') == 'APPROVE '+record['approval_id']+' '+expected['installer_script_manifest_sha'], 'ApprovalError: explicit human confirmation required')
    require(record.get('synthetic_fixture', False) is rehearsal, 'ApprovalError: synthetic fixture cannot authorize formal resources')
    require(record.get('allowed_actions') == ['install', 'initialize_content'], 'ApprovalError: exact action scope required')
    for key, value in expected.items():
        require(record.get(key) == value, 'ApprovalError: binding mismatch '+key)
    return record

def content_signoff(path, candidate, rehearsal=False):
    require(path is not None and path.is_file(), 'ContentSignoffError: human review required')
    record = json.loads(path.read_text())
    require(record.get('status') == 'APPROVED' and bool(record.get('reviewed_by')) and bool(record.get('review_time')), 'ContentSignoffError: unsigned review')
    require(record.get('synthetic_fixture', False) is rehearsal, 'ContentSignoffError: synthetic review cannot release content')
    require(record.get('content_manifest') == file_manifest(candidate/'content'), 'ContentSignoffError: content hash mismatch')
    for key in ('text_correct', 'text_audio_match', 'questions_answers_correct', 'text_rights_confirmed', 'audio_rights_confirmed', 'personal_beta_allowed'):
        require(record.get(key) is True, 'ContentSignoffError: '+key)
    require(record.get('audio_segments_reviewed') == list(range(1, 11)), 'ContentSignoffError: ten audio reviews required')
    require(bool(record.get('text_rights_proof')) and bool(record.get('audio_rights_proof')) and bool(record.get('rights_scope')), 'ContentSignoffError: usage rights evidence required')
    return record

def available_subnet():
    ids = subprocess.check_output(['docker', 'network', 'ls', '-q'], text=True).split()
    networks = json.loads(subprocess.check_output(['docker', 'network', 'inspect', *ids]))
    occupied = [ipaddress.ip_network(config['Subnet'], strict=False)
                for network in networks for config in network['IPAM'].get('Config') or []
                if config.get('Subnet')]
    # The personal installer runs on macOS. netstat abbreviates e.g. 10.20/16.
    routes = subprocess.check_output(['netstat', '-rn', '-f', 'inet'], text=True)
    for line in routes.splitlines():
        fields = line.split()
        if not fields or not fields[0][0].isdigit():
            continue
        address, _, prefix = fields[0].partition('/')
        parts = address.split('.')
        full = '.'.join(parts + ['0'] * (4 - len(parts)))
        route = ipaddress.ip_network(full + '/' + (prefix or str(8 * len(parts))), strict=False)
        # Broad VPN default routes also cover public space and do not identify a private LAN.
        if route.subnet_of(ipaddress.ip_network('10.0.0.0/8')):
            occupied.append(route)
    for subnet in ipaddress.ip_network('10.231.0.0/16').subnets(new_prefix=28):
        if all(not subnet.overlaps(other) for other in occupied if other.version == 4):
            return str(subnet)
    raise SecurityGuardError('NetworkConflictError: no available project subnet')


def resource_names_free(project, volume, resume_empty=False):
    checks = [(['docker','ps','-aq','--filter','label=com.docker.compose.project='+project], 'Compose project'),
              (['docker','ps','-aq','--filter','name=^/'+project+'$'], 'container'),
              (['docker','volume','ls','-q','--filter','name=^'+volume+'$'], 'volume')]
    if resume_empty:
        checks[-1] = (['docker','ps','-aq','--filter','volume='+volume], 'volume attachment')
    for command, label in checks:
        result = subprocess.run(command, capture_output=True, text=True)
        require(result.returncode == 0, 'DockerError: cannot inspect '+label)
        require(not result.stdout.strip(), 'ResourceConflictError: existing '+label)

def ownership(run, role):
    ident = run.identities[role]
    raw = json.loads(subprocess.check_output(['docker','inspect',ident['container']]))[0]
    require(raw['Id'] == ident['container'], 'ResourceIdentityError: container ID')
    require(raw['Name'] == '/'+ident['name'], 'ResourceIdentityError: container name')
    labels = raw['Config'].get('Labels') or {}
    require(labels.get('local.northstar.campaign') == run.label and labels.get('com.docker.compose.project') == ident['name'], 'ResourceIdentityError: Docker labels')
    require(any(m.get('Name') == ident['volume'] and m['Destination'] == '/var/lib/mysql' for m in raw['Mounts']), 'ResourceIdentityError: volume mount')
    volume = json.loads(subprocess.check_output(['docker','volume','inspect',ident['volume']]))[0]
    require((volume.get('Labels') or {}).get('local.northstar.campaign') == run.label, 'ResourceIdentityError: volume label')
    expected = json.loads(subprocess.check_output(['docker','image','inspect',run.image]))[0]['Id']
    require(raw['Image'] == expected, 'ResourceIdentityError: MySQL image')

def runtime_check(java, node):
    for path in (java, node, Path(node).with_name('npm')):
        require(Path(path).is_file() and os.access(path, os.X_OK), 'RuntimeError: missing executable '+str(path))
    result = subprocess.run([str(java), '-XshowSettings:properties', '-version'], capture_output=True, text=True)
    require(result.returncode == 0 and re.search(r'java.version = 21[.\s]', result.stderr), 'RuntimeError: Java21 required')
    require(('os.arch = aarch64' if platform.machine() == 'arm64' else 'os.arch = amd64') in result.stderr, 'RuntimeError: Java architecture mismatch')
    result = subprocess.run([str(node), '--version'], capture_output=True, text=True)
    require(result.returncode == 0 and result.stdout.startswith('v22.'), 'RuntimeError: Node22 required')
    npm = subprocess.run([str(node), str(Path(node).with_name('npm').resolve()), '--version'], capture_output=True, text=True)
    require(npm.returncode == 0 and npm.stdout.startswith('10.'), 'RuntimeError: npm10 required')

def disk_check(root, candidate):
    size = sum(p.stat().st_size for relative in ('apps/web/.next', 'node_modules', 'apps/web/public') for p in (candidate/relative).rglob('*') if p.is_file() and not p.is_symlink())
    # Installed artifacts, 2 database volumes, dump/archives, and log/OS headroom.
    required = size*2 + 3*2*1024**3 + 4*1024**3
    require(shutil.disk_usage(root).free >= required, 'DiskSpaceError: installation/backup/restore peak budget')
    result = subprocess.run(['docker','info','--format','{{.MemTotal}}'], capture_output=True, text=True)
    require(result.returncode == 0 and int(result.stdout) >= 3*1024**3, 'MemoryError: Docker needs 3GiB including restore headroom')
    return {'artifactBytes':size, 'requiredFreeBytes':required, 'actualFreeBytes':shutil.disk_usage(root).free, 'dockerMemoryBytes':int(result.stdout)}
