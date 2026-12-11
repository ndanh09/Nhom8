<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<%--
    THANH TAB CHUNG của nhóm "Quản lý sản phẩm" (Áo đấu / Phụ kiện / Flash Sale / Mã vận chuyển / Vận đơn / Nhập hàng / Nhà phân phối / Kiểm tra bố cục & vùng in / Khiếu nại / Tổng hợp đồng phục / Đổi trả / Báo cáo).
    Thứ tự và tên tab chỉ sửa ở file này; tên tab trùng với tên mục tương ứng ở sidebar.
    Dùng: <jsp:include page="_sp_tabs.jsp"><jsp:param name="active" value="phukien"/></jsp:include>
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="vt" value="${sessionScope.vaiTro}"/>
<c:set var="spAct" value="${param.active}"/>
<div class="sp-tabs">
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/nguoibanservlet" class="${spAct == 'sanpham' ? 'on' : ''}">Áo đấu</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlyphukien" class="${spAct == 'phukien' ? 'on' : ''}">Phụ kiện</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlyflashsale" class="${spAct == 'flashsale' ? 'on' : ''}">Flash Sale</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlymagiamgiavanchuyen" class="${spAct == 'magiamgiavc' ? 'on' : ''}">Mã vận chuyển</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlyvandon" class="${spAct == 'vandon' ? 'on' : ''}">Vận đơn</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlynhaphang" class="${spAct == 'nhaphang' ? 'on' : ''}">Nhập hàng</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlynhaphanphoi" class="${spAct == 'nhaphanphoi' ? 'on' : ''}">Nhà phân phối</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlykhieunai" class="${spAct == 'khieunai' ? 'on' : ''}">Khiếu nại đơn hàng</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/tonghopdongphuc" class="${spAct == 'tonghop' ? 'on' : ''}">Tổng hợp đồng phục</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlydoitraservlet" class="${spAct == 'doitra' ? 'on' : ''}">Quản lý đổi trả hàng</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/quanlythietkeservlet" class="${spAct == 'thietkein' ? 'on' : ''}">Thiết kế áo theo CLB</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${param.modal == '1' ? '#baoCaoMau' : ctx}${param.modal == '1' ? '' : '/baocaodoanhthumau'}" class="${spAct == 'baocaomau' ? 'on' : ''}" ${param.modal == '1' ? 'onclick="moBaoCaoMau(event)"' : ''}>Báo cáo doanh thu theo mẫu áo</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/kiemtrabocuc" class="${spAct == 'kiemtrabocuc' ? 'on' : ''}">Kiểm tra bố cục &amp; vùng in</a></c:if>
    <c:if test="${vt == 'ADMIN' || vt == 'QUANLY'}"><a href="${ctx}/baocaodonhangdoibong" class="${spAct == 'baocaodoibong' ? 'on' : ''}">Đơn hàng theo đội bóng</a></c:if>
</div>
