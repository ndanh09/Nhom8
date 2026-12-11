package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.dangkytaikhoan;
import modeldao.HoSoKhachHangDAO;
import util.HoSoSession;

/**
 * Trang cá nhân của khách hàng (/trangcanhan) - Hoàng Thanh Sơn.
 *
 * Chỉ khách đã đăng nhập mới vào được. Hồ sơ hiển thị LUÔN là của tài khoản trong session:
 * servlet không đọc email / id từ URL hay form nên không thể xem hồ sơ của người khác bằng cách sửa URL.
 * Không bao giờ lấy hoặc hiển thị mật khẩu.
 */
@WebServlet(name = "TrangCaNhanServlet", urlPatterns = {"/trangcanhan"})
public class TrangCaNhanServlet extends HttpServlet {

    private final HoSoKhachHangDAO dao = new HoSoKhachHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        dangkytaikhoan khach = HoSoSession.khachDangNhap(request);
        if (khach == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        dangkytaikhoan hoSo = dao.layHoSo(khach.getEmail());
        HttpSession session = request.getSession(false);
        if (hoSo == null) {
            // Tài khoản trong session không còn trong DB: chỉ hiển thị phần đang có, không cho sửa.
            request.setAttribute("loi", "Không tìm thấy hồ sơ của tài khoản này trong hệ thống.");
            hoSo = khach;
        } else {
            // Làm mới "user" trong session để Navbar / popup avatar luôn là dữ liệu mới nhất.
            HoSoSession.dongBo(session, hoSo);
        }

        // Thông báo "lưu thành công" do ChinhSuaThongTinServlet đặt trước khi chuyển hướng về đây.
        if (session != null) {
            Object tb = session.getAttribute("hosoThongBao");
            if (tb != null) {
                request.setAttribute("thanhCong", tb);
                session.removeAttribute("hosoThongBao");
            }
        }

        request.setAttribute("hoSo", hoSo);
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/view/trangcanhan.jsp").forward(request, response);
    }
}
