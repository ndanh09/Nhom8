# Phân quyền khu quản trị (cập nhật)

Vai trò lưu ở session `vaiTro`: **ADMIN**, **QUANLY** (= NHÂN VIÊN bán hàng), **CSKH**.
Toàn bộ kiểm tra nằm ở `BuiDuyKhanh/util/AdminGuard.java`; menu trái ở `web/view/_admin_sidebar.jsp`.

## 1. Chức năng RIÊNG của ADMIN (QUANLY / CSKH không vào được) - `kiemTraAdmin`
| STT | Chức năng | URL |
|---|---|---|
| 1 | Quản trị viên | `/qtv` |
| 2 | Yêu thích theo tài khoản | `/quanlyyeuthichtaikhoan` |
| 3 | Quản lý thông tin khách hàng | `/admin/thongtinkhachhang` |
| 4 | Lịch sử thiết kế áo | `/lichsuthietke` |
| 5 | Quản lý nhân viên bán hàng | `/quanlynhanvienbanhang` |
| 6 | Quản lý ca làm | `/quanlycalam` |
| 7 | Quản lý nhân sự và lương | `/luongnhanvienbanhang` |
| 8 | Quản lý banner | `/quanlybanner` |
| 9 | Quản lý bài đăng | `/quanlybaidang` |
| 10 | Video giới thiệu | `/quanlyvideo` |
| 11 | Báo cáo đánh giá | `/quanlybaocaodanhgia` |
| 12 | Tài khoản vi phạm | `/quanlycanhcao` |
| 13 | Quản lý chất lượng đầu ra | `/quanlychatluongdaura` |
| 14 | Quản lý thanh toán online | `/quanlythanhtoanonline` |

## 2. Chức năng DÙNG CHUNG ADMIN + NHÂN VIÊN (QUANLY) - `kiemTraAdminHoacQuanLy`
- Sản phẩm (`/nguoibanservlet`), phụ kiện, size, **Top sản phẩm yêu thích** (`/quanlytopyeuthich`).
- Flash Sale, mã giảm giá, **mã giảm giá vận chuyển**, quà tặng kèm.
- Nhập hàng, nhà phân phối, kho hàng.
- Đơn hàng, cập nhật trạng thái, hóa đơn (+ xem chi tiết hóa đơn của mọi đơn).
- Vận chuyển (vận đơn), (Demo API GHN), đổi trả.
- Thiết kế áo theo CLB, thiết kế mẫu áo, kiểm tra bố cục & vùng in, in áo, báo cáo font chữ & mẫu in, tổng hợp đồng phục.
- Doanh thu và các báo cáo đơn hàng (doanh thu theo mẫu áo, tỷ lệ đơn hàng, đơn hàng theo đội bóng).
- Quản lý đánh giá (`/quanlydanhgia`, vốn đã cho ADMIN + QUANLY).

## 3. Dùng chung CẢ 3 vai trò (ADMIN + QUANLY + CSKH) - `kiemTraAdminQuanLyHoacCskh`
- Trò chuyện với khách hàng (`/quanlytrochuyen`) - trước đây chỉ CSKH.
- Khiếu nại đơn hàng (`/quanlykhieunai`) - trước đây chỉ QUANLY + CSKH.

## 4. Thay đổi trong code
- `AdminGuard`: thêm `laAdminHoacQuanLy`, `laAdminQuanLyHoacCskh`, `kiemTraAdminQuanLyHoacCskh`; cập nhật Javadoc.
- 26 servlet dùng chung: `kiemTraQuanLy` -> `kiemTraAdminHoacQuanLy` (cả trang lẫn API JSON/AJAX:
  `HoaDonServlet`, `ChiTietHoaDonServlet`, `BaoCaoTyLeDonHangServlet`, `TongHopDongPhucServlet` dùng `laAdminHoacQuanLy`).
- `QuanLyTroChuyenServlet`, `QuanLyKhieuNaiServlet`: cho cả 3 vai trò.
- JSP chặn vai trò (`ghnphi`, `quanlyvandon`, `quanlymagiamgiavanchuyen`, `quanlynhaphanphoi`, `kiemtrabocuc`,
  `quanlyphukien`, `quanlykhieunai`, `nguoiban`) và thanh tab `_sp_tabs.jsp`: thêm ADMIN (bản trong `web/view` và `src/java/*/view`).
- `_admin_sidebar.jsp`: ADMIN thấy khối "Chức năng riêng của Admin" (14 mục theo đúng thứ tự trên) rồi khối
  "Dùng chung với nhân viên"; QUANLY thấy khối dùng chung (thêm mục "Trò chuyện với khách hàng"); CSKH giữ nguyên 2 mục.
  "Nhập hàng" và "Quản lý đánh giá" không còn lặp ở khối riêng của Admin.
- Trang chủ sau đăng nhập không đổi: ADMIN `/qtv`, QUANLY `/nguoibanservlet`, CSKH `/quanlytrochuyen`.

## 5. Lưu ý
- Tin nhắn Admin/Nhân viên trả lời trong trò chuyện vẫn lưu với người gửi `admin` như cũ (không phân biệt người trả lời).
- `/ghnphi` (Demo API GHN) chỉ để thử nghiệm; muốn bỏ thì xóa mục trong sidebar.
- Đã biên dịch thử toàn bộ 246 file Java (JDK 21, Tomcat 10 API) - không lỗi. Chưa chạy thử trên Tomcat/SQL Server.
