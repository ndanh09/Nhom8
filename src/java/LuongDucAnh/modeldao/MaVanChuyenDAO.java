package modeldao;

import connect.dbconnect;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.MaGiamGiaVanChuyen;

/**
 * MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh) - truy cập bảng phieugiamgia_vanchuyen + các cột magiamgiavc / tiengiamvc /
 * phivanchuyengoc / vchoanluot của bảng donhang (xem migration_magiamgia_vanchuyen.sql, PHẦN 23 của datn_full_bo_shipper.sql).
 *
 * Quy tắc an toàn:
 *  - Chưa chạy migration thì coBang() = false: trang quản lý báo rõ, bước thanh toán không hiện ô mã và đặt hàng
 *    KHÔNG ĐỔI so với trước (chỉ khi khách thật sự nhập mã mới đụng tới các bảng mới).
 *  - Trừ lượt dùng bằng MỘT câu UPDATE có điều kiện (còn lượt + đang bật + trong hạn) chạy TRONG transaction đặt hàng:
 *    hai khách cùng bấm đặt khi chỉ còn 1 lượt thì chỉ một người trừ được; đặt hàng lỗi thì rollback trả lại lượt.
 *  - Hoàn lượt khi cả đơn bị hủy dùng cờ donhang.vchoanluot nên dù có bị gọi nhiều lần cũng chỉ cộng lại đúng 1 lượt.
 */
public class MaVanChuyenDAO {

    /** Chỉ cache kết quả "đã có bảng" (true); chưa có thì kiểm tra lại mỗi lần để chạy migration xong dùng được ngay. */
    private static volatile boolean daCoBang = false;

