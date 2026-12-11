package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import model.FlashGia;
import model.FlashSale;
import model.FlashSaleSanPham;
import model.GioHang;
import model.SanPhamYeuThich;
import model.nguoidung;

/**
 * Truy vấn các bảng "flashsale", "flashsale_sanpham" (migration_flashsale.sql) và các cột maflash / maflashsp /
 * giagoc của bảng "trangthai".
 *
 * CÁCH TÍNH GIÁ (làm hết ở SERVER, không tin giá trình duyệt gửi lên):
 *  - Chương trình "đang chạy" = trangthai bật AND giờ hiện tại (giờ máy chủ SQL) nằm trong [bắt đầu, kết thúc).
 *  - Chương trình áp dụng TOÀN BỘ sản phẩm: giảm phantram % cho mọi sản phẩm.
 *  - Chương trình chọn sản phẩm: chỉ sản phẩm có trong flashsale_sanpham (theo MÃ GỐC, gộp mọi size), dùng % riêng nếu có,
 *    không thì dùng % của chương trình; nếu có đặt số suất (soluong > 0) thì hết suất là quay về giá thường.
 *  - Nhiều chương trình cùng chạy một lúc: sản phẩm lấy mức giá THẤP NHẤT (có lợi cho khách), không cộng dồn.
 *
 * Các hàm đọc không ném lỗi: lỗi SQL (vd. chưa chạy migration_flashsale.sql) -> coi như không có Flash Sale
 * để cửa hàng vẫn bán bình thường.
 *
 * Phân luồng dùng DAO này:
 *  - Khách hàng  : apDungGia (trang chủ / sản phẩm / chi tiết), dongBoGiaGioHang, kiemTraTruocKhiDat, ghiNhanBanFlash
 *  - Quản trị viên (ADMIN): layTatCa, layTheoMa, them, sua, datTrangThai, xoa, laySanPhamTrongCT, layUngVien,
 *    themSanPham, suaSanPham, xoaSanPham
 */
public class FlashSaleDAO {

    public static final int PHAN_TRAM_TOI_THIEU = 1;
    public static final int PHAN_TRAM_TOI_DA = 90;

    /** Điều kiện "chương trình đang chạy" (bảng flashsale đặt bí danh f). */
    private static final String DK_DANG_CHAY
            = "f.trangthai = 1 AND GETDATE() >= f.thoigianbatdau AND GETDATE() < f.thoigianketthuc";

    /** Đơn chưa bị hủy (tinhtrang = 3 là hủy / hoàn trả). */
    private static final String DK_KHONG_HUY = "ISNULL(t.tinhtrang, 0) <> 3";

    // ==================================================================
    // Ảnh chụp các chương trình đang chạy (nạp 1 lần cho mỗi lần tính giá)
    // ==================================================================
    private static class CT {
        int maflash;
        String ten;
        boolean tatCa;
        int pt;
        int giay;
    }

    private static class Dong {
        int id;
        Integer pt;
        int soluong;
        int daban;
    }

    private static class Snapshot {
        final List<CT> cts = new ArrayList<>();
        final Map<Integer, Map<String, Dong>> dong = new HashMap<>();   // maflash -> magoc -> dòng
        Map<String, String> magoc = new HashMap<>();                      // masanpham -> magoc
        // Phụ kiện không tham gia Flash Sale (kể cả chương trình "áp dụng tất cả sản phẩm").
        final java.util.Set<String> phuKien = new java.util.HashSet<>();

        boolean rong() {
            return cts.isEmpty();
        }
    }

    /**
     * Khóa so khớp mã sản phẩm / mã gốc: bỏ khoảng trắng thừa 2 đầu và không phân biệt hoa thường.
     * SQL Server so sánh '=' bỏ qua khoảng trắng cuối và hoa/thường, còn HashMap của Java thì không - trước đây nhờ đó
     * trang Flash Sale (so khớp bằng SQL) thấy sản phẩm nhưng trang chủ / giỏ hàng (so khớp bằng Java) không tính được giá giảm.
     */
    private static String kh(String s) {
        return s == null ? null : s.trim().toLowerCase(java.util.Locale.ROOT);
    }

