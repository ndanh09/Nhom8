package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;
import model.dangkytaikhoan;
import modeldao.HoSoKhachHangDAO;
import util.AvatarStorage;
import util.CsrfToken;
import util.HoSoSession;

/**
 * Tùy chỉnh thông tin cá nhân của khách hàng (/chinhsuathongtin) - Hoàng Thanh Sơn.
 *
 * GET : form chỉnh sửa (họ tên, số điện thoại, địa chỉ, ảnh đại diện; email chỉ hiển thị).
 * POST: lưu thay đổi (multipart/form-data, có CSRF token).
 *
 * An toàn:
 *  - Tài khoản bị sửa LUÔN là tài khoản trong session. Email / id / mật khẩu / trạng thái / điểm KHÔNG đọc từ form,
 *    nên gửi request thủ công cũng không sửa được tài khoản khác hay các trường nội bộ.
 *  - Ảnh được kiểm tra đuôi + MIME + nội dung thật + dung lượng (util.AvatarStorage).
 */
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 5L * 1024 * 1024,
        maxRequestSize = 6L * 1024 * 1024
)
@WebServlet(name = "ChinhSuaThongTinServlet", urlPatterns = {"/chinhsuathongtin"})
public class ChinhSuaThongTinServlet extends HttpServlet {

    private static final int HOTEN_TOI_DA = 100;
    private static final int SDT_TOI_DA = 15;
    private static final int DIACHI_TOI_DA = 255;
    private static final Pattern SDT_HOP_LE = Pattern.compile("^\\+?[0-9]{9,12}$");
    private static final Pattern KY_TU_CAM = Pattern.compile("[<>\\p{Cntrl}]");

    private final HoSoKhachHangDAO dao = new HoSoKhachHangDAO();

