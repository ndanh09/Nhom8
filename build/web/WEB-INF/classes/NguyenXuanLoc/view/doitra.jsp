<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Đổi trả hàng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-inan.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="doitra"/></jsp:include>
<main class="container">
  <h2 class="section-title">Đổi trả hàng<small>YÊU CẦU TRẢ HÀNG CỦA BẠN</small></h2>

  <c:if test="${not empty doiTraThongBao}">
    <div class="alert success" style="display:flex"><span class="ico">&#10003;</span><div><c:out value="${doiTraThongBao}"/></div></div>
  </c:if>
  <c:if test="${not empty doiTraLoi}">
    <div class="alert error" style="display:flex"><span class="ico">!</span><div><c:out value="${doiTraLoi}"/></div></div>
  </c:if>

  <div class="alert" style="display:flex;margin:12px 0;"><span class="ico">i</span><div>
    <b>Chính sách đổi trả:</b> chỉ áp dụng cho sản phẩm <b>bị lỗi</b> (rách, sút chỉ, phai màu, hỏng khóa/nút, giao sai...)
    và trong vòng <b>${soNgayDoiTra} ngày</b> kể từ khi bạn nhận hàng. Bạn có thể chọn <b>hoàn tiền</b> hoặc
    <b>đổi sản phẩm mới</b> (cùng mẫu, cùng size). Sản phẩm không lỗi sẽ không được đổi trả.
  </div></div>

  <h3 style="margin:18px 0 12px;">Sản phẩm có thể trả</h3>
  <div class="table-scroll">
    <table class="data-table">
      <thead>
        <tr>
          <th>Đơn hàng</th>
          <th>Sản phẩm</th>
          <th>Size</th>
          <th>SL</th>
          <th>Thành tiền</th>
          <th>Hạn đổi trả</th>
          <th>Yêu cầu (sản phẩm lỗi)</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="sp" items="${dsCoTheTra}">
          <tr>
            <td>#ORD-${sp.madonhang}</td>
            <td><c:out value="${empty sp.tensanpham ? sp.masanpham : sp.tensanpham}"/><c:set var="inItem" value="${sp.dongIn}"/><c:set var="showTienDoIn" value="true"/><%@ include file="_inan_dong.jspf" %></td>
            <td><c:out value="${sp.kichco}"/></td>
            <td>${sp.soluong}</td>
            <td class="gold"><b><fmt:formatNumber value="${sp.thanhTien}" type="number" groupingUsed="true"/>đ</b></td>
            <td><fmt:formatDate value="${sp.hantra}" pattern="dd/MM/yyyy HH:mm"/></td>
            <td>
              <form action="${pageContext.request.contextPath}/doitraservlet" method="POST" class="form-doitra" enctype="multipart/form-data" style="display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin:0;" onsubmit="return xacNhanDoiTra(this);">
                <input type="hidden" name="matrangthai" value="${sp.matrangthai}">
                <select name="lydo" required>
                  <option value="">-- Chọn lỗi của sản phẩm --</option>
                  <c:forEach var="ld" items="${dsLyDoLoi}">
                    <option value="<c:out value='${ld}'/>"><c:out value="${ld}"/></option>
                  </c:forEach>
                </select>
                <input type="text" name="chitiet" maxlength="400" minlength="10" required placeholder="Mô tả lỗi (bắt buộc, tối thiểu 10 ký tự)">
                <label style="flex-basis:100%;font-size:13px;">Ảnh chụp sản phẩm lỗi <b style="color:#b3261e;">(bắt buộc)</b>:
                  <input type="file" name="hinhanh" accept="image/*" required style="display:block;margin-top:4px;max-width:100%;">
                </label>
                <label style="white-space:nowrap;"><input type="radio" name="hinhthuc" value="HOAN_TIEN" checked> Hoàn tiền</label>
                <label style="white-space:nowrap;"><input type="radio" name="hinhthuc" value="DOI_SAN_PHAM"> Đổi sản phẩm mới</label>
                <button type="submit" class="btn mini ghost">Gửi yêu cầu</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty dsCoTheTra}">
          <tr><td colspan="7" class="empty-text">Không có sản phẩm nào còn trong hạn ${soNgayDoiTra} ngày kể từ khi nhận hàng.</td></tr>
        </c:if>
      </tbody>
    </table>
  </div>

  <h3 style="margin:32px 0 12px;">Yêu cầu đã gửi</h3>
  <div class="table-scroll">
    <table class="data-table">
      <thead>
        <tr>
          <th>Mã YC</th>
          <th>Ngày gửi</th>
          <th>Sản phẩm</th>
          <th>Hình thức</th>
          <th>Lý do</th>
          <th>Ảnh lỗi</th>
          <th>Trạng thái</th>
          <th>Phản hồi</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="yc" items="${dsYeuCau}">
          <tr>
            <td>#${yc.id}</td>
            <td><fmt:formatDate value="${yc.ngaytao}" pattern="dd/MM/yyyy HH:mm"/></td>
            <td><c:out value="${empty yc.tensanpham ? yc.masanpham : yc.tensanpham}"/> (${yc.kichco}) x${yc.soluong}<c:set var="inItem" value="${yc.dongIn}"/><c:set var="showTienDoIn" value="true"/><%@ include file="_inan_dong.jspf" %></td>
            <td>
              <c:choose>
                <c:when test="${yc.doiSanPham}">Đổi sản phẩm mới (size <c:out value="${yc.kichco}"/>)</c:when>
                <c:otherwise>Hoàn tiền</c:otherwise>
              </c:choose>
            </td>
            <td><c:out value="${yc.lydo}"/></td>
            <td>
              <c:choose>
                <c:when test="${not empty yc.hinhanh}"><a href="${pageContext.request.contextPath}/image/${fn:escapeXml(yc.hinhanh)}" target="_blank" rel="noopener"><img src="${pageContext.request.contextPath}/image/${fn:escapeXml(yc.hinhanh)}" alt="Ảnh sản phẩm lỗi" style="width:64px;height:64px;object-fit:cover;border-radius:6px;border:1px solid #d8cfb2;"></a></c:when>
                <c:otherwise>-</c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${yc.trangthai == 'CHO_DUYET'}"><span class="badge status-pending">Chờ duyệt</span></c:when>
                <c:when test="${yc.trangthai == 'DA_DUYET'}"><span class="badge status-completed"><c:out value="${yc.doiSanPham ? 'Đã duyệt - cửa hàng sẽ gửi sản phẩm mới' : 'Đã duyệt - cửa hàng sẽ hoàn tiền cho bạn'}"/></span></c:when>
                <c:otherwise><span class="badge status-cancelled">Bị từ chối</span></c:otherwise>
              </c:choose>
            </td>
            <td><c:out value="${empty yc.phanhoi ? '-' : yc.phanhoi}"/></td>
          </tr>
        </c:forEach>
        <c:if test="${empty dsYeuCau}">
          <tr><td colspan="8" class="empty-text">Bạn chưa gửi yêu cầu trả hàng nào.</td></tr>
        </c:if>
      </tbody>
    </table>
  </div>

  <script>
    function xacNhanDoiTra(form) {
      var anh = form.querySelector('input[name="hinhanh"]');
      if (!anh || !anh.files || anh.files.length === 0) {
        alert('Vui lòng đính kèm ảnh chụp sản phẩm bị lỗi.');
        return false;
      }
      if (anh.files[0].type.indexOf('image/') !== 0) {
        alert('File đính kèm phải là ảnh.');
        return false;
      }
      if (anh.files[0].size > 5 * 1024 * 1024) {
        alert('Ảnh quá lớn (tối đa 5MB). Vui lòng chọn ảnh nhỏ hơn.');
        return false;
      }
      var doi = form.querySelector('input[name="hinhthuc"]:checked').value === 'DOI_SAN_PHAM';
      return confirm(doi ? 'Gửi yêu cầu ĐỔI SẢN PHẨM MỚI cho sản phẩm lỗi này?' : 'Gửi yêu cầu HOÀN TIỀN cho sản phẩm lỗi này?');
    }
  </script>
