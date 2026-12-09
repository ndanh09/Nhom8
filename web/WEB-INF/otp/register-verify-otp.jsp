<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@page import="util.CsrfToken"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Xác thực Gmail đăng ký - LODI</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<style>.otp-box{max-width:460px;margin:48px auto}.otp-inputs{display:flex;gap:8px;justify-content:center;margin:20px 0}.otp-inputs input{width:48px;height:56px;text-align:center;font-size:24px;border:1px solid #bbb;border-radius:8px}.otp-actions{display:flex;gap:12px;align-items:center;flex-wrap:wrap}.otp-actions form{margin:0}</style>
</head>
<body data-otp-left="${otpRemainingMillis}" data-resend-left="${resendRemainingMillis}">
<jsp:include page="/view/_lodi_header.jsp"><jsp:param name="active" value=""/></jsp:include>
<main class="container"><div class="form-box otp-box"><h2>Xác thực Gmail đăng ký</h2>
<p class="form-intro">Nhập mã 6 chữ số đã gửi đến Gmail của bạn.</p>
<c:if test="${not empty error}"><div class="alert error" style="display:flex">${error}</div></c:if>
<c:if test="${not empty sessionScope.registerOtpError}"><div class="alert error" style="display:flex">${sessionScope.registerOtpError}<% session.removeAttribute("registerOtpError"); %></div></c:if>
<c:if test="${not empty sessionScope.registerOtpSuccess}"><div class="alert" style="display:flex">${sessionScope.registerOtpSuccess}<% session.removeAttribute("registerOtpSuccess"); %></div></c:if>
<form action="${pageContext.request.contextPath}/verifyregisterotp" method="post" id="verifyRegisterForm">
<input type="hidden" name="csrfToken" value="<%= CsrfToken.getOrCreate(request) %>"><input type="hidden" name="otp" id="otpValue">
<div class="otp-inputs" id="otpInputs"><input inputmode="numeric" maxlength="1" autofocus><input inputmode="numeric" maxlength="1"><input inputmode="numeric" maxlength="1"><input inputmode="numeric" maxlength="1"><input inputmode="numeric" maxlength="1"><input inputmode="numeric" maxlength="1"></div>
<p class="note">Mã còn hiệu lực: <strong id="timer">05:00</strong></p><button type="submit" class="btn">Xác nhận và tạo tài khoản</button></form>
<div class="otp-actions"><form action="${pageContext.request.contextPath}/resendregisterotp" method="post"><input type="hidden" name="csrfToken" value="<%= CsrfToken.getOrCreate(request) %>"><button class="btn" id="resend" type="submit" disabled>Gửi lại mã (60)</button></form><a href="${pageContext.request.contextPath}/registerotpback">Quay lại nhập thông tin</a></div>
</div></main>
<jsp:include page="/view/_lodi_footer.jsp"/>
<script>
const boxes=[...document.querySelectorAll('#otpInputs input')],hidden=document.getElementById('otpValue');
boxes.forEach((b,i)=>{b.addEventListener('input',()=>{b.value=b.value.replace(/\D/g,'').slice(-1);if(b.value&&i<5)boxes[i+1].focus();hidden.value=boxes.map(x=>x.value).join('')});b.addEventListener('keydown',e=>{if(e.key==='Backspace'&&!b.value&&i>0)boxes[i-1].focus()});b.addEventListener('paste',e=>{const v=(e.clipboardData.getData('text')||'').replace(/\D/g,'').slice(0,6);if(v){e.preventDefault();boxes.forEach((x,j)=>x.value=v[j]||'');hidden.value=v;boxes[Math.min(v.length,5)].focus()}})});
document.getElementById('verifyRegisterForm').addEventListener('submit',e=>{hidden.value=boxes.map(x=>x.value).join('');if(hidden.value.length!==6){e.preventDefault();boxes.find(x=>!x.value)?.focus()}});
let left=Math.max(0,Math.ceil(Number(document.body.dataset.otpLeft)/1000));const paint=()=>document.getElementById('timer').textContent=String(Math.floor(left/60)).padStart(2,'0')+':'+String(left%60).padStart(2,'0');paint();setInterval(()=>{left=Math.max(0,left-1);paint()},1000);
let wait=Math.max(0,Math.ceil(Number(document.body.dataset.resendLeft)/1000));const resend=document.getElementById('resend');const paintResend=()=>{if(wait<=0){resend.disabled=false;resend.textContent='Gửi lại mã'}else resend.textContent='Gửi lại mã ('+wait+')'};paintResend();const tick=setInterval(()=>{wait=Math.max(0,wait-1);paintResend();if(wait<=0)clearInterval(tick)},1000);
</script>
</body>
</html>
