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
import java.util.List;
import java.util.Map;
import model.PhuongThucThanhToan;
import model.ThanhToanOnline;
import modeldao.ThanhToanOnlineDAO;
import util.AdminGuard;

/**
 * Trang admin: Quản lý thanh toán online.
 *
 * - Khách chọn chuyển khoản 1 trong các ngân hàng khi đặt hàng (xem ThanhToanKhachServlet); khi khách báo
 *   "đã chuyển khoản" giao dịch sang "Chờ xác nhận" và hiện nổi bật ở đây để admin đối chiếu rồi xác nhận.
 * - Admin cũng có thể tự ghi nhận giao dịch cho 1 đơn (khách chuyển ngoài luồng đặt hàng).
 * - Xác nhận đã thu tiền / đánh dấu thất bại / hoàn tiền; mọi chuyển trạng thái có điều kiện ở DAO
 *   nên không thu hay hoàn tiền 2 lần.
 * - Bật/tắt ngân hàng, sửa chủ tài khoản / số tài khoản; thống kê tiền đã thu theo ngân hàng.
 * Giao dịch không có chức năng xóa (giữ sổ để đối soát). Chỉ vai trò ADMIN được vào.
 */
@WebServlet(name = "QuanLyThanhToanOnlineServlet", urlPatterns = {"/quanlythanhtoanonline"})
public class QuanLyThanhToanOnlineServlet extends HttpServlet {

    private static final long TIEN_TOI_DA = 10_000_000_000L;

    private final ThanhToanOnlineDAO dao = new ThanhToanOnlineDAO();

    private static String locHopLe(String loc) {
        if (ThanhToanOnlineDAO.LOC_CHO.equals(loc) || ThanhToanOnlineDAO.LOC_XAC_NHAN.equals(loc)
                || ThanhToanOnlineDAO.LOC_DA.equals(loc)
                || ThanhToanOnlineDAO.LOC_LOI.equals(loc) || ThanhToanOnlineDAO.LOC_HOAN.equals(loc)) {
            return loc;
        }
        return "";
    }

    private static String ptHopLe(String pt) {
        return pt != null && pt.matches("[A-Z0-9_]{1,20}") ? pt : "";
    }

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

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");

        boolean daMigration = dao.daChayMigration();
        request.setAttribute("thieuMigration", !daMigration);

        String loc = locHopLe(request.getParameter("loc"));
        String pt = ptHopLe(request.getParameter("pt"));
        String keyword = cat(request.getParameter("keyword"), 100);

        if (daMigration) {
            Map<String, Long> tk = dao.thongKe();
            request.setAttribute("thongKe", tk);

            // Tỷ lệ thành công = giao dịch đã thu tiền (kể cả đã hoàn) / giao dịch đã có kết quả (thu được + thất bại)
            long thanhCong = tk.get("da_sl") + tk.get("hoan_sl");
            long coKetQua = thanhCong + tk.get("loi_sl");
            double tyLe = coKetQua == 0 ? 0 : Math.round(thanhCong * 1000.0 / coKetQua) / 10.0;
            request.setAttribute("tyLeThanhCong", tyLe);

            request.setAttribute("thongKePT", dao.thongKeTheoPhuongThuc());
            request.setAttribute("dsGiaoDich", dao.getDanhSach(loc, pt, keyword));
            request.setAttribute("dsPhuongThuc", dao.getPhuongThuc(false));
            request.setAttribute("dsPhuongThucBat", dao.getPhuongThuc(true));
            request.setAttribute("choPhepDatCoc", dao.coCotDatCoc());
            request.setAttribute("tiLeCoc", ThanhToanOnline.TI_LE_COC);
        }

