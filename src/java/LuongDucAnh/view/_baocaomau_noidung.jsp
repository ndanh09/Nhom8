<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%-- Phần NỘI DUNG báo cáo doanh thu theo mẫu áo (thẻ tổng quan + bảng). Dùng chung cho
     trang riêng /baocaodoanhthumau và phần nhúng trong trang Quản lý sản phẩm (nguoiban.jsp). --%>
<div class="stat-row">
    <div class="stat"><div class="n"><fmt:formatNumber value="${tongDoanhThu}" type="number"/>đ</div><div class="l">Tổng doanh thu (đã nhận hàng)</div></div>
    <div class="stat"><div class="n"><fmt:formatNumber value="${tongSoLuongDat}" type="number"/></div><div class="l">Tổng số lượng áo đặt</div></div>
    <div class="stat"><div class="n"><fmt:formatNumber value="${tongDaBan}" type="number"/></div><div class="l">Số áo đã nhận hàng</div></div>
    <div class="stat"><div class="n"><c:out value="${soMauCoDon}"/></div><div class="l">Mẫu áo có đơn</div></div>
</div>
<div class="bc-tablewrap">
    <table>
        <thead>
            <tr>
                <th>Hạng</th>
                <th>Ảnh</th>
                <th>Mẫu áo</th>
                <th>Số lượng đặt theo size</th>
                <th>Số lượng đặt</th>
                <th>Đã nhận hàng</th>
                <th>Doanh thu</th>
                <th>Tỷ trọng</th>
                <th><c:choose><c:when test="${sapxep == 'soluong'}">Biểu đồ số lượng đặt</c:when><c:otherwise>Biểu đồ doanh thu</c:otherwise></c:choose></th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="m" items="${dsBaoCao}" varStatus="st">
                <tr>
                    <td><span class="bc-rank ${st.index == 0 ? 'r1' : ''}">${st.index + 1}</span></td>
                    <td><img class="thumb-sm" src="${pageContext.request.contextPath}/image/<c:out value='${not empty m.hinhanh ? m.hinhanh : "default-prod.png"}'/>" alt=""></td>
                    <td style="text-align:left;">
                        <div class="bc-name"><c:out value="${m.tensanpham}"/></div>
                        <div class="bc-code"><c:out value="${m.magoc}"/> · <c:out value="${m.danhmuc}"/></div>
                    </td>
                    <td class="bc-sizes"><c:choose><c:when test="${not empty m.chuoiSize}"><c:out value="${m.chuoiSize}"/></c:when><c:otherwise>-</c:otherwise></c:choose></td>
                    <td class="bc-qty"><fmt:formatNumber value="${m.soLuongDat}" type="number"/></td>
                    <td><fmt:formatNumber value="${m.soLuongDaBan}" type="number"/></td>
                    <td class="bc-money"><fmt:formatNumber value="${m.doanhThu}" type="number"/>đ</td>
                    <td class="bc-share">
                        DT: <fmt:formatNumber value="${m.tyTrongDoanhThu}" maxFractionDigits="1"/>%<br>
                        SL: <fmt:formatNumber value="${m.tyTrongSoLuongDat}" maxFractionDigits="1"/>%
                    </td>
                    <td class="bc-barwrap">
                        <div class="bc-bar ${sapxep == 'soluong' ? 'qty' : ''}"><span style="width:${m.phanTramThanh}%"></span></div>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty dsBaoCao}">
                <tr><td colspan="9" class="bc-empty">Chưa có mẫu áo nào có đơn trong điều kiện lọc này.</td></tr>
            </c:if>
            <c:if test="${not empty dsBaoCao}">
                <tr class="bc-total">
                    <td colspan="4" style="text-align:right;">TỔNG CỘNG</td>
                    <td><fmt:formatNumber value="${tongSoLuongDat}" type="number"/></td>
                    <td><fmt:formatNumber value="${tongDaBan}" type="number"/></td>
                    <td><fmt:formatNumber value="${tongDoanhThu}" type="number"/>đ</td>
                    <td colspan="2"></td>
                </tr>
            </c:if>
        </tbody>
    </table>
</div>
