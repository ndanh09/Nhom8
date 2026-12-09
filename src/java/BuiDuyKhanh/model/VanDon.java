package model;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.regex.Pattern;

/**
 * Vận đơn của một đơn hàng (Bùi Duy Khánh): mã riêng của hệ thống + mã do đơn vị vận chuyển cấp.
 * Bảng dbo.vandon (xem migration_vandon.sql).
 */
public class VanDon {

    public static final String CHO_LAY = "CHOLAY";
    public static final String DA_BAN_GIAO = "DABANGIAO";
    public static final String DANG_VC = "DANGVC";
    public static final String DA_GIAO = "DAGIAO";
    public static final String THAT_BAI = "THATBAI";
    public static final String HUY = "HUY";

    /** Gợi ý đơn vị vận chuyển (ô nhập vẫn cho gõ tự do). */
    public static final String[] DON_VI_GOI_Y = {
        "Giao Hàng Nhanh (GHN)", "Giao Hàng Tiết Kiệm (GHTK)", "Viettel Post", "J&T Express",
        "VNPost", "Ninja Van", "Shipper nội bộ"
    };

    private static final Pattern SDT = Pattern.compile("^[0-9+][0-9+\\s.\\-]{7,19}$");

    private int mavd;
    private String mavandon;
    private int madonhang;
    private String donvivanchuyen;
    private String magiaohang;
    private String tennguoinhan;
    private String sdtnguoinhan;
    private String diachinhan;
    private Double khoiluong;
    private int tienthuho;
    private Date ngaygui;
    private Date ngaydukien;
    private String ghichu;
    private String trangthai = CHO_LAY;
    private String nguoitao;
    private Date ngaytao;
    private String nguoicapnhat;
    private Date ngaycapnhat;

    // Thông tin đọc thêm từ đơn hàng (chỉ để hiển thị)
    private String makhachhang;
    private Date ngaydat;
    private int tongtien;
    private int phivanchuyen;
    private int soluong;
    private String phuongthucthanhtoan;

    public static String tenTrangThai(String code) {
        if (code == null) {
            return "";
        }
        switch (code) {
            case CHO_LAY: return "Chờ lấy hàng";
            case DA_BAN_GIAO: return "Đã bàn giao cho vận chuyển";
            case DANG_VC: return "Đang vận chuyển";
            case DA_GIAO: return "Đã giao thành công";
            case THAT_BAI: return "Giao thất bại";
            case HUY: return "Đã hủy vận đơn";
            default: return code;
        }
    }

    public static boolean laTrangThaiHopLe(String code) {
        return CHO_LAY.equals(code) || DA_BAN_GIAO.equals(code) || DANG_VC.equals(code)
                || DA_GIAO.equals(code) || THAT_BAI.equals(code) || HUY.equals(code);
    }

    /** Từ lúc bàn giao cho hãng thì bắt buộc có mã vận đơn của hãng. */
    public static boolean canMaGiaoHang(String code) {
        return DA_BAN_GIAO.equals(code) || DANG_VC.equals(code) || DA_GIAO.equals(code);
    }

    /**
     * Kiểm tra dữ liệu quản lý nhập.
     * @return null nếu hợp lệ, ngược lại là thông báo lỗi
     */
    public String kiemTraDuLieu() {
        donvivanchuyen = trim(donvivanchuyen);
        magiaohang = trim(magiaohang);
        tennguoinhan = trim(tennguoinhan);
        sdtnguoinhan = trim(sdtnguoinhan);
        diachinhan = trim(diachinhan);
        ghichu = trim(ghichu);
        if (magiaohang.isEmpty()) {
            magiaohang = null;
        }
        if (ghichu.isEmpty()) {
            ghichu = null;
        }

        if (madonhang <= 0) {
            return "Thiếu mã đơn hàng.";
        }
        if (donvivanchuyen.isEmpty() || donvivanchuyen.length() > 50) {
            return "Đơn vị vận chuyển bắt buộc nhập (tối đa 50 ký tự).";
        }
        if (magiaohang != null && (magiaohang.length() > 60 || !magiaohang.matches("^[A-Za-z0-9._\\-/]+$"))) {
            return "Mã vận đơn của hãng chỉ gồm chữ, số và . _ - / (tối đa 60 ký tự, không có khoảng trắng).";
        }
        if (!laTrangThaiHopLe(trangthai)) {
            return "Trạng thái vận đơn không hợp lệ.";
        }
        if (canMaGiaoHang(trangthai) && magiaohang == null) {
            return "Phải nhập mã vận đơn của đơn vị vận chuyển trước khi chuyển sang \"" + tenTrangThai(trangthai) + "\".";
        }
        if (tennguoinhan.isEmpty() || tennguoinhan.length() > 100) {
            return "Tên người nhận bắt buộc nhập (tối đa 100 ký tự).";
        }
        if (!SDT.matcher(sdtnguoinhan).matches()) {
            return "Số điện thoại người nhận không hợp lệ.";
        }
        if (diachinhan.length() < 5 || diachinhan.length() > 300) {
            return "Địa chỉ nhận hàng cần từ 5 đến 300 ký tự.";
        }
        if (khoiluong != null && (khoiluong < 0 || khoiluong > 1000)) {
            return "Khối lượng phải từ 0 đến 1000 kg.";
        }
        if (tienthuho < 0) {
            return "Tiền thu hộ (COD) không được âm.";
        }
        if (ghichu != null && ghichu.length() > 500) {
            return "Ghi chú tối đa 500 ký tự.";
        }
        return null;
    }

