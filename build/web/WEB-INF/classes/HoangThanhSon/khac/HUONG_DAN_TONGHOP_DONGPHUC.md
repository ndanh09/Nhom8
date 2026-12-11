# TỔNG HỢP ĐỒNG PHỤC THEO SIZE (Hoàng Thanh Sơn) - chỉ xem (read-only)

## 1. Dùng như thế nào
- Đăng nhập tài khoản **QUANLY** (luồng Quản lý sản phẩm, vd `locnxth08880@gmail.com` / `admin123`) -> **Quản lý sản phẩm** -> tab **"Tổng hợp đồng phục"** (cạnh Áo đấu / Phụ kiện / Flash Sale / Nhập hàng / Khiếu nại đơn hàng), hoặc vào thẳng `/tonghopdongphuc`.
- Có breadcrumb "Quản lý sản phẩm / Tổng hợp đồng phục" và nút **Quay lại Quản lý sản phẩm**. Sidebar + header giữ nguyên.
- Không cần chạy SQL nào: chỉ đọc bảng `nguoiban` (và `khohang` để đối chiếu). Cuối `datn_final_gop.sql` có **PHẦN 19** (chỉ SELECT) để tự đối chiếu số liệu - không bắt buộc.
- Chỉ vai trò QUANLY vào được (cả trang lẫn API); ADMIN / khách hàng bị chặn. Không đổi phân quyền hiện có.

## 2. Nguồn dữ liệu (đã đọc từ SQL + source, không đoán)
| Bảng | Vai trò trong chức năng |
|---|---|
| **`nguoiban`** | **Nguồn duy nhất của số lượng.** Mỗi **size** của một mẫu là **một dòng** (`masanpham` riêng, cùng `magoc`), cột `kichco` = size, `soluongsanpham` = tồn kho của size đó, `danhmuc`, `tensanpham`, `hinhanh`. Đây là số mà trang **Quản lý size** xem/sửa, giỏ hàng dùng để kiểm tra/trừ khi bán, Flash Sale cộng theo `magoc` |
| `khohang` | Sổ kho ghi song song bằng code Java. **Chỉ dùng để đối chiếu lệch số liệu** (ghi chú), không cộng vào tồn kho - tránh nhân đôi |
| `nguoidung` | Bản sao của `nguoiban` do trigger đồng bộ cho trang bán hàng - **không đọc** |
- **Mẫu sản phẩm** = `magoc` (mã gốc; thiếu `magoc` thì dùng `masanpham`). Mỗi mẫu là 1 dòng của bảng, các size là các cột.
- **Phụ kiện** (`danhmuc = 'Phụ kiện'`, `kichco = 'FREE'`) không có size và đã có tab riêng nên **không** nằm trong bảng đồng phục (giống `nguoibandao.sp()` / Flash Sale).
- Không có bảng danh mục / bảng size riêng: danh mục và size được **tự nhận từ chính dữ liệu**, không cố định danh sách.
- **Đội bóng / CLB: database không có cột này** (chỉ nằm trong tên sản phẩm) nên không làm bộ lọc theo đội bóng - không tự suy luận từ tên.

## 3. Luồng hoạt động
1. Servlet `/tonghopdongphuc` (guard QUANLY) trả trang JSP; JS gọi `GET /tonghopdongphuc?ajax=data&q=&danhmuc=&size=&tinhtrang=`.
2. DAO chạy **2 câu SELECT** (không JOIN, mỗi dòng `nguoiban` đọc đúng 1 lần), phần gộp/lọc/tính thẻ làm trong Java (`TongHopDongPhucTinhToan`).
3. JSON gồm: danh sách size (cột), danh mục, thẻ thống kê, các dòng (mảng số lượng theo size), dòng tổng cộng, ghi chú dữ liệu.
4. Đổi bộ lọc -> gọi lại GET; thẻ + bảng + dòng tổng cộng **tính lại trên danh sách đang lọc**, không tải lại trang.

