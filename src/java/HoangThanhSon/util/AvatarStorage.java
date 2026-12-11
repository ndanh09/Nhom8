package util;

import jakarta.servlet.http.Part;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardOpenOption;
import java.util.Iterator;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

/**
 * Lưu ảnh đại diện khách hàng (Hoàng Thanh Sơn).
 *
 * Kiểm tra ở backend (không tin trình duyệt): dung lượng, đuôi file, MIME khai báo, và NỘI DUNG THẬT của file
 * (chữ ký byte JPEG/PNG/WEBP, ảnh phải giải mã được, kích thước hợp lý). Đuôi, MIME và nội dung phải khớp nhau
 * nên file giả mạo (vd .jsp/.html/.svg đổi đuôi thành .jpg) bị từ chối.
 *
 * Tên file lưu ra là tên mới hoàn toàn do server sinh (avatar_ + UUID), tuyệt đối không dùng tên người dùng gửi lên.
 * File nằm trong thư mục upload bền vững NGOÀI webapp (util.ImageStorage.getUploadDir) cùng ảnh sản phẩm,
 * và được phục vụ qua /image/<tên file> (ImageServlet có sẵn). Database chỉ lưu TÊN FILE.
 */
public final class AvatarStorage {

    public static final long TOI_DA_BYTE = 5L * 1024 * 1024;       // 5MB
    private static final long TOI_DA_DIEM_ANH = 16_000_000L;       // ~ 4000 x 4000, tránh ảnh "bom" giải nén
    public static final String TIEN_TO = "avatar_";

    private static final Pattern TEN_HOP_LE = Pattern.compile("^avatar_[0-9a-f]{32}\\.(jpg|png|webp)$");

    private AvatarStorage() {
    }

    /** Lỗi người dùng có thể đọc được (hiển thị thẳng lên giao diện). */
    public static class AvatarException extends Exception {

        public AvatarException(String message) {
            super(message);
        }
    }

    /** Tên file này có đúng dạng avatar do hệ thống sinh ra không (dùng trước khi hiển thị / xóa). */
    public static boolean laTenHopLe(String ten) {
        return ten != null && TEN_HOP_LE.matcher(ten).matches();
    }

    /**
     * Kiểm tra và lưu ảnh.
     *
     * @return tên file mới đã lưu (để ghi vào DB), hoặc null nếu người dùng không chọn ảnh
     * @throws AvatarException ảnh không hợp lệ
     */
    public static String luu(Part part) throws IOException, AvatarException {
        if (part == null || part.getSize() <= 0) {
            return null;
        }
        if (part.getSize() > TOI_DA_BYTE) {
            throw new AvatarException("Ảnh đại diện vượt quá 5MB. Vui lòng chọn ảnh nhỏ hơn.");
        }

        String duoi = layDuoi(part.getSubmittedFileName());
        String mime = chuanHoaMime(part.getContentType());
        if (duoi == null || mime == null) {
            throw new AvatarException("Chỉ chấp nhận ảnh định dạng JPG, JPEG, PNG hoặc WEBP.");
        }

        byte[] data = docToiDa(part.getInputStream());
        String loai = nhanDangNoiDung(data);
        if (loai == null) {
            throw new AvatarException("File tải lên không phải ảnh JPG, PNG hoặc WEBP hợp lệ.");
        }
        if (!loai.equals(duoi) || !loai.equals(mime)) {
            throw new AvatarException("Đuôi file, loại file và nội dung ảnh không khớp nhau. Vui lòng chọn ảnh thật.");
        }
        kiemTraNoiDung(data, loai);

        String tenMoi = TIEN_TO + UUID.randomUUID().toString().replace("-", "") + "." + loai;
        File dir = ImageStorage.getUploadDir();
        File dich = new File(dir, tenMoi);
        if (!dich.getCanonicalPath().startsWith(dir.getCanonicalPath() + File.separator)) {
            throw new AvatarException("Đường dẫn lưu ảnh không hợp lệ.");
        }
        Files.write(dich.toPath(), data, StandardOpenOption.CREATE_NEW);
        return tenMoi;
    }

