package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.KhieuNai;
import model.TrangThai;

/**
 * Khiếu nại đơn hàng.
 *
 * Phía khách: gửi khiếu nại cho đơn đang giao / đã giao (tinhtrang 1, 2, 4) của chính mình, xem lại kết quả.
 * Phía quản lý (QUANLY, trong luồng Quản lý sản phẩm): xem danh sách, lọc, thống kê, xử lý.
 *
 * Vòng đời: Chờ xử lý -> Đang xử lý -> Đã giải quyết | Từ chối. Hai trạng thái cuối là kết thúc (không sửa nữa).
 * Mỗi đơn chỉ có 1 khiếu nại chưa kết thúc tại một thời điểm.
 * Khiếu nại chỉ GHI NHẬN hướng xử lý; không tự đổi trạng thái đơn hay hoàn kho (làm ở "Cập nhật trạng thái đơn hàng").
 */
public class KhieuNaiDAO {

    public static final String CHO = "Chờ xử lý";
    public static final String DANG = "Đang xử lý";
    public static final String XONG = "Đã giải quyết";
    public static final String TU_CHOI = "Từ chối";

    public static final String[] LOAI = {
        "Hàng lỗi / hư hỏng", "Sai sản phẩm hoặc sai size", "Giao thiếu hàng",
        "Giao chậm", "Thái độ phục vụ", "Khác"
    };
    public static final String[] HUONG_XU_LY = {
        "Hoàn tiền", "Đổi hàng", "Tặng mã giảm giá", "Giải thích, không áp dụng"
    };

    private static final String SELECT_KN =
            "SELECT k.makhieunai, k.madonhang, k.makhachhang, k.masanpham, k.tensanpham, k.loai, k.noidung, "
            + "k.hinhanh, k.trangthai, k.huongxuly, k.phanhoi, k.nguoixuly, k.ngaytao, k.ngayxuly, "
            + "d.hoten, d.sodienthoai "
            + "FROM khieunai k LEFT JOIN donhang d ON d.madonhang = k.madonhang ";

    // ------------------------------------------------------------------ tiện ích

    private static String ngayGio(Timestamp t) {
        return t == null ? "" : t.toString().substring(0, 16);
    }

    private static String vanBan(String s) {
        return s == null ? "" : s;
    }

