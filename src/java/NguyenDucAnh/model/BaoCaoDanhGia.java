package model;

import java.sql.Timestamp;

/**
 * 1 báo cáo "đánh giá không phù hợp" (bảng baocao_danhgia) cùng dữ liệu ghép từ đánh giá bị báo cáo,
 * tài khoản người viết và tài khoản người báo cáo - chỉ để hiển thị cho Admin.
 */
public class BaoCaoDanhGia {

    // ---- Bảng baocao_danhgia ----
    private int maBaoCao;
    private int maDanhGia;
    private String emailNguoiBaoCao;
    private String emailNguoiViet;      // bản chụp lúc báo cáo, dùng để đối chiếu khi xử lý
    private String lyDo;
    private String moTaThem;
    private String trangThai;
    private Timestamp ngayBaoCao;
    private Timestamp ngayXuLy;
    private String nguoiXuLy;
    private String ghiChuXuLy;
    private Integer soLanCanhCao;       // lần cảnh cáo mà báo cáo này đã cộng (null = không cộng)

    // ---- Đánh giá bị báo cáo ----
    private Integer soSao;
    private String noiDungDanhGia;
    private boolean danhGiaHienThi;
    private boolean danhGiaViPham;
    private Timestamp ngayDanhGia;
    private Integer maDonHang;
    private String maGoc;
    private String maSanPhamDaiDien;
    private String tenSanPham;
    private String hinhAnh;
    private String emailTrongDanhGia;   // danhgia.makhachhang hiện tại (đối chiếu với emailNguoiViet)

    // ---- Tài khoản người viết ----
    private String tenNguoiViet;
    private String sdtNguoiViet;
    private boolean coTaiKhoanNguoiViet;
    private String trangThaiTaiKhoanViet;
    private int soCanhCaoNguoiViet;
    private Timestamp ngayKhoa;
    private String lyDoKhoa;

    // ---- Người báo cáo ----
    private String tenNguoiBaoCao;

    // ---- Khác ----
    private int soBaoCaoKhac;           // số báo cáo khác cùng nhắm vào đánh giá này

    public boolean isChoXuLy() {
        return "Chờ xử lý".equals(trangThai);
    }

    public boolean isDaXacNhan() {
        return "Đã xác nhận vi phạm".equals(trangThai);
    }

    public boolean isDaTuChoi() {
        return "Đã từ chối".equals(trangThai);
    }

    public boolean isDaKhoa() {
        return "Đã khóa".equals(trangThaiTaiKhoanViet);
    }

    public boolean isCoSao() {
        return soSao != null;
    }

    public boolean isCoNoiDung() {
        return noiDungDanhGia != null && !noiDungDanhGia.trim().isEmpty();
    }

    /** Email người viết lúc báo cáo có khớp với chủ đánh giá và tài khoản hiện tại không (không phân biệt hoa thường). */
    public boolean isEmailKhop() {
        return emailNguoiViet != null && emailTrongDanhGia != null && coTaiKhoanNguoiViet
                && emailNguoiViet.trim().equalsIgnoreCase(emailTrongDanhGia.trim());
    }

    public int getMaBaoCao() { return maBaoCao; }
    public void setMaBaoCao(int v) { this.maBaoCao = v; }

    public int getMaDanhGia() { return maDanhGia; }
    public void setMaDanhGia(int v) { this.maDanhGia = v; }

    public String getEmailNguoiBaoCao() { return emailNguoiBaoCao; }
    public void setEmailNguoiBaoCao(String v) { this.emailNguoiBaoCao = v; }

    public String getEmailNguoiViet() { return emailNguoiViet; }
    public void setEmailNguoiViet(String v) { this.emailNguoiViet = v; }

    public String getLyDo() { return lyDo; }
    public void setLyDo(String v) { this.lyDo = v; }

    public String getMoTaThem() { return moTaThem; }
    public void setMoTaThem(String v) { this.moTaThem = v; }

    public String getTrangThai() { return trangThai; }
    public void setTrangThai(String v) { this.trangThai = v; }

