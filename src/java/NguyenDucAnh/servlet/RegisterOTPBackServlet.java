package servlet;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;

@WebServlet("/registerotpback")
public class RegisterOTPBackServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null) {
            session.removeAttribute("registerPendingEmail");
            session.removeAttribute("registerPendingName");
            session.removeAttribute("registerPendingPhone");
            session.removeAttribute("registerPendingAddress");
            session.removeAttribute("registerPendingPassword");
            session.removeAttribute("registerSessionId");
            session.removeAttribute("registerResendCount");
            session.removeAttribute("registerOtpUntil");
            session.removeAttribute("registerResendAt");
            session.removeAttribute("registerOtpError");
            session.removeAttribute("registerOtpSuccess");
        }
        resp.sendRedirect(req.getContextPath() + "/dangkysvl");
    }
}
