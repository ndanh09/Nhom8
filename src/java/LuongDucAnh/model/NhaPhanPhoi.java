package model;

import java.sql.Timestamp;

/**
 * Nhà phân phối áo (hãng Nike, Adidas, Puma...). Bảng "nhaphanphoi" (migration_nhaphanphoi.sql).
 *
 * Các cột thống kê (soDongKho, tongNhap, tongTon, soDongTonThap, soPhieuNhap, tongTienNhap) KHÔNG nằm trong
 * bảng: DAO tính từ bảng khohang / phieunhap đã liên kết bằng khóa ngoại manhaphanphoi.
 */
public class NhaPhanPhoi {

    public static final String HOP_TAC = "Hợp tác";
    public static final String TAM_NGUNG = "Tạm ngừng";

    private int manhaphanphoi;
    private String tennhaphanphoi;
    private String thuonghieu;
    private String quocgia;
    private String nguoilienhe;
    private String sodienthoai;
    private String email;
    private String diachi;
    private String website;
    private String ghichu;
    private String trangthai = HOP_TAC;
    private Timestamp ngaytao;
    private Timestamp ngaycapnhat;

    // ---- thống kê lấy từ kho hàng / phiếu nhập đã liên kết ----
    private int soDongKho;
    private int tongNhap;
    private int tongTon;
    private int soDongTonThap;
    private int soPhieuNhap;
    private long tongTienNhap;

    public NhaPhanPhoi() {
    }

    public boolean isHopTac() {
        return HOP_TAC.equals(trangthai);
    }

    public int getManhaphanphoi() {
        return manhaphanphoi;
    }

    public void setManhaphanphoi(int manhaphanphoi) {
        this.manhaphanphoi = manhaphanphoi;
    }

    public String getTennhaphanphoi() {
        return tennhaphanphoi;
    }

    public void setTennhaphanphoi(String tennhaphanphoi) {
        this.tennhaphanphoi = tennhaphanphoi;
    }

    public String getThuonghieu() {
        return thuonghieu;
    }

    public void setThuonghieu(String thuonghieu) {
        this.thuonghieu = thuonghieu;
    }

    public String getQuocgia() {
        return quocgia;
    }

    public void setQuocgia(String quocgia) {
        this.quocgia = quocgia;
    }

    public String getNguoilienhe() {
        return nguoilienhe;
    }

    public void setNguoilienhe(String nguoilienhe) {
        this.nguoilienhe = nguoilienhe;
    }

    public String getSodienthoai() {
        return sodienthoai;
    }

    public void setSodienthoai(String sodienthoai) {
        this.sodienthoai = sodienthoai;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getDiachi() {
        return diachi;
    }

    public void setDiachi(String diachi) {
        this.diachi = diachi;
    }

    public String getWebsite() {
        return website;
    }

    public void setWebsite(String website) {
        this.website = website;
    }

    public String getGhichu() {
        return ghichu;
    }

    public void setGhichu(String ghichu) {
        this.ghichu = ghichu;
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

    public Timestamp getNgaycapnhat() {
        return ngaycapnhat;
    }

    public void setNgaycapnhat(Timestamp ngaycapnhat) {
        this.ngaycapnhat = ngaycapnhat;
    }

    public int getSoDongKho() {
        return soDongKho;
    }

    public void setSoDongKho(int soDongKho) {
        this.soDongKho = soDongKho;
    }

    public int getTongNhap() {
        return tongNhap;
    }

    public void setTongNhap(int tongNhap) {
        this.tongNhap = tongNhap;
    }

    public int getTongTon() {
        return tongTon;
    }

    public void setTongTon(int tongTon) {
        this.tongTon = tongTon;
    }

    public int getSoDongTonThap() {
        return soDongTonThap;
    }

    public void setSoDongTonThap(int soDongTonThap) {
        this.soDongTonThap = soDongTonThap;
    }

    public int getSoPhieuNhap() {
        return soPhieuNhap;
    }

    public void setSoPhieuNhap(int soPhieuNhap) {
        this.soPhieuNhap = soPhieuNhap;
    }

    public long getTongTienNhap() {
        return tongTienNhap;
    }

    public void setTongTienNhap(long tongTienNhap) {
        this.tongTienNhap = tongTienNhap;
    }
}
