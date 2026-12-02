#!/usr/bin/env python3
import importlib.util,json,os,shutil,socket,time,urllib.request,uuid
import phase10f as f
from phase10f_runtime import services

def module(name,path):
 spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m

def run():
 root=f.r.ROOT;out=f.r.OUT;m=module('r3m',root/'scripts/phase10f-r3-migrations.py');p=module('r1',root/'scripts/phase10f-r1-e2e.py')
 results=[]
 role='r3-v008-'+str(time.time_ns())[-8:];identity=m.prepare(role);m.migrate(role,root/'apps/api/target/classes','008')
 before=m.sql(role,'SELECT timezone,default_speed,show_translation,show_hints,shortcut_enabled,row_version,created_at,updated_at FROM user_setting')
 m.migrate(role,root/'apps/api/target/classes')
 assert before==m.sql(role,'SELECT timezone,default_speed,show_translation,show_hints,shortcut_enabled,row_version,created_at,updated_at FROM user_setting')
 results.append({'path':'V008 synthetic nonempty settings','passed':True,'identity':identity,'limitation':'no legacy attempts/media in this V008 fixture'})
 role='r3-teaching-'+str(time.time_ns())[-8:];identity=m.prepare(role);m.migrate(role,root/'apps/api/target/classes','015.05');f.isolated.grant(role);env=f.target(role)
 shutil.copytree(root/'content',env['NORTHSTAR_CONTENT_ROOT'],dirs_exist_ok=True)
 f.r.record('r3-teaching-seed',[env['JAVA_HOME']+'/bin/java','-jar',str(f.r.STATE/'predecessor.jar'),'--spring.main.web-application-type=none','--spring.flyway.target=015.05','--northstar.initialize-content=true','--northstar.content-root='+env['NORTHSTAR_CONTENT_ROOT'],'--northstar.recording-root='+env['NORTHSTAR_RECORDING_ROOT']],env=env,cwd=root)
 p.command=lambda e,n,args:f.r.record('r3-hist-'+n,args,env=e,cwd=root).stdout.decode()
 for name in ('a','b'):p.publish(env,root/'.local/phase10f/samples',name,'null')
 with socket.socket() as port:port.bind(('127.0.0.1',0));env['API_PORT']=str(port.getsockname()[1])
 env['NORTHSTAR_EXPECTED_TEST_MIGRATION']='015.05';trail=[]
 with services(env,label=role,jar=f.r.STATE/'predecessor.jar') as base:
  def request(path,body=None,method=None):
   headers={'Origin':'http://127.0.0.1:'+env['WEB_PORT'],'Content-Type':'application/json','X-Northstar-Request':'local-workspace'}
   req=urllib.request.Request(base+'/api/v1'+path,data=None if body is None else json.dumps(body).encode(),headers=headers,method=method)
   with urllib.request.urlopen(req) as r:result=json.load(r)
   trail.append({'path':path,'body':body,'result':result});return result
  instance=request('/teaching/instances',{'eventId':str(uuid.uuid4()),'planId':'plan-b','selectedTaskIds':['plan-b-recording']})
  session=request('/teaching/assessments',{'eventId':str(uuid.uuid4()),'instanceId':instance['id'],'taskId':'plan-b-quiz'})
  request('/teaching/assessments/'+session['id']+'/submissions',{'eventId':str(uuid.uuid4()),'answers':{q['id']:q['options'][0]['id'] for q in session['questions']}})
  request('/writing/draft',{'lessonId':'teaching-b','versionId':'teaching-b-v1','text':'An original historical response.','rowVersion':0},'PUT')
  request('/writing/revisions',{'eventId':str(uuid.uuid4()),'lessonId':'teaching-b','versionId':'teaching-b-v1','text':'An original historical response.','draftVersion':1,'parentRevisionId':None})
 before=m.snapshot(role);(out/'r3-teaching-before.json').write_text(json.dumps(before,indent=2));(out/'r3-teaching-old-http.json').write_text(json.dumps(trail,indent=2))
 m.migrate(role,root/'apps/api/target/classes');after=m.snapshot(role)
 for table,old in before.items():
  current=after[table];positions=[current['columns'].index(c) for c in old['columns']];projected=[]
  for row in current['rows']:
   cells=row.split('\t');values=[cells[i] for i in positions]
   if 'owner_key' in old['columns']:
    at=old['columns'].index('owner_key')
    if values[at]==m.LEGACY.encode().hex().upper():values[at]='local'.encode().hex().upper()
   projected.append('\t'.join(values))
  assert sorted(projected)==old['rows'],table
 m.migrate(role,root/'apps/api/target/classes');results.append({'path':'nonempty teaching 015.05 with real HTTP attempts and writing revision','passed':True,'identity':identity})
 (out/'r3-history-matrix.json').write_text(json.dumps(results,indent=2))

if __name__=='__main__':run()
