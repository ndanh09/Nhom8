package model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Phiếu kiểm tra chất lượng đầu ra của 1 đơn hàng (bảng kiemtra_chatluong), kèm thông tin đơn
 * (lấy từ donhang + trangthai) để hiển thị ở trang admin /quanlychatluongdaura.
 * makiemtra = 0 nghĩa là đơn này CHƯA được kiểm tra (chưa có phiếu).
 */
public class KiemTraChatLuong {

    public static final String DAT = "Đạt";
    public static final String KHONG_DAT = "Không đạt";
    public static final String CHUA_XU_LY = "Chưa xử lý";
    public static final String DA_XU_LY = "Đã xử lý";

    // ---- phiếu kiểm tra ----
    private int makiemtra;
    private int madonhang;
    private String ketqua;
    private boolean dungmau = true;
    private boolean dungsize = true;
    private boolean dusoluong = true;
    private boolean ngoaiquantot = true;
    private boolean temphukien = true;
    private boolean donggoitot = true;
    private String ghichu;
    private String nguoikiemtra;
    private Timestamp ngaykiemtra;
    private int solankiemtra;
    private String huongxuly;
    private String trangthaixuly;
    private Timestamp ngayxuly;

    // ---- thông tin đơn hàng ----
    private String hoten;
    private String sodienthoai;
    private String tinhthanh;
    private Timestamp ngaydat;
    private int sodong;            // số dòng sản phẩm (chưa hủy)
    private int tongsoluong;       // tổng số lượng (chưa hủy)
    private long tongtien;         // tổng tiền các dòng chưa hủy
    private String tinhtrangdon;   // Chờ xác nhận / Đã xác nhận / Đang giao / Đã giao / Đã nhận

    public KiemTraChatLuong() {
    }

    /** Đơn đã có phiếu kiểm tra. */
    public boolean isDaKiemTra() {
        return makiemtra > 0;
    }

    public boolean isDat() {
        return DAT.equals(ketqua);
    }

    public boolean isKhongDat() {
        return KHONG_DAT.equals(ketqua);
    }

    /** Không đạt và còn chờ xử lý. */
    public boolean isCanXuLy() {
        return isKhongDat() && CHUA_XU_LY.equals(trangthaixuly);
    }

    /** Tên các tiêu chí bị lỗi (rỗng nếu đạt hết hoặc chưa kiểm tra). */
    public List<String> getDanhSachLoi() {
        List<String> ds = new ArrayList<>();
        if (!isDaKiemTra()) {
            return ds;
        }
        if (!dungmau) { ds.add("Sai mẫu/mã"); }
        if (!dungsize) { ds.add("Sai size"); }
        if (!dusoluong) { ds.add("Thiếu số lượng"); }
        if (!ngoaiquantot) { ds.add("Lỗi ngoại quan"); }
        if (!temphukien) { ds.add("Thiếu tem/phụ kiện"); }
        if (!donggoitot) { ds.add("Đóng gói chưa đạt"); }
        return ds;
    }

    public int getMakiemtra() { return makiemtra; }
    public void setMakiemtra(int makiemtra) { this.makiemtra = makiemtra; }

    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int madonhang) { this.madonhang = madonhang; }

    public String getKetqua() { return ketqua; }
    public void setKetqua(String ketqua) { this.ketqua = ketqua; }

    public boolean isDungmau() { return dungmau; }
    public void setDungmau(boolean dungmau) { this.dungmau = dungmau; }

    public boolean isDungsize() { return dungsize; }
    public void setDungsize(boolean dungsize) { this.dungsize = dungsize; }

    public boolean isDusoluong() { return dusoluong; }
    public void setDusoluong(boolean dusoluong) { this.dusoluong = dusoluong; }

    public boolean isNgoaiquantot() { return ngoaiquantot; }
    public void setNgoaiquantot(boolean ngoaiquantot) { this.ngoaiquantot = ngoaiquantot; }

    public boolean isTemphukien() { return temphukien; }
    public void setTemphukien(boolean temphukien) { this.temphukien = temphukien; }

    public boolean isDonggoitot() { return donggoitot; }
    public void setDonggoitot(boolean donggoitot) { this.donggoitot = donggoitot; }

    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }

    public String getNguoikiemtra() { return nguoikiemtra; }
    public void setNguoikiemtra(String nguoikiemtra) { this.nguoikiemtra = nguoikiemtra; }

    public Timestamp getNgaykiemtra() { return ngaykiemtra; }
    public void setNgaykiemtra(Timestamp ngaykiemtra) { this.ngaykiemtra = ngaykiemtra; }

    public int getSolankiemtra() { return solankiemtra; }
    public void setSolankiemtra(int solankiemtra) { this.solankiemtra = solankiemtra; }

    public String getHuongxuly() { return huongxuly; }
    public void setHuongxuly(String huongxuly) { this.huongxuly = huongxuly; }

    public String getTrangthaixuly() { return trangthaixuly; }
    public void setTrangthaixuly(String trangthaixuly) { this.trangthaixuly = trangthaixuly; }

    public Timestamp getNgayxuly() { return ngayxuly; }
    public void setNgayxuly(Timestamp ngayxuly) { this.ngayxuly = ngayxuly; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public String getSodienthoai() { return sodienthoai; }
    public void setSodienthoai(String sodienthoai) { this.sodienthoai = sodienthoai; }

    public String getTinhthanh() { return tinhthanh; }
    public void setTinhthanh(String tinhthanh) { this.tinhthanh = tinhthanh; }

    public Timestamp getNgaydat() { return ngaydat; }
    public void setNgaydat(Timestamp ngaydat) { this.ngaydat = ngaydat; }

    public int getSodong() { return sodong; }
    public void setSodong(int sodong) { this.sodong = sodong; }

    public int getTongsoluong() { return tongsoluong; }
    public void setTongsoluong(int tongsoluong) { this.tongsoluong = tongsoluong; }

    public long getTongtien() { return tongtien; }
    public void setTongtien(long tongtien) { this.tongtien = tongtien; }

    public String getTinhtrangdon() { return tinhtrangdon; }
    public void setTinhtrangdon(String tinhtrangdon) { this.tinhtrangdon = tinhtrangdon; }
}
