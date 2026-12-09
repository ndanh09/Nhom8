package model;

/** Kết quả tính giá Flash Sale đang áp dụng cho 1 sản phẩm (1 size) tại thời điểm hiện tại. */
public class FlashGia {

    private final int maflash;
    private final int maflashsp;     // flashsale_sanpham.id, 0 = chương trình áp dụng toàn bộ sản phẩm
    private final String tenChuongTrinh;
    private final int phantram;
    private final int giaGoc;
    private final int giaFlash;
    private final int conLai;        // số suất còn lại, -1 = không giới hạn
    private final int giayConLai;    // giây đến lúc chương trình kết thúc

    public FlashGia(int maflash, int maflashsp, String tenChuongTrinh, int phantram,
            int giaGoc, int giaFlash, int conLai, int giayConLai) {
        this.maflash = maflash;
        this.maflashsp = maflashsp;
        this.tenChuongTrinh = tenChuongTrinh;
        this.phantram = phantram;
        this.giaGoc = giaGoc;
        this.giaFlash = giaFlash;
        this.conLai = conLai;
        this.giayConLai = giayConLai;
    }

    public int getMaflash() { return maflash; }
    public int getMaflashsp() { return maflashsp; }
    public String getTenChuongTrinh() { return tenChuongTrinh; }
    public int getPhantram() { return phantram; }
    public int getGiaGoc() { return giaGoc; }
    public int getGiaFlash() { return giaFlash; }
    public int getConLai() { return conLai; }
    public int getGiayConLai() { return giayConLai; }
}
