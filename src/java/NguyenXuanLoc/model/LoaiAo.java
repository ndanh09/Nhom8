package model;

/**
 * Loại áo khi đặt (bảng loaiao): dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in.
 * Dòng giỏ không có loại (loaiao = NULL) là áo cầu thủ thường.
 */
public class LoaiAo {

    public static final String DU_BI = "DUBI";
    public static final String THU_MON = "THUMON";
    public static final String DOI_TRUONG = "DOITRUONG";
    public static final String BAN_HUAN_LUYEN = "BANHUANLUYEN";
    public static final String KHONG_IN = "KHONGIN";

    private String ma;
    private String ten;
    private String mota;
    private int phuthu;          // phụ thu cho mỗi áo, ĐÃ NẰM TRONG giaban của dòng giỏ
    private boolean trangthai;   // true = đang bán
    private int thutu;

    /** Tên hiển thị theo mã (dùng khi chỉ có mã, ví dụ trên dòng đơn hàng). */
    public static String tenTheoMa(String ma) {
        if (ma == null) {
            return "";
        }
        switch (ma) {
            case DU_BI: return "Áo dự phòng";
            case THU_MON: return "Áo thủ môn";
            case DOI_TRUONG: return "Áo đội trưởng";
            case BAN_HUAN_LUYEN: return "Áo ban huấn luyện";
            case KHONG_IN: return "Áo không in tên và số";
            default: return ma;
        }
    }

    public String getMa() { return ma; }
    public void setMa(String ma) { this.ma = ma; }
    public String getTen() { return ten; }
    public void setTen(String ten) { this.ten = ten; }
    public String getMota() { return mota; }
    public void setMota(String mota) { this.mota = mota; }
    public int getPhuthu() { return phuthu; }
    public void setPhuthu(int phuthu) { this.phuthu = phuthu; }
    public boolean isTrangthai() { return trangthai; }
    public void setTrangthai(boolean trangthai) { this.trangthai = trangthai; }
    public int getThutu() { return thutu; }
    public void setThutu(int thutu) { this.thutu = thutu; }
}
