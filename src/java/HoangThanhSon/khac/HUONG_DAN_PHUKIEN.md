# Chức năng Phụ kiện

## Cài đặt
1. Chạy `migration_phukien.sql` (cùng thư mục) trên database `datn` đang có dữ liệu. File chỉ THÊM
   (bảng `phukien_thongtin` + 6 phụ kiện mẫu), không xóa gì. Không chạy `datn.sql` để thêm phụ kiện vì file đó
   xóa toàn bộ bảng rồi tạo lại.
2. NetBeans: Clean and Build, chạy lại Tomcat.

## Phía khách (không đổi)
- `/phukienservlet` (menu "Phụ kiện"), chi tiết `/chitietphukien?ma=...`

## Phía quản lý: nằm trong luồng Quản lý sản phẩm
- Vai trò QUANLY: vào "Quản lý sản phẩm", bấm tab **Phụ kiện** (cạnh tab "Áo đấu") để sang trang quản lý phụ kiện
  `/quanlyphukien`. Ở trang phụ kiện, mục "Quản lý sản phẩm" trên menu vẫn sáng và tab "Áo đấu" quay lại danh sách áo.
- Vai trò ADMIN: không còn quản lý phụ kiện (đã chuyển hẳn sang luồng Quản lý sản phẩm của QUANLY). Tab **Flash Sale** cạnh tab Phụ kiện cũng thuộc luồng này.
- Khách, vận chuyển: không thấy gì; gõ thẳng địa chỉ sẽ bị chuyển về trang đăng nhập hoặc trang chủ của
  vai trò đó (trang JSP cũng tự chuyển hướng nếu mở thẳng file).

## File MỚI (đều nằm trong HoangThanhSon)
- model/PhuKien.java
- modeldao/PhuKienDAO.java
- servlet/PhuKienServlet.java, ChiTietPhuKienServlet.java, QuanLyPhuKienServlet.java
- view/phukien.jsp, chitietphukien.jsp, quanlyphukien.jsp (bản chạy thật nằm ở web/view, giống các trang khác)
- khac/migration_phukien.sql, khac/HUONG_DAN_PHUKIEN.md

## File CÓ SẴN đã sửa nhỏ (đều có chú thích trong code)
- NguyenDucAnh/modeldao/nguoidungdao.java, nguoibandao.java: hàm `sp()` bỏ phụ kiện khỏi danh sách áo
  (để phụ kiện không hiện lẫn ở trang Sản phẩm, tab Áo đấu của Quản lý sản phẩm, Top yêu thích).
- NguyenDucAnh/servlet/ChiTietSanPhamServlet.java: mã phụ kiện được chuyển sang /chitietphukien.
- LuongDucAnh/modeldao/FlashSaleDAO.java: phụ kiện KHÔNG tham gia Flash Sale (kể cả chương trình "áp dụng tất cả
  sản phẩm") và không hiện trong danh sách chọn sản phẩm của Flash Sale. Lý do: trang phụ kiện luôn hiện giá thường,
  nếu giỏ hàng giảm giá Flash thì giá sẽ lệch nhau.
- BuiDuyKhanh/util/ChatbotEngine.java: câu trả lời "shop có bán phụ kiện không".
- BuiDuyKhanh/util/AdminGuard.java: cập nhật chú thích phân quyền (phụ kiện và Flash Sale thuộc QUANLY).
- web/view/nguoiban.jsp: thanh tab "Áo đấu | Phụ kiện | Flash Sale" ở đầu trang.
- web/view/_lodi_header.jsp: mục menu "Phụ kiện" cho khách.
- Các trang quản lý trong web/view: đã bỏ mục "Quản lý phụ kiện" và "Quản lý Flash Sale" khỏi menu bên trái (vào qua tab trong Quản lý sản phẩm).
- Mỗi JSP đã sửa được đồng bộ lại sang bản sao trong src/java/<người>/view (dự án đang giữ bản sao theo từng người).
- Trang Quản lý kho hàng giữ nguyên (liệt kê cả phụ kiện vì sổ kho dùng chung).

## Cách hoạt động
Phụ kiện dùng chung bảng nguoiban / nguoidung / khohang với áo (danhmuc = 'Phụ kiện', kichco = 'FREE',
magoc = masanpham) nên giỏ hàng, đặt hàng, trừ/hoàn kho, vận chuyển, doanh thu, đánh giá chạy luôn.
Thông tin riêng (loại, thương hiệu, mô tả) nằm ở bảng `phukien_thongtin`.

## Trang quản lý có
Thẻ thống kê (bấm để lọc), tìm theo mã/tên/thương hiệu, lọc theo loại và trạng thái, thêm, sửa,
nhập thêm hàng (cộng cả tồn kho lẫn sổ kho), ngừng bán/mở bán, xóa (chặn xóa nếu phụ kiện đã có trong đơn hàng).
