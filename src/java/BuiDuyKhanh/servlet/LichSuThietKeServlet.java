package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import modeldao.LichSuThietKeDAO;
import util.AdminGuard;

/**
 * LUỒNG QUẢN TRỊ VIÊN (vai trò ADMIN): CHỈ XEM
 *  - tab "Thiết kế đã lưu"  : danh sách thiết kế màu áo khách đã lưu (kèm số lần đặt mua)
 *  - tab "Lịch sử thiết kế" : các lần khách đặt mua áo thiết kế đã thực hiện (trạng thái duyệt + trạng thái đơn)
 * Duyệt / từ chối thiết kế và đơn vẫn làm ở /quanlythietkemauao (luồng Quản lý sản phẩm).
 */
@WebServlet(name = "LichSuThietKeServlet", urlPatterns = {"/lichsuthietke"})
public class LichSuThietKeServlet extends HttpServlet {

    private final LichSuThietKeDAO dao = new LichSuThietKeDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");

        String tab = "lichsu".equals(request.getParameter("tab")) ? "lichsu" : "luu";
        String loc = request.getParameter("loc");
        if (!"0".equals(loc) && !"1".equals(loc) && !"2".equals(loc)) {
            loc = "all";
        }
        String dh = request.getParameter("dh");
        if (!"cho".equals(dh) && !"duyet".equals(dh) && !"tuchoi".equals(dh)) {
            dh = "all";
        }
        String q = request.getParameter("q");
        q = q == null ? "" : q.trim();
        if (q.length() > 100) {
            q = q.substring(0, 100);
        }

        request.setAttribute("tab", tab);
        request.setAttribute("loc", loc);
        request.setAttribute("dh", dh);
        request.setAttribute("q", q);
        request.setAttribute("tkThongKe", dao.thongKe());
        if ("lichsu".equals(tab)) {
            request.setAttribute("dsLichSu", dao.layLichSuDon(dh, q));
        } else {
            request.setAttribute("dsThietKe", dao.layThietKeDaLuu(loc, q));
        }
        request.getRequestDispatcher("/view/lichsuthietke.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Trang chỉ xem, không có thao tác POST
        response.sendRedirect(request.getContextPath() + "/lichsuthietke");
    }
}
