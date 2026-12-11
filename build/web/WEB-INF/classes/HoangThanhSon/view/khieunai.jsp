<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%-- LUỒNG KHÁCH HÀNG: gửi khiếu nại cho đơn đang giao / đã giao và xem phản hồi của cửa hàng.
     Dữ liệu do KhieuNaiServlet (/khieunaiservlet) nạp: dsDon, dsKhieuNai, dsLoai, donChon.
     Nhân viên xử lý ở /quanlykhieunai (tab "Khiếu nại đơn hàng" trong Quản lý sản phẩm). --%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Khiếu nại đơn hàng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="donhang"/></jsp:include>
<main class="container">
<style>
  .kn-intro{color:var(--muted);margin:-8px 0 20px 18px;max-width:900px;line-height:1.6}
  .kn-card{background:#fff;border:1px solid var(--line);border-top:4px solid var(--gold);border-radius:10px;padding:24px 26px;box-shadow:0 8px 22px rgba(40,30,0,.06);margin-bottom:34px}
  .kn-card h3{font-size:20px;margin-bottom:16px}
  .kn-grid{display:grid;grid-template-columns:1fr 1fr;gap:4px 22px}
  .kn-full{grid-column:1 / span 2}
  .kn-count{text-align:right;font-size:12px;color:var(--muted);margin-top:4px}
  .kn-wrap{max-width:320px;white-space:normal;word-break:break-word;line-height:1.55}
  .kn-img{display:block;margin-top:8px;max-width:90px;border-radius:6px;border:1px solid var(--line)}
  .kn-sub{display:block;color:var(--muted);font-size:12.5px;margin-top:3px}
  @media (max-width:760px){.kn-grid{grid-template-columns:1fr}.kn-full{grid-column:auto}}
</style>

  <h2 class="section-title">Khiếu nại đơn hàng<small>GỬI VÀ THEO DÕI KHIẾU NẠI</small></h2>
  <p class="kn-intro">Gặp vấn đề với đơn hàng <b>đang giao</b> hoặc <b>đã nhận</b> (hàng lỗi, sai size, giao thiếu, giao chậm...)? Hãy gửi khiếu nại bên dưới, cửa hàng sẽ xem xét và phản hồi ngay tại trang này. Mỗi đơn chỉ có 1 khiếu nại chưa xử lý xong tại một thời điểm.</p>

  <c:if test="${not empty sessionScope.msgKhieuNai}">
    <div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div><c:out value="${sessionScope.msgKhieuNai}"/></div></div>
    <c:remove var="msgKhieuNai" scope="session"/>
  </c:if>
  <c:if test="${not empty sessionScope.errKhieuNai}">
    <div class="alert error" style="display:flex"><span class="ico">!</span><div><c:out value="${sessionScope.errKhieuNai}"/></div></div>
    <c:remove var="errKhieuNai" scope="session"/>
  </c:if>

  <div class="kn-card">
    <h3>Gửi khiếu nại mới</h3>
    <c:choose>
      <c:when test="${empty dsDon}">
        <p class="empty-text">Bạn chưa có đơn hàng nào đang giao hoặc đã giao để khiếu nại.<br>
          <a href="${pageContext.request.contextPath}/trangthaiservlet" class="btn" style="display:inline-block;margin-top:14px;width:auto">Xem đơn hàng</a></p>
      </c:when>
      <c:otherwise>
        <form id="knForm" method="POST" action="${pageContext.request.contextPath}/khieunaiservlet" enctype="multipart/form-data">
          <input type="hidden" name="action" value="gui">
          <div class="kn-grid">
            <div class="field">
              <label for="knDon">Đơn hàng *</label>
              <select name="madonhang" id="knDon" required>
                <option value="">-- Chọn đơn hàng --</option>
                <c:forEach var="d" items="${dsDon}">
                  <option value="${d.madonhang}" ${d.madonhang == donChon && !d.daCoKhieuNai ? 'selected' : ''} ${d.daCoKhieuNai ? 'disabled' : ''}>#ORD-${d.madonhang} | ${d.ngaydat} | <fmt:formatNumber value="${d.tong}" pattern="#,###"/>đ${d.daCoKhieuNai ? ' (đang có khiếu nại chưa xử lý xong)' : ''}</option>
                </c:forEach>
              </select>
            </div>
            <div class="field">
              <label for="knSp">Sản phẩm bị khiếu nại (tuỳ chọn)</label>
              <select name="masanpham" id="knSp"><option value="">Cả đơn hàng</option></select>
            </div>
            <div class="field">
              <label for="knLoai">Loại khiếu nại *</label>
              <select name="loai" id="knLoai" required>
                <option value="">-- Chọn loại --</option>
                <c:forEach var="l" items="${dsLoai}"><option value="${fn:escapeXml(l)}"><c:out value="${l}"/></option></c:forEach>
              </select>
            </div>
            <div class="field">
              <label for="knAnh">Ảnh minh chứng (tuỳ chọn)</label>
              <input type="file" name="hinhanh" id="knAnh" accept="image/*">
            </div>
            <div class="field kn-full">
              <label for="knNoiDung">Nội dung khiếu nại * <small style="font-weight:normal">(từ ${noiDungToiThieu} đến ${noiDungToiDa} ký tự)</small></label>
              <textarea name="noidung" id="knNoiDung" rows="5" minlength="${noiDungToiThieu}" maxlength="${noiDungToiDa}" required placeholder="Mô tả rõ vấn đề bạn gặp: sản phẩm nào, lỗi gì, bạn mong muốn cửa hàng xử lý ra sao..."></textarea>
              <div class="kn-count"><span id="knDem">0</span>/${noiDungToiDa}</div>
            </div>
          </div>
          <%-- Danh sách sản phẩm của từng đơn (ẩn): script chép các dòng của đơn đã chọn sang ô "Sản phẩm bị khiếu nại" --%>
          <select id="knSpAll" style="display:none" aria-hidden="true">
            <c:forEach var="d" items="${dsDon}"><c:forEach var="s" items="${d.dong}">
              <option value="${fn:escapeXml(s.ma)}" data-don="${d.madonhang}"><c:out value="${s.ten}"/><c:if test="${not empty s.size}"> (size ${fn:escapeXml(s.size)})</c:if></option>
            </c:forEach></c:forEach>
          </select>
          <button type="submit" class="btn" style="width:auto;margin-top:6px">Gửi khiếu nại</button>
        </form>
      </c:otherwise>
    </c:choose>
  </div>

  <h2 class="section-title">Khiếu nại của tôi</h2>
  <c:choose>
    <c:when test="${empty dsKhieuNai}"><p class="empty-text">Bạn chưa gửi khiếu nại nào.</p></c:when>
    <c:otherwise>
      <div class="table-scroll">
        <table class="data-table">
          <thead><tr><th>Mã</th><th>Đơn hàng</th><th>Loại / Sản phẩm</th><th>Nội dung</th><th>Ngày gửi</th><th>Trạng thái</th><th>Phản hồi của cửa hàng</th></tr></thead>
          <tbody>
            <c:forEach var="k" items="${dsKhieuNai}">
              <tr>
                <td><b>${k.maHienThi}</b></td>
                <td>#ORD-${k.madonhang}</td>
                <td class="kn-wrap"><c:out value="${k.loai}"/><c:if test="${not empty k.tensanpham}"><span class="kn-sub"><c:out value="${k.tensanpham}"/></span></c:if></td>
                <td class="kn-wrap"><c:out value="${k.noidung}"/>
                  <c:if test="${not empty k.hinhanh}"><a href="${pageContext.request.contextPath}/image/${fn:escapeXml(k.hinhanh)}" target="_blank" rel="noopener"><img class="kn-img" src="${pageContext.request.contextPath}/image/${fn:escapeXml(k.hinhanh)}" alt="Ảnh minh chứng"></a></c:if></td>
                <td>${k.ngaytao}</td>
                <td>
                  <c:choose>
                    <c:when test="${k.trangthai == 'Chờ xử lý'}"><span class="badge status-pending">Chờ xử lý</span></c:when>
                    <c:when test="${k.trangthai == 'Đang xử lý'}"><span class="badge status-shipping">Đang xử lý</span></c:when>
                    <c:when test="${k.trangthai == 'Đã giải quyết'}"><span class="badge status-completed">Đã giải quyết</span></c:when>
                    <c:otherwise><span class="badge status-cancelled">Từ chối</span></c:otherwise>
                  </c:choose>
                </td>
                <td class="kn-wrap">
                  <c:choose>
                    <c:when test="${k.trangthai == 'Chờ xử lý'}"><span class="kn-sub">Đang chờ cửa hàng xem xét.</span></c:when>
                    <c:otherwise>
                      <c:if test="${not empty k.huongxuly}"><b>Hướng xử lý: <c:out value="${k.huongxuly}"/></b><br></c:if>
                      <c:if test="${not empty k.phanhoi}"><c:out value="${k.phanhoi}"/></c:if>
                      <c:if test="${empty k.phanhoi && k.trangthai == 'Đang xử lý'}"><span class="kn-sub">Cửa hàng đang xử lý khiếu nại của bạn.</span></c:if>
                      <c:if test="${not empty k.ngayxuly}"><span class="kn-sub">Cập nhật: ${k.ngayxuly}</span></c:if>
                    </c:otherwise>
                  </c:choose>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </div>
    </c:otherwise>
  </c:choose>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
  // Ô tìm kiếm ở header: Enter / bấm "Tìm" -> sang trang Sản phẩm và tô sáng sản phẩm cần tìm
  (function () {
    var inp = document.getElementById('searchInput');
    if (!inp) { return; }
    function tim() {
      var v = inp.value.trim();
      if (v) { window.location.href = "${pageContext.request.contextPath}/nguoidungservlet?highlight=" + encodeURIComponent(v); }
    }
    inp.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); tim(); } });
    var b = inp.parentNode.querySelector('button');
    if (b) { b.addEventListener('click', tim); }
  })();

  // Chọn đơn -> ô "Sản phẩm bị khiếu nại" chỉ hiện các sản phẩm của đơn đó
  (function () {
    var don = document.getElementById('knDon'), sp = document.getElementById('knSp'), all = document.getElementById('knSpAll');
    if (!don || !sp || !all) { return; }
    function loc() {
      sp.innerHTML = '';
      var o0 = document.createElement('option'); o0.value = ''; o0.textContent = 'Cả đơn hàng'; sp.appendChild(o0);
      if (!don.value) { return; }
      for (var i = 0; i < all.options.length; i++) {
        var o = all.options[i];
        if (o.getAttribute('data-don') === don.value) {
          var c = document.createElement('option'); c.value = o.value; c.textContent = o.textContent; sp.appendChild(c);
        }
      }
    }
    don.addEventListener('change', loc);
    loc();
  })();

  // Đếm ký tự nội dung
  (function () {
    var t = document.getElementById('knNoiDung'), d = document.getElementById('knDem');
    if (!t || !d) { return; }
    function dem() { d.textContent = t.value.length; }
    t.addEventListener('input', dem); dem();
  })();
</script>
</body>
</html>
