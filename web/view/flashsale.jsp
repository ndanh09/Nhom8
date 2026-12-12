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
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css?v=20261212-home-flash-clock-compact">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<style>
  /* Flash Sale heading follows the supplied HTML reference, after shared retro styles. */
  body:has(#flashsale) .flash-kicker{display:flex;align-items:center;gap:7px;margin-bottom:7px;color:#ffbd4a;font:700 12px/1.3 'JetBrains Mono',monospace;letter-spacing:1.5px;text-transform:uppercase}
  body:has(#flashsale) .flash-kicker .flash-bolt{display:inline-grid;width:21px;height:21px;place-items:center;border-radius:5px;background:#e5b95c;color:#17251a;font:700 13px/1 'Inter',sans-serif;letter-spacing:0}
  body:has(#flashsale) .flash-kicker .flash-program-name{color:#e5b95c}
  body:has(#flashsale) .flash-title{display:flex;flex-wrap:wrap;align-items:baseline;gap:0 14px;color:#fff;font:italic 900 54px/.98 'Inter',sans-serif;letter-spacing:-2px;text-transform:uppercase}
  body:has(#flashsale) .flash-title small{display:inline;margin:0;color:#cfc9bc!important;font:400 18px/1.4 'JetBrains Mono',monospace;letter-spacing:0;text-transform:none}
  body:has(#flashsale) .flash-title .flash-highlight{color:#ff5144!important;font:700 1em/1.4 'JetBrains Mono',monospace;font-style:normal;letter-spacing:0}
  @media(max-width:640px){body:has(#flashsale) .flash-kicker{font-size:10px;letter-spacing:1px}body:has(#flashsale) .flash-kicker .flash-bolt{width:18px;height:18px;font-size:11px}body:has(#flashsale) .flash-title{font-size:40px;letter-spacing:-1.4px}body:has(#flashsale) .flash-title small{display:block;flex-basis:100%;margin-top:6px;font-size:14px}}
</style>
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
        <div class="flash-kicker"><span class="flash-bolt">ϟ</span><c:out value="${ct.tenchuongtrinh}"/></div>
        <div class="flash-head">
          <div class="flash-title">FLASH SALE
            <small>Giảm đến <b class="flash-highlight">${flashMax > 0 ? flashMax : ct.phantram}%</b> &middot; <c:choose><c:when test="${not empty ct.mota}"><c:out value="${ct.mota}"/></c:when><c:otherwise>Chương trình COD</c:otherwise></c:choose></small>
          </div>
          <div class="lodi-flash-timer-wrap" data-giay="${ct.conLaiGiay}">
            <div class="lodi-timer-side"><span class="lodi-timer-label">KẾT THÚC SAU</span></div>
            <div class="lodi-flip-clock">
              <div class="lodi-flip-group"><div class="lodi-flip-card" id="fcH" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">GIỜ</span></div>
              <span class="lodi-flip-sep">:</span>
              <div class="lodi-flip-group"><div class="lodi-flip-card" id="fcM" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">PHÚT</span></div>
              <span class="lodi-flip-sep">:</span>
              <div class="lodi-flip-group"><div class="lodi-flip-card is-seconds" id="fcS" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">GIÂY</span></div>
            </div>
          </div>
        </div>
        <p class="flash-description">
          ${ct.apdungtatca ? 'Chương trình áp dụng cho tất cả sản phẩm' : 'Các sản phẩm được trợ giá trong chương trình này'}
          (${fn:length(dsSp)} sản phẩm). Giá hiển thị là giá thấp nhất sau giảm. "Thêm vào giỏ" thêm 1 size còn hàng; muốn chọn size khác hãy bấm "Chi tiết".
        </p>
        <div class="grid flash-grid">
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
          <article class="flash-feature"><span class="feature-kicker">NEXT DROP · 00:00</span><span class="feature-icon">＋</span><h3>Sắp mở bán thêm</h3><p>Các mẫu áo đấu Retro &amp; CLB giới hạn đang được cập nhật cho khung giờ tiếp theo.</p></article>
          <article class="flash-feature"><span class="feature-kicker">AUTHENTIC ARCHIVE</span><span class="feature-icon">★</span><h3>Ưu đãi độc quyền COD</h3><p>Kiểm tra hàng trước khi thanh toán. Số lượng giới hạn cho từng kích cỡ S, M, L, XL.</p></article>
          <article class="flash-feature"><span class="feature-kicker">LODI CLUB</span><span class="feature-icon">↗</span><h3>Theo dõi lịch Drop</h3><p>Bật thông báo trên thanh công cụ để không bỏ lỡ đợt giảm giá sâu tới ${flashMax > 0 ? flashMax : ct.phantram}%.</p></article>
        </div>
        <c:if test="${empty dsSp}"><p class="flash-empty">Chương trình này chưa có sản phẩm nào.</p></c:if>
        <div class="flash-more"><a class="flash-all-products" href="${pageContext.request.contextPath}/nguoidungservlet">Xem tất cả sản phẩm Flash Sale (${fn:length(dsSp)}) <span aria-hidden="true">→</span></a></div>
      </section>
    </c:otherwise>
  </c:choose>
</main>
<jsp:include page="_lodi_footer.jsp"/>
<script>
  // Đồng hồ đếm ngược từ số giây còn lại do máy chủ tính; hết giờ thì tải lại để trang cập nhật.
  (function(){
    var box = document.querySelector(".lodi-flash-timer-wrap[data-giay]");
    if(!box){ return; }
    var t0 = Date.now(), tong = parseInt(box.getAttribute("data-giay"), 10) || 0;
    function pad(n){ return (n < 10 ? "0" : "") + n; }
    function flipTo(card, value){
      var old = card.getAttribute("data-val"); if(old === value) return;
      card.setAttribute("data-val", value);
      var top = card.querySelector(".flap-top span"), bottom = card.querySelector(".flap-bottom span");
      card.querySelectorAll(".flap-leaf-front,.flap-leaf-back").forEach(function(el){el.remove();});
      top.textContent = value; bottom.textContent = old;
      var front = document.createElement("div"), back = document.createElement("div");
      front.className = "flap-leaf-front"; front.innerHTML = "<span>" + old + "</span>";
      back.className = "flap-leaf-back"; back.innerHTML = "<span>" + value + "</span>";
      card.appendChild(front); card.appendChild(back);
      setTimeout(function(){bottom.textContent=value;front.remove();back.remove();},560);
    }
    function tick(){
      var s = tong - Math.floor((Date.now() - t0) / 1000);
      if(s <= 0){ location.reload(); return; }
      flipTo(document.getElementById("fcH"), pad(Math.floor(s / 3600)));
      flipTo(document.getElementById("fcM"), pad(Math.floor(s % 3600 / 60)));
      flipTo(document.getElementById("fcS"), pad(s % 60));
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
