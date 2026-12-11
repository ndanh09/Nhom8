package model;

import java.sql.Timestamp;

/**
 * Giao dịch thanh toán online của 1 đơn hàng (bảng thanhtoan_online), kèm tên phương thức,
 * tên khách và tổng tiền đơn hiện tại (các dòng chưa hủy) để đối soát.
 */
public class ThanhToanOnline {

    public static final String CHO = "Chờ thanh toán";             // khách chưa báo đã chuyển
    public static final String CHO_XAC_NHAN = "Chờ xác nhận";      // khách báo đã chuyển, chờ admin đối chiếu
    public static final String DA_THANH_TOAN = "Đã thanh toán";
    public static final String THAT_BAI = "Thất bại";
    public static final String DA_HOAN = "Đã hoàn tiền";

    // Hình thức thanh toán khi chuyển khoản: trả toàn bộ hoặc đặt cọc (phần còn lại trả khi nhận hàng)
    public static final String TOAN_BO = "TOANBO";
    public static final String DAT_COC = "DATCOC";
    /** Tỉ lệ đặt cọc (% giá trị đơn) áp dụng cho đơn mới. Muốn đổi mức cọc chỉ cần sửa số này. */
    public static final int TI_LE_COC = 30;

    /** Hình thức hợp lệ: chỉ DATCOC mới là đặt cọc, mọi giá trị khác (null, sai) coi là thanh toán toàn bộ. */
    public static String chuanHoaHinhThuc(String ht) {
        return DAT_COC.equals(ht) ? DAT_COC : TOAN_BO;
    }

    /** Tiền cọc = tổng đơn x tỉ lệ / 100 (làm tròn xuống đồng). */
    public static long tinhTienCoc(long tongdon, int tile) {
        return tongdon * tile / 100;
    }

    public static long tinhTienCoc(long tongdon) {
        return tinhTienCoc(tongdon, TI_LE_COC);
    }

    private int mathanhtoan;
    private int madonhang;
    private String maphuongthuc;
    private String tenphuongthuc;
    private long sotien;
    private String magiaodich;
    private String trangthai;
    private String ghichu;
    private String nguoitao;
    private Timestamp ngaytao;
    private String nguoixuly;
    private Timestamp ngayxacnhan;
    private Timestamp ngayhoan;
    private String lydo;
    private Timestamp ngaycapnhat;
    private String ghichukhach;
    private Timestamp ngaykhachbao;
    private String hinhthuc = TOAN_BO;   // TOANBO | DATCOC
    private int tiledatcoc;              // % cọc đã áp dụng khi tạo giao dịch (chỉ có nghĩa khi DATCOC)

    // thông tin đơn hàng
    private String hoten;
    private long tongdon;

    public ThanhToanOnline() {
    }

    public boolean isCho() { return CHO.equals(trangthai); }

    /** Khách đã báo chuyển khoản, đang chờ admin xác nhận. */
    public boolean isChoXacNhan() { return CHO_XAC_NHAN.equals(trangthai); }

    /** Giao dịch còn hiệu lực (chưa thất bại / chưa hoàn). */
    public boolean isConHieuLuc() { return isCho() || isChoXacNhan() || isDaThanhToan(); }

    /** Nội dung chuyển khoản khách cần ghi để admin đối chiếu. */
    public String getNoidung() { return "LODI ORD" + madonhang; }

    public boolean isDaThanhToan() { return DA_THANH_TOAN.equals(trangthai); }

    public boolean isThatBai() { return THAT_BAI.equals(trangthai); }

    public boolean isDaHoan() { return DA_HOAN.equals(trangthai); }

    /** Khách chọn đặt cọc (chỉ chuyển 1 phần trước, phần còn lại trả khi nhận hàng). */
    public boolean isDatCoc() { return DAT_COC.equals(hinhthuc); }

    public String getTenHinhThuc() {
        return isDatCoc() ? "Đặt cọc " + getTiLeCocApDung() + "%" : "Thanh toán toàn bộ";
    }

