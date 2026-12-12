(function () {
  var card = document.querySelector('.vip-pass-card');
  if (!card || !window.matchMedia('(hover: hover) and (pointer: fine)').matches ||
      window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

  var frame = 0;
  card.addEventListener('pointermove', function (event) {
    var bounds = card.getBoundingClientRect();
    var x = (event.clientX - bounds.left) / bounds.width;
    var y = (event.clientY - bounds.top) / bounds.height;
    var rotateY = (x - 0.5) * 10;
    var rotateX = (0.5 - y) * 8;

    cancelAnimationFrame(frame);
    frame = requestAnimationFrame(function () {
      card.style.transform = 'rotateX(' + rotateX.toFixed(2) + 'deg) rotateY(' + rotateY.toFixed(2) + 'deg) translateY(-2px)';
    });
  });

  card.addEventListener('pointerleave', function () {
    cancelAnimationFrame(frame);
    card.style.transform = '';
  });
})();
