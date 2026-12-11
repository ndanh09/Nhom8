package model;

import java.sql.Timestamp;

/** 1 dòng lịch sử vi phạm của tài khoản (bảng lichsu_vipham): cảnh cáo, khóa hoặc mở khóa. */
public class LichSuViPham {

    private int maLichSu;
    private String email;
    private String loai;            // CANH_CAO | KHOA | MO_KHOA
    private Integer lanCanhCao;
    private Integer maDanhGia;
    private Integer maBaoCao;
    private String lyDo;
    private String noiDungDanhGia;
    private String tenSanPham;
    private String nguoiXuLy;
    private String ghiChu;
    private Timestamp ngayTao;

    public boolean isCanhCao() {
        return "CANH_CAO".equals(loai);
    }

    public boolean isKhoa() {
        return "KHOA".equals(loai);
    }

    public boolean isMoKhoa() {
        return "MO_KHOA".equals(loai);
    }

    /** Tên hiển thị của loại sự kiện. */
    public String getLoaiText() {
        if (isCanhCao()) {
            return "Cảnh cáo" + (lanCanhCao == null ? "" : " lần " + lanCanhCao);
        }
        if (isKhoa()) {
            return "Khóa tài khoản";
        }
        if (isMoKhoa()) {
            return "Mở khóa tài khoản";
        }
        return loai;
    }

    public int getMaLichSu() { return maLichSu; }
    public void setMaLichSu(int v) { this.maLichSu = v; }

    public String getEmail() { return email; }
    public void setEmail(String v) { this.email = v; }

    public String getLoai() { return loai; }
    public void setLoai(String v) { this.loai = v; }

    public Integer getLanCanhCao() { return lanCanhCao; }
    public void setLanCanhCao(Integer v) { this.lanCanhCao = v; }

    public Integer getMaDanhGia() { return maDanhGia; }
    public void setMaDanhGia(Integer v) { this.maDanhGia = v; }

    public Integer getMaBaoCao() { return maBaoCao; }
    public void setMaBaoCao(Integer v) { this.maBaoCao = v; }

    public String getLyDo() { return lyDo; }
    public void setLyDo(String v) { this.lyDo = v; }

    public String getNoiDungDanhGia() { return noiDungDanhGia; }
    public void setNoiDungDanhGia(String v) { this.noiDungDanhGia = v; }

    public String getTenSanPham() { return tenSanPham; }
    public void setTenSanPham(String v) { this.tenSanPham = v; }

    public String getNguoiXuLy() { return nguoiXuLy; }
    public void setNguoiXuLy(String v) { this.nguoiXuLy = v; }

    public String getGhiChu() { return ghiChu; }
    public void setGhiChu(String v) { this.ghiChu = v; }

    public Timestamp getNgayTao() { return ngayTao; }
    public void setNgayTao(Timestamp v) { this.ngayTao = v; }
}
