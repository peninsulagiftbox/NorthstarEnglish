package local.northstar.auth;

import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import org.springframework.stereotype.Component;

@Component
public class PasswordHasher {
    private static final int ITERATIONS=600_000;
    private final SecureRandom random=new SecureRandom();

    public String encode(String password) {
        byte[] salt=new byte[16];random.nextBytes(salt);
        byte[] derived=derive(password,salt,ITERATIONS);
        return "pbkdf2$"+ITERATIONS+"$"+Base64.getUrlEncoder().withoutPadding().encodeToString(salt)+"$"+Base64.getUrlEncoder().withoutPadding().encodeToString(derived);
    }

    public boolean matches(String password,String encoded) {
        try {
            String[] parts=encoded.split("\\$",-1);
            if(parts.length!=4 || !parts[0].equals("pbkdf2"))return false;
            int iterations=Integer.parseInt(parts[1]);
            if(iterations<ITERATIONS || iterations>2_000_000)return false;
            byte[] salt=Base64.getUrlDecoder().decode(parts[2]);
            byte[] expected=Base64.getUrlDecoder().decode(parts[3]);
            return MessageDigest.isEqual(expected,derive(password,salt,iterations));
        } catch(Exception e) { return false; }
    }

    private byte[] derive(String password,byte[] salt,int iterations) {
        char[] chars=password.toCharArray();
        var spec=new PBEKeySpec(chars,salt,iterations,256);
        try { return SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded(); }
        catch(Exception e) { throw new IllegalStateException("Password hashing is unavailable"); }
        finally { spec.clearPassword(); java.util.Arrays.fill(chars,(char)0); }
    }
}
