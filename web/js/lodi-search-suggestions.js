(function () {
  'use strict';

  var input = document.getElementById('searchInput');
  var result = document.getElementById('searchResult');
  var source = document.getElementById('allProductsData');
  if (!input || !result || !source) return;

  var context = source.getAttribute('data-context') || '';
  var accessoryPage = /\/phukienservlet(?:\/|$)/.test(window.location.pathname);
  var featuredLoadAttempted = false;
  var featuredLoadPromise = null;
  var products = Array.prototype.slice.call(source.querySelectorAll('.sp-item')).map(function (node) {
    return {
      kind: node.getAttribute('data-kind') || 'catalog',
      name: node.getAttribute('data-name') || '',
      code: node.getAttribute('data-code') || '',
      image: node.getAttribute('data-image') || '',
      price: Number(node.getAttribute('data-price')) || 0,
      oldPrice: Number(node.getAttribute('data-old-price')) || 0,
      discount: Number(node.getAttribute('data-discount')) || 0,
      flash: node.getAttribute('data-flash') === 'true'
    };
  }).filter(function (product) { return product.name && product.code; });

  function normalize(value) {
    return String(value || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
  }

  function formatPrice(value) {
    return new Intl.NumberFormat('vi-VN').format(value) + 'đ';
  }

  function heading(label) {
    var node = document.createElement('div');
    node.className = 'search-suggestion-heading';
    node.textContent = label;
    result.appendChild(node);
  }

  function divider(label) {
    var node = document.createElement('div');
    node.className = 'search-suggestion-divider';
    var line = document.createElement('span');
    node.appendChild(line);
    node.appendChild(document.createTextNode(label));
    var secondLine = document.createElement('span');
    node.appendChild(secondLine);
    result.appendChild(node);
  }

  function renderProduct(product) {
    var item = document.createElement('a');
    item.className = 'search-item search-product';
    var detailPath = accessoryPage && product.kind === 'catalog' ? '/chitietphukien' : '/chitietsanpham';
    item.href = context + detailPath + '?ma=' + encodeURIComponent(product.code);

    var image = document.createElement('img');
    image.className = 'search-product-image';
    image.alt = '';
    image.src = context + '/image/' + (product.image || 'default-prod.png');
    image.onerror = function () { this.onerror = null; this.src = context + '/image/default-prod.png'; };
    item.appendChild(image);

    var details = document.createElement('span');
    details.className = 'search-product-details';
    var name = document.createElement('span');
    name.className = 'search-product-name';
    name.textContent = product.name;
    details.appendChild(name);

    var price = document.createElement('span');
    price.className = 'search-product-price';
    price.appendChild(document.createTextNode(formatPrice(product.price)));
    if ((product.flash || product.discount > 0) && product.oldPrice > product.price) {
      var oldPrice = document.createElement('s');
      oldPrice.className = 'old-price';
      oldPrice.textContent = formatPrice(product.oldPrice);
      price.appendChild(oldPrice);
      var discount = document.createElement('span');
      discount.className = 'flash-pill';
      discount.textContent = '-' + (product.discount || Math.round((1 - product.price / product.oldPrice) * 100)) + '%';
      price.appendChild(discount);
    }
    details.appendChild(price);
    item.appendChild(details);
    result.appendChild(item);
  }

  function render() {
    var keyword = normalize(input.value.trim());
    var isFocused = document.activeElement === input;
    result.replaceChildren();
    if (!keyword && !isFocused) {
      result.style.display = 'none';
      return;
    }

    var matches = products.filter(function (product) { return !keyword || normalize(product.name).includes(keyword); });
    var flash = matches.filter(function (product) { return product.kind === 'flash'; });
    var favorites = matches.filter(function (product) { return product.kind === 'favorite'; });
    var catalog = matches.filter(function (product) { return product.kind === 'catalog'; });

    if (flash.length) {
      heading('FLASH SALE');
      flash.slice(0, 4).forEach(renderProduct);
    }
    if (favorites.length) {
      if (flash.length) divider('TOP YÊU THÍCH');
      else heading('TOP YÊU THÍCH');
      favorites.slice(0, 4).forEach(renderProduct);
    }
    if (keyword && !flash.length && !favorites.length && catalog.length) {
      heading('SẢN PHẨM');
      catalog.slice(0, 6).forEach(renderProduct);
    }
    if (keyword && !flash.length && !favorites.length && !catalog.length) {
      var empty = document.createElement('div');
      empty.className = 'search-item is-empty';
      empty.textContent = 'Không tìm thấy sản phẩm';
      result.appendChild(empty);
    }
    result.style.display = 'block';

    if (!featuredLoadAttempted && !products.some(function (product) { return product.kind === 'flash' || product.kind === 'favorite'; })) {
      featuredLoadAttempted = true;
      featuredLoadPromise = fetch(context + '/view/trangchu.jsp', { credentials: 'same-origin' })
        .then(function (response) { return response.ok ? response.text() : ''; })
        .then(function (html) {
          if (!html) return;
          var page = new DOMParser().parseFromString(html, 'text/html');
          page.querySelectorAll('#allProductsData .sp-item[data-kind="flash"], #allProductsData .sp-item[data-kind="favorite"]').forEach(function (node) {
            var kind = node.getAttribute('data-kind');
            var code = node.getAttribute('data-code') || '';
            if (!code || products.some(function (product) { return product.kind === kind && product.code === code; })) return;
            products.push({
              kind: kind,
              name: node.getAttribute('data-name') || '',
              code: code,
              image: node.getAttribute('data-image') || '',
              price: Number(node.getAttribute('data-price')) || 0,
              oldPrice: Number(node.getAttribute('data-old-price')) || 0,
              discount: Number(node.getAttribute('data-discount')) || 0,
              flash: node.getAttribute('data-flash') === 'true'
            });
          });
          if ((input.value.trim() || document.activeElement === input) && featuredLoadPromise) render();
        })
        .catch(function () {});
    }
  }

  function onSearchEvent(event) {
    if (event.target !== input) return;
    // The shared results replace legacy per-page handlers that overwrite this panel.
    event.stopImmediatePropagation();
    render();
  }

  document.addEventListener('input', onSearchEvent, true);
  document.addEventListener('keyup', onSearchEvent, true);
  input.addEventListener('focus', function () {
    var account = document.getElementById('lodiAvt');
    var accountBtn = document.getElementById('lodiAvtBtn');
    if (account) { account.classList.remove('open'); }
    if (accountBtn) { accountBtn.setAttribute('aria-expanded', 'false'); }
    var bell = document.getElementById('lodiBell');
    var bellBtn = document.getElementById('lodiBellBtn');
    if (bell) { bell.classList.remove('open'); }
    if (bellBtn) { bellBtn.setAttribute('aria-expanded', 'false'); }
    render();
  });
})();
