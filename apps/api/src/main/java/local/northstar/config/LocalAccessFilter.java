package local.northstar.config;

import java.io.IOException;
import java.util.Set;
import java.util.List;
import java.util.Map;
import local.northstar.auth.AuthController;
import org.springframework.jdbc.core.JdbcOperations;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class LocalAccessFilter extends OncePerRequestFilter {
    private final Set<String> hosts;
    private final Set<String> origins;
    private final JdbcOperations db;

    public LocalAccessFilter(LocalProperties properties, JdbcOperations db) {
        this.db = db;
        hosts = Set.of("127.0.0.1:" + properties.apiPort(), "localhost:" + properties.apiPort(),
                "127.0.0.1:" + properties.webPort(), "localhost:" + properties.webPort());
        origins = Set.of("http://127.0.0.1:" + properties.webPort(), "http://localhost:" + properties.webPort());
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
            throws ServletException, IOException {
        String origin = request.getHeader("Origin");
        String host = request.getHeader("Host");
        boolean loopbackHost = hosts.contains(host) || ("127.0.0.1:" + request.getLocalPort()).equals(host)
                || ("localhost:" + request.getLocalPort()).equals(host);
        boolean write = !Set.of("GET", "HEAD", "OPTIONS").contains(request.getMethod());
        boolean unsafeWrite = write && (origin == null || !origins.contains(origin)
                || !"local-workspace".equals(request.getHeader("X-Northstar-Request"))
                || request.getContentType() == null || !request.getContentType().toLowerCase(java.util.Locale.ROOT).startsWith("application/json"));
        if (!loopbackHost || (origin != null && !origins.contains(origin)) || unsafeWrite) {
            response.setStatus(403);
            response.setContentType("application/problem+json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"type\":\"urn:northstar:problem:local_access_only\",\"title\":\"Forbidden\",\"status\":403,\"code\":\"LOCAL_ACCESS_ONLY\",\"detail\":\"仅允许本地开发来源访问。\",\"instance\":\"/\",\"traceId\":\"" + java.util.UUID.randomUUID() + "\",\"retryable\":false,\"fieldErrors\":[]}");
            return;
        }
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        if (request.getRequestURI().equals("/api/v1/health")
                || request.getRequestURI().equals("/api/v1/auth/register")
                || request.getRequestURI().equals("/api/v1/auth/login")) {
            chain.doFilter(request, response);
            return;
        }
        String token = AuthController.cookie(request);
        if (token == null) {
            response.setStatus(401);
            response.setContentType("application/problem+json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"type\":\"urn:northstar:problem:authentication_required\",\"title\":\"Unauthorized\",\"status\":401,\"code\":\"AUTHENTICATION_REQUIRED\",\"detail\":\"请先登录。\"}");
            return;
        }
        List<Map<String,Object>> sessions;
        try {
            sessions = db.queryForList("SELECT account_id FROM auth_session WHERE token_hash=? AND expires_at>UTC_TIMESTAMP(3)", AuthController.sha256(token));
        } catch (org.springframework.dao.TransientDataAccessException | org.springframework.dao.DataAccessResourceFailureException unavailable) {
            response.setStatus(503);
            response.setContentType("application/problem+json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"type\":\"urn:northstar:problem:database_unavailable\",\"title\":\"Service Unavailable\",\"status\":503,\"code\":\"DATABASE_UNAVAILABLE\",\"detail\":\"数据库连接暂不可用，请检查本地服务。\",\"retryable\":true,\"fieldErrors\":[],\"traceId\":\"" + java.util.UUID.randomUUID() + "\"}");
            return;
        }
        if (sessions.isEmpty()) {
            response.setStatus(401);
            response.setContentType("application/problem+json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"type\":\"urn:northstar:problem:authentication_required\",\"title\":\"Unauthorized\",\"status\":401,\"code\":\"AUTHENTICATION_REQUIRED\",\"detail\":\"登录已过期，请重新登录。\"}");
            return;
        }
        String account=sessions.getFirst().get("account_id").toString();
        String expectedAccount=request.getHeader("X-Northstar-Account");
        if (expectedAccount != null && !account.equals(expectedAccount)) {
            response.setStatus(409);
            response.setContentType("application/problem+json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"status\":409,\"code\":\"ACCOUNT_CHANGED\",\"detail\":\"账户已在另一页面切换，请重新载入；原账户待同步记录已保留。\"}");
            return;
        }
        AccountContext.set(account);
        try { chain.doFilter(request, response); }
        finally { AccountContext.clear(); }
    }
}
