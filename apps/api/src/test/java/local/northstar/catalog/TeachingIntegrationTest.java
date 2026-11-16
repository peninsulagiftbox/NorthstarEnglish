package local.northstar.catalog;
import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import java.time.*;
import java.util.*;
import java.util.concurrent.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;
import local.northstar.teaching.*;
import local.northstar.exercise.*;
import local.northstar.practice.*;
import local.northstar.study.*;
import tools.jackson.databind.JsonNode;

@EnabledIfEnvironmentVariable(named="NORTHSTAR_TEACHING_SAMPLES",matches=".+")
class TeachingIntegrationTest {
 @org.junit.jupiter.api.BeforeEach void authenticated(){local.northstar.config.TestAccount.legacy();}
 @org.junit.jupiter.api.AfterEach void clearAccount(){local.northstar.config.TestAccount.clear();}
 private String event(){return UUID.randomUUID().toString();}
 @Test void realSourcesSnapshotsCasOutputAndResume() throws Exception {
  String port=System.getenv("MYSQL_PORT");assertNotEquals("3308",port);
  String url="jdbc:mysql://127.0.0.1:"+port+"/northstar_phase01_test?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true&socketTimeout=600000";
  var source=new DriverManagerDataSource(url,"northstar_importer",System.getenv("DB_IMPORT_PASSWORD"));var importer=new JdbcTemplate(source);
  assertEquals(System.getenv("NORTHSTAR_EXPECTED_DB_UUID"),importer.queryForObject("SELECT @@server_uuid",String.class));
  var service=new ContentImport(importer,new TransactionTemplate(new DataSourceTransactionManager(source)),Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT")));
  for(String name:List.of("a","b")) {
   var bundle=CoreContent.load(Path.of(System.getenv("NORTHSTAR_TEACHING_SAMPLES")).resolve(name));assertEquals(List.of(),new CoreContent().validate(bundle));
   var plan=service.plan(bundle);service.apply(bundle,CoreContent.JSON.valueToTree(plan),plan.get("planHash").toString());
   String lesson=bundle.content().path("lesson").path("id").asText();
   var current=importer.queryForObject("SELECT current_version_id FROM lesson WHERE id=?",String.class,lesson);
   if(current==null)assertEquals("PUBLISHED",service.publish(bundle,event(),null,"synthetic-10f-NOT-human-review").get("code"));
  }
  var appSource=new DriverManagerDataSource(url,"northstar_app",System.getenv("DB_PASSWORD"));var db=new JdbcTemplate(appSource);var manager=new DataSourceTransactionManager(appSource);
  var commands=new PracticeCommands(db,manager);var recordings=new RecordingController(commands,System.getenv("NORTHSTAR_RECORDING_ROOT"),"northstar_phase01_test");recordings.reconcile();
  var teaching=new TeachingController(db,commands,recordings);var quizzes=new QuizReviewController(db,new ExerciseController(db,manager,new ContentPackage(System.getenv("NORTHSTAR_CONTENT_ROOT"))),new QuizFault());
  var selection=new TeachingController.Selection(event(),"plan-b",List.of("plan-b-recording"));
  var instance=teaching.create(selection);assertEquals(CoreContent.hash(instance),CoreContent.hash(teaching.create(selection)));String id=instance.path("id").asText();
  assertEquals(3,instance.path("denominator").asInt());
  assertThrows(org.springframework.web.server.ResponseStatusException.class,()->teaching.progress(id,new TeachingController.Progress(event(),"plan-b-quiz",1,"practiced")));
  teaching.progress(id,new TeachingController.Progress(event(),"plan-b-quiz",1,"skipped"));
  assertEquals(0,CoreContent.JSON.valueToTree(teaching.instance(id)).path("numerator").asInt());
  assertThrows(org.springframework.web.server.ResponseStatusException.class,()->teaching.progress(id,new TeachingController.Progress(event(),"plan-b-quiz",1,"paused")));
  teaching.progress(id,new TeachingController.Progress(event(),"plan-b-quiz",2,"paused"));
  teaching.progress(id,new TeachingController.Progress(event(),"plan-b-quiz",3,"in_progress"));
  Instant now=Instant.parse("2026-11-11T00:00:00Z");var assessment=new AssessmentController(db,commands,quizzes,Clock.fixed(now,ZoneOffset.UTC));
  var session=assessment.start(new AssessmentController.Start(event(),id,"plan-b-quiz"));String sid=session.path("id").asText();
  Map<String,String> answers=new LinkedHashMap<>();for(var row:db.queryForList("SELECT exercise_id,question_json FROM exercise_set_item WHERE set_id='teaching-b-v1-quiz' ORDER BY ordinal")){var q=CoreContent.JSON.readTree(row.get("question_json").toString());answers.put(row.get("exercise_id").toString(),q.path("options").get(1).path("id").asText());}
  var submit=new AssessmentController.Submit(event(),answers);var run=assessment.submit(sid,submit);assertEquals(CoreContent.hash(run),CoreContent.hash(assessment.submit(sid,submit)));assertEquals(0,run.path("correctCount").asInt());
  long revision=4;for(var a:db.queryForList("SELECT attempt_id FROM quiz_run_item WHERE run_id=? ORDER BY ordinal",run.path("runId").asText())) {
   var evidence=new TeachingController.Evidence(event(),"plan-b-quiz",revision++,a.get("attempt_id").toString(),null,null);var result=teaching.evidence(id,evidence);assertEquals(CoreContent.hash(result),CoreContent.hash(teaching.evidence(id,evidence)));
  }
  var state=CoreContent.JSON.valueToTree(teaching.instance(id));assertEquals(1,state.path("numerator").asInt());
  assertEquals("practiced",state.path("tasks").findValues("state").stream().filter(x->x.asText().equals("practiced")).findFirst().orElseThrow().asText());
  assertThrows(org.springframework.dao.DataAccessException.class,()->db.update("UPDATE task_evidence SET created_at=created_at WHERE instance_id=?",id));
  assertThrows(org.springframework.dao.DataAccessException.class,()->db.update("UPDATE plan_instance SET selection_hash=selection_hash WHERE id=?",id));
  var other=teaching.create(new TeachingController.Selection(event(),"plan-a",List.of()));
  String foreign=db.queryForObject("SELECT attempt_id FROM quiz_run_item WHERE run_id=? LIMIT 1",String.class,run.path("runId").asText());
  assertThrows(org.springframework.web.server.ResponseStatusException.class,()->teaching.evidence(other.path("id").asText(),new TeachingController.Evidence(event(),"plan-a-quiz",1,foreign,null,null)));
  // Only the isolated service clock advances; no historical rows or production clock are changed.
  var delayed=new AssessmentController(db,commands,quizzes,Clock.fixed(now.plusSeconds(86400),ZoneOffset.UTC));
  var delayedSession=delayed.start(new AssessmentController.Start(event(),id,"plan-b-delayed"));
  Map<String,String> delayedAnswers=new LinkedHashMap<>();for(var row:db.queryForList("SELECT exercise_id,question_json FROM exercise_set_item WHERE set_id='teaching-b-v1-delayed' ORDER BY ordinal")){var q=CoreContent.JSON.readTree(row.get("question_json").toString());delayedAnswers.put(row.get("exercise_id").toString(),q.path("options").get(0).path("id").asText());}
  var delayedRun=delayed.submit(delayedSession.path("id").asText(),new AssessmentController.Submit(event(),delayedAnswers));
  long delayedVersion=1;for(var a:db.queryForList("SELECT attempt_id FROM quiz_run_item WHERE run_id=? ORDER BY ordinal",delayedRun.path("runId").asText()))teaching.evidence(id,new TeachingController.Evidence(event(),"plan-b-delayed",delayedVersion++,a.get("attempt_id").toString(),null,null));
  assertEquals(2,CoreContent.JSON.valueToTree(teaching.instance(id)).path("numerator").asInt());
  var retained=CoreContent.JSON.valueToTree(new EvidenceReportController(db,Clock.fixed(now.plusSeconds(86400),ZoneOffset.UTC)).report("teaching-b","teaching-b-v1"));
  assertEquals(12,retained.path("retention").path("24_72h").path("denominator").asInt());
  assertEquals(12,retained.path("retention").path("24_72h").path("numerator").asInt());
  // Same-revision competing commands serialize without replacing the winning transition.
  String aid=other.path("id").asText();
  try(var pool=Executors.newFixedThreadPool(2)) {
   var results=pool.invokeAll(List.<Callable<Integer>>of(()->{local.northstar.config.TestAccount.legacy();try{teaching.progress(aid,new TeachingController.Progress(event(),"plan-a-quiz",1,"paused"));return 200;}catch(org.springframework.web.server.ResponseStatusException e){return e.getStatusCode().value();}},()->{local.northstar.config.TestAccount.legacy();try{teaching.progress(aid,new TeachingController.Progress(event(),"plan-a-quiz",1,"skipped"));return 200;}catch(org.springframework.web.server.ResponseStatusException e){return e.getStatusCode().value();}}));
   var codes=List.of(results.get(0).get(),results.get(1).get());assertTrue(codes.containsAll(List.of(200,412)));
  }
  // A real synthetic WebM is stored and accessed; playback remains explicitly a client observation.
  byte[] audio=Files.readAllBytes(Path.of(System.getenv("NORTHSTAR_TEACHING_RECORDING")));
  var upload=recordings.upload(new RecordingController.Upload(event(),"teaching-b","teaching-b-v1","teaching-b-v1-s1",now.toString(),"audio/webm",1000,Base64.getEncoder().encodeToString(audio)));
  String rid=upload.path("id").asText();
  if(rid==null)throw new AssertionError("upload must preserve its event");
  String playback=event();recordings.playback(rid,new RecordingController.Playback(playback,"teaching-b","teaching-b-v1","teaching-b-v1-s1",300,"replay_only"));
  teaching.evidence(id,new TeachingController.Evidence(event(),"plan-b-recording",1,null,null,playback));
  assertTrue(recordings.audio(rid).getBody().length>32);
  // Existing WritingRevision implementation supplies the real parent chain.
  var writing=new WritingController(commands);
  var draft=writing.draft(new WritingController.Draft("teaching-b","teaching-b-v1","A first original response.",0));
  var first=writing.revision(new WritingController.Revision(event(),"teaching-b","teaching-b-v1","A first original response.",1,null));
  String firstId=db.queryForObject("SELECT id FROM writing_revision WHERE task_id='plan-b-writing' ORDER BY version_no DESC LIMIT 1",String.class);
  teaching.evidence(id,new TeachingController.Evidence(event(),"plan-b-writing",1,null,firstId,null));
  writing.draft(new WritingController.Draft("teaching-b","teaching-b-v1","A revised original response with clear evidence.",1));
  writing.revision(new WritingController.Revision(event(),"teaching-b","teaching-b-v1","A revised original response with clear evidence.",2,firstId));
  String secondId=db.queryForObject("SELECT id FROM writing_revision WHERE task_id='plan-b-writing' ORDER BY version_no DESC LIMIT 1",String.class);
  teaching.evidence(id,new TeachingController.Evidence(event(),"plan-b-writing",2,null,secondId,null));
  String output=db.queryForObject("SELECT o.id FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id WHERE e.writing_revision_id=?",String.class,secondId);
  assertNotNull(db.queryForObject("SELECT parent_submission_id FROM output_submission WHERE id=?",String.class,output));
  var review=new TeachingController.Assessment(event(),"manual-rubric-v1","synthetic-test-rater","manual","Test assessor observed a clearer reason in revision two.");assertEquals(CoreContent.hash(teaching.assess(output,review)),CoreContent.hash(teaching.assess(output,review)));
  assertEquals("A first original response.",db.queryForObject("SELECT raw_text FROM writing_revision WHERE id=?",String.class,firstId));
  // Independent courses and versions retain their own CAS, with idempotent response-loss replay.
  var resume=new VersionResumeController(db,commands,new StudyController(db));
  var checkpoint=new StudyController.Checkpoint("teaching-b","teaching-b-v1","teaching-b-v1-s1","writing",true,true,null,0,"segment_offset_v1",null,null,null);
  var save=new VersionResumeController.Save(event(),0,checkpoint);assertEquals(CoreContent.hash(resume.save(save)),CoreContent.hash(resume.save(save)));
  assertThrows(org.springframework.web.server.ResponseStatusException.class,()->resume.save(new VersionResumeController.Save(event(),0,checkpoint)));
  assertNotNull(resume.get("teaching-b","teaching-b-v1"));
  var report=CoreContent.JSON.valueToTree(new EvidenceReportController(db,Clock.fixed(now,ZoneOffset.UTC)).report("teaching-b","teaching-b-v1"));
  assertEquals(12,report.path("immediate").path("denominator").asInt());assertEquals(0,report.path("immediate").path("numerator").asInt());
  assertEquals("未验证",report.path("transfer").path("status").asText());
 }
}
