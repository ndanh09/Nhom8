package NguyenXuanLoc.modeldao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import NguyenXuanLoc.model.LichSuDiem;
import connect.dbconnect;

public class DiemThuongDao {

    public static final long TIEN_MOI_DIEM = 10000;

    public static final long GIA_TRI_MOT_DIEM = 1000;

    public static final String LOAI_CONG = "CONG";
    public static final String LOAI_TRU = "TRU";

    private static Connection layKetNoi() throws SQLException {
        Connection conn = dbconnect.getConnection();
        if (conn == null) {
            throw new SQLException("Không kết nối được database");
        }
        return conn;
    }

    public static int tinhDiemTichLuy(long tienThanhToan) {
        if (tienThanhToan <= 0) {
            return 0;
        }
        return (int) (tienThanhToan / TIEN_MOI_DIEM);
    }

    public static long tinhTienGiam(int diem) {
        if (diem <= 0) {
            return 0;
        }
        return (long) diem * GIA_TRI_MOT_DIEM;
    }

    public static int soDiemToiDaDung(int soDu, long tongTien) {
        if (soDu <= 0 || tongTien <= 0) {
            return 0;
        }
        long theoTien = tongTien / GIA_TRI_MOT_DIEM;
        return (int) Math.min(soDu, theoTien);
    }

    public static int laySoDu(Connection conn, String email) throws SQLException {
        String sql = "SELECT diem FROM dangky WHERE email = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    public static int laySoDu(String email) throws SQLException {
        try (Connection conn = layKetNoi()) {
            return laySoDu(conn, email);
        }
    }

