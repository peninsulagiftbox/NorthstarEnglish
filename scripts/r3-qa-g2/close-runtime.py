from pathlib import Path
import sys,json
sys.path.insert(0,str(Path(__file__).parent));import run as q
rows=[]
for state in sorted(q.f.isolated.STATE.glob('*/state.json')):
 identity=json.loads(state.read_text());role=state.parent.name
 actual=json.loads(q.f.isolated.docker('inspect',identity['container']))[0]
 assert actual['Config']['Labels']['local.northstar.campaign']==q.f.isolated.LABEL
 row={'role':role,**identity,'image':actual['Config']['Image'],'state':actual['State'],'volumes':[m.get('Name') for m in actual['Mounts'] if m['Type']=='volume']}
 if actual['State']['Running']:
  q.f.isolated.verify(role)
  env=q.f.target(role);q.record('stop-owned-'+role,['docker','stop',identity['container']],env)
 rows.append(row)
(q.OUT/'database-identities-and-closeout.json').write_text(json.dumps(rows,indent=2));print('Stopped only this QA campaign containers; volumes and credentials retained privately.')
