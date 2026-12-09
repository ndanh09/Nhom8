<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%--
    SIDEBAR CHUNG cho mọi trang quản trị (ADMIN / QUANLY / CSKH).
    Mọi chức năng, thứ tự, tên và icon của menu bên trái CHỈ sửa ở file này.
    Dùng trong trang:  <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="sanpham"/></jsp:include>
    Giá trị active = khóa của mục đang mở (qtv, sanpham, phukien, flashsale, nhaphang, nhaphanphoi, khieunai, size, donhang,
    khohang, magiamgia, trangthai, hoadon, doitra, baocaomau, nhanvien, calam, luong, banner, baidang, video, danhgia, baocaodanhgia, canhcao,
    chatluong, thanhtoan, inan, baocaofont, thietkemau, lichsuthietke, kiemtrabocuc, magiamgiavc, vandon, quatang, doanhthu, trochuyen, yeuthichtk, topyeuthich, baocaodoibong, thietkein,
    thongtinkh, baocaotyledon).
    Quyền hiển thị khớp đúng AdminGuard ở từng servlet.

    CẤU TRÚC MENU (luôn hiện bên trái, KHÔNG còn menu ẩn/menu trượt 3D, KHÔNG còn nhóm xổ-gập):
      - ADMIN  : danh sách phẳng.
      - QUANLY : danh sách phẳng, chia 7 khu bằng nhãn nhỏ (<li class="lodi-nav-label">, không bấm được):
          Quản lý sản phẩm | Khuyến mãi & Marketing | Quản lý nhập hàng & nhà cung cấp | Quản lý đơn hàng |
          Quản lý vận chuyển & hậu mãi | Thiết kế & in ấn | Báo cáo & thống kê
      - CSKH   : danh sách phẳng (Quản lý trò chuyện, Khiếu nại đơn hàng).
      - Nút Đăng xuất ghim ở đáy sidebar (div.lodi-nav-foot).
      - Muốn thêm/bớt mục: thêm/xóa đúng thẻ <li> trong khối c:if của vai trò đó.
      - Giao diện (màu tím, thanh hồng ở mục đang mở) nằm ở css/lodi-admin-sidebar.css.
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="vt" value="${sessionScope.vaiTro}"/>
<c:set var="sbAct" value="${param.active}"/>
<link rel="stylesheet" href="${ctx}/css/lodi-admin-sidebar.css">
<link rel="stylesheet" href="${ctx}/css/fonts-retro.css">
<link rel="stylesheet" href="${ctx}/css/lodi-admin-retro.css">
<div class="sidebar" id="lodiAdminSidebar">
    <div class="sidebar-logo"><img src="${ctx}/image/logo.png" alt="Lodi Authentic Store" width="130" height="202"></div>
    <ul class="lodi-nav-list" id="lodiAdminNav">
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'qtv' ? 'active' : ''}"><a href="${ctx}/qtv" title="Quản trị viên"><i class="fa-solid fa-user-shield icon"></i><span>Quản trị viên</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'yeuthichtk' ? 'active' : ''}"><a href="${ctx}/quanlyyeuthichtaikhoan" title="Yêu thích theo tài khoản"><i class="fa-solid fa-heart-circle-check icon"></i><span>Yêu thích theo tài khoản</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'thongtinkh' ? 'active' : ''}"><a href="${ctx}/admin/thongtinkhachhang" title="Quản lý thông tin khách hàng"><i class="fa-solid fa-id-card icon"></i><span>Quản lý thông tin khách hàng</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'nhaphang' ? 'active' : ''}"><a href="${ctx}/quanlynhaphang" title="Nhập hàng"><i class="fa-solid fa-boxes-packing icon"></i><span>Nhập hàng</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'lichsuthietke' ? 'active' : ''}"><a href="${ctx}/lichsuthietke" title="Lịch sử thiết kế áo"><i class="fa-solid fa-clock-rotate-left icon"></i><span>Lịch sử thiết kế áo</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'nhanvien' ? 'active' : ''}"><a href="${ctx}/quanlynhanvienbanhang" title="Quản lý nhân viên bán hàng"><i class="fa-solid fa-user-tie icon"></i><span>Quản lý nhân viên bán hàng</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'calam' ? 'active' : ''}"><a href="${ctx}/quanlycalam" title="Quản lý ca làm"><i class="fa-solid fa-calendar-days icon"></i><span>Quản lý ca làm</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'luong' ? 'active' : ''}"><a href="${ctx}/luongnhanvienbanhang" title="Quản lý nhân sự và lương"><i class="fa-solid fa-sack-dollar icon"></i><span>Quản lý nhân sự và lương</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'banner' ? 'active' : ''}"><a href="${ctx}/quanlybanner" title="Quản lý banner"><i class="fa-solid fa-images icon"></i><span>Quản lý banner</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'baidang' ? 'active' : ''}"><a href="${ctx}/quanlybaidang" title="Quản lý bài đăng"><i class="fa-solid fa-newspaper icon"></i><span>Quản lý bài đăng</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'video' ? 'active' : ''}"><a href="${ctx}/quanlyvideo" title="Video giới thiệu"><i class="fa-solid fa-circle-play icon"></i><span>Video giới thiệu</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'danhgia' ? 'active' : ''}"><a href="${ctx}/quanlydanhgia" title="Quản lý đánh giá"><i class="fa-solid fa-star icon"></i><span>Quản lý đánh giá</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'baocaodanhgia' ? 'active' : ''}"><a href="${ctx}/quanlybaocaodanhgia" title="Báo cáo đánh giá"><i class="fa-solid fa-flag icon"></i><span>Báo cáo đánh giá</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'canhcao' ? 'active' : ''}"><a href="${ctx}/quanlycanhcao" title="Tài khoản vi phạm"><i class="fa-solid fa-user-lock icon"></i><span>Tài khoản vi phạm</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'chatluong' ? 'active' : ''}"><a href="${ctx}/quanlychatluongdaura" title="Quản lý chất lượng đầu ra"><i class="fa-solid fa-clipboard-check icon"></i><span>Quản lý chất lượng đầu ra</span></a></li></c:if>
        <c:if test="${vt == 'ADMIN'}"><li class="${sbAct == 'thanhtoan' ? 'active' : ''}"><a href="${ctx}/quanlythanhtoanonline" title="Quản lý thanh toán online"><i class="fa-solid fa-credit-card icon"></i><span>Quản lý thanh toán online</span></a></li></c:if>
        <c:if test="${vt == 'QUANLY'}">
        <li class="lodi-nav-label">Quản lý sản phẩm</li>
        <li class="${sbAct == 'sanpham' ? 'active' : ''}"><a href="${ctx}/nguoibanservlet" title="Quản lý sản phẩm"><i class="fa-solid fa-shirt icon"></i><span>Quản lý sản phẩm</span></a></li>
        <li class="${sbAct == 'topyeuthich' ? 'active' : ''}"><a href="${ctx}/quanlytopyeuthich" title="Top sản phẩm yêu thích"><i class="fa-solid fa-heart icon"></i><span>Top sản phẩm yêu thích</span></a></li>
        <li class="${sbAct == 'phukien' ? 'active' : ''}"><a href="${ctx}/quanlyphukien" title="Phụ kiện"><i class="fa-solid fa-bag-shopping icon"></i><span>Phụ kiện</span></a></li>
        <li class="${sbAct == 'size' ? 'active' : ''}"><a href="${ctx}/quanlysizeservlet" title="Quản lý size"><i class="fa-solid fa-ruler icon"></i><span>Quản lý size</span></a></li>
        <li class="lodi-nav-label">Khuyến mãi &amp; Marketing</li>
        <li class="${sbAct == 'flashsale' ? 'active' : ''}"><a href="${ctx}/quanlyflashsale" title="Flash Sale"><i class="fa-solid fa-bolt icon"></i><span>Flash Sale</span></a></li>
        <li class="${sbAct == 'quatang' ? 'active' : ''}"><a href="${ctx}/quanlyquatang" title="Quản lý quà tặng kèm"><i class="fa-solid fa-gift icon"></i><span>Quản lý quà tặng kèm</span></a></li>
        <li class="${sbAct == 'magiamgia' ? 'active' : ''}"><a href="${ctx}/phieugiamgiaservlet" title="Quản lý mã giảm giá"><i class="fa-solid fa-ticket icon"></i><span>Quản lý mã giảm giá</span></a></li>
        <li class="${sbAct == 'magiamgiavc' ? 'active' : ''}"><a href="${ctx}/quanlymagiamgiavanchuyen" title="Mã giảm giá vận chuyển"><i class="fa-solid fa-truck-fast icon"></i><span>Mã giảm giá vận chuyển</span></a></li>
        <li class="lodi-nav-label">Quản lý nhập hàng &amp; nhà cung cấp</li>
        <li class="${sbAct == 'nhaphang' ? 'active' : ''}"><a href="${ctx}/quanlynhaphang" title="Nhập hàng"><i class="fa-solid fa-boxes-packing icon"></i><span>Nhập hàng</span></a></li>
        <li class="${sbAct == 'nhaphanphoi' ? 'active' : ''}"><a href="${ctx}/quanlynhaphanphoi" title="Nhà phân phối"><i class="fa-solid fa-handshake icon"></i><span>Nhà phân phối</span></a></li>
        <li class="${sbAct == 'khohang' ? 'active' : ''}"><a href="${ctx}/quanlykhohangservlet" title="Quản lý kho hàng"><i class="fa-solid fa-warehouse icon"></i><span>Quản lý kho hàng</span></a></li>
        <li class="lodi-nav-label">Quản lý đơn hàng</li>
        <li class="${sbAct == 'donhang' ? 'active' : ''}"><a href="${ctx}/quanlykhachhangservlet" title="Quản lý đơn hàng"><i class="fa-solid fa-clipboard-list icon"></i><span>Quản lý đơn hàng</span></a></li>
        <li class="${sbAct == 'trangthai' ? 'active' : ''}"><a href="${ctx}/capnhattrangthaiservlet" title="Cập nhật trạng thái đơn hàng"><i class="fa-solid fa-box-open icon"></i><span>Cập nhật trạng thái đơn hàng</span></a></li>
        <li class="${sbAct == 'baocaodoibong' ? 'active' : ''}"><a href="${ctx}/baocaodonhangdoibong" title="Đơn hàng theo đội bóng"><i class="fa-solid fa-futbol icon"></i><span>Đơn hàng theo đội bóng</span></a></li>
        <li class="${sbAct == 'khieunai' ? 'active' : ''}"><a href="${ctx}/quanlykhieunai" title="Khiếu nại đơn hàng"><i class="fa-solid fa-triangle-exclamation icon"></i><span>Khiếu nại đơn hàng</span></a></li>
        <li class="lodi-nav-label">Quản lý vận chuyển &amp; hậu mãi</li>
        <li class="${sbAct == 'vandon' ? 'active' : ''}"><a href="${ctx}/quanlyvandon" title="Quản lý vận chuyển"><i class="fa-solid fa-truck icon"></i><span>Quản lý vận chuyển</span></a></li>
        <li class="${sbAct == 'ghnphi' ? 'active' : ''}"><a href="${ctx}/ghnphi" title="Demo API Giao Hàng Nhanh"><i class="fa-solid fa-route icon"></i><span>Demo API GHN</span></a></li>
        <li class="${sbAct == 'doitra' ? 'active' : ''}"><a href="${ctx}/quanlydoitraservlet" title="Quản lý đổi trả hàng"><i class="fa-solid fa-rotate-left icon"></i><span>Quản lý đổi trả hàng</span></a></li>
        <li class="lodi-nav-label">Thiết kế &amp; in ấn</li>
        <li class="${sbAct == 'thietkein' ? 'active' : ''}"><a href="${ctx}/quanlythietkeservlet" title="Thiết kế áo theo CLB"><i class="fa-solid fa-shirt icon"></i><span>Thiết kế áo theo CLB</span></a></li>
        <li class="${sbAct == 'thietkemau' ? 'active' : ''}"><a href="${ctx}/quanlythietkemauao" title="Thiết kế mẫu áo"><i class="fa-solid fa-palette icon"></i><span>Thiết kế mẫu áo</span></a></li>
        <li class="${sbAct == 'kiemtrabocuc' ? 'active' : ''}"><a href="${ctx}/kiemtrabocuc" title="Kiểm tra lỗi bố cục &amp; vùng in"><i class="fa-solid fa-vector-square icon"></i><span>Kiểm tra bố cục &amp; vùng in</span></a></li>
        <li class="${sbAct == 'inan' ? 'active' : ''}"><a href="${ctx}/quanlyinan" title="In áo theo yêu cầu"><i class="fa-solid fa-print icon"></i><span>In áo theo yêu cầu</span></a></li>
        <li class="${sbAct == 'baocaofont' ? 'active' : ''}"><a href="${ctx}/baocaofontin" title="Báo cáo font chữ &amp; mẫu in"><i class="fa-solid fa-font icon"></i><span>Báo cáo font chữ &amp; mẫu in</span></a></li>
        <li class="lodi-nav-label">Báo cáo &amp; thống kê</li>
        <li class="${sbAct == 'doanhthu' ? 'active' : ''}"><a href="${ctx}/doanhthuservlet" title="Quản lý doanh thu"><i class="fa-solid fa-chart-line icon"></i><span>Quản lý doanh thu</span></a></li>
        <li class="${sbAct == 'baocaomau' ? 'active' : ''}"><a href="${param.modal == '1' ? '#baoCaoMau' : ctx}${param.modal == '1' ? '' : '/baocaodoanhthumau'}" title="Báo cáo doanh thu theo mẫu áo"><i class="fa-solid fa-chart-column icon"></i><span>Báo cáo doanh thu theo mẫu áo</span></a></li>
        <li class="${sbAct == 'baocaotyledon' ? 'active' : ''}"><a href="${ctx}/baocaotyledonhang" title="Báo cáo tỷ lệ đơn hàng"><i class="fa-solid fa-chart-pie icon"></i><span>Báo cáo tỷ lệ đơn hàng</span></a></li>
        <li class="${sbAct == 'danhgia' ? 'active' : ''}"><a href="${ctx}/quanlydanhgia" title="Quản lý đánh giá"><i class="fa-solid fa-star icon"></i><span>Quản lý đánh giá</span></a></li>
        <li class="${sbAct == 'hoadon' ? 'active' : ''}"><a href="${ctx}/quanlyhoadonservlet" title="Quản lý hóa đơn"><i class="fa-solid fa-file-invoice icon"></i><span>Quản lý hóa đơn</span></a></li>
        </c:if>
        <c:if test="${vt == 'CSKH'}">
            <li class="${sbAct == 'trochuyen' ? 'active' : ''}"><a href="${ctx}/quanlytrochuyen" title="Quản lý trò chuyện"><i class="fa-solid fa-comments icon"></i><span>Quản lý trò chuyện</span></a></li>
            <li class="${sbAct == 'khieunai' ? 'active' : ''}"><a href="${ctx}/quanlykhieunai" title="Khiếu nại đơn hàng"><i class="fa-solid fa-circle-exclamation icon"></i><span>Khiếu nại đơn hàng</span></a></li>
        </c:if>
    </ul>
    <div class="lodi-nav-foot"><a href="${ctx}/dangxuatservlet?admin=1" title="Đăng xuất"><i class="fa-solid fa-right-from-bracket icon"></i><span>Đăng xuất</span></a></div>
