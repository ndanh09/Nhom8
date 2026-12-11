package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.BaoCaoFontIn;
import model.BaoCaoFontInKetQua;
import model.KieuIn;

/**
 * BÁO CÁO FONT CHỮ & MẪU IN (luồng ADMIN - In áo theo yêu cầu).
 *
 * NGUỒN DỮ LIỆU: chỉ bảng trangthai (các dòng đơn hàng THẬT khách đã đặt). Không có số liệu mẫu / ước tính.
 * Dòng in = dòng đơn có tenin hoặc soin khác NULL (cùng điều kiện với InAnDAO / trang "In áo theo yêu cầu").
 * Font / màu / tên kiểu in lấy từ bản chụp lưu NGAY LÚC ĐẶT (trangthai.fontin, mauin, tenkieuin) nên admin
 * có sửa hay ẩn kiểu in sau này thì số liệu đơn cũ vẫn đúng.
 *
 * Quy ước trạng thái dòng đơn (trangthai.tinhtrang), giống BaoCaoMauDAO / DoanhThuDAO:
 *   0 chờ xác nhận | 1 đang giao | 4 đã giao, chờ khách xác nhận | 2 ĐÃ NHẬN (hoàn tất) | 3 hủy / hoàn trả
 *
 *   - Số áo đặt in      : mọi dòng in trừ tinhtrang = 3
 *   - Số áo đã bán      : chỉ tinhtrang = 2
 *   - Doanh thu         : chỉ tinhtrang = 2, SUM(soluong * giaban)   (giaban đã gồm phí in)
 *   - Doanh thu phí in  : chỉ tinhtrang = 2, SUM(soluong * phiin)
 *   - Số áo hủy         : tinhtrang = 3, chỉ để đối chiếu, không vào xếp hạng
 *
 * Việc đọc DB (docDuLieu) và việc gộp / xếp hạng (tongHop) tách riêng; tongHop là hàm thuần túy nên kiểm thử được.
 * Lỗi SQL được NÉM RA (không nuốt) để trang báo lỗi rõ ràng thay vì hiện báo cáo rỗng sai sự thật.
 */
public class BaoCaoFontInDAO {

    public static final String SAP_XEP_SO_LUONG = "soluong";
    public static final String SAP_XEP_DA_BAN = "daban";
    public static final String SAP_XEP_DOANH_THU = "doanhthu";

    private static final String KHONG_GHI_FONT = "Không ghi font";
    private static final String KHONG_GHI_KIEU = "(Không ghi kiểu in)";

    /** Một dòng dữ liệu đã gộp theo (mẫu áo, font, kiểu in, màu) đọc từ DB. */
    public static class DongIn {
        public String magoc;
        public String tenSanPham;
        public String hinhanh;
        public String fontin = "";
        public String tenkieuin = "";
        public String mauin = "";
        public int soAoDat;
        public int soAoDaBan;
        public int soAoHuy;
        public long doanhThu;
        public long doanhThuPhiIn;
    }

    /** Chuẩn hóa tham số sắp xếp từ request (giá trị lạ -> theo số lượng đặt in). */
    public static String chuanHoaSapXep(String s) {
        if (SAP_XEP_DA_BAN.equals(s) || SAP_XEP_DOANH_THU.equals(s)) {
            return s;
        }
        return SAP_XEP_SO_LUONG;
    }

    /**
     * @param tuNgay  lọc từ ngày (null = không giới hạn), theo NGÀY MUA của dòng đơn
     * @param denNgay lọc đến hết ngày này (null = không giới hạn)
     * @param sapXep  SAP_XEP_SO_LUONG | SAP_XEP_DA_BAN | SAP_XEP_DOANH_THU
     * @throws SQLException khi không đọc được dữ liệu (chưa chạy migration_inan.sql, mất kết nối ...)
     */
    public BaoCaoFontInKetQua layBaoCao(LocalDate tuNgay, LocalDate denNgay, String sapXep) throws SQLException {
        return tongHop(docDuLieu(tuNgay, denNgay), sapXep);
    }

