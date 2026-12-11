package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import model.BaoCaoDanhGia;
import model.TaiKhoanViPham;
import util.BaoCaoSchema;

/**
 * Báo cáo ĐÁNH GIÁ KHÔNG PHÙ HỢP (bảng baocao_danhgia).
 *
 * LUỒNG KHÁCH HÀNG : {@link #guiBaoCao(int, String, String, String)}
 * LUỒNG ADMIN      : tìm kiếm / lọc / chi tiết, {@link #xacNhanViPham(int, String, String)}, {@link #tuChoi(int, String, String)}
 *
 * Nguyên tắc an toàn dữ liệu:
 *  - KHÔNG xóa đánh giá, đơn hàng, tài khoản. Xác nhận vi phạm chỉ bật cờ danhgia.vipham, cộng dangky.socanhcao
 *    và ghi lịch sử + thông báo.
 *  - Xác nhận vi phạm chạy trong 1 transaction, khóa dòng báo cáo / đánh giá / tài khoản (UPDLOCK) nên hai admin
 *    bấm cùng lúc cũng chỉ có 1 người thành công. Báo cáo chỉ chuyển trạng thái 1 chiều từ "Chờ xử lý".
 *  - Chốt chặn cuối ở database: chỉ mục UNIQUE trên lichsu_vipham (mỗi báo cáo, mỗi đánh giá tối đa 1 lần cảnh cáo).
 */
public class BaoCaoDanhGiaDAO {

    // ---- Trạng thái báo cáo (khớp CHECK constraint của bảng) ----
    public static final String TT_CHO = "Chờ xử lý";
    public static final String TT_VI_PHAM = "Đã xác nhận vi phạm";
    public static final String TT_TU_CHOI = "Đã từ chối";

    public static final int TOI_DA_CANH_CAO = TaiKhoanViPham.TOI_DA_CANH_CAO;
    public static final int KICH_THUOC_TRANG = 10;
    public static final int TOI_DA_MO_TA = 500;
    public static final int TOI_THIEU_MO_TA_KHAC = 5;
    public static final int TOI_DA_GHI_CHU = 500;
    public static final String MA_LY_DO_KHAC = "khac";

    /** Lý do báo cáo: mã (gửi từ form) -> nội dung lưu vào database. Chỉ chấp nhận mã nằm trong danh sách này. */
    public static final Map<String, String> LY_DO;

    static {
        LinkedHashMap<String, String> m = new LinkedHashMap<>();
        m.put("spam", "Spam hoặc quảng cáo");
        m.put("xucpham", "Ngôn từ thô tục, xúc phạm");
        m.put("khonglienquan", "Nội dung không liên quan đến sản phẩm");
        m.put("saisuthat", "Thông tin sai sự thật, gây hiểu lầm");
        m.put("thongtincanhan", "Tiết lộ thông tin cá nhân");
        m.put(MA_LY_DO_KHAC, "Khác");
        LY_DO = Collections.unmodifiableMap(m);
    }

    // ---- Kết quả guiBaoCao ----
    public static final int BC_OK = 1;
    public static final int BC_TRUNG = -1;
    public static final int BC_KHONG_HOP_LE = -2;
    public static final int BC_TU_BAO_CAO = -3;
    public static final int BC_DA_VI_PHAM = -4;
    public static final int BC_KHONG_TON_TAI = -5;
    public static final int BC_TAI_KHOAN = -6;
    public static final int BC_CHUA_CAI_DAT = -8;
    public static final int BC_LOI = -9;

    private static final int SQL_LOI_TRUNG_KHOA_1 = 2627;
    private static final int SQL_LOI_TRUNG_KHOA_2 = 2601;

    /** Kết quả xử lý 1 báo cáo của admin. */
    public static class KetQuaXuLy {

        public static final int OK = 1;                  // xác nhận vi phạm + đã cộng 1 cảnh cáo / hoặc từ chối thành công
        public static final int DA_VI_PHAM_TRUOC = 2;    // đánh giá đã được xác nhận vi phạm ở báo cáo khác: không cộng thêm
        public static final int DA_DU_CANH_CAO = 3;      // tài khoản đã đủ 3/3 từ trước: không cộng thêm
        public static final int DA_XU_LY = -1;           // báo cáo đã được xử lý rồi (chống xử lý trùng)
        public static final int KHONG_TIM_THAY = -2;
        public static final int LECH_EMAIL = -3;         // đối chiếu email người viết không khớp -> dừng, không cộng
        public static final int CHUA_CAI_DAT = -8;
        public static final int LOI = -9;

        public int ma;
        public String trangThaiHienTai;   // khi ma = DA_XU_LY
        public String emailNguoiViet;
        public String tenSanPham;
        public String lyDo;
        public int lanCanhCao;            // số lần cảnh cáo của tài khoản sau khi xử lý
        public boolean biKhoa;            // tài khoản vừa bị khóa tự động trong lần xử lý này
        public boolean daKhoaTruoc;       // đủ 3 lần nhưng tài khoản đã ở trạng thái khóa từ trước

