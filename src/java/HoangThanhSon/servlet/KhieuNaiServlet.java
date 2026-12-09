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
import java.util.Arrays;
import modeldao.GioHangDAO;
import modeldao.KhieuNaiDAO;

/**
 * Khiếu nại đơn hàng phía khách (/khieunaiservlet).
 *
 * GET : form gửi khiếu nại mới (chọn đơn đang giao / đã giao, tuỳ chọn chọn sản phẩm, loại, nội dung, ảnh minh chứng)
 *       và danh sách khiếu nại của chính khách kèm phản hồi của cửa hàng. ?madonhang=... chọn sẵn đơn.
 * POST: action=gui.
 * Nhân viên xử lý ở /quanlykhieunai (tab "Khiếu nại đơn hàng" trong Quản lý sản phẩm).
 */
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 5,
        maxRequestSize = 1024 * 1024 * 10
)
@WebServlet(name = "KhieuNaiServlet", urlPatterns = {"/khieunaiservlet"})
public class KhieuNaiServlet extends HttpServlet {

    public static final int NOIDUNG_TOI_THIEU = 10;
    public static final int NOIDUNG_TOI_DA = 1000;

    private final KhieuNaiDAO dao = new KhieuNaiDAO();
    private final GioHangDAO ghDAO = new GioHangDAO();

    /** Email khách hàng đang đăng nhập; null nếu chưa đăng nhập hoặc đang ở phiên quản trị. */
    private static String emailKhach(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null
                || Boolean.TRUE.equals(session.getAttribute("isAdmin"))) {
            return null;
        }
        String email = (String) session.getAttribute("email");
        return (email == null || email.trim().isEmpty()) ? null : email.trim();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        int donChon = 0;
        try {
            donChon = Integer.parseInt(String.valueOf(request.getParameter("madonhang")).trim());
        } catch (NumberFormatException ignored) {
        }

        request.setAttribute("dsDon", dao.layDonCoTheKhieuNai(email));
        request.setAttribute("dsKhieuNai", dao.layCuaKhach(email));
        request.setAttribute("dsLoai", Arrays.asList(KhieuNaiDAO.LOAI));
        request.setAttribute("donChon", donChon);
        request.setAttribute("noiDungToiThieu", NOIDUNG_TOI_THIEU);
        request.setAttribute("noiDungToiDa", NOIDUNG_TOI_DA);
        request.setAttribute("listsp", new ArrayList<>());     // header dùng listsp cho ô tìm kiếm gợi ý
        request.setAttribute("cartCount", ghDAO.countCart(email));
        request.getRequestDispatcher("/view/khieunai.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        int donDangChon = 0;

        try {
            if (!"gui".equals(lam(request.getParameter("action")))) {
                throw new IllegalArgumentException("Yêu cầu không hợp lệ!");
            }

            int madonhang;
            try {
                madonhang = Integer.parseInt(lam(request.getParameter("madonhang")));
            } catch (NumberFormatException e) {
                throw new IllegalArgumentException("Vui lòng chọn đơn hàng cần khiếu nại!");
            }
            donDangChon = madonhang;

            String loai = lam(request.getParameter("loai"));
            if (!Arrays.asList(KhieuNaiDAO.LOAI).contains(loai)) {
                throw new IllegalArgumentException("Vui lòng chọn loại khiếu nại!");
            }

            String noiDung = lam(request.getParameter("noidung"));
            if (noiDung.length() < NOIDUNG_TOI_THIEU) {
                throw new IllegalArgumentException("Nội dung khiếu nại cần ít nhất " + NOIDUNG_TOI_THIEU
                        + " ký tự để cửa hàng hiểu rõ vấn đề!");
            }
            if (noiDung.length() > NOIDUNG_TOI_DA) {
                throw new IllegalArgumentException("Nội dung khiếu nại tối đa " + NOIDUNG_TOI_DA + " ký tự!");
            }

            String maSanPham = lam(request.getParameter("masanpham"));

            String anh = "";
            Part part = request.getPart("hinhanh");
            if (part != null && part.getSize() > 0) {
                anh = util.ImageStorage.luuAnh(part, "kn_");   // chỉ nhận file ảnh hợp lệ
            }

            int id = dao.taoKhieuNai(email, madonhang, maSanPham, loai, noiDung, anh);
            session.setAttribute("msgKhieuNai", String.format("Đã gửi khiếu nại KN%05d. "
                    + "Cửa hàng sẽ xem xét và phản hồi ngay tại trang này.", id));
            donDangChon = 0;
        } catch (IllegalArgumentException e) {
            session.setAttribute("errKhieuNai", e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errKhieuNai", "Không gửi được khiếu nại. Hãy kiểm tra database đã có bảng khieunai chưa.");
        }
        response.sendRedirect(request.getContextPath() + "/khieunaiservlet"
                + (donDangChon > 0 ? "?madonhang=" + donDangChon : ""));
    }

    private static String lam(String s) {
        return s == null ? "" : s.trim();
    }

    @Override
    public String getServletInfo() {
        return "Khiếu nại đơn hàng (khách hàng)";
    }
}
