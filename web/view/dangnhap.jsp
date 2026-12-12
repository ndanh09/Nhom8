<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Đăng nhập - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-login.css">
</head>
<body class="lodi-login-body">
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value=""/></jsp:include>
<main class="lodi-login-page">
  <div class="lodi-login-shell">
    <section class="lodi-login-story" aria-label="LODI Club">
      <div class="lodi-login-pitch" aria-hidden="true"></div>
      <div class="lodi-login-story-top">
        <div class="lodi-login-kicker"><i></i> LODI CLUB · VIP ACCESS</div>
        <h1>TỪ KHÁN ĐÀI<br><em>XUỐNG PHỐ.</em></h1>
        <p>Bước vào đường hầm hội viên để mở khóa kho lưu trữ áo đấu chính hãng, cá nhân hóa tên số chuẩn phòng thay đồ và đặc quyền dành riêng cho tín đồ bóng đá.</p>
        <ul>
          <li><span>☆</span><div><b>Tích điểm đổi quà &amp; voucher độc quyền</b><small>Quy đổi điểm thưởng trực tiếp cho mỗi đơn hàng áo đấu.</small></div></li>
          <li><span>◷</span><div><b>Quyền mua sớm New Drop mỗi thứ Sáu</b><small>Ưu tiên đặt trước các phiên bản giới hạn và retro hiếm.</small></div></li>
          <li><span>⛨</span><div><b>Theo dõi đơn hàng &amp; bảo hành chính hãng 100%</b><small>Tra cứu vận đơn thời gian thực &amp; bảo hành in tên số.</small></div></li>
        </ul>
      </div>
      <div class="lodi-login-pass">
        <div class="lodi-login-pass-shimmer" aria-hidden="true"></div>
        <div class="lodi-login-pass-content">
          <div class="lodi-pass-top"><small>LODI PASS · SEASON 2026</small><span>VERIFIED</span></div>
          <strong>STADIUM MEMBER CARD</strong>
          <div class="lodi-pass-bottom"><small>GATE 06 · HANOI</small><span aria-hidden="true">▥</span></div>
        </div>
      </div>
    </section>

    <section class="lodi-login-form-panel" aria-labelledby="loginTitle">
      <div class="lodi-login-eyebrow">LODI / FOOTBALL CULTURE</div>
      <h2 id="loginTitle"><c:choose><c:when test="${param.loginMode == 'staff'}">CỔNG QUẢN TRỊ</c:when><c:otherwise>ĐĂNG NHẬP</c:otherwise></c:choose></h2>
      <p class="lodi-login-intro">Chọn khu vực tài khoản để xem hướng dẫn đăng nhập phù hợp.</p>

      <div class="lodi-login-roles" role="group" aria-label="Loại tài khoản">
        <button type="button" class="lodi-login-role ${param.loginMode == 'staff' ? '' : 'is-selected'}" data-login-mode="customer" aria-pressed="${param.loginMode == 'staff' ? 'false' : 'true'}">
          <span class="lodi-role-icon" aria-hidden="true">♙</span><span><b>Khách hàng</b><small>Mua sắm · Đơn hàng · LODI Club</small></span><i aria-hidden="true">✓</i>
        </button>
        <button type="button" class="lodi-login-role ${param.loginMode == 'staff' ? 'is-selected' : ''}" data-login-mode="staff" aria-pressed="${param.loginMode == 'staff' ? 'true' : 'false'}">
          <span class="lodi-role-icon" aria-hidden="true">▦</span><span><b>Admin / Quản lý</b><small>Quản trị cửa hàng và vận hành</small></span><i aria-hidden="true">✓</i>
        </button>
      </div>
      <p class="lodi-login-mode-note" id="loginModeNote" aria-live="polite"><c:choose><c:when test="${param.loginMode == 'staff'}">Dành cho tài khoản Admin và Quản lý được cấp quyền quản trị cửa hàng.</c:when><c:otherwise>Đăng nhập tài khoản khách hàng để mua sắm, xem đơn và điểm thưởng.</c:otherwise></c:choose></p>

      <c:if test="${error != null}"><div class="alert error lodi-login-alert" role="alert"><span class="ico">!</span><div><c:out value="${error}"/></div></div></c:if>
      <c:if test="${error == null && param.khoa == '1'}"><div class="alert error lodi-login-alert" role="alert"><span class="ico">!</span><div>Tài khoản của bạn đã bị khóa do nhận đủ 3 lần cảnh cáo vì đăng đánh giá vi phạm quy định nên phiên đăng nhập đã kết thúc. Vui lòng liên hệ cửa hàng để được hỗ trợ.</div></div></c:if>
      <c:if test="${success != null}"><div class="alert lodi-login-alert" role="status"><div><c:out value="${success}"/></div></div></c:if>

      <form class="lodi-login-form" action="${pageContext.request.contextPath}/dangnhapsvl" method="post">
        <input type="hidden" id="loginMode" name="loginMode" value="${param.loginMode == 'staff' ? 'staff' : 'customer'}">
        <div class="field"><label for="email">Email <span class="req">*</span></label><input id="email" name="email" type="email" placeholder="email@example.com" required autocomplete="username"></div>
        <div class="field"><div class="lodi-login-label-row"><label for="matkhau">Mật khẩu <span class="req">*</span></label><a href="${pageContext.request.contextPath}/forgotpassword">Quên mật khẩu?</a></div><div class="pw-wrap"><input id="matkhau" name="matkhau" type="password" placeholder="Nhập mật khẩu" required autocomplete="current-password"><button type="button" class="pw-toggle" data-target="matkhau">Hiện</button></div></div>
        <label class="lodi-login-remember"><input type="checkbox" name="remember"><span>Ghi nhớ đăng nhập</span></label>
        <button type="submit" name="action" class="lodi-login-submit"><span id="loginSubmitLabel"><c:choose><c:when test="${param.loginMode == 'staff'}">ĐĂNG NHẬP ADMIN / QUẢN LÝ</c:when><c:otherwise>ĐĂNG NHẬP KHÁCH HÀNG</c:otherwise></c:choose></span><span aria-hidden="true">↗</span></button>
      </form>
      <p class="lodi-login-routing">Chọn đúng loại tài khoản. Sau khi xác thực, hệ thống sẽ chuyển đến khu vực tương ứng.</p>
      <div class="lodi-login-register">Chưa có tài khoản khách hàng? <a href="${pageContext.request.contextPath}/dangkysvl">Đăng ký ngay</a></div>
    </section>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
