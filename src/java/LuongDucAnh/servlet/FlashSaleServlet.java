package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import model.FlashSale;
import model.FlashSaleSanPham;
import modeldao.FlashSaleDAO;

/**
 * KHÁCH HÀNG: trang Flash Sale - liệt kê các sản phẩm đang được trợ giá trong chương trình đang chạy.
 *   GET /flashsale[?ma=<maflash>]   (không có ma -> chương trình sắp kết thúc sớm nhất)
 * Mở từ thanh thông báo ở trang chủ, khu Flash Sale ở trang chủ và mục "Flash Sale" trong menu.
 */
@WebServlet(name = "FlashSaleServlet", urlPatterns = {"/flashsale"})
public class FlashSaleServlet extends HttpServlet {

    private final FlashSaleDAO dao = new FlashSaleDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        ArrayList<FlashSale> dangChay = dao.layDangChay();
        FlashSale chon = dangChay.isEmpty() ? null : dangChay.get(0);
        try {
            int ma = Integer.parseInt(request.getParameter("ma"));
            for (FlashSale f : dangChay) {
                if (f.getMaflash() == ma) {
                    chon = f;
                    break;
                }
            }
        } catch (NumberFormatException ignore) {
            // không có / sai mã -> dùng chương trình mặc định
        }
        ArrayList<FlashSaleSanPham> dsSp = chon == null ? new ArrayList<FlashSaleSanPham>() : dao.laySanPhamDangGiam(chon);
        int max = 0;
        for (FlashSaleSanPham p : dsSp) {
            max = Math.max(max, p.getPhantramApDung());
        }
        request.setAttribute("dsCT", dangChay);
        request.setAttribute("ct", chon);
        request.setAttribute("dsSp", dsSp);
        request.setAttribute("flashMax", max);
        request.getRequestDispatcher("/view/flashsale.jsp").forward(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Trang Flash Sale cho khách hàng";
    }
}
