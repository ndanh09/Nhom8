package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import model.GioHang;
import model.MauAoChup;
import model.ThietKeMauAo;

/**
 * THIẾT KẾ MÀU SẮC ÁO: truy vấn bảng "thietkemauao" (migration_thietkemau.sql).
 *
 * QUY TẮC (làm hết ở SERVER, không tin dữ liệu trình duyệt gửi lên):
 *  - Mọi màu phải là mã HEX: #RRGGBB (chấp nhận nhập thiếu dấu # hoặc dạng ngắn #RGB, tự chuẩn hóa về #RRGGBB IN HOA).
 *  - Kiểu họa tiết / vị trí logo / cỡ logo chỉ nhận các khóa có trong ThietKeMauAo.
 *  - Khách chỉ xem / sửa / xóa được thiết kế CỦA MÌNH (mọi câu lệnh đều kèm makhachhang).
 *  - Khách sửa lại thiết kế thì trạng thái quay về "Mới" để admin duyệt lại.
 *
 * Phân luồng dùng DAO này:
 *  - Khách hàng : layCuaKhach, layCuaKhachTheoMa, dem, them, sua, xoa
 *  - Quản trị viên (ADMIN): layDanhSach, thongKe, capNhatTrangThai
 *  - MUA ÁO THIẾT KẾ: layAoNen, tinhPhi, themVaoGio (khách bỏ thiết kế vào giỏ), kiemTraTruocKhiDat (ngay trước khi tạo đơn)
 *  - QTV DUYỆT ĐƠN: layDonMau, demDonChoDuyet, duyetDon, tuChoiDon, chuaDuocDuyetMau
 *    (đơn áo thiết kế phải được QTV duyệt thì mới hiện ở trang Cập nhật trạng thái đơn hàng; từ chối thì đơn tự hủy)
 */
public class ThietKeMauAoDAO {

    public static final int TEN_TOI_DA = 100;
    public static final int GHICHU_TOI_DA = 255;

    // ---------- MUA ÁO THIẾT KẾ MÀU ----------
    /** Danh mục của hàng "áo nền" (nguoiban.danhmuc): mã TKMAU-S / M / L / XL, tạo bởi migration_thietkemau_muahang.sql. */
    public static final String DANH_MUC_AO_NEN = "Áo thiết kế riêng";
    /** Phí thiết kế màu cho mỗi áo (đ), cộng vào giá áo nền. */
    public static final int PHI_THIET_KE = 50000;
    /** Phí thêm cho mỗi áo nếu thiết kế có logo (đ). */
    public static final int PHI_LOGO = 30000;
    /** Số áo tối đa cho mỗi lần bấm "Thêm vào giỏ". */
    public static final int SO_LUONG_TOI_DA = 20;

    private static final Pattern HEX6 = Pattern.compile("^#[0-9A-F]{6}$");
    private static final Pattern HEX3 = Pattern.compile("^#[0-9A-F]{3}$");

    /** Danh sách cột chung cho mọi câu SELECT (bí danh t). */
    private static final String COT
            = "t.mathietke, t.makhachhang, t.tenthietke, t.mauthan, t.mautay, t.mauco, t.maubotay, t.mauvien, "
            + "t.mauhoatiet, t.kieuhoatiet, t.logo, t.vitrilogo, t.cologo, t.ghichu, t.trangthai, t.ghichuadmin, "
            + "CONVERT(VARCHAR(10), t.ngaytao, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaytao, 108) AS ngaytao_text, "
            + "CONVERT(VARCHAR(10), t.ngaycapnhat, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaycapnhat, 108) AS ngaycapnhat_text";

    /**
     * Chuẩn hóa 1 mã màu khách nhập.
     *
     * @return dạng #RRGGBB (in hoa); null nếu KHÔNG hợp lệ.
     */
    public static String chuanHoaMau(String s) {
        if (s == null) {
            return null;
        }
        s = s.trim().toUpperCase(Locale.ROOT);
        if (s.isEmpty()) {
            return null;
        }
        if (!s.startsWith("#")) {
            s = "#" + s;
        }
        if (HEX6.matcher(s).matches()) {
            return s;
        }
        if (HEX3.matcher(s).matches()) {
            return "#" + s.charAt(1) + s.charAt(1) + s.charAt(2) + s.charAt(2) + s.charAt(3) + s.charAt(3);
        }
        return null;
    }

