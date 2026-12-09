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
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import model.KiemTraChatLuong;
import model.TrangThai;
import modeldao.KiemTraChatLuongDAO;
import modeldao.TrangThaiDAO;
import util.AdminGuard;

/**
 * Trang admin: Quản lý chất lượng đầu ra - kiểm tra hàng trước khi giao cho khách.
 *
 * Mỗi đơn hàng có tối đa 1 phiếu kiểm tra gồm 6 tiêu chí (đúng mẫu, đúng size, đủ số lượng, ngoại quan,
 * tem nhãn/phụ kiện, đóng gói). Thiếu 1 tiêu chí => "Không đạt" (kết quả do SERVER tính, không tin dữ liệu
 * client gửi lên). Đơn không đạt phải chọn hướng xử lý và được đánh dấu "Đã xử lý" khi xong.
 * Chỉ vai trò ADMIN được vào.
 */
@WebServlet(name = "QuanLyChatLuongDauRaServlet", urlPatterns = {"/quanlychatluongdaura"})
public class QuanLyChatLuongDauRaServlet extends HttpServlet {

    private final KiemTraChatLuongDAO dao = new KiemTraChatLuongDAO();

    private static String locHopLe(String loc) {
        if (KiemTraChatLuongDAO.LOC_CHUA.equals(loc) || KiemTraChatLuongDAO.LOC_DAT.equals(loc)
                || KiemTraChatLuongDAO.LOC_KHONG_DAT.equals(loc) || KiemTraChatLuongDAO.LOC_CHUA_XU_LY.equals(loc)) {
            return loc;
        }
        return "";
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
        String keyword = cat(request.getParameter("keyword"), 100);

        List<KiemTraChatLuong> ds = new ArrayList<>();
        if (daMigration) {
            // Form kiểm tra 1 đơn: ?action=kiemtra&madonhang=...
            if ("kiemtra".equals(request.getParameter("action"))) {
                try {
                    int ma = Integer.parseInt(request.getParameter("madonhang"));
                    KiemTraChatLuong don = dao.getTheoDon(ma);
                    if (don == null) {
                        request.getSession().setAttribute("error", "Không tìm thấy đơn hàng #" + ma + " hoặc đơn đã bị hủy hết.");
                    } else {
                        List<TrangThai> dong = new ArrayList<>();
                        for (TrangThai tt : new TrangThaiDAO().getChiTietHoaDon(ma)) {
                            if (tt.getTinhtrang() != 3) {   // bỏ dòng đã hủy
                                dong.add(tt);
                            }
                        }
                        request.setAttribute("donSua", don);
                        request.setAttribute("dongDon", dong);
                    }
                } catch (NumberFormatException e) {
                    // bỏ qua: không hiện form
                }
            }

            ds = dao.getDanhSach(loc, keyword);
            Map<String, Integer> tk = dao.thongKe();
            request.setAttribute("thongKe", tk);

            int daKiem = tk.get("dat") + tk.get("khongdat");
            double tyLeDat = daKiem == 0 ? 0 : Math.round(tk.get("dat") * 1000.0 / daKiem) / 10.0;
            request.setAttribute("tyLeDat", tyLeDat);
            request.setAttribute("daKiem", daKiem);
        }

        // Nhãn các tiêu chí lỗi cho biểu đồ "Lỗi thường gặp" (khóa khớp KiemTraChatLuongDAO.thongKe)
        List<String[]> dsLoi = new ArrayList<>();
        dsLoi.add(new String[]{"loi_mau", "Sai mẫu / mã sản phẩm"});
        dsLoi.add(new String[]{"loi_size", "Sai size"});
        dsLoi.add(new String[]{"loi_soluong", "Thiếu số lượng"});
        dsLoi.add(new String[]{"loi_ngoaiquan", "Lỗi ngoại quan"});
        dsLoi.add(new String[]{"loi_tem", "Thiếu tem nhãn / phụ kiện"});
        dsLoi.add(new String[]{"loi_donggoi", "Đóng gói chưa đạt"});
        request.setAttribute("dsLoi", dsLoi);

        request.setAttribute("dsDon", ds);
        request.setAttribute("locKetQua", loc);
        request.setAttribute("keyword", keyword);
        request.setAttribute("dsHuongXuLy", KiemTraChatLuongDAO.HUONG_XU_LY);
        request.getRequestDispatcher("/view/quanlychatluongdaura.jsp").forward(request, response);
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
        String keyword = cat(request.getParameter("keyword"), 100);
        String quayLai = "";   // phần query nối vào URL khi quay lại

        try {
            switch (action == null ? "" : action) {

                case "luu": {
                    int madonhang = Integer.parseInt(request.getParameter("madonhang"));
                    quayLai = "?action=kiemtra&madonhang=" + madonhang;   // lỗi -> ở lại form

                    KiemTraChatLuong don = dao.getTheoDon(madonhang);
                    if (don == null) {
                        session.setAttribute("error", "Không tìm thấy đơn hàng #" + madonhang + " hoặc đơn đã bị hủy hết.");
                        quayLai = "";
                        break;
                    }

                    KiemTraChatLuong k = new KiemTraChatLuong();
                    k.setMadonhang(madonhang);
                    // Checkbox được tích = tiêu chí đạt
                    k.setDungmau(request.getParameter("dungmau") != null);
                    k.setDungsize(request.getParameter("dungsize") != null);
                    k.setDusoluong(request.getParameter("dusoluong") != null);
                    k.setNgoaiquantot(request.getParameter("ngoaiquantot") != null);
                    k.setTemphukien(request.getParameter("temphukien") != null);
                    k.setDonggoitot(request.getParameter("donggoitot") != null);
                    k.setGhichu(cat(request.getParameter("ghichu"), 500));

                    boolean datHet = k.isDungmau() && k.isDungsize() && k.isDusoluong()
                            && k.isNgoaiquantot() && k.isTemphukien() && k.isDonggoitot();
                    k.setKetqua(datHet ? KiemTraChatLuong.DAT : KiemTraChatLuong.KHONG_DAT);

                    if (!datHet) {
                        String huong = request.getParameter("huongxuly");
                        if (!KiemTraChatLuongDAO.huongXuLyHopLe(huong)) {
                            session.setAttribute("error", "Đơn không đạt: vui lòng chọn hướng xử lý.");
                            break;
                        }
                        if (k.getGhichu() == null) {
                            session.setAttribute("error", "Đơn không đạt: vui lòng ghi rõ lỗi gặp phải vào ô ghi chú.");
                            break;
                        }
                        k.setHuongxuly(huong);
                    }

                    Object email = session.getAttribute("email");
                    k.setNguoikiemtra(email == null ? "admin" : String.valueOf(email));

                    boolean ok = dao.luu(k);
                    if (ok) {
                        session.setAttribute("success", datHet
                                ? "Đơn #" + madonhang + " đạt chất lượng, đã lưu phiếu kiểm tra."
                                : "Đơn #" + madonhang + " KHÔNG ĐẠT, đã lưu phiếu và chuyển sang danh sách chờ xử lý.");
                        quayLai = "";
                    } else {
                        session.setAttribute("error", "Không lưu được phiếu kiểm tra. Kiểm tra đã chạy migration_chatluong_daura.sql chưa.");
                    }
                    break;
                }

                case "daxuly": {
                    int ma = Integer.parseInt(request.getParameter("makiemtra"));
                    boolean ok = dao.danhDauDaXuLy(ma);
                    session.setAttribute(ok ? "success" : "error",
                            ok ? "Đã đánh dấu xử lý xong lỗi của phiếu #" + ma + "."
                               : "Không cập nhật được (phiếu không tồn tại hoặc đã xử lý rồi).");
                    break;
                }

                case "xoa": {
                    int ma = Integer.parseInt(request.getParameter("makiemtra"));
                    boolean ok = dao.xoa(ma);
                    session.setAttribute(ok ? "success" : "error",
                            ok ? "Đã xóa phiếu kiểm tra #" + ma + ". Đơn hàng quay về trạng thái chưa kiểm tra."
                               : "Không tìm thấy phiếu kiểm tra.");
                    break;
                }

                default:
                    break;
            }
        } catch (NumberFormatException e) {
            session.setAttribute("error", "Dữ liệu nhập vào không hợp lệ.");
            quayLai = "";
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra khi xử lý yêu cầu.");
            quayLai = "";
        }

        // Giữ lại bộ lọc khi quay về danh sách
        StringBuilder url = new StringBuilder(request.getContextPath()).append("/quanlychatluongdaura").append(quayLai);
        String sep = quayLai.isEmpty() ? "?" : "&";
        if (!loc.isEmpty()) {
            url.append(sep).append("loc=").append(loc);
            sep = "&";
        }
        if (keyword != null) {
            url.append(sep).append("keyword=").append(URLEncoder.encode(keyword, StandardCharsets.UTF_8));
        }
        response.sendRedirect(url.toString());
    }
}
