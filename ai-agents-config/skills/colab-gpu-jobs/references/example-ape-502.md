# Example: apartment living-room options (2026-11-12)

The first real use of this skill: 4 furniture layout options of a living room,
each from 4 cameras, 16 Cycles renders on an L4 in about 7 minutes of render
time, 0.3 compute units. The scene belongs to the `apartamento-502` project;
these names exist only in that `.blend` and are here as a model, not as
defaults.

- Layout options are collections `Layout_Op1` .. `Layout_Op4`; each shot
  shows one and hides the others.
- Collections `Teto` (ceiling) and `Moldura gesso` (plaster cornice) are
  hidden in the viewport and must render: `reveal_collections`.
- Cameras: three landscape views and one portrait view that matches a phone
  photo of the room.

Generate `jobs.json` instead of writing 16 entries by hand:

```python
import json

ops = ["Layout_Op1", "Layout_Op2", "Layout_Op3", "Layout_Op4"]
views = [("Cam_Sala_Lateral", 1600, 900, "lateral"),
         ("Cam_Sala_Canto", 1600, 900, "canto"),
         ("Cam_Sala_Janela", 1600, 900, "janela"),
         ("Cam_Foto_Sala", 945, 1680, "foto")]
renders = []
for op in ops:
    tag = op.replace("Layout_", "").lower()          # op1 .. op4
    for cam, w, h, view in views:
        renders.append({"name": f"{tag}_{view}", "camera": cam, "width": w, "height": h,
                        "collections": {o: o == op for o in ops}})
spec = {"output_dir": "/content/out",
        "defaults": {"samples": 512, "adaptive_threshold": 0.01, "exposure": 1.1,
                     "view_transform": "AgX"},
        "reveal_collections": ["Teto", "Moldura gesso"],
        "renders": renders}
json.dump(spec, open("jobs.json", "w"), indent=1)
```

Rendering only option 2 again: append its shot names after `jobs.json` in the
start command (`op2_lateral op2_canto op2_janela op2_foto`).
