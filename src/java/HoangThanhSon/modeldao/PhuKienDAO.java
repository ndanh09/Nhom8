package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.PhuKien;

/**
 * Truy vấn cho module Phụ kiện.
 *
 * Phụ kiện nằm chung bảng nguoiban (bản quản lý) / nguoidung (bản khách đọc, trigger tự đồng bộ)
 * / khohang với áo đấu, phân biệt bằng danhmuc = "Phụ kiện", kichco = "FREE", magoc = masanpham.
 * Thông tin riêng (loại, thương hiệu, mô tả) nằm ở bảng phukien_thongtin.
 */
public class PhuKienDAO {

    public static final String DANH_MUC = "Phụ kiện";
    public static final String SIZE_MAC_DINH = "FREE";
    /** Còn từ số này trở xuống (và > 0) thì tính là "sắp hết hàng". */
    public static final int NGUONG_SAP_HET = 5;

    private final nguoibandao nbDao = new nguoibandao();
    private final quanlykhohangdao khoDao = new quanlykhohangdao();

    // ------------------------------------------------------------------ đọc

    /** bang chỉ nhận "nguoiban" hoặc "nguoidung" (hằng số trong code, không phải dữ liệu người dùng). */
    private static String selectChung(String bang) {
        return "SELECT t.masanpham, t.tensanpham, t.hinhanh, t.soluongsanpham, t.kichco, t.giasanpham, "
                + "t.ngayban, t.trangthai, t.danhmuc, pk.loai, pk.thuonghieu, pk.mota, "
                + "ISNULL(ds.daban, 0) AS daban "
                + "FROM " + bang + " t "
                + "LEFT JOIN phukien_thongtin pk ON pk.masanpham = t.masanpham "
                + "LEFT JOIN (SELECT masanpham, SUM(soluong) AS daban FROM trangthai "
                + "           WHERE tinhtrang = 2 GROUP BY masanpham) ds ON ds.masanpham = t.masanpham "
                + "WHERE t.danhmuc = ? ";
    }

    private PhuKien docDong(ResultSet rs) throws SQLException {
        PhuKien p = new PhuKien();
        p.setMasanpham(rs.getString("masanpham"));
        p.setTensanpham(rs.getString("tensanpham"));
        p.setHinhanh(rs.getString("hinhanh"));
        p.setSoluongsanpham(rs.getInt("soluongsanpham"));
        p.setKichco(rs.getString("kichco"));
        p.setGiasanpham(rs.getInt("giasanpham"));
        p.setNgayban(rs.getString("ngayban"));
        p.setTrangthai(rs.getString("trangthai"));
        p.setDanhmuc(rs.getString("danhmuc"));
        p.setLoai(rs.getString("loai"));
        p.setThuonghieu(rs.getString("thuonghieu"));
        p.setMota(rs.getString("mota"));
        p.setDaban(rs.getInt("daban"));
        return p;
    }