    public Timestamp getNgayBaoCao() { return ngayBaoCao; }
    public void setNgayBaoCao(Timestamp v) { this.ngayBaoCao = v; }

    public Timestamp getNgayXuLy() { return ngayXuLy; }
    public void setNgayXuLy(Timestamp v) { this.ngayXuLy = v; }

    public String getNguoiXuLy() { return nguoiXuLy; }
    public void setNguoiXuLy(String v) { this.nguoiXuLy = v; }

    public String getGhiChuXuLy() { return ghiChuXuLy; }
    public void setGhiChuXuLy(String v) { this.ghiChuXuLy = v; }

    public Integer getSoLanCanhCao() { return soLanCanhCao; }
    public void setSoLanCanhCao(Integer v) { this.soLanCanhCao = v; }

    public Integer getSoSao() { return soSao; }
    public void setSoSao(Integer v) { this.soSao = v; }

    public String getNoiDungDanhGia() { return noiDungDanhGia; }
    public void setNoiDungDanhGia(String v) { this.noiDungDanhGia = v; }

    public boolean isDanhGiaHienThi() { return danhGiaHienThi; }
    public void setDanhGiaHienThi(boolean v) { this.danhGiaHienThi = v; }

    public boolean isDanhGiaViPham() { return danhGiaViPham; }
    public void setDanhGiaViPham(boolean v) { this.danhGiaViPham = v; }

    public Timestamp getNgayDanhGia() { return ngayDanhGia; }
    public void setNgayDanhGia(Timestamp v) { this.ngayDanhGia = v; }

    public Integer getMaDonHang() { return maDonHang; }
    public void setMaDonHang(Integer v) { this.maDonHang = v; }

    public String getMaGoc() { return maGoc; }
    public void setMaGoc(String v) { this.maGoc = v; }

    public String getMaSanPhamDaiDien() { return maSanPhamDaiDien; }
    public void setMaSanPhamDaiDien(String v) { this.maSanPhamDaiDien = v; }

    public String getTenSanPham() { return tenSanPham; }
    public void setTenSanPham(String v) { this.tenSanPham = v; }

    public String getHinhAnh() { return hinhAnh; }
    public void setHinhAnh(String v) { this.hinhAnh = v; }

    public String getEmailTrongDanhGia() { return emailTrongDanhGia; }
    public void setEmailTrongDanhGia(String v) { this.emailTrongDanhGia = v; }

    public String getTenNguoiViet() { return tenNguoiViet; }
    public void setTenNguoiViet(String v) { this.tenNguoiViet = v; }

    public String getSdtNguoiViet() { return sdtNguoiViet; }
    public void setSdtNguoiViet(String v) { this.sdtNguoiViet = v; }

    public boolean isCoTaiKhoanNguoiViet() { return coTaiKhoanNguoiViet; }
    public void setCoTaiKhoanNguoiViet(boolean v) { this.coTaiKhoanNguoiViet = v; }

    public String getTrangThaiTaiKhoanViet() { return trangThaiTaiKhoanViet; }
    public void setTrangThaiTaiKhoanViet(String v) { this.trangThaiTaiKhoanViet = v; }

    public int getSoCanhCaoNguoiViet() { return soCanhCaoNguoiViet; }
    public void setSoCanhCaoNguoiViet(int v) { this.soCanhCaoNguoiViet = v; }

    public Timestamp getNgayKhoa() { return ngayKhoa; }
    public void setNgayKhoa(Timestamp v) { this.ngayKhoa = v; }

    public String getLyDoKhoa() { return lyDoKhoa; }
    public void setLyDoKhoa(String v) { this.lyDoKhoa = v; }

    public String getTenNguoiBaoCao() { return tenNguoiBaoCao; }
    public void setTenNguoiBaoCao(String v) { this.tenNguoiBaoCao = v; }

    public int getSoBaoCaoKhac() { return soBaoCaoKhac; }
    public void setSoBaoCaoKhac(int v) { this.soBaoCaoKhac = v; }
}
