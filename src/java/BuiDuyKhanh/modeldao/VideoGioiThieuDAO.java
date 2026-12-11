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
import model.VideoGioiThieu;

/**
 * Truy vấn bảng "videosp" và "videosp_sanpham" (xem migration_video.sql).
 *
 * Các hàm dành cho KHÁCH không bao giờ ném lỗi: chưa chạy migration hoặc lỗi SQL thì trả về danh sách rỗng / null
 * để trang chủ, trang sản phẩm, chi tiết sản phẩm vẫn chạy ổn định.
 */
public class VideoGioiThieuDAO {

    private static final String COT = "id, tieude, mota, loai, nguon, hinhanh, dang, hien_trangchu, hien_sanpham, thutu, ngaytao, ngaycapnhat";
    private static final String THU_TU = " ORDER BY thutu, ngaytao DESC, id DESC";
    private static final int TOI_DA_SAN_PHAM_MOI_VIDEO = 200;

    private VideoGioiThieu anhXa(ResultSet rs) throws SQLException {
        VideoGioiThieu v = new VideoGioiThieu();
        v.setId(rs.getInt("id"));
        v.setTieude(rs.getString("tieude"));
        v.setMota(rs.getString("mota"));
        v.setLoai(rs.getString("loai"));
        v.setNguon(rs.getString("nguon"));
        v.setHinhanh(rs.getString("hinhanh"));
        v.setDang(rs.getBoolean("dang"));
        v.setHienTrangChu(rs.getBoolean("hien_trangchu"));
        v.setHienSanPham(rs.getBoolean("hien_sanpham"));
        v.setThutu(rs.getInt("thutu"));
        v.setNgaytao(rs.getTimestamp("ngaytao"));
        v.setNgaycapnhat(rs.getTimestamp("ngaycapnhat"));
        return v;
    }

    private void loi(String ham, Exception e) {
        System.err.println("VideoGioiThieuDAO." + ham + ": " + e.getMessage() + " (đã chạy migration_video.sql chưa?)");
    }

    // ======================= PHÍA KHÁCH (chỉ video đã đăng) =======================

