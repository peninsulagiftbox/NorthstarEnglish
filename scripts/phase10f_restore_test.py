#!/usr/bin/env python3
"""Nonempty all-table/content/recording recovery plus real writes and a second API restart."""
import hashlib,json,time,sys,urllib.request,urllib.error,uuid
from pathlib import Path
import phase10f as f
from phase10f_runtime import services
r=f.r
role=sys.argv[1] if len(sys.argv)>1 else 'release';target_role='restore'
f.isolated.prepare(target_role)
env=f.target(role);stamp=time.strftime('%Y%m%d%H%M%S');schema='northstar_restore_'+stamp
backup=r.STATE/'backups'/stamp;media=f.isolated.STATE/target_role/('content-'+stamp)
common=['--phase10e-role',role,'--api','http://127.0.0.1:'+env['API_PORT']]
recording_root=env['NORTHSTAR_RECORDING_ROOT']
def read(base,path):
 with urllib.request.urlopen(base+'/api/v1'+path,timeout=60) as response:return json.load(response)
def post(base,path,data):
 request=urllib.request.Request(base+'/api/v1'+path,data=json.dumps(data).encode(),method='POST',headers={'Content-Type':'application/json','Origin':'http://127.0.0.1:'+env['WEB_PORT'],'X-Northstar-Request':'local-workspace'})
 with urllib.request.urlopen(request,timeout=30) as response:return json.load(response)
with services(env,label='backup-source') as base:
 original=json.loads(read(base,'/data/export')['payloadJson'])
 assert original['tables']['task_evidence']['rows'] and original['tables']['personal_recording']['rows']
 r.record('backup-10f',['python3',str(r.ROOT/'scripts/phase10f-transfer.py'),'backup',str(backup),*common,'--recording-root',env['NORTHSTAR_RECORDING_ROOT'],'--content-root',env['NORTHSTAR_CONTENT_ROOT']],env=env,cwd=r.ROOT)
 r.record('restore-10f',['python3',str(r.ROOT/'scripts/phase10f-transfer.py'),'restore',str(backup/'learning.json'),*common,'--recording-root',recording_root,'--phase10e-target-role',target_role,'--target',schema,'--confirm-new-isolated','--restore-content-root',str(media)],env=env,cwd=r.ROOT)
f.isolated.grant(target_role,[schema]);restored=f.target(target_role,schema)
restored.update(NORTHSTAR_ALLOW_RESTORE_DB='true',NORTHSTAR_CONTENT_ROOT=str(media),NORTHSTAR_IMPORT_MEDIA_ROOT=str(media),NORTHSTAR_RECORDING_ROOT=recording_root)
result={'source':f.isolated.verify(role),'target':f.isolated.verify(target_role),'schema':schema,'checks':[]}
with services(restored,label='restored-first') as base:
 actual=json.loads(read(base,'/data/export')['payloadJson']);assert actual['tables']==original['tables'];result['checks'].append('all old and new table columns match before new writes')
 for entry in json.loads((backup/'content-manifest.json').read_text())['files']:assert hashlib.sha256((media/entry['path']).read_bytes()).hexdigest()==entry['sha256']
 result['checks'].append('immutable content hashes match')
 recordings=original['tables']['personal_recording'];media_count=0
 for values in recordings['rows']:
  row=dict(zip(recordings['columns'],values))
  if row['status']=='ready':
   with urllib.request.urlopen(base+'/api/v1/recordings/'+row['id']+'/audio') as response:assert hashlib.sha256(response.read()).hexdigest()==row['sha256']
   media_count+=1
 assert media_count>0;result['checks'].append('nonempty synthetic recordings accessible with matching SHA256')
 event=str(uuid.uuid4());body={'eventId':event,'planId':'plan-b','selectedTaskIds':[]}
 first=post(base,'/teaching/instances',body);assert first==post(base,'/teaching/instances',body);result['checks'].append('restored API accepts new real plan and exact event replay')
 expected=json.loads(read(base,'/data/export')['payloadJson'])['tables'];iid=first['id']
with services(restored,label='restored-second') as base:
 assert json.loads(read(base,'/data/export')['payloadJson'])['tables']==expected
 assert read(base,'/teaching/instances/'+iid)==first
 result['checks'].append('second API restart preserves all rows and new plan')
result.update(passed=True,recordings=media_count,tables=len(original['tables']))
(r.OUT/('restore-'+stamp+'.json')).write_text(json.dumps(result,indent=2));print(json.dumps({'passed':True,'tables':result['tables'],'recordings':media_count,'result':'restore-'+stamp+'.json'}))
