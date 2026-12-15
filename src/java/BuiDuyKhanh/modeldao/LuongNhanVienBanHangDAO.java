package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;
import model.DonHangGanNhanVien;
import model.LuongNhanVienBanHang;

/**
 * DAO xử lý LƯƠNG cho nhân viên bán hàng (làm giống module lương vận chuyển).
 *
 * Quy tắc:
 *   - Lương cố định: 7.000.000đ / người / tháng.
 *   - Hoa hồng: 10% giá trị MỖI ĐƠN mà nhân viên phụ trách (donhang.emailnhanvienbanhang)
 *     và đã ở trạng thái "Đã nhận" (trangthai.tinhtrang = 2) - cùng cách tính với module
 *     Doanh thu và lương vận chuyển: giaban * soluong từng dòng sản phẩm.
 *   - Phạt đi muộn: cứ muộn đủ 30 phút bị trừ 50.000đ (xem CaLamDAO). Tiền phạt cộng dồn trong tháng
 *     và được trừ vào lương khi tổng kết tháng.
 *   - Nghỉ làm: ngày có xếp ca mà không chấm công ca nào bị trừ 1 ngày lương = Lương cố định / 26.
 *   - Tổng lương = Lương cố định + Hoa hồng - Phạt đi muộn - Trừ nghỉ làm (không âm).
 *
 * Mốc tháng/năm lấy theo trangthai.ngaymua (ngày khách đặt).
 * Đơn chưa gán nhân viên thì không ai được hoa hồng.
 */
public class LuongNhanVienBanHangDAO {

    public static final long LUONG_CO_BAN = 7_000_000L;
    public static final int TI_LE_HOA_HONG_PHAN_TRAM = 10;

    private final CaLamDAO caLamDao = new CaLamDAO();

    /** Lương 1 ngày công = lương cố định / số ngày công chuẩn (làm tròn đến đồng). */
    public static long luongMotNgay() {
        return Math.round((double) LUONG_CO_BAN / CaLamDAO.NGAY_CONG_CHUAN);
    }

    /** 10% làm tròn đến đồng, tính bằng số nguyên để không bị sai số số thực. */
    private static long tinhHoaHong(long tongHoaDon) {
        return (tongHoaDon * TI_LE_HOA_HONG_PHAN_TRAM + 50) / 100;
    }

