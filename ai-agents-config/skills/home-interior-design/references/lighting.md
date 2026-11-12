# Lighting

Tags and sources: `sources.md`.

## Brazilian standard: NBR 15575-1

Brazil **does** set residential lighting levels. NBR 5413 was replaced for
workplaces by NBR ISO/CIE 8995-1, but its residential values live on in
NBR 15575-1 (the CBIC guide says 15575 reproduces 5413 here).

**Artificial lighting, general level** [standard, NBR 15575-1 Annex E
Table E.5 = CBIC Table 45, printed p. 175 = PDF p. 177; criterion 13.3.1]:

| Room | Minimum (mandatory) | Intermediate | Superior |
| --- | --- | --- | --- |
| Living, bedroom, bathroom, laundry | 100 lx | 150 lx | 200 lx |
| Kitchen | ≥ 200 lx | ≥ 300 lx | ≥ 400 lx |
| Corridor or stair inside the unit | ≥ 100 lx | ≥ 150 lx | ≥ 200 lx |

**Daylight only** (Table E.3 = CBIC Table 43, printed p. 174 = PDF p. 176):
living, bedroom, kitchen/copa, laundry, bathroom, internal corridor
≥ 60 / ≥ 90 / ≥ 120 lx (M / I / S). Light ceilings and walls and large
glazing help, but large ordinary glazing also lets in heat.

**Target rule:** mandatory as the floor, intermediate as the default, superior
only through dimmable layers; task lighting on top.

## Task and room ranges (IES)

[guideline, IES values via Penn State EGEE 102; footcandles × 10.76 = lux,
rounded]

| Use | lx |
| --- | --- |
| Living room, bedroom (general) | ~110–215 |
| Kitchen general | ~320–430 |
| Kitchen task (counters) | ~540–1080 |
| Bathroom; reading | ~215–540 |
| Dining | ~320–430 |
| Hallway | ~55–215 |

Desk or reading spot: task light around 300–500 lx with lower light around
it, never a bright spot in a dark room [guideline, task/surroundings pairing
from O Setor Elétrico].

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

- 2700–3000 K in living rooms and bedrooms; cooler light is acceptable in
  kitchen, laundry and work areas [rule of thumb, Sienge; videos: Reynard
  Lowell ×3; Maurício Arruda (~3000 K cozy, ~6000 K only where precision
  matters)]. Avoid 6500 K in living areas.
- Make-up mirror: ~4500 K [practitioner, video: Maurício Arruda].
- Decorative filament LEDs: low power (≤ 2 W) to avoid glare [practitioner,
  video: Maurício Arruda].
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
- 500 lx for dining "per NBR 5413" (Engenharia360 blog) contradicts the
  NBR 15575 table; lowest tier, do not use.

## To verify

- A colour rendering (CRI/IRC) threshold such as "≥ 90 at mirrors, kitchen
  and art" (no opened source yet; the Interlight video only says common LEDs
  around IRC 80 render reds poorly and explains the R9 index).
- Whether the published NBR 15575-1:2021 keeps the Table E.5 values (the 2021
  draft only renumbers it to E.3).
