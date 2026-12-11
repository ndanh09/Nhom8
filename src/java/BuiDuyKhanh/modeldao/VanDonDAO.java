package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import model.VanDon;
import model.VanDonLichSu;

/**
 * QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN (Bùi Duy Khánh) - bảng dbo.vandon + dbo.vandon_lichsu (migration_vandon.sql).
 *
 * Quy tắc:
 *  - Mỗi đơn hàng tối đa 1 vận đơn (UNIQUE madonhang). Mã riêng mavandon do hệ thống tự sinh: VD + yyMMdd + 4 số cuối mavd.
 *  - Chỉ tạo vận đơn cho đơn đã được người bán xác nhận (có dòng trangthai.tinhtrang thuộc 5/1/4/2) và chưa bị khóa.
 *  - Chưa chạy migration thì coBang() = false: trang quản lý báo rõ, các chức năng khác KHÔNG bị ảnh hưởng.
 *  - Không đụng tới trangthai.tinhtrang của đơn: trạng thái đơn vẫn do trang "Cập nhật trạng thái đơn hàng" quản lý.
 *  - Mỗi lần tạo / đổi trạng thái đều ghi lịch sử (vandon_lichsu) cùng transaction.
 */
public class VanDonDAO {

    private static volatile boolean daCoBang = false;

    private static final String SQL_DON_HOP_LE
            = "SELECT COUNT(*) FROM dbo.donhang d WHERE d.madonhang=? AND ISNULL(d.trangthai,N'')<>N'Đã khóa' "
            + "AND EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang=d.madonhang AND t.tinhtrang IN (5,1,4,2))";

    private static final String SELECT_VANDON
            = "SELECT v.*, d.makhachhang, d.ngaydat, d.tongtien, ISNULL(d.phivanchuyen,0) AS phivc, d.phuongthucthanhtoan, "
            + "(SELECT ISNULL(SUM(t.soluong),0) FROM dbo.trangthai t WHERE t.madonhang=v.madonhang AND t.tinhtrang<>3) AS sl "
            + "FROM dbo.vandon v JOIN dbo.donhang d ON d.madonhang=v.madonhang ";

    public boolean coBang() {
        if (daCoBang) {
            return true;
        }
        String sql = "SELECT CASE WHEN OBJECT_ID('dbo.vandon','U') IS NOT NULL "
                + "AND OBJECT_ID('dbo.vandon_lichsu','U') IS NOT NULL THEN 1 ELSE 0 END";
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt(1) == 1) {
                daCoBang = true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return daCoBang;
    }

    // ------------------------------------------------------------------ đọc
    private static VanDon doc(ResultSet rs) throws SQLException {
        VanDon v = new VanDon();
        v.setMavd(rs.getInt("mavd"));
        v.setMavandon(rs.getString("mavandon"));
        v.setMadonhang(rs.getInt("madonhang"));
        v.setDonvivanchuyen(rs.getString("donvivanchuyen"));
        v.setMagiaohang(rs.getString("magiaohang"));
        v.setTennguoinhan(rs.getString("tennguoinhan"));
        v.setSdtnguoinhan(rs.getString("sdtnguoinhan"));
        v.setDiachinhan(rs.getString("diachinhan"));
        java.math.BigDecimal kl = rs.getBigDecimal("khoiluong");
        v.setKhoiluong(kl == null ? null : kl.doubleValue());
        v.setTienthuho(rs.getInt("tienthuho"));
        v.setNgaygui(rs.getTimestamp("ngaygui"));
        v.setNgaydukien(rs.getDate("ngaydukien"));
        v.setGhichu(rs.getString("ghichu"));
        v.setTrangthai(rs.getString("trangthai"));
        v.setNguoitao(rs.getString("nguoitao"));
        v.setNgaytao(rs.getTimestamp("ngaytao"));
        v.setNguoicapnhat(rs.getString("nguoicapnhat"));
        v.setNgaycapnhat(rs.getTimestamp("ngaycapnhat"));
        v.setMakhachhang(rs.getString("makhachhang"));
        v.setNgaydat(rs.getTimestamp("ngaydat"));
        v.setTongtien(rs.getInt("tongtien"));
        v.setPhivanchuyen(rs.getInt("phivc"));
        v.setSoluong(rs.getInt("sl"));
        v.setPhuongthucthanhtoan(rs.getString("phuongthucthanhtoan"));
        return v;
    }

