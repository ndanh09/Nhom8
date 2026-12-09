# KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN

Luồng **Quản lý sản phẩm** (vai trò `QUANLY`) — phần của **Lương Đức Anh**. Trang: `/kiemtrabocuc`
(sidebar *Kiểm tra bố cục & vùng in* + tab cuối thanh tab QLSP + liên kết ở trang *Thiết kế màu áo*).

## 1. Chức năng làm gì

Quản lý sản phẩm mở trang là thấy ngay **thiết kế màu áo của khách** và **dòng đơn đang chờ sản xuất** nào bị lỗi trước khi đem đi in/may:

| Nhóm | Kiểm tra | Mã | Mức |
|---|---|---|---|
| Logo (mặt trước) | Logo ra ngoài mép thân / tay áo | `LOGO_NGOAI_AO` | Lỗi ≥ 5% diện tích logo, cảnh báo nếu ít hơn |
| | Logo đè lên **cổ áo** | `LOGO_DE_CO` | như trên |
| | Logo đè lên **bo tay** (vị trí Tay trái) | `LOGO_DE_BO_TAY` | như trên |
| | Logo đè lên **viền gấu** | `LOGO_DE_VIEN_GAU` | như trên |
| | Logo sát mép vùng in (lề an toàn 0,5 cm) | `LOGO_SAT_MEP` | Cảnh báo |
| | Thiếu file logo trên máy chủ | `LOGO_THIEU_FILE` | Lỗi |
| | Máy chủ không đọc được kích thước ảnh (webp, avif...) | `LOGO_KHONG_DOC_ANH` | Cảnh báo |
| | Logo quá dẹt (tỉ lệ > 3:1) | `LOGO_QUA_DET` | Cảnh báo |
| Bố cục màu | Họa tiết gần trùng màu thân / tay (gần như không thấy) | `HOA_TIET_KHO_THAY` | Cảnh báo |
| In tên / số (lưng) | Tên rộng hơn vùng in lưng 40 cm | `IN_TEN_VUOT_VUNG` | Cảnh báo (thu nhỏ còn ≥ 60%), Lỗi (< 60%) |
| | Số rộng hơn vùng in lưng | `IN_SO_VUOT_VUNG` | như trên |
| | Ký tự không có trong phông chữ in (Kirin, Hán...) | `IN_KY_TU_LA` | Lỗi |
| | Chữ in gần trùng màu thân áo (chỉ áo thiết kế) | `IN_CHU_KHO_DOC` | Lỗi nếu tương phản < 1,5:1; cảnh báo nếu < 3:1 |

* Logo được kiểm tra bằng **khung logo thật sự vẽ trên áo** (vị trí + cỡ + tỉ lệ ảnh thật, đọc từ file logo), so với **vùng in an toàn** của vị trí đó. Hình học áo chép đúng từ `LodiAo.svg()` trong `lodi-thietkemau.js`, nên khớp với bản xem trước khách thấy.
* Độ rộng tên / số đo theo **phông thật của dự án** (`web/fonts`: Inter 700/500, Playfair Display 700) và giãn chữ trong `lodi-inan.css` → khớp hình khách thấy khi đặt in.
* Mỗi mục có **hình áo xem trước**: vùng in xanh nét đứt + khung logo (xanh hợp lệ / vàng cảnh báo / đỏ lỗi). Công tắc *Hiện vùng in trên hình áo* để bật/tắt.
* **Kết quả luôn tính lại từ dữ liệu hiện tại** mỗi lần mở trang (khách sửa thiết kế là cập nhật ngay), không lưu kết quả.

## 2. Xử lý của quản lý sản phẩm (ghi vào bảng `kiemtrabocuc`)

| Nút | Điều kiện | Làm gì |
|---|---|---|
| **Cho phép in** | Mục có lỗi / cảnh báo. Nếu có **lỗi** thì bắt buộc ghi lý do | Ghi nhật ký `xuly = 1`; mục chuyển sang *Đã xử lý* |
| **Từ chối vì lỗi** | Có **lỗi** và còn từ chối được: thiết kế chưa bị từ chối, hoặc dòng đơn áo thiết kế còn **chờ duyệt** | Gọi đúng luồng duyệt có sẵn (`capNhatTrangThai` / `tuChoiDon`): lý do do **server** dựng từ các lỗi + gợi ý sửa (+ ghi chú của QLSP); khách thấy ở trang Thiết kế màu áo; đơn tự hủy + hoàn kho như từ chối ở trang cũ |
| **Hoàn tác xác nhận** | Mục đang ở *Đã xác nhận cho phép* | Ghi thêm 1 dòng `xuly = 0` → quay về chưa xử lý |

* Server **kiểm tra lại nguồn ngay lúc bấm** (không tin kết quả hiển thị), có CSRF token.
* Nhật ký gắn với **dấu vân tay (SHA-256) nội dung** thiết kế / dòng đơn: khách sửa thiết kế sau khi đã xử lý thì xử lý cũ **hết hiệu lực** và mục hiện *"Đã đổi sau khi xử lý - cần xem lại"*.
* Dòng đơn đã được duyệt rồi không từ chối ở đây được; trang hiện gợi ý sang *Cập nhật trạng thái đơn hàng*.
* Chưa chạy SQL (chưa có bảng `kiemtrabocuc`) thì **xem kết quả vẫn dùng được**, chỉ chưa ghi được xử lý (trang có cảnh báo).

## 3. Cài đặt

1. Chạy **`migration_kiemtra_bocuc.sql`** (hoặc `datn_final_gop.sql` bản mới — đã có **PHẦN 22** giống hệt). Idempotent, chạy lại không sao. Bước *17.5 Kiểm tra cuối* của file tổng cũng kiểm tra bảng này.
2. Build / deploy lại project (có thêm 6 file Java mới, xem mục 5).
3. Đăng nhập tài khoản `QUANLY` → sidebar **Kiểm tra bố cục & vùng in**.

