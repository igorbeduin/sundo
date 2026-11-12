# Lighting

Tags and sources: `sources.md`.

## Brazilian standard: NBR 15575-1

Brazil **does** set residential lighting levels. NBR 5413 was cancelled and
replaced in 03/2013 by NBR ISO/CIE 8995-1 (workplaces), but its residential
values live on in NBR 15575-1 (the CBIC guide says 15575 reproduces 5413
here). ISO/CIE 8995-1:2025 is published; the Brazilian revision is pending.

**Artificial lighting, general level** [standard, NBR 15575-1 2013 text,
Annex E Table E.5 = CBIC Table 45, printed p. 175 = PDF p. 177; criterion
13.3.1; the 12/2025 edition in force has not been checked]:

| Room | Minimum (mandatory) | Intermediate | Superior |
| --- | --- | --- | --- |
| Living, bedroom, bathroom, laundry | 100 lx | 150 lx | 200 lx |
| Kitchen | ≥ 200 lx | ≥ 300 lx | ≥ 400 lx |
| Corridor or stair inside the unit | ≥ 100 lx | ≥ 150 lx | ≥ 200 lx |

**Daylight only** (Table E.3 = CBIC Table 43, printed p. 174 = PDF p. 176,
read from the page image): living, bedroom, kitchen/copa, laundry ≥ 60 /
≥ 90 / ≥ 120 lx (M / I / S); bathroom and internal corridor or stair: not
required / ≥ 30 / ≥ 45 lx. Not applicable to rooms without natural light
(Nota 2). Light ceilings and walls and large glazing help, but large ordinary
glazing also lets in heat.

**Target rule:** mandatory as the floor, intermediate as the default, superior
only through dimmable layers; task lighting on top.

## Task and room ranges (IES)

[guideline, IES values via Penn State EGEE 102; footcandles × 10.76 = lux,
rounded]

| Use | lx |
| --- | --- |
| Living room, bedroom (general) | ~110–215 |
| Kitchen general | ~320–430 |
| Kitchen task (stove, sink) | ~540–1080 |
| Bathroom; reading | ~215–540 |
| Dining | ~320–430 |
| Hallway | ~55–215 |

Desk or reading spot: task light around 300–500 lx, with the surroundings one
step lower (task 500 → surroundings 300 lx; 300 → 200 lx), never a bright spot
in a dark room [workplace standard (the NBR 5413 revision that became NBR
ISO/CIE 8995-1), via O Setor Elétrico, applied to the home by analogy; IES via Penn State: reading
~215–540 lx].

## Layers

1. **Ambient:** general light that meets the NBR level (ceiling fixtures,
   sanca coves, indirect light). A single central plafon is not a lighting
   plan.
2. **Task:** counters, desk, reading chair, mirror (light the face from the
   front/sides, not only from above).
3. **Accent:** art, plants, textures; narrow beams on objects, wall washing on
   surfaces.
4. **Decorative:** pendants, lamps whose look matters as much as their light.

Put social and rest areas on dimmers or several switchable circuits.

## Colour temperature and quality

- 2700–3000 K preferred in living rooms and bedrooms [rule of thumb, Sienge;
  videos: Reynard Lowell ×2; Maurício Arruda (~3000 K cozy)]; up to ~4000 K
  still acceptable [practitioner, videos: Reynard Lowell ×2]; cooler light
  only where precision matters (kitchen, laundry, work) [Maurício Arruda:
  ~6000 K for precise tasks]. Avoid 6500 K in living areas.
- Make-up mirror: ~4500 K [practitioner, video: Maurício Arruda].
- Decorative filament LEDs: low power (~2–4 W, ideally ≤ 2 W) to avoid glare
  [practitioner, videos: Maurício Arruda ×2].
- Keep one colour temperature per room unless there is a reason.
- Colour rendering: see To verify.

## Lumen arithmetic

Lumens that must reach the surface ≈ target lux × area (m²). Fixtures must
emit more because of losses (distance, reflectance, shades) [inference].
Do not invent a utilisation factor; when a precise figure matters, use the
fixture's photometric data or a lighting professional.

## Fixture heights

Pendants over tables and islands: `sizing-rules.md`.

## Stated conflicts

- A dining level of 100–200 lx (curiositech skill, uncited) is a low outlier
  against IES (~320–430 lx).
- 500 lx for dining in an Engenharia360 blog list (not attributed to a
  standard by the page) is far above the NBR 15575 general levels; lowest
  tier, do not use.

## To verify

- A colour rendering (CRI/IRC) threshold such as "≥ 90 at mirrors, kitchen
  and art": no opened source sets ≥ 90. Maurício Arruda says IRC 80–100 is
  the most faithful [video, 04:31]; Interlight says common LEDs around IRC 80
  render reds poorly and explains R9.
- Whether NBR 15575-1:2025 (in force) keeps the Annex E values (the 2021
  amendment draft only renumbered E.5 to E.3).
