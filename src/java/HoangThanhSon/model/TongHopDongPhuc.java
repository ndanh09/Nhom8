package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Kết quả "Tổng hợp đồng phục theo size" (Hoàng Thanh Sơn) - chỉ là số liệu ĐỌC từ database, không có logic ghi.
 * Mọi mảng theo size (Dong.sl, tongCot) có cùng thứ tự và độ dài với {@link #sizes}.
 */
public class TongHopDongPhuc {

    /** Một dòng của bảng = một mẫu sản phẩm (gộp theo magoc). */
    public static class Dong {

        public String ma;           // mã gốc (magoc)
        public String ten;
        public String hinh;
        public String danhmuc;
        /** Số lượng theo từng size; null = mẫu này KHÔNG có dòng size đó trong database (khác với 0 = hết hàng). */
        public Integer[] sl;
        public long tong;           // tổng tồn kho của mẫu = tổng các size
    }

    /** Các thẻ thống kê (tính trên danh sách ĐANG LỌC). */
    public int soMau;
    public long tongTon;
    public int bienTheCon;          // số (mẫu x size) còn hàng (số lượng > 0)
    public int bienTheHet;          // số (mẫu x size) có dòng nhưng hết hàng (số lượng <= 0)
    public int loaiSizeCon;         // số loại size (cột) có tổng > 0
    public int loaiSizeHet;         // số loại size (cột) xuất hiện nhưng tổng <= 0
    public final List<String> sizeNhieuNhat = new ArrayList<>();   // các size đồng hạng nhiều nhất
    public long soLuongNhieuNhat;

    /** Danh sách size thực tế trong database (cột của bảng) - ổn định, không đổi theo bộ lọc. */
    public final List<String> sizes = new ArrayList<>();
    public final List<String> danhMuc = new ArrayList<>();
    public final List<Dong> dong = new ArrayList<>();
    public long[] tongCot;          // dòng tổng cộng: tổng từng size của các dòng đang hiển thị
    public long tongCong;

    // Ghi chú chất lượng dữ liệu (tính trên TOÀN BỘ dữ liệu, không phụ thuộc bộ lọc)
    public int soDongThieuSoLuong;  // soluongsanpham NULL
    public int soDongSoLuongAm;     // soluongsanpham < 0
    public int soCapTrungSize;      // cặp (mẫu, size) có nhiều hơn 1 dòng
    public int soDongKhongGhiSize;  // kichco NULL / rỗng
    public int soDongLechKho = -1;  // dòng có số lượng khác khohang.soluongton (-1 = không đối chiếu được)
    public int soDongThieuKho = -1; // dòng không có dòng khohang nào (-1 = không đối chiếu được)
    public int tongSoDong;          // tổng số dòng (biến thể) đã đọc từ nguoiban
}
