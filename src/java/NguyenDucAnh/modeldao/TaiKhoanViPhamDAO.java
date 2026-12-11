package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.LichSuViPham;
import model.TaiKhoanViPham;
import util.BaoCaoSchema;

/**
 * Cảnh cáo tích lũy theo TÀI KHOẢN: số lần cảnh cáo, trạng thái khóa, lịch sử vi phạm, mở khóa.
 *
 * Khóa tài khoản dùng lại cột dangky.trangthai = "Đã khóa" của hệ thống cũ (đăng nhập đã chặn sẵn),
 * nên khóa tự động khi đủ 3 lần cảnh cáo và khóa thủ công ở trang Quản trị viên cùng một cơ chế.
 */
public class TaiKhoanViPhamDAO {

    public static final int TOI_DA_CANH_CAO = TaiKhoanViPham.TOI_DA_CANH_CAO;
    public static final int KICH_THUOC_TRANG = 10;

    public static final String DA_KHOA = "Đã khóa";
    public static final String DANG_HOAT_DONG = "Đang hoạt động";

    public static final String LOAI_CANH_CAO = "CANH_CAO";
    public static final String LOAI_KHOA = "KHOA";
    public static final String LOAI_MO_KHOA = "MO_KHOA";

    // ---- Kết quả moKhoa ----
    public static final int MO_OK = 1;
    public static final int MO_KHONG_BI_KHOA = 0;
    public static final int MO_KHONG_TIM_THAY = -1;
    public static final int MO_CHUA_CAI_DAT = -8;
    public static final int MO_LOI = -9;

    private static String cat(String s, int toiDa) {
        if (s == null) {
            return null;
        }
        return s.length() <= toiDa ? s : s.substring(0, toiDa);
    }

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

