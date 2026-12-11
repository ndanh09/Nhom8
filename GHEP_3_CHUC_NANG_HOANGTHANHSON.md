# Ghi chú ghép: lấy `ghep(1)` làm chuẩn, bổ sung 3 chức năng còn thiếu từ `ghep_full(3)`

Nền: **SD22333_JAV102_Nhom8_da_ghep (1)** (giữ nguyên toàn bộ chức năng của bản này).
Bổ sung từ **Nhom8_gop_ghep_full (3)** – 3 chức năng của Hoàng Thanh Sơn mà bản nền chưa có:

| # | Chức năng | URL | Vai trò | Vị trí menu |
|---|-----------|-----|---------|-------------|
| 1 | Báo cáo tỷ lệ đơn hàng (chỉ xem) | `/baocaotyledonhang` | QUANLY | Sidebar, ngay sau "Cập nhật trạng thái đơn hàng" |
| 2 | Hồ sơ khách hàng: avatar + popup trên Navbar, Trang cá nhân, Chỉnh sửa thông tin | `/trangcanhan`, `/chinhsuathongtin` | Khách hàng | Bấm avatar tròn góc phải Navbar |
| 2b | Quản lý thông tin khách hàng (Admin chỉ xem) | `/admin/thongtinkhachhang` | ADMIN | Sidebar, ngay sau "Yêu thích theo tài khoản" |
| 3 | Tổng hợp đồng phục theo size (chỉ xem) | `/tonghopdongphuc` | QUANLY | Tab "Tổng hợp đồng phục" cạnh "Khiếu nại đơn hàng" |

## BẮT BUỘC chạy 1 lần (chỉ cho chức năng 2)
`migration_hoso_khachhang.sql` (ở thư mục gốc) – thêm 2 cột `avatar`, `updated_at` vào bảng `dangky`.
Chạy lại nhiều lần được, không xóa dữ liệu. Chưa chạy thì web vẫn chạy bình thường; chỉ nút "Lưu thay đổi" báo chưa sẵn sàng.
Chức năng 1 và 3 chỉ đọc dữ liệu, không cần SQL.

## File mới (48 file)
`src/java/HoangThanhSon/{servlet,modeldao,model,util,view,css,js,khac}/…`, bản chạy thật `web/view|css|js/…`,
`web/image/avatar_default.png`, `migration_hoso_khachhang.sql`, 3 file `HUONG_DAN_*.md` (mô tả chi tiết từng chức năng).

## File của bản nền đã sửa (chỉ chèn đúng phần cần thiết)
- `web/view/_admin_sidebar.jsp` – thêm 2 mục menu (+ khóa `thongtinkh`, `baocaotyledon`).
- `web/view/_sp_tabs.jsp` – thêm tab "Tổng hợp đồng phục" (khóa `tonghop`).
- `web/view/_lodi_header.jsp` (+ bản sao `NguyenDucAnh/view`) – avatar tròn + popup cho khách đăng nhập.
- `LuongDucAnh/model/dangkytaikhoan.java` – thêm `avatar`, `updatedAt`, `diem`.
- `LuongDucAnh/modeldao/dangnhapdao.java` – đọc thêm `diachi`, `avatar`, `updated_at` (nếu có cột).
- `LuongDucAnh/modeldao/dangkydao.java` – `dktk()` và `layThongTin()` không còn SELECT `matkhau`.
- `LuongDucAnh/servlet/dangnhap.java` – không giữ mật khẩu trong session; 2 tài khoản cố định nạp hồ sơ từ bảng `dangky`.
- `web/view/quantrivien.jsp` (+ bản sao) – cột mật khẩu của KHÁCH HÀNG hiện "Đã ẩn" (bắt buộc vì `dktk()` không còn lấy mật khẩu).

## Điều chỉnh so với bản của B để khớp bản nền
- 3 trang admin mới (`baocaotyledonhang`, `quanlythongtinkhachhang`, `tonghopdongphuc`) dùng **sidebar và tab chung**
  (`_admin_sidebar.jsp`, `_sp_tabs.jsp`) đúng quy ước của bản nền, thay vì nhúng sidebar riêng như bản B.
  Vì vậy KHÔNG sửa từng trang quản trị để thêm menu như file hướng dẫn của B mô tả.
- Giữ nguyên các phần riêng của bản nền: `INSERT` chống trùng email ở `dangkydao.dk()`, mục menu "Mẫu in áo",
  `jsp-config` UTF-8 trong `web.xml`, toàn bộ chức năng In áo / Thiết kế / Báo cáo font… không bị đụng tới.

## Chưa kiểm thử runtime
Môi trường ghép không có JDK/Tomcat/SQL Server. Đã kiểm tra tĩnh: mọi import nội bộ có class, không trùng tên class / URL servlet,
forward JSP và tài nguyên CSS/JS/ảnh đều tồn tại, các file đăng nhập giống hệt bản B đã chạy. Hãy **Clean and Build** rồi thử:
đăng nhập khách → avatar → Chỉnh sửa; ADMIN → Quản lý thông tin khách hàng; QUANLY → Báo cáo tỷ lệ đơn hàng và tab Tổng hợp đồng phục.
(Các file hướng dẫn của B có nhắc `datn_final_gop.sql` PHẦN 17–19: file đó không có trong cả hai bản, chỉ là câu SELECT đối chiếu tùy chọn.)
