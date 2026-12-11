# HỒ SƠ KHÁCH HÀNG (Hoàng Thanh Sơn) - Avatar, Trang cá nhân, Quản lý thông tin khách hàng (Admin chỉ xem)

## 1. Chạy dự án (3 bước)
1. **Chạy migration SQL** (chỉ thêm 2 cột vào bảng `dangky`, không xóa dữ liệu): mở `migration_hoso_khachhang.sql`
   bằng SSMS / Azure Data Studio, chọn database `datn`, Execute. Chạy lại nhiều lần được.
   > KHÔNG chạy lại cả file `datn_final_gop.sql` trên database đang dùng (đầu file có `DROP TABLE`). File đó đã được
   > thêm "PHẦN 17" ở cuối chỉ để database tạo mới có sẵn 2 cột; với database cũ chỉ cần file migration.
2. Mở project bằng NetBeans -> **Clean and Build** -> Run (Tomcat 10+ / Jakarta, như trước).
3. Đăng nhập khách (vd `khanh123@gmail.com` / `123`) và Admin (`anhldth08719@gmail.com` / `admin123`) để thử.

Chưa chạy migration thì website vẫn chạy bình thường (đăng nhập, popup, trang cá nhân đều không lỗi, avatar = mặc định);
chỉ riêng nút "Lưu thay đổi" báo "chức năng chưa sẵn sàng" cho tới khi chạy migration.

## 2. Thay đổi database (bảng `dangky`)
| Cột | Kiểu | Ý nghĩa |
|---|---|---|
| `avatar` | `NVARCHAR(255) NULL` | TÊN FILE ảnh đại diện (vd `avatar_3f9c...e1.jpg`). NULL = ảnh mặc định |
| `updated_at` | `DATETIME2 NULL` | Thời điểm khách cập nhật hồ sơ gần nhất |

```sql
IF COL_LENGTH('dbo.dangky','avatar') IS NULL     ALTER TABLE dbo.dangky ADD avatar NVARCHAR(255) NULL;
IF COL_LENGTH('dbo.dangky','updated_at') IS NULL ALTER TABLE dbo.dangky ADD updated_at DATETIME2 NULL;
```
Không đổi tên bảng/cột nào khác, không thêm giới tính / ngày sinh / ngày đăng ký.

## 3. File mới (đặt trong các thư mục `HoangThanhSon`; bản chạy thật của JSP/CSS/JS nằm trong `web/`)
- `HoangThanhSon/modeldao/HoSoKhachHangDAO.java` - đọc hồ sơ, cập nhật hồ sơ (khách), danh sách/tìm kiếm/phân trang/chi tiết (Admin, chỉ SELECT). Không bao giờ chọn cột `matkhau`.
- `HoangThanhSon/util/AvatarStorage.java` - kiểm tra + lưu ảnh đại diện an toàn.
- `HoangThanhSon/util/HoSoSession.java` - lấy khách đang đăng nhập từ session; làm mới `user` trong session (không có mật khẩu).
- `HoangThanhSon/servlet/TrangCaNhanServlet.java` - `/trangcanhan`
- `HoangThanhSon/servlet/ChinhSuaThongTinServlet.java` - `/chinhsuathongtin` (GET form, POST lưu, multipart)
- `HoangThanhSon/servlet/ThongTinKhachHangAdminServlet.java` - `/admin/thongtinkhachhang` (chỉ GET)
- `web/view/trangcanhan.jsp`, `web/view/chinhsuathongtin.jsp`, `web/view/quanlythongtinkhachhang.jsp` (+ bản sao trong `HoangThanhSon/view/`)
- `web/css/lodi-hoso.css`, `web/js/lodi-hoso.js` (popup avatar), `web/js/lodi-hoso-admin.js` (AJAX Admin) (+ bản sao trong `HoangThanhSon/css|js/`)
- `web/image/avatar_default.png` - avatar mặc định
- `migration_hoso_khachhang.sql` (thư mục gốc và `HoangThanhSon/khac/`), file hướng dẫn này.

