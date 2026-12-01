"""Build and verify a personal Beta candidate from committed Git inputs."""
import argparse
import json
import os
from pathlib import Path
import subprocess

from security import installer_manifest, manifest_sha, require, route_manifest, sha, runtime_check

ROOT = Path(__file__).resolve().parents[2]
SEAL = Path('.local/g3-candidate.json')
JAR = Path('apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar')
WEB = Path('apps/web/.next')
INPUTS = ('apps/api', 'apps/web', 'content', 'scripts/g3', 'scripts/r3-db-g2',
          'database/fresh-install', 'package.json', 'package-lock.json')


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args], text=True).strip()


def source_identity(root):
    require(not git(root, 'status', '--porcelain', '--untracked-files=all', '--', *INPUTS),
            'Commit the candidate inputs before building or installing')
    paths = git(root, 'ls-files', '--', *INPUTS).splitlines()
    return {'gitCommit': git(root, 'rev-parse', 'HEAD'), 'sourceFiles': len(paths),
            'sourceManifestSha256': manifest_sha({name: sha(root/name) for name in paths})}


def artifacts(root):
    return {'jarSha256': sha(root/JAR), 'webBuildId': (root/WEB/'BUILD_ID').read_text().strip(),
            'webRoutesManifestSha256': sha(root/WEB/'routes-manifest.json')}


def verify(root):
    path = root/SEAL
    seal = json.loads(path.read_text())
    require(seal == dict(source_identity(root), **artifacts(root)), 'Candidate source or build identity changed')
    return dict(seal, manifestSha256=sha(path))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--java', type=Path, required=True)
    parser.add_argument('--node', type=Path, required=True)
    parser.add_argument('--maven', default='mvn')
    parser.add_argument('--offline', action='store_true')
    args = parser.parse_args()
    root = ROOT
    start = source_identity(root)
    java, node = args.java.absolute(), args.node.absolute()
    runtime_check(java, node)
    env = dict(os.environ, JAVA_HOME=str(java.parent.parent), PATH=f'{java.parent}:{node.parent}:{os.environ["PATH"]}',
               API_PORT='51782', NEXT_TELEMETRY_DISABLED='1')
    npm = node.with_name('npm').resolve()
    offline = ['--offline'] if args.offline else []
    subprocess.run([str(node), str(npm), 'ci', *offline], cwd=root, env=env, check=True)
    subprocess.run([args.maven, *offline, '-f', 'apps/api/pom.xml', '-DskipTests', 'package'], cwd=root, env=env, check=True)
    subprocess.run([str(node), str(root/'node_modules/next/dist/bin/next'), 'build', '--webpack'],
                   cwd=root/'apps/web', env=env, check=True)
    require(start == source_identity(root), 'Git inputs changed during build')
    require('/api/v1/:path*' in (root/WEB/'routes-manifest.json').read_text()
            and 'http://127.0.0.1:51782/api/v1/:path*' in (root/WEB/'routes-manifest.json').read_text(),
            'Production Web must proxy to the G3 API port')
    seal = root/SEAL
    seal.parent.mkdir(exist_ok=True)
    seal.write_text(json.dumps(dict(start, **artifacts(root)), indent=2) + '\n')
    print(json.dumps(dict(verify(root), installerScriptManifestSha256=manifest_sha(installer_manifest(root)),
                          freshMigrationManifestSha256=manifest_sha(route_manifest(root, root))), indent=2))


if __name__ == '__main__':
    main()