## 4. Muốn đổi quy ước vùng in thì sửa ở đâu

Mọi hằng số nằm đầu file `util/KiemTraBoCuc.java`:

| Hằng số | Mặc định | Ý nghĩa |
|---|---|---|
| `DON_VI_CM` | 0,2 | 1 đơn vị bản vẽ áo = bao nhiêu cm (chỉ dùng để đổi lề an toàn ra cm) |
| `LE_AN_TOAN` | 2,5 | Lề an toàn quanh mép áo / cổ / bo tay / viền gấu (= 0,5 cm) |
| `NGUONG_LOI` / `NGUONG_CANH_BAO` / `NGUONG_SAT_MEP` | 5% / 0,5% / 5% | Tỉ lệ diện tích logo lệch vùng in để tính là lỗi / cảnh báo |
| `LUNG_RONG_CM`, `TEN_CAO_CM`, `SO_CAO_CM` | 40, 5, 20 | Vùng in lưng: rộng 40 cm; chiều cao chữ hoa chuẩn của tên 5 cm, của số 20 cm |
| `THU_NHO_TOI_THIEU` | 0,6 | Xưởng được thu nhỏ chữ tối đa tới 60%; nhỏ hơn là lỗi |
| `TUONG_PHAN_LOI` / `TUONG_PHAN_CANH_BAO` | 1,5 / 3 | Tương phản (WCAG) chữ in so với thân áo |

Thêm vị trí logo mới ở `lodi-thietkemau.js` thì cũng phải thêm vị trí đó trong `KiemTraBoCuc.java` (map `VI_TRI` và vùng in).

## 5. Danh sách file

**Mới** (6 Java, 1 JSP, 1 CSS, 1 JS, 1 SQL, 1 tài liệu)
* `model/LoiBoCuc.java`, `model/KetQuaKiemTra.java`
* `util/KiemTraBoCuc.java` (toàn bộ phần tính toán), `util/PhongChuIn.java` (độ rộng chữ theo phông thật)
* `modeldao/KiemTraBoCucDAO.java`, `servlet/KiemTraBoCucServlet.java` (`/kiemtrabocuc`)
* `view/kiemtrabocuc.jsp`, `css/lodi-kiemtra-bocuc.css`, `js/lodi-kiemtra-bocuc.js`
* `migration_kiemtra_bocuc.sql`, `HUONG_DAN_KIEMTRA_BOCUC.md`

**Sửa** (file dùng chung, chỉ thêm dòng)
* `web/view/_admin_sidebar.jsp` — thêm mục sidebar
* `web/view/_sp_tabs.jsp` — thêm tab *Kiểm tra bố cục & vùng in*
* `quanlythietkemauao.jsp` (cả bản `web/view` và `src/java/LuongDucAnh/view`) — thêm 1 câu liên kết + `id="thietke"` để nhảy tới danh sách thiết kế
* `datn_final_gop.sql` — thêm PHẦN 22, dòng mô tả số 12 ở đầu file, thêm `kiemtrabocuc` vào bước kiểm tra cuối

## 6. Test nhanh

| # | Thao tác | Kết quả mong đợi |
|---|---|---|
| 1 | Thiết kế logo **Tay trái** cỡ M/L | Lỗi `LOGO_DE_BO_TAY` (đè bo tay), khung đỏ trên hình |
| 2 | Thiết kế logo **Ngực** cỡ L, logo vuông | Lỗi `LOGO_DE_CO` (đè cổ áo ~7%) |
| 3 | Thiết kế logo **Giữa ngực** cỡ M | Hợp lệ |
| 4 | Đơn in tên 12 ký tự (vd `TRAN VAN BAO`) | Cảnh báo `IN_TEN_VUOT_VUNG`, ghi % thu nhỏ |
| 5 | Đơn in tên `ЖЖЖ` | Lỗi `IN_KY_TU_LA` |
| 6 | Áo thiết kế thân trắng, chữ in trắng | Lỗi `IN_CHU_KHO_DOC` |
| 7 | Xóa file logo trong thư mục upload | Lỗi `LOGO_THIEU_FILE` |
| 8 | Bấm **Cho phép in** với mục có lỗi, bỏ trống lý do | Báo lỗi cần ghi lý do |
| 9 | **Cho phép in** có lý do → **Hoàn tác** | Mục sang *Đã xử lý*, rồi quay về *Chưa xử lý*; nhật ký có 2 dòng |
| 10 | **Từ chối vì lỗi** thiết kế | Thiết kế sang *Từ chối*, khách thấy lý do; nhật ký `xuly = 2` |
| 11 | Khách sửa thiết kế đã được *Cho phép in* | Mục hiện *"Đã đổi sau khi xử lý - cần xem lại"* |
| 12 | Gửi POST không có CSRF token / đăng nhập vai trò khác | Bị từ chối / chuyển về đăng nhập |

## 7. Lưu ý

* Mỗi nguồn kiểm tra tối đa **500 mục mới nhất** (thiết kế; dòng đơn đang chờ sản xuất).
* Dòng đơn được tính là *đang chờ sản xuất* khi `tinhtrang` là 0 hoặc 1, chưa bị từ chối, và có áo thiết kế hoặc có tên/số in chưa in xong.
* Với bản vẽ áo hiện tại, vị trí **Tay trái** nằm chồng lên bo tay (vùng trắng ở mép tay) nên mọi logo ở vị trí này đều báo `LOGO_DE_BO_TAY`; đó là kết quả đúng với hình khách đang thấy, không phải lỗi của chức năng kiểm tra.
