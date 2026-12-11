# MÃ GIẢM GIÁ VẬN CHUYỂN (phần của Lương Đức Anh)

Khách nhập / chọn **mã giảm giá vận chuyển** ở bước **Thanh toán** để giảm phí giao hàng.
Quản lý sản phẩm (vai trò `QUANLY`) tạo và quản lý mã ở trang **Mã giảm giá vận chuyển** (sidebar + tab "Mã vận chuyển" của luồng QLSP).

Mã này **tách riêng** với mã giảm giá sản phẩm (`phieugiamgia`, của NguyenXuanLoc): hai loại mã dùng được **cùng lúc** trên một đơn.

---

## 1. Cài đặt

**Bước 1 - SQL** (chọn đúng 1 trong 2):

| Tình huống | Chạy file |
|---|---|
| Database **đang có dữ liệu** | `migration_magiamgia_vanchuyen.sql` (không xóa gì, chạy lại nhiều lần vẫn an toàn) |
| Dựng database **mới từ đầu** | `datn_full_bo_shipper.sql` (bản mới đã có **PHẦN 23**; file này xóa sạch và tạo lại toàn bộ DB) |

Script tạo bảng `phieugiamgia_vanchuyen`, thêm 4 cột vào `donhang` (`magiamgiavc`, `tiengiamvc`, `phivanchuyengoc`, `vchoanluot`) và 3 mã mẫu: `FREESHIP`, `GIAMSHIP20K`, `SHIPNHANH50`.
Cuối script có 3 câu kiểm tra: 2 câu đầu phải **rỗng**, câu thứ 3 trả về số mã (>= 3).

**Bước 2** - NetBeans: *Clean and Build*, chạy lại Tomcat.

**Bước 3** - Đăng nhập tài khoản `QUANLY` -> sidebar **Mã giảm giá vận chuyển**.

> Chưa chạy SQL thì mọi thứ cũ vẫn chạy như trước: trang thanh toán **không hiện** ô mã vận chuyển, trang quản lý hiện hướng dẫn chạy migration.

---

## 2. Cách dùng

### Khách hàng
1. Giỏ hàng -> chọn sản phẩm -> **Thanh toán**.
2. Chọn **tỉnh/thành** và **phương thức vận chuyển** (cần tỉnh có phí > 0, ví dụ TP. Hồ Chí Minh).
3. Ô **Mã giảm giá vận chuyển**: bấm một mã gợi ý bên dưới, hoặc gõ mã rồi bấm **Áp dụng** (Enter trong ô mã cũng chỉ là áp mã, **không** gửi đơn).
4. Tóm tắt đơn hiện dòng **Giảm phí vận chuyển (MÃ)** và tổng thanh toán mới. Đổi tỉnh / phương thức -> mã tự kiểm tra lại; không còn phù hợp thì mã bị gỡ và hiện lý do.
5. **Xác nhận đặt hàng** -> server kiểm tra lại toàn bộ rồi mới trừ lượt.

Trang **Mã giảm giá** (menu khách) có thêm mục *Mã giảm giá vận chuyển* để xem các mã đang dùng được và sao chép.

### Quản lý sản phẩm
Trang `/quanlymagiamgiavanchuyen`: thống kê, thêm / sửa mã, **Khóa / Mở khóa**, **Xóa** (chỉ khi chưa có đơn nào dùng), lọc theo tình trạng, tìm theo mã / tên, và bảng 15 đơn gần nhất đã dùng mã.

---

## 3. Quy tắc

| Trường | Ý nghĩa |
|---|---|
| Loại giảm | `0` giảm số tiền cố định · `1` giảm % phí vận chuyển · `2` miễn phí vận chuyển |
| Giảm tối đa | Trần số tiền giảm cho loại `1` và `2` (0 = không giới hạn) |
| Đơn tối thiểu | So với **tiền hàng sau mã giảm giá sản phẩm**, trước điểm thưởng và phí vận chuyển |
| Áp dụng cho | Cả hai / chỉ giao tiêu chuẩn / chỉ giao nhanh |
| Số lượt | Trừ khi đặt hàng thành công; **cộng lại** khi cả đơn bị hủy / hoàn trả (mỗi đơn chỉ hoàn 1 lần) |
| Hạn dùng | Dùng được **hết ngày kết thúc** |

* Số tiền giảm **không bao giờ vượt phí vận chuyển** của đơn; phí = 0đ thì mã không áp dụng (không tốn lượt).
* `donhang.phivanchuyen` = phí khách **thực trả sau giảm**, nên thanh toán online, hủy đơn, hóa đơn... giữ nguyên cách tính cũ. Phí trước giảm lưu ở `phivanchuyengoc`.
* Trừ lượt bằng **một câu UPDATE có điều kiện** trong cùng transaction tạo đơn: hai khách cùng bấm đặt khi chỉ còn 1 lượt thì chỉ một người được; đặt hàng lỗi thì rollback trả lượt.
* Server **không tin** kết quả xem trước ở trình duyệt - kiểm tra lại mã, hạn, lượt, phương thức, đơn tối thiểu lúc đặt hàng. Mã khách nhập sai / hết hiệu lực -> đơn **không** được tạo, báo lỗi để bỏ mã hoặc đổi mã.
* Mã **không phân biệt hoa / thường**. Mỗi mã dùng chung cho mọi khách (giới hạn bằng số lượt, giống mã giảm giá sản phẩm hiện có).

---

## 4. Danh sách file

**File mới (7)**

