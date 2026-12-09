package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.PhuongThucThanhToan;
import model.ThanhToanOnline;

/**
 * Truy vấn 2 bảng "thanhtoan_online" và "cauhinh_thanhtoan_online" (xem migration_thanhtoan_online.sql).
 *
 * Số tiền đơn = tổng các dòng chưa hủy (trangthai.tinhtrang <> 3); giá từng dòng trong trangthai đã trừ
 * phần giảm giá nên đây chính là số khách phải trả (khớp "Tổng thanh toán" trên hóa đơn).
 *
 * Các hàm đổi dữ liệu trả về String: null = thành công, ngược lại là thông báo lỗi để hiện cho admin.
 * Chuyển trạng thái luôn có điều kiện "WHERE trangthai = <trạng thái cũ>" nên bấm đúp / 2 admin cùng thao tác
 * không làm thu tiền hoặc hoàn tiền 2 lần.
 */
public class ThanhToanOnlineDAO {

    /** Bộ lọc trạng thái ở trang admin. */
    public static final String LOC_CHO = "cho";
    public static final String LOC_XAC_NHAN = "xacnhan";
    public static final String LOC_DA = "da";
    public static final String LOC_LOI = "loi";
    public static final String LOC_HOAN = "hoan";

    private static final String LOI_CHUNG = "Có lỗi khi xử lý. Kiểm tra đã chạy migration_thanhtoan_online.sql chưa.";
    private static final String LOI_CHUA_COC = "Chức năng đặt cọc chưa sẵn sàng: cần chạy migration_datcoc.sql trên database \"datn\".";

    /** Đã thấy 2 cột hinhthuc/tiledatcoc (migration_datcoc.sql) thì nhớ lại, khỏi hỏi DB mỗi lần. */
    private static volatile boolean daCoCotDatCoc = false;

    /**
     * Bảng thanhtoan_online đã có 2 cột hinhthuc, tiledatcoc chưa (chạy migration_datcoc.sql).
     * Chưa có thì mọi giao dịch coi là "thanh toán toàn bộ" và trang chọn hình thức ẩn lựa chọn đặt cọc,
     * nên project cũ vẫn chạy bình thường khi chưa chạy migration.
     */
    public boolean coCotDatCoc() {
        if (daCoCotDatCoc) {
            return true;
        }
        String sql = "SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS "
                + "WHERE TABLE_NAME = 'thanhtoan_online' AND COLUMN_NAME IN ('hinhthuc', 'tiledatcoc')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt(1) >= 2) {
                daCoCotDatCoc = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return daCoCotDatCoc;
    }

    /** Đổi mã lọc trên URL sang tên trạng thái trong DB; null nếu không lọc. */
    public static String trangThaiTuMa(String loc) {
        if (LOC_CHO.equals(loc)) {
            return ThanhToanOnline.CHO;
        } else if (LOC_XAC_NHAN.equals(loc)) {
            return ThanhToanOnline.CHO_XAC_NHAN;
        } else if (LOC_DA.equals(loc)) {
            return ThanhToanOnline.DA_THANH_TOAN;
        } else if (LOC_LOI.equals(loc)) {
            return ThanhToanOnline.THAT_BAI;
        } else if (LOC_HOAN.equals(loc)) {
            return ThanhToanOnline.DA_HOAN;
        }
        return null;
    }

