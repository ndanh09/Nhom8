<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Khuyến mãi - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-voucher-page.css?v=20261213-voucher-filter-match">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="khuyenmai"/></jsp:include>
<main class="container">
  <c:set var="voucherProductCount" value="${empty listMa ? 0 : fn:length(listMa)}"/>
  <c:set var="voucherShippingCount" value="${empty listMaVC ? 0 : fn:length(listMaVC)}"/>
  <section class="voucher-menu" aria-label="Menu mã giảm giá">
    <div class="voucher-menu-controls">
    <label class="voucher-menu-search voucher-search-box" for="searchVoucher"><span aria-hidden="true">⌕</span><input type="search" id="searchVoucher" placeholder="Tìm theo mã hoặc tên phiếu giảm giá..." autocomplete="off"></label>
      <div class="voucher-filter-group" role="group" aria-label="Lọc loại mã giảm giá">
        <button type="button" class="voucher-filter is-active" data-voucher-filter="all" aria-pressed="true">Tất cả (${voucherProductCount + voucherShippingCount})</button>
        <button type="button" class="voucher-filter" data-voucher-filter="product" aria-pressed="false"><span class="voucher-filter-icon product">▣</span> Giảm tiền hàng (${voucherProductCount})</button>
        <button type="button" class="voucher-filter" data-voucher-filter="shipping" aria-pressed="false"><span class="voucher-filter-icon shipping">♧</span> Phí vận chuyển (${voucherShippingCount})</button>
      </div>
    </div>
    <div class="voucher-menu-status">
      <p><b>HƯỚNG DẪN:</b> Mã giảm tiền hàng dùng ở giỏ hàng; mã vận chuyển dùng tại bước thanh toán.</p>
      <a href="${pageContext.request.contextPath}/giohangservlet">Mở giỏ hàng <span aria-hidden="true">→</span></a>
    </div>
  </section>

  <div class="page-head voucher-products-head">
    <h2 class="section-title">Mã giảm giá<small>ƯU ĐÃI ĐANG KHẢ DỤNG</small></h2>
    <p>Danh sách mã giảm giá đang khả dụng - áp dụng ngay khi thanh toán để nhận ưu đãi.</p>
  </div>
  <c:choose>
    <c:when test="${not empty listMa}">
      <div class="coupon-grid" id="couponGrid">
        <c:forEach var="ma" items="${listMa}">
          <div class="coupon-card is-product voucher-menu-card" data-voucher-type="product" data-code="${fn:toLowerCase(ma.magiamgia)}" data-name="${fn:toLowerCase(ma.tenphieu)}">
            <div class="coupon-side">
              <span class="voucher-side-icon voucher-money-icon" aria-hidden="true">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 9h.01M18 15h.01"/></svg>
              </span>
              <c:choose>
                <c:when test="${ma.loaigiam == 0}">
                  <b><fmt:formatNumber value="${ma.giatrigiam}" type="number" groupingUsed="true"/>đ</b>
                  <small>Giảm sản phẩm</small>
                </c:when>
                <c:otherwise>
                  <b>${ma.giatrigiam}%</b>
                  <small>Giảm sản phẩm</small>
                </c:otherwise>
              </c:choose>
            </div>
            <div class="coupon-body">
              <div class="coupon-code-row">
                <div class="coupon-code">${ma.magiamgia}</div>
                <span class="voucher-type-pill product"><span aria-hidden="true">ⓘ</span> Giảm tiền hàng</span>
              </div>
              <div class="coupon-name">${ma.tenphieu}</div>
              <ul class="coupon-info">
                <c:if test="${ma.dieukien > 0}">
                  <li>Đơn tối thiểu <fmt:formatNumber value="${ma.dieukien}" type="number" groupingUsed="true"/>đ</li>
                </c:if>
                <c:if test="${ma.loaigiam != 0 && ma.giamtoida > 0}">
                  <li>Giảm tối đa <fmt:formatNumber value="${ma.giamtoida}" type="number" groupingUsed="true"/>đ</li>
                </c:if>
                <li class="voucher-availability">Còn <b>${ma.soluong}</b> lượt <span>•</span> HSD: <fmt:formatDate value="${ma.ngayketthuc}" pattern="dd/MM/yyyy"/></li>
              </ul>
              <div class="coupon-actions">
                <button type="button" class="btn ghost mini" onclick="copyCode('${ma.magiamgia}')">Sao chép</button>
                <%-- Không áp mã ngay: chỉ đưa khách sang giỏ hàng kèm mã, khách tự tích chọn sản phẩm rồi bấm ÁP DỤNG ở đó. --%>
                <a href="${pageContext.request.contextPath}/giohangservlet?magiamgia=${fn:escapeXml(ma.magiamgia)}" class="btn mini">Dùng ngay</a>
              </div>
            </div>
          </div>
        </c:forEach>
      </div>
      <div class="cart-empty search-empty" id="searchEmpty">
        <h3>Không tìm thấy mã giảm giá phù hợp</h3>
        <p>Thử tìm với từ khoá khác nhé.</p>
      </div>
    </c:when>
    <c:otherwise>
      <div class="cart-empty">
        <div class="big">&#127903;</div>
        <h3>Hiện chưa có mã giảm giá sản phẩm nào khả dụng</h3>
        <p>Hãy quay lại sau để không bỏ lỡ những ưu đãi hấp dẫn từ LODI.</p>
      </div>
    </c:otherwise>
  </c:choose>

  <%-- MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh): khách nhập ở bước Thanh toán, không áp ở giỏ hàng --%>
  <c:if test="${not empty listMaVC}">
    <div class="page-head voucher-shipping-head" style="margin-top:42px">
      <h2 class="section-title">Mã giảm giá vận chuyển<small>GIẢM PHÍ GIAO HÀNG</small></h2>
      <p>Nhập mã ở bước <b>Thanh toán</b> (sau khi chọn tỉnh/thành và phương thức giao hàng). Dùng được cùng lúc với mã giảm giá sản phẩm.</p>
    </div>
    <div class="coupon-grid">
      <c:forEach var="mv" items="${listMaVC}">
        <div class="coupon-card is-shipping voucher-menu-card" data-voucher-type="shipping" data-code="${fn:toLowerCase(mv.ma)}" data-name="${fn:toLowerCase(mv.tenphieu)}">
          <div class="coupon-side">
            <span class="voucher-side-icon voucher-truck-icon" aria-hidden="true">
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z"/><circle cx="7.5" cy="18" r="1.7"/><circle cx="18" cy="18" r="1.7"/></svg>
            </span>
            <b><c:out value="${mv.nhanLon}"/></b>
            <small>Giảm ship</small>
          </div>
          <div class="coupon-body">
            <div class="coupon-code-row">
              <div class="coupon-code"><c:out value="${mv.ma}"/></div>
              <span class="voucher-type-pill shipping"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z"/><circle cx="7.5" cy="18" r="1.7"/><circle cx="18" cy="18" r="1.7"/></svg> Phí vận chuyển</span>
            </div>
            <div class="coupon-name"><c:out value="${mv.tenphieu}"/></div>
            <ul class="coupon-info">
              <c:if test="${mv.dieukien > 0}">
                <li>Đơn tối thiểu <fmt:formatNumber value="${mv.dieukien}" type="number" groupingUsed="true"/>đ</li>
              </c:if>
              <li class="voucher-shipping-method">Áp dụng: <c:out value="${mv.tenApDung}"/></li>
              <li class="voucher-availability">Còn <b>${mv.soluong}</b> lượt <span>•</span> HSD: ${mv.ngayKetThucText}</li>
            </ul>
            <div class="coupon-actions">
              <button type="button" class="btn ghost mini" onclick="copyCode('<c:out value="${mv.ma}"/>')">Sao chép</button>
              <a href="${pageContext.request.contextPath}/giohangservlet" class="btn mini">Đi tới giỏ hàng</a>
            </div>
          </div>
        </div>
      </c:forEach>
    </div>
  </c:if>
