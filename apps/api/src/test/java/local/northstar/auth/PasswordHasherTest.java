package local.northstar.auth;

import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.Test;

class PasswordHasherTest {
    @Test void saltedPbkdf2VerifiesOnlyTheOriginalPassword() {
        var hasher=new PasswordHasher();
        String first=hasher.encode("correct horse battery staple");
        String second=hasher.encode("correct horse battery staple");

        assertEquals("pbkdf2",first.split("\\$",4)[0]);
        assertNotEquals(first,second);
        assertTrue(hasher.matches("correct horse battery staple",first));
        assertFalse(hasher.matches("different password",first));
        assertFalse(hasher.matches("correct horse battery staple","invalid"));
    }
}
