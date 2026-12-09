package model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Video giới thiệu sản phẩm. Admin quản lý ở /quanlyvideo.
 *
 * Nguồn video: loai = "youtube" (nguon = ID 11 ký tự) hoặc "file" (nguon = tên file đã tải lên, phát qua /videofile/...).
 * Chỗ hiển thị (độc lập, chọn nhiều hoặc không chọn): trang chủ, trang sản phẩm, trang chi tiết của sản phẩm được gắn.
 * Chỉ video có dang = true (đã đăng) khách mới thấy; dang = false là nháp.
 */
public class VideoGioiThieu {

    public static final String YOUTUBE = "youtube";
    public static final String FILE = "file";

    private int id;
    private String tieude;
    private String mota;
    private String loai = YOUTUBE;
    private String nguon;
    private String hinhanh;
    private boolean dang;
    private boolean hienTrangChu;
    private boolean hienSanPham;
    private int thutu;
    private Timestamp ngaytao;
    private Timestamp ngaycapnhat;
    private List<String> dsSanPham = new ArrayList<>();
    private int soSanPham;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTieude() { return tieude; }
    public void setTieude(String tieude) { this.tieude = tieude; }
    public String getMota() { return mota; }
    public void setMota(String mota) { this.mota = mota; }
    public String getLoai() { return loai; }
    public void setLoai(String loai) { this.loai = FILE.equals(loai) ? FILE : YOUTUBE; }
    public String getNguon() { return nguon; }
    public void setNguon(String nguon) { this.nguon = nguon; }
    public String getHinhanh() { return hinhanh; }
    public void setHinhanh(String hinhanh) { this.hinhanh = hinhanh; }
    public boolean isDang() { return dang; }
    public void setDang(boolean dang) { this.dang = dang; }
    public boolean isHienTrangChu() { return hienTrangChu; }
    public void setHienTrangChu(boolean v) { this.hienTrangChu = v; }
    public boolean isHienSanPham() { return hienSanPham; }
    public void setHienSanPham(boolean v) { this.hienSanPham = v; }
    public int getThutu() { return thutu; }
    public void setThutu(int thutu) { this.thutu = thutu; }
    public Timestamp getNgaytao() { return ngaytao; }
    public void setNgaytao(Timestamp ngaytao) { this.ngaytao = ngaytao; }
    public Timestamp getNgaycapnhat() { return ngaycapnhat; }
    public void setNgaycapnhat(Timestamp ngaycapnhat) { this.ngaycapnhat = ngaycapnhat; }
    public List<String> getDsSanPham() { return dsSanPham; }
    public void setDsSanPham(List<String> ds) { this.dsSanPham = ds == null ? new ArrayList<String>() : ds; }
    public int getSoSanPham() { return soSanPham; }
    public void setSoSanPham(int soSanPham) { this.soSanPham = soSanPham; }

    public boolean isYoutube() { return YOUTUBE.equals(loai); }
    public boolean isFile() { return FILE.equals(loai); }

    /** Có ảnh bìa tự tải lên hay không. */
    public boolean isCoAnh() {
        return hinhanh != null && !hinhanh.trim().isEmpty();
    }

    /** Kiểu MIME của file tải lên (theo đuôi). */
    public String getMime() {
        String n = nguon == null ? "" : nguon.toLowerCase();
        return n.endsWith(".webm") ? "video/webm" : n.endsWith(".ogv") ? "video/ogg" : "video/mp4";
    }

    /** Link nhúng YouTube (youtube-nocookie, không theo dõi). Chỉ dùng khi isYoutube(). */
    public String getEmbedUrl() {
        return "https://www.youtube-nocookie.com/embed/" + nguon + "?rel=0";
    }

    /** Ảnh thu nhỏ do YouTube cấp (dùng khi không có ảnh bìa). Rỗng nếu là file tải lên. */
    public String getYoutubeThumb() {
        return isYoutube() && nguon != null ? "https://i.ytimg.com/vi/" + nguon + "/hqdefault.jpg" : "";
    }

    public String getMotaHienThi() {
        if (mota == null) {
            return "";
        }
        String s = mota.replaceAll("\\s+", " ").trim();
        return s.length() > 160 ? s.substring(0, 157).trim() + "..." : s;
    }

    public boolean isGanSanPham(String ten) {
        return ten != null && dsSanPham.contains(ten);
    }

    private static final Pattern ID11 = Pattern.compile("^[A-Za-z0-9_-]{11}$");
    private static final Pattern TRONG_LINK = Pattern.compile(
            "(?:youtu\\.be/|youtube(?:-nocookie)?\\.com/(?:watch\\?(?:[^#\\s]*&)?v=|embed/|shorts/|live/|v/))([A-Za-z0-9_-]{11})");

    /**
     * Lấy ID video từ link YouTube (watch?v=, youtu.be/, embed/, shorts/, live/) hoặc chính ID 11 ký tự.
     * @return ID hợp lệ, hoặc null nếu không nhận ra (chống nhập link lạ / mã độc).
     */
    public static String trichYoutubeId(String s) {
        if (s == null) {
            return null;
        }
        s = s.trim();
        if (ID11.matcher(s).matches()) {
            return s;
        }
        Matcher m = TRONG_LINK.matcher(s);
        return m.find() ? m.group(1) : null;
    }
}
