<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Header khách hàng theo markup của LODI sample. Giữ nguyên các hook đang được JavaScript dùng. --%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<c:if test="${not empty sessionScope.user}"><link rel="stylesheet" href="${cp}/css/lodi-hoso.css"><link rel="stylesheet" href="${cp}/css/lodi-thongbao.css"></c:if>
<link rel="stylesheet" href="${cp}/css/lodi-3d-menu.css">
<link rel="stylesheet" href="${cp}/css/fonts-retro.css">
<link rel="stylesheet" href="${cp}/css/lodi-retro.css">
<link rel="stylesheet" href="${cp}/css/lodi-retro-pages.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:ital,wght@0,700;0,800;0,900;1,700;1,800;1,900&family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500;600;700&display=swap">
<link rel="stylesheet" href="${cp}/css/lodi-template-base.css?v=20261213-customer-button-tone">
<script src="https://cdn.tailwindcss.com"></script>
<script>
  tailwind.config = {
    corePlugins: { preflight: false, container: false },
    important: '#lodi-template-root',
    theme: { extend: {
      colors: {
        cream: '#F5F2EB', creamCard: '#EDE8DD', creamDark: '#E3DDD0',
        forest: '#234234', forestDark: '#193126', forestSoft: '#315846',
        brass: '#B8923A', brassSoft: '#DFC78C', brassTint: '#F4ECD8',
        terracotta: '#7A2E33', terracottaDark: '#5E2226', sage: '#4A6B5D',
        ink: '#1E2622', muted: '#5E6862'
      },
      fontFamily: {
        display: ['"Barlow Condensed"', 'sans-serif'],
        sans: ['"Inter"', 'sans-serif'],
        mono: ['"JetBrains Mono"', 'monospace']
      }
    } }
  };
