#!/usr/bin/env python3
"""Contact sheet of frames from an animated WebP or GIF (needs Pillow).

    anim_frames.py <anim.(webp|gif)> <out.png> [n_frames=12]

Frames are evenly spaced over the animation; each is labeled with its start time.
For animated WebP, frame durations are read from the ANMF chunks, because Pillow
does not expose them. For video files, use video_frames.sh instead.
"""
import itertools
import struct
import sys

from PIL import Image, ImageDraw


def webp_durations(path):
    data = open(path, "rb").read()
    if data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        return None
    i, durations = 12, []
    while i + 8 <= len(data):
        tag = data[i:i + 4]
        size = struct.unpack("<I", data[i + 4:i + 8])[0]
        if tag == b"ANMF":
            durations.append(int.from_bytes(data[i + 8 + 12:i + 8 + 15], "little"))
        i += 8 + size + (size & 1)
    return durations or None


def main():
    if len(sys.argv) < 3:
        sys.exit("usage: anim_frames.py <anim.(webp|gif)> <out.png> [n_frames=12]")
    src, out = sys.argv[1], sys.argv[2]
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 12
    im = Image.open(src)
    total = getattr(im, "n_frames", 1)
    durations = webp_durations(src)
    if durations is None:
        durations = []
        for k in range(total):
            im.seek(k)
            durations.append(im.info.get("duration", 0))
    starts = list(itertools.accumulate([0] + durations[:-1]))
    length = sum(durations) / 1000
    picks = sorted({round(k * (total - 1) / max(n - 1, 1)) for k in range(n)})
    w, h = 480, round(480 * im.height / im.width)
    cols = 3
    rows = (len(picks) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (w + 8) + 8, rows * (h + 26) + 8), (34, 34, 34))
    draw = ImageDraw.Draw(sheet)
    for j, k in enumerate(picks):
        im.seek(k)
        frame = im.convert("RGB").resize((w, h))
        x, y = 8 + (j % cols) * (w + 8), 8 + (j // cols) * (h + 26)
        label = f"t = {starts[k] / 1000:.1f} s of {length:.1f} s (frame {k + 1} of {total})"
        draw.text((x, y), label, fill="white")
        sheet.paste(frame, (x, y + 18))
    sheet.save(out)
    print(f"{out} {len(picks)} frames, {total} in {length:.1f} s, loop={im.info.get('loop')}")


if __name__ == "__main__":
    main()
