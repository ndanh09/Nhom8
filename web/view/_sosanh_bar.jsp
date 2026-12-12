<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*,model.SoSanhSanPham,modeldao.SoSanhDAO"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%-- Thanh nổi "Đang so sánh n/2" + thông báo ngắn + JS cho nút "So sánh".
     Nhúng vào trang Sản phẩm và Chi tiết sản phẩm bằng <jsp:include page="_sosanh_bar.jsp"/>. --%>
<c:set var="ssN" value="${empty sessionScope.dsSoSanh ? 0 : fn:length(sessionScope.dsSoSanh)}"/>
<%
  List<String> __ssIds = new ArrayList<>();
  Object __ssSessionList = session.getAttribute("dsSoSanh");
  if (__ssSessionList instanceof List) synchronized (session) { __ssIds.addAll((List<String>) __ssSessionList); }
  LinkedHashMap<String, SoSanhSanPham> __ssAll = new SoSanhDAO().layTatCa();
  List<SoSanhSanPham> __ssItems = new ArrayList<>();
  for (String __id : __ssIds) { SoSanhSanPham __item = __ssAll.get(__id); if (__item != null) __ssItems.add(__item); }
  request.setAttribute("ssBarItems", __ssItems);
  request.setAttribute("ssBarEmptySlots", Math.max(0, 2 - __ssItems.size()));
%>
<div class="ss-bar lodi-compare-bar ${ssN > 0 ? 'is-collapsed' : ''}" id="ssBar" style="${ssN > 0 ? '' : 'display:none'}">
  <div class="lodi-compare-container">
    <div class="lodi-compare-info"><span class="lodi-compare-badge">COMPARE</span><span class="lodi-compare-count">Đang chọn <strong id="ssBarCount">${ssN}</strong>/2 sản phẩm</span><button type="button" class="lodi-compare-clear" id="ssBarClear">Xóa tất cả</button></div>
    <div class="lodi-compare-slots" id="compareSlots">
      <c:forEach var="sp" items="${ssBarItems}">
        <div class="lodi-slot filled" data-id="${fn:escapeXml(sp.ma)}"><img class="lodi-slot-img" src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty sp.hinhAnh ? sp.hinhAnh : 'default-prod.png')}" alt="${fn:escapeXml(sp.ten)}"><div class="lodi-slot-meta"><span class="lodi-slot-cat"><c:out value="${sp.danhMuc}"/></span><h4 class="lodi-slot-title"><c:out value="${sp.ten}"/></h4><span class="lodi-slot-price"><fmt:formatNumber value="${sp.gia}" pattern="#,###"/>đ</span></div><button type="button" class="lodi-slot-remove" data-ma="${fn:escapeXml(sp.ma)}" aria-label="Bỏ ${fn:escapeXml(sp.ten)} khỏi so sánh">×</button></div>
      </c:forEach>
      <c:forEach begin="1" end="${ssBarEmptySlots}"><div class="lodi-slot empty"><span class="lodi-slot-empty-icon">+</span><span class="lodi-slot-empty-text">Chọn thêm sản phẩm<br>để so sánh</span></div></c:forEach>
    </div>
    <div class="lodi-compare-actions"><a class="lodi-btn-primary" href="${pageContext.request.contextPath}/sosanh">Xem so sánh <span aria-hidden="true">↗</span></a><button type="button" id="ssBarToggle" class="lodi-btn-toggle" aria-label="Thu gọn thanh so sánh" title="Thu gọn thanh so sánh">↓</button><button type="button" id="ssBarClose" class="ss-bar-close" aria-label="Xóa toàn bộ sản phẩm so sánh" title="Xóa toàn bộ">×</button></div>
  </div>
</div>
<button type="button" class="lodi-compare-restore" id="ssBarRestore" style="display:none" aria-label="Mở thanh so sánh" title="Mở thanh so sánh"><span aria-hidden="true">↑</span><b id="ssRestoreCount">${ssN}</b></button>
<div class="ss-toast" id="ssToast" role="status" aria-live="polite"></div>
<script>window.SS_CTX = "${pageContext.request.contextPath}";</script>
<script src="${pageContext.request.contextPath}/js/sosanh.js?v=20261212-compare-price"></script>
