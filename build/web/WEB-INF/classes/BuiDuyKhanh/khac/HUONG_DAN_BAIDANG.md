# Chức năng: Quản lý bài đăng giới thiệu sản phẩm (ADMIN)

Mỗi bài đăng admin tự chọn **hiện ở đâu** (chọn nhiều nơi hoặc không chọn nơi nào đều được) và **đăng hay chưa**:

| Tùy chọn | Kết quả |
|---|---|
| Hiện ở trang chủ | Khối "Bài viết giới thiệu" ở cuối trang chủ |
| Hiện ở trang sản phẩm | Khối "Bài viết giới thiệu" ở cuối trang Sản phẩm |
| Gắn vào sản phẩm (chọn 1 hoặc nhiều) | Khối "Bài viết về sản phẩm này" ở trang chi tiết của sản phẩm đó (mọi size) |
| Không chọn nơi nào | Bài vẫn đọc được ở trang **Bài viết** `/baidang` và qua link `/baidang?id=...` |
| Bỏ tick "Đăng bài ngay" | Lưu **nháp**: khách không thấy (admin vẫn bấm "Xem" để xem trước) |

Ảnh bìa **không bắt buộc**. Trang chủ / trang sản phẩm hiện tối đa 6 bài (theo Thứ tự rồi bài mới nhất).
Nơi nào không có bài nào thì khối tự ẩn, không hiện khung trống.

## 1. Chạy SQL (database `datn`)
Chạy 1 lần file **`migration_baidang.sql`** (cùng thư mục với `migration_banner.sql`; chạy lại nhiều lần vẫn an toàn). Tạo 2 bảng:
- `baidang` (tiêu đề, tóm tắt, nội dung, ảnh, đăng/nháp, hiện ở trang chủ, hiện ở trang sản phẩm, thứ tự, ngày tạo/cập nhật)
- `baidang_sanpham` (bài ↔ tên sản phẩm; xóa bài thì tự xóa các dòng gắn)

Chưa chạy SQL thì các trang cũ (trang chủ, sản phẩm, chi tiết) **vẫn chạy bình thường**, chỉ là chưa có bài nào; thêm bài sẽ báo lỗi nhắc chạy migration.

## 2. Cách dùng
- Đăng nhập **ADMIN** → menu trái **"Quản lý bài đăng"** (`/quanlybaidang`).
- Điền tiêu đề + nội dung, tick nơi muốn hiện, chọn sản phẩm muốn gắn (có ô tìm theo tên), bấm **Thêm bài đăng**.
- Trong danh sách: **Xem** (xem như khách) · **Sửa** · **Gỡ về nháp / Đăng bài** · **Xóa**. Có tab lọc: Tất cả / Trang chủ / Trang sản phẩm / Gắn sản phẩm / Nháp.
- Nếu lưu bị lỗi (vd ảnh sai định dạng) form giữ nguyên chữ đã gõ, không phải viết lại bài.
- Nội dung là văn bản thường, xuống dòng thế nào khách thấy y như vậy (không chạy HTML/script nên an toàn).

## 3. File mới
- `migration_baidang.sql` (+ bản sao trong `src/java/BuiDuyKhanh/khac/`)
- `src/java/BuiDuyKhanh/model/BaiDang.java`
- `src/java/BuiDuyKhanh/modeldao/BaiDangDAO.java`
- `src/java/BuiDuyKhanh/servlet/QuanLyBaiDangServlet.java` (`/quanlybaidang`, chỉ ADMIN, giống Quản lý banner)
- `src/java/BuiDuyKhanh/servlet/BaiDangServlet.java` (`/baidang`, khách xem không cần đăng nhập)
- `web/view/quanlybaidang.jsp`, `web/view/baidang.jsp`, `web/view/_baidang_khoi.jsp` (bản sao trong `src/java/BuiDuyKhanh/view/`)
- `web/css/lodi-baidang.css` (bản sao trong `src/java/BuiDuyKhanh/css/`)

## 4. File sửa (chỉ chèn thêm, không đổi logic cũ)
- `web/view/_admin_sidebar.jsp`: thêm mục menu "Quản lý bài đăng" (và `baocaodonhangdoibong.jsp` có menu viết cứng riêng nên thêm 1 dòng tương tự)
- `web/view/trangchu.jsp`, `nguoidung.jsp`, `chitietsanpham.jsp`: thêm 1 thẻ `<link>` CSS + 1 khối include `_baidang_khoi.jsp` (cùng bản sao trong `src/java/NguyenDucAnh/view/`)
- `AdminGuard.java`: chỉ sửa dòng chú thích

## 5. Lưu ý
- Bài gắn theo **tên sản phẩm** (mỗi size là 1 dòng trong bảng `nguoidung`), nên 1 bài hiện ở mọi size của sản phẩm đó. Phụ kiện không có trong danh sách gắn vì có trang chi tiết riêng.
- Nếu đổi tên sản phẩm thì bài gắn theo tên cũ sẽ không còn khớp; mở bài ra tick lại sản phẩm.
- Nhớ **Clean and Build** lại project trong NetBeans để nhận class mới.
