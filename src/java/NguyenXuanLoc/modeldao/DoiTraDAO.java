package modeldao;

import NguyenXuanLoc.modeldao.DiemThuongDao;
import model.TrangThai;
import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import model.DoiTra;

/**
 * Đổi trả hàng - CHỈ áp dụng khi sản phẩm LỖI và trong {@link #SO_NGAY_DOI_TRA} ngày kể từ khi nhận hàng.
 * Hai hình thức: HOAN_TIEN hoặc DOI_SAN_PHAM (đổi sang 1 sản phẩm mới cùng mẫu, cùng size).
 * Hàng lỗi KHÔNG được cộng lại vào kho bán.
 * Cần chạy migration_doitra_loi.sql (cột trangthai.ngaynhan + trigger).
 */
public class DoiTraDAO {

    public static final int SO_NGAY_DOI_TRA = 7;

    public static final String CHO_DUYET = "CHO_DUYET";
    public static final String DA_DUYET = "DA_DUYET";
    public static final String TU_CHOI = "TU_CHOI";

    public static final String HOAN_TIEN = "HOAN_TIEN";
    public static final String DOI_SAN_PHAM = "DOI_SAN_PHAM";

    /** Các lý do lỗi được chấp nhận (khách chỉ được chọn trong danh sách này). */
    public static final List<String> LY_DO_LOI = Collections.unmodifiableList(Arrays.asList(
            "Rách / thủng", "Sút chỉ / bung đường may", "Phai màu / lem màu",
            "Hỏng khóa / nút", "Giao sai sản phẩm", "Lỗi khác"));

    public static final int OK = 0;
    public static final int KHONG_HOP_LE = 1;
    public static final int DA_CO_YEU_CAU = 2;
    public static final int DON_BI_KHOA = 3;
    public static final int DON_DA_THAY_DOI = 4;
    public static final int LOI = 5;
    public static final int HET_HAN = 6;
    public static final int HET_HANG = 7;
    public static final int OK_DOI = 8;

    private static final String SELECT_YEU_CAU
            = "SELECT d.id, d.madonhang, d.matrangthai, d.makhachhang, d.lydo, d.trangthai, d.phanhoi, "
            + "d.ngaytao, d.ngayxuly, d.hinhthuc, d.masanphammoi, d.hinhanh, "
            + "t.masanpham, t.soluong, t.kichco, t.giaban, n.tensanpham, " + InAnDAO.COT_IN + " "
            + "FROM doitra d "
            + "LEFT JOIN trangthai t ON t.matrangthai = d.matrangthai "
            + "LEFT JOIN nguoidung n ON n.masanpham = t.masanpham ";

    private DoiTra anhXaYeuCau(ResultSet rs) throws SQLException {
        DoiTra d = new DoiTra();
        d.setId(rs.getInt("id"));
        d.setMadonhang(rs.getInt("madonhang"));
        d.setMatrangthai(rs.getInt("matrangthai"));
        d.setMakhachhang(rs.getString("makhachhang"));
        d.setLydo(rs.getString("lydo"));
        d.setTrangthai(rs.getString("trangthai"));
        d.setPhanhoi(rs.getString("phanhoi"));
        d.setNgaytao(rs.getTimestamp("ngaytao"));
        d.setNgayxuly(rs.getTimestamp("ngayxuly"));
        d.setHinhthuc(rs.getString("hinhthuc"));
        d.setMasanphammoi(rs.getString("masanphammoi"));
        d.setHinhanh(rs.getString("hinhanh"));
        d.setMasanpham(rs.getString("masanpham"));
        d.setSoluong(rs.getInt("soluong"));
        d.setKichco(rs.getString("kichco"));
        d.setGiaban(rs.getInt("giaban"));
        d.setTensanpham(rs.getString("tensanpham"));
        TrangThai dongIn = new TrangThai();
        InAnDAO.docIn(rs, dongIn);   // IN ÁO THEO YÊU CẦU
        d.setDongIn(dongIn);
        return d;
    }

