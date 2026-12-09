<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Top sản phẩm yêu thích</title>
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
    </head>
    <body>
        <div class="header">           
            <div class="title-page">Top sản phẩm yêu thích</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>
        
        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="topyeuthich"/></jsp:include>
        
        <div class="container">
            <h1>Top Sản Phẩm Yêu Thích</h1>
            <p class="rule-note"><i class="fa-solid fa-star"></i> Khách <b>nhận hàng xong</b> sẽ chấm sao cho sản phẩm. Sản phẩm được khách chấm <b>5 sao</b> thì được đẩy lên Top; càng nhiều lượt 5 sao càng đứng cao (bằng nhau thì xét điểm trung bình, rồi số lượng đã bán). Chấm 1-4 sao thì không vào Top. Sản phẩm ghim luôn đứng đầu.</p>
            <div class="title-line"></div>

            <c:if test="${not empty sessionScope.success}">
                <div style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <c:remove var="success" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div style="color:#b3261e; background:rgba(231, 76, 60, 0.05); border:1px solid rgba(231, 76, 60, 0.4); padding:14px 20px; margin-bottom:24px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <c:remove var="error" scope="session"/>
            </c:if>

            <div class="stat-row">
                <div class="stat"><div class="n"><c:out value="${tongDanhGia}"/></div><div class="l">Tổng lượt đánh giá</div></div>
                <div class="stat"><div class="n"><c:out value="${tong5Sao}"/> <span style="font-size:18px;">&#9733;</span></div><div class="l">Tổng lượt chấm 5 sao</div></div>
                <div class="stat"><div class="n"><c:out value="${soSpCo5Sao}"/></div><div class="l">Sản phẩm đã có 5 sao (đủ vào Top)</div></div>
                <div class="stat"><div class="n"><c:out value="${tongLuot}"/></div><div class="l">Tổng lượt yêu thích</div></div>
                <div class="stat"><div class="n"><c:out value="${soTaiKhoan}"/></div><div class="l">Tài khoản có yêu thích</div></div>
                <div class="stat"><div class="n"><c:out value="${topHienThi}"/></div><div class="l">Vị trí Top hiển thị ở trang chủ</div></div>
            </div>

            <%-- Chỉnh số áo hiển thị ở mục Top trang chủ --%>
            <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST" class="search-form">
                <input type="hidden" name="action" value="capnhatso">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                <div class="form-group">
                    <label>Số áo hiển thị ở mục Top trang chủ (1 - <c:out value="${topToiDa}"/>)</label>
                    <input type="number" name="so" min="1" max="${topToiDa}" value="${topHienThi}" required style="width:140px;">
                </div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-floppy-disk"></i> Lưu</button>
            </form>

            <%-- Ghim thêm sản phẩm (kể cả sản phẩm chưa có đánh giá 5 sao nào) --%>
            <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST" class="admin-form">
                <input type="hidden" name="action" value="ghim">
                <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                <div class="form-group">
                    <label>Sản phẩm cần ghim lên Top:</label>
                    <select name="magoc" required>
                        <option value="">-- Chọn sản phẩm --</option>
                        <c:forEach var="u" items="${dsUngVien}">
                            <option value="<c:out value='${u.magoc}'/>"><c:out value="${u.tensanpham}"/> (<c:out value="${u.magoc}"/>) - <c:out value="${u.danhmuc}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Thứ tự ghim (số nhỏ đứng trước):</label>
                    <input type="number" name="thutu" min="1" max="999" value="1" required>
                </div>
                <div class="btn-group">
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-thumbtack"></i> Ghim lên Top</button>
                </div>
            </form>

            <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="GET" class="search-form">
                <div class="form-group">
                    <label>Tìm kiếm</label>
                    <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Tên hoặc mã sản phẩm...">
                </div>
                <div class="form-group">
                    <label>Danh mục</label>
                    <select name="danhmuc" style="padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; font-size:13.5px;">
                        <option value="">Tất cả</option>
                        <option value="Áo ĐTQG" ${danhmucChon == 'Áo ĐTQG' ? 'selected' : ''}>Áo ĐTQG</option>
                        <option value="Áo CLB" ${danhmucChon == 'Áo CLB' ? 'selected' : ''}>Áo CLB</option>
                        <option value="Áo Retro ĐTQG &amp; CLB" ${danhmucChon == 'Áo Retro ĐTQG & CLB' ? 'selected' : ''}>Áo Retro ĐTQG &amp; CLB</option>
                    </select>
                </div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
            </form>

            <div class="table-container">
                <table>
                    <thead>
                        <tr><th>Hạng</th><th>Ảnh</th><th>Sản phẩm</th><th>Danh mục</th><th>Giá</th><th>Tồn kho</th><th>Lượt 5 sao</th><th>Đánh giá TB</th><th>Đã bán</th><th>Lượt yêu thích</th><th>Trạng thái Top</th><th>Chức năng</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="t" items="${dsTop}">
                            <tr>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.hang > 0}"><span class="rank ${t.hang == 1 ? 'r1' : ''}">#${t.hang}</span></c:when>
                                        <c:otherwise>-</c:otherwise>
                                    </c:choose>
                                </td>
                                <td><img class="thumb-sm" src="${pageContext.request.contextPath}/image/<c:out value='${not empty t.hinhanh ? t.hinhanh : "default-prod.png"}'/>" alt=""></td>
                                <td style="text-align:left;"><div class="sp-name"><c:out value="${t.tensanpham}"/></div><div class="sp-code">Mã gốc: <c:out value="${t.magoc}"/></div></td>
                                <td><c:out value="${t.danhmuc}"/></td>
                                <td><fmt:formatNumber value="${t.giasanpham}" type="number" groupingUsed="true"/>đ</td>
                                <td>${t.tongsoluong}</td>
                                <td><span class="rate-pt">${t.so5Sao}</span> <span class="stars" style="--p:100%;font-size:13px;">&#9733;</span></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.soDanhGia > 0}">
                                            <span class="stars" style="--p:${t.phanTramSao}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span><br>
                                            <span class="rate-pt">${t.diemText}</span> <span class="rate-n">(${t.soDanhGia} đánh giá)</span>
                                        </c:when>
                                        <c:otherwise><span class="rate-n">Chưa có đánh giá</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>${t.daBan}</td>
                                <td><span class="love-n">&#9829; ${t.soluotyeuthich}</span></td>
                                <td>
                                    <c:if test="${t.trongTop}"><span class="badge badge-top">Đang hiện ở trang chủ</span><br></c:if>
                                    <c:if test="${t.ghim}"><span class="badge badge-pin">Đã ghim - thứ tự ${t.thutu}</span><br></c:if>
                                    <c:if test="${t.an}"><span class="badge badge-hide">Đã ẩn khỏi Top</span><br></c:if>
                                    <c:if test="${t.trangthai == '0'}"><span class="badge badge-muted">Ngừng bán - không xếp hạng</span><br></c:if>
                                    <c:if test="${not t.trongTop and not t.an and t.trangthai != '0'}"><span class="badge badge-muted">Ngoài Top</span></c:if>
                                </td>
                                <td>
                                    <div class="act">
                                        <c:choose>
                                            <c:when test="${t.ghim}">
                                                <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST">
                                                    <input type="hidden" name="action" value="datthutu">
                                                    <input type="hidden" name="magoc" value="<c:out value='${t.magoc}'/>">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                                                    <input type="number" name="thutu" min="1" max="999" value="${t.thutu}" title="Thứ tự ghim">
                                                    <button type="submit" class="btn-update">Lưu</button>
                                                </form>
                                                <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST">
                                                    <input type="hidden" name="action" value="boghim">
                                                    <input type="hidden" name="magoc" value="<c:out value='${t.magoc}'/>">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                                                    <button type="submit" class="btn-update btn-wide">Bỏ ghim</button>
                                                </form>
                                            </c:when>
                                            <c:when test="${not t.an}">
                                                <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST">
                                                    <input type="hidden" name="action" value="ghim">
                                                    <input type="hidden" name="magoc" value="<c:out value='${t.magoc}'/>">
                                                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                                    <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                                                    <input type="number" name="thutu" min="1" max="999" value="1" title="Thứ tự ghim">
                                                    <button type="submit" class="btn-update">Ghim</button>
                                                </form>
                                            </c:when>
                                        </c:choose>
                                        <form action="${pageContext.request.contextPath}/quanlytopyeuthich" method="POST">
                                            <input type="hidden" name="magoc" value="<c:out value='${t.magoc}'/>">
                                            <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                            <input type="hidden" name="danhmuc" value="<c:out value='${danhmucChon}'/>">
                                            <c:choose>
                                                <c:when test="${t.an}">
                                                    <button type="submit" name="action" value="hien" class="btn-mokhoa btn-wide">Hiện lại</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <button type="submit" name="action" value="an" class="btn-xoa btn-wide"
                                                            onclick="return confirm('Ẩn sản phẩm này khỏi mục Top ở trang chủ?')">Ẩn</button>
                                                </c:otherwise>
                                            </c:choose>
                                            <c:if test="${t.ghim or t.an}">
                                                <button type="submit" name="action" value="datlai" class="btn-update btn-wide"
                                                        title="Xóa ghim/ẩn, xếp hạng tự động theo lượt chấm 5 sao">Đặt lại</button>
                                            </c:if>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsTop}">
                            <tr><td colspan="12" class="empty-row">Chưa có sản phẩm nào được khách chấm 5 sao hoặc được ghim.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </body>
</html>
