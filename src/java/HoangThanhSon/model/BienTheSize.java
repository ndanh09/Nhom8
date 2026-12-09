package model;

/**
 * Một dòng của bảng nguoiban = MỘT BIẾN THỂ SIZE của một mẫu sản phẩm (Hoàng Thanh Sơn).
 * Mỗi size của cùng 1 mẫu là 1 dòng riêng (masanpham riêng, cùng magoc). Chỉ chứa dữ liệu đọc từ database.
 */
public class BienTheSize {

    private final String masanpham;
    private final String magoc;
    private final String tensanpham;
    private final String hinhanh;
    private final String danhmuc;
    private final String kichco;
    /** soluongsanpham; null = database không có số lượng (không tự suy luận). */
    private final Integer soluong;

    public BienTheSize(String masanpham, String magoc, String tensanpham, String hinhanh, String danhmuc,
            String kichco, Integer soluong) {
        this.masanpham = masanpham;
        this.magoc = magoc;
        this.tensanpham = tensanpham;
        this.hinhanh = hinhanh;
        this.danhmuc = danhmuc;
        this.kichco = kichco;
        this.soluong = soluong;
    }

    public String getMasanpham() {
        return masanpham;
    }

    public String getMagoc() {
        return magoc;
    }

    public String getTensanpham() {
        return tensanpham;
    }

    public String getHinhanh() {
        return hinhanh;
    }

    public String getDanhmuc() {
        return danhmuc;
    }

    public String getKichco() {
        return kichco;
    }

    public Integer getSoluong() {
        return soluong;
    }
}
