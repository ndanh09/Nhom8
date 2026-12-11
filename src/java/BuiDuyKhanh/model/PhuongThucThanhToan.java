package model;

/** Ngân hàng nhận tiền thanh toán online (bảng cauhinh_thanhtoan_online). */
public class PhuongThucThanhToan {

    private String maphuongthuc;
    private String tenphuongthuc;
    private boolean bat;
    private String thongtin;
    private int thutu;
    private String tenchutk;
    private String sotaikhoan;
    private String anhqr;

    public PhuongThucThanhToan() {
    }

    public String getMaphuongthuc() { return maphuongthuc; }
    public void setMaphuongthuc(String maphuongthuc) { this.maphuongthuc = maphuongthuc; }

    public String getTenphuongthuc() { return tenphuongthuc; }
    public void setTenphuongthuc(String tenphuongthuc) { this.tenphuongthuc = tenphuongthuc; }

    public boolean isBat() { return bat; }
    public void setBat(boolean bat) { this.bat = bat; }

    public String getThongtin() { return thongtin; }
    public void setThongtin(String thongtin) { this.thongtin = thongtin; }

    public int getThutu() { return thutu; }
    public void setThutu(int thutu) { this.thutu = thutu; }

    public String getTenchutk() { return tenchutk; }
    public void setTenchutk(String tenchutk) { this.tenchutk = tenchutk; }

    public String getSotaikhoan() { return sotaikhoan; }
    public void setSotaikhoan(String sotaikhoan) { this.sotaikhoan = sotaikhoan; }

    /** Tên file ảnh QR nằm trong web/image (hiển thị qua /image/&lt;tên file&gt;). */
    public String getAnhqr() { return anhqr; }
    public void setAnhqr(String anhqr) { this.anhqr = anhqr; }
}
