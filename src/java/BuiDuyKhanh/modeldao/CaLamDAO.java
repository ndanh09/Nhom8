package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.CaLam;
import model.TongHopChamCong;

/**
 * Chia ca làm, chấm công và phạt đi muộn cho nhân viên bán hàng.
 *
 * Quy tắc phạt: cứ muộn đủ 30 phút bị trừ 50.000đ (muộn 30-59p = 50k, 60-89p = 100k...).
 * Muộn dưới 30 phút chỉ được ghi nhận, không bị phạt. Tiền phạt cộng dồn trong tháng và
 * được trừ vào lương khi admin chốt lương (xem LuongNhanVienBanHangDAO).
 *
 * Giờ lấy theo múi giờ của máy chủ chạy Tomcat. Giờ/ngày được truyền xuống SQL dạng chuỗi
 * rồi CAST để tránh driver đổi TIME thành DATETIME làm so sánh sai.
 */
public class CaLamDAO {

    public static final long TIEN_PHAT_MOI_BUOC = 50_000L;
    public static final int BUOC_PHUT = 30;

    // ------------------------------------------------------------------ QUY TẮC PHẠT

    /** Số phút muộn (làm tròn xuống, không âm). */
    public static int tinhPhutMuon(LocalDateTime batDau, LocalDateTime gioVao) {
        long p = Duration.between(batDau, gioVao).toMinutes();
        return p > 0 ? (int) p : 0;
    }

    /** Cứ đủ 30 phút muộn = 50.000đ. */
    public static long tinhTienPhat(int phutMuon) {
        return (phutMuon / BUOC_PHUT) * TIEN_PHAT_MOI_BUOC;
    }

    // ------------------------------------------------------------------ TIỆN ÍCH

    private static String gio(LocalTime t) {
        return String.format("%02d:%02d:00", t.getHour(), t.getMinute());
    }

    private CaLam anhXa(ResultSet rs) throws SQLException {
        CaLam c = new CaLam();
        c.setMacalam(rs.getInt("macalam"));
        c.setEmail(rs.getString("email"));
        c.setNgay(java.sql.Date.valueOf(LocalDate.parse(rs.getString("ngay").substring(0, 10))));
        c.setGiobatdau(Time.valueOf(LocalTime.parse(rs.getString("giobatdau")).withSecond(0).withNano(0)));
        c.setGioketthuc(Time.valueOf(LocalTime.parse(rs.getString("gioketthuc")).withSecond(0).withNano(0)));
        c.setGhichu(rs.getString("ghichu"));
        c.setGiovao(rs.getTimestamp("giovao"));
        c.setPhutmuon(rs.getInt("phutmuon"));
        c.setTienphat(rs.getLong("tienphat"));
        try {
            c.setHoten(rs.getString("hoten"));
        } catch (SQLException e) {
            // truy vấn không join bảng nhân viên
        }
        return c;
    }

