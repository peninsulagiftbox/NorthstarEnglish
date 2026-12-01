package local.northstar.teaching;

import java.time.*;
import java.util.*;
import local.northstar.config.AccountContext;
import java.nio.charset.StandardCharsets;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import local.northstar.catalog.VersionAccess;
import local.northstar.exercise.QuizReviewController;
import local.northstar.practice.PracticeCommands;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.web.bind.annotation.*;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Autowired;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;
import static local.northstar.practice.PracticeCommands.fail;

@RestController
public class AssessmentController {
    private final JdbcOperations db;private final PracticeCommands commands;private final QuizReviewController quiz;private final Clock clock;
    private final JsonMapper json=JsonMapper.builder().build();
    @Autowired public AssessmentController(JdbcOperations db,PracticeCommands commands,QuizReviewController quiz,ObjectProvider<Clock> clock){this(db,commands,quiz,clock.getIfAvailable(Clock::systemUTC));}
    public AssessmentController(JdbcOperations db,PracticeCommands commands,QuizReviewController quiz,Clock clock){this.db=db;this.commands=commands;this.quiz=quiz;this.clock=clock;}
    @PostMapping("/api/v1/teaching/assessments")
    public JsonNode start(@Valid @RequestBody Start body){
        return commands.command(body.eventId(),"assessment-start",body,()->{
            var t=task(body.instanceId(),body.taskId());
            var config=json.readTree(t.get("config_json").toString());
            String purpose=config.path("assessmentPurpose").asText();
            if(!Set.of("immediate","delayed","transfer").contains(purpose) || config.path("contextGroupId").asText().isBlank() || config.path("scenarioKey").asText().isBlank())throw fail(422,"任务没有正式评量配置。");
            String id=UUID.randomUUID().toString();
            db.update("INSERT INTO assessment_session(id,instance_id,task_id,event_id,purpose,started_at) VALUES (?,?,?,?,?,?)",id,body.instanceId(),body.taskId(),body.eventId(),purpose,java.sql.Timestamp.from(clock.instant()));
            return Map.of("id",id,"purpose",purpose,"questions",questions(t.get("set_id").toString()),"policyVersion",EvidencePolicy.VERSION);
        });
    }
    private List<JsonNode> questions(String set){
        return db.queryForList("SELECT question_json FROM exercise_set_item WHERE set_id=? ORDER BY ordinal",set).stream().map(row->{
            var q=(ObjectNode)json.readTree(row.get("question_json").toString());q.remove(List.of("answerKey","explanation"));return (JsonNode)q;
        }).toList();
    }
    @PostMapping("/api/v1/teaching/assessments/{id}/submissions")
    public JsonNode submit(@PathVariable String id,@Valid @RequestBody Submit body){
        return commands.command(body.eventId(),"assessment-submit:"+id,body,()->{
            var rows=db.queryForList("SELECT * FROM assessment_session WHERE id=? FOR SHARE",id);
            if(rows.size()!=1)throw fail(404,"评量会话不存在。");var session=rows.getFirst();
            if(db.queryForObject("SELECT COUNT(*) FROM assessment_submission WHERE session_id=?",Integer.class,id)>0)throw fail(409,"该评量已经交卷。");
            var task=task(session.get("instance_id").toString(),session.get("task_id").toString());
            var config=json.readTree(task.get("config_json").toString());String v=task.get("version_id").toString();
            boolean text=observed(v,"text",task.get("set_id").toString()),answer=observed(v,"answer",task.get("set_id").toString()),hint=observed(v,"hint",task.get("set_id").toString());
            String child=UUID.nameUUIDFromBytes(("assessment:"+body.eventId()).getBytes(StandardCharsets.UTF_8)).toString();
            Instant now=clock.instant();
            var result=quiz.submitDynamic(task.get("set_id").toString(),new QuizReviewController.DynamicSubmit("quiz-submit-v2",child,task.get("lesson_id").toString(),v,task.get("set_id").toString(),task.get("set_hash").toString(),body.answers(),now.toString()));
            String run=result.path("runId").asText();
            db.update("INSERT INTO assessment_submission(session_id,event_id,run_id) VALUES (?,?,?)",id,body.eventId(),run);
            for(var a:db.queryForList("SELECT a.* FROM quiz_run_item i JOIN exercise_attempt a ON a.id=i.attempt_id WHERE i.run_id=?",run)) {
                boolean first=firstIndependent(a);
                var baseline=db.queryForList("SELECT DISTINCT c.attempt_id FROM attempt_context c JOIN exercise_attempt owner_attempt ON owner_attempt.id=c.attempt_id JOIN attempt_knowledge b ON b.attempt_id=c.attempt_id JOIN attempt_knowledge n ON n.concept_id=b.concept_id AND n.attempt_id=? WHERE owner_attempt.owner_key=? AND b.role='target' AND n.role='target' AND c.purpose='immediate' AND c.exposure='confirmed' AND c.first_independent=TRUE AND c.text_observed=FALSE AND c.answer_observed=FALSE AND c.hint_used=FALSE ORDER BY c.attempt_id LIMIT 1",String.class,a.get("id"),AccountContext.requireId());
                db.update("INSERT INTO attempt_context(attempt_id,purpose,context_group_id,scenario_key,exposure,text_observed,answer_observed,hint_used,first_independent,policy_version,baseline_attempt_id,measured_at) VALUES (?,?,?,?,?,?,?,?,?,'local_evidence_v1',?,?)",a.get("id"),session.get("purpose"),config.path("contextGroupId").asText(),config.path("scenarioKey").asText(),"confirmed",text,answer,hint,first,baseline.isEmpty()?null:baseline.getFirst(),java.sql.Timestamp.from(now));
            }
            for(var item:db.queryForList("SELECT exercise_id FROM quiz_run_item WHERE run_id=?",run)) db.update("INSERT INTO assessment_observation(id,owner_key,version_id,exercise_id,kind,observed_at) VALUES (?,?,?,?,'answer',?)",UUID.randomUUID().toString(),AccountContext.requireId(),v,item.get("exercise_id"),java.sql.Timestamp.from(now));return result;
        });
    }
    private boolean observed(String version,String kind,String set){return db.queryForObject("SELECT COUNT(*) FROM assessment_observation WHERE owner_key=? AND version_id=? AND kind=? AND (exercise_id IS NULL OR exercise_id IN (SELECT exercise_id FROM exercise_set_item WHERE set_id=?))",Integer.class,AccountContext.requireId(),version,kind,set)>0;}
    private String fingerprint(JsonNode q) {
        var options=new ArrayList<String>();for(var option:q.path("options")) options.add(option.path("text").asText().strip().toLowerCase(Locale.ROOT));Collections.sort(options);
        return local.northstar.catalog.CoreContent.hash(Map.of("prompt",q.path("prompt").asText().strip().toLowerCase(Locale.ROOT),"options",options));
    }
    private boolean firstIndependent(Map<String,Object> current) {
        if(db.queryForObject("SELECT COUNT(*) FROM exercise_attempt WHERE exercise_id=? AND owner_key=?",Integer.class,current.get("exercise_id"),AccountContext.requireId())>1)return false;
        var q=db.queryForObject("SELECT payload_json FROM quiz_question WHERE exercise_id=?",String.class,current.get("exercise_id"));String key=fingerprint(json.readTree(q));
        for(var row:db.queryForList("SELECT q.payload_json FROM exercise_attempt a JOIN quiz_question q ON q.exercise_id=a.exercise_id WHERE a.owner_key=? AND (a.recorded_at<? OR (a.recorded_at=? AND a.id<?))",AccountContext.requireId(),current.get("recorded_at"),current.get("recorded_at"),current.get("id")))
            if(key.equals(fingerprint(json.readTree(row.get("payload_json").toString()))))return false;
        return true;
    }
    private Map<String,Object> task(String instance,String task){
        var rows=db.queryForList("SELECT t.*,v.lesson_id,s.set_hash FROM plan_instance i JOIN learning_task t ON t.plan_id=i.plan_id JOIN step_progress p ON p.instance_id=i.id AND p.task_id=t.id JOIN lesson_version v ON v.id=t.version_id JOIN exercise_set s ON s.id=t.set_id WHERE i.id=? AND t.id=? AND i.owner_key=?",instance,task,AccountContext.requireId());
        if(rows.size()!=1)throw fail(422,"正式评量需要本计划中的客观题任务。");var row=rows.getFirst();VersionAccess.require(db,row.get("lesson_id").toString(),row.get("version_id").toString());return row;
    }
    public record Start(@NotBlank String eventId,@NotBlank String instanceId,@NotBlank String taskId){}
    public record Submit(@NotBlank String eventId,@NotNull @Size(min=1,max=100) Map<@NotBlank String,@NotBlank String> answers){}
}
