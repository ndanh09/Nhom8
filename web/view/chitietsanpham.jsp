<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Chi tiết sản phẩm - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-danhgia.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sosanh.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baidang.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-video.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="sanpham"/></jsp:include>
<main class="container lodi-product-page">
  <div class="breadcrumb">
    <a href="${pageContext.request.contextPath}/view/trangchu.jsp">Trang chủ</a> &rsaquo;
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Sản phẩm</a> &rsaquo;
    <span><c:out value="${sp.tensanpham}"/></span>
  </div>

  <c:if test="${empty sp}">
    <div class="cart-empty"><div class="big">&#9888;</div><h3>Không tìm thấy sản phẩm.</h3><p>Sản phẩm có thể đã bị xóa hoặc đường dẫn không đúng.</p><a href="${pageContext.request.contextPath}/nguoidungservlet" class="btn">Về trang Sản phẩm</a></div>
  </c:if>

  <c:if test="${not empty sp}">
    <div class="detail lodi-product-detail">
      <div class="lodi-product-gallery">
        <div class="main-img"><img id="mainImg" src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png')}" alt="${fn:escapeXml(sp.tensanpham)}"></div>
        <div class="thumbs" id="thumbStrip"></div>
        <div id="slideDots" style="display:none"></div>
        <aside class="lodi-product-editorial-note">
          <h2>MÔ TẢ SẢN PHẨM</h2>
          <p>Áo đấu Authentic chính hãng của LODI AUTHENTIC STORE, dành cho người hâm mộ yêu thích sự chỉn chu và đẳng cấp. Chất liệu thoáng khí, form áo thể thao vừa vặn, hoàn thiện tinh xảo - phù hợp cổ vũ, sưu tầm và mặc hằng ngày.</p>
        </aside>
      </div>
      <div class="lodi-product-information">
        <div class="lodi-product-kicker"><c:out value="${sp.danhmuc}"/> · LODI AUTHENTIC</div>
        <div class="lodi-product-title-row">
          <h1 id="infoTitle"><c:out value="${sp.tensanpham}"/></h1>
          <button type="button" class="fav-btn fav-wide" data-masanpham="${fn:escapeXml(sp.masanpham)}" aria-label="Yêu thích"><span class="fav-icon">&#9825;</span><span class="fav-text">Lưu yêu thích</span></button>
        </div>
        <c:if test="${not empty dgThongKe and dgThongKe.tongLuotChamSao > 0}">
          <div class="lodi-product-rating-summary">
              <span class="lodi-rating-stars" aria-label="Đánh giá trung bình"><c:out value="&#9733;&#9733;&#9733;&#9733;&#9733;"/></span>
              <strong><fmt:formatNumber value="${dgThongKe.diemTrungBinh}" minFractionDigits="1" maxFractionDigits="1"/></strong>
              <span>/ ${dgThongKe.tongLuotDanhGia} đánh giá</span>
          </div>
        </c:if>
        <p class="meta">Mã SP: <span id="infoMa"><c:out value="${sp.masanpham}"/></span> | Tình trạng: <span class="info-stock-badge" id="infoStockBadge"></span></p>
        <p class="meta" id="infoStockQty"></p>
        <div class="price" id="infoGia"><fmt:formatNumber value="${sp.giasanpham}" pattern="#,###"/>đ</div>
        <div class="flash-note" id="infoFlashNote" style="display:none"></div>
        <div class="options"><b>Size: </b><a href="${pageContext.request.contextPath}/view/bangsize.jsp" style="margin-left:8px;font-size:13px;color:#164a38;text-decoration:underline;">Xem bảng size &amp; hướng dẫn</a><div class="size-options" id="sizeOptions"></div></div>
        <section class="lodi-detail-print-ui" aria-labelledby="lodiPrintTitle">
          <label class="lodi-detail-print-toggle" for="lodiPrintEnabled">
            <input type="checkbox" id="lodiPrintEnabled" ${empty dsKieuIn ? 'disabled' : ''}>
            <span id="lodiPrintTitle">IN ÁO THEO YÊU CẦU</span>
          </label>
          <p><c:choose><c:when test="${not empty dsKieuIn}">Thêm tên và số áo cầu thủ · phụ thu in áo theo chương trình.</c:when><c:otherwise>Hiện chưa có kiểu in nào đang được mở bán.</c:otherwise></c:choose></p>
          <fieldset id="lodiPrintFields" disabled>
            <label class="lodi-print-style-hidden">Kiểu in<select id="lodiPrintStyle" aria-label="Kiểu in mặc định">
              <c:forEach var="ki" items="${dsKieuIn}">
                <option value="${ki.makieu}" data-fee="${ki.phi}"><c:out value="${ki.tenkieu}"/> · <fmt:formatNumber value="${ki.phi}" pattern="#,###"/>đ</option>
              </c:forEach>
            </select></label>
            <label>Tên cầu thủ<input type="text" id="lodiPrintName" maxlength="12" autocomplete="off" aria-label="Tên cầu thủ muốn in"></label>
            <label>Số áo<input type="text" id="lodiPrintNumber" maxlength="2" inputmode="numeric" autocomplete="off" aria-label="Số áo muốn in"></label>
          </fieldset>
          <div class="lodi-print-preview" id="lodiPrintPreview" aria-live="polite">TÊN / SỐ ÁO</div>
          <div class="lodi-detail-print-foot">
            <span>Nội dung in sẽ được lưu cùng sản phẩm trong giỏ hàng.</span>
            <a href="${pageContext.request.contextPath}/thietkemauao">Mở trong Jersey Studio ↗</a>
          </div>
        </section>
        <div class="lodi-product-quantity-total">
          <div class="options"><b>Số lượng: </b>
            <span class="qtybox"><button type="button" id="qtyMinus">&minus;</button><input type="text" id="qtyInput" class="qty" value="1" readonly><button type="button" id="qtyPlus">+</button></span>
          </div>
          <div class="lodi-detail-total"><span>TỔNG</span><strong id="lodiEstimateTotal"><fmt:formatNumber value="${sp.giasanpham}" pattern="#,###"/>đ</strong></div>
        </div>
        <div class="lodi-product-actions">
          <button type="button" class="btn" id="btnAddCart">THÊM VÀO GIỎ +</button>
          <button type="button" class="btn dark" id="btnBuyNow">MUA NGAY ↗</button>
        </div>
        <div class="lodi-product-secondary-actions">
          <button type="button" class="btn dark ss-add-btn ss-detail" data-ma="${fn:escapeXml(sp.masanpham)}" ${sp.trangthai=='0' ? 'disabled' : ''}>&#8644; So sánh</button>
          <a href="${pageContext.request.contextPath}/nguoidungservlet" class="btn dark">Quay lại danh sách</a>
        </div>
      </div>
    </div>
    <%-- ===== BÀI VIẾT GẮN VỚI SẢN PHẨM NÀY (admin: Quản lý bài đăng -> gắn vào sản phẩm). Không có bài nào thì khối tự ẩn ===== --%>
    <%
        model.nguoidung __spBaiDang = (model.nguoidung) request.getAttribute("sp");
        if (__spBaiDang != null) {
            request.setAttribute("dsBaiDang", new modeldao.BaiDangDAO().getTheoSanPham(__spBaiDang.getTensanpham(), 6));
            request.setAttribute("bdTieuDe", "Bài viết về sản phẩm này");
            request.setAttribute("bdPhu", "");
            request.setAttribute("bdXemTatCa", Boolean.FALSE);
        }
    %>
    <jsp:include page="_baidang_khoi.jsp"/>
    <%-- ===== VIDEO GIỚI THIỆU GẮN VỚI SẢN PHẨM NÀY (admin: Video giới thiệu -> gắn vào sản phẩm). Không có video nào thì khối tự ẩn ===== --%>
    <%
        model.nguoidung __spVideo = (model.nguoidung) request.getAttribute("sp");
        if (__spVideo != null) {
            request.setAttribute("dsVideo", new modeldao.VideoGioiThieuDAO().getTheoSanPham(__spVideo.getTensanpham(), 6));
            request.setAttribute("vdTieuDe", "Video về sản phẩm này");
            request.setAttribute("vdPhu", "");
            request.setAttribute("vdXemTatCa", Boolean.FALSE);
        }
    %>
    <jsp:include page="_video_khoi.jsp"/>
    <jsp:include page="danhGia.jsp"/>

    <%-- ========== SẢN PHẨM CÙNG LOẠI (cùng danh mục: CLB-CLB, ĐTQG-ĐTQG, Retro-Retro) ========== --%>
    <c:if test="${not empty dsCungLoai}">
      <section class="related" style="margin-top:36px">
        <h2 class="section-title">Sản phẩm cùng loại <small>${sp.danhmuc}</small></h2>
        <div class="grid">
          <c:forEach var="r" items="${dsCungLoai}">
            <div class="card product-card">
              <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${r.masanpham}" class="thumb">
                <c:choose>
                  <c:when test="${r.soluongsanpham <= 0}"><span class="tag out">HẾT HÀNG</span></c:when>
                  <c:otherwise><span class="tag">AUTHENTIC</span></c:otherwise>
                </c:choose>
                <img src="${pageContext.request.contextPath}/image/${not empty r.hinhanh ? r.hinhanh : 'default-prod.png'}" alt="${fn:escapeXml(r.tensanpham)}">
              </a>
              <button type="button" class="fav-btn" data-masanpham="${r.masanpham}" aria-label="Yêu thích" title="Thêm vào danh sách yêu thích">&#9829;</button>
              <div class="info">
                <h3><a href="${pageContext.request.contextPath}/chitietsanpham?ma=${r.masanpham}">${r.tensanpham}</a></h3>
                <div class="sub">${r.danhmuc}</div>
                <div class="price ${r.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${r.giasanpham}" pattern="#,###"/>đ<c:if test="${r.flash}"><span class="old-price"><fmt:formatNumber value="${r.giagoc}" pattern="#,###"/>đ</span><span class="flash-pill">-${r.phantramflash}%</span></c:if></div>
                <c:choose>
                  <c:when test="${r.soluongsanpham > 0}"><span class="stock in">Còn hàng</span></c:when>
                  <c:otherwise><span class="stock out">Hết hàng</span></c:otherwise>
                </c:choose>
                <div class="actions">
                  <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${r.masanpham}" class="btn dark">Xem chi tiết</a>
                </div>
              </div>
            </div>
          </c:forEach>
        </div>
      </section>
    </c:if>
  </c:if>
