package local.northstar.teaching;

import java.util.*;
import org.springframework.jdbc.core.JdbcOperations;
import tools.jackson.databind.JsonNode;
import local.northstar.catalog.CoreContent;

/** Immutable teaching configuration; runtime progress never changes this snapshot. */
public final class TeachingPlan {
    public static final String PROFILE="northstar.content.teaching.v1";
    private TeachingPlan() {}
    public static List<String> validate(JsonNode content) {
        var errors=new ArrayList<String>();
        var plan=content.path("learningPlan");
        var tasks=index(content.path("learningTasks"),"taskId",errors);
        var steps=index(plan.path("steps"),"stepId",errors);
        var objectives=index(plan.path("objectives"),"objectiveId",errors);
        var sets=index(content.path("exerciseSets"),"id",errors);
        var sources=index(content.path("sentences"),"id",errors);
        var phases=new HashSet<String>();
        var covered=new HashSet<String>();
        if(steps.isEmpty() || objectives.isEmpty() || tasks.isEmpty()) errors.add("TEACHING_EMPTY");
        var purposes=new HashSet<String>();
        for(var set:sets.values())if(!purposes.add(set.path("purpose").asText()))errors.add("DUPLICATE_SET_PURPOSE");
        if(!purposes.contains("practice"))errors.add("DEFAULT_PRACTICE_SET_REQUIRED");
        if(tasks.values().stream().filter(t->t.path("kind").asText().equals("writing")).count()>1)errors.add("ONE_WRITING_TASK_PER_VERSION");
        for(var t:tasks.values()) {
            if(!t.path("versionId").equals(content.path("version").path("id"))) errors.add("TASK_VERSION");
            String kind=t.path("kind").asText(),rule=t.path("evidenceRule").asText();
            if(kind.equals("exercise_set")) {
                if(!sets.containsKey(t.path("setId").asText()) || !rule.equals("all_exercises_submitted")) errors.add("TASK_SET");
                if(!t.path("assessmentPurpose").isMissingNode() && (t.path("contextGroupId").asText().isBlank() || t.path("scenarioKey").asText().isBlank()))errors.add("ASSESSMENT_CONTEXT");
            } else if(kind.equals("writing")) {
                if(!rule.equals("submitted_revision") || t.path("prompt").asText().isBlank()) errors.add("TASK_WRITING");
            } else if(kind.equals("recording_output")) {
                if(!rule.equals("recording_playback"))errors.add("TASK_RECORDING");
            } else errors.add("TASK_KIND");
            if(!kind.equals("exercise_set")) {
                if(t.path("sourceSentenceIds").isEmpty()) errors.add("OUTPUT_SOURCE");
                for(var s:t.path("sourceSentenceIds")) if(!sources.containsKey(s.asText()))errors.add("OUTPUT_SOURCE");
            }
        }
        for(var step:steps.values()) {
            String phase=step.path("phase").asText(); phases.add(phase);
            for(var o:step.path("objectiveIds")) {
                if(!objectives.containsKey(o.asText()))errors.add("OBJECTIVE_REFERENCE"); else covered.add(o.asText());
            }
            if(step.path("taskRefs").isEmpty())errors.add("STEP_NO_TASK");
            for(var ref:step.path("taskRefs"))if(!tasks.containsKey(ref.asText()))errors.add("TASK_REFERENCE");
            for(var dep:step.path("prerequisiteStepIds")) {
                var target=steps.get(dep.asText());
                if(target==null)errors.add("DEPENDENCY_REFERENCE");
                else if(step.path("required").asBoolean() && !target.path("required").asBoolean())errors.add("REQUIRED_OPTIONAL_DEPENDENCY");
            }
            if(!"all_task_evidence".equals(step.path("completionRule").asText()))errors.add("COMPLETION_RULE");
            if(phase.equals("feedback")) {
                var refs=step.path("feedbackTaskRefs");
                if(refs.isEmpty()) errors.add("FEEDBACK_REFERENCE");
                for(var ref:refs) if(!tasks.containsKey(ref.asText()))errors.add("FEEDBACK_REFERENCE");
            }
            if(phase.equals("delayed"))for(var ref:step.path("taskRefs")) {
                var task=tasks.get(ref.asText());
                if(task==null || !task.path("assessmentPurpose").asText().equals("delayed"))errors.add("DELAYED_TASK_REQUIRED");
            }
            if(phase.equals("delayed") && (!step.path("policyVersion").asText().equals("local_evidence_v1")
                || !Set.of("24_72h","day7").contains(step.path("window").asText())))errors.add("DELAYED_POLICY");
        }
        if(!covered.containsAll(objectives.keySet()))errors.add("OBJECTIVE_UNCOVERED");
        if(!phases.containsAll(Set.of("output","feedback","delayed")))errors.add("INCOMPLETE_LOOP");
        for(String phase:Set.of("diagnostic","comprehension","intensive","practice"))
            if(!phases.contains(phase) && plan.path("omittedPhases").path(phase).asText().isBlank())errors.add("OMITTED_PHASE_REASON");
        var visited=new HashSet<String>();var active=new HashSet<String>();
        for(String id:steps.keySet()) if(cycle(id,steps,visited,active)) {errors.add("DEPENDENCY_CYCLE");break;}
        return List.copyOf(new LinkedHashSet<>(errors));
    }
    private static Map<String,JsonNode> index(JsonNode nodes,String key,List<String> errors) {
        var result=new LinkedHashMap<String,JsonNode>();
        for(var node:nodes)if(result.put(node.path(key).asText(),node)!=null)errors.add("DUPLICATE_"+key.toUpperCase(Locale.ROOT));
        return result;
    }
    private static boolean cycle(String id,Map<String,JsonNode> steps,Set<String> visited,Set<String> active) {
        if(active.contains(id))return true;
        if(!visited.add(id))return false;
        active.add(id);
        if(steps.containsKey(id)) for(var dep:steps.get(id).path("prerequisiteStepIds"))if(cycle(dep.asText(),steps,visited,active))return true;
        active.remove(id);return false;
    }
    public static void insert(JdbcOperations db,JsonNode content) {
        var plan=content.path("learningPlan");String p=plan.path("planId").asText(),v=content.path("version").path("id").asText(),lesson=content.path("lesson").path("id").asText();
        db.update("INSERT INTO learning_plan(id,version_id,plan_version,payload_hash,payload_json) VALUES (?,?,?,?,?)",p,v,plan.path("planVersion").asInt(),CoreContent.hash(plan),plan.toString());
        for(var task:content.path("learningTasks")) {
            String id=task.path("taskId").asText(),kind=task.path("kind").asText();
            if(kind.equals("writing")) {
                db.update("INSERT INTO writing_task(id,lesson_id,version_id,prompt) VALUES (?,?,?,?)",id,lesson,v,task.path("prompt").asText());
                for(var s:task.path("sourceSentenceIds"))db.update("INSERT INTO writing_source(task_id,version_id,sentence_id) VALUES (?,?,?)",id,v,s.asText());
            }
            db.update("INSERT INTO learning_task(plan_id,id,version_id,kind,set_id,writing_task_id,config_json) VALUES (?,?,?,?,?,?,?)",p,id,v,kind,
                kind.equals("exercise_set")?task.path("setId").asText():null,kind.equals("writing")?id:null,task.toString());
        }
        int ordinal=0;
        for(var step:plan.path("steps")) {
            String id=step.path("stepId").asText();
            db.update("INSERT INTO learning_step(plan_id,id,phase,required,ordinal,config_json) VALUES (?,?,?,?,?,?)",p,id,step.path("phase").asText(),step.path("required").asBoolean(),++ordinal,step.toString());
            for(var t:step.path("taskRefs"))db.update("INSERT INTO step_task(plan_id,step_id,task_id,required) VALUES (?,?,?,?)",p,id,t.asText(),step.path("required").asBoolean());
        }
        for(var step:plan.path("steps"))for(var d:step.path("prerequisiteStepIds"))db.update("INSERT INTO step_dependency(plan_id,step_id,prerequisite_id) VALUES (?,?,?)",p,step.path("stepId").asText(),d.asText());
    }
}
