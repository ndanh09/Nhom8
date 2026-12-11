package model;

import java.sql.Date;
import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh) - bảng phieugiamgia_vanchuyen.
 *
 * Khác mã giảm giá SẢN PHẨM (PhieuGiamGia): mã này chỉ giảm PHÍ VẬN CHUYỂN của đơn, khách áp ở bước thanh toán
 * (lúc đó mới biết tỉnh/thành + phương thức giao hàng), và dùng được cùng lúc với mã giảm giá sản phẩm.
 *
 * Toàn bộ quy tắc "mã này có áp dụng được cho đơn này không / giảm bao nhiêu" nằm ở ĐÂY (không dính database)
 * để servlet xem trước ở trang thanh toán và DonHangServlet lúc đặt hàng dùng chung đúng MỘT cách tính.
 */
public class MaGiamGiaVanChuyen implements java.io.Serializable {

    private static final long serialVersionUID = 1L;

    /** loaigiam: giảm số tiền cố định. */
    public static final int GIAM_TIEN = 0;
    /** loaigiam: giảm theo % phí vận chuyển (có thể có trần giamtoida). */
    public static final int GIAM_PHAN_TRAM = 1;
    /** loaigiam: miễn phí vận chuyển (có thể có trần giamtoida). */
    public static final int MIEN_PHI = 2;

    /** apdung: dùng cho cả 2 phương thức giao hàng. */
    public static final String ALL = "ALL";
    public static final String STANDARD = "STANDARD";
    public static final String EXPRESS = "EXPRESS";

    /** Tình trạng hiện tại của mã (để trang quản lý lọc / hiển thị). */
    public static final String HIEU_LUC = "HIEULUC";
    public static final String DA_KHOA = "KHOA";
    public static final String HET_HAN = "HETHAN";
    public static final String HET_LUOT = "HETLUOT";
    public static final String CHUA_BAT_DAU = "CHUABATDAU";

    private String ma;
    private String tenphieu;
    private int loaigiam = MIEN_PHI;
    private int giatrigiam;
    private int giamtoida;
    private int dieukien;
    private String apdung = ALL;
    private int soluong;
    private Date ngaybatdau;
    private Date ngayketthuc;
    private boolean trangthai = true;
    /** Số đơn đang dùng mã (chỉ để hiển thị ở trang quản lý; không đếm đơn đã hoàn lượt). */
    private int soDonDung;

    public MaGiamGiaVanChuyen() {
    }

    // ------------------------------------------------------------------ getters / setters
    public String getMa() {
        return ma;
    }

    public void setMa(String ma) {
        this.ma = ma;
    }

    public String getTenphieu() {
        return tenphieu;
    }

    public void setTenphieu(String tenphieu) {
        this.tenphieu = tenphieu;
    }

    public int getLoaigiam() {
        return loaigiam;
    }

    public void setLoaigiam(int loaigiam) {
        this.loaigiam = loaigiam;
    }

    public int getGiatrigiam() {
        return giatrigiam;
    }

    public void setGiatrigiam(int giatrigiam) {
        this.giatrigiam = giatrigiam;
    }

    public int getGiamtoida() {
        return giamtoida;
    }

    public void setGiamtoida(int giamtoida) {
        this.giamtoida = giamtoida;
    }

    public int getDieukien() {
        return dieukien;
    }

    public void setDieukien(int dieukien) {
        this.dieukien = dieukien;
    }

    public String getApdung() {
        return apdung;
    }

    public void setApdung(String apdung) {
        this.apdung = apdung == null ? ALL : apdung;
    }

    public int getSoluong() {
        return soluong;
    }

    public void setSoluong(int soluong) {
        this.soluong = soluong;
    }

    public Date getNgaybatdau() {
        return ngaybatdau;
    }

    public void setNgaybatdau(Date ngaybatdau) {
        this.ngaybatdau = ngaybatdau;
    }

