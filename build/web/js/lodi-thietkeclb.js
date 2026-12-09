(function () {
    'use strict';

    var templates = document.querySelectorAll('[data-club-template]');
    var bodyColor = document.getElementById('clubBodyColor');
    var sleeveColor = document.getElementById('clubSleeveColor');
    var collarColor = document.getElementById('clubCollarColor');
    var cuffColor = document.getElementById('clubCuffColor');
    var trimColor = document.getElementById('clubTrimColor');
    var printColor = document.getElementById('clubPrintTextColor');
    var playerName = document.getElementById('inputPlayerName');
    var playerNumber = document.getElementById('inputPlayerNumber');
    var clubRequestName = document.getElementById('clubRequestName');
    var currentTemplate = null;

    if (!templates.length || !bodyColor || !playerName || !playerNumber) {
        return;
    }

    function validColor(value, fallback) {
        return /^#[0-9a-f]{6}$/i.test(value || '') ? value : fallback;
    }

    function showColor(id, color) {
        document.getElementById(id).textContent = color.toUpperCase();
    }

    function updatePreview() {
        var body = validColor(bodyColor.value, '#C8102E');
        var sleeve = validColor(sleeveColor.value, body);
        var collar = validColor(collarColor.value, '#FFFFFF');
        var cuff = validColor(cuffColor.value, '#FFFFFF');
        var trim = validColor(trimColor.value, '#0D0D0E');
        var print = validColor(printColor.value, trim);

        showColor('clubBodyHex', body);
        showColor('clubSleeveHex', sleeve);
        showColor('clubCollarHex', collar);
        showColor('clubCuffHex', cuff);
        showColor('clubTrimHex', trim);
        window.LodiStudioPreview.update({
            than: body,
            tay: sleeve,
            co: collar,
            botay: cuff,
            vien: trim,
            hoatiet: print,
            kieu: 'none',
            vitri: 'nguc-trai',
            cologo: 'M',
            ten: clubRequestName && clubRequestName.value.trim()
                ? clubRequestName.value.trim()
                : (currentTemplate ? currentTemplate.getAttribute('data-clb') : '')
        }, {
            playerName: playerName.value,
            playerNumber: playerNumber.value,
            sponsor: clubRequestName ? clubRequestName.value.trim() : '',
            color: print
        });
    }

    function selectTemplate(button) {
        currentTemplate = button;
        var club = button.getAttribute('data-clb') || '';
        var name = button.getAttribute('data-name') || '';
        var number = button.getAttribute('data-so') || '';
        var season = button.getAttribute('data-mua') || '';
        var price = Number(button.getAttribute('data-price'));

        document.getElementById('clubSelectedName').textContent = club || 'Mẫu in câu lạc bộ';
        document.getElementById('clubSelectedSeason').textContent =
            (name ? 'Mẫu in cầu thủ: ' + name : 'Mẫu in theo câu lạc bộ') + (season ? ' · Mùa ' + season : '');
        document.getElementById('clubSelectedPrice').textContent = isFinite(price)
            ? 'Phụ phí mẫu in: +' + Math.round(price).toLocaleString('vi-VN') + 'đ / áo'
            : 'Xem phụ phí mẫu in trong giỏ hàng.';
        playerName.value = name;
        playerNumber.value = number;

        var shirt = validColor(button.getAttribute('data-shirt'), '#C8102E');
        var text = validColor(button.getAttribute('data-mau'), '#FFFFFF');
        bodyColor.value = shirt;
        sleeveColor.value = shirt;
        collarColor.value = '#FFFFFF';
        cuffColor.value = '#FFFFFF';
        trimColor.value = '#0D0D0E';
        printColor.value = text;

        Array.prototype.forEach.call(templates, function (item) {
            var active = item === button;
            item.classList.toggle('active', active);
            item.setAttribute('aria-pressed', active ? 'true' : 'false');
        });
        updatePreview();
    }

    [bodyColor, sleeveColor, collarColor, cuffColor, trimColor, printColor, playerName, playerNumber, clubRequestName]
        .filter(Boolean)
        .forEach(function (input) {
            input.addEventListener('input', updatePreview);
        });

    Array.prototype.forEach.call(templates, function (button) {
        button.addEventListener('click', function () {
            selectTemplate(button);
            document.getElementById('clubStudio').scrollIntoView({behavior: 'smooth', block: 'start'});
        });
    });

    selectTemplate(templates[0]);
})();
