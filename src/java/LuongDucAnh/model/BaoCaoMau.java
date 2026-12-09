package model;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * Một dòng của BÁO CÁO DOANH THU THEO MẪU ÁO (luồng Quản lý sản phẩm - QUANLY).
 * Mẫu áo = mã gốc (nguoiban.magoc): gộp mọi size của cùng một áo.
 *
 *  - soLuongDat   : tổng số áo khách đã đặt (mọi dòng đơn trừ đơn đã Hủy / Hoàn trả)
 *  - soLuongDaBan : số áo khách đã NHẬN hàng (tinhtrang = 2)
 *  - doanhThu     : doanh thu của các dòng đã nhận hàng = SUM(soluong * giaban)
 */
public class BaoCaoMau {

    private String magoc;
    private String tensanpham;
    private String hinhanh;
    private String danhmuc;
    private int soLuongDat;
    private int soLuongDaBan;
    private long doanhThu;
    /** Số lượng đặt theo từng size (giữ thứ tự S, M, L, ...). */
    private final Map<String, Integer> datTheoSize = new LinkedHashMap<>();

    /** % so với dòng đứng đầu của tiêu chí đang sắp xếp (dùng vẽ thanh ngang, 0 - 100). */
    private double phanTramThanh;
    /** % đóng góp vào tổng doanh thu / tổng số lượng đặt của cả bảng. */
    private double tyTrongDoanhThu;
    private double tyTrongSoLuongDat;

    public BaoCaoMau() {
    }

    public String getMagoc() {
        return magoc;
    }

    public void setMagoc(String magoc) {
        this.magoc = magoc;
    }

    public String getTensanpham() {
        return tensanpham;
    }

    public void setTensanpham(String tensanpham) {
        this.tensanpham = tensanpham;
    }

    public String getHinhanh() {
        return hinhanh;
    }

    public void setHinhanh(String hinhanh) {
        this.hinhanh = hinhanh;
    }

    public String getDanhmuc() {
        return danhmuc;
    }

    public void setDanhmuc(String danhmuc) {
        this.danhmuc = danhmuc;
    }

    public int getSoLuongDat() {
        return soLuongDat;
    }

    public void setSoLuongDat(int soLuongDat) {
        this.soLuongDat = soLuongDat;
    }

    public int getSoLuongDaBan() {
        return soLuongDaBan;
    }

    public void setSoLuongDaBan(int soLuongDaBan) {
        this.soLuongDaBan = soLuongDaBan;
    }

    public long getDoanhThu() {
        return doanhThu;
    }

    public void setDoanhThu(long doanhThu) {
        this.doanhThu = doanhThu;
    }

    public Map<String, Integer> getDatTheoSize() {
        return datTheoSize;
    }

    public double getPhanTramThanh() {
        return phanTramThanh;
    }

    public void setPhanTramThanh(double phanTramThanh) {
        this.phanTramThanh = phanTramThanh;
    }

    public double getTyTrongDoanhThu() {
        return tyTrongDoanhThu;
    }

    public void setTyTrongDoanhThu(double tyTrongDoanhThu) {
        this.tyTrongDoanhThu = tyTrongDoanhThu;
    }

    public double getTyTrongSoLuongDat() {
        return tyTrongSoLuongDat;
    }

    public void setTyTrongSoLuongDat(double tyTrongSoLuongDat) {
        this.tyTrongSoLuongDat = tyTrongSoLuongDat;
    }

    /** Chuỗi hiển thị cột Size, ví dụ "S: 3 · M: 5 · L: 2" (chỉ size có đặt). */
    public String getChuoiSize() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, Integer> e : datTheoSize.entrySet()) {
            if (e.getValue() <= 0) {
                continue;
            }
            if (sb.length() > 0) {
                sb.append(" · ");
            }
            sb.append(e.getKey()).append(": ").append(e.getValue());
        }
        return sb.toString();
    }
}
