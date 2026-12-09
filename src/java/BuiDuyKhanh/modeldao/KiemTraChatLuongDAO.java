package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.KiemTraChatLuong;

/**
 * Truy vấn bảng "kiemtra_chatluong" (xem migration_chatluong_daura.sql) kết hợp với donhang + trangthai.
 *
 * Đơn đủ điều kiện kiểm tra = đơn còn ít nhất 1 dòng sản phẩm chưa hủy (trangthai.tinhtrang <> 3).
 * Số lượng / tổng tiền chỉ tính các dòng chưa hủy.
 */
public class KiemTraChatLuongDAO {

    public static final String[] HUONG_XU_LY = {
        "Đổi sản phẩm khác",
        "Bổ sung hàng thiếu",
        "Đóng gói lại",
        "Hoàn kho và hủy đơn",
        "Khác"
    };

    /** Bộ lọc kết quả ở trang admin. */
    public static final String LOC_CHUA = "chua";
    public static final String LOC_DAT = "dat";
    public static final String LOC_KHONG_DAT = "khongdat";
    public static final String LOC_CHUA_XU_LY = "chuaxuly";

    public static boolean huongXuLyHopLe(String s) {
        if (s == null) {
            return false;
        }
        for (String h : HUONG_XU_LY) {
            if (h.equals(s)) {
                return true;
            }
        }
        return false;
    }

    /** Đã chạy migration_chatluong_daura.sql chưa. */
    public boolean daChayMigration() {
        String sql = "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'kiemtra_chatluong'";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) >= 1;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private static final String SELECT_DON
            = "SELECT d.madonhang, d.hoten, d.sodienthoai, d.tinhthanh, d.ngaydat, "
            + "COUNT(*) AS sodong, "
            + "ISNULL(SUM(t.soluong), 0) AS tongsoluong, "
            + "ISNULL(SUM(CAST(t.giaban AS BIGINT) * t.soluong), 0) AS tongtien, "
            + "CASE WHEN SUM(CASE WHEN t.tinhtrang = 0 THEN 1 ELSE 0 END) > 0 THEN N'Chờ xác nhận' "
            + "     WHEN SUM(CASE WHEN t.tinhtrang = 5 THEN 1 ELSE 0 END) > 0 THEN N'Đã xác nhận' "
            + "     WHEN SUM(CASE WHEN t.tinhtrang = 1 THEN 1 ELSE 0 END) > 0 THEN N'Đang giao' "
            + "     WHEN SUM(CASE WHEN t.tinhtrang = 4 THEN 1 ELSE 0 END) > 0 THEN N'Đã giao' "
            + "     ELSE N'Đã nhận' END AS tinhtrangdon, "
            + "k.makiemtra, k.ketqua, k.dungmau, k.dungsize, k.dusoluong, k.ngoaiquantot, k.temphukien, k.donggoitot, "
            + "k.ghichu, k.nguoikiemtra, k.ngaykiemtra, k.solankiemtra, k.huongxuly, k.trangthaixuly, k.ngayxuly "
            + "FROM donhang d "
            + "JOIN trangthai t ON t.madonhang = d.madonhang AND t.tinhtrang <> 3 "
            + "LEFT JOIN kiemtra_chatluong k ON k.madonhang = d.madonhang ";

    private static final String GROUP_DON
            = "GROUP BY d.madonhang, d.hoten, d.sodienthoai, d.tinhthanh, d.ngaydat, "
            + "k.makiemtra, k.ketqua, k.dungmau, k.dungsize, k.dusoluong, k.ngoaiquantot, k.temphukien, k.donggoitot, "
            + "k.ghichu, k.nguoikiemtra, k.ngaykiemtra, k.solankiemtra, k.huongxuly, k.trangthaixuly, k.ngayxuly ";

