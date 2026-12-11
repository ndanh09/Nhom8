# Thiết kế màu sắc áo (chọn màu các bộ phận áo) - Lương Đức Anh

## Chức năng
**Khách hàng** - menu **"Thiết kế màu áo"** (`/thietkemauao`):
- Chọn màu cho **thân, tay, cổ, bo tay, viền** (gấu áo + đường may vai) và **họa tiết** (sọc dọc / sọc ngang / chấm bi / sọc chéo / caro + màu họa tiết).
- Mỗi bộ phận có ô chọn màu **và ô nhập mã HEX** (`#RRGGBB`; gõ `c8102e` hoặc `#abc` sẽ tự chuẩn hóa thành `#C8102E` / `#AABBCC`).
- Bấm trực tiếp vào áo để chọn bộ phận; bảng màu nhanh; 6 bộ phối sẵn.
- **Logo**: tải ảnh (png/jpg/gif/webp/bmp/avif, tối đa 2MB), chọn vị trí (ngực trái / ngực phải / giữa ngực / tay trái) và cỡ (nhỏ / vừa / lớn).
- Xem trước trực tiếp. **Đăng nhập** mới lưu được (tối đa 20 thiết kế / khách); xem lại, **sửa**, **xóa** ở mục "Thiết kế của tôi". Sửa lại thì trạng thái quay về "Mới".

**Quản trị viên (ADMIN)** - menu **"Thiết kế màu áo"** (`/quanlythietkemauao`):
- Xem mọi thiết kế khách đã lưu: hình áo (bấm để xem lớn), mã HEX từng bộ phận, logo, ghi chú khách.
- Lọc theo trạng thái / tìm theo mã, tên, khách, mã HEX.
- Đặt trạng thái **Mới / Đã duyệt / Từ chối** + phản hồi cho khách (từ chối bắt buộc ghi lý do).

## Cách chạy
1. Chạy **`migration_thietkemau.sql`** (thư mục gốc) trên database `datn` - tạo bảng `thietkemauao`.
   (Nếu tạo lại DB từ `datn_final_gop.sql` bản mới thì đã có sẵn ở PHẦN 17.)
2. Clean and Build trong NetBeans, chạy lại web.
3. Khách: vào menu **Thiết kế màu áo**. Admin: đăng nhập ADMIN -> **Thiết kế màu áo** ở menu trái.

## Bảo mật / quy tắc (làm ở server)
- Mọi màu phải khớp `#RRGGBB` (kiểm tra cả ở JS, server, và CHECK constraint trong SQL).
- Kiểu họa tiết / vị trí / cỡ logo chỉ nhận các khóa có sẵn; logo lưu bằng `ImageStorage` (chặn path traversal, không nhận svg).
- Khách chỉ xem / sửa / xóa thiết kế của chính mình (mọi câu lệnh đều kèm `makhachhang`). Có CSRF token ở các form POST.

## Danh sách file
Xem phần "File mới / File sửa" trong câu trả lời bàn giao. File mới nằm ở `src/java/LuongDucAnh/...` và bản sao ở `web/...`
(đúng quy ước của nhóm: NetBeans build từ thư mục `web/`).

## Mua áo thiết kế (MỚI)
Khách đăng nhập -> `/thietkemauao` -> mục **Thiết kế của tôi** -> mỗi thiết kế có khối **Mua**: chọn size + số lượng ->
**Mua ngay**: chỉ mua đúng số áo vừa chọn và đi thẳng sang bước nhập thông tin đơn / thanh toán (không qua giỏ hàng, không cộng dồn vào hàng đã có trong giỏ). Thành tiền = đơn giá x số lượng.

- **Giá 1 áo** = giá áo nền theo size (`TKMAU-S/M/L/XL`, mặc định 250.000đ) + phí thiết kế `PHI_THIET_KE` (50.000đ) + phí logo `PHI_LOGO` (30.000đ, chỉ khi có logo).
  Đổi phí ở hằng số đầu `ThietKeMauAoDAO`; đổi giá áo nền / nhập thêm kho ở trang Quản lý sản phẩm (hàng "Áo thiết kế riêng").
- Thiết kế đang **Mới** hoặc **Đã duyệt** thì mua được; **Từ chối** thì không (nút Mua đổi thành thông báo). Bị từ chối sau khi đã vào giỏ -> chặn lúc đặt hàng.
- Màu / logo được **chụp lại** (cột `motamau`) lúc bỏ vào giỏ và lúc tạo đơn nên khách sửa / xóa thiết kế sau đó không làm đổi đơn đã đặt.
- Giỏ hàng, Đơn hàng, Hóa đơn, Chi tiết hóa đơn, Cập nhật trạng thái (admin) hiện khung **ÁO THIẾT KẾ MÀU RIÊNG**: hình áo thu nhỏ, mã HEX từng bộ phận, họa tiết, logo.
  Khung này nằm trong `_thietkemau_dong.jspf`, được `_inan_dong.jspf` include nên các trang trên không phải sửa.
- Áo nền không hiện ở trang bán hàng (`nguoidungdao.sp()` loại danh mục "Áo thiết kế riêng"), không tham gia Flash Sale.
- Áo thiết kế vẫn in được tên / số như áo thường (phí in cộng thêm, độc lập với phí thiết kế).

### Chạy
1. Chạy `migration_thietkemau.sql` (nếu chưa), rồi **`migration_thietkemau_muahang.sql`** (thư mục gốc). Hoặc dựng lại DB từ `datn_final_gop.sql` bản mới (đã có PHẦN 19).
2. Clean and Build, chạy lại web.

