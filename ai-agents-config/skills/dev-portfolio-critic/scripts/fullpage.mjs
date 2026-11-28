#!/usr/bin/env node
// True full-page screenshot through the Chrome DevTools Protocol.
//   node fullpage.mjs <url> <out.png> [width=1440] [viewportHeight=900] [mobile=0]
// Viewport height stays realistic, so `100vh` layouts are not stretched;
// the capture then extends beyond the viewport to the document height.
// Needs Node >= 22 (global WebSocket) and Chrome/Chromium.
import { spawn, execSync } from "node:child_process";
import { mkdtempSync, readFileSync, writeFileSync, existsSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const [url, out, w = "1440", h = "900", mobile = "0"] = process.argv.slice(2);
if (!url || !out) { console.error("usage: fullpage.mjs <url> <out.png> [width] [height] [mobile]"); process.exit(2); }
const chrome = ["google-chrome", "chromium", "chromium-browser"]
  .map((b) => { try { return execSync(`command -v ${b}`).toString().trim(); } catch { return ""; } })
  .find(Boolean);
if (!chrome) { console.error("ERROR: no Chrome/Chromium found"); process.exit(1); }

const profile = mkdtempSync(join(tmpdir(), "fullpage-"));
const proc = spawn(chrome, ["--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run",
  "--allow-file-access-from-files", "--remote-debugging-port=0", `--user-data-dir=${profile}`, "about:blank"],
  { stdio: "ignore" });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const done = (code) => { proc.kill(); try { rmSync(profile, { recursive: true, force: true }); } catch {} process.exit(code); };

try {
  const portFile = join(profile, "DevToolsActivePort");
  for (let i = 0; i < 100 && !existsSync(portFile); i++) await sleep(100);
  const port = readFileSync(portFile, "utf8").split("\n")[0];
  const targets = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
  const ws = new WebSocket(targets.find((t) => t.type === "page").webSocketDebuggerUrl);
  await new Promise((r) => ws.addEventListener("open", r, { once: true }));
  let id = 0; const pending = new Map(); const waiters = [];
  ws.addEventListener("message", (e) => {
    const m = JSON.parse(e.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    else if (m.method) waiters.filter((x) => x.method === m.method).forEach((x) => x.resolve(m));
  });
  const send = (method, params = {}) => new Promise((resolve) => { const i = ++id; pending.set(i, resolve); ws.send(JSON.stringify({ id: i, method, params })); });
  const once = (method) => new Promise((resolve) => waiters.push({ method, resolve }));

  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: +w, height: +h, deviceScaleFactor: 1, mobile: mobile === "1" });
  const loaded = once("Page.loadEventFired");
  await send("Page.navigate", { url });
  await Promise.race([loaded, sleep(15000)]);
  // fonts.ready resolves at once if no face started loading yet, so load every declared face.
  await send("Runtime.evaluate", { awaitPromise: true, expression: `Promise.race([
    Promise.all([...document.fonts].map((f) => f.load().catch(() => null))).then(() => document.fonts.ready),
    new Promise((r) => setTimeout(r, 10000)),
  ]).then(() => true)` });
  // Lazy images far below the viewport never load in a beyond-viewport capture: force them.
  await send("Runtime.evaluate", { awaitPromise: true, expression: `(async () => {
    const imgs = [...document.images];
    imgs.forEach((i) => { if (i.loading === "lazy") i.loading = "eager"; });
    await Promise.race([
      Promise.all(imgs.map((i) => i.complete ? 0 : new Promise((r) => { i.onload = i.onerror = r; }))),
      new Promise((r) => setTimeout(r, 10000)),
    ]);
    return true;
  })()` });
  await sleep(1200);
  const { result } = await send("Page.getLayoutMetrics");
  const height = Math.ceil(Math.min(result.cssContentSize.height, 16000));
  const shot = await send("Page.captureScreenshot", { format: "png", captureBeyondViewport: true,
    clip: { x: 0, y: 0, width: +w, height, scale: 1 } });
  writeFileSync(out, Buffer.from(shot.result.data, "base64"));
  console.log(`${out} ${w}x${height}`);
  done(0);
} catch (err) { console.error("ERROR:", err.message); done(1); }
