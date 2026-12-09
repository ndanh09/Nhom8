package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import model.KhoNhaPhanPhoi;
import model.NhaPhanPhoi;
import model.PhieuNhapNhaPhanPhoi;

/**
 * Truy vấn bảng "nhaphanphoi" (migration_nhaphanphoi.sql) và phần LIÊN KẾT với kho hàng:
 *
 *  - khohang.manhaphanphoi   : dòng kho do nhà phân phối nào cung cấp
 *  - phieunhap.manhaphanphoi : phiếu nhập của nhà phân phối nào (cột này có thể chưa có nếu DB chưa có bảng phieunhap)
 *  - khohang.nhacungcap (chữ) luôn được giữ = tên nhà phân phối khi gán, để các trang Kho hàng / Nhập hàng cũ vẫn chạy.
 *
 * Mỗi hàm tự mở và đóng kết nối (giống quanlykhohangdao). Các hàm ĐỌC không ném lỗi: có lỗi SQL thì trả danh sách rỗng.
 * Dùng chung cho 2 trang:
 *  - Luồng Quản lý sản phẩm (QUANLY): QuanLyNhaPhanPhoiServlet  (/quanlynhaphanphoi)
 *  - Trang Kho hàng: layTenHopTac() để gợi ý tên nhà phân phối khi nhập "Nhà cung cấp".
 */
public class NhaPhanPhoiDAO {

    public static final int DO_DAI_TEN = 100;
    private static final String TT_DA_HUY = "Đã hủy";

