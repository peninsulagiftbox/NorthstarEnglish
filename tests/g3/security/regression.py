#!/usr/bin/env python3
"""Synthetic fixtures only. Never issues approvals for personal targets."""
import argparse
import copy
from datetime import datetime, timezone, timedelta
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import time

ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'scripts/g3'))
import security
spec=importlib.util.spec_from_file_location('ops',ROOT/'scripts/g3/personal-beta.py')
ops=importlib.util.module_from_spec(spec);spec.loader.exec_module(ops)
CANDIDATE=Path('/Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish')
JAVA=Path('/Users/wangshiqi/Project/NorthstarEnglish/.local/jdk21/jdk-21.0.12.1+1/Contents/Home/bin/java')

def fixture(target,campaign):
    security.require(target.resolve().is_relative_to(ROOT/'.local/g3-s1'), 'FixtureError: synthetic resources only')
    identity=ops.g3.candidate_identity(CANDIDATE)
    expected=dict(candidate_manifest_sha=identity['manifestSha256'],jar_sha=identity['jarSha256'],web_build_id=identity['webBuildId'],
        fresh_migration_manifest_sha=security.manifest_sha(security.route_manifest(ROOT,CANDIDATE)),
        installer_script_manifest_sha=security.manifest_sha(security.installer_manifest(ROOT)),docker_project=campaign+'-source',
        container=campaign+'-source',volume=campaign+'-source-data',database='northstar_english',ports={'web':3100,'api':51782,'mysql':53308},
        target_directory=str(target.resolve()),media_directory=str(target.resolve()/'source/media'),recording_directory=str(target.resolve()/'source/recordings'),approval_scope='fresh_install_with_reviewed_demo')
    now=datetime.now(timezone.utc)
    record=dict(expected,approval_id='SYNTHETIC-TEST-ONLY',approved_by='SYNTHETIC-NOT-A-HUMAN',approval_time=(now-timedelta(minutes=1)).isoformat(),
        expires_at=(now+timedelta(hours=4)).isoformat(),status='APPROVED',synthetic_fixture=True,allowed_actions=['install','initialize_content'])
    record['human_confirmation']='APPROVE '+record['approval_id']+' '+expected['installer_script_manifest_sha']
    review=dict(status='APPROVED',reviewed_by='SYNTHETIC-NOT-HUMAN-REVIEW',review_time=now.isoformat(),synthetic_fixture=True,
        content_manifest=security.file_manifest(CANDIDATE/'content'),text_correct=True,text_audio_match=True,questions_answers_correct=True,
        text_rights_confirmed=True,audio_rights_confirmed=True,personal_beta_allowed=True,audio_segments_reviewed=list(range(1,11)),
        text_rights_proof='SYNTHETIC-TEST-NOT-A-LICENSE',audio_rights_proof='SYNTHETIC-TEST-NOT-A-LICENSE',rights_scope='isolated synthetic test only')
    return expected,record,review

