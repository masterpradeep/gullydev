# GullyDev

Static GitHub Pages mockup for [gullydev.com](https://gullydev.com/).

## Publish

1. Push this repository to GitHub.
2. In repository settings, enable GitHub Pages from the root of the default branch.
3. Keep `CNAME` set to `gullydev.com`.
4. Point the domain DNS to GitHub Pages.

## Our Innings links

The Our Innings app shares links like `https://gullydev.com/oi/live#<code>`, `/oi/club`, `/oi/t`,
`/oi/pass` and `/oi/f#<share code>` (a club match day). With the app installed, Android App Links and iOS Universal Links open the app.
Without it, the browser shows a page that says what to do, with the store buttons.

- `oi/live.html`, `oi/club.html`, `oi/t.html`, `oi/pass.html`, `oi/f.html`: the fallback pages (files, so
  `/oi/live` is served without a redirect), styled by `../styles.css` and `oi/oi.css`. No scripts,
  no forms, no outside requests, a strict CSP, `noindex` and `no-referrer`. A link never carries a
  join code; a live link's code and a match day's share code sit after `#`, so they never reach
  the server (a share code grants nothing: the app shows the day only to members of that club).
- `.well-known/assetlinks.json`: Android Digital Asset Links for `com.umpire.umpire_toss_counter`.
- `.well-known/apple-app-site-association`: iOS Universal Links, `/oi/*` only.
- `.nojekyll`: lets GitHub Pages serve `.well-known/`.
- `scripts/check-oi-pages.sh`: offline check of all of the above (no scripts, forms, `on…=`
  handlers, meta refresh, iframes or outside hosts; a page for every link kind; the iOS app id
  `<Team ID>.com.umpire.umpireTossCounter` with `/oi/*` only; the Android package
  `com.umpire.umpire_toss_counter`). Run it before pushing. `--release` also fails while any
  `PLACEHOLDER` is left: run that before the merge that deploys.
- `scripts/test-check-oi-pages.sh`: puts each bad pattern into a temporary copy of the site and
  checks that the check script fails on it.

Before verification can work, the owner must replace the placeholders:

- `PLAY_APP_SIGNING_SHA256_PLACEHOLDER`: Play Console › App integrity › App signing key
  certificate, SHA-256 fingerprint.
- `UPLOAD_KEY_SHA256_PLACEHOLDER`: the upload key certificate SHA-256 (same page).
- `APPLE_TEAM_ID_PLACEHOLDER`: the Apple Developer Team ID (the entry is
  `<Team ID>.com.umpire.umpireTossCounter`, the iOS bundle id, not the Android package).

Cloudflare:

- Serve `/.well-known/apple-app-site-association` with `Content-Type: application/json`
  (a Transform rule that sets the response header; GitHub Pages sends it without a type).
- Keep Bot Fight Mode off, so Apple's and Google's verifiers can fetch `.well-known/`.
- Keep HSTS on (both files must be served over HTTPS with no redirect).

The site must be live with these files before the app release that uses the links ships.

- Images on the link pages must stay light: the logo is `assets/apps/ourinnings/icon-288.webp` (6 KB) and the favicon / home-screen icon / chat preview is `icon-192-light.png` (22 KB). `scripts/check-oi-pages.sh` fails on any image over 50 KB.
