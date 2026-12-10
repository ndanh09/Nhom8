package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import model.ThietKeMauAo;
import modeldao.ThietKeMauAoDAO;
import util.AdminGuard;
import util.CsrfToken;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY): xem các THIẾT KẾ MÀU SẮC ÁO khách đã lưu (/thietkemauao).
 *
 *  - Xem xem trước áo, mã HEX từng bộ phận (thân, tay, cổ, bo tay, viền, họa tiết), logo, ghi chú của khách
 *  - Lọc theo trạng thái (Mới / Đã duyệt / Từ chối), tìm theo mã, tên, khách, mã HEX
 *  - Cập nhật trạng thái + ghi chú phản hồi (từ chối thì bắt buộc ghi lý do) - khách thấy ở trang "Thiết kế màu áo"
 *
 *  DUYỆT ĐƠN ÁO THIẾT KẾ (khách đã bấm đặt mua):
 *    GET  ?dh=cho|duyet|tuchoi|all   : danh sách dòng đơn áo thiết kế (mặc định "cho" = chờ duyệt)
 *    POST action=duyetdon            : DUYỆT -> đơn được đẩy sang trang Cập nhật trạng thái đơn hàng (bộ phận quản lý đơn xử lý tiếp)
 *    POST action=tuchoidon           : TỪ CHỐI (bắt buộc lý do) -> đơn tự hủy, hoàn kho, khách thấy lý do
 */
@WebServlet(name = "QuanLyThietKeMauAoServlet", urlPatterns = {"/quanlythietkemauao"})
public class QuanLyThietKeMauAoServlet extends HttpServlet {

    private final ThietKeMauAoDAO dao = new ThietKeMauAoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        // Endpoint nhẹ cho 4 thẻ thống kê: trang gọi định kỳ để số tự nhảy (không cần tải lại trang)
        if ("thongke".equals(request.getParameter("action"))) {
            int[] tk = dao.thongKe();
            int[] don = dao.thongKeDon();
            response.setContentType("application/json;charset=UTF-8");
            response.setHeader("Cache-Control", "no-store");
            response.getWriter().write("{\"choDuyet\":" + dao.demDonChoDuyet() + ",\"moi\":" + tk[0]
                    + ",\"daDuyet\":" + tk[1] + ",\"tuChoi\":" + tk[2]
                    + ",\"donDaDuyet\":" + don[1] + ",\"donTuChoi\":" + don[2] + "}");
            return;
        }
        String loc = request.getParameter("loc");
        if (loc == null || !loc.matches("0|1|2")) {
            loc = "all";
        }
        String q = request.getParameter("q") == null ? "" : request.getParameter("q").trim();

        String dh = request.getParameter("dh");
        if (dh == null || !dh.matches("cho|duyet|tuchoi|all")) {
            dh = "cho";
        }

        request.setAttribute("loc", loc);
        request.setAttribute("q", q);
        request.setAttribute("dh", dh);
        request.setAttribute("dsDonMau", dao.layDonMau(dh));
        request.setAttribute("soDonChoDuyet", dao.demDonChoDuyet());
        request.setAttribute("dsThietKe", dao.layDanhSach(loc, q));
        request.setAttribute("tk", dao.thongKe());
        request.setAttribute("tkDon", dao.thongKeDon());   // {chờ duyệt, đã duyệt, từ chối} tính theo đơn
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));
        request.getRequestDispatcher("/view/quanlythietkemauao.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String loc = request.getParameter("loc") == null ? "all" : request.getParameter("loc");
        String q = request.getParameter("q") == null ? "" : request.getParameter("q");
        String dh = request.getParameter("dh") == null ? "cho" : request.getParameter("dh");
        String quayVe = request.getContextPath() + "/quanlythietkemauao?loc=" + URLEncoder.encode(loc, StandardCharsets.UTF_8)
                + "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8) + "&dh=" + URLEncoder.encode(dh, StandardCharsets.UTF_8);

        if (!CsrfToken.isValid(request)) {
            session.setAttribute("error", "Phiên làm việc không hợp lệ, vui lòng tải lại trang rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }

        try {
            if ("capnhat".equals(request.getParameter("action"))) {
                int kq = dao.capNhatTrangThai(docSo(request.getParameter("mathietke"), 0),
                        docSo(request.getParameter("trangthai"), -1), request.getParameter("ghichuadmin"));
                switch (kq) {
                    case 1:
                        session.setAttribute("success", "Đã cập nhật thiết kế. Khách thấy phản hồi ở trang \"Thiết kế màu áo\".");
                        break;
                    case -1:
                        session.setAttribute("error", "Trạng thái không hợp lệ!");
                        break;
                    case -2:
                        session.setAttribute("error", "Từ chối thiết kế thì cần ghi lý do cho khách!");
                        break;
                    default:
                        session.setAttribute("error", "Không cập nhật được thiết kế!");
                }
            } else if ("duyetdon".equals(request.getParameter("action"))) {
                if (dao.duyetDon(docSo(request.getParameter("matrangthai"), 0)) == 1) {
                    session.setAttribute("success", "Đã DUYỆT đơn áo thiết kế. Đơn đã được đẩy sang trang Cập nhật trạng thái đơn hàng.");
                } else {
                    session.setAttribute("error", "Không duyệt được: đơn đã được xử lý trước đó, khách đã hủy hoặc đơn đang bị khóa.");
                }
            } else if ("tuchoidon".equals(request.getParameter("action"))) {
                int kq = dao.tuChoiDon(docSo(request.getParameter("matrangthai"), 0), request.getParameter("lydo"));
                if (kq == 1) {
                    session.setAttribute("success", "Đã TỪ CHỐI đơn áo thiết kế: đơn được hủy, hoàn lại kho. Khách thấy lý do ở trang Đơn hàng.");
                } else if (kq == -2) {
                    session.setAttribute("error", "Từ chối đơn thì cần ghi lý do cho khách!");
                } else {
                    session.setAttribute("error", "Không từ chối được: đơn đã được xử lý trước đó, khách đã hủy hoặc đơn đang bị khóa.");
                }
            } else {
                session.setAttribute("error", "Thao tác không hợp lệ!");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
        }
        response.sendRedirect(quayVe);
    }

    private static int docSo(String s, int macDinh) {
        try {
            return Integer.parseInt(s == null ? "" : s.trim());
        } catch (NumberFormatException e) {
            return macDinh;
        }
    }

    @Override
    public String getServletInfo() {
        return "Quản lý thiết kế màu sắc áo - luồng quản lý sản phẩm (QUANLY)";
    }
}
