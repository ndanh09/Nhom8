<%-- TỔNG HỢP ĐỒNG PHỤC THEO SIZE (Hoàng Thanh Sơn) - CHỈ XEM, vai trò QUANLY, nằm trong luồng Quản lý sản phẩm.
     Truy cập qua /tonghopdongphuc (TongHopDongPhucServlet); dữ liệu nạp bằng AJAX GET (js/lodi-tonghop.js). --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Tổng hợp đồng phục - Quản lý sản phẩm</title>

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
            .main-content{
                flex:1;
                margin-left:275px;
                padding:40px 45px;
                width:calc(100% - 275px);
                }
            @media(max-width: 768px){
                .main-content{ margin-left:0; width:100%; padding:20px 14px; }
                .sidebar{ display:none; }
                .header{ padding:0 16px; }
                .header-title{ font-size:16px; }
            }
        </style>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-tonghop.css">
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
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="sanpham"/></jsp:include>

            <div class="main-content">
                <div class="th-page" id="thApp" data-base="${pageContext.request.contextPath}/tonghopdongphuc">
                    <%-- Cùng thanh chuyển mục với các trang Quản lý sản phẩm khác --%>
                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="tonghop"/></jsp:include>

                    <%-- A. Header chức năng --%>
                    <div class="th-head">
                        <div>
                            <nav class="th-crumb" aria-label="Breadcrumb">
                                <a href="${pageContext.request.contextPath}/nguoibanservlet">Quản lý sản phẩm</a><span>/</span><b>Tổng hợp đồng phục</b>
                            </nav>
                            <h1>Tổng hợp đồng phục</h1>
                            <p>Theo dõi số lượng sản phẩm và kích thước tồn kho.</p>
                        </div>
                        <a class="th-back" href="${pageContext.request.contextPath}/nguoibanservlet"><i class="fa-solid fa-arrow-left"></i> Quay lại Quản lý sản phẩm</a>
                    </div>

                    <%-- B. Thẻ thống kê (tính lại theo bộ lọc) --%>
                    <section class="th-cards" id="thCards" aria-label="Thống kê tổng quan" hidden>
                        <div class="th-card"><div class="top"><span class="lb">Tổng số mẫu sản phẩm</span><span class="ic"><i class="fa-solid fa-shirt"></i></span></div>
                            <div class="num" id="cMau">0</div><div class="sub">mẫu đồng phục đang hiển thị</div></div>
                        <div class="th-card"><div class="top"><span class="lb">Tổng số lượng tồn kho</span><span class="ic"><i class="fa-solid fa-boxes-stacked"></i></span></div>
                            <div class="num" id="cTon">0</div><div class="sub">tổng tồn của tất cả size</div></div>
                        <div class="th-card"><div class="top"><span class="lb">Size đang có hàng</span><span class="ic"><i class="fa-solid fa-circle-check"></i></span></div>
                            <div class="num" id="cCon">0</div><div class="sub" id="sCon"></div></div>
                        <div class="th-card"><div class="top"><span class="lb">Size hết hàng</span><span class="ic"><i class="fa-solid fa-circle-xmark"></i></span></div>
                            <div class="num" id="cHet">0</div><div class="sub" id="sHet"></div></div>
                        <div class="th-card"><div class="top"><span class="lb">Size nhiều nhất</span><span class="ic"><i class="fa-solid fa-ranking-star"></i></span></div>
                            <div class="num sm" id="cTop">—</div><div class="sub" id="sTop"></div></div>
                    </section>

                    <%-- C. Tìm kiếm và lọc (chỉ tác động tới dữ liệu hiển thị) --%>
                    <section class="th-panel" aria-label="Tìm kiếm và lọc">
                        <div class="th-filter">
                            <label class="th-q1">Tìm kiếm
                                <input type="search" id="thQ" maxlength="100" placeholder="Tên sản phẩm hoặc mã sản phẩm..." autocomplete="off">
                            </label>
                            <label>Danh mục
                                <select id="thDm"><option value="">Tất cả danh mục</option></select>
                            </label>
                            <label>Size
                                <select id="thSize"><option value="">Tất cả size</option></select>
                            </label>
                            <label>Tình trạng
                                <select id="thTt">
                                    <option value="">Tất cả</option>
                                    <option value="con">Còn hàng</option>
                                    <option value="het">Hết hàng</option>
                                </select>
                            </label>
                            <button type="button" class="th-clear" id="thClear"><i class="fa-solid fa-xmark"></i> Xóa bộ lọc</button>
                            <div class="th-hint" id="thHint"></div>
                        </div>
                    </section>

                    <div class="th-note" id="thNote"></div>
                    <div class="th-state" id="thState" role="status"></div>

                    <%-- D. Bảng ma trận size --%>
                    <section class="th-tablebox" id="thTbox" hidden>
                        <div class="th-tablebar">
                            <h2>Bảng tổng hợp size <small id="thCount" style="font-size:12px;color:#7d7a70;font-weight:600;letter-spacing:0;text-transform:none;margin-left:8px"></small></h2>
                            <div class="th-legend">
                                <span><span class="th-q on">12</span> còn hàng</span>
                                <span><span class="th-q off">0</span> hết hàng</span>
                                <span><span class="th-q none">–</span> không có size này</span>
                            </div>
                        </div>
                        <div class="th-scroll">
                            <table class="th-table">
                                <thead id="thHead"></thead>
                                <tbody id="thBody"></tbody>
                                <tfoot id="thFoot"></tfoot>
                            </table>
                        </div>
                    </section>
                    <div class="sr-only" id="thLive" aria-live="polite" style="position:absolute;left:-9999px"></div>
                </div>
            </div>
        </div>
        <script src="${pageContext.request.contextPath}/js/lodi-tonghop.js"></script>
    </body>
</html>