    private static String trim(String s) {
        return s == null ? "" : s.trim();
    }

    // ---------------------------------------------------------------- hiển thị
    public String getTrangThaiText() {
        return tenTrangThai(trangthai);
    }

    /** Lớp CSS của nhãn trạng thái trong trang quản lý. */
    public String getTrangThaiBadge() {
        switch (trangthai == null ? "" : trangthai) {
            case DA_GIAO: return "badge-top";
            case THAT_BAI:
            case HUY: return "badge-hide";
            case DA_BAN_GIAO:
            case DANG_VC: return "badge-pin";
            default: return "badge-muted";
        }
    }

    public boolean isDaKetThuc() {
        return DA_GIAO.equals(trangthai) || HUY.equals(trangthai);
    }

    public String getNgayGuiInput() {
        return ngaygui == null ? "" : new SimpleDateFormat("yyyy-MM-dd'T'HH:mm").format(ngaygui);
    }

    public String getNgayGuiText() {
        return ngaygui == null ? "—" : new SimpleDateFormat("dd/MM/yyyy HH:mm").format(ngaygui);
    }

    public String getNgayDuKienInput() {
        return ngaydukien == null ? "" : new SimpleDateFormat("yyyy-MM-dd").format(ngaydukien);
    }

    public String getNgayDuKienText() {
        return ngaydukien == null ? "—" : new SimpleDateFormat("dd/MM/yyyy").format(ngaydukien);
    }

    public String getKhoiLuongInput() {
        if (khoiluong == null) {
            return "";
        }
        return khoiluong == Math.floor(khoiluong) ? String.valueOf(khoiluong.longValue()) : String.valueOf(khoiluong);
    }

    // ---------------------------------------------------------------- getter / setter
    public int getMavd() { return mavd; }
    public void setMavd(int mavd) { this.mavd = mavd; }
    public String getMavandon() { return mavandon; }
    public void setMavandon(String mavandon) { this.mavandon = mavandon; }
    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int madonhang) { this.madonhang = madonhang; }
    public String getDonvivanchuyen() { return donvivanchuyen; }
    public void setDonvivanchuyen(String donvivanchuyen) { this.donvivanchuyen = donvivanchuyen; }
    public String getMagiaohang() { return magiaohang; }
    public void setMagiaohang(String magiaohang) { this.magiaohang = magiaohang; }
    public String getTennguoinhan() { return tennguoinhan; }
    public void setTennguoinhan(String tennguoinhan) { this.tennguoinhan = tennguoinhan; }
    public String getSdtnguoinhan() { return sdtnguoinhan; }
    public void setSdtnguoinhan(String sdtnguoinhan) { this.sdtnguoinhan = sdtnguoinhan; }
    public String getDiachinhan() { return diachinhan; }
    public void setDiachinhan(String diachinhan) { this.diachinhan = diachinhan; }
    public Double getKhoiluong() { return khoiluong; }
    public void setKhoiluong(Double khoiluong) { this.khoiluong = khoiluong; }
    public int getTienthuho() { return tienthuho; }
    public void setTienthuho(int tienthuho) { this.tienthuho = tienthuho; }
    public Date getNgaygui() { return ngaygui; }
    public void setNgaygui(Date ngaygui) { this.ngaygui = ngaygui; }
    public Date getNgaydukien() { return ngaydukien; }
    public void setNgaydukien(Date ngaydukien) { this.ngaydukien = ngaydukien; }
    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }
    public String getTrangthai() { return trangthai; }
    public void setTrangthai(String trangthai) { this.trangthai = trangthai; }
    public String getNguoitao() { return nguoitao; }
    public void setNguoitao(String nguoitao) { this.nguoitao = nguoitao; }
    public Date getNgaytao() { return ngaytao; }
    public void setNgaytao(Date ngaytao) { this.ngaytao = ngaytao; }
    public String getNguoicapnhat() { return nguoicapnhat; }
    public void setNguoicapnhat(String nguoicapnhat) { this.nguoicapnhat = nguoicapnhat; }
    public Date getNgaycapnhat() { return ngaycapnhat; }
    public void setNgaycapnhat(Date ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String makhachhang) { this.makhachhang = makhachhang; }
    public Date getNgaydat() { return ngaydat; }
    public void setNgaydat(Date ngaydat) { this.ngaydat = ngaydat; }
    public int getTongtien() { return tongtien; }
    public void setTongtien(int tongtien) { this.tongtien = tongtien; }
    public int getPhivanchuyen() { return phivanchuyen; }
    public void setPhivanchuyen(int phivanchuyen) { this.phivanchuyen = phivanchuyen; }
    public int getSoluong() { return soluong; }
    public void setSoluong(int soluong) { this.soluong = soluong; }
    public String getPhuongthucthanhtoan() { return phuongthucthanhtoan; }
    public void setPhuongthucthanhtoan(String phuongthucthanhtoan) { this.phuongthucthanhtoan = phuongthucthanhtoan; }
}
