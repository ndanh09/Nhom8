package util;

import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.util.Base64;

public final class OTPUtility {
    private static final SecureRandom RANDOM = new SecureRandom();
    private OTPUtility() { }
    public static String generate() { return String.format("%06d", RANDOM.nextInt(1_000_000)); }
    public static String hash(String email, String otp) throws GeneralSecurityException {
        return hash(email, "PASSWORD_RESET", "", otp);
    }
    public static String hash(String email, String purpose, String otp) throws GeneralSecurityException {
        return hash(email, purpose, "", otp);
    }
    public static String hash(String email, String purpose, String sessionId, String otp) throws GeneralSecurityException {
        String secret = System.getenv("OTP_HMAC_SECRET");
        if (secret == null || secret.length() < 32) throw new IllegalStateException("OTP_HMAC_SECRET must contain at least 32 characters");
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        String session = sessionId == null ? "" : sessionId;
        String purposeValue = purpose == null ? "" : purpose;
        return Base64.getEncoder().encodeToString(mac.doFinal(
                (email.toLowerCase() + ":" + purposeValue + ":" + session + ":" + otp).getBytes(StandardCharsets.UTF_8)));
    }
}
