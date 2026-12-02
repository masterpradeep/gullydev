'use strict';

let finished = false;

function complete(values) {
  if (finished) return;
  finished = true;
  const callback = new URL('./complete', location.href);
  callback.hash = new URLSearchParams(values).toString();
  // QuiDit handles this navigation locally. The token remains in the fragment.
  location.replace(callback.href);
}

const loadTimeout = setTimeout(() => complete({ status: 'error' }), 20000);

window.renderQuiDitTurnstile = () => {
  clearTimeout(loadTimeout);
  const sitekey = new URL(location.href).searchParams.get('sitekey');
  if (!sitekey || !/^[A-Za-z0-9_-]{8,128}$/.test(sitekey)) {
    complete({ status: 'error' });
    return;
  }

  document.getElementById('status').textContent = 'Checking your connection…';
  try {
    window.turnstile.render('#challenge', {
      sitekey,
      size: matchMedia('(max-width: 320px)').matches ? 'compact' : 'flexible',
      action: 'quidit_auth',
      callback: (token) => complete({ token }),
      'error-callback': () => complete({ status: 'error' }),
      'expired-callback': () => complete({ status: 'error' }),
      'timeout-callback': () => complete({ status: 'error' }),
      'unsupported-callback': () => complete({ status: 'error' }),
      retry: 'never',
    });
  } catch {
    complete({ status: 'error' });
  }
};
