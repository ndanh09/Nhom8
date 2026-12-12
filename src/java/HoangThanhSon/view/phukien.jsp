<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Phụ kiện - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-chatbot.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="phukien"/></jsp:include>
<main class="container">
  <span id="highlightParam" data-value="${fn:escapeXml(param.highlight)}" style="display:none;"></span>

  <div class="page-head page-head-chat">
    <h2 class="section-title">Phụ kiện bóng đá<small>CHÍNH HÃNG</small></h2>
    <%-- Nút mở màn hình chatbot riêng (ChatbotServlet -> view/chatbot.jsp) --%>
    <a href="${pageContext.request.contextPath}/chatbot" class="chat-cta" title="Hỏi trợ lý LODI về giá, đơn hàng..."><span class="dot"></span>Chat với trợ lý LODI</a>
  </div>

  <div class="chips accessory-category-filter" id="categoryFilter">
    <a href="javascript:void(0)" class="category-btn active" data-danhmuc="all">Tất cả</a>
    <c:forEach var="l" items="${dsLoai}">
      <a href="javascript:void(0)" class="category-btn" data-danhmuc="${fn:escapeXml(l)}"><c:out value="${l}"/></a>
    </c:forEach>
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Áo đấu</a>
    <a href="${pageContext.request.contextPath}/magiamgiaservlet">Mã giảm giá</a>
  </div>

  <div class="grid" id="productGrid">
    <c:forEach var="sp" items="${listpk}">
      <div class="card product-card ${sp.trangthai=='0'?'disabled-card':''}" data-name="${fn:escapeXml(sp.tensanpham)}" data-danhmuc="${fn:escapeXml(sp.loai)}">
        <a href="${pageContext.request.contextPath}/chitietphukien?ma=${fn:escapeXml(sp.masanpham)}" class="thumb">
          <c:choose>
            <c:when test="${sp.trangthai == '0'}"><span class="tag out">NGỪNG BÁN</span></c:when>
            <c:when test="${sp.soluongsanpham <= 0}"><span class="tag out">HẾT HÀNG</span></c:when>
            <c:otherwise><span class="tag">CHÍNH HÃNG</span></c:otherwise>
          </c:choose>
          <img src="${pageContext.request.contextPath}/image/${not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png'}" alt="${fn:escapeXml(sp.tensanpham)}">
        </a>
        <div class="info">
          <h3><a href="${pageContext.request.contextPath}/chitietphukien?ma=${fn:escapeXml(sp.masanpham)}"><c:out value="${sp.tensanpham}"/></a></h3>
          <div class="sub">
            <c:if test="${not empty sp.loai}"><c:out value="${sp.loai}"/> · </c:if><c:if test="${not empty sp.thuonghieu}"><c:out value="${sp.thuonghieu}"/> · </c:if>Mã: <c:out value="${sp.masanpham}"/>
          </div>
          <div class="price"><fmt:formatNumber value="${sp.giasanpham}" pattern="#,###"/>đ</div>
          <c:choose>
            <c:when test="${sp.soluongsanpham > 0 && sp.soluongsanpham <= 5 && sp.trangthai=='1'}"><span class="stock in">Chỉ còn ${sp.soluongsanpham}</span></c:when>
            <c:when test="${sp.soluongsanpham > 0 && sp.trangthai=='1'}"><span class="stock in">Còn hàng</span></c:when>
            <c:when test="${sp.soluongsanpham <= 0}"><span class="stock out">Hết hàng</span></c:when>
            <c:otherwise><span class="stock off">Ngừng bán</span></c:otherwise>
          </c:choose>
          <%-- Phụ kiện không có size: "Thêm vào giỏ" thêm thẳng 1 sản phẩm (size FREE). --%>
          <div class="actions">
            <button type="button" class="btn add-to-cart-btn"
                    data-masanpham="${fn:escapeXml(sp.masanpham)}"
                    data-gia="${sp.giasanpham}"
                    data-kichco="${fn:escapeXml(sp.kichco)}"
                    data-trangthai="${sp.soluongsanpham<=0?'Hết hàng':(sp.trangthai!='1'?'Ngừng bán':'')}"
                    ${(sp.trangthai!='1' || sp.soluongsanpham<=0)?'disabled':''}>Thêm vào giỏ</button>
            <a href="${pageContext.request.contextPath}/chitietphukien?ma=${fn:escapeXml(sp.masanpham)}" class="btn dark">Chi tiết</a>
          </div>
        </div>
      </div>
    </c:forEach>
    <c:if test="${empty listpk}"><p class="grid-empty">Hiện chưa có phụ kiện nào.</p></c:if>
  </div>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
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

            let currentDanhmuc = "all";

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
                if(keyword===""){
                    searchResult.style.display="none";
                    return;
                }
                let count=0;
                products.forEach(product=>{
                    let name = product.getAttribute("data-name");
                    if(name){
                        let nameSearch = removeVietnamese(name);
                        if(nameSearch.includes(keyword)){
                            let item=document.createElement("div");
                            item.className="search-item";
                            item.innerHTML=name;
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
                    }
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
</body>
</html>
