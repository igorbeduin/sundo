# Verified UI rules

Each sourced rule was checked against the current text of its source on
2026-11-11, then re-checked by three independent agent reviewers and a fresh
final reviewer (blind-council). Lines marked
**House convention** are the owner's defaults and have no external source.

Rules marked **[WCAG]** are accessibility minimums (Level A or AA unless stated):
a project's `DESIGN.md` can override any other rule here, but not these.

`frontend-design` already covers aesthetic direction, AI-default looks, copywriting
and the plan → review → build process; those are not repeated here.

## Page structure

- **[WCAG] Do** set the page language on `<html lang="…">` (for example `pt-BR`).
  Source: SC 3.1.1 Language of Page (A), https://www.w3.org/WAI/WCAG22/Understanding/language-of-page.html
- **[WCAG] Do** mark up structure with real headings (`<h1>`–`<h6>` in order) and
  landmarks (`<header>`, `<nav>`, `<main>`, `<footer>`), not styled `div`s.
  Source: SC 1.3.1 Info and Relationships (A),
  https://www.w3.org/WAI/WCAG22/Understanding/info-and-relationships.html

## Typography

- **Do** keep body text between 45 and 75 characters per line; 66 is "widely
  regarded as ideal". In multi-column layouts aim for 40–50.
  Source: Richard Rutter, *The Elements of Typographic Style Applied to the Web*, 2.1.2,
  https://webtypography.net/2.1.2
- **[WCAG] Do** keep text from being clipped or overlapping when a user sets line
  height to 1.5× the font size, paragraph spacing to 2×, letter spacing to 0.12×
  and word spacing to 0.16× (SC 1.4.12 Text Spacing, AA; failure F104). Fixed
  heights and `overflow: hidden` on text containers are the usual cause.
  Source: https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html
- **Do** use no more than 3 type sizes on a screen and at most 2 large elements;
  give header, subheader and body distinct treatments.
  Source: Kelley Gordon, NN/g, "Visual Hierarchy in UX: Definition" (2021),
  https://www.nngroup.com/articles/visual-hierarchy-ux-definition/
- **Do** make type scales fluid by defining one scale for a small screen, one for a
  large screen, and interpolating between them by viewport width (Utopia's example:
  ratio 1.2 at 320 px to 1.333 at 1500 px).
  Source: James Gilyead, Utopia, "Designing with fluid type scales" (2020),
  https://utopia.fyi/blog/designing-with-fluid-type-scales/
- **House convention:** when interpolating with `clamp()`, include a `rem` term next
  to the viewport unit so text still grows with browser zoom.

## Color and contrast

