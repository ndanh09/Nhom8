<%-- BÁO CÁO TỶ LỆ ĐƠN HÀNG (Hoàng Thanh Sơn) - CHỈ XEM. Vai trò QUANLY, thuộc luồng Quản lý sản phẩm.
     Truy cập qua /baocaotyledonhang (BaoCaoTyLeDonHangServlet); dữ liệu nạp bằng AJAX GET (js/lodi-baocao.js).
     Giao diện đồng bộ với các trang Quản lý sản phẩm (khung, màu vàng - đen - be, font). --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Báo Cáo Tỷ Lệ Đơn Hàng - LODI AUTHENTIC STORE</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"
                onerror="this.onerror=null; var s=document.createElement('script'); s.src='https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.4/chart.umd.min.js'; document.head.appendChild(s);"></script>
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
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baocao.css">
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
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="baocaotyledon"/></jsp:include>

            <div class="main-content">
                <div class="bc-page" id="bcApp"
                     data-base="${pageContext.request.contextPath}/baocaotyledonhang"
                     data-hom-nay="${homNay}" data-nam="${namHienTai}" data-thang="${thangHienTai}"
                     data-quy="${quyHienTai}" data-tuan="${tuanHienTai}" data-nam-tuan="${namTuanHienTai}">

                    <div class="bc-head">
                        <div>
                            <nav class="bc-crumb" aria-label="Breadcrumb">
                                <a href="${pageContext.request.contextPath}/nguoibanservlet">Quản lý sản phẩm</a><span>/</span><b>Báo cáo tỷ lệ đơn hàng</b>
                            </nav>
                            <h1>Báo cáo tỷ lệ đơn hàng</h1>
                            <div class="bc-sub">
                                <span class="bc-badge-ro"><i class="fa-solid fa-eye"></i> Chỉ xem</span>
                                <span>Số liệu đọc trực tiếp từ cơ sở dữ liệu, không làm thay đổi bất kỳ dữ liệu nào.</span>
                            </div>
                        </div>
                        <a class="bc-back" href="${pageContext.request.contextPath}/nguoibanservlet"><i class="fa-solid fa-arrow-left"></i> Quay lại Quản lý sản phẩm</a>
                    </div>

                    <form class="bc-filter" id="bcForm" autocomplete="off">
                        <div class="bc-modes" role="group" aria-label="Chế độ báo cáo">
                            <button type="button" data-loai="ngay" aria-pressed="false">Theo ngày</button>
                            <button type="button" data-loai="tuan" aria-pressed="false">Theo tuần</button>
                            <button type="button" data-loai="thang" aria-pressed="true" class="on">Theo tháng</button>
                            <button type="button" data-loai="quy" aria-pressed="false">Theo quý</button>
                            <button type="button" data-loai="nam" aria-pressed="false">Theo năm</button>
                        </div>
                        <div class="bc-row">
                            <div class="bc-fields">
                                <label id="lbNgay" hidden>Ngày<input type="date" id="fNgay"></label>
                                <label id="lbTuan" hidden>Tuần<select id="fTuan"></select></label>
                                <label id="lbThang">Tháng
                                    <select id="fThang">
                                        <c:forEach var="m" begin="1" end="12"><option value="${m}">Tháng ${m}</option></c:forEach>
                                    </select>
                                </label>
                                <label id="lbQuy" hidden>Quý
                                    <select id="fQuy">
                                        <option value="1">Quý 1 (T1 - T3)</option>
                                        <option value="2">Quý 2 (T4 - T6)</option>
                                        <option value="3">Quý 3 (T7 - T9)</option>
                                        <option value="4">Quý 4 (T10 - T12)</option>
                                    </select>
                                </label>
                                <label id="lbNam">Năm
                                    <select id="fNam">
                                        <c:forEach var="y" begin="${namMin}" end="${namMax}"><option value="${y}">${y}</option></c:forEach>
                                    </select>
                                </label>
                            </div>
                            <div class="bc-actions">
                                <button type="submit" class="bc-btn primary" id="bcApply"><i class="fa-solid fa-check"></i> Áp dụng</button>
                                <button type="button" class="bc-btn ghost" id="bcRefresh"><i class="fa-solid fa-rotate"></i> Làm mới báo cáo</button>
                            </div>
                        </div>
                        <div class="bc-filter-err" id="bcFilterErr" role="alert"></div>
                        <div class="bc-range" id="bcRange"></div>
                    </form>

                    <div class="bc-state" id="bcState" role="status"></div>

                    <div class="bc-content" id="bcContent" hidden>
                        <div class="bc-note" id="bcNote"></div>

                        <section class="bc-cards" aria-label="Thống kê tổng quan">
                            <div class="bc-card tong"><div class="top"><span class="lb">Tổng số đơn hàng</span><span class="ic"><i class="fa-solid fa-receipt"></i></span></div>
                                <div class="num" id="cTong">0</div><span class="pct" id="pTong">0%</span></div>
                            <div class="bc-card thanhcong"><div class="top"><span class="lb">Đơn thành công</span><span class="ic"><i class="fa-solid fa-circle-check"></i></span></div>
                                <div class="num" id="cThanhCong">0</div><span class="pct" id="pThanhCong">0%</span></div>
                            <div class="bc-card loi"><div class="top"><span class="lb">Đơn lỗi</span><span class="ic"><i class="fa-solid fa-triangle-exclamation"></i></span></div>
                                <div class="num" id="cLoi">0</div><span class="pct" id="pLoi">0%</span>
                                <div class="ft">Hệ thống chưa có trạng thái "lỗi" cho đơn hàng nên mục này luôn bằng 0.</div></div>
                            <div class="bc-card huy"><div class="top"><span class="lb">Đơn đã hủy</span><span class="ic"><i class="fa-solid fa-ban"></i></span></div>
                                <div class="num" id="cHuy">0</div><span class="pct" id="pHuy">0%</span>
                                <div class="ft">Gồm đơn hủy và đơn hoàn trả (cùng mã trạng thái).</div></div>
                            <div class="bc-card dangxuly"><div class="top"><span class="lb">Đơn đang xử lý</span><span class="ic"><i class="fa-solid fa-hourglass-half"></i></span></div>
                                <div class="num" id="cDangXuLy">0</div><span class="pct" id="pDangXuLy">0%</span></div>
                            <div class="bc-card khac"><div class="top"><span class="lb">Đơn khác</span><span class="ic"><i class="fa-solid fa-circle-question"></i></span></div>
                                <div class="num" id="cKhac">0</div><span class="pct" id="pKhac">0%</span>
                                <div class="ft">Chưa xác định được nhóm trạng thái.</div></div>
                        </section>

                        <section class="bc-grid" id="bcCharts">
                            <div class="bc-panel">
                                <h2>Tỷ lệ trạng thái đơn hàng</h2>
                                <div class="hint">Rê chuột vào từng phần để xem số lượng và phần trăm.</div>
                                <div class="bc-chart" id="bcPieWrap"><canvas id="bcPie" aria-label="Biểu đồ tròn tỷ lệ trạng thái đơn hàng" role="img"></canvas></div>
                                <div class="bc-chart-err" id="bcPieErr">Không tải được thư viện biểu đồ. Số liệu vẫn hiển thị ở các thẻ và chú thích.</div>
                                <ul class="bc-legend" id="bcLegend"></ul>
                            </div>
                            <div class="bc-panel">
                                <h2>Số lượng đơn hàng theo thời gian</h2>
                                <div class="hint">So sánh số đơn thành công, lỗi, đã hủy và đang xử lý theo từng mốc thời gian.</div>
                                <div class="bc-chart bar" id="bcBarWrap"><canvas id="bcBar" aria-label="Biểu đồ cột số lượng đơn hàng theo thời gian" role="img"></canvas></div>
                                <div class="bc-chart-err" id="bcBarErr">Không tải được thư viện biểu đồ. Số liệu vẫn hiển thị ở các thẻ thống kê.</div>
                            </div>
                        </section>

                        <details class="bc-help">
                            <summary>Cách phân loại trạng thái và công thức tính tỷ lệ</summary>
                            <p>Mỗi đơn hàng được tính <b>đúng một lần</b>, theo trạng thái (cột <code>tinhtrang</code>) của các dòng sản phẩm trong đơn.
                                Ngày của đơn là ngày tạo đơn (<code>donhang.ngaydat</code>).</p>
                            <table>
                                <thead><tr><th>Nhóm</th><th>Điều kiện</th></tr></thead>
                                <tbody>
                                    <tr><td><span class="sw" style="background:#2f8f4e"></span>Thành công</td><td>Mọi dòng chưa hủy đều là <b>Đã nhận</b> (2) và có ít nhất 1 dòng.</td></tr>
                                    <tr><td><span class="sw" style="background:#c0392b"></span>Lỗi</td><td>Không có trạng thái lỗi nào trong vòng đời đơn hàng, nên luôn bằng 0.</td></tr>
                                    <tr><td><span class="sw" style="background:#e08a1e"></span>Đã hủy</td><td>Tất cả các dòng đều là <b>Hủy / Hoàn trả</b> (3).</td></tr>
                                    <tr><td><span class="sw" style="background:#2f6fb5"></span>Đang xử lý</td><td>Còn ít nhất 1 dòng ở <b>Chờ xác nhận</b> (0), <b>Đã xác nhận</b> (5), <b>Đang giao</b> (1) hoặc <b>Đã giao, chờ khách xác nhận</b> (4).</td></tr>
                                    <tr><td><span class="sw" style="background:#8f8b7d"></span>Khác</td><td>Đơn không có dòng sản phẩm nào, hoặc có trạng thái ngoài 0 - 5.</td></tr>
                                </tbody>
                            </table>
                            <p>Tỷ lệ = số đơn của nhóm / tổng số đơn x 100%, làm tròn 1 chữ số thập phân (tổng có thể lệch nhỏ do làm tròn). Tổng số đơn bằng 0 thì mọi tỷ lệ là 0%.</p>
                        </details>
                    </div>
                    <div class="sr-only" id="bcLive" aria-live="polite" style="position:absolute;left:-9999px"></div>
                </div>
            </div>
        </div>
        <script src="${pageContext.request.contextPath}/js/lodi-baocao.js"></script>
    </body>
</html>
