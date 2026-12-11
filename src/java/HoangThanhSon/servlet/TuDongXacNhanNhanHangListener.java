package servlet;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import modeldao.TrangThaiDAO;

/**
 * Job nền chạy cùng ứng dụng: mỗi giờ quét các đơn "Đã giao" (4) quá SO_NGAY_MAC_DINH ngày mà khách chưa bấm
 * "Đã nhận" và tự chuyển sang "Đã nhận" (2) để doanh thu, hoa hồng nhân viên, điểm thưởng không bị treo.
 * Đổi số ngày: thêm vào web.xml
 *   <context-param><param-name>tuDongNhanSoNgay</param-name><param-value>5</param-value></context-param>
 * Cần chạy migration_tudong_nhanhang.sql (cột trangthai.ngaygiao); chưa chạy thì job không làm gì.
 */
@WebListener
public class TuDongXacNhanNhanHangListener implements ServletContextListener {

    public static final int SO_NGAY_MAC_DINH = 7;
    private ScheduledExecutorService job;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        int soNgay = SO_NGAY_MAC_DINH;
        try {
            String v = sce.getServletContext().getInitParameter("tuDongNhanSoNgay");
            if (v != null && Integer.parseInt(v.trim()) >= 1) {
                soNgay = Integer.parseInt(v.trim());
            }
        } catch (NumberFormatException e) {
            // giữ mặc định
        }
        final int ngay = soNgay;
        job = Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "tu-dong-xac-nhan-nhan-hang");
            t.setDaemon(true);
            return t;
        });
        job.scheduleWithFixedDelay(() -> {
            try {
                int n = new TrangThaiDAO().tuDongXacNhanDaNhan(ngay);
                if (n > 0) {
                    System.out.println("[Tự động nhận hàng] Đã chuyển " + n + " dòng đơn sang 'Đã nhận' (quá " + ngay + " ngày kể từ khi giao).");
                }
            } catch (Throwable t) {
                t.printStackTrace();   // không để lỗi làm dừng job
            }
        }, 1, 60, TimeUnit.MINUTES);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (job != null) {
            job.shutdownNow();
        }
    }
}
