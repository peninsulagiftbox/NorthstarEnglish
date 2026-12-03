package local.northstar.practice;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import java.nio.file.*;
import java.util.*;
import local.northstar.config.TestAccount;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.web.server.ResponseStatusException;

class RecordingLegacyPathTest {
    @TempDir Path folder;

    @Test void legacyAudioSurvivesAccountUpgradeAndScopedAudioTakesPriority() throws Exception {
        String owner="00000000-0000-4000-8000-000000000001",id=UUID.randomUUID().toString();
        byte[] bytes="legacy synthetic recording".getBytes();
        var row=new HashMap<String,Object>();
        row.put("id",id);row.put("owner_key",owner);row.put("status","ready");
        row.put("byte_size",bytes.length);row.put("sha256",PracticeCommands.hash(bytes));row.put("mime_type","audio/webm");
        var db=mock(JdbcOperations.class);
        when(db.queryForList(anyString(),any(Object[].class))).thenReturn(List.of(row));
        var controller=new RecordingController(new PracticeCommands(db,mock(PlatformTransactionManager.class)),folder.toString(),"isolated");
        Path root=folder.resolve("isolated");Files.createDirectories(root);Files.write(root.resolve(id+".audio"),bytes);
        TestAccount.legacy();
        try {
            assertArrayEquals(bytes,controller.audio(id).getBody());
            Files.createDirectories(root.resolve(owner));Files.write(root.resolve(owner).resolve(id+".audio"),"changed scoped file".getBytes());
            assertEquals(404,assertThrows(ResponseStatusException.class,() -> controller.audio(id)).getStatusCode().value());
            row.put("owner_key",UUID.randomUUID().toString());
            assertEquals(404,assertThrows(ResponseStatusException.class,() -> controller.audio(id)).getStatusCode().value());
        } finally { TestAccount.clear(); }
    }
}