### File mới / sửa
Mới: `model/MauAoChup.java`, `view/_thietkemau_dong.jspf`, `khac/migration_thietkemau_muahang.sql`.
Sửa (LuongDucAnh): `ThietKeMauAoDAO` (themVaoGio, layAoNen, kiemTraTruocKhiDat), `ThietKeMauAoServlet` (action muangay), `thietkemauao.jsp`,
`lodi-thietkemau.js` / `.css`, `InAnDAO` (COT_IN + docIn đọc thêm cột màu), `FlashSaleDAO` (giá giỏ + phí thiết kế, loại áo nền khỏi Flash Sale), `_inan_dong.jspf`.
Sửa nhỏ ngoài phần Lương Đức Anh (bắt buộc để nối vào giỏ / đơn): `GioHang`, `GioHangDAO` (đọc giỏ + ghi dòng đơn), `DonHangServlet` (1 lệnh kiểm tra),
`TrangThai` (3 trường), `nguoidungdao.sp()` (ẩn áo nền).

## Duyệt đơn áo thiết kế (MỚI): QLSP duyệt rồi mới đẩy sang Cập nhật trạng thái đơn hàng
Luồng thống nhất:
1. Khách đặt mua áo thiết kế -> dòng đơn có `trangthaimau = 0` (**chờ QLSP duyệt**). Khách thấy "Chờ quản trị viên duyệt thiết kế" ở Đơn hàng / Hóa đơn.
   Đơn này **chưa hiện** ở trang *Cập nhật trạng thái đơn hàng* và *In áo theo yêu cầu*, và bị chặn nếu gửi request trực tiếp.
2. QLSP vào **Thiết kế màu áo** -> mục **Đơn đặt mua áo thiết kế** (tab Chờ duyệt / Đã duyệt / Đã từ chối / Tất cả):
   - **Duyệt**: `trangthaimau = 1` -> đơn hiện ở *Cập nhật trạng thái đơn hàng* (Chờ xác nhận) để xử lý tiếp (in, duyệt giao, vận chuyển...). Thiết kế gốc đang "Mới" tự thành "Đã duyệt".
   - **Từ chối** (bắt buộc ghi lý do): `trangthaimau = 2`, đơn tự **Hủy**, hoàn kho + điểm thưởng + mã giảm giá như mọi đường hủy khác; khách thấy lý do.
3. Khách tự hủy đơn khi đang chờ duyệt thì đơn biến khỏi tab "Chờ duyệt".

Chạy: `migration_thietkemau_duyetdon.sql` (sau migration_thietkemau_muahang.sql) hoặc dựng lại DB từ `datn_final_gop.sql` (có PHẦN 20). Đơn áo thiết kế cũ đang "Chờ xác nhận" được chuyển thành chờ duyệt, các đơn còn lại coi như đã duyệt.

File: mới `khac/migration_thietkemau_duyetdon.sql`. Sửa (LuongDucAnh): `ThietKeMauAoDAO` (layDonMau, demDonChoDuyet, duyetDon, tuChoiDon, chuaDuocDuyetMau),
`QuanLyThietKeMauAoServlet` (duyetdon / tuchoidon), `quanlythietkemauao.jsp`, `_thietkemau_dong.jspf`, `InAnDAO` (đọc cột duyệt + ẩn khỏi hàng đợi in).
Sửa nhỏ ngoài: `CapNhatTrangThaiDAO` (lọc danh sách + chặn), `CapNhatTrangThaiServlet` (báo lỗi), `GioHangDAO.taoDonHang` (đặt trangthaimau = 0), `TrangThai`, `GioHang`.


## Cập nhật mới (thống kê tự nhảy + size XXL/XXXL)
- **Thẻ thống kê trang QLSP** (Đơn mua chờ duyệt / Mới / Đã duyệt / Từ chối) tự cập nhật mỗi 5 giây (endpoint `GET /quanlythietkemauao?action=thongke`),
  số nào đổi thì "nảy" lên. Thẻ Đã duyệt có thêm "Đơn đã duyệt", thẻ Từ chối có thêm "Đơn bị từ chối: N lần" (`ThietKeMauAoDAO.thongKeDon()`).
- **Từ chối đơn** (`tuChoiDon`) cũng chuyển thiết kế gốc sang "Từ chối" kèm lý do, nên thẻ Mới / Từ chối nhảy đúng; khách thấy lý do ở trang thiết kế.
- **Size XXL, XXXL**: thêm áo nền `TKMAU-XXL`, `TKMAU-XXXL` (migration_thietkemau_size.sql, hoặc chạy `thietkemau_TONG.sql`). Giá / tồn kho đổi ở trang Quản lý sản phẩm.
- **Chỉ thiết kế đã được QLSP "Đã duyệt" mới bấm Mua ngay được**: "Mới" hiện "chờ cửa hàng duyệt", "Từ chối" khóa nút Mua ngay và hiện lý do. Server cũng chặn (themVaoGio + kiemTraTruocKhiDat), không chỉ ẩn nút.
  QLSP từ chối thiết kế bắt buộc ghi lý do (kiểm tra cả trình duyệt lẫn server); khách xem lý do ở thẻ thiết kế. Khách sửa lại thiết kế thì về "Mới" để QLSP duyệt lại.
- **Áo thiết kế riêng không thêm vào giỏ**: chỉ có Mua ngay; `themVaoGio` từ chối mọi lời gọi `muaNgay = false`.
- **Đơn hàng của khách**: dòng áo thiết kế riêng không còn nút "Đánh giá" / "Viết đánh giá" (sửa `donhang.jsp`, dùng `order.coMau`). Áo thường vẫn như cũ.