    /** Đã chạy migration_calam_chamcong.sql chưa (có bảng calam + cột luongnhanvienbanhang.tienphat). */
    public boolean daChayMigration() {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'calam') + "
                + "(SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'luongnhanvienbanhang' AND COLUMN_NAME = 'tienphat')";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) >= 2;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Lương tháng của nhân viên đã chốt chưa (đã chốt thì không đổi ca/tiền phạt của tháng đó nữa). */
    private boolean daChotLuong(Connection con, String email, LocalDate ngay) {
        String sql = "SELECT 1 FROM luongnhanvienbanhang WHERE email = ? AND thang = ? AND nam = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, ngay.getMonthValue());
            ps.setInt(3, ngay.getYear());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            return false;   // chưa có bảng lương -> coi như chưa chốt
        }
    }

    private static String loiDaChot(LocalDate ngay) {
        return "Lương tháng " + ngay.getMonthValue() + "/" + ngay.getYear()
                + " của nhân viên này đã được chốt nên không thể thay đổi ca của tháng đó.";
    }

    /** Ca mới/ca sửa có trùng giờ với ca khác của cùng nhân viên trong ngày không. */
    private boolean biTrung(Connection con, String email, LocalDate ngay, LocalTime bd, LocalTime kt, int boQua)
            throws SQLException {
        String sql = "SELECT 1 FROM calam WHERE email = ? AND ngay = CAST(? AS DATE) AND macalam <> ? "
                + "AND giobatdau < CAST(? AS TIME(0)) AND gioketthuc > CAST(? AS TIME(0))";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, ngay.toString());
            ps.setInt(3, boQua);
            ps.setString(4, gio(kt));
            ps.setString(5, gio(bd));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private static String kiemTraGio(LocalTime bd, LocalTime kt) {
        if (bd == null || kt == null) {
            return "Vui lòng nhập giờ bắt đầu và giờ kết thúc.";
        }
        if (!kt.isAfter(bd)) {
            return "Giờ kết thúc phải sau giờ bắt đầu (ca không được qua nửa đêm).";
        }
        return null;
    }

    // ------------------------------------------------------------------ ĐỌC

    public CaLam timTheoId(int macalam) {
        String sql = "SELECT c.*, n.hoten FROM calam c LEFT JOIN nhanvienbanhang n ON n.email = c.email WHERE c.macalam = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, macalam);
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

    /** Các ca trong khoảng [tu, den] (tính cả 2 đầu), lọc theo nhân viên nếu email khác rỗng. */
    public List<CaLam> danhSach(LocalDate tu, LocalDate den, String email) {
        List<CaLam> list = new ArrayList<>();
        boolean coEmail = email != null && !email.trim().isEmpty();
        String sql = "SELECT c.*, n.hoten FROM calam c LEFT JOIN nhanvienbanhang n ON n.email = c.email "
                + "WHERE c.ngay >= CAST(? AS DATE) AND c.ngay <= CAST(? AS DATE) "
                + (coEmail ? "AND c.email = ? " : "")
                + "ORDER BY c.ngay, c.giobatdau, n.hoten";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, tu.toString());
            ps.setString(2, den.toString());
            if (coEmail) {
                ps.setString(3, email.trim());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(anhXa(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ------------------------------------------------------------------ CHIA CA / SỬA GIỜ

    /** @return null nếu thành công, ngược lại là thông báo lỗi cho admin. */
    public String themCa(String email, LocalDate ngay, LocalTime bd, LocalTime kt, String ghichu) {
        if (email == null || email.trim().isEmpty() || ngay == null) {
            return "Vui lòng chọn nhân viên và ngày làm.";
        }
        String loiGio = kiemTraGio(bd, kt);
        if (loiGio != null) {
            return loiGio;
        }
        email = email.trim();
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement("SELECT trangthai FROM nhanvienbanhang WHERE email = ?")) {
                ps.setString(1, email);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return "Không tìm thấy nhân viên " + email + ".";
                    }
                    if ("Khóa".equals(rs.getString("trangthai"))) {
                        return "Tài khoản " + email + " đang bị khóa nên không thể chia ca.";
                    }
                }
            }
            if (daChotLuong(con, email, ngay)) {
                return loiDaChot(ngay);
            }
            if (biTrung(con, email, ngay, bd, kt, 0)) {
                return "Nhân viên đã có ca khác trùng giờ trong ngày " + ngay + ".";
            }
            String sql = "INSERT INTO calam (email, ngay, giobatdau, gioketthuc, ghichu) "
                    + "VALUES (?, CAST(? AS DATE), CAST(? AS TIME(0)), CAST(? AS TIME(0)), ?)";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, email);
                ps.setString(2, ngay.toString());
                ps.setString(3, gio(bd));
                ps.setString(4, gio(kt));
                String gc = ghichu == null ? "" : ghichu.trim();
                ps.setString(5, gc.isEmpty() ? null : (gc.length() > 200 ? gc.substring(0, 200) : gc));
                return ps.executeUpdate() > 0 ? null : "Không thêm được ca làm.";
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Có lỗi khi chia ca. Kiểm tra đã chạy migration_calam_chamcong.sql chưa.";
        }
    }

    /**
     * Sửa ngày/giờ của 1 ca. Nếu ca đã chấm công thì phạt được TÍNH LẠI theo giờ bắt đầu mới
     * (VD admin dời ca muộn hơn thì hết bị phạt), và không được đổi ngày.
     *
     * @return null nếu thành công, ngược lại là thông báo lỗi.
     */
    public String suaGio(int macalam, LocalDate ngay, LocalTime bd, LocalTime kt) {
        String loiGio = kiemTraGio(bd, kt);
        if (loiGio != null) {
            return loiGio;
        }
        CaLam ca = timTheoId(macalam);
        if (ca == null) {
            return "Không tìm thấy ca làm.";
        }
        if (ngay == null) {
            ngay = ca.getNgayLocal();
        }
        if (ca.isDaChamCong() && !ngay.equals(ca.getNgayLocal())) {
            return "Ca đã chấm công nên không đổi ngày được. Hãy xóa ca và tạo ca mới.";
        }
        try (Connection con = dbconnect.getConnection()) {
            if (daChotLuong(con, ca.getEmail(), ca.getNgayLocal()) || daChotLuong(con, ca.getEmail(), ngay)) {
                return loiDaChot(ca.getNgayLocal());
            }
            if (biTrung(con, ca.getEmail(), ngay, bd, kt, macalam)) {
                return "Giờ mới bị trùng với ca khác của nhân viên trong ngày " + ngay + ".";
            }
            int phutMuon = ca.getPhutmuon();
            long tienPhat = ca.getTienphat();
            if (ca.isDaChamCong()) {
                phutMuon = tinhPhutMuon(LocalDateTime.of(ngay, bd), ca.getGiovao().toLocalDateTime());
                tienPhat = tinhTienPhat(phutMuon);
            }
            String sql = "UPDATE calam SET ngay = CAST(? AS DATE), giobatdau = CAST(? AS TIME(0)), "
                    + "gioketthuc = CAST(? AS TIME(0)), phutmuon = ?, tienphat = ? WHERE macalam = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, ngay.toString());
                ps.setString(2, gio(bd));
                ps.setString(3, gio(kt));
                ps.setInt(4, phutMuon);
                ps.setLong(5, tienPhat);
                ps.setInt(6, macalam);
                return ps.executeUpdate() > 0 ? null : "Không cập nhật được ca làm.";
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Có lỗi khi cập nhật ca làm.";
        }
    }

    /**
     * Thêm giờ (deltaPhut > 0) hoặc bớt giờ (deltaPhut < 0) cho ca: dời GIỜ KẾT THÚC.
     *
     * @return null nếu thành công, ngược lại là thông báo lỗi.
     */
    public String dieuChinhGio(int macalam, int deltaPhut) {
        CaLam ca = timTheoId(macalam);
        if (ca == null) {
            return "Không tìm thấy ca làm.";
        }
        if (deltaPhut == 0) {
            return "Số phút thêm/bớt phải khác 0.";
        }
        LocalDateTime ketMoi = ca.getThoiDiemKetThuc().plusMinutes(deltaPhut);
        if (!ketMoi.toLocalDate().equals(ca.getNgayLocal())) {
            return "Giờ kết thúc mới vượt qua nửa đêm, không hợp lệ.";
        }
        String loi = suaGio(macalam, ca.getNgayLocal(), ca.getGiobatdau().toLocalTime(), ketMoi.toLocalTime());
        if (loi != null && loi.startsWith("Giờ kết thúc phải sau")) {
            return "Bớt " + Math.abs(deltaPhut) + " phút thì ca không còn thời lượng. Hãy xóa ca nếu muốn hủy.";
        }
        return loi;
    }

    /** Xóa ca (ca đã chấm công bị xóa thì tiền phạt của ca đó cũng mất theo). */
    public String xoaCa(int macalam) {
        CaLam ca = timTheoId(macalam);
        if (ca == null) {
            return "Không tìm thấy ca làm.";
        }
        try (Connection con = dbconnect.getConnection()) {
            if (daChotLuong(con, ca.getEmail(), ca.getNgayLocal())) {
                return loiDaChot(ca.getNgayLocal());
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM calam WHERE macalam = ?")) {
                ps.setInt(1, macalam);
                return ps.executeUpdate() > 0 ? null : "Không xóa được ca làm.";
            }
        } catch (Exception e) {
            e.printStackTrace();
            return "Có lỗi khi xóa ca làm.";
        }
    }

    // ------------------------------------------------------------------ CHẤM CÔNG

    /**
     * Gọi ngay sau khi nhân viên đăng nhập thành công. Tìm ca hôm nay chưa chấm công và CHƯA KẾT THÚC
     * (ca sớm nhất), ghi giờ vào, tính phút muộn và tiền phạt.
     *
     * Không bao giờ ném lỗi ra ngoài để việc chấm công không làm hỏng đăng nhập.
     *
     * @return ca vừa được chấm công, hoặc null nếu hôm nay không có ca nào cần chấm công.
     */
    public CaLam chamCongKhiDangNhap(String email) {
        if (email == null || email.trim().isEmpty()) {
            return null;
        }
        LocalDateTime now = LocalDateTime.now();
        String sql = "SELECT * FROM calam WHERE email = ? AND ngay = CAST(? AS DATE) AND giovao IS NULL ORDER BY giobatdau";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setString(2, now.toLocalDate().toString());
            CaLam chon = null;
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    CaLam c = anhXa(rs);
                    if (c.getThoiDiemKetThuc().isAfter(now)) {   // ca đã kết thúc thì bỏ qua (vắng)
                        chon = c;
                        break;
                    }
                }
            }
            if (chon == null) {
                return null;
            }
            int phutMuon = tinhPhutMuon(chon.getThoiDiemBatDau(), now);
            long tienPhat = tinhTienPhat(phutMuon);
            // "giovao IS NULL" trong WHERE: 2 lần đăng nhập cùng lúc cũng chỉ chấm công/phạt 1 lần.
            String upd = "UPDATE calam SET giovao = ?, phutmuon = ?, tienphat = ? WHERE macalam = ? AND giovao IS NULL";
            try (PreparedStatement pu = con.prepareStatement(upd)) {
                pu.setTimestamp(1, Timestamp.valueOf(now));
                pu.setInt(2, phutMuon);
                pu.setLong(3, tienPhat);
                pu.setInt(4, chon.getMacalam());
                if (pu.executeUpdate() <= 0) {
                    return null;
                }
            }
            chon.setGiovao(Timestamp.valueOf(now));
            chon.setPhutmuon(phutMuon);
            chon.setTienphat(tienPhat);
            return chon;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // ------------------------------------------------------------------ TỔNG HỢP / TIỀN PHẠT

    /** Số ngày công chuẩn của 1 tháng, dùng để chia lương cố định ra lương 1 ngày (đổi số này nếu quy chế khác). */
    public static final int NGAY_CONG_CHUAN = 26;

    /**
     * Số NGÀY NGHỈ LÀM của 1 nhân viên trong tháng: ngày có được xếp ca, mọi ca trong ngày đã kết thúc
     * mà không ca nào được chấm công. Ngày chưa tới / ca còn đang diễn ra thì chưa tính là nghỉ.
     */
    public int soNgayVangTheoThang(String email, int thang, int nam) {
        String sql = "SELECT COUNT(*) FROM (SELECT ngay FROM calam WHERE email = ? AND MONTH(ngay) = ? AND YEAR(ngay) = ? "
                + "GROUP BY ngay HAVING COUNT(giovao) = 0 AND MAX(CASE WHEN gioketthuc > giobatdau "
                + "THEN CAST(ngay AS DATETIME) + CAST(gioketthuc AS DATETIME) "
                + "ELSE DATEADD(DAY, 1, CAST(ngay AS DATETIME)) + CAST(gioketthuc AS DATETIME) END) < GETDATE()) x";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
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

    /** Tổng tiền phạt đi muộn của 1 nhân viên trong tháng (dùng khi tính/chốt lương). */
    public long tongPhatTheoThang(String email, int thang, int nam) {
        String sql = "SELECT ISNULL(SUM(tienphat), 0) FROM calam WHERE email = ? AND MONTH(ngay) = ? AND YEAR(ngay) = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setInt(2, thang);
            ps.setInt(3, nam);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0L;
    }

    /** Bảng tổng hợp ca/chấm công/phạt của mọi nhân viên trong tháng (khóa tài khoản chỉ hiện nếu có ca trong tháng). */
    public List<TongHopChamCong> tongHopTheoThang(int thang, int nam) {
        Map<String, TongHopChamCong> map = new LinkedHashMap<>();

        String sqlNv = "SELECT email, hoten FROM nhanvienbanhang WHERE trangthai <> N'Khóa' "
                + "OR email IN (SELECT email FROM calam WHERE MONTH(ngay) = ? AND YEAR(ngay) = ?) ORDER BY hoten";
        String sqlCa = "SELECT * FROM calam WHERE MONTH(ngay) = ? AND YEAR(ngay) = ?";
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(sqlNv)) {
                ps.setInt(1, thang);
                ps.setInt(2, nam);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        TongHopChamCong t = new TongHopChamCong();
                        t.setEmail(rs.getString("email"));
                        t.setHoten(rs.getString("hoten"));
                        map.put(t.getEmail(), t);
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(sqlCa)) {
                ps.setInt(1, thang);
                ps.setInt(2, nam);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        CaLam c = anhXa(rs);
                        TongHopChamCong t = map.get(c.getEmail());
                        if (t == null) {
                            continue;
                        }
                        t.setSoCa(t.getSoCa() + 1);
                        t.setTongPhat(t.getTongPhat() + c.getTienphat());
                        if (c.isDaChamCong()) {
                            t.setSoDaChamCong(t.getSoDaChamCong() + 1);
                            t.setTongPhutMuon(t.getTongPhutMuon() + c.getPhutmuon());
                            if (c.getPhutmuon() > 0) {
                                t.setSoLanMuon(t.getSoLanMuon() + 1);
                            }
                        } else if ("VANG".equals(c.getTrangThaiCc())) {
                            t.setSoVang(t.getSoVang() + 1);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>(map.values());
    }
}
