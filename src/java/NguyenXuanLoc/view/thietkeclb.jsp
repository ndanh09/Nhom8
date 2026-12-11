<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt"%>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions"%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mẫu in áo theo CLB - LODI AUTHENTIC STORE</title>
  <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-thietkemau.css">
  <style>
    .design-page{padding:36px 0 64px}.design-hero{position:relative;overflow:hidden;padding:38px 42px;border-radius:18px;background:radial-gradient(circle at 90% 15%,#72591e 0,transparent 34%),linear-gradient(120deg,#101011,#252117);color:#f6f0df;box-shadow:0 16px 40px #0002}
    .design-hero:after{content:'10';position:absolute;right:5%;top:-45px;font:900 210px/1 'Playfair Display',serif;color:#d5b45a12}.eyebrow{color:#d5b45a;letter-spacing:3px;text-transform:uppercase;font-size:12px;font-weight:700}.design-hero h1{position:relative;margin:12px 0;font:700 clamp(28px,4vw,44px)/1.12 'Playfair Display',serif}.design-hero p{position:relative;max-width:650px;color:#d7d2c6;line-height:1.7;margin:0}.design-actions{position:relative;margin-top:22px;display:flex;gap:10px;flex-wrap:wrap}.design-actions a{display:inline-block;padding:11px 18px;border-radius:8px;text-decoration:none;font-weight:700}.design-actions .gold{background:#d2ae52;color:#17140c}.design-actions .plain{border:1px solid #8d763e;color:#f5e6b6}
    .design-heading{display:flex;justify-content:space-between;align-items:end;gap:16px;margin:32px 0 16px}.design-heading h2{font:700 26px 'Playfair Display',serif;margin:0}.design-heading span{color:#777264;font-size:14px}.design-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(245px,1fr));gap:18px}.design-card{position:relative;background:#fffdf7;border:1px solid #e5dcc4;border-radius:14px;padding:20px;box-shadow:0 8px 24px #2a24140d;transition:transform .18s,box-shadow .18s}.design-card:hover{transform:translateY(-3px);box-shadow:0 14px 30px #2a24141a}.club-mark{height:118px;border-radius:11px;background:linear-gradient(145deg,#151515,#34302a);display:grid;place-items:center;color:#e4c56c;font:700 42px 'Playfair Display',serif;letter-spacing:2px}.season{position:absolute;right:30px;top:30px;padding:5px 9px;border-radius:20px;background:#f3e8c8;color:#725919;font-size:11px;font-weight:700}.design-card h3{margin:16px 0 5px;font-size:18px}.player{color:#6d6759;font-size:14px}.shirt-number{display:inline-grid;place-items:center;width:38px;height:38px;margin-top:14px;border-radius:9px;background:#171717;color:#e4c56c;font-size:18px;font-weight:800}.design-price{float:right;margin-top:22px;color:#836315;font-weight:800}.design-help{margin-top:24px;padding:16px 18px;border:1px solid #e6d6a8;border-radius:10px;background:#fbf6e7;color:#5d543f;line-height:1.65}.design-empty{text-align:center;padding:50px 20px;background:#fffdf7;border:1px dashed #d7c99e;border-radius:14px;color:#726d61}
    .club-studio-layout{margin-top:26px}.club-studio-layout .club-color-row{grid-template-columns:minmax(0,1fr) 42px auto;cursor:default}.club-color-row label{font-size:12px;font-weight:700;color:#5d594d}.club-color-row input[type=color]{width:42px;height:36px;padding:2px;border:1px solid #d8cfae;border-radius:8px;background:#fff;cursor:pointer}.club-color-row output{font:11px Consolas,"Courier New",monospace;color:#7d7a70}.club-studio-layout .tkm-studio-details input[type=color]{width:48px;height:38px;padding:2px;border:1px solid #d8cfae;border-radius:8px;background:#fff}.club-studio-layout .club-preview-note{padding:10px 12px;border:1px solid #e6dfcd;border-radius:8px;background:#faf8f1;color:#7d7a70;font-size:12px;line-height:1.55}.club-template-btn{width:100%;margin-top:16px;justify-content:center}.club-template-btn.active{box-shadow:0 0 0 3px rgba(201,162,75,.22)}
    .bulk-section{margin-top:34px}.bulk-toolbar{display:flex;gap:12px;flex-wrap:wrap;margin-bottom:16px}.bulk-toolbar select,.bulk-toolbar input{height:42px;padding:0 14px;border:1px solid #d8cfae;border-radius:10px;background:#fffdf7;font-size:14px;min-width:200px}.bulk-toolbar input{flex:1;min-width:220px}
    .bulk-intro{margin:0 0 16px;color:#5d543f;line-height:1.65;font-size:14px}.bulk-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(330px,1fr));gap:18px}.bulk-card{position:relative;background:#fffdf7;border:1px solid #e5dcc4;border-radius:14px;padding:18px;box-shadow:0 8px 24px #2a24140d;display:flex;flex-direction:column;gap:12px}.bulk-card[hidden]{display:none}.bulk-card.picked{border-color:#c9a24b;box-shadow:0 0 0 3px rgba(201,162,75,.18)}.bulk-card.has-error{border-color:#c0392b}
    .bulk-head{display:flex;gap:14px;align-items:center}.bulk-head img{width:74px;height:74px;object-fit:cover;border-radius:10px;background:#efe9d6;flex:none}.bulk-head h3{margin:0 0 4px;font-size:16px;line-height:1.3}.bulk-head .meta{font-size:12px;color:#7d7a70}.bulk-head .price{font-weight:800;color:#836315;font-size:14px}.bulk-card-count{position:absolute;right:14px;top:12px;padding:3px 10px;border-radius:20px;background:#171717;color:#e4c56c;font-size:12px;font-weight:700}.bulk-card-count:empty{display:none}
    .bulk-split{display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:10px 12px;border-radius:10px;background:#faf6e8;border:1px dashed #d7c99e}.bulk-split label{display:block;font-size:11px;font-weight:700;color:#5d594d;margin-bottom:4px;text-transform:uppercase;letter-spacing:.4px}.bulk-split input,.bulk-split select{width:100%;height:36px;border:1px solid #d8cfae;border-radius:8px;padding:0 10px;background:#fff;box-sizing:border-box}
    .bulk-sizes{display:grid;grid-template-columns:repeat(auto-fill,minmax(116px,1fr));gap:10px}.bulk-size{display:flex;flex-direction:column;align-items:center;gap:6px;padding:10px 6px;border:1px solid #e3dac0;border-radius:10px;background:#fff}.bulk-size.off{opacity:.45}.bulk-size.auto{background:#fff6d8;border-color:#c9a24b}.bulk-size .sz{font-weight:800;font-size:15px;color:#171717}.bulk-size small{font-size:11px;color:#8a8573}.bulk-stepper{display:flex;align-items:center;gap:4px}.bulk-stepper button{width:24px;height:30px;padding:0;border:1px solid #d8cfae;background:#faf6e8;border-radius:7px;cursor:pointer;font-weight:800;color:#5d4a14}.bulk-stepper input{width:40px;padding:0;height:30px;text-align:center;border:1px solid #d8cfae;border-radius:7px;font-weight:700;-moz-appearance:textfield}.bulk-stepper input::-webkit-outer-spin-button,.bulk-stepper input::-webkit-inner-spin-button{-webkit-appearance:none;margin:0}.bulk-stepper input:read-only{background:#fff6d8}
    .bulk-card-note{min-height:16px;font-size:12px;color:#7d7a70}.bulk-card-note.err{color:#c0392b;font-weight:700}.bulk-empty{padding:34px;text-align:center;border:1px dashed #d7c99e;border-radius:12px;color:#726d61;background:#fffdf7}
    .bulk-bar{position:sticky;bottom:14px;z-index:20;margin-top:20px;padding:14px 18px;border-radius:14px;background:#101011;color:#f6f0df;border:1px solid #6f5a25;box-shadow:0 12px 32px #0004;display:grid;grid-template-columns:1fr auto;gap:14px;align-items:center}.bulk-bar ul{margin:6px 0 0;padding-left:18px;font-size:13px;color:#d7d2c6;max-height:92px;overflow:auto}.bulk-bar li.muted{list-style:none;margin-left:-18px;color:#9a9588}.bulk-bar em{color:#9a9588;font-style:normal}.bulk-total-line{font-size:15px}.bulk-total-line b{color:#e4c56c;font-size:18px}.bulk-bar .acts{display:flex;gap:10px}.bulk-bar button{height:42px;padding:0 20px;border-radius:9px;border:1px solid #8d763e;background:transparent;color:#f5e6b6;font-weight:700;cursor:pointer}.bulk-bar button.gold{background:#d2ae52;color:#17140c;border-color:#d2ae52}.bulk-bar button:disabled{opacity:.45;cursor:not-allowed}
    .bulk-status{margin-top:12px;padding:12px 16px;border-radius:10px;font-size:14px;line-height:1.55}.bulk-status[hidden]{display:none}.bulk-status.ok{background:#e9f6ec;border:1px solid #9fd1a9;color:#1f5a2c}.bulk-status.err{background:#fdecea;border:1px solid #e5a29b;color:#8c2a1f}.bulk-status.info{background:#fbf6e7;border:1px solid #e6d6a8;color:#5d543f}.bulk-status a{font-weight:700;color:inherit}
    @media(max-width:700px){.bulk-grid{grid-template-columns:1fr}.bulk-bar{grid-template-columns:1fr}.bulk-bar .acts button{flex:1}}
    @media(max-width:600px){.design-hero{padding:28px 22px}.design-heading{display:block}.design-heading span{display:block;margin-top:7px}}
  </style>
</head>
<body>
  <jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="thietke"/></jsp:include>
  <main class="container design-page">
    <section class="design-hero">
      <div class="eyebrow">LODI · Personalize your shirt</div>
      <h1>Thiết kế áo theo CLB</h1>
      <p>Chọn mẫu in theo câu lạc bộ, xem áo 3D hai mặt và thử chỉnh màu áo, tên, số trước khi chọn áo đấu. Khi mua, mẫu in và phụ phí vẫn được áp dụng theo lựa chọn trong giỏ hàng.</p>
      <div class="design-actions">
        <a class="gold" href="${pageContext.request.contextPath}/nguoidungservlet">Chọn áo đấu</a>
        <a class="plain" href="#datNhieu">Đặt nhiều áo theo CLB</a>
        <a class="plain" href="${pageContext.request.contextPath}/giohangservlet">Mở giỏ hàng</a>
      </div>
    </section>

    <c:if test="${not empty dsMauThietKe}">
      <div class="tkm-wrap tkm-studio-layout club-studio-layout" id="clubStudio">
        <aside class="tkm-panel tkm-studio-controls" aria-label="Điều chỉnh mẫu áo câu lạc bộ">
          <div class="tkm-studio-kicker">01 / TÙY CHỈNH XEM TRƯỚC</div>
          <h3>Màu áo</h3>
          <div class="tkm-row club-color-row">
            <label for="clubBodyColor">Thân áo</label>
            <input type="color" id="clubBodyColor" value="#C8102E">
            <output id="clubBodyHex">#C8102E</output>
          </div>
          <div class="tkm-row club-color-row">
            <label for="clubSleeveColor">Tay áo</label>
            <input type="color" id="clubSleeveColor" value="#C8102E">
            <output id="clubSleeveHex">#C8102E</output>
          </div>
          <div class="tkm-row club-color-row">
            <label for="clubCollarColor">Cổ áo</label>
            <input type="color" id="clubCollarColor" value="#FFFFFF">
            <output id="clubCollarHex">#FFFFFF</output>
          </div>
          <div class="tkm-row club-color-row">
            <label for="clubCuffColor">Bo tay</label>
            <input type="color" id="clubCuffColor" value="#FFFFFF">
            <output id="clubCuffHex">#FFFFFF</output>
          </div>
          <div class="tkm-row club-color-row">
            <label for="clubTrimColor">Viền / chữ</label>
            <input type="color" id="clubTrimColor" value="#0D0D0E">
            <output id="clubTrimHex">#0D0D0E</output>
          </div>
          <div class="tkm-studio-control">
            <label for="puffRange">Độ phồng áo</label>
            <input type="range" id="puffRange" min="10" max="130" value="100">
            <div class="tkm-studio-range-labels"><span>Mỏng</span><span>Phồng căng</span></div>
          </div>
          <p class="club-preview-note">Các chỉnh sửa màu và độ phồng chỉ dùng để xem trước; mẫu in lưu trong giỏ hàng vẫn theo mẫu CLB đã chọn.</p>
        </aside>

        <section class="tkm-preview tkm-studio-preview" aria-label="Xem trước mẫu áo 3D">
          <div class="tkm-studio-kicker">LODI STUDIO <span>•</span> THIẾT KẾ THEO CLB</div>
          <div class="tkm-stage tkm-studio-stage" id="tkmSvg">
            <div class="tkm-studio-hint">Kéo để xoay áo 3D · Chọn nút để lật mặt</div>
            <div class="tkm-studio-grid-floor"></div>
            <div class="tkm-studio-shirt-shadow"></div>
            <div class="jersey-3d-wrapper" id="tkmStudioJersey">
              <div class="jersey-face front" id="tkmStudioFront"></div>
              <div class="jersey-face back" id="tkmStudioBack"></div>
            </div>
          </div>
          <div class="tkm-hint">Kéo để xoay • Chỉnh màu và độ phồng ở bảng bên cạnh.</div>
          <div class="tkm-studio-view-controls" role="group" aria-label="Góc nhìn áo">
            <button type="button" class="tkm-btn line small" data-studio-view="front">Mặt trước</button>
            <button type="button" class="tkm-btn line small" data-studio-view="back">Mặt sau</button>
            <button type="button" class="tkm-btn line small" data-studio-view="reset">Đặt lại góc</button>
            <button type="button" class="tkm-btn line small" id="btnStudioExport">Tải SVG</button>
          </div>
        </section>

        <aside class="tkm-panel tkm-studio-details" aria-label="Thông tin mẫu in được chọn">
          <div class="tkm-studio-kicker">02 / MẪU IN</div>
          <h3 id="clubSelectedName">Chọn mẫu bên dưới</h3>
          <p class="player" id="clubSelectedSeason"></p>
          <div class="tkm-field">
            <label for="clubRequestName">CLB yêu cầu</label>
            <input type="text" id="clubRequestName" maxlength="60" placeholder="VD: Real Madrid hoặc CLB khác">
            <small>Nhập CLB bạn muốn thiết kế. Nội dung này sẽ hiện trên bản xem trước.</small>
          </div>
          <div class="tkm-field">
            <label for="inputPlayerName">Tên sau lưng</label>
            <input type="text" id="inputPlayerName" maxlength="16" placeholder="Tên cầu thủ">
          </div>
          <div class="tkm-field">
            <label for="inputPlayerNumber">Số áo (0–99)</label>
            <input type="number" id="inputPlayerNumber" min="0" max="99" placeholder="Số áo">
          </div>
          <div class="tkm-field">
            <label for="clubPrintTextColor">Màu chữ</label>
            <input type="color" id="clubPrintTextColor" value="#FFFFFF" aria-label="Chọn màu chữ in">
          </div>
          <div class="club-preview-note" id="clubSelectedPrice">Chọn một mẫu in để xem thông tin.</div>
          <div class="tkm-actions">
            <a class="tkm-btn gold" href="${pageContext.request.contextPath}/nguoidungservlet">Chọn áo đấu</a>
            <a class="tkm-btn line" href="${pageContext.request.contextPath}/giohangservlet">Mở giỏ hàng</a>
          </div>
          <p class="tkm-note">Tên và số có thể chỉnh lại khi chọn in trong giỏ hàng.</p>
        </aside>
      </div>
    </c:if>

    <section class="bulk-section" id="datNhieu">
      <div class="design-heading"><h2>Đặt nhiều áo theo CLB</h2><span><c:out value="${fn:length(dsNhomAo)}"/> mẫu áo CLB đang bán</span></div>
      <p class="bulk-intro">Chọn CLB, nhập số áo cho từng size rồi thêm tất cả vào giỏ chỉ với một lần bấm. Ví dụ đặt 12 áo: nhập <b>Tổng = 12</b>, size L = 3, size XL = 4, các áo còn lại tự chuyển sang size nhận <b>phần còn lại</b> (mặc định là size lớn nhất, vd XXL = 5). Bạn có thể chọn nhiều mẫu áo khác nhau trong cùng một lần đặt, và vẫn đổi size từng dòng trong giỏ hàng sau đó.</p>
      <c:choose>
        <c:when test="${empty dsNhomAo}">
          <div class="bulk-empty">Hiện chưa có áo CLB nào đang bán. <a href="${pageContext.request.contextPath}/nguoidungservlet">Xem áo đấu</a></div>
        </c:when>
        <c:otherwise>
          <div class="bulk-toolbar">
            <select id="bulkClb" aria-label="Chọn câu lạc bộ">
              <option value="">Tất cả CLB</option>
              <c:forEach var="clbName" items="${dsClbCoAo}"><option value="<c:out value='${clbName}'/>"><c:out value="${clbName}"/></option></c:forEach>
            </select>
            <input type="search" id="bulkSearch" placeholder="Tìm tên áo..." aria-label="Tìm tên áo">
          </div>
          <div class="bulk-grid">
            <c:forEach var="g" items="${dsNhomAo}">
              <article class="bulk-card" data-clb="<c:out value='${g.clb}'/>" data-name="<c:out value='${g.tensanpham}'/>">
                <span class="bulk-card-count"></span>
                <div class="bulk-head">
                  <img src="${pageContext.request.contextPath}/image/${fn:escapeXml(not empty g.hinhanh ? g.hinhanh : 'default-prod.png')}" alt="<c:out value='${g.tensanpham}'/>" loading="lazy">
                  <div>
                    <h3><c:out value="${g.tensanpham}"/></h3>
                    <div class="meta"><c:out value="${empty g.clb ? g.danhmuc : g.clb}"/></div>
                    <c:if test="${g.conHang}"><div class="price">Từ <fmt:formatNumber value="${g.giaThapNhat}" type="number" groupingUsed="true"/>đ / áo</div></c:if>
                    <c:if test="${not g.conHang}"><div class="price" style="color:#c0392b">Hết hàng</div></c:if>
                  </div>
                </div>
                <c:if test="${g.conHang}">
                  <div class="bulk-split">
                    <div><label>Tổng số áo</label><input type="number" class="bulk-total" min="0" max="200" placeholder="vd 12"></div>
                    <div><label>Phần còn lại → size</label>
                      <select class="bulk-rest">
                        <c:forEach var="s" items="${g.sizes}"><c:if test="${s.banDuoc}"><option value="<c:out value='${s.kichco}'/>" ${s.kichco == g.sizeConLaiMacDinh ? 'selected' : ''}><c:out value="${s.kichco}"/></option></c:if></c:forEach>
                      </select>
                    </div>
                  </div>
                </c:if>
                <c:if test="${not g.conHang}"><input type="hidden" class="bulk-total"><select class="bulk-rest" hidden></select></c:if>
                <div class="bulk-sizes">
                  <c:forEach var="s" items="${g.sizes}">
                    <div class="bulk-size ${s.banDuoc ? '' : 'off'}">
                      <span class="sz"><c:out value="${s.kichco}"/></span>
                      <div class="bulk-stepper">
                        <button type="button" data-step="-1" aria-label="Giảm">−</button>
                        <input type="number" class="bulk-qty" min="0" max="${s.tonkho}" value="0"
                               data-ma="<c:out value='${s.masanpham}'/>" data-size="<c:out value='${s.kichco}'/>"
                               data-gia="${s.gia}" data-ton="${s.banDuoc ? s.tonkho : 0}" ${s.banDuoc ? '' : 'disabled'}>
                        <button type="button" data-step="1" aria-label="Tăng">+</button>
                      </div>
                      <small><c:choose><c:when test="${s.banDuoc}">Còn ${s.tonkho}</c:when><c:otherwise>Hết hàng</c:otherwise></c:choose></small>
                    </div>
                  </c:forEach>
                </div>
                <div class="bulk-card-note"></div>
              </article>
            </c:forEach>
          </div>
          <div class="bulk-empty" id="bulkEmpty" hidden>Không có áo nào khớp CLB / từ khóa đã chọn.</div>
          <div class="bulk-bar" id="bulkBar">
            <div>
              <div class="bulk-total-line">Đã chọn <b id="bulkCount">0</b> áo · tạm tính <b id="bulkPrice">0đ</b></div>
              <ul id="bulkLines"></ul>
            </div>
            <div class="acts">
              <button type="button" id="bulkClear">Xóa chọn</button>
              <button type="button" id="bulkAdd" class="gold" disabled>Thêm tất cả vào giỏ</button>
            </div>
          </div>
          <div class="bulk-status" id="bulkStatus" hidden></div>
        </c:otherwise>
      </c:choose>
    </section>

    <div class="design-heading"><h2>Mẫu in đang bán</h2><span>${fn:length(dsMauThietKe)} mẫu có sẵn</span></div>
    <c:choose>
      <c:when test="${empty dsMauThietKe}">
        <div class="design-empty"><h3>Chưa có mẫu in đang bán</h3><p>Shop sẽ cập nhật mẫu cầu thủ theo từng CLB tại đây.</p><a href="${pageContext.request.contextPath}/nguoidungservlet">Xem áo đấu</a></div>
      </c:when>
      <c:otherwise>
        <div class="design-grid">
          <c:forEach var="mau" items="${dsMauThietKe}">
            <article class="design-card">
              <span class="season"><c:out value="${mau.mua}"/></span>
              <div class="club-mark"><c:out value="${mau.clb}"/></div>
              <h3><c:out value="${mau.clb}"/></h3>
              <div class="player">Mẫu in cầu thủ: <b><c:out value="${mau.tencauthu}"/></b></div>
              <span class="shirt-number" style="background:<c:out value='${mau.mauAo}'/>;color:<c:out value='${mau.mauChu}'/>"><c:out value="${mau.soao}"/></span>
              <div class="player">Màu áo <span style="display:inline-block;width:14px;height:14px;border-radius:50%;vertical-align:middle;background:<c:out value='${mau.mauAo}'/>;border:1px solid #777"></span> · Màu chữ <span style="display:inline-block;width:14px;height:14px;border-radius:50%;vertical-align:middle;background:<c:out value='${mau.mauChu}'/>;border:1px solid #777"></span></div>
              <span class="design-price">+<fmt:formatNumber value="${mau.giain}" type="number" groupingUsed="true"/>đ / áo</span>
              <button type="button" class="tkm-btn gold small club-template-btn" data-club-template
                      data-clb="<c:out value='${mau.clb}'/>" data-name="<c:out value='${mau.tencauthu}'/>"
                      data-so="<c:out value='${mau.soao}'/>" data-mua="<c:out value='${mau.mua}'/>"
                      data-shirt="<c:out value='${mau.mauAo}'/>" data-mau="<c:out value='${mau.mauChu}'/>"
                      data-price="<c:out value='${mau.giain}'/>" aria-pressed="false">Dùng mẫu này trong studio</button>
            </article>
          </c:forEach>
        </div>
        <div class="design-help"><b>Cách sử dụng:</b> chọn áo đấu phù hợp với CLB, thêm vào giỏ hàng, bật <b>In tên &amp; số lên áo</b> rồi chọn mẫu. Tên và số được điền sẵn; phụ phí hiển thị trước khi lưu yêu cầu in.</div>
      </c:otherwise>
    </c:choose>
  </main>
  <jsp:include page="_lodi_footer.jsp"/>
  <script src="${pageContext.request.contextPath}/js/lodi-studio-preview.js"></script>
  <script src="${pageContext.request.contextPath}/js/lodi-thietkeclb.js"></script>
  <script>window.LODI_BULK = {ctx: "${pageContext.request.contextPath}", login: ${not empty sessionScope.user ? 'true' : 'false'}};</script>
  <script src="${pageContext.request.contextPath}/js/lodi-datnhieuclb.js"></script>
</body>
</html>
