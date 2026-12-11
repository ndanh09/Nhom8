<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>So sánh sản phẩm - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sosanh.css">
</head>
<body>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="sanpham"/></jsp:include>
<main class="container">
  <div class="breadcrumb">
    <a href="${cp}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
    <a href="${cp}/nguoidungservlet">Sản phẩm</a> &rsaquo;
    <span>So sánh sản phẩm</span>
  </div>

  <div class="ss-head">
    <div>
      <h1>So sánh sản phẩm</h1>
      <p>Đối chiếu tối đa 2 sản phẩm cạnh nhau. Danh sách chỉ lưu tạm trong phiên duyệt web của bạn.</p>
    </div>
    <a class="btn dark" href="${cp}/nguoidungservlet">&larr; Quay lại danh sách sản phẩm</a>
  </div>

  <c:if test="${not empty ssOk}"><div class="ss-flash ok" role="status">&#10004; <span><c:out value="${ssOk}"/></span></div></c:if>
  <c:if test="${not empty ssLoi}"><div class="ss-flash err" role="alert">&#9888; <span><c:out value="${ssLoi}"/></span></div></c:if>

  <div class="ss-grid">
    <c:forEach var="i" begin="0" end="1">
      <c:set var="p" value="${ssDs[i]}"/>
      <c:choose>

        <%-- ================= Cột có sản phẩm ================= --%>
        <c:when test="${not empty p}">
          <c:set var="anh" value="${not empty p.hinhAnh ? p.hinhAnh : 'default.png'}"/>
          <article class="ss-card ${p.ngungBan ? 'is-off' : ''}" data-ma="${fn:escapeXml(p.ma)}">
            <div class="ss-media">
              <span class="ss-tag ${p.trangThaiLop}">${p.trangThaiText}</span>
              <a href="${cp}/chitietsanpham?ma=${fn:escapeXml(p.maSanPhamDaiDien)}"><img src="${cp}/image/${fn:escapeXml(anh)}" alt="${fn:escapeXml(p.ten)}" onerror="this.style.visibility='hidden'"></a>
            </div>

            <header class="ss-title">
              <span class="ss-code">Mã SP &middot; <c:out value="${p.ma}"/></span>
              <h2 class="ss-name"><a href="${cp}/chitietsanpham?ma=${fn:escapeXml(p.maSanPhamDaiDien)}"><c:out value="${p.ten}"/></a></h2>
            </header>

            <dl class="ss-rows">
              <div class="ss-row">
                <dt>Loại áo</dt>
                <dd><c:out value="${empty p.danhMuc ? 'Chưa phân loại' : p.danhMuc}"/></dd>
              </div>
            </dl>

            <div class="ss-sizes-block">
              <div class="ss-sizes-head">
                <b>Số lượng theo size</b>
                <span class="ss-total ${ssTonNhieu == p.ma ? 'is-best' : ''}">Tổng tồn kho: <b style="color:inherit;font-size:14px">${p.tongTon}</b><c:if test="${ssTonNhieu == p.ma}"> <em class="ss-flag">Tồn kho nhiều hơn</em></c:if></span>
              </div>
              <div class="ss-sizes">
                <c:forEach var="s" items="${p.sizes}">
                  <c:set var="lop" value="${s.ngungBan ? 'off' : (s.soLuong > 0 ? 'in' : 'out')}"/>
                  <button type="button" class="ss-size ${lop}"
                          data-ma="${fn:escapeXml(s.maSanPham)}" data-gia="${s.gia}" data-kichco="${fn:escapeXml(s.kichCo)}" data-ton="${s.soLuong}"
                          ${lop == 'in' ? '' : 'disabled'}
                          title="${s.ngungBan ? 'Size ngừng bán' : (s.soLuong > 0 ? 'Còn hàng' : 'Hết hàng')}"
                          aria-label="Size ${fn:escapeXml(s.kichCo)}: ${s.soLuong}">
                    <span class="sz"><c:out value="${s.kichCo}"/></span><span class="qty">${s.soLuong}</span>
                  </button>
                </c:forEach>
                <c:if test="${empty p.sizes}"><span class="ss-legend" style="margin:0">Chưa có thông tin size.</span></c:if>
              </div>
              <div class="ss-legend">Số cạnh mỗi size là tồn kho hiện có. Viền đứt: hết hàng &middot; gạch ngang: ngừng bán.</div>
            </div>

            <dl class="ss-rows">
              <div class="ss-row ${ssGiaRe == p.ma ? 'is-best' : ''}">
                <dt>Giá bán</dt>
                <dd class="ss-price"><c:if test="${p.giaKhacNhau}"><small>Từ </small></c:if><fmt:formatNumber value="${p.gia}" pattern="#,###"/>đ<c:if test="${ssGiaRe == p.ma}"><em class="ss-flag">Giá thấp hơn</em></c:if></dd>
              </div>
              <div class="ss-row">
                <dt>Ngày mở bán</dt>
                <dd><c:out value="${p.ngayBanHienThi}"/></dd>
              </div>
              <div class="ss-row">
                <dt>Trạng thái</dt>
                <dd><span class="stock ${p.trangThaiLop}">${p.trangThaiText}</span></dd>
              </div>
            </dl>

            <div class="ss-actions">
              <button type="button" class="btn ss-cart" disabled
                      data-state="${p.ngungBan ? 'off' : (p.hetHang ? 'out' : 'ok')}">
                <c:choose>
                  <c:when test="${p.ngungBan}">Ngừng kinh doanh</c:when>
                  <c:when test="${p.hetHang}">Hết hàng</c:when>
                  <c:otherwise>Chọn size để thêm vào giỏ</c:otherwise>
                </c:choose>
              </button>
              <div class="row2">
                <a class="btn dark" href="${cp}/chitietsanpham?ma=${p.maSanPhamDaiDien}">Xem chi tiết</a>
                <button type="button" class="ss-ghost ss-toggle-replace">Thay thế</button>
                <form action="${cp}/sosanh" method="post" style="flex:1;display:flex" onsubmit="return confirm('Xóa sản phẩm này khỏi danh sách so sánh?');">
                  <input type="hidden" name="action" value="xoa">
                  <input type="hidden" name="ma" value="<c:out value='${p.ma}'/>">
                  <button type="submit" class="ss-ghost danger">Xóa</button>
                </form>
              </div>
              <div class="ss-replace">
                <c:choose>
                  <c:when test="${empty ssChon}"><label style="margin:0">Không còn sản phẩm nào khác để thay thế.</label></c:when>
                  <c:otherwise>
                    <form action="${cp}/sosanh" method="post">
                      <input type="hidden" name="action" value="thaythe">
                      <input type="hidden" name="cu" value="<c:out value='${p.ma}'/>">
                      <label for="moi${i}">Thay bằng sản phẩm:</label>
                      <div class="pick">
                        <select class="ss-select" id="moi${i}" name="moi" required>
                          <option value="">-- Chọn sản phẩm --</option>
                          <c:forEach var="c" items="${ssChon}"><option value="${fn:escapeXml(c.ma)}"><c:out value="${c.ten}"/> (<c:out value="${c.ma}"/>)</option></c:forEach>
                        </select>
                        <button type="submit" class="btn" style="padding:10px 16px;font-size:14px">Xác nhận</button>
                      </div>
                    </form>
                  </c:otherwise>
                </c:choose>
              </div>
            </div>
          </article>
        </c:when>

        <%-- ================= Ô trống: yêu cầu chọn thêm sản phẩm ================= --%>
        <c:otherwise>
          <div class="ss-empty">
            <div class="plus">+</div>
            <h3>
              <c:choose>
                <c:when test="${empty ssDs}">Chọn sản phẩm thứ ${i == 0 ? 'nhất' : 'hai'}</c:when>
                <c:otherwise>Chọn thêm sản phẩm thứ hai</c:otherwise>
              </c:choose>
            </h3>
            <p>
              <c:choose>
                <c:when test="${empty ssDs}">Chọn một sản phẩm để bắt đầu so sánh.</c:when>
                <c:otherwise>Bạn mới chọn 1 sản phẩm. Hãy chọn thêm sản phẩm thứ hai để đối chiếu.</c:otherwise>
              </c:choose>
            </p>
            <c:choose>
              <c:when test="${empty ssChon}"><p style="margin:0">Hiện không còn sản phẩm nào có thể thêm vào so sánh.</p></c:when>
              <c:otherwise>
                <form action="${cp}/sosanh" method="post">
                  <input type="hidden" name="action" value="them">
                  <div class="pick">
                    <select class="ss-select" name="ma" required aria-label="Chọn sản phẩm">
                      <option value="">-- Chọn sản phẩm --</option>
                      <c:forEach var="c" items="${ssChon}"><option value="${fn:escapeXml(c.ma)}"><c:out value="${c.ten}"/> (<c:out value="${c.ma}"/>)</option></c:forEach>
                    </select>
                    <button type="submit" class="btn" style="padding:10px 16px;font-size:14px">Thêm</button>
                  </div>
                </form>
              </c:otherwise>
            </c:choose>
          </div>
        </c:otherwise>
      </c:choose>
    </c:forEach>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<script>
