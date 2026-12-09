package servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.*;
import model.*;
import modeldao.*;
import jakarta.servlet.http.HttpSession;
import util.CsrfToken;
import util.OTPManager;
import java.util.Locale;
import java.util.regex.Pattern;

@WebServlet(name="dangky", urlPatterns={"/dangkysvl"})
public class dangky extends HttpServlet {
    dangkydao dao = new dangkydao();
    private static final Pattern GMAIL = Pattern.compile("^[A-Z0-9._%+-]+@gmail\\.com$", Pattern.CASE_INSENSITIVE);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        // FIX: dangky.jsp không dùng "listdk"; trước đây nạp cả bảng tài khoản (kèm mật khẩu)
        // vào request mỗi lần mở trang đăng ký -> thừa và dễ rò rỉ dữ liệu.
        request.getRequestDispatcher("view/dangky.jsp").forward(request, response);
    } 

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
    throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        try {
            if ("đăng ký".equals(action)) {
                if (!CsrfToken.isValid(request)) {
                    request.setAttribute("error", "Yêu cầu không hợp lệ. Vui lòng tải lại trang.");
                    forward(request, response);
                    return;
                }
                String email = request.getParameter("email");
                String hoten = request.getParameter("hoten");
                String matkhau = request.getParameter("matkhau"); 
                String sodienthoai = request.getParameter("sodienthoai");
                String diachi = request.getParameter("diachi");
                email = email == null ? "" : email.trim().toLowerCase(Locale.ROOT);

                if (email.isEmpty() || matkhau == null || matkhau.isEmpty()
                        || hoten == null || hoten.trim().isEmpty()) {
                    request.setAttribute("error", "Vui lòng nhập đầy đủ họ tên, email và mật khẩu");
                } else if (!GMAIL.matcher(email).matches()) {
                    request.setAttribute("error", "Vui lòng nhập địa chỉ Gmail hợp lệ");
                } else if (matkhau.length() < 8 || matkhau.length() > 100) {
                    request.setAttribute("error", "Mật khẩu cần từ 8 đến 100 ký tự");
                } else if (sodienthoai == null || sodienthoai.trim().isEmpty()) {
                    request.setAttribute("error", "Vui lòng nhập số điện thoại");
                } else if (dao.check(email)) {
                    request.setAttribute("error", "Email đã được đăng ký");
                } else {
                    HttpSession session = request.getSession();
                    session.setAttribute("registerPendingEmail", email);
                    session.setAttribute("registerPendingName", hoten.trim());
                    session.setAttribute("registerPendingPhone", sodienthoai.trim());
                    session.setAttribute("registerPendingAddress", diachi == null ? "" : diachi.trim());
                    session.setAttribute("registerPendingPassword", matkhau);
                    session.setAttribute("registerSessionId", session.getId());
                    session.setAttribute("registerResendCount", 0);
                    try {
                        new OTPManager().issue(email, "CUSTOMER", "REGISTER", request.getRemoteAddr(), session.getId());
                        session.setAttribute("registerOtpUntil", System.currentTimeMillis() + 300_000L);
                        session.setAttribute("registerResendAt", System.currentTimeMillis() + 60_000L);
                        CsrfToken.rotate(request);
                        response.sendRedirect(request.getContextPath() + "/verifyregisterotp");
                        return;
                    } catch (OTPLoginDAO.RateLimitException e) {
                        clearPending(session);
                        request.setAttribute("error", "Vui lòng chờ trước khi gửi mã OTP mới.");
                    } catch (Exception e) {
                        clearPending(session);
                        getServletContext().log("Register OTP delivery failed", e);
                        request.setAttribute("error", "Không gửi được mã xác thực. Vui lòng kiểm tra cấu hình Gmail hoặc thử lại.");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Đăng ký thất bại, vui lòng thử lại sau");
        }
        request.getRequestDispatcher("view/dangky.jsp").forward(request, response);
    }

    private void forward(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("view/dangky.jsp").forward(request, response);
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