    /** Xóa file avatar (chỉ xóa file đúng dạng tên do hệ thống sinh, nằm trong thư mục upload). Lỗi thì bỏ qua. */
    public static void xoa(String ten) {
        if (!laTenHopLe(ten)) {
            return;
        }
        try {
            File dir = ImageStorage.getUploadDir();
            File f = new File(dir, ten);
            if (f.isFile() && f.getCanonicalPath().startsWith(dir.getCanonicalPath() + File.separator)) {
                Files.deleteIfExists(f.toPath());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ---------------------------------------------------------------------

    /** Đuôi file chuẩn hóa: "jpg" (gồm jpeg), "png", "webp"; null nếu không hợp lệ. */
    private static String layDuoi(String tenGoc) {
        if (tenGoc == null) {
            return null;
        }
        String t = tenGoc.replace('\\', '/');
        t = t.substring(t.lastIndexOf('/') + 1);
        int cham = t.lastIndexOf('.');
        if (cham < 0) {
            return null;
        }
        String d = t.substring(cham + 1).toLowerCase(Locale.ROOT);
        switch (d) {
            case "jpg":
            case "jpeg":
                return "jpg";
            case "png":
                return "png";
            case "webp":
                return "webp";
            default:
                return null;
        }
    }

    private static String chuanHoaMime(String contentType) {
        if (contentType == null) {
            return null;
        }
        String m = contentType.toLowerCase(Locale.ROOT).trim();
        int cham = m.indexOf(';');
        if (cham >= 0) {
            m = m.substring(0, cham).trim();
        }
        switch (m) {
            case "image/jpeg":
                return "jpg";
            case "image/png":
                return "png";
            case "image/webp":
                return "webp";
            default:
                return null;
        }
    }

    private static byte[] docToiDa(InputStream in) throws IOException, AvatarException {
        try (InputStream is = in) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buf = new byte[8192];
            long tong = 0;
            int n;
            while ((n = is.read(buf)) != -1) {
                tong += n;
                if (tong > TOI_DA_BYTE) {
                    throw new AvatarException("Ảnh đại diện vượt quá 5MB. Vui lòng chọn ảnh nhỏ hơn.");
                }
                out.write(buf, 0, n);
            }
            return out.toByteArray();
        }
    }

    /** Nhận dạng theo chữ ký byte: "jpg" / "png" / "webp" / null. */
    private static String nhanDangNoiDung(byte[] d) {
        if (d.length >= 3 && (d[0] & 0xFF) == 0xFF && (d[1] & 0xFF) == 0xD8 && (d[2] & 0xFF) == 0xFF) {
            return "jpg";
        }
        if (d.length >= 8 && (d[0] & 0xFF) == 0x89 && d[1] == 'P' && d[2] == 'N' && d[3] == 'G'
                && d[4] == 0x0D && d[5] == 0x0A && d[6] == 0x1A && d[7] == 0x0A) {
            return "png";
        }
        if (d.length >= 16 && d[0] == 'R' && d[1] == 'I' && d[2] == 'F' && d[3] == 'F'
                && d[8] == 'W' && d[9] == 'E' && d[10] == 'B' && d[11] == 'P') {
            return "webp";
        }
        return null;
    }

    private static void kiemTraNoiDung(byte[] d, String loai) throws IOException, AvatarException {
        if ("webp".equals(loai)) {
            // JDK không có bộ giải mã WEBP -> kiểm tra cấu trúc RIFF: kích thước khớp và chunk đầu là VP8 / VP8L / VP8X.
            long riff = (d[4] & 0xFFL) | (d[5] & 0xFFL) << 8 | (d[6] & 0xFFL) << 16 | (d[7] & 0xFFL) << 24;
            boolean chunkOk = d[12] == 'V' && d[13] == 'P' && d[14] == '8'
                    && (d[15] == ' ' || d[15] == 'L' || d[15] == 'X');
            if (riff + 8 != d.length || !chunkOk) {
                throw new AvatarException("Ảnh WEBP bị lỗi hoặc không hợp lệ.");
            }
            return;
        }
        // JPEG / PNG: đọc kích thước từ header rồi giải mã thử toàn bộ ảnh.
        try (ImageInputStream iis = ImageIO.createImageInputStream(new ByteArrayInputStream(d))) {
            Iterator<ImageReader> it = ImageIO.getImageReaders(iis);
            if (!it.hasNext()) {
                throw new AvatarException("Không đọc được ảnh. Vui lòng chọn ảnh JPG hoặc PNG hợp lệ.");
            }
            ImageReader reader = it.next();
            try {
                reader.setInput(iis);
                int w = reader.getWidth(0);
                int h = reader.getHeight(0);
                if (w < 1 || h < 1 || (long) w * h > TOI_DA_DIEM_ANH) {
                    throw new AvatarException("Kích thước ảnh quá lớn. Vui lòng chọn ảnh nhỏ hơn (tối đa khoảng 4000 x 4000 điểm ảnh).");
                }
                BufferedImage img = reader.read(0);
                if (img == null) {
                    throw new AvatarException("Không đọc được ảnh. Vui lòng chọn ảnh hợp lệ.");
                }
            } catch (IOException | RuntimeException e) {
                throw new AvatarException("Ảnh bị lỗi hoặc không đọc được. Vui lòng chọn ảnh khác.");
            } finally {
                reader.dispose();
            }
        }
    }
}