document.querySelectorAll('.pw-toggle').forEach(function(b){
  b.addEventListener('click',function(){
    var i=document.getElementById(this.dataset.target);
    var show=i.type==='password'; i.type=show?'text':'password'; this.textContent=show?'Ẩn':'Hiện';
  });
});
document.querySelectorAll('[data-login-mode]').forEach(function(button){
  button.addEventListener('click',function(){
    var isStaff=this.dataset.loginMode==='staff';
    document.querySelectorAll('[data-login-mode]').forEach(function(option){
      var selected=option===button;
      option.classList.toggle('is-selected',selected);
      option.setAttribute('aria-pressed',String(selected));
    });
    document.getElementById('loginTitle').textContent=isStaff?'CỔNG QUẢN TRỊ':'ĐĂNG NHẬP';
    document.getElementById('loginSubmitLabel').textContent=isStaff?'ĐĂNG NHẬP ADMIN / QUẢN LÝ':'ĐĂNG NHẬP KHÁCH HÀNG';
    document.getElementById('loginMode').value=isStaff?'staff':'customer';
    document.getElementById('loginModeNote').textContent=isStaff
      ?'Dành cho tài khoản Admin và Quản lý được cấp quyền quản trị cửa hàng.'
      :'Đăng nhập tài khoản khách hàng để mua sắm, xem đơn và điểm thưởng.';
  });
});
</script>
</body>
</html>