</script>
<div id="lodi-template-root">
  <div class="lodi-template-ticker rt-topbar">TỪ KHÁN ĐÀI XUỐNG PHỐ. &nbsp;·&nbsp; FREESHIP ĐƠN TỪ 500K &nbsp;·&nbsp; NEW DROP MỖI THỨ SÁU</div>
  <header class="lodi-template-header">
    <div class="mx-auto flex h-[70px] max-w-[1380px] items-center justify-between gap-4 px-4 md:px-6">
      <a href="${cp}/view/trangchu.jsp" class="lodi-template-brand select-none" aria-label="LODI Authentic Store - Trang chủ">
        <span class="lodi-template-brand-name">LODI</span><span class="lodi-template-brand-sport">SPORT®</span>
      </a>
      <nav class="hidden items-center gap-5 whitespace-nowrap text-[13.5px] font-medium lg:flex" aria-label="Điều hướng khách hàng">
        <a href="${cp}/view/trangchu.jsp" class="border-b-2 py-1.5 ${param.active == 'home' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Trang chủ</a>
        <a href="${cp}/nguoidungservlet" class="border-b-2 py-1.5 ${param.active == 'sanpham' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Sản phẩm</a>
        <a href="${cp}/phukienservlet" class="border-b-2 py-1.5 ${param.active == 'phukien' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Phụ kiện</a>
        <a href="${cp}/thietkemauao" class="border-b-2 py-1.5 ${param.active == 'thietkemau' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Jersey Studio</a>
        <a href="${cp}/baidang" class="border-b-2 py-1.5 ${param.active == 'baidang' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Bài đăng</a>
        <a href="${cp}/video" class="border-b-2 py-1.5 ${param.active == 'video' ? 'border-forest font-semibold text-forest' : 'border-transparent text-muted hover:text-forest'}">Video</a>
      </nav>
      <div class="flex items-center gap-2.5 lodi-template-actions">
        <form class="search lodi-template-search" role="search" onsubmit="return false;">
          <input id="searchInput" type="text" placeholder="Tìm áo đấu, câu lạc bộ..." autocomplete="off" aria-label="Tìm sản phẩm">
          <button type="button">Tìm</button>
          <div id="searchResult"></div>
        </form>
        <a class="lodi-template-favorites ${param.active == 'yeuthich' ? 'is-active' : ''}" href="${cp}/yeuthichservlet" aria-label="Sản phẩm yêu thích" title="Yêu thích">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.8 8.7c0 5.2-8.8 10.3-8.8 10.3S3.2 13.9 3.2 8.7A4.7 4.7 0 0 1 12 6.2a4.7 4.7 0 0 1 8.8 2.5Z"/></svg>
          <span class="lodi-favorites-n" id="lodiFavoritesN" hidden>0</span>
        </a>
        <c:if test="${not empty sessionScope.user}">
          <div class="lodi-bell" id="lodiBell" data-url="${cp}/thongbao">
            <button type="button" class="lodi-bell-btn lodi-template-bell ${param.active == 'thongbao' ? 'is-active' : ''}" id="lodiBellBtn" aria-haspopup="true" aria-expanded="false" aria-controls="lodiBellPop" aria-label="Thông báo">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18 9a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/></svg>
              <span class="lodi-bell-n" id="lodiBellN" hidden>0</span>
            </button>
            <div class="lodi-bell-pop" id="lodiBellPop" role="dialog" aria-label="Thông báo của bạn">
              <div class="lodi-bell-head"><b>Thông báo</b><button type="button" id="lodiBellRead">Đánh dấu đã đọc</button></div>
              <div class="lodi-bell-list" id="lodiBellList"><div class="lodi-bell-empty">Đang tải...</div></div>
              <a class="lodi-bell-all" href="${cp}/thongbao">Xem tất cả thông báo</a>
            </div>
          </div>
        </c:if>
        <div class="user">
          <c:choose>
            <c:when test="${not empty sessionScope.user}">
              <c:set var="avMacDinh" value="${cp}/image/avatar_default.png"/>
              <c:set var="avFile" value="${sessionScope.user.avatar}"/>
              <c:choose>
                <c:when test="${not empty avFile and fn:startsWith(avFile, 'avatar_')}"><c:set var="avSrc" value="${cp}/image/${avFile}"/></c:when>
                <c:otherwise><c:set var="avSrc" value="${avMacDinh}"/></c:otherwise>
              </c:choose>
              <div class="lodi-avt" id="lodiAvt" data-default="${fn:escapeXml(avMacDinh)}">
                <button type="button" class="lodi-avt-btn lodi-template-account-trigger ${param.active == 'hoso' ? 'is-active' : ''}" id="lodiAvtBtn" aria-haspopup="true" aria-expanded="false" aria-controls="lodiAvtPop" aria-label="Thông tin tài khoản">
                  <svg class="lodi-template-user-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="3.5"/><path d="M5 20a7 7 0 0 1 14 0"/></svg>
                  <span class="sr-only">${empty sessionScope.user.hoten ? 'Tài khoản' : fn:escapeXml(sessionScope.user.hoten)}</span><span class="lodi-template-status"></span><img src="${fn:escapeXml(avSrc)}" alt="" width="38" height="38" data-avt="1">
                </button>
                <div class="lodi-avt-pop" id="lodiAvtPop" role="dialog" aria-label="Thông tin tài khoản">
                  <div class="lodi-account-pop-hero">
                    <div class="lodi-account-pop-brand"><span><i></i> LODI CLUB · MEMBER</span><span>HỘI VIÊN</span></div>
                    <div class="lodi-avt-head">
                      <img src="${fn:escapeXml(avSrc)}" alt="" width="64" height="64" data-avt="1">
                      <div class="lodi-avt-who"><b>${empty sessionScope.user.hoten ? 'Khách hàng' : fn:escapeXml(sessionScope.user.hoten)}</b><span>${fn:escapeXml(sessionScope.user.email)}</span><small>THÀNH VIÊN LODI</small></div>
                    </div>
                    <div class="lodi-account-points"><span>&#9733; <c:out value="${empty sessionScope.user.diem ? 0 : sessionScope.user.diem}"/> ĐIỂM THƯỞNG</span><a href="${cp}/diemthuong">Xem điểm &#8599;</a></div>
                  </div>
                  <dl class="lodi-avt-info lodi-account-contact">
                    <div><dt><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2Z"/></svg>Điện thoại</dt><dd class="${empty sessionScope.user.sodienthoai ? 'trong' : ''}"><c:out value="${empty sessionScope.user.sodienthoai ? 'Chưa cập nhật' : sessionScope.user.sodienthoai}"/></dd></div>
                    <div><dt><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 10c0 5-8 12-8 12S4 15 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></svg>Địa chỉ</dt><dd class="${empty sessionScope.user.diachi ? 'trong' : ''}"><c:out value="${empty sessionScope.user.diachi ? 'Chưa cập nhật' : sessionScope.user.diachi}"/></dd></div>
                  </dl>
                  <div class="lodi-avt-act">
                    <a class="lodi-account-profile-link" href="${cp}/trangcanhan"><span class="lodi-account-link-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg></span>Vào Góc Khán Đài (Trang cá nhân)<b>&#8594;</b></a>
                    <a class="lodi-account-menu-link" href="${cp}/trangthaiservlet"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m12 2 9 5-9 5-9-5 9-5Z"/><path d="m3 7v10l9 5 9-5V7M12 12v10"/></svg><span>Đơn hàng &amp; Tiến độ</span></a>
                    <a class="lodi-account-menu-link" href="${cp}/danhgia?action=cuatoi"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m12 3 2.8 5.7 6.2.9-4.5 4.4 1.1 6.2L12 17.3l-5.6 2.9 1.1-6.2L3 9.6l6.2-.9L12 3Z"/></svg><span>Đánh giá của tôi</span><b>&#8250;</b></a>
                    <a class="lodi-account-menu-link" href="${cp}/chinhsuathongtin"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4Z"/></svg><span>Tùy chỉnh thông tin</span><b>&#8250;</b></a>
                  </div>
                  <div class="lodi-account-pop-foot"><a href="${cp}/dangxuatservlet"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10 17l5-5-5-5"/><path d="M15 12H3"/><path d="M12 3h6a3 3 0 0 1 3 3v12a3 3 0 0 1-3 3h-6"/></svg>Đăng xuất</a><span>LODI CLUB</span></div>
                </div>
              </div>
            </c:when>
            <c:when test="${sessionScope.isAdmin}">
              <span class="hello" id="userMenu">Xin chào, <b>${fn:escapeXml(sessionScope.email)}</b></span>
              <a href="${cp}/dangxuatservlet">Đăng xuất</a>
            </c:when>
            <c:otherwise>
              <a class="v-btn v-border bg-creamCard/60 px-3.5 py-2 text-[13px] font-medium" href="${cp}/view/dangnhap.jsp">Đăng nhập</a>
              <a class="v-btn bg-forest px-3.5 py-2 text-[13px] font-semibold text-cream" href="${cp}/view/dangky.jsp">Đăng ký</a>
            </c:otherwise>
          </c:choose>
        </div>
        <a class="lodi-template-cart" href="${cp}/giohangservlet" aria-label="Giỏ hàng">
          <svg class="lodi-cart-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 8h14l1 12H4L5 8Z"/><path d="M9 9V6a3 3 0 0 1 6 0v3"/></svg>
          <span>Giỏ hàng (<span id="cartCountBadge">${empty cartCount ? 0 : cartCount}</span>)</span>
        </a>
        <button type="button" class="lodi-3d-toggle lodi-menu-trigger items-center gap-2" id="lodi3dMenuToggle" aria-expanded="false" aria-controls="lodi3dMenu" aria-label="Mở menu">
          <span class="lodi-3d-hamburger lodi-hamburger" aria-hidden="true"><span></span><span></span></span><span class="lodi-3d-toggle-label lodi-trigger-text">MENU</span>
        </button>
      </div>
    </div>
    <div class="lodi-template-mobile-nav border-t bg-creamCard px-4 py-2">
      <nav class="mx-auto flex max-w-[1380px] items-center gap-4 overflow-x-auto whitespace-nowrap text-xs font-medium" aria-label="Điều hướng khách hàng">
        <a class="${param.active == 'home' ? 'is-active' : ''}" href="${cp}/view/trangchu.jsp">Trang chủ</a>
        <a class="${param.active == 'sanpham' ? 'is-active' : ''}" href="${cp}/nguoidungservlet">Sản phẩm</a>
        <a class="${param.active == 'phukien' ? 'is-active' : ''}" href="${cp}/phukienservlet">Phụ kiện</a>
        <a class="${param.active == 'thietkemau' ? 'is-active' : ''}" href="${cp}/thietkemauao">Jersey Studio</a>
        <a class="${param.active == 'baidang' ? 'is-active' : ''}" href="${cp}/baidang">Bài đăng</a>
        <a class="${param.active == 'video' ? 'is-active' : ''}" href="${cp}/video">Video</a>
      </nav>
    </div>
    <div class="lodi-template-meta">
      <div class="lodi-template-meta-inner"><span>CURATED FOOTBALL CULTURE — EST. 2024</span><span>HÀ NỘI, VN &nbsp;·&nbsp; VOL. 06 — 2026</span></div>
    </div>
  </header>
  <div id="allProductsData" data-context="${cp}" style="display:none;">
    <c:forEach var="spItem" items="${listsp}"><span class="sp-item" data-kind="catalog" data-name="${fn:escapeXml(spItem.tensanpham)}" data-code="${fn:escapeXml(spItem.masanpham)}" data-image="${fn:escapeXml(spItem.hinhanh)}" data-price="${spItem.giasanpham}"></span></c:forEach>
    <c:forEach var="spItem" items="${listFlash}"><span class="sp-item" data-kind="flash" data-name="${fn:escapeXml(spItem.tensanpham)}" data-code="${fn:escapeXml(spItem.masanpham)}" data-image="${fn:escapeXml(spItem.hinhanh)}" data-price="${spItem.giasanpham}" data-old-price="${spItem.giagoc}" data-discount="${spItem.phantramflash}" data-flash="true"></span></c:forEach>
    <c:forEach var="spItem" items="${listTopYT}"><span class="sp-item" data-kind="favorite" data-name="${fn:escapeXml(spItem.tensanpham)}" data-code="${fn:escapeXml(spItem.masanpham)}" data-image="${fn:escapeXml(spItem.hinhanh)}" data-price="${spItem.giasanpham}" data-old-price="${spItem.giagoc}" data-discount="${spItem.phantramflash}" data-flash="${spItem.flash}"></span></c:forEach>
  </div>
