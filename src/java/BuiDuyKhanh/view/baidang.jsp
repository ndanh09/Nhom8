<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Trang khách đọc bài đăng giới thiệu sản phẩm. Dữ liệu do BaiDangServlet (/baidang) nạp:
     có baiDang = đọc 1 bài; không có = danh sách tất cả bài đã đăng (dsBaiDang). --%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:choose><c:when test="${not empty baiDang}"><c:out value="${baiDang.tieude}"/></c:when><c:otherwise>Bài viết giới thiệu</c:otherwise></c:choose> - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baidang.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="baidang"/></jsp:include>
<main class="container">
  <c:set var="cp" value="${pageContext.request.contextPath}"/>

  <c:choose>
  <%-- ================= ĐỌC 1 BÀI ================= --%>
  <c:when test="${not empty baiDang}">
    <div class="breadcrumb">
      <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
      <a href="${cp}/baidang">Bài viết</a> &rsaquo;
      <span><c:out value="${baiDang.tieude}"/></span>
    </div>

    <article class="bd-article">
      <c:if test="${xemTruoc}"><div class="bd-draft">Bản xem trước: bài này đang là NHÁP (chưa đăng), khách hàng chưa nhìn thấy.</div></c:if>
      <h1><c:out value="${baiDang.tieude}"/></h1>
      <div class="bd-meta">Đăng ngày <fmt:formatDate value="${baiDang.ngaytao}" pattern="dd/MM/yyyy"/> &middot; LODI AUTHENTIC STORE</div>
      <c:if test="${baiDang.coAnh}"><img class="bd-hero" src="${cp}/image/${fn:escapeXml(baiDang.hinhanh)}" alt="${fn:escapeXml(baiDang.tieude)}"></c:if>
      <c:if test="${not empty baiDang.tomtat}"><p class="bd-lead"><c:out value="${baiDang.tomtat}"/></p></c:if>
      <div class="bd-content"><c:out value="${baiDang.noidung}"/></div>
    </article>

    <c:if test="${not empty dsSanPhamLienQuan}">
      <section class="bd-products">
        <h2 class="section-title">Sản phẩm được giới thiệu<small>BẤM ĐỂ XEM CHI TIẾT</small></h2>
        <div class="grid">
          <c:forEach var="sp" items="${dsSanPhamLienQuan}">
            <div class="card">
              <a href="${cp}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="thumb">
                <c:choose>
                  <c:when test="${sp.trangthai == '0'}"><span class="tag out">NGỪNG BÁN</span></c:when>
                  <c:when test="${sp.soluongsanpham <= 0}"><span class="tag out">HẾT HÀNG</span></c:when>
                  <c:otherwise><span class="tag">AUTHENTIC</span></c:otherwise>
                </c:choose>
                <img src="${cp}/image/${fn:escapeXml(not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png')}" alt="${fn:escapeXml(sp.tensanpham)}">
              </a>
              <div class="info">
                <h3><a href="${cp}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}"><c:out value="${sp.tensanpham}"/></a></h3>
                <div class="sub"><c:out value="${not empty sp.danhmuc ? sp.danhmuc : 'Authentic'}"/> · 2026-27</div>
                <div class="price ${sp.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${sp.giasanpham}" type="number" groupingUsed="true"/>đ<c:if test="${sp.flash}"><span class="old-price"><fmt:formatNumber value="${sp.giagoc}" type="number" groupingUsed="true"/>đ</span></c:if></div>
                <div class="actions"><a href="${cp}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="btn dark">Xem chi tiết</a></div>
              </div>
            </div>
          </c:forEach>
        </div>
      </section>
    </c:if>

    <c:if test="${not empty dsBaiKhac}">
      <c:set var="dsBaiDang" value="${dsBaiKhac}" scope="request"/>
      <c:set var="bdTieuDe" value="Bài viết khác" scope="request"/>
      <c:set var="bdXemTatCa" value="${true}" scope="request"/>
      <jsp:include page="_baidang_khoi.jsp"/>
    </c:if>
  </c:when>

  <%-- ================= DANH SÁCH BÀI ================= --%>
  <c:otherwise>
    <div class="breadcrumb">
      <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
      <span>Bài viết</span>
    </div>
    <c:choose>
      <c:when test="${not empty dsBaiDang}">
        <c:set var="bdTieuDe" value="Bài viết giới thiệu" scope="request"/>
        <c:set var="bdPhu" value="TIN TỨC & GIỚI THIỆU SẢN PHẨM" scope="request"/>
        <jsp:include page="_baidang_khoi.jsp"/>
      </c:when>
      <c:otherwise>
        <h2 class="section-title">Bài viết giới thiệu</h2>
        <p class="bd-empty">Hiện chưa có bài viết nào.</p>
      </c:otherwise>
    </c:choose>
  </c:otherwise>
  </c:choose>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<script>
// Ô tìm kiếm ở header: gợi ý tên sản phẩm, bấm vào sẽ sang trang Sản phẩm và nhấp nháy đúng sản phẩm đó
(function () {
    var searchInput = document.getElementById("searchInput");
    var searchResult = document.getElementById("searchResult");
    if (!searchInput || !searchResult) { return; }
    var tenSanPham = [];
    fetch("${pageContext.request.contextPath}/nguoidungservlet?action=suggest")
        .then(function (r) { return r.json(); })
        .then(function (data) { tenSanPham = data || []; })
        .catch(function () { tenSanPham = []; });
    function boDau(s) { return s.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(); }
    searchInput.addEventListener("keyup", function () {
        var kw = boDau(this.value.trim());
        searchResult.innerHTML = "";
        if (kw === "") { searchResult.style.display = "none"; return; }
        var dem = 0;
        tenSanPham.forEach(function (ten) {
            if (boDau(ten).indexOf(kw) !== -1) {
                var it = document.createElement("div");
                it.className = "search-item";
                it.textContent = ten;
                it.onclick = function () {
                    window.location.href = "${pageContext.request.contextPath}/nguoidungservlet?highlight=" + encodeURIComponent(ten);
                };
                searchResult.appendChild(it);
                dem++;
            }
        });
        if (dem === 0) {
            var kq = document.createElement("div");
            kq.className = "search-item";
            kq.textContent = "Không tìm thấy sản phẩm phù hợp";
            searchResult.appendChild(kq);
        }
        searchResult.style.display = "block";
    });
    document.addEventListener("click", function (e) {
        if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) { searchResult.style.display = "none"; }
    });
})();
</script>
</body>
</html>