        public boolean isThanhCong() {
            return ma == OK || ma == DA_VI_PHAM_TRUOC || ma == DA_DU_CANH_CAO;
        }
    }

    /** Bộ lọc danh sách báo cáo cho admin. Trường null / rỗng = không lọc. */
    public static class BoLoc {

        private String tuKhoa;
        private String trangThai;   // một trong TT_*, hoặc null
        private String lyDo;        // nội dung lý do (giá trị trong LY_DO), hoặc null
        private String sapXep = "uutien";   // uutien | moi | cu

        public String getTuKhoa() { return tuKhoa; }
        public BoLoc setTuKhoa(String v) { this.tuKhoa = v; return this; }

        public String getTrangThai() { return trangThai; }
        public BoLoc setTrangThai(String v) { this.trangThai = v; return this; }

        public String getLyDo() { return lyDo; }
        public BoLoc setLyDo(String v) { this.lyDo = v; return this; }

        public String getSapXep() { return sapXep; }
        public BoLoc setSapXep(String v) {
            this.sapXep = ("moi".equals(v) || "cu".equals(v)) ? v : "uutien";
            return this;
        }
    }

    // =====================================================================
    // Hỗ trợ nội bộ
    // =====================================================================
    private static String lamSach(String s) {
        if (s == null) {
            return null;
        }
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }

    private static boolean rong(String s) {
        return s == null || s.trim().isEmpty();
    }

    private static String cat(String s, int toiDa) {
        if (s == null) {
            return null;
        }
        return s.length() <= toiDa ? s : s.substring(0, toiDa);
    }

