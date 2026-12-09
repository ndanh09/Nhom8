package util;

import java.awt.BasicStroke;
import java.awt.Shape;
import java.awt.geom.Area;
import java.awt.geom.Path2D;
import java.awt.geom.PathIterator;
import java.awt.geom.Rectangle2D;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Pattern;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import model.LoiBoCuc;
import model.ThietKeMauAo;

/**
 * KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN (luồng Quản lý sản phẩm) - phần TÍNH TOÁN, không đụng DB / servlet.
 *
 * Kiểm tra 3 nhóm:
 *  1) LOGO trên áo thiết kế (mặt trước): khung logo THẬT SỰ được vẽ (vị trí + cỡ + tỉ lệ ảnh) có nằm trọn trong VÙNG IN
 *     an toàn của vị trí đó không. Hình học áo (thân, tay, cổ, bo tay, viền gấu) chép đúng từ LodiAo.svg() trong
 *     js/lodi-thietkemau.js nên kết quả khớp với bản xem trước khách thấy. Logo bị tính là "vượt vùng in" khi:
 *     ra ngoài mép áo / đè lên cổ áo / đè lên bo tay / đè lên viền gấu / sát mép (lề an toàn LE_AN_TOAN).
 *  2) BỐ CỤC màu: họa tiết gần trùng màu thân / tay (gần như không nhìn thấy), logo quá dẹt, thiếu file logo.
 *  3) IN TÊN + SỐ (mặt lưng): chiều rộng chữ (đo theo phông thật, xem PhongChuIn) có vượt vùng in lưng không;
 *     ký tự không có trong phông; chữ in gần trùng màu thân áo (chỉ biết màu thân với áo thiết kế).
 *
 * Mọi hằng số quy ước nằm ở đầu file này - muốn đổi vùng in / ngưỡng chỉ sửa ở đây.
 */
public final class KiemTraBoCuc {

    private KiemTraBoCuc() {
    }

    // ==================================================================
    // THAM SỐ (đổi ở đây)
    // ==================================================================
    /** 1 đơn vị bản vẽ áo (viewBox 400 x 330) = bao nhiêu cm trên áo thật. Áo thật: ngực ~54 cm ~ 136 đơn vị -> ~0,2 cm/đơn vị là cỡ logo hợp lý (cỡ M ~ 7,6 cm). */
    public static final double DON_VI_CM = 0.2;
    /** Lề an toàn quanh mép áo / cổ / bo tay / viền gấu (đơn vị bản vẽ; 2,5 đơn vị = 0,5 cm). */
    public static final double LE_AN_TOAN = 2.5;
    /** Tỉ lệ diện tích logo nằm ngoài vùng in từ mức này là LỖI (dưới mức này là cảnh báo). */
    public static final double NGUONG_LOI = 0.05;
    /** Dưới mức này coi như không có (tránh báo vì sai số hình học). */
    public static final double NGUONG_CANH_BAO = 0.005;
    /** Chỉ báo "sát mép" khi từ mức này của diện tích logo nằm trong dải lề an toàn (chạm lề nhẹ thì bỏ qua). */
    public static final double NGUONG_SAT_MEP = 0.05;
    /** Logo có cạnh dài / cạnh ngắn vượt mức này là "quá dẹt". */
    public static final double NGUONG_DET = 3.0;

    /** Vùng in lưng: bề rộng (cm) dành cho tên / số. */
    public static final double LUNG_RONG_CM = 40.0;
    /** Chiều cao chữ hoa chuẩn của tên và của số lưng áo (cm). */
    public static final double TEN_CAO_CM = 5.0;
    public static final double SO_CAO_CM = 20.0;
    /** Xưởng in được phép thu nhỏ chữ tới mức này (tỉ lệ so với chuẩn). Nhỏ hơn thì chữ quá bé -> LỖI. 0,6 = chữ tên cao 3 cm. */
    public static final double THU_NHO_TOI_THIEU = 0.6;

    /** Tương phản WCAG (tỉ lệ sáng) giữa chữ in và thân áo: dưới mức 1 = LỖI, dưới mức 2 = CẢNH BÁO. */
    public static final double TUONG_PHAN_LOI = 1.5;
    public static final double TUONG_PHAN_CANH_BAO = 3.0;
    /** Họa tiết có tương phản với thân / tay dưới mức này thì coi là không nhìn thấy. */
    public static final double TUONG_PHAN_HOA_TIET = 1.2;