| File | Vai trò |
|---|---|
| `LuongDucAnh/model/MaGiamGiaVanChuyen.java` | Model + toàn bộ quy tắc "áp dụng được không / giảm bao nhiêu" |
| `LuongDucAnh/modeldao/MaVanChuyenDAO.java` | Truy cập DB: CRUD, trừ lượt, ghi vào đơn, hoàn lượt |
| `LuongDucAnh/servlet/QuanLyMaVanChuyenServlet.java` | Trang QLSP (có kiểm tra CSRF) |
| `LuongDucAnh/servlet/MaVanChuyenKhachServlet.java` | JSON xem trước mã ở trang thanh toán (chỉ tính, không trừ lượt) |
| `LuongDucAnh/view/quanlymagiamgiavanchuyen.jsp` + `web/view/...` | Giao diện QLSP |
| `migration_magiamgia_vanchuyen.sql` | SQL riêng |
| `HUONG_DAN_MAGIAMGIA_VANCHUYEN.md` | File này |

**File có sẵn được sửa thêm (chỉ thêm dòng, không xóa logic cũ)** - xem `thay_doi_file_co_san.diff` trong gói riêng

| File | Thêm gì |
|---|---|
| `NguyenXuanLoc/servlet/DonHangServlet.java` | Truyền danh sách mã cho trang thanh toán; kiểm tra mã + trừ lượt + ghi vào đơn khi đặt hàng |
| `NguyenXuanLoc/model/DonHang.java`, `modeldao/DonHangDAO.java` | 3 thuộc tính mới; đọc cột mới (bỏ qua êm nếu chưa chạy SQL) |
| `NguyenXuanLoc/view/thongtinkhachhang.jsp` (+ `web/view`) | Ô nhập mã, mã gợi ý, dòng giảm trong tóm tắt, JS xem trước |
| `HoangThanhSon/modeldao/TrangThaiDAO.java` | 1 dòng: hoàn lượt mã vận chuyển khi cả đơn bị hủy |
| `HoangThanhSon/view/hoadon.jsp`, `chitiethoadon.jsp` (+ `web/view`) | Hiện mã và số tiền giảm (chỉ với đơn có dùng mã) |
| `LuongDucAnh/servlet/magiamgiaservlet.java`, `view/magiamgia.jsp` (+ `web/view`) | Mục "Mã giảm giá vận chuyển" cho khách |
| `web/view/_admin_sidebar.jsp`, `_sp_tabs.jsp` | Mục sidebar + tab "Mã vận chuyển" (QUANLY) |

Nếu một thành viên khác đã sửa tiếp các file "có sẵn" ở trên thì **ghép tay** theo `thay_doi_file_co_san.diff` (mỗi chỗ thêm đều có chú thích `MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh)`).

---

## 5. Đã kiểm tra gì

Đã chạy tự động (không cần SQL Server):
* Biên dịch toàn bộ project (JDK 21 + Jakarta Servlet 6): không lỗi.
* 36 ca kiểm thử logic: tính tiền giảm (tiền / % / miễn phí / trần / không vượt phí), kiểm tra điều kiện (khóa, hết hạn, chưa bắt đầu, hết lượt, sai phương thức, thiếu đơn tối thiểu, phí 0), kiểm tra dữ liệu quản lý nhập.
* Render các JSP thật trên Tomcat 10 với dữ liệu mẫu: trang QLSP (danh sách / sửa / chưa có bảng), thanh toán, trang mã của khách, hóa đơn, chi tiết hóa đơn - cả khi có và không có mã.
* JavaScript trang thanh toán chạy trong jsdom, gọi servlet xem trước thật: áp mã, đổi tỉnh / phương thức, gỡ mã khi hết phù hợp, Enter không gửi form, Bỏ mã.

**Chưa chạy được vì môi trường kiểm tra không có SQL Server** - cần bạn thử trên DB thật theo checklist dưới (các câu SQL trong DAO và bước đặt hàng đầu-cuối).

### Checklist thử trên DB thật
1. Chạy SQL -> 2 câu kiểm tra rỗng, câu 3 >= 3.
2. QLSP: thêm mã mới, sửa, khóa, mở khóa; thử thêm trùng mã (phải báo trùng); xóa mã mới (được); thử xóa mã đã có đơn (phải bị chặn).
3. Khách: thanh toán, TP. Hồ Chí Minh + giao tiêu chuẩn, áp `FREESHIP` với đơn >= 500.000đ -> tổng giảm đúng bằng phí ship. Đơn < 500.000đ -> báo thiếu đơn tối thiểu. `SHIPNHANH50` với giao tiêu chuẩn -> báo chỉ áp dụng giao nhanh.
4. Đặt hàng COD rồi kiểm tra:
   ```sql
   SELECT madonhang, phivanchuyen, phivanchuyengoc, magiamgiavc, tiengiamvc, tongtien, vchoanluot
   FROM donhang WHERE magiamgiavc IS NOT NULL ORDER BY madonhang DESC;
   SELECT magiamgiavc, soluong FROM phieugiamgia_vanchuyen;   -- soluong giảm đúng 1
   ```
5. Hủy cả đơn đó -> `soluong` tăng lại 1, `vchoanluot = 1`; hủy/hoàn lần nữa không cộng thêm.
6. Đặt đơn chuyển khoản (QR): số tiền cần chuyển = tiền hàng + **phí sau giảm**.
7. Đặt đơn cùng lúc có mã giảm giá sản phẩm + mã vận chuyển -> cả hai áp dụng; hóa đơn hiện cả hai.
8. Đặt đơn **không** dùng mã -> hoạt động y như trước.
