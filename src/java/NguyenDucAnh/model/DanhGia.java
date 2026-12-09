package model;

import java.sql.Timestamp;

/**
 * 1 đánh giá / nhận xét của khách hàng về 1 sản phẩm (bảng danhgia).
 * Sản phẩm được tính theo MÃ GỐC (magoc) - gộp mọi size của cùng 1 áo.
 *
 * soSao  = null  -> khách chỉ viết nhận xét.
 * noiDung = null -> khách chỉ chấm sao.
 */
public class DanhGia {

    private int maDanhGia;
    private String maKhachHang;      // email khách hàng
    private String maGoc;            // mã gốc sản phẩm
    private Integer maDonHang;        // mỗi đơn mua sản phẩm được đánh giá tối đa một lần
    private Integer soSao;           // 1..5 hoặc null
    private String noiDung;          // nhận xét hoặc null
    private boolean hienThi = true;  // true = đang hiển thị, false = đã bị admin ẩn
    private boolean viPham;          // true = admin đã xác nhận vi phạm: hiện đỏ + nhãn cảnh báo, KHÔNG tính vào điểm sao
    private Timestamp ngayViPham;
    private Timestamp ngayDanhGia;

    // ---- Dữ liệu ghép từ bảng khác, chỉ để hiển thị ----
    private String tenKhachHang;
    private String tenSanPham;
    private String hinhAnh;
    private String maSanPhamDaiDien; // masanpham 1 size đại diện, dùng làm link sang trang chi tiết

    // ---- Chỉ dùng khi hiển thị cho 1 người xem cụ thể (nút "Báo cáo" ở trang sản phẩm) ----
    private boolean laCuaToi;        // đánh giá do chính người đang xem viết
    private boolean daBaoCao;        // người đang xem đã báo cáo đánh giá này

    public DanhGia() {
    }

    public DanhGia(String maKhachHang, String maGoc, Integer maDonHang, Integer soSao, String noiDung) {
        this.maKhachHang = maKhachHang;
        this.maGoc = maGoc;
        this.maDonHang = maDonHang;
        this.soSao = soSao;
        this.noiDung = noiDung;
    }

    /** Có chấm sao hay không. */
    public boolean isCoSao() {
        return soSao != null;
    }

    /** Có nội dung nhận xét (sau khi bỏ khoảng trắng) hay không. */
    public boolean isCoNoiDung() {
        return noiDung != null && !noiDung.trim().isEmpty();
    }

    public int getMaDanhGia() { return maDanhGia; }
    public void setMaDanhGia(int maDanhGia) { this.maDanhGia = maDanhGia; }

    public String getMaKhachHang() { return maKhachHang; }
    public void setMaKhachHang(String maKhachHang) { this.maKhachHang = maKhachHang; }

    public String getMaGoc() { return maGoc; }
    public void setMaGoc(String maGoc) { this.maGoc = maGoc; }

    public Integer getMaDonHang() { return maDonHang; }
    public void setMaDonHang(Integer maDonHang) { this.maDonHang = maDonHang; }

    public Integer getSoSao() { return soSao; }
    public void setSoSao(Integer soSao) { this.soSao = soSao; }

    public String getNoiDung() { return noiDung; }
    public void setNoiDung(String noiDung) { this.noiDung = noiDung; }

    public boolean isHienThi() { return hienThi; }
    public void setHienThi(boolean hienThi) { this.hienThi = hienThi; }

    public boolean isViPham() { return viPham; }
    public void setViPham(boolean viPham) { this.viPham = viPham; }

    public Timestamp getNgayViPham() { return ngayViPham; }
    public void setNgayViPham(Timestamp ngayViPham) { this.ngayViPham = ngayViPham; }

    public boolean isLaCuaToi() { return laCuaToi; }
    public void setLaCuaToi(boolean laCuaToi) { this.laCuaToi = laCuaToi; }

    public boolean isDaBaoCao() { return daBaoCao; }
    public void setDaBaoCao(boolean daBaoCao) { this.daBaoCao = daBaoCao; }

    public Timestamp getNgayDanhGia() { return ngayDanhGia; }
    public void setNgayDanhGia(Timestamp ngayDanhGia) { this.ngayDanhGia = ngayDanhGia; }

    public String getTenKhachHang() { return tenKhachHang; }
    public void setTenKhachHang(String tenKhachHang) { this.tenKhachHang = tenKhachHang; }

    public String getTenSanPham() { return tenSanPham; }
    public void setTenSanPham(String tenSanPham) { this.tenSanPham = tenSanPham; }

    public String getHinhAnh() { return hinhAnh; }
    public void setHinhAnh(String hinhAnh) { this.hinhAnh = hinhAnh; }

    public String getMaSanPhamDaiDien() { return maSanPhamDaiDien; }
    public void setMaSanPhamDaiDien(String maSanPhamDaiDien) { this.maSanPhamDaiDien = maSanPhamDaiDien; }
}
