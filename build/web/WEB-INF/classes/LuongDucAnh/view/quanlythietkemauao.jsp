<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Thiết kế màu áo</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-thietkemau.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <style>
            * { margin:0; padding:0; box-sizing:border-box; font-family:var(--font-body); }
            body { background-color:#e7e2d2; color:#1c1b18; display:flex; flex-direction:column; min-height:100vh; position:relative; -webkit-font-smoothing:antialiased; }
            
            body::before { content:""; position:fixed; top:0; left:0; width:100%; height:100%; background-image:#ffffff; background-size:60px 60px; z-index:0; pointer-events:none; }

            .header { background:#0d0d0e; padding:0 35px; display:flex; justify-content:space-between; align-items:center; position:fixed; top:0; left:0; width:100%; height:70px; z-index:1000; border-bottom:2px solid #c9a24b; box-shadow:0 4px 25px rgba(0, 0, 0, 0.4); }
            .header .title-page { color:#ead594; font-family:var(--font-head); font-size:22px; font-weight:700; letter-spacing:2px; text-transform:uppercase; text-shadow:none; }
            .header .user { background:rgba(15, 15, 15, 0.85); padding:8px 18px; border-radius:20px; color:#c9a24b; font-size:13px; font-weight:600; text-transform:uppercase; display:flex; align-items:center; gap:8px; border:1px solid rgba(201,162,75,0.4); box-shadow:inset 0 1px 3px rgba(0,0,0,0.5); }

            /* Sidebar với viền ngăn cách màu vàng gold */
            .sidebar { width:275px; background-color:#0d0d0e; position:fixed; top:70px; left:0; bottom:0; z-index:999; border-right:2px solid #c9a24b; overflow-y:auto; display:flex; flex-direction:column; align-items:center; box-shadow:5px 0 25px rgba(0,0,0,0.5); }
            .sidebar::-webkit-scrollbar { width:5px; }
            .sidebar::-webkit-scrollbar-thumb { background:#0d0d0e; border-radius:10px; }
            .sidebar::-webkit-scrollbar-thumb:hover { background:#c9a24b; }

            .sidebar .sidebar-logo { width:100%; display:flex; justify-content:center; align-items:center; padding:22px 15px; border-bottom:2px solid #c9a24b; margin-bottom:15px; background:rgba(255,255,255,0.01); }
            .sidebar .sidebar-logo img { max-width:130px; filter:drop-shadow(0px 0px 10px rgba(201,162,75,0.4)); transition:transform 0.3s ease; }
            .sidebar .sidebar-logo img:hover { transform:scale(1.05); }

            .sidebar ul { list-style:none; width:100%; padding:0 12px; }
            .sidebar ul li { margin-bottom:4px; }
            .sidebar ul li a { display:flex; align-items:center; padding:12px 16px; text-decoration:none; font-size:13.5px; font-weight:500; color:#a3a3a3; white-space:nowrap; border-radius:10px; transition:all 0.25s ease-in-out; }
            .sidebar ul li a .icon { margin-right:14px; width:22px; text-align:center; font-size:15px; color:#c9a24b; transition:color 0.25s ease; }
            
            .sidebar ul li a:hover { background:rgba(201,162,75,0.08); color:#ead594; transform:translateX(4px); }
            .sidebar ul li a:hover .icon { color:#c9a24b; text-shadow:0 0 10px rgba(201,162,75,0.5); }
            
            .sidebar ul li.active a { background:linear-gradient(135deg, rgba(201,162,75,0.2), rgba(201,162,75,0.05)); color:#ffffff; font-weight:600; border:1px solid rgba(201,162,75,0.5); box-shadow:0 4px 15px rgba(0,0,0,0.3); }
            .sidebar ul li.active a .icon { color:#c9a24b; text-shadow:0 0 10px rgba(201,162,75,0.6); }

            .container { margin-top:70px; margin-left:275px; padding:40px 45px; width:calc(100% - 275px); position:relative; z-index:1; }
            .container h1 { font-family:var(--font-head); font-size:32px; font-weight:700; letter-spacing:1px; text-transform:uppercase; background:none; -webkit-background-clip:text; -webkit-text-fill-color:#0d0d0e; margin-bottom:8px; }
            .title-line { height:2px; background:linear-gradient(90deg, #c9a24b, rgba(201,162,75,0.1)); margin-bottom:30px; border-radius:2px; }

            form.admin-form { background-color:#f2efe4; padding:28px; border:2px solid #c9a24b; border-radius:12px; display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:35px; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .form-group { display:flex; flex-direction:column; gap:6px; }
            form.admin-form label { font-weight:600; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:0.5px; }
            form.admin-form input, form.admin-form select { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; transition:all 0.3s ease; }
            form.admin-form input:focus { border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15); background-color:#ebe6d6; }
            
            .btn-group { grid-column:span 2; display:flex; gap:15px; border-top:1px solid rgba(201,162,75,0.3); padding-top:20px; margin-top:5px; }
            .btn-action { padding:12px 24px; font-size:12.5px; font-weight:700; text-transform:uppercase; cursor:pointer; border-radius:8px; transition:all 0.3s ease; letter-spacing:0.5px; }
            .btn-them { background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; border:none; box-shadow:0 4px 15px rgba(201,162,75,0.3); }
            .btn-them:hover { opacity:0.9; transform:translateY(-2px); box-shadow:0 6px 20px rgba(201,162,75,0.4); }
            .btn-sua { background:transparent; color:#8a6a1c; border:1px solid #c9a24b !important; }
            .btn-sua:hover { background:rgba(201,162,75,0.1); }

            .btn-update { background:transparent; color:#8a6a1c; border:1px solid rgba(201,162,75,0.6); font-size:11.5px; font-weight:700; cursor:pointer; border-radius:6px; transition:all 0.2s ease; }
            .btn-update:hover { background:#c9a24b; color:#000; box-shadow:0 0 10px rgba(201,162,75,0.5); }
            .btn-update, .btn-xoa, .btn-mokhoa { width:70px; height:28px; padding:0; display:flex; align-items:center; justify-content:center; }
            .btn-xoa { background:rgba(239, 68, 68, 0.1); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.4); font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-xoa:hover { background:#b3261e; color:#1c1b18; box-shadow:0 0 10px rgba(239, 68, 68, 0.4); }
            .btn-mokhoa { background:rgba(34, 197, 94, 0.1); color:#2f7d4a; border:1px solid rgba(34, 197, 94, 0.4); font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-mokhoa:hover { background:#2f7d4a; color:#1c1b18; box-shadow:0 0 10px rgba(34, 197, 94, 0.4); }

            .badge-qtv { color:#8a6a1c; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(201,162,75,0.1); border:1px solid rgba(201,162,75,0.4); padding:4px 10px; border-radius:20px; }
            .badge-kh { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:20px; }
            .badge-hoatdong { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:20px; }
            .badge-khoa { color:#b3261e; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(239, 68, 68, 0.1); border:1px solid rgba(239, 68, 68, 0.4); padding:4px 10px; border-radius:20px; }

            .search-form { background-color:#f2efe4; padding:18px 22px; border:2px solid #c9a24b; border-radius:12px; display:flex; align-items:flex-end; gap:15px; margin-bottom:20px; }
            .search-form input { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; width:280px; }

            /* Bảng dữ liệu có đầy đủ viền ngăn cách các hàng và các cột */
            .table-container { background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px; overflow:hidden; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            table { width:100%; border-collapse:collapse; }
            table th { background-color:#0d0d0e; color:#c9a24b; padding:15px 18px; text-transform:uppercase; font-size:11.5px; letter-spacing:0.5px; border-bottom:2px solid #c9a24b; border-right:1px solid rgba(201,162,75,0.2); }
            table th:last-child { border-right:none; }
            table td { padding:15px 18px; text-align:center; color:#1c1b18; font-size:13px; border-bottom:1px solid rgba(201,162,75,0.2); border-right:1px solid rgba(201,162,75,0.15); }
            table td:last-child { border-right:none; }
            table tr:last-child td { border-bottom:none; }
            table tr:hover { background-color:rgba(201,162,75,0.03); }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}

            /* ===== Yêu thích: thẻ thống kê, ảnh nhỏ, nhãn trạng thái ===== */
            .stat-row { display:grid; grid-template-columns:repeat(auto-fit,minmax(210px,1fr)); gap:16px; margin-bottom:26px; }
            .stat { background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px; padding:16px 20px; box-shadow:0 8px 30px rgba(40,30,0,0.10); }
            .stat .n { font-family:var(--font-head); font-size:30px; font-weight:700; color:#8a6a1c; }
            .stat .l { font-size:12px; text-transform:uppercase; letter-spacing:0.5px; color:#7d7a70; font-weight:600; }
            .thumb-sm { width:56px; height:56px; object-fit:cover; border-radius:8px; border:1px solid rgba(201,162,75,0.4); background:#ebe6d6; }
            .rank { font-family:var(--font-head); font-size:20px; font-weight:700; color:#8a6a1c; }
            .rank.r1 { color:#b3261e; }
            .sp-name { font-weight:700; color:#1c1b18; }
            .sp-code { font-size:11.5px; color:#7d7a70; }
            .love-n { font-weight:700; color:#b3261e; }
            /* Dải sao đánh giá: --p = % sao tô vàng (4.7 sao -> 94%) */
            .stars { --p:0%; display:inline-block; font-size:17px; line-height:1; letter-spacing:2px; color:transparent; background:linear-gradient(90deg,#d9a21b var(--p),#d8d3c4 var(--p)); -webkit-background-clip:text; background-clip:text; -webkit-text-fill-color:transparent; vertical-align:middle; }
            .rate-pt { font-weight:700; color:#8a6a1c; font-size:15px; }
            .rate-n { font-size:11.5px; color:#7d7a70; }
            .rule-note { margin:-18px 0 24px; font-size:13px; color:#7d7a70; }
            .badge { display:inline-block; font-weight:700; font-size:11px; text-transform:uppercase; padding:4px 10px; border-radius:20px; border:1px solid; margin:2px 0; }
            .badge-top { color:#2f7d4a; background:rgba(34,197,94,0.1); border-color:rgba(34,197,94,0.4); }
            .badge-pin { color:#8a6a1c; background:rgba(201,162,75,0.12); border-color:rgba(201,162,75,0.5); }
            .badge-hide { color:#b3261e; background:rgba(239,68,68,0.1); border-color:rgba(239,68,68,0.4); }
            .badge-muted { color:#6b685f; background:#f1eee5; border-color:#d8d3c4; }
            .act { display:flex; flex-wrap:wrap; justify-content:center; align-items:center; gap:6px; }
            .act form { margin:0; display:flex; align-items:center; gap:6px; }
            .act input[type=number] { width:64px; padding:5px 8px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:6px; font-size:12.5px; }
            .btn-wide { width:auto !important; padding:0 12px !important; white-space:nowrap; }
            .empty-row { padding:30px; color:#7d7a70; }
            .panel-title { font-family:var(--font-head); font-size:22px; font-weight:700; margin:34px 0 14px; color:#0d0d0e; }
            .row-selected { background-color:rgba(201,162,75,0.15) !important; }
            .check-inline { display:flex; align-items:center; gap:8px; font-size:13px; color:#1c1b18; padding-bottom:10px; }
            .check-inline input { width:auto !important; }

            /* ===== Flash Sale ===== */
            .back-link { display:inline-flex; align-items:center; gap:8px; color:#8a6a1c; font-weight:700; font-size:13px; text-decoration:none; margin-bottom:18px; }
            .back-link:hover { text-decoration:underline; }
            a.btn-update { text-decoration:none; }
            .info-box { background:#f2efe4; border:2px dashed #c9a24b; border-radius:12px; padding:18px 22px; color:#4d4a40; font-size:14px; margin-bottom:24px; }
            .badge-live { color:#fff; background:#b3261e; border-color:#b3261e; }
            .cand-wrap { max-height:420px; overflow:auto; border:1px solid rgba(201,162,75,0.4); border-radius:10px; background:#f2efe4; margin-bottom:16px; }
            .cand-wrap table th { position:sticky; top:0; z-index:1; }
            .tight td, .tight th { padding:10px 12px; }
            .act-col { min-width:260px; }
            .muted { color:#7d7a70; font-size:12px; }
            .price-new { font-weight:700; color:#b3261e; }
            .price-old { text-decoration:line-through; color:#7d7a70; }
            .countdown { font-family:var(--font-head); font-weight:700; color:#b3261e; }

            /* ===== In áo theo yêu cầu ===== */
            .tabs { display:flex; gap:8px; margin-bottom:22px; border-bottom:2px solid rgba(201,162,75,0.4); }
            .tabs a { padding:10px 20px; text-decoration:none; color:#4d4a40; font-weight:700; font-size:14px; border-radius:10px 10px 0 0; }
            .tabs a.on { background:#c9a24b; color:#fff; }
            .mini-pv { display:inline-flex; flex-direction:column; align-items:center; justify-content:center; min-width:96px; padding:8px 12px; border-radius:8px; background:#2a2a2e; text-align:center; }
            .mini-pv .t { font-size:13px; line-height:1.15; word-break:break-all; }
            .mini-pv .n { font-size:34px; line-height:1; }
            .st-in-0 { color:#7d7a70; } .st-in-1 { color:#b36b00; } .st-in-2 { color:#2f7d4a; }
            .badge-live { color:#fff; background:#2f7d4a; border-color:#2f7d4a; }
            .pv-wrap { max-width:360px; margin:0 0 22px; }
            .in-act select, .in-act input[type=text] { padding:6px 8px; border:1px solid rgba(201,162,75,0.6); border-radius:6px; font-size:12px; background:#fff; }
            .in-act input[type=text] { width:150px; }
</style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Thiết kế màu áo</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="thietkemau"/></jsp:include>

        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <h1>Thiết Kế Màu Áo Của Khách</h1>
            <div class="title-line"></div>

            <c:if test="${not empty sessionScope.success}">
                <div style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <c:remove var="success" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <c:remove var="error" scope="session"/>
            </c:if>

            <p class="rule-note"><i class="fa-solid fa-palette"></i> Các thiết kế khách đã lưu ở trang <b>Thiết kế màu áo</b>: màu <b>thân, tay, cổ, bo tay, viền, họa tiết</b> (mã HEX) và <b>logo</b>. Duyệt hoặc từ chối kèm ghi chú - khách thấy phản hồi ngay ở trang của họ. Bấm vào hình áo để xem lớn.</p>
            <p class="rule-note" style="margin-top:-12px;"><i class="fa-solid fa-vector-square"></i> Muốn biết thiết kế / đơn nào có <b>logo vượt khỏi vùng in</b>, đè cổ áo - bo tay, hoặc <b>tên / số in quá khổ</b>? Mở <a href="${ctx}/kiemtrabocuc" style="color:#8a6a1c;font-weight:700;">Kiểm tra lỗi bố cục &amp; vùng in</a>.</p>

            <div class="stat-row" id="statRow">
                <div class="stat"><div class="n" id="stChoDuyet" style="color:#b36b00">${soDonChoDuyet}</div><div class="l">Đơn mua chờ duyệt</div></div>
                <div class="stat"><div class="n" id="stMoi">${tk[0]}</div><div class="l">Mới</div><div class="muted">Thiết kế chưa xem</div></div>
                <div class="stat"><div class="n" id="stDaDuyet" style="color:#2f7d4a">${tk[1]}</div><div class="l">Đã duyệt</div><div class="muted">Đơn đã duyệt: <b id="stDonDaDuyet">${tkDon[1]}</b></div></div>
                <div class="stat"><div class="n" id="stTuChoi" style="color:#b3261e">${tk[2]}</div><div class="l">Từ chối</div><div class="muted">Đơn bị từ chối: <b id="stDonTuChoi">${tkDon[2]}</b> lần</div></div>
            </div>

            <%-- ===== DUYỆT ĐƠN MUA ÁO THIẾT KẾ: duyệt xong đơn mới hiện ở trang Cập nhật trạng thái đơn hàng ===== --%>
            <h2 class="panel-title" id="donmau" style="margin-top:6px;"><i class="fa-solid fa-cart-shopping"></i> Đơn đặt mua áo thiết kế</h2>
            <p class="rule-note" style="margin-top:-8px;"><i class="fa-solid fa-circle-info"></i> Khách đặt mua xong, đơn nằm ở đây <b>chờ bạn duyệt</b>. <b>Duyệt</b> thì đơn được đẩy sang trang <b>Cập nhật trạng thái đơn hàng</b> để xử lý tiếp (in, giao...). <b>Từ chối</b> (ghi lý do) thì đơn tự hủy và hoàn lại kho.</p>
            <div class="tabs">
                <a href="${ctx}/quanlythietkemauao?dh=cho&loc=${loc}&q=${fn:escapeXml(q)}#donmau" class="${dh == 'cho' ? 'on' : ''}">Chờ duyệt (${soDonChoDuyet})</a>
                <a href="${ctx}/quanlythietkemauao?dh=duyet&loc=${loc}&q=${fn:escapeXml(q)}#donmau" class="${dh == 'duyet' ? 'on' : ''}">Đã duyệt</a>
                <a href="${ctx}/quanlythietkemauao?dh=tuchoi&loc=${loc}&q=${fn:escapeXml(q)}#donmau" class="${dh == 'tuchoi' ? 'on' : ''}">Đã từ chối</a>
                <a href="${ctx}/quanlythietkemauao?dh=all&loc=${loc}&q=${fn:escapeXml(q)}#donmau" class="${dh == 'all' ? 'on' : ''}">Tất cả</a>
            </div>
            <div class="table-container" style="margin-bottom:34px;">
                <table class="tight">
                    <thead><tr><th>Đơn</th><th>Xem trước</th><th>Khách / Sản phẩm</th><th>Thiết kế</th><th>Trạng thái</th><th>Duyệt đơn</th></tr></thead>
                    <tbody>
                    <c:forEach var="d" items="${dsDonMau}">
                        <c:set var="m" value="${d.mauAo}"/>
                        <c:set var="lgd" value=""/><c:if test="${not empty m and m.coLogo}"><c:set var="lgd" value="${ctx}/image/${m.logo}"/></c:if>
                        <tr>
                            <td><b class="txt-gold">#ORD-${d.madonhang > 0 ? d.madonhang : d.matrangthai}</b><div class="sp-code">Dòng #${d.matrangthai}</div></td>
                            <td>
                                <c:if test="${not empty m}">
                                <div class="tkm-admin-thumb" data-ao data-phongto="1"
                                     data-than="${m.than}" data-tay="${m.tay}" data-co="${m.co}" data-botay="${m.botay}" data-vien="${m.vien}"
                                     data-hoatiet="${m.hoatiet}" data-kieu="${m.kieu}" data-vitri="${m.vitri}" data-cologo="${m.cologo}"
                                     data-logo="${fn:escapeXml(lgd)}" title="Bấm để xem lớn"></div>
                                <button type="button" class="btn3d-mini js-3d-mau" data-title="<c:out value='${m.ten}'/>">&#128085; Xem 3D</button>
                                </c:if>
                            </td>
                            <td style="text-align:left;">
                                <div class="sp-name"><c:out value="${not empty d.hoten ? d.hoten : '(khách)'}"/></div>
                                <div class="sp-code"><c:out value="${d.makhachhang}"/></div>
                                <div class="sp-code">Size <b><c:out value="${d.kichco}"/></b> &times; <b>${d.soluong}</b> áo</div>
                                <div class="sp-code">Thành tiền: <b><fmt:formatNumber value="${d.thanhtien}" type="number" groupingUsed="true"/>đ</b> (gồm phí thiết kế <fmt:formatNumber value="${d.phimau}" type="number" groupingUsed="true"/>đ/áo)</div>
                                <div class="sp-code">Đặt lúc: <c:out value="${d.ngaymua}"/></div>
                            </td>
                            <td style="text-align:left;">
                                <c:if test="${not empty m}">
                                    <div class="sp-name"><c:out value="${m.ten}"/></div>
                                    <div class="tkm-chips col">
                                        <span class="tkm-chip"><i style="background:${m.than}"></i><span>Thân</span>${m.than}</span>
                                        <span class="tkm-chip"><i style="background:${m.tay}"></i><span>Tay</span>${m.tay}</span>
                                        <span class="tkm-chip"><i style="background:${m.co}"></i><span>Cổ</span>${m.co}</span>
                                        <span class="tkm-chip"><i style="background:${m.botay}"></i><span>Bo tay</span>${m.botay}</span>
                                        <span class="tkm-chip"><i style="background:${m.vien}"></i><span>Viền</span>${m.vien}</span>
                                        <c:if test="${m.coHoaTiet}"><span class="tkm-chip"><i style="background:${m.hoatiet}"></i><span>${fn:escapeXml(m.tenKieu)}</span>${m.hoatiet}</span></c:if>
                                    </div>
                                    <c:if test="${m.coLogo}"><div class="muted" style="margin-top:4px;">Logo: ${fn:escapeXml(m.tenViTri)}, cỡ ${fn:escapeXml(m.tenCo)} - <a href="${fn:escapeXml(lgd)}" target="_blank" rel="noopener">xem ảnh</a></div></c:if>
                                </c:if>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${d.trangthaimau == 1}"><span class="badge badge-live">Đã duyệt</span><div class="muted">Duyệt <c:out value="${d.ngayduyet}"/></div></c:when>
                                    <c:when test="${d.trangthaimau == 2}"><span class="badge badge-hide">Từ chối</span><div class="muted"><c:out value="${d.ngayduyet}"/></div><div class="muted">Lý do: <c:out value="${d.ghichumau}"/></div></c:when>
                                    <c:when test="${d.tinhtrang == 3}"><span class="badge badge-muted">Khách đã hủy</span></c:when>
                                    <c:otherwise><span class="badge badge-pin">Chờ duyệt</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:if test="${d.trangthaimau == 0 && d.tinhtrang == 0}">
                                    <form action="${ctx}/quanlythietkemauao" method="POST" class="tkm-adm-form">
                                        <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="matrangthai" value="${d.matrangthai}">
                                        <input type="hidden" name="loc" value="${loc}">
                                        <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                        <input type="hidden" name="dh" value="${dh}">
                                        <input type="text" name="lydo" maxlength="255" placeholder="Lý do (bắt buộc nếu từ chối)">
                                        <div style="display:flex; gap:6px;">
                                            <button type="submit" name="action" value="duyetdon" class="btn-mokhoa btn-wide" onclick="return confirm('Duyệt đơn này và chuyển sang Cập nhật trạng thái đơn hàng?');">Duyệt</button>
                                            <button type="submit" name="action" value="tuchoidon" class="btn-xoa btn-wide" onclick="if (!this.form.lydo.value.trim()) { alert('Vui lòng ghi lý do từ chối.'); return false; } return confirm('Từ chối và HỦY đơn này?');">Từ chối</button>
                                        </div>
                                    </form>
                                </c:if>
                                <c:if test="${d.trangthaimau == 1}"><a class="btn-update btn-wide" href="${ctx}/capnhattrangthaiservlet">Cập nhật trạng thái &rarr;</a></c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty dsDonMau}"><tr><td colspan="6" class="empty-row">${dh == 'cho' ? 'Không có đơn áo thiết kế nào đang chờ duyệt.' : 'Không có đơn nào.'} (Nếu mới nâng cấp, kiểm tra đã chạy migration_thietkemau_duyetdon.sql chưa.)</td></tr></c:if>
                    </tbody>
                </table>
            </div>

            <h2 class="panel-title" id="thietke" style="margin-top:6px;"><i class="fa-solid fa-palette"></i> Thiết kế khách đã lưu</h2>
            <form action="${ctx}/quanlythietkemauao" method="GET" class="search-form">
                <input type="hidden" name="dh" value="${dh}">
                <div class="form-group"><label>Trạng thái</label>
                    <select name="loc">
                        <option value="all" ${loc == 'all' ? 'selected' : ''}>Tất cả</option>
                        <option value="0" ${loc == '0' ? 'selected' : ''}>Mới</option>
                        <option value="1" ${loc == '1' ? 'selected' : ''}>Đã duyệt</option>
                        <option value="2" ${loc == '2' ? 'selected' : ''}>Từ chối</option>
                    </select></div>
                <div class="form-group"><label>Tìm kiếm</label>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã / tên thiết kế / khách / mã HEX..."></div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
            </form>

            <div class="table-container">
                <table class="tight">
                    <thead><tr><th>Mã</th><th>Xem trước</th><th>Thiết kế / Khách</th><th>Màu từng bộ phận (HEX)</th><th>Logo</th><th>Trạng thái</th><th>Duyệt / phản hồi</th></tr></thead>
                    <tbody>
                    <c:forEach var="t" items="${dsThietKe}">
                        <c:set var="lg" value=""/><c:if test="${t.coLogo}"><c:set var="lg" value="${ctx}/image/${t.logo}"/></c:if>
                        <tr>
                            <td><b class="txt-gold">#TKM-${t.mathietke}</b></td>
                            <td>
                                <div class="tkm-admin-thumb" data-ao data-phongto="1"
                                     data-than="${t.mauthan}" data-tay="${t.mautay}" data-co="${t.mauco}" data-botay="${t.maubotay}" data-vien="${t.mauvien}"
                                     data-hoatiet="${t.mauhoatiet}" data-kieu="${t.kieuhoatiet}" data-vitri="${t.vitrilogo}" data-cologo="${t.cologo}"
                                     data-logo="${fn:escapeXml(lg)}" title="Bấm để xem lớn"></div>
                                <button type="button" class="btn3d-mini js-3d-mau" data-title="<c:out value='${t.tenthietke}'/>">&#128085; Xem 3D</button>
                            </td>
                            <td style="text-align:left;">
                                <div class="sp-name"><c:out value="${t.tenthietke}"/></div>
                                <div class="sp-code"><c:out value="${not empty t.hoten ? t.hoten : '(khách)'}"/></div>
                                <div class="sp-code"><c:out value="${t.makhachhang}"/></div>
                                <div class="sp-code">Lưu: <c:out value="${t.ngaytao}"/></div>
                                <c:if test="${not empty t.ghichu}"><div class="muted" style="margin-top:4px;">Ghi chú khách: <c:out value="${t.ghichu}"/></div></c:if>
                            </td>
                            <td style="text-align:left;">
                                <div class="tkm-chips col">
                                    <span class="tkm-chip"><i style="background:${t.mauthan}"></i><span>Thân</span>${t.mauthan}</span>
                                    <span class="tkm-chip"><i style="background:${t.mautay}"></i><span>Tay</span>${t.mautay}</span>
                                    <span class="tkm-chip"><i style="background:${t.mauco}"></i><span>Cổ</span>${t.mauco}</span>
                                    <span class="tkm-chip"><i style="background:${t.maubotay}"></i><span>Bo tay</span>${t.maubotay}</span>
                                    <span class="tkm-chip"><i style="background:${t.mauvien}"></i><span>Viền</span>${t.mauvien}</span>
                                    <span class="tkm-chip"><i style="background:${t.mauhoatiet}"></i><span>${fn:escapeXml(t.tenKieuHoaTiet)}</span><c:if test="${t.kieuhoatiet != 'none'}">${t.mauhoatiet}</c:if></span>
                                </div>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${t.coLogo}">
                                        <a href="${ctx}/image/${fn:escapeXml(t.logo)}" target="_blank" rel="noopener"><img class="tkm-admin-logo" src="${ctx}/image/${fn:escapeXml(t.logo)}" alt="Logo"></a>
                                        <div class="muted">${fn:escapeXml(t.tenViTriLogo)}<br>cỡ ${fn:escapeXml(t.tenCoLogo)}</div>
                                    </c:when>
                                    <c:otherwise><span class="muted">Không có</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${t.trangthai == 1}"><span class="badge badge-live">Đã duyệt</span></c:when>
                                    <c:when test="${t.trangthai == 2}"><span class="badge badge-hide">Từ chối</span></c:when>
                                    <c:otherwise><span class="badge badge-pin">Mới</span></c:otherwise>
                                </c:choose>
                                <div class="muted">Cập nhật <c:out value="${t.ngaycapnhat}"/></div>
                            </td>
                            <td>
                                <form action="${ctx}/quanlythietkemauao" method="POST" class="tkm-adm-form"
                                      onsubmit="if (this.trangthai.value === '2' && !this.ghichuadmin.value.trim()) { alert('Từ chối thiết kế thì phải ghi lý do để khách xem được.'); this.ghichuadmin.focus(); return false; } return true;">
                                    <input type="hidden" name="action" value="capnhat">
                                    <input type="hidden" name="csrfToken" value="${fn:escapeXml(csrfToken)}">
                                    <input type="hidden" name="mathietke" value="${t.mathietke}">
                                    <input type="hidden" name="loc" value="${loc}">
                                    <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                    <input type="hidden" name="dh" value="${dh}">
                                    <select name="trangthai">
                                        <option value="0" ${t.trangthai == 0 ? 'selected' : ''}>Mới</option>
                                        <option value="1" ${t.trangthai == 1 ? 'selected' : ''}>Đã duyệt</option>
                                        <option value="2" ${t.trangthai == 2 ? 'selected' : ''}>Từ chối (cần ghi lý do)</option>
                                    </select>
                                    <input type="text" name="ghichuadmin" maxlength="255" placeholder="Lý do / phản hồi cho khách (bắt buộc nếu từ chối)" value="<c:out value='${t.ghichuadmin}'/>">
                                    <button type="submit" class="btn-update">Lưu</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty dsThietKe}"><tr><td colspan="7" class="empty-row">Chưa có thiết kế nào${loc != 'all' or not empty q ? ' khớp bộ lọc' : ''}. (Nếu chưa từng có dữ liệu, kiểm tra đã chạy migration_thietkemau.sql chưa.)</td></tr></c:if>
                    </tbody>
                </table>
            </div>
        </div>
        <script src="${ctx}/js/lodi-thietkemau.js"></script>
        <script src="${ctx}/js/lodi-xem3d.js" charset="UTF-8"></script>
        <script>
            /* 4 thẻ thống kê tự nhảy số: hỏi server mỗi 5 giây, số nào đổi thì "nảy" lên */
            (function () {
                var ids = {choDuyet: 'stChoDuyet', moi: 'stMoi', daDuyet: 'stDaDuyet', tuChoi: 'stTuChoi', donDaDuyet: 'stDonDaDuyet', donTuChoi: 'stDonTuChoi'};
                function nhay(el) {
                    el.style.transition = 'transform .25s';
                    el.style.transform = 'scale(1.35)';
                    setTimeout(function () { el.style.transform = 'scale(1)'; }, 280);
                }
                function capNhat() {
                    if (document.hidden) { return; }
                    fetch('${ctx}/quanlythietkemauao?action=thongke', {credentials: 'same-origin', cache: 'no-store'})
                        .then(function (r) { return r.ok ? r.json() : null; })
                        .then(function (d) {
                            if (!d) { return; }
                            Object.keys(ids).forEach(function (k) {
                                var el = document.getElementById(ids[k]);
                                if (el && String(d[k]) !== el.textContent.trim()) {
                                    el.textContent = d[k];
                                    nhay(el);
                                }
                            });
                            var tab = document.querySelector('.tabs a');
                            if (tab && /^Chờ duyệt/.test(tab.textContent.trim())) { tab.textContent = 'Chờ duyệt (' + d.choDuyet + ')'; }
                        })
                        .catch(function () {});
                }
                setInterval(capNhat, 5000);
            })();
        </script>
    </body>
</html>