- **[WCAG] Do** give text a contrast ratio of at least 4.5:1, or 3:1 for large text
  (at least 18 pt, or 14 pt bold; WCAG's note gives about 24 px and 18.5 px).
  Source: SC 1.4.3, https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html
- **[WCAG] Do** give input borders, toggles, icons that carry meaning, state
  indicators and chart lines or series at least 3:1 contrast against adjacent
  colors. Exempt: inactive (disabled) controls, and graphics whose information is
  also given by labels or values.
  Source: SC 1.4.11 Non-text Contrast,
  https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
- **[WCAG] Avoid** using color as the only visual means of conveying information,
  indicating an action or distinguishing an element (add text, an icon or a
  pattern). NN/g makes the same point for hierarchy.
  Sources: SC 1.4.1 Use of Color, https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html ;
  Kelley Gordon, NN/g (2021), link above.
- **Do** define colors in OKLCH when building scales: `L` is perceived lightness
  (0 black to 1 white), `C` is chroma, `H` is hue (0–360). Derive states with
  relative color syntax, for example a 10% darker hover:
  `oklch(from var(--accent) calc(l - 0.1) c h)`.
  **Avoid** assuming OKLCH lightness alone guarantees contrast: the article's
  changelog says "Developers should use APCA to detect contrast. Just OKLCH is not
  enough." **House convention:** verify every text/background pair against the
  WCAG 2.x ratios above, which are the standard in force; APCA can be checked in
  addition. Some OKLCH values
  exist only on P3 displays, and per the article Chrome and Safari clip them; give
  an sRGB value first and put P3 values inside `@media (color-gamut: p3)`.
  Source: Andrey Sitnik and Travis Turner, Evil Martians, "OKLCH in CSS: why we
  moved from RGB and HSL", https://evilmartians.com/chronicles/oklch-in-css-why-quit-rgb-hsl
- **Do** make darker variants by lowering brightness and raising saturation, and
  lighter variants by raising brightness and lowering saturation.
  Source: Erik D. Kennedy, "Color in UI Design: A (Practical) Framework" (updated 2024),
  https://www.learnui.design/blog/color-in-ui-design-a-practical-framework.html
- **Do**, in common, uncomplicated designs, limit color use to 2 primary and 2
  secondary colors.
  Source: Kelley Gordon, NN/g (2021), link above.
  **House convention:** status colors and chart series in dashboards are outside
  this limit, but each still needs a label or pattern, not color alone.
- **Do** use one light source for every shadow on the page, stack several soft
  shadows instead of one, and tint shadows with the background hue instead of black.
  Higher elements get larger offset and blur.
  Source: Josh W. Comeau, "Designing Beautiful Shadows in CSS" (2021, updated 2026),
  https://www.joshwcomeau.com/css/designing-shadows/

## Layout and spacing

- **Do** put space between siblings only (`.stack > * + *`), so no component
  carries leftover outer margin.
  Source: Heydon Pickering and Andy Bell, *Every Layout*, "The Stack",
  https://every-layout.dev/layouts/stack/
  **House convention:** in flex and grid containers, `gap` does the same job.
- **Do** group related items by proximity first; add a border or background
  container only when proximity is not enough.
  Source: Kelley Gordon, NN/g (2021), link above.
- **[WCAG] Do** make content reflow at 320 CSS px wide without scrolling in two
  directions. Data tables, maps and similar two-dimensional content are the
  exception.
  Source: SC 1.4.10 Reflow, https://www.w3.org/WAI/WCAG22/Understanding/reflow.html
- **Do** use container queries for components reused in places of different width:
  declare `container-type: inline-size` on a wrapper (an element cannot query its
  own size) and size internals with `cqi`/`cqw` when needed.
  Source: Ahmad Shadeed, "An Interactive Guide to CSS Container Queries" (2024),
  https://ishadeed.com/article/css-container-query-guide/
- **Do** check new layouts against the Defensive CSS catalogue of failure modes,
  for example flexbox wrapping, minimum content size in flexbox and grid, long
  content, image distortion, image maximum width, scrollbar gutter, auto-fit vs
  auto-fill, text over image and input zoom on iOS Safari.
  Source: Ahmad Shadeed, https://defensivecss.dev/tips/ (25 tips; read each tip
  for the fix).
- **House convention:** pick one spacing scale per project, record it in `DESIGN.md`
  and use only its values.

## Motion

- **Do** give every animation a purpose and think about how often the user will see
  it. **Avoid** animating actions started from the keyboard.
  Source: Emil Kowalski, "You Don't Need Animations", https://emilkowal.ski/ui/you-dont-need-animations
- **Do** keep UI animations usually shorter than 300 ms, use `ease-out` for
  responsive feedback, prefer animating `transform` and `opacity`, keep animations
  interruptible, and respect users who do not want motion.
  Source: Emil Kowalski, "Great Animations", https://emilkowal.ski/ui/great-animations
- **Do** use `ease-out` for elements entering (for example a modal appearing) and
  `ease-in` for elements leaving the viewport. **Avoid** animating `height` and other
  layout properties; they are expensive. Under
  `@media (prefers-reduced-motion: reduce)`, set `transition: none` or replace
  movement with an instant change.
  Source: Josh W. Comeau, "An Interactive Guide to CSS Transitions" (2021, updated 2026),
  https://www.joshwcomeau.com/animation/css-transitions/
