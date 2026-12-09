<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Hồ sơ vi phạm tài khoản</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-vipham.css">
    </head>
    <body>
        <div class="header">
            <div class="title-page">Hồ sơ vi phạm tài khoản</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="canhcao"/></jsp:include>


        <div class="container">
            <h1>Hồ Sơ Vi Phạm Tài Khoản</h1>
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

            <div class="detail-cols">
                <div class="detail-card">
                    <h2><i class="fa-solid fa-user"></i> Thông tin tài khoản</h2>
                    <div class="detail-grid narrow">
                        <div class="k">Họ tên</div>
                        <div class="v"><div class="sp-name"><c:out value="${empty tk.hoTen ? '(chưa cập nhật)' : tk.hoTen}"/></div></div>

                        <div class="k">Email</div>
                        <div class="v"><c:out value="${tk.email}"/></div>

                        <div class="k">Số điện thoại</div>
                        <div class="v"><c:out value="${empty tk.soDienThoai ? '(chưa cập nhật)' : tk.soDienThoai}"/></div>

                        <div class="k">Trạng thái</div>
                        <div class="v">
                            <c:choose>
                                <c:when test="${tk.daKhoa}"><span class="badge badge-lock">Đã khóa</span></c:when>
                                <c:otherwise><span class="badge badge-active">Đang hoạt động</span></c:otherwise>
                            </c:choose>
                        </div>

                        <div class="k">Cảnh cáo hiện tại</div>
                        <div class="v"><span class="warn-dots"><c:forEach var="k" begin="1" end="${toiDaCanhCao}"><i class="${k <= tk.soCanhCao ? (tk.soCanhCao >= toiDaCanhCao ? 'max' : 'on') : ''}"></i></c:forEach></span><span class="warn-txt ${tk.soCanhCao >= toiDaCanhCao ? 'danger' : ''}">${tk.soCanhCao}/${toiDaCanhCao}</span></div>

                        <div class="k">Tổng lượt vi phạm</div>
                        <div class="v">${tk.tongLanViPham} lần (đã ghi trong lịch sử, kể cả các đợt đã được đặt lại sau khi mở khóa)</div>

                        <c:if test="${tk.daKhoa}">
                            <div class="k">Khóa lúc</div>
                            <div class="v"><c:choose><c:when test="${not empty tk.ngayKhoa}"><fmt:formatDate value="${tk.ngayKhoa}" pattern="dd/MM/yyyy HH:mm:ss"/></c:when><c:otherwise>(khóa thủ công, không rõ thời điểm)</c:otherwise></c:choose></div>
                            <div class="k">Lý do khóa</div>
                            <div class="v"><c:out value="${empty tk.lyDoKhoa ? 'Khóa thủ công bởi quản trị viên' : tk.lyDoKhoa}"/></div>
                        </c:if>
                    </div>
                    <div class="btn-row" style="margin-top:16px;">
                        <a class="btn-action btn-sua btn-back" href="${cp}/quanlycanhcao${empty queryQuayLai ? '' : '?'}${fn:replace(queryQuayLai, '&', '&amp;')}"><i class="fa-solid fa-arrow-left" style="margin-right:8px;"></i> Quay lại danh sách</a>
                    </div>
                </div>

                <div class="detail-card">
                    <h2><i class="fa-solid fa-lock-open"></i> Mở khóa tài khoản</h2>
                    <c:choose>
                        <c:when test="${tk.daKhoa}">
                            <p class="inline-note" style="margin-top:0;">Mở khóa sẽ cho khách đăng nhập lại, <b>đặt lại số lần cảnh cáo về 0/${toiDaCanhCao}</b> và gửi thông báo cho khách. Lịch sử vi phạm được <b>giữ nguyên</b>; không có dữ liệu đánh giá, đơn hàng hay tài khoản nào bị xóa.</p>
                            <form action="${cp}/quanlycanhcao" method="POST" class="action-box" style="margin-top:14px; border-width:1px;">
                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                                <input type="hidden" name="action" value="mokhoa">
                                <input type="hidden" name="email" value="<c:out value='${tk.email}'/>">
                                <input type="hidden" name="ve" value="chitiet">
                                <input type="hidden" name="quaylai" value="<c:out value='${queryQuayLai}'/>">
                                <textarea name="ghichu" maxlength="400" placeholder="Ghi chú mở khóa (không bắt buộc)"></textarea>
                                <div class="btn-row">
                                    <button type="submit" class="btn-action btn-green"
                                            onclick="return confirm('Mở khóa tài khoản này? Số lần cảnh cáo sẽ được đặt lại về 0.');"><i class="fa-solid fa-lock-open"></i> Mở khóa tài khoản</button>
                                </div>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div class="note-box"><i class="fa-solid fa-circle-info"></i> Tài khoản hiện <b>không bị khóa</b>
                                <c:if test="${tk.soCanhCao > 0}"> &mdash; đang có ${tk.soCanhCao}/${toiDaCanhCao} lần cảnh cáo. Đủ ${toiDaCanhCao} lần hệ thống sẽ tự động khóa.</c:if>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="detail-card" style="margin-top:22px; max-width:1200px;">
                <h2><i class="fa-solid fa-clock-rotate-left"></i> Lịch sử vi phạm</h2>
                <div class="hist-table table-container table-scroll">
                    <table>
                        <thead><tr><th>Thời gian</th><th>Sự kiện</th><th>Sản phẩm / Lý do</th><th>Nội dung đánh giá</th><th>Báo cáo</th><th>Xử lý bởi</th><th>Ghi chú</th></tr></thead>
                        <tbody>
                            <c:forEach var="h" items="${lichSu}">
                                <tr>
                                    <td><fmt:formatDate value="${h.ngayTao}" pattern="dd/MM/yyyy HH:mm"/></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${h.canhCao}"><span class="ev-canhcao"><c:out value="${h.loaiText}"/></span></c:when>
                                            <c:when test="${h.khoa}"><span class="ev-khoa"><c:out value="${h.loaiText}"/></span></c:when>
                                            <c:otherwise><span class="ev-mokhoa"><c:out value="${h.loaiText}"/></span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td><c:if test="${not empty h.tenSanPham}"><div><b><c:out value="${h.tenSanPham}"/></b></div></c:if><c:if test="${not empty h.lyDo}"><div><c:out value="${h.lyDo}"/></div></c:if></td>
                                    <td><c:if test="${not empty h.noiDungDanhGia}"><div class="cmt wide" title="<c:out value='${h.noiDungDanhGia}'/>"><c:out value="${h.noiDungDanhGia}"/></div></c:if></td>
                                    <td>
                                        <c:if test="${not empty h.maBaoCao}"><a class="sp-link" href="${cp}/quanlybaocaodanhgia?action=chitiet&amp;id=${h.maBaoCao}">#${h.maBaoCao}</a></c:if>
                                        <c:if test="${not empty h.maDanhGia}"><div class="sp-code">Đánh giá #${h.maDanhGia}</div></c:if>
                                    </td>
                                    <td><c:out value="${h.nguoiXuLy}"/></td>
                                    <td><c:out value="${h.ghiChu}"/></td>
                                </tr>
                            </c:forEach>
                            <c:if test="${empty lichSu}">
                                <tr><td colspan="7" class="empty-row">Tài khoản này chưa có lịch sử vi phạm.</td></tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </body>
</html>
