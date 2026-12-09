package model;

/**
 * Một dòng của phiếu nhập hàng: 1 sản phẩm + 1 size (áo) hoặc FREE (phụ kiện).
 *
 * Tên sản phẩm, size và mô tả được CHỤP LẠI (snapshot) vào dòng phiếu lúc nhập, nên phiếu cũ vẫn ghi đúng
 * dù sau này sản phẩm bị đổi tên hoặc bị xóa khỏi danh sách.
 */
public class PhieuNhapChiTiet {

    private int machitiet;
    private int maphieunhap;
    private String masanpham;   // mã dòng nguoiban, đã gồm size (vd "mu1-M")
    private String magoc;
    private String tensanpham;
    private String kichco;
    private String mota;
    private int soluong;
    private int gianhap;
    // Phần số lượng thực sự được CỘNG thêm vào tồn khi lập phiếu (phần còn lại chỉ ghi nhận số đã có sẵn ở Quản lý sản phẩm)
    private int soluongcong;

    public PhieuNhapChiTiet() {
    }

    public int getMachitiet() {
        return machitiet;
    }

    public void setMachitiet(int machitiet) {
        this.machitiet = machitiet;
    }

    public int getMaphieunhap() {
        return maphieunhap;
    }

    public void setMaphieunhap(int maphieunhap) {
        this.maphieunhap = maphieunhap;
    }

    public String getMasanpham() {
        return masanpham;
    }

    public void setMasanpham(String masanpham) {
        this.masanpham = masanpham;
    }

    public String getMagoc() {
        return magoc;
    }

    public void setMagoc(String magoc) {
        this.magoc = magoc;
    }

    public String getTensanpham() {
        return tensanpham;
    }

    public void setTensanpham(String tensanpham) {
        this.tensanpham = tensanpham;
    }

    public String getKichco() {
        return kichco;
    }

    public void setKichco(String kichco) {
        this.kichco = kichco;
    }

    public String getMota() {
        return mota;
    }

    public void setMota(String mota) {
        this.mota = mota;
    }

    public int getSoluong() {
        return soluong;
    }

    public void setSoluong(int soluong) {
        this.soluong = soluong;
    }

    public int getGianhap() {
        return gianhap;
    }

    public void setGianhap(int gianhap) {
        this.gianhap = gianhap;
    }

    /** Thành tiền = số lượng x giá nhập (dùng long để không tràn số). */
    public long getThanhtien() {
        return (long) soluong * gianhap;
    }

    public int getSoluongcong() {
        return soluongcong;
    }

    public void setSoluongcong(int soluongcong) {
        this.soluongcong = soluongcong;
    }
}
