<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Giỏ hàng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-xem3d.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-voucher.css?v=20261213-voucher-cart-ticket-details">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-customer-checkout.css">
</head>
<body class="customer-cart-page">
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="giohang"/></jsp:include>
<main class="container">
  <c:if test="${not empty sessionScope.toastMessage}">
    <div class="alert ${sessionScope.toastType=='success'?'success':(sessionScope.toastType=='info'?'info':'error')}" style="display:flex">
      <span class="ico">${sessionScope.toastType=='info'?'i':(sessionScope.toastType=='success'?'&#10003;':'!')}</span><div>${sessionScope.toastMessage}</div>
    </div>
    <c:remove var="toastMessage" scope="session"/>
    <c:remove var="toastType" scope="session"/>
  </c:if>

  <div class="cart-page-heading">
    <div>
      <h2 class="section-title">Chốt đơn. Lên đồ.</h2>
      <p>Kiểm tra sản phẩm, thông tin in áo và ưu đãi trước khi thanh toán.</p>
    </div>
    <a class="btn" href="${pageContext.request.contextPath}/view/bangsize.jsp" style="text-decoration:none;">📏 Bảng size &amp; hướng dẫn chọn size</a>
  </div>
  <c:if test="${not empty listCart}">
    <div class="cart-checkout-steps" aria-label="Các bước đặt hàng">
      <span class="current"><b>01</b> Giỏ hàng</span>
      <span><b>02</b> Thông tin &amp; thanh toán</span>
      <span><b>03</b> Hoàn tất</span>
    </div>
  </c:if>

  <%-- Form ẩn: gửi danh sách magiohang đang được tích chọn khi khách bấm "Xóa sản phẩm đã chọn" --%>
  <form id="formXoaDaChon" action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:none;">
    <input type="hidden" name="action" value="deleteSelected">
  </form>
  <%-- Form ẩn: mỗi khi tích/bỏ tích 1 sản phẩm, gửi danh sách magiohang đang chọn lên server (lưu session)
       để dùng khi áp mã giảm giá và khi thanh toán. --%>
  <form id="selectForm" action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:none;">
    <input type="hidden" name="action" value="selectItems">
  </form>

  <c:choose>
  <c:when test="${not empty listCart}">
  <div class="cart">
    <div>
      <div class="cart-tools">
        <span class="hint-line">Chỉ những sản phẩm được tích chọn mới được tính vào mã giảm giá và thanh toán. Sản phẩm không chọn vẫn được giữ lại trong giỏ hàng.</span>
        <button type="button" class="btn dark" id="btnXoaDaChon" onclick="xoaSanPhamDaChon()">Xóa sản phẩm đã chọn</button>
      </div>
      <div class="table-scroll">
      <table id="cartTable">
        <thead>
          <tr>
            <th style="width:44px;"><input type="checkbox" id="chkAll" class="chk-master" ${allSelected ? 'checked' : ''} onclick="toggleAll(this)" title="Chọn tất cả"></th>
            <th>Sản phẩm</th>
            <th>Size <a href="${pageContext.request.contextPath}/view/bangsize.jsp" style="display:block;margin-top:4px;color:#e4c66e;font-size:11px;font-weight:500;text-decoration:underline;white-space:nowrap;">Xem hướng dẫn</a></th>
            <th>Đơn giá</th>
            <th>Số lượng</th>
            <th>Tồn kho</th>
            <th>Thành tiền</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          <c:forEach var="item" items="${listCart}">
            <tr class="cart-row" data-name="${not empty item.tensanpham ? item.tensanpham : item.masanpham}">
              <td><input type="checkbox" class="chk-item" data-magiohang="${item.magiohang}" ${selectedMap[item.magiohang] ? 'checked' : ''} onclick="onToggleItem()"></td>
              <td>
                <div class="pi">
                  <img class="pi-img" src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty item.hinhanh ? item.hinhanh : 'default-prod.png')}"
                       alt="<c:out value='${not empty item.tensanpham ? item.tensanpham : item.masanpham}'/>" loading="lazy"
                       onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/image/logo.png'">
                  <div>
                  <b><c:choose><c:when test="${not empty item.tensanpham}">${item.tensanpham}</c:when><c:otherwise>${item.masanpham}</c:otherwise></c:choose></b><br>
                  <small>Mã: ${item.maSanPhamGoc}</small>
                  <c:set var="inItem" value="${item}"/><c:set var="showTienDoIn" value="false"/>
                  <%@ include file="_inan_dong.jspf" %>
                </div></div>
              </td>
              <td>
                <select id="kichco_${item.magiohang}" name="kichco" class="size-select">
                  <c:forEach var="sz" items="${sizeMap[item.magiohang]}">
                    <option value="${sz}" ${item.kichco==sz?"selected":""}>${sz}</option>
                  </c:forEach>
                </select>
              </td>
              <td><fmt:formatNumber value="${item.giaban}" type="number" groupingUsed="true"/>đ</td>
              <td>
                <input type="number" id="soluong_${item.magiohang}" name="soluong" value="${item.soluong}" min="1" max="${item.tonKho}"
                       onchange="kiemTraTonKho(this, ${item.tonKho})" class="qty input-qty">
              </td>
              <td>
                <span class="${item.tonKho <= 0 ? 'text-danger' : (item.tonKho < 10 ? 'text-warning' : 'text-success')}">
                  <c:choose><c:when test="${item.tonKho > 0}">Còn ${item.tonKho}</c:when><c:otherwise>Hết hàng</c:otherwise></c:choose>
                </span>
              </td>
              <td><b class="line-total"><fmt:formatNumber value="${item.giaban * item.soluong}" type="number" groupingUsed="true"/>đ</b></td>
              <td class="row-actions">
                <form action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:inline;">
                  <input type="hidden" name="action" value="update">
                  <input type="hidden" name="magiohang" value="${item.magiohang}">
                  <input type="hidden" id="hiddenSize_${item.magiohang}" name="kichco">
                  <input type="hidden" id="hiddenQty_${item.magiohang}" name="soluong">
                  <button type="submit" class="btn mini" onclick="copyValue('${item.magiohang}')">Cập nhật</button>
                </form>
                <form action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:inline;">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="magiohang" value="${item.magiohang}">
                  <button type="submit" class="del">Xóa</button>
                </form>
              </td>
            </tr>

            <c:set var="phiKieuDaLuu" value="0"/>
            <c:forEach var="kDaLuu" items="${dsKieuIn}">
              <c:if test="${item.mathietke == kDaLuu.makieu}"><c:set var="phiKieuDaLuu" value="${kDaLuu.phi}"/></c:if>
            </c:forEach>
            <c:set var="phiMauDaLuu" value="${item.phiin - phiKieuDaLuu}"/>
            <c:if test="${not empty dsKieuIn and not khongInMap[item.magiohang]}">
            <%-- ===== IN ÁO THEO YÊU CẦU (KHÔNG BẮT BUỘC): khách chọn ngay trong giỏ hàng, lúc chuẩn bị thanh toán. Phí in do SERVER tính lại ===== --%>
            <tr class="in-row">
              <td></td>
              <td colspan="7">
                <form class="in-box ${item.coIn ? 'on' : ''}" action="${pageContext.request.contextPath}/giohangservlet" method="post"
                      data-coin="${item.coIn}" data-base="${item.giaban - item.phiin}" data-qty="soluong_${item.magiohang}">
                  <input type="hidden" name="magiohang" value="${item.magiohang}">
                  <label class="in-toggle"><input type="checkbox" class="in-chk" ${item.coIn ? 'checked' : ''}> &#9998; In tên &amp; số lên áo
                    <span class="in-opt">(không bắt buộc &middot; từ <fmt:formatNumber value="${dsKieuIn[0].phi}" type="number" groupingUsed="true"/>đ/áo)</span></label>
                  <div class="in-body">
                    <div class="in-step">1. Chọn phông chữ &amp; màu in</div>
                    <div class="in-kieu-list">
                      <c:forEach var="k" items="${dsKieuIn}" varStatus="st">
                        <label class="in-kieu">
                          <input type="radio" name="mathietke" value="${k.makieu}" data-phi="${k.phi}" data-mau="<c:out value='${k.mauchu}'/>" data-font="<c:out value='${k.kieuchu}'/>"
                                 ${item.coIn ? (item.mathietke == k.makieu ? 'checked' : '') : (st.first ? 'checked' : '')}>
                          <span class="in-kn"><span class="in-sw" style="background:<c:out value='${k.mauchu}'/>"></span><c:out value="${k.tenkieu}"/></span>
                          <span class="in-sample fb-<c:out value='${k.kieuchu}'/>" style="color:<c:out value='${k.mauchu}'/>">MESSI 10</span>
                          <span class="in-kp">+<fmt:formatNumber value="${k.phi}" type="number" groupingUsed="true"/>đ / áo</span>
                          <c:if test="${not empty k.mota}"><small><c:out value="${k.mota}"/></small></c:if>
                        </label>
                      </c:forEach>
                    </div>
                    <div class="in-step">2. Chọn thiết kế áo theo CLB (không bắt buộc)</div>
                    <select name="thietKeClbId" class="in-design-select">
                      <option value="" data-phi="${phiMauDaLuu gt 0 ? phiMauDaLuu : 0}" ${phiMauDaLuu gt 0 ? 'selected' : ''}>
                        <c:choose>
                          <c:when test="${phiMauDaLuu gt 0}">Giữ phụ phí mẫu đã lưu (+<fmt:formatNumber value="${phiMauDaLuu}" type="number"/>đ/áo)</c:when>
                          <c:otherwise>Không dùng mẫu thiết kế có sẵn</c:otherwise>
                        </c:choose>
                      </option>
                      <option value="0" data-phi="0" ${phiMauDaLuu le 0 ? 'selected' : ''}>Bỏ mẫu thiết kế và phụ phí mẫu</option>
                      <c:forEach var="mau" items="${dsMauThietKeClb}">
                        <option value="${mau.id}" data-phi="${mau.giain}" data-clb="<c:out value='${mau.clb}'/>" data-ten="<c:out value='${mau.tencauthu}'/>" data-so="${mau.soao}">
                          <c:out value="${mau.clb}"/> · <c:out value="${mau.tencauthu}"/> #${mau.soao} · <c:out value="${mau.mua}"/> · +<fmt:formatNumber value="${mau.giain}" type="number"/>đ/áo
                        </option>
                      </c:forEach>
                    </select>
                    <div class="in-note">Chọn mẫu để tự điền tên và số cầu thủ. Bạn vẫn có thể chỉnh lại trước khi lưu; phụ phí thiết kế được lấy từ bảng giá của shop.</div>
                    <div class="in-club-request">
                      <label for="clbYeuCau_${item.magiohang}">Tên CLB theo yêu cầu</label>
                      <input type="text" id="clbYeuCau_${item.magiohang}" class="in-clb-yeu-cau" maxlength="60" autocomplete="off" placeholder="VD: Real Madrid hoặc tên đội của bạn">
                      <small>Tên này sẽ được in ở mặt trước trong file PDF.</small>
                    </div>
                    <div class="in-step">3. Kiểm tra tên &amp; số muốn in</div>
                    <div class="in-fields">
                      <div><label>Tên in (tối đa 12 ký tự)</label><input type="text" name="tenin" class="in-ten" maxlength="12" autocomplete="off" placeholder="VD: MESSI" value="<c:out value='${item.tenin}'/>"></div>
                      <div><label>Số áo (0 - 99)</label><input type="text" name="soin" class="in-so" maxlength="2" inputmode="numeric" autocomplete="off" placeholder="10" value="<c:out value='${item.soin}'/>"></div>
                    </div>
                    <div class="in-preview fb-classic"><div class="pv-ten"></div><div class="pv-so"></div></div>
                    <button type="button" class="btn3d js-3d-form">&#128085; Xem áo 3D (xoay, phóng to, đổi góc nhìn)</button>
                    <button type="button" class="btn mini js-export-print-pdf">Xuất PDF</button>
                    <div class="in-pdf-status" role="status" aria-live="polite"></div>
                    <div class="in-note">Tên và số được in lên lưng áo <b>đúng như bạn nhập</b>. Có thể chỉ in tên hoặc chỉ in số. Áo in theo yêu cầu <b>không áp dụng đổi trả</b> và không hủy được khi đã đưa vào in. Số áo/tên áp dụng cho <b>tất cả áo trong dòng này</b>; muốn in tên khác, hãy thêm sản phẩm vào giỏ thành dòng riêng.</div>
                    <div class="in-total"></div>
                    <button type="submit" name="action" value="setPrint" class="btn mini">${item.coIn ? 'Cập nhật nội dung in' : 'Lưu yêu cầu in'}</button>
                  </div>
                </form>
              </td>
            </tr>
            </c:if>
            <c:if test="${not empty dsLoaiAo and not khongInMap[item.magiohang]}">
            <%-- ===== LOẠI ÁO: dự phòng / thủ môn / đội trưởng / ban huấn luyện / không in tên và số. Phụ thu do SERVER lấy từ bảng loaiao ===== --%>
            <tr class="loai-row">
              <td></td>
              <td colspan="7">
                <div style="display:flex;flex-wrap:wrap;gap:10px;align-items:center;padding:8px 12px;border:1px dashed #b8c4d6;border-radius:0;background:rgba(80,110,160,.06);font-size:13px;">
                  <form action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin:0;">
                    <input type="hidden" name="action" value="setLoaiAo">
                    <input type="hidden" name="magiohang" value="${item.magiohang}">
                    <label style="font-weight:600;">&#9917; Loại áo</label>
                    <select name="loaiao" onchange="var c=this.form.querySelector('.loai-cd');c.style.display=this.value==='BANHUANLUYEN'?'inline-block':'none';">
                      <option value="">Áo cầu thủ thường</option>
                      <c:forEach var="la" items="${dsLoaiAo}">
                        <option value="${la.ma}" ${item.loaiao == la.ma ? 'selected' : ''}><c:out value="${la.ten}"/><c:if test="${la.phuthu > 0}"> (+<fmt:formatNumber value="${la.phuthu}" type="number" groupingUsed="true"/>đ/áo)</c:if></option>
                      </c:forEach>
                    </select>
                    <input type="text" name="chucdanh" class="loai-cd" maxlength="30" autocomplete="off" placeholder="Chức danh (VD: HLV trưởng)"
                           value="<c:out value='${item.chucdanh}'/>" style="display:${item.loaiao == 'BANHUANLUYEN' ? 'inline-block' : 'none'};min-width:190px;">
                    <button type="submit" class="btn mini">Lưu loại áo</button>
                  </form>
                  <c:if test="${empty item.loaiao or item.loaiao == 'DUBI'}">
                    <form action="${pageContext.request.contextPath}/giohangservlet" method="post" style="display:flex;gap:6px;align-items:center;margin:0;">
                      <input type="hidden" name="action" value="duPhong">
                      <input type="hidden" name="magiohang" value="${item.magiohang}">
                      <input type="number" name="soluong" value="1" min="1" max="50" style="width:64px;">
                      <button type="submit" class="btn mini" title="Tạo thêm dòng áo dự phòng giống dòng này (cùng size, cùng tên / số in)">+ Thêm áo dự phòng</button>
                    </form>
                  </c:if>
                  <c:if test="${item.loaiao == 'KHONGIN'}"><small style="color:#7a5b00;">Áo trơn: không in tên, số. Muốn in hãy đổi loại áo.</small></c:if>
                  <c:if test="${item.loaiao == 'BANHUANLUYEN'}"><small style="color:#7a5b00;">In tên + chức danh, không in số.</small></c:if>
                </div>
              </td>
            </tr>
            </c:if>
          </c:forEach>
        </tbody>
      </table>
      </div>
    </div>

    <div class="summary">
      <h3>Tóm tắt đơn hàng</h3>

      <c:if test="${not empty quaTangDuocNhan}">
        <div class="voucher-success" style="margin:10px 0;padding:12px;border:1px solid #d6c28e;border-radius:0;background:#fff9e8;color:#71520c">
          <i class="fa-solid fa-gift"></i> Đơn hàng được tặng <b><c:out value="${quaTangDuocNhan.tenQua}"/></b>
          <c:if test="${not empty quaTangDuocNhan.moTa}"><br><small><c:out value="${quaTangDuocNhan.moTa}"/></small></c:if>
          <br><small>Quà sẽ được xác nhận cùng đơn hàng khi đặt thành công.</small>
        </div>
      </c:if>

      <%-- ===== VOUCHER (giống Shopee): bấm để mở bảng chọn mã giảm giá sản phẩm + mã giảm giá vận chuyển ===== --%>
      <div class="vc-box">
        <button type="button" class="vc-open" id="btnMoVoucher" aria-haspopup="dialog" aria-controls="vcModal">
          <span class="vc-open-l">&#127903; Voucher LODI</span>
          <span class="vc-open-r">Chọn hoặc nhập mã &rsaquo;</span>
        </button>
        <c:if test="${not empty voucher or not empty vcChon}">
          <div class="vc-applied">
            <c:if test="${not empty voucher}">
              <c:choose>
                <c:when test="${not empty voucherThieu}">
                  <span class="vc-tag warn">Mã <b><c:out value="${voucher.magiamgia}"/></b> chưa đủ điều kiện &middot; mua thêm <fmt:formatNumber value="${voucherThieu}" type="number" groupingUsed="true"/>đ</span>
                </c:when>
                <c:otherwise>
                  <span class="vc-tag">&#10003; Mã <b><c:out value="${voucher.magiamgia}"/></b> &middot; giảm <fmt:formatNumber value="${tienGiam}" type="number" groupingUsed="true"/>đ</span>
                </c:otherwise>
              </c:choose>
            </c:if>
            <c:if test="${not empty vcChon}">
              <span class="vc-tag ship">&#128666; Mã <b><c:out value="${vcChon.ma}"/></b> &middot; <c:out value="${vcChon.moTaUuDai}"/></span>
            </c:if>
          </div>
        </c:if>
      </div>
      <a href="${pageContext.request.contextPath}/magiamgiaservlet" class="vlink">Xem tất cả mã giảm giá</a>

      <div class="row" style="margin-top:10px"><span>Tổng tiền hàng</span><span><fmt:formatNumber value="${totalCartPrice}" type="number" groupingUsed="true"/>đ</span></div>
      <div class="row"><span>Giảm giá<c:if test="${not empty voucher and empty voucherThieu}"> (<c:out value="${voucher.magiamgia}"/>)</c:if></span><span class="discount">- <fmt:formatNumber value="${tienGiam}" type="number" groupingUsed="true"/>đ</span></div>
      <c:if test="${not empty vcChon}">
        <div class="row vc-ship-line"><span>Giảm phí vận chuyển (<c:out value="${vcChon.ma}"/>)</span><span>Tính ở bước thanh toán</span></div>
      </c:if>
      <div class="row total"><span>Thành tiền</span><span><fmt:formatNumber value="${thanhTien}" type="number" groupingUsed="true"/>đ</span></div>

      <form action="${pageContext.request.contextPath}/giohangservlet" method="post" onsubmit="return checkCoChonSanPham(event)">
        <input type="hidden" name="action" value="checkout">
        <button type="submit" class="btn btn-checkout" style="width:100%;margin-top:16px">Tiến hành thanh toán</button>
      </form>
      <a href="${pageContext.request.contextPath}/nguoidungservlet" class="btn dark">Tiếp tục mua sắm</a>
    </div>
  </div>
  </c:when>
  <c:otherwise>
    <div class="cart-empty">
      <div class="big">&#128722;</div>
      <h3>Giỏ hàng của bạn đang trống</h3>
      <p>Hãy chọn cho mình một chiếc áo đấu Authentic nhé.</p>
      <a href="${pageContext.request.contextPath}/nguoidungservlet" class="btn">Tiếp tục mua sắm</a>
    </div>
  </c:otherwise>
  </c:choose>
