<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<c:if test="${sessionScope.vaiTro != 'QUANLY' && sessionScope.vaiTro != 'ADMIN'}"><c:redirect url="/view/dangnhap.jsp"/></c:if>
<%--
    DEMO API GIAO HÀNG NHANH (môi trường test) - chỉ tính phí vận chuyển, KHÔNG tạo đơn.
    Servlet: GhnPhiServlet (/ghnphi). Lớp gọi API: util.GhnClient. Cấu hình: xem HUONG_DAN_GHN.md.
--%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Demo API Giao Hàng Nhanh - Lodi Authentic Store</title>
        <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
        <style>
            * { margin:0; padding:0; box-sizing:border-box; font-family:var(--font-body, "Segoe UI", Arial, sans-serif); }
            body { background:#e7e2d2; color:#1c1b18; padding:32px 16px; }
            .box { max-width:720px; margin:0 auto; background:#fff; border-radius:0; border-top:4px solid #b8892b; padding:28px; box-shadow:0 4px 18px rgba(0,0,0,.08); }
            h1 { font-size:22px; margin-bottom:6px; }
            .sub { color:#6b6657; font-size:14px; margin-bottom:18px; line-height:1.5; }
            label { display:block; font-weight:700; font-size:13px; margin:14px 0 6px; }
            select, input { width:100%; padding:10px 12px; border:1px solid #cfc7b0; border-radius:0; font-size:15px; background:#faf8f2; }
            button { margin-top:18px; width:100%; padding:12px; border:0; border-radius:0; background:#111; color:#e8c15a; font-weight:700; font-size:15px; cursor:pointer; }
            button:disabled { opacity:.5; cursor:not-allowed; }
            .kq { margin-top:20px; padding:16px; border-radius:0; background:#faf5e4; border:1px solid #e3d5a0; display:none; }
            .kq .phi { font-size:28px; font-weight:800; color:#8a6410; }
            .loi { margin-top:16px; padding:12px; border-radius:0; background:#fdecea; color:#a02117; display:none; font-size:14px; }
            .canhbao { margin-bottom:14px; padding:12px; border-radius:0; background:#fff3cd; color:#7a5b00; font-size:14px; }
            pre { margin-top:10px; font-size:12px; max-height:220px; overflow:auto; background:#fff; padding:10px; border-radius:0; white-space:pre-wrap; word-break:break-all; }
            a.back { display:inline-block; margin-top:16px; color:#8a6410; font-size:14px; }
        </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts-retro.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-admin-retro.css">
    </head>
    <body>
        <div class="box">
            <h1>Demo API Giao Hàng Nhanh (môi trường test)</h1>
            <p class="sub">Chọn địa chỉ nhận và khối lượng, hệ thống gọi API GHN để báo phí vận chuyển.
                Chỉ báo giá, <b>không tạo đơn</b> nên không phát sinh chi phí.</p>

            <c:if test="${not daCauHinh}">
                <div class="canhbao">Chưa cấu hình <b>GHN_TOKEN</b> và <b>GHN_SHOP_ID</b>. Xem file HUONG_DAN_GHN.md rồi chạy lại Tomcat.</div>
            </c:if>

            <label for="tinh">Tỉnh / Thành phố</label>
            <select id="tinh"><option value="">Đang tải...</option></select>
            <label for="quan">Quận / Huyện</label>
            <select id="quan" disabled><option value="">Chọn tỉnh trước</option></select>
            <label for="phuong">Phường / Xã</label>
            <select id="phuong" disabled><option value="">Chọn quận trước</option></select>
            <label for="gram">Khối lượng (gram)</label>
            <input id="gram" type="number" min="1" value="600">

            <button id="btn" type="button" disabled>Tính phí vận chuyển</button>

            <div id="loi" class="loi"></div>
            <div id="kq" class="kq">
                <div>Phí vận chuyển GHN báo giá</div>
                <div class="phi" id="phi"></div>
                <details><summary style="margin-top:10px;cursor:pointer;font-size:13px;">Xem phản hồi gốc của GHN</summary><pre id="raw"></pre></details>
            </div>
            <a class="back" href="${pageContext.request.contextPath}/quanlyvandon">&larr; Về Quản lý vận chuyển</a>
        </div>

        <script>
            var BASE = '${pageContext.request.contextPath}/ghnphi';
            var $ = function (id) { return document.getElementById(id); };

            function hienLoi(msg) { var e = $('loi'); e.textContent = msg; e.style.display = msg ? 'block' : 'none'; }

            function goi(query) {
                return fetch(BASE + '?' + query, {credentials: 'same-origin'})
                    .then(function (r) { return r.text(); })
                    .then(function (t) {
                        var j; try { j = JSON.parse(t); } catch (e) { throw new Error('Phản hồi không hợp lệ (có thể hết phiên đăng nhập).'); }
                        if (j.loi) throw new Error(j.loi);
                        if (j.code !== 200) throw new Error(j.message || ('GHN báo lỗi mã ' + j.code));
                        return j;
                    });
            }

            function nap(select, ds, layGiaTri, layTen, macDinh) {
                select.innerHTML = '<option value="">' + macDinh + '</option>';
                ds.forEach(function (x) {
                    var o = document.createElement('option');
                    o.value = layGiaTri(x); o.textContent = layTen(x);
                    select.appendChild(o);
                });
                select.disabled = false;
            }

            function capNhatNut() { $('btn').disabled = !($('quan').value && $('phuong').value); }

            goi('api=tinh').then(function (j) {
                j.data.sort(function (a, b) { return a.ProvinceName.localeCompare(b.ProvinceName, 'vi'); });
                nap($('tinh'), j.data, function (x) { return x.ProvinceID; }, function (x) { return x.ProvinceName; }, '-- Chọn tỉnh --');
            }).catch(function (e) { $('tinh').innerHTML = '<option value="">Không tải được</option>'; hienLoi(e.message); });

            $('tinh').addEventListener('change', function () {
                hienLoi(''); $('quan').disabled = true; $('phuong').disabled = true; capNhatNut();
                $('phuong').innerHTML = '<option value="">Chọn quận trước</option>';
                if (!this.value) return;
                goi('api=quan&id=' + this.value).then(function (j) {
                    j.data.sort(function (a, b) { return a.DistrictName.localeCompare(b.DistrictName, 'vi'); });
                    nap($('quan'), j.data, function (x) { return x.DistrictID; }, function (x) { return x.DistrictName; }, '-- Chọn quận --');
                }).catch(function (e) { hienLoi(e.message); });
            });

            $('quan').addEventListener('change', function () {
                hienLoi(''); $('phuong').disabled = true; capNhatNut();
                if (!this.value) return;
                goi('api=phuong&id=' + this.value).then(function (j) {
                    nap($('phuong'), j.data || [], function (x) { return x.WardCode; }, function (x) { return x.WardName; }, '-- Chọn phường --');
                }).catch(function (e) { hienLoi(e.message); });
            });

            $('phuong').addEventListener('change', capNhatNut);

            $('btn').addEventListener('click', function () {
                hienLoi(''); $('kq').style.display = 'none'; $('btn').disabled = true;
                goi('api=phi&quan=' + encodeURIComponent($('quan').value) + '&phuong=' + encodeURIComponent($('phuong').value)
                        + '&gram=' + encodeURIComponent($('gram').value)).then(function (j) {
                    var tong = j.data && (j.data.total !== undefined ? j.data.total : j.data.service_fee);
                    $('phi').textContent = tong !== undefined ? Number(tong).toLocaleString('vi-VN') + ' đ' : '(xem phản hồi gốc bên dưới)';
                    $('raw').textContent = JSON.stringify(j, null, 2);
                    $('kq').style.display = 'block';
                }).catch(function (e) { hienLoi(e.message); }).then(capNhatNut);
            });
        </script>
    </body>
</html>
