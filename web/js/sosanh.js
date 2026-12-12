/* Nút "So sánh" ở trang Sản phẩm / Chi tiết: thêm vào danh sách so sánh (lưu trong session) bằng AJAX. */
(function () {
  var ctx = window.SS_CTX || '';
  var toastEl = document.getElementById('ssToast');
  var barEl = document.getElementById('ssBar');
  var barCount = document.getElementById('ssBarCount');
  var barClose = document.getElementById('ssBarClose');
  var barToggle = document.getElementById('ssBarToggle');
  var barClear = document.getElementById('ssBarClear');
  var barRestore = document.getElementById('ssBarRestore');
  var restoreCount = document.getElementById('ssRestoreCount');
  var timer = null;

  if (barEl && Number(barCount ? barCount.textContent : 0) > 0) {
    requestAnimationFrame(function () { requestAnimationFrame(function () { barEl.classList.remove('is-collapsed'); }); });
  }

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
    if (restoreCount) restoreCount.textContent = n;
    if (n > 0) {
      var shouldSlideIn = barEl.style.display === 'none' || barEl.classList.contains('is-collapsed');
      if (shouldSlideIn) barEl.classList.add('is-collapsed');
      barEl.style.display = 'flex';
      if (barRestore) barRestore.style.display = 'none';
      if (barToggle) barToggle.textContent = '↓';
      if (shouldSlideIn) requestAnimationFrame(function () { requestAnimationFrame(function () { barEl.classList.remove('is-collapsed'); }); });
    } else {
      barEl.style.display = 'none';
      if (barRestore) barRestore.style.display = 'none';
    }
  }

  if (barClose && barEl) {
    barClose.addEventListener('click', function () {
      if (barClear) barClear.click();
    });
  }
  if (barToggle && barEl) {
    barToggle.addEventListener('click', function () {
      barEl.classList.add('is-collapsed');
      if (barRestore && Number(barCount ? barCount.textContent : 0) > 0) barRestore.style.display = 'flex';
    });
  }
  if (barRestore && barEl) {
    barRestore.addEventListener('click', function () {
      if (Number(barCount ? barCount.textContent : 0) < 1) return;
      barEl.style.display = 'flex';
      barEl.classList.remove('is-collapsed');
      barRestore.style.display = 'none';
      if (barToggle) barToggle.textContent = '↓';
    });
  }

  function postCompareAction(action, ma) {
    var body = new URLSearchParams();
    body.append('action', action);
    body.append('ma', ma || '');
    body.append('ajax', '1');
    return fetch(ctx + '/sosanh', { method: 'POST', headers: {'Content-Type': 'application/x-www-form-urlencoded'}, body: body })
      .then(function (r) { return r.json(); });
  }

  function addEmptySlot() {
    var slots = document.getElementById('compareSlots');
    if (!slots || slots.querySelectorAll('.lodi-slot.filled').length >= 2) return;
    var empty = document.createElement('div');
    empty.className = 'lodi-slot empty';
    empty.innerHTML = '<span class="lodi-slot-empty-icon">+</span><span class="lodi-slot-empty-text">Chọn thêm sản phẩm<br>để so sánh</span>';
    slots.appendChild(empty);
  }

  function addProductSlot(button) {
    var slots = document.getElementById('compareSlots');
    var card = button.closest('.card');
    if (!slots || !card) return;
    var image = card.querySelector('.thumb img');
    var category = card.querySelector('.card-meta-row .sub');
    var title = card.querySelector('.info h3');
    var price = card.querySelector('.info .price');
    var slot = document.createElement('div'); slot.className = 'lodi-slot filled'; slot.dataset.id = button.dataset.ma || '';
    var img = document.createElement('img'); img.className = 'lodi-slot-img'; img.alt = title ? title.textContent.trim() : ''; img.src = image ? image.src : '';
    var meta = document.createElement('div'); meta.className = 'lodi-slot-meta';
    var cat = document.createElement('span'); cat.className = 'lodi-slot-cat'; cat.textContent = category ? category.textContent.trim() : '';
    var name = document.createElement('h4'); name.className = 'lodi-slot-title'; name.textContent = title ? title.textContent.trim() : '';
    var amount = document.createElement('span'); amount.className = 'lodi-slot-price';
    if (price) {
      var currentPrice = Array.from(price.childNodes).find(function (node) { return node.nodeType === Node.TEXT_NODE && node.nodeValue.trim(); });
      amount.textContent = currentPrice ? currentPrice.nodeValue.trim() : price.textContent.trim();
    }
    meta.append(cat, name, amount);
    var remove = document.createElement('button'); remove.type = 'button'; remove.className = 'lodi-slot-remove'; remove.dataset.ma = button.dataset.ma || ''; remove.setAttribute('aria-label', 'Bỏ khỏi danh sách so sánh'); remove.textContent = '×';
    slot.append(img, meta, remove);
    var empty = slots.querySelector('.lodi-slot.empty');
    if (empty) empty.replaceWith(slot); else slots.appendChild(slot);
  }

  document.addEventListener('click', function (event) {
    var remove = event.target.closest && event.target.closest('.lodi-slot-remove');
    if (remove && !remove.disabled) {
      remove.disabled = true;
      postCompareAction('xoa', remove.dataset.ma).then(function (data) {
        if (!data.success) { toast(data.message || 'Không thể bỏ sản phẩm.', false); return; }
        var slot = remove.closest('.lodi-slot.filled');
        if (slot) slot.remove();
        var cardButton = Array.from(document.querySelectorAll('.ss-add-btn')).find(function (button) { return button.dataset.ma === remove.dataset.ma; });
        if (cardButton) { cardButton.classList.remove('is-selected'); cardButton.textContent = '⇄ So sánh'; cardButton.setAttribute('aria-pressed', 'false'); }
        addEmptySlot();
        capNhatBar(data.count);
      }).catch(function () { toast('Không kết nối được máy chủ, vui lòng thử lại.', false); }).then(function () { remove.disabled = false; });
      return;
    }
    if (event.target.closest && event.target.closest('#ssBarClear')) {
      var items = Array.from(document.querySelectorAll('#compareSlots .lodi-slot.filled .lodi-slot-remove'));
      Promise.all(items.map(function (button) { return postCompareAction('xoa', button.dataset.ma); }))
        .then(function () {
          document.querySelectorAll('#compareSlots .lodi-slot.filled').forEach(function (slot) { slot.remove(); });
          document.querySelectorAll('#compareSlots .lodi-slot.empty').forEach(function (slot) { slot.remove(); });
          document.querySelectorAll('.ss-add-btn.is-selected').forEach(function (button) { button.classList.remove('is-selected'); button.textContent = '⇄ So sánh'; button.setAttribute('aria-pressed', 'false'); });
          addEmptySlot(); addEmptySlot();
          if (barEl) {
            barEl.classList.add('is-collapsed');
            if (barRestore) barRestore.style.display = 'none';
            window.setTimeout(function () { capNhatBar(0); }, 320);
          } else capNhatBar(0);
        }).catch(function () { toast('Không thể xóa danh sách so sánh.', false); });
    }
  });

  document.addEventListener('click', function (e) {
    var btn = e.target.closest ? e.target.closest('.ss-add-btn') : null;
    if (!btn || btn.disabled || btn.dataset.busy) return;
    e.preventDefault();
    btn.dataset.busy = '1';
    var body = new URLSearchParams();
    var wasSelected = btn.classList.contains('is-selected');
    body.append('action', wasSelected ? 'xoa' : 'them');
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
        if (d.success) {
          btn.classList.toggle('is-selected', !wasSelected);
          btn.textContent = !wasSelected ? '✓ Đang so sánh · Bỏ chọn' : '⇄ So sánh';
          btn.setAttribute('aria-pressed', !wasSelected ? 'true' : 'false');
          if (!wasSelected) addProductSlot(btn);
          else {
            var selectedSlot = Array.from(document.querySelectorAll('#compareSlots .lodi-slot.filled')).find(function (slot) { return slot.dataset.id === btn.dataset.ma; });
            if (selectedSlot) selectedSlot.remove();
            addEmptySlot();
          }
        }
        if (typeof d.count === 'number') capNhatBar(d.count);
      })
      .catch(function () { toast('Không kết nối được máy chủ, vui lòng thử lại.', false); })
      .then(function () { delete btn.dataset.busy; });
  });
})();
