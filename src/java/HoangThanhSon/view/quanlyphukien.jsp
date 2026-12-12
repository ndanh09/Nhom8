<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý phụ kiện</title>

        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <style>
            * {
                margin:0;
                padding:0;
                box-sizing:border-box;
                font-family:var(--font-body);
            }

            html {
                scroll-behavior:smooth;
            }

            body {
                background:#e7e2d2;
                color:#1c1b18;
                min-height:100vh;
                display:flex;
                flex-direction:column;
                position:relative;
                -webkit-font-smoothing:antialiased;
            }

            body::before { 
                content:""; 
                position:fixed; 
                top:0; 
                left:0; 
                width:100%; 
                height:100%; 
                background-image:#ffffff; 
                background-size:60px 60px; 
                z-index:0; 
                pointer-events:none; 
            }

            .header{
                height:70px;
                display:flex;
                justify-content:space-between;
                align-items:center;
                padding:0 35px;
                background:#141414;
                border-bottom:2px solid #c9a227;
                box-shadow:0 4px 25px rgba(0, 0, 0, 0.4);
                position:fixed;
                top:0;
                left:0;
                width:100%;
                z-index:1000;
            }

            .header-title{
                font-family:var(--font-head);
                font-size:22px;
                font-weight:700;
                color:#e6c65a;
                letter-spacing:2px;
                text-transform:uppercase;
                text-shadow:none;
            }

            .header-admin {
                display:flex;
                align-items:center;
                gap:8px;
                background:rgba(15, 15, 15, 0.85);
                padding:8px 18px;
                border-radius:0;
                color:#c9a227;
                font-size:13px;
                font-weight:600;
                text-transform:uppercase;
                border:1px solid rgba(201,162,39,0.4);
                box-shadow:inset 0 1px 3px rgba(0,0,0,0.5);
            }

            .header-admin i {
                color:#c9a227;
                font-size:15px;
            }

            .wrapper{
                display:flex;
                margin-top:70px;
                min-height:calc(100vh - 70px);
                position:relative;
                z-index:1;
            }

            .sidebar{
                width:275px;
                flex-shrink:0;
                background-color:#141414;
                position:fixed;
                top:70px;
                left:0;
                bottom:0;
                z-index:999;
                border-right:2px solid #c9a227;
                display:flex;
                flex-direction:column;
                align-items:center;
                box-shadow:5px 0 25px rgba(0,0,0,0.5);
                overflow-y:auto;
            }

            .sidebar::-webkit-scrollbar { width:5px; }
            .sidebar::-webkit-scrollbar-thumb { background:#141414; border-radius:0; }
            .sidebar::-webkit-scrollbar-thumb:hover { background:#c9a227; }

            .sidebar-logo{
                width:100%;
                display:flex;
                justify-content:center;
                align-items:center;
                padding:22px 15px;
                border-bottom:2px solid #c9a227;
                margin-bottom:15px;
                background:rgba(255,255,255,0.01);
            }

            .sidebar-logo img{
                max-width:130px;
                transition:transform 0.3s ease;
                filter:drop-shadow(0px 0px 10px rgba(201,162,39,0.4));
            }

            .sidebar-logo img:hover{
                transform:scale(1.05);
            }

            .sidebar ul{
                list-style:none;
                width:100%;
                padding:0 12px;
            }

            .sidebar ul li{
                margin-bottom:4px;
            }

            .sidebar ul li a{
                display:flex;
                align-items:center;
                gap:14px;
                padding:12px 16px;
                border-radius:0;
                color:#a3a3a3;
                text-decoration:none;
                transition:all 0.25s ease-in-out;
                font-size:13.5px;
                font-weight:500;
                white-space:nowrap;
            }

            .sidebar ul li a:hover{
                background:rgba(201,162,39,0.08);
                color:#e6c65a;
                transform:translateX(4px);
            }

            .sidebar ul li a:hover .icon {
                color:#c9a227;
                text-shadow:0 0 10px rgba(201,162,39,0.5);
            }

            .sidebar ul li.active a{
                background:linear-gradient(135deg, rgba(201,162,39,0.2), rgba(201,162,39,0.05));
                color:#ffffff;
                font-weight:600;
                border:1px solid rgba(201,162,39,0.5);
                box-shadow:0 4px 15px rgba(0,0,0,0.3);
            }

            .sidebar ul li.active a .icon {
                color:#c9a227;
                text-shadow:0 0 10px rgba(201,162,39,0.6);
            }

            .icon{
                width:20px;
                text-align:center;
                font-size:15px;
                color:#164a38;
                transition:color 0.25s ease;
                flex-shrink:0;
            }

            .main-content{
                flex:1;
                margin-left:275px;
                padding:40px 45px;
                width:calc(100% - 275px);
            }

            .container{
                display:flex;
                flex-direction:column;
                gap:35px;
            }

            .form-section,
            .list-section{
                background-color:#f2efe4;
                border-radius:0;
                padding:28px;
                border:2px solid #c9a227;
                box-shadow:0 8px 30px rgba(40,30,0,0.14);
            }

            h2{
                font-family:var(--font-head);
                font-size:32px;
                color:#1c1b18;
                letter-spacing:1px;
                text-transform:uppercase;
                margin-bottom:25px;
                background:none;
                -webkit-background-clip:text;
                -webkit-text-fill-color:#141414;
            }

            form{
                display:grid;
                grid-template-columns:repeat(2, minmax(280px, 1fr));
                gap:20px;
            }

            .form-group{
                display:flex;
                flex-direction:column;
                gap:6px;
            }

            .form-group label{
                color:#7d7a70;
                font-weight:600;
                font-size:12px;
                letter-spacing:0.5px;
                text-transform:uppercase;
            }

            .form-group input,
            .form-group select, .form-group textarea{
                height:44px;
                padding:0 15px;
                border-radius:0;
                border:1px solid rgba(201,162,39,0.4);
                background-color:#ebe6d6;
                color:#1c1b18;
                transition:all 0.3s ease;
                font-size:13.5px;
                font-family:var(--font-body);
            }

            .form-group input:focus,
            .form-group select:focus, .form-group textarea:focus{
                outline:none;
                border-color:#c9a227;
                box-shadow:0 0 0 3px rgba(201,162,39,0.15);
                background-color:#ebe6d6;
            }

            input[type=file]{
                padding:8px;
                height:auto;
                cursor:pointer;
            }

            #formImgPreview{
                width:90px;
                height:90px;
                margin-top:10px;
                object-fit:cover;
                border-radius:0;
                border:2px solid rgba(201,162,39,0.4);
            }

            .price-input{
                position:relative;
            }

            .price-input input{
                width:100%;
                padding-right:75px;
            }

            .price-input span{
                position:absolute;
                top:50%;
                right:18px;
                transform:translateY(-50%);
                color:#164a38;
                font-weight:700;
            }

            .btn-group,
            #sizeQtyContainer,
            .form-group.full-width{
                grid-column:1 / span 2;
            }

            .size-row-group{
                display:grid;
                grid-template-columns:repeat(2, 1fr);
                gap:16px;
                margin-top:10px;
            }

            .size-row{
                display:flex;
                align-items:center;
                gap:14px;
                padding:12px 16px;
                border-radius:0;
                background:#f2efe4;
                border:1px solid rgba(201,162,39,0.3);
                transition:all 0.3s ease;
            }

            .size-row:hover{
                border-color:#c9a227;
                transform:translateY(-2px);
                box-shadow:0 8px 16px rgba(40,30,0,0.14);
            }

            .size-check-item{
                display:flex !important;
                align-items:center;
                gap:8px;
                min-width:95px;
                color:#ececec;
                cursor:pointer;
                user-select:none;
                font-size:13px;
                font-weight:600;
            }

            .size-check-item input{
                width:18px;
                height:18px;
                accent-color:#c9a227;
                cursor:pointer;
            }

            .size-qty-input{
                flex:1;
                height:38px;
                border-radius:0;
                border:1px solid rgba(201,162,39,0.3);
                background:#ebe6d6;
                color:#1c1b18;
                padding:0 12px;
                font-size:13px;
            }

            .size-qty-input:focus{
                outline:none;
                border-color:#c9a227;
            }

            .btn-group{
                display:flex;
                gap:15px;
                border-top:1px solid rgba(201,162,39,0.3);
                padding-top:20px;
                margin-top:10px;
            }

            .btn-action{
                flex:1;
                border:none;
                border-radius:0;
                padding:12px 24px;
                font-size:12.5px;
                font-weight:700;
                cursor:pointer;
                transition:all 0.3s ease;
                text-transform:uppercase;
                letter-spacing:0.5px;
            }

            .btn-action:hover{
                transform:translateY(-2px);
                box-shadow:0 6px 20px rgba(201,162,39,0.3);
            }

            .btn-them{
                background:linear-gradient(135deg, #c9a227, #164a38);
                color:#000000;
            }

            .btn-them:hover{
                opacity:0.9;
            }

            .btn-sua{
                background:transparent;
                color:#164a38;
                border:1px solid #c9a227 !important;
            }

            .btn-sua:hover{
                background:rgba(201,162,39,0.1);
            }

            .btn-clear{
                background:#e4dfd0;
                color:#1c1b18;
                border:1px solid rgba(0,0,0,.10);
            }

            .btn-clear:hover{
                background:#282e3a;
            }

            .list-section{
                overflow:auto;
            }

            table{
                width:100%;
                border-collapse:collapse;
            }

            table th{
                position:sticky;
                top:0;
                z-index:5;
                background-color:#141414;
                color:#c9a227;
                padding:15px 18px;
                border-bottom:2px solid #c9a227;
                border-right:1px solid rgba(201,162,39,0.2);
                font-size:11.5px;
                letter-spacing:0.5px;
                text-transform:uppercase;
                white-space:nowrap;
            }

            table th:last-child { 
                border-right:none; 
            }

            table tr{
                transition:background-color 0.2s ease;
            }

            table tr:hover{
                background-color:rgba(201,162,39,0.03);
            }

            td{
                padding:15px 18px;
                border-bottom:1px solid rgba(201,162,39,0.2);
                border-right:1px solid rgba(201,162,39,0.15);
                text-align:center;
                vertical-align:middle;
                color:#1c1b18;
                font-size:13px;
                white-space:nowrap;
            }

            table td:last-child { 
                border-right:none; 
            }

            table tr:last-child td { 
                border-bottom:none; 
            }

            .product-img{
                width:58px;
                height:58px;
                object-fit:cover;
                border-radius:0;
                border:1px solid rgba(201,162,39,0.4);
                transition:transform 0.3s ease;
            }

            .product-img:hover{
                transform:scale(1.08);
            }

            .btn-table{
                border:none;
                border-radius:0;
                padding:7px 14px;
                font-size:11.5px;
                font-weight:700;
                cursor:pointer;
                transition:all 0.2s ease;
            }

            .btn-table:hover{
                transform:translateY(-2px);
            }

            .btn-table-edit{
                background:rgba(47, 141, 228, 0.15);
                color:#1f5fa8;
                border:1px solid rgba(47, 141, 228, 0.4);
            }

            .btn-table-edit:hover{
                background:#2f8de4;
                color:#1c1b18;
                box-shadow:0 0 10px rgba(47, 141, 228, 0.4);
            }

            .btn-table-del{
                background:rgba(239, 68, 68, 0.1);
                color:#b3261e;
                border:1px solid rgba(239, 68, 68, 0.4);
            }

            .btn-table-del:hover{
                background:#b3261e;
                color:#1c1b18;
                box-shadow:0 0 10px rgba(239, 68, 68, 0.4);
            }

            .btn-table-size {
                background:rgba(201,162,39,0.1);
                color:#164a38;
                border:1px solid rgba(201,162,39,0.4);
            }

            .btn-table-size:hover {
                background:#c9a227;
                color:#000;
                box-shadow:0 0 10px rgba(201,162,39,0.5);
            }

            .badge{
                display:inline-flex;
                align-items:center;
                justify-content:center;
                min-width:90px;
                padding:4px 10px;
                border-radius:0;
                font-size:11px;
                font-weight:700;
                text-transform:uppercase;
            }

            .badge-dangban{
                background:rgba(34, 197, 94, 0.1);
                color:#2f7d4a;
                border:1px solid rgba(34, 197, 94, 0.4);
            }

            .badge-hethang{
                background:rgba(243, 156, 18, 0.1);
                color:#f1b53c;
                border:1px solid rgba(243, 156, 18, 0.4);
            }

            .badge-ngungban{
                background:rgba(239, 68, 68, 0.1);
                color:#b3261e;
                border:1px solid rgba(239, 68, 68, 0.4);
            }

            ::-webkit-scrollbar{
                width:5px;
                height:5px;
            }

            ::-webkit-scrollbar-track{
                background:#141414;
            }

            ::-webkit-scrollbar-thumb{
                background:#141414;
                border-radius:0;
            }

            ::-webkit-scrollbar-thumb:hover{
                background:#c9a227;
            }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}
            .form-group textarea{height:auto; min-height:84px; padding:12px 15px; resize:vertical; font-family:inherit; font-size:13.5px;}
            .sp-tabs{display:flex; gap:8px; flex-wrap:wrap;}
            .sp-tabs a{padding:10px 22px; border-radius:0; border:1px solid rgba(201,162,39,0.5); color:#164a38; text-decoration:none; font-weight:700; font-size:13.5px; background:transparent;}
            .sp-tabs a.on{background:linear-gradient(135deg, #c9a227, #164a38); color:#000000; border-color:transparent;}
            .stats{display:grid; grid-template-columns:repeat(auto-fit, minmax(150px, 1fr)); gap:16px;}
            .stat-card{display:block; text-decoration:none; background-color:#f2efe4; border:2px solid #c9a227; border-radius:0;
                       padding:16px 18px; color:#1c1b18; box-shadow:0 8px 30px rgba(40,30,0,0.14); transition:transform 0.2s ease;}
            a.stat-card:hover{transform:translateY(-2px);}
            .stat-card.on{outline:3px solid rgba(201,162,39,0.55);}
            .stat-card .num{display:block; font-size:30px; font-weight:800; line-height:1.1;}
            .stat-card .lbl{display:block; margin-top:6px; font-size:11.5px; font-weight:700; letter-spacing:0.5px; text-transform:uppercase; color:#7d7a70;}
            .stat-card.good .num{color:#2f7d4f;}
            .stat-card.warn .num{color:#b26a00;}
            .stat-card.bad .num{color:#b3261e;}
            .toolbar{display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin-bottom:20px;}
            .toolbar input[type=text], .toolbar select{height:44px; padding:0 14px; border-radius:0; border:1px solid rgba(201,162,39,0.4);
                       background:#ffffff; color:#1c1b18; font-size:13.5px; outline:none;}
            .toolbar input[type=text]{flex:1; min-width:220px; max-width:380px;}
            .toolbar .btn-action{flex:none; height:44px; padding:0 22px; display:inline-flex; align-items:center; text-decoration:none;}
            .toolbar .loc-ngay{display:flex; align-items:center; gap:8px; color:#7d7a70; font-size:12px; font-weight:600; letter-spacing:0.5px; text-transform:uppercase;}
            .toolbar input[type=date]{height:44px; padding:0 12px; border-radius:0; border:1px solid rgba(201,162,39,0.4); background:#ffffff; color:#1c1b18; font-size:13.5px; outline:none;}
            /* Thanh đóng/mở form thêm phụ kiện */
            .form-toggle{display:flex; align-items:center; justify-content:space-between; gap:16px; cursor:pointer; user-select:none;}
            .form-toggle h2{margin:0;}
            .form-toggle-btn{display:inline-flex; align-items:center; gap:8px; padding:10px 18px; border:1px solid #c9a227; background:#fff; color:#164a38; font-weight:700; font-size:12.5px; letter-spacing:0.5px; text-transform:uppercase; white-space:nowrap;}
            .form-toggle:hover .form-toggle-btn, .form-toggle:focus-visible .form-toggle-btn{background:#164a38; color:#fff;}
            .form-toggle-btn i{transition:transform .2s;}
            .form-toggle.open .form-toggle-btn i{transform:rotate(180deg);}
            #formBody{margin-top:25px; padding-top:25px; border-top:1px solid rgba(201,162,39,0.4);}
            .table-wrap{overflow-x:auto;}
            .act-cell{display:flex; flex-wrap:wrap; justify-content:center; gap:6px;}
            .low-stock{color:#b26a00; font-weight:700;}
            .out-stock{color:#b3261e; font-weight:700;}
            .modal-bg{position:fixed; inset:0; background:rgba(0,0,0,0.45); display:none; align-items:center; justify-content:center; z-index:3000;}
            .modal-bg.show{display:flex;}
            .modal-box{background:#f2efe4; border:2px solid #c9a227; border-radius:0; padding:26px; width:min(420px, 92vw);
                       box-shadow:0 12px 40px rgba(0,0,0,0.35);}
            .modal-box h3{font-family:var(--font-head); font-size:26px; color:#1c1b18; margin-bottom:6px;}
            .modal-box p{font-size:13px; color:#7d7a70; margin-bottom:16px;}
            .modal-box .form-group{margin-bottom:14px;}
            .modal-box form{display:block;}
</style>
    </head>
    <body>
        <div class="header">
            <div class="header-title">Quản lý sản phẩm</div>
            <div class="header-admin">
                <i class="fa-solid fa-crown"></i>
                <span>Xin chào, Admin</span>
            </div>
        </div>

        <div class="wrapper">
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="phukien"/></jsp:include>
            <div class="main-content">
                <div class="container">

                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="phukien"/></jsp:include>

                    <c:if test="${not empty success || not empty error}">
                        <div style="padding:14px 20px; border-radius:0; font-size:14px; display:flex; align-items:center; gap:10px; ${not empty success ? 'background:rgba(46, 204, 113, 0.08); color:#2f7d4f; border:1px solid rgba(46, 204, 113, 0.35);' : 'background:rgba(239, 68, 68, 0.08); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.35);'}">
                            <i class="${not empty success ? 'fa-solid fa-circle-check' : 'fa-solid fa-circle-exclamation'}"></i>
                            <span><c:out value="${not empty success ? success : error}"/></span>
                        </div>
                        <c:remove var="success" scope="session"/>
                        <c:remove var="error" scope="session"/>
                    </c:if>

                    <%-- Thẻ thống kê: bấm vào để lọc nhanh danh sách bên dưới --%>
                    <div class="stats">
                        <a class="stat-card ${empty ftt && empty fq && empty floai ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlyphukien">
                            <span class="num">${thongke[0]}</span><span class="lbl">Tổng phụ kiện</span>
                        </a>
                        <div class="stat-card">
                            <span class="num"><fmt:formatNumber value="${thongke[1]}" pattern="#,###"/></span><span class="lbl">Tổng tồn kho</span>
                        </div>
                        <a class="stat-card good ${ftt == '1' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlyphukien?tt=1">
                            <span class="num">${thongke[2]}</span><span class="lbl">Còn hàng</span>
                        </a>
                        <a class="stat-card warn ${ftt == 'saphet' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlyphukien?tt=saphet">
                            <span class="num">${thongke[3]}</span><span class="lbl">Sắp hết (còn &le; ${nguongSapHet})</span>
                        </a>
                        <a class="stat-card bad ${ftt == '2' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlyphukien?tt=2">
                            <span class="num">${thongke[4]}</span><span class="lbl">Hết hàng</span>
                        </a>
                        <a class="stat-card ${ftt == '0' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlyphukien?tt=0">
                            <span class="num">${thongke[5]}</span><span class="lbl">Ngừng bán</span>
                        </a>
                    </div>

                    <div class="form-section" id="formSection">
                        <%-- THANH ĐÓNG/MỞ: bấm để mở form thêm phụ kiện khi cần, không dùng thì thu gọn --%>
                        <div class="form-toggle" id="formToggle" role="button" tabindex="0" aria-expanded="false" aria-controls="formBody">
                            <h2 id="formTitle">Thông tin phụ kiện</h2>
                            <span class="form-toggle-btn"><span id="formToggleText">Thêm phụ kiện mới</span> <i class="fa-solid fa-chevron-down"></i></span>
                        </div>
                        <div id="formBody" style="display:none;">
                        <form id="productForm" action="${pageContext.request.contextPath}/quanlyphukien" method="POST" enctype="multipart/form-data">
                            <input type="hidden" id="formAction" name="action" value="add">
                            <div class="form-group">
                                <label>Mã phụ kiện:</label>
                                <input type="text" id="masanpham" name="masanpham" maxlength="50" placeholder="Để trống để tự tạo (PK001, PK002...)">
                            </div>
                            <div class="form-group">
                                <label>Tên phụ kiện:</label>
                                <input type="text" id="tensanpham" name="tensanpham" maxlength="100" required>
                            </div>
                            <div class="form-group">
                                <label>Loại phụ kiện:</label>
                                <input type="text" id="loai" name="loai" maxlength="100" list="dsLoaiGoiY" placeholder="Chọn gợi ý hoặc tự nhập loại mới" required>
                                <datalist id="dsLoaiGoiY">
                                    <c:forEach var="l" items="${dsLoaiGoiY}"><option value="${fn:escapeXml(l)}"></option></c:forEach>
                                </datalist>
                            </div>
                            <div class="form-group">
                                <label>Thương hiệu:</label>
                                <input type="text" id="thuonghieu" name="thuonghieu" maxlength="100">
                            </div>
                            <div class="form-group">
                                <label>Hình ảnh:</label>
                                <input type="file" id="hinhanh" name="hinhanh" accept="image/*" onchange="previewImage(this)">
                                <img id="formImgPreview" style="display:none;" alt="">
                            </div>
                            <div class="form-group">
                                <label>Giá bán:</label>
                                <div class="price-input">
                                    <input type="text" id="giasanpham" name="giasanpham" required>
                                    <span>đ</span>
                                </div>
                            </div>
                            <div class="form-group">
                                <label id="slLabel">Số lượng ban đầu:</label>
                                <input type="number" id="soluongsanpham" name="soluongsanpham" min="0" max="1000000" value="0">
                                <div id="slNote" style="display:none; color:#7d7a70; font-size:12px;">
                                    Muốn đổi số lượng, dùng nút "Nhập thêm" ở bảng bên dưới để tồn kho và sổ kho luôn khớp nhau.
                                </div>
                            </div>
                            <div class="form-group">
                                <label>Ngày mở bán:</label>
                                <input type="date" id="ngayban" name="ngayban" required>
                            </div>
                            <div class="form-group" style="grid-column:1 / span 2;">
                                <label>Trạng thái:</label>
                                <select id="trangthai" name="trangthai">
                                    <option value="1">Đang bán (tự chuyển "Hết hàng" khi tồn kho bằng 0)</option>
                                    <option value="0">Ngừng bán</option>
                                </select>
                            </div>
                            <div class="form-group" style="grid-column:1 / span 2;">
                                <label>Mô tả:</label>
                                <textarea id="mota" name="mota" maxlength="1000" placeholder="Chất liệu, kích thước, công dụng..."></textarea>
                            </div>
                            <div class="btn-group">
                                <button type="submit" id="btnSubmit" class="btn-action btn-them">Thêm phụ kiện mới</button>
                                <button type="button" class="btn-action btn-clear" onclick="resetForm()">Làm mới</button>
                            </div>
                        </form>
                        </div>
                    </div>

                    <div class="list-section">
                        <h2>Danh sách phụ kiện</h2>

                        <form class="toolbar" method="GET" action="${pageContext.request.contextPath}/quanlyphukien" style="display:flex;">
                            <input type="text" name="q" value="${fn:escapeXml(fq)}" placeholder="Tìm theo mã, tên hoặc thương hiệu...">
                            <select name="loai">
                                <option value="">Tất cả loại</option>
                                <c:forEach var="l" items="${dsLoaiDangCo}">
                                    <option value="${fn:escapeXml(l)}" ${floai == l ? 'selected' : ''}><c:out value="${l}"/></option>
                                </c:forEach>
                            </select>
                            <select name="tt">
                                <option value="">Mọi trạng thái</option>
                                <option value="1" ${ftt == '1' ? 'selected' : ''}>Còn hàng</option>
                                <option value="saphet" ${ftt == 'saphet' ? 'selected' : ''}>Sắp hết hàng</option>
                                <option value="2" ${ftt == '2' ? 'selected' : ''}>Hết hàng</option>
                                <option value="0" ${ftt == '0' ? 'selected' : ''}>Ngừng bán</option>
                            </select>
                            <label class="loc-ngay">Ngày bán từ <input type="date" name="tu" id="locTuNgay" value="${fn:escapeXml(param.tu)}" onchange="locNgayBan()"></label>
                            <label class="loc-ngay">đến <input type="date" name="den" id="locDenNgay" value="${fn:escapeXml(param.den)}" onchange="locNgayBan()"></label>
                            <button type="button" class="btn-action btn-clear" onclick="xoaLocNgay()">Xóa lọc ngày</button>
                            <button type="submit" class="btn-action btn-them">Lọc</button>
                            <a class="btn-action btn-clear" href="${pageContext.request.contextPath}/quanlyphukien">Xóa lọc</a>
                        </form>
                        <div style="margin:-8px 0 14px; font-size:13px; color:#7d7a70;">
                            <span id="locKetQua"></span>
                            <span id="locNgayLoi" style="display:none; color:#b3261e; margin-left:10px;">&ldquo;Ngày bán từ&rdquo; phải trước hoặc bằng &ldquo;đến&rdquo;.</span>
                        </div>

                        <div class="table-wrap">
                            <table id="bangPhuKien">
                                <thead>
                                    <tr><th>Mã</th><th>Ảnh</th><th>Tên</th><th>Loại</th><th>Thương hiệu</th><th>Giá</th><th>Tồn kho</th><th>Đã bán</th><th>Ngày bán</th><th>Trạng thái</th><th>Hành động</th></tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="p" items="${dsphukien}">
                                        <tr>
                                            <td><c:out value="${p.masanpham}"/></td>
                                            <td><img src="${pageContext.request.contextPath}/image/${not empty p.hinhanh ? p.hinhanh : 'default.png'}" class="product-img" alt=""></td>
                                            <td><c:out value="${p.tensanpham}"/></td>
                                            <td><c:out value="${p.loai}"/></td>
                                            <td><c:out value="${p.thuonghieu}"/></td>
                                            <td><span class="format-price">${p.giasanpham}</span>đ</td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${p.soluongsanpham <= 0}"><span class="out-stock">${p.soluongsanpham}</span></c:when>
                                                    <c:when test="${p.soluongsanpham <= nguongSapHet}"><span class="low-stock">${p.soluongsanpham}</span></c:when>
                                                    <c:otherwise>${p.soluongsanpham}</c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>${p.daban}</td>
                                            <td class="format-date" data-date="${p.ngayban}"></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${p.trangthai == '0'}"><span class="badge badge-ngungban">Ngừng bán</span></c:when>
                                                    <c:when test="${p.soluongsanpham <= 0}"><span class="badge badge-hethang">Hết hàng</span></c:when>
                                                    <c:when test="${p.soluongsanpham <= nguongSapHet}"><span class="badge badge-hethang">Sắp hết</span></c:when>
                                                    <c:otherwise><span class="badge badge-dangban">Còn hàng</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="act-cell">
                                                    <button type="button" class="btn-table btn-table-edit" onclick="fillToForm(this)"
                                                            data-ma="${fn:escapeXml(p.masanpham)}" data-ten="${fn:escapeXml(p.tensanpham)}"
                                                            data-loai="${fn:escapeXml(p.loai)}" data-hang="${fn:escapeXml(p.thuonghieu)}"
                                                            data-gia="${p.giasanpham}" data-ngay="${fn:escapeXml(p.ngayban)}"
                                                            data-tt="${p.trangthai}" data-sl="${p.soluongsanpham}"
                                                            data-anh="${fn:escapeXml(p.hinhanh)}" data-mota="${fn:escapeXml(p.mota)}">Sửa</button>
                                                    <button type="button" class="btn-table btn-table-size" onclick="moNhapThem(this)"
                                                            data-ma="${fn:escapeXml(p.masanpham)}" data-ten="${fn:escapeXml(p.tensanpham)}">
                                                        <i class="fa-solid fa-plus"></i> Nhập thêm
                                                    </button>
                                                    <c:choose>
                                                        <c:when test="${p.trangthai == '0'}">
                                                            <button type="button" class="btn-table btn-table-size" onclick="doiTrangThai('${fn:escapeXml(p.masanpham)}', false)">Mở bán</button>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <button type="button" class="btn-table btn-table-size" onclick="doiTrangThai('${fn:escapeXml(p.masanpham)}', true)">Ngừng bán</button>
                                                        </c:otherwise>
                                                    </c:choose>
                                                    <button type="button" class="btn-table btn-table-del" onclick="xoaPhuKien(this)"
                                                            data-ma="${fn:escapeXml(p.masanpham)}" data-ten="${fn:escapeXml(p.tensanpham)}">Xóa</button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty dsphukien}">
                                        <tr><td colspan="11" style="padding:30px; color:#7d7a70;">Không có phụ kiện nào phù hợp.</td></tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>

                        <form id="deleteForm" action="${pageContext.request.contextPath}/quanlyphukien" method="POST" style="display:none;">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="masanpham" id="deleteMa">
                        </form>
                        <form id="statusForm" action="${pageContext.request.contextPath}/quanlyphukien" method="POST" style="display:none;">
                            <input type="hidden" name="action" value="status">
                            <input type="hidden" name="masanpham" id="statusMa">
                            <input type="hidden" name="ngungban" id="statusNgung">
                        </form>
                    </div>
                </div>
            </div>
        </div>

        <%-- Hộp thoại nhập thêm hàng --%>
        <div class="modal-bg" id="restockModal">
            <div class="modal-box">
                <h3>Nhập thêm hàng</h3>
                <p id="restockTen"></p>
                <form action="${pageContext.request.contextPath}/quanlyphukien" method="POST">
                    <input type="hidden" name="action" value="restock">
                    <input type="hidden" name="masanpham" id="restockMa">
                    <div class="form-group">
                        <label>Số lượng nhập thêm:</label>
                        <input type="number" name="soluong" id="restockSl" min="1" max="1000000" required>
                    </div>
                    <div class="form-group">
                        <label>Nhà cung cấp (tuỳ chọn):</label>
                        <input type="text" name="nhacungcap" maxlength="100">
                    </div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them">Xác nhận</button>
                        <button type="button" class="btn-action btn-clear" onclick="dongNhapThem()">Hủy</button>
                    </div>
                </form>
            </div>
        </div>

        <script>
            var ctx = "${pageContext.request.contextPath}";

            // ===== Thanh đóng/mở form thêm phụ kiện =====
            var formToggle = document.getElementById('formToggle');
            var formBody = document.getElementById('formBody');
            function moForm(mo) {
                formBody.style.display = mo ? '' : 'none';
                formToggle.classList.toggle('open', mo);
                formToggle.setAttribute('aria-expanded', mo ? 'true' : 'false');
                document.getElementById('formToggleText').textContent = mo ? 'Đóng' : 'Thêm phụ kiện mới';
            }
            formToggle.addEventListener('click', function () {
                moForm(formBody.style.display === 'none');
            });
            formToggle.addEventListener('keydown', function (e) {
                if (e.key === 'Enter' || e.key === ' ') {
                    e.preventDefault();
                    moForm(formBody.style.display === 'none');
                }
            });
            moForm(false);   // mặc định thu gọn

            // ===== Lọc danh sách theo khoảng NGÀY BÁN (cột "Ngày bán", dữ liệu yyyy-MM-dd) =====
            // Chạy ngay khi chọn ngày; ô ngày nằm trong form lọc nên bấm "Lọc" vẫn giữ lại khoảng ngày sau khi tải lại trang.
            function locNgayBan() {
                var tu = document.getElementById('locTuNgay').value;
                var den = document.getElementById('locDenNgay').value;
                var loi = document.getElementById('locNgayLoi');
                var locNgay = !!(tu || den);
                if (tu && den && tu > den) {
                    loi.style.display = '';
                    locNgay = false;   // khoảng ngày sai: báo lỗi, tạm không lọc theo ngày
                } else {
                    loi.style.display = 'none';
                }
                var rows = document.querySelectorAll('#bangPhuKien tbody tr');
                var hien = 0, tong = 0;
                rows.forEach(function (row) {
                    var o = row.children[8];
                    if (!o || !o.hasAttribute('data-date')) {
                        return;   // dòng "Không có phụ kiện nào phù hợp"
                    }
                    tong++;
                    var d = (o.getAttribute('data-date') || '').substring(0, 10);
                    var ok = true;
                    if (locNgay) {
                        ok = /^\d{4}-\d{2}-\d{2}$/.test(d) && (!tu || d >= tu) && (!den || d <= den);
                    }
                    row.style.display = ok ? '' : 'none';
                    if (ok) {
                        hien++;
                    }
                });
                document.getElementById('locKetQua').textContent = 'Hiển thị ' + hien + ' / ' + tong + ' phụ kiện';
            }
            function xoaLocNgay() {
                document.getElementById('locTuNgay').value = '';
                document.getElementById('locDenNgay').value = '';
                locNgayBan();
            }

            function dinhDangTien(n) {
                return Number(n).toLocaleString("vi-VN");
            }

            function fillToForm(btn) {
                var d = btn.dataset;
                moForm(true);   // bấm "Sửa" thì tự mở form
                document.getElementById('formAction').value = "update";
                var ma = document.getElementById('masanpham');
                ma.value = d.ma;
                ma.readOnly = true;
                document.getElementById('tensanpham').value = d.ten || "";
                document.getElementById('loai').value = d.loai || "";
                document.getElementById('thuonghieu').value = d.hang || "";
                document.getElementById('giasanpham').value = dinhDangTien(d.gia);
                document.getElementById('ngayban').value = d.ngay || "";
                document.getElementById('trangthai').value = d.tt === "0" ? "0" : "1";
                document.getElementById('mota').value = d.mota || "";
                var sl = document.getElementById('soluongsanpham');
                sl.value = d.sl;
                sl.disabled = true;
                document.getElementById('slLabel').innerText = "Số lượng hiện có:";
                document.getElementById('slNote').style.display = "block";
                document.getElementById('hinhanh').value = "";
                var img = document.getElementById('formImgPreview');
                img.src = ctx + "/image/" + (d.anh || "default.png");
                img.style.display = "block";
                document.getElementById('formTitle').innerText = "Sửa phụ kiện " + d.ma;
                var submitBtn = document.getElementById('btnSubmit');
                submitBtn.innerText = "Cập nhật phụ kiện";
                submitBtn.className = "btn-action btn-sua";
                document.getElementById('formSection').scrollIntoView({behavior: 'smooth'});
            }

            function resetForm() {
                document.getElementById('productForm').reset();
                document.getElementById('formAction').value = "add";
                var ma = document.getElementById('masanpham');
                ma.readOnly = false;
                var sl = document.getElementById('soluongsanpham');
                sl.disabled = false;
                sl.value = 0;
                document.getElementById('slLabel').innerText = "Số lượng ban đầu:";
                document.getElementById('slNote').style.display = "none";
                document.getElementById('formImgPreview').style.display = "none";
                document.getElementById('formTitle').innerText = "Thông tin phụ kiện";
                var submitBtn = document.getElementById('btnSubmit');
                submitBtn.innerText = "Thêm phụ kiện mới";
                submitBtn.className = "btn-action btn-them";
            }

            function previewImage(input) {
                if (input.files && input.files[0]) {
                    var reader = new FileReader();
                    reader.onload = function (e) {
                        var preview = document.getElementById('formImgPreview');
                        preview.src = e.target.result;
                        preview.style.display = "block";
                    };
                    reader.readAsDataURL(input.files[0]);
                }
            }

            function moNhapThem(btn) {
                document.getElementById('restockMa').value = btn.dataset.ma;
                document.getElementById('restockTen').innerText = btn.dataset.ma + " - " + btn.dataset.ten;
                document.getElementById('restockSl').value = "";
                document.getElementById('restockModal').classList.add('show');
                document.getElementById('restockSl').focus();
            }

            function dongNhapThem() {
                document.getElementById('restockModal').classList.remove('show');
            }

            document.getElementById('restockModal').addEventListener('click', function (e) {
                if (e.target === this) {
                    dongNhapThem();
                }
            });

            function xoaPhuKien(btn) {
                if (!confirm("Xóa phụ kiện \"" + btn.dataset.ten + "\" (" + btn.dataset.ma + ")?\n"
                        + "Phụ kiện đã có trong đơn hàng sẽ không xóa được, hãy dùng \"Ngừng bán\".")) {
                    return;
                }
                document.getElementById('deleteMa').value = btn.dataset.ma;
                document.getElementById('deleteForm').submit();
            }

            function doiTrangThai(ma, ngung) {
                if (ngung && !confirm("Ngừng bán phụ kiện " + ma + "? Khách sẽ không thêm được vào giỏ hàng.")) {
                    return;
                }
                document.getElementById('statusMa').value = ma;
                document.getElementById('statusNgung').value = ngung ? "1" : "0";
                document.getElementById('statusForm').submit();
            }

            var giaInput = document.getElementById("giasanpham");
            giaInput.addEventListener("input", function () {
                var value = this.value.replace(/\D/g, "");
                this.value = value === "" ? "" : Number(value).toLocaleString("vi-VN");
            });

            document.getElementById("productForm").addEventListener("submit", function () {
                giaInput.value = giaInput.value.replace(/\./g, "");
            });

            document.addEventListener("DOMContentLoaded", function () {
                locNgayBan();
                document.querySelectorAll('.format-date').forEach(function (el) {
                    var rawDate = el.getAttribute('data-date');
                    if (rawDate && rawDate.indexOf('-') >= 0) {
                        var parts = rawDate.split('-');
                        if (parts.length === 3) {
                            el.innerText = parts[2] + '/' + parts[1] + '/' + parts[0];
                        }
                    } else {
                        el.innerText = "Chưa cập nhật";
                    }
                });
                document.querySelectorAll('.format-price').forEach(function (el) {
                    var price = el.innerText;
                    if (price && !isNaN(price)) {
                        el.innerText = Number(price).toLocaleString('vi-VN');
                    }
                });
                var ng = document.getElementById('ngayban');
                if (ng && !ng.value) {
                    ng.value = new Date().toISOString().slice(0, 10);
                }
            });
        </script>
    </body>
</html>
