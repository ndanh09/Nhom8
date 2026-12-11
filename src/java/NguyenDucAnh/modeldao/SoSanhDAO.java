package modeldao;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.SoSanhSanPham;
import model.SoSanhSanPham.SizeTon;
import model.nguoidung;

/**
 * Dữ liệu cho chức năng SO SÁNH SẢN PHẨM.
 *
 * Không tạo bảng/truy vấn mới: tái sử dụng nguoidungdao.sp() (bảng nguoidung - dữ liệu mà trang
 * Sản phẩm đang hiển thị, tự đồng bộ từ nguoiban bằng trigger) rồi gom các dòng size về từng sản phẩm
 * theo MÃ GỐC, cùng cách trang danh sách đang tách hậu tố "-size" khỏi mã sản phẩm.
 */
public class SoSanhDAO {

    private static final List<String> THU_TU_SIZE = Arrays.asList("XS", "S", "M", "L", "XL", "XXL", "XXXL");

    private final nguoidungdao dao = new nguoidungdao();

    /** Mã gốc của 1 dòng (bỏ hậu tố "-size" nếu có), giống cách trang danh sách hiển thị "Mã". */
    public static String maGoc(String maSanPham, String kichCo) {
        if (maSanPham == null) {
            return "";
        }
        String m = maSanPham.trim();
        String suffix = "-" + (kichCo == null ? "" : kichCo.trim());
        if (kichCo != null && !kichCo.trim().isEmpty() && m.endsWith(suffix) && m.length() > suffix.length()) {
            return m.substring(0, m.length() - suffix.length());
        }
        return m;
    }

    private static int thuTuSize(String s) {
        int i = THU_TU_SIZE.indexOf(s == null ? "" : s.trim().toUpperCase());
        return i < 0 ? Integer.MAX_VALUE : i;
    }

    /** Toàn bộ sản phẩm đã gom theo mã gốc, giữ thứ tự xuất hiện trong DB. */
    public LinkedHashMap<String, SoSanhSanPham> layTatCa() {
        LinkedHashMap<String, List<nguoidung>> nhom = new LinkedHashMap<>();
        for (nguoidung r : dao.sp()) {
            nhom.computeIfAbsent(maGoc(r.getMasanpham(), r.getKichco()), k -> new ArrayList<>()).add(r);
        }
        LinkedHashMap<String, SoSanhSanPham> kq = new LinkedHashMap<>();
        for (Map.Entry<String, List<nguoidung>> e : nhom.entrySet()) {
            kq.put(e.getKey(), gom(e.getKey(), e.getValue()));
        }
        return kq;
    }

    private SoSanhSanPham gom(String ma, List<nguoidung> rows) {
        SoSanhSanPham sp = new SoSanhSanPham();
        sp.setMa(ma);

        List<SizeTon> sizes = new ArrayList<>();
        int tongTon = 0;
        int giaMin = Integer.MAX_VALUE;
        int giaMax = Integer.MIN_VALUE;
        int tonDangBan = 0;
        boolean coDangBan = false;
        nguoidung daiDien = null;      // ưu tiên size còn hàng
        nguoidung dauTien = null;
        String ngay = null;

        for (nguoidung r : rows) {
            SizeTon s = new SizeTon();
            s.setKichCo(r.getKichco() == null ? "" : r.getKichco().trim());
            s.setMaSanPham(r.getMasanpham());
            s.setSoLuong(Math.max(0, r.getSoluongsanpham()));
            s.setGia(r.getGiasanpham());
            s.setTrangThai(r.getTrangthai());
            sizes.add(s);

            tongTon += s.getSoLuong();
            if (dauTien == null) {
                dauTien = r;
            }
            if (!s.isNgungBan()) {
                coDangBan = true;
                tonDangBan += s.getSoLuong();
                giaMin = Math.min(giaMin, r.getGiasanpham());
                giaMax = Math.max(giaMax, r.getGiasanpham());
                if (daiDien == null && s.isConHang()) {
                    daiDien = r;
                }
            }
            if (r.getNgayban() != null && !r.getNgayban().trim().isEmpty()
                    && (ngay == null || r.getNgayban().compareTo(ngay) < 0)) {
                ngay = r.getNgayban();
            }
        }
        sizes.sort(Comparator.comparingInt((SizeTon s) -> thuTuSize(s.getKichCo()))
                .thenComparing(SizeTon::getKichCo));

        if (!coDangBan) {   // ngừng bán hoàn toàn: lấy giá của mọi size để vẫn hiển thị được
            for (nguoidung r : rows) {
                giaMin = Math.min(giaMin, r.getGiasanpham());
                giaMax = Math.max(giaMax, r.getGiasanpham());
            }
        }
        if (daiDien == null) {
            daiDien = dauTien;
        }

        sp.setSizes(sizes);
        sp.setTongTon(tongTon);
        sp.setGia(giaMin == Integer.MAX_VALUE ? 0 : giaMin);
        sp.setGiaKhacNhau(giaMin != Integer.MAX_VALUE && giaMin != giaMax);
        sp.setNgayBan(ngay);
        if (daiDien != null) {
            sp.setTen(daiDien.getTensanpham());
            sp.setHinhAnh(daiDien.getHinhanh());
            sp.setDanhMuc(daiDien.getDanhmuc());
            sp.setMaSanPhamDaiDien(daiDien.getMasanpham());
        }
        // Trạng thái kinh doanh tách biệt với tồn kho từng size
        if (!coDangBan) {
            sp.setTrangThai(SoSanhSanPham.NGUNG_BAN);
        } else if (tonDangBan <= 0) {
            sp.setTrangThai(SoSanhSanPham.HET_HANG);
        } else {
            sp.setTrangThai(SoSanhSanPham.CON_HANG);
        }
        return sp;
    }

    /**
     * Chuẩn hóa mã nhận từ trình duyệt: chấp nhận mã gốc (mu1) hoặc mã 1 size (mu1-M).
     * Trả về mã gốc đang có trong DB, hoặc null nếu sản phẩm không tồn tại.
     */
    public static String chuanHoaMa(Map<String, SoSanhSanPham> tatCa, String ma) {
        if (ma == null) {
            return null;
        }
        String m = ma.trim();
        if (m.isEmpty() || m.length() > 100) {
            return null;
        }
        if (tatCa.containsKey(m)) {
            return m;
        }
        for (SoSanhSanPham sp : tatCa.values()) {
            for (SizeTon s : sp.getSizes()) {
                if (m.equals(s.getMaSanPham())) {
                    return sp.getMa();
                }
            }
        }
        return null;
    }

    /** Sản phẩm 1 mã (gốc hoặc size); null nếu không tồn tại. */
    public SoSanhSanPham layTheoMa(String ma) {
        LinkedHashMap<String, SoSanhSanPham> tatCa = layTatCa();
        String key = chuanHoaMa(tatCa, ma);
        return key == null ? null : tatCa.get(key);
    }
}