## 4. File đã sửa
- `LuongDucAnh/model/dangkytaikhoan.java` - thêm `avatar`, `updatedAt`, `diem` + getter/setter (giữ nguyên mọi thứ cũ).
- `LuongDucAnh/modeldao/dangnhapdao.java` - đọc thêm `diachi`, `avatar`, `updated_at` "nếu có cột" (đăng nhập không lỗi dù chưa migration).
- `LuongDucAnh/modeldao/dangkydao.java` - `dktk()` và `layThongTin()` KHÔNG còn SELECT `matkhau`.
- `LuongDucAnh/servlet/dangnhap.java` - 2 chỗ nhỏ: xóa mật khẩu khỏi đối tượng `user` trong session; 2 tài khoản cố định (`khanh123`, `danh123`) được nạp họ tên/sđt/địa chỉ/avatar từ bảng `dangky` (nếu có dòng). Cơ chế đăng nhập/đăng xuất không đổi.
- `web/view/_lodi_header.jsp` (+ bản sao `NguyenDucAnh/view/`) - Navbar: khách đăng nhập chỉ còn avatar tròn 38px ở góc phải (sau Giỏ hàng) + popup. Tìm kiếm, giỏ hàng, menu, phần Admin/chưa đăng nhập giữ nguyên.
- `web/view/quantrivien.jsp` (+ bản sao) - cột mật khẩu của KHÁCH HÀNG hiện "Đã ẩn" (không còn `${kh.matkhau}`); dữ liệu khách được escape (`c:out`). Chức năng quản lý tài khoản ở `/qtv` giữ nguyên.
- 26 trang Admin/Quản lý (+ bản sao) - thêm 1 dòng menu "Quản lý thông tin khách hàng" (chỉ hiện với vai trò ADMIN) sau mục "Yêu thích theo tài khoản".
- `datn_final_gop.sql` - thêm PHẦN 17 (cùng nội dung migration, idempotent) ở cuối file; phần đầu file giữ nguyên.

## 5. Cách hoạt động / bảo mật
- Khách chỉ xem/sửa hồ sơ của chính mình: email lấy từ session (`HoSoSession`), KHÔNG đọc từ URL/form. Email, mật khẩu, trạng thái, điểm không có trong form và không nằm trong câu `UPDATE` (email chỉ là điều kiện `WHERE`, nên không ảnh hưởng khóa ngoại đơn hàng, giỏ hàng, đánh giá, điểm thưởng, đổi trả).
- Form chỉnh sửa có CSRF token; kiểm tra họ tên (2-100 ký tự), số điện thoại (9-12 số), địa chỉ (<=255), từ chối ký tự `<` `>`.
- Avatar: JPG/JPEG/PNG/WEBP, tối đa 5MB. Backend kiểm tra dung lượng, đuôi, MIME và nội dung thật (chữ ký byte; JPG/PNG phải giải mã được, giới hạn ~16 triệu điểm ảnh; WEBP kiểm tra cấu trúc RIFF); đuôi - MIME - nội dung phải khớp nhau. Tên file do server sinh (`avatar_<uuid>.<đuôi>`), lưu trong `lodi_uploads/image` (cùng nơi ảnh sản phẩm, ngoài webapp, không mất khi deploy lại) và phục vụ qua `/image/<tên>`. DB chỉ lưu tên file. Đổi ảnh thì ảnh cũ bị xóa.
- Sau khi lưu: cập nhật lại `user` trong session (Navbar/popup hiện ngay), chuyển về `/trangcanhan` kèm thông báo.
- Admin: `ThongTinKhachHangAdminServlet` chỉ có `doGet` (POST/PUT/DELETE trả 405), bảo vệ bằng `AdminGuard` (trang: `kiemTraAdmin`; AJAX: `laAdmin` -> 401 JSON). DAO phía Admin chỉ SELECT. Giao diện không có nút sửa/cập nhật/xóa.
- Tự cập nhật: trang Admin dùng AJAX polling 12 giây/lần (đổi `data-poll` trong `quanlythongtinkhachhang.jsp`), dùng đúng từ khóa + trang đang xem, chỉ vẽ lại khi dữ liệu thật sự đổi, dòng vừa đổi nhấp nháy nền vàng; popup chi tiết đang mở cũng tự làm mới.

