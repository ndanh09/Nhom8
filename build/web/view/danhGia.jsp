<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Mục ĐÁNH GIÁ & NHẬN XÉT trong trang chi tiết sản phẩm (ai cũng xem được).
     Được nhúng bằng <jsp:include page="danhGia.jsp"/> trong chitietsanpham.jsp; dữ liệu do
     DanhGiaServlet.napDanhGiaSanPham(...) gắn vào request. Chỉ hiển thị đánh giá đang hiển thị. --%>
<c:if test="${not empty dgThongKe}">
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<c:set var="dgTrangCT" value="${empty dgTrang ? '/chitietsanpham' : dgTrang}"/>
<c:set var="tk" value="${dgThongKe}"/>
<section class="dg-box" id="danhgia">
  <h2>Đánh giá &amp; nhận xét</h2>

  <c:if test="${not empty sessionScope.dgThongBao}">
    <div class="dg-flash ok">&#10004; <span><c:out value="${sessionScope.dgThongBao}"/></span></div>
    <c:remove var="dgThongBao" scope="session"/>
  </c:if>
  <c:if test="${not empty sessionScope.dgLoi}">
    <div class="dg-flash err">&#9888; <span><c:out value="${sessionScope.dgLoi}"/></span></div>
    <c:remove var="dgLoi" scope="session"/>
  </c:if>

  <div class="dg-summary">
    <div class="dg-score">
      <c:choose>
        <c:when test="${tk.tongLuotChamSao > 0}">
          <div class="num"><fmt:formatNumber value="${tk.diemTrungBinh}" minFractionDigits="1" maxFractionDigits="1"/><small> / 5</small></div>
          <div class="dg-stars lg" title="${tk.diemTrungBinh} trên 5 sao"><span class="fill" style="width:${tk.diemTrungBinh * 20}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span>&#9733;&#9733;&#9733;&#9733;&#9733;</div>
        </c:when>
        <c:otherwise>
          <div class="num" style="font-size:22px">Chưa có đánh giá</div>
        </c:otherwise>
      </c:choose>
      <div class="cnt"><b>${tk.tongLuotDanhGia}</b> lượt đánh giá &middot; <b>${tk.tongLuotChamSao}</b> lượt chấm sao</div>
      <c:if test="${tk.soViPham > 0}">
        <div class="cnt dg-vp-cnt">&#9888; ${tk.soViPham} đánh giá vi phạm không được tính vào điểm trung bình</div>
      </c:if>
    </div>
    <div class="dg-bars">
      <c:forEach var="i" begin="1" end="5">
        <c:set var="s" value="${6 - i}"/>
        <c:set var="so" value="${tk.soLuongTheoSao[s]}"/>
        <c:url var="uSao" value="${dgTrangCT}"><c:param name="ma" value="${dgMaSanPham}"/><c:param name="sao" value="${s}"/></c:url>
        <div class="dg-bar">
          <a href="${uSao}#danhgia">${s} &#9733;</a>
          <div class="track"><i style="width:${tk.tongLuotChamSao > 0 ? so * 100 / tk.tongLuotChamSao : 0}%"></i></div>
          <span class="n">${so}</span>
        </div>
      </c:forEach>
    </div>
  </div>

  <div class="dg-cta">
    <c:choose>
      <c:when test="${dgNut == 'duoc'}">
        <c:url var="uForm" value="/danhgia"><c:param name="action" value="form"/><c:param name="ma" value="${dgMaSanPham}"/><c:param name="madonhang" value="${dgMaDonHang}"/></c:url>
        <a class="btn" href="${uForm}">Viết đánh giá</a>
        <span class="dg-note">Bạn đã nhận sản phẩm này &mdash; hãy chia sẻ cảm nhận để giúp người mua sau.</span>
      </c:when>
      <c:when test="${dgNut == 'dangnhap'}">
        <a class="btn" href="${cp}/view/dangnhap.jsp">Đăng nhập để đánh giá</a>
        <span class="dg-note">Bạn cần đăng nhập và đã nhận hàng mới gửi được đánh giá.</span>
      </c:when>
      <c:when test="${dgNut == 'dadanhgia'}">
        <span class="dg-note"><c:out value="${dgThongBaoNut}"/> <a href="${cp}/danhgia?action=cuatoi">Xem đánh giá của tôi</a></span>
      </c:when>
      <c:when test="${dgNut == 'khong'}">
        <span class="dg-note"><c:out value="${dgThongBaoNut}"/></span>
      </c:when>
    </c:choose>
  </div>

  <div class="dg-filter">
    <c:url var="uTatCa" value="${dgTrangCT}"><c:param name="ma" value="${dgMaSanPham}"/></c:url>
    <a href="${uTatCa}#danhgia" class="${empty dgSaoLoc ? 'on' : ''}">Tất cả (${tk.tongLuotDanhGia})</a>
    <c:forEach var="i" begin="1" end="5">
      <c:set var="s" value="${6 - i}"/>
      <c:url var="uLoc" value="${dgTrangCT}"><c:param name="ma" value="${dgMaSanPham}"/><c:param name="sao" value="${s}"/></c:url>
      <a href="${uLoc}#danhgia" class="${dgSaoLoc == s ? 'on' : ''}">${s} sao (${tk.soLuongTheoSao[s]})</a>
    </c:forEach>
  </div>

  <c:choose>
    <c:when test="${empty dgDanhSach}">
      <div class="dg-empty">
        <c:choose>
          <c:when test="${not empty dgSaoLoc}">Chưa có đánh giá nào ở mức ${dgSaoLoc} sao.</c:when>
          <c:otherwise>Sản phẩm này chưa có đánh giá nào. Hãy là người đầu tiên!</c:otherwise>
        </c:choose>
      </div>
    </c:when>
    <c:otherwise>
      <c:forEach var="dg" items="${dgDanhSach}">
        <c:set var="ten" value="${empty dg.tenKhachHang ? 'Khách hàng' : dg.tenKhachHang}"/>
        <div class="dg-item${dg.viPham ? ' is-vipham' : ''}" id="dg-${dg.maDanhGia}">
          <div class="dg-head">
            <span class="dg-avatar">${fn:toUpperCase(fn:substring(ten, 0, 1))}</span>
            <span class="dg-name"><c:out value="${ten}"/></span>
            <c:if test="${dg.viPham}"><span class="dg-vp-tag" title="Đánh giá đã bị quản trị viên xác nhận vi phạm">&#9888; Đánh giá vi phạm</span></c:if>
            <c:choose>
              <c:when test="${dg.coSao}">
                <span class="dg-stars" title="${dg.soSao} sao"><span class="fill" style="width:${dg.soSao * 20}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span>&#9733;&#9733;&#9733;&#9733;&#9733;</span>
              </c:when>
              <c:otherwise><span class="dg-nostar">Chỉ nhận xét</span></c:otherwise>
            </c:choose>
            <span class="dg-date"><fmt:formatDate value="${dg.ngayDanhGia}" pattern="dd/MM/yyyy HH:mm"/></span>
          </div>
          <c:if test="${dg.coNoiDung}"><p class="dg-text"><c:out value="${dg.noiDung}"/></p></c:if>
          <c:if test="${not empty dgAnh[dg.maDanhGia]}">
            <div class="dg-anh-list">
              <c:forEach var="f" items="${dgAnh[dg.maDanhGia]}">
                <a href="${cp}/image/${fn:escapeXml(f)}" target="_blank" rel="noopener"><img src="${cp}/image/${fn:escapeXml(f)}" alt="Ảnh khách hàng chụp" loading="lazy" onerror="this.parentNode.style.display='none'"></a>
              </c:forEach>
            </div>
          </c:if>
          <c:if test="${dg.viPham}">
            <div class="dg-vp-note">&#9888; <b>Cảnh báo:</b> đánh giá này đã bị xác nhận vi phạm quy định của cửa hàng nên <b>không được tính vào điểm trung bình sao</b>.</div>
          </c:if>
          <c:if test="${dgBaoCaoDuoc and not dg.viPham and not dg.laCuaToi}">
            <div class="dg-report-row">
              <c:choose>
                <c:when test="${dg.daBaoCao}"><span class="dg-reported">&#10003; Bạn đã báo cáo đánh giá này</span></c:when>
                <c:otherwise><button type="button" class="dg-report-btn" data-id="${dg.maDanhGia}" data-ten="<c:out value='${ten}'/>">&#9873; Báo cáo đánh giá không phù hợp</button></c:otherwise>
              </c:choose>
            </div>
          </c:if>

          <%-- BÌNH LUẬN dưới đánh giá + TRẢ LỜI bình luận của người khác --%>
          <div class="bl-box" data-dg="${dg.maDanhGia}">
            <c:forEach var="bl" items="${dgBinhLuan[dg.maDanhGia]}">
              <div class="bl-item bl-lv${bl.capHienThi}" id="bl-${bl.maBinhLuan}">
                <div class="bl-head">
                  <span class="bl-name"><c:out value="${bl.tenKhachHang}"/></span>
                  <c:if test="${not empty bl.tenNguoiDuocTraLoi}"><span class="bl-to">&#8618; trả lời <b><c:out value="${bl.tenNguoiDuocTraLoi}"/></b></span></c:if>
                  <span class="bl-date"><fmt:formatDate value="${bl.ngay}" pattern="dd/MM/yyyy HH:mm"/></span>
                </div>
                <p class="bl-text"><c:out value="${bl.noiDung}"/></p>
                <c:if test="${dgBinhLuanDuoc}">
                  <button type="button" class="bl-reply-btn" data-dg="${dg.maDanhGia}" data-cha="${bl.maBinhLuan}" data-ten="<c:out value='${bl.tenKhachHang}'/>">Trả lời</button>
                </c:if>
              </div>
            </c:forEach>
            <c:choose>
              <c:when test="${dgBinhLuanDuoc}">
                <button type="button" class="bl-new-btn" data-dg="${dg.maDanhGia}" data-cha="" data-ten="">&#128172; Viết bình luận</button>
              </c:when>
              <c:otherwise>
                <a class="bl-login" href="${cp}/view/dangnhap.jsp">Đăng nhập để bình luận</a>
              </c:otherwise>
            </c:choose>
          </div>
        </div>
      </c:forEach>
    </c:otherwise>
  </c:choose>
