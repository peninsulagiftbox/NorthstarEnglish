package local.northstar.config;

public final class AccountContext {
    private static final ThreadLocal<String> CURRENT = new ThreadLocal<>();
    private AccountContext() {}
    public static String requireId() {
        String id = CURRENT.get();
        if (id == null) throw new IllegalStateException("Authenticated account is required");
        return id;
    }
    static void set(String id) { CURRENT.set(id); }
    static void clear() { CURRENT.remove(); }
}
