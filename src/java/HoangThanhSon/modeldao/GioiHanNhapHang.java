package modeldao;

import connect.dbconnect;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.NumberFormat;
import java.util.Locale;

/**
 * GIỚI HẠN THEO PHIẾU NHẬP HÀNG cho trang Quản lý sản phẩm (áo, size, phụ kiện, kho).
 * Phiếu nhập là chứng từ gốc: Quản lý sản phẩm không được vượt quá những gì phiếu nhập đã ghi.
 *
 *  - SỐ LƯỢNG của 1 size (1 dòng nguoiban) tối đa = tổng số lượng của size đó trên các phiếu "Hoàn tất"
 *    (phiếu "Đã hủy" không tính). Vd phiếu nhập 100 thì đặt 99 hoặc 100 được, 101 thì bị chặn.
 *  - GIÁ BÁN không được thấp hơn giá nhập trên phiếu (lấy giá nhập CAO NHẤT trong các phiếu hoàn tất của sản phẩm;
 *    muốn đổi sang "giá nhập của phiếu gần nhất" thì sửa câu SQL trong giaNhapCaoNhat / giaNhapCaoNhatTheoGoc).
 *
 * Mọi hàm kiemTra... ném IllegalArgumentException với câu báo lỗi để servlet hiện thẳng cho người dùng.
 * Nếu DB chưa chạy migration_nhaphang.sql (chưa có bảng phiếu) thì không giới hạn gì (giữ hành vi cũ).
 */
public class GioiHanNhapHang {

    /** Trả về khi DB chưa có bảng phiếu nhập: không áp giới hạn. */
    public static final int KHONG_GIOI_HAN = -1;

    private GioiHanNhapHang() {
    }

