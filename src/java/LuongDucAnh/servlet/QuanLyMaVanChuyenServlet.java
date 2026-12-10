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
import java.sql.Date;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import model.MaGiamGiaVanChuyen;
import modeldao.MaVanChuyenDAO;
import util.AdminGuard;
import util.CsrfToken;

/**
 * LUỒNG QUẢN LÝ SẢN PHẨM (vai trò QUANLY): QUẢN LÝ MÃ GIẢM GIÁ VẬN CHUYỂN.
 *
 *  GET  /quanlymagiamgiavanchuyen?loc=all|hieuluc|khoa|hethan|chuabd&q=...&sua=MÃ
 *       Danh sách mã + thống kê + đơn gần đây dùng mã; sua=MÃ nạp mã vào form để sửa.
 *  POST action=add | update | khoa | mokhoa | xoa   (có CSRF token; xử lý xong chuyển hướng về danh sách)
 *
 * Khách áp mã ở bước thanh toán (DonHangServlet / thongtinkhachhang.jsp); servlet xem trước là MaVanChuyenKhachServlet.
 * Mã giảm giá SẢN PHẨM vẫn do phieugiamgiaservlet quản lý như cũ.
 */
@WebServlet(name = "QuanLyMaVanChuyenServlet", urlPatterns = {"/quanlymagiamgiavanchuyen"})
public class QuanLyMaVanChuyenServlet extends HttpServlet {

    private static final String FORM_LOI = "mvcForm";

    private final MaVanChuyenDAO dao = new MaVanChuyenDAO();

    private static String nz(String s) {
        return s == null ? "" : s;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String loc = nz(request.getParameter("loc"));
        if (!loc.matches("all|hieuluc|khoa|hethan|chuabd")) {
            loc = "all";
        }
        String q = nz(request.getParameter("q")).trim();

        boolean coBang = dao.coBang();
        request.setAttribute("coBang", coBang);
        request.setAttribute("loc", loc);
        request.setAttribute("q", q);
        request.setAttribute("csrfToken", CsrfToken.getOrCreate(request));

        if (coBang) {
            List<MaGiamGiaVanChuyen> tatCa = dao.getDanhSach(null);
            int hieuLuc = 0, khoa = 0, hetHan = 0, chuaBd = 0;
            for (MaGiamGiaVanChuyen m : tatCa) {
                switch (m.getTinhTrang()) {
                    case MaGiamGiaVanChuyen.HIEU_LUC:
                        hieuLuc++;
                        break;
                    case MaGiamGiaVanChuyen.DA_KHOA:
                        khoa++;
                        break;
                    case MaGiamGiaVanChuyen.CHUA_BAT_DAU:
                        chuaBd++;
                        break;
                    default:
                        hetHan++;   // hết hạn hoặc hết lượt
                }
            }
            List<MaGiamGiaVanChuyen> ds = new ArrayList<>();
            String qThuong = q.toLowerCase(Locale.ROOT);
            for (MaGiamGiaVanChuyen m : tatCa) {
                if (!qThuong.isEmpty() && !(nz(m.getMa()).toLowerCase(Locale.ROOT).contains(qThuong)
                        || nz(m.getTenphieu()).toLowerCase(Locale.ROOT).contains(qThuong))) {
                    continue;
                }
                if (!khopLoc(loc, m.getTinhTrang())) {
                    continue;
                }
                ds.add(m);
            }
            long[] suDung = dao.thongKeSuDung();

            request.setAttribute("dsMa", ds);
            request.setAttribute("tk", new int[]{tatCa.size(), hieuLuc, khoa, hetHan, chuaBd});
            request.setAttribute("soDonDung", suDung[0]);
            request.setAttribute("tongTienGiam", suDung[1]);
            request.setAttribute("dsDon", dao.layDonGanDay(15));

            // Form: ưu tiên dữ liệu vừa nhập lỗi (giữ lại cho khỏi gõ lại), sau đó mới tới mã đang sửa
            Object formLoi = session.getAttribute(FORM_LOI);
            session.removeAttribute(FORM_LOI);
            if (formLoi instanceof MaGiamGiaVanChuyen) {
                request.setAttribute("mvc", formLoi);
                request.setAttribute("dangSua", request.getParameter("sua") != null);
            } else if (request.getParameter("sua") != null) {
                MaGiamGiaVanChuyen m = dao.layTheoMa(request.getParameter("sua"));
                if (m != null) {
                    request.setAttribute("mvc", m);
                    request.setAttribute("dangSua", true);
                }
            }
        }
        request.getRequestDispatcher("/view/quanlymagiamgiavanchuyen.jsp").forward(request, response);
    }