    // ------------------------------------------------------------------
    // Kiểm tra DB đã chạy migration chưa
    // ------------------------------------------------------------------
    /** true nếu đã có bảng nhaphanphoi và cột khohang.manhaphanphoi (đã chạy migration_nhaphanphoi.sql). */
    public boolean daCaiDat() {
        String sql = "SELECT CASE WHEN OBJECT_ID('dbo.nhaphanphoi','U') IS NOT NULL "
                + "AND COL_LENGTH('dbo.khohang','manhaphanphoi') IS NOT NULL THEN 1 ELSE 0 END";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private static boolean coCotPhieuNhap(Connection con) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT CASE WHEN COL_LENGTH('dbo.phieunhap','manhaphanphoi') IS NOT NULL THEN 1 ELSE 0 END");
             ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        }
    }

    // ------------------------------------------------------------------
    // Danh sách + thống kê
    // ------------------------------------------------------------------
    private static final String SQL_KHO_TONG
            = " LEFT JOIN (SELECT manhaphanphoi, COUNT(*) AS sodong, SUM(soluongnhap) AS tongnhap, SUM(soluongton) AS tongton,"
            + " SUM(CASE WHEN soluongton < " + KhoNhaPhanPhoi.NGUONG_TON_THAP + " THEN 1 ELSE 0 END) AS tonthap"
            + " FROM khohang WHERE manhaphanphoi IS NOT NULL GROUP BY manhaphanphoi) k ON k.manhaphanphoi = n.manhaphanphoi";

    private static final String SQL_PHIEU_TONG
            = " LEFT JOIN (SELECT manhaphanphoi, COUNT(*) AS sophieu, SUM(tongtien) AS tongtien"
            + " FROM phieunhap WHERE manhaphanphoi IS NOT NULL AND trangthai <> ? GROUP BY manhaphanphoi) p"
            + " ON p.manhaphanphoi = n.manhaphanphoi";

    /**
     * @param tuKhoa   tìm theo tên / hãng / quốc gia / người liên hệ / SĐT / email (rỗng = tất cả)
     * @param trangThai "Hợp tác" / "Tạm ngừng" (rỗng = tất cả)
     */
    public ArrayList<NhaPhanPhoi> layTatCa(String tuKhoa, String trangThai) {
        ArrayList<NhaPhanPhoi> ds = new ArrayList<>();
        String kw = tuKhoa == null ? "" : tuKhoa.trim();
        String tt = trangThai == null ? "" : trangThai.trim();
        try (Connection con = dbconnect.getConnection()) {
            boolean coPhieu = coCotPhieuNhap(con);
            StringBuilder sql = new StringBuilder("SELECT n.*, ISNULL(k.sodong,0) AS sodong, ISNULL(k.tongnhap,0) AS tongnhap,"
                    + " ISNULL(k.tongton,0) AS tongton, ISNULL(k.tonthap,0) AS tonthap");
            sql.append(coPhieu ? ", ISNULL(p.sophieu,0) AS sophieu, ISNULL(p.tongtien,0) AS tongtien" : ", 0 AS sophieu, 0 AS tongtien");
            sql.append(" FROM nhaphanphoi n").append(SQL_KHO_TONG);
            if (coPhieu) {
                sql.append(SQL_PHIEU_TONG);
            }
            sql.append(" WHERE 1=1");
            if (!kw.isEmpty()) {
                sql.append(" AND (n.tennhaphanphoi LIKE ? OR n.thuonghieu LIKE ? OR n.quocgia LIKE ? OR n.nguoilienhe LIKE ?"
                        + " OR n.sodienthoai LIKE ? OR n.email LIKE ?)");
            }
            if (!tt.isEmpty()) {
                sql.append(" AND n.trangthai = ?");
            }
            sql.append(" ORDER BY n.thuonghieu, n.tennhaphanphoi");
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                int i = 1;
                if (coPhieu) {
                    ps.setNString(i++, TT_DA_HUY);
                }
                if (!kw.isEmpty()) {
                    String like = "%" + kw + "%";
                    for (int j = 0; j < 6; j++) {
                        ps.setNString(i++, like);
                    }
                }
                if (!tt.isEmpty()) {
                    ps.setNString(i++, tt);
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        ds.add(docDong(rs));
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    public NhaPhanPhoi layTheoMa(int ma) {
        if (ma <= 0) {
            return null;
        }
        try (Connection con = dbconnect.getConnection()) {
            boolean coPhieu = coCotPhieuNhap(con);
            StringBuilder sql = new StringBuilder("SELECT n.*, ISNULL(k.sodong,0) AS sodong, ISNULL(k.tongnhap,0) AS tongnhap,"
                    + " ISNULL(k.tongton,0) AS tongton, ISNULL(k.tonthap,0) AS tonthap");
            sql.append(coPhieu ? ", ISNULL(p.sophieu,0) AS sophieu, ISNULL(p.tongtien,0) AS tongtien" : ", 0 AS sophieu, 0 AS tongtien");
            sql.append(" FROM nhaphanphoi n").append(SQL_KHO_TONG);
            if (coPhieu) {
                sql.append(SQL_PHIEU_TONG);
            }
            sql.append(" WHERE n.manhaphanphoi = ?");
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                int i = 1;
                if (coPhieu) {
                    ps.setNString(i++, TT_DA_HUY);
                }
                ps.setInt(i, ma);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        return docDong(rs);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private static NhaPhanPhoi docDong(ResultSet rs) throws SQLException {
        NhaPhanPhoi n = new NhaPhanPhoi();
        n.setManhaphanphoi(rs.getInt("manhaphanphoi"));
        n.setTennhaphanphoi(rs.getString("tennhaphanphoi"));
        n.setThuonghieu(rs.getString("thuonghieu"));
        n.setQuocgia(rs.getString("quocgia"));
        n.setNguoilienhe(rs.getString("nguoilienhe"));
        n.setSodienthoai(rs.getString("sodienthoai"));
        n.setEmail(rs.getString("email"));
        n.setDiachi(rs.getString("diachi"));
        n.setWebsite(rs.getString("website"));
        n.setGhichu(rs.getString("ghichu"));
        n.setTrangthai(rs.getString("trangthai"));
        n.setNgaytao(rs.getTimestamp("ngaytao"));
        n.setNgaycapnhat(rs.getTimestamp("ngaycapnhat"));
        n.setSoDongKho(rs.getInt("sodong"));
        n.setTongNhap(rs.getInt("tongnhap"));
        n.setTongTon(rs.getInt("tongton"));
        n.setSoDongTonThap(rs.getInt("tonthap"));
        n.setSoPhieuNhap(rs.getInt("sophieu"));
        n.setTongTienNhap(rs.getLong("tongtien"));
        return n;
    }

    /** Tên các nhà phân phối đang HỢP TÁC - dùng làm gợi ý (datalist) ở ô "Nhà cung cấp" của trang Kho hàng / Nhập hàng. */
    public ArrayList<String> layTenHopTac() {
        ArrayList<String> ds = new ArrayList<>();
        String sql = "SELECT tennhaphanphoi FROM nhaphanphoi WHERE trangthai = ? ORDER BY tennhaphanphoi";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, NhaPhanPhoi.HOP_TAC);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(rs.getString(1));
                }
            }
        } catch (Exception e) {
            // Chưa chạy migration -> không có gợi ý, trang Kho hàng vẫn dùng bình thường.
        }
        return ds;
    }

    // ------------------------------------------------------------------
    // Thêm / sửa / trạng thái / xóa
    // ------------------------------------------------------------------
    /** @return true nếu đã có nhà phân phối khác (mã khác boQuaMa) trùng tên, không phân biệt hoa thường. */
    public boolean tenDaTonTai(String ten, int boQuaMa) {
        String sql = "SELECT COUNT(*) FROM nhaphanphoi WHERE LOWER(tennhaphanphoi) = LOWER(?) AND manhaphanphoi <> ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, ten.trim());
            ps.setInt(2, boQuaMa);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return true;   // lỗi -> chặn thêm để khỏi tạo bản ghi trùng
        }
    }

    /**
     * Thêm nhà phân phối mới. Sau khi thêm, các dòng kho / phiếu nhập cũ đang ghi đúng tên nhà cung cấp này
     * (chưa gắn nhà phân phối nào) được liên kết luôn.
     *
     * @return mã mới, hoặc -1 nếu lỗi
     */
    public int them(NhaPhanPhoi n) {
        String sql = "INSERT INTO nhaphanphoi (tennhaphanphoi, thuonghieu, quocgia, nguoilienhe, sodienthoai, email, diachi, website, ghichu, trangthai)"
                + " VALUES (?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try {
                int ma;
                try (PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                    datThamSo(ps, n);
                    ps.setNString(10, n.getTrangthai());
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            con.rollback();
                            return -1;
                        }
                        ma = rs.getInt(1);
                    }
                }
                lienKetDuLieuCu(con, ma, n.getTennhaphanphoi());
                con.commit();
                return ma;
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return -1;
        }
    }

    private static void datThamSo(PreparedStatement ps, NhaPhanPhoi n) throws SQLException {
        ps.setNString(1, n.getTennhaphanphoi());
        ps.setNString(2, n.getThuonghieu());
        ps.setNString(3, n.getQuocgia());
        ps.setNString(4, n.getNguoilienhe());
        ps.setString(5, n.getSodienthoai());
        ps.setNString(6, n.getEmail());
        ps.setNString(7, n.getDiachi());
        ps.setNString(8, n.getWebsite());
        ps.setNString(9, n.getGhichu());
    }

    /** Gắn các dòng kho / phiếu nhập cũ có nhacungcap trùng tên nhà phân phối vừa tạo (chưa gắn nhà phân phối nào). */
    private static void lienKetDuLieuCu(Connection con, int ma, String ten) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement("UPDATE khohang SET manhaphanphoi = ? "
                + "WHERE manhaphanphoi IS NULL AND LOWER(LTRIM(RTRIM(nhacungcap))) = LOWER(?)")) {
            ps.setInt(1, ma);
            ps.setNString(2, ten.trim());
            ps.executeUpdate();
        }
        if (coCotPhieuNhap(con)) {
            try (PreparedStatement ps = con.prepareStatement("UPDATE phieunhap SET manhaphanphoi = ? "
                    + "WHERE manhaphanphoi IS NULL AND LOWER(LTRIM(RTRIM(nhacungcap))) = LOWER(?)")) {
                ps.setInt(1, ma);
                ps.setNString(2, ten.trim());
                ps.executeUpdate();
            }
        }
    }

    /**
     * Sửa thông tin. Nếu ĐỔI TÊN thì tên nhà cung cấp (chữ) của mọi dòng kho / phiếu nhập đã liên kết được đổi theo,
     * để trang Kho hàng / Nhập hàng luôn hiện đúng tên mới.
     */
    public boolean sua(NhaPhanPhoi n) {
        String sql = "UPDATE nhaphanphoi SET tennhaphanphoi=?, thuonghieu=?, quocgia=?, nguoilienhe=?, sodienthoai=?, email=?,"
                + " diachi=?, website=?, ghichu=?, ngaycapnhat=GETDATE() WHERE manhaphanphoi=?";
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    datThamSo(ps, n);
                    ps.setInt(10, n.getManhaphanphoi());
                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        return false;
                    }
                }
                try (PreparedStatement ps = con.prepareStatement("UPDATE khohang SET nhacungcap = ? WHERE manhaphanphoi = ? AND ISNULL(nhacungcap,'') <> ?")) {
                    ps.setNString(1, n.getTennhaphanphoi());
                    ps.setInt(2, n.getManhaphanphoi());
                    ps.setNString(3, n.getTennhaphanphoi());
                    ps.executeUpdate();
                }
                if (coCotPhieuNhap(con)) {
                    try (PreparedStatement ps = con.prepareStatement("UPDATE phieunhap SET nhacungcap = ? WHERE manhaphanphoi = ? AND nhacungcap <> ?")) {
                        ps.setNString(1, n.getTennhaphanphoi());
                        ps.setInt(2, n.getManhaphanphoi());
                        ps.setNString(3, n.getTennhaphanphoi());
                        ps.executeUpdate();
                    }
                }
                // Tên mới có thể trùng với dòng kho cũ chưa gắn nhà phân phối nào -> liên kết luôn.
                lienKetDuLieuCu(con, n.getManhaphanphoi(), n.getTennhaphanphoi());
                con.commit();
                return true;
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean datTrangThai(int ma, String trangThai) {
        String sql = "UPDATE nhaphanphoi SET trangthai = ?, ngaycapnhat = GETDATE() WHERE manhaphanphoi = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setNString(1, trangThai);
            ps.setInt(2, ma);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Số dòng kho + số phiếu nhập đang gắn với nhà phân phối này (để quyết định có cho xóa không). */
    public int demLienKet(int ma) {
        int tong = 0;
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM khohang WHERE manhaphanphoi = ?")) {
                ps.setInt(1, ma);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        tong += rs.getInt(1);
                    }
                }
            }
            if (coCotPhieuNhap(con)) {
                try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM phieunhap WHERE manhaphanphoi = ?")) {
                    ps.setInt(1, ma);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            tong += rs.getInt(1);
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Integer.MAX_VALUE;   // lỗi -> coi như đang có liên kết, không cho xóa
        }
        return tong;
    }

    /** Chỉ xóa được khi chưa có dòng kho / phiếu nhập nào liên kết (giữ lại lịch sử). Nếu không, dùng "Tạm ngừng". */
    public boolean xoa(int ma) {
        if (demLienKet(ma) > 0) {
            return false;
        }
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement("DELETE FROM nhaphanphoi WHERE manhaphanphoi = ?")) {
            ps.setInt(1, ma);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ------------------------------------------------------------------
    // Liên kết KHO HÀNG
    // ------------------------------------------------------------------
    private static KhoNhaPhanPhoi docDongKho(ResultSet rs) throws SQLException {
        KhoNhaPhanPhoi k = new KhoNhaPhanPhoi();
        k.setMakho(rs.getInt("makho"));
        k.setMasanpham(rs.getString("masanpham"));
        k.setTensanpham(rs.getString("tensanpham"));
        k.setKichco(rs.getString("kichco"));
        k.setSoluongnhap(rs.getInt("soluongnhap"));
        k.setSoluongton(rs.getInt("soluongton"));
        k.setVitri(rs.getString("vitri"));
        k.setNgaynhapkho(rs.getTimestamp("ngaynhapkho"));
        k.setNhacungcap(rs.getString("nhacungcap"));
        k.setManhaphanphoi(rs.getInt("manhaphanphoi"));
        return k;
    }

    private static final String SQL_DONG_KHO
            = "SELECT k.makho, k.masanpham, nb.tensanpham, nb.kichco, k.soluongnhap, k.soluongton, k.vitri, k.ngaynhapkho,"
            + " k.nhacungcap, ISNULL(k.manhaphanphoi,0) AS manhaphanphoi"
            + " FROM khohang k LEFT JOIN nguoiban nb ON nb.masanpham = k.masanpham";

    /** Các dòng kho đã gắn với nhà phân phối này. */
    public ArrayList<KhoNhaPhanPhoi> layDongKho(int ma) {
        ArrayList<KhoNhaPhanPhoi> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(SQL_DONG_KHO + " WHERE k.manhaphanphoi = ? ORDER BY k.masanpham")) {
            ps.setInt(1, ma);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docDongKho(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Dòng kho CHƯA gắn nhà phân phối nào (ứng viên để gán), tối đa 300 dòng, lọc theo mã SP / tên SP nếu có từ khóa. */
    public ArrayList<KhoNhaPhanPhoi> layDongKhoChuaGan(String tuKhoa) {
        ArrayList<KhoNhaPhanPhoi> ds = new ArrayList<>();
        String kw = tuKhoa == null ? "" : tuKhoa.trim();
        String sql = "SELECT TOP 300 * FROM (" + SQL_DONG_KHO + " WHERE k.manhaphanphoi IS NULL"
                + (kw.isEmpty() ? "" : " AND (k.masanpham LIKE ? OR nb.tensanpham LIKE ?)")
                + ") x ORDER BY x.masanpham";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            if (!kw.isEmpty()) {
                ps.setNString(1, "%" + kw + "%");
                ps.setNString(2, "%" + kw + "%");
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docDongKho(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Gán các dòng kho CHƯA có nhà phân phối vào nhà phân phối này (đặt manhaphanphoi và ghi tên vào cột nhacungcap).
     * Số lượng nhập / tồn của dòng kho KHÔNG bị đụng tới.
     *
     * @return số dòng đã gán
     */
    public int ganDongKho(int ma, String tenNhaPhanPhoi, int[] dsMaKho) {
        if (dsMaKho == null || dsMaKho.length == 0) {
            return 0;
        }
        int dem = 0;
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE khohang SET manhaphanphoi = ?, nhacungcap = ? WHERE makho = ? AND manhaphanphoi IS NULL")) {
                for (int makho : dsMaKho) {
                    ps.setInt(1, ma);
                    ps.setNString(2, tenNhaPhanPhoi);
                    ps.setInt(3, makho);
                    dem += ps.executeUpdate();
                }
                con.commit();
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
        return dem;
    }

    /** Gỡ các dòng kho khỏi nhà phân phối này (về "chưa có nhà phân phối"). Xóa luôn tên nhà cung cấp nếu đang ghi tên nhà phân phối này. */
    public int goDongKho(int ma, String tenNhaPhanPhoi, int[] dsMaKho) {
        if (dsMaKho == null || dsMaKho.length == 0) {
            return 0;
        }
        int dem = 0;
        try (Connection con = dbconnect.getConnection()) {
            con.setAutoCommit(false);
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE khohang SET manhaphanphoi = NULL,"
                    + " nhacungcap = CASE WHEN LOWER(LTRIM(RTRIM(ISNULL(nhacungcap,'')))) = LOWER(?) THEN '' ELSE nhacungcap END"
                    + " WHERE makho = ? AND manhaphanphoi = ?")) {
                for (int makho : dsMaKho) {
                    ps.setNString(1, tenNhaPhanPhoi.trim());
                    ps.setInt(2, makho);
                    ps.setInt(3, ma);
                    dem += ps.executeUpdate();
                }
                con.commit();
            } catch (Exception e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
        return dem;
    }

    // ------------------------------------------------------------------
    // Liên kết PHIẾU NHẬP
    // ------------------------------------------------------------------
    /** 30 phiếu nhập gần nhất của nhà phân phối (rỗng nếu DB chưa có cột phieunhap.manhaphanphoi). */
    public ArrayList<PhieuNhapNhaPhanPhoi> layPhieuNhap(int ma) {
        ArrayList<PhieuNhapNhaPhanPhoi> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection()) {
            if (!coCotPhieuNhap(con)) {
                return ds;
            }
            String sql = "SELECT TOP 30 maphieunhap, ngaynhap, nguoinhap, ghichu, tongsoluong, tongtien, trangthai, ngaytao"
                    + " FROM phieunhap WHERE manhaphanphoi = ? ORDER BY ngaynhap DESC, maphieunhap DESC";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, ma);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        PhieuNhapNhaPhanPhoi p = new PhieuNhapNhaPhanPhoi();
                        p.setMaphieunhap(rs.getInt("maphieunhap"));
                        p.setNgaynhap(rs.getDate("ngaynhap"));
                        p.setNguoinhap(rs.getString("nguoinhap"));
                        p.setGhichu(rs.getString("ghichu"));
                        p.setTongsoluong(rs.getInt("tongsoluong"));
                        p.setTongtien(rs.getLong("tongtien"));
                        p.setTrangthai(rs.getString("trangthai"));
                        p.setNgaytao(rs.getTimestamp("ngaytao"));
                        ds.add(p);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }
}
