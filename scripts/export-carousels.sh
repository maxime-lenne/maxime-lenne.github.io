#!/usr/bin/env bash
# Export every LinkedIn carousel (linkedin/carousels/*.html, except template.html) to PDF.
#
# The deploy workflow runs it after the build, so adding or changing a carousel's HTML is enough
# to publish its PDF: the carousel page links to /assets/carousels/<name>.pdf.
#
# Usage: scripts/export-carousels.sh [output_dir] [--images]
#   output_dir  where the PDFs go, default assets/carousels (git-ignored)
#   --images    also write the slide images the site shows, assets/images/carousels/<name>-NN.webp
#               (1080×1080, needs cwebp: brew install webp / apt install webp). Run it after adding
#               or changing a carousel, then commit the images.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
out="assets/carousels"
images=false
for arg in "$@"; do
  case "$arg" in
    --images) images=true ;;
    *) out="$arg" ;;
  esac
done
mkdir -p "$out"
out="$(cd "$out" && pwd)"

work=""
if $images; then
  command -v cwebp >/dev/null 2>&1 || { echo "cwebp not found (brew install webp)" >&2; exit 1; }
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
fi

for src in "$root"/linkedin/carousels/*.html; do
  name="$(basename "$src" .html)"
  [ "$name" = "template" ] && continue
  if $images; then
    SLIDES_DIR="$work" "$root/linkedin/carousels/export-pdf.sh" "$src" "$out/$name.pdf"
  else
    "$root/linkedin/carousels/export-pdf.sh" "$src" "$out/$name.pdf"
  fi
done

if $images; then
  mkdir -p "$root/assets/images/carousels"
  for png in "$work"/*.png; do
    cwebp -quiet -q 80 "$png" -o "$root/assets/images/carousels/$(basename "$png" .png).webp"
  done
  echo "Slide images → assets/images/carousels/"
fi
