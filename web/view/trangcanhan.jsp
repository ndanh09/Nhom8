<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Trang cá nhân khách hàng (Hoàng Thanh Sơn). Dữ liệu "hoSo" do TrangCaNhanServlet (/trangcanhan) nạp từ
     bảng dangky theo tài khoản đang đăng nhập - không có mật khẩu. Truy cập qua /trangcanhan, không mở trực tiếp file này. --%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<c:choose>
  <c:when test="${not empty hoSo.avatar and fn:startsWith(hoSo.avatar, 'avatar_')}"><c:set var="avSrc" value="${cp}/image/${hoSo.avatar}"/></c:when>
  <c:otherwise><c:set var="avSrc" value="${cp}/image/avatar_default.png"/></c:otherwise>
</c:choose>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Trang cá nhân - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${cp}/image/favicon.png">
<link rel="stylesheet" href="${cp}/css/fonts.css">
<link rel="stylesheet" href="${cp}/css/lodi.css">
<link rel="stylesheet" href="${cp}/css/lodi-extra.css">
<link rel="stylesheet" href="${cp}/css/lodi-hoso.css">
<link rel="stylesheet" href="${cp}/css/lodi-profile-dashboard.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="hoso"/></jsp:include>
<main class="profile-dashboard">
  <div class="profile-intro">
    <div>
      <span class="profile-kicker"><i></i> LODI STADIUM LOUNGE</span>
      <h1>Góc khán đài của bạn.</h1>
      <p>Theo dõi tài khoản, điểm thưởng và các đặc quyền dành riêng cho hội viên LODI CLUB.</p>
    </div>
    <span class="profile-season">THÀNH VIÊN LODI</span>
  </div>

  <c:if test="${not empty thanhCong}"><div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div><c:out value="${thanhCong}"/></div></div></c:if>
  <c:if test="${not empty loi}"><div class="alert error" style="display:flex"><span class="ico">!</span><div><c:out value="${loi}"/></div></div></c:if>

  <div class="profile-layout">
    <aside class="profile-sidebar">
      <div class="vip-card-wrapper">
      <section class="profile-member-card vip-pass-card">
        <span class="ticket-notch-left"></span><span class="ticket-notch-right"></span>
        <div class="profile-pass-heading">
          <div><span class="profile-club">LODI CLUB<sup>®</sup></span><span class="profile-member-label">STADIUM PASS · MEMBER</span></div>
          <span class="profile-verified" aria-label="Tài khoản thành viên"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M12 2 4 5v6c0 5 3.4 9.8 8 11 4.6-1.2 8-6 8-11V5l-8-3Z"/><path d="m9 12 2 2 4-4"/></svg></span>
        </div>
        <div class="profile-pass-user">
          <img src="${fn:escapeXml(avSrc)}" alt="" onerror="this.onerror=null;this.src='${cp}/image/avatar_default.png'">
          <div><h2><c:out value="${empty hoSo.hoten ? 'Khách hàng' : hoSo.hoten}"/></h2><p><c:out value="${hoSo.email}"/></p></div>
        </div>
        <div class="profile-points"><div><b><c:out value="${hoSo.diem}"/></b><span>ĐIỂM THƯỞNG KHẢ DỤNG</span></div><a href="${cp}/diemthuong">Xem điểm ↗</a></div>
        <div class="profile-pass-foot"><span>TRẠNG THÁI TÀI KHOẢN</span><c:choose><c:when test="${hoSo.trangthai == 'Đã khóa'}"><b class="is-locked">ĐÃ KHÓA</b></c:when><c:otherwise><b>ĐANG HOẠT ĐỘNG</b></c:otherwise></c:choose></div>
      </section>
      </div>
      <nav class="profile-nav" aria-label="Khu vực tài khoản">
        <a class="active" href="${cp}/trangcanhan"><span>01</span> Thông tin thành viên <b>›</b></a>
        <a href="${cp}/trangthaiservlet"><span>02</span> Đơn hàng &amp; tiến độ <b>↗</b></a>
        <a href="${cp}/doitraservlet"><span>03</span> Đổi trả &amp; khiếu nại <b>↗</b></a>
        <a href="${cp}/chatbot"><span>04</span> Trò chuyện với CSKH <b>●</b></a>
      </nav>
    </aside>

    <div class="profile-main-column">
    <section class="profile-main-card">
      <div class="profile-main-heading">
        <div>
          <span class="profile-eyebrow">TÀI KHOẢN THÀNH VIÊN</span>
          <h2>Hồ sơ thành viên</h2>
        </div>
        <div class="profile-heading-actions">
          <c:choose>
            <c:when test="${hoSo.trangthai == 'Đã khóa'}"><span class="profile-status is-locked">ĐÃ KHÓA</span></c:when>
            <c:otherwise><span class="profile-status">ĐANG HOẠT ĐỘNG</span></c:otherwise>
          </c:choose>
          <a class="profile-edit-button" href="${cp}/chinhsuathongtin"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 20h9"/><path d="M16.5 3.5a2.1 2.1 0 0 1 3 3L8 18l-4 1 1-4Z"/></svg>Chỉnh sửa</a>
        </div>
      </div>

      <div class="profile-details-grid">
        <div class="profile-detail"><i><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="3.5"/><path d="M5 20a7 7 0 0 1 14 0"/></svg></i><div><span>HỌ VÀ TÊN</span><b><c:out value="${empty hoSo.hoten ? 'Chưa cập nhật' : hoSo.hoten}"/></b></div></div>
        <div class="profile-detail"><i><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 16.9v3a2 2 0 0 1-2.2 2 19.8 19.8 0 0 1-8.6-3.1 19.5 19.5 0 0 1-6-6A19.8 19.8 0 0 1 2.1 4.2 2 2 0 0 1 4.1 2h3a2 2 0 0 1 2 1.7c.1 1 .4 1.9.7 2.8a2 2 0 0 1-.5 2.1L8.1 9.9a16 16 0 0 0 6 6l1.3-1.3a2 2 0 0 1 2.1-.4c.9.3 1.8.6 2.8.7a2 2 0 0 1 1.7 2Z"/></svg></i><div><span>SỐ ĐIỆN THOẠI</span><b><c:out value="${empty hoSo.sodienthoai ? 'Chưa cập nhật' : hoSo.sodienthoai}"/></b></div></div>
        <div class="profile-detail"><i><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg></i><div><span>EMAIL</span><b><c:out value="${hoSo.email}"/></b></div></div>
        <div class="profile-detail"><i><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 10c0 5-8 12-8 12S4 15 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></svg></i><div><span>ĐỊA CHỈ GIAO HÀNG</span><b><c:out value="${empty hoSo.diachi ? 'Chưa cập nhật' : hoSo.diachi}"/></b></div></div>
        <div class="profile-detail"><i class="is-gold"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 2v20M17 5H9.5a3.5 3.5 0 0 0 0 7H14a3.5 3.5 0 0 1 0 7H6"/></svg></i><div><span>ĐIỂM THƯỞNG</span><b><c:out value="${hoSo.diem}"/> điểm</b></div></div>
        <div class="profile-detail"><i><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg></i><div><span>CẬP NHẬT GẦN NHẤT</span><b><c:choose><c:when test="${empty hoSo.updatedAt}">Chưa cập nhật lần nào</c:when><c:otherwise><fmt:formatDate value="${hoSo.updatedAt}" pattern="dd/MM/yyyy HH:mm"/></c:otherwise></c:choose></b></div></div>
      </div>
    </section>

      <div class="profile-bento-row">
        <article class="profile-bento-card profile-orders-card">
          <span class="profile-eyebrow">THEO DÕI ĐƠN HÀNG</span>
          <h3>Đơn hàng &amp; tiến độ</h3>
          <p>Xem trạng thái xử lý, tiến độ in áo và giao hàng trong khu vực đơn hàng của bạn.</p>
          <a href="${cp}/trangthaiservlet">Mở theo dõi đơn hàng <b>↗</b></a>
        </article>
        <article class="profile-bento-card profile-rewards-card">
          <span class="profile-eyebrow">TRẠM ĐIỂM THƯỞNG</span>
          <strong><c:out value="${hoSo.diem}"/> ĐIỂM</strong>
          <p>Xem lịch sử tích lũy và các quyền lợi đang có trong tài khoản.</p>
          <a href="${cp}/diemthuong">Khám phá quyền lợi <b>↗</b></a>
        </article>
      </div>
      <div class="profile-account-links">
        <a href="${cp}/doimatkhau">Đổi mật khẩu</a>
        <a href="${cp}/doitraservlet">Yêu cầu đổi trả / khiếu nại</a>
        <a href="${cp}/chatbot">Liên hệ CSKH</a>
      </div>
    </div>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script src="${cp}/js/lodi-vip-card.js" defer></script>
</body>
</html>
