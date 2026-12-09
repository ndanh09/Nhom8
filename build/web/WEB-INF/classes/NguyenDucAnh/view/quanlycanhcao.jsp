<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Tài khoản vi phạm</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-vipham.css">
    </head>
    <body>
        <div class="header">
            <div class="title-page">Tài khoản vi phạm</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="canhcao"/></jsp:include>


        <div class="container">
            <h1>Tài Khoản Bị Cảnh Cáo &amp; Khóa Do Vi Phạm</h1>
            <div class="title-line"></div>

            <div class="tabs-nav">
                <a href="${pageContext.request.contextPath}/quanlybaocaodanhgia"><i class="fa-solid fa-flag"></i> Báo cáo đánh giá</a>
                <a href="${pageContext.request.contextPath}/quanlycanhcao" class="on"><i class="fa-solid fa-user-lock"></i> Tài khoản vi phạm</a>
            </div>
            <c:if test="${not empty sessionScope.success}">
                <div class="alert-ok"><i class="fa-solid fa-circle-check"></i> <span><c:out value="${sessionScope.success}"/></span></div>
                <c:remove var="success" scope="session"/>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div class="alert-err"><i class="fa-solid fa-circle-exclamation"></i> <span><c:out value="${sessionScope.error}"/></span></div>
                <c:remove var="error" scope="session"/>
            </c:if>
            <c:if test="${chuaCaiDat}">
                <div class="alert-warn"><i class="fa-solid fa-triangle-exclamation"></i> <b>Database chưa được cập nhật.</b>
                    Hãy chạy file <code>migration_baocao_danhgia.sql</code> (hoặc PHẦN 21 trong <code>datn_final_gop.sql</code>) trên database <code>datn</code>, rồi tải lại trang. Các chức năng cũ của website vẫn hoạt động bình thường.</div>
            </c:if>

            <c:set var="cp" value="${pageContext.request.contextPath}"/>
            <div class="stat-row">
                <div class="stat"><div class="n">${tkTaiKhoan}</div><div class="l">Tài khoản có vi phạm</div></div>
                <div class="stat amber"><div class="n">${tkDangCanhCao}</div><div class="l">Đang bị cảnh cáo (chưa khóa)</div></div>
                <div class="stat red"><div class="n">${tkDaKhoa}</div><div class="l">Đang bị khóa</div></div>
                <div class="stat"><div class="n">${tkLuotCanhCao}</div><div class="l">Tổng lượt cảnh cáo đã ghi</div></div>
            </div>

            <form action="${cp}/quanlycanhcao" method="GET" class="filter-form">
                <div class="form-group">
                    <label>Tìm kiếm</label>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Tên, email hoặc số điện thoại...">
                </div>
                <div class="form-group">
                    <label>Hiển thị</label>
                    <select name="loc">
                        <option value="" ${empty loc ? 'selected' : ''}>Tất cả tài khoản có vi phạm</option>
                        <option value="canhcao" ${loc == 'canhcao' ? 'selected' : ''}>Đang bị cảnh cáo (chưa khóa)</option>
                        <option value="khoa" ${loc == 'khoa' ? 'selected' : ''}>Đang bị khóa</option>
                    </select>
                </div>
                <div class="filter-actions">
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
                    <a class="link-reset" href="${cp}/quanlycanhcao">Xóa lọc</a>
                </div>
            </form>

            <p class="result-info">Tìm thấy <b>${tongKetQua}</b> tài khoản &middot; Trang <b>${trang}</b> / <b>${tongTrang}</b></p>

            <div class="table-container">
                <table>
                    <thead>
                        <tr><th>Khách hàng</th><th>Số điện thoại</th><th>Cảnh cáo hiện tại</th><th>Tổng lượt vi phạm</th><th>Vi phạm gần nhất</th><th>Trạng thái</th><th>Thao tác</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="t" items="${dsTaiKhoan}">
                            <tr>
                                <td class="cell-left">
                                    <div class="sp-name"><c:out value="${empty t.hoTen ? '(chưa cập nhật)' : t.hoTen}"/></div>
                                    <div class="sp-code"><c:out value="${t.email}"/></div>
                                </td>
                                <td><c:out value="${empty t.soDienThoai ? '-' : t.soDienThoai}"/></td>
                                <td><span class="warn-dots"><c:forEach var="k" begin="1" end="${toiDaCanhCao}"><i class="${k <= t.soCanhCao ? (t.soCanhCao >= toiDaCanhCao ? 'max' : 'on') : ''}"></i></c:forEach></span><span class="warn-txt ${t.soCanhCao >= toiDaCanhCao ? 'danger' : ''}">${t.soCanhCao}/${toiDaCanhCao}</span></td>
                                <td>${t.tongLanViPham}</td>
                                <td><c:choose><c:when test="${not empty t.lanViPhamGanNhat}"><fmt:formatDate value="${t.lanViPhamGanNhat}" pattern="dd/MM/yyyy HH:mm"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${t.daKhoa}"><span class="badge badge-lock">Đã khóa</span><c:if test="${not empty t.ngayKhoa}"><div class="sp-code" style="margin-top:4px;"><fmt:formatDate value="${t.ngayKhoa}" pattern="dd/MM/yyyy HH:mm"/></div></c:if></c:when>
                                        <c:otherwise><span class="badge badge-active">Đang hoạt động</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="act">
                                        <c:url var="uHoSo" value="/quanlycanhcao"><c:param name="action" value="chitiet"/><c:param name="email" value="${t.email}"/><c:param name="quaylai" value="${queryTrang}"/></c:url>
                                        <a class="btn-view" href="${uHoSo}">Lịch sử vi phạm</a>
                                        <c:if test="${t.daKhoa}">
                                            <form action="${cp}/quanlycanhcao" method="POST">
                                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                                                <input type="hidden" name="action" value="mokhoa">
                                                <input type="hidden" name="email" value="<c:out value='${t.email}'/>">
                                                <input type="hidden" name="quaylai" value="<c:out value='${queryTrang}'/>">
                                                <button type="submit" class="btn-small btn-show" onclick="return confirm('Mở khóa tài khoản này? Số lần cảnh cáo sẽ được đặt lại về 0 (lịch sử vi phạm vẫn được giữ).');">Mở khóa</button>
                                            </form>
                                        </c:if>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsTaiKhoan}">
                            <tr><td colspan="7" class="empty-row">Chưa có tài khoản nào bị cảnh cáo hoặc khóa do vi phạm.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <c:if test="${tongTrang > 1}">
                <div class="pager">
                    <c:choose>
                        <c:when test="${trang > 1}">
                            <c:url var="uTruoc" value="/quanlycanhcao"><c:param name="q" value="${q}"/><c:param name="loc" value="${loc}"/><c:param name="trang" value="${trang - 1}"/></c:url>
                            <a href="${uTruoc}">&laquo; Trang trước</a>
                        </c:when>
                        <c:otherwise><span class="dis">&laquo; Trang trước</span></c:otherwise>
                    </c:choose>

                    <c:forEach var="p" begin="${trang - 2 < 1 ? 1 : trang - 2}" end="${trang + 2 > tongTrang ? tongTrang : trang + 2}">
                        <c:choose>
                            <c:when test="${p == trang}"><span class="cur">${p}</span></c:when>
                            <c:otherwise>
                                <c:url var="uTrang" value="/quanlycanhcao"><c:param name="q" value="${q}"/><c:param name="loc" value="${loc}"/><c:param name="trang" value="${p}"/></c:url>
                                <a href="${uTrang}">${p}</a>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>

                    <c:choose>
                        <c:when test="${trang < tongTrang}">
                            <c:url var="uSau" value="/quanlycanhcao"><c:param name="q" value="${q}"/><c:param name="loc" value="${loc}"/><c:param name="trang" value="${trang + 1}"/></c:url>
                            <a href="${uSau}">Trang sau &raquo;</a>
                        </c:when>
                        <c:otherwise><span class="dis">Trang sau &raquo;</span></c:otherwise>
                    </c:choose>
                </div>
            </c:if>
            <div class="pager-info">Trang ${trang} / ${tongTrang}</div>
        </div>
    </body>
</html>
