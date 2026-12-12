/* LODI - Chuông thông báo trên Navbar (khách hàng đã đăng nhập).
   Gọi GET /thongbao?action=json để lấy số thông báo chưa đọc + vài thông báo mới nhất,
   POST /thongbao (action=docTatCa, có CSRF) để đánh dấu đã đọc. */
(function () {
  'use strict';
  var root = document.getElementById('lodiBell');
  if (!root) { return; }
  var btn = document.getElementById('lodiBellBtn');
  var badge = document.getElementById('lodiBellN');
  var list = document.getElementById('lodiBellList');
  var readBtn = document.getElementById('lodiBellRead');
  var url = root.getAttribute('data-url');
  var csrf = '';
  var timer = null;
  var dung = false;   // dừng gọi lại khi phiên đã hết (401)

  // Keep the notification control highlighted on the full notification page.
  if (btn && /\/(?:thongbao|view\/thongbao\.jsp)\/?$/.test(window.location.pathname)) {
    btn.classList.add('is-active');
  }

  function icon(loai) {
    if (loai === 'CANH_CAO') { return '\u26A0\uFE0F'; }
    if (loai === 'KHOA_TAI_KHOAN') { return '\uD83D\uDD12'; }
    if (loai === 'MO_KHOA') { return '\uD83D\uDD13'; }
    return '\uD83D\uDD14';
  }
  function esc(s) {
    var d = document.createElement('div');
    d.textContent = (s === null || s === undefined) ? '' : String(s);
    return d.innerHTML;
  }
  function setBadge(n) {
    if (n > 0) {
      badge.hidden = false;
      badge.textContent = n > 99 ? '99+' : String(n);
    } else {
      badge.hidden = true;
    }
    root.classList.toggle('has-new', n > 0);
    btn.setAttribute('aria-label', n > 0 ? ('Thông báo, ' + n + ' chưa đọc') : 'Thông báo');
  }
  function render(ds) {
    if (!ds.length) {
      list.innerHTML = '<div class="lodi-bell-empty">Bạn chưa có thông báo nào.</div>';
      return;
    }
    var h = '';
    ds.forEach(function (t) {
      h += '<a class="lodi-bell-item ' + esc(t.loai) + (t.daDoc ? '' : ' new') + '" href="' + esc(url) + '">'
        + '<span class="ic">' + icon(t.loai) + '</span>'
        + '<span class="tx"><b>' + esc(t.tieuDe) + '</b><em>' + esc(t.noiDung) + '</em><small>' + esc(t.thoiGian) + '</small></span></a>';
    });
    list.innerHTML = h;
  }
  function tai(veDanhSach) {
    if (dung) { return; }
    fetch(url + '?action=json', {
      credentials: 'same-origin', cache: 'no-store',
      headers: { 'X-Requested-With': 'XMLHttpRequest', 'Accept': 'application/json' }
    }).then(function (r) {
      if (r.status === 401) { dung = true; if (timer) { clearInterval(timer); } throw new Error('401'); }
      if (!r.ok) { throw new Error(String(r.status)); }
      return r.json();
    }).then(function (d) {
      csrf = d.csrf || csrf;
      setBadge(d.chuaDoc || 0);
      if (veDanhSach) { render(d.ds || []); }
    }).catch(function () {
      if (veDanhSach) { list.innerHTML = '<div class="lodi-bell-empty">Không tải được thông báo, vui lòng thử lại.</div>'; }
    });
  }
  function moDong(mo) {
    root.classList.toggle('open', mo);
    btn.setAttribute('aria-expanded', mo ? 'true' : 'false');
    if (mo) {
      var account = document.getElementById('lodiAvt');
      var accountBtn = document.getElementById('lodiAvtBtn');
      if (account) { account.classList.remove('open'); }
      if (accountBtn) { accountBtn.setAttribute('aria-expanded', 'false'); }
      var search = document.getElementById('searchInput');
      var results = document.getElementById('searchResult');
      if (results) { results.style.display = 'none'; }
      if (search && document.activeElement === search) { search.blur(); }
      tai(true);
    }
  }

  btn.addEventListener('click', function (e) {
    e.stopPropagation();
    moDong(!root.classList.contains('open'));
  });
  document.addEventListener('click', function (e) {
    if (root.classList.contains('open') && !root.contains(e.target)) { moDong(false); }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && root.classList.contains('open')) { moDong(false); btn.focus(); }
  });
  readBtn.addEventListener('click', function () {
    var body = new URLSearchParams();
    body.set('action', 'docTatCa');
    body.set('csrfToken', csrf);
    fetch(url, {
      method: 'POST', credentials: 'same-origin',
      headers: { 'X-Requested-With': 'XMLHttpRequest', 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
      body: body.toString()
    }).then(function () { tai(true); }).catch(function () { });
  });

  tai(false);
  timer = setInterval(function () {
    if (document.visibilityState === 'visible' && !root.classList.contains('open')) { tai(false); }
  }, 60000);
})();
