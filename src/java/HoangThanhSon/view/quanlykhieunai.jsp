<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'CSKH' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý khiếu nại đơn hàng</title>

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
                background:#0d0d0e;
                border-bottom:2px solid #c9a24b;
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
                color:#ead594;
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
                border-radius:20px;
                color:#c9a24b;
                font-size:13px;
                font-weight:600;
                text-transform:uppercase;
                border:1px solid rgba(201,162,75,0.4);
                box-shadow:inset 0 1px 3px rgba(0,0,0,0.5);
            }

            .header-admin i {
                color:#c9a24b;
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
                background-color:#0d0d0e;
                position:fixed;
                top:70px;
                left:0;
                bottom:0;
                z-index:999;
                border-right:2px solid #c9a24b;
                display:flex;
                flex-direction:column;
                align-items:center;
                box-shadow:5px 0 25px rgba(0,0,0,0.5);
                overflow-y:auto;
            }

            .sidebar::-webkit-scrollbar { width:5px; }
            .sidebar::-webkit-scrollbar-thumb { background:#0d0d0e; border-radius:10px; }
            .sidebar::-webkit-scrollbar-thumb:hover { background:#c9a24b; }

            .sidebar-logo{
                width:100%;
                display:flex;
                justify-content:center;
                align-items:center;
                padding:22px 15px;
                border-bottom:2px solid #c9a24b;
                margin-bottom:15px;
                background:rgba(255,255,255,0.01);
            }

            .sidebar-logo img{
                max-width:130px;
                transition:transform 0.3s ease;
                filter:drop-shadow(0px 0px 10px rgba(201,162,75,0.4));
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
                border-radius:10px;
                color:#a3a3a3;
                text-decoration:none;
                transition:all 0.25s ease-in-out;
                font-size:13.5px;
                font-weight:500;
                white-space:nowrap;
            }

            .sidebar ul li a:hover{
                background:rgba(201,162,75,0.08);
                color:#ead594;
                transform:translateX(4px);
            }

            .sidebar ul li a:hover .icon {
                color:#c9a24b;
                text-shadow:0 0 10px rgba(201,162,75,0.5);
            }

            .sidebar ul li.active a{
                background:linear-gradient(135deg, rgba(201,162,75,0.2), rgba(201,162,75,0.05));
                color:#ffffff;
                font-weight:600;
                border:1px solid rgba(201,162,75,0.5);
                box-shadow:0 4px 15px rgba(0,0,0,0.3);
            }

            .sidebar ul li.active a .icon {
                color:#c9a24b;
                text-shadow:0 0 10px rgba(201,162,75,0.6);
            }

            .icon{
                width:20px;
                text-align:center;
                font-size:15px;
                color:#8a6a1c;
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
                border-radius:12px;
                padding:28px;
                border:2px solid #c9a24b;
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
                -webkit-text-fill-color:#0d0d0e;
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
                border-radius:8px;
                border:1px solid rgba(201,162,75,0.4);
                background-color:#ebe6d6;
                color:#1c1b18;
                transition:all 0.3s ease;
                font-size:13.5px;
                font-family:var(--font-body);
            }

            .form-group input:focus,
            .form-group select:focus, .form-group textarea:focus{
                outline:none;
                border-color:#c9a24b;
                box-shadow:0 0 0 3px rgba(201,162,75,0.15);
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
                border-radius:8px;
                border:2px solid rgba(201,162,75,0.4);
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
                color:#8a6a1c;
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
                border-radius:8px;
                background:#f2efe4;
                border:1px solid rgba(201,162,75,0.3);
                transition:all 0.3s ease;
            }

            .size-row:hover{
                border-color:#c9a24b;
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
                accent-color:#c9a24b;
                cursor:pointer;
            }

            .size-qty-input{
                flex:1;
                height:38px;
                border-radius:6px;
                border:1px solid rgba(201,162,75,0.3);
                background:#ebe6d6;
                color:#1c1b18;
                padding:0 12px;
                font-size:13px;
            }

            .size-qty-input:focus{
                outline:none;
                border-color:#c9a24b;
            }

            .btn-group{
                display:flex;
                gap:15px;
                border-top:1px solid rgba(201,162,75,0.3);
                padding-top:20px;
                margin-top:10px;
            }

            .btn-action{
                flex:1;
                border:none;
                border-radius:8px;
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
                box-shadow:0 6px 20px rgba(201,162,75,0.3);
            }

            .btn-them{
                background:linear-gradient(135deg, #c9a24b, #8a6a1c);
                color:#000000;
            }

            .btn-them:hover{
                opacity:0.9;
            }

            .btn-sua{
                background:transparent;
                color:#8a6a1c;
                border:1px solid #c9a24b !important;
            }

            .btn-sua:hover{
                background:rgba(201,162,75,0.1);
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
                background-color:#0d0d0e;
                color:#c9a24b;
                padding:15px 18px;
                border-bottom:2px solid #c9a24b;
                border-right:1px solid rgba(201,162,75,0.2);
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
                background-color:rgba(201,162,75,0.03);
            }

            td{
                padding:15px 18px;
                border-bottom:1px solid rgba(201,162,75,0.2);
                border-right:1px solid rgba(201,162,75,0.15);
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
                border-radius:8px;
                border:1px solid rgba(201,162,75,0.4);
                transition:transform 0.3s ease;
            }

            .product-img:hover{
                transform:scale(1.08);
            }

            .btn-table{
                border:none;
                border-radius:6px;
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
                background:rgba(201,162,75,0.1);
                color:#8a6a1c;
                border:1px solid rgba(201,162,75,0.4);
            }

            .btn-table-size:hover {
                background:#c9a24b;
                color:#000;
                box-shadow:0 0 10px rgba(201,162,75,0.5);
            }

            .badge{
                display:inline-flex;
                align-items:center;
                justify-content:center;
                min-width:90px;
                padding:4px 10px;
                border-radius:20px;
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
                background:#0d0d0e;
            }

            ::-webkit-scrollbar-thumb{
                background:#0d0d0e;
                border-radius:10px;
            }

            ::-webkit-scrollbar-thumb:hover{
                background:#c9a24b;
            }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}
            .form-group textarea{height:auto; min-height:84px; padding:12px 15px; resize:vertical; font-family:inherit; font-size:13.5px;}
            .sp-tabs{display:flex; gap:8px; flex-wrap:wrap;}
            .sp-tabs a{padding:10px 22px; border-radius:8px; border:1px solid rgba(201,162,75,0.5); color:#8a6a1c; text-decoration:none; font-weight:700; font-size:13.5px; background:transparent;}
            .sp-tabs a.on{background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; border-color:transparent;}
            .stats{display:grid; grid-template-columns:repeat(auto-fit, minmax(160px, 1fr)); gap:16px;}
            .stat-card{display:block; text-decoration:none; background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px;
                       padding:16px 18px; color:#1c1b18; box-shadow:0 8px 30px rgba(40,30,0,0.14); transition:transform 0.2s ease;}
            a.stat-card:hover{transform:translateY(-2px);}
            .stat-card.on{outline:3px solid rgba(201,162,75,0.55);}
            .stat-card .num{display:block; font-size:30px; font-weight:800; line-height:1.1;}
            .stat-card .lbl{display:block; margin-top:6px; font-size:11.5px; font-weight:700; letter-spacing:0.5px; text-transform:uppercase; color:#7d7a70;}
            .stat-card.good .num{color:#2f7d4f;}
            .stat-card.warn .num{color:#b26a00;}
            .stat-card.bad .num{color:#b3261e;}
            .stat-card.info .num{color:#1d4ed8;}
            .toolbar{display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin-bottom:20px;}
            .toolbar input[type=text], .toolbar input[type=date], .toolbar select{height:44px; padding:0 14px; border-radius:8px;
                       border:1px solid rgba(201,162,75,0.4); background:#ffffff; color:#1c1b18; font-size:13.5px; outline:none;}
            .toolbar input[type=text]{flex:1; min-width:200px; max-width:300px;}
            .toolbar .btn-action{flex:none; height:44px; padding:0 22px; display:inline-flex; align-items:center; text-decoration:none;}
            .toolbar .lb{font-size:12px; color:#7d7a70; font-weight:700;}
            .table-wrap{overflow-x:auto;}
            .act-cell{display:flex; flex-wrap:wrap; justify-content:center; gap:6px;}
            td.wrap{white-space:normal; max-width:300px; text-align:left; line-height:1.5; word-break:break-word;}
            td.wrap small{display:block; color:#7d7a70;}
            .badge-dang{background:rgba(59,130,246,0.12); color:#1d4ed8; border:1px solid rgba(59,130,246,0.35);}
            .badge-huy{background:rgba(239,68,68,0.12); color:#b3261e; border:1px solid rgba(239,68,68,0.35);}
            .modal-bg{position:fixed; inset:0; background:rgba(0,0,0,0.45); display:none; align-items:center; justify-content:center; z-index:3000;}
            .modal-bg.show{display:flex;}
            .modal-box{background:#f2efe4; border:2px solid #c9a24b; border-radius:12px; padding:26px; width:min(860px, 95vw);
                       max-height:92vh; overflow:auto; box-shadow:0 12px 40px rgba(0,0,0,0.35);}
            .modal-box h3{font-family:var(--font-head); font-size:26px; color:#1c1b18; margin-bottom:8px;}
            .modal-box .meta{font-size:13px; color:#4a473e; margin-bottom:12px; line-height:1.7;}
            .modal-box .kn-block{background:#ffffff; border:1px solid rgba(201,162,75,0.4); border-radius:8px; padding:12px 14px; margin-bottom:14px; font-size:13.5px; line-height:1.6; white-space:pre-wrap; word-break:break-word;}
            .modal-box .kn-block b{display:block; margin-bottom:4px; color:#8a6a1c;}
            .modal-box .kn-img{max-width:180px; max-height:140px; border-radius:6px; border:1px solid rgba(201,162,75,0.5); margin-top:8px; display:block;}
            .modal-box form{display:block; margin-top:14px;}
            .modal-box .form-group{margin-bottom:12px;}
            .modal-box .btn-group{margin-top:12px;}
            .modal-box .tip{font-size:12.5px; color:#7d7a70; margin-top:10px; line-height:1.6;}
            .modal-box tr.focus td{font-weight:800; background:rgba(201,162,75,0.18);}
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
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="khieunai"/></jsp:include>
            <div class="main-content">
                <div class="container">

                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="khieunai"/></jsp:include>

                    <c:if test="${not empty success || not empty error}">
                        <div style="padding:14px 20px; border-radius:8px; font-size:14px; display:flex; align-items:center; gap:10px; ${not empty success ? 'background:rgba(46, 204, 113, 0.08); color:#2f7d4f; border:1px solid rgba(46, 204, 113, 0.35);' : 'background:rgba(239, 68, 68, 0.08); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.35);'}">
                            <i class="${not empty success ? 'fa-solid fa-circle-check' : 'fa-solid fa-circle-exclamation'}"></i>
                            <span><c:out value="${not empty success ? success : error}"/></span>
                        </div>
                        <c:remove var="success" scope="session"/>
                        <c:remove var="error" scope="session"/>
                    </c:if>

                    <%-- Thẻ thống kê: bấm vào để lọc nhanh --%>
                    <div class="stats">
                        <a class="stat-card ${empty ftt && empty fq && empty floai && empty ftu && empty fden ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlykhieunai">
                            <span class="num">${thongke[0]}</span><span class="lbl">Tổng khiếu nại</span>
                        </a>
                        <a class="stat-card warn ${ftt == 'cho' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlykhieunai?tt=cho">
                            <span class="num">${thongke[1]}</span><span class="lbl">Chờ xử lý</span>
                        </a>
                        <a class="stat-card info ${ftt == 'dang' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlykhieunai?tt=dang">
                            <span class="num">${thongke[2]}</span><span class="lbl">Đang xử lý</span>
                        </a>
                        <a class="stat-card good ${ftt == 'xong' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlykhieunai?tt=xong">
                            <span class="num">${thongke[3]}</span><span class="lbl">Đã giải quyết</span>
                        </a>
                        <a class="stat-card bad ${ftt == 'tuchoi' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlykhieunai?tt=tuchoi">
                            <span class="num">${thongke[4]}</span><span class="lbl">Từ chối</span>
                        </a>
                    </div>

                    <div class="list-section">
                        <h2>Khiếu nại đơn hàng</h2>

                        <form class="toolbar" method="GET" action="${pageContext.request.contextPath}/quanlykhieunai" style="display:flex;">
                            <input type="text" name="q" value="${fn:escapeXml(fq)}" placeholder="Mã KN, mã đơn (ORD-12), email, tên, SĐT, sản phẩm, nội dung...">
                            <select name="loai">
                                <option value="">Mọi loại</option>
                                <c:forEach var="l" items="${dsLoai}">
                                    <option value="${fn:escapeXml(l)}" ${floai == l ? 'selected' : ''}><c:out value="${l}"/></option>
                                </c:forEach>
                            </select>
                            <select name="tt">
                                <option value="">Mọi trạng thái</option>
                                <option value="cho" ${ftt == 'cho' ? 'selected' : ''}>Chờ xử lý</option>
                                <option value="dang" ${ftt == 'dang' ? 'selected' : ''}>Đang xử lý</option>
                                <option value="xong" ${ftt == 'xong' ? 'selected' : ''}>Đã giải quyết</option>
                                <option value="tuchoi" ${ftt == 'tuchoi' ? 'selected' : ''}>Từ chối</option>
                            </select>
                            <span class="lb">Từ</span><input type="date" name="tu" value="${fn:escapeXml(ftu)}">
                            <span class="lb">đến</span><input type="date" name="den" value="${fn:escapeXml(fden)}">
                            <button type="submit" class="btn-action btn-them">Lọc</button>
                            <a class="btn-action btn-clear" href="${pageContext.request.contextPath}/quanlykhieunai">Xóa lọc</a>
                        </form>

                        <div class="table-wrap">
                            <table>
                                <thead>
                                    <tr><th>Mã KN</th><th>Đơn hàng</th><th>Khách hàng</th><th>Loại / Sản phẩm</th><th>Nội dung</th><th>Ngày gửi</th><th>Trạng thái</th><th>Hành động</th></tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="k" items="${dsKhieuNai}">
                                        <tr>
                                            <td><b>${k.maHienThi}</b></td>
                                            <td>#ORD-${k.madonhang}</td>
                                            <td class="wrap"><c:out value="${empty k.hoten ? k.makhachhang : k.hoten}"/><small><c:out value="${k.makhachhang}"/></small><c:if test="${not empty k.sodienthoai}"><small><c:out value="${k.sodienthoai}"/></small></c:if></td>
                                            <td class="wrap"><c:out value="${k.loai}"/><c:if test="${not empty k.tensanpham}"><small><c:out value="${k.tensanpham}"/></small></c:if></td>
                                            <td class="wrap"><c:out value="${fn:length(k.noidung) > 90 ? fn:substring(k.noidung, 0, 90) : k.noidung}"/>${fn:length(k.noidung) > 90 ? '...' : ''}<c:if test="${not empty k.hinhanh}"><small>(có ảnh đính kèm)</small></c:if></td>
                                            <td class="fmt-datetime" data-v="${k.ngaytao}"></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${k.trangthai == 'Chờ xử lý'}"><span class="badge badge-hethang">Chờ xử lý</span></c:when>
                                                    <c:when test="${k.trangthai == 'Đang xử lý'}"><span class="badge badge-dang">Đang xử lý</span></c:when>
                                                    <c:when test="${k.trangthai == 'Đã giải quyết'}"><span class="badge badge-dangban">Đã giải quyết</span></c:when>
                                                    <c:otherwise><span class="badge badge-huy">Từ chối</span></c:otherwise>
                                                </c:choose>
                                            </td>
                                            <td>
                                                <div class="act-cell">
                                                    <button type="button" class="btn-table ${k.dangMo ? 'btn-table-edit' : 'btn-table-size'}" onclick="moXuLy(this)" data-id="${k.makhieunai}">${k.dangMo ? 'Xử lý' : 'Xem'}</button>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty dsKhieuNai}">
                                        <tr><td colspan="8" style="padding:30px; color:#7d7a70;">Chưa có khiếu nại nào phù hợp.</td></tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <%-- Cửa sổ xem chi tiết và xử lý 1 khiếu nại --%>
        <div class="modal-bg" id="xuLyModal">
            <div class="modal-box">
                <h3 id="xlTieuDe">Khiếu nại</h3>
                <div class="meta" id="xlMeta"></div>
                <div class="kn-block"><b>Nội dung khách khiếu nại</b><span id="xlNoiDung"></span><span id="xlAnhBox"></span></div>

                <div class="table-wrap">
                    <table>
                        <thead><tr><th>Mã SP</th><th>Sản phẩm</th><th>Size</th><th>SL</th><th>Giá</th><th>Tình trạng dòng</th></tr></thead>
                        <tbody id="xlDong"></tbody>
                    </table>
                </div>

                <form id="xlForm" method="POST" action="${pageContext.request.contextPath}/quanlykhieunai">
                    <input type="hidden" name="action" value="capnhat">
                    <input type="hidden" name="id" id="xlId">
                    <div class="form-group">
                        <label>Trạng thái xử lý:</label>
                        <select name="trangthai" id="xlTT">
                            <option value="Đang xử lý">Đang xử lý (đã tiếp nhận, đang liên hệ / kiểm tra)</option>
                            <option value="Đã giải quyết">Đã giải quyết</option>
                            <option value="Từ chối">Từ chối (không đủ cơ sở / ngoài chính sách)</option>
                        </select>
                    </div>
                    <div class="form-group" id="xlHuongBox" style="display:none;">
                        <label>Hướng xử lý:</label>
                        <select name="huongxuly" id="xlHuong">
                            <option value="">-- Chọn hướng xử lý --</option>
                            <c:forEach var="h" items="${dsHuong}"><option value="${fn:escapeXml(h)}"><c:out value="${h}"/></option></c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Phản hồi cho khách <span id="xlPhanHoiGhiChu" style="font-weight:normal; color:#7d7a70;"></span>:</label>
                        <textarea name="phanhoi" id="xlPhanHoi" maxlength="1000" placeholder="Nội dung này hiện cho khách ở trang Khiếu nại đơn hàng của họ."></textarea>
                    </div>
                    <div class="btn-group">
                        <button type="submit" class="btn-action btn-them">Lưu xử lý</button>
                        <button type="button" class="btn-action btn-clear" onclick="dongXuLy()">Đóng</button>
                    </div>
                    <div class="tip">Khiếu nại chỉ ghi nhận hướng xử lý. Nếu cần hoàn tiền, đổi hàng hoặc hoàn kho thật, hãy xử lý đơn ở mục "Cập nhật trạng thái đơn hàng".</div>
                </form>

                <div id="xlDaDong" style="display:none;">
                    <div class="kn-block"><b>Kết quả xử lý</b><span id="xlKetQua"></span></div>
                    <div class="btn-group"><button type="button" class="btn-action btn-clear" onclick="dongXuLy()">Đóng</button></div>
                </div>
            </div>
        </div>

        <script>
            var ctx = "${pageContext.request.contextPath}";
            var TT_DONG = {0: 'Chờ xác nhận', 5: 'Đã xác nhận', 1: 'Đang giao', 2: 'Đã nhận', 3: 'Hủy / hoàn trả', 4: 'Đã giao, chờ khách xác nhận'};

            function dinhDang(n) { return Number(n).toLocaleString('vi-VN'); }
            function dinhDangNgay(v) {
                // yyyy-MM-dd HH:mm -> dd/MM/yyyy HH:mm
                if (!v) { return '-'; }
                var p = v.split(' ');
                var d = p[0].split('-');
                return d.length === 3 ? d[2] + '/' + d[1] + '/' + d[0] + (p[1] ? ' ' + p[1] : '') : v;
            }
            function el(id) { return document.getElementById(id); }

            function capNhatHienThiForm() {
                var tt = el('xlTT').value;
                el('xlHuongBox').style.display = tt === 'Đã giải quyết' ? 'block' : 'none';
                el('xlPhanHoiGhiChu').textContent = tt === 'Đang xử lý' ? '(không bắt buộc)' : '(bắt buộc, ít nhất 5 ký tự)';
            }
            el('xlTT').addEventListener('change', capNhatHienThiForm);

            function moXuLy(btn) {
                var id = btn.getAttribute('data-id');
                fetch(ctx + '/quanlykhieunai?action=chitiet&id=' + encodeURIComponent(id), {credentials: 'same-origin'})
                    .then(function (r) { if (!r.ok) { throw new Error('http ' + r.status); } return r.json(); })
                    .then(function (d) { hienChiTiet(d); })
                    .catch(function () { alert('Không tải được chi tiết khiếu nại. Vui lòng thử lại.'); });
            }

            function hienChiTiet(d) {
                var k = d.kn, don = d.don || {};
                el('xlTieuDe').textContent = 'Khiếu nại ' + k.ma + ' - Đơn #ORD-' + k.madon;
                el('xlMeta').textContent =
                    'Khách: ' + (don.hoten || k.khach) + ' (' + k.khach + ')' + (don.sdt ? ' | SĐT: ' + don.sdt : '') +
                    ' | Địa chỉ: ' + (don.diachi || '-') +
                    ' | Ngày đặt: ' + dinhDangNgay(don.ngaydat) + ' | Thanh toán: ' + (don.thanhtoan || '-') +
                    ' | Tổng đơn: ' + (don.tong ? dinhDang(don.tong) + 'đ' : '-') + (don.magiamgia ? ' (mã giảm giá ' + don.magiamgia + ')' : '') +
                    ' | Loại khiếu nại: ' + k.loai + (k.tensp ? ' | Sản phẩm: ' + k.tensp : ' | Cả đơn hàng') +
                    ' | Gửi lúc: ' + dinhDangNgay(k.ngaytao);
                el('xlNoiDung').textContent = k.noidung;

                var box = el('xlAnhBox');
                box.innerHTML = '';
                if (k.anh) {
                    var a = document.createElement('a');
                    a.href = ctx + '/image/' + encodeURIComponent(k.anh);
                    a.target = '_blank';
                    a.rel = 'noopener';
                    var img = document.createElement('img');
                    img.className = 'kn-img';
                    img.src = a.href;
                    img.alt = 'Ảnh minh chứng';
                    a.appendChild(img);
                    box.appendChild(a);
                }

                var body = el('xlDong');
                body.innerHTML = '';
                (d.dong || []).forEach(function (c) {
                    var tr = document.createElement('tr');
                    if (k.sp && c.ma === k.sp) { tr.className = 'focus'; }
                    [c.ma, c.ten, c.size || '-', c.sl, dinhDang(c.gia) + 'đ', TT_DONG[c.tinhtrang] || c.tinhtrang].forEach(function (v, i) {
                        var td = document.createElement('td');
                        td.textContent = v;
                        if (i === 1 && c.coin) {   // IN ÁO THEO YÊU CẦU: hiện bản thiết kế in của dòng này
                            var tienDo = ['Chờ in', 'Đang in', 'Đã in xong'][c.tiendo] || '';
                            var inTxt = document.createElement('div');
                            inTxt.style.cssText = 'margin-top:4px;font-size:12px;color:#8a6a1c;font-weight:normal';
                            inTxt.textContent = '\u270E In theo yêu cầu: ' + [c.tenin && ('Tên ' + c.tenin), c.soin && ('Số ' + c.soin),
                                c.kieu && ('Kiểu ' + c.kieu), c.font && ('Font ' + c.font), c.mau && ('Màu ' + c.mau), tienDo].filter(Boolean).join(' \u00B7 ');
                            td.appendChild(inTxt);
                        }
                        tr.appendChild(td);
                    });
                    body.appendChild(tr);
                });

                el('xlId').value = k.id;
                if (k.dangmo) {
                    el('xlForm').style.display = 'block';
                    el('xlDaDong').style.display = 'none';
                    el('xlTT').value = 'Đang xử lý';
                    el('xlHuong').value = '';
                    el('xlPhanHoi').value = k.phanhoi || '';
                    capNhatHienThiForm();
                } else {
                    el('xlForm').style.display = 'none';
                    el('xlDaDong').style.display = 'block';
                    el('xlKetQua').textContent =
                        k.tt + (k.huong ? ' - Hướng xử lý: ' + k.huong : '') +
                        (k.phanhoi ? '\nPhản hồi cho khách: ' + k.phanhoi : '') +
                        '\nXử lý bởi: ' + (k.nguoixuly || '-') + ' lúc ' + dinhDangNgay(k.ngayxuly);
                }
                el('xuLyModal').classList.add('show');
            }

            function dongXuLy() { el('xuLyModal').classList.remove('show'); }
            el('xuLyModal').addEventListener('click', function (e) { if (e.target === this) { dongXuLy(); } });

            el('xlForm').addEventListener('submit', function (e) {
                var tt = el('xlTT').value;
                var ph = el('xlPhanHoi').value.trim();
                if (tt === 'Đã giải quyết' && el('xlHuong').value === '') {
                    alert('Vui lòng chọn hướng xử lý khi đánh dấu "Đã giải quyết".');
                    e.preventDefault();
                    return;
                }
                if (tt !== 'Đang xử lý' && ph.length < 5) {
                    alert('Vui lòng nhập phản hồi cho khách (ít nhất 5 ký tự) khi kết thúc khiếu nại.');
                    e.preventDefault();
                    return;
                }
                if (tt !== 'Đang xử lý' && !confirm('Kết thúc khiếu nại với trạng thái "' + tt + '"? Sau đó sẽ không sửa được nữa.')) {
                    e.preventDefault();
                }
            });

            document.addEventListener('DOMContentLoaded', function () {
                document.querySelectorAll('.fmt-datetime').forEach(function (td) {
                    td.textContent = dinhDangNgay(td.getAttribute('data-v'));
                });
            });
        </script>
    </body>
</html>
