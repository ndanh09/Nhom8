package model;

import java.util.regex.Pattern;

/**
 * BẢN CHỤP thiết kế màu áo gắn vào 1 dòng giỏ hàng / 1 dòng đơn hàng (cột motamau của giohang + trangthai).
 *
 * Vì sao phải chụp lại: khách có thể sửa / xóa thiết kế trong "Thiết kế của tôi" sau khi đã đặt mua,
 * nhưng đơn đã đặt phải giữ đúng màu lúc khách bấm mua để cửa hàng may đúng.
 *
 * Định dạng lưu (1 dòng, ngăn cách bằng '|'):
 *   v1|tên thiết kế|thân|tay|cổ|bo tay|viền|họa tiết|kiểu họa tiết|logo|vị trí logo|cỡ logo
 */
public class MauAoChup {

    private static final String PHIEN_BAN = "v1";
    private static final Pattern HEX6 = Pattern.compile("^#[0-9A-Fa-f]{6}$");

    private String ten;
    private String than;
    private String tay;
    private String co;
    private String botay;
    private String vien;
    private String hoatiet;
    private String kieu;
    private String logo;
    private String vitri;
    private String cologo;

    public MauAoChup() {
    }

    /** Chụp từ 1 thiết kế đã được server kiểm tra hợp lệ. */
    public static MauAoChup tu(ThietKeMauAo t) {
        MauAoChup m = new MauAoChup();
        m.ten = t.getTenthietke() == null ? "" : t.getTenthietke().replace('|', '/');
        m.than = t.getMauthan();
        m.tay = t.getMautay();
        m.co = t.getMauco();
        m.botay = t.getMaubotay();
        m.vien = t.getMauvien();
        m.hoatiet = t.getMauhoatiet();
        m.kieu = t.getKieuhoatiet();
        m.logo = t.getLogo() == null ? "" : t.getLogo().replace('|', '_');
        m.vitri = t.getVitrilogo();
        m.cologo = t.getCologo();
        return m;
    }

    /** @return chuỗi lưu vào cột motamau. */
    public String ma() {
        return String.join("|", PHIEN_BAN, ten, than, tay, co, botay, vien, hoatiet, kieu, logo, vitri, cologo);
    }

    /** @return bản chụp; null nếu chuỗi rỗng / sai định dạng / có mã màu không hợp lệ. */
    public static MauAoChup doc(String s) {
        if (s == null || s.trim().isEmpty()) {
            return null;
        }
        String[] p = s.split("\\|", -1);
        if (p.length != 12 || !PHIEN_BAN.equals(p[0])) {
            return null;
        }
        for (int i = 2; i <= 7; i++) {
            if (!HEX6.matcher(p[i]).matches()) {
                return null;
            }
        }
        if (!ThietKeMauAo.KIEU_HOA_TIET.containsKey(p[8]) || !ThietKeMauAo.VI_TRI_LOGO.containsKey(p[10])
                || !ThietKeMauAo.CO_LOGO.containsKey(p[11])) {
            return null;
        }
        MauAoChup m = new MauAoChup();
        m.ten = p[1];
        m.than = p[2].toUpperCase();
        m.tay = p[3].toUpperCase();
        m.co = p[4].toUpperCase();
        m.botay = p[5].toUpperCase();
        m.vien = p[6].toUpperCase();
        m.hoatiet = p[7].toUpperCase();
        m.kieu = p[8];
        m.logo = p[9];
        m.vitri = p[10];
        m.cologo = p[11];
        return m;
    }

    public String getTen() { return ten; }
    public String getThan() { return than; }
    public String getTay() { return tay; }
    public String getCo() { return co; }
    public String getBotay() { return botay; }
    public String getVien() { return vien; }
    public String getHoatiet() { return hoatiet; }
    public String getKieu() { return kieu; }
    public String getLogo() { return logo; }
    public String getVitri() { return vitri; }
    public String getCologo() { return cologo; }

    public boolean isCoLogo() {
        return logo != null && !logo.isEmpty();
    }

    public boolean isCoHoaTiet() {
        return kieu != null && !"none".equals(kieu);
    }

    public String getTenKieu() {
        return ThietKeMauAo.KIEU_HOA_TIET.get(kieu);
    }

    public String getTenViTri() {
        return ThietKeMauAo.VI_TRI_LOGO.get(vitri);
    }

    public String getTenCo() {
        return ThietKeMauAo.CO_LOGO.get(cologo);
    }
}
