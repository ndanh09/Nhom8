<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<%--
    QUẢN LÝ ĐƠN HÀNG VẬN CHUYỂN - luồng Quản lý sản phẩm (QUANLY) - phần của Bùi Duy Khánh.
    Servlet: QuanLyVanDonServlet (/quanlyvandon). DAO: VanDonDAO. Bảng: vandon, vandon_lichsu (migration_vandon.sql).
    Mỗi đơn hàng có 1 vận đơn với mã riêng (mavandon) và mã do đơn vị vận chuyển cấp (magiaohang), quản lý có thể thêm / sửa.
--%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý vận chuyển - Lodi Authentic Store</title>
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

            /* ===== Mã giảm giá vận chuyển ===== */
            .field-hint { font-size:11.5px; color:#7d7a70; text-transform:none; font-weight:400; letter-spacing:0; }
            .loc-tabs { display:flex; gap:8px; flex-wrap:wrap; margin:0 0 18px; }
            .loc-tabs a { padding:7px 16px; border-radius:20px; border:1px solid rgba(201,162,75,0.5); color:#8a6a1c; text-decoration:none; font-weight:700; font-size:12.5px; background:transparent; }
            .loc-tabs a.on { background:#0d0d0e; color:#ead594; border-color:#0d0d0e; }
            .code-cell { font-family:var(--font-head); font-weight:700; color:#8a6a1c; letter-spacing:1px; }
            .tbl-scroll { overflow-x:auto; }
            .tbl-scroll table { min-width:980px; }
            .warn-box { background:#fff7e0; border:2px solid #c9a24b; border-radius:12px; padding:18px 22px; color:#5d4410; font-size:14px; margin-bottom:24px; line-height:1.6; }
            .warn-box code { background:#f2e7c0; padding:1px 6px; border-radius:4px; }
            .money-off { font-weight:700; color:#2f7d4a; }
            .refunded { text-decoration:line-through; color:#7d7a70; }
            .search-form select { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; font-size:13.5px; }
            .act form { display:inline-flex; }

            /* ===== Quản lý đơn hàng vận chuyển ===== */
            .vd-code { font-family:var(--font-head); font-weight:700; color:#8a6a1c; letter-spacing:1px; font-size:13.5px; }
            .hang-code { font-weight:700; color:#1c1b18; letter-spacing:.5px; }
            .btn-copy { border:1px solid rgba(201,162,75,0.6); background:transparent; color:#8a6a1c; border-radius:6px; font-size:11px; padding:2px 8px; cursor:pointer; margin-left:6px; }
            .btn-copy:hover { background:#c9a24b; color:#000; }
            .td-left { text-align:left !important; }
            .addr { max-width:260px; font-size:12px; color:#7d7a70; }
            .quick-form { display:flex; gap:6px; align-items:center; justify-content:center; }
            .quick-form select { padding:5px 8px; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:6px; font-size:12px; max-width:150px; }
            .btn-update.btn-wide { height:28px; }
            textarea.vd-note { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; font-size:14px; outline:none; resize:vertical; min-height:70px; font-family:inherit; }
            .full { grid-column:span 2; }
            .timeline { list-style:none; margin:0 0 24px; padding:16px 22px; background:#f2efe4; border:2px solid #c9a24b; border-radius:12px; }
            .timeline li { position:relative; padding:6px 0 6px 22px; font-size:13px; border-left:2px solid rgba(201,162,75,0.5); margin-left:6px; }
            .timeline li::before { content:""; position:absolute; left:-7px; top:11px; width:12px; height:12px; border-radius:50%; background:#c9a24b; border:2px solid #f2efe4; }
            .timeline .when { color:#7d7a70; font-size:11.5px; }
            .timeline .who { color:#7d7a70; font-size:11.5px; }
        </style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Quản lý vận chuyển</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="vandon"/></jsp:include>

        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="vandon"/></jsp:include>
            <h1>Quản lý đơn hàng vận chuyển</h1>
            <div class="title-line"></div>

            <c:if test="${not empty sessionScope.success}">
                <div style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <c:remove var="success" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; border-radius:8px; display:flex; align-items:center; gap:10px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <c:remove var="error" scope="session"/>
            </c:if>
            <c:if test="${not empty canhBao}">
                <div class="warn-box"><i class="fa-solid fa-triangle-exclamation"></i> <c:out value="${canhBao}"/></div>
            </c:if>

            <c:choose>
            <c:when test="${not coBang}">
                <div class="warn-box">
                    <b><i class="fa-solid fa-triangle-exclamation"></i> Database chưa có bảng vận đơn.</b><br>
                    Hãy chạy file <code>migration_vandon.sql</code> trên database <code>datn</code> (SQL Server) rồi tải lại trang.
                    Trong lúc chưa chạy, các chức năng khác của hệ thống vẫn hoạt động bình thường.
                </div>
            </c:when>
            <c:otherwise>

            <div class="info-box">
                <i class="fa-solid fa-truck-fast"></i>
                Mỗi đơn hàng đã <b>được xác nhận</b> có <b>một vận đơn</b> với <b>mã riêng của hệ thống</b> (VD...). Sau khi bàn giao cho đơn vị vận chuyển,
                nhập <b>mã vận đơn do hãng cấp</b> (bắt buộc từ bước "Đã bàn giao"), có thể <b>sửa</b> mã và thông tin giao nhận bất cứ lúc nào; mọi lần đổi trạng thái đều được ghi lại.
                Trạng thái <i>đơn hàng</i> vẫn cập nhật ở trang "Cập nhật trạng thái đơn hàng".
            </div>

            <div class="stat-row">
                <div class="stat"><div class="n">${tk['TONG']}</div><div class="l">Tổng vận đơn</div></div>
                <div class="stat"><div class="n">${fn:length(dsChoTao)}</div><div class="l">Đơn chờ tạo vận đơn</div></div>
                <div class="stat"><div class="n">${tk['CHOLAY']}</div><div class="l">Chờ lấy hàng</div></div>
                <div class="stat"><div class="n">${tk['DABANGIAO'] + tk['DANGVC']}</div><div class="l">Đang vận chuyển</div></div>
                <div class="stat"><div class="n">${tk['DAGIAO']}</div><div class="l">Đã giao</div></div>
                <div class="stat"><div class="n">${tk['THATBAI'] + tk['HUY']}</div><div class="l">Thất bại / hủy</div></div>
            </div>

            <div class="panel-title" style="margin-top:0;">Đơn hàng chờ tạo vận đơn</div>
            <div class="table-container tbl-scroll">
                <table>
                    <thead>
                        <tr><th>Mã đơn</th><th>Ngày đặt</th><th>Người nhận</th><th>Số áo</th><th>Tổng tiền</th><th>Thanh toán</th><th>Thao tác</th></tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty dsChoTao}">
                            <tr><td colspan="7" class="empty-row">Không có đơn nào đang chờ tạo vận đơn.</td></tr>
                        </c:if>
                        <c:forEach var="d" items="${dsChoTao}">
                            <tr class="${not dangSua and vd.madonhang == d.madonhang ? 'row-selected' : ''}">
                                <td><b>#ORD-${d.madonhang}</b></td>
                                <td><fmt:formatDate value="${d.ngaydat}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td class="td-left"><c:out value="${d.tennguoinhan}"/><br><span class="muted"><c:out value="${d.sdtnguoinhan}"/></span></td>
                                <td>${d.soluong}</td>
                                <td><fmt:formatNumber value="${d.tongtien}" type="number" groupingUsed="true"/>đ</td>
                                <td><c:out value="${empty d.phuongthucthanhtoan ? 'Thanh toán khi giao hàng' : d.phuongthucthanhtoan}"/></td>
                                <td><a class="btn-update btn-wide" href="${ctx}/quanlyvandon?taodon=${d.madonhang}&loc=${fn:escapeXml(loc)}&q=${fn:escapeXml(q)}#formVd">Tạo vận đơn</a></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <c:choose>
            <c:when test="${not empty vd}">
            <div class="panel-title" id="formVd">
                <c:choose>
                    <c:when test="${dangSua}">Sửa vận đơn <span class="vd-code"><c:out value="${vd.mavandon}"/></span> &middot; đơn #ORD-${vd.madonhang}</c:when>
                    <c:otherwise>Tạo vận đơn cho đơn #ORD-${vd.madonhang}</c:otherwise>
                </c:choose>
            </div>
            <form action="${ctx}/quanlyvandon" method="POST" class="admin-form" id="formVanDon">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="${dangSua ? 'update' : 'add'}">
                <input type="hidden" name="mavd" value="${dangSua ? vd.mavd : 0}">
                <input type="hidden" name="madonhang" value="${vd.madonhang}">
                <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                <input type="hidden" name="q" value="<c:out value='${q}'/>">

                <div class="form-group"><label>Đơn vị vận chuyển <span class="field-hint">(chọn gợi ý hoặc gõ tên hãng)</span></label>
                    <input type="text" name="donvivanchuyen" list="dsDonVi" maxlength="50" required value="<c:out value='${vd.donvivanchuyen}'/>">
                    <datalist id="dsDonVi"><c:forEach var="dv" items="${donViGoiY}"><option value="<c:out value='${dv}'/>"></option></c:forEach></datalist></div>
                <div class="form-group"><label>Mã vận đơn của hãng <span class="field-hint">(bắt buộc từ bước "Đã bàn giao"; có thể bổ sung / sửa sau)</span></label>
                    <input type="text" name="magiaohang" maxlength="60" placeholder="VD: GHN5X2K9QH" value="<c:out value='${vd.magiaohang}'/>"></div>

                <div class="form-group"><label>Tên người nhận</label>
                    <input type="text" name="tennguoinhan" maxlength="100" required value="<c:out value='${vd.tennguoinhan}'/>"></div>
                <div class="form-group"><label>Số điện thoại người nhận</label>
                    <input type="text" name="sdtnguoinhan" maxlength="20" required value="<c:out value='${vd.sdtnguoinhan}'/>"></div>

                <div class="form-group full"><label>Địa chỉ nhận hàng</label>
                    <input type="text" name="diachinhan" maxlength="300" required value="<c:out value='${vd.diachinhan}'/>"></div>

                <div class="form-group"><label>Khối lượng (kg) <span class="field-hint">(không bắt buộc)</span></label>
                    <input type="number" name="khoiluong" min="0" max="1000" step="0.01" value="${vd.khoiLuongInput}"></div>
                <div class="form-group"><label>Tiền thu hộ COD (đ) <span class="field-hint">(0 nếu khách đã thanh toán)</span></label>
                    <input type="number" name="tienthuho" min="0" value="${vd.tienthuho}"></div>

                <div class="form-group"><label>Ngày gửi hàng</label>
                    <input type="datetime-local" name="ngaygui" value="${vd.ngayGuiInput}"></div>
                <div class="form-group"><label>Giao dự kiến</label>
                    <input type="date" name="ngaydukien" value="${vd.ngayDuKienInput}"></div>

                <div class="form-group"><label>Trạng thái vận đơn</label>
                    <select name="trangthai">
                        <option value="CHOLAY" ${vd.trangthai == 'CHOLAY' ? 'selected' : ''}>Chờ lấy hàng</option>
                        <option value="DABANGIAO" ${vd.trangthai == 'DABANGIAO' ? 'selected' : ''}>Đã bàn giao cho vận chuyển</option>
                        <option value="DANGVC" ${vd.trangthai == 'DANGVC' ? 'selected' : ''}>Đang vận chuyển</option>
                        <option value="DAGIAO" ${vd.trangthai == 'DAGIAO' ? 'selected' : ''}>Đã giao thành công</option>
                        <option value="THATBAI" ${vd.trangthai == 'THATBAI' ? 'selected' : ''}>Giao thất bại</option>
                        <option value="HUY" ${vd.trangthai == 'HUY' ? 'selected' : ''}>Đã hủy vận đơn</option>
                    </select></div>
                <div class="form-group"><label>Đơn hàng</label>
                    <input type="text" readonly style="opacity:.7" value="#ORD-${vd.madonhang} &middot; ${vd.soluong} áo &middot; <fmt:formatNumber value='${vd.tongtien}' type='number' groupingUsed='true'/>đ">
                </div>

                <div class="form-group full"><label>Ghi chú</label>
                    <textarea name="ghichu" class="vd-note" maxlength="500" placeholder="Ví dụ: gọi trước khi giao, hàng dễ vỡ..."><c:out value="${vd.ghichu}"/></textarea></div>

                <div class="btn-group">
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-floppy-disk"></i> ${dangSua ? 'Lưu thay đổi' : 'Tạo vận đơn'}</button>
                    <a href="${ctx}/quanlyvandon?loc=${fn:escapeXml(loc)}&q=${fn:escapeXml(q)}" class="btn-action btn-sua" style="text-decoration:none; display:inline-flex; align-items:center;">Hủy</a>
                </div>
            </form>

            <c:if test="${dangSua and not empty lichSu}">
                <div class="panel-title" style="margin-top:0;">Lịch sử cập nhật</div>
                <ul class="timeline">
                    <c:forEach var="l" items="${lichSu}">
                        <li><b><c:out value="${l.trangThaiText}"/></b>
                            <c:if test="${not empty l.ghichu}"> &mdash; <c:out value="${l.ghichu}"/></c:if><br>
                            <span class="when">${l.thoiGianText}</span> <span class="who"><c:if test="${not empty l.nguoi}">&middot; <c:out value="${l.nguoi}"/></c:if></span></li>
                    </c:forEach>
                </ul>
            </c:if>
            </c:when>
            <c:otherwise>
                <div class="info-box" style="margin-top:26px;"><i class="fa-solid fa-hand-pointer"></i> Bấm <b>Tạo vận đơn</b> ở một đơn phía trên, hoặc <b>Sửa</b> ở danh sách bên dưới để thêm / sửa mã vận đơn và thông tin giao nhận.</div>
            </c:otherwise>
            </c:choose>

            <div class="panel-title">Danh sách vận đơn</div>
            <div class="loc-tabs">
                <a href="${ctx}/quanlyvandon?loc=all&q=${fn:escapeXml(q)}" class="${loc == 'all' ? 'on' : ''}">Tất cả</a>
                <a href="${ctx}/quanlyvandon?loc=cholay&q=${fn:escapeXml(q)}" class="${loc == 'cholay' ? 'on' : ''}">Chờ lấy hàng</a>
                <a href="${ctx}/quanlyvandon?loc=dabangiao&q=${fn:escapeXml(q)}" class="${loc == 'dabangiao' ? 'on' : ''}">Đã bàn giao</a>
                <a href="${ctx}/quanlyvandon?loc=dangvc&q=${fn:escapeXml(q)}" class="${loc == 'dangvc' ? 'on' : ''}">Đang vận chuyển</a>
                <a href="${ctx}/quanlyvandon?loc=dagiao&q=${fn:escapeXml(q)}" class="${loc == 'dagiao' ? 'on' : ''}">Đã giao</a>
                <a href="${ctx}/quanlyvandon?loc=thatbai&q=${fn:escapeXml(q)}" class="${loc == 'thatbai' ? 'on' : ''}">Thất bại</a>
                <a href="${ctx}/quanlyvandon?loc=huy&q=${fn:escapeXml(q)}" class="${loc == 'huy' ? 'on' : ''}">Đã hủy</a>
            </div>
            <form action="${ctx}/quanlyvandon" method="GET" class="search-form">
                <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                <div class="form-group"><label style="font-size:12px;font-weight:600;color:#7d7a70;text-transform:uppercase;">Tìm kiếm</label>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã vận đơn, mã của hãng, mã đơn, tên / SĐT người nhận..."></div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
            </form>

            <div class="table-container tbl-scroll">
                <table style="min-width:1180px;">
                    <thead>
                        <tr><th>Mã vận đơn</th><th>Đơn hàng</th><th>Đơn vị / mã của hãng</th><th>Người nhận</th><th>COD</th><th>Gửi / dự kiến</th><th>Trạng thái</th><th>Thao tác</th></tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty dsVanDon}">
                            <tr><td colspan="8" class="empty-row">Không có vận đơn nào.</td></tr>
                        </c:if>
                        <c:forEach var="v" items="${dsVanDon}">
                            <tr class="${dangSua and vd.mavd == v.mavd ? 'row-selected' : ''}">
                                <td><span class="vd-code"><c:out value="${v.mavandon}"/></span><br><span class="muted"><fmt:formatDate value="${v.ngaytao}" pattern="dd/MM/yyyy HH:mm"/></span></td>
                                <td><b>#ORD-${v.madonhang}</b><br><span class="muted">${v.soluong} áo &middot; <fmt:formatNumber value="${v.tongtien}" type="number" groupingUsed="true"/>đ</span></td>
                                <td class="td-left"><c:out value="${v.donvivanchuyen}"/><br>
                                    <c:choose>
                                        <c:when test="${not empty v.magiaohang}"><span class="hang-code"><c:out value="${v.magiaohang}"/></span><button type="button" class="btn-copy" data-copy="<c:out value='${v.magiaohang}'/>">Sao chép</button></c:when>
                                        <c:otherwise><span class="muted">Chưa có mã của hãng</span></c:otherwise>
                                    </c:choose></td>
                                <td class="td-left"><c:out value="${v.tennguoinhan}"/><br><span class="muted"><c:out value="${v.sdtnguoinhan}"/></span><div class="addr"><c:out value="${v.diachinhan}"/></div></td>
                                <td><c:choose><c:when test="${v.tienthuho > 0}"><b><fmt:formatNumber value="${v.tienthuho}" type="number" groupingUsed="true"/>đ</b></c:when><c:otherwise><span class="muted">Đã thanh toán</span></c:otherwise></c:choose></td>
                                <td style="white-space:nowrap;">${v.ngayGuiText}<br><span class="muted">&rarr; ${v.ngayDuKienText}</span></td>
                                <td><span class="badge ${v.trangThaiBadge}"><c:out value="${v.trangThaiText}"/></span></td>
                                <td>
                                    <div class="act" style="flex-direction:column;">
                                        <form action="${ctx}/quanlyvandon" method="POST" class="quick-form">
                                            <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                            <input type="hidden" name="action" value="trangthai">
                                            <input type="hidden" name="mavd" value="${v.mavd}">
                                            <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                                            <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                            <select name="trangthai">
                                                <option value="CHOLAY" ${v.trangthai == 'CHOLAY' ? 'selected' : ''}>Chờ lấy hàng</option>
                                                <option value="DABANGIAO" ${v.trangthai == 'DABANGIAO' ? 'selected' : ''}>Đã bàn giao</option>
                                                <option value="DANGVC" ${v.trangthai == 'DANGVC' ? 'selected' : ''}>Đang vận chuyển</option>
                                                <option value="DAGIAO" ${v.trangthai == 'DAGIAO' ? 'selected' : ''}>Đã giao</option>
                                                <option value="THATBAI" ${v.trangthai == 'THATBAI' ? 'selected' : ''}>Giao thất bại</option>
                                                <option value="HUY" ${v.trangthai == 'HUY' ? 'selected' : ''}>Hủy vận đơn</option>
                                            </select>
                                            <button type="submit" class="btn-update">Cập nhật</button>
                                        </form>
                                        <div class="act">
                                            <a class="btn-update" href="${ctx}/quanlyvandon?sua=${v.mavd}&loc=${fn:escapeXml(loc)}&q=${fn:escapeXml(q)}#formVd">Sửa</a>
                                            <c:if test="${v.trangthai == 'CHOLAY' || v.trangthai == 'HUY'}">
                                                <form action="${ctx}/quanlyvandon" method="POST">
                                                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                                    <input type="hidden" name="action" value="xoa">
                                                    <input type="hidden" name="mavd" value="${v.mavd}">
                                                    <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                                                    <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                                    <button type="submit" class="btn-xoa" onclick="return confirm('Xóa vận đơn ${fn:escapeXml(v.mavandon)}?');">Xóa</button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            </c:otherwise>
            </c:choose>
        </div>

        <script>
            document.querySelectorAll('.btn-copy').forEach(function (b) {
                b.addEventListener('click', function () {
                    var t = b.getAttribute('data-copy');
                    var xong = function () { var cu = b.textContent; b.textContent = 'Đã chép'; setTimeout(function () { b.textContent = cu; }, 1200); };
                    if (navigator.clipboard && navigator.clipboard.writeText) { navigator.clipboard.writeText(t).then(xong); }
                    else { var ta = document.createElement('textarea'); ta.value = t; document.body.appendChild(ta); ta.select(); try { document.execCommand('copy'); xong(); } catch (e) {} document.body.removeChild(ta); }
                });
            });
            (function () { var f = document.getElementById('formVd'); if (f && location.hash === '#formVd') { f.scrollIntoView(); } })();
        </script>
    </body>
</html>
