<%@page contentType="text/html" pageEncoding="UTF-8" import="java.util.ArrayList, model.Banner, modeldao.BannerDAO"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%
    // Banner trang sản phẩm do admin quản lý (menu "Quản lý banner"). Lỗi DB / không có banner -> không hiện gì.
    ArrayList<Banner> __banner = new BannerDAO().getBannerHienThi(Banner.SAN_PHAM);
    request.setAttribute("listBanner", __banner);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sản phẩm - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/sosanh.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-chatbot.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baidang.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-video.css">
<style>
  .card-extra-actions{display:flex;gap:7px;margin-top:8px}
  .card .card-extra-actions .ss-add-link,.card .card-extra-actions .size-guide-card{display:inline-flex;align-items:center;justify-content:center;flex:1;width:auto;min-width:0;margin:0;padding:7px 5px;border:1px solid #e2dccd;border-radius:0;background:transparent;color:#514b3e;text-decoration:none;font:inherit;font-size:11px;line-height:1.25;cursor:pointer}
  .card .card-extra-actions .ss-add-link:hover,.card .card-extra-actions .size-guide-card:hover{border-color:#c9a227;color:#164a38}
  .card .card-extra-actions .ss-add-link[disabled]{opacity:.48;cursor:not-allowed}
</style>
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="sanpham"/></jsp:include>
<main class="container lodi-catalog-page">
  <span id="highlightParam" data-value="${fn:escapeXml(param.highlight)}" style="display:none;"></span>

  <div class="lodi-catalog-heading">
    <div>
      <span class="lodi-catalog-kicker">ARCHIVE &amp; ACCESSORIES</span>
      <h1>BỘ SƯU TẬP ÁO ĐẤU &amp; PHỤ KIỆN</h1>
    </div>
    <div class="lodi-catalog-heading-actions">
      <a href="${pageContext.request.contextPath}/phukienservlet">Phụ kiện bóng đá <span aria-hidden="true">↗</span></a>
      <%-- ChatbotServlet vẫn là luồng hỗ trợ hiện có. --%>
      <a href="${pageContext.request.contextPath}/chatbot" class="chat-cta"><span class="dot"></span>Chat với trợ lý LODI</a>
    </div>
  </div>

  <c:if test="${not empty listBanner}">
  <section class="banner banner-sp" role="region" aria-roledescription="carousel" aria-label="Banner trang sản phẩm">
    <c:forEach var="b" items="${listBanner}" varStatus="st">
    <div class="slide ${st.first ? 'active' : ''}">
      <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(b.hinhanh)}" alt="${fn:escapeXml(b.tieude)}" ${st.first ? '' : 'loading="lazy"'}>
    </div>
    </c:forEach>
    <c:if test="${fn:length(listBanner) > 1}">
    <button type="button" class="arrow prev" aria-label="Slide trước">&#10094;</button>
    <button type="button" class="arrow next" aria-label="Slide sau">&#10095;</button>
    <div class="dots"><c:forEach var="b" items="${listBanner}" varStatus="st"><button type="button" class="${st.first ? 'on' : ''}" aria-label="Slide ${st.count}"></button></c:forEach></div>
    <div class="progress"><i></i></div>
    </c:if>
  </section>
  </c:if>

  <c:if test="${not empty success}">
    <div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div>${success}</div></div>
  </c:if>

  <div class="chips" id="categoryFilter">
    <a href="javascript:void(0)" class="category-btn active" data-danhmuc="all">Tất cả</a>
    <a href="javascript:void(0)" class="category-btn" data-danhmuc="Áo ĐTQG">Áo ĐTQG</a>
    <a href="javascript:void(0)" class="category-btn" data-danhmuc="Áo CLB">Áo CLB</a>
    <a href="javascript:void(0)" class="category-btn" data-danhmuc="Áo Retro ĐTQG &amp; CLB">Áo Retro ĐTQG &amp; CLB</a>
    <a href="${pageContext.request.contextPath}/magiamgiaservlet">Mã giảm giá</a>
  </div>

  <div class="product-sort-bar">
    <label for="productSort">Sắp xếp sản phẩm</label>
    <select id="productSort" aria-label="Sắp xếp danh sách sản phẩm">
      <option value="default">Thứ tự mặc định</option>
      <option value="price-asc">Giá: thấp đến cao</option>
      <option value="price-desc">Giá: cao đến thấp</option>
    </select>
  </div>

  <div class="grid" id="productGrid">
    <c:forEach var="sp" items="${listsp}">
      <c:set var="searchSizeSuffix" value="-${sp.kichco}"/>
      <c:set var="searchBaseCode" value="${fn:endsWith(sp.masanpham, searchSizeSuffix) ? fn:substring(sp.masanpham, 0, fn:length(sp.masanpham) - fn:length(searchSizeSuffix)) : sp.masanpham}"/>
      <c:set var="isTopFavoriteSuggestion" value="false"/>
      <c:forEach var="topSuggestion" items="${topYeuThich}">
        <c:if test="${topSuggestion.magoc == searchBaseCode}"><c:set var="isTopFavoriteSuggestion" value="true"/></c:if>
      </c:forEach>
      <div class="card product-card ${sp.trangthai=='0'?'disabled-card':''}" data-name="${fn:escapeXml(sp.tensanpham)}" data-danhmuc="${fn:escapeXml(sp.danhmuc)}" data-price="${sp.giasanpham}" data-flash="${sp.flash}" data-top-favorite="${isTopFavoriteSuggestion}">
        <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="thumb">
          <c:choose>
            <c:when test="${sp.trangthai == '0'}"><span class="tag out">NGỪNG BÁN</span></c:when>
            <c:when test="${sp.soluongsanpham <= 0}"><span class="tag out">HẾT HÀNG</span></c:when>
            <c:otherwise><span class="tag">AUTHENTIC</span></c:otherwise>
          </c:choose>
          <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png')}" alt="${fn:escapeXml(sp.tensanpham)}">
        </a>
        <button type="button" class="fav-btn" data-masanpham="${fn:escapeXml(sp.masanpham)}" aria-label="Yêu thích" title="Thêm vào danh sách yêu thích">&#9829;</button>
        <div class="info">
          <h3><a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}"><c:out value="${sp.tensanpham}"/></a></h3>
          <div class="sub">
            <c:if test="${not empty sp.danhmuc}"><c:out value="${sp.danhmuc}"/> · </c:if>Mã:
            <c:set var="sizeSuffix" value="-${sp.kichco}"/>
            <c:out value="${fn:endsWith(sp.masanpham, sizeSuffix) ? fn:substring(sp.masanpham, 0, fn:length(sp.masanpham) - fn:length(sizeSuffix)) : sp.masanpham}"/>
          </div>
          <div class="price ${sp.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${sp.giasanpham}" pattern="#,###"/>đ<c:if test="${sp.flash}"><span class="old-price"><fmt:formatNumber value="${sp.giagoc}" pattern="#,###"/>đ</span><span class="flash-pill">-${sp.phantramflash}%</span></c:if></div>
          <c:choose>
            <c:when test="${sp.soluongsanpham > 0 && sp.trangthai=='1'}"><span class="stock in">Còn hàng</span></c:when>
            <c:when test="${sp.soluongsanpham == 0}"><span class="stock out">Hết hàng</span></c:when>
            <c:otherwise><span class="stock off">Ngừng bán</span></c:otherwise>
          </c:choose>
          <%-- Mỗi card là 1 sản phẩm đại diện theo tên/size. "Thêm vào giỏ" thêm thẳng size đang hiển thị;
               muốn đổi size thì bấm "Chi tiết". --%>
          <div class="actions">
            <button type="button" class="btn add-to-cart-btn"
                    data-masanpham="${fn:escapeXml(sp.masanpham)}"
                    data-gia="${sp.giasanpham}"
                    data-kichco="${fn:escapeXml(sp.kichco)}"
                    data-trangthai="${sp.soluongsanpham==0?'Hết hàng':(sp.trangthai!='1'?'Ngừng bán':'')}"
                    ${(sp.trangthai!='1' || sp.soluongsanpham==0)?'disabled':''}>Thêm vào giỏ</button>
            <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="btn dark">Chi tiết</a>
          </div>
          <div class="card-extra-actions">
            <button type="button" class="ss-add-link ss-add-btn" data-ma="${fn:escapeXml(sp.masanpham)}" ${sp.trangthai=='0' ? 'disabled title="Sản phẩm đã ngừng bán"' : ''}>&#8644; So sánh</button>
            <a class="size-guide-card" href="${pageContext.request.contextPath}/view/bangsize.jsp">📏 Hướng dẫn size</a>
          </div>
        </div>
      </div>
    </c:forEach>
    <c:if test="${empty listsp}"><p class="grid-empty">Hiện chưa có sản phẩm nào.</p></c:if>
  </div>
  <%-- ===== BÀI VIẾT GIỚI THIỆU: bài admin chọn hiện ở trang sản phẩm (admin: Quản lý bài đăng) ===== --%>
  <%
      request.setAttribute("dsBaiDang", new modeldao.BaiDangDAO().getTrangSanPham(6));
      request.setAttribute("bdTieuDe", "Bài viết giới thiệu");
      request.setAttribute("bdPhu", "TÌM HIỂU THÊM VỀ SẢN PHẨM");
      request.setAttribute("bdXemTatCa", Boolean.TRUE);
  %>
  <jsp:include page="_baidang_khoi.jsp"/>
  <%-- ===== VIDEO GIỚI THIỆU: video admin chọn hiện ở đây (admin: Video giới thiệu). Không có video nào thì khối tự ẩn ===== --%>
  <%
      request.setAttribute("dsVideo", new modeldao.VideoGioiThieuDAO().getTrangSanPham(6));
      request.setAttribute("vdTieuDe", "Video giới thiệu sản phẩm");
      request.setAttribute("vdPhu", "XEM NHANH TRƯỚC KHI MUA");
      request.setAttribute("vdXemTatCa", Boolean.TRUE);
  %>
  <jsp:include page="_video_khoi.jsp"/>