    private static java.sql.Date docNgay(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        try {
            return java.sql.Date.valueOf(LocalDate.parse(s.trim()));
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    private static void gan(PreparedStatement ps, List<Object> thamSo) throws SQLException {
        int i = 1;
        for (Object o : thamSo) {
            if (o instanceof java.sql.Date) {
                ps.setDate(i++, (java.sql.Date) o);
            } else if (o instanceof Integer) {
                ps.setInt(i++, (Integer) o);
            } else {
                ps.setString(i++, String.valueOf(o));
            }
        }
    }

    private KhieuNai doc(ResultSet rs) throws SQLException {
        KhieuNai k = new KhieuNai();
        k.setMakhieunai(rs.getInt("makhieunai"));
        k.setMadonhang(rs.getInt("madonhang"));
        k.setMakhachhang(rs.getString("makhachhang"));
        k.setMasanpham(vanBan(rs.getString("masanpham")));
        k.setTensanpham(vanBan(rs.getString("tensanpham")));
        k.setLoai(rs.getString("loai"));
        k.setNoidung(rs.getString("noidung"));
        k.setHinhanh(vanBan(rs.getString("hinhanh")));
        k.setTrangthai(rs.getString("trangthai"));
        k.setHuongxuly(vanBan(rs.getString("huongxuly")));
        k.setPhanhoi(vanBan(rs.getString("phanhoi")));
        k.setNguoixuly(vanBan(rs.getString("nguoixuly")));
        k.setNgaytao(ngayGio(rs.getTimestamp("ngaytao")));
        k.setNgayxuly(ngayGio(rs.getTimestamp("ngayxuly")));
        k.setHoten(vanBan(rs.getString("hoten")));
        k.setSodienthoai(vanBan(rs.getString("sodienthoai")));
        return k;
    }

    /** Mã lọc trên địa chỉ -> trạng thái trong DB (tránh đưa chữ có dấu lên URL). */
    public static String trangThaiTuMa(String ma) {
        if ("cho".equals(ma)) {
            return CHO;
        }
        if ("dang".equals(ma)) {
            return DANG;
        }
        if ("xong".equals(ma)) {
            return XONG;
        }
        if ("tuchoi".equals(ma)) {
            return TU_CHOI;
        }
        return null;
    }

    // ------------------------------------------------------------------ phía khách

    /**
     * Các đơn của khách có thể khiếu nại (có ít nhất 1 dòng đang giao / đã giao / đã nhận).
     * Mỗi phần tử là 1 Map: madonhang (Integer), ngaydat (String), tong (Long),
     * dong (List của Map ma/ten/size), daCoKhieuNai (Boolean: đơn đang có khiếu nại chưa xử lý xong).
     */
    public List<Map<String, Object>> layDonCoTheKhieuNai(String email) {
        Map<Integer, Map<String, Object>> theoDon = new LinkedHashMap<>();
        String sql = "SELECT d.madonhang, d.ngaydat, d.tongtien, d.tongtiensaugiam, "
                + "t.masanpham, nd.tensanpham, t.kichco "
                + "FROM donhang d JOIN trangthai t ON t.madonhang = d.madonhang "
                + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
                + "WHERE d.makhachhang = ? AND t.tinhtrang IN (1, 2, 4) "
                + "ORDER BY d.madonhang DESC, t.matrangthai";
        String sqlMo = "SELECT DISTINCT madonhang FROM khieunai WHERE makhachhang = ? AND trangthai IN (?, ?)";
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, email);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int ma = rs.getInt("madonhang");
                        Map<String, Object> don = theoDon.get(ma);
                        if (don == null) {
                            don = new LinkedHashMap<>();
                            don.put("madonhang", ma);
                            don.put("ngaydat", ngayGio(rs.getTimestamp("ngaydat")));
                            int sauGiam = rs.getInt("tongtiensaugiam");
                            don.put("tong", (long) (sauGiam > 0 ? sauGiam : rs.getInt("tongtien")));
                            don.put("dong", new ArrayList<Map<String, String>>());
                            don.put("daCoKhieuNai", Boolean.FALSE);
                            theoDon.put(ma, don);
                        }
                        @SuppressWarnings("unchecked")
                        List<Map<String, String>> dong = (List<Map<String, String>>) don.get("dong");
                        String masp = rs.getString("masanpham");
                        boolean trung = false;
                        for (Map<String, String> d : dong) {
                            if (d.get("ma").equals(masp)) {
                                trung = true;
                            }
                        }
                        if (!trung) {
                            Map<String, String> d = new LinkedHashMap<>();
                            d.put("ma", masp);
                            String ten = rs.getString("tensanpham");
                            d.put("ten", ten == null ? masp : ten);
                            d.put("size", vanBan(rs.getString("kichco")));
                            dong.add(d);
                        }
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(sqlMo)) {
                ps.setString(1, email);
                ps.setString(2, CHO);
                ps.setString(3, DANG);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> don = theoDon.get(rs.getInt(1));
                        if (don != null) {
                            don.put("daCoKhieuNai", Boolean.TRUE);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new ArrayList<>(theoDon.values());
    }

    /** Các khiếu nại của khách, mới nhất trước. */
    public List<KhieuNai> layCuaKhach(String email) {
        List<KhieuNai> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_KN + "WHERE k.makhachhang = ? ORDER BY k.ngaytao DESC, k.makhieunai DESC")) {
            ps.setString(1, email);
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

    /**
     * Khách gửi khiếu nại (1 giao dịch). Kiểm tra: đơn thuộc khách, đơn đã/đang giao, sản phẩm (nếu chọn) thuộc đơn,
     * đơn chưa có khiếu nại nào chưa xử lý xong.
     *
     * @return mã khiếu nại mới
     * @throws IllegalArgumentException không đủ điều kiện gửi (thông báo hiển thị cho khách); không ghi gì
     * @throws SQLException             lỗi cơ sở dữ liệu; không ghi gì
     */
    public int taoKhieuNai(String email, int madonhang, String masanpham, String loai, String noidung,
                           String hinhanh) throws SQLException {
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            con.setAutoCommit(false);

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT 1 FROM donhang WHERE madonhang = ? AND makhachhang = ?")) {
                ps.setInt(1, madonhang);
                ps.setString(2, email);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new IllegalArgumentException("Không tìm thấy đơn hàng này trong tài khoản của bạn.");
                    }
                }
            }