    public Date getNgayketthuc() {
        return ngayketthuc;
    }

    public void setNgayketthuc(Date ngayketthuc) {
        this.ngayketthuc = ngayketthuc;
    }

    public boolean isTrangthai() {
        return trangthai;
    }

    public void setTrangthai(boolean trangthai) {
        this.trangthai = trangthai;
    }

    public int getSoDonDung() {
        return soDonDung;
    }

    public void setSoDonDung(int soDonDung) {
        this.soDonDung = soDonDung;
    }

    // ------------------------------------------------------------------ định dạng (cho JSP)
    private static String vnd(int n) {
        return NumberFormat.getIntegerInstance(Locale.forLanguageTag("vi-VN")).format(n) + "đ";
    }

    private static String ngay(Date d) {
        return d == null ? "" : d.toLocalDate().format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
    }

    /** "Miễn phí vận chuyển" / "Giảm 20.000đ phí vận chuyển" / "Giảm 50% phí vận chuyển (tối đa 30.000đ)". */
    public String getMoTaUuDai() {
        switch (loaigiam) {
            case GIAM_TIEN:
                return "Giảm " + vnd(giatrigiam) + " phí vận chuyển";
            case GIAM_PHAN_TRAM:
                return "Giảm " + giatrigiam + "% phí vận chuyển" + (giamtoida > 0 ? " (tối đa " + vnd(giamtoida) + ")" : "");
            default:
                return "Miễn phí vận chuyển" + (giamtoida > 0 ? " (tối đa " + vnd(giamtoida) + ")" : "");
        }
    }

    /** Chữ lớn ở thẻ mã: "FREE" / "20.000đ" / "50%". */
    public String getNhanLon() {
        switch (loaigiam) {
            case GIAM_TIEN:
                return vnd(giatrigiam);
            case GIAM_PHAN_TRAM:
                return giatrigiam + "%";
            default:
                return "FREE";
        }
    }

    public String getTenLoai() {
        switch (loaigiam) {
            case GIAM_TIEN:
                return "Giảm tiền";
            case GIAM_PHAN_TRAM:
                return "Giảm %";
            default:
                return "Miễn phí vận chuyển";
        }
    }

    public String getTenApDung() {
        if (STANDARD.equals(apdung)) {
            return "Giao tiêu chuẩn";
        }
        if (EXPRESS.equals(apdung)) {
            return "Giao nhanh";
        }
        return "Mọi phương thức";
    }

    public String getDieuKienText() {
        return dieukien > 0 ? "Đơn từ " + vnd(dieukien) : "Không yêu cầu đơn tối thiểu";
    }

    public String getNgayBatDauText() {
        return ngay(ngaybatdau);
    }

    public String getNgayKetThucText() {
        return ngay(ngayketthuc);
    }

    /** yyyy-MM-dd cho ô input type=date khi sửa mã. */
    public String getNgayBatDauInput() {
        return ngaybatdau == null ? "" : ngaybatdau.toString();
    }

    public String getNgayKetThucInput() {
        return ngayketthuc == null ? "" : ngayketthuc.toString();
    }

    // ------------------------------------------------------------------ tình trạng
    /** Một trong HIEU_LUC / DA_KHOA / HET_HAN / HET_LUOT / CHUA_BAT_DAU (ưu tiên theo thứ tự này). */
    public String getTinhTrang() {
        return tinhTrangTai(LocalDate.now());
    }

    String tinhTrangTai(LocalDate homNay) {
        if (!trangthai) {
            return DA_KHOA;
        }
        if (ngayketthuc != null && homNay.isAfter(ngayketthuc.toLocalDate())) {
            return HET_HAN;
        }
        if (ngaybatdau != null && homNay.isBefore(ngaybatdau.toLocalDate())) {
            return CHUA_BAT_DAU;
        }
        if (soluong <= 0) {
            return HET_LUOT;
        }
        return HIEU_LUC;
    }

