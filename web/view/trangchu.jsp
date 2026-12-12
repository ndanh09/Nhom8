<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.*, model.nguoidung, modeldao.nguoidungdao, model.Banner, modeldao.BannerDAO, model.SanPhamYeuThich, modeldao.YeuThichDAO, model.FlashSale, modeldao.FlashSaleDAO"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<%
    nguoidungdao __dao = new nguoidungdao();
    ArrayList<nguoidung> __allsp = __dao.sp();

    // Gom các size về 1 dòng đại diện / 1 tên sản phẩm. FIX: trước đây luôn
    // lấy dòng (size) ĐẦU TIÊN gặp trong DB làm đại diện, bất kể còn hàng
    // hay không -> nếu size đầu tiên đó hết hàng thì card báo "HẾT HÀNG"
    // dù các size khác vẫn còn. Nay ưu tiên chọn 1 size CÒN HÀNG làm đại
    // diện (nếu có), chỉ khi TẤT CẢ size đều hết/ngừng bán mới giữ đại diện
    // là 1 dòng hết hàng để hiển thị đúng "HẾT HÀNG".
    LinkedHashMap<String, nguoidung> __unique = new LinkedHashMap<String, nguoidung>();
    for (nguoidung __sp : __allsp) {
        String __ten = __sp.getTensanpham();
        boolean __conHang = "1".equals(__sp.getTrangthai()) && __sp.getSoluongsanpham() > 0;
        nguoidung __daCo = __unique.get(__ten);
        if (__daCo == null) {
            __unique.put(__ten, __sp);
        } else {
            boolean __daCoConHang = "1".equals(__daCo.getTrangthai()) && __daCo.getSoluongsanpham() > 0;
            // Chỉ thay đại diện nếu đại diện hiện tại đang hết hàng còn size
            // này lại còn hàng (nâng cấp đại diện lên size còn hàng).
            if (!__daCoConHang && __conHang) {
                __unique.put(__ten, __sp);
            }
        }
    }
    ArrayList<nguoidung> __listNoiBat = new ArrayList<nguoidung>(__unique.values());
    request.setAttribute("listsp", new ArrayList<nguoidung>(__unique.values()));
    if (__listNoiBat.size() > 25) {
        __listNoiBat = new ArrayList<nguoidung>(__listNoiBat.subList(0, 14));
    }
    request.setAttribute("listNoiBat", __listNoiBat);

    // FLASH SALE: chương trình đang chạy + sản phẩm đang giảm giá (giá sau giảm đã được nguoidungdao áp dụng ở server).
    FlashSale __flashCT = new FlashSaleDAO().layChuongTrinhNoiBat();
    ArrayList<nguoidung> __flashSp = new ArrayList<nguoidung>();
    if (__flashCT != null) {
        for (nguoidung __sp : __unique.values()) {
            if (__sp.isFlash() && "1".equals(__sp.getTrangthai()) && __sp.getSoluongsanpham() > 0) {
                __flashSp.add(__sp);
            }
        }
        java.util.Collections.sort(__flashSp, new java.util.Comparator<nguoidung>() {
            public int compare(nguoidung a, nguoidung b) { return b.getPhantramflash() - a.getPhantramflash(); }
        });
    }
    int __flashTong = __flashSp.size();
    int __flashMax = __flashTong > 0 ? __flashSp.get(0).getPhantramflash() : 0;
    if (__flashSp.size() > 8) {
        __flashSp = new ArrayList<nguoidung>(__flashSp.subList(0, 8));
    }
    request.setAttribute("flashCT", __flashCT);
    request.setAttribute("listFlash", __flashSp);
    request.setAttribute("flashTong", __flashTong);
    request.setAttribute("flashMax", __flashMax);

    // Banner trang chủ do admin quản lý (menu "Quản lý banner"). null = lỗi DB (vd: chưa chạy
    // migration_banner.sql) -> bên dưới dùng lại bộ banner mặc định cũ để trang không bị trống.
    ArrayList<Banner> __banner = new BannerDAO().getBannerHienThi(Banner.TRANG_CHU);
    request.setAttribute("bannerLoi", __banner == null);
    request.setAttribute("listBanner", __banner);

    // Top áo yêu thích (xếp hạng + ghim/ẩn do quản lý). DAO không ném lỗi: chưa chạy migration_yeuthich.sql
    // thì danh sách rỗng và mục Top tự ẩn.
    ArrayList<SanPhamYeuThich> __topYT = new YeuThichDAO().layTopHienThi();
    request.setAttribute("listTopYT", __topYT);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Trang chủ - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css?v=20261213-home-flash-subtitle-5px">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-card-hover.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-flashsale.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baidang.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-video.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-home.css?v=20261213-home-flash-muted-warm-green">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="home"/></jsp:include>
