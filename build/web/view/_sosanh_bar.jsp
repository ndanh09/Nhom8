<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Thanh nổi "Đang so sánh n/2" + thông báo ngắn + JS cho nút "So sánh".
     Nhúng vào trang Sản phẩm và Chi tiết sản phẩm bằng <jsp:include page="_sosanh_bar.jsp"/>. --%>
<c:set var="ssN" value="${empty sessionScope.dsSoSanh ? 0 : fn:length(sessionScope.dsSoSanh)}"/>
<div class="ss-bar" id="ssBar" style="${ssN > 0 ? '' : 'display:none'}">
  <span>Đang so sánh <b id="ssBarCount">${ssN}</b>/2 sản phẩm</span>
  <a class="btn" href="${pageContext.request.contextPath}/sosanh">Xem so sánh</a>
</div>
<div class="ss-toast" id="ssToast" role="status" aria-live="polite"></div>
<script>window.SS_CTX = "${pageContext.request.contextPath}";</script>
<script src="${pageContext.request.contextPath}/js/sosanh.js"></script>
