package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import modeldao.BaoCaoDanhGiaDAO;
import modeldao.DanhGiaDAO;

/**
 * LUỒNG KHÁCH HÀNG - báo cáo đánh giá không phù hợp.
 *
 *  POST /baocaodanhgia  : gửi báo cáo (id = mã đánh giá, lydo = mã lý do, mota = mô tả thêm, ma = mã sản phẩm đang xem)
 *
 * Danh tính người báo cáo CHỈ lấy từ session. Mọi điều kiện (đánh giá còn hiển thị, chưa bị xác nhận vi phạm,
 * không phải đánh giá của chính mình, chưa báo cáo trước đó) được kiểm tra lại ở BaoCaoDanhGiaDAO.
 */
@WebServlet(name = "BaoCaoDanhGiaServlet", urlPatterns = {"/baocaodanhgia"})
public class BaoCaoDanhGiaServlet extends HttpServlet {

    private final BaoCaoDanhGiaDAO dao = new BaoCaoDanhGiaDAO();
    private final DanhGiaDAO danhGiaDao = new DanhGiaDAO();

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/nguoidungservlet");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!util.CsrfToken.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Yêu cầu không hợp lệ.");
            return;
        }
        // Danh tính chỉ lấy từ session; tài khoản quản trị không báo cáo được
        String email = DanhGiaServlet.emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        // Trang quay về: trang chi tiết sản phẩm đang xem (chỉ chấp nhận mã sản phẩm có thật)
        String maSanPham = trim(request.getParameter("ma"));
        String quayVe = (!maSanPham.isEmpty() && danhGiaDao.magocTuMaSanPham(maSanPham) != null)
                ? request.getContextPath() + "/chitietsanpham?ma=" + enc(maSanPham) + "#danhgia"
                : request.getContextPath() + "/nguoidungservlet";

        int maDanhGia = -1;
        try {
            maDanhGia = Integer.parseInt(trim(request.getParameter("id")));
        } catch (NumberFormatException ignore) {
            // để -1 -> DAO trả về BC_KHONG_HOP_LE
        }

        int kq = dao.guiBaoCao(maDanhGia, email, trim(request.getParameter("lydo")), request.getParameter("mota"));
        request.getSession().setAttribute(kq == BaoCaoDanhGiaDAO.BC_OK ? "dgThongBao" : "dgLoi",
                BaoCaoDanhGiaDAO.thongBaoBaoCao(kq));
        response.sendRedirect(quayVe);
    }

    @Override
    public String getServletInfo() {
        return "Servlet báo cáo đánh giá không phù hợp (khách hàng)";
    }
}
