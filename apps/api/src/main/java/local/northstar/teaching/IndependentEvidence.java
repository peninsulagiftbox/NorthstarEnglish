package local.northstar.teaching;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.*;
import org.springframework.jdbc.core.JdbcOperations;

record IndependentEvidence(long attempts, long eligible, long correct, long excluded,
        long shortNotDue, long shortMissing, long day7NotDue, long day7Missing,
        List<String> ids, List<Map<String,Object>> exclusions) {
    private static final String SOURCE = """
        FROM exercise_attempt a
        LEFT JOIN attempt_context c ON c.attempt_id=a.id
        LEFT JOIN (
            SELECT DISTINCT baseline_attempt_id FROM attempt_context
            WHERE baseline_attempt_id IS NOT NULL AND purpose IN ('delayed','transfer')
        ) linked ON linked.baseline_attempt_id=a.id
        """;
    private static final String INDEPENDENT = """
         AND (c.purpose IS NULL OR c.purpose='immediate')
         AND linked.baseline_attempt_id IS NULL
        """;
    private static final String ELIGIBLE = """
        (c.exposure='confirmed' AND NOT c.text_observed AND NOT c.answer_observed
         AND NOT c.hint_used AND c.first_independent)
        """;

    static String aggregateSql(String where, boolean unscoped) {
        String hint = unscoped
            ? "/*+ SET_VAR(join_buffer_size=33554432) NO_JOIN_INDEX(c PRIMARY) */ " : "";
        return """
            SELECT COUNT(*) AS samples,SUM(eligible) AS eligible_count,
                SUM(eligible AND correct) AS correct_count,SUM(NOT eligible) AS excluded_count,
                SUM(eligible AND measured_at>?) AS short_not_due,
                SUM(eligible AND measured_at<=?) AS short_missing,
                SUM(eligible AND measured_at>?) AS day7_not_due,
                SUM(eligible AND measured_at<=?) AS day7_missing
            FROM (
            """ + "SELECT " + hint + "a.correct,c.measured_at," + ELIGIBLE +
            " IS TRUE AS eligible " + SOURCE + where + INDEPENDENT + ") independent";
    }

    static String detailSql(String where, boolean eligible) {
        return """
            SELECT /*+ NO_BNL(linked) */ a.id,a.correct,COALESCE(c.exposure,'unknown') AS exposure,
                c.text_observed,c.answer_observed,c.hint_used,c.first_independent
            """ + SOURCE + where + INDEPENDENT + " AND " + ELIGIBLE +
            (eligible ? " IS TRUE" : " IS NOT TRUE") + " ORDER BY a.id LIMIT 100";
    }

    static IndependentEvidence load(JdbcOperations db, String where, Object[] args, Instant now) {
        var queryArgs = new Object[args.length + 4];
        var clock = LocalDateTime.ofInstant(now.truncatedTo(ChronoUnit.MILLIS), ZoneOffset.UTC);
        queryArgs[0] = clock.minusSeconds(86400);
        queryArgs[1] = clock.minusSeconds(259201);
        queryArgs[2] = clock.minusSeconds(432000);
        queryArgs[3] = clock.minusSeconds(777601);
        System.arraycopy(args, 0, queryArgs, 4, args.length);
        var totals = db.queryForMap(aggregateSql(where, args.length == 1), queryArgs);
        var ids = db.query(detailSql(where, true), (row, index) -> row.getString("id"), args);
        var exclusions = db.query(detailSql(where, false), (row, index) -> {
            var decision = EvidencePolicy.evaluate(sample(row, row.getString("id")));
            var exclusion = new LinkedHashMap<String,Object>();
            exclusion.put("evidenceId", row.getString("id"));
            exclusion.put("reason", decision.exclusion());
            exclusion.put("delaySeconds", decision.delaySeconds());
            return (Map<String,Object>)exclusion;
        }, args);
        return new IndependentEvidence(number(totals,"samples"), number(totals,"eligible_count"),
            number(totals,"correct_count"), number(totals,"excluded_count"),
            number(totals,"short_not_due"), number(totals,"short_missing"),
            number(totals,"day7_not_due"), number(totals,"day7_missing"), ids, exclusions);
    }

    private static long number(Map<String,Object> row, String key) {
        return row.get(key) == null ? 0 : ((Number)row.get(key)).longValue();
    }

    private static EvidencePolicy.Sample sample(ResultSet row, String id) throws SQLException {
        return new EvidencePolicy.Sample(id, row.getBoolean("correct"), "immediate",
            row.getString("exposure"), row.getBoolean("text_observed"), row.getBoolean("answer_observed"),
            row.getBoolean("hint_used"), row.getBoolean("first_independent"),
            null, null, null, null, null, null, false);
    }

    Map<String,Object> mergeImmediate(Map<String,Object> linked) {
        var summary = new LinkedHashMap<>(linked);
        long totalEligible = ((Number)linked.get("denominator")).longValue() + eligible;
        summary.put("numerator", ((Number)linked.get("numerator")).longValue() + correct);
        summary.put("denominator", totalEligible);
        summary.put("sampleSize", totalEligible);
        summary.put("evidenceCount", totalEligible);
        summary.put("exclusionCount", ((Number)linked.get("exclusionCount")).longValue() + excluded);
        summary.put("status", totalEligible == 0 ? "未验证" : "有合格样本");
        var sortedIds = new TreeSet<>(ids);
        for (var id : (List<?>)linked.get("evidenceIds")) sortedIds.add((String)id);
        summary.put("evidenceIds", sortedIds.stream().limit(100).toList());
        var sortedExclusions = new TreeMap<String,Object>();
        for (var exclusion : exclusions) sortedExclusions.put((String)exclusion.get("evidenceId"), exclusion);
        for (var value : (List<?>)linked.get("exclusions")) {
            var exclusion = (Map<?,?>)value;
            sortedExclusions.put((String)exclusion.get("evidenceId"), value);
        }
        summary.put("exclusions", sortedExclusions.values().stream().limit(100).toList());
        return summary;
    }
}
