<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Thanh toán chuyển khoản - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<style>
  .pay-box { width:860px; max-width:94%; }
  .pay-grid { display:grid; grid-template-columns:300px 1fr; gap:28px; align-items:start; margin:18px 0 6px; }
  .pay-qr { text-align:center; }
  .pay-qr img { width:100%; max-width:300px; border:1px solid var(--line); border-radius:0; box-shadow:0 6px 20px rgba(40,30,0,.12); }
  .pay-qr .hint { font-size:12.5px; color:var(--muted); margin-top:8px; line-height:1.5; }
  .pay-info { border:1px solid var(--line); border-radius:0; overflow:hidden; }
  .pay-row { display:flex; justify-content:space-between; align-items:center; gap:12px; padding:11px 16px; border-bottom:1px solid var(--line); font-size:14.5px; }
  .pay-row:last-child { border-bottom:0; }
  .pay-row .k { color:var(--muted); font-size:13px; flex:0 0 auto; }
  .pay-row .v { font-weight:700; text-align:right; word-break:break-all; }
  .pay-row.tien { background:#faf6e8; }
  .pay-row.tien .v { font-size:22px; color:var(--gold-dark); }
  .copy-btn { border:1px solid var(--gold); background:#fff; color:var(--gold-dark); border-radius:0; padding:3px 9px; font-size:12px; font-weight:700; cursor:pointer; margin-left:8px; }
  .copy-btn:hover { background:var(--gold); color:#1b1405; }
  .pay-warn { background:#fff8e6; border:1px solid #e8d49a; border-radius:0; padding:11px 14px; font-size:13.5px; line-height:1.55; margin:14px 0; }
  .pay-actions { border-top:1px dashed var(--line); margin-top:18px; padding-top:18px; }
  .pay-actions .field input[type=text] { width:100%; }
  .pay-switch { display:flex; gap:10px; flex-wrap:wrap; align-items:center; margin-top:14px; font-size:13.5px; }
  .pay-switch select { padding:8px 12px; border:1px solid var(--line); border-radius:0; }
  .pay-state { text-align:center; padding:26px 10px 8px; }
  .pay-state .big { font-size:46px; line-height:1; }
  .pay-state h3 { margin:10px 0 6px; font-size:20px; }
  .pay-state p { color:var(--muted); font-size:14px; line-height:1.6; margin:4px 0; }
  .pay-back { text-align:center; margin-top:18px; }
  @media (max-width:720px) { .pay-grid { grid-template-columns:1fr; } }
</style>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-customer-checkout.css">
</head>
<body class="customer-qr-page">
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="donhang"/></jsp:include>
<main class="container"><div class="form-box pay-box">
  <h2>Thanh toán chuyển khoản</h2>
  <p class="form-intro">Đơn hàng <b class="gold">#ORD-${gd.madonhang}</b> &middot; <b><c:out value="${gd.tenHinhThuc}"/></b></p>

  <c:if test="${not empty sessionScope.message}">
    <div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div><c:out value="${sessionScope.message}"/></div></div>
    <% session.removeAttribute("message"); %>
  </c:if>
  <c:if test="${not empty sessionScope.error}">
    <div class="alert error" style="display:flex"><span class="ico">!</span><div><c:out value="${sessionScope.error}"/></div></div>
    <% session.removeAttribute("error"); %>
  </c:if>

  <c:choose>

    <%-- ===== Đã thanh toán ===== --%>
    <c:when test="${gd.daThanhToan}">
      <div class="pay-state">
        <div class="big" style="color:#2f7d4a;">&#10003;</div>
        <h3>Thanh toán thành công</h3>
        <p>Cửa hàng đã nhận <b><fmt:formatNumber value="${gd.sotien}" pattern="#,###"/>đ</b> qua <c:out value="${gd.tenphuongthuc}"/>
          <c:if test="${not empty gd.ngayxacnhan}">lúc <fmt:formatDate value="${gd.ngayxacnhan}" pattern="HH:mm dd/MM/yyyy"/></c:if>.</p>
        <c:if test="${gd.datCoc}">
          <p>Đây là <b>tiền đặt cọc ${gd.tiLeCocApDung}%</b>. Phần còn lại <b><fmt:formatNumber value="${gd.conlai}" pattern="#,###"/>đ</b> bạn thanh toán khi nhận hàng.</p>
        </c:if>
        <p>Đơn hàng của bạn sẽ được chuẩn bị và giao sớm nhất.</p>
      </div>
    </c:when>

    <%-- ===== Khách đã báo, chờ admin xác nhận ===== --%>
    <c:when test="${gd.choXacNhan}">
      <div class="pay-state">
        <div class="big" style="color:var(--gold-dark);">&#9203;</div>
        <h3>Đang chờ cửa hàng xác nhận</h3>
        <p>Bạn đã báo chuyển khoản <b><fmt:formatNumber value="${gd.sotien}" pattern="#,###"/>đ</b> qua <c:out value="${gd.tenphuongthuc}"/>
          <c:if test="${not empty gd.ngaykhachbao}">lúc <fmt:formatDate value="${gd.ngaykhachbao}" pattern="HH:mm dd/MM/yyyy"/></c:if>.</p>
        <c:if test="${gd.datCoc}">
          <p>Đây là tiền đặt cọc ${gd.tiLeCocApDung}%, phần còn lại <b><fmt:formatNumber value="${gd.conlai}" pattern="#,###"/>đ</b> bạn thanh toán khi nhận hàng.</p>
        </c:if>
        <p>Cửa hàng đang đối chiếu giao dịch, bạn không cần làm gì thêm. Trạng thái sẽ cập nhật ở trang Đơn hàng.</p>
      </div>
    </c:when>

    <%-- ===== Thất bại / hoàn tiền ===== --%>
    <c:when test="${gd.thatBai}">
      <div class="pay-state">
        <div class="big" style="color:#b3261e;">&#10007;</div>
        <h3>Giao dịch chưa thành công</h3>
        <p>Cửa hàng chưa nhận được tiền cho đơn này<c:if test="${not empty gd.lydo}"> (<c:out value="${gd.lydo}"/>)</c:if>.</p>
        <p>Vui lòng liên hệ cửa hàng để được hỗ trợ.</p>
      </div>
    </c:when>
    <c:when test="${gd.daHoan}">
      <div class="pay-state">
        <div class="big" style="color:#5b3fa0;">&#8617;</div>
        <h3>Đã hoàn tiền</h3>
        <p>Cửa hàng đã hoàn lại <b><fmt:formatNumber value="${gd.sotien}" pattern="#,###"/>đ</b> cho đơn này<c:if test="${not empty gd.lydo}"> (<c:out value="${gd.lydo}"/>)</c:if>.</p>
      </div>
    </c:when>

    <%-- ===== Chờ khách chuyển khoản: hiện QR ===== --%>
    <c:otherwise>
      <c:if test="${gd.donDaHuy}">
        <div class="pay-warn" style="background:#fdecea;border-color:#f3b8b3;">Đơn hàng này đã bị hủy nên không cần thanh toán nữa.</div>
      </c:if>
      <c:if test="${not gd.donDaHuy}">
        <div class="pay-grid">
          <div class="pay-qr">
            <c:if test="${not empty pt.anhqr}">
              <img src="${pageContext.request.contextPath}/image/<c:out value='${pt.anhqr}'/>" alt="Mã QR ${pt.tenphuongthuc}">
            </c:if>
            <div class="hint">Mở app ngân hàng, chọn <b>Quét mã QR</b> và quét mã bên trên. Nhớ nhập <b>đúng số tiền</b> và <b>nội dung chuyển khoản</b>.</div>
          </div>
          <div>
            <div class="pay-info">
              <div class="pay-row"><span class="k">Ngân hàng</span><span class="v"><c:out value="${gd.tenphuongthuc}"/></span></div>
              <div class="pay-row"><span class="k">Chủ tài khoản</span><span class="v"><c:out value="${pt.tenchutk}"/></span></div>
              <div class="pay-row"><span class="k">Số tài khoản</span><span class="v"><span id="stk"><c:out value="${pt.sotaikhoan}"/></span><button type="button" class="copy-btn" data-copy="stk">Sao chép</button></span></div>
              <div class="pay-row"><span class="k">Hình thức</span><span class="v"><c:out value="${gd.tenHinhThuc}"/></span></div>
              <c:if test="${gd.datCoc}">
                <div class="pay-row"><span class="k">Tổng giá trị đơn</span><span class="v"><fmt:formatNumber value="${gd.tongdon}" pattern="#,###"/>đ</span></div>
              </c:if>
              <div class="pay-row tien"><span class="k">${gd.datCoc ? 'Tiền cọc cần chuyển' : 'Số tiền'}</span><span class="v"><span id="sotien"><fmt:formatNumber value="${gd.sotien}" type="number" groupingUsed="false"/></span>đ<button type="button" class="copy-btn" data-copy="sotien">Sao chép</button></span></div>
              <div class="pay-row"><span class="k">Nội dung chuyển khoản</span><span class="v"><span id="noidung"><c:out value="${gd.noidung}"/></span><button type="button" class="copy-btn" data-copy="noidung">Sao chép</button></span></div>
              <c:if test="${gd.datCoc}">
                <div class="pay-row"><span class="k">Còn lại khi nhận hàng</span><span class="v"><fmt:formatNumber value="${gd.conlai}" pattern="#,###"/>đ</span></div>
              </c:if>
              <c:if test="${not empty pt.thongtin}">
                <div class="pay-row"><span class="k">Chi nhánh</span><span class="v" style="font-weight:600;"><c:out value="${pt.thongtin}"/></span></div>
              </c:if>
            </div>
            <div class="pay-warn">Vui lòng chuyển <b>đúng số tiền</b> và ghi <b>đúng nội dung</b> để cửa hàng đối chiếu nhanh. Sau khi chuyển xong, bấm nút <b>"Tôi đã chuyển khoản"</b> bên dưới.
              <c:if test="${gd.datCoc}"><br>Bạn đang <b>đặt cọc ${gd.tiLeCocApDung}%</b>: chỉ chuyển số tiền cọc ở trên, phần còn lại trả cho nhân viên giao hàng khi nhận hàng.</c:if></div>
          </div>
        </div>

        <div class="pay-actions">
          <form action="${pageContext.request.contextPath}/thanhtoanservlet" method="POST" onsubmit="return xacNhanDaChuyen(this);">
            <input type="hidden" name="action" value="dachuyen">
            <input type="hidden" name="madonhang" value="${gd.madonhang}">
            <input type="hidden" name="mathanhtoan" value="${gd.mathanhtoan}">
            <div class="field"><label>Ghi chú cho cửa hàng (không bắt buộc)</label>
              <input type="text" name="ghichukhach" maxlength="200" placeholder="VD: 6 số cuối mã giao dịch, thời gian chuyển..."></div>
            <button type="submit" class="btn">Tôi đã chuyển khoản</button>
          </form>

          <c:if test="${choPhepDatCoc}">
            <form action="${pageContext.request.contextPath}/thanhtoanservlet" method="POST" class="pay-switch">
              <input type="hidden" name="action" value="doihinhthuc">
              <input type="hidden" name="madonhang" value="${gd.madonhang}">
              <input type="hidden" name="mathanhtoan" value="${gd.mathanhtoan}">
              <span>Hình thức thanh toán:</span>
              <select name="hinhthuc">
                <option value="TOANBO" ${gd.datCoc ? '' : 'selected'}>Thanh toán toàn bộ</option>
                <option value="DATCOC" ${gd.datCoc ? 'selected' : ''}>Đặt cọc ${tiLeCoc}%</option>
              </select>
              <button type="submit" class="btn mini ghost">Đổi hình thức</button>
            </form>
          </c:if>

          <c:if test="${dsNganHang.size() > 1}">
            <form action="${pageContext.request.contextPath}/thanhtoanservlet" method="POST" class="pay-switch">
              <input type="hidden" name="action" value="doinganhang">
              <input type="hidden" name="madonhang" value="${gd.madonhang}">
              <input type="hidden" name="mathanhtoan" value="${gd.mathanhtoan}">
              <span>Muốn chuyển qua ngân hàng khác?</span>
              <select name="maphuongthuc">
                <c:forEach var="nh" items="${dsNganHang}">
                  <option value="${nh.maphuongthuc}" ${nh.maphuongthuc == gd.maphuongthuc ? 'selected' : ''}><c:out value="${nh.tenphuongthuc}"/></option>
                </c:forEach>
              </select>
              <button type="submit" class="btn mini ghost">Đổi ngân hàng</button>
            </form>
          </c:if>
        </div>
      </c:if>
    </c:otherwise>
  </c:choose>

  <p class="pay-back"><a href="${pageContext.request.contextPath}/trangthaiservlet" class="btn mini dark">&larr; Quay lại đơn hàng của tôi</a></p>
</div></main>

<jsp:include page="_lodi_footer.jsp"/>

<script>
  // Sao chép nhanh số tài khoản / số tiền / nội dung chuyển khoản
  document.querySelectorAll('.copy-btn').forEach(function (b) {
    b.addEventListener('click', function () {
      var el = document.getElementById(b.getAttribute('data-copy'));
      if (!el) { return; }
      var text = el.textContent.trim();
      var xong = function () { var cu = b.textContent; b.textContent = 'Đã chép'; setTimeout(function () { b.textContent = cu; }, 1400); };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(xong);
      } else {
        var ta = document.createElement('textarea'); ta.value = text; document.body.appendChild(ta); ta.select();
        try { document.execCommand('copy'); xong(); } catch (e) {}
        document.body.removeChild(ta);
      }
    });
  });
  // Chống bấm đúp "Tôi đã chuyển khoản"
  function xacNhanDaChuyen(form) {
    if (!confirm('Bạn đã chuyển khoản đúng số tiền và nội dung chưa?')) { return false; }
    var btn = form.querySelector('button[type=submit]');
    if (btn) { if (btn.disabled) { return false; } btn.disabled = true; btn.textContent = 'Đang gửi...'; }
    return true;
  }
</script>
</body>
</html>
