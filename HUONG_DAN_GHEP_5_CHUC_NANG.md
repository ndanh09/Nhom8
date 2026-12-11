# Hướng dẫn: bản chuẩn SD22333_JAV102_Nhom8 + 5 chức năng mới

Bản chuẩn giữ nguyên (đặt cọc, in áo theo yêu cầu, flash sale, thanh toán QR...). 5 gói mới được ghép vào,
**không ghi đè** các phần của bản chuẩn. Đã biên dịch thử toàn bộ 168 file Java và dịch + biên dịch cả 77 trang JSP bằng Jasper (bộ dịch JSP của Tomcat 10.1): không có lỗi.

## 1. Chạy SQL (database `datn`) — đúng thứ tự
Bản chuẩn đã chạy sẵn các migration cũ thì **chỉ cần chạy các file có dấu ★**:

| # | File | Ghi chú |
|---|------|---------|
| 1 | migration_thanhtoan_online.sql, migration_datcoc.sql | đã có từ bản chuẩn |
| 2 | migration_diemthuong_doitra_thietke.sql (trong `src/java/NguyenXuanLoc/khac/`) | đã có từ bản chuẩn, tạo bảng đổi trả + thiết kế in |
| 3 | ★ migration_doitra_hinhanh.sql | **file mới do mình viết**: thêm cột `doitra.hinhanh`. Gói đổi trả cần cột này nhưng không kèm SQL |
| 4 | migration_phi_van_chuyen.sql | cột phí vận chuyển. **Không bắt buộc** nếu chạy file số 5 (số 5 đã gồm các cột này) |
| 5 | ★ migration_giaohang_shipper.sql | bảng shipper, phân công, lịch sử giao hàng, đối soát COD. Cuối file **tự chuyển đơn cũ** đã hủy/đã giao sang đúng trạng thái giao hàng (nếu không, đơn cũ đều hiện "chờ xác nhận") |
| 6 | ★ migration_otp_login.sql | **chạy lại bản mới** (tự xóa và tạo lại ràng buộc để cho phép OTP `REGISTER`) |
| 7 | ★ migration_register_otp.sql | OTP đăng ký tài khoản — chạy SAU file số 6 |
| 8 | migration_thietkein.sql | chỉ cần nếu chưa có bảng `thietkein` (bước 2 đã tạo rồi) |

Đã kiểm tra: `02/03/04` trong gói Shipper trùng hệt các migration của bản chuẩn nên không đưa lại.

## 2. Đường dẫn chức năng mới
- Đổi trả có ảnh lỗi: `/doitraservlet` (khách), `quanlydoitra` (quản lý)
- Thiết kế áo theo CLB: khách `/thietkeaoservlet`; quản lý `/quanlythietkeservlet`; chọn mẫu ngay trong giỏ hàng
- Báo cáo đơn theo đội bóng (QUANLY): `/baocaodonhangdoibong`
- Đăng ký có OTP email: `/dangky` → `/verifyregisterotp`
- Giao hàng: quản lý/admin `/nguyenducanh/giaohang/admin` (menu "Quản lý giao hàng"), shipper đăng nhập `/nguyenducanh/shipper/login`
  rồi `/nguyenducanh/shipper`, khách theo dõi `/nguyenducanh/theo-doi-giao-hang` (nút "Theo dõi giao hàng" ở trang Đơn hàng)
- Tạo shipper: trong trang Quản lý giao hàng, nhập **email của tài khoản đã đăng ký** + khu vực.

## 3. Phần mình phải viết thêm / chỉnh để các gói chạy cùng nhau
1. `shipper-login.jsp` và `theodoigiaohang.jsp`: gói Shipper có servlet forward tới 2 trang này nhưng **không kèm file**.
2. `thongtinkhachhang.jsp`: thêm chọn phương thức vận chuyển + hiển thị phí. Servlet đặt hàng mới **bắt buộc** có
   `phuongthucvanchuyen`, thiếu thì không đặt được đơn nào.
3. `model/DonHang.java`: thêm `phiVanChuyen`, `phuongThucVanChuyen` (gói Shipper dùng nhưng không kèm model).
4. `DonHangServlet`: luồng đặt hàng transaction của Shipper + giữ **đặt cọc** và **kiểm tra in áo** của bản chuẩn.
   `GioHangDAO.taoDonHang(conn…)` có lưu dữ liệu in áo. Lưu ý: đặt hàng giờ là "được tất cả hoặc không đơn nào"
   (trước đây đặt được một phần).
