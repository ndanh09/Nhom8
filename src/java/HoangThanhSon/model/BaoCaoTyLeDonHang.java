package model;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Kết quả Báo cáo tỷ lệ đơn hàng (Hoàng Thanh Sơn) - chỉ chứa số liệu ĐỌC từ database, không có logic ghi.
 *
 * Mỗi đơn hàng (donhang.madonhang) chỉ nằm trong ĐÚNG MỘT nhóm nên tổng các nhóm luôn bằng tổng số đơn.
 */
public class BaoCaoTyLeDonHang {

    public static final String THANH_CONG = "THANH_CONG";
    public static final String LOI = "LOI";
    public static final String HUY = "HUY";
    public static final String DANG_XU_LY = "DANG_XU_LY";
    public static final String KHAC = "KHAC";

    /** Thứ tự các nhóm khi hiển thị. */
    public static final String[] NHOM = {THANH_CONG, LOI, HUY, DANG_XU_LY, KHAC};

    private final int soCot;
    /** nhóm -> số đơn theo từng cột của trục thời gian. */
    private final Map<String, int[]> theoCot = new LinkedHashMap<>();
    private int dongKhongCoDon;

    public BaoCaoTyLeDonHang(int soCot) {
        this.soCot = soCot;
        for (String n : NHOM) {
            theoCot.put(n, new int[soCot]);
        }
    }

    public int getSoCot() {
        return soCot;
    }

    /** Cộng 1 đơn vào (nhóm, cột). Nhóm lạ hoặc cột ngoài trục bị bỏ qua (không thể xảy ra vì SQL đã lọc theo khoảng). */
    public void them(String nhom, int cot, int soDon) {
        int[] a = theoCot.get(nhom);
        if (a != null && cot >= 0 && cot < soCot) {
            a[cot] += soDon;
        }
    }

    public int[] getTheoCot(String nhom) {
        return theoCot.get(nhom);
    }

    public int getSo(String nhom) {
        int s = 0;
        for (int v : theoCot.get(nhom)) {
            s += v;
        }
        return s;
    }

    /** Tổng số đơn DUY NHẤT trong khoảng thời gian = tổng của các nhóm. */
    public int getTong() {
        int s = 0;
        for (String n : NHOM) {
            s += getSo(n);
        }
        return s;
    }

    /** Tỷ lệ % (làm tròn 1 chữ số thập phân). Tổng = 0 thì trả 0 (không chia cho 0). */
    public double getTyLe(String nhom) {
        int tong = getTong();
        if (tong == 0) {
            return 0.0;
        }
        return BigDecimal.valueOf(getSo(nhom) * 100L).divide(BigDecimal.valueOf(tong), 1, RoundingMode.HALF_UP).doubleValue();
    }

    /** Số dòng trong bảng trangthai không gắn với đơn nào (madonhang NULL) - dữ liệu cũ, KHÔNG được tính vào báo cáo. */
    public int getDongKhongCoDon() {
        return dongKhongCoDon;
    }

    public void setDongKhongCoDon(int dongKhongCoDon) {
        this.dongKhongCoDon = dongKhongCoDon;
    }
}
