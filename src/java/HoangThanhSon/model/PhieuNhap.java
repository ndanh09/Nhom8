package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Phiếu nhập hàng (bảng phieunhap). Mỗi phiếu có nhiều dòng chi tiết (PhieuNhapChiTiet).
 * Ngày được giữ ở dạng chuỗi (yyyy-MM-dd / yyyy-MM-dd HH:mm) để JSP in thẳng, giống các model khác của dự án.
 */
public class PhieuNhap {

    private int maphieunhap;
    private String nhacungcap;
    private String ngaynhap;
    private String nguoinhap;     // email người lập phiếu
    private String ghichu;
    private int tongsoluong;
    private long tongtien;
    private String trangthai;     // "Hoàn tất" | "Đã hủy"
    private String ngaytao;
    private String ngayhuy;
    private String lydohuy;
    private List<PhieuNhapChiTiet> chitiet = new ArrayList<>();

    public PhieuNhap() {
    }

    public int getMaphieunhap() {
        return maphieunhap;
    }

    public void setMaphieunhap(int maphieunhap) {
        this.maphieunhap = maphieunhap;
    }

    public String getNhacungcap() {
        return nhacungcap;
    }

    public void setNhacungcap(String nhacungcap) {
        this.nhacungcap = nhacungcap;
    }

    public String getNgaynhap() {
        return ngaynhap;
    }

    public void setNgaynhap(String ngaynhap) {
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

    public String getNgaytao() {
        return ngaytao;
    }

    public void setNgaytao(String ngaytao) {
        this.ngaytao = ngaytao;
    }

    public String getNgayhuy() {
        return ngayhuy;
    }

    public void setNgayhuy(String ngayhuy) {
        this.ngayhuy = ngayhuy;
    }

    public String getLydohuy() {
        return lydohuy;
    }

    public void setLydohuy(String lydohuy) {
        this.lydohuy = lydohuy;
    }

    public List<PhieuNhapChiTiet> getChitiet() {
        return chitiet;
    }

    public void setChitiet(List<PhieuNhapChiTiet> chitiet) {
        this.chitiet = chitiet == null ? new ArrayList<>() : chitiet;
    }

    /** Phiếu còn hiệu lực (chưa hủy) - JSP dùng để quyết định hiện nút Hủy. */
    public boolean isHoanTat() {
        return "Hoàn tất".equals(trangthai);
    }
}
