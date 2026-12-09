<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quản Lý Thiết Kế In Áo - LODI AUTHENTIC STORE</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-xem3d.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<style>
*{margin:0;padding:0;box-sizing:border-box;font-family:'Inter',sans-serif}
body{background:#e7e2d2;color:#1c1b18;min-height:100vh}
.header{height:70px;display:flex;justify-content:space-between;align-items:center;padding:0 35px;background:#141414;border-bottom:2px solid #164a38;position:fixed;top:0;left:0;width:100%;z-index:10}
.header-title{font-family:'Barlow Condensed',serif;font-size:22px;font-weight:700;color:#e6c65a;letter-spacing:2px;text-transform:uppercase}
.nav a{color:#c9a227;text-decoration:none;font-size:13px;font-weight:600;margin-left:22px;text-transform:uppercase}
.nav a:hover{color:#e6c65a}
.wrap{max-width:1200px;margin:0 auto;padding:100px 24px 40px}
h1{font-family:'Barlow Condensed',serif;font-size:28px;margin-bottom:6px}
.sub{color:#6b6657;font-size:14px;margin-bottom:22px}
.alert{padding:12px 16px;border-radius:0;margin-bottom:16px;font-size:14px}
.alert.ok{background:#dff0d8;border:1px solid #9bc78a;color:#2d5a1b}
.alert.err{background:#f8d7da;border:1px solid #e0a1a7;color:#7a1c24}
.card{background:#fffdf5;border:1px solid #d8cfb2;border-radius:0;padding:20px;margin-bottom:22px}
.card h2{font-size:17px;margin-bottom:14px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:14px}
.field label{display:block;font-size:12px;font-weight:600;text-transform:uppercase;color:#6b6657;margin-bottom:5px}
.field input,.field select{width:100%;padding:9px 10px;border:1px solid #cbbf98;border-radius:0;font-size:14px;background:#fff}
.actions{margin-top:16px;display:flex;gap:10px;flex-wrap:wrap}
.btn{padding:9px 18px;border:0;border-radius:0;font-size:13px;font-weight:600;cursor:pointer;text-decoration:none;display:inline-block}
.btn.gold{background:#164a38;color:#fff}
.btn.ghost{background:#efe8cf;color:#1c1b18;border:1px solid #cbbf98}
.btn.red{background:#b3261e;color:#fff}
.btn.small{padding:6px 12px;font-size:12px}
.filter{display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end}
.filter .field{min-width:170px}
.box{background:#fffdf5;border:1px solid #d8cfb2;border-radius:0;overflow-x:auto}
table{width:100%;border-collapse:collapse;font-size:14px}
th{background:#141414;color:#e6c65a;text-align:left;padding:12px 14px;font-size:12px;text-transform:uppercase;letter-spacing:.5px;white-space:nowrap}
td{padding:11px 14px;border-bottom:1px solid #e6dfc8;vertical-align:middle}
tr:last-child td{border-bottom:0}
.so{display:inline-block;min-width:38px;text-align:center;padding:4px 8px;border-radius:0;background:#141414;color:#e6c65a;font-weight:700}
.badge{display:inline-block;padding:4px 10px;border-radius:0;font-size:12px;font-weight:600;white-space:nowrap}
.b-ok{background:#dff0d8;color:#2d5a1b}
.b-no{background:#f8d7da;color:#7a1c24}
.row-act{display:flex;gap:6px;flex-wrap:wrap}
.row-act form{margin:0}
.muted{color:#7d7766;font-size:13px}
.empty{text-align:center;padding:40px;color:#7d7766}
.dem{margin:0 0 10px;color:#6b6657;font-size:14px}
</style>
</head>
<body>
<div class="header">
  <div class="header-title">LODI Authentic Store</div>
  <div class="nav">
    <a href="${pageContext.request.contextPath}/nguoibanservlet">Quản lý sản phẩm</a>
    <a href="${pageContext.request.contextPath}/capnhattrangthaiservlet">Cập nhật trạng thái</a>
    <a href="${pageContext.request.contextPath}/quanlyhoadonservlet">Quản lý hóa đơn</a>
    <a href="${pageContext.request.contextPath}/quanlydoitraservlet">Quản lý đổi trả</a>
  </div>
</div>
<jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="thietkein"/></jsp:include>

<div class="wrap">
  <h1>Quản lý thiết kế in áo theo CLB</h1>
  <div class="sub">Mỗi thiết kế có dạng <b>"CLB in cầu thủ"</b>, ví dụ Real Madrid in MBAPPE số 10, Barcelona in YAMAL số 10: áo của CLB được in tên và số áo của cầu thủ đó. Tên cầu thủ được lưu bằng chữ in hoa giống như in trên áo.</div>

  <c:if test="${not empty tkThongBao}"><div class="alert ok"><c:out value="${tkThongBao}"/></div></c:if>
  <c:if test="${not empty tkLoi}"><div class="alert err"><c:out value="${tkLoi}"/></div></c:if>

  <div class="card">
    <h2><c:choose><c:when test="${not empty dangSua}">Sửa thiết kế #${dangSua.id}</c:when><c:otherwise>Thêm thiết kế mới</c:otherwise></c:choose></h2>
    <form action="${pageContext.request.contextPath}/quanlythietkeservlet" method="POST">
      <input type="hidden" name="action" value="${not empty dangSua ? 'sua' : 'them'}">
      <c:if test="${not empty dangSua}"><input type="hidden" name="id" value="${dangSua.id}"></c:if>
      <div class="grid">
        <div class="field">
          <label>CLB</label>
          <input type="text" name="clb" list="dsClbGoiY" maxlength="100" placeholder="Ví dụ: Arsenal" value="<c:out value='${dangSua.clb}'/>" required>
          <datalist id="dsClbGoiY">
            <c:forEach var="t" items="${dsClb}"><option value="<c:out value='${t}'/>"></option></c:forEach>
          </datalist>
        </div>
        <div class="field">
          <label>Tên cầu thủ in trên áo</label>
          <input type="text" name="tencauthu" maxlength="12" placeholder="Ví dụ: SAKA" value="<c:out value='${dangSua.tencauthu}'/>" required>
        </div>
        <div class="field">
          <label>Số áo (0 - 99)</label>
          <input type="number" name="soao" min="0" max="99" placeholder="7" value="${dangSua.soao}" required>
        </div>
        <div class="field">
          <label>Mùa giải</label>
          <input type="text" name="mua" maxlength="20" placeholder="2026-2027" value="<c:out value='${dangSua.mua}'/>" required>
        </div>
        <div class="field">
          <label>Màu áo</label>
          <input type="color" name="mauao" value="${not empty dangSua.mauAo ? dangSua.mauAo : '#C8102E'}" required>
        </div>
        <div class="field">
          <label>Màu chữ in</label>
          <input type="color" name="mauchu" value="${not empty dangSua.mauChu ? dangSua.mauChu : '#FFFFFF'}" required>
        </div>
        <div class="field">
          <label>Giá in thêm (đ)</label>
          <input type="number" name="giain" min="0" step="1000" placeholder="120000" value="${not empty dangSua ? dangSua.giain : 0}">
        </div>
        <div class="field">
          <label>Trạng thái</label>
          <select name="trangthai">
            <option value="Đang bán" ${empty dangSua or dangSua.trangthai == 'Đang bán' ? 'selected' : ''}>Đang bán</option>
            <option value="Ngừng bán" ${not empty dangSua and dangSua.trangthai == 'Ngừng bán' ? 'selected' : ''}>Ngừng bán</option>
          </select>
        </div>
      </div>
      <div class="actions">
        <button type="submit" class="btn gold"><c:out value="${not empty dangSua ? 'Lưu thay đổi' : 'Thêm thiết kế'}"/></button>
        <c:if test="${not empty dangSua}"><a class="btn ghost" href="${pageContext.request.contextPath}/quanlythietkeservlet">Hủy sửa</a></c:if>
      </div>
    </form>
  </div>

  <div class="card">
    <h2>Tìm kiếm</h2>
    <form action="${pageContext.request.contextPath}/quanlythietkeservlet" method="GET" class="filter">
      <div class="field">
        <label>Từ khóa</label>
        <input type="text" name="q" placeholder="Tên cầu thủ, CLB hoặc số áo" value="<c:out value='${q}'/>">
      </div>
      <div class="field">
        <label>CLB</label>
        <select name="clb">
          <option value="">Tất cả CLB</option>
          <c:forEach var="t" items="${dsClb}"><option value="<c:out value='${t}'/>" ${clb == t ? 'selected' : ''}><c:out value="${t}"/></option></c:forEach>
        </select>
      </div>
      <div class="field">
        <label>Trạng thái</label>
        <select name="tt">
          <option value="">Tất cả</option>
          <option value="Đang bán" ${tt == 'Đang bán' ? 'selected' : ''}>Đang bán</option>
          <option value="Ngừng bán" ${tt == 'Ngừng bán' ? 'selected' : ''}>Ngừng bán</option>
        </select>
      </div>
      <button type="submit" class="btn gold">Tìm</button>
      <a class="btn ghost" href="${pageContext.request.contextPath}/quanlythietkeservlet">Xóa lọc</a>
    </form>
  </div>

  <p class="dem">Có <b>${tongSo}</b> thiết kế.</p>
  <div class="box">
    <table>
      <thead>
        <tr>
          <th>#</th>
          <th>Thiết kế</th>
          <th>Mùa giải</th>
          <th>Số áo</th>
          <th>Màu áo / chữ</th>
          <th>Giá in thêm</th>
          <th>Trạng thái</th>
          <th>Ngày tạo</th>
          <th>Thao tác</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="t" items="${dsThietKe}">
          <tr>
            <td>${t.id}</td>
            <td><b><c:out value="${t.tenThietKe}"/></b>
              <br><button type="button" class="btn3d-mini js-3d" data-clb="<c:out value='${t.clb}'/>" data-name="<c:out value='${t.tencauthu}'/>" data-so="<c:out value='${t.soao}'/>" data-mua="<c:out value='${t.mua}'/>" data-shirt="${t.mauAo}" data-mau="${t.mauChu}">&#128085; Xem 3D</button></td>
            <td><c:out value="${t.mua}"/></td>
            <td><span class="so">${t.soao}</span></td>
            <td><span title="Màu áo ${t.mauAo}" style="display:inline-block;width:22px;height:22px;border-radius:50%;vertical-align:middle;background:${t.mauAo};border:1px solid #777"></span> / <span title="Màu chữ ${t.mauChu}" style="display:inline-block;width:22px;height:22px;border-radius:50%;vertical-align:middle;background:${t.mauChu};border:1px solid #777"></span></td>
            <td><fmt:formatNumber value="${t.giain}" type="number" groupingUsed="true"/>đ</td>
            <td>
              <c:choose>
                <c:when test="${t.dangBan}"><span class="badge b-ok">Đang bán</span></c:when>
                <c:otherwise><span class="badge b-no">Ngừng bán</span></c:otherwise>
              </c:choose>
            </td>
            <td><fmt:formatDate value="${t.ngaytao}" pattern="dd/MM/yyyy"/></td>
            <td>
              <div class="row-act">
                <a class="btn ghost small" href="${pageContext.request.contextPath}/quanlythietkeservlet?edit=${t.id}">Sửa</a>
                <form action="${pageContext.request.contextPath}/quanlythietkeservlet" method="POST">
                  <input type="hidden" name="action" value="doitrangthai">
                  <input type="hidden" name="id" value="${t.id}">
                  <button type="submit" class="btn ghost small"><c:out value="${t.dangBan ? 'Ngừng bán' : 'Mở bán'}"/></button>
                </form>
                <form action="${pageContext.request.contextPath}/quanlythietkeservlet" method="POST" onsubmit="return confirm('Xóa thiết kế #${t.id}?');">
                  <input type="hidden" name="action" value="xoa">
                  <input type="hidden" name="id" value="${t.id}">
                  <button type="submit" class="btn red small">Xóa</button>
                </form>
              </div>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty dsThietKe}">
          <tr><td colspan="9" class="empty">Chưa có thiết kế nào.</td></tr>
        </c:if>
      </tbody>
    </table>
  </div>
</div>
<script src="${pageContext.request.contextPath}/js/lodi-xem3d.js" charset="UTF-8"></script>
</body>
</html>