    /** Tỉ lệ cọc áp dụng; dữ liệu cũ chưa lưu tỉ lệ thì dùng mức mặc định. */
    public int getTiLeCocApDung() { return tiledatcoc > 0 ? tiledatcoc : TI_LE_COC; }

    /** Số tiền khách phải chuyển theo tổng đơn hiện tại: toàn bộ, hoặc đúng phần cọc. */
    public long getSoTienPhaiThu() {
        return isDatCoc() ? tinhTienCoc(tongdon, getTiLeCocApDung()) : tongdon;
    }

    /** Phần còn lại khách trả khi nhận hàng (chỉ có với đặt cọc). */
    public long getConlai() {
        return isDatCoc() ? Math.max(tongdon - sotien, 0) : 0;
    }

    /** Số tiền ghi nhận khác số tiền phải thu theo tổng đơn hiện tại (chỉ xét giao dịch còn hiệu lực). */
    public boolean isLechTien() {
        return isConHieuLuc() && tongdon > 0 && sotien != getSoTienPhaiThu();
    }

    /** Đơn đã bị hủy hết nhưng giao dịch vẫn còn hiệu lực -> admin cần xử lý (thất bại hoặc hoàn tiền). */
    public boolean isDonDaHuy() {
        return isConHieuLuc() && tongdon <= 0;
    }

    public int getMathanhtoan() { return mathanhtoan; }
    public void setMathanhtoan(int mathanhtoan) { this.mathanhtoan = mathanhtoan; }

    public int getMadonhang() { return madonhang; }
    public void setMadonhang(int madonhang) { this.madonhang = madonhang; }

    public String getMaphuongthuc() { return maphuongthuc; }
    public void setMaphuongthuc(String maphuongthuc) { this.maphuongthuc = maphuongthuc; }

    public String getTenphuongthuc() { return tenphuongthuc; }
    public void setTenphuongthuc(String tenphuongthuc) { this.tenphuongthuc = tenphuongthuc; }

    public long getSotien() { return sotien; }
    public void setSotien(long sotien) { this.sotien = sotien; }

    public String getMagiaodich() { return magiaodich; }
    public void setMagiaodich(String magiaodich) { this.magiaodich = magiaodich; }

    public String getTrangthai() { return trangthai; }
    public void setTrangthai(String trangthai) { this.trangthai = trangthai; }

    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }

    public String getNguoitao() { return nguoitao; }
    public void setNguoitao(String nguoitao) { this.nguoitao = nguoitao; }

    public Timestamp getNgaytao() { return ngaytao; }
    public void setNgaytao(Timestamp ngaytao) { this.ngaytao = ngaytao; }

    public String getNguoixuly() { return nguoixuly; }
    public void setNguoixuly(String nguoixuly) { this.nguoixuly = nguoixuly; }

    public Timestamp getNgayxacnhan() { return ngayxacnhan; }
    public void setNgayxacnhan(Timestamp ngayxacnhan) { this.ngayxacnhan = ngayxacnhan; }

    public Timestamp getNgayhoan() { return ngayhoan; }
    public void setNgayhoan(Timestamp ngayhoan) { this.ngayhoan = ngayhoan; }

    public String getLydo() { return lydo; }
    public void setLydo(String lydo) { this.lydo = lydo; }

    public Timestamp getNgaycapnhat() { return ngaycapnhat; }
    public void setNgaycapnhat(Timestamp ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public long getTongdon() { return tongdon; }
    public void setTongdon(long tongdon) { this.tongdon = tongdon; }

    public String getGhichukhach() { return ghichukhach; }
    public void setGhichukhach(String ghichukhach) { this.ghichukhach = ghichukhach; }

    public Timestamp getNgaykhachbao() { return ngaykhachbao; }
    public void setNgaykhachbao(Timestamp ngaykhachbao) { this.ngaykhachbao = ngaykhachbao; }

    public String getHinhthuc() { return hinhthuc; }
    public void setHinhthuc(String hinhthuc) { this.hinhthuc = chuanHoaHinhThuc(hinhthuc); }

    public int getTiledatcoc() { return tiledatcoc; }
    public void setTiledatcoc(int tiledatcoc) { this.tiledatcoc = tiledatcoc; }
}
