package util;

import java.io.IOException;
import java.util.List;
import model.GioHang;

/**
 * Tính phí ship cho đơn của KHÁCH bằng API Giao Hàng Nhanh.
 * Dùng chung cho: GhnDiaChiServlet (hiện phí khi khách chọn địa chỉ), MaVanChuyenKhachServlet (xem trước mã giảm phí ship)
 * và DonHangServlet (tính lại lần cuối khi đặt hàng - không tin số tiền từ trình duyệt).
 *
 * Khối lượng và kích thước do SERVER tính từ giỏ hàng đã chọn (session "listCart"), khách không sửa được.
 * Database chưa có cột khối lượng sản phẩm nên tạm quy ước mỗi sản phẩm GRAM_MOI_SP gram.
 */
public final class PhiShipGhn {

    /** Quy ước khối lượng 1 sản phẩm (áo + túi đóng gói). Sửa số này nếu cửa hàng muốn chính xác hơn. */
    public static final int GRAM_MOI_SP = 300;
    public static final String STANDARD = "STANDARD";
    public static final String EXPRESS = "EXPRESS";

    /** Mỗi kiện tối đa 66 sản phẩm = 19.800 gram (< giới hạn 19.999 gram của GHN). */
    public static final int MAX_SP_MOI_KIEN = 19999 / GRAM_MOI_SP;

    private PhiShipGhn() { }

    /** Phí GHN cho 1 kiện gồm {@code soSp} sản phẩm (soSp <= MAX_SP_MOI_KIEN). */
    private static int phiMotKien(int quanId, String maPhuong, int soSp)
            throws IOException, InterruptedException {
        int gram = soSp * GRAM_MOI_SP;
        int cao = 5 + (soSp - 1) * 2;                     // xếp chồng nhiều áo thì hộp cao hơn (GhnClient giới hạn tối đa 60cm)
        return GhnClient.tinhPhiSo(quanId, maPhuong, gram, cao);
    }

    public static int tongSoLuong(List<GioHang> ds) {
        int n = 0;
        if (ds != null) {
            for (GioHang g : ds) {
                n += g.getSoluong();
            }
        }
        return n;
    }

    /** Trả về {phí giao tiêu chuẩn, phí giao nhanh}, đơn vị đồng. Ném IOException kèm lý do nếu GHN từ chối. */
    public static int[] tinh(int quanId, String maPhuong, List<GioHang> ds)
            throws IOException, InterruptedException {
        int sl = tongSoLuong(ds);
        if (sl <= 0) {
            throw new IOException("Chưa có sản phẩm nào được chọn để thanh toán.");
        }
        // KHÔNG GIỚI HẠN số lượng: GHN chỉ nhận mỗi kiện tối đa 19.999 gram, nên đơn nặng hơn được tách thành nhiều kiện
        // (mỗi kiện đầy MAX_SP_MOI_KIEN sản phẩm + 1 kiện phần dư) rồi CỘNG phí các kiện lại.
        int soKienDay = sl / MAX_SP_MOI_KIEN;
        int du = sl % MAX_SP_MOI_KIEN;
        int tieuChuan = 0;
        if (soKienDay > 0) {
            tieuChuan += soKienDay * phiMotKien(quanId, maPhuong, MAX_SP_MOI_KIEN);
        }
        if (du > 0) {
            tieuChuan += phiMotKien(quanId, maPhuong, du);
        }
        // Giao nhanh giữ đúng quy tắc cũ của cửa hàng: phí tiêu chuẩn x 1,5
        int nhanh = (int) Math.round(tieuChuan * 1.5);
        return new int[]{tieuChuan, nhanh};
    }

    /** Chọn đúng phí theo phương thức; phương thức lạ -> IllegalArgumentException (giống ShippingFeeCalculator). */
    public static int theoPhuongThuc(int[] phi, String phuongThuc) {
        if (STANDARD.equals(phuongThuc)) {
            return phi[0];
        }
        if (EXPRESS.equals(phuongThuc)) {
            return phi[1];
        }
        throw new IllegalArgumentException("Phương thức vận chuyển không hợp lệ.");
    }
}
