package model;

import java.text.SimpleDateFormat;
import java.util.Date;

/** Một dòng lịch sử cập nhật của vận đơn (bảng dbo.vandon_lichsu). */
public class VanDonLichSu {

    private String trangthai;
    private String ghichu;
    private Date thoigian;
    private String nguoi;

    public String getTrangthai() { return trangthai; }
    public void setTrangthai(String trangthai) { this.trangthai = trangthai; }
    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }
    public Date getThoigian() { return thoigian; }
    public void setThoigian(Date thoigian) { this.thoigian = thoigian; }
    public String getNguoi() { return nguoi; }
    public void setNguoi(String nguoi) { this.nguoi = nguoi; }

    public String getTrangThaiText() {
        return VanDon.tenTrangThai(trangthai);
    }

    public String getThoiGianText() {
        return thoigian == null ? "" : new SimpleDateFormat("dd/MM/yyyy HH:mm").format(thoigian);
    }
}
