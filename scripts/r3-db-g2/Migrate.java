import java.util.*;
import org.flywaydb.core.Flyway;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DriverManagerDataSource;

public final class Migrate {
    public static void main(String[] args) {
        var env = System.getenv();
        String port = env.get("MYSQL_PORT"), schema = env.get("DB_NAME");
        if (port.equals("3308") || !Set.of("northstar_phase01_test", "northstar_english").contains(schema))
            throw new IllegalArgumentException("Isolated target required");
        String url = "jdbc:mysql://127.0.0.1:" + port + "/" + schema + "?connectionTimeZone=UTC&socketTimeout=600000";
        var source = new DriverManagerDataSource(url, "northstar_migrator", env.get("DB_MIGRATION_PASSWORD"));
        var db = new JdbcTemplate(source);
        if (!env.get("NORTHSTAR_EXPECTED_DB_UUID").equals(db.queryForObject("SELECT @@server_uuid", String.class)))
            throw new IllegalArgumentException("Identity mismatch");
        var config = Flyway.configure().dataSource(source).cleanDisabled(true).locations("filesystem:"+env.get("R3_MIGRATIONS"));
        if (args.length == 1 && args[0].equals("0")) {
            config.locations("filesystem:" + System.getenv("NORTHSTAR_EMPTY_MIGRATIONS")).load().migrate();
            return;
        }
        if (args.length == 1 && args[0].equals("validate")) { config.load().validate(); return; }
        if (args.length == 1) config.target(args[0]);
        var flyway = config.load();
        flyway.migrate();
        System.out.println(db.queryForObject("SELECT version FROM flyway_schema_history ORDER BY installed_rank DESC LIMIT 1", String.class));
    }
}
