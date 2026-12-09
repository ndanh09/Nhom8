package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Một mẫu áo CLB đã gom các size lại (bảng nguoidung lưu mỗi size 1 dòng).
 * Dùng cho chức năng "Đặt nhiều áo theo CLB" ở trang thietkeclb.jsp.
 */
public class NhomAoClb {

    /** Một size của mẫu áo. */
    public static class SizeAo {

        private String masanpham;   // mã đầy đủ, vd ARS1-XL (khoá chính bảng nguoidung)
        private String kichco;
        private int tonkho;
        private int gia;            // đã áp dụng Flash Sale (nếu có) khi lấy từ DAO
        private boolean banDuoc;    // còn hàng và đang bán

        public SizeAo(String masanpham, String kichco, int tonkho, int gia, boolean banDuoc) {
            this.masanpham = masanpham;
            this.kichco = kichco;
            this.tonkho = tonkho;
            this.gia = gia;
            this.banDuoc = banDuoc;
        }

        public String getMasanpham() { return masanpham; }
        public String getKichco() { return kichco; }
        public int getTonkho() { return tonkho; }
        public int getGia() { return gia; }
        public boolean isBanDuoc() { return banDuoc; }
    }

    private String tensanpham;
    private String hinhanh;
    private String danhmuc;
    private String clb = "";    // tên CLB khớp với mẫu in ("" = chưa xác định được CLB)
    private final List<SizeAo> sizes = new ArrayList<>();

    public String getTensanpham() { return tensanpham; }
    public void setTensanpham(String tensanpham) { this.tensanpham = tensanpham; }

    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public String getDanhmuc() { return danhmuc; }
    public void setDanhmuc(String danhmuc) { this.danhmuc = danhmuc; }

    public String getClb() { return clb; }
    public void setClb(String clb) { this.clb = clb == null ? "" : clb; }

    public List<SizeAo> getSizes() { return sizes; }

    /** Giá thấp nhất trong các size còn bán (0 nếu hết hàng cả mẫu). */
    public int getGiaThapNhat() {
        int min = 0;
        for (SizeAo s : sizes) {
            if (s.isBanDuoc() && (min == 0 || s.getGia() < min)) {
                min = s.getGia();
            }
        }
        return min;
    }

    public boolean isConHang() {
        for (SizeAo s : sizes) {
            if (s.isBanDuoc()) {
                return true;
            }
        }
        return false;
    }

    /** Size lớn nhất còn hàng - mặc định nhận "phần còn lại" khi chia size (vd XXL). */
    public String getSizeConLaiMacDinh() {
        String res = "";
        for (SizeAo s : sizes) {
            if (s.isBanDuoc()) {
                res = s.getKichco();
            }
        }
        return res;
    }
}
