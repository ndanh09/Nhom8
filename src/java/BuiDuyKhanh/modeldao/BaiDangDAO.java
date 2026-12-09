package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import model.BaiDang;

/**
 * Truy vấn bảng "baidang" và "baidang_sanpham" (xem migration_baidang.sql).
 *
 * Các hàm dành cho trang KHÁCH (getTrangChu, getTrangSanPham, getTheoSanPham, getCongKhai...) không bao giờ
 * ném lỗi: chưa chạy migration hoặc lỗi SQL thì trả về danh sách rỗng / null để các trang đang chạy ổn định
 * (trang chủ, sản phẩm, chi tiết sản phẩm) không bị hỏng.
 */
public class BaiDangDAO {

    /** Cột dùng cho danh sách: nội dung chỉ lấy đoạn đầu (đủ để tạo tóm tắt), tránh kéo cả bài dài. */
    private static final String COT_DANH_SACH
            = "id, tieude, tomtat, LEFT(noidung, 400) AS noidung, hinhanh, dang, hien_trangchu, hien_sanpham, thutu, ngaytao, ngaycapnhat";

    private static final String THU_TU = " ORDER BY thutu, ngaytao DESC, id DESC";

    private static final int TOI_DA_SAN_PHAM_MOI_BAI = 200;

    private BaiDang anhXa(ResultSet rs) throws SQLException {
        BaiDang b = new BaiDang();
        b.setId(rs.getInt("id"));
        b.setTieude(rs.getString("tieude"));
        b.setTomtat(rs.getString("tomtat"));
        b.setNoidung(rs.getString("noidung"));
        b.setHinhanh(rs.getString("hinhanh"));
        b.setDang(rs.getBoolean("dang"));
        b.setHienTrangChu(rs.getBoolean("hien_trangchu"));
        b.setHienSanPham(rs.getBoolean("hien_sanpham"));
        b.setThutu(rs.getInt("thutu"));
        b.setNgaytao(rs.getTimestamp("ngaytao"));
        b.setNgaycapnhat(rs.getTimestamp("ngaycapnhat"));
        return b;
    }

    private void loi(String ham, Exception e) {
        System.err.println("BaiDangDAO." + ham + ": " + e.getMessage()
                + " (đã chạy migration_baidang.sql chưa?)");
    }

    // ======================= PHÍA KHÁCH (chỉ bài đã đăng) =======================

