package servlet;

import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import modeldao.*;
import model.dangkytaikhoan;
import model.quantrivien;
import util.AdminGuard;
import util.PasswordHash;
import model.NhanVienBanHang;
import model.CaLam;

@WebServlet(name = "dangnhap", urlPatterns = {"/dangnhapsvl"})
public class dangnhap extends HttpServlet {
NhanVienBanHangDAO nhanVienDAO = new NhanVienBanHangDAO();
    CaLamDAO caLamDAO = new CaLamDAO();
    private static final String DA_KHOA = "Đã khóa";

    dangnhapdao dangnhapdao = new dangnhapdao();
    quantriviendao qtvdao = new quantriviendao();

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html><head><title>Servlet dangnhap</title></head>");
            out.println("<body><h1>Servlet dangnhap at " + request.getContextPath() + "</h1></body>");
            out.println("</html>");
        }
    }

    // FIX: doGet trước đây rỗng -> vào /dangnhapsvl bằng GET ra trang trắng.
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
    }

    // FIX: mở phiên đăng nhập KHÁCH HÀNG. Phải gỡ "isAdmin" còn sót lại từ lần admin
    // "đăng xuất" trước đó, nếu không khách đăng nhập sau sẽ vào được trang admin.
    private void batDauPhienKhach(HttpServletRequest request, dangkytaikhoan user) {
        HttpSession session = request.getSession();
        request.changeSessionId();
        session.removeAttribute("isAdmin");
        session.removeAttribute(AdminGuard.VAI_TRO);
        // Mật khẩu chỉ dùng để so khớp lúc đăng nhập, không giữ lại trong session (Trang cá nhân / popup avatar
        // đọc đối tượng "user" này nên tuyệt đối không được mang theo mật khẩu).
        user.setMatkhau(null);
        session.setAttribute("email", user.getEmail());
        session.setAttribute("user", user);
    }

    private static String tien(long v) {
        return String.format("%,d", v).replace(',', '.') + "đ";
    }

    // Chấm công khi nhân viên đăng nhập. Lỗi ở đây KHÔNG được làm hỏng việc đăng nhập.
    private void chamCongNhanVien(HttpSession session, String email) {
        try {
            CaLam ca = caLamDAO.chamCongKhiDangNhap(email);
            if (ca == null) {
                return;
            }
            String gioCa = ca.getBatDauStr() + " - " + ca.getKetThucStr();
            if (ca.getPhutmuon() <= 0) {
                session.setAttribute("success", "Đã chấm công ca " + gioCa + ": đúng giờ.");
            } else if (ca.getTienphat() > 0) {
                session.setAttribute("error", "Đã chấm công ca " + gioCa + ". Bạn đi muộn " + ca.getPhutmuon()
                        + " phút nên bị phạt " + tien(ca.getTienphat()) + " (trừ vào lương tháng).");
            } else {
                session.setAttribute("success", "Đã chấm công ca " + gioCa + ". Bạn đi muộn " + ca.getPhutmuon()
                        + " phút (dưới 30 phút nên chưa bị phạt).");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void baoLoi(HttpServletRequest request, HttpServletResponse response, String loi)
            throws ServletException, IOException {
        request.setAttribute("error", loi);
        request.getRequestDispatcher("/view/dangnhap.jsp").forward(request, response);
    }

    private void baoLoiSaiLoaiTaiKhoan(HttpServletRequest request, HttpServletResponse response,
            boolean taiKhoanNoiBo) throws ServletException, IOException {
        String loi = taiKhoanNoiBo
                ? "Tài khoản này thuộc Admin/Quản lý. Hãy chọn đúng loại tài khoản rồi đăng nhập lại."
                : "Tài khoản này thuộc Khách hàng. Hãy chọn đúng loại tài khoản rồi đăng nhập lại.";
        baoLoi(request, response, loi);
    }

    // So sánh mật khẩu an toàn với null (mật khẩu trong DB có thể NULL -> trước đây NPE/lỗi 500).
    private static boolean khopMatKhau(String trongDb, String nhap) {
        return trongDb != null && nhap != null && trongDb.equals(nhap);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String email = request.getParameter("email");
        String matkhau = request.getParameter("matkhau");
        String loginMode = request.getParameter("loginMode");

        if (!"customer".equals(loginMode) && !"staff".equals(loginMode)) {
            baoLoi(request, response, "Vui lòng chọn Khách hàng hoặc Admin / Quản lý trước khi đăng nhập.");
            return;
        }

        if (email == null || email.trim().isEmpty() || matkhau == null) {
            baoLoi(request, response, "Vui lòng nhập email và mật khẩu");
            return;
        }
        email = email.trim();

        // ----- Tài khoản quản trị cố định (hardcode): ADMIN hoặc QUANLY -----
        String vaiTroCoDinh = AdminGuard.vaiTroTaiKhoanCoDinh(email, matkhau);
        if (vaiTroCoDinh != null) {
            if (!"staff".equals(loginMode)) {
                baoLoiSaiLoaiTaiKhoan(request, response, true);
                return;
            }
            AdminGuard.moPhien(request, email, vaiTroCoDinh);
            response.sendRedirect(request.getContextPath() + AdminGuard.trangChu(vaiTroCoDinh));
            return;
        }

        // ----- Kiểm tra admin trong DB (vai trò ADMIN) -----
        quantrivien qtv = qtvdao.findByEmail(email);
        if (qtv != null) {
            if (!"staff".equals(loginMode)) {
                baoLoiSaiLoaiTaiKhoan(request, response, true);
            } else if (DA_KHOA.equals(qtv.getTrangthai())) {
                baoLoi(request, response, "Tài khoản đã bị khóa");
            } else if (khopMatKhau(qtv.getMatkhau(), matkhau)) {
                AdminGuard.moPhien(request, email, AdminGuard.ADMIN);
                response.sendRedirect(request.getContextPath() + AdminGuard.trangChu(AdminGuard.ADMIN));
            } else {
                baoLoi(request, response, "Sai mật khẩu");
            }
            return;
        }

        // Email của tài khoản quản trị cố định nhưng nhập sai mật khẩu
        if (AdminGuard.laEmailQuanTriCoDinh(email)) {
            if (!"staff".equals(loginMode)) {
                baoLoiSaiLoaiTaiKhoan(request, response, true);
            } else {
                baoLoi(request, response, "Sai mật khẩu");
            }
            return;
        }

        // ----- 2 tài khoản người dùng cố định (hardcode) -----
        boolean fixedEmailExists = "khanh123@gmail.com".equals(email) || "danh123@gmail.com".equals(email);
        if (fixedEmailExists) {
            if (!"customer".equals(loginMode)) {
                baoLoiSaiLoaiTaiKhoan(request, response, false);
                return;
            }
            boolean isFixedUser = ("khanh123@gmail.com".equals(email) && "123".equals(matkhau))
                    || ("danh123@gmail.com".equals(email) && "123".equals(matkhau));
            if (isFixedUser) {
                // Nạp họ tên / sđt / địa chỉ / avatar từ bảng dangky (nếu có dòng) để popup avatar có đủ dữ liệu.
                dangkytaikhoan fixedUser = dangnhapdao.findByEmail(email);
                if (fixedUser == null) {
                    fixedUser = new dangkytaikhoan();
                    fixedUser.setEmail(email);
                }
                batDauPhienKhach(request, fixedUser);
                response.sendRedirect(request.getContextPath() + "/view/trangchu.jsp");
            } else {
                baoLoi(request, response, "Sai mật khẩu");
            }
            return;
        }

      
// ----- Tài khoản nhân viên bán hàng -----
NhanVienBanHang nhanVien = nhanVienDAO.timTheoEmail(email);

if (nhanVien != null) {

    if (!"staff".equals(loginMode)) {
        baoLoiSaiLoaiTaiKhoan(request, response, true);
        return;
    }

    if ("Khóa".equals(nhanVien.getTrangthai())) {
        baoLoi(request, response, "Tài khoản đã bị khóa");
        return;
    }

    if (khopMatKhau(nhanVien.getMatkhau(), matkhau)) {

        HttpSession session = request.getSession();
        request.changeSessionId();

        session.removeAttribute("user");
        session.setAttribute("email", nhanVien.getEmail());
        session.setAttribute("nhanVienBanHang", nhanVien);
        session.setAttribute("isAdmin", true);
        session.setAttribute(AdminGuard.VAI_TRO, AdminGuard.QUANLY);

        // Chấm công theo ca do admin chia: đăng nhập muộn đủ 30 phút bị phạt 50.000đ (trừ vào lương tháng).
        chamCongNhanVien(session, nhanVien.getEmail());

        response.sendRedirect(
            request.getContextPath() + "/nguoibanservlet"
        );
        return;

    } else {
        baoLoi(request, response, "Sai mật khẩu");
        return;
    }
}

// ----- Tài khoản khách hàng thường trong DB -----
dangkytaikhoan userByEmail = dangnhapdao.findByEmail(email);

if (userByEmail == null) {
    baoLoi(request, response, "Tài khoản không tồn tại");
    return;
}

if (!"customer".equals(loginMode)) {
    baoLoiSaiLoaiTaiKhoan(request, response, false);
    return;
}

if (DA_KHOA.equals(userByEmail.getTrangthai())) {
    // Khóa do đủ 3 lần cảnh cáo (báo cáo đánh giá vi phạm) thì nói rõ lý do; khóa thủ công vẫn giữ câu cũ.
    String lyDoKhoa = new TaiKhoanViPhamDAO().layThongBaoDangNhapBiKhoa(userByEmail.getEmail());
    baoLoi(request, response, lyDoKhoa != null ? lyDoKhoa : "Tài khoản đã bị khóa");
    return;
}

if (PasswordHash.matches(matkhau, userByEmail.getMatkhau())) {
    batDauPhienKhach(request, userByEmail);
    response.sendRedirect(request.getContextPath() + "/view/trangchu.jsp");
} else {
    baoLoi(request, response, "Sai mật khẩu");
}
    }}