    private static final Pattern HEX6 = Pattern.compile("^#[0-9A-Fa-f]{6}$");

    // ==================================================================
    // DỮ LIỆU ĐẦU VÀO
    // ==================================================================
    /** Những gì cần để kiểm tra 1 thiết kế / 1 dòng đơn (null / rỗng = không có). */
    public static final class DauVao {

        public String than, tay, hoatiet, kieu;
        public String logo, vitri, cologo;
        public String tenin, soin, fontin, mauin;

        public boolean coLogo() {
            return logo != null && !logo.trim().isEmpty();
        }

        public boolean coIn() {
            return (tenin != null && !tenin.trim().isEmpty()) || (soin != null && !soin.trim().isEmpty());
        }
    }

    /** Kích thước file logo (px). */
    public static final class AnhLogo {

        public static final AnhLogo THIEU = new AnhLogo(false, 0, 0);
        public static final AnhLogo KHONG_DOC = new AnhLogo(true, 0, 0);

        public final boolean tonTai;
        public final int rong;
        public final int cao;

        public AnhLogo(boolean tonTai, int rong, int cao) {
            this.tonTai = tonTai;
            this.rong = rong;
            this.cao = cao;
        }

        public boolean docDuoc() {
            return tonTai && rong > 0 && cao > 0;
        }
    }

    // ==================================================================
    // HÌNH HỌC ÁO (chép từ LodiAo.svg - lodi-thietkemau.js; viewBox "0 20 400 330")
    // ==================================================================
    private static final Map<String, double[]> VI_TRI = new LinkedHashMap<>();   // khóa -> {x, y, cỡ tối đa}
    private static final Map<String, Double> CO_LOGO = new LinkedHashMap<>();
    private static final String[] THU_TU_CO = {"L", "M", "S"};
    private static final String[] THU_TU_VI_TRI = {"giua-nguc", "nguc-phai", "nguc-trai", "tay-trai"};

    private static final Area THAN, TAY_PHAI, BO_TAY, CO_AO, VIEN_GAU, VUNG_NGUC, VUNG_TAY;
    private static final String PATH_VUNG_NGUC, PATH_VUNG_TAY;

    static {
        VI_TRI.put("nguc-trai", new double[]{232, 106, 60});   // ngực TRÁI của người mặc = bên phải khi nhìn vào ảnh
        VI_TRI.put("nguc-phai", new double[]{168, 106, 60});
        VI_TRI.put("giua-nguc", new double[]{200, 160, 90});
        VI_TRI.put("tay-trai", new double[]{328, 124, 36});
        CO_LOGO.put("S", 26.0);
        CO_LOGO.put("M", 38.0);
        CO_LOGO.put("L", 54.0);

        Path2D.Double body = new Path2D.Double();
        body.moveTo(128, 56);
        body.lineTo(150, 56);
        body.quadTo(200, 106, 250, 56);
        body.lineTo(272, 56);
        body.lineTo(268, 148);
        body.lineTo(284, 336);
        body.lineTo(116, 336);
        body.lineTo(132, 148);
        body.closePath();
        Path2D.Double tayPhai = poly(272, 56, 354, 106, 330, 176, 268, 148);
        Path2D.Double boTay = poly(354, 106, 330, 176, 317, 169.5, 341, 100.5);
        Path2D.Double duongCo = new Path2D.Double();
        duongCo.moveTo(146, 55);
        duongCo.quadTo(200, 110, 254, 55);
        Path2D.Double lo = new Path2D.Double();      // lỗ cổ (khoảng trống giữa đỉnh vai và đường cong cổ)
        lo.moveTo(150, 56);
        lo.quadTo(200, 106, 250, 56);
        lo.closePath();

        THAN = new Area(body);
        TAY_PHAI = new Area(tayPhai);
        BO_TAY = new Area(boTay);
        CO_AO = vien(duongCo, 14.5);      // dải cổ áo đang vẽ (nét 12 + viền 1,25 mỗi bên)
        CO_AO.add(new Area(lo));
        Area gau = new Area(new Rectangle2D.Double(100, 322, 200, 16));
        gau.intersect(THAN);
        VIEN_GAU = gau;

        // Vùng in AN TOÀN = vùng áo trừ lề an toàn quanh mép, cổ, viền gấu / bo tay
        Area n = new Area(body);
        n.subtract(vien(body, 2 * LE_AN_TOAN));
        n.subtract(vien(duongCo, 14.5 + 2 * LE_AN_TOAN));
        n.subtract(new Area(new Rectangle2D.Double(100, 322 - LE_AN_TOAN, 200, 40)));
        VUNG_NGUC = n;

        Area t = new Area(tayPhai);
        t.subtract(vien(tayPhai, 2 * LE_AN_TOAN));
        t.subtract(BO_TAY);
        t.subtract(vien(boTay, 2 * LE_AN_TOAN));
        VUNG_TAY = t;

        PATH_VUNG_NGUC = svgPath(VUNG_NGUC);
        PATH_VUNG_TAY = svgPath(VUNG_TAY);
    }

