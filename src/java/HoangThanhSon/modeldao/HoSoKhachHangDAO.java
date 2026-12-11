package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import model.dangkytaikhoan;

/**
 * Hồ sơ khách hàng (Hoàng Thanh Sơn): trang cá nhân / tùy chỉnh thông tin (phía khách) và
 * Quản lý thông tin khách hàng (phía Admin, CHỈ XEM).
 *
 * Dữ liệu dùng chung bảng dangky. QUY ƯỚC BẢO MẬT của lớp này:
 *   - Mọi truy vấn đều liệt kê rõ cột, KHÔNG BAO GIỜ lấy cột matkhau (không dùng SELECT *).
 *   - Nhóm hàm "Admin" (timKhachHang / demKhachHang / layChiTiet) chỉ có SELECT. Không có UPDATE/DELETE nào dành cho Admin.
 *   - Hàm UPDATE duy nhất (capNhatHoSo) nhận email lấy từ SESSION của khách, không bao giờ từ tham số URL/form.
 *
 * Các cột avatar / updated_at do migration_hoso_khachhang.sql thêm. Nếu chưa chạy migration thì các hàm
 * đọc vẫn chạy bình thường (avatar = null) để không làm hỏng trang khác; hàm ghi báo lỗi qua daCoCotHoSo().
 */
public class HoSoKhachHangDAO {

    /** Số khách mỗi trang ở trang Admin. */
    public static final int SO_DONG_MOI_TRANG = 10;