</main>


<%-- ===== BẢNG CHỌN VOUCHER (giống Shopee) ===== --%>
<c:if test="${not empty listCart}">
<div class="vc-modal" id="vcModal" role="dialog" aria-modal="true" aria-labelledby="vcTitle" data-autoopen="${not empty prefillMaGiamGia}">
  <div class="vc-modal-bg" data-vc-close></div>
  <div class="vc-panel">
    <div class="vc-head">
      <h4 id="vcTitle">Chọn Voucher</h4>
      <button type="button" class="vc-x" data-vc-close aria-label="Đóng">&times;</button>
    </div>

    <%-- Nhập tay: ô này nhận cả mã giảm giá sản phẩm lẫn mã giảm giá vận chuyển --%>
    <form class="vc-codeform" action="${pageContext.request.contextPath}/giohangservlet" method="post">
      <input type="hidden" name="action" value="applyVoucher">
      <input type="text" id="magiamgia" class="vc-codeinput" name="magiamgia" maxlength="30" autocomplete="off"
             placeholder="Nhập mã voucher" value="<c:out value='${prefillMaGiamGia}'/>">
      <button type="submit" class="btn dark mini">Áp dụng</button>
    </form>
    <c:if test="${not empty prefillMaGiamGia}">
      <p class="vc-note">Hãy tích chọn sản phẩm muốn dùng mã ở bảng bên ngoài (nếu cần) rồi bấm <b>Áp dụng</b> để hoàn tất.</p>
    </c:if>

    <form class="vc-body" id="vcForm" action="${pageContext.request.contextPath}/giohangservlet" method="post">
      <input type="hidden" name="action" value="chonVoucher">
      <div class="vc-scroll">

        <div class="vc-sec"><h5>Mã giảm giá sản phẩm</h5><small>Chọn tối đa 1 mã</small></div>
        <c:choose>
          <c:when test="${not empty dsMaSanPham}">
            <c:forEach var="p" items="${dsMaSanPham}">
              <c:set var="daChon" value="${not empty voucher and voucher.magiamgia == p.magiamgia}"/>
              <c:set var="thieu" value="${thieuSanPham[p.magiamgia]}"/>
              <label class="vc-card product ${thieu > 0 ? 'off' : ''} ${daChon ? 'on' : ''}">
                <div class="vc-card-l vc-card-product-l">
                  <span class="vc-card-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="6" width="18" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 9h.01M18 15h.01"/></svg></span>
                  <b><c:choose><c:when test="${p.loaigiam == 0}"><fmt:formatNumber value="${p.giatrigiam}" type="number" groupingUsed="true"/>đ</c:when><c:otherwise>${p.giatrigiam}%</c:otherwise></c:choose></b>
                  <small>Giảm sản phẩm</small>
                </div>
                <div class="vc-card-m">
                  <div class="vc-card-head"><div class="vc-code"><c:out value="${p.magiamgia}"/></div><span class="vc-type-pill product">ⓘ Giảm tiền hàng</span></div>
                  <div class="vc-t"><c:out value="${p.tenphieu}"/></div>
                  <div class="vc-d">
                    <c:choose>
                      <c:when test="${p.loaigiam == 0}">Giảm <fmt:formatNumber value="${p.giatrigiam}" type="number" groupingUsed="true"/>đ</c:when>
                      <c:otherwise>Giảm ${p.giatrigiam}%<c:if test="${p.giamtoida > 0}"> (tối đa <fmt:formatNumber value="${p.giamtoida}" type="number" groupingUsed="true"/>đ)</c:if></c:otherwise>
                    </c:choose>
                  </div>
                  <div class="vc-c">
                    <c:choose><c:when test="${p.dieukien > 0}">Đơn từ <fmt:formatNumber value="${p.dieukien}" type="number" groupingUsed="true"/>đ</c:when><c:otherwise>Không yêu cầu đơn tối thiểu</c:otherwise></c:choose>
                    &middot; HSD <fmt:formatDate value="${p.ngayketthuc}" pattern="dd/MM/yyyy"/> &middot; Còn ${p.soluong} lượt
                  </div>
                  <c:choose>
                    <c:when test="${thieu > 0}"><div class="vc-warn">Mua thêm <fmt:formatNumber value="${thieu}" type="number" groupingUsed="true"/>đ để dùng mã này</div></c:when>
                    <c:otherwise><div class="vc-save">Tiết kiệm <fmt:formatNumber value="${giamSanPham[p.magiamgia]}" type="number" groupingUsed="true"/>đ</div></c:otherwise>
                  </c:choose>
                </div>
                <div class="vc-card-r">
                  <input type="checkbox" class="vc-cb" name="magiamgia" value="<c:out value='${p.magiamgia}'/>" data-group="sp"
                         ${daChon ? 'checked' : ''} ${(thieu > 0 and not daChon) ? 'disabled' : ''}>
                </div>
              </label>
            </c:forEach>
          </c:when>
          <c:otherwise><div class="vc-empty">Hiện chưa có mã giảm giá sản phẩm nào đang áp dụng.</div></c:otherwise>
        </c:choose>

        <c:if test="${choPhepMaVC}">
          <div class="vc-sec"><h5>Mã giảm giá vận chuyển</h5><small>Chọn tối đa 1 mã</small></div>
          <c:choose>
            <c:when test="${not empty dsMaVC}">
              <c:forEach var="mv" items="${dsMaVC}">
                <c:set var="daChonVC" value="${not empty vcChon and vcChon.ma == mv.ma}"/>
                <c:set var="thieuVc" value="${thieuVC[mv.ma]}"/>
                <label class="vc-card ship ${thieuVc > 0 ? 'off' : ''} ${daChonVC ? 'on' : ''}">
                  <div class="vc-card-l vc-card-shipping-l"><span class="vc-card-icon" aria-hidden="true"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z"/><circle cx="7.5" cy="18" r="1.7"/><circle cx="18" cy="18" r="1.7"/></svg></span><b><c:out value="${mv.nhanLon}"/></b><small>Giảm ship</small></div>
                  <div class="vc-card-m">
                    <div class="vc-card-head"><div class="vc-code"><c:out value="${mv.ma}"/></div><span class="vc-type-pill shipping"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="M3 6h11v11H3zM14 10h4l3 3v4h-7z"/><circle cx="7.5" cy="18" r="1.7"/><circle cx="18" cy="18" r="1.7"/></svg> Phí vận chuyển</span></div>
                    <div class="vc-t"><c:out value="${mv.tenphieu}"/></div>
                    <div class="vc-d"><c:out value="${mv.moTaUuDai}"/></div>
                    <div class="vc-c"><c:out value="${mv.dieuKienText}"/> &middot; <c:out value="${mv.tenApDung}"/> &middot; HSD <c:out value="${mv.ngayKetThucText}"/> &middot; Còn ${mv.soluong} lượt</div>
                    <c:if test="${thieuVc > 0}"><div class="vc-warn">Mua thêm <fmt:formatNumber value="${thieuVc}" type="number" groupingUsed="true"/>đ để dùng mã này</div></c:if>
                  </div>
                  <div class="vc-card-r">
                    <input type="checkbox" class="vc-cb" name="mavanchuyen" value="<c:out value='${mv.ma}'/>" data-group="vc"
                           ${daChonVC ? 'checked' : ''} ${(thieuVc > 0 and not daChonVC) ? 'disabled' : ''}>
                  </div>
                </label>
              </c:forEach>
              <p class="vc-hint">Số tiền giảm phí vận chuyển được tính ở bước thanh toán, theo địa chỉ và phương thức giao hàng bạn chọn.</p>
            </c:when>
            <c:otherwise><div class="vc-empty">Hiện chưa có mã giảm giá vận chuyển nào đang áp dụng.</div></c:otherwise>
          </c:choose>
        </c:if>

        <p class="vc-hint">Điều kiện đơn tối thiểu được tính trên các sản phẩm đang tích chọn trong giỏ.</p>
      </div>
      <div class="vc-foot">
        <div class="vc-sum" id="vcSum">Chưa chọn voucher</div>
        <button type="button" class="btn dark mini" data-vc-close>Trở lại</button>
        <button type="submit" class="btn mini">OK</button>
      </div>
    </form>
  </div>
