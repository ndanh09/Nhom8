<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Đơn hàng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-orders-page.css?v=20261213-order-toggle-switch">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="donhang"/></jsp:include>
<main class="container order-page">
  <div class="orders-heading">
    <div class="orders-heading-main">
      <h1>Đơn hàng của bạn</h1>
      <span class="orders-heading-tag">Trạng thái đơn hàng</span>
    </div>
    <div class="orders-heading-actions">
      <a href="${pageContext.request.contextPath}/xuatlichsudonhang" class="order-utility-btn"><span aria-hidden="true">⇩</span> Xuất lịch sử Excel</a>
      <a href="${pageContext.request.contextPath}/khieunaiservlet" class="order-utility-btn"><span class="complaint-icon" aria-hidden="true">⚠</span> Khiếu nại của tôi</a>
    </div>
  </div>
  <c:if test="${not empty message}">
    <div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div>${message}</div></div>
    <% session.removeAttribute("message"); %>
  </c:if>
  <c:if test="${not empty error}">
    <div class="alert error" style="display:flex"><span class="ico">!</span><div>${error}</div></div>
    <% session.removeAttribute("error"); %>
  </c:if>
  <nav class="order-tabs" aria-label="Phân loại đơn hàng">
    <button type="button" class="order-tab is-active" data-order-filter="all">Tất cả đơn hàng <b data-order-count="all">0</b></button>
    <button type="button" class="order-tab" data-order-filter="in-progress">Đang xử lý &amp; Vận chuyển <b data-order-count="in-progress">0</b></button>
    <button type="button" class="order-tab" data-order-filter="pending-review">Đơn hàng đã giao và chờ đánh giá <b data-order-count="pending-review">0</b></button>
    <button type="button" class="order-tab" data-order-filter="reviewed">Đơn hàng đã đánh giá <b data-order-count="reviewed">0</b></button>
  </nav>

  <section class="order-list" id="ordersListContainer">
    <c:choose>
      <c:when test="${not empty listNhomDon}">
        <c:forEach var="grp" items="${listNhomDon}">
          <c:set var="orderStep" value="1"/>
          <c:set var="hasProgressItem" value="false"/>
          <c:set var="hasPendingReviewItem" value="false"/>
          <c:set var="hasReviewedItem" value="false"/>
          <c:set var="hasAwaitingReceipt" value="false"/>
          <c:set var="hasActiveItem" value="false"/>
          <c:set var="coTheKhieuNai" value="false"/>
          <c:forEach var="itemState" items="${grp.dong}">
            <c:if test="${itemState.tinhtrang != 3}"><c:set var="hasActiveItem" value="true"/></c:if>
            <c:if test="${itemState.tinhtrang == 0 || itemState.tinhtrang == 5 || itemState.tinhtrang == 1}">
              <c:set var="hasProgressItem" value="true"/>
              <c:if test="${itemState.tinhtrang == 5 and orderStep < 2}"><c:set var="orderStep" value="2"/></c:if>
              <c:if test="${itemState.tinhtrang == 1 and orderStep < 3}"><c:set var="orderStep" value="3"/></c:if>
            </c:if>
            <c:if test="${itemState.tinhtrang == 4 || (itemState.tinhtrang == 2 and !itemState.daDanhGia)}">
              <c:set var="hasPendingReviewItem" value="true"/><c:set var="orderStep" value="4"/>
            </c:if>
            <c:if test="${itemState.tinhtrang == 4}"><c:set var="hasAwaitingReceipt" value="true"/></c:if>
            <c:if test="${itemState.tinhtrang == 2 and itemState.daDanhGia}"><c:set var="hasReviewedItem" value="true"/><c:set var="orderStep" value="4"/></c:if>
            <c:if test="${itemState.tinhtrang == 1 || itemState.tinhtrang == 2 || itemState.tinhtrang == 4}"><c:set var="coTheKhieuNai" value="true"/></c:if>
          </c:forEach>
          <c:if test="${not hasActiveItem}"><c:set var="orderStep" value="0"/></c:if>
          <c:set var="orderProgressWidth" value="0%"/>
          <c:choose><c:when test="${orderStep >= 4}"><c:set var="orderProgressWidth" value="100%"/></c:when><c:when test="${orderStep == 3}"><c:set var="orderProgressWidth" value="66.67%"/></c:when><c:when test="${orderStep == 2}"><c:set var="orderProgressWidth" value="33.33%"/></c:when></c:choose>
          <c:set var="orderCategory" value="other"/>
          <c:choose>
            <c:when test="${hasProgressItem}"><c:set var="orderCategory" value="in-progress"/></c:when>
            <c:when test="${hasPendingReviewItem}"><c:set var="orderCategory" value="pending-review"/></c:when>
            <c:when test="${hasReviewedItem}"><c:set var="orderCategory" value="reviewed"/></c:when>
          </c:choose>
          <c:set var="orderStatusLabel" value="Chờ xác nhận"/>
          <c:choose>
            <c:when test="${not hasActiveItem}"><c:set var="orderStatusLabel" value="Đã hủy"/></c:when>
            <c:when test="${hasAwaitingReceipt}"><c:set var="orderStatusLabel" value="Đã giao - chờ bạn xác nhận"/></c:when>
            <c:when test="${hasPendingReviewItem}"><c:set var="orderStatusLabel" value="Đã nhận - chờ đánh giá"/></c:when>
            <c:when test="${hasReviewedItem}"><c:set var="orderStatusLabel" value="Đã nhận hàng"/></c:when>
            <c:when test="${orderStep == 3}"><c:set var="orderStatusLabel" value="Đang giao hàng"/></c:when>
            <c:when test="${orderStep == 2}"><c:set var="orderStatusLabel" value="Đã xác nhận"/></c:when>
          </c:choose>

          <article class="order-card" data-order-category="${orderCategory}">
            <header class="order-card-head">
              <button type="button" class="order-card-toggle" data-order-toggle aria-expanded="false">
                <span class="order-card-summary">
                  <span class="order-card-id"><b>#ORD-${grp.maHienThi}</b><span>Ngày mua: <strong><fmt:formatDate value="${grp.ngaymua}" pattern="dd/MM/yyyy HH:mm"/></strong></span></span>
                  <span class="order-system-status">Trạng thái hệ thống: <strong>${orderStatusLabel}</strong></span>
                </span>
                <span class="order-toggle-icon" aria-hidden="true"></span>
              </button>
            </header>

            <div class="order-card-details">
              <div class="order-card-details-inner">
            <section class="order-tracking" aria-label="Theo dõi hành trình đơn hàng">
              <div class="order-tracking-head"><b>Theo dõi hành trình đơn hàng</b><span class="order-current-status ${orderStep == 4 ? 'is-delivered' : ''}">${orderStatusLabel}</span></div>
              <div class="order-timeline ${orderStep == 0 ? 'is-cancelled' : ''}">
                <div class="order-timeline-rail"><span style="width:${orderProgressWidth}"></span></div>
                <c:forEach var="step" begin="1" end="4">
                  <div class="order-timeline-step ${orderStep >= step ? 'is-done' : ''} ${orderStep == step ? 'is-current' : ''}">
                    <span class="order-step-dot"><c:choose><c:when test="${orderStep > step}">✓</c:when><c:otherwise>${step}</c:otherwise></c:choose></span>
                    <b><c:choose><c:when test="${step == 1}">Đã đặt hàng</c:when><c:when test="${step == 2}">Đã xác nhận</c:when><c:when test="${step == 3}">Đang giao hàng</c:when><c:otherwise>Giao hàng thành công</c:otherwise></c:choose></b>
                    <small><c:if test="${step == 1}"><fmt:formatDate value="${grp.ngaymua}" pattern="dd/MM HH:mm"/></c:if><c:if test="${step == orderStep and step != 1}">${orderStatusLabel}</c:if></small>
                  </div>
                </c:forEach>
              </div>
              <c:if test="${not hasActiveItem}"><div class="order-cancel-note">Đơn hàng này đã bị hủy.</div></c:if>
            </section>

            <div class="order-items-scroll">
              <table class="order-items-table">
                <thead><tr><th>Sản phẩm</th><th>Size</th><th>Số lượng</th><th>Tổng giá</th><th>Trạng thái</th><th>Chức năng</th></tr></thead>
                <tbody>
                  <c:forEach var="order" items="${grp.dong}">
                    <tr class="order-row" data-name="${not empty order.tensanpham ? order.tensanpham : order.masanpham}">
                      <td class="pname"><c:choose><c:when test="${not empty order.tensanpham}">${order.tensanpham}</c:when><c:otherwise>${order.masanpham}</c:otherwise></c:choose><c:set var="inItem" value="${order}"/><c:set var="showTienDoIn" value="true"/><%@ include file="_inan_dong.jspf" %></td>
                      <td>${order.kichco}</td><td>${order.soluong}</td>
                      <td class="order-price"><b><fmt:formatNumber value="${order.giaban * order.soluong}" type="number" groupingUsed="true"/>đ</b></td>
                      <td><c:choose>
                        <c:when test="${order.tinhtrang == 0}"><span class="badge status-pending">Chờ xác nhận</span></c:when>
                        <c:when test="${order.tinhtrang == 5}"><span class="badge status-confirmed">Đã xác nhận</span></c:when>
                        <c:when test="${order.tinhtrang == 1}"><span class="badge status-shipping">Đang giao</span></c:when>
                        <c:when test="${order.tinhtrang == 4}"><span class="badge status-delivered">Đã giao - chờ bạn xác nhận</span></c:when>
                        <c:when test="${order.tinhtrang == 2}"><span class="badge status-completed">Đã nhận</span></c:when>
                        <c:otherwise><span class="badge status-cancelled">Hủy đơn</span></c:otherwise>
                      </c:choose></td>
                      <td class="order-item-actions">
                        <c:if test="${order.donhangKhoa}"><span class="badge status-cancelled">Đơn đang bị khóa</span></c:if>
                        <c:if test="${!order.donhangKhoa && (order.tinhtrang == 0 || order.tinhtrang == 5 || order.tinhtrang == 1)}"><form action="${pageContext.request.contextPath}/trangthaiservlet" method="POST" onsubmit="return handleCancelOrder(event);"><input type="hidden" name="action" value="cancel"/><input type="hidden" name="matrangthai" value="${order.matrangthai}"/><button type="submit" class="btn mini ghost">${grp.soDong > 1 ? 'Hủy sản phẩm này' : 'Hủy đơn hàng'}</button></form></c:if>
                        <c:if test="${!order.donhangKhoa && order.tinhtrang == 4}"><form action="${pageContext.request.contextPath}/trangthaiservlet" method="POST" onsubmit="return confirm('Xác nhận bạn đã nhận được hàng?');"><input type="hidden" name="action" value="confirmReceived"/><input type="hidden" name="matrangthai" value="${order.matrangthai}"/><button type="submit" class="btn mini">Đã nhận hàng</button></form></c:if>
                        <c:if test="${!order.donhangKhoa && order.tinhtrang == 2}"><a href="${pageContext.request.contextPath}/doitraservlet" class="btn mini return-order">Yêu cầu hoàn trả</a></c:if>
                        <c:if test="${order.tinhtrang == 2 && order.daDanhGia && !order.coMau}"><span class="btn mini review-done" aria-disabled="true">Đã đánh giá đơn hàng</span></c:if>
                        <c:if test="${order.tinhtrang == 2 && !order.daDanhGia && !order.coMau}"><c:url var="reviewProductUrl" value="/chitietsanpham"><c:param name="ma" value="${order.masanpham}"/><c:param name="madonhang" value="${order.madonhang}"/></c:url><a href="${reviewProductUrl}#danhgia" class="btn mini">Viết đánh giá</a></c:if>
                      </td>
                    </tr>
                  </c:forEach>
                  <c:forEach var="quaTang" items="${grp.quaTang}"><tr class="gift-row"><td class="pname">🎁 Quà tặng kèm: <b><c:out value="${quaTang}"/></b></td><td>—</td><td>1</td><td class="order-price"><b>Miễn phí</b></td><td><span class="badge status-confirmed">Tặng kèm</span></td><td>—</td></tr></c:forEach>
                </tbody>
              </table>
            </div>

            <footer class="order-card-foot">
              <div class="order-card-actions">
                <a href="${pageContext.request.contextPath}/hoadonservlet?madonhang=${grp.madonhang}" class="order-foot-btn">Xem hóa đơn</a>
                <c:if test="${grp.madonhang > 0 && coTheKhieuNai}"><a href="${pageContext.request.contextPath}/khieunaiservlet?madonhang=${grp.madonhang}" class="order-foot-btn">Khiếu nại</a></c:if>
              </div>
              <div class="order-total-label"><b>Tổng đơn hàng #ORD-${grp.maHienThi}</b><c:if test="${grp.phiVanChuyen > 0}"><small>(gồm phí vận chuyển <fmt:formatNumber value="${grp.phiVanChuyen}" type="number" groupingUsed="true"/>đ)</small></c:if><strong><fmt:formatNumber value="${grp.tongTien}" type="number" groupingUsed="true"/>đ</strong></div>
            </footer>
              </div>
            </div>
          </article>
        </c:forEach>
      </c:when>
      <c:otherwise><div class="orders-empty"><span>📦</span><h3>Bạn chưa có đơn hàng nào</h3><p>Khám phá sản phẩm mới và đặt đơn đầu tiên của bạn.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">Mua sắm ngay</a></div></c:otherwise>
    </c:choose>
    <div class="orders-empty orders-filter-empty" hidden><span>📦</span><h3>Không có đơn hàng trong mục này</h3><p>Thử chọn một trạng thái khác để xem đơn hàng.</p></div>
  </section>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<c:if test="${not empty sessionScope.dgThanks}">
  <script type="text/javascript">window.alert('Cảm ơn đã đánh giá!');</script>
  <c:remove var="dgThanks" scope="session"/>