    public static List<LichSuDiem> layLichSu(String email) throws SQLException {
        String sql = "SELECT id, makhachhang, madonhang, matrangthai, loai, sodiem, ngay, ghichu "
                + "FROM lichsudiem WHERE makhachhang = ? ORDER BY id DESC";
        List<LichSuDiem> ds = new ArrayList<>();
        try (Connection conn = layKetNoi();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int dh = rs.getInt("madonhang");
                    Integer madonhang = rs.wasNull() ? null : dh;
                    int tt = rs.getInt("matrangthai");
                    Integer matrangthai = rs.wasNull() ? null : tt;
                    ds.add(new LichSuDiem(
                            rs.getInt("id"),
                            rs.getString("makhachhang"),
                            madonhang,
                            matrangthai,
                            rs.getString("loai"),
                            rs.getInt("sodiem"),
                            rs.getTimestamp("ngay"),
                            rs.getString("ghichu")));
                }
            }
        }
        return ds;
    }

    public static void congDiem(Connection conn, String email, Integer madonhang,
                                Integer matrangthai, int soDiem, String ghiChu) throws SQLException {
        if (soDiem <= 0) {
            return;
        }
        String sql = "UPDATE dangky SET diem = diem + ? WHERE email = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, soDiem);
            ps.setString(2, email);
            if (ps.executeUpdate() == 0) {
                throw new SQLException("Không tìm thấy khách hàng " + email);
            }
        }
        ghiLichSu(conn, email, madonhang, matrangthai, LOAI_CONG, soDiem, ghiChu);
    }

    public static boolean truDiem(Connection conn, String email, Integer madonhang,
                                  Integer matrangthai, int soDiem, String ghiChu) throws SQLException {
        if (soDiem <= 0) {
            return true;
        }
        String sql = "UPDATE dangky SET diem = diem - ? WHERE email = ? AND diem >= ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, soDiem);
            ps.setString(2, email);
            ps.setInt(3, soDiem);
            if (ps.executeUpdate() == 0) {
                return false;
            }
        }
        ghiLichSu(conn, email, madonhang, matrangthai, LOAI_TRU, soDiem, ghiChu);
        return true;
    }

    public static int thuHoiDiem(Connection conn, String email, Integer madonhang,
                                 Integer matrangthai, int soDiem, String ghiChu) throws SQLException {
        if (soDiem <= 0) {
            return 0;
        }
        int soDu = 0;
        String sqlDoc = "SELECT diem FROM dangky WITH (UPDLOCK, ROWLOCK) WHERE email = ?";
        try (PreparedStatement ps = conn.prepareStatement(sqlDoc)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    soDu = rs.getInt(1);
                }
            }
        }
        int thuHoi = Math.min(soDu, soDiem);
        if (thuHoi <= 0) {
            return 0;
        }
        String sql = "UPDATE dangky SET diem = diem - ? WHERE email = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, thuHoi);
            ps.setString(2, email);
            ps.executeUpdate();
        }
        ghiLichSu(conn, email, madonhang, matrangthai, LOAI_TRU, thuHoi, ghiChu);
        return thuHoi;
    }

    public static boolean dungDiemChoDon(String email, int madonhang, int soDiem) throws SQLException {
        if (soDiem <= 0) {
            return true;
        }
        try (Connection conn = layKetNoi()) {
            conn.setAutoCommit(false);
            try {
                if (!truDiem(conn, email, madonhang, null, soDiem, "Dùng điểm thanh toán đơn #" + madonhang)) {
                    conn.rollback();
                    return false;
                }
                String sql = "UPDATE donhang SET diemdung = ?, sotiengiamdiem = ? WHERE madonhang = ?";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, soDiem);
                    ps.setInt(2, (int) tinhTienGiam(soDiem));
                    ps.setInt(3, madonhang);
                    ps.executeUpdate();
                }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public static boolean dungDiemChoDon(Connection conn, String email, int madonhang, int soDiem) throws SQLException {
        if (soDiem <= 0) {
            return true;
        }
        if (!truDiem(conn, email, madonhang, null, soDiem, "Dùng điểm thanh toán đơn #" + madonhang)) {
            return false;
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE donhang SET diemdung=?,sotiengiamdiem=? WHERE madonhang=?")) {
            ps.setInt(1, soDiem);
            ps.setInt(2, (int) tinhTienGiam(soDiem));
            ps.setInt(3, madonhang);
            return ps.executeUpdate() == 1;
        }
    }

    public static void hoanDiemDatHangLoi(String email, int madonhang, int soDiem) throws SQLException {
        if (soDiem <= 0) {
            return;
        }
        try (Connection conn = layKetNoi()) {
            conn.setAutoCommit(false);
            try {
                congDiem(conn, email, madonhang, null, soDiem,
                        "Hoàn điểm do đặt hàng thất bại (đơn #" + madonhang + ")");
                conn.commit();
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public static int congDiemKhiNhanHang(Connection conn, String email, int madonhang,
                                          int matrangthai, long tienThucTra) throws SQLException {
        int diem = tinhDiemTichLuy(tienThucTra);
        if (diem <= 0) {
            return 0;
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "UPDATE trangthai SET diemduoccong = ? WHERE matrangthai = ?")) {
            ps.setInt(1, diem);
            ps.setInt(2, matrangthai);
            ps.executeUpdate();
        }
        congDiem(conn, email, madonhang, matrangthai, diem,
                "Cộng điểm khi nhận hàng đơn #" + madonhang);
        return diem;
    }

    public static void xuLyDiemKhiHuy(Connection conn, int madonhang, int matrangthai) throws SQLException {
        String email = null;
        int diemDaCong = 0;
        String sqlDong = "SELECT makhachhang, diemduoccong FROM trangthai WITH (UPDLOCK, ROWLOCK) WHERE matrangthai = ?";
        try (PreparedStatement ps = conn.prepareStatement(sqlDong)) {
            ps.setInt(1, matrangthai);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    email = rs.getString(1);
                    diemDaCong = rs.getInt(2);
                }
            }
        }
        if (email == null) {
            return;
        }

        if (diemDaCong > 0) {
            thuHoiDiem(conn, email, madonhang, matrangthai, diemDaCong,
                    "Thu hồi điểm do hoàn trả/hủy đơn #" + madonhang);
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE trangthai SET diemduoccong = 0 WHERE matrangthai = ?")) {
                ps.setInt(1, matrangthai);
                ps.executeUpdate();
            }
        }
    }

    private static void ghiLichSu(Connection conn, String email, Integer madonhang,
                                  Integer matrangthai, String loai, int soDiem,
                                  String ghiChu) throws SQLException {
        String sql = "INSERT INTO lichsudiem (makhachhang, madonhang, matrangthai, loai, sodiem, ghichu) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            setIntHoacNull(ps, 2, madonhang);
            setIntHoacNull(ps, 3, matrangthai);
            ps.setString(4, loai);
            ps.setInt(5, soDiem);
            ps.setString(6, ghiChu);
            ps.executeUpdate();
        }
    }

    private static void setIntHoacNull(PreparedStatement ps, int viTri, Integer giaTri) throws SQLException {
        if (giaTri == null) {
            ps.setNull(viTri, Types.INTEGER);
        } else {
            ps.setInt(viTri, giaTri);
        }
    }
}
