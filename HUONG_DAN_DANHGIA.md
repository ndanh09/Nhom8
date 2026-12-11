# Module Đánh giá & nhận xét sản phẩm (NguyenDucAnh)

## Cách cài
1. Giải nén file zip này **chép đè** vào thư mục gốc project `Nhom8` (giữ nguyên cấu trúc thư mục).
2. Chạy `migration_danhgia.sql` trong SQL Server (database `datn`). Chạy lại nhiều lần vẫn an toàn.
3. Build & chạy lại project trên NetBeans/Tomcat. Không cần sửa `web.xml` (servlet dùng `@WebServlet`).

## Địa chỉ
| Ai | URL | Việc |
|---|---|---|
| Mọi người | `/chitietsanpham?ma=<masanpham>` (mục "Đánh giá & nhận xét"), lọc sao `&sao=1..5` | Xem điểm TB, phân bố sao, danh sách |
| Khách hàng | `/danhgia?action=form&ma=<masanpham>` | Gửi đánh giá |
| Khách hàng | `/danhgia?action=cuatoi` | Đánh giá của tôi (kể cả đã ẩn) |
| Admin hoặc Quản lý (ADMIN, QUANLY) | `/quanlydanhgia` | Danh sách, tìm kiếm, lọc, sắp xếp, phân trang, thống kê, ẩn/hiện |
| Admin | `/quanlydanhgia?action=chitiet&id=<id>` | Chi tiết 1 đánh giá |

## Điểm khác bản đặc tả (đã đối chiếu với DB thật)
- Khách hàng định danh bằng **email** (không có mã INT) → `danhgia.makhachhang NVARCHAR(100)`, có FK tới `dangky(email)`.
- Mỗi size là 1 `masanpham` riêng, cùng 1 **mã gốc** `nguoiban.magoc` → đánh giá tính theo `magoc`
  và đơn hàng: mỗi khách được đánh giá sản phẩm một lần cho từng `madonhang` đã nhận; mua lại ở đơn khác thì được đánh giá thêm. Điểm TB gộp mọi size và mọi lượt mua.
- "Giao thành công" = `trangthai.tinhtrang = 2` (Đã nhận), giống module doanh thu/lương.
- Việc kiểm tra đã nhận hàng nằm ngay trong câu `INSERT ... WHERE EXISTS`, nên không thể lách bằng dữ liệu form.

## File đã sửa (ngoài file mới)
- `ChiTietSanPhamServlet.java`, `chitietsanpham.jsp`: nạp + nhúng mục đánh giá.
- `_lodi_header.jsp`: thêm link "Đánh giá của tôi" cho khách đã đăng nhập.
- 34 JSP admin (bản `web/view` và bản `src/java/*/view`): thêm 1 dòng menu "Quản lý đánh giá" (hiện cho ADMIN và QUANLY) dưới "Quản lý banner".
