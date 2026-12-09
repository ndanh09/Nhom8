<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Header + thanh menu theo đúng cấu trúc LODI (header đen, viền vàng, nav chữ hoa).
     Dùng: <jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="home"/></jsp:include>
     active = home | gioithieu | sanpham | phukien | khuyenmai | thietkemau | donhang | diemthuong | doitra | giohang | lienhe
     Giữ nguyên các id mà JS cũ cần: searchInput, searchResult, allProductsData, cartCountBadge, userMenu --%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<%-- Khách hàng đã đăng nhập: avatar tròn nhỏ ở góc phải Navbar + popup thông tin (Hoàng Thanh Sơn).
     CSS/JS: css/lodi-hoso.css, js/lodi-hoso.js. Dữ liệu lấy từ sessionScope.user (được làm mới sau mỗi lần cập nhật hồ sơ). --%>
<c:if test="${not empty sessionScope.user}"><link rel="stylesheet" href="${cp}/css/lodi-hoso.css"><link rel="stylesheet" href="${cp}/css/lodi-thongbao.css"></c:if>
<header>
  <div class="container top">
    <a href="${cp}/view/trangchu.jsp" class="brand"><img src="${cp}/image/logo.png" alt="LODI AUTHENTIC STORE" onerror="this.style.display='none'"><span class="wordmark"><b>LODI</b><small>Authentic Store</small></span></a>
    <form class="search" onsubmit="return false;">
      <input id="searchInput" type="text" placeholder="Tìm áo đấu, câu lạc bộ..." autocomplete="off">
      <button type="button">Tìm</button>
      <div id="searchResult"></div>
    </form>
    <div id="allProductsData" style="display:none;">
      <c:forEach var="spItem" items="${listsp}">
        <span class="sp-item" data-name="${fn:escapeXml(spItem.tensanpham)}"></span>
      </c:forEach>
    </div>
    <div class="user">
      <c:choose>
        <c:when test="${not empty sessionScope.user}">
          <%-- Khách hàng: không hiện tên / chữ "Tài khoản" trên Navbar. Chỉ có avatar tròn (bên dưới, sau Giỏ hàng);
               Tùy chỉnh thông tin, Đánh giá của tôi và Đăng xuất nằm trong popup khi nhấn avatar. --%>
        </c:when>
        <c:when test="${sessionScope.isAdmin}">
          <span class="hello" id="userMenu">Xin chào, <b>${fn:escapeXml(sessionScope.email)}</b></span>
          <a href="${cp}/dangxuatservlet">Đăng xuất</a>
        </c:when>
        <c:otherwise>
          <a href="${cp}/view/dangnhap.jsp">Đăng nhập</a>
          <a href="${cp}/view/dangky.jsp">Đăng ký</a>
        </c:otherwise>
      </c:choose>
      <a href="${cp}/giohangservlet">🛒 Giỏ hàng<span class="cart-count" id="cartCountBadge">${empty cartCount ? 0 : cartCount}</span></a>
      <c:if test="${not empty sessionScope.user}">
        <%-- Chuông thông báo trong tài khoản (cảnh cáo vi phạm, khóa / mở khóa tài khoản...). CSS/JS: css/lodi-thongbao.css, js/lodi-thongbao.js --%>
        <div class="lodi-bell" id="lodiBell" data-url="${cp}/thongbao">
          <button type="button" class="lodi-bell-btn" id="lodiBellBtn" aria-haspopup="true" aria-expanded="false" aria-controls="lodiBellPop" aria-label="Thông báo">
            <svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 22a2.4 2.4 0 0 0 2.35-1.9h-4.7A2.4 2.4 0 0 0 12 22zm7-5.4V11a7 7 0 0 0-5.5-6.84V3.5a1.5 1.5 0 0 0-3 0v.66A7 7 0 0 0 5 11v5.6l-1.7 1.7a.9.9 0 0 0 .63 1.54h16.14a.9.9 0 0 0 .63-1.54z"/></svg>
            <span class="lodi-bell-n" id="lodiBellN" hidden>0</span>
          </button>
          <div class="lodi-bell-pop" id="lodiBellPop" role="dialog" aria-label="Thông báo của bạn">
            <div class="lodi-bell-head"><b>Thông báo</b><button type="button" id="lodiBellRead">Đánh dấu đã đọc</button></div>
            <div class="lodi-bell-list" id="lodiBellList"><div class="lodi-bell-empty">Đang tải...</div></div>
            <a class="lodi-bell-all" href="${cp}/thongbao">Xem tất cả thông báo</a>
          </div>
        </div>
        <c:set var="avMacDinh" value="${cp}/image/avatar_default.png"/>
        <c:set var="avFile" value="${sessionScope.user.avatar}"/>
        <c:choose>
          <c:when test="${not empty avFile and fn:startsWith(avFile, 'avatar_')}"><c:set var="avSrc" value="${cp}/image/${avFile}"/></c:when>
          <c:otherwise><c:set var="avSrc" value="${avMacDinh}"/></c:otherwise>
        </c:choose>
        <div class="lodi-avt" id="lodiAvt" data-default="${fn:escapeXml(avMacDinh)}">
          <button type="button" class="lodi-avt-btn" id="lodiAvtBtn" aria-haspopup="true" aria-expanded="false" aria-controls="lodiAvtPop" aria-label="Thông tin tài khoản"><img src="${fn:escapeXml(avSrc)}" alt="" width="38" height="38" data-avt="1"></button>
          <div class="lodi-avt-pop" id="lodiAvtPop" role="dialog" aria-label="Thông tin tài khoản">
            <div class="lodi-avt-head">
              <img src="${fn:escapeXml(avSrc)}" alt="" width="56" height="56" data-avt="1">
              <div class="lodi-avt-who">
                <b>${empty sessionScope.user.hoten ? 'Khách hàng' : fn:escapeXml(sessionScope.user.hoten)}</b>
                <span>${fn:escapeXml(sessionScope.user.email)}</span>
              </div>
            </div>
            <dl class="lodi-avt-info">
              <div><dt>Số điện thoại</dt><dd class="${empty sessionScope.user.sodienthoai ? 'trong' : ''}">${empty sessionScope.user.sodienthoai ? 'Chưa cập nhật' : fn:escapeXml(sessionScope.user.sodienthoai)}</dd></div>
              <div><dt>Địa chỉ</dt><dd class="${empty sessionScope.user.diachi ? 'trong' : ''}">${empty sessionScope.user.diachi ? 'Chưa cập nhật' : fn:escapeXml(sessionScope.user.diachi)}</dd></div>
            </dl>
            <div class="lodi-avt-act">
              <a class="lodi-avt-btn1" href="${cp}/chinhsuathongtin">Tùy chỉnh thông tin</a>
              <a class="lodi-avt-btn2" href="${cp}/dangxuatservlet">Đăng xuất</a>
              <div class="lodi-avt-sub"><a href="${cp}/trangcanhan">Trang cá nhân</a><a href="${cp}/danhgia?action=cuatoi">Đánh giá của tôi</a></div>
            </div>
          </div>
        </div>
      </c:if>
    </div>
  </div>
  <nav><div class="container"><ul>
    <li><a href="${cp}/view/trangchu.jsp" class="${param.active == 'home' ? 'active' : ''}">Trang chủ</a></li>
    <li><a href="${cp}/view/gioithieu.jsp" class="${param.active == 'gioithieu' ? 'active' : ''}">Giới thiệu</a></li>
    <li><a href="${cp}/nguoidungservlet" class="${param.active == 'sanpham' ? 'active' : ''}">Sản phẩm</a></li>
    <li><a href="${cp}/thietkeaoservlet" class="${param.active == 'thietke' ? 'active' : ''}">Mẫu in áo</a></li>
    <li><a href="${cp}/phukienservlet" class="${param.active == 'phukien' ? 'active' : ''}">Phụ kiện</a></li>
    <li><a href="${cp}/magiamgiaservlet" class="${param.active == 'khuyenmai' ? 'active' : ''}">Khuyến mãi</a></li>
    <li><a href="${cp}/yeuthichservlet" class="${param.active == 'yeuthich' ? 'active' : ''}">Yêu thích</a></li>
    <li><a href="${cp}/thietkemauao" class="${param.active == 'thietkemau' ? 'active' : ''}">Thiết kế màu áo</a></li>
    <li><a href="${cp}/trangthaiservlet" class="${param.active == 'donhang' ? 'active' : ''}">Đơn hàng</a></li>
    <c:if test="${not empty sessionScope.user}">
    <li><a href="${cp}/diemthuong" class="${param.active == 'diemthuong' ? 'active' : ''}">Điểm thưởng</a></li>
    <li><a href="${cp}/doitraservlet" class="${param.active == 'doitra' ? 'active' : ''}">Đổi trả hàng</a></li>
    </c:if>
    <li><a href="${cp}/giohangservlet" class="${param.active == 'giohang' ? 'active' : ''}">Giỏ hàng</a></li>
    <li><a href="${cp}/view/thongtinlienhe.jsp" class="${param.active == 'lienhe' ? 'active' : ''}">Liên hệ</a></li>
  </ul></div></nav>
</header>
<c:if test="${not empty sessionScope.user}"><script src="${cp}/js/lodi-hoso.js" defer></script><script src="${cp}/js/lodi-thongbao.js" defer></script></c:if>