</div>
</c:if>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
            window.addEventListener("scroll", function () {
                const btn = document.querySelector(".back-top");
                if (window.scrollY > 300) {
                    btn.style.display = "flex";
                } else {
                    btn.style.display = "none";
                }
            });

            function copyValue(id) {
                document.getElementById("hiddenSize_" + id).value =
                        document.getElementById("kichco_" + id).value;
                document.getElementById("hiddenQty_" + id).value =
                        document.getElementById("soluong_" + id).value;
            }

            // ============ TÍCH CHỌN SẢN PHẨM ĐỂ THANH TOÁN ============
            // Mỗi khi khách tích/bỏ tích 1 sản phẩm (hoặc bấm "chọn tất cả"),
            // gom lại danh sách magiohang đang được chọn và submit lên
            // server (action=selectItems) để lưu vào session. Trang sẽ tải
            // lại và tính đúng tổng tiền/giảm giá/thanh toán chỉ trên các
            // sản phẩm đã chọn.
            function submitSelection() {
                const form = document.getElementById("selectForm");
                // Xoá các input chkItem cũ (nếu có) trước khi thêm lại
                form.querySelectorAll('input[name="chkItem"]').forEach(el => el.remove());

                document.querySelectorAll(".chk-item:checked").forEach(chk => {
                    const input = document.createElement("input");
                    input.type = "hidden";
                    input.name = "chkItem";
                    input.value = chk.getAttribute("data-magiohang");
                    form.appendChild(input);
                });

                form.submit();
            }

            function onToggleItem() {
                submitSelection();
            }

            function toggleAll(masterChk) {
                document.querySelectorAll(".chk-item").forEach(chk => {
                    chk.checked = masterChk.checked;
                });
                submitSelection();
            }

            // Chặn bấm "Tiến hành thanh toán" khi chưa tích chọn sản phẩm nào
            function checkCoChonSanPham(e) {
                const daChon = document.querySelectorAll(".chk-item:checked").length;
                if (daChon === 0) {
                    e.preventDefault();
                    alert("Vui lòng chọn ít nhất 1 sản phẩm để thanh toán!");
                    return false;
                }
                // Chạy hiệu ứng xe đẩy trước khi gửi form checkout như bình thường.
                e.preventDefault();
                if (window.checkoutAnimationRunning) return false;
                window.checkoutAnimationRunning = true;

                const checkoutForm = e.currentTarget;
                const checkoutButton = checkoutForm.querySelector(".btn-checkout");
                const overlay = document.createElement("div");
                overlay.className = "checkout-overlay";
                overlay.setAttribute("role", "status");
                overlay.setAttribute("aria-live", "polite");
                overlay.innerHTML = '<div class="checkout-message"><span class="checkout-kicker">LODI · CHECKOUT</span><b>Đang chuẩn bị đơn hàng</b><small>Bạn sắp đến bước nhập thông tin nhận hàng</small></div><div class="checkout-lane"><span class="checkout-lane-line"></span><span class="checkout-ball" aria-hidden="true">⚽</span><span class="checkout-cart" aria-hidden="true">🛒<i>LODI</i></span></div>';
                document.body.appendChild(overlay);
                if (checkoutButton) {
                    checkoutButton.disabled = true;
                    checkoutButton.textContent = "Đang chuyển đến thanh toán…";
                }

                const animationDelay = window.matchMedia("(prefers-reduced-motion: reduce)").matches ? 80 : 1500;
                window.setTimeout(function () {
                    checkoutForm.submit();
                }, animationDelay);
                return false;
            }

            // FIX MỚI: nút "Xóa sản phẩm đã chọn" ở phía trên bảng - dùng
            // chung checkbox với "Chọn tất cả"/tích từng dòng để xoá hàng
            // loạt, tiện cho khách khi lỡ tích nhiều sản phẩm không muốn
            // mua nữa mà không phải xoá từng dòng một (nút xoá từng dòng ở
            // cột "Hành động" vẫn giữ nguyên để xoá lẻ khi cần).
            function xoaSanPhamDaChon() {
                const dsDaChon = document.querySelectorAll(".chk-item:checked");

                if (dsDaChon.length === 0) {
                    alert("Vui lòng chọn ít nhất 1 sản phẩm muốn xóa!");
                    return;
                }

                if (!confirm("Bạn có chắc chắn muốn xóa " + dsDaChon.length + " sản phẩm đã chọn khỏi giỏ hàng không?")) {
                    return;
                }

                const form = document.getElementById("formXoaDaChon");
                form.querySelectorAll('input[name="magiohang"]').forEach(el => el.remove());

                dsDaChon.forEach(chk => {
                    const input = document.createElement("input");
                    input.type = "hidden";
                    input.name = "magiohang";
                    input.value = chk.getAttribute("data-magiohang");
                    form.appendChild(input);
                });

                form.submit();
            }

            // Không cho số lượng mua vượt quá tồn kho, và không cho phép dưới 1.
            // Tồn kho có bao nhiêu thì cho mua tối đa bấy nhiêu (không giới
            // hạn cứng ở 10 nữa).
            function kiemTraTonKho(input, tonKho) {
                let n = parseInt(input.value) || 1;
                if (n < 1) {
                    n = 1;
                }
                if (tonKho <= 0) {
                    alert("Sản phẩm này đã hết hàng!");
                    n = 1;
                } else if (n > tonKho) {
                    alert("Số lượng vượt quá tồn kho (còn " + tonKho + " sản phẩm)!");
                    n = tonKho;
                }
                input.value = n;
            }

            // ============ IN ÁO THEO YÊU CẦU (chọn trong giỏ hàng, không bắt buộc) ============
            // Chỉ để xem trước + gửi lên server; server kiểm tra lại toàn bộ và tự tính phí in.
            function vnd(n) { return n.toLocaleString("vi-VN") + "đ"; }
            function doSang(hex) {
                const r = parseInt(hex.substr(1, 2), 16), g = parseInt(hex.substr(3, 2), 16), b = parseInt(hex.substr(5, 2), 16);
                return (0.299 * r + 0.587 * g + 0.114 * b) / 255;
            }
            document.querySelectorAll("form.in-box").forEach(function (box) {
                const chk = box.querySelector(".in-chk");
                const ten = box.querySelector(".in-ten"), so = box.querySelector(".in-so");
                const pv = box.querySelector(".in-preview");
                const pvTen = box.querySelector(".pv-ten"), pvSo = box.querySelector(".pv-so");
                const total = box.querySelector(".in-total");
                const mauThietKe = box.querySelector(".in-design-select");
                const base = parseInt(box.getAttribute("data-base"), 10) || 0;
                const qtyInput = document.getElementById(box.getAttribute("data-qty"));
                const kieuChon = () => box.querySelector('input[name="mathietke"]:checked');

                function render() {
                    const k = kieuChon();
                    box.querySelectorAll(".in-kieu").forEach(l => l.classList.toggle("sel", !!k && l.contains(k)));
                    pvTen.textContent = ten.value.trim() || "TÊN IN";
                    pvSo.textContent = so.value.trim() || "10";
                    pvTen.style.opacity = ten.value.trim() ? 1 : 0.3;
                    pvSo.style.opacity = so.value.trim() ? 1 : 0.3;
                    if (k) {
                        const mau = k.getAttribute("data-mau");
                        pvTen.style.color = mau; pvSo.style.color = mau;
                        pv.className = "in-preview fb-" + k.getAttribute("data-font");
                        pv.style.background = doSang(mau) < 0.4 ? "#e9e6dd" : "#2a2a2e";
                        const phiKieu = parseInt(k.getAttribute("data-phi"), 10) || 0;
                        const phiMau = mauThietKe && mauThietKe.selectedOptions.length
                                ? (parseInt(mauThietKe.selectedOptions[0].getAttribute("data-phi"), 10) || 0) : 0;
                        const phi = phiKieu + phiMau;
                        const qty = qtyInput ? (parseInt(qtyInput.value, 10) || 1) : 1;
                        total.textContent = "Phí kiểu in +" + vnd(phiKieu) + " · thiết kế +" + vnd(phiMau) + "/áo · Đơn giá sau khi in: " + vnd(base + phi)
                                + " \u00B7 Tạm tính (" + qty + " áo): " + vnd((base + phi) * qty);
                    }
                }

                chk.addEventListener("change", function () {
                    if (chk.checked) {
                        box.classList.add("on");
                        render();
                    } else if (box.getAttribute("data-coin") === "true") {
                        // Đang có in mà khách bỏ tích -> bỏ in luôn (server trừ lại phí in khỏi đơn giá)
                        if (confirm("Bỏ in tên & số cho sản phẩm này?")) {
                            const h = document.createElement("input");
                            h.type = "hidden"; h.name = "action"; h.value = "clearPrint";
                            box.appendChild(h);
                            box.submit();
                        } else {
                            chk.checked = true;
                        }
                    } else {
                        box.classList.remove("on");
                    }
                });
                box.querySelectorAll('input[name="mathietke"]').forEach(r => r.addEventListener("change", render));
                if (mauThietKe) {
                    mauThietKe.addEventListener("change", function () {
                        const mau = mauThietKe.selectedOptions[0];
                        const clbInput = box.querySelector(".in-clb-yeu-cau");
                        if (clbInput && mau && mau.dataset.clb) clbInput.value = mau.dataset.clb;
                        if (mau && mau.dataset.ten) {
                            ten.value = mau.dataset.ten;
                            so.value = mau.dataset.so || "";
                        }
                        render();
                    });
                }
                ten.addEventListener("input", function () {
                    ten.value = ten.value.toUpperCase().replace(/[^\p{L} .'\-]/gu, "");
                    render();
                });
                so.addEventListener("input", function () { so.value = so.value.replace(/\D/g, ""); render(); });
                if (qtyInput) qtyInput.addEventListener("input", render);
                box.addEventListener("submit", function (e) {
                    const act = e.submitter ? e.submitter.value : "setPrint";
                    if (act !== "setPrint") return;
                    const t = ten.value.trim().replace(/\s+/g, " "), n = so.value.trim();
                    if (!kieuChon()) { e.preventDefault(); alert("Vui lòng chọn một kiểu in."); return; }
                    if (!t && !n) { e.preventDefault(); alert("Hãy nhập tên hoặc số áo muốn in."); return; }
                    if (t && !/^[\p{L} .'\-]+$/u.test(t)) { e.preventDefault(); alert("Tên in chỉ gồm chữ cái, khoảng trắng và dấu . ' -"); return; }
                    if (n && !/^\d{1,2}$/.test(n)) { e.preventDefault(); alert("Số áo phải là số từ 0 đến 99."); }
                });
                render();
            });
            // ============ USER MENU DROPDOWN (đồng bộ) ============
            const userMenu = document.getElementById("userMenu");
            if (userMenu) {
                userMenu.addEventListener("click", function (e) {
                    e.stopPropagation();
                    this.classList.toggle("active");
                });
                document.addEventListener("click", function () {
                    userMenu.classList.remove("active");
                });
            }

            // ============ TÌM KIẾM GỢI Ý SẢN PHẨM (toàn hệ thống, bên trang Sản phẩm) ============
            // Gõ tên sản phẩm -> gợi ý ra sản phẩm bên trang "nguoidung" (không phải
            // chỉ sản phẩm đã có trong giỏ hàng) -> bấm vào gợi ý sẽ nhảy sang trang
            // Sản phẩm và nhấp nháy vàng đúng sản phẩm đó.
            const searchInput = document.getElementById("searchInput");
            const searchResult = document.getElementById("searchResult");
            const allProducts = document.querySelectorAll("#allProductsData .sp-item");

            function removeVietnamese(str) {
                return str
                    .normalize("NFD")
                    .replace(/[\u0300-\u036f]/g, "")
                    .toLowerCase();
            }

            if (searchInput) {
                searchInput.addEventListener("keyup", function () {
                    let keyword = removeVietnamese(this.value.trim());
                    searchResult.innerHTML = "";
                    if (keyword === "") {
                        searchResult.style.display = "none";
                        return;
                    }
                    let count = 0;
                    allProducts.forEach(sp => {
                        let name = sp.getAttribute("data-name");
                        if (name) {
                            let nameSearch = removeVietnamese(name);
                            if (nameSearch.includes(keyword)) {
                                let item = document.createElement("div");
                                item.className = "search-item";
                                item.innerHTML = name;
                                item.onclick = function () {
                                    // Nhảy sang trang Sản phẩm (nguoidung) và nhấp nháy vàng đúng sản phẩm đó
                                    window.location.href = "${pageContext.request.contextPath}/nguoidungservlet?highlight=" + encodeURIComponent(name);
                                };
                                searchResult.appendChild(item);
                                count++;
                            }
                        }
                    });
                    if (count > 0) {
                        searchResult.style.display = "block";
                    } else {
                        searchResult.innerHTML = `<div class="search-item">Không tìm thấy sản phẩm phù hợp</div>`;
                        searchResult.style.display = "block";
                    }
                });

                document.addEventListener("click", function (e) {
                    if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) {
                        searchResult.style.display = "none";
                    }
                });
            }
        </script>
<script>
(function () {
  var modal = document.getElementById("vcModal");
  if (!modal) return;
  var openBtn = document.getElementById("btnMoVoucher");
  var sum = document.getElementById("vcSum");
  var lastFocus = null;

  function openModal() {
    lastFocus = document.activeElement;
    modal.classList.add("open");
    document.body.classList.add("vc-lock");
    var f = modal.querySelector(".vc-codeinput");
    if (f) f.focus();
  }
  function closeModal() {
    modal.classList.remove("open");
    document.body.classList.remove("vc-lock");
    if (lastFocus && lastFocus.focus) lastFocus.focus();
  }
  function capNhatTong() {
    if (!sum) return;
    var n = modal.querySelectorAll(".vc-cb:checked").length;
    sum.textContent = n === 0 ? "Chưa chọn voucher" : "Đã chọn " + n + " voucher";
  }

  if (openBtn) openBtn.addEventListener("click", openModal);
  modal.querySelectorAll("[data-vc-close]").forEach(function (el) { el.addEventListener("click", closeModal); });
  document.addEventListener("keydown", function (e) { if (e.key === "Escape" && modal.classList.contains("open")) closeModal(); });

  // Mỗi nhóm (mã sản phẩm / mã vận chuyển) chỉ được chọn 1 mã; bấm lại mã đang chọn để bỏ chọn
  modal.querySelectorAll(".vc-cb").forEach(function (cb) {
    cb.addEventListener("change", function () {
      if (cb.checked) {
        modal.querySelectorAll('.vc-cb[data-group="' + cb.getAttribute("data-group") + '"]').forEach(function (o) {
          if (o !== cb) { o.checked = false; o.closest(".vc-card").classList.remove("on"); }
        });
      }
      cb.closest(".vc-card").classList.toggle("on", cb.checked);
      capNhatTong();
    });
  });
  capNhatTong();

  // Khách bấm "Dùng ngay" ở trang Mã giảm giá -> mở sẵn bảng với mã đã điền
  if (modal.getAttribute("data-autoopen") === "true") openModal();
})();
</script>
<script src="${pageContext.request.contextPath}/js/jspdf.umd.min.js"></script>
<script src="${pageContext.request.contextPath}/js/lodi-giohang-pdf.js"></script>
<script src="${pageContext.request.contextPath}/js/lodi-xem3d.js" charset="UTF-8"></script>
</body>
</html>
