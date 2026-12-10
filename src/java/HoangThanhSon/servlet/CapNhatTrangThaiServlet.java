package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.TrangThai;
import modeldao.CapNhatTrangThaiDAO;
import util.AdminGuard;

@WebServlet("/capnhattrangthaiservlet")
public class CapNhatTrangThaiServlet extends HttpServlet {

    private CapNhatTrangThaiDAO trangThaiDAO = new CapNhatTrangThaiDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // FIX: trang admin phải đăng nhập admin mới được vào/thao tác.
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        List<TrangThai> listOrder = trangThaiDAO.getAllDanhSachDonHang();

        // FIX: ô "Tìm theo mã đơn, khách hàng, mã SP..." trước đây gửi tham số
        // keyword nhưng servlet bỏ qua nên tìm kiếm không có tác dụng.
        String keyword = request.getParameter("keyword");
        if (keyword != null && !keyword.trim().isEmpty()) {
            String kw = keyword.trim().toLowerCase();
            String kwMa = kw.startsWith("#") ? kw.substring(1) : kw;
            if (kwMa.startsWith("ord-")) {
                kwMa = kwMa.substring(4);
            }
            List<TrangThai> locDs = new java.util.ArrayList<>();
            for (TrangThai tt : listOrder) {
                String maDon = String.valueOf(tt.getMadonhang() > 0 ? tt.getMadonhang() : tt.getMatrangthai());
                String kh = tt.getMakhachhang() == null ? "" : tt.getMakhachhang().toLowerCase();
                String sp = tt.getMasanpham() == null ? "" : tt.getMasanpham().toLowerCase();
                if (maDon.equals(kwMa) || kh.contains(kw) || sp.contains(kw)) {
                    locDs.add(tt);
                }
            }
            listOrder = locDs;
            request.setAttribute("keyword", keyword.trim());
        }

        // GỘP CÁC DÒNG CÙNG 1 ĐƠN: đơn có nhiều sản phẩm / nhiều size được lưu thành nhiều dòng cùng madonhang.
        // Xếp các dòng của 1 đơn liền nhau và chỉ cho 1 ô thao tác chung (xác nhận 1 lần cho cả đơn).
        //  nhomSize:      matrangthai của dòng ĐẦU mỗi đơn -> số dòng của đơn (để rowspan)
        //  nhomTinhTrang: matrangthai của dòng ĐẦU mỗi đơn -> trạng thái đại diện (dòng chưa hủy đầu tiên)
        Map<Integer, List<TrangThai>> nhom = new LinkedHashMap<>();
        for (TrangThai tt : listOrder) {
            int key = tt.getMadonhang() > 0 ? tt.getMadonhang() : -tt.getMatrangthai();
            nhom.computeIfAbsent(key, k -> new ArrayList<>()).add(tt);
        }
        List<TrangThai> sapXep = new ArrayList<>();
        Map<Integer, Integer> nhomSize = new HashMap<>();
        Map<Integer, Integer> nhomTinhTrang = new HashMap<>();
        for (List<TrangThai> g : nhom.values()) {
            TrangThai dau = g.get(0);
            int daiDien = dau.getTinhtrang();
            for (TrangThai t : g) {
                if (t.getTinhtrang() != 3) {
                    daiDien = t.getTinhtrang();
                    break;
                }
            }
            nhomSize.put(dau.getMatrangthai(), g.size());
            nhomTinhTrang.put(dau.getMatrangthai(), daiDien);
            sapXep.addAll(g);
        }
        request.setAttribute("nhomSize", nhomSize);
        request.setAttribute("nhomTinhTrang", nhomTinhTrang);

        request.setAttribute("listOrder", sapXep);

