package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import model.PhieuNhap;
import model.PhieuNhapChiTiet;
import model.SanPhamNhap;

/**
 * Truy vấn cho chức năng Quản lý nhập hàng (phiếu nhập) - nằm trong luồng Quản lý sản phẩm.
 *
 * Bảng dùng: phieunhap + phieunhap_chitiet (mới, xem khac/migration_nhaphang.sql), và cập nhật tồn kho ở
 * nguoiban (trigger của nguoiban tự đồng bộ sang nguoidung) + khohang, cùng cách làm với
 * nguoibandao.congSoLuong / quanlykhohangdao.themHoacCongDon để các trang Kho hàng, Quản lý size, Quản lý
 * phụ kiện luôn khớp số liệu.
 *
 * Lập phiếu và hủy phiếu chạy trong 1 transaction: lỗi ở dòng nào thì cả phiếu được hoàn tác, không bao giờ
 * có chuyện kho đã cộng mà phiếu chưa lưu (hoặc ngược lại).
 */
public class PhieuNhapDAO {

    public static final String HOAN_TAT = "Hoàn tất";
    public static final String DA_HUY = "Đã hủy";

    /** Số phiếu tối đa hiện trên trang (mới nhất trước) để trang luôn nhẹ. */
    public static final int TOI_DA_PHIEU_HIEN = 200;

    /** Các nhà cung cấp "ghi tự động" ở trang khác, không đưa vào ô gợi ý nhà cung cấp. */
    private static final String[] NCC_HE_THONG = {"Người bán", "Nhập thêm", "Nhập mẫu"};

    private static final List<String> THU_TU_SIZE = Arrays.asList(
            "XS", "S", "M", "L", "XL", "XXL", "2XL", "XXXL", "3XL", "4XL", "FREE");

    // ------------------------------------------------------------ tiện ích

    private static void dong(Connection con) {
        if (con == null) {
            return;
        }
        try {
            if (!con.isClosed()) {
                con.setAutoCommit(true);   // trả kết nối về pool ở trạng thái mặc định
            }
        } catch (SQLException ignored) {
        }
        try {
            con.close();
        } catch (SQLException ignored) {
        }
    }

    private static String tu(String s) {
        return s == null ? "" : s;
    }

    /** true nếu bảng có cột manhaphanphoi (đã chạy migration_nhaphanphoi.sql). */
    private static boolean coCotNhaPhanPhoi(Connection con, String bang) {
        return coCot(con, bang, "manhaphanphoi");
    }

