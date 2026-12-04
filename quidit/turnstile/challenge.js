'use strict';

let finished = false;
let errors = 0;

function complete(values) {
  if (finished) return;
  finished = true;
  const callback = new URL('./complete', location.href);
  callback.hash = new URLSearchParams(values).toString();
  // QuiDit handles this navigation locally. The token remains in the fragment.
  location.replace(callback.href);
}

const loadTimeout = setTimeout(() => complete({ status: 'error', code: 'script_timeout' }), 20000);

window.renderQuiDitTurnstile = () => {
  clearTimeout(loadTimeout);
  const sitekey = new URL(location.href).searchParams.get('sitekey');
  if (!sitekey || !/^[A-Za-z0-9_-]{8,128}$/.test(sitekey)) {
    complete({ status: 'error', code: 'bad_sitekey' });
    return;
  }

  document.getElementById('status').textContent = 'Checking your connection…';
  try {
    window.turnstile.render('#challenge', {
      sitekey,
      size: matchMedia('(max-width: 320px)').matches ? 'compact' : 'flexible',
      action: 'quidit_auth',
      callback: (token) => complete({ token }),
      // Configuration errors (1xxxxx: wrong site key or hostname) can't recover,
      // so report them at once. Others (challenge or network hiccups, common in
      // WebViews and simulators) retry up to 3 times before giving up.
      'error-callback': (code) => {
        const value = String(code || 'error');
        errors += 1;
        if (value.startsWith('1') || errors >= 3) {
          complete({ status: 'error', code: value });
        } else {
          document.getElementById('status').textContent = 'Retrying the check…';
        }
        return true;
      },
      'expired-callback': () => complete({ status: 'error', code: 'expired' }),
      'timeout-callback': () => complete({ status: 'error', code: 'timeout' }),
      'unsupported-callback': () => complete({ status: 'error', code: 'unsupported' }),
      retry: 'auto',
      'retry-interval': 1500,
    });
  } catch {
    complete({ status: 'error', code: 'render_failed' });
  }
};
