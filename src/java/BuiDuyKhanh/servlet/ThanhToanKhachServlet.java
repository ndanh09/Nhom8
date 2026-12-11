package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.PhuongThucThanhToan;
import model.ThanhToanOnline;
import modeldao.ThanhToanOnlineDAO;

/**
 * Trang thanh toán chuyển khoản của KHÁCH HÀNG: /thanhtoanservlet?madonhang=...
 *
 * Hiện ngân hàng đã chọn (chủ tài khoản, số tài khoản, mã QR), số tiền phải chuyển và nội dung chuyển khoản.
 * Khách chuyển xong bấm "Tôi đã chuyển khoản" -> giao dịch sang "Chờ xác nhận"; admin đối chiếu sao kê rồi xác nhận
 * ở trang /quanlythanhtoanonline. Khách chỉ xem/thao tác được đơn CỦA MÌNH (kiểm tra ở DAO bằng email đăng nhập),
 * và số tiền luôn lấy từ server (khách không nhập được).
 *
 * Hình thức thanh toán: TOANBO (chuyển 100% đơn) hoặc DATCOC (chuyển tiền cọc, phần còn lại trả khi nhận hàng).
 * Khách chọn lúc đặt hàng và còn đổi được ở trang này khi chưa báo đã chuyển (action "doihinhthuc").
 */
@WebServlet(name = "ThanhToanKhachServlet", urlPatterns = {"/thanhtoanservlet"})
public class ThanhToanKhachServlet extends HttpServlet {

    private final ThanhToanOnlineDAO dao = new ThanhToanOnlineDAO();

    private static String cat(String s, int max) {
        if (s == null) {
            return null;
        }
        s = s.trim();
        if (s.isEmpty()) {
            return null;
        }
        return s.length() > max ? s.substring(0, max) : s;
    }

    private String emailDangNhap(HttpServletRequest request) {
        Object o = request.getSession().getAttribute("email");
        return o == null || String.valueOf(o).trim().isEmpty() ? null : String.valueOf(o);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = emailDangNhap(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        HttpSession session = request.getSession();
        int madonhang;
        try {
            madonhang = Integer.parseInt(request.getParameter("madonhang"));
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
            return;
        }

        ThanhToanOnline gd = dao.getGiaoDichCuaKhach(madonhang, email);
        if (gd == null) {
            session.setAttribute("error", "Đơn hàng #ORD-" + madonhang + " không có giao dịch chuyển khoản (đơn thanh toán khi nhận hàng).");
            response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
            return;
        }

        PhuongThucThanhToan pt = dao.getPhuongThuc(gd.getMaphuongthuc());
        request.setAttribute("gd", gd);
        request.setAttribute("pt", pt);
        request.setAttribute("dsNganHang", dao.getPhuongThuc(true));
        request.setAttribute("choPhepDatCoc", dao.coCotDatCoc());
        request.setAttribute("tiLeCoc", ThanhToanOnline.TI_LE_COC);
        request.getRequestDispatcher("/view/thanhtoanqr.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = emailDangNhap(request);
        if (email == null) {
            response.sendRedirect(request.getContextPath() + "/view/dangnhap.jsp");
            return;
        }

        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        int madonhang = 0;

        try {
            madonhang = Integer.parseInt(request.getParameter("madonhang"));
            int mathanhtoan = Integer.parseInt(request.getParameter("mathanhtoan"));

            // Giao dịch phải thuộc đơn của chính khách này
            ThanhToanOnline gd = dao.getGiaoDichCuaKhach(madonhang, email);
            if (gd == null || gd.getMathanhtoan() != mathanhtoan) {
                session.setAttribute("error", "Không tìm thấy giao dịch thanh toán.");
                response.sendRedirect(request.getContextPath() + "/trangthaiservlet");
                return;
            }

            if ("dachuyen".equals(action)) {
                String loi = dao.khachBaoDaChuyen(mathanhtoan, email, cat(request.getParameter("ghichukhach"), 200));
                if (loi == null) {
                    session.setAttribute("message", "Đã gửi thông báo chuyển khoản cho đơn #ORD-" + madonhang
                            + ". Cửa hàng sẽ kiểm tra và xác nhận thanh toán của bạn sớm nhất.");
                } else {
                    session.setAttribute("error", loi);
                }
            } else if ("doihinhthuc".equals(action)) {
                String loi = dao.khachDoiHinhThuc(mathanhtoan, email,
                        ThanhToanOnline.chuanHoaHinhThuc(request.getParameter("hinhthuc")));
                if (loi == null) {
                    session.setAttribute("message", "Đã đổi hình thức thanh toán của đơn #ORD-" + madonhang + ".");
                } else {
                    session.setAttribute("error", loi);
                }
            } else if ("doinganhang".equals(action)) {
                String ma = request.getParameter("maphuongthuc");
                String loi = dao.khachDoiNganHang(mathanhtoan, email, ma == null ? "" : ma);
                if (loi != null) {
                    session.setAttribute("error", loi);
                }
            }
        } catch (NumberFormatException e) {
            session.setAttribute("error", "Dữ liệu không hợp lệ.");
        }

        response.sendRedirect(request.getContextPath() + (madonhang > 0
                ? "/thanhtoanservlet?madonhang=" + madonhang : "/trangthaiservlet"));
    }
}
