package model;

/**
 * Một khiếu nại đơn hàng (bảng khieunai). hoten và sodienthoai lấy từ bảng donhang khi truy vấn danh sách.
 */
public class KhieuNai {

    private int makhieunai;
    private int madonhang;
    private String makhachhang;   // email khách
    private String masanpham;     // rỗng/null = khiếu nại cả đơn
    private String tensanpham;
    private String loai;
    private String noidung;
    private String hinhanh;
    private String trangthai;
    private String huongxuly;
    private String phanhoi;
    private String nguoixuly;
    private String ngaytao;       // yyyy-MM-dd HH:mm
    private String ngayxuly;      // yyyy-MM-dd HH:mm, rỗng nếu chưa xử lý
    private String hoten;
    private String sodienthoai;

    public KhieuNai() {
    }

    /** Mã hiển thị, ví dụ KN00012. */
    public String getMaHienThi() {
        return String.format("KN%05d", makhieunai);
    }

    /** Khiếu nại còn mở (chưa kết thúc): khách chưa gửi thêm được cho đơn này, nhân viên còn xử lý được. */
    public boolean isDangMo() {
        return "Chờ xử lý".equals(trangthai) || "Đang xử lý".equals(trangthai);
    }

    public int getMakhieunai() {
        return makhieunai;
    }

    public void setMakhieunai(int makhieunai) {
        this.makhieunai = makhieunai;
    }

    public int getMadonhang() {
        return madonhang;
    }

    public void setMadonhang(int madonhang) {
        this.madonhang = madonhang;
    }

    public String getMakhachhang() {
        return makhachhang;
    }

    public void setMakhachhang(String makhachhang) {
        this.makhachhang = makhachhang;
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

    public String getLoai() {
        return loai;
    }

    public void setLoai(String loai) {
        this.loai = loai;
    }

    public String getNoidung() {
        return noidung;
    }

    public void setNoidung(String noidung) {
        this.noidung = noidung;
    }

    public String getHinhanh() {
        return hinhanh;
    }

    public void setHinhanh(String hinhanh) {
        this.hinhanh = hinhanh;
    }

    public String getTrangthai() {
        return trangthai;
    }

    public void setTrangthai(String trangthai) {
        this.trangthai = trangthai;
    }

    public String getHuongxuly() {
        return huongxuly;
    }

    public void setHuongxuly(String huongxuly) {
        this.huongxuly = huongxuly;
    }

    public String getPhanhoi() {
        return phanhoi;
    }

    public void setPhanhoi(String phanhoi) {
        this.phanhoi = phanhoi;
    }

    public String getNguoixuly() {
        return nguoixuly;
    }

    public void setNguoixuly(String nguoixuly) {
        this.nguoixuly = nguoixuly;
    }

    public String getNgaytao() {
        return ngaytao;
    }

    public void setNgaytao(String ngaytao) {
        this.ngaytao = ngaytao;
    }

    public String getNgayxuly() {
        return ngayxuly;
    }

    public void setNgayxuly(String ngayxuly) {
        this.ngayxuly = ngayxuly;
    }

    public String getHoten() {
        return hoten;
    }

    public void setHoten(String hoten) {
        this.hoten = hoten;
    }

    public String getSodienthoai() {
        return sodienthoai;
    }

    public void setSodienthoai(String sodienthoai) {
        this.sodienthoai = sodienthoai;
    }
}
