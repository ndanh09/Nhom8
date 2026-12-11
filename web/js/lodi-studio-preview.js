(function () {
    'use strict';

    var SVG_NS = 'http://www.w3.org/2000/svg';
    var SHIRT_PATH = 'M139,43 C157,36 178,34 200,34 C222,34 243,36 261,43 C282,49 307,66 341,91 C350,98 357,105 362,114 L332,177 C328,184 320,185 313,181 L282,160 C284,207 285,280 284,349 C284,372 281,390 276,401 C252,409 225,412 200,412 C175,412 148,409 124,401 C119,390 116,372 116,349 C115,280 116,207 118,160 L87,181 C80,185 72,184 68,177 L38,114 C43,105 50,98 59,91 C93,66 118,49 139,43 Z';
    var LEFT_SLEEVE = 'M139,43 C118,49 93,66 59,91 C50,98 43,105 38,114 L68,177 C72,184 80,185 87,181 L118,160 Z';
    var RIGHT_SLEEVE = 'M261,43 C282,49 307,66 341,91 C350,98 357,105 362,114 L332,177 C328,184 320,185 313,181 L282,160 Z';
    var stage = document.getElementById('tkmSvg');
    var jersey = document.getElementById('tkmStudioJersey');
    var front = document.getElementById('tkmStudioFront');
    var back = document.getElementById('tkmStudioBack');
    var puffRange = document.getElementById('puffRange');
    var rotX = 4;
    var rotY = 0;
    var drag = null;
    var puff = 0;
    var animationToken = 0;
    var slices = [];
    var HALF_DEPTH = 24;
    var SLICE_COUNT = 26;
    var NOTE_MARKER = '[Thông tin in áo]';

    if (!stage || !jersey || !front || !back || !puffRange) {
        return;
    }

    function esc(value) {
        return String(value == null ? '' : value).replace(/[&<>"']/g, function (char) {
            return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[char];
        });
    }

    function hex(value, fallback) {
        return /^#[0-9a-f]{6}$/i.test(value || '') ? value : fallback;
    }

    function patternDef(kind, id, color) {
        var prefix = '<pattern id="' + id + '" patternUnits="userSpaceOnUse" ';
        if (kind === 'socdoc') {
            return prefix + 'width="28" height="28"><rect width="12" height="28" fill="' + color + '"/></pattern>';
        }
        if (kind === 'socngang') {
            return prefix + 'width="28" height="28"><rect width="28" height="12" fill="' + color + '"/></pattern>';
        }
        if (kind === 'chambi') {
            return prefix + 'width="24" height="24"><circle cx="12" cy="12" r="4.6" fill="' + color + '"/></pattern>';
        }
        if (kind === 'cheo') {
            return prefix + 'width="22" height="22" patternTransform="rotate(45)"><rect width="10" height="22" fill="' + color + '"/></pattern>';
        }
        if (kind === 'caro') {
            return prefix + 'width="30" height="30"><rect width="15" height="15" fill="' + color + '"/><rect x="15" y="15" width="15" height="15" fill="' + color + '"/></pattern>';
        }
        return '';
    }

    function logoMarkup(design) {
        var positions = {
            'nguc-trai': [232, 128, 60],
            'nguc-phai': [168, 128, 60],
            'giua-nguc': [200, 172, 90],
            'tay-trai': [328, 124, 36]
        };
        var sizes = {S: 26, M: 38, L: 54};
        var position = positions[design.vitri] || positions['nguc-trai'];
        var size = Math.min(sizes[design.cologo] || sizes.M, position[2]);
        if (design.vitri === 'giua-nguc') {
            size = Math.min(Math.round((sizes[design.cologo] || sizes.M) * 1.5), position[2]);
        }
        if (design.logo) {
            return '<image href="' + esc(design.logo) + '" x="' + (position[0] - size / 2) + '" y="' + (position[1] - size / 2)
                + '" width="' + size + '" height="' + size + '" preserveAspectRatio="xMidYMid meet"/>';
        }
        return '<g pointer-events="none"><circle cx="' + position[0] + '" cy="' + position[1] + '" r="' + (size / 2)
            + '" fill="rgba(255,255,255,.16)" stroke="' + design.vien + '" stroke-width="2" stroke-dasharray="4 3"/>'
            + '<text x="' + position[0] + '" y="' + (position[1] + 4) + '" text-anchor="middle" font-size="' + Math.max(8, size / 4.2)
            + '" fill="' + design.vien + '" font-family="sans-serif">LODI</text></g>';
    }

    function filterMarkup(id) {
        return '<filter id="' + id + '" x="-12%" y="-12%" width="124%" height="124%" color-interpolation-filters="sRGB">'
            + '<feGaussianBlur in="SourceAlpha" stdDeviation="7" result="edge"/>'
            + '<feGaussianBlur in="SourceAlpha" stdDeviation="30" result="dome"/>'
            + '<feComposite in="edge" in2="dome" operator="arithmetic" k2=".35" k3=".65" result="height"/>'
            + '<feDiffuseLighting in="height" surfaceScale="26" diffuseConstant="1.5" lighting-color="#fff" result="diff">'
            + '<feDistantLight azimuth="225" elevation="42"/></feDiffuseLighting>'
            + '<feSpecularLighting in="height" surfaceScale="26" specularConstant=".5" specularExponent="28" lighting-color="#fff" result="spec">'
            + '<feDistantLight azimuth="225" elevation="42"/></feSpecularLighting>'
            + '<feComposite in="spec" in2="SourceAlpha" operator="in" result="specIn"/>'
            + '<feComposite in="SourceGraphic" in2="diff" operator="arithmetic" k1="1" result="lit"/>'
            + '<feComposite in="lit" in2="specIn" operator="arithmetic" k2="1" k3="1"/></filter>';
    }

    function faceSvg(side, design, text) {
        var id = side === 'front' ? 'front' : 'back';
        var bodyColor = hex(design.than, '#C8102E');
        var sleeveColor = hex(design.tay, bodyColor);
        var collarColor = hex(design.co, '#FFFFFF');
        var cuffColor = hex(design.botay, '#FFFFFF');
        var trimColor = hex(design.vien, '#0D0D0E');
        var printColor = hex(text.color, trimColor);
        var patternColor = hex(design.hoatiet, '#FFFFFF');
        var patternId = id + 'Pattern';
        var clipId = id + 'ShirtClip';
        var gradientId = id + 'FabricShade';
        var filterId = id + 'Puff';
        var pattern = design.kieu && design.kieu !== 'none' ? patternDef(design.kieu, patternId, patternColor) : '';
        var collar = side === 'front'
            ? '<path data-part="co" d="M142,45 L200,96 L258,45 L244,45 L200,82 L156,45 Z" fill="' + collarColor + '"/>'
            : '<path data-part="co" d="M148,45 Q200,64 252,45 L252,55 Q200,74 148,55 Z" fill="' + collarColor + '"/>';
        var print = '';

        if (side === 'front') {
            print = logoMarkup(design)
                + '<text id="frontSponsorText" x="200" y="218" text-anchor="middle" fill="' + printColor
                + '" font-family="Oswald,Arial,sans-serif" font-size="27" font-weight="700" letter-spacing="2">'
                + esc(text.sponsor) + '</text>';
        } else {
            print = '<text id="backNameText" x="200" y="136" text-anchor="middle" fill="' + printColor
                + '" font-family="Oswald,Arial,sans-serif" font-size="25" font-weight="700" letter-spacing="2">'
                + esc(text.playerName).toUpperCase() + '</text>'
                + '<text id="backNumberText" x="200" y="275" text-anchor="middle" fill="' + printColor
                + '" font-family="Oswald,Arial,sans-serif" font-size="132" font-weight="700">'
                + esc(text.playerNumber) + '</text>';
        }

        return '<svg xmlns="' + SVG_NS + '" id="svg' + (side === 'front' ? 'Front' : 'Back') + '" viewBox="0 0 400 440" role="img" aria-label="Mặt '
            + (side === 'front' ? 'trước' : 'sau') + ' áo thiết kế">'
            + '<defs><clipPath id="' + clipId + '"><path d="' + SHIRT_PATH + '"/></clipPath>'
            + '<linearGradient id="' + gradientId + '" x1="0" y1="0" x2="1" y2="0">'
            + '<stop offset="0%" stop-color="#000" stop-opacity=".34"/><stop offset="15%" stop-color="#fff" stop-opacity=".12"/>'
            + '<stop offset="42%" stop-color="#fff" stop-opacity=".22"/><stop offset="58%" stop-color="#fff" stop-opacity=".04"/>'
            + '<stop offset="84%" stop-color="#000" stop-opacity=".12"/><stop offset="100%" stop-color="#000" stop-opacity=".38"/>'
            + '</linearGradient>' + pattern + filterMarkup(filterId) + '</defs>'
            + '<g filter="url(#' + filterId + ')">'
            + '<path d="' + SHIRT_PATH + '" fill="' + bodyColor + '" stroke="rgba(0,0,0,.28)" stroke-width="2" stroke-linejoin="round"/>'
            + '<path data-part="tay" d="' + LEFT_SLEEVE + '" fill="' + sleeveColor + '" stroke="rgba(0,0,0,.24)" stroke-width="1.5"/>'
            + '<path data-part="tay" d="' + RIGHT_SLEEVE + '" fill="' + sleeveColor + '" stroke="rgba(0,0,0,.24)" stroke-width="1.5"/>'
            + (pattern ? '<path d="' + SHIRT_PATH + '" clip-path="url(#' + clipId + ')" fill="url(#' + patternId + ')" opacity=".42" pointer-events="none"/>' : '')
            + '<g clip-path="url(#' + clipId + ')" fill="none" stroke-linecap="round">'
            + '<path d="M139 49 C151 83 158 122 154 169 C149 236 151 318 160 398" stroke="#fff" stroke-width="16" opacity=".10"/>'
            + '<path d="M190 62 C180 135 183 196 192 258 C198 315 195 366 190 408" stroke="#071326" stroke-width="18" opacity=".13"/>'
            + '<path d="M247 53 C232 113 235 176 246 232 C258 299 254 361 241 406" stroke="#fff" stroke-width="12" opacity=".09"/>'
            + '<path d="M47 116 Q74 137 112 153" stroke="#fff" stroke-width="8" opacity=".15"/>'
            + '<path d="M353 116 Q326 137 288 153" stroke="#000" stroke-width="9" opacity=".18"/>'
            + '<path d="M120 156 Q200 174 280 156" stroke="#fff" stroke-width="3" opacity=".12"/>'
            + '<path d="M122 395 Q200 414 278 395" stroke="#000" stroke-width="5" opacity=".22"/>'
            + '</g><path d="' + SHIRT_PATH + '" fill="url(#' + gradientId + ')"/>'
            + '<path d="M142 45 Q200 61 258 45" fill="none" stroke="#fff" stroke-width="2.5" opacity=".28"/>'
            + collar
            + '<polygon data-part="botay" points="45,105 78,168 87,162 54,99" fill="' + cuffColor + '"/>'
            + '<polygon data-part="botay" points="355,105 322,168 313,162 346,99" fill="' + cuffColor + '"/>'
            + '<path data-part="vien" d="M124 401 Q200 420 276 401" fill="none" stroke="' + trimColor + '" stroke-width="6"/>'
            + '<path data-part="vien" d="M139 48 L118 160 M261 48 L282 160" fill="none" stroke="' + trimColor + '" stroke-width="3" opacity=".85"/>'
            + print + '</g></svg>';
    }

    function createSlices() {
        for (var i = 0; i < SLICE_COUNT; i++) {
            var t = -1 + (2 * i + 1) / SLICE_COUNT;
            var shade = (0.10 + 0.55 * Math.pow(1 - Math.abs(t), 1.3)).toFixed(3);
            var element = document.createElement('div');
            element.className = 'jersey-slice';
            element.innerHTML = '<svg viewBox="0 0 400 440" aria-hidden="true">'
                + '<path class="slice-main" d="' + SHIRT_PATH + '"/>'
                + '<path class="slice-sleeve" d="' + LEFT_SLEEVE + '"/>'
                + '<path class="slice-sleeve" d="' + RIGHT_SLEEVE + '"/>'
                + '<path d="' + SHIRT_PATH + '" fill="#000" opacity="' + shade + '"/></svg>';
            jersey.insertBefore(element, jersey.firstChild);
            slices.push({element: element, t: t});
        }
    }

    function setPuff(value) {
        puff = value;
        var faceScale = 1 - 0.05 * puff;
        var depth = HALF_DEPTH * puff;
        front.style.transform = 'translateZ(' + depth + 'px) scale(' + faceScale + ')';
        back.style.transform = 'rotateY(180deg) translateZ(' + depth + 'px) scale(' + faceScale + ')';
        slices.forEach(function (slice) {
            slice.element.style.transform = 'translateZ(' + (slice.t * depth) + 'px) scale('
                + (faceScale + 0.05 * puff * Math.sqrt(1 - slice.t * slice.t)) + ')';
        });
    }

    function inflate(target, duration) {
        var token = ++animationToken;
        var start = puff;
        var startTime = performance.now();
        function tick(now) {
            if (token !== animationToken) {
                return;
            }
            var progress = Math.min(1, (now - startTime) / duration);
            var backEase = progress - 1;
            var eased = 1 + 2.70158 * backEase * backEase * backEase + 1.70158 * backEase * backEase;
            setPuff(start + (target - start) * eased);
            if (progress < 1) {
                window.requestAnimationFrame(tick);
            }
        }
        window.requestAnimationFrame(tick);
    }

    function setView(view) {
        rotX = 4;
        rotY = view === 'back' ? 180 : 0;
        jersey.style.transform = 'rotateX(' + rotX + 'deg) rotateY(' + rotY + 'deg)';
    }

    stage.addEventListener('pointerdown', function (event) {
        if (event.button !== 0) {
            return;
        }
        drag = {id: event.pointerId, x: event.clientX, y: event.clientY};
        stage.setPointerCapture(event.pointerId);
    });
    stage.addEventListener('pointermove', function (event) {
        if (!drag || drag.id !== event.pointerId) {
            return;
        }
        rotY += (event.clientX - drag.x) * 0.65;
        rotX = Math.max(-25, Math.min(25, rotX - (event.clientY - drag.y) * 0.4));
        drag.x = event.clientX;
        drag.y = event.clientY;
        jersey.style.transform = 'rotateX(' + rotX + 'deg) rotateY(' + rotY + 'deg)';
    });
    function stopDrag(event) {
        if (drag && drag.id === event.pointerId) {
            drag = null;
        }
    }
    stage.addEventListener('pointerup', stopDrag);
    stage.addEventListener('pointercancel', stopDrag);
    document.addEventListener('click', function (event) {
        var button = event.target.closest ? event.target.closest('[data-studio-view]') : null;
        if (button) {
            setView(button.getAttribute('data-studio-view'));
        }
    });

    function saveSvg(svg) {
        var content = new XMLSerializer().serializeToString(svg);
        var url = URL.createObjectURL(new Blob([content], {type: 'image/svg+xml;charset=utf-8'}));
        var link = document.createElement('a');
        link.href = url;
        link.download = 'thiet-ke-ao-lodi.svg';
        document.body.appendChild(link);
        link.click();
        link.parentNode.removeChild(link);
        window.setTimeout(function () {
            URL.revokeObjectURL(url);
        }, 1000);
    }

    function exportCurrentFace() {
        var angle = ((rotY % 360) + 360) % 360;
        var svg = angle > 90 && angle < 270 ? back.querySelector('svg') : front.querySelector('svg');
        if (!svg) {
            return;
        }
        var image = svg.querySelector('image');
        var source = image && image.getAttribute('href');
        if (!source || /^data:/i.test(source)) {
            saveSvg(svg);
            return;
        }
        var request = new XMLHttpRequest();
        request.open('GET', source, true);
        request.responseType = 'blob';
        request.onload = function () {
            if (request.status !== 0 && (request.status < 200 || request.status >= 300)) {
                window.alert('Không thể tải logo để xuất SVG. Vui lòng thử lại.');
                return;
            }
            var reader = new FileReader();
            reader.onload = function () {
                if (typeof reader.result !== 'string') {
                    window.alert('Không thể chuyển logo sang định dạng SVG.');
                    return;
                }
                var copy = svg.cloneNode(true);
                copy.querySelector('image').setAttribute('href', reader.result);
                saveSvg(copy);
            };
            reader.onerror = function () {
                window.alert('Không thể đọc logo để xuất SVG.');
            };
            reader.readAsDataURL(request.response);
        };
        request.onerror = function () {
            window.alert('Không thể tải logo để xuất SVG. Vui lòng thử lại.');
        };
        request.send();
    }

    function printNoteMarker() {
        return /\n{0,2}\[Thông tin in áo\]\nTên sau lưng: [^\r\n]*\nSố áo: [^\r\n]*\nChữ trước ngực: [^\r\n]*$/;
    }

    function restorePrintDetails() {
        var note = document.getElementById('tkmGhiChu');
        if (!note) {
            return;
        }
        var match = note.value.match(printNoteMarker());
        if (!match) {
            return;
        }
        var lines = match[0].replace(/^\n{0,2}\[Thông tin in áo\]\n/, '').split(/\r?\n/);
        if (lines.length !== 3) {
            return;
        }
        document.getElementById('inputPlayerName').value = lines[0].replace(/^Tên sau lưng: /, '');
        document.getElementById('inputPlayerNumber').value = lines[1].replace(/^Số áo: /, '');
        document.getElementById('inputSponsor').value = lines[2].replace(/^Chữ trước ngực: /, '');
        note.value = note.value.slice(0, note.value.length - match[0].length);
    }

    function savePrintDetails() {
        var note = document.getElementById('tkmGhiChu');
        if (!note) {
            return true;
        }
        var existing = note.value.match(printNoteMarker());
        if (existing) {
            note.value = note.value.slice(0, note.value.length - existing[0].length);
        }
        var name = document.getElementById('inputPlayerName').value.trim();
        var number = document.getElementById('inputPlayerNumber').value.trim();
        var sponsor = document.getElementById('inputSponsor').value.trim();
        if (!name && !number && !sponsor) {
            return note.value.length <= 255;
        }
        var base = note.value.replace(/\s+$/, '');
        var detail = '[Thông tin in áo]\nTên sau lưng: ' + name + '\nSố áo: ' + number + '\nChữ trước ngực: ' + sponsor;
        var combined = base ? base + '\n\n' + detail : detail;
        if (combined.length > 255) {
            return false;
        }
        note.value = combined;
        return true;
    }

    function update(design, text) {
        design = design || {};
        text = text || {};
        design.than = hex(design.than, '#C8102E');
        design.tay = hex(design.tay, design.than);
        design.co = hex(design.co, '#FFFFFF');
        design.botay = hex(design.botay, '#FFFFFF');
        design.vien = hex(design.vien, '#0D0D0E');
        design.hoatiet = hex(design.hoatiet, '#FFFFFF');
        front.innerHTML = faceSvg('front', design, text);
        back.innerHTML = faceSvg('back', design, text);
        slices.forEach(function (slice) {
            var main = slice.element.querySelector('.slice-main');
            if (main) {
                main.setAttribute('fill', design.than);
            }
            slice.element.querySelectorAll('.slice-sleeve').forEach(function (sleeve) {
                sleeve.setAttribute('fill', design.tay);
            });
        });
    }

    var exportButton = document.getElementById('btnStudioExport');
    if (exportButton) {
        exportButton.addEventListener('click', exportCurrentFace);
    }
    if (puffRange) {
        puffRange.addEventListener('input', function () {
            animationToken++;
            setPuff(parseInt(puffRange.value, 10) / 100);
        });
    }

    createSlices();
    restorePrintDetails();
    setPuff(0.04);
    inflate(parseInt(puffRange.value, 10) / 100, 900);

    window.LodiStudioPreview = {
        update: update,
        savePrintDetails: savePrintDetails
    };
})();
