package util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Phân quyền khu quản trị theo 3 VAI TRÒ (lưu ở session "vaiTro"):
 *
 *  - ADMIN    : trang admin (/qtv) + 14 chức năng RIÊNG của admin (QUANLY/CSKH không vào được):
 *               quản trị viên, yêu thích theo tài khoản (/quanlyyeuthichtaikhoan), quản lý thông tin khách hàng,
 *               lịch sử thiết kế áo (/lichsuthietke, chỉ xem), quản lý nhân viên bán hàng, quản lý ca làm,
 *               quản lý nhân sự và lương, quản lý banner, quản lý bài đăng, video giới thiệu,
 *               báo cáo đánh giá + tài khoản vi phạm (/quanlybaocaodanhgia, /quanlycanhcao),
 *               quản lý chất lượng đầu ra, quản lý thanh toán online.
 *               Ngoài ra ADMIN CŨNG vào được toàn bộ nhóm chức năng DÙNG CHUNG bên dưới.
 *
 *  - QUANLY   : NHÂN VIÊN bán hàng. Vào được nhóm chức năng DÙNG CHUNG (ADMIN + QUANLY):
 *               sản phẩm, phụ kiện, size, Top sản phẩm yêu thích; Flash Sale, mã giảm giá (+ mã vận chuyển), quà tặng kèm;
 *               nhập hàng, nhà phân phối, kho hàng; đơn hàng, trạng thái đơn hàng, hóa đơn;
 *               vận chuyển, đổi trả, khiếu nại; thiết kế áo CLB, thiết kế mẫu áo, kiểm tra bố cục & vùng in, in áo,
 *               báo cáo font chữ & mẫu in, tổng hợp đồng phục; doanh thu + các báo cáo đơn hàng
 *               (theo mẫu áo, tỷ lệ đơn, theo đội bóng); quản lý đánh giá; trò chuyện với khách hàng.
 *               Dùng kiemTraAdminHoacQuanLy.
 *
 *  - CSKH     : chăm sóc khách hàng (luồng riêng, email chamsockhachhang@gmail.com): chỉ vào trò chuyện
 *               với khách (/quanlytrochuyen) và khiếu nại đơn hàng (/quanlykhieunai). Hai trang này dùng chung cho
 *               CẢ 3 vai trò (kiemTraAdminQuanLyHoacCskh).
 *
 * Muốn chuyển một trang sang vai trò khác: đổi lời gọi kiemTraAdmin / kiemTraAdminHoacQuanLy / ...
 * ở servlet đó và đổi nhãn menu tương ứng trong web/view/_admin_sidebar.jsp (c:if vaiTro).
 *
 * Session "isAdmin" vẫn được đặt = true cho CẢ 3 vai trò, nghĩa là "đang đăng nhập khu
 * quản trị (không phải khách hàng)" - header/footer/chatbot dùng cờ này. Quyền vào từng
 * trang quản trị phải kiểm tra bằng vai trò (kiemTra...), không dùng isAdmin.
 */
public final class AdminGuard {

    public static final String VAI_TRO = "vaiTro";
    public static final String ADMIN = "ADMIN";
    public static final String QUANLY = "QUANLY";
    public static final String CSKH = "CSKH";

    // ---- Tài khoản cố định (mật khẩu mặc định giống 2 tài khoản admin cũ) ----
    private static final String MAT_KHAU_MAC_DINH = "admin123";
    private static final String[] EMAIL_ADMIN = {
        "anhldth08719@gmail.com",
        "khanhbdth08636@gmail.com"
    };
    private static final String[] EMAIL_QUANLY = {
        "locnxth08880@gmail.com"
    };
    // Vai trò CHĂM SÓC KHÁCH HÀNG (luồng riêng): trò chuyện với khách + khiếu nại đơn hàng.
    private static final String[] EMAIL_CSKH = {
        "chamsockhachhang@gmail.com"
    };

    private AdminGuard() {
    }

    private static boolean co(String[] ds, String email) {
        if (email == null) {
            return false;
        }
        for (String e : ds) {
            if (e.equals(email)) {
                return true;
            }
        }
        return false;
    }

    /** @return ADMIN / QUANLY / CSKH nếu đúng email + mật khẩu của tài khoản cố định, ngược lại null. */
    public static String vaiTroTaiKhoanCoDinh(String email, String matkhau) {
        if (matkhau == null || !MAT_KHAU_MAC_DINH.equals(matkhau)) {
            return null;
        }
        if (co(EMAIL_ADMIN, email)) {
            return ADMIN;
        }
        if (co(EMAIL_QUANLY, email)) {
            return QUANLY;
        }
        if (co(EMAIL_CSKH, email)) {
            return CSKH;
        }
        return null;
    }

    /** Email này thuộc 1 tài khoản quản trị cố định (dùng để báo "Sai mật khẩu" thay vì "không tồn tại"). */
    public static boolean laEmailQuanTriCoDinh(String email) {
        return co(EMAIL_ADMIN, email) || co(EMAIL_QUANLY, email) || co(EMAIL_CSKH, email);
    }