<main class="container rt-home home-page">
  <%-- ===== HERO kiểu LODI SPORT: cột chữ xanh rêu bên trái, slideshow banner (admin quản lý) bên phải ===== --%>
  <section class="rt-hero home-hero">
    <div class="rt-hero-copy">
      <div>
        <div class="inline-flex items-center gap-2 bg-cream/10 px-3 py-1 rounded-full font-mono text-[10.5px] tracking-widest uppercase text-brassSoft mb-6">NO. 06 &nbsp;·&nbsp; THE TERRACE ISSUE</div>
        <h1 class="font-display-italic text-6xl sm:text-7xl xl:text-[80px] leading-[0.88] tracking-tight mb-6">KHÔNG CHỈ<br>LÀ MỘT<br>CHIẾC ÁO.</h1>
        <p class="text-lg font-medium text-cream mb-3">Một thời bóng đá. Một chất riêng.</p>
        <p class="text-sm text-cream/80 max-w-sm leading-relaxed mb-8">Những thiết kế kinh điển của thập niên 90–2000. Được tuyển chọn và tái hiện tỉ mỉ cho thế hệ đường phố hôm nay.</p>
      </div>
      <div class="rt-hero-cta flex flex-wrap items-center gap-5 pt-4">
        <a class="btn v-btn bg-brassTint hover:bg-brassSoft text-ink font-semibold text-xs uppercase tracking-wider px-5 py-3.5 inline-flex items-center gap-2 shadow-sm" href="${pageContext.request.contextPath}/nguoidungservlet">
          <span>KHÁM PHÁ ARCHIVE</span><span class="font-mono" aria-hidden="true">&#8599;</span>
        </a>
        <div>
          <div class="font-display-bold text-lg leading-none text-cream">1990 — 2009</div>
          <div class="font-mono text-[10px] tracking-wider uppercase text-cream/65 mt-1">SELECTED · KIT ARCHIVE</div>
        </div>
      </div>
    </div>
    <div class="rt-hero-media home-hero-media">
  <!-- ===== BANNER SLIDESHOW: dữ liệu từ bảng banner (admin: Quản lý banner), hiệu ứng ở js/lodi-slideshow.js ===== -->
  <c:choose>
  <c:when test="${not bannerLoi}">
  <c:if test="${not empty listBanner}">
  <section class="banner" role="region" aria-roledescription="carousel" aria-label="Banner trang chủ">
    <c:forEach var="b" items="${listBanner}" varStatus="st">
    <div class="slide ${st.first ? 'active' : ''}">
      <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(b.hinhanh)}" alt="${fn:escapeXml(b.tieude)}" ${st.first ? '' : 'loading="lazy"'}>
      <c:if test="${not empty b.nhan or not empty b.tieude or not empty b.mota or (not empty b.nuttext and not empty b.lienket)}">
      <div class="caption">
        <c:if test="${not empty b.nhan}"><span class="eyebrow"><c:out value="${b.nhan}"/></span></c:if>
        <c:if test="${not empty b.tieude}"><h2><c:out value="${b.tieude}"/></h2></c:if>
        <c:if test="${not empty b.mota}"><p><c:out value="${b.mota}"/></p></c:if>
        <c:if test="${not empty b.nuttext and not empty b.lienket}"><a href="${b.lienketNgoai ? '' : pageContext.request.contextPath}${b.lienketNgoai ? '' : '/'}${fn:escapeXml(b.lienket)}"<c:if test="${b.lienketNgoai}"> target="_blank" rel="noopener"</c:if>><c:out value="${b.nuttext}"/></a></c:if>
      </div>
      </c:if>
    </div>
    </c:forEach>
    <c:if test="${fn:length(listBanner) > 1}">
    <button type="button" class="arrow prev" aria-label="Slide trước">&#10094;</button>
    <button type="button" class="arrow next" aria-label="Slide sau">&#10095;</button>
    <div class="dots"><c:forEach var="b" items="${listBanner}" varStatus="st"><button type="button" class="${st.first ? 'on' : ''}" aria-label="Slide ${st.count}"></button></c:forEach></div>
    <div class="progress"><i></i></div>
    </c:if>
    <div class="rt-hero-lookbook-stamp bg-cream/90 backdrop-blur-sm v-border rounded-full px-3.5 py-1.5 font-mono text-[10px] uppercase tracking-wider text-ink">HANOI TERRACE · 35MM FILM</div>
  </section>
  </c:if>
  </c:when>
  <c:otherwise>
  <!-- ===== BANNER SLIDESHOW (giữ nguyên như LODI): mỗi giải đấu 1 slide, hiệu ứng xử lý trong js/lodi-slideshow.js ===== -->
  <section class="banner" role="region" aria-roledescription="carousel" aria-label="Banner các giải đấu">
    <div class="slide active">
      <img src="${pageContext.request.contextPath}/image/banner-laliga.jpg" alt="Áo đấu Real Madrid, FC Barcelona - La Liga">
      <div class="caption"><span class="eyebrow">LA LIGA · 2026-27</span><h2>Real Madrid · Barcelona</h2><p>Real Madrid sân nhà, sân khách cùng FC Barcelona - 4 mẫu áo đấu của bóng đá Tây Ban Nha.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">XEM LA LIGA</a></div>
    </div>
    <div class="slide">
      <img src="${pageContext.request.contextPath}/image/banner-premier.jpg" alt="Áo đấu Manchester United, Manchester City - Premier League" loading="lazy">
      <div class="caption"><span class="eyebrow">PREMIER LEAGUE · 2026-27</span><h2>Man United · Man City</h2><p>Quỷ đỏ Manchester United cùng Manchester City và Arsenal - 6 mẫu áo đấu Ngoại hạng Anh.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">XEM PREMIER LEAGUE</a></div>
    </div>
    <div class="slide">
      <img src="${pageContext.request.contextPath}/image/banner-seriea.jpg" alt="Áo đấu AC Milan, Inter Milan, Juventus - Serie A" loading="lazy">
      <div class="caption"><span class="eyebrow">SERIE A · 2026-27</span><h2>AC Milan · Inter · Juventus</h2><p>Những ông lớn của bóng đá Ý - 6 mẫu áo đấu Serie A mùa giải mới.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">XEM SERIE A</a></div>
    </div>
    <div class="slide">
      <img src="${pageContext.request.contextPath}/image/banner-bundes.jpg" alt="Áo đấu Bayern Munich, Borussia Dortmund - Bundesliga" loading="lazy">
      <div class="caption"><span class="eyebrow">BUNDESLIGA · 2026-27</span><h2>Bayern · Dortmund</h2><p>Bayern Munich và Borussia Dortmund - 4 mẫu áo đấu Bundesliga mùa giải mới.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">XEM BUNDESLIGA</a></div>
    </div>
    <div class="slide">
      <img src="${pageContext.request.contextPath}/image/banner-ligue1.jpg" alt="Áo đấu Paris Saint-Germain - Ligue 1" loading="lazy">
      <div class="caption"><span class="eyebrow">LIGUE 1 · 2026-27</span><h2>Paris Saint-Germain</h2><p>Sân nhà và sân khách của PSG - 2 mẫu áo đấu Ligue 1 mùa giải mới.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">XEM LIGUE 1</a></div>
    </div>
    <button type="button" class="arrow prev" aria-label="Slide trước">&#10094;</button>
    <button type="button" class="arrow next" aria-label="Slide sau">&#10095;</button>
    <div class="dots"><button type="button" class="on" aria-label="Slide 1"></button><button type="button" aria-label="Slide 2"></button><button type="button" aria-label="Slide 3"></button><button type="button" aria-label="Slide 4"></button><button type="button" aria-label="Slide 5"></button></div>
    <div class="progress"><i></i></div>
    <div class="rt-hero-lookbook-stamp bg-cream/90 backdrop-blur-sm v-border rounded-full px-3.5 py-1.5 font-mono text-[10px] uppercase tracking-wider text-ink">HANOI TERRACE · 35MM FILM</div>
  </section>
  </c:otherwise>
  </c:choose>
    <div class="rt-hero-caption"><span>LOOKBOOK 006 / MATCHDAY TO EVERYDAY</span><span>01 — 04 &#8599;</span></div>
    </div>
  </section>

  <%-- FLASH DROP dùng chương trình và thời gian thật từ hệ thống --%>
  <c:if test="${not empty flashCT}">
    <a class="flash-banner" href="${pageContext.request.contextPath}/flashsale?ma=${flashCT.maflash}">
      <span class="fb-title">FLASH<br>DROP</span>
      <span class="fb-text">
        <b><c:out value="${flashCT.tenchuongtrinh}"/></b>
        <small><c:if test="${not empty flashCT.mota}"><c:out value="${flashCT.mota}"/> · </c:if>Ưu đãi đang diễn ra · giảm đến ${flashMax > flashCT.phantram ? flashMax : flashCT.phantram}%</small>
      </span>
      <span class="fb-count" data-giay="${flashCT.conLaiGiay}">
        <span class="fb-count-label">KẾT THÚC SAU</span>
        <span class="fb-clock"><b class="fb-h">00</b><span aria-hidden="true">:</span><b class="fb-m">00</b><span aria-hidden="true">:</span><b class="fb-s">00</b></span>
      </span>
      <span class="fb-go">SĂN DROP NGAY &#8599;</span>
    </a>
  </c:if>
  <c:if test="${not empty flashCT}">
    <div class="home-flash-divider" aria-hidden="true"></div>
  </c:if>

  <nav class="chips home-collections" aria-label="Danh mục sản phẩm">
    <a class="active" aria-current="page" href="${pageContext.request.contextPath}/nguoidungservlet">Tất cả</a>
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Áo CLB</a>
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Áo ĐTQG</a>
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Thập niên 90s</a>
    <a href="${pageContext.request.contextPath}/nguoidungservlet">Thập niên 2000s</a>
  </nav>

  <%-- ===== FLASH SALE: chương trình đang chạy (admin: Quản lý Flash Sale). Giá hiển thị là giá thật, giỏ hàng + thanh toán tính đúng giá này ===== --%>
  <c:if test="${not empty flashCT and not empty listFlash}">
    <section class="flash-section" id="flashsale">
      <div class="flash-head">
        <div class="flash-home-heading">
          <div class="flash-home-program"><span class="flash-home-bolt">ϟ</span><c:out value="${flashCT.tenchuongtrinh}"/></div>
          <div class="flash-title"><a href="${pageContext.request.contextPath}/flashsale?ma=${flashCT.maflash}">FLASH SALE</a>
            <small>Giảm đến <b class="flash-home-percent">${flashMax}%</b><c:if test="${not empty flashCT.mota}"> &middot; <c:out value="${flashCT.mota}"/></c:if></small>
          </div>
        </div>
        <div class="lodi-flash-timer-wrap" data-giay="${flashCT.conLaiGiay}">
          <div class="lodi-timer-side"><span class="lodi-timer-label">KẾT THÚC SAU</span></div>
          <div class="lodi-flip-clock">
            <div class="lodi-flip-group"><div class="lodi-flip-card" id="fcH" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">GIỜ</span></div>
            <span class="lodi-flip-sep">:</span>
            <div class="lodi-flip-group"><div class="lodi-flip-card" id="fcM" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">PHÚT</span></div>
            <span class="lodi-flip-sep">:</span>
            <div class="lodi-flip-group"><div class="lodi-flip-card is-seconds" id="fcS" data-val="00"><div class="flap-top"><span>00</span></div><div class="flap-bottom"><span>00</span></div><div class="flap-hinge"></div></div><span class="lodi-flip-caption">GIÂY</span></div>
          </div>
        </div>
      </div>
      <div class="grid">
        <c:forEach var="sp" items="${listFlash}">
          <div class="card">
            <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${sp.masanpham}" class="thumb">
              <span class="tag" style="background:#b3261e;color:#fff">-${sp.phantramflash}%</span>
              <img src="${pageContext.request.contextPath}/image/${not empty sp.hinhanh ? sp.hinhanh : 'default-prod.png'}" alt="${fn:escapeXml(sp.tensanpham)}">
            </a>
            <button type="button" class="fav-btn" data-masanpham="${sp.masanpham}" aria-label="Yêu thích" title="Thêm vào danh sách yêu thích">&#9829;</button>
            <div class="info">
              <h3><a href="${pageContext.request.contextPath}/chitietsanpham?ma=${sp.masanpham}">${sp.tensanpham}</a></h3>
              <div class="sub">${not empty sp.danhmuc ? sp.danhmuc : 'Authentic'} · 2026-27</div>
              <div class="price ${sp.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${sp.giasanpham}" type="number" groupingUsed="true"/>đ<c:if test="${sp.flash}"><span class="old-price"><fmt:formatNumber value="${sp.giagoc}" type="number" groupingUsed="true"/>đ</span><span class="flash-pill">-${sp.phantramflash}%</span></c:if></div>
              <c:if test="${sp.conlaiflash >= 0}"><div class="flash-left">Chỉ còn ${sp.conlaiflash} suất</div></c:if>
              <div class="actions">
                <button type="button" class="btn add-to-cart-btn"
                        data-masanpham="${sp.masanpham}"
                        data-gia="${sp.giasanpham}"
                        data-kichco="${sp.kichco}"
                        data-trangthai="">Thêm vào giỏ</button>
                <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${sp.masanpham}" class="btn dark">Chi tiết</a>
              </div>
            </div>
          </div>
        </c:forEach>
      </div>
      <div class="flash-more"><a href="${pageContext.request.contextPath}/flashsale?ma=${flashCT.maflash}" class="btn">Xem tất cả sản phẩm Flash Sale<c:if test="${flashTong > 0}"> (${flashTong})</c:if></a></div>
    </section>
  </c:if>

  <%-- ===== TOP ÁO YÊU THÍCH: xếp hạng theo lượt yêu thích, quản lý ghim/ẩn ở menu "Top sản phẩm yêu thích" (luồng sản phẩm) ===== --%>
  <c:if test="${not empty listTopYT}">
    <section class="home-products-section home-favorites" id="topyeuthich">
    <div class="home-section-head">
      <h2 class="section-title"><span class="home-section-index">01 /</span> TOP ÁO YÊU THÍCH</h2>
      <span class="home-section-note">ĐƯỢC CHỌN BỞI CỘNG ĐỒNG</span>
    </div>
    <div class="grid">
      <c:forEach var="t" items="${listTopYT}" varStatus="st">
        <div class="card product-card ${t.trangthai=='0'?'disabled-card':''}">
          <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(t.masanpham)}" class="thumb">
            <span class="rank-badge ${t.hang == 1 ? 'top1' : ''}">#${t.hang}</span>
            <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty t.hinhanh ? t.hinhanh : 'default-prod.png')}" alt="${fn:escapeXml(t.tensanpham)}">
          </a>
          <button type="button" class="fav-btn" data-masanpham="${fn:escapeXml(t.masanpham)}" aria-label="Yêu thích" title="Thêm vào danh sách yêu thích">&#9829;</button>
          <div class="info">
            <h3><a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(t.masanpham)}"><c:out value="${t.tensanpham}"/></a></h3>
            <div class="sub"><c:out value="${not empty t.danhmuc ? t.danhmuc : 'Authentic'}"/> · 2026-27</div>
            <div class="price ${t.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${t.giasanpham}" type="number" groupingUsed="true"/>đ<c:if test="${t.flash}"><span class="old-price"><fmt:formatNumber value="${t.giagoc}" type="number" groupingUsed="true"/>đ</span><span class="flash-pill">-${t.phantramflash}%</span></c:if></div>
            <div class="rate">
              <c:choose>
                <c:when test="${t.soDanhGia > 0}"><span class="stars" style="--p:${t.phanTramSao}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span> <b>${t.diemText}</b> <span>(${t.so5Sao} lượt 5 sao)</span></c:when>
                <c:otherwise><span>Chưa có đánh giá</span></c:otherwise>
              </c:choose>
            </div>
            <div class="love">&#9829; <span class="fav-count">${t.soluotyeuthich}</span> lượt yêu thích</div>
            <c:choose>
              <c:when test="${t.tongsoluong > 0 and t.trangthai == '1'}"><span class="stock in">Còn hàng</span></c:when>
              <c:otherwise><span class="stock out">Hết hàng</span></c:otherwise>
            </c:choose>
            <div class="actions">
              <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(t.masanpham)}" class="btn dark">Chi tiết</a>
            </div>
          </div>
        </div>
      </c:forEach>
    </div>
    </section>
  </c:if>

  <section class="home-products-section home-featured" id="sp">
  <div class="home-section-head">
    <h2 class="section-title"><span class="home-section-index">02 /</span> SẢN PHẨM NỔI BẬT</h2>
    <a class="home-section-link" href="${pageContext.request.contextPath}/nguoidungservlet">XEM TẤT CẢ SẢN PHẨM &#8599;</a>
  </div>
  <div class="grid">
    <c:forEach var="sp" items="${listNoiBat}">
      <c:set var="conHang" value="${sp.soluongsanpham > 0 and sp.trangthai == '1'}"/>
      <div class="card product-card ${sp.trangthai=='0'?'disabled-card':''}">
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
          <div class="sub"><c:out value="${not empty sp.danhmuc ? sp.danhmuc : 'Authentic'}"/> · 2026-27</div>
          <div class="price ${sp.flash ? 'is-flash' : ''}"><fmt:formatNumber value="${sp.giasanpham}" type="number" groupingUsed="true"/>đ<c:if test="${sp.flash}"><span class="old-price"><fmt:formatNumber value="${sp.giagoc}" type="number" groupingUsed="true"/>đ</span><span class="flash-pill">-${sp.phantramflash}%</span></c:if></div>
          <c:choose>
            <c:when test="${conHang}"><span class="stock in">Còn hàng</span></c:when>
            <c:when test="${sp.trangthai == '0'}"><span class="stock off">Ngừng bán</span></c:when>
            <c:otherwise><span class="stock out">Hết hàng</span></c:otherwise>
          </c:choose>
          <div class="actions">
            <button type="button" class="btn add-to-cart-btn"
                    data-masanpham="${fn:escapeXml(sp.masanpham)}"
                    data-gia="${sp.giasanpham}"
                    data-kichco="${fn:escapeXml(sp.kichco)}"
                    data-trangthai="${sp.soluongsanpham==0?'Hết hàng':(sp.trangthai!='1'?'Ngừng bán':'')}"
                    ${(sp.trangthai!='1' || sp.soluongsanpham==0)?'disabled':''}>Thêm vào giỏ</button>
            <a href="${pageContext.request.contextPath}/chitietsanpham?ma=${fn:escapeXml(sp.masanpham)}" class="btn dark">Chi tiết</a>
          </div>
        </div>
      </div>
    </c:forEach>
    <c:if test="${empty listNoiBat}"><p class="grid-empty">Hiện chưa có sản phẩm nào.</p></c:if>
  </div>
  <c:if test="${not empty listsp and fn:length(listsp) > 14}">
    <div class="more"><a href="${pageContext.request.contextPath}/nguoidungservlet" class="btn">Xem tất cả sản phẩm (${fn:length(listsp)})</a></div>
  </c:if>
  </section>

  <%-- ===== BÀI VIẾT GIỚI THIỆU: bài admin chọn hiện ở trang chủ (admin: Quản lý bài đăng). Không có bài nào thì khối tự ẩn ===== --%>
  <%
      request.setAttribute("dsBaiDang", new modeldao.BaiDangDAO().getTrangChu(6));
      request.setAttribute("bdTieuDe", "Chuyện khán đài");
      request.setAttribute("bdPhu", "THE LODI JOURNAL");
      request.setAttribute("bdXemTatCa", Boolean.TRUE);
  %>
  <c:if test="${not empty dsBaiDang}">
    <div class="home-journal">
      <jsp:include page="_baidang_khoi.jsp"/>
    </div>
  </c:if>
  <%-- ===== VIDEO GIỚI THIỆU: video admin chọn hiện ở đây (admin: Video giới thiệu). Không có video nào thì khối tự ẩn ===== --%>
  <%
      request.setAttribute("dsVideo", new modeldao.VideoGioiThieuDAO().getTrangChu(6));
      request.setAttribute("vdTieuDe", "Bóng đá qua ống kính LODI");
      request.setAttribute("vdPhu", "FILM ROOM");
      request.setAttribute("vdXemTatCa", Boolean.TRUE);
  %>
  <c:if test="${not empty dsVideo}">
    <div class="home-journal home-film-room">
      <jsp:include page="_video_khoi.jsp"/>
    </div>
  </c:if>
