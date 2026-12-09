<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Flash Sale - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="flashsale"/></jsp:include>
<main class="container">
  <c:choose>
    <c:when test="${empty ct}">
      <section class="flash-section">
        <div class="flash-title">&#9889; FLASH SALE<small>Hiện chưa có chương trình Flash Sale nào đang diễn ra</small></div>
        <p style="color:#cfc7b0;margin:14px 0 0">Hãy quay lại sau nhé! Trong lúc chờ, bạn có thể xem
          <a href="${pageContext.request.contextPath}/nguoidungservlet" style="color:#e6c36a">tất cả sản phẩm</a>.</p>
      </section>
    </c:when>
    <c:otherwise>
      <c:if test="${fn:length(dsCT) > 1}">
        <div class="chips">
          <c:forEach var="f" items="${dsCT}">
            <a href="${pageContext.request.contextPath}/flashsale?ma=${f.maflash}" class="${f.maflash == ct.maflash ? 'active' : ''}"><c:out value="${f.tenchuongtrinh}"/></a>
          </c:forEach>
        </div>
      </c:if>
      <section class="flash-section" id="flashsale">
        <div class="flash-head">
          <div class="flash-title">&#9889; FLASH SALE
            <small><c:out value="${ct.tenchuongtrinh}"/> &middot; giảm đến ${flashMax > 0 ? flashMax : ct.phantram}%<c:if test="${not empty ct.mota}"> &middot; <c:out value="${ct.mota}"/></c:if></small>
          </div>
          <div class="flash-count" data-giay="${ct.conLaiGiay}">Kết thúc sau <b id="fcH">00</b>:<b id="fcM">00</b>:<b id="fcS">00</b></div>
        </div>
        <p style="color:#cfc7b0;font-size:13px;margin:-6px 0 14px">
          ${ct.apdungtatca ? 'Chương trình áp dụng cho tất cả sản phẩm' : 'Các sản phẩm được trợ giá trong chương trình này'}
          (${fn:length(dsSp)} sản phẩm). Giá hiển thị là giá thấp nhất sau giảm. "Thêm vào giỏ" thêm 1 size còn hàng; muốn chọn size khác hãy bấm "Chi tiết".
        </p>
        <div class="grid">
          <c:forEach var="sp" items="${dsSp}">
            <c:set var="hetHang" value="${sp.tongTon <= 0}"/>
            <c:set var="hetSuat" value="${sp.conLai == 0}"/>
            <div class="card ${hetHang or hetSuat ? 'disabled-card' : ''}">
              <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="thumb">
                <c:choose>
                  <c:when test="${hetHang}"><span class="tag out">HẾT HÀNG</span></c:when>
                  <c:when test="${hetSuat}"><span class="tag out">HẾT SUẤT</span></c:when>
                  <c:otherwise><span class="tag" style="background:#b3261e;color:#fff">-${sp.phantramApDung}%</span></c:otherwise>
                </c:choose>
                <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png')}" alt="${fn:escapeXml(sp.tensanpham)}">
              </a>
              <div class="info">
                <h3><a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}"><c:out value="${sp.tensanpham}"/></a></h3>
                <div class="sub"><c:out value="${not empty sp.danhmuc ? sp.danhmuc : 'Authentic'}"/></div>
                <div class="price is-flash"><fmt:formatNumber value="${sp.giaFlash}" pattern="#,###"/>đ<span class="old-price"><fmt:formatNumber value="${sp.giaGoc}" pattern="#,###"/>đ</span><span class="flash-pill">-${sp.phantramApDung}%</span></div>
                <c:if test="${sp.conLai >= 0 and not hetSuat}"><div class="flash-left">Chỉ còn ${sp.conLai} suất</div></c:if>
                <div class="actions">
                  <button type="button" class="btn add-to-cart-btn"
                          data-masanpham="${fn:escapeXml(sp.masanpham)}"
                          data-gia="${sp.giaFlash}"
                          data-kichco="${fn:escapeXml(sp.kichco)}"
                          data-trangthai=""
                          ${hetHang or hetSuat ? 'disabled' : ''}>Thêm vào giỏ</button>
                  <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="btn dark">Chi tiết</a>
                </div>
              </div>
            </div>
          </c:forEach>
        </div>
        <c:if test="${empty dsSp}"><p style="color:#cfc7b0">Chương trình này chưa có sản phẩm nào.</p></c:if>
      </section>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="_lodi_footer.jsp"/>
<script>
  // Đồng hồ đếm ngược từ số giây còn lại do máy chủ tính; hết giờ thì tải lại để trang cập nhật.
  (function(){
    var box = document.querySelector(".flash-count[data-giay]");
    if(!box){ return; }
    var t0 = Date.now(), tong = parseInt(box.getAttribute("data-giay"), 10) || 0;
    function pad(n){ return (n < 10 ? "0" : "") + n; }
    function tick(){
      var s = tong - Math.floor((Date.now() - t0) / 1000);
      if(s <= 0){ location.reload(); return; }
      document.getElementById("fcH").textContent = pad(Math.floor(s / 3600));
      document.getElementById("fcM").textContent = pad(Math.floor(s % 3600 / 60));
      document.getElementById("fcS").textContent = pad(s % 60);
      setTimeout(tick, 1000);
    }
    tick();
  })();
</script>
<script>
  // Số lượng giỏ hàng trên header + nút "Thêm vào giỏ" (server tự tính giá Flash Sale theo masanpham)
  (function(){
    var badge = document.getElementById("cartCountBadge");
    if(badge){
      fetch("${pageContext.request.contextPath}/nguoidungservlet?action=cartcount")
        .then(function(r){ return r.json(); })
        .then(function(d){ badge.textContent = d.count || 0; })
        .catch(function(){});
    }
    var daDangNhap = ${not empty sessionScope.user ? 'true' : 'false'};
    document.querySelectorAll(".add-to-cart-btn").forEach(function(btn){
      btn.addEventListener("click", function(){
        if(this.hasAttribute("disabled")) return;
        if(!daDangNhap){
          alert("Bạn cần đăng nhập trước khi thêm vào giỏ hàng!");
          window.location.href = "${pageContext.request.contextPath}/view/dangnhap.jsp";
          return;
        }
        var b = this;
        b.disabled = true;
        var fd = new URLSearchParams();
        fd.append("action", "addToCart");
        fd.append("masanpham", b.dataset.masanpham);
        fd.append("giasanpham", b.dataset.gia);
        fd.append("kichco", b.dataset.kichco || "");
        fd.append("soluong", 1);
        fd.append("trangthai", b.dataset.trangthai || "");
        fetch("${pageContext.request.contextPath}/nguoidungservlet", {
          method: "POST",
          headers: {"Content-Type": "application/x-www-form-urlencoded"},
          body: fd
        })
        .then(function(r){ return r.json(); })
        .then(function(data){
          b.disabled = false;
          if(data.success){
            if(badge){ badge.textContent = (parseInt(badge.textContent) || 0) + 1; }
            alert("Đã thêm sản phẩm vào giỏ hàng thành công!");
          } else {
            alert(data.message || "Có lỗi xảy ra khi thêm vào giỏ hàng.");
          }
        })
        .catch(function(){
          b.disabled = false;
          alert("Có lỗi xảy ra khi thêm vào giỏ hàng, vui lòng thử lại.");
        });
      });
    });
  })();
</script>
</body>
</html>
