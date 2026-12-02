#!/usr/bin/env python3
"""Probe production guard functions in subprocesses; actual Docker identity is read-only."""
import argparse
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import time
from types import SimpleNamespace
ROOT=Path(__file__).resolve().parents[3];sys.path.insert(0,str(ROOT/'scripts/g3'))
import security
spec=importlib.util.spec_from_file_location('ops',ROOT/'scripts/g3/personal-beta.py');ops=importlib.util.module_from_spec(spec);spec.loader.exec_module(ops)

def state():
    command=['docker','ps','-a','--no-trunc','--format','{{.ID}} {{.State}}']
    result=subprocess.run(command,capture_output=True);security.require(result.returncode==0,'TestError: Docker unavailable')
    volumes=subprocess.check_output(['docker','volume','ls','-q'])
    return hashlib.sha256(result.stdout+volumes).hexdigest()

def worker(case,base,root):
    config=json.loads((root/'operations.json').read_text());run=ops.open_run(config);role=config['role']
    before=state();target=base/'never-created';expected='SecurityGuardError';commands=[]
    if case=='jar':
        config['candidateIdentity']['jarSha256']='0'*64
        action=lambda:ops.launch(config)
    elif case=='migration':
        clone=base/'state';clone.mkdir();(clone/role).mkdir()
        for name in ('credentials.json','mysql.env'): (clone/role/name).write_bytes((root/role/name).read_bytes())
        (clone/'fresh-route').mkdir();(clone/'fresh-route/V000.sql').write_text('CORRUPTED')
        (clone/'fresh-route-manifest.json').write_text(json.dumps({'V000.sql':'0'*64}))
        config['state']=str(clone);config['controlRoot']=str(clone)
        action=lambda:ops.launch(config)
    elif case=='manifest':
        folder=base/'bad-candidate/docs/qa/phase10f';folder.mkdir(parents=True)
        (folder/'R3_REL_G2_FROZEN_CANDIDATE_MANIFEST.json').write_text('{}')
        action=lambda:ops.g3.candidate_identity(base/'bad-candidate')
    elif case=='docker_label':
        run.label='wrong-label';action=lambda:security.ownership(run,role)
    elif case=='volume_identity':
        run.identities[role]['volume']='wrong-volume';action=lambda:security.ownership(run,role)
    elif case=='container_id':
        run.identities[role]['container']=run.identities[role]['name'];action=lambda:security.ownership(run,role)
    elif case=='existing_volume':
        action=lambda:security.resource_names_free('northstar-g3-s1-unused-test',run.identities[role]['volume'])
    elif case=='disk':
        # Deterministic resource exhaustion injection; the real disk is never filled.
        security.shutil.disk_usage=lambda _:SimpleNamespace(free=0)
        action=lambda:security.disk_check(ROOT,Path(config['candidate']))
    elif case=='candidate_path':
        action=lambda:security.safe_file(ROOT,'../outside')
    elif case=='missing_java':
        action=lambda:security.runtime_check(base/'missing-java',Path(ops.NODE))
    elif case=='backup':
        folder=base/'backup';folder.mkdir();(folder/'data.sql').write_text('damaged')
        (folder/'SHA256.json').write_text(json.dumps({'data.sql':'0'*64}))
        action=lambda:ops.restore(config,folder)
    elif case=='restore_digest':
        action=lambda:ops.verify_restored_data({'book':'damaged'},{'book':'expected'})
    elif case=='pid':
        action=lambda:ops.process_alive(dict(pid=os.getpid(),marker='unrelated-service.log'))
    else:raise RuntimeError(case)
    real_run=subprocess.run
    def tracked(command,*args,**kwargs):
        commands.append(command)
        return real_run(command,*args,**kwargs)
    subprocess.run=tracked
    try:action()
    except security.SecurityGuardError as error:
        after=state()
        security.require(before==after,'TestError: Docker resources changed')
        security.require(not target.exists(),'TestError: unauthorized target')
        security.require(not any(c[0]=='docker' and (('compose' in c) or ('exec' in c)) for c in commands),'TestError: mutation boundary crossed')
        print(json.dumps(dict(case=case,expectedRejection=True,errorType=type(error).__name__,actualError=str(error),resourceBefore=before,resourceAfter=after,unauthorizedSideEffect=False,faultInjection='disk free bytes only' if case=='disk' else None)))
        raise SystemExit(23)
    raise RuntimeError('TestError: unsafe acceptance '+case)

def main():
    os.umask(0o077)
    p=argparse.ArgumentParser();p.add_argument('--worker');p.add_argument('--base',type=Path);p.add_argument('--root',type=Path,required=True);args=p.parse_args()
    security.require(args.root.resolve().is_relative_to(ROOT/'.local/g3-s1'),'TestScopeError: synthetic root only')
    if args.worker:worker(args.worker,args.base,args.root);return
    out=ROOT/'docs/release/g3/security-hardening/guard-results.json'
    private=ROOT/'.local/g3-s1'/('guards-'+str(time.time_ns()));private.mkdir()
    results=[]
    for mode,flags,opt in [('normal',[],None),('-O',['-O'],None),('-OO',['-OO'],None),('PYTHONOPTIMIZE=1',[],'1'),('PYTHONOPTIMIZE=2',[],'2')]:
        for case in ('jar','migration','manifest','docker_label','volume_identity','container_id','existing_volume','disk','candidate_path','missing_java','backup','restore_digest','pid'):
            base=private/(mode.replace('=','-')+'-'+case);base.mkdir()
            cmd=[sys.executable,*flags,str(Path(__file__)), '--worker',case,'--base',str(base),'--root',str(args.root)]
            env=dict(os.environ);env.pop('PYTHONOPTIMIZE',None)
            if opt:env['PYTHONOPTIMIZE']=opt
            result=subprocess.run(cmd,env=env,capture_output=True,text=True)
            (base/'stdout.log').write_text(result.stdout);(base/'stderr.log').write_text(result.stderr)
            security.require(result.returncode==23,'TestError: '+mode+' '+case+' rc='+str(result.returncode)+' '+result.stderr[-1500:])
            entry=json.loads(result.stdout);entry.update(mode=mode,exitCode=result.returncode,command=cmd,environmentOptimization=opt);results.append(entry)
    out.write_text(json.dumps(dict(status='PASS',tests=len(results),results=results),indent=2))
    print(json.dumps(dict(status='PASS',tests=len(results),privateEvidence=str(private))))
if __name__=='__main__':main()
