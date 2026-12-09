<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Lịch sử thiết kế áo</title>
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
            <div class="title-page">Lịch sử thiết kế áo</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="lichsuthietke"/></jsp:include>

        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <h1>Thiết Kế Áo Đã Lưu &amp; Lịch Sử Thiết Kế</h1>
            <div class="title-line"></div>

            <p class="rule-note"><i class="fa-solid fa-eye"></i> Trang <b>chỉ xem</b>: danh sách <b>thiết kế màu áo khách đã lưu</b> và <b>lịch sử các lần khách đặt mua áo thiết kế</b>. Việc duyệt / từ chối thiết kế và đơn do bộ phận <b>Quản lý sản phẩm</b> xử lý ở trang Thiết kế màu áo.</p>

            <div class="stat-row">
                <div class="stat"><div class="n">${tkThongKe[0]}</div><div class="l">Thiết kế đã lưu</div></div>
                <div class="stat"><div class="n" style="color:#8a6a1c">${tkThongKe[1]}</div><div class="l">Lần đặt mua áo thiết kế</div></div>
                <div class="stat"><div class="n" style="color:#2f7d4a">${tkThongKe[2]}</div><div class="l">Đã giao thành công</div></div>
                <div class="stat"><div class="n" style="color:#2f7d4a"><fmt:formatNumber value="${tkThongKe[3]}" type="number" groupingUsed="true"/>đ</div><div class="l">Doanh thu áo thiết kế (đã nhận)</div></div>
            </div>

            <div class="tabs">
                <a href="${ctx}/lichsuthietke?tab=luu" class="${tab == 'luu' ? 'on' : ''}">Thiết kế đã lưu</a>
                <a href="${ctx}/lichsuthietke?tab=lichsu" class="${tab == 'lichsu' ? 'on' : ''}">Lịch sử thiết kế đã thực hiện</a>
            </div>

            <c:choose>
            <%-- ===================== TAB 1: THIẾT KẾ ĐÃ LƯU ===================== --%>
            <c:when test="${tab == 'luu'}">
                <form action="${ctx}/lichsuthietke" method="GET" class="search-form">
                    <input type="hidden" name="tab" value="luu">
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
                        <thead><tr><th>Mã</th><th>Xem trước</th><th>Thiết kế / Khách</th><th>Màu từng bộ phận (HEX)</th><th>Logo</th><th>Số lần đặt</th><th>Trạng thái</th><th>Ngày lưu / cập nhật</th></tr></thead>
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
                                <td>
                                    <b><c:out value="${t.tenthietke}"/></b><br>
                                    <span class="muted"><c:out value="${t.hoten}"/></span><br>
                                    <span class="muted"><c:out value="${t.makhachhang}"/></span>
                                    <c:if test="${not empty t.ghichu}"><br><span class="muted">Ghi chú: <c:out value="${t.ghichu}"/></span></c:if>
                                </td>
                                <td style="font-family:Consolas,monospace;font-size:12px;line-height:1.7;">
                                    Thân <b>${t.mauthan}</b> · Tay <b>${t.mautay}</b> · Cổ <b>${t.mauco}</b><br>
                                    Bo tay <b>${t.maubotay}</b> · Viền <b>${t.mauvien}</b><br>
                                    Họa tiết: <c:out value="${t.tenKieuHoaTiet}"/><c:if test="${t.kieuhoatiet != 'none'}"> <b>${t.mauhoatiet}</b></c:if>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.coLogo}">Có<br><span class="muted"><c:out value="${t.tenViTriLogo}"/> · cỡ <c:out value="${t.tenCoLogo}"/></span></c:when>
                                        <c:otherwise><span class="muted">Không</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td><b>${t.soLanDat}</b></td>
                                <td>
                                    <span class="badge ${t.classTrangThai}"><c:out value="${t.tenTrangThai}"/></span>
                                    <c:if test="${t.trangthai == 2 && not empty t.ghichuadmin}"><br><span class="muted">Lý do: <c:out value="${t.ghichuadmin}"/></span></c:if>
                                </td>
                                <td class="muted">Lưu: ${t.ngaytao}<br>Cập nhật: ${t.ngaycapnhat}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsThietKe}">
                            <tr><td colspan="8" style="text-align:center;padding:30px;color:#6b685f;">Chưa có thiết kế nào phù hợp.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </c:when>

            <%-- ===================== TAB 2: LỊCH SỬ THIẾT KẾ ĐÃ THỰC HIỆN ===================== --%>
            <c:otherwise>
                <form action="${ctx}/lichsuthietke" method="GET" class="search-form">
                    <input type="hidden" name="tab" value="lichsu">
                    <div class="form-group"><label>Kết quả duyệt</label>
                        <select name="dh">
                            <option value="all" ${dh == 'all' ? 'selected' : ''}>Tất cả</option>
                            <option value="cho" ${dh == 'cho' ? 'selected' : ''}>Chờ duyệt</option>
                            <option value="duyet" ${dh == 'duyet' ? 'selected' : ''}>Đã duyệt</option>
                            <option value="tuchoi" ${dh == 'tuchoi' ? 'selected' : ''}>Bị từ chối</option>
                        </select></div>
                    <div class="form-group"><label>Tìm kiếm</label>
                        <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã đơn / tên thiết kế / khách..."></div>
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
                </form>
                <div class="table-container">
                    <table class="tight">
                        <thead><tr><th>Đơn</th><th>Xem trước (lúc đặt)</th><th>Thiết kế / Khách</th><th>Size · SL</th><th>Thành tiền</th><th>Duyệt thiết kế</th><th>Trạng thái đơn</th><th>Thời gian</th></tr></thead>
                        <tbody>
                        <c:forEach var="m" items="${dsLichSu}">
                            <c:set var="tkm" value="${m.mauAo}"/>
                            <tr>
                                <td><b class="txt-gold"><c:choose><c:when test="${m.madonhang > 0}">#DH-${m.madonhang}</c:when><c:otherwise>#TT-${m.matrangthai}</c:otherwise></c:choose></b></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty tkm}">
                                            <c:set var="lgd" value=""/><c:if test="${tkm.coLogo}"><c:set var="lgd" value="${ctx}/image/${tkm.logo}"/></c:if>
                                            <div class="tkm-admin-thumb" data-ao data-phongto="1"
                                                 data-than="${tkm.than}" data-tay="${tkm.tay}" data-co="${tkm.co}" data-botay="${tkm.botay}" data-vien="${tkm.vien}"
                                                 data-hoatiet="${tkm.hoatiet}" data-kieu="${tkm.kieu}" data-vitri="${tkm.vitri}" data-cologo="${tkm.cologo}"
                                                 data-logo="${fn:escapeXml(lgd)}" title="Bấm để xem lớn"></div>
                                            <button type="button" class="btn3d-mini js-3d-mau" data-title="<c:out value='${tkm.ten}'/>">&#128085; Xem 3D</button>
                                        </c:when>
                                        <c:otherwise><span class="muted">Không đọc được bản chụp</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <b><c:out value="${empty m.tenthietke ? (not empty tkm ? tkm.ten : 'Thiết kế đã xóa') : m.tenthietke}"/></b><br>
                                    <span class="muted"><c:out value="${m.hoten}"/></span><br>
                                    <span class="muted"><c:out value="${m.makhachhang}"/></span>
                                </td>
                                <td><c:out value="${m.kichco}"/> · x${m.soluong}</td>
                                <td><b><fmt:formatNumber value="${m.thanhtien}" type="number" groupingUsed="true"/>đ</b><br><span class="muted">gồm phí thiết kế <fmt:formatNumber value="${m.phimau}" type="number" groupingUsed="true"/>đ</span></td>
                                <td>
                                    <span class="badge ${m.classDuyet}"><c:out value="${m.tenDuyet}"/></span>
                                    <c:if test="${m.trangthaimau == 2 && not empty m.ghichumau}"><br><span class="muted">Lý do: <c:out value="${m.ghichumau}"/></span></c:if>
                                    <c:if test="${not empty m.ngayduyet && m.trangthaimau != 0}"><br><span class="muted">${m.ngayduyet}</span></c:if>
                                </td>
                                <td><span class="badge ${m.classTinhTrang}"><c:out value="${m.tenTinhTrang}"/></span></td>
                                <td class="muted">Đặt: ${m.ngaymua}</td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsLichSu}">
                            <tr><td colspan="8" style="text-align:center;padding:30px;color:#6b685f;">Chưa có lần đặt mua áo thiết kế nào phù hợp.</td></tr>
                        </c:if>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
            </c:choose>
        </div>

        <script src="${ctx}/js/lodi-thietkemau.js"></script>
        <script src="${ctx}/js/lodi-xem3d.js" charset="UTF-8"></script>
    </body>
</html>
