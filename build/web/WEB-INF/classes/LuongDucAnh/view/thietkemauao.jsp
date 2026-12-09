<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%-- LUỒNG KHÁCH HÀNG: THIẾT KẾ MÀU SẮC ÁO. Dữ liệu do ThietKeMauAoServlet (/thietkemauao) nạp:
     dsCuaToi, tkSua (khi sửa), kieuHoaTiet, viTriLogo, coLogo, daDangNhap, csrfToken, tkmThongBao, tkmLoi, toiDaThietKe,
     và cho phần MUA: aoNen (các size áo nền: kichco, gia, ton), phiThietKe, phiLogo, soLuongToiDa --%>
<c:set var="cp" value="${pageContext.request.contextPath}"/>
<c:set var="logoCu" value=""/>
<c:if test="${not empty tkSua and tkSua.coLogo}"><c:set var="logoCu" value="${cp}/image/${tkSua.logo}"/></c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Thiết kế màu áo - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${cp}/image/favicon.png">
<link rel="stylesheet" href="${cp}/css/fonts.css">
<link rel="stylesheet" href="${cp}/css/lodi.css">
<link rel="stylesheet" href="${cp}/css/lodi-extra.css">
<link rel="stylesheet" href="${cp}/css/lodi-chatbot.css">
<link rel="stylesheet" href="${cp}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${cp}/css/lodi-thietkemau.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="thietkemau"/></jsp:include>
<main class="container">
  <h2 class="section-title">Thiết kế màu áo<small>TỰ CHỌN MÀU TỪNG BỘ PHẬN</small></h2>
  <p class="tkm-intro">Chọn màu cho <b>thân, tay, cổ, bo tay, viền, họa tiết</b>, nhập <b>mã HEX</b> nếu bạn muốn đúng màu chính xác và thêm <b>logo</b> của riêng mình. Bấm trực tiếp vào áo để chọn bộ phận cần đổi màu. Lưu thiết kế xong, chờ cửa hàng <b>duyệt</b> rồi bấm <b>Mua ngay</b> ở mục <b>Thiết kế của tôi</b> để chọn size, số lượng và thanh toán luôn.</p>

  <c:if test="${not empty tkmThongBao}"><div class="tkm-flash ok"><c:out value="${tkmThongBao}"/></div></c:if>
  <c:if test="${not empty tkmLoi}"><div class="tkm-flash err"><c:out value="${tkmLoi}"/></div></c:if>

  <form id="tkmForm" method="post" action="${cp}/thietkemauao" enctype="multipart/form-data" data-logo-cu="${fn:escapeXml(logoCu)}"
        <c:if test="${!daDangNhap}">onsubmit="return false;"</c:if>>
    <input type="hidden" name="action" value="luu">
    <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">
    <input type="hidden" name="mathietke" value="${not empty tkSua ? tkSua.mathietke : 0}">

    <div class="tkm-wrap">
      <%-- ============ XEM TRƯỚC ============ --%>
      <div class="tkm-preview">
        <div class="tkm-stage" id="tkmSvg"></div>
        <div class="tkm-hint">Đang chọn: <b id="tkmDangChon">Thân áo</b> - bấm vào áo hoặc bảng màu để đổi</div>
        <div class="tkm-3d-row"><button type="button" class="tkm-btn gold js-3d-mau-form">&#128085; Xem áo 3D theo màu thiết kế</button></div>
        <div class="tkm-themes" id="tkmBoPhoi" title="Bộ phối màu sẵn"></div>
      </div>

      <%-- ============ BẢNG ĐIỀU KHIỂN ============ --%>
      <div class="tkm-panel">
        <h3>1. Tên thiết kế</h3>
        <div class="tkm-field">
          <input type="text" name="ten" maxlength="100" required placeholder="VD: Áo đội bóng lớp 12A1" value="<c:out value='${tkSua.tenthietke}'/>">
        </div>


        <h3>2. Màu từng bộ phận</h3>
        <div class="tkm-now">Bảng màu nhanh sẽ áp vào bộ phận đang chọn.</div>
        <div class="tkm-sws" id="tkmBang"></div>
        <div style="height:10px"></div>

        <div class="tkm-row" id="row_than"><span class="tkm-label">Thân áo</span>
          <input type="color" id="c_than" aria-label="Chọn màu thân áo">
          <input type="text" id="h_than" name="mauthan" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.mauthan : '#C8102E'}"></div>
        <div class="tkm-row" id="row_tay"><span class="tkm-label">Tay áo</span>
          <input type="color" id="c_tay" aria-label="Chọn màu tay áo">
          <input type="text" id="h_tay" name="mautay" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.mautay : '#C8102E'}"></div>
        <div class="tkm-row" id="row_co"><span class="tkm-label">Cổ áo</span>
          <input type="color" id="c_co" aria-label="Chọn màu cổ áo">
          <input type="text" id="h_co" name="mauco" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.mauco : '#FFFFFF'}"></div>
        <div class="tkm-row" id="row_botay"><span class="tkm-label">Bo tay</span>
          <input type="color" id="c_botay" aria-label="Chọn màu bo tay">
          <input type="text" id="h_botay" name="maubotay" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.maubotay : '#FFFFFF'}"></div>
        <div class="tkm-row" id="row_vien"><span class="tkm-label">Viền</span>
          <input type="color" id="c_vien" aria-label="Chọn màu viền">
          <input type="text" id="h_vien" name="mauvien" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.mauvien : '#0D0D0E'}"></div>
        <div class="tkm-note">Viền = gấu áo và đường may vai.</div>

        <h3>3. Họa tiết</h3>
        <div class="tkm-field"><label for="kieuhoatiet">Kiểu họa tiết</label>
          <select id="kieuhoatiet" name="kieuhoatiet">
            <c:forEach var="e" items="${kieuHoaTiet}"><option value="${e.key}" ${not empty tkSua and tkSua.kieuhoatiet == e.key ? 'selected' : ''}>${fn:escapeXml(e.value)}</option></c:forEach>
          </select></div>
        <div class="tkm-row" id="row_hoatiet"><span class="tkm-label">Màu họa tiết</span>
          <input type="color" id="c_hoatiet" aria-label="Chọn màu họa tiết">
          <input type="text" id="h_hoatiet" name="mauhoatiet" maxlength="7" placeholder="#RRGGBB" autocomplete="off" value="${not empty tkSua ? tkSua.mauhoatiet : '#FFFFFF'}"></div>

        <h3>4. Logo</h3>
        <div class="tkm-field"><label for="logofile">Tải logo (png, jpg, gif, webp - tối đa 2MB)</label>
          <input type="file" id="logofile" name="logofile" accept="image/png,image/jpeg,image/gif,image/webp,image/bmp,image/avif">
          <div class="tkm-note">Nên dùng ảnh nền trong suốt (png), hình vuông cho đẹp. <a href="#" id="tkmBoLogo" onclick="return false;" style="color:#8a6a1c;text-decoration:underline;">Bỏ ảnh vừa chọn</a></div></div>
        <c:if test="${not empty tkSua and tkSua.coLogo}">
          <label class="tkm-check"><input type="checkbox" id="xoalogo" name="xoalogo" value="1"> Xóa logo hiện tại của thiết kế này</label>
        </c:if>
        <div class="tkm-two">
          <div class="tkm-field"><label for="vitrilogo">Vị trí logo</label>
            <select id="vitrilogo" name="vitrilogo">
              <c:forEach var="e" items="${viTriLogo}"><option value="${e.key}" ${not empty tkSua and tkSua.vitrilogo == e.key ? 'selected' : ''}>${fn:escapeXml(e.value)}</option></c:forEach>
            </select></div>
          <div class="tkm-field"><label for="cologo">Cỡ logo</label>
            <select id="cologo" name="cologo">
              <c:forEach var="e" items="${coLogo}"><option value="${e.key}" ${(not empty tkSua and tkSua.cologo == e.key) or (empty tkSua and e.key == 'M') ? 'selected' : ''}>${fn:escapeXml(e.value)}</option></c:forEach>
            </select></div>
        </div>

        <h3>5. Ghi chú (tùy chọn)</h3>
        <div class="tkm-field"><textarea name="ghichu" maxlength="255" placeholder="VD: Cần in số áo sau lưng, màu vàng hơi đậm hơn..."><c:out value="${tkSua.ghichu}"/></textarea></div>

        <div class="tkm-err" id="tkmLoiHex"></div>

        <c:choose>
          <c:when test="${daDangNhap}">
            <div class="tkm-actions">
              <button type="submit" class="tkm-btn gold">${not empty tkSua ? 'Lưu thay đổi' : 'Lưu thiết kế'}</button>
              <button type="button" class="tkm-btn line" id="tkmDatLai">Đặt lại màu</button>
              <c:if test="${not empty tkSua}"><a class="tkm-btn line" href="${cp}/thietkemauao">Hủy sửa</a></c:if>
            </div>
          </c:when>
          <c:otherwise>
            <div class="tkm-login">Bạn có thể thử màu thoải mái. Muốn <b>lưu thiết kế</b>, vui lòng <a href="${cp}/view/dangnhap.jsp">đăng nhập</a> bằng tài khoản khách hàng.</div>
            <div class="tkm-actions"><button type="button" class="tkm-btn line" id="tkmDatLai">Đặt lại màu</button></div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
  </form>

  <%-- ============ THIẾT KẾ CỦA TÔI ============ --%>
  <c:if test="${daDangNhap}">
    <h2 class="section-title">Thiết kế của tôi<small>${fn:length(dsCuaToi)} / ${toiDaThietKe} THIẾT KẾ</small></h2>
    <div class="tkm-grid">
      <c:forEach var="t" items="${dsCuaToi}">
        <c:set var="lg" value=""/><c:if test="${t.coLogo}"><c:set var="lg" value="${cp}/image/${t.logo}"/></c:if>
        <div class="tkm-card">
          <div data-ao data-phongto="1"
               data-than="${t.mauthan}" data-tay="${t.mautay}" data-co="${t.mauco}" data-botay="${t.maubotay}" data-vien="${t.mauvien}"
               data-hoatiet="${t.mauhoatiet}" data-kieu="${t.kieuhoatiet}" data-vitri="${t.vitrilogo}" data-cologo="${t.cologo}"
               data-logo="${fn:escapeXml(lg)}" title="Bấm để xem lớn"></div>
          <h4><c:out value="${t.tenthietke}"/></h4>
          <div><span class="tkm-badge st${t.trangthai}"><c:out value="${t.tenTrangThai}"/></span></div>
          <div class="tkm-chips">
            <span class="tkm-chip"><i style="background:${t.mauthan}"></i><span>Thân</span>${t.mauthan}</span>
            <span class="tkm-chip"><i style="background:${t.mautay}"></i><span>Tay</span>${t.mautay}</span>
            <span class="tkm-chip"><i style="background:${t.mauco}"></i><span>Cổ</span>${t.mauco}</span>
            <span class="tkm-chip"><i style="background:${t.maubotay}"></i><span>Bo tay</span>${t.maubotay}</span>
            <span class="tkm-chip"><i style="background:${t.mauvien}"></i><span>Viền</span>${t.mauvien}</span>
            <c:if test="${t.kieuhoatiet != 'none'}"><span class="tkm-chip"><i style="background:${t.mauhoatiet}"></i><span>${fn:escapeXml(t.tenKieuHoaTiet)}</span>${t.mauhoatiet}</span></c:if>
          </div>
          <div class="tkm-meta">
            <c:if test="${t.coLogo}">Logo: ${fn:escapeXml(t.tenViTriLogo)} - cỡ ${fn:escapeXml(t.tenCoLogo)} &middot; </c:if>Cập nhật ${fn:escapeXml(t.ngaycapnhat)}
          </div>
          <c:if test="${not empty t.ghichuadmin}"><div class="tkm-reply"><b>Cửa hàng:</b> <c:out value="${t.ghichuadmin}"/></div></c:if>

          <%-- ===== MUA ÁO THIẾT KẾ: giá = giá áo nền theo size + phí thiết kế (+ phí logo). Server tính lại, không tin giá từ form ===== --%>
          <c:set var="phiT" value="${phiThietKe + (t.coLogo ? phiLogo : 0)}"/>
          <c:choose>
            <c:when test="${t.trangthai == 2}">
              <div class="tkm-buy off"><b>Thiết kế bị cửa hàng từ chối nên không thể Mua ngay.</b>
                <c:if test="${not empty t.ghichuadmin}"><br>Lý do: <c:out value="${t.ghichuadmin}"/></c:if>
                <br>Hãy bấm <b>Sửa</b> theo phản hồi rồi gửi lại để cửa hàng duyệt.</div>
            </c:when>
            <c:when test="${t.trangthai == 0}">
              <div class="tkm-buy off">Thiết kế đang <b>chờ cửa hàng duyệt</b>. Khi được duyệt bạn mới bấm <b>Mua ngay</b> được.</div>
            </c:when>
            <c:when test="${empty aoNen}">
              <div class="tkm-buy off">Cửa hàng chưa mở bán áo thiết kế.</div>
            </c:when>
            <c:otherwise>
              <form class="tkm-buy" method="post" action="${cp}/thietkemauao" data-phi="${phiT}">
                <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">
                <input type="hidden" name="mathietke" value="${t.mathietke}">
                <div class="tkm-buy-row">
                  <label>Size
                    <select name="kichco" class="tkm-buy-size">
                      <c:forEach var="a" items="${aoNen}">
                        <option value="${fn:escapeXml(a.kichco)}" data-gia="${a.gia}" ${a.ton <= 0 ? 'disabled' : ''}>${fn:escapeXml(a.kichco)}${a.ton <= 0 ? ' (hết hàng)' : ''}</option>
                      </c:forEach>
                    </select>
                  </label>
                  <label>Số lượng <input type="number" name="soluong" value="1" min="1" max="${soLuongToiDa}"></label>
                </div>
                <div class="tkm-buy-gia">Đơn giá: <b class="tkm-buy-don"><fmt:formatNumber value="${aoNen[0].gia + phiT}" type="number" groupingUsed="true"/>đ</b> / áo</div>
                <div class="tkm-buy-gia">Thành tiền: <b class="tkm-buy-tien"><fmt:formatNumber value="${aoNen[0].gia + phiT}" type="number" groupingUsed="true"/>đ</b> <span class="muted tkm-buy-sl">(1 áo)</span></div>
                <div class="tkm-buy-note">Gồm áo nền + phí thiết kế <fmt:formatNumber value="${phiThietKe}" type="number" groupingUsed="true"/>đ<c:if test="${t.coLogo}"> + phí logo <fmt:formatNumber value="${phiLogo}" type="number" groupingUsed="true"/>đ</c:if>.</div>
                <div class="tkm-buy-act">
                  <button type="submit" name="action" value="muangay" class="tkm-btn gold small">Mua ngay</button>
                </div>
              </form>
            </c:otherwise>
          </c:choose>

          <div class="tkm-card-act">
            <button type="button" class="tkm-btn gold small js-3d-mau" data-title="<c:out value='${t.tenthietke}'/>">&#128085; Xem 3D</button>
            <a class="tkm-btn line small" href="${cp}/thietkemauao?sua=${t.mathietke}">Sửa</a>
            <form method="post" action="${cp}/thietkemauao" onsubmit="return confirm('Xóa thiết kế này?');">
              <input type="hidden" name="action" value="xoa">
              <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">
              <input type="hidden" name="mathietke" value="${t.mathietke}">
              <button type="submit" class="tkm-btn red small">Xóa</button>
            </form>
          </div>
        </div>
      </c:forEach>
      <c:if test="${empty dsCuaToi}"><div class="tkm-empty">Bạn chưa lưu thiết kế nào. Hãy chọn màu ở phía trên rồi bấm <b>Lưu thiết kế</b>.</div></c:if>
    </div>

    <%-- ============ LỊCH SỬ THIẾT KẾ ĐÃ THỰC HIỆN (các lần đã đặt mua) ============ --%>
    <h2 class="section-title" id="lichsu">Lịch sử thiết kế đã thực hiện<small>${fn:length(dsLichSuMua)} LẦN ĐẶT MUA</small></h2>
    <div class="tkm-grid">
      <c:forEach var="m" items="${dsLichSuMua}">
        <c:set var="tkm" value="${m.mauAo}"/>
        <div class="tkm-card">
          <c:if test="${not empty tkm}">
            <c:set var="lgm" value=""/><c:if test="${tkm.coLogo}"><c:set var="lgm" value="${cp}/image/${tkm.logo}"/></c:if>
            <div data-ao data-phongto="1"
                 data-than="${tkm.than}" data-tay="${tkm.tay}" data-co="${tkm.co}" data-botay="${tkm.botay}" data-vien="${tkm.vien}"
                 data-hoatiet="${tkm.hoatiet}" data-kieu="${tkm.kieu}" data-vitri="${tkm.vitri}" data-cologo="${tkm.cologo}"
                 data-logo="${fn:escapeXml(lgm)}" title="Bấm để xem lớn"></div>
          </c:if>
          <h4><c:out value="${empty m.tenthietke ? (not empty tkm ? tkm.ten : 'Thiết kế đã xóa') : m.tenthietke}"/></h4>
          <div class="tkm-meta">Đơn <b><c:choose><c:when test="${m.madonhang > 0}">#DH-${m.madonhang}</c:when><c:otherwise>#TT-${m.matrangthai}</c:otherwise></c:choose></b> · Size <c:out value="${m.kichco}"/> · SL ${m.soluong}</div>
          <div class="tkm-meta">Thành tiền <b><fmt:formatNumber value="${m.thanhtien}" type="number" groupingUsed="true"/>đ</b> · Đặt lúc ${m.ngaymua}</div>
          <div>
            <span class="tkm-badge st${m.trangthaimau}"><c:out value="${m.tenDuyet}"/></span>
            <span class="tkm-badge ${m.tinhtrang == 2 ? 'st1' : (m.tinhtrang == 0 || m.tinhtrang == 1 || m.tinhtrang == 4 || m.tinhtrang == 5 ? 'st0' : 'st2')}"><c:out value="${m.tenTinhTrang}"/></span>
          </div>
          <c:if test="${m.trangthaimau == 2 && not empty m.ghichumau}"><div class="tkm-meta">Lý do từ chối: <c:out value="${m.ghichumau}"/></div></c:if>
          <div class="tkm-card-act">
            <c:if test="${not empty tkm}"><button type="button" class="tkm-btn gold small js-3d-mau" data-title="<c:out value='${m.tenthietke}'/>">&#128085; Xem 3D</button></c:if>
            <a class="tkm-btn line small" href="${cp}/trangthaiservlet">Xem đơn hàng</a>
          </div>
        </div>
      </c:forEach>
      <c:if test="${empty dsLichSuMua}"><div class="tkm-empty">Bạn chưa đặt mua áo thiết kế nào. Khi thiết kế được duyệt, bấm <b>Mua ngay</b> ở mục <b>Thiết kế của tôi</b>.</div></c:if>
    </div>
  </c:if>
</main>
<jsp:include page="_lodi_footer.jsp"/>
<script src="${cp}/js/lodi-thietkemau.js"></script>
<script src="${cp}/js/lodi-xem3d.js" charset="UTF-8"></script>
</body>
</html>
