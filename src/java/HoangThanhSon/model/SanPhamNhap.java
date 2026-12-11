package model;

/**
 * Một lựa chọn trong ô chọn sản phẩm của form lập phiếu nhập: 1 dòng nguoiban (1 size của áo, hoặc 1 phụ kiện).
 * "motaGoiY" và "gianhapGoiY" chỉ là gợi ý điền sẵn cho form (lấy từ lần nhập gần nhất / mô tả phụ kiện),
 * người lập phiếu vẫn sửa được.
 */
public class SanPhamNhap {

    private String masanpham;
    private String magoc;
    private String tensanpham;
    private String kichco;
    private String danhmuc;
    private int tonKho;
    private String motaGoiY;
    private int gianhapGoiY;
    // Số lượng đang có ở Quản lý sản phẩm nhưng CHƯA được ghi nhận trên phiếu nhập nào (form tự điền số này)
    private int chuaPhieu;

    public SanPhamNhap() {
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

    public String getDanhmuc() {
        return danhmuc;
    }

    public void setDanhmuc(String danhmuc) {
        this.danhmuc = danhmuc;
    }

    public int getTonKho() {
        return tonKho;
    }

    public void setTonKho(int tonKho) {
        this.tonKho = tonKho;
    }

    public String getMotaGoiY() {
        return motaGoiY;
    }

    public void setMotaGoiY(String motaGoiY) {
        this.motaGoiY = motaGoiY;
    }

    public int getGianhapGoiY() {
        return gianhapGoiY;
    }

    public void setGianhapGoiY(int gianhapGoiY) {
        this.gianhapGoiY = gianhapGoiY;
    }

    public int getChuaPhieu() {
        return chuaPhieu;
    }

    public void setChuaPhieu(int chuaPhieu) {
        this.chuaPhieu = chuaPhieu;
    }
}
