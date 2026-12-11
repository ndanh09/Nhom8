<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Bảng kích thước &amp; hướng dẫn chọn size - LODI</title>
  <link rel="icon" type="image/png" href="${pageContext.request.contextPath}/image/favicon.png">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fonts.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/lodi-extra.css">
  <style>
    .size-page{max-width:1040px;margin:38px auto 64px;padding:0 18px;color:#211f1a}
    .size-hero{padding:30px 34px;border-radius:16px;background:linear-gradient(125deg,#111,#352b17);color:#f8f2e3}
    .size-hero .eyebrow{color:#d5b45a;letter-spacing:2px;text-transform:uppercase;font-size:12px;font-weight:700}
    .size-hero h1{margin:9px 0;font:700 clamp(26px,4vw,38px)/1.2 'Playfair Display',serif}
    .size-hero p{max-width:720px;margin:0;color:#ddd6c6;line-height:1.7}
    .size-panel{margin-top:22px;padding:22px;background:#fffdf7;border:1px solid #e8dfc9;border-radius:14px;box-shadow:0 10px 26px #17130a0c}
    .size-panel h2{margin:0 0 12px;font-size:21px}
    .size-table-wrap{overflow-x:auto}
    .size-table{width:100%;border-collapse:collapse;min-width:580px}
    .size-table th,.size-table td{padding:13px 15px;border-bottom:1px solid #e8e2d5;text-align:center}
    .size-table th{background:#171614;color:#e4c66e;font-size:13px;text-transform:uppercase;letter-spacing:.4px}
    .size-table td:first-child{font-weight:800;color:#8a6a1c}
    .size-note{margin:13px 0 0;color:#6e6a60;font-size:13px;line-height:1.65}
    .size-tips{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:13px;margin-top:14px}
    .size-tip{padding:16px;border-radius:10px;background:#f5f1e7;line-height:1.65}
    .size-tip b{display:block;margin-bottom:5px;color:#755a19}
    .size-actions{display:flex;gap:10px;flex-wrap:wrap;margin-top:20px}
    .size-actions a{display:inline-block;padding:11px 17px;border-radius:8px;text-decoration:none;font-weight:700}
    .size-actions .primary{background:#c9a24b;color:#17140c}
    .size-actions .secondary{border:1px solid #c9a24b;color:#705619}
    @media(max-width:600px){.size-page{margin-top:22px}.size-hero{padding:24px 20px}.size-panel{padding:17px}}
  </style>
</head>
<body>
  <jsp:include page="_lodi_header.jsp"/>
  <main class="size-page">
    <section class="size-hero">
      <span class="eyebrow">LODI · Hướng dẫn mua áo</span>
      <h1>Bảng kích thước &amp; cách chọn size</h1>
      <p>Đối chiếu số đo cơ thể để chọn áo vừa vặn. Kích thước thực tế có thể khác nhẹ tùy mẫu áo và nhà sản xuất.</p>
    </section>

    <section class="size-panel" aria-labelledby="sizeTableTitle">
      <h2 id="sizeTableTitle">Bảng size áo tham khảo</h2>
      <div class="size-table-wrap">
        <table class="size-table">
          <thead><tr><th>Size</th><th>Chiều cao gợi ý</th><th>Cân nặng gợi ý</th></tr></thead>
          <tbody>
            <tr><td>S</td><td>1m50–1m60</td><td>40–50 kg</td></tr>
            <tr><td>M</td><td>1m58–1m68</td><td>48–58 kg</td></tr>
            <tr><td>L</td><td>1m65–1m75</td><td>56–68 kg</td></tr>
            <tr><td>XL</td><td>1m72–1m82</td><td>66–78 kg</td></tr>
            <tr><td>XXL</td><td>1m78–1m88</td><td>76–88 kg</td></tr>
            <tr><td>XXXL</td><td>Trên 1m82</td><td>Trên 86 kg</td></tr>
          </tbody>
        </table>
      </div>
      <p class="size-note">Thông tin chiều cao và cân nặng mang tính tham khảo. Mỗi mẫu có thể có form áo khác nhau; nếu trang sản phẩm có hướng dẫn riêng, hãy ưu tiên thông tin của sản phẩm đó.</p>
    </section>

    <section class="size-panel" aria-labelledby="sizeHowTitle">
      <h2 id="sizeHowTitle">Cách chọn size phù hợp</h2>
      <div class="size-tips">
        <div class="size-tip"><b>1. Đối chiếu chiều cao và cân nặng</b>Tìm khoảng phù hợp nhất với số đo của bạn trong bảng size.</div>
        <div class="size-tip"><b>2. Nếu nằm giữa hai size</b>Chọn size lớn hơn nếu bạn thích mặc rộng hoặc muốn thoải mái khi vận động.</div>
        <div class="size-tip"><b>3. Lưu ý form áo</b>Mỗi mẫu áo có thể rộng hoặc ôm khác nhau; xem mô tả sản phẩm để chọn size sát nhất.</div>
        <div class="size-tip"><b>4. Cần tư vấn thêm?</b>Kiểm tra mô tả sản phẩm hoặc liên hệ cửa hàng trước khi đặt để được tư vấn theo mẫu áo cụ thể.</div>
      </div>
      <div class="size-actions">
        <a class="primary" href="${pageContext.request.contextPath}/nguoidungservlet">Tiếp tục xem sản phẩm</a>
        <a class="secondary" href="${pageContext.request.contextPath}/giohangservlet">Quay lại giỏ hàng</a>
      </div>
    </section>
  </main>
  <jsp:include page="_lodi_footer.jsp"/>
</body>
</html>