## 6. Hướng dẫn kiểm tra
| # | Thao tác | Kết quả mong đợi |
|---|---|---|
| 1 | Đăng nhập khách | Navbar chỉ có avatar tròn nhỏ ở góc phải, không có tên/chữ "Tài khoản" |
| 2 | Khách chưa có ảnh | Avatar mặc định (vàng - đen) |
| 3 | Bấm avatar | Popup: ảnh, họ tên, email, SĐT, địa chỉ, nút "Tùy chỉnh thông tin", "Đăng xuất" (+ liên kết nhỏ "Trang cá nhân", "Đánh giá của tôi") |
| 4 | Bấm avatar lần 2 / bấm ra ngoài / Esc | Popup đóng |
| 5 | Mở `/trangcanhan` | Đúng dữ liệu của mình, không có mật khẩu; chưa đăng nhập thì chuyển về trang đăng nhập |
| 6 | `/chinhsuathongtin`: sửa họ tên, SĐT, địa chỉ -> Lưu | Về trang cá nhân với thông báo thành công; popup hiện dữ liệu mới ngay |
| 7 | Chọn ảnh -> xem trước -> Lưu | Avatar mới hiện ngay trên Navbar; "Hủy" thì không lưu |
| 8 | Chọn file .exe/.html/.svg hoặc đổi đuôi thành .jpg, hoặc ảnh > 5MB | Báo lỗi, không lưu |
| 9 | Đăng xuất rồi đăng nhập lại | Vẫn thấy avatar + thông tin mới |
| 10 | Sửa URL `?email=...` / gửi request thủ công kèm email người khác | Không ảnh hưởng tài khoản khác |
| 11 | Đăng nhập Admin -> menu "Quản lý thông tin khách hàng" (`/admin/thongtinkhachhang`) | Danh sách: ảnh, email, họ tên, SĐT, địa chỉ, cập nhật gần nhất |
| 12 | Tìm theo tên / email / SĐT, chuyển trang, "Xem chi tiết" | Đúng kết quả; không có mật khẩu |
| 13 | Để trang Admin mở, khách (trình duyệt khác) đổi thông tin | Trong <= 12 giây dòng đó tự cập nhật (nhấp nháy), không cần F5 |
| 14 | Admin thử POST/PUT/DELETE tới `/admin/thongtinkhachhang` | 405; trang không có nút sửa |
| 15 | `/qtv`, quản lý đơn hàng, giỏ hàng, đặt hàng, đăng ký/đăng nhập/đăng xuất | Hoạt động như cũ; danh sách khách ở `/qtv` cột mật khẩu hiện "Đã ẩn" |

## 7. Lưu ý
- Hệ thống chưa có cột "mã định danh" riêng; khóa của khách là `email` nên "tìm theo mã định danh" chính là tìm theo email.
- Mật khẩu của TÀI KHOẢN QUẢN TRỊ ở `/qtv` vẫn hiển thị như cũ (ngoài phạm vi hồ sơ khách hàng); có thể ẩn tương tự nếu cần.
- Ảnh đại diện phục vụ công khai qua `/image/<tên ngẫu nhiên>` giống ảnh sản phẩm hiện có.
- WEBP chỉ kiểm tra được cấu trúc file (JDK không có bộ giải mã WEBP); JPG/PNG được giải mã thử đầy đủ.
