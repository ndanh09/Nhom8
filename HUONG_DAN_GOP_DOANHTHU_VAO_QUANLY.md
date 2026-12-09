# Gộp vai trò DOANHTHU vào QUANLY

- Đã xóa tài khoản/luồng `doanhthu@lodi.local` (vai trò DOANHTHU) khỏi `AdminGuard`.
- Hai chức năng của luồng cũ nay chạy ở vai trò QUANLY = `locnxth08880@gmail.com` / `admin123`:
  - **Quản lý doanh thu** (`/doanhthuservlet`)
  - **Quản lý trò chuyện** (`/quanlytrochuyen`, gồm cả poll tin mới)
- Menu: chỉ có 1 sidebar chung `web/view/_admin_sidebar.jsp` (mọi trang quản trị đều include) -> hai mục trên nằm cuối nhóm QUANLY, trước "Đăng xuất".
- Sau khi giải nén: **Clean and Build** lại project trong NetBeans để xóa class cũ trong thư mục build.
