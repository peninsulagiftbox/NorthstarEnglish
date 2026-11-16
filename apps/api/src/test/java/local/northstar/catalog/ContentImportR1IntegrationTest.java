package local.northstar.catalog;

import static org.junit.jupiter.api.Assertions.*;
import java.nio.file.*;
import java.util.*;
import java.util.concurrent.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.node.ObjectNode;

@EnabledIfEnvironmentVariable(named="NORTHSTAR_R1_EVIDENCE", matches=".+")
class ContentImportR1IntegrationTest {
    @org.junit.jupiter.api.BeforeEach void authenticated(){local.northstar.config.TestAccount.legacy();}
    @org.junit.jupiter.api.AfterEach void clearAccount(){local.northstar.config.TestAccount.clear();}
    final String actor="synthetic-R1-NOT-human-review";
    final Path out=Path.of(System.getenv().getOrDefault("NORTHSTAR_R1_CASE_EVIDENCE",System.getenv("NORTHSTAR_R1_EVIDENCE")));
    final Path fixtures;
    final JdbcTemplate db,admin;
    final ContentImport service;
    ContentImportR1IntegrationTest() throws Exception {
        assertNotEquals("3308",System.getenv("MYSQL_PORT"));
        String url="jdbc:mysql://127.0.0.1:"+System.getenv("MYSQL_PORT")+"/northstar_phase01_test?connectionTimeZone=UTC&socketTimeout=60000";
        var ds=new DriverManagerDataSource(url,"northstar_importer",System.getenv("DB_IMPORT_PASSWORD"));
        db=new JdbcTemplate(ds);
        assertEquals(System.getenv("NORTHSTAR_EXPECTED_DB_UUID"),db.queryForObject("SELECT @@server_uuid",String.class));
        admin=new JdbcTemplate(new DriverManagerDataSource(url,"northstar_migrator",System.getenv("DB_MIGRATION_PASSWORD")));
        service=new ContentImport(db,new TransactionTemplate(new DataSourceTransactionManager(ds)),Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT")));
        Files.createDirectories(out);
        fixtures=Files.createTempDirectory("northstar-r1-");
    }
    CoreContent.Bundle bundle(String lesson,int version) throws Exception {
        String id=lesson+"-v"+version;
        return CoreContent.load(ImportFixtures.renamed(fixtures.resolve(id),"sample-a-v1",id,lesson,version,true));
    }
    void apply(CoreContent.Bundle bundle) {
        var plan=service.plan(bundle);
        assertEquals("applied",service.apply(bundle,CoreContent.JSON.valueToTree(plan),plan.get("planHash").toString()).get("code"));
    }
    Map<String,Object> snapshot(String lesson) {
        var result=new TreeMap<String,Object>();
        for(String table:List.of("lesson","lesson_version","publication_audit","import_entry","import_batch")) {
            String where=table.equals("lesson")?"id=?":table.equals("import_batch")?"package_id IN (SELECT package_id FROM import_entry WHERE lesson_id=?)":"lesson_id=?";
            result.put(table,db.queryForList("SELECT * FROM "+table+" WHERE "+where,lesson));
        }
        result.put("attemptCount",db.queryForObject("SELECT COUNT(*) FROM exercise_attempt",Integer.class));
        result.put("evidenceCount",db.queryForObject("SELECT COUNT(*) FROM learning_evidence",Integer.class));
        return result;
    }
    void save(String name,Object value) throws Exception {Files.writeString(out.resolve(name+".json"),CoreContent.JSON.writeValueAsString(value),StandardOpenOption.CREATE_NEW);}
    void states(CoreContent.Bundle b,String expected,String pointer,int audits) {
        String lesson=b.content().path("lesson").path("id").asText();
        assertEquals(pointer,db.queryForObject("SELECT current_version_id FROM lesson WHERE id=?",String.class,lesson));
        assertEquals(expected,db.queryForObject("SELECT state FROM import_entry WHERE version_id=?",String.class,b.content().path("version").path("id").asText()));
        assertEquals(expected,service.status(b.content().path("packageId").asText()).getFirst().get("state"));
        assertEquals(audits,db.queryForObject("SELECT COUNT(*) FROM publication_audit WHERE lesson_id=?",Integer.class,lesson));
    }
    @Test void processCrashesRollbackOrReplayOneCommittedFact() throws Exception {
        int n=0;
        for(String point:List.of("publish_before_transaction","publication_before_cas","publication_after_cas","publication_after_audit","after_publication_before_import_audit","after_import_entry","publish_after_commit")) {
            String lesson="r1-crash-"+(++n),version=lesson+"-v1",operation=UUID.randomUUID().toString();
            var b=bundle(lesson,1);apply(b);var before=snapshot(lesson);
            var command=List.of(Path.of(System.getProperty("java.home"),"bin/java").toString(),"-cp",System.getProperty("java.class.path"),ContentImportR1Process.class.getName(),b.root().toString(),operation,"null",point);
            var p=new ProcessBuilder(command)
                .redirectErrorStream(true).redirectOutput(out.resolve("crash-"+n+".log").toFile()).start();
            assertTrue(p.waitFor(60,TimeUnit.SECONDS));assertEquals(86,p.exitValue());
            boolean committed=point.equals("publish_after_commit");
            states(b,committed?"published":"applied",committed?version:null,committed?1:0);
            var afterCrash=snapshot(lesson);
            assertTrue(cli("crash-"+n+"-status","status",b.content().path("packageId").asText()).text().contains(committed?"published":"applied"));
            var frozen=CoreContent.JSON.readTree(db.queryForObject("SELECT plan_json FROM import_batch WHERE package_id=?",String.class,b.content().path("packageId").asText()));
            Path resumeFile=fixtures.resolve(lesson+"-plan.json");Files.writeString(resumeFile,frozen.toString());
            assertTrue(cli("crash-"+n+"-resume","resume",b.root().toString(),resumeFile.toString(),frozen.path("planHash").asText()).text().contains("no_op"));
            assertEquals("PUBLISHED",service.publish(b,operation,null,actor).get("code"));
            // A restarted CLI uses a stable actor as part of request identity.
            if(committed)assertEquals("OPERATION_CONFLICT",service.publish(b,operation,null,"different-actor").get("code"));
            states(b,"published",version,1);
            var plan=db.queryForObject("SELECT plan_json FROM import_batch WHERE package_id=?",String.class,b.content().path("packageId").asText());
            assertEquals("no_op",service.apply(b,CoreContent.JSON.readTree(plan),CoreContent.JSON.readTree(plan).path("planHash").asText()).get("code"));
            assertEquals(version,new CatalogReader(db).lesson(lesson,null).path("versionId").asText());
            save("P-crash-"+n,Map.of("point",point,"operationId",operation,"before",before,"afterCrash",afterCrash,"afterRecovery",snapshot(lesson),"resume","no_op","command",command,"pid",p.pid(),"exitCode",p.exitValue()));
        }
    }
    @Test void actualDatabaseFailureRollsBackPublicationAndBothImportStates() throws Exception {
        var b=bundle("r1-sql-fault",1);apply(b);var before=snapshot("r1-sql-fault");
        admin.execute("CREATE TRIGGER r1_fail_entry BEFORE UPDATE ON import_entry FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='R1 injected audit failure'");
        String op=UUID.randomUUID().toString();
        try {assertThrows(RuntimeException.class,()->service.publish(b,op,null,actor));states(b,"applied",null,0);}
        finally {admin.execute("DROP TRIGGER r1_fail_entry");}
        var after=snapshot("r1-sql-fault");
        assertEquals(before,after);
        assertEquals("PUBLISHED",service.publish(b,op,null,actor).get("code"));
        save("audit-sql-rollback",Map.of("before",before,"afterFailure",after,"afterRetry",snapshot("r1-sql-fault")));
        for(String table:List.of("lesson","import_batch")) {
            var target=bundle("r1-sql-"+table.replace('_','-'),1);apply(target);
            String lesson=target.content().path("lesson").path("id").asText();var initial=snapshot(lesson);
            admin.execute("CREATE TRIGGER r1_sql_failure BEFORE UPDATE ON "+table+" FOR EACH ROW SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='R1 transaction failure'");
            try {assertThrows(RuntimeException.class,()->service.publish(target,UUID.randomUUID().toString(),null,actor));}
            finally {admin.execute("DROP TRIGGER r1_sql_failure");}
            assertEquals(initial,snapshot(lesson));
            save("sql-rollback-"+table,Map.of("before",initial,"after",snapshot(lesson)));
        }
    }
    @Test void realCliHashContractStalenessRecoveryAndDocumentation() throws Exception {
        var b=bundle("r1-cli",1);
        assertEquals(0,cli("cli-help","--help").code());
        assertEquals(0,cli("java-help",true,"--help").code());
        String text=b.content().path("sources").get(0).path("sourceRef").asText();
        assertEquals(0,cli("inspect","inspect","--root",b.root().toString(),"--input",text,"--output",fixtures.resolve("inventory.json").toString()).code());
        assertEquals(0,cli("extract","extract","--root",b.root().toString(),"--input",text,"--output",fixtures.resolve("candidate.json").toString()).code());
        assertEquals(0,cli("validate","validate",b.root().toString()).code());
        String dbBefore=CoreContent.hash(snapshot("r1-cli"));
        var dry=cli("dry-run","dry-run",b.root().toString());assertEquals(0,dry.code());
        assertEquals(dbBefore,CoreContent.hash(snapshot("r1-cli")));
        var plan=CoreContent.JSON.readTree(dry.text());Path file=fixtures.resolve("approved-plan.json");Files.writeString(file,dry.text());
        assertEquals(2,cli("wrong-package-hash","apply",b.root().toString(),file.toString(),plan.path("packageHash").asText()).code());
        assertTrue(Files.readString(out.resolve("cli-wrong-package-hash.log")).contains("PLAN_HASH_REQUIRED_NOT_PACKAGE_HASH"));
        assertEquals(2,cli("wrong-plan-hash","apply",b.root().toString(),file.toString(),"0".repeat(64)).code());
        assertEquals(0,cli("correct-plan-hash","apply",b.root().toString(),file.toString(),plan.path("planHash").asText()).code());
        assertTrue(cli("replay","apply",b.root().toString(),file.toString(),plan.path("planHash").asText()).text().contains("no_op"));
        assertTrue(cli("resume","resume",b.root().toString(),file.toString(),plan.path("planHash").asText()).text().contains("no_op"));
        assertEquals(0,cli("verify","verify",b.root().toString()).code());
        String op=UUID.randomUUID().toString();
        assertTrue(cli("publish","publish",b.root().toString(),op,"null",actor).text().contains("PUBLISHED"));
        assertTrue(cli("status","status",b.content().path("packageId").asText()).text().contains("published"));
        assertTrue(cli("publish-replay","publish",b.root().toString(),op,"null",actor).text().contains("PUBLISHED"));
        var newer=bundle("r1-cli",2);var stale=cli("stale-dry-run","dry-run",newer.root().toString());
        var v3=bundle("r1-cli",3);apply(v3);service.publish(v3,UUID.randomUUID().toString(),"r1-cli-v1",actor);
        Path staleFile=fixtures.resolve("stale-plan.json");Files.writeString(staleFile,stale.text());
        assertEquals(2,cli("stale-plan","apply",newer.root().toString(),staleFile.toString(),CoreContent.JSON.readTree(stale.text()).path("planHash").asText()).code());
        assertTrue(Files.readString(out.resolve("cli-stale-plan.log")).contains("STALE_CURRENT"));
        var interrupted=bundle("r1-cli-recover",1);var recovery=service.plan(interrupted);
        var fault=new ContentImport(db,new TransactionTemplate(new DataSourceTransactionManager(db.getDataSource())),Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT")),point->{if(point.equals("before_commit"))throw new IllegalStateException("interrupt");});
        assertThrows(IllegalStateException.class,()->fault.apply(interrupted,CoreContent.JSON.valueToTree(recovery),recovery.get("planHash").toString()));
        Path recoveryFile=fixtures.resolve("recovery-plan.json");Files.writeString(recoveryFile,CoreContent.JSON.writeValueAsString(recovery));
        assertTrue(cli("interrupted-status","status",interrupted.content().path("packageId").asText()).text().contains("partial_failed"));
        assertTrue(cli("interrupted-resume","resume",interrupted.root().toString(),recoveryFile.toString(),recovery.get("planHash").toString()).text().contains("applied"));
        save("cli-final",snapshot("r1-cli"));
    }
    record Response(int code,String text) {}
    Response cli(String name,String... args) throws Exception {return cli(name,false,args);}
    Response cli(String name,boolean directJava,String... args) throws Exception {
        var command=new ArrayList<String>();
        if(directJava){command.add(Path.of(System.getProperty("java.home"),"bin/java").toString());command.add("-cp");command.add(System.getProperty("java.class.path"));command.add(ContentImportCli.class.getName());}
        else {command.add("python3");command.add("scripts/northstar-content.py");}
        command.addAll(List.of(args));
        var p=new ProcessBuilder(command).directory(Path.of("../..").toAbsolutePath().normalize().toFile()).redirectErrorStream(true).start();
        String text=new String(p.getInputStream().readAllBytes(),java.nio.charset.StandardCharsets.UTF_8);
        assertTrue(p.waitFor(60,TimeUnit.SECONDS));
        Files.writeString(out.resolve("cli-"+name+".log"),"command: "+command+"\nexit: "+p.exitValue()+"\n"+text,StandardOpenOption.CREATE_NEW);
        return new Response(p.exitValue(),text);
    }
    @Test void sameAndDifferentVersionTwoProcessCasAndOldReplay() throws Exception {
        for(boolean same:List.of(true,false)) {
            String lesson=same?"r1-same":"r1-different";
            var a=bundle(lesson,1);apply(a);var b=same?a:bundle(lesson,2);if(!same)apply(b);
            String operation=UUID.randomUUID().toString(),second=same?operation:UUID.randomUUID().toString();
            Path gate=fixtures.resolve(lesson+"-release");
            Process first=start(a,operation,out.resolve(lesson+"-1.log"),gate),other=start(b,second,out.resolve(lesson+"-2.log"),gate);
            long deadline=System.nanoTime()+TimeUnit.SECONDS.toNanos(30);
            while(!Files.exists(Path.of(gate+".ready-"+first.pid())) || !Files.exists(Path.of(gate+".ready-"+other.pid()))) {
                assertTrue(System.nanoTime()<deadline,"both publishers must reach the barrier");Thread.sleep(10);
            }
            Files.writeString(gate,"release both verified requests");
            assertTrue(first.waitFor(60,TimeUnit.SECONDS));assertTrue(other.waitFor(60,TimeUnit.SECONDS));
            assertEquals(0,first.exitValue());assertEquals(0,other.exitValue());
            var codes=db.queryForList("SELECT result_code FROM publication_audit WHERE lesson_id=?",String.class,lesson);
            assertEquals(same?1:2,codes.size());assertEquals(1,codes.stream().filter("PUBLISHED"::equals).count());
            if(!same)assertTrue(codes.contains("CURRENT_VERSION_CONFLICT"));
            String current=db.queryForObject("SELECT current_version_id FROM lesson WHERE id=?",String.class,lesson);
            var old=current.endsWith("v1")?a:b;String oldOp=current.endsWith("v1")?operation:second;
            var next=bundle(lesson,3);apply(next);
            assertEquals("PUBLISHED",service.publish(next,UUID.randomUUID().toString(),current,actor).get("code"));
            assertEquals("PUBLISHED",service.publish(old,oldOp,null,actor).get("code"));
            assertEquals(lesson+"-v3",db.queryForObject("SELECT current_version_id FROM lesson WHERE id=?",String.class,lesson));
            save(lesson,Map.of("snapshot",snapshot(lesson),"firstPid",first.pid(),"secondPid",other.pid(),"firstExit",first.exitValue(),"secondExit",other.exitValue(),"barrier","both JVMs ready before release"));
        }
    }
    Process start(CoreContent.Bundle b,String op,Path log,Path gate) throws Exception {
        var command=List.of(Path.of(System.getProperty("java.home"),"bin/java").toString(),"-cp",System.getProperty("java.class.path"),ContentImportR1Process.class.getName(),b.root().toString(),op,"null","no_fault",gate.toString());
        Files.writeString(log.resolveSibling(log.getFileName()+".command.json"),CoreContent.JSON.writeValueAsString(command),StandardOpenOption.CREATE_NEW);
        return new ProcessBuilder(command).redirectErrorStream(true).redirectOutput(log.toFile()).start();
    }
    @Test void mediaRightsAndPackageDriftRejectWithoutPublishing() throws Exception {
        var b=bundle("r1-gates",1);apply(b);var before=snapshot("r1-gates");
        Path media=Path.of(System.getenv("NORTHSTAR_CONTENT_ROOT")).resolve(b.content().path("audioAssets").get(0).path("storageKey").asText());
        byte[] bytes=Files.readAllBytes(media);Files.delete(media);
        assertThrows(IllegalArgumentException.class,()->service.publish(b,UUID.randomUUID().toString(),null,actor));
        Files.write(media,new byte[]{0});
        assertThrows(IllegalArgumentException.class,()->service.publish(b,UUID.randomUUID().toString(),null,actor));Files.write(media,bytes);
        String license=b.content().path("version").path("licenseId").asText();
        String details=db.queryForObject("SELECT details_json FROM content_license WHERE id=?",String.class,license);
        for(String status:List.of("rejected","expired")) {
            if(status.equals("rejected"))admin.update("UPDATE content_license SET review_status='rejected' WHERE id=?",license);
            else {admin.update("UPDATE content_license SET review_status='confirmed',details_json=JSON_SET(details_json,'$.expiresAt','2000-01-01T00:00:00Z') WHERE id=?",license);}
            assertTrue(Set.of("LICENSE_NOT_CONFIRMED","LICENSE_EXPIRED").contains(service.publish(b,UUID.randomUUID().toString(),null,actor).get("code")));
        }
        admin.update("UPDATE content_license SET review_status='confirmed',details_json=? WHERE id=?",details,license);
        var content=((ObjectNode)b.content()).deepCopy();((ObjectNode)content.path("lesson")).put("title","tampered title");
        ImportFixtures.save(b.root(),content,((ObjectNode)b.manifest()).deepCopy());
        assertThrows(IllegalArgumentException.class,()->service.publish(CoreContent.load(b.root()),UUID.randomUUID().toString(),null,actor));
        assertNull(db.queryForObject("SELECT current_version_id FROM lesson WHERE id='r1-gates'",String.class));
        assertEquals("applied",service.status(b.content().path("packageId").asText()).getFirst().get("state"));
        save("publication-gates",Map.of("before",before,"after",snapshot("r1-gates"),"mediaMissing","rejected","mediaHash","rejected","rights","rejected/expired","packageHash","rejected"));
    }
}