        request.setAttribute("locTrangThai", loc);
        request.setAttribute("ptLoc", pt);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/view/quanlythanhtoanonline.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!AdminGuard.kiemTraAdmin(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        String action = request.getParameter("action");
        String loc = locHopLe(request.getParameter("loc"));
        String pt = ptHopLe(request.getParameter("pt"));
        String keyword = cat(request.getParameter("keyword"), 100);

        Object emailObj = session.getAttribute("email");
        String nguoi = emailObj == null ? "admin" : String.valueOf(emailObj);

        try {
            switch (action == null ? "" : action) {

                case "them": {
                    int madonhang = Integer.parseInt(request.getParameter("madonhang").trim());
                    if (madonhang <= 0) {
                        throw new NumberFormatException();
                    }
                    String ma = ptHopLe(request.getParameter("maphuongthuc"));
                    PhuongThucThanhToan phuongThuc = ma.isEmpty() ? null : dao.getPhuongThuc(ma);
                    if (phuongThuc == null || !phuongThuc.isBat()) {
                        session.setAttribute("error", "Ngân hàng không hợp lệ hoặc đang tắt.");
                        break;
                    }

                    long sotien = 0;   // 0 = lấy đúng tổng tiền đơn
                    String tienStr = cat(request.getParameter("sotien"), 20);
                    if (tienStr != null) {
                        sotien = Long.parseLong(tienStr.replaceAll("[.,\\s]", ""));
                        if (sotien <= 0 || sotien > TIEN_TOI_DA) {
                            session.setAttribute("error", "Số tiền không hợp lệ.");
                            break;
                        }
                    }

                    boolean daNhanTien = "da".equals(request.getParameter("trangthai"));
                    String magd = cat(request.getParameter("magiaodich"), 100);
                    if (daNhanTien && magd == null) {
                        session.setAttribute("error", "Ghi nhận ĐÃ THANH TOÁN cần nhập mã giao dịch ngân hàng/ví.");
                        break;
                    }

                    ThanhToanOnline g = new ThanhToanOnline();
                    g.setMadonhang(madonhang);
                    g.setMaphuongthuc(ma);
                    g.setSotien(sotien);
                    g.setHinhthuc(request.getParameter("hinhthuc"));   // TOANBO (mặc định) hoặc DATCOC
                    g.setMagiaodich(magd);
                    g.setGhichu(cat(request.getParameter("ghichu"), 500));
                    g.setNguoitao(nguoi);

                    String loi = dao.them(g, daNhanTien);
                    if (loi == null) {
                        session.setAttribute("success", "Đã ghi nhận giao dịch " + (daNhanTien ? "ĐÃ THANH TOÁN" : "chờ thanh toán")
                                + (g.isDatCoc() ? " (đặt cọc)" : "")
                                + " cho đơn #" + madonhang + " (" + phuongThuc.getTenphuongthuc() + ").");
                    } else {
                        session.setAttribute("error", loi);
                    }
                    break;
                }

                case "xacnhan": {
                    int ma = Integer.parseInt(request.getParameter("mathanhtoan"));
                    String loi = dao.xacNhan(ma, cat(request.getParameter("magiaodich"), 100), nguoi);
                    session.setAttribute(loi == null ? "success" : "error",
                            loi == null ? "Đã xác nhận thu tiền cho giao dịch #" + ma + "." : loi);
                    break;
                }

                case "thatbai": {
                    int ma = Integer.parseInt(request.getParameter("mathanhtoan"));
                    String lydo = cat(request.getParameter("lydo"), 300);
                    String loi = dao.danhDauThatBai(ma, lydo == null ? "Admin đánh dấu thất bại" : lydo, nguoi);
                    session.setAttribute(loi == null ? "success" : "error",
                            loi == null ? "Đã đánh dấu giao dịch #" + ma + " thất bại." : loi);
                    break;
                }

                case "hoan": {
                    int ma = Integer.parseInt(request.getParameter("mathanhtoan"));
                    String loi = dao.hoanTien(ma, cat(request.getParameter("lydo"), 300), nguoi);
                    session.setAttribute(loi == null ? "success" : "error",
                            loi == null ? "Đã ghi nhận hoàn tiền cho giao dịch #" + ma + "." : loi);
                    break;
                }

                case "pt_luu": {
                    String ma = ptHopLe(request.getParameter("maphuongthuc"));
                    if (ma.isEmpty() || dao.getPhuongThuc(ma) == null) {
                        session.setAttribute("error", "Không tìm thấy ngân hàng.");
                        break;
                    }
                    boolean bat = request.getParameter("bat") != null;
                    String soTk = cat(request.getParameter("sotaikhoan"), 30);
                    if (soTk != null && !soTk.matches("[0-9 ]{4,30}")) {
                        session.setAttribute("error", "Số tài khoản chỉ gồm chữ số.");
                        break;
                    }
                    boolean ok = dao.capNhatPhuongThuc(ma, bat, cat(request.getParameter("tenchutk"), 100),
                            soTk == null ? null : soTk.replace(" ", ""), cat(request.getParameter("thongtin"), 300));
                    session.setAttribute(ok ? "success" : "error",
                            ok ? "Đã lưu cấu hình ngân hàng " + ma + (bat ? " (đang bật)." : " (đang tắt).")
                               : "Không lưu được cấu hình ngân hàng.");
                    break;
                }

                default:
                    break;
            }
        } catch (NumberFormatException e) {
            session.setAttribute("error", "Dữ liệu nhập vào không hợp lệ (mã đơn và số tiền phải là số).");
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra khi xử lý yêu cầu.");
        }

        // Giữ lại bộ lọc khi quay về danh sách
        StringBuilder url = new StringBuilder(request.getContextPath()).append("/quanlythanhtoanonline");
        String sep = "?";
        if (!loc.isEmpty()) {
            url.append(sep).append("loc=").append(loc);
            sep = "&";
        }
        if (!pt.isEmpty()) {
            url.append(sep).append("pt=").append(pt);
            sep = "&";
        }
        if (keyword != null) {
            url.append(sep).append("keyword=").append(URLEncoder.encode(keyword, StandardCharsets.UTF_8));
        }
        response.sendRedirect(url.toString());
    }
}
