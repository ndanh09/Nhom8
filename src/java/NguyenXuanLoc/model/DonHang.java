package model;

public class DonHang {

    private int madonhang;
    private String makhachhang;
    private String hoten;
    private String masanpham;
    private String sodienthoai;
    private String diachi;
    private String tinhthanh;
    private String email;
    private String ghichu;
    private String phuongthucthanhtoan = "Thanh toán khi giao hàng";
    private int tongtien;
    private java.util.Date ngaydat;
    private String magiamgia;
    private int sotiengiam;
    private int tongtiensaugiam;

    public String getMagiamgia() {
        return magiamgia;
    }

    public void setMagiamgia(String magiamgia) {
        this.magiamgia = magiamgia;
    }

    public int getSotiengiam() {
        return sotiengiam;
    }

    public void setSotiengiam(int sotiengiam) {
        this.sotiengiam = sotiengiam;
    }

    public int getTongtiensaugiam() {
        return tongtiensaugiam;
    }

    public void setTongtiensaugiam(int tongtiensaugiam) {
        this.tongtiensaugiam = tongtiensaugiam;
    }

    public DonHang(int madonhang, String makhachhang, String hoten, String masanpham, String sodienthoai, String diachi, String email, String ghichu, String phuongthucthanhtoan, int tongtien, java.util.Date ngaydat) {
        this.madonhang = madonhang;
        this.makhachhang = makhachhang;
        this.hoten = hoten;
        this.masanpham = masanpham;
        this.sodienthoai = sodienthoai;
        this.diachi = diachi;
        this.email = email;
        this.ghichu = ghichu;
        this.phuongthucthanhtoan = phuongthucthanhtoan;
        this.tongtien = tongtien;
        this.ngaydat = ngaydat;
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

    public String getHoten() {
        return hoten;
    }

    public void setHoten(String hoten) {
        this.hoten = hoten;
    }

    public String getMasanpham() {
        return masanpham;
    }

    public void setMasanpham(String masanpham) {
        this.masanpham = masanpham;
    }

    public String getSodienthoai() {
        return sodienthoai;
    }

    public void setSodienthoai(String sodienthoai) {
        this.sodienthoai = sodienthoai;
    }

    public String getDiachi() {
        return diachi;
    }

    public void setDiachi(String diachi) {
        this.diachi = diachi;
    }

    public String getTinhthanh() {
        return tinhthanh;
    }

    public void setTinhthanh(String tinhthanh) {
        this.tinhthanh = tinhthanh;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getGhichu() {
        return ghichu;
    }

    public void setGhichu(String ghichu) {
        this.ghichu = ghichu;
    }

    public String getPhuongthucthanhtoan() {
        return phuongthucthanhtoan;
    }

    public void setPhuongthucthanhtoan(String phuongthucthanhtoan) {
        this.phuongthucthanhtoan = phuongthucthanhtoan;
    }

    public int getTongtien() {
        return tongtien;
    }

    public void setTongtien(int tongtien) {
        this.tongtien = tongtien;
    }

    public java.util.Date getNgaydat() {
        return ngaydat;
    }

    public void setNgaydat(java.util.Date ngaydat) {
        this.ngaydat = ngaydat;
    }

    public DonHang() {
    }

    // Phí và phương thức vận chuyển (migration_phi_van_chuyen.sql) - dùng bởi DonHangServlet / DonHangDAO
    private java.math.BigDecimal phiVanChuyen = java.math.BigDecimal.ZERO;
    private String phuongThucVanChuyen = "STANDARD";

    public java.math.BigDecimal getPhiVanChuyen() {
        return phiVanChuyen;
    }

    public void setPhiVanChuyen(java.math.BigDecimal phiVanChuyen) {
        this.phiVanChuyen = phiVanChuyen == null ? java.math.BigDecimal.ZERO : phiVanChuyen;
    }

    public String getPhuongThucVanChuyen() {
        return phuongThucVanChuyen;
    }

    public void setPhuongThucVanChuyen(String phuongThucVanChuyen) {
        this.phuongThucVanChuyen = phuongThucVanChuyen;
    }

    // MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh, migration_magiamgia_vanchuyen.sql).
    // phiVanChuyen ở trên là phí khách THỰC TRẢ (đã trừ mã); phiVanChuyenGoc là phí trước khi giảm.
    // Đơn không dùng mã (hoặc DB chưa chạy migration): magiamgiavc = null, tiengiamvc = 0, phiVanChuyenGoc = null.
    // Tiền giảm do dùng điểm thưởng (donhang.sotiengiamdiem). 0 nếu không dùng điểm / DB chưa có cột.
    private int tiengiamdiem;

    public int getTiengiamdiem() {
        return tiengiamdiem;
    }

    public void setTiengiamdiem(int tiengiamdiem) {
        this.tiengiamdiem = tiengiamdiem;
    }

    private String magiamgiavc;
    private int tiengiamvc;
    private java.math.BigDecimal phiVanChuyenGoc;

    public String getMagiamgiavc() {
        return magiamgiavc;
    }

    public void setMagiamgiavc(String magiamgiavc) {
        this.magiamgiavc = magiamgiavc;
    }

    public int getTiengiamvc() {
        return tiengiamvc;
    }

    public void setTiengiamvc(int tiengiamvc) {
        this.tiengiamvc = tiengiamvc;
    }

    public java.math.BigDecimal getPhiVanChuyenGoc() {
        return phiVanChuyenGoc;
    }

    public void setPhiVanChuyenGoc(java.math.BigDecimal phiVanChuyenGoc) {
        this.phiVanChuyenGoc = phiVanChuyenGoc;
    }
}