    public boolean isDungDuoc() {
        return HIEU_LUC.equals(getTinhTrang());
    }

    public String getTinhTrangText() {
        switch (getTinhTrang()) {
            case HIEU_LUC:
                return "Đang hiệu lực";
            case DA_KHOA:
                return "Đã khóa";
            case HET_HAN:
                return "Hết hạn";
            case HET_LUOT:
                return "Hết lượt";
            default:
                return "Chưa bắt đầu";
        }
    }

    // ------------------------------------------------------------------ tính tiền
    /**
     * Số tiền được giảm trên phí vận chuyển gốc. Luôn nằm trong [0, phiGoc]: mã không bao giờ làm phí âm
     * và không "tặng" thêm tiền khi mức giảm lớn hơn phí.
     */
    public int tinhTienGiam(int phiGoc) {
        if (phiGoc <= 0) {
            return 0;
        }
        long giam;
        switch (loaigiam) {
            case GIAM_TIEN:
                giam = giatrigiam;
                break;
            case GIAM_PHAN_TRAM:
                giam = (long) phiGoc * giatrigiam / 100;
                break;
            case MIEN_PHI:
                giam = phiGoc;
                break;
            default:
                giam = 0;
        }
        if (loaigiam != GIAM_TIEN && giamtoida > 0 && giam > giamtoida) {
            giam = giamtoida;
        }
        if (giam > phiGoc) {
            giam = phiGoc;
        }
        return (int) Math.max(0, giam);
    }

    /**
     * Mã có áp dụng được cho đơn này không?
     *
     * @param tienHang   tiền hàng của đơn SAU mã giảm giá sản phẩm, TRƯỚC điểm thưởng và phí vận chuyển
     * @param phuongThuc STANDARD / EXPRESS
     * @param phiGoc     phí vận chuyển gốc theo tỉnh/thành + phương thức
     * @return null nếu áp dụng được; ngược lại là câu báo lỗi hiển thị cho khách.
     */
    public String kiemTraApDung(int tienHang, String phuongThuc, int phiGoc) {
        return kiemTraApDung(tienHang, phuongThuc, phiGoc, LocalDate.now());
    }

    String kiemTraApDung(int tienHang, String phuongThuc, int phiGoc, LocalDate homNay) {
        switch (tinhTrangTai(homNay)) {
            case DA_KHOA:
                return "Mã giảm giá vận chuyển " + ma + " đang bị khóa.";
            case HET_HAN:
                return "Mã giảm giá vận chuyển " + ma + " đã hết hạn (đến hết ngày " + ngay(ngayketthuc) + ").";
            case CHUA_BAT_DAU:
                return "Mã giảm giá vận chuyển " + ma + " chưa đến ngày áp dụng (từ " + ngay(ngaybatdau) + ").";
            case HET_LUOT:
                return "Mã giảm giá vận chuyển " + ma + " đã hết lượt sử dụng.";
            default:
                break;
        }
        if (!ALL.equals(apdung) && !apdung.equals(phuongThuc)) {
            return "Mã " + ma + " chỉ áp dụng cho " + (STANDARD.equals(apdung) ? "giao hàng tiêu chuẩn." : "giao hàng nhanh.");
        }
        if (tienHang < dieukien) {
            return "Mã " + ma + " áp dụng cho đơn từ " + vnd(dieukien) + " (tiền hàng); đơn của bạn hiện là " + vnd(tienHang) + ".";
        }
        if (phiGoc <= 0) {
            return "Phí vận chuyển của đơn này đang là 0đ nên không cần dùng mã.";
        }
        if (tinhTienGiam(phiGoc) <= 0) {
            return "Mã " + ma + " không giảm được phí vận chuyển của đơn này.";
        }
        return null;
    }

