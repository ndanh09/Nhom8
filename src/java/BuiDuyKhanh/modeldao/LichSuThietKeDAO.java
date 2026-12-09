package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.LichSuDonThietKe;
import model.LichSuThietKe;

/**
 * CHỈ ĐỌC: danh sách thiết kế màu áo khách đã lưu (thietkemauao) và lịch sử các lần đặt mua áo thiết kế (trangthai).
 * Không có thao tác sửa / xóa / duyệt (duyệt đơn nằm ở trang Thiết kế màu áo của luồng Quản lý sản phẩm).
 */
public class LichSuThietKeDAO {

    private static final int TOI_DA = 300;

    private static final String NGAY(String cot, String alias) {
        return "CONVERT(VARCHAR(10), " + cot + ", 103) + ' ' + CONVERT(VARCHAR(5), " + cot + ", 108) AS " + alias;
    }

    /**
     * @param loc "0" mới / "1" đã duyệt / "2" từ chối; null hoặc "all" = tất cả
     * @param q   tìm theo mã, tên thiết kế, email / họ tên khách, mã HEX
     */
    public ArrayList<LichSuThietKe> layThietKeDaLuu(String loc, String q) {
        ArrayList<LichSuThietKe> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT TOP " + TOI_DA
                + " t.mathietke, t.makhachhang, d.hoten, t.tenthietke, t.mauthan, t.mautay, t.mauco, t.maubotay, t.mauvien, "
                + "t.mauhoatiet, t.kieuhoatiet, t.logo, t.vitrilogo, t.cologo, t.ghichu, t.trangthai, t.ghichuadmin, "
                + NGAY("t.ngaytao", "ngaytao_text") + ", " + NGAY("t.ngaycapnhat", "ngaycapnhat_text") + ", "
                + "(SELECT COUNT(*) FROM trangthai x WHERE x.matkmau = t.mathietke AND x.motamau IS NOT NULL) AS solandat "
                + "FROM thietkemauao t LEFT JOIN dangky d ON d.email = t.makhachhang WHERE 1 = 1");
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
        sql.append(" ORDER BY t.ngaycapnhat DESC, t.mathietke DESC");
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            dat(ps, tham);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LichSuThietKe t = new LichSuThietKe();
                    t.setMathietke(rs.getInt("mathietke"));
                    t.setMakhachhang(rs.getString("makhachhang"));
                    t.setHoten(rs.getString("hoten"));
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
                    t.setSoLanDat(rs.getInt("solandat"));
                    ds.add(t);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /**
     * Lịch sử các lần đặt mua áo thiết kế.
     *
     * @param dh "cho" chờ duyệt / "duyet" đã duyệt / "tuchoi" bị từ chối; null hoặc "all" = tất cả
     * @param q  tìm theo mã đơn, tên thiết kế, email / họ tên khách
     */
    public ArrayList<LichSuDonThietKe> layLichSuDon(String dh, String q) {
        return layLichSuDon(dh, q, null);
    }

