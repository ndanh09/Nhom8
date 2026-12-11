package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.HashMap;
import java.util.Map;

/**
 * Thống kê của TỪNG tài khoản khách hàng cho trang Quản trị viên (/qtv). Khóa map = email viết thường.
 * Mỗi phần tử int[4]:
 *   [0] số sản phẩm đã đặt   : tổng số lượng các dòng đơn chưa bị hủy (trangthai.tinhtrang <> 3)
 *   [1] số sản phẩm hoàn lại : tổng số lượng các dòng có yêu cầu đổi/trả ĐÃ DUYỆT (doitra.trangthai = DA_DUYET)
 *   [2] số lần khiếu nại     : số khiếu nại khách đã gửi (khieunai)
 *   [3] số lần bị khóa       : số dòng loai = KHOA trong lichsu_vipham (khóa tự động do đủ cảnh cáo + khóa thủ công của admin)
 * Mỗi thống kê chạy riêng, thiếu bảng nào thì thống kê đó = 0, trang vẫn hiển thị bình thường.
 */
public class KhachHangThongKeDAO {

    private static void gom(Map<String, int[]> kq, int viTri, String sql) {
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String email = rs.getString(1);
                if (email == null) {
                    continue;
                }
                kq.computeIfAbsent(email.trim().toLowerCase(), k -> new int[4])[viTri] = rs.getInt(2);
            }
        } catch (Exception e) {
            e.printStackTrace();   // thiếu bảng / cột -> bỏ qua thống kê này
        }
    }

    public Map<String, int[]> thongKe() {
        Map<String, int[]> kq = new HashMap<>();
        gom(kq, 0, "SELECT makhachhang, SUM(soluong) FROM trangthai WHERE tinhtrang <> 3 GROUP BY makhachhang");
        gom(kq, 1, "SELECT d.makhachhang, SUM(t.soluong) FROM doitra d JOIN trangthai t ON t.matrangthai = d.matrangthai "
                + "WHERE d.trangthai = 'DA_DUYET' GROUP BY d.makhachhang");
        gom(kq, 2, "SELECT makhachhang, COUNT(*) FROM khieunai GROUP BY makhachhang");
        gom(kq, 3, "SELECT email, COUNT(*) FROM lichsu_vipham WHERE loai = 'KHOA' GROUP BY email");
        return kq;
    }
}