- **[WCAG] Do** give a pause, stop or hide control to anything that moves, blinks
  or scrolls on its own for more than 5 seconds alongside other content (carousels,
  auto-playing video, looping backgrounds), and to auto-updating content.
  Source: SC 2.2.2 Pause, Stop, Hide (A),
  https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html

## Tables and dense screens

The next three rules come from Page Laubheimer, NN/g, "Data Tables: Four Major
User Tasks" (2022), https://www.nngroup.com/articles/data-tables/

- **Do** design tables for four tasks: find records that fit criteria, compare
  data, view/edit/add a single row, act on records. Make filters discoverable and
  sorting easy.
- **Do** make the first column a human-readable record identifier, and freeze
  header rows and columns when the table is larger than the screen (see the
  focus-not-obscured rule below).
- **Do** edit in place only in narrow tables; otherwise open the record in a
  non-modal side panel.
- **Do** right-align numbers in columns that are compared, use `<th>` with `scope`
  and a `<caption>`. **Avoid** tables for page layout.
  Source: GOV.UK Design System, Table, https://design-system.service.gov.uk/components/table/
- **Do** use `font-variant-numeric: tabular-nums` in numeric columns so digits have
  equal width and align.
  Source: MDN, `font-variant-numeric`,
  https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/font-variant-numeric
- **Do**, on mobile, lock the leftmost row-header column and keep column headers
  sticky. Group related data in accordions. Expect only about 2 columns of wordy
  data to fit legibly on a narrow screen.
  Source: Amy Schade, NN/g, "Mobile Tables: Comparisons and Other Data Tables" (2017),
  https://www.nngroup.com/articles/mobile-tables/

## Forms, controls and states

- **[WCAG] Do** give every control an accessible name and the right role and state;
  a `div` or `span` acting as a control without a role fails (F59). Icon-only
  buttons need an accessible name.
  **Do** prefer native elements (`<button>`, `<a href>`, `<input>`, `<select>`,
  `<dialog>`): standard HTML controls already meet this criterion.
  Source: SC 4.1.2 Name, Role, Value (A), https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html
- **[WCAG] Do** make all functionality operable from the keyboard.
  Source: SC 2.1.1 Keyboard (A), https://www.w3.org/WAI/WCAG22/Understanding/keyboard.html
  **House convention:** dialogs, lightboxes, menus and side panels open and close by
  keyboard (Escape closes), move focus inside when they open and return it to the
  trigger when they close.
- **[WCAG] Do** provide a label or instructions wherever input is required; labels
  must stay available, so a placeholder alone is not enough.
  Source: SC 3.3.2 Labels or Instructions (A),
  https://www.w3.org/WAI/WCAG22/Understanding/labels-or-instructions.html
- **[WCAG] Do** identify an automatically detected input error and describe it to
  the user in text.
  Source: SC 3.3.1 Error Identification (A),
  https://www.w3.org/WAI/WCAG22/Understanding/error-identification.html
  **House convention:** show each error message next to its field.
- **[WCAG] Do** expose status messages (saved, published, n results, errors that do
  not move focus) to assistive technology, for example with `role="status"`, or
  `role="alert"` for urgent errors.
  Source: SC 4.1.3 Status Messages (AA), https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html
- **Do** keep users informed of system status, prevent errors before reporting
  them, and write error messages in plain language that say what went wrong and how
  to fix it.
  Source: Jakob Nielsen, NN/g, "10 Usability Heuristics for User Interface Design"
  (reviewed 2024), https://www.nngroup.com/articles/ten-usability-heuristics/

## Images and galleries

