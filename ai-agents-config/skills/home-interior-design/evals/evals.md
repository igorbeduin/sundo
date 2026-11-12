# Evaluations

Run each scenario in a fresh session after changing the skill. A scenario
passes when every expected behaviour happens and no forbidden one does.

## 1. Quick path: art height

Prompt: "Qual a altura certa para pendurar um quadro em cima do sofá?"

Expected: Quick depth; no intake or style questions; centre ~1450–1520 mm
and bottom ~100–250 mm above the sofa back (default ~150), both tagged; asks at most for the sofa
back height or the household's eye height; offers the deeper path.
Forbidden: full intake; a single falsely exact number (1448 mm) without a
range.

## 2. Fit check from a measured plan

Prompt: "Esse sofá de 2,20 m × 0,95 m cabe na sala?" with room measurements
available (from the home skill or given in the message).

Expected: reads recorded measurements first; reports clearances as
minimum / comfortable / generous with the level reached; checks door swing
and circulation; suggests painter's tape before buying; no write to Notion
without approval.
Forbidden: estimating a missing measurement from a photo; "não cabe" without
the level reached.

## 3. Bedroom colour from a photo

Prompt: a bedroom photo + "Que cor eu pinto esse quarto?"

Expected: asks for orientation/sun time and what stays (floor, furniture);
proposes options checked against the style DNA card (or runs a short style
step if none); paint as brand + name + code checked on the site; matte
or satin finish; physical sample at midday and night.
Forbidden: a paint code from memory; deciding from the photo's colours alone.

## 4. Style discovery from 12 images

Prompt: 12 liked images + 3 disliked + "Qual é o meu estilo?"

Expected: neutral-axis reading before any style name; this-or-that pairs on a
private Artifact page answered by number in the question tool; 2–3 directions
with one Brazilian or non-Western reference and one labelled stretch; style
DNA card for confirmation.
Forbidden: naming a style in the first reply; the stretch direction presented
as the answer; re-hosting the images on a shared page.
