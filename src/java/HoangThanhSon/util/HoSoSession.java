package util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import model.dangkytaikhoan;

/**
 * Tiện ích phiên đăng nhập KHÁCH HÀNG cho trang cá nhân (Hoàng Thanh Sơn).
 * Danh tính của khách LUÔN lấy từ session (đối tượng "user" do dangnhap servlet đặt), không bao giờ từ URL / form.
 */
public final class HoSoSession {

    private HoSoSession() {
    }

    /**
     * Khách hàng đang đăng nhập; null nếu chưa đăng nhập hoặc đang ở phiên quản trị / nhân viên.
     */
    public static dangkytaikhoan khachDangNhap(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        Object u = session.getAttribute("user");
        if (!(u instanceof dangkytaikhoan)) {
            return null;
        }
        dangkytaikhoan khach = (dangkytaikhoan) u;
        String email = khach.getEmail();
        return (email == null || email.trim().isEmpty()) ? null : khach;
    }

    /**
     * Cập nhật lại đối tượng "user" trong session bằng dữ liệu mới nhất từ database để Navbar / popup avatar
     * hiển thị ngay dữ liệu mới. Bản sao này KHÔNG chứa mật khẩu.
     */
    public static void dongBo(HttpSession session, dangkytaikhoan hoSo) {
        if (session == null || hoSo == null) {
            return;
        }
        dangkytaikhoan moi = new dangkytaikhoan(hoSo.getEmail(), hoSo.getHoten(), null,
                hoSo.getSodienthoai(), hoSo.getDiachi());
        moi.setTrangthai(hoSo.getTrangthai());
        moi.setAvatar(hoSo.getAvatar());
        moi.setUpdatedAt(hoSo.getUpdatedAt());
        moi.setDiem(hoSo.getDiem());
        session.setAttribute("user", moi);
    }
}
