#!/usr/bin/env bash
# Checks the Our Innings link pages and app-link files. No network.
# Usage: scripts/check-oi-pages.sh [site root]   (default: the repo root)
set -u
root="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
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
  for pat in '<script' '<form' 'style=' '<style' 'http://'; do
    grep -qiF -- "$pat" "$f" && bad "$name: contains '$pat'"
  done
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

[ -f "$root/.nojekyll" ] || bad ".nojekyll is missing"

if [ "$fail" -eq 0 ]; then echo "OK: ${#pages[@]} oi pages and app-link files pass"; fi
exit "$fail"
