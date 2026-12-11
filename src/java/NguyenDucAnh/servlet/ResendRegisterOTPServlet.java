package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import util.CsrfToken;
import util.OTPManager;
import modeldao.OTPLoginDAO;

@WebServlet("/resendregisterotp")
public class ResendRegisterOTPServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (!CsrfToken.isValid(req) || session == null
                || !(session.getAttribute("registerPendingEmail") instanceof String)
                || !(session.getAttribute("registerSessionId") instanceof String)
                || !(session.getAttribute("registerOtpUntil") instanceof Long)
                || (Long) session.getAttribute("registerOtpUntil") <= System.currentTimeMillis()) {
            resp.sendRedirect(req.getContextPath() + "/dangkysvl");
            return;
        }
        long now = System.currentTimeMillis();
        Object resendAt = session.getAttribute("registerResendAt");
        Object resendCount = session.getAttribute("registerResendCount");
        int count = resendCount instanceof Integer ? (Integer) resendCount : 0;
        if (resendAt instanceof Long && (Long) resendAt > now) {
            session.setAttribute("registerOtpError", "Vui lòng chờ 60 giây trước khi gửi lại.");
        } else if (count >= 3) {
            session.setAttribute("registerOtpError", "Đã vượt quá 3 lần gửi lại. Vui lòng đăng ký lại.");
        } else {
            String email = (String) session.getAttribute("registerPendingEmail");
            String sessionId = (String) session.getAttribute("registerSessionId");
            try {
                new OTPManager().issue(email, "CUSTOMER", "REGISTER", req.getRemoteAddr(), sessionId);
                session.setAttribute("registerResendCount", count + 1);
                session.setAttribute("registerOtpUntil", now + 300_000L);
                session.setAttribute("registerResendAt", now + 60_000L);
                session.setAttribute("registerOtpSuccess", "Mã xác thực mới đã được gửi.");
            } catch (OTPLoginDAO.RateLimitException e) {
                session.setAttribute("registerResendAt", now + 60_000L);
                session.setAttribute("registerOtpError", "Vui lòng chờ trước khi gửi lại mã.");
            } catch (Exception e) {
                getServletContext().log("Register OTP resend failed", e);
                session.setAttribute("registerOtpError", "Không gửi được mã mới. Vui lòng thử lại.");
            }
        }
        resp.sendRedirect(req.getContextPath() + "/verifyregisterotp");
    }
}
