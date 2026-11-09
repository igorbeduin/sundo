#!/usr/bin/env python3
"""Replace the image placeholder of an issue body with captioned <img> tags.

Usage: fill_images.py BODY_IN BODY_OUT JSON
  JSON = list of [caption, url, width, height, alt], in display order.
Refuses a body without exactly one `<!-- meet-to-issues:images -->` or without
the `meet-to-issues src=` marker, so a PATCH never drops the marker.
"""
import json
import sys

PLACEHOLDER = "<!-- meet-to-issues:images -->"
MARKER = "meet-to-issues src="

src, dst, items = sys.argv[1], sys.argv[2], json.loads(sys.argv[3])
lines = ["**Quadros da gravação** (vídeo 720p, recortado na tela compartilhada):", ""]
for caption, url, width, height, alt in items:
    lines += [caption, "", f'<img width="{width}" height="{height}" alt="{alt}" src="{url}" />', ""]
body = open(src, encoding="utf-8").read()
if body.count(PLACEHOLDER) != 1 or MARKER not in body:
    sys.exit("body must have exactly one image placeholder and the src marker")
out = body.replace(PLACEHOLDER, "\n".join(lines).rstrip())
open(dst, "w", encoding="utf-8").write(out)
