#!/usr/bin/env python3
"""Supplement an existing isolated campaign: equivalent indexes, restored HTTP, schema convergence.
Only resource identities created by verify.py are accepted; no external database argument.
"""
import argparse,hashlib,json,os,subprocess,time,urllib.request,uuid
from pathlib import Path
from types import SimpleNamespace
from verify import Run,ROOT,SCHEMA,LEGACY,sha,save

def reopen(run_id):
 r=Run.__new__(Run);r.id=run_id;r.label='northstar-r3-db-g2-'+run_id
 r.state=ROOT/'.local/r3-db-g2'/run_id;r.out=ROOT/'docs/qa/phase10f/r3-db-g2'/run_id
 r.identities=json.loads((r.out/'identities.json').read_text())
 for role,ident in r.identities.items():ident['password']=(r.state/role/'mysql.env').read_text().strip().split('=',1)[1]
 r.counter=len((r.out/'commands.jsonl').read_text().splitlines())
 config=json.loads((r.out/'arguments.json').read_text())
 r.java=Path(config['java_home'])/'bin/java'
 r.env=dict(os.environ,JAVA_HOME=str(r.java.parent.parent));r.env['PATH']=str(r.java.parent)+':'+r.env['PATH']
 r.migrations=ROOT/'database/r3-g2';r.candidate=r.state/'candidate';r.resources=r.candidate/'apps/api/src/main/resources/db/migration'
 r.runtime=r.state/'predecessor';r.cp=os.pathsep.join(str(p) for p in (r.runtime/'BOOT-INF/lib').glob('*.jar'));r.empty=r.state/'empty'
 # Inputs are synthetic campaign files, not credentials or personal data.
 config=json.loads((r.out/'arguments.json').read_text())
 r.args=SimpleNamespace(**config);r.agent=Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar'
 return r

