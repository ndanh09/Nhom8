# Chức năng: Video giới thiệu sản phẩm (ADMIN - Bùi Duy Khánh)

Admin thêm video giới thiệu sản phẩm bằng **link YouTube** hoặc **tải file video** (mp4 / webm / ogv, tối đa 200MB),
chọn nơi hiện (giống Bài đăng):

| Tùy chọn | Kết quả |
|---|---|
| Hiện ở trang chủ | Khối "Video giới thiệu sản phẩm" ở cuối trang chủ |
| Hiện ở trang sản phẩm | Khối "Video giới thiệu sản phẩm" ở cuối trang Sản phẩm |
| Gắn vào sản phẩm (chọn 1 hoặc nhiều) | Khối "Video về sản phẩm này" ở trang chi tiết sản phẩm đó (mọi size) |
| Không chọn nơi nào | Vẫn xem được ở trang **Video** `/video` và qua `/video?id=...` |
| Bỏ tick "Đăng video ngay" | Lưu **nháp**: khách không thấy (admin vẫn bấm "Xem" để xem trước) |

Trang chủ / trang sản phẩm hiện tối đa 6 video (theo Thứ tự rồi video mới nhất). Nơi nào không có video thì khối tự ẩn.
Ảnh bìa không bắt buộc: video YouTube dùng ảnh thu nhỏ của YouTube, video file không ảnh bìa hiện khung LODI.

## 1. Chạy SQL (database `datn`)
Chạy `migration_video.sql` (đã nằm trong `sql_con_thieu_thietke_nhaphanphoi.sql`, chạy lại vẫn an toàn). Tạo bảng
`videosp` và `videosp_sanpham` (video ↔ tên sản phẩm; xóa video thì tự xóa dòng gắn).
Chưa chạy SQL thì các trang cũ vẫn chạy bình thường, chỉ là chưa có video.

## 2. Cách dùng
Đăng nhập **ADMIN** → menu trái **"Video giới thiệu"** (`/quanlyvideo`) → điền tiêu đề, chọn nguồn (dán link YouTube hoặc chọn file),
tick nơi hiện, chọn sản phẩm muốn gắn → **Thêm video**. Trong danh sách: Xem · Sửa · Gỡ về nháp / Đăng video · Xóa.

## 3. File mới (thư mục BuiDuyKhanh)
- model/VideoGioiThieu.java · modeldao/VideoGioiThieuDAO.java · util/VideoStorage.java
- servlet/QuanLyVideoServlet.java (/quanlyvideo) · servlet/VideoServlet.java (/video) · servlet/VideoFileServlet.java (/videofile/*, phát file có hỗ trợ tua)
- view/quanlyvideo.jsp · view/video.jsp · view/_video_khoi.jsp · css/lodi-video.css · khac/migration_video.sql
- Sửa nhẹ: `_admin_sidebar.jsp` (menu), `baocaodonhangdoibong.jsp` (menu viết cứng), `trangchu.jsp`, `nguoidung.jsp`, `chitietsanpham.jsp` (nối khối video), `AdminGuard.java` (chú thích)

## 4. Lưu ý
- File video lưu ở `catalina.base/lodi_uploads/video` (ngoài thư mục webapp nên không mất khi Clean & Build), giống ảnh.
- Chỉ nhận link YouTube hợp lệ (ID 11 ký tự); file chỉ phát khi video đã đăng (admin xem được cả nháp).
- Video file nặng: nên dùng mp4 (H.264) đã nén. Muốn nhẹ cho server thì dùng link YouTube.
- Nhớ **Clean and Build** lại project trong NetBeans.
