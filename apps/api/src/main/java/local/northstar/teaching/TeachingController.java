package local.northstar.teaching;

import java.util.*;
import local.northstar.config.AccountContext;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import local.northstar.catalog.VersionAccess;
import local.northstar.practice.PracticeCommands;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import static local.northstar.practice.PracticeCommands.fail;

@RestController
public class TeachingController {
    private final JdbcOperations db;
    private final PracticeCommands commands;
    private final local.northstar.practice.RecordingController recordings;
    private final JsonMapper json=JsonMapper.builder().build();
    public TeachingController(JdbcOperations db,PracticeCommands commands,local.northstar.practice.RecordingController recordings){this.db=db;this.commands=commands;this.recordings=recordings;}
    @GetMapping("/api/v1/teaching/plans")
    public Object plan(@RequestParam String lessonId,@RequestParam String versionId){
        VersionAccess.require(db,lessonId,versionId);
        var rows=db.queryForList("SELECT p.* FROM learning_plan p JOIN lesson_version v ON v.id=p.version_id WHERE v.lesson_id=? AND v.id=?",lessonId,versionId);
        if(rows.isEmpty())return Map.of("available",false,"message","完整教学计划未验收");
        var p=rows.getFirst();
        return Map.of("available",true,"plan",json.readTree(p.get("payload_json").toString()),"tasks",tasks(p.get("id").toString()),
            "instances",db.queryForList("SELECT id,selection_hash AS selectionHash,created_at AS createdAt FROM plan_instance WHERE plan_id=? AND owner_key=? ORDER BY created_at DESC,id LIMIT 100",p.get("id"),AccountContext.requireId()));
    }
    private List<JsonNode> tasks(String plan){return db.queryForList("SELECT config_json FROM learning_task WHERE plan_id=? ORDER BY id",plan).stream().map(r->json.readTree(r.get("config_json").toString())).toList();}
    @PostMapping("/api/v1/teaching/instances")
    public JsonNode create(@Valid @RequestBody Selection body){
        return commands.command(body.eventId(),"teaching-selection",body,()->{
            var p=one("SELECT p.*,v.lesson_id FROM learning_plan p JOIN lesson_version v ON v.id=p.version_id WHERE p.id=?",body.planId());
            VersionAccess.require(db,p.get("lesson_id").toString(),p.get("version_id").toString());
            var selected=new TreeMap<String,Boolean>();
            for(var row:db.queryForList("SELECT task_id,MAX(required) AS required FROM step_task WHERE plan_id=? GROUP BY task_id",body.planId()))
                if(Boolean.TRUE.equals(row.get("required")) || row.get("required") instanceof Number n && n.intValue()==1)selected.put(row.get("task_id").toString(),true);
            var all=new HashSet<>(db.queryForList("SELECT id FROM learning_task WHERE plan_id=?",String.class,body.planId()));
            if(!all.containsAll(body.selectedTaskIds()) || new HashSet<>(body.selectedTaskIds()).size()!=body.selectedTaskIds().size())throw fail(422,"选做任务不属于本计划或重复。");
            for(String task:body.selectedTaskIds())selected.putIfAbsent(task,false);
            var snapshot=Map.of("tasks",selected,"planId",body.planId(),"versionId",p.get("version_id"));
            String hash=local.northstar.catalog.CoreContent.hash(snapshot),id=UUID.randomUUID().toString();
            db.update("INSERT INTO plan_instance(id,owner_key,plan_id,version_id,selection_json,selection_hash,event_id) VALUES (?,?,?,?,?,?,?)",id,AccountContext.requireId(),body.planId(),p.get("version_id"),json.writeValueAsString(snapshot),hash,body.eventId());
            selected.forEach((task,required)->db.update("INSERT INTO step_progress(instance_id,plan_id,version_id,task_id,required) VALUES (?,?,?,?,?)",id,body.planId(),p.get("version_id"),task,required));
            return instance(id);
        });
    }
    @GetMapping("/api/v1/teaching/instances/{id}")
    public Object instance(@PathVariable String id){
        var i=one("SELECT id,plan_id AS planId,version_id AS versionId,selection_json AS selectionSnapshot,selection_hash AS selectionHash,created_at AS createdAt FROM plan_instance WHERE id=? AND owner_key=?",id,AccountContext.requireId());
        var rows=db.queryForList("SELECT p.task_id AS taskId,p.required,p.state,p.row_version AS rowVersion,t.kind,t.config_json AS config,(SELECT COUNT(*) FROM task_evidence e WHERE e.instance_id=p.instance_id AND e.task_id=p.task_id) AS evidenceCount FROM step_progress p JOIN learning_task t ON t.plan_id=p.plan_id AND t.id=p.task_id WHERE p.instance_id=? ORDER BY p.required DESC,p.task_id",id);
        long denominator=rows.stream().filter(r->Boolean.TRUE.equals(r.get("required"))).count();
        long numerator=rows.stream().filter(r->Boolean.TRUE.equals(r.get("required")) && "practiced".equals(r.get("state")) && complete(id,r.get("taskId").toString())).count();
        var result=new LinkedHashMap<String,Object>(i);result.put("tasks",rows);result.put("numerator",numerator);result.put("denominator",denominator);result.put("completionLabel",denominator==0?"无必需练习":numerator+" / "+denominator);return result;
    }
    @PostMapping("/api/v1/teaching/instances/{id}/events")
    public JsonNode progress(@PathVariable String id,@Valid @RequestBody Progress body){
        if(!Set.of("in_progress","skipped","paused").contains(body.state()))throw fail(422,"不能直接上报已练习；需要真实证据。");
        return commands.command(body.eventId(),"teaching-progress:"+id,body,()->{
            var p=locked(id,body.taskId(),body.expectedVersion());
            if(body.state().equals("in_progress"))dependencies(id,p.get("plan_id").toString(),body.taskId());
            transition(id,body.taskId(),p,body.state(),body.eventId());return instance(id);
        });
    }
    @PostMapping("/api/v1/teaching/instances/{id}/evidence")
    public JsonNode evidence(@PathVariable String id,@Valid @RequestBody Evidence body){
        if((body.attemptId()!=null?1:0)+(body.writingRevisionId()!=null?1:0)+(body.recordingEventId()!=null?1:0)!=1)throw fail(422,"证据必须恰好绑定一个真实来源。");
        return commands.command(body.eventId(),"teaching-evidence:"+id,body,()->{
            var p=locked(id,body.taskId(),body.expectedVersion());
            dependencies(id,p.get("plan_id").toString(),body.taskId());
            if(body.recordingEventId()!=null) {
                var source=one("SELECT recording_id FROM recording_observation WHERE event_id=?",body.recordingEventId());
                try { recordings.audio(source.get("recording_id").toString()); } catch(Exception e){throw fail(422,"录音媒体不可访问，不能新增完成证据。");}
            }
            if(body.attemptId()!=null)one("SELECT id FROM exercise_attempt WHERE id=? AND owner_key=?",body.attemptId(),AccountContext.requireId());
            if(body.writingRevisionId()!=null)one("SELECT id FROM writing_revision WHERE id=? AND owner_key=?",body.writingRevisionId(),AccountContext.requireId());
            String eid=UUID.randomUUID().toString();
            try {db.update("INSERT INTO task_evidence(id,instance_id,plan_id,task_id,version_id,attempt_id,writing_revision_id,recording_event_id,event_id) VALUES (?,?,?,?,?,?,?,?,?)",eid,id,p.get("plan_id"),body.taskId(),p.get("version_id"),body.attemptId(),body.writingRevisionId(),body.recordingEventId(),body.eventId());}
            catch(org.springframework.dao.DataAccessException error){throw fail(422,"来源已绑定、类型或课程版本不匹配。");}
            if(body.writingRevisionId()!=null || body.recordingEventId()!=null) {
                String parent=null;
                if(body.writingRevisionId()!=null) {
                    var parents=db.queryForList("SELECT o.id FROM writing_revision r JOIN task_evidence e ON e.writing_revision_id=r.parent_revision_id JOIN output_submission o ON o.evidence_id=e.id WHERE r.id=? AND e.instance_id=? AND e.task_id=?",body.writingRevisionId(),id,body.taskId());
                    if(!parents.isEmpty())parent=parents.getFirst().get("id").toString();
                }
                db.update("INSERT INTO output_submission(id,evidence_id,parent_submission_id) VALUES (?,?,?)",UUID.randomUUID().toString(),eid,parent);
            }
            transition(id,body.taskId(),p,complete(id,body.taskId())?"practiced":"in_progress",body.eventId());return instance(id);
        });
    }
    private Map<String,Object> locked(String id,String task,long expected){
        one("SELECT id FROM plan_instance WHERE id=? AND owner_key=?",id,AccountContext.requireId());
        var p=one("SELECT * FROM step_progress WHERE instance_id=? AND task_id=? FOR UPDATE",id,task);
        VersionAccess.require(db,db.queryForObject("SELECT lesson_id FROM lesson_version WHERE id=?",String.class,p.get("version_id")),p.get("version_id").toString());
        if(((Number)p.get("row_version")).longValue()!=expected)throw fail(412,"另一页面已更新任务，请重新读取；本机待提交记录保留。");return p;
    }
    private void transition(String id,String task,Map<String,Object> p,String state,String event){
        db.update("INSERT INTO plan_progress_event(event_id,instance_id,task_id,previous_state,state,previous_version) VALUES (?,?,?,?,?,?)",event,id,task,p.get("state"),state,p.get("row_version"));
        if(db.update("UPDATE step_progress SET state=?,row_version=row_version+1 WHERE instance_id=? AND task_id=? AND row_version=?",state,id,task,p.get("row_version"))!=1)throw fail(412,"任务版本冲突。");
    }
    private void dependencies(String id,String plan,String task){
        var deps=db.queryForList("SELECT DISTINCT x.task_id FROM step_task s JOIN step_dependency d ON d.plan_id=s.plan_id AND d.step_id=s.step_id JOIN step_task x ON x.plan_id=d.plan_id AND x.step_id=d.prerequisite_id WHERE s.plan_id=? AND s.task_id=? AND x.task_id<>?",String.class,plan,task,task);
        for(String dep:deps)if(db.queryForObject("SELECT COUNT(*) FROM step_progress WHERE instance_id=? AND task_id=? AND state='practiced'",Integer.class,id,dep)!=1 || !complete(id,dep))throw fail(409,"请先完成有依赖的任务；跳过不算完成。");
    }
    private boolean complete(String instance,String task){
        var rows=db.queryForList("SELECT t.kind,t.set_id FROM step_progress p JOIN learning_task t ON t.plan_id=p.plan_id AND t.id=p.task_id WHERE p.instance_id=? AND p.task_id=?",instance,task);
        if(rows.isEmpty())return false;var t=rows.getFirst();
        int actual=db.queryForObject("SELECT COUNT(DISTINCT COALESCE(a.exercise_id,e.writing_revision_id,e.recording_event_id)) FROM task_evidence e LEFT JOIN exercise_attempt a ON a.id=e.attempt_id WHERE e.instance_id=? AND e.task_id=?",Integer.class,instance,task);
        int needed=t.get("kind").equals("exercise_set")?db.queryForObject("SELECT COUNT(*) FROM exercise_set_item WHERE set_id=?",Integer.class,t.get("set_id")):1;
        return needed>0 && actual>=needed;
    }
    @GetMapping("/api/v1/teaching/instances/{id}/sources")
    public Object sources(@PathVariable String id,@RequestParam String taskId){
        var t=one("SELECT t.* FROM learning_task t JOIN plan_instance i ON i.plan_id=t.plan_id WHERE i.id=? AND t.id=? AND i.owner_key=?",id,taskId,AccountContext.requireId());
        return switch(t.get("kind").toString()) {
            case "exercise_set"->db.queryForList("SELECT a.id,a.exercise_id AS exerciseId,a.correct,a.recorded_at AS createdAt FROM exercise_attempt a JOIN exercise_set_item x ON x.exercise_id=a.exercise_id AND x.version_id=a.version_id WHERE x.set_id=? AND a.owner_key=? ORDER BY a.recorded_at DESC,a.id LIMIT 100",t.get("set_id"),AccountContext.requireId());
            case "writing"->db.queryForList("SELECT id,version_no AS versionNo,parent_revision_id AS parentRevisionId,created_at AS createdAt FROM writing_revision WHERE task_id=? AND owner_key=? ORDER BY version_no DESC LIMIT 100",t.get("writing_task_id"),AccountContext.requireId());
            default->db.queryForList("SELECT o.event_id AS id,r.sentence_id AS sentenceId,r.id AS recordingId,o.created_at AS createdAt FROM recording_observation o JOIN personal_recording r ON r.id=o.recording_id WHERE r.version_id=? AND r.owner_key=? AND r.status='ready' AND JSON_CONTAINS(?,JSON_QUOTE(r.sentence_id),'$.sourceSentenceIds') ORDER BY o.created_at DESC,o.event_id LIMIT 100",t.get("version_id"),AccountContext.requireId(),t.get("config_json").toString());
        };
    }
    @GetMapping("/api/v1/teaching/outputs")
    public Object outputs(@RequestParam String instanceId){
        one("SELECT id FROM plan_instance WHERE id=? AND owner_key=?",instanceId,AccountContext.requireId());
        return db.queryForList("SELECT o.id,e.task_id AS taskId,e.writing_revision_id AS writingRevisionId,e.recording_event_id AS recordingEventId,o.parent_submission_id AS parentSubmissionId,o.created_at AS createdAt,(SELECT COUNT(*) FROM output_assessment a WHERE a.submission_id=o.id) AS assessmentCount FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id WHERE e.instance_id=? ORDER BY o.created_at DESC,o.id LIMIT 100",instanceId);
    }
    @GetMapping("/api/v1/teaching/outputs/{id}/assessments")
    public Object assessments(@PathVariable String id){one("SELECT o.id FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id JOIN plan_instance i ON i.id=e.instance_id WHERE o.id=? AND i.owner_key=?",id,AccountContext.requireId());return db.queryForList("SELECT id,rubric_version AS rubricVersion,rater,assessment_type AS assessmentType,assessment_payload AS assessmentPayload,assessed_at AS assessedAt FROM output_assessment WHERE submission_id=? ORDER BY assessed_at DESC,id LIMIT 100",id);}
    @PostMapping("/api/v1/teaching/outputs/{id}/assessments")
    public JsonNode assess(@PathVariable String id,@Valid @RequestBody Assessment body){
        if(!Set.of("self","manual").contains(body.assessmentType()))throw fail(422,"仅支持标记来源的人工或自评。");
        return commands.command(body.eventId(),"teaching-assessment:"+id,body,()->{
            one("SELECT o.id FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id JOIN plan_instance i ON i.id=e.instance_id WHERE o.id=? AND i.owner_key=?",id,AccountContext.requireId());
            String aid=UUID.randomUUID().toString();db.update("INSERT INTO output_assessment(id,submission_id,event_id,rubric_version,rater,assessment_type,assessment_payload,assessed_at) VALUES (?,?,?,?,?,?,?,UTC_TIMESTAMP(3))",aid,id,body.eventId(),body.rubricVersion(),body.rater(),body.assessmentType(),json.writeValueAsString(Map.of("comment",body.comment())));return Map.of("id",aid,"assessmentType",body.assessmentType());
        });
    }
    private Map<String,Object> one(String sql,Object... args){var rows=db.queryForList(sql,args);if(rows.size()!=1)throw fail(404,"学习对象不存在。");return rows.getFirst();}
    public record Selection(@NotBlank String eventId,@NotBlank @Size(max=64) String planId,@NotNull @Size(max=100) List<@NotBlank String> selectedTaskIds){}
    public record Progress(@NotBlank String eventId,@NotBlank String taskId,@Min(1) long expectedVersion,@NotBlank String state){}
    public record Evidence(@NotBlank String eventId,@NotBlank String taskId,@Min(1) long expectedVersion,String attemptId,String writingRevisionId,String recordingEventId){}
    public record Assessment(@NotBlank String eventId,@NotBlank @Size(max=64) String rubricVersion,@NotBlank @Size(max=128) String rater,@NotBlank String assessmentType,@NotBlank @Size(max=8000) String comment){}
}
