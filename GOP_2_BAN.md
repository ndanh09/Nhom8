# Ghi chú gộp: Nhom8_gop + Nhom8_LODIAUTHENTICSTORE_Thanhson

Nền: **Nhom8_gop** (bản mới nhất, đã có CSRF, ca làm/chấm công, thanh toán online, chất lượng đầu ra, so sánh sản phẩm,
đăng nhập OTP, hệ thống Đánh giá đầy đủ của Nguyễn Đức Anh ...). Bổ sung từ bản Thanhson những gì bản gop chưa có:

## Đã thêm
1. **Khiếu nại đơn hàng** (Hoàng Thanh Sơn): `KhieuNai`, `KhieuNaiDAO`, `KhieuNaiServlet` (/khieunaiservlet - khách),
   `QuanLyKhieuNaiServlet` (/quanlykhieunai - QUANLY), `khieunai.jsp`, `quanlykhieunai.jsp`; nút "Khiếu nại" / "Khiếu nại của tôi"
   trong trang Đơn hàng của khách (`donhang.jsp`). Xem `src/java/HoangThanhSon/khac/HUONG_DAN_KHIEUNAI.md`.
2. **Nhập hàng / phiếu nhập** (Hoàng Thanh Sơn): `PhieuNhap`, `PhieuNhapChiTiet`, `SanPhamNhap`, `PhieuNhapDAO`,
   `QuanLyNhapHangServlet` (/quanlynhaphang - ADMIN hoặc QUANLY), `quanlynhaphang.jsp`. **Chạy `migration_nhaphang.sql`** (đã để ở thư mục gốc).
   Xem `HUONG_DAN_NHAPHANG.md`.
3. `AdminGuard.kiemTraAdminHoacQuanLy()` (cần cho Nhập hàng).
4. **Xếp hạng Top áo yêu thích theo số lượt khách chấm 5 sao** (Lương Đức Anh): `YeuThichDAO` (thongKeDanhGia, demDaBanTheoMagoc,
   thongKeDanhGiaChung), `SanPhamYeuThich` (so5Sao, diemTrungBinh, soDanhGia, daBan), trang quản lý Top, Top ở trang chủ có dải sao,
   CSS dải sao. Thứ tự: ghim -> số lượt 5 sao -> điểm TB -> số đánh giá -> đã bán -> tên. Xóa sản phẩm thì xóa luôn đánh giá của nó.
   Điều kiện "đánh giá hợp lệ" đã viết lại cho bảng `danhgia` của bản gop (sosao có giá trị, trangthai=1, khách còn dòng đã nhận hàng).
5. Menu: mục/tab **Nhập hàng** và **Khiếu nại đơn hàng** trong luồng Quản lý sản phẩm (QUANLY).

6. **Thanh toán online v9** (Bùi Duy Khánh, file `..._thanhtoanonline_v9.zip`): khách chọn chuyển khoản QR theo ngân hàng
   (Techcombank, MSB, VietinBank) khi đặt hàng -> `ThanhToanKhachServlet` (/thanhtoanservlet) + `thanhtoanqr.jsp`, khách bấm
   "Tôi đã chuyển khoản" -> giao dịch "Chờ xác nhận", admin đối chiếu và xác nhận ở `/quanlythanhtoanonline`. Thêm ảnh QR
   (`web/image/qr_*.png`), cập nhật `ThanhToanOnlineDAO`, model, `QuanLyThanhToanOnlineServlet`, `DonHangServlet`,
   `TrangThaiServlet`, `thongtinkhachhang.jsp`. **Chạy lại `migration_thanhtoan_online.sql` (bản v9, ở thư mục gốc)** - bản v9 thêm cột
   chủ tài khoản / số tài khoản / ảnh QR và trạng thái "Chờ xác nhận"; nếu DB đã có bảng bản cũ, kiểm tra script có nâng cấp được
   không rồi mới chạy. Menu bên trái của trang này vẫn theo bản gộp.

## Cố ý KHÔNG lấy từ bản Thanhson (bản gop đã có bản mới hơn / trùng chức năng)
- `LuongDucAnh/.../DanhGia*`, `danhgia.jsp`: trùng servlet `/danhgia` và bảng `danhgia` với hệ thống Đánh giá của `NguyenDucAnh`
  (đầy đủ hơn: nhận xét, ẩn/hiện, đánh giá của tôi, thống kê). Hai bản có cấu trúc bảng khác nhau nên chỉ giữ bản gop.
- Lương nhân viên bán hàng (bản gop có thêm tiền phạt đi muộn), Quản lý kho/Người bán (bản gop có CSRF, đồng bộ tồn trong transaction),
  `dangnhap`, `ChiTietSanPhamServlet`, các JSP đã escape XSS ... giữ bản gop.
- Phân quyền giữ theo bản gop: Top yêu thích, Phụ kiện, Flash Sale thuộc luồng QUANLY.
- File cấu hình NetBeans (đường dẫn `../../../Desktop/lib/...`) của bản Thanhson; bản gop dùng thư viện trong `web/WEB-INF/lib`.
- Thư mục `build/` (NetBeans sẽ tự tạo lại: **Clean and Build**).

## Chưa kiểm thử
Môi trường gộp không có JDK/Tomcat/SQL Server nên chưa biên dịch và chạy. Đã kiểm tra tĩnh: import đầy đủ, không trùng URL servlet,
mọi lệnh gọi `AdminGuard` đều có hàm. Hãy Clean and Build và thử: Nhập hàng, Khiếu nại, Top 5 sao.

---

# Ghi chú gộp thêm: IN ÁO THEO YÊU CẦU (từ Nhom8_LODIAUTHENTICSTORE_inan_moi)

**Chạy `migration_inan.sql` (thư mục gốc) trên database `datn`** - tạo bảng `kieuin`, thêm cột in vào `giohang` và `trangthai`.

- Admin (ADMIN): menu "In áo theo yêu cầu" -> `/quanlyinan` (tab Danh sách thiết kế = kiểu in; tab Đơn in theo yêu cầu = cập nhật tiến độ in).
- Khách: ở Giỏ hàng, tích "In tên & số lên áo" (không bắt buộc), chọn kiểu in, nhập tên + số; phí in cộng vào đơn giá.
- Đơn có in phải "Đã in xong" mới được duyệt Đang giao; đã vào in thì khách không hủy được; nút "hoàn trả" cũ của khách bị chặn với áo in.
- Phụ kiện không có in tên / số (ẩn khung in ở giỏ + chặn ở server).
- Không đụng tới "Thiết kế in" (`thietkein`) và Đổi trả (đổi trả vẫn nhận khi hàng lỗi) của bản gộp.
- Chưa biên dịch trong môi trường ghép (không có JDK); hãy Clean & Build trong NetBeans.
