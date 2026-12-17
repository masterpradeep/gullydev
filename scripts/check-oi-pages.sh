#!/usr/bin/env bash
# Checks the Our Innings link pages and app-link files. No network.
# Usage: scripts/check-oi-pages.sh [--release] [site root]   (default: the repo root)
#   --release: also fail while any PLACEHOLDER is left (run it before the
#   merge that deploys; the branch keeps the placeholders until then).
set -u
release=0
if [ "${1:-}" = "--release" ]; then release=1; shift; fi
root="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
ios_bundle='com.umpire.umpireTossCounter'
android_package='com.umpire.umpire_toss_counter'
fail=0
bad() { echo "FAIL: $*"; fail=1; }

csp='<meta http-equiv="Content-Security-Policy" content="default-src '\''none'\''; style-src '\''self'\''; img-src '\''self'\''; base-uri '\''none'\''; form-action '\''none'\''">'
allowed_hosts='^(gullydev\.com|apps\.apple\.com|play\.google\.com)$'

shopt -s nullglob
pages=("$root"/oi/*.html)
[ ${#pages[@]} -gt 0 ] || bad "no oi/*.html pages found"
# Every link kind the app makes has its page (OiLinkKind in the app).
for kind in live club t pass f; do
  [ -f "$root/oi/$kind.html" ] || bad "oi/$kind.html is missing"
done

for f in "${pages[@]}"; do
  name="oi/$(basename "$f")"
  grep -qF "$csp" "$f" || bad "$name: missing the CSP meta tag"
  for pat in '<script' '<form' 'style=' '<style' 'http://' 'javascript:' '<iframe' '<object' '<embed' '<base'; do
    grep -qiF -- "$pat" "$f" && bad "$name: contains '$pat'"
  done
  # Event handlers (onclick=, onload=, …) and meta refresh redirects.
  grep -qiE '[[:space:]"'"'"'/]on[a-z]+[[:space:]]*=' "$f" && bad "$name: contains an on…= handler"
  grep -qiE '<meta[^>]+http-equiv[[:space:]]*=[[:space:]]*["'"'"']?refresh' "$f" && bad "$name: contains a meta refresh"
  # Every absolute or protocol-relative src/href must point to an allowed host.
  while IFS= read -r url; do
    host=$(printf '%s' "$url" | sed -E 's#^[a-zA-Z]*:?//([^/:?#]+).*#\1#' | tr 'A-Z' 'a-z')
    [[ "$host" =~ $allowed_hosts ]] || bad "$name: link to outside host '$host' ($url)"
  done < <(grep -oiE '(src|href|srcset|action|content)="([a-z]+:)?//[^"]*"' "$f" \
           | sed -E 's/^[a-zA-Z]+="//; s/"$//' | grep -E '//')
  # Every local image the page loads must be light (the logo was 1.1 MB).
  while IFS= read -r ref; do
    img="$(cd "$(dirname "$f")" && realpath -m "${ref%%\?*}")"
    if [ ! -f "$img" ]; then bad "$name: image '$ref' is missing"
    elif [ "$(wc -c < "$img")" -gt 51200 ]; then bad "$name: image '$ref' is over 50 KB"
    fi
  done < <(grep -oiE '(src|href)="[^":]+\.(png|webp|jpe?g|svg|ico)(\?[^"]*)?"' "$f" | sed -E 's/^[a-zA-Z]+="//; s/"$//')
done

for j in .well-known/assetlinks.json .well-known/apple-app-site-association; do
  if [ ! -f "$root/$j" ]; then bad "$j is missing"
  elif ! python3 -m json.tool "$root/$j" >/dev/null 2>&1; then bad "$j is not valid JSON"
  fi
done

# The app ids the files name: iOS <Team ID>.<bundle id> (the Xcode project's
# PRODUCT_BUNDLE_IDENTIFIER), Android the package; only /oi/* on iOS.
aasa="$root/.well-known/apple-app-site-association"
if [ -f "$aasa" ]; then
  python3 - "$aasa" "$ios_bundle" <<'PY' || bad ".well-known/apple-app-site-association: app id or paths wrong (want <Team ID>.$ios_bundle, /oi/* only)"
import json, re, sys
d = json.load(open(sys.argv[1]))
details = d["applinks"]["details"]
ids = [i for x in details for i in x.get("appIDs", [])]
paths = [c.get("/") for x in details for c in x.get("components", [])]
ok = ids and all(re.fullmatch(r"[A-Z0-9_]+\." + re.escape(sys.argv[2]), i) for i in ids)
sys.exit(0 if ok and paths == ["/oi/*"] else 1)
PY
fi
al="$root/.well-known/assetlinks.json"
if [ -f "$al" ]; then
  python3 - "$al" "$android_package" <<'PY' || bad ".well-known/assetlinks.json: package wrong (want $android_package)"
import json, sys
d = json.load(open(sys.argv[1]))
sys.exit(0 if d and all(x["target"]["package_name"] == sys.argv[2] for x in d) else 1)
PY
fi
if [ "$release" -eq 1 ]; then
  while IFS= read -r x; do bad "${x#"$root"/} still holds a PLACEHOLDER"; done \
    < <(grep -rlI 'PLACEHOLDER' "$root/.well-known" "$root/oi" 2>/dev/null)
fi

[ -f "$root/.nojekyll" ] || bad ".nojekyll is missing"

if [ "$fail" -eq 0 ]; then echo "OK: ${#pages[@]} oi pages and app-link files pass"; fi
exit "$fail"
