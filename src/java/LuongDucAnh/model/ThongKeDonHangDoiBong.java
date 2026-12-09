package model;

public class ThongKeDonHangDoiBong {

    private String tenDoi;
    private int tongDon;
    private int donThanhCong;   // đơn khách đã nhận (tinhtrang = 2)
    private int donDangXuLy;    // chờ xác nhận / đang giao / đã giao chờ khách nhận (0, 1, 4)
    private int donHuy;         // đơn đã hủy (tinhtrang = 3)
    private int soLuongSanPham; // tổng số lượng sản phẩm của các đơn KHÔNG bị hủy
    private long doanhThu;      // doanh thu của các đơn thành công (giống cách tính ở trang Doanh thu)
    private double tyLeDon;     // % so với tổng số đơn của tất cả đội (0..100)

    public ThongKeDonHangDoiBong() {
    }

    public ThongKeDonHangDoiBong(String tenDoi) {
        this.tenDoi = tenDoi;
    }

    public String getTenDoi() {
        return tenDoi;
    }

    public void setTenDoi(String tenDoi) {
        this.tenDoi = tenDoi;
    }

    public int getTongDon() {
        return tongDon;
    }

    public void setTongDon(int tongDon) {
        this.tongDon = tongDon;
    }

    public int getDonThanhCong() {
        return donThanhCong;
    }

    public void setDonThanhCong(int donThanhCong) {
        this.donThanhCong = donThanhCong;
    }

    public int getDonDangXuLy() {
        return donDangXuLy;
    }

    public void setDonDangXuLy(int donDangXuLy) {
        this.donDangXuLy = donDangXuLy;
    }

    public int getDonHuy() {
        return donHuy;
    }

    public void setDonHuy(int donHuy) {
        this.donHuy = donHuy;
    }

    public int getSoLuongSanPham() {
        return soLuongSanPham;
    }

    public void setSoLuongSanPham(int soLuongSanPham) {
        this.soLuongSanPham = soLuongSanPham;
    }

    public long getDoanhThu() {
        return doanhThu;
    }

    public void setDoanhThu(long doanhThu) {
        this.doanhThu = doanhThu;
    }

    public double getTyLeDon() {
        return tyLeDon;
    }

    public void setTyLeDon(double tyLeDon) {
        this.tyLeDon = tyLeDon;
    }
}