    private static boolean coBangPhieu(Connection con) throws SQLException {
        String sql = "SELECT CASE WHEN OBJECT_ID('phieunhap','U') IS NOT NULL "
                + "AND OBJECT_ID('phieunhap_chitiet','U') IS NOT NULL THEN 1 ELSE 0 END";
        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
            return rs.next() && rs.getInt(1) == 1;
        }
    }

    private static String tien(int so) {
        return NumberFormat.getInstance(new Locale("vi", "VN")).format(so);
    }

    /** Tổng số lượng đã nhập (phiếu Hoàn tất) của đúng 1 dòng size (masanpham đã gồm size, vd mu1-M). */
    public static int tongDaNhap(String masanpham) {
        String sql = "SELECT ISNULL(SUM(c.soluong), 0) FROM phieunhap_chitiet c "
                + "JOIN phieunhap p ON p.maphieunhap = c.maphieunhap WHERE c.masanpham = ? AND p.trangthai = ?";
        try (Connection con = dbconnect.getConnection()) {
            if (con == null || !coBangPhieu(con)) {
                return KHONG_GIOI_HAN;
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, masanpham);
                ps.setString(2, PhieuNhapDAO.HOAN_TAT);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next() ? rs.getInt(1) : 0;
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Không đọc được phiếu nhập hàng", e);
        }
    }

    /** Giá nhập cao nhất trên các phiếu hoàn tất của 1 dòng size. 0 nếu chưa có phiếu. */
    public static int giaNhapCaoNhat(String masanpham) {
        return docGiaNhap("c.masanpham = ?", masanpham);
    }

    /** Giá nhập cao nhất trên các phiếu hoàn tất của MỌI size thuộc 1 mã gốc. 0 nếu chưa có phiếu. */
    public static int giaNhapCaoNhatTheoGoc(String magoc) {
        return docGiaNhap("c.masanpham IN (SELECT masanpham FROM nguoiban WHERE magoc = ?)", magoc);
    }

    private static int docGiaNhap(String dieuKien, String ma) {
        String sql = "SELECT ISNULL(MAX(c.gianhap), 0) FROM phieunhap_chitiet c "
                + "JOIN phieunhap p ON p.maphieunhap = c.maphieunhap WHERE p.trangthai = ? AND " + dieuKien;
        try (Connection con = dbconnect.getConnection()) {
            if (con == null || !coBangPhieu(con)) {
                return 0;
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, PhieuNhapDAO.HOAN_TAT);
                ps.setString(2, ma);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next() ? rs.getInt(1) : 0;
                }
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Không đọc được phiếu nhập hàng", e);
        }
    }

    /** Tồn kho hiện tại (khohang.soluongton) của 1 dòng size; -1 nếu chưa có dòng kho. */
    public static int tonKho(String masanpham) {
        String sql = "SELECT ISNULL(SUM(soluongton), 0), COUNT(*) FROM khohang WHERE masanpham = ?";
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return -1;
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, masanpham);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next() && rs.getInt(2) > 0 ? rs.getInt(1) : -1;
                }
            }
        } catch (SQLException e) {
            return -1;
        }
    }

    /**
     * Số lượng ĐÃ BÁN ra khỏi kho của 1 dòng size = (tổng đã nhập vào kho) - (tồn kho hiện tại).
     */
    public static int daBan(String masanpham) {
        String sql = "SELECT ISNULL(SUM(CASE WHEN soluongnhap > soluongton THEN soluongnhap - soluongton ELSE 0 END), 0) "
                + "FROM khohang WHERE masanpham = ?";
        try (Connection con = dbconnect.getConnection()) {
            if (con == null) {
                return 0;
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, masanpham);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next() ? rs.getInt(1) : 0;
                }
            }
        } catch (SQLException e) {
            return 0;
        }
    }

    /**
     * Số lượng TỐI ĐA được phép có ở Quản lý sản phẩm cho 1 dòng size = TỒN KHO của dòng đó.
     * Kho hàng được cộng từ PHIẾU NHẬP và bị trừ khi bán, nên: phiếu 100, đang bán 40, đã bán 10 -> tồn kho 90 -> còn thêm được 50.
     * Chưa có dòng kho thì lấy theo tổng phiếu nhập. Trả KHONG_GIOI_HAN nếu DB chưa có bảng phiếu nhập.
     */
    public static int toiDaChoPhep(String masanpham) {
        int nhap = tongDaNhap(masanpham);
        if (nhap == KHONG_GIOI_HAN) {
            return KHONG_GIOI_HAN;
        }
        int ton = tonKho(masanpham);
        return ton >= 0 ? ton : nhap;
    }

    /** Số lượng còn có thể THÊM nữa cho 1 dòng size, biết số đang có. KHONG_GIOI_HAN nếu không giới hạn. */
    public static int conThemDuoc(String masanpham, int soLuongDangCo) {
        int toiDa = toiDaChoPhep(masanpham);
        return toiDa == KHONG_GIOI_HAN ? KHONG_GIOI_HAN : Math.max(0, toiDa - soLuongDangCo);
    }

    /**
     * Chặn số lượng vượt TỒN KHO (kho được cộng từ phiếu nhập hàng).
     *
     * @param soLuongCu số lượng hiện tại của size (0 nếu đang thêm mới). Sửa mà KHÔNG tăng so với số hiện tại thì cho qua,
     *                  để hàng cũ chưa có phiếu không làm kẹt các thao tác sửa khác.
     * @param soLuongMoi số lượng sau khi lưu
     */
    public static void kiemTraSoLuong(String masanpham, int soLuongCu, int soLuongMoi) {
        if (soLuongMoi <= soLuongCu) {
            return;
        }
        int nhap = tongDaNhap(masanpham);
        if (nhap == KHONG_GIOI_HAN) {
            return;
        }
        if (nhap == 0) {
            throw new IllegalArgumentException("Sản phẩm \"" + masanpham + "\" chưa có phiếu nhập hàng nên chưa thể có "
                    + soLuongMoi + " sản phẩm. Hãy lập phiếu nhập ở tab Nhập hàng trước.");
        }
        int toiDa = toiDaChoPhep(masanpham);
        if (soLuongMoi <= toiDa) {
            return;
        }
        int ban = daBan(masanpham);
        int conThem = Math.max(0, toiDa - soLuongCu);
        throw new IllegalArgumentException("Size \"" + masanpham + "\": phiếu nhập " + nhap
                + (ban > 0 ? ", đã bán " + ban : "") + ", tồn kho " + toiDa + ", đang có " + soLuongCu
                + " -> chỉ được thêm tối đa " + conThem + " (tổng tối đa " + toiDa + "), bạn đang đặt "
                + soLuongMoi + ". Muốn nhiều hơn hãy lập thêm phiếu nhập.");
    }

    /**
     * Chỉ được thêm 1 size lên Quản lý sản phẩm nếu size đó ĐÃ CÓ trên phiếu nhập hàng (phiếu Hoàn tất).
     * Không có bảng phiếu thì không chặn (giữ hành vi cũ).
     */
    public static void kiemTraCoPhieu(String masanpham) {
        int daNhap = tongDaNhap(masanpham);
        if (daNhap == KHONG_GIOI_HAN || daNhap > 0) {
            return;
        }
        throw new IllegalArgumentException("Size của \"" + masanpham + "\" chưa có trên phiếu nhập hàng nên chưa thể thêm. "
                + "Hãy lập phiếu nhập (có đúng mã và size này) ở tab Nhập hàng trước.");
    }

    /** Chặn giá bán thấp hơn giá nhập của 1 dòng size. */
    public static void kiemTraGia(String masanpham, int giaBan) {
        baoLoiNeuThap(giaNhapCaoNhat(masanpham), giaBan, masanpham);
    }

    /** Chặn giá bán thấp hơn giá nhập của bất kỳ size nào thuộc mã gốc (dùng khi sửa giá chung cho cả sản phẩm). */
    public static void kiemTraGiaTheoGoc(String magoc, int giaBan) {
        baoLoiNeuThap(giaNhapCaoNhatTheoGoc(magoc), giaBan, magoc);
    }

    private static void baoLoiNeuThap(int giaNhap, int giaBan, String ma) {
        if (giaNhap > 0 && giaBan < giaNhap) {
            throw new IllegalArgumentException("Giá bán của \"" + ma + "\" (" + tien(giaBan)
                    + "đ) không được thấp hơn giá nhập trên phiếu nhập hàng (" + tien(giaNhap) + "đ).");
        }
    }
}
