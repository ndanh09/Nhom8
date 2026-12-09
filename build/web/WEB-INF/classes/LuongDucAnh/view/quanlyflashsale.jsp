<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý Flash Sale</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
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
            .sp-tabs{display:flex; gap:8px; flex-wrap:wrap; margin-bottom:22px;}
            .sp-tabs a{padding:10px 22px; border-radius:8px; border:1px solid rgba(201,162,75,0.5); color:#8a6a1c; text-decoration:none; font-weight:700; font-size:13.5px; background:transparent;}
            .sp-tabs a.on{background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; border-color:transparent;}
</style>
    </head>
    <body>
        <div class="header">           
            <div class="title-page">Quản lý Flash Sale</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>
        
        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="flashsale"/></jsp:include>
        
        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="flashsale"/></jsp:include>
            <h1>Quản Lý Flash Sale</h1>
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

            <c:choose>
            <%-- ================= CHI TIẾT 1 CHƯƠNG TRÌNH ================= --%>
            <c:when test="${not empty ct}">
                <a href="${ctx}/quanlyflashsale" class="back-link"><i class="fa-solid fa-arrow-left"></i> Danh sách chương trình</a>

                <div class="stat-row">
                    <div class="stat"><div class="n" style="font-size:18px;">
                        <c:choose>
                            <c:when test="${ct.tinhtrang == 'DANG_CHAY'}"><span class="badge badge-live">Đang diễn ra</span></c:when>
                            <c:when test="${ct.tinhtrang == 'SAP_DIEN_RA'}"><span class="badge badge-pin">Sắp diễn ra</span></c:when>
                            <c:when test="${ct.tinhtrang == 'DA_KET_THUC'}"><span class="badge badge-muted">Đã kết thúc</span></c:when>
                            <c:otherwise><span class="badge badge-hide">Đã tắt</span></c:otherwise>
                        </c:choose>
                        <c:if test="${ct.tinhtrang == 'DANG_CHAY'}"><div class="muted" style="margin-top:6px;">Còn lại: <span class="countdown" data-giay="${ct.conLaiGiay}">--:--:--</span></div></c:if>
                    </div><div class="l">Trạng thái</div></div>
                    <div class="stat"><div class="n">-<c:out value="${ct.phantram}"/>%</div><div class="l">% giảm của chương trình</div></div>
                    <div class="stat"><div class="n"><c:out value="${ct.daBan}"/></div><div class="l">Sản phẩm đã bán (không tính đơn hủy)</div></div>
                    <div class="stat"><div class="n" style="font-size:22px;"><fmt:formatNumber value="${ct.doanhThu}" type="number" groupingUsed="true"/>đ</div><div class="l">Doanh thu</div></div>
                </div>

                <form action="${ctx}/quanlyflashsale" method="POST" class="admin-form">
                    <input type="hidden" name="action" value="sua">
                    <input type="hidden" name="ma" value="${ct.maflash}">
                    <div class="form-group" style="grid-column:span 2;"><label>Tên chương trình</label>
                        <input type="text" name="tenchuongtrinh" maxlength="150" required value="<c:out value='${ct.tenchuongtrinh}'/>"></div>
                    <div class="form-group"><label>Phạm vi áp dụng</label>
                        <select name="phamvi">
                            <option value="tatca" ${ct.apdungtatca ? 'selected' : ''}>Toàn bộ sản phẩm</option>
                            <option value="chonsp" ${ct.apdungtatca ? '' : 'selected'}>Chỉ các sản phẩm được chọn</option>
                        </select></div>
                    <div class="form-group"><label>% giảm mặc định (1 - ${phanTramToiDa})</label>
                        <input type="number" name="phantram" min="1" max="${phanTramToiDa}" required value="${ct.phantram}"></div>
                    <div class="form-group"><label>Bắt đầu</label><input type="datetime-local" name="batdau" required value="${ct.batdauInput}"></div>
                    <div class="form-group"><label>Kết thúc</label><input type="datetime-local" name="ketthuc" required value="${ct.ketthucInput}"></div>
                    <div class="form-group" style="grid-column:span 2;"><label>Mô tả (tùy chọn)</label>
                        <input type="text" name="mota" maxlength="255" value="<c:out value='${ct.mota}'/>"></div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-floppy-disk"></i> Lưu thay đổi</button>
                    </div>
                </form>

                <div class="act" style="justify-content:flex-start; margin-bottom:10px;">
                    <form action="${ctx}/quanlyflashsale" method="POST">
                        <input type="hidden" name="action" value="${ct.trangthai ? 'tat' : 'bat'}">
                        <input type="hidden" name="ma" value="${ct.maflash}">
                        <input type="hidden" name="tuChiTiet" value="1">
                        <button type="submit" class="btn-action ${ct.trangthai ? 'btn-sua' : 'btn-them'}">
                            <i class="fa-solid ${ct.trangthai ? 'fa-pause' : 'fa-play'}"></i> ${ct.trangthai ? 'Tắt chương trình' : 'Bật chương trình'}</button>
                    </form>
                    <form action="${ctx}/quanlyflashsale" method="POST" onsubmit="return confirm('Xóa chương trình này? (Chỉ xóa được khi chưa có đơn hàng nào)');">
                        <input type="hidden" name="action" value="xoa">
                        <input type="hidden" name="ma" value="${ct.maflash}">
                        <button type="submit" class="btn-action btn-sua" style="color:#b3261e; border-color:#b3261e !important;"><i class="fa-solid fa-trash"></i> Xóa</button>
                    </form>
                </div>

                <c:choose>
                <c:when test="${ct.apdungtatca}">
                    <div class="info-box"><i class="fa-solid fa-circle-info"></i>
                        Chương trình đang áp dụng giảm <b><c:out value="${ct.phantram}"/>%</b> cho <b>TOÀN BỘ sản phẩm</b> trong khung giờ trên.
                        Muốn chỉ giảm một số sản phẩm (hoặc giảm % khác nhau / giới hạn số suất), hãy đổi <b>Phạm vi áp dụng</b> sang
                        "Chỉ các sản phẩm được chọn" rồi bấm Lưu.</div>
                </c:when>
                <c:otherwise>
                    <h2 class="panel-title">Sản phẩm trong chương trình (<c:out value="${fn:length(dsSp)}"/>)</h2>
                    <div class="table-container">
                        <table class="tight">
                            <thead><tr><th>Sản phẩm</th><th>Giá gốc</th><th>% giảm</th><th>Giá Flash</th><th>Tồn kho</th><th>Số suất (đã bán)</th><th class="act-col">Cập nhật</th></tr></thead>
                            <tbody>
                            <c:forEach var="p" items="${dsSp}">
                                <tr>
                                    <td style="text-align:left;">
                                        <div style="display:flex; align-items:center; gap:12px;">
                                            <img class="thumb-sm" src="${ctx}/image/${not empty p.hinhanh ? p.hinhanh : 'default-prod.png'}" alt="">
                                            <div><div class="sp-name"><c:out value="${p.tensanpham}"/></div><div class="sp-code">Mã gốc: <c:out value="${p.magoc}"/></div></div>
                                        </div>
                                    </td>
                                    <td><span class="price-old"><fmt:formatNumber value="${p.giaGoc}" type="number" groupingUsed="true"/>đ</span></td>
                                    <td><b>-<c:out value="${p.phantramApDung}"/>%</b><c:if test="${empty p.phantramRieng}"><div class="muted">theo chương trình</div></c:if></td>
                                    <td><span class="price-new"><fmt:formatNumber value="${p.giaFlash}" type="number" groupingUsed="true"/>đ</span></td>
                                    <td><c:out value="${p.tongTon}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${p.soluong > 0}"><b><c:out value="${p.daBan}"/>/<c:out value="${p.soluong}"/></b>
                                                <c:if test="${p.conLai == 0}"><div class="muted" style="color:#b3261e;">Hết suất</div></c:if></c:when>
                                            <c:otherwise><span class="muted">Không giới hạn</span> (đã bán <c:out value="${p.daBan}"/>)</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="act-col">
                                        <div class="act">
                                            <form action="${ctx}/quanlyflashsale" method="POST">
                                                <input type="hidden" name="action" value="suasp">
                                                <input type="hidden" name="ma" value="${ct.maflash}">
                                                <input type="hidden" name="id" value="${p.id}">
                                                <input type="number" name="phantram" min="1" max="${phanTramToiDa}" placeholder="% riêng" title="% giảm riêng (để trống = theo chương trình)" value="${p.phantramRieng}">
                                                <input type="number" name="soluong" min="0" placeholder="Suất" title="Số suất Flash Sale (0 = không giới hạn)" value="${p.soluong}">
                                                <button type="submit" class="btn-update">Lưu</button>
                                            </form>
                                            <form action="${ctx}/quanlyflashsale" method="POST" onsubmit="return confirm('Bỏ sản phẩm này khỏi chương trình?');">
                                                <input type="hidden" name="action" value="xoasp">
                                                <input type="hidden" name="ma" value="${ct.maflash}">
                                                <input type="hidden" name="id" value="${p.id}">
                                                <button type="submit" class="btn-xoa">Bỏ</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty dsSp}"><tr><td colspan="7" class="empty-row">Chưa có sản phẩm nào - chương trình sẽ không giảm giá gì cho tới khi bạn thêm sản phẩm ở bên dưới.</td></tr></c:if>
                            </tbody>
                        </table>
                    </div>

                    <h2 class="panel-title">Thêm sản phẩm vào chương trình</h2>
                    <form action="${ctx}/quanlyflashsale" method="POST" id="formThem">
                        <input type="hidden" name="action" value="themsp">
                        <input type="hidden" name="ma" value="${ct.maflash}">
                        <div class="search-form">
                            <div class="form-group"><label>Tìm sản phẩm</label><input type="text" id="timSp" placeholder="Nhập tên / mã gốc..."></div>
                            <div class="form-group"><label>% giảm riêng (tùy chọn)</label><input type="number" name="phantram" min="1" max="${phanTramToiDa}" placeholder="Theo chương trình" style="width:170px;"></div>
                            <div class="form-group"><label>Số suất (0 = không giới hạn)</label><input type="number" name="soluong" min="0" value="0" style="width:170px;"></div>
                            <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-plus"></i> Thêm các sản phẩm đã tích</button>
                        </div>
                        <div class="cand-wrap">
                            <table class="tight">
                                <thead><tr><th style="width:44px;"><input type="checkbox" id="chonHet" title="Chọn tất cả đang hiển thị"></th><th>Sản phẩm</th><th>Danh mục</th><th>Giá gốc</th><th>Tồn kho</th></tr></thead>
                                <tbody>
                                <c:forEach var="u" items="${dsUngVien}">
                                    <tr class="cand" data-key="<c:out value='${u.tensanpham} ${u.magoc}'/>">
                                        <td><input type="checkbox" name="magoc" value="<c:out value='${u.magoc}'/>"></td>
                                        <td style="text-align:left;">
                                            <div style="display:flex; align-items:center; gap:12px;">
                                                <img class="thumb-sm" src="${ctx}/image/${not empty u.hinhanh ? u.hinhanh : 'default-prod.png'}" alt="">
                                                <div><div class="sp-name"><c:out value="${u.tensanpham}"/></div><div class="sp-code">Mã gốc: <c:out value="${u.magoc}"/></div></div>
                                            </div>
                                        </td>
                                        <td><c:out value="${u.danhmuc}"/></td>
                                        <td><fmt:formatNumber value="${u.giaGoc}" type="number" groupingUsed="true"/>đ</td>
                                        <td><c:out value="${u.tongTon}"/></td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty dsUngVien}"><tr><td colspan="5" class="empty-row">Không còn sản phẩm nào để thêm.</td></tr></c:if>
                                </tbody>
                            </table>
                        </div>
                    </form>
                </c:otherwise>
                </c:choose>
            </c:when>

            <%-- ================= DANH SÁCH CHƯƠNG TRÌNH ================= --%>
            <c:otherwise>
                <p class="rule-note"><i class="fa-solid fa-bolt"></i> Flash Sale là giảm giá <b>thật</b>: trong khung giờ đã đặt, khách thấy giá giảm ở trang chủ / sản phẩm / chi tiết và <b>giỏ hàng + thanh toán tính đúng giá giảm</b>. Hết giờ (hoặc bấm Tắt) giá tự về như cũ. Nhiều chương trình cùng chạy thì sản phẩm lấy mức giá thấp nhất (không cộng dồn). Mã giảm giá vẫn dùng được cộng thêm.</p>

                <div class="stat-row">
                    <div class="stat"><div class="n"><c:out value="${tkTong}"/></div><div class="l">Tổng chương trình</div></div>
                    <div class="stat"><div class="n"><c:out value="${tkDangChay}"/></div><div class="l">Đang diễn ra</div></div>
                    <div class="stat"><div class="n"><c:out value="${tkSapDienRa}"/></div><div class="l">Sắp diễn ra</div></div>
                    <div class="stat"><div class="n"><c:out value="${tkDaBan}"/></div><div class="l">Sản phẩm đã bán qua Flash Sale</div></div>
                </div>

                <form action="${ctx}/quanlyflashsale" method="POST" class="admin-form">
                    <input type="hidden" name="action" value="tao">
                    <div class="form-group" style="grid-column:span 2;"><label>Tên chương trình</label>
                        <input type="text" name="tenchuongtrinh" maxlength="150" required placeholder="VD: Flash Sale 11.11"></div>
                    <div class="form-group"><label>Phạm vi áp dụng</label>
                        <select name="phamvi">
                            <option value="tatca">Toàn bộ sản phẩm</option>
                            <option value="chonsp">Chỉ các sản phẩm được chọn</option>
                        </select></div>
                    <div class="form-group"><label>% giảm (1 - ${phanTramToiDa})</label>
                        <input type="number" name="phantram" min="1" max="${phanTramToiDa}" required placeholder="VD: 30"></div>
                    <div class="form-group"><label>Bắt đầu</label><input type="datetime-local" name="batdau" required></div>
                    <div class="form-group"><label>Kết thúc</label><input type="datetime-local" name="ketthuc" required></div>
                    <div class="form-group" style="grid-column:span 2;"><label>Mô tả (tùy chọn)</label>
                        <input type="text" name="mota" maxlength="255" placeholder="Hiển thị cho khách ở banner Flash Sale"></div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-bolt"></i> Tạo chương trình</button>
                    </div>
                </form>

                <div class="table-container">
                    <table class="tight">
                        <thead><tr><th>Chương trình</th><th>Phạm vi</th><th>% giảm</th><th>Thời gian</th><th>Trạng thái</th><th>Đã bán</th><th>Doanh thu</th><th>Hành động</th></tr></thead>
                        <tbody>
                        <c:forEach var="f" items="${dsFlash}">
                            <tr>
                                <td style="text-align:left;"><a href="${ctx}/quanlyflashsale?ma=${f.maflash}" class="sp-name" style="text-decoration:none;"><c:out value="${f.tenchuongtrinh}"/></a>
                                    <c:if test="${not empty f.mota}"><div class="sp-code"><c:out value="${f.mota}"/></div></c:if></td>
                                <td><c:choose><c:when test="${f.apdungtatca}">Toàn bộ sản phẩm</c:when><c:otherwise><c:out value="${f.soSanPham}"/> sản phẩm</c:otherwise></c:choose></td>
                                <td><b>-<c:out value="${f.phantram}"/>%</b></td>
                                <td><div><c:out value="${f.batdauText}"/></div><div class="muted">đến <c:out value="${f.ketthucText}"/></div></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${f.tinhtrang == 'DANG_CHAY'}"><span class="badge badge-live">Đang diễn ra</span><div class="muted">Còn <span class="countdown" data-giay="${f.conLaiGiay}">--:--:--</span></div></c:when>
                                        <c:when test="${f.tinhtrang == 'SAP_DIEN_RA'}"><span class="badge badge-pin">Sắp diễn ra</span></c:when>
                                        <c:when test="${f.tinhtrang == 'DA_KET_THUC'}"><span class="badge badge-muted">Đã kết thúc</span></c:when>
                                        <c:otherwise><span class="badge badge-hide">Đã tắt</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td><c:out value="${f.daBan}"/></td>
                                <td><fmt:formatNumber value="${f.doanhThu}" type="number" groupingUsed="true"/>đ</td>
                                <td>
                                    <div class="act">
                                        <a href="${ctx}/quanlyflashsale?ma=${f.maflash}" class="btn-update btn-wide">Chi tiết</a>
                                        <form action="${ctx}/quanlyflashsale" method="POST">
                                            <input type="hidden" name="action" value="${f.trangthai ? 'tat' : 'bat'}">
                                            <input type="hidden" name="ma" value="${f.maflash}">
                                            <button type="submit" class="${f.trangthai ? 'btn-update' : 'btn-mokhoa'}">${f.trangthai ? 'Tắt' : 'Bật'}</button>
                                        </form>
                                        <form action="${ctx}/quanlyflashsale" method="POST" onsubmit="return confirm('Xóa chương trình này? (Chỉ xóa được khi chưa có đơn hàng nào)');">
                                            <input type="hidden" name="action" value="xoa">
                                            <input type="hidden" name="ma" value="${f.maflash}">
                                            <button type="submit" class="btn-xoa">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsFlash}"><tr><td colspan="8" class="empty-row">Chưa có chương trình Flash Sale nào. Hãy tạo ở form phía trên (nếu báo lỗi, kiểm tra đã chạy migration_flashsale.sql chưa).</td></tr></c:if>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
            </c:choose>
        </div>

        <script>
            // Đồng hồ đếm ngược (đếm từ số giây còn lại do máy chủ tính, không phụ thuộc giờ máy khách)
            (function () {
                var els = document.querySelectorAll('.countdown[data-giay]');
                if (!els.length) return;
                var t0 = Date.now();
                function pad(n) { return (n < 10 ? '0' : '') + n; }
                function tick() {
                    var het = true;
                    els.forEach(function (el) {
                        var s = parseInt(el.getAttribute('data-giay'), 10) - Math.floor((Date.now() - t0) / 1000);
                        if (s <= 0) { el.textContent = '00:00:00'; return; }
                        het = false;
                        el.textContent = pad(Math.floor(s / 3600)) + ':' + pad(Math.floor(s % 3600 / 60)) + ':' + pad(s % 60);
                    });
                    if (het) { setTimeout(function () { location.reload(); }, 1500); } else { setTimeout(tick, 1000); }
                }
                tick();
            })();

            // Lọc + chọn tất cả sản phẩm ứng viên
            (function () {
                var o = document.getElementById('timSp'), all = document.getElementById('chonHet');
                if (!o) return;
                function bo(s) { return s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').toLowerCase(); }
                var rows = document.querySelectorAll('tr.cand');
                o.addEventListener('input', function () {
                    var q = bo(o.value.trim());
                    rows.forEach(function (r) { r.style.display = bo(r.getAttribute('data-key')).indexOf(q) >= 0 ? '' : 'none'; });
                });
                all.addEventListener('change', function () {
                    rows.forEach(function (r) { if (r.style.display !== 'none') r.querySelector('input[type=checkbox]').checked = all.checked; });
                });
            })();
        </script>
    </body>
</html>