    private static boolean khopLoc(String loc, String tinhTrang) {
        switch (loc) {
            case "hieuluc":
                return MaGiamGiaVanChuyen.HIEU_LUC.equals(tinhTrang);
            case "khoa":
                return MaGiamGiaVanChuyen.DA_KHOA.equals(tinhTrang);
            case "hethan":
                return MaGiamGiaVanChuyen.HET_HAN.equals(tinhTrang) || MaGiamGiaVanChuyen.HET_LUOT.equals(tinhTrang);
            case "chuabd":
                return MaGiamGiaVanChuyen.CHUA_BAT_DAU.equals(tinhTrang);
            default:
                return true;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!AdminGuard.kiemTraAdminHoacQuanLy(request, response)) {
            return;
        }
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        String loc = nz(request.getParameter("loc"));
        String q = nz(request.getParameter("q"));
        String quayVe = request.getContextPath() + "/quanlymagiamgiavanchuyen?loc="
                + URLEncoder.encode(loc, StandardCharsets.UTF_8) + "&q=" + URLEncoder.encode(q, StandardCharsets.UTF_8);

        if (!CsrfToken.isValid(request)) {
            session.setAttribute("error", "Phiên làm việc không hợp lệ, vui lòng tải lại trang rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }
        if (!dao.coBang()) {
            session.setAttribute("error", "Database chưa có bảng phieugiamgia_vanchuyen. Hãy chạy migration_magiamgia_vanchuyen.sql "
                    + "(hoặc datn_full_bo_shipper.sql bản mới, PHẦN 23) rồi thử lại.");
            response.sendRedirect(quayVe);
            return;
        }

        try {
            String dich = xuLy(request, session, quayVe);
            response.sendRedirect(dich);
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("error", "Có lỗi xảy ra, vui lòng thử lại.");
            response.sendRedirect(quayVe);
        }
    }

    /** Xử lý 1 thao tác, ghi thông báo vào session, trả về địa chỉ chuyển hướng. */
    private String xuLy(HttpServletRequest request, HttpSession session, String quayVe) {
        String action = nz(request.getParameter("action"));
        String ma = nz(request.getParameter("ma")).trim();

        switch (action) {
            case "add":
            case "update": {
                boolean them = "add".equals(action);
                MaGiamGiaVanChuyen m = new MaGiamGiaVanChuyen();
                String loiNhap = docForm(request, m);
                if (loiNhap == null) {
                    loiNhap = m.kiemTraDuLieu(them);
                }
                if (loiNhap == null && !them && dao.layTheoMa(m.getMa()) == null) {
                    loiNhap = "Không tìm thấy mã " + m.getMa() + " để cập nhật.";
                }
                if (loiNhap == null) {
                    loiNhap = them ? dao.them(m) : dao.sua(m);
                }
                if (loiNhap != null) {
                    session.setAttribute("error", loiNhap);
                    session.setAttribute(FORM_LOI, m);
                    return quayVe + (them ? "" : "&sua=" + URLEncoder.encode(nz(m.getMa()), StandardCharsets.UTF_8));
                }
                session.setAttribute("success", (them ? "Đã thêm" : "Đã cập nhật") + " mã giảm giá vận chuyển " + m.getMa() + ".");
                return quayVe;
            }
            case "khoa":
            case "mokhoa": {
                boolean bat = "mokhoa".equals(action);
                if (ma.isEmpty() || dao.layTheoMa(ma) == null) {
                    session.setAttribute("error", "Không tìm thấy mã giảm giá vận chuyển.");
                } else if (dao.capNhatTrangThai(ma, bat)) {
                    session.setAttribute("success", (bat ? "Đã mở khóa" : "Đã khóa") + " mã " + ma
                            + (bat ? "." : ". Khách không dùng được mã này nữa; đơn đã đặt vẫn giữ nguyên."));
                } else {
                    session.setAttribute("error", "Không cập nhật được trạng thái mã.");
                }
                return quayVe;
            }
            case "xoa": {
                String loi = ma.isEmpty() ? "Thiếu mã cần xóa." : dao.xoa(ma);
                if (loi == null) {
                    session.setAttribute("success", "Đã xóa mã giảm giá vận chuyển " + ma + ".");
                } else {
                    session.setAttribute("error", loi);
                }
                return quayVe;
            }
            default:
                session.setAttribute("error", "Thao tác không hợp lệ.");
                return quayVe;
        }
    }

    /** Đọc form thêm / sửa vào m. Trả về câu báo lỗi nếu có ô số / ngày sai định dạng, ngược lại null. */
    private static String docForm(HttpServletRequest request, MaGiamGiaVanChuyen m) {
        m.setMa(nz(request.getParameter("ma")).trim().toUpperCase(Locale.ROOT));
        m.setTenphieu(nz(request.getParameter("tenphieu")).trim());
        m.setApdung(nz(request.getParameter("apdung")).trim().toUpperCase(Locale.ROOT));
        m.setTrangthai("1".equals(request.getParameter("trangthai")));

        String loi = null;
        try {
            m.setLoaigiam(Integer.parseInt(nz(request.getParameter("loaigiam")).trim()));
        } catch (NumberFormatException e) {
            loi = "Loại giảm không hợp lệ.";
        }
        try {
            m.setGiatrigiam(soHoacKhong(request.getParameter("giatrigiam")));
            m.setGiamtoida(soHoacKhong(request.getParameter("giamtoida")));
            m.setDieukien(soHoacKhong(request.getParameter("dieukien")));
            m.setSoluong(soHoacKhong(request.getParameter("soluong")));
        } catch (NumberFormatException e) {
            if (loi == null) {
                loi = "Giá trị giảm, giảm tối đa, đơn tối thiểu và số lượt phải là số nguyên không âm (tối đa 2 tỷ).";
            }
        }
        try {
            m.setNgaybatdau(Date.valueOf(nz(request.getParameter("ngaybatdau")).trim()));
            m.setNgayketthuc(Date.valueOf(nz(request.getParameter("ngayketthuc")).trim()));
        } catch (IllegalArgumentException e) {
            if (loi == null) {
                loi = "Vui lòng chọn ngày bắt đầu và ngày kết thúc hợp lệ.";
            }
        }
        return loi;
    }

    /** Ô trống = 0; không phải số nguyên không âm -> NumberFormatException. */
    private static int soHoacKhong(String s) {
        String t = nz(s).trim();
        if (t.isEmpty()) {
            return 0;
        }
        int n = Integer.parseInt(t);
        if (n < 0) {
            throw new NumberFormatException("âm");
        }
        return n;
    }

    @Override
    public String getServletInfo() {
        return "Quan ly ma giam gia van chuyen (QLSP)";
    }
}
