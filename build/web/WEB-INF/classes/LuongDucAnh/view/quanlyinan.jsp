<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>In áo theo yêu cầu</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-xem3d.css">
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
            <div class="title-page">In áo theo yêu cầu</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>
        
        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="inan"/></jsp:include>
        
        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <h1>In Áo Theo Yêu Cầu</h1>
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

            <div class="tabs">
                <a href="${ctx}/quanlyinan?tab=donin" class="${tab == 'donin' ? 'on' : ''}"><i class="fa-solid fa-list-check"></i> Đơn in theo yêu cầu</a>
                <a href="${ctx}/quanlyinan?tab=kieu" class="${tab == 'kieu' ? 'on' : ''}"><i class="fa-solid fa-palette"></i> Danh sách thiết kế</a>
                <a href="${ctx}/baocaofontin"><i class="fa-solid fa-chart-column"></i> Báo cáo font &amp; mẫu in</a>
            </div>

            <c:choose>
            <%-- ================= TAB: DANH SÁCH THIẾT KẾ (KIỂU IN) ================= --%>
            <c:when test="${tab == 'kieu'}">
                <p class="rule-note"><i class="fa-solid fa-shirt"></i> Mỗi <b>kiểu in</b> là 1 thiết kế khách được chọn ở trang chi tiết sản phẩm (màu chữ + font + <b>phí in cho mỗi áo</b>). Khách nhập tên / số áo muốn in, phí in được cộng thẳng vào giá. Kiểu đã có đơn thì không xóa được - hãy <b>Ẩn</b>. Đơn cũ luôn giữ nguyên yêu cầu lúc đặt.</p>

                <c:set var="ed" value="${not empty kSua}"/>
                <form action="${ctx}/quanlyinan" method="POST" class="admin-form">
                    <input type="hidden" name="action" value="${ed ? 'suakieu' : 'taokieu'}">
                    <c:if test="${ed}"><input type="hidden" name="makieu" value="${kSua.makieu}"></c:if>
                    <div class="form-group" style="grid-column:span 2;"><label>Tên kiểu in</label>
                        <input type="text" name="tenkieu" maxlength="100" required placeholder="VD: In vàng Gold" value="<c:out value='${kSua.tenkieu}'/>"></div>
                    <div class="form-group"><label>Phí in mỗi áo (đ)</label>
                        <input type="number" name="phi" min="0" max="5000000" required placeholder="VD: 80000" value="${ed ? kSua.phi : ''}"></div>
                    <div class="form-group"><label>Màu chữ</label>
                        <input type="color" id="fMau" name="mauchu" value="${ed ? kSua.mauchu : '#FFFFFF'}" style="height:42px; padding:3px;"></div>
                    <div class="form-group"><label>Font chữ</label>
                        <select id="fFont" name="kieuchu">
                            <c:forEach var="f" items="${fonts}"><option value="${f.key}" ${ed and kSua.kieuchu == f.key ? 'selected' : ''}>${f.value}</option></c:forEach>
                        </select></div>
                    <div class="form-group"><label>Thứ tự hiển thị</label>
                        <input type="number" name="thutu" value="${ed ? kSua.thutu : 0}"></div>
                    <div class="form-group" style="grid-column:span 2;"><label>Mô tả (tùy chọn)</label>
                        <input type="text" name="mota" maxlength="255" placeholder="Hiển thị cho khách bên dưới tên kiểu" value="<c:out value='${kSua.mota}'/>"></div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them"><i class="fa-solid ${ed ? 'fa-floppy-disk' : 'fa-plus'}"></i> ${ed ? 'Lưu thay đổi' : 'Thêm kiểu in'}</button>
                        <c:if test="${ed}"><a href="${ctx}/quanlyinan?tab=kieu" class="btn-action btn-sua" style="text-decoration:none;">Hủy sửa</a></c:if>
                    </div>
                </form>
                <div class="pv-wrap"><div class="muted" style="margin-bottom:6px;">Xem trước (tên mẫu MESSI, số 10)</div>
                    <div class="in-preview" id="fPv"><div class="pv-ten" id="fPvTen">MESSI</div><div class="pv-so" id="fPvSo">10</div></div></div>

                <div class="table-container">
                    <table class="tight">
                        <thead><tr><th>Thiết kế</th><th>Mô tả</th><th>Font</th><th>Phí in / áo</th><th>Thứ tự</th><th>Đã dùng</th><th>Trạng thái</th><th>Hành động</th></tr></thead>
                        <tbody>
                        <c:forEach var="k" items="${dsKieu}">
                            <tr>
                                <td style="text-align:left;">
                                    <div style="display:flex; align-items:center; gap:12px;">
                                        <span class="mini-pv" data-c="${k.mauchu}"><span class="t fb-${k.kieuchu}" style="color:${k.mauchu}">MESSI</span><span class="n fb-${k.kieuchu}" style="color:${k.mauchu}">10</span></span>
                                        <div><div class="sp-name"><c:out value="${k.tenkieu}"/></div><div class="sp-code"><c:out value="${k.mauchu}"/></div></div>
                                    </div>
                                </td>
                                <td style="text-align:left;"><c:out value="${k.mota}"/></td>
                                <td><c:out value="${k.tenFont}"/></td>
                                <td><b><fmt:formatNumber value="${k.phi}" type="number" groupingUsed="true"/>đ</b></td>
                                <td><c:out value="${k.thutu}"/></td>
                                <td><c:out value="${k.soDaDung}"/></td>
                                <td><c:choose><c:when test="${k.trangthai}"><span class="badge badge-live">Đang bán</span></c:when><c:otherwise><span class="badge badge-hide">Đã ẩn</span></c:otherwise></c:choose></td>
                                <td>
                                    <div class="act">
                                        <a href="${ctx}/quanlyinan?tab=kieu&sua=${k.makieu}" class="btn-update btn-wide">Sửa</a>
                                        <form action="${ctx}/quanlyinan" method="POST">
                                            <input type="hidden" name="action" value="${k.trangthai ? 'tatkieu' : 'batkieu'}">
                                            <input type="hidden" name="makieu" value="${k.makieu}">
                                            <button type="submit" class="${k.trangthai ? 'btn-update' : 'btn-mokhoa'}">${k.trangthai ? 'Ẩn' : 'Bán'}</button>
                                        </form>
                                        <form action="${ctx}/quanlyinan" method="POST" onsubmit="return confirm('Xóa kiểu in này? (Chỉ xóa được khi chưa có trong giỏ / đơn hàng)');">
                                            <input type="hidden" name="action" value="xoakieu">
                                            <input type="hidden" name="makieu" value="${k.makieu}">
                                            <button type="submit" class="btn-xoa">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsKieu}"><tr><td colspan="8" class="empty-row">Chưa có kiểu in nào. Hãy thêm ở form phía trên (nếu báo lỗi, kiểm tra đã chạy migration_inan.sql chưa).</td></tr></c:if>
                        </tbody>
                    </table>
                </div>
            </c:when>

            <%-- ================= TAB: ĐƠN IN THEO YÊU CẦU ================= --%>
            <c:otherwise>
                <p class="rule-note"><i class="fa-solid fa-shirt"></i> Danh sách áo khách <b>đặt in tên / số</b>. In xong hãy chuyển sang <b>Đã in xong</b> - đơn có in <b>chỉ xác nhận đơn được khi đã in xong</b> (ở trang Cập nhật trạng thái). Đơn đã vào in thì khách không hủy / hoàn trả được. Đơn bị hủy tự hiện ở mục "Đơn đã hủy".</p>

                <div class="stat-row">
                    <div class="stat"><div class="n st-in-0">${tk[0]}</div><div class="l">Chờ in</div></div>
                    <div class="stat"><div class="n st-in-1">${tk[1]}</div><div class="l">Đang in</div></div>
                    <div class="stat"><div class="n st-in-2">${tk[2]}</div><div class="l">Đã in xong</div></div>
                    <div class="stat"><div class="n">${tk[3]}</div><div class="l">Đơn đã hủy</div></div>
                </div>

                <form action="${ctx}/quanlyinan" method="GET" class="search-form">
                    <input type="hidden" name="tab" value="donin">
                    <div class="form-group"><label>Tiến độ in</label>
                        <select name="loc">
                            <option value="all" ${loc == 'all' ? 'selected' : ''}>Tất cả</option>
                            <option value="0" ${loc == '0' ? 'selected' : ''}>Chờ in</option>
                            <option value="1" ${loc == '1' ? 'selected' : ''}>Đang in</option>
                            <option value="2" ${loc == '2' ? 'selected' : ''}>Đã in xong</option>
                            <option value="huy" ${loc == 'huy' ? 'selected' : ''}>Đơn đã hủy</option>
                        </select></div>
                    <div class="form-group"><label>Tìm kiếm</label>
                        <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã đơn / tên in / số / khách..."></div>
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
                </form>

                <div class="table-container">
                    <table class="tight">
                        <thead><tr><th>Đơn / Khách</th><th>Sản phẩm</th><th>Nội dung in</th><th>Kiểu in</th><th>SL</th><th>Tình trạng đơn</th><th class="act-col">Tiến độ in</th></tr></thead>
                        <tbody>
                        <c:forEach var="y" items="${dsYeuCau}">
                            <tr>
                                <td style="text-align:left;"><b class="txt-gold">#ORD-${y.madonhang}</b>
                                    <div class="sp-code"><c:out value="${y.hoten}"/></div>
                                    <div class="sp-code"><c:out value="${y.makhachhang}"/></div>
                                    <div class="sp-code"><c:out value="${y.ngaymua}"/></div></td>
                                <td style="text-align:left;">
                                    <div style="display:flex; align-items:center; gap:10px;">
                                        <img class="thumb-sm" src="${ctx}/image/${not empty y.hinhanh ? y.hinhanh : 'default-prod.png'}" alt="">
                                        <div><div class="sp-name"><c:out value="${not empty y.tensanpham ? y.tensanpham : y.masanpham}"/></div><c:if test="${not empty y.loaiao}"><div style="margin:2px 0;"><span style="display:inline-block;padding:1px 8px;border-radius:999px;background:rgba(80,110,160,.14);color:#2c4a7c;font-size:11px;font-weight:700;">&#9917; <c:out value="${y.loaiaoTen}"/><c:if test="${not empty y.chucdanh}"> &middot; <c:out value="${y.chucdanh}"/></c:if></span></div></c:if><div class="sp-code">Size <c:out value="${y.kichco}"/></div></div>
                                    </div>
                                </td>
                                <td>
                                    <span class="mini-pv" data-c="${y.mauin}">
                                        <c:if test="${not empty y.tenin}"><span class="t fb-${y.fontin}" style="color:${y.mauin}"><c:out value="${y.tenin}"/></span></c:if>
                                        <c:if test="${not empty y.soin}"><span class="n fb-${y.fontin}" style="color:${y.mauin}"><c:out value="${y.soin}"/></span></c:if>
                                    </span>