</main>

<jsp:include page="_sosanh_bar.jsp"/>
<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
            const ctx = ${contextPathJson};
            const variants = ${variantsJson};
            const currentMa = ${currentMaJson};
            const standardSizes = ["S", "M", "L", "XL", "XXL", "XXXL"];
            const images = [...new Set(variants.map(v => v.hinhanh))];
            if (images.length === 0) {
                images.push(${fallbackImageJson});
            }
            let imgIndex = Math.max(0, images.indexOf(variants.find(v => v.ma === currentMa) ? variants.find(v => v.ma === currentMa).hinhanh : images[0]));
            let selected = variants.find(v => v.ma === currentMa) || variants[0];
            const mainImg = document.getElementById("mainImg");
            const thumbStrip = document.getElementById("thumbStrip");
            const slideDots = document.getElementById("slideDots");
            const sizeOptions = document.getElementById("sizeOptions");
            const infoGia = document.getElementById("infoGia");
            const infoMa = document.getElementById("infoMa");
            const infoStockBadge = document.getElementById("infoStockBadge");
            const infoStockQty = document.getElementById("infoStockQty");
            const qtyInput = document.getElementById("qtyInput");
            const lodiEstimateTotal = document.getElementById("lodiEstimateTotal");
            const btnAddCart = document.getElementById("btnAddCart");
            const cartCountBadge = document.getElementById("cartCountBadge");
            let cartItemCount = parseInt((document.getElementById("cartCountBadge")||{}).textContent) || 0;
            const lodiPrintEnabled = document.getElementById("lodiPrintEnabled");
            const lodiPrintFields = document.getElementById("lodiPrintFields");
            const lodiPrintStyle = document.getElementById("lodiPrintStyle");
            const lodiPrintName = document.getElementById("lodiPrintName");
            const lodiPrintNumber = document.getElementById("lodiPrintNumber");
            const lodiPrintPreview = document.getElementById("lodiPrintPreview");
            const btnBuyNow = document.getElementById("btnBuyNow");
            function updateLodiPrintPreview() {
                if (!lodiPrintPreview) return;
                const name = (lodiPrintName && lodiPrintName.value.trim() || "TÊN").toLocaleUpperCase("vi-VN");
                const number = lodiPrintNumber && lodiPrintNumber.value.trim() || "SỐ ÁO";
                lodiPrintPreview.textContent = name + " / " + number;
            }
            if (lodiPrintEnabled && lodiPrintFields) {
                lodiPrintEnabled.addEventListener("change", function () {
                    lodiPrintFields.disabled = !lodiPrintEnabled.checked;
                    lodiPrintPreview.hidden = !lodiPrintEnabled.checked;
                    updateLodiEstimateTotal();
                });
            }
            if (lodiPrintPreview) lodiPrintPreview.hidden = !(lodiPrintEnabled && lodiPrintEnabled.checked);
            [lodiPrintStyle, lodiPrintName, lodiPrintNumber].forEach(function (field) {
                if (field) field.addEventListener("input", function () {
                    updateLodiEstimateTotal();
                    updateLodiPrintPreview();
                });
                if (field && field.tagName === "SELECT") field.addEventListener("change", updateLodiEstimateTotal);
            });
            function formatVND(n) {
                return n.toLocaleString("vi-VN") + "đ";
            }
            function updateLodiEstimateTotal() {
                if (lodiEstimateTotal && selected && qtyInput) {
                    const printFee = lodiPrintEnabled && lodiPrintEnabled.checked && lodiPrintStyle
                        ? (parseInt(lodiPrintStyle.selectedOptions[0] && lodiPrintStyle.selectedOptions[0].dataset.fee, 10) || 0) : 0;
                    lodiEstimateTotal.textContent = formatVND((selected.gia + printFee) * (parseInt(qtyInput.value) || 1));
                }
            }
            function renderGallery() {
                mainImg.src = ctx + "/image/" + images[imgIndex];
                thumbStrip.innerHTML = "";
                slideDots.innerHTML = "";
                if (images.length > 1) {
                    images.forEach((img, i) => {
                        const th = document.createElement("div");
                        th.className = "thumb-item" + (i === imgIndex ? " active" : "");
                        th.innerHTML = '<img src="' + ctx + '/image/' + img + '">';
                        th.onclick = () => { imgIndex = i; renderGallery(); };
                        thumbStrip.appendChild(th);
                        const dot = document.createElement("span");
                        dot.className = i === imgIndex ? "active" : "";
                        dot.onclick = () => { imgIndex = i; renderGallery(); };
                        slideDots.appendChild(dot);
                    });
                }
            }
            function renderStockBadge(v) {
                infoStockBadge.className = "info-stock-badge";
                const soLuongConLai = Math.max(0, v.soluong);
                if (v.trangthai === "1" && v.soluong > 0) {
                    infoStockBadge.classList.add("stock-in");
                    infoStockBadge.innerHTML = 'CÒN HÀNG';
                    infoStockQty.textContent = "Còn lại: " + soLuongConLai + " sản phẩm (size " + v.kichco + ")";
                } else if (v.soluong === 0) {
                    infoStockBadge.classList.add("stock-out");
                    infoStockBadge.innerHTML = 'HẾT HÀNG';
                    infoStockQty.textContent = "Còn lại: 0 sản phẩm (size " + v.kichco + ")";
                } else {
                    infoStockBadge.classList.add("stock-stop");
                    infoStockBadge.innerHTML = 'NGỪNG BÁN';
                    infoStockQty.textContent = "Còn lại: " + soLuongConLai + " sản phẩm (size " + v.kichco + ")";
                }
            }
            function renderSizes() {
                sizeOptions.innerHTML = "";
                standardSizes.forEach(sizeName => {
                    const foundVar = variants.find(v => v.kichco.toUpperCase() === sizeName);
                    const btn = document.createElement("button");
                    btn.type = "button";
                    btn.textContent = sizeName;
                    if (foundVar) {
                        const unavailable = foundVar.soluong <= 0 || foundVar.trangthai !== "1";
                        btn.className = "size-btn" + (foundVar.ma === selected.ma ? " active" : "") + (unavailable ? " unavailable" : "");                
                        if (!unavailable) {
                            btn.onclick = () => {
                                selected = foundVar;
                                qtyInput.value = 1;
                                const idx = images.indexOf(foundVar.hinhanh);
                                if (idx >= 0) { imgIndex = idx; }
                                renderAll();
                            };
                        } else {
                            btn.title = "Size này đã hết hoặc ngừng bán";
                        }
                    } else {
                        btn.className = "size-btn unavailable";
                        btn.title = "Không có sẵn size này";
                    }
                    sizeOptions.appendChild(btn);
                });
            }
            // FLASH SALE: hiện giá gốc gạch ngang + nhãn -X% + số suất còn lại / thời gian còn lại (giá thật do server tính)
            const infoFlashNote = document.getElementById("infoFlashNote");
            function renderGia(v) {
                if (v.giagoc > v.gia) {
                    infoGia.classList.add("is-flash");
                    infoGia.innerHTML = formatVND(v.gia) + '<span class="old-price">' + formatVND(v.giagoc) + '</span><span class="flash-pill">-' + v.pt + '%</span>';
                    let note = "\u26A1 Giá Flash Sale";
                    if (v.giay > 0) {
                        const h = Math.floor(v.giay / 3600), m = Math.floor(v.giay % 3600 / 60);
                        note += " \u00B7 kết thúc sau " + (h > 0 ? h + " giờ " : "") + m + " phút";
                    }
                    if (v.conlai >= 0) { note += " \u00B7 còn " + v.conlai + " suất"; }
                    infoFlashNote.textContent = note;
                    infoFlashNote.style.display = "block";
                } else {
                    infoGia.classList.remove("is-flash");
                    infoGia.textContent = formatVND(v.gia);
                    infoFlashNote.style.display = "none";
                }
            }
            function renderAll() {
                renderGallery();
                renderSizes();
                renderGia(selected);
                infoMa.textContent = selected.ma;
                renderStockBadge(selected);
                updateLodiEstimateTotal();
                const disabled = selected.soluong <= 0 || selected.trangthai !== "1";
                btnAddCart.disabled = disabled;
                if (btnBuyNow) btnBuyNow.disabled = disabled;
                btnAddCart.innerHTML = disabled
                    ? 'HẾT HÀNG / KHÔNG KHẢ DỤNG'
                    : 'THÊM VÀO GIỎ HÀNG';
            }
            document.getElementById("qtyMinus").onclick = () => {
                let n = parseInt(qtyInput.value) || 1;
                if (n > 1) {
                    qtyInput.value = n - 1;
                    updateLodiEstimateTotal();
                }
            };
            document.getElementById("qtyPlus").onclick = () => {
                let n = parseInt(qtyInput.value) || 1;
                // Cho phép cộng số lượng lên tới đúng số tồn kho hiện có
                // của size đang chọn (không giới hạn cứng ở 10 nữa).
                if (selected.conlai >= 0 && n >= selected.conlai) {
                    alert("Flash Sale chỉ còn " + selected.conlai + " suất cho sản phẩm này");
                    return;
                }
                if (n < selected.soluong) {
                    qtyInput.value = n + 1;
                    updateLodiEstimateTotal();
                } else {
                    alert("Số lượng đã đạt tối đa tồn kho của size " + selected.kichco + " (" + selected.soluong + ")");
                }
            };
            function addProductToCart(goToCart) {
                const addQty = parseInt(qtyInput.value) || 1;
                if (lodiPrintEnabled && lodiPrintEnabled.checked) {
                    const hasName = lodiPrintName && lodiPrintName.value.trim();
                    const hasNumber = lodiPrintNumber && lodiPrintNumber.value.trim();
                    if (!hasName && !hasNumber) {
                        alert("Nhập tên hoặc số áo muốn in.");
                        lodiPrintName.focus();
                        return;
                    }
                }
                const fd = new URLSearchParams();
                fd.append("action", "addToCart");
                fd.append("masanpham", selected.ma);
                fd.append("giasanpham", selected.gia);
                fd.append("kichco", selected.kichco);
                fd.append("soluong", addQty);
                fd.append("trangthai", selected.trangthai === "1" ? "" : (selected.soluong === 0 ? "Hết hàng" : "Ngừng bán"));
                if (lodiPrintEnabled && lodiPrintEnabled.checked && lodiPrintStyle) {
                    fd.append("tenin", lodiPrintName ? lodiPrintName.value.trim() : "");
                    fd.append("soin", lodiPrintNumber ? lodiPrintNumber.value.trim() : "");
                    fd.append("mathietke", lodiPrintStyle.value);
                }
                fetch(ctx + "/nguoidungservlet", {
                    method: "POST",
                    headers: {"Content-Type": "application/x-www-form-urlencoded"},
                    body: fd
                })
                .then(r => r.json())
                .then(data => {
                    if (data.success) {
                        cartItemCount += addQty;
                        cartCountBadge.textContent = cartItemCount;
                        try {
                            const shellBadge = window.parent !== window ? window.parent.document.getElementById("cartCountBadge") : null;
                            if (shellBadge) shellBadge.textContent = cartItemCount;
                        } catch (_) {}
                        if (goToCart) {
                            window.location.href = ctx + "/giohangservlet";
                        } else {
                            alert("Đã thêm " + addQty + " sản phẩm (Size " + selected.kichco + ") vào giỏ hàng thành công!");
                        }
                    } else {
                        alert(data.message || "Có lỗi xảy ra khi thêm vào giỏ hàng.");
                    }
                })
                .catch(() => {
                    alert("Không thể kết nối để cập nhật giỏ hàng. Vui lòng thử lại.");
                });
            }
            btnAddCart.onclick = () => addProductToCart(false);
            btnBuyNow.onclick = () => addProductToCart(true);
            renderAll();
            updateLodiPrintPreview();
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
            // ============ BACK-TO-TOP (đồng bộ với các trang khác) ============
            window.addEventListener("scroll", function () {
                const backTop = document.querySelector(".back-top");
                if (!backTop) return;
                backTop.style.display = window.scrollY > 300 ? "flex" : "none";
            });
            // ============ TÌM KIẾM GỢI Ý SẢN PHẨM (toàn hệ thống, bên trang Sản phẩm) ============
            // Gõ tên sản phẩm -> gợi ý ra sản phẩm bên trang "nguoidung" -> bấm vào
            // gợi ý sẽ nhảy sang trang Sản phẩm và nhấp nháy vàng đúng sản phẩm đó.
            (function () {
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
                        const keyword = removeVietnamese(this.value.trim());
                        searchResult.innerHTML = "";
                        if (keyword === "") {
                            searchResult.style.display = "none";
                            return;
                        }
                        let count = 0;
                        allProducts.forEach(function (spEl) {
                            const name = spEl.getAttribute("data-name");
                            if (name) {
                                const nameSearch = removeVietnamese(name);
                                if (nameSearch.includes(keyword)) {
                                    const item = document.createElement("div");
                                    item.className = "search-item";
                                    item.textContent = name;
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
                            searchResult.innerHTML = '<div class="search-item">Không tìm thấy sản phẩm phù hợp</div>';
                            searchResult.style.display = "block";
                        }
                    });
                    document.addEventListener("click", function (e) {
                        if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) {
                            searchResult.style.display = "none";
                        }
                    });
                }
            })();
        </script>
<script src="${pageContext.request.contextPath}/js/lodi-yeuthich.js" data-ctx="${pageContext.request.contextPath}"></script>
</body>
</html>
