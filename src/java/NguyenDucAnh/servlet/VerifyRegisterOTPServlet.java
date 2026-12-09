package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import model.dangkytaikhoan;
import modeldao.dangkydao;
import modeldao.OTPLoginDAO;
import util.CsrfToken;
import util.OTPManager;

@WebServlet("/verifyregisterotp")
public class VerifyRegisterOTPServlet extends HttpServlet {
    private final OTPManager manager = new OTPManager();
    private final dangkydao accountDao = new dangkydao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (!pending(session)) {
            resp.sendRedirect(req.getContextPath() + "/dangkysvl");
            return;
        }
        prepareTimer(req, session);
        req.getRequestDispatcher("/WEB-INF/otp/register-verify-otp.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        if (!CsrfToken.isValid(req) || !pending(session)) {
            resp.sendRedirect(req.getContextPath() + "/dangkysvl");
            return;
        }
        prepareTimer(req, session);
        String otp = req.getParameter("otp");
        if (otp == null || !otp.matches("\\d{6}")) {
            req.setAttribute("error", "Nhập đủ 6 chữ số của mã xác thực.");
            req.getRequestDispatcher("/WEB-INF/otp/register-verify-otp.jsp").forward(req, resp);
            return;
        }

        String email = (String) session.getAttribute("registerPendingEmail");
        String sessionId = (String) session.getAttribute("registerSessionId");
        synchronized (session) {
            try {
                int result = manager.verify(email, "CUSTOMER", "REGISTER", sessionId, otp);
                if (result != OTPLoginDAO.OK) {
                    req.setAttribute("error", result == OTPLoginDAO.WRONG ? "Mã xác thực không chính xác."
                            : result == OTPLoginDAO.EXPIRED ? "Mã đã hết hạn. Hãy gửi mã mới."
                            : "Mã đã bị vô hiệu hóa. Hãy thực hiện đăng ký lại.");
                    req.getRequestDispatcher("/WEB-INF/otp/register-verify-otp.jsp").forward(req, resp);
                    return;
                }
                if (accountDao.check(email)) {
                    clearPending(session);
                    req.setAttribute("error", "Gmail này đã được tài khoản khác sử dụng.");
                    req.getRequestDispatcher("view/dangky.jsp").forward(req, resp);
                    return;
                }
                dangkytaikhoan account = new dangkytaikhoan(
                        email,
                        (String) session.getAttribute("registerPendingName"),
                        (String) session.getAttribute("registerPendingPassword"),
                        (String) session.getAttribute("registerPendingPhone"),
                        (String) session.getAttribute("registerPendingAddress"));
                if (!accountDao.dk(account)) {
                    clearPending(session);
                    req.setAttribute("error", "Gmail này đã được tài khoản khác sử dụng hoặc đăng ký thất bại.");
                    req.getRequestDispatcher("view/dangky.jsp").forward(req, resp);
                    return;
                }
                clearPending(session);
                req.changeSessionId();
                CsrfToken.rotate(req);
                req.setAttribute("success", "Đăng ký tài khoản thành công. Bạn có thể đăng nhập.");
                req.getRequestDispatcher("/view/dangnhap.jsp").forward(req, resp);
            } catch (Exception e) {
                getServletContext().log("Register OTP verification failed", e);
                req.setAttribute("error", "Không thể hoàn tất xác thực. Vui lòng thử lại.");
                req.getRequestDispatcher("/WEB-INF/otp/register-verify-otp.jsp").forward(req, resp);
            }
        }
    }

    private static boolean pending(HttpSession session) {
        return session != null
                && session.getAttribute("registerPendingEmail") instanceof String
                && session.getAttribute("registerSessionId") instanceof String
                && session.getAttribute("registerPendingPassword") instanceof String
                && session.getAttribute("registerOtpUntil") instanceof Long
                && (Long) session.getAttribute("registerOtpUntil") > System.currentTimeMillis();
    }

    private static void prepareTimer(HttpServletRequest req, HttpSession session) {
        long now = System.currentTimeMillis();
        req.setAttribute("otpRemainingMillis", Math.max(0L, (Long) session.getAttribute("registerOtpUntil") - now));
        Object resend = session.getAttribute("registerResendAt");
        req.setAttribute("resendRemainingMillis", resend instanceof Long ? Math.max(0L, (Long) resend - now) : 0L);
    }

    private static void clearPending(HttpSession session) {
        session.removeAttribute("registerPendingEmail");
        session.removeAttribute("registerPendingName");
        session.removeAttribute("registerPendingPhone");
        session.removeAttribute("registerPendingAddress");
        session.removeAttribute("registerPendingPassword");
        session.removeAttribute("registerSessionId");
        session.removeAttribute("registerResendCount");
        session.removeAttribute("registerOtpUntil");
        session.removeAttribute("registerResendAt");
    }
}
