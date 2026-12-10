<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<%--
    QUẢN LÝ NHÀ PHÂN PHỐI ÁO (Nike, Adidas, Puma...) - luồng Quản lý sản phẩm (QUANLY).
    Servlet: QuanLyNhaPhanPhoiServlet (/quanlynhaphanphoi). Không có ?ma= -> danh sách; có ?ma= -> chi tiết + liên kết kho hàng.
--%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý nhà phân phối - Lodi Authentic Store</title>
        <link rel="stylesheet" href="${ctx}/css/fonts.css">
        <link rel="icon" type="image/png" href="${ctx}/image/favicon.png">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
        <link rel="stylesheet" href="${ctx}/css/lodi-admin-sidebar.css">
        <link rel="stylesheet" href="${ctx}/css/lodi-nhaphanphoi.css">
    </head>
    <body>
        <div class="header">
            <div class="header-title">Quản lý sản phẩm</div>
            <div class="header-admin"><i class="fa-solid fa-crown"></i><span>Xin chào, Admin</span></div>
        </div>

        <div class="wrapper">
            <jsp:include page="_admin_sidebar.jsp"><jsp:param name="active" value="nhaphanphoi"/></jsp:include>

            <div class="main-content">
                <div class="container">

                    <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="nhaphanphoi"/></jsp:include>

                    <c:if test="${not empty success || not empty error}">
                        <div class="msg ${not empty success ? 'ok' : 'err'}">
                            <i class="${not empty success ? 'fa-solid fa-circle-check' : 'fa-solid fa-circle-exclamation'}"></i>
                            <span><c:out value="${not empty success ? success : error}"/></span>
                        </div>
                        <c:remove var="success" scope="session"/>
                        <c:remove var="error" scope="session"/>
                    </c:if>

                    <c:choose>
                        <%-- ================= CHƯA CHẠY MIGRATION ================= --%>
                        <c:when test="${chuaCaiDat}">
                            <div class="box">
                                <h1 class="page-heading">Nhà phân phối</h1>
                                <div class="msg warn" style="margin-top:14px">
                                    <i class="fa-solid fa-triangle-exclamation"></i>
                                    <span>Database chưa có bảng <b>nhaphanphoi</b>. Hãy chạy file <b>migration_nhaphanphoi.sql</b> (hoặc <b>datn_final_gop.sql</b> bản mới) rồi tải lại trang này.</span>
                                </div>
                            </div>
                        </c:when>

                        <%-- ================= CHI TIẾT 1 NHÀ PHÂN PHỐI ================= --%>
                        <c:when test="${not empty npp}">
                            <div>
                                <a class="back" href="${ctx}/quanlynhaphanphoi"><i class="fa-solid fa-arrow-left"></i> Danh sách nhà phân phối</a>
                            </div>

                            <div class="box">
                                <div class="detail-head">
                                    <div>
                                        <h1 class="page-heading"><c:out value="${npp.tennhaphanphoi}"/></h1>
                                        <div class="page-sub">
                                            Thương hiệu: <b class="brand"><c:out value="${npp.thuonghieu}"/></b>
                                            &nbsp;<span class="badge ${npp.hopTac ? 'ok' : 'stop'}"><c:out value="${npp.trangthai}"/></span>
                                        </div>
                                    </div>
                                    <div class="acts">
                                        <button type="button" class="btn btn-line btn-sm" onclick="moSua(this)"
                                                data-ma="${npp.manhaphanphoi}"
                                                data-ten="<c:out value='${npp.tennhaphanphoi}'/>" data-hang="<c:out value='${npp.thuonghieu}'/>"
                                                data-quocgia="<c:out value='${npp.quocgia}'/>" data-lienhe="<c:out value='${npp.nguoilienhe}'/>"
                                                data-sdt="<c:out value='${npp.sodienthoai}'/>" data-email="<c:out value='${npp.email}'/>"
                                                data-diachi="<c:out value='${npp.diachi}'/>" data-web="<c:out value='${npp.website}'/>"
                                                data-ghichu="<c:out value='${npp.ghichu}'/>"><i class="fa-solid fa-pen"></i> Sửa thông tin</button>
                                        <form method="post" action="${ctx}/quanlynhaphanphoi">
                                            <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                            <input type="hidden" name="action" value="trangthai">
                                            <input type="hidden" name="ma" value="${npp.manhaphanphoi}">
                                            <input type="hidden" name="tuChiTiet" value="1">
                                            <input type="hidden" name="tt" value="${npp.hopTac ? 'Tạm ngừng' : 'Hợp tác'}">
                                            <c:choose>
                                                <c:when test="${npp.hopTac}"><button type="submit" class="btn btn-red btn-sm"><i class="fa-solid fa-pause"></i> Tạm ngừng hợp tác</button></c:when>
                                                <c:otherwise><button type="submit" class="btn btn-green btn-sm"><i class="fa-solid fa-play"></i> Hợp tác lại</button></c:otherwise>
                                            </c:choose>
                                        </form>
                                    </div>
                                </div>

                                <div class="info" style="margin-top:20px">
                                    <div class="it"><div class="k">Quốc gia</div><div class="v"><c:out value="${empty npp.quocgia ? '—' : npp.quocgia}"/></div></div>
                                    <div class="it"><div class="k">Người liên hệ</div><div class="v"><c:out value="${empty npp.nguoilienhe ? '—' : npp.nguoilienhe}"/></div></div>
                                    <div class="it"><div class="k">Số điện thoại</div><div class="v"><c:out value="${empty npp.sodienthoai ? '—' : npp.sodienthoai}"/></div></div>
                                    <div class="it"><div class="k">Email</div><div class="v"><c:out value="${empty npp.email ? '—' : npp.email}"/></div></div>
                                    <div class="it"><div class="k">Website</div><div class="v">
                                            <c:choose>
                                                <c:when test="${fn:startsWith(npp.website, 'http://') || fn:startsWith(npp.website, 'https://')}"><a href="<c:out value='${npp.website}'/>" target="_blank" rel="noopener noreferrer"><c:out value="${npp.website}"/></a></c:when>
                                                <c:otherwise>—</c:otherwise>
                                            </c:choose>
                                        </div></div>
                                    <div class="it"><div class="k">Địa chỉ</div><div class="v"><c:out value="${empty npp.diachi ? '—' : npp.diachi}"/></div></div>
                                    <div class="it"><div class="k">Ghi chú</div><div class="v"><c:out value="${empty npp.ghichu ? '—' : npp.ghichu}"/></div></div>
                                    <div class="it"><div class="k">Ngày tạo</div><div class="v"><fmt:formatDate value="${npp.ngaytao}" pattern="dd/MM/yyyy"/></div></div>
                                </div>
                            </div>

                            <div class="stats">
                                <div class="stat-card info"><span class="num">${npp.soDongKho}</span><span class="lbl">Dòng kho của hãng</span></div>
                                <div class="stat-card"><span class="num"><fmt:formatNumber value="${npp.tongNhap}" pattern="#,##0"/></span><span class="lbl">Tổng SL nhập</span></div>
                                <div class="stat-card good"><span class="num"><fmt:formatNumber value="${npp.tongTon}" pattern="#,##0"/></span><span class="lbl">Tổng SL tồn</span></div>
                                <div class="stat-card ${npp.soDongTonThap > 0 ? 'bad' : ''}"><span class="num">${npp.soDongTonThap}</span><span class="lbl">Dòng tồn thấp (&lt; 10)</span></div>
                                <div class="stat-card"><span class="num">${npp.soPhieuNhap}</span><span class="lbl">Phiếu nhập</span></div>
                                <div class="stat-card warn"><span class="num"><fmt:formatNumber value="${npp.tongTienNhap}" pattern="#,##0"/> đ</span><span class="lbl">Tổng tiền đã nhập</span></div>
                            </div>

                            <%-- ----- Dòng kho đang gắn với hãng ----- --%>
                            <div class="box">
                                <h2><i class="fa-solid fa-warehouse"></i> Dòng kho của hãng này</h2>
                                <div class="hint">Các dòng ở trang <a class="back" href="${ctx}/quanlykhohangservlet">Quản lý kho hàng</a> có nhà cung cấp là <b><c:out value="${npp.tennhaphanphoi}"/></b>. Số lượng nhập / tồn vẫn sửa ở trang Kho hàng hoặc bằng phiếu Nhập hàng.</div>
                                <form method="post" action="${ctx}/quanlynhaphanphoi" id="formGo">
                                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                    <input type="hidden" name="action" value="go">
                                    <input type="hidden" name="ma" value="${npp.manhaphanphoi}">
                                    <div class="tbl-wrap">
                                        <table>
                                            <thead><tr>
                                                    <th style="width:40px"><input type="checkbox" class="chonTatCa" data-nhom="chonGo"></th>
                                                    <th class="left">Mã SP</th><th class="left">Tên sản phẩm</th><th>Size</th>
                                                    <th>SL nhập</th><th>SL tồn</th><th>Vị trí</th><th>Ngày nhập kho</th><th>Kho hàng</th>
                                                </tr></thead>
                                            <tbody>
                                                <c:if test="${empty dsKho}"><tr><td colspan="9" class="empty">Chưa có dòng kho nào gắn với hãng này. Chọn ở mục "Gán thêm dòng kho" bên dưới.</td></tr></c:if>
                                                <c:forEach var="k" items="${dsKho}">
                                                    <tr>
                                                        <td><input type="checkbox" class="chonGo" name="ids" value="${k.makho}" onchange="demChon('chonGo','btnGo')"></td>
                                                        <td class="left"><b class="brand"><c:out value="${k.masanpham}"/></b></td>
                                                        <td class="left"><c:out value="${empty k.tensanpham ? '—' : k.tensanpham}"/></td>
                                                        <td><c:out value="${empty k.kichco ? '—' : k.kichco}"/></td>
                                                        <td>${k.soluongnhap}</td>
                                                        <td><span class="badge ${k.tonThap ? 'no' : 'ok'}">${k.soluongton}</span></td>
                                                        <td><c:out value="${empty k.vitri ? '—' : k.vitri}"/></td>
                                                        <td class="nowrap"><fmt:formatDate value="${k.ngaynhapkho}" pattern="dd/MM/yyyy"/></td>
                                                        <td><c:url var="uKho" value="/quanlykhohangservlet"><c:param name="action" value="search"/><c:param name="keyword" value="${k.masanpham}"/></c:url>
                                                            <a class="btn btn-line btn-sm" href="${uKho}">Mở kho</a></td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                    <c:if test="${not empty dsKho}">
                                        <div class="bulk">
                                            <button type="submit" class="btn btn-red btn-sm" id="btnGo" disabled onclick="return confirm('Gỡ các dòng kho đã chọn khỏi nhà phân phối này?')"><i class="fa-solid fa-link-slash"></i> Gỡ khỏi hãng (<span id="btnGoSo">0</span>)</button>
                                            <span class="muted">Gỡ chỉ bỏ liên kết, không xóa dòng kho và không đổi số lượng.</span>
                                        </div>
                                    </c:if>
                                </form>
                            </div>

                            <%-- ----- Gán thêm dòng kho chưa có nhà phân phối ----- --%>
                            <div class="box">
                                <h2><i class="fa-solid fa-link"></i> Gán thêm dòng kho vào hãng</h2>
                                <div class="hint">Các dòng kho chưa thuộc nhà phân phối nào (tối đa 300 dòng). Chọn dòng rồi bấm "Gán vào hãng" - tên nhà cung cấp ở trang Kho hàng sẽ tự đổi thành <b><c:out value="${npp.tennhaphanphoi}"/></b>.</div>
                                <form method="get" action="${ctx}/quanlynhaphanphoi" class="toolbar" style="justify-content:flex-start">
                                    <input type="hidden" name="ma" value="${npp.manhaphanphoi}">
                                    <input type="text" name="kw" class="in" style="min-width:260px" placeholder="Tìm theo mã SP hoặc tên áo..." value="<c:out value='${kw}'/>">
                                    <button type="submit" class="btn btn-line"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
                                    <c:if test="${not empty kw}"><a class="btn btn-line" href="${ctx}/quanlynhaphanphoi?ma=${npp.manhaphanphoi}">Xóa lọc</a></c:if>
                                </form>
                                <form method="post" action="${ctx}/quanlynhaphanphoi" id="formGan">
                                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                    <input type="hidden" name="action" value="gan">
                                    <input type="hidden" name="ma" value="${npp.manhaphanphoi}">
                                    <div class="tbl-wrap">
                                        <table>
                                            <thead><tr>
                                                    <th style="width:40px"><input type="checkbox" class="chonTatCa" data-nhom="chonGan"></th>
                                                    <th class="left">Mã SP</th><th class="left">Tên sản phẩm</th><th>Size</th>
                                                    <th>SL nhập</th><th>SL tồn</th><th>Vị trí</th><th>Nhà cung cấp hiện ghi</th>
                                                </tr></thead>
                                            <tbody>
                                                <c:if test="${empty dsChuaGan}"><tr><td colspan="8" class="empty">Không còn dòng kho nào chưa có nhà phân phối${not empty kw ? ' khớp từ khóa' : ''}.</td></tr></c:if>
                                                <c:forEach var="k" items="${dsChuaGan}">
                                                    <tr>
                                                        <td><input type="checkbox" class="chonGan" name="ids" value="${k.makho}" onchange="demChon('chonGan','btnGan')"></td>
                                                        <td class="left"><b class="brand"><c:out value="${k.masanpham}"/></b></td>
                                                        <td class="left"><c:out value="${empty k.tensanpham ? '—' : k.tensanpham}"/></td>
                                                        <td><c:out value="${empty k.kichco ? '—' : k.kichco}"/></td>
                                                        <td>${k.soluongnhap}</td>
                                                        <td><span class="badge ${k.tonThap ? 'no' : 'ok'}">${k.soluongton}</span></td>
                                                        <td><c:out value="${empty k.vitri ? '—' : k.vitri}"/></td>
                                                        <td><c:out value="${empty k.nhacungcap ? '—' : k.nhacungcap}"/></td>
                                                    </tr>
                                                </c:forEach>
                                            </tbody>
                                        </table>
                                    </div>
                                    <c:if test="${not empty dsChuaGan}">
                                        <div class="bulk">
                                            <button type="submit" class="btn btn-gold btn-sm" id="btnGan" disabled><i class="fa-solid fa-link"></i> Gán vào hãng (<span id="btnGanSo">0</span>)</button>
                                        </div>
                                    </c:if>
                                </form>
                            </div>

                            <%-- ----- Lịch sử phiếu nhập ----- --%>
                            <div class="box">
                                <h2><i class="fa-solid fa-boxes-packing"></i> Phiếu nhập hàng của hãng</h2>
                                <div class="hint">30 phiếu gần nhất. Lập phiếu mới ở tab <a class="back" href="${ctx}/quanlynhaphang">Nhập hàng</a>: gõ nhà cung cấp là <b><c:out value="${npp.tennhaphanphoi}"/></b> thì phiếu tự liên kết về đây.</div>
                                <div class="tbl-wrap">
                                    <table>
                                        <thead><tr><th>Mã phiếu</th><th>Ngày nhập</th><th>Người lập</th><th>Tổng SL</th><th>Tổng tiền</th><th>Trạng thái</th><th class="left">Ghi chú</th></tr></thead>
                                        <tbody>
                                            <c:if test="${empty dsPhieu}"><tr><td colspan="7" class="empty">Chưa có phiếu nhập nào của hãng này.</td></tr></c:if>
                                            <c:forEach var="p" items="${dsPhieu}">
                                                <tr>
                                                    <td><b class="brand">#${p.maphieunhap}</b></td>
                                                    <td class="nowrap"><fmt:formatDate value="${p.ngaynhap}" pattern="dd/MM/yyyy"/></td>
                                                    <td><c:out value="${empty p.nguoinhap ? '—' : p.nguoinhap}"/></td>
                                                    <td>${p.tongsoluong}</td>
                                                    <td class="nowrap"><fmt:formatNumber value="${p.tongtien}" pattern="#,##0"/> đ</td>
                                                    <td><span class="badge ${p.daHuy ? 'no' : 'ok'}"><c:out value="${p.trangthai}"/></span></td>
                                                    <td class="left"><c:out value="${empty p.ghichu ? '—' : p.ghichu}"/></td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </c:when>

                        <%-- ================= DANH SÁCH ================= --%>
                        <c:otherwise>
                            <div>
                                <h1 class="page-heading">Nhà phân phối áo</h1>
                                <div class="page-sub">Quản lý các hãng cung cấp áo (Nike, Adidas, Puma...). Mỗi nhà phân phối liên kết với dòng kho và phiếu nhập hàng, xem được hãng đang còn bao nhiêu hàng trong kho.</div>
                            </div>

                            <div class="stats">
                                <a class="stat-card info ${empty tt ? 'on' : ''}" href="${ctx}/quanlynhaphanphoi"><span class="num">${tkTong}</span><span class="lbl">Nhà phân phối</span></a>
                                <a class="stat-card good ${tt == 'Hợp tác' ? 'on' : ''}" href="${ctx}/quanlynhaphanphoi?tt=H%E1%BB%A3p+t%C3%A1c"><span class="num">${tkHopTac}</span><span class="lbl">Đang hợp tác</span></a>
                                <a class="stat-card ${tt == 'Tạm ngừng' ? 'on' : ''}" href="${ctx}/quanlynhaphanphoi?tt=T%E1%BA%A1m+ng%E1%BB%ABng"><span class="num">${tkTamNgung}</span><span class="lbl">Tạm ngừng</span></a>
                                <div class="stat-card"><span class="num">${tkDongKho}</span><span class="lbl">Dòng kho đã liên kết</span></div>
                                <div class="stat-card good"><span class="num"><fmt:formatNumber value="${tkTongTon}" pattern="#,##0"/></span><span class="lbl">Tổng SL tồn</span></div>
                                <div class="stat-card ${tkTonThap > 0 ? 'bad' : ''}"><span class="num">${tkTonThap}</span><span class="lbl">Dòng tồn thấp</span></div>
                            </div>

                            <div class="box">
                                <div class="toolbar">
                                    <button type="button" class="btn btn-gold" onclick="moThem()"><i class="fa-solid fa-plus"></i> Thêm nhà phân phối</button>
                                    <form method="get" action="${ctx}/quanlynhaphanphoi">
                                        <input type="text" name="keyword" class="in" style="min-width:260px" placeholder="Tìm hãng, tên, quốc gia, liên hệ..." value="<c:out value='${keyword}'/>">
                                        <select name="tt" class="in">
                                            <option value="">Tất cả trạng thái</option>
                                            <option value="Hợp tác" ${tt == 'Hợp tác' ? 'selected' : ''}>Hợp tác</option>
                                            <option value="Tạm ngừng" ${tt == 'Tạm ngừng' ? 'selected' : ''}>Tạm ngừng</option>
                                        </select>
                                        <button type="submit" class="btn btn-line"><i class="fa-solid fa-magnifying-glass"></i> Tìm</button>
                                        <c:if test="${not empty keyword || not empty tt}"><a class="btn btn-line" href="${ctx}/quanlynhaphanphoi">Xóa lọc</a></c:if>
                                    </form>
                                </div>

                                <div class="tbl-wrap">
                                    <table>
                                        <thead><tr>
                                                <th class="left">Thương hiệu</th><th class="left">Nhà phân phối</th><th class="left">Liên hệ</th>
                                                <th>Dòng kho</th><th>SL nhập</th><th>SL tồn</th><th>Phiếu nhập</th><th>Trạng thái</th><th>Thao tác</th>
                                            </tr></thead>
                                        <tbody>
                                            <c:if test="${empty dsNpp}"><tr><td colspan="9" class="empty">Không có nhà phân phối nào phù hợp.</td></tr></c:if>
                                            <c:forEach var="n" items="${dsNpp}">
                                                <tr>
                                                    <td class="left"><b class="brand"><c:out value="${n.thuonghieu}"/></b><c:if test="${not empty n.quocgia}"><div class="muted"><c:out value="${n.quocgia}"/></div></c:if></td>
                                                    <td class="left"><a class="back" href="${ctx}/quanlynhaphanphoi?ma=${n.manhaphanphoi}"><c:out value="${n.tennhaphanphoi}"/></a></td>
                                                    <td class="left">
                                                        <c:if test="${not empty n.nguoilienhe}"><div><c:out value="${n.nguoilienhe}"/></div></c:if>
                                                        <c:if test="${not empty n.sodienthoai}"><div class="muted"><c:out value="${n.sodienthoai}"/></div></c:if>
                                                        <c:if test="${not empty n.email}"><div class="muted"><c:out value="${n.email}"/></div></c:if>
                                                        <c:if test="${empty n.nguoilienhe && empty n.sodienthoai && empty n.email}"><span class="muted">Chưa có</span></c:if>
                                                    </td>
                                                    <td>${n.soDongKho}</td>
                                                    <td><fmt:formatNumber value="${n.tongNhap}" pattern="#,##0"/></td>
                                                    <td><span class="badge ${n.soDongTonThap > 0 ? 'no' : 'ok'}" title="${n.soDongTonThap} dòng tồn thấp"><fmt:formatNumber value="${n.tongTon}" pattern="#,##0"/></span></td>
                                                    <td>${n.soPhieuNhap}</td>
                                                    <td><span class="badge ${n.hopTac ? 'ok' : 'stop'}"><c:out value="${n.trangthai}"/></span></td>
                                                    <td>
                                                        <div class="acts">
                                                            <a class="btn btn-line btn-sm" href="${ctx}/quanlynhaphanphoi?ma=${n.manhaphanphoi}">Chi tiết</a>
                                                            <button type="button" class="btn btn-line btn-sm" onclick="moSua(this)"
                                                                    data-ma="${n.manhaphanphoi}"
                                                                    data-ten="<c:out value='${n.tennhaphanphoi}'/>" data-hang="<c:out value='${n.thuonghieu}'/>"
                                                                    data-quocgia="<c:out value='${n.quocgia}'/>" data-lienhe="<c:out value='${n.nguoilienhe}'/>"
                                                                    data-sdt="<c:out value='${n.sodienthoai}'/>" data-email="<c:out value='${n.email}'/>"
                                                                    data-diachi="<c:out value='${n.diachi}'/>" data-web="<c:out value='${n.website}'/>"
                                                                    data-ghichu="<c:out value='${n.ghichu}'/>">Sửa</button>
                                                            <form method="post" action="${ctx}/quanlynhaphanphoi">
                                                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                                                <input type="hidden" name="action" value="trangthai">
                                                                <input type="hidden" name="ma" value="${n.manhaphanphoi}">
                                                                <input type="hidden" name="tt" value="${n.hopTac ? 'Tạm ngừng' : 'Hợp tác'}">
                                                                <button type="submit" class="btn btn-sm ${n.hopTac ? 'btn-red' : 'btn-green'}">${n.hopTac ? 'Tạm ngừng' : 'Hợp tác lại'}</button>
                                                            </form>
                                                            <form method="post" action="${ctx}/quanlynhaphanphoi" onsubmit="return confirm('Xóa nhà phân phối này? (Chỉ xóa được khi chưa có dòng kho / phiếu nhập nào gắn với hãng)')">
                                                                <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                                                                <input type="hidden" name="action" value="xoa">
                                                                <input type="hidden" name="ma" value="${n.manhaphanphoi}">
                                                                <button type="submit" class="btn btn-red btn-sm"><i class="fa-solid fa-trash"></i></button>
                                                            </form>
                                                        </div>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <%-- ================= HỘP THOẠI THÊM / SỬA ================= --%>
        <c:if test="${not chuaCaiDat}">
            <div class="ov" id="ovForm">
                <form class="modal-box" method="post" action="${ctx}/quanlynhaphanphoi" id="formNpp" autocomplete="off">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>">
                    <input type="hidden" name="action" id="fAction" value="them">
                    <input type="hidden" name="ma" id="fMa" value="">
                    <div class="mh"><h3 id="fTieuDe">Thêm nhà phân phối</h3><button type="button" onclick="dongForm()" aria-label="Đóng">&times;</button></div>
                    <div class="mb">
                        <div class="grid2">
                            <div class="fg"><label>Tên nhà phân phối <i class="req">*</i></label><input class="in" type="text" name="tennhaphanphoi" id="fTen" maxlength="100" required placeholder="Ví dụ: Nike"></div>
                            <div class="fg"><label>Thương hiệu (hãng áo) <i class="req">*</i></label><input class="in" type="text" name="thuonghieu" id="fHang" maxlength="100" required placeholder="Ví dụ: Nike, Adidas, Puma"></div>
                        </div>
                        <div class="muted" style="margin-top:-6px">Tên này sẽ hiện ở ô "Nhà cung cấp" của trang Kho hàng; gõ trùng tên là dòng kho / phiếu nhập tự liên kết.</div>
                        <div class="grid2">
                            <div class="fg"><label>Quốc gia</label><input class="in" type="text" name="quocgia" id="fQuocGia" maxlength="100"></div>
                            <div class="fg"><label>Người liên hệ</label><input class="in" type="text" name="nguoilienhe" id="fLienHe" maxlength="100"></div>
                        </div>
                        <div class="grid2">
                            <div class="fg"><label>Số điện thoại</label><input class="in" type="text" name="sodienthoai" id="fSdt" maxlength="20"></div>
                            <div class="fg"><label>Email</label><input class="in" type="text" name="email" id="fEmail" maxlength="100"></div>
                        </div>
                        <div class="grid2">
                            <div class="fg"><label>Website</label><input class="in" type="text" name="website" id="fWeb" maxlength="150" placeholder="https://..."></div>
                            <div class="fg" id="fgTrangThai"><label>Trạng thái</label>
                                <select class="in" name="trangthai" id="fTrangThai"><option value="Hợp tác">Hợp tác</option><option value="Tạm ngừng">Tạm ngừng</option></select></div>
                        </div>
                        <div class="fg"><label>Địa chỉ</label><input class="in" type="text" name="diachi" id="fDiaChi" maxlength="255"></div>
                        <div class="fg"><label>Ghi chú</label><textarea class="in" name="ghichu" id="fGhiChu" maxlength="500" placeholder="Ví dụ: chính sách chiết khấu, thời gian giao hàng..."></textarea></div>
                    </div>
                    <div class="mf">
                        <button type="button" class="btn btn-line" onclick="dongForm()">Hủy</button>
                        <button type="submit" class="btn btn-gold">Lưu</button>
                    </div>
                </form>
            </div>
        </c:if>

        <script>
            var ov = document.getElementById('ovForm');
            function dat(id, v) { document.getElementById(id).value = v || ''; }
            function moThem() {
                document.getElementById('formNpp').reset();
                dat('fAction', 'them'); dat('fMa', '');
                document.getElementById('fTieuDe').textContent = 'Thêm nhà phân phối';
                document.getElementById('fgTrangThai').style.display = '';
                ov.classList.add('show');
                document.getElementById('fTen').focus();
            }
            function moSua(b) {
                var d = b.dataset;
                document.getElementById('formNpp').reset();
                dat('fAction', 'sua'); dat('fMa', d.ma);
                dat('fTen', d.ten); dat('fHang', d.hang); dat('fQuocGia', d.quocgia); dat('fLienHe', d.lienhe);
                dat('fSdt', d.sdt); dat('fEmail', d.email); dat('fDiaChi', d.diachi); dat('fWeb', d.web); dat('fGhiChu', d.ghichu);
                document.getElementById('fTieuDe').textContent = 'Sửa nhà phân phối';
                document.getElementById('fgTrangThai').style.display = 'none';   // đổi trạng thái bằng nút riêng
                ov.classList.add('show');
            }
            function dongForm() { if (ov) ov.classList.remove('show'); }
            if (ov) {
                ov.addEventListener('mousedown', function (e) { if (e.target === ov) dongForm(); });
                document.addEventListener('keydown', function (e) { if (e.key === 'Escape') dongForm(); });
            }

            // Chọn dòng kho để gán / gỡ
            function demChon(lop, nut) {
                var n = document.querySelectorAll('.' + lop + ':checked').length;
                var b = document.getElementById(nut);
                if (b) { b.disabled = (n === 0); }
                var so = document.getElementById(nut + 'So');
                if (so) { so.textContent = n; }
            }
            document.querySelectorAll('.chonTatCa').forEach(function (cb) {
                cb.addEventListener('change', function () {
                    var lop = cb.getAttribute('data-nhom');
                    document.querySelectorAll('.' + lop).forEach(function (c) { c.checked = cb.checked; });
                    demChon(lop, lop === 'chonGo' ? 'btnGo' : 'btnGan');
                });
            });
        </script>
    </body>
</html>
