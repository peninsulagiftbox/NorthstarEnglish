package local.northstar.teaching;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.*;
import java.util.*;
import local.northstar.config.AccountContext;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.web.bind.annotation.*;
import static local.northstar.practice.PracticeCommands.fail;

@RestController
public class EvidenceReportController {
    private final JdbcOperations db;private final Clock clock;
    @org.springframework.beans.factory.annotation.Autowired public EvidenceReportController(JdbcOperations db,ObjectProvider<Clock> clock){this(db,clock.getIfAvailable(Clock::systemUTC));}
    public EvidenceReportController(JdbcOperations db,Clock clock){this.db=db;this.clock=clock;}
    @GetMapping("/api/v1/teaching/reports")
    @org.springframework.transaction.annotation.Transactional(readOnly=true,
        isolation=org.springframework.transaction.annotation.Isolation.REPEATABLE_READ)
    public Object report(@RequestParam(required=false) String lessonId,@RequestParam(required=false) String versionId){
        String where=" WHERE a.owner_key=? AND (? IS NULL OR a.lesson_id=?) AND (? IS NULL OR a.version_id=?)";
        Object[] args={AccountContext.requireId(),lessonId,lessonId,versionId,versionId};Instant now=clock.instant();
        boolean allAttempts = lessonId == null && versionId == null;
        String attemptScope = allAttempts ? " WHERE a.owner_key=?" : where;
        Object[] attemptArgs = allAttempts ? new Object[]{AccountContext.requireId()} : args;
        var objective = objective(attemptScope, attemptArgs, now);
        var contact=db.queryForMap("SELECT COUNT(DISTINCT o.version_id) AS versions,COUNT(DISTINCT v.lesson_id) AS lessons,MIN(o.observed_at) AS firstAt,MAX(o.observed_at) AS latestAt FROM assessment_observation o JOIN lesson_version v ON v.id=o.version_id WHERE o.owner_key=? AND (? IS NULL OR v.lesson_id=?) AND (? IS NULL OR v.id=?)",args);
        long practiceTargets = db.queryForObject(
            "SELECT COUNT(*) FROM (SELECT a.owner_key,a.exercise_id FROM exercise_attempt a" + attemptScope +
                " AND a.exercise_id IS NOT NULL GROUP BY a.owner_key,a.exercise_id) targets",
            Long.class, attemptArgs);
        var writing=db.queryForMap("SELECT COUNT(*) AS attempts,COUNT(DISTINCT t.id) AS targets FROM writing_revision r JOIN writing_task t ON t.id=r.task_id JOIN lesson_version a ON a.id=t.version_id WHERE r.owner_key=? AND (? IS NULL OR a.lesson_id=?) AND (? IS NULL OR a.id=?)",args);
        var recording=db.queryForMap("SELECT COUNT(*) AS attempts,COUNT(DISTINCT r.sentence_id,r.version_id) AS targets FROM recording_observation o JOIN personal_recording r ON r.id=o.recording_id WHERE r.owner_key=? AND (? IS NULL OR r.lesson_id=?) AND (? IS NULL OR r.version_id=?)",args);
        var practice=base(now);practice.put("numerator",practiceTargets+((Number)writing.get("targets")).longValue()+((Number)recording.get("targets")).longValue());practice.put("denominator",null);practice.put("sampleSize",objective.attempts+((Number)writing.get("attempts")).longValue()+((Number)recording.get("attempts")).longValue());practice.put("objectiveAttempts",objective.attempts);practice.put("writingRevisions",writing.get("attempts"));practice.put("recordingObservations",recording.get("attempts"));
        var exposed=base(now);exposed.putAll(contact);exposed.put("numerator",contact.get("versions"));exposed.put("denominator",null);exposed.put("sampleSize",contact.get("versions"));exposed.put("sourceTypes",List.of("text_response","server_observation"));
        return Map.of("policyVersion",EvidencePolicy.VERSION,"asOf",now.toString(),"contact",exposed,"practice",practice,
            "immediate",objective.independent.mergeImmediate(objective.immediate.summary(now)),"retention",Map.of("24_72h",objective.shortWindow.summary(now),"day7",objective.day7.summary(now)),
            "transfer",objective.transfer.summary(now),
            "manualAssessments",db.queryForList("SELECT x.id,x.submission_id AS submissionId,x.assessment_type AS assessmentType,x.rater,x.rubric_version AS rubricVersion,x.assessed_at AS assessedAt FROM output_assessment x JOIN output_submission o ON o.id=x.submission_id JOIN task_evidence e ON e.id=o.evidence_id JOIN lesson_version a ON a.id=e.version_id JOIN plan_instance i ON i.id=e.instance_id WHERE i.owner_key=? AND (? IS NULL OR a.lesson_id=?) AND (? IS NULL OR a.id=?) ORDER BY x.assessed_at DESC,x.id LIMIT 100",args));
    }
    private Objective objective(String where, Object[] args, Instant now) {
        var independent = IndependentEvidence.load(db, where, args, now);
        var objective = linkedObjective(where, args, now);
        objective.independent = independent;
        objective.attempts += independent.attempts();
        objective.shortWindow.notDue += independent.shortNotDue();
        objective.shortWindow.missing += independent.shortMissing();
        objective.day7.notDue += independent.day7NotDue();
        objective.day7.missing += independent.day7Missing();
        return objective;
    }

