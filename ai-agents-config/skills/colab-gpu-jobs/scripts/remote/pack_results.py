# Runs in the Colab kernel (colab exec -f): zips a results directory so it can
# be fetched with one `colab download`.
# Environment: RESULTS_DIR (default /content/out), ZIP_PATH (default /content/results.zip)
import os
import zipfile

src = os.environ.get("RESULTS_DIR", "/content/out")
dst = os.environ.get("ZIP_PATH", "/content/results.zip")
n = 0
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    if os.path.isdir(src):
        for root, _, files in os.walk(src):
            for name in files:
                path = os.path.join(root, name)
                z.write(path, os.path.relpath(path, src))
                n += 1
print(f"PACKED files={n} bytes={os.path.getsize(dst)} zip={dst}", flush=True)
