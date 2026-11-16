package local.northstar.catalog;

import java.nio.file.Path;
import java.util.Map;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.*;

/** Test-only process boundary; no fault environment variable is accepted by the production CLI. */
public final class ContentImportR1Process {
    public static void main(String[] args) throws Exception {
        var env=System.getenv();
        ContentImport.check(!"3308".equals(env.get("MYSQL_PORT")),"ISOLATED_TARGET_REQUIRED");
        var ds=new DriverManagerDataSource("jdbc:mysql://127.0.0.1:"+env.get("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC&socketTimeout=60000","northstar_importer",env.get("DB_IMPORT_PASSWORD"));
        var db=new JdbcTemplate(ds);
        ContentImport.check(env.get("NORTHSTAR_EXPECTED_DB_UUID").equals(db.queryForObject("SELECT @@server_uuid",String.class)),"DATABASE_IDENTITY");
        System.out.println(CoreContent.JSON.writeValueAsString(Map.of("pid",ProcessHandle.current().pid(),"arguments",java.util.List.of(args))));
        var service=new ContentImport(db,new TransactionTemplate(new DataSourceTransactionManager(ds)),Path.of(env.get("NORTHSTAR_CONTENT_ROOT")),point->{
            System.out.println(CoreContent.JSON.writeValueAsString(Map.of("point",point,"connectionId",db.queryForObject("SELECT CONNECTION_ID()",Long.class),"transactionActive",TransactionSynchronizationManager.isActualTransactionActive())));
            System.out.flush();
            if(args.length==5 && point.equals("publish_before_transaction")) {
                try {
                    Path gate=Path.of(args[4]);
                    java.nio.file.Files.writeString(Path.of(args[4]+".ready-"+ProcessHandle.current().pid()),"ready");
                    long deadline=System.nanoTime()+java.util.concurrent.TimeUnit.SECONDS.toNanos(30);
                    while(!java.nio.file.Files.exists(gate)) {
                        if(System.nanoTime()>deadline)throw new IllegalStateException("test gate timeout");
                        Thread.sleep(10);
                    }
                } catch(java.io.IOException|InterruptedException error){throw new IllegalStateException(error);}
            }
            if(point.equals(args[3]))Runtime.getRuntime().halt(86);
        });
        System.out.println(CoreContent.JSON.writeValueAsString(service.publish(CoreContent.load(Path.of(args[0])),args[1],args[2].equals("null")?null:args[2],"synthetic-R1-NOT-human-review")));
    }
}