<div id="lodi3dMenuBackdrop" class="lodi-3d-backdrop lodi-drawer-backdrop" aria-hidden="true"></div>
<aside id="lodi3dMenu" class="lodi-3d-menu lodi-drawer" aria-hidden="true" aria-label="Menu điều hướng">
  <div class="lodi-3d-menu-head lodi-drawer-header">
    <a class="lodi-drawer-brand" href="${cp}/view/trangchu.jsp" aria-label="LODI Sport - Trang chủ"><strong>LODI SPORT<sup>®</sup></strong><span>STADIUM ARCHIVE · 2026</span></a>
    <button type="button" class="lodi-drawer-close" id="lodi3dMenuClose" aria-label="Đóng menu">×</button>
  </div>
  <div class="lodi-menu-direction" role="group" aria-label="Hướng mở menu">
    <span>Hướng mở menu:</span>
    <button type="button" data-menu-side-choice="right" aria-pressed="true">Phải</button>
    <button type="button" data-menu-side-choice="left" aria-pressed="false">Trái</button>
  </div>
  <nav class="lodi-3d-links lodi-drawer-nav" aria-label="Điều hướng chính">
    <a href="${cp}/view/trangchu.jsp" class="lodi-drawer-link ${param.active == 'home' ? 'active' : ''}" style="--i:1"><span class="lodi-link-num">01</span><b class="lodi-link-label">Trang chủ</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/nguoidungservlet" class="lodi-drawer-link ${param.active == 'sanpham' ? 'active' : ''}" style="--i:2"><span class="lodi-link-num">02</span><b class="lodi-link-label">Bộ sưu tập áo đấu</b><i class="lodi-link-badge" aria-hidden="true">MỚI</i></a>
    <a href="${cp}/thietkemauao" class="lodi-drawer-link ${param.active == 'thietkemau' ? 'active' : ''}" style="--i:3"><span class="lodi-link-num">03</span><b class="lodi-link-label">Jersey Studio</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/trangcanhan" class="lodi-drawer-link ${param.active == 'hoso' ? 'active' : ''}" style="--i:4"><span class="lodi-link-num">04</span><b class="lodi-link-label">Góc khán đài (VIP Club)</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/trangthaiservlet" class="lodi-drawer-link ${param.active == 'donhang' ? 'active' : ''}" style="--i:5"><span class="lodi-link-num">05</span><b class="lodi-link-label">Hỗ trợ &amp; tra cứu đơn</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/phukienservlet" class="lodi-drawer-link ${param.active == 'phukien' ? 'active' : ''}" style="--i:6"><span class="lodi-link-num">06</span><b class="lodi-link-label">Phụ kiện bóng đá</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/magiamgiaservlet" class="lodi-drawer-link ${param.active == 'khuyenmai' ? 'active' : ''}" style="--i:7"><span class="lodi-link-num">07</span><b class="lodi-link-label">Khuyến mãi</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/flashsale" class="lodi-drawer-link ${param.active == 'flashsale' ? 'active' : ''}" style="--i:8"><span class="lodi-link-num">08</span><b class="lodi-link-label">Flash Sale</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/thietkeaoservlet" class="lodi-drawer-link ${param.active == 'thietke' ? 'active' : ''}" style="--i:9"><span class="lodi-link-num">09</span><b class="lodi-link-label">Mẫu in áo</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/view/bangsize.jsp" class="lodi-drawer-link ${param.active == 'bangsize' ? 'active' : ''}" style="--i:10"><span class="lodi-link-num">10</span><b class="lodi-link-label">Hướng dẫn chọn size</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/baidang" class="lodi-drawer-link ${param.active == 'baidang' ? 'active' : ''}" style="--i:11"><span class="lodi-link-num">11</span><b class="lodi-link-label">Bài đăng</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/video" class="lodi-drawer-link ${param.active == 'video' ? 'active' : ''}" style="--i:12"><span class="lodi-link-num">12</span><b class="lodi-link-label">Video</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/chatbot" class="lodi-drawer-link ${param.active == 'chatbot' ? 'active' : ''}" style="--i:13"><span class="lodi-link-num">13</span><b class="lodi-link-label">Trợ lý khách hàng</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <a href="${cp}/giohangservlet" class="lodi-drawer-link ${param.active == 'giohang' ? 'active' : ''}" style="--i:14"><span class="lodi-link-num">14</span><b class="lodi-link-label">Giỏ hàng</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    <c:if test="${not empty sessionScope.user}">
      <a href="${cp}/diemthuong" class="lodi-drawer-link ${param.active == 'diemthuong' ? 'active' : ''}" style="--i:15"><span class="lodi-link-num">15</span><b class="lodi-link-label">Điểm thưởng</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
      <a href="${cp}/doitraservlet" class="lodi-drawer-link ${param.active == 'doitra' ? 'active' : ''}" style="--i:16"><span class="lodi-link-num">16</span><b class="lodi-link-label">Đổi trả hàng</b><i class="lodi-link-arrow" aria-hidden="true">↗</i></a>
    </c:if>
  </nav>
  <div class="lodi-3d-menu-foot lodi-drawer-footer">
    <c:choose>
      <c:when test="${not empty sessionScope.user}">
        <a class="lodi-drawer-member" href="${cp}/trangcanhan">
          <img src="${fn:escapeXml(avSrc)}" alt="" width="44" height="44">
          <span><small>LODI CLUB · MEMBER</small><b><c:out value="${empty sessionScope.user.hoten ? 'Khách hàng' : sessionScope.user.hoten}"/> · <c:out value="${empty sessionScope.user.diem ? 0 : sessionScope.user.diem}"/> điểm</b></span>
          <strong>Hồ sơ →</strong>
        </a>
      </c:when>
      <c:otherwise>
        <a class="lodi-drawer-member lodi-drawer-guest" href="${cp}/view/dangnhap.jsp"><span class="lodi-drawer-avatar" aria-hidden="true">♙</span><span><small>LODI CLUB · MEMBER</small><b>Đăng nhập để tham gia</b></span><strong>Đăng nhập →</strong></a>
      </c:otherwise>
    </c:choose>
    <div class="lodi-drawer-footnote"><span>HÀ NỘI, VIỆT NAM</span><i>•</i><span>100% AUTHENTIC</span></div>
  </div>
</aside>
<c:if test="${not empty sessionScope.user}"><script src="${cp}/js/lodi-hoso.js" defer></script><script src="${cp}/js/lodi-thongbao.js" defer></script></c:if>
<script src="${cp}/js/lodi-3d-menu.js" defer></script>
<script src="${cp}/js/lodi-search-suggestions.js" defer></script>
<script src="${cp}/js/lodi-yeuthich.js?v=20261213-global-favorite-count" data-ctx="${cp}"></script>
<script>
  (function () {
    var input = document.getElementById('searchInput');
    var result = document.getElementById('searchResult');
    if (!input || !result) return;
    document.addEventListener('click', function (event) {
      if (result.contains(event.target)) {
        input.blur();
        return;
      }
      if (!input.closest('.search').contains(event.target)) {
        result.style.display = 'none';
        input.blur();
      }
    });
    input.addEventListener('keydown', function (event) {
      if (event.key === 'Escape') {
        result.style.display = 'none';
        input.blur();
      }
    });
  })();
</script>
