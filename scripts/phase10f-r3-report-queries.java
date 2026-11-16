package local.northstar.teaching;

import java.util.Map;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import tools.jackson.databind.json.JsonMapper;

class ReportQueryTemplates {
    public static void main(String[] args) {
        String scope = " WHERE a.owner_key='00000000-0000-4000-8000-000000000001'";
        var clock = LocalDateTime.ofInstant(Instant.parse("2026-11-14T00:00:00Z"),ZoneOffset.UTC);
        String groups = IndependentEvidence.aggregateSql(scope, true);
        for (long age : new long[]{86400,259201,432000,777601}) {
            groups = groups.replaceFirst("\\?", "'" + clock.minusSeconds(age) + "'");
        }
        System.out.println(JsonMapper.builder().build().writeValueAsString(Map.of(
            "objective-groups", groups,
            "objective-eligible", IndependentEvidence.detailSql(scope, true),
            "objective-excluded", IndependentEvidence.detailSql(scope, false),
            "objective-linked", EvidenceReportController.linkedSql(scope),
            "dictation", "SELECT COUNT(*) FROM (SELECT a.owner_key,a.exercise_id FROM exercise_attempt a" +
                scope + " AND a.exercise_id IS NOT NULL GROUP BY a.owner_key,a.exercise_id) targets")));
    }
}