    private ThietKeMauAo doc(ResultSet rs) throws SQLException {
        ThietKeMauAo t = new ThietKeMauAo();
        t.setMathietke(rs.getInt("mathietke"));
        t.setMakhachhang(rs.getString("makhachhang"));
        t.setTenthietke(rs.getString("tenthietke"));
        t.setMauthan(rs.getString("mauthan"));
        t.setMautay(rs.getString("mautay"));
        t.setMauco(rs.getString("mauco"));
        t.setMaubotay(rs.getString("maubotay"));
        t.setMauvien(rs.getString("mauvien"));
        t.setMauhoatiet(rs.getString("mauhoatiet"));
        t.setKieuhoatiet(rs.getString("kieuhoatiet"));
        t.setLogo(rs.getString("logo"));
        t.setVitrilogo(rs.getString("vitrilogo"));
        t.setCologo(rs.getString("cologo"));
        t.setGhichu(rs.getString("ghichu"));
        t.setTrangthai(rs.getInt("trangthai"));
        t.setGhichuadmin(rs.getString("ghichuadmin"));
        t.setNgaytao(rs.getString("ngaytao_text"));
        t.setNgaycapnhat(rs.getString("ngaycapnhat_text"));
        return t;
    }

    // ==================================================================
    // KHÁCH HÀNG
    // ==================================================================
    /** Các thiết kế của khách, mới cập nhật nhất lên đầu. Rỗng nếu chưa chạy migration. */
    public ArrayList<ThietKeMauAo> layCuaKhach(String email) {
        ArrayList<ThietKeMauAo> ds = new ArrayList<>();
        String sql = "SELECT " + COT + " FROM thietkemauao t WHERE t.makhachhang = ? ORDER BY t.ngaycapnhat DESC, t.mathietke DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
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

    /** @return thiết kế của ĐÚNG khách này; null nếu không có / của người khác. */
    public ThietKeMauAo layCuaKhachTheoMa(int ma, String email) {
        String sql = "SELECT " + COT + " FROM thietkemauao t WHERE t.mathietke = ? AND t.makhachhang = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ma);
            ps.setString(2, email);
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

    public int dem(String email) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM thietkemauao WHERE makhachhang = ?")) {
            ps.setString(1, email);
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

    /** @return mã thiết kế vừa tạo, -1 nếu lỗi (thường do chưa chạy migration_thietkemau.sql). */
    public int them(ThietKeMauAo t) {
        String sql = "INSERT INTO thietkemauao (makhachhang, tenthietke, mauthan, mautay, mauco, maubotay, mauvien, "
                + "mauhoatiet, kieuhoatiet, logo, vitrilogo, cologo, ghichu) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, t.getMakhachhang());
            ps.setString(2, t.getTenthietke());
            ps.setString(3, t.getMauthan());
            ps.setString(4, t.getMautay());
            ps.setString(5, t.getMauco());
            ps.setString(6, t.getMaubotay());
            ps.setString(7, t.getMauvien());
            ps.setString(8, t.getMauhoatiet());
            ps.setString(9, t.getKieuhoatiet());
            ps.setString(10, t.getLogo());
            ps.setString(11, t.getVitrilogo());
            ps.setString(12, t.getCologo());
            ps.setString(13, t.getGhichu());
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

    /** Sửa thiết kế của khách (kèm makhachhang nên không sửa được của người khác). Trạng thái quay về "Mới". */
    public boolean sua(ThietKeMauAo t) {
        String sql = "UPDATE thietkemauao SET tenthietke = ?, mauthan = ?, mautay = ?, mauco = ?, maubotay = ?, mauvien = ?, "
                + "mauhoatiet = ?, kieuhoatiet = ?, logo = ?, vitrilogo = ?, cologo = ?, ghichu = ?, "
                + "trangthai = 0, ngaycapnhat = GETDATE() WHERE mathietke = ? AND makhachhang = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, t.getTenthietke());
            ps.setString(2, t.getMauthan());
            ps.setString(3, t.getMautay());
            ps.setString(4, t.getMauco());
            ps.setString(5, t.getMaubotay());
            ps.setString(6, t.getMauvien());
            ps.setString(7, t.getMauhoatiet());
            ps.setString(8, t.getKieuhoatiet());
            ps.setString(9, t.getLogo());
            ps.setString(10, t.getVitrilogo());
            ps.setString(11, t.getCologo());
            ps.setString(12, t.getGhichu());
            ps.setInt(13, t.getMathietke());
            ps.setString(14, t.getMakhachhang());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean xoa(int ma, String email) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("DELETE FROM thietkemauao WHERE mathietke = ? AND makhachhang = ?")) {
            ps.setInt(1, ma);
            ps.setString(2, email);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ==================================================================
    // QUẢN TRỊ VIÊN
    // ==================================================================
    /**
     * @param loc "0" / "1" / "2" = theo trạng thái; null / "all" = tất cả
     * @param q   tìm theo mã, tên thiết kế, email / họ tên khách, mã HEX
     */
    public ArrayList<ThietKeMauAo> layDanhSach(String loc, String q) {
        ArrayList<ThietKeMauAo> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT " + COT + ", d.hoten AS hoten FROM thietkemauao t "
                + "LEFT JOIN dangky d ON d.email = t.makhachhang WHERE 1 = 1");
        List<Object> tham = new ArrayList<>();
        if ("0".equals(loc) || "1".equals(loc) || "2".equals(loc)) {
            sql.append(" AND t.trangthai = ?");
            tham.add(Integer.parseInt(loc));
        }
        if (q != null && !q.trim().isEmpty()) {
            sql.append(" AND (CAST(t.mathietke AS VARCHAR(20)) LIKE ? OR t.tenthietke LIKE ? OR t.makhachhang LIKE ? OR d.hoten LIKE ? "
                    + "OR t.mauthan LIKE ? OR t.mautay LIKE ? OR t.mauco LIKE ? OR t.maubotay LIKE ? OR t.mauvien LIKE ? OR t.mauhoatiet LIKE ?)");
            String like = "%" + q.trim() + "%";
            for (int i = 0; i < 10; i++) {
                tham.add(like);
            }
        }
        sql.append(" ORDER BY CASE t.trangthai WHEN 0 THEN 0 ELSE 1 END, t.ngaycapnhat DESC, t.mathietke DESC");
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
                    ThietKeMauAo t = doc(rs);
                    t.setHoten(rs.getString("hoten"));
                    ds.add(t);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** @return {mới, đã duyệt, từ chối} */
    public int[] thongKe() {
        int[] kq = new int[3];
        String sql = "SELECT ISNULL(SUM(CASE WHEN trangthai = 0 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthai = 1 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthai = 2 THEN 1 ELSE 0 END), 0) FROM thietkemauao";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (int i = 0; i < 3; i++) {
                    kq[i] = rs.getInt(i + 1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /**
     * @return 1 = OK; 0 = không có thiết kế / lỗi; -1 = trạng thái không hợp lệ;
     *         -2 = từ chối mà chưa ghi lý do
     */
    public int capNhatTrangThai(int ma, int trangthai, String ghichuAdmin) {
        if (trangthai < ThietKeMauAo.MOI || trangthai > ThietKeMauAo.TU_CHOI) {
            return -1;
        }
        if (ghichuAdmin != null) {
            ghichuAdmin = ghichuAdmin.trim();
            if (ghichuAdmin.length() > GHICHU_TOI_DA) {
                ghichuAdmin = ghichuAdmin.substring(0, GHICHU_TOI_DA);
            }
            if (ghichuAdmin.isEmpty()) {
                ghichuAdmin = null;
            }
        }
        if (trangthai == ThietKeMauAo.TU_CHOI && ghichuAdmin == null) {
            return -2;
        }
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(
                        "UPDATE thietkemauao SET trangthai = ?, ghichuadmin = ? WHERE mathietke = ?")) {
            ps.setInt(1, trangthai);
            ps.setString(2, ghichuAdmin);
            ps.setInt(3, ma);
            return ps.executeUpdate() > 0 ? 1 : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    // ==================================================================
    // MUA ÁO THIẾT KẾ MÀU
    // ==================================================================
    /** 1 size của áo nền. */
    public static class AoNen {
        public final String masanpham;
        public final String kichco;
        public final int gia;
        public final int ton;

        AoNen(String masanpham, String kichco, int gia, int ton) {
            this.masanpham = masanpham;
            this.kichco = kichco;
            this.gia = gia;
            this.ton = ton;
        }

        public String getMasanpham() { return masanpham; }
        public String getKichco() { return kichco; }
        public int getGia() { return gia; }
        public int getTon() { return ton; }
    }

    /** Kết quả "thêm vào giỏ": ok = true -> magiohang là dòng giỏ vừa thêm / cộng dồn; ngược lại loi là câu báo cho khách. */
    public static class KetQuaGio {
        public final boolean ok;
        public final int magiohang;
        public final String loi;

        KetQuaGio(boolean ok, int magiohang, String loi) {
            this.ok = ok;
            this.magiohang = magiohang;
            this.loi = loi;
        }

        public boolean isOk() { return ok; }
        public int getMagiohang() { return magiohang; }
        public String getLoi() { return loi; }
    }

    private static KetQuaGio loi(String s) {
        return new KetQuaGio(false, 0, s);
    }

    /** Phí thiết kế cho 1 áo (đã gồm phí logo nếu có). */
    public static int tinhPhi(boolean coLogo) {
        return PHI_THIET_KE + (coLogo ? PHI_LOGO : 0);
    }

    public static int tinhPhi(ThietKeMauAo t) {
        return tinhPhi(t.isCoLogo());
    }

    /** Các size áo nền đang bán (còn hàng, không "Ngừng bán"), xếp S, M, L, XL... Rỗng nếu chưa chạy migration_thietkemau_muahang.sql. */
    public ArrayList<AoNen> layAoNen() {
        ArrayList<AoNen> ds = new ArrayList<>();
        String sql = "SELECT masanpham, kichco, giasanpham, soluongsanpham FROM nguoidung "
                + "WHERE danhmuc = ? AND ISNULL(trangthai, '1') <> '0' ORDER BY "
                + "CASE kichco WHEN 'XS' THEN 0 WHEN 'S' THEN 1 WHEN 'M' THEN 2 WHEN 'L' THEN 3 WHEN 'XL' THEN 4 WHEN 'XXL' THEN 5 WHEN 'XXXL' THEN 6 ELSE 9 END, kichco";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, DANH_MUC_AO_NEN);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(new AoNen(rs.getString(1), rs.getString(2), rs.getInt(3), rs.getInt(4)));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Khách bỏ 1 thiết kế CỦA MÌNH vào giỏ hàng. Mọi thứ do server quyết định: màu / logo lấy từ DB (không tin form),
     * giá = giá áo nền của size + phí thiết kế (+ phí logo), kiểm tra tồn kho. Chỉ thiết kế đã được QLSP "Đã duyệt" mới mua được (Mới = chờ duyệt, Từ chối = không mua được).
     *
     * @param muaNgay true = "MUA NGAY": luôn tạo 1 dòng giỏ MỚI đúng số lượng khách chọn (không cộng dồn vào dòng cũ,
     *                không tính hàng đã nằm sẵn trong giỏ), để thanh toán đúng số áo vừa chọn.
     *                false = cộng dồn vào dòng cùng thiết kế + cùng size (chưa in tên / số).
     */
    public KetQuaGio themVaoGio(String email, int mathietke, String kichco, int soluong, boolean muaNgay) {
        // Áo thiết kế riêng CHỈ được MUA NGAY, không có "thêm vào giỏ" (cộng dồn vào giỏ dễ lỗi giá / tồn kho / duyệt thiết kế).
        if (!muaNgay) {
            return loi("Áo thiết kế riêng chỉ mua trực tiếp bằng nút Mua ngay, không thêm vào giỏ hàng được.");
        }
        if (soluong < 1 || soluong > SO_LUONG_TOI_DA) {
            return loi("Số lượng phải từ 1 đến " + SO_LUONG_TOI_DA + " áo.");
        }
        ThietKeMauAo t = layCuaKhachTheoMa(mathietke, email);
        if (t == null) {
            return loi("Không tìm thấy thiết kế cần mua.");
        }
        // CHỈ thiết kế đã được cửa hàng (QLSP) DUYỆT mới mua được
        if (t.getTrangthai() == ThietKeMauAo.TU_CHOI) {
            return loi("Thiết kế \"" + t.getTenthietke() + "\" đã bị cửa hàng từ chối nên không thể mua"
                    + (t.getGhichuadmin() == null || t.getGhichuadmin().isEmpty() ? "." : ". Lý do: " + t.getGhichuadmin())
                    + " Hãy sửa lại thiết kế theo phản hồi rồi gửi lại để cửa hàng duyệt.");
        }
        if (t.getTrangthai() != ThietKeMauAo.DA_DUYET) {
            return loi("Thiết kế \"" + t.getTenthietke() + "\" đang chờ cửa hàng duyệt. Khi được duyệt bạn mới bấm Mua ngay được.");
        }
        if (kichco == null || kichco.trim().isEmpty()) {
            return loi("Vui lòng chọn size áo.");
        }
        String motamau = MauAoChup.tu(t).ma();
        int phi = tinhPhi(t);

        try (Connection con = dbconnect.getConnection()) {
            // Áo nền đúng size
            String maSp = null;
            int gia = 0;
            int ton = 0;
            try (PreparedStatement ps = con.prepareStatement("SELECT masanpham, giasanpham, soluongsanpham FROM nguoidung "
                    + "WHERE danhmuc = ? AND kichco = ? AND ISNULL(trangthai, '1') <> '0'")) {
                ps.setString(1, DANH_MUC_AO_NEN);
                ps.setString(2, kichco.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        maSp = rs.getString(1);
                        gia = rs.getInt(2);
                        ton = rs.getInt(3);
                    }
                }
            }
            if (maSp == null) {
                return loi("Size " + kichco.trim() + " hiện không bán áo thiết kế. Hãy chọn size khác (hoặc cửa hàng chưa chạy migration_thietkemau_muahang.sql).");
            }

            // Tồn kho: cộng cả các dòng áo thiết kế khác cùng size đang nằm trong giỏ
            int trongGio = 0;
            if (!muaNgay) {
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT ISNULL(SUM(soluong), 0) FROM giohang WHERE makhachhang = ? AND masanpham = ?")) {
                    ps.setString(1, email);
                    ps.setString(2, maSp);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            trongGio = rs.getInt(1);
                        }
                    }
                }
            }
            if (trongGio + soluong > ton) {
                return loi(ton <= 0 ? "Size " + kichco.trim() + " đã hết hàng."
                        : "Size " + kichco.trim() + " chỉ còn " + ton + " áo (bạn đã có " + trongGio + " áo trong giỏ).");
            }

            // Cùng thiết kế + cùng size + chưa in tên / số -> cộng dồn
            int maGio = 0;
            if (!muaNgay) {
                try (PreparedStatement ps = con.prepareStatement("SELECT TOP 1 magiohang FROM giohang WHERE makhachhang = ? AND masanpham = ? "
                        + "AND kichco = ? AND motamau = ? AND ISNULL(tenin, '') = '' AND ISNULL(soin, '') = '' AND ISNULL(mathietke, 0) = 0")) {
                    ps.setString(1, email);
                    ps.setString(2, maSp);
                    ps.setString(3, kichco.trim());
                    ps.setString(4, motamau);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            maGio = rs.getInt(1);
                        }
                    }
                }
            }
            if (maGio > 0) {
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE giohang SET soluong = soluong + ?, giaban = ?, phimau = ? WHERE magiohang = ? AND makhachhang = ?")) {
                    ps.setInt(1, soluong);
                    ps.setInt(2, gia + phi);
                    ps.setInt(3, phi);
                    ps.setInt(4, maGio);
                    ps.setString(5, email);
                    if (ps.executeUpdate() > 0) {
                        return new KetQuaGio(true, maGio, null);
                    }
                }
            } else {
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO giohang (makhachhang, masanpham, soluong, kichco, giaban, matkmau, phimau, motamau) "
                        + "VALUES (?,?,?,?,?,?,?,?)", Statement.RETURN_GENERATED_KEYS)) {
                    ps.setString(1, email);
                    ps.setString(2, maSp);
                    ps.setInt(3, soluong);
                    ps.setString(4, kichco.trim());
                    ps.setInt(5, gia + phi);
                    ps.setInt(6, t.getMathietke());
                    ps.setInt(7, phi);
                    ps.setString(8, motamau);
                    if (ps.executeUpdate() > 0) {
                        try (ResultSet rs = ps.getGeneratedKeys()) {
                            if (rs.next()) {
                                return new KetQuaGio(true, rs.getInt(1), null);
                            }
                        }
                        return new KetQuaGio(true, 0, null);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            return loi("Không thêm được vào giỏ hàng. Hãy kiểm tra đã chạy migration_thietkemau_muahang.sql chưa.");
        }
        return loi("Không thêm được vào giỏ hàng, vui lòng thử lại.");
    }

    /**
     * Gọi NGAY TRƯỚC KHI tạo đơn (DonHangServlet), cho các dòng giỏ đã chọn.
     *
     * @return null nếu ổn; ngược lại là câu báo lỗi hiện ở giỏ hàng.
     */
    public String kiemTraTruocKhiDat(java.util.List<GioHang> ds) {
        if (ds == null) {
            return null;
        }
        for (GioHang item : ds) {
            if (item.getMotamau() == null || item.getMotamau().trim().isEmpty()) {
                continue;
            }
            MauAoChup m = item.getMauAo();
            if (m == null) {
                return "Thiết kế màu của sản phẩm " + item.getMasanpham() + " không hợp lệ. Vui lòng xóa dòng này và thiết kế lại.";
            }
            if (item.getPhimau() != tinhPhi(m.isCoLogo())) {
                return "Phí thiết kế của sản phẩm " + item.getMasanpham()
                        + " vừa thay đổi. Vui lòng xóa dòng này và thêm lại thiết kế vào giỏ.";
            }
            // Thiết kế CHƯA được duyệt (chờ duyệt) hoặc bị từ chối SAU khi khách đã bỏ vào giỏ thì không đặt được.
            if (item.getMatkmau() > 0) {
                int tt = trangThaiThietKe(item.getMatkmau(), item.getMakhachhang());
                if (tt == ThietKeMauAo.TU_CHOI) {
                    return "Thiết kế \"" + m.getTen() + "\" đã bị cửa hàng từ chối nên chưa thể đặt mua. Vui lòng xóa dòng này khỏi giỏ hàng.";
                }
                if (tt == ThietKeMauAo.MOI) {
                    return "Thiết kế \"" + m.getTen() + "\" đang chờ cửa hàng duyệt, được duyệt rồi bạn mới đặt mua được.";
                }
            }
        }
        return null;
    }

    /** @return trạng thái thiết kế (0 mới / 1 đã duyệt / 2 từ chối); -1 nếu thiết kế đã bị xóa hoặc lỗi (không chặn khách vì đơn dùng bản chụp). */
    private int trangThaiThietKe(int mathietke, String email) {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(
                        "SELECT trangthai FROM thietkemauao WHERE mathietke = ? AND makhachhang = ?")) {
            ps.setInt(1, mathietke);
            ps.setString(2, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        } catch (Exception e) {
            e.printStackTrace();   // lỗi kiểm tra không được chặn khách đặt hàng
            return -1;
        }
    }

    // ==================================================================
    // QTV DUYỆT ĐƠN ÁO THIẾT KẾ  (trangthai.trangthaimau: 0 chờ duyệt | 1 đã duyệt | 2 từ chối)
    // ==================================================================
    public static final int DON_CHO_DUYET = 0;
    public static final int DON_DA_DUYET = 1;
    public static final int DON_TU_CHOI = 2;

    /** 1 dòng đơn hàng áo thiết kế hiện ở trang QTV. */
    public static class DonMau {
        private int matrangthai;
        private int madonhang;
        private String makhachhang;
        private String hoten;
        private String masanpham;
        private String kichco;
        private int soluong;
        private int giaban;
        private int phimau;
        private int matkmau;
        private String motamau;
        private String ngaymua;
        private int tinhtrang;
        private int trangthaimau;
        private String ghichumau;
        private String ngayduyet;

        public int getMatrangthai() { return matrangthai; }
        public int getMadonhang() { return madonhang; }
        public String getMakhachhang() { return makhachhang; }
        public String getHoten() { return hoten; }
        public String getMasanpham() { return masanpham; }
        public String getKichco() { return kichco; }
        public int getSoluong() { return soluong; }
        public int getGiaban() { return giaban; }
        public int getPhimau() { return phimau; }
        public int getMatkmau() { return matkmau; }
        public String getMotamau() { return motamau; }
        public String getNgaymua() { return ngaymua; }
        public int getTinhtrang() { return tinhtrang; }
        public int getTrangthaimau() { return trangthaimau; }
        public String getGhichumau() { return ghichumau; }
        public String getNgayduyet() { return ngayduyet; }
        public int getThanhtien() { return giaban * soluong; }
        public MauAoChup getMauAo() { return MauAoChup.doc(motamau); }
    }

    /**
     * Dòng đơn áo thiết kế cho QTV. dh: "cho" (chờ duyệt, mặc định) | "duyet" | "tuchoi" | "all".
     * "Chờ duyệt" chỉ lấy đơn còn "Chờ xác nhận" (khách đã tự hủy thì không cần duyệt nữa).
     */
    public ArrayList<DonMau> layDonMau(String dh) {
        ArrayList<DonMau> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT t.matrangthai, ISNULL(t.madonhang, 0) AS madonhang, t.makhachhang, d.hoten, t.masanpham, t.kichco, t.soluong, t.giaban, "
                + "t.phimau, ISNULL(t.matkmau, 0) AS matkmau, t.motamau, ISNULL(t.tinhtrang, 0) AS tinhtrang, t.trangthaimau, t.ghichumau, "
                + "CONVERT(VARCHAR(10), t.ngaymua, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaymua, 108) AS ngaymua_text, "
                + "CONVERT(VARCHAR(10), t.ngayduyetmau, 103) + ' ' + CONVERT(VARCHAR(5), t.ngayduyetmau, 108) AS ngayduyet_text "
                + "FROM trangthai t LEFT JOIN donhang d ON d.madonhang = t.madonhang "
                + "WHERE t.motamau IS NOT NULL AND t.trangthaimau IS NOT NULL ");
        if ("duyet".equals(dh)) {
            sql.append("AND t.trangthaimau = 1 ");
        } else if ("tuchoi".equals(dh)) {
            sql.append("AND t.trangthaimau = 2 ");
        } else if (!"all".equals(dh)) {
            sql.append("AND t.trangthaimau = 0 AND ISNULL(t.tinhtrang, 0) = 0 ");
        }
        sql.append("ORDER BY t.ngaymua DESC");
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql.toString());
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                DonMau m = new DonMau();
                m.matrangthai = rs.getInt("matrangthai");
                m.madonhang = rs.getInt("madonhang");
                m.makhachhang = rs.getString("makhachhang");
                m.hoten = rs.getString("hoten");
                m.masanpham = rs.getString("masanpham");
                m.kichco = rs.getString("kichco");
                m.soluong = rs.getInt("soluong");
                m.giaban = rs.getInt("giaban");
                m.phimau = rs.getInt("phimau");
                m.matkmau = rs.getInt("matkmau");
                m.motamau = rs.getString("motamau");
                m.tinhtrang = rs.getInt("tinhtrang");
                m.trangthaimau = rs.getInt("trangthaimau");
                m.ghichumau = rs.getString("ghichumau");
                m.ngaymua = rs.getString("ngaymua_text");
                m.ngayduyet = rs.getString("ngayduyet_text");
                ds.add(m);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Số dòng đơn áo thiết kế đang chờ QTV duyệt (hiện ở thẻ thống kê). */
    public int demDonChoDuyet() {
        String sql = "SELECT COUNT(*) FROM trangthai WHERE motamau IS NOT NULL AND trangthaimau = 0 AND ISNULL(tinhtrang, 0) = 0";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * Số dòng đơn áo thiết kế theo kết quả QTV xử lý (đếm thẳng từ bảng trangthai nên LUÔN khớp với các thao tác duyệt / từ chối).
     *
     * @return {chờ duyệt, đã duyệt, từ chối}  (từ chối = SỐ LẦN QTV đã từ chối đơn)
     */
    public int[] thongKeDon() {
        int[] kq = new int[3];
        String sql = "SELECT ISNULL(SUM(CASE WHEN trangthaimau = 0 AND ISNULL(tinhtrang, 0) = 0 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthaimau = 1 THEN 1 ELSE 0 END), 0), "
                + "ISNULL(SUM(CASE WHEN trangthaimau = 2 THEN 1 ELSE 0 END), 0) "
                + "FROM trangthai WHERE motamau IS NOT NULL AND trangthaimau IS NOT NULL";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (int i = 0; i < 3; i++) {
                    kq[i] = rs.getInt(i + 1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** true nếu dòng đơn là áo thiết kế mà QTV CHƯA duyệt (đang chờ) -> trang Cập nhật trạng thái không được xử lý. */
    public static boolean chuaDuocDuyetMau(int matrangthai) {
        String sql = "SELECT 1 FROM trangthai WHERE matrangthai = ? AND trangthaimau = 0";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, matrangthai);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * QTV DUYỆT dòng đơn: chuyển sang "đã duyệt" -> đơn hiện ở trang Cập nhật trạng thái đơn hàng (Chờ xác nhận).
     * Đồng thời thiết kế gốc (nếu còn) đang "Mới" được đánh dấu "Đã duyệt".
     *
     * @return 1 thành công; 0 không duyệt được (đã xử lý rồi / khách đã hủy / đơn đang bị khóa).
     */
    public int duyetDon(int matrangthai) {
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try {
                int matk = 0;
                String email = null;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT ISNULL(matkmau, 0), makhachhang FROM trangthai WHERE matrangthai = ?")) {
                    ps.setInt(1, matrangthai);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            matk = rs.getInt(1);
                            email = rs.getString(2);
                        }
                    }
                }
                int n;
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE trangthai SET trangthaimau = 1, ghichumau = NULL, ngayduyetmau = GETDATE() "
                        + "WHERE matrangthai = ? AND trangthaimau = 0 AND ISNULL(tinhtrang, 0) = 0" + TrangThaiDAO.DK_KHONG_KHOA)) {
                    ps.setInt(1, matrangthai);
                    n = ps.executeUpdate();
                }
                if (n > 0 && matk > 0) {
                    try (PreparedStatement ps = con.prepareStatement(
                            "UPDATE thietkemauao SET trangthai = ?, ngaycapnhat = GETDATE() WHERE mathietke = ? AND makhachhang = ? AND trangthai = ?")) {
                        ps.setInt(1, ThietKeMauAo.DA_DUYET);
                        ps.setInt(2, matk);
                        ps.setString(3, email);
                        ps.setInt(4, ThietKeMauAo.MOI);
                        ps.executeUpdate();
                    }
                }
                con.commit();
                return n > 0 ? 1 : 0;
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /**
     * QTV TỪ CHỐI dòng đơn (bắt buộc ghi lý do): đơn chuyển "Hủy đơn", hoàn kho + điểm thưởng + mã giảm giá giống mọi đường hủy khác;
     * khách thấy lý do ở trang Đơn hàng.
     *
     * @return 1 thành công; 0 không từ chối được; -2 thiếu lý do.
     */
    public int tuChoiDon(int matrangthai, String lyDo) {
        if (lyDo == null || lyDo.trim().isEmpty()) {
            return -2;
        }
        lyDo = lyDo.trim();
        if (lyDo.length() > GHICHU_TOI_DA) {
            lyDo = lyDo.substring(0, GHICHU_TOI_DA);
        }
        int maDon = 0;
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try {
                String maSp = null;
                int soLuong = 0;
                try (PreparedStatement ps = con.prepareStatement(
                        "SELECT masanpham, soluong, ISNULL(madonhang, 0) FROM trangthai WHERE matrangthai = ?")) {
                    ps.setInt(1, matrangthai);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            maSp = rs.getString(1);
                            soLuong = rs.getInt(2);
                            maDon = rs.getInt(3);
                        }
                    }
                }
                if (maSp == null) {
                    con.rollback();
                    return 0;
                }
                int n;
                // UPDATE có điều kiện: chống 2 QTV / bấm đúp cùng từ chối -> hoàn kho 2 lần
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE trangthai SET trangthaimau = 2, ghichumau = ?, ngayduyetmau = GETDATE(), tinhtrang = 3 "
                        + "WHERE matrangthai = ? AND trangthaimau = 0 AND ISNULL(tinhtrang, 0) = 0" + TrangThaiDAO.DK_KHONG_KHOA)) {
                    ps.setString(1, lyDo);
                    ps.setInt(2, matrangthai);
                    n = ps.executeUpdate();
                }
                if (n > 0) {
                    // Đồng bộ thiết kế gốc: QTV từ chối đơn thì thiết kế cũng chuyển "Từ chối" kèm lý do
                    // (thẻ "Mới" / "Từ chối" ở trang QTV tự nhảy số, khách thấy lý do ở trang Thiết kế màu áo).
                    int matk = 0;
                    String email = null;
                    try (PreparedStatement ps = con.prepareStatement(
                            "SELECT ISNULL(matkmau, 0), makhachhang FROM trangthai WHERE matrangthai = ?")) {
                        ps.setInt(1, matrangthai);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next()) {
                                matk = rs.getInt(1);
                                email = rs.getString(2);
                            }
                        }
                    }
                    if (matk > 0) {
                        try (PreparedStatement ps = con.prepareStatement(
                                "UPDATE thietkemauao SET trangthai = ?, ghichuadmin = ?, ngaycapnhat = GETDATE() "
                                + "WHERE mathietke = ? AND makhachhang = ? AND trangthai <> ?")) {
                            ps.setInt(1, ThietKeMauAo.TU_CHOI);
                            ps.setString(2, lyDo);
                            ps.setInt(3, matk);
                            ps.setString(4, email);
                            ps.setInt(5, ThietKeMauAo.TU_CHOI);
                            ps.executeUpdate();
                        }
                    }
                    TrangThaiDAO.hoanKho(con, maSp, soLuong);
                    NguyenXuanLoc.modeldao.DiemThuongDao.xuLyDiemKhiHuy(con, maDon, matrangthai);
                    // Giống mọi đường hủy khác của hệ thống: chỉnh số tiền giao dịch chuyển khoản + tổng tiền đơn (phí ship).
                    TrangThaiDAO.dieuChinhThanhToanChoDongBiHuy(con, maDon);
                    TrangThaiDAO.dongBoSauKhiHuyDong(con, maDon, "QUANLY");
                }
                con.commit();
                if (n > 0) {
                    new TrangThaiDAO().hoanLaiMaGiamGiaNeuHetHieuLuc(maDon);
                }
                return n > 0 ? 1 : 0;
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}