</c:if>
<script>
            window.addEventListener("scroll", function () {
                const btn = document.querySelector(".back-top");
                if (window.scrollY > 300) {
                    btn.style.display = "flex";
                } else {
                    btn.style.display = "none";
                }
            });

            function handleCancelOrder(event) {
                var check = confirm("Bạn có chắc chắn muốn hủy đơn hàng này không?");
                if (check) {
                    alert("Hủy thành công!");
                    return true;
                }
                event.preventDefault();
                return false;
            }

            // ============ USER MENU DROPDOWN (đồng bộ) ============
            const userMenu = document.getElementById("userMenu");
            if (userMenu) {
                userMenu.addEventListener("click", function (e) {
                    e.stopPropagation();
                    this.classList.toggle("active");
                });
                document.addEventListener("click", function () {
                    userMenu.classList.remove("active");
                });
            }

            // ============ TÌM KIẾM GỢI Ý SẢN PHẨM (toàn hệ thống, bên trang Sản phẩm) ============
            // Gõ tên sản phẩm -> gợi ý ra sản phẩm bên trang "nguoidung" (không phải
            // chỉ sản phẩm đã có trong đơn hàng) -> bấm vào gợi ý sẽ nhảy sang trang
            // Sản phẩm và nhấp nháy vàng đúng sản phẩm đó.
            const searchInput = document.getElementById("searchInput");
            const searchResult = document.getElementById("searchResult");
            const allProducts = document.querySelectorAll("#allProductsData .sp-item");

            function removeVietnamese(str) {
                return str
                    .normalize("NFD")
                    .replace(/[\u0300-\u036f]/g, "")
                    .toLowerCase();
            }

            if (searchInput) {
                searchInput.addEventListener("keyup", function () {
                    let keyword = removeVietnamese(this.value.trim());
                    searchResult.innerHTML = "";
                    if (keyword === "") {
                        searchResult.style.display = "none";
                        return;
                    }
                    let count = 0;
                    allProducts.forEach(sp => {
                        let name = sp.getAttribute("data-name");
                        if (name) {
                            let nameSearch = removeVietnamese(name);
                            if (nameSearch.includes(keyword)) {
                                let item = document.createElement("div");
                                item.className = "search-item";
                                item.innerHTML = name;
                                item.onclick = function () {
                                    // Nhảy sang trang Sản phẩm (nguoidung) và nhấp nháy vàng đúng sản phẩm đó
                                    window.location.href = "${pageContext.request.contextPath}/nguoidungservlet?highlight=" + encodeURIComponent(name);
                                };
                                searchResult.appendChild(item);
                                count++;
                            }
                        }
                    });
                    if (count > 0) {
                        searchResult.style.display = "block";
                    } else {
                        searchResult.innerHTML = `<div class="search-item">Không tìm thấy sản phẩm phù hợp</div>`;
                        searchResult.style.display = "block";
                    }
                });

                document.addEventListener("click", function (e) {
                    if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) {
                        searchResult.style.display = "none";
                    }
                });
            }
        </script>