</main>
<div id="toasts"><div class="toast success copy-toast" id="copyToast" style="display:none" data-lodi="1"><span class="ico">&#10003;</span><div class="txt"><b>Đã sao chép mã giảm giá!</b></div></div></div>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
            function copyCode(code) {
                navigator.clipboard.writeText(code).then(function () {
                    var toast = document.getElementById("copyToast");
                    toast.classList.add("show");
                    setTimeout(function () {
                        toast.classList.remove("show");
                    }, 1800);
                }).catch(function () {
                    alert("Mã giảm giá: " + code);
                });
            }

            var voucherSearchInput = document.getElementById("searchVoucher");
            var activeVoucherFilter = "all";
            function filterVoucherCards() {
                var keyword = voucherSearchInput ? voucherSearchInput.value.trim().toLocaleLowerCase("vi") : "";
                var productMatches = 0;
                document.querySelectorAll(".voucher-menu-card").forEach(function (card) {
                    var type = card.getAttribute("data-voucher-type") || "";
                    var code = card.getAttribute("data-code") || "";
                    var name = card.getAttribute("data-name") || "";
                    var matchesType = activeVoucherFilter === "all" || activeVoucherFilter === type;
                    var matchesText = !keyword || code.indexOf(keyword) !== -1 || name.indexOf(keyword) !== -1;
                    var visible = matchesType && matchesText;
                    card.style.display = visible ? "" : "none";
                    if (visible && type === "product") productMatches++;
                });
                var emptyBox = document.getElementById("searchEmpty");
                if (emptyBox) emptyBox.classList.toggle("show", activeVoucherFilter !== "shipping" && productMatches === 0);
            }
            document.querySelectorAll("[data-voucher-filter]").forEach(function (button) {
                button.addEventListener("click", function () {
                    activeVoucherFilter = this.getAttribute("data-voucher-filter") || "all";
                    document.querySelectorAll("[data-voucher-filter]").forEach(function (item) {
                        var selected = item === button;
                        item.classList.toggle("is-active", selected);
                        item.setAttribute("aria-pressed", selected ? "true" : "false");
                    });
                    filterVoucherCards();
                });
            });
            if (voucherSearchInput) {
                voucherSearchInput.addEventListener("input", filterVoucherCards);
            }

            // ============ TÌM KIẾM GỢI Ý SẢN PHẨM (toàn hệ thống, bên trang Sản phẩm) ============
            // Gõ tên sản phẩm -> gợi ý ra sản phẩm bên trang "nguoidung" -> bấm vào
            // gợi ý sẽ nhảy sang trang Sản phẩm và nhấp nháy vàng đúng sản phẩm đó.
            (function () {
                var searchInput = document.getElementById("searchInput");
                var searchResult = document.getElementById("searchResult");
                var allProducts = document.querySelectorAll("#allProductsData .sp-item");

                function removeVietnamese(str) {
                    return str
                        .normalize("NFD")
                        .replace(/[\u0300-\u036f]/g, "")
                        .toLowerCase();
                }

                if (searchInput) {
                    searchInput.addEventListener("keyup", function () {
                        var keyword = removeVietnamese(this.value.trim());
                        searchResult.innerHTML = "";
                        if (keyword === "") {
                            searchResult.style.display = "none";
                            return;
                        }
                        var count = 0;
                        allProducts.forEach(function (sp) {
                            var name = sp.getAttribute("data-name");
                            if (name) {
                                var nameSearch = removeVietnamese(name);
                                if (nameSearch.includes(keyword)) {
                                    var item = document.createElement("div");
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
                            searchResult.innerHTML = '<div class="search-item">Không tìm thấy sản phẩm phù hợp</div>';
                            searchResult.style.display = "block";
                        }
                    });

                    document.addEventListener("click", function (e) {
                        if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) {
                            searchResult.style.display = "none";
                        }
                    });
                }
            })();

            var userMenu = document.getElementById("userMenu");
            if (userMenu) {
                userMenu.addEventListener("click", function (e) {
                    e.stopPropagation();
                    this.classList.toggle("active");
                });
                document.addEventListener("click", function () {
                    userMenu.classList.remove("active");
                });
            }
        </script>
</body>
</html>
