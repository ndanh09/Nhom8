package model;

import java.sql.Timestamp;
import java.util.List;

public class DoiTra {

    private int id;
    private int madonhang;
    private int matrangthai;
    private String makhachhang;
    private String lydo;
    private String trangthai;
    private String phanhoi;
    private Timestamp ngaytao;
    private Timestamp ngayxuly;
    private String masanpham;
    private String tensanpham;
    private String kichco;
    private int soluong;
    private int giaban;
    private String hinhthuc;
    private String masanphammoi;
    private String kichcomoi;
    private List<String[]> bienTheDoi;
    private Timestamp hantra;
    private String hinhanh;

    public DoiTra() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int madonhang) { this.madonhang = madonhang; }
    public int getMatrangthai() { return matrangthai; }
    public void setMatrangthai(int matrangthai) { this.matrangthai = matrangthai; }
    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String makhachhang) { this.makhachhang = makhachhang; }
    public String getLydo() { return lydo; }
    public void setLydo(String lydo) { this.lydo = lydo; }
    public String getTrangthai() { return trangthai; }
    public void setTrangthai(String trangthai) { this.trangthai = trangthai; }
    public String getPhanhoi() { return phanhoi; }
    public void setPhanhoi(String phanhoi) { this.phanhoi = phanhoi; }
    public Timestamp getNgaytao() { return ngaytao; }
    public void setNgaytao(Timestamp ngaytao) { this.ngaytao = ngaytao; }
    public Timestamp getNgayxuly() { return ngayxuly; }
    public void setNgayxuly(Timestamp ngayxuly) { this.ngayxuly = ngayxuly; }
    public String getMasanpham() { return masanpham; }
    public void setMasanpham(String masanpham) { this.masanpham = masanpham; }
    public String getTensanpham() { return tensanpham; }
    public void setTensanpham(String tensanpham) { this.tensanpham = tensanpham; }
    public String getKichco() { return kichco; }
    public void setKichco(String kichco) { this.kichco = kichco; }
    public int getSoluong() { return soluong; }
    public void setSoluong(int soluong) { this.soluong = soluong; }
    public int getGiaban() { return giaban; }
    public void setGiaban(int giaban) { this.giaban = giaban; }

    public String getHinhthuc() { return hinhthuc; }
    public void setHinhthuc(String hinhthuc) { this.hinhthuc = hinhthuc; }
    public String getMasanphammoi() { return masanphammoi; }
    public void setMasanphammoi(String masanphammoi) { this.masanphammoi = masanphammoi; }
    public String getKichcomoi() { return kichcomoi; }
    public void setKichcomoi(String kichcomoi) { this.kichcomoi = kichcomoi; }
    public List<String[]> getBienTheDoi() { return bienTheDoi; }
    public void setBienTheDoi(List<String[]> bienTheDoi) { this.bienTheDoi = bienTheDoi; }

    public Timestamp getHantra() { return hantra; }
    public void setHantra(Timestamp hantra) { this.hantra = hantra; }

    /** Tên file ảnh sản phẩm lỗi do khách chụp (xem qua /image/<tên file>); null với yêu cầu cũ. */
    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public boolean isDoiSanPham() {
        return "DOI_SAN_PHAM".equals(hinhthuc);
    }

    public long getThanhTien() {
        return (long) giaban * soluong;
    }

    // IN ÁO THEO YÊU CẦU: dòng hàng gốc (có tên / số / kiểu / màu / font in) để trang đổi trả hiện bản thiết kế
    private TrangThai dongIn;

    public TrangThai getDongIn() {
        return dongIn;
    }

    public void setDongIn(TrangThai dongIn) {
        this.dongIn = dongIn;
    }
}
