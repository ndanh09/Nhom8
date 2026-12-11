package util;

import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;

/**
 * Nơi lưu FILE VIDEO admin tải lên. Giống ImageStorage: thư mục cố định NGOÀI webapp (catalina.base/lodi_uploads/video)
 * để không bị mất khi Clean & Build / deploy lại.
 */
public class VideoStorage {

    private static final String THU_MUC_CON = "lodi_uploads" + File.separator + "video";

    /** Chỉ các định dạng trình duyệt phát được trực tiếp. */
    private static final Set<String> DUOI_HOP_LE = new HashSet<>(Arrays.asList("mp4", "webm", "ogv"));

    public static File getThuMuc() {
        String base = System.getProperty("catalina.base");
        if (base == null || base.trim().isEmpty()) {
            base = System.getProperty("user.home");
        }
        File dir = new File(base, THU_MUC_CON);
        if (!dir.exists()) {
            dir.mkdirs();
        }
        return dir;
    }

    public static boolean duoiHopLe(String duoi) {
        return duoi != null && DUOI_HOP_LE.contains(duoi.toLowerCase(Locale.ROOT));
    }

    /** Tên file an toàn (chỉ chữ, số, _ - .) và đuôi hợp lệ - dùng để chặn đường dẫn lạ khi phát video. */
    public static boolean tenFileHopLe(String ten) {
        if (ten == null || !ten.matches("[A-Za-z0-9_.-]{1,160}")) {
            return false;
        }
        int cham = ten.lastIndexOf('.');
        return cham > 0 && duoiHopLe(ten.substring(cham + 1));
    }

    /** Lưu video tải lên, trả về TÊN FILE (ghi vào DB). Ném IllegalArgumentException nếu sai định dạng. */
    public static String luu(Part part) throws IOException {
        String goc = part.getSubmittedFileName();
        if (goc == null) {
            throw new IllegalArgumentException("Tên file video không hợp lệ!");
        }
        goc = goc.replace('\\', '/');
        goc = goc.substring(goc.lastIndexOf('/') + 1);
        int cham = goc.lastIndexOf('.');
        String duoi = cham >= 0 ? goc.substring(cham + 1).toLowerCase(Locale.ROOT) : "";
        if (!duoiHopLe(duoi)) {
            throw new IllegalArgumentException("Chỉ chấp nhận video định dạng mp4, webm hoặc ogv!");
        }
        String ten = cham > 0 ? goc.substring(0, cham).replaceAll("[^A-Za-z0-9_-]", "_") : "video";
        if (ten.length() > 60) {
            ten = ten.substring(0, 60);
        }
        if (ten.isEmpty()) {
            ten = "video";
        }
        String tenFile = "video_" + System.currentTimeMillis() + "_" + ten + "." + duoi;
        File dir = getThuMuc();
        File dich = new File(dir, tenFile);
        if (!dich.getCanonicalPath().startsWith(dir.getCanonicalPath() + File.separator)) {
            throw new IllegalArgumentException("Đường dẫn file không hợp lệ!");
        }
        part.write(dich.getAbsolutePath());
        return tenFile;
    }

    /** Xóa file video (bỏ qua nếu không có / tên lạ). */
    public static void xoa(String tenFile) {
        if (!tenFileHopLe(tenFile)) {
            return;
        }
        try {
            File f = new File(getThuMuc(), tenFile);
            if (f.isFile()) {
                f.delete();
            }
        } catch (Exception ignore) {
            // không làm gì thêm
        }
    }
}