            Map<String, String> dong = new LinkedHashMap<>();   // masanpham -> tên, chỉ các dòng đang giao / đã giao
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT t.masanpham, nd.tensanpham FROM trangthai t "
                    + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
                    + "WHERE t.madonhang = ? AND t.tinhtrang IN (1, 2, 4)")) {
                ps.setInt(1, madonhang);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        String ma = rs.getString(1);
                        String ten = rs.getString(2);
                        dong.put(ma, ten == null ? ma : ten);
                    }
                }
            }
            if (dong.isEmpty()) {
                throw new IllegalArgumentException("Chỉ khiếu nại được đơn đang giao hoặc đã giao. "
                        + "Đơn này chưa giao, đã bị hủy hoặc đã hoàn trả.");
            }

            String maSp = (masanpham == null || masanpham.trim().isEmpty()) ? null : masanpham.trim();
            String tenSp = null;
            if (maSp != null) {
                if (!dong.containsKey(maSp)) {
                    throw new IllegalArgumentException("Sản phẩm bạn chọn không thuộc đơn hàng này.");
                }
                tenSp = dong.get(maSp);
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT COUNT(*) FROM khieunai WITH (UPDLOCK, HOLDLOCK) "
                    + "WHERE madonhang = ? AND trangthai IN (?, ?)")) {
                ps.setInt(1, madonhang);
                ps.setString(2, CHO);
                ps.setString(3, DANG);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        throw new IllegalArgumentException("Đơn này đang có khiếu nại chưa xử lý xong. "
                                + "Vui lòng chờ cửa hàng phản hồi trước khi gửi khiếu nại mới.");
                    }
                }
            }

            int id;
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO khieunai (madonhang, makhachhang, masanpham, tensanpham, loai, noidung, hinhanh, trangthai) "
                    + "VALUES (?,?,?,?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
                ps.setInt(1, madonhang);
                ps.setString(2, email);
                ps.setString(3, maSp);
                ps.setString(4, tenSp);
                ps.setString(5, loai);
                ps.setString(6, noidung);
                ps.setString(7, (hinhanh == null || hinhanh.isEmpty()) ? null : hinhanh);
                ps.setString(8, CHO);
                ps.executeUpdate();
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (!rs.next()) {
                        throw new SQLException("Không lấy được mã khiếu nại vừa tạo");
                    }
                    id = rs.getInt(1);
                }
            }
            con.commit();
            return id;
        } catch (SQLException | RuntimeException e) {
            rollback(con);
            throw e;
        } finally {
            dong(con);
        }
    }

    // ------------------------------------------------------------------ phía quản lý

    /**
     * Danh sách cho trang quản lý: khiếu nại chưa xử lý xếp trước, rồi mới nhất trước.
     *
     * @param tuNgay  từ ngày gửi (yyyy-MM-dd, rỗng = bỏ qua)
     * @param denNgay đến ngày gửi
     * @param loai    đúng loại khiếu nại (rỗng = bỏ qua)
     * @param maTT    cho | dang | xong | tuchoi (rỗng = tất cả)
     * @param tuKhoa  mã khiếu nại (KN00012), mã đơn (ORD-12 hoặc #ORD-12), email, họ tên, số điện thoại,
     *                nội dung, mã hoặc tên sản phẩm; chỉ gõ số thì khớp cả mã khiếu nại lẫn mã đơn
     */
    public List<KhieuNai> layDanhSach(String tuNgay, String denNgay, String loai, String maTT, String tuKhoa) {
        List<KhieuNai> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder(SELECT_KN + "WHERE 1 = 1 ");
        List<Object> ps = new ArrayList<>();

        java.sql.Date tu = docNgay(tuNgay);
        java.sql.Date den = docNgay(denNgay);
        if (tu != null) {
            sql.append("AND CAST(k.ngaytao AS DATE) >= ? ");
            ps.add(tu);
        }
        if (den != null) {
            sql.append("AND CAST(k.ngaytao AS DATE) <= ? ");
            ps.add(den);
        }
        if (loai != null && !loai.trim().isEmpty()) {
            sql.append("AND k.loai = ? ");
            ps.add(loai.trim());
        }
        String tt = trangThaiTuMa(maTT);
        if (tt != null) {
            sql.append("AND k.trangthai = ? ");
            ps.add(tt);
        }
        if (tuKhoa != null && !tuKhoa.trim().isEmpty()) {
            String kw = tuKhoa.trim();
            String like = "%" + kw + "%";
            sql.append("AND (k.noidung LIKE ? OR k.makhachhang LIKE ? OR d.hoten LIKE ? OR d.sodienthoai LIKE ? "
                    + "OR k.tensanpham LIKE ? OR k.masanpham LIKE ?");
            for (int i = 0; i < 6; i++) {
                ps.add(like);
            }
            if (kw.matches("(?i)KN\\d{1,9}")) {
                sql.append(" OR k.makhieunai = ?");
                ps.add(Integer.parseInt(kw.substring(2)));
            } else if (kw.matches("(?i)#?ORD-?\\d{1,9}")) {
                sql.append(" OR k.madonhang = ?");
                ps.add(Integer.parseInt(kw.replaceAll("\\D", "")));
            } else if (kw.matches("\\d{1,9}")) {
                sql.append(" OR k.makhieunai = ? OR k.madonhang = ?");
                ps.add(Integer.parseInt(kw));
                ps.add(Integer.parseInt(kw));
            }
            sql.append(") ");
        }
        sql.append("ORDER BY CASE k.trangthai WHEN N'Chờ xử lý' THEN 0 WHEN N'Đang xử lý' THEN 1 ELSE 2 END, "
                + "k.ngaytao DESC, k.makhieunai DESC");

        try (Connection con = dbconnect.getConnection();
             PreparedStatement st = con.prepareStatement(sql.toString())) {
            gan(st, ps);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    ds.add(doc(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Số liệu thẻ thống kê: [0] tổng, [1] chờ xử lý, [2] đang xử lý, [3] đã giải quyết, [4] từ chối. */
    public long[] thongKe() {
        long[] kq = new long[5];
        String sql = "SELECT COUNT(*), "
                + "ISNULL(SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END), 0) FROM khieunai";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, CHO);
            ps.setString(2, DANG);
            ps.setString(3, XONG);
            ps.setString(4, TU_CHOI);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    for (int i = 0; i < 5; i++) {
                        kq[i] = rs.getLong(i + 1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    public KhieuNai layTheoMa(int id) {
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_KN + "WHERE k.makhieunai = ?")) {
            ps.setInt(1, id);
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

    /** Thông tin đơn hàng để nhân viên xem khi xử lý: hoten, sdt, email, diachi, ngaydat, thanhtoan, ghichu, tong, magiamgia. */
    public Map<String, String> layThongTinDon(int madonhang) {
        Map<String, String> m = new LinkedHashMap<>();
        String sql = "SELECT hoten, sodienthoai, email, diachi, tinhthanh, ngaydat, phuongthucthanhtoan, ghichu, "
                + "tongtien, tongtiensaugiam, magiamgia FROM donhang WHERE madonhang = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, madonhang);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String dc = vanBan(rs.getString("diachi"));
                    String tinh = vanBan(rs.getString("tinhthanh"));
                    m.put("hoten", vanBan(rs.getString("hoten")));
                    m.put("sdt", vanBan(rs.getString("sodienthoai")));
                    m.put("email", vanBan(rs.getString("email")));
                    m.put("diachi", tinh.isEmpty() || dc.contains(tinh) ? dc : dc + ", " + tinh);
                    m.put("ngaydat", ngayGio(rs.getTimestamp("ngaydat")));
                    m.put("thanhtoan", vanBan(rs.getString("phuongthucthanhtoan")));
                    m.put("ghichu", vanBan(rs.getString("ghichu")));
                    int sauGiam = rs.getInt("tongtiensaugiam");
                    m.put("tong", String.valueOf(sauGiam > 0 ? sauGiam : rs.getInt("tongtien")));
                    m.put("magiamgia", vanBan(rs.getString("magiamgia")));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return m;
    }

    /** Các dòng sản phẩm của đơn: ma, ten, size, sl, gia, tinhtrang (0 chờ xác nhận, 1 đang giao, 2 đã nhận, 3 hủy/hoàn trả, 4 đã giao). */
    public List<Map<String, Object>> layDongDon(int madonhang) {
        List<Map<String, Object>> ds = new ArrayList<>();
        String sql = "SELECT t.masanpham, nd.tensanpham, t.kichco, t.soluong, t.giaban, t.tinhtrang, " + InAnDAO.COT_IN + " "
                + "FROM trangthai t LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
                + "WHERE t.madonhang = ? ORDER BY t.matrangthai";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, madonhang);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> d = new LinkedHashMap<>();
                    String ma = rs.getString("masanpham");
                    String ten = rs.getString("tensanpham");
                    d.put("ma", ma);
                    d.put("ten", ten == null ? ma : ten);
                    d.put("size", vanBan(rs.getString("kichco")));
                    d.put("sl", rs.getInt("soluong"));
                    d.put("gia", rs.getInt("giaban"));
                    d.put("tinhtrang", rs.getInt("tinhtrang"));
                    // IN ÁO THEO YÊU CẦU: để quản lý biết dòng nào là áo in riêng khi xem xét khiếu nại
                    TrangThai in = new TrangThai();
                    InAnDAO.docIn(rs, in);
                    d.put("coin", in.isCoIn());
                    d.put("tenin", vanBan(in.getTenin()));
                    d.put("soin", vanBan(in.getSoin()));
                    d.put("kieu", vanBan(in.getTenkieuin()));
                    d.put("mau", vanBan(in.getMauin()));
                    d.put("font", vanBan(in.getFontin()));
                    d.put("tiendo", in.getTrangthaiin());
                    ds.add(d);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Cập nhật xử lý. Chỉ sửa được khi khiếu nại còn mở (Chờ xử lý / Đang xử lý).
     *
     * @param trangThaiMoi Đang xử lý | Đã giải quyết | Từ chối
     * @return null nếu thành công; ngược lại là lý do không cập nhật được
     */
    public String capNhat(int id, String trangThaiMoi, String huongXuLy, String phanHoi, String nguoiXuLy)
            throws SQLException {
        if (!DANG.equals(trangThaiMoi) && !XONG.equals(trangThaiMoi) && !TU_CHOI.equals(trangThaiMoi)) {
            return "Trạng thái xử lý không hợp lệ.";
        }
        String sql = "UPDATE khieunai SET trangthai = ?, huongxuly = ?, phanhoi = ?, nguoixuly = ?, "
                + "ngayxuly = GETDATE() WHERE makhieunai = ? AND trangthai IN (?, ?)";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, trangThaiMoi);
            ps.setString(2, XONG.equals(trangThaiMoi) ? huongXuLy : null);
            ps.setString(3, (phanHoi == null || phanHoi.isEmpty()) ? null : phanHoi);
            ps.setString(4, nguoiXuLy);
            ps.setInt(5, id);
            ps.setString(6, CHO);
            ps.setString(7, DANG);
            if (ps.executeUpdate() > 0) {
                return null;
            }
        }
        KhieuNai k = layTheoMa(id);
        if (k == null) {
            return "Không tìm thấy khiếu nại này.";
        }
        return "Khiếu nại " + k.getMaHienThi() + " đã kết thúc (" + k.getTrangthai() + "), không sửa được nữa.";
    }

    private static void rollback(Connection con) {
        if (con != null) {
            try {
                con.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private static void dong(Connection con) {
        if (con == null) {
            return;
        }
        try {
            con.setAutoCommit(true);
        } catch (SQLException ignored) {
        }
        try {
            con.close();
        } catch (SQLException ignored) {
        }
    }
}
