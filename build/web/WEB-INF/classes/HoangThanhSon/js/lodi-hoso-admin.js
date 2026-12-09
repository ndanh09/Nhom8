/* LODI - Quản lý thông tin khách hàng (Admin, CHỈ XEM) - Hoàng Thanh Sơn
 * - Danh sách / tìm kiếm / phân trang / chi tiết đều lấy qua AJAX GET từ /admin/thongtinkhachhang (chỉ SELECT).
 * - Tự cập nhật (AJAX polling) theo chu kỳ data-poll (mặc định 12 giây): chỉ vẽ lại khi dữ liệu thật sự đổi,
 *   dùng đúng từ khóa + trang đang xem và không đụng tới ô tìm kiếm nên không làm gián đoạn thao tác của Admin.
 * - Không có bất kỳ request ghi (POST/PUT/DELETE) nào trong file này.
 */
(function () {
  'use strict';
  var app = document.getElementById('khApp');
  if (!app) { return; }

  var BASE = app.getAttribute('data-base');
  var CP = BASE.replace(/\/admin\/thongtinkhachhang$/, '');
  var DEFAULT_AVT = CP + '/image/avatar_default.png';
  var POLL = parseInt(app.getAttribute('data-poll'), 10) || 12000;

  var elBody = document.getElementById('khBody');
  var elPager = document.getElementById('khPager');
  var elLive = document.getElementById('khLive');
  var elForm = document.getElementById('khSearch');
  var elKeyword = document.getElementById('khKeyword');
  var elModal = document.getElementById('khModal');
  var elClose = document.getElementById('khClose');
  var elChiTiet = document.getElementById('khChiTiet');
  var elChiTietLive = document.getElementById('khChiTietLive');
  var elLoi = document.getElementById('khLoi');

  var st = {
    keyword: (app.getAttribute('data-keyword') || '').trim(),
    trang: parseInt(app.getAttribute('data-trang'), 10) || 1,
    seq: 0, loading: false,
    sig: '', rowSig: {},
    detailEmail: null, detailSig: '',
    stopped: false
  };

  /* ---------- tiện ích ---------- */
  function esc(s) {
    return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
      return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
    });
  }
  function qs(o) {
    return Object.keys(o).map(function (k) { return encodeURIComponent(k) + '=' + encodeURIComponent(o[k]); }).join('&');
  }
  function gio() {
    var d = new Date();
    function p(n) { return (n < 10 ? '0' : '') + n; }
    return p(d.getHours()) + ':' + p(d.getMinutes()) + ':' + p(d.getSeconds());
  }
  function trong(v) { return v ? esc(v) : '<span style="color:#a29e90">—</span>'; }

  // Gọi API (chỉ GET). Ném lỗi {code, msg} khi không thành công.
  function goiApi(params) {
    return fetch(BASE + '?' + qs(params), {
      method: 'GET', credentials: 'same-origin', cache: 'no-store',
      headers: { 'Accept': 'application/json' }
    }).then(function (r) {
      if (r.status === 401) { throw { code: 401 }; }
      return r.json().then(function (j) {
        if (!r.ok || !j.ok) { throw { code: r.status, msg: j && j.loi }; }
        return j;
      }, function () { throw { code: r.status || 0 }; });
    });
  }

  function hetPhien() {
    st.stopped = true;
    elLive.textContent = 'Phiên đăng nhập đã hết hạn, đang chuyển đến trang đăng nhập...';
    setTimeout(function () { window.location.reload(); }, 1500);
  }
  function datLive(ok) {
    elLive.textContent = ok
      ? 'Tự động cập nhật mỗi ' + Math.round(POLL / 1000) + ' giây · Lần cuối ' + gio()
      : 'Mất kết nối, đang thử lại...';
  }
  function datUrl() {
    try {
      var p = {};
      if (st.keyword) { p.keyword = st.keyword; }
      if (st.trang > 1) { p.trang = st.trang; }
      var q = qs(p);
      history.replaceState(null, '', BASE + (q ? '?' + q : ''));
    } catch (e) { /* bỏ qua */ }
  }

  /* ---------- danh sách ---------- */
  function veHang(k, flash) {
    return '<tr' + (flash ? ' class="flash"' : '') + '>'
      + '<td><img class="kh-avt kh-avt-x" src="' + esc(k.avatar) + '" alt="" width="42" height="42" loading="lazy"></td>'
      + '<td><span class="kh-em">' + esc(k.email) + '</span></td>'
      + '<td>' + trong(k.hoten) + '</td>'
      + '<td>' + trong(k.sodienthoai) + '</td>'
      + '<td>' + trong(k.diachi) + '</td>'
      + '<td>' + (k.capnhat ? esc(k.capnhat) : '<span style="color:#a29e90">Chưa cập nhật</span>') + '</td>'
      + '<td><button type="button" class="btn-xem" data-email="' + esc(k.email) + '"><i class="fa-solid fa-eye"></i> Xem chi tiết</button></td>'
      + '</tr>';
  }

  function nutTrang(nhan, p, tat, hienTai) {
    return '<button type="button" data-p="' + p + '"' + (tat ? ' disabled' : '') + (hienTai ? ' class="cur"' : '') + '>' + nhan + '</button>';
  }

  function vePager(j) {
    var h = '<div class="kh-sum">Tổng ' + j.tong + ' khách hàng · Trang ' + j.trang + '/' + j.tongTrang + '</div>';
    if (j.tongTrang > 1) {
      var tu = Math.max(1, j.trang - 2), den = Math.min(j.tongTrang, tu + 4);
      tu = Math.max(1, den - 4);
      h += nutTrang('&laquo;', 1, j.trang === 1) + nutTrang('&lsaquo;', j.trang - 1, j.trang === 1);
      for (var p = tu; p <= den; p++) { h += nutTrang(p, p, false, p === j.trang); }
      h += nutTrang('&rsaquo;', j.trang + 1, j.trang === j.tongTrang) + nutTrang('&raquo;', j.tongTrang, j.trang === j.tongTrang);
    }
    elPager.innerHTML = h;
  }

  function veBang(j, choPhepFlash) {
    var cur = {}, html = '';
    if (!j.khachHang.length) {
      html = '<tr><td colspan="7" class="kh-empty">' + (st.keyword ? 'Không tìm thấy khách hàng phù hợp.' : 'Chưa có khách hàng nào.') + '</td></tr>';
    } else {
      for (var i = 0; i < j.khachHang.length; i++) {
        var k = j.khachHang[i], s = JSON.stringify(k);
        cur[k.email] = s;
        html += veHang(k, choPhepFlash && st.rowSig[k.email] !== undefined && st.rowSig[k.email] !== s);
      }
    }
    elBody.innerHTML = html;
    st.rowSig = cur;
    vePager(j);
  }

  // nguoiDung = true: do thao tác của Admin (tìm kiếm / chuyển trang / lần đầu); false: do chu kỳ tự cập nhật.
  function taiDanhSach(nguoiDung) {
    if (st.stopped || (!nguoiDung && st.loading)) { return; }
    var seq = ++st.seq;
    st.loading = true;
    goiApi({ ajax: 'list', keyword: st.keyword, trang: st.trang }).then(function (j) {
      if (seq !== st.seq) { return; }          // đã có yêu cầu mới hơn
      st.loading = false;
      st.trang = j.trang;
      var sig = JSON.stringify([j.tong, j.trang, j.tongTrang, j.khachHang]);
      if (nguoiDung || sig !== st.sig) {
        veBang(j, !nguoiDung);
        st.sig = sig;
      }
      if (nguoiDung) { datUrl(); }
      datLive(true);
    }).catch(function (e) {
      if (seq !== st.seq) { return; }
      st.loading = false;
      if (e && e.code === 401) { hetPhien(); return; }
      datLive(false);
    });
  }

  /* ---------- chi tiết (chỉ xem) ---------- */
  function dong(label, valHtml) { return '<div><dt>' + label + '</dt><dd>' + valHtml + '</dd></div>'; }

  function veChiTiet(k) {
    var khoa = k.trangthai === 'Đã khóa';
    elChiTiet.innerHTML =
      '<div class="kh-box-top"><img class="kh-avt-lg kh-avt-x" src="' + esc(k.avatar) + '" alt="Ảnh đại diện" width="120" height="120">'
      + '<b>' + (k.hoten ? esc(k.hoten) : '—') + '</b></div>'
      + '<dl class="kh-dl">'
      + dong('Email', esc(k.email))
      + dong('Họ và tên', trong(k.hoten))
      + dong('Số điện thoại', trong(k.sodienthoai))
      + dong('Địa chỉ', trong(k.diachi))
      + dong('Trạng thái tài khoản', '<span style="font-weight:700;color:' + (khoa ? '#b3261e' : '#2f7d4a') + '">' + esc(k.trangthai || 'Đang hoạt động') + '</span>')
      + dong('Điểm thưởng', esc(k.diem))
      + dong('Cập nhật gần nhất', k.capnhat ? esc(k.capnhat) : '<span style="color:#a29e90">Chưa cập nhật</span>')
      + '</dl>';
  }

  function taiChiTiet(nguoiDung) {
    var email = st.detailEmail;
    if (!email || st.stopped) { return; }
    goiApi({ ajax: 'detail', email: email }).then(function (j) {
      if (email !== st.detailEmail) { return; }
      elLoi.style.display = 'none';
      var s = JSON.stringify(j.khachHang);
      if (s !== st.detailSig) {
        var daDoi = st.detailSig !== '';
        st.detailSig = s;
        veChiTiet(j.khachHang);
        elChiTietLive.textContent = daDoi ? 'Khách hàng vừa cập nhật thông tin - đã hiển thị dữ liệu mới nhất.' : '';
      }
      if (!elChiTietLive.textContent) {
        elChiTietLive.textContent = 'Tự động cập nhật · Lần cuối ' + gio();
      }
    }).catch(function (e) {
      if (email !== st.detailEmail) { return; }
      if (e && e.code === 401) { hetPhien(); return; }
      if (nguoiDung || (e && e.code === 404)) {
        elLoi.textContent = (e && e.msg) ? e.msg : 'Không tải được chi tiết khách hàng.';
        elLoi.style.display = 'block';
        elChiTiet.innerHTML = '';
      }
    });
  }

  function moChiTiet(email) {
    st.detailEmail = email;
    st.detailSig = '';
    elLoi.style.display = 'none';
    elChiTietLive.textContent = '';
    elChiTiet.innerHTML = '<div class="kh-empty">Đang tải...</div>';
    elModal.classList.add('open');
    elClose.focus();
    taiChiTiet(true);
  }
  function dongChiTiet() {
    st.detailEmail = null;
    elModal.classList.remove('open');
  }

  /* ---------- sự kiện ---------- */
  elBody.addEventListener('click', function (e) {
    var b = e.target.closest ? e.target.closest('.btn-xem') : null;
    if (b) { moChiTiet(b.getAttribute('data-email')); }
  });
  elPager.addEventListener('click', function (e) {
    var b = e.target.closest ? e.target.closest('button[data-p]') : null;
    if (!b || b.disabled) { return; }
    st.trang = parseInt(b.getAttribute('data-p'), 10) || 1;
    taiDanhSach(true);
  });
  elForm.addEventListener('submit', function (e) {
    e.preventDefault();
    st.keyword = elKeyword.value.trim();
    st.trang = 1;
    taiDanhSach(true);
  });
  var tTim = null;
  elKeyword.addEventListener('input', function () {
    clearTimeout(tTim);
    tTim = setTimeout(function () {
      var kw = elKeyword.value.trim();
      if (kw !== st.keyword) { st.keyword = kw; st.trang = 1; taiDanhSach(true); }
    }, 400);
  });
  elClose.addEventListener('click', dongChiTiet);
  elModal.addEventListener('click', function (e) { if (e.target === elModal) { dongChiTiet(); } });
  document.addEventListener('keydown', function (e) {
    if ((e.key === 'Escape' || e.key === 'Esc') && elModal.classList.contains('open')) { dongChiTiet(); }
  });
  // Ảnh lỗi / file không còn -> ảnh mặc định (thử 1 lần). Sự kiện error không nổi bọt nên bắt ở pha capture.
  document.addEventListener('error', function (e) {
    var t = e.target;
    if (t && t.tagName === 'IMG' && t.classList.contains('kh-avt-x') && !t.getAttribute('data-fb')) {
      t.setAttribute('data-fb', '1');
      t.src = DEFAULT_AVT;
    }
  }, true);

  /* ---------- khởi động + tự cập nhật ---------- */
  taiDanhSach(true);
  setInterval(function () {
    if (document.hidden || st.stopped) { return; }
    taiDanhSach(false);
    if (st.detailEmail) { taiChiTiet(false); }
  }, POLL);
  document.addEventListener('visibilitychange', function () {
    if (!document.hidden && !st.stopped) {
      taiDanhSach(false);
      if (st.detailEmail) { taiChiTiet(false); }
    }
  });
})();
