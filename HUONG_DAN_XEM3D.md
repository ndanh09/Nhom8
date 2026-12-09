# Chức năng: Xem trước thiết kế áo trên mô hình 3D

Xem áo 3D (có tên + số in, đúng **phông chữ** và **màu in** của kiểu in) cho **khách** ở 3 nơi và cho **người bán / admin** ở 2 nơi:

| Trang | Nút | Ghi chú |
|---|---|---|
| **Giỏ hàng** (`/giohangservlet`) – khung "In tên & số lên áo" | **Xem áo 3D** (dưới ô xem trước) | Đọc đúng kiểu in / tên / số đang chọn; trong khung 3D bấm đổi qua lại các **kiểu in** để so sánh. Chưa nhập tên/số thì hiện mẫu minh họa |
| **Đơn hàng** (`/trangthaiservlet`), hóa đơn, đổi trả, theo dõi vận chuyển… | **Xem áo 3D** trong ô "IN THEO YÊU CẦU" | Hiện đúng tên, số, phông, màu đã lưu lúc đặt |
| **Mẫu in áo** (`/thietkeaoservlet`) | **Xem trước 3D** trên mỗi mẫu | Hiện CLB, mùa, tên cầu thủ, số áo |
| **Người bán – In áo theo yêu cầu** (`/quanlyinan`) | **Xem áo 3D** dưới ô mẫu in của mỗi dòng | Xem đúng tên, số, phông, màu khách đặt trước khi đưa vào in |
| **Người bán – Quản lý thiết kế in áo** (`/quanlythietkeservlet`) | **Xem 3D** dưới tên mỗi thiết kế | Xem thử mẫu CLB / cầu thủ / số trước khi mở bán |

| Thao tác trong khung 3D | Cách dùng |
|---|---|
| Xoay | Kéo chuột / kéo ngón tay; tick "Tự động xoay" |
| Phóng to / thu nhỏ | Cuộn chuột, chụm 2 ngón, hoặc nút **+ / −** |
| Đổi góc nhìn | Trước · Sau · Trái · Phải · Nghiêng · Đặt lại |
| Đổi kiểu in | Dãy nút "Kiểu in" (chỉ hiện khi mở từ giỏ hàng) |
| Đổi màu áo (xem thử) | 5 ô màu |
| Đóng | Nút ×, phím Esc, hoặc bấm ra ngoài khung |

## Không cần chạy SQL
Chỉ hiển thị lại dữ liệu đã có (tên in, số in, kiểu in, font, màu); không thêm bảng / cột / servlet / DAO.

## File mới (Bùi Duy Khánh)
- `web/js/lodi-xem3d.js` (bản sao `src/java/BuiDuyKhanh/js/`): tự nạp CSS + Three.js, tự dựng khung 3D, xử lý xoay / zoom / góc nhìn / kiểu in
- `web/css/lodi-xem3d.css` (bản sao `src/java/BuiDuyKhanh/css/`)

## File sửa (chỉ chèn thêm, không đổi logic cũ)
- `web/view/_inan_dong.jspf` (bản sao `src/java/LuongDucAnh/view/`): thêm nút **Xem áo 3D** + nạp CSS/JS 1 lần. File này đã được include sẵn ở giỏ hàng, đơn hàng, hóa đơn, chi tiết hóa đơn, đổi trả, quản lý đổi trả, quản lý vận chuyển, cập nhật trạng thái nên các trang đó tự có nút
- `web/view/giohang.jsp` (bản sao `src/java/NguyenXuanLoc/view/`): thêm nút **Xem áo 3D** trong form chọn kiểu in + `<link>` CSS + `<script>` JS
- `web/view/quanlyinan.jsp` (bản sao `src/java/LuongDucAnh/view/`) và `web/view/quanlythietke.jsp` (bản sao `src/java/NguyenXuanLoc/view/`): mỗi file thêm `<link>` CSS, nút xem 3D, `<script>` JS
- `web/view/thietkeclb.jsp` (bản sao `src/java/NguyenXuanLoc/view/`): thêm `<link>` CSS, nút "Xem trước 3D" trên mỗi mẫu, `<script>` JS

## Lưu ý
- Three.js (r128) nạp từ CDN `cdnjs.cloudflare.com` nên máy chạy cần có Internet. Muốn chạy offline: tải `three.min.js` về `web/js/`, rồi trong `lodi-xem3d.js` sửa hằng `CDN` thành `'js/three.min.js'` tính từ `BASE` (ví dụ `BASE + 'js/three.min.js'`).
- Áo 3D là mô hình đơn giản vẽ bằng code (thân + 2 tay), không dùng file `.glb`.
- Nhớ **Clean and Build** lại project trong NetBeans và Ctrl+F5 để trình duyệt nạp JS/CSS mới.
