# Tiến độ giao diện khách hàng

## Phạm vi và cách kiểm kê

Đã phát hiện **39 màn hình/điểm vào phía khách hàng**: 38 JSP được tham chiếu bởi layout khách hàng hoặc servlet, cùng `web/index.html` ở web root. `web/view/danhGia.jsp` là fragment đánh giá được nhúng trong trang chi tiết sản phẩm, không phải một màn hình độc lập; fragment này nhận theme từ trang cha.

Các bản JSP nằm dưới `src/java/*/view/` là resource/snapshot theo package, không nằm trong web document root (`web/`) và không phải các URL JSP được deploy; không tính chúng như trang khách hàng độc lập. Các trang admin/nhân viên/quản lý được loại khỏi phạm vi.

Ký hiệu kiểm tra: `✓` đã hoàn thành cho chính trang đó; `◐` mới được hưởng theme dùng chung hoặc còn thiếu chuyển đổi riêng; `—` chưa kiểm tra trực quan. Cột kiểm tra chỉ đánh dấu `✓` khi đã mở trang trong trình duyệt.

## Danh sách theo dõi

| Trang | Đã khảo sát | Đã chỉnh sửa | Đã kiểm tra |
|---|:---:|:---:|:---:|
| Trang chủ — `web/view/trangchu.jsp` | ✓ | ✓ | ✓ |
| Danh sách/tìm kiếm/lọc sản phẩm — `web/view/nguoidung.jsp` | ✓ | ✓ | ✓ |
| Phụ kiện/danh mục — `web/view/phukien.jsp` | ✓ | ◐ | — |
| Flash Sale — `web/view/flashsale.jsp` | ✓ | ◐ | — |
| Chi tiết sản phẩm — `web/view/chitietsanpham.jsp` | ✓ | ✓ | ✓ |
| Chi tiết phụ kiện — `web/view/chitietphukien.jsp` | ✓ | ◐ | — |
| Yêu thích — `web/view/yeuthich.jsp` | ✓ | ◐ | — |
| So sánh — `web/view/sosanh.jsp` | ✓ | ◐ | — |
| Mã giảm giá — `web/view/magiamgia.jsp` | ✓ | ◐ | — |
| Bảng size — `web/view/bangsize.jsp` | ✓ | ◐ | — |
| Giới thiệu — `web/view/gioithieu.jsp` | ✓ | ◐ | — |
| Liên hệ — `web/view/thongtinlienhe.jsp` | ✓ | ◐ | — |
| Bài đăng — `web/view/baidang.jsp` | ✓ | ◐ | — |
| Video — `web/view/video.jsp` | ✓ | ◐ | — |
| Trợ lý khách hàng — `web/view/chatbot.jsp` | ✓ | ◐ | — |
| Jersey Studio — `web/view/thietkemauao.jsp` | ✓ | ◐ | — |
| Thiết kế áo theo CLB — `web/view/thietkeclb.jsp` | ✓ | ◐ | — |
| Giỏ hàng — `web/view/giohang.jsp` | ✓ | ✓ | — |
| Địa chỉ/thông tin nhận hàng — `web/view/thongtinkhachhang.jsp` | ✓ | ✓ | — |
| Thanh toán chuyển khoản — `web/view/thanhtoanqr.jsp` | ✓ | ✓ | — |
| Danh sách đơn hàng — `web/view/donhang.jsp` | ✓ | ◐ | — |
| Hóa đơn — `web/view/hoadon.jsp` | ✓ | ◐ | — |
| Chi tiết hóa đơn/theo dõi — `web/view/chitiethoadon.jsp` | ✓ | ◐ | — |
| Đổi trả — `web/view/doitra.jsp` | ✓ | ◐ | — |
| Khiếu nại — `web/view/khieunai.jsp` | ✓ | ◐ | — |
| Điểm thưởng — `web/view/diemthuong.jsp` | ✓ | ◐ | — |
| Gửi đánh giá — `web/view/formDanhGia.jsp` | ✓ | ◐ | — |
| Đánh giá của tôi — `web/view/danhGiaCuaToi.jsp` | ✓ | ◐ | — |
| Đăng nhập — `web/view/dangnhap.jsp` | ✓ | ◐ | ✓ |
| Đăng ký — `web/view/dangky.jsp` | ✓ | ◐ | — |
| Quên mật khẩu — `web/view/forgot-password.jsp` | ✓ | ◐ | — |
| OTP đặt lại mật khẩu — `web/WEB-INF/otp/verify-otp.jsp` | ✓ | ◐ | — |
| OTP đăng ký — `web/WEB-INF/otp/register-verify-otp.jsp` | ✓ | ◐ | — |
| Đặt lại mật khẩu — `web/WEB-INF/otp/reset-password.jsp` | ✓ | ◐ | — |
| Đổi mật khẩu — `web/WEB-INF/view/doimatkhau.jsp` | ✓ | ◐ | — |
| Thông tin tài khoản — `web/view/trangcanhan.jsp` | ✓ | ◐ | — |
| Chỉnh sửa thông tin — `web/view/chinhsuathongtin.jsp` | ✓ | ◐ | — |
| Thông báo — `web/view/thongbao.jsp` | ✓ | ◐ | — |
| Điểm vào web root — `web/index.html` | ✓ | ◐ | — |

`web/view/hoadon.jsp` và `web/view/chitiethoadon.jsp` được dùng cho cả khách hàng lẫn admin/quản lý. Chỉ nhánh khách hàng được chuyển sang header/footer khách hàng; nhánh nội bộ giữ nguyên header và hành vi cũ.

