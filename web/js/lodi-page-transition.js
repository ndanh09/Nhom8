(function () {
  'use strict';

  var root = document.getElementById('lodi-template-root');
  if (!root) return;

  if ('scrollRestoration' in window.history) {
    window.history.scrollRestoration = 'manual';
  }

  function scrollToTop() {
    window.scrollTo(0, 0);
    document.documentElement.scrollTop = 0;
    if (document.body) document.body.scrollTop = 0;
  }

  function forceTopAfterNavigation() {
    scrollToTop();
    requestAnimationFrame(scrollToTop);
    setTimeout(scrollToTop, 80);
    setTimeout(scrollToTop, 250);
  }

  // Native navigation is preserved; only the destination scroll position is reset.
  document.addEventListener('click', function (event) {
    if (event.defaultPrevented || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    var link = event.target.closest('a[href]');
    if (event.target.closest('#searchResult, .lodi-template-search')) {
      if (link && link.closest('#searchResult')) {
        try {
          var searchDestination = new URL(link.href, window.location.href);
          if (searchDestination.origin === window.location.origin &&
              !(searchDestination.pathname === window.location.pathname && searchDestination.search === window.location.search && searchDestination.hash)) {
            sessionStorage.setItem('lodi-scroll-to-top', '1');
          }
        } catch (_) {}
      }
      return;
    }
    if (!link || link.target || link.hasAttribute('download')) return;
    try {
      var destination = new URL(link.href, window.location.href);
      if (destination.origin !== window.location.origin) return;
      if (destination.pathname === window.location.pathname && destination.search === window.location.search && destination.hash) return;
      sessionStorage.setItem('lodi-scroll-to-top', '1');
    } catch (_) {}
  }, true);

  function applyRequestedScroll() {
    var shouldScroll = false;
    try {
      shouldScroll = sessionStorage.getItem('lodi-scroll-to-top') === '1';
      if (shouldScroll) sessionStorage.removeItem('lodi-scroll-to-top');
    } catch (_) {}
    if (shouldScroll || !window.performance || !performance.getEntriesByType ||
        (performance.getEntriesByType('navigation')[0] || {}).type === 'reload') {
      forceTopAfterNavigation();
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', applyRequestedScroll, { once: true });
  } else {
    applyRequestedScroll();
  }
  window.addEventListener('pageshow', applyRequestedScroll);
})();
