from pathlib import Path
import os,sys
sys.path.insert(0,str(Path(__file__).parent));import run as q
env=q.f.target('qa-teaching');cp=os.pathsep.join([str(q.ROOT/'apps/api/target/test-classes'),str(q.ROOT/'apps/api/target/classes'),(q.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()])
q.record('queue-83-and-21',[env['JAVA_HOME']+'/bin/java','-cp',cp,str(Path(__file__).parent/'QAQueueProbe.java'),str(q.OUT/'queue-results.json')],env)
