# AI slop catalog

"AI slop" here means work that reads as produced by a generator with default
settings: generic, interchangeable, frictionless, with no trace of a specific
person's taste, history or decisions. Recruiters, clients and other devs now
spot it fast and discount everything near it, so it is a defect even when the
person made it by hand.

## How to use this catalog (calibration first)

1. **One tell is not a verdict.** Inter, a dark theme or a gradient alone prove
   nothing. Slop is a **cluster**: count tells per area and look for the
   pattern "every choice is the default choice".
2. **Report the evidence, not the vibe.** Every slop finding names the exact
   element (section, line, screenshot region) and the tell it matches.
3. **Separate two claims:** "looks AI-made" (perception, which is what costs
   the person) and "is generic" (quality). Both are reported; neither needs
   proof of how it was actually made. Never accuse the person of using AI.
4. **Name the human alternative.** For each tell, say what a specific,
   authored version would look like for *this* person.
5. **Slop meter** (0–10, report with the top 3 tells that drove it):
   - 0–2: clearly authored; choices you could only explain by knowing the person.
   - 3–4: a few defaults, but a point of view survives.
   - 5–6: template feel; swap the name and it could be anyone's.
   - 7–8: most choices are generator defaults; reads as AI-assisted output.
   - 9–10: indistinguishable from a one-prompt generation.

## Visual tells (landing pages and design files)

- Purple/indigo/violet-to-blue or pink gradients, especially as gradient text
  in the hero headline.
- Blurred glowing orbs, aurora or mesh-gradient blobs behind the hero.
- Dark navy/near-black background + neon accent glow on cards and buttons.
- Glassmorphism cards (translucent, blurred, 1px light border) everywhere.
- Animated dot/grid/beam backgrounds, spotlight-follows-cursor, shimmering
  borders, "meteors", particle fields (stock effects from component kits).
- Bento grid of equal-weight tiles with no hierarchy and no real content.
- Three (or six) identical feature cards: icon in a rounded square + bold
  title + two-line blurb. Lucide/Heroicons line icons as the only imagery.
- Default component-library look: same radius on everything (`rounded-2xl`),
  same soft shadow, same spacing scale, no deviation anywhere.
- Inter / Geist / system sans for everything, one weight jump, no typographic
  idea; or a random "display" font used only in the hero.
- Perfectly centered, perfectly symmetrical sections stacked one after another
  (hero → about → skills → projects → contact) with identical rhythm.
- Tech logo marquee / "tech stack" logo soup with 20+ logos.
- "Available for work" green pulsing dot badge; "Open to opportunities" pill.
- Typewriter effect cycling job titles; "Hi, I'm X 👋" hero.
- Emoji as section icons or bullet points (🚀 ✨ 💡 🔥).
- Sparkle ✦ icons, "magic" wand, AI-purple accents on non-AI work.
- Scroll-triggered fade-up on every single element, same duration and easing.
- Mockups of projects as floating tilted device frames with no real content
  visible inside.

## Imagery tells

- AI-generated portrait: waxy or airbrushed skin, odd ears/teeth/hands,
  inconsistent lighting between face and background, melted background text,
  asymmetric glasses or earrings, hair dissolving into background.
- 3D clay/isometric illustrations or "abstract 3D shapes" with no relation to
  the content.
- Stock "developer at laptop with code reflected in glasses" imagery.
- Project thumbnails that are generic gradients or AI renders instead of real
  screenshots of the work.

## Copy tells (English)

- Buzzwords: passionate, crafting, seamless, cutting-edge, innovative,
  leverage, robust, scalable (as an adjective of the person), elevate,
  empower, unlock, delve, tapestry, realm, journey, pixel-perfect,
  end-to-end, results-driven, detail-oriented, dynamic, synergy, holistic,
  game-changer, world-class, state-of-the-art, next-level.
- Stock lines: "I turn ideas into reality", "crafting digital experiences",
  "bridging the gap between design and code", "building the future of the
  web", "where code meets creativity", "let's build something amazing
  together", "in today's fast-paced digital world".
- Structures: "not just X, but Y"; "Whether you're a … or a …, I …";
  rule-of-three triads in every sentence ("fast, accessible and beautiful");
  em dash used as the default connector; bold lead-in labels
  ("**Scalability:** …") on every bullet; colon-headed fragments; every
  bullet the same length and grammatical shape; Title Case Headings
  Everywhere; rhetorical question headings ("Why work with me?").
- Empty superlatives with no object: "high-quality solutions", "exceptional
  results", "meaningful impact".
- Claims with no subject matter: you finish reading and cannot say what the
  person actually built.

## Copy tells (Portuguese)

- "Apaixonado por tecnologia", "transformar ideias em realidade",
  "soluções inovadoras", "experiências digitais", "entregar valor",
  "agregar valor", "focado em resultados", "proativo", "em constante
  aprendizado", "fora da caixa", "alavancar", "robusto", "escalável",
  "de ponta a ponta", "sinergia", "jornada", "mergulhar fundo",
  "no mundo cada vez mais digital", "vamos construir algo incrível juntos".
- Literal English calques: "eu crio experiências", "impulsionar",
  "desbloquear o potencial", "elevar o nível".
- Same structural tells as English, especially em dashes and triads.

## CV tells

- Every bullet opens with a power verb from the same list (Spearheaded,
  Orchestrated, Leveraged, Architected, Championed / Liderei, Orquestrei,
  Otimizei, Impulsionei) followed by "resulting in X%".
- Suspiciously round or uniform metrics (30%, 40%, 50% everywhere), metrics
  with no baseline or that cannot be true for the role's scope (junior
  "increased company revenue by 200%").
- Generic summary paragraph that would fit any candidate at that level.
- Skills section with 30–60 technologies, all at the same weight, including
  ones the experience section never mentions.
- Responsibilities phrased as achievements but containing no specific system,
  user, scale or constraint.
- Perfectly parallel bullets across different jobs (same count, same length,
  same shape) — real careers are lumpy.
- Keyword stuffing for ATS that breaks reading flow.

## Site and code tells (live pages)

- Default framework favicon, default `<title>` or meta description like
  "Create Next App" / "Vite + React" / template name.
- Template leftovers: lorem ipsum, placeholder links (`href="#"`),
  "Project One", social icons that point to the platform home page.
- Class soup from a kit with unused sections still in the DOM.
- Contact form that goes nowhere; "Download CV" that 404s.
- Same project card copy repeated with only the title changed.

## What authored work looks like (the bar)

- At least one strong idea you would remember the next day (a layout, a
  typographic voice, an interaction, a way of telling the work) that comes
  from the person's actual history or taste.
- Specifics everywhere: names of systems, real constraints, numbers with
  context, decisions and trade-offs, what went wrong.
- Real artifacts: screenshots, diagrams, code, writing, photos the person took.
- A voice: sentences only this person would write; humor or opinion where it
  fits; Portuguese or English that sounds spoken by a human.
- Deviations from the grid, scale or palette that are deliberate and serve
  the content.
