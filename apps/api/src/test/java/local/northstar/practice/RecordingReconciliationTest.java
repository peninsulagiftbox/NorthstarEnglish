package local.northstar.practice;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.transaction.PlatformTransactionManager;

class RecordingReconciliationTest {
    private static final String DELETED_ROWS = "SELECT id,owner_key FROM personal_recording WHERE status='deleted'";
    private static final String ACTIVE_ROWS = "SELECT id,owner_key,sha256,byte_size,status FROM personal_recording WHERE status<>'deleted'";
    private static final String KNOWN_ROWS = "SELECT CONCAT(owner_key,'/',id) FROM personal_recording";
    private static final String LEGACY_OWNER = "00000000-0000-4000-8000-000000000001";
    private static final byte[] AUDIO = new byte[32];

    @TempDir Path folder;
    private final String owner = UUID.randomUUID().toString();
    private final JdbcOperations db = mock(JdbcOperations.class);

    @Test void removesDeletedScopedAndLegacyAudioOnRepeatedReconciliation() throws Exception {
        String scopedId = UUID.randomUUID().toString();
        String legacyId = UUID.randomUUID().toString();
        Path scoped = Files.write(scopedPath(scopedId), AUDIO);
        Path legacy = Files.write(folder.resolve("isolated").resolve(legacyId + ".audio"), AUDIO);
        when(db.queryForList(DELETED_ROWS)).thenReturn(List.of(row(scopedId, owner), row(legacyId, LEGACY_OWNER)));
        when(db.queryForList(KNOWN_ROWS, String.class)).thenReturn(List.of(owner + "/" + scopedId, LEGACY_OWNER + "/" + legacyId));

        var controller = controller();
        controller.reconcile();
        assertFalse(Files.exists(scoped));
        assertFalse(Files.exists(legacy));
        controller.reconcile();
        assertFalse(Files.exists(scoped));
        assertFalse(Files.exists(legacy));
    }

    @Test void preservesAudioForNonDeletedRows() throws Exception {
        for (String status : List.of("ready", "pending", "missing")) {
            String id = UUID.randomUUID().toString();
            Path audio = Files.write(scopedPath(id), AUDIO);
            when(db.queryForList(ACTIVE_ROWS)).thenReturn(List.of(Map.of(
                "id", id, "owner_key", owner, "status", status,
                "byte_size", AUDIO.length, "sha256", PracticeCommands.hash(AUDIO))));
            when(db.queryForList(KNOWN_ROWS, String.class)).thenReturn(List.of(owner + "/" + id));

            controller().reconcile();

            assertArrayEquals(AUDIO, Files.readAllBytes(audio));
            if (!status.equals("ready")) {
                verify(db).update("UPDATE personal_recording SET status=? WHERE id=? AND owner_key=?", "ready", id, owner);
            }
        }
    }

    @Test void preservesUnknownAudioAndPartialFiles() throws Exception {
        Path audio = Files.write(scopedPath(UUID.randomUUID().toString()), AUDIO);
        Path partial = Files.write(audio.resolveSibling("unknown.part"), AUDIO);

        controller().reconcile();

        assertArrayEquals(AUDIO, Files.readAllBytes(audio));
        assertArrayEquals(AUDIO, Files.readAllBytes(partial));
    }

    @Test void continuesAfterFailedDeletionAndRetriesOnNextReconciliation() throws Exception {
        String blockedId = UUID.randomUUID().toString();
        String otherId = UUID.randomUUID().toString();
        Path blocked = Files.createDirectory(scopedPath(blockedId));
        Path child = Files.write(blocked.resolve("child"), AUDIO);
        Path other = Files.write(scopedPath(otherId), AUDIO);
        when(db.queryForList(DELETED_ROWS)).thenReturn(List.of(row(blockedId, owner), row(otherId, owner)));
        when(db.queryForList(KNOWN_ROWS, String.class)).thenReturn(List.of(owner + "/" + blockedId, owner + "/" + otherId));
        var controller = controller();

        controller.reconcile();

        assertTrue(Files.exists(child));
        assertFalse(Files.exists(other));
        Files.delete(child);
        Files.delete(blocked);
        Files.write(blocked, AUDIO);

        controller.reconcile();

        assertFalse(Files.exists(blocked));
        assertFalse(Files.exists(other));
    }

    private RecordingController controller() {
        return new RecordingController(new PracticeCommands(db, mock(PlatformTransactionManager.class)), folder.toString(), "isolated");
    }

    private Path scopedPath(String id) throws Exception {
        return Files.createDirectories(folder.resolve("isolated").resolve(owner)).resolve(id + ".audio");
    }

    private Map<String, Object> row(String id, String rowOwner) {
        return Map.of("id", id, "owner_key", rowOwner);
    }
}