<script>
  (function () {
    var tabs = document.querySelectorAll("[data-order-filter]");
    var cards = Array.prototype.slice.call(document.querySelectorAll(".order-card[data-order-category]"));
    var emptyState = document.querySelector(".orders-filter-empty");
    document.querySelectorAll("[data-order-toggle]").forEach(function (toggle) {
      toggle.addEventListener("click", function () {
        var card = toggle.closest(".order-card");
        if (!card) return;
        var isOpen = card.classList.toggle("is-open");
        toggle.setAttribute("aria-expanded", isOpen ? "true" : "false");
      });
    });
    tabs.forEach(function (tab) {
      var category = tab.getAttribute("data-order-filter");
      var count = category === "all" ? cards.length : cards.filter(function (card) { return card.dataset.orderCategory === category; }).length;
      var badge = tab.querySelector("[data-order-count]");
      if (badge) badge.textContent = count;
      tab.addEventListener("click", function () {
        tabs.forEach(function (item) { item.classList.toggle("is-active", item === tab); });
        var shown = 0;
        cards.forEach(function (card) {
          var visible = category === "all" || card.dataset.orderCategory === category;
          card.hidden = !visible;
          if (visible) shown++;
        });
        if (emptyState) emptyState.hidden = cards.length === 0 || shown > 0;
      });
    });
  })();
</script>
</body>
</html>