    private static Path2D.Double poly(double... xy) {
        Path2D.Double p = new Path2D.Double();
        p.moveTo(xy[0], xy[1]);
        for (int i = 2; i < xy.length; i += 2) {
            p.lineTo(xy[i], xy[i + 1]);
        }
        p.closePath();
        return p;
    }

    /** Dải bao quanh đường nét s với bề rộng w (nét tròn, đều 2 phía). */
    private static Area vien(Shape s, double w) {
        return new Area(new BasicStroke((float) w, BasicStroke.CAP_ROUND, BasicStroke.JOIN_ROUND).createStrokedShape(s));
    }

    /** Diện tích (đơn vị bản vẽ^2) của 1 vùng. */
    static double dienTich(Area a) {
        if (a.isEmpty()) {
            return 0;
        }
        double tong = 0;
        double[] c = new double[6];
        double sx = 0, sy = 0, px = 0, py = 0;
        boolean dangVe = false;
        PathIterator it = a.getPathIterator(null, 0.01);
        while (!it.isDone()) {
            switch (it.currentSegment(c)) {
                case PathIterator.SEG_MOVETO:
                    if (dangVe) {
                        tong += px * sy - sx * py;
                    }
                    sx = c[0];
                    sy = c[1];
                    px = sx;
                    py = sy;
                    dangVe = true;
                    break;
                case PathIterator.SEG_LINETO:
                    tong += px * c[1] - c[0] * py;
                    px = c[0];
                    py = c[1];
                    break;
                case PathIterator.SEG_CLOSE:
                    tong += px * sy - sx * py;
                    px = sx;
                    py = sy;
                    dangVe = false;
                    break;
                default:
                    break;
            }
            it.next();
        }
        if (dangVe) {
            tong += px * sy - sx * py;
        }
        return Math.abs(tong) / 2.0;
    }

    private static double giao(Area a, Area b) {
        Area x = new Area(a);
        x.intersect(b);
        return dienTich(x);
    }

    /** Đường bao vùng in thành chuỗi "d" của SVG path (đã làm phẳng đường cong). */
    static String svgPath(Area a) {
        StringBuilder sb = new StringBuilder();
        double[] c = new double[6];
        PathIterator it = a.getPathIterator(null, 0.2);
        while (!it.isDone()) {
            switch (it.currentSegment(c)) {
                case PathIterator.SEG_MOVETO:
                    sb.append('M').append(so1(c[0])).append(',').append(so1(c[1]));
                    break;
                case PathIterator.SEG_LINETO:
                    sb.append('L').append(so1(c[0])).append(',').append(so1(c[1]));
                    break;
                case PathIterator.SEG_CLOSE:
                    sb.append('Z');
                    break;
                default:
                    break;
            }
            it.next();
        }
        return sb.toString();
    }

    private static String so1(double v) {
        return String.format(Locale.ROOT, "%.1f", v);
    }

    // ==================================================================
    // LOGO
    // ==================================================================
    private static String chuanViTri(String v) {
        return v != null && VI_TRI.containsKey(v) ? v : "nguc-trai";
    }

    /** Đường bao vùng in an toàn của vị trí logo (vẽ chồng lên bản xem trước). */
    public static String vungInPath(String vitri) {
        return "tay-trai".equals(chuanViTri(vitri)) ? PATH_VUNG_TAY : PATH_VUNG_NGUC;
    }