    private static boolean coCot(Connection con, String bang, String cot) {
        try (PreparedStatement ps = con.prepareStatement("SELECT COL_LENGTH(?, ?)")) {
            ps.setString(1, "dbo." + bang);
            ps.setString(2, cot);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getObject(1) != null;
            }
        } catch (SQLException e) {
            return false;
        }
    }

    /**
     * Tự thêm cột phieunhap_chitiet.soluongcong (phần số lượng đã cộng vào tồn) nếu DB chưa có -
     * không cần chạy tay SQL. Dòng phiếu cũ (NULL) hiểu là đã cộng đủ số lượng.
     */
    private static void damBaoCotSoLuongCong() {
        try (Connection con = dbconnect.getConnection()) {
            if (con == null || coCot(con, "phieunhap_chitiet", "soluongcong")) {
                return;
            }
            try (Statement st = con.createStatement()) {
                st.execute("ALTER TABLE dbo.phieunhap_chitiet ADD soluongcong INT NULL");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static final String SQL_TIM_NPP
            = "(SELECT TOP 1 n.manhaphanphoi FROM nhaphanphoi n WHERE LOWER(n.tennhaphanphoi) = LOWER(LTRIM(RTRIM(?))))";

    /** Mã gốc dự phòng khi cột magoc của dữ liệu cũ bị NULL (giống nguoibandao.layMaGoc). */
    private static String maGocDuPhong(String masanpham, String kichco, String magoc) {
        if (magoc != null && !magoc.trim().isEmpty()) {
            return magoc;
        }
        if (masanpham != null && kichco != null
                && masanpham.toLowerCase(Locale.ROOT).endsWith("-" + kichco.toLowerCase(Locale.ROOT))) {
            return masanpham.substring(0, masanpham.length() - (kichco.length() + 1));
        }
        return masanpham;
    }

    private static int hangSize(String kichco) {
        int i = THU_TU_SIZE.indexOf(kichco == null ? "" : kichco.trim().toUpperCase(Locale.ROOT));
        return i < 0 ? THU_TU_SIZE.size() - 1 : i;   // size lạ xếp trước FREE
    }

    // ------------------------------------------------------------ danh sách sản phẩm để chọn khi nhập

    /**
     * Tất cả dòng nguoiban (áo theo từng size + phụ kiện) kèm tồn kho hiện tại và gợi ý mô tả/giá nhập.
     * Sắp: áo trước, phụ kiện sau; rồi theo danh mục, tên, mã gốc và size (S, M, L, XL...).
     */
    public List<SanPhamNhap> laySanPhamDeNhap() {
        List<SanPhamNhap> ds = new ArrayList<>();
        Map<String, Integer> chuaPhieuTheoMa = new HashMap<>();   // biến cục bộ: DAO dùng chung giữa các request
        String sqlCoPhuKien = "SELECT nb.masanpham, nb.magoc, nb.tensanpham, nb.kichco, nb.danhmuc, nb.soluongsanpham, "
                + "pk.mota AS motapk FROM nguoiban nb LEFT JOIN phukien_thongtin pk ON pk.masanpham = nb.masanpham";
        String sqlKhongPhuKien = "SELECT nb.masanpham, nb.magoc, nb.tensanpham, nb.kichco, nb.danhmuc, nb.soluongsanpham, "
                + "NULL AS motapk FROM nguoiban nb";
        Map<String, String> motaTheoGoc = new HashMap<>();
        Map<String, String> motaTheoMa = new HashMap<>();
        Map<String, Integer> giaTheoMa = new HashMap<>();
        damBaoCotSoLuongCong();
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return ds;
            }
            docGoiYTuPhieuCu(con, motaTheoGoc, motaTheoMa, giaTheoMa);
            chuaPhieuTheoMa = docChuaPhieu(con);
            try {
                docSanPham(con, sqlCoPhuKien, ds, motaTheoGoc, motaTheoMa, giaTheoMa, chuaPhieuTheoMa);
            } catch (SQLException e) {
                // DB chưa chạy migration_phukien.sql (chưa có bảng phukien_thongtin): vẫn liệt kê được áo.
                ds.clear();
                docSanPham(con, sqlKhongPhuKien, ds, motaTheoGoc, motaTheoMa, giaTheoMa, chuaPhieuTheoMa);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        // Áo xếp trước, phụ kiện xếp sau; trong mỗi nhóm theo danh mục, tên, mã gốc rồi size.
        ds.sort(Comparator.comparingInt((SanPhamNhap s) -> PhuKienDAO.DANH_MUC.equals(s.getDanhmuc()) ? 1 : 0)
                .thenComparing(s -> tu(s.getDanhmuc()))
                .thenComparing(s -> tu(s.getTensanpham()))
                .thenComparing(s -> tu(s.getMagoc()))
                .thenComparingInt(s -> hangSize(s.getKichco()))
                .thenComparing(s -> tu(s.getMasanpham())));
        return ds;
    }

    /**
     * Số lượng CHƯA có phiếu của từng size = (SL nhập của dòng kho, tối thiểu bằng tồn) - (tổng SL đã ghi trên các phiếu hoàn tất).
     * Ví dụ Quản lý sản phẩm có 100 size L, chưa có phiếu nào -> 100: phiếu đầu chỉ ghi nhận 100 này, không cộng lại.
     */
    private Map<String, Integer> docChuaPhieu(Connection con) {
        Map<String, Integer> kq = new HashMap<>();
        String sql = "SELECT nb.masanpham, nb.soluongsanpham AS ton, ISNULL(k.soluongnhap, 0) AS nhap, ISNULL(s.tong, 0) AS tong "
                + "FROM nguoiban nb "
                + "LEFT JOIN khohang k ON k.makho = (SELECT MIN(k2.makho) FROM khohang k2 WHERE k2.masanpham = nb.masanpham) "
                + "LEFT JOIN (SELECT c.masanpham, SUM(c.soluong) AS tong FROM phieunhap_chitiet c "
                + "JOIN phieunhap p ON p.maphieunhap = c.maphieunhap WHERE p.trangthai = ? GROUP BY c.masanpham) s "
                + "ON s.masanpham = nb.masanpham";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, HOAN_TAT);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int goc = Math.max(rs.getInt("nhap"), rs.getInt("ton"));
                    kq.put(rs.getString("masanpham"), Math.max(0, goc - rs.getInt("tong")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();   // chưa có bảng phiếu nhập: để trống -> form dùng tồn hiện tại
        }
        return kq;
    }

    private void docSanPham(Connection con, String sql, List<SanPhamNhap> ds, Map<String, String> motaTheoGoc,
            Map<String, String> motaTheoMa, Map<String, Integer> giaTheoMa, Map<String, Integer> chuaPhieuTheoMa)
            throws SQLException {
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SanPhamNhap s = new SanPhamNhap();
                s.setMasanpham(rs.getString("masanpham"));
                s.setKichco(rs.getString("kichco"));
                s.setMagoc(maGocDuPhong(s.getMasanpham(), s.getKichco(), rs.getString("magoc")));
                s.setTensanpham(rs.getString("tensanpham"));
                s.setDanhmuc(rs.getString("danhmuc"));
                s.setTonKho(rs.getInt("soluongsanpham"));
                Integer chua = chuaPhieuTheoMa.get(s.getMasanpham());
                s.setChuaPhieu(chua == null ? s.getTonKho() : chua);
                // Gợi ý mô tả: lần nhập gần nhất của cùng sản phẩm (mọi size dùng chung mô tả áo)
                // -> mô tả phụ kiện đã khai ở phukien_thongtin -> để trống.
                String mota = motaTheoMa.get(s.getMasanpham());
                if (mota == null) {
                    mota = motaTheoGoc.get(s.getMagoc());
                }
                if (mota == null) {
                    mota = rs.getString("motapk");
                }
                s.setMotaGoiY(mota == null ? "" : mota);
                Integer gia = giaTheoMa.get(s.getMasanpham());
                s.setGianhapGoiY(gia == null ? 0 : gia);
                ds.add(s);
            }
        }
    }

    /** Lấy dòng phiếu (chưa hủy) MỚI NHẤT của từng sản phẩm để gợi ý mô tả + giá nhập cho lần nhập sau. */
    private void docGoiYTuPhieuCu(Connection con, Map<String, String> motaTheoGoc, Map<String, String> motaTheoMa,
            Map<String, Integer> giaTheoMa) {
        String sql = "SELECT c.machitiet, c.masanpham, c.magoc, c.mota, c.gianhap FROM phieunhap_chitiet c "
                + "WHERE c.machitiet IN (SELECT MAX(c2.machitiet) FROM phieunhap_chitiet c2 "
                + "JOIN phieunhap p2 ON p2.maphieunhap = c2.maphieunhap WHERE p2.trangthai = ? GROUP BY c2.masanpham) "
                + "ORDER BY c.machitiet";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, HOAN_TAT);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {   // sắp tăng dần nên dòng mới hơn ghi đè dòng cũ
                    String ma = rs.getString("masanpham");
                    String goc = rs.getString("magoc");
                    String mota = rs.getString("mota");
                    motaTheoMa.put(ma, mota);
                    if (goc != null && !goc.isEmpty()) {
                        motaTheoGoc.put(goc, mota);
                    }
                    giaTheoMa.put(ma, rs.getInt("gianhap"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();   // chưa có bảng phiếu nhập: bỏ qua gợi ý, trang vẫn chạy
        }
    }

    // ------------------------------------------------------------ lập phiếu

    /**
     * Lập phiếu nhập: lưu phiếu + các dòng, cộng tồn kho (nguoiban và khohang) cho từng dòng, tất cả trong 1
     * transaction. Tên sản phẩm, size, mã gốc của từng dòng được đọc lại từ DB (không tin dữ liệu trình duyệt gửi).
     *
     * @return mã phiếu nhập vừa tạo
     * @throws IllegalArgumentException lỗi nghiệp vụ (sản phẩm không còn tồn tại...) - message hiện thẳng cho người dùng
     */
    public int taoPhieu(PhieuNhap phieu, List<PhieuNhapChiTiet> dsDong) throws SQLException {
        damBaoCotSoLuongCong();
        Connection con = dbconnect.getConnection();
        if (con == null) {
            throw new SQLException("Không kết nối được cơ sở dữ liệu");
        }
        try {
            con.setAutoCommit(false);
            try {
                int ma = taoPhieuTrongGiaoDich(con, phieu, dsDong);
                con.commit();
                return ma;
            } catch (SQLException | RuntimeException e) {
                con.rollback();
                throw e;
            }
        } finally {
            dong(con);
        }
    }

    private int taoPhieuTrongGiaoDich(Connection con, PhieuNhap phieu, List<PhieuNhapChiTiet> dsDong)
            throws SQLException {
        int tongSoLuong = 0;
        long tongTien = 0;
        for (PhieuNhapChiTiet d : dsDong) {
            tongSoLuong += d.getSoluong();
            tongTien += d.getThanhtien();
        }

        int maPhieu;
        String sqlPhieu = "INSERT INTO phieunhap (nhacungcap, ngaynhap, nguoinhap, ghichu, tongsoluong, tongtien, trangthai) "
                + "VALUES (?,?,?,?,?,?,?)";
        try (PreparedStatement ps = con.prepareStatement(sqlPhieu, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, phieu.getNhacungcap());
            ps.setDate(2, java.sql.Date.valueOf(phieu.getNgaynhap()));
            ps.setString(3, phieu.getNguoinhap());
            ps.setString(4, phieu.getGhichu());
            ps.setInt(5, tongSoLuong);
            ps.setLong(6, tongTien);
            ps.setString(7, HOAN_TAT);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (!keys.next()) {
                    throw new SQLException("Không lấy được mã phiếu nhập vừa tạo");
                }
                maPhieu = keys.getInt(1);
            }
        }

        // Quy tắc: phiếu GHI NHẬN số lượng đang có ở Quản lý sản phẩm mà chưa có phiếu ("chưa phiếu"); chỉ phần VƯỢT
        // quá số đó mới là hàng nhập thêm và được cộng vào tồn (nguoiban + khohang). Phần cộng lưu ở soluongcong để hủy phiếu trừ đúng.
        // Cộng tồn nguoiban: chỉ chuyển "Hết hàng" ('2') -> "Còn hàng" ('1'), giữ nguyên "Ngừng bán" ('0')
        String sqlNguoiBan = "UPDATE nguoiban SET soluongsanpham = soluongsanpham + ?, "
                + "trangthai = CASE WHEN trangthai = '2' THEN '1' ELSE trangthai END WHERE masanpham = ?";
        String sqlDocSp = "SELECT tensanpham, kichco, magoc, soluongsanpham FROM nguoiban WHERE masanpham = ?";
        String sqlTimKho = "SELECT TOP 1 makho, soluongnhap FROM khohang WHERE masanpham = ? ORDER BY makho";
        String sqlDaGhi = "SELECT ISNULL(SUM(c.soluong), 0) FROM phieunhap_chitiet c "
                + "JOIN phieunhap p ON p.maphieunhap = c.maphieunhap WHERE c.masanpham = ? AND p.trangthai = ?";
        String sqlCongKho = "UPDATE khohang SET "
                + "soluongnhap = CASE WHEN soluongnhap + ? >= ? THEN soluongnhap + ? ELSE ? END, "
                + "soluongton = ?, ngaynhapkho = CASE WHEN ? > 0 THEN CAST(GETDATE() AS DATE) ELSE ngaynhapkho END, "
                + "nhacungcap = CASE WHEN ? <> '' THEN ? ELSE nhacungcap END WHERE makho = ?";
        String sqlTaoKho = "INSERT INTO khohang (masanpham, soluongnhap, soluongton, vitri, nhacungcap) VALUES (?,?,?,?,?)";
        final boolean coCotCong = coCot(con, "phieunhap_chitiet", "soluongcong");
        String sqlDong = "INSERT INTO phieunhap_chitiet (maphieunhap, masanpham, magoc, tensanpham, kichco, mota, soluong, gianhap"
                + (coCotCong ? ", soluongcong" : "") + ") VALUES (?,?,?,?,?,?,?,?" + (coCotCong ? ",?" : "") + ")";

        final boolean coCotNppKho = coCotNhaPhanPhoi(con, "khohang");
        if (coCotNhaPhanPhoi(con, "phieunhap")) {
            try (PreparedStatement ps = con.prepareStatement("UPDATE phieunhap SET manhaphanphoi = " + SQL_TIM_NPP
                    + " WHERE maphieunhap = ?")) {
                ps.setString(1, tu(phieu.getNhacungcap()));
                ps.setInt(2, maPhieu);
                ps.executeUpdate();
            }
        }

        String ncc = tu(phieu.getNhacungcap());
        for (PhieuNhapChiTiet d : dsDong) {
            String ten;
            String kichco;
            String magoc;
            int tonCu;
            try (PreparedStatement ps = con.prepareStatement(sqlDocSp)) {
                ps.setString(1, d.getMasanpham());
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        throw new IllegalArgumentException("Sản phẩm \"" + d.getMasanpham()
                                + "\" không còn trong danh sách sản phẩm (có thể vừa bị xóa). Hãy tải lại trang và chọn lại.");
                    }
                    ten = rs.getString("tensanpham");
                    kichco = rs.getString("kichco");
                    magoc = maGocDuPhong(d.getMasanpham(), kichco, rs.getString("magoc"));
                    tonCu = rs.getInt("soluongsanpham");   // tồn hiện có ở trang Quản lý sản phẩm
                }
            }

            int makho = 0;
            int nhapKho = 0;
            try (PreparedStatement ps = con.prepareStatement(sqlTimKho)) {
                ps.setString(1, d.getMasanpham());
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        makho = rs.getInt(1);
                        nhapKho = rs.getInt(2);
                    }
                }
            }
            int daGhi = 0;
            try (PreparedStatement ps = con.prepareStatement(sqlDaGhi)) {
                ps.setString(1, d.getMasanpham());
                ps.setString(2, HOAN_TAT);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        daGhi = rs.getInt(1);
                    }
                }
            }
            int chuaPhieu = Math.max(0, Math.max(nhapKho, tonCu) - daGhi);
            int cong = Math.max(0, d.getSoluong() - chuaPhieu);   // phần nhập THÊM thật sự
            d.setSoluongcong(cong);

            if (cong > 0) {
                try (PreparedStatement ps = con.prepareStatement(sqlNguoiBan)) {
                    ps.setInt(1, cong);
                    ps.setString(2, d.getMasanpham());
                    ps.executeUpdate();
                }
            }
            int tonMoi = tonCu + cong;

            if (makho > 0) {
                try (PreparedStatement ps = con.prepareStatement(sqlCongKho)) {
                    ps.setInt(1, cong);
                    ps.setInt(2, tonMoi);
                    ps.setInt(3, cong);
                    ps.setInt(4, tonMoi);
                    ps.setInt(5, tonMoi);
                    ps.setInt(6, cong);
                    ps.setString(7, ncc);
                    ps.setString(8, ncc);
                    ps.setInt(9, makho);
                    ps.executeUpdate();
                }
            } else {
                try (PreparedStatement ps = con.prepareStatement(sqlTaoKho)) {
                    ps.setString(1, d.getMasanpham());
                    ps.setInt(2, tonMoi);
                    ps.setInt(3, tonMoi);
                    ps.setString(4, "");
                    ps.setString(5, ncc);
                    ps.executeUpdate();
                }
            }
            // Liên kết dòng kho với nhà phân phối theo tên nhà cung cấp của phiếu.
            if (coCotNppKho) {
                try (PreparedStatement ps = con.prepareStatement("UPDATE khohang SET manhaphanphoi = " + SQL_TIM_NPP
                        + " WHERE makho = (SELECT TOP 1 makho FROM khohang WHERE masanpham = ? ORDER BY makho)")) {
                    ps.setString(1, ncc);
                    ps.setString(2, d.getMasanpham());
                    ps.executeUpdate();
                }
            }

            try (PreparedStatement ps = con.prepareStatement(sqlDong)) {
                ps.setInt(1, maPhieu);
                ps.setString(2, d.getMasanpham());
                ps.setString(3, magoc);
                ps.setString(4, ten);
                ps.setString(5, kichco);
                ps.setString(6, d.getMota());
                ps.setInt(7, d.getSoluong());
                ps.setInt(8, d.getGianhap());
                if (coCotCong) {
                    ps.setInt(9, cong);
                }
                ps.executeUpdate();
            }
        }
        return maPhieu;
    }

    // ------------------------------------------------------------ hủy phiếu

    /**
     * Hủy phiếu nhập: đánh dấu "Đã hủy" và TRỪ LẠI số lượng đã cộng ở nguoiban + khohang, trong 1 transaction.
     * Nếu hàng của phiếu đã được bán/xuất (tồn hiện tại ít hơn số đã nhập) thì không hủy được - tránh kho bị âm.
     * Sản phẩm đã bị xóa khỏi danh sách thì bỏ qua dòng đó (không còn gì để trừ).
     *
     * @throws IllegalArgumentException phiếu không tồn tại/đã hủy, hoặc không đủ tồn để hoàn lại
     */
    public void huyPhieu(int maPhieu, String lyDo) throws SQLException {
        damBaoCotSoLuongCong();
        Connection con = dbconnect.getConnection();
        if (con == null) {
            throw new SQLException("Không kết nối được cơ sở dữ liệu");
        }
        try {
            con.setAutoCommit(false);
            try {
                huyPhieuTrongGiaoDich(con, maPhieu, lyDo);
                con.commit();
            } catch (SQLException | RuntimeException e) {
                con.rollback();
                throw e;
            }
        } finally {
            dong(con);
        }
    }

    private void huyPhieuTrongGiaoDich(Connection con, int maPhieu, String lyDo) throws SQLException {
        // Đổi trạng thái trước: UPDATE giữ khóa dòng tới khi commit nên 2 lần bấm Hủy cùng lúc không trừ kho 2 lần.
        String sqlHuy = "UPDATE phieunhap SET trangthai = ?, ngayhuy = GETDATE(), lydohuy = ? "
                + "WHERE maphieunhap = ? AND trangthai = ?";
        try (PreparedStatement ps = con.prepareStatement(sqlHuy)) {
            ps.setString(1, DA_HUY);
            ps.setString(2, lyDo);
            ps.setInt(3, maPhieu);
            ps.setString(4, HOAN_TAT);
            if (ps.executeUpdate() == 0) {
                throw new IllegalArgumentException("Phiếu nhập #" + maPhieu + " không tồn tại hoặc đã được hủy trước đó.");
            }
        }

        final boolean coCotCong = coCot(con, "phieunhap_chitiet", "soluongcong");
        List<PhieuNhapChiTiet> dong = new ArrayList<>();
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT masanpham, tensanpham, kichco, soluong, " + (coCotCong ? "ISNULL(soluongcong, soluong)" : "soluong")
                + " AS cong FROM phieunhap_chitiet WHERE maphieunhap = ? ORDER BY machitiet")) {
            ps.setInt(1, maPhieu);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PhieuNhapChiTiet d = new PhieuNhapChiTiet();
                    d.setMasanpham(rs.getString("masanpham"));
                    d.setTensanpham(rs.getString("tensanpham"));
                    d.setKichco(rs.getString("kichco"));
                    d.setSoluong(rs.getInt("soluong"));
                    d.setSoluongcong(rs.getInt("cong"));   // chỉ phần đã CỘNG thêm mới bị trừ lại khi hủy
                    dong.add(d);
                }
            }
        }

        String sqlTruNguoiBan = "UPDATE nguoiban SET soluongsanpham = soluongsanpham - ?, "
                + "trangthai = CASE WHEN trangthai = '1' AND soluongsanpham - ? <= 0 THEN '2' ELSE trangthai END "
                + "WHERE masanpham = ? AND soluongsanpham >= ?";
        String sqlTonHienTai = "SELECT soluongsanpham FROM nguoiban WHERE masanpham = ?";
        String sqlTruKho = "UPDATE khohang SET "
                + "soluongnhap = CASE WHEN soluongnhap >= ? THEN soluongnhap - ? ELSE 0 END, "
                + "soluongton = CASE WHEN soluongton >= ? THEN soluongton - ? ELSE 0 END "
                + "WHERE makho = (SELECT TOP 1 makho FROM khohang WHERE masanpham = ? ORDER BY makho)";

        for (PhieuNhapChiTiet d : dong) {
            int cong = d.getSoluongcong();
            if (cong > 0) {
                try (PreparedStatement ps = con.prepareStatement(sqlTruNguoiBan)) {
                    ps.setInt(1, cong);
                    ps.setInt(2, cong);
                    ps.setString(3, d.getMasanpham());
                    ps.setInt(4, cong);
                    if (ps.executeUpdate() == 0) {
                        try (PreparedStatement ps2 = con.prepareStatement(sqlTonHienTai)) {
                            ps2.setString(1, d.getMasanpham());
                            try (ResultSet rs = ps2.executeQuery()) {
                                if (rs.next()) {
                                    throw new IllegalArgumentException("Không thể hủy phiếu #" + maPhieu + ": "
                                            + d.getTensanpham() + " (size " + d.getKichco() + ") hiện chỉ còn "
                                            + rs.getInt(1) + " trong kho, ít hơn " + cong
                                            + " đã nhập thêm - số hàng này đã được bán hoặc xuất đi.");
                                }
                            }
                        }
                        continue;   // sản phẩm đã bị xóa khỏi danh sách: không còn tồn kho để trừ
                    }
                }
                try (PreparedStatement ps = con.prepareStatement(sqlTruKho)) {
                    ps.setInt(1, cong);
                    ps.setInt(2, cong);
                    ps.setInt(3, cong);
                    ps.setInt(4, cong);
                    ps.setString(5, d.getMasanpham());
                    ps.executeUpdate();
                }
            }
            // Dòng chỉ GHI NHẬN số đã có (cong = 0): không đổi tồn. Dù sao cũng ép SL tồn dòng kho = tồn ở Quản lý sản phẩm.
            quanlykhohangdao.dongBoTonTuSanPham(con, d.getMasanpham());
        }
    }

    // ------------------------------------------------------------ danh sách + thống kê

    /**
     * Danh sách phiếu (mới nhất trước, tối đa TOI_DA_PHIEU_HIEN) kèm đầy đủ dòng chi tiết.
     *
     * @param q       từ khóa: mã phiếu (12, #12, PN12), nhà cung cấp, người lập, ghi chú, mã/tên/mô tả sản phẩm trong phiếu
     * @param tt      "" = tất cả | "ht" = Hoàn tất | "huy" = Đã hủy
     * @param tuNgay  yyyy-MM-dd hoặc "" (lọc theo ngày nhập, từ ngày)
     * @param denNgay yyyy-MM-dd hoặc "" (đến ngày)
     */
    public List<PhieuNhap> layDanhSach(String q, String tt, String tuNgay, String denNgay) {
        List<PhieuNhap> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT TOP " + TOI_DA_PHIEU_HIEN
                + " p.maphieunhap, p.nhacungcap, p.ngaynhap, p.nguoinhap, p.ghichu, p.tongsoluong, p.tongtien, "
                + "p.trangthai, p.ngaytao, p.ngayhuy, p.lydohuy FROM phieunhap p WHERE 1 = 1");
        List<Object> tham = new ArrayList<>();

        if (q != null && !q.trim().isEmpty()) {
            String tuKhoa = q.trim();
            String kw = "%" + tuKhoa + "%";
            sql.append(" AND (p.nhacungcap LIKE ? OR p.nguoinhap LIKE ? OR p.ghichu LIKE ? OR EXISTS ("
                    + "SELECT 1 FROM phieunhap_chitiet c WHERE c.maphieunhap = p.maphieunhap "
                    + "AND (c.masanpham LIKE ? OR c.tensanpham LIKE ? OR c.mota LIKE ?))");
            for (int i = 0; i < 6; i++) {
                tham.add(kw);
            }
            String soPhieu = tuKhoa.replaceFirst("^(?i)(#|pn)\\s*", "");
            if (soPhieu.matches("\\d{1,9}")) {
                sql.append(" OR p.maphieunhap = ?");
                tham.add(Integer.parseInt(soPhieu));
            }
            sql.append(")");
        }
        if ("ht".equals(tt)) {
            sql.append(" AND p.trangthai = ?");
            tham.add(HOAN_TAT);
        } else if ("huy".equals(tt)) {
            sql.append(" AND p.trangthai = ?");
            tham.add(DA_HUY);
        }
        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append(" AND p.ngaynhap >= ?");
            tham.add(java.sql.Date.valueOf(tuNgay));
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append(" AND p.ngaynhap <= ?");
            tham.add(java.sql.Date.valueOf(denNgay));
        }
        sql.append(" ORDER BY p.maphieunhap DESC");

        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return ds;
            }
            Map<Integer, PhieuNhap> theoMa = new LinkedHashMap<>();
            try (PreparedStatement ps = con.prepareStatement(sql.toString())) {
                for (int i = 0; i < tham.size(); i++) {
                    Object v = tham.get(i);
                    if (v instanceof Integer) {
                        ps.setInt(i + 1, (Integer) v);
                    } else if (v instanceof java.sql.Date) {
                        ps.setDate(i + 1, (java.sql.Date) v);
                    } else {
                        ps.setString(i + 1, (String) v);
                    }
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        PhieuNhap p = new PhieuNhap();
                        p.setMaphieunhap(rs.getInt("maphieunhap"));
                        p.setNhacungcap(rs.getString("nhacungcap"));
                        p.setNgaynhap(String.valueOf(rs.getDate("ngaynhap")));
                        p.setNguoinhap(rs.getString("nguoinhap"));
                        p.setGhichu(rs.getString("ghichu"));
                        p.setTongsoluong(rs.getInt("tongsoluong"));
                        p.setTongtien(rs.getLong("tongtien"));
                        p.setTrangthai(rs.getString("trangthai"));
                        p.setNgaytao(cat16(rs.getString("ngaytao")));
                        p.setNgayhuy(cat16(rs.getString("ngayhuy")));
                        p.setLydohuy(rs.getString("lydohuy"));
                        theoMa.put(p.getMaphieunhap(), p);
                    }
                }
            }
            if (!theoMa.isEmpty()) {
                StringBuilder in = new StringBuilder();
                for (int i = 0; i < theoMa.size(); i++) {
                    in.append(i == 0 ? "?" : ",?");
                }
                String sqlCt = "SELECT machitiet, maphieunhap, masanpham, magoc, tensanpham, kichco, mota, soluong, gianhap "
                        + "FROM phieunhap_chitiet WHERE maphieunhap IN (" + in + ") ORDER BY maphieunhap, machitiet";
                try (PreparedStatement ps = con.prepareStatement(sqlCt)) {
                    int i = 1;
                    for (Integer ma : theoMa.keySet()) {
                        ps.setInt(i++, ma);
                    }
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            PhieuNhapChiTiet d = new PhieuNhapChiTiet();
                            d.setMachitiet(rs.getInt("machitiet"));
                            d.setMaphieunhap(rs.getInt("maphieunhap"));
                            d.setMasanpham(rs.getString("masanpham"));
                            d.setMagoc(rs.getString("magoc"));
                            d.setTensanpham(rs.getString("tensanpham"));
                            d.setKichco(rs.getString("kichco"));
                            d.setMota(rs.getString("mota"));
                            d.setSoluong(rs.getInt("soluong"));
                            d.setGianhap(rs.getInt("gianhap"));
                            theoMa.get(d.getMaphieunhap()).getChitiet().add(d);
                        }
                    }
                }
            }
            ds.addAll(theoMa.values());
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** "2026-11-16 09:30:15.123" -> "2026-11-16 09:30" (giữ nguyên nếu ngắn hơn / null). */
    private static String cat16(String s) {
        return s == null ? null : (s.length() > 16 ? s.substring(0, 16) : s);
    }

    /**
     * Thẻ thống kê: [0] số phiếu hoàn tất, [1] tổng số lượng đã nhập, [2] tổng giá trị nhập (đồng),
     * [3] số phiếu nhập trong tháng này, [4] số phiếu đã hủy. Phiếu đã hủy không tính vào [0]-[3].
     */
    public long[] thongKe() {
        long[] kq = new long[5];
        String sql = "SELECT "
                + "SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END), "
                + "SUM(CASE WHEN trangthai = ? THEN CAST(tongsoluong AS BIGINT) ELSE 0 END), "
                + "SUM(CASE WHEN trangthai = ? THEN tongtien ELSE 0 END), "
                + "SUM(CASE WHEN trangthai = ? AND ngaynhap >= ? THEN 1 ELSE 0 END), "
                + "SUM(CASE WHEN trangthai = ? THEN 1 ELSE 0 END) "
                + "FROM phieunhap";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, HOAN_TAT);
            ps.setString(2, HOAN_TAT);
            ps.setString(3, HOAN_TAT);
            ps.setString(4, HOAN_TAT);
            ps.setDate(5, java.sql.Date.valueOf(LocalDate.now().withDayOfMonth(1)));
            ps.setString(6, DA_HUY);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    for (int i = 0; i < 5; i++) {
                        kq[i] = rs.getLong(i + 1);   // SUM rỗng = NULL -> getLong trả 0
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** Gợi ý nhà cung cấp: các nhà cung cấp đã dùng ở phiếu nhập + ở kho (bỏ các nhãn tự ghi như "Người bán"). */
    public List<String> layNhaCungCap() {
        List<String> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT nhacungcap FROM phieunhap WHERE nhacungcap <> '' "
                + "UNION SELECT nhacungcap FROM khohang WHERE nhacungcap IS NOT NULL AND nhacungcap <> ''");
        for (int i = 0; i < NCC_HE_THONG.length; i++) {
            sql.append(i == 0 ? " AND nhacungcap NOT IN (?" : ",?");
        }
        sql.append(")");
        // Mệnh đề NOT IN ở trên chỉ gắn vào nhánh khohang (nhánh cuối của UNION) - nhánh phieunhap chỉ chứa
        // tên người lập phiếu gõ tay nên không cần lọc.
        sql.append(" ORDER BY nhacungcap");
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < NCC_HE_THONG.length; i++) {
                ps.setString(i + 1, NCC_HE_THONG[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(rs.getString(1));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }
}
