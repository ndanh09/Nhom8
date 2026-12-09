package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import model.dangkytaikhoan;
import modeldao.DoiMatKhauDAO;
import util.CsrfToken;
import util.HoSoSession;
import util.PasswordHash;

@WebServlet(name = "DoiMatKhauServlet", urlPatterns = {"/doimatkhau"})
public class DoiMatKhauServlet extends HttpServlet {

    private final DoiMatKhauDAO dao = new DoiMatKhauDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (HoSoSession.khachDangNhap(request) == null) {
            hienThiLoiDangNhap(request, response, "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại");
            return;
        }
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/WEB-INF/view/doimatkhau.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null) {
            hienThiLoiDangNhap(request, response, "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại");
            return;
        }
        if (!CsrfToken.isValid(request)) {
            hienThiForm(request, response, "Yêu cầu không hợp lệ, vui lòng tải lại trang");
            return;
        }

        dangkytaikhoan khach = HoSoSession.khachDangNhap(request);
        if (khach == null || khach.getEmail() == null || khach.getEmail().trim().isEmpty()) {
            hienThiForm(request, response, "Không thể xác định tài khoản");
            return;
        }

        String hienTai = request.getParameter("currentPassword");
        String moi = request.getParameter("newPassword");
        String xacNhan = request.getParameter("confirmPassword");
        if (trong(hienTai) || trong(moi) || trong(xacNhan)) {
            hienThiForm(request, response, "Vui lòng nhập đầy đủ thông tin");
            return;
        }
        if (moi.length() < PasswordHash.MIN_PASSWORD_LENGTH) {
            hienThiForm(request, response, "Mật khẩu mới phải có ít nhất 8 ký tự");
            return;
        }
        if (moi.length() > PasswordHash.MAX_PASSWORD_LENGTH) {
            hienThiForm(request, response, "Mật khẩu mới vượt quá độ dài cho phép");
            return;
        }
        if (!moi.equals(xacNhan)) {
            hienThiForm(request, response, "Mật khẩu xác nhận không khớp");
            return;
        }

        try {
            DoiMatKhauDAO.Result result = dao.doiMatKhau(khach.getEmail().trim(), hienTai, moi);
            switch (result) {
                case SUCCESS:
                    session.setAttribute("hosoThongBao", "Đổi mật khẩu thành công");
                    response.sendRedirect(request.getContextPath() + "/trangcanhan");
                    return;
                case WRONG_CURRENT_PASSWORD:
                    hienThiForm(request, response, "Mật khẩu hiện tại không chính xác");
                    return;
                case SAME_AS_CURRENT_PASSWORD:
                    hienThiForm(request, response, "Mật khẩu mới không được trùng mật khẩu hiện tại");
                    return;
                case ACCOUNT_NOT_FOUND:
                    hienThiForm(request, response, "Không thể xác định tài khoản");
                    return;
                default:
                    hienThiForm(request, response, "Đổi mật khẩu thất bại, vui lòng thử lại");
            }
        } catch (SQLException | IllegalStateException e) {
            getServletContext().log("Customer password update failed", e);
            hienThiForm(request, response, "Đổi mật khẩu thất bại, vui lòng thử lại");
        }
    }

    private static boolean trong(String value) {
        return value == null || value.isEmpty();
    }

    private void hienThiForm(HttpServletRequest request, HttpServletResponse response, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/WEB-INF/view/doimatkhau.jsp").forward(request, response);
    }

    private void hienThiLoiDangNhap(HttpServletRequest request, HttpServletResponse response, String error)
            throws ServletException, IOException {
        request.setAttribute("error", error);
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/view/dangnhap.jsp").forward(request, response);
    }
}