    private KiemTraChatLuong anhXa(ResultSet rs) throws SQLException {
        KiemTraChatLuong k = new KiemTraChatLuong();
        k.setMadonhang(rs.getInt("madonhang"));
        k.setHoten(rs.getString("hoten"));
        k.setSodienthoai(rs.getString("sodienthoai"));
        k.setTinhthanh(rs.getString("tinhthanh"));
        k.setNgaydat(rs.getTimestamp("ngaydat"));
        k.setSodong(rs.getInt("sodong"));
        k.setTongsoluong(rs.getInt("tongsoluong"));
        k.setTongtien(rs.getLong("tongtien"));
        k.setTinhtrangdon(rs.getString("tinhtrangdon"));

        int ma = rs.getInt("makiemtra");
        if (!rs.wasNull()) {
            k.setMakiemtra(ma);
            k.setKetqua(rs.getString("ketqua"));
            k.setDungmau(rs.getBoolean("dungmau"));
            k.setDungsize(rs.getBoolean("dungsize"));
            k.setDusoluong(rs.getBoolean("dusoluong"));
            k.setNgoaiquantot(rs.getBoolean("ngoaiquantot"));
            k.setTemphukien(rs.getBoolean("temphukien"));
            k.setDonggoitot(rs.getBoolean("donggoitot"));
            k.setGhichu(rs.getString("ghichu"));
            k.setNguoikiemtra(rs.getString("nguoikiemtra"));
            k.setNgaykiemtra(rs.getTimestamp("ngaykiemtra"));
            k.setSolankiemtra(rs.getInt("solankiemtra"));
            k.setHuongxuly(rs.getString("huongxuly"));
            k.setTrangthaixuly(rs.getString("trangthaixuly"));
            k.setNgayxuly(rs.getTimestamp("ngayxuly"));
        }
        return k;
    }