    /**
     * Mở phiên đăng nhập khu quản trị với 1 vai trò. Đổi session id (chống session
     * fixation) và gỡ phiên khách hàng còn sót lại.
     */
    public static void moPhien(HttpServletRequest request, String email, String vaiTro) {
        HttpSession session = request.getSession();
        request.changeSessionId();
        CsrfToken.rotate(request);
        session.removeAttribute("user");
        session.setAttribute("email", email);
        session.setAttribute("isAdmin", true);
        session.setAttribute(VAI_TRO, vaiTro);
    }

    /** Trang đầu tiên của từng vai trò sau khi đăng nhập. */
    public static String trangChu(String vaiTro) {
        if (QUANLY.equals(vaiTro)) {
            return "/nguoibanservlet";
        }
        if (CSKH.equals(vaiTro)) {
            return "/quanlytrochuyen";
        }
        return "/qtv";
    }

    private static String vaiTroHienTai(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || !Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        Object vt = session.getAttribute(VAI_TRO);
        if (ADMIN.equals(vt) || QUANLY.equals(vt) || CSKH.equals(vt)) {
            return (String) vt;
        }
        return null;
    }

    /** Đang đăng nhập khu quản trị (bất kỳ vai trò nào). */
    public static boolean isAdmin(HttpServletRequest request) {
        return vaiTroHienTai(request) != null;
    }

    public static boolean laAdmin(HttpServletRequest request) {
        return ADMIN.equals(vaiTroHienTai(request));
    }

    public static boolean laQuanLy(HttpServletRequest request) {
        return QUANLY.equals(vaiTroHienTai(request));
    }

    public static boolean laCskh(HttpServletRequest request) {
        return CSKH.equals(vaiTroHienTai(request));
    }

    /** ADMIN hoặc QUANLY (nhân viên): nhóm chức năng DÙNG CHUNG. Dùng cho các API JSON/AJAX không được chuyển hướng. */
    public static boolean laAdminHoacQuanLy(HttpServletRequest request) {
        String vt = vaiTroHienTai(request);
        return ADMIN.equals(vt) || QUANLY.equals(vt);
    }

    /** Một trong 3 vai trò (ADMIN / QUANLY / CSKH): trò chuyện với khách và khiếu nại. */
    public static boolean laAdminQuanLyHoacCskh(HttpServletRequest request) {
        String vt = vaiTroHienTai(request);
        return ADMIN.equals(vt) || QUANLY.equals(vt) || CSKH.equals(vt);
    }

    /**
     * @return true nếu đúng vai trò. Nếu không: chưa đăng nhập -> về trang đăng nhập;
     * đã đăng nhập vai trò khác -> về trang chủ của vai trò đó. Trả về false (servlet
     * gọi phải return ngay).
     */
    private static boolean kiemTra(HttpServletRequest request, HttpServletResponse response, String vaiTroCan)
            throws IOException {
        String vt = vaiTroHienTai(request);
        if (vaiTroCan.equals(vt)) {
            return true;
        }
        String dich = vt == null ? "/view/dangnhap.jsp" : trangChu(vt);
        response.sendRedirect(request.getContextPath() + dich);
        return false;
    }

    public static boolean kiemTraAdmin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        return kiemTra(request, response, ADMIN);
    }

    public static boolean kiemTraQuanLy(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        return kiemTra(request, response, QUANLY);
    }

    public static boolean kiemTraCskh(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        return kiemTra(request, response, CSKH);
    }

    /** Trang dùng chung cho 2 vai trò QUANLY và CSKH (ví dụ /quanlykhieunai). */
    public static boolean kiemTraCskhHoacQuanLy(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String vt = vaiTroHienTai(request);
        if (QUANLY.equals(vt) || CSKH.equals(vt)) {
            return true;
        }
        response.sendRedirect(request.getContextPath() + (vt == null ? "/view/dangnhap.jsp" : trangChu(vt)));
        return false;
    }

    /**
     * Trang dùng chung cho 2 vai trò ADMIN và QUANLY (ví dụ /quanlynhaphang). Vai trò khác bị chuyển hướng
     * giống kiemTra: chưa đăng nhập -> trang đăng nhập; vai trò khác -> trang chủ của vai trò đó.
     */
    public static boolean kiemTraAdminHoacQuanLy(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String vt = vaiTroHienTai(request);
        if (ADMIN.equals(vt) || QUANLY.equals(vt)) {
            return true;
        }
        response.sendRedirect(request.getContextPath() + (vt == null ? "/view/dangnhap.jsp" : trangChu(vt)));
        return false;
    }

    /**
     * Trang dùng chung cho CẢ 3 vai trò ADMIN, QUANLY và CSKH (trò chuyện với khách /quanlytrochuyen,
     * khiếu nại /quanlykhieunai). Chưa đăng nhập khu quản trị -> trang đăng nhập.
     */
    public static boolean kiemTraAdminQuanLyHoacCskh(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String vt = vaiTroHienTai(request);
        if (ADMIN.equals(vt) || QUANLY.equals(vt) || CSKH.equals(vt)) {
            return true;
        }
        response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
        return false;
    }
}
