<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%-- Trang THÔNG BÁO của khách hàng: cảnh cáo vì đánh giá vi phạm, khóa / mở khóa tài khoản.
     Dữ liệu do ThongBaoServlet (/thongbao) gắn vào request. Chỉ hiển thị thông báo của chính tài khoản đang đăng nhập. --%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Thông báo - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-thongbao.css">
</head>
<body>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="thongbao"/></jsp:include>
<main class="container">
  <div class="breadcrumb">
    <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo; <span>Thông báo</span>
  </div>

  <section class="tb-box">
    <h2>Thông báo của tôi</h2>
    <p class="tb-sub">Các thông báo từ cửa hàng về tài khoản của bạn: cảnh cáo đánh giá vi phạm, khóa hoặc mở khóa tài khoản.</p>

    <c:if test="${soCanhCao > 0}">
      <div class="tb-status">
        <span class="tb-dots"><c:forEach var="k" begin="1" end="${toiDaCanhCao}"><i class="${k <= soCanhCao ? 'on' : ''}"></i></c:forEach></span>
        <span><b>Tài khoản của bạn có ${soCanhCao}/${toiDaCanhCao} lần cảnh cáo.</b> Đủ ${toiDaCanhCao} lần, tài khoản sẽ bị khóa tự động.</span>
        <a href="${cp}/danhgia?action=cuatoi">Xem đánh giá của tôi</a>
      </div>
    </c:if>

    <c:if test="${chuaDoc > 0}">
      <div class="tb-tools">
        <span class="tb-sub" style="margin:0">Bạn có <b>${chuaDoc}</b> thông báo chưa đọc.</span>
        <form method="post" action="${cp}/thongbao">
          <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
          <input type="hidden" name="action" value="docTatCa">
          <button type="submit" class="tb-read-all">Đánh dấu tất cả đã đọc</button>
        </form>
      </div>
    </c:if>

    <c:choose>
      <c:when test="${empty dsThongBao}">
        <div class="tb-empty">Bạn chưa có thông báo nào.</div>
      </c:when>
      <c:otherwise>
        <c:forEach var="t" items="${dsThongBao}">
          <article class="tb-item ${t.loai} ${t.daDoc ? '' : 'new'}">
            <div class="ic">
              <c:choose>
                <c:when test="${t.canhCao}">&#9888;&#65039;</c:when>
                <c:when test="${t.khoa}">&#128274;</c:when>
                <c:when test="${t.moKhoa}">&#128275;</c:when>
                <c:otherwise>&#128276;</c:otherwise>
              </c:choose>
            </div>
            <div>
              <h3><c:out value="${t.tieuDe}"/><c:if test="${not t.daDoc}"><span class="tag-new">Mới</span></c:if></h3>
              <p><c:out value="${t.noiDung}"/></p>
              <time><fmt:formatDate value="${t.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></time>
              <c:if test="${t.canhCao}"><a class="tb-link" href="${cp}/danhgia?action=cuatoi">Xem đánh giá của tôi</a></c:if>
            </div>
          </article>
        </c:forEach>

        <c:if test="${tongTrang > 1}">
          <div class="tb-pager">
            <c:choose>
              <c:when test="${trang > 1}"><c:url var="uTruoc" value="/thongbao"><c:param name="trang" value="${trang - 1}"/></c:url><a href="${uTruoc}">&laquo; Trang trước</a></c:when>
              <c:otherwise><span class="dis">&laquo; Trang trước</span></c:otherwise>
            </c:choose>
            <span class="cur">${trang} / ${tongTrang}</span>
            <c:choose>
              <c:when test="${trang < tongTrang}"><c:url var="uSau" value="/thongbao"><c:param name="trang" value="${trang + 1}"/></c:url><a href="${uSau}">Trang sau &raquo;</a></c:when>
              <c:otherwise><span class="dis">Trang sau &raquo;</span></c:otherwise>
            </c:choose>
          </div>
        </c:if>
      </c:otherwise>
    </c:choose>
  </section>
</main>
<jsp:include page="_lodi_footer.jsp"/>
</body>
</html>