def worker(case,base):
    target=base/'target';campaign='northstar-g3-install-s1-negative'
    expected,record,review=fixture(target,campaign)
    ap=base/'approval.json';cp=base/'review.json'
    expected_error='ApprovalError'
    if case=='missing_approval': ap=None
    elif case=='blank_approval': record={}
    elif case=='cli_only': ap=None
    elif case.startswith('wrong_'): record[case[6:]]='WRONG'
    elif case=='revoked': record['status']='REVOKED'
    elif case=='expired': record['expires_at']='2000-01-01T00:00:00+00:00'
    elif case=='missing_review': cp=None;expected_error='ContentSignoffError'
    elif case=='content_hash': review['content_manifest']={};expected_error='ContentSignoffError'
    elif case=='audio_rights': review['audio_rights_confirmed']=False;expected_error='ContentSignoffError'
    elif case=='audio_review': review['audio_segments_reviewed']=[1];expected_error='ContentSignoffError'
    elif case=='formal_fixture': expected_error='ApprovalError'
    elif case=='existing_target': target.mkdir(); expected_error='TargetExistsError'
    elif case=='illegal_target': target=ROOT/'.local/outside-g3-s1';expected_error='PathIdentityError'
    elif case=='missing_java': expected_error='RuntimeError'
    if ap: ap.write_text(json.dumps(record))
    if cp: cp.write_text(json.dumps(review))
    # Detect any attempted resource creation before a rejection, with an exact subprocess ledger.
    ledger=[]
    real_run=ops.subprocess.run
    def tracked(command,*args,**kwargs):
        ledger.append(command)
        return real_run(command,*args,**kwargs)
    ops.subprocess.run=tracked
    args=argparse.Namespace(root=target,rehearsal=True,candidate=CANDIDATE,approval_record=ap,content_signoff=cp,
        execute_approved_install=True,initialize_reviewed_demo=True,java=base/'missing-java' if case=='missing_java' else JAVA,test_campaign=campaign)
    before=target.exists()
    try:
        if case=='formal_fixture': security.approval(ap,expected,False)
        else: ops.install(args)
    except security.SecurityGuardError as error:
        security.require(expected_error in str(error), 'TestError: unexpected error '+str(error))
        security.require(target.exists()==before, 'TestError: unauthorized directory side effect')
        security.require(not any(c[0]=='docker' for c in ledger), 'TestError: Docker boundary crossed before rejection')
        print(json.dumps(dict(case=case,expectedRejection=expected_error,errorType=type(error).__name__,actualError=str(error),resourceBefore=before,resourceAfter=target.exists(),unauthorizedSideEffect=False)))
        raise SystemExit(23)
    raise RuntimeError('TestError: unsafe acceptance '+case)

def main():
    os.umask(0o077)
    parser=argparse.ArgumentParser();parser.add_argument('--worker');parser.add_argument('--base',type=Path);parser.add_argument('--output',type=Path);parser.add_argument('--make-fixture',type=Path);parser.add_argument('--campaign')
    args=parser.parse_args()
    if args.worker: worker(args.worker,args.base);return
    if args.make_fixture:
        _,record,review=fixture(args.make_fixture,args.campaign)
        destination=args.make_fixture.parent;destination.mkdir(parents=True,exist_ok=True)
        (destination/'approval.json').write_text(json.dumps(record));(destination/'review.json').write_text(json.dumps(review));return
    destination=args.output or ROOT/'docs/release/g3/security-hardening/negative-results.json'
    private=ROOT/'.local/g3-s1'/('negative-'+str(time.time_ns()));private.mkdir(parents=True)
    cases=['missing_approval','blank_approval','cli_only','wrong_candidate_manifest_sha','wrong_jar_sha','wrong_installer_script_manifest_sha',
        'wrong_fresh_migration_manifest_sha','wrong_volume','wrong_target_directory','revoked','expired','missing_review','content_hash','audio_rights','audio_review','formal_fixture','existing_target','illegal_target','missing_java']
    results=[]
    for mode,flags,opt in [('normal',[],None),('-O',['-O'],None),('-OO',['-OO'],None),('PYTHONOPTIMIZE=1',[],'1'),('PYTHONOPTIMIZE=2',[],'2')]:
        for case in cases:
            base=private/(mode.replace('=','-')+'-'+case);base.mkdir()
            command=[sys.executable,*flags,str(Path(__file__)), '--worker',case,'--base',str(base)]
            env=dict(os.environ);env.pop('PYTHONOPTIMIZE',None)
            if opt:env['PYTHONOPTIMIZE']=opt
            result=subprocess.run(command,capture_output=True,text=True,env=env)
            (base/'stdout.log').write_text(result.stdout);(base/'stderr.log').write_text(result.stderr)
            security.require(result.returncode==23,'TestError: '+mode+' '+case+' rc='+str(result.returncode)+' '+result.stderr[-1000:])
            entry=json.loads(result.stdout);entry.update(mode=mode,exitCode=result.returncode,command=command,environmentOptimization=opt)
            results.append(entry)
    destination.parent.mkdir(parents=True,exist_ok=True);destination.write_text(json.dumps(dict(status='PASS',tests=len(results),results=results),indent=2))
    print(json.dumps(dict(status='PASS',tests=len(results),privateEvidence=str(private))))

if __name__=='__main__': main()