    private static String chuanHoa(String s) {
        return s == null ? "" : s.trim().replaceAll("\\s+", " ");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        dangkytaikhoan khach = HoSoSession.khachDangNhap(request);
        if (khach == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        dangkytaikhoan hoSo = dao.layHoSo(khach.getEmail());
        if (hoSo == null) {
            response.sendRedirect(request.getContextPath() + "/trangcanhan");
            return;
        }
        hienThiForm(request, response, hoSo, hoSo.getHoten(), hoSo.getSodienthoai(), hoSo.getDiachi(), null);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        dangkytaikhoan khach = HoSoSession.khachDangNhap(request);
        if (khach == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        final String email = khach.getEmail().trim();   // CHỈ lấy từ session
        request.setCharacterEncoding("UTF-8");

        List<String> loi = new ArrayList<>();
        dangkytaikhoan hoSo = dao.layHoSo(email);
        if (hoSo == null) {
            response.sendRedirect(request.getContextPath() + "/trangcanhan");
            return;
        }

        // ---- Đọc form (multipart). Vượt giới hạn dung lượng thì Tomcat ném IllegalStateException.
        Part anh = null;
        try {
            anh = request.getPart("avatar");
        } catch (IllegalStateException e) {
            loi.add("Ảnh đại diện vượt quá 5MB. Vui lòng chọn ảnh nhỏ hơn.");
        } catch (ServletException e) {
            anh = null;   // không phải multipart: bỏ qua phần ảnh
        }
        if (!loi.isEmpty()) {
            hienThiForm(request, response, hoSo, hoSo.getHoten(), hoSo.getSodienthoai(), hoSo.getDiachi(), loi);
            return;
        }

        String hoten = chuanHoa(request.getParameter("hoten"));
        String sdt = chuanHoa(request.getParameter("sodienthoai")).replaceAll("[\\s.\\-()]", "");
        String diachi = chuanHoa(request.getParameter("diachi"));

        if (!CsrfToken.isValid(request)) {
            loi.add("Phiên làm việc không hợp lệ hoặc đã hết hạn. Vui lòng thử lại.");
            hienThiForm(request, response, hoSo, hoten, sdt, diachi, loi);
            return;
        }

        // ---- Kiểm tra dữ liệu
        if (hoten.isEmpty()) {
            loi.add("Vui lòng nhập họ và tên.");
        } else if (hoten.length() < 2 || hoten.length() > HOTEN_TOI_DA) {
            loi.add("Họ và tên phải từ 2 đến " + HOTEN_TOI_DA + " ký tự.");
        } else if (KY_TU_CAM.matcher(hoten).find()) {
            loi.add("Họ và tên không được chứa ký tự < > hoặc ký tự điều khiển.");
        }
        if (sdt.isEmpty()) {
            loi.add("Vui lòng nhập số điện thoại.");
        } else if (sdt.length() > SDT_TOI_DA || !SDT_HOP_LE.matcher(sdt).matches()) {
            loi.add("Số điện thoại không hợp lệ (gồm 9 đến 12 chữ số, có thể bắt đầu bằng dấu +).");
        }
        if (diachi.length() > DIACHI_TOI_DA) {
            loi.add("Địa chỉ không được dài quá " + DIACHI_TOI_DA + " ký tự.");
        } else if (KY_TU_CAM.matcher(diachi).find()) {
            loi.add("Địa chỉ không được chứa ký tự < > hoặc ký tự điều khiển.");
        }
        if (!loi.isEmpty()) {
            hienThiForm(request, response, hoSo, hoten, sdt, diachi, loi);
            return;
        }

        if (!dao.daCoCotHoSo()) {
            System.err.println("[HoSo] Bảng dangky chưa có cột avatar / updated_at: hãy chạy migration_hoso_khachhang.sql");
            loi.add("Chức năng cập nhật hồ sơ chưa sẵn sàng (quản trị viên cần chạy migration_hoso_khachhang.sql).");
            hienThiForm(request, response, hoSo, hoten, sdt, diachi, loi);
            return;
        }

        // ---- Lưu ảnh (nếu có chọn) rồi cập nhật DB
        String avatarCu = hoSo.getAvatar();
        String avatarMoi = null;
        try {
            avatarMoi = AvatarStorage.luu(anh);
        } catch (AvatarStorage.AvatarException e) {
            loi.add(e.getMessage());
            hienThiForm(request, response, hoSo, hoten, sdt, diachi, loi);
            return;
        }

        boolean ok = dao.capNhatHoSo(email, hoten, sdt, diachi.isEmpty() ? null : diachi, avatarMoi);
        if (!ok) {
            if (avatarMoi != null) {
                AvatarStorage.xoa(avatarMoi);   // không để lại file mồ côi
            }
            loi.add("Cập nhật thất bại. Tài khoản có thể đang bị khóa hoặc hệ thống đang bận, vui lòng thử lại sau.");
            hienThiForm(request, response, hoSo, hoten, sdt, diachi, loi);
            return;
        }

        if (avatarMoi != null && avatarCu != null && !avatarCu.equals(avatarMoi)) {
            AvatarStorage.xoa(avatarCu);        // ảnh cũ không còn dùng
        }

        // Cập nhật "user" trong session để Navbar hiển thị ngay dữ liệu mới.
        HttpSession session = request.getSession(false);
        HoSoSession.dongBo(session, dao.layHoSo(email));
        if (session != null) {
            session.setAttribute("hosoThongBao", "Đã lưu thay đổi thông tin cá nhân thành công.");
        }
        response.sendRedirect(request.getContextPath() + "/trangcanhan");
    }

    private void hienThiForm(HttpServletRequest request, HttpServletResponse response, dangkytaikhoan hoSo,
            String hoten, String sdt, String diachi, List<String> dsLoi) throws ServletException, IOException {
        request.setAttribute("hoSo", hoSo);
        request.setAttribute("fHoten", hoten);
        request.setAttribute("fSdt", sdt);
        request.setAttribute("fDiachi", diachi);
        request.setAttribute("dsLoi", dsLoi);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        response.setHeader("Cache-Control", "no-store");
        request.getRequestDispatcher("/view/chinhsuathongtin.jsp").forward(request, response);
    }
}