    private static String likeArg(String s) {
        String x = s.trim().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_").replace("[", "\\[");
        return "%" + x + "%";
    }

    private static boolean laQuanTriVien(Connection con, String email) {
        try (PreparedStatement ps = con.prepareStatement("SELECT 1 FROM quantrivien WHERE email = ?")) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private static void rollbackQuiet(Connection con) {
        try {
            if (con != null) {
                con.rollback();
            }
        } catch (Exception ignore) {
            // không làm gì
        }
    }

    private static void dongQuiet(Connection con) {
        if (con == null) {
            return;
        }
        try {
            con.setAutoCommit(true);
        } catch (Exception ignore) {
            // không làm gì
        }
        try {
            con.close();
        } catch (Exception ignore) {
            // không làm gì
        }
    }

    /** Mã trạng thái trên URL (cho | vipham | tuchoi) -> giá trị trong database; mã lạ -> null (không lọc). */
    public static String trangThaiTuMa(String ma) {
        if ("cho".equals(ma)) {
            return TT_CHO;
        }
        if ("vipham".equals(ma)) {
            return TT_VI_PHAM;
        }
        if ("tuchoi".equals(ma)) {
            return TT_TU_CHOI;
        }
        return null;
    }

    // =====================================================================
    // Nội dung thông báo (dùng chung cho thông báo trong web và email)
    // =====================================================================
    public static String tieuDeCanhCao(int lan) {
        return "Cảnh cáo lần " + lan + "/" + TOI_DA_CANH_CAO + ": đánh giá của bạn vi phạm quy định";
    }

    public static String noiDungCanhCao(String tenSanPham, String lyDo, int lan) {
        String sp = rong(tenSanPham) ? "một sản phẩm của cửa hàng" : "sản phẩm \"" + cat(tenSanPham.trim(), 120) + "\"";
        StringBuilder sb = new StringBuilder();
        sb.append("Đánh giá của bạn về ").append(sp).append(" đã bị quản trị viên xác nhận vi phạm quy định");
        if (!rong(lyDo)) {
            sb.append(" (lý do: ").append(lyDo.trim()).append(")");
        }
        sb.append(". Đánh giá này được hiển thị với nhãn cảnh báo màu đỏ và không được tính vào điểm trung bình sao. ");
        sb.append("Tài khoản của bạn hiện có ").append(lan).append("/").append(TOI_DA_CANH_CAO).append(" lần cảnh cáo. ");
        if (lan >= TOI_DA_CANH_CAO) {
            sb.append("Do đã đủ ").append(TOI_DA_CANH_CAO).append(" lần cảnh cáo nên tài khoản sẽ bị khóa.");
        } else if (lan == TOI_DA_CANH_CAO - 1) {
            sb.append("Đây là lần cảnh cáo cuối cùng: thêm 1 lần nữa tài khoản sẽ bị khóa.");
        } else {
            sb.append("Khi đủ ").append(TOI_DA_CANH_CAO).append(" lần cảnh cáo, tài khoản sẽ bị khóa tự động.");
        }
        return sb.toString();
    }

    public static String tieuDeKhoa() {
        return "Tài khoản của bạn đã bị khóa";
    }

    public static String noiDungKhoa() {
        return "Bạn đã nhận đủ " + TOI_DA_CANH_CAO + "/" + TOI_DA_CANH_CAO
                + " lần cảnh cáo do đăng đánh giá vi phạm quy định nên tài khoản đã bị khóa tự động và không thể đăng nhập. "
                + "Nếu cần hỗ trợ, vui lòng liên hệ cửa hàng để được xem xét mở khóa.";
    }

    // =====================================================================
    // KHÁCH HÀNG: gửi báo cáo
    // =====================================================================
    /** Thông báo hiển thị cho khách ứng với kết quả {@link #guiBaoCao}. */
    public static String thongBaoBaoCao(int kq) {
        switch (kq) {
            case BC_OK:
                return "Đã gửi báo cáo. Quản trị viên sẽ xem xét đánh giá này, cảm ơn bạn đã góp phần giữ cộng đồng văn minh.";
            case BC_TRUNG:
                return "Bạn đã báo cáo đánh giá này rồi. Báo cáo đang được quản trị viên xem xét.";
            case BC_KHONG_HOP_LE:
                return "Vui lòng chọn lý do báo cáo hợp lệ (chọn \"Khác\" thì cần mô tả ít nhất "
                        + TOI_THIEU_MO_TA_KHAC + " ký tự, tối đa " + TOI_DA_MO_TA + " ký tự).";
            case BC_TU_BAO_CAO:
                return "Bạn không thể báo cáo đánh giá do chính mình viết.";
            case BC_DA_VI_PHAM:
                return "Đánh giá này đã được quản trị viên xác nhận vi phạm, không cần báo cáo thêm.";
            case BC_KHONG_TON_TAI:
                return "Đánh giá không tồn tại hoặc đã bị ẩn.";
            case BC_TAI_KHOAN:
                return "Tài khoản của bạn chưa đủ điều kiện để gửi báo cáo.";
            case BC_CHUA_CAI_DAT:
                return "Chức năng báo cáo đánh giá chưa sẵn sàng (cơ sở dữ liệu chưa được cập nhật). Vui lòng thử lại sau.";
            default:
                return "Hệ thống đang gặp lỗi, vui lòng thử lại sau.";
        }
    }

    /**
     * Khách hàng báo cáo 1 đánh giá. Danh tính người báo cáo CHỈ lấy từ session (do servlet truyền vào).
     * Điều kiện (đánh giá đang hiển thị, chưa bị xác nhận vi phạm, không phải của chính mình, tài khoản báo cáo
     * không bị khóa) được kiểm tra NGAY TRONG câu INSERT ... SELECT nên không thể lách bằng dữ liệu form.
     * Mỗi khách chỉ báo cáo 1 đánh giá 1 lần (UNIQUE madanhgia + emailnguoibaocao).
     *
     * @param maLyDo mã lý do (khóa của {@link #LY_DO})
     */
    public int guiBaoCao(int maDanhGia, String emailNguoiBaoCao, String maLyDo, String moTa) {
        if (maDanhGia <= 0 || rong(emailNguoiBaoCao)) {
            return BC_KHONG_HOP_LE;
        }
        String lyDo = maLyDo == null ? null : LY_DO.get(maLyDo.trim());
        if (lyDo == null) {
            return BC_KHONG_HOP_LE;
        }
        moTa = lamSach(moTa);
        if (moTa != null && moTa.length() > TOI_DA_MO_TA) {
            return BC_KHONG_HOP_LE;
        }
        if (MA_LY_DO_KHAC.equals(maLyDo.trim()) && (moTa == null || moTa.length() < TOI_THIEU_MO_TA_KHAC)) {
            return BC_KHONG_HOP_LE;
        }
        if (!BaoCaoSchema.daCaiDat()) {
            return BC_CHUA_CAI_DAT;
        }
        String email = emailNguoiBaoCao.trim();

        String sql = "INSERT INTO baocao_danhgia (madanhgia, emailnguoibaocao, emailnguoiviet, lydo, motathem) "
                + "SELECT d.madanhgia, ?, d.makhachhang, ?, ? FROM danhgia d "
                + "WHERE d.madanhgia = ? AND d.trangthai = 1 AND d.vipham = 0 "
                + "AND LOWER(d.makhachhang) <> LOWER(?) "
                + "AND EXISTS (SELECT 1 FROM dangky k WHERE k.email = ? AND (k.trangthai IS NULL OR k.trangthai <> N'Đã khóa'))";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, lyDo);
            if (moTa == null) {
                ps.setNull(3, Types.NVARCHAR);
            } else {
                ps.setString(3, moTa);
            }
            ps.setInt(4, maDanhGia);
            ps.setString(5, email);
            ps.setString(6, email);
            if (ps.executeUpdate() > 0) {
                return BC_OK;
            }
            return lyDoKhongGuiDuoc(con, maDanhGia, email);
        } catch (SQLException e) {
            int code = e.getErrorCode();
            if (code == SQL_LOI_TRUNG_KHOA_1 || code == SQL_LOI_TRUNG_KHOA_2) {
                return BC_TRUNG;
            }
            e.printStackTrace();
            return BC_LOI;
        } catch (Exception e) {
            e.printStackTrace();
            return BC_LOI;
        }
    }

    /** INSERT không thêm được dòng nào: tra lại để báo đúng lý do. */
    private int lyDoKhongGuiDuoc(Connection con, int maDanhGia, String email) throws SQLException {
        String sql = "SELECT d.makhachhang, d.trangthai, d.vipham FROM danhgia d WHERE d.madanhgia = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, maDanhGia);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next() || !rs.getBoolean("trangthai")) {
                    return BC_KHONG_TON_TAI;
                }
                if (rs.getBoolean("vipham")) {
                    return BC_DA_VI_PHAM;
                }
                String chu = rs.getString("makhachhang");
                if (chu != null && chu.trim().equalsIgnoreCase(email)) {
                    return BC_TU_BAO_CAO;
                }
            }
        }
        return BC_TAI_KHOAN;
    }

    /** Mã các đánh giá mà khách này đã báo cáo (để đổi nút "Báo cáo" thành "Đã báo cáo"). */
    public Set<Integer> layMaDanhGiaDaBaoCao(String email) {
        Set<Integer> kq = new HashSet<>();
        if (rong(email) || !BaoCaoSchema.daCaiDat()) {
            return kq;
        }
        String sql = "SELECT madanhgia FROM baocao_danhgia WHERE emailnguoibaocao = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    kq.add(rs.getInt(1));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    // =====================================================================
    // ADMIN: danh sách / chi tiết
    // =====================================================================
    private static final String CHON_BAO_CAO
            = "SELECT b.mabaocao, b.madanhgia, b.emailnguoibaocao, b.emailnguoiviet, b.lydo, b.motathem, "
            + "b.trangthai AS ttbaocao, b.ngaybaocao, b.ngayxuly, b.nguoixuly, b.ghichuxuly, b.solancanhcao, "
            + "d.sosao, d.noidung, d.trangthai AS hienthi, d.vipham, d.ngaydanhgia, d.madonhang, d.magoc, "
            + "d.makhachhang AS emaildanhgia, "
            + "kv.email AS emailtk, kv.hoten AS tenviet, kv.sodienthoai AS sdtviet, kv.trangthai AS ttviet, "
            + "kv.socanhcao AS canhcaoviet, kv.ngaykhoa, kv.lydokhoa, "
            + "kb.hoten AS tenbaocao, "
            + "p.masanpham AS masanphamdaidien, p.tensanpham, p.hinhanh, "
            + "(SELECT COUNT(*) FROM baocao_danhgia x WHERE x.madanhgia = b.madanhgia AND x.mabaocao <> b.mabaocao) AS baocaokhac ";

    private static final String NOI_BANG
            = "FROM baocao_danhgia b "
            + "JOIN danhgia d ON d.madanhgia = b.madanhgia "
            + "LEFT JOIN dangky kv ON kv.email = d.makhachhang "
            + "LEFT JOIN dangky kb ON kb.email = b.emailnguoibaocao "
            + "OUTER APPLY (SELECT TOP 1 n.masanpham, n.tensanpham, n.hinhanh "
            + "             FROM nguoiban n WHERE n.magoc = d.magoc ORDER BY n.masanpham) p ";

    private static String where(BoLoc loc, List<String> params) {
        StringBuilder w = new StringBuilder("WHERE 1 = 1 ");
        if (loc == null) {
            return w.toString();
        }
        if (!rong(loc.getTuKhoa())) {
            String tk = loc.getTuKhoa().trim();
            String maSo = tk.startsWith("#") ? tk.substring(1).trim() : tk;
            w.append("AND (CAST(b.mabaocao AS VARCHAR(20)) = ? ")
                    .append("OR kv.hoten LIKE ? ESCAPE '\\' ")
                    .append("OR d.makhachhang LIKE ? ESCAPE '\\' ")
                    .append("OR kb.hoten LIKE ? ESCAPE '\\' ")
                    .append("OR b.emailnguoibaocao LIKE ? ESCAPE '\\' ")
                    .append("OR p.tensanpham LIKE ? ESCAPE '\\' ")
                    .append("OR d.noidung LIKE ? ESCAPE '\\') ");
            params.add(maSo);
            String like = likeArg(tk);
            for (int i = 0; i < 6; i++) {
                params.add(like);
            }
        }
        if (!rong(loc.getTrangThai())) {
            w.append("AND b.trangthai = ? ");
            params.add(loc.getTrangThai());
        }
        if (!rong(loc.getLyDo())) {
            w.append("AND b.lydo = ? ");
            params.add(loc.getLyDo());
        }
        return w.toString();
    }

    private static void gan(PreparedStatement ps, List<String> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            ps.setString(i + 1, params.get(i));
        }
    }

    private static BaoCaoDanhGia doc(ResultSet rs) throws SQLException {
        BaoCaoDanhGia b = new BaoCaoDanhGia();
        b.setMaBaoCao(rs.getInt("mabaocao"));
        b.setMaDanhGia(rs.getInt("madanhgia"));
        b.setEmailNguoiBaoCao(rs.getString("emailnguoibaocao"));
        b.setEmailNguoiViet(rs.getString("emailnguoiviet"));
        b.setLyDo(rs.getString("lydo"));
        b.setMoTaThem(rs.getString("motathem"));
        b.setTrangThai(rs.getString("ttbaocao"));
        b.setNgayBaoCao(rs.getTimestamp("ngaybaocao"));
        b.setNgayXuLy(rs.getTimestamp("ngayxuly"));
        b.setNguoiXuLy(rs.getString("nguoixuly"));
        b.setGhiChuXuLy(rs.getString("ghichuxuly"));
        int lan = rs.getInt("solancanhcao");
        b.setSoLanCanhCao(rs.wasNull() ? null : Integer.valueOf(lan));

        int sao = rs.getInt("sosao");
        b.setSoSao(rs.wasNull() ? null : Integer.valueOf(sao));
        b.setNoiDungDanhGia(rs.getString("noidung"));
        b.setDanhGiaHienThi(rs.getBoolean("hienthi"));
        b.setDanhGiaViPham(rs.getBoolean("vipham"));
        b.setNgayDanhGia(rs.getTimestamp("ngaydanhgia"));
        int dh = rs.getInt("madonhang");
        b.setMaDonHang(rs.wasNull() ? null : Integer.valueOf(dh));
        b.setMaGoc(rs.getString("magoc"));
        b.setEmailTrongDanhGia(rs.getString("emaildanhgia"));

        b.setCoTaiKhoanNguoiViet(rs.getString("emailtk") != null);
        b.setTenNguoiViet(rs.getString("tenviet"));
        b.setSdtNguoiViet(rs.getString("sdtviet"));
        b.setTrangThaiTaiKhoanViet(rs.getString("ttviet"));
        b.setSoCanhCaoNguoiViet(rs.getInt("canhcaoviet"));
        b.setNgayKhoa(rs.getTimestamp("ngaykhoa"));
        b.setLyDoKhoa(rs.getString("lydokhoa"));

        b.setTenNguoiBaoCao(rs.getString("tenbaocao"));
        b.setMaSanPhamDaiDien(rs.getString("masanphamdaidien"));
        b.setTenSanPham(rs.getString("tensanpham"));
        b.setHinhAnh(rs.getString("hinhanh"));
        b.setSoBaoCaoKhac(rs.getInt("baocaokhac"));
        return b;
    }

    /** Tìm kiếm + lọc + sắp xếp + phân trang (trang đánh số từ 1). */
    public ArrayList<BaoCaoDanhGia> timKiem(BoLoc loc, int trang, int kichThuoc) {
        ArrayList<BaoCaoDanhGia> ds = new ArrayList<>();
        if (!BaoCaoSchema.daCaiDat()) {
            return ds;
        }
        if (trang < 1) {
            trang = 1;
        }
        if (kichThuoc < 1) {
            kichThuoc = KICH_THUOC_TRANG;
        }
        String sapXep = loc == null ? "uutien" : loc.getSapXep();
        String order;
        if ("cu".equals(sapXep)) {
            order = "ORDER BY b.ngaybaocao ASC, b.mabaocao ASC ";
        } else if ("moi".equals(sapXep)) {
            order = "ORDER BY b.ngaybaocao DESC, b.mabaocao DESC ";
        } else {
            order = "ORDER BY CASE WHEN b.trangthai = N'Chờ xử lý' THEN 0 ELSE 1 END, b.ngaybaocao DESC, b.mabaocao DESC ";
        }
        List<String> params = new ArrayList<>();
        String sql = CHON_BAO_CAO + NOI_BANG + where(loc, params) + order + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            gan(ps, params);
            ps.setInt(params.size() + 1, (trang - 1) * kichThuoc);
            ps.setInt(params.size() + 2, kichThuoc);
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

    /** Tổng số báo cáo thỏa bộ lọc (để phân trang trên tập đã lọc). */
    public int dem(BoLoc loc) {
        if (!BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        List<String> params = new ArrayList<>();
        String sql = "SELECT COUNT(*) " + NOI_BANG + where(loc, params);
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            gan(ps, params);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /** [0] tổng báo cáo, [1] chờ xử lý, [2] đã xác nhận vi phạm, [3] đã từ chối. */
    public int[] thongKe() {
        int[] kq = new int[4];
        if (!BaoCaoSchema.daCaiDat()) {
            return kq;
        }
        String sql = "SELECT COUNT(*) AS tong, "
                + "SUM(CASE WHEN trangthai = N'Chờ xử lý' THEN 1 ELSE 0 END) AS cho, "
                + "SUM(CASE WHEN trangthai = N'Đã xác nhận vi phạm' THEN 1 ELSE 0 END) AS vipham, "
                + "SUM(CASE WHEN trangthai = N'Đã từ chối' THEN 1 ELSE 0 END) AS tuchoi "
                + "FROM baocao_danhgia";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                kq[0] = rs.getInt("tong");
                kq[1] = rs.getInt("cho");
                kq[2] = rs.getInt("vipham");
                kq[3] = rs.getInt("tuchoi");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** Chi tiết 1 báo cáo kèm đánh giá, tài khoản người viết, người báo cáo. null nếu không tồn tại. */
    public BaoCaoDanhGia layChiTiet(int maBaoCao) {
        if (!BaoCaoSchema.daCaiDat()) {
            return null;
        }
        String sql = CHON_BAO_CAO + NOI_BANG + "WHERE b.mabaocao = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, maBaoCao);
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

    // =====================================================================
    // ADMIN: xử lý báo cáo
    // =====================================================================
    /** Chuyển báo cáo khỏi "Chờ xử lý". Điều kiện trangthai = "Chờ xử lý" là chốt chống xử lý trùng. */
    private static int capNhatBaoCao(Connection con, int maBaoCao, String trangThaiMoi, String nguoiXuLy,
            String ghiChu, Integer lanCanhCao) throws SQLException {
        String sql = "UPDATE baocao_danhgia SET trangthai = ?, ngayxuly = GETDATE(), nguoixuly = ?, ghichuxuly = ?, "
                + "solancanhcao = ? WHERE mabaocao = ? AND trangthai = N'Chờ xử lý'";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, trangThaiMoi);
            ps.setString(2, cat(nguoiXuLy, 100));
            ps.setString(3, cat(ghiChu, TOI_DA_GHI_CHU));
            if (lanCanhCao == null) {
                ps.setNull(4, Types.INTEGER);
            } else {
                ps.setInt(4, lanCanhCao);
            }
            ps.setInt(5, maBaoCao);
            return ps.executeUpdate();
        }
    }

    /** Các báo cáo khác còn chờ xử lý của CÙNG đánh giá: xử lý theo cùng kết luận, KHÔNG cộng thêm cảnh cáo. */
    private static void xuLyBaoCaoCungDanhGia(Connection con, int maDanhGia, int maBaoCaoChinh, String nguoiXuLy)
            throws SQLException {
        String sql = "UPDATE baocao_danhgia SET trangthai = N'Đã xác nhận vi phạm', ngayxuly = GETDATE(), nguoixuly = ?, "
                + "ghichuxuly = ? WHERE madanhgia = ? AND mabaocao <> ? AND trangthai = N'Chờ xử lý'";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, cat(nguoiXuLy, 100));
            ps.setString(2, "Xử lý cùng báo cáo #" + maBaoCaoChinh
                    + " vì cùng một đánh giá; không cộng thêm cảnh cáo.");
            ps.setInt(3, maDanhGia);
            ps.setInt(4, maBaoCaoChinh);
            ps.executeUpdate();
        }
    }

    /**
     * ADMIN XÁC NHẬN VI PHẠM. Toàn bộ trong 1 transaction:
     *  1. khóa dòng báo cáo; chỉ xử lý khi còn "Chờ xử lý" (chống xử lý trùng);
     *  2. truy xuất đánh giá và ĐÚNG tài khoản người viết, ĐỐI CHIẾU EMAIL (email lưu lúc báo cáo = email chủ đánh giá = email tài khoản);
     *  3. đánh dấu đánh giá vi phạm (hiện đỏ, loại khỏi điểm trung bình), cộng 1 cảnh cáo, ghi lịch sử, gửi thông báo;
     *  4. đủ 3 lần cảnh cáo thì khóa tài khoản + gửi thông báo khóa.
     * Bất kỳ bước nào lỗi thì hủy toàn bộ (rollback), không để dữ liệu nửa chừng.
     */
    public KetQuaXuLy xacNhanViPham(int maBaoCao, String nguoiXuLy, String ghiChu) {
        KetQuaXuLy kq = new KetQuaXuLy();
        if (!BaoCaoSchema.daCaiDat()) {
            kq.ma = KetQuaXuLy.CHUA_CAI_DAT;
            return kq;
        }
        ghiChu = cat(lamSach(ghiChu), TOI_DA_GHI_CHU);
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            if (con == null) {
                kq.ma = KetQuaXuLy.LOI;
                return kq;
            }
            con.setAutoCommit(false);

            // ---- 1) Khóa dòng báo cáo ----
            int maDanhGia;
            String emailBaoCaoViet;
            String lyDo;
            String trangThai;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT madanhgia, emailnguoiviet, lydo, trangthai FROM baocao_danhgia WITH (UPDLOCK, ROWLOCK) "
                    + "WHERE mabaocao = ?")) {
                ps.setInt(1, maBaoCao);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        kq.ma = KetQuaXuLy.KHONG_TIM_THAY;
                        return kq;
                    }
                    maDanhGia = rs.getInt("madanhgia");
                    emailBaoCaoViet = rs.getString("emailnguoiviet");
                    lyDo = rs.getString("lydo");
                    trangThai = rs.getString("trangthai");
                }
            }
            kq.lyDo = lyDo;
            if (!TT_CHO.equals(trangThai)) {
                con.rollback();
                kq.ma = KetQuaXuLy.DA_XU_LY;
                kq.trangThaiHienTai = trangThai;
                return kq;
            }

            // ---- 2) Đánh giá bị báo cáo ----
            String emailDanhGia;
            String noiDung;
            boolean daViPham;
            String tenSanPham;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT d.makhachhang, d.noidung, d.vipham, p.tensanpham FROM danhgia d WITH (UPDLOCK, ROWLOCK) "
                    + "OUTER APPLY (SELECT TOP 1 n.tensanpham FROM nguoiban n WHERE n.magoc = d.magoc "
                    + "             ORDER BY n.masanpham) p WHERE d.madanhgia = ?")) {
                ps.setInt(1, maDanhGia);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        kq.ma = KetQuaXuLy.KHONG_TIM_THAY;
                        return kq;
                    }
                    emailDanhGia = rs.getString("makhachhang");
                    noiDung = rs.getString("noidung");
                    daViPham = rs.getBoolean("vipham");
                    tenSanPham = rs.getString("tensanpham");
                }
            }
            kq.tenSanPham = tenSanPham;

            // ---- 2b) Đối chiếu email: báo cáo <-> đánh giá <-> tài khoản ----
            if (emailDanhGia == null || emailBaoCaoViet == null
                    || !emailDanhGia.trim().equalsIgnoreCase(emailBaoCaoViet.trim())) {
                con.rollback();
                kq.ma = KetQuaXuLy.LECH_EMAIL;
                return kq;
            }
            String emailTk;
            int soCanhCaoCu;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT email, socanhcao FROM dangky WITH (UPDLOCK, ROWLOCK) WHERE email = ?")) {
                ps.setString(1, emailDanhGia.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        kq.ma = KetQuaXuLy.LECH_EMAIL;
                        return kq;
                    }
                    emailTk = rs.getString("email");
                    soCanhCaoCu = rs.getInt("socanhcao");
                }
            }
            if (emailTk == null || !emailTk.trim().equalsIgnoreCase(emailDanhGia.trim())) {
                con.rollback();
                kq.ma = KetQuaXuLy.LECH_EMAIL;
                return kq;
            }
            kq.emailNguoiViet = emailTk;

            // ---- 3a) Đánh giá đã được xác nhận vi phạm bởi báo cáo khác: không cộng thêm ----
            if (daViPham) {
                if (capNhatBaoCao(con, maBaoCao, TT_VI_PHAM, nguoiXuLy,
                        "Đánh giá đã được xác nhận vi phạm từ báo cáo khác trước đó; không cộng thêm cảnh cáo.", null) != 1) {
                    con.rollback();
                    kq.ma = KetQuaXuLy.DA_XU_LY;
                    return kq;
                }
                con.commit();
                kq.ma = KetQuaXuLy.DA_VI_PHAM_TRUOC;
                kq.lanCanhCao = soCanhCaoCu;
                return kq;
            }

            // ---- 3b) Đánh dấu đánh giá vi phạm (đổi cờ, KHÔNG xóa gì) ----
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE danhgia SET vipham = 1, ngayvipham = GETDATE() WHERE madanhgia = ? AND vipham = 0")) {
                ps.setInt(1, maDanhGia);
                if (ps.executeUpdate() != 1) {
                    con.rollback();
                    kq.ma = KetQuaXuLy.LOI;
                    return kq;
                }
            }

            // ---- 3c) Tài khoản đã đủ 3/3 từ trước: vẫn đánh dấu đánh giá nhưng KHÔNG cộng quá mức tối đa ----
            if (soCanhCaoCu >= TOI_DA_CANH_CAO) {
                if (capNhatBaoCao(con, maBaoCao, TT_VI_PHAM, nguoiXuLy,
                        "Tài khoản đã đủ " + TOI_DA_CANH_CAO + "/" + TOI_DA_CANH_CAO
                        + " lần cảnh cáo; đánh giá được đánh dấu vi phạm nhưng không cộng thêm.", null) != 1) {
                    con.rollback();
                    kq.ma = KetQuaXuLy.DA_XU_LY;
                    return kq;
                }
                xuLyBaoCaoCungDanhGia(con, maDanhGia, maBaoCao, nguoiXuLy);
                con.commit();
                kq.ma = KetQuaXuLy.DA_DU_CANH_CAO;
                kq.lanCanhCao = soCanhCaoCu;
                return kq;
            }

            // ---- 3d) Cộng đúng 1 lần cảnh cáo (khóa lạc quan theo số cũ) ----
            int lan = soCanhCaoCu + 1;
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE dangky SET socanhcao = ? WHERE email = ? AND socanhcao = ?")) {
                ps.setInt(1, lan);
                ps.setString(2, emailTk);
                ps.setInt(3, soCanhCaoCu);
                if (ps.executeUpdate() != 1) {
                    con.rollback();
                    kq.ma = KetQuaXuLy.LOI;
                    return kq;
                }
            }
            if (capNhatBaoCao(con, maBaoCao, TT_VI_PHAM, nguoiXuLy, ghiChu, lan) != 1) {
                con.rollback();
                kq.ma = KetQuaXuLy.DA_XU_LY;
                return kq;
            }
            xuLyBaoCaoCungDanhGia(con, maDanhGia, maBaoCao, nguoiXuLy);

            TaiKhoanViPhamDAO.ghiLichSu(con, emailTk, TaiKhoanViPhamDAO.LOAI_CANH_CAO, lan, maDanhGia, maBaoCao,
                    lyDo, noiDung, tenSanPham, nguoiXuLy, ghiChu);
            ThongBaoDAO.them(con, emailTk, ThongBaoDAO.LOAI_CANH_CAO, tieuDeCanhCao(lan),
                    noiDungCanhCao(tenSanPham, lyDo, lan), maDanhGia);

            // ---- 4) Đủ 3 lần: khóa tài khoản tự động + thông báo khóa ----
            // Tài khoản QUẢN TRỊ VIÊN không bao giờ bị tự động khóa (tránh admin tự bị chặn khỏi hệ thống).
            if (lan >= TOI_DA_CANH_CAO && !laQuanTriVien(con, emailTk)) {
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE dangky SET trangthai = N'Đã khóa', ngaykhoa = GETDATE(), lydokhoa = ? "
                        + "WHERE email = ? AND (trangthai IS NULL OR trangthai <> N'Đã khóa')")) {
                    ps.setString(1, "Đủ " + TOI_DA_CANH_CAO + " lần cảnh cáo do đăng đánh giá vi phạm quy định");
                    ps.setString(2, emailTk);
                    if (ps.executeUpdate() == 1) {
                        TaiKhoanViPhamDAO.ghiLichSu(con, emailTk, TaiKhoanViPhamDAO.LOAI_KHOA, null, maDanhGia, maBaoCao,
                                null, null, null, nguoiXuLy,
                                "Tự động khóa khi đủ " + TOI_DA_CANH_CAO + "/" + TOI_DA_CANH_CAO + " lần cảnh cáo.");
                        ThongBaoDAO.them(con, emailTk, ThongBaoDAO.LOAI_KHOA, tieuDeKhoa(), noiDungKhoa(), null);
                        kq.biKhoa = true;
                    } else {
                        kq.daKhoaTruoc = true;
                    }
                }
            }

            con.commit();
            kq.ma = KetQuaXuLy.OK;
            kq.lanCanhCao = lan;
            return kq;
        } catch (SQLException e) {
            rollbackQuiet(con);
            int code = e.getErrorCode();
            if (code == SQL_LOI_TRUNG_KHOA_1 || code == SQL_LOI_TRUNG_KHOA_2) {
                // chỉ mục UNIQUE của lichsu_vipham chặn việc cộng cảnh cáo lần 2 cho cùng báo cáo / đánh giá
                kq.ma = KetQuaXuLy.DA_XU_LY;
                System.err.println("[BaoCaoDanhGia] Chặn cộng cảnh cáo trùng cho báo cáo #" + maBaoCao + ": " + e.getMessage());
            } else {
                e.printStackTrace();
                kq.ma = KetQuaXuLy.LOI;
            }
            return kq;
        } catch (Exception e) {
            e.printStackTrace();
            rollbackQuiet(con);
            kq.ma = KetQuaXuLy.LOI;
            return kq;
        } finally {
            dongQuiet(con);
        }
    }

    /** ADMIN TỪ CHỐI báo cáo: chỉ đổi trạng thái báo cáo, không đụng tới đánh giá và tài khoản. */
    public KetQuaXuLy tuChoi(int maBaoCao, String nguoiXuLy, String ghiChu) {
        KetQuaXuLy kq = new KetQuaXuLy();
        if (!BaoCaoSchema.daCaiDat()) {
            kq.ma = KetQuaXuLy.CHUA_CAI_DAT;
            return kq;
        }
        ghiChu = cat(lamSach(ghiChu), TOI_DA_GHI_CHU);
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            if (con == null) {
                kq.ma = KetQuaXuLy.LOI;
                return kq;
            }
            con.setAutoCommit(false);
            int soDong = capNhatBaoCao(con, maBaoCao, TT_TU_CHOI, nguoiXuLy, ghiChu, null);
            if (soDong == 1) {
                con.commit();
                kq.ma = KetQuaXuLy.OK;
                return kq;
            }
            // Không cập nhật được dòng nào: báo cáo không tồn tại hay đã được xử lý rồi?
            try (PreparedStatement ps = con.prepareStatement("SELECT trangthai FROM baocao_danhgia WHERE mabaocao = ?")) {
                ps.setInt(1, maBaoCao);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        kq.ma = KetQuaXuLy.DA_XU_LY;
                        kq.trangThaiHienTai = rs.getString(1);
                    } else {
                        kq.ma = KetQuaXuLy.KHONG_TIM_THAY;
                    }
                }
            }
            con.rollback();
            return kq;
        } catch (Exception e) {
            e.printStackTrace();
            rollbackQuiet(con);
            kq.ma = KetQuaXuLy.LOI;
            return kq;
        } finally {
            dongQuiet(con);
        }
    }
}
