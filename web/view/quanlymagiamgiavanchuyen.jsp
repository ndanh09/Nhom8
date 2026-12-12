<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<%--
    MÃ GIẢM GIÁ VẬN CHUYỂN - luồng Quản lý sản phẩm (QUANLY) - phần của Lương Đức Anh.
    Servlet: QuanLyMaVanChuyenServlet (/quanlymagiamgiavanchuyen). DAO: MaVanChuyenDAO. Bảng: phieugiamgia_vanchuyen.
    Khách áp mã ở bước thanh toán (thongtinkhachhang.jsp); mã giảm giá SẢN PHẨM vẫn ở trang "Quản lý mã giảm giá".
--%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Mã giảm giá vận chuyển - Lodi Authentic Store</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <style>
            * { margin:0; padding:0; box-sizing:border-box; font-family:var(--font-body); }
            body { background-color:#e7e2d2; color:#1c1b18; display:flex; flex-direction:column; min-height:100vh; position:relative; -webkit-font-smoothing:antialiased; }
            
            body::before { content:""; position:fixed; top:0; left:0; width:100%; height:100%; background-image:#ffffff; background-size:60px 60px; z-index:0; pointer-events:none; }

            .header { background:#141414; padding:0 35px; display:flex; justify-content:space-between; align-items:center; position:fixed; top:0; left:0; width:100%; height:70px; z-index:1000; border-bottom:2px solid #c9a227; box-shadow:0 4px 25px rgba(0, 0, 0, 0.4); }
            .header .title-page { color:#e6c65a; font-family:var(--font-head); font-size:22px; font-weight:700; letter-spacing:2px; text-transform:uppercase; text-shadow:none; }
            .header .user { background:rgba(15, 15, 15, 0.85); padding:8px 18px; border-radius:0; color:#c9a227; font-size:13px; font-weight:600; text-transform:uppercase; display:flex; align-items:center; gap:8px; border:1px solid rgba(201,162,39,0.4); box-shadow:inset 0 1px 3px rgba(0,0,0,0.5); }

            /* Sidebar với viền ngăn cách màu vàng gold */
            .sidebar { width:275px; background-color:#141414; position:fixed; top:70px; left:0; bottom:0; z-index:999; border-right:2px solid #c9a227; overflow-y:auto; display:flex; flex-direction:column; align-items:center; box-shadow:5px 0 25px rgba(0,0,0,0.5); }
            .sidebar::-webkit-scrollbar { width:5px; }
            .sidebar::-webkit-scrollbar-thumb { background:#141414; border-radius:0; }
            .sidebar::-webkit-scrollbar-thumb:hover { background:#c9a227; }

            .sidebar .sidebar-logo { width:100%; display:flex; justify-content:center; align-items:center; padding:22px 15px; border-bottom:2px solid #c9a227; margin-bottom:15px; background:rgba(255,255,255,0.01); }
            .sidebar .sidebar-logo img { max-width:130px; filter:drop-shadow(0px 0px 10px rgba(201,162,39,0.4)); transition:transform 0.3s ease; }
            .sidebar .sidebar-logo img:hover { transform:scale(1.05); }

            .sidebar ul { list-style:none; width:100%; padding:0 12px; }
            .sidebar ul li { margin-bottom:4px; }
            .sidebar ul li a { display:flex; align-items:center; padding:12px 16px; text-decoration:none; font-size:13.5px; font-weight:500; color:#a3a3a3; white-space:nowrap; border-radius:0; transition:all 0.25s ease-in-out; }
            .sidebar ul li a .icon { margin-right:14px; width:22px; text-align:center; font-size:15px; color:#c9a227; transition:color 0.25s ease; }
            
            .sidebar ul li a:hover { background:rgba(201,162,39,0.08); color:#e6c65a; transform:translateX(4px); }
            .sidebar ul li a:hover .icon { color:#c9a227; text-shadow:0 0 10px rgba(201,162,39,0.5); }
            
            .sidebar ul li.active a { background:linear-gradient(135deg, rgba(201,162,39,0.2), rgba(201,162,39,0.05)); color:#ffffff; font-weight:600; border:1px solid rgba(201,162,39,0.5); box-shadow:0 4px 15px rgba(0,0,0,0.3); }
            .sidebar ul li.active a .icon { color:#c9a227; text-shadow:0 0 10px rgba(201,162,39,0.6); }

            .container { margin-top:70px; margin-left:275px; padding:40px 45px; width:calc(100% - 275px); position:relative; z-index:1; }
            .container h1 { font-family:var(--font-head); font-size:32px; font-weight:700; letter-spacing:1px; text-transform:uppercase; background:none; -webkit-background-clip:text; -webkit-text-fill-color:#141414; margin-bottom:8px; }
            .title-line { height:2px; background:linear-gradient(90deg, #c9a227, rgba(201,162,39,0.1)); margin-bottom:30px; border-radius:0; }

            form.admin-form { background-color:#f2efe4; padding:28px; border:2px solid #c9a227; border-radius:0; display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:35px; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .form-group { display:flex; flex-direction:column; gap:6px; }
            form.admin-form label { font-weight:600; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:0.5px; }
            form.admin-form input, form.admin-form select { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,39,0.4); border-radius:0; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; transition:all 0.3s ease; }
            form.admin-form input:focus { border-color:#c9a227; box-shadow:0 0 0 3px rgba(201,162,39,0.15); background-color:#ebe6d6; }
            
            .btn-group { grid-column:span 2; display:flex; gap:15px; border-top:1px solid rgba(201,162,39,0.3); padding-top:20px; margin-top:5px; }
            .btn-action { padding:12px 24px; font-size:12.5px; font-weight:700; text-transform:uppercase; cursor:pointer; border-radius:0; transition:all 0.3s ease; letter-spacing:0.5px; }
            .btn-them { background:linear-gradient(135deg, #c9a227, #164a38); color:#000000; border:none; box-shadow:0 4px 15px rgba(201,162,39,0.3); }
            .btn-them:hover { opacity:0.9; transform:translateY(-2px); box-shadow:0 6px 20px rgba(201,162,39,0.4); }
            .btn-sua { background:transparent; color:#164a38; border:1px solid #c9a227 !important; }
            .btn-sua:hover { background:rgba(201,162,39,0.1); }

            .btn-update { background:transparent; color:#164a38; border:1px solid rgba(201,162,39,0.6); font-size:11.5px; font-weight:700; cursor:pointer; border-radius:0; transition:all 0.2s ease; }
            .btn-update:hover { background:#c9a227; color:#000; box-shadow:0 0 10px rgba(201,162,39,0.5); }
            .btn-update, .btn-xoa, .btn-mokhoa { width:70px; height:28px; padding:0; display:flex; align-items:center; justify-content:center; }
            .btn-xoa { background:rgba(239, 68, 68, 0.1); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.4); font-size:11.5px; font-weight:700; border-radius:0; cursor:pointer; transition:all 0.2s ease; }
            .btn-xoa:hover { background:#b3261e; color:#1c1b18; box-shadow:0 0 10px rgba(239, 68, 68, 0.4); }
            .btn-mokhoa { background:rgba(34, 197, 94, 0.1); color:#2f7d4a; border:1px solid rgba(34, 197, 94, 0.4); font-size:11.5px; font-weight:700; border-radius:0; cursor:pointer; transition:all 0.2s ease; }
            .btn-mokhoa:hover { background:#2f7d4a; color:#1c1b18; box-shadow:0 0 10px rgba(34, 197, 94, 0.4); }

            .badge-qtv { color:#164a38; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(201,162,39,0.1); border:1px solid rgba(201,162,39,0.4); padding:4px 10px; border-radius:0; }
            .badge-kh { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:0; }
            .badge-hoatdong { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:0; }
            .badge-khoa { color:#b3261e; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(239, 68, 68, 0.1); border:1px solid rgba(239, 68, 68, 0.4); padding:4px 10px; border-radius:0; }

            .search-form { background-color:#f2efe4; padding:18px 22px; border:2px solid #c9a227; border-radius:0; display:flex; align-items:flex-end; gap:15px; margin-bottom:20px; }
            .search-form input { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,39,0.4); border-radius:0; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; width:280px; }

            /* Bảng dữ liệu có đầy đủ viền ngăn cách các hàng và các cột */
            .table-container { background-color:#f2efe4; border:2px solid #c9a227; border-radius:0; overflow:hidden; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            table { width:100%; border-collapse:collapse; }
            table th { background-color:#141414; color:#c9a227; padding:15px 18px; text-transform:uppercase; font-size:11.5px; letter-spacing:0.5px; border-bottom:2px solid #c9a227; border-right:1px solid rgba(201,162,39,0.2); }
            table th:last-child { border-right:none; }
            table td { padding:15px 18px; text-align:center; color:#1c1b18; font-size:13px; border-bottom:1px solid rgba(201,162,39,0.2); border-right:1px solid rgba(201,162,39,0.15); }
            table td:last-child { border-right:none; }
            table tr:last-child td { border-bottom:none; }
            table tr:hover { background-color:rgba(201,162,39,0.03); }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}

            /* ===== Yêu thích: thẻ thống kê, ảnh nhỏ, nhãn trạng thái ===== */
            .stat-row { display:grid; grid-template-columns:repeat(auto-fit,minmax(210px,1fr)); gap:16px; margin-bottom:26px; }
            .stat { background-color:#f2efe4; border:2px solid #c9a227; border-radius:0; padding:16px 20px; box-shadow:0 8px 30px rgba(40,30,0,0.10); }
            .stat .n { font-family:var(--font-head); font-size:30px; font-weight:700; color:#164a38; }
            .stat .l { font-size:12px; text-transform:uppercase; letter-spacing:0.5px; color:#7d7a70; font-weight:600; }
            .thumb-sm { width:56px; height:56px; object-fit:cover; border-radius:0; border:1px solid rgba(201,162,39,0.4); background:#ebe6d6; }
            .rank { font-family:var(--font-head); font-size:20px; font-weight:700; color:#164a38; }
            .rank.r1 { color:#b3261e; }
            .sp-name { font-weight:700; color:#1c1b18; }
            .sp-code { font-size:11.5px; color:#7d7a70; }
            .love-n { font-weight:700; color:#b3261e; }
            /* Dải sao đánh giá: --p = % sao tô vàng (4.7 sao -> 94%) */
            .stars { --p:0%; display:inline-block; font-size:17px; line-height:1; letter-spacing:2px; color:transparent; background:linear-gradient(90deg,#d9a21b var(--p),#d8d3c4 var(--p)); -webkit-background-clip:text; background-clip:text; -webkit-text-fill-color:transparent; vertical-align:middle; }
            .rate-pt { font-weight:700; color:#164a38; font-size:15px; }
            .rate-n { font-size:11.5px; color:#7d7a70; }
            .rule-note { margin:-18px 0 24px; font-size:13px; color:#7d7a70; }
            .badge { display:inline-block; font-weight:700; font-size:11px; text-transform:uppercase; padding:4px 10px; border-radius:0; border:1px solid; margin:2px 0; }
            .badge-top { color:#2f7d4a; background:rgba(34,197,94,0.1); border-color:rgba(34,197,94,0.4); }
            .badge-pin { color:#164a38; background:rgba(201,162,39,0.12); border-color:rgba(201,162,39,0.5); }
            .badge-hide { color:#b3261e; background:rgba(239,68,68,0.1); border-color:rgba(239,68,68,0.4); }
            .badge-muted { color:#6b685f; background:#f1eee5; border-color:#d8d3c4; }
            .act { display:flex; flex-wrap:wrap; justify-content:center; align-items:center; gap:6px; }
            .act form { margin:0; display:flex; align-items:center; gap:6px; }
            .act input[type=number] { width:64px; padding:5px 8px; background-color:#ebe6d6; border:1px solid rgba(201,162,39,0.4); border-radius:0; font-size:12.5px; }
            .btn-wide { width:auto !important; padding:0 12px !important; white-space:nowrap; }
            .empty-row { padding:30px; color:#7d7a70; }
            .panel-title { font-family:var(--font-head); font-size:22px; font-weight:700; margin:34px 0 14px; color:#141414; }
            .row-selected { background-color:rgba(201,162,39,0.15) !important; }
            .check-inline { display:flex; align-items:center; gap:8px; font-size:13px; color:#1c1b18; padding-bottom:10px; }
            .check-inline input { width:auto !important; }

            /* ===== Flash Sale ===== */
            .back-link { display:inline-flex; align-items:center; gap:8px; color:#164a38; font-weight:700; font-size:13px; text-decoration:none; margin-bottom:18px; }
            .back-link:hover { text-decoration:underline; }
            a.btn-update { text-decoration:none; }
            .info-box { background:#f2efe4; border:2px dashed #c9a227; border-radius:0; padding:18px 22px; color:#4d4a40; font-size:14px; margin-bottom:24px; }
            .badge-live { color:#fff; background:#b3261e; border-color:#b3261e; }
            .cand-wrap { max-height:420px; overflow:auto; border:1px solid rgba(201,162,39,0.4); border-radius:0; background:#f2efe4; margin-bottom:16px; }
            .cand-wrap table th { position:sticky; top:0; z-index:1; }
            .tight td, .tight th { padding:10px 12px; }
            .act-col { min-width:260px; }
            .muted { color:#7d7a70; font-size:12px; }
            .price-new { font-weight:700; color:#b3261e; }
            .price-old { text-decoration:line-through; color:#7d7a70; }
            .countdown { font-family:var(--font-head); font-weight:700; color:#b3261e; }
            .sp-tabs{display:flex; gap:8px; flex-wrap:wrap; margin-bottom:22px;}
            .sp-tabs a{padding:10px 22px; border-radius:0; border:1px solid rgba(201,162,39,0.5); color:#164a38; text-decoration:none; font-weight:700; font-size:13.5px; background:transparent;}
            .sp-tabs a.on{background:linear-gradient(135deg, #c9a227, #164a38); color:#000000; border-color:transparent;}

            /* ===== Mã giảm giá vận chuyển ===== */
            .field-hint { font-size:11.5px; color:#7d7a70; text-transform:none; font-weight:400; letter-spacing:0; }
            .loc-tabs { display:flex; gap:8px; flex-wrap:wrap; margin:0 0 18px; }
            .loc-tabs a { padding:7px 16px; border-radius:0; border:1px solid rgba(201,162,39,0.5); color:#164a38; text-decoration:none; font-weight:700; font-size:12.5px; background:transparent; }
            .loc-tabs a.on { background:#141414; color:#e6c65a; border-color:#141414; }
            .code-cell { font-family:var(--font-head); font-weight:700; color:#164a38; letter-spacing:1px; }
            .tbl-scroll { overflow-x:auto; }
            .tbl-scroll table { min-width:980px; }
            .warn-box { background:#fff7e0; border:2px solid #c9a227; border-radius:0; padding:18px 22px; color:#5d4410; font-size:14px; margin-bottom:24px; line-height:1.6; }
            .warn-box code { background:#f2e7c0; padding:1px 6px; border-radius:0; }
            .money-off { font-weight:700; color:#2f7d4a; }
            .refunded { text-decoration:line-through; color:#7d7a70; }
            .search-form select { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,39,0.4); border-radius:0; color:#1c1b18; font-size:13.5px; }
            .act form { display:inline-flex; }
            /* Khung thêm mã đóng/mở + lọc ngày (giống trang Quản lý sản phẩm) */
            .form-section { background:var(--admin-card,#f2efe4) !important; border:1px solid var(--admin-line,#c9a227) !important; border-top:3px solid var(--admin-green,#174534) !important; border-radius:0 !important; box-shadow:4px 5px 0 rgba(23,69,52,.07) !important; padding:26px; margin-bottom:35px; }
            .form-toggle { display:flex; align-items:center; justify-content:space-between; gap:16px; cursor:pointer; user-select:none; }
            .form-section h2 { margin:0; font-family:var(--font-head); font-size:26px; letter-spacing:1px; text-transform:uppercase; color:var(--admin-green,#174534) !important; -webkit-text-fill-color:currentColor; }
            .form-toggle-btn { display:inline-flex; align-items:center; gap:8px; padding:10px 18px; border:1px solid #c9a227; background:#fff; color:#164a38; font-weight:700; font-size:12.5px; letter-spacing:0.5px; text-transform:uppercase; white-space:nowrap; }
            .form-toggle:hover .form-toggle-btn, .form-toggle:focus-visible .form-toggle-btn { background:#164a38; color:#fff; }
            .form-toggle-btn i { transition:transform .2s; }
            .form-toggle.open .form-toggle-btn i { transform:rotate(180deg); }
            #formBody { margin-top:25px; padding-top:25px; border-top:1px solid rgba(201,162,39,0.4); }
            body #formBody form.admin-form { background:transparent !important; border:0 !important; box-shadow:none !important; padding:0 !important; margin-bottom:0 !important; }
            .search-form .form-group { display:flex; flex-direction:column; gap:6px; }
            .search-form input[type=date] { width:170px; }
        </style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Quản lý mã giảm giá vận chuyển</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="magiamgiavc"/></jsp:include>

        <div class="container">
            <c:set var="ctx" value="${pageContext.request.contextPath}"/>
            <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="magiamgiavc"/></jsp:include>
            <h1>Mã giảm giá vận chuyển</h1>
            <div class="title-line"></div>

            <c:if test="${not empty sessionScope.success}">
                <div style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:0;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <c:remove var="success" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:0;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <c:remove var="error" scope="session"/>
            </c:if>

            <c:choose>
            <c:when test="${not coBang}">
                <div class="warn-box">
                    <b><i class="fa-solid fa-triangle-exclamation"></i> Database chưa có bảng mã giảm giá vận chuyển.</b><br>
                    Hãy chạy file <code>migration_magiamgia_vanchuyen.sql</code> (hoặc <code>datn_full_bo_shipper.sql</code> bản mới, PHẦN 23) trên database <code>datn</code>, rồi tải lại trang này.
                    Trong lúc chưa chạy, bước thanh toán của khách vẫn hoạt động bình thường nhưng chưa có ô nhập mã vận chuyển.
                </div>
            </c:when>
            <c:otherwise>

            <div class="info-box">
                <i class="fa-solid fa-truck-fast"></i>
                Mã này chỉ giảm <b>phí vận chuyển</b> của đơn. Khách nhập / chọn mã ở bước <b>Thanh toán</b> (sau khi chọn tỉnh/thành và phương thức giao hàng) và dùng được
                <b>cùng lúc</b> với mã giảm giá sản phẩm. Số tiền giảm không bao giờ vượt phí vận chuyển của đơn. Lượt dùng được trừ khi đặt hàng thành công và
                <b>trả lại</b> khi cả đơn bị hủy / hoàn trả. <b>Đơn tối thiểu</b> tính trên tiền hàng sau mã giảm giá sản phẩm.
            </div>

            <div class="stat-row">
                <div class="stat"><div class="n">${tk[0]}</div><div class="l">Tổng số mã</div></div>
                <div class="stat"><div class="n">${tk[1]}</div><div class="l">Đang hiệu lực</div></div>
                <div class="stat"><div class="n">${tk[2]}</div><div class="l">Đã khóa</div></div>
                <div class="stat"><div class="n">${tk[3]}</div><div class="l">Hết hạn / hết lượt</div></div>
                <div class="stat"><div class="n">${soDonDung}</div><div class="l">Đơn đã dùng mã</div></div>
                <div class="stat"><div class="n" style="font-size:22px;"><fmt:formatNumber value="${tongTienGiam}" type="number" groupingUsed="true"/>đ</div><div class="l">Phí vận chuyển đã giảm</div></div>
            </div>

            <div class="form-section" id="formMa">
                <div class="form-toggle" id="formToggle" role="button" tabindex="0" aria-expanded="false" aria-controls="formBody" data-open="${dangSua ? '1' : '0'}">
                    <h2><c:choose><c:when test="${dangSua}">Sửa mã <c:out value="${mvc.ma}"/></c:when><c:otherwise>Thêm mã mới</c:otherwise></c:choose></h2>
                    <span class="form-toggle-btn"><span id="formToggleText" data-nhan="Thêm mã mới">Thêm mã mới</span> <i class="fa-solid fa-chevron-down"></i></span>
                </div>
                <div id="formBody" style="display:none;">
            <form action="${ctx}/quanlymagiamgiavanchuyen" method="POST" class="admin-form" id="formMvc">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="${dangSua ? 'update' : 'add'}">
                <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                <input type="hidden" name="q" value="<c:out value='${q}'/>">

                <div class="form-group"><label>Mã giảm giá <span class="field-hint">(khách nhập mã này, không phân biệt hoa / thường)</span></label>
                    <input type="text" name="ma" maxlength="30" required placeholder="VD: FREESHIP" value="<c:out value='${mvc.ma}'/>" ${dangSua ? 'readonly style="opacity:.7"' : ''}></div>
                <div class="form-group"><label>Tên chương trình</label>
                    <input type="text" name="tenphieu" maxlength="100" required placeholder="VD: Miễn phí vận chuyển đơn từ 500.000đ" value="<c:out value='${mvc.tenphieu}'/>"></div>

                <div class="form-group"><label>Loại giảm</label>
                    <select name="loaigiam" id="loaiGiam" onchange="capNhatLoai()">
                        <option value="2" ${empty mvc or mvc.loaigiam == 2 ? 'selected' : ''}>Miễn phí vận chuyển</option>
                        <option value="0" ${not empty mvc and mvc.loaigiam == 0 ? 'selected' : ''}>Giảm số tiền cố định</option>
                        <option value="1" ${not empty mvc and mvc.loaigiam == 1 ? 'selected' : ''}>Giảm theo % phí vận chuyển</option>
                    </select></div>
                <div class="form-group"><label>Áp dụng cho phương thức giao hàng</label>
                    <select name="apdung">
                        <option value="ALL" ${empty mvc or mvc.apdung == 'ALL' ? 'selected' : ''}>Cả giao tiêu chuẩn và giao nhanh</option>
                        <option value="STANDARD" ${not empty mvc and mvc.apdung == 'STANDARD' ? 'selected' : ''}>Chỉ giao hàng tiêu chuẩn</option>
                        <option value="EXPRESS" ${not empty mvc and mvc.apdung == 'EXPRESS' ? 'selected' : ''}>Chỉ giao hàng nhanh</option>
                    </select></div>

                <div class="form-group" id="nhomGiaTri"><label><span id="nhanGiaTri">Số tiền giảm (đ)</span></label>
                    <input type="number" name="giatrigiam" id="inGiaTri" min="0" value="${empty mvc ? '' : mvc.giatrigiam}" placeholder="0"></div>
                <div class="form-group" id="nhomToiDa"><label>Giảm tối đa (đ) <span class="field-hint">(để trống / 0 = không giới hạn)</span></label>
                    <input type="number" name="giamtoida" id="inToiDa" min="0" value="${empty mvc ? '' : mvc.giamtoida}" placeholder="0"></div>

                <div class="form-group"><label>Đơn tối thiểu (đ) <span class="field-hint">(tiền hàng, 0 = không yêu cầu)</span></label>
                    <input type="number" name="dieukien" min="0" value="${empty mvc ? '0' : mvc.dieukien}"></div>
                <div class="form-group"><label>Số lượt sử dụng</label>
                    <input type="number" name="soluong" min="0" max="1000000" required value="${empty mvc ? '100' : mvc.soluong}"></div>

                <div class="form-group"><label>Ngày bắt đầu</label>
                    <input type="date" name="ngaybatdau" id="inBatDau" required value="${mvc.ngayBatDauInput}"></div>
                <div class="form-group"><label>Ngày kết thúc <span class="field-hint">(dùng được hết ngày này)</span></label>
                    <input type="date" name="ngayketthuc" id="inKetThuc" required value="${mvc.ngayKetThucInput}"></div>

                <div class="form-group"><label>Trạng thái</label>
                    <select name="trangthai">
                        <option value="1" ${empty mvc or mvc.trangthai ? 'selected' : ''}>Hoạt động</option>
                        <option value="0" ${not empty mvc and not mvc.trangthai ? 'selected' : ''}>Khóa (ngừng)</option>
                    </select></div>

                <div class="btn-group">
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-floppy-disk"></i> ${dangSua ? 'Lưu thay đổi' : 'Thêm mã'}</button>
                    <c:if test="${dangSua}">
                        <a href="${ctx}/quanlymagiamgiavanchuyen?loc=${fn:escapeXml(loc)}&q=${fn:escapeXml(q)}" class="btn-action btn-sua" style="text-decoration:none; display:inline-flex; align-items:center;">Hủy sửa</a>
                    </c:if>
                </div>
            </form>
                </div>
            </div>

            <div class="panel-title">Danh sách mã giảm giá vận chuyển</div>
            <div class="loc-tabs">
                <a href="${ctx}/quanlymagiamgiavanchuyen?loc=all&q=${fn:escapeXml(q)}" class="${loc == 'all' ? 'on' : ''}">Tất cả</a>
                <a href="${ctx}/quanlymagiamgiavanchuyen?loc=hieuluc&q=${fn:escapeXml(q)}" class="${loc == 'hieuluc' ? 'on' : ''}">Đang hiệu lực</a>
                <a href="${ctx}/quanlymagiamgiavanchuyen?loc=chuabd&q=${fn:escapeXml(q)}" class="${loc == 'chuabd' ? 'on' : ''}">Chưa bắt đầu</a>
                <a href="${ctx}/quanlymagiamgiavanchuyen?loc=hethan&q=${fn:escapeXml(q)}" class="${loc == 'hethan' ? 'on' : ''}">Hết hạn / hết lượt</a>
                <a href="${ctx}/quanlymagiamgiavanchuyen?loc=khoa&q=${fn:escapeXml(q)}" class="${loc == 'khoa' ? 'on' : ''}">Đã khóa</a>
            </div>
            <form action="${ctx}/quanlymagiamgiavanchuyen" method="GET" class="search-form">
                <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                <div class="form-group"><label style="font-size:12px;font-weight:600;color:#7d7a70;text-transform:uppercase;">Tìm kiếm</label>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã hoặc tên chương trình..."></div>
                <div class="form-group"><label style="font-size:12px;font-weight:600;color:#7d7a70;text-transform:uppercase;">Hiệu lực từ ngày</label>
                    <input type="date" name="tungay" id="locTuNgay" value="<c:out value='${param.tungay}'/>"></div>
                <div class="form-group"><label style="font-size:12px;font-weight:600;color:#7d7a70;text-transform:uppercase;">Đến ngày</label>
                    <input type="date" name="denngay" id="locDenNgay" value="<c:out value='${param.denngay}'/>"></div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
                <button type="button" class="btn-action btn-sua" id="xoaLocNgay">Xóa lọc ngày</button>
            </form>
            <div style="margin:-6px 0 14px; font-size:13px; color:#7d7a70;">
                <span id="locKetQua"></span>
                <span id="locNgayLoi" style="display:none; color:#b3261e; margin-left:10px;">&ldquo;Hiệu lực từ ngày&rdquo; phải trước hoặc bằng &ldquo;Đến ngày&rdquo;.</span>
            </div>

            <div class="table-container tbl-scroll">
                <table>
                    <thead>
                        <tr>
                            <th>Mã</th><th>Chương trình</th><th>Ưu đãi</th><th>Đơn tối thiểu</th><th>Áp dụng cho</th>
                            <th>Còn lại</th><th>Đã dùng</th><th>Thời gian</th><th>Tình trạng</th><th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty dsMa}">
                            <tr><td colspan="10" class="empty-row">Không có mã giảm giá vận chuyển nào.</td></tr>
                        </c:if>
                        <c:forEach var="m" items="${dsMa}">
                            <tr class="dong-ma ${dangSua and mvc.ma == m.ma ? 'row-selected' : ''}" data-bd="${m.ngayBatDauInput}" data-kt="${m.ngayKetThucInput}">
                                <td class="code-cell"><c:out value="${m.ma}"/></td>
                                <td style="text-align:left;"><c:out value="${m.tenphieu}"/></td>
                                <td><c:out value="${m.moTaUuDai}"/></td>
                                <td><c:choose><c:when test="${m.dieukien > 0}"><fmt:formatNumber value="${m.dieukien}" type="number" groupingUsed="true"/>đ</c:when><c:otherwise><span class="muted">Không</span></c:otherwise></c:choose></td>
                                <td><c:out value="${m.tenApDung}"/></td>
                                <td><b>${m.soluong}</b> lượt</td>
                                <td>${m.soDonDung} đơn</td>
                                <td style="white-space:nowrap;">${m.ngayBatDauText}<br>&rarr; ${m.ngayKetThucText}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${m.tinhTrang == 'HIEULUC'}"><span class="badge badge-top">Đang hiệu lực</span></c:when>
                                        <c:when test="${m.tinhTrang == 'KHOA'}"><span class="badge badge-hide">Đã khóa</span></c:when>
                                        <c:when test="${m.tinhTrang == 'CHUABATDAU'}"><span class="badge badge-pin">Chưa bắt đầu</span></c:when>
                                        <c:otherwise><span class="badge badge-muted"><c:out value="${m.tinhTrangText}"/></span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="act">
                                        <a class="btn-update" href="${ctx}/quanlymagiamgiavanchuyen?sua=${fn:escapeXml(m.ma)}&loc=${fn:escapeXml(loc)}&q=${fn:escapeXml(q)}#formMa">Sửa</a>
                                        <form action="${ctx}/quanlymagiamgiavanchuyen" method="POST">
                                            <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                            <input type="hidden" name="ma" value="<c:out value='${m.ma}'/>">
                                            <input type="hidden" name="loc" value="<c:out value='${loc}'/>">
                                            <input type="hidden" name="q" value="<c:out value='${q}'/>">
                                            <c:choose>
                                                <c:when test="${m.trangthai}">
                                                    <button type="submit" name="action" value="khoa" class="btn-xoa" onclick="return confirm('Khóa mã ${fn:escapeXml(m.ma)}? Khách sẽ không dùng được mã này nữa (có thể mở khóa lại).');">Khóa</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="submit" name="action" value="mokhoa" class="btn-mokhoa">Mở khóa</button>
                                                </c:otherwise>
                                            </c:choose>
                                            <c:if test="${m.soDonDung == 0}">
                                                <button type="submit" name="action" value="xoa" class="btn-xoa" onclick="return confirm('Xóa hẳn mã ${fn:escapeXml(m.ma)}? Chỉ xóa được khi chưa có đơn nào dùng mã.');">Xóa</button>
                                            </c:if>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            <div class="panel-title">Đơn hàng gần đây dùng mã vận chuyển</div>
            <div class="table-container tbl-scroll">
                <table>
                    <thead>
                        <tr><th>Mã đơn</th><th>Ngày đặt</th><th>Khách hàng</th><th>Mã</th><th>Phí gốc</th><th>Giảm</th><th>Khách trả</th><th>Ghi chú</th></tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty dsDon}">
                            <tr><td colspan="8" class="empty-row">Chưa có đơn hàng nào dùng mã giảm giá vận chuyển.</td></tr>
                        </c:if>
                        <c:forEach var="d" items="${dsDon}">
                            <tr>
                                <td><b>#ORD-${d.madonhang}</b></td>
                                <td><fmt:formatDate value="${d.ngaydat}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td style="text-align:left;"><c:out value="${d.hoten}"/><br><span class="muted"><c:out value="${d.makhachhang}"/></span></td>
                                <td class="code-cell"><c:out value="${d.ma}"/></td>
                                <td><fmt:formatNumber value="${d.phiGoc}" type="number" groupingUsed="true"/>đ</td>
                                <td><span class="money-off ${d.daHoan ? 'refunded' : ''}">- <fmt:formatNumber value="${d.tienGiam}" type="number" groupingUsed="true"/>đ</span></td>
                                <td><fmt:formatNumber value="${d.phiThu}" type="number" groupingUsed="true"/>đ</td>
                                <td><c:if test="${d.daHoan}"><span class="muted">Đơn đã hủy - đã hoàn lượt mã</span></c:if></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>

            </c:otherwise>
            </c:choose>
        </div>

        <script>
            // Ô nhập thay đổi theo loại giảm: miễn phí -> chỉ có "giảm tối đa"; giảm tiền -> chỉ có "số tiền"; giảm % -> có cả hai.
            function capNhatLoai() {
                var sel = document.getElementById('loaiGiam');
                if (!sel) { return; }
                var loai = sel.value;
                var nhomGt = document.getElementById('nhomGiaTri'), nhomMax = document.getElementById('nhomToiDa');
                var inGt = document.getElementById('inGiaTri'), nhan = document.getElementById('nhanGiaTri');
                nhomGt.style.display = loai === '2' ? 'none' : '';
                nhomMax.style.display = loai === '0' ? 'none' : '';
                if (loai === '1') { nhan.textContent = 'Phần trăm giảm (1 - 100 %)'; inGt.setAttribute('max', '100'); inGt.setAttribute('min', '1'); }
                else { nhan.textContent = 'Số tiền giảm (đ)'; inGt.removeAttribute('max'); inGt.setAttribute('min', '1'); }
                inGt.required = loai !== '2';
            }
            capNhatLoai();
            // Thêm mới: gợi ý sẵn ngày bắt đầu = hôm nay, kết thúc = sau 1 tháng
            (function () {
                var bd = document.getElementById('inBatDau'), kt = document.getElementById('inKetThuc');
                if (!bd || !kt || bd.value || kt.value) { return; }
                function iso(d) { return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); }
                var hn = new Date(), sau = new Date(); sau.setMonth(sau.getMonth() + 1);
                bd.value = iso(hn); kt.value = iso(sau);
            })();
        </script>
        <script>
            // Thanh đóng/mở form thêm mã (đang sửa thì mở sẵn)
            (function () {
                var toggle = document.getElementById('formToggle'), body = document.getElementById('formBody');
                if (!toggle || !body) return;
                var nhanEl = document.getElementById('formToggleText'), nhan = nhanEl.getAttribute('data-nhan');
                function moForm(mo) {
                    body.style.display = mo ? '' : 'none';
                    toggle.classList.toggle('open', mo);
                    toggle.setAttribute('aria-expanded', mo ? 'true' : 'false');
                    nhanEl.textContent = mo ? 'Đóng' : nhan;
                }
                toggle.addEventListener('click', function () { moForm(body.style.display === 'none'); });
                toggle.addEventListener('keydown', function (e) {
                    if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); moForm(body.style.display === 'none'); }
                });
                moForm(toggle.getAttribute('data-open') === '1');
            })();

            // Lọc theo ngày: giữ các mã có thời gian hiệu lực giao với khoảng [Từ ngày, Đến ngày]
            (function () {
                var tu = document.getElementById('locTuNgay'), den = document.getElementById('locDenNgay');
                if (!tu || !den) return;
                var kq = document.getElementById('locKetQua'), loi = document.getElementById('locNgayLoi');
                var rows = document.querySelectorAll('tr.dong-ma');
                function loc() {
                    var a = tu.value, b = den.value, hien = 0, sai = a && b && a > b;
                    loi.style.display = sai ? '' : 'none';
                    rows.forEach(function (r) {
                        var bd = (r.getAttribute('data-bd') || '').substring(0, 10), kt = (r.getAttribute('data-kt') || '').substring(0, 10);
                        var ok = sai || ((!b || !bd || bd <= b) && (!a || !kt || kt >= a));
                        r.style.display = ok ? '' : 'none';
                        if (ok) hien++;
                    });
                    kq.textContent = (a || b) ? 'Hiển thị ' + hien + '/' + rows.length + ' mã' : '';
                }
                tu.addEventListener('change', loc);
                den.addEventListener('change', loc);
                document.getElementById('xoaLocNgay').addEventListener('click', function () { tu.value = ''; den.value = ''; loc(); });
                loc();
            })();
        </script>
    </body>
</html>
