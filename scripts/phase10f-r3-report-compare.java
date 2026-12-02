package local.northstar.teaching;

import java.nio.file.*;
import java.time.*;
import java.util.*;
import java.util.function.Supplier;
import com.zaxxer.hikari.HikariDataSource;
import local.northstar.config.TestAccount;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

class ReportCompare {
    private record Sample(double ms, JsonNode body) {}

    private static Sample measure(Supplier<Object> action, JsonMapper json) {
        long start = System.nanoTime();
        byte[] body = json.writeValueAsBytes(action.get());
        double elapsed = (System.nanoTime()-start)/1e6;
        return new Sample(elapsed,json.readTree(body));
    }

    public static void main(String[] args) throws Exception {
        var env = System.getenv();
        if ("3308".equals(env.get("MYSQL_PORT"))) throw new IllegalArgumentException("Isolated database required");
        try (var pool = new HikariDataSource()) {
            pool.setJdbcUrl("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+
                "/northstar_phase01_test?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true&socketTimeout=3000");
            pool.setUsername("northstar_app");pool.setPassword(env.get("DB_PASSWORD"));pool.setMaximumPoolSize(4);
            var db = new JdbcTemplate(pool);
            if (!args[0].equals(db.queryForObject("SELECT @@server_uuid",String.class))) throw new AssertionError("Wrong database");
            var transaction = new TransactionTemplate(new DataSourceTransactionManager(pool));
            transaction.setReadOnly(true);transaction.setIsolationLevel(TransactionDefinition.ISOLATION_REPEATABLE_READ);
            var clock = Clock.fixed(Instant.parse("2026-11-14T00:00:00Z"),ZoneOffset.UTC);
            var reference = new ReferenceEvidenceReportController(db,clock);
            var candidate = new EvidenceReportController(db,clock);
            var json = JsonMapper.builder().build();
            var results = new ArrayList<Map<String,Object>>();TestAccount.legacy();
            for (int iteration=-3;iteration<30;iteration++) {
                Supplier<Object> oldReport = () -> transaction.execute(status -> reference.report(null,null));
                Supplier<Object> newReport = () -> transaction.execute(status -> candidate.report(null,null));
                Sample before, after;
                if (iteration%2==0) { before=measure(oldReport,json);after=measure(newReport,json); }
                else { after=measure(newReport,json);before=measure(oldReport,json); }
                if (!before.body().equals(after.body())) throw new AssertionError("Full report mismatch");
                if (iteration>=0) results.add(Map.of("referenceMs",before.ms(),"candidateMs",after.ms(),"equal",true));
            }
            Files.writeString(Path.of(args[1]),json.writeValueAsString(results));TestAccount.clear();
            System.out.println("SAME_DATABASE_REPORT_COMPARE_PASS samples="+results.size());
        }
    }
}
