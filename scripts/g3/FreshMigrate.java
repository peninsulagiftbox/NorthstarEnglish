import org.flywaydb.core.Flyway;

/** Fresh route runner: no baseline, repair, clean, or out-of-history application DDL. */
public final class FreshMigrate {
    public static void main(String[] args) {
        var env = System.getenv();
        String url = "jdbc:mysql://127.0.0.1:" + env.get("MYSQL_PORT") + "/" + env.get("DB_NAME") + "?connectionTimeZone=UTC&socketTimeout=600000";
        var config = Flyway.configure().dataSource(url, "northstar_migrator", env.get("DB_MIGRATION_PASSWORD"))
            .cleanDisabled(true).baselineOnMigrate(false).validateOnMigrate(true)
            .locations("filesystem:" + env.get("R3_MIGRATIONS"));
        if (args.length == 1 && args[0].equals("validate")) config.load().validate();
        else config.load().migrate();
    }
}
