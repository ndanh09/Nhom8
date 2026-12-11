<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%--
    KHỐI "VIDEO GIỚI THIỆU SẢN PHẨM" dùng chung cho trang chủ, trang sản phẩm, trang chi tiết sản phẩm và trang /video.
    Trang gọi đặt trước khi include (request attribute):
      dsVideo     : danh sách model.VideoGioiThieu lấy từ VideoGioiThieuDAO (rỗng/null = khối tự ẩn, không hiện gì)
      vdTieuDe    : tiêu đề khối
      vdPhu       : dòng nhỏ cạnh tiêu đề (có thể bỏ trống)
      vdXemTatCa  : true = hiện nút "Xem tất cả video" (trang /video)
    Cần nạp css/lodi-video.css ở <head> của trang gọi.
--%>
<c:if test="${not empty dsVideo}">
<c:set var="vdCp" value="${pageContext.request.contextPath}"/>
<section class="vd-section" id="video">
  <h2 class="section-title"><c:out value="${vdTieuDe}"/><c:if test="${not empty vdPhu}"><small><c:out value="${vdPhu}"/></small></c:if></h2>
  <div class="vd-grid">
    <c:forEach var="v" items="${dsVideo}">
      <article class="vd-card">
        <c:choose>
          <c:when test="${v.coAnh}">
            <a class="vd-thumb" href="${vdCp}/video?id=${v.id}"><img src="${vdCp}/image/${fn:escapeXml(v.hinhanh)}" alt="${fn:escapeXml(v.tieude)}" loading="lazy"><span class="vd-play"></span><span class="vd-tag">VIDEO</span></a>
          </c:when>
          <c:when test="${v.youtube}">
            <a class="vd-thumb" href="${vdCp}/video?id=${v.id}"><img src="${fn:escapeXml(v.youtubeThumb)}" alt="${fn:escapeXml(v.tieude)}" loading="lazy" referrerpolicy="no-referrer"><span class="vd-play"></span><span class="vd-tag">VIDEO</span></a>
          </c:when>
          <c:otherwise>
            <a class="vd-thumb no-img" href="${vdCp}/video?id=${v.id}" aria-label="${fn:escapeXml(v.tieude)}"><span class="vd-play"></span><span class="vd-tag">VIDEO</span></a>
          </c:otherwise>
        </c:choose>
        <div class="vd-body">
          <h3><a href="${vdCp}/video?id=${v.id}"><c:out value="${v.tieude}"/></a></h3>
          <p><c:out value="${v.motaHienThi}"/></p>
          <div class="vd-foot">
            <span><fmt:formatDate value="${v.ngaytao}" pattern="dd/MM/yyyy"/></span>
            <a href="${vdCp}/video?id=${v.id}">Xem video &rsaquo;</a>
          </div>
        </div>
      </article>
    </c:forEach>
  </div>
  <c:if test="${vdXemTatCa}">
    <div class="vd-more"><a href="${vdCp}/video" class="btn">Xem tất cả video</a></div>
  </c:if>
</section>
</c:if>