    /**
     * Khung logo THẬT SỰ được vẽ trên áo: tâm + cỡ lấy y hệt LodiAo.svg(); ảnh được đặt vừa khung vuông (giữ tỉ lệ),
     * nên ảnh chữ nhật chỉ chiếm 1 phần khung.
     */
    public static Rectangle2D.Double khungLogo(String vitri, String cologo, AnhLogo anh) {
        double[] vt = VI_TRI.get(chuanViTri(vitri));
        double co = cologo != null && CO_LOGO.containsKey(cologo) ? CO_LOGO.get(cologo) : CO_LOGO.get("M");
        double kt = Math.min(co, vt[2]);
        if ("giua-nguc".equals(chuanViTri(vitri))) {
            kt = Math.min(Math.round(co * 1.5), vt[2]);
        }
        double w = kt, h = kt;
        if (anh != null && anh.docDuoc()) {
            if (anh.rong >= anh.cao) {
                h = kt * anh.cao / anh.rong;
            } else {
                w = kt * anh.rong / anh.cao;
            }
        }
        return new Rectangle2D.Double(vt[0] - w / 2, vt[1] - h / 2, w, h);
    }

    private static final class DanhGiaLogo {

        Rectangle2D.Double khung;
        double ngoai, co, vien, boTay, sat;
        String huong = "";
    }

    private static DanhGiaLogo danhGia(String vitri, String cologo, AnhLogo anh) {
        String v = chuanViTri(vitri);
        boolean tay = "tay-trai".equals(v);
        DanhGiaLogo d = new DanhGiaLogo();
        d.khung = khungLogo(v, cologo, anh);
        double ak = d.khung.getWidth() * d.khung.getHeight();
        Area r = new Area(d.khung);

        Area ngoaiVung = new Area(r);
        ngoaiVung.subtract(tay ? VUNG_TAY : VUNG_NGUC);
        d.sat = dienTich(ngoaiVung) / ak;

        Area ngoaiAo = new Area(r);
        ngoaiAo.subtract(tay ? TAY_PHAI : THAN);
        if (!tay) {
            ngoaiAo.subtract(CO_AO);       // phần rơi vào lỗ cổ tính là "đè cổ áo" chứ không phải "ngoài mép áo"
        }
        d.ngoai = dienTich(ngoaiAo) / ak;
        if (!ngoaiAo.isEmpty()) {
            Rectangle2D b = ngoaiAo.getBounds2D();
            double dx = b.getCenterX() - d.khung.getCenterX();
            double dy = b.getCenterY() - d.khung.getCenterY();
            d.huong = Math.abs(dx) >= Math.abs(dy) ? (dx > 0 ? "phải" : "trái") : (dy > 0 ? "dưới" : "trên");
        }
        if (tay) {
            d.boTay = giao(r, BO_TAY) / ak;
        } else {
            d.co = giao(r, CO_AO) / ak;
            d.vien = giao(r, VIEN_GAU) / ak;
        }
        return d;
    }

    private static int muc(double tiLe) {
        return tiLe >= NGUONG_LOI ? LoiBoCuc.LOI : (tiLe >= NGUONG_CANH_BAO ? LoiBoCuc.CANH_BAO : 0);
    }

    private static boolean hopLe(String vitri, String cologo, AnhLogo anh) {
        DanhGiaLogo d = danhGia(vitri, cologo, anh);
        return d.ngoai < NGUONG_CANH_BAO && d.co < NGUONG_CANH_BAO && d.vien < NGUONG_CANH_BAO
                && d.boTay < NGUONG_CANH_BAO && d.sat < NGUONG_SAT_MEP;
    }

