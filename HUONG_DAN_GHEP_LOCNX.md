# Bản ghép: thiết kế màu áo + nhà phân phối + chọn màu quần tất + áo 3D theo màu thiết kế

Tất cả chức năng mới chạy ở luồng QUANLY = locnxth08880@gmail.com (AdminGuard.kiemTraQuanLy).

## Chạy SQL (SQL Server, chạy theo thứ tự, đều chạy lại được)
1. thietkemau_TONG.sql        (thiết kế màu áo: bảng, cột matkmau/phimau/motamau/trangthaimau/ghichumau, áo nền)
2. migration_nhaphanphoi.sql  (nhà phân phối, gắn với kho hàng / phiếu nhập)
Nếu DB bạn đã chạy migration_phi_van_chuyen.sql, migration_bo_shipper.sql... thì giữ nguyên, không chạy lại.

## Menu QTV (đăng nhập locnxth08880@gmail.com)
- Thiết kế màu áo (/quanlythietkemauao): duyệt / từ chối đơn áo thiết kế
- Nhà phân phối (/quanlynhaphanphoi)
- In áo theo yêu cầu (/quanlyinan), Báo cáo font chữ & mẫu in (/baocaofontin)

## Khách hàng
- Menu "Thiết kế màu áo" (/thietkemauao): nút "Xem áo 3D theo màu thiết kế" (màu đang chọn),
  nút "Xem 3D" trên từng thiết kế đã lưu, và trong giỏ/đơn hàng.
- Xem 3D cần internet (nạp Three.js từ CDN như chức năng Xem áo 3D cũ).

## Giữ nguyên từ bản gốc
Bỏ shipper, phí vận chuyển theo khu vực, trạng thái "Đã xác nhận", Xem áo 3D in tên/số.

## Thêm cho Bùi Duy Khánh (ADMIN): Xem thiết kế áo đã lưu + lịch sử thiết kế
Menu trái (đăng nhập tài khoản ADMIN): "Lịch sử thiết kế áo" -> /lichsuthietke (chỉ xem, không cần chạy thêm SQL).
- Tab "Thiết kế đã lưu": danh sách thiết kế màu áo khách đã lưu (hình áo, HEX từng bộ phận, logo, số lần đặt, trạng thái), lọc/tìm kiếm, xem lớn + Xem 3D.
- Tab "Lịch sử thiết kế đã thực hiện": các lần khách đặt mua áo thiết kế (kết quả duyệt, lý do từ chối, trạng thái đơn, thành tiền), lọc/tìm kiếm.
- File riêng trong BuiDuyKhanh: model/LichSuThietKe.java, model/LichSuDonThietKe.java, modeldao/LichSuThietKeDAO.java, servlet/LichSuThietKeServlet.java, view/lichsuthietke.jsp (+ web/view/lichsuthietke.jsp).

## Thêm cho khách: Lịch sử thiết kế đã thực hiện
Trang Thiết kế màu áo (/thietkemauao), dưới "Thiết kế của tôi": khu "Lịch sử thiết kế đã thực hiện" liệt kê các lần khách ĐÃ ĐẶT MUA áo thiết kế
(hình áo lúc đặt, mã đơn, size, số lượng, thành tiền, kết quả duyệt, lý do từ chối, trạng thái đơn, nút Xem 3D, link Xem đơn hàng). Chỉ hiện đơn của chính khách đăng nhập.

## Thêm cho Bùi Duy Khánh (ADMIN): Video giới thiệu sản phẩm
Menu trái (ADMIN): "Video giới thiệu" -> /quanlyvideo. Khách xem ở trang chủ / sản phẩm / chi tiết sản phẩm và trang /video.
SQL: bảng videosp, videosp_sanpham (đã có trong sql_con_thieu_thietke_nhaphanphoi.sql, PHẦN 3). Xem HUONG_DAN_VIDEO.md.

## Thêm: Quà tặng kèm + Kiểm tra bố cục & vùng in (luồng QUANLY = locnxth08880@gmail.com)
SQL: PHẦN 4 (quatangkem, donhang_quatangkem) và PHẦN 5 (kiemtrabocuc) trong sql_con_thieu_thietke_nhaphanphoi.sql.
- Quà tặng kèm: menu "Quản lý quà tặng kèm" -> /quanlyquatang. Tạo quà, tồn kho, ngưỡng số áo / giá trị đơn, ngày áp dụng, bật/tắt.
  Khách thấy quà ở Giỏ hàng + bước Thanh toán; mỗi đơn đủ điều kiện nhận 1 quà (trừ tồn kho trong cùng giao dịch đặt đơn);
  quà hiện ở Đơn hàng và Hóa đơn. Đơn cũ không được thêm quà ngược lại. Xem HUONG_DAN_QUATANGKEM.txt.
- Kiểm tra bố cục & vùng in: menu "Kiểm tra bố cục & vùng in" -> /kiemtrabocuc (cũng có ở thanh tab QLSP và link ở trang Thiết kế màu áo).
  Xem HUONG_DAN_KIEMTRA_BOCUC.md.

## Thêm: Báo cáo đánh giá không phù hợp + cảnh cáo / khóa tài khoản (luồng ADMIN)
SQL: PHẦN 6 trong sql_con_thieu_thietke_nhaphanphoi.sql (baocao_danhgia, lichsu_vipham, thongbao_khachhang). Xem HUONG_DAN_BAOCAO_DANHGIA.md.
- Khách: nút "Báo cáo đánh giá không phù hợp" ở mục Đánh giá của trang chi tiết sản phẩm; chuông thông báo trên menu + trang /thongbao.
- ADMIN (Khánh): menu "Báo cáo đánh giá" (/quanlybaocaodanhgia) và "Tài khoản vi phạm" (/quanlycanhcao): xác nhận vi phạm / từ chối, đủ 3 lần cảnh cáo thì tự khóa, có mở khóa.
- Đánh giá vi phạm hiện đỏ + nhãn cảnh báo, không tính vào điểm sao (trang sản phẩm, Top yêu thích, thống kê admin).

## Thêm: Xuất lịch sử đơn hàng ra Excel (khách hàng)
Trang Đơn hàng của khách có nút "Xuất lịch sử Excel" -> /xuatlichsudonhang (chỉ xuất đơn của chính khách đang đăng nhập, không cần SQL).
Dùng Apache POI: 12 jar đã nằm trong web/WEB-INF/lib và đã được đăng ký trong nbproject (project.properties, project.xml, build-impl.xml).
-> Sau khi mở project trong NetBeans: Clean and Build (nếu NetBeans báo thiếu jar, bấm chuột phải project -> Resolve Reference Problems / kiểm tra thư mục web/WEB-INF/lib có đủ file).
Xem HUONG_DAN_XUAT_EXCEL.txt. Bài kiểm tra nhanh: test/ExcelExportSmokeTest.java.
