/*
 * KIỂM TRA LỖI BỐ CỤC & VÙNG IN (LuongDucAnh) - trang /kiemtrabocuc (luồng Quản lý sản phẩm)
 *  - Vẽ lại áo của từng thiết kế / dòng đơn bằng LodiAo.svg() (js/lodi-thietkemau.js, phải nạp TRƯỚC file này)
 *    rồi vẽ chồng: vùng in an toàn (xanh, nét đứt) + khung logo thật sự được vẽ (xanh = hợp lệ, vàng = cảnh báo, đỏ = lỗi).
 *  - Công tắc "Hiện vùng in" bật / tắt lớp vẽ chồng.
 *  Việc kiểm tra thật làm ở SERVER (util.KiemTraBoCuc); JS chỉ để NHÌN. Số liệu hình học do server gửi qua thuộc tính data-*.
 */
(function () {
    'use strict';

    var MAU = {0: '#2e8b57', 1: '#d68a00', 2: '#b3261e'};

    function so(el, ten) {
        var v = parseFloat(el.getAttribute('data-' + ten));
        return isNaN(v) ? 0 : v;
    }

    function ve(el, i) {
        if (typeof LodiAo === 'undefined') {
            el.textContent = 'Không nạp được bản vẽ áo.';
            return;
        }
        var g = function (n) {
            return el.getAttribute('data-' + n);
        };
        var svg = LodiAo.svg({
            than: g('than'), tay: g('tay'), co: g('co'), botay: g('botay'), vien: g('vien'),
            hoatiet: g('hoatiet'), kieu: g('kieu'), logo: g('logo'), vitri: g('vitri'), cologo: g('cologo')
        }, {uid: 'kt' + i});

        var vung = g('vung');
        var rong = so(el, 'lw');
        if (vung && rong > 0) {
            var muc = parseInt(g('muc'), 10) || 0;
            var mau = MAU[muc] || MAU[0];
            var chong = '<path class="kt-zone" d="' + vung + '" fill="rgba(46,160,90,.18)" stroke="#2e8b57" stroke-width="1" '
                    + 'stroke-dasharray="3 2" style="pointer-events:none"/>'
                    + '<rect x="' + so(el, 'lx') + '" y="' + so(el, 'ly') + '" width="' + rong + '" height="' + so(el, 'lh')
                    + '" fill="none" stroke="' + mau + '" stroke-width="1.6" style="pointer-events:none"/>';
            var cuoi = svg.lastIndexOf('</svg>');
            svg = svg.substring(0, cuoi) + chong + svg.substring(cuoi);
        }
        el.innerHTML = svg;
    }

    function batDau() {
        var ds = document.querySelectorAll('.kt-ao[data-than]');
        for (var i = 0; i < ds.length; i++) {
            ve(ds[i], i);
        }
        var cb = document.getElementById('ktHienVung');
        if (cb) {
            var dong = function () {
                document.body.classList.toggle('kt-hide-zone', !cb.checked);
            };
            cb.addEventListener('change', dong);
            dong();
        }
        // Xác nhận trước khi bấm nút có data-xacnhan (TỪ CHỐI = từ chối thiết kế / hủy đơn khách đã đặt)
        document.addEventListener('submit', function (e) {
            var nut = e.submitter;
            var hoi = nut && nut.getAttribute ? nut.getAttribute('data-xacnhan') : null;
            if (hoi && !window.confirm(hoi)) {
                e.preventDefault();
            }
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', batDau);
    } else {
        batDau();
    }
})();
