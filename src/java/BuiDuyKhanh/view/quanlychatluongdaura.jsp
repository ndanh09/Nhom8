<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý chất lượng đầu ra</title>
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
</style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Quản lý chất lượng đầu ra</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="chatluong"/></jsp:include>

        <div class="container">
            <h1>Quản Lý Chất Lượng Đầu Ra</h1>
            <div class="title-line"></div>
            <p class="intro">Kiểm tra hàng trước khi giao cho khách theo 6 tiêu chí: đúng mẫu, đúng size, đủ số lượng, ngoại quan, tem nhãn/phụ kiện và đóng gói.
                Chỉ cần thiếu 1 tiêu chí là đơn bị tính <strong>Không đạt</strong> và phải có hướng xử lý.</p>

            <c:if test="${not empty sessionScope.success}">
                <div id="toast-message" style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-check"></i> <span>${sessionScope.success}</span>
                </div>
                <% session.removeAttribute("success"); %>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div id="error-message" style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span>${sessionScope.error}</span>
                </div>
                <% session.removeAttribute("error"); %>
            </c:if>

            <c:if test="${thieuMigration}">
                <div class="warn-box">
                    <i class="fa-solid fa-triangle-exclamation"></i> Chưa có bảng dữ liệu cho phần chất lượng đầu ra.
                    Hãy chạy file <strong>migration_chatluong_daura.sql</strong> (thư mục BuiDuyKhanh/khac) trên database <strong>datn</strong> rồi tải lại trang.
                </div>
            </c:if>

            <c:if test="${not thieuMigration}">

                <%-- ===== THỐNG KÊ ===== --%>
                <div class="stat-grid">
                    <div class="stat-card"><div class="so">${thongKe.tong}</div><div class="nhan">Đơn cần kiểm tra</div></div>
                    <div class="stat-card"><div class="so">${thongKe.chua}</div><div class="nhan">Chưa kiểm tra</div></div>
                    <div class="stat-card dat"><div class="so">${thongKe.dat}</div><div class="nhan">Đạt</div></div>
                    <div class="stat-card loi"><div class="so">${thongKe.khongdat}</div><div class="nhan">Không đạt</div></div>
                    <div class="stat-card ${thongKe.chuaxuly > 0 ? 'canh-bao' : ''}"><div class="so">${thongKe.chuaxuly}</div><div class="nhan">Lỗi chưa xử lý</div></div>
                    <div class="stat-card dat"><div class="so">${tyLeDat}%</div><div class="nhan">Tỷ lệ đạt</div><div class="phu">trên ${daKiem} đơn đã kiểm</div></div>
                </div>

                <h2 class="section-title"><i class="fa-solid fa-chart-simple"></i> Lỗi thường gặp (trong các đơn không đạt)</h2>
                <div class="table-container">
                    <c:choose>
                        <c:when test="${thongKe.khongdat == 0}">
                            <div class="rong-ghi-chu">Chưa có đơn nào không đạt chất lượng.</div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="l" items="${dsLoi}">
                                <c:set var="sl" value="${thongKe[l[0]]}"/>
                                <fmt:formatNumber var="rong" value="${sl * 100 / thongKe.khongdat}" maxFractionDigits="0" groupingUsed="false"/>
                                <div class="loi-row">
                                    <span>${l[1]}</span>
                                    <div class="loi-bar"><span style="width:${rong}%"></span></div>
                                    <span class="sl">${sl}</span>
                                </div>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </div>

                <%-- ===== PHIẾU KIỂM TRA 1 ĐƠN ===== --%>
                <c:if test="${not empty donSua}">
                    <h2 class="section-title" id="formKiemTra">
                        <i class="fa-solid fa-clipboard-check"></i> Phiếu kiểm tra — đơn #${donSua.madonhang}
                        <c:if test="${donSua.daKiemTra}"> (kiểm tra lại, lần ${donSua.solankiemtra + 1})</c:if>
                    </h2>
                    <div class="don-info">
                        <div><div class="k">Khách hàng</div><c:out value="${donSua.hoten}"/></div>
                        <div><div class="k">Số điện thoại</div><c:out value="${donSua.sodienthoai}"/></div>
                        <div><div class="k">Tỉnh / thành</div><c:out value="${donSua.tinhthanh}"/></div>
                        <div><div class="k">Tình trạng đơn</div>${donSua.tinhtrangdon}</div>
                    </div>
                    <div class="table-container" style="margin-bottom:24px;">
                        <table>
                            <thead><tr><th>Ảnh</th><th>Sản phẩm cần kiểm</th><th>Size</th><th>Số lượng</th></tr></thead>
                            <tbody>
                                <c:forEach var="tt" items="${dongDon}">
                                    <tr>
                                        <td><img class="anh-thumb" src="${pageContext.request.contextPath}/image/${tt.hinhanh}" alt="" onerror="this.style.display='none'"></td>
                                        <td style="text-align:left;"><strong><c:out value="${empty tt.tensanpham ? tt.masanpham : tt.tensanpham}"/></strong><div class="sub">Mã: <c:out value="${tt.masanpham}"/></div></td>
                                        <td><c:out value="${tt.kichco}"/></td>
                                        <td>${tt.soluong}</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>

                    <form action="${pageContext.request.contextPath}/quanlychatluongdaura" method="POST" class="admin-form">
                        <input type="hidden" name="action" value="luu">
                        <input type="hidden" name="madonhang" value="${donSua.madonhang}">
                        <input type="hidden" name="loc" value="${locKetQua}">
                        <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">

                        <div class="tc-grid">
                            <label class="tc-item"><input type="checkbox" class="tc" name="dungmau" ${donSua.dungmau ? 'checked' : ''}><span><strong>Đúng mẫu / mã sản phẩm</strong><em>Khớp mẫu áo, phụ kiện ghi trong đơn</em></span></label>
                            <label class="tc-item"><input type="checkbox" class="tc" name="dungsize" ${donSua.dungsize ? 'checked' : ''}><span><strong>Đúng size</strong><em>Size trên tem đúng với size khách đặt</em></span></label>
                            <label class="tc-item"><input type="checkbox" class="tc" name="dusoluong" ${donSua.dusoluong ? 'checked' : ''}><span><strong>Đủ số lượng</strong><em>Đủ từng dòng sản phẩm trong đơn</em></span></label>
                            <label class="tc-item"><input type="checkbox" class="tc" name="ngoaiquantot" ${donSua.ngoaiquantot ? 'checked' : ''}><span><strong>Ngoại quan tốt</strong><em>Không bẩn, rách, bung chỉ, lỗi in/logo</em></span></label>
                            <label class="tc-item"><input type="checkbox" class="tc" name="temphukien" ${donSua.temphukien ? 'checked' : ''}><span><strong>Đủ tem nhãn / phụ kiện đi kèm</strong><em>Tem chính hãng, thẻ treo, quà tặng kèm</em></span></label>
                            <label class="tc-item"><input type="checkbox" class="tc" name="donggoitot" ${donSua.donggoitot ? 'checked' : ''}><span><strong>Đóng gói chắc chắn</strong><em>Túi/hộp nguyên vẹn, không móp méo</em></span></label>
                        </div>

                        <div id="ketquaDuKien" class="kq-du-kien dat"></div>

                        <div class="form-group full" id="khoiXuLy">
                            <label>Hướng xử lý (bắt buộc khi không đạt):</label>
                            <select name="huongxuly" id="huongxuly">
                                <option value="">-- Chọn hướng xử lý --</option>
                                <c:forEach var="h" items="${dsHuongXuLy}">
                                    <option value="${h}" ${donSua.huongxuly == h ? 'selected' : ''}>${h}</option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="form-group full">
                            <label>Ghi chú (ghi rõ lỗi gặp phải nếu không đạt):</label>
                            <textarea name="ghichu" id="ghichu" maxlength="500" placeholder="Tối đa 500 ký tự"><c:out value="${donSua.ghichu}"/></textarea>
                        </div>

                        <div class="btn-group">
                            <button type="submit" class="btn-action btn-them">Lưu phiếu kiểm tra</button>
                            <a href="${pageContext.request.contextPath}/quanlychatluongdaura" class="btn-action" style="text-decoration:none;color:#8a6a1c;border:1px solid rgba(201,162,75,0.6);">Hủy</a>
                        </div>
                    </form>
                    <p class="ghi-chu-nho">Kết quả do hệ thống tự tính: tích đủ cả 6 tiêu chí là Đạt, bỏ tích bất kỳ tiêu chí nào là Không đạt. Kiểm tra lại một đơn sẽ ghi đè phiếu cũ.</p>
                </c:if>

                <%-- ===== DANH SÁCH ĐƠN ===== --%>
                <h2 class="section-title"><i class="fa-solid fa-list-check"></i> Danh sách đơn hàng (${dsDon.size()})</h2>
                <div class="tab-loc">
                    <a href="${pageContext.request.contextPath}/quanlychatluongdaura" class="${empty locKetQua ? 'on' : ''}">Tất cả</a>
                    <a href="${pageContext.request.contextPath}/quanlychatluongdaura?loc=chua" class="${locKetQua == 'chua' ? 'on' : ''}">Chưa kiểm tra</a>
                    <a href="${pageContext.request.contextPath}/quanlychatluongdaura?loc=dat" class="${locKetQua == 'dat' ? 'on' : ''}">Đạt</a>
                    <a href="${pageContext.request.contextPath}/quanlychatluongdaura?loc=khongdat" class="${locKetQua == 'khongdat' ? 'on' : ''}">Không đạt</a>
                    <a href="${pageContext.request.contextPath}/quanlychatluongdaura?loc=chuaxuly" class="${locKetQua == 'chuaxuly' ? 'on' : ''}">Lỗi chưa xử lý</a>
                </div>
                <form class="tim-kiem" action="${pageContext.request.contextPath}/quanlychatluongdaura" method="GET">
                    <input type="hidden" name="loc" value="${locKetQua}">
                    <input type="text" name="keyword" maxlength="100" value="<c:out value='${keyword}'/>" placeholder="Tìm theo mã đơn, tên khách, số điện thoại...">
                    <button type="submit" class="btn-save" style="padding:10px 20px;">Tìm</button>
                </form>

                <div class="table-container">
                    <table>
                        <thead>
                            <tr><th>Mã đơn</th><th>Khách hàng</th><th>Ngày đặt</th><th>Sản phẩm</th><th>Tổng tiền</th><th>Tình trạng đơn</th><th>Kết quả</th><th>Lỗi / Xử lý</th><th>Người kiểm</th><th>Chức năng</th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="d" items="${dsDon}">
                                <c:url var="urlKiem" value="/quanlychatluongdaura">
                                    <c:param name="action" value="kiemtra"/>
                                    <c:param name="madonhang" value="${d.madonhang}"/>
                                    <c:param name="loc" value="${locKetQua}"/>
                                    <c:param name="keyword" value="${keyword}"/>
                                </c:url>
                                <tr class="${d.canXuLy ? 'hang-loi' : ''}">
                                    <td><strong>#${d.madonhang}</strong></td>
                                    <td style="text-align:left;"><c:out value="${d.hoten}"/><div class="sub"><c:out value="${d.sodienthoai}"/></div></td>
                                    <td><fmt:formatDate value="${d.ngaydat}" pattern="dd/MM/yyyy HH:mm"/></td>
                                    <td>${d.sodong} dòng<div class="sub">${d.tongsoluong} sản phẩm</div></td>
                                    <td><fmt:formatNumber value="${d.tongtien}" pattern="#,###"/>đ</td>
                                    <td>${d.tinhtrangdon}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${not d.daKiemTra}"><span class="badge-chua">Chưa kiểm tra</span></c:when>
                                            <c:when test="${d.dat}"><span class="badge-hoatdong">Đạt</span></c:when>
                                            <c:otherwise><span class="badge-khoa">Không đạt</span></c:otherwise>
                                        </c:choose>
                                        <c:if test="${d.solankiemtra > 1}"><div class="sub">Kiểm tra lần ${d.solankiemtra}</div></c:if>
                                    </td>
                                    <td style="text-align:left; font-size:12.5px;">
                                        <c:choose>
                                            <c:when test="${d.khongDat}">
                                                <c:forEach var="loi" items="${d.danhSachLoi}" varStatus="vs"><c:out value="${loi}"/><c:if test="${not vs.last}">, </c:if></c:forEach>
                                                <div class="sub">Hướng xử lý: <c:out value="${d.huongxuly}"/></div>
                                                <c:if test="${not empty d.ghichu}"><div class="sub"><i><c:out value="${d.ghichu}"/></i></div></c:if>
                                                <div style="margin-top:6px;">
                                                    <c:choose>
                                                        <c:when test="${d.canXuLy}"><span class="badge-cho">Chưa xử lý</span></c:when>
                                                        <c:otherwise><span class="badge-hoatdong">Đã xử lý</span></c:otherwise>
                                                    </c:choose>
                                                </div>
                                            </c:when>
                                            <c:when test="${d.dat}">
                                                <c:if test="${not empty d.ghichu}"><div class="sub"><i><c:out value="${d.ghichu}"/></i></div></c:if>
                                                <c:if test="${empty d.ghichu}">—</c:if>
                                            </c:when>
                                            <c:otherwise>—</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td style="font-size:12px;">
                                        <c:choose>
                                            <c:when test="${d.daKiemTra}"><c:out value="${d.nguoikiemtra}"/><div class="sub"><fmt:formatDate value="${d.ngaykiemtra}" pattern="dd/MM/yyyy HH:mm"/></div></c:when>
                                            <c:otherwise>—</c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="act-cell">
                                            <a class="btn-save" href="${urlKiem}">${d.daKiemTra ? 'Kiểm tra lại' : 'Kiểm tra'}</a>
                                            <c:if test="${d.canXuLy}">
                                                <form action="${pageContext.request.contextPath}/quanlychatluongdaura" method="POST">
                                                    <input type="hidden" name="action" value="daxuly">
                                                    <input type="hidden" name="makiemtra" value="${d.makiemtra}">
                                                    <input type="hidden" name="loc" value="${locKetQua}">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <button type="submit" class="btn-mokhoa" onclick="return confirm('Xác nhận đã xử lý xong lỗi của đơn #${d.madonhang}?')">Đã xử lý</button>
                                                </form>
                                            </c:if>
                                            <c:if test="${d.daKiemTra}">
                                                <form action="${pageContext.request.contextPath}/quanlychatluongdaura" method="POST">
                                                    <input type="hidden" name="action" value="xoa">
                                                    <input type="hidden" name="makiemtra" value="${d.makiemtra}">
                                                    <input type="hidden" name="loc" value="${locKetQua}">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <button type="submit" class="btn-khoa" onclick="return confirm('Xóa phiếu kiểm tra của đơn #${d.madonhang}? Đơn sẽ quay về trạng thái chưa kiểm tra.')">Xóa phiếu</button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty dsDon}">
                                <tr class="empty-row"><td colspan="10">Không có đơn hàng nào phù hợp.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
                <p class="ghi-chu-nho">Chỉ liệt kê đơn còn ít nhất 1 sản phẩm chưa hủy; hiển thị tối đa 500 đơn mới nhất. Số lượng và tổng tiền chỉ tính các dòng chưa hủy.</p>
            </c:if>
        </div>

        <script>
            (function () {
                var cbs = document.querySelectorAll('.tc');
                var form = document.getElementById('formKiemTra');
                if (!cbs.length) { return; }
                var kq = document.getElementById('ketquaDuKien');
                var khoi = document.getElementById('khoiXuLy');
                var sel = document.getElementById('huongxuly');
                var ghichu = document.getElementById('ghichu');
                function capNhat() {
                    var dat = true;
                    cbs.forEach(function (c) { if (!c.checked) { dat = false; } });
                    kq.className = 'kq-du-kien ' + (dat ? 'dat' : 'khongdat');
                    kq.innerHTML = dat
                        ? '<i class="fa-solid fa-circle-check"></i> Kết quả dự kiến: ĐẠT'
                        : '<i class="fa-solid fa-circle-xmark"></i> Kết quả dự kiến: KHÔNG ĐẠT — cần chọn hướng xử lý và ghi rõ lỗi';
                    khoi.style.display = dat ? 'none' : 'block';
                    sel.required = !dat;
                    ghichu.required = !dat;
                }
                cbs.forEach(function (c) { c.addEventListener('change', capNhat); });
                capNhat();
                if (form) { form.scrollIntoView({behavior: 'smooth', block: 'start'}); }
            })();
        </script>
    </body>
</html>
