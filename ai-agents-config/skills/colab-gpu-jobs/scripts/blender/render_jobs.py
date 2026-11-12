# Runs inside Blender (headless) on the Colab VM and renders a list of shots
# with Cycles on the GPU:
#
#   blender -b scene.blend --python-exit-code 1 --python render_jobs.py -- jobs.json [name ...]
#
# Optional names after jobs.json render only those shots. Prints one line per
# shot ("T <name> <seconds>s") and "RENDER_OK <count>" at the end; a script
# error makes Blender exit 1 (thanks to --python-exit-code), which the job
# wrapper records in <job>.done.
#
# jobs.json (every key except "renders" is optional):
# {
#   "output_dir": "/content/out",
#   "allow_cpu": false,
#   "defaults": {"samples": 512, "adaptive_threshold": 0.01, "width": 1600,
#                "height": 900, "percentage": 100, "exposure": 0.0,
#                "view_transform": "AgX", "file_format": "PNG"},
#   "reveal_collections": ["Ceiling"],   # objects in these: hide_render=False, visible_camera=True
#   "renders": [
#     {"name": "op1_living", "camera": "Cam_Living", "width": 1600, "height": 900,
#      "exposure": 1.1, "samples": 512,
#      "collections": {"Option_1": true, "Option_2": false}}   # render visibility per collection
#   ]
# }
import json
import os
import sys
import time

import bpy

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if not args:
    raise SystemExit("usage: ... --python render_jobs.py -- jobs.json [name ...]")
spec = json.load(open(args[0]))
only = set(args[1:])
D = {"samples": 512, "adaptive_threshold": 0.01, "width": 1600, "height": 900,
     "percentage": 100, "exposure": 0.0, "view_transform": "AgX", "file_format": "PNG"}
D.update(spec.get("defaults", {}))

sc = bpy.context.scene
cy = sc.cycles
sc.render.engine = "CYCLES"

# GPU: OptiX first, CUDA as fallback; enable only devices of the chosen type.
prefs = bpy.context.preferences.addons["cycles"].preferences
chosen = None
for dev_type in ("OPTIX", "CUDA"):
    try:
        prefs.compute_device_type = dev_type
        prefs.get_devices()
        gpus = [d for d in prefs.devices if d.type == dev_type]
        if gpus:
            for d in prefs.devices:
                d.use = d.type == dev_type
            chosen = dev_type
            print("DEVICE", dev_type, [d.name for d in gpus], flush=True)
            break
    except Exception as e:  # noqa: BLE001
        print("device error", dev_type, e, flush=True)
if chosen:
    cy.device = "GPU"
elif spec.get("allow_cpu"):
    cy.device = "CPU"
    print("DEVICE CPU (no GPU found, allow_cpu is true)", flush=True)
else:
    raise SystemExit("no OptiX/CUDA GPU found; set allow_cpu to render on CPU")

cy.adaptive_threshold = D["adaptive_threshold"]
if chosen:
    cy.use_guiding = False  # path guiding is CPU-only
cy.use_denoising = True
try:
    # The OptiX denoiser fails on Colab VMs ("Failed to create OptiX denoiser").
    cy.denoiser = "OPENIMAGEDENOISE"
    cy.denoising_input_passes = "RGB_ALBEDO_NORMAL"
except Exception as e:  # noqa: BLE001
    print("denoiser setup:", e, flush=True)
sc.view_settings.view_transform = D["view_transform"]
sc.render.use_border = False
sc.render.image_settings.file_format = D["file_format"]

def walk(coll):
    # collection.all_objects can yield None in background mode; walk by hand.
    yield from coll.objects
    for child in coll.children:
        yield from walk(child)


for name in spec.get("reveal_collections", []):
    for o in walk(bpy.data.collections[name]):
        o.hide_render = False
        o.visible_camera = True

out = spec.get("output_dir", "/content/out")
os.makedirs(out, exist_ok=True)
ext = {"PNG": "png", "JPEG": "jpg", "OPEN_EXR": "exr", "TIFF": "tif"}.get(D["file_format"], "png")
done = 0
for r in spec["renders"]:
    if only and r["name"] not in only:
        continue
    o = {**D, **r}
    for coll, visible in r.get("collections", {}).items():
        bpy.data.collections[coll].hide_render = not visible
    sc.camera = bpy.data.objects[o["camera"]]
    sc.render.resolution_x, sc.render.resolution_y = o["width"], o["height"]
    sc.render.resolution_percentage = o["percentage"]
    sc.view_settings.exposure = o["exposure"]
    cy.samples = o["samples"]
    sc.render.filepath = os.path.join(out, f'{r["name"]}.{ext}')
    t = time.time()
    bpy.ops.render.render(write_still=True)
    done += 1
    print("T", r["name"], f"{time.time() - t:.1f}s", flush=True)
print("RENDER_OK", done, flush=True)
