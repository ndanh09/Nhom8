# TÍNH PHÍ SHIP GHN CHO KHÁCH KHI ĐẶT HÀNG

Ở trang thanh toán, khách chọn **Tỉnh > Quận/Huyện > Phường/Xã** (danh mục của GHN), phí ship hiện ngay và cộng vào tổng thanh toán.
Khi bấm "Xác nhận đặt hàng", server **tính lại phí với GHN** (không tin số tiền từ trình duyệt) rồi lưu vào `donhang.phivanchuyen`.

## 1. Cấu hình (giống HUONG_DAN_GHN.md)
Tomcat VM Options: `-DGHN_TOKEN=<token> -DGHN_SHOP_ID=<shop id>` rồi chạy lại Tomcat.
Cửa hàng GHN phải có địa chỉ lấy hàng, nếu không GHN sẽ báo lỗi khi tính phí.

## 2. File thay đổi
| File | Thay đổi |
|---|---|
| `util/GhnClient.java` | Thêm `tinhPhiSo()` (trả về số tiền), cache danh mục tỉnh/quận/phường 12 giờ |
| `util/PhiShipGhn.java` (MỚI) | Tính khối lượng từ giỏ hàng, ra phí Tiêu chuẩn / Nhanh |
| `servlet/GhnDiaChiServlet.java` (MỚI) | `/ghn-diachi` cho khách đã đăng nhập: tinh, quan, phuong, phi |
| `servlet/DonHangServlet.java` | Có `ghn_quan` + `ghn_phuong` thì tính phí GHN; ghép tên phường/quận vào địa chỉ lưu đơn |
| `servlet/MaVanChuyenKhachServlet.java` | Xem trước mã giảm ship dựa trên phí GHN |
| `web/view/thongtinkhachhang.jsp` (và bản trong `src/java/NguyenXuanLoc/view`) | 3 ô chọn địa chỉ + hiện phí |

Không đổi database, không thêm thư viện.

## 3. Quy ước cần biết
- **Khối lượng**: database chưa có khối lượng sản phẩm nên tạm tính **300 g / sản phẩm** (`PhiShipGhn.GRAM_MOI_SP`). Sửa số này nếu cần.
- **Giao nhanh** = phí GHN tiêu chuẩn x 1,5 (giữ quy tắc cũ của cửa hàng).
- **Dự phòng**: nếu không gọi được GHN (sai token, mất mạng), form tự quay về chọn tỉnh + bảng giá cố định `ShippingFeeCalculator` để khách vẫn đặt được hàng.
- GHN báo lỗi cho 1 địa chỉ cụ thể (tuyến không hỗ trợ...) thì khách thấy nội dung lỗi và không đặt được đơn với địa chỉ đó.

## 4. Chạy thử
1. Clean and Build, chạy lại Tomcat.
2. Đăng nhập khách > thêm sản phẩm > chọn sản phẩm > Thanh toán.
3. Chọn tỉnh, quận, phường: dòng "Phí vận chuyển" và "Tổng thanh toán" đổi theo.
4. Đặt hàng, kiểm tra `donhang.phivanchuyen` và `donhang.diachi` (đã có phường, quận).
