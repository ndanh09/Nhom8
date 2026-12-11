/* Xem trước áo 3D (Three.js) - Bùi Duy Khánh.
   Tự đủ: tự nạp CSS + Three.js + tự dựng khung 3D, nên trang nào chỉ cần 1 thẻ <script src=".../js/lodi-xem3d.js">.
   Mở bằng:  nút có class "js-3d" + data-name/data-so/data-font/data-mau/data-kieu/data-clb/data-mua/data-title
             nút có class "js-3d-form" nằm trong form chọn kiểu in của giỏ hàng (đọc kiểu/tên/số đang chọn)
             hoặc code:  Lodi3D.open({name, so, font, mau, clb, mua, title, kieu, kieus:[{ten,mau,font}]}) */
(function () {
  if (window.Lodi3D) return;
  var SELF = document.currentScript, BASE = SELF && SELF.src ? SELF.src.replace(/js\/lodi-xem3d\.js.*$/, '') : '';
  var CDN = 'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js';
  var COLORS = [['#c8102e','Đỏ'],['#0b3d91','Xanh'],['#f5f5f5','Trắng'],['#111111','Đen'],['#f2c500','Vàng']];
  // khóa font trùng với class fb-* trong lodi-inan.css (classic / block / modern / serif)
  var FONTS = {
    classic: { w: '700', f: 'Arial, "Segoe UI", sans-serif', ls: 2 },
    block:   { w: '900', f: 'Impact, "Arial Black", sans-serif', ls: 1 },
    modern:  { w: '500', f: 'Arial, "Segoe UI", sans-serif', ls: 3 },
    serif:   { w: '700', f: '"Playfair Display", Georgia, "Times New Roman", serif', ls: 2 }
  };
  var SW = 7.4, SH = 6.8, D = 0.5, BEVEL = 0.04, CW = 740, CH = 680;
  var cur = { title: '', clb: '', name: '', so: '', mua: '', font: 'block', text: null, shirt: COLORS[0][0], pants: '#111111', socks: '#FFFFFF', design: null, logoImg: null };
  var modal, stage, renderer, scene, camera, group, shirtGroup, bodyMat, frontMat, backMat, pantsMat, socksMat;
  var rot = { x: 0, y: 0 }, tgt = { x: 0, y: 0 }, dist = 12, tgtDist = 12, auto = false, running = false;
  var puff = 1;
  var $ = function (id) { return document.getElementById(id); };

  if (!document.getElementById('lodi3dCss')) {
    var lk = document.createElement('link'); lk.id = 'lodi3dCss'; lk.rel = 'stylesheet'; lk.href = BASE + 'css/lodi-xem3d.css';
    document.head.appendChild(lk);
  }
  function px(wx) { return (wx + SW / 2) / SW * CW; }
  function py(wy) { return (SH / 2 - wy) / SH * CH; }
  function isLight(hex) {
    var n = parseInt(hex.slice(1), 16), r = n >> 16, g = (n >> 8) & 255, b = n & 255;
    return (0.299 * r + 0.587 * g + 0.114 * b) > 150;
  }
  function setFont(ctx, size) {
    var F = FONTS[cur.font] || FONTS.block;
    ctx.font = F.w + ' ' + size + 'px ' + F.f;
    if ('letterSpacing' in ctx) ctx.letterSpacing = F.ls + 'px';
  }
  function fitText(ctx, txt, size, maxW) {
    do { setFont(ctx, size); size -= 2; } while (ctx.measureText(txt).width > maxW && size > 12);
  }
  // ======== ÁO THEO MÀU THIẾT KẾ (khách tự chọn màu từng bộ phận ở trang /thietkemauao) ========
  // design = {than, tay, co, botay, vien, hoatiet, kieu(none|socdoc|socngang|chambi|cheo|caro), logo(url), vitri, cologo, ten}
  var KIEU_HT = { socdoc: 1, socngang: 1, chambi: 1, cheo: 1, caro: 1 };
  function hexOk(h, def) { return /^#[0-9a-f]{6}$/i.test(h || '') ? h : def; }
  function normDesign(d) {
    return { than: hexOk(d.than, '#C8102E'), tay: hexOk(d.tay, '#C8102E'), co: hexOk(d.co, '#FFFFFF'), botay: hexOk(d.botay, '#FFFFFF'),
             vien: hexOk(d.vien, '#0D0D0E'), hoatiet: hexOk(d.hoatiet, '#FFFFFF'), kieu: KIEU_HT[d.kieu] ? d.kieu : 'none',
             logo: d.logo || '', vitri: d.vitri || 'nguc-trai', cologo: d.cologo || 'M', ten: d.ten || '',
             playerName: d.playerName || '', playerNumber: d.playerNumber || '', sponsor: d.sponsor || '' };
  }
  function poly(ctx, pts) {
    ctx.beginPath();
    pts.forEach(function (p, i) { if (i) ctx.lineTo(px(p[0]), py(p[1])); else ctx.moveTo(px(p[0]), py(p[1])); });
    ctx.closePath();
  }
  function mirror(pts) { return pts.map(function (p) { return [-p[0], p[1]]; }); }
  var P_SLEEVE = [[2.3, 3.1], [3.7, 1.7], [3.0, 1.0], [2.0, 1.8]];
  var P_CUFF = [[3.7, 1.7], [3.0, 1.0], [2.788, 1.212], [3.488, 1.912]];
  function paintPattern(ctx, kieu, mau) {
    var ox = px(-2.0), oy = py(3.4), x, y, i, j;
    ctx.save(); ctx.fillStyle = mau;
    if (kieu === 'socdoc') {
      for (x = ox % 62 - 62; x < CW; x += 62) ctx.fillRect(x, 0, 29, CH);
    } else if (kieu === 'socngang') {
      for (y = oy % 62 - 62; y < CH; y += 62) ctx.fillRect(0, y, CW, 29);
    } else if (kieu === 'chambi') {
      for (x = ox % 57 - 57; x < CW + 57; x += 57) for (y = oy % 57 - 57; y < CH + 57; y += 57) {
        ctx.beginPath(); ctx.arc(x + 28, y + 28, 11, 0, Math.PI * 2); ctx.fill();
      }
    } else if (kieu === 'cheo') {
      ctx.translate(CW / 2, CH / 2); ctx.rotate(Math.PI / 4);
      for (x = -900; x < 900; x += 52) ctx.fillRect(x, -900, 24, 1800);
    } else if (kieu === 'caro') {
      for (i = 0, x = ox % 71 - 71; x < CW + 71; x += 71, i++) for (j = 0, y = oy % 71 - 71; y < CH + 71; y += 71, j++) {
        ctx.fillRect(x, y, 35.5, 35.5); ctx.fillRect(x + 35.5, y + 35.5, 35.5, 35.5);
      }
    }
    ctx.restore();
  }
  function paintLogo(ctx) {
    var d = cur.design, im = cur.logoImg;
    if (!d || !d.logo || !im || !im.complete || !im.naturalWidth) return;
    var CO = { S: 26, M: 38, L: 54 };
    var VT = { 'nguc-trai': [0.76, 2.6, 60], 'nguc-phai': [-0.76, 2.6, 60], 'giua-nguc': [0, 1.76, 90], 'tay-trai': [3.0, 1.9, 36] };
    var vt = VT[d.vitri] || VT['nguc-trai'], base = CO[d.cologo] || CO.M;
    var kt = d.vitri === 'giua-nguc' ? Math.min(Math.round(base * 1.5), vt[2]) : Math.min(base, vt[2]);
    var size = kt / 42;                                   // 42 đơn vị SVG = 1 đơn vị 3D (thân áo rộng 4 đơn vị)
    if (d.vitri === 'tay-trai') size = Math.min(size, 0.55);
    var w = size * 100, k = w / Math.max(im.naturalWidth, im.naturalHeight), dw = im.naturalWidth * k, dh = im.naturalHeight * k;
    ctx.drawImage(im, px(vt[0]) - dw / 2, py(vt[1]) - dh / 2, dw, dh);
  }
  function drawDesign(side) {
    var d = cur.design, c = document.createElement('canvas'); c.width = CW; c.height = CH;
    var ctx = c.getContext('2d');
    var maxW = px(1.75) - px(-1.75);
    // thân + tay (tay = vùng 2 bên của hình áo)
    ctx.fillStyle = d.than; ctx.fillRect(0, 0, CW, CH);
    ctx.fillStyle = d.tay; poly(ctx, P_SLEEVE); ctx.fill(); poly(ctx, mirror(P_SLEEVE)); ctx.fill();
    // họa tiết phủ lên thân + tay
    if (d.kieu !== 'none') paintPattern(ctx, d.kieu, d.hoatiet);
    // bo tay
    ctx.fillStyle = d.botay; poly(ctx, P_CUFF); ctx.fill(); poly(ctx, mirror(P_CUFF)); ctx.fill();
    // viền: gấu áo + đường may vai
    ctx.fillStyle = d.vien; ctx.fillRect(px(-2.0), py(-0.78), px(2.0) - px(-2.0), 40);
    ctx.strokeStyle = d.vien; ctx.lineWidth = 7; ctx.lineCap = 'round';
    ctx.beginPath(); ctx.moveTo(px(2.3), py(3.1)); ctx.lineTo(px(2.0), py(1.8)); ctx.moveTo(px(-2.3), py(3.1)); ctx.lineTo(px(-2.0), py(1.8)); ctx.stroke();
    // đường may tay (nét mờ cho dễ nhìn)
    ctx.strokeStyle = 'rgba(0,0,0,0.22)'; ctx.lineWidth = 3; poly(ctx, P_SLEEVE); ctx.stroke(); poly(ctx, mirror(P_SLEEVE)); ctx.stroke();
    // cổ áo
    var dip = side === 'front' ? 2.7 : 3.2;
    ctx.lineCap = 'round';
    ctx.strokeStyle = 'rgba(0,0,0,0.25)'; ctx.lineWidth = 29;
    ctx.beginPath(); ctx.moveTo(px(-0.9), py(3.4)); ctx.quadraticCurveTo(px(0), py(dip), px(0.9), py(3.4)); ctx.stroke();
    ctx.strokeStyle = d.co; ctx.lineWidth = 24;
    ctx.beginPath(); ctx.moveTo(px(-0.9), py(3.4)); ctx.quadraticCurveTo(px(0), py(dip), px(0.9), py(3.4)); ctx.stroke();
    if (side === 'front') {
      paintLogo(ctx);
      if (d.sponsor) {
        ctx.fillStyle = d.vien;
        ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
        fitText(ctx, d.sponsor.toUpperCase(), 44, maxW);
        ctx.fillText(d.sponsor.toUpperCase(), px(0), py(0.72));
      }
    } else {
      ctx.fillStyle = d.vien;
      ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
      if (d.playerName) {
        fitText(ctx, d.playerName.toUpperCase(), 42, maxW);
        ctx.fillText(d.playerName.toUpperCase(), px(0), py(1.95));
      }
      if (d.playerNumber) {
        fitText(ctx, String(d.playerNumber), 150, maxW);
        ctx.fillText(String(d.playerNumber), px(0), py(-0.15));
      }
    }
    var tex = new THREE.CanvasTexture(c);
    if (renderer) tex.anisotropy = renderer.capabilities.getMaxAnisotropy();
    return tex;
  }
  function fillDesignInfo() {
    var w = $('v3dDesignWrap'); if (!w) return;
    if (!cur.design) { w.style.display = 'none'; return; }
    var d = cur.design, L = [['Thân', d.than], ['Tay', d.tay], ['Cổ', d.co], ['Bo tay', d.botay], ['Viền', d.vien]];
    if (d.kieu !== 'none') L.push(['Họa tiết', d.hoatiet]);
    var box = $('v3dDesignChips'); box.innerHTML = '';
    L.forEach(function (x) {
      var s = document.createElement('span'), i = document.createElement('i');
      s.className = 'v3d-chip'; i.style.background = x[1]; s.appendChild(i);
      s.appendChild(document.createTextNode(x[0] + ' ' + x[1].toUpperCase())); box.appendChild(s);
    });
    w.style.display = '';
  }
  function docThietKe(el) {
    var g = function (n) { return el.getAttribute('data-' + n) || ''; };
    return { than: g('than'), tay: g('tay'), co: g('co'), botay: g('botay'), vien: g('vien'), hoatiet: g('hoatiet'),
             kieu: g('kieu'), logo: g('logo'), vitri: g('vitri'), cologo: g('cologo') };
  }
  function timAo(b) {                                     // tìm phần tử data-ao gần nút nhất (cùng thẻ / cùng ô / cùng dòng)
    for (var n = b; n && n !== document.body; n = n.parentNode) {
      var a = n.querySelector && n.querySelector('[data-ao]'); if (a) return a;
    }
    return null;
  }
  function drawShirt(side) {
    if (cur.design) return drawDesign(side);
    var c = document.createElement('canvas'); c.width = CW; c.height = CH;
    var ctx = c.getContext('2d'), fg = cur.text || (isLight(cur.shirt) ? '#111111' : '#ffffff');
    ctx.fillStyle = cur.shirt; ctx.fillRect(0, 0, CW, CH);
    ctx.fillStyle = 'rgba(0,0,0,0.06)';
    for (var i = 0; i < CW; i += 56) ctx.fillRect(i, 0, 28, CH);
    ctx.strokeStyle = isLight(cur.shirt) ? '#222' : '#e4c56c'; ctx.lineWidth = 24; ctx.lineCap = 'round';
    ctx.beginPath(); ctx.moveTo(px(-0.9), py(3.4));
    ctx.quadraticCurveTo(px(0), py(side === 'front' ? 2.7 : 3.2), px(0.9), py(3.4)); ctx.stroke();
    ctx.fillStyle = fg; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
    var maxW = px(1.75) - px(-1.75);
    if (side === 'front') {
      var t = (cur.clb || '').toUpperCase();
      if (t) { fitText(ctx, t, 64, maxW); ctx.fillText(t, px(0), py(1.1)); }
      if (cur.mua) { if ('letterSpacing' in ctx) ctx.letterSpacing = '0px'; ctx.font = '600 26px Arial, sans-serif'; ctx.fillText(cur.mua, px(0), py(0.3)); }
    } else {
      var n = (cur.name || '').toUpperCase(), no = String(cur.so || '');
      if (n) { fitText(ctx, n, 76, maxW); ctx.fillText(n, px(0), py(no ? 1.9 : 0.2)); }
      if (no) { fitText(ctx, no, 360, maxW); ctx.fillText(no, px(0), py(n ? -0.4 : 0.2)); }
    }
    var tex = new THREE.CanvasTexture(c);
    if (renderer) tex.anisotropy = renderer.capabilities.getMaxAnisotropy();
    return tex;
  }
  function applyTextures() {
    if (!group) return;
    [frontMat, backMat].forEach(function (m) { if (m.map) m.map.dispose(); });
    frontMat.map = drawShirt('front'); backMat.map = drawShirt('back');
    frontMat.needsUpdate = backMat.needsUpdate = true;
    bodyMat.color.set(cur.design ? cur.design.than : cur.shirt);
  }
  function buildDom() {
    if (modal) return;
    modal = document.createElement('div'); modal.className = 'v3d-modal'; modal.id = 'v3dModal';
    modal.setAttribute('role', 'dialog'); modal.setAttribute('aria-modal', 'true'); modal.setAttribute('aria-label', 'Xem trước áo 3D');
    modal.innerHTML =
      '<div class="v3d-box"><div class="v3d-stage" id="v3dStage"><div class="v3d-hint">Kéo chuột để xoay · Cuộn chuột / chụm 2 ngón để phóng to, thu nhỏ</div></div>' +
      '<aside class="v3d-side"><button type="button" class="v3d-close" id="v3dClose" aria-label="Đóng">&times;</button>' +
      '<h3 id="v3dTitle"></h3><p id="v3dSub"></p>' +
      '<div class="v3d-label">Góc nhìn</div><div class="v3d-row" id="v3dViews">' +
      '<button type="button" data-view="front">Trước</button><button type="button" data-view="back">Sau</button>' +
      '<button type="button" data-view="left">Trái</button><button type="button" data-view="right">Phải</button>' +
      '<button type="button" data-view="tilt">Nghiêng</button></div>' +
      '<div class="v3d-label">Phóng to / thu nhỏ</div><div class="v3d-row"><button type="button" id="v3dZoomOut">&minus;</button>' +
      '<button type="button" id="v3dZoomIn">+</button><button type="button" id="v3dReset">Đặt lại</button></div>' +
      '<div class="v3d-puff"><label for="v3dPuff" class="v3d-label">Độ phồng áo</label>' +
      '<input type="range" id="v3dPuff" min="10" max="130" value="100">' +
      '<div class="v3d-range-labels"><span>Mỏng</span><output id="v3dPuffValue">100%</output><span>Phồng căng</span></div></div>' +
      '<label class="v3d-check"><input type="checkbox" id="v3dAuto"> Tự động xoay</label>' +
      '<div id="v3dKieuWrap"><div class="v3d-label">Kiểu in (phông chữ &amp; màu)</div><div class="v3d-row" id="v3dKieu"></div></div>' +
      '<div class="v3d-label" id="v3dColorsLabel">Màu áo</div><div class="v3d-row" id="v3dColors"></div>' +
      '<div id="v3dDesignWrap" style="display:none"><div class="v3d-label">Màu theo thiết kế của bạn</div><div class="v3d-chips" id="v3dDesignChips"></div></div>' +
      '<label class="v3d-color-pick">Màu quần <input type="color" id="v3dPantsColor" value="#111111"></label>' +
      '<label class="v3d-color-pick">Màu tất <input type="color" id="v3dSocksColor" value="#FFFFFF"></label></aside></div>';
    document.body.appendChild(modal);
    stage = $('v3dStage');
    $('v3dClose').onclick = close;
    modal.addEventListener('click', function (e) { if (e.target === modal) close(); });
    $('v3dViews').addEventListener('click', function (e) { var v = e.target.getAttribute('data-view'); if (v) setView(v); });
    $('v3dZoomIn').onclick = function () { zoom(0.8); };
    $('v3dZoomOut').onclick = function () { zoom(1.25); };
    $('v3dReset').onclick = function () {
      setView('front');
      tgtDist = 12;
      puff = 1;
      $('v3dPuff').value = '100';
      $('v3dPuffValue').textContent = '100%';
      applyPuff();
    };
    $('v3dPuff').oninput = function () {
      puff = Number(this.value) / 100;
      $('v3dPuffValue').textContent = this.value + '%';
      applyPuff();
    };
    $('v3dAuto').onchange = function () { auto = this.checked; };
    $('v3dPantsColor').oninput = function () { cur.pants = this.value; if (pantsMat) pantsMat.color.set(cur.pants); };
    $('v3dSocksColor').oninput = function () { cur.socks = this.value; if (socksMat) socksMat.color.set(cur.socks); };
    // kéo để xoay, cuộn / chụm để zoom
    var ptrs = {}, lastPinch = 0;
    stage.addEventListener('pointerdown', function (e) { stage.setPointerCapture(e.pointerId); ptrs[e.pointerId] = { x: e.clientX, y: e.clientY }; });
    stage.addEventListener('pointerup', function (e) { delete ptrs[e.pointerId]; lastPinch = 0; });
    stage.addEventListener('pointercancel', function (e) { delete ptrs[e.pointerId]; lastPinch = 0; });
    stage.addEventListener('pointermove', function (e) {
      var p = ptrs[e.pointerId]; if (!p) return;
      var ids = Object.keys(ptrs);
      if (ids.length === 1) { tgt.y += (e.clientX - p.x) * 0.01; tgt.x = Math.max(-1.3, Math.min(1.3, tgt.x + (e.clientY - p.y) * 0.01)); }
      p.x = e.clientX; p.y = e.clientY;
      if (ids.length === 2) { var a = ptrs[ids[0]], b = ptrs[ids[1]], dd = Math.hypot(a.x - b.x, a.y - b.y); if (lastPinch) zoom(lastPinch / dd); lastPinch = dd; }
    });
    stage.addEventListener('wheel', function (e) { e.preventDefault(); zoom(1 + e.deltaY * 0.001); }, { passive: false });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') close(); });
    window.addEventListener('resize', resize);
  }
  function build() {
    renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    stage.insertBefore(renderer.domElement, stage.firstChild);
    scene = new THREE.Scene();
    camera = new THREE.PerspectiveCamera(40, 1, 0.1, 100);
    scene.add(new THREE.AmbientLight(0xffffff, 0.75));
    var l1 = new THREE.DirectionalLight(0xffffff, 0.8); l1.position.set(5, 8, 10); scene.add(l1);
    var l2 = new THREE.DirectionalLight(0xffffff, 0.55); l2.position.set(-5, 3, -10); scene.add(l2);
    var sh = new THREE.Shape();                       // hình dáng áo (thân + 2 tay)
    sh.moveTo(-0.9, 3.4); sh.quadraticCurveTo(0, 2.7, 0.9, 3.4);
    [[2.3,3.1],[3.7,1.7],[3.0,1.0],[2.0,1.8],[2.0,-1.0],[-2.0,-1.0],[-2.0,1.8],[-3.0,1.0],[-3.7,1.7],[-2.3,3.1]]
      .forEach(function (p) { sh.lineTo(p[0], p[1]); });
    sh.lineTo(-0.9, 3.4);
    var bg = new THREE.ExtrudeGeometry(sh, {
      depth: D, bevelEnabled: true, bevelSegments: 3, bevelThickness: BEVEL, bevelSize: BEVEL, curveSegments: 24
    });
    bg.translate(0, 0, -D / 2);
    bodyMat = new THREE.MeshStandardMaterial({ color: cur.shirt, roughness: 0.85 });
    group = new THREE.Group();
    shirtGroup = new THREE.Group();
    shirtGroup.add(new THREE.Mesh(bg, bodyMat));
    group.add(shirtGroup);
    function garment(points, mat) {
      var shape = new THREE.Shape(); shape.moveTo(points[0][0], points[0][1]);
      points.slice(1).forEach(function (p) { shape.lineTo(p[0], p[1]); });
      shape.closePath();
      var geo = new THREE.ExtrudeGeometry(shape, { depth: D * 0.9, bevelEnabled: false });
      geo.translate(0, 0, -D * 0.45);
      group.add(new THREE.Mesh(geo, mat));
    }
    pantsMat = new THREE.MeshStandardMaterial({ color: cur.pants, roughness: 0.85 });
    socksMat = new THREE.MeshStandardMaterial({ color: cur.socks, roughness: 0.85 });
    garment([[-1.8,-0.96],[1.8,-0.96],[1.5,-2.25],[0.32,-2.25],[0,-1.35],[-0.32,-2.25],[-1.5,-2.25]], pantsMat);
    garment([[-1.48,-2.18],[-0.36,-2.18],[-0.48,-3.35],[-1.38,-3.35]], socksMat);
    garment([[0.36,-2.18],[1.48,-2.18],[1.38,-3.35],[0.48,-3.35]], socksMat);
    function overlay(mat) {
      var g = new THREE.ShapeGeometry(sh, 24), pos = g.attributes.position, uv = new Float32Array(pos.count * 2);
      for (var i = 0; i < pos.count; i++) { uv[i * 2] = (pos.getX(i) + SW / 2) / SW; uv[i * 2 + 1] = (pos.getY(i) + SH / 2) / SH; }
      g.setAttribute('uv', new THREE.BufferAttribute(uv, 2));
      return new THREE.Mesh(g, mat);
    }
    frontMat = new THREE.MeshStandardMaterial({ roughness: 0.85, side: THREE.DoubleSide });
    backMat = new THREE.MeshStandardMaterial({ roughness: 0.85, side: THREE.DoubleSide });
    var f = overlay(frontMat); f.position.z = D / 2 + BEVEL + 0.002; shirtGroup.add(f);
    var b = overlay(backMat); b.rotation.y = Math.PI; b.position.z = -(D / 2 + BEVEL + 0.002); shirtGroup.add(b);
    scene.add(group);
    applyPuff();
  }
  function resize() {
    if (!renderer || !modal.classList.contains('open')) return;
    var w = stage.clientWidth, h = stage.clientHeight;
    renderer.setSize(w, h); camera.aspect = w / h; camera.updateProjectionMatrix();
  }
  function loop() {
    if (!running) return;
    if (auto) tgt.y += 0.012;
    rot.x += (tgt.x - rot.x) * 0.15; rot.y += (tgt.y - rot.y) * 0.15; dist += (tgtDist - dist) * 0.15;
    group.rotation.set(rot.x, rot.y, 0); camera.position.set(0, 0, dist); camera.lookAt(0, 0, 0);
    renderer.render(scene, camera);
    requestAnimationFrame(loop);
  }
  function setView(v) {
    var a = { front: [0, 0], back: [0, Math.PI], left: [0, -Math.PI / 2], right: [0, Math.PI / 2], tilt: [0.5, 0.6] }[v];
    if (!a) return;
    $('v3dAuto').checked = auto = false;
    tgt.x = a[0]; tgt.y = a[1] + Math.PI * 2 * Math.round((tgt.y - a[1]) / (Math.PI * 2));
  }
  function zoom(k) { tgtDist = Math.max(6, Math.min(22, tgtDist * k)); }
  function applyPuff() {
    if (!shirtGroup) return;
    shirtGroup.scale.set(1 - 0.04 * puff, 1 - 0.015 * puff, 1 + 1.1 * puff);
  }
  function mark(box, el) { Array.prototype.forEach.call(box.children, function (x) { x.classList.remove('on'); }); if (el) el.classList.add('on'); }
  function fillPanels(kieus) {
    var dm = !!cur.design;
    var cbox = $('v3dColors'); cbox.innerHTML = '';
    cbox.style.display = $('v3dColorsLabel').style.display = dm ? 'none' : '';
    COLORS.forEach(function (c) {
      var s = document.createElement('button'); s.type = 'button'; s.className = 'sw' + (c[0] === cur.shirt ? ' on' : '');
      s.style.background = c[0]; s.title = c[1];
      s.onclick = function () { cur.shirt = c[0]; applyTextures(); mark(cbox, s); };
      cbox.appendChild(s);
    });
    var kbox = $('v3dKieu'); kbox.innerHTML = '';
    $('v3dKieuWrap').style.display = !dm && kieus && kieus.length ? '' : 'none';
    (kieus || []).forEach(function (k) {
      var b = document.createElement('button'); b.type = 'button'; b.textContent = k.ten || 'Kiểu';
      b.style.borderLeft = '8px solid ' + k.mau;
      if (k.mau === cur.text && k.font === cur.font) b.className = 'on';
      b.onclick = function () { cur.text = k.mau; cur.font = FONTS[k.font] ? k.font : 'block'; applyTextures(); mark(kbox, b); };
      kbox.appendChild(b);
    });
  }
  function loadThree(cb, fail) {
    if (window.THREE) return cb();
    var s = document.createElement('script'); s.src = CDN; s.onload = cb; s.onerror = fail; document.head.appendChild(s);
  }
  function open(d) {
    buildDom();
    cur.design = d.design ? normDesign(d.design) : null;
    cur.logoImg = null;
    puff = 1;
    $('v3dPuff').value = '100';
    $('v3dPuffValue').textContent = '100%';
    applyPuff();
    cur.title = d.title || ''; cur.clb = d.clb || ''; cur.mua = d.mua || '';
    cur.name = d.name || ''; cur.so = d.so || '';
    cur.font = FONTS[d.font] ? d.font : 'block';
    cur.text = /^#[0-9a-f]{6}$/i.test(d.mau || '') ? d.mau : null;
    cur.shirt = d.shirt || (cur.text ? (isLight(cur.text) ? '#111111' : '#f5f5f5') : COLORS[0][0]);
    cur.pants = /^#[0-9a-f]{6}$/i.test(d.pants || '') ? d.pants : '#111111';
    cur.socks = /^#[0-9a-f]{6}$/i.test(d.socks || '') ? d.socks : '#FFFFFF';
    $('v3dPantsColor').value = cur.pants; $('v3dSocksColor').value = cur.socks;
    var sub = [];
    if (cur.design) { sub.push('Màu theo thiết kế của bạn'); if (!cur.title) cur.title = cur.design.ten || 'Thiết kế màu áo'; }
    if (cur.name) sub.push('Tên ' + cur.name);
    if (cur.so) sub.push('số ' + cur.so);
    if (d.kieu) sub.push(d.kieu);
    $('v3dTitle').textContent = cur.title || (cur.clb ? cur.clb + (cur.mua ? ' · ' + cur.mua : '') : 'Áo in theo yêu cầu');
    $('v3dSub').textContent = sub.join(' · ') + (d.demo ? ' (mẫu minh họa)' : '');
    fillPanels(d.kieus); fillDesignInfo();
    if (cur.design && cur.design.logo) {
      var im = new Image(); cur.logoImg = im;
      im.onload = function () { if (cur.logoImg === im && group) applyTextures(); };
      im.src = cur.design.logo;
    }
    modal.classList.add('open'); document.body.style.overflow = 'hidden';
    var err = function () { stage.insertAdjacentHTML('afterbegin', '<p style="color:#fff;padding:24px">Không tải được Three.js (cần Internet) hoặc trình duyệt không hỗ trợ WebGL.</p>'); };
    loadThree(function () {
      try {
        if (!renderer) build();
        resize(); applyTextures();
        pantsMat.color.set(cur.pants); socksMat.color.set(cur.socks);
        rot.x = tgt.x = 0; rot.y = tgt.y = 0; dist = tgtDist = 12;
        if (!running) { running = true; loop(); }
        if (document.fonts && document.fonts.ready) document.fonts.ready.then(applyTextures);
      } catch (e) { err(); }
    }, err);
  }
  function close() { if (!modal) return; modal.classList.remove('open'); document.body.style.overflow = ''; running = false; }

  document.addEventListener('click', function (e) {
    var b = e.target.closest ? e.target.closest('.js-3d, .js-3d-form, .js-3d-mau, .js-3d-mau-form') : null;
    if (!b) return;
    e.preventDefault();
    if (b.classList.contains('js-3d-mau') || b.classList.contains('js-3d-mau-form')) {
      var dz = null;
      if (b.classList.contains('js-3d-mau-form')) dz = window.LodiAoHienTai ? window.LodiAoHienTai() : null;   // màu đang chọn trong trình thiết kế
      else { var ao = b.hasAttribute('data-than') ? b : timAo(b); dz = ao ? docThietKe(ao) : null; }
      if (!dz) return;
      open({ design: dz, title: b.getAttribute('data-title') || dz.ten || '' });
      return;
    }
    if (b.classList.contains('js-3d')) {
      var d = b.dataset; open({ name: d.name, so: d.so, font: d.font, mau: d.mau, shirt: d.shirt, kieu: d.kieu, clb: d.clb, mua: d.mua, title: d.title, demo: d.demo === 'true' });
      return;
    }
    // nút trong form chọn kiểu in của giỏ hàng: lấy kiểu / tên / số đang chọn
    var f = b.closest('form'), kieus = [], chosen = null;
    Array.prototype.forEach.call(f.querySelectorAll('input[name=mathietke]'), function (r) {
      var kn = r.closest('label') && r.closest('label').querySelector('.in-kn');
      var k = { ten: kn ? kn.textContent.trim() : '', mau: r.getAttribute('data-mau'), font: r.getAttribute('data-font') };
      kieus.push(k); if (r.checked) chosen = k;
    });
    chosen = chosen || kieus[0] || {};
    var ten = (f.querySelector('.in-ten') || {}).value || '', so = (f.querySelector('.in-so') || {}).value || '';
    var demo = !ten && !so;
    var tr = f.closest('tr'), row = tr && tr.previousElementSibling;
    open({ name: demo ? 'TÊN ÁO' : ten, so: demo ? '10' : so, font: chosen.font, mau: chosen.mau, kieu: chosen.ten, kieus: kieus,
           title: row && row.getAttribute('data-name') || '', demo: demo });
  });
  window.Lodi3D = { open: open, close: close };
})();