    /** Toàn bộ phụ kiện khách nhìn thấy (đọc từ nguoidung): hàng còn bán xếp trước, mới nhất trước. */
    public List<PhuKien> layChoKhach() {
        List<PhuKien> ds = new ArrayList<>();
        String sql = selectChung("nguoidung")
                + "ORDER BY CASE WHEN t.trangthai = '1' AND t.soluongsanpham > 0 THEN 0 ELSE 1 END, "
                + "t.ngayban DESC, t.tensanpham";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, DANH_MUC);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docDong(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Một phụ kiện theo mã, bản khách đọc (nguoidung). Không phải phụ kiện thì trả null. */
    public PhuKien layTheoMaChoKhach(String ma) {
        return layMot("nguoidung", ma);
    }

    /** Một phụ kiện theo mã, bản quản lý (nguoiban). Không phải phụ kiện thì trả null. */
    public PhuKien layTheoMa(String ma) {
        return layMot("nguoiban", ma);
    }

    private PhuKien layMot(String bang, String ma) {
        if (ma == null || ma.trim().isEmpty()) {
            return null;
        }
        String sql = selectChung(bang) + "AND t.masanpham = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, DANH_MUC);
            ps.setString(2, ma.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return docDong(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Danh sách cho trang quản lý, có lọc.
     *
     * @param tuKhoa  tìm theo mã / tên / thương hiệu (rỗng = bỏ qua)
     * @param loai    lọc đúng loại (rỗng = bỏ qua)
     * @param tinhTrang "1" còn hàng, "saphet" sắp hết, "2" hết hàng, "0" ngừng bán (rỗng = tất cả)
     */
    public List<PhuKien> layDanhSachQuanLy(String tuKhoa, String loai, String tinhTrang) {
        List<PhuKien> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder(selectChung("nguoiban"));
        List<String> thamSo = new ArrayList<>();
        if (tuKhoa != null && !tuKhoa.trim().isEmpty()) {
            sql.append("AND (t.masanpham LIKE ? OR t.tensanpham LIKE ? OR pk.thuonghieu LIKE ?) ");
            String kw = "%" + tuKhoa.trim() + "%";
            thamSo.add(kw);
            thamSo.add(kw);
            thamSo.add(kw);
        }
        if (loai != null && !loai.trim().isEmpty()) {
            sql.append("AND pk.loai = ? ");
            thamSo.add(loai.trim());
        }
        if ("1".equals(tinhTrang)) {
            sql.append("AND t.trangthai = '1' AND t.soluongsanpham > 0 ");
        } else if ("saphet".equals(tinhTrang)) {
            sql.append("AND t.trangthai = '1' AND t.soluongsanpham > 0 AND t.soluongsanpham <= ")
                    .append(NGUONG_SAP_HET).append(' ');
        } else if ("2".equals(tinhTrang)) {
            sql.append("AND t.trangthai <> '0' AND t.soluongsanpham <= 0 ");
        } else if ("0".equals(tinhTrang)) {
            sql.append("AND t.trangthai = '0' ");
        }
        sql.append("ORDER BY t.ngayban DESC, t.masanpham");

        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            ps.setString(1, DANH_MUC);
            int i = 2;
            for (String s : thamSo) {
                ps.setString(i++, s);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(docDong(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** Các loại phụ kiện đang có. choKhach = true: chỉ tính phụ kiện khách nhìn thấy (nguoidung). */
    public List<String> layDanhSachLoai(boolean choKhach) {
        List<String> ds = new ArrayList<>();
        String bang = choKhach ? "nguoidung" : "nguoiban";
        String sql = "SELECT DISTINCT pk.loai FROM phukien_thongtin pk "
                + "INNER JOIN " + bang + " t ON t.masanpham = pk.masanpham "
                + "WHERE t.danhmuc = ? AND pk.loai IS NOT NULL AND LTRIM(RTRIM(pk.loai)) <> '' "
                + "ORDER BY pk.loai";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, DANH_MUC);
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

    /**
     * Số liệu cho các thẻ thống kê:
     * [0] tổng số phụ kiện, [1] tổng tồn kho, [2] còn hàng, [3] sắp hết, [4] hết hàng, [5] ngừng bán.
     */
    public int[] thongKe() {
        int[] kq = new int[6];
        String sql = "SELECT COUNT(*) AS tong, "
                + "ISNULL(SUM(soluongsanpham), 0) AS ton, "
                + "ISNULL(SUM(CASE WHEN trangthai = '1' AND soluongsanpham > 0 THEN 1 ELSE 0 END), 0) AS conhang, "
                + "ISNULL(SUM(CASE WHEN trangthai = '1' AND soluongsanpham > 0 AND soluongsanpham <= ? "
                + "           THEN 1 ELSE 0 END), 0) AS saphet, "
                + "ISNULL(SUM(CASE WHEN trangthai <> '0' AND soluongsanpham <= 0 THEN 1 ELSE 0 END), 0) AS hethang, "
                + "ISNULL(SUM(CASE WHEN trangthai = '0' THEN 1 ELSE 0 END), 0) AS ngungban "
                + "FROM nguoiban WHERE danhmuc = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, NGUONG_SAP_HET);
            ps.setString(2, DANH_MUC);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq[0] = rs.getInt("tong");
                    kq[1] = rs.getInt("ton");
                    kq[2] = rs.getInt("conhang");
                    kq[3] = rs.getInt("saphet");
                    kq[4] = rs.getInt("hethang");
                    kq[5] = rs.getInt("ngungban");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    public boolean tonTaiMa(String ma) {
        return nbDao.check(ma);
    }

    /** Sinh mã PK001, PK002... chưa bị dùng. */
    public String taoMaMoi() {
        int n = 1;
        String sql = "SELECT COUNT(*) FROM nguoiban WHERE danhmuc = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, DANH_MUC);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    n = rs.getInt(1) + 1;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        String ma = String.format("PK%03d", n);
        while (nbDao.check(ma)) {
            n++;
            ma = String.format("PK%03d", n);
        }
        return ma;
    }

    /** Số dòng đơn hàng đã phát sinh cho mã này (xóa phụ kiện đã có đơn sẽ làm mất lịch sử đơn). */
    public int demDongDonHang(String ma) {
        String sql = "SELECT COUNT(*) FROM trangthai WHERE masanpham = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ma);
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

    // ------------------------------------------------------------------ ghi

    /** Trạng thái lưu DB: "0" nếu chọn ngừng bán; ngược lại theo tồn kho ("1" còn, "2" hết). */
    public static String tinhTrangThai(boolean ngungBan, int tonKho) {
        if (ngungBan) {
            return "0";
        }
        return tonKho > 0 ? "1" : "2";
    }

    /** Thêm phụ kiện mới (nguoiban + phukien_thongtin trong 1 giao dịch), rồi ghi sổ kho. */
    public boolean them(PhuKien p) {
        String sqlNb = "INSERT INTO nguoiban (masanpham, magoc, tensanpham, hinhanh, soluongsanpham, "
                + "kichco, giasanpham, ngayban, trangthai, danhmuc) VALUES (?,?,?,?,?,?,?,?,?,?)";
        String sqlPk = "INSERT INTO phukien_thongtin (masanpham, loai, thuonghieu, mota) VALUES (?,?,?,?)";
        Connection con = null;
        boolean ok = false;
        try {
            con = dbconnect.getConnection();
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(sqlNb);
                 PreparedStatement ps2 = con.prepareStatement(sqlPk)) {
                ps1.setString(1, p.getMasanpham());
                ps1.setString(2, p.getMasanpham());
                ps1.setString(3, p.getTensanpham());
                ps1.setString(4, p.getHinhanh());
                ps1.setInt(5, p.getSoluongsanpham());
                ps1.setString(6, SIZE_MAC_DINH);
                ps1.setInt(7, p.getGiasanpham());
                ps1.setDate(8, java.sql.Date.valueOf(p.getNgayban()));
                ps1.setString(9, p.getTrangthai());
                ps1.setString(10, DANH_MUC);
                ps1.executeUpdate();

                ps2.setString(1, p.getMasanpham());
                ps2.setString(2, p.getLoai());
                ps2.setString(3, p.getThuonghieu());
                ps2.setString(4, p.getMota());
                ps2.executeUpdate();
                con.commit();
                ok = true;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            dong(con);
        }
        if (ok) {
            // Cùng cách nguoibanservlet làm với áo: ghi sổ kho từ trang quản lý sản phẩm.
            khoDao.themHoacCongDon(p.getMasanpham(), p.getSoluongsanpham(), "Người bán");
        }
        return ok;
    }

    /**
     * Sửa thông tin chung. KHÔNG đổi số lượng (dùng nhapThem) để tồn kho ở nguoiban và khohang không lệch nhau.
     * Trigger của nguoiban tự đồng bộ sang nguoidung.
     */
    public boolean sua(PhuKien p) {
        String sqlNb = "UPDATE nguoiban SET tensanpham = ?, hinhanh = ?, giasanpham = ?, ngayban = ?, "
                + "trangthai = ? WHERE masanpham = ? AND danhmuc = ?";
        String sqlPkUpdate = "UPDATE phukien_thongtin SET loai = ?, thuonghieu = ?, mota = ? WHERE masanpham = ?";
        String sqlPkInsert = "INSERT INTO phukien_thongtin (masanpham, loai, thuonghieu, mota) VALUES (?,?,?,?)";
        Connection con = null;
        try {
            con = dbconnect.getConnection();
            con.setAutoCommit(false);
            try (PreparedStatement ps1 = con.prepareStatement(sqlNb);
                 PreparedStatement ps2 = con.prepareStatement(sqlPkUpdate)) {
                ps1.setString(1, p.getTensanpham());
                ps1.setString(2, p.getHinhanh());
                ps1.setInt(3, p.getGiasanpham());
                ps1.setDate(4, java.sql.Date.valueOf(p.getNgayban()));
                ps1.setString(5, p.getTrangthai());
                ps1.setString(6, p.getMasanpham());
                ps1.setString(7, DANH_MUC);
                if (ps1.executeUpdate() == 0) {
                    con.rollback();
                    return false;
                }
                ps2.setString(1, p.getLoai());
                ps2.setString(2, p.getThuonghieu());
                ps2.setString(3, p.getMota());
                ps2.setString(4, p.getMasanpham());
                if (ps2.executeUpdate() == 0) {
                    try (PreparedStatement ps3 = con.prepareStatement(sqlPkInsert)) {
                        ps3.setString(1, p.getMasanpham());
                        ps3.setString(2, p.getLoai());
                        ps3.setString(3, p.getThuonghieu());
                        ps3.setString(4, p.getMota());
                        ps3.executeUpdate();
                    }
                }
                con.commit();
                return true;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            dong(con);
        }
        return false;
    }

    /** Ngừng bán / mở bán lại. Mở bán lại thì trạng thái tự theo tồn kho (còn hàng hoặc hết hàng). */
    public boolean doiTrangThai(String ma, boolean ngungBan) {
        String sql = "UPDATE nguoiban SET trangthai = CASE WHEN ? = 1 THEN '0' "
                + "WHEN soluongsanpham > 0 THEN '1' ELSE '2' END WHERE masanpham = ? AND danhmuc = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ngungBan ? 1 : 0);
            ps.setString(2, ma);
            ps.setString(3, DANH_MUC);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Nhập thêm hàng: cộng tồn ở nguoiban (khách thấy ngay, hết hàng tự chuyển lại còn hàng,
     * ngừng bán thì giữ nguyên) và cộng dồn sổ kho.
     */
    public boolean nhapThem(String ma, int soLuong, String nhaCungCap) {
        if (soLuong <= 0 || layTheoMa(ma) == null) {
            return false;
        }
        nbDao.congSoLuong(ma, soLuong);
        khoDao.themHoacCongDon(ma, soLuong, nhaCungCap == null || nhaCungCap.trim().isEmpty()
                ? "Nhập thêm" : nhaCungCap.trim());
        return true;
    }

    /**
     * Xóa phụ kiện.
     *
     * @return 1 = đã xóa; 0 = không tìm thấy hoặc lỗi; -1 = đã có đơn hàng (không xóa, nên chuyển sang Ngừng bán)
     */
    public int xoa(String ma) {
        if (layTheoMa(ma) == null) {
            return 0;
        }
        if (demDongDonHang(ma) > 0) {
            return -1;
        }
        String sql = "DELETE FROM nguoiban WHERE masanpham = ? AND danhmuc = ?";
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, ma);
            ps.setString(2, DANH_MUC);
            return ps.executeUpdate() > 0 ? 1 : 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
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