## 4. Bảng và thẻ thống kê
- **Bảng ma trận**: mỗi dòng = 1 mẫu; cột = các size thực tế, sắp xếp XXS, XS, S, M, L, XL, 2XL/XXL, 3XL/XXXL, size số (36, 38, 40...), FREE, "Chưa ghi size". Cột không đổi khi lọc.
  - Số **> 0** (nền vàng nhạt) = còn hàng; **0** (xám) = có dòng size đó nhưng hết hàng; **–** = mẫu này **không có** size đó (khác với 0).
  - Cột **Tổng** = tổng các size của mẫu; hàng **Tổng cộng** cuối bảng = tổng từng size của các dòng đang hiển thị. Sticky header + sticky hàng tổng + cột sản phẩm cố định khi cuộn ngang. Có ảnh thumbnail nhỏ.
- **Thẻ** (tính trên danh sách đang lọc):
  | Thẻ | Công thức |
  |---|---|
  | Tổng số mẫu sản phẩm | số mẫu (`magoc`) duy nhất |
  | Tổng số lượng tồn kho | tổng `soluongsanpham` của các size các mẫu đang hiển thị |
  | Size đang có hàng | số **biến thể (mẫu x size)** có số lượng > 0 (kèm "x loại size còn hàng": số cột size có tổng > 0) |
  | Size hết hàng | số biến thể có dòng nhưng số lượng <= 0 (kèm "y loại size hết hàng") |
  | Size nhiều nhất | size có tổng lớn nhất; nhiều size bằng nhau thì liệt kê đủ; chưa có size nào còn hàng thì "—" |
- Lưu ý cách hiểu "size đang có hàng / hết hàng": đếm theo **biến thể (mẫu x size)** vì đây là con số hữu ích khi kiểm kho (vd Barcelona hết S và XXL); số theo "loại size" (cột) hiện ở dòng chú thích dưới thẻ.

## 5. Bộ lọc
Tìm kiếm (tên / mã gốc / mã từng biến thể, không phân biệt hoa thường và dấu), danh mục, size, tình trạng. **Khi chọn size, tình trạng còn hàng / hết hàng được xét theo size đó** (có dòng gợi ý); không chọn size thì xét theo tổng của mẫu (còn hàng = có ít nhất 1 size > 0; hết hàng = tổng = 0). Nút **Xóa bộ lọc**.

## 6. Truy vấn (chỉ SELECT) - `TongHopDongPhucDAO`
```sql
SELECT masanpham, magoc, tensanpham, hinhanh, danhmuc, kichco, soluongsanpham
FROM nguoiban WHERE ISNULL(danhmuc, '') <> ?;        -- ? = 'Phụ kiện' (PreparedStatement)

SELECT masanpham, SUM(ISNULL(soluongton, 0)) AS ton FROM khohang GROUP BY masanpham;   -- chỉ để đối chiếu
```
Công thức: **tổng tồn của mẫu** = tổng số lượng các size của mẫu; **tổng tồn của size** = tổng số lượng size đó trên các mẫu đang hiển thị; size được chuẩn hóa `TRIM + UPPER` ("xl " = "XL"). Mỗi dòng `nguoiban` cộng đúng một lần.

## 7. Vấn đề phát hiện trong dữ liệu / cấu trúc (không tự sửa)
Hiện trong khung **"Ghi chú dữ liệu"** của trang (chỉ hiện khi có):
1. **`nguoiban` và `khohang` có thể lệch**: code chỉ đồng bộ kho khi **tăng** số lượng (trang Quản lý size giảm số lượng thì `khohang` không giảm theo); mỗi size cũng có thể thiếu bản ghi kho. Trang dùng `nguoiban` (số đang dùng để bán) và báo số dòng lệch. Danh sách chi tiết: PHẦN 19 khối 6.
2. Dòng chưa có số lượng (`soluongsanpham` NULL): tính là 0, không tự điền số.
3. Số lượng âm: hiển thị và cộng đúng như database.
4. Cặp (mẫu, size) có nhiều hơn 1 dòng (cột `magoc` + `kichco` không có ràng buộc duy nhất): số lượng cộng gộp.
5. Dòng chưa ghi size: nằm ở cột "Chưa ghi size" để tổng vẫn đúng.
6. Mỗi mẫu có thể chỉ có một phần các size (ô "–"); không có bảng size chuẩn nên không biết mẫu "đáng lẽ" có size nào.

