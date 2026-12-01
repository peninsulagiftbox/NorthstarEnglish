package local.northstar.teaching;

import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.DriverManager;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import local.northstar.NorthstarApplication;
import org.springframework.boot.SpringApplication;

public final class IsolatedTeachingServer {
    public static void main(String[] args) throws Exception {
        var env = System.getenv();
        String port = env.get("MYSQL_PORT");
        String schema = env.get("DB_NAME");
        String expected = env.get("NORTHSTAR_EXPECTED_DB_UUID");
        if (port == null || !port.matches("[0-9]+") || port.equals("3308") ||
                !"northstar_phase01_test".equals(schema) || expected == null) {
            throw new IllegalArgumentException("An identified isolated MySQL test database is required");
        }
        var url = "jdbc:mysql://127.0.0.1:" + port + "/" + schema;
        try (var connection = DriverManager.getConnection(url, "northstar_app", env.get("DB_PASSWORD"));
             var statement = connection.createStatement();
             var result = statement.executeQuery("SELECT @@server_uuid")) {
            if (!result.next() || !expected.equals(result.getString(1))) {
                throw new IllegalArgumentException("Isolated database UUID does not match");
            }
        }
        var timeFile = Path.of(env.get("NORTHSTAR_R1_TEST_CLOCK"));
        var clock = fileClock(timeFile, ZoneOffset.UTC);
        var app = new SpringApplication(NorthstarApplication.class);
        app.addInitializers(context -> context.getBeanFactory().registerSingleton("teachingTestClock", clock));
        var context=app.run(args);
        if ("true".equals(env.get("NORTHSTAR_R3_METRICS"))) {
            var pool=(com.zaxxer.hikari.HikariDataSource)context.getBean(javax.sql.DataSource.class);
            pool.setMetricsTrackerFactory((name, stats) -> new com.zaxxer.hikari.metrics.IMetricsTracker() {
                @Override public void recordConnectionAcquiredNanos(long nanos) { System.out.println("R3_POOL_ACQUIRE_NS="+nanos); }
                @Override public void recordConnectionTimeout() { System.out.println("R3_POOL_TIMEOUT=1"); }
                @Override public void recordConnectionUsageMillis(long millis) { System.out.println("R3_CONNECTION_USAGE_MS="+millis); }
            });
            var sampler=java.util.concurrent.Executors.newSingleThreadScheduledExecutor(r -> {var t=new Thread(r,"r3-metrics");t.setDaemon(true);return t;});
            sampler.scheduleAtFixedRate(() -> {
                var beans=java.lang.management.ManagementFactory.getMemoryMXBean();
                var os=(com.sun.management.OperatingSystemMXBean)java.lang.management.ManagementFactory.getOperatingSystemMXBean();
                var state=pool.getHikariPoolMXBean();
                System.out.println("R3_RESOURCE time="+System.currentTimeMillis()+" active="+state.getActiveConnections()+" awaiting="+state.getThreadsAwaitingConnection()+" heap="+beans.getHeapMemoryUsage().getUsed()+" idle="+state.getIdleConnections()+" total="+state.getTotalConnections()+" cpu="+os.getProcessCpuLoad());
            },0,100,java.util.concurrent.TimeUnit.MILLISECONDS);
        }
    }

    private static Clock fileClock(Path timeFile, ZoneId zone) {
        return new Clock() {
            @Override public ZoneId getZone() { return zone; }
            @Override public Clock withZone(ZoneId next) { return fileClock(timeFile, next); }
            @Override public Instant instant() {
                try {
                    return Instant.parse(Files.readString(timeFile).strip());
                } catch (java.io.IOException error) {
                    throw new UncheckedIOException(error);
                }
            }
        };
    }
}