    public boolean coBang() {
        if (daCoBang) {
            return true;
        }
        String sql = "SELECT CASE WHEN OBJECT_ID('dbo.phieugiamgia_vanchuyen','U') IS NOT NULL "
                + "AND COL_LENGTH('dbo.donhang','magiamgiavc') IS NOT NULL "
                + "AND COL_LENGTH('dbo.donhang','tiengiamvc') IS NOT NULL "
                + "AND COL_LENGTH('dbo.donhang','phivanchuyengoc') IS NOT NULL "
                + "AND COL_LENGTH('dbo.donhang','vchoanluot') IS NOT NULL THEN 1 ELSE 0 END";
        try (Connection conn = dbconnect.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt(1) == 1) {
                daCoBang = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return daCoBang;
    }

    private static MaGiamGiaVanChuyen doc(ResultSet rs, boolean coSoDon) throws SQLException {
        MaGiamGiaVanChuyen m = new MaGiamGiaVanChuyen();
        m.setMa(rs.getString("magiamgiavc"));
        m.setTenphieu(rs.getString("tenphieu"));
        m.setLoaigiam(rs.getInt("loaigiam"));
        m.setGiatrigiam(rs.getInt("giatrigiam"));
        m.setGiamtoida(rs.getInt("giamtoida"));
        m.setDieukien(rs.getInt("dieukien"));
        m.setApdung(rs.getString("apdung"));
        m.setSoluong(rs.getInt("soluong"));
        m.setNgaybatdau(rs.getDate("ngaybatdau"));
        m.setNgayketthuc(rs.getDate("ngayketthuc"));
        m.setTrangthai(rs.getBoolean("trangthai"));
        if (coSoDon) {
            m.setSoDonDung(rs.getInt("sodondung"));
        }
        return m;
    }

    // ============================================================ QUẢN LÝ SẢN PHẨM (QUANLY)

    /** Toàn bộ mã (kể cả đã khóa / hết hạn), có thể lọc theo mã hoặc tên; kèm số đơn đang dùng mã. */
    public ArrayList<MaGiamGiaVanChuyen> getDanhSach(String keyword) {
        ArrayList<MaGiamGiaVanChuyen> list = new ArrayList<>();
        boolean coTu = keyword != null && !keyword.trim().isEmpty();
        String sql = "SELECT v.*, (SELECT COUNT(*) FROM dbo.donhang d WHERE d.magiamgiavc = v.magiamgiavc AND d.vchoanluot = 0) AS sodondung "
                + "FROM dbo.phieugiamgia_vanchuyen v "
                + (coTu ? "WHERE v.magiamgiavc LIKE ? OR v.tenphieu LIKE ? " : "")
                + "ORDER BY v.ngayketthuc DESC, v.magiamgiavc";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            if (coTu) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(1, kw);
                ps.setString(2, kw);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(doc(rs, true));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Một mã theo tên (không phân biệt hoa / thường); null nếu không có. Trả về cả mã đã khóa / hết hạn. */
    public MaGiamGiaVanChuyen layTheoMa(String ma) {
        if (ma == null || ma.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT v.*, 0 AS sodondung FROM dbo.phieugiamgia_vanchuyen v WHERE v.magiamgiavc = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ma.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return doc(rs, true);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** null = thành công; ngược lại là câu báo lỗi. */
    public String them(MaGiamGiaVanChuyen m) {
        String sql = "INSERT INTO dbo.phieugiamgia_vanchuyen "
                + "(magiamgiavc,tenphieu,loaigiam,giatrigiam,giamtoida,dieukien,apdung,soluong,ngaybatdau,ngayketthuc,trangthai) "
                + "VALUES (?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, m.getMa().trim());
            ps.setString(2, m.getTenphieu().trim());
            ps.setInt(3, m.getLoaigiam());
            ps.setInt(4, m.getLoaigiam() == MaGiamGiaVanChuyen.MIEN_PHI ? 0 : m.getGiatrigiam());
            ps.setInt(5, m.getLoaigiam() == MaGiamGiaVanChuyen.GIAM_TIEN ? 0 : m.getGiamtoida());
            ps.setInt(6, m.getDieukien());
            ps.setString(7, m.getApdung());
            ps.setInt(8, m.getSoluong());
            ps.setDate(9, m.getNgaybatdau());
            ps.setDate(10, m.getNgayketthuc());
            ps.setBoolean(11, m.isTrangthai());
            ps.executeUpdate();
            return null;
        } catch (SQLException e) {
            if (e.getErrorCode() == 2627 || e.getErrorCode() == 2601) {
                return "Mã " + m.getMa().trim() + " đã tồn tại (mã không phân biệt chữ hoa / thường).";
            }
            e.printStackTrace();
            return "Không thêm được mã giảm giá vận chuyển (lỗi cơ sở dữ liệu).";
        }
    }

    /** Sửa mọi thông tin trừ mã. null = thành công. */
    public String sua(MaGiamGiaVanChuyen m) {
        String sql = "UPDATE dbo.phieugiamgia_vanchuyen SET tenphieu=?,loaigiam=?,giatrigiam=?,giamtoida=?,dieukien=?,"
                + "apdung=?,soluong=?,ngaybatdau=?,ngayketthuc=?,trangthai=? WHERE magiamgiavc=?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, m.getTenphieu().trim());
            ps.setInt(2, m.getLoaigiam());
            ps.setInt(3, m.getLoaigiam() == MaGiamGiaVanChuyen.MIEN_PHI ? 0 : m.getGiatrigiam());
            ps.setInt(4, m.getLoaigiam() == MaGiamGiaVanChuyen.GIAM_TIEN ? 0 : m.getGiamtoida());
            ps.setInt(5, m.getDieukien());
            ps.setString(6, m.getApdung());
            ps.setInt(7, m.getSoluong());
            ps.setDate(8, m.getNgaybatdau());
            ps.setDate(9, m.getNgayketthuc());
            ps.setBoolean(10, m.isTrangthai());
            ps.setString(11, m.getMa().trim());
            return ps.executeUpdate() > 0 ? null : "Không tìm thấy mã " + m.getMa() + " để cập nhật.";
        } catch (SQLException e) {
            e.printStackTrace();
            return "Không cập nhật được mã giảm giá vận chuyển (lỗi cơ sở dữ liệu).";
        }
    }

    public boolean capNhatTrangThai(String ma, boolean bat) {
        String sql = "UPDATE dbo.phieugiamgia_vanchuyen SET trangthai=? WHERE magiamgiavc=?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, bat);
            ps.setString(2, ma);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa mã - CHỈ khi chưa có đơn hàng nào từng dùng (kể cả đơn đã hủy, để lịch sử đơn không mất mã).
     * Mã đã có đơn thì khóa thay vì xóa. null = đã xóa.
     */
    public String xoa(String ma) {
        String sql = "DELETE FROM dbo.phieugiamgia_vanchuyen WHERE magiamgiavc=? "
                + "AND NOT EXISTS (SELECT 1 FROM dbo.donhang d WHERE d.magiamgiavc = ?)";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ma);
            ps.setString(2, ma);
            if (ps.executeUpdate() > 0) {
                return null;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Không xóa được mã (lỗi cơ sở dữ liệu).";
        }
        return layTheoMa(ma) == null
                ? "Không tìm thấy mã " + ma + "."
                : "Không xóa được: mã " + ma + " đã có đơn hàng sử dụng. Hãy KHÓA mã thay vì xóa.";
    }

    /** {số đơn đang dùng mã (không tính đơn đã hoàn lượt), tổng tiền vận chuyển đã giảm}. */
    public long[] thongKeSuDung() {
        String sql = "SELECT COUNT(*), ISNULL(SUM(CAST(tiengiamvc AS BIGINT)),0) FROM dbo.donhang "
                + "WHERE magiamgiavc IS NOT NULL AND vchoanluot = 0";
        try (Connection conn = dbconnect.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return new long[]{rs.getLong(1), rs.getLong(2)};
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new long[]{0, 0};
    }

    /** Một dòng "đơn hàng đã dùng mã vận chuyển" ở trang quản lý. */
    public static class DonDung {

        private int madonhang;
        private Timestamp ngaydat;
        private String makhachhang;
        private String hoten;
        private String ma;
        private int phiGoc;
        private int tienGiam;
        private int phiThu;
        private boolean daHoan;

        public int getMadonhang() {
            return madonhang;
        }

        public Timestamp getNgaydat() {
            return ngaydat;
        }

        public String getMakhachhang() {
            return makhachhang;
        }

        public String getHoten() {
            return hoten;
        }

        public String getMa() {
            return ma;
        }

        public int getPhiGoc() {
            return phiGoc;
        }

        public int getTienGiam() {
            return tienGiam;
        }

        public int getPhiThu() {
            return phiThu;
        }

        /** true = cả đơn đã bị hủy / hoàn trả, lượt dùng mã đã được trả lại. */
        public boolean isDaHoan() {
            return daHoan;
        }
    }

    public List<DonDung> layDonGanDay(int top) {
        List<DonDung> list = new ArrayList<>();
        String sql = "SELECT TOP (?) d.madonhang, d.ngaydat, d.makhachhang, d.hoten, d.magiamgiavc, "
                + "ISNULL(d.phivanchuyengoc,0) AS phigoc, d.tiengiamvc, ISNULL(d.phivanchuyen,0) AS phithu, d.vchoanluot "
                + "FROM dbo.donhang d WHERE d.magiamgiavc IS NOT NULL ORDER BY d.madonhang DESC";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(1, top));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DonDung d = new DonDung();
                    d.madonhang = rs.getInt("madonhang");
                    d.ngaydat = rs.getTimestamp("ngaydat");
                    d.makhachhang = rs.getString("makhachhang");
                    d.hoten = rs.getString("hoten");
                    d.ma = rs.getString("magiamgiavc");
                    d.phiGoc = rs.getBigDecimal("phigoc").intValue();
                    d.tienGiam = rs.getInt("tiengiamvc");
                    d.phiThu = rs.getBigDecimal("phithu").intValue();
                    d.daHoan = rs.getBoolean("vchoanluot");
                    list.add(d);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ============================================================ KHÁCH HÀNG

    /** Các mã khách dùng được ngay hôm nay: đang bật, còn lượt, trong hạn (hết hạn tính hết NGÀY kết thúc). */
    public ArrayList<MaGiamGiaVanChuyen> getKhaDung() {
        ArrayList<MaGiamGiaVanChuyen> list = new ArrayList<>();
        String sql = "SELECT v.*, 0 AS sodondung FROM dbo.phieugiamgia_vanchuyen v "
                + "WHERE v.trangthai = 1 AND v.soluong > 0 "
                + "AND CAST(GETDATE() AS DATE) BETWEEN v.ngaybatdau AND v.ngayketthuc "
                + "ORDER BY v.ngayketthuc ASC, v.dieukien ASC, v.magiamgiavc";
        try (Connection conn = dbconnect.getConnection();
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(doc(rs, true));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ============================================================ ĐẶT HÀNG / HỦY ĐƠN

    /**
     * Trừ 1 lượt dùng mã, TRONG transaction đặt hàng của DonHangServlet.
     *
     * @return true nếu trừ được; false nếu mã vừa hết lượt / bị khóa / hết hạn (khi đó phải hủy đặt hàng).
     */
    public boolean truLuot(Connection conn, String ma) throws SQLException {
        String sql = "UPDATE dbo.phieugiamgia_vanchuyen SET soluong = soluong - 1 "
                + "WHERE magiamgiavc = ? AND trangthai = 1 AND soluong > 0 "
                + "AND CAST(GETDATE() AS DATE) BETWEEN ngaybatdau AND ngayketthuc";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ma);
            return ps.executeUpdate() == 1;
        }
    }

    /** Ghi mã + số tiền giảm + phí gốc vào đơn vừa tạo (cùng transaction với truLuot). */
    public boolean luuVaoDon(Connection conn, int maDonHang, String ma, int tienGiam, BigDecimal phiGoc) throws SQLException {
        String sql = "UPDATE dbo.donhang SET magiamgiavc=?, tiengiamvc=?, phivanchuyengoc=?, vchoanluot=0 WHERE madonhang=?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ma);
            ps.setInt(2, tienGiam);
            ps.setBigDecimal(3, phiGoc);
            ps.setInt(4, maDonHang);
            return ps.executeUpdate() == 1;
        }
    }

    /**
     * Trả lại 1 lượt dùng mã khi CẢ ĐƠN bị hủy / hoàn trả (gọi từ TrangThaiDAO.hoanLaiMaGiamGiaNeuHetHieuLuc, sau khi
     * đã kiểm tra mọi dòng của đơn đều ở trạng thái hủy). Cờ vchoanluot đảm bảo mỗi đơn chỉ hoàn đúng 1 lần.
     * Đơn không dùng mã vận chuyển / chưa chạy migration -> không làm gì.
     */
    public boolean hoanLuotChoDon(int maDonHang) {
        if (!coBang()) {
            return false;
        }
        String sqlCo = "UPDATE dbo.donhang SET vchoanluot = 1 WHERE madonhang = ? AND magiamgiavc IS NOT NULL AND vchoanluot = 0";
        String sqlCong = "UPDATE v SET v.soluong = v.soluong + 1 FROM dbo.phieugiamgia_vanchuyen v "
                + "JOIN dbo.donhang d ON d.magiamgiavc = v.magiamgiavc WHERE d.madonhang = ?";
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psCo = conn.prepareStatement(sqlCo);
                    PreparedStatement psCong = conn.prepareStatement(sqlCong)) {
                psCo.setInt(1, maDonHang);
                if (psCo.executeUpdate() != 1) {
                    conn.rollback();   // đơn không dùng mã, hoặc đã hoàn rồi
                    return false;
                }
                psCong.setInt(1, maDonHang);
                psCong.executeUpdate();
                conn.commit();
                return true;
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