        request.getRequestDispatcher("/view/capnhatTrangthai.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // FIX: trang admin phải đăng nhập admin mới được vào/thao tác.
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if ("capnhatTrangthai".equals(action)) {

            try {

                int matrangthai = Integer.parseInt(
                        request.getParameter("matrangthai")
                );

                int tinhtrangMoi = Integer.parseInt(
                        request.getParameter("tinhtrangMoi")
                );

                // Đơn nhiều sản phẩm / nhiều size: 1 lần bấm áp dụng cho TẤT CẢ dòng của đơn đang ở cùng trạng thái.
                int maDonHang = 0;
                int tinhtrangCu = -1;
                try {
                    maDonHang = Integer.parseInt(request.getParameter("madonhang"));
                    tinhtrangCu = Integer.parseInt(request.getParameter("tinhtrangCu"));
                } catch (NumberFormatException ignore) {
                    maDonHang = 0;
                }

                List<Integer> dsDong = new ArrayList<>();
                if (maDonHang > 0) {
                    dsDong = trangThaiDAO.layDongTheoDon(maDonHang, tinhtrangCu);
                }
                if (dsDong.isEmpty()) {
                    dsDong.add(matrangthai); // đơn cũ không có madonhang, hoặc không tìm thấy dòng -> xử lý 1 dòng như trước
                }

                // Kiểm tra TOÀN BỘ dòng trước; có dòng không hợp lệ thì không đổi dòng nào (tránh đơn bị đổi dở dang).
                for (int ma : dsDong) {
                    String loi = kiemTraTruocKhiDoi(ma, tinhtrangMoi);
                    if (loi != null) {
                        request.getSession().setAttribute("error", loi);
                        response.sendRedirect(request.getContextPath() + "/capnhattrangthaiservlet");
                        return;
                    }
                }

                int thanhCong = 0;
                for (int ma : dsDong) {
                    if (trangThaiDAO.capNhatTrangThai(ma, tinhtrangMoi)) {
                        thanhCong++;
                    }
                }

                if (thanhCong == dsDong.size()) {

                    request.getSession().setAttribute(
                            "message",
                            dsDong.size() > 1
                                    ? "Cập nhật trạng thái đơn hàng thành công cho " + dsDong.size() + " sản phẩm trong đơn!"
                                    : "Cập nhật trạng thái đơn hàng thành công!"
                    );

                } else if (thanhCong > 0) {

                    request.getSession().setAttribute(
                            "error",
                            "Mới cập nhật được " + thanhCong + "/" + dsDong.size()
                            + " sản phẩm trong đơn. Tải lại trang để xem dòng còn lại."
                    );

                } else {

                    request.getSession().setAttribute(
                            "error",
                            "Không thể cập nhật: trạng thái phải đi theo đúng thứ tự Chờ xác nhận → Đã xác nhận → Đang giao (đã đưa cho đơn vị vận chuyển) → Đã giao; khách sẽ bấm Đã nhận hàng (hoặc Hủy đơn trước khi giao xong)."
                    );

                }

            } catch (Exception e) {

                e.printStackTrace();

                request.getSession().setAttribute(
                        "error",
                        "Có lỗi xảy ra khi cập nhật."
                );

            }

        }
        response.sendRedirect(request.getContextPath() + "/capnhattrangthaiservlet");

    }

    /**
     * Các kiểm tra chung trước khi đổi trạng thái 1 dòng. Trả về thông báo lỗi, hoặc null nếu hợp lệ.
     */
    private String kiemTraTruocKhiDoi(int matrangthai, int tinhtrangMoi) {
        // Đơn đang bị khóa (Quản lý đơn hàng) -> không được thao tác gì cho tới khi mở khóa.
        if (modeldao.TrangThaiDAO.donHangBiKhoa(matrangthai)) {
            return "Đơn hàng này đang bị khóa nên không thể thao tác. Vui lòng mở khóa ở trang Quản lý đơn hàng trước.";
        }
        // ÁO THIẾT KẾ: phải được duyệt ở trang Thiết kế màu áo trước.
        if (modeldao.ThietKeMauAoDAO.chuaDuocDuyetMau(matrangthai)) {
            return "Đơn áo thiết kế này chưa được duyệt (trang Thiết kế màu áo).";
        }
        // IN ÁO THEO YÊU CẦU: báo rõ lý do khi dòng có in mà chưa in xong.
        if (tinhtrangMoi == 5 && new modeldao.InAnDAO().chuaInXong(matrangthai)) {
            return "Đơn có dòng in tên/số theo yêu cầu nhưng CHƯA IN XONG. "
                    + "Hãy cập nhật \"Đã in xong\" ở trang In áo theo yêu cầu trước khi xác nhận đơn.";
        }
        return null;
    }

}
