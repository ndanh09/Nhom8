/* LODI - Avatar + popup thông tin khách hàng trên Navbar (Hoàng Thanh Sơn) */
(function () {
  'use strict';
  var box = document.getElementById('lodiAvt');
  if (!box) { return; }
  var btn = document.getElementById('lodiAvtBtn');
  var pop = document.getElementById('lodiAvtPop');
  if (!btn || !pop) { return; }

  // Keep the account control highlighted while its destination page is active.
  if (/\/(?:trangcanhan|view\/trangcanhan\.jsp)\/?$/.test(window.location.pathname)) {
    btn.classList.add('is-active');
  }

  function mo() {
    box.classList.add('open');
    btn.setAttribute('aria-expanded', 'true');
  }
  function dong() {
    box.classList.remove('open');
    btn.setAttribute('aria-expanded', 'false');
  }
  function dongCacPanelKhac() {
    var bell = document.getElementById('lodiBell');
    var bellBtn = document.getElementById('lodiBellBtn');
    if (bell) { bell.classList.remove('open'); }
    if (bellBtn) { bellBtn.setAttribute('aria-expanded', 'false'); }
    var search = document.getElementById('searchInput');
    var results = document.getElementById('searchResult');
    if (results) { results.style.display = 'none'; }
    if (search && document.activeElement === search) { search.blur(); }
  }

  // Nhấn avatar: lần 1 mở, lần 2 đóng
  btn.addEventListener('click', function (e) {
    e.stopPropagation();
    if (box.classList.contains('open')) { dong(); } else { dongCacPanelKhac(); mo(); }
  });
  // Nhấn trong popup thì không đóng (trừ khi bấm vào liên kết, trang sẽ chuyển đi)
  pop.addEventListener('click', function (e) { e.stopPropagation(); });
  // Nhấn ra ngoài popup: tự đóng
  document.addEventListener('click', dong);
  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' || e.key === 'Esc') { dong(); }
  });

  // Ảnh lỗi / file không còn: quay về ảnh mặc định (chỉ thử 1 lần để không lặp vô hạn)
  var macDinh = box.getAttribute('data-default');
  var imgs = box.querySelectorAll('img[data-avt]');
  for (var i = 0; i < imgs.length; i++) {
    imgs[i].addEventListener('error', function () {
      if (macDinh && this.getAttribute('src') !== macDinh) { this.setAttribute('src', macDinh); }
    });
  }
})();
