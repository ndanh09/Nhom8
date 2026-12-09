package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.GioHang;
import util.GhnClient;
import util.PhiShipGhn;

/**
 * API cho KHÁCH HÀNG ở trang thanh toán: chọn tỉnh > quận > phường rồi hiện ngay phí ship của GHN.
 * (Khác /ghnphi là trang demo chỉ dành cho quản lý.)
 *
 *  GET /ghn-diachi?api=tinh                      danh sách tỉnh (JSON nguyên văn của GHN)
 *  GET /ghn-diachi?api=quan&id=ID_TINH           danh sách quận
 *  GET /ghn-diachi?api=phuong&id=ID_QUAN         danh sách phường
 *  GET /ghn-diachi?api=phi&quan=ID&phuong=MA     -> {"ok":true,"tieuchuan":22000,"nhanh":33000}
 *                                                   {"ok":false,"loi":"..."}
 *
 * Cần đăng nhập. Khối lượng do server tính từ giỏ hàng đã chọn, token GHN chỉ nằm ở server.
 */
@WebServlet(name = "GhnDiaChiServlet", urlPatterns = {"/ghn-diachi"})
public class GhnDiaChiServlet extends HttpServlet {

    @Override
    @SuppressWarnings("unchecked")
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-store");

        HttpSession session = request.getSession();
        String email = (String) session.getAttribute("email");
        if (email == null || email.trim().isEmpty()) {
            response.setStatus(401);
            response.getWriter().write("{\"ok\":false,\"loi\":\"Vui lòng đăng nhập.\"}");
            return;
        }
        String api = request.getParameter("api");
        try {
            String kq;
            if ("tinh".equals(api)) {
                kq = GhnClient.layTinhCache();
            } else if ("quan".equals(api)) {
                kq = GhnClient.layQuanCache(GhnClient.docInt(request.getParameter("id"), 0));
            } else if ("phuong".equals(api)) {
                kq = GhnClient.layPhuongCache(GhnClient.docInt(request.getParameter("id"), 0));
            } else if ("phi".equals(api)) {
                List<GioHang> ds = (List<GioHang>) session.getAttribute("listCart");
                int[] phi = PhiShipGhn.tinh(
                        GhnClient.docInt(request.getParameter("quan"), 0),
                        request.getParameter("phuong"), ds);
                kq = "{\"ok\":true,\"tieuchuan\":" + phi[0] + ",\"nhanh\":" + phi[1] + "}";
            } else {
                response.setStatus(400);
                response.getWriter().write("{\"ok\":false,\"loi\":\"Tham số api không hợp lệ.\"}");
                return;
            }
            response.getWriter().write(kq);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            response.setStatus(502);
            response.getWriter().write("{\"ok\":false,\"loi\":\"Bị ngắt khi gọi GHN.\"}");
        } catch (Exception e) {
            // Không in token; chỉ báo nguyên nhân để khách biết và thử lại.
            response.setStatus(502);
            response.getWriter().write("{\"ok\":false,\"loi\":\"" + GhnClient.escapeJson(e.getMessage()) + "\"}");
        }
    }
}
