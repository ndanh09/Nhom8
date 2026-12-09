# BÁO CÁO TỶ LỆ ĐƠN HÀNG (Hoàng Thanh Sơn) - chỉ xem (read-only)

## 1. Dùng như thế nào
- Đăng nhập tài khoản **QUANLY** (luồng Quản lý sản phẩm, vd `locnxth08880@gmail.com` / `admin123`) -> menu bên trái **"Báo cáo tỷ lệ đơn hàng"** (`/baocaotyledonhang`).
- Chọn **Theo ngày / tuần / tháng / quý / năm** -> bấm **Áp dụng**. Nút **Làm mới báo cáo** tải lại đúng bộ lọc đã áp dụng. Lỗi thì có nút **Thử tải lại**.
- Không cần chạy SQL nào: chức năng này chỉ đọc dữ liệu, KHÔNG thay đổi database. Cuối file `datn_final_gop.sql` có thêm **PHẦN 18** gồm các câu SELECT để tự đối chiếu số liệu (không bắt buộc, không có lệnh ghi); PHẦN 17 (hồ sơ khách hàng) giữ nguyên.
- Chỉ vai trò QUANLY vào được (đúng luồng Quản lý sản phẩm). Giao diện dùng đúng khung và bảng màu của các trang Quản lý sản phẩm (nền be, viền vàng, nút / đầu bảng đen - vàng, font tiêu đề của website, breadcrumb + nút Quay lại); màu xanh lá / đỏ / cam / xanh dương chỉ dùng làm điểm nhấn cho từng nhóm trạng thái. ADMIN / khách hàng bị chặn cả trang lẫn API. Không đổi phân quyền hiện có.

## 2. Dữ liệu dùng để thống kê (đã đọc từ SQL + source, không đoán)
| Thành phần | Thực tế trong hệ thống |
|---|---|
| Đơn hàng | `donhang.madonhang` (khóa chính). **Ngày tạo đơn = `donhang.ngaydat`** |
| Trạng thái đơn | Nằm ở bảng **`trangthai`** - mỗi đơn có NHIỀU dòng (mỗi sản phẩm/size 1 dòng, nối bằng `trangthai.madonhang`), trạng thái là cột `tinhtrang` của từng dòng |
| `donhang.trangthai` | KHÔNG phải trạng thái đơn: là cờ **khóa / mở khóa đơn** của Quản lý đơn hàng ("Đang hoạt động" / "Đã khóa") nên không dùng để phân loại |

Mã `tinhtrang` (theo `CapNhatTrangThaiDAO`, `TrangThaiDAO`, `VanChuyenDAO`, `ChatbotLive`): **0** Chờ xác nhận, **1** Đang giao, **4** Đã giao (chờ khách xác nhận), **2** Đã nhận, **3** Hủy / Hoàn trả.

## 3. Bảng đối chiếu trạng thái -> nhóm thống kê
| Nhóm | Điều kiện áp cho MỖI ĐƠN (xét tất cả dòng `tinhtrang` của đơn) |
|---|---|
| **Thành công** | Mọi dòng chưa hủy đều = 2 (Đã nhận), và có ít nhất 1 dòng |
| **Lỗi** | **Không có** - hệ thống không có trạng thái "lỗi" nào cho đơn hàng => luôn 0 (xem mục 6) |
| **Đã hủy** | TẤT CẢ các dòng đều = 3 (Hủy / Hoàn trả) |
| **Đang xử lý** | Còn ít nhất 1 dòng ở 0, 1 hoặc 4 |
| **Khác** | Đơn không có dòng nào trong `trangthai`, hoặc có dòng `tinhtrang` NULL / ngoài 0-4 |

Đây là cùng cách suy ra trạng thái đơn mà `KiemTraChatLuongDAO` / `TrangThaiDAO` đang dùng (đơn chỉ coi là hủy khi mọi dòng đều hủy). Mỗi đơn rơi vào **đúng một** nhóm nên tổng các nhóm = tổng số đơn.

## 4. Công thức
- Tổng số đơn = số `madonhang` DUY NHẤT có `ngaydat` trong khoảng đã chọn.
- Tỷ lệ nhóm = số đơn của nhóm / tổng số đơn x 100%, làm tròn 1 chữ số thập phân (tổng các nhóm có thể lệch tối đa vài phần mười do làm tròn).
- Tổng = 0 => mọi tỷ lệ = 0%, không chia cho 0.
- Khoảng thời gian luôn là **[bắt đầu bao gồm, kết thúc không bao gồm)**, múi giờ Việt Nam: ngày = 00:00 -> trước 00:00 hôm sau; tuần = Thứ Hai -> Chủ nhật (tuần ISO); tháng; quý (Q1 T1-T3 ... Q4 T10-T12); năm.
- Trục biểu đồ cột: Ngày -> theo giờ (24 cột); Tuần -> theo ngày (7); Tháng -> theo ngày (28-31); Quý -> theo tháng (3); Năm -> theo tháng (12).

