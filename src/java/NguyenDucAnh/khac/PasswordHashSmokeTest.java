import util.PasswordHash;

public final class PasswordHashSmokeTest {

    public static void main(String[] args) {
        String password = "MatKhauMoi-123!";
        String encoded = PasswordHash.hash(password);
        require(encoded.length() <= PasswordHash.MAX_PASSWORD_LENGTH, "Hash must fit the supported DB value length.");
        require(PasswordHash.matches(password, encoded), "The generated hash must verify.");
        require(!PasswordHash.matches("SaiMatKhau-123!", encoded), "A different password must not verify.");
        require(PasswordHash.matches(password, password), "Legacy plain-text passwords must remain verifiable.");
        require(!PasswordHash.matches(password, "pbkdf2$invalid$hash$format"), "Malformed hashes must fail safely.");

        System.out.println("Password hash smoke test passed.");
    }

    private static void require(boolean condition, String message) {
        if (!condition) {
            throw new IllegalStateException(message);
        }
    }
}