    public List<VanDon> getDanhSach() {
        List<VanDon> ds = new ArrayList<>();
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement(SELECT_VANDON + "ORDER BY v.mavd DESC");
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(doc(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public VanDon layTheoMavd(int mavd) {
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement(SELECT_VANDON + "WHERE v.mavd=?")) {
            ps.setInt(1, mavd);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return doc(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Vận đơn của một đơn hàng (null nếu chưa có) - dùng cho trang chi tiết hóa đơn của khách. */
    public VanDon layTheoDonHang(int madonhang) {
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement(SELECT_VANDON + "WHERE v.madonhang=?")) {
            ps.setInt(1, madonhang);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return doc(rs);
                }
            }
        } catch (Exception e) {
            // chưa chạy migration -> coi như chưa có vận đơn, không làm hỏng trang khách
        }
        return null;
    }

    /** Thông tin đơn hàng điền sẵn vào form tạo vận đơn; null nếu đơn không đủ điều kiện hoặc đã có vận đơn. */
    public VanDon layDonDeTao(int madonhang) {
        for (VanDon d : getDonChoTaoVanDon(0)) {
            if (d.getMadonhang() == madonhang) {
                return d;
            }
        }
        return null;
    }

    /**
     * Đơn đã được xác nhận, chưa bị khóa và chưa có vận đơn. Mỗi phần tử là VanDon điền sẵn người nhận / địa chỉ / COD.
     * @param gioiHan 0 = mặc định 300 đơn mới nhất
     */
    public List<VanDon> getDonChoTaoVanDon(int gioiHan) {
        List<VanDon> ds = new ArrayList<>();
        String sql = "SELECT TOP " + (gioiHan > 0 ? gioiHan : 300) + " d.madonhang, d.makhachhang, d.hoten, d.sodienthoai, "
                + "d.diachi, d.tinhthanh, d.ngaydat, d.tongtien, d.phuongthucthanhtoan, "
                + "(SELECT ISNULL(SUM(t.soluong),0) FROM dbo.trangthai t WHERE t.madonhang=d.madonhang AND t.tinhtrang<>3) AS sl "
                + "FROM dbo.donhang d "
                + "WHERE NOT EXISTS (SELECT 1 FROM dbo.vandon v WHERE v.madonhang=d.madonhang) "
                + "AND ISNULL(d.trangthai,N'')<>N'Đã khóa' "
                + "AND EXISTS (SELECT 1 FROM dbo.trangthai t WHERE t.madonhang=d.madonhang AND t.tinhtrang IN (5,1,4,2)) "
                + "ORDER BY d.madonhang DESC";
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                VanDon v = new VanDon();
                v.setMadonhang(rs.getInt("madonhang"));
                v.setMakhachhang(rs.getString("makhachhang"));
                v.setTennguoinhan(rs.getString("hoten"));
                v.setSdtnguoinhan(rs.getString("sodienthoai"));
                String dc = rs.getString("diachi") == null ? "" : rs.getString("diachi").trim();
                String tt = rs.getString("tinhthanh") == null ? "" : rs.getString("tinhthanh").trim();
                v.setDiachinhan(tt.isEmpty() || dc.toLowerCase().contains(tt.toLowerCase()) ? dc : dc + ", " + tt);
                v.setNgaydat(rs.getTimestamp("ngaydat"));
                v.setTongtien(rs.getInt("tongtien"));
                v.setSoluong(rs.getInt("sl"));
                String pttt = rs.getString("phuongthucthanhtoan");
                v.setPhuongthucthanhtoan(pttt);
                // COD mặc định = tổng tiền khi đơn thanh toán khi nhận hàng; đơn đã thanh toán online thì 0
                boolean cod = pttt == null || pttt.trim().isEmpty() || pttt.toLowerCase().contains("khi giao")
                        || pttt.toLowerCase().contains("khi nhận") || pttt.toLowerCase().contains("cod");
                v.setTienthuho(cod ? v.getTongtien() : 0);
                ds.add(v);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public List<VanDonLichSu> layLichSu(int mavd) {
        List<VanDonLichSu> ds = new ArrayList<>();
        String sql = "SELECT trangthai, ghichu, thoigian, nguoi FROM dbo.vandon_lichsu WHERE mavd=? ORDER BY thoigian DESC, id DESC";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, mavd);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    VanDonLichSu l = new VanDonLichSu();
                    l.setTrangthai(rs.getString(1));
                    l.setGhichu(rs.getString(2));
                    l.setThoigian(rs.getTimestamp(3));
                    l.setNguoi(rs.getString(4));
                    ds.add(l);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Số vận đơn theo từng trạng thái (giữ thứ tự), cộng thêm khóa "TONG". */
    public Map<String, Integer> thongKe() {
        Map<String, Integer> m = new LinkedHashMap<>();
        m.put("TONG", 0);
        for (String k : new String[]{VanDon.CHO_LAY, VanDon.DA_BAN_GIAO, VanDon.DANG_VC, VanDon.DA_GIAO, VanDon.THAT_BAI, VanDon.HUY}) {
            m.put(k, 0);
        }
        try (Connection c = dbconnect.getConnection();
                PreparedStatement ps = c.prepareStatement("SELECT trangthai, COUNT(*) FROM dbo.vandon GROUP BY trangthai");
                ResultSet rs = ps.executeQuery()) {
            int tong = 0;
            while (rs.next()) {
                m.put(rs.getString(1), rs.getInt(2));
                tong += rs.getInt(2);
            }
            m.put("TONG", tong);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return m;
    }

    // ------------------------------------------------------------------ ghi
    private static boolean trungKhoaDuyNhat(SQLException e) {
        return e.getErrorCode() == 2601 || e.getErrorCode() == 2627;
    }

    private static boolean maHangDaCoNguoiDung(Connection c, String donvi, String ma, int boQuaMavd) throws SQLException {
        if (ma == null) {
            return false;
        }
        try (PreparedStatement ps = c.prepareStatement(
                "SELECT COUNT(*) FROM dbo.vandon WHERE donvivanchuyen=? AND magiaohang=? AND mavd<>?")) {
            ps.setString(1, donvi);
            ps.setString(2, ma);
            ps.setInt(3, boQuaMavd);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }

    private static void ghiLichSu(Connection c, int mavd, String trangthai, String ghichu, String nguoi) throws SQLException {
        try (PreparedStatement ps = c.prepareStatement(
                "INSERT INTO dbo.vandon_lichsu(mavd,trangthai,ghichu,nguoi) VALUES (?,?,?,?)")) {
            ps.setInt(1, mavd);
            ps.setString(2, trangthai);
            ps.setString(3, ghichu);
            ps.setString(4, nguoi);
            ps.executeUpdate();
        }
    }

    private static void guiNullable(PreparedStatement ps, int idx, Timestamp ts) throws SQLException {
        if (ts == null) {
            ps.setNull(idx, Types.TIMESTAMP);
        } else {
            ps.setTimestamp(idx, ts);
        }
    }

    private static Timestamp ts(java.util.Date d) {
        return d == null ? null : new Timestamp(d.getTime());
    }

    private static void guiKhoiLuong(PreparedStatement ps, int idx, Double kl) throws SQLException {
        if (kl == null) {
            ps.setNull(idx, Types.DECIMAL);
        } else {
            ps.setBigDecimal(idx, java.math.BigDecimal.valueOf(kl));
        }
    }

    private static void guiNgay(PreparedStatement ps, int idx, java.util.Date d) throws SQLException {
        if (d == null) {
            ps.setNull(idx, Types.DATE);
        } else {
            ps.setDate(idx, new java.sql.Date(d.getTime()));
        }
    }

    /**
     * Tạo vận đơn cho một đơn hàng. Thành công: gán mavd + mavandon vào v và trả null; lỗi: trả thông báo.
     */
    public String them(VanDon v, String nguoi) {
        try (Connection c = dbconnect.getConnection()) {
            c.setAutoCommit(false);
            try {
                try (PreparedStatement ps = c.prepareStatement(SQL_DON_HOP_LE)) {
                    ps.setInt(1, v.getMadonhang());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || rs.getInt(1) == 0) {
                            c.rollback();
                            return "Đơn #ORD-" + v.getMadonhang() + " chưa được xác nhận, đã bị khóa hoặc không tồn tại nên chưa thể tạo vận đơn.";
                        }
                    }
                }
                try (PreparedStatement ps = c.prepareStatement("SELECT COUNT(*) FROM dbo.vandon WHERE madonhang=?")) {
                    ps.setInt(1, v.getMadonhang());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            c.rollback();
                            return "Đơn #ORD-" + v.getMadonhang() + " đã có vận đơn, hãy sửa vận đơn đó thay vì tạo mới.";
                        }
                    }
                }
                if (maHangDaCoNguoiDung(c, v.getDonvivanchuyen(), v.getMagiaohang(), 0)) {
                    c.rollback();
                    return "Mã vận đơn " + v.getMagiaohang() + " của " + v.getDonvivanchuyen() + " đã gắn cho một đơn khác.";
                }

                int mavd;
                String sql = "INSERT INTO dbo.vandon(mavandon,madonhang,donvivanchuyen,magiaohang,tennguoinhan,sdtnguoinhan,diachinhan,"
                        + "khoiluong,tienthuho,ngaygui,ngaydukien,ghichu,trangthai,nguoitao) "
                        + "OUTPUT INSERTED.mavd VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)";
                java.util.Date ngayGui = v.getNgaygui();
                if (ngayGui == null && VanDon.DA_BAN_GIAO.equals(v.getTrangthai())) {
                    ngayGui = new java.util.Date();
                }
                try (PreparedStatement ps = c.prepareStatement(sql)) {
                    ps.setString(1, "TMP" + UUID.randomUUID());   // tạm, đổi thành mã thật ngay bên dưới
                    ps.setInt(2, v.getMadonhang());
                    ps.setString(3, v.getDonvivanchuyen());
                    ps.setString(4, v.getMagiaohang());
                    ps.setString(5, v.getTennguoinhan());
                    ps.setString(6, v.getSdtnguoinhan());
                    ps.setString(7, v.getDiachinhan());
                    guiKhoiLuong(ps, 8, v.getKhoiluong());
                    ps.setInt(9, v.getTienthuho());
                    guiNullable(ps, 10, ts(ngayGui));
                    guiNgay(ps, 11, v.getNgaydukien());
                    ps.setString(12, v.getGhichu());
                    ps.setString(13, v.getTrangthai());
                    ps.setString(14, nguoi);
                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        mavd = rs.getInt(1);
                    }
                }
                String ma = "VD" + new java.text.SimpleDateFormat("yyMMdd").format(new java.util.Date())
                        + String.format("%04d", mavd);
                try (PreparedStatement ps = c.prepareStatement("UPDATE dbo.vandon SET mavandon=? WHERE mavd=?")) {
                    ps.setString(1, ma);
                    ps.setInt(2, mavd);
                    ps.executeUpdate();
                }
                ghiLichSu(c, mavd, v.getTrangthai(), "Tạo vận đơn", nguoi);
                c.commit();
                v.setMavd(mavd);
                v.setMavandon(ma);
                return null;
            } catch (SQLException e) {
                c.rollback();
                if (trungKhoaDuyNhat(e)) {
                    return "Vận đơn bị trùng (đơn đã có vận đơn hoặc mã của hãng đã được dùng). Hãy tải lại trang rồi thử lại.";
                }
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Không thể lưu vận đơn, vui lòng thử lại.";
        }
    }

    /** Sửa thông tin vận đơn (đơn hàng và mã riêng mavandon không đổi). Trả null nếu thành công. */
    public String sua(VanDon v, String nguoi) {
        try (Connection c = dbconnect.getConnection()) {
            c.setAutoCommit(false);
            try {
                String cu;
                try (PreparedStatement ps = c.prepareStatement("SELECT trangthai FROM dbo.vandon WITH (UPDLOCK, ROWLOCK) WHERE mavd=?")) {
                    ps.setInt(1, v.getMavd());
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            c.rollback();
                            return "Không tìm thấy vận đơn cần sửa.";
                        }
                        cu = rs.getString(1);
                    }
                }
                if (maHangDaCoNguoiDung(c, v.getDonvivanchuyen(), v.getMagiaohang(), v.getMavd())) {
                    c.rollback();
                    return "Mã vận đơn " + v.getMagiaohang() + " của " + v.getDonvivanchuyen() + " đã gắn cho một đơn khác.";
                }
                java.util.Date ngayGui = v.getNgaygui();
                if (ngayGui == null && VanDon.DA_BAN_GIAO.equals(v.getTrangthai()) && !VanDon.DA_BAN_GIAO.equals(cu)) {
                    ngayGui = new java.util.Date();
                }
                String sql = "UPDATE dbo.vandon SET donvivanchuyen=?, magiaohang=?, tennguoinhan=?, sdtnguoinhan=?, diachinhan=?, "
                        + "khoiluong=?, tienthuho=?, ngaygui=?, ngaydukien=?, ghichu=?, trangthai=?, nguoicapnhat=?, ngaycapnhat=SYSDATETIME() "
                        + "WHERE mavd=?";
                try (PreparedStatement ps = c.prepareStatement(sql)) {
                    ps.setString(1, v.getDonvivanchuyen());
                    ps.setString(2, v.getMagiaohang());
                    ps.setString(3, v.getTennguoinhan());
                    ps.setString(4, v.getSdtnguoinhan());
                    ps.setString(5, v.getDiachinhan());
                    guiKhoiLuong(ps, 6, v.getKhoiluong());
                    ps.setInt(7, v.getTienthuho());
                    guiNullable(ps, 8, ts(ngayGui));
                    guiNgay(ps, 9, v.getNgaydukien());
                    ps.setString(10, v.getGhichu());
                    ps.setString(11, v.getTrangthai());
                    ps.setString(12, nguoi);
                    ps.setInt(13, v.getMavd());
                    ps.executeUpdate();
                }
                if (!v.getTrangthai().equals(cu)) {
                    ghiLichSu(c, v.getMavd(), v.getTrangthai(), v.getGhichu() == null ? "Cập nhật trạng thái" : v.getGhichu(), nguoi);
                }
                c.commit();
                return null;
            } catch (SQLException e) {
                c.rollback();
                if (trungKhoaDuyNhat(e)) {
                    return "Mã vận đơn của hãng đã được dùng cho đơn khác.";
                }
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Không thể cập nhật vận đơn, vui lòng thử lại.";
        }
    }

