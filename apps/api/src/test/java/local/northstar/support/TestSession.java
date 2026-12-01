package local.northstar.support;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.UUID;
import tools.jackson.databind.json.JsonMapper;

/** Registers a throwaway account over real HTTP and returns the northstar_session cookie header value. */
public final class TestSession {
    private TestSession() {}
    public static String register(HttpClient client,String base) throws Exception {
        return registerSession(client,base).cookie();
    }
    public static final String LEGACY_ID="00000000-0000-4000-8000-000000000001";
    /** Cookie plus the registered account id, for tests that must assert rows owned by their own session. */
    public record Session(String cookie,String accountId) {}
    public static Session registerSession(HttpClient client,String base) throws Exception {
        String payload="{\"email\":\""+UUID.randomUUID()+"@integration.test\",\"password\":\"integration-session-pass\",\"displayName\":\"集成测试\"}";
        var response=client.send(HttpRequest.newBuilder(URI.create(base+"/auth/register"))
            .header("Origin","http://127.0.0.1:"+System.getenv().getOrDefault("WEB_PORT","3100"))
            .header("X-Northstar-Request","local-workspace")
            .header("Content-Type","application/json")
            .POST(HttpRequest.BodyPublishers.ofString(payload)).build(),HttpResponse.BodyHandlers.ofString());
        if(response.statusCode()!=200) throw new IllegalStateException("register failed: "+response.statusCode()+" "+response.body());
        String setCookie=response.headers().firstValue("Set-Cookie").orElseThrow();
        String accountId=JsonMapper.builder().build().readTree(response.body()).path("id").asText();
        return new Session(setCookie.substring(0,setCookie.indexOf(';')),accountId);
    }
}
