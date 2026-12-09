<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Trang khách xem video giới thiệu sản phẩm. Dữ liệu do VideoServlet (/video) nạp:
     có video = xem 1 video; không có = danh sách tất cả video đã đăng (dsVideo). --%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:choose><c:when test="${not empty video}"><c:out value="${video.tieude}"/></c:when><c:otherwise>Video giới thiệu</c:otherwise></c:choose> - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-video.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="video"/></jsp:include>
<main class="container">
  <c:set var="cp" value="${pageContext.request.contextPath}"/>

  <c:choose>
  <%-- ================= XEM 1 VIDEO ================= --%>
  <c:when test="${not empty video}">
    <div class="breadcrumb">
      <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
      <a href="${cp}/video">Video</a> &rsaquo;
      <span><c:out value="${video.tieude}"/></span>
    </div>

    <article class="vd-watch">
      <c:if test="${xemTruoc}"><div class="vd-draft">Bản xem trước: video này đang là NHÁP (chưa đăng), khách hàng chưa nhìn thấy.</div></c:if>
      <h1><c:out value="${video.tieude}"/></h1>
      <div class="vd-meta">Đăng ngày <fmt:formatDate value="${video.ngaytao}" pattern="dd/MM/yyyy"/> &middot; LODI AUTHENTIC STORE</div>
      <div class="vd-player">
        <c:choose>
          <c:when test="${video.youtube}">
            <iframe src="${fn:escapeXml(video.embedUrl)}" title="${fn:escapeXml(video.tieude)}"
                    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
                    allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe>
          </c:when>
          <c:otherwise>
            <video controls preload="metadata" playsinline<c:if test="${video.coAnh}"> poster="${cp}/image/${fn:escapeXml(video.hinhanh)}"</c:if>>
              <source src="${cp}/videofile/${fn:escapeXml(video.nguon)}" type="${video.mime}">
              Trình duyệt của bạn không hỗ trợ phát video.
            </video>
          </c:otherwise>
        </c:choose>
      </div>
      <c:if test="${not empty video.mota}"><div class="vd-desc"><c:out value="${video.mota}"/></div></c:if>
    </article>

    <c:if test="${not empty dsSanPhamLienQuan}">
      <section class="vd-products">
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

    <c:if test="${not empty dsVideoKhac}">
      <c:set var="dsVideo" value="${dsVideoKhac}" scope="request"/>
      <c:set var="vdTieuDe" value="Video khác" scope="request"/>
      <c:set var="vdXemTatCa" value="${true}" scope="request"/>
      <jsp:include page="_video_khoi.jsp"/>
    </c:if>
  </c:when>

  <%-- ================= DANH SÁCH VIDEO ================= --%>
  <c:otherwise>
    <div class="breadcrumb">
      <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
      <span>Video</span>
    </div>
    <c:choose>
      <c:when test="${not empty dsVideo}">
        <c:set var="vdTieuDe" value="Video giới thiệu sản phẩm" scope="request"/>
        <c:set var="vdPhu" value="XEM NHANH SẢN PHẨM" scope="request"/>
        <jsp:include page="_video_khoi.jsp"/>
      </c:when>
      <c:otherwise>
        <h2 class="section-title">Video giới thiệu sản phẩm</h2>
        <p class="vd-empty">Hiện chưa có video nào.</p>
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