    /** Các cột hiện có của bảng dangky (chữ thường). */
    private static Set<String> cotHienCo(Connection con) throws SQLException {
        Set<String> cot = new HashSet<>();
        String sql = "SELECT name FROM sys.columns WHERE object_id = OBJECT_ID(N'dbo.dangky')";
        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                cot.add(rs.getString(1).toLowerCase());
            }
        }
        return cot;
    }

    /** Danh sách cột cho SELECT - có chủ ý KHÔNG có matkhau. Cột nào chưa tồn tại được thay bằng giá trị rỗng. */
    private static String danhSachCot(Set<String> cot) {
        return "email, hoten, sodienthoai, diachi, trangthai, "
                + (cot.contains("avatar") ? "avatar" : "CAST(NULL AS NVARCHAR(255)) AS avatar") + ", "
                + (cot.contains("updated_at") ? "updated_at" : "CAST(NULL AS DATETIME2) AS updated_at") + ", "
                + (cot.contains("diem") ? "diem" : "CAST(0 AS INT) AS diem");
    }

    private static dangkytaikhoan map(ResultSet rs) throws SQLException {
        dangkytaikhoan kh = new dangkytaikhoan();
        kh.setEmail(rs.getString("email"));
        kh.setHoten(rs.getString("hoten"));
        kh.setSodienthoai(rs.getString("sodienthoai"));
        kh.setDiachi(rs.getString("diachi"));
        kh.setTrangthai(rs.getString("trangthai"));
        kh.setAvatar(rs.getString("avatar"));
        kh.setUpdatedAt(rs.getTimestamp("updated_at"));
        kh.setDiem(rs.getInt("diem"));
        // matkhau luôn null
        return kh;
    }

    /** Bảng dangky đã có đủ 2 cột avatar + updated_at (đã chạy migration_hoso_khachhang.sql) chưa. */
    public boolean daCoCotHoSo() {
        try (Connection con = dbconnect.getConnection()) {
            Set<String> cot = cotHienCo(con);
            return cot.contains("avatar") && cot.contains("updated_at");
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================================================
    //  PHÍA KHÁCH
    // =====================================================================

    /** Hồ sơ của 1 khách theo email (không có mật khẩu). null nếu không có. */
    public dangkytaikhoan layHoSo(String email) {
        if (email == null || email.trim().isEmpty()) {
            return null;
        }
        try (Connection con = dbconnect.getConnection()) {
            String sql = "SELECT " + danhSachCot(cotHienCo(con)) + " FROM dangky WHERE email = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, email.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return map(rs);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Cập nhật hồ sơ của CHÍNH khách đó. Email là khóa chính nên chỉ dùng làm điều kiện WHERE, không bao giờ bị sửa
     * (nhờ vậy không làm lệch khóa ngoại tới đơn hàng, giỏ hàng, đánh giá, điểm thưởng, đổi trả).
     * Không đụng tới matkhau / trangthai / diem.
     *
     * @param avatarMoi tên file ảnh mới; null = giữ nguyên ảnh hiện tại
     * @return true nếu đúng 1 dòng được cập nhật (tài khoản bị khóa thì không được cập nhật)
     */
    public boolean capNhatHoSo(String email, String hoten, String sodienthoai, String diachi, String avatarMoi) {
        String sql = "UPDATE dangky SET hoten = ?, sodienthoai = ?, diachi = ?, "
                + (avatarMoi != null ? "avatar = ?, " : "")
                + "updated_at = SYSDATETIME() "
                + "WHERE email = ? AND (trangthai IS NULL OR trangthai <> N'Đã khóa')";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            ps.setString(i++, hoten);
            ps.setString(i++, sodienthoai);
            ps.setString(i++, diachi);
            if (avatarMoi != null) {
                ps.setString(i++, avatarMoi);
            }
            ps.setString(i, email);
            return ps.executeUpdate() == 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // =====================================================================
    //  PHÍA ADMIN - CHỈ SELECT
    // =====================================================================

    /** Thoát ký tự đặc biệt của LIKE (dùng với ESCAPE '\'). */
    private static String thoatLike(String s) {
        return s.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_").replace("[", "\\[");
    }

    private static final String DK_TIM_KIEM
            = " WHERE (hoten LIKE ? ESCAPE '\\' OR email LIKE ? ESCAPE '\\' OR sodienthoai LIKE ? ESCAPE '\\') ";

    private static boolean coTuKhoa(String keyword) {
        return keyword != null && !keyword.trim().isEmpty();
    }

    /** Tổng số khách khớp từ khóa (tìm theo họ tên, email, số điện thoại). */
    public int demKhachHang(String keyword) {
        boolean coKw = coTuKhoa(keyword);
        String sql = "SELECT COUNT(*) FROM dangky" + (coKw ? DK_TIM_KIEM : "");
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (coKw) {
                String kw = "%" + thoatLike(keyword.trim()) + "%";
                ps.setString(1, kw);
                ps.setString(2, kw);
                ps.setString(3, kw);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * 1 trang khách (SO_DONG_MOI_TRANG dòng/trang), người mới cập nhật hồ sơ xếp trước.
     *
     * @param trang số trang bắt đầu từ 1
     */
    public List<dangkytaikhoan> timKhachHang(String keyword, int trang) {
        List<dangkytaikhoan> list = new ArrayList<>();
        boolean coKw = coTuKhoa(keyword);
        if (trang < 1) {
            trang = 1;
        }
        try (Connection con = dbconnect.getConnection()) {
            Set<String> cot = cotHienCo(con);
            String order = cot.contains("updated_at")
                    ? " ORDER BY CASE WHEN updated_at IS NULL THEN 1 ELSE 0 END, updated_at DESC, hoten, email "
                    : " ORDER BY hoten, email ";
            String sql = "SELECT " + danhSachCot(cot) + " FROM dangky" + (coKw ? DK_TIM_KIEM : "")
                    + order + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                int i = 1;
                if (coKw) {
                    String kw = "%" + thoatLike(keyword.trim()) + "%";
                    ps.setString(i++, kw);
                    ps.setString(i++, kw);
                    ps.setString(i++, kw);
                }
                ps.setInt(i++, (trang - 1) * SO_DONG_MOI_TRANG);
                ps.setInt(i, SO_DONG_MOI_TRANG);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        list.add(map(rs));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Chi tiết 1 khách cho Admin (chỉ SELECT, không có mật khẩu). */
    public dangkytaikhoan layChiTiet(String email) {
        return layHoSo(email);
    }
}