    /** Trừ kho 1 sản phẩm (nguoiban + khohang); false nếu không đủ hàng / ngừng bán. */
    private boolean truKho(Connection conn, String maSanPham, int soLuong) throws SQLException {
        String sqlNguoiBan = "UPDATE nguoiban SET soluongsanpham = soluongsanpham - ?, "
                + "trangthai = CASE WHEN trangthai = '0' THEN '0' WHEN soluongsanpham - ? <= 0 THEN '2' ELSE '1' END "
                + "WHERE masanpham = ? AND soluongsanpham >= ? AND ISNULL(trangthai, '1') <> '0'";
        try (PreparedStatement ps = conn.prepareStatement(sqlNguoiBan)) {
            ps.setInt(1, soLuong);
            ps.setInt(2, soLuong);
            ps.setString(3, maSanPham);
            ps.setInt(4, soLuong);
            if (ps.executeUpdate() == 0) {
                return false;
            }
        }
        String sqlKho = "UPDATE khohang SET soluongton = CASE WHEN soluongton - ? < 0 THEN 0 ELSE soluongton - ? END "
                + "WHERE masanpham = ?";
        try (PreparedStatement ps = conn.prepareStatement(sqlKho)) {
            ps.setInt(1, soLuong);
            ps.setInt(2, soLuong);
            ps.setString(3, maSanPham);
            ps.executeUpdate();
        }
        return true;
    }

