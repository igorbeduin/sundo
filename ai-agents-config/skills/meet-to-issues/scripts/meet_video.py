#!/usr/bin/env python3
"""Video helpers for the meet-to-issues skill (PyAV + Pillow, no system ffmpeg).

Run with the skill venv:  ~/.cache/meet-to-issues/venv/bin/python -I meet_video.py <cmd> ...

  probe  VIDEO                       -> JSON: duration, size, fps, max keyframe gap
  scenes VIDEO OUTDIR [--threshold T] -> OUTDIR/scenes.json + thumbnails + contact sheets
  frame  VIDEO SECONDS OUT [--crop x0,y0,x1,y1] [--scale S] [--zoom x0,y0,x1,y1,F]
"""
import argparse
import json
import sys
from pathlib import Path

import av
from PIL import Image, ImageChops, ImageDraw, ImageStat

THUMB = (320, 180)
SHEET_COLS, SHEET_ROWS = 4, 4


def probe(video):
    with av.open(video) as c:
        v = c.streams.video[0]
        v.codec_context.skip_frame = "NONKEY"
        times = [f.time for f in c.decode(v) if f.time is not None]
        duration = float(c.duration / av.time_base) if c.duration else (times[-1] if times else 0.0)
        gaps = [b - a for a, b in zip(times, times[1:])] or [duration]
        return {
            "duration": round(duration, 2),
            "width": v.codec_context.width,
            "height": v.codec_context.height,
            "fps": round(float(v.average_rate or 0), 2),
            "keyframes": len(times),
            "max_keyframe_gap": round(max(gaps), 2),
            "has_audio": bool(c.streams.audio),
        }


def iter_frames(video, keyframes_only, step):
    """Yield (time, PIL image): keyframes only, or one frame every `step` seconds."""
    with av.open(video) as c:
        v = c.streams.video[0]
        if keyframes_only:
            v.codec_context.skip_frame = "NONKEY"
        next_t = 0.0
        for f in c.decode(v):
            if f.time is None:
                continue
            if keyframes_only or f.time >= next_t:
                next_t = f.time + step
                yield f.time, f.to_image()


def diff(a, b):
    """Mean absolute difference of two small grayscale images, 0..1."""
    return ImageStat.Stat(ImageChops.difference(a, b)).mean[0] / 255


def scenes(video, outdir, threshold):
    out = Path(outdir)
    (out / "thumbs").mkdir(parents=True, exist_ok=True)
    info = probe(video)
    keyframes_only = info["max_keyframe_gap"] <= 2.0
    result, prev, start = [], None, 0.0
    for t, img in iter_frames(video, keyframes_only, 1.0):
        small = img.convert("L").resize((96, 54))
        if prev is None or diff(small, prev) > threshold:
            idx = len(result)
            if result:
                result[-1]["end"] = round(t, 2)
            thumb = out / "thumbs" / f"s{idx:04d}.jpg"
            img.resize(THUMB).save(thumb, quality=80)
            result.append({"scene": idx, "start": round(t, 2), "end": None, "thumb": str(thumb)})
            prev = small
        start = t
    if result:
        result[-1]["end"] = round(max(start, info["duration"]), 2)
    sheets = contact_sheets(result, out)
    (out / "scenes.json").write_text(json.dumps(
        {"video": info, "mode": "keyframes" if keyframes_only else "1fps",
         "threshold": threshold, "scenes": result, "sheets": sheets}, indent=1))
    return {"scenes": len(result), "sheets": sheets, "mode": "keyframes" if keyframes_only else "1fps"}


def contact_sheets(items, out):
    per = SHEET_COLS * SHEET_ROWS
    paths = []
    for n in range(0, len(items), per):
        sheet = Image.new("RGB", (THUMB[0] * SHEET_COLS, (THUMB[1] + 18) * SHEET_ROWS), "white")
        draw = ImageDraw.Draw(sheet)
        for i, s in enumerate(items[n:n + per]):
            x, y = (i % SHEET_COLS) * THUMB[0], (i // SHEET_COLS) * (THUMB[1] + 18)
            sheet.paste(Image.open(s["thumb"]), (x, y + 18))
            m, sec = divmod(int(s["start"]), 60)
            draw.text((x + 4, y + 3), f"#{s['scene']}  {m:02d}:{sec:02d}", fill="black")
        path = out / f"sheet{n // per:02d}.jpg"
        sheet.save(path, quality=80)
        paths.append(str(path))
    return paths


def frame(video, seconds, out, crop=None, scale=None, zoom=None):
    with av.open(video) as c:
        v = c.streams.video[0]
        c.seek(int(seconds / v.time_base), stream=v, backward=True)
        img = next(f.to_image() for f in c.decode(v) if f.time is not None and f.time >= seconds)
    if crop:
        img = img.crop(crop)
    if zoom:
        x0, y0, x1, y1, factor = zoom
        img = img.crop((x0, y0, x1, y1))
        img = img.resize((int(img.width * factor), int(img.height * factor)), Image.LANCZOS)
    elif scale:
        img = img.resize((int(img.width * scale), int(img.height * scale)), Image.LANCZOS)
    Path(out).parent.mkdir(parents=True, exist_ok=True)
    img.save(out)
    return {"out": out, "size": img.size}


def nums(text, n):
    vals = [float(x) for x in text.split(",")]
    if len(vals) != n:
        raise argparse.ArgumentTypeError(f"expected {n} comma-separated numbers")
    return tuple(int(x) for x in vals[:4]) + tuple(vals[4:])


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("probe").add_argument("video")
    s = sub.add_parser("scenes")
    s.add_argument("video")
    s.add_argument("outdir")
    s.add_argument("--threshold", type=float, default=0.04)
    f = sub.add_parser("frame")
    f.add_argument("video")
    f.add_argument("seconds", type=float)
    f.add_argument("out")
    f.add_argument("--crop", type=lambda t: nums(t, 4))
    f.add_argument("--scale", type=float)
    f.add_argument("--zoom", type=lambda t: nums(t, 5))
    a = p.parse_args()
    if a.cmd == "probe":
        res = probe(a.video)
    elif a.cmd == "scenes":
        res = scenes(a.video, a.outdir, a.threshold)
    else:
        res = frame(a.video, a.seconds, a.out, a.crop, a.scale, a.zoom)
    json.dump(res, sys.stdout)
    print()


if __name__ == "__main__":
    main()
