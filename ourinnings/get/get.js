// gullydev.com/ourinnings/get/: one link for every device.
// Android → Google Play, iPhone and iPad → the App Store; anything else
// (a computer) stays on this page, which shows both store buttons.
// Keep the store URLs in step with config/brand.yaml in the app.
(function () {
  var APP_STORE = 'https://apps.apple.com/gb/app/id6777279623';
  var PLAY_STORE = 'https://play.google.com/store/apps/details?id=com.umpire.umpire_toss_counter';

  var ua = navigator.userAgent || '';
  var isAndroid = /android/i.test(ua);
  // iPadOS 13+ says "Macintosh"; a real Mac has no touch screen.
  var isIOS = /iphone|ipad|ipod/i.test(ua) ||
    (/macintosh/i.test(ua) && (navigator.maxTouchPoints > 0 || 'ontouchend' in document));

  var target = isAndroid ? PLAY_STORE : (isIOS ? APP_STORE : null);
  if (!target) return;

  var status = document.getElementById('get-status');
  if (status) status.textContent = 'Taking you to the ' + (isAndroid ? 'Google Play' : 'App Store') + '…';
  window.location.replace(target);
})();
