/* LODI - Tổng hợp đồng phục theo size (Hoàng Thanh Sơn)
 * CHỈ ĐỌC: mọi request tới server đều là GET /tonghopdongphuc?ajax=data&... ; không có POST/PUT/DELETE, không có nút ghi dữ liệu.
 * Thẻ thống kê, bảng ma trận size và dòng tổng cộng cùng dùng MỘT bản dữ liệu (đã lọc) do server tính nên luôn đồng bộ.
 */
(function () {
  'use strict';
  var app = document.getElementById('thApp');
  if (!app) { return; }
  var BASE = app.getAttribute('data-base');
  var CP = BASE.replace(/\/tonghopdongphuc$/, '');

  function $(id) { return document.getElementById(id); }
  var el = {
    q: $('thQ'), dm: $('thDm'), size: $('thSize'), tt: $('thTt'), clear: $('thClear'), hint: $('thHint'),
    state: $('thState'), cards: $('thCards'), tbox: $('thTbox'), note: $('thNote'), live: $('thLive'),
    head: $('thHead'), body: $('thBody'), foot: $('thFoot'), count: $('thCount')
  };
  var st = { seq: 0, ctrl: null, opts: false, timer: null, last: null };

  /* ---------- tiện ích ---------- */
  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }
  function fmt(n) { return Number(n || 0).toLocaleString('vi-VN'); }
  function qs(o) {
    return Object.keys(o).filter(function (k) { return o[k] !== ''; })
      .map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(o[k]); }).join('&');
  }
  function locHienTai() {
    return { ajax: 'data', q: el.q.value.trim(), danhmuc: el.dm.value, size: el.size.value, tinhtrang: el.tt.value };
  }
  function anh(h) {
    var f = h && String(h).trim() ? String(h).trim() : 'default.png';
    return CP + '/image/' + encodeURIComponent(f);
  }

  /* ---------- trạng thái giao diện ---------- */
  function hienTrangThai(loai, tieuDe, noiDung, thuLai) {
    var icon = loai === 'loading' ? '<div class="th-spin" aria-hidden="true"></div>'
      : loai === 'err' ? '<i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>'
      : '<i class="fa-solid fa-box-open" aria-hidden="true"></i>';
    el.state.className = 'th-state show' + (loai === 'err' ? ' err' : '');
    el.state.innerHTML = icon + '<h3>' + esc(tieuDe) + '</h3>' + (noiDung ? '<p>' + esc(noiDung) + '</p>' : '')
      + (thuLai ? '<button type="button" id="thRetry"><i class="fa-solid fa-rotate-right"></i> Thử tải lại</button>' : '');
    var r = $('thRetry');
    if (r) { r.addEventListener('click', function () { taiDuLieu(); }); }
  }
  function anTrangThai() { el.state.className = 'th-state'; el.state.innerHTML = ''; }
  // Thẻ thống kê + bảng chỉ hiện khi đã có dữ liệu; ô tìm kiếm / lọc luôn hiển thị.
  function moNoiDung(hien) { el.cards.hidden = !hien; el.tbox.hidden = !hien; }
  function datBusy(b) {
    [el.cards, el.tbox].forEach(function (x) { x.classList.toggle('busy', b); x.setAttribute('aria-busy', b ? 'true' : 'false'); });
  }

  /* ---------- bộ lọc: nạp danh mục / size từ dữ liệu thật (một lần) ---------- */
  function napTuyChon(d) {
    var dm = el.dm.value, sz = el.size.value;
    var h = '<option value="">Tất cả danh mục</option>';
    d.danhMuc.forEach(function (x) { h += '<option value="' + esc(x) + '">' + esc(x) + '</option>'; });
    el.dm.innerHTML = h; el.dm.value = dm;
    h = '<option value="">Tất cả size</option>';
    d.sizes.forEach(function (x) { h += '<option value="' + esc(x) + '">' + esc(x) + '</option>'; });
    el.size.innerHTML = h; el.size.value = sz;
    st.opts = true;
  }

  /* ---------- vẽ dữ liệu ---------- */
  function veThe(d) {
    var t = d.the;
    $('cMau').textContent = fmt(t.soMau);
    $('cTon').textContent = fmt(t.tongTon);
    $('cCon').textContent = fmt(t.bienTheCon);
    $('sCon').textContent = 'biến thể (mẫu x size) còn hàng · ' + fmt(t.loaiSizeCon) + ' loại size còn hàng';
    $('cHet').textContent = fmt(t.bienTheHet);
    $('sHet').textContent = 'biến thể có dòng nhưng tồn = 0 · ' + fmt(t.loaiSizeHet) + ' loại size hết hàng';
    if (t.sizeNhieuNhat.length) {
      $('cTop').textContent = t.sizeNhieuNhat.join(', ');
      $('sTop').textContent = fmt(t.soLuongNhieuNhat) + ' sản phẩm' + (t.sizeNhieuNhat.length > 1 ? ' mỗi size (đồng hạng)' : '');
    } else {
      $('cTop').textContent = '—';
      $('sTop').textContent = 'Chưa có size nào còn hàng';
    }
  }

  function cell(v, chon) {
    var c = chon ? ' sel' : '';
    if (v === null || v === undefined) { return '<td class="' + c.trim() + '"><span class="th-q none" title="Mẫu này không có size này">–</span></td>'; }
    if (v > 0) { return '<td class="' + c.trim() + '"><span class="th-q on">' + fmt(v) + '</span></td>'; }
    return '<td class="' + c.trim() + '"><span class="th-q off" title="Hết hàng">' + (v === 0 ? '0' : fmt(v)) + '</span></td>';
  }

  function veBang(d) {
    var chon = d.loc.size, i;
    var h = '<tr><th class="l fix">Sản phẩm</th><th class="l">Danh mục</th>';
    for (i = 0; i < d.sizes.length; i++) { h += '<th class="' + (d.sizes[i] === chon ? 'sel' : '') + '">' + esc(d.sizes[i]) + '</th>'; }
    el.head.innerHTML = h + '<th>Tổng</th></tr>';

    var b = '';
    d.dong.forEach(function (r) {
      b += '<tr><td class="l fix"><div class="th-prod"><img class="th-thumb th-img" src="' + esc(anh(r.hinh)) + '" alt="" width="42" height="42" loading="lazy">'
        + '<div><b>' + esc(r.ten) + '</b><small>' + esc(r.ma) + '</small></div></div></td>'
        + '<td class="l th-cat">' + esc(r.danhmuc || '') + '</td>';
      for (i = 0; i < r.sl.length; i++) { b += cell(r.sl[i], d.sizes[i] === chon); }
      b += '<td class="tong">' + fmt(r.tong) + '</td></tr>';
    });
    el.body.innerHTML = b;

    var f = '<tr><td class="fix">Tổng cộng (' + fmt(d.the.soMau) + ' mẫu)</td><td></td>';
    for (i = 0; i < d.tongCot.length; i++) { f += '<td class="' + (d.sizes[i] === chon ? 'sel' : '') + '">' + fmt(d.tongCot[i]) + '</td>'; }
    el.foot.innerHTML = f + '<td>' + fmt(d.tongCong) + '</td></tr>';
    el.count.textContent = fmt(d.dong.length) + ' mẫu sản phẩm · ' + fmt(d.sizes.length) + ' loại size';
  }

  function veGhiChu(g) {
    var m = [];
    if (g.thieuSoLuong > 0) { m.push(fmt(g.thieuSoLuong) + ' dòng size chưa có số lượng trong database (được tính là 0, không tự điền số).'); }
    if (g.soLuongAm > 0) { m.push(fmt(g.soLuongAm) + ' dòng size có số lượng âm (hiển thị và cộng đúng như trong database).'); }
    if (g.trungSize > 0) { m.push(fmt(g.trungSize) + ' cặp (mẫu, size) có nhiều hơn 1 dòng trong database - số lượng đã được cộng gộp.'); }
    if (g.khongGhiSize > 0) { m.push(fmt(g.khongGhiSize) + ' dòng chưa ghi size - nằm ở cột "Chưa ghi size".'); }
    if (g.lechKho > 0) { m.push(fmt(g.lechKho) + ' dòng có số lượng ở Quản lý sản phẩm khác số tồn ở Kho hàng (khohang). Bảng này lấy theo Quản lý sản phẩm (số đang dùng để bán).'); }
    if (g.thieuKho > 0) { m.push(fmt(g.thieuKho) + ' dòng chưa có bản ghi Kho hàng tương ứng.'); }
    if (!m.length) { el.note.style.display = 'none'; el.note.innerHTML = ''; return; }
    el.note.style.display = 'block';
    el.note.innerHTML = '<details><summary><i class="fa-solid fa-circle-info"></i> Ghi chú dữ liệu (' + m.length + ')</summary><ul>'
      + m.map(function (x) { return '<li>' + esc(x) + '</li>'; }).join('') + '</ul></details>';
  }

  function render(d) {
    if (!st.opts) { napTuyChon(d); }
    veGhiChu(d.ghiChu);
    el.hint.textContent = el.size.value ? 'Tình trạng còn hàng / hết hàng đang xét theo size "' + el.size.value + '".' : '';
    el.cards.hidden = false;
    if (d.the.soMau === 0) {
      el.tbox.hidden = true;
      veThe(d);
      var loc = d.loc.q || d.loc.danhmuc || d.loc.size || d.loc.tinhtrang;
      hienTrangThai('empty', loc ? 'Không có sản phẩm phù hợp với bộ lọc' : 'Chưa có sản phẩm đồng phục nào',
        loc ? 'Thử đổi từ khóa hoặc bấm "Xóa bộ lọc".' : 'Khi có sản phẩm (áo) trong Quản lý sản phẩm, bảng tổng hợp sẽ hiện ở đây.', false);
    } else {
      anTrangThai();
      el.tbox.hidden = false;
      veThe(d); veBang(d);
    }
    el.live.textContent = 'Đã cập nhật: ' + d.the.soMau + ' mẫu sản phẩm, tổng tồn ' + d.the.tongTon + '.';
  }

  /* ---------- gọi server (GET) ---------- */
  function taiDuLieu() {
    var seq = ++st.seq;
    if (st.ctrl && st.ctrl.abort) { try { st.ctrl.abort(); } catch (e) { /* bỏ qua */ } }
    st.ctrl = window.AbortController ? new AbortController() : null;
    var params = locHienTai();
    st.last = params;
    datBusy(true);
    if (el.cards.hidden) { hienTrangThai('loading', 'Đang tải bảng tổng hợp...', '', false); }

    fetch(BASE + '?' + qs(params), {
      method: 'GET', credentials: 'same-origin', cache: 'no-store',
      headers: { 'Accept': 'application/json' }, signal: st.ctrl ? st.ctrl.signal : undefined
    }).then(function (r) {
      return r.json().then(function (j) { return { status: r.status, j: j }; }, function () { return { status: r.status, j: null }; });
    }).then(function (x) {
      if (seq !== st.seq) { return; }
      datBusy(false);
      if (x.status === 401) {
        moNoiDung(false);
        hienTrangThai('err', 'Phiên đăng nhập đã hết hạn', 'Vui lòng tải lại trang và đăng nhập lại.', false);
        return;
      }
      if (!x.j || !x.j.ok) {
        moNoiDung(false);
        hienTrangThai('err', 'Không thể tải bảng tổng hợp', (x.j && x.j.loi) || 'Đã xảy ra lỗi khi tải dữ liệu. Vui lòng thử lại.', true);
        return;
      }
      render(x.j);
      if (!el.tbox.hidden) { el.tbox.classList.remove('th-fade'); void el.tbox.offsetWidth; el.tbox.classList.add('th-fade'); }
    }).catch(function (e) {
      if (seq !== st.seq || (e && e.name === 'AbortError')) { return; }
      datBusy(false);
      moNoiDung(false);
      hienTrangThai('err', 'Không thể tải bảng tổng hợp', 'Không kết nối được tới máy chủ. Vui lòng kiểm tra mạng rồi thử lại.', true);
    });
  }

  /* ---------- sự kiện: bộ lọc chỉ tác động tới dữ liệu hiển thị ---------- */
  el.q.addEventListener('input', function () { clearTimeout(st.timer); st.timer = setTimeout(taiDuLieu, 300); });
  el.q.addEventListener('keydown', function (e) { if (e.key === 'Enter') { e.preventDefault(); clearTimeout(st.timer); taiDuLieu(); } });
  [el.dm, el.size, el.tt].forEach(function (s) { s.addEventListener('change', taiDuLieu); });
  el.clear.addEventListener('click', function () { el.q.value = ''; el.dm.value = ''; el.size.value = ''; el.tt.value = ''; taiDuLieu(); });

  // Ảnh lỗi / không còn file -> ảnh mặc định (thử 1 lần). Sự kiện error không nổi bọt nên bắt ở pha capture.
  document.addEventListener('error', function (e) {
    var t = e.target;
    if (t && t.tagName === 'IMG' && t.classList.contains('th-img') && !t.getAttribute('data-fb')) {
      t.setAttribute('data-fb', '1');
      t.src = CP + '/image/default.png';
    }
  }, true);

  hienTrangThai('loading', 'Đang tải bảng tổng hợp...', '', false);
  moNoiDung(false);
  taiDuLieu();
})();
