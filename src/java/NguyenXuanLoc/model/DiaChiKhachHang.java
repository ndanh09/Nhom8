package model;

import java.util.List;

/** Một địa chỉ trong sổ địa chỉ của khách (bảng diachi_khachhang). */
public class DiaChiKhachHang {

    private int id;
    private String makhachhang;
    private String hoten;
    private String sodienthoai;
    private String diachi;      // số nhà, tên đường
    private Integer tinhId;
    private String tinhTen;
    private Integer quanId;
    private String quanTen;
    private String phuongMa;
    private String phuongTen;
    private boolean macdinh;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getMakhachhang() { return makhachhang; }
    public void setMakhachhang(String v) { this.makhachhang = v; }
    public String getHoten() { return hoten; }
    public void setHoten(String v) { this.hoten = v; }
    public String getSodienthoai() { return sodienthoai; }
    public void setSodienthoai(String v) { this.sodienthoai = v; }
    public String getDiachi() { return diachi; }
    public void setDiachi(String v) { this.diachi = v; }
    public Integer getTinhId() { return tinhId; }
    public void setTinhId(Integer v) { this.tinhId = v; }
    public String getTinhTen() { return tinhTen; }
    public void setTinhTen(String v) { this.tinhTen = v; }
    public Integer getQuanId() { return quanId; }
    public void setQuanId(Integer v) { this.quanId = v; }
    public String getQuanTen() { return quanTen; }
    public void setQuanTen(String v) { this.quanTen = v; }
    public String getPhuongMa() { return phuongMa; }
    public void setPhuongMa(String v) { this.phuongMa = v; }
    public String getPhuongTen() { return phuongTen; }
    public void setPhuongTen(String v) { this.phuongTen = v; }
    public boolean isMacdinh() { return macdinh; }
    public void setMacdinh(boolean v) { this.macdinh = v; }

    private static String cat(String s, int max) {
        if (s == null) { return null; }
        s = s.trim();
        return s.length() > max ? s.substring(0, max) : s;
    }

    /** Chuẩn hóa độ dài + kiểm tra bắt buộc. Trả về lỗi (tiếng Việt) hoặc null nếu hợp lệ. */
    public String chuanHoaVaKiemTra() {
        hoten = cat(hoten, 100);
        sodienthoai = cat(sodienthoai, 20);
        diachi = cat(diachi, 255);
        tinhTen = cat(tinhTen, 100);
        quanTen = cat(quanTen, 100);
        phuongMa = cat(phuongMa, 20);
        phuongTen = cat(phuongTen, 100);
        if (hoten == null || hoten.isEmpty()) { return "Vui lòng nhập họ và tên."; }
        if (sodienthoai == null || !sodienthoai.matches("[0-9+.\\- ]{8,20}")) { return "Số điện thoại không hợp lệ."; }
        if (tinhTen == null || tinhTen.isEmpty()) { return "Vui lòng chọn tỉnh/thành phố."; }
        if (diachi == null || diachi.isEmpty()) { return "Vui lòng nhập địa chỉ cụ thể (số nhà, tên đường)."; }
        return null;
    }

    private static String q(String s) {
        if (s == null) { return "null"; }
        StringBuilder b = new StringBuilder("\"");
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': b.append("\\\""); break;
                case '\\': b.append("\\\\"); break;
                case '\n': b.append("\\n"); break;
                case '\r': b.append("\\r"); break;
                case '\t': b.append("\\t"); break;
                case '<': b.append("\\u003c"); break;   // an toàn khi nhúng JSON vào <script>
                case '>': b.append("\\u003e"); break;
                case '&': b.append("\\u0026"); break;
                default:
                    if (c < 0x20) { b.append(String.format("\\u%04x", (int) c)); } else { b.append(c); }
            }
        }
        return b.append('"').toString();
    }

    public String toJson() {
        return "{\"id\":" + id + ",\"hoten\":" + q(hoten) + ",\"sodienthoai\":" + q(sodienthoai)
                + ",\"diachi\":" + q(diachi) + ",\"tinhId\":" + (tinhId == null ? "null" : tinhId)
                + ",\"tinhTen\":" + q(tinhTen) + ",\"quanId\":" + (quanId == null ? "null" : quanId)
                + ",\"quanTen\":" + q(quanTen) + ",\"phuongMa\":" + q(phuongMa) + ",\"phuongTen\":" + q(phuongTen)
                + ",\"macdinh\":" + macdinh + "}";
    }

    public static String jsonDanhSach(List<DiaChiKhachHang> ds) {
        StringBuilder b = new StringBuilder("[");
        for (int i = 0; i < ds.size(); i++) {
            if (i > 0) { b.append(','); }
            b.append(ds.get(i).toJson());
        }
        return b.append(']').toString();
    }
}