def qualify(r):
 result={}
 for role in ('b-teaching','c-account','restore-final'):r.start(role)
 for role in ('b-teaching','c-account','restore-final'):
  for _ in range(120):
   p=subprocess.run(['docker','exec',r.identities[role]['container'],'sh','-c','MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot -e "SELECT 1"'],capture_output=True)
   if p.returncode==0:break
   time.sleep(.3)
 # Compare final structural columns; original account branch naturally has different column order.
 columns="SELECT TABLE_NAME,COLUMN_NAME,COLUMN_TYPE,COLLATION_NAME,IS_NULLABLE,IFNULL(COLUMN_DEFAULT,'<NULL>'),EXTRA FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME<>'flyway_schema_history' ORDER BY TABLE_NAME,COLUMN_NAME"
 b=r.sql('b-teaching',columns);c=r.sql('c-account',columns)
 (r.out/'canonical-columns.tsv').write_bytes(b);(r.out/'account-columns.tsv').write_bytes(c)
 assert b==c,'Final lineage columns differ';result['schemaColumnConvergence']='PASS'
 for role in ('b-teaching','c-account'):
  error=r.sql(role,"INSERT INTO vocabulary_favorite(owner_key,knowledge_point_id,favorite) VALUES ('00000000-0000-4000-8000-000000000001','r3-no-such-knowledge',TRUE)",expected=(1,))
  # mysql diagnostics are in the command log; failed statement must not add a row.
  assert r.sql(role,"SELECT COUNT(*) FROM vocabulary_favorite WHERE knowledge_point_id='r3-no-such-knowledge'").strip()==b'0'
 result['favoriteFkRejection']='PASS'
 e=r.prepare('equivalent-indexes');r.migrate(e,'016.02')
 r.sql(e,'CREATE INDEX other_attempt_exercise ON exercise_attempt(owner_key,exercise_id); CREATE INDEX other_attempt_report ON exercise_attempt(owner_key,id,correct); CREATE INDEX other_context_baseline ON attempt_context(purpose,baseline_attempt_id);')
 indexq="SELECT TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX,COLUMN_NAME FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() ORDER BY TABLE_NAME,INDEX_NAME,SEQ_IN_INDEX"
 before=r.sql(e,indexq);r.migrate(e);after=r.sql(e,indexq);assert before==after
 r.migrate(e);assert after==r.sql(e,indexq);result['equivalentIndexesReused']='PASS'
 (r.out/'equivalent-before.tsv').write_bytes(before);(r.out/'equivalent-after.tsv').write_bytes(after)
 # Verify byte-for-byte media recovery, including legacy recording layout.
 def media_manifest(role,kind):return {str(p.relative_to(r.state/role/kind)):sha(p) for p in (r.state/role/kind).rglob('*') if p.is_file()}
 for kind in ('media','recordings'):
  original=media_manifest('b-teaching',kind);restored=media_manifest('restore-final',kind)
  assert original and original==restored,kind
  save(r.out/(kind+'-exact-manifest.json'),original)
 result['mediaAndRecordingBytes']='PASS'
 role='restore-final';email='restored-'+r.id+'@integration.test'
 password='isolated-restore-business-pass';event=str(uuid.uuid4())
 body=dict(eventId=event,lessonId='demo-01',versionId='demo-01-v2',sentenceId='demo-01-v2-s06',text='Please put them beside the blue bench.',audioPlayed=True,answerExposed=False,clientOccurredAt='2026-11-15T00:00:00Z')
 rid,digest=r.sql(role,"SELECT id,sha256 FROM personal_recording WHERE status='ready' ORDER BY id LIMIT 1").decode().strip().split('\t')
 with r.service(role,'019.03',modern=True) as (base,env):
  user,cookie=r.request(base,'/auth/register',dict(email=email,password=password,displayName='恢复验收'))
  assert user['id']==LEGACY;cookie=cookie.split(';',1)[0]
  session,_=r.request(base,'/auth/session',cookie=cookie);assert session['id']==LEGACY
  req=urllib.request.Request(base+'/recordings/'+rid+'/audio',headers={'Cookie':cookie})
  with urllib.request.urlopen(req) as response:audio=response.read()
  assert hashlib.sha256(audio).hexdigest()==digest
  answer,_=r.request(base,'/exercises/demo-01-v2-s06-dictation/attempts',body,cookie=cookie)
  again,_=r.request(base,'/exercises/demo-01-v2-s06-dictation/attempts',body,cookie=cookie);assert answer==again
 with r.service(role,'019.03',modern=True) as (base,env):
  user,cookie=r.request(base,'/auth/login',dict(email=email,password=password));cookie=cookie.split(';',1)[0]
  again,_=r.request(base,'/exercises/demo-01-v2-s06-dictation/attempts',body,cookie=cookie);assert answer==again
 assert r.sql(role,"SELECT COUNT(*) FROM exercise_attempt WHERE event_id='"+event+"'").strip()==b'1'
 result['restoredHttpRecordingAndIdempotentAttemptAfterAppRestart']='PASS'
 r.integrity(role,'post-business-restored')
 save(r.out/'QUALIFICATION.json',result)
 return result

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('run_id');p.add_argument('--tests-only',action='store_true');a=p.parse_args();r=reopen(a.run_id)
 try:
  if a.tests_only:
   import shutil
   shutil.copytree(Path(r.args.candidate)/'content',r.candidate/'content',dirs_exist_ok=True)
   shutil.copytree(ROOT/'content',r.candidate/'content',dirs_exist_ok=True)
   r.build()
   for role,route in [('businesstest-final','teaching'),('teachingtest-final','teaching'),('accounttest-final','account')]:
    if any(r.out.glob(role+'-surefire*')):continue
    if role in r.identities:r.start(role)
    else:
     r.prepare(role)
     if route=='account':
      backup=((r.out/'pre014-backup.sql').read_bytes(),(r.out/'pre014-backup-triggers.sql').read_bytes(),'pre014-backup')
      r.restore(role,backup)
      r.sql(role,'CREATE INDEX ix_favorite_knowledge ON vocabulary_favorite(knowledge_point_id); CREATE INDEX ix_reading_progress_exercise ON reading_progress(exercise_id); CREATE INDEX ix_writing_draft_task ON writing_draft(task_id); CREATE INDEX ix_quiz_progress_version ON quiz_progress(version_id); CREATE INDEX ix_writing_revision_task ON writing_revision(task_id);')
     r.migrate(role,route=route)
    if r.sql(role,'SELECT COUNT(*) FROM book').strip()==b'0':r.seed(role,'019.03')
    r.tests(role,route)
   save(r.out/'BUSINESS-RESULT.json',dict(status='PASS',groups=['businesstest','teachingtest','accounttest']))
  else:print(json.dumps(qualify(r)))
 finally:
  for ident in r.identities.values():
   try:r.docker('stop',ident['container'])
   except Exception:pass
