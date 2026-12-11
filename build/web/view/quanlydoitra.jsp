<%@ page language="java" contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quản Lý Đổi Trả Hàng - LODI AUTHENTIC STORE</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Inter',sans-serif}
body{background:#e7e2d2;color:#1c1b18;min-height:100vh}
.header{height:70px;display:flex;justify-content:space-between;align-items:center;padding:0 35px;background:#141414;border-bottom:2px solid #164a38;position:fixed;top:0;left:0;width:100%;z-index:10}
.header-title{font-family:'Barlow Condensed',serif;font-size:22px;font-weight:700;color:#e6c65a;letter-spacing:2px;text-transform:uppercase}
.nav a{color:#c9a227;text-decoration:none;font-size:13px;font-weight:600;margin-left:22px;text-transform:uppercase}
.nav a:hover{color:#e6c65a}
.wrap{max-width:1300px;margin:0 auto;padding:100px 24px 40px}
h1{font-family:'Barlow Condensed',serif;font-size:28px;margin-bottom:6px}
.sub{color:#6b6657;font-size:14px;margin-bottom:22px}
.tabs{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:18px}
.tabs a{padding:9px 18px;border-radius:0;border:1px solid #164a38;color:#1c1b18;text-decoration:none;font-size:13px;font-weight:600;background:#f6f2e4}
.tabs a.on{background:#141414;color:#e6c65a}
.count{display:inline-block;min-width:20px;padding:1px 7px;margin-left:6px;border-radius:0;background:#b3261e;color:#fff;font-size:11px;text-align:center}
.alert{padding:12px 16px;border-radius:0;margin-bottom:16px;font-size:14px}
.alert.ok{background:#dff0d8;border:1px solid #9bc78a;color:#2d5a1b}
.alert.err{background:#f8d7da;border:1px solid #e0a1a7;color:#7a1c24}
.box{background:#fffdf5;border:1px solid #d8cfb2;border-radius:0;overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:14px}
th{background:#141414;color:#e6c65a;text-align:left;padding:12px 14px;font-size:12px;text-transform:uppercase;letter-spacing:.5px;white-space:nowrap}
td{padding:12px 14px;border-bottom:1px solid #e6dfc8;vertical-align:top}
tr:last-child td{border-bottom:0}
.badge{display:inline-block;padding:4px 10px;border-radius:0;font-size:12px;font-weight:600;white-space:nowrap}
.b-wait{background:#fff0c2;color:#7a5a00}
.b-ok{background:#dff0d8;color:#2d5a1b}
.b-no{background:#f8d7da;color:#7a1c24}
.act{display:flex;flex-direction:column;gap:8px;min-width:230px}
.act form{display:flex;gap:6px;margin:0}
.act input[type=text]{flex:1;padding:7px 9px;border:1px solid #cbbf98;border-radius:0;font-size:13px}
.btn{padding:7px 14px;border:0;border-radius:0;font-size:13px;font-weight:600;cursor:pointer}
.btn.ok{background:#2d6a2d;color:#fff}
.btn.no{background:#b3261e;color:#fff}
.muted{color:#7d7766;font-size:13px}
.empty{text-align:center;padding:40px;color:#7d7766}
.anh-loi{width:90px;height:90px;object-fit:cover;border-radius:0;border:1px solid #cbbf98;display:block;cursor:zoom-in}
</style>
</head>
<body>
<div class="header">
  <div class="header-title">LODI Authentic Store</div>
  <div class="nav">
    <a href="${pageContext.request.contextPath}/nguoibanservlet">Quản lý sản phẩm</a>
    <a href="${pageContext.request.contextPath}/capnhattrangthaiservlet">Cập nhật trạng thái</a>
    <a href="${pageContext.request.contextPath}/quanlyhoadonservlet">Quản lý hóa đơn</a>
  </div>
</div>
<jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="doitra"/></jsp:include>

<div class="wrap">
  <h1>Quản lý đổi trả hàng</h1>
  <div class="sub">Khách chỉ được gửi yêu cầu khi sản phẩm lỗi, trong 7 ngày kể từ khi nhận hàng. Hoàn tiền: sản phẩm chuyển sang Hủy/Hoàn trả, thu hồi điểm thưởng, KHÔNG cộng lại kho (hàng lỗi). Đổi sản phẩm mới: trừ kho 1 sản phẩm mới cùng mẫu/size, giữ nguyên điểm thưởng, không cộng lại kho hàng lỗi.</div>

  <c:if test="${not empty doiTraThongBao}"><div class="alert ok"><c:out value="${doiTraThongBao}"/></div></c:if>
  <c:if test="${not empty doiTraLoi}"><div class="alert err"><c:out value="${doiTraLoi}"/></div></c:if>

  <div class="tabs">
    <a href="?loc=CHO_DUYET" class="${loc == 'CHO_DUYET' ? 'on' : ''}">Chờ duyệt<c:if test="${soChoDuyet > 0}"><span class="count">${soChoDuyet}</span></c:if></a>
    <a href="?loc=DA_DUYET" class="${loc == 'DA_DUYET' ? 'on' : ''}">Đã duyệt</a>
    <a href="?loc=TU_CHOI" class="${loc == 'TU_CHOI' ? 'on' : ''}">Đã từ chối</a>
    <a href="?loc=TAT_CA" class="${loc == 'TAT_CA' ? 'on' : ''}">Tất cả</a>
  </div>

  <div class="box">
    <table>
      <thead>
        <tr>
          <th>Mã YC</th>
          <th>Ngày gửi</th>
          <th>Khách hàng</th>
          <th>Đơn</th>
          <th>Sản phẩm</th>
          <th>Hình thức</th>
          <th>Hoàn tiền</th>
          <th>Lý do</th>
          <th>Ảnh lỗi</th>
          <th>Trạng thái</th>
          <th>Xử lý</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="yc" items="${dsYeuCau}">
          <tr>
            <td>#${yc.id}</td>
            <td><fmt:formatDate value="${yc.ngaytao}" pattern="dd/MM/yyyy HH:mm"/></td>
            <td><c:out value="${yc.makhachhang}"/></td>
            <td><a href="${pageContext.request.contextPath}/hoadonservlet?madonhang=${yc.madonhang}">#ORD-${yc.madonhang}</a></td>
            <td><c:out value="${empty yc.tensanpham ? yc.masanpham : yc.tensanpham}"/><br><span class="muted">Size <c:out value="${yc.kichco}"/> &times; ${yc.soluong}</span><c:set var="inItem" value="${yc.dongIn}"/><c:set var="showTienDoIn" value="true"/><%@ include file="_inan_dong.jspf" %></td>
            <td>
              <c:choose>
                <c:when test="${yc.doiSanPham}"><span class="badge b-wait">Đổi sản phẩm mới</span><br><span class="muted">cùng size <b><c:out value="${yc.kichco}"/></b></span></c:when>
                <c:otherwise><span class="badge b-no">Hoàn tiền</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${yc.doiSanPham}"><span class="muted">Không hoàn tiền</span></c:when>
                <c:otherwise><b><fmt:formatNumber value="${yc.thanhTien}" type="number" groupingUsed="true"/>đ</b></c:otherwise>
              </c:choose>
            </td>
            <td><c:out value="${yc.lydo}"/></td>
            <td>
              <c:choose>
                <c:when test="${not empty yc.hinhanh}"><a href="${pageContext.request.contextPath}/image/${fn:escapeXml(yc.hinhanh)}" target="_blank" rel="noopener" title="Bấm để xem ảnh lớn"><img src="${pageContext.request.contextPath}/image/${fn:escapeXml(yc.hinhanh)}" alt="Ảnh sản phẩm lỗi" class="anh-loi"></a></c:when>
                <c:otherwise><span class="muted">Không có ảnh</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${yc.trangthai == 'CHO_DUYET'}"><span class="badge b-wait">Chờ duyệt</span></c:when>
                <c:when test="${yc.trangthai == 'DA_DUYET'}"><span class="badge b-ok">Đã duyệt</span></c:when>
                <c:otherwise><span class="badge b-no">Đã từ chối</span></c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${yc.trangthai == 'CHO_DUYET'}">
                  <div class="act">
                    <form action="${pageContext.request.contextPath}/quanlydoitraservlet" method="POST" onsubmit="return confirm('${yc.doiSanPham ? 'Duyệt ĐỔI SẢN PHẨM MỚI cho yêu cầu' : 'Duyệt HOÀN TIỀN cho yêu cầu'} #${yc.id}?');">
                      <input type="hidden" name="action" value="duyet">
                      <input type="hidden" name="id" value="${yc.id}">
                      <input type="hidden" name="loc" value="${loc}">
                      <button type="submit" class="btn ok"><c:out value="${yc.doiSanPham ? 'Duyệt đổi sản phẩm mới' : 'Duyệt hoàn tiền'}"/></button>
                    </form>
                    <form action="${pageContext.request.contextPath}/quanlydoitraservlet" method="POST" onsubmit="return confirm('Từ chối yêu cầu #${yc.id}?');">
                      <input type="hidden" name="action" value="tuchoi">
                      <input type="hidden" name="id" value="${yc.id}">
                      <input type="hidden" name="loc" value="${loc}">
                      <input type="text" name="phanhoi" maxlength="400" placeholder="Lý do từ chối" required>
                      <button type="submit" class="btn no">Từ chối</button>
                    </form>
                  </div>
                </c:when>
                <c:otherwise>
                  <span class="muted"><fmt:formatDate value="${yc.ngayxuly}" pattern="dd/MM/yyyy HH:mm"/></span>
                  <c:if test="${not empty yc.phanhoi}"><br><span class="muted">Phản hồi: <c:out value="${yc.phanhoi}"/></span></c:if>
                </c:otherwise>
              </c:choose>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty dsYeuCau}">
          <tr><td colspan="11" class="empty">Không có yêu cầu nào.</td></tr>
        </c:if>
      </tbody>
    </table>
  </div>
</div>
</body>
</html>