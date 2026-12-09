# Báo cáo mẫu áo & font chữ được sử dụng nhiều nhất (Lương Đức Anh)

Trang: **/baocaofontin** (menu ADMIN: "Báo cáo font chữ & mẫu in", ngay dưới "In áo theo yêu cầu";
cũng có tab "Báo cáo font & mẫu in" trong trang /quanlyinan). Quyền: **ADMIN** (cùng luồng In áo theo yêu cầu).
Chỉ đọc dữ liệu, **không cần chạy migration mới** (dùng cột đã có từ `migration_inan.sql`).

## Trang hiển thị gì
1. Thẻ nổi bật: **font chữ được dùng nhiều nhất** (kèm chữ mẫu vẽ đúng font).
2. 5 thẻ tổng: số áo đặt in, đã nhận hàng, doanh thu, phí in, áo hủy/hoàn trả (không tính).
3. Bảng **Font chữ** | bảng **Kiểu in (mẫu in)** | bảng **Mẫu áo** (kèm font hay dùng nhất của mẫu áo đó).
4. Lọc theo ngày mua; xếp theo số áo đặt in / đã nhận hàng / doanh thu.

## Số liệu thật - quy ước tính
Chỉ lấy từ bảng `trangthai` (đơn khách đã đặt), dòng có in = `tenin` hoặc `soin` khác NULL.
| Chỉ số | Cách tính |
|---|---|
| Số áo đặt in | mọi dòng in, trừ `tinhtrang = 3` (hủy / hoàn trả) |
| Đã nhận hàng | `tinhtrang = 2` |
| Doanh thu | `SUM(soluong * giaban)` của dòng `tinhtrang = 2` (giá đã gồm phí in) |
| Phí in | `SUM(soluong * phiin)` của dòng `tinhtrang = 2` |
| Áo hủy | `tinhtrang = 3`, chỉ để đối chiếu, không vào xếp hạng |

Font / màu / tên kiểu in lấy từ **bản chụp lúc đặt** (`trangthai.fontin`, `mauin`, `tenkieuin`), nên admin sửa/ẩn kiểu in
sau này không làm đổi số liệu đơn cũ. Font ghi hoa/thường/thừa khoảng trắng được gộp về một.
Ba bảng và các thẻ tổng cùng tính từ **một lần đọc DB** nên luôn khớp nhau.
Nếu đọc DB lỗi, trang báo lỗi rõ ràng (không hiện báo cáo rỗng gây hiểu nhầm).

## Tự đối chiếu
Chạy `kiemtra_baocao_font_in.sql` trong SSMS (chỉ SELECT) rồi so với con số trên trang (không lọc ngày).

## File
Mới: `model/BaoCaoFontIn.java`, `model/BaoCaoFontInKetQua.java`, `modeldao/BaoCaoFontInDAO.java`,
`servlet/BaoCaoFontInServlet.java`, `view/baocaofontin.jsp`, `css/lodi-baocaofont.css`, `khac/kiemtra_baocao_font_in.sql`.
(JSP + CSS có mặt ở cả `web/view`, `web/css` - bản chạy thật - và `src/java/LuongDucAnh/...` - bản lưu theo thành viên.)
Sửa: `web/view/_admin_sidebar.jsp` (thêm 1 mục menu), `quanlyinan.jsp` (thêm 1 tab liên kết).
