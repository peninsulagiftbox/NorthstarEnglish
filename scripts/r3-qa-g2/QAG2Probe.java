import java.nio.file.*;import java.time.*;import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;import org.springframework.jdbc.datasource.*;
import local.northstar.config.*;import local.northstar.teaching.*;import local.northstar.exercise.*;
import tools.jackson.databind.json.JsonMapper;
public class QAG2Probe {
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 public static void main(String[] args)throws Exception{
 var env=System.getenv();var db=new JdbcTemplate(new DriverManagerDataSource("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC&socketTimeout=60000","northstar_app",env.get("DB_PASSWORD")));
 check(env.get("NORTHSTAR_EXPECTED_DB_UUID").equals(db.queryForObject("SELECT @@server_uuid",String.class)),"UUID");TestAccount.legacy();var json=JsonMapper.builder().build();
 var report=json.valueToTree(new EvidenceReportController(db,Clock.fixed(Instant.parse("2026-11-21T00:00:00Z"),ZoneOffset.UTC)).report(null,null));
 var cases=json.readTree(Files.readString(Path.of(args[0]))).path("cases");var checks=new ArrayList<String>();
 for(var c:cases){String name=c.path("name").asText(),id=c.path("id").asText();String text=report.toString();
  if(name.equals("transfer-positive")){check(report.path("transfer").path("evidenceIds").toString().contains(id),name);checks.add(name);}
  if(Set.of("transfer-same-context","transfer-same-scenario").contains(name)){check(!report.path("transfer").path("evidenceIds").toString().contains(id),name);check(text.contains(id),name+" exclusion");checks.add(name);}
  if(Set.of("prompt-text","prompt-answer","prompt-hint","repetition","exposed","legacy-no-context").contains(name)){check(!report.path("immediate").path("evidenceIds").toString().contains(id),name);checks.add(name);}
  if(name.startsWith("delay-")){long sec=c.path("seconds").asLong();String window=sec>=86400&&sec<=259200?"24_72h":sec>=432000&&sec<=777600?"day7":null;
   for(String w:List.of("24_72h","day7"))check(report.path("retention").path(w).path("evidenceIds").toString().contains(id)==w.equals(window),name+"/"+w);checks.add(name);}
  if(name.equals("other-owner")){check(!text.contains(id),"foreign-owner report");checks.add(name);}
 }
 Files.writeString(Path.of(args[1]),json.writeValueAsString(Map.of("passed",true,"checks",checks,"report",report,"databaseUuid",env.get("NORTHSTAR_EXPECTED_DB_UUID"))));System.out.println("PASS "+checks.size()+" policy/report cases");
 }
}
