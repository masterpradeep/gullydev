#!/usr/bin/env bash
# Proves scripts/check-oi-pages.sh catches each bad pattern: every case puts
# one into a fresh copy of the site (a temporary folder) and the check must
# fail; the untouched copy must pass, and --release must fail while any
# placeholder is left and pass once none is. No network.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
site="$(cd "$here/.." && pwd)"
check="$here/check-oi-pages.sh"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail=0
n=0

copy() { rm -rf "$tmp/s"; mkdir -p "$tmp/s"; (cd "$site" && tar --exclude=.git -cf - .) | tar -xf - -C "$tmp/s"; }
expect() {  # expect pass|fail "what" [--release]
  local want="$1" what="$2"; shift 2
  if bash "$check" "$@" "$tmp/s" >/dev/null 2>&1; then got=pass; else got=fail; fi
  n=$((n + 1))
  if [ "$got" = "$want" ]; then echo "ok: $what ($got)"; else echo "FAIL: $what: want $want, got $got"; fail=1; fi
}
inject() {  # inject <file> <text to add before </main>>
  python3 - "$tmp/s/$1" "$2" <<'PY'
import sys
p, add = sys.argv[1], sys.argv[2]
s = open(p).read()
assert "</main>" in s
open(p, "w").write(s.replace("</main>", add + "\n</main>", 1))
PY
}

copy; expect pass "the site as it is"
copy; sed -i 's/JD86MT4778/APPLE_TEAM_ID_PLACEHOLDER/' "$tmp/s/.well-known/apple-app-site-association"
      expect fail "--release while a placeholder is left" --release
copy; sed -i 's/PLAY_APP_SIGNING_SHA256_PLACEHOLDER/AA:BB/; s/UPLOAD_KEY_SHA256_PLACEHOLDER/CC:DD/' "$tmp/s/.well-known/assetlinks.json"
      sed -i 's/APPLE_TEAM_ID_PLACEHOLDER/ABCDE12345/' "$tmp/s/.well-known/apple-app-site-association"
      expect pass "--release with every placeholder filled" --release
copy; sed -i 's/com\.umpire\.umpireTossCounter/com.umpire.umpire_toss_counter/' "$tmp/s/.well-known/apple-app-site-association"
      expect fail "iOS app id with the Android package"
copy; sed -i 's#"/oi/\*"#"*"#' "$tmp/s/.well-known/apple-app-site-association"; expect fail "iOS paths wider than /oi/*"
copy; sed -i 's/com\.umpire\.umpire_toss_counter/com.evil.app/' "$tmp/s/.well-known/assetlinks.json"; expect fail "Android package wrong"
copy; inject oi/f.html '<p onclick="x()">hi</p>'; expect fail "an onclick= handler"
copy; inject oi/club.html '<img src="../assets/apps/ourinnings/icon-288.webp" alt="" onerror="x()">'; expect fail "an onerror= handler"
copy; inject oi/t.html '<body onload = "x()">'; expect fail "an onload = handler (spaces)"
copy; inject oi/live.html '<meta http-equiv="refresh" content="0;url=https://gullydev.com/">'; expect fail "a meta refresh"
copy; inject oi/pass.html "<meta http-equiv='Refresh' content='0'>"; expect fail "a meta refresh (single quotes, capital)"
copy; inject oi/f.html '<script>alert(1)</script>'; expect fail "a script tag"
copy; inject oi/f.html '<a href="javascript:alert(1)">x</a>'; expect fail "a javascript: link"
copy; inject oi/f.html '<iframe src="https://gullydev.com/"></iframe>'; expect fail "an iframe"
copy; inject oi/f.html '<a href="https://evil.example/">x</a>'; expect fail "a link to another host"
copy; rm "$tmp/s/oi/f.html"; expect fail "oi/f.html missing"
copy; sed -i 's#share-card-1200x630\.png#icon-192-light.png#' "$tmp/s/oi/f.html"; expect fail "og:image not the share card"
copy; sed -i '/og:image:width/d' "$tmp/s/ourinnings/index.html"; expect fail "og:image:width missing"
copy; sed -i '/og:image:alt/d' "$tmp/s/oi/live.html"; expect fail "og:image:alt missing"
copy; sed -i 's/summary_large_image/summary/' "$tmp/s/ourinnings/support/index.html"; expect fail "twitter:card summary"
copy; head -c 210000 /dev/zero >> "$tmp/s/assets/apps/ourinnings/share-card-1200x630.png"; expect fail "share card over 200 KB"
copy; inject ourinnings/index.html '<img src="../assets/apps/ourinnings/icon.png" alt="">'; expect fail "an Our Innings image over 200 KB"

if [ "$fail" -eq 0 ]; then echo "OK: $n check-script cases pass"; fi
exit "$fail"
