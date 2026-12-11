package model;

import java.sql.Timestamp;

/** Một dòng kho (bảng khohang) kèm tên + size áo lấy từ bảng nguoiban, dùng trong trang chi tiết nhà phân phối. */
public class KhoNhaPhanPhoi {

    private int makho;
    private String masanpham;
    private String tensanpham;
    private String kichco;
    private int soluongnhap;
    private int soluongton;
    private String vitri;
    private Timestamp ngaynhapkho;
    private String nhacungcap;
    private int manhaphanphoi;

    public KhoNhaPhanPhoi() {
    }

    public boolean isTonThap() {
        return soluongton < NGUONG_TON_THAP;
    }

    /** Cùng ngưỡng với trang Quản lý kho hàng (SL tồn dưới mức này hiện nhãn đỏ). */
    public static final int NGUONG_TON_THAP = 10;

    public int getMakho() {
        return makho;
    }

    public void setMakho(int makho) {
        this.makho = makho;
    }

    public String getMasanpham() {
        return masanpham;
    }

    public void setMasanpham(String masanpham) {
        this.masanpham = masanpham;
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

    public int getSoluongnhap() {
        return soluongnhap;
    }

    public void setSoluongnhap(int soluongnhap) {
        this.soluongnhap = soluongnhap;
    }

    public int getSoluongton() {
        return soluongton;
    }

    public void setSoluongton(int soluongton) {
        this.soluongton = soluongton;
    }

    public String getVitri() {
        return vitri;
    }

    public void setVitri(String vitri) {
        this.vitri = vitri;
    }

    public Timestamp getNgaynhapkho() {
        return ngaynhapkho;
    }

    public void setNgaynhapkho(Timestamp ngaynhapkho) {
        this.ngaynhapkho = ngaynhapkho;
    }

    public String getNhacungcap() {
        return nhacungcap;
    }

    public void setNhacungcap(String nhacungcap) {
        this.nhacungcap = nhacungcap;
    }

    public int getManhaphanphoi() {
        return manhaphanphoi;
    }

    public void setManhaphanphoi(int manhaphanphoi) {
        this.manhaphanphoi = manhaphanphoi;
    }
}