    private ArrayList<BaiDang> truyVanDanhSach(String ham, String dieuKien, String thamSo, int gioiHan) {
        ArrayList<BaiDang> ds = new ArrayList<>();
        String sql = "SELECT TOP (?) " + COT_DANH_SACH + " FROM baidang WHERE dang = 1 " + dieuKien + THU_TU;
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            int i = 1;
            ps.setInt(i++, gioiHan);
            if (thamSo != null) {
                ps.setString(i, thamSo);
            }
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ds.add(anhXa(rs));
            }
        } catch (Exception e) {
            loi(ham, e);
            return new ArrayList<>();
        }
        return ds;
    }

    /** Bài đã đăng được chọn hiện ở trang chủ. */
    public ArrayList<BaiDang> getTrangChu(int gioiHan) {
        return truyVanDanhSach("getTrangChu", "AND hien_trangchu = 1", null, gioiHan);
    }

    /** Bài đã đăng được chọn hiện ở trang sản phẩm. */
    public ArrayList<BaiDang> getTrangSanPham(int gioiHan) {
        return truyVanDanhSach("getTrangSanPham", "AND hien_sanpham = 1", null, gioiHan);
    }

    /** Bài đã đăng được gắn vào sản phẩm có tên "tensanpham" (hiện ở trang chi tiết sản phẩm đó). */
    public ArrayList<BaiDang> getTheoSanPham(String tensanpham, int gioiHan) {
        if (tensanpham == null || tensanpham.trim().isEmpty()) {
            return new ArrayList<>();
        }
        return truyVanDanhSach("getTheoSanPham",
                "AND EXISTS (SELECT 1 FROM baidang_sanpham s WHERE s.baidang_id = baidang.id AND s.tensanpham = ?)",
                tensanpham, gioiHan);
    }

    /** Tất cả bài đã đăng (trang /baidang). */
    public ArrayList<BaiDang> getTatCaCongKhai(int gioiHan) {
        return truyVanDanhSach("getTatCaCongKhai", "", null, gioiHan);
    }

    /** Các bài đã đăng khác, để gợi ý cuối trang đọc bài. */
    public ArrayList<BaiDang> getBaiKhac(int idLoaiTru, int gioiHan) {
        ArrayList<BaiDang> ds = new ArrayList<>();
        String sql = "SELECT TOP (?) " + COT_DANH_SACH + " FROM baidang WHERE dang = 1 AND id <> ?" + THU_TU;
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, gioiHan);
            ps.setInt(2, idLoaiTru);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ds.add(anhXa(rs));
            }
        } catch (Exception e) {
            loi("getBaiKhac", e);
            return new ArrayList<>();
        }
        return ds;
    }

    /** Một bài ĐÃ ĐĂNG (đủ nội dung + sản phẩm gắn). null nếu không có / là nháp / lỗi. */
    public BaiDang getCongKhai(int id) {
        BaiDang b = getBaiDang(id);
        return (b != null && b.isDang()) ? b : null;
    }

    // ======================= PHÍA ADMIN =======================

    /**
     * Danh sách cho trang admin (gồm cả nháp).
     * loc: "" = tất cả, TRANGCHU, SANPHAM, GANSP (có gắn sản phẩm), NHAP (chưa đăng).
     */
    public ArrayList<BaiDang> getDanhSach(String loc) {
        String dieuKien = "";
        if ("TRANGCHU".equals(loc)) {
            dieuKien = "WHERE b.hien_trangchu = 1 ";
        } else if ("SANPHAM".equals(loc)) {
            dieuKien = "WHERE b.hien_sanpham = 1 ";
        } else if ("GANSP".equals(loc)) {
            dieuKien = "WHERE EXISTS (SELECT 1 FROM baidang_sanpham x WHERE x.baidang_id = b.id) ";
        } else if ("NHAP".equals(loc)) {
            dieuKien = "WHERE b.dang = 0 ";
        }
        String sql = "SELECT b.id, b.tieude, b.tomtat, LEFT(b.noidung, 400) AS noidung, b.hinhanh, b.dang, "
                + "b.hien_trangchu, b.hien_sanpham, b.thutu, b.ngaytao, b.ngaycapnhat, "
                + "(SELECT COUNT(*) FROM baidang_sanpham s WHERE s.baidang_id = b.id) AS sosp "
                + "FROM baidang b " + dieuKien + "ORDER BY b.thutu, b.ngaytao DESC, b.id DESC";
        ArrayList<BaiDang> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                BaiDang b = anhXa(rs);
                b.setSoSanPham(rs.getInt("sosp"));
                ds.add(b);
            }
        } catch (Exception e) {
            loi("getDanhSach", e);
        }
        return ds;
    }

    /** Một bài (kể cả nháp) đủ nội dung + danh sách tên sản phẩm gắn. null nếu không có / lỗi. */
    public BaiDang getBaiDang(int id) {
        String sql = "SELECT * FROM baidang WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (!rs.next()) {
                return null;
            }
            BaiDang b = anhXa(rs);
            rs.close();
            try (PreparedStatement ps2 = conn.prepareStatement(
                    "SELECT tensanpham FROM baidang_sanpham WHERE baidang_id = ? ORDER BY tensanpham")) {
                ps2.setInt(1, id);
                ResultSet rs2 = ps2.executeQuery();
                List<String> ten = new ArrayList<>();
                while (rs2.next()) {
                    ten.add(rs2.getString(1));
                }
                b.setDsSanPham(ten);
                b.setSoSanPham(ten.size());
            }
            return b;
        } catch (Exception e) {
            loi("getBaiDang", e);
            return null;
        }
    }

    /**
     * Tên các sản phẩm có thể gắn bài (mỗi tên 1 lần, bỏ Phụ kiện vì phụ kiện có trang chi tiết riêng).
     */
    public ArrayList<String> getTenSanPhamCoTheGan() {
        ArrayList<String> ds = new ArrayList<>();
        String sql = "SELECT tensanpham FROM nguoidung WHERE tensanpham IS NOT NULL AND ISNULL(danhmuc, '') <> ? "
                + "GROUP BY tensanpham ORDER BY tensanpham";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, PhuKienDAO.DANH_MUC);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                String t = rs.getString(1);
                if (t != null && !t.trim().isEmpty()) {
                    ds.add(t);
                }
            }
        } catch (Exception e) {
            loi("getTenSanPhamCoTheGan", e);
        }
        return ds;
    }

    /** Thêm bài + các sản phẩm gắn trong 1 giao dịch. Trả về id mới, hoặc -1 nếu lỗi. */
    public int them(BaiDang b) {
        String sql = "INSERT INTO baidang (tieude, tomtat, noidung, hinhanh, dang, hien_trangchu, hien_sanpham, thutu) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = dbconnect.getConnection();
            conn.setAutoCommit(false);
            int idMoi;
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, b.getTieude());
                ps.setString(2, b.getTomtat());
                ps.setString(3, b.getNoidung());
                ps.setString(4, b.getHinhanh());
                ps.setBoolean(5, b.isDang());
                ps.setBoolean(6, b.isHienTrangChu());
                ps.setBoolean(7, b.isHienSanPham());
                ps.setInt(8, b.getThutu());
                ps.executeUpdate();
                ResultSet keys = ps.getGeneratedKeys();
                if (!keys.next()) {
                    throw new SQLException("Không lấy được id bài đăng vừa thêm.");
                }
                idMoi = keys.getInt(1);
            }
            ghiSanPham(conn, idMoi, b.getDsSanPham());
            conn.commit();
            return idMoi;
        } catch (Exception e) {
            loi("them", e);
            rollback(conn);
            return -1;
        } finally {
            dong(conn);
        }
    }

    /** Sửa bài + ghi lại danh sách sản phẩm gắn. doiAnh = true thì ghi hinhanh (null = bỏ ảnh), false = giữ ảnh cũ. */
    public boolean sua(BaiDang b, boolean doiAnh) {
        String sql = "UPDATE baidang SET tieude = ?, tomtat = ?, noidung = ?, dang = ?, hien_trangchu = ?, "
                + "hien_sanpham = ?, thutu = ?, ngaycapnhat = GETDATE()" + (doiAnh ? ", hinhanh = ?" : "") + " WHERE id = ?";
        Connection conn = null;
        try {
            conn = dbconnect.getConnection();
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int i = 1;
                ps.setString(i++, b.getTieude());
                ps.setString(i++, b.getTomtat());
                ps.setString(i++, b.getNoidung());
                ps.setBoolean(i++, b.isDang());
                ps.setBoolean(i++, b.isHienTrangChu());
                ps.setBoolean(i++, b.isHienSanPham());
                ps.setInt(i++, b.getThutu());
                if (doiAnh) {
                    ps.setString(i++, b.getHinhanh());
                }
                ps.setInt(i, b.getId());
                if (ps.executeUpdate() == 0) {
                    conn.rollback();
                    return false;
                }
            }
            try (PreparedStatement xoa = conn.prepareStatement("DELETE FROM baidang_sanpham WHERE baidang_id = ?")) {
                xoa.setInt(1, b.getId());
                xoa.executeUpdate();
            }
            ghiSanPham(conn, b.getId(), b.getDsSanPham());
            conn.commit();
            return true;
        } catch (Exception e) {
            loi("sua", e);
            rollback(conn);
            return false;
        } finally {
            dong(conn);
        }
    }

    public boolean capNhatDang(int id, boolean dang) {
        String sql = "UPDATE baidang SET dang = ?, ngaycapnhat = GETDATE() WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, dang);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            loi("capNhatDang", e);
            return false;
        }
    }

    /** Xóa hẳn bài (các dòng gắn sản phẩm tự xóa theo nhờ ON DELETE CASCADE). */
    public boolean xoa(int id) {
        String sql = "DELETE FROM baidang WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            loi("xoa", e);
            return false;
        }
    }

    // ======================= nội bộ =======================

    private void ghiSanPham(Connection conn, int idBai, List<String> dsTen) throws SQLException {
        if (dsTen == null || dsTen.isEmpty()) {
            return;
        }
        Set<String> duyNhat = new LinkedHashSet<>();
        for (String t : dsTen) {
            if (t != null && !t.trim().isEmpty() && duyNhat.size() < TOI_DA_SAN_PHAM_MOI_BAI) {
                duyNhat.add(t.trim());
            }
        }
        try (PreparedStatement ps = conn.prepareStatement(
                "INSERT INTO baidang_sanpham (baidang_id, tensanpham) VALUES (?, ?)")) {
            for (String t : duyNhat) {
                ps.setInt(1, idBai);
                ps.setString(2, t);
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    private void rollback(Connection conn) {
        try {
            if (conn != null) {
                conn.rollback();
            }
        } catch (SQLException ignore) {
            // không làm gì thêm
        }
    }

    private void dong(Connection conn) {
        try {
            if (conn != null) {
                conn.setAutoCommit(true);   // trả kết nối về pool ở trạng thái mặc định
                conn.close();
            }
        } catch (SQLException ignore) {
            // không làm gì thêm
        }
    }
}
