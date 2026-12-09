package util;

import modeldao.OTPLoginDAO;

public final class OTPManager {
    private final OTPLoginDAO dao = new OTPLoginDAO();
    public boolean issue(String email, String role, String ip) throws Exception {
        return issue(email, role, "PASSWORD_RESET", ip, "");
    }
    public boolean issue(String email, String role, String purpose, String ip, String sessionId) throws Exception {
        String otp = OTPUtility.generate();
        long id = dao.issue(email, role, purpose, ip, OTPUtility.hash(email, purpose, sessionId, otp));
        try { EmailUtility.sendOtp(email, otp, purpose); return true; }
        catch (Exception e) { dao.invalidate(id); throw e; }
    }
    public int verify(String email, String role, String otp) throws Exception {
        return verify(email, role, "PASSWORD_RESET", "", otp);
    }
    public int verify(String email, String role, String purpose, String sessionId, String otp) throws Exception {
        return dao.verify(email, role, purpose, OTPUtility.hash(email, purpose, sessionId, otp));
    }
}
