# Chức năng So sánh sản phẩm (NguyenDucAnh)

Cài: chép đè gói này vào thư mục gốc project `Nhom8` (giữ nguyên cấu trúc), Clean and Build, chạy lại Tomcat.
**Không cần chạy SQL** - danh sách so sánh chỉ lưu trong Session, dữ liệu sản phẩm/tồn kho lấy từ bảng `nguoidung` có sẵn.

| Việc | Địa chỉ |
|---|---|
| Trang so sánh | `/sosanh` |
| Thêm (POST) | `/sosanh` `action=them&ma=<mã gốc hoặc mã size>` (thêm `&ajax=1` để nhận JSON) |
| Xóa (POST) | `action=xoa&ma=...` |
| Thay thế (POST) | `action=thaythe&cu=...&moi=...` |

Nút **"⇄ So sánh"** có ở thẻ sản phẩm (trang Sản phẩm) và trang Chi tiết; thanh nổi "Đang so sánh n/2" dẫn tới `/sosanh`.

## Quy tắc đã làm
- Cả khách đăng nhập và khách vãng lai dùng được (Session). Tối đa 2 sản phẩm; chặn thêm trùng; xóa từng sản phẩm; thay thế.
- Không cho thêm sản phẩm **ngừng bán**; sản phẩm **hết hàng** vẫn so sánh được.
- Sản phẩm đã bị xóa khỏi DB tự bị loại khỏi danh sách và có thông báo.
- Trạng thái tách khỏi tồn kho: "Hết hàng" chỉ khi **mọi size đang kinh doanh đều có tồn = 0**; "Ngừng bán" khi mọi size ngừng bán. 1 size hết không làm cả sản phẩm hết hàng.
- Size hiển thị dạng chip, kèm tồn kho; size hết vẫn hiện số 0 (viền đứt), size ngừng bán gạch ngang.
- Làm nổi bật giá thấp hơn / tồn kho nhiều hơn. Có thể thêm vào giỏ ngay trên trang so sánh (chọn size còn hàng trước).
- Responsive: dưới 760px chuyển thành bố cục dọc.

## File mới
`model/SoSanhSanPham.java`, `modeldao/SoSanhDAO.java`, `servlet/SoSanhServlet.java`, `view/sosanh.jsp`, `view/_sosanh_bar.jsp`, `css/sosanh.css`, `js/sosanh.js` (trong `src/java/NguyenDucAnh/...`, JSP/CSS/JS cũng được chép sang `web/`).

## File sửa
`nguoidung.jsp` và `chitietsanpham.jsp` (cả bản `web/view` và `src/java/NguyenDucAnh/view`): thêm nút So sánh, link CSS, include thanh nổi.
