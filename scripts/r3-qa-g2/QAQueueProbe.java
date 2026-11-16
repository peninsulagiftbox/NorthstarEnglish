import java.nio.file.*;import java.util.*;import java.time.*;
import org.springframework.jdbc.core.JdbcTemplate;import org.springframework.jdbc.datasource.*;
import local.northstar.config.*;import local.northstar.exercise.*;import local.northstar.catalog.*;
import tools.jackson.databind.json.JsonMapper;
public class QAQueueProbe {
 static void check(boolean ok,String why){if(!ok)throw new AssertionError(why);}
 static void clone(JdbcTemplate db,String table,Map<String,Object> row,Map<String,Object> changes){var data=new LinkedHashMap<>(row);data.putAll(changes);String cols=String.join(",",data.keySet().stream().map(k->"`"+k+"`").toList());db.update("INSERT INTO "+table+" ("+cols+") VALUES ("+String.join(",",Collections.nCopies(data.size(),"?"))+")",data.values().toArray());}
 public static void main(String[] args)throws Exception{
 var env=System.getenv();var ds=new DriverManagerDataSource("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC&socketTimeout=60000","northstar_app",env.get("DB_PASSWORD"));var db=new JdbcTemplate(ds);
 check(env.get("NORTHSTAR_EXPECTED_DB_UUID").equals(db.queryForObject("SELECT @@server_uuid",String.class)),"UUID");TestAccount.legacy();var json=JsonMapper.builder().build();
 var before=db.queryForList("SELECT id,due_at,reps FROM review_item ORDER BY id");
 if(db.queryForObject("SELECT COUNT(*) FROM concept_review_source WHERE owner_key=?",Integer.class,AccountContext.requireId())==0){String seed=db.queryForObject("SELECT a.id FROM exercise_attempt a JOIN attempt_knowledge k ON k.attempt_id=a.id WHERE a.owner_key=? AND a.correct=FALSE AND k.role='target' LIMIT 1",String.class,AccountContext.requireId());local.northstar.knowledge.ConceptReviewSources.record(db,seed);}
 var source=db.queryForList("SELECT * FROM concept_review_source WHERE owner_key=? ORDER BY card_id,attempt_id LIMIT 1",AccountContext.requireId()).getFirst();String card=source.get("card_id").toString();
 var template=db.queryForMap("SELECT * FROM exercise_attempt WHERE id=?",source.get("attempt_id"));var knowledge=db.queryForMap("SELECT * FROM attempt_knowledge WHERE attempt_id=? AND occurrence_id=?",source.get("attempt_id"),source.get("occurrence_id"));
 int present=db.queryForObject("SELECT COUNT(*) FROM concept_review_source WHERE card_id=?",Integer.class,card);check(present<=83,"fixture already exceeds 83");
 for(int i=present;i<83;i++){String event=UUID.randomUUID().toString(),attempt=UUID.randomUUID().toString();db.update("INSERT INTO command_receipt(event_id,payload_hash,response_json,owner_key) VALUES (?,REPEAT('0',64),JSON_OBJECT(),?)",event,AccountContext.requireId());clone(db,"exercise_attempt",template,Map.of("id",attempt,"event_id",event));clone(db,"attempt_knowledge",knowledge,Map.of("attempt_id",attempt));clone(db,"concept_review_source",source,Map.of("attempt_id",attempt));}
 var commands=new ExerciseController(db,new DataSourceTransactionManager(ds),new ContentPackage(env.get("NORTHSTAR_CONTENT_ROOT")));var controller=new ConceptReviewController(db,commands);
 var pages=new ArrayList<Object>();var ids=new HashSet<String>();String cursor=null;
 do{var page=json.valueToTree(controller.sources(card,cursor,"20"));pages.add(page);for(var row:page.path("items"))check(ids.add(row.path("attemptId").asText()+":"+row.path("occurrenceId").asText()),"duplicate source");cursor=page.path("nextCursor").isNull()?null:page.path("nextCursor").asText();}while(cursor!=null);
 check(ids.size()==83,"83 source rows");check(pages.size()==5,"5 pages");
 for(int i=0;i<21;i++){String concept="qa-g2-queue-"+i;db.update("INSERT INTO knowledge_concept(id,kind,canonical_key,sense_key) VALUES (?,'vocabulary',?,'qa-g2')",concept,concept);db.update("INSERT INTO knowledge_concept_revision(id,concept_id,revision_no,display_name,explanation,source_ref,reviewer,review_status,reviewed_at) VALUES (?,?,1,?,'Synthetic pagination fixture','qa-g2','synthetic-test','confirmed',UTC_TIMESTAMP(3))",UUID.randomUUID().toString(),concept,concept);db.update("INSERT INTO concept_review_card(id,owner_key,concept_id,prompt_kind,protocol_version) VALUES (?,?,?,'meaning_recall','concept_review_v1')",UUID.randomUUID().toString(),AccountContext.requireId(),concept);}
 var queuePages=new ArrayList<Object>();var cards=new HashSet<String>();cursor=null;
 do{var page=json.valueToTree(controller.due(true,cursor,"20"));queuePages.add(page);for(var row:page.path("items"))check(cards.add(row.path("id").asText()),"duplicate card");cursor=page.path("nextCursor").isNull()?null:page.path("nextCursor").asText();}while(cursor!=null);
 check(cards.size()>20&&queuePages.size()>1,"queue must span >20");check(before.equals(db.queryForList("SELECT id,due_at,reps FROM review_item ORDER BY id")),"legacy sentence card schedule drift");
 Files.writeString(Path.of(args[0]),json.writeValueAsString(Map.of("passed",true,"sourceCount",ids.size(),"sourcePages",pages,"queueCount",cards.size(),"queuePages",queuePages,"legacyBefore",before,"legacyAfter",db.queryForList("SELECT id,due_at,reps FROM review_item ORDER BY id"),"databaseUuid",env.get("NORTHSTAR_EXPECTED_DB_UUID"))));System.out.println("PASS 83 sources / "+cards.size()+" cards / legacy due,reps unchanged");
 }
}
