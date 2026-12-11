<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:if test="${sessionScope.vaiTro != 'ADMIN' && sessionScope.vaiTro != 'QUANLY'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<c:if test="${empty requestScope.nhapHangDaTai}"><c:redirect url="/quanlynhaphang"/></c:if>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý nhập hàng</title>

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
            .stats{display:grid; grid-template-columns:repeat(auto-fit, minmax(150px, 1fr)); gap:16px;}
            .stat-card{display:block; text-decoration:none; background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px;
                       padding:16px 18px; color:#1c1b18; box-shadow:0 8px 30px rgba(40,30,0,0.14); transition:transform 0.2s ease;}
            a.stat-card:hover{transform:translateY(-2px);}
            .stat-card.on{outline:3px solid rgba(201,162,75,0.55);}
            .stat-card .num{display:block; font-size:30px; font-weight:800; line-height:1.1;}
            .stat-card .lbl{display:block; margin-top:6px; font-size:11.5px; font-weight:700; letter-spacing:0.5px; text-transform:uppercase; color:#7d7a70;}
            .stat-card.good .num{color:#2f7d4f;}
            .stat-card.warn .num{color:#b26a00;}
            .stat-card.bad .num{color:#b3261e;}
            .toolbar{display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin-bottom:20px;}
            .toolbar input[type=text], .toolbar select{height:44px; padding:0 14px; border-radius:8px; border:1px solid rgba(201,162,75,0.4);
                       background:#ffffff; color:#1c1b18; font-size:13.5px; outline:none;}
            .toolbar input[type=text]{flex:1; min-width:220px; max-width:380px;}
            .toolbar .btn-action{flex:none; height:44px; padding:0 22px; display:inline-flex; align-items:center; text-decoration:none;}
            .table-wrap{overflow-x:auto;}
            .act-cell{display:flex; flex-wrap:wrap; justify-content:center; gap:6px;}
            .low-stock{color:#b26a00; font-weight:700;}
            .out-stock{color:#b3261e; font-weight:700;}
            .modal-bg{position:fixed; inset:0; background:rgba(0,0,0,0.45); display:none; align-items:center; justify-content:center; z-index:3000;}
            .modal-bg.show{display:flex;}
            .modal-box{background:#f2efe4; border:2px solid #c9a24b; border-radius:12px; padding:26px; width:min(420px, 92vw);
                       box-shadow:0 12px 40px rgba(0,0,0,0.35);}
            .modal-box h3{font-family:var(--font-head); font-size:26px; color:#1c1b18; margin-bottom:6px;}
            .modal-box p{font-size:13px; color:#7d7a70; margin-bottom:16px;}
            .modal-box .form-group{margin-bottom:14px;}
            .modal-box form{display:block;}

            /* ===== Quản lý nhập hàng ===== */
            form.toolbar{display:flex;}
            .toolbar input[type=date]{height:44px; padding:0 12px; border-radius:8px; border:1px solid rgba(201,162,75,0.4);
                       background:#ffffff; color:#1c1b18; font-size:13.5px; outline:none;}
            .nh-full{grid-column:1 / span 2;}
            .nh-note{font-size:12.5px; color:#7d7a70; line-height:1.6; margin-top:-10px;}
            .nh-error{padding:14px 20px; border-radius:8px; font-size:14px; display:flex; align-items:center; gap:10px;
                       background:rgba(239, 68, 68, 0.08); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.35); margin-bottom:20px;}
            .nh-lines-wrap{overflow-x:auto; border:1px solid rgba(201,162,75,0.3); border-radius:10px; background:#f7f4ea;}
            .nh-lines{min-width:1060px;}
            .nh-lines th{padding:12px;}
            .nh-lines td{white-space:normal; padding:10px 12px; vertical-align:top; text-align:left;}
            .nh-lines select, .nh-lines textarea, .nh-lines input{width:100%; border-radius:8px; border:1px solid rgba(201,162,75,0.4);
                       background:#ebe6d6; color:#1c1b18; font-size:13px; font-family:var(--font-body); padding:9px 10px; outline:none;}
            .nh-lines select, .nh-lines input{height:40px;}
            .nh-lines textarea{min-height:66px; resize:vertical; line-height:1.45;}
            .nh-lines select:focus, .nh-lines textarea:focus, .nh-lines input:focus{border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15);}
            .nh-lines .c-stt{width:44px; text-align:center; font-weight:700; color:#8a6a1c; padding-top:20px;}
            .nh-lines .c-sp{width:23%;}
            .nh-lines .c-size{width:22%;}
            .nh-lines .c-mota{width:22%;}
            .nh-lines .c-sl{width:7%; text-align:center; font-weight:700; padding-top:20px;}
            .nh-lines .c-gia{width:13%;}
            .nh-lines .c-tt{width:11%; text-align:right; font-weight:700; padding-top:20px;}
            .nh-lines .c-sp input + input{margin-top:6px;}
            .nh-sizes{display:grid; grid-template-columns:repeat(2,1fr); gap:6px;}
            .nh-sz{display:flex; align-items:center; gap:6px; border:1px solid rgba(201,162,39,0.3); padding:4px 6px; background:#fff;}
            .nh-sz label{display:flex; align-items:center; gap:4px; font-size:12.5px; font-weight:700; white-space:nowrap; cursor:pointer;}
            .nh-sz input[type=checkbox]{width:auto; height:auto;}
            .nh-sz input[type=text]{height:30px; min-width:0; padding:0 6px;}
            .nh-sz input[type=text]:disabled{background:#eee;}
            .nh-lines .c-xoa{width:48px; text-align:center;}
            .nh-lines .btn-table{margin-top:4px;}
            .nh-lines tr.nh-sai td{background:rgba(239, 68, 68, 0.06);}
            .nh-lines tr.nh-sai select, .nh-lines tr.nh-sai textarea, .nh-lines tr.nh-sai input{border-color:#b3261e;}
            .nh-ton{margin-top:6px; font-size:11.5px; line-height:1.35; color:#6b6757;}
            .nh-ton b{color:#1c1b18;}
            .nh-ton .nh-len{color:#2f7a3d; font-weight:700;}
            .nh-nhanh{display:flex; flex-wrap:wrap; gap:10px; align-items:center; margin-top:12px; font-size:13px; color:#5b584e;}
            .nh-nhanh input{width:120px; height:36px; border-radius:8px; border:1px solid rgba(201,162,75,0.4); background:#ebe6d6;
                            color:#1c1b18; padding:0 10px; font-size:13px; outline:none;}
            .nh-nhanh button{height:36px; padding:0 16px; border-radius:8px; border:1px solid rgba(201,162,75,0.6); background:transparent;
                             color:#8a6a1c; font-weight:700; font-size:12px; cursor:pointer;}
            .nh-nhanh button:hover{background:rgba(201,162,75,0.15);}
            .nh-npp-khac{margin-top:8px; display:none;}
            .nh-lines tr.nh-lo td{border-top:2px solid rgba(201,162,75,0.35);}
            .nh-total{display:flex; flex-wrap:wrap; gap:22px; align-items:center; justify-content:flex-end; margin-top:12px;
                       font-size:13.5px; color:#5b584e;}
            .nh-total b{color:#1c1b18; font-size:16px;}
            .nh-form-btns{grid-column:1 / span 2; display:flex; flex-wrap:wrap; gap:15px; border-top:1px solid rgba(201,162,75,0.3); padding-top:20px;}
            .nh-form-btns .btn-action{flex:none; min-width:170px;}
            .nh-form-btns .btn-action[disabled]{opacity:0.55; cursor:not-allowed; transform:none; box-shadow:none;}
            td.left{text-align:left;}
            tr.pn-huy td{color:#8f8b7d;}
            tr.pn-detail > td{background:#f7f4ea; white-space:normal; text-align:left; padding:16px 22px;}
            .pn-ct-meta{font-size:12.5px; color:#5b584e; margin-bottom:12px; line-height:1.8;}
            .pn-ct-meta b{color:#1c1b18;}
            .pn-ct-table th{position:static; padding:10px 12px;}
            .pn-ct-table td{white-space:normal; text-align:left; font-size:12.5px; padding:10px 12px; vertical-align:top;}
            .pn-ct-table td.num, .pn-ct-table th.num{text-align:right; white-space:nowrap;}
            .pn-ct-table td.mota{min-width:260px; line-height:1.5;}
            .size-tag{display:inline-block; min-width:38px; padding:3px 10px; border-radius:6px; background:linear-gradient(135deg, #c9a24b, #8a6a1c);
                       color:#000; font-weight:800; font-size:12px; text-align:center;}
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
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="nhaphang"/></jsp:include>
            <div class="main-content">
                <div class="container">

                    <%-- Nhập hàng nằm trong luồng Quản lý sản phẩm: chuyển qua lại giữa Áo đấu / Phụ kiện / Nhập hàng / Khiếu nại đơn hàng --%>
                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="nhaphang"/></jsp:include>

                    <c:if test="${not empty success || not empty error}">
                        <div style="padding:14px 20px; border-radius:8px; font-size:14px; display:flex; align-items:center; gap:10px; ${not empty success ? 'background:rgba(46, 204, 113, 0.08); color:#2f7d4f; border:1px solid rgba(46, 204, 113, 0.35);' : 'background:rgba(239, 68, 68, 0.08); color:#b3261e; border:1px solid rgba(239, 68, 68, 0.35);'}">
                            <i class="${not empty success ? 'fa-solid fa-circle-check' : 'fa-solid fa-circle-exclamation'}"></i>
                            <span><c:out value="${not empty success ? success : error}"/></span>
                        </div>
                        <c:remove var="success" scope="session"/>
                        <c:remove var="error" scope="session"/>
                    </c:if>

                    <%-- Thẻ thống kê (phiếu đã hủy không tính vào các số còn lại) --%>
                    <div class="stats">
                        <a class="stat-card ${empty ftt && empty fq && empty ftu && empty fden ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlynhaphang">
                            <span class="num">${thongke[0]}</span><span class="lbl">Phiếu nhập</span>
                        </a>
                        <div class="stat-card good">
                            <span class="num"><fmt:formatNumber value="${thongke[1]}" pattern="#,###"/></span><span class="lbl">Tổng số lượng đã nhập</span>
                        </div>
                        <div class="stat-card">
                            <span class="num"><fmt:formatNumber value="${thongke[2]}" pattern="#,###"/></span><span class="lbl">Tổng giá trị nhập (đ)</span>
                        </div>
                        <div class="stat-card warn">
                            <span class="num">${thongke[3]}</span><span class="lbl">Phiếu nhập tháng này</span>
                        </div>
                        <a class="stat-card bad ${ftt == 'huy' ? 'on' : ''}" href="${pageContext.request.contextPath}/quanlynhaphang?tt=huy">
                            <span class="num">${thongke[4]}</span><span class="lbl">Phiếu đã hủy</span>
                        </a>
                    </div>

                    <div class="form-section" id="formSection">
                        <h2>Lập phiếu nhập hàng</h2>
                        <c:if test="${not empty loiForm}">
                            <div class="nh-error"><i class="fa-solid fa-circle-exclamation"></i><span><c:out value="${loiForm}"/></span></div>
                        </c:if>
                        <div class="nh-error" id="nhLoiJs" style="display:none;"><i class="fa-solid fa-circle-exclamation"></i><span id="nhLoiJsText"></span></div>

                        <form id="nhapForm" action="${pageContext.request.contextPath}/quanlynhaphang" method="POST" autocomplete="off">
                            <input type="hidden" name="action" value="create">
                            <div class="form-group">
                                <label for="nppChon">Nhà phân phối / nhà cung cấp:</label>
                                <%-- Chọn đúng nhà phân phối (Quản lý sản phẩm > Nhà phân phối) để phiếu nhập và dòng kho tự liên kết về hãng đó. --%>
                                <select id="nppChon">
                                    <option value="">-- Chọn nhà phân phối --</option>
                                    <c:forEach var="n" items="${dsNhaPhanPhoi}"><option value="<c:out value='${n}'/>"><c:out value="${n}"/></option></c:forEach>
                                    <option value="__khac">Nhà cung cấp khác (nhập tay)...</option>
                                </select>
                                <input type="text" id="nhacungcap" name="nhacungcap" list="dsNhaCungCap" maxlength="100" class="nh-npp-khac" placeholder="Tên xưởng / nhà cung cấp khác">
                                <datalist id="dsNhaCungCap">
                                    <c:forEach var="n" items="${dsNhaCungCap}"><option value="<c:out value='${n}'/>"></option></c:forEach>
                                </datalist>
                            </div>
                            <div class="form-group">
                                <label for="ngaynhap">Ngày nhập:</label>
                                <input type="date" id="ngaynhap" name="ngaynhap" value="${homnay}" max="${homnay}" required>
                            </div>
                            <div class="form-group full-width">
                                <label for="ghichu">Ghi chú (không bắt buộc):</label>
                                <textarea id="ghichu" name="ghichu" maxlength="500" placeholder="Số hóa đơn nhà cung cấp, điều kiện giao nhận..."></textarea>
                            </div>

                            <div class="nh-full">
                                <div class="nh-lines-wrap">
                                    <table class="nh-lines">
                                        <thead>
                                            <tr>
                                                <th>#</th><th>Mã &amp; tên sản phẩm</th><th>Tích chọn size &amp; nhập số lượng</th><th>Mô tả (ghi trên phiếu)</th>
                                                <th>Tổng SL</th><th>Giá nhập (đ)</th><th>Thành tiền</th><th></th>
                                            </tr>
                                        </thead>
                                        <tbody id="dongNhap"></tbody>
                                    </table>
                                </div>
                                <div class="nh-total">
                                    <span>Số dòng: <b id="tongDong">0</b></span>
                                    <span>Tổng số lượng: <b id="tongSl">0</b></span>
                                    <span>Tổng tiền: <b id="tongTien">0 đ</b></span>
                                </div>
                            </div>
                            <div class="nh-full nh-note">
                                Mỗi dòng là <b>1 sản phẩm</b>: gõ mã, tên, <b>tích chọn các size</b> muốn nhập rồi nhập số lượng cho từng size; mô tả và giá nhập dùng chung cho các size đã tích.
                                Mã + size chưa có ở Quản lý sản phẩm thì phiếu chỉ <b>ghi nhận</b>; sau đó vào Quản lý sản phẩm chọn mã từ phiếu để thêm lên
                                (chỉ thêm được các size có trên phiếu, số lượng không vượt phiếu). Mã + size đã có ở Quản lý sản phẩm thì phần nhập vượt số "chưa có phiếu" được <b>cộng vào tồn</b>.
                            </div>
                            <div class="nh-form-btns">
                                <button type="button" class="btn-action btn-sua" id="btnThemDong"><i class="fa-solid fa-plus"></i> Thêm dòng</button>
                                <button type="submit" class="btn-action btn-them" id="btnLapPhieu"><i class="fa-solid fa-file-circle-check"></i> Lập phiếu nhập</button>
                                <button type="button" class="btn-action btn-clear" id="btnLamMoi">Làm mới</button>
                            </div>
                        </form>
                    </div>

                    <div class="list-section">
                        <h2>Danh sách phiếu nhập</h2>
                        <form class="toolbar" method="get" action="${pageContext.request.contextPath}/quanlynhaphang">
                            <input type="text" name="q" value="<c:out value='${fq}'/>" placeholder="Tìm mã phiếu, nhà cung cấp, mã / tên / mô tả sản phẩm...">
                            <select name="tt">
                                <option value="">Tất cả trạng thái</option>
                                <option value="ht" ${ftt == 'ht' ? 'selected' : ''}>Hoàn tất</option>
                                <option value="huy" ${ftt == 'huy' ? 'selected' : ''}>Đã hủy</option>
                            </select>
                            <input type="date" name="tu" value="${ftu}" title="Nhập từ ngày">
                            <input type="date" name="den" value="${fden}" title="Nhập đến ngày">
                            <button type="submit" class="btn-action btn-them">Lọc</button>
                            <a class="btn-action btn-clear" href="${pageContext.request.contextPath}/quanlynhaphang">Xóa lọc</a>
                        </form>

                        <div class="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Mã phiếu</th><th>Ngày nhập</th><th>Nhà cung cấp</th><th>Số dòng</th><th>Tổng SL</th>
                                        <th>Tổng tiền</th><th>Người lập</th><th>Trạng thái</th><th>Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="p" items="${dsphieunhap}">
                                        <tr class="${p.hoanTat ? '' : 'pn-huy'}">
                                            <td><b>PN<fmt:formatNumber value="${p.maphieunhap}" pattern="0000" groupingUsed="false"/></b></td>
                                            <td><c:out value="${p.ngaynhap}"/></td>
                                            <td class="left"><c:out value="${p.nhacungcap}"/></td>
                                            <td>${fn:length(p.chitiet)}</td>
                                            <td><fmt:formatNumber value="${p.tongsoluong}" pattern="#,###"/></td>
                                            <td><fmt:formatNumber value="${p.tongtien}" pattern="#,###"/> đ</td>
                                            <td class="left"><c:out value="${p.nguoinhap}"/></td>
                                            <td><span class="badge ${p.hoanTat ? 'badge-dangban' : 'badge-ngungban'}"><c:out value="${p.trangthai}"/></span></td>
                                            <td>
                                                <div class="act-cell">
                                                    <button type="button" class="btn-table btn-table-size" onclick="togglePhieu(${p.maphieunhap}, this)">Chi tiết</button>
                                                    <c:if test="${p.hoanTat}">
                                                        <button type="button" class="btn-table btn-table-del" onclick="moHuy(${p.maphieunhap})">Hủy phiếu</button>
                                                    </c:if>
                                                </div>
                                            </td>
                                        </tr>
                                        <tr class="pn-detail" id="pn-ct-${p.maphieunhap}" style="display:none;">
                                            <td colspan="9">
                                                <div class="pn-ct-meta">
                                                    <div><b>Lập lúc:</b> <c:out value="${p.ngaytao}"/> &nbsp;|&nbsp; <b>Ngày nhập:</b> <c:out value="${p.ngaynhap}"/></div>
                                                    <c:if test="${not empty p.ghichu}"><div><b>Ghi chú:</b> <c:out value="${p.ghichu}"/></div></c:if>
                                                    <c:if test="${not p.hoanTat}">
                                                        <div style="color:#b3261e;"><b>Đã hủy lúc:</b> <c:out value="${p.ngayhuy}"/> &nbsp;|&nbsp; <b>Lý do:</b> <c:out value="${p.lydohuy}"/></div>
                                                    </c:if>
                                                </div>
                                                <table class="pn-ct-table">
                                                    <thead>
                                                        <tr>
                                                            <th>Mã sản phẩm</th><th>Tên sản phẩm</th><th>Size</th><th>Mô tả</th>
                                                            <th class="num">Số lượng</th><th class="num">Giá nhập</th><th class="num">Thành tiền</th>
                                                        </tr>
                                                    </thead>
                                                    <tbody>
                                                        <c:forEach var="d" items="${p.chitiet}">
                                                            <tr>
                                                                <td><c:out value="${d.masanpham}"/></td>
                                                                <td><c:out value="${d.tensanpham}"/></td>
                                                                <td><span class="size-tag"><c:out value="${d.kichco}"/></span></td>
                                                                <td class="mota"><c:out value="${d.mota}"/></td>
                                                                <td class="num"><fmt:formatNumber value="${d.soluong}" pattern="#,###"/></td>
                                                                <td class="num"><fmt:formatNumber value="${d.gianhap}" pattern="#,###"/> đ</td>
                                                                <td class="num"><fmt:formatNumber value="${d.thanhtien}" pattern="#,###"/> đ</td>
                                                            </tr>
                                                        </c:forEach>
                                                    </tbody>
                                                </table>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty dsphieunhap}">
                                        <tr><td colspan="9" style="padding:28px; color:#7d7a70;">Chưa có phiếu nhập nào${not empty fq || not empty ftt || not empty ftu || not empty fden ? ' khớp bộ lọc' : ''}.</td></tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                        <c:if test="${fn:length(dsphieunhap) >= toiDaPhieu}">
                            <p class="nh-note" style="margin-top:14px;">Đang hiện ${toiDaPhieu} phiếu mới nhất; dùng ô tìm kiếm hoặc lọc theo ngày để xem các phiếu cũ hơn.</p>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>

        <%-- Hộp xác nhận hủy phiếu --%>
        <div class="modal-bg" id="huyModal">
            <div class="modal-box">
                <h3>Hủy phiếu nhập</h3>
                <p id="huyMoTa"></p>
                <form id="huyForm" action="${pageContext.request.contextPath}/quanlynhaphang" method="POST">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="maphieunhap" id="huyMa" value="">
                    <div class="form-group">
                        <label for="huyLyDo">Lý do hủy (không bắt buộc):</label>
                        <textarea id="huyLyDo" name="lydo" maxlength="255"></textarea>
                    </div>
                    <div class="btn-group">
                        <button type="button" class="btn-action btn-clear" onclick="dongHuy()">Không hủy</button>
                        <button type="submit" class="btn-action btn-them" id="btnXacNhanHuy">Xác nhận hủy</button>
                    </div>
                </form>
            </div>
        </div>

        <%-- Dữ liệu cho form lập phiếu. JSON do servlet tự escape (<, >, & thành \uXXXX) nên nhúng trong thẻ script là an toàn. --%>
        <script type="application/json" id="dataSP">${sanPhamJson}</script>
        <script type="application/json" id="dataMa">${maGoiYJson}</script>
        <c:if test="${not empty formLaiJson}"><script type="application/json" id="dataForm">${formLaiJson}</script></c:if>
        <script>
(function () {
    'use strict';

    function $(id) { return document.getElementById(id); }

    function readJson(id) {
        var el = $(id);
        if (!el) { return null; }
        try { return JSON.parse(el.textContent); } catch (e) { return null; }
    }

    // ---- Dữ liệu do servlet gửi: SP = các size đang có ở Quản lý sản phẩm (để hiện tồn/gợi ý), MA = mã đã biết + tên ----
    var SP = readJson('dataSP') || [];
    var MA = readJson('dataMa') || [];
    var SIZES = ['S', 'M', 'L', 'XL', 'XXL', 'XXXL', 'FREE'];
    var byKey = {}, tenTheoMa = {};
    SP.forEach(function (s) { byKey[(s.goc || '').toLowerCase() + '|' + s.size] = s; });
    MA.forEach(function (m) { tenTheoMa[(m.goc || '').toLowerCase()] = m.ten; });
    var body = $('dongNhap');
    var form = $('nhapForm');
    var btnLap = $('btnLapPhieu');
    var daGui = false;

    function digits(v) { return String(v == null ? '' : v).replace(/\D/g, ''); }
    function so(v) { var d = digits(v); return d ? parseInt(d, 10) : 0; }
    function fmt(n) { n = Number(n) || 0; return n > 0 ? n.toLocaleString('vi-VN') : ''; }
    function money(n) { return (Number(n) || 0).toLocaleString('vi-VN') + ' đ'; }

    function taoOption(value, text) {
        var o = document.createElement('option');
        o.value = value;
        o.textContent = text;
        return o;
    }

    function truong(tr) {
        return {
            goc: tr.querySelector('.f-goc'),
            ten: tr.querySelector('.f-ten'),
            mota: tr.querySelector('.f-mota'),
            gia: tr.querySelector('.f-gia'),
            sz: tr.querySelectorAll('.nh-sz'),
            ton: tr.querySelector('.nh-ton'),
            sl: tr.querySelector('.c-sl'),
            tt: tr.querySelector('.c-tt')
        };
    }

    // Các size đã tích: [{size, cb, qty, soluong}]
    function sizeDaTich(f) {
        var kq = [];
        Array.prototype.forEach.call(f.sz, function (box) {
            var cb = box.querySelector('input[type=checkbox]'), q = box.querySelector('input[type=text]');
            if (cb.checked) { kq.push({ size: cb.value, cb: cb, qty: q, soluong: so(q.value) }); }
        });
        return kq;
    }

    function dongTrong(f) {
        return !f.goc.value.trim() && !f.ten.value.trim() && !f.mota.value.trim() && !f.gia.value && !sizeDaTich(f).length;
    }

    function boQua(tr, f) { return dongTrong(f); }

    // Điền tên / mô tả / giá nhập gợi ý theo mã đã biết, KHÔNG ghi đè những gì người dùng đã tự gõ.
    function apDungGoiY(tr) {
        var f = truong(tr);
        var ma = f.goc.value.trim().toLowerCase();
        if (f.ten.dataset.auto === '1') { f.ten.value = tenTheoMa[ma] || ''; }
        var dau = null;
        SIZES.forEach(function (z) { if (!dau && byKey[ma + '|' + z]) { dau = byKey[ma + '|' + z]; } });
        if (dau) {
            if (f.mota.dataset.auto === '1') { f.mota.value = dau.mota || ''; }
            if (f.gia.dataset.auto === '1') { f.gia.value = fmt(dau.gia); }
        }
    }

    function capNhat() {
        var tongDong = 0, tongSl = 0, tongTien = 0;
        Array.prototype.forEach.call(body.children, function (tr, i) {
            var f = truong(tr);
            tr.children[0].textContent = i + 1;
            var ma = f.goc.value.trim().toLowerCase(), tich = sizeDaTich(f), slDong = 0, ghiChu = [];
            tich.forEach(function (t) {
                slDong += t.soluong;
                var sx = byKey[ma + '|' + t.size];
                if (sx && t.soluong > 0) {
                    var cong = Math.max(0, t.soluong - sx.cho);
                    ghiChu.push(t.size + ': đã có ở QL sản phẩm (tồn ' + sx.ton + ', chưa phiếu ' + sx.cho + ')'
                        + (cong > 0 ? ' \u2192 cộng thêm <b class="nh-len">+' + cong + '</b>' : ' \u2192 chỉ ghi nhận'));
                }
            });
            var tt = slDong * so(f.gia.value);
            f.sl.textContent = slDong || '';
            f.tt.textContent = tt > 0 ? money(tt) : '0 đ';
            f.ton.innerHTML = ghiChu.join('<br>');
            if (!boQua(tr, f)) {
                tongDong += tich.length;
                tongSl += slDong;
                tongTien += tt;
            }
        });
        $('tongDong').textContent = tongDong;
        $('tongSl').textContent = tongSl.toLocaleString('vi-VN');
        $('tongTien').textContent = money(tongTien);
    }

    function themDong(pre, sauDong) {
        var tr = document.createElement('tr');
        tr.innerHTML = '<td class="c-stt"></td><td class="c-sp"></td><td class="c-size"></td><td class="c-mota"></td>'
                + '<td class="c-sl"></td><td class="c-gia"></td><td class="c-tt">0 đ</td><td class="c-xoa"></td>';
        var c = tr.children;

        var goc = document.createElement('input');
        goc.type = 'text';
        goc.className = 'f-goc';
        goc.maxLength = 40;
        goc.placeholder = 'Mã sản phẩm (VD: MU25)';
        goc.autocomplete = 'off';
        var ten = document.createElement('input');
        ten.type = 'text';
        ten.className = 'f-ten';
        ten.maxLength = 200;
        ten.placeholder = 'Tên sản phẩm';
        ten.autocomplete = 'off';
        ten.dataset.auto = '1';
        var mota = document.createElement('textarea');
        mota.className = 'f-mota';
        mota.maxLength = 500;
        mota.placeholder = 'VD: Áo sân nhà 25/26, bản Authentic, vải thoáng khí, màu đỏ';
        mota.dataset.auto = '1';
        var gia = document.createElement('input');
        gia.type = 'text';
        gia.className = 'f-gia';
        gia.inputMode = 'numeric';
        gia.maxLength = 13;
        gia.placeholder = '0';
        gia.dataset.auto = '1';
        var xoa = document.createElement('button');
        xoa.type = 'button';
        xoa.className = 'btn-table btn-table-del';
        xoa.title = 'Xóa dòng';
        xoa.innerHTML = '<i class="fa-solid fa-xmark"></i>';

        var luoi = document.createElement('div');
        luoi.className = 'nh-sizes';
        SIZES.forEach(function (z) {
            var box = document.createElement('div');
            box.className = 'nh-sz';
            var lb = document.createElement('label');
            var cb = document.createElement('input');
            cb.type = 'checkbox';
            cb.value = z;
            lb.appendChild(cb);
            lb.appendChild(document.createTextNode(z));
            var q = document.createElement('input');
            q.type = 'text';
            q.inputMode = 'numeric';
            q.maxLength = 7;
            q.placeholder = 'SL';
            q.disabled = true;
            box.appendChild(lb);
            box.appendChild(q);
            luoi.appendChild(box);
            cb.addEventListener('change', function () {
                q.disabled = !cb.checked;
                if (!cb.checked) { q.value = ''; }
                else {
                    var sx = byKey[goc.value.trim().toLowerCase() + '|' + z];
                    if (sx && sx.cho > 0 && !q.value) { q.value = String(sx.cho); }
                    q.focus();
                }
                capNhat();
            });
            q.addEventListener('input', function () { q.value = digits(q.value); capNhat(); });
        });
        var ton = document.createElement('div');
        ton.className = 'nh-ton';

        c[1].appendChild(goc);
        c[1].appendChild(ten);
        c[2].appendChild(luoi);
        c[2].appendChild(ton);
        c[3].appendChild(mota);
        c[5].appendChild(gia);
        c[7].appendChild(xoa);

        if (pre) {   // pre = {goc, ten, mota, gianhap, sizes: {S: 100, ...}}
            goc.value = pre.goc || '';
            ten.value = pre.ten || '';
            ten.dataset.auto = pre.ten ? '0' : '1';
            mota.value = pre.mota || '';
            mota.dataset.auto = pre.mota ? '0' : '1';
            var dg = digits(pre.gianhap);
            gia.value = dg ? Number(dg).toLocaleString('vi-VN') : '';
            gia.dataset.auto = dg ? '0' : '1';
            Array.prototype.forEach.call(luoi.querySelectorAll('.nh-sz'), function (box) {
                var cb = box.querySelector('input[type=checkbox]'), q = box.querySelector('input[type=text]');
                if (pre.sizes && pre.sizes[cb.value] !== undefined) {
                    cb.checked = true;
                    q.disabled = false;
                    q.value = digits(pre.sizes[cb.value]);
                }
            });
        }

        goc.addEventListener('input', function () { goc.value = goc.value.replace(/\s+/g, ''); apDungGoiY(tr); capNhat(); });
        goc.addEventListener('change', function () { apDungGoiY(tr); capNhat(); });
        ten.addEventListener('input', function () { ten.dataset.auto = '0'; });
        mota.addEventListener('input', function () { mota.dataset.auto = '0'; });
        gia.addEventListener('input', function () {
            gia.dataset.auto = '0';
            var d = digits(gia.value);
            gia.value = d ? Number(d).toLocaleString('vi-VN') : '';
            capNhat();
        });
        xoa.addEventListener('click', function () {
            body.removeChild(tr);
            if (!body.children.length) { themDong(); }
            capNhat();
        });

        if (sauDong && sauDong.parentNode === body) {
            body.insertBefore(tr, sauDong.nextSibling);
        } else {
            body.appendChild(tr);
        }
        capNhat();
        return tr;
    }

    // ---- Kiểm tra trước khi gửi (server vẫn kiểm tra lại toàn bộ) ----
    function hienLoi(msg) {
        $('nhLoiJsText').textContent = msg;
        $('nhLoiJs').style.display = 'flex';
        var fs = $('formSection');
        if (fs && fs.scrollIntoView) { fs.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
    }

    function anLoi() { $('nhLoiJs').style.display = 'none'; }

    function kiemTra() {
        var rows = body.children, co = 0, daCo = {}, tenMa = {};
        Array.prototype.forEach.call(rows, function (tr) { tr.classList.remove('nh-sai'); });
        if (!$('nhacungcap').value.trim()) { return 'Vui lòng chọn nhà phân phối (hoặc nhập nhà cung cấp khác)!'; }
        for (var i = 0; i < rows.length; i++) {
            var tr = rows[i], f = truong(tr);
            if (boQua(tr, f)) { continue; }
            co++;
            var ma = f.goc.value.trim(), tich = sizeDaTich(f), m = null;
            if (!ma) { m = 'chưa nhập mã sản phẩm'; }
            else if (!/^[A-Za-z0-9._-]{1,40}$/.test(ma)) { m = 'mã sản phẩm chỉ gồm chữ, số, . _ - (không có dấu cách)'; }
            else if (!f.ten.value.trim()) { m = 'chưa nhập tên sản phẩm'; }
            else if (!tich.length) { m = 'chưa tích chọn size nào'; }
            else if (!f.mota.value.trim()) { m = 'chưa ghi mô tả sản phẩm'; }
            else if (so(f.gia.value) <= 0) { m = 'giá nhập phải lớn hơn 0'; }
            else if (tenMa[ma.toLowerCase()] && tenMa[ma.toLowerCase()] !== f.ten.value.trim().toLowerCase()) { m = 'mã này đang ghi 2 tên khác nhau trong phiếu'; }
            if (!m) {
                for (var k = 0; k < tich.length; k++) {
                    var key = ma.toLowerCase() + '|' + tich[k].size;
                    if (tich[k].soluong <= 0) { m = 'size ' + tich[k].size + ' chưa nhập số lượng (hoặc bỏ tích size này)'; break; }
                    if (daCo[key]) { m = 'size ' + tich[k].size + ' trùng mã với dòng ' + daCo[key] + ', hãy gộp thành 1 dòng'; break; }
                }
            }
            if (m) {
                tr.classList.add('nh-sai');
                return 'Dòng ' + (i + 1) + ': ' + m + '!';
            }
            tich.forEach(function (t) { daCo[ma.toLowerCase() + '|' + t.size] = i + 1; });
            tenMa[ma.toLowerCase()] = f.ten.value.trim().toLowerCase();
        }
        return co ? null : 'Vui lòng thêm ít nhất 1 sản phẩm vào phiếu nhập!';
    }

    // Mỗi size đã tích -> 1 dòng phiếu gửi lên server (6 mảng: magoc, tensanpham, kichco, mota, soluong, gianhap).
    function taoInputGui() {
        xoaInputGui();
        Array.prototype.forEach.call(body.children, function (tr) {
            var f = truong(tr);
            if (boQua(tr, f)) { return; }
            sizeDaTich(f).forEach(function (t) {
                [['magoc', f.goc.value.trim()], ['tensanpham', f.ten.value.trim()], ['kichco', t.size],
                    ['mota', f.mota.value.trim()], ['soluong', String(t.soluong)], ['gianhap', digits(f.gia.value)]
                ].forEach(function (kv) {
                    var h = document.createElement('input');
                    h.type = 'hidden';
                    h.name = kv[0];
                    h.value = kv[1];
                    h.className = 'nh-gui';
                    form.appendChild(h);
                });
            });
        });
    }

    function xoaInputGui() {
        Array.prototype.forEach.call(form.querySelectorAll('input.nh-gui'), function (h) { h.parentNode.removeChild(h); });
    }

    form.addEventListener('submit', function (e) {
        if (daGui) { e.preventDefault(); return; }   // chặn bấm đúp -> không tạo 2 phiếu
        var loi = kiemTra();
        if (loi) { e.preventDefault(); hienLoi(loi); return; }
        anLoi();
        taoInputGui();
        daGui = true;
        btnLap.disabled = true;
    });

    // Quay lại bằng nút Back của trình duyệt: mở khóa nút để lập phiếu tiếp.
    window.addEventListener('pageshow', function () {
        daGui = false;
        btnLap.disabled = false;
        xoaInputGui();
    });

    // ---- Nhà phân phối: chọn trong danh sách -> điền vào ô nhacungcap; "khác" -> cho gõ tay ----
    var nppChon = $('nppChon'), nccInput = $('nhacungcap');
    function dongBoNpp() {
        var v = nppChon.value;
        if (v === '__khac') {
            nccInput.style.display = 'block';
            nccInput.focus();
        } else {
            nccInput.style.display = 'none';
            nccInput.value = v;
        }
    }
    nppChon.addEventListener('change', function () {
        if (nppChon.value === '__khac') { nccInput.value = ''; }
        dongBoNpp();
    });
    function chonNppTheoTen(ten) {
        var t = (ten || '').trim().toLowerCase(), tim = '';
        Array.prototype.forEach.call(nppChon.options, function (o) {
            if (o.value && o.value !== '__khac' && o.value.toLowerCase() === t) { tim = o.value; }
        });
        if (tim) { nppChon.value = tim; nccInput.value = tim; nccInput.style.display = 'none'; }
        else if (t) { nppChon.value = '__khac'; nccInput.value = ten; nccInput.style.display = 'block'; }
        else { nppChon.value = ''; nccInput.value = ''; nccInput.style.display = 'none'; }
    }

    $('btnThemDong').addEventListener('click', function () {
        var tr = themDong();
        var f = truong(tr);
        f.goc.focus();
    });

    $('btnLamMoi').addEventListener('click', function () {
        form.reset();
        body.innerHTML = '';
        chonNppTheoTen('');
        themDong();
        anLoi();
    });

    // ---- Danh sách phiếu: xem chi tiết / hủy ----
    window.togglePhieu = function (id, btn) {
        var r = $('pn-ct-' + id);
        if (!r) { return; }
        var mo = r.style.display === 'none';
        r.style.display = mo ? 'table-row' : 'none';
        btn.textContent = mo ? 'Thu gọn' : 'Chi tiết';
    };

    window.moHuy = function (id) {
        $('huyMa').value = id;
        $('huyMoTa').textContent = 'Phiếu PN' + String(id).padStart(4, '0')
                + ' sẽ chuyển sang "Đã hủy"; phần hàng đã nhập THÊM bởi phiếu này sẽ được trừ lại khỏi tồn kho (phần chỉ ghi nhận số đã có thì giữ nguyên). '
                + 'Nếu hàng của phiếu đã được bán thì không hủy được.';
        $('huyLyDo').value = '';
        $('btnXacNhanHuy').disabled = false;
        $('huyModal').classList.add('show');
    };

    window.dongHuy = function () { $('huyModal').classList.remove('show'); };

    $('huyModal').addEventListener('click', function (e) { if (e.target === this) { window.dongHuy(); } });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') { window.dongHuy(); } });
    $('huyForm').addEventListener('submit', function () { $('btnXacNhanHuy').disabled = true; });

    // ---- Khởi tạo: điền lại form nếu server vừa báo lỗi, ngược lại 1 dòng trống ----
    var F = readJson('dataForm');
    if (F) {
        chonNppTheoTen(F.nhacungcap || '');
        if (F.ngaynhap) { $('ngaynhap').value = F.ngaynhap; }
        $('ghichu').value = F.ghichu || '';
        var nhom = {}, thuTu = [];
        (F.dong || []).forEach(function (d) {
            var k = (d.goc || '').toLowerCase();
            if (!nhom[k]) { nhom[k] = { goc: d.goc, ten: d.ten, mota: d.mota, gianhap: d.gianhap, sizes: {} }; thuTu.push(k); }
            if (d.size) { nhom[k].sizes[d.size] = d.soluong; }
        });
        thuTu.forEach(function (k) { themDong(nhom[k]); });
        var fs = $('formSection');
        if (fs && fs.scrollIntoView) { fs.scrollIntoView(); }
    }
    if (!body.children.length) { themDong(); }
    capNhat();
})();
        </script>
    </body>
</html>
