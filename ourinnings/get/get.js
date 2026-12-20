// gullydev.com/ourinnings/get/: one link for every device.
// Android → Google Play; iPhone, iPad and Mac → the App Store; any other
// computer (Windows, Linux) → Google Play. The buttons stay as a fallback.
// Keep the store URLs in step with config/brand.yaml in the app.
(function () {
  var APP_STORE = 'https://apps.apple.com/gb/app/id6777279623';
  var PLAY_STORE = 'https://play.google.com/store/apps/details?id=com.umpire.umpire_toss_counter';

  var ua = navigator.userAgent || '';
  var isAndroid = /android/i.test(ua);
  // iPadOS 13+ says "Macintosh", so a Mac and an iPad both go to the App Store.
  var isApple = /iphone|ipad|ipod|macintosh|mac os x/i.test(ua);

  var target = isAndroid ? PLAY_STORE : (isApple ? APP_STORE : PLAY_STORE);

  var status = document.getElementById('get-status');
  if (status) status.textContent = 'Taking you to the ' + (target === APP_STORE ? 'App Store' : 'Google Play') + '…';
  window.location.replace(target);
})();
