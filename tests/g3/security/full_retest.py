#!/usr/bin/env python3
"""Exercise frozen products, role denial, synthetic teaching and independent restore."""
import argparse
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import zipfile
ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'scripts/g3'))
from security import require
spec=importlib.util.spec_from_file_location('ops',ROOT/'scripts/g3/personal-beta.py');ops=importlib.util.module_from_spec(spec);spec.loader.exec_module(ops)
from database_checks import check

def main():
    os.umask(0o077)
    parser=argparse.ArgumentParser();parser.add_argument('--root',type=Path,required=True);args=parser.parse_args();args.root=args.root.resolve()
    require(args.root.resolve().is_relative_to(ROOT/'.local/g3-s1'), 'TestScopeError: G3-S1 sandbox only')
    config=json.loads((args.root/'operations.json').read_text());run=ops.open_run(config);role=config['role']
    result={'status':'BLOCKED','candidate':config['candidateIdentity']}
    destination=ROOT/'docs/release/g3/security-hardening';destination.mkdir(parents=True,exist_ok=True)
    try:
        run.start(role)
        history=run.history(role,'initialized');require(len(history.splitlines())==71 and all(line.endswith(b'\t1') for line in history.splitlines()),'HistoryError: expected 71 successful migrations')
        before=run.snapshot(role,'before-repeat');run.migrate(role)
        require(run.history(role,'repeated')==history,'HistoryError: repeated migration changed history')
        run.compare(before,run.snapshot(role,'after-repeat'),'repeat-no-effects',False)
        (destination/'migration-history.tsv').write_bytes(history)
        (destination/'migration-sha256.json').write_text((args.root/'fresh-route-manifest.json').read_text())
        result['migrations']={'status':'PASS','count':71,'repeat':'NO_CHANGE','tables':len(before)+1}
        indexes=run.sql(role,"SELECT INDEX_NAME,GROUP_CONCAT(COLUMN_NAME ORDER BY SEQ_IN_INDEX) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND INDEX_NAME IN ('idx_attempt_owner_exercise','idx_attempt_owner_report','idx_context_purpose_baseline') GROUP BY INDEX_NAME ORDER BY INDEX_NAME").decode()
        require(len(indexes.splitlines())==3,'IndexError: V019 indexes missing');result['v019Indexes']=indexes.splitlines()
        result['sourceCredentials']=check(run,role)
        # Frozen G2 synthetic bundles provide plans; they never become formal course signoff.
        run.args.fixtures='/Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish/.local/phase10f-r3/r3-browser-44089000-bundles'
        with zipfile.ZipFile(run.args.predecessor) as archive:
            for name in archive.namelist():
                if name.startswith('BOOT-INF/classes/'):archive.extract(name,run.runtime)
        run.publish(role)
        candidate=Path('/Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish')
        with run.service(role,'019.03',modern=True) as (_,env):
            require(env['DB_PASSWORD']==run.credentials[role]['app'] and env['DB_MIGRATION_PASSWORD']==run.credentials[role]['app'], 'RuntimeCredentialError: app connection required')
            require('DB_IMPORT_PASSWORD' not in env and not any(run.credentials[role][key] in env.values() for key in ('root','migrator','importer')), 'RuntimeCredentialError: privileged credential leaked to application')
        result['runtimeAppOnly']=True
        cookie,url=ops.fresh.learning(run,role,candidate,result)
        ops.fresh.readback(run,role,cookie,url)
        run.integrity(role,'full-integrity');result['foreignKeys']=json.loads((run.out/'full-integrity-integrity.json').read_text())
        result['jar']='PASS';result['status']='PASS'
    finally:
        run.compose(role,'stop','mysql')
        result['privateEvidence']=str(run.out)
        (destination/'full-http-results.json').write_text(json.dumps(result,indent=2))
    result=subprocess.run([sys.executable,str(ROOT/'scripts/g3/operations-rehearsal.py'),'--root',str(args.root)],capture_output=True,text=True)
    (args.root/'operations-retest.stdout.log').write_text(result.stdout);(args.root/'operations-retest.stderr.log').write_text(result.stderr)
    require(result.returncode==0,'OperationsError: inspect private operations-retest logs')
    operations=json.loads((ROOT/'docs/release/g3/operations-result.json').read_text())
    restored_config=json.loads((Path(operations['restore']['operationsRoot'])/'operations.json').read_text())
    restored=ops.open_run(restored_config);restored_role=restored_config['role'];restored.start(restored_role)
    try:
        results=check(restored,restored_role)
        require(restored.identities[restored_role]['uuid']!=run.identities[role]['uuid'], 'RestoreIdentityError: UUID must differ')
        require(not set(restored.credentials[restored_role].values()) & set(run.credentials[role].values()), 'RestoreCredentialError: source credentials must not overwrite new instance')
        results['newInstanceCredentialsPreserved']=True
        results['distinctServerUuid']=True
        (destination/'restored-role-results.json').write_text(json.dumps(results,indent=2))
    finally:restored.compose(restored_role,'stop','mysql')
    (destination/'operations-retest-results.json').write_text(json.dumps(operations,indent=2))
    print(json.dumps({'status':'PASS','http':'PASS','operations':'PASS','restoredRoles':'PASS'}))
if __name__=='__main__':main()
