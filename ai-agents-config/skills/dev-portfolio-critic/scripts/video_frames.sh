#!/usr/bin/env bash
# Contact sheet of frames from a video, rendered by headless Chrome (no ffmpeg needed).
#   video_frames.sh <video.(webm|mp4)> <out.png> [n_frames=12]
# Frames are evenly spaced from 0 s to the end; each is labeled with its time.
set -euo pipefail
video="${1:?usage: video_frames.sh <video> <out.png> [n]}"
out="${2:?usage: video_frames.sh <video> <out.png> [n]}"
n="${3:-12}"
here="$(dirname -- "$(realpath -- "$0")")"
dir="$(dirname -- "$(realpath -- "$video")")"
page="$(mktemp -p "$dir" .frames-XXXX.html)"
trap 'rm -f -- "$page"' EXIT
cat > "$page" <<EOF
<!doctype html><html><head><meta charset="utf-8"><style>body{margin:0;background:#222;color:#fff;font:14px sans-serif}
.g{display:grid;grid-template-columns:repeat(3,480px);gap:8px;padding:8px}canvas{width:480px;height:300px;background:#000}p{margin:2px 0 6px}</style></head>
<body><div class="g" id="g"></div><video id="v" src="$(basename -- "$video")" muted preload="auto" style="display:none"></video>
<script>
const v=document.getElementById('v'),g=document.getElementById('g'),n=$n;
let ready; window.__captureReady=new Promise(r=>{ready=r;}); // fullpage.mjs waits for this
v.addEventListener('loadedmetadata',async()=>{
  const d=v.duration;
  for(let k=0;k<n;k++){
    const t=Math.min(k*d/(n-1),d-0.05);
    await new Promise(r=>{v.onseeked=r; v.currentTime=t;});
    const w=document.createElement('div'),c=document.createElement('canvas'),p=document.createElement('p');
    c.width=960;c.height=Math.round(960*v.videoHeight/v.videoWidth)||600; c.getContext('2d').drawImage(v,0,0,c.width,c.height);
    p.textContent='t = '+t.toFixed(1)+' s of '+d.toFixed(1)+' s'; w.append(p,c); g.append(w);
  }
  ready();
});
v.addEventListener('error',()=>ready());
</script></body></html>
EOF
node "$here/fullpage.mjs" "file://$page" "$out" 1480 900 0 >/dev/null
echo "$out"