## 8. File
**Mới:** `HoangThanhSon/servlet/TongHopDongPhucServlet.java` (`/tonghopdongphuc`, chỉ GET), `HoangThanhSon/modeldao/TongHopDongPhucDAO.java`, `HoangThanhSon/util/TongHopDongPhucTinhToan.java` (gộp / lọc / thống kê thuần), `HoangThanhSon/model/BienTheSize.java`, `HoangThanhSon/model/TongHopDongPhuc.java`, `web/view/tonghopdongphuc.jsp`, `web/css/lodi-tonghop.css`, `web/js/lodi-tonghop.js` (+ bản sao trong `HoangThanhSon/view|css|js/`), file hướng dẫn này, PHẦN 19 trong `datn_final_gop.sql`.
**Sửa:** thêm 1 dòng tab "Tổng hợp đồng phục" vào thanh tab của 5 trang Quản lý sản phẩm (`nguoiban`, `quanlyphukien`, `quanlyflashsale`, `quanlynhaphang`, `quanlykhieunai`; + bản sao); đổi 2 hàm của `BaoCaoDonHangDAO` (cùng tác giả) từ private sang package-private để dùng chung cơ chế chỉ đọc. Không sửa servlet/DAO/JSP nghiệp vụ nào khác, không sửa `AdminGuard`.

## 9. Chỉ đọc - bảo vệ ở backend
Servlet chỉ có `doGet` (POST/PUT/DELETE trả 405), API trả 401 nếu không phải QUANLY; DAO chỉ chạy 2 câu SELECT cố định và chặn mọi từ khóa ghi (`chiChoPhepSelect`); kết nối `setReadOnly(true)`, luôn `rollback`, trả kết nối về trạng thái cũ; tham số tìm kiếm không đi vào SQL (lọc trong Java); lỗi SQL chỉ ghi log server, giao diện nhận thông báo chung. Trang không có form và không có nút thêm / sửa / xóa / nhập kho / điều chỉnh.

## 10. Đã kiểm thử
- **Tính toán** (gộp theo mẫu + size, lọc, thẻ, dòng tổng) so với bộ đếm độc lập viết lại bằng Python: 18 truy vấn trên bộ dữ liệu tính tay + **700 truy vấn ngẫu nhiên** (361 biến thể, 96 mẫu; có NULL, âm, trùng size, size lạ, thiếu magoc...): khớp 100%; tổng bảng = cộng thẳng `soluongsanpham` (3052 = 3052, không nhân đôi). Kỳ vọng cộng tay: 9 mẫu, tồn 106, 25 biến thể còn / 5 hết, size nhiều nhất M = 31.
- **PHẦN 19** chạy trên dữ liệu mẫu cho cùng số liệu (parse T-SQL hợp lệ, không có lệnh ghi).
- **Tomcat thật**: phân quyền, trang + tab + sidebar, số liệu, lọc, dữ liệu rỗng, tham số sai, DB lỗi (không lộ chi tiết), POST/PUT/DELETE 405, 0 lệnh ghi, không commit, không rò kết nối, dữ liệu giữ nguyên; các chức năng cũ (hồ sơ khách hàng, báo cáo đơn hàng, trang Quản lý sản phẩm) vẫn đạt.
- **Giao diện JS (jsdom)**: thẻ, bảng, ô còn / hết / không có, dòng tổng, lọc + debounce, loading / empty / error / thử lại / 401, escape XSS, đua dữ liệu.
