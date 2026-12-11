<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%--
    KIỂM TRA LỖI BỐ CỤC & THÀNH PHẦN VƯỢT KHỎI VÙNG IN - luồng Quản lý sản phẩm (QUANLY).
    Servlet: KiemTraBoCucServlet (/kiemtrabocuc). Tính toán: util.KiemTraBoCuc. Nhật ký xử lý: bảng kiemtrabocuc.
--%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Kiểm tra lỗi bố cục &amp; vùng in - Lodi Authentic Store</title>
        <link rel="stylesheet" href="${ctx}/css/fonts.css">
        <link rel="icon" type="image/png" href="${ctx}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${ctx}/css/lodi-admin-sidebar.css">
        <link rel="stylesheet" href="${ctx}/css/lodi-kiemtra-bocuc.css">
    </head>
    <body>
        <div class="header">
            <div class="header-title">Quản lý sản phẩm</div>
            <div class="header-admin"><i class="fa-solid fa-crown"></i><span>Xin chào, Admin</span></div>
        </div>

        <div class="wrapper">
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="kiemtrabocuc"/></jsp:include>

            <div class="main-content">
                <div class="container">

                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="kiemtrabocuc"/></jsp:include>

                    <c:if test="${not empty success || not empty error}">
                        <div class="msg ${not empty success ? 'ok' : 'err'}">
                            <i class="${not empty success ? 'fa-solid fa-circle-check' : 'fa-solid fa-circle-exclamation'}"></i>
                            <span><c:out value="${not empty success ? success : error}"/></span>
                        </div>
                        <c:remove var="success" scope="session"/>
                        <c:remove var="error" scope="session"/>
                    </c:if>

                    <div>
                        <h1 class="page-heading">Kiểm tra lỗi bố cục &amp; vùng in</h1>
                        <div class="page-sub">
                            Kiểm tra các <b>thiết kế màu áo</b> khách đã lưu và các <b>dòng đơn đang chờ sản xuất</b>: logo có nằm trong vùng in không,
                            tên / số lưng áo có vượt vùng in không, chữ in có đọc được không. Kết quả được tính lại mỗi lần mở trang.
                        </div>
                    </div>

                    <c:if test="${!coBang}">
                        <div class="msg warn">
                            <i class="fa-solid fa-triangle-exclamation"></i>
                            <span>Database chưa có bảng <b>kiemtrabocuc</b> nên chưa ghi được xử lý (cho phép / từ chối). Xem kết quả kiểm tra vẫn dùng được.
                                Hãy chạy <b>migration_kiemtra_bocuc.sql</b> (hoặc <b>datn_final_gop.sql</b> bản mới) rồi tải lại trang.</span>
                        </div>
                    </c:if>

                    <%-- ===== Quy ước vùng in ===== --%>
                    <div class="box">
                        <h2><i class="fa-solid fa-vector-square"></i> Vùng in dùng để kiểm tra</h2>
                        <div class="kt-rule">
                            <div><b>Mặt trước (logo):</b> logo phải nằm trong <span class="kt-sw zone"></span><b>vùng in xanh</b> của vị trí đã chọn:
                                trong thân / tay áo, cách mép áo và cổ áo từ <b><fmt:formatNumber value="${tsLeCm}" maxFractionDigits="1"/> cm</b>,
                                không đè <b>cổ áo, bo tay, viền gấu</b>. Từ <b>5%</b> diện tích logo nằm ngoài vùng in là <b>lỗi</b>, ít hơn là <b>cảnh báo</b>.</div>
                            <div><b>Mặt lưng (tên + số):</b> vùng in rộng <b><fmt:formatNumber value="${tsLungRong}" maxFractionDigits="0"/> cm</b>; chữ tên cao chuẩn
                                <b><fmt:formatNumber value="${tsTenCao}" maxFractionDigits="0"/> cm</b>, số cao <b><fmt:formatNumber value="${tsSoCao}" maxFractionDigits="0"/> cm</b>.
                                Quá rộng thì xưởng phải thu nhỏ chữ (<b>cảnh báo</b>); phải thu nhỏ quá <b>60%</b> thì chữ không còn đọc rõ (<b>lỗi</b>).</div>
                            <div><b>Bố cục màu:</b> chữ in gần trùng màu thân áo, họa tiết gần trùng màu thân / tay (không nhìn thấy), logo quá dẹt,
                                thiếu file logo, ký tự không có trong phông chữ in.</div>
                        </div>
                    </div>

                    <%-- ===== Thẻ thống kê (bấm để lọc) ===== --%>
                    <div class="stats">
                        <a class="stat-card bad ${loc == 'canloi' ? 'on' : ''}" href="${ctx}/kiemtrabocuc?loc=canloi&nguon=${nguon}&q=${fn:escapeXml(q)}">
                            <span class="num">${tk[0]}</span><span class="lbl">Lỗi chưa xử lý</span></a>
                        <a class="stat-card warn ${loc == 'cancanhbao' ? 'on' : ''}" href="${ctx}/kiemtrabocuc?loc=cancanhbao&nguon=${nguon}&q=${fn:escapeXml(q)}">
                            <span class="num">${tk[1]}</span><span class="lbl">Cảnh báo chưa xử lý</span></a>
                        <a class="stat-card info ${loc == 'daxuly' ? 'on' : ''}" href="${ctx}/kiemtrabocuc?loc=daxuly&nguon=${nguon}&q=${fn:escapeXml(q)}">
                            <span class="num">${tk[3]}</span><span class="lbl">Đã xử lý</span></a>
                        <a class="stat-card good ${loc == 'hople' ? 'on' : ''}" href="${ctx}/kiemtrabocuc?loc=hople&nguon=${nguon}&q=${fn:escapeXml(q)}">
                            <span class="num">${tk[2]}</span><span class="lbl">Hợp lệ</span></a>
                    </div>

                    <%-- ===== Bộ lọc ===== --%>
                    <div class="box">
                        <div class="toolbar">
                            <form method="get" action="${ctx}/kiemtrabocuc" class="kt-filter">
                                <input type="hidden" name="loc" value="${loc}">
                                <select name="nguon" class="in" onchange="this.form.submit()">
                                    <option value="all" ${nguon == 'all' ? 'selected' : ''}>Tất cả nguồn</option>
                                    <option value="thietke" ${nguon == 'thietke' ? 'selected' : ''}>Thiết kế màu áo</option>
                                    <option value="donhang" ${nguon == 'donhang' ? 'selected' : ''}>Dòng đơn hàng</option>
                                </select>
                                <input type="search" name="q" class="in" value="<c:out value='${q}'/>" placeholder="Tìm theo khách, tên thiết kế, tên / số in, mã...">
                                <button type="submit" class="btn btn-gold"><i class="fa-solid fa-magnifying-glass"></i> Lọc</button>
                            </form>
                            <label class="kt-zone-toggle"><input type="checkbox" id="ktHienVung" checked> Hiện vùng in trên hình áo</label>
                        </div>
                        <div class="kt-chips">
                            <a href="${ctx}/kiemtrabocuc?loc=canxuly&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'canxuly' ? 'on' : ''}">Cần xử lý (${tk[0] + tk[1]})</a>
                            <a href="${ctx}/kiemtrabocuc?loc=canloi&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'canloi' ? 'on' : ''}">Lỗi</a>
                            <a href="${ctx}/kiemtrabocuc?loc=cancanhbao&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'cancanhbao' ? 'on' : ''}">Cảnh báo</a>
                            <a href="${ctx}/kiemtrabocuc?loc=daxuly&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'daxuly' ? 'on' : ''}">Đã xử lý</a>
                            <a href="${ctx}/kiemtrabocuc?loc=hople&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'hople' ? 'on' : ''}">Hợp lệ</a>
                            <a href="${ctx}/kiemtrabocuc?loc=all&nguon=${nguon}&q=${fn:escapeXml(q)}" class="${loc == 'all' ? 'on' : ''}">Tất cả (${tongSo})</a>
                        </div>
                        <c:if test="${tongSo >= giaiHan}">
                            <div class="hint" style="margin-top:10px;margin-bottom:0">Mỗi nguồn chỉ kiểm tra tối đa <b>${giaiHan}</b> mục mới nhất.</div>
                        </c:if>
                    </div>

                    <%-- ===== Danh sách kết quả ===== --%>
                    <c:choose>
                        <c:when test="${empty dsKetQua}">
                            <div class="kt-empty">
                                <i class="fa-solid fa-circle-check" style="font-size:28px;color:#2f7d4f"></i><br>
                                <c:choose>
                                    <c:when test="${loc == 'canxuly' || loc == 'canloi' || loc == 'cancanhbao'}">Không có mục nào cần xử lý theo bộ lọc này.</c:when>
                                    <c:otherwise>Không có mục nào khớp bộ lọc.</c:otherwise>
                                </c:choose>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="kt-list">
                                <c:forEach var="kq" items="${dsKetQua}" varStatus="st">
                                    <c:set var="muc" value="${kq.mucDo}"/>
                                    <div class="kt-card m${muc} ${kq.daXuLy && muc > 0 ? 'done' : ''}" id="kq-${kq.khoa}">
                                        <%-- ---- Hình xem trước ---- --%>
                                        <div class="kt-prev">
                                            <c:choose>
                                                <c:when test="${not empty kq.than}">
                                                    <c:set var="lgUrl" value=""/>
                                                    <c:if test="${kq.coLogo}"><c:set var="lgUrl" value="${ctx}/image/${kq.logo}"/></c:if>
                                                    <div class="kt-ao" data-than="${fn:escapeXml(kq.than)}" data-tay="${fn:escapeXml(kq.tay)}"
                                                         data-co="${fn:escapeXml(kq.co)}" data-botay="${fn:escapeXml(kq.botay)}" data-vien="${fn:escapeXml(kq.vien)}"
                                                         data-hoatiet="${fn:escapeXml(kq.hoatiet)}" data-kieu="${fn:escapeXml(kq.kieu)}"
                                                         data-logo="${fn:escapeXml(lgUrl)}" data-vitri="${fn:escapeXml(kq.vitri)}" data-cologo="${fn:escapeXml(kq.cologo)}"
                                                         data-vung="${kq.coLogo ? fn:escapeXml(kq.vungInPath) : ''}" data-lx="${kq.logoX}" data-ly="${kq.logoY}"
                                                         data-lw="${kq.logoRong}" data-lh="${kq.logoCao}" data-muc="${muc}"></div>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="kt-noprev">Áo thường: chỉ kiểm tra nội dung in tên / số ở mặt lưng.</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>

                                        <%-- ---- Nội dung ---- --%>
                                        <div>
                                            <div class="kt-head">
                                                <span class="kt-tag src">${kq.loainguon == 'THIETKE' ? 'Thiết kế' : 'Đơn hàng'}</span>
                                                <span class="kt-title"><c:out value="${kq.tieude}"/></span>
                                                <c:choose>
                                                    <c:when test="${muc == 2}"><span class="kt-tag m2">${kq.soLoi} lỗi<c:if test="${kq.soCanhBao > 0}"> · ${kq.soCanhBao} cảnh báo</c:if></span></c:when>
                                                    <c:when test="${muc == 1}"><span class="kt-tag m1">${kq.soCanhBao} cảnh báo</span></c:when>
                                                    <c:otherwise><span class="kt-tag m0">Hợp lệ</span></c:otherwise>
                                                </c:choose>
                                                <c:if test="${muc > 0}"><span class="kt-tag xl"><c:out value="${kq.tenXuLy}"/></span></c:if>
                                            </div>
                                            <div class="kt-meta">
                                                Khách: <b><c:out value="${empty kq.hoten ? kq.makhachhang : kq.hoten}"/></b>
                                                <c:if test="${not empty kq.hoten}">(<c:out value="${kq.makhachhang}"/>)</c:if>
                                                &middot; <c:out value="${kq.thongtin}"/> &middot; Cập nhật <c:out value="${kq.ngay}"/><br>
                                                Trạng thái hiện tại: <b><c:out value="${kq.trangthaiNguon}"/></b>
                                                <c:if test="${kq.coLogo}"> &middot; Logo: <b><c:out value="${kq.logo}"/></b></c:if>
                                            </div>

                                            <c:choose>
                                                <c:when test="${muc == 0}">
                                                    <div class="kt-ok"><i class="fa-solid fa-circle-check"></i> Không phát hiện lỗi bố cục hay thành phần vượt vùng in.</div>
                                                </c:when>
                                                <c:otherwise>
                                                    <ul class="kt-finds">
                                                        <c:forEach var="l" items="${kq.loi}">
                                                            <li class="m${l.mucdo}">
                                                                <i class="${l.mucdo == 2 ? 'fa-solid fa-circle-xmark' : 'fa-solid fa-triangle-exclamation'}"></i>
                                                                <span><b>${l.tenMucDo}:</b> <c:out value="${l.noidung}"/><span class="kt-code">${l.ma}</span>
                                                                    <c:if test="${not empty l.goiy}"><span class="kt-tip"><c:out value="${l.goiy}"/></span></c:if></span>
                                                            </li>
                                                        </c:forEach>
                                                    </ul>
                                                </c:otherwise>
                                            </c:choose>

                                            <%-- ---- Đo tên / số ở mặt lưng ---- --%>
                                            <c:if test="${kq.coIn}">
                                                <div class="kt-in">
                                                    <i class="fa-solid fa-print"></i> <b>In mặt lưng</b> (phông: <c:out value="${empty kq.fontin ? 'classic' : kq.fontin}"/>)
                                                    <c:if test="${not empty kq.tenin}"> &middot; Tên: <b><c:out value="${kq.tenin}"/></b></c:if>
                                                    <c:if test="${not empty kq.soin}"> &middot; Số: <b><c:out value="${kq.soin}"/></b></c:if>
                                                    <c:if test="${kq.doRongTenCm > 0}">
                                                        <c:set var="pT" value="${kq.doRongTenCm * 100 / tsLungRong}"/>
                                                        <div class="kt-bar-row"><span>Tên</span>
                                                            <span class="kt-bar ${pT > 100 ? 'over' : ''}"><i style="width:<fmt:formatNumber value='${pT > 100 ? 100 : pT}' pattern='0'/>%"></i></span>
                                                            <span class="num"><fmt:formatNumber value="${kq.doRongTenCm}" minFractionDigits="1" maxFractionDigits="1"/> / <fmt:formatNumber value="${tsLungRong}" maxFractionDigits="0"/> cm</span></div>
                                                    </c:if>
                                                    <c:if test="${kq.doRongSoCm > 0}">
                                                        <c:set var="pS" value="${kq.doRongSoCm * 100 / tsLungRong}"/>
                                                        <div class="kt-bar-row"><span>Số</span>
                                                            <span class="kt-bar ${pS > 100 ? 'over' : ''}"><i style="width:<fmt:formatNumber value='${pS > 100 ? 100 : pS}' pattern='0'/>%"></i></span>
                                                            <span class="num"><fmt:formatNumber value="${kq.doRongSoCm}" minFractionDigits="1" maxFractionDigits="1"/> / <fmt:formatNumber value="${tsLungRong}" maxFractionDigits="0"/> cm</span></div>
                                                    </c:if>
                                                </div>
                                            </c:if>

                                            <%-- ---- Xử lý của QLSP ---- --%>
                                            <c:if test="${muc > 0}">
                                                <div class="kt-act">
                                                    <c:choose>
                                                        <c:when test="${kq.xuly == 1}">
                                                            <div class="kt-done"><i class="fa-solid fa-circle-check" style="color:#2f7d4f"></i>
                                                                <b>Đã xác nhận cho phép in</b> bởi <c:out value="${empty kq.nguoixuly ? '—' : kq.nguoixuly}"/> lúc <c:out value="${kq.ngayxuly}"/>.
                                                                <c:if test="${not empty kq.ghichuxuly}">Lý do: <i><c:out value="${kq.ghichuxuly}"/></i></c:if></div>
                                                            <c:if test="${coBang}">
                                                                <form method="post" action="${ctx}/kiemtrabocuc" style="margin-top:8px">
                                                                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                                                    <input type="hidden" name="loai" value="${kq.loainguon}"><input type="hidden" name="ma" value="${kq.manguon}">
                                                                    <input type="hidden" name="loc" value="${loc}"><input type="hidden" name="nguon" value="${nguon}"><input type="hidden" name="q" value="<c:out value='${q}'/>">
                                                                    <button type="submit" name="action" value="hoantac" class="btn btn-line btn-sm"><i class="fa-solid fa-rotate-left"></i> Hoàn tác xác nhận</button>
                                                                </form>
                                                            </c:if>
                                                        </c:when>
                                                        <c:when test="${kq.xuly == 2}">
                                                            <div class="kt-done"><i class="fa-solid fa-ban" style="color:#b3261e"></i>
                                                                <b>Đã từ chối vì lỗi.</b>
                                                                <c:if test="${not empty kq.nguoixuly}">Bởi <c:out value="${kq.nguoixuly}"/> lúc <c:out value="${kq.ngayxuly}"/>.</c:if>
                                                                <c:if test="${not empty kq.ghichuxuly}"><i><c:out value="${kq.ghichuxuly}"/></i></c:if></div>
                                                        </c:when>
                                                        <c:when test="${coBang}">
                                                            <c:if test="${kq.daDoiSauXuLy}">
                                                                <div class="kt-done" style="margin-bottom:8px"><i class="fa-solid fa-rotate" style="color:#d68a00"></i>
                                                                    Mục này đã được xử lý trước đây nhưng <b>nội dung đã thay đổi</b> - cần xem lại.</div>
                                                            </c:if>
                                                            <form method="post" action="${ctx}/kiemtrabocuc">
                                                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                                                <input type="hidden" name="loai" value="${kq.loainguon}"><input type="hidden" name="ma" value="${kq.manguon}">
                                                                <input type="hidden" name="loc" value="${loc}"><input type="hidden" name="nguon" value="${nguon}"><input type="hidden" name="q" value="<c:out value='${q}'/>">
                                                                <textarea name="ghichu" maxlength="200" placeholder="${muc == 2 ? 'Ghi chú (bắt buộc nếu vẫn cho phép in; nối thêm vào lý do khi từ chối)' : 'Ghi chú (không bắt buộc)'}"></textarea>
                                                                <div class="btns">
                                                                    <button type="submit" name="action" value="chophep" class="btn btn-green btn-sm"><i class="fa-solid fa-check"></i> Cho phép in</button>
                                                                    <c:if test="${kq.soLoi > 0 && kq.choPhepTuChoi}">
                                                                        <button type="submit" name="action" value="tuchoi" class="btn btn-red btn-sm"
                                                                                data-xacnhan="Từ chối ${kq.loainguon == 'THIETKE' ? 'thiết kế' : 'và HỦY dòng đơn'} này vì lỗi bố cục / vùng in? Khách sẽ thấy lý do."><i class="fa-solid fa-ban"></i> Từ chối vì lỗi</button>
                                                                    </c:if>
                                                                </div>
                                                            </form>
                                                        </c:when>
                                                    </c:choose>
                                                    <div class="kt-links">
                                                        <c:choose>
                                                            <c:when test="${kq.loainguon == 'THIETKE'}"><a href="${ctx}/quanlythietkemauao?q=${kq.manguon}#thietke"><i class="fa-solid fa-up-right-from-square"></i> Mở ở trang Thiết kế màu áo</a></c:when>
                                                            <c:otherwise><a href="${ctx}/quanlythietkemauao?dh=all#donmau"><i class="fa-solid fa-up-right-from-square"></i> Mở ở trang Duyệt đơn áo thiết kế</a></c:otherwise>
                                                        </c:choose>
                                                        <c:if test="${!kq.choPhepTuChoi && kq.soLoi > 0 && kq.xuly == 0}"> &middot; <span class="muted">Không còn từ chối được ở đây (đơn đã duyệt) - xử lý ở Cập nhật trạng thái đơn hàng.</span></c:if>
                                                    </div>
                                                </div>
                                            </c:if>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <%-- ===== Nhật ký xử lý ===== --%>
                    <c:if test="${coBang}">
                        <div class="box">
                            <h2><i class="fa-solid fa-clock-rotate-left"></i> Nhật ký xử lý gần đây</h2>
                            <div class="hint">Mỗi lần QLSP cho phép in / từ chối / mở lại được ghi 1 dòng (bảng <b>kiemtrabocuc</b>). Chỉ hiện 30 dòng mới nhất.</div>
                            <div class="tbl-wrap">
                                <table>
                                    <thead><tr><th>Thời gian</th><th class="left">Nguồn</th><th>Mức độ lúc xử lý</th><th>Xử lý</th><th class="left">Tóm tắt phát hiện</th><th class="left">Ghi chú</th><th>Người xử lý</th></tr></thead>
                                    <tbody>
                                        <c:if test="${empty nhatKy}"><tr><td colspan="7" class="empty">Chưa có xử lý nào.</td></tr></c:if>
                                        <c:forEach var="n" items="${nhatKy}">
                                            <tr>
                                                <td class="nowrap"><c:out value="${n.ngay}"/></td>
                                                <td class="left nowrap">${n.loainguon == 'THIETKE' ? 'Thiết kế' : 'Dòng đơn'} #${n.manguon}</td>
                                                <td><span class="kt-tag ${n.mucdo == 2 ? 'm2' : (n.mucdo == 1 ? 'm1' : 'm0')}">${n.soloi} lỗi · ${n.socanhbao} cảnh báo</span></td>
                                                <td><span class="kt-tag xl"><c:out value="${n.tenXuLy}"/></span></td>
                                                <td class="left"><c:out value="${n.tomtat}"/></td>
                                                <td class="left"><c:out value="${n.ghichuxuly}"/></td>
                                                <td class="nowrap"><c:out value="${n.nguoixuly}"/></td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </c:if>

                </div>
            </div>
        </div>

        <script src="${ctx}/js/lodi-thietkemau.js"></script>
        <script src="${ctx}/js/lodi-kiemtra-bocuc.js"></script>
    </body>
</html>
