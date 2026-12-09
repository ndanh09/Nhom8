<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%--
    KHỐI "BÀI VIẾT GIỚI THIỆU" dùng chung cho trang chủ, trang sản phẩm và trang chi tiết sản phẩm.
    Trang gọi đặt trước khi include (request attribute):
      dsBaiDang   : danh sách model.BaiDang đã lấy từ BaiDangDAO (rỗng/null = khối tự ẩn, không hiện gì)
      bdTieuDe    : tiêu đề khối
      bdPhu       : dòng nhỏ cạnh tiêu đề (có thể bỏ trống)
      bdXemTatCa  : true = hiện nút "Xem tất cả bài viết" (trang /baidang)
    Cần nạp css/lodi-baidang.css ở <head> của trang gọi.
--%>
<c:if test="${not empty dsBaiDang}">
<c:set var="bdCp" value="${pageContext.request.contextPath}"/>
<section class="bd-section" id="baiviet">
  <h2 class="section-title"><c:out value="${bdTieuDe}"/><c:if test="${not empty bdPhu}"><small><c:out value="${bdPhu}"/></small></c:if></h2>
  <div class="bd-grid">
    <c:forEach var="b" items="${dsBaiDang}">
      <article class="bd-card">
        <c:choose>
          <c:when test="${b.coAnh}">
            <a class="bd-thumb" href="${bdCp}/baidang?id=${b.id}"><img src="${bdCp}/image/${fn:escapeXml(b.hinhanh)}" alt="${fn:escapeXml(b.tieude)}" loading="lazy"></a>
          </c:when>
          <c:otherwise>
            <a class="bd-thumb no-img" href="${bdCp}/baidang?id=${b.id}" aria-label="${fn:escapeXml(b.tieude)}"></a>
          </c:otherwise>
        </c:choose>
        <div class="bd-body">
          <h3><a href="${bdCp}/baidang?id=${b.id}"><c:out value="${b.tieude}"/></a></h3>
          <p><c:out value="${b.tomTatHienThi}"/></p>
          <div class="bd-foot">
            <span><fmt:formatDate value="${b.ngaytao}" pattern="dd/MM/yyyy"/></span>
            <a href="${bdCp}/baidang?id=${b.id}">Đọc tiếp &rsaquo;</a>
          </div>
        </div>
      </article>
    </c:forEach>
  </div>
  <c:if test="${bdXemTatCa}">
    <div class="bd-more"><a href="${bdCp}/baidang" class="btn">Xem tất cả bài viết</a></div>
  </c:if>
</section>
</c:if>
