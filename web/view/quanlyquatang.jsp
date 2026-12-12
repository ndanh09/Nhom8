<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Quản lý quà tặng kèm - LODI</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-sidebar.css">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
  <style>
    *{box-sizing:border-box}body{margin:0;background:#e7e2d2;color:#1c1b18;font-family:var(--font-body,'Inter',Arial,sans-serif)}
    .top{position:fixed;z-index:1000;inset:0 0 auto;height:70px;background:#141414;border-bottom:2px solid #c9a227;display:flex;align-items:center;justify-content:space-between;padding:0 34px;color:#e6c65a}
    .top strong{font:700 20px var(--font-head,Georgia,serif);letter-spacing:1.5px}.top span{font-size:12px;color:#c9a227}
    .sidebar{position:fixed;z-index:999;top:70px;left:0;bottom:0;width:275px;background:#141414;border-right:2px solid #c9a227;overflow-y:auto;display:flex;flex-direction:column;align-items:center;box-shadow:5px 0 25px #0008}
    .sidebar::-webkit-scrollbar{width:5px}.sidebar::-webkit-scrollbar-thumb{background:#29251a;border-radius:0}
    .sidebar .sidebar-logo{width:100%;display:flex;justify-content:center;align-items:center;padding:22px 15px;border-bottom:2px solid #c9a227;margin-bottom:15px;background:#ffffff03}
    .sidebar .sidebar-logo img{display:block;width:130px;height:auto;max-width:100%;filter:drop-shadow(0 0 10px #c9a22766);transition:transform .3s}
    .sidebar .sidebar-logo img:hover{transform:scale(1.05)}.sidebar ul{list-style:none;width:100%;padding:0 12px;margin:0}
    .sidebar ul li{margin:0 0 4px}.sidebar ul li a{display:flex;align-items:center;min-width:0;padding:12px 16px;border:1px solid transparent;border-radius:0;color:#a3a3a3;text-decoration:none;white-space:nowrap;font-size:13.5px;font-weight:500;line-height:1.35;transition:all .25s}
    .sidebar ul li a .icon{flex:0 0 22px;width:22px;margin:0 14px 0 0;text-align:center;color:#c9a227;font-size:15px}
    .sidebar ul li a span{min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
    .sidebar ul li a:hover{background:#c9a22714;color:#e6c65a;transform:translateX(4px)}
    .sidebar ul li.active a{background:linear-gradient(135deg,#c9a22733,#c9a2270d);color:#fff;border-color:#c9a22780;box-shadow:0 4px 15px #0005}
    .sidebar ul li.active a .icon,.sidebar ul li a:hover .icon{color:#c9a227;text-shadow:0 0 10px #c9a22780}
    .page{width:calc(100% - 275px);margin:70px 0 0 275px;padding:34px clamp(18px,3vw,44px);max-width:none;min-width:0}
    h1{font:700 30px var(--font-head,Georgia,serif);margin:0 0 6px}.sub{color:#716b5e;margin-bottom:22px}
    .stats{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:14px;margin-bottom:20px}.stat,.panel{background:#f7f3e8;border:1px solid #d6c28e;border-radius:0;box-shadow:0 6px 22px #352a1210}
    .stat{padding:16px 20px}.stat span{display:block;color:#746d5e;font-size:12px;text-transform:uppercase;letter-spacing:.6px}.stat b{display:block;margin-top:5px;color:#85651b;font:700 26px var(--font-head,Georgia,serif)}
    .panel{padding:20px;margin-bottom:18px}.panel h2{margin:0 0 16px;font:700 20px var(--font-head,Georgia,serif)}
    .grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:14px}.field{display:flex;flex-direction:column;gap:6px}.field.full{grid-column:1/-1}.field label{font-size:12px;font-weight:700;color:#746d5e;text-transform:uppercase;letter-spacing:.4px}
    .field input,.field textarea{width:100%;border:1px solid #d6c28e;border-radius:0;padding:10px 12px;background:#fffdf7;color:#1c1b18;font:inherit}.field textarea{min-height:76px;resize:vertical}.field input:focus,.field textarea:focus{outline:2px solid #c9a22755;border-color:#a78023}
    .field input[type=checkbox]{width:auto;flex:0 0 auto;margin:0}.field label.check{display:flex;align-items:center;gap:9px;font-size:13px;text-transform:none;letter-spacing:0;color:#1c1b18}.field small{color:#716b5e;font-size:12px}.actions{display:flex;gap:9px;align-items:center;flex-wrap:wrap;margin-top:16px}.btn{display:inline-flex;align-items:center;justify-content:center;gap:7px;padding:9px 14px;border:1px solid #b28c31;border-radius:0;background:#171717;color:#eed992;text-decoration:none;font-weight:700;font-size:13px;cursor:pointer}.btn.gold{background:linear-gradient(135deg,#d4b65e,#a27c21);border:0;color:#17140b}.btn.light{background:#fffdf7;color:#6b5115}.btn.red{background:#fff3ef;color:#a33428;border-color:#dcaaa2}.alert{padding:11px 14px;border-radius:0;margin-bottom:14px}.ok{background:#e9f5e9;color:#27603a;border:1px solid #b9d8ba}.err{background:#fff0ec;color:#9a3327;border:1px solid #e6bdb5}
    .filters{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:14px}.filters input,.filters select{min-height:38px;padding:8px 10px;border:1px solid #d6c28e;border-radius:0;background:#fffdf7;color:#1c1b18}.table-wrap{overflow:auto;border:1px solid #d6c28e;border-radius:0;background:#fffdf7}table{width:100%;border-collapse:collapse;min-width:920px}th{padding:12px 10px;background:#171717;color:#d9bd68;text-align:left;font-size:11px;text-transform:uppercase;letter-spacing:.5px}td{padding:12px 10px;border-bottom:1px solid #e9e0c9;vertical-align:middle;font-size:13px}tr:last-child td{border-bottom:0}.name{font-weight:700}.desc{display:block;max-width:280px;white-space:normal;color:#777064;font-size:12px;margin-top:3px}.pill{display:inline-block;padding:4px 9px;border-radius:0;font-size:11px;font-weight:700}.pill.on{background:#e7f3e8;color:#2e7141}.pill.off{background:#fbe8e5;color:#a23328}.row-actions{display:flex;align-items:center;gap:6px}.row-actions form{margin:0}.empty{text-align:center;color:#777064;padding:28px}
    @media(max-width:850px){.sidebar{display:none}.page{width:100%;margin-left:0;padding:24px 14px}.stats{grid-template-columns:1fr}.grid{grid-template-columns:1fr}.field.full{grid-column:auto}.top{padding:0 16px}.top strong{font-size:16px}}
    /* Thanh đóng/mở form thêm quà (giống trang Quản lý sản phẩm) */
    .form-toggle{display:flex;align-items:center;justify-content:space-between;gap:16px;cursor:pointer;user-select:none}
    .panel .form-toggle h2{margin:0}
    .form-toggle-btn{display:inline-flex;align-items:center;gap:8px;padding:10px 18px;border:1px solid #c9a227;background:#fff;color:#164a38;font-weight:700;font-size:12.5px;letter-spacing:.5px;text-transform:uppercase;white-space:nowrap}
    .form-toggle:hover .form-toggle-btn,.form-toggle:focus-visible .form-toggle-btn{background:#164a38;color:#fff}
    .form-toggle-btn i{transition:transform .2s}.form-toggle.open .form-toggle-btn i{transform:rotate(180deg)}
    #formBody{margin-top:20px;padding-top:20px;border-top:1px solid rgba(201,162,39,.4)}
  </style>
</head>
<body>
  <header class="top"><strong>LODI · QUÀ TẶNG KÈM</strong><span><i class="fa-solid fa-user-tie"></i> <c:out value="${sessionScope.email}"/></span></header>
  <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="quatang"/></jsp:include>
  <main class="page">
    <h1>Quản lý quà tặng kèm</h1><p class="sub">Quản lý danh mục quà, tồn kho và điều kiện đơn hàng áp dụng.</p>
    <c:if test="${not empty qtMsg}"><div class="alert ok"><c:out value="${qtMsg}"/></div></c:if>
    <c:if test="${not empty qtError}"><div class="alert err"><c:out value="${qtError}"/></div></c:if>
    <section class="stats">
      <div class="stat"><span>Quà trong danh sách</span><b>${tongSo}</b></div>
      <div class="stat"><span>Đang mở</span><b>${soDangMo}</b></div>
      <div class="stat"><span>Tổng tồn kho</span><b>${tongTon}</b></div>
    </section>
    <section class="panel" id="form-qua">
      <div class="form-toggle" id="formToggle" role="button" tabindex="0" aria-expanded="false" aria-controls="formBody" data-open="${not empty quaDangSua ? '1' : '0'}">
        <h2><c:choose><c:when test="${not empty quaDangSua}">Chỉnh sửa quà #${quaDangSua.id}</c:when><c:otherwise>Thêm quà tặng</c:otherwise></c:choose></h2>
        <span class="form-toggle-btn"><span id="formToggleText" data-nhan="Thêm quà mới">Thêm quà mới</span> <i class="fa-solid fa-chevron-down"></i></span>
      </div>
      <div id="formBody" style="display:none;">
      <form method="post" action="${pageContext.request.contextPath}/quanlyquatang">
        <input type="hidden" name="action" value="${not empty quaDangSua ? 'update' : 'add'}">
        <c:if test="${not empty quaDangSua}"><input type="hidden" name="id" value="${quaDangSua.id}"></c:if>
        <input type="hidden" name="q" value="<c:out value='${q}'/>">
        <div class="grid">
          <div class="field"><label for="tenqua">Tên quà *</label><input id="tenqua" name="tenqua" maxlength="150" required value="<c:out value='${quaDangSua.tenQua}'/>" placeholder="Ví dụ: Bình nước LODI"></div>
          <div class="field"><label for="soluongton">Số lượng tồn *</label><input id="soluongton" name="soluongton" type="number" min="0" required value="${not empty quaDangSua ? quaDangSua.soLuongTon : 0}"></div>
          <div class="field"><label for="giatri">Giá trị tham khảo (đ)</label><input id="giatri" name="giatri" type="number" min="0" value="${not empty quaDangSua ? quaDangSua.giaTri : 0}"></div>
          <div class="field"><label for="donhangtoithieu">Đơn hàng tối thiểu (đ)</label><input id="donhangtoithieu" name="donhangtoithieu" type="number" min="0" value="${not empty quaDangSua ? quaDangSua.donHangToiThieu : 0}"></div>
          <div class="field"><label for="soluongmuatoithieu">Số lượng áo tối thiểu</label><input id="soluongmuatoithieu" name="soluongmuatoithieu" type="number" min="0" value="${not empty quaDangSua ? quaDangSua.soLuongMuaToiThieu : 3}"><small>Ví dụ nhập 3 để tặng khi khách mua từ 3 sản phẩm áo.</small></div>
          <div class="field"><label for="ngaybatdau">Ngày bắt đầu (không bắt buộc)</label><input id="ngaybatdau" name="ngaybatdau" type="date" value="${quaDangSua.ngayBatDau}"></div>
          <div class="field"><label for="ngayketthuc">Ngày kết thúc (không bắt buộc)</label><input id="ngayketthuc" name="ngayketthuc" type="date" value="${quaDangSua.ngayKetThuc}"></div>
          <div class="field full"><label for="mota">Mô tả</label><textarea id="mota" name="mota" maxlength="500" placeholder="Thông tin, quy cách hoặc ghi chú cho nhân viên"><c:out value="${quaDangSua.moTa}"/></textarea></div>
          <div class="field full"><label class="check"><input type="checkbox" name="trangthai" value="1" ${empty quaDangSua || quaDangSua.trangThai ? 'checked' : ''}> Đang áp dụng</label></div>
        </div>
        <div class="actions"><button class="btn gold" type="submit"><i class="fa-solid fa-floppy-disk"></i> ${not empty quaDangSua ? 'Lưu thay đổi' : 'Thêm quà'}</button>
          <c:if test="${not empty quaDangSua}"><a class="btn light" href="${pageContext.request.contextPath}/quanlyquatang">Hủy sửa</a></c:if>
        </div>
      </form>
      </div>
    </section>
    <section class="panel">
      <h2>Danh sách quà tặng</h2>
      <form class="filters" method="get" action="${pageContext.request.contextPath}/quanlyquatang">
        <input type="search" name="q" value="<c:out value='${q}'/>" placeholder="Tìm tên hoặc mô tả">
        <select name="trangthai"><option value="">Tất cả trạng thái</option><option value="1" ${locTrangThai == '1' ? 'selected' : ''}>Đang áp dụng</option><option value="0" ${locTrangThai == '0' ? 'selected' : ''}>Đang tắt</option></select>
        <button class="btn" type="submit"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
        <a class="btn light" href="${pageContext.request.contextPath}/quanlyquatang">Xóa lọc</a>
      </form>
      <div class="table-wrap"><table>
        <thead><tr><th>Quà tặng</th><th>Tồn kho</th><th>Giá trị</th><th>Điều kiện mua</th><th>Thời gian</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
        <tbody><c:forEach var="qua" items="${dsQuaTang}"><tr>
          <td><span class="name"><c:out value="${qua.tenQua}"/></span><c:if test="${not empty qua.moTa}"><span class="desc"><c:out value="${qua.moTa}"/></span></c:if></td>
          <td><fmt:formatNumber value="${qua.soLuongTon}" groupingUsed="true"/></td>
          <td><fmt:formatNumber value="${qua.giaTri}" groupingUsed="true"/> đ</td>
          <td><c:if test="${qua.soLuongMuaToiThieu > 0}">Từ ${qua.soLuongMuaToiThieu} áo</c:if><c:if test="${qua.soLuongMuaToiThieu > 0 && qua.donHangToiThieu > 0}"><br></c:if><c:if test="${qua.donHangToiThieu > 0}">Đơn từ <fmt:formatNumber value="${qua.donHangToiThieu}" groupingUsed="true"/> đ</c:if><c:if test="${qua.soLuongMuaToiThieu == 0 && qua.donHangToiThieu == 0}">Không yêu cầu</c:if></td>
          <td><c:out value="${empty qua.ngayBatDau ? 'Không giới hạn' : qua.ngayBatDau}"/> – <c:out value="${empty qua.ngayKetThuc ? 'Không giới hạn' : qua.ngayKetThuc}"/></td>
          <td><span class="pill ${qua.trangThai ? 'on' : 'off'}">${qua.trangThai ? 'Đang áp dụng' : 'Đang tắt'}</span></td>
          <td><div class="row-actions"><a class="btn light" href="${pageContext.request.contextPath}/quanlyquatang?edit=${qua.id}">Sửa</a>
            <form method="post" action="${pageContext.request.contextPath}/quanlyquatang"><input type="hidden" name="id" value="${qua.id}"><input type="hidden" name="action" value="toggle"><button class="btn" type="submit">${qua.trangThai ? 'Tắt' : 'Bật'}</button></form>
            <form method="post" action="${pageContext.request.contextPath}/quanlyquatang" onsubmit="return confirm('Xóa quà tặng này?');"><input type="hidden" name="id" value="${qua.id}"><input type="hidden" name="action" value="delete"><button class="btn red" type="submit">Xóa</button></form>
          </div></td>
        </tr></c:forEach><c:if test="${empty dsQuaTang}"><tr><td colspan="7" class="empty">Chưa có quà tặng phù hợp. Hãy thêm quà mới ở biểu mẫu phía trên.</td></tr></c:if></tbody>
      </table></div>
    </section>
  </main>
  <script>
    (function () {
      var toggle = document.getElementById('formToggle'), body = document.getElementById('formBody');
      if (!toggle || !body) return;
      var nhanEl = document.getElementById('formToggleText'), nhan = nhanEl.getAttribute('data-nhan');
      function moForm(mo) {
        body.style.display = mo ? '' : 'none';
        toggle.classList.toggle('open', mo);
        toggle.setAttribute('aria-expanded', mo ? 'true' : 'false');
        nhanEl.textContent = mo ? 'Đóng' : nhan;
      }
      toggle.addEventListener('click', function () { moForm(body.style.display === 'none'); });
      toggle.addEventListener('keydown', function (e) {
        if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); moForm(body.style.display === 'none'); }
      });
      moForm(toggle.getAttribute('data-open') === '1'); // đang sửa quà thì mở sẵn, còn lại thu gọn
    })();
  </script>
</body>
</html>
