<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- Tùy chỉnh thông tin cá nhân (Hoàng Thanh Sơn). Dữ liệu do ChinhSuaThongTinServlet (/chinhsuathongtin) nạp.
     Chỉ sửa: họ tên, số điện thoại, địa chỉ, ảnh đại diện. Email chỉ hiển thị (khóa chính). Không có mật khẩu. --%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<c:choose>
  <c:when test="${not empty hoSo.avatar and fn:startsWith(hoSo.avatar, 'avatar_')}"><c:set var="avSrc" value="${cp}/image/${hoSo.avatar}"/></c:when>
  <c:otherwise><c:set var="avSrc" value="${cp}/image/avatar_default.png"/></c:otherwise>
</c:choose>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tùy chỉnh thông tin - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${cp}/image/favicon.png">
<link rel="stylesheet" href="${cp}/css/fonts.css">
<link rel="stylesheet" href="${cp}/css/lodi.css">
<link rel="stylesheet" href="${cp}/css/lodi-extra.css">
<link rel="stylesheet" href="${cp}/css/lodi-hoso.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value=""/></jsp:include>
<main class="hoso-wrap">
  <div class="hoso-card">
    <div class="hoso-cover"><h1>Tùy chỉnh thông tin</h1></div>
    <img class="hoso-avatar" id="avatarTop" src="${fn:escapeXml(avSrc)}" alt="" onerror="this.onerror=null;this.src='${cp}/image/avatar_default.png'">

    <c:if test="${not empty dsLoi}">
      <div class="alert error" style="display:flex"><span class="ico">!</span><div>
        <c:choose>
          <c:when test="${fn:length(dsLoi) == 1}"><c:out value="${dsLoi[0]}"/></c:when>
          <c:otherwise><ul><c:forEach var="e" items="${dsLoi}"><li><c:out value="${e}"/></li></c:forEach></ul></c:otherwise>
        </c:choose>
        <c:if test="${fn:length(dsLoi) > 0}"><div style="font-size:12.5px;margin-top:4px;opacity:.85">Nếu bạn đã chọn ảnh mới, vui lòng chọn lại ảnh sau khi sửa lỗi.</div></c:if>
      </div></div>
    </c:if>

    <form class="hoso-form" id="hosoForm" action="${cp}/chinhsuathongtin" method="post" enctype="multipart/form-data" novalidate style="margin-top:18px">
      <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">

      <div class="hoso-avatar-edit">
        <img id="avatarPreview" src="${fn:escapeXml(avSrc)}" alt="Xem trước ảnh đại diện" data-goc="${fn:escapeXml(avSrc)}" onerror="this.onerror=null;this.src='${cp}/image/avatar_default.png'">
        <div class="pick">
          <b>Ảnh đại diện</b>
          <input type="file" id="avatar" name="avatar" accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp">
          <span class="hint">JPG, JPEG, PNG hoặc WEBP, tối đa 5MB. Ảnh chỉ được lưu khi bạn bấm "Lưu thay đổi".</span>
          <div class="err" id="avatarErr"></div>
        </div>
      </div>

      <div class="field">
        <label for="email">Email</label>
        <input id="email" type="email" value="${fn:escapeXml(hoSo.email)}" readonly aria-readonly="true">
        <span class="hint">Email là định danh của tài khoản nên không thể thay đổi.</span>
      </div>
      <div class="field" id="f-hoten">
        <label for="hoten">Họ và tên <span class="req">*</span></label>
        <input id="hoten" name="hoten" type="text" maxlength="100" value="${fn:escapeXml(fHoten)}" required autocomplete="name" placeholder="Nguyễn Văn A">
        <div class="err"></div>
      </div>
      <div class="field" id="f-sdt">
        <label for="sodienthoai">Số điện thoại <span class="req">*</span></label>
        <input id="sodienthoai" name="sodienthoai" type="tel" maxlength="20" value="${fn:escapeXml(fSdt)}" required autocomplete="tel" placeholder="09xxxxxxxx">
        <div class="err"></div>
      </div>
      <div class="field" id="f-diachi">
        <label for="diachi">Địa chỉ</label>
        <input id="diachi" name="diachi" type="text" maxlength="255" value="${fn:escapeXml(fDiachi)}" autocomplete="street-address" placeholder="Địa chỉ nhận hàng mặc định">
        <div class="err"></div>
      </div>

      <div class="hoso-btns" style="padding-left:0;padding-right:0">
        <button type="submit" class="btn" id="btnLuu">Lưu thay đổi</button>
        <a class="btn dark" href="${cp}/trangcanhan">Hủy</a>
      </div>
    </form>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
