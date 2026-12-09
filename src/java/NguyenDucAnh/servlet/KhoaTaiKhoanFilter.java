package servlet;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Locale;
import modeldao.TaiKhoanViPhamDAO;

/**
 * Chặn PHIÊN ĐĂNG NHẬP CÒN SỐNG của khách hàng vừa bị khóa vì đủ 3 lần cảnh cáo.
 *
 * Đăng nhập mới đã bị chặn sẵn (dangnhap.java kiểm tra trạng thái "Đã khóa"), nhưng khách đang đăng nhập có thể
 * còn phiên đến 2 tiếng. Bộ lọc này kiểm tra lại định kỳ (tối đa 15 giây / lần / phiên) và hủy phiên nếu tài khoản
 * bị khóa do vi phạm, rồi đưa về trang đăng nhập.
 *
 * An toàn: chỉ tác động phiên KHÁCH HÀNG; bỏ qua file tĩnh; lỗi truy vấn thì cho đi tiếp (không bao giờ tự đăng xuất oan);
 * chưa chạy migration thì không làm gì. Khóa thủ công của admin không bị ảnh hưởng (giữ nguyên hành vi cũ).
 */
@WebFilter(filterName = "KhoaTaiKhoanFilter", urlPatterns = {"/*"})
public class KhoaTaiKhoanFilter implements Filter {

    private static final String SS_LAN_KIEM_TRA = "khoaTaiKhoanLanKiemTra";
    private static final long CHU_KY_MS = 15_000L;

    private final TaiKhoanViPhamDAO dao = new TaiKhoanViPhamDAO();

    private static boolean laTaiNguyenTinh(String uri) {
        if (uri == null) {
            return false;
        }
        String u = uri.toLowerCase(Locale.ROOT);
        return u.endsWith(".css") || u.endsWith(".js") || u.endsWith(".png") || u.endsWith(".jpg")
                || u.endsWith(".jpeg") || u.endsWith(".gif") || u.endsWith(".svg") || u.endsWith(".ico")
                || u.endsWith(".webp") || u.endsWith(".woff") || u.endsWith(".woff2") || u.endsWith(".map");
    }

    /** Phiên khách hàng đang đăng nhập: có "user" và không phải phiên quản trị. */
    private static String emailPhienKhach(HttpSession session) {
        if (session.getAttribute("user") == null || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        Object email = session.getAttribute("email");
        return (email instanceof String && !((String) email).trim().isEmpty()) ? ((String) email).trim() : null;
    }

    private boolean phaiHuyPhien(HttpSession session) {
        try {
            String email = emailPhienKhach(session);
            if (email == null) {
                return false;
            }
            long now = System.currentTimeMillis();
            Object truoc = session.getAttribute(SS_LAN_KIEM_TRA);
            if (truoc instanceof Long && now - (Long) truoc < CHU_KY_MS) {
                return false;
            }
            session.setAttribute(SS_LAN_KIEM_TRA, now);
            return dao.biKhoaDoViPham(email);
        } catch (IllegalStateException e) {
            return false;   // phiên đã bị hủy ở nơi khác
        }
    }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        if (req instanceof HttpServletRequest && res instanceof HttpServletResponse) {
            HttpServletRequest request = (HttpServletRequest) req;
            HttpServletResponse response = (HttpServletResponse) res;
            if (!laTaiNguyenTinh(request.getRequestURI())) {
                HttpSession session = request.getSession(false);
                if (session != null && phaiHuyPhien(session)) {
                    try {
                        session.invalidate();
                    } catch (IllegalStateException ignore) {
                        // đã hủy rồi
                    }
                    if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                        response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
                    } else {
                        response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp?khoa=1");
                    }
                    return;
                }
            }
        }
        chain.doFilter(req, res);
    }
}
