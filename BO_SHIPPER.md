# BỎ CHỨC NĂNG SHIPPER - luồng đơn hàng mới

## Luồng mới
Khách đặt hàng -> **Người bán xác nhận** -> **Người bán xác nhận "Đã đưa cho vận chuyển"** -> **Người bán xác nhận "Đã giao"** -> **Khách bấm "Đã nhận hàng"**.

Ở trang **Cập nhật trạng thái đơn hàng** (`/capnhattrangthaiservlet`, vai trò QUANLY), mỗi dòng đơn đi theo `trangthai.tinhtrang`:

| Mã | Tên hiển thị | Ai chuyển | Nút ở trang người bán |
|----|--------------|-----------|-----------------------|
| 0 | Chờ xác nhận | khách đặt | chọn **Đã xác nhận** (hoặc Hủy đơn) rồi Cập nhật |
| **5** (mới) | Đã xác nhận | người bán | **Đã đưa cho vận chuyển** / Hủy đơn |
| 1 | Đang giao | người bán | **Đã giao hàng** / Hủy đơn |
| 4 | Đã giao (chờ khách) | người bán | chỉ còn Hủy đơn (người bán không bấm thay khách) |
| 2 | Đã nhận | **khách** (nút "Đã nhận hàng" ở trang Đơn hàng) | Hủy/hoàn trả |
| 3 | Hủy đơn | | |

- Đơn có in tên/số theo yêu cầu vẫn phải "Đã in xong" mới được **xác nhận** (bước 0 -> 5), giống quy tắc cũ.
- Khách vẫn tự hủy được khi đơn ở 0 / 5 / 1 (như trước, trừ áo đã vào in).

## Đã gỡ
- Trang & servlet shipper cũ: `/dangnhapvanchuyensvl`, `/dangxuatvanchuyensvl`, `/quanlyvanchuyenservlet` (+ `dangnhapvanchuyen.jsp`, `quanlyvanchuyen.jsp`, `VanChuyenDAO`, `VanChuyen`).
- Cổng shipper mới của Nguyễn Đức Anh: `/nguyenducanh/shipper`, `/nguyenducanh/shipper/login`, `/nguyenducanh/giaohang/admin` (phân công, đối soát COD), `/nguyenducanh/theo-doi-giao-hang` (+ `GiaoHangDAO`, `NguyenDucAnh/view/*`).
- Admin: **Quản lý vận chuyển** (tài khoản shipper) và **lương người vận chuyển** (`/quanlyvanchuyenadmin`, `/luongvanchuyenadmin`, `LuongVanChuyenDAO`...). Mục "Quản lý nhân sự và lương" nay mở thẳng `/luongnhanvienbanhang`.
- Link "Bạn là đối tác vận chuyển?" ở trang đăng nhập, nút "Theo dõi giao hàng" ở trang Đơn hàng của khách, khối "Người vận chuyển" ở chi tiết hóa đơn.

## Giữ nguyên
- **Phí vận chuyển / phương thức giao (STANDARD, EXPRESS)** khi khách đặt hàng (`ShippingFeeCalculator`, cột `donhang.phivanchuyen`).
- Toàn bộ bảng/cột shipper trong DB (giữ làm lịch sử) - web không còn đọc.
- `TrangThaiDAO.dongBoSauKhiHuyDong`: vẫn tự tính lại tổng tiền đơn khi hủy 1 dòng (bỏ phần đồng bộ shipper).

## Cần làm
1. Chạy `migration_bo_shipper.sql` trên database `datn` (cho phép tinhtrang = 5, đổi đơn "Đang giao chờ shipper" cũ về "Đã xác nhận").
2. NetBeans: **Clean and Build** (thư mục `build/` cũ đã bỏ khỏi gói, tránh còn sót trang shipper đã xóa).
3. Chưa biên dịch/chạy thử trong môi trường này (không có Tomcat/SQL Server/servlet-api); đã biên dịch kiểm tra các file DAO và rà soát tham chiếu tới lớp đã xóa (không còn).
