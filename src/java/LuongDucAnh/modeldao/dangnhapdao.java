package modeldao;

import connect.dbconnect;
import model.*;
import java.sql.*;

public class dangnhapdao {

    /**
     * Đăng nhập: kiểm tra email + mật khẩu + tài khoản chưa bị khóa, trong 1 lần query.
     * Giữ lại cho các nơi khác trong dự án còn đang gọi hàm này.
     */
    public dangkytaikhoan login(dangkytaikhoan tk) {
        // Mật khẩu có thể là PBKDF2 hoặc dạng văn bản thường cũ -> lấy theo email rồi so khớp bằng PasswordHash.
        dangkytaikhoan user = findByEmail(tk.getEmail());
        if (user != null
                && !"Đã khóa".equals(user.getTrangthai())
                && util.PasswordHash.matches(tk.getMatkhau(), user.getMatkhau())) {
            return user;
        }
        return null;
    }

    /**
     * Chỉ tìm theo email (không kèm mật khẩu).
     * Dùng để phân biệt lỗi "tài khoản không tồn tại" và "sai mật khẩu" ở servlet.
     */
    public dangkytaikhoan findByEmail(String email) {
        String sql = "SELECT * FROM dangky WHERE email=?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToUser(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private dangkytaikhoan mapResultSetToUser(ResultSet rs) throws SQLException {
        dangkytaikhoan user = new dangkytaikhoan();
        user.setEmail(rs.getString("email"));
        user.setHoten(rs.getString("hoten"));
        user.setMatkhau(rs.getString("matkhau"));
        user.setSodienthoai(rs.getString("sodienthoai"));
        user.setTrangthai(rs.getString("trangthai"));
        // Hồ sơ khách hàng (popup avatar trên Navbar): địa chỉ + ảnh đại diện + thời điểm cập nhật.
        // Đọc "nếu có cột" để đăng nhập KHÔNG bị lỗi khi chưa chạy migration_hoso_khachhang.sql.
        if (coCot(rs, "diachi")) {
            user.setDiachi(rs.getString("diachi"));
        }
        if (coCot(rs, "avatar")) {
            user.setAvatar(rs.getString("avatar"));
        }
        if (coCot(rs, "updated_at")) {
            user.setUpdatedAt(rs.getTimestamp("updated_at"));
        }
        return user;
    }

    /** Kết quả truy vấn có cột này không (so khớp không phân biệt hoa thường). */
    private static boolean coCot(ResultSet rs, String ten) throws SQLException {
        ResultSetMetaData md = rs.getMetaData();
        for (int i = 1; i <= md.getColumnCount(); i++) {
            if (ten.equalsIgnoreCase(md.getColumnLabel(i))) {
                return true;
            }
        }
        return false;
    }
}