<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>LODI - Báo Cáo Đơn Hàng Theo Đội Bóng</title>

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
            body {
                background:#e7e2d2;
                color:#1c1b18;
                -webkit-font-smoothing:antialiased;
                display:flex;
                flex-direction:column;
                min-height:100vh;
                position:relative;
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

            /* HEADER MẠ VÀNG */
            .top-header {
                width:100%;
                height:70px;
                background:#0d0d0e;
                display:flex;
                justify-content:space-between;
                align-items:center;
                padding:0 35px;
                box-shadow:0 4px 25px rgba(40,30,0,0.14);
                position:fixed;
                top:0;
                left:0;
                z-index:1000;
                border-bottom:2px solid #8a6a1c;
            }
            .top-header .header-title {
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

            .wrapper {
                display:flex;
                margin-top:70px;
                min-height:calc(100vh - 70px);
                position:relative;
                z-index:2;
            }

            /* SIDEBAR ĐỒNG BỘ */
            .sidebar {
                width:275px;
                background:#0d0d0e;
                border-right:2px solid #c9a24b;
                flex-shrink:0;
                position:fixed;
                top:70px;
                left:0;
                bottom:0;
                z-index:999;
                overflow-y:auto;
                box-shadow:5px 0 25px rgba(0,0,0,0.5);
            }
            .sidebar::-webkit-scrollbar { width:5px; }
            .sidebar::-webkit-scrollbar-thumb { background:#0d0d0e; border-radius:10px; }
            .sidebar::-webkit-scrollbar-thumb:hover { background:#c9a24b; }

            .sidebar-logo {
                text-align:center;
                padding:22px 15px;
                border-bottom:2px solid #c9a24b;
                display:flex;
                justify-content:center;
                align-items:center;
                background:rgba(255,255,255,0.01);
                margin-bottom:15px;
            }
            .sidebar-logo img {
                max-width:130px;
                height:auto;
                object-fit:contain;
                filter:drop-shadow(0px 0px 10px rgba(201,162,75,0.4));
                transition:transform 0.3s ease;
            }
            .sidebar-logo img:hover { transform:scale(1.05); }

            .sidebar ul {
                list-style:none;
                width:100%;
                padding:0 12px;
            }
            .sidebar ul li {
                margin-bottom:4px;
            }
            .sidebar ul li a {
                display:flex;
                align-items:center;
                gap:14px;
                padding:12px 16px;
                color:#a3a3a3;
                font-size:13.5px;
                font-weight:500;
                text-decoration:none;
                transition:all 0.25s ease-in-out;
                border-radius:10px;
                white-space:nowrap;
            }
            .sidebar ul li a .icon {
                font-size:15px;
                width:20px;
                text-align:center;
                color:#c9a24b;
                flex-shrink:0;
                transition:color 0.25s ease;
            }
            .sidebar ul li a:hover {
                background:rgba(201,162,75,0.08);
                color:#ead594;
                transform:translateX(4px);
            }
            .sidebar ul li a:hover .icon {
                color:#c9a24b;
                text-shadow:0 0 10px rgba(201,162,75,0.5);
            }
            .sidebar ul li.active a {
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

            /* VÙNG NỘI DUNG CHÍNH */
            .content {
                margin-left:275px;
                width:calc(100% - 275px);
                padding:40px 45px;
                background:#f2efe4;
            }

            .main-container-box {
                border:2px solid #c9a24b;
                border-radius:12px;
                padding:35px;
                background:#f2efe4;
                box-shadow:0 8px 30px rgba(40,30,0,0.14);
                width:100%;
            }

            .main-container-box h2 {
                text-align:left;
                color:#1c1b18;
                font-family:var(--font-head);
                font-size:32px;
                font-weight:700;
                letter-spacing:1px;
                margin-bottom:10px;
                text-transform:uppercase;
                background:none;
                -webkit-background-clip:text;
                -webkit-text-fill-color:#0d0d0e;
            }
            .title-line {
                height:2px;
                background:linear-gradient(90deg, #c9a24b, transparent);
                margin-bottom:30px;
            }

            /* FORM LỌC */
            .card-form {
                background:transparent;
                padding:0 0 30px 0;
                border-bottom:1px solid rgba(201,162,75,0.2);
                margin-bottom:35px;
            }
            .form-grid {
                display:grid;
                grid-template-columns:1fr 1fr;
                gap:20px 30px;
            }
            .form-group {
                display:flex;
                flex-direction:column;
                gap:6px;
            }
            .form-group label {
                font-size:12px;
                font-weight:600;
                color:#7d7a70;
                text-transform:uppercase;
                letter-spacing:0.5px;
            }
            .form-group input {
                background:#ebe6d6;
                border:1px solid rgba(201,162,75,0.4);
                padding:12px 15px;
                color:#1c1b18;
                border-radius:8px;
                font-size:13.5px;
                outline:none;
                transition:all 0.3s ease;
                width:100%;
            }
            .form-group input:focus {
                border-color:#c9a24b;
                box-shadow:0 0 0 3px rgba(201,162,75,0.15);
                background:#ebe6d6;
            }
            .btn-group {
                margin-top:25px;
                display:flex;
                gap:15px;
                justify-content:flex-start;
            }

            /* NÚT THAO TÁC SANG TRỌNG */
            .btn-gold {
                background:linear-gradient(135deg, #c9a24b, #8a6a1c);
                color:#000;
                border:none;
                padding:11px 24px;
                font-weight:700;
                font-size:12.5px;
                text-transform:uppercase;
                cursor:pointer;
                border-radius:8px;
                letter-spacing:0.5px;
                transition:all 0.3s ease;
                box-shadow:0 4px 15px rgba(201,162,75,0.3);
            }
            .btn-gold:hover {
                opacity:0.9;
                transform:translateY(-2px);
            }
            .btn-outline {
                background:linear-gradient(135deg, #2a2a2a, #f2efe4);
                color:#1c1b18;
                border:1px solid rgba(201,162,75,0.35);
                padding:11px 24px;
                font-weight:700;
                font-size:12.5px;
                text-transform:uppercase;
                cursor:pointer;
                border-radius:8px;
                letter-spacing:0.5px;
                transition:all 0.3s ease;
                box-shadow:0 4px 15px rgba(40,30,0,0.14);
            }
            .btn-outline:hover {
                background:linear-gradient(135deg, #333333, #f2efe4);
                border-color:#c9a24b;
                color:#8a6a1c;
                transform:translateY(-2px);
            }

            /* KHUNG BIỂU ĐỒ */
            .chart-container {
                background:#f2efe4;
                border:2px solid #c9a24b;
                border-radius:12px;
                padding:25px;
                margin-bottom:35px;
                box-shadow:0 8px 30px rgba(40,30,0,0.14);
                width:100%;
            }
            .chart-container h3 {
                color:#8a6a1c;
                font-family:var(--font-head);
                font-size:20px;
                font-weight:600;
                letter-spacing:1px;
                margin-bottom:20px;
                text-transform:uppercase;
            }
            .chart-summary {
                display:flex;
                gap:20px;
                margin-bottom:20px;
                flex-wrap:wrap;
            }
            .chart-summary .summary-item {
                background:rgba(201,162,75,0.05);
                border:1px solid rgba(201,162,75,0.2);
                border-radius:8px;
                padding:15px 20px;
                flex:1;
                min-width:200px;
            }
            .chart-summary .summary-item .label {
                font-size:11px;
                color:#7d7a70;
                text-transform:uppercase;
                letter-spacing:0.5px;
                margin-bottom:6px;
                font-weight:600;
            }
            .chart-summary .summary-item .value {
                font-size:18px;
                font-weight:700;
                color:#1c1b18;
            }
            .chart-summary .summary-item .value.up {
                color:#2f7d4a;
            }
            .chart-summary .summary-item .value.down {
                color:#b3261e;
            }
            .chart-wrap {
                position:relative;
                height:320px;
                width:100%;
            }
            .chart-empty {
                padding:50px;
                text-align:center;
                color:#7d7a70;
                font-style:italic;
            }

            /* BẢNG BIỂU DOANH THU */
            .table-container {
                background:#f2efe4;
                border:2px solid #c9a24b;
                border-radius:12px;
                overflow-x:auto;
                box-shadow:0 8px 30px rgba(40,30,0,0.14);
                width:100%;
            }
            table {
                width:100%;
                border-collapse:collapse;
                min-width:900px;
            }
            th {
                background:#0d0d0e;
                color:#c9a24b;
                padding:16px 18px;
                font-size:12px;
                font-weight:600;
                text-transform:uppercase;
                letter-spacing:0.5px;
                text-align:center;
                border-bottom:2px solid #c9a24b;
                border-right:1px solid rgba(201,162,75,0.2);
            }
            th:last-child {
                border-right:none;
            }
            td {
                padding:15px 18px;
                color:#1c1b18;
                font-size:13.5px;
                font-weight:500;
                text-align:center;
                border-bottom:1px solid rgba(201,162,75,0.2);
                border-right:1px solid rgba(201,162,75,0.15);
                white-space:nowrap;
            }
            td:last-child {
                border-right:none;
            }
            tr:last-child td {
                border-bottom:none !important;
            }
            tr:hover td {
                background:rgba(201,162,75,0.03);
                color:#1c1b18;
            }
            .txt-gold {
                color:#8a6a1c;
                font-weight:700;
            }
            .status-badge-custom {
                display:inline-block;
                background:rgba(201,162,75,0.1);
                color:#8a6a1c !important;
                padding:5px 14px;
                border-radius:20px;
                font-size:12px;
                font-weight:700;
                border:1px solid rgba(201,162,75,0.4);
            }

            @media (max-width: 992px) {
                .content { margin-left:0; width:100%; padding:20px; }
                .sidebar { display:none; }
                .form-grid { grid-template-columns:1fr; }
            }
        
/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}

            /* BÁO CÁO THEO ĐỘI BÓNG */
            .team-name { font-weight:700; color:#1c1b18; text-align:left; }
            .team-unknown { color:#7d7a70; font-style:italic; }
            .num-ok { color:#2f7d4a; font-weight:700; }
            .num-wait { color:#8a6a1c; font-weight:700; }
            .num-cancel { color:#b3261e; font-weight:700; }
            .share-bar { display:inline-block; width:90px; height:8px; background:rgba(201,162,75,0.18); border-radius:6px; overflow:hidden; vertical-align:middle; margin-right:8px; }
            .share-bar > span { display:block; height:100%; background:#c9a24b; }
            .note-box { background:rgba(201,162,75,0.08); border:1px dashed #c9a24b; border-radius:8px; padding:12px 16px; margin-bottom:25px; font-size:13px; color:#4b473d; line-height:1.55; }
            .note-box i { color:#8a6a1c; margin-right:6px; }
            .note-box.warn { border-color:#b3261e; background:rgba(179,38,30,0.05); }
            .note-box.warn i { color:#b3261e; }
            td.left, th.left { text-align:left; }
            tfoot td { background:#0d0d0e; color:#c9a24b; font-weight:700; border-bottom:none; }
            .table-container table { min-width:980px; }
        </style>
    </head>
    <body>

        <div class="top-header">
            <div class="header-title">Báo Cáo Đơn Hàng Theo Đội Bóng</div>
            <div class="header-admin">
                <i class="fa-solid fa-crown"></i>
                <span>Xin chào, Admin</span>
            </div>
        </div>

        <div class="wrapper">
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="baocaodoibong"/></jsp:include>

            <div class="content">
                <div class="main-container-box">
                    <h2>Số Lượng Đơn Hàng Theo Đội Bóng</h2>
                    <div class="title-line"></div>

                    <div class="card-form">
                        <form action="${pageContext.request.contextPath}/baocaodonhangdoibong" method="GET">
                            <div class="form-grid">
                                <div class="form-group">
                                    <label>Từ ngày đặt:</label>
                                    <input type="date" name="tuNgay" value="<c:out value='${tuNgay}'/>">
                                </div>
                                <div class="form-group">
                                    <label>Đến ngày đặt:</label>
                                    <input type="date" name="denNgay" value="<c:out value='${denNgay}'/>">
                                </div>
                            </div>
                            <div class="btn-group">
                                <button type="submit" class="btn-gold"><i class="fa-solid fa-filter me-1"></i> Xem báo cáo</button>
                                <a href="${pageContext.request.contextPath}/baocaodonhangdoibong" class="btn-outline" style="text-decoration:none; display:inline-block;"><i class="fa-solid fa-rotate-left me-1"></i> Làm mới</a>
                            </div>
                        </form>
                    </div>

                    <c:if test="${not empty loiLoc}">
                        <div class="note-box warn" role="alert"><i class="fa-solid fa-triangle-exclamation"></i> <c:out value="${loiLoc}"/></div>
                    </c:if>

                    <div class="note-box">
                        <i class="fa-solid fa-circle-info"></i>
                        Đội bóng được nhận ra từ <strong>tên sản phẩm</strong>. Một đơn có áo của nhiều đội sẽ được tính cho
                        <strong>từng đội</strong> đó, nên tổng các dòng có thể lớn hơn số đơn thực tế. Đơn <strong>thành công</strong> = khách đã nhận hàng;
                        <strong>đang xử lý</strong> = chờ xác nhận / đang giao / đã giao chờ khách nhận; <strong>đã hủy</strong> không tính vào số lượng sản phẩm và doanh thu.
                    </div>

                    <c:if test="${donChuaXacDinh > 0}">
                        <div class="note-box warn">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                            Có <strong>${donChuaXacDinh}</strong> đơn thuộc sản phẩm chưa nhận ra được đội bóng từ tên. Hãy đặt tên sản phẩm có tên đội
                            (vd "Áo Barcelona 2026") hoặc thêm đội mới vào danh sách đội trong <code>ChatbotTeams</code>.
                        </div>
                    </c:if>

                    <div class="chart-container">
                        <h3><i class="fa-solid fa-chart-column"></i>&nbsp; Tổng Quan</h3>
                        <div class="chart-summary" style="margin-bottom:0;">
                            <div class="summary-item">
                                <div class="label">Số đội có đơn hàng</div>
                                <div class="value">${soDoi}</div>
                            </div>
                            <div class="summary-item">
                                <div class="label">Tổng lượt đơn (theo đội)</div>
                                <div class="value">${tongDon}</div>
                            </div>
                            <div class="summary-item">
                                <div class="label">Thành công</div>
                                <div class="value up">${tongThanhCong}</div>
                            </div>
                            <div class="summary-item">
                                <div class="label">Đang xử lý</div>
                                <div class="value">${tongDangXuLy}</div>
                            </div>
                            <div class="summary-item">
                                <div class="label">Đã hủy</div>
                                <div class="value down">${tongHuy}</div>
                            </div>
                        </div>
                    </div>

                    <div class="chart-container">
                        <h3><i class="fa-solid fa-ranking-star"></i>&nbsp; Top Đội Bóng Có Nhiều Đơn Nhất</h3>
                        <c:if test="${coDuLieuBieuDo}">
                            <div class="chart-wrap">
                                <canvas id="teamChart"></canvas>
                            </div>
                        </c:if>
                        <c:if test="${not coDuLieuBieuDo}">
                            <div class="chart-empty">
                                <i class="fa-solid fa-chart-simple" style="font-size:24px; color:#8a6a1c; margin-bottom:10px; display:block;"></i>
                                Không có dữ liệu để hiển thị biểu đồ.
                            </div>
                        </c:if>
                    </div>

                    <div class="table-container">
                        <table>
                            <thead>
                                <tr>
                                    <th class="left" style="width:22%;">Đội Bóng</th>
                                    <th>Tổng Đơn</th>
                                    <th>Thành Công</th>
                                    <th>Đang Xử Lý</th>
                                    <th>Đã Hủy</th>
                                    <th>Số Lượng SP</th>
                                    <th>Doanh Thu (Đơn Thành Công)</th>
                                    <th>Tỷ Lệ Đơn</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="item" items="${listDoi}">
                                    <tr>
                                        <td class="left">
                                            <c:choose>
                                                <c:when test="${item.tenDoi == 'Chưa xác định đội'}">
                                                    <span class="team-name team-unknown"><c:out value="${item.tenDoi}"/></span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="team-name"><c:out value="${item.tenDoi}"/></span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td><span class="status-badge-custom">${item.tongDon}</span></td>
                                        <td class="num-ok">${item.donThanhCong}</td>
                                        <td class="num-wait">${item.donDangXuLy}</td>
                                        <td class="num-cancel">${item.donHuy}</td>
                                        <td style="font-weight:600;">${item.soLuongSanPham}</td>
                                        <td><span class="txt-gold"><fmt:formatNumber value="${item.doanhThu}" type="number"/>đ</span></td>
                                        <td>
                                            <span class="share-bar"><span style="width:${item.tyLeDon}%;"></span></span><fmt:formatNumber value="${item.tyLeDon}" maxFractionDigits="1"/>%
                                        </td>
                                    </tr>
                                </c:forEach>
                                <c:if test="${empty listDoi}">
                                    <tr>
                                        <td colspan="8" style="padding:50px; color:#7d7a70; font-style:italic; border-bottom:none;">
                                            <i class="fa-solid fa-folder-open" style="font-size:24px; color:#8a6a1c; margin-bottom:10px; display:block;"></i>
                                            Không có đơn hàng nào trong khoảng thời gian này.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                            <c:if test="${not empty listDoi}">
                                <tfoot>
                                    <tr>
                                        <td class="left">TỔNG CỘNG</td>
                                        <td>${tongDon}</td>
                                        <td>${tongThanhCong}</td>
                                        <td>${tongDangXuLy}</td>
                                        <td>${tongHuy}</td>
                                        <td>${tongSanPham}</td>
                                        <td colspan="2"></td>
                                    </tr>
                                </tfoot>
                            </c:if>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <c:if test="${coDuLieuBieuDo}">
        <script>
            var teamLabels = ${chartLabelsJson};
            var dataOk = ${chartThanhCongJson};
            var dataWait = ${chartDangXuLyJson};
            var dataCancel = ${chartHuyJson};

            function waitForChartJsAndDraw(retriesLeft) {
                if (typeof Chart !== 'undefined') {
                    drawTeamChart();
                    return;
                }
                if (retriesLeft <= 0) {
                    console.error('Không thể tải thư viện Chart.js.');
                    return;
                }
                setTimeout(function () {
                    waitForChartJsAndDraw(retriesLeft - 1);
                }, 200);
            }

            function drawTeamChart() {
                var wrap = document.querySelector('#teamChart').parentNode;
                wrap.style.height = Math.max(320, teamLabels.length * 42 + 90) + 'px';
                var ctx = document.getElementById('teamChart').getContext('2d');
                Chart.defaults.font.family = getComputedStyle(document.body).fontFamily;
                new Chart(ctx, {
                    type: 'bar',
                    data: {
                        labels: teamLabels,
                        datasets: [
                            { label: 'Thành công', data: dataOk, backgroundColor: '#2f7d4a', borderRadius: 3 },
                            { label: 'Đang xử lý', data: dataWait, backgroundColor: '#c9a24b', borderRadius: 3 },
                            { label: 'Đã hủy', data: dataCancel, backgroundColor: '#b3261e', borderRadius: 3 }
                        ]
                    },
                    options: {
                        indexAxis: 'y',
                        responsive: true,
                        maintainAspectRatio: false,
                        interaction: { mode: 'index', intersect: false },
                        plugins: {
                            legend: { position: 'bottom', labels: { color: '#4b473d', usePointStyle: true } },
                            tooltip: {
                                backgroundColor: '#121212',
                                titleColor: '#c9a24b',
                                bodyColor: '#ffffff',
                                borderColor: 'rgba(201,162,75,0.4)',
                                borderWidth: 1,
                                padding: 12,
                                callbacks: {
                                    footer: function (items) {
                                        var t = 0;
                                        items.forEach(function (it) { t += it.parsed.x; });
                                        return 'Tổng: ' + t + ' đơn';
                                    }
                                }
                            }
                        },
                        scales: {
                            x: {
                                stacked: true,
                                beginAtZero: true,
                                ticks: { color: '#7d7a70', precision: 0, font: { size: 11 } },
                                grid: { color: 'rgba(201,162,75,0.12)' }
                            },
                            y: {
                                stacked: true,
                                ticks: { color: '#1c1b18', font: { size: 12, weight: '600' } },
                                grid: { display: false }
                            }
                        }
                    }
                });
            }

            waitForChartJsAndDraw(25);
        </script>
        </c:if>
    </body>
</html>