</section>

<%-- Form bình luận / trả lời dùng chung: JS di chuyển xuống ngay dưới bình luận được bấm "Trả lời". Gửi POST /binhluandanhgia (có CSRF). --%>
<c:if test="${dgBinhLuanDuoc}">
<form method="post" action="${cp}/binhluandanhgia" id="blForm" class="bl-form" hidden>
  <input type="hidden" name="csrfToken" value="<c:out value='${dgCsrf}'/>">
  <input type="hidden" name="id" id="blDg" value="">
  <input type="hidden" name="cha" id="blCha" value="">
  <input type="hidden" name="ma" value="<c:out value='${dgMaSanPham}'/>">
  <div class="bl-replying" id="blReplying"></div>
  <textarea name="noidung" id="blNoiDung" maxlength="${dgBinhLuanToiDa}" rows="2" required placeholder="Viết bình luận (tối đa ${dgBinhLuanToiDa} ký tự)"></textarea>
  <div class="dg-actions">
    <button type="submit" class="btn">Gửi</button>
    <button type="button" class="btn ghost" id="blHuy">Hủy</button>
  </div>
</form>
<script>
(function () {
  var form = document.getElementById('blForm');
  if (!form) { return; }
  var dg = document.getElementById('blDg'), cha = document.getElementById('blCha');
  var lbl = document.getElementById('blReplying'), nd = document.getElementById('blNoiDung');
  function dong() { form.hidden = true; nd.value = ''; }
  document.querySelectorAll('.bl-reply-btn, .bl-new-btn').forEach(function (b) {
    b.addEventListener('click', function () {
      dg.value = b.getAttribute('data-dg');
      cha.value = b.getAttribute('data-cha') || '';
      var ten = b.getAttribute('data-ten');
      lbl.textContent = ten ? 'Đang trả lời ' + ten : 'Bình luận về đánh giá này';
      b.insertAdjacentElement('afterend', form);   // đặt form ngay dưới nút vừa bấm
      form.hidden = false;
      nd.focus();
    });
  });
  document.getElementById('blHuy').addEventListener('click', dong);
  form.addEventListener('submit', function () {
    var nut = form.querySelector('button[type=submit]');
    setTimeout(function () { nut.disabled = true; }, 0);   // chống bấm đúp
  });
})();
</script>
</c:if>