</main>

<jsp:include page="_lodi_footer.jsp"/>

<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
        // FLASH SALE: đếm ngược ở thanh thông báo đầu trang.
        (function(){
            var b = document.querySelector(".fb-count[data-giay]");
            if(!b){ return; }
            var t0 = Date.now(), tong = parseInt(b.getAttribute("data-giay"), 10) || 0;
            function pad(n){ return (n < 10 ? "0" : "") + n; }
            function tick(){
                var s = tong - Math.floor((Date.now() - t0) / 1000);
                if(s <= 0){ location.reload(); return; }
                b.querySelector(".fb-h").textContent = pad(Math.floor(s / 3600));
                b.querySelector(".fb-m").textContent = pad(Math.floor(s % 3600 / 60));
                b.querySelector(".fb-s").textContent = pad(s % 60);
                setTimeout(tick, 1000);
            }
            tick();
        })();
        // FLASH SALE: đồng hồ đếm ngược (từ số giây còn lại do máy chủ tính). Hết giờ thì tải lại trang để giá về như cũ.
        (function(){
            var box = document.querySelector(".lodi-flash-timer-wrap[data-giay]");
            if(!box){ return; }
            var t0 = Date.now(), tong = parseInt(box.getAttribute("data-giay"), 10) || 0;
            function pad(n){ return (n < 10 ? "0" : "") + n; }
            function flipTo(card, value){
                var old = card.getAttribute("data-val"); if(old === value) return;
                card.setAttribute("data-val", value);
                var top = card.querySelector(".flap-top span"), bottom = card.querySelector(".flap-bottom span");
                card.querySelectorAll(".flap-leaf-front,.flap-leaf-back").forEach(function(el){el.remove();});
                top.textContent = value; bottom.textContent = old;
                var front = document.createElement("div"), back = document.createElement("div");
                front.className = "flap-leaf-front"; front.innerHTML = "<span>" + old + "</span>";
                back.className = "flap-leaf-back"; back.innerHTML = "<span>" + value + "</span>";
                card.appendChild(front); card.appendChild(back);
                setTimeout(function(){bottom.textContent=value;front.remove();back.remove();},560);
            }
            function tick(){
                var s = tong - Math.floor((Date.now() - t0) / 1000);
                if(s <= 0){ location.reload(); return; }
                flipTo(document.getElementById("fcH"), pad(Math.floor(s / 3600)));
                flipTo(document.getElementById("fcM"), pad(Math.floor(s % 3600 / 60)));
                flipTo(document.getElementById("fcS"), pad(s % 60));
                setTimeout(tick, 1000);
            }
            tick();
        })();
