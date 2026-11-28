#!/usr/bin/env bash
# Turn a review target into files that subagents can open.
#   capture.sh <url|file.pdf|image> <out_dir>
# URL or local .html (rendered via file://)
#       -> desktop/mobile first-screen PNGs, full-page PNGs (fullpage.mjs), rendered DOM, visible text
# PDF   -> one PNG per page (150 dpi) + layout text
# image -> copied as is
set -euo pipefail

target="${1:?usage: capture.sh <url|file.pdf|image> <out_dir>}"
out="${2:?usage: capture.sh <url|file.pdf|image> <out_dir>}"
mkdir -p "$out"

case "$target" in
  *.html|*.htm) [ -f "$target" ] && target="file://$(realpath -- "$target")" ;;
esac

chrome_bin="$(command -v google-chrome || command -v chromium || command -v chromium-browser || true)"

shot() { # name width height url
  "$chrome_bin" --headless=new --disable-gpu --hide-scrollbars --no-first-run \
    --allow-file-access-from-files --virtual-time-budget=8000 --window-size="$2,$3" \
    --screenshot="$out/$1.png" "$4" >/dev/null 2>&1 || echo "WARN: screenshot $1 failed" >&2
}

case "$target" in
  http://*|https://*|file://*)
    [ -n "$chrome_bin" ] || { echo "ERROR: no Chrome/Chromium found" >&2; exit 1; }
    here="$(dirname -- "$(realpath -- "$0")")"
    if command -v node >/dev/null \
       && node "$here/fullpage.mjs" "$target" "$out/desktop-first-screen.png" 1440 900 0 screen >/dev/null \
       && node "$here/fullpage.mjs" "$target" "$out/mobile-first-screen.png" 390 844 1 screen >/dev/null \
       && node "$here/fullpage.mjs" "$target" "$out/desktop-full.png" 1440 900 0 >/dev/null \
       && node "$here/fullpage.mjs" "$target" "$out/mobile-full.png" 390 844 1 >/dev/null; then :; else
      echo "WARN: fullpage.mjs failed; falling back to plain headless screenshots" >&2
      shot desktop-first-screen 1440 900 "$target"; shot mobile-first-screen 390 844 "$target"
      shot desktop-full 1440 6000 "$target"; shot mobile-full 390 9000 "$target"
    fi
    "$chrome_bin" --headless=new --disable-gpu --virtual-time-budget=8000 \
      --dump-dom "$target" > "$out/dom.html" 2>/dev/null || echo "WARN: dump-dom failed" >&2
    python3 -I - "$out/dom.html" "$out/text.txt" "$out/links.txt" <<'PY'
import sys, html, re
from html.parser import HTMLParser
class P(HTMLParser):
    skip = {"script", "style", "noscript", "svg", "template"}
    def __init__(self):
        super().__init__(); self.depth = 0; self.out = []
        self.links = []
    def handle_starttag(self, t, a):
        if t == "a":
            self.links.append(dict(a).get("href") or "(no href)")
        if t in self.skip: self.depth += 1
        if t in {"p","div","li","h1","h2","h3","h4","h5","h6","br","section","header","footer","a","button"}: self.out.append("\n")
    def handle_endtag(self, t):
        if t in self.skip and self.depth: self.depth -= 1
    def handle_data(self, d):
        if not self.depth: self.out.append(d)
src = open(sys.argv[1], encoding="utf-8", errors="replace").read()
p = P(); p.feed(src)
text = re.sub(r"[ \t]+", " ", html.unescape("".join(p.out)))
text = re.sub(r"\n\s*\n+", "\n\n", text).strip()
open(sys.argv[2], "w", encoding="utf-8").write(text + "\n")
open(sys.argv[3], "w", encoding="utf-8").write("\n".join(p.links) + "\n")
PY
    {
      echo "url: $target"
      echo "captured: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
      echo "note: all PNGs come from fullpage.mjs: realistic viewport, web fonts and lazy images loaded, page scrolled once; *-full.png extends to the document height, so sticky/fixed elements appear once."
      echo "note: videos show their poster or first frame; animations are frozen; scroll-driven effects may not show."
    } > "$out/capture-notes.txt"
    ;;
  *.pdf|*.PDF)
    pdftoppm -r 150 -png "$target" "$out/page"
    pdftotext -layout "$target" "$out/text.txt"
    pdftotext "$target" "$out/text-raw.txt"   # reading order an ATS would likely see
    echo "pdf: $target" > "$out/capture-notes.txt"
    if [ ! -s "$out/text-raw.txt" ] || [ "$(tr -d '[:space:]' < "$out/text-raw.txt" | wc -c)" -lt 200 ]; then
      echo "WARNING: almost no extractable text; the PDF is probably an image and ATS cannot read it." | tee -a "$out/capture-notes.txt"
    fi
    ;;
  *.png|*.jpg|*.jpeg|*.webp|*.PNG|*.JPG|*.JPEG|*.WEBP)
    cp -- "$target" "$out/"
    echo "image: $target" > "$out/capture-notes.txt"
    ;;
  *)
    echo "ERROR: unsupported target $target" >&2; exit 1 ;;
esac

ls -1 "$out"
