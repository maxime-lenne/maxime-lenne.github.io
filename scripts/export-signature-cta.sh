#!/usr/bin/env bash
# Capture the call to action of the email signature (/signature/cta-image/) to signature/cta.png in a built
# site, with headless Chrome: 400×84 CSS pixels at double density, transparent corners.
#
# Usage: scripts/export-signature-cta.sh [site_dir]
#   site_dir  built site, default _site
set -euo pipefail

site="${1:-_site}"
port="${CTA_PORT:-4556}"

if [ -z "${CHROME:-}" ]; then
  for candidate in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" google-chrome google-chrome-stable chromium; do
    if [ -x "$candidate" ] || command -v "$candidate" >/dev/null 2>&1; then
      CHROME="$candidate"
      break
    fi
  done
fi
if [ -z "${CHROME:-}" ]; then
  echo "Google Chrome not found, set CHROME" >&2
  exit 1
fi

if [ ! -f "$site/signature/cta-image/index.html" ]; then
  echo "$site/signature/cta-image/index.html not found, build the site first" >&2
  exit 1
fi

python3 -m http.server "$port" --bind 127.0.0.1 --directory "$site" >/dev/null 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
sleep 1

png="$site/signature/cta.png"
rm -f "$png"
# The virtual time budget lets the web font load before the capture
"$CHROME" --headless=new --hide-scrollbars --force-device-scale-factor=2 --window-size=400,84 \
  --default-background-color=00000000 --virtual-time-budget=10000 \
  --screenshot="$png" "http://127.0.0.1:$port/signature/cta-image/" 2>/dev/null
[ -s "$png" ] || { echo "$png was not written" >&2; exit 1; }
echo "/signature/cta-image/ → $png"