</main>

<jsp:include page="_lodi_footer.jsp"/>
<div class="back-top" onclick="window.scrollTo({top:0,behavior:'smooth'})">&#8593;</div>
<script>
            window.addEventListener("scroll", function () {
                const btn = document.querySelector(".back-top");
                if (window.scrollY > 300) {
                    btn.style.display = "flex";
                } else {
                    btn.style.display = "none";
                }
            });

            const userMenu = document.getElementById("userMenu");
            if (userMenu) {
                userMenu.addEventListener("click", function (e) {
                    e.stopPropagation();
                    this.classList.toggle("active");
                });
                document.addEventListener("click", function () {
                    userMenu.classList.remove("active");
                });
            }

            const searchInput = document.getElementById("searchInput");
            const searchResult = document.getElementById("searchResult");
            const allProducts = document.querySelectorAll("#allProductsData .sp-item");

            function removeVietnamese(str) {
                return str
                    .normalize("NFD")
                    .replace(/[̀-ͯ]/g, "")
                    .toLowerCase();
            }

            if (searchInput) {
                searchInput.addEventListener("keyup", function () {
                    let keyword = removeVietnamese(this.value.trim());
                    searchResult.innerHTML = "";
                    if (keyword === "") {
                        searchResult.style.display = "none";
                        return;
                    }
                    let count = 0;
                    allProducts.forEach(sp => {
                        let name = sp.getAttribute("data-name");
                        if (name) {
                            let nameSearch = removeVietnamese(name);
                            if (nameSearch.includes(keyword)) {
                                let item = document.createElement("div");
                                item.className = "search-item";
                                item.innerHTML = name;
                                item.onclick = function () {
                                    window.location.href = "${pageContext.request.contextPath}/nguoidungservlet?highlight=" + encodeURIComponent(name);
                                };
                                searchResult.appendChild(item);
                                count++;
                            }
                        }
                    });
                    if (count > 0) {
                        searchResult.style.display = "block";
                    } else {
                        searchResult.innerHTML = '<div class="search-item">Không tìm thấy sản phẩm phù hợp</div>';
                        searchResult.style.display = "block";
                    }
                });

                document.addEventListener("click", function (e) {
                    if (!searchInput.contains(e.target) && !searchResult.contains(e.target)) {
                        searchResult.style.display = "none";
                    }
                });
            }
        </script>
</body>
</html>