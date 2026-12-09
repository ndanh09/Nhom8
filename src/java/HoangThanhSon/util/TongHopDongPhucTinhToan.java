package util;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeSet;
import model.BienTheSize;
import model.TongHopDongPhuc;

/**
 * TÍNH TOÁN THUẦN (không đụng database) cho "Tổng hợp đồng phục theo size" (Hoàng Thanh Sơn).
 *
 * Đầu vào là các dòng nguoiban đã đọc sẵn (mỗi dòng = 1 biến thể size). Ở đây:
 *  - gộp các dòng theo MẪU SẢN PHẨM (magoc; thiếu magoc thì dùng masanpham) và theo SIZE;
 *  - nhận diện size thực tế (không cố định danh sách), sắp xếp XS, S, M, L, XL, XXL... rồi size số, FREE, "chưa ghi size";
 *  - lọc (tìm kiếm / danh mục / size / tình trạng) và tính thẻ thống kê, dòng tổng cộng TRÊN DANH SÁCH ĐANG LỌC.
 *
 * Mỗi dòng nguoiban chỉ được cộng đúng MỘT lần (không JOIN, không nhân đôi). Không tạo / suy luận số liệu nào:
 * dòng thiếu số lượng (NULL) chỉ cộng 0 và được báo trong ghi chú.
 */
public final class TongHopDongPhucTinhToan {

    public static final String KHONG_GHI_SIZE = "Chưa ghi size";
    public static final String TT_CON = "con";
    public static final String TT_HET = "het";

    private TongHopDongPhucTinhToan() {
    }

    /** Một mẫu sản phẩm sau khi gộp các dòng size. */
    private static final class Mau {

        String ma, ten, hinh, danhmuc;
        /** size -> {tổng số lượng, số dòng}. */
        final Map<String, long[]> theoSize = new LinkedHashMap<>();
        final List<String> maBienThe = new ArrayList<>();
    }

    private static boolean trong(String s) {
        return s == null || s.trim().isEmpty();
    }

    /** Chuẩn hóa size để gộp: bỏ khoảng trắng thừa, viết hoa ("xl " = "XL"). Rỗng = chưa ghi size. */
    static String chuanHoaSize(String s) {
        return s == null ? "" : s.trim().replaceAll("\\s+", " ").toUpperCase(Locale.ROOT);
    }

    /** Bỏ dấu tiếng Việt + chữ thường để tìm kiếm ("ao real" khớp "Áo Real Madrid"). */
    static String boDau(String s) {
        if (s == null) {
            return "";
        }
        String n = Normalizer.normalize(s, Normalizer.Form.NFD).replaceAll("\\p{M}+", "");
        return n.replace('đ', 'd').replace('Đ', 'D').toLowerCase(Locale.ROOT).trim();
    }

    /** Thứ hạng hiển thị của size: size chữ theo thứ tự quen thuộc, rồi size số tăng dần, rồi các size lạ, FREE, chưa ghi. */
    private static double hang(String k) {
        switch (k) {
            case "":
                return 9000;
            case "FREE":
            case "FREE SIZE":
            case "FREESIZE":
                return 8000;
            case "XXS":
            case "2XS":
                return 10;
            case "XS":
                return 20;
            case "S":
                return 30;
            case "M":
                return 40;
            case "L":
                return 50;
            case "XL":
                return 60;
            case "XXL":
            case "2XL":
                return 70;
            case "XXXL":
            case "3XL":
                return 80;
            case "XXXXL":
            case "4XL":
                return 90;
            case "5XL":
                return 100;
            default:
                if (k.matches("\\d+(\\.\\d+)?")) {
                    return 1000 + Double.parseDouble(k);
                }
                return 5000;
        }
    }

    private static final Comparator<String> THU_TU_SIZE
            = Comparator.<String>comparingDouble(TongHopDongPhucTinhToan::hang).thenComparing(Comparator.naturalOrder());

    public static String nhanSize(String key) {
        return key.isEmpty() ? KHONG_GHI_SIZE : key;
    }