<%-- Hộp thoại báo cáo đánh giá: chỉ có khi khách đã đăng nhập (dgBaoCaoDuoc). Gửi POST /baocaodanhgia (có CSRF). --%>
<c:if test="${dgBaoCaoDuoc}">
<div class="dg-modal" id="dgReportModal" hidden>
  <div class="dg-modal-box" role="dialog" aria-modal="true" aria-labelledby="dgReportTitle">
    <h3 id="dgReportTitle">Báo cáo đánh giá không phù hợp</h3>
    <p class="dg-note">Bạn đang báo cáo đánh giá của <b id="dgReportWho"></b>. Quản trị viên sẽ xem xét; chỉ khi xác nhận vi phạm thì người viết mới bị cảnh cáo.</p>
    <form method="post" action="${cp}/baocaodanhgia" id="dgReportForm">
      <input type="hidden" name="csrfToken" value="<c:out value='${dgCsrf}'/>">
      <input type="hidden" name="id" id="dgReportId" value="">
      <input type="hidden" name="ma" value="<c:out value='${dgMaSanPham}'/>">
      <div class="dg-reasons">
        <c:forEach var="e" items="${dgLyDoBaoCao}">
          <label class="dg-reason"><input type="radio" name="lydo" value="${e.key}"> <span><c:out value="${e.value}"/></span></label>
        </c:forEach>
      </div>
      <textarea name="mota" id="dgReportMota" maxlength="${dgToiDaMoTaBaoCao}" placeholder="Mô tả thêm (bắt buộc nếu chọn &quot;Khác&quot;, tối đa ${dgToiDaMoTaBaoCao} ký tự)"></textarea>
      <div class="dg-report-err" id="dgReportErr" role="alert"></div>
      <div class="dg-actions">
        <button type="submit" class="btn">Gửi báo cáo</button>
        <button type="button" class="btn ghost" data-close>Hủy</button>
      </div>
    </form>
  </div>
