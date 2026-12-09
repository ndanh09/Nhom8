<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Thông tin khách hàng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<style>
  .field .pm{display:flex;gap:12px;align-items:flex-start;border:1px solid var(--line);border-radius:8px;padding:11px 14px;margin-bottom:8px;cursor:pointer;font-weight:normal;background:#fff}
  .field .pm input{width:auto;padding:0;margin-top:3px;accent-color:var(--gold-dark);flex:0 0 auto}
  .field .pm b{display:block;font-size:14.5px}
  .field .pm em{display:block;font-style:normal;font-size:12.5px;color:var(--muted);margin-top:2px}
  .field .pm:has(input:checked){border-color:var(--gold);background:#faf6e8}
  /* ẢNH SẢN PHẨM TRONG DANH SÁCH THANH TOÁN */
  .sp-row{display:flex;align-items:center;gap:14px;border:1px solid var(--line);border-radius:8px;padding:10px 12px;margin-bottom:8px;background:#fff}
  .sp-anh{width:72px;height:72px;object-fit:cover;border-radius:6px;border:1px solid var(--line);background:#f5f1e6;flex:0 0 auto}
  .sp-info{flex:1;min-width:0;display:flex;flex-direction:column;gap:3px}
  .sp-info b{font-size:14.5px}
  .sp-info small{font-size:12.5px;color:var(--muted)}
  .sp-gia{font-weight:700;color:#71520c;white-space:nowrap}
  /* MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh) */
  .vc-row{display:flex;gap:8px;align-items:center}
  .vc-row input{flex:1;width:auto;text-transform:uppercase;letter-spacing:1px}
  .vc-msg{font-size:13px;margin-top:6px;line-height:1.45}
  .vc-msg.ok{color:#2f7d4a}.vc-msg.err{color:#b3261e}
  .vc-chips{display:flex;flex-wrap:wrap;gap:8px;margin-top:10px}
  .vc-chip{display:flex;flex-direction:column;align-items:flex-start;gap:2px;text-align:left;border:1px dashed #c9a24b;background:#faf6e8;border-radius:8px;padding:8px 12px;cursor:pointer;font-family:inherit;color:inherit}
  .vc-chip b{font-size:13.5px;letter-spacing:1px;color:#71520c}
  .vc-chip span{font-size:12.5px}
  .vc-chip em{font-style:normal;font-size:11.5px;color:var(--muted)}
  .vc-chip:hover,.vc-chip.on{border-style:solid;background:#f5ecc9}
</style>
</head>
<body>
<%-- MUA NGAY ÁO THIẾT KẾ: khách không đi qua giỏ hàng nên không hiện menu (tránh sáng mục "Giỏ hàng"), chỉ có thanh logo + "Thanh toán". --%>
<c:set var="muaNgay" value="${not empty sessionScope.muaNgayGio and fn:length(sessionScope.listCart) == 1 and sessionScope.listCart[0].magiohang == sessionScope.muaNgayGio}"/>
<c:choose>
<c:when test="${muaNgay}">
<div style="background:#0d0d0e;border-bottom:2px solid #c9a24b;padding:12px 0;">
  <div style="max-width:1100px;margin:0 auto;padding:0 20px;display:flex;align-items:center;justify-content:space-between;">
    <a href="${pageContext.request.contextPath}/view/trangchu.jsp" style="display:flex;align-items:center;gap:10px;text-decoration:none;color:#ead594;font-weight:700;letter-spacing:2px;">
      <img src="${pageContext.request.contextPath}/image/logo.png" alt="LODI" style="height:40px" onerror="this.style.display='none'">LODI
    </a>
    <span style="color:#ead594;letter-spacing:2px;text-transform:uppercase;font-size:13px;">Thanh toán</span>
  </div>
</div>
</c:when>
<c:otherwise>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="giohang"/></jsp:include>
</c:otherwise>
</c:choose>
<main class="container"><div class="form-box wide"><h2>Thông tin khách hàng</h2>
<p class="form-intro">Điền thông tin nhận hàng để hoàn tất đơn hàng của bạn.</p>
<c:if test="${not empty quaTangDuocNhan}"><div style="margin:0 0 16px;padding:12px 15px;border:1px solid #d6c28e;border-radius:9px;background:#fff9e8;color:#71520c"><i class="fa-solid fa-gift"></i> Bạn sẽ nhận quà tặng kèm: <b><c:out value="${quaTangDuocNhan.tenQua}"/></b><c:if test="${not empty quaTangDuocNhan.moTa}"><br><c:out value="${quaTangDuocNhan.moTa}"/></c:if></div></c:if>
<% if(request.getParameter("error")!=null){ %>
<div class="alert error" style="display:flex"><span class="ico">!</span><div>Mã sản phẩm không tồn tại trong hệ thống.</div></div>
<% } %>
<c:if test="${not empty sessionScope.error}">
<div class="alert error" style="display:flex"><span class="ico">!</span><div>${sessionScope.error}</div></div>
<% session.removeAttribute("error"); %>
</c:if>
<form id="formDatHang" action="${pageContext.request.contextPath}/donhangservlet" method="post" onsubmit="return khoaNutDatHang(this);">
  <div class="field"><label>Họ và tên</label><input type="text" name="hoten" placeholder="Nhập họ và tên của bạn" value="${thongTinKH.hoten}" required></div>
  <div class="field"><label>Sản phẩm trong giỏ hàng</label>
    <c:forEach var="item" items="${sessionScope.listCart}">
      <div class="sp-row">
        <img class="sp-anh" src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty item.hinhanh ? item.hinhanh : 'default-prod.png')}" alt="<c:out value='${item.tensanpham}'/>" loading="lazy" onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/image/logo.png'">
        <div class="sp-info">
          <b><c:choose><c:when test="${not empty item.tensanpham}"><c:out value="${item.tensanpham}"/></c:when><c:otherwise><c:out value="${item.masanpham}"/></c:otherwise></c:choose></b>
          <small>Mã: <c:out value="${item.maSanPhamGoc}"/> &middot; Size: <c:out value="${item.kichco}"/></small>
          <small>SL: ${item.soluong} &times; <fmt:formatNumber value="${item.giaban}" type="number" groupingUsed="true"/>đ</small>
        </div>
        <div class="sp-gia"><fmt:formatNumber value="${item.giaban * item.soluong}" type="number" groupingUsed="true"/>đ</div>
      </div>
    </c:forEach>
    <%-- Mã sản phẩm vẫn được gửi lên cho DonHangServlet (input ẩn) --%>
    <c:forEach var="maSP" items="${listMaSP}">
      <input type="hidden" name="masanpham" value="${maSP}">
    </c:forEach>
  </div>
  <div class="field"><label>Số điện thoại</label><input type="text" name="sodienthoai" placeholder="Nhập số điện thoại liên hệ" value="${thongTinKH.sodienthoai}" required></div>
  <div class="field"><label>Email</label><input type="email" name="email" placeholder="Nhập địa chỉ email nhận hóa đơn" value="${sessionScope.email}"></div>
  <%-- ĐỊA CHỈ NHẬN HÀNG theo danh mục Giao Hàng Nhanh (GHN): chọn tỉnh > quận > phường thì phí ship hiện ngay.
       "tinhthanh" là input ẩn giữ TÊN tỉnh (vẫn lưu vào cột donhang.tinhthanh như trước); ghn_quan / ghn_phuong là mã gửi lên để
       DonHangServlet tính lại phí với GHN. Nếu không tải được GHN thì tự quay về danh sách tỉnh + bảng giá cố định. --%>
  <div class="field" id="nhomDiaChiGhn"><label>Tỉnh/Thành phố nhận hàng</label>
    <select id="ghnTinh" required><option value="">Đang tải danh sách tỉnh...</option></select>
    <label style="margin-top:8px">Quận/Huyện</label>
    <select id="ghnQuan" disabled required><option value="">-- Chọn Quận/Huyện --</option></select>
    <label style="margin-top:8px">Phường/Xã</label>
    <select id="ghnPhuong" disabled required><option value="">-- Chọn Phường/Xã --</option></select>
    <input type="hidden" name="tinhthanh" id="tinhthanhAn">
    <input type="hidden" name="ghn_quan" id="ghnQuanAn">
    <input type="hidden" name="ghn_phuong" id="ghnPhuongAn">
    <input type="hidden" name="ghn_tenquan" id="ghnTenQuanAn">
    <input type="hidden" name="ghn_tenphuong" id="ghnTenPhuongAn">
    <div id="ghnLoi" class="vc-msg err" role="alert" style="display:none"></div>
  </div>
  <div class="field" id="nhomTinhCu" style="display:none"><label>Tỉnh/Thành phố nhận hàng</label><select id="tinhCuSelect">
      <option value="">-- Chọn Tỉnh/Thành phố --</option>
      <%@ include file="_tinhthanh_options.jspf" %>
    </select>
    <div id="ghnLoiCu" class="vc-msg err" role="alert" style="display:none"></div></div>
  <%-- Phương thức vận chuyển: bắt buộc (DonHangServlet tính phí theo tỉnh/thành + phương thức, không tin số tiền từ trình duyệt). --%>
  <div class="field"><label>Phương thức vận chuyển</label>
    <label class="pm"><input type="radio" name="phuongthucvanchuyen" value="STANDARD" checked><span><b>Giao hàng tiêu chuẩn</b><em id="phiTieuChuan">Chọn tỉnh/thành để xem phí vận chuyển</em></span></label>
    <label class="pm"><input type="radio" name="phuongthucvanchuyen" value="EXPRESS"><span><b>Giao hàng nhanh</b><em id="phiNhanh">Chọn tỉnh/thành để xem phí vận chuyển</em></span></label>
  </div>
  <%-- MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh): ô này luôn được gửi cùng form; server kiểm tra lại mã khi đặt hàng. Nút "Áp dụng" chỉ xem trước số tiền giảm (không trừ lượt). --%>
  <c:if test="${choPhepMaVanChuyen}">
  <div class="field" id="nhomMaVanChuyen">
    <label>Mã giảm giá vận chuyển <span style="font-weight:400;color:var(--muted)">(không bắt buộc)</span></label>
    <div class="vc-row">
      <input type="text" id="maVanChuyenInput" name="magiamgiavc" maxlength="30" autocomplete="off" placeholder="Nhập mã giảm phí vận chuyển">
      <button type="button" class="btn ghost mini" id="btnApMaVC">Áp dụng</button>
      <button type="button" class="btn ghost mini" id="btnBoMaVC" style="display:none">Bỏ mã</button>
    </div>
    <div id="vcThongBao" class="vc-msg" role="status" aria-live="polite"></div>
    <c:if test="${not empty dsMaVanChuyen}">
      <div class="vc-chips">
        <c:forEach var="mv" items="${dsMaVanChuyen}">
          <button type="button" class="vc-chip" data-ma="<c:out value='${mv.ma}'/>" title="<c:out value='${mv.tenphieu}'/>">
            <b><c:out value="${mv.ma}"/></b>
            <span><c:out value="${mv.moTaUuDai}"/></span>
            <em><c:out value="${mv.dieuKienText}"/> &middot; <c:out value="${mv.tenApDung}"/> &middot; HSD ${mv.ngayKetThucText}</em>
          </button>
        </c:forEach>
      </div>
    </c:if>
  </div>
  </c:if>
  <div class="field"><label>Địa chỉ nhận hàng</label><textarea name="diachi" placeholder="Nhập số nhà, tên đường, phường/xã, quận/huyện..." required>${thongTinKH.diachi}</textarea></div>
  <div class="field"><label>Ghi chú đơn hàng</label><textarea name="ghichu" placeholder="Ví dụ: Giao giờ hành chính, đóng gói cẩn thận..."></textarea></div>
  <div class="field"><label>Phương thức thanh toán</label>
    <label class="pm"><input type="radio" name="phuongthuc" value="COD" checked><span><b>Thanh toán khi nhận hàng (COD)</b><em>Trả tiền mặt cho nhân viên giao hàng</em></span></label>
    <c:forEach var="nh" items="${dsNganHang}">
      <label class="pm"><input type="radio" name="phuongthuc" value="${nh.maphuongthuc}"><span><b>Chuyển khoản ${nh.tenphuongthuc}</b><em>Quét mã QR ngay sau khi đặt hàng &middot; <c:out value="${nh.tenchutk}"/> - <c:out value="${nh.sotaikhoan}"/></em></span></label>
    </c:forEach>
    <c:if test="${empty dsNganHang}">
      <p style="font-size:12.5px;color:var(--muted);margin:4px 0 0;">Thanh toán chuyển khoản qua QR hiện chưa khả dụng, bạn vui lòng chọn thanh toán khi nhận hàng.</p>
    </c:if>
  </div>
  <%-- Hình thức chuyển khoản: toàn bộ hoặc đặt cọc. Chỉ hiện khi khách chọn một ngân hàng (COD thì không cần). --%>
  <c:if test="${not empty dsNganHang}">
    <div class="field" id="nhomHinhThuc" style="display:none">
      <label>Hình thức chuyển khoản</label>
      <label class="pm"><input type="radio" name="hinhthuc" value="TOANBO" checked><span><b>Thanh toán toàn bộ</b><em>Chuyển 100% giá trị đơn hàng ngay sau khi đặt (<fmt:formatNumber value="${tongTien}" type="number" groupingUsed="true"/>đ)</em></span></label>
      <c:if test="${choPhepDatCoc}">
        <label class="pm"><input type="radio" name="hinhthuc" value="DATCOC"><span><b>Đặt cọc ${tiLeCoc}%</b><em>Chuyển trước khoảng <fmt:formatNumber value="${tienCocDuKien}" type="number" groupingUsed="true"/>đ, phần còn lại trả khi nhận hàng. Số tiền cọc chính xác tính theo tổng thanh toán cuối cùng (gồm phí vận chuyển, sau khi dùng điểm thưởng).</em></span></label>
      </c:if>
    </div>
  </c:if>
  <c:if test="${diemToiDa > 0}">
    <div class="field">
      <label><input type="checkbox" name="dungdiem" value="1"> Dùng <b>${diemToiDa}</b> điểm thưởng, giảm <b><fmt:formatNumber value="${tienGiamToiDa}" type="number" groupingUsed="true"/>đ</b> (bạn đang có <fmt:formatNumber value="${soDuDiem}" type="number" groupingUsed="true"/> điểm)</label>
    </div>
  </c:if>
  <div class="summary" style="box-shadow:none;border:1px solid var(--line);margin:6px 0 14px;padding:14px 18px">
    <div class="row" style="border:0;padding:0 0 8px"><span>Tạm tính</span><span><fmt:formatNumber value="${tongTien}" type="number" groupingUsed="true"/>đ</span></div>
    <div class="row" style="border:0;padding:0 0 8px"><span>Phí vận chuyển</span><span id="phiVanChuyenHienThi">Chọn tỉnh/thành</span></div>
    <div class="row" id="rowGiamVC" style="border:0;padding:0 0 8px;display:none"><span>Giảm phí vận chuyển <b id="tenMaVC"></b></span><span id="tienGiamVC" style="color:#2f7d4a;font-weight:700">-0đ</span></div>
    <div class="row total" style="border:0;padding:0"><span>Tổng thanh toán</span><span id="tongThanhToanHienThi"><fmt:formatNumber value="${tongTien}" type="number" groupingUsed="true"/>đ</span></div>
  </div>
  <button type="submit" class="btn">Xác nhận đặt hàng ngay</button>
  <p class="note"><c:choose><c:when test="${muaNgay}"><a href="${pageContext.request.contextPath}/thietkemauao">&larr; Quay lại thiết kế màu áo</a></c:when><c:otherwise><a href="${pageContext.request.contextPath}/giohangservlet">&larr; Quay lại giỏ hàng</a></c:otherwise></c:choose></p>
</form></div></main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>

<script>
  // Chỉ hiện "Hình thức chuyển khoản" khi khách chọn chuyển khoản ngân hàng; chọn COD thì ẩn và không gửi lên.
  (function () {
    var nhom = document.getElementById('nhomHinhThuc');
    if (!nhom) { return; }
    function capNhat() {
      var chon = document.querySelector('input[name=phuongthuc]:checked');
      var chuyenKhoan = !!chon && chon.value !== 'COD';
      nhom.style.display = chuyenKhoan ? '' : 'none';
      nhom.querySelectorAll('input').forEach(function (i) { i.disabled = !chuyenKhoan; });
    }
    document.querySelectorAll('input[name=phuongthuc]').forEach(function (r) { r.addEventListener('change', capNhat); });
    window.addEventListener('pageshow', capNhat);
    capNhat();
  })();

  // PHÍ VẬN CHUYỂN THEO ĐỊA CHỈ (API Giao Hàng Nhanh) + MÃ GIẢM GIÁ VẬN CHUYỂN (Lương Đức Anh).
  // Chỉ để HIỂN THỊ; số tiền thật do server (DonHangServlet) tính lại. Token GHN nằm ở server, trình duyệt gọi /ghn-diachi.
  // Nếu GHN không dùng được (chưa cấu hình token, mất mạng...) thì tự quay về chọn tỉnh + bảng giá cố định.
  (function () {
    var PHI_CO_BAN = {<c:forEach var="e" items="${shippingBaseFees}" varStatus="s">"<c:out value='${e.key}'/>": <fmt:formatNumber value="${e.value}" pattern="0" groupingUsed="false"/>${s.last ? '' : ','}</c:forEach>};
    var HE_SO_NHANH = 1.5;                 // cùng hệ số EXPRESS_MULTIPLIER trong ShippingFeeCalculator
    var TAM_TINH = ${tongTien};
    var CTX = '${pageContext.request.contextPath}';

    var nhomGhn = document.getElementById('nhomDiaChiGhn'), nhomCu = document.getElementById('nhomTinhCu');
    var selTinh = document.getElementById('ghnTinh'), selQuan = document.getElementById('ghnQuan'), selPhuong = document.getElementById('ghnPhuong');
    var selCu = document.getElementById('tinhCuSelect');
    var anTinh = document.getElementById('tinhthanhAn'), anQuan = document.getElementById('ghnQuanAn'), anPhuong = document.getElementById('ghnPhuongAn');
    var anTenQuan = document.getElementById('ghnTenQuanAn'), anTenPhuong = document.getElementById('ghnTenPhuongAn');
    var elLoi = document.getElementById('ghnLoi');
    var elStd = document.getElementById('phiTieuChuan'), elExp = document.getElementById('phiNhanh');
    var elPhi = document.getElementById('phiVanChuyenHienThi'), elTong = document.getElementById('tongThanhToanHienThi');
    var elGiamRow = document.getElementById('rowGiamVC'), elGiamTien = document.getElementById('tienGiamVC'), elGiamTen = document.getElementById('tenMaVC');
    var inMa = document.getElementById('maVanChuyenInput'), btnAp = document.getElementById('btnApMaVC'), btnBo = document.getElementById('btnBoMaVC');
    var elMsg = document.getElementById('vcThongBao');
    if (!selTinh || !selQuan || !selPhuong || !elStd || !elExp || !elPhi || !elTong) { return; }

    var giamVC = 0, tenMa = '', dem = 0, demPhi = 0;
    var cheDoCu = false;   // true = GHN không dùng được, dùng bảng giá cố định theo tỉnh
    var phiGhn = null;     // {tieuchuan, nhanh} của quận/phường đang chọn

    function vnd(n) { return Math.round(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ',') + 'đ'; }
    function phuongThucChon() {
      var chon = document.querySelector('input[name=phuongthucvanchuyen]:checked');
      return chon ? chon.value : 'STANDARD';
    }
    function hienLoi(msg) { if (elLoi) { elLoi.textContent = msg || ''; elLoi.style.display = msg ? '' : 'none'; } }
    function hienGiam(n) {
      if (!elGiamRow) { return; }
      elGiamRow.style.display = n > 0 ? '' : 'none';
      if (n > 0) { elGiamTien.textContent = '-' + vnd(n); elGiamTen.textContent = tenMa ? '(' + tenMa + ')' : ''; }
    }
    function chuaChonDiaChi() {
      elStd.textContent = elExp.textContent = cheDoCu ? 'Chọn tỉnh/thành để xem phí vận chuyển' : 'Chọn đầy đủ tỉnh, quận, phường để xem phí vận chuyển';
      elPhi.textContent = cheDoCu ? 'Chọn tỉnh/thành' : 'Chọn địa chỉ';
    }
    // Phí đang áp dụng cho địa chỉ đã chọn; null nếu chưa chọn đủ
    function layGiaTriPhi() {
      if (cheDoCu) {
        var co = PHI_CO_BAN[selCu.value];
        return co === undefined ? null : { tieuchuan: co, nhanh: co * HE_SO_NHANH };
      }
      return phiGhn;
    }
    function capNhat() {
      var g = layGiaTriPhi();
      if (g === null) {
        chuaChonDiaChi();
        hienGiam(0);
        elTong.textContent = vnd(TAM_TINH);
        return;
      }
      var std = g.tieuchuan, nhanh = g.nhanh;
      elStd.textContent = std === 0 ? 'Miễn phí vận chuyển' : 'Phí vận chuyển ' + vnd(std);
      elExp.textContent = 'Phí vận chuyển ' + vnd(nhanh);
      var phi = phuongThucChon() === 'EXPRESS' ? nhanh : std;
      var giam = Math.min(giamVC, phi);
      elPhi.textContent = phi === 0 ? 'Miễn phí' : vnd(phi);
      hienGiam(giam);
      elTong.textContent = vnd(TAM_TINH + phi - giam);
    }

    // ---- Gọi API GHN qua servlet /ghn-diachi ----
    function goiGhn(query) {
      return fetch(CTX + '/ghn-diachi?' + query, { credentials: 'same-origin', headers: { 'Accept': 'application/json' } })
        .then(function (r) { return r.text(); })
        .then(function (t) {
          var j;
          try { j = JSON.parse(t); } catch (e) { throw new Error('Phản hồi không hợp lệ (có thể hết phiên đăng nhập).'); }
          if (j.loi) { throw new Error(j.loi); }
          if (j.code !== undefined && j.code !== 200) { throw new Error(j.message || ('GHN báo lỗi mã ' + j.code)); }
          return j;
        });
    }
    function layDs(j) { return Array.isArray(j.data) ? j.data.slice() : []; }
    function nap(select, ds, layGiaTri, layTen, macDinh) {
      ds.sort(function (a, b) { return String(layTen(a)).localeCompare(String(layTen(b)), 'vi'); });
      select.innerHTML = '<option value="">' + macDinh + '</option>';
      ds.forEach(function (x) {
        var o = document.createElement('option');
        o.value = layGiaTri(x); o.textContent = layTen(x);
        select.appendChild(o);
      });
      select.disabled = false;
    }

    // ---- Mã giảm giá vận chuyển ----
    function datGiam(n, ten) { giamVC = n; tenMa = n > 0 ? (ten || '') : ''; capNhat(); if (btnBo) { btnBo.style.display = n > 0 ? '' : 'none'; } }
    function hienMsg(text, ok) { if (elMsg) { elMsg.textContent = text || ''; elMsg.className = 'vc-msg' + (text ? (ok ? ' ok' : ' err') : ''); } }
    // tuDong = true: kiểm tra lại sau khi khách đổi địa chỉ / phương thức -> mã hết phù hợp thì gỡ mã khỏi ô (kèm lý do) để khỏi bị từ chối lúc đặt hàng.
    function kiemTraMa(tuDong) {
      if (!inMa) { return; }
      var ma = inMa.value.trim();
      if (!ma) { datGiam(0); hienMsg('', true); return; }
      if (layGiaTriPhi() === null) { datGiam(0); hienMsg('Vui lòng chọn địa chỉ nhận hàng trước khi áp mã.', false); return; }
      var seq = ++dem;
      var url = CTX + '/magiamgiavanchuyenservlet?ma=' + encodeURIComponent(ma) + '&phuongthuc=' + encodeURIComponent(phuongThucChon())
        + (cheDoCu ? '&tinhthanh=' + encodeURIComponent(anTinh.value) : '&quan=' + encodeURIComponent(anQuan.value) + '&phuong=' + encodeURIComponent(anPhuong.value));
      fetch(url, { credentials: 'same-origin', headers: { 'Accept': 'application/json' } })
        .then(function (r) { return r.json(); })
        .then(function (d) {
          if (seq !== dem) { return; }                       // đã có yêu cầu mới hơn
          if (d.ok) {
            inMa.value = d.ma;
            datGiam(d.giam, d.ma);
            hienMsg(d.thongbao + ' Phí vận chuyển còn ' + vnd(d.phiSau) + '.', true);
            markChip(d.ma);
          } else {
            datGiam(0);
            hienMsg(d.thongbao, false);
            markChip('');
            if (tuDong) { inMa.value = ''; }
          }
        })
        .catch(function () { if (seq === dem) { datGiam(0); hienMsg('Không kiểm tra được mã lúc này, vui lòng thử lại.', false); } });
    }
    function markChip(ma) {
      document.querySelectorAll('.vc-chip').forEach(function (c) { c.classList.toggle('on', !!ma && c.getAttribute('data-ma').toLowerCase() === ma.toLowerCase()); });
    }

    // ---- Lấy phí GHN cho quận/phường đang chọn (bỏ qua kết quả cũ nếu khách đổi địa chỉ nhanh) ----
    function layPhiGhn() {
      var seq = ++demPhi;
      phiGhn = null; giamVC = 0; hienLoi(''); chuaChonDiaChi(); capNhat();
      if (!anQuan.value || !anPhuong.value) { return; }
      elPhi.textContent = 'Đang tính...';
      goiGhn('api=phi&quan=' + encodeURIComponent(anQuan.value) + '&phuong=' + encodeURIComponent(anPhuong.value))
        .then(function (j) {
          if (seq !== demPhi) { return; }
          if (!j.ok) { throw new Error(j.loi || 'GHN không tính được phí'); }
          phiGhn = { tieuchuan: j.tieuchuan, nhanh: j.nhanh };
          capNhat(); kiemTraMa(true);
        })
        .catch(function (e) { if (seq === demPhi) { phiGhn = null; chuaChonDiaChi(); hienLoi('Không tính được phí ship cho địa chỉ này: ' + e.message); capNhat(); } });
    }
    function chonTinh() {
      var o = selTinh.options[selTinh.selectedIndex];
      anTinh.value = selTinh.value ? o.textContent : '';
      anQuan.value = anPhuong.value = anTenQuan.value = anTenPhuong.value = '';
      selQuan.innerHTML = '<option value="">-- Chọn Quận/Huyện --</option>'; selQuan.disabled = true;
      selPhuong.innerHTML = '<option value="">-- Chọn Phường/Xã --</option>'; selPhuong.disabled = true;
      layPhiGhn();
      if (!selTinh.value) { return; }
      goiGhn('api=quan&id=' + encodeURIComponent(selTinh.value)).then(function (j) {
        nap(selQuan, layDs(j), function (x) { return x.DistrictID; }, function (x) { return x.DistrictName; }, '-- Chọn Quận/Huyện --');
      }).catch(function (e) { hienLoi('Không tải được danh sách quận/huyện: ' + e.message); });
    }
    function chonQuan() {
      var o = selQuan.options[selQuan.selectedIndex];
      anQuan.value = selQuan.value; anTenQuan.value = selQuan.value ? o.textContent : '';
      anPhuong.value = anTenPhuong.value = '';
      selPhuong.innerHTML = '<option value="">-- Chọn Phường/Xã --</option>'; selPhuong.disabled = true;
      layPhiGhn();
      if (!selQuan.value) { return; }
      goiGhn('api=phuong&id=' + encodeURIComponent(selQuan.value)).then(function (j) {
        nap(selPhuong, layDs(j), function (x) { return x.WardCode; }, function (x) { return x.WardName; }, '-- Chọn Phường/Xã --');
      }).catch(function (e) { hienLoi('Không tải được danh sách phường/xã: ' + e.message); });
    }
    function chonPhuong() {
      var o = selPhuong.options[selPhuong.selectedIndex];
      anPhuong.value = selPhuong.value; anTenPhuong.value = selPhuong.value ? o.textContent : '';
      layPhiGhn();
    }
    selTinh.addEventListener('change', chonTinh);
    selQuan.addEventListener('change', chonQuan);
    selPhuong.addEventListener('change', chonPhuong);

    // GHN không dùng được (chưa cấu hình token, sai token, mất mạng...) -> dùng lại chọn tỉnh + bảng giá cố định để khách vẫn đặt được hàng
    function chuyenCheDoCu(lyDo) {
      cheDoCu = true;
      nhomGhn.style.display = 'none';
      [selTinh, selQuan, selPhuong].forEach(function (x) { x.required = false; x.disabled = true; });
      anQuan.value = anPhuong.value = anTenQuan.value = anTenPhuong.value = '';
      anQuan.disabled = anPhuong.disabled = anTenQuan.disabled = anTenPhuong.disabled = true;
      nhomCu.style.display = '';
      selCu.name = 'tinhthanh'; selCu.required = true; anTinh.disabled = true;
      selCu.addEventListener('change', function () { anTinh.value = selCu.value; giamVC = 0; capNhat(); kiemTraMa(true); });
      var eCu = document.getElementById('ghnLoiCu');
      if (eCu) { eCu.textContent = 'Chưa kết nối được GHN (đang dùng bảng giá cố định). Lý do: ' + (lyDo || 'không rõ'); eCu.style.display = ''; }
      chuaChonDiaChi(); capNhat();
    }
    goiGhn('api=tinh').then(function (j) {
      nap(selTinh, layDs(j), function (x) { return x.ProvinceID; }, function (x) { return x.ProvinceName; }, '-- Chọn Tỉnh/Thành phố --');
    }).catch(function (e) { chuyenCheDoCu((e && e.message) ? e.message : String(e)); });

    document.querySelectorAll('input[name=phuongthucvanchuyen]').forEach(function (r) { r.addEventListener('change', function () { giamVC = 0; capNhat(); kiemTraMa(true); }); });
    if (inMa) {
      if (btnAp) { btnAp.addEventListener('click', function () { kiemTraMa(false); }); }
      if (btnBo) { btnBo.addEventListener('click', function () { inMa.value = ''; datGiam(0); hienMsg('', true); markChip(''); }); }
      // Enter trong ô mã chỉ để ÁP MÃ, không được gửi cả form (tránh vô tình đặt hàng)
      inMa.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); kiemTraMa(false); } });
      // sửa mã sau khi đã áp -> bỏ giảm cũ, chờ khách bấm Áp dụng lại
      inMa.addEventListener('input', function () { dem++; if (giamVC > 0) { datGiam(0); } hienMsg('', true); markChip(''); });
      document.querySelectorAll('.vc-chip').forEach(function (c) {
        c.addEventListener('click', function () { inMa.value = c.getAttribute('data-ma'); kiemTraMa(false); });
      });
    }
    window.addEventListener('pageshow', function () { capNhat(); kiemTraMa(true); });
    capNhat();
  })();

  // Chống bấm đúp "Xác nhận đặt hàng" (trước đây bấm 2 lần có thể tạo 2 đơn).
  function khoaNutDatHang(form) {
    var btn = form.querySelector('button[type=submit]');
    if (btn) {
      if (btn.disabled) { return false; }
      btn.disabled = true;
      btn.textContent = 'Đang xử lý...';
    }
    return true;
  }
  // Quay lại bằng nút Back thì mở khóa lại nút.
  window.addEventListener('pageshow', function () {
    var btn = document.querySelector('#formDatHang button[type=submit]');
    if (btn) { btn.disabled = false; btn.textContent = 'Xác nhận đặt hàng ngay'; }
  });
</script>
</body>
</html>
