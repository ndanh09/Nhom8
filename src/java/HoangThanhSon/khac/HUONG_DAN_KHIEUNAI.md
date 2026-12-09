# Chức năng Quản lý khiếu nại đơn hàng

## Cài đặt
1. SQL đã gộp vào file tổng `datn.sql` (phần "QUẢN LÝ KHIẾU NẠI ĐƠN HÀNG", từ dòng 1289 đến hết file). Không có file
   migration riêng.
   - Dựng DB mới: chạy cả `datn.sql`.
   - DB đang có dữ liệu: KHÔNG chạy cả file (phần đầu xóa hết rồi tạo lại). Chỉ chọn từ dòng 1289 đến hết file rồi chạy;
     phần này chỉ thêm bảng `khieunai` và 2 bảng phiếu nhập hàng (`phieunhap`, `phieunhap_chitiet`, xem
     `HUONG_DAN_NHAPHANG.md`), không đụng dữ liệu cũ, chạy lại nhiều lần vẫn an toàn.
2. NetBeans: Clean and Build, chạy lại Tomcat.

## Luồng sử dụng
- Khách: trang "Đơn hàng của bạn" > nút **Khiếu nại** ở đơn có sản phẩm đang giao / đã giao / đã nhận (hoặc nút
  "Khiếu nại của tôi" ở đầu trang) > `/khieunaiservlet`: chọn đơn, (tuỳ chọn) chọn sản phẩm, chọn loại, nhập nội dung
  (10-1000 ký tự), (tuỳ chọn) đính kèm 1 ảnh minh chứng. Cuối trang có danh sách khiếu nại của mình kèm trạng thái
  và phản hồi của cửa hàng.
- Quản lý (vai trò QUANLY): vào "Quản lý sản phẩm", bấm tab **Khiếu nại đơn hàng** (cạnh "Áo đấu", "Phụ kiện" và "Nhập hàng") >
  `/quanlykhieunai`. Mục "Quản lý sản phẩm" trên menu vẫn sáng. Vai trò ADMIN, vận chuyển và khách không
  vào được (bị chuyển về trang đăng nhập / trang chủ của vai trò đó).

## Trang quản lý có
- 5 thẻ thống kê (tổng, chờ xử lý, đang xử lý, đã giải quyết, từ chối), bấm vào để lọc nhanh.
- Lọc: từ khóa (mã KN00012, mã đơn ORD-12, email, tên, SĐT, sản phẩm, nội dung), loại, trạng thái, khoảng ngày gửi.
  Khiếu nại chưa xử lý được xếp lên đầu.
- Nút **Xử lý / Xem**: mở cửa sổ gồm thông tin khách và đơn, nội dung + ảnh khách gửi, các dòng sản phẩm của đơn
  (dòng bị khiếu nại được tô đậm) và form xử lý: trạng thái (Đang xử lý / Đã giải quyết / Từ chối), hướng xử lý
  (Hoàn tiền / Đổi hàng / Tặng mã giảm giá / Giải thích, không áp dụng), phản hồi cho khách.

## Quy tắc
- Điều kiện gửi: đơn của chính khách; đơn có ít nhất 1 sản phẩm đang giao (1), đã giao chờ xác nhận (4) hoặc đã nhận (2);
  mỗi đơn chỉ có 1 khiếu nại chưa xử lý xong tại một thời điểm.
- Vòng đời: Chờ xử lý > Đang xử lý > Đã giải quyết | Từ chối. Hai trạng thái cuối là kết thúc, không sửa nữa.
  Đã giải quyết bắt buộc chọn hướng xử lý và có phản hồi (từ 5 ký tự); Từ chối bắt buộc có phản hồi (lý do).
- Khiếu nại chỉ GHI NHẬN hướng xử lý, không tự đổi trạng thái đơn hay hoàn kho. Cần hoàn tiền / đổi hàng thật thì xử lý
  đơn ở "Cập nhật trạng thái đơn hàng".
- Tên sản phẩm bị khiếu nại được lưu sẵn trong khiếu nại; xóa đơn hàng thì khiếu nại của đơn đó xóa theo.

## File
- model/KhieuNai.java
- modeldao/KhieuNaiDAO.java
- servlet/KhieuNaiServlet.java (khách), QuanLyKhieuNaiServlet.java (quản lý)
- view/khieunai.jsp, quanlykhieunai.jsp (bản chạy thật ở web/view)
- Sửa nhỏ: web/view/donhang.jsp (nút Khiếu nại), web/view/nguoiban.jsp, quanlyphukien.jsp và quanlynhaphang.jsp (thêm tab Khiếu nại đơn hàng),
  BuiDuyKhanh/util/AdminGuard.java (chú thích); các bản sao trong src/java/<người>/view được đồng bộ.
