/* Nút "So sánh" ở trang Sản phẩm / Chi tiết: thêm vào danh sách so sánh (lưu trong session) bằng AJAX. */
(function () {
  var ctx = window.SS_CTX || '';
  var toastEl = document.getElementById('ssToast');
  var barEl = document.getElementById('ssBar');
  var barCount = document.getElementById('ssBarCount');
  var timer = null;

  function toast(msg, ok) {
    if (!toastEl) { alert(msg); return; }
    toastEl.textContent = msg;
    toastEl.className = 'ss-toast show' + (ok ? '' : ' err');
    clearTimeout(timer);
    timer = setTimeout(function () { toastEl.className = 'ss-toast'; }, 3200);
  }

  function capNhatBar(n) {
    if (!barEl) return;
    if (barCount) barCount.textContent = n;
    barEl.style.display = n > 0 ? 'flex' : 'none';
  }

  document.addEventListener('click', function (e) {
    var btn = e.target.closest ? e.target.closest('.ss-add-btn') : null;
    if (!btn || btn.disabled || btn.dataset.busy) return;
    e.preventDefault();
    btn.dataset.busy = '1';
    var body = new URLSearchParams();
    body.append('action', 'them');
    body.append('ma', btn.dataset.ma || '');
    body.append('ajax', '1');
    fetch(ctx + '/sosanh', {
      method: 'POST',
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: body
    })
      .then(function (r) { return r.json(); })
      .then(function (d) {
        toast(d.message || 'Có lỗi xảy ra.', !!d.success);
        if (typeof d.count === 'number') capNhatBar(d.count);
      })
      .catch(function () { toast('Không kết nối được máy chủ, vui lòng thử lại.', false); })
      .then(function () { delete btn.dataset.busy; });
  });
})();