    /** Đã chạy migration_luong_nhanvienbanhang.sql + migration_calam_chamcong.sql chưa (cột gán đơn, bảng lương, cột tienphat, bảng calam). */
    public boolean daChayMigration() {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'donhang' AND COLUMN_NAME = 'emailnhanvienbanhang') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'luongnhanvienbanhang') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'luongnhanvienbanhang' AND COLUMN_NAME = 'tienphat') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'luongnhanvienbanhang' AND COLUMN_NAME = 'tienvang') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'luongnhanvienbanhang' AND COLUMN_NAME = 'songayvang') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'calam')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) >= 6;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ------------------------------------------------------------------ TÍNH LƯƠNG

    /** Tính (real-time, CHƯA lưu DB) lương của 1 nhân viên trong 1 tháng/năm. */
    public LuongNhanVienBanHang tinhLuongTheoThang(String email, int thang, int nam) {
        LuongNhanVienBanHang l = new LuongNhanVienBanHang();
        l.setEmail(email);
        l.setThang(thang);
        l.setNam(nam);
        l.setLuongcoban(LUONG_CO_BAN);
        l.setTrangthai("Chưa chốt");
        l.setDaChot(false);

        String sql = "SELECT COUNT(DISTINCT t.madonhang) AS sodon, "
                + "ISNULL(SUM(CAST(t.giaban AS BIGINT) * t.soluong), 0) AS tonghd "
                + "FROM trangthai t JOIN donhang d ON d.madonhang = t.madonhang "
                + "WHERE d.emailnhanvienbanhang = ? AND t.tinhtrang = 2 "
                + "AND MONTH(t.ngaymua) = ? AND YEAR(t.ngaymua) = ?";

        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    l.setSodonhoanthanh(rs.getInt("sodon"));
                    l.setTonghoadon(rs.getLong("tonghd"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        long hoaHong = tinhHoaHong(l.getTonghoadon());
        long phat = caLamDao.tongPhatTheoThang(email, thang, nam);
        int ngayVang = caLamDao.soNgayVangTheoThang(email, thang, nam);
        long tienVang = ngayVang * luongMotNgay();
        l.setHoahong(hoaHong);
        l.setTienphat(phat);
        l.setSongayvang(ngayVang);
        l.setTienvang(tienVang);
        l.setTongluong(Math.max(0L, LUONG_CO_BAN + hoaHong - phat - tienVang));
        return l;
    }

    /** Nhân viên đăng ký SAU tháng đang xem thì tháng đó chưa đi làm -> không hiện dòng lương. */
    private static boolean chuaVaoLamTrongThang(String ngaydangky, int thang, int nam) {
        if (ngaydangky == null || ngaydangky.length() < 7) {
            return false;
        }
        try {
            int y = Integer.parseInt(ngaydangky.substring(0, 4));   // định dạng yyyy-MM-dd
            int m = Integer.parseInt(ngaydangky.substring(5, 7));
            return y * 12 + m > nam * 12 + thang;
        } catch (NumberFormatException e) {
            return false;
        }
    }

    /**
     * Bảng lương của TẤT CẢ nhân viên bán hàng trong 1 tháng/năm (trang admin).
     * Tháng đã CHỐT -> lấy đúng số liệu đã chốt; chưa chốt -> tạm tính real-time.
     * Tài khoản đã khóa chỉ hiện nếu tháng đó đã có bản ghi chốt (khỏi tính lương cho người đã nghỉ).
     */
    public List<LuongNhanVienBanHang> tinhLuongTatCaTheoThang(int thang, int nam, String keyword) {
        boolean coTim = keyword != null && !keyword.trim().isEmpty();
        String sqlNv = "SELECT email, hoten, ngaydangky FROM nhanvienbanhang "
                + "WHERE (trangthai <> N'Khóa' OR email IN "
                + "(SELECT email FROM luongnhanvienbanhang WHERE thang = ? AND nam = ?)) "
                + (coTim ? "AND (hoten LIKE ? OR email LIKE ?) " : "")
                + "ORDER BY hoten";

        // Đọc danh sách nhân viên xong, đóng kết nối rồi mới tính từng người (tránh giữ nhiều kết nối cùng lúc).
        List<String[]> dsNv = new ArrayList<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sqlNv)) {
            int i = 1;
            ps.setInt(i++, thang);
            ps.setInt(i++, nam);
            if (coTim) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(i++, kw);
                ps.setString(i++, kw);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    dsNv.add(new String[]{rs.getString("email"), rs.getString("hoten"), rs.getString("ngaydangky")});
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        List<LuongNhanVienBanHang> list = new ArrayList<>();
        for (String[] nv : dsNv) {
            LuongNhanVienBanHang daChot = timBanGhiDaChot(nv[0], thang, nam);
            if (daChot != null) {
                daChot.setHoten(nv[1]);
                list.add(daChot);
            } else if (!chuaVaoLamTrongThang(nv[2], thang, nam)) {
                LuongNhanVienBanHang tam = tinhLuongTheoThang(nv[0], thang, nam);
                tam.setHoten(nv[1]);
                list.add(tam);
            }
        }
        return list;
    }

    // ------------------------------------------------------------------ CHỐT / THANH TOÁN

    private LuongNhanVienBanHang anhXa(ResultSet rs) throws SQLException {
        LuongNhanVienBanHang l = new LuongNhanVienBanHang();
        l.setMaluong(rs.getInt("maluong"));
        l.setEmail(rs.getString("email"));
        l.setThang(rs.getInt("thang"));
        l.setNam(rs.getInt("nam"));
        l.setLuongcoban(rs.getLong("luongcoban"));
        l.setSodonhoanthanh(rs.getInt("sodonhoanthanh"));
        l.setTonghoadon(rs.getLong("tonghoadon"));
        l.setHoahong(rs.getLong("hoahong"));
        l.setTienphat(rs.getLong("tienphat"));
        l.setSongayvang(rs.getInt("songayvang"));
        l.setTienvang(rs.getLong("tienvang"));
        l.setTongluong(rs.getLong("tongluong"));
        l.setTrangthai(rs.getString("trangthai"));
        l.setNgaychot(rs.getTimestamp("ngaychot"));
        l.setNgaythanhtoan(rs.getTimestamp("ngaythanhtoan"));
        l.setDaChot(true);
        return l;
    }

    public LuongNhanVienBanHang timBanGhiDaChot(String email, int thang, int nam) {
        String sql = "SELECT * FROM luongnhanvienbanhang WHERE email = ? AND thang = ? AND nam = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return anhXa(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Admin "chốt lương": tính số liệu tại thời điểm hiện tại rồi lưu cố định vào bảng
     * luongnhanvienbanhang. Tháng đã chốt rồi thì không ghi đè (tránh mất số liệu nếu đã trả lương).
     */
    public boolean chotLuong(String email, int thang, int nam) {
        if (email == null || email.trim().isEmpty()) {
            return false;
        }
        if (timBanGhiDaChot(email, thang, nam) != null) {
            return true;
        }
        LuongNhanVienBanHang tinh = tinhLuongTheoThang(email, thang, nam);
        String sql = "INSERT INTO luongnhanvienbanhang "
                + "(email, thang, nam, luongcoban, sodonhoanthanh, tonghoadon, hoahong, tienphat, songayvang, tienvang, tongluong, trangthai, ngaychot) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, N'Chưa thanh toán', GETDATE())";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
            ps.setLong(4, tinh.getLuongcoban());
            ps.setInt(5, tinh.getSodonhoanthanh());
            ps.setLong(6, tinh.getTonghoadon());
            ps.setLong(7, tinh.getHoahong());
            ps.setLong(8, tinh.getTienphat());
            ps.setInt(9, tinh.getSongayvang());
            ps.setLong(10, tinh.getTienvang());
            ps.setLong(11, tinh.getTongluong());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Đánh dấu 1 bản ghi lương đã chốt là ĐÃ THANH TOÁN. */
    public boolean danhDauDaThanhToan(int maluong) {
        String sql = "UPDATE luongnhanvienbanhang SET trangthai = N'Đã thanh toán', ngaythanhtoan = GETDATE() "
                + "WHERE maluong = ? AND trangthai <> N'Đã thanh toán'";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, maluong);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // ------------------------------------------------------------------ TỰ ĐỘNG GÁN ĐƠN

    private static volatile boolean daCoCotGan = false;

    private boolean coCotGan(Connection con) {
        if (daCoCotGan) {
            return true;
        }
        try (PreparedStatement ps = con.prepareStatement("SELECT COL_LENGTH('donhang','emailnhanvienbanhang')");
                ResultSet rs = ps.executeQuery()) {
            if (rs.next() && rs.getObject(1) != null) {
                daCoCotGan = true;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return daCoCotGan;
    }

    /**
     * Chọn nhân viên phụ trách cho một đơn đặt vào thời điểm {@code thoiDiem}. Thứ tự ưu tiên:
     *   1) nhân viên đang TRONG CA và đã chấm công (đã đăng nhập trong ca),
     *   2) nhân viên đang trong ca nhưng chưa chấm công,
     *   3) nhân viên không có ca nào lúc đó,
     * rồi trong cùng nhóm ưu tiên người có ÍT đơn nhất trong tháng (chia đều hoa hồng), cuối cùng theo email.
     * Bỏ qua tài khoản bị khóa và nhân viên đã CHỐT lương tháng đó. Trả về null nếu không có ai phù hợp.
     */
    private String chonNhanVien(Connection con, Timestamp thoiDiem) throws SQLException {
        String trongCa = "EXISTS (SELECT 1 FROM calam c WHERE c.email = n.email AND c.ngay = CAST(@t AS DATE) "
                + "AND CAST(@t AS TIME(0)) BETWEEN c.giobatdau AND c.gioketthuc%s)";
        String uuTien = new CaLamDAO().daChayMigration()
                ? "CASE WHEN " + String.format(trongCa, " AND c.giovao IS NOT NULL") + " THEN 0 "
                  + "WHEN " + String.format(trongCa, "") + " THEN 1 ELSE 2 END"
                : "0";
        String sql = "DECLARE @t DATETIME = ?; "
                + "SELECT TOP 1 n.email FROM nhanvienbanhang n "
                + "WHERE n.trangthai <> N'Khóa' "
                + "AND NOT EXISTS (SELECT 1 FROM luongnhanvienbanhang l WHERE l.email = n.email "
                + "AND l.thang = MONTH(@t) AND l.nam = YEAR(@t)) "
                + "ORDER BY " + uuTien + ", "
                + "(SELECT COUNT(DISTINCT t2.madonhang) FROM donhang d JOIN trangthai t2 ON t2.madonhang = d.madonhang "
                + "WHERE d.emailnhanvienbanhang = n.email AND MONTH(t2.ngaymua) = MONTH(@t) AND YEAR(t2.ngaymua) = YEAR(@t)), "
                + "n.email";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setTimestamp(1, thoiDiem);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getString(1) : null;
            }
        }
    }

    /**
     * Gọi NGAY SAU KHI tạo đơn (cùng connection / transaction với việc đặt hàng): tự gán đơn cho nhân viên phụ trách.
     * Không bao giờ ném lỗi - không gán được thì đơn vẫn đặt bình thường (admin gán tay ở trang lương như trước).
     * @return email nhân viên được gán, hoặc null nếu không gán được.
     */
    public String tuDongGanDon(Connection con, int maDonHang) {
        try {
            if (!coCotGan(con)) {
                return null;
            }
            String email = chonNhanVien(con, new Timestamp(System.currentTimeMillis()));
            if (email == null) {
                return null;
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE donhang SET emailnhanvienbanhang = ? WHERE madonhang = ? AND emailnhanvienbanhang IS NULL")) {
                ps.setString(1, email);
                ps.setInt(2, maDonHang);
                return ps.executeUpdate() > 0 ? email : null;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    /**
     * Gán bù cho các đơn CHƯA CÓ nhân viên trong tháng/năm (đơn cũ đặt trước khi có tính năng tự động).
     * Mỗi đơn được xét theo thời điểm khách đặt (ca làm lúc đó). Đơn đã gán tay thì giữ nguyên.
     * @return số đơn đã gán, -1 nếu lỗi.
     */
    public int tuDongGanDonChuaGan(int thang, int nam) {
        String sql = "SELECT d.madonhang, MIN(t.ngaymua) AS ngaymua FROM donhang d "
                + "JOIN trangthai t ON t.madonhang = d.madonhang "
                + "WHERE d.emailnhanvienbanhang IS NULL AND MONTH(t.ngaymua) = ? AND YEAR(t.ngaymua) = ? "
                + "GROUP BY d.madonhang HAVING SUM(CASE WHEN t.tinhtrang <> 3 THEN 1 ELSE 0 END) > 0 "
                + "ORDER BY MIN(t.ngaymua), d.madonhang";
        int dem = 0;
        try (Connection con = dbconnect.getConnection()) {
            if (!coCotGan(con)) {
                return -1;
            }
            List<Object[]> ds = new ArrayList<>();
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, thang);
                ps.setInt(2, nam);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ds.add(new Object[]{rs.getInt(1), rs.getTimestamp(2)});
                    }
                }
            }
            for (Object[] o : ds) {
                String email = chonNhanVien(con, (Timestamp) o[1]);
                if (email == null) {
                    continue;
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE donhang SET emailnhanvienbanhang = ? WHERE madonhang = ? AND emailnhanvienbanhang IS NULL")) {
                    ps.setString(1, email);
                    ps.setInt(2, (Integer) o[0]);
                    dem += ps.executeUpdate();
                }
            }
            return dem;
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    // ------------------------------------------------------------------ GÁN ĐƠN CHO NHÂN VIÊN

    /**
     * Các đơn hàng (gộp theo mã đơn) đặt trong tháng/năm, kèm nhân viên đang phụ trách.
     * Ẩn đơn mà mọi sản phẩm đều đã bị hủy (không còn gì để tính hoa hồng).
     */
    public List<DonHangGanNhanVien> danhSachDonTrongThang(int thang, int nam) {
        List<DonHangGanNhanVien> list = new ArrayList<>();
        String sql = "SELECT d.madonhang, d.hoten, d.emailnhanvienbanhang, MIN(t.ngaymua) AS ngaymua, "
                + "ISNULL(SUM(CASE WHEN t.tinhtrang <> 3 THEN CAST(t.giaban AS BIGINT) * t.soluong ELSE 0 END), 0) AS tongdon, "
                + "ISNULL(SUM(CASE WHEN t.tinhtrang = 2 THEN CAST(t.giaban AS BIGINT) * t.soluong ELSE 0 END), 0) AS danhan "
                + "FROM donhang d JOIN trangthai t ON t.madonhang = d.madonhang "
                + "WHERE MONTH(t.ngaymua) = ? AND YEAR(t.ngaymua) = ? "
                + "GROUP BY d.madonhang, d.hoten, d.emailnhanvienbanhang "
                + "HAVING SUM(CASE WHEN t.tinhtrang <> 3 THEN 1 ELSE 0 END) > 0 "
                + "ORDER BY d.madonhang DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, thang);
            ps.setInt(2, nam);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DonHangGanNhanVien dh = new DonHangGanNhanVien();
                    dh.setMadonhang(rs.getInt("madonhang"));
                    dh.setHoten(rs.getString("hoten"));
                    dh.setEmailNhanVien(rs.getString("emailnhanvienbanhang"));
                    dh.setNgaymua(rs.getTimestamp("ngaymua"));
                    dh.setTongdon(rs.getLong("tongdon"));
                    dh.setDanhan(rs.getLong("danhan"));
                    list.add(dh);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private boolean daChot(Connection con, String email, int thang, int nam) throws SQLException {
        if (email == null) {
            return false;
        }
        String sql = "SELECT 1 FROM luongnhanvienbanhang WHERE email = ? AND thang = ? AND nam = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /**
     * Gán đơn hàng cho nhân viên bán hàng (emailMoi rỗng = bỏ gán).
     *
     * @return null nếu thành công, ngược lại là thông báo lỗi để hiện cho admin.
     * Không cho đổi nếu nhân viên cũ hoặc mới đã được CHỐT lương tháng của đơn đó
     * (số liệu đã chốt không đổi theo, đổi gán sẽ làm lệch lương).
     */
    public String ganNhanVien(int maDonHang, String emailMoi) {
        String moi = (emailMoi == null || emailMoi.trim().isEmpty()) ? null : emailMoi.trim();

        try (Connection con = dbconnect.getConnection()) {
            // Đơn có tồn tại không, đang gán cho ai, thuộc tháng nào.
            String cu = null;
            Timestamp ngay = null;
            String sqlDon = "SELECT d.emailnhanvienbanhang AS cu, MIN(t.ngaymua) AS ngaymua "
                    + "FROM donhang d JOIN trangthai t ON t.madonhang = d.madonhang "
                    + "WHERE d.madonhang = ? GROUP BY d.emailnhanvienbanhang";
            try (PreparedStatement ps = con.prepareStatement(sqlDon)) {
                ps.setInt(1, maDonHang);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "Không tìm thấy đơn hàng #ORD-" + maDonHang + ".";
                    }
                    cu = rs.getString("cu");
                    ngay = rs.getTimestamp("ngaymua");
                }
            }

            if (moi == null ? cu == null : moi.equals(cu)) {
                return null;   // không có gì thay đổi
            }

            if (moi != null) {
                String sqlNv = "SELECT trangthai FROM nhanvienbanhang WHERE email = ?";
                try (PreparedStatement ps = con.prepareStatement(sqlNv)) {
                    ps.setString(1, moi);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            return "Không tìm thấy nhân viên bán hàng " + moi + ".";
                        }
                        if ("Khóa".equals(rs.getString("trangthai"))) {
                            return "Tài khoản " + moi + " đang bị khóa nên không thể gán đơn.";
                        }
                    }
                }
            }

            if (ngay != null) {
                Calendar cal = Calendar.getInstance();
                cal.setTimeInMillis(ngay.getTime());
                int thang = cal.get(Calendar.MONTH) + 1;
                int nam = cal.get(Calendar.YEAR);
                if (daChot(con, cu, thang, nam) || daChot(con, moi, thang, nam)) {
                    return "Lương tháng " + thang + "/" + nam + " của nhân viên liên quan đã được chốt nên không đổi gán đơn #ORD-" + maDonHang + " được nữa.";
                }
            }

            String sqlUpd = "UPDATE donhang SET emailnhanvienbanhang = ? WHERE madonhang = ?";
            try (PreparedStatement ps = con.prepareStatement(sqlUpd)) {
                if (moi == null) {
                    ps.setNull(1, java.sql.Types.NVARCHAR);
                } else {
                    ps.setString(1, moi);
                }
                ps.setInt(2, maDonHang);
                return ps.executeUpdate() > 0 ? null : "Không cập nhật được đơn #ORD-" + maDonHang + ".";
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Có lỗi khi gán đơn hàng. Kiểm tra đã chạy migration_luong_nhanvienbanhang.sql chưa.";
        }
    }
}
