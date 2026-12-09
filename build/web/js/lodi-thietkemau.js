/*
 * THIẾT KẾ MÀU SẮC ÁO (LuongDucAnh)
 *  - LodiAo.svg(thietKe, tuyChon) : vẽ áo bằng SVG từ màu từng bộ phận (dùng chung cho trình thiết kế, danh sách của khách, trang admin)
 *  - Trình thiết kế (trang /thietkemauao): chọn màu từng bộ phận, nhập mã HEX, bảng màu nhanh, bộ phối sẵn, họa tiết, logo
 *  - Mọi phần tử có thuộc tính data-ao sẽ được vẽ thành áo thu nhỏ (đọc các data-than, data-tay, ...).
 *  Server vẫn kiểm tra lại toàn bộ dữ liệu (ThietKeMauAoDAO) - JS chỉ để xem trước và báo lỗi sớm.
 */
var LodiAo = (function () {
    'use strict';

    // Các bộ phận chọn màu: khóa -> tên hiển thị (khóa = hậu tố của tên trường form: mauthan, mautay, ...)
    var BO_PHAN = [
        {k: 'than', ten: 'Thân áo'},
        {k: 'tay', ten: 'Tay áo'},
        {k: 'co', ten: 'Cổ áo'},
        {k: 'botay', ten: 'Bo tay'},
        {k: 'vien', ten: 'Viền'},
        {k: 'hoatiet', ten: 'Họa tiết'}
    ];

    var BANG_MAU = ['#FFFFFF', '#111111', '#C8102E', '#E4572E', '#F5C400', '#C9A24B', '#2E9E4F',
        '#0B6B3A', '#1E5BC6', '#0B1F4B', '#6EC1F0', '#7B2D8E', '#E75A9B', '#8C8C8C'];

    var BO_PHOI = [
        {ten: 'Đỏ truyền thống', than: '#C8102E', tay: '#C8102E', co: '#FFFFFF', botay: '#FFFFFF', vien: '#0D0D0E', hoatiet: '#FFFFFF', kieu: 'none'},
        {ten: 'Xanh navy - Vàng', than: '#0B1F4B', tay: '#0B1F4B', co: '#F5C400', botay: '#F5C400', vien: '#F5C400', hoatiet: '#F5C400', kieu: 'none'},
        {ten: 'Đen - Vàng Gold', than: '#111111', tay: '#111111', co: '#C9A24B', botay: '#C9A24B', vien: '#C9A24B', hoatiet: '#2A2A2A', kieu: 'socdoc'},
        {ten: 'Trắng - Xanh dương', than: '#FFFFFF', tay: '#FFFFFF', co: '#1E5BC6', botay: '#1E5BC6', vien: '#1E5BC6', hoatiet: '#1E5BC6', kieu: 'none'},
        {ten: 'Sọc xanh - trắng', than: '#FFFFFF', tay: '#FFFFFF', co: '#0F6BB8', botay: '#0F6BB8', vien: '#0F6BB8', hoatiet: '#6EC1F0', kieu: 'socdoc'},
        {ten: 'Xanh lá - Trắng', than: '#0B6B3A', tay: '#0B6B3A', co: '#FFFFFF', botay: '#FFFFFF', vien: '#FFFFFF', hoatiet: '#2E9E4F', kieu: 'socngang'}
    ];

    // Cỡ logo (đơn vị viewBox) và tâm của từng vị trí
    var CO_LOGO = {S: 26, M: 38, L: 54};
    var VI_TRI = {
        'nguc-trai': {x: 232, y: 106, max: 60},   // ngực TRÁI của người mặc = bên phải khi nhìn vào ảnh
        'nguc-phai': {x: 168, y: 106, max: 60},
        'giua-nguc': {x: 200, y: 160, max: 90},
        'tay-trai': {x: 328, y: 124, max: 36}
    };

    var HEX6 = /^#[0-9A-F]{6}$/;
    var HEX3 = /^#[0-9A-F]{3}$/;

    /** Chuẩn hóa mã màu nhập tay -> #RRGGBB hoa; null nếu sai. (Giống ThietKeMauAoDAO.chuanHoaMau ở server.) */
    function chuanHoaMau(s) {
        s = String(s == null ? '' : s).trim().toUpperCase();
        if (!s) {
            return null;
        }
        if (s.charAt(0) !== '#') {
            s = '#' + s;
        }
        if (HEX6.test(s)) {
            return s;
        }
        if (HEX3.test(s)) {
            return '#' + s[1] + s[1] + s[2] + s[2] + s[3] + s[3];
        }
        return null;
    }

    function mauOk(s, macDinh) {
        return chuanHoaMau(s) || macDinh;
    }

    function esc(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) {
            return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c];
        });
    }

    function dinhNghiaHoaTiet(kieu, pid, mau) {
        var o = '<pattern id="' + pid + '" patternUnits="userSpaceOnUse" ';
        switch (kieu) {
            case 'socdoc':
                return o + 'width="26" height="26"><rect x="0" y="0" width="12" height="26" fill="' + mau + '"/></pattern>';
            case 'socngang':
                return o + 'width="26" height="26"><rect x="0" y="0" width="26" height="12" fill="' + mau + '"/></pattern>';
            case 'chambi':
                return o + 'width="24" height="24"><circle cx="12" cy="12" r="4.6" fill="' + mau + '"/></pattern>';
            case 'cheo':
                return o + 'width="22" height="22" patternTransform="rotate(45)"><rect x="0" y="0" width="10" height="22" fill="' + mau + '"/></pattern>';
            case 'caro':
                return o + 'width="30" height="30"><rect x="0" y="0" width="15" height="15" fill="' + mau + '"/><rect x="15" y="15" width="15" height="15" fill="' + mau + '"/></pattern>';
            default:
                return '';
        }
    }

    /**
     * Vẽ áo (nhìn từ phía trước) thành chuỗi SVG.
     * @param d  {than, tay, co, botay, vien, hoatiet, kieu, logo, vitri, cologo}  (màu dạng #RRGGBB)
     * @param o  {uid: mã duy nhất cho id trong SVG, tuongTac: cho phép bấm vào bộ phận, giuCho: hiện khung logo trống}
     */
    function svg(d, o) {
        d = d || {};
        o = o || {};
        var uid = 'ao' + (o.uid != null ? o.uid : Math.floor(Math.random() * 1e9));
        var than = mauOk(d.than, '#C8102E'), tay = mauOk(d.tay, '#C8102E'), co = mauOk(d.co, '#FFFFFF');
        var botay = mauOk(d.botay, '#FFFFFF'), vien = mauOk(d.vien, '#0D0D0E'), hoatiet = mauOk(d.hoatiet, '#FFFFFF');
        var kieu = d.kieu || 'none';
        var vienNet = 'rgba(0,0,0,.30)';
        var tt = o.tuongTac ? ' class="tkm-part" ' : ' ';

        var BODY = 'M128,56 L150,56 Q200,106 250,56 L272,56 L268,148 L284,336 L116,336 L132,148 Z';
        var SL_L = 'M128,56 L46,106 L70,176 L132,148 Z';
        var SL_R = 'M272,56 L354,106 L330,176 L268,148 Z';
        var CU_L = 'M46,106 L70,176 L83,169.5 L59,100.5 Z';
        var CU_R = 'M354,106 L330,176 L317,169.5 L341,100.5 Z';

        var h = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 20 400 330" role="img" aria-label="Áo thiết kế">';
        h += '<defs>';
        h += '<clipPath id="' + uid + 'cl"><path d="' + BODY + '"/><path d="' + SL_L + '"/><path d="' + SL_R + '"/></clipPath>';
        h += '<clipPath id="' + uid + 'cs"><path d="' + SL_L + '"/><path d="' + SL_R + '"/></clipPath>';
        h += '<clipPath id="' + uid + 'cb"><path d="' + BODY + '"/></clipPath>';
        if (kieu !== 'none') {
            h += dinhNghiaHoaTiet(kieu, uid + 'p', hoatiet);
        }
        h += '</defs>';

        // lỗ cổ (mặt trong lưng áo)
        h += '<path d="M150,56 Q200,106 250,56 Q200,44 150,56 Z" fill="#D9D5C8" stroke="' + vienNet + '" stroke-width="1"/>';
        // thân + tay
        h += '<path' + tt + 'data-part="than" d="' + BODY + '" fill="' + than + '" stroke="' + vienNet + '" stroke-width="1.5" stroke-linejoin="round"/>';
        h += '<path' + tt + 'data-part="tay" d="' + SL_L + '" fill="' + tay + '" stroke="' + vienNet + '" stroke-width="1.5" stroke-linejoin="round"/>';
        h += '<path' + tt + 'data-part="tay" d="' + SL_R + '" fill="' + tay + '" stroke="' + vienNet + '" stroke-width="1.5" stroke-linejoin="round"/>';
        // họa tiết phủ lên thân + tay
        if (kieu !== 'none') {
            h += '<g clip-path="url(#' + uid + 'cl)" style="pointer-events:none">'
                    + '<rect x="0" y="0" width="400" height="400" fill="url(#' + uid + 'p)"/></g>';
        }
        // viền: gấu áo + đường may vai
        h += '<g' + tt + 'data-part="vien">';
        h += '<g clip-path="url(#' + uid + 'cb)"><rect x="100" y="322" width="200" height="16" fill="' + vien + '"/></g>';
        h += '<line x1="128" y1="56" x2="132" y2="148" stroke="' + vien + '" stroke-width="3.2" stroke-linecap="round"/>';
        h += '<line x1="272" y1="56" x2="268" y2="148" stroke="' + vien + '" stroke-width="3.2" stroke-linecap="round"/>';
        h += '</g>';
        // bo tay
        h += '<g clip-path="url(#' + uid + 'cs)">';
        h += '<path' + tt + 'data-part="botay" d="' + CU_L + '" fill="' + botay + '" stroke="' + vienNet + '" stroke-width="1"/>';
        h += '<path' + tt + 'data-part="botay" d="' + CU_R + '" fill="' + botay + '" stroke="' + vienNet + '" stroke-width="1"/>';
        h += '</g>';
        // cổ áo
        h += '<path d="M146,55 Q200,110 254,55" fill="none" stroke="' + vienNet + '" stroke-width="14.5" stroke-linecap="round"/>';
        h += '<path' + tt + 'data-part="co" d="M146,55 Q200,110 254,55" fill="none" stroke="' + co + '" stroke-width="12" stroke-linecap="round"/>';

        // logo
        var vt = VI_TRI[d.vitri] || VI_TRI['nguc-trai'];
        var kt = Math.min(CO_LOGO[d.cologo] || CO_LOGO.M, vt.max);
        if (d.vitri === 'giua-nguc') {
            kt = Math.min(Math.round((CO_LOGO[d.cologo] || CO_LOGO.M) * 1.5), vt.max);
        }
        if (d.logo) {
            h += '<image href="' + esc(d.logo) + '" x="' + (vt.x - kt / 2) + '" y="' + (vt.y - kt / 2) + '" width="' + kt + '" height="' + kt
                    + '" preserveAspectRatio="xMidYMid meet" style="pointer-events:none"/>';
        } else if (o.giuCho) {
            h += '<g style="pointer-events:none"><circle cx="' + vt.x + '" cy="' + vt.y + '" r="' + (kt / 2) + '" fill="rgba(255,255,255,.18)" stroke="#888" stroke-width="1.2" stroke-dasharray="4 3"/>'
                    + '<text x="' + vt.x + '" y="' + (vt.y + 3.5) + '" text-anchor="middle" font-size="' + Math.max(8, kt / 4.2) + '" fill="#777" font-family="sans-serif">LOGO</text></g>';
        }
        h += '</svg>';
        return h;
    }

    /** Đọc 1 thiết kế từ các thuộc tính data-* của phần tử. */
    function docTuDuLieu(el) {
        var g = function (n) {
            return el.getAttribute('data-' + n);
        };
        return {than: g('than'), tay: g('tay'), co: g('co'), botay: g('botay'), vien: g('vien'),
            hoatiet: g('hoatiet'), kieu: g('kieu'), logo: g('logo'), vitri: g('vitri'), cologo: g('cologo')};
    }

    /** Vẽ mọi áo thu nhỏ trong trang ([data-ao]). Bấm vào áo (data-phongto) để xem lớn. */
    function veTatCaDanhSach() {
        var ds = document.querySelectorAll('[data-ao]');
        for (var i = 0; i < ds.length; i++) {
            ds[i].innerHTML = svg(docTuDuLieu(ds[i]), {uid: 'l' + i});
        }
        document.addEventListener('click', function (e) {
            var el = e.target.closest ? e.target.closest('[data-ao][data-phongto]') : null;
            if (!el) {
                return;
            }
            var lop = document.createElement('div');
            lop.className = 'tkm-lightbox';
            lop.innerHTML = '<div class="tkm-lightbox-in">' + svg(docTuDuLieu(el), {uid: 'big'}) + '<button type="button" aria-label="Đóng">&times;</button></div>';
            lop.addEventListener('click', function () {
                document.body.removeChild(lop);
            });
            document.body.appendChild(lop);
        });
    }

    // ================== TRÌNH THIẾT KẾ ==================
    function khoiTaoTrinhThietKe(form) {
        var $ = function (id) {
            return document.getElementById(id);
        };
        var khung = $('tkmSvg');
        var chon = 'than';          // bộ phận đang được chọn (bảng màu nhanh áp vào bộ phận này)
        var logoUrl = form.getAttribute('data-logo-cu') || null;
        var blobUrl = null;
        var loi = $('tkmLoiHex');

        function hex(k) {
            return chuanHoaMau($('h_' + k).value);
        }

        function ve() {
            var design = {
                than: hex('than'), tay: hex('tay'), co: hex('co'), botay: hex('botay'), vien: hex('vien'), hoatiet: hex('hoatiet'),
                kieu: $('kieuhoatiet').value, logo: logoUrl, vitri: $('vitrilogo').value, cologo: $('cologo').value
            };
            window.LodiStudioPreview.update(design, {
                playerName: $('inputPlayerName').value,
                playerNumber: $('inputPlayerNumber').value,
                sponsor: $('inputSponsor').value
            });
            Array.prototype.forEach.call($('patternSelector').querySelectorAll('[data-pattern]'), function (button) {
                button.classList.toggle('active', button.getAttribute('data-pattern') === design.kieu);
            });
            // họa tiết "không" thì ô màu họa tiết mờ đi cho dễ hiểu
            $('row_hoatiet').classList.toggle('tkm-dim', $('kieuhoatiet').value === 'none');
        }

        function danhDauChon() {
            BO_PHAN.forEach(function (b) {
                $('row_' + b.k).classList.toggle('on', b.k === chon);
            });
            $('tkmDangChon').textContent = (BO_PHAN.filter(function (b) {
                return b.k === chon;
            })[0] || {}).ten;
        }

        function datMau(k, m) {
            m = chuanHoaMau(m);
            if (!m) {
                return;
            }
            $('h_' + k).value = m;
            $('c_' + k).value = m.toLowerCase();
            $('h_' + k).classList.remove('bad');
            ve();
        }

        // ----- từng dòng bộ phận -----
        BO_PHAN.forEach(function (b) {
            var c = $('c_' + b.k), t = $('h_' + b.k), row = $('row_' + b.k);
            c.value = mauOk(t.value, '#FFFFFF').toLowerCase();
            c.addEventListener('input', function () {
                chon = b.k;
                danhDauChon();
                datMau(b.k, c.value);
            });
            t.addEventListener('input', function () {
                chon = b.k;
                danhDauChon();
                var m = chuanHoaMau(t.value);
                t.classList.toggle('bad', !m);
                if (m) {
                    c.value = m.toLowerCase();
                    ve();
                }
            });
            t.addEventListener('blur', function () {      // gõ xong thì tự chuẩn hóa (vd "c8102e" -> "#C8102E")
                var m = chuanHoaMau(t.value);
                if (m) {
                    t.value = m;
                    t.classList.remove('bad');
                }
            });
            row.addEventListener('click', function (e) {
                if (e.target === row || e.target.className === 'tkm-label') {
                    chon = b.k;
                    danhDauChon();
                }
            });
        });

        // ----- bấm thẳng vào áo để chọn bộ phận -----
        khung.addEventListener('click', function (e) {
            var p = e.target.closest ? e.target.closest('[data-part]') : null;
            if (p) {
                chon = p.getAttribute('data-part');
                danhDauChon();
            }
        });

        // ----- bảng màu nhanh -----
        var bang = $('tkmBang');
        BANG_MAU.forEach(function (m) {
            var b = document.createElement('button');
            b.type = 'button';
            b.className = 'tkm-sw';
            b.style.background = m;
            b.title = m;
            b.setAttribute('aria-label', 'Màu ' + m);
            b.addEventListener('click', function () {
                datMau(chon, m);
            });
            bang.appendChild(b);
        });

        // ----- bộ phối sẵn -----
        var bp = $('tkmBoPhoi');
        BO_PHOI.forEach(function (s) {
            var b = document.createElement('button');
            b.type = 'button';
            b.className = 'tkm-theme';
            b.innerHTML = '<span class="tkm-theme-dots"><i style="background:' + s.than + '"></i><i style="background:' + s.co + '"></i><i style="background:' + s.vien + '"></i></span>' + esc(s.ten);
            b.addEventListener('click', function () {
                BO_PHAN.forEach(function (x) {
                    datMau(x.k, s[x.k]);
                });
                $('kieuhoatiet').value = s.kieu;
                ve();
            });
            bp.appendChild(b);
        });

        var patternSelector = $('patternSelector');
        Array.prototype.forEach.call($('kieuhoatiet').options, function (option) {
            var button = document.createElement('button');
            button.type = 'button';
            button.className = 'tkm-pattern-btn';
            button.setAttribute('data-pattern', option.value);
            button.textContent = option.textContent;
            button.addEventListener('click', function () {
                $('kieuhoatiet').value = option.value;
                ve();
            });
            patternSelector.appendChild(button);
        });

        $('kieuhoatiet').addEventListener('change', ve);
        $('vitrilogo').addEventListener('change', ve);
        $('cologo').addEventListener('change', ve);
        ['inputPlayerName', 'inputPlayerNumber', 'inputSponsor'].forEach(function (id) {
            $(id).addEventListener('input', ve);
        });

        // ----- logo -----
        var file = $('logofile'), xoa = $('xoalogo');
        file.addEventListener('change', function () {
            var f = file.files && file.files[0];
            if (!f) {
                return;
            }
            if (!/^image\/(png|jpe?g|gif|webp|bmp|avif)$/i.test(f.type)) {
                alert('Chỉ chấp nhận ảnh png, jpg, gif, webp, bmp hoặc avif!');
                file.value = '';
                return;
            }
            if (f.size > 2 * 1024 * 1024) {
                alert('Ảnh logo quá lớn! Tối đa 2MB.');
                file.value = '';
                return;
            }
            if (blobUrl) {
                URL.revokeObjectURL(blobUrl);
            }
            blobUrl = URL.createObjectURL(f);
            logoUrl = blobUrl;
            if (xoa) {
                xoa.checked = false;
            }
            ve();
        });
        if (xoa) {
            xoa.addEventListener('change', function () {
                logoUrl = xoa.checked ? null : (blobUrl || form.getAttribute('data-logo-cu') || null);
                ve();
            });
        }
        $('tkmBoLogo').addEventListener('click', function () {   // bỏ file vừa chọn
            file.value = '';
            if (blobUrl) {
                URL.revokeObjectURL(blobUrl);
                blobUrl = null;
            }
            logoUrl = (xoa && xoa.checked) ? null : (form.getAttribute('data-logo-cu') || null);
            ve();
        });

        // ----- kiểm tra trước khi gửi -----
        form.addEventListener('submit', function (e) {
            for (var i = 0; i < BO_PHAN.length; i++) {
                var k = BO_PHAN[i].k, m = hex(k);
                if (!m) {
                    e.preventDefault();
                    $('h_' + k).classList.add('bad');
                    $('h_' + k).focus();
                    loi.textContent = 'Mã màu của "' + BO_PHAN[i].ten + '" không hợp lệ. Nhập dạng #RRGGBB, ví dụ #C8102E.';
                    loi.style.display = 'block';
                    return;
                }
                $('h_' + k).value = m;
            }
            if (!window.LodiStudioPreview.savePrintDetails()) {
                e.preventDefault();
                loi.textContent = 'Ghi chú vượt quá 255 ký tự sau khi thêm tên, số áo và chữ in. Hãy rút ngắn ghi chú rồi thử lại.';
                loi.style.display = 'block';
                return;
            }
            loi.style.display = 'none';
        });

        $('tkmDatLai').addEventListener('click', function () {
            BO_PHAN.forEach(function (x) {
                datMau(x.k, BO_PHOI[0][x.k]);
            });
            $('kieuhoatiet').value = BO_PHOI[0].kieu;
            ve();
        });

        // Nút "Xem áo 3D" (js/lodi-xem3d.js) lấy đúng màu / họa tiết / logo đang chọn trong trình thiết kế
        window.LodiAoHienTai = function () {
            return {than: hex('than') || '#C8102E', tay: hex('tay') || '#C8102E', co: hex('co') || '#FFFFFF',
                botay: hex('botay') || '#FFFFFF', vien: hex('vien') || '#0D0D0E', hoatiet: hex('hoatiet') || '#FFFFFF',
                kieu: $('kieuhoatiet').value, logo: logoUrl, vitri: $('vitrilogo').value, cologo: $('cologo').value,
                playerName: $('inputPlayerName').value, playerNumber: $('inputPlayerNumber').value, sponsor: $('inputSponsor').value,
                ten: (form.elements['ten'] || {}).value || ''};
        };

        danhDauChon();
        ve();
    }

    // ================== MUA ÁO THIẾT KẾ: cập nhật đơn giá khi đổi size (server vẫn tự tính lại giá) ==================
    function khoiTaoMua() {
        var ds = document.querySelectorAll('form.tkm-buy');
        var dinhDang = function (n) {
            return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.') + 'đ';
        };
        Array.prototype.forEach.call(ds, function (f) {
            var sel = f.querySelector('.tkm-buy-size');
            var tien = f.querySelector('.tkm-buy-tien');
            var don = f.querySelector('.tkm-buy-don');
            var slText = f.querySelector('.tkm-buy-sl');
            var slInput = f.querySelector('input[name=soluong]');
            var phi = parseInt(f.getAttribute('data-phi'), 10) || 0;
            if (!sel || !tien) {
                return;
            }
            // Chọn sẵn size đầu tiên còn hàng
            for (var i = 0; i < sel.options.length; i++) {
                if (!sel.options[i].disabled) {
                    sel.selectedIndex = i;
                    break;
                }
            }
            // Đơn giá theo size; thành tiền = đơn giá x số lượng (1 áo 330.000đ thì 2 áo 660.000đ, 3 áo 990.000đ...)
            var capNhat = function () {
                var o = sel.options[sel.selectedIndex];
                var gia = (parseInt(o ? o.getAttribute('data-gia') : '0', 10) || 0) + phi;
                var sl = slInput ? parseInt(slInput.value, 10) : 1;
                if (!sl || sl < 1) {
                    sl = 1;
                }
                if (don) {
                    don.textContent = dinhDang(gia);
                }
                tien.textContent = dinhDang(gia * sl);
                if (slText) {
                    slText.textContent = '(' + sl + ' áo)';
                }
            };
            sel.addEventListener('change', capNhat);
            if (slInput) {
                slInput.addEventListener('input', capNhat);
                slInput.addEventListener('change', capNhat);
            }
            capNhat();
        });
    }

    function batDau() {
        veTatCaDanhSach();
        khoiTaoMua();
        var f = document.getElementById('tkmForm');
        if (f) {
            khoiTaoTrinhThietKe(f);
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', batDau);
    } else {
        batDau();
    }

    return {svg: svg, chuanHoaMau: chuanHoaMau};
})();