</div>
<%--
    Chống "nhảy" menu khi chuyển trang: mỗi lần bấm một mục là trình duyệt tải trang mới nên thanh cuộn của sidebar
    bị đưa về đầu. Đoạn này nhớ vị trí cuộn (sessionStorage) rồi khôi phục ngay khi trang mới dựng xong,
    và đảm bảo mục đang mở luôn nằm trong vùng nhìn thấy.
--%>
<script>
(function () {
    var KEY = 'lodiAdminSidebarScroll';
    var sb = document.getElementById('lodiAdminNav');
    if (!sb) return;

    function readSaved() {
        try {
            var v = sessionStorage.getItem(KEY);
            return v === null ? null : parseInt(v, 10);
        } catch (e) { return null; }
    }
    function save() {
        try { sessionStorage.setItem(KEY, String(sb.scrollTop)); } catch (e) {}
    }
    function keepActiveVisible() {
        var act = sb.querySelector('li.active');
        if (!act) return;
        var top = act.offsetTop, bottom = top + act.offsetHeight;
        if (top < sb.scrollTop || bottom > sb.scrollTop + sb.clientHeight) {
            sb.scrollTop = Math.max(0, top - (sb.clientHeight - act.offsetHeight) / 2);
        }
    }
    function restore() {
        var y = readSaved();
        if (y !== null && !isNaN(y)) sb.scrollTop = y;
        keepActiveVisible();
    }

    restore();                                             // khôi phục ngay, trước khi trình duyệt vẽ trang
    window.addEventListener('load', function () { restore(); save(); });   // chốt lại sau khi ảnh/font tải xong
    sb.addEventListener('scroll', save, { passive: true });
    window.addEventListener('pagehide', save);
})();
</script>