    /** Đã chạy migration_thanhtoan_online.sql chưa (đủ cả 2 bảng). */
    public boolean daChayMigration() {
        String sql = "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES "
                + "WHERE TABLE_NAME IN ('thanhtoan_online', 'cauhinh_thanhtoan_online')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) >= 2;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ===================== PHƯƠNG THỨC THANH TOÁN =====================

    private PhuongThucThanhToan anhXaPhuongThuc(ResultSet rs) throws SQLException {
        PhuongThucThanhToan p = new PhuongThucThanhToan();
        p.setMaphuongthuc(rs.getString("maphuongthuc"));
        p.setTenphuongthuc(rs.getString("tenphuongthuc"));
        p.setBat(rs.getBoolean("bat"));
        p.setThongtin(rs.getString("thongtin"));
        p.setThutu(rs.getInt("thutu"));
        p.setTenchutk(rs.getString("tenchutk"));
        p.setSotaikhoan(rs.getString("sotaikhoan"));
        p.setAnhqr(rs.getString("anhqr"));
        return p;
    }

    public List<PhuongThucThanhToan> getPhuongThuc(boolean chiDangBat) {
        List<PhuongThucThanhToan> ds = new ArrayList<>();
        String sql = "SELECT maphuongthuc, tenphuongthuc, bat, thongtin, thutu, tenchutk, sotaikhoan, anhqr FROM cauhinh_thanhtoan_online "
                + (chiDangBat ? "WHERE bat = 1 " : "") + "ORDER BY thutu, maphuongthuc";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(anhXaPhuongThuc(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public PhuongThucThanhToan getPhuongThuc(String ma) {
        String sql = "SELECT maphuongthuc, tenphuongthuc, bat, thongtin, thutu, tenchutk, sotaikhoan, anhqr FROM cauhinh_thanhtoan_online WHERE maphuongthuc = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ma);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return anhXaPhuongThuc(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Bật/tắt ngân hàng và sửa chủ tài khoản, số tài khoản, ghi chú. */
    public boolean capNhatPhuongThuc(String ma, boolean bat, String tenchutk, String sotaikhoan, String thongtin) {
        String sql = "UPDATE cauhinh_thanhtoan_online SET bat = ?, tenchutk = ?, sotaikhoan = ?, thongtin = ? WHERE maphuongthuc = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, bat);
            ps.setString(2, tenchutk);
            ps.setString(3, sotaikhoan);
            ps.setString(4, thongtin);
            ps.setString(5, ma);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ===================== ĐƠN HÀNG =====================

    private long tongTienDon(Connection con, int madonhang) throws SQLException {
        String sql = "SELECT ISNULL(SUM(CAST(t.giaban AS BIGINT) * t.soluong), 0)+"
                + "CASE WHEN COUNT(t.matrangthai)>0 THEN ISNULL(MAX(d.phivanchuyen),0) ELSE 0 END "
                + "FROM trangthai t JOIN donhang d ON d.madonhang=t.madonhang "
                + "WHERE t.madonhang=? AND t.tinhtrang<>3";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, madonhang);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0;
            }
        }
    }

    /** Tổng tiền các dòng chưa hủy của đơn; 0 nếu đơn không tồn tại hoặc đã hủy hết. */
    public long tongTienDon(int madonhang) {
        try (Connection con = dbconnect.getConnection()) {
            return tongTienDon(con, madonhang);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // ===================== GIAO DỊCH =====================

    private static final String SELECT_GD
            = "SELECT g.mathanhtoan, g.madonhang, g.maphuongthuc, ISNULL(p.tenphuongthuc, g.maphuongthuc) AS tenphuongthuc, "
            + "g.sotien, g.magiaodich, g.trangthai, g.ghichu, g.nguoitao, g.ngaytao, g.nguoixuly, g.ngayxacnhan, "
            + "g.ngayhoan, g.lydo, g.ngaycapnhat, g.ghichukhach, g.ngaykhachbao, @HT@ d.hoten, "
            + "(SELECT ISNULL(SUM(CAST(t.giaban AS BIGINT) * t.soluong), 0)+"
            + "CASE WHEN COUNT(t.matrangthai)>0 THEN ISNULL(MAX(dh.phivanchuyen),0) ELSE 0 END "
            + " FROM trangthai t JOIN donhang dh ON dh.madonhang=t.madonhang "
            + " WHERE t.madonhang=g.madonhang AND t.tinhtrang<>3) AS tongdon "
            + "FROM thanhtoan_online g "
            + "LEFT JOIN cauhinh_thanhtoan_online p ON p.maphuongthuc = g.maphuongthuc "
            + "LEFT JOIN donhang d ON d.madonhang = g.madonhang ";

    /** Câu SELECT giao dịch; thêm 2 cột hình thức nếu đã chạy migration, chưa thì coi là thanh toán toàn bộ. */
    private String selectGd() {
        return SELECT_GD.replace("@HT@", coCotDatCoc()
                ? "g.hinhthuc, g.tiledatcoc,"
                : "'TOANBO' AS hinhthuc, 0 AS tiledatcoc,");
    }

    private ThanhToanOnline anhXaGiaoDich(ResultSet rs) throws SQLException {
        ThanhToanOnline g = new ThanhToanOnline();
        g.setMathanhtoan(rs.getInt("mathanhtoan"));
        g.setMadonhang(rs.getInt("madonhang"));
        g.setMaphuongthuc(rs.getString("maphuongthuc"));
        g.setTenphuongthuc(rs.getString("tenphuongthuc"));
        g.setSotien(rs.getLong("sotien"));
        g.setMagiaodich(rs.getString("magiaodich"));
        g.setTrangthai(rs.getString("trangthai"));
        g.setGhichu(rs.getString("ghichu"));
        g.setNguoitao(rs.getString("nguoitao"));
        g.setNgaytao(rs.getTimestamp("ngaytao"));
        g.setNguoixuly(rs.getString("nguoixuly"));
        g.setNgayxacnhan(rs.getTimestamp("ngayxacnhan"));
        g.setNgayhoan(rs.getTimestamp("ngayhoan"));
        g.setLydo(rs.getString("lydo"));
        g.setNgaycapnhat(rs.getTimestamp("ngaycapnhat"));
        g.setGhichukhach(rs.getString("ghichukhach"));
        g.setNgaykhachbao(rs.getTimestamp("ngaykhachbao"));
        g.setHinhthuc(rs.getString("hinhthuc"));
        g.setTiledatcoc(rs.getInt("tiledatcoc"));
        g.setHoten(rs.getString("hoten"));
        g.setTongdon(rs.getLong("tongdon"));
        return g;
    }

    /**
     * Danh sách giao dịch (mới nhất trước, tối đa 500).
     *
     * @param loc cho, da, loi, hoan hoặc rỗng
     * @param maphuongthuc lọc theo phương thức (null/rỗng = tất cả)
     * @param keyword mã đơn / mã giao dịch / tên khách
     */
    public List<ThanhToanOnline> getDanhSach(String loc, String maphuongthuc, String keyword) {
        StringBuilder where = new StringBuilder("WHERE 1 = 1 ");
        String tt = trangThaiTuMa(loc);
        if (tt != null) {
            where.append("AND g.trangthai = ? ");
        }
        boolean coPT = maphuongthuc != null && !maphuongthuc.isEmpty();
        if (coPT) {
            where.append("AND g.maphuongthuc = ? ");
        }
        boolean coTuKhoa = keyword != null && !keyword.trim().isEmpty();
        if (coTuKhoa) {
            where.append("AND (CAST(g.madonhang AS NVARCHAR(20)) LIKE ? OR g.magiaodich LIKE ? OR d.hoten LIKE ?) ");
        }
        String sql = "SELECT TOP (500) * FROM (" + selectGd() + where + ") x ORDER BY x.mathanhtoan DESC";

        List<ThanhToanOnline> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            if (tt != null) {
                ps.setString(i++, tt);
            }
            if (coPT) {
                ps.setString(i++, maphuongthuc);
            }
            if (coTuKhoa) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(i++, kw);
                ps.setString(i++, kw);
                ps.setString(i, kw);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(anhXaGiaoDich(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Thống kê toàn bộ giao dịch. Các khóa: tong, cho_sl, cho_tien, xn_sl, xn_tien, da_sl, da_tien, loi_sl, hoan_sl, hoan_tien.
     */
    public Map<String, Long> thongKe() {
        Map<String, Long> m = new LinkedHashMap<>();
        String[] khoa = {"tong", "cho_sl", "cho_tien", "xn_sl", "xn_tien", "da_sl", "da_tien", "loi_sl", "hoan_sl", "hoan_tien"};
        for (String k : khoa) {
            m.put(k, 0L);
        }
        String sql = "SELECT COUNT(*) AS tong, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Chờ thanh toán' THEN 1 ELSE 0 END), 0) AS cho_sl, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Chờ thanh toán' THEN sotien ELSE 0 END), 0) AS cho_tien, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Chờ xác nhận' THEN 1 ELSE 0 END), 0) AS xn_sl, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Chờ xác nhận' THEN sotien ELSE 0 END), 0) AS xn_tien, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Đã thanh toán' THEN 1 ELSE 0 END), 0) AS da_sl, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Đã thanh toán' THEN sotien ELSE 0 END), 0) AS da_tien, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Thất bại' THEN 1 ELSE 0 END), 0) AS loi_sl, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Đã hoàn tiền' THEN 1 ELSE 0 END), 0) AS hoan_sl, "
                + "ISNULL(SUM(CASE WHEN trangthai = N'Đã hoàn tiền' THEN sotien ELSE 0 END), 0) AS hoan_tien "
                + "FROM thanhtoan_online";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (String k : khoa) {
                    m.put(k, rs.getLong(k));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return m;
    }

    /** Tiền đã thu theo phương thức: mỗi phần tử {tên phương thức (String), số giao dịch (Long), tổng tiền (Long)}. */
    public List<Object[]> thongKeTheoPhuongThuc() {
        List<Object[]> ds = new ArrayList<>();
        String sql = "SELECT ISNULL(p.tenphuongthuc, g.maphuongthuc) AS ten, COUNT(*) AS sl, SUM(g.sotien) AS tien "
                + "FROM thanhtoan_online g LEFT JOIN cauhinh_thanhtoan_online p ON p.maphuongthuc = g.maphuongthuc "
                + "WHERE g.trangthai = N'Đã thanh toán' "
                + "GROUP BY g.maphuongthuc, ISNULL(p.tenphuongthuc, g.maphuongthuc) ORDER BY SUM(g.sotien) DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(new Object[]{rs.getString("ten"), rs.getLong("sl"), rs.getLong("tien")});
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Chuyển lỗi trùng khóa duy nhất (2601/2627) thành thông báo dễ hiểu; null nếu không phải lỗi trùng. */
    private static String loiTrung(SQLException e, int madonhang) {
        if (e.getErrorCode() == 2601 || e.getErrorCode() == 2627) {
            String m = String.valueOf(e.getMessage());
            if (m.contains("UX_thanhtoan_magd")) {
                return "Mã giao dịch này đã được ghi nhận cho phương thức này rồi (không thu trùng 1 giao dịch ngân hàng).";
            }
            if (m.contains("UX_thanhtoan_don_dathu")) {
                return "Đơn #" + madonhang + " đã có một giao dịch ĐÃ THANH TOÁN khác.";
            }
            return "Dữ liệu bị trùng với giao dịch đã có.";
        }
        return null;
    }

    /**
     * Ghi nhận giao dịch mới cho 1 đơn. sotien &lt;= 0 nghĩa là lấy đúng tổng tiền đơn.
     * Từ chối nếu đơn không tồn tại / hủy hết, đã thanh toán online, hoặc đang có giao dịch chờ.
     *
     * @param daNhanTien true = ghi nhận luôn là "Đã thanh toán" (bắt buộc có mã giao dịch), false = "Chờ thanh toán"
     * @return null nếu thành công, ngược lại là thông báo lỗi
     */
    public String them(ThanhToanOnline g, boolean daNhanTien) {
        try (Connection con = dbconnect.getConnection()) {
            long tong = tongTienDon(con, g.getMadonhang());
            if (tong <= 0) {
                return "Không tìm thấy đơn hàng #" + g.getMadonhang() + " hoặc đơn đã bị hủy hết.";
            }
            boolean coc = g.isDatCoc();
            if (coc && !coCotDatCoc()) {
                return LOI_CHUA_COC;
            }
            if (g.getSotien() <= 0) {
                g.setSotien(coc ? ThanhToanOnline.tinhTienCoc(tong) : tong);   // để trống số tiền: thu đủ đơn hoặc đúng phần cọc
            }
            if (g.getSotien() <= 0) {
                return "Tiền cọc của đơn #" + g.getMadonhang() + " quá nhỏ, hãy chọn thanh toán toàn bộ.";
            }
            if (daNhanTien && (g.getMagiaodich() == null || g.getMagiaodich().isEmpty())) {
                return "Ghi nhận ĐÃ THANH TOÁN cần nhập mã giao dịch ngân hàng/ví.";
            }

            String sqlCheck = "SELECT TOP 1 trangthai FROM thanhtoan_online "
                    + "WHERE madonhang = ? AND trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận', N'Đã thanh toán') ORDER BY mathanhtoan DESC";
            try (PreparedStatement ps = con.prepareStatement(sqlCheck)) {
                ps.setInt(1, g.getMadonhang());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return ThanhToanOnline.DA_THANH_TOAN.equals(rs.getString(1))
                                ? "Đơn #" + g.getMadonhang() + " đã được thanh toán online rồi."
                                : "Đơn #" + g.getMadonhang() + " đang có giao dịch chưa hoàn tất (chờ thanh toán / chờ xác nhận). Hãy xác nhận hoặc đánh dấu thất bại giao dịch đó trước.";
                    }
                }
            }

            boolean coCot = coCotDatCoc();
            String sql = "INSERT INTO thanhtoan_online (madonhang, maphuongthuc, sotien, magiaodich, trangthai, ghichu, "
                    + "nguoitao, nguoixuly, ngayxacnhan" + (coCot ? ", hinhthuc, tiledatcoc" : "") + ") "
                    + "VALUES (?,?,?,?,?,?,?,?, CASE WHEN ? = 1 THEN GETDATE() ELSE NULL END" + (coCot ? ",?,?" : "") + ")";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                int i = 1;
                ps.setInt(i++, g.getMadonhang());
                ps.setString(i++, g.getMaphuongthuc());
                ps.setLong(i++, g.getSotien());
                ps.setString(i++, g.getMagiaodich());
                ps.setString(i++, daNhanTien ? ThanhToanOnline.DA_THANH_TOAN : ThanhToanOnline.CHO);
                ps.setString(i++, g.getGhichu());
                ps.setString(i++, g.getNguoitao());
                ps.setString(i++, daNhanTien ? g.getNguoitao() : null);
                ps.setInt(i++, daNhanTien ? 1 : 0);
                if (coCot) {
                    ps.setString(i++, coc ? ThanhToanOnline.DAT_COC : ThanhToanOnline.TOAN_BO);
                    if (coc) {
                        ps.setInt(i, ThanhToanOnline.TI_LE_COC);
                    } else {
                        ps.setNull(i, Types.INTEGER);
                    }
                }
                ps.executeUpdate();
                return null;
            }
        } catch (SQLException e) {
            String trung = loiTrung(e, g.getMadonhang());
            if (trung != null) {
                return trung;
            }
            e.printStackTrace();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /** Chờ thanh toán -> Đã thanh toán (đã nhận tiền, ghi mã giao dịch). */
    public String xacNhan(int mathanhtoan, String magiaodich, String nguoixuly) {
        if (magiaodich == null || magiaodich.isEmpty()) {
            return "Cần nhập mã giao dịch ngân hàng/ví để xác nhận đã thu tiền.";
        }
        String sql = "UPDATE thanhtoan_online SET trangthai = N'Đã thanh toán', magiaodich = ?, nguoixuly = ?, "
                + "ngayxacnhan = GETDATE(), ngaycapnhat = GETDATE() "
                + "WHERE mathanhtoan = ? AND trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, magiaodich);
            ps.setString(2, nguoixuly);
            ps.setInt(3, mathanhtoan);
            return ps.executeUpdate() > 0 ? null : "Không cập nhật được: giao dịch không tồn tại hoặc không còn ở trạng thái chờ.";
        } catch (SQLException e) {
            String trung = loiTrung(e, 0);
            if (trung != null) {
                return trung;
            }
            e.printStackTrace();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /** Chờ thanh toán -> Thất bại. */
    public String danhDauThatBai(int mathanhtoan, String lydo, String nguoixuly) {
        String sql = "UPDATE thanhtoan_online SET trangthai = N'Thất bại', lydo = ?, nguoixuly = ?, ngaycapnhat = GETDATE() "
                + "WHERE mathanhtoan = ? AND trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, lydo);
            ps.setString(2, nguoixuly);
            ps.setInt(3, mathanhtoan);
            return ps.executeUpdate() > 0 ? null : "Không cập nhật được: giao dịch không tồn tại hoặc không còn ở trạng thái chờ.";
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /** Đã thanh toán -> Đã hoàn tiền (hoàn toàn bộ số tiền, bắt buộc có lý do). */
    public String hoanTien(int mathanhtoan, String lydo, String nguoixuly) {
        if (lydo == null || lydo.isEmpty()) {
            return "Cần nhập lý do hoàn tiền.";
        }
        String sql = "UPDATE thanhtoan_online SET trangthai = N'Đã hoàn tiền', lydo = ?, nguoixuly = ?, "
                + "ngayhoan = GETDATE(), ngaycapnhat = GETDATE() "
                + "WHERE mathanhtoan = ? AND trangthai = N'Đã thanh toán'";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, lydo);
            ps.setString(2, nguoixuly);
            ps.setInt(3, mathanhtoan);
            return ps.executeUpdate() > 0 ? null : "Không hoàn tiền được: giao dịch không tồn tại hoặc không ở trạng thái đã thanh toán.";
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    // ===================== PHÍA KHÁCH HÀNG =====================

    /**
     * Tạo giao dịch "Chờ thanh toán" cho đơn vừa đặt khi khách chọn chuyển khoản ngân hàng.
     * Kiểm tra đơn đúng là của khách, ngân hàng đang bật; số tiền lấy từ tổng đơn (không tin client).
     * Đồng thời ghi tên phương thức vào donhang.phuongthucthanhtoan để hóa đơn hiển thị đúng.
     *
     * @return null nếu thành công, ngược lại là thông báo lỗi
     */
    public String taoChoKhach(int madonhang, String maphuongthuc, String emailKhach) {
        return taoChoKhach(madonhang, maphuongthuc, emailKhach, ThanhToanOnline.TOAN_BO);
    }

    /**
     * Như trên nhưng khách chọn hình thức: TOANBO = chuyển 100% đơn, DATCOC = chỉ chuyển tiền cọc
     * (TI_LE_COC% tổng đơn), phần còn lại khách trả khi nhận hàng. Số tiền luôn do server tính.
     */
    public String taoChoKhach(int madonhang, String maphuongthuc, String emailKhach, String hinhthuc) {
        boolean coc = ThanhToanOnline.DAT_COC.equals(hinhthuc);
        try (Connection con = dbconnect.getConnection()) {
            PhuongThucThanhToan pt = getPhuongThuc(maphuongthuc);
            if (pt == null || !pt.isBat()) {
                return "Ngân hàng được chọn hiện không khả dụng.";
            }
            if (!donCuaKhach(con, madonhang, emailKhach)) {
                return "Không tìm thấy đơn hàng.";
            }
            long tong = tongTienDon(con, madonhang);
            if (tong <= 0) {
                return "Đơn hàng không còn sản phẩm để thanh toán.";
            }
            if (coc && !coCotDatCoc()) {
                return LOI_CHUA_COC;
            }
            long canThu = coc ? ThanhToanOnline.tinhTienCoc(tong) : tong;
            if (canThu <= 0) {
                return "Giá trị đơn quá nhỏ để đặt cọc, vui lòng chọn thanh toán toàn bộ.";
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM thanhtoan_online WHERE madonhang = ? AND trangthai IN (N'Chờ thanh toán', N'Chờ xác nhận', N'Đã thanh toán')")) {
                ps.setInt(1, madonhang);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        return "Đơn hàng này đã có giao dịch thanh toán.";
                    }
                }
            }
            String sqlThem = coCotDatCoc()
                    ? "INSERT INTO thanhtoan_online (madonhang, maphuongthuc, sotien, trangthai, nguoitao, hinhthuc, tiledatcoc) VALUES (?,?,?,N'Chờ thanh toán',?,?,?)"
                    : "INSERT INTO thanhtoan_online (madonhang, maphuongthuc, sotien, trangthai, nguoitao) VALUES (?,?,?,N'Chờ thanh toán',?)";
            try (PreparedStatement ps = con.prepareStatement(sqlThem)) {
                ps.setInt(1, madonhang);
                ps.setString(2, maphuongthuc);
                ps.setLong(3, canThu);
                ps.setString(4, emailKhach);
                if (coCotDatCoc()) {
                    ps.setString(5, coc ? ThanhToanOnline.DAT_COC : ThanhToanOnline.TOAN_BO);
                    if (coc) {
                        ps.setInt(6, ThanhToanOnline.TI_LE_COC);
                    } else {
                        ps.setNull(6, Types.INTEGER);
                    }
                }
                ps.executeUpdate();
            }
            ghiPhuongThucVaoDon(con, madonhang, pt);
            return null;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /** Hóa đơn đọc donhang.phuongthucthanhtoan; ghi thất bại (VD cột quá ngắn) thì bỏ qua, không làm hỏng đơn. */
    private void ghiPhuongThucVaoDon(Connection con, int madonhang, PhuongThucThanhToan pt) {
        String ten = "Chuyển khoản " + pt.getTenphuongthuc();
        if (coCotDatCoc()) {
            // đặt cọc thì ghi rõ trên hóa đơn để nhân viên giao hàng biết còn phải thu phần còn lại
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT TOP 1 hinhthuc, tiledatcoc FROM thanhtoan_online WHERE madonhang = ? ORDER BY mathanhtoan DESC")) {
                ps.setInt(1, madonhang);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && ThanhToanOnline.DAT_COC.equals(rs.getString(1))) {
                        int tile = rs.getInt(2);
                        ten += " (đặt cọc " + (tile > 0 ? tile : ThanhToanOnline.TI_LE_COC) + "%)";
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
        try (PreparedStatement ps = con.prepareStatement("UPDATE donhang SET phuongthucthanhtoan = ? WHERE madonhang = ?")) {
            ps.setString(1, ten);
            ps.setInt(2, madonhang);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private boolean donCuaKhach(Connection con, int madonhang, String emailKhach) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM donhang WHERE madonhang = ? AND makhachhang = ?")) {
            ps.setInt(1, madonhang);
            ps.setString(2, emailKhach);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    /**
     * Giao dịch mới nhất của từng đơn thuộc khách (để hiện ở trang "Đơn hàng"). Khóa = madonhang.
     * Chưa chạy migration thì trả về map rỗng (trang đơn hàng vẫn chạy bình thường).
     */
    public Map<Integer, ThanhToanOnline> getTheoDonCuaKhach(String emailKhach) {
        Map<Integer, ThanhToanOnline> m = new LinkedHashMap<>();
        String sql = "SELECT * FROM (" + selectGd() + "WHERE d.makhachhang = ?) x ORDER BY x.mathanhtoan DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, emailKhach);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ThanhToanOnline g = anhXaGiaoDich(rs);
                    m.putIfAbsent(g.getMadonhang(), g);   // mới nhất trước nên giữ bản đầu tiên
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return m;
    }

    /** Giao dịch mới nhất của 1 đơn, chỉ khi đơn đó thuộc khách này; null nếu không có. */
    public ThanhToanOnline getGiaoDichCuaKhach(int madonhang, String emailKhach) {
        String sql = "SELECT TOP 1 * FROM (" + selectGd() + "WHERE g.madonhang = ? AND d.makhachhang = ?) x ORDER BY x.mathanhtoan DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, madonhang);
            ps.setString(2, emailKhach);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return anhXaGiaoDich(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Khách bấm "Tôi đã chuyển khoản": Chờ thanh toán -> Chờ xác nhận (admin sẽ thấy và xác nhận). */
    public String khachBaoDaChuyen(int mathanhtoan, String emailKhach, String ghichukhach) {
        String sql = "UPDATE thanhtoan_online SET trangthai = N'Chờ xác nhận', ghichukhach = ?, "
                + "ngaykhachbao = GETDATE(), ngaycapnhat = GETDATE() "
                + "WHERE mathanhtoan = ? AND trangthai = N'Chờ thanh toán' "
                + "AND madonhang IN (SELECT madonhang FROM donhang WHERE makhachhang = ?)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ghichukhach);
            ps.setInt(2, mathanhtoan);
            ps.setString(3, emailKhach);
            return ps.executeUpdate() > 0 ? null : "Không thể gửi xác nhận: giao dịch không tồn tại hoặc đã được gửi trước đó.";
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /** Khách đổi sang ngân hàng khác khi còn "Chờ thanh toán" (chưa báo đã chuyển). */
    public String khachDoiNganHang(int mathanhtoan, String emailKhach, String maphuongthuc) {
        PhuongThucThanhToan pt = getPhuongThuc(maphuongthuc);
        if (pt == null || !pt.isBat()) {
            return "Ngân hàng được chọn hiện không khả dụng.";
        }
        String sql = "UPDATE thanhtoan_online SET maphuongthuc = ?, ngaycapnhat = GETDATE() "
                + "WHERE mathanhtoan = ? AND trangthai = N'Chờ thanh toán' "
                + "AND madonhang IN (SELECT madonhang FROM donhang WHERE makhachhang = ?)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, maphuongthuc);
            ps.setInt(2, mathanhtoan);
            ps.setString(3, emailKhach);
            if (ps.executeUpdate() == 0) {
                return "Không đổi được ngân hàng: giao dịch đã được báo chuyển khoản hoặc không tồn tại.";
            }
            // cập nhật phương thức hiển thị trên hóa đơn
            try (PreparedStatement ps2 = con.prepareStatement("SELECT madonhang FROM thanhtoan_online WHERE mathanhtoan = ?")) {
                ps2.setInt(1, mathanhtoan);
                try (ResultSet rs = ps2.executeQuery()) {
                    if (rs.next()) {
                        ghiPhuongThucVaoDon(con, rs.getInt(1), pt);
                    }
                }
            }
            return null;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }

    /**
     * Khách đổi giữa "thanh toán toàn bộ" và "đặt cọc" khi giao dịch còn "Chờ thanh toán" (chưa báo đã chuyển).
     * Số tiền cần chuyển được tính lại từ tổng đơn hiện tại ở server.
     */
    public String khachDoiHinhThuc(int mathanhtoan, String emailKhach, String hinhthuc) {
        boolean coc = ThanhToanOnline.DAT_COC.equals(hinhthuc);
        if (!coCotDatCoc()) {
            return LOI_CHUA_COC;
        }
        final String loiTrangThai = "Không đổi được hình thức: giao dịch đã được báo chuyển khoản hoặc không tồn tại.";
        try (Connection con = dbconnect.getConnection()) {
            int madonhang = 0;
            String maphuongthuc = null;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT g.madonhang, g.maphuongthuc FROM thanhtoan_online g JOIN donhang d ON d.madonhang = g.madonhang "
                    + "WHERE g.mathanhtoan = ? AND d.makhachhang = ? AND g.trangthai = N'Chờ thanh toán'")) {
                ps.setInt(1, mathanhtoan);
                ps.setString(2, emailKhach);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        madonhang = rs.getInt(1);
                        maphuongthuc = rs.getString(2);
                    }
                }
            }
            if (madonhang == 0) {
                return loiTrangThai;
            }
            long tong = tongTienDon(con, madonhang);
            if (tong <= 0) {
                return "Đơn hàng không còn sản phẩm để thanh toán.";
            }
            long canThu = coc ? ThanhToanOnline.tinhTienCoc(tong) : tong;
            if (canThu <= 0) {
                return "Giá trị đơn quá nhỏ để đặt cọc, vui lòng chọn thanh toán toàn bộ.";
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE thanhtoan_online SET hinhthuc = ?, tiledatcoc = ?, sotien = ?, ngaycapnhat = GETDATE() "
                    + "WHERE mathanhtoan = ? AND trangthai = N'Chờ thanh toán'")) {
                ps.setString(1, coc ? ThanhToanOnline.DAT_COC : ThanhToanOnline.TOAN_BO);
                if (coc) {
                    ps.setInt(2, ThanhToanOnline.TI_LE_COC);
                } else {
                    ps.setNull(2, Types.INTEGER);
                }
                ps.setLong(3, canThu);
                ps.setInt(4, mathanhtoan);
                if (ps.executeUpdate() == 0) {
                    return loiTrangThai;
                }
            }
            PhuongThucThanhToan pt = getPhuongThuc(maphuongthuc);
            if (pt != null) {
                ghiPhuongThucVaoDon(con, madonhang, pt);
            }
            return null;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return LOI_CHUNG;
    }
}
