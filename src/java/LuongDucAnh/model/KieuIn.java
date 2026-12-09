package model;

import java.util.LinkedHashMap;
import java.util.Map;

/** 1 kiểu in (thiết kế) trong bảng kieuin do admin quản lý: màu chữ + font + phí in cho mỗi áo. */
public class KieuIn {

    /** Các font cho phép (khóa -> tên hiển thị). Khóa dùng làm class CSS "fb-<khóa>" (lodi-inan.css). */
    public static final Map<String, String> FONTS = new LinkedHashMap<>();

    static {
        FONTS.put("classic", "Cổ điển");
        FONTS.put("block", "Đậm khối");
        FONTS.put("modern", "Hiện đại");
        FONTS.put("serif", "Có chân");
    }

    private int makieu;
    private String tenkieu;
    private String mota;
    private int phi;
    private String mauchu = "#FFFFFF";
    private String kieuchu = "classic";
    private boolean trangthai = true;
    private int thutu;
    private int soDaDung;     // số dòng giỏ + dòng đơn đang dùng kiểu này (chỉ để admin biết có xóa được không)

    public KieuIn() {
    }

    public int getMakieu() { return makieu; }
    public void setMakieu(int makieu) { this.makieu = makieu; }

    public String getTenkieu() { return tenkieu; }
    public void setTenkieu(String tenkieu) { this.tenkieu = tenkieu; }

    public String getMota() { return mota; }
    public void setMota(String mota) { this.mota = mota; }

    public int getPhi() { return phi; }
    public void setPhi(int phi) { this.phi = phi; }

    public String getMauchu() { return mauchu; }
    public void setMauchu(String mauchu) { this.mauchu = mauchu; }

    public String getKieuchu() { return kieuchu; }
    public void setKieuchu(String kieuchu) { this.kieuchu = kieuchu; }

    public boolean isTrangthai() { return trangthai; }
    public void setTrangthai(boolean trangthai) { this.trangthai = trangthai; }

    public int getThutu() { return thutu; }
    public void setThutu(int thutu) { this.thutu = thutu; }

    public int getSoDaDung() { return soDaDung; }
    public void setSoDaDung(int soDaDung) { this.soDaDung = soDaDung; }

    public String getTenFont() {
        String t = FONTS.get(kieuchu);
        return t != null ? t : kieuchu;
    }
}
