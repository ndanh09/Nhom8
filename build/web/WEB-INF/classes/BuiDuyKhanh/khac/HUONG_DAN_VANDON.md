# QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN (phần của Bùi Duy Khánh)

Trang dành cho tài khoản **QUANLY** (locnxth08880@gmail.com): quản lý vận đơn của từng đơn hàng.
Mỗi đơn hàng có **một vận đơn** với:
- **Mã vận đơn riêng của hệ thống** (`VD` + ngày + số thứ tự, ví dụ `VD2612040007`) - tự sinh, không trùng.
- **Mã vận đơn của đơn vị vận chuyển** (GHN, GHTK, Viettel Post...) - nhập và **sửa được bất cứ lúc nào**.
- Thông tin giao nhận (người nhận, SĐT, địa chỉ), khối lượng, tiền thu hộ COD, ngày gửi, ngày giao dự kiến, ghi chú.
- **Trạng thái**: Chờ lấy hàng -> Đã bàn giao -> Đang vận chuyển -> Đã giao / Giao thất bại / Đã hủy, kèm **lịch sử cập nhật**.

## 1. Cài đặt
1. Chạy `migration_vandon.sql` trên database `datn` (SQL Server). Không xóa dữ liệu cũ, chạy lại nhiều lần vẫn an toàn.
   Cuối script có 3 câu kiểm tra: 2 câu đầu trả về `1`, câu thứ 3 trả về số vận đơn.
2. NetBeans: *Clean and Build*, chạy lại Tomcat.
3. Đăng nhập `locnxth08880@gmail.com` -> sidebar **Quản lý vận chuyển** (hoặc tab **Vận đơn** của nhóm Quản lý sản phẩm), địa chỉ `/quanlyvandon`.

> Chưa chạy SQL thì trang hiện hướng dẫn chạy migration, mọi chức năng khác vẫn chạy như cũ.

## 2. Cách dùng
1. Bảng **Đơn hàng chờ tạo vận đơn** liệt kê đơn đã được người bán *xác nhận*, chưa bị khóa và chưa có vận đơn. Bấm **Tạo vận đơn**.
2. Form tự điền người nhận, SĐT, địa chỉ, COD (bằng tổng tiền nếu thanh toán khi nhận hàng, 0 nếu đã thanh toán online). Chọn đơn vị vận chuyển rồi lưu.
3. Khi giao cho hãng: bấm **Sửa**, nhập **mã vận đơn của hãng**, chuyển trạng thái **Đã bàn giao** (từ bước này bắt buộc có mã của hãng).
4. Đổi nhanh trạng thái ở cột *Thao tác* của danh sách; **Sửa** để thêm / đổi mã vận và mọi thông tin khác (xem được lịch sử).
5. **Xóa** chỉ áp dụng cho vận đơn đang "Chờ lấy hàng" hoặc đã hủy.
6. Lọc theo trạng thái, tìm theo mã vận đơn / mã của hãng / mã đơn / tên / SĐT / hãng. Nút **Sao chép** ở mã của hãng.

Khách hàng xem **mã vận đơn, đơn vị, mã tra cứu của hãng, tình trạng vận chuyển, ngày dự kiến** ở trang *Chi tiết sản phẩm của hóa đơn* (không hiện ghi chú nội bộ; vận đơn đã hủy thì ẩn).

## 3. Quy tắc
- Mỗi đơn hàng tối đa 1 vận đơn (ràng buộc UNIQUE). Cùng một hãng, một mã vận chỉ gắn cho 1 đơn.
- Không tạo vận đơn cho đơn chưa xác nhận hoặc đã bị khóa.
- **Không đụng tới trạng thái đơn hàng** (`trangthai.tinhtrang`): đơn vẫn chuyển trạng thái ở trang "Cập nhật trạng thái đơn hàng" như cũ.
- Mọi thao tác ghi đều kiểm tra CSRF và chỉ vai trò QUANLY (`AdminGuard.kiemTraQuanLy`).

## 4. Danh sách file
**Mới**: `BuiDuyKhanh/model/VanDon.java`, `model/VanDonLichSu.java`, `modeldao/VanDonDAO.java`, `servlet/QuanLyVanDonServlet.java`,
`view/quanlyvandon.jsp` (+ `web/view/quanlyvandon.jsp`), `migration_vandon.sql`, file này.

**Sửa (chỉ thêm dòng)**: `web/view/_admin_sidebar.jsp` (mục sidebar), `web/view/_sp_tabs.jsp` (tab Vận đơn),
`HoangThanhSon/servlet/ChiTietHoaDonServlet.java` + `chitiethoadon.jsp` (hiện vận đơn cho khách).

## 5. Checklist thử trên DB thật
1. Chạy SQL -> 2 câu đầu ra `1`.
2. Đặt 1 đơn bằng tài khoản khách, vào *Cập nhật trạng thái đơn hàng* xác nhận đơn -> đơn xuất hiện ở "Đơn hàng chờ tạo vận đơn".
3. Tạo vận đơn -> có mã `VD...`; thử tạo lần 2 cho cùng đơn (phải báo đã có).
4. Sửa: nhập mã hãng, chuyển "Đã bàn giao"; thử chuyển khi chưa có mã hãng (phải bị chặn); nhập cùng mã hãng cho đơn khác (phải báo trùng).
5. Khách mở chi tiết hóa đơn -> thấy mã vận đơn và tình trạng.
6. Xóa vận đơn "Chờ lấy hàng" (được); xóa vận đơn "Đang vận chuyển" (phải bị chặn).