    private ArrayList<VideoGioiThieu> truyVan(String ham, String dieuKien, String thamSo, int gioiHan) {
        ArrayList<VideoGioiThieu> ds = new ArrayList<>();
        String sql = "SELECT TOP (?) " + COT + " FROM videosp WHERE dang = 1 " + dieuKien + THU_TU;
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

    public ArrayList<VideoGioiThieu> getTrangChu(int gioiHan) {
        return truyVan("getTrangChu", "AND hien_trangchu = 1", null, gioiHan);
    }

    public ArrayList<VideoGioiThieu> getTrangSanPham(int gioiHan) {
        return truyVan("getTrangSanPham", "AND hien_sanpham = 1", null, gioiHan);
    }

    /** Video đã đăng được gắn vào sản phẩm có tên "tensanpham" (hiện ở trang chi tiết sản phẩm đó). */
    public ArrayList<VideoGioiThieu> getTheoSanPham(String tensanpham, int gioiHan) {
        if (tensanpham == null || tensanpham.trim().isEmpty()) {
            return new ArrayList<>();
        }
        return truyVan("getTheoSanPham",
                "AND EXISTS (SELECT 1 FROM videosp_sanpham s WHERE s.videosp_id = videosp.id AND s.tensanpham = ?)",
                tensanpham, gioiHan);
    }

    public ArrayList<VideoGioiThieu> getTatCaCongKhai(int gioiHan) {
        return truyVan("getTatCaCongKhai", "", null, gioiHan);
    }

    public ArrayList<VideoGioiThieu> getKhac(int idLoaiTru, int gioiHan) {
        ArrayList<VideoGioiThieu> ds = new ArrayList<>();
        String sql = "SELECT TOP (?) " + COT + " FROM videosp WHERE dang = 1 AND id <> ?" + THU_TU;
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, gioiHan);
            ps.setInt(2, idLoaiTru);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                ds.add(anhXa(rs));
            }
        } catch (Exception e) {
            loi("getKhac", e);
            return new ArrayList<>();
        }
        return ds;
    }

    /** Một video ĐÃ ĐĂNG (kèm sản phẩm gắn). null nếu không có / là nháp / lỗi. */
    public VideoGioiThieu getCongKhai(int id) {
        VideoGioiThieu v = getVideo(id);
        return (v != null && v.isDang()) ? v : null;
    }

    /** File video này có đang được phát công khai không (có video đã đăng dùng đúng tên file). */
    public boolean coFileDaDang(String tenFile) {
        String sql = "SELECT 1 FROM videosp WHERE loai = 'file' AND nguon = ? AND dang = 1";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenFile);
            return ps.executeQuery().next();
        } catch (Exception e) {
            loi("coFileDaDang", e);
            return false;
        }
    }

    /** File video này có thuộc video nào (kể cả nháp) không - để admin xem trước nháp. */
    public boolean coFileTrongHeThong(String tenFile) {
        String sql = "SELECT 1 FROM videosp WHERE loai = 'file' AND nguon = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenFile);
            return ps.executeQuery().next();
        } catch (Exception e) {
            loi("coFileTrongHeThong", e);
            return false;
        }
    }

    // ======================= PHÍA ADMIN =======================

    /** loc: "" tất cả, TRANGCHU, SANPHAM, GANSP (có gắn sản phẩm), NHAP (chưa đăng). */
    public ArrayList<VideoGioiThieu> getDanhSach(String loc) {
        String dieuKien = "";
        if ("TRANGCHU".equals(loc)) {
            dieuKien = "WHERE v.hien_trangchu = 1 ";
        } else if ("SANPHAM".equals(loc)) {
            dieuKien = "WHERE v.hien_sanpham = 1 ";
        } else if ("GANSP".equals(loc)) {
            dieuKien = "WHERE EXISTS (SELECT 1 FROM videosp_sanpham x WHERE x.videosp_id = v.id) ";
        } else if ("NHAP".equals(loc)) {
            dieuKien = "WHERE v.dang = 0 ";
        }
        String sql = "SELECT v.id, v.tieude, v.mota, v.loai, v.nguon, v.hinhanh, v.dang, v.hien_trangchu, v.hien_sanpham, "
                + "v.thutu, v.ngaytao, v.ngaycapnhat, "
                + "(SELECT COUNT(*) FROM videosp_sanpham s WHERE s.videosp_id = v.id) AS sosp "
                + "FROM videosp v " + dieuKien + "ORDER BY v.thutu, v.ngaytao DESC, v.id DESC";
        ArrayList<VideoGioiThieu> ds = new ArrayList<>();
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                VideoGioiThieu v = anhXa(rs);
                v.setSoSanPham(rs.getInt("sosp"));
                ds.add(v);
            }
        } catch (Exception e) {
            loi("getDanhSach", e);
        }
        return ds;
    }

    /** Một video (kể cả nháp) kèm danh sách tên sản phẩm gắn. null nếu không có / lỗi. */
    public VideoGioiThieu getVideo(int id) {
        String sql = "SELECT " + COT + " FROM videosp WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (!rs.next()) {
                return null;
            }
            VideoGioiThieu v = anhXa(rs);
            rs.close();
            try (PreparedStatement ps2 = conn.prepareStatement(
                    "SELECT tensanpham FROM videosp_sanpham WHERE videosp_id = ? ORDER BY tensanpham")) {
                ps2.setInt(1, id);
                ResultSet rs2 = ps2.executeQuery();
                List<String> ten = new ArrayList<>();
                while (rs2.next()) {
                    ten.add(rs2.getString(1));
                }
                v.setDsSanPham(ten);
                v.setSoSanPham(ten.size());
            }
            return v;
        } catch (Exception e) {
            loi("getVideo", e);
            return null;
        }
    }

    /** Tên các sản phẩm có thể gắn video (mỗi tên 1 lần, bỏ Phụ kiện và áo nền "Áo thiết kế riêng"). */
    public ArrayList<String> getTenSanPhamCoTheGan() {
        ArrayList<String> ds = new ArrayList<>();
        String sql = "SELECT tensanpham FROM nguoidung WHERE tensanpham IS NOT NULL AND ISNULL(danhmuc, '') NOT IN (?, ?) "
                + "GROUP BY tensanpham ORDER BY tensanpham";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, PhuKienDAO.DANH_MUC);
            ps.setString(2, ThietKeMauAoDAO.DANH_MUC_AO_NEN);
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

    /** Thêm video + sản phẩm gắn trong 1 giao dịch. Trả về id mới, hoặc -1 nếu lỗi. */
    public int them(VideoGioiThieu v) {
        String sql = "INSERT INTO videosp (tieude, mota, loai, nguon, hinhanh, dang, hien_trangchu, hien_sanpham, thutu) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        try {
            conn = dbconnect.getConnection();
            conn.setAutoCommit(false);
            int idMoi;
            try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
                ps.setString(1, v.getTieude());
                ps.setString(2, v.getMota());
                ps.setString(3, v.getLoai());
                ps.setString(4, v.getNguon());
                ps.setString(5, v.getHinhanh());
                ps.setBoolean(6, v.isDang());
                ps.setBoolean(7, v.isHienTrangChu());
                ps.setBoolean(8, v.isHienSanPham());
                ps.setInt(9, v.getThutu());
                ps.executeUpdate();
                ResultSet keys = ps.getGeneratedKeys();
                if (!keys.next()) {
                    throw new SQLException("Không lấy được id video vừa thêm.");
                }
                idMoi = keys.getInt(1);
            }
            ghiSanPham(conn, idMoi, v.getDsSanPham());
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

    /** Sửa video + ghi lại sản phẩm gắn. doiAnh = true thì ghi hinhanh (null = bỏ ảnh), false = giữ ảnh cũ. */
    public boolean sua(VideoGioiThieu v, boolean doiAnh) {
        String sql = "UPDATE videosp SET tieude = ?, mota = ?, loai = ?, nguon = ?, dang = ?, hien_trangchu = ?, "
                + "hien_sanpham = ?, thutu = ?, ngaycapnhat = GETDATE()" + (doiAnh ? ", hinhanh = ?" : "") + " WHERE id = ?";
        Connection conn = null;
        try {
            conn = dbconnect.getConnection();
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                int i = 1;
                ps.setString(i++, v.getTieude());
                ps.setString(i++, v.getMota());
                ps.setString(i++, v.getLoai());
                ps.setString(i++, v.getNguon());
                ps.setBoolean(i++, v.isDang());
                ps.setBoolean(i++, v.isHienTrangChu());
                ps.setBoolean(i++, v.isHienSanPham());
                ps.setInt(i++, v.getThutu());
                if (doiAnh) {
                    ps.setString(i++, v.getHinhanh());
                }
                ps.setInt(i, v.getId());
                if (ps.executeUpdate() == 0) {
                    conn.rollback();
                    return false;
                }
            }
            try (PreparedStatement xoa = conn.prepareStatement("DELETE FROM videosp_sanpham WHERE videosp_id = ?")) {
                xoa.setInt(1, v.getId());
                xoa.executeUpdate();
            }
            ghiSanPham(conn, v.getId(), v.getDsSanPham());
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
        String sql = "UPDATE videosp SET dang = ?, ngaycapnhat = GETDATE() WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setBoolean(1, dang);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            loi("capNhatDang", e);
            return false;
        }
    }

    /** Xóa hẳn video (các dòng gắn sản phẩm tự xóa theo nhờ ON DELETE CASCADE). */
    public boolean xoa(int id) {
        String sql = "DELETE FROM videosp WHERE id = ?";
        try (Connection conn = dbconnect.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            loi("xoa", e);
            return false;
        }
    }

    // ======================= nội bộ =======================

    private void ghiSanPham(Connection conn, int idVideo, List<String> dsTen) throws SQLException {
        if (dsTen == null || dsTen.isEmpty()) {
            return;
        }
        Set<String> duyNhat = new LinkedHashSet<>();
        for (String t : dsTen) {
            if (t != null && !t.trim().isEmpty() && duyNhat.size() < TOI_DA_SAN_PHAM_MOI_VIDEO) {
                duyNhat.add(t.trim());
            }
        }
        try (PreparedStatement ps = conn.prepareStatement("INSERT INTO videosp_sanpham (videosp_id, tensanpham) VALUES (?, ?)")) {
            for (String t : duyNhat) {
                ps.setInt(1, idVideo);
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
                conn.setAutoCommit(true);
                conn.close();
            }
        } catch (SQLException ignore) {
            // không làm gì thêm
        }
    }
}
