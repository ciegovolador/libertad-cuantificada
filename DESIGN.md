# Design System — libertad cuantificada

## Product Context
- **What this is:** a formally-proved math/physics theory (quantified freedom for
  coupled two-player dynamical systems), published as a rigorous LaTeX-style paper,
  a partial Coq formalization, five interactive web labs, and a forthcoming narrative
  popular-science book series ("Libertad cuantificada y zapatos de goma").
- **Who it's for:** researchers reading the paper, curious non-specialists using the
  labs and eventually the book — explicitly including readers with zero math
  background ("mi mamá, mi abuela").
- **Space/industry:** academic publishing + explorable-explanations / popsci
  (adjacent to 3blue1brown, Distill.pub, Explorable Explanations).
- **Project type:** hybrid — static academic PDF/HTML + interactive vanilla-JS labs
  + (future) print book.

## Two Registers, One Brand
This project deliberately runs **two visual registers**, like a company's legal page
vs. its marketing site — different tone, same underlying quality bar, so that landing
on either one first makes you want to see the other:

- **El paper (rigor / "legal"):** `manuscript/paper.md` → `artifacts/paper.pdf` /
  `artifacts/web/paper.html`. **Left untouched by this design system** — its existing
  KaTeX/serif-math typesetting already reads like a well-typeset math book, which is
  exactly the point. Do not restyle it to match the labs.
- **Labs + book (the "fun" side / marketing):** `artifacts/web/*-lab.html` and the
  eventual printed chapters. **This is what the rest of this document governs.**

The two registers share one thing: the same warm palette family (paper uses it
sparingly — one rust accent for links/emphasis in its own existing styling; the labs
and book use it richly, per the palette below).

## Aesthetic Direction
- **Direction:** Chaco-grounded editorial warmth — not a generic math-explainer blue
  (3blue1brown, Distill.pub default to cool blues), not a SaaS product palette.
- **Decoration level:** intentional — a real 3-accent color system (plus one
  verdict-only green) and one optional, very-low-opacity woven texture; never
  expressive/decorative-for-its-own-sake.
- **Mood:** the feel of a well-loved paper notebook that happens to run live
  simulations — warm, textured, tactile, never cold or corporate.
- **Source:** grounded in Gran Chaco wichí/qom textile tradition, not invented —
  crudo (raw chaguar-fiber off-white), natural bark dyes (rust/brown), palo-santo-leaf
  yellow, and the saturated blue wichí weavers adopted once acrylics became available.
  See research notes: Comunidades wichí (chaguar craft), Aurea Fibras Nativas (qom).

## Typography
- **Display/Hero:** Fraunces — variable serif with ink-trap warmth, evokes handcraft
  without being a costume; used for `<h1>`/`<h2>` and hero copy in labs and book pages.
- **Body/UI:** DM Sans — replaces the current generic `-apple-system,BlinkMacSystemFont,
  "Segoe UI",Roboto,Helvetica,Arial,sans-serif` stack in the lab HTML files. That
  stack is a real slop signal (system-ui as primary = "gave up on typography");
  DM Sans is warm, geometric-but-not-cold, pairs cleanly with Fraunces.
- **Loading:** Google Fonts — `Fraunces:ital,opsz,wght@0,9..144,400;0,9..144,600;
  0,9..144,700;1,9..144,500` + `DM+Sans:wght@400;500;700`.
- **Scale:** hero 2.2–2.6rem, section h2 1.5–1.6rem, body 1rem/1.6 line-height, small
  print/notes 0.82–0.85rem — matches what the labs already use structurally; only
  the font-family changes, not the scale.

## Color
- **Approach:** restrained-to-balanced — 3 named accents plus a verdict-only green,
  each with a meaning, not decoration.
- **Crudo (base):** `#fbfaf7` light / `#15130f` dark — already shipped across all
  labs, unchanged. Reads as raw chaguar fiber.
- **Rust — primary accent:** `#8a3b2f` light / `#e0a08a` dark — already shipped as the
  single accent in all labs. Reads as natural bark dye. Use for: primary buttons,
  links, the "escape / Reina Roja" regime indicator.
- **Ochre — secondary accent:** `#c9962e` light / `#e0bb6a` dark. Reads as
  palo-santo yellow. Use for: warning-adjacent states, secondary emphasis, and
  cycle-threshold markers (e.g. the dashed canvas lines in `reglas-lab.html` and
  `continuacion-lab.html`).