    /**
     * @param khoTheoMa  tổng khohang.soluongton theo masanpham (chữ thường) để đối chiếu; null nếu không đọc được
     * @param q          từ khóa (tên / mã gốc / mã biến thể); rỗng = không lọc
     * @param danhmuc    danh mục; rỗng = tất cả
     * @param size       size; rỗng = tất cả. Khi có size, "tình trạng" được xét theo size đó
     * @param tinhtrang  "" | "con" | "het"
     */
    public static TongHopDongPhuc tinh(List<BienTheSize> rows, Map<String, Long> khoTheoMa,
            String q, String danhmuc, String size, String tinhtrang) {
        TongHopDongPhuc kq = new TongHopDongPhuc();
        kq.tongSoDong = rows.size();
        khoTheoMa = khoaThuong(khoTheoMa);     // tra cứu khohang không phân biệt hoa thường (cùng collation SQL Server)

        // ---- 1) gộp theo mẫu + size; mỗi dòng nguoiban chỉ cộng đúng 1 lần ----
        Map<String, Mau> maus = new LinkedHashMap<>();
        TreeSet<String> tatCaSize = new TreeSet<>(THU_TU_SIZE);
        for (BienTheSize r : rows) {
            String key = trong(r.getMagoc()) ? r.getMasanpham() : r.getMagoc().trim();
            if (key == null) {
                continue;
            }
            Mau m = maus.get(key);
            if (m == null) {
                m = new Mau();
                m.ma = key;
                maus.put(key, m);
            }
            if (trong(m.ten)) {
                m.ten = r.getTensanpham();
            }
            if (trong(m.hinh)) {
                m.hinh = r.getHinhanh();
            }
            if (trong(m.danhmuc)) {
                m.danhmuc = r.getDanhmuc();
            }
            if (r.getMasanpham() != null) {
                m.maBienThe.add(r.getMasanpham());
            }

            String sk = chuanHoaSize(r.getKichco());
            tatCaSize.add(sk);
            long[] o = m.theoSize.get(sk);
            if (o == null) {
                o = new long[]{0, 0};
                m.theoSize.put(sk, o);
            }
            o[1]++;
            if (r.getSoluong() == null) {
                kq.soDongThieuSoLuong++;
            } else {
                o[0] += r.getSoluong();
                if (r.getSoluong() < 0) {
                    kq.soDongSoLuongAm++;
                }
            }
            if (sk.isEmpty()) {
                kq.soDongKhongGhiSize++;
            }
            if (khoTheoMa != null && r.getMasanpham() != null) {
                Long kho = khoTheoMa.get(r.getMasanpham().toLowerCase(Locale.ROOT));
                long sl = r.getSoluong() == null ? 0 : r.getSoluong();
                if (kho == null) {
                    kq.soDongThieuKho = Math.max(kq.soDongThieuKho, 0) + 1;
                } else if (kho != sl) {
                    kq.soDongLechKho = Math.max(kq.soDongLechKho, 0) + 1;
                }
            }
        }
        if (khoTheoMa != null) {
            kq.soDongThieuKho = Math.max(kq.soDongThieuKho, 0);
            kq.soDongLechKho = Math.max(kq.soDongLechKho, 0);
        }
        for (Mau m : maus.values()) {
            for (long[] o : m.theoSize.values()) {
                if (o[1] > 1) {
                    kq.soCapTrungSize++;
                }
            }
        }

        // ---- 2) cột size + danh sách danh mục (theo toàn bộ dữ liệu nên không nhảy khi lọc) ----
        List<String> sizeKeys = new ArrayList<>(tatCaSize);
        for (String k : sizeKeys) {
            kq.sizes.add(nhanSize(k));
        }
        TreeSet<String> dms = new TreeSet<>(String.CASE_INSENSITIVE_ORDER);
        for (Mau m : maus.values()) {
            if (!trong(m.danhmuc)) {
                dms.add(m.danhmuc.trim());
            }
        }
        kq.danhMuc.addAll(dms);

        // ---- 3) lọc ----
        String tuKhoa = boDau(q);
        String dm = danhmuc == null ? "" : danhmuc.trim();
        String sizeKey = null;
        if (!trong(size)) {
            sizeKey = KHONG_GHI_SIZE.equals(size.trim()) ? "" : chuanHoaSize(size);
        }
        String tt = tinhtrang == null ? "" : tinhtrang.trim();

        List<Mau> loc = new ArrayList<>();
        for (Mau m : maus.values()) {
            if (!tuKhoa.isEmpty()) {
                boolean khop = boDau(m.ten).contains(tuKhoa) || boDau(m.ma).contains(tuKhoa);
                for (int i = 0; !khop && i < m.maBienThe.size(); i++) {
                    khop = boDau(m.maBienThe.get(i)).contains(tuKhoa);
                }
                if (!khop) {
                    continue;
                }
            }
            if (!dm.isEmpty() && !dm.equalsIgnoreCase(m.danhmuc == null ? "" : m.danhmuc.trim())) {
                continue;
            }
            long tongMau = 0;
            for (long[] o : m.theoSize.values()) {
                tongMau += o[0];
            }
            long dem; // số lượng dùng để xét tình trạng: của size đang chọn, hoặc của cả mẫu
            if (sizeKey != null) {
                long[] o = m.theoSize.get(sizeKey);
                if (o == null) {
                    continue;      // mẫu này không có size đang chọn
                }
                dem = o[0];
            } else {
                dem = tongMau;
            }
            if (TT_CON.equals(tt) && dem <= 0) {
                continue;
            }
            if (TT_HET.equals(tt) && dem > 0) {
                continue;
            }
            loc.add(m);
        }
        loc.sort(Comparator.<Mau, String>comparing(m -> m.ten == null ? "" : m.ten.toLowerCase(Locale.ROOT)).thenComparing(m -> m.ma));

        // ---- 4) dựng bảng + thống kê trên danh sách đang lọc ----
        int n = sizeKeys.size();
        kq.tongCot = new long[n];
        boolean[] coDong = new boolean[n];
        for (Mau m : loc) {
            TongHopDongPhuc.Dong d = new TongHopDongPhuc.Dong();
            d.ma = m.ma;
            d.ten = m.ten == null ? m.ma : m.ten;
            d.hinh = m.hinh;
            d.danhmuc = m.danhmuc;
            d.sl = new Integer[n];
            for (int i = 0; i < n; i++) {
                long[] o = m.theoSize.get(sizeKeys.get(i));
                if (o == null) {
                    continue;                 // không có biến thể size này (khác với 0 = hết hàng)
                }
                coDong[i] = true;
                d.sl[i] = (int) o[0];
                d.tong += o[0];
                kq.tongCot[i] += o[0];
                if (o[0] > 0) {
                    kq.bienTheCon++;
                } else {
                    kq.bienTheHet++;
                }
            }
            kq.tongTon += d.tong;
            kq.dong.add(d);
        }
        kq.soMau = loc.size();
        kq.tongCong = kq.tongTon;
        long max = 0;
        for (int i = 0; i < n; i++) {
            if (!coDong[i]) {
                continue;
            }
            if (kq.tongCot[i] > 0) {
                kq.loaiSizeCon++;
            } else {
                kq.loaiSizeHet++;
            }
            max = Math.max(max, kq.tongCot[i]);
        }
        if (max > 0) {
            kq.soLuongNhieuNhat = max;
            for (int i = 0; i < n; i++) {
                if (coDong[i] && kq.tongCot[i] == max) {
                    kq.sizeNhieuNhat.add(kq.sizes.get(i));
                }
            }
        }
        return kq;
    }

    /** Làm khóa tra cứu khohang theo masanpham (không phân biệt hoa thường). */
    public static Map<String, Long> khoaThuong(Map<String, Long> goc) {
        if (goc == null) {
            return null;
        }
        Map<String, Long> m = new HashMap<>();
        for (Map.Entry<String, Long> e : goc.entrySet()) {
            m.put(e.getKey().toLowerCase(Locale.ROOT), e.getValue());
        }
        return m;
    }
}
