package local.northstar.auth;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Base64;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import local.northstar.config.AccountContext;
import local.northstar.config.DatabaseGuard;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcOperations;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {
    private static final String COOKIE = "northstar_session";
    private static final String LEGACY_ACCOUNT = "00000000-0000-4000-8000-000000000001";
    private static final long SESSION_SECONDS = 7 * 24 * 60 * 60;
    private final JdbcOperations db;
    private final PasswordHasher passwords;
    private final java.security.SecureRandom tokens = new java.security.SecureRandom();

    public AuthController(JdbcOperations db,PasswordHasher passwords) { this.db = db;this.passwords=passwords; }

    @PostMapping("/register")
    @Transactional
    public Object register(@Valid @RequestBody Credentials value, HttpServletResponse response) {
        String email = value.email.trim().toLowerCase(Locale.ROOT);
        if (value.password.getBytes(StandardCharsets.UTF_8).length < 12 || value.password.getBytes(StandardCharsets.UTF_8).length > 72)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "密码长度需为 12–72 个 UTF-8 字节。 ");
        if (value.displayName.trim().isEmpty()) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "请填写称呼。");
        String id = UUID.randomUUID().toString();
        String hash = passwords.encode(value.password);
        try {
            int claimed = db.update("UPDATE user_account SET email=?,password_hash=?,display_name=? WHERE id=? AND email IS NULL",
                    email, hash, value.displayName.trim(), LEGACY_ACCOUNT);
            if (claimed == 0) db.update("INSERT INTO user_account(id,email,password_hash,display_name) VALUES (?,?,?,?)", id, email, hash, value.displayName.trim());
            else id = LEGACY_ACCOUNT;
            db.update("INSERT INTO user_setting(owner_key,project_key) VALUES (?,?) ON DUPLICATE KEY UPDATE owner_key=VALUES(owner_key)", id, DatabaseGuard.PROJECT);
            issueSession(id, response);
            return account(id);
        } catch (DuplicateKeyException duplicate) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "该邮箱已注册。");
        }
    }

    @PostMapping("/login")
    public Object login(@Valid @RequestBody Login value, HttpServletResponse response) {
        String email = value.email.trim().toLowerCase(Locale.ROOT);
        var rows = db.queryForList("SELECT id,password_hash FROM user_account WHERE email=?", email);
        if (rows.isEmpty() || rows.getFirst().get("password_hash") == null
                || !passwords.matches(value.password, rows.getFirst().get("password_hash").toString()))
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "邮箱或密码不正确。");
        String id = rows.getFirst().get("id").toString();
        issueSession(id, response);
        return account(id);
    }

    @GetMapping("/session")
    public Object session() { return account(AccountContext.requireId()); }

    @PostMapping("/logout")
    public Object logout(HttpServletRequest request, HttpServletResponse response) {
        String token = cookie(request);
        if (token != null) db.update("DELETE FROM auth_session WHERE token_hash=? AND account_id=?", sha256(token), AccountContext.requireId());
        response.addHeader("Set-Cookie", COOKIE + "=; Path=/; Max-Age=0; HttpOnly; SameSite=Strict");
        return Map.of("loggedOut", true);
    }

    private Object account(String id) {
        return db.queryForMap("SELECT id,display_name AS displayName,email FROM user_account WHERE id=?", id);
    }

    private void issueSession(String accountId, HttpServletResponse response) {
        byte[] bytes = new byte[32]; tokens.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        Instant expires = Instant.now().plusSeconds(SESSION_SECONDS);
        db.update("INSERT INTO auth_session(token_hash,account_id,expires_at) VALUES (?,?,?)", sha256(token), accountId, java.sql.Timestamp.from(expires));
        response.addHeader("Set-Cookie", COOKIE + "=" + token + "; Path=/; Max-Age=" + SESSION_SECONDS + "; HttpOnly; SameSite=Strict");
    }

    public static String cookie(HttpServletRequest request) {
        if (request.getCookies() == null) return null;
        for (var cookie : request.getCookies()) if (COOKIE.equals(cookie.getName())) return cookie.getValue();
        return null;
    }

    public static String sha256(String value) {
        try { return java.util.HexFormat.of().formatHex(java.security.MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8))); }
        catch (Exception e) { throw new IllegalStateException(e); }
    }

    public record Credentials(@NotBlank @Email @Size(max=254) String email,
                              @NotBlank @Size(max=72) String password,
                              @NotBlank @Size(max=80) String displayName) {}
    public record Login(@NotBlank @Email @Size(max=254) String email,
                        @NotBlank @Size(max=72) String password) {}
}