</script>
<script src="${pageContext.request.contextPath}/js/lodi-slideshow.js"></script>
<script src="${pageContext.request.contextPath}/js/lodi-yeuthich.js" data-ctx="${pageContext.request.contextPath}"></script>
<script>
        window.addEventListener("scroll",function(){
            const btn=document.querySelector(".back-top");
            if(window.scrollY>300){
                btn.style.display="flex";
            }else{
                btn.style.display="none";
            }
        });

        const userMenu = document.getElementById("userMenu");
        if(userMenu){
            userMenu.addEventListener("click", function(e){
                e.stopPropagation();
                this.classList.toggle("active");
            });
            document.addEventListener("click", function(){
                userMenu.classList.remove("active");
            });
        }

        (function(){
            const badge = document.getElementById("cartCountBadge");
            if(!badge){ return; }
            fetch("${pageContext.request.contextPath}/nguoidungservlet?action=cartcount")
                .then(r => r.json())
                .then(data => { badge.textContent = data.count || 0; })
                .catch(function(){});
        })();

        const daDangNhap = ${not empty sessionScope.user ? 'true' : 'false'};
        document.querySelectorAll(".add-to-cart-btn").forEach(function(btn){
            btn.addEventListener("click", function(){
                if(this.hasAttribute("disabled")) return;
                if(!daDangNhap){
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
                    if(data.success){
                        const badge = document.getElementById("cartCountBadge");
                        if(badge){
                            badge.textContent = (parseInt(badge.textContent) || 0) + 1;
                        }
                        alert("Đã thêm sản phẩm vào giỏ hàng thành công!");
                    } else {
                        alert(data.message || "Có lỗi xảy ra khi thêm vào giỏ hàng.");
                    }
                })
                .catch(function(){
                    thisBtn.disabled = false;
                    alert("Có lỗi xảy ra khi thêm vào giỏ hàng, vui lòng thử lại.");
                });
            });
        });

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
                        searchResult.innerHTML = '<div class="search-item is-empty">Không tìm thấy sản phẩm phù hợp</div>';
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
</body>
</html>
