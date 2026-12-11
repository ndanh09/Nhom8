package NguyenXuanLoc.model;

import java.sql.Timestamp;

public class LichSuDiem {

    private int id;
    private String makhachhang;
    private Integer madonhang;
    private Integer matrangthai;
    private String loai;
    private int soDiem;
    private Timestamp ngay;
    private String ghiChu;

    public LichSuDiem() {
    }

    public LichSuDiem(int id, String makhachhang, Integer madonhang, Integer matrangthai,
                      String loai, int soDiem, Timestamp ngay, String ghiChu) {
        this.id = id;
        this.makhachhang = makhachhang;
        this.madonhang = madonhang;
        this.matrangthai = matrangthai;
        this.loai = loai;
        this.soDiem = soDiem;
        this.ngay = ngay;
        this.ghiChu = ghiChu;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getMakhachhang() {
        return makhachhang;
    }

    public void setMakhachhang(String makhachhang) {
        this.makhachhang = makhachhang;
    }

    public Integer getMadonhang() {
        return madonhang;
    }

    public void setMadonhang(Integer madonhang) {
        this.madonhang = madonhang;
    }

    public Integer getMatrangthai() {
        return matrangthai;
    }

    public void setMatrangthai(Integer matrangthai) {
        this.matrangthai = matrangthai;
    }

    public String getLoai() {
        return loai;
    }

    public void setLoai(String loai) {
        this.loai = loai;
    }

    public int getSoDiem() {
        return soDiem;
    }

    public void setSoDiem(int soDiem) {
        this.soDiem = soDiem;
    }

    public Timestamp getNgay() {
        return ngay;
    }

    public void setNgay(Timestamp ngay) {
        this.ngay = ngay;
    }

    public String getGhiChu() {
        return ghiChu;
    }

    public void setGhiChu(String ghiChu) {
        this.ghiChu = ghiChu;
    }
}