## 5. Truy vấn thống kê (chỉ SELECT) - `BaoCaoDonHangDAO`
```sql
WITH dong AS (
  SELECT d.madonhang, d.ngaydat,
         COUNT(t.matrangthai) AS so_dong,
         SUM(CASE WHEN t.tinhtrang = 0 THEN 1 ELSE 0 END) AS n0,
         SUM(CASE WHEN t.tinhtrang = 1 THEN 1 ELSE 0 END) AS n1,
         SUM(CASE WHEN t.tinhtrang = 2 THEN 1 ELSE 0 END) AS n2,
         SUM(CASE WHEN t.tinhtrang = 3 THEN 1 ELSE 0 END) AS n3,
         SUM(CASE WHEN t.tinhtrang = 4 THEN 1 ELSE 0 END) AS n4
  FROM donhang d
  LEFT JOIN trangthai t ON t.madonhang = d.madonhang
  WHERE d.ngaydat >= ? AND d.ngaydat < ?
  GROUP BY d.madonhang, d.ngaydat            -- 1 dòng / đơn => KHÔNG đếm trùng dù đơn có nhiều dòng
), pl AS (
  SELECT <cột thời gian> AS cot,             -- DATEPART(HOUR,ngaydat) | DATEDIFF(DAY,?,ngaydat) | DATEDIFF(MONTH,?,ngaydat)
         CASE WHEN so_dong = 0 THEN 'KHAC'
              WHEN n0+n1+n2+n3+n4 <> so_dong THEN 'KHAC'
              WHEN n3 = so_dong THEN 'HUY'
              WHEN n0+n1+n4 > 0 THEN 'DANG_XU_LY'
              ELSE 'THANH_CONG' END AS nhom
  FROM dong
)
SELECT cot, nhom, COUNT(*) AS so FROM pl GROUP BY cot, nhom;
```
Hai truy vấn phụ: `SELECT MIN(YEAR(ngaydat)), MAX(YEAR(ngaydat)) FROM donhang ...` (danh sách năm) và `SELECT COUNT(*) FROM trangthai WHERE madonhang IS NULL` (cảnh báo dữ liệu cũ).

### Tự đối chiếu số liệu trên giao diện bằng SSMS (cũng nằm trong PHẦN 18 của `datn_final_gop.sql`)
```sql
DECLARE @tu DATETIME = '2026-11-01', @den DATETIME = '2026-12-01';   -- đổi theo khoảng đang xem (đầu bao gồm, cuối không bao gồm)
WITH dong AS (
  SELECT d.madonhang, COUNT(t.matrangthai) AS so_dong,
         SUM(CASE WHEN t.tinhtrang = 0 THEN 1 ELSE 0 END) AS n0, SUM(CASE WHEN t.tinhtrang = 1 THEN 1 ELSE 0 END) AS n1,
         SUM(CASE WHEN t.tinhtrang = 2 THEN 1 ELSE 0 END) AS n2, SUM(CASE WHEN t.tinhtrang = 3 THEN 1 ELSE 0 END) AS n3,
         SUM(CASE WHEN t.tinhtrang = 4 THEN 1 ELSE 0 END) AS n4
  FROM donhang d LEFT JOIN trangthai t ON t.madonhang = d.madonhang
  WHERE d.ngaydat >= @tu AND d.ngaydat < @den GROUP BY d.madonhang)
SELECT CASE WHEN so_dong = 0 OR n0+n1+n2+n3+n4 <> so_dong THEN 'KHAC' WHEN n3 = so_dong THEN 'HUY'
            WHEN n0+n1+n4 > 0 THEN 'DANG_XU_LY' ELSE 'THANH_CONG' END AS nhom, COUNT(*) AS so_don
FROM dong GROUP BY CASE WHEN so_dong = 0 OR n0+n1+n2+n3+n4 <> so_dong THEN 'KHAC' WHEN n3 = so_dong THEN 'HUY'
            WHEN n0+n1+n4 > 0 THEN 'DANG_XU_LY' ELSE 'THANH_CONG' END;
SELECT COUNT(*) AS tong_don FROM donhang WHERE ngaydat >= @tu AND ngaydat < @den;   -- phải bằng tổng các nhóm ở trên
```