    /** Gợi ý chỗ đặt logo hợp lệ gần nhất: cỡ nhỏ hơn ở cùng vị trí, rồi tới vị trí khác. */
    private static String goiYLogo(DauVao in, AnhLogo anh) {
        String v = chuanViTri(in.vitri);
        String co = in.cologo != null && CO_LOGO.containsKey(in.cologo) ? in.cologo : "M";
        int viTriCo = 0;
        for (int i = 0; i < THU_TU_CO.length; i++) {
            if (THU_TU_CO[i].equals(co)) {
                viTriCo = i;
            }
        }
        for (int i = viTriCo + 1; i < THU_TU_CO.length; i++) {
            if (hopLe(v, THU_TU_CO[i], anh)) {
                return "Gợi ý: giữ vị trí \"" + tenViTri(v) + "\" và đổi sang cỡ " + tenCo(THU_TU_CO[i]) + ".";
            }
        }
        for (String v2 : THU_TU_VI_TRI) {
            if (v2.equals(v)) {
                continue;
            }
            for (int i = viTriCo; i < THU_TU_CO.length; i++) {
                if (hopLe(v2, THU_TU_CO[i], anh)) {
                    return "Gợi ý: chuyển logo sang \"" + tenViTri(v2) + "\" (cỡ " + tenCo(THU_TU_CO[i]) + ").";
                }
            }
        }
        return "Gợi ý: bỏ logo hoặc đặt ở vị trí khác.";
    }

    private static String tenViTri(String v) {
        String t = ThietKeMauAo.VI_TRI_LOGO.get(v);
        return t != null ? t : v;
    }

    private static String tenCo(String c) {
        String t = ThietKeMauAo.CO_LOGO.get(c);
        return t != null ? t : c;
    }

    // ==================================================================
    // ĐỊNH DẠNG
    // ==================================================================
    private static String phanTram(double r) {
        long p = Math.round(r * 100);
        return p < 1 ? "dưới 1%" : Math.min(p, 100) + "%";
    }

    private static String so(double v, int soLe) {
        return String.format(Locale.ROOT, "%." + soLe + "f", v).replace('.', ',');
    }

    private static String n(String s) {
        return s == null ? "" : s;
    }

    // ==================================================================
    // MÀU
    // ==================================================================
    private static int[] rgb(String hex) {
        if (hex == null || !HEX6.matcher(hex.trim()).matches()) {
            return null;
        }
        String h = hex.trim();
        return new int[]{Integer.parseInt(h.substring(1, 3), 16), Integer.parseInt(h.substring(3, 5), 16),
            Integer.parseInt(h.substring(5, 7), 16)};
    }