    /** Đổi nhanh trạng thái từ danh sách. Trả null nếu thành công. */
    public String doiTrangThai(int mavd, String trangThaiMoi, String ghiChu, String nguoi) {
        VanDon v = layTheoMavd(mavd);
        if (v == null) {
            return "Không tìm thấy vận đơn.";
        }
        if (!VanDon.laTrangThaiHopLe(trangThaiMoi)) {
            return "Trạng thái vận đơn không hợp lệ.";
        }
        if (trangThaiMoi.equals(v.getTrangthai())) {
            return null;
        }
        if (VanDon.canMaGiaoHang(trangThaiMoi) && (v.getMagiaohang() == null || v.getMagiaohang().trim().isEmpty())) {
            return "Vận đơn " + v.getMavandon() + " chưa có mã vận đơn của hãng. Bấm Sửa để nhập mã trước khi chuyển sang \""
                    + VanDon.tenTrangThai(trangThaiMoi) + "\".";
        }
        if (ghiChu != null && !ghiChu.trim().isEmpty()) {
            v.setGhichu(ghiChu.trim().length() > 500 ? ghiChu.trim().substring(0, 500) : ghiChu.trim());
        }
        v.setTrangthai(trangThaiMoi);
        return sua(v, nguoi);
    }

    /** Chỉ xóa được vận đơn còn "Chờ lấy hàng" hoặc đã hủy (chưa giao cho hãng). Trả null nếu thành công. */
    public String xoa(int mavd) {
        try (Connection c = dbconnect.getConnection()) {
            c.setAutoCommit(false);
            try {
                String tt;
                try (PreparedStatement ps = c.prepareStatement("SELECT trangthai FROM dbo.vandon WITH (UPDLOCK, ROWLOCK) WHERE mavd=?")) {
                    ps.setInt(1, mavd);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            c.rollback();
                            return "Không tìm thấy vận đơn.";
                        }
                        tt = rs.getString(1);
                    }
                }
                if (!VanDon.CHO_LAY.equals(tt) && !VanDon.HUY.equals(tt)) {
                    c.rollback();
                    return "Chỉ xóa được vận đơn đang \"Chờ lấy hàng\" hoặc đã hủy. Vận đơn đã giao cho hãng hãy chuyển sang \"Đã hủy vận đơn\".";
                }
                try (PreparedStatement ps = c.prepareStatement("DELETE FROM dbo.vandon_lichsu WHERE mavd=?")) {
                    ps.setInt(1, mavd);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = c.prepareStatement("DELETE FROM dbo.vandon WHERE mavd=?")) {
                    ps.setInt(1, mavd);
                    ps.executeUpdate();
                }
                c.commit();
                return null;
            } catch (SQLException e) {
                c.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Không thể xóa vận đơn, vui lòng thử lại.";
        }
    }
}
