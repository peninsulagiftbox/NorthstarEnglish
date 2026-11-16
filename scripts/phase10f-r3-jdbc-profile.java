package local.northstar.teaching;

import java.lang.reflect.*;
import java.sql.*;
import java.time.*;
import java.nio.file.*;
import java.util.*;
import javax.sql.DataSource;
import com.zaxxer.hikari.HikariDataSource;
import local.northstar.config.TestAccount;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.AbstractDataSource;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.json.JsonMapper;

class JdbcReportProfile {
    private static Trace current;

    static class Query {
        public String sql;
        public Map<Integer,String> parameterTypes = new TreeMap<>();
        public long executeNanos;
        public long nextNanos;
        public long getterNanos;
        public long rows;
    }

    static class Trace {
        public List<Query> queries = new ArrayList<>();
        public long connectionAcquireNanos;
        public long reportNanos;
        public long jsonNanos;
        public long otherJavaNanos;
        public int jsonBytes;
        public int activeAfter;
    }

    private static Object call(Object target, Method method, Object[] args) throws Throwable {
        try { return method.invoke(target,args); }
        catch (InvocationTargetException error) { throw error.getCause(); }
    }

    private static ResultSet resultSet(ResultSet rows, Query query) {
        return (ResultSet)Proxy.newProxyInstance(JdbcReportProfile.class.getClassLoader(),
            new Class<?>[]{ResultSet.class}, (proxy,method,args) -> {
                long start = System.nanoTime();
                try {
                    Object value = call(rows,method,args);
                    if (method.getName().equals("next") && Boolean.TRUE.equals(value)) query.rows++;
                    return value;
                } finally {
                    if (method.getName().equals("next")) query.nextNanos += System.nanoTime()-start;
                    else if (method.getName().startsWith("get")) query.getterNanos += System.nanoTime()-start;
                }
            });
    }

    private static Statement statement(Statement statement, String sql) {
        var query = new Query();query.sql = sql;current.queries.add(query);
        Class<?> type = statement instanceof PreparedStatement ? PreparedStatement.class : Statement.class;
        return (Statement)Proxy.newProxyInstance(JdbcReportProfile.class.getClassLoader(),
            new Class<?>[]{type}, (proxy,method,args) -> {
                if (method.getName().startsWith("set") && args != null && args.length >= 2 && args[0] instanceof Integer index) {
                    query.parameterTypes.put(index,args[1] == null ? "NULL" : args[1].getClass().getName());
                }
                boolean execution = method.getName().startsWith("execute");
                long start = System.nanoTime();
                Object result;
                try { result = call(statement,method,args); }
                finally { if (execution) query.executeNanos += System.nanoTime()-start; }
                return result instanceof ResultSet rows ? resultSet(rows,query) : result;
            });
    }

    private static Connection connection(Connection connection) {
        return (Connection)Proxy.newProxyInstance(JdbcReportProfile.class.getClassLoader(),
            new Class<?>[]{Connection.class}, (proxy,method,args) -> {
                Object result = call(connection,method,args);
                if (result instanceof Statement statement) {
                    return statement(statement,args != null && args.length > 0 && args[0] instanceof String sql ? sql : "statement");
                }
                return result;
            });
    }

    public static void main(String[] args) throws Exception {
        var env = System.getenv();
        if ("3308".equals(env.get("MYSQL_PORT"))) throw new IllegalArgumentException("Isolated database required");
        var json = JsonMapper.builder().build();
        try (var pool = new HikariDataSource()) {
            pool.setJdbcUrl("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+
                "/northstar_phase01_test?connectionTimeZone=UTC&forceConnectionTimeZoneToSession=true&socketTimeout=3000");
            pool.setUsername("northstar_app");pool.setPassword(env.get("DB_PASSWORD"));pool.setMaximumPoolSize(4);
            var measured = new AbstractDataSource() {
                @Override public Connection getConnection() throws SQLException {
                    long start = System.nanoTime();var value = pool.getConnection();
                    current.connectionAcquireNanos += System.nanoTime()-start;
                    return connection(value);
                }
                @Override public Connection getConnection(String username,String password) throws SQLException {
                    throw new UnsupportedOperationException();
                }
            };
            current = new Trace();var db = new JdbcTemplate(measured);
            if (!args[0].equals(db.queryForObject("SELECT @@server_uuid",String.class))) throw new AssertionError("Wrong database");
            var transaction = new TransactionTemplate(new DataSourceTransactionManager(measured));
            transaction.setReadOnly(true);transaction.setIsolationLevel(TransactionDefinition.ISOLATION_REPEATABLE_READ);
            var controller = new EvidenceReportController(db,Clock.fixed(Instant.parse("2026-11-14T00:00:00Z"),ZoneOffset.UTC));
            TestAccount.legacy();var traces = new ArrayList<Trace>();
            for (int iteration=-3;iteration<30;iteration++) {
                current = new Trace();long start = System.nanoTime();
                Object report = transaction.execute(status -> controller.report(null,null));
                current.reportNanos = System.nanoTime()-start;start = System.nanoTime();
                current.jsonBytes = json.writeValueAsBytes(report).length;
                current.jsonNanos = System.nanoTime()-start;
                long jdbc = current.queries.stream().mapToLong(query -> query.executeNanos+query.nextNanos+query.getterNanos).sum();
                current.otherJavaNanos = current.reportNanos-jdbc-current.connectionAcquireNanos;
                current.activeAfter = pool.getHikariPoolMXBean().getActiveConnections();
                if (iteration>=0) traces.add(current);
            }
            TestAccount.clear();Files.writeString(Path.of(args[1]),json.writeValueAsString(traces));
            System.out.println("JDBC_PROFILE_PASS samples="+traces.size());
        }
    }
}
