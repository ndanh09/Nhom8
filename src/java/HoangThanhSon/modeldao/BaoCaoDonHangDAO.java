package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.Locale;
import model.BaoCaoTyLeDonHang;
import util.KhoangThoiGianBaoCao;

/**
 * DAO THỐNG KÊ cho Báo cáo tỷ lệ đơn hàng (Hoàng Thanh Sơn) - CHỈ ĐỌC (read-only).
 *
 * ── Dữ liệu dùng để thống kê (đã đối chiếu với source + database, không đoán) ──
 *  - donhang(madonhang PK, ngaydat DATETIME)      : đơn hàng + NGÀY TẠO ĐƠN (ngaydat).
 *  - trangthai(matrangthai PK, madonhang FK, tinhtrang INT) : mỗi đơn có NHIỀU dòng (mỗi sản phẩm/size 1 dòng); trạng
 *    đơn nằm ở cột tinhtrang của từng dòng. Vì vậy đếm đơn phải GROUP BY madonhang (JOIN trực tiếp sẽ đếm trùng).
 *  - Mã tinhtrang (theo CapNhatTrangThaiDAO / TrangThaiDAO):
 *        0 = Chờ xác nhận | 5 = Đã xác nhận | 1 = Đang giao (đã đưa cho vận chuyển) | 4 = Đã giao (chờ khách xác nhận)
 *        | 2 = Đã nhận | 3 = Hủy / Hoàn trả
 *  - donhang.trangthai là cờ KHÓA/MỞ KHÓA đơn của Quản lý đơn hàng ('Đang hoạt động' / 'Đã khóa'), KHÔNG phải trạng
 *    thái đơn -> không dùng để phân loại.
 *
 * ── Phân loại MỖI ĐƠN thành đúng 1 nhóm (cùng cách KiemTraChatLuongDAO suy ra trạng thái đơn từ các dòng) ──
 *    KHAC       : đơn không có dòng nào, hoặc có dòng tinhtrang NULL / ngoài {0,1,2,3,4,5}
 *    HUY        : TẤT CẢ các dòng đều = 3 (hủy / hoàn trả)
 *    DANG_XU_LY : còn ít nhất 1 dòng đang ở 0, 5, 1 hoặc 4
 *    THANH_CONG : mọi dòng chưa hủy đều = 2 (Đã nhận) và có ít nhất 1 dòng
 *    LOI        : KHÔNG có - hệ thống không có trạng thái "lỗi" nào cho đơn hàng (xem tài liệu); luôn = 0.
 *
 * ── An toàn / read-only ──
 *  - Chỉ chạy câu SELECT/WITH cố định (hàm chiChoPhepSelect chặn mọi câu có INSERT/UPDATE/DELETE/MERGE/EXEC/DDL).
 *  - Kết nối đặt setReadOnly(true), chạy trong transaction và LUÔN rollback + trả kết nối về trạng thái ban đầu.
 *  - Không gọi stored procedure, không tạo/sửa trigger, không đụng DAO của module khác.
 */
public class BaoCaoDonHangDAO {

    private static final String[] TU_KHOA_GHI = {
        "INSERT", "UPDATE", "DELETE", "MERGE", "DROP", "ALTER", "CREATE", "TRUNCATE", "EXEC", "GRANT", "REVOKE", "INTO"
    };

    /** Bảo vệ cuối cùng ở tầng DAO: chỉ cho chạy câu đọc (SELECT / WITH ... SELECT), không có từ khóa ghi. */
    static void chiChoPhepSelect(String sql) {
        String s = " " + sql.replaceAll("\\s+", " ").trim().toUpperCase(Locale.ROOT) + " ";
        if (!(s.startsWith(" SELECT ") || s.startsWith(" WITH "))) {
            throw new IllegalStateException("Module báo cáo chỉ được chạy câu lệnh đọc dữ liệu.");
        }
        for (String k : TU_KHOA_GHI) {
            if (s.contains(" " + k + " ") || s.contains("(" + k + " ") || s.contains(";" + k + " ")) {
                throw new IllegalStateException("Module báo cáo không được chứa lệnh ghi dữ liệu: " + k);
            }
        }
        if (s.trim().contains(";")) {
            throw new IllegalStateException("Module báo cáo không cho phép nhiều câu lệnh trong một lần chạy.");
        }
    }

