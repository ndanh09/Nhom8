package model;

import java.util.Date;

public final class LichSuDonHangExcel {

    private final int maDonHang;
    private final int maTrangThai;
    private final Date ngayDat;
    private final String maSanPham;
    private final String tenSanPham;
    private final String kichCo;
    private final int soLuong;
    private final long donGia;
    private final long tongTienDonHang;
    private final String phuongThucThanhToan;
    private final String diaChiGiaoHang;
    private final int tinhTrangDonHang;

    public LichSuDonHangExcel(int maDonHang, int maTrangThai, Date ngayDat,
            String maSanPham, String tenSanPham, String kichCo, int soLuong,
            long donGia, long tongTienDonHang, String phuongThucThanhToan,
            String diaChiGiaoHang, int tinhTrangDonHang) {
        this.maDonHang = maDonHang;
        this.maTrangThai = maTrangThai;
        this.ngayDat = ngayDat;
        this.maSanPham = maSanPham;
        this.tenSanPham = tenSanPham;
        this.kichCo = kichCo;
        this.soLuong = soLuong;
        this.donGia = donGia;
        this.tongTienDonHang = tongTienDonHang;
        this.phuongThucThanhToan = phuongThucThanhToan;
        this.diaChiGiaoHang = diaChiGiaoHang;
        this.tinhTrangDonHang = tinhTrangDonHang;
    }

    public int getMaDonHang() {
        return maDonHang;
    }

    public int getMaTrangThai() {
        return maTrangThai;
    }

    public Date getNgayDat() {
        return ngayDat;
    }

    public String getMaSanPham() {
        return maSanPham;
    }

    public String getTenSanPham() {
        return tenSanPham;
    }

    public String getKichCo() {
        return kichCo;
    }

    public int getSoLuong() {
        return soLuong;
    }

    public long getDonGia() {
        return donGia;
    }

    public long getTongTienDonHang() {
        return tongTienDonHang;
    }

    public String getPhuongThucThanhToan() {
        return phuongThucThanhToan;
    }

    public String getDiaChiGiaoHang() {
        return diaChiGiaoHang;
    }

    public int getTinhTrangDonHang() {
        return tinhTrangDonHang;
    }
}
