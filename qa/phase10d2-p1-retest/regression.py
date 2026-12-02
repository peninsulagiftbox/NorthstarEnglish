import json,os,subprocess,sys
from pathlib import Path
root=Path(__file__).resolve().parents[2]; private=root/'.local/qa-p1-retest'; out=root/'qa/phase10d2-p1-retest/evidence'; src=private/'d02-p1/source'; main=Path('/Users/wangshiqi/Project/NorthstarEnglish')
env=json.loads((private/'env.json').read_text())
def run(label,args,inp=None,e=env):
 p=subprocess.run(args,input=inp,env=e,text=True,capture_output=True); text=p.stdout+p.stderr
 for k,v in env.items():
  if 'PASSWORD' in k and v:text=text.replace(v,'<REDACTED>')
 (out/(label+'.log')).write_text(text)
 with (out/'commands.jsonl').open('a') as f:f.write(json.dumps({'label':label,'argv':args,'exit_code':p.returncode})+'\n')
 print(label,p.returncode,flush=True)
 if p.returncode:sys.exit(p.returncode)
run('regression',['bash',str(src/'apps/api/mvnw'),'-f',str(src/'apps/api/pom.xml'),'test','-Dtest=ConceptReviewIntegrationTest,KnowledgeSourcesIntegrationTest,QuizScaleIntegrationTest,QuizReportR1IntegrationTest'])