    /**
     * Phân loại từng đơn (1 dòng / đơn) rồi đếm theo (cột thời gian, nhóm).
     * %COT% là biểu thức cột của trục thời gian, tính MỘT lần trong CTE "pl" để GROUP BY ở ngoài chỉ dùng tên cột.
     */
    private static final String SQL_THONG_KE
            = "WITH dong AS ( "
            + "  SELECT d.madonhang, d.ngaydat, "
            + "         COUNT(t.matrangthai) AS so_dong, "
            + "         SUM(CASE WHEN t.tinhtrang = 0 THEN 1 ELSE 0 END) AS n0, "
            + "         SUM(CASE WHEN t.tinhtrang = 1 THEN 1 ELSE 0 END) AS n1, "
            + "         SUM(CASE WHEN t.tinhtrang = 2 THEN 1 ELSE 0 END) AS n2, "
            + "         SUM(CASE WHEN t.tinhtrang = 3 THEN 1 ELSE 0 END) AS n3, "
            + "         SUM(CASE WHEN t.tinhtrang = 4 THEN 1 ELSE 0 END) AS n4, "
            + "         SUM(CASE WHEN t.tinhtrang = 5 THEN 1 ELSE 0 END) AS n5 "
            + "  FROM donhang d "
            + "  LEFT JOIN trangthai t ON t.madonhang = d.madonhang "
            + "  WHERE d.ngaydat >= ? AND d.ngaydat < ? "
            + "  GROUP BY d.madonhang, d.ngaydat "
            + "), pl AS ( "
            + "  SELECT %COT% AS cot, "
            + "         CASE "
            + "           WHEN so_dong = 0 THEN 'KHAC' "
            + "           WHEN n0 + n1 + n2 + n3 + n4 + n5 <> so_dong THEN 'KHAC' "
            + "           WHEN n3 = so_dong THEN 'HUY' "
            + "           WHEN n0 + n1 + n4 + n5 > 0 THEN 'DANG_XU_LY' "
            + "           ELSE 'THANH_CONG' "
            + "         END AS nhom "
            + "  FROM dong "
            + ") "
            + "SELECT cot, nhom, COUNT(*) AS so FROM pl GROUP BY cot, nhom";

    private static final String SQL_DONG_KHONG_CO_DON = "SELECT COUNT(*) FROM trangthai WHERE madonhang IS NULL";
    private static final String SQL_KHOANG_NAM = "SELECT MIN(YEAR(ngaydat)), MAX(YEAR(ngaydat)) FROM donhang WHERE ngaydat IS NOT NULL";

    static Connection moKetNoiChiDoc() throws SQLException {            // package-private: TongHopDongPhucDAO dùng chung
        Connection con = dbconnect.getConnection();
        try {
            con.setReadOnly(true);
            con.setAutoCommit(false);
        } catch (SQLException e) {
            dong(con);
            throw e;
        }
        return con;
    }

    /** Luôn rollback (không bao giờ commit), trả kết nối về trạng thái mặc định rồi đóng. */
    static void dong(Connection con) {
        if (con == null) {
            return;
        }
        try {
            con.rollback();
        } catch (Exception ignore) {
        }
        try {
            con.setReadOnly(false);
        } catch (Exception ignore) {
        }
        try {
            con.setAutoCommit(true);
        } catch (Exception ignore) {
        }
        try {
            con.close();
        } catch (Exception ignore) {
        }
    }

    private static String bieuThucCot(String truc) {
        switch (truc) {
            case KhoangThoiGianBaoCao.TRUC_GIO:
                return "DATEPART(HOUR, ngaydat)";
            case KhoangThoiGianBaoCao.TRUC_NGAY:
                return "DATEDIFF(DAY, ?, ngaydat)";
            default:
                return "DATEDIFF(MONTH, ?, ngaydat)";
        }
    }

    /**
     * Thống kê đơn hàng trong khoảng [tu, den). Đếm mỗi đơn đúng 1 lần.
     *
     * @throws SQLException lỗi kết nối / truy vấn (servlet sẽ ghi log và trả thông báo chung, không lộ chi tiết SQL)
     */
    public BaoCaoTyLeDonHang thongKe(KhoangThoiGianBaoCao kt) throws SQLException {
        String sql = SQL_THONG_KE.replace("%COT%", bieuThucCot(kt.truc));
        chiChoPhepSelect(sql);
        chiChoPhepSelect(SQL_DONG_KHONG_CO_DON);

        BaoCaoTyLeDonHang kq = new BaoCaoTyLeDonHang(kt.soCot());
        Connection con = null;
        try {
            con = moKetNoiChiDoc();
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                int i = 1;
                ps.setTimestamp(i++, Timestamp.valueOf(kt.tu));
                ps.setTimestamp(i++, Timestamp.valueOf(kt.den));
                if (!KhoangThoiGianBaoCao.TRUC_GIO.equals(kt.truc)) {
                    ps.setTimestamp(i, Timestamp.valueOf(kt.tu));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        kq.them(rs.getString("nhom"), rs.getInt("cot"), rs.getInt("so"));
                    }
                }
            }
            try (PreparedStatement ps = con.prepareStatement(SQL_DONG_KHONG_CO_DON);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    kq.setDongKhongCoDon(rs.getInt(1));
                }
            } catch (SQLException e) {
                e.printStackTrace();   // chỉ là ghi chú chất lượng dữ liệu, không làm hỏng báo cáo
            }
        } finally {
            dong(con);
        }
        return kq;
    }

    /** {nămNhỏNhất, nămLớnNhất} có đơn hàng; null nếu chưa có đơn nào (hoặc không đọc được). */
    public int[] khoangNam() {
        chiChoPhepSelect(SQL_KHOANG_NAM);
        Connection con = null;
        try {
            con = moKetNoiChiDoc();
            try (PreparedStatement ps = con.prepareStatement(SQL_KHOANG_NAM);
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    int min = rs.getInt(1);
                    boolean minNull = rs.wasNull();
                    int max = rs.getInt(2);
                    if (!minNull && !rs.wasNull()) {
                        return new int[]{min, max};
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            dong(con);
        }
        return null;
    }
}
