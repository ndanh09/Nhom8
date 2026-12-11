package modeldao;

import connect.dbconnect;
import java.awt.geom.Rectangle2D;
import java.io.File;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.KetQuaKiemTra;
import model.MauAoChup;
import util.KiemTraBoCuc;
import util.KiemTraBoCuc.AnhLogo;
import util.KiemTraBoCuc.DauVao;

/**
 * KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN - truy vấn dữ liệu (luồng Quản lý sản phẩm, QUANLY).
 *
 * Nguồn kiểm tra (KẾT QUẢ LUÔN TÍNH LẠI TỪ DỮ LIỆU HIỆN TẠI, không đọc kết quả cũ):
 *  - THIETKE : bảng thietkemauao (thiết kế màu áo khách đã lưu) - logo, họa tiết.
 *  - DONHANG : dòng đơn trangthai còn đang xử lý (tinhtrang 0 / 1) có áo thiết kế (motamau) và / hoặc in tên-số chưa in xong.
 *
 * Bảng kiemtrabocuc (migration_kiemtra_bocuc.sql) CHỈ là NHẬT KÝ XỬ LÝ của QLSP (cho phép / từ chối / mở lại), mỗi lần xử lý là 1 dòng
 * mới; trạng thái hiện tại của 1 nguồn = dòng mới nhất, và chỉ còn hiệu lực khi dấu vân tay nội dung (dauvan) vẫn khớp.
 * Chưa chạy migration thì trang vẫn xem được kết quả kiểm tra, chỉ không ghi được xử lý (coBang() = false).
 */
public class KiemTraBoCucDAO {

    public static final int TOI_DA = 500;

    /** 1 dòng nhật ký xử lý. */
    public static class NhatKy {

        public int makiemtra;
        public String loainguon;
        public int manguon;
        public int mucdo;
        public int soloi;
        public int socanhbao;
        public String tomtat;
        public int xuly;
        public String ghichuxuly;
        public String nguoixuly;
        public String ngay;

        public int getMakiemtra() { return makiemtra; }
        public String getLoainguon() { return loainguon; }
        public int getManguon() { return manguon; }
        public int getMucdo() { return mucdo; }
        public int getSoloi() { return soloi; }
        public int getSocanhbao() { return socanhbao; }
        public String getTomtat() { return tomtat; }
        public int getXuly() { return xuly; }
        public String getGhichuxuly() { return ghichuxuly; }
        public String getNguoixuly() { return nguoixuly; }
        public String getNgay() { return ngay; }

        public String getTenXuLy() {
            switch (xuly) {
                case KetQuaKiemTra.XL_CHO_PHEP:
                    return "Cho phép in";
                case KetQuaKiemTra.XL_TU_CHOI:
                    return "Từ chối";
                default:
                    return "Mở lại";
            }
        }
    }

    private static class XuLy {

        int xuly;
        String ghichu;
        String nguoi;
        String ngay;
        String dauvan;
    }

