package model;

import java.sql.Date;
import java.sql.Timestamp;

/** Một phiếu nhập hàng (bảng phieunhap) của nhà phân phối, hiện ở trang chi tiết nhà phân phối. */
public class PhieuNhapNhaPhanPhoi {

    private int maphieunhap;
    private Date ngaynhap;
    private String nguoinhap;
    private String ghichu;
    private int tongsoluong;
    private long tongtien;
    private String trangthai;
    private Timestamp ngaytao;

    public PhieuNhapNhaPhanPhoi() {
    }

    public boolean isDaHuy() {
        return "Đã hủy".equals(trangthai);
    }

    public int getMaphieunhap() {
        return maphieunhap;
    }

    public void setMaphieunhap(int maphieunhap) {
        this.maphieunhap = maphieunhap;
    }

    public Date getNgaynhap() {
        return ngaynhap;
    }

    public void setNgaynhap(Date ngaynhap) {
        this.ngaynhap = ngaynhap;
    }

    public String getNguoinhap() {
        return nguoinhap;
    }

    public void setNguoinhap(String nguoinhap) {
        this.nguoinhap = nguoinhap;
    }

    public String getGhichu() {
        return ghichu;
    }

    public void setGhichu(String ghichu) {
        this.ghichu = ghichu;
    }

    public int getTongsoluong() {
        return tongsoluong;
    }

    public void setTongsoluong(int tongsoluong) {
        this.tongsoluong = tongsoluong;
    }

    public long getTongtien() {
        return tongtien;
    }

    public void setTongtien(long tongtien) {
        this.tongtien = tongtien;
    }

    public String getTrangthai() {
        return trangthai;
    }

    public void setTrangthai(String trangthai) {
        this.trangthai = trangthai;
    }

    public Timestamp getNgaytao() {
        return ngaytao;
    }

    public void setNgaytao(Timestamp ngaytao) {
        this.ngaytao = ngaytao;
    }
}
