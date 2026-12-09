package model;

/**
 * 1 lần khách ĐẶT MUA áo thiết kế màu (dòng trangthai có motamau) - dùng cho "lịch sử thiết kế đã thực hiện".
 */
public class LichSuDonThietKe {

    private int matrangthai;
    private int madonhang;
    private String makhachhang;
    private String hoten;
    private int matkmau;
    private String tenthietke;
    private String masanpham;
    private String kichco;
    private int soluong;
    private int giaban;
    private int phimau;
    private String motamau;
    private int tinhtrang;
    private int trangthaimau;
    private String ghichumau;
    private String ngaymua;
    private String ngayduyet;

    public int getMatrangthai() { return matrangthai; }
    public void setMatrangthai(int v) { this.matrangthai = v; }
    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int v) { this.madonhang = v; }
    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String v) { this.makhachhang = v; }
    public String getHoten() { return hoten; }
    public void setHoten(String v) { this.hoten = v; }
    public int getMatkmau() { return matkmau; }
    public void setMatkmau(int v) { this.matkmau = v; }
    public String getTenthietke() { return tenthietke; }
    public void setTenthietke(String v) { this.tenthietke = v; }
    public String getMasanpham() { return masanpham; }
    public void setMasanpham(String v) { this.masanpham = v; }
    public String getKichco() { return kichco; }
    public void setKichco(String v) { this.kichco = v; }
    public int getSoluong() { return soluong; }
    public void setSoluong(int v) { this.soluong = v; }
    public int getGiaban() { return giaban; }
    public void setGiaban(int v) { this.giaban = v; }
    public int getPhimau() { return phimau; }
    public void setPhimau(int v) { this.phimau = v; }
    public String getMotamau() { return motamau; }
    public void setMotamau(String v) { this.motamau = v; }
    public int getTinhtrang() { return tinhtrang; }
    public void setTinhtrang(int v) { this.tinhtrang = v; }
    public int getTrangthaimau() { return trangthaimau; }
    public void setTrangthaimau(int v) { this.trangthaimau = v; }
    public String getGhichumau() { return ghichumau; }
    public void setGhichumau(String v) { this.ghichumau = v; }
    public String getNgaymua() { return ngaymua; }
    public void setNgaymua(String v) { this.ngaymua = v; }
    public String getNgayduyet() { return ngayduyet; }
    public void setNgayduyet(String v) { this.ngayduyet = v; }

    public int getThanhtien() { return giaban * soluong; }

    /** Bản chụp màu lúc khách đặt (để vẽ lại hình áo / áo 3D). */
    public MauAoChup getMauAo() { return MauAoChup.doc(motamau); }

    /** Trạng thái đơn hàng (cùng mã với trang Đơn hàng của khách). */
    public String getTenTinhTrang() {
        switch (tinhtrang) {
            case 0: return "Chờ xác nhận";
            case 5: return "Đã xác nhận";
            case 1: return "Đang giao";
            case 4: return "Đã giao - chờ khách xác nhận";
            case 2: return "Đã nhận";
            default: return "Đã hủy";
        }
    }

    public String getClassTinhTrang() {
        if (tinhtrang == 2) return "badge-top";
        if (tinhtrang == 0 || tinhtrang == 5 || tinhtrang == 1 || tinhtrang == 4) return "badge-pin";
        return "badge-hide";
    }

    /** Kết quả cửa hàng duyệt thiết kế: 0 chờ duyệt, 1 đã duyệt, 2 bị từ chối. */
    public String getTenDuyet() {
        switch (trangthaimau) {
            case 1: return "Đã duyệt";
            case 2: return "Bị từ chối";
            default: return "Chờ duyệt";
        }
    }

    public String getClassDuyet() {
        switch (trangthaimau) {
            case 1: return "badge-top";
            case 2: return "badge-hide";
            default: return "badge-muted";
        }
    }
}
