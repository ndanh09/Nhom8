<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<c:if test="${empty soDu}">
  <c:redirect url="/diemthuong"/>
</c:if>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Điểm thưởng - LODI AUTHENTIC STORE</title>
<link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
</head>
<body>
<jsp:include page="_lodi_header.jsp"><jsp:param name="active" value="diemthuong"/></jsp:include>
<main class="container">
  <h2 class="section-title">Điểm thưởng<small>ĐIỂM TÍCH LŨY CỦA BẠN</small></h2>

  <div style="margin-bottom:28px;">
    <div>Điểm hiện có</div>
    <div class="gold" style="font-size:36px; font-weight:bold;">
      <fmt:formatNumber value="${soDu}" type="number" groupingUsed="true"/> điểm
    </div>
    <div>
      Tương đương
      <b class="gold"><fmt:formatNumber value="${soDu * giaTriMotDiem}" type="number" groupingUsed="true"/>đ</b>
      khi thanh toán
    </div>
    <p style="font-size:13px; opacity:.8; margin-top:10px;">
      Mua mỗi <fmt:formatNumber value="${tienMoiDiem}" type="number" groupingUsed="true"/>đ được 1 điểm.
      1 điểm giảm <fmt:formatNumber value="${giaTriMotDiem}" type="number" groupingUsed="true"/>đ cho đơn hàng tiếp theo.
    </p>
  </div>

  <h3 style="margin-bottom:12px;">Lịch sử điểm</h3>
  <div class="table-scroll">
    <table class="data-table">
      <thead>
        <tr>
          <th>Ngày</th>
          <th>Nội dung</th>
          <th>Đơn hàng</th>
          <th>Điểm</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="ls" items="${dsLichSu}">
          <tr>
            <td><fmt:formatDate value="${ls.ngay}" pattern="dd/MM/yyyy HH:mm"/></td>
            <td><c:out value="${ls.ghiChu}"/></td>
            <td>
              <c:choose>
                <c:when test="${not empty ls.madonhang}">
                  <a href="${pageContext.request.contextPath}/hoadonservlet?madonhang=${ls.madonhang}" class="btn mini dark">Xem hóa đơn</a>
                </c:when>
                <c:otherwise>-</c:otherwise>
              </c:choose>
            </td>
            <td>
              <c:choose>
                <c:when test="${ls.loai == 'CONG'}">
                  <b style="color:#4caf50;">+${ls.soDiem}</b>
                </c:when>
                <c:otherwise>
                  <b style="color:#e57373;">-${ls.soDiem}</b>
                </c:otherwise>
              </c:choose>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty dsLichSu}">
          <tr>
            <td colspan="4" class="empty-text">Bạn chưa có giao dịch điểm nào. <a href="${pageContext.request.contextPath}/nguoidungservlet" class="gold"><b>Mua sắm ngay</b></a></td>
          </tr>
        </c:if>
      </tbody>
    </table>
  </div>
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