    /**
     * Danh sách đơn cho trang admin (mới nhất trước, tối đa 500 đơn).
     *
     * @param loc "", chua, dat, khongdat, chuaxuly
     * @param keyword mã đơn / tên khách / số điện thoại (có thể null)
     */
    public List<KiemTraChatLuong> getDanhSach(String loc, String keyword) {
        StringBuilder where = new StringBuilder("WHERE 1 = 1 ");
        if (LOC_CHUA.equals(loc)) {
            where.append("AND k.makiemtra IS NULL ");
        } else if (LOC_DAT.equals(loc)) {
            where.append("AND k.ketqua = N'Đạt' ");
        } else if (LOC_KHONG_DAT.equals(loc)) {
            where.append("AND k.ketqua = N'Không đạt' ");
        } else if (LOC_CHUA_XU_LY.equals(loc)) {
            where.append("AND k.ketqua = N'Không đạt' AND k.trangthaixuly = N'Chưa xử lý' ");
        }
        boolean coTuKhoa = keyword != null && !keyword.trim().isEmpty();
        if (coTuKhoa) {
            where.append("AND (CAST(d.madonhang AS NVARCHAR(20)) LIKE ? OR d.hoten LIKE ? OR d.sodienthoai LIKE ?) ");
        }
        String sql = "SELECT TOP (500) * FROM (" + SELECT_DON + where + GROUP_DON + ") x ORDER BY x.madonhang DESC";

        List<KiemTraChatLuong> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            if (coTuKhoa) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(1, kw);
                ps.setString(2, kw);
                ps.setString(3, kw);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ds.add(anhXa(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** 1 đơn (kèm phiếu nếu đã kiểm tra). null nếu không có đơn hoặc đơn đã hủy hết. */
    public KiemTraChatLuong getTheoDon(int madonhang) {
        String sql = SELECT_DON + "WHERE d.madonhang = ? " + GROUP_DON;
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, madonhang);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return anhXa(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Thống kê toàn bộ đơn đủ điều kiện kiểm tra. Các khóa: tong, chua, dat, khongdat, chuaxuly,
     * loi_mau, loi_size, loi_soluong, loi_ngoaiquan, loi_tem, loi_donggoi.
     */
    public Map<String, Integer> thongKe() {
        Map<String, Integer> m = new LinkedHashMap<>();
        String[] khoa = {"tong", "chua", "dat", "khongdat", "chuaxuly",
            "loi_mau", "loi_size", "loi_soluong", "loi_ngoaiquan", "loi_tem", "loi_donggoi"};
        for (String k : khoa) {
            m.put(k, 0);
        }
        String sql = "SELECT COUNT(*) AS tong, "
                + "ISNULL(SUM(CASE WHEN k.makiemtra IS NULL THEN 1 ELSE 0 END), 0) AS chua, "
                + "ISNULL(SUM(CASE WHEN k.ketqua = N'Đạt' THEN 1 ELSE 0 END), 0) AS dat, "
                + "ISNULL(SUM(CASE WHEN k.ketqua = N'Không đạt' THEN 1 ELSE 0 END), 0) AS khongdat, "
                + "ISNULL(SUM(CASE WHEN k.ketqua = N'Không đạt' AND k.trangthaixuly = N'Chưa xử lý' THEN 1 ELSE 0 END), 0) AS chuaxuly, "
                + "ISNULL(SUM(CASE WHEN k.dungmau = 0 THEN 1 ELSE 0 END), 0) AS loi_mau, "
                + "ISNULL(SUM(CASE WHEN k.dungsize = 0 THEN 1 ELSE 0 END), 0) AS loi_size, "
                + "ISNULL(SUM(CASE WHEN k.dusoluong = 0 THEN 1 ELSE 0 END), 0) AS loi_soluong, "
                + "ISNULL(SUM(CASE WHEN k.ngoaiquantot = 0 THEN 1 ELSE 0 END), 0) AS loi_ngoaiquan, "
                + "ISNULL(SUM(CASE WHEN k.temphukien = 0 THEN 1 ELSE 0 END), 0) AS loi_tem, "
                + "ISNULL(SUM(CASE WHEN k.donggoitot = 0 THEN 1 ELSE 0 END), 0) AS loi_donggoi "
                + "FROM (SELECT DISTINCT t.madonhang FROM trangthai t "
                + "      WHERE t.tinhtrang <> 3 AND t.madonhang IS NOT NULL) x "
                + "JOIN donhang d ON d.madonhang = x.madonhang "
                + "LEFT JOIN kiemtra_chatluong k ON k.madonhang = d.madonhang";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (String k : khoa) {
                    m.put(k, rs.getInt(k));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return m;
    }

    /**
     * Lưu phiếu kiểm tra của 1 đơn: chưa có phiếu thì thêm mới, đã có thì ghi đè (kiểm tra lại) và
     * tăng solankiemtra. Kết quả "Không đạt" luôn quay về trạng thái "Chưa xử lý".
     */
    public boolean luu(KiemTraChatLuong k) {
        boolean dat = KiemTraChatLuong.DAT.equals(k.getKetqua());
        String huong = dat ? null : k.getHuongxuly();
        String ttXuLy = dat ? null : KiemTraChatLuong.CHUA_XU_LY;

        String sqlUpd = "UPDATE kiemtra_chatluong SET ketqua = ?, dungmau = ?, dungsize = ?, dusoluong = ?, "
                + "ngoaiquantot = ?, temphukien = ?, donggoitot = ?, ghichu = ?, nguoikiemtra = ?, "
                + "ngaykiemtra = GETDATE(), solankiemtra = solankiemtra + 1, "
                + "huongxuly = ?, trangthaixuly = ?, ngayxuly = NULL WHERE madonhang = ?";
        String sqlIns = "INSERT INTO kiemtra_chatluong (madonhang, ketqua, dungmau, dungsize, dusoluong, "
                + "ngoaiquantot, temphukien, donggoitot, ghichu, nguoikiemtra, huongxuly, trangthaixuly) "
                + "VALUES (?,?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(sqlUpd)) {
                int i = 1;
                ps.setString(i++, k.getKetqua());
                ps.setBoolean(i++, k.isDungmau());
                ps.setBoolean(i++, k.isDungsize());
                ps.setBoolean(i++, k.isDusoluong());
                ps.setBoolean(i++, k.isNgoaiquantot());
                ps.setBoolean(i++, k.isTemphukien());
                ps.setBoolean(i++, k.isDonggoitot());
                ps.setString(i++, k.getGhichu());
                ps.setString(i++, k.getNguoikiemtra());
                ps.setString(i++, huong);
                ps.setString(i++, ttXuLy);
                ps.setInt(i, k.getMadonhang());
                if (ps.executeUpdate() > 0) {
                    return true;
                }
            }
            try (PreparedStatement ps = con.prepareStatement(sqlIns)) {
                int i = 1;
                ps.setInt(i++, k.getMadonhang());
                ps.setString(i++, k.getKetqua());
                ps.setBoolean(i++, k.isDungmau());
                ps.setBoolean(i++, k.isDungsize());
                ps.setBoolean(i++, k.isDusoluong());
                ps.setBoolean(i++, k.isNgoaiquantot());
                ps.setBoolean(i++, k.isTemphukien());
                ps.setBoolean(i++, k.isDonggoitot());
                ps.setString(i++, k.getGhichu());
                ps.setString(i++, k.getNguoikiemtra());
                ps.setString(i++, huong);
                ps.setString(i, ttXuLy);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /** Đánh dấu đã xử lý xong lỗi (chỉ phiếu "Không đạt" đang "Chưa xử lý"). */
    public boolean danhDauDaXuLy(int makiemtra) {
        String sql = "UPDATE kiemtra_chatluong SET trangthaixuly = N'Đã xử lý', ngayxuly = GETDATE() "
                + "WHERE makiemtra = ? AND ketqua = N'Không đạt' AND trangthaixuly = N'Chưa xử lý'";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, makiemtra);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean xoa(int makiemtra) {
        String sql = "DELETE FROM kiemtra_chatluong WHERE makiemtra = ?";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, makiemtra);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
