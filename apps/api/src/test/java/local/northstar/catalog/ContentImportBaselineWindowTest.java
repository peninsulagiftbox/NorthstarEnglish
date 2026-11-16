package local.northstar.catalog;

import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;

@EnabledIfEnvironmentVariable(named="NORTHSTAR_R1_BASELINE", matches="1")
class ContentImportBaselineWindowTest {
    @Test void reproduceCommittedPublicationBeforeAuditFailure() throws Exception {
        String url="jdbc:mysql://127.0.0.1:"+System.getenv("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC";
        assertNotEquals("3308",System.getenv("MYSQL_PORT"));
        var ds=new DriverManagerDataSource(url,"northstar_importer",System.getenv("DB_IMPORT_PASSWORD"));
        var db=new JdbcTemplate(ds);
        assertEquals(System.getenv("NORTHSTAR_EXPECTED_DB_UUID"),db.queryForObject("SELECT @@server_uuid",String.class));
        var admin=new JdbcTemplate(new DriverManagerDataSource(url,"northstar_migrator",System.getenv("DB_MIGRATION_PASSWORD")));
        var service=new ContentImport(db,new TransactionTemplate(new DataSourceTransactionManager(ds)),Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT")));
        var bundle=CoreContent.load(ImportFixtures.renamed(Files.createTempDirectory("r1-baseline-"),"sample-a-v1","r1-baseline-v1","r1-baseline",1,true));
        var plan=service.plan(bundle); service.apply(bundle,CoreContent.JSON.valueToTree(plan),plan.get("planHash").toString());
        var before=snapshot(db);
        admin.execute("CREATE TRIGGER r1_baseline_audit_failure BEFORE UPDATE ON import_entry FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='R1 injected audit failure'");
        try {
            assertThrows(RuntimeException.class,()->service.publish(bundle,UUID.randomUUID().toString(),null,"synthetic-NOT-human-review"));
            assertEquals("r1-baseline-v1",db.queryForObject("SELECT current_version_id FROM lesson WHERE id='r1-baseline'",String.class));
            assertEquals("applied",db.queryForObject("SELECT state FROM import_entry WHERE lesson_id='r1-baseline'",String.class));
            assertEquals(1,db.queryForObject("SELECT COUNT(*) FROM publication_audit WHERE lesson_id='r1-baseline' AND result_code='PUBLISHED'",Integer.class));
            Files.writeString(Path.of(System.getenv("NORTHSTAR_R1_EVIDENCE"),"baseline-window.json"),CoreContent.JSON.writeValueAsString(Map.of("before",before,"after",snapshot(db),"fault","BEFORE UPDATE import_entry; publication already committed","reproduced",true)));
        } finally {admin.execute("DROP TRIGGER r1_baseline_audit_failure");}
    }
    private Map<String,Object> snapshot(JdbcTemplate db) {
        var out=new TreeMap<String,Object>();
        for(String table:List.of("lesson","lesson_version","publication_audit","import_entry","import_batch")) {
            String where=table.equals("lesson")?"id='r1-baseline'":table.equals("import_batch")?"package_id='r1-baseline-v1-package'":"lesson_id='r1-baseline'";
            out.put(table,db.queryForList("SELECT * FROM "+table+" WHERE "+where));
        }
        return out;
    }
}
