<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Báo cáo đánh giá</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-vipham.css">
    </head>
    <body>
        <div class="header">
            <div class="title-page">Báo cáo đánh giá</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="baocaodanhgia"/></jsp:include>


        <div class="container">
            <h1>Quản Lý Báo Cáo Đánh Giá Không Phù Hợp</h1>
            <div class="title-line"></div>

            <div class="tabs-nav">
                <a href="${pageContext.request.contextPath}/quanlybaocaodanhgia" class="on"><i class="fa-solid fa-flag"></i> Báo cáo đánh giá</a>
                <a href="${pageContext.request.contextPath}/quanlycanhcao"><i class="fa-solid fa-user-lock"></i> Tài khoản vi phạm</a>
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
                <div class="stat"><div class="n">${tkTong}</div><div class="l">Tổng số báo cáo</div></div>
                <div class="stat amber"><div class="n">${tkCho}</div><div class="l">Chờ xử lý</div></div>
                <div class="stat red"><div class="n">${tkViPham}</div><div class="l">Đã xác nhận vi phạm</div></div>
                <div class="stat"><div class="n">${tkTuChoi}</div><div class="l">Đã từ chối</div></div>
            </div>

            <form action="${cp}/quanlybaocaodanhgia" method="GET" class="filter-form">
                <div class="form-group">
                    <label>Tìm kiếm</label>
                    <input type="text" name="q" value="<c:out value='${q}'/>" placeholder="Mã báo cáo, khách hàng, email, sản phẩm, nội dung...">
                </div>
                <div class="form-group">
                    <label>Trạng thái</label>
                    <select name="tt">
                        <option value="" ${empty tt ? 'selected' : ''}>Tất cả</option>
                        <option value="cho" ${tt == 'cho' ? 'selected' : ''}>Chờ xử lý</option>
                        <option value="vipham" ${tt == 'vipham' ? 'selected' : ''}>Đã xác nhận vi phạm</option>
                        <option value="tuchoi" ${tt == 'tuchoi' ? 'selected' : ''}>Đã từ chối</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Lý do báo cáo</label>
                    <select name="lydo">
                        <option value="">Tất cả</option>
                        <c:forEach var="e" items="${lyDoBaoCao}">
                            <option value="${e.key}" ${lydo == e.key ? 'selected' : ''}><c:out value="${e.value}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-group">
                    <label>Sắp xếp</label>
                    <select name="sapxep">
                        <option value="uutien" ${sapxep == 'uutien' ? 'selected' : ''}>Chờ xử lý trước</option>
                        <option value="moi" ${sapxep == 'moi' ? 'selected' : ''}>Mới nhất đến cũ nhất</option>
                        <option value="cu" ${sapxep == 'cu' ? 'selected' : ''}>Cũ nhất đến mới nhất</option>
                    </select>
                </div>
                <div class="filter-actions">
                    <button type="submit" class="btn-action btn-them"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
                    <a class="link-reset" href="${cp}/quanlybaocaodanhgia">Xóa lọc</a>
                </div>
            </form>

            <p class="result-info">Tìm thấy <b>${tongKetQua}</b> báo cáo &middot; Trang <b>${trang}</b> / <b>${tongTrang}</b></p>

            <div class="table-container">
                <table>
                    <thead>
                        <tr><th>Mã</th><th>Sản phẩm &amp; đánh giá bị báo cáo</th><th>Người viết đánh giá</th><th>Người báo cáo</th><th>Lý do</th><th>Ngày báo cáo</th><th>Trạng thái</th><th>Thao tác</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="b" items="${dsBaoCao}">
                            <tr>
                                <td><strong style="color:#8a6a1c;">#${b.maBaoCao}</strong></td>
                                <td class="cell-left">
                                    <div class="sp-name"><c:out value="${empty b.tenSanPham ? '(Sản phẩm đã bị xóa)' : b.tenSanPham}"/></div>
                                    <div style="margin:4px 0;">
                                        <c:if test="${b.coSao}"><span class="stars" title="${b.soSao} sao"><span class="fill" style="width:${b.soSao * 20}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span>&#9733;&#9733;&#9733;&#9733;&#9733;</span></c:if>
                                        <c:if test="${b.danhGiaViPham}"><span class="badge badge-confirm" style="margin-left:6px;">Đánh giá vi phạm</span></c:if>
                                        <c:if test="${not b.danhGiaHienThi}"><span class="badge badge-hide" style="margin-left:6px;">Đã ẩn</span></c:if>
                                    </div>
                                    <c:choose>
                                        <c:when test="${b.coNoiDung}"><div class="cmt wide" title="<c:out value='${b.noiDungDanhGia}'/>"><c:out value="${b.noiDungDanhGia}"/></div></c:when>
                                        <c:otherwise><span class="no-star">Chỉ chấm sao, không có nhận xét</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td class="cell-left">
                                    <div class="sp-name"><c:out value="${empty b.tenNguoiViet ? '(không rõ)' : b.tenNguoiViet}"/></div>
                                    <div class="sp-code"><c:out value="${b.emailTrongDanhGia}"/></div>
                                    <div style="margin-top:5px;"><span class="warn-dots"><c:forEach var="k" begin="1" end="${toiDaCanhCao}"><i class="${k <= b.soCanhCaoNguoiViet ? (b.soCanhCaoNguoiViet >= toiDaCanhCao ? 'max' : 'on') : ''}"></i></c:forEach></span><span class="warn-txt ${b.soCanhCaoNguoiViet >= toiDaCanhCao ? 'danger' : ''}">${b.soCanhCaoNguoiViet}/${toiDaCanhCao}</span></div>
                                    <c:if test="${b.daKhoa}"><span class="badge badge-lock" style="margin-top:5px;">Đã khóa</span></c:if>
                                </td>
                                <td class="cell-left">
                                    <div class="sp-name"><c:out value="${empty b.tenNguoiBaoCao ? '(không rõ)' : b.tenNguoiBaoCao}"/></div>
                                    <div class="sp-code"><c:out value="${b.emailNguoiBaoCao}"/></div>
                                </td>
                                <td class="cell-left"><span class="reason-pill"><c:out value="${b.lyDo}"/></span></td>
                                <td><fmt:formatDate value="${b.ngayBaoCao}" pattern="dd/MM/yyyy HH:mm"/></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${b.choXuLy}"><span class="badge badge-wait">Chờ xử lý</span></c:when>
                                        <c:when test="${b.daXacNhan}"><span class="badge badge-confirm">Đã xác nhận vi phạm</span></c:when>
                                        <c:otherwise><span class="badge badge-reject">Đã từ chối</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="act">
                                        <a class="btn-view" href="${cp}/quanlybaocaodanhgia?action=chitiet&amp;id=${b.maBaoCao}&amp;quaylai=${queryTrangEnc}">Xem chi tiết</a>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        <c:if test="${empty dsBaoCao}">
                            <tr><td colspan="8" class="empty-row">Không có báo cáo nào phù hợp với điều kiện tìm kiếm.</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>

            <%-- Phân trang: các link luôn mang theo toàn bộ điều kiện tìm kiếm / lọc / sắp xếp hiện tại --%>
            <c:if test="${tongTrang > 1}">
                <div class="pager">
                    <c:choose>
                        <c:when test="${trang > 1}">
                            <c:url var="uTruoc" value="/quanlybaocaodanhgia"><c:param name="q" value="${q}"/><c:param name="tt" value="${tt}"/><c:param name="lydo" value="${lydo}"/><c:param name="sapxep" value="${sapxep}"/><c:param name="trang" value="${trang - 1}"/></c:url>
                            <a href="${uTruoc}">&laquo; Trang trước</a>
                        </c:when>
                        <c:otherwise><span class="dis">&laquo; Trang trước</span></c:otherwise>
                    </c:choose>

                    <c:forEach var="p" begin="${trang - 2 < 1 ? 1 : trang - 2}" end="${trang + 2 > tongTrang ? tongTrang : trang + 2}">
                        <c:choose>
                            <c:when test="${p == trang}"><span class="cur">${p}</span></c:when>
                            <c:otherwise>
                                <c:url var="uTrang" value="/quanlybaocaodanhgia"><c:param name="q" value="${q}"/><c:param name="tt" value="${tt}"/><c:param name="lydo" value="${lydo}"/><c:param name="sapxep" value="${sapxep}"/><c:param name="trang" value="${p}"/></c:url>
                                <a href="${uTrang}">${p}</a>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>

                    <c:choose>
                        <c:when test="${trang < tongTrang}">
                            <c:url var="uSau" value="/quanlybaocaodanhgia"><c:param name="q" value="${q}"/><c:param name="tt" value="${tt}"/><c:param name="lydo" value="${lydo}"/><c:param name="sapxep" value="${sapxep}"/><c:param name="trang" value="${trang + 1}"/></c:url>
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
