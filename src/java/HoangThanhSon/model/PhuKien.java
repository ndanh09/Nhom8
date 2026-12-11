package model;

/**
 * Một phụ kiện (1 dòng nguoiban/nguoidung có danhmuc = "Phụ kiện" + thông tin riêng
 * trong bảng phukien_thongtin). Phụ kiện không có size nên kichco luôn là "FREE".
 * Tên thuộc tính trùng với nguoidung/nguoiban để các trang JSP dùng chung cách viết EL.
 */
public class PhuKien {

    private String masanpham;
    private String tensanpham;
    private String hinhanh;
    private int soluongsanpham;
    private String kichco;
    private int giasanpham;
    private String ngayban;
    private String trangthai;   // '1' còn hàng, '2' hết hàng, '0' ngừng bán
    private String danhmuc;
    private String loai;
    private String thuonghieu;
    private String mota;
    private int daban;          // tổng số đã bán (các đơn đã nhận hàng)

    public PhuKien() {
    }

    public String getMasanpham() {
        return masanpham;
    }

    public void setMasanpham(String masanpham) {
        this.masanpham = masanpham;
    }

    public String getTensanpham() {
        return tensanpham;
    }

    public void setTensanpham(String tensanpham) {
        this.tensanpham = tensanpham;
    }

    public String getHinhanh() {
        return hinhanh;
    }

    public void setHinhanh(String hinhanh) {
        this.hinhanh = hinhanh;
    }

    public int getSoluongsanpham() {
        return soluongsanpham;
    }

    public void setSoluongsanpham(int soluongsanpham) {
        this.soluongsanpham = soluongsanpham;
    }

    public String getKichco() {
        return kichco;
    }

    public void setKichco(String kichco) {
        this.kichco = kichco;
    }

    public int getGiasanpham() {
        return giasanpham;
    }

    public void setGiasanpham(int giasanpham) {
        this.giasanpham = giasanpham;
    }

    public String getNgayban() {
        return ngayban;
    }

    public void setNgayban(String ngayban) {
        this.ngayban = ngayban;
    }

    public String getTrangthai() {
        return trangthai;
    }

    public void setTrangthai(String trangthai) {
        this.trangthai = trangthai;
    }

    public String getDanhmuc() {
        return danhmuc;
    }

    public void setDanhmuc(String danhmuc) {
        this.danhmuc = danhmuc;
    }

    public String getLoai() {
        return loai;
    }

    public void setLoai(String loai) {
        this.loai = loai;
    }

    public String getThuonghieu() {
        return thuonghieu;
    }

    public void setThuonghieu(String thuonghieu) {
        this.thuonghieu = thuonghieu;
    }

    public String getMota() {
        return mota;
    }

    public void setMota(String mota) {
        this.mota = mota;
    }

    public int getDaban() {
        return daban;
    }

    public void setDaban(int daban) {
        this.daban = daban;
    }
}
