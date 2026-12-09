package util;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * Gửi email thông báo (cảnh cáo / khóa tài khoản) ở LUỒNG NỀN sau khi nghiệp vụ đã commit.
 *
 * Thông báo trong web (bảng thongbao_khachhang) mới là thông báo chính; email chỉ là bổ sung để khách đã bị khóa
 * (không đăng nhập được nữa) vẫn biết lý do. Chưa cấu hình Gmail hoặc gửi lỗi thì chỉ ghi 1 dòng log,
 * KHÔNG ảnh hưởng việc xử lý báo cáo.
 */
public final class ThongBaoEmail {

    private static final ExecutorService HANG_DOI = Executors.newSingleThreadExecutor(r -> {
        Thread t = new Thread(r, "thongbao-email");
        t.setDaemon(true);
        return t;
    });

    private ThongBaoEmail() {
    }

    public static void guiNen(String email, String tieuDe, String noiDung) {
        if (email == null || email.trim().isEmpty()) {
            return;
        }
        final String den = email.trim();
        final String thuTieuDe = "[LODI] " + tieuDe;
        final String thuNoiDung = noiDung + "\n\n--\nLODI AUTHENTIC STORE";
        try {
            HANG_DOI.submit(() -> {
                try {
                    EmailUtility.sendThongBao(den, thuTieuDe, thuNoiDung);
                } catch (Exception e) {
                    System.err.println("[ThongBaoEmail] Không gửi được email tới " + den + ": " + e.getMessage());
                }
            });
        } catch (Exception e) {
            System.err.println("[ThongBaoEmail] Không đưa được email vào hàng đợi: " + e.getMessage());
        }
    }
}
