#!/usr/bin/env python3
"""Frozen production Web/JAR smoke against one newly created synthetic DB."""
from security import require
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import time
import urllib.request

import rehearse as g3


def main():
    require(False, 'LegacyRouteError: retired G3 legacy route; use G3-S1 personal-beta.py with synthetic fixture or human approvals')
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--candidate', type=Path, required=True)
    args = parser.parse_args()
    identity = g3.candidate_identity(args.candidate)
    run = g3.runtime(args.candidate)
    result = dict(status='BLOCKED', candidate=identity, scope='synthetic Chrome; not Safari/hardware')
    web = None
    command = None
    print('Private browser evidence:', run.out, flush=True)
    try:
        import socket
        with socket.socket() as sock:
            sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            sock.bind(('127.0.0.1', 51782))
        role = run.prepare('browser')
        run.sql(role, 'SET GLOBAL innodb_buffer_pool_size=536870912')
        run.migrate(role)
        run.seed(role, '019.03')
        g3.grant(run, role)
        original_env = run.env_for
        run.env_for = lambda role, route='teaching': dict(original_env(role, route), API_PORT='51782')
        directory = run.state / 'web'
        directory.mkdir()
        shutil.copytree(args.candidate / 'apps/web/.next', directory / '.next')
        for name in ('package.json', 'next.config.ts'):
            shutil.copy2(args.candidate / 'apps/web' / name, directory / name)
        (directory / 'node_modules').symlink_to(args.candidate / 'node_modules', target_is_directory=True)
        cli = next(p.parent / 'playwright-cli.js' for p in (Path.home() / '.npm/_npx').glob(
            '*/node_modules/@playwright/cli/package.json') if json.loads(p.read_text()).get('version') == '0.1.22')
        command = ['node', str(cli), '--session=' + run.label]
        with run.service(role, '019.03', modern=True) as (base, env):
            log = (run.out / 'web.log').open('wb')
            web = subprocess.Popen(['node', str(args.candidate / 'node_modules/next/dist/bin/next'),
                                    'start', '--hostname', '127.0.0.1', '--port', '3196'],
                                   cwd=directory, env=env, stdout=log, stderr=subprocess.STDOUT)
            for _ in range(120):
                require((web.poll() is None), 'Web exited')
                try:
                    with urllib.request.urlopen('http://127.0.0.1:3196/api/v1/health', timeout=2) as response:
                        require((json.load(response)['migrationVersion'] == '019.03'), 'SecurityGuardError: browser-smoke.py:54')
                    break
                except OSError:
                    time.sleep(.3)
            else:
                raise RuntimeError('Web readiness timeout')
            run.cmd('chrome-open', command + ['open', 'http://127.0.0.1:3196/login'], env=env, cwd=g3.ROOT)
            run.cmd('chrome-snapshot', command + ['snapshot'], env=env, cwd=g3.ROOT)
            code = """async page => {
              await page.getByRole('button', {name:'注册新账户'}).click();
              await page.getByLabel('怎么称呼你').fill('G3 synthetic browser');
              await page.getByLabel('邮箱', {exact:true}).fill('g3-browser@example.invalid');
              await page.getByLabel('密码').fill('Synthetic-G3-Local-Only-2026');
              await page.getByRole('button', {name:'创建账户'}).click();
              await page.waitForURL('**/dashboard');
              await page.goto('http://127.0.0.1:3196/courses');
              await page.getByText('The Neighborhood Garden', {exact:true}).first().waitFor();
              await page.reload();
              await page.getByText('The Neighborhood Garden', {exact:true}).first().waitFor();
              const health = await page.request.get('http://127.0.0.1:3196/api/v1/health');
              if (health.status() !== 200) throw new Error('health');
              const session = await page.request.get('http://127.0.0.1:3196/api/v1/auth/session');
              if (session.status() !== 200) throw new Error('session');
              await page.screenshot({path:'output/playwright/g3/chrome-courses.png', fullPage:true});
              await page.context().setOffline(true);
              const offline = await page.evaluate(async () => {try {await fetch('/api/v1/health');return false;}catch{return true;}});
              await page.context().setOffline(false);
              const restored = await page.request.get('http://127.0.0.1:3196/api/v1/health');
              if (!offline || restored.status() !== 200) throw new Error('network recovery');
              const logout = await page.request.post('http://127.0.0.1:3196/api/v1/auth/logout', {headers:{'Content-Type':'application/json','X-Northstar-Request':'local-workspace','Origin':'http://127.0.0.1:3196'}});
              if (logout.status() !== 200) throw new Error('logout');
              const expired = await page.request.get('http://127.0.0.1:3196/api/v1/auth/session');
              if (expired.status() !== 401) throw new Error('logout session');
              return {passed:true,register:true,catalog:true,refresh:true,offlineRecovery:true,logout401:true};
            }"""
            response = run.cmd('chrome-flow', command + ['run-code', code], env=env, cwd=g3.ROOT)
            raw = response.stdout.decode()
            require(('### Error' not in raw), raw[-1200:])
            checks = json.loads(raw.split('### Result\n')[1].split('\n###')[0])
            require((checks['passed'] is True), checks)
            result.update(status='PASS', checks=checks,
                          screenshot='output/playwright/g3/chrome-courses.png',
                          ports=dict(web=3196, api=51782, mysql=run.identities[role]['port']))
    finally:
        if command:
            run.cmd('chrome-close', command + ['close'], expected=(0, 1), env=run.env, cwd=g3.ROOT)
        if web:
            web.terminate()
            web.wait(timeout=20)
        for target in run.identities.values():
            run.docker('stop', target['container'])
        result['privateEvidence'] = str(run.out.relative_to(g3.ROOT))
        g3.db.save(g3.ROOT / 'docs/release/g3/browser-result.json', result)
        print(json.dumps(result, ensure_ascii=False, indent=2), flush=True)


if __name__ == '__main__':
    main()
