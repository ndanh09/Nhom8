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
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="hoso"/></jsp:include>
<main class="hoso-wrap">
  <div class="hoso-card">
    <div class="hoso-cover"><h1>Trang cá nhân</h1></div>
    <img class="hoso-avatar" src="${fn:escapeXml(avSrc)}" alt="Ảnh đại diện" onerror="this.onerror=null;this.src='${cp}/image/avatar_default.png'">
    <div class="hoso-id">
      <h2><c:out value="${empty hoSo.hoten ? 'Khách hàng' : hoSo.hoten}"/></h2>
      <p><c:out value="${hoSo.email}"/></p>
    </div>

    <c:if test="${not empty thanhCong}"><div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div><c:out value="${thanhCong}"/></div></div></c:if>
    <c:if test="${not empty loi}"><div class="alert error" style="display:flex"><span class="ico">!</span><div><c:out value="${loi}"/></div></div></c:if>

    <section class="hoso-sec">
      <h3>Thông tin cá nhân</h3>
      <div class="hoso-row"><span class="k">Họ và tên</span><span class="v ${empty hoSo.hoten ? 'trong' : ''}"><c:out value="${empty hoSo.hoten ? 'Chưa cập nhật' : hoSo.hoten}"/></span></div>
      <div class="hoso-row"><span class="k">Email</span><span class="v"><c:out value="${hoSo.email}"/></span></div>
      <div class="hoso-row"><span class="k">Số điện thoại</span><span class="v ${empty hoSo.sodienthoai ? 'trong' : ''}"><c:out value="${empty hoSo.sodienthoai ? 'Chưa cập nhật' : hoSo.sodienthoai}"/></span></div>
      <div class="hoso-row"><span class="k">Địa chỉ</span><span class="v ${empty hoSo.diachi ? 'trong' : ''}"><c:out value="${empty hoSo.diachi ? 'Chưa cập nhật' : hoSo.diachi}"/></span></div>
    </section>

    <section class="hoso-sec">
      <h3>Tài khoản</h3>
      <div class="hoso-row"><span class="k">Trạng thái</span><span class="v">
        <c:choose>
          <c:when test="${hoSo.trangthai == 'Đã khóa'}"><span class="hoso-badge khoa">Đã khóa</span></c:when>
          <c:otherwise><span class="hoso-badge ok">Đang hoạt động</span></c:otherwise>
        </c:choose>
      </span></div>
      <div class="hoso-row"><span class="k">Điểm thưởng</span><span class="v"><b><c:out value="${hoSo.diem}"/></b> điểm &nbsp;·&nbsp; <a href="${cp}/diemthuong" style="color:var(--gold-dark);font-weight:bold">Xem điểm thưởng</a></span></div>
      <div class="hoso-row"><span class="k">Cập nhật gần nhất</span><span class="v ${empty hoSo.updatedAt ? 'trong' : ''}">
        <c:choose>
          <c:when test="${empty hoSo.updatedAt}">Chưa cập nhật lần nào</c:when>
          <c:otherwise><fmt:formatDate value="${hoSo.updatedAt}" pattern="dd/MM/yyyy HH:mm"/></c:otherwise>
        </c:choose>
      </span></div>
    </section>

    <div class="hoso-actions">
      <a class="btn" href="${cp}/chinhsuathongtin">Tùy chỉnh thông tin</a>
      <a class="btn" href="${cp}/doimatkhau">Đổi mật khẩu</a>
      <a class="btn dark" href="${cp}/nguoidungservlet">Tiếp tục mua sắm</a>
    </div>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
</body>
</html>
