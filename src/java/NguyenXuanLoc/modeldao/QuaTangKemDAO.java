package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.QuaTangKem;

public class QuaTangKemDAO {
    private QuaTangKem map(ResultSet rs) throws SQLException {
        QuaTangKem q = new QuaTangKem();
        q.setId(rs.getInt("id"));
        q.setTenQua(rs.getString("tenqua"));
        q.setMoTa(rs.getString("mota"));
        q.setSoLuongTon(rs.getInt("soluongton"));
        q.setGiaTri(rs.getInt("giatri"));
        q.setDonHangToiThieu(rs.getInt("donhangtoithieu"));
        q.setSoLuongMuaToiThieu(rs.getInt("soluongmuatoithieu"));
        q.setNgayBatDau(rs.getDate("ngaybatdau"));
        q.setNgayKetThuc(rs.getDate("ngayketthuc"));
        q.setTrangThai(rs.getBoolean("trangthai"));
        q.setNgayTao(rs.getDate("ngaytao"));
        return q;
    }

    public ArrayList<QuaTangKem> danhSach(String keyword, String trangThai) {
        ArrayList<QuaTangKem> ds = new ArrayList<>();
        boolean coTuKhoa = keyword != null && !keyword.trim().isEmpty();
        boolean locTrangThai = "1".equals(trangThai) || "0".equals(trangThai);
        String sql = "SELECT * FROM dbo.quatangkem WHERE (" + (coTuKhoa ? "tenqua LIKE ? OR mota LIKE ?" : "1=1")
                + ") AND (" + (locTrangThai ? "trangthai = ?" : "1=1") + ") ORDER BY ngaytao DESC, id DESC";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            int i = 1;
            if (coTuKhoa) {
                String q = "%" + keyword.trim() + "%";
                ps.setString(i++, q); ps.setString(i++, q);
            }
            if (locTrangThai) ps.setBoolean(i, "1".equals(trangThai));
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) ds.add(map(rs)); }
        } catch (Exception e) { e.printStackTrace(); }
        return ds;
    }

    public QuaTangKem layTheoId(int id) {
        String sql = "SELECT * FROM dbo.quatangkem WHERE id = ?";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return map(rs); }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public boolean them(QuaTangKem q) {
        String sql = "INSERT INTO dbo.quatangkem (tenqua,mota,soluongton,giatri,donhangtoithieu,soluongmuatoithieu,ngaybatdau,ngayketthuc,trangthai) VALUES (?,?,?,?,?,?,?,?,?)";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, q, 1);
            return ps.executeUpdate() == 1;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean sua(QuaTangKem q) {
        String sql = "UPDATE dbo.quatangkem SET tenqua=?,mota=?,soluongton=?,giatri=?,donhangtoithieu=?,soluongmuatoithieu=?,ngaybatdau=?,ngayketthuc=?,trangthai=? WHERE id=?";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            bind(ps, q, 1); ps.setInt(10, q.getId());
            return ps.executeUpdate() == 1;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    private void bind(PreparedStatement ps, QuaTangKem q, int i) throws SQLException {
        ps.setString(i++, q.getTenQua()); ps.setString(i++, q.getMoTa());
        ps.setInt(i++, q.getSoLuongTon()); ps.setInt(i++, q.getGiaTri()); ps.setInt(i++, q.getDonHangToiThieu());
        ps.setInt(i++, q.getSoLuongMuaToiThieu());
        ps.setDate(i++, q.getNgayBatDau()); ps.setDate(i++, q.getNgayKetThuc()); ps.setBoolean(i, q.isTrangThai());
    }

    /** Quà phù hợp nhất đang còn tồn, theo điều kiện số lượng và giá trị đơn hàng. */
    public QuaTangKem layQuaTangApDung(int soLuongMua, int tongTien) {
        String sql = "SELECT TOP 1 * FROM dbo.quatangkem WHERE trangthai=1 AND soluongton>0 "
                + "AND soluongmuatoithieu<=? AND donhangtoithieu<=? "
                + "AND (ngaybatdau IS NULL OR ngaybatdau<=CONVERT(date,GETDATE())) "
                + "AND (ngayketthuc IS NULL OR ngayketthuc>=CONVERT(date,GETDATE())) "
                + "ORDER BY soluongmuatoithieu DESC, donhangtoithieu DESC, id ASC";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, soLuongMua); ps.setInt(2, tongTien);
            try (ResultSet rs = ps.executeQuery()) { if (rs.next()) return map(rs); }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    /** Giảm tồn và lưu snapshot quà tặng vào đơn trong cùng transaction đặt hàng. */
    public boolean themQuaVaoDon(Connection c, int idQua, int maDonHang, int soLuongMua, int tongTien) throws SQLException {
        String update = "UPDATE dbo.quatangkem SET soluongton=soluongton-1 WHERE id=? AND trangthai=1 AND soluongton>0 "
                + "AND soluongmuatoithieu<=? AND donhangtoithieu<=? "
                + "AND (ngaybatdau IS NULL OR ngaybatdau<=CONVERT(date,GETDATE())) "
                + "AND (ngayketthuc IS NULL OR ngayketthuc>=CONVERT(date,GETDATE()))";
        try (PreparedStatement ps = c.prepareStatement(update)) {
            ps.setInt(1, idQua); ps.setInt(2, soLuongMua); ps.setInt(3, tongTien);
            if (ps.executeUpdate() != 1) return false;
        }
        String insert = "INSERT INTO dbo.donhang_quatangkem(madonhang,idquatang,tenqua,giatri) "
                + "SELECT ?,id,tenqua,giatri FROM dbo.quatangkem WHERE id=?";
        try (PreparedStatement ps = c.prepareStatement(insert)) {
            ps.setInt(1, maDonHang); ps.setInt(2, idQua);
            return ps.executeUpdate() == 1;
        }
    }

    public List<String> layQuaTangCuaDon(int maDonHang) {
        List<String> ds = new ArrayList<>();
        String sql = "SELECT tenqua FROM dbo.donhang_quatangkem WHERE madonhang=? ORDER BY id";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, maDonHang);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) ds.add(rs.getString(1)); }
        } catch (Exception e) { e.printStackTrace(); }
        return ds;
    }

    public boolean doiTrangThai(int id) {
        String sql = "UPDATE dbo.quatangkem SET trangthai = CASE WHEN trangthai = 1 THEN 0 ELSE 1 END WHERE id = ?";
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id); return ps.executeUpdate() == 1;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public boolean xoa(int id) {
        try (Connection c = dbconnect.getConnection(); PreparedStatement ps = c.prepareStatement("DELETE FROM dbo.quatangkem WHERE id = ?")) {
            ps.setInt(1, id); return ps.executeUpdate() == 1;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}
