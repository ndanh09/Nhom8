package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.ThietKeIn;

public class ThietKeInDAO {

    public static final int OK = 0;
    public static final int TRUNG = 1;
    public static final int LOI = 2;
    public static final int KHONG_TON_TAI = 3;

    public static final String DANG_BAN = "Đang bán";
    public static final String NGUNG_BAN = "Ngừng bán";

    private static final String SELECT_CO_BAN
            = "SELECT id, clb, tencauthu, soao, mua, mauao, mauchu, giain, trangthai, ngaytao FROM thietkein ";

    private ThietKeIn anhXa(ResultSet rs) throws SQLException {
        ThietKeIn t = new ThietKeIn();
        t.setId(rs.getInt("id"));
        t.setClb(rs.getString("clb"));
        t.setTencauthu(rs.getString("tencauthu"));
        t.setSoao(rs.getInt("soao"));
        t.setMua(rs.getString("mua"));
        t.setMauAo(rs.getString("mauao"));
        t.setMauChu(rs.getString("mauchu"));
        t.setGiain(rs.getInt("giain"));
        t.setTrangthai(rs.getString("trangthai"));
        t.setNgaytao(rs.getTimestamp("ngaytao"));
        return t;
    }

    /** Không cho trùng số áo trong cùng CLB và mùa giải; khi sửa thì bỏ qua chính bản ghi đó. */
    private boolean daTonTai(Connection conn, ThietKeIn t, int boQuaId) throws SQLException {
        String sql = "SELECT TOP 1 1 FROM thietkein WHERE clb = ? AND mua = ? AND soao = ? ";
        if (boQuaId > 0) {
            sql += "AND id <> ? ";
        }
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, t.getClb().trim());
            ps.setString(2, t.getMua().trim());
            ps.setInt(3, t.getSoao());
            if (boQuaId > 0) {
                ps.setInt(4, boQuaId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public List<ThietKeIn> tim(String tuKhoa, String clb, String trangThai) {
        StringBuilder sql = new StringBuilder(SELECT_CO_BAN).append("WHERE 1 = 1 ");
        List<String> thamSo = new ArrayList<>();
        if (tuKhoa != null && !tuKhoa.trim().isEmpty()) {
            sql.append("AND (tencauthu LIKE ? OR clb LIKE ? OR CAST(soao AS VARCHAR(5)) = ?) ");
            String k = tuKhoa.trim();
            thamSo.add("%" + k + "%");
            thamSo.add("%" + k + "%");
            thamSo.add(k);
        }
        if (clb != null && !clb.trim().isEmpty()) {
            sql.append("AND clb = ? ");
            thamSo.add(clb.trim());
        }
        if (trangThai != null && !trangThai.trim().isEmpty()) {
            sql.append("AND trangthai = ? ");
            thamSo.add(trangThai.trim());
        }
        sql.append("ORDER BY clb, mua DESC, soao");

        List<ThietKeIn> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < thamSo.size(); i++) {
                ps.setString(i + 1, thamSo.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(anhXa(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Danh sách mẫu đang bán để khách chọn khi chuẩn bị in áo trong giỏ hàng. */
    public List<ThietKeIn> layDangBan() {
        return tim(null, null, DANG_BAN);
    }

    /** Returns full design records for the customer catalog and cart. */
    public List<ThietKeIn> layDanhSachMauDangBan() {
        return tim(null, null, DANG_BAN);
    }

    public List<String> layDanhSachClb() {
        List<String> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT DISTINCT clb FROM thietkein ORDER BY clb");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(rs.getString(1));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    public ThietKeIn layTheoId(int id) {
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement(SELECT_CO_BAN + "WHERE id = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return anhXa(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public int them(ThietKeIn t) {
        String sql = "INSERT INTO thietkein (clb, tencauthu, soao, mua, mauao, mauchu, giain, trangthai) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = dbconnect.getConnection()) {
            if (daTonTai(conn, t, 0)) {
                return TRUNG;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, t.getClb());
                ps.setString(2, t.getTencauthu());
                ps.setInt(3, t.getSoao());
                ps.setString(4, t.getMua());
                ps.setString(5, t.getMauAo());
                ps.setString(6, t.getMauChu());
                ps.setInt(7, t.getGiain());
                ps.setString(8, t.getTrangthai());
                ps.executeUpdate();
                return OK;
            }
        } catch (SQLException e) {
            if (e.getErrorCode() == 2601 || e.getErrorCode() == 2627) {
                return TRUNG;
            }
            e.printStackTrace();
            return LOI;
        }
    }

    public int capNhat(ThietKeIn t) {
        String sql = "UPDATE thietkein SET clb = ?, tencauthu = ?, soao = ?, mua = ?, mauao = ?, mauchu = ?, giain = ?, trangthai = ? WHERE id = ?";
        try (Connection conn = dbconnect.getConnection()) {
            if (daTonTai(conn, t, t.getId())) {
                return TRUNG;
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, t.getClb());
                ps.setString(2, t.getTencauthu());
                ps.setInt(3, t.getSoao());
                ps.setString(4, t.getMua());
                ps.setString(5, t.getMauAo());
                ps.setString(6, t.getMauChu());
                ps.setInt(7, t.getGiain());
                ps.setString(8, t.getTrangthai());
                ps.setInt(9, t.getId());
                return ps.executeUpdate() > 0 ? OK : KHONG_TON_TAI;
            }
        } catch (SQLException e) {
            if (e.getErrorCode() == 2601 || e.getErrorCode() == 2627) {
                return TRUNG;
            }
            e.printStackTrace();
            return LOI;
        }
    }

    public boolean doiTrangThai(int id) {
        String sql = "UPDATE thietkein SET trangthai = CASE WHEN trangthai = N'Đang bán' THEN N'Ngừng bán' ELSE N'Đang bán' END WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean xoa(int id) {
        try (Connection conn = dbconnect.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM thietkein WHERE id = ?")) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
