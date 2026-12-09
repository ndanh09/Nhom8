/* LODI - Báo cáo tỷ lệ đơn hàng (Hoàng Thanh Sơn)
 * CHỈ ĐỌC: mọi request tới server đều là GET /baocaotyledonhang?ajax=data&... ; không có POST/PUT/DELETE.
 * Thẻ thống kê, biểu đồ tròn và biểu đồ cột cùng dùng MỘT bản dữ liệu trả về nên luôn đồng bộ.
 */
(function () {
  'use strict';
  var app = document.getElementById('bcApp');
  if (!app) { return; }

  var BASE = app.getAttribute('data-base');
  function num(a) { return parseInt(app.getAttribute(a), 10); }
  var HOM_NAY = app.getAttribute('data-hom-nay');
  var NAM = num('data-nam'), THANG = num('data-thang'), QUY = num('data-quy'), TUAN = num('data-tuan'), NAM_TUAN = num('data-nam-tuan');

  /* Nhóm thống kê (thứ tự hiển thị) */
  var NHOM = [
    { k: 'THANH_CONG', ten: 'Đơn thành công', mau: '#2f8f4e' },
    { k: 'LOI', ten: 'Đơn lỗi', mau: '#c0392b' },
    { k: 'HUY', ten: 'Đơn đã hủy', mau: '#e08a1e' },
    { k: 'DANG_XU_LY', ten: 'Đơn đang xử lý', mau: '#2f6fb5' },
    { k: 'KHAC', ten: 'Đơn chưa phân loại', mau: '#8f8b7d' }
  ];
  var TRUC_TEN = { gio: 'Giờ trong ngày', ngay: 'Ngày', thang: 'Tháng' };
  // Biểu đồ dùng đúng font của website + bảng màu vàng - đen - be
  var FONT = (window.getComputedStyle ? window.getComputedStyle(document.body).fontFamily : '') || 'sans-serif';
  var TOOLTIP = { backgroundColor: '#0d0d0e', titleColor: '#c9a24b', bodyColor: '#f2efe4', borderColor: '#c9a24b', borderWidth: 1, padding: 10, cornerRadius: 8 };

  function $(id) { return document.getElementById(id); }
  var el = {
    form: $('bcForm'), modes: app.querySelectorAll('[data-loai]'),
    fNgay: $('fNgay'), fTuan: $('fTuan'), fThang: $('fThang'), fQuy: $('fQuy'), fNam: $('fNam'),
    lbNgay: $('lbNgay'), lbTuan: $('lbTuan'), lbThang: $('lbThang'), lbQuy: $('lbQuy'), lbNam: $('lbNam'),
    apply: $('bcApply'), refresh: $('bcRefresh'), range: $('bcRange'), filterErr: $('bcFilterErr'),
    state: $('bcState'), content: $('bcContent'), note: $('bcNote'),
    chartPie: $('bcPie'), chartBar: $('bcBar'), legend: $('bcLegend'),
    pieErr: $('bcPieErr'), barErr: $('bcBarErr'), pieWrap: $('bcPieWrap'), barWrap: $('bcBarWrap'),
    gridCharts: $('bcCharts'), live: $('bcLive')
  };

  var st = { loai: 'thang', seq: 0, ctrl: null, last: null, pie: null, bar: null };

  /* ---------- tiện ích ---------- */
  function fmtSo(n) { return Number(n || 0).toLocaleString('vi-VN'); }
  function fmtPct(p) { p = Number(p || 0); return (Number.isInteger(p) ? String(p) : p.toFixed(1).replace('.', ',')) + '%'; }
  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }
  function isoWeek(d) {
    var t = new Date(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()));
    var day = t.getUTCDay() || 7;
    t.setUTCDate(t.getUTCDate() + 4 - day);
    var y0 = new Date(Date.UTC(t.getUTCFullYear(), 0, 1));
    return Math.ceil(((t - y0) / 86400000 + 1) / 7);
  }
  function soTuan(nam) { return isoWeek(new Date(nam, 11, 28)); }

  function nutTuan(nam, chon) {
    var tong = soTuan(nam), h = '';
    if (!chon || chon > tong) { chon = Math.min(chon || 1, tong); }
    for (var w = 1; w <= tong; w++) { h += '<option value="' + w + '"' + (w === chon ? ' selected' : '') + '>Tuần ' + w + '</option>'; }
    el.fTuan.innerHTML = h;
  }

  /* ---------- chế độ lọc ---------- */
  function datCheDo(loai) {
    st.loai = loai;
    for (var i = 0; i < el.modes.length; i++) {
      var on = el.modes[i].getAttribute('data-loai') === loai;
      el.modes[i].classList.toggle('on', on);
      el.modes[i].setAttribute('aria-pressed', on ? 'true' : 'false');
    }
    el.lbNgay.hidden = loai !== 'ngay';
    el.lbTuan.hidden = loai !== 'tuan';
    el.lbThang.hidden = loai !== 'thang';
    el.lbQuy.hidden = loai !== 'quy';
    el.lbNam.hidden = loai === 'ngay';
    el.filterErr.style.display = 'none';
    if (loai === 'tuan') {
      // Lần đầu vào chế độ Tuần: dùng năm theo tuần ISO của hôm nay (khác năm dương lịch quanh Tết Dương lịch)
      if (!st.daVaoTuan) {
        st.daVaoTuan = true;
        if (parseInt(el.fNam.value, 10) === NAM) { el.fNam.value = String(NAM_TUAN); }
        nutTuan(NAM_TUAN, TUAN);
      } else {
        nutTuan(parseInt(el.fNam.value, 10), parseInt(el.fTuan.value, 10) || TUAN);
      }
    }
  }

  function thamSoHienTai() {
    var p = { ajax: 'data', loai: st.loai };
    if (st.loai === 'ngay') { p.ngay = el.fNgay.value; }
    if (st.loai === 'tuan') { p.nam = el.fNam.value; p.tuan = el.fTuan.value; }
    if (st.loai === 'thang') { p.nam = el.fNam.value; p.thang = el.fThang.value; }
    if (st.loai === 'quy') { p.nam = el.fNam.value; p.quy = el.fQuy.value; }
    if (st.loai === 'nam') { p.nam = el.fNam.value; }
    return p;
  }
  function kiemTraForm() {
    if (st.loai === 'ngay' && !el.fNgay.value) { return 'Vui lòng chọn ngày cần xem.'; }
    return '';
  }
  function qs(o) { return Object.keys(o).map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(o[k]); }).join('&'); }

  /* ---------- trạng thái giao diện ---------- */
  function hienTrangThai(loai, tieuDe, noiDung, nutThuLai) {
    var icon = loai === 'loading' ? '<div class="bc-spin" aria-hidden="true"></div>'
      : loai === 'err' ? '<i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>'
      : '<i class="fa-solid fa-inbox" aria-hidden="true"></i>';
    el.state.className = 'bc-state show' + (loai === 'err' ? ' err' : '');
    el.state.innerHTML = icon + '<h3>' + esc(tieuDe) + '</h3>' + (noiDung ? '<p>' + esc(noiDung) + '</p>' : '')
      + (nutThuLai ? '<button type="button" class="bc-btn primary" id="bcRetry"><i class="fa-solid fa-rotate-right"></i> Thử tải lại</button>' : '');
    var r = $('bcRetry');
    if (r) { r.addEventListener('click', function () { taiBaoCao(st.last || thamSoHienTai()); }); }
  }
  function anTrangThai() { el.state.className = 'bc-state'; el.state.innerHTML = ''; }
  function datBusy(b) {
    el.content.classList.toggle('busy', b);
    el.content.setAttribute('aria-busy', b ? 'true' : 'false');
    el.apply.disabled = b; el.refresh.disabled = b;
  }

  /* ---------- vẽ dữ liệu ---------- */
  function veThe(d) {
    $('cTong').textContent = fmtSo(d.tong);
    $('pTong').textContent = d.tong > 0 ? '100%' : '0%';
    var map = { THANH_CONG: 'ThanhCong', LOI: 'Loi', HUY: 'Huy', DANG_XU_LY: 'DangXuLy', KHAC: 'Khac' };
    NHOM.forEach(function (n) {
      var x = d.nhom[n.k] || { so: 0, tyle: 0 };
      $('c' + map[n.k]).textContent = fmtSo(x.so);
      $('p' + map[n.k]).textContent = fmtPct(x.tyle);
    });
  }

  function veChuThich(d) {
    var h = '';
    NHOM.forEach(function (n) {
      var x = d.nhom[n.k] || { so: 0, tyle: 0 };
      h += '<li><span class="dot" style="background:' + n.mau + '"></span><span class="nm">' + esc(n.ten) + '</span>'
        + '<span class="v">' + fmtSo(x.so) + ' đơn</span><span class="p">' + fmtPct(x.tyle) + '</span></li>';
    });
    el.legend.innerHTML = h;
  }

  var pluginTam = {
    id: 'bcCenter',
    afterDraw: function (chart) {
      var tong = chart.config.options.plugins.bcCenter && chart.config.options.plugins.bcCenter.tong;
      if (tong === undefined) { return; }
      var a = chart.chartArea, ctx = chart.ctx, cx = (a.left + a.right) / 2, cy = (a.top + a.bottom) / 2;
      ctx.save();
      ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
      ctx.fillStyle = '#1c1b18'; ctx.font = '700 26px ' + FONT; ctx.fillText(fmtSo(tong), cx, cy - 8);
      ctx.fillStyle = '#7d7a70'; ctx.font = '12px ' + FONT; ctx.fillText('tổng số đơn', cx, cy + 14);
      ctx.restore();
    }
  };

  function veBieuDo(d) {
    if (!window.Chart) { el.pieErr.style.display = 'block'; el.barErr.style.display = 'block'; el.pieWrap.style.display = 'none'; el.barWrap.style.display = 'none'; return; }
    el.pieErr.style.display = 'none'; el.barErr.style.display = 'none'; el.pieWrap.style.display = ''; el.barWrap.style.display = '';

    if (st.pie) { st.pie.destroy(); st.pie = null; }
    if (st.bar) { st.bar.destroy(); st.bar = null; }

    st.pie = new Chart(el.chartPie.getContext('2d'), {
      type: 'doughnut',
      data: {
        labels: NHOM.map(function (n) { return n.ten; }),
        datasets: [{ data: NHOM.map(function (n) { return (d.nhom[n.k] || {}).so || 0; }), backgroundColor: NHOM.map(function (n) { return n.mau; }), borderColor: '#f2efe4', borderWidth: 3, hoverOffset: 6 }]
      },
      options: {
        responsive: true, maintainAspectRatio: false, cutout: '62%',
        plugins: {
          legend: { display: false },
          bcCenter: { tong: d.tong },
          tooltip: { backgroundColor: TOOLTIP.backgroundColor, titleColor: TOOLTIP.titleColor, bodyColor: TOOLTIP.bodyColor, borderColor: TOOLTIP.borderColor, borderWidth: TOOLTIP.borderWidth, padding: TOOLTIP.padding, cornerRadius: TOOLTIP.cornerRadius, callbacks: { label: function (c) {
            var n = NHOM[c.dataIndex], x = d.nhom[n.k] || { so: 0, tyle: 0 };
            return ' ' + n.ten + ': ' + fmtSo(x.so) + ' đơn (' + fmtPct(x.tyle) + ')';
          } } }
        }
      },
      plugins: [pluginTam]
    });

    var dsBar = [NHOM[0], NHOM[1], NHOM[2], NHOM[3]];
    if (((d.nhom.KHAC || {}).so || 0) > 0) { dsBar.push(NHOM[4]); }
    st.bar = new Chart(el.chartBar.getContext('2d'), {
      type: 'bar',
      data: {
        labels: d.truc.nhan,
        datasets: dsBar.map(function (n) {
          return { label: n.ten, data: d.truc.soLieu[n.k], backgroundColor: n.mau, borderRadius: 4, maxBarThickness: 28 };
        })
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        interaction: { mode: 'index', intersect: false },
        scales: {
          x: { grid: { display: false }, ticks: { color: '#5b574b', font: { family: FONT } }, border: { color: 'rgba(201,162,75,.5)' },
               title: { display: true, text: TRUC_TEN[d.truc.kieu] || '', color: '#7d7a70', font: { family: FONT } } },
          y: { beginAtZero: true, ticks: { precision: 0, color: '#5b574b', font: { family: FONT } }, grid: { color: 'rgba(201,162,75,.22)' }, border: { color: 'rgba(201,162,75,.5)' },
               title: { display: true, text: 'Số đơn hàng', color: '#7d7a70', font: { family: FONT } } }
        },
        plugins: {
          legend: { position: 'bottom', labels: { usePointStyle: true, pointStyle: 'rectRounded', color: '#1c1b18', font: { family: FONT } } },
          tooltip: { backgroundColor: TOOLTIP.backgroundColor, titleColor: TOOLTIP.titleColor, bodyColor: TOOLTIP.bodyColor, borderColor: TOOLTIP.borderColor, borderWidth: TOOLTIP.borderWidth, padding: TOOLTIP.padding, cornerRadius: TOOLTIP.cornerRadius,
                     callbacks: { label: function (c) { return ' ' + c.dataset.label + ': ' + fmtSo(c.parsed.y) + ' đơn'; } } }
        }
      }
    });
  }

  function veRange(d) {
    var h = '<i class="fa-regular fa-calendar" aria-hidden="true"></i> <b>' + esc(d.moTa) + '</b>';
    if (d.loai !== 'ngay') { h += ' <span>· từ ' + esc(d.tuNgay) + ' đến ' + esc(d.denNgay) + '</span>'; }
    h += ' <small>(tính từ 00:00 ngày đầu đến trước 00:00 ngày kế tiếp · giờ Việt Nam)</small>';
    el.range.innerHTML = h;
  }

  function render(d) {
    veRange(d); veThe(d); veChuThich(d);
    var n = d.ghiChu && d.ghiChu.dongKhongCoDon;
    if (n > 0) {
      el.note.style.display = 'block';
      el.note.innerHTML = '<i class="fa-solid fa-circle-info"></i> Có ' + fmtSo(n) + ' dòng sản phẩm trong bảng <b>trangthai</b> chưa gắn với đơn hàng nào (dữ liệu cũ) nên không được tính vào báo cáo.';
    } else { el.note.style.display = 'none'; }

    el.content.hidden = false;
    if (d.tong === 0) {
      el.gridCharts.style.display = 'none';
      if (st.pie) { st.pie.destroy(); st.pie = null; }
      if (st.bar) { st.bar.destroy(); st.bar = null; }
      hienTrangThai('empty', 'Không có đơn hàng nào trong khoảng thời gian này', 'Hãy chọn khoảng thời gian khác rồi bấm Áp dụng.', false);
    } else {
      anTrangThai();
      el.gridCharts.style.display = '';
      veBieuDo(d);
    }
    el.live.textContent = 'Đã tải báo cáo: ' + d.moTa + ', tổng ' + d.tong + ' đơn hàng.';
  }

  /* ---------- gọi server (GET) ---------- */
  function taiBaoCao(params) {
    var seq = ++st.seq;
    if (st.ctrl && st.ctrl.abort) { try { st.ctrl.abort(); } catch (e) { /* bỏ qua */ } }
    st.ctrl = window.AbortController ? new AbortController() : null;
    st.last = params;
    el.filterErr.style.display = 'none';
    datBusy(true);
    if (el.content.hidden) { hienTrangThai('loading', 'Đang tải báo cáo...', '', false); }

    fetch(BASE + '?' + qs(params), {
      method: 'GET', credentials: 'same-origin', cache: 'no-store',
      headers: { 'Accept': 'application/json' }, signal: st.ctrl ? st.ctrl.signal : undefined
    }).then(function (r) {
      return r.json().then(function (j) { return { status: r.status, j: j }; }, function () { return { status: r.status, j: null }; });
    }).then(function (x) {
      if (seq !== st.seq) { return; }
      datBusy(false);
      if (x.status === 401) {
        hienTrangThai('err', 'Phiên đăng nhập đã hết hạn', 'Vui lòng tải lại trang và đăng nhập lại.', false);
        el.content.hidden = true; return;
      }
      if (x.status === 400 && x.j && x.j.loi) {          // lỗi do bộ lọc: báo ngay tại bộ lọc, giữ nguyên báo cáo cũ
        el.filterErr.textContent = x.j.loi; el.filterErr.style.display = 'block';
        if (el.content.hidden) { anTrangThai(); }
        return;
      }
      if (!x.j || !x.j.ok) {
        el.content.hidden = true;
        hienTrangThai('err', 'Không thể tải báo cáo', (x.j && x.j.loi) || 'Đã xảy ra lỗi khi tải dữ liệu. Vui lòng thử lại.', true);
        return;
      }
      render(x.j);
    }).catch(function (e) {
      if (seq !== st.seq || (e && e.name === 'AbortError')) { return; }
      datBusy(false);
      el.content.hidden = true;
      hienTrangThai('err', 'Không thể tải báo cáo', 'Không kết nối được tới máy chủ. Vui lòng kiểm tra mạng rồi thử lại.', true);
    });
  }

  /* ---------- sự kiện ---------- */
  for (var i = 0; i < el.modes.length; i++) {
    el.modes[i].addEventListener('click', function () { datCheDo(this.getAttribute('data-loai')); });
  }
  el.fNam.addEventListener('change', function () { if (st.loai === 'tuan') { nutTuan(parseInt(el.fNam.value, 10), parseInt(el.fTuan.value, 10)); } });
  el.form.addEventListener('submit', function (e) {
    e.preventDefault();
    var loi = kiemTraForm();
    if (loi) { el.filterErr.textContent = loi; el.filterErr.style.display = 'block'; return; }
    taiBaoCao(thamSoHienTai());
  });
  el.refresh.addEventListener('click', function () { taiBaoCao(st.last || thamSoHienTai()); });

  /* ---------- khởi động ---------- */
  el.fNgay.value = HOM_NAY;
  el.fThang.value = String(THANG);
  el.fQuy.value = String(QUY);
  el.fNam.value = String(NAM);
  nutTuan(NAM_TUAN, TUAN);
  datCheDo('thang');
  hienTrangThai('loading', 'Đang tải báo cáo...', '', false);
  el.content.hidden = true;

  // Chart.js được nạp từ CDN (có nguồn dự phòng như trang Doanh thu): đợi tối đa ~6 giây rồi vẫn hiển thị thẻ thống kê.
  var thu = 0;
  (function doiChart() {
    if (window.Chart || thu++ > 60) { taiBaoCao(thamSoHienTai()); return; }
    setTimeout(doiChart, 100);
  })();
})();
