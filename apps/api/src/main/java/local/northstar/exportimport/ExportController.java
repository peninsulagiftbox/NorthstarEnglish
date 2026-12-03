package local.northstar.exportimport;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;
import local.northstar.config.DatabaseGuard;
import local.northstar.config.AccountContext;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Logical snapshot. Binary recordings and unsynced browser buffers are explicitly separate. */
@RestController
public class ExportController {
    private static final int MAX_PAYLOAD_CHARS = 32 * 1024 * 1024;
    private static final int MAX_TABLE_ROWS = 100_000;
    private static final int MAX_DOWNLOAD_BYTES = 32 * 1024 * 1024;
    private static final String FORMAT = "northstar.snapshot.v1";
    private static final int DOWNLOAD_OVERHEAD_BYTES =
            ("{\n  \"format\": \"" + FORMAT + "\",\n  \"sha256\": \"\",\n  \"payloadJson\": \"\"\n}").length() + 64;

    private final JdbcTemplate db;
    private final JsonMapper json=JsonMapper.builder().build();
    private static final Set<String> CONTENT=Set.of("lesson_audio","audio_alignment","sentence_identity","paragraph_identity","version_sentence_map","content_validation","publication_audit","book","lesson","lesson_version","paragraph","sentence","audio_asset","content_license","exercise","knowledge_point","reading_question","reading_option","writing_task","writing_source","quiz_question","knowledge_concept","knowledge_concept_revision","knowledge_occurrence","legacy_knowledge_link","exercise_sentence","exercise_knowledge","knowledge_projection","learning_plan","learning_step","learning_task","step_dependency","step_task");
    private static final Set<String> SHARED = Set.of("exercise_set", "exercise_set_item", "flyway_schema_history", "project_identity", "import_batch", "import_entry", "import_mutex");
    private static final Set<String> CREDENTIALS = Set.of("user_account", "auth_session");
    private static final Set<String> OWNED = Set.of(
            "command_receipt", "concept_review_card", "concept_review_result", "concept_review_source", "exercise_attempt",
            "exercise_draft", "learning_evidence", "lesson_version_resume", "personal_recording", "plan_instance",
            "practice_progress", "quiz_answer", "quiz_progress", "quiz_run", "reading_answer", "reading_progress",
            "recording_observation", "review_item", "review_result", "review_source", "study_event", "study_resume",
            "study_stage", "user_setting", "vocabulary_favorite", "writing_draft", "writing_revision");
    private static final Map<String, String> CHILD_OWNERS = Map.ofEntries(
            Map.entry("step_progress", "instance_id IN (SELECT id FROM plan_instance WHERE owner_key=?)"),
            Map.entry("task_evidence", "instance_id IN (SELECT id FROM plan_instance WHERE owner_key=?)"),
            Map.entry("plan_progress_event", "instance_id IN (SELECT id FROM plan_instance WHERE owner_key=?)"),
            Map.entry("assessment_session", "instance_id IN (SELECT id FROM plan_instance WHERE owner_key=?)"),
            Map.entry("attempt_context", "attempt_id IN (SELECT id FROM exercise_attempt WHERE owner_key=?)"),
            Map.entry("attempt_knowledge", "attempt_id IN (SELECT id FROM exercise_attempt WHERE owner_key=?)"),
            Map.entry("quiz_run_item", "run_id IN (SELECT id FROM quiz_run WHERE owner_key=?)"),
            Map.entry("output_submission", "evidence_id IN (SELECT e.id FROM task_evidence e JOIN plan_instance i ON i.id=e.instance_id WHERE i.owner_key=?)"),
            Map.entry("output_assessment", "submission_id IN (SELECT o.id FROM output_submission o JOIN task_evidence e ON e.id=o.evidence_id JOIN plan_instance i ON i.id=e.instance_id WHERE i.owner_key=?)"),
            Map.entry("assessment_submission", "session_id IN (SELECT s.id FROM assessment_session s JOIN plan_instance i ON i.id=s.instance_id WHERE i.owner_key=?)"));
    public ExportController(JdbcTemplate db){this.db=db;}
    private String hash(String value){try{return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8)));}catch(Exception e){throw new IllegalStateException(e);}}
    private ResponseStatusException invalid(){return new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY,"数据包格式、版本、归属或内容基线不匹配；未导入任何数据。");}
    private Map<String,Object> tables(boolean forExport){
        var result=new TreeMap<String,Object>();
        for(String table:db.queryForList("SELECT table_name FROM information_schema.tables WHERE table_schema=DATABASE() AND table_type='BASE TABLE' ORDER BY table_name",String.class)){
            boolean credentialTable = CREDENTIALS.contains(table);
            String ownerCondition = OWNED.contains(table) ? "owner_key=?" : CHILD_OWNERS.get(table);
            // Unclassified tables, including ownerless assessment observations, are available only in full backups.
            if (ownerCondition == null && !credentialTable && !CONTENT.contains(table) && !SHARED.contains(table)) continue;
            var columns=db.queryForList("SELECT column_name FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name=? ORDER BY ordinal_position",String.class,table);
            var keys=db.queryForList("SELECT column_name FROM information_schema.key_column_usage WHERE table_schema=DATABASE() AND table_name=? AND constraint_name='PRIMARY' ORDER BY ordinal_position",String.class,table);
            if(keys.isEmpty())throw new IllegalStateException("Snapshot requires primary keys");
            String ownerFilter = ownerCondition == null ? "" : " WHERE " + ownerCondition;
            var rows=credentialTable?List.<List<String>>of():db.query("SELECT * FROM `"+table+"`"+ownerFilter+" ORDER BY "+String.join(",",keys.stream().map(k->"`"+k+"`").toList()),(rs,n)->{
                var row=new ArrayList<String>();for(int i=1;i<=columns.size();i++)row.add(rs.getString(i));return row;
            },!ownerFilter.isEmpty()?new Object[]{AccountContext.requireId()}:new Object[]{});
            if (forExport) checkExportLimit(table + " 行数", rows.size(), MAX_TABLE_ROWS);
            result.put(table,Map.of("columns",columns,"rows",rows));
        }
        return result;
    }

    static void checkPayloadLength(int length) {
        checkExportLimit("payloadJson 字符数", length, MAX_PAYLOAD_CHARS);
    }

    static void checkDownloadSize(String payload) {
        // The three ASCII field names, format, and 64 hex hash digits have fixed size
        // regardless of property order. Count the quoted payload as JSON.stringify does.
        long bytes = DOWNLOAD_OVERHEAD_BYTES;
        for (int i = 0; i < payload.length(); i++) {
            char ch = payload.charAt(i);
            bytes += switch (ch) {
                case '"', '\\', '\b', '\t', '\n', '\f', '\r' -> 2;
                default -> {
                    if (ch < 0x20) yield 6;
                    if (ch < 0x80) yield 1;
                    if (ch < 0x800) yield 2;
                    if (Character.isHighSurrogate(ch) && i + 1 < payload.length()
                            && Character.isLowSurrogate(payload.charAt(i + 1))) {
                        i++;
                        yield 4;
                    }
                    yield Character.isSurrogate(ch) ? 6 : 3;
                }
            };
        }
        checkExportLimit("下载信封 UTF-8 字节数", bytes, MAX_DOWNLOAD_BYTES);
    }

    private static void checkExportLimit(String item, long actual, int limit) {
        if (actual > limit) {
            throw new ResponseStatusException(HttpStatus.UNPROCESSABLE_ENTITY,
                    item + "超过上限，实际 " + actual + "，上限 " + limit + "。");
        }
    }

    private List<String> migrationSignature(JsonNode table) {
        var columns=new ArrayList<String>();for(var c:table.path("columns"))columns.add(c.asText());
        var result=new ArrayList<String>();
        for(var row:table.path("rows")) {
            var signature=new ArrayList<String>();
            for(String key:List.of("version","type","script","checksum","success"))signature.add(row.path(columns.indexOf(key)).toString());
            result.add(signature.toString());
        }
        Collections.sort(result);return result;
    }
    @GetMapping("/api/v1/data/export")
    @Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
    public Map<String,String> export(){
        String schema=db.queryForObject("SELECT version FROM flyway_schema_history WHERE success=1 ORDER BY installed_rank DESC LIMIT 1",String.class);
        var payload=new LinkedHashMap<String,Object>();
        payload.put("project",DatabaseGuard.PROJECT);payload.put("owner",AccountContext.requireId());payload.put("schemaVersion",schema);payload.put("exportedAt",java.time.Instant.now().toString());
        payload.put("mediaIncluded",false);payload.put("browserBuffersIncluded",false);payload.put("tables",tables(true));
        String raw=json.writeValueAsString(payload);
        checkPayloadLength(raw.length());
        checkDownloadSize(raw);
        return Map.of("format",FORMAT,"sha256",hash(raw),"payloadJson",raw);
    }
    @PostMapping("/api/v1/data/import-preview")
    @Transactional(readOnly=true,isolation=Isolation.REPEATABLE_READ)
    public Map<String,Object> preview(@RequestBody JsonNode envelope){
        if(envelope.size()!=3 || !envelope.path("format").asText().equals(FORMAT) || !envelope.path("payloadJson").isString() || envelope.path("payloadJson").asText().length()>MAX_PAYLOAD_CHARS)throw invalid();
        String raw=envelope.path("payloadJson").asText();if(!hash(raw).equals(envelope.path("sha256").asText()))throw invalid();
        JsonNode payload;try{payload=json.readTree(raw);}catch(Exception e){throw invalid();}
        if(payload.size()!=7 || !payload.path("project").asText().equals(DatabaseGuard.PROJECT) || !payload.path("owner").asText().equals(AccountContext.requireId()) || !payload.path("mediaIncluded").isBoolean() || payload.path("mediaIncluded").asBoolean() || payload.path("browserBuffersIncluded").asBoolean() || !payload.path("browserBuffersIncluded").isBoolean())throw invalid();
        try{java.time.Instant.parse(payload.path("exportedAt").asText());}catch(Exception e){throw invalid();}
        String schema=db.queryForObject("SELECT version FROM flyway_schema_history WHERE success=1 ORDER BY installed_rank DESC LIMIT 1",String.class);
        if(!schema.equals(payload.path("schemaVersion").asText()))throw invalid();
        JsonNode baseline=json.valueToTree(tables(false)),incoming=payload.path("tables");
        if(!incoming.isObject() || !incoming.propertyNames().equals(baseline.propertyNames()))throw invalid();
        var counts=new TreeMap<String,Integer>();
        for(String table:baseline.propertyNames()){
            JsonNode data=incoming.path(table);if(data.size()!=2 || !data.path("columns").equals(baseline.path(table).path("columns")) || !data.path("rows").isArray() || data.path("rows").size()>MAX_TABLE_ROWS)throw invalid();
            int width=data.path("columns").size();for(var row:data.path("rows")){if(!row.isArray() || row.size()!=width)throw invalid();for(var cell:row)if(!cell.isNull() && !cell.isString())throw invalid();}
            if((CONTENT.contains(table) || Set.of("import_batch","import_entry","import_mutex","user_account","auth_session").contains(table)) && !data.equals(baseline.path(table)))throw invalid();
            if(table.equals("flyway_schema_history") && !migrationSignature(data).equals(migrationSignature(baseline.path(table))))throw invalid();
            if(table.equals("project_identity") && (data.path("rows").size()!=1 || !data.path("rows").path(0).path(0).asText().equals(DatabaseGuard.PROJECT)))throw invalid();
            if(table.equals("user_setting") && (data.path("rows").size()!=1 || !data.path("rows").path(0).path(0).asText().equals(AccountContext.requireId())))throw invalid();
            for(int i=0;i<width;i++) {
                String column=data.path("columns").path(i).asText();
                for(var row:data.path("rows")) {
                    var cell=row.path(i);if(cell.isNull())continue;
                    if(column.equals("owner_key") && !cell.asText().equals(AccountContext.requireId()))throw invalid();
                    if(column.equals("project_key") && !cell.asText().equals(DatabaseGuard.PROJECT))throw invalid();
                    if(column.equals("event_id") || (table.equals("personal_recording") && column.equals("id"))) {
                        try{if(!UUID.fromString(cell.asText()).toString().equals(cell.asText()))throw invalid();}catch(IllegalArgumentException e){throw invalid();}
                    }
                }
            }
            counts.put(table,data.path("rows").size());
        }
        return Map.of("valid",true,"sha256",envelope.path("sha256").asText(),"tableCounts",counts,"mode","validation_only","mediaIncluded",false,"warning","学习 JSON 仅供查阅与格式预检。完整恢复请使用个人 Beta 整库备份。");
    }
}
