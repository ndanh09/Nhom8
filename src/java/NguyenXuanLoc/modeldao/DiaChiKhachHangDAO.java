package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.DiaChiKhachHang;

/**
 * SỔ ĐỊA CHỈ KHÁCH HÀNG (bảng diachi_khachhang, xem migration_diachi_khachhang.sql).
 * Mọi câu lệnh đều có điều kiện makhachhang = ? để khách chỉ đụng được địa chỉ của chính mình.
 * Chưa chạy migration thì coBang() = false -> trang thanh toán hoạt động như cũ.
 */
public class DiaChiKhachHangDAO {

    private static volatile boolean daCoBang = false;

    public boolean coBang() {
        if (daCoBang) { return true; }
        try (Connection conn = dbconnect.getConnection();
                PreparedStatement ps = conn.prepareStatement("SELECT CASE WHEN OBJECT_ID('dbo.diachi_khachhang','U') IS NOT NULL THEN 1 ELSE 0 END");
                ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getInt(1) == 1) { daCoBang = true; }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return daCoBang;
    }

    private static DiaChiKhachHang doc(ResultSet rs) throws SQLException {
        DiaChiKhachHang d = new DiaChiKhachHang();
        d.setId(rs.getInt("id"));
        d.setMakhachhang(rs.getString("makhachhang"));
        d.setHoten(rs.getString("hoten"));
        d.setSodienthoai(rs.getString("sodienthoai"));
        d.setDiachi(rs.getString("diachi"));
        int t = rs.getInt("tinh_id"); d.setTinhId(rs.wasNull() ? null : t);
        d.setTinhTen(rs.getString("tinh_ten"));
        int q = rs.getInt("quan_id"); d.setQuanId(rs.wasNull() ? null : q);
        d.setQuanTen(rs.getString("quan_ten"));
        d.setPhuongMa(rs.getString("phuong_ma"));
        d.setPhuongTen(rs.getString("phuong_ten"));
        d.setMacdinh(rs.getBoolean("macdinh"));
        return d;
    }

    /** Mặc định đứng đầu, sau đó địa chỉ phụ mới nhất trước. */
    public List<DiaChiKhachHang> layDanhSach(String ma) {
        List<DiaChiKhachHang> ds = new ArrayList<>();
        String sql = "SELECT * FROM diachi_khachhang WHERE makhachhang = ? ORDER BY macdinh DESC, id DESC";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, ma);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) { ds.add(doc(rs)); }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public int dem(String ma) {
        try (Connection conn = dbconnect.getConnection();
                PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM diachi_khachhang WHERE makhachhang = ?")) {
            ps.setString(1, ma);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) { return rs.getInt(1); }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    private static void setInt(PreparedStatement ps, int i, Integer v) throws SQLException {
        if (v == null) { ps.setNull(i, Types.INTEGER); } else { ps.setInt(i, v); }
    }

    private static void boMacDinh(Connection conn, String ma) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("UPDATE diachi_khachhang SET macdinh = 0 WHERE makhachhang = ? AND macdinh = 1")) {
            ps.setString(1, ma);
            ps.executeUpdate();
        }
    }

    private static int demTrong(Connection conn, String ma) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM diachi_khachhang WHERE makhachhang = ?")) {
            ps.setString(1, ma);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() ? rs.getInt(1) : 0; }
        }
    }

    /** Thêm địa chỉ. Địa chỉ đầu tiên của khách luôn là mặc định. Trả về id mới, hoặc -1 nếu lỗi. */
    public int them(DiaChiKhachHang d) {
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                boolean macDinh = d.isMacdinh() || demTrong(conn, d.getMakhachhang()) == 0;
                if (macDinh) { boMacDinh(conn, d.getMakhachhang()); }
                String sql = "INSERT INTO diachi_khachhang (makhachhang, hoten, sodienthoai, diachi, tinh_id, tinh_ten, quan_id, quan_ten, phuong_ma, phuong_ten, macdinh) "
                        + "VALUES (?,?,?,?,?,?,?,?,?,?,?)";
                try (PreparedStatement ps = conn.prepareStatement(sql, java.sql.Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, d.getMakhachhang());
                    ps.setString(2, d.getHoten());
                    ps.setString(3, d.getSodienthoai());
                    ps.setString(4, d.getDiachi());
                    setInt(ps, 5, d.getTinhId());
                    ps.setString(6, d.getTinhTen());
                    setInt(ps, 7, d.getQuanId());
                    ps.setString(8, d.getQuanTen());
                    ps.setString(9, d.getPhuongMa());
                    ps.setString(10, d.getPhuongTen());
                    ps.setBoolean(11, macDinh);
                    ps.executeUpdate();
                    int id = -1;
                    try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) { id = rs.getInt(1); } }
                    conn.commit();
                    return id;
                }
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    /** Sửa địa chỉ (mặc định hay phụ đều sửa được). d.isMacdinh()=true -> đổi sang làm mặc định. */
    public boolean sua(DiaChiKhachHang d) {
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                if (d.isMacdinh()) { boMacDinh(conn, d.getMakhachhang()); }
                String sql = "UPDATE diachi_khachhang SET hoten=?, sodienthoai=?, diachi=?, tinh_id=?, tinh_ten=?, quan_id=?, quan_ten=?, phuong_ma=?, phuong_ten=?"
                        + (d.isMacdinh() ? ", macdinh=1" : "") + " WHERE id=? AND makhachhang=?";
                int n;
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, d.getHoten());
                    ps.setString(2, d.getSodienthoai());
                    ps.setString(3, d.getDiachi());
                    setInt(ps, 4, d.getTinhId());
                    ps.setString(5, d.getTinhTen());
                    setInt(ps, 6, d.getQuanId());
                    ps.setString(7, d.getQuanTen());
                    ps.setString(8, d.getPhuongMa());
                    ps.setString(9, d.getPhuongTen());
                    ps.setInt(10, d.getId());
                    ps.setString(11, d.getMakhachhang());
                    n = ps.executeUpdate();
                }
                if (n == 0) { conn.rollback(); return false; }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean datMacDinh(String ma, int id) {
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                boMacDinh(conn, ma);
                int n;
                try (PreparedStatement ps = conn.prepareStatement("UPDATE diachi_khachhang SET macdinh = 1 WHERE id = ? AND makhachhang = ?")) {
                    ps.setInt(1, id);
                    ps.setString(2, ma);
                    n = ps.executeUpdate();
                }
                if (n == 0) { conn.rollback(); return false; }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Xóa địa chỉ; nếu xóa địa chỉ mặc định mà còn địa chỉ khác thì địa chỉ mới nhất tự lên làm mặc định. */
    public boolean xoa(String ma, int id) {
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int n;
                try (PreparedStatement ps = conn.prepareStatement("DELETE FROM diachi_khachhang WHERE id = ? AND makhachhang = ?")) {
                    ps.setInt(1, id);
                    ps.setString(2, ma);
                    n = ps.executeUpdate();
                }
                if (n == 0) { conn.rollback(); return false; }
                try (PreparedStatement ps = conn.prepareStatement(
                        "IF NOT EXISTS (SELECT 1 FROM diachi_khachhang WHERE makhachhang = ? AND macdinh = 1) "
                        + "UPDATE diachi_khachhang SET macdinh = 1 WHERE id = (SELECT TOP 1 id FROM diachi_khachhang WHERE makhachhang = ? ORDER BY id DESC)")) {
                    ps.setString(1, ma);
                    ps.setString(2, ma);
                    ps.executeUpdate();
                }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