    private static String likeArg(String s) {
        String x = s.trim().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_").replace("[", "\\[");
        return "%" + x + "%";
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

    // =====================================================================
    // Dùng chung trong transaction của DAO khác
    // =====================================================================
    /** Ghi 1 dòng lịch sử vi phạm bằng CHÍNH kết nối (transaction) của DAO gọi. */
    public static void ghiLichSu(Connection con, String email, String loai, Integer lanCanhCao, Integer maDanhGia,
            Integer maBaoCao, String lyDo, String noiDungDanhGia, String tenSanPham, String nguoiXuLy, String ghiChu)
            throws SQLException {
        String sql = "INSERT INTO lichsu_vipham (email, loai, lancanhcao, madanhgia, mabaocao, lydo, "
                + "noidungdanhgia, tensanpham, nguoixuly, ghichu) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, loai);
            if (lanCanhCao == null) {
                ps.setNull(3, Types.INTEGER);
            } else {
                ps.setInt(3, lanCanhCao);
            }
            if (maDanhGia == null) {
                ps.setNull(4, Types.INTEGER);
            } else {
                ps.setInt(4, maDanhGia);
            }
            if (maBaoCao == null) {
                ps.setNull(5, Types.INTEGER);
            } else {
                ps.setInt(5, maBaoCao);
            }
            ps.setString(6, cat(lyDo, 100));
            ps.setString(7, cat(noiDungDanhGia, 1000));
            ps.setString(8, cat(tenSanPham, 200));
            ps.setString(9, cat(nguoiXuLy, 100));
            ps.setString(10, cat(ghiChu, 500));
            ps.executeUpdate();
        }
    }

    // =====================================================================
    // Khách hàng / đăng nhập
    // =====================================================================
    /** Số lần cảnh cáo hiện tại của tài khoản (0 nếu chưa cài migration hoặc không có tài khoản). */
    public int laySoCanhCao(String email) {
        if (rong(email) || !BaoCaoSchema.coCotCanhCao()) {
            return 0;
        }
        String sql = "SELECT socanhcao FROM dangky WHERE email = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    /** Tài khoản đang bị khóa VÌ đủ số lần cảnh cáo (khác với khóa thủ công của admin). */
    public boolean biKhoaDoViPham(String email) {
        if (rong(email) || !BaoCaoSchema.coCotCanhCao()) {
            return false;
        }
        String sql = "SELECT 1 FROM dangky WHERE email = ? AND trangthai = N'Đã khóa' AND socanhcao >= ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            ps.setInt(2, TOI_DA_CANH_CAO);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            return false;   // lỗi kiểm tra không bao giờ được làm hỏng đăng nhập / phiên làm việc
        }
    }

    /** Thông báo hiện ở trang đăng nhập khi tài khoản bị khóa do vi phạm; null nếu là khóa thường. */
    public String layThongBaoDangNhapBiKhoa(String email) {
        if (!biKhoaDoViPham(email)) {
            return null;
        }
        return "Tài khoản của bạn đã bị khóa do nhận đủ " + TOI_DA_CANH_CAO
                + " lần cảnh cáo vì đăng đánh giá vi phạm quy định. Vui lòng liên hệ cửa hàng để được hỗ trợ mở khóa.";
    }

    // =====================================================================
    // Quản trị: danh sách tài khoản vi phạm
    // =====================================================================
    private static final String TU_KHOA_DANH_SACH
            = "FROM dangky k WHERE (k.socanhcao > 0 OR EXISTS (SELECT 1 FROM lichsu_vipham h WHERE h.email = k.email)) ";

    /** loc: "" (tất cả) | "khoa" (đang bị khóa) | "canhcao" (có cảnh cáo, chưa bị khóa). */
    private static String dieuKien(String tuKhoa, String loc, List<Object> params) {
        StringBuilder w = new StringBuilder();
        if (!rong(tuKhoa)) {
            w.append("AND (k.hoten LIKE ? ESCAPE '\\' OR k.email LIKE ? ESCAPE '\\' OR k.sodienthoai LIKE ? ESCAPE '\\') ");
            String like = likeArg(tuKhoa);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if ("khoa".equals(loc)) {
            w.append("AND k.trangthai = N'Đã khóa' ");
        } else if ("canhcao".equals(loc)) {
            w.append("AND k.socanhcao > 0 AND (k.trangthai IS NULL OR k.trangthai <> N'Đã khóa') ");
        }
        return w.toString();
    }

    private static void gan(PreparedStatement ps, List<Object> params) throws SQLException {
        for (int i = 0; i < params.size(); i++) {
            ps.setString(i + 1, (String) params.get(i));
        }
    }

    private static TaiKhoanViPham docTaiKhoan(ResultSet rs) throws SQLException {
        TaiKhoanViPham t = new TaiKhoanViPham();
        t.setEmail(rs.getString("email"));
        t.setHoTen(rs.getString("hoten"));
        t.setSoDienThoai(rs.getString("sodienthoai"));
        t.setSoCanhCao(rs.getInt("socanhcao"));
        t.setTrangThai(rs.getString("trangthai"));
        t.setNgayKhoa(rs.getTimestamp("ngaykhoa"));
        t.setLyDoKhoa(rs.getString("lydokhoa"));
        t.setTongLanViPham(rs.getInt("tongvipham"));
        t.setLanViPhamGanNhat(rs.getTimestamp("gannhat"));
        return t;
    }

    private static final String COT_TAI_KHOAN
            = "SELECT k.email, k.hoten, k.sodienthoai, k.socanhcao, k.trangthai, k.ngaykhoa, k.lydokhoa, "
            + "(SELECT COUNT(*) FROM lichsu_vipham h WHERE h.email = k.email AND h.loai = 'CANH_CAO') AS tongvipham, "
            + "(SELECT MAX(h.ngaytao) FROM lichsu_vipham h WHERE h.email = k.email AND h.loai = 'CANH_CAO') AS gannhat ";

    public ArrayList<TaiKhoanViPham> timKiem(String tuKhoa, String loc, int trang, int kichThuoc) {
        ArrayList<TaiKhoanViPham> ds = new ArrayList<>();
        if (!BaoCaoSchema.daCaiDat()) {
            return ds;
        }
        if (trang < 1) {
            trang = 1;
        }
        if (kichThuoc < 1) {
            kichThuoc = KICH_THUOC_TRANG;
        }
        List<Object> params = new ArrayList<>();
        String sql = COT_TAI_KHOAN + TU_KHOA_DANH_SACH + dieuKien(tuKhoa, loc, params)
                + "ORDER BY CASE WHEN k.trangthai = N'Đã khóa' THEN 0 ELSE 1 END, k.socanhcao DESC, k.hoten, k.email "
                + "OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            gan(ps, params);
            ps.setInt(params.size() + 1, (trang - 1) * kichThuoc);
            ps.setInt(params.size() + 2, kichThuoc);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docTaiKhoan(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public int dem(String tuKhoa, String loc) {
        if (!BaoCaoSchema.daCaiDat()) {
            return 0;
        }
        List<Object> params = new ArrayList<>();
        String sql = "SELECT COUNT(*) " + TU_KHOA_DANH_SACH + dieuKien(tuKhoa, loc, params);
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

    /** [0] số tài khoản có vi phạm, [1] đang bị khóa, [2] có cảnh cáo nhưng chưa khóa, [3] tổng lượt cảnh cáo đã ghi. */
    public int[] thongKe() {
        int[] kq = new int[4];
        if (!BaoCaoSchema.daCaiDat()) {
            return kq;
        }
        String sql1 = "SELECT COUNT(*) AS tong, "
                + "SUM(CASE WHEN x.trangthai = N'Đã khóa' THEN 1 ELSE 0 END) AS dakhoa, "
                + "SUM(CASE WHEN x.socanhcao > 0 AND (x.trangthai IS NULL OR x.trangthai <> N'Đã khóa') THEN 1 ELSE 0 END) AS dangcanhcao "
                + "FROM (SELECT k.email, k.trangthai, k.socanhcao FROM dangky k "
                + "WHERE k.socanhcao > 0 OR EXISTS (SELECT 1 FROM lichsu_vipham h WHERE h.email = k.email)) x";
        String sql2 = "SELECT COUNT(*) FROM lichsu_vipham WHERE loai = 'CANH_CAO'";
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(sql1); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq[0] = rs.getInt("tong");
                    kq[1] = rs.getInt("dakhoa");
                    kq[2] = rs.getInt("dangcanhcao");
                }
            }
            try (PreparedStatement ps = con.prepareStatement(sql2); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq[3] = rs.getInt(1);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** 1 tài khoản (kể cả tài khoản chưa có cảnh cáo nào). null nếu không tồn tại. */
    public TaiKhoanViPham layTheoEmail(String email) {
        if (rong(email) || !BaoCaoSchema.daCaiDat()) {
            return null;
        }
        String sql = COT_TAI_KHOAN + "FROM dangky k WHERE k.email = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return docTaiKhoan(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Toàn bộ lịch sử vi phạm của 1 tài khoản, mới nhất trước. */
    public ArrayList<LichSuViPham> layLichSu(String email) {
        ArrayList<LichSuViPham> ds = new ArrayList<>();
        if (rong(email) || !BaoCaoSchema.daCaiDat()) {
            return ds;
        }
        String sql = "SELECT malichsu, email, loai, lancanhcao, madanhgia, mabaocao, lydo, noidungdanhgia, "
                + "tensanpham, nguoixuly, ghichu, ngaytao FROM lichsu_vipham WHERE email = ? "
                + "ORDER BY ngaytao DESC, malichsu DESC";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim());
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LichSuViPham h = new LichSuViPham();
                    h.setMaLichSu(rs.getInt("malichsu"));
                    h.setEmail(rs.getString("email"));
                    h.setLoai(rs.getString("loai"));
                    int lan = rs.getInt("lancanhcao");
                    h.setLanCanhCao(rs.wasNull() ? null : Integer.valueOf(lan));
                    int dg = rs.getInt("madanhgia");
                    h.setMaDanhGia(rs.wasNull() ? null : Integer.valueOf(dg));
                    int bc = rs.getInt("mabaocao");
                    h.setMaBaoCao(rs.wasNull() ? null : Integer.valueOf(bc));
                    h.setLyDo(rs.getString("lydo"));
                    h.setNoiDungDanhGia(rs.getString("noidungdanhgia"));
                    h.setTenSanPham(rs.getString("tensanpham"));
                    h.setNguoiXuLy(rs.getString("nguoixuly"));
                    h.setGhiChu(rs.getString("ghichu"));
                    h.setNgayTao(rs.getTimestamp("ngaytao"));
                    ds.add(h);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    // =====================================================================
    // Mở khóa
    // =====================================================================
    /**
     * Admin mở khóa tài khoản đang bị khóa. Trong 1 transaction: đặt lại trạng thái "Đang hoạt động",
     * ĐẶT LẠI số lần cảnh cáo về 0 (lịch sử vi phạm được GIỮ NGUYÊN), ghi lịch sử + gửi thông báo cho khách.
     * Không xóa bất kỳ dữ liệu đánh giá / đơn hàng / tài khoản nào.
     */
    public int moKhoa(String email, String nguoiXuLy, String ghiChu) {
        if (rong(email)) {
            return MO_KHONG_TIM_THAY;
        }
        if (!BaoCaoSchema.daCaiDat()) {
            return MO_CHUA_CAI_DAT;
        }
        ghiChu = lamSach(ghiChu);
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            if (con == null) {
                return MO_LOI;
            }
            con.setAutoCommit(false);

            String emailTk;
            String trangThai;
            int soCu;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT email, trangthai, socanhcao FROM dangky WITH (UPDLOCK, ROWLOCK) WHERE email = ?")) {
                ps.setString(1, email.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        return MO_KHONG_TIM_THAY;
                    }
                    emailTk = rs.getString("email");
                    trangThai = rs.getString("trangthai");
                    soCu = rs.getInt("socanhcao");
                }
            }
            if (!DA_KHOA.equals(trangThai)) {
                con.rollback();
                return MO_KHONG_BI_KHOA;
            }

            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE dangky SET trangthai = N'Đang hoạt động', socanhcao = 0, ngaykhoa = NULL, lydokhoa = NULL "
                    + "WHERE email = ? AND trangthai = N'Đã khóa'")) {
                ps.setString(1, emailTk);
                if (ps.executeUpdate() != 1) {
                    con.rollback();
                    return MO_KHONG_BI_KHOA;
                }
            }

            String ghiChuLs = "Đặt lại số lần cảnh cáo từ " + soCu + " về 0." + (ghiChu == null ? "" : " " + ghiChu);
            ghiLichSu(con, emailTk, LOAI_MO_KHOA, null, null, null, null, null, null, nguoiXuLy, ghiChuLs);
            ThongBaoDAO.them(con, emailTk, ThongBaoDAO.LOAI_MO_KHOA, tieuDeMoKhoa(), noiDungMoKhoa(), null);

            con.commit();
            return MO_OK;
        } catch (Exception e) {
            e.printStackTrace();
            rollbackQuiet(con);
            return MO_LOI;
        } finally {
            dongQuiet(con);
        }
    }

    /**
     * Gọi sau khi admin KHÓA tài khoản khách ở trang Quản trị viên: ghi 1 dòng loai = KHOA vào lịch sử để thống kê
     * "số lần bị khóa" của khách. Lỗi / chưa có bảng lịch sử thì bỏ qua, KHÔNG làm hỏng việc khóa.
     */
    public void ghiNhanKhoaThuCong(String email, String nguoiXuLy) {
        if (rong(email) || !BaoCaoSchema.daCaiDat()) {
            return;
        }
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return;
            }
            String emailTk;
            try (PreparedStatement ps = con.prepareStatement("SELECT email FROM dangky WHERE email = ?")) {
                ps.setString(1, email.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        return;
                    }
                    emailTk = rs.getString(1);
                }
            }
            ghiLichSu(con, emailTk, LOAI_KHOA, null, null, null, "Admin khóa tài khoản", null, null, nguoiXuLy,
                    "Khóa thủ công từ trang Quản trị viên.");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Gọi sau khi mở khóa ở trang Quản trị viên (chức năng cũ): nếu tài khoản vừa bị khóa vì đủ số lần cảnh cáo
     * thì đặt lại số lần cảnh cáo, ghi lịch sử và báo cho khách. Lỗi ở đây KHÔNG được làm hỏng chức năng cũ.
     */
    public void ghiNhanMoKhoaThuCong(String email, String nguoiXuLy) {
        if (rong(email) || !BaoCaoSchema.daCaiDat()) {
            return;
        }
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            if (con == null) {
                return;
            }
            con.setAutoCommit(false);
            String emailTk;
            int soCu;
            try (PreparedStatement ps = con.prepareStatement(
                    "SELECT email, socanhcao FROM dangky WITH (UPDLOCK, ROWLOCK) WHERE email = ?")) {
                ps.setString(1, email.trim());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        con.rollback();
                        return;
                    }
                    emailTk = rs.getString("email");
                    soCu = rs.getInt("socanhcao");
                }
            }
            if (soCu < TOI_DA_CANH_CAO) {
                con.rollback();
                return;
            }
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE dangky SET socanhcao = 0, ngaykhoa = NULL, lydokhoa = NULL WHERE email = ?")) {
                ps.setString(1, emailTk);
                ps.executeUpdate();
            }
            ghiLichSu(con, emailTk, LOAI_MO_KHOA, null, null, null, null, null, null, nguoiXuLy,
                    "Mở khóa từ trang Quản trị viên. Đặt lại số lần cảnh cáo từ " + soCu + " về 0.");
            ThongBaoDAO.them(con, emailTk, ThongBaoDAO.LOAI_MO_KHOA, tieuDeMoKhoa(), noiDungMoKhoa(), null);
            con.commit();
        } catch (Exception e) {
            e.printStackTrace();
            rollbackQuiet(con);
        } finally {
            dongQuiet(con);
        }
    }

    // =====================================================================
    // Nội dung thông báo
    // =====================================================================
    public static String tieuDeMoKhoa() {
        return "Tài khoản của bạn đã được mở khóa";
    }

    public static String noiDungMoKhoa() {
        return "Quản trị viên đã mở khóa tài khoản của bạn. Số lần cảnh cáo đã được đặt lại về 0/" + TOI_DA_CANH_CAO
                + ". Vui lòng tuân thủ quy định đánh giá của cửa hàng để tránh bị cảnh cáo và khóa tài khoản lần nữa.";
    }
}