    /**
     * Kiểm tra SƠ BỘ ở GIỎ HÀNG, khi chưa biết địa chỉ / phương thức giao hàng / phí vận chuyển: chỉ xét tình trạng mã
     * (khóa, hết hạn, chưa bắt đầu, hết lượt) và đơn tối thiểu. Phương thức giao hàng và phí vận chuyển được kiểm tra đầy đủ
     * ở bước thanh toán và lúc đặt hàng ({@link #kiemTraApDung(int, String, int)}).
     *
     * @param tienHang tiền hàng SAU mã giảm giá sản phẩm (cùng cách tính với bước thanh toán)
     * @return null nếu có thể chọn mã này; ngược lại là lý do.
     */
    public String kiemTraSoBo(int tienHang) {
        switch (getTinhTrang()) {
            case DA_KHOA:
                return "Mã vận chuyển " + ma + " đang bị khóa.";
            case HET_HAN:
                return "Mã vận chuyển " + ma + " đã hết hạn (đến hết ngày " + ngay(ngayketthuc) + ").";
            case CHUA_BAT_DAU:
                return "Mã vận chuyển " + ma + " chưa đến ngày áp dụng (từ " + ngay(ngaybatdau) + ").";
            case HET_LUOT:
                return "Mã vận chuyển " + ma + " đã hết lượt sử dụng.";
            default:
                break;
        }
        if (tienHang < dieukien) {
            return "Mã vận chuyển " + ma + " áp dụng cho đơn từ " + vnd(dieukien)
                    + " (tiền hàng sau mã giảm giá sản phẩm); đơn của bạn hiện là " + vnd(tienHang) + ".";
        }
        return null;
    }

    // ------------------------------------------------------------------ kiểm tra dữ liệu quản lý nhập
    /**
     * Kiểm tra dữ liệu QLSP nhập khi thêm / sửa mã (khớp các CHECK trong database).
     *
     * @param kiemTraMa true khi thêm mới (kiểm tra cả định dạng mã); sửa thì mã cố định
     * @return null nếu hợp lệ; ngược lại là câu báo lỗi.
     */
    public String kiemTraDuLieu(boolean kiemTraMa) {
        if (kiemTraMa && (ma == null || !ma.matches("[A-Za-z0-9_-]{3,30}"))) {
            return "Mã chỉ gồm chữ không dấu, số, gạch ngang hoặc gạch dưới (3 - 30 ký tự), không có khoảng trắng.";
        }
        if (tenphieu == null || tenphieu.trim().isEmpty()) {
            return "Vui lòng nhập tên mã giảm giá.";
        }
        if (tenphieu.trim().length() > 100) {
            return "Tên mã giảm giá tối đa 100 ký tự.";
        }
        if (loaigiam != GIAM_TIEN && loaigiam != GIAM_PHAN_TRAM && loaigiam != MIEN_PHI) {
            return "Loại giảm không hợp lệ.";
        }
        if (loaigiam == GIAM_TIEN && giatrigiam <= 0) {
            return "Giảm theo tiền: số tiền giảm phải lớn hơn 0.";
        }
        if (loaigiam == GIAM_PHAN_TRAM && (giatrigiam < 1 || giatrigiam > 100)) {
            return "Giảm theo %: giá trị từ 1 đến 100.";
        }
        if (giamtoida < 0 || dieukien < 0) {
            return "Giảm tối đa và đơn tối thiểu không được âm.";
        }
        if (soluong < 0 || soluong > 1_000_000) {
            return "Số lượt sử dụng từ 0 đến 1.000.000.";
        }
        if (!ALL.equals(apdung) && !STANDARD.equals(apdung) && !EXPRESS.equals(apdung)) {
            return "Phương thức giao hàng áp dụng không hợp lệ.";
        }
        if (ngaybatdau == null || ngayketthuc == null) {
            return "Vui lòng chọn ngày bắt đầu và ngày kết thúc.";
        }
        if (ngayketthuc.before(ngaybatdau)) {
            return "Ngày kết thúc phải sau hoặc bằng ngày bắt đầu.";
        }
        return null;
    }
}