    static String linkedSql(String where) {
        String sql = "SELECT " + """
                   a.id,a.correct,c.purpose,c.exposure,c.text_observed,c.answer_observed,c.hint_used,
                   c.first_independent,c.context_group_id,c.scenario_key,c.measured_at,
                   b.measured_at AS baseline_at,b.context_group_id AS baseline_context,b.scenario_key AS baseline_scenario,
                   CASE WHEN c.purpose IN ('delayed','transfer') THEN COALESCE(c.baseline_attempt_id,a.id)
                        ELSE a.id END AS baseline_group,
                   CASE WHEN b.attempt_id IS NOT NULL THEN EXISTS(SELECT 1 FROM attempt_knowledge k
                          JOIN attempt_knowledge n ON n.concept_id=k.concept_id
                          WHERE k.attempt_id=c.attempt_id AND n.attempt_id=c.baseline_attempt_id
                            AND k.role='target' AND n.role='target') ELSE FALSE END AS same_concept
            FROM (
                SELECT attempt_id AS id FROM attempt_context WHERE purpose IN ('delayed','transfer')
                UNION
                SELECT baseline_attempt_id AS id FROM attempt_context
                WHERE baseline_attempt_id IS NOT NULL AND purpose IN ('delayed','transfer')
            ) selected
            JOIN exercise_attempt a ON a.id=selected.id
            LEFT JOIN attempt_context c ON c.attempt_id=a.id
            LEFT JOIN attempt_context b ON b.attempt_id=c.baseline_attempt_id
              AND c.purpose IN ('delayed','transfer')
            """ + where + " ORDER BY baseline_group,a.id";
        return sql;
    }

    private Objective linkedObjective(String where, Object[] args, Instant now) {
        String sql = linkedSql(where);
        return db.query(connection -> {
            var statement = connection.prepareStatement(sql);
            // Connector/J streams rows in forward-only mode with this fetch size.
            statement.setFetchSize(Integer.MIN_VALUE);
            for (int index = 0; index < args.length; index++) {
                statement.setString(index + 1, (String) args[index]);
            }
            return statement;
        }, rows -> {
            var result = new Objective(now);
            while (rows.next()) {
                result.add(rows.getString("baseline_group"), sample(rows));
            }
            result.finishGroup();
            return result;
        });
    }

    private static EvidencePolicy.Sample sample(ResultSet row) throws SQLException {
        return new EvidencePolicy.Sample(row.getString("id"), row.getBoolean("correct"),
            Objects.toString(row.getString("purpose"), "immediate"),
            Objects.toString(row.getString("exposure"), "unknown"),
            row.getBoolean("text_observed"), row.getBoolean("answer_observed"), row.getBoolean("hint_used"),
            row.getBoolean("first_independent"), row.getString("context_group_id"), row.getString("scenario_key"),
            instant(row, "measured_at"), instant(row, "baseline_at"), row.getString("baseline_context"),
            row.getString("baseline_scenario"), row.getBoolean("same_concept"));
    }