- **[WCAG] Do** give every content image a text alternative that says what it
  shows, taken from real content (title, caption, the owner's description), and
  mark decorative images so assistive technology ignores them (`alt=""`).
  Source: SC 1.1.1 Non-text Content, https://www.w3.org/WAI/WCAG22/Understanding/non-text-content.html
- **Do** serve several sizes of each content image with `srcset` (width
  descriptors) and `sizes`, keeping `src` as the fallback, so the browser picks the
  best one.
  Source: Katie Hempenius, web.dev, "Serve responsive images",
  https://web.dev/articles/serve-responsive-images
- **Do** add `width` and `height` attributes to every `<img>`.
- **Avoid** `loading="lazy"` on images in the initial viewport, especially the LCP
  image; use it only for images outside the initial viewport. Use
  `fetchpriority="high"` for the LCP image when it needs a boost.
  Source: web.dev, "Browser-level image lazy loading",
  https://web.dev/articles/browser-level-image-lazy-loading
- **Do** aim for the Core Web Vitals "good" thresholds at the 75th percentile:
  LCP within 2.5 s, INP at most 200 ms, CLS at most 0.1.
  Source: web.dev, "Web Vitals", https://web.dev/articles/vitals

## Focus and targets

- **[WCAG] Do** keep a visible focus indicator on every focusable element; removing
  the outline without a replacement fails SC 2.4.7 Focus Visible (AA; failure F78).
  Source: https://www.w3.org/WAI/WCAG22/Understanding/focus-visible.html
- **[WCAG] Do** give an author-styled focus indicator at least 3:1 contrast against
  adjacent colors.
  Source: SC 1.4.11 Non-text Contrast (AA), https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html
- **Do** style focus with `:focus-visible`; on mixed backgrounds use two colors, for
  example `outline: 3px solid black; box-shadow: 0 0 0 6px white;`.
  Source: Sara Soueidan (below).
- **[WCAG] Do** keep the focused element from being entirely hidden by sticky
  headers, sticky footers or non-modal panels, for example with `scroll-padding`
  equal to the sticky header's height.
  Source: SC 2.4.11 Focus Not Obscured (Minimum) (AA; technique C43),
  https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html
- **Do**, as a house target beyond AA, meet SC 2.4.13 Focus Appearance (AAA): an
  indicator at least as large as a 2 CSS px thick perimeter of the element, with
  3:1 contrast between its focused and unfocused states. A 2 px outline around the
  element is the simplest way to meet the size part.
  Source: Sara Soueidan, "A guide to designing accessible, WCAG-conformant focus
  indicators" (2021, updated 2023), https://sarasoueidan.com/blog/focus-indicators/
- **[WCAG] Do** make pointer targets at least 24 × 24 CSS px (SC 2.5.8, AA). Smaller
  targets pass only through the criterion's exceptions: spacing (a 24 CSS px
  diameter circle centered on the bounding box of each undersized target does not
  intersect another target or the circle of another undersized target), an
  equivalent control, inline
  targets in text, user-agent default controls, or essential presentation. Aim for
  44 × 44 CSS px (SC 2.5.5, AAA) where space allows.
  Sources: https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html ;
  https://www.w3.org/WAI/WCAG22/Understanding/target-size-enhanced.html

## Further reading (not text-verified)

These are well-known references the agents may cite, but their content was not
checked line by line. Do not quote numbers from them without opening the source.

- Adam Wathan and Steve Schoger, *Refactoring UI* (book), https://www.steveschoger.com/book/
- Heydon Pickering and Andy Bell, *Every Layout* (full book), https://every-layout.dev/
- Kevin Powell, "min(), max(), and clamp() are CSS magic!", https://www.youtube.com/watch?v=U9VF-4euyRo
- Kevin Powell, "Useful & Responsive Layouts, no Media Queries required", https://www.youtube.com/watch?v=p3_xN2Zp1TY
- Kevin Powell, "Subgrid & Container Queries change how we can create layouts", https://www.youtube.com/watch?v=Zddz_R1RnfM
