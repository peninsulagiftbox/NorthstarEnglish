package local.northstar.config;

/** Explicit identity for direct-controller integration tests; HTTP still uses real sessions. */
public final class TestAccount {
    private TestAccount() {}
    public static void legacy() { AccountContext.set("00000000-0000-4000-8000-000000000001"); }
    public static void clear() { AccountContext.clear(); }
}
