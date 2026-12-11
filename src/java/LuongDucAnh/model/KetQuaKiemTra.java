package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Kết quả kiểm tra bố cục / vùng in của 1 nguồn: 1 thiết kế màu áo của khách (THIETKE)
 * hoặc 1 dòng đơn hàng đang chờ sản xuất (DONHANG: áo thiết kế và / hoặc in tên-số).
 */
public class KetQuaKiemTra {

    public static final String THIETKE = "THIETKE";
    public static final String DONHANG = "DONHANG";

    /** Trạng thái xử lý của QLSP đối với kết quả này (cột kiemtrabocuc.xuly). */
    public static final int XL_CHUA = 0;
    public static final int XL_CHO_PHEP = 1;
    public static final int XL_TU_CHOI = 2;

    private String loainguon;
    private int manguon;
    private String tieude;
    private String makhachhang;
    private String hoten;
    private String ngay;
    private String thongtin;       // vd "Đơn #12 · size M · SL 2"
    private String trangthaiNguon; // trạng thái của thiết kế / đơn hiện tại (để hiển thị)
    private boolean choPhepTuChoi; // nguồn còn ở trạng thái mà QLSP từ chối được (đúng luồng duyệt hiện có)

    // Dữ liệu áo để vẽ lại bản xem trước (cùng dữ liệu data-* mà lodi-thietkemau.js đọc)
    private String than, tay, co, botay, vien, hoatiet, kieu, logo, vitri, cologo;
    private String tenin, soin, fontin, mauin;

    // Hình học vùng in (đơn vị viewBox của bản vẽ áo); logoRong = 0 nghĩa là không có logo
    private String vungInPath = "";
    private double logoX, logoY, logoRong, logoCao;
    private double doRongTenCm, doRongSoCm;

    private final List<LoiBoCuc> loi = new ArrayList<>();

    // Xử lý của QLSP
    private int xuly = XL_CHUA;
    private String ghichuxuly;
    private String nguoixuly;
    private String ngayxuly;
    private boolean daDoiSauXuLy;
    private String dauvan;

    public String getLoainguon() { return loainguon; }
    public void setLoainguon(String loainguon) { this.loainguon = loainguon; }

    public int getManguon() { return manguon; }
    public void setManguon(int manguon) { this.manguon = manguon; }

