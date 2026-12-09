package model;

import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 1 thiết kế MÀU SẮC ÁO của khách (bảng thietkemauao, xem migration_thietkemau.sql):
 * màu từng bộ phận (thân, tay, cổ, bo tay, viền, họa tiết) dạng mã HEX #RRGGBB + logo.
 */
public class ThietKeMauAo {

    public static final int MOI = 0;
    public static final int DA_DUYET = 1;
    public static final int TU_CHOI = 2;

    /** Kiểu họa tiết cho phép (khóa -> tên hiển thị). Khóa khớp với LodiAo.svg() trong lodi-thietkemau.js. */
    public static final Map<String, String> KIEU_HOA_TIET;
    /** Vị trí đặt logo. */
    public static final Map<String, String> VI_TRI_LOGO;
    /** Cỡ logo. */
    public static final Map<String, String> CO_LOGO;

    static {
        Map<String, String> m = new LinkedHashMap<>();
        m.put("none", "Không họa tiết");
        m.put("socdoc", "Sọc dọc");
        m.put("socngang", "Sọc ngang");
        m.put("chambi", "Chấm bi");
        m.put("cheo", "Sọc chéo");
        m.put("caro", "Caro");
        KIEU_HOA_TIET = Collections.unmodifiableMap(m);

        m = new LinkedHashMap<>();
        m.put("nguc-trai", "Ngực trái");
        m.put("nguc-phai", "Ngực phải");
        m.put("giua-nguc", "Giữa ngực");
        m.put("tay-trai", "Tay trái");
        VI_TRI_LOGO = Collections.unmodifiableMap(m);

        m = new LinkedHashMap<>();
        m.put("S", "Nhỏ");
        m.put("M", "Vừa");
        m.put("L", "Lớn");
        CO_LOGO = Collections.unmodifiableMap(m);
    }

    private int mathietke;
    private String makhachhang;
    private String hoten;            // chỉ có khi admin xem danh sách (join bảng dangky)
    private String tenthietke;
    private String mauthan = "#C8102E";
    private String mautay = "#C8102E";
    private String mauco = "#FFFFFF";
    private String maubotay = "#FFFFFF";
    private String mauvien = "#0D0D0E";
    private String mauhoatiet = "#FFFFFF";
    private String kieuhoatiet = "none";
    private String logo;
    private String vitrilogo = "nguc-trai";
    private String cologo = "M";
    private String ghichu;
    private int trangthai = MOI;
    private String ghichuadmin;
    private String ngaytao;          // đã định dạng dd/MM/yyyy HH:mm
    private String ngaycapnhat;

    public ThietKeMauAo() {
    }

    public int getMathietke() { return mathietke; }
    public void setMathietke(int mathietke) { this.mathietke = mathietke; }

    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String makhachhang) { this.makhachhang = makhachhang; }

    public String getHoten() { return hoten; }
    public void setHoten(String hoten) { this.hoten = hoten; }

    public String getTenthietke() { return tenthietke; }
    public void setTenthietke(String tenthietke) { this.tenthietke = tenthietke; }

    public String getMauthan() { return mauthan; }
    public void setMauthan(String mauthan) { this.mauthan = mauthan; }

    public String getMautay() { return mautay; }
    public void setMautay(String mautay) { this.mautay = mautay; }

    public String getMauco() { return mauco; }
    public void setMauco(String mauco) { this.mauco = mauco; }

    public String getMaubotay() { return maubotay; }
    public void setMaubotay(String maubotay) { this.maubotay = maubotay; }

    public String getMauvien() { return mauvien; }
    public void setMauvien(String mauvien) { this.mauvien = mauvien; }

    public String getMauhoatiet() { return mauhoatiet; }
    public void setMauhoatiet(String mauhoatiet) { this.mauhoatiet = mauhoatiet; }

    public String getKieuhoatiet() { return kieuhoatiet; }
    public void setKieuhoatiet(String kieuhoatiet) { this.kieuhoatiet = kieuhoatiet; }

    public String getLogo() { return logo; }
    public void setLogo(String logo) { this.logo = logo; }

    public String getVitrilogo() { return vitrilogo; }
    public void setVitrilogo(String vitrilogo) { this.vitrilogo = vitrilogo; }

    public String getCologo() { return cologo; }
    public void setCologo(String cologo) { this.cologo = cologo; }

    public String getGhichu() { return ghichu; }
    public void setGhichu(String ghichu) { this.ghichu = ghichu; }

    public int getTrangthai() { return trangthai; }
    public void setTrangthai(int trangthai) { this.trangthai = trangthai; }

    public String getGhichuadmin() { return ghichuadmin; }
    public void setGhichuadmin(String ghichuadmin) { this.ghichuadmin = ghichuadmin; }

    public String getNgaytao() { return ngaytao; }
    public void setNgaytao(String ngaytao) { this.ngaytao = ngaytao; }

    public String getNgaycapnhat() { return ngaycapnhat; }
    public void setNgaycapnhat(String ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }

    public boolean isCoLogo() {
        return logo != null && !logo.trim().isEmpty();
    }

    public String getTenTrangThai() {
        switch (trangthai) {
            case DA_DUYET:
                return "Đã duyệt";
            case TU_CHOI:
                return "Từ chối";
            default:
                return "Mới";
        }
    }

    public String getTenKieuHoaTiet() {
        String t = KIEU_HOA_TIET.get(kieuhoatiet);
        return t != null ? t : kieuhoatiet;
    }

    public String getTenViTriLogo() {
        String t = VI_TRI_LOGO.get(vitrilogo);
        return t != null ? t : vitrilogo;
    }

    public String getTenCoLogo() {
        String t = CO_LOGO.get(cologo);
        return t != null ? t : cologo;
    }
}
