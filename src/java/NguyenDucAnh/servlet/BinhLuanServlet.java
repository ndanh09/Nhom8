package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import modeldao.BinhLuanDAO;
import modeldao.DanhGiaDAO;

/**
 * LUỒNG KHÁCH HÀNG - bình luận dưới đánh giá và trả lời bình luận của người khác.
 *
 *  POST /binhluandanhgia : id = mã đánh giá, cha = mã bình luận được trả lời (bỏ trống nếu bình luận mới),
 *                          noidung = nội dung, ma = mã sản phẩm đang xem (để quay về), csrfToken.
 *
 * Danh tính CHỈ lấy từ session (khách phải đăng nhập, quản trị không bình luận).
 */
@WebServlet(name = "BinhLuanServlet", urlPatterns = {"/binhluandanhgia"})
public class BinhLuanServlet extends HttpServlet {

    private final BinhLuanDAO dao = new BinhLuanDAO();
    private final DanhGiaDAO danhGiaDao = new DanhGiaDAO();

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }

    private static Integer so(String s) {
        try {
            int n = Integer.parseInt(trim(s));
            return n > 0 ? n : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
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
        String email = DanhGiaServlet.emailKhach(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }
        String maSanPham = trim(request.getParameter("ma"));
        Integer maDanhGia = so(request.getParameter("id"));
        String quayVe = (!maSanPham.isEmpty() && danhGiaDao.magocTuMaSanPham(maSanPham) != null)
                ? request.getContextPath() + "/chitietsanpham?ma=" + enc(maSanPham)
                + (maDanhGia == null ? "" : "#dg-" + maDanhGia)
                : request.getContextPath() + "/nguoidungservlet";

        int kq = maDanhGia == null ? BinhLuanDAO.KHONG_HOP_LE
                : dao.them(email, maDanhGia, so(request.getParameter("cha")), request.getParameter("noidung"));
        request.getSession().setAttribute(kq == BinhLuanDAO.OK ? "dgThongBao" : "dgLoi", BinhLuanDAO.thongBao(kq));
        response.sendRedirect(quayVe);
    }

    @Override
    public String getServletInfo() {
        return "Servlet bình luận / trả lời bình luận dưới đánh giá (khách hàng)";
    }
}
