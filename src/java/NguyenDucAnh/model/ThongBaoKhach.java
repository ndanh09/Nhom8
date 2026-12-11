package model;

import java.sql.Timestamp;

/** 1 thông báo hiển thị trong tài khoản khách hàng (bảng thongbao_khachhang). */
public class ThongBaoKhach {

    private int maThongBao;
    private String email;
    private String loai;        // CANH_CAO | KHOA_TAI_KHOAN | MO_KHOA | HE_THONG
    private String tieuDe;
    private String noiDung;
    private Integer maDanhGia;
    private boolean daDoc;
    private Timestamp ngayTao;

    public boolean isCanhCao() {
        return "CANH_CAO".equals(loai);
    }

    public boolean isKhoa() {
        return "KHOA_TAI_KHOAN".equals(loai);
    }

    public boolean isMoKhoa() {
        return "MO_KHOA".equals(loai);
    }

    public int getMaThongBao() { return maThongBao; }
    public void setMaThongBao(int v) { this.maThongBao = v; }

    public String getEmail() { return email; }
    public void setEmail(String v) { this.email = v; }

    public String getLoai() { return loai; }
    public void setLoai(String v) { this.loai = v; }

    public String getTieuDe() { return tieuDe; }
    public void setTieuDe(String v) { this.tieuDe = v; }

    public String getNoiDung() { return noiDung; }
    public void setNoiDung(String v) { this.noiDung = v; }

    public Integer getMaDanhGia() { return maDanhGia; }
    public void setMaDanhGia(Integer v) { this.maDanhGia = v; }

    public boolean isDaDoc() { return daDoc; }
    public void setDaDoc(boolean v) { this.daDoc = v; }

    public Timestamp getNgayTao() { return ngayTao; }
    public void setNgayTao(Timestamp v) { this.ngayTao = v; }
}
