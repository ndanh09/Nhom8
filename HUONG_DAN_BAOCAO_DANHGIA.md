# Quản lý báo cáo đánh giá không phù hợp

Khách báo cáo đánh giá → Admin xử lý → cảnh cáo → đánh giá vi phạm hiện đỏ → đủ 3 lần thì khóa tài khoản.

## 1. Cài đặt (làm theo thứ tự)

1. **Chạy SQL**: mở SSMS, chọn database `datn`, chạy `migration_baocao_danhgia.sql`
   (hoặc chạy PHẦN 21 ở cuối `datn_final_gop.sql` – nội dung giống hệt). Chạy lại nhiều lần vẫn an toàn.
   Cuối file có 5 dòng kiểm tra, cột `da_co` phải bằng 1 hết.
2. Clean & Build project trong NetBeans, chạy lại Tomcat.
3. (Tùy chọn) Email cảnh cáo / khóa dùng cùng biến môi trường với OTP: `GMAIL_SMTP_USERNAME`, `GMAIL_SMTP_APP_PASSWORD`.
   Chưa cấu hình thì chỉ không gửi email, thông báo trong website vẫn có.

Chưa chạy SQL thì các chức năng cũ (trang sản phẩm, Top yêu thích, đăng nhập…) vẫn chạy bình thường;
các trang admin mới hiện cảnh báo "Database chưa được cập nhật".

## 2. Luồng sử dụng

| Bước | Ai | Ở đâu |
|---|---|---|
| Báo cáo đánh giá + chọn lý do | Khách đã đăng nhập | Trang chi tiết sản phẩm → mục Đánh giá → nút **Báo cáo đánh giá không phù hợp** |
| Xem danh sách, tìm kiếm, lọc trạng thái / lý do | ADMIN | Menu **Báo cáo đánh giá** (`/quanlybaocaodanhgia`) |
| Xem chi tiết đánh giá + tài khoản người viết + lịch sử vi phạm | ADMIN | Nút **Xem chi tiết** |
| **Xác nhận vi phạm** hoặc **Từ chối** | ADMIN | Trang chi tiết báo cáo |
| Xem thông báo cảnh cáo / khóa | Khách | Chuông 🔔 trên thanh menu, trang `/thongbao` |
| Xem cảnh cáo, trạng thái khóa, lịch sử, **mở khóa** | ADMIN | Menu **Tài khoản vi phạm** (`/quanlycanhcao`) |

Khi **xác nhận vi phạm** (một giao dịch duy nhất, lỗi bước nào thì hủy cả giao dịch):
1. Khóa dòng báo cáo, chỉ xử lý nếu còn "Chờ xử lý".
2. Lấy đúng tài khoản chủ đánh giá, **đối chiếu email** giữa báo cáo, đánh giá và tài khoản (lệch thì dừng, không cộng).
3. Đánh giá được đánh dấu `vipham = 1`: **vẫn hiển thị**, màu đỏ + nhãn cảnh báo, **không tính vào điểm sao trung bình**
   (trang sản phẩm, Top yêu thích, thống kê admin).
4. Tài khoản +1 cảnh cáo (lần 1/2/3), ghi lịch sử, tạo thông báo trong tài khoản khách.
5. Đủ 3 lần: tự khóa (`dangky.trangthai = 'Đã khóa'`, cơ chế khóa có sẵn nên đăng nhập bị chặn),
   ghi lịch sử, tạo thông báo khóa, gửi email. Phiên đăng nhập đang mở của khách đó bị hủy trong vòng ~15 giây.

## 3. Các quy tắc đã chốt (có thể đổi nếu bạn muốn khác)

- **Không xóa dữ liệu**: đánh giá, đơn hàng, tài khoản không bị xóa; chỉ đổi cờ / thêm dòng lịch sử.
- **Chống trùng**: báo cáo chỉ đi 1 chiều "Chờ xử lý" → "Đã xác nhận vi phạm" / "Đã từ chối"; bấm đúp hoặc 2 admin cùng bấm chỉ 1 người thành công.
  Thêm chốt cuối ở database: chỉ mục UNIQUE trên `lichsu_vipham` (mỗi báo cáo, mỗi đánh giá tối đa 1 lần cảnh cáo).