    private static Instant instant(ResultSet row, String name) throws SQLException {
        var time = row.getObject(name, LocalDateTime.class);
        return time == null ? null : time.toInstant(ZoneOffset.UTC);
    }

    private static final class Objective {
        private final EvidencePolicy.Counts immediate = new EvidencePolicy.Counts("immediate");
        private final EvidencePolicy.Counts transfer = new EvidencePolicy.Counts("transfer");
        private final Retention shortWindow = new Retention("24_72h", 86400, 72 * 3600);
        private final Retention day7 = new Retention("day7", 5 * 86400, 9 * 86400);
        private final Instant now;
        private long attempts;
        private IndependentEvidence independent;
        private String group;
        private Instant baseline;

        Objective(Instant now) { this.now = now; }

        void add(String nextGroup, EvidencePolicy.Sample sample) {
            attempts++;
            if (!nextGroup.equals(group)) {
                finishGroup();
                group = nextGroup;
                baseline = null;
                shortWindow.tested = false;
                day7.tested = false;
            }
            var decision = EvidencePolicy.evaluate(sample);
            immediate.add(sample, decision);
            transfer.add(sample, decision);
            shortWindow.add(sample, decision);
            day7.add(sample, decision);
            if (decision.eligible() && decision.window().equals("immediate")) baseline = sample.measuredAt();
        }

        void finishGroup() {
            if (baseline == null) return;
            long age = Duration.between(baseline, now).getSeconds();
            shortWindow.finish(age);
            day7.finish(age);
        }
    }

    private static final class Retention {
        private final EvidencePolicy.Counts counts;
        private final String window;
        private final long start;
        private final long end;
        private long notDue;
        private long missing;
        private boolean tested;

        Retention(String window, long start, long end) {
            this.counts = new EvidencePolicy.Counts(window);
            this.window = window;
            this.start = start;
            this.end = end;
        }

        void add(EvidencePolicy.Sample sample, EvidencePolicy.Decision decision) {
            counts.add(sample, decision);
            tested |= decision.eligible() && decision.window().equals(window);
        }

        void finish(long age) {
            if (age < start) notDue++;
            else if (age > end && !tested) missing++;
        }

        Map<String,Object> summary(Instant now) {
            var summary = counts.summary(now);
            summary.put("notDue", notDue);
            summary.put("missing", missing);
            return summary;
        }
    }

    private Map<String,Object> base(Instant now){var r=new LinkedHashMap<String,Object>();r.put("policyVersion",EvidencePolicy.VERSION);r.put("asOf",now.toString());r.put("exclusions",List.of());r.put("evidenceIds",List.of());return r;}
    @GetMapping("/api/v1/teaching/evidence")
    public Object details(@RequestParam(defaultValue="0") int offset,@RequestParam(defaultValue="50") int limit,@RequestParam(required=false) String lessonId,@RequestParam(required=false) String versionId){
        if(offset<0 || limit<1 || limit>100)throw fail(400,"证据分页每页1至100条。");
        return db.queryForList("SELECT a.id,a.lesson_id AS lessonId,a.version_id AS versionId,a.exercise_id AS exerciseId,a.correct,a.recorded_at AS recordedAt,COALESCE(c.exposure,'unknown') AS exposure,c.purpose,c.context_group_id AS contextGroupId,c.scenario_key AS scenarioKey,c.baseline_attempt_id AS baselineAttemptId,c.measured_at AS measuredAt,c.policy_version AS policyVersion,c.text_observed AS textObserved,c.answer_observed AS answerObserved,c.hint_used AS hintUsed,c.first_independent AS firstIndependent FROM exercise_attempt a LEFT JOIN attempt_context c ON c.attempt_id=a.id WHERE a.owner_key=? AND (? IS NULL OR a.lesson_id=?) AND (? IS NULL OR a.version_id=?) ORDER BY a.recorded_at DESC,a.id LIMIT ? OFFSET ?",AccountContext.requireId(),lessonId,lessonId,versionId,versionId,limit,offset);
    }
}