    /** Các dòng hàng khách đã nhận và CÒN TRONG HẠN đổi trả (7 ngày). */
    public List<DoiTra> layDongCoTheTra(String email) {
        String sql = "SELECT t.matrangthai, t.madonhang, t.masanpham, t.soluong, t.kichco, t.giaban, n.tensanpham, "
                + InAnDAO.COT_IN + ", DATEADD(DAY, " + SO_NGAY_DOI_TRA + ", t.ngaynhan) AS hantra "
                + "FROM trangthai t LEFT JOIN nguoidung n ON n.masanpham = t.masanpham "
                + "WHERE t.makhachhang = ? AND t.tinhtrang = 2 "
                + "AND t.ngaynhan IS NOT NULL AND t.ngaynhan >= DATEADD(DAY, -" + SO_NGAY_DOI_TRA + ", GETDATE()) "
                + "AND NOT EXISTS (SELECT 1 FROM doitra d WHERE d.matrangthai = t.matrangthai AND d.trangthai <> 'TU_CHOI') "
                + "AND NOT EXISTS (SELECT 1 FROM donhang o WHERE o.madonhang = t.madonhang AND o.trangthai = N'Đã khóa') "
                + "ORDER BY t.ngaynhan DESC";
        List<DoiTra> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DoiTra d = new DoiTra();
                    d.setMatrangthai(rs.getInt("matrangthai"));
                    d.setMadonhang(rs.getInt("madonhang"));
                    d.setMasanpham(rs.getString("masanpham"));
                    d.setSoluong(rs.getInt("soluong"));
                    d.setKichco(rs.getString("kichco"));
                    d.setGiaban(rs.getInt("giaban"));
                    d.setTensanpham(rs.getString("tensanpham"));
                    TrangThai dongIn = new TrangThai();
                    InAnDAO.docIn(rs, dongIn);   // IN ÁO THEO YÊU CẦU
                    d.setDongIn(dongIn);
                    d.setHantra(rs.getTimestamp("hantra"));
                    ds.add(d);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    public List<DoiTra> layCuaKhach(String email) {
        String sql = SELECT_YEU_CAU + "WHERE d.makhachhang = ? ORDER BY d.id DESC";
        List<DoiTra> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(anhXaYeuCau(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    public List<DoiTra> layTatCa(String trangThaiLoc) {
        boolean loc = CHO_DUYET.equals(trangThaiLoc) || DA_DUYET.equals(trangThaiLoc) || TU_CHOI.equals(trangThaiLoc);
        String sql = SELECT_YEU_CAU + (loc ? "WHERE d.trangthai = ? " : "") + "ORDER BY d.id DESC";
        List<DoiTra> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            if (loc) {
                ps.setString(1, trangThaiLoc);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(anhXaYeuCau(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ds;
    }

    public int demChoDuyet() {
        String sql = "SELECT COUNT(*) FROM doitra WHERE trangthai = 'CHO_DUYET'";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Khách gửi yêu cầu. Điều kiện: dòng hàng của khách, đã nhận, còn trong 7 ngày, đơn không bị khóa,
     * chưa có yêu cầu đang xử lý, lý do thuộc danh sách lỗi; nếu đổi thì sản phẩm cùng mẫu phải còn hàng.
     */
    public int guiYeuCau(String email, int matrangthai, String lydo, String hinhThuc) {
        return guiYeuCau(email, matrangthai, lydo, hinhThuc, null);
    }

    /** Như trên, kèm tên file ảnh sản phẩm lỗi do khách chụp (đã lưu bằng util.ImageStorage). */
    public int guiYeuCau(String email, int matrangthai, String lydo, String hinhThuc, String hinhAnh) {
        if (!HOAN_TIEN.equals(hinhThuc) && !DOI_SAN_PHAM.equals(hinhThuc)) {
            return KHONG_HOP_LE;
        }
        boolean doi = DOI_SAN_PHAM.equals(hinhThuc);
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int maDonHang;
                String maSanPham;
                int soLuong;
                boolean conHan;
                String sqlDong = "SELECT madonhang, tinhtrang, makhachhang, masanpham, soluong, "
                        + "CASE WHEN ngaynhan IS NOT NULL AND ngaynhan >= DATEADD(DAY, -" + SO_NGAY_DOI_TRA + ", GETDATE()) "
                        + "THEN 1 ELSE 0 END AS conhan "
                        + "FROM trangthai WITH (UPDLOCK, ROWLOCK) WHERE matrangthai = ?";
                try (PreparedStatement ps = conn.prepareStatement(sqlDong)) {
                    ps.setInt(1, matrangthai);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || !email.equals(rs.getString("makhachhang")) || rs.getInt("tinhtrang") != 2) {
                            conn.rollback();
                            return KHONG_HOP_LE;
                        }
                        maDonHang = rs.getInt("madonhang");
                        maSanPham = rs.getString("masanpham");
                        soLuong = rs.getInt("soluong");
                        conHan = rs.getInt("conhan") == 1;
                    }
                }
                if (!conHan) {
                    conn.rollback();
                    return HET_HAN;
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) FROM donhang WHERE madonhang = ? AND trangthai = N'Đã khóa'")) {
                    ps.setInt(1, maDonHang);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return DON_BI_KHOA;
                        }
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT COUNT(*) FROM doitra WHERE matrangthai = ? AND trangthai <> 'TU_CHOI'")) {
                    ps.setInt(1, matrangthai);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            conn.rollback();
                            return DA_CO_YEU_CAU;
                        }
                    }
                }

                if (doi) {
                    // đổi sản phẩm mới: cần còn đủ hàng cùng mẫu/size
                    try (PreparedStatement ps = conn.prepareStatement(
                            "SELECT COUNT(*) FROM nguoiban WHERE masanpham = ? AND soluongsanpham >= ? "
                            + "AND ISNULL(trangthai, '1') NOT IN ('0', '2')")) {
                        ps.setString(1, maSanPham);
                        ps.setInt(2, soLuong);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (!rs.next() || rs.getInt(1) == 0) {
                                conn.rollback();
                                return HET_HANG;
                            }
                        }
                    }
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "INSERT INTO doitra (madonhang, matrangthai, makhachhang, lydo, hinhthuc, masanphammoi, hinhanh) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?)")) {
                    ps.setInt(1, maDonHang);
                    ps.setInt(2, matrangthai);
                    ps.setString(3, email);
                    ps.setString(4, lydo);
                    ps.setString(5, hinhThuc);
                    ps.setString(6, doi ? maSanPham : null);
                    ps.setString(7, hinhAnh);
                    ps.executeUpdate();
                }
                conn.commit();
                return OK;
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            if (e.getErrorCode() == 2601 || e.getErrorCode() == 2627) {
                return DA_CO_YEU_CAU;
            }
            e.printStackTrace();
            return LOI;
        }
    }

    /**
     * Admin duyệt.
     * - HOAN_TIEN: dòng chuyển sang Hủy/Hoàn trả (tinhtrang=3), thu hồi điểm, hoàn lượt mã giảm giá khi cả đơn đã hoàn.
     *              KHÔNG cộng kho (hàng lỗi). Việc chuyển tiền cho khách do cửa hàng làm ngoài hệ thống.
     * - DOI_SAN_PHAM: trừ kho 1 sản phẩm mới cùng mẫu, giữ nguyên trạng thái và điểm thưởng. KHÔNG cộng kho hàng lỗi.
     */
    public int duyet(int id) {
        int maDonHang = 0;
        boolean doi;
        try (Connection conn = dbconnect.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int maTrangThai;
                String hinhThuc;
                String sqlYeuCau = "SELECT matrangthai, madonhang, hinhthuc FROM doitra WITH (UPDLOCK, ROWLOCK) "
                        + "WHERE id = ? AND trangthai = 'CHO_DUYET'";
                try (PreparedStatement ps = conn.prepareStatement(sqlYeuCau)) {
                    ps.setInt(1, id);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return KHONG_HOP_LE;
                        }
                        maTrangThai = rs.getInt(1);
                        maDonHang = rs.getInt(2);
                        hinhThuc = rs.getString(3);
                    }
                }
                doi = DOI_SAN_PHAM.equals(hinhThuc);

                String maSanPham;
                int soLuong;
                try (PreparedStatement ps = conn.prepareStatement(
                        "SELECT masanpham, soluong FROM trangthai WHERE matrangthai = ?")) {
                    ps.setInt(1, maTrangThai);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return DON_DA_THAY_DOI;
                        }
                        maSanPham = rs.getString(1);
                        soLuong = rs.getInt(2);
                    }
                }

                // Câu UPDATE có điều kiện (còn "Đã nhận" và đơn không bị khóa): hoàn tiền -> 3; đổi -> giữ nguyên 2
                String sqlDoiTrangThai = "UPDATE trangthai SET tinhtrang = " + (doi ? "2" : "3")
                        + " WHERE matrangthai = ? AND tinhtrang = 2" + TrangThaiDAO.DK_KHONG_KHOA;
                int soDong;
                try (PreparedStatement ps = conn.prepareStatement(sqlDoiTrangThai)) {
                    ps.setInt(1, maTrangThai);
                    soDong = ps.executeUpdate();
                }
                if (soDong == 0) {
                    conn.rollback();
                    return DON_DA_THAY_DOI;
                }

                if (doi) {
                    if (!truKho(conn, maSanPham, soLuong)) {
                        conn.rollback();
                        return HET_HANG;
                    }
                } else {
                    DiemThuongDao.xuLyDiemKhiHuy(conn, maDonHang, maTrangThai);
                }

                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE doitra SET trangthai = 'DA_DUYET', ngayxuly = GETDATE() WHERE id = ?")) {
                    ps.setInt(1, id);
                    ps.executeUpdate();
                }
                conn.commit();
            } catch (SQLException | RuntimeException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return LOI;
        }
        if (doi) {
            return OK_DOI;
        }
        new TrangThaiDAO().hoanLaiMaGiamGiaNeuHetHieuLuc(maDonHang);
        return OK;
    }

    public boolean tuChoi(int id, String phanHoi) {
        String sql = "UPDATE doitra SET trangthai = 'TU_CHOI', phanhoi = ?, ngayxuly = GETDATE() "
                + "WHERE id = ? AND trangthai = 'CHO_DUYET'";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, phanHoi);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
