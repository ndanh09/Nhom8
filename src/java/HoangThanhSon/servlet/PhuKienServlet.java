package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.PhuKien;
import modeldao.GioHangDAO;
import modeldao.PhuKienDAO;

/**
 * Trang bán phụ kiện phía khách (/phukienservlet) - giao diện giống trang Sản phẩm (nguoidungservlet).
 * Thêm vào giỏ dùng lại POST action=addToCart của /nguoidungservlet nên giỏ hàng và đặt hàng
 * xử lý phụ kiện giống hệt áo đấu.
 */
@WebServlet(name = "PhuKienServlet", urlPatterns = {"/phukienservlet"})
public class PhuKienServlet extends HttpServlet {

    private final PhuKienDAO dao = new PhuKienDAO();
    private final GioHangDAO ghDAO = new GioHangDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<PhuKien> ds = dao.layChoKhach();
        request.setAttribute("listpk", ds);
        // Header dùng "listsp" để dựng danh sách gợi ý của ô tìm kiếm.
        request.setAttribute("listsp", ds);
        request.setAttribute("dsLoai", dao.layDanhSachLoai(true));

        String maKH = (String) request.getSession().getAttribute("email");
        int cartCount = (maKH == null || maKH.trim().isEmpty()) ? 0 : ghDAO.countCart(maKH);
        request.setAttribute("cartCount", cartCount);

        request.getRequestDispatcher("/view/phukien.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Trang bán phụ kiện";
    }
}