(function () {
  var form = document.getElementById('hosoForm');
  var file = document.getElementById('avatar');
  var preview = document.getElementById('avatarPreview');
  var top = document.getElementById('avatarTop');
  var avErr = document.getElementById('avatarErr');
  var objUrl = null;
  var TOI_DA = 5 * 1024 * 1024;

  function datAnh(src) { preview.src = src; if (top) { top.src = src; } }
  function xoaUrl() { if (objUrl) { URL.revokeObjectURL(objUrl); objUrl = null; } }

  // Xem trước ảnh ngay khi chọn (chưa lưu). Kiểm tra sơ bộ phía trình duyệt; server kiểm tra lại đầy đủ.
  file.addEventListener('change', function () {
    avErr.textContent = '';
    xoaUrl();
    var f = file.files && file.files[0];
    if (!f) { datAnh(preview.getAttribute('data-goc')); return; }
    var ten = (f.name || '').toLowerCase();
    var duoiOk = /\.(jpe?g|png|webp)$/.test(ten);
    var mimeOk = /^image\/(jpeg|png|webp)$/.test(f.type);
    if (!duoiOk || !mimeOk) {
      avErr.textContent = 'Chỉ chấp nhận ảnh JPG, JPEG, PNG hoặc WEBP.';
      file.value = ''; datAnh(preview.getAttribute('data-goc')); return;
    }
    if (f.size > TOI_DA) {
      avErr.textContent = 'Ảnh vượt quá 5MB. Vui lòng chọn ảnh nhỏ hơn.';
      file.value = ''; datAnh(preview.getAttribute('data-goc')); return;
    }
    objUrl = URL.createObjectURL(f);
    datAnh(objUrl);
  });

  function loi(id, msg) {
    var box = document.getElementById(id);
    box.querySelector('.err').textContent = msg || '';
    box.classList.toggle('bad', !!msg);
    return !msg;
  }

  form.addEventListener('submit', function (e) {
    var hoten = form.hoten.value.replace(/\s+/g, ' ').trim();
    var sdt = form.sodienthoai.value.replace(/[\s.\-()]/g, '');
    var diachi = form.diachi.value.trim();
    var ok = true;

    ok = loi('f-hoten', !hoten ? 'Vui lòng nhập họ và tên.'
      : (hoten.length < 2 || hoten.length > 100) ? 'Họ và tên phải từ 2 đến 100 ký tự.'
      : /[<>]/.test(hoten) ? 'Họ và tên không được chứa ký tự < >.' : '') && ok;
    ok = loi('f-sdt', !sdt ? 'Vui lòng nhập số điện thoại.'
      : !/^\+?[0-9]{9,12}$/.test(sdt) ? 'Số điện thoại không hợp lệ (9 đến 12 chữ số, có thể bắt đầu bằng +).' : '') && ok;
    ok = loi('f-diachi', diachi.length > 255 ? 'Địa chỉ không được dài quá 255 ký tự.'
      : /[<>]/.test(diachi) ? 'Địa chỉ không được chứa ký tự < >.' : '') && ok;

    if (!ok) {
      e.preventDefault();
      var bad = form.querySelector('.field.bad input');
      if (bad) { bad.focus(); }
      return;
    }
    var btn = document.getElementById('btnLuu');
    btn.disabled = true; btn.textContent = 'Đang lưu...';
  });
})();
</script>
</body>
</html>
