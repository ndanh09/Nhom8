package model;

import java.sql.Timestamp;

/** Một bình luận dưới đánh giá; có thể là TRẢ LỜI một bình luận khác (maBinhLuanCha != null). */
public class BinhLuan {

    private int maBinhLuan;
    private int maDanhGia;
    private Integer maBinhLuanCha;
    private String maKhachHang;
    private String tenKhachHang;
    private String tenNguoiDuocTraLoi;
    private String noiDung;
    private Timestamp ngay;
    /** Cấp lồng nhau: 0 = bình luận gốc, 1 = trả lời, ... (JSP chỉ thụt vào tối đa 2 cấp). */
    private int capDo;
    private boolean laCuaToi;

    public int getMaBinhLuan() { return maBinhLuan; }
    public void setMaBinhLuan(int maBinhLuan) { this.maBinhLuan = maBinhLuan; }
    public int getMaDanhGia() { return maDanhGia; }
    public void setMaDanhGia(int maDanhGia) { this.maDanhGia = maDanhGia; }
    public Integer getMaBinhLuanCha() { return maBinhLuanCha; }
    public void setMaBinhLuanCha(Integer maBinhLuanCha) { this.maBinhLuanCha = maBinhLuanCha; }
    public String getMaKhachHang() { return maKhachHang; }
    public void setMaKhachHang(String maKhachHang) { this.maKhachHang = maKhachHang; }
    public String getTenKhachHang() { return tenKhachHang; }
    public void setTenKhachHang(String tenKhachHang) { this.tenKhachHang = tenKhachHang; }
    public String getTenNguoiDuocTraLoi() { return tenNguoiDuocTraLoi; }
    public void setTenNguoiDuocTraLoi(String tenNguoiDuocTraLoi) { this.tenNguoiDuocTraLoi = tenNguoiDuocTraLoi; }
    public String getNoiDung() { return noiDung; }
    public void setNoiDung(String noiDung) { this.noiDung = noiDung; }
    public Timestamp getNgay() { return ngay; }
    public void setNgay(Timestamp ngay) { this.ngay = ngay; }
    public int getCapDo() { return capDo; }
    public void setCapDo(int capDo) { this.capDo = capDo; }
    public boolean isLaCuaToi() { return laCuaToi; }
    public void setLaCuaToi(boolean laCuaToi) { this.laCuaToi = laCuaToi; }
    /** Cấp hiển thị (thụt vào) tối đa 2 để giao diện không bị lệch khi trả lời nhiều tầng. */
    public int getCapHienThi() { return Math.min(capDo, 2); }
}
