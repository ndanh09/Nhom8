package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import model.PhuKien;
import modeldao.GioHangDAO;
import modeldao.PhuKienDAO;

/**
 * Chi tiết 1 phụ kiện (/chitietphukien?ma=...). Tách riêng khỏi /chitietsanpham vì trang đó
 * dựng nút chọn size S-XXXL, còn phụ kiện không có size.
 */
@WebServlet(name = "ChiTietPhuKienServlet", urlPatterns = {"/chitietphukien"})
public class ChiTietPhuKienServlet extends HttpServlet {

    private final PhuKienDAO dao = new PhuKienDAO();
    private final GioHangDAO ghDAO = new GioHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String ma = request.getParameter("ma");
        PhuKien sp = dao.layTheoMaChoKhach(ma);
        if (sp == null) {
            response.sendRedirect(request.getContextPath() + "/phukienservlet");
            return;
        }

        List<PhuKien> tatCa = dao.layChoKhach();

        // Phụ kiện cùng loại (tối đa 4, bỏ chính nó, chỉ lấy hàng đang bán).
        List<PhuKien> cungLoai = new ArrayList<>();
        String loai = sp.getLoai();
        if (loai != null && !loai.trim().isEmpty()) {
            for (PhuKien p : tatCa) {
                if (p.getMasanpham().equals(sp.getMasanpham())
                        || p.getLoai() == null || !loai.trim().equalsIgnoreCase(p.getLoai().trim())
                        || !"1".equals(p.getTrangthai())) {
                    continue;
                }
                cungLoai.add(p);
                if (cungLoai.size() >= 4) {
                    break;
                }
            }
        }

        request.setAttribute("sp", sp);
        // JSP dùng chung cách viết với trang chi tiết áo: dsSize là danh sách "biến thể" (ở đây chỉ có 1).
        List<PhuKien> dsSize = new ArrayList<>();
        dsSize.add(sp);
        request.setAttribute("dsSize", dsSize);
        request.setAttribute("dsCungLoai", cungLoai);
        request.setAttribute("listsp", tatCa);

        String maKH = (String) request.getSession().getAttribute("email");
        int cartCount = (maKH == null || maKH.trim().isEmpty()) ? 0 : ghDAO.countCart(maKH);
        request.setAttribute("cartCount", cartCount);

        // Mục "Đánh giá & nhận xét" giống trang chi tiết áo (dùng chung danhGia.jsp + DanhGiaServlet).
        // dgTrang: để các liên kết lọc sao trong danhGia.jsp quay về đúng trang chi tiết phụ kiện.
        request.setAttribute("dgTrang", "/chitietphukien");
        DanhGiaServlet.napDanhGiaSanPham(request, sp.getMasanpham(), request.getParameter("sao"));

        request.getRequestDispatcher("/view/chitietphukien.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Chi tiết phụ kiện";
    }
}
