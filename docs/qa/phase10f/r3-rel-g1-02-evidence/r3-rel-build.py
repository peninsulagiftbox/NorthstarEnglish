import os,subprocess,json,sys,time
from pathlib import Path
root=Path(sys.argv[1]); label=sys.argv[2]; evidence=Path('/Users/wangshiqi/Project/NorthstarEnglish/docs/qa/phase10f/r3-rel-g1-02-evidence');env=os.environ.copy();env['JAVA_HOME']='/Users/wangshiqi/Project/NorthstarEnglish/.local/jdk21/jdk-21.0.12.1+1/Contents/Home';env['PATH']=env['JAVA_HOME']+'/bin:/opt/homebrew/opt/node@22/bin:'+env['PATH'];agent=Path.home()/'.m2/repository/org/mockito/mockito-core/5.23.0/mockito-core-5.23.0.jar'
commands=[('versions',['sh','-c','java -version && node -v && npm -v'],root),('ci',['npm','ci','--ignore-scripts','--offline'],root),('typecheck',['npm','run','typecheck'],root),('node-test',['npm','test'],root),('web-build',['npm','run','build'],root),('maven-package',['./mvnw','-B','-o','-DskipTests','package'],root/'apps/api'),('java-test',['./mvnw','-B','-o','-Dtest=!**/*IntegrationTest','-DargLine=-javaagent:'+str(agent),'test'],root/'apps/api')]
rows=[]
for name,cmd,cwd in commands:
 log=evidence/(label+'-'+name+'.log');start=time.time()
 with log.open('w') as f: rc=subprocess.run(cmd,cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT).returncode
 rows.append(dict(name=name,command=cmd,cwd=str(cwd),exit_code=rc,seconds=round(time.time()-start,2),log=str(log)))
 (evidence/(label+'-commands.json')).write_text(json.dumps(rows,indent=2));print(label,name,rc,flush=True)
 if rc:break
