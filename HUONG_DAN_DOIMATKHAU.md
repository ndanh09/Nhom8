# Chức năng Đổi mật khẩu khách hàng (Nguyễn Đức Anh) - đã ghép

**Đã thêm**
- `src/java/NguyenDucAnh/util/PasswordHash.java` - PBKDF2WithHmacSHA256, 210.000 vòng, salt 16 byte; vẫn nhận mật khẩu cũ dạng văn bản thường.
- `src/java/NguyenDucAnh/servlet/DoiMatKhauServlet.java` - `/doimatkhau` (có CSRF, chỉ khách đang đăng nhập).
- `src/java/NguyenDucAnh/modeldao/DoiMatKhauDAO.java` - đổi mật khẩu trong 1 transaction (khóa dòng).
- `web/WEB-INF/view/doimatkhau.jsp` - form đổi mật khẩu.
- `src/java/NguyenDucAnh/khac/PasswordHashSmokeTest.java` - test nhanh mã hóa.
- `migration_doimatkhau.sql` - nới cột `dangky.matkhau` lên NVARCHAR(100) nếu đang hẹp hơn (chạy 1 lần trong SQL Server).

**Đã sửa để khớp**
- `dangnhap.java`: khách đăng nhập bằng `PasswordHash.matches(...)` (nhận cả PBKDF2 lẫn mật khẩu cũ). Admin / nhân viên giữ nguyên.
- `dangnhapdao.login(...)`: so khớp qua `PasswordHash`.
- `PasswordResetDAO.updatePassword(...)`: đặt lại mật khẩu qua OTP của CUSTOMER lưu bằng `PasswordHash.hash()`.
- `trangcanhan.jsp`: thêm nút **Đổi mật khẩu**.
- `lodi-hoso.css`: style nút Hiện/Ẩn mật khẩu.

**Lưu ý:** chạy `migration_doimatkhau.sql` trước khi cho khách đổi mật khẩu (chuỗi PBKDF2 dài khoảng 80 ký tự).
