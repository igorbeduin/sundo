# Runs in the Colab kernel (colab exec -f --timeout 900): installs a Blender
# release on the VM once, plus the shared libraries it needs headless, and
# prints the Blender version and the GPU. Idempotent.
#
# Environment: BLENDER_VERSION (default 5.2.0). Match the version that saved
# the .blend locally (newer files may not open in an older Blender).
import os
import subprocess
import time

v = os.environ.get("BLENDER_VERSION", "5.2.0")
major_minor = ".".join(v.split(".")[:2])
home = f"/content/blender-{v}-linux-x64"
url = f"https://download.blender.org/release/Blender{major_minor}/blender-{v}-linux-x64.tar.xz"

if not os.path.exists(home + "/blender"):
    print("downloading", url, flush=True)
    t = time.time()
    subprocess.run(["wget", "-q", url, "-O", "/content/blender.tar.xz"], check=True)
    print("extracting", flush=True)
    subprocess.run(["tar", "-xf", "/content/blender.tar.xz", "-C", "/content"], check=True)
    os.remove("/content/blender.tar.xz")
    print("blender installed in", round(time.time() - t), "s", flush=True)

pkgs = ["libxi6", "libxkbcommon0", "libxrender1", "libsm6", "libgl1", "libegl1"]
r = subprocess.run(["apt-get", "-qq", "install", "-y", *pkgs], capture_output=True, text=True)
if r.returncode:
    subprocess.run(["apt-get", "-qq", "update"], capture_output=True)
    subprocess.run(["apt-get", "-qq", "install", "-y", *pkgs], capture_output=True)

r = subprocess.run([home + "/blender", "--version"], capture_output=True, text=True)
print(r.stdout.splitlines()[0] if r.stdout else r.stderr[-500:], flush=True)
print("BLENDER_BIN=" + home + "/blender", flush=True)
gpu = subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total", "--format=csv,noheader"],
                     capture_output=True, text=True)
print("GPU=" + (gpu.stdout.strip() or "none"), flush=True)
