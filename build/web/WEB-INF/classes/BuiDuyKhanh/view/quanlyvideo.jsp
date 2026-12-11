<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Video giới thiệu</title>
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

            /* ===== Quản lý bài đăng ===== */
            form.admin-form textarea.noidung { min-height:230px; line-height:1.6; }
            .noi-hien-thi { border:1px solid rgba(201,162,75,0.45); border-radius:10px; padding:16px 18px; background:#ebe6d6; display:flex; flex-direction:column; gap:12px; }
            .noi-hien-thi .nht-tieu-de { font-weight:700; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:.5px; }
            .noi-hien-thi .check-row label { text-transform:none; font-size:13.5px; color:#1c1b18; font-weight:600; letter-spacing:0; }
            .sp-picker { border-top:1px dashed rgba(201,162,75,0.5); padding-top:12px; }
            .sp-picker .sp-tools { display:flex; gap:10px; align-items:center; flex-wrap:wrap; margin:8px 0; }
            .sp-picker .sp-tools input[type=search] { flex:1; min-width:200px; padding:9px 13px; background:#f2efe4; border:1px solid rgba(201,162,75,0.4); border-radius:8px; font-size:13px; outline:none; }
            .sp-picker .sp-tools input[type=search]:focus { border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15); }
            .sp-count { font-size:12.5px; font-weight:700; color:#8a6a1c; white-space:nowrap; }
            .sp-clear { background:transparent; border:1px solid rgba(201,162,75,0.6); color:#8a6a1c; font-size:11.5px; font-weight:700; border-radius:6px; padding:6px 12px; cursor:pointer; }
            .sp-clear:hover { background:#c9a24b; color:#000; }
            .sp-list { max-height:230px; overflow-y:auto; background:#f2efe4; border:1px solid rgba(201,162,75,0.4); border-radius:8px; padding:6px 10px; display:grid; grid-template-columns:1fr 1fr; gap:2px 16px; }
            .sp-list label.sp-opt { display:flex; align-items:center; gap:8px; padding:6px 4px; font-size:13px; font-weight:500; color:#1c1b18; text-transform:none; letter-spacing:0; cursor:pointer; border-radius:6px; }
            .sp-list label.sp-opt:hover { background:rgba(201,162,75,0.12); }
            .sp-list label.sp-opt input { width:auto !important; }
            .sp-list .sp-none { grid-column:span 2; color:#6f6f6f; font-style:italic; padding:10px 4px; font-size:13px; }
            .badge-noi { display:inline-block; font-size:11px; font-weight:700; padding:3px 9px; border-radius:20px; border:1px solid rgba(201,162,75,0.6); color:#8a6a1c; background:rgba(201,162,75,0.1); margin:2px; white-space:nowrap; }
            .badge-noi.none { border-color:rgba(0,0,0,0.2); color:#6f6f6f; background:transparent; font-style:italic; font-weight:600; }
            .badge-nhap { color:#8a6a1c; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(201,162,75,0.12); border:1px solid rgba(201,162,75,0.6); padding:4px 10px; border-radius:20px; }
</style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Video giới thiệu</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="video"/></jsp:include>

        <div class="container">
            <h1>Video Giới Thiệu Sản Phẩm</h1>
            <div class="title-line"></div>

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

            <%-- ban = bài đang sửa, hoặc nội dung vừa nhập bị lỗi (id = 0 -> vẫn là form THÊM nhưng giữ lại chữ đã gõ) --%>
            <c:set var="ban" value="${vdSua}"/>
            <c:set var="coBan" value="${not empty ban}"/>
            <c:set var="laSua" value="${coBan and ban.id > 0}"/>
            <h2 class="section-title">
                <i class="fa-solid ${laSua ? 'fa-pen-to-square' : 'fa-plus'}"></i>
                <c:choose>
                    <c:when test="${laSua}">Sửa video #${ban.id}</c:when>
                    <c:otherwise>Thêm video mới</c:otherwise>
                </c:choose>
            </h2>
            <form action="${pageContext.request.contextPath}/quanlyvideo" method="POST" class="admin-form" enctype="multipart/form-data">
                <c:if test="${laSua}"><input type="hidden" name="id" value="${ban.id}"></c:if>

                <div class="form-group full">
                    <label>Tiêu đề video (bắt buộc):</label>
                    <input type="text" name="tieude" maxlength="200" required value="<c:out value='${ban.tieude}'/>" placeholder="VD: Áo đấu Real Madrid sân nhà 2026-27 có gì mới?">
                </div>
                <div class="form-group full">
                    <label>Mô tả ngắn (hiện trên thẻ video và dưới video, có thể để trống):</label>
                    <textarea name="mota" maxlength="500" placeholder="Tối đa 500 ký tự."><c:out value='${ban.mota}'/></textarea>
                </div>
                <div class="form-group full">
                    <label>Nguồn video (bắt buộc):</label>
                    <div class="noi-hien-thi">
                        <div class="form-group check-row">
                            <input type="radio" id="loaiYt" name="loai" value="youtube" ${(not coBan or ban.loai == 'youtube') ? 'checked' : ''}>
                            <label for="loaiYt"><i class="fa-brands fa-youtube"></i> Link YouTube</label>
                        </div>
                        <div class="form-group check-row">
                            <input type="radio" id="loaiFile" name="loai" value="file" ${(coBan and ban.loai == 'file') ? 'checked' : ''}>
                            <label for="loaiFile"><i class="fa-solid fa-film"></i> Tải file video lên</label>
                        </div>
                    </div>
                    <c:set var="ytLink" value=""/>
                    <c:if test="${coBan and ban.loai == 'youtube' and not empty ban.nguon}"><c:set var="ytLink" value="https://www.youtube.com/watch?v=${ban.nguon}"/></c:if>
                    <div id="nguonYt" style="margin-top:10px;">
                        <input type="text" name="youtube" maxlength="200" placeholder="Dán link YouTube, VD: https://www.youtube.com/watch?v=... hoặc https://youtu.be/..." value="<c:out value='${ytLink}'/>">
                    </div>
                    <div id="nguonFile" style="margin-top:10px;">
                        <input type="file" name="videofile" accept="video/mp4,video/webm,video/ogg,.mp4,.webm,.ogv">
                        <c:if test="${laSua and ban.loai == 'file'}"><div class="banner-sub">Đang dùng file: <b><c:out value="${ban.nguon}"/></b> - chọn file mới nếu muốn thay.</div></c:if>
                        <div class="banner-sub">Định dạng mp4 (H.264), webm hoặc ogv; tối đa 200MB.</div>
                    </div>
                </div>
                <div class="form-group full">
                    <label>Ảnh bìa (không bắt buộc)<c:if test="${laSua and not empty ban.hinhanh}"> - chọn ảnh mới nếu muốn thay</c:if>:</label>
                    <input type="file" name="hinhanh" accept="image/*">
                    <c:if test="${coBan and not empty ban.hinhanh}">
                        <div style="margin-top:8px;"><img class="anh-hien-tai" src="${pageContext.request.contextPath}/image/${ban.hinhanh}" alt="Ảnh hiện tại"></div>
                        <div class="form-group check-row" style="margin-top:8px;">
                            <input type="checkbox" id="xoaanh" name="xoaanh">
                            <label for="xoaanh">Bỏ ảnh bìa này (video sẽ không có ảnh bìa)</label>
                        </div>
                    </c:if>
                    <div class="banner-sub">Nên dùng ảnh ngang tỉ lệ khoảng 16:9; tối đa 10MB. Video YouTube không có ảnh bìa sẽ dùng ảnh thu nhỏ của YouTube; video file không có ảnh bìa sẽ hiện khung LODI.</div>
                </div>

                <div class="form-group">
                    <label>Thứ tự (số nhỏ hiện trước):</label>
                    <input type="number" name="thutu" value="${coBan ? ban.thutu : 0}" min="0" max="9999">
                </div>
                <div class="form-group check-row" style="align-self:end;">
                    <input type="checkbox" id="dang" name="dang" ${(not coBan or ban.dang) ? 'checked' : ''}>
                    <label for="dang">Đăng video ngay (bỏ tick = lưu nháp, khách chưa thấy)</label>
                </div>

                <div class="form-group full">
                    <label>Chọn nơi hiển thị (tick nơi nào thì video hiện ở nơi đó, không tick gì cũng được):</label>
                    <div class="noi-hien-thi">
                        <div class="form-group check-row">
                            <input type="checkbox" id="hienTrangChu" name="hienTrangChu" ${coBan and ban.hienTrangChu ? 'checked' : ''}>
                            <label for="hienTrangChu"><i class="fa-solid fa-house"></i> Hiện ở trang chủ</label>
                        </div>
                        <div class="form-group check-row">
                            <input type="checkbox" id="hienSanPham" name="hienSanPham" ${coBan and ban.hienSanPham ? 'checked' : ''}>
                            <label for="hienSanPham"><i class="fa-solid fa-shirt"></i> Hiện ở trang sản phẩm</label>
                        </div>
                        <div class="sp-picker">
                            <div class="nht-tieu-de"><i class="fa-solid fa-tag"></i> Gắn vào sản phẩm cụ thể (hiện ở trang chi tiết của sản phẩm đó, mọi size)</div>
                            <div class="sp-tools">
                                <input type="search" id="spTim" placeholder="Tìm sản phẩm theo tên..." autocomplete="off">
                                <span class="sp-count" id="spDem">Đã chọn 0 sản phẩm</span>
                                <button type="button" class="sp-clear" id="spBoChon">Bỏ chọn hết</button>
                            </div>
                            <div class="sp-list" id="spList">
                                <c:forEach var="ten" items="${dsTenSanPham}">
                                    <label class="sp-opt" data-ten="<c:out value='${fn:toLowerCase(ten)}'/>">
                                        <input type="checkbox" name="sanpham" value="<c:out value='${ten}'/>" ${coBan and ban.isGanSanPham(ten) ? 'checked' : ''}>
                                        <span><c:out value="${ten}"/></span>
                                    </label>
                                </c:forEach>
                                <c:if test="${empty dsTenSanPham}"><div class="sp-none">Chưa có sản phẩm nào để gắn.</div></c:if>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="btn-group">
                    <c:choose>
                        <c:when test="${laSua}">
                            <button type="submit" name="action" value="sua" class="btn-action btn-them">Lưu thay đổi</button>
                            <a href="${pageContext.request.contextPath}/quanlyvideo" class="btn-action" style="text-decoration:none;color:#8a6a1c;border:1px solid rgba(201,162,75,0.6);">Hủy sửa</a>
                        </c:when>
                        <c:otherwise>
                            <button type="submit" name="action" value="them" class="btn-action btn-them">Thêm video</button>
                        </c:otherwise>
                    </c:choose>
                </div>
            </form>
            <p class="ghi-chu-nho">Khách chỉ thấy video đã đăng. Trang chủ / trang sản phẩm hiện tối đa 6 video (theo thứ tự rồi video mới nhất) đã chọn nơi hiển thị; trang chi tiết sản phẩm hiện các video được gắn cho sản phẩm đó. Video không chọn nơi nào vẫn xem được qua đường dẫn /video?id=... và trong trang Video (/video).</p>

            <h2 class="section-title"><i class="fa-solid fa-circle-play"></i> Danh sách video (${dsVideo.size()})</h2>
            <div class="tab-loc">
                <a href="${pageContext.request.contextPath}/quanlyvideo" class="${empty locVd ? 'on' : ''}">Tất cả</a>
                <a href="${pageContext.request.contextPath}/quanlyvideo?loc=TRANGCHU" class="${locVd == 'TRANGCHU' ? 'on' : ''}">Trang chủ</a>
                <a href="${pageContext.request.contextPath}/quanlyvideo?loc=SANPHAM" class="${locVd == 'SANPHAM' ? 'on' : ''}">Trang sản phẩm</a>
                <a href="${pageContext.request.contextPath}/quanlyvideo?loc=GANSP" class="${locVd == 'GANSP' ? 'on' : ''}">Gắn sản phẩm</a>
                <a href="${pageContext.request.contextPath}/quanlyvideo?loc=NHAP" class="${locVd == 'NHAP' ? 'on' : ''}">Nháp</a>
            </div>
            <div class="table-container">
                <table>
                    <thead>
                        <tr><th>Ảnh</th><th>Nội dung</th><th>Hiển thị ở</th><th>Thứ tự</th><th>Trạng thái</th><th>Chức năng</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="b" items="${dsVideo}">
                            <tr>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.coAnh}"><a href="${pageContext.request.contextPath}/image/${b.hinhanh}" target="_blank"><img class="banner-thumb" src="${pageContext.request.contextPath}/image/${b.hinhanh}" alt="Ảnh bìa"></a></c:when>
                                        <c:when test="${b.youtube}"><img class="banner-thumb" src="${b.youtubeThumb}" alt="YouTube" referrerpolicy="no-referrer"></c:when>
                                        <c:otherwise><span class="banner-sub">Video file</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td style="text-align:left; max-width:340px;">
                                    <strong><c:out value="${b.tieude}"/></strong> <span class="badge-noi"><c:out value="${b.youtube ? 'YouTube' : 'File'}"/></span>
                                    <div class="banner-sub"><c:out value="${b.motaHienThi}"/></div>
                                    <div class="banner-sub">Tạo <fmt:formatDate value="${b.ngaytao}" pattern="dd/MM/yyyy HH:mm"/></div>
                                </td>
                                <td>
                                    <c:if test="${b.hienTrangChu}"><span class="badge-noi">Trang chủ</span></c:if>
                                    <c:if test="${b.hienSanPham}"><span class="badge-noi">Trang sản phẩm</span></c:if>
                                    <c:if test="${b.soSanPham > 0}"><span class="badge-noi">${b.soSanPham} sản phẩm</span></c:if>
                                    <c:if test="${not b.hienTrangChu and not b.hienSanPham and b.soSanPham == 0}"><span class="badge-noi none">Chưa chọn nơi nào</span></c:if>
                                </td>
                                <td>${b.thutu}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.dang}"><span class="badge-hoatdong">Đã đăng</span></c:when>
                                        <c:otherwise><span class="badge-nhap">Nháp</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="act-cell">
                                        <a href="${pageContext.request.contextPath}/video?id=${b.id}" target="_blank" class="btn-save">Xem</a>
                                        <a href="${pageContext.request.contextPath}/quanlyvideo?action=edit&id=${b.id}&loc=${locVd}" class="btn-save">Sửa</a>
                                        <form action="${pageContext.request.contextPath}/quanlyvideo" method="POST">
                                            <input type="hidden" name="id" value="${b.id}">
                                            <c:choose>
                                                <c:when test="${b.dang}"><button type="submit" name="action" value="go" class="btn-khoa">Gỡ về nháp</button></c:when>
                                                <c:otherwise><button type="submit" name="action" value="dang" class="btn-mokhoa">Đăng video</button></c:otherwise>
                                            </c:choose>
                                        </form>
                                        <form action="${pageContext.request.contextPath}/quanlyvideo" method="POST" onsubmit="return confirm('Xóa hẳn video này? Muốn giữ lại thì hãy dùng nút Gỡ về nháp.');">
                                            <input type="hidden" name="id" value="${b.id}">
                                            <button type="submit" name="action" value="xoa" class="btn-khoa">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsVideo}">
                            <tr class="empty-row"><td colspan="6">Chưa có video nào.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <script>
            // Ô chọn sản phẩm: lọc theo tên (không phân biệt hoa thường / dấu), đếm số đã chọn, bỏ chọn hết
            (function () {
                var tim = document.getElementById('spTim');
                var dem = document.getElementById('spDem');
                var list = document.getElementById('spList');
                var bo = document.getElementById('spBoChon');
                if (!tim || !list) { return; }
                var opts = [].slice.call(list.querySelectorAll('label.sp-opt'));
                function boDau(s) { return (s || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd').toLowerCase(); }
                function capNhatDem() {
                    var n = list.querySelectorAll('input[type=checkbox]:checked').length;
                    dem.textContent = 'Đã chọn ' + n + ' sản phẩm';
                }
                tim.addEventListener('input', function () {
                    var kw = boDau(tim.value.trim());
                    opts.forEach(function (o) {
                        o.style.display = boDau(o.getAttribute('data-ten')).indexOf(kw) === -1 ? 'none' : '';
                    });
                });
                list.addEventListener('change', capNhatDem);
                bo.addEventListener('click', function () {
                    [].forEach.call(list.querySelectorAll('input[type=checkbox]'), function (c) { c.checked = false; });
                    capNhatDem();
                });
                capNhatDem();
            })();
        </script>
        <script>
            // Chọn nguồn video: Link YouTube hoặc Tải file lên (chỉ hiện ô nhập tương ứng)
            (function () {
                var yt = document.getElementById('loaiYt'), fl = document.getElementById('loaiFile');
                var a = document.getElementById('nguonYt'), b = document.getElementById('nguonFile');
                if (!yt || !fl) { return; }
                function doi() { a.style.display = yt.checked ? '' : 'none'; b.style.display = fl.checked ? '' : 'none'; }
                yt.addEventListener('change', doi); fl.addEventListener('change', doi); doi();
            })();
        </script>
    </body>
</html>