## Đối chiếu HTML mẫu

| Nhóm trong mẫu | Trang/luồng thực tế được giữ và áp dụng theme |
|---|---|
| Header, điều hướng desktop/mobile, ticker, footer | `_lodi_header.jsp`, `_lodi_footer.jsp` và theme dùng chung |
| Trang chủ, Flash Drop, sản phẩm nổi bật, bài viết/video | `trangchu.jsp`, dữ liệu banner/Flash Sale/bài đăng/video hiện có |
| Danh mục, lọc, yêu thích, so sánh | `nguoidung.jsp`, `phukien.jsp`, `yeuthich.jsp`, `sosanh.jsp`; đã bổ sung sắp xếp giá thấp/cao ở danh sách |
| Chi tiết, size, đánh giá, tùy chọn in | `chitietsanpham.jsp`, fragment `danhGia.jsp`; phần cá nhân hóa áo là giao diện frontend-only |
| Jersey Studio và lưu thiết kế | `thietkemauao.jsp`, luồng lưu/duyệt/mua áo đã tồn tại |
| Giỏ hàng, voucher, điểm, giao nhận, thanh toán/QR | `giohang.jsp`, `thongtinkhachhang.jsp`, `thanhtoanqr.jsp` |
| Tài khoản, đơn hàng, đổi trả/khiếu nại, hỗ trợ | Các trang hồ sơ, đơn hàng, điểm thưởng, đổi trả/khiếu nại và chatbot hiện có |

Các con số, tên khách hàng, đơn hàng, voucher, tồn kho và mã QR minh họa trong prototype không được chép vào màn hình dữ liệu thật. Những luồng mà dự án đã hỗ trợ tiếp tục dùng dữ liệu/Servlet hiện tại; không thêm hành vi backend hoặc trình bày dữ liệu tĩnh như thật.

## Kiểm tra và giới hạn

- `ant compile`: thành công.
- `git diff --check`: thành công; chỉ còn cảnh báo đổi line ending trên một số file đã sửa.
- `ant compile-jsps` mặc định: target bị bỏ qua nếu không bật `do.compile.jsps`.
- Bật JSP precompile ở source level 21/17 thất bại do Jasper đi kèm không hỗ trợ các mức này. Thử source level 8 cũng thất bại vì precompiler quét các JSP snapshot được copy vào `WEB-INF/classes`, tham chiếu fragment không có ở đó và lẫn API `javax`/`jakarta`.
- Đã kiểm tra trên server ở viewport 1440×1000: trang chủ, danh sách sản phẩm, chi tiết sản phẩm và đăng nhập. Đã kiểm tra tương tác tìm kiếm, lọc/sắp xếp danh sách, biến thể/số lượng và subtotal ở chi tiết, menu 3D cùng header responsive.
- Thử mở giỏ hàng khi chưa đăng nhập bị chuyển về trang đăng nhập; chưa đăng nhập/đặt dữ liệu thử nên giỏ hàng, checkout và QR chưa thể đối chiếu trực quan trong phiên này.
- Các dấu `◐` và `—` là phần còn thiếu chuyển đổi riêng/kiểm tra trực quan; không tuyên bố các trang đó đã hoàn tất. Bộ CSS/header dùng chung hiện áp dụng cho các trang có include shared shell.

## Bảo toàn chức năng

- Không sửa Servlet, DAO, Model, SQL, mapping, session, request/response hay cấu hình backend.
- Giữ nguyên action/method, JSTL/EL, input/hidden input, ID, selector và JavaScript nghiệp vụ.
- Thêm sắp xếp danh sách ở trình duyệt theo giá đang hiển thị; không gọi backend hoặc thay đổi thứ tự dữ liệu gốc.
- Không sao chép tương tác giả/dữ liệu minh họa của prototype vào luồng dữ liệu thật.
- Số liệu/chi tiết sản phẩm, đơn hàng và tài khoản tiếp tục lấy từ các luồng dữ liệu hiện tại; không chép dữ liệu demo từ HTML mẫu.

## Thay đổi trực tiếp đã xác nhận

- Dùng chung: `web/view/_lodi_header.jsp`, `web/view/_lodi_footer.jsp`, `web/css/lodi-template-base.css`, `web/css/lodi-retro-pages.css`, `web/js/lodi-3d-menu.js`.
- Trang chủ: `web/view/trangchu.jsp`, `web/css/lodi-home.css`.
- Danh sách và chi tiết sản phẩm: `web/view/nguoidung.jsp`, `web/view/chitietsanpham.jsp`.
- Giỏ hàng/checkout: `web/view/giohang.jsp`, `web/view/thongtinkhachhang.jsp`, `web/view/thanhtoanqr.jsp`, `web/css/lodi-customer-checkout.css`.
- Các trang khác trong bảng hiện nhận diện thương hiệu qua shell/CSS dùng chung, nhưng chưa được xác nhận là đã chuyển đổi riêng hoặc đạt đối chiếu trực quan.

Các thay đổi frontend bổ sung gồm ô tìm kiếm inline dùng lại hook cũ, liên kết điều hướng responsive, menu 3D dùng lại script hiện tại, sắp xếp danh sách theo giá trong trình duyệt, subtotal ở trang chi tiết và các bước tiến trình checkout. Phần nhập tên/số áo in trên trang chi tiết được ghi rõ là bản xem trước UI-only, không gửi vào đơn hàng.