    // ------------------------------------------------------------------
    // ĐỌC DB
    // ------------------------------------------------------------------
    public List<DongIn> docDuLieu(LocalDate tuNgay, LocalDate denNgay) throws SQLException {
        final String maGoc = "COALESCE(NULLIF(LTRIM(RTRIM(nb.magoc)), ''), t.masanpham)";
        final String font = "ISNULL(LOWER(LTRIM(RTRIM(t.fontin))), '')";
        final String kieu = "ISNULL(LTRIM(RTRIM(t.tenkieuin)), '')";
        final String mau = "ISNULL(UPPER(LTRIM(RTRIM(t.mauin))), '')";

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT ").append(maGoc).append(" AS magoc, ")
                .append("MAX(COALESCE(nb.tensanpham, nd.tensanpham, t.masanpham)) AS ten, ")
                .append("MAX(COALESCE(nb.hinhanh, nd.hinhanh)) AS hinh, ")
                .append(font).append(" AS fontin, ")
                .append(kieu).append(" AS tenkieuin, ")
                .append(mau).append(" AS mauin, ")
                .append("SUM(CASE WHEN ISNULL(t.tinhtrang, 0) <> 3 THEN t.soluong ELSE 0 END) AS sl_dat, ")
                .append("SUM(CASE WHEN t.tinhtrang = 2 THEN t.soluong ELSE 0 END) AS sl_ban, ")
                .append("SUM(CASE WHEN t.tinhtrang = 3 THEN t.soluong ELSE 0 END) AS sl_huy, ")
                .append("SUM(CASE WHEN t.tinhtrang = 2 THEN CAST(t.soluong AS BIGINT) * t.giaban ELSE 0 END) AS doanhthu, ")
                .append("SUM(CASE WHEN t.tinhtrang = 2 THEN CAST(t.soluong AS BIGINT) * ISNULL(t.phiin, 0) ELSE 0 END) AS phiin ")
                .append("FROM trangthai t ")
                .append("LEFT JOIN nguoiban nb ON nb.masanpham = t.masanpham ")
                .append("LEFT JOIN nguoidung nd ON nd.masanpham = t.masanpham ")
                .append("WHERE (t.tenin IS NOT NULL OR t.soin IS NOT NULL) ");

        List<Date> params = new ArrayList<>();
        if (tuNgay != null) {
            sql.append("AND t.ngaymua >= ? ");
            params.add(Date.valueOf(tuNgay));
        }
        if (denNgay != null) {
            sql.append("AND t.ngaymua < DATEADD(DAY, 1, CAST(? AS DATE)) ");
            params.add(Date.valueOf(denNgay));
        }
        sql.append("GROUP BY ").append(maGoc).append(", ").append(font).append(", ")
                .append(kieu).append(", ").append(mau);

        List<DongIn> ds = new ArrayList<>();
        try (Connection con = dbconnect.getConnection(); PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setDate(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    DongIn d = new DongIn();
                    d.magoc = rs.getString("magoc");
                    d.tenSanPham = rs.getString("ten");
                    d.hinhanh = rs.getString("hinh");
                    d.fontin = rs.getString("fontin");
                    d.tenkieuin = rs.getString("tenkieuin");
                    d.mauin = rs.getString("mauin");
                    d.soAoDat = rs.getInt("sl_dat");
                    d.soAoDaBan = rs.getInt("sl_ban");
                    d.soAoHuy = rs.getInt("sl_huy");
                    d.doanhThu = rs.getLong("doanhthu");
                    d.doanhThuPhiIn = rs.getLong("phiin");
                    ds.add(d);
                }
            }
        }
        return ds;
    }

    // ------------------------------------------------------------------
    // GỘP + XẾP HẠNG (hàm thuần túy, không đụng DB)
    // ------------------------------------------------------------------
    public static BaoCaoFontInKetQua tongHop(List<DongIn> rows, String sapXepTho) {
        String sapXep = chuanHoaSapXep(sapXepTho);

        Map<String, BaoCaoFontIn> theoFont = new LinkedHashMap<>();
        Map<String, BaoCaoFontIn> theoKieu = new LinkedHashMap<>();
        Map<String, BaoCaoFontIn> theoMau = new LinkedHashMap<>();
        Map<String, Map<String, Integer>> fontCuaMau = new HashMap<>();

        long tongDat = 0, tongBan = 0, tongHuy = 0, tongDoanhThu = 0, tongPhiIn = 0;

        for (DongIn d : rows) {
            String fontKey = d.fontin == null ? "" : d.fontin;
            String tenKieu = d.tenkieuin == null ? "" : d.tenkieuin;
            String mauKieu = InAnDAO.mauHopLe(d.mauin) ? d.mauin : "";

            tongDat += d.soAoDat;
            tongBan += d.soAoDaBan;
            tongHuy += d.soAoHuy;
            tongDoanhThu += d.doanhThu;
            tongPhiIn += d.doanhThuPhiIn;

            // --- theo FONT CHỮ ---
            BaoCaoFontIn f = theoFont.get(fontKey);
            if (f == null) {
                f = new BaoCaoFontIn();
                f.setKhoa(fontKey);
                f.setTen(tenFont(fontKey));
                f.setTenFont(tenFont(fontKey));
                f.setFontKey(fontHopLe(fontKey) ? fontKey : "");
                f.setPhu(fontKey.isEmpty() ? "" : "Khóa: " + fontKey);
                theoFont.put(fontKey, f);
            }
            cong(f, d);

            // --- theo KIỂU IN (mẫu in) = tên kiểu + màu + font đúng như lúc khách đặt ---
            String khoaKieu = tenKieu + "\u0001" + mauKieu + "\u0001" + fontKey;
            BaoCaoFontIn k = theoKieu.get(khoaKieu);
            if (k == null) {
                k = new BaoCaoFontIn();
                k.setKhoa(khoaKieu);
                k.setTen(tenKieu.isEmpty() ? KHONG_GHI_KIEU : tenKieu);
                k.setMau(mauKieu);
                k.setFontKey(fontHopLe(fontKey) ? fontKey : "");
                k.setTenFont(tenFont(fontKey));
                k.setPhu(tenFont(fontKey));
                theoKieu.put(khoaKieu, k);
            }
            cong(k, d);

            // --- theo MẪU ÁO (mã gốc, gộp mọi size) ---
            BaoCaoFontIn m = theoMau.get(d.magoc);
            if (m == null) {
                m = new BaoCaoFontIn();
                m.setKhoa(d.magoc);
                m.setTen(d.tenSanPham == null || d.tenSanPham.trim().isEmpty() ? d.magoc : d.tenSanPham);
                m.setPhu(d.magoc);
                m.setHinhanh(d.hinhanh);
                theoMau.put(d.magoc, m);
            }
            cong(m, d);
            if (d.soAoDat > 0) {
                fontCuaMau.computeIfAbsent(d.magoc, x -> new HashMap<>()).merge(fontKey, d.soAoDat, Integer::sum);
            }
        }

        // font phổ biến nhất của từng mẫu áo (hòa nhau -> theo khóa font để kết quả ổn định)
        for (BaoCaoFontIn m : theoMau.values()) {
            Map<String, Integer> mp = fontCuaMau.get(m.getKhoa());
            if (mp == null) {
                continue;
            }
            String tot = null;
            int slTot = -1;
            for (Map.Entry<String, Integer> e : mp.entrySet()) {
                if (e.getValue() > slTot || (e.getValue() == slTot && e.getKey().compareTo(tot) < 0)) {
                    tot = e.getKey();
                    slTot = e.getValue();
                }
            }
            if (tot != null) {
                m.setFontPhoBien(tenFont(tot));
                m.setSoAoFontPhoBien(slTot);
            }
        }

        BaoCaoFontInKetQua kq = new BaoCaoFontInKetQua();
        kq.setTongSoAoDat(tongDat);
        kq.setTongSoAoDaBan(tongBan);
        kq.setTongSoAoHuy(tongHuy);
        kq.setTongDoanhThu(tongDoanhThu);
        kq.setTongDoanhThuPhiIn(tongPhiIn);

        kq.setDsFont(xepHang(theoFont.values(), sapXep, tongDat));
        kq.setDsKieu(xepHang(theoKieu.values(), sapXep, tongDat));
        kq.setDsMauAo(xepHang(theoMau.values(), sapXep, tongDat));

        // "Font dùng nhiều nhất" luôn theo SỐ ÁO ĐẶT IN, không đổi theo cách xếp bảng.
        BaoCaoFontIn nhieuNhat = null;
        for (BaoCaoFontIn f : kq.getDsFont()) {
            if (nhieuNhat == null || soSanhSoLuong().compare(f, nhieuNhat) < 0) {
                nhieuNhat = f;
            }
        }
        kq.setFontDungNhieuNhat(nhieuNhat);
        return kq;
    }

    private static void cong(BaoCaoFontIn x, DongIn d) {
        x.setSoAoDat(x.getSoAoDat() + d.soAoDat);
        x.setSoAoDaBan(x.getSoAoDaBan() + d.soAoDaBan);
        x.setSoAoHuy(x.getSoAoHuy() + d.soAoHuy);
        x.setDoanhThu(x.getDoanhThu() + d.doanhThu);
        x.setDoanhThuPhiIn(x.getDoanhThuPhiIn() + d.doanhThuPhiIn);
    }

    private static boolean fontHopLe(String key) {
        return key != null && KieuIn.FONTS.containsKey(key);
    }

    private static String tenFont(String key) {
        if (key == null || key.isEmpty()) {
            return KHONG_GHI_FONT;
        }
        String t = KieuIn.FONTS.get(key);
        return t != null ? t : key;
    }

    private static String tenThuong(BaoCaoFontIn x) {
        return x.getTen() == null ? "" : x.getTen().toLowerCase();
    }

    private static Comparator<BaoCaoFontIn> soSanhSoLuong() {
        return Comparator.comparingInt(BaoCaoFontIn::getSoAoDat).reversed()
                .thenComparing(Comparator.comparingInt(BaoCaoFontIn::getSoAoDaBan).reversed())
                .thenComparing(Comparator.comparingLong(BaoCaoFontIn::getDoanhThu).reversed())
                .thenComparing(BaoCaoFontInDAO::tenThuong);
    }

    private static Comparator<BaoCaoFontIn> soSanhDaBan() {
        return Comparator.comparingInt(BaoCaoFontIn::getSoAoDaBan).reversed()
                .thenComparing(Comparator.comparingInt(BaoCaoFontIn::getSoAoDat).reversed())
                .thenComparing(Comparator.comparingLong(BaoCaoFontIn::getDoanhThu).reversed())
                .thenComparing(BaoCaoFontInDAO::tenThuong);
    }

    private static Comparator<BaoCaoFontIn> soSanhDoanhThu() {
        return Comparator.comparingLong(BaoCaoFontIn::getDoanhThu).reversed()
                .thenComparing(Comparator.comparingInt(BaoCaoFontIn::getSoAoDaBan).reversed())
                .thenComparing(Comparator.comparingInt(BaoCaoFontIn::getSoAoDat).reversed())
                .thenComparing(BaoCaoFontInDAO::tenThuong);
    }

    /** Chỉ giữ nhóm có áo đặt in thật (> 0), xếp theo tiêu chí, tính tỷ trọng + độ dài thanh ngang. */
    private static List<BaoCaoFontIn> xepHang(Iterable<BaoCaoFontIn> nguon, String sapXep, long tongDat) {
        List<BaoCaoFontIn> ds = new ArrayList<>();
        for (BaoCaoFontIn x : nguon) {
            if (x.getSoAoDat() > 0) {
                ds.add(x);
            }
        }
        ds.sort(SAP_XEP_DA_BAN.equals(sapXep) ? soSanhDaBan()
                : SAP_XEP_DOANH_THU.equals(sapXep) ? soSanhDoanhThu() : soSanhSoLuong());

        double max = 0;
        for (BaoCaoFontIn x : ds) {
            max = Math.max(max, giaTri(x, sapXep));
        }
        for (BaoCaoFontIn x : ds) {
            x.setPhanTramThanh(max > 0 ? Math.round(giaTri(x, sapXep) * 1000.0 / max) / 10.0 : 0);
            x.setTyTrongSoAo(tongDat > 0 ? Math.round(x.getSoAoDat() * 1000.0 / tongDat) / 10.0 : 0);
        }
        return ds;
    }

    private static double giaTri(BaoCaoFontIn x, String sapXep) {
        if (SAP_XEP_DA_BAN.equals(sapXep)) {
            return x.getSoAoDaBan();
        }
        if (SAP_XEP_DOANH_THU.equals(sapXep)) {
            return x.getDoanhThu();
        }
        return x.getSoAoDat();
    }
}
