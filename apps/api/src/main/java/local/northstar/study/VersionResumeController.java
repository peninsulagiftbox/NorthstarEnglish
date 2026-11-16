package local.northstar.study;

import java.util.*;
import local.northstar.config.AccountContext;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import local.northstar.practice.PracticeCommands;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.web.bind.annotation.*;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import static local.northstar.practice.PracticeCommands.fail;

@RestController
public class VersionResumeController {
    private final JdbcOperations db;private final PracticeCommands commands;private final StudyController legacy;
    private final JsonMapper json=JsonMapper.builder().build();
    public VersionResumeController(JdbcOperations db,PracticeCommands commands,StudyController legacy){this.db=db;this.commands=commands;this.legacy=legacy;}
    @GetMapping("/api/v1/study/version-resume")
    public Object get(@RequestParam String lessonId,@RequestParam String versionId){
        var rows=db.queryForList("SELECT checkpoint_json,row_version,updated_at,event_id FROM lesson_version_resume WHERE owner_key=? AND lesson_id=? AND version_id=?",AccountContext.requireId(),lessonId,versionId);
        if(rows.isEmpty())return org.springframework.http.ResponseEntity.noContent().build();var r=rows.getFirst();
        var value=(tools.jackson.databind.node.ObjectNode)json.readTree(r.get("checkpoint_json").toString());value.put("rowVersion",((Number)r.get("row_version")).longValue());value.put("sourceEventId",Objects.toString(r.get("event_id"),"legacy_checkpoint"));return value;
    }
    @PostMapping("/api/v1/study/version-resume")
    public JsonNode save(@Valid @RequestBody Save body){
        return commands.command(body.eventId(),"version-resume",body,()->{
            var c=body.checkpoint();legacy.validate(c);
            var rows=db.queryForList("SELECT row_version FROM lesson_version_resume WHERE owner_key=? AND version_id=? FOR UPDATE",AccountContext.requireId(),c.versionId());
            long actual=rows.isEmpty()?0:((Number)rows.getFirst().get("row_version")).longValue();
            if(actual!=body.expectedVersion())throw fail(412,"同版本位置已被另一页面更新；本机待同步位置仍保留，请核对后选择。");
            if(actual==0)db.update("INSERT INTO lesson_version_resume(owner_key,lesson_id,version_id,checkpoint_json,row_version,event_id,updated_at) VALUES (?,?,?,?,1,?,UTC_TIMESTAMP(3))",AccountContext.requireId(),c.lessonId(),c.versionId(),json.writeValueAsString(c),body.eventId());
            else if(db.update("UPDATE lesson_version_resume SET checkpoint_json=?,row_version=row_version+1,event_id=?,updated_at=UTC_TIMESTAMP(3) WHERE owner_key=? AND version_id=? AND row_version=?",json.writeValueAsString(c),body.eventId(),AccountContext.requireId(),c.versionId(),actual)!=1)throw fail(412,"位置版本冲突。");
            var global=db.queryForList("SELECT row_version FROM study_resume WHERE owner_key=? FOR UPDATE",AccountContext.requireId());
            long revision=global.isEmpty()?0:((Number)global.getFirst().get("row_version")).longValue();
            legacy.save(c,"\""+revision+"\"");
            return Map.of("rowVersion",actual+1,"eventId",body.eventId());
        });
    }
    public record Save(@NotBlank String eventId,@Min(0) long expectedVersion,@NotNull @Valid StudyController.Checkpoint checkpoint){}
}
