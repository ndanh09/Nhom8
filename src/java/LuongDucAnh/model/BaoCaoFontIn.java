package model;

/**
 * Một dòng xếp hạng trong BÁO CÁO FONT CHỮ & MẪU IN (luồng ADMIN - In áo theo yêu cầu).
 * Dùng chung cho 3 bảng: theo FONT CHỮ, theo KIỂU IN (mẫu in) và theo MẪU ÁO.
 *
 *  - soAoDat    : số áo khách đã đặt in (mọi dòng đơn có in, trừ đơn đã Hủy / Hoàn trả)
 *  - soAoDaBan  : số áo đã in và khách đã NHẬN hàng (trangthai.tinhtrang = 2)
 *  - soAoHuy    : số áo thuộc đơn Hủy / Hoàn trả (tinhtrang = 3) - chỉ để đối chiếu, KHÔNG tính vào xếp hạng
 *  - doanhThu   : SUM(soluong * giaban) của các dòng đã nhận hàng (giaban đã gồm phí in)
 *  - doanhThuPhiIn : SUM(soluong * phiin) của các dòng đã nhận hàng (phần phí in nằm trong doanh thu)
 */
public class BaoCaoFontIn {

    private String khoa;        // khóa gộp nhóm (font / kiểu in / mã gốc)
    private String ten;         // nhãn hiển thị chính
    private String phu;         // dòng phụ (mã gốc, tên font ...)
    private String hinhanh;     // chỉ dùng ở bảng mẫu áo
    private String mau;         // màu chữ in #RRGGBB đã kiểm tra hợp lệ, "" nếu không có / không hợp lệ
    private String fontKey;     // khóa font (classic|block|modern|serif) để vẽ chữ mẫu, "" nếu không biết
    private String tenFont;     // tên hiển thị của font

    private int soAoDat;
    private int soAoDaBan;
    private int soAoHuy;
    private long doanhThu;
    private long doanhThuPhiIn;

    private double phanTramThanh;   // % so với dòng đứng đầu của tiêu chí đang xếp (0 - 100), vẽ thanh ngang
    private double tyTrongSoAo;     // % số áo đặt in so với tổng

    private String fontPhoBien;     // chỉ bảng mẫu áo: font được dùng nhiều nhất cho mẫu áo này
    private int soAoFontPhoBien;

    public BaoCaoFontIn() {
    }

    public String getKhoa() { return khoa; }
    public void setKhoa(String khoa) { this.khoa = khoa; }

    public String getTen() { return ten; }
    public void setTen(String ten) { this.ten = ten; }

    public String getPhu() { return phu; }
    public void setPhu(String phu) { this.phu = phu; }

    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }

    public String getMau() { return mau; }
    public void setMau(String mau) { this.mau = mau; }

    public String getFontKey() { return fontKey; }
    public void setFontKey(String fontKey) { this.fontKey = fontKey; }

    public String getTenFont() { return tenFont; }
    public void setTenFont(String tenFont) { this.tenFont = tenFont; }

    public int getSoAoDat() { return soAoDat; }
    public void setSoAoDat(int soAoDat) { this.soAoDat = soAoDat; }

    public int getSoAoDaBan() { return soAoDaBan; }
    public void setSoAoDaBan(int soAoDaBan) { this.soAoDaBan = soAoDaBan; }

    public int getSoAoHuy() { return soAoHuy; }
    public void setSoAoHuy(int soAoHuy) { this.soAoHuy = soAoHuy; }

    public long getDoanhThu() { return doanhThu; }
    public void setDoanhThu(long doanhThu) { this.doanhThu = doanhThu; }

    public long getDoanhThuPhiIn() { return doanhThuPhiIn; }
    public void setDoanhThuPhiIn(long doanhThuPhiIn) { this.doanhThuPhiIn = doanhThuPhiIn; }

    public double getPhanTramThanh() { return phanTramThanh; }
    public void setPhanTramThanh(double phanTramThanh) { this.phanTramThanh = phanTramThanh; }

    public double getTyTrongSoAo() { return tyTrongSoAo; }
    public void setTyTrongSoAo(double tyTrongSoAo) { this.tyTrongSoAo = tyTrongSoAo; }

    public String getFontPhoBien() { return fontPhoBien; }
    public void setFontPhoBien(String fontPhoBien) { this.fontPhoBien = fontPhoBien; }

    public int getSoAoFontPhoBien() { return soAoFontPhoBien; }
    public void setSoAoFontPhoBien(int soAoFontPhoBien) { this.soAoFontPhoBien = soAoFontPhoBien; }
}
