package util;

import java.text.Normalizer;
import java.util.LinkedHashSet;
import java.util.Locale;
import java.util.Set;

/**
 * ĐỘ RỘNG CHỮ IN (tên + số lưng áo) của 4 kiểu in trong bảng kieuin: classic / block / modern / serif.
 *
 * Số liệu lấy THẲNG từ các file phông tự host của dự án (web/fonts): Inter 700 (classic, block), Inter 500 (modern),
 * Playfair Display 700 (serif) - đúng các phông mà css/lodi-inan.css đang dùng để xem trước, nên độ rộng tính ở đây
 * khớp với hình khách thấy khi đặt in. Mỗi giá trị là độ rộng 1 ký tự tính theo EM (x 10000).
 *
 * Thứ tự bảng: A..Z (26), 0..9 (10), khoảng trắng, dấu chấm, dấu nháy đơn, dấu gạch ngang, chữ Đ. Chữ có dấu
 * (Ă Â Ê Ô Ơ Ư, dấu thanh...) dùng độ rộng của chữ gốc (chênh lệch tối đa dưới 1% em trong các phông này).
 */
public final class PhongChuIn {

    private PhongChuIn() {
    }

    /** 1 kiểu chữ in. */
    public static final class Kieu {

        public final String khoa;
        final int[] adv;
        final int trungBinh;
        /** Chiều cao chữ hoa / em. */
        public final double tiLeChuHoa;
        /** Giãn chữ (letter-spacing) tính theo em: tên (xem trước cỡ 22px) và số (xem trước cỡ 78px). */
        public final double gianTenEm;
        public final double gianSoEm;

        Kieu(String khoa, int[] adv, int trungBinh, double tiLeChuHoa, double gianPx) {
            this.khoa = khoa;
            this.adv = adv;
            this.trungBinh = trungBinh;
            this.tiLeChuHoa = tiLeChuHoa;
            this.gianTenEm = gianPx / 22.0;
            this.gianSoEm = gianPx / 78.0;
        }
    }

    private static final int[] INTER_700 = {
        7466, 6616, 7397, 7222, 6074, 5869, 7505, 7471, 2808, 5845,
        7192, 5654, 9316, 7622, 7705, 6479, 7769, 6567, 6548, 6675,
        7319, 7466, 10376, 7383, 7310, 6641, 6743, 4312, 6299, 6455,
        6763, 6221, 6494, 5815, 6509, 6494, 2368, 3340, 3389, 4678,
        7598
    };
    private static final int[] INTER_500 = {
        7090, 6567, 7334, 7217, 6030, 5894, 7476, 7446, 2725, 5752,
        6875, 5654, 9126, 7563, 7666, 6416, 7686, 6479, 6460, 6528,
        7402, 7090, 10029, 7007, 6963, 6406, 6455, 4150, 6162, 6270,
        6562, 6030, 6299, 5713, 6294, 6299, 2666, 3032, 3130, 4624,
        7432
    };
    private static final int[] PLAYFAIR_700 = {
        6670, 6720, 7050, 7760, 6340, 5920, 7350, 8000, 3760, 3640,
        7140, 6110, 9270, 7220, 7930, 6410, 7930, 6920, 5840, 6680,
        6890, 6680, 9680, 6910, 6230, 6020, 6450, 3830, 5230, 4880,
        5280, 4590, 5610, 4550, 5610, 5530, 2330, 2700, 2090, 4810,
        7760
    };

    public static final Kieu CLASSIC = new Kieu("classic", INTER_700, 7011, 0.7275, 2);
    public static final Kieu BLOCK = new Kieu("block", INTER_700, 7011, 0.7275, 1);
    public static final Kieu MODERN = new Kieu("modern", INTER_500, 6880, 0.7275, 3);
    public static final Kieu SERIF = new Kieu("serif", PLAYFAIR_700, 6810, 0.708, 2);

    /** @return kiểu chữ theo khóa; khóa lạ / rỗng -> classic (giống _inan_dong.jspf). */
    public static Kieu kieu(String khoa) {
        if (khoa != null) {
            switch (khoa.trim().toLowerCase(Locale.ROOT)) {
                case "block":
                    return BLOCK;
                case "modern":
                    return MODERN;
                case "serif":
                    return SERIF;
                default:
                    break;
            }
        }
        return CLASSIC;
    }

    private static int chiSo(char c) {
        if (c >= 'A' && c <= 'Z') {
            return c - 'A';
        }
        if (c >= '0' && c <= '9') {
            return 26 + (c - '0');
        }
        switch (c) {
            case ' ':
                return 36;
            case '.':
                return 37;
            case '\'':
                return 38;
            case '-':
                return 39;
            case '\u0110':   // chữ Đ
                return 40;
            default:
                return -1;
        }
    }

    /** Phông chữ in có glyph cho ký tự này không (Latin cơ bản, Latin-1, Latin mở rộng, tiếng Việt)? */
    private static boolean coGlyph(int cp) {
        return (cp >= 0x20 && cp <= 0x7E) || (cp >= 0xA0 && cp <= 0x24F) || (cp >= 0x1E00 && cp <= 0x1EFF);
    }

    private static double doRongKyTu(int cp, Kieu k) {
        if (cp < 0x10000) {
            int i = chiSo((char) cp);
            if (i >= 0) {
                return k.adv[i] / 10000.0;
            }
        }
        String d = Normalizer.normalize(new String(Character.toChars(cp)), Normalizer.Form.NFD);
        char goc = d.charAt(0);
        if (d.length() > 1 && goc >= 'A' && goc <= 'Z') {
            return k.adv[goc - 'A'] / 10000.0;
        }
        return coGlyph(cp) ? k.trungBinh / 10000.0 : 0.8;   // ký tự ngoài phông: ước lượng 0,8 em
    }

    /**
     * Độ rộng chuỗi (đã IN HOA) theo EM, gồm cả giãn chữ giữa các ký tự (không tính sau ký tự cuối).
     */
    public static double doRongEm(String s, Kieu k, double gianEm) {
        if (s == null || s.isEmpty()) {
            return 0;
        }
        double w = 0;
        int n = 0;
        for (int i = 0; i < s.length();) {
            int cp = s.codePointAt(i);
            i += Character.charCount(cp);
            w += doRongKyTu(cp, k);
            n++;
        }
        return n > 1 ? w + (n - 1) * gianEm : w;
    }

    /** @return các ký tự KHÔNG có trong phông chữ in (vd chữ Kirin, Hán, Ả Rập...), cách nhau bằng khoảng trắng; "" nếu không có. */
    public static String kyTuKhongCoGlyph(String s) {
        if (s == null) {
            return "";
        }
        Set<String> ds = new LinkedHashSet<>();
        for (int i = 0; i < s.length();) {
            int cp = s.codePointAt(i);
            i += Character.charCount(cp);
            if (!coGlyph(cp)) {
                ds.add(new String(Character.toChars(cp)));
            }
        }
        return String.join(" ", ds);
    }
}
