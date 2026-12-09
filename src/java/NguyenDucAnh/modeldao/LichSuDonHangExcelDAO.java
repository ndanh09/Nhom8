package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import model.LichSuDonHangExcel;

public class LichSuDonHangExcelDAO {

    private static final String DON_HANG_SQL
            = "SELECT d.madonhang, t.matrangthai, COALESCE(d.ngaydat, t.ngaymua) AS ngaydat, "
            + "t.masanpham, COALESCE(NULLIF(LTRIM(RTRIM(nd.tensanpham)), N''), t.masanpham) AS tensanpham, "
            + "t.kichco, t.soluong, t.giaban, COALESCE(NULLIF(d.tongtiensaugiam, 0), d.tongtien, "
            + "CAST(t.giaban AS BIGINT) * t.soluong, 0) AS tongdon, "
            + "d.phuongthucthanhtoan, "
            + "LTRIM(RTRIM(COALESCE(d.diachi, N'') + CASE "
            + "WHEN NULLIF(LTRIM(RTRIM(d.tinhthanh)), N'') IS NULL THEN N'' "
            + "ELSE N', ' + d.tinhthanh END)) AS diachigiaohang, t.tinhtrang "
            + "FROM donhang d "
            + "LEFT JOIN trangthai t ON t.madonhang = d.madonhang AND t.makhachhang = d.makhachhang "
            + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
            + "WHERE d.makhachhang = ? "
            + "ORDER BY d.madonhang DESC, t.matrangthai ASC";

    private static final String DON_HANG_CU_SQL
            = "SELECT t.madonhang, t.matrangthai, t.ngaymua AS ngaydat, t.masanpham, "
            + "COALESCE(NULLIF(LTRIM(RTRIM(nd.tensanpham)), N''), t.masanpham) AS tensanpham, "
            + "t.kichco, t.soluong, t.giaban, CAST(t.giaban AS BIGINT) * t.soluong AS tongdon, "
            + "CAST(NULL AS NVARCHAR(200)) AS phuongthucthanhtoan, "
            + "CAST(N'' AS NVARCHAR(500)) AS diachigiaohang, t.tinhtrang "
            + "FROM trangthai t "
            + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
            + "WHERE t.makhachhang = ? AND NOT EXISTS ("
            + "SELECT 1 FROM donhang d WHERE d.madonhang = t.madonhang AND d.makhachhang = t.makhachhang) "
            + "ORDER BY t.madonhang DESC, t.matrangthai ASC";

    public List<LichSuDonHangExcel> layLichSuDonHang(String emailKhachHang) throws SQLException {
        if (emailKhachHang == null || emailKhachHang.trim().isEmpty()) {
            throw new IllegalArgumentException("Email khách hàng không hợp lệ.");
        }

        List<LichSuDonHangExcel> donHang = new ArrayList<>();
        try (Connection connection = dbconnect.getConnection()) {
            if (connection == null) {
                throw new SQLException("Không thể kết nối cơ sở dữ liệu.");
            }
            napDonHang(connection, DON_HANG_SQL, emailKhachHang, donHang);
            napDonHang(connection, DON_HANG_CU_SQL, emailKhachHang, donHang);
        }
        return donHang;
    }

    public Optional<Map<Integer, String>> layTrangThaiThanhToan(String emailKhachHang)
            throws SQLException {
        if (emailKhachHang == null || emailKhachHang.trim().isEmpty()) {
            throw new IllegalArgumentException("Email khách hàng không hợp lệ.");
        }
        Map<Integer, String> trangThaiTheoDon = new LinkedHashMap<>();
        try (Connection connection = dbconnect.getConnection()) {
            if (connection == null) {
                throw new SQLException("Không thể kết nối cơ sở dữ liệu.");
            }
            try (PreparedStatement statement = connection.prepareStatement(
                    "SELECT CASE WHEN OBJECT_ID('dbo.thanhtoan_online', 'U') IS NULL THEN 0 ELSE 1 END");
                    ResultSet result = statement.executeQuery()) {
                if (!result.next()) {
                    throw new SQLException("Không xác định được trạng thái cấu hình thanh toán.");
                }
                if (result.getInt(1) == 0) {
                    return Optional.empty();
                }
            }

            String sql = "SELECT g.madonhang, g.trangthai "
                    + "FROM dbo.thanhtoan_online g "
                    + "JOIN dbo.donhang d ON d.madonhang = g.madonhang "
                    + "WHERE d.makhachhang = ? "
                    + "ORDER BY g.mathanhtoan DESC";
            try (PreparedStatement statement = connection.prepareStatement(sql)) {
                statement.setString(1, emailKhachHang);
                try (ResultSet result = statement.executeQuery()) {
                    while (result.next()) {
                        String trangThai = result.getString("trangthai");
                        if (trangThai != null) {
                            trangThaiTheoDon.putIfAbsent(result.getInt("madonhang"), trangThai);
                        }
                    }
                }
            }
        }
        return Optional.of(trangThaiTheoDon);
    }

    private void napDonHang(Connection connection, String sql, String emailKhachHang,
            List<LichSuDonHangExcel> donHang) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, emailKhachHang);
            try (ResultSet results = statement.executeQuery()) {
                while (results.next()) {
                    int maTrangThai = results.getInt("matrangthai");
                    java.sql.Timestamp ngayDat = results.getTimestamp("ngaydat");
                    donHang.add(new LichSuDonHangExcel(
                            results.getInt("madonhang"),
                            maTrangThai,
                            ngayDat == null ? null : new java.util.Date(ngayDat.getTime()),
                            results.getString("masanpham"),
                            results.getString("tensanpham"),
                            results.getString("kichco"),
                            results.getInt("soluong"),
                            results.getLong("giaban"),
                            results.getLong("tongdon"),
                            results.getString("phuongthucthanhtoan"),
                            results.getString("diachigiaohang"),
                            results.getInt("tinhtrang")));
                }
            }
        }
    }
}
