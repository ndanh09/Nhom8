package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.ThongBaoKhach;
import util.BaoCaoSchema;

/**
 * Thông báo hiển thị TRỰC TIẾP trong tài khoản khách hàng (bảng thongbao_khachhang):
 * chuông thông báo ở thanh menu + trang /thongbao.
 *
 * Mọi hàm đọc đều an toàn khi database chưa chạy migration_baocao_danhgia.sql: trả về 0 / danh sách rỗng.
 */
public class ThongBaoDAO {

    public static final int KICH_THUOC_TRANG = 10;

    public static final String LOAI_CANH_CAO = "CANH_CAO";
    public static final String LOAI_KHOA = "KHOA_TAI_KHOAN";
    public static final String LOAI_MO_KHOA = "MO_KHOA";
    public static final String LOAI_HE_THONG = "HE_THONG";

    private static String cat(String s, int toiDa) {
        if (s == null) {
            return null;
        }
        return s.length() <= toiDa ? s : s.substring(0, toiDa);
    }

    private static ThongBaoKhach doc(ResultSet rs) throws SQLException {
        ThongBaoKhach t = new ThongBaoKhach();
        t.setMaThongBao(rs.getInt("mathongbao"));
        t.setEmail(rs.getString("email"));
        t.setLoai(rs.getString("loai"));
        t.setTieuDe(rs.getString("tieude"));
        t.setNoiDung(rs.getString("noidung"));
        int dg = rs.getInt("madanhgia");
        t.setMaDanhGia(rs.wasNull() ? null : Integer.valueOf(dg));
        t.setDaDoc(rs.getBoolean("dadoc"));
        t.setNgayTao(rs.getTimestamp("ngaytao"));
        return t;
    }

    /** Thêm 1 thông báo bằng CHÍNH kết nối (transaction) của DAO gọi, để thông báo và nghiệp vụ cùng thành công / cùng hủy. */
    public static void them(Connection con, String email, String loai, String tieuDe, String noiDung, Integer maDanhGia)
            throws SQLException {
        String sql = "INSERT INTO thongbao_khachhang (email, loai, tieude, noidung, madanhgia) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, loai);
            ps.setString(3, cat(tieuDe, 200));
            ps.setString(4, cat(noiDung, 1000));
            if (maDanhGia == null) {
                ps.setNull(5, Types.INTEGER);
            } else {
                ps.setInt(5, maDanhGia);
            }
            ps.executeUpdate();
        }
    }

    /** Số thông báo chưa đọc của khách. */
    public int demChuaDoc(String email) {
        if (email == null || email.trim().isEmpty() || !BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        String sql = "SELECT COUNT(*) FROM thongbao_khachhang WHERE email = ? AND dadoc = 0";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /** Tổng số thông báo của khách (phân trang). */
    public int demTatCa(String email) {
        if (email == null || email.trim().isEmpty() || !BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        String sql = "SELECT COUNT(*) FROM thongbao_khachhang WHERE email = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /** Thông báo của khách, mới nhất trước. trang đánh số từ 1. */
    public ArrayList<ThongBaoKhach> layTrang(String email, int trang, int kichThuoc) {
        ArrayList<ThongBaoKhach> ds = new ArrayList<>();
        if (email == null || email.trim().isEmpty() || !BaoCaoSchema.daCaiDat()) {
            return ds;
        }
        if (trang < 1) {
            trang = 1;
        }
        if (kichThuoc < 1) {
            kichThuoc = KICH_THUOC_TRANG;
        }
        String sql = "SELECT mathongbao, email, loai, tieude, noidung, madanhgia, dadoc, ngaytao "
                + "FROM thongbao_khachhang WHERE email = ? "
                + "ORDER BY ngaytao DESC, mathongbao DESC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setInt(2, (trang - 1) * kichThuoc);
            ps.setInt(3, kichThuoc);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(doc(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** n thông báo mới nhất (cho chuông thông báo ở thanh menu). */
    public ArrayList<ThongBaoKhach> layMoiNhat(String email, int n) {
        return layTrang(email, 1, n);
    }

    /** Đánh dấu đã đọc các thông báo có mã trong danh sách - chỉ của đúng khách này. */
    public int danhDauDaDoc(String email, List<Integer> maThongBao) {
        if (email == null || email.trim().isEmpty() || maThongBao == null || maThongBao.isEmpty()
                || !BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        StringBuilder in = new StringBuilder();
        for (int i = 0; i < maThongBao.size(); i++) {
            in.append(i == 0 ? "?" : ", ?");
        }
        String sql = "UPDATE thongbao_khachhang SET dadoc = 1 WHERE email = ? AND dadoc = 0 AND mathongbao IN (" + in + ")";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            for (int i = 0; i < maThongBao.size(); i++) {
                ps.setInt(i + 2, maThongBao.get(i));
            }
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /** Đánh dấu TẤT CẢ thông báo của khách là đã đọc. */
    public int danhDauTatCaDaDoc(String email) {
        if (email == null || email.trim().isEmpty() || !BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        String sql = "UPDATE thongbao_khachhang SET dadoc = 1 WHERE email = ? AND dadoc = 0";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}
