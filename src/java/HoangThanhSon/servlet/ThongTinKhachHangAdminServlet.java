package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import model.dangkytaikhoan;
import modeldao.HoSoKhachHangDAO;
import util.AdminGuard;
import util.AvatarStorage;
import util.JsonLiteral;

/**
 * QUẢN LÝ THÔNG TIN KHÁCH HÀNG (/admin/thongtinkhachhang) - Hoàng Thanh Sơn.
 *
 * Chức năng RIÊNG, CHỈ XEM, chỉ vai trò ADMIN (AdminGuard). Tách hẳn khỏi "Quản lý đơn hàng" (/quanlykhachhangservlet)
 * và trang tài khoản /qtv.
 *
 *   GET  (không có tham số)        : trang giao diện.
 *   GET  ?ajax=list&keyword&trang  : JSON danh sách (tìm kiếm + phân trang), trang giao diện gọi theo chu kỳ để tự cập nhật.
 *   GET  ?ajax=detail&email=...    : JSON chi tiết 1 khách.
 *
 * Servlet này KHÔNG có POST / PUT / DELETE (trả 405) và DAO phía Admin chỉ có SELECT, nên Admin không thể sửa
 * hay xóa hồ sơ khách hàng qua chức năng này. Không bao giờ trả về mật khẩu.
 */
@WebServlet(name = "ThongTinKhachHangAdminServlet", urlPatterns = {"/admin/thongtinkhachhang"})
public class ThongTinKhachHangAdminServlet extends HttpServlet {

    private static final DateTimeFormatter NGAY_GIO = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
    private static final int KEYWORD_TOI_DA = 100;

    private final HoSoKhachHangDAO dao = new HoSoKhachHangDAO();

    private static String chuoi(String s) {
        return JsonLiteral.quote(s);
    }

    private static int soTrang(String s) {
        try {
            return Math.max(1, Integer.parseInt(s == null ? "1" : s.trim()));
        } catch (NumberFormatException e) {
            return 1;
        }
    }

    private static String layKeyword(HttpServletRequest request) {
        String kw = request.getParameter("keyword");
        if (kw == null) {
            return "";
        }
        kw = kw.trim();
        return kw.length() > KEYWORD_TOI_DA ? kw.substring(0, KEYWORD_TOI_DA) : kw;
    }

    /** Đường dẫn ảnh để hiển thị: chỉ nhận tên file đúng dạng do hệ thống sinh, ngược lại dùng ảnh mặc định. */
    private static String urlAvatar(dangkytaikhoan kh, String cp) {
        String ten = kh.getAvatar();
        return cp + "/image/" + (AvatarStorage.laTenHopLe(ten) ? ten : "avatar_default.png");
    }

    private static String khachJson(dangkytaikhoan kh, String cp) {
        String capNhat = kh.getUpdatedAt() == null ? null
                : NGAY_GIO.format(kh.getUpdatedAt().toInstant().atZone(ZoneId.systemDefault()));
        return "{\"email\":" + chuoi(kh.getEmail())
                + ",\"hoten\":" + chuoi(kh.getHoten())
                + ",\"sodienthoai\":" + chuoi(kh.getSodienthoai())
                + ",\"diachi\":" + chuoi(kh.getDiachi())
                + ",\"trangthai\":" + chuoi(kh.getTrangthai())
                + ",\"diem\":" + kh.getDiem()
                + ",\"avatar\":" + chuoi(urlAvatar(kh, cp))
                + ",\"capnhat\":" + chuoi(capNhat) + "}";
    }

    private static void guiJson(HttpServletResponse response, int status, String body) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        response.getWriter().write(body);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ajax = request.getParameter("ajax");

        if (ajax == null) {
            // Trang giao diện: chưa đăng nhập -> trang đăng nhập; vai trò khác ADMIN -> về trang chủ vai trò đó.
            if (!AdminGuard.kiemTraAdmin(request, response)) {
                return;
            }
            request.setAttribute("keyword", layKeyword(request));
            request.setAttribute("trang", soTrang(request.getParameter("trang")));
            response.setHeader("Cache-Control", "no-store");
            request.getRequestDispatcher("/view/quanlythongtinkhachhang.jsp").forward(request, response);
            return;
        }

        // API AJAX: cùng điều kiện ADMIN (kiemTraAdmin nhưng trả 401 JSON thay vì chuyển hướng HTML).
        if (!AdminGuard.laAdmin(request)) {
            guiJson(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "{\"ok\":false,\"loi\":\"Chưa đăng nhập hoặc không đủ quyền Admin.\"}");
            return;
        }
        final String cp = request.getContextPath();

        if ("list".equals(ajax)) {
            String keyword = layKeyword(request);
            int tong = dao.demKhachHang(keyword);
            int tongTrang = Math.max(1, (tong + HoSoKhachHangDAO.SO_DONG_MOI_TRANG - 1) / HoSoKhachHangDAO.SO_DONG_MOI_TRANG);
            int trang = Math.min(soTrang(request.getParameter("trang")), tongTrang);
            List<dangkytaikhoan> ds = dao.timKhachHang(keyword, trang);

            StringBuilder sb = new StringBuilder(512 + ds.size() * 300);
            sb.append("{\"ok\":true,\"tong\":").append(tong)
                    .append(",\"trang\":").append(trang)
                    .append(",\"tongTrang\":").append(tongTrang)
                    .append(",\"khachHang\":[");
            for (int i = 0; i < ds.size(); i++) {
                if (i > 0) {
                    sb.append(',');
                }
                sb.append(khachJson(ds.get(i), cp));
            }
            sb.append("]}");
            guiJson(response, HttpServletResponse.SC_OK, sb.toString());
            return;
        }

        if ("detail".equals(ajax)) {
            String email = request.getParameter("email");
            if (email == null || email.trim().isEmpty() || email.length() > 100) {
                guiJson(response, HttpServletResponse.SC_BAD_REQUEST, "{\"ok\":false,\"loi\":\"Thiếu email khách hàng.\"}");
                return;
            }
            dangkytaikhoan kh = dao.layChiTiet(email.trim());
            if (kh == null) {
                guiJson(response, HttpServletResponse.SC_NOT_FOUND, "{\"ok\":false,\"loi\":\"Không tìm thấy khách hàng.\"}");
                return;
            }
            guiJson(response, HttpServletResponse.SC_OK, "{\"ok\":true,\"khachHang\":" + khachJson(kh, cp) + "}");
            return;
        }

        guiJson(response, HttpServletResponse.SC_BAD_REQUEST, "{\"ok\":false,\"loi\":\"Yêu cầu không hợp lệ.\"}");
    }

    // Admin chỉ được XEM: mọi phương thức ghi bị từ chối ở backend (không chỉ ẩn nút trên giao diện).
    private static void tuChoiGhi(HttpServletResponse response) throws IOException {
        response.setHeader("Allow", "GET");
        response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "Chức năng này chỉ cho phép xem.");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        tuChoiGhi(response);
    }
}
