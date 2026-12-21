// GullyDev site: the phone menu, and the Help search and question links.
(function () {
  var menu = document.querySelector('.g-menu');
  var nav = document.getElementById('g-nav');
  if (menu && nav) {
    var setOpen = function (open) {
      menu.setAttribute('aria-expanded', String(open));
      menu.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
      nav.classList.toggle('is-open', open);
    };
    menu.addEventListener('click', function () {
      setOpen(menu.getAttribute('aria-expanded') !== 'true');
    });
    nav.addEventListener('click', function (e) {
      if (e.target.closest('a')) setOpen(false);
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape') setOpen(false);
    });
    document.addEventListener('click', function (e) {
      if (!e.target.closest('.g-header')) setOpen(false);
    });
  }

  // Help: a link to a question opens it.
  var openFromHash = function () {
    var id = decodeURIComponent(location.hash.slice(1));
    if (!id) return;
    var el = document.getElementById(id);
    if (el && el.tagName === 'DETAILS') {
      el.open = true;
      var s = el.querySelector('summary');
      if (s) s.focus({ preventScroll: true });
    }
  };
  window.addEventListener('hashchange', openFromHash);
  openFromHash();

  // Help: search filters the questions on this page.
  var input = document.getElementById('g-q');
  var list = document.getElementById('g-faq-list');
  if (input && list) {
    var items = Array.prototype.slice.call(list.querySelectorAll('details'));
    var empty = document.getElementById('g-faq-empty');
    input.addEventListener('input', function () {
      var words = input.value.toLowerCase().trim().split(/\s+/).filter(Boolean);
      var shown = 0;
      items.forEach(function (d) {
        var text = d.textContent.toLowerCase();
        var hit = words.every(function (w) { return text.indexOf(w) !== -1; });
        d.hidden = !hit;
        if (hit) shown++;
        d.open = hit && words.length > 0 && shown <= 3;
      });
      if (empty) empty.hidden = shown !== 0;
    });
    var form = input.closest('form');
    if (form) form.addEventListener('submit', function (e) {
      e.preventDefault();
      list.scrollIntoView({ behavior: 'smooth', block: 'start' });
    });
  }
})();