    private static double doSang(int[] c) {
        double[] l = new double[3];
        for (int i = 0; i < 3; i++) {
            double v = c[i] / 255.0;
            l[i] = v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        }
        return 0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2];
    }

    /** Tỉ lệ tương phản WCAG giữa 2 màu (1 = trùng nhau, 21 = đen / trắng); -1 nếu mã màu sai. */
    public static double tuongPhan(String a, String b) {
        int[] x = rgb(a), y = rgb(b);
        if (x == null || y == null) {
            return -1;
        }
        double l1 = doSang(x), l2 = doSang(y);
        return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
    }

    // ==================================================================
    // ĐỌC FILE LOGO
    // ==================================================================
    /**
     * Đọc kích thước (px) file logo mà KHÔNG giải mã cả ảnh. Tìm ở thư mục upload bền vững (ImageStorage), rồi thư mục ảnh
     * tĩnh của web (thuMucTinh, có thể null) - giống thứ tự tìm của ImageServlet.
     *
     * @return THIEU nếu không có file; KHONG_DOC nếu có file nhưng Java không đọc được định dạng (webp, avif...)
     */
    public static AnhLogo docAnhLogo(String ten, File thuMucTinh) {
        if (ten == null || ten.trim().isEmpty() || ten.contains("..") || ten.contains("/") || ten.contains("\\")) {
            return AnhLogo.THIEU;
        }
        File f = new File(ImageStorage.getUploadDir(), ten.trim());
        if (!f.isFile() && thuMucTinh != null) {
            f = new File(thuMucTinh, ten.trim());
        }
        if (!f.isFile()) {
            return AnhLogo.THIEU;
        }
        try (ImageInputStream iis = ImageIO.createImageInputStream(f)) {
            if (iis != null) {
                Iterator<ImageReader> it = ImageIO.getImageReaders(iis);
                if (it.hasNext()) {
                    ImageReader r = it.next();
                    try {
                        r.setInput(iis, true, true);
                        int w = r.getWidth(0), h = r.getHeight(0);
                        if (w > 0 && h > 0) {
                            return new AnhLogo(true, w, h);
                        }
                    } finally {
                        r.dispose();
                    }
                }
            }
        } catch (Exception e) {
            // rơi xuống KHONG_DOC
        }
        return AnhLogo.KHONG_DOC;
    }

    // ==================================================================
    // KIỂM TRA CHÍNH
    // ==================================================================
    /** Kiểm tra toàn bộ 1 thiết kế / dòng đơn. @param anh kích thước file logo (null nếu không có logo) */
    public static List<LoiBoCuc> kiemTra(DauVao in, AnhLogo anh) {
        List<LoiBoCuc> ds = new ArrayList<>();
        if (in.coLogo()) {
            kiemTraLogo(in, anh == null ? AnhLogo.KHONG_DOC : anh, ds);
        }
        kiemTraHoaTiet(in, ds);
        kiemTraIn(in, ds);
        return ds;
    }

    private static void kiemTraLogo(DauVao in, AnhLogo anh, List<LoiBoCuc> ds) {
        String v = chuanViTri(in.vitri);
        boolean tay = "tay-trai".equals(v);
        String viTri = "\"" + tenViTri(v) + "\"";

        if (!anh.tonTai) {
            ds.add(new LoiBoCuc("LOGO_THIEU_FILE", LoiBoCuc.LOI,
                    "Không tìm thấy file logo \"" + in.logo + "\" trên máy chủ nên không có gì để in.",
                    "Gợi ý: yêu cầu khách tải lại logo."));
        } else if (!anh.docDuoc()) {
            ds.add(new LoiBoCuc("LOGO_KHONG_DOC_ANH", LoiBoCuc.CANH_BAO,
                    "Không đọc được kích thước file logo (định dạng ảnh máy chủ không đọc được), đang tính logo là hình vuông.",
                    "Gợi ý: mở bản xem trước và kiểm tra bằng mắt."));
        } else {
            double tiLe = Math.max(anh.rong, anh.cao) / (double) Math.min(anh.rong, anh.cao);
            if (tiLe > NGUONG_DET) {
                ds.add(new LoiBoCuc("LOGO_QUA_DET", LoiBoCuc.CANH_BAO,
                        "Logo quá dẹt (tỉ lệ " + so(tiLe, 1) + " : 1): đặt vừa khung " + tenCo(in.cologo == null ? "M" : in.cologo)
                        + " thì cạnh ngắn chỉ chiếm " + phanTram(1 / tiLe) + " khung, in ra rất nhỏ.",
                        "Gợi ý: dùng logo gần vuông hơn hoặc chọn cỡ lớn hơn nếu vùng in còn chỗ."));
            }
        }

        DanhGiaLogo d = danhGia(v, in.cologo, anh);
        List<LoiBoCuc> viTriLoi = new ArrayList<>();
        int mNgoai = muc(d.ngoai);
        if (mNgoai > 0) {
            viTriLoi.add(new LoiBoCuc("LOGO_NGOAI_AO", mNgoai,
                    "Logo vượt khỏi vùng in: " + phanTram(d.ngoai) + " diện tích logo nằm ngoài mép " + (tay ? "tay áo" : "thân áo")
                    + " (tràn về phía " + d.huong + "), vị trí " + viTri + ".", null));
        }
        int mCo = muc(d.co);
        if (!tay && mCo > 0) {
            viTriLoi.add(new LoiBoCuc("LOGO_DE_CO", mCo,
                    "Logo vượt khỏi vùng in: đè lên cổ áo " + phanTram(d.co) + " diện tích logo, vị trí " + viTri + ".", null));
        }
        int mVien = muc(d.vien);
        if (!tay && mVien > 0) {
            viTriLoi.add(new LoiBoCuc("LOGO_DE_VIEN_GAU", mVien,
                    "Logo vượt khỏi vùng in: đè lên viền gấu áo " + phanTram(d.vien) + " diện tích logo.", null));
        }
        int mBoTay = muc(d.boTay);
        if (tay && mBoTay > 0) {
            viTriLoi.add(new LoiBoCuc("LOGO_DE_BO_TAY", mBoTay,
                    "Logo vượt khỏi vùng in: đè lên bo tay " + phanTram(d.boTay) + " diện tích logo, vị trí " + viTri + ".", null));
        }
        if (viTriLoi.isEmpty() && d.sat >= NGUONG_SAT_MEP) {
            viTriLoi.add(new LoiBoCuc("LOGO_SAT_MEP", LoiBoCuc.CANH_BAO,
                    "Logo sát mép vùng in (cách mép dưới " + so(LE_AN_TOAN * DON_VI_CM, 1) + " cm): " + phanTram(d.sat)
                    + " diện tích logo nằm trong dải lề an toàn, vị trí " + viTri + ".", null));
        }
        if (!viTriLoi.isEmpty()) {
            String goiY = goiYLogo(in, anh);
            for (LoiBoCuc l : viTriLoi) {
                ds.add(new LoiBoCuc(l.getMa(), l.getMucdo(), l.getNoidung(), goiY));
            }
        }
    }

    private static void kiemTraHoaTiet(DauVao in, List<LoiBoCuc> ds) {
        if (in.kieu == null || "none".equals(in.kieu) || in.kieu.isEmpty()) {
            return;
        }
        List<String> trung = new ArrayList<>();
        double thap = Double.MAX_VALUE;
        double a = tuongPhan(in.hoatiet, in.than);
        if (a >= 0 && a < TUONG_PHAN_HOA_TIET) {
            trung.add("thân áo");
            thap = Math.min(thap, a);
        }
        double b = tuongPhan(in.hoatiet, in.tay);
        if (b >= 0 && b < TUONG_PHAN_HOA_TIET) {
            trung.add("tay áo");
            thap = Math.min(thap, b);
        }
        if (!trung.isEmpty()) {
            String ten = ThietKeMauAo.KIEU_HOA_TIET.get(in.kieu);
            ds.add(new LoiBoCuc("HOA_TIET_KHO_THAY", LoiBoCuc.CANH_BAO,
                    "Họa tiết \"" + (ten != null ? ten : in.kieu) + "\" gần trùng màu " + String.join(" và ", trung)
                    + " (tương phản " + so(thap, 2) + " : 1) nên gần như không nhìn thấy khi may.",
                    "Gợi ý: chọn màu họa tiết đậm hơn hoặc nhạt hơn màu nền."));
        }
    }

    /** Độ rộng (cm) của tên lúc in ở chiều cao chuẩn; 0 nếu không có tên. */
    public static double doRongTenCm(DauVao in) {
        String ten = in.tenin == null ? "" : in.tenin.trim().toUpperCase(Locale.ROOT);
        if (ten.isEmpty()) {
            return 0;
        }
        PhongChuIn.Kieu k = PhongChuIn.kieu(in.fontin);
        return PhongChuIn.doRongEm(ten, k, k.gianTenEm) * (TEN_CAO_CM / k.tiLeChuHoa);
    }

    /** Độ rộng (cm) của số lưng áo lúc in ở chiều cao chuẩn; 0 nếu không có số. */
    public static double doRongSoCm(DauVao in) {
        String so = in.soin == null ? "" : in.soin.trim();
        if (so.isEmpty()) {
            return 0;
        }
        PhongChuIn.Kieu k = PhongChuIn.kieu(in.fontin);
        return PhongChuIn.doRongEm(so, k, k.gianSoEm) * (SO_CAO_CM / k.tiLeChuHoa);
    }

    private static void kiemTraRong(String ma, String nhan, String noiDung, double rong, double caoChuan, List<LoiBoCuc> ds) {
        if (rong <= LUNG_RONG_CM) {
            return;
        }
        double tiLe = LUNG_RONG_CM / rong;
        double caoMoi = caoChuan * tiLe;
        if (tiLe >= THU_NHO_TOI_THIEU) {
            ds.add(new LoiBoCuc(ma, LoiBoCuc.CANH_BAO,
                    nhan + " " + noiDung + " rộng " + so(rong, 1) + " cm, vượt vùng in lưng (" + so(LUNG_RONG_CM, 0)
                    + " cm). Phải thu nhỏ chữ còn " + phanTram(tiLe) + " (cao " + so(caoMoi, 1) + " cm) mới vừa.",
                    "Gợi ý: báo khách chữ sẽ được thu nhỏ, hoặc rút gọn."));
        } else {
            ds.add(new LoiBoCuc(ma, LoiBoCuc.LOI,
                    nhan + " " + noiDung + " rộng " + so(rong, 1) + " cm, vượt vùng in lưng (" + so(LUNG_RONG_CM, 0)
                    + " cm) và thu nhỏ tối đa chữ chỉ còn cao " + so(caoMoi, 1) + " cm (dưới " + so(caoChuan * THU_NHO_TOI_THIEU, 1)
                    + " cm) - quá nhỏ, không in rõ được.",
                    "Gợi ý: yêu cầu khách rút gọn nội dung in."));
        }
    }

    private static void kiemTraIn(DauVao in, List<LoiBoCuc> ds) {
        if (!in.coIn()) {
            return;
        }
        String ten = in.tenin == null ? "" : in.tenin.trim().toUpperCase(Locale.ROOT);
        String soIn = in.soin == null ? "" : in.soin.trim();

        String la = PhongChuIn.kyTuKhongCoGlyph(ten + soIn);
        if (!la.isEmpty()) {
            ds.add(new LoiBoCuc("IN_KY_TU_LA", LoiBoCuc.LOI,
                    "Nội dung in có ký tự không có trong phông chữ in: " + la + " - ký tự này sẽ bị in sai phông hoặc mất.",
                    "Gợi ý: yêu cầu khách dùng chữ cái Latin / tiếng Việt."));
        }
        if (!ten.isEmpty()) {
            kiemTraRong("IN_TEN_VUOT_VUNG", "Tên in", "\"" + ten + "\"", doRongTenCm(in), TEN_CAO_CM, ds);
        }
        if (!soIn.isEmpty()) {
            kiemTraRong("IN_SO_VUOT_VUNG", "Số in", "\"" + soIn + "\"", doRongSoCm(in), SO_CAO_CM, ds);
        }

        // Chữ in so với màu thân áo (chỉ áo thiết kế mới biết màu thân)
        if (rgb(in.than) != null) {
            String mau = rgb(in.mauin) != null ? in.mauin.trim().toUpperCase(Locale.ROOT) : "#FFFFFF";
            double t = tuongPhan(mau, in.than);
            String goiY = "Gợi ý: đổi màu chữ in (kiểu in khác) hoặc đổi màu thân áo.";
            if (t >= 0 && t < TUONG_PHAN_LOI) {
                ds.add(new LoiBoCuc("IN_CHU_KHO_DOC", LoiBoCuc.LOI,
                        "Chữ in (" + mau + ") gần trùng màu thân áo (" + in.than.trim().toUpperCase(Locale.ROOT) + "), tương phản chỉ "
                        + so(t, 2) + " : 1 - in ra gần như không nhìn thấy.", goiY));
            } else if (t >= 0 && t < TUONG_PHAN_CANH_BAO) {
                ds.add(new LoiBoCuc("IN_CHU_KHO_DOC", LoiBoCuc.CANH_BAO,
                        "Chữ in (" + mau + ") tương phản thấp với màu thân áo (" + in.than.trim().toUpperCase(Locale.ROOT) + "): "
                        + so(t, 2) + " : 1 (nên từ " + so(TUONG_PHAN_CANH_BAO, 0) + " : 1), chữ khó đọc từ xa.", goiY));
            }
        }
    }

    // ==================================================================
    // KẾT QUẢ HÌNH HỌC CHO BẢN XEM TRƯỚC + DẤU VÂN TAY
    // ==================================================================
    /** Khung logo thật sự được vẽ (dùng để vẽ ô đỏ / xanh lên bản xem trước). */
    public static Rectangle2D.Double khungLogoXemTruoc(DauVao in, AnhLogo anh) {
        return khungLogo(in.vitri, in.cologo, anh);
    }

    /**
     * Dấu vân tay của MỌI thứ ảnh hưởng tới kết quả kiểm tra. QLSP xử lý (cho phép / từ chối) gắn với dấu này:
     * thiết kế / đơn đổi nội dung thì dấu đổi và lần xử lý cũ không còn hiệu lực.
     */
    public static String dauVan(DauVao in) {
        String s = String.join("|", "v1", n(in.vitri), n(in.cologo), in.coLogo() ? n(in.logo) : "", n(in.kieu), n(in.than),
                n(in.tay), n(in.hoatiet), n(in.tenin), n(in.soin), n(in.fontin), n(in.mauin));
        try {
            byte[] h = MessageDigest.getInstance("SHA-256").digest(s.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : h) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            return Integer.toHexString(s.hashCode());
        }
    }
}
