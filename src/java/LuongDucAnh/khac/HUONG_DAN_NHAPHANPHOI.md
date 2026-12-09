# Quản lý nhà phân phối áo (Nike, Adidas, Puma...)

Luồng **Quản lý sản phẩm** (vai trò `QUANLY`) - phần của Lương Đức Anh.
Trang: `/quanlynhaphanphoi` - có ở **sidebar** ("Nhà phân phối") và ở **thanh tab** cạnh tab "Nhập hàng".

## 1. Chạy SQL
- Đã gộp vào `datn_final_gop.sql` ở **PHẦN 21** (chạy file tổng như bình thường), hoặc
- chạy riêng `migration_nhaphanphoi.sql` trên database đang có (chạy nhiều lần vẫn an toàn, **không mất dữ liệu cũ**).

Script tạo: bảng `nhaphanphoi` (kèm 6 hãng mẫu: Nike, Adidas, Puma, Umbro, New Balance, Kappa, các ô liên hệ để trống),
cột `khohang.manhaphanphoi`, `phieunhap.manhaphanphoi` (khóa ngoại, xóa nhà phân phối thì về NULL) và 2 trigger tự liên kết.

## 2. Chức năng
| Màn hình | Làm được |
|---|---|
| Danh sách | Thẻ thống kê (tổng / hợp tác / tạm ngừng / dòng kho liên kết / tổng tồn / dòng tồn thấp), tìm kiếm, lọc trạng thái, thêm, sửa, tạm ngừng / hợp tác lại, xóa |
| Chi tiết (`?ma=`) | Thông tin liên hệ, thống kê nhập - tồn của hãng, danh sách dòng kho của hãng (gỡ khỏi hãng), gán thêm dòng kho chưa có nhà phân phối, lịch sử 30 phiếu nhập |

Quy tắc: tên nhà phân phối không được trùng (không phân biệt hoa thường); chỉ **xóa** được khi chưa có dòng kho / phiếu nhập nào gắn với hãng
(nếu có thì dùng "Tạm ngừng" để giữ lịch sử).

## 3. Liên kết với Kho hàng
- `khohang.manhaphanphoi` = dòng kho thuộc hãng nào. Cột chữ `khohang.nhacungcap` **vẫn giữ** (= tên nhà phân phối) nên Kho hàng, Nhập hàng,
  Quản lý size, Phụ kiện chạy như cũ.
- **Gõ trùng tên**: ở trang Kho hàng / Nhập hàng, nhập "Nhà cung cấp" trùng tên một nhà phân phối thì dòng kho / phiếu nhập tự liên kết (trigger).
- **Đổi tên** nhà phân phối thì tên nhà cung cấp ở các dòng kho / phiếu nhập đã liên kết đổi theo.
- Trang **Kho hàng**: ô "Nhà cung cấp" có gợi ý các hãng đang hợp tác, cột nhà cung cấp hiện biểu tượng liên kết bấm sang trang chi tiết hãng, thêm nút "Nhà phân phối".
- Trang **Nhập hàng**: gợi ý nhà cung cấp có thêm các hãng đang hợp tác.
- Gán / gỡ dòng kho **không đổi số lượng nhập / tồn**.

## 4. File
**Mới (phần LuongDucAnh)**
- `LuongDucAnh/model/NhaPhanPhoi.java`, `KhoNhaPhanPhoi.java`, `PhieuNhapNhaPhanPhoi.java`
- `LuongDucAnh/modeldao/NhaPhanPhoiDAO.java`
- `LuongDucAnh/servlet/QuanLyNhaPhanPhoiServlet.java` (`/quanlynhaphanphoi`, `AdminGuard.kiemTraQuanLy`, có CSRF)
- `LuongDucAnh/view/quanlynhaphanphoi.jsp` (+ bản chạy thật `web/view/quanlynhaphanphoi.jsp`)
- `LuongDucAnh/css/lodi-nhaphanphoi.css` (+ `web/css/lodi-nhaphanphoi.css`)
- `LuongDucAnh/khac/migration_nhaphanphoi.sql` (+ bản ở thư mục gốc dự án)

**Sửa nhỏ để liên kết (file dùng chung / luồng khác)**
- `web/view/_admin_sidebar.jsp` - thêm mục "Nhà phân phối" (chỉ QUANLY)
- `web/view/_sp_tabs.jsp` - thêm tab "Nhà phân phối"
- Kho hàng: `NguyenDucAnh/model/quanlykhohang.java` (thêm `manhaphanphoi`), `modeldao/quanlykhohangdao.java` (đọc cột, bỏ qua nếu DB chưa có),
  `servlet/quanlykhohangservlet.java` (nạp gợi ý), `view/quanlykhohang.jsp` + `web/view/quanlykhohang.jsp`
- `HoangThanhSon/servlet/QuanLyNhapHangServlet.java` - gộp tên nhà phân phối vào gợi ý nhà cung cấp

## 5. Kiểm tra nhanh
1. Đăng nhập `locnxth08880@gmail.com` / `admin123` (vai trò QUANLY) -> "Nhà phân phối".
2. Thêm hãng "Nike Test" -> tự sang trang chi tiết -> "Gán thêm dòng kho" chọn vài dòng -> **Gán vào hãng**.
3. Mở **Quản lý kho hàng**: các dòng đó hiện nhà cung cấp "Nike Test" + biểu tượng liên kết.
4. Ở Kho hàng, cập nhật 1 dòng khác, gõ nhà cung cấp "Adidas" -> quay lại hãng Adidas thấy dòng kho đó.
5. Đổi tên hãng -> Kho hàng hiện tên mới. Thử xóa hãng đang có dòng kho -> bị chặn, báo dùng "Tạm ngừng".
