package model;

import java.sql.Date;

public class QuaTangKem {
    private int id;
    private String tenQua;
    private String moTa;
    private int soLuongTon;
    private int giaTri;
    private int donHangToiThieu;
    private int soLuongMuaToiThieu;
    private Date ngayBatDau;
    private Date ngayKetThuc;
    private boolean trangThai;
    private Date ngayTao;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTenQua() { return tenQua; }
    public void setTenQua(String tenQua) { this.tenQua = tenQua; }
    public String getMoTa() { return moTa; }
    public void setMoTa(String moTa) { this.moTa = moTa; }
    public int getSoLuongTon() { return soLuongTon; }
    public void setSoLuongTon(int soLuongTon) { this.soLuongTon = soLuongTon; }
    public int getGiaTri() { return giaTri; }
    public void setGiaTri(int giaTri) { this.giaTri = giaTri; }
    public int getDonHangToiThieu() { return donHangToiThieu; }
    public void setDonHangToiThieu(int donHangToiThieu) { this.donHangToiThieu = donHangToiThieu; }
    public int getSoLuongMuaToiThieu() { return soLuongMuaToiThieu; }
    public void setSoLuongMuaToiThieu(int soLuongMuaToiThieu) { this.soLuongMuaToiThieu = soLuongMuaToiThieu; }
    public Date getNgayBatDau() { return ngayBatDau; }
    public void setNgayBatDau(Date ngayBatDau) { this.ngayBatDau = ngayBatDau; }
    public Date getNgayKetThuc() { return ngayKetThuc; }
    public void setNgayKetThuc(Date ngayKetThuc) { this.ngayKetThuc = ngayKetThuc; }
    public boolean isTrangThai() { return trangThai; }
    public void setTrangThai(boolean trangThai) { this.trangThai = trangThai; }
    public Date getNgayTao() { return ngayTao; }
    public void setNgayTao(Date ngayTao) { this.ngayTao = ngayTao; }
}