    private Snapshot napSnapshot(Connection con) {
        Snapshot s = new Snapshot();
        if (con == null) {
            return s;
        }
        try {
            boolean canChon = false;
            String sqlCt = "SELECT f.maflash, f.tenchuongtrinh, f.apdungtatca, f.phantram, "
                    + "DATEDIFF(SECOND, GETDATE(), f.thoigianketthuc) AS giay "
                    + "FROM flashsale f WHERE " + DK_DANG_CHAY;
            try (PreparedStatement ps = con.prepareStatement(sqlCt); ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CT ct = new CT();
                    ct.maflash = rs.getInt("maflash");
                    ct.ten = rs.getString("tenchuongtrinh");
                    ct.tatCa = rs.getBoolean("apdungtatca");
                    ct.pt = rs.getInt("phantram");
                    ct.giay = Math.max(0, rs.getInt("giay"));
                    s.cts.add(ct);
                    if (!ct.tatCa) {
                        canChon = true;
                    }
                }
            }
            // Phụ kiện và "Áo thiết kế riêng" (áo nền để khách mua áo tự thiết kế màu) không tham gia Flash Sale.
            try (PreparedStatement ps = con.prepareStatement("SELECT masanpham FROM nguoiban WHERE danhmuc IN (?, ?)")) {
                ps.setString(1, PhuKienDAO.DANH_MUC);
                ps.setString(2, ThietKeMauAoDAO.DANH_MUC_AO_NEN);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        s.phuKien.add(kh(rs.getString(1)));
                    }
                }
            }
            if (!canChon) {
                return s;
            }

            String sqlDong = "SELECT fsp.id, fsp.maflash, fsp.magoc, fsp.phantram, fsp.soluong, "
                    + "ISNULL((SELECT SUM(t.soluong) FROM trangthai t WHERE t.maflashsp = fsp.id AND " + DK_KHONG_HUY + "), 0) AS daban "
                    + "FROM flashsale_sanpham fsp INNER JOIN flashsale f ON f.maflash = fsp.maflash WHERE " + DK_DANG_CHAY;
            try (PreparedStatement ps = con.prepareStatement(sqlDong); ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Dong d = new Dong();
                    d.id = rs.getInt("id");
                    int pt = rs.getInt("phantram");
                    d.pt = rs.wasNull() ? null : pt;
                    d.soluong = rs.getInt("soluong");
                    d.daban = rs.getInt("daban");
                    s.dong.computeIfAbsent(rs.getInt("maflash"), k -> new HashMap<>()).put(kh(rs.getString("magoc")), d);
                }
            }

            try (PreparedStatement ps = con.prepareStatement("SELECT masanpham, magoc FROM nguoiban WHERE magoc IS NOT NULL");
                    ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    s.magoc.put(kh(rs.getString("masanpham")), kh(rs.getString("magoc")));
                }
            }
        } catch (Exception e) {
            // Chưa chạy migration (hoặc lỗi DB) -> coi như không có Flash Sale.
            e.printStackTrace();
            return new Snapshot();
        }
        return s;
    }

    /** Giá sau giảm, làm tròn đến 1 đồng. */
    public static int giaSauGiam(int giaGoc, int phantram) {
        long v = ((long) giaGoc * (100 - phantram) + 50) / 100;
        return (int) Math.max(0, v);
    }

    /**
     * @param tinhCaHetSuat true = vẫn trả về chương trình dù đã hết suất (conLai = 0) - dùng khi ghi nhận đơn
     *                      để phân biệt "dòng này đã tính giá Flash" với "dòng này giá thường".
     */
    private FlashGia tinhGia(Snapshot s, String masanpham, int giaGoc, boolean tinhCaHetSuat) {
        if (s == null || s.rong() || giaGoc <= 0) {
            return null;
        }
        if (s.phuKien.contains(kh(masanpham))) {
            return null;   // phụ kiện luôn bán giá thường
        }
        FlashGia tot = null;
        String magoc = s.magoc.get(kh(masanpham));
        for (CT ct : s.cts) {
            int pt = ct.pt;
            int conLai = -1;
            int idsp = 0;
            if (!ct.tatCa) {
                Map<String, Dong> m = s.dong.get(ct.maflash);
                Dong d = (m == null || magoc == null) ? null : m.get(magoc);
                if (d == null) {
                    continue;
                }
                if (d.pt != null) {
                    pt = d.pt;
                }
                idsp = d.id;
                if (d.soluong > 0) {
                    conLai = Math.max(0, d.soluong - d.daban);
                    if (conLai == 0 && !tinhCaHetSuat) {
                        continue;   // hết suất -> quay về giá thường
                    }
                }
            }
            int gia = giaSauGiam(giaGoc, pt);
            if (gia >= giaGoc) {
                continue;
            }
            if (tot == null || gia < tot.getGiaFlash()) {
                tot = new FlashGia(ct.maflash, idsp, ct.ten, pt, giaGoc, gia, conLai, ct.giay);
            }
        }
        return tot;
    }

    // ==================================================================
    // KHÁCH HÀNG: hiển thị giá Flash Sale
    // ==================================================================
    private void apDungVao(Snapshot s, nguoidung sp) {
        if (sp == null || sp.getGiagoc() > 0) {
            return;   // đã áp dụng rồi
        }
        FlashGia g = tinhGia(s, sp.getMasanpham(), sp.getGiasanpham(), false);
        if (g == null) {
            return;
        }
        sp.setGiagoc(sp.getGiasanpham());
        sp.setGiasanpham(g.getGiaFlash());
        sp.setPhantramflash(g.getPhantram());
        sp.setConlaiflash(g.getConLai());
        sp.setFlashgiay(g.getGiayConLai());
    }

    /** Đổi giasanpham của các sản phẩm đang trong Flash Sale thành giá sau giảm (giagoc giữ giá cũ). */
    public void apDungGia(List<nguoidung> ds) {
        if (ds == null || ds.isEmpty()) {
            return;
        }
        try (Connection con = dbconnect.getConnection()) {
            Snapshot s = napSnapshot(con);
            if (s.rong()) {
                return;
            }
            for (nguoidung sp : ds) {
                apDungVao(s, sp);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public void apDungGia(nguoidung sp) {
        if (sp == null) {
            return;
        }
        try (Connection con = dbconnect.getConnection()) {
            apDungVao(napSnapshot(con), sp);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /** Dùng cho thẻ sản phẩm ở mục Top yêu thích / trang Yêu thích (theo size đại diện). */
    public void apDungGiaYeuThich(List<SanPhamYeuThich> ds) {
        if (ds == null || ds.isEmpty()) {
            return;
        }
        try (Connection con = dbconnect.getConnection()) {
            Snapshot s = napSnapshot(con);
            if (s.rong()) {
                return;
            }
            for (SanPhamYeuThich sp : ds) {
                if (sp.getGiagoc() > 0) {
                    continue;
                }
                FlashGia g = tinhGia(s, sp.getMasanpham(), sp.getGiasanpham(), false);
                if (g != null) {
                    sp.setGiagoc(sp.getGiasanpham());
                    sp.setGiasanpham(g.getGiaFlash());
                    sp.setPhantramflash(g.getPhantram());
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /** Chương trình đang chạy sắp kết thúc nhất (để hiện banner + đồng hồ đếm ngược ở trang chủ). null = không có. */
    public FlashSale layChuongTrinhNoiBat() {
        String sql = "SELECT TOP 1 " + COT_CT + " FROM flashsale f WHERE " + DK_DANG_CHAY
                + " ORDER BY f.thoigianketthuc ASC, f.phantram DESC";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return docChuongTrinh(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // ==================================================================
    // GIỎ HÀNG + THANH TOÁN
    // ==================================================================

    /**
     * Đưa giá từng dòng trong giỏ về ĐÚNG giá bán hiện tại (giá Flash Sale nếu đang chạy, ngược lại giá thường):
     * khách thêm vào giỏ lúc chưa Flash Sale thì được hưởng giá Flash khi nó bắt đầu, và Flash Sale hết giờ thì
     * giỏ hàng quay về giá thường - không ai giữ được giá Flash sau khi chương trình đã kết thúc.
     *
     * @return số dòng đã đổi giá
     */
    public int dongBoGiaGioHang(String makhachhang) {
        if (makhachhang == null || makhachhang.trim().isEmpty()) {
            return 0;
        }
        int doi = 0;
        // IN THEO YÊU CẦU: giaban của dòng có in = giá sản phẩm (thường / Flash) + phí in HIỆN TẠI của kiểu in.
        // MUA ÁO THIẾT KẾ MÀU: giaban = giá áo + phí in + phí thiết kế màu (gh.phimau).
        String sql = "SELECT gh.magiohang, gh.masanpham, gh.giaban, gh.phiin, gh.phimau, ISNULL(gh.phuthuloai, 0) AS phuthuloai, nd.giasanpham, k.phi AS phihientai "
                + "FROM giohang gh INNER JOIN nguoidung nd ON nd.masanpham = gh.masanpham "
                + "LEFT JOIN kieuin k ON k.makieu = gh.mathietke WHERE gh.makhachhang = ?";
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return 0;
            }
            Snapshot s = napSnapshot(con);
            List<int[]> canDoi = new ArrayList<>();   // {magiohang, giaMoi, phiInMoi}
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, makhachhang);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int giaThuong = rs.getInt("giasanpham");
                        int phiCu = rs.getInt("phiin");
                        int phi = rs.getObject("phihientai") != null ? rs.getInt("phihientai") : phiCu;
                        FlashGia g = tinhGia(s, rs.getString("masanpham"), giaThuong, false);
                        int giaDung = (g != null ? g.getGiaFlash() : giaThuong) + phi + rs.getInt("phimau") + rs.getInt("phuthuloai");
                        if (giaDung != rs.getInt("giaban") || phi != phiCu) {
                            canDoi.add(new int[]{rs.getInt("magiohang"), giaDung, phi});
                        }
                    }
                }
            }
            for (int[] c : canDoi) {
                try (PreparedStatement ps = con.prepareStatement("UPDATE giohang SET giaban = ?, phiin = ? WHERE magiohang = ?")) {
                    ps.setInt(1, c[1]);
                    ps.setInt(2, c[2]);
                    ps.setInt(3, c[0]);
                    doi += ps.executeUpdate();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return doi;
    }

    /**
     * Kiểm tra giỏ hàng ĐÃ CHỌN ngay trước khi tạo đơn: giá còn đúng không (Flash Sale vừa bắt đầu / kết thúc) và
     * số lượng có vượt số suất Flash Sale còn lại không.
     *
     * @return null nếu ổn; ngược lại là câu báo lỗi để hiện ở giỏ hàng (giỏ sẽ tự cập nhật giá khi mở lại).
     */
    public String kiemTraTruocKhiDat(List<GioHang> ds) {
        if (ds == null || ds.isEmpty()) {
            return null;
        }
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return null;
            }
            Snapshot s = napSnapshot(con);
            Map<String, Integer> giaThuong = layGiaThuong(con, ds);
            Map<Integer, Integer> daDat = new HashMap<>();   // flashsale_sanpham.id -> tổng số lượng trong giỏ
            for (GioHang item : ds) {
                Integer gt = giaThuong.get(item.getMasanpham());
                if (gt == null) {
                    continue;
                }
                FlashGia g = tinhGia(s, item.getMasanpham(), gt, false);
                int giaDung = (g != null ? g.getGiaFlash() : gt) + item.getPhiin() + item.getPhimau();   // + phí in / phí thiết kế màu (nếu có)
                if (item.getGiaban() != giaDung) {
                    return "Giá sản phẩm " + item.getMasanpham()
                            + " vừa thay đổi do chương trình Flash Sale bắt đầu hoặc kết thúc. "
                            + "Vui lòng kiểm tra lại giá trong giỏ hàng rồi thanh toán lại.";
                }
                if (g != null && g.getMaflashsp() > 0 && g.getConLai() >= 0) {
                    int tong = daDat.merge(g.getMaflashsp(), item.getSoluong(), Integer::sum);
                    if (tong > g.getConLai()) {
                        return "Sản phẩm " + item.getMasanpham() + " chỉ còn " + g.getConLai()
                                + " suất giá Flash Sale. Vui lòng giảm số lượng trong giỏ hàng.";
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();   // lỗi kiểm tra không được chặn khách đặt hàng
        }
        return null;
    }

    private Map<String, Integer> layGiaThuong(Connection con, List<GioHang> ds) throws SQLException {
        Set<String> ma = new HashSet<>();
        for (GioHang g : ds) {
            ma.add(g.getMasanpham());
        }
        Map<String, Integer> kq = new HashMap<>();
        if (ma.isEmpty()) {
            return kq;
        }
        StringBuilder in = new StringBuilder();
        for (int i = 0; i < ma.size(); i++) {
            in.append(i == 0 ? "?" : ",?");
        }
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT masanpham, giasanpham FROM nguoidung WHERE masanpham IN (" + in + ")")) {
            int i = 1;
            for (String m : ma) {
                ps.setString(i++, m);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    kq.put(rs.getString("masanpham"), rs.getInt("giasanpham"));
                }
            }
        }
        return kq;
    }

    /**
     * Gọi SAU KHI đã tạo dòng đơn hàng (bảng trangthai). Nếu dòng được bán theo giá Flash Sale thì gắn nhãn
     * (maflash, maflashsp, giagoc) để thống kê + đếm số suất đã bán; với sản phẩm có giới hạn suất thì kiểm tra lại
     * số suất trong 1 giao dịch có khóa dòng (chống 2 khách cùng mua suất cuối).
     *
     * @param giabanTrongGio đơn giá của dòng lúc tạo đơn (trước khi chia mã giảm giá)
     * @return true nếu OK (hoặc dòng không phải Flash Sale); false nếu HẾT SUẤT - khi đó servlet phải hủy dòng
     *         đơn vừa tạo và hoàn lại kho (xem xoaDongDon).
     */
    public boolean ghiNhanBanFlash(int matrangthai, String masanpham, int soluong, int giabanTrongGio) {
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            if (!ghiNhanBanFlash(con, matrangthai, masanpham, soluong, giabanTrongGio)) {
                con.rollback();
                return false;
            }
            con.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return true;
        }
    }

    public boolean ghiNhanBanFlash(Connection con, int matrangthai, String masanpham,
            int soluong, int giabanTrongGio) throws SQLException {
        int giaThuong = -1;
        try (PreparedStatement ps = con.prepareStatement("SELECT giasanpham FROM nguoidung WHERE masanpham = ?")) {
            ps.setString(1, masanpham);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    giaThuong = rs.getInt(1);
                }
            }
        }
        if (giaThuong <= 0 || giabanTrongGio >= giaThuong) {
            return true;
        }
        FlashGia g = tinhGia(napSnapshot(con), masanpham, giaThuong, true);
        if (g == null) {
            return true;
        }
        if (g.getMaflashsp() > 0) {
            int quota = 0;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT soluong FROM flashsale_sanpham WITH (UPDLOCK, ROWLOCK) WHERE id = ?")) {
                ps.setInt(1, g.getMaflashsp());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        quota = rs.getInt(1);
                    }
                }
            }
            if (quota > 0) {
                int sold;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT ISNULL(SUM(t.soluong), 0) FROM trangthai t WHERE t.maflashsp = ? AND "
                        + DK_KHONG_HUY + " AND t.matrangthai <> ?")) {
                    ps.setInt(1, g.getMaflashsp());
                    ps.setInt(2, matrangthai);
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        sold = rs.getInt(1);
                    }
                }
                if (sold + soluong > quota) {
                    return false;
                }
            }
        }
        try (PreparedStatement ps = con.prepareStatement(
                "UPDATE trangthai SET maflash = ?, maflashsp = ?, giagoc = ? WHERE matrangthai = ?")) {
            ps.setInt(1, g.getMaflash());
            if (g.getMaflashsp() > 0) {
                ps.setInt(2, g.getMaflashsp());
            } else {
                ps.setNull(2, java.sql.Types.INTEGER);
            }
            ps.setInt(3, giaThuong);
            ps.setInt(4, matrangthai);
            if (ps.executeUpdate() != 1) {
                throw new SQLException("Không ghi nhận được dòng Flash Sale " + matrangthai);
            }
        }
        return true;
    }

    /** Xóa 1 dòng đơn hàng vừa tạo (dùng khi hết suất Flash Sale ngay lúc đặt). */
    public boolean xoaDongDon(int matrangthai) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("DELETE FROM trangthai WHERE matrangthai = ?")) {
            ps.setInt(1, matrangthai);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==================================================================
    // QUẢN TRỊ VIÊN: chương trình
    // ==================================================================
    private static final String COT_CT = "f.maflash, f.tenchuongtrinh, f.mota, f.apdungtatca, f.phantram, f.trangthai, "
            + "CONVERT(VARCHAR(16), f.thoigianbatdau, 126) AS bd_input, CONVERT(VARCHAR(16), f.thoigianketthuc, 126) AS kt_input, "
            + "CONVERT(VARCHAR(5), f.thoigianbatdau, 108) + ' ' + CONVERT(VARCHAR(10), f.thoigianbatdau, 103) AS bd_text, "
            + "CONVERT(VARCHAR(5), f.thoigianketthuc, 108) + ' ' + CONVERT(VARCHAR(10), f.thoigianketthuc, 103) AS kt_text, "
            + "CASE WHEN f.trangthai = 0 THEN 'DA_TAT' WHEN GETDATE() < f.thoigianbatdau THEN 'SAP_DIEN_RA' "
            + "WHEN GETDATE() >= f.thoigianketthuc THEN 'DA_KET_THUC' ELSE 'DANG_CHAY' END AS tinhtrang, "
            + "DATEDIFF(SECOND, GETDATE(), f.thoigianketthuc) AS giay";

    private static final String COT_THONG_KE = ", "
            + "(SELECT COUNT(*) FROM flashsale_sanpham x WHERE x.maflash = f.maflash) AS sosp, "
            + "ISNULL((SELECT SUM(t.soluong) FROM trangthai t WHERE t.maflash = f.maflash AND " + DK_KHONG_HUY + "), 0) AS daban, "
            + "ISNULL((SELECT SUM(CAST(t.giaban AS BIGINT) * t.soluong) FROM trangthai t WHERE t.maflash = f.maflash AND "
            + DK_KHONG_HUY + "), 0) AS doanhthu";

    private FlashSale docChuongTrinh(ResultSet rs) throws SQLException {
        FlashSale f = new FlashSale();
        f.setMaflash(rs.getInt("maflash"));
        f.setTenchuongtrinh(rs.getString("tenchuongtrinh"));
        f.setMota(rs.getString("mota"));
        f.setApdungtatca(rs.getBoolean("apdungtatca"));
        f.setPhantram(rs.getInt("phantram"));
        f.setTrangthai(rs.getBoolean("trangthai"));
        f.setBatdauInput(rs.getString("bd_input"));
        f.setKetthucInput(rs.getString("kt_input"));
        f.setBatdauText(rs.getString("bd_text"));
        f.setKetthucText(rs.getString("kt_text"));
        f.setTinhtrang(rs.getString("tinhtrang"));
        f.setConLaiGiay(Math.max(0, rs.getInt("giay")));
        return f;
    }

    private FlashSale docChuongTrinhDayDu(ResultSet rs) throws SQLException {
        FlashSale f = docChuongTrinh(rs);
        f.setSoSanPham(rs.getInt("sosp"));
        f.setDaBan(rs.getInt("daban"));
        f.setDoanhThu(rs.getLong("doanhthu"));
        return f;
    }

    /** Tất cả chương trình (đang chạy -> sắp diễn ra -> còn lại, mới nhất trước), kèm thống kê. */
    public ArrayList<FlashSale> layTatCa() {
        ArrayList<FlashSale> ds = new ArrayList<>();
        String sql = "SELECT " + COT_CT + COT_THONG_KE + " FROM flashsale f ORDER BY "
                + "CASE WHEN " + DK_DANG_CHAY + " THEN 0 WHEN f.trangthai = 1 AND GETDATE() < f.thoigianbatdau THEN 1 ELSE 2 END, "
                + "f.thoigianbatdau DESC";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(docChuongTrinhDayDu(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public FlashSale layTheoMa(int maflash) {
        String sql = "SELECT " + COT_CT + COT_THONG_KE + " FROM flashsale f WHERE f.maflash = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, maflash);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return docChuongTrinhDayDu(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** @return mã chương trình vừa tạo, -1 nếu lỗi. batdau/ketthuc dạng "yyyy-MM-ddTHH:mm" (ISO 8601). */
    public int them(String ten, String mota, boolean tatCa, int phantram, String batdau, String ketthuc) {
        String sql = "INSERT INTO flashsale (tenchuongtrinh, mota, apdungtatca, phantram, thoigianbatdau, thoigianketthuc, trangthai) "
                + "VALUES (?, ?, ?, ?, CONVERT(DATETIME, ?, 126), CONVERT(DATETIME, ?, 126), 1)";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, ten);
            ps.setString(2, mota);
            ps.setBoolean(3, tatCa);
            ps.setInt(4, phantram);
            ps.setString(5, chuanHoaThoiGian(batdau));
            ps.setString(6, chuanHoaThoiGian(ketthuc));
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    public boolean sua(int maflash, String ten, String mota, boolean tatCa, int phantram, String batdau, String ketthuc) {
        String sql = "UPDATE flashsale SET tenchuongtrinh = ?, mota = ?, apdungtatca = ?, phantram = ?, "
                + "thoigianbatdau = CONVERT(DATETIME, ?, 126), thoigianketthuc = CONVERT(DATETIME, ?, 126) WHERE maflash = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ten);
            ps.setString(2, mota);
            ps.setBoolean(3, tatCa);
            ps.setInt(4, phantram);
            ps.setString(5, chuanHoaThoiGian(batdau));
            ps.setString(6, chuanHoaThoiGian(ketthuc));
            ps.setInt(7, maflash);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** "2026-11-14T20:00" -> "2026-11-14T20:00:00" (CONVERT style 126 cần đủ giây). */
    private static String chuanHoaThoiGian(String s) {
        if (s == null) {
            return null;
        }
        s = s.trim();
        return s.length() == 16 ? s + ":00" : s;
    }

    public boolean datTrangThai(int maflash, boolean bat) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("UPDATE flashsale SET trangthai = ? WHERE maflash = ?")) {
            ps.setBoolean(1, bat);
            ps.setInt(2, maflash);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean daCoDonHang(int maflash) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM trangthai WHERE maflash = ?")) {
            ps.setInt(1, maflash);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return true;   // không chắc -> coi như đã có đơn để không xóa nhầm
        }
    }

    /** Chỉ xóa được chương trình CHƯA có đơn hàng nào (đã có đơn thì phải giữ lại để thống kê - hãy TẮT). */
    public boolean xoa(int maflash) {
        if (daCoDonHang(maflash)) {
            return false;
        }
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("DELETE FROM flashsale WHERE maflash = ?")) {
            ps.setInt(1, maflash);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==================================================================
    // QUẢN TRỊ VIÊN: sản phẩm trong chương trình
    // ==================================================================
    private static final String BANG_SAN_PHAM_GOP = "(SELECT magoc, MIN(masanpham) AS madaidien, MIN(tensanpham) AS ten, "
            + "MIN(hinhanh) AS hinh, MIN(danhmuc) AS dm, MIN(giasanpham) AS gia, SUM(soluongsanpham) AS ton "
            + "FROM nguoiban WHERE magoc IS NOT NULL GROUP BY magoc)";

    public ArrayList<FlashSaleSanPham> laySanPhamTrongCT(FlashSale ct) {
        ArrayList<FlashSaleSanPham> ds = new ArrayList<>();
        String sql = "SELECT fsp.id, fsp.maflash, fsp.magoc, fsp.phantram, fsp.soluong, "
                + "ISNULL((SELECT SUM(t.soluong) FROM trangthai t WHERE t.maflashsp = fsp.id AND " + DK_KHONG_HUY + "), 0) AS daban, "
                + "g.madaidien, g.ten, g.hinh, g.dm, ISNULL(g.gia, 0) AS gia, ISNULL(g.ton, 0) AS ton "
                + "FROM flashsale_sanpham fsp LEFT JOIN " + BANG_SAN_PHAM_GOP + " g ON g.magoc = fsp.magoc "
                + "WHERE fsp.maflash = ? ORDER BY g.ten, fsp.magoc";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ct.getMaflash());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FlashSaleSanPham p = new FlashSaleSanPham();
                    p.setId(rs.getInt("id"));
                    p.setMaflash(rs.getInt("maflash"));
                    p.setMagoc(rs.getString("magoc"));
                    p.setMasanpham(rs.getString("madaidien"));
                    p.setTensanpham(rs.getString("ten") != null ? rs.getString("ten") : rs.getString("magoc") + " (đã xóa)");
                    p.setHinhanh(rs.getString("hinh"));
                    p.setDanhmuc(rs.getString("dm"));
                    p.setGiaGoc(rs.getInt("gia"));
                    int pt = rs.getInt("phantram");
                    p.setPhantramRieng(rs.wasNull() ? null : pt);
                    p.setPhantramApDung(p.getPhantramRieng() != null ? p.getPhantramRieng() : ct.getPhantram());
                    p.setGiaFlash(giaSauGiam(p.getGiaGoc(), p.getPhantramApDung()));
                    p.setSoluong(rs.getInt("soluong"));
                    p.setDaBan(rs.getInt("daban"));
                    p.setTongTon(rs.getInt("ton"));
                    ds.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Chọn 1 size ĐẠI DIỆN còn hàng cho mỗi sản phẩm (để nút "Thêm vào giỏ" ở trang Flash Sale thêm đúng 1 size còn hàng).
     * Không có size nào còn hàng thì giữ size đầu tiên (nút sẽ bị khóa vì hết hàng).
     */
    private void napSizeMuaNhanh(List<FlashSaleSanPham> ds) {
        if (ds == null || ds.isEmpty()) {
            return;
        }
        StringBuilder in = new StringBuilder();
        for (int i = 0; i < ds.size(); i++) {
            in.append(i == 0 ? "?" : ",?");
        }
        String sql = "SELECT magoc, masanpham, kichco, soluongsanpham, trangthai FROM nguoiban "
                + "WHERE magoc IN (" + in + ") ORDER BY magoc, masanpham";
        Map<String, String[]> dau = new HashMap<>();
        Map<String, String[]> conHang = new HashMap<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            for (FlashSaleSanPham p : ds) {
                ps.setString(i++, p.getMagoc());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = kh(rs.getString("magoc"));
                    String[] r = {rs.getString("masanpham"), rs.getString("kichco")};
                    String tt = rs.getString("trangthai");
                    dau.putIfAbsent(key, r);
                    if (!"0".equals(tt) && !"2".equals(tt) && rs.getInt("soluongsanpham") > 0) {
                        conHang.putIfAbsent(key, r);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        for (FlashSaleSanPham p : ds) {
            String key = kh(p.getMagoc());
            String[] r = conHang.containsKey(key) ? conHang.get(key) : dau.get(key);
            if (r != null) {
                p.setMasanpham(r[0]);
                p.setKichco(r[1]);
            }
        }
    }

    /** Các chương trình ĐANG CHẠY (khách xem ở trang Flash Sale), sắp kết thúc sớm nhất trước. */
    public ArrayList<FlashSale> layDangChay() {
        ArrayList<FlashSale> ds = new ArrayList<>();
        for (FlashSale f : layTatCa()) {
            if (FlashSale.DANG_CHAY.equals(f.getTinhtrang())) {
                ds.add(f);
            }
        }
        java.util.Collections.sort(ds, new java.util.Comparator<FlashSale>() {
            @Override
            public int compare(FlashSale a, FlashSale b) {
                return a.getConLaiGiay() - b.getConLaiGiay();
            }
        });
        return ds;
    }

    /**
     * Sản phẩm đang được TRỢ GIÁ trong 1 chương trình (khách xem ở trang Flash Sale).
     * Chương trình chọn sản phẩm riêng -> đúng các sản phẩm đã thêm vào chương trình (kèm % riêng, số suất còn lại).
     * Chương trình áp dụng tất cả -> mọi sản phẩm đang bán (trừ phụ kiện và áo nền thiết kế), cùng % của chương trình.
     * Giá hiển thị là giá thấp nhất trong các size sau giảm; chọn size ở trang chi tiết.
     */
    public ArrayList<FlashSaleSanPham> laySanPhamDangGiam(FlashSale ct) {
        if (ct == null) {
            return new ArrayList<>();
        }
        ArrayList<FlashSaleSanPham> ds = new ArrayList<>();
        if (!ct.isApdungtatca()) {
            for (FlashSaleSanPham p : laySanPhamTrongCT(ct)) {
                if (p.getMasanpham() != null) {   // bỏ sản phẩm đã bị xóa khỏi cửa hàng
                    ds.add(p);
                }
            }
            napSizeMuaNhanh(ds);
            return ds;
        }
        String sql = "SELECT magoc, MIN(masanpham) AS madaidien, MIN(tensanpham) AS ten, MIN(hinhanh) AS hinh, "
                + "MIN(danhmuc) AS dm, MIN(giasanpham) AS gia, SUM(soluongsanpham) AS ton "
                + "FROM nguoiban WHERE magoc IS NOT NULL AND ISNULL(trangthai, '1') <> '0' "
                + "AND ISNULL(danhmuc, '') NOT IN (?, ?) GROUP BY magoc ORDER BY MIN(tensanpham)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, PhuKienDAO.DANH_MUC);
            ps.setString(2, ThietKeMauAoDAO.DANH_MUC_AO_NEN);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FlashSaleSanPham p = new FlashSaleSanPham();
                    p.setMaflash(ct.getMaflash());
                    p.setMagoc(rs.getString("magoc"));
                    p.setMasanpham(rs.getString("madaidien"));
                    p.setTensanpham(rs.getString("ten"));
                    p.setHinhanh(rs.getString("hinh"));
                    p.setDanhmuc(rs.getString("dm"));
                    p.setGiaGoc(rs.getInt("gia"));
                    p.setPhantramApDung(ct.getPhantram());
                    p.setGiaFlash(giaSauGiam(p.getGiaGoc(), ct.getPhantram()));
                    p.setTongTon(rs.getInt("ton"));
                    ds.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        napSizeMuaNhanh(ds);
        return ds;
    }

    /** Sản phẩm (gộp theo mã gốc, trừ sản phẩm ngừng bán) CHƯA có trong chương trình - để chọn thêm vào. */
    public ArrayList<FlashSaleSanPham> layUngVien(int maflash) {
        ArrayList<FlashSaleSanPham> ds = new ArrayList<>();
        String sql = "SELECT magoc, MIN(masanpham) AS madaidien, MIN(tensanpham) AS ten, MIN(hinhanh) AS hinh, "
                + "MIN(danhmuc) AS dm, MIN(giasanpham) AS gia, SUM(soluongsanpham) AS ton "
                + "FROM nguoiban WHERE magoc IS NOT NULL AND ISNULL(trangthai, '1') <> '0' "
                + "AND ISNULL(danhmuc, '') <> N'" + PhuKienDAO.DANH_MUC + "' "
                + "AND magoc NOT IN (SELECT magoc FROM flashsale_sanpham WHERE maflash = ?) "
                + "GROUP BY magoc ORDER BY MIN(tensanpham)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, maflash);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    FlashSaleSanPham p = new FlashSaleSanPham();
                    p.setMagoc(rs.getString("magoc"));
                    p.setMasanpham(rs.getString("madaidien"));
                    p.setTensanpham(rs.getString("ten"));
                    p.setHinhanh(rs.getString("hinh"));
                    p.setDanhmuc(rs.getString("dm"));
                    p.setGiaGoc(rs.getInt("gia"));
                    p.setTongTon(rs.getInt("ton"));
                    ds.add(p);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Thêm nhiều sản phẩm 1 lần. phantram = null -> theo % chương trình. @return số sản phẩm đã thêm mới. */
    public int themSanPham(int maflash, String[] dsMagoc, Integer phantram, int soluong) {
        int them = 0;
        if (dsMagoc == null) {
            return 0;
        }
        String sql = "INSERT INTO flashsale_sanpham (maflash, magoc, phantram, soluong) "
                + "SELECT ?, ?, ?, ? WHERE EXISTS (SELECT 1 FROM nguoiban WHERE magoc = ?) "
                + "AND NOT EXISTS (SELECT 1 FROM flashsale_sanpham WHERE maflash = ? AND magoc = ?)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            for (String magoc : dsMagoc) {
                if (magoc == null || magoc.trim().isEmpty()) {
                    continue;
                }
                magoc = magoc.trim();
                ps.setInt(1, maflash);
                ps.setString(2, magoc);
                if (phantram == null) {
                    ps.setNull(3, java.sql.Types.INTEGER);
                } else {
                    ps.setInt(3, phantram);
                }
                ps.setInt(4, soluong);
                ps.setString(5, magoc);
                ps.setInt(6, maflash);
                ps.setString(7, magoc);
                them += ps.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return them;
    }

    public boolean suaSanPham(int id, Integer phantram, int soluong) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("UPDATE flashsale_sanpham SET phantram = ?, soluong = ? WHERE id = ?")) {
            if (phantram == null) {
                ps.setNull(1, java.sql.Types.INTEGER);
            } else {
                ps.setInt(1, phantram);
            }
            ps.setInt(2, soluong);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** @return 1 = đã xóa, 0 = lỗi, -1 = sản phẩm này đã có đơn Flash Sale nên không xóa (hãy đặt lại số suất / tắt chương trình). */
    public int xoaSanPham(int id) {
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM trangthai WHERE maflashsp = ?")) {
                ps.setInt(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        return -1;
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM flashsale_sanpham WHERE id = ?")) {
                ps.setInt(1, id);
                return ps.executeUpdate() > 0 ? 1 : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}
