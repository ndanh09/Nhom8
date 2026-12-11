package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;
import model.GioHang;
import model.LoaiAo;

/**
 * LOẠI ÁO: dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in tên và số.
 * Cấu hình (tên, phụ thu, bật / tắt) nằm ở bảng loaiao; xem migration_loaiao.sql.
 * Phụ thu luôn lấy lại từ DB ở server, không tin dữ liệu form gửi lên.
 */
public class LoaiAoDAO {

    public static final int CHUC_DANH_TOI_DA = 30;
    private static final Pattern CHUC_DANH_HOP_LE = Pattern.compile("^[\\p{L} .'\\-]+$");

    /**
     * @return chức danh đã chuẩn hóa (gọn khoảng trắng); "" nếu để trống; null nếu KHÔNG hợp lệ.
     */
    public static String chuanHoaChucDanh(String s) {
        if (s == null) {
            return "";
        }
        s = s.trim().replaceAll("\\s+", " ");
        if (s.isEmpty()) {
            return "";
        }
        if (s.length() > CHUC_DANH_TOI_DA || !CHUC_DANH_HOP_LE.matcher(s).matches()) {
            return null;
        }
        return s;
    }

    private static LoaiAo doc(ResultSet rs) throws java.sql.SQLException {
        LoaiAo l = new LoaiAo();
        l.setMa(rs.getString("ma"));
        l.setTen(rs.getString("ten"));
        l.setMota(rs.getString("mota"));
        l.setPhuthu(rs.getInt("phuthu"));
        l.setTrangthai(rs.getBoolean("trangthai"));
        l.setThutu(rs.getInt("thutu"));
        return l;
    }

    /** Các loại đang bán, đúng thứ tự hiển thị. */
    public ArrayList<LoaiAo> layDangBan() {
        ArrayList<LoaiAo> ds = new ArrayList<>();
        String sql = "SELECT ma, ten, mota, phuthu, trangthai, thutu FROM loaiao WHERE trangthai = 1 ORDER BY thutu, ma";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(doc(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();   // chưa chạy migration_loaiao.sql -> giỏ hàng vẫn dùng được, chỉ ẩn phần loại áo
        }
        return ds;
    }

    public LoaiAo layTheoMa(String ma) {
        if (ma == null || ma.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT ma, ten, mota, phuthu, trangthai, thutu FROM loaiao WHERE ma = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ma.trim());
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

    /**
     * Kiểm tra giỏ hàng ĐÃ CHỌN ngay trước khi tạo đơn: loại áo còn bán, phụ thu còn đúng,
     * và nội dung in khớp quy tắc của loại (ban huấn luyện: tên + chức danh, không số; không in: không in gì).
     *
     * @return null nếu ổn; ngược lại là câu báo lỗi để hiện ở giỏ hàng.
     */
    public String kiemTraTruocKhiDat(List<GioHang> ds) {
        if (ds == null) {
            return null;
        }
        Map<String, LoaiAo> cache = new HashMap<>();
        for (GioHang item : ds) {
            if (!item.isCoLoai()) {
                continue;
            }
            String ma = item.getLoaiao();
            LoaiAo l = cache.containsKey(ma) ? cache.get(ma) : layTheoMa(ma);
            cache.put(ma, l);
            String sp = item.getMasanpham();
            if (l == null || !l.isTrangthai()) {
                return "Loại áo \"" + LoaiAo.tenTheoMa(ma) + "\" của sản phẩm " + sp
                        + " hiện không còn được bán. Vui lòng bỏ loại áo ở dòng này rồi chọn lại.";
            }
            if (l.getPhuthu() != item.getPhuthuloai()) {
                return "Phụ thu \"" + l.getTen() + "\" của sản phẩm " + sp
                        + " vừa thay đổi. Vui lòng chọn lại loại áo ở dòng này để cập nhật giá.";
            }
            if (LoaiAo.BAN_HUAN_LUYEN.equals(ma)) {
                boolean coTen = item.getTenin() != null && !item.getTenin().isEmpty();
                boolean coSo = item.getSoin() != null && !item.getSoin().isEmpty();
                boolean coChucDanh = item.getChucdanh() != null && !item.getChucdanh().isEmpty();
                if (!coTen || !coChucDanh) {
                    return "Áo ban huấn luyện (" + sp + ") cần có tên in và chức danh.";
                }
                if (coSo) {
                    return "Áo ban huấn luyện (" + sp + ") không in số áo. Vui lòng bỏ số in ở dòng này.";
                }
            } else if (LoaiAo.KHONG_IN.equals(ma) && item.isCoIn()) {
                return "Áo không in tên và số (" + sp + ") đang có nội dung in. Vui lòng bỏ in hoặc đổi loại áo.";
            }
        }
        return null;
    }
}
