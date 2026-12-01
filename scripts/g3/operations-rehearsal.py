#!/usr/bin/env python3
"""Exercise prepared operations against the newly installed rehearsal only."""
from security import require
import argparse
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import time
import urllib.request
import uuid

spec=importlib.util.spec_from_file_location('operations',Path(__file__).with_name('personal-beta.py'))
ops=importlib.util.module_from_spec(spec)
spec.loader.exec_module(ops)


def main():
    os.umask(0o077)
    parser=argparse.ArgumentParser()
    parser.add_argument('--root',type=Path,required=True)
    args=parser.parse_args()
    require((args.root.resolve().is_relative_to(ops.ROOT/'.local/g3-s1')), 'SecurityGuardError: operations-rehearsal.py:23')
    config=json.loads((args.root/'operations.json').read_text())
    require((config['campaign'].startswith('northstar-g3-install-')), 'SecurityGuardError: operations-rehearsal.py:25')
    run=ops.open_run(config);role=config['role']
    result=dict(status='BLOCKED',formalInstallation='NOT_EXECUTED',configRoot=str(args.root.relative_to(ops.ROOT)))
    evidence=run.out
    print('Private evidence:',evidence,flush=True)
    try:
        run.start(role)
        result['start']=ops.launch(config)
        result['status']=ops.status(config)
        base='http://127.0.0.1:3100/api/v1'
        def request(path,body=None,cookie=None,method=None):
            headers={'Origin':'http://127.0.0.1:3100','Content-Type':'application/json','X-Northstar-Request':'local-workspace'}
            if cookie:headers['Cookie']=cookie
            req=urllib.request.Request(base+path,data=json.dumps(body).encode() if body is not None else None,headers=headers,method=method)
            with urllib.request.urlopen(req,timeout=20) as response:
                raw=response.read()
                return (json.loads(raw) if raw else {}),response.headers.get('Set-Cookie')
        email='operations-'+str(time.time_ns())+'@example.invalid'
        password=uuid.uuid4().hex+'-Synthetic-Only'
        account,cookie=request('/auth/register',dict(email=email,password=password,displayName='Operations synthetic'))
        cookie=cookie.split(';')[0]
        request('/writing/draft',dict(lessonId='demo-01',versionId='demo-01-v2',text='I can help beside the blue bench.',rowVersion=0),cookie,'PUT')
        event=str(uuid.uuid4())
        request('/writing/revisions',dict(eventId=event,lessonId='demo-01',versionId='demo-01-v2',text='I can help beside the blue bench.',draftVersion=1,parentRevisionId=None),cookie)
        run.sample(role,'operations-live')
        history=run.history(role,'operations-before')
        # Session last-seen timestamps are not mutated by read-only status calls.
        before=run.snapshot(role,'operations-before')
        result['stop']=ops.stop(config)
        result['stoppedStatus']=ops.status(config)
        result['restart']=ops.launch(config)
        user,_=request('/auth/session',cookie=cookie)
        require((user['id']==account['id']), 'SecurityGuardError: operations-rehearsal.py:57')
        writing,_=request('/writing?lessonId=demo-01&versionId=demo-01-v2',cookie=cookie)
        require(('I can help beside the blue bench.' in json.dumps(writing)), 'SecurityGuardError: operations-rehearsal.py:59')
        require((run.history(role,'operations-restarted')==history), 'SecurityGuardError: operations-rehearsal.py:60')
        run.compare(before,run.snapshot(role,'operations-restarted'),'operations-restart-exact',False)
        result['dataAfterStartStop']='PASS'
        result['logs']=dict(files=[p.name for p in (args.root/'logs').glob('*.log')],rotation='10MiB x 4 per service')
        result['backup']=ops.backup(config)
        result['restore']=ops.restore(config,Path(result['backup']['folder']))
        restored=result['restore']['role']
        restored_run=ops.open_run(config)
        restored_run.identities={key:dict(value) for key,value in result['restore']['identities'].items()}
        restored_run.credentials={}
        for r,ident in restored_run.identities.items():
            restored_run.credentials[r]=json.loads((args.root/r/'credentials.json').read_text())
            ident['password']=restored_run.credentials[r]['root']
        restored_run.start(restored)
        try:
            run.compare(before,restored_run.snapshot(restored,'ops-restored'),'operations-restore-exact',False)
            require((restored_run.history(restored,'ops-restored')==history), 'SecurityGuardError: operations-rehearsal.py:74')
            result['restoreExact']='PASS'
        finally:
            restored_run.compose(restored,'stop','mysql')
        restored_config=json.loads((Path(result['restore']['operationsRoot'])/'operations.json').read_text())
        ops.launch(restored_config)
        try:
            user,restored_cookie=request('/auth/login',dict(email=email,password=password))
            require((user['id']==account['id']), 'SecurityGuardError: operations-rehearsal.py:82')
            restored_writing,_=request('/writing?lessonId=demo-01&versionId=demo-01-v2',cookie=restored_cookie.split(';')[0])
            require(('I can help beside the blue bench.' in json.dumps(restored_writing)), 'SecurityGuardError: operations-rehearsal.py:84')
            result['restoredOperationsHttp']='PASS'
        finally:
            ops.stop(restored_config)
        result['status']='PASS'
    finally:
        ops.stop(config)
        result['privateEvidence']=str(evidence.relative_to(ops.ROOT))
        ops.save(evidence/'RESULT.json',result)
        ops.save(ops.ROOT/'docs/release/g3/operations-result.json',result)
        print(json.dumps(result,indent=2),flush=True)

if __name__=='__main__':main()