- **Wichí blue — tertiary accent:** `#2f5d8a` light / `#8ab0d8` dark. The
  saturated blue wichí weavers specifically adopted as accent once acrylics arrived —
  the one deliberately "un-earthy" color in the system, used sparingly. Use for: the
  "ciclo exacto / cycle" regime indicator, tertiary UI accents.
- **Verdict green — verdict-only state color:** `#6ec66e` light and dark, paired
  with `--verdict-converge-soft`. Reads as "stable/good" without qualification. Use
  for: the "convergente / stable" verdict banner (`.verdict.converge` /
  `--verdict-converge`). Not a general accent — reserved for the converge verdict
  state so its meaning never competes with the three aesthetic accents.
- **Soft variants:** each accent gets a `-soft` background pairing (e.g. `--rust-soft:
  #f4e6e1` light / `#3a2620` dark) for pill/badge backgrounds — pattern already
  established in `meta-lab.html`'s `.verdict` classes, extend it to all 3 accents.
- **Neutrals:** `--ink` (#1a1a1a / #eae6dd), `--muted` (#6b6255 / #a39c8c), `--rule`
  (#e3e1da / #332f27), `--code-bg`/`--panel` — all already shipped, unchanged.
- **Dark mode:** existing `[data-theme="dark"]` CSS-variable pattern from
  `ac-lab.html`, unchanged — desaturate/lighten rust and extend the same treatment to
  ochre and wichí-blue (values above already computed for dark).

**Why the regime colors, concretely:** the labs color-code qualitative regimes
(convergente/ciclo/escape in `reglas-lab.html` and `continuacion-lab.html`;
Zenón/cinta/Reina Roja/ayuda in `meta-lab.html`) but originally only had rust, so every
regime looked the same color. The shipped mapping — rust=escape/Reina Roja, wichí-blue=
ciclo exacto, verdict-green=convergente/stable, ochre=warning/secondary/cycle-marker —
gives each qualitative destiny in Corolario 1 and Definición 9 its own color,
consistently, across every lab that needs it. (2026-07-31: the converge state ships as
a verdict-only green, `#6ec66e`, not wichí-blue; this document records what ships.)

Accessibility note (2026-07-31): `#6ec66e` fails WCAG AA as text on its light soft
background (`#e8f5e8`, 1.84:1), so verdict *text* uses a darker green `--verdict-converge-text`
(`#2e7d32` in light mode, 4.56:1; `#6ec66e` in dark mode, 8.74:1). The bright green stays
as the accent for non-text marks (dots, bars).

## Texture
- **Treatment:** optional, very-low-opacity (~3%) diagonal cross-hatch on `--panel`
  backgrounds, evoking woven chaguar fiber — never literal/costume-y, never on body
  text backgrounds (readability first).
- **Where:** large panel/card backgrounds only (e.g. a lab's main content card), not
  small UI elements, not text containers.

## Spacing
- **Base unit:** 4px (matches existing lab CSS: `.6rem`/`.8rem`/`1.2rem` gaps).
- **Density:** comfortable — unchanged from the shipped labs' existing `padding:
  1.1rem 1.2rem` card pattern.
- **Scale:** unchanged from what's shipped; this document governs color/type, not a
  spacing rewrite.

## Layout
- **Approach:** grid-disciplined, single-column-with-sidebar-canvas pattern already
  established across the labs (`.wrap { max-width: ~980-1040px }`, controls row,
  canvas, readout grid). This document does not change layout — only fonts/colors.
- **Border radius:** unchanged — 6-10px on cards/buttons, 999px on pills, matches
  what's shipped.

## Motion
- **Approach:** minimal-functional, unchanged — the labs' existing `setTimeout`-driven
  simulation loops and CSS transitions are not in scope for this design system.

## What This Document Does NOT Cover
- `manuscript/paper.md` / `artifacts/paper.pdf` / `artifacts/web/paper.html`'s own
  typesetting — deliberately left as-is (see "Two Registers" above).
- Coq-in-browser pages (`artifacts/web/coq/`) — utility/tool UI, not a marketing
  surface; out of scope.
- Layout/spacing/motion — unchanged from what's already shipped; only typography and
  the 3-accent color system are new.

## Decisions Log
| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-07-11 | Two-register system: paper untouched, labs+book get new identity | User: "like a company, marketing the fun stuff and legal the boring stuff" |
| 2026-07-11 | Chaco/wichí-qom sourced palette (crudo/rust/ochre/wichí-blue) instead of inventing colors or converging to 3blue1brown-style blue | Grounds the labs' already-shipped accidental palette in something real; differentiates from category convention (math-explainer sites default to blue) |
| 2026-07-11 | Fraunces (display) + DM Sans (body) replacing `-apple-system` stack | Existing font stack is a slop signal; Fraunces/DM Sans pairs warmth with real typographic craft |
| 2026-07-11 | 3-accent system (rust/ochre/wichí-blue) mapped to regime indicators | Labs already color-code qualitative regimes (Corolario 1, Definición 9) but only had 1 accent available |
| 2026-07-12 | Portada moved to `artifacts/web/index.html` (paper moved to `paper.html`); portada is governed by this design system as part of the "fun" register | User: "make it the home page" — the entry point, not the paper, should be what `/` serves |
| 2026-07-12 | Portada hero de-centered, three-door emoji-icon grid replaced with an asymmetric single-CTA + secondary-links layout | User: "look like slop" — centered hero + 3 equal icon-cards is the AI-slop feature-grid pattern (blacklist #2, #4, #7) |
| 2026-07-31 | Bless the shipped verdict green (`#6ec66e`) as a verdict-only 4th color for converge/stable; ochre reassigned to warning/secondary/cycle-marker; wichí-blue is the cycle regime indicator | Web audit found shipped `.verdict.converge` used green (outside the 3-accent system) and ochre unused for regimes; user chose to amend the doc rather than re-map the code, since green reads unambiguously as "stable" |
| 2026-07-31 | Verdict text gets `--verdict-converge-text` (`#2e7d32` light / `#6ec66e` dark) for WCAG AA; bright green stays for non-text marks | A11y pass: `#6ec66e` text on `#e8f5e8` is 1.84:1, fails 4.5:1; dark text-green passes at 4.56:1 |
| 2026-07-31 | Interactive controls get 44px minimum touch targets: `button.act`, `.preset`, `.seq-btn`, `.step-btn`, `#theme-toggle`, nav `.arrow` | WCAG 2.5.5/2.5.8: 44px is the reachability floor; labs set padding but not height, so min-height composes without clashing |
| 2026-07-31 | Canvas-less browsers get a visible `.canvas-fallback` ("Este laboratorio necesita un navegador con soporte de canvas 2D") and every `getContext('2d')` null-guards; silent blank-canvas fail closed | Progressive enhancement: canvas is the core mechanic, but a hard blank screen gives zero feedback; the fallback states the dependency and stops the script cleanly |
| 2026-07-31 | Animating labs (meta, reglas, continuacion, ac, ac-blando) honor `prefers-reduced-motion: reduce` by stepping synchronously to the final state | WCAG 2.3.3: animation can trigger vestibular harm; the content result (the figure) is still delivered, only the tween is skipped |
| 2026-07-31 | Narrow screens get a responsive baseline: body padding, `h1` scale, `.tabs` wrap, full-width range sliders, 2-col `.readout` under 640px | `input[type=range]` and tab rows were the worst offenders on mobile; wrap beats horizontal scroll for both |
| 2026-08-28 | Verdict text gets `--verdict-escape-text` (`#8a3b2f` light / `#e0a08a` dark) for WCAG AA — the same fix already applied to converge-green in 2026-07-31, missed for escape | Web polish audit found `.verdict.escape`/`.warning-banner`/`.seq-btn.danger:hover` all used `--verdict-escape` directly as text/border color: `#e0a08a` on its own `-soft` background is 1.80:1 in light mode (fails both the 4.5:1 text and 3:1 non-text thresholds); `#8a3b2f` gives 6.28:1. Dark mode was already fine (6.47:1), so `--verdict-escape-text` just equals `--verdict-escape` there. Fixed in `site.css` (all 3 root blocks) and every lab/`index.html` still carrying its own embedded copy of the tokens (`index.html` doesn't `<link>` `site.css` — duplicates the variables locally) |
