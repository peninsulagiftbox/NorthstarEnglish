package local.northstar.knowledge;

import static org.junit.jupiter.api.Assertions.*;
import java.util.*;

// QA-EXEC R3 harness (NOT part of the frozen candidate): copies the fixture-building
// steps of ConceptReviewIntegrationTest (fixture/exercises/registrations) verbatim,
// leaves all data in place on the isolated QA database, and performs NO cleanup.
// Copy source: apps/api/src/test/java/local/northstar/knowledge/ConceptReviewIntegrationTest.java
// at candidate manifest hash 087f849df28d66d1c80d48e5328322c3c385c152ea3ea65313e87b5f4703b787.
public class QaD02FixtureSetupTest {
    private static final String A="cr-a",B="cr-b",AV="cr-a-v1",BV="cr-b-v1";
    private final tools.jackson.databind.json.JsonMapper mapper=tools.jackson.databind.json.JsonMapper.builder().build();
    private org.springframework.jdbc.core.JdbcTemplate admin;

    @org.junit.jupiter.api.Test
    @org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable(named="NORTHSTAR_DB_TEST",matches="1")
    void buildFixtureAndLeaveInPlace() throws Exception {
        var app=new org.springframework.boot.builder.SpringApplicationBuilder(local.northstar.NorthstarApplication.class)
            .run("--server.port=0");
        try {
            admin=new org.springframework.jdbc.core.JdbcTemplate(app.getBean(org.flywaydb.core.Flyway.class).getConfiguration().getDataSource());
            assertEquals(System.getenv("NORTHSTAR_EXPECTED_DB_UUID"),
                admin.queryForObject("SELECT @@server_uuid",String.class).toLowerCase());
            fixture(A,1,4,java.util.Map.of(3,"The bank opens beside the garden gate."));
            fixture(B,1,3,java.util.Map.of(2,"The bank keeps the town's money safe."));
            exercises();
            var cli=app.getBean(KnowledgeRegistrationCli.class);
            assertEquals("REGISTERED",cli.register(mapper.readTree(registerA())).get("code"));
            assertEquals("REGISTERED",cli.register(mapper.readTree(registerB())).get("code"));
            System.out.println("QA-FIXTURE-READY");
        } finally {
            try { app.close(); } catch (RuntimeException | Error ignored) {}
        }
    }