</main>

<jsp:include page="_sosanh_bar.jsp"/>
<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script src="${pageContext.request.contextPath}/js/lodi-slideshow.js"></script>
<script>
            // "Thêm vào giỏ hàng" ở trang người dùng: nếu chưa đăng nhập thì
            // báo cần đăng nhập trước, không chuyển trang. Nếu đã đăng nhập
            // rồi thì mới chuyển sang trang chi tiết sản phẩm để chọn size
            // trước khi thêm vào giỏ ở đó.
            const daDangNhap = ${not empty sessionScope.user ? 'true' : 'false'};
            const cartCountBadgeNguoiDung = document.querySelector(".cart-count");
            document.querySelectorAll(".add-to-cart-btn").forEach(btn => {
                btn.addEventListener("click", function () {
                    if (this.hasAttribute("disabled")) return;
                    if (!daDangNhap) {
                        alert("Bạn cần đăng nhập trước khi thêm vào giỏ hàng!");
                        window.location.href = "${pageContext.request.contextPath}/view/dangnhap.jsp";
                        return;
                    }
                    const thisBtn = this;
                    thisBtn.disabled = true;
                    const fd = new URLSearchParams();
                    fd.append("action", "addToCart");
                    fd.append("masanpham", thisBtn.dataset.masanpham);
                    fd.append("giasanpham", thisBtn.dataset.gia);
                    fd.append("kichco", thisBtn.dataset.kichco);
                    fd.append("soluong", 1);
                    fd.append("trangthai", thisBtn.dataset.trangthai || "");
                    fetch("${pageContext.request.contextPath}/nguoidungservlet", {
                        method: "POST",
                        headers: {"Content-Type": "application/x-www-form-urlencoded"},
                        body: fd
                    })
                    .then(r => r.json())
                    .then(data => {
                        thisBtn.disabled = false;
                        if (data.success) {
                            if (cartCountBadgeNguoiDung) {
                                cartCountBadgeNguoiDung.textContent = (parseInt(cartCountBadgeNguoiDung.textContent) || 0) + 1;
                            }
                            alert("Đã thêm sản phẩm vào giỏ hàng thành công!");
                        } else {
                            alert(data.message || "Có lỗi xảy ra khi thêm vào giỏ hàng.");
                        }
                    })
                    .catch(() => {
                        thisBtn.disabled = false;
                        alert("Có lỗi xảy ra khi thêm vào giỏ hàng, vui lòng thử lại.");
                    });
                });
            });
            const searchInput = document.getElementById("searchInput");
            const searchResult = document.getElementById("searchResult");
            const products = document.querySelectorAll(".product-card");

            // ==== Lọc sản phẩm theo danh mục ====
            // FIX: bỏ lọc theo kích cỡ vì mỗi card giờ là 1 sản phẩm gộp
            // nhiều size, chọn size chuyển sang làm ở trang chi tiết.
            const categoryButtons = document.querySelectorAll("#categoryFilter .category-btn");
            const productGrid = document.getElementById("productGrid");
            const productSort = document.getElementById("productSort");
            const productCards = Array.from(productGrid.querySelectorAll(".product-card"));
            const originalProductOrder = new Map(productCards.map((product, index) => [product, index]));

            let currentDanhmuc = "all";

            function applyProductSort() {
                const sort = productSort.value;
                const sorted = productCards.slice().sort((a, b) => {
                    if (sort === "price-asc") {
                        return Number(a.dataset.price) - Number(b.dataset.price);
                    }
                    if (sort === "price-desc") {
                        return Number(b.dataset.price) - Number(a.dataset.price);
                    }
                    return originalProductOrder.get(a) - originalProductOrder.get(b);
                });
                sorted.forEach(product => productGrid.appendChild(product));
            }

            productSort.addEventListener("change", applyProductSort);

            function applyFilter() {
                products.forEach(product => {
                    const matchDanhmuc = currentDanhmuc === "all" || product.getAttribute("data-danhmuc") === currentDanhmuc;
                    product.style.display = matchDanhmuc ? "" : "none";
                });
            }

            categoryButtons.forEach(btn => {
                btn.addEventListener("click", function () {
                    categoryButtons.forEach(b => b.classList.remove("active"));
                    this.classList.add("active");
                    currentDanhmuc = this.getAttribute("data-danhmuc");
                    applyFilter();
                });
            });
            // ==== Hết phần lọc danh mục ====

            function removeVietnamese(str){
                return str
                .normalize("NFD")
                .replace(/[\u0300-\u036f]/g,"")
                .toLowerCase();
            }
            searchInput.addEventListener("keyup",function(){
                let keyword = removeVietnamese(this.value.trim());
                searchResult.innerHTML="";
                const matchingProducts = Array.from(products).filter(product => {
                    const name = product.getAttribute("data-name");
                    return name && removeVietnamese(name).includes(keyword);
                });
                const flashProducts = matchingProducts.filter(product => product.dataset.flash === "true");
                const topFavoriteProducts = matchingProducts.filter(product => product.dataset.topFavorite === "true");
                const nonFlashTopFavorites = topFavoriteProducts.filter(product => product.dataset.flash !== "true");
                const suggestionGroups = [];
                if (flashProducts.length) suggestionGroups.push({title: "FLASH SALE", products: flashProducts});
                if (nonFlashTopFavorites.length) suggestionGroups.push({title: "TOP YÊU THÍCH", products: nonFlashTopFavorites});
                if (!suggestionGroups.length && matchingProducts.length) suggestionGroups.push({title: "", products: matchingProducts});
                let count=0;
                suggestionGroups.forEach((group, groupIndex)=>{
                    if (groupIndex > 0) {
                        const divider = document.createElement("div");
                        divider.className = "search-suggestion-divider";
                        divider.innerHTML = '<span></span><b>' + group.title + '</b><span></span>';
                        searchResult.appendChild(divider);
                    } else if (group.title) {
                        const heading = document.createElement("div");
                        heading.className = "search-suggestion-heading";
                        heading.textContent = group.title;
                        searchResult.appendChild(heading);
                    }
                    group.products.forEach(product=>{
                    let name = product.getAttribute("data-name");
                    if(name){
                            let item=document.createElement("div");
                            item.className="search-item search-product";
                            const imageSource = product.querySelector(".thumb img");
                            const productPrice = product.querySelector(".price");
                            if (imageSource) {
                                const image = document.createElement("img");
                                image.className = "search-product-image";
                                image.src = imageSource.currentSrc || imageSource.src;
                                image.alt = "";
                                item.appendChild(image);
                            }
                            const details = document.createElement("span");
                            details.className = "search-product-details";
                            const title = document.createElement("span");
                            title.className = "search-product-name";
                            title.textContent = name;
                            details.appendChild(title);
                            if (productPrice) {
                                const price = document.createElement("span");
                                price.className = "search-product-price";
                                price.innerHTML = productPrice.innerHTML;
                                details.appendChild(price);
                            }
                            item.appendChild(details);
                            item.onclick = function () {
                            searchInput.value = name;
                            searchResult.style.display = "none";
                            product.scrollIntoView({
                                behavior: "smooth",
                                block: "center"
                            });
                            // Xóa highlight cũ
                            document.querySelectorAll(".product-highlight").forEach(el=>{
                                el.classList.remove("product-highlight");
                            });
                            // Reset animation
                            void product.offsetWidth;
                            product.style.animation = "none";
                            product.offsetHeight;
                            product.style.animation = "";
                            product.classList.remove("product-highlight");
                            product.offsetHeight;
                            product.classList.add("product-highlight");
                        };
                            searchResult.appendChild(item);
                            count++;
                    }
                    });
                });
                if(count>0){
                    searchResult.style.display="block";
                }else{
                    searchResult.innerHTML=
                    `<div class="search-item">
                        Không tìm thấy sản phẩm
                    </div>`;
                    searchResult.style.display="block";
                }
            });
            searchInput.addEventListener("focus", function () {
                this.dispatchEvent(new Event("keyup"));
            });

            // Nếu người dùng tìm kiếm từ trang chủ (có truyền ?keyword=...),
            // tự động chạy tìm kiếm và hiện kết quả ngay khi vào trang.
            if(searchInput.value.trim() !== ""){
                searchInput.dispatchEvent(new Event("keyup"));
                searchInput.focus();
            }

            // Nếu được điều hướng từ ô tìm kiếm ở trang Đơn hàng / Giỏ hàng
            // (có truyền ?highlight=...), tự động cuộn tới và nhấp nháy vàng
            // đúng sản phẩm đó.
            const highlightEl = document.getElementById("highlightParam");
            const highlightParam = highlightEl ? highlightEl.getAttribute("data-value") : "";
            if(highlightParam && highlightParam.trim() !== ""){
                let target = null;
                let targetKeyword = removeVietnamese(highlightParam.trim());
                products.forEach(function(p){
                    if(!target){
                        let n = p.getAttribute("data-name");
                        if(n && removeVietnamese(n) === targetKeyword){
                            target = p;
                        }
                    }
                });
                if(!target){
                    products.forEach(function(p){
                        if(!target){
                            let n = p.getAttribute("data-name");
                            if(n && removeVietnamese(n).includes(targetKeyword)){
                                target = p;
                            }
                        }
                    });
                }
                if(target){
                    setTimeout(function(){
                        target.scrollIntoView({behavior:"smooth", block:"center"});
                        document.querySelectorAll(".product-highlight").forEach(function(el){
                            el.classList.remove("product-highlight");
                        });
                        void target.offsetWidth;
                        target.style.animation = "none";
                        target.offsetHeight;
                        target.style.animation = "";
                        target.classList.remove("product-highlight");
                        target.offsetHeight;
                        target.classList.add("product-highlight");
                    }, 300);
                }
            }

            const userMenu = document.getElementById("userMenu");
            if(userMenu){
                userMenu.addEventListener("click",function(e){
                    e.stopPropagation();
                    this.classList.toggle("active");
                });
                document.addEventListener("click",function(){
                    userMenu.classList.remove("active");
                });
            }
        </script>
<script>
window.addEventListener("scroll",function(){var b=document.querySelector(".back-top");if(b){b.style.display=window.scrollY>300?"flex":"none";}});
</script>
<script src="${pageContext.request.contextPath}/js/lodi-yeuthich.js" data-ctx="${pageContext.request.contextPath}"></script>
</body>
</html>