## 6. Vấn đề phát hiện trong hệ thống (không tự sửa module khác)
1. **Không có trạng thái "lỗi" cho đơn hàng.** Vòng đời chỉ có 0-1-4-2 (và 3 = hủy). Chỉ có "Thất bại" ở bảng `thanhtoan_online`, nhưng đó là trạng thái của *giao dịch thanh toán*, không đổi `tinhtrang` của đơn nên không tự gán sang "đơn lỗi". Vì vậy thẻ **Đơn lỗi luôn = 0**, biểu đồ "Phân loại đơn lỗi" không làm (đúng yêu cầu: không đủ dữ liệu thì không bắt buộc). Nếu nhóm muốn tính thêm vào "lỗi" (vd đơn có giao dịch online "Thất bại"), chỉ cần quyết định nghiệp vụ rồi sửa điều kiện trong `BaoCaoDonHangDAO` - báo mình làm.
2. **Hủy và hoàn trả dùng chung mã 3** nên không tách riêng được (thẻ ghi "Gồm đơn hủy và đơn hoàn trả").
3. **Hủy / hoàn trả MỘT PHẦN**: đơn có dòng hủy và dòng đã nhận (vd `[2,3]`) được tính **thành công**; còn dòng chờ/đang giao thì tính **đang xử lý** (khớp cách module Lương / Kiểm tra chất lượng đang tính).
4. Dòng `trangthai` có `madonhang` NULL (dữ liệu cũ, không thuộc đơn nào) không tính được vào báo cáo; nếu có sẽ hiện ghi chú vàng trên trang.
5. `donhang.ngaydat` mặc định `GETDATE()` (giờ máy chủ SQL) - báo cáo giả định máy chủ SQL chạy giờ Việt Nam; các mốc ngày/tuần/tháng được tính theo giờ Việt Nam.
6. Đơn bị **khóa** (`donhang.trangthai = 'Đã khóa'`) vẫn được thống kê theo `tinhtrang` (khóa chỉ là cờ quản lý, không phải trạng thái đơn).
7. Bảng `donhang` chưa có index theo `ngaydat` nên truy vấn quét bảng; với vài chục nghìn đơn vẫn nhanh. Module chỉ-đọc không được tạo index nên mình không thêm.

## 7. File
**Mới:** `HoangThanhSon/servlet/BaoCaoTyLeDonHangServlet.java` (`/baocaotyledonhang`, chỉ GET), `HoangThanhSon/modeldao/BaoCaoDonHangDAO.java` (DAO thống kê riêng, chỉ SELECT), `HoangThanhSon/model/BaoCaoTyLeDonHang.java`, `HoangThanhSon/util/KhoangThoiGianBaoCao.java` (tính khoảng thời gian giờ VN), `web/view/baocaotyledonhang.jsp`, `web/css/lodi-baocao.css`, `web/js/lodi-baocao.js` (+ bản sao trong `HoangThanhSon/view|css|js/`), file hướng dẫn này.
**Sửa:** chỉ thêm 1 dòng menu "Báo cáo tỷ lệ đơn hàng" (hiện với vai trò QUANLY) vào sidebar của 27 trang quản trị (+ bản sao). Không sửa servlet/DAO/JSP nghiệp vụ nào khác, không sửa `AdminGuard`.

## 8. Chỉ đọc - bảo vệ ở backend (không chỉ ẩn nút)
- Servlet chỉ có `doGet`; POST/PUT/DELETE trả 405. API trả 401 nếu không phải QUANLY.
- DAO chỉ chạy các câu SELECT/WITH cố định; hàm `chiChoPhepSelect` chặn mọi câu có INSERT/UPDATE/DELETE/MERGE/EXEC/DDL/INTO hoặc nhiều câu lệnh.
- Kết nối `setReadOnly(true)`, chạy trong transaction và LUÔN `rollback` (không bao giờ commit), rồi trả kết nối về trạng thái ban đầu.
- Tham số lọc được kiểm tra chặt (ngày ISO, năm 2000-2100, tuần 1..52/53, tháng 1-12, quý 1-4) và đi vào SQL qua tham số `?`.
- Lỗi SQL / kết nối chỉ ghi log server; giao diện chỉ nhận "Không thể tải báo cáo lúc này...". Không lộ thông tin kết nối.
- Không dùng tài khoản DB riêng chỉ-SELECT vì dự án dùng chung 1 DataSource (`jdbc/datn`); nếu muốn, tạo thêm 1 user chỉ có quyền SELECT trên `donhang`, `trangthai` rồi cấu hình DataSource riêng cho module này.

## 9. Đã kiểm thử
- SQL chạy trên dữ liệu mẫu (16 đơn tính tay + 3000 đơn ngẫu nhiên, đủ ca: nhiều dòng/đơn, đơn rỗng, NULL, mã lạ, hủy một phần, biên 00:00 và 23:59:59.999) và đối chiếu 26 khoảng thời gian ngày/tuần/tháng/quý/năm với bộ đếm độc lập: **khớp 100%**; tổng nhóm = số đơn duy nhất.
- Tính khoảng thời gian: 772 mốc (tuần ISO, tháng, quý, năm 2020-2030, năm nhuận, tuần 53) khớp lịch ISO.
- Chạy thật trên Tomcat: phân quyền, số liệu cả 5 chế độ, ngày không có đơn, tham số sai, DB lỗi, POST/PUT/DELETE, 0 lệnh ghi, không commit, không rò kết nối.
- Giao diện JS (jsdom): thẻ, doughnut, bar, tooltip, loading / empty / error / thử lại, 400 / 401, đua dữ liệu, thiếu Chart.js.
