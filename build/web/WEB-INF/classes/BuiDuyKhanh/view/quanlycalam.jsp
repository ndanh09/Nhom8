<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<fmt:setLocale value="vi_VN"/>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý ca làm nhân viên bán hàng</title>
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
            .container h1 { font-family:'Playfair Display', serif; font-size:32px; font-weight:700; letter-spacing:1px; text-transform:uppercase; background:none; -webkit-background-clip:text; -webkit-text-fill-color:#0d0d0e; margin-bottom:8px; }
            .title-line { height:2px; background:linear-gradient(90deg, #c9a24b, rgba(201,162,75,0.1)); margin-bottom:30px; border-radius:2px; }
            
            h2.section-title { font-family:'Playfair Display', serif; font-size:20px; color:#8a6a1c; margin:35px 0 15px; display:flex; align-items:center; gap:10px; }
            h2.section-title:first-of-type { margin-top:0; }

            .quy-tac-box { background:rgba(201,162,75,0.06); border:1px solid rgba(201,162,75,0.4); border-radius:12px; padding:18px 22px; margin-bottom:26px; font-size:13px; color:#1c1b18; line-height:1.7; box-shadow:0 4px 15px rgba(40,30,0,0.14); }
            .quy-tac-box strong { color:#8a6a1c; }

            form.filter-form { background-color:#f2efe4; padding:22px 28px; border:2px solid #c9a24b; border-radius:12px; display:flex; align-items:flex-end; gap:20px; margin-bottom:30px; flex-wrap:wrap; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .form-group { display:flex; flex-direction:column; gap:6px; }
            form label { font-weight:600; color:#7d7a70; font-size:12px; text-transform:uppercase; letter-spacing:0.5px; }
            form select, form input { padding:11px 15px; background-color:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; color:#1c1b18; outline:none; font-family:'Inter', sans-serif; font-size:13.5px; transition:all 0.3s ease; }
            form select:focus, form input:focus { border-color:#c9a24b; box-shadow:0 0 0 3px rgba(201,162,75,0.15); background-color:#ebe6d6; }
            
            .btn-action { padding:12px 24px; font-size:12.5px; font-weight:700; text-transform:uppercase; cursor:pointer; border-radius:8px; transition:all 0.3s ease; letter-spacing:0.5px; border:none; }
            .btn-them { background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; box-shadow:0 4px 15px rgba(201,162,75,0.3); }
            .btn-them:hover { opacity:0.9; transform:translateY(-2px); box-shadow:0 6px 20px rgba(201,162,75,0.4); }

            .btn-chot { background:rgba(56, 189, 248, 0.1); border:1px solid rgba(56, 189, 248, 0.4); color:#1f5fa8; padding:6px 14px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-chot:hover { background:#38bdf8; color:#1c1b18; box-shadow:0 0 10px rgba(56, 189, 248, 0.4); }

            .btn-thanhtoan { background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); color:#2f7d4a; padding:6px 14px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-thanhtoan:hover { background:#2f7d4a; color:#1c1b18; box-shadow:0 0 10px rgba(34, 197, 94, 0.4); }

            .badge-chuachot { color:#7d7a70; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(157, 157, 157, 0.1); border:1px solid rgba(157, 157, 157, 0.4); padding:4px 10px; border-radius:20px; }
            .badge-chuathanhtoan { color:#f59e0b; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(245, 158, 11, 0.1); border:1px solid rgba(245, 158, 11, 0.4); padding:4px 10px; border-radius:20px; }
            .badge-dathanhtoan { color:#2f7d4a; font-weight:700; font-size:11px; text-transform:uppercase; background:rgba(34, 197, 94, 0.1); border:1px solid rgba(34, 197, 94, 0.4); padding:4px 10px; border-radius:20px; }

            .table-container { background-color:#f2efe4; border:2px solid #c9a24b; border-radius:12px; overflow:hidden; overflow-x:auto; box-shadow:0 8px 30px rgba(40,30,0,0.14); margin-bottom:40px; }
            table { width:100%; border-collapse:collapse; }
            table th { background-color:#0d0d0e; color:#c9a24b; padding:15px 18px; text-transform:uppercase; font-size:11.5px; letter-spacing:0.5px; border-bottom:2px solid #c9a24b; border-right:1px solid rgba(201,162,75,0.2); white-space:nowrap; }
            table th:last-child { border-right:none; }
            table td { padding:15px 18px; text-align:center; color:#1c1b18; font-size:13px; border-bottom:1px solid rgba(201,162,75,0.2); border-right:1px solid rgba(201,162,75,0.15); vertical-align:middle; white-space:nowrap; }
            table td:last-child { border-right:none; }
            table tr:last-child td { border-bottom:none; }
            table tr:hover { background-color:rgba(201,162,75,0.03); }

            .txt-gold { color:#8a6a1c; font-weight:700; }
            .empty-row td { color:#6f6f6f; padding:24px; font-style:italic; }
        
            /* Tab chuyển giữa lương vận chuyển / lương nhân viên bán hàng */
            .tabs { display:flex; gap:10px; margin-bottom:26px; flex-wrap:wrap; }
            .tabs a.tab { display:inline-flex; align-items:center; gap:8px; padding:11px 22px; border-radius:8px; text-decoration:none; font-size:12.5px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#8a6a1c; background:#f2efe4; border:1px solid rgba(201,162,75,0.5); transition:all 0.25s ease; }
            .tabs a.tab:hover { background:rgba(201,162,75,0.15); }
            .tabs a.tab.active { background:linear-gradient(135deg, #c9a24b, #8a6a1c); color:#000000; border-color:#c9a24b; box-shadow:0 4px 15px rgba(201,162,75,0.3); }
            .warn-box { color:#8a5a00; background:rgba(245,158,11,0.08); border:1px solid rgba(245,158,11,0.5); padding:14px 20px; margin-bottom:26px; font-size:13.5px; line-height:1.7; border-radius:8px; }
            .sel-nv { min-width:230px; }
            .btn-luu { background:rgba(201,162,75,0.12); border:1px solid rgba(201,162,75,0.5); color:#8a6a1c; padding:7px 16px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; transition:all 0.2s ease; }
            .btn-luu:hover { background:#c9a24b; color:#000000; }
            .form-gan { display:flex; align-items:center; justify-content:center; gap:10px; margin:0; }
        

            /* ===== Trang quản lý ca làm ===== */
            .form-them-ca { background-color:#f2efe4; padding:22px 28px; border:2px solid #c9a24b; border-radius:12px; margin-bottom:30px; box-shadow:0 8px 30px rgba(40,30,0,0.14); }
            .grid-them { display:grid; grid-template-columns:repeat(auto-fit, minmax(190px, 1fr)); gap:16px; margin-bottom:16px; }
            .thu-box { display:flex; gap:8px; flex-wrap:wrap; }
            .thu-box label { display:inline-flex; align-items:center; gap:6px; text-transform:none; font-size:13px; font-weight:600; color:#1c1b18; background:#ebe6d6; border:1px solid rgba(201,162,75,0.4); border-radius:8px; padding:8px 12px; cursor:pointer; letter-spacing:0; }
            .thu-box input { padding:0; width:auto; accent-color:#8a6a1c; }
            .hint { font-size:12px; color:#7d7a70; line-height:1.5; margin-top:4px; }
            .week-nav { display:flex; align-items:center; gap:10px; flex-wrap:wrap; margin-bottom:18px; }
            .week-nav a.nav-btn { display:inline-flex; align-items:center; gap:6px; padding:9px 16px; border-radius:8px; text-decoration:none; font-size:12px; font-weight:700; text-transform:uppercase; color:#8a6a1c; background:#f2efe4; border:1px solid rgba(201,162,75,0.5); }
            .week-nav a.nav-btn:hover { background:rgba(201,162,75,0.15); }
            .week-nav .range { font-family:'Playfair Display', serif; font-size:18px; font-weight:700; color:#0d0d0e; padding:0 8px; }
            .inp-gio { width:112px; padding:8px 10px !important; }
            .inp-ngay { width:150px; padding:8px 10px !important; }
            .inp-phut { width:70px; padding:8px 8px !important; text-align:center; }
            .row-actions { display:flex; align-items:center; justify-content:center; gap:6px; flex-wrap:wrap; margin:0; }
            .btn-them-gio { background:rgba(34,197,94,0.1); border:1px solid rgba(34,197,94,0.4); color:#2f7d4a; padding:6px 10px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; }
            .btn-them-gio:hover { background:#2f7d4a; color:#fff; }
            .btn-bot-gio { background:rgba(245,158,11,0.1); border:1px solid rgba(245,158,11,0.5); color:#8a5a00; padding:6px 10px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; }
            .btn-bot-gio:hover { background:#f59e0b; color:#000; }
            .btn-xoa { background:rgba(239,68,68,0.08); border:1px solid rgba(239,68,68,0.4); color:#b3261e; padding:6px 10px; font-size:11.5px; font-weight:700; border-radius:6px; cursor:pointer; }
            .btn-xoa:hover { background:#b3261e; color:#fff; }
            .bd { font-weight:700; font-size:11px; text-transform:uppercase; padding:4px 10px; border-radius:20px; border:1px solid; display:inline-block; }
            .bd-dunggio { color:#2f7d4a; background:rgba(34,197,94,0.1); border-color:rgba(34,197,94,0.4); }
            .bd-muon { color:#b3261e; background:rgba(239,68,68,0.08); border-color:rgba(239,68,68,0.4); }
            .bd-chocham { color:#8a5a00; background:rgba(245,158,11,0.1); border-color:rgba(245,158,11,0.5); }
            .bd-chuaden { color:#7d7a70; background:rgba(157,157,157,0.1); border-color:rgba(157,157,157,0.4); }
            .bd-vang { color:#fff; background:#b3261e; border-color:#b3261e; }
            .tien-phat { color:#b3261e; font-weight:700; }
            tr.ngay-hom-nay td { background:rgba(201,162,75,0.12); }
            .stat-row { display:flex; gap:14px; flex-wrap:wrap; margin-bottom:26px; }
            .stat { flex:1; min-width:180px; background:#f2efe4; border:1px solid rgba(201,162,75,0.5); border-radius:12px; padding:16px 20px; }
            .stat .v { font-family:'Playfair Display', serif; font-size:24px; font-weight:700; color:#8a6a1c; }
            .stat .l { font-size:11.5px; text-transform:uppercase; letter-spacing:0.5px; color:#7d7a70; font-weight:600; }

/* LODI: chữ trong ô chọn luôn đọc được, nền dịu mắt */
select option,select optgroup{background:#f2efe4;color:#1c1b18}
input,select,textarea{color:#1c1b18}
input::placeholder,textarea::placeholder{color:#8f8b7d}
</style>
    </head>
    <body>
        <div class="header">
            <div class="title-page">Quản lý ca làm</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="calam"/></jsp:include>

                <div class="container">
            <h1>Quản Lý Ca Làm</h1>
            <div class="title-line"></div>

            <c:if test="${not empty sessionScope.success}">
                <div style="color:#2f7d4a; background:rgba(46, 204, 113, 0.05); border:1px solid rgba(46, 204, 113, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span>
                </div>
                <% session.removeAttribute("success"); %>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div style="color:#b3261e; background:rgba(239, 68, 68, 0.05); border:1px solid rgba(239, 68, 68, 0.4); padding:14px 20px; margin-bottom:30px; font-size:14px; display:flex; align-items:center; gap:10px; border-radius:8px;">
                    <i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span>
                </div>
                <% session.removeAttribute("error"); %>
            </c:if>

            <c:if test="${thieuMigration}">
                <div class="warn-box">
                    <i class="fa-solid fa-triangle-exclamation"></i> Chưa có bảng/cột dữ liệu cho phần ca làm.
                    Hãy chạy file <strong>migration_calam_chamcong.sql</strong> (thư mục BuiDuyKhanh/khac) trên database <strong>datn</strong> rồi tải lại trang.
                </div>
            </c:if>

            <div class="quy-tac-box">
                <i class="fa-solid fa-circle-info"></i> <strong>Cách hoạt động:</strong>
                admin chia ca (ngày + giờ) cho từng nhân viên bán hàng và có thể <strong>sửa giờ, thêm giờ, bớt giờ</strong> bất kỳ lúc nào.
                Khi nhân viên <strong>đăng nhập trong ca</strong>, hệ thống tự <strong>chấm công</strong> (ghi giờ vào).
                <strong>Cứ muộn đủ ${buocPhut} phút bị phạt <fmt:formatNumber value="${tienPhatMoiBuoc}" pattern="#,###"/>đ</strong>
                (muộn 30–59 phút = 50.000đ, 60–89 phút = 100.000đ…; muộn dưới 30 phút chỉ ghi nhận, chưa phạt).
                Tiền phạt được cộng dồn vào tài khoản nhân viên trong tháng và <strong>trừ vào lương khi chốt lương tháng</strong>
                (xem <a href="${pageContext.request.contextPath}/luongnhanvienbanhang" style="color:#8a6a1c;font-weight:700;">Quản lý nhân sự và lương</a>).
                Ca đã qua giờ kết thúc mà chưa đăng nhập được ghi là <strong>Vắng</strong>.
            </div>

            <c:if test="${!thieuMigration}">

            <h2 class="section-title"><i class="fa-solid fa-calendar-plus"></i> Chia ca mới</h2>
            <form action="${pageContext.request.contextPath}/quanlycalam" method="POST" class="form-them-ca">
                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="them">
                <input type="hidden" name="ngayXem" value="${ngayXem}">
                <input type="hidden" name="emailLoc" value="<c:out value='${emailLoc}'/>">
                <div class="grid-them">
                    <div class="form-group">
                        <label>Nhân viên:</label>
                        <select name="email" required>
                            <option value="">— Chọn nhân viên —</option>
                            <c:forEach var="nv" items="${dsNhanVien}">
                                <option value="<c:out value='${nv.email}'/>"><c:out value="${nv.hoten}"/> (<c:out value="${nv.email}"/>)</option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Từ ngày:</label>
                        <input type="date" name="tungay" value="${ngayXem}" required>
                    </div>
                    <div class="form-group">
                        <label>Đến ngày:</label>
                        <input type="date" name="denngay" value="${ngayXem}">
                    </div>
                    <div class="form-group">
                        <label>Giờ bắt đầu:</label>
                        <input type="time" name="giobatdau" value="08:00" required>
                    </div>
                    <div class="form-group">
                        <label>Giờ kết thúc:</label>
                        <input type="time" name="gioketthuc" value="12:00" required>
                    </div>
                    <div class="form-group">
                        <label>Ghi chú:</label>
                        <input type="text" name="ghichu" maxlength="200" placeholder="VD: Ca sáng">
                    </div>
                </div>
                <div class="form-group" style="margin-bottom:18px;">
                    <label>Chỉ chia vào các thứ (bỏ trống = tất cả các ngày trong khoảng):</label>
                    <div class="thu-box">
                        <label><input type="checkbox" name="thu" value="1"> Thứ 2</label>
                        <label><input type="checkbox" name="thu" value="2"> Thứ 3</label>
                        <label><input type="checkbox" name="thu" value="3"> Thứ 4</label>
                        <label><input type="checkbox" name="thu" value="4"> Thứ 5</label>
                        <label><input type="checkbox" name="thu" value="5"> Thứ 6</label>
                        <label><input type="checkbox" name="thu" value="6"> Thứ 7</label>
                        <label><input type="checkbox" name="thu" value="7"> Chủ nhật</label>
                    </div>
                    <span class="hint">Một nhân viên có thể có nhiều ca trong ngày (VD ca sáng + ca chiều) miễn là không trùng giờ. Ca không được qua nửa đêm.</span>
                </div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-plus"></i> Chia ca</button>
            </form>

            <h2 class="section-title"><i class="fa-solid fa-calendar-week"></i> Lịch ca và chấm công theo tuần</h2>

            <div class="week-nav">
                <a class="nav-btn" href="${pageContext.request.contextPath}/quanlycalam?ngay=${tuanTruoc}<c:if test='${not empty emailLoc}'>&email=<c:out value='${emailLoc}'/></c:if>"><i class="fa-solid fa-chevron-left"></i> Tuần trước</a>
                <span class="range"><fmt:formatDate value="${tuanTu}" pattern="dd/MM/yyyy"/> – <fmt:formatDate value="${tuanDen}" pattern="dd/MM/yyyy"/></span>
                <a class="nav-btn" href="${pageContext.request.contextPath}/quanlycalam?ngay=${tuanSau}<c:if test='${not empty emailLoc}'>&email=<c:out value='${emailLoc}'/></c:if>">Tuần sau <i class="fa-solid fa-chevron-right"></i></a>
                <a class="nav-btn" href="${pageContext.request.contextPath}/quanlycalam<c:if test='${not empty emailLoc}'>?email=<c:out value='${emailLoc}'/></c:if>"><i class="fa-solid fa-calendar-day"></i> Tuần này</a>
            </div>

            <form action="${pageContext.request.contextPath}/quanlycalam" method="GET" class="filter-form">
                <div class="form-group">
                    <label>Xem tuần chứa ngày:</label>
                    <input type="date" name="ngay" value="${ngayXem}">
                </div>
                <div class="form-group">
                    <label>Nhân viên:</label>
                    <select name="email" class="sel-nv">
                        <option value="">— Tất cả nhân viên —</option>
                        <c:forEach var="nv" items="${dsNhanVien}">
                            <option value="<c:out value='${nv.email}'/>" ${nv.email == emailLoc ? 'selected' : ''}><c:out value="${nv.hoten}"/> (<c:out value="${nv.email}"/>)</option>
                        </c:forEach>
                    </select>
                </div>
                <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Xem</button>
            </form>

            <c:set var="soCaTuan" value="0"/>
            <c:set var="soMuonTuan" value="0"/>
            <c:set var="phatTuan" value="0"/>
            <c:forEach var="ca" items="${dsCa}">
                <c:set var="soCaTuan" value="${soCaTuan + 1}"/>
                <c:if test="${ca.phutmuon > 0}"><c:set var="soMuonTuan" value="${soMuonTuan + 1}"/></c:if>
                <c:set var="phatTuan" value="${phatTuan + ca.tienphat}"/>
            </c:forEach>
            <div class="stat-row">
                <div class="stat"><div class="v">${soCaTuan}</div><div class="l">Ca trong tuần</div></div>
                <div class="stat"><div class="v">${soMuonTuan}</div><div class="l">Ca đi muộn</div></div>
                <div class="stat"><div class="v tien-phat"><fmt:formatNumber value="${phatTuan}" pattern="#,###"/>đ</div><div class="l">Tiền phạt trong tuần</div></div>
            </div>

            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Nhân viên</th>
                            <th>Ngày</th>
                            <th>Giờ làm (sửa giờ)</th>
                            <th>Thời lượng</th>
                            <th>Chấm công</th>
                            <th>Giờ vào</th>
                            <th>Muộn</th>
                            <th>Phạt</th>
                            <th>Thêm / bớt giờ</th>
                            <th></th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="ca" items="${dsCa}">
                            <tr class="${ca.ngayStr == homNay ? 'ngay-hom-nay' : ''}">
                                <td style="text-align:left;">
                                    <c:out value="${ca.hoten}"/><br><strong class="txt-gold"><c:out value="${ca.email}"/></strong>
                                    <c:if test="${not empty ca.ghichu}"><br><span class="hint"><c:out value="${ca.ghichu}"/></span></c:if>
                                </td>
                                <td><fmt:formatDate value="${ca.ngay}" pattern="EEE dd/MM/yyyy"/></td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/quanlycalam" method="POST" class="row-actions">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                        <input type="hidden" name="action" value="sua">
                                        <input type="hidden" name="macalam" value="${ca.macalam}">
                                        <input type="hidden" name="ngayXem" value="${ngayXem}">
                                        <input type="hidden" name="emailLoc" value="<c:out value='${emailLoc}'/>">
                                        <input type="date" name="ngay" value="${ca.ngayStr}" class="inp-ngay" ${ca.daChamCong ? 'readonly title="Ca đã chấm công nên không đổi ngày"' : ''}>
                                        <input type="time" name="giobatdau" value="${ca.batDauStr}" class="inp-gio" required>
                                        <span>–</span>
                                        <input type="time" name="gioketthuc" value="${ca.ketThucStr}" class="inp-gio" required>
                                        <button type="submit" class="btn-luu">Lưu</button>
                                    </form>
                                </td>
                                <td>${ca.thoiLuongStr}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${ca.trangThaiCc == 'DUNGGIO'}"><span class="bd bd-dunggio">Đúng giờ</span></c:when>
                                        <c:when test="${ca.trangThaiCc == 'MUON'}"><span class="bd bd-muon">Đi muộn</span></c:when>
                                        <c:when test="${ca.trangThaiCc == 'CHOCHAM'}"><span class="bd bd-chocham">Chờ chấm công</span></c:when>
                                        <c:when test="${ca.trangThaiCc == 'VANG'}"><span class="bd bd-vang">Vắng</span></c:when>
                                        <c:otherwise><span class="bd bd-chuaden">Chưa đến ca</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td><c:choose><c:when test="${ca.daChamCong}"><fmt:formatDate value="${ca.giovao}" pattern="HH:mm:ss"/></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                                <td><c:choose><c:when test="${ca.phutmuon > 0}">${ca.phutmuon} phút</c:when><c:otherwise>—</c:otherwise></c:choose></td>
                                <td><c:choose><c:when test="${ca.tienphat > 0}"><span class="tien-phat">-<fmt:formatNumber value="${ca.tienphat}" pattern="#,###"/>đ</span></c:when><c:otherwise>—</c:otherwise></c:choose></td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/quanlycalam" method="POST" class="row-actions">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                        <input type="hidden" name="macalam" value="${ca.macalam}">
                                        <input type="hidden" name="ngayXem" value="${ngayXem}">
                                        <input type="hidden" name="emailLoc" value="<c:out value='${emailLoc}'/>">
                                        <input type="number" name="phut" value="30" min="1" max="720" step="1" class="inp-phut" title="Số phút"> <span class="hint">phút</span>
                                        <button type="submit" name="action" value="themgio" class="btn-them-gio" title="Dời giờ kết thúc muộn hơn"><i class="fa-solid fa-plus"></i> Thêm</button>
                                        <button type="submit" name="action" value="botgio" class="btn-bot-gio" title="Dời giờ kết thúc sớm hơn"><i class="fa-solid fa-minus"></i> Bớt</button>
                                    </form>
                                </td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/quanlycalam" method="POST" class="row-actions">
                                        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                        <input type="hidden" name="action" value="xoa">
                                        <input type="hidden" name="macalam" value="${ca.macalam}">
                                        <input type="hidden" name="ngayXem" value="${ngayXem}">
                                        <input type="hidden" name="emailLoc" value="<c:out value='${emailLoc}'/>">
                                        <button type="submit" class="btn-xoa"
                                                onclick="return confirm('Xóa ca này? Nếu ca đã chấm công thì tiền phạt của ca cũng bị xóa theo.')"><i class="fa-solid fa-trash"></i></button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsCa}">
                            <tr class="empty-row"><td colspan="10">Chưa có ca làm nào trong tuần này.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <h2 class="section-title"><i class="fa-solid fa-hand-holding-dollar"></i> Tổng hợp chấm công và tiền phạt — tháng ${thang}/${nam}</h2>
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>Nhân viên</th>
                            <th>Số ca</th>
                            <th>Đã chấm công</th>
                            <th>Số lần đi muộn</th>
                            <th>Tổng phút muộn</th>
                            <th>Vắng</th>
                            <th>Tiền phạt (trừ vào lương)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="t" items="${tongHop}">
                            <tr>
                                <td style="text-align:left;"><c:out value="${t.hoten}"/><br><strong class="txt-gold"><c:out value="${t.email}"/></strong></td>
                                <td>${t.soCa}</td>
                                <td>${t.soDaChamCong}</td>
                                <td>${t.soLanMuon}</td>
                                <td>${t.tongPhutMuon}</td>
                                <td>${t.soVang}</td>
                                <td><c:choose><c:when test="${t.tongPhat > 0}"><span class="tien-phat">-<fmt:formatNumber value="${t.tongPhat}" pattern="#,###"/>đ</span></c:when><c:otherwise>0đ</c:otherwise></c:choose></td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty tongHop}">
                            <tr class="empty-row"><td colspan="7">Chưa có nhân viên bán hàng nào.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
            <p class="hint" style="margin-top:-24px;">Số liệu tháng theo ngày đang xem. Tiền phạt được trừ vào lương khi admin chốt lương tại
                <a href="${pageContext.request.contextPath}/luongnhanvienbanhang?thang=${thang}&nam=${nam}" style="color:#8a6a1c;font-weight:700;">Lương nhân viên bán hàng tháng ${thang}/${nam}</a>.
                Tháng đã chốt lương thì không đổi được ca của tháng đó.</p>

            </c:if>
        </div>
    </body>
</html>
