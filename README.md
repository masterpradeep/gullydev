# GullyDev

Static GitHub Pages site for [gullydev.com](https://gullydev.com/).

## Publish

1. Push this repository to GitHub.
2. In repository settings, enable GitHub Pages from the root of the default branch.
3. Keep `CNAME` set to `gullydev.com`.
4. Point the domain DNS to GitHub Pages.

## Site pages

Every page shares one header, one footer and one Get the app button (approved mockup, Dec 2026):

- `site.css` and `site.js`: the shared look (classes start with `g-`) and the phone menu, Help search
  and question links. Bump `?v=` on both links when they change, so browsers don't keep an old copy.
- Pages: `index.html` (Home), `ourinnings/` and `quidit/` (product pages, with `#features`,
  `#videos` / `#how` and `#get`), `ourinnings/support/` and `quidit/support/` (Help: search, topics,
  questions with ids such as `#new-phone`; `#delete-account` stays, the stores link to it),
  `legal/` (Privacy and Terms: both apps' documents, then `#company` with who is responsible, your rights and `#security`), `support/` and `privacy/` (pick an app).
- The four policies (`*/privacy/`, `*/terms/`) keep their text and `styles.css`; only the header and
  footer are the shared ones.
- The header and footer are the same HTML on every page: change them on all pages together. The
  footer is one row (GullyDev, Our Innings, QuiDit, Help, Privacy and Terms, Contact, YouTube,
  Instagram) and the company line the law asks for (name, where registered, number, office).
- Not changed by this: `oi/*`, `.well-known/*`, `ourinnings/get/`, `quidit/get/` and
  `quidit/turnstile/`, which keep `styles.css`.
- Images: `qr-get.svg` (QR codes for the two get links), `quidit/icon-192.png`,
  `quidit/start.webp` and `ourinnings/home.webp` are light copies for the pages.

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

Link file values:

- `assetlinks.json`: the Play app signing key and the upload key SHA-256 fingerprints, both from
  Play Console › App integrity › App signing (filled in 17 Dec 2026).
- `apple-app-site-association`: `JD86MT4778.com.umpire.umpireTossCounter` (Apple Developer Team ID
  and the iOS bundle id, not the Android package; filled in 17 Dec 2026).

Cloudflare:

- Serve `/.well-known/apple-app-site-association` with `Content-Type: application/json`
  (a Transform rule that sets the response header; GitHub Pages sends it without a type).
- Keep Bot Fight Mode off, so Apple's and Google's verifiers can fetch `.well-known/`.
- Keep HSTS on (both files must be served over HTTPS with no redirect).

The site must be live with these files before the app release that uses the links ships.

- Images on the link pages must stay light: the logo is `assets/apps/ourinnings/icon-288.webp` (6 KB) and the favicon / home-screen icon is `icon-192-light.png` (22 KB). `scripts/check-oi-pages.sh` fails on any image an `oi/` page loads that is over 50 KB.
- Share previews (WhatsApp, iMessage, X, …): every `oi/` and `ourinnings/` page names the 1200×630 card `assets/apps/ourinnings/share-card-1200x630.png` as `og:image` and `twitter:image` (absolute https URL), with `og:image:width` / `og:image:height` / `og:image:alt` and `twitter:card` `summary_large_image`. The check script fails if any of that is missing or wrong, or if the card, or any `assets/apps/ourinnings/` image those pages name, is over 200 KB.

## Get the app links

One link per app for every device; the page sends a phone to its store:

- `https://gullydev.com/ourinnings/get/` (Our Innings): Android → Google Play, iPhone and iPad →
  App Store, a Mac → App Store, any other computer → Google Play (the page's buttons are the fallback). The redirect is
  `ourinnings/get/get.js` (a file, so the CSP allows only `script-src 'self'`); without
  JavaScript the buttons still work. Store URLs match `config/brand.yaml` in the app.
- `https://gullydev.com/quidit/get/` (QuiDit): the same rules; Android → Google Play, iPhone, iPad and
  Mac → App Store, any other computer → Google Play.
