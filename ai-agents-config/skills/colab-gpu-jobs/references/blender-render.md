# Blender renders on Colab

Proven on 2026-11-12: Blender 5.2.0 LTS, NVIDIA L4, Cycles with OptiX.

## Measured

| What | Time / cost |
| :--- | :--- |
| Download + extract Blender 5.2.0 on the VM | ~26 s |
| 1600x900, 512 samples, adaptive 0.01, OIDN | ~24 s per image |
| 16 images, setup included | 0.3 compute units |
| Same kind of image (smaller) on the owner's laptop CPU | ~7 min |

Workbench renders (plans, quick previews) are faster locally: no upload, no
VM start.

## Steps

`S` is the session name, `SK` this skill's directory, `C` is
`colab --auth=oauth2`.

1. Local Blender version (the `.blend` must open in the same version):
   `flatpak run --command=sh org.blender.Blender -c '/app/blender/blender --version'`.
2. Make the `.blend` self-contained. External images (textures, HDRIs) with
   absolute paths are missing on the VM. Save a packed copy in the scratchpad,
   never over the owner's file:
   `flatpak run --filesystem=<scratchpad> --command=sh org.blender.Blender -c "/app/blender/blender -b <file.blend> --python-exit-code 1 --python-expr 'import bpy; bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=\"<scratchpad>/scene.blend\", copy=True)'"`.
   Linked library `.blend` files need the same treatment (or upload them to
   the same relative paths).
3. `$C new -s $S --gpu L4`
4. `$C exec -s $S --timeout 900 --env BLENDER_VERSION=5.2.0 -f $SK/scripts/blender/setup_blender.py`
   prints the version, `BLENDER_BIN=/content/blender-5.2.0-linux-x64/blender`
   and `GPU=NVIDIA L4, ...`.
5. Upload: `$C upload -s $S scene.blend /content/scene.blend`,
   `$C upload -s $S $SK/scripts/blender/render_jobs.py /content/render_jobs.py`,
   `$C upload -s $S jobs.json /content/jobs.json`.
6. Start:
   `$SK/scripts/colab-job.sh start -s $S -j render -- /content/blender-5.2.0-linux-x64/blender -b /content/scene.blend --python-exit-code 1 --python /content/render_jobs.py -- /content/jobs.json`
   (add shot names after `jobs.json` to render a subset).
7. Finish in the background:
   `$SK/scripts/colab-job.sh finish -s $S -j render -o <local-out> --results /content/out --max-wait 3600 --interval 30`.
   Set `--max-wait` to about 2x the estimate (shots x ~25 s at 1600x900/512
   samples on an L4, plus a minute for Blender to load the scene).
8. The log has `DEVICE OPTIX [...]`, one `T <name> <seconds>s` per shot and
   `RENDER_OK <count>`.

## jobs.json

See the header of `scripts/blender/render_jobs.py` for every key. Shots set
the camera, resolution, exposure, samples and the render visibility of named
collections (to switch between design options). `reveal_collections` forces
objects in those collections to render and be seen by the camera (for
example a ceiling hidden in the viewport). A real file is in
`references/example-ape-502.md`.

## Pitfalls

- OptiX denoiser: "Failed to create OptiX denoiser" on the VM. The script uses
  `cycles.denoiser = 'OPENIMAGEDENOISE'` with
  `denoising_input_passes = 'RGB_ALBEDO_NORMAL'`.
- Path guiding is CPU-only; the script turns `use_guiding` off on the GPU.
- Device setup: set `compute_device_type` to `OPTIX` (fallback `CUDA`), call
  `get_devices()`, enable only devices of that type (leaving the CPU device
  on slows the render), then `scene.cycles.device = 'GPU'`.
- Without `--python-exit-code 1`, a Python error in the render script still
  exits 0 and the job looks successful.
- Headless Blender needs `libxi6 libxkbcommon0 libxrender1 libsm6 libgl1 libegl1`
  (installed by `setup_blender.py`).
- `collection.all_objects` yielded `None` in background mode in a local test;
  the script walks `objects` and `children` instead.
- Release URL pattern:
  `https://download.blender.org/release/Blender<major.minor>/blender-<version>-linux-x64.tar.xz`.