5. Đặt cọc × giao hàng: (a) shipper chỉ thu **phần còn lại** của đơn đã cọc (trước đó hệ thống coi như không phải thu gì);
   (b) khi hủy 1 dòng hàng, giao dịch cọc chưa thanh toán được tính lại đúng 30% của tổng mới (không nhảy lên 100%);
   (c) tổng đơn dùng để tính cọc đã gồm phí vận chuyển.
6. `_admin_sidebar.jsp`, `_sp_tabs.jsp`: chỉ chèn thêm dòng menu, giữ nguyên bản sidebar mới hơn của bản chuẩn.

## 4. Cần kiểm tra khi chạy thật (mình không có SQL Server để chạy thử)
- Đặt đơn: COD, chuyển khoản toàn bộ, chuyển khoản đặt cọc, đơn có in áo, đơn có flash sale, đơn dùng điểm thưởng.
- Hủy 1 dòng của đơn đã đặt cọc → tiền cọc hiển thị đúng 30% tổng còn lại (gồm phí ship).
- Giao hàng: quản lý phân công → shipper nhận → giao → đối soát COD. Với đơn đặt cọc, tiền cần thu = tổng − cọc.
- Tồn kho: hủy/giao dùng transaction và **báo lỗi nếu sản phẩm không có dòng trong `khohang`** (code cũ bỏ qua âm thầm).
- `util/dbconnect.java` giữ nguyên của bản chuẩn (mật khẩu SQL Server trong gói báo cáo khác máy nên không đưa vào).
- Không đóng gói thư mục `build/` cũ: NetBeans: Clean and Build lại để tránh class cũ.
- Phí vận chuyển: Hà Nội miễn phí; "giao nhanh" = ×1.5 (theo `ShippingFeeCalculator`); tỉnh ngoài danh sách 34 tỉnh sẽ bị từ chối.

## 5. Cấu hình gửi mail OTP (bắt buộc để đăng ký tài khoản được)
Đăng ký giờ cần mã OTP gửi qua Gmail. `EmailUtility` đọc 2 **biến môi trường**:
- `GMAIL_SMTP_USERNAME`: địa chỉ Gmail dùng để gửi
- `GMAIL_SMTP_APP_PASSWORD`: **mật khẩu ứng dụng** 16 ký tự của Gmail (bật xác minh 2 bước rồi tạo App Password; không dùng mật khẩu đăng nhập thường)

Chưa đặt 2 biến này thì trang đăng ký báo "Không gửi được mã xác thực. Vui lòng kiểm tra cấu hình Gmail". Trên Windows:
đặt biến môi trường hệ thống (System Properties → Environment Variables) rồi **đóng hẳn và mở lại NetBeans/Tomcat** mới nhận.

## 6. Bản thiết kế in áo (tên, số, kiểu, màu, font, tiến độ in) hiện ở đâu
Trước đây chỉ hiện ở: giỏ hàng, Đơn hàng của khách, Hóa đơn, Chi tiết hóa đơn, trang quản lý cập nhật trạng thái.
Đã bổ sung thêm cho **mọi trang liên quan đến đơn hàng**:
- Quản lý giao hàng (`quanlygiaohang.jsp`): danh sách sản phẩm + khối in áo dưới từng đơn
- Trang shipper (`shipper-dashboard.jsp`): đơn chờ nhận, đơn đang giao, lịch sử
- Khách theo dõi giao hàng (`theodoigiaohang.jsp`): mục "Sản phẩm trong đơn" của đơn đang xem
- Quản lý vận chuyển bản cũ (`quanlyvanchuyen.jsp`): 3 bảng đơn
- Đổi trả: khách (`doitra.jsp`: dòng đủ điều kiện trả và yêu cầu đã gửi) và quản lý (`quanlydoitra.jsp`)
- Khiếu nại: màn hình xử lý của quản lý (`quanlykhieunai.jsp`) hiện dòng "In theo yêu cầu" cho từng dòng của đơn

Chưa làm: lưu *mẫu thiết kế CLB* đã chọn thành một cột riêng trên dòng đơn (hiện chỉ lưu tên/số in, kiểu in và phí),
và cho khách đính kèm file thiết kế riêng. Hai việc này cần thêm cột trong database.
