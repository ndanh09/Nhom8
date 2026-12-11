<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="robots" content="noindex, nofollow">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Đổi mật khẩu - LODI AUTHENTIC STORE</title>
<link rel="stylesheet" href="${cp}/css/fonts.css">
<link rel="stylesheet" href="${cp}/css/lodi.css">
<link rel="stylesheet" href="${cp}/css/lodi-extra.css">
<link rel="stylesheet" href="${cp}/css/lodi-hoso.css">
</head>
<body>
<jsp:include page="/view/_lodi_header.jsp"/>
<main class="hoso-wrap">
  <div class="hoso-card">
    <div class="hoso-cover"><h1>Bảo mật tài khoản</h1></div>
    <section class="hoso-sec">
      <h2>Đổi mật khẩu</h2>
      <p>Chọn mật khẩu mới có ít nhất 8 ký tự.</p>
      <c:if test="${not empty error}">
        <div class="alert error" role="alert" style="display:flex"><span class="ico">!</span><div><c:out value="${error}"/></div></div>
      </c:if>
      <form class="hoso-form" action="${cp}/doimatkhau" method="post" autocomplete="off">
        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
        <div class="field">
          <label for="currentPassword">Mật khẩu hiện tại</label>
          <div class="pw-wrap"><input id="currentPassword" name="currentPassword" type="password" maxlength="100" autocomplete="current-password" required><button type="button" class="pw-toggle" data-target="currentPassword">Hiện</button></div>
        </div>
        <div class="field">
          <label for="newPassword">Mật khẩu mới</label>
          <div class="pw-wrap"><input id="newPassword" name="newPassword" type="password" minlength="8" maxlength="100" autocomplete="new-password" aria-describedby="passwordHint" required><button type="button" class="pw-toggle" data-target="newPassword">Hiện</button></div>
          <small id="passwordHint">Mật khẩu phải có ít nhất 8 ký tự.</small>
        </div>
        <div class="field">
          <label for="confirmPassword">Xác nhận mật khẩu mới</label>
          <div class="pw-wrap"><input id="confirmPassword" name="confirmPassword" type="password" minlength="8" maxlength="100" autocomplete="new-password" required><button type="button" class="pw-toggle" data-target="confirmPassword">Hiện</button></div>
        </div>
        <div class="hoso-btns">
          <button class="btn" type="submit">Xác nhận đổi mật khẩu</button>
          <a class="btn dark" href="${cp}/trangcanhan">Hủy</a>
        </div>
      </form>
    </section>
  </div>
</main>
<jsp:include page="/view/_lodi_footer.jsp"/>
<script>
document.querySelectorAll('.pw-toggle').forEach(function(button){
  button.addEventListener('click',function(){
    var input=document.getElementById(this.dataset.target);
    var showing=input.type==='password';
    input.type=showing?'text':'password';
    this.textContent=showing?'Ẩn':'Hiện';
  });
});
</script>
</body>
</html>