    /** Như trên nhưng chỉ lấy các lần đặt của 1 khách (email) - dùng cho trang Thiết kế màu áo của khách. email null = tất cả. */
    public ArrayList<LichSuDonThietKe> layLichSuDon(String dh, String q, String email) {
        ArrayList<LichSuDonThietKe> ds = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT TOP " + TOI_DA
                + " t.matrangthai, ISNULL(t.madonhang, 0) AS madonhang, t.makhachhang, d.hoten, ISNULL(t.matkmau, 0) AS matkmau, tk.tenthietke, "
                + "t.masanpham, t.kichco, t.soluong, t.giaban, ISNULL(t.phimau, 0) AS phimau, t.motamau, ISNULL(t.tinhtrang, 0) AS tinhtrang, "
                + "t.trangthaimau, t.ghichumau, " + NGAY("t.ngaymua", "ngaymua_text") + ", " + NGAY("t.ngayduyetmau", "ngayduyet_text") + " "
                + "FROM trangthai t LEFT JOIN donhang d ON d.madonhang = t.madonhang "
                + "LEFT JOIN thietkemauao tk ON tk.mathietke = t.matkmau "
                + "WHERE t.motamau IS NOT NULL AND t.trangthaimau IS NOT NULL");
        List<Object> tham = new ArrayList<>();
        if ("cho".equals(dh)) {
            sql.append(" AND t.trangthaimau = 0");
        } else if ("duyet".equals(dh)) {
            sql.append(" AND t.trangthaimau = 1");
        } else if ("tuchoi".equals(dh)) {
            sql.append(" AND t.trangthaimau = 2");
        }
        if (email != null) {
            sql.append(" AND t.makhachhang = ?");
            tham.add(email);
        }
        if (q != null && !q.trim().isEmpty()) {
            sql.append(" AND (CAST(t.madonhang AS VARCHAR(20)) LIKE ? OR tk.tenthietke LIKE ? OR t.makhachhang LIKE ? OR d.hoten LIKE ?)");
            String like = "%" + q.trim() + "%";
            for (int i = 0; i < 4; i++) {
                tham.add(like);
            }
        }
        sql.append(" ORDER BY t.ngaymua DESC, t.matrangthai DESC");
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            dat(ps, tham);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    LichSuDonThietKe m = new LichSuDonThietKe();
                    m.setMatrangthai(rs.getInt("matrangthai"));
                    m.setMadonhang(rs.getInt("madonhang"));
                    m.setMakhachhang(rs.getString("makhachhang"));
                    m.setHoten(rs.getString("hoten"));
                    m.setMatkmau(rs.getInt("matkmau"));
                    m.setTenthietke(rs.getString("tenthietke"));
                    m.setMasanpham(rs.getString("masanpham"));
                    m.setKichco(rs.getString("kichco"));
                    m.setSoluong(rs.getInt("soluong"));
                    m.setGiaban(rs.getInt("giaban"));
                    m.setPhimau(rs.getInt("phimau"));
                    m.setMotamau(rs.getString("motamau"));
                    m.setTinhtrang(rs.getInt("tinhtrang"));
                    m.setTrangthaimau(rs.getInt("trangthaimau"));
                    m.setGhichumau(rs.getString("ghichumau"));
                    m.setNgaymua(rs.getString("ngaymua_text"));
                    m.setNgayduyet(rs.getString("ngayduyet_text"));
                    ds.add(m);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    /** @return {tổng thiết kế đã lưu, tổng lần đặt mua, số lần đặt đã nhận hàng, tiền đã thu từ áo thiết kế (đã nhận)} */
    public long[] thongKe() {
        long[] kq = new long[4];
        try (Connection con = dbconnect.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement("SELECT COUNT(*) FROM thietkemauao"); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq[0] = rs.getLong(1);
                }
            }
            String sql = "SELECT COUNT(*), ISNULL(SUM(CASE WHEN ISNULL(tinhtrang, 0) = 2 THEN 1 ELSE 0 END), 0), "
                    + "ISNULL(SUM(CASE WHEN ISNULL(tinhtrang, 0) = 2 THEN CAST(giaban AS BIGINT) * soluong ELSE 0 END), 0) "
                    + "FROM trangthai WHERE motamau IS NOT NULL AND trangthaimau IS NOT NULL";
            try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq[1] = rs.getLong(1);
                    kq[2] = rs.getLong(2);
                    kq[3] = rs.getLong(3);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    private static void dat(PreparedStatement ps, List<Object> tham) throws java.sql.SQLException {
        for (int i = 0; i < tham.size(); i++) {
            Object o = tham.get(i);
            if (o instanceof Integer) {
                ps.setInt(i + 1, (Integer) o);
            } else {
                ps.setString(i + 1, (String) o);
            }
        }
    }
}
