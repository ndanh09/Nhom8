package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import util.AdminGuard;
import util.GhnClient;

/**
 * DEMO KẾT NỐI API GIAO HÀNG NHANH (môi trường test) - vai trò QUANLY.
 *
 *  GET /ghnphi                       trang demo (view/ghnphi.jsp): chọn tỉnh > quận > phường + khối lượng, bấm "Tính phí".
 *  GET /ghnphi?api=tinh              danh sách tỉnh (JSON nguyên văn của GHN)
 *  GET /ghnphi?api=quan&id=ID_TINH   danh sách quận
 *  GET /ghnphi?api=phuong&id=ID_QUAN danh sách phường
 *  GET /ghnphi?api=phi&quan=ID&phuong=MA&gram=600   tính phí vận chuyển (KHÔNG tạo đơn)
 *
 * Token nằm ở server (GhnClient), trình duyệt không bao giờ thấy token.
 */
@WebServlet(name = "GhnPhiServlet", urlPatterns = {"/ghnphi"})
public class GhnPhiServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        String api = request.getParameter("api");
        if (api == null || api.isEmpty()) {
            request.setAttribute("daCauHinh", GhnClient.daCauHinh());
            response.setHeader("Cache-Control", "no-store");
            request.getRequestDispatcher("/view/ghnphi.jsp").forward(request, response);
            return;
        }

        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");
        try {
            String kq;
            switch (api) {
                case "tinh":
                    kq = GhnClient.layTinh();
                    break;
                case "quan":
                    kq = GhnClient.layQuan(GhnClient.docInt(request.getParameter("id"), 0));
                    break;
                case "phuong":
                    kq = GhnClient.layPhuong(GhnClient.docInt(request.getParameter("id"), 0));
                    break;
                case "phi":
                    kq = GhnClient.tinhPhiNhieuKien(
                            GhnClient.docInt(request.getParameter("quan"), 0),
                            request.getParameter("phuong"),
                            GhnClient.docInt(request.getParameter("gram"), 0));
                    break;
                default:
                    response.setStatus(400);
                    response.getWriter().write("{\"loi\":\"Tham số api không hợp lệ.\"}");
                    return;
            }
            response.getWriter().write(kq);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            response.setStatus(502);
            response.getWriter().write("{\"loi\":\"Bị ngắt khi gọi GHN.\"}");
        } catch (Exception e) {
            // Không in token; chỉ báo nguyên nhân để demo không bị đứng.
            response.setStatus(502);
            response.getWriter().write("{\"loi\":\"" + GhnClient.escapeJson(e.getMessage()) + "\"}");
        }
    }
}