<br><button type="button" class="btn3d-mini js-3d" data-name="<c:out value='${y.tenin}'/>" data-so="<c:out value='${y.soin}'/>" data-font="<c:out value='${y.fontin}'/>" data-mau="<c:out value='${y.mauin}'/>" data-kieu="<c:out value='${y.tenkieuin}'/>" data-title="<c:out value='${not empty y.tensanpham ? y.tensanpham : y.masanpham}'/>">&#128085; Xem áo 3D</button>
                                </td>
                                <td><c:out value="${y.tenkieuin}"/><div class="muted">+<fmt:formatNumber value="${y.phiin}" type="number" groupingUsed="true"/>đ/áo</div></td>
                                <td><b><c:out value="${y.soluong}"/></b><c:if test="${y.soluong > 1}"><div class="muted">in ${y.soluong} áo giống nhau</div></c:if></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${y.tinhtrang == 0}"><span class="badge badge-pin">Chờ xác nhận</span></c:when>
                                        <c:when test="${y.tinhtrang == 5}"><span class="badge badge-pin">Đã xác nhận</span></c:when>
                                        <c:when test="${y.tinhtrang == 1}"><span class="badge badge-live">Đang giao</span></c:when>
                                        <c:when test="${y.tinhtrang == 4}"><span class="badge badge-live">Đã giao</span></c:when>
                                        <c:when test="${y.tinhtrang == 2}"><span class="badge badge-muted">Đã nhận</span></c:when>
                                        <c:otherwise><span class="badge badge-hide">Đã hủy</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="act-col">
                                    <c:choose>
                                        <c:when test="${y.daHuy}"><span class="muted">Đơn đã hủy - không in</span></c:when>
                                        <c:otherwise>
                                            <form action="${ctx}/quanlyinan" method="POST" class="in-act">
                                                <input type="hidden" name="action" value="capnhatin">
                                                <input type="hidden" name="matrangthai" value="${y.matrangthai}">
                                                <input type="hidden" name="loc" value="${loc}">
                                                <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                                <div class="act">
                                                    <select name="trangthaiin" class="st-in-${y.trangthaiin}">
                                                        <option value="0" ${y.trangthaiin == 0 ? 'selected' : ''}>Chờ in</option>
                                                        <option value="1" ${y.trangthaiin == 1 ? 'selected' : ''}>Đang in</option>
                                                        <option value="2" ${y.trangthaiin == 2 ? 'selected' : ''}>Đã in xong</option>
                                                    </select>
                                                    <input type="text" name="ghichuin" maxlength="255" placeholder="Ghi chú (tùy chọn)" value="<c:out value='${y.ghichuin}'/>">
                                                    <button type="submit" class="btn-update">Lưu</button>
                                                </div>
                                            </form>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsYeuCau}"><tr><td colspan="7" class="empty-row">Chưa có đơn in theo yêu cầu nào${loc != 'all' or not empty q ? ' khớp bộ lọc' : ''}.</td></tr></c:if>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
            </c:choose>
        </div>

        <script>
            // Chọn nền sáng / tối cho khung xem trước tùy độ sáng của màu chữ để luôn đọc được
            function nenTheoMau(hex) {
                var m = /^#?([0-9a-f]{6})$/i.exec(hex || '');
                if (!m) return '#2a2a2e';
                var n = parseInt(m[1], 16), r = (n >> 16) & 255, g = (n >> 8) & 255, b = n & 255;
                return (0.299 * r + 0.587 * g + 0.114 * b) / 255 < 0.35 ? '#e9e6dc' : '#2a2a2e';
            }
            document.querySelectorAll('.mini-pv[data-c]').forEach(function (el) {
                el.style.background = nenTheoMau(el.getAttribute('data-c'));
            });
            (function () {
                var mau = document.getElementById('fMau'), font = document.getElementById('fFont');
                if (!mau) return;
                var pv = document.getElementById('fPv'), t = document.getElementById('fPvTen'), n = document.getElementById('fPvSo');
                function ve() {
                    pv.style.background = nenTheoMau(mau.value);
                    t.style.color = n.style.color = mau.value;
                    t.className = 'pv-ten fb-' + font.value;
                    n.className = 'pv-so fb-' + font.value;
                }
                mau.addEventListener('input', ve);
                font.addEventListener('change', ve);
                ve();
            })();
        </script>
    <script src="${pageContext.request.contextPath}/js/lodi-xem3d.js" charset="UTF-8"></script>
</body>
</html>
