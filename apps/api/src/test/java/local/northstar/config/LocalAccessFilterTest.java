package local.northstar.config;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import jakarta.servlet.http.Cookie;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.jdbc.BadSqlGrammarException;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import tools.jackson.databind.json.JsonMapper;

class LocalAccessFilterTest {
    private MockHttpServletRequest request() {
        var request = new MockHttpServletRequest("GET","/api/v1/teaching/reports");
        request.addHeader("Host","127.0.0.1:8085");
        request.setCookies(new Cookie("northstar_session","synthetic-filter-test"));
        return request;
    }

    @Test void sessionDatabaseOutageReturnsRetryable503() throws Exception {
        var db = mock(JdbcOperations.class);
        when(db.queryForList(anyString(),any(Object[].class)))
            .thenThrow(new DataAccessResourceFailureException("secret password and JDBC URL"));
        var filter = new LocalAccessFilter(new LocalProperties(3100,8085,"",""),db);
        var response = new MockHttpServletResponse();
        filter.doFilter(request(),response,(request,reply) -> fail("Unauthenticated request reached the controller"));
        assertEquals(503,response.getStatus());
        var body = JsonMapper.builder().build().readTree(response.getContentAsString());
        assertEquals("DATABASE_UNAVAILABLE",body.path("code").asText());
        assertTrue(body.path("retryable").asBoolean());
        assertFalse(response.getContentAsString().contains("secret"));
        assertThrows(IllegalStateException.class,AccountContext::requireId);
    }

    @Test void sessionSqlErrorsAreNotClassifiedAsConnectionOutages() {
        var db = mock(JdbcOperations.class);
        var syntax = new BadSqlGrammarException("synthetic","invalid SQL",new java.sql.SQLException("syntax"));
        when(db.queryForList(anyString(),any(Object[].class))).thenThrow(syntax);
        var filter = new LocalAccessFilter(new LocalProperties(3100,8085,"",""),db);
        assertSame(syntax,assertThrows(BadSqlGrammarException.class,() ->
            filter.doFilter(request(),new MockHttpServletResponse(),(request,reply) -> fail("Controller reached"))));
    }

    @Test void changedAccountCannotReachController() throws Exception {
        var db = mock(JdbcOperations.class);
        when(db.queryForList(anyString(),any(Object[].class)))
            .thenReturn(java.util.List.of(java.util.Map.of("account_id", "current-account")));
        var request = request();
        request.addHeader("X-Northstar-Account", "previous-account");
        var response = new MockHttpServletResponse();
        new LocalAccessFilter(new LocalProperties(3100,8085,"",""),db).doFilter(request,response,
            (incoming,outgoing) -> fail("Changed account reached controller"));
        assertEquals(409,response.getStatus());
        assertTrue(response.getContentAsString().contains("ACCOUNT_CHANGED"));
        assertThrows(IllegalStateException.class,AccountContext::requireId);
    }

    @Test void authenticatedContextIsClearedAfterControllerFailure() {
        var db = mock(JdbcOperations.class);
        when(db.queryForList(anyString(),any(Object[].class)))
            .thenReturn(java.util.List.of(java.util.Map.of("account_id", "current-account")));
        var request = request();
        request.addHeader("X-Northstar-Account", "current-account");
        var failure = new IllegalStateException("controller failure");
        assertSame(failure,assertThrows(IllegalStateException.class,() ->
            new LocalAccessFilter(new LocalProperties(3100,8085,"",""),db).doFilter(request,new MockHttpServletResponse(),
                (incoming,outgoing) -> { assertEquals("current-account",AccountContext.requireId()); throw failure; })));
        assertThrows(IllegalStateException.class,AccountContext::requireId);
    }
}
