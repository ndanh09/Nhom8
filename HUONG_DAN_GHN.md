# DEMO KẾT NỐI API GIAO HÀNG NHANH (GHN) - CHỈ TÍNH PHÍ, KHÔNG TẠO ĐƠN

Trang `/ghnphi` (vai trò QUANLY, sidebar: **Demo API GHN**) gọi API **môi trường test** của GHN để:
1. Lấy danh sách tỉnh, quận, phường (master-data).
2. Tính phí vận chuyển theo địa chỉ nhận và khối lượng.

Không tạo đơn nào trên GHN nên không phát sinh chi phí. Token nằm ở server, trình duyệt không thấy.

## 1. Lấy Token và ShopId
1. Đăng nhập https://5sao.ghn.dev (môi trường test, tách biệt với tài khoản thật).
2. Tên tài khoản > tab **Bảo mật** > **Token API & IP tin cậy** > **Quản lý** > bấm biểu tượng con mắt > copy Token.
3. ShopId là số hiển thị ở ô cửa hàng trên thanh trên cùng (ví dụ `244991 - 0865...`).
4. Cửa hàng phải có địa chỉ lấy hàng (nơi gửi). Nếu GHN báo thiếu thì thêm trong dashboard.

## 2. Cấu hình cho Tomcat (chọn 1 cách)
**Cách 1 (khuyên dùng):** NetBeans > Services > Servers > Apache Tomcat > Properties > Platform > VM Options, thêm:
```
-DGHN_TOKEN=<token của bạn> -DGHN_SHOP_ID=<shop id>
```
**Cách 2:** đặt biến môi trường Windows `GHN_TOKEN`, `GHN_SHOP_ID` rồi mở lại NetBeans.

Không ghi token vào code, không đưa lên Git.

## 3. Chạy
Clean and Build, chạy lại Tomcat, đăng nhập quản lý, mở sidebar **Demo API GHN** (hoặc `/ghnphi`).
Chọn tỉnh > quận > phường, nhập khối lượng (gram), bấm **Tính phí vận chuyển**.

## 4. Danh sách file
- Mới: `util/GhnClient.java` (gọi API), `servlet/GhnPhiServlet.java` (/ghnphi), `view/ghnphi.jsp` (web/view + BuiDuyKhanh/view).
- Sửa: `web/view/_admin_sidebar.jsp` (thêm 1 dòng menu).
- Không cần thư viện JSON hay file jar mới (dùng `java.net.http.HttpClient` của Java 11+; project đang dùng Java 21).

## 5. Lỗi thường gặp
| Hiện ra | Cách xử lý |
|---|---|
| Chưa cấu hình GHN_TOKEN / GHN_SHOP_ID | Làm lại mục 2 và chạy lại Tomcat. |
| Danh sách tỉnh "Không tải được" | Sai token hoặc ShopId, hoặc máy không ra được internet. |
| Thông báo lỗi của GHN khi tính phí | Đọc nội dung thông báo; hay gặp là cửa hàng chưa có địa chỉ lấy hàng. |
| Hết phiên đăng nhập | Đăng nhập lại bằng tài khoản QUANLY. |

## 6. Chuyển sang hãng thật (không nên làm khi demo)
Đổi `BASE` trong `GhnClient` sang `https://online-gateway.ghn.vn/shiip/public-api` và dùng token của tài khoản thật.