    public String getTieude() { return tieude; }
    public void setTieude(String tieude) { this.tieude = tieude; }

    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String makhachhang) { this.makhachhang = makhachhang; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public String getNgay() { return ngay; }
    public void setNgay(String ngay) { this.ngay = ngay; }

    public String getThongtin() { return thongtin; }
    public void setThongtin(String thongtin) { this.thongtin = thongtin; }

    public String getTrangthaiNguon() { return trangthaiNguon; }
    public void setTrangthaiNguon(String trangthaiNguon) { this.trangthaiNguon = trangthaiNguon; }

    public boolean isChoPhepTuChoi() { return choPhepTuChoi; }
    public void setChoPhepTuChoi(boolean choPhepTuChoi) { this.choPhepTuChoi = choPhepTuChoi; }

    public String getThan() { return than; }
    public void setThan(String than) { this.than = than; }
    public String getTay() { return tay; }
    public void setTay(String tay) { this.tay = tay; }
    public String getCo() { return co; }
    public void setCo(String co) { this.co = co; }
    public String getBotay() { return botay; }
    public void setBotay(String botay) { this.botay = botay; }
    public String getVien() { return vien; }
    public void setVien(String vien) { this.vien = vien; }
    public String getHoatiet() { return hoatiet; }
    public void setHoatiet(String hoatiet) { this.hoatiet = hoatiet; }
    public String getKieu() { return kieu; }
    public void setKieu(String kieu) { this.kieu = kieu; }
    public String getLogo() { return logo; }
    public void setLogo(String logo) { this.logo = logo; }
    public String getVitri() { return vitri; }
    public void setVitri(String vitri) { this.vitri = vitri; }
    public String getCologo() { return cologo; }
    public void setCologo(String cologo) { this.cologo = cologo; }

    public String getTenin() { return tenin; }
    public void setTenin(String tenin) { this.tenin = tenin; }
    public String getSoin() { return soin; }
    public void setSoin(String soin) { this.soin = soin; }
    public String getFontin() { return fontin; }
    public void setFontin(String fontin) { this.fontin = fontin; }
    public String getMauin() { return mauin; }
    public void setMauin(String mauin) { this.mauin = mauin; }

    public String getVungInPath() { return vungInPath; }
    public void setVungInPath(String vungInPath) { this.vungInPath = vungInPath == null ? "" : vungInPath; }

    public double getLogoX() { return logoX; }
    public double getLogoY() { return logoY; }
    public double getLogoRong() { return logoRong; }
    public double getLogoCao() { return logoCao; }

    public void setKhungLogo(double x, double y, double rong, double cao) {
        this.logoX = x;
        this.logoY = y;
        this.logoRong = rong;
        this.logoCao = cao;
    }

    public double getDoRongTenCm() { return doRongTenCm; }
    public void setDoRongTenCm(double v) { this.doRongTenCm = v; }
    public double getDoRongSoCm() { return doRongSoCm; }
    public void setDoRongSoCm(double v) { this.doRongSoCm = v; }

    public List<LoiBoCuc> getLoi() { return loi; }

    public int getXuly() { return xuly; }
    public void setXuly(int xuly) { this.xuly = xuly; }

    public String getGhichuxuly() { return ghichuxuly; }
    public void setGhichuxuly(String ghichuxuly) { this.ghichuxuly = ghichuxuly; }

    public String getNguoixuly() { return nguoixuly; }
    public void setNguoixuly(String nguoixuly) { this.nguoixuly = nguoixuly; }

    public String getNgayxuly() { return ngayxuly; }
    public void setNgayxuly(String ngayxuly) { this.ngayxuly = ngayxuly; }

    /** Đã từng được xử lý nhưng nội dung thiết kế / đơn đã đổi sau đó (nên xem lại). */
    public boolean isDaDoiSauXuLy() { return daDoiSauXuLy; }
    public void setDaDoiSauXuLy(boolean daDoiSauXuLy) { this.daDoiSauXuLy = daDoiSauXuLy; }

    public String getDauvan() { return dauvan; }
    public void setDauvan(String dauvan) { this.dauvan = dauvan; }

    // ---------------- Dẫn xuất ----------------
    public String getKhoa() {
        return loainguon + "-" + manguon;
    }

    public boolean isCoLogo() {
        return logo != null && !logo.trim().isEmpty();
    }

    public boolean isCoIn() {
        return (tenin != null && !tenin.trim().isEmpty()) || (soin != null && !soin.trim().isEmpty());
    }

    public int getSoLoi() {
        int n = 0;
        for (LoiBoCuc l : loi) {
            if (l.isLoi()) {
                n++;
            }
        }
        return n;
    }

    public int getSoCanhBao() {
        return loi.size() - getSoLoi();
    }

    /** 0 = hợp lệ, 1 = có cảnh báo, 2 = có lỗi. */
    public int getMucDo() {
        int m = 0;
        for (LoiBoCuc l : loi) {
            m = Math.max(m, l.getMucdo());
        }
        return m;
    }

    /** Còn việc cần QLSP xem: có lỗi / cảnh báo mà chưa được xử lý (hoặc nội dung đã đổi sau khi xử lý). */
    public boolean isCanXuLy() {
        return getMucDo() > 0 && xuly == XL_CHUA;
    }

    public boolean isDaXuLy() {
        return xuly != XL_CHUA;
    }

    public String getTenXuLy() {
        switch (xuly) {
            case XL_CHO_PHEP:
                return "Đã xác nhận cho phép";
            case XL_TU_CHOI:
                return "Đã từ chối vì lỗi";
            default:
                return daDoiSauXuLy ? "Đã đổi sau khi xử lý - cần xem lại" : "Chưa xử lý";
        }
    }

    /** Tóm tắt ngắn (lưu vào nhật ký, tối đa 500 ký tự). */
    public String getTomTat() {
        StringBuilder sb = new StringBuilder();
        for (LoiBoCuc l : loi) {
            if (sb.length() > 0) {
                sb.append(" | ");
            }
            sb.append(l.getNoidung());
            if (sb.length() > 480) {
                break;
            }
        }
        if (sb.length() > 500) {
            sb.setLength(497);
            sb.append("...");
        }
        return sb.toString();
    }

    /** Chi tiết đầy đủ, mỗi dòng "MÃ|mức|nội dung" (lưu vào nhật ký). */
    public String getChiTietLuu() {
        StringBuilder sb = new StringBuilder();
        for (LoiBoCuc l : loi) {
            if (sb.length() > 0) {
                sb.append('\n');
            }
            sb.append(l.getMa()).append('|').append(l.getMucdo()).append('|').append(l.getNoidung().replace('\n', ' '));
        }
        return sb.toString();
    }

    /** Lý do từ chối gửi cho khách (tối đa 255 ký tự - giới hạn cột ghi chú của luồng duyệt hiện có). */
    public String getLyDoTuChoi() {
        StringBuilder sb = new StringBuilder("Thiết kế không in được:");
        List<String> daGoiY = new ArrayList<>();
        for (LoiBoCuc l : loi) {
            if (l.isLoi()) {
                sb.append(' ').append(l.getNoidung());
                if (l.getGoiy() != null && !l.getGoiy().isEmpty() && !daGoiY.contains(l.getGoiy())) {
                    daGoiY.add(l.getGoiy());
                }
            }
        }
        for (String g : daGoiY) {
            sb.append(' ').append(g);
        }
        String s = sb.toString();
        if (s.length() > 255) {
            s = s.substring(0, 252) + "...";
        }
        return s;
    }
}
