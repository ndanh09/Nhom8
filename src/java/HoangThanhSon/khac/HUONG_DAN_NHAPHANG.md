# Quản lý nhập hàng (phiếu nhập) – phần của Hoàng Thanh Sơn

Chức năng nằm trong luồng **Quản lý sản phẩm**, là tab thứ 3: **Áo đấu | Phụ kiện | Nhập hàng | Khiếu nại đơn hàng** (địa chỉ `/quanlynhaphang`).

## Cài đặt (3 bước)

1. **Tạo bảng**: chạy `khac/migration_nhaphang.sql` trên database `datn` đang có dữ liệu (hoặc chọn `datn.sql` từ dòng 1289 đến hết file,
   phần đó thêm cả bảng khiếu nại lẫn 2 bảng phiếu nhập) (chỉ thêm 2 bảng
   `phieunhap`, `phieunhap_chitiet`, chạy nhiều lần vẫn an toàn). Nếu dựng DB mới bằng `datn.sql` thì không cần
   chạy file này vì `datn.sql` bản mới đã có sẵn.
2. **Clean and Build** project trong NetBeans (build cũ còn nằm trong thư mục `build/`, không Clean thì có thể chạy nhầm bản cũ).
3. **Run** lại web, đăng nhập tài khoản **QUANLY** (hoặc **ADMIN**) -> Quản lý sản phẩm -> tab **Nhập hàng**.
   ADMIN vào qua menu Quản lý phụ kiện -> tab Nhập hàng.

## Cách dùng

* **Lập phiếu**: nhập nhà cung cấp, ngày nhập, rồi thêm từng dòng: chọn sản phẩm -> chọn **size** -> ghi **mô tả** ->
  số lượng -> giá nhập. Bấm *Lập phiếu nhập*. Mỗi dòng là 1 size của 1 sản phẩm (phụ kiện thì size FREE).
  Mô tả và giá nhập được điền sẵn theo lần nhập gần nhất (sửa tự do); mô tả là **bắt buộc**.
* **Xem phiếu**: bấm *Chi tiết* ở từng phiếu để thấy từng dòng với size, mô tả, số lượng, giá nhập, thành tiền.
  Có tìm kiếm (mã phiếu, nhà cung cấp, mã/tên/mô tả sản phẩm) và lọc theo trạng thái, khoảng ngày nhập.
* **Hủy phiếu**: bấm *Hủy phiếu* -> phiếu chuyển "Đã hủy" và số lượng đã cộng bị trừ lại khỏi kho. Nếu hàng của phiếu đã
  bán/xuất (tồn hiện tại ít hơn số đã nhập) thì hệ thống **không cho hủy** để kho không bị âm.
  Phiếu không sửa được (sai thì hủy rồi lập lại), để lịch sử nhập hàng luôn đúng.

## Tác động lên dữ liệu khi lập / hủy phiếu (chạy trong 1 transaction, lỗi là hoàn tác hết)

* `nguoiban.soluongsanpham` của đúng dòng size đó được cộng (trạng thái "Hết hàng" tự chuyển "Còn hàng"; "Ngừng bán" giữ nguyên).
  Trigger của `nguoiban` tự đồng bộ sang `nguoidung`.
* `khohang` của sản phẩm đó cộng `soluongnhap` và `soluongton`, cập nhật nhà cung cấp, ngày nhập kho (chưa có dòng kho thì tạo).
  Nên trang Quản lý kho hàng, Quản lý size, Quản lý phụ kiện luôn khớp số liệu.
* Phiếu lưu **tên sản phẩm, size, mô tả** tại thời điểm nhập; đổi tên hay xóa sản phẩm sau này không làm hỏng phiếu cũ.
* Nút *Nhập thêm* cũ ở trang Quản lý kho hàng / Phụ kiện vẫn chạy như trước nhưng **không tạo phiếu**; muốn có chứng từ thì nhập bằng tab Nhập hàng.

## Phân quyền

Chỉ **ADMIN** và **QUANLY** vào được (`AdminGuard.kiemTraAdminHoacQuanLy`, cả GET lẫn POST). Khách hàng và các vai trò khác
(vận chuyển) không thấy tab, gõ thẳng địa chỉ sẽ bị chuyển về trang đăng nhập / trang chủ vai trò của họ.

## Các file

Thêm mới (thư mục `src/java/HoangThanhSon/`):

| File | Vai trò |
|---|---|
| `model/PhieuNhap.java`, `model/PhieuNhapChiTiet.java`, `model/SanPhamNhap.java` | Model phiếu, dòng phiếu, lựa chọn sản phẩm |
| `modeldao/PhieuNhapDAO.java` | Truy vấn + giao dịch lập/hủy phiếu, danh sách, thống kê |
| `servlet/QuanLyNhapHangServlet.java` | `/quanlynhaphang`: kiểm tra dữ liệu, lập phiếu, hủy phiếu |
| `view/quanlynhaphang.jsp` (+ bản chạy thật `web/view/quanlynhaphang.jsp`) | Giao diện |
| `khac/migration_nhaphang.sql`, `khac/HUONG_DAN_NHAPHANG.md` | SQL và tài liệu này |

Sửa nhỏ (chỉ thêm tab / chú thích):

* `web/view/nguoiban.jsp` + `src/java/NguyenDucAnh/view/nguoiban.jsp`: thêm tab "Nhập hàng".
* `web/view/quanlyphukien.jsp` + `src/java/HoangThanhSon/view/quanlyphukien.jsp`: thanh tab hiện cho cả ADMIN, thêm tab "Nhập hàng".
* `src/java/BuiDuyKhanh/util/AdminGuard.java`: chỉ cập nhật chú thích phân quyền.
* `datn.sql`: thêm 2 bảng ở cuối file.

## Giới hạn theo phiếu nhập (Quản lý sản phẩm không được vượt phiếu)

Phiếu nhập là chứng từ gốc. Class `modeldao/GioiHanNhapHang.java` kiểm tra:

* **Số lượng**: mỗi size chỉ được đặt tối đa bằng **tổng số lượng của size đó trên các phiếu "Hoàn tất"** (phiếu "Đã hủy" không tính).
  Phiếu nhập 100 thì đặt 99 hoặc 100 được, 101 bị chặn. Áp dụng ở: thêm sản phẩm (Quản lý sản phẩm), thêm/sửa size (Quản lý size),
  thêm/nhập thêm phụ kiện, nút *Nhập thêm* ở Quản lý kho hàng.
  Sản phẩm chưa có phiếu nào thì chỉ tạo được với số lượng 0, rồi lập phiếu ở tab Nhập hàng để có hàng.
  Sửa mà **không tăng** số lượng hiện tại thì vẫn cho (để hàng cũ chưa có phiếu không bị kẹt khi sửa các thông tin khác).
* **Giá bán**: không được thấp hơn **giá nhập cao nhất** trên các phiếu hoàn tất của sản phẩm (sửa giá chung ở Quản lý sản phẩm
  kiểm tra theo mọi size của sản phẩm). Áp dụng khi thêm/sửa sản phẩm, sửa size, thêm/sửa phụ kiện.
* **Lập phiếu**: giá nhập của một dòng không được cao hơn giá bán hiện tại của sản phẩm đó (phải nâng giá bán trước), để giá bán
  không bao giờ thấp hơn giá nhập.
* Nếu DB chưa có bảng phiếu nhập (chưa chạy `migration_nhaphang.sql`) thì không giới hạn gì.
