# Blender renders on Colab

Proven on 2026-11-12: Blender 5.2.0 LTS, NVIDIA L4, Cycles with OptiX.

## Measured

| What | Time / cost |
| :--- | :--- |
| Download + extract Blender 5.2.0 on the VM | ~26 s |
| `new` -> setup -> upload (0.8 MB packed `.blend`) -> job started | ~1.5 min |
| 1600x900, 512 samples, adaptive 0.01, OIDN, daylight interior | 21-29 s per image |
| Same at night (3 point/spot lights, emissive shades, translucent curtains) | 28-34 s per image |
| 945x1680 portrait | ~25 s by day, ~30 s at night |
| Scene load before the first shot | ~1 min |
| 9 images + setup in one session | ~10 min wall clock |
| 16 images, setup included | 0.3 compute units |
| L4 while assigned | ~1.94 compute units/hour |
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

## Variants in one `.blend`

For day/night, colour or material variants, keep one `.blend` and switch in a
custom render script (or a per-shot hook): tag objects with a custom property
(for example a role name) and swap their material per shot; tag emissive
materials with another custom property and set Emission Strength to 0 for day
shots, restoring it at night (emissive lamp shades otherwise glow by day).
Pick the cameras for a variant from a Workbench preview first: a camera that
does not see the swapped piece wastes a whole batch.

To split a batch across 2 sessions, give the script a shard argument
(`<part> <nparts>`, render shot i when i % nparts == part) or pass shot names
after `jobs.json`; see "Launching several sessions" in `colab-cli.md`.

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
- Flatpak Blender (local): it sees only `$HOME` unless given
  `--filesystem=<dir>` for each scratch dir outside it, and its `/tmp` is
  private (the Blender MCP `look` fails on files there). `--python <relative
  path>` resolves against `/app/blender`, so always pass an absolute path.
- Release URL pattern:
  `https://download.blender.org/release/Blender<major.minor>/blender-<version>-linux-x64.tar.xz`.

## Scene preparation lessons

Generic lessons from the 2026-11-12 interior renders (FreeCAD model ->
Blender -> Cycles on an L4). Check any change with a ~320 px local Cycles test
(~25 s on the laptop CPU at 48 samples) before sending a batch to Colab.

### Saving and packing

- New materials with zero users are dropped on save: set
  `mat.use_fake_user = True` when a script creates materials that are only
  assigned later (variants).
- Posters and art: draw them with PIL as PNGs, map them on a plane with
  explicit UVs (loop order bottom-left, bottom-right, top-right, top-left
  gives a normal toward the viewer when right x up equals the room-facing
  normal), then `bpy.ops.file.pack_all()` before saving the copy for Colab.

### Geometry

- Coplanar overlapping walls imported from FreeCAD render black strips in
  Cycles. Boolean-union the walls (exact solver) into one object; per-face
  materials survive when the slot order matches.
- Wall faces of a unioned wall mesh may sit a few mm inside the nominal room
  coordinates. An overlay panel (accent paint, wallpaper) placed at the
  nominal plane ended up inside the wall and was invisible in the renders:
  place overlays 2-5 mm in front of the measured face (`scene.ray_cast` from
  inside the room gives the real face position).
- Probe the real geometry with `scene.ray_cast` (furniture hidden) before
  placing furniture or curtain tracks near mouldings, reveals and door leaves.

### Materials and light

- Architectural glass: mix Transparent BSDF with Glossy by Fresnel (no
  refraction) and turn caustics off: about 3x faster interiors with daylight
  still correct.
- Dim rooms need 512 samples with adaptive threshold 0.01 to avoid blotches.
- Night look that reads as lamp light (AgX): world background strength
  ~0.015; point lights ~20 W (small table lamp), ~45 W (arc lamp or desk
  spot, 95 deg cone, blend 0.6), 50-70 W (paper lantern or floor globe), warm
  colour ~(1.0, 0.62, 0.32). Exposure 0.5 worked in a large light room; a small
  room with dark walls needed 0.8 at night and 1.3 by day (world 1.0).
- Emissive shades: strength ~0.4-0.6 and let the light inside do the
  lighting; 1.2 at exposure 0.8 rendered as a flat white disc.

### Soft furnishings and plants

- Cushions: a plain cube with Subdivision 2 becomes a ball. Instead, a bmesh
  cube, `subdivide_edges(cuts=4, use_grid_fill=True)`, thickness scaled by
  `max(0.08, 1 - 0.85 * e**3)` with `e = max(|2y|, |2z|)`, then Subdivision 1
  (render 2).
- Open linen curtains: one vertical strip mesh (2 rows of vertices) with
  `y = yc + 0.03 * sin(2 * pi * x / 0.065)`, smooth shading, material Mix
  (Principled roughness 0.9, sheen 0.5 + Translucent) factor 0.35. No
  Solidify needed.
- Plants: many flattened UV spheres (10x6 segments) placed with one matrix
  per leaf and merged into ONE mesh object per plant (34-70 leaves). Clamp
  each leaf tip inside the room (reflect the azimuth when it crosses a wall),
  or leaves poke through walls and windows.
- Bed dressing: a headboard must rise clearly above the pillows to read in an
  eye-level view; 50 cm standing shams on a 60 cm mattress hid a 110 cm
  headboard, 42 cm shams with a 120 cm headboard left ~15 cm visible.

### Cameras

- Photo-matched camera: solve pose and focal length from wall corners and
  wall-floor / wall-ceiling lines (Gauss-Newton with numpy in Blender's
  Python), then overlay the edges of a Workbench render on the photo to verify
  the geometry. This also validates model measurements against the photo.
