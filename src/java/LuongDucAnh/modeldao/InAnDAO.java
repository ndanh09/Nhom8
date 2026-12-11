package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;
import model.GioHang;
import model.KieuIn;
import model.TrangThai;
import model.YeuCauIn;

/**
 * IN ÁO THEO YÊU CẦU: truy vấn bảng "kieuin" (danh sách thiết kế) và các cột tenin / soin / mathietke / phiin /
 * tenkieuin / mauin / fontin / trangthaiin / ghichuin của "giohang" + "trangthai" (migration_inan.sql).
 *
 * QUY TẮC (làm hết ở SERVER, không tin dữ liệu trình duyệt gửi lên):
 *  - Tên in: tối đa 12 ký tự, chỉ chữ cái (có dấu được) + khoảng trắng + . ' -, tự VIẾT HOA.
 *  - Số áo: 1-2 chữ số (0 - 99). Phải có ít nhất tên hoặc số.
 *  - Phí in = phí của kiểu in (cho MỖI áo), cộng thẳng vào giá bán của dòng giỏ -> tổng tiền, mã giảm giá,
 *    doanh thu đều tự đúng. Phí in được đồng bộ lại với kiểu in hiện tại mỗi lần mở giỏ (xem FlashSaleDAO).
 *  - Đơn hàng lưu NGUYÊN BẢN yêu cầu in (kể cả tên / màu / font kiểu in lúc đặt).
 *  - Tiến độ in: 0 Chờ in -> 1 Đang in -> 2 Đã in xong. Dòng có in phải "Đã in xong" mới được duyệt sang Đang giao.
 *
 * Phân luồng dùng DAO này:
 *  - Khách hàng : layKieuDangBan, layKieu, chuanHoaTen, chuanHoaSo, kiemTraTruocKhiDat
 *  - Quản trị viên (ADMIN): layTatKieu, themKieu, suaKieu, datTrangThaiKieu, xoaKieu,
 *    layDanhSachYeuCau, thongKe, capNhatTrangThaiIn
 */
public class InAnDAO {

    public static final int TEN_TOI_DA = 12;
    private static final Pattern TEN_HOP_LE = Pattern.compile("^[\\p{L} .'\\-]+$");
    private static final Pattern SO_HOP_LE = Pattern.compile("^[0-9]{1,2}$");
    private static final Pattern MAU_HOP_LE = Pattern.compile("^#[0-9A-Fa-f]{6}$");

    /** Các cột in của bảng trangthai (bí danh t) để ghép vào câu SELECT. */
    public static final String COT_IN
            = "t.tenin, t.soin, t.tenkieuin, t.mauin, t.fontin, t.phiin, t.trangthaiin, t.ghichuin, "
            // MUA ÁO THIẾT KẾ MÀU: bản chụp màu / logo khách đã thiết kế (xem ThietKeMauAoDAO, model.MauAoChup)
            + "t.matkmau, t.phimau, t.motamau, "
            // QTV DUYỆT ĐƠN ÁO THIẾT KẾ: trạng thái duyệt + lý do từ chối
            + "t.trangthaimau, t.ghichumau, "
            // LOẠI ÁO: dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in
            + "t.loaiao, t.phuthuloai, t.chucdanh";

    // ==================================================================
    // Kiểm tra dữ liệu khách nhập
    // ==================================================================
    /**
     * @return tên đã chuẩn hóa (viết hoa, gọn khoảng trắng); "" nếu để trống; null nếu KHÔNG hợp lệ.
     */
    public static String chuanHoaTen(String s) {
        if (s == null) {
            return "";
        }
        s = s.trim().replaceAll("\\s+", " ");
        if (s.isEmpty()) {
            return "";
        }
        if (s.length() > TEN_TOI_DA || !TEN_HOP_LE.matcher(s).matches()) {
            return null;
        }
        boolean coChu = false;
        for (int i = 0; i < s.length(); i++) {
            if (Character.isLetter(s.charAt(i))) {
                coChu = true;
                break;
            }
        }
        return coChu ? s.toUpperCase(Locale.ROOT) : null;
    }

