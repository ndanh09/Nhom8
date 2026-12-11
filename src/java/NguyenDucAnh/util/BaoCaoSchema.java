package util;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

/**
 * Kiểm tra database đã chạy migration_baocao_danhgia.sql chưa.
 *
 * Mục đích: các chức năng CŨ (trang chi tiết sản phẩm, Top yêu thích, đăng nhập...) có dùng thêm cột mới
 * (danhgia.vipham, dangky.socanhcao). Nếu chưa chạy migration thì các hàm bên dưới trả về điều kiện SQL
 * "trung tính" để chức năng cũ KHÔNG bị lỗi. Kết quả "đã có" được nhớ vĩnh viễn; kết quả "chưa có" chỉ nhớ
 * 30 giây nên chạy migration xong không cần khởi động lại Tomcat.
 */
public final class BaoCaoSchema {

    private static final long CHO_KIEM_TRA_LAI_MS = 30_000L;

    private static volatile boolean coViPham;
    private static volatile long lanKiemTraViPham;

    private static volatile boolean coCanhCao;
    private static volatile long lanKiemTraCanhCao;

    private static volatile boolean daCai;
    private static volatile long lanKiemTraDaCai;

    private BaoCaoSchema() {
    }

    private static boolean truyVan(String sql) {
        try (Connection con = dbconnect.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        } catch (Exception e) {
            return false;
        }
    }

    /** Bảng danhgia đã có cột vipham + ngayvipham. */
    public static boolean coCotViPham() {
        if (coViPham) {
            return true;
        }
        long now = System.currentTimeMillis();
        if (lanKiemTraViPham != 0 && now - lanKiemTraViPham < CHO_KIEM_TRA_LAI_MS) {
            return false;
        }
        lanKiemTraViPham = now;
        coViPham = truyVan("SELECT CASE WHEN COL_LENGTH('dbo.danhgia', 'vipham') IS NOT NULL "
                + "AND COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NOT NULL THEN 1 ELSE 0 END");
        return coViPham;
    }

    /** Bảng dangky đã có cột socanhcao + ngaykhoa + lydokhoa. */
    public static boolean coCotCanhCao() {
        if (coCanhCao) {
            return true;
        }
        long now = System.currentTimeMillis();
        if (lanKiemTraCanhCao != 0 && now - lanKiemTraCanhCao < CHO_KIEM_TRA_LAI_MS) {
            return false;
        }
        lanKiemTraCanhCao = now;
        coCanhCao = truyVan("SELECT CASE WHEN COL_LENGTH('dbo.dangky', 'socanhcao') IS NOT NULL "
                + "AND COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NOT NULL "
                + "AND COL_LENGTH('dbo.dangky', 'lydokhoa') IS NOT NULL THEN 1 ELSE 0 END");
        return coCanhCao;
    }

    /** Đã chạy ĐỦ migration: 5 cột mới + 3 bảng mới. Các chức năng báo cáo / cảnh cáo / thông báo chỉ chạy khi true. */
    public static boolean daCaiDat() {
        if (daCai) {
            return true;
        }
        long now = System.currentTimeMillis();
        if (lanKiemTraDaCai != 0 && now - lanKiemTraDaCai < CHO_KIEM_TRA_LAI_MS) {
            return false;
        }
        lanKiemTraDaCai = now;
        daCai = truyVan("SELECT CASE WHEN COL_LENGTH('dbo.danhgia', 'vipham') IS NOT NULL "
                + "AND COL_LENGTH('dbo.danhgia', 'ngayvipham') IS NOT NULL "
                + "AND COL_LENGTH('dbo.dangky', 'socanhcao') IS NOT NULL "
                + "AND COL_LENGTH('dbo.dangky', 'ngaykhoa') IS NOT NULL "
                + "AND COL_LENGTH('dbo.dangky', 'lydokhoa') IS NOT NULL "
                + "AND OBJECT_ID('dbo.baocao_danhgia', 'U') IS NOT NULL "
                + "AND OBJECT_ID('dbo.lichsu_vipham', 'U') IS NOT NULL "
                + "AND OBJECT_ID('dbo.thongbao_khachhang', 'U') IS NOT NULL THEN 1 ELSE 0 END");
        return daCai;
    }

    /** Cột "đánh giá vi phạm" để SELECT (tiền tố bí danh gồm dấu chấm, ví dụ "d." hoặc ""). Chưa migration -> 0. */
    public static String cotViPham(String tienTo) {
        return coCotViPham() ? tienTo + "vipham" : "CAST(0 AS BIT)";
    }

    /** Cột ngày vi phạm để SELECT. Chưa migration -> NULL. */
    public static String cotNgayViPham(String tienTo) {
        return coCotViPham() ? tienTo + "ngayvipham" : "CAST(NULL AS DATETIME)";
    }

    /** Mệnh đề " AND d.vipham = 0 " loại đánh giá vi phạm khỏi thống kê sao. Chưa migration -> chuỗi trống. */
    public static String dkKhongViPham(String tienTo) {
        return coCotViPham() ? " AND " + tienTo + "vipham = 0 " : " ";
    }
}