- **Mỗi khách báo cáo 1 đánh giá 1 lần**; không báo cáo đánh giá của chính mình, đánh giá đã vi phạm hoặc đã ẩn.
- **Nhiều khách báo cáo cùng 1 đánh giá**: xác nhận 1 báo cáo thì các báo cáo còn chờ của đánh giá đó được đóng cùng, **chỉ cộng 1 cảnh cáo**.
- **Đã đủ 3/3**: đánh giá mới bị xác nhận vẫn được đánh dấu vi phạm nhưng không cộng quá 3.
- **Mở khóa** (ở trang Tài khoản vi phạm hoặc trang Quản trị viên cũ): trạng thái về "Đang hoạt động", **số cảnh cáo đặt lại 0**, **lịch sử giữ nguyên**, khách nhận thông báo.
- Chỉ **ADMIN** vào được 4 trang quản trị mới (QUẢN LÝ không vào được); mọi POST có CSRF token.
- Đánh giá vi phạm không xuất hiện trong bộ lọc theo sao (vì không được tính sao), nhưng vẫn hiện ở "Tất cả".

## 4. File mới / file sửa

**Mới** (đặt trong `src/java/NguyenDucAnh/...`, bản JSP/CSS/JS sao ra `web/` như quy ước của project):
- DB: `migration_baocao_danhgia.sql` (+ PHẦN 21 trong `datn_final_gop.sql`)
- Java: `BaoCaoDanhGia`, `LichSuViPham`, `TaiKhoanViPham`, `ThongBaoKhach` (model); `BaoCaoDanhGiaDAO`, `TaiKhoanViPhamDAO`, `ThongBaoDAO` (DAO);
  `BaoCaoDanhGiaServlet`, `QuanLyBaoCaoDanhGiaServlet`, `QuanLyViPhamServlet`, `ThongBaoServlet`, `KhoaTaiKhoanFilter`; `BaoCaoSchema`, `ThongBaoEmail` (util)
- JSP: `quanlybaocaodanhgia`, `chitietbaocaodanhgia`, `quanlycanhcao`, `chitietcanhcao`, `thongbao`
- CSS/JS: `lodi-admin-vipham.css`, `lodi-thongbao.css`, `lodi-thongbao.js`

**Sửa nhỏ, chỉ thêm:**
- `DanhGia`, `ThongKeDanhGia`, `DanhGiaDAO`: thêm cờ vi phạm; thống kê sao loại đánh giá vi phạm; lọc theo sao không liệt kê đánh giá vi phạm.
- `YeuThichDAO`: điểm sao Top yêu thích loại đánh giá vi phạm (`DK_HOP_LE` đổi thành hàm `dkHopLe()`).
- `DanhGiaServlet`: nạp dữ liệu nút Báo cáo ở trang sản phẩm; số cảnh cáo ở "Đánh giá của tôi".
- `dangnhap.java`: tài khoản bị khóa do cảnh cáo hiện lý do rõ ràng (khóa thủ công giữ câu cũ).
- `quantrivien.java`: sau khi mở khóa khách ở trang Quản trị viên cũ, đặt lại số cảnh cáo nếu tài khoản bị khóa vì đủ 3 lần.
- `EmailUtility`: thêm hàm `sendThongBao` (không đổi hàm gửi OTP).
- JSP: `danhGia`, `danhGiaCuaToi`, `_lodi_header` (chuông), `quanLyDanhGia` + `chiTietDanhGia` (nhãn vi phạm), `_admin_sidebar`, `baocaodonhangdoibong`, `nguoiban` (2 mục menu mới), `dangnhap` (thông báo khóa).
- `lodi-danhgia.css`: thêm style cuối file.

## 5. Kịch bản tự kiểm tra trên máy bạn (khoảng 10 phút)

1. Đăng nhập khách **A**, viết 3-4 đánh giá (cần đơn đã giao). Đăng nhập khách **B** → mở trang sản phẩm đó → bấm **Báo cáo** ở từng đánh giá của A (thử chọn "Khác" không nhập mô tả → bị chặn).
2. B báo cáo lại đúng đánh giá cũ → báo "đã báo cáo rồi". A không thấy nút Báo cáo ở đánh giá của chính mình.
3. Admin → **Báo cáo đánh giá**: thấy báo cáo "Chờ xử lý"; thử tìm theo tên, lọc trạng thái, lọc lý do, phân trang.
4. Mở chi tiết → **Xác nhận vi phạm** → A có 1/3 cảnh cáo. Tải lại trang sản phẩm: đánh giá đỏ + nhãn, điểm trung bình không còn tính đánh giá đó.
5. A đăng nhập: chuông có thông báo, trang `/thongbao` hiện "Cảnh cáo lần 1/3".
6. Xác nhận thêm 2 báo cáo khác của A → lần 3: A bị đẩy ra đăng nhập, đăng nhập lại bị chặn với lý do rõ ràng.
7. Admin → **Tài khoản vi phạm**: thấy A "Đã khóa", xem lịch sử, **Mở khóa** → A đăng nhập lại được, cảnh cáo về 0/3, lịch sử còn nguyên.
8. Mở lại báo cáo đã xử lý, bấm nút xử lý lần nữa (hoặc F5 gửi lại form) → báo "đã xử lý", không cộng thêm.