    /** @return số áo; "" nếu để trống; null nếu KHÔNG hợp lệ (phải 1-2 chữ số). */
    public static String chuanHoaSo(String s) {
        if (s == null) {
            return "";
        }
        s = s.trim();
        if (s.isEmpty()) {
            return "";
        }
        return SO_HOP_LE.matcher(s).matches() ? s : null;
    }

    public static boolean mauHopLe(String s) {
        return s != null && MAU_HOP_LE.matcher(s).matches();
    }

    // ==================================================================
    // KHÁCH HÀNG
    // ==================================================================
    private KieuIn docKieu(ResultSet rs) throws SQLException {
        KieuIn k = new KieuIn();
        k.setMakieu(rs.getInt("makieu"));
        k.setTenkieu(rs.getString("tenkieu"));
        k.setMota(rs.getString("mota"));
        k.setPhi(rs.getInt("phi"));
        k.setMauchu(rs.getString("mauchu"));
        k.setKieuchu(rs.getString("kieuchu"));
        k.setTrangthai(rs.getBoolean("trangthai"));
        k.setThutu(rs.getInt("thutu"));
        return k;
    }

    /** Các kiểu in đang bán (hiện ở giỏ hàng). Rỗng nếu chưa chạy migration. */
    public ArrayList<KieuIn> layKieuDangBan() {
        ArrayList<KieuIn> ds = new ArrayList<>();
        String sql = "SELECT makieu, tenkieu, mota, phi, mauchu, kieuchu, trangthai, thutu FROM kieuin "
                + "WHERE trangthai = 1 ORDER BY thutu, phi, makieu";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ds.add(docKieu(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public KieuIn layKieu(int makieu) {
        String sql = "SELECT makieu, tenkieu, mota, phi, mauchu, kieuchu, trangthai, thutu FROM kieuin WHERE makieu = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, makieu);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return docKieu(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Kiểm tra giỏ hàng ĐÃ CHỌN ngay trước khi tạo đơn: mỗi dòng có in phải còn kiểu in đang bán, phí in còn đúng
     * và tên / số còn hợp lệ.
     *
     * @return null nếu ổn; ngược lại là câu báo lỗi để hiện ở giỏ hàng.
     */
    public String kiemTraTruocKhiDat(List<GioHang> ds) {
        if (ds == null) {
            return null;
        }
        Map<Integer, KieuIn> cache = new HashMap<>();
        for (GioHang item : ds) {
            if (!item.isCoIn()) {
                continue;
            }
            String ten = chuanHoaTen(item.getTenin());
            String so = chuanHoaSo(item.getSoin());
            if (ten == null || so == null || (ten.isEmpty() && so.isEmpty())) {
                return "Nội dung in của sản phẩm " + item.getMasanpham() + " không hợp lệ. Vui lòng xóa dòng này và thêm lại.";
            }
            KieuIn k = cache.computeIfAbsent(item.getMathietke(), this::layKieu);
            if (k == null || !k.isTrangthai()) {
                return "Kiểu in \"" + (item.getTenkieuin() != null ? item.getTenkieuin() : "")
                        + "\" của sản phẩm " + item.getMasanpham() + " hiện không còn được bán. Vui lòng xóa dòng này và chọn kiểu in khác.";
            }
            if (k.getPhi() != item.getPhiin()) {
                return "Phí in của sản phẩm " + item.getMasanpham()
                        + " vừa thay đổi. Vui lòng kiểm tra lại giá trong giỏ hàng rồi thanh toán lại.";
            }
        }
        return null;
    }

    // ==================================================================
    // Đọc cột in cho các màn hình đơn hàng
    // ==================================================================
    public static void docIn(ResultSet rs, TrangThai tt) throws SQLException {
        tt.setTenin(rs.getString("tenin"));
        tt.setSoin(rs.getString("soin"));
        tt.setTenkieuin(rs.getString("tenkieuin"));
        tt.setMauin(rs.getString("mauin"));
        tt.setFontin(rs.getString("fontin"));
        tt.setPhiin(rs.getInt("phiin"));
        tt.setTrangthaiin(rs.getInt("trangthaiin"));
        tt.setGhichuin(rs.getString("ghichuin"));
        // MUA ÁO THIẾT KẾ MÀU
        tt.setMatkmau(rs.getInt("matkmau"));
        tt.setPhimau(rs.getInt("phimau"));
        tt.setMotamau(rs.getString("motamau"));
        // QTV DUYỆT ĐƠN ÁO THIẾT KẾ (NULL trong DB = không phải áo thiết kế -> -1)
        int tkm = rs.getInt("trangthaimau");
        tt.setTrangthaimau(rs.wasNull() ? -1 : tkm);
        tt.setGhichumau(rs.getString("ghichumau"));
        // LOẠI ÁO
        tt.setLoaiao(rs.getString("loaiao"));
        tt.setPhuthuloai(rs.getInt("phuthuloai"));
        tt.setChucdanh(rs.getString("chucdanh"));
    }

    /** Dòng đơn hàng này có in theo yêu cầu không? */
    public boolean laDongIn(int matrangthai) {
        return layTrangThaiIn(matrangthai) >= 0;
    }

    /** @return -1 nếu dòng không in (hoặc lỗi); ngược lại 0 chờ in / 1 đang in / 2 đã in xong. */
    public int layTrangThaiIn(int matrangthai) {
        String sql = "SELECT trangthaiin FROM trangthai WHERE matrangthai = ? AND (tenin IS NOT NULL OR soin IS NOT NULL)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, matrangthai);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    /** true nếu dòng có in theo yêu cầu mà CHƯA in xong (không được duyệt sang Đang giao). */
    public boolean chuaInXong(int matrangthai) {
        int tt = layTrangThaiIn(matrangthai);
        return tt >= 0 && tt != YeuCauIn.DA_IN;
    }

    // ==================================================================
    // QUẢN TRỊ VIÊN: danh sách thiết kế (kiểu in)
    // ==================================================================
    public ArrayList<KieuIn> layTatKieu() {
        ArrayList<KieuIn> ds = new ArrayList<>();
        String sql = "SELECT k.makieu, k.tenkieu, k.mota, k.phi, k.mauchu, k.kieuchu, k.trangthai, k.thutu, "
                + "(SELECT COUNT(*) FROM trangthai t WHERE t.mathietke = k.makieu) "
                + "+ (SELECT COUNT(*) FROM giohang g WHERE g.mathietke = k.makieu) AS sodadung "
                + "FROM kieuin k ORDER BY k.thutu, k.makieu";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                KieuIn k = docKieu(rs);
                k.setSoDaDung(rs.getInt("sodadung"));
                ds.add(k);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** @return mã kiểu vừa tạo, -1 nếu lỗi. */
    public int themKieu(KieuIn k) {
        String sql = "INSERT INTO kieuin (tenkieu, mota, phi, mauchu, kieuchu, trangthai, thutu) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, k.getTenkieu());
            ps.setString(2, k.getMota());
            ps.setInt(3, k.getPhi());
            ps.setString(4, k.getMauchu());
            ps.setString(5, k.getKieuchu());
            ps.setBoolean(6, k.isTrangthai());
            ps.setInt(7, k.getThutu());
            if (ps.executeUpdate() > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return -1;
    }

    public boolean suaKieu(KieuIn k) {
        String sql = "UPDATE kieuin SET tenkieu = ?, mota = ?, phi = ?, mauchu = ?, kieuchu = ?, thutu = ? WHERE makieu = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, k.getTenkieu());
            ps.setString(2, k.getMota());
            ps.setInt(3, k.getPhi());
            ps.setString(4, k.getMauchu());
            ps.setString(5, k.getKieuchu());
            ps.setInt(6, k.getThutu());
            ps.setInt(7, k.getMakieu());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean datTrangThaiKieu(int makieu, boolean ban) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("UPDATE kieuin SET trangthai = ? WHERE makieu = ?")) {
            ps.setBoolean(1, ban);
            ps.setInt(2, makieu);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** @return 1 = đã xóa, 0 = lỗi, -1 = kiểu đã có trong giỏ / đơn hàng nên không xóa (hãy ẩn). */
    public int xoaKieu(int makieu) {
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT (SELECT COUNT(*) FROM trangthai WHERE mathietke = ?) + (SELECT COUNT(*) FROM giohang WHERE mathietke = ?)")) {
                ps.setInt(1, makieu);
                ps.setInt(2, makieu);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        return -1;
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM kieuin WHERE makieu = ?")) {
                ps.setInt(1, makieu);
                return ps.executeUpdate() > 0 ? 1 : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // ==================================================================
    // QUẢN TRỊ VIÊN: hàng đợi in
    // ==================================================================
    /**
     * @param loc "0" / "1" / "2" = theo tiến độ in (chỉ đơn chưa hủy); "huy" = đơn đã hủy; null / "all" = tất cả
     * @param q   tìm theo mã đơn, tên / số in, email khách, họ tên người nhận
     */
    public ArrayList<YeuCauIn> layDanhSachYeuCau(String loc, String q) {
        ArrayList<YeuCauIn> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT t.matrangthai, t.madonhang, t.makhachhang, dh.hoten, t.masanpham, nd.tensanpham, nd.hinhanh, "
                + "t.kichco, t.soluong, t.tenin, t.soin, t.loaiao, t.chucdanh, t.tenkieuin, t.mauin, t.fontin, t.phiin, t.trangthaiin, t.ghichuin, "
                + "t.tinhtrang, CONVERT(VARCHAR(10), t.ngaymua, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaymua, 108) AS ngaymua_text "
                + "FROM trangthai t "
                + "LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham "
                + "LEFT JOIN donhang dh ON dh.madonhang = t.madonhang "
                // Áo thiết kế chưa được QTV duyệt (hoặc bị từ chối) thì chưa vào hàng đợi in.
                + "WHERE (t.tenin IS NOT NULL OR t.soin IS NOT NULL) AND ISNULL(t.trangthaimau, 1) = 1");
        List<Object> tham = new ArrayList<>();
        if ("0".equals(loc) || "1".equals(loc) || "2".equals(loc)) {
            sql.append(" AND ISNULL(t.tinhtrang, 0) <> 3 AND t.trangthaiin = ?");
            tham.add(Integer.parseInt(loc));
        } else if ("huy".equals(loc)) {
            sql.append(" AND ISNULL(t.tinhtrang, 0) = 3");
        }
        if (q != null && !q.trim().isEmpty()) {
            sql.append(" AND (CAST(t.madonhang AS VARCHAR(20)) LIKE ? OR t.tenin LIKE ? OR t.soin LIKE ? "
                    + "OR t.makhachhang LIKE ? OR dh.hoten LIKE ?)");
            String like = "%" + q.trim() + "%";
            for (int i = 0; i < 5; i++) {
                tham.add(like);
            }
        }
        sql.append(" ORDER BY CASE WHEN ISNULL(t.tinhtrang, 0) = 3 THEN 1 ELSE 0 END, "
                + "CASE t.trangthaiin WHEN 1 THEN 0 WHEN 0 THEN 1 ELSE 2 END, t.ngaymua DESC");
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < tham.size(); i++) {
                Object o = tham.get(i);
                if (o instanceof Integer) {
                    ps.setInt(i + 1, (Integer) o);
                } else {
                    ps.setString(i + 1, (String) o);
                }
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    YeuCauIn y = new YeuCauIn();
                    y.setMatrangthai(rs.getInt("matrangthai"));
                    y.setMadonhang(rs.getInt("madonhang"));
                    y.setMakhachhang(rs.getString("makhachhang"));
                    y.setHoten(rs.getString("hoten"));
                    y.setMasanpham(rs.getString("masanpham"));
                    y.setTensanpham(rs.getString("tensanpham"));
                    y.setHinhanh(rs.getString("hinhanh"));
                    y.setKichco(rs.getString("kichco"));
                    y.setSoluong(rs.getInt("soluong"));
                    y.setTenin(rs.getString("tenin"));
                    y.setSoin(rs.getString("soin"));
                    y.setLoaiao(rs.getString("loaiao"));
                    y.setChucdanh(rs.getString("chucdanh"));
                    y.setTenkieuin(rs.getString("tenkieuin"));
                    y.setMauin(rs.getString("mauin"));
                    y.setFontin(rs.getString("fontin"));
                    y.setPhiin(rs.getInt("phiin"));
                    y.setTrangthaiin(rs.getInt("trangthaiin"));
                    y.setGhichuin(rs.getString("ghichuin"));
                    y.setTinhtrang(rs.getInt("tinhtrang"));
                    y.setNgaymua(rs.getString("ngaymua_text"));
                    ds.add(y);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** @return {chờ in, đang in, đã in xong, đơn đã hủy} - đếm theo dòng đơn hàng. */
    public int[] thongKe() {
        int[] kq = new int[4];
        String sql = "SELECT "
                + "ISNULL(SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 AND trangthaiin = 0 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 AND trangthaiin = 1 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN ISNULL(tinhtrang,0) <> 3 AND trangthaiin = 2 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN ISNULL(tinhtrang,0) = 3 THEN 1 ELSE 0 END), 0) "
                + "FROM trangthai WHERE (tenin IS NOT NULL OR soin IS NOT NULL) AND ISNULL(trangthaimau, 1) = 1";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (int i = 0; i < 4; i++) {
                    kq[i] = rs.getInt(i + 1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /**
     * Cập nhật tiến độ in 1 dòng đơn hàng.
     *
     * @return 1 = OK; 0 = không có dòng in / lỗi; -1 = đơn đã hủy; -2 = đơn đã duyệt giao đi nên không lùi tiến độ in
     *         được; -3 = trạng thái không hợp lệ
     */
    public int capNhatTrangThaiIn(int matrangthai, int moi, String ghichu) {
        if (moi < YeuCauIn.CHO_IN || moi > YeuCauIn.DA_IN) {
            return -3;
        }
        if (ghichu != null) {
            ghichu = ghichu.trim();
            if (ghichu.length() > 255) {
                ghichu = ghichu.substring(0, 255);
            }
            if (ghichu.isEmpty()) {
                ghichu = null;
            }
        }
        try (Connection con = dbconnect.getConnection()) {
            int tinhtrang;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT ISNULL(tinhtrang, 0) FROM trangthai WHERE matrangthai = ? AND (tenin IS NOT NULL OR soin IS NOT NULL)")) {
                ps.setInt(1, matrangthai);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return 0;
                    }
                    tinhtrang = rs.getInt(1);
                }
            }
            if (tinhtrang == 3) {
                return -1;
            }
            if (tinhtrang != 0 && moi < YeuCauIn.DA_IN) {
                return -2;
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE trangthai SET trangthaiin = ?, ghichuin = ?, ngaycapnhatin = GETDATE() "
                    + "WHERE matrangthai = ? AND ISNULL(tinhtrang, 0) <> 3")) {
                ps.setInt(1, moi);
                ps.setString(2, ghichu);
                ps.setInt(3, matrangthai);
                return ps.executeUpdate() > 0 ? 1 : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}
