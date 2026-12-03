package local.northstar.exportimport;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Collections;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import local.northstar.config.TestAccount;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.function.Executable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.json.JsonMapper;

class ExportControllerTest {
    private static final int LIMIT = 32 * 1024 * 1024;
    private static final String FORMAT = "northstar.snapshot.v1";
    private final JdbcTemplate db = mock(JdbcTemplate.class);
    private final ExportController controller = new ExportController(db);
    private final JsonMapper json = JsonMapper.builder().build();

    @BeforeEach void setAccount() { TestAccount.legacy(); }

    @AfterEach void clearAccount() { TestAccount.clear(); }

    @Test void exportsAtTableRowLimitAndPassesPreview() {
        stubBookRows(Collections.nCopies(100_000, List.of("书📘\"\\")));

        var snapshot = controller.export();
        assertEquals(FORMAT, snapshot.get("format"));
        var preview = controller.preview(json.valueToTree(snapshot));
        assertEquals(Map.of("book", 100_000), preview.get("tableCounts"));
    }

    @Test void rejectsTableRowLimitPlusOne() {
        stubBookRows(Collections.nCopies(100_001, List.of("book")));
        assertLimitExceeded("book 行数", 100_001, controller::export);
    }

    @Test void checksPayloadCharacterLimitAndLimitPlusOne() {
        assertDoesNotThrow(() -> ExportController.checkPayloadLength(LIMIT));
        assertLimitExceeded("payloadJson 字符数", LIMIT + 1L,
                () -> ExportController.checkPayloadLength(LIMIT + 1));
    }

    @Test void checksBrowserFileLimitAndLimitPlusOne() {
        String raw = "\"\\\b\t\n\f\r\u0001é书📘\uD800x\uDC00";
        String escaped = "\\\"\\\\\\b\\t\\n\\f\\r\\u0001é书📘\\ud800x\\udc00";
        // Expected JSON.stringify output, with the payload already escaped.
        String envelope = "{\n  \"format\": \"northstar.snapshot.v1\",\n  \"sha256\": \""
                + "0".repeat(64) + "\",\n  \"payloadJson\": \"" + escaped + "\"\n}";
        String atLimit = raw + "a".repeat(LIMIT - envelope.getBytes(StandardCharsets.UTF_8).length);

        assertDoesNotThrow(() -> ExportController.checkDownloadSize(atLimit));
        assertLimitExceeded("下载信封 UTF-8 字节数", LIMIT + 1L,
                () -> ExportController.checkDownloadSize(atLimit + "a"));
    }

    @Test void rejectsExportWhenEscapingPushesDownloadOverLimit() {
        int quotes = 9 * 1024 * 1024;
        stubBookRows(List.of(List.of("\"".repeat(quotes))));

        // Two ASCII characters per quote in payloadJson, four in the download.
        var error = assertThrows(ResponseStatusException.class, controller::export);
        assertEquals(422, error.getStatusCode().value());
        assertTrue(error.getReason().startsWith("下载信封 UTF-8 字节数超过上限，实际 "));
        long actual = Long.parseLong(error.getReason().split("实际 |，上限")[1]);
        assertTrue(actual >= 4L * quotes && actual < 4L * quotes + 1024);
    }

    @Test void previewRejectsPayloadCharacterLimitPlusOneBeforeQueryingDatabase() throws Exception {
        stubBookRows(List.of());
        String raw = controller.export().get("payloadJson");
        clearInvocations(db);
        String oversized = raw + " ".repeat(LIMIT + 1 - raw.length());
        String hash = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256")
                .digest(oversized.getBytes(StandardCharsets.UTF_8)));
        var envelope = json.createObjectNode().put("format", FORMAT)
                .put("sha256", hash).put("payloadJson", oversized);

        var error = assertThrows(ResponseStatusException.class, () -> controller.preview(envelope));
        assertEquals(422, error.getStatusCode().value());
        verifyNoInteractions(db);
    }

    private void stubBookRows(List<List<String>> rows) {
        when(db.queryForObject(startsWith("SELECT version FROM flyway_schema_history"), eq(String.class)))
                .thenReturn("1");
        when(db.queryForList(startsWith("SELECT table_name"), eq(String.class)))
                .thenReturn(List.of("book"));
        when(db.queryForList(startsWith("SELECT column_name"), eq(String.class), eq("book")))
                .thenReturn(List.of("id"));
        when(db.query(eq("SELECT * FROM `book` ORDER BY `id`"),
                org.mockito.ArgumentMatchers.<RowMapper<List<String>>>any(), any(Object[].class)))
                .thenReturn(rows);
    }

    private static void assertLimitExceeded(String item, long actual, Executable action) {
        var error = assertThrows(ResponseStatusException.class, action);
        assertEquals(422, error.getStatusCode().value());
        assertTrue(error.getReason().startsWith(item + "超过上限，实际 " + actual + "，"), error::getReason);
    }
}