</div>
<script>
(function () {
  var modal = document.getElementById('dgReportModal');
  if (!modal) { return; }
  var form = document.getElementById('dgReportForm');
  var idInp = document.getElementById('dgReportId');
  var who = document.getElementById('dgReportWho');
  var mota = document.getElementById('dgReportMota');
  var err = document.getElementById('dgReportErr');
  function moHop(id, ten) {
    form.reset();
    idInp.value = id;
    who.textContent = ten || 'khách hàng';
    err.textContent = '';
    modal.hidden = false;
    document.body.classList.add('dg-modal-open');
    var dau = form.querySelector('input[type=radio]');
    if (dau) { dau.focus(); }
  }
  function dongHop() {
    modal.hidden = true;
    document.body.classList.remove('dg-modal-open');
  }
  document.querySelectorAll('.dg-report-btn').forEach(function (b) {
    b.addEventListener('click', function () { moHop(b.getAttribute('data-id'), b.getAttribute('data-ten')); });
  });
  modal.addEventListener('click', function (e) {
    if (e.target === modal || e.target.hasAttribute('data-close')) { dongHop(); }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && !modal.hidden) { dongHop(); }
  });
  form.addEventListener('change', function () { err.textContent = ''; });
  form.addEventListener('submit', function (e) {
    var r = form.querySelector('input[name=lydo]:checked');
    if (!r) { e.preventDefault(); err.textContent = 'Vui lòng chọn lý do báo cáo.'; return; }
    if (r.value === 'khac' && mota.value.trim().length < 5) {
      e.preventDefault();
      err.textContent = 'Chọn "Khác" thì cần mô tả ít nhất 5 ký tự.';
      mota.focus();
      return;
    }
    var nut = form.querySelector('button[type=submit]');
    setTimeout(function () { nut.disabled = true; }, 0);   // chống bấm đúp
  });
})();
</script>
</c:if>
</c:if>
