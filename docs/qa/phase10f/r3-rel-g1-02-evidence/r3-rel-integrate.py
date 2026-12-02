from pathlib import Path
import json,shutil,hashlib,subprocess
r=Path('/Users/wangshiqi/Project/NorthstarEnglish');p=r/'output/handoff/r3-perf-to-r3-rel/20261115-g1-02';t=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');e=r/'docs/qa/phase10f/r3-rel-g1-02-evidence';m=json.loads((p/'R3_PERF_CHANGE_MANIFEST.json').read_text());assert not subprocess.check_output(['git','-C',str(t),'status','--porcelain'])
snapshot=Path('/private/tmp/northstar-r3-rel-receiver-snapshot-20261115');snapshot.mkdir(exist_ok=False)
for row in json.loads((e/'receiver-files.json').read_text()):
 src=r/row['path'];assert hashlib.sha256(src.read_bytes()).hexdigest()==row['sha256'];dst=snapshot/row['path'];dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
for row in m['files']:
 src=p/'source'/row['path'];dst=t/row['path'];dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst);dst.chmod(int(row['mode'][-3:],8))
# Source incorporates receiver account work; only the restore grants lose receiver behavior.
f=t/'scripts/data-transfer.py';s=f.read_text();s=s.replace("('study_resume','user_setting','command_receipt'","('study_resume','user_setting','user_account','command_receipt'")
needle="    for table in ('exercise_attempt','learning_evidence','study_event'"
pos=s.index(needle,s.index('    grants = ['));s=s[:pos]+"    if 'auth_session' in payload['tables']:\n        grants.append(f\"GRANT SELECT,INSERT,UPDATE,DELETE ON `{target}`.`auth_session` TO 'northstar_app'@'%';\")\n"+s[pos:];f.write_text(s)
# Original account V014 is preserved in the receiver snapshot and the immutable archive;
# loading both V014 definitions would create a duplicate version and is not a merge resolution.
archive=t/'scripts/phase10f-r3/immutable-account-history/V014_01__accounts_and_auth_sessions.sql';original=snapshot/'apps/api/src/main/resources/db/migration/V014_01__accounts_and_auth_sessions.sql';assert original.read_bytes()==archive.read_bytes()
for row in json.loads((e/'supplemental-content.json').read_text()):
 src=r/row['path'];dst=t/row['path'];dst.parent.mkdir(parents=True,exist_ok=True);assert not dst.exists();shutil.copy2(src,dst)
print('INTEGRATION_TREE_CREATED',t,'RECEIVER_SNAPSHOT',snapshot)