    private void exercises() {
        admin.update("INSERT INTO knowledge_point(id,lesson_id,version_id,sentence_id,term,meaning,usage_note,example_text) VALUES ('cr-kp-3',?,?,?,'bank','bank','bank','bank')",A,AV,AV+"-s3");
        admin.update("INSERT INTO knowledge_point(id,lesson_id,version_id,sentence_id,term,meaning,usage_note,example_text) VALUES ('cr-kp-2',?,?,?,'bank','bank','bank','bank')",B,BV,BV+"-s2");
        admin.update("INSERT INTO knowledge_point(id,lesson_id,version_id,sentence_id,term,meaning,usage_note,example_text) VALUES ('cr-kp-3b',?,?,?,'bank','bank','bank','bank')",B,BV,BV+"-s3");
        admin.update("INSERT INTO exercise(id,lesson_id,version_id,sentence_id,kind,algorithm_version) VALUES ('cr-read-1',?,?,?,'reading_choice','reading_choice_v1')",A,AV,AV+"-s3");
        admin.update("INSERT INTO exercise(id,lesson_id,version_id,sentence_id,kind,algorithm_version) VALUES (?, ?,?,?,'dictation','english_token_v1')",AV+"-s3-dictation",A,AV,AV+"-s3");
        admin.update("INSERT INTO exercise(id,lesson_id,version_id,sentence_id,kind,algorithm_version) VALUES ('cr-read-2',?,?,?,'reading_choice','reading_choice_v1')",B,BV,BV+"-s2");
        admin.update("INSERT INTO exercise(id,lesson_id,version_id,sentence_id,kind,algorithm_version) VALUES ('cr-read-3',?,?,?,'reading_choice','reading_choice_v1')",B,BV,BV+"-s3");
        readingQuestion("cr-read-1","cr-kp-3",AV,"s3","cr1-b","bank 金融含义。","cr1-a","cr1-b","cr1-c");
        readingQuestion("cr-read-2","cr-kp-2",BV,"s2","cr2-b","bank 金融含义。","cr2-a","cr2-b","cr2-c");
        readingQuestion("cr-read-3","cr-kp-3b",BV,"s3","cr3-b","river bank 河岸含义。","cr3-a","cr3-b","cr3-c");
    }
    private void readingQuestion(String exercise,String point,String version,String suffix,String answerKey,String explanation,String... options) {
        var payload=mapper.createObjectNode().put("id",exercise).put("prompt","选择正确含义").put("answerKey",answerKey).put("explanation",explanation);
        var array=payload.putArray("options");
        for(String option:options)array.add(mapper.createObjectNode().put("id",option).put("text",option+" text"));
        admin.update("INSERT INTO reading_question(exercise_id,version_id,sentence_id,knowledge_point_id,payload_json) VALUES (?,?,?,?,?)",exercise,version,version+"-"+suffix,point,payload.toString());
        for(String option:options)admin.update("INSERT INTO reading_option(id,exercise_id) VALUES (?,?)",option,exercise);
    }
    private void fixture(String id,int paragraphs,int count,java.util.Map<Integer,String> texts) throws Exception {
        byte[] tone=java.nio.file.Files.readAllBytes(java.nio.file.Path.of(java.util.Objects.requireNonNull(System.getenv("NORTHSTAR_TEST_AUDIO"))));
        admin.update("INSERT INTO content_license(id,source_type,source_ref,review_status,details_json) VALUES (?,'original',?,'confirmed','{}')",id+"-license","self-authored concept-review fixture "+id+" text and synthetic tone");
        admin.update("INSERT INTO lesson(id,slug,kind,availability) VALUES (?,?,'original_demo','available')",id,id);
        String version=id+"-v1";
        var payload=mapper.createObjectNode().put("id",id).put("versionId",version).put("title","Concept Review Fixture "+id.toUpperCase())
            .put("explanationLabel","本地预置测试讲解").put("audioLabel","原创合成测试音 · 非朗读/非发音示范");
        String hash=local.northstar.catalog.ContentPackage.sha256(payload.toString().getBytes(java.nio.charset.StandardCharsets.UTF_8));
        admin.update("INSERT INTO lesson_version(id,lesson_id,version_no,license_id,content_sha256,manifest_sha256,payload_json,publication_state,release_ready) VALUES (?,?,1,?,?,?,?,'published',TRUE)",
            version,id,id+"-license",hash,hash,payload.toString());
        admin.update("UPDATE lesson SET current_version_id=? WHERE id=?",version,id);
        for(int n=1;n<=paragraphs;n++) {
            String identity=java.util.UUID.randomUUID().toString();
            admin.update("INSERT INTO paragraph_identity(id,lesson_id,registry_key) VALUES (?,?,?)",identity,id,identity);
            admin.update("INSERT INTO paragraph(id,version_id,stable_key,sequence_no,lesson_id,identity_id) VALUES (?,?,?,?,?,?)",version+"-p"+n,version,"paragraph-"+n,n,id,identity);
        }
        for(int n=1;n<=count;n++) {
            String identity=java.util.UUID.randomUUID().toString();
            admin.update("INSERT INTO sentence_identity(id,lesson_id,registry_key) VALUES (?,?,?)",identity,id,identity);
            String asset=version+"-a"+n,key=id+"/version-1/sounds/utterance-"+n+".mp3";
            java.nio.file.Path target=java.nio.file.Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT"),key);
            java.nio.file.Files.createDirectories(target.getParent());java.nio.file.Files.write(target,tone);
            admin.update("INSERT INTO audio_asset(id,lesson_version_id,license_id,source_kind,storage_key,mime_type,byte_size,duration_ms,sha256,status) VALUES (?,?,?,'original_tts',?,'audio/mpeg',?,2000,?,'ready')",
                asset,version,id+"-license",key,tone.length,local.northstar.catalog.ContentPackage.sha256(tone));
            admin.update("INSERT INTO sentence(id,lesson_id,lesson_version_id,stable_key,sequence_no,speaker,text,translation,explanation,focus,audio_asset_id,start_ms,end_ms,paragraph_id,identity_id) VALUES (?,?,?,?,?,'Tester',?,'原创测试句','本地预置讲解','test',?,0,2000,?,?)",
                version+"-s"+n,id,version,"line-"+n,n,texts.getOrDefault(n,"Test line "+n+" of "+id+"."),asset,version+"-p1",identity);
        }
    }
    private String registerA() {
        return """
            {"versionId":"%s","reviewer":"automation-review","concepts":[
              {"id":"cr-bank-fin","kind":"vocabulary","canonicalKey":"bank","senseKey":"cr-money","revisions":[{"id":"rv-cr-bank","revisionNo":1,"displayName":"bank — financial institution","explanation":"存款与银行机构含义（D02夹具）","sourceRef":"fixture","reviewStatus":"confirmed","reviewedAt":"2026-11-01T00:00:00Z"}]}],
             "occurrences":[{"id":"cr-oc-bank-a","revisionId":"rv-cr-bank","scope":"sentence","sentenceId":"%s-s3","usage":{}}],
             "exerciseSentences":[
              {"exerciseId":"cr-read-1","sentenceId":"%s-s3","role":"primary"},
              {"exerciseId":"%s-s3-dictation","sentenceId":"%s-s3","role":"primary"}],
             "exerciseKnowledge":[
              {"exerciseId":"cr-read-1","occurrenceId":"cr-oc-bank-a","role":"target"},
              {"exerciseId":"%s-s3-dictation","occurrenceId":"cr-oc-bank-a","role":"target"}]}
            """.formatted(AV,AV,AV,AV,AV,AV,AV);
    }
    private String registerB() {
        return """
            {"versionId":"%s","reviewer":"automation-review","concepts":[
              {"id":"cr-bank-riv","kind":"vocabulary","canonicalKey":"bank","senseKey":"cr-river","revisions":[{"id":"rv-cr-river","revisionNo":1,"displayName":"bank — riverside","explanation":"河岸含义（D02夹具）","sourceRef":"fixture","reviewStatus":"confirmed","reviewedAt":"2026-11-01T00:00:00Z"}]}],
             "occurrences":[
              {"id":"cr-oc-bank-b","revisionId":"rv-cr-bank","scope":"sentence","sentenceId":"%s-s2","usage":{}},
              {"id":"cr-oc-riv","revisionId":"rv-cr-river","scope":"sentence","sentenceId":"%s-s3","usage":{}}],
             "exerciseSentences":[
              {"exerciseId":"cr-read-2","sentenceId":"%s-s2","role":"primary"},
              {"exerciseId":"cr-read-3","sentenceId":"%s-s3","role":"primary"}],
             "exerciseKnowledge":[
              {"exerciseId":"cr-read-2","occurrenceId":"cr-oc-bank-b","role":"target"},
              {"exerciseId":"cr-read-3","occurrenceId":"cr-oc-riv","role":"target"}]}
            """.formatted(BV,BV,BV,BV,BV);
    }
}