(function () {
  var daDangNhap = ${not empty sessionScope.user ? 'true' : 'false'};
  var ctx = "${cp}";
  var badge = document.getElementById('cartCountBadge');

  // Nút "Thay thế": mở / đóng ô chọn sản phẩm khác
  document.querySelectorAll('.ss-toggle-replace').forEach(function (b) {
    b.addEventListener('click', function () {
      var panel = b.closest('.ss-actions').querySelector('.ss-replace');
      if (panel) panel.classList.toggle('open');
    });
  });

  // Chọn size -> bật nút "Thêm vào giỏ hàng" của đúng cột đó
  document.querySelectorAll('.ss-card').forEach(function (card) {
    var cart = card.querySelector('.ss-cart');
    var sizes = card.querySelectorAll('.ss-size.in');
    var chon = null;
    sizes.forEach(function (s) {
      s.addEventListener('click', function () {
        sizes.forEach(function (x) { x.classList.remove('is-sel'); });
        s.classList.add('is-sel');
        chon = s;
        if (cart && cart.dataset.state === 'ok') {
          cart.disabled = false;
          cart.textContent = 'Thêm vào giỏ hàng (size ' + s.dataset.kichco + ')';
        }
      });
    });
    if (!cart || cart.dataset.state !== 'ok') return;
    cart.addEventListener('click', function () {
      if (!chon || cart.disabled) return;
      if (!daDangNhap) {
        alert('Bạn cần đăng nhập trước khi thêm vào giỏ hàng!');
        window.location.href = ctx + '/view/dangnhap.jsp';
        return;
      }
      cart.disabled = true;
      var fd = new URLSearchParams();
      fd.append('action', 'addToCart');
      fd.append('masanpham', chon.dataset.ma);
      fd.append('giasanpham', chon.dataset.gia);
      fd.append('kichco', chon.dataset.kichco);
      fd.append('soluong', 1);
      fd.append('trangthai', '');
      fetch(ctx + '/nguoidungservlet', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: fd
      })
        .then(function (r) { return r.json(); })
        .then(function (d) {
          cart.disabled = false;
          if (d.success) {
            if (badge) badge.textContent = (parseInt(badge.textContent, 10) || 0) + 1;
            alert('Đã thêm 1 sản phẩm (size ' + chon.dataset.kichco + ') vào giỏ hàng!');
          } else {
            alert(d.message || 'Có lỗi xảy ra khi thêm vào giỏ hàng.');
          }
        })
        .catch(function () {
          cart.disabled = false;
          alert('Không kết nối được máy chủ, vui lòng thử lại.');
        });
    });
  });
})();
</script>
</body>
</html>
