package model;

import java.util.ArrayList;
import java.util.List;

/**
 * 1 sản phẩm (áo) trong chức năng SO SÁNH.
 *
 * Trong DB mỗi size là 1 dòng bảng nguoidung (vd mu1-M, mu1-L). Ở đây các dòng cùng mã gốc
 * (mu1) được gom lại thành 1 sản phẩm, kèm danh sách tồn kho theo từng size.
 *
 * TRẠNG THÁI KINH DOANH khác với TỒN KHO từng size:
 *  - NGUNG_BAN : mọi size đều ở trạng thái "Ngừng bán" ('0').
 *  - HET_HANG  : còn kinh doanh nhưng TẤT CẢ size đang kinh doanh đều có tồn kho = 0.
 *  - CON_HANG  : còn kinh doanh và ít nhất 1 size còn tồn kho.
 * Tức là 1 size hết không làm cả sản phẩm "hết hàng".
 */
public class SoSanhSanPham {

    public static final int CON_HANG = 1;
    public static final int HET_HANG = 2;
    public static final int NGUNG_BAN = 0;

    /** Tồn kho của 1 size. */
    public static class SizeTon {

        private String kichCo;
        private String maSanPham;      // mã đầy đủ của size (vd mu1-M) - dùng khi thêm vào giỏ
        private int soLuong;
        private int gia;
        private String trangThai;      // '1' còn hàng, '0' ngừng bán, '2' hết hàng

        public String getKichCo() { return kichCo; }
        public void setKichCo(String v) { this.kichCo = v; }

        public String getMaSanPham() { return maSanPham; }
        public void setMaSanPham(String v) { this.maSanPham = v; }

        public int getSoLuong() { return soLuong; }
        public void setSoLuong(int v) { this.soLuong = v; }

        public int getGia() { return gia; }
        public void setGia(int v) { this.gia = v; }

        public String getTrangThai() { return trangThai; }
        public void setTrangThai(String v) { this.trangThai = v; }

        /** Size đã ngừng kinh doanh. */
        public boolean isNgungBan() { return "0".equals(trangThai); }

        /** Size mua được: còn kinh doanh và còn tồn kho. */
        public boolean isConHang() { return !isNgungBan() && soLuong > 0; }
    }

    private String ma;                 // mã gốc, vd mu1
    private String ten;
    private String hinhAnh;
    private String danhMuc;            // loại áo: ĐTQG / CLB / Retro...
    private int gia;                   // giá thấp nhất trong các size đang kinh doanh
    private boolean giaKhacNhau;       // các size có giá khác nhau -> hiện "Từ ..."
    private String ngayBan;            // yyyy-MM-dd (sớm nhất)
    private String maSanPhamDaiDien;   // 1 size dùng làm link chi tiết (ưu tiên size còn hàng)
    private int trangThai = CON_HANG;
    private int tongTon;
    private List<SizeTon> sizes = new ArrayList<>();

    public String getMa() { return ma; }
    public void setMa(String v) { this.ma = v; }

    public String getTen() { return ten; }
    public void setTen(String v) { this.ten = v; }

    public String getHinhAnh() { return hinhAnh; }
    public void setHinhAnh(String v) { this.hinhAnh = v; }

    public String getDanhMuc() { return danhMuc; }
    public void setDanhMuc(String v) { this.danhMuc = v; }

    public int getGia() { return gia; }
    public void setGia(int v) { this.gia = v; }

    public boolean isGiaKhacNhau() { return giaKhacNhau; }
    public void setGiaKhacNhau(boolean v) { this.giaKhacNhau = v; }

    public String getNgayBan() { return ngayBan; }
    public void setNgayBan(String v) { this.ngayBan = v; }

    public String getMaSanPhamDaiDien() { return maSanPhamDaiDien; }
    public void setMaSanPhamDaiDien(String v) { this.maSanPhamDaiDien = v; }

    public int getTrangThai() { return trangThai; }
    public void setTrangThai(int v) { this.trangThai = v; }

    public int getTongTon() { return tongTon; }
    public void setTongTon(int v) { this.tongTon = v; }

    public List<SizeTon> getSizes() { return sizes; }
    public void setSizes(List<SizeTon> v) { this.sizes = v; }

    public boolean isNgungBan() { return trangThai == NGUNG_BAN; }
    public boolean isHetHang() { return trangThai == HET_HANG; }
    public boolean isConHang() { return trangThai == CON_HANG; }

    /** Nhãn trạng thái hiển thị. */
    public String getTrangThaiText() {
        switch (trangThai) {
            case NGUNG_BAN:
                return "Ngừng bán";
            case HET_HANG:
                return "Hết hàng";
            default:
                return "Còn hàng";
        }
    }

    /** Lớp CSS có sẵn của website (.stock in / out / off). */
    public String getTrangThaiLop() {
        switch (trangThai) {
            case NGUNG_BAN:
                return "off";
            case HET_HANG:
                return "out";
            default:
                return "in";
        }
    }

    /** Ngày mở bán dạng dd/MM/yyyy; không đọc được thì trả nguyên chuỗi, rỗng thì "Chưa cập nhật". */
    public String getNgayBanHienThi() {
        if (ngayBan == null || ngayBan.trim().isEmpty()) {
            return "Chưa cập nhật";
        }
        String s = ngayBan.trim();
        if (s.length() >= 10 && s.charAt(4) == '-' && s.charAt(7) == '-') {
            return s.substring(8, 10) + "/" + s.substring(5, 7) + "/" + s.substring(0, 4);
        }
        return s;
    }
}
