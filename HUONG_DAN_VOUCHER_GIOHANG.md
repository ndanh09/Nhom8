# BẢNG CHỌN VOUCHER TRONG GIỎ HÀNG (giống Shopee)

Ở **giỏ hàng** (`/giohangservlet`), khung *Tóm tắt đơn hàng* có nút **Voucher LODI - Chọn hoặc nhập mã**. Bấm vào sẽ mở bảng:

* **Mã giảm giá sản phẩm** (bảng `phieugiamgia`, của Nguyễn Xuân Lộc) - chọn tối đa 1 mã.
* **Mã giảm giá vận chuyển** (bảng `phieugiamgia_vanchuyen`, của Lương Đức Anh) - chọn tối đa 1 mã. Hai loại dùng được cùng lúc.
* Mỗi thẻ hiện giá trị giảm, đơn tối thiểu, hạn dùng, số lượt còn. Mã đủ điều kiện xếp trước (mã sản phẩm hiện thêm *Tiết kiệm ...đ*); mã chưa đủ điều kiện hiện mờ kèm *Mua thêm ...đ để dùng mã này*.
* Ô **Nhập mã voucher** ở đầu bảng nhận cả hai loại mã.
* Bấm lại mã đang chọn để bỏ chọn, rồi bấm **OK**.

## Cách hoạt động
1. Điều kiện đơn tối thiểu tính trên các sản phẩm **đang tích chọn** trong giỏ. Mã vận chuyển tính trên tiền hàng **sau** mã giảm giá sản phẩm (giống bước thanh toán).
2. Bấm OK -> action `chonVoucher` trong `giohangservlet`: server kiểm tra lại cả hai mã, hợp lệ mới lưu (session `maGiamGia`, `maVanChuyenChon`); sai một trong hai thì không lưu gì và báo lý do.
3. Phí ship chưa biết ở giỏ (phụ thuộc địa chỉ và phương thức giao hàng) nên giỏ chỉ hiện *Tính ở bước thanh toán*. Sang trang thanh toán, ô **Mã giảm giá vận chuyển** được điền sẵn mã đã chọn và tự kiểm tra lại khi chọn địa chỉ / phương thức.
4. Đổi sản phẩm tích chọn làm mã vận chuyển hết đủ điều kiện -> mã bị gỡ kèm thông báo lý do. Server vẫn kiểm tra lại toàn bộ lúc đặt hàng như cũ (`DonHangServlet`), lượt dùng mã chỉ bị trừ khi đặt hàng thành công.
5. Nếu chưa chạy `migration_magiamgia_vanchuyen.sql` thì bảng chỉ hiện phần mã sản phẩm.

## File đã sửa / thêm
| File | Thay đổi |
|---|---|
| `NguyenXuanLoc/servlet/giohangservlet.java` | Nạp danh sách mã + điều kiện; action `chonVoucher`; ô nhập mã nhận thêm mã vận chuyển |
| `LuongDucAnh/model/MaGiamGiaVanChuyen.java` | Thêm `kiemTraSoBo(tienHang)` - kiểm tra sơ bộ ở giỏ (tình trạng mã + đơn tối thiểu) |
| `NguyenXuanLoc/servlet/DonHangServlet.java` | Truyền mã đã chọn sang trang thanh toán; xóa khỏi session sau khi đặt hàng |
| `LuongDucAnh/servlet/DangXuatServlet.java` | Xóa `maVanChuyenChon` khi đăng xuất |
| `web/view/giohang.jsp` (+ bản trong `NguyenXuanLoc/view`) | Nút Voucher, bảng chọn, dòng giảm trong tóm tắt |
| `web/view/thongtinkhachhang.jsp` (+ bản trong `NguyenXuanLoc/view`) | Điền sẵn mã vận chuyển từ giỏ |
| `web/css/lodi-voucher.css` (mới, + bản trong `NguyenXuanLoc/css`) | Giao diện bảng voucher |

Không cần chạy thêm SQL. Sau khi chép file: *Clean and Build*, chạy lại Tomcat.
