<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Báo cáo font chữ &amp; mẫu in</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <style>
            * { margin:0; padding:0; box-sizing:border-box; font-family:'Inter', sans-serif; }
            body { background-color:#e7e2d2; color:#1c1b18; display:flex; flex-direction:column; min-height:100vh; position:relative; -webkit-font-smoothing:antialiased; }
            
            body::before { content:""; position:fixed; top:0; left:0; width:100%; height:100%; background-image:#ffffff; background-size:60px 60px; z-index:0; pointer-events:none; }

            .header { background:#0d0d0e; padding:0 35px; display:flex; justify-content:space-between; align-items:center; position:fixed; top:0; left:0; width:100%; height:70px; z-index:1000; border-bottom:2px solid #c9a24b; box-shadow:0 4px 25px rgba(0, 0, 0, 0.4); }
            .header .title-page { color:#ead594; font-family:'Playfair Display', serif; font-size:22px; font-weight:700; letter-spacing:2px; text-transform:uppercase; text-shadow:none; }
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
            .container h1 { font-family:'Playfair Display', serif; font-size:32px; font-weight:700; letter-spacing:1px; text-transform:uppercase; background:none; -webkit-background-clip:text; -webkit-text-fill-color:#0d0d0e; margin-bottom:8px; }
            .title-line { height:2px; background:linear-gradient(90deg, #c9a24b, rgba(201,162,75,0.1)); margin-bottom:30px; border-radius:2px; }

            form.admin-form { background-color:#f2efe4; padding:28px; border:2px solid #c9a24b; border-radius:12px; display:grid; grid-template-columns:1fr 1fr; gap:20px; margin-bottom:35px; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .form-group { display:flex; flex-direction:column; gap:6px; }
            form.admin-form label { font-weight:600; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:0.5px; }
            form.admin-form input, form.admin-form select { width:100%; padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:'Inter', sans-serif; font-size:13.5px; transition:all 0.3s ease; }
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
            .search-form input { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:'Inter', sans-serif; font-size:13.5px; width:280px; }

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
            .stat .n { font-family:'Playfair Display', serif; font-size:30px; font-weight:700; color:#8a6a1c; }
            .stat .l { font-size:12px; text-transform:uppercase; letter-spacing:0.5px; color:#7d7a70; font-weight:600; }
            .thumb-sm { width:56px; height:56px; object-fit:cover; border-radius:8px; border:1px solid rgba(201,162,75,0.4); background:#ebe6d6; }
            .rank { font-family:'Playfair Display', serif; font-size:20px; font-weight:700; color:#8a6a1c; }
            .rank.r1 { color:#b3261e; }
            .sp-name { font-weight:700; color:#1c1b18; }
            .sp-code { font-size:11.5px; color:#7d7a70; }
            .love-n { font-weight:700; color:#b3261e; }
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
            /* Dải sao đánh giá: --p = % sao tô vàng (4.7 sao -> 94%) */
            .stars { --p:0%; display:inline-block; font-size:17px; line-height:1; letter-spacing:2px; color:transparent; background:linear-gradient(90deg,#d9a21b var(--p),#d8d3c4 var(--p)); -webkit-background-clip:text; background-clip:text; -webkit-text-fill-color:transparent; vertical-align:middle; }
            .rate-pt { font-weight:700; color:#8a6a1c; font-size:15px; }
            .rate-n { font-size:11.5px; color:#7d7a70; }
            .rule-note { margin:-18px 0 24px; font-size:13px; color:#7d7a70; }
            .panel-title { font-family:'Playfair Display', serif; font-size:22px; font-weight:700; margin:34px 0 14px; color:#0d0d0e; }
            .row-selected { background-color:rgba(201,162,75,0.15) !important; }
            .check-inline { display:flex; align-items:center; gap:8px; font-size:13px; color:#1c1b18; padding-bottom:10px; }
            .check-inline input { width:auto !important; }
</style>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baocaomau.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-baocaofont.css">
    </head>
    <body>
        <c:set var="ctx" value="${pageContext.request.contextPath}"/>
        <div class="header">
            <div class="title-page">Báo cáo font chữ &amp; mẫu in</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Quản trị viên
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="baocaofont"/></jsp:include>

        <div class="container">
            <h1>Báo cáo mẫu áo &amp; font chữ dùng nhiều nhất</h1>
            <p class="bc-note"><i class="fa-solid fa-circle-info"></i> Chỉ tính các <b>đơn hàng thật có in tên / số</b> của khách. <b>Số áo đặt in</b> tính mọi đơn trừ đơn đã hủy / hoàn trả; <b>đã nhận hàng</b> và <b>doanh thu</b> chỉ tính các áo khách <b>đã nhận</b> (cùng cách tính với trang doanh thu). Font, màu và tên kiểu in lấy đúng lúc khách đặt nên admin sửa kiểu in sau này không làm lệch số liệu cũ.</p>
            <div class="title-line"></div>

            <div class="tabs-print">
                <a href="${ctx}/quanlyinan?tab=donin"><i class="fa-solid fa-list-check"></i> Đơn in theo yêu cầu</a>
                <a href="${ctx}/quanlyinan?tab=kieu"><i class="fa-solid fa-palette"></i> Danh sách thiết kế</a>
                <a href="${ctx}/baocaofontin" class="on"><i class="fa-solid fa-chart-column"></i> Báo cáo font &amp; mẫu in</a>
            </div>

            <c:if test="${not empty loi}">
                <div class="bf-loi"><i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${loi}"/></span></div>
            </c:if>

            <form action="${ctx}/baocaofontin" method="GET" class="bc-filter">
                <input type="hidden" name="sapxep" value="<c:out value='${sapxep}'/>">
                <div class="form-group">
                    <label>Từ ngày (ngày mua)</label>
                    <input type="date" name="tuNgay" value="<c:out value='${tuNgay}'/>">
                </div>
                <div class="form-group">
                    <label>Đến ngày</label>
                    <input type="date" name="denNgay" value="<c:out value='${denNgay}'/>">
                </div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-filter"></i> Xem báo cáo</button>
                <a href="${ctx}/baocaofontin?sapxep=<c:out value='${sapxep}'/>" class="btn-action btn-sua" style="text-decoration:none;">Xóa lọc</a>
            </form>

            <c:if test="${empty loi and not empty kq}">
                <c:url var="urlSoLuong" value="/baocaofontin">
                    <c:param name="sapxep" value="soluong"/>
                    <c:param name="tuNgay" value="${tuNgay}"/>
                    <c:param name="denNgay" value="${denNgay}"/>
                </c:url>
                <c:url var="urlDaBan" value="/baocaofontin">
                    <c:param name="sapxep" value="daban"/>
                    <c:param name="tuNgay" value="${tuNgay}"/>
                    <c:param name="denNgay" value="${denNgay}"/>
                </c:url>
                <c:url var="urlDoanhThu" value="/baocaofontin">
                    <c:param name="sapxep" value="doanhthu"/>
                    <c:param name="tuNgay" value="${tuNgay}"/>
                    <c:param name="denNgay" value="${denNgay}"/>
                </c:url>
                <div class="bc-tabs">
                    <a class="bc-tab ${sapxep == 'soluong' ? 'on' : ''}" href="${urlSoLuong}"><i class="fa-solid fa-boxes-stacked"></i> Theo số áo đặt in</a>
                    <a class="bc-tab ${sapxep == 'daban' ? 'on' : ''}" href="${urlDaBan}"><i class="fa-solid fa-circle-check"></i> Theo đã nhận hàng</a>
                    <a class="bc-tab ${sapxep == 'doanhthu' ? 'on' : ''}" href="${urlDoanhThu}"><i class="fa-solid fa-sack-dollar"></i> Theo doanh thu</a>
                </div>

                <c:choose>
                    <c:when test="${not kq.coDuLieu}">
                        <div class="bf-empty"><i class="fa-solid fa-shirt"></i> Chưa có đơn in tên / số nào trong khoảng ngày này
                            <c:if test="${kq.tongSoAoHuy > 0}"> (có <fmt:formatNumber value="${kq.tongSoAoHuy}" type="number"/> áo thuộc đơn đã hủy / hoàn trả, không được tính)</c:if>.
                        </div>
                    </c:when>
                    <c:otherwise>
                        <c:set var="top" value="${kq.fontDungNhieuNhat}"/>
                        <div class="bf-top">
                            <div class="bf-top-label"><i class="fa-solid fa-trophy"></i> Font chữ được sử dụng nhiều nhất</div>
                            <div class="bf-top-body">
                                <span class="bf-chip big">
                                    <span class="bf-sample fb-${top.fontKey}">LODI 10</span>
                                </span>
                                <div>
                                    <div class="bf-top-name"><c:out value="${top.tenFont}"/></div>
                                    <div class="bf-top-sub">
                                        <b><fmt:formatNumber value="${top.soAoDat}" type="number"/></b> áo đặt in
                                        (<fmt:formatNumber value="${top.tyTrongSoAo}" maxFractionDigits="1"/>% tổng số áo in)
                                        · đã nhận hàng <b><fmt:formatNumber value="${top.soAoDaBan}" type="number"/></b> áo
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="stat-row">
                            <div class="stat"><div class="n"><fmt:formatNumber value="${kq.tongSoAoDat}" type="number"/></div><div class="l">Tổng số áo đặt in</div></div>
                            <div class="stat"><div class="n"><fmt:formatNumber value="${kq.tongSoAoDaBan}" type="number"/></div><div class="l">Đã in &amp; khách đã nhận</div></div>
                            <div class="stat"><div class="n"><fmt:formatNumber value="${kq.tongDoanhThu}" type="number"/>đ</div><div class="l">Doanh thu (đã nhận hàng)</div></div>
                            <div class="stat"><div class="n"><fmt:formatNumber value="${kq.tongDoanhThuPhiIn}" type="number"/>đ</div><div class="l">Trong đó phí in</div></div>
                            <div class="stat"><div class="n"><fmt:formatNumber value="${kq.tongSoAoHuy}" type="number"/></div><div class="l">Áo hủy / hoàn trả (không tính)</div></div>
                        </div>

                        <%-- ============ BẢNG 1: FONT CHỮ ============ --%>
                        <h2 class="bf-section"><i class="fa-solid fa-font"></i> Font chữ được dùng nhiều nhất</h2>
                        <p class="bf-hint">Mỗi dòng là một font khách đã chọn khi đặt in.</p>
                        <div class="bc-tablewrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Hạng</th><th>Font chữ</th><th>Chữ mẫu</th><th>Số áo đặt in</th><th>Đã nhận hàng</th>
                                        <th>Doanh thu</th><th>Phí in thu được</th><th>Tỷ trọng</th>
                                        <th><c:choose><c:when test="${sapxep == 'doanhthu'}">Biểu đồ doanh thu</c:when><c:when test="${sapxep == 'daban'}">Biểu đồ đã nhận hàng</c:when><c:otherwise>Biểu đồ số áo đặt in</c:otherwise></c:choose></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="f" items="${kq.dsFont}" varStatus="st">
                                        <tr>
                                            <td><span class="bc-rank ${st.index == 0 ? 'r1' : ''}">${st.index + 1}</span></td>
                                            <td class="bf-left"><div class="bc-name"><c:out value="${f.tenFont}"/></div><div class="bc-code"><c:out value="${f.phu}"/></div></td>
                                            <td><span class="bf-chip"><span class="bf-sample fb-${f.fontKey}">LODI 10</span></span></td>
                                            <td class="bc-qty"><fmt:formatNumber value="${f.soAoDat}" type="number"/></td>
                                            <td><fmt:formatNumber value="${f.soAoDaBan}" type="number"/></td>
                                            <td class="bc-money"><fmt:formatNumber value="${f.doanhThu}" type="number"/>đ</td>
                                            <td><fmt:formatNumber value="${f.doanhThuPhiIn}" type="number"/>đ</td>
                                            <td class="bc-share"><fmt:formatNumber value="${f.tyTrongSoAo}" maxFractionDigits="1"/>%</td>
                                            <td class="bc-barwrap"><div class="bc-bar ${sapxep == 'doanhthu' ? '' : 'qty'}"><span style="width:${f.phanTramThanh}%"></span></div></td>
                                        </tr>
                                    </c:forEach>
                                    <tr class="bc-total">
                                        <td colspan="3" style="text-align:right;">TỔNG CỘNG</td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDat}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDaBan}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongDoanhThu}" type="number"/>đ</td>
                                        <td><fmt:formatNumber value="${kq.tongDoanhThuPhiIn}" type="number"/>đ</td>
                                        <td colspan="2"></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>

                        <%-- ============ BẢNG 2: KIỂU IN (MẪU IN) ============ --%>
                        <h2 class="bf-section"><i class="fa-solid fa-palette"></i> Kiểu in (mẫu in) được chọn nhiều nhất</h2>
                        <p class="bf-hint">Một kiểu in = tên kiểu + màu chữ + font, đúng như lúc khách đặt.</p>
                        <div class="bc-tablewrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Hạng</th><th>Kiểu in</th><th>Font</th><th>Chữ mẫu</th><th>Số áo đặt in</th><th>Đã nhận hàng</th>
                                        <th>Doanh thu</th><th>Tỷ trọng</th><th>Biểu đồ</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="k" items="${kq.dsKieu}" varStatus="st">
                                        <tr>
                                            <td><span class="bc-rank ${st.index == 0 ? 'r1' : ''}">${st.index + 1}</span></td>
                                            <td class="bf-left">
                                                <c:if test="${not empty k.mau}"><span class="bf-swatch" style="background:${k.mau}"></span></c:if>
                                                <span class="bc-name" style="display:inline;"><c:out value="${k.ten}"/></span>
                                                <c:if test="${not empty k.mau}"><div class="bc-code"><c:out value="${k.mau}"/></div></c:if>
                                            </td>
                                            <td><c:out value="${k.tenFont}"/></td>
                                            <td><span class="bf-chip"><span class="bf-sample fb-${k.fontKey}" <c:if test="${not empty k.mau}">style="color:${k.mau}"</c:if>>LODI 10</span></span></td>
                                            <td class="bc-qty"><fmt:formatNumber value="${k.soAoDat}" type="number"/></td>
                                            <td><fmt:formatNumber value="${k.soAoDaBan}" type="number"/></td>
                                            <td class="bc-money"><fmt:formatNumber value="${k.doanhThu}" type="number"/>đ</td>
                                            <td class="bc-share"><fmt:formatNumber value="${k.tyTrongSoAo}" maxFractionDigits="1"/>%</td>
                                            <td class="bc-barwrap"><div class="bc-bar ${sapxep == 'doanhthu' ? '' : 'qty'}"><span style="width:${k.phanTramThanh}%"></span></div></td>
                                        </tr>
                                    </c:forEach>
                                    <tr class="bc-total">
                                        <td colspan="4" style="text-align:right;">TỔNG CỘNG</td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDat}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDaBan}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongDoanhThu}" type="number"/>đ</td>
                                        <td colspan="2"></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>

                        <%-- ============ BẢNG 3: MẪU ÁO ============ --%>
                        <h2 class="bf-section"><i class="fa-solid fa-shirt"></i> Mẫu áo được đặt in nhiều nhất</h2>
                        <p class="bf-hint">Mỗi dòng là một mẫu áo (gộp mọi size), kèm font khách hay chọn nhất cho mẫu áo đó.</p>
                        <div class="bc-tablewrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Hạng</th><th>Ảnh</th><th>Mẫu áo</th><th>Font dùng nhiều nhất</th><th>Số áo đặt in</th><th>Đã nhận hàng</th>
                                        <th>Doanh thu</th><th>Tỷ trọng</th><th>Biểu đồ</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="m" items="${kq.dsMauAo}" varStatus="st">
                                        <tr>
                                            <td><span class="bc-rank ${st.index == 0 ? 'r1' : ''}">${st.index + 1}</span></td>
                                            <td><img class="thumb-sm" src="${ctx}/image/<c:out value='${not empty m.hinhanh ? m.hinhanh : "default.png"}'/>" alt=""></td>
                                            <td class="bf-left"><div class="bc-name"><c:out value="${m.ten}"/></div><div class="bc-code"><c:out value="${m.phu}"/></div></td>
                                            <td><c:out value="${m.fontPhoBien}"/><div class="bc-code"><fmt:formatNumber value="${m.soAoFontPhoBien}" type="number"/>/<fmt:formatNumber value="${m.soAoDat}" type="number"/> áo</div></td>
                                            <td class="bc-qty"><fmt:formatNumber value="${m.soAoDat}" type="number"/></td>
                                            <td><fmt:formatNumber value="${m.soAoDaBan}" type="number"/></td>
                                            <td class="bc-money"><fmt:formatNumber value="${m.doanhThu}" type="number"/>đ</td>
                                            <td class="bc-share"><fmt:formatNumber value="${m.tyTrongSoAo}" maxFractionDigits="1"/>%</td>
                                            <td class="bc-barwrap"><div class="bc-bar ${sapxep == 'doanhthu' ? '' : 'qty'}"><span style="width:${m.phanTramThanh}%"></span></div></td>
                                        </tr>
                                    </c:forEach>
                                    <tr class="bc-total">
                                        <td colspan="4" style="text-align:right;">TỔNG CỘNG</td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDat}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongSoAoDaBan}" type="number"/></td>
                                        <td><fmt:formatNumber value="${kq.tongDoanhThu}" type="number"/>đ</td>
                                        <td colspan="2"></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <p class="bf-hint" style="margin-top:14px;"><i class="fa-solid fa-scale-balanced"></i> Đối chiếu: cả 3 bảng cùng tổng <b><fmt:formatNumber value="${kq.tongSoAoDat}" type="number"/></b> áo đặt in, <b><fmt:formatNumber value="${kq.tongSoAoDaBan}" type="number"/></b> áo đã nhận hàng. Các áo của đơn đã hủy / hoàn trả không nằm trong xếp hạng.</p>
                    </c:otherwise>
                </c:choose>
            </c:if>
        </div>
    </body>
</html>
