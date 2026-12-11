package model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * Bài đăng giới thiệu sản phẩm. Admin quản lý ở /quanlybaidang.
 *
 * Chỗ hiển thị (độc lập với nhau, có thể chọn nhiều hoặc không chọn):
 *  - hienTrangChu : khối "Bài viết giới thiệu" ở trang chủ
 *  - hienSanPham  : khối "Bài viết giới thiệu" ở trang sản phẩm (danh sách)
 *  - dsSanPham    : trang chi tiết của từng sản phẩm được gắn (theo TÊN sản phẩm, mọi size)
 * Chỉ bài có dang = true (đã đăng) khách mới thấy; dang = false là nháp.
 */
public class BaiDang {

    private int id;
    private String tieude;
    private String tomtat;
    private String noidung;
    private String hinhanh;
    private boolean dang;
    private boolean hienTrangChu;
    private boolean hienSanPham;
    private int thutu;
    private Timestamp ngaytao;
    private Timestamp ngaycapnhat;
    private List<String> dsSanPham = new ArrayList<>();   // tên các sản phẩm được gắn
    private int soSanPham;                                // dùng cho bảng danh sách ở trang admin

    public BaiDang() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTieude() { return tieude; }
    public void setTieude(String tieude) { this.tieude = tieude; }

    public String getTomtat() { return tomtat; }
    public void setTomtat(String tomtat) { this.tomtat = tomtat; }

    public String getNoidung() { return noidung; }
    public void setNoidung(String noidung) { this.noidung = noidung; }

    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public boolean isDang() { return dang; }
    public void setDang(boolean dang) { this.dang = dang; }

    public boolean isHienTrangChu() { return hienTrangChu; }
    public void setHienTrangChu(boolean hienTrangChu) { this.hienTrangChu = hienTrangChu; }

    public boolean isHienSanPham() { return hienSanPham; }
    public void setHienSanPham(boolean hienSanPham) { this.hienSanPham = hienSanPham; }

    public int getThutu() { return thutu; }
    public void setThutu(int thutu) { this.thutu = thutu; }

    public Timestamp getNgaytao() { return ngaytao; }
    public void setNgaytao(Timestamp ngaytao) { this.ngaytao = ngaytao; }

    public Timestamp getNgaycapnhat() { return ngaycapnhat; }
    public void setNgaycapnhat(Timestamp ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }

    public List<String> getDsSanPham() { return dsSanPham; }
    public void setDsSanPham(List<String> dsSanPham) {
        this.dsSanPham = dsSanPham == null ? new ArrayList<String>() : dsSanPham;
    }

    public int getSoSanPham() { return soSanPham; }
    public void setSoSanPham(int soSanPham) { this.soSanPham = soSanPham; }

    /** Có ảnh bìa hay không (bài đăng cho phép không có ảnh). */
    public boolean isCoAnh() {
        return hinhanh != null && !hinhanh.trim().isEmpty();
    }

    /** Tóm tắt để hiện trên thẻ: dùng "tomtat" nếu có, không thì cắt đầu phần nội dung (~160 ký tự). */
    public String getTomTatHienThi() {
        if (tomtat != null && !tomtat.trim().isEmpty()) {
            return tomtat.trim();
        }
        if (noidung == null) {
            return "";
        }
        String s = noidung.replaceAll("\\s+", " ").trim();
        return s.length() > 160 ? s.substring(0, 157).trim() + "..." : s;
    }

    /** Bài này có gắn vào sản phẩm tên "ten" không (dùng để tick sẵn ô chọn ở form sửa). */
    public boolean isGanSanPham(String ten) {
        return ten != null && dsSanPham.contains(ten);
    }
}
