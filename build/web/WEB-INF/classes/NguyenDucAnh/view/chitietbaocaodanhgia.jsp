<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Chi tiết báo cáo đánh giá</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-vipham.css">
    </head>
    <body>
        <div class="header">
            <div class="title-page">Chi tiết báo cáo đánh giá</div>
            <div class="user">
                <i class="fa-solid fa-crown"></i> Xin chào, Admin
            </div>
        </div>

        <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="baocaodanhgia"/></jsp:include>


        <div class="container">
            <h1>Chi Tiết Báo Cáo #${bc.maBaoCao}</h1>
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
            <c:set var="canhCaoMoi" value="${bc.soCanhCaoNguoiViet + 1}"/>

            <div class="detail-cols">
                <div>
                    <div class="detail-card">
                        <h2><i class="fa-solid fa-flag"></i> Thông tin báo cáo</h2>
                        <div class="detail-grid narrow">
                            <div class="k">Mã báo cáo</div>
                            <div class="v"><strong style="color:#8a6a1c;">#${bc.maBaoCao}</strong></div>

                            <div class="k">Trạng thái</div>
                            <div class="v">
                                <c:choose>
                                    <c:when test="${bc.choXuLy}"><span class="badge badge-wait">Chờ xử lý</span></c:when>
                                    <c:when test="${bc.daXacNhan}"><span class="badge badge-confirm">Đã xác nhận vi phạm</span></c:when>
                                    <c:otherwise><span class="badge badge-reject">Đã từ chối</span></c:otherwise>
                                </c:choose>
                            </div>

                            <div class="k">Lý do báo cáo</div>
                            <div class="v"><span class="reason-pill"><c:out value="${bc.lyDo}"/></span></div>

                            <div class="k">Mô tả thêm</div>
                            <div class="v text"><c:choose><c:when test="${not empty bc.moTaThem}"><c:out value="${bc.moTaThem}"/></c:when><c:otherwise><span class="no-star">Khách hàng không mô tả thêm</span></c:otherwise></c:choose></div>

                            <div class="k">Người báo cáo</div>
                            <div class="v"><div class="sp-name"><c:out value="${empty bc.tenNguoiBaoCao ? '(không rõ)' : bc.tenNguoiBaoCao}"/></div><div class="sp-code"><c:out value="${bc.emailNguoiBaoCao}"/></div></div>

                            <div class="k">Ngày báo cáo</div>
                            <div class="v"><fmt:formatDate value="${bc.ngayBaoCao}" pattern="dd/MM/yyyy HH:mm:ss"/></div>

                            <c:if test="${bc.soBaoCaoKhac > 0}">
                                <div class="k">Báo cáo khác</div>
                                <div class="v">Có <b>${bc.soBaoCaoKhac}</b> báo cáo khác cùng nhắm vào đánh giá này.</div>
                            </c:if>
                        </div>
                    </div>

                    <div class="detail-card">
                        <h2><i class="fa-solid fa-star"></i> Đánh giá bị báo cáo</h2>
                        <div class="detail-prod">
                            <c:if test="${not empty bc.hinhAnh}"><img class="thumb-sm" src="${cp}/image/${bc.hinhAnh}" alt="" onerror="this.style.visibility='hidden'"></c:if>
                            <div>
                                <div class="sp-name">
                                    <c:choose>
                                        <c:when test="${not empty bc.maSanPhamDaiDien}"><a class="sp-link" target="_blank" href="${cp}/chitietsanpham?ma=${bc.maSanPhamDaiDien}"><c:out value="${empty bc.tenSanPham ? '(Sản phẩm đã bị xóa)' : bc.tenSanPham}"/></a></c:when>
                                        <c:otherwise><c:out value="${empty bc.tenSanPham ? '(Sản phẩm đã bị xóa)' : bc.tenSanPham}"/></c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="sp-code">Mã gốc: <c:out value="${bc.maGoc}"/> &middot; Đánh giá #${bc.maDanhGia}<c:if test="${not empty bc.maDonHang}"> &middot; Đơn hàng #${bc.maDonHang}</c:if></div>
                            </div>
                        </div>
                        <div class="review-box ${bc.danhGiaViPham ? 'is-vipham' : ''}">
                            <div>
                                <c:choose>
                                    <c:when test="${bc.coSao}"><span class="stars" title="${bc.soSao} sao"><span class="fill" style="width:${bc.soSao * 20}%">&#9733;&#9733;&#9733;&#9733;&#9733;</span>&#9733;&#9733;&#9733;&#9733;&#9733;</span> &nbsp;<strong>${bc.soSao} / 5</strong></c:when>
                                    <c:otherwise><span class="no-star">Khách hàng không chấm sao</span></c:otherwise>
                                </c:choose>
                                <span style="float:right; font-size:12.5px; color:#7d7a70;"><fmt:formatDate value="${bc.ngayDanhGia}" pattern="dd/MM/yyyy HH:mm"/></span>
                            </div>
                            <div class="txt"><c:choose><c:when test="${bc.coNoiDung}"><c:out value="${bc.noiDungDanhGia}"/></c:when><c:otherwise><span class="no-star">Khách hàng không viết nhận xét</span></c:otherwise></c:choose></div>
                        </div>
                        <div class="inline-note">
                            Hiển thị công khai:
                            <c:choose><c:when test="${bc.danhGiaHienThi}"><span class="badge badge-top">Đang hiển thị</span></c:when><c:otherwise><span class="badge badge-hide">Đã ẩn</span></c:otherwise></c:choose>
                            <c:if test="${bc.danhGiaViPham}">&nbsp;<span class="badge badge-confirm">Đã xác nhận vi phạm &mdash; không tính vào điểm sao</span></c:if>
                        </div>
                    </div>
                </div>

                <div>
                    <div class="detail-card">
                        <h2><i class="fa-solid fa-user"></i> Tài khoản người viết đánh giá</h2>
                        <c:choose>
                            <c:when test="${bc.coTaiKhoanNguoiViet}">
                                <div class="detail-grid narrow">
                                    <div class="k">Họ tên</div>
                                    <div class="v"><div class="sp-name"><c:out value="${empty bc.tenNguoiViet ? '(chưa cập nhật)' : bc.tenNguoiViet}"/></div></div>

                                    <div class="k">Email</div>
                                    <div class="v"><c:out value="${bc.emailTrongDanhGia}"/></div>

                                    <div class="k">Số điện thoại</div>
                                    <div class="v"><c:out value="${empty bc.sdtNguoiViet ? '(chưa cập nhật)' : bc.sdtNguoiViet}"/></div>

                                    <div class="k">Trạng thái</div>
                                    <div class="v">
                                        <c:choose>
                                            <c:when test="${bc.daKhoa}"><span class="badge badge-lock">Đã khóa</span></c:when>
                                            <c:otherwise><span class="badge badge-active">Đang hoạt động</span></c:otherwise>
                                        </c:choose>
                                    </div>

                                    <div class="k">Cảnh cáo hiện tại</div>
                                    <div class="v"><span class="warn-dots"><c:forEach var="k" begin="1" end="${toiDaCanhCao}"><i class="${k <= bc.soCanhCaoNguoiViet ? (bc.soCanhCaoNguoiViet >= toiDaCanhCao ? 'max' : 'on') : ''}"></i></c:forEach></span><span class="warn-txt ${bc.soCanhCaoNguoiViet >= toiDaCanhCao ? 'danger' : ''}">${bc.soCanhCaoNguoiViet}/${toiDaCanhCao}</span></div>

                                    <c:if test="${bc.daKhoa and not empty bc.lyDoKhoa}">
                                        <div class="k">Lý do khóa</div>
                                        <div class="v"><c:out value="${bc.lyDoKhoa}"/><c:if test="${not empty bc.ngayKhoa}"> (<fmt:formatDate value="${bc.ngayKhoa}" pattern="dd/MM/yyyy HH:mm"/>)</c:if></div>
                                    </c:if>

                                    <div class="k">Đối chiếu email</div>
                                    <div class="v">
                                        <c:choose>
                                            <c:when test="${bc.emailKhop}"><span class="match-ok"><i class="fa-solid fa-circle-check"></i> Khớp: báo cáo &harr; đánh giá &harr; tài khoản</span></c:when>
                                            <c:otherwise><span class="match-bad"><i class="fa-solid fa-circle-xmark"></i> KHÔNG khớp: <c:out value="${bc.emailNguoiViet}"/> / <c:out value="${bc.emailTrongDanhGia}"/></span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                                <div class="btn-row" style="margin-top:14px;">
                                    <c:url var="uHoSo" value="/quanlycanhcao"><c:param name="action" value="chitiet"/><c:param name="email" value="${bc.emailTrongDanhGia}"/></c:url>
                                    <a class="btn-action btn-sua" href="${uHoSo}"><i class="fa-solid fa-clock-rotate-left"></i> Mở hồ sơ vi phạm</a>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="alert-err"><i class="fa-solid fa-circle-exclamation"></i> Không tìm thấy tài khoản của người viết đánh giá (<c:out value="${bc.emailTrongDanhGia}"/>).</div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <div class="detail-card">
                        <h2><i class="fa-solid fa-clock-rotate-left"></i> Lịch sử vi phạm của tài khoản</h2>
                        <div class="hist-table table-container table-scroll">
                            <table>
                                <thead><tr><th>Thời gian</th><th>Sự kiện</th><th>Chi tiết</th></tr></thead>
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
                                            <td>
                                                <c:if test="${not empty h.tenSanPham}"><div><b><c:out value="${h.tenSanPham}"/></b></div></c:if>
                                                <c:if test="${not empty h.lyDo}"><div>Lý do: <c:out value="${h.lyDo}"/></div></c:if>
                                                <c:if test="${not empty h.noiDungDanhGia}"><div class="cmt wide" title="<c:out value='${h.noiDungDanhGia}'/>"><c:out value="${h.noiDungDanhGia}"/></div></c:if>
                                                <c:if test="${not empty h.ghiChu}"><div style="color:#7d7a70;"><c:out value="${h.ghiChu}"/></div></c:if>
                                                <c:if test="${not empty h.nguoiXuLy}"><div style="color:#7d7a70;">Xử lý bởi: <c:out value="${h.nguoiXuLy}"/></div></c:if>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                    <c:if test="${empty lichSu}">
                                        <tr><td colspan="3" class="empty-row">Tài khoản này chưa có lịch sử vi phạm.</td></tr>
                                    </c:if>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <c:choose>
                <c:when test="${bc.choXuLy}">
                    <div class="action-box">
                        <h2><i class="fa-solid fa-gavel" style="color:#c9a24b;"></i> Xử lý báo cáo</h2>
                        <p class="inline-note">Xem kỹ đánh giá và tài khoản người viết ở trên trước khi quyết định. Mỗi báo cáo chỉ được xử lý <b>một lần</b>, không thể hoàn tác.</p>
                        <c:if test="${not bc.emailKhop}">
                            <div class="alert-err" style="margin-top:12px;"><i class="fa-solid fa-circle-exclamation"></i> Email người viết không khớp giữa báo cáo, đánh giá và tài khoản nên <b>không thể xác nhận vi phạm</b> (tránh cảnh cáo nhầm người). Bạn vẫn có thể từ chối báo cáo.</div>
                        </c:if>
                        <div class="consequence">
                            <b>Nếu bấm &ldquo;Xác nhận vi phạm&rdquo;:</b>
                            <ul>
                                <li>Đánh giá #${bc.maDanhGia} hiển thị <b>màu đỏ kèm nhãn cảnh báo</b> và <b>không còn được tính</b> vào điểm sao trung bình (không bị xóa).</li>
                                <c:choose>
                                    <c:when test="${bc.danhGiaViPham}"><li>Đánh giá này <b>đã được xác nhận vi phạm</b> ở báo cáo khác: báo cáo được đóng lại, <b>không cộng thêm</b> cảnh cáo.</li></c:when>
                                    <c:when test="${bc.soCanhCaoNguoiViet >= toiDaCanhCao}"><li>Tài khoản đã đủ ${toiDaCanhCao}/${toiDaCanhCao} lần cảnh cáo: <b>không cộng thêm</b>.</li></c:when>
                                    <c:otherwise>
                                        <li>Tài khoản <b><c:out value="${bc.emailTrongDanhGia}"/></b> bị <b>cảnh cáo lần ${canhCaoMoi}/${toiDaCanhCao}</b> và nhận thông báo trong tài khoản.</li>
                                        <c:if test="${canhCaoMoi >= toiDaCanhCao}"><li><b>Đủ ${toiDaCanhCao} lần: tài khoản bị khóa tự động</b>, không đăng nhập được và nhận thông báo khóa.</li></c:if>
                                    </c:otherwise>
                                </c:choose>
                                <c:if test="${bc.soBaoCaoKhac > 0}"><li>Các báo cáo khác đang chờ về cùng đánh giá này được đóng cùng (không cộng thêm cảnh cáo).</li></c:if>
                            </ul>
                        </div>
                        <form action="${cp}/quanlybaocaodanhgia" method="POST" id="frmXuLy">
                            <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                            <input type="hidden" name="id" value="${bc.maBaoCao}">
                            <input type="hidden" name="ve" value="chitiet">
                            <input type="hidden" name="quaylai" value="<c:out value='${queryQuayLai}'/>">
                            <textarea name="ghichu" maxlength="500" placeholder="Ghi chú xử lý (không bắt buộc, tối đa 500 ký tự)"></textarea>
                            <div class="btn-row">
                                <button type="submit" name="action" value="xacnhan" class="btn-action btn-danger" ${bc.emailKhop ? '' : 'disabled'}
                                        onclick="return confirm('Xác nhận VI PHẠM báo cáo #${bc.maBaoCao}?\n\nNgười viết sẽ bị cảnh cáo, đánh giá hiện nhãn đỏ và không tính vào điểm sao. Không thể hoàn tác.');"><i class="fa-solid fa-triangle-exclamation"></i> Xác nhận vi phạm</button>
                                <button type="submit" name="action" value="tuchoi" class="btn-action btn-outline"
                                        onclick="return confirm('Từ chối báo cáo #${bc.maBaoCao}? Đánh giá và tài khoản người viết sẽ không bị ảnh hưởng.');"><i class="fa-solid fa-ban"></i> Từ chối báo cáo</button>
                                <a class="btn-action btn-sua btn-back" href="${cp}/quanlybaocaodanhgia${empty queryQuayLai ? '' : '?'}${fn:replace(queryQuayLai, '&', '&amp;')}"><i class="fa-solid fa-arrow-left" style="margin-right:8px;"></i> Quay lại danh sách</a>
                            </div>
                        </form>
                    </div>
                    <script>
                        // Chống bấm đúp: khóa nút sau khi gửi (đặt trong setTimeout để giá trị nút vẫn được gửi đi).
                        (function () {
                            var f = document.getElementById('frmXuLy');
                            if (!f) { return; }
                            f.addEventListener('submit', function () {
                                setTimeout(function () {
                                    f.querySelectorAll('button').forEach(function (b) { b.disabled = true; });
                                }, 0);
                            });
                        })();
                    </script>
                </c:when>
                <c:otherwise>
                    <div class="action-box">
                        <h2><i class="fa-solid fa-circle-check" style="color:#2f7d4a;"></i> Kết quả xử lý</h2>
                        <div class="detail-grid narrow" style="margin-top:12px;">
                            <div class="k">Kết quả</div>
                            <div class="v"><c:choose>
                                    <c:when test="${bc.daXacNhan}"><span class="badge badge-confirm">Đã xác nhận vi phạm</span></c:when>
                                    <c:otherwise><span class="badge badge-reject">Đã từ chối</span></c:otherwise></c:choose></div>
                            <div class="k">Người xử lý</div>
                            <div class="v"><c:out value="${empty bc.nguoiXuLy ? '(không rõ)' : bc.nguoiXuLy}"/></div>
                            <div class="k">Thời gian xử lý</div>
                            <div class="v"><fmt:formatDate value="${bc.ngayXuLy}" pattern="dd/MM/yyyy HH:mm:ss"/></div>
                            <c:if test="${bc.daXacNhan}">
                                <div class="k">Cảnh cáo</div>
                                <div class="v"><c:choose>
                                        <c:when test="${not empty bc.soLanCanhCao}"><b style="color:#b3261e;">Đã cộng cảnh cáo lần ${bc.soLanCanhCao}/${toiDaCanhCao}</b></c:when>
                                        <c:otherwise>Không cộng thêm cảnh cáo</c:otherwise></c:choose></div>
                            </c:if>
                            <div class="k">Ghi chú</div>
                            <div class="v text"><c:choose><c:when test="${not empty bc.ghiChuXuLy}"><c:out value="${bc.ghiChuXuLy}"/></c:when><c:otherwise><span class="no-star">Không có</span></c:otherwise></c:choose></div>
                        </div>
                        <div class="btn-row" style="margin-top:14px;">
                            <a class="btn-action btn-sua btn-back" href="${cp}/quanlybaocaodanhgia${empty queryQuayLai ? '' : '?'}${fn:replace(queryQuayLai, '&', '&amp;')}"><i class="fa-solid fa-arrow-left" style="margin-right:8px;"></i> Quay lại danh sách</a>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </body>
</html>
