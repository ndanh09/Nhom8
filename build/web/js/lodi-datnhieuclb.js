(function () {
    'use strict';

    var cfg = window.LODI_BULK || {};
    var cards = Array.prototype.slice.call(document.querySelectorAll('.bulk-card'));
    var bar = document.getElementById('bulkBar');
    if (!cards.length || !bar) {
        return;
    }

    var clbSelect = document.getElementById('bulkClb');
    var searchInput = document.getElementById('bulkSearch');
    var sumCount = document.getElementById('bulkCount');
    var sumPrice = document.getElementById('bulkPrice');
    var sumLines = document.getElementById('bulkLines');
    var btnAdd = document.getElementById('bulkAdd');
    var btnClear = document.getElementById('bulkClear');
    var statusBox = document.getElementById('bulkStatus');

    function fmt(n) {
        return Math.round(n).toLocaleString('vi-VN');
    }

    function norm(s) {
        s = (s || '').toLowerCase().replace(/đ/g, 'd');
        try {
            s = s.normalize('NFD').replace(/[\u0300-\u036f]/g, '');
        } catch (e) { /* trình duyệt cũ: bỏ qua */ }
        return s.replace(/\s+/g, ' ').trim();
    }

    function toInt(v) {
        var n = parseInt(v, 10);
        return isNaN(n) || n < 0 ? 0 : n;
    }

    function showStatus(type, html) {
        statusBox.className = 'bulk-status ' + type;
        statusBox.innerHTML = html;
        statusBox.hidden = !html;
    }

    // ===== Chia size trong 1 mẫu áo: nhập tổng + các size đã chọn, size "còn lại" tự lấy phần dư =====
    function recalcCard(card) {
        var inputs = Array.prototype.slice.call(card.querySelectorAll('.bulk-qty'));
        var totalInput = card.querySelector('.bulk-total');
        var restSelect = card.querySelector('.bulk-rest');
        var note = card.querySelector('.bulk-card-note');
        var total = toInt(totalInput.value);
        var restSize = restSelect.value;
        var error = '';

        inputs.forEach(function (inp) {
            inp.readOnly = false;
            inp.parentNode.classList.remove('auto');
        });

        if (total > 0 && restSize) {
            var others = 0;
            var restInput = null;
            inputs.forEach(function (inp) {
                if (inp.getAttribute('data-size') === restSize) {
                    restInput = inp;
                } else {
                    others += toInt(inp.value);
                }
            });
            if (restInput) {
                var rest = total - others;
                if (rest < 0) {
                    error = 'Các size đã nhập (' + others + ') vượt quá tổng ' + total + ' áo.';
                    rest = 0;
                } else if (rest > toInt(restInput.getAttribute('data-ton'))) {
                    error = 'Size ' + restSize + ' chỉ còn ' + restInput.getAttribute('data-ton')
                            + ' áo, không đủ nhận phần còn lại (' + rest + ').';
                }
                restInput.value = rest;
                restInput.readOnly = true;
                restInput.parentNode.classList.add('auto');
            }
        }

        inputs.forEach(function (inp) {
            var v = toInt(inp.value);
            var ton = toInt(inp.getAttribute('data-ton'));
            if (!error && v > ton) {
                error = 'Size ' + inp.getAttribute('data-size') + ' chỉ còn ' + ton + ' áo.';
            }
        });

        card.setAttribute('data-error', error ? '1' : '');
        note.textContent = error;
        note.classList.toggle('err', !!error);
        card.classList.toggle('has-error', !!error);
    }

    function cardPicked(card) {
        var parts = [];
        var count = 0;
        var price = 0;
        Array.prototype.forEach.call(card.querySelectorAll('.bulk-qty'), function (inp) {
            var v = toInt(inp.value);
            if (v > 0) {
                parts.push(inp.getAttribute('data-size') + '×' + v);
                count += v;
                price += v * toInt(inp.getAttribute('data-gia'));
            }
        });
        return {parts: parts, count: count, price: price};
    }

    function refreshSummary() {
        var count = 0;
        var price = 0;
        var lines = [];
        var hasError = false;
        cards.forEach(function (card) {
            var p = cardPicked(card);
            card.classList.toggle('picked', p.count > 0);
            var tag = card.querySelector('.bulk-card-count');
            tag.textContent = p.count > 0 ? p.count + ' áo' : '';
            if (card.getAttribute('data-error')) {
                hasError = true;
            }
            if (p.count > 0) {
                count += p.count;
                price += p.price;
                lines.push('<li><b>' + card.getAttribute('data-name').replace(/</g, '&lt;') + '</b>: '
                        + p.parts.join(', ') + ' <em>(' + p.count + ' áo)</em></li>');
            }
        });
        sumCount.textContent = count;
        sumPrice.textContent = fmt(price) + 'đ';
        sumLines.innerHTML = lines.length ? lines.join('') : '<li class="muted">Chưa chọn áo nào. Nhập số lượng ở từng size bên trên.</li>';
        btnAdd.disabled = count === 0 || hasError;
        bar.classList.toggle('active', count > 0);
    }

    function onChange(card) {
        recalcCard(card);
        refreshSummary();
    }

    cards.forEach(function (card) {
        Array.prototype.forEach.call(card.querySelectorAll('.bulk-qty, .bulk-total, .bulk-rest'), function (el) {
            el.addEventListener('input', function () { onChange(card); });
            el.addEventListener('change', function () { onChange(card); });
        });
        Array.prototype.forEach.call(card.querySelectorAll('[data-step]'), function (btn) {
            btn.addEventListener('click', function () {
                var inp = btn.parentNode.querySelector('.bulk-qty');
                if (inp.disabled || inp.readOnly) {
                    return;
                }
                var v = toInt(inp.value) + parseInt(btn.getAttribute('data-step'), 10);
                inp.value = Math.max(0, v);
                onChange(card);
            });
        });
    });

    // ===== Lọc theo CLB + tìm tên =====
    function applyFilter() {
        var clb = clbSelect ? clbSelect.value : '';
        var q = norm(searchInput ? searchInput.value : '');
        var shown = 0;
        cards.forEach(function (card) {
            var ok = (!clb || card.getAttribute('data-clb') === clb)
                    && (!q || norm(card.getAttribute('data-name')).indexOf(q) >= 0);
            card.hidden = !ok;
            if (ok) {
                shown++;
            }
        });
        document.getElementById('bulkEmpty').hidden = shown > 0;
    }

    if (clbSelect) {
        clbSelect.addEventListener('change', applyFilter);
    }
    if (searchInput) {
        searchInput.addEventListener('input', applyFilter);
    }

    // ===== Chọn nhanh CLB từ thẻ mẫu in bên dưới (nếu có) =====
    window.LodiBulk = {
        chonClb: function (clb) {
            if (clbSelect && clb) {
                clbSelect.value = clb;
                if (clbSelect.value !== clb) {
                    clbSelect.value = '';
                }
                applyFilter();
            }
        }
    };

    // ===== Gửi vào giỏ =====
    function resetAll() {
        cards.forEach(function (card) {
            Array.prototype.forEach.call(card.querySelectorAll('.bulk-qty'), function (inp) { inp.value = 0; });
            card.querySelector('.bulk-total').value = '';
            onChange(card);
        });
    }

    btnClear.addEventListener('click', function () {
        resetAll();
        showStatus('', '');
    });

    btnAdd.addEventListener('click', function () {
        if (!cfg.login) {
            alert('Bạn cần đăng nhập trước khi thêm vào giỏ hàng!');
            window.location.href = cfg.ctx + '/view/dangnhap.jsp';
            return;
        }
        var body = new URLSearchParams();
        var count = 0;
        cards.forEach(function (card) {
            Array.prototype.forEach.call(card.querySelectorAll('.bulk-qty'), function (inp) {
                var v = toInt(inp.value);
                if (v > 0) {
                    body.append('ma', inp.getAttribute('data-ma'));
                    body.append('sl', v);
                    count += v;
                }
            });
        });
        if (!count) {
            return;
        }
        btnAdd.disabled = true;
        showStatus('info', 'Đang thêm ' + count + ' áo vào giỏ hàng...');
        fetch(cfg.ctx + '/datnhieuclbservlet', {
            method: 'POST',
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: body
        }).then(function (r) { return r.json(); }).then(function (data) {
            if (data.success) {
                var badge = document.querySelector('.cart-count');
                if (badge && typeof data.cartCount === 'number') {
                    badge.textContent = data.cartCount;
                }
                showStatus('ok', 'Đã thêm <b>' + data.added + ' áo</b> (' + data.lines + ' dòng) vào giỏ hàng. '
                        + '<a href="' + cfg.ctx + '/giohangservlet">Mở giỏ hàng</a> để đổi size, in tên &amp; số hoặc thanh toán.');
                resetAll();
            } else {
                showStatus('err', (data.message || 'Không thể thêm vào giỏ hàng.').replace(/</g, '&lt;'));
                refreshSummary();
            }
        }).catch(function () {
            showStatus('err', 'Có lỗi kết nối, vui lòng thử lại.');
            refreshSummary();
        });
    });

    cards.forEach(recalcCard);
    refreshSummary();
    applyFilter();
})();
