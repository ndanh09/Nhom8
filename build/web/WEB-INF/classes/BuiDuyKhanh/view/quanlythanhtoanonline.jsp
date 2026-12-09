<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý thanh toán online</title>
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

            /* Sidebar */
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
            
            h2.section-title { font-family:var(--font-head); font-size:20px; color:#8a6a1c; margin:35px 0 15px; display:flex; align-items:center; gap:10px; }
            h2.section-title:first-of-type { margin-top:0; }

            form.admin-form { background-color:#f2efe4; padding:28px; border:2px solid #c9a24b; border-radius:12px; display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:10px; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .form-group { display:flex; flex-direction:column; gap:6px; }
            form.admin-form label { font-weight:600; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:0.5px; }
            form.admin-form input, form.admin-form select { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; transition:all 0.3s ease; }
            form.admin-form input:focus, form.admin-form select:focus { border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15); background-color:#ebe6d6; }
            
            .btn-group { grid-column:span 2; display:flex; gap:15px; border-top:1px solid rgba(201,162,75,0.3); padding-top:20px; margin-top:5px; }
            .btn-action { padding:12px 24px; font-size:12.5px; font-weight:700; text-transform:uppercase; cursor:pointer; border-radius:8px; transition:all 0.3s ease; letter-spacing:0.5px; }
            .btn-them { background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; border:none; box-shadow:0 4px 15px rgba(201,162,75,0.3); }
            .btn-them:hover { opacity:0.9; transform:translateY(-2px); box-shadow:0 6px 20px rgba(201,162,75,0.4); }
            
            .btn-save { background:transparent; color:#8a6a1c; border:1px solid rgba(201,162,75,0.6); font-size:11.5px; font-weight:700; cursor:pointer; border-radius:6px; transition:all 0.2s ease; padding:6px 12px; }
            .btn-save:hover { background:#c9a24b; color:#000; box-shadow:0 0 10px rgba(201,162,75,0.5); }

            .btn-khoa { background:rgba(239, 68, 68, 0.1); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.4); padding:6px 16px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-khoa:hover { background:#b3261e; color:#1c1b18; box-shadow:0 0 10px rgba(239, 68, 68, 0.4); }

            .btn-mokhoa { background:rgba(34, 197, 94, 0.1); color:#2f7d4a; border:1px solid rgba(34, 197, 94, 0.4); padding:6px 16px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-mokhoa:hover { background:#2f7d4a; color:#1c1b18; box-shadow:0 0 10px rgba(34, 197, 94, 0.4); }

            .badge-hoatdong { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:20px; }
            .badge-khoa { color:#b3261e; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(239, 68, 68, 0.1); border:1px solid rgba(239, 68, 68, 0.4); padding:4px 10px; border-radius:20px; }

            .table-container { background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px; overflow:hidden; box-shadow:0 8px 30px rgba(40,30,0,0.14); margin-bottom:40px; }
            table { width:100%; border-collapse:collapse; }
            table th { background-color:#0d0d0e; color:#c9a24b; padding:15px 18px; text-transform:uppercase; font-size:11.5px; letter-spacing:0.5px; border-bottom:2px solid #c9a24b; border-right:1px solid rgba(201,162,75,0.2); }
            table th:last-child { border-right:none; }
            table td { padding:15px 18px; text-align:center; color:#1c1b18; font-size:13px; border-bottom:1px solid rgba(201,162,75,0.2); border-right:1px solid rgba(201,162,75,0.15); vertical-align:middle; }
            table td:last-child { border-right:none; }
            table tr:last-child td { border-bottom:none; }
            table tr:hover { background-color:rgba(201,162,75,0.03); }

            .anh-thumb { width:50px; height:50px; object-fit:cover; border-radius:6px; border:1px solid #c9a24b; transition:transform 0.2s; }
            .anh-thumb:hover { transform:scale(1.1); }
            .anh-cell { display:flex; gap:6px; justify-content:center; align-items:center; }
            .empty-row td { color:#6f6f6f; padding:24px; font-style:italic; }
            .ghi-chu-nho { font-size:12px; color:#7d7a70; margin-top:8px; margin-bottom:30px; font-style:italic; }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}

            /* ===== Quản lý banner ===== */
            form.admin-form .full { grid-column:span 2; }
            form.admin-form textarea { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:var(--font-body); font-size:13.5px; resize:vertical; min-height:70px; }
            form.admin-form textarea:focus { border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15); }
            .check-row { flex-direction:row !important; align-items:center; gap:10px !important; }
            .check-row input[type=checkbox] { width:auto !important; }
            .check-row label { margin:0; }
            .banner-thumb { width:190px; height:78px; object-fit:cover; border-radius:6px; border:1px solid #c9a24b; display:block; margin:0 auto; }
            .anh-hien-tai { width:260px; max-width:100%; height:100px; object-fit:cover; border-radius:6px; border:1px solid #c9a24b; }
            .tab-loc { display:flex; gap:10px; margin-bottom:20px; flex-wrap:wrap; }
            .tab-loc a { padding:8px 18px; border:1px solid rgba(201,162,75,0.6); border-radius:20px; text-decoration:none; color:#8a6a1c; font-size:12.5px; font-weight:700; text-transform:uppercase; letter-spacing:.4px; }
            .tab-loc a.on, .tab-loc a:hover { background:#c9a24b; color:#000; }
            .badge-vitri { font-size:11px; font-weight:700; text-transform:uppercase; padding:4px 10px; border-radius:20px; border:1px solid rgba(201,162,75,0.6); color:#8a6a1c; background:rgba(201,162,75,0.1); white-space:nowrap; }
            .act-cell { display:flex; gap:6px; justify-content:center; flex-wrap:wrap; }
            .act-cell form { margin:0; }
            a.btn-save { text-decoration:none; display:inline-block; }
            .banner-sub { font-size:12px; color:#7d7a70; margin-top:4px; }

            /* ===== Quản lý chất lượng đầu ra ===== */
            .intro { font-size:13.5px; color:#5d5a50; margin:-14px 0 26px; line-height:1.6; }
            .warn-box { background:rgba(201,162,75,0.12); border:1px solid #c9a24b; color:#6b5210; padding:14px 20px; border-radius:8px; margin-bottom:28px; font-size:14px; line-height:1.6; }

            .stat-grid { display:grid; grid-template-columns:repeat(6, 1fr); gap:14px; margin-bottom:34px; }
            .stat-card { background:#f2efe4; border:2px solid #c9a24b; border-radius:12px; padding:16px 14px; text-align:center; box-shadow:0 6px 20px rgba(40,30,0,0.12); }
            .stat-card .so { font-family:var(--font-head); font-size:30px; font-weight:700; color:#0d0d0e; line-height:1.1; }
            .stat-card .nhan { font-size:11.5px; font-weight:700; text-transform:uppercase; letter-spacing:.4px; color:#7d7a70; margin-top:6px; }
            .stat-card .phu { font-size:11.5px; color:#8f8b7d; margin-top:3px; }
            .stat-card.dat .so { color:#2f7d4a; }
            .stat-card.loi .so { color:#b3261e; }
            .stat-card.canh-bao { border-color:#b3261e; background:rgba(179,38,30,0.06); }

            .loi-row { display:grid; grid-template-columns:220px 1fr 60px; gap:14px; align-items:center; padding:11px 20px; border-bottom:1px solid rgba(201,162,75,0.2); font-size:13px; }
            .loi-row:last-child { border-bottom:none; }
            .loi-bar { height:10px; background:#ebe6d6; border-radius:10px; overflow:hidden; }
            .loi-bar span { display:block; height:100%; background:linear-gradient(90deg, #c9a24b, #b3261e); border-radius:10px; }
            .loi-row .sl { text-align:right; font-weight:700; }
            .rong-ghi-chu { padding:20px; text-align:center; color:#6f6f6f; font-style:italic; font-size:13px; }

            .don-info { display:grid; grid-template-columns:repeat(4, 1fr); gap:14px; background:#f2efe4; border:2px solid #c9a24b; border-radius:12px; padding:18px 22px; margin-bottom:16px; font-size:13px; }
            .don-info .k { font-size:11px; font-weight:700; text-transform:uppercase; color:#7d7a70; letter-spacing:.4px; margin-bottom:3px; }
            .tc-grid { grid-column:span 2; display:grid; grid-template-columns:1fr 1fr; gap:12px; }
            .tc-item { display:flex !important; flex-direction:row !important; align-items:flex-start; gap:12px; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; padding:12px 14px; cursor:pointer; text-transform:none !important; letter-spacing:0 !important; }
            .tc-item input[type=checkbox] { width:18px !important; height:18px; margin-top:2px; flex:0 0 auto; accent-color:#2f7d4a; }
            .tc-item strong { display:block; font-size:13.5px; color:#1c1b18; font-weight:600; }
            .tc-item em { display:block; font-size:12px; color:#7d7a70; font-style:normal; font-weight:400; margin-top:2px; }
            .kq-du-kien { grid-column:span 2; padding:12px 16px; border-radius:8px; font-weight:700; font-size:13.5px; }
            .kq-du-kien.dat { color:#2f7d4a; background:rgba(34,197,94,0.1); border:1px solid rgba(34,197,94,0.4); }
            .kq-du-kien.khongdat { color:#b3261e; background:rgba(239,68,68,0.08); border:1px solid rgba(239,68,68,0.4); }
            #khoiXuLy { grid-column:span 2; display:none; }

            .badge-chua { color:#6f6f6f; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(120,120,120,0.1); border:1px solid rgba(120,120,120,0.35); padding:4px 10px; border-radius:20px; white-space:nowrap; }
            .badge-cho { color:#8a6a1c; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(201,162,75,0.15); border:1px solid rgba(201,162,75,0.6); padding:4px 10px; border-radius:20px; white-space:nowrap; }
            tr.hang-loi td { background:rgba(179,38,30,0.05); }
            .sub { font-size:12px; color:#7d7a70; margin-top:4px; }
            .tab-loc { display:flex; gap:10px; margin-bottom:14px; flex-wrap:wrap; }
            .tab-loc a { padding:8px 18px; border:1px solid rgba(201,162,75,0.6); border-radius:20px; text-decoration:none; color:#8a6a1c; font-size:12.5px; font-weight:700; text-transform:uppercase; letter-spacing:.4px; }
            .tab-loc a.on, .tab-loc a:hover { background:#c9a24b; color:#000; }
            .tim-kiem { display:flex; gap:10px; margin-bottom:18px; }
            .tim-kiem input { flex:1; max-width:380px; padding:10px 14px; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; outline:none; font-size:13.5px; }
            .act-cell { display:flex; gap:6px; justify-content:center; flex-wrap:wrap; }
            .act-cell form { margin:0; }
            a.btn-save { text-decoration:none; display:inline-block; }
            .anh-thumb { width:44px; height:44px; }
            @media (max-width:1300px) { .stat-grid { grid-template-columns:repeat(3, 1fr); } }

            /* ===== Quản lý thanh toán online ===== */
            .badge-hoan { color:#5b3fa0; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(91,63,160,0.1); border:1px solid rgba(91,63,160,0.4); padding:4px 10px; border-radius:20px; white-space:nowrap; }
            .badge-coc { color:#5b3fa0; font-weight:700; font-size:10.5px; text-transform:uppercase; border:1px solid rgba(91,63,160,0.5); padding:2px 8px; border-radius:20px; white-space:nowrap; display:inline-block; margin-top:4px; }
            .badge-lech { color:#b3261e; font-weight:700; font-size:10.5px; text-transform:uppercase; border:1px solid rgba(179,38,30,0.5); padding:2px 8px; border-radius:20px; white-space:nowrap; display:inline-block; margin-top:4px; }
            form.admin-form input[type=radio] { width:auto !important; padding:0; accent-color:#8a6a1c; }
            .radio-row { display:flex; gap:22px; align-items:center; padding:10px 0; font-size:13.5px; }
            .radio-row label { display:flex !important; flex-direction:row !important; align-items:center; gap:8px; text-transform:none !important; letter-spacing:0 !important; font-size:13.5px !important; color:#1c1b18 !important; cursor:pointer; }
            .pt-input { width:100%; padding:8px 12px; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; font-size:13px; outline:none; }
            .pt-bat { display:flex; align-items:center; justify-content:center; gap:6px; font-size:12.5px; }
            .pt-bat input { width:18px; height:18px; accent-color:#2f7d4a; }
            .tien-lon { font-weight:700; white-space:nowrap; }
            .cot-ngay { font-size:12px; line-height:1.55; text-align:left; white-space:nowrap; }
            .badge-xn { color:#1b1405; font-weight:700; font-size:11px; text-transform:uppercase; background:linear-gradient(135deg,#efd78f,#c9a24b); border:1px solid #a8832f; padding:4px 10px; border-radius:20px; display:inline-block; line-height:1.35; text-align:center; }
            tr.hang-xn td { background:rgba(201,162,75,0.16); }
            .khach-bao { font-size:12px; color:#8a6a1c; margin-top:4px; font-weight:600; }
            .stat-card.cho-xn { border-color:#a8832f; background:rgba(201,162,75,0.18); }
</style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Quản lý thanh toán online</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="thanhtoan"/></jsp:include>

        <div class="container">
            <h1>Quản Lý Thanh Toán Online</h1>
            <div class="title-line"></div>
            <p class="intro">Khách chọn chuyển khoản qua QR (Techcombank, MSB, VietinBank) khi đặt hàng. Khi khách bấm <strong>"Tôi đã chuyển khoản"</strong>, giao dịch hiện ở trạng thái
                <strong>Chờ xác nhận</strong>: bạn đối chiếu sao kê ngân hàng rồi bấm <strong>Xác nhận đã thu</strong> (nhập mã giao dịch ngân hàng). Mỗi đơn chỉ thu <strong>một lần</strong>, mỗi mã giao dịch chỉ ghi nhận <strong>một lần</strong>; giao dịch không bị xóa để đối soát.</p>

            <c:if test="${not empty sessionScope.success}">
                <div id="toast-message" style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <% session.removeAttribute("success"); %>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div id="error-message" style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <% session.removeAttribute("error"); %>
            </c:if>

            <c:if test="${thieuMigration}">
                <div class="warn-box">
                    <i class="fa-solid fa-triangle-exclamation"></i> Chưa có bảng dữ liệu cho phần thanh toán online.
                    Hãy chạy file <strong>migration_thanhtoan_online.sql</strong> (thư mục BuiDuyKhanh/khac) trên database <strong>datn</strong> rồi tải lại trang.
                </div>
            </c:if>

            <c:if test="${not thieuMigration}">

                <%-- ===== THỐNG KÊ ===== --%>
                <div class="stat-grid">
                    <div class="stat-card"><div class="so">${thongKe.cho_sl}</div><div class="nhan">Chờ khách chuyển</div><div class="phu"><fmt:formatNumber value="${thongKe.cho_tien}" pattern="#,###"/>đ</div></div>
                    <div class="stat-card cho-xn ${thongKe.xn_sl > 0 ? 'canh-bao' : ''}"><div class="so">${thongKe.xn_sl}</div><div class="nhan">Khách báo đã chuyển - chờ xác nhận</div><div class="phu"><fmt:formatNumber value="${thongKe.xn_tien}" pattern="#,###"/>đ</div></div>
                    <div class="stat-card dat"><div class="so">${thongKe.da_sl}</div><div class="nhan">Đã thanh toán</div><div class="phu"><fmt:formatNumber value="${thongKe.da_tien}" pattern="#,###"/>đ đã thu</div></div>
                    <div class="stat-card loi"><div class="so">${thongKe.loi_sl}</div><div class="nhan">Thất bại</div></div>
                    <div class="stat-card"><div class="so">${thongKe.hoan_sl}</div><div class="nhan">Đã hoàn tiền</div><div class="phu"><fmt:formatNumber value="${thongKe.hoan_tien}" pattern="#,###"/>đ</div></div>
                    <div class="stat-card dat"><div class="so">${tyLeThanhCong}%</div><div class="nhan">Tỷ lệ thành công</div><div class="phu">trên ${thongKe.da_sl + thongKe.hoan_sl + thongKe.loi_sl} giao dịch có kết quả</div></div>
                </div>

                <h2 class="section-title"><i class="fa-solid fa-chart-pie"></i> Tiền đã thu theo ngân hàng</h2>
                <div class="table-container">
                    <c:choose>
                        <c:when test="${empty thongKePT}"><div class="rong-ghi-chu">Chưa có giao dịch nào được xác nhận thanh toán.</div></c:when>
                        <c:otherwise>
                            <table>
                                <thead><tr><th>Ngân hàng</th><th>Số giao dịch</th><th>Tổng tiền đã thu</th></tr></thead>
                                <tbody>
                                    <c:forEach var="r" items="${thongKePT}">
                                        <tr>
                                            <td style="text-align:left;"><strong><c:out value="${r[0]}"/></strong></td>
                                            <td>${r[1]}</td>
                                            <td class="tien-lon"><fmt:formatNumber value="${r[2]}" pattern="#,###"/>đ</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>

                <%-- ===== GHI NHẬN GIAO DỊCH ===== --%>
                <h2 class="section-title"><i class="fa-solid fa-plus-circle"></i> Ghi nhận giao dịch thủ công (khách chuyển ngoài luồng đặt hàng)</h2>
                <c:if test="${empty dsPhuongThucBat}">
                    <div class="warn-box">Hiện không có ngân hàng nào đang bật. Hãy bật ít nhất một ngân hàng ở phần "Cấu hình ngân hàng nhận tiền" bên dưới.</div>
                </c:if>
                <form action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="POST" class="admin-form" id="formGhiNhan">
                    <input type="hidden" name="action" value="them">
                    <input type="hidden" name="loc" value="${locTrangThai}">
                    <input type="hidden" name="pt" value="${ptLoc}">
                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">

                    <div class="form-group">
                        <label>Mã đơn hàng:</label>
                        <input type="number" name="madonhang" min="1" required placeholder="VD: 105">
                    </div>
                    <div class="form-group">
                        <label>Ngân hàng:</label>
                        <select name="maphuongthuc" required>
                            <c:forEach var="p" items="${dsPhuongThucBat}">
                                <option value="${p.maphuongthuc}"><c:out value="${p.tenphuongthuc}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <c:if test="${choPhepDatCoc}">
                        <div class="form-group">
                            <label>Hình thức:</label>
                            <select name="hinhthuc">
                                <option value="TOANBO">Thanh toán toàn bộ</option>
                                <option value="DATCOC">Đặt cọc ${tiLeCoc}%</option>
                            </select>
                        </div>
                    </c:if>
                    <div class="form-group">
                        <label>Số tiền (đ) - để trống = đúng tổng đơn (hoặc đúng tiền cọc nếu chọn đặt cọc):</label>
                        <input type="text" name="sotien" inputmode="numeric" maxlength="20" placeholder="VD: 450000">
                    </div>
                    <div class="form-group">
                        <label>Mã giao dịch ngân hàng / ví:</label>
                        <input type="text" name="magiaodich" id="magiaodich" maxlength="100" placeholder="Bắt buộc nếu đã nhận tiền">
                    </div>
                    <div class="form-group full">
                        <label>Tình trạng khi ghi nhận:</label>
                        <div class="radio-row">
                            <label><input type="radio" name="trangthai" value="cho" checked> Chờ thanh toán (khách chưa chuyển)</label>
                            <label><input type="radio" name="trangthai" value="da"> Đã nhận tiền</label>
                        </div>
                    </div>
                    <div class="form-group full">
                        <label>Ghi chú:</label>
                        <textarea name="ghichu" maxlength="500" placeholder="Tối đa 500 ký tự"></textarea>
                    </div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them" ${empty dsPhuongThucBat ? 'disabled' : ''}>Ghi nhận giao dịch</button>
                    </div>
                </form>
                <p class="ghi-chu-nho">Số tiền đơn = tổng các sản phẩm chưa hủy (đã trừ mã giảm giá), khớp hóa đơn. Đơn đã thanh toán online hoặc đang có giao dịch chờ sẽ không ghi nhận thêm.</p>

                <%-- ===== DANH SÁCH GIAO DỊCH ===== --%>
                <h2 class="section-title"><i class="fa-solid fa-list-check"></i> Danh sách giao dịch (${dsGiaoDich.size()})</h2>
                <div class="tab-loc">
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline" class="${empty locTrangThai ? 'on' : ''}">Tất cả</a>
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline?loc=cho" class="${locTrangThai == 'cho' ? 'on' : ''}">Chờ khách chuyển</a>
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline?loc=xacnhan" class="${locTrangThai == 'xacnhan' ? 'on' : ''}">Chờ xác nhận<c:if test="${thongKe.xn_sl > 0}"> (${thongKe.xn_sl})</c:if></a>
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline?loc=da" class="${locTrangThai == 'da' ? 'on' : ''}">Đã thanh toán</a>
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline?loc=loi" class="${locTrangThai == 'loi' ? 'on' : ''}">Thất bại</a>
                    <a href="${pageContext.request.contextPath}/quanlythanhtoanonline?loc=hoan" class="${locTrangThai == 'hoan' ? 'on' : ''}">Đã hoàn tiền</a>
                </div>
                <form class="tim-kiem" action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="GET">
                    <input type="hidden" name="loc" value="${locTrangThai}">
                    <select name="pt" style="padding:10px 14px; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; font-size:13.5px;">
                        <option value="">Mọi ngân hàng</option>
                        <c:forEach var="p" items="${dsPhuongThuc}">
                            <option value="${p.maphuongthuc}" ${ptLoc == p.maphuongthuc ? 'selected' : ''}><c:out value="${p.tenphuongthuc}"/></option>
                        </c:forEach>
                    </select>
                    <input type="text" name="keyword" maxlength="100" value="<c:out value='${keyword}'/>" placeholder="Tìm theo mã đơn, mã giao dịch, tên khách...">
                    <button type="submit" class="btn-save" style="padding:10px 20px;">Tìm</button>
                </form>

                <div class="table-container">
                    <table>
                        <thead>
                            <tr><th>Mã GD</th><th>Đơn hàng</th><th>Ngân hàng</th><th>Số tiền</th><th>Mã giao dịch</th><th>Trạng thái</th><th>Thời gian</th><th>Ghi chú / Lý do</th><th>Chức năng</th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="g" items="${dsGiaoDich}">
                                <tr class="${g.choXacNhan ? 'hang-xn' : ''}">
                                    <td><strong>#${g.mathanhtoan}</strong></td>
                                    <td style="text-align:left;"><strong>#${g.madonhang}</strong><div class="sub"><c:out value="${g.hoten}"/></div></td>
                                    <td><c:out value="${g.tenphuongthuc}"/></td>
                                    <td>
                                        <span class="tien-lon"><fmt:formatNumber value="${g.sotien}" pattern="#,###"/>đ</span>
                                        <c:if test="${g.datCoc}">
                                            <div><span class="badge-coc">Đặt cọc ${g.tiLeCocApDung}%</span></div>
                                            <div class="sub">Còn lại <fmt:formatNumber value="${g.conlai}" pattern="#,###"/>đ thu khi giao hàng</div>
                                        </c:if>
                                        <c:if test="${g.donDaHuy}">
                                            <div><span class="badge-lech">Đơn đã hủy</span></div>
                                            <div class="sub">Cần đánh dấu thất bại / hoàn tiền</div>
                                        </c:if>
                                        <c:if test="${g.lechTien}">
                                            <div><span class="badge-lech">${g.datCoc ? 'Lệch tiền cọc' : 'Lệch tổng đơn'}</span></div>
                                            <div class="sub">Đơn hiện: <fmt:formatNumber value="${g.tongdon}" pattern="#,###"/>đ</div>
                                        </c:if>
                                    </td>
                                    <td style="font-size:12.5px;"><c:out value="${empty g.magiaodich ? '—' : g.magiaodich}"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${g.cho}"><span class="badge-cho">Chờ khách chuyển</span></c:when>
                                            <c:when test="${g.choXacNhan}"><span class="badge-xn">Khách báo đã chuyển<br>chờ xác nhận</span></c:when>
                                            <c:when test="${g.daThanhToan}"><span class="badge-hoatdong">Đã thanh toán</span></c:when>
                                            <c:when test="${g.thatBai}"><span class="badge-khoa">Thất bại</span></c:when>
                                            <c:otherwise><span class="badge-hoan">Đã hoàn tiền</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td class="cot-ngay">
                                        Tạo: <fmt:formatDate value="${g.ngaytao}" pattern="dd/MM/yyyy HH:mm"/>
                                        <c:if test="${not empty g.ngaykhachbao}"><br>Khách báo: <fmt:formatDate value="${g.ngaykhachbao}" pattern="dd/MM/yyyy HH:mm"/></c:if>
                                        <c:if test="${not empty g.ngayxacnhan}"><br>Thu tiền: <fmt:formatDate value="${g.ngayxacnhan}" pattern="dd/MM/yyyy HH:mm"/></c:if>
                                        <c:if test="${not empty g.ngayhoan}"><br>Hoàn: <fmt:formatDate value="${g.ngayhoan}" pattern="dd/MM/yyyy HH:mm"/></c:if>
                                        <c:if test="${not empty g.nguoixuly}"><br><span class="sub">Xử lý: <c:out value="${g.nguoixuly}"/></span></c:if>
                                    </td>
                                    <td style="text-align:left; font-size:12.5px;">
                                        <c:if test="${g.cho or g.choXacNhan}"><div class="sub">Nội dung CK: <strong><c:out value="${g.noidung}"/></strong></div></c:if>
                                        <c:if test="${not empty g.ghichukhach}"><div class="khach-bao">Khách ghi: <c:out value="${g.ghichukhach}"/></div></c:if>
                                        <c:if test="${not empty g.ghichu}"><div><c:out value="${g.ghichu}"/></div></c:if>
                                        <c:if test="${not empty g.lydo}"><div class="sub">Lý do: <c:out value="${g.lydo}"/></div></c:if>
                                        <c:if test="${empty g.ghichu and empty g.lydo and empty g.ghichukhach and not (g.cho or g.choXacNhan)}">—</c:if>
                                    </td>
                                    <td>
                                        <div class="act-cell">
                                            <c:if test="${g.cho or g.choXacNhan}">
                                                <form action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="POST"
                                                      onsubmit="if (this.magiaodich.value === '') { var m = prompt('Đối chiếu sao kê ngân hàng, nhập MÃ GIAO DỊCH để xác nhận đã nhận tiền:'); if (!m || !m.trim()) { return false; } this.magiaodich.value = m.trim(); } return confirm('Xác nhận ĐÃ NHẬN ${g.sotien} đ cho đơn #${g.madonhang}?');">
                                                    <input type="hidden" name="action" value="xacnhan">
                                                    <input type="hidden" name="mathanhtoan" value="${g.mathanhtoan}">
                                                    <input type="hidden" name="magiaodich" value="<c:out value='${g.magiaodich}'/>">
                                                    <input type="hidden" name="loc" value="${locTrangThai}">
                                                    <input type="hidden" name="pt" value="${ptLoc}">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <button type="submit" class="btn-mokhoa">${g.choXacNhan ? 'Xác nhận thanh toán' : 'Xác nhận đã thu'}</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="POST"
                                                      onsubmit="var l = prompt('Lý do thất bại (có thể để trống):'); if (l === null) { return false; } this.lydo.value = l.trim(); return true;">
                                                    <input type="hidden" name="action" value="thatbai">
                                                    <input type="hidden" name="mathanhtoan" value="${g.mathanhtoan}">
                                                    <input type="hidden" name="lydo" value="">
                                                    <input type="hidden" name="loc" value="${locTrangThai}">
                                                    <input type="hidden" name="pt" value="${ptLoc}">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <button type="submit" class="btn-khoa">${g.choXacNhan ? 'Không nhận được tiền' : 'Thất bại'}</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${g.daThanhToan}">
                                                <form action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="POST"
                                                      onsubmit="var l = prompt('Lý do hoàn tiền (bắt buộc):'); if (!l || !l.trim()) { return false; } this.lydo.value = l.trim(); return confirm('Hoàn lại TOÀN BỘ ${g.sotien} đ của đơn #${g.madonhang}?');">
                                                    <input type="hidden" name="action" value="hoan">
                                                    <input type="hidden" name="mathanhtoan" value="${g.mathanhtoan}">
                                                    <input type="hidden" name="lydo" value="">
                                                    <input type="hidden" name="loc" value="${locTrangThai}">
                                                    <input type="hidden" name="pt" value="${ptLoc}">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <button type="submit" class="btn-khoa">Hoàn tiền</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${g.thatBai or g.daHoan}">—</c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty dsGiaoDich}">
                                <tr class="empty-row"><td colspan="9">Không có giao dịch nào phù hợp.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                <p class="ghi-chu-nho">Hiển thị tối đa 500 giao dịch mới nhất. "Lệch tổng đơn" nghĩa là số tiền ghi nhận khác tổng tiền đơn hiện tại (ví dụ đơn vừa hủy bớt sản phẩm) - cần đối soát lại với khách.</p>

                <%-- ===== CẤU HÌNH PHƯƠNG THỨC ===== --%>
                <h2 class="section-title"><i class="fa-solid fa-gear"></i> Cấu hình ngân hàng nhận tiền</h2>
                <div class="table-container">
                    <table>
                        <thead><tr><th>Ngân hàng</th><th>Chủ tài khoản</th><th>Số tài khoản</th><th>Chi nhánh / ghi chú</th><th>Đang bật</th><th>Chức năng</th></tr></thead>
                        <tbody>
                            <c:forEach var="p" items="${dsPhuongThuc}">
                                <tr>
                                    <td style="text-align:left;"><strong><c:out value="${p.tenphuongthuc}"/></strong><div class="sub">${p.maphuongthuc}</div></td>
                                    <td><input class="pt-input" type="text" name="tenchutk" form="pt_${p.maphuongthuc}" maxlength="100" value="<c:out value='${p.tenchutk}'/>" placeholder="HOANG THANH SON"></td>
                                    <td><input class="pt-input" type="text" name="sotaikhoan" form="pt_${p.maphuongthuc}" maxlength="30" inputmode="numeric" value="<c:out value='${p.sotaikhoan}'/>" placeholder="Số tài khoản"></td>
                                    <td><input class="pt-input" type="text" name="thongtin" form="pt_${p.maphuongthuc}" maxlength="300" value="<c:out value='${p.thongtin}'/>" placeholder="Chi nhánh / ghi chú"></td>
                                    <td><label class="pt-bat"><input type="checkbox" name="bat" form="pt_${p.maphuongthuc}" ${p.bat ? 'checked' : ''}> Bật</label></td>
                                    <td><button type="submit" form="pt_${p.maphuongthuc}" class="btn-save">Lưu</button></td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
                <%-- Form đặt NGOÀI bảng (HTML không cho form nằm trực tiếp trong <tr>); các ô nhập liên kết qua thuộc tính form="..." --%>
                <c:forEach var="p" items="${dsPhuongThuc}">
                    <form action="${pageContext.request.contextPath}/quanlythanhtoanonline" method="POST" id="pt_${p.maphuongthuc}">
                        <input type="hidden" name="action" value="pt_luu">
                        <input type="hidden" name="maphuongthuc" value="${p.maphuongthuc}">
                        <input type="hidden" name="loc" value="${locTrangThai}">
                        <input type="hidden" name="pt" value="${ptLoc}">
                        <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                    </form>
                </c:forEach>
                <p class="ghi-chu-nho">Tắt một ngân hàng thì khách không còn thấy lựa chọn đó khi đặt hàng và admin không ghi nhận mới được; các giao dịch cũ vẫn giữ nguyên. Ảnh QR của từng ngân hàng nằm trong web/image (qr_techcombank.png, qr_msb.png, qr_vietinbank.png) - đổi số tài khoản thì nhớ thay ảnh QR tương ứng.</p>
            </c:if>
        </div>

        <script>
            (function () {
                var radios = document.querySelectorAll('#formGhiNhan input[name=trangthai]');
                var magd = document.getElementById('magiaodich');
                if (!radios.length || !magd) { return; }
                function capNhat() {
                    var da = document.querySelector('#formGhiNhan input[name=trangthai]:checked').value === 'da';
                    magd.required = da;
                }
                radios.forEach(function (r) { r.addEventListener('change', capNhat); });
                capNhat();
            })();
        </script>
    </body>
</html>
