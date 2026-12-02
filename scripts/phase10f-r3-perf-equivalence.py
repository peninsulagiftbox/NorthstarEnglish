#!/usr/bin/env python3
"""Compare saved R3 runtime source and the candidate across accounts, clocks, and scopes."""
import sys,os,json,tempfile,subprocess,hashlib,time
from pathlib import Path
import phase10f as f
role=sys.argv[1];env=f.target(role);identity=f.isolated.verify(role)
source=(f.r.OUT/'r3-capacity-55991000-controller.java.txt').read_text()
source=source.replace('EvidenceReportController','ReferenceEvidenceReportController')
out=f.r.OUT;label='r3-perf-equivalence-'+role+'-'+str(time.time_ns())
(out/(label+'-reference.java.txt')).write_text(source)
cp=os.pathsep.join((str(f.r.ROOT/'apps/api/target/test-classes'),str(f.r.ROOT/'apps/api/target/classes'),(f.r.ROOT/'apps/api/target/import-classpath.txt').read_text().strip()))
program=r'''package local.northstar.teaching;
import java.time.*;
import java.nio.file.*;
import local.northstar.config.TestAccount;
import local.northstar.config.AccountContext;
import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
public class PerfEquivalence {
 public static void main(String[] args) throws Exception {
  var env=System.getenv();
  var db=new JdbcTemplate(new DriverManagerDataSource("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC&socketTimeout=60000","northstar_app",env.get("DB_PASSWORD")));
  if(!args[0].equals(db.queryForObject("SELECT @@server_uuid",String.class)))throw new AssertionError("Wrong database");
  var setAccount=AccountContext.class.getDeclaredMethod("set",String.class);setAccount.setAccessible(true);
  var json=tools.jackson.databind.json.JsonMapper.builder().build();
  var results=new ArrayList<Map<String,Object>>();
  int number=0;
  for(var account:db.queryForList("SELECT id FROM user_account ORDER BY id",String.class)) {
   setAccount.invoke(null,account);
   var scopes=new ArrayList<String[]>();
   scopes.add(new String[]{null,null});scopes.add(new String[]{"absent-synthetic-lesson",null});
   for(var scope:db.queryForList("SELECT DISTINCT lesson_id,version_id FROM exercise_attempt WHERE owner_key=? ORDER BY lesson_id,version_id",account)) {
    String lesson=(String)scope.get("lesson_id"),version=(String)scope.get("version_id");
    scopes.add(new String[]{lesson,null});scopes.add(new String[]{null,version});scopes.add(new String[]{lesson,version});
   }
   for(String time:List.of("2026-11-11T00:00:00Z","2026-11-14T00:00:00Z","2026-11-24T00:00:00Z",
       "2026-11-13T23:59:59.999999999Z","2026-11-14T00:00:00.000000001Z","2026-11-14T00:00:00.999999999Z")) {
    var clock=Clock.fixed(Instant.parse(time),ZoneOffset.UTC);
    var reference=new ReferenceEvidenceReportController(db,clock);var candidate=new EvidenceReportController(db,clock);
    for(var scope:scopes) {
     long started=System.nanoTime();
     var before=json.readTree(json.writeValueAsString(reference.report(scope[0],scope[1])));
     double referenceMs=(System.nanoTime()-started)/1e6;started=System.nanoTime();
     var after=json.readTree(json.writeValueAsString(candidate.report(scope[0],scope[1])));
     double candidateMs=(System.nanoTime()-started)/1e6;
     String prefix=args[1]+"-"+(number++);
     Files.writeString(Path.of(prefix+"-before.json"),before.toPrettyString());
     Files.writeString(Path.of(prefix+"-after.json"),after.toPrettyString());
     var result=new LinkedHashMap<String,Object>();
     result.put("account",account);result.put("lesson",scope[0]);result.put("version",scope[1]);result.put("asOf",time);
     result.put("referenceMs",referenceMs);result.put("candidateMs",candidateMs);result.put("equal",before.equals(after));results.add(result);
     Files.writeString(Path.of(args[1]+"-cases.json"),json.writeValueAsString(results));
     if(!before.equals(after))throw new AssertionError("Full report differs: "+prefix);
    }
   }
  }
  System.out.println("FULL_REPORT_EQUIVALENCE_PASS cases="+number);TestAccount.clear();
 }
}
'''
with tempfile.TemporaryDirectory(prefix='r3-equivalence-') as directory:
 d=Path(directory);(d/'ReferenceEvidenceReportController.java').write_text(source);(d/'PerfEquivalence.java').write_text(program)
 subprocess.run([env['JAVA_HOME']+'/bin/javac','-cp',cp,'-d',directory,str(d/'ReferenceEvidenceReportController.java'),str(d/'PerfEquivalence.java')],check=True,env=env)
 result=subprocess.run([env['JAVA_HOME']+'/bin/java','-cp',directory+os.pathsep+cp,'local.northstar.teaching.PerfEquivalence',identity['uuid'],str(out/label)],env=env,capture_output=True,text=True)
 (out/(label+'.log')).write_text(result.stdout+result.stderr)
 (out/(label+'.json')).write_text(json.dumps({'passed':result.returncode==0,'referenceSha256':hashlib.sha256(source.encode()).hexdigest(),'candidateSha256':hashlib.sha256((f.r.ROOT/'apps/api/src/main/java/local/northstar/teaching/EvidenceReportController.java').read_bytes()).hexdigest(),'independentSha256':hashlib.sha256((f.r.ROOT/'apps/api/src/main/java/local/northstar/teaching/IndependentEvidence.java').read_bytes()).hexdigest(),'role':role},indent=2))
 print(result.stdout+result.stderr);result.check_returncode()