    // ==================================================================
    // BẢNG NHẬT KÝ
    // ==================================================================
    public boolean coBang() {
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement("SELECT OBJECT_ID('dbo.kiemtrabocuc', 'U')");
                ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getObject(1) != null;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Xử lý mới nhất của từng nguồn (chỉ lấy những nguồn đang ở trạng thái đã xử lý). Khóa = loainguon + "-" + manguon. */
    private Map<String, XuLy> layXuLy() {
        Map<String, XuLy> kq = new HashMap<>();
        String sql = "SELECT x.loainguon, x.manguon, x.xuly, x.ghichuxuly, x.nguoixuly, x.dauvan, "
                + "CONVERT(VARCHAR(10), x.ngayxuly, 103) + ' ' + CONVERT(VARCHAR(5), x.ngayxuly, 108) AS ngay "
                + "FROM (SELECT k.*, ROW_NUMBER() OVER (PARTITION BY k.loainguon, k.manguon ORDER BY k.makiemtra DESC) AS rn "
                + "FROM dbo.kiemtrabocuc k) x WHERE x.rn = 1 AND x.xuly <> 0";
        try (Connection con = dbconnect.getConnection();
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                XuLy x = new XuLy();
                x.xuly = rs.getInt("xuly");
                x.ghichu = rs.getString("ghichuxuly");
                x.nguoi = rs.getString("nguoixuly");
                x.ngay = rs.getString("ngay");
                x.dauvan = rs.getString("dauvan");
                kq.put(rs.getString("loainguon") + "-" + rs.getInt("manguon"), x);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return kq;
    }

    /** Ghi 1 dòng nhật ký xử lý (xuly: XL_CHO_PHEP / XL_TU_CHOI / XL_CHUA = mở lại). */
    public boolean ghiXuLy(KetQuaKiemTra kq, int xuly, String ghichu, String nguoi) {
        if (ghichu != null) {
            ghichu = ghichu.trim();
            if (ghichu.length() > 255) {
                ghichu = ghichu.substring(0, 255);
            }
            if (ghichu.isEmpty()) {
                ghichu = null;
            }
        }
        if (nguoi != null && nguoi.length() > 100) {
            nguoi = nguoi.substring(0, 100);
        }
        String sql = "INSERT INTO dbo.kiemtrabocuc (loainguon, manguon, mucdo, soloi, socanhbao, tomtat, chitiet, dauvan, xuly, ghichuxuly, nguoixuly) "
                + "VALUES (?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, kq.getLoainguon());
            ps.setInt(2, kq.getManguon());
            ps.setInt(3, kq.getMucDo());
            ps.setInt(4, kq.getSoLoi());
            ps.setInt(5, kq.getSoCanhBao());
            ps.setString(6, kq.getTomTat());
            ps.setString(7, kq.getChiTietLuu());
            ps.setString(8, kq.getDauvan());
            ps.setInt(9, xuly);
            ps.setString(10, ghichu);
            ps.setString(11, nguoi);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<NhatKy> layNhatKy(int top) {
        List<NhatKy> ds = new ArrayList<>();
        String sql = "SELECT TOP (?) makiemtra, loainguon, manguon, mucdo, soloi, socanhbao, tomtat, xuly, ghichuxuly, nguoixuly, "
                + "CONVERT(VARCHAR(10), ngayxuly, 103) + ' ' + CONVERT(VARCHAR(5), ngayxuly, 108) AS ngay "
                + "FROM dbo.kiemtrabocuc ORDER BY makiemtra DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, top);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    NhatKy n = new NhatKy();
                    n.makiemtra = rs.getInt("makiemtra");
                    n.loainguon = rs.getString("loainguon");
                    n.manguon = rs.getInt("manguon");
                    n.mucdo = rs.getInt("mucdo");
                    n.soloi = rs.getInt("soloi");
                    n.socanhbao = rs.getInt("socanhbao");
                    n.tomtat = rs.getString("tomtat");
                    n.xuly = rs.getInt("xuly");
                    n.ghichuxuly = rs.getString("ghichuxuly");
                    n.nguoixuly = rs.getString("nguoixuly");
                    n.ngay = rs.getString("ngay");
                    ds.add(n);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    // ==================================================================
    // QUÉT
    // ==================================================================
    /**
     * Kiểm tra mọi nguồn rồi sắp xếp: lỗi chưa xử lý -> cảnh báo chưa xử lý -> đã xử lý -> hợp lệ.
     *
     * @param thuMucTinh thư mục ảnh tĩnh của web (getRealPath("/image")), có thể null
     */
    public List<KetQuaKiemTra> quet(File thuMucTinh, boolean coBang) {
        Map<String, AnhLogo> cacheAnh = new HashMap<>();
        List<KetQuaKiemTra> ds = new ArrayList<>(layDonHang(0, thuMucTinh, cacheAnh));
        ds.addAll(layThietKe(0, thuMucTinh, cacheAnh));
        if (coBang) {
            ganXuLy(ds);
        }
        ds.sort(Comparator.comparingInt(KiemTraBoCucDAO::thuTu));
        return ds;
    }

    /** Kiểm tra lại đúng 1 nguồn (dùng khi QLSP bấm xử lý: server không tin kết quả hiển thị trên trình duyệt). */
    public KetQuaKiemTra kiemTraMot(String loai, int ma, File thuMucTinh, boolean coBang) {
        Map<String, AnhLogo> cacheAnh = new HashMap<>();
        List<KetQuaKiemTra> ds;
        if (KetQuaKiemTra.THIETKE.equals(loai)) {
            ds = layThietKe(ma, thuMucTinh, cacheAnh);
        } else if (KetQuaKiemTra.DONHANG.equals(loai)) {
            ds = layDonHang(ma, thuMucTinh, cacheAnh);
        } else {
            return null;
        }
        if (ds.isEmpty()) {
            return null;
        }
        if (coBang) {
            ganXuLy(ds);
        }
        return ds.get(0);
    }

    private static int thuTu(KetQuaKiemTra k) {
        if (k.getMucDo() == 0) {
            return 3;
        }
        if (k.isDaXuLy()) {
            return 2;
        }
        return k.getMucDo() >= 2 ? 0 : 1;
    }

    private void ganXuLy(List<KetQuaKiemTra> ds) {
        Map<String, XuLy> xl = layXuLy();
        for (KetQuaKiemTra k : ds) {
            XuLy x = xl.get(k.getKhoa());
            if (x == null) {
                continue;
            }
            if (x.dauvan != null && x.dauvan.equals(k.getDauvan())) {
                k.setXuly(x.xuly);
            } else {
                k.setDaDoiSauXuLy(true);     // đã xử lý nhưng nội dung đã đổi: cần xem lại từ đầu
            }
            k.setGhichuxuly(x.ghichu);
            k.setNguoixuly(x.nguoi);
            k.setNgayxuly(x.ngay);
        }
    }

    // ==================================================================
    // NGUỒN 1: THIẾT KẾ MÀU ÁO
    // ==================================================================
    private List<KetQuaKiemTra> layThietKe(int ma, File thuMucTinh, Map<String, AnhLogo> cacheAnh) {
        List<KetQuaKiemTra> ds = new ArrayList<>();
        String sql = "SELECT TOP (" + TOI_DA + ") t.mathietke, t.makhachhang, d.hoten, t.tenthietke, t.mauthan, t.mautay, t.mauco, t.maubotay, "
                + "t.mauvien, t.mauhoatiet, t.kieuhoatiet, t.logo, t.vitrilogo, t.cologo, t.trangthai, "
                + "CONVERT(VARCHAR(10), t.ngaycapnhat, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaycapnhat, 108) AS ngay "
                + "FROM thietkemauao t LEFT JOIN dangky d ON d.email = t.makhachhang "
                + (ma > 0 ? "WHERE t.mathietke = ? " : "")
                + "ORDER BY t.ngaycapnhat DESC, t.mathietke DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            if (ma > 0) {
                ps.setInt(1, ma);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    KetQuaKiemTra k = new KetQuaKiemTra();
                    k.setLoainguon(KetQuaKiemTra.THIETKE);
                    k.setManguon(rs.getInt("mathietke"));
                    k.setTieude("Thiết kế \"" + rs.getString("tenthietke") + "\"");
                    k.setMakhachhang(rs.getString("makhachhang"));
                    k.setHoten(rs.getString("hoten"));
                    k.setNgay(rs.getString("ngay"));
                    k.setThongtin("Thiết kế #" + k.getManguon());
                    int tt = rs.getInt("trangthai");
                    k.setTrangthaiNguon(tt == 1 ? "Đã duyệt" : (tt == 2 ? "Từ chối" : "Mới (chờ duyệt)"));
                    k.setChoPhepTuChoi(tt != 2);

                    DauVao in = new DauVao();
                    in.than = rs.getString("mauthan");
                    in.tay = rs.getString("mautay");
                    in.hoatiet = rs.getString("mauhoatiet");
                    in.kieu = rs.getString("kieuhoatiet");
                    in.logo = rs.getString("logo");
                    in.vitri = rs.getString("vitrilogo");
                    in.cologo = rs.getString("cologo");
                    k.setCo(rs.getString("mauco"));
                    k.setBotay(rs.getString("maubotay"));
                    k.setVien(rs.getString("mauvien"));
                    chay(k, in, thuMucTinh, cacheAnh);
                    if (tt == 2) {   // đã bị từ chối ở trang Thiết kế màu áo: coi như đã xử lý
                        k.setXuly(KetQuaKiemTra.XL_TU_CHOI);
                        k.setGhichuxuly("Thiết kế đã bị từ chối ở trang Thiết kế màu áo.");
                    }
                    ds.add(k);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    // ==================================================================
    // NGUỒN 2: DÒNG ĐƠN HÀNG ĐANG CHỜ SẢN XUẤT
    // ==================================================================
    private List<KetQuaKiemTra> layDonHang(int ma, File thuMucTinh, Map<String, AnhLogo> cacheAnh) {
        List<KetQuaKiemTra> ds = new ArrayList<>();
        String sql = "SELECT TOP (" + TOI_DA + ") t.matrangthai, ISNULL(t.madonhang, 0) AS madonhang, t.makhachhang, d.hoten, t.masanpham, "
                + "t.kichco, t.soluong, t.tenin, t.soin, t.fontin, t.mauin, ISNULL(t.trangthaiin, 0) AS trangthaiin, t.motamau, "
                + "t.trangthaimau, ISNULL(t.tinhtrang, 0) AS tinhtrang, "
                + "CONVERT(VARCHAR(10), t.ngaymua, 103) + ' ' + CONVERT(VARCHAR(5), t.ngaymua, 108) AS ngay "
                + "FROM trangthai t LEFT JOIN donhang d ON d.madonhang = t.madonhang "
                + "WHERE ISNULL(t.tinhtrang, 0) IN (0, 1) AND ISNULL(t.trangthaimau, 1) <> 2 "
                + "AND (t.motamau IS NOT NULL OR ((t.tenin IS NOT NULL OR t.soin IS NOT NULL) AND ISNULL(t.trangthaiin, 0) <> 2)) "
                + (ma > 0 ? "AND t.matrangthai = ? " : "")
                + "ORDER BY t.ngaymua DESC, t.matrangthai DESC";
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            if (ma > 0) {
                ps.setInt(1, ma);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    KetQuaKiemTra k = new KetQuaKiemTra();
                    k.setLoainguon(KetQuaKiemTra.DONHANG);
                    k.setManguon(rs.getInt("matrangthai"));
                    k.setMakhachhang(rs.getString("makhachhang"));
                    k.setHoten(rs.getString("hoten"));
                    k.setNgay(rs.getString("ngay"));
                    int maDon = rs.getInt("madonhang");
                    k.setThongtin((maDon > 0 ? "Đơn #" + maDon + " · " : "") + "dòng #" + k.getManguon() + " · size "
                            + (rs.getString("kichco") == null ? "-" : rs.getString("kichco")) + " · SL " + rs.getInt("soluong"));
                    int tkm = rs.getInt("trangthaimau");
                    boolean tkmNull = rs.wasNull();
                    int tinhtrang = rs.getInt("tinhtrang");
                    int tin = rs.getInt("trangthaiin");

                    MauAoChup m = MauAoChup.doc(rs.getString("motamau"));
                    k.setTieude(m != null ? "Áo thiết kế \"" + m.getTen() + "\"" : "Áo in tên / số (" + rs.getString("masanpham") + ")");
                    if (!tkmNull && tkm == 0) {
                        k.setTrangthaiNguon("Chờ QLSP duyệt thiết kế");
                    } else if (tin == 1) {
                        k.setTrangthaiNguon("Đang in");
                    } else {
                        k.setTrangthaiNguon(tinhtrang == 0 ? "Chờ xác nhận" : "Đang xử lý");
                    }
                    // Chỉ từ chối được đúng như luồng duyệt hiện có (ThietKeMauAoDAO.tuChoiDon): đơn áo thiết kế còn chờ duyệt
                    k.setChoPhepTuChoi(!tkmNull && tkm == 0 && tinhtrang == 0);

                    DauVao in = new DauVao();
                    if (m != null) {
                        in.than = m.getThan();
                        in.tay = m.getTay();
                        in.hoatiet = m.getHoatiet();
                        in.kieu = m.getKieu();
                        in.logo = m.getLogo();
                        in.vitri = m.getVitri();
                        in.cologo = m.getCologo();
                        k.setCo(m.getCo());
                        k.setBotay(m.getBotay());
                        k.setVien(m.getVien());
                    }
                    in.tenin = rs.getString("tenin");
                    in.soin = rs.getString("soin");
                    in.fontin = rs.getString("fontin");
                    in.mauin = rs.getString("mauin");
                    chay(k, in, thuMucTinh, cacheAnh);
                    ds.add(k);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ds;
    }

    // ==================================================================
    // CHẠY KIỂM TRA CHO 1 NGUỒN
    // ==================================================================
    private void chay(KetQuaKiemTra k, DauVao in, File thuMucTinh, Map<String, AnhLogo> cacheAnh) {
        AnhLogo anh = null;
        if (in.coLogo()) {
            String ten = in.logo.trim();
            anh = cacheAnh.get(ten);
            if (anh == null) {
                anh = KiemTraBoCuc.docAnhLogo(ten, thuMucTinh);
                cacheAnh.put(ten, anh);
            }
        }
        k.getLoi().addAll(KiemTraBoCuc.kiemTra(in, anh));
        k.setDauvan(KiemTraBoCuc.dauVan(in));

        k.setThan(in.than);
        k.setTay(in.tay);
        k.setHoatiet(in.hoatiet);
        k.setKieu(in.kieu);
        k.setLogo(in.coLogo() ? in.logo.trim() : null);
        k.setVitri(in.vitri);
        k.setCologo(in.cologo);
        k.setTenin(in.tenin);
        k.setSoin(in.soin);
        k.setFontin(in.fontin);
        k.setMauin(in.mauin);
        if (in.coLogo()) {
            Rectangle2D.Double r = KiemTraBoCuc.khungLogoXemTruoc(in, anh);
            k.setKhungLogo(r.x, r.y, r.width, r.height);
            k.setVungInPath(KiemTraBoCuc.vungInPath(in.vitri));
        }
        k.setDoRongTenCm(KiemTraBoCuc.doRongTenCm(in));
        k.setDoRongSoCm(KiemTraBoCuc.doRongSoCm(in));
    }
}
