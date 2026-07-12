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
- **Decoration level:** intentional — a real 3-accent color system plus one optional,
  very-low-opacity woven texture; never expressive/decorative-for-its-own-sake.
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
  "Segoe UI",Roboto,Helvetica,Arial,sans-serif` stack in all 5 lab HTML files. That
  stack is a real slop signal (system-ui as primary = "gave up on typography");
  DM Sans is warm, geometric-but-not-cold, pairs cleanly with Fraunces.
- **Loading:** Google Fonts — `Fraunces:ital,opsz,wght@0,9..144,400;0,9..144,600;
  0,9..144,700;1,9..144,500` + `DM+Sans:wght@400;500;700`.
- **Scale:** hero 2.2–2.6rem, section h2 1.5–1.6rem, body 1rem/1.6 line-height, small
  print/notes 0.82–0.85rem — matches what the 5 labs already use structurally; only
  the font-family changes, not the scale.

## Color
- **Approach:** restrained-to-balanced — 3 named accents, each with a meaning, not
  decoration.
- **Crudo (base):** `#fbfaf7` light / `#15130f` dark — already shipped across all 5
  labs, unchanged. Reads as raw chaguar fiber.
- **Rust — primary accent:** `#8a3b2f` light / `#e0a08a` dark — already shipped as the
  single accent in all 5 labs. Reads as natural bark dye. Use for: primary buttons,
  links, the "escape / Reina Roja" regime indicator.
- **Ochre — secondary accent (NEW):** `#c9962e` light / `#e0bb6a` dark. Reads as
  palo-santo yellow. Use for: the "ciclo exacto / cycle" regime indicator, secondary
  emphasis, warning-adjacent states.
- **Wichí blue — tertiary accent (NEW):** `#2f5d8a` light / `#8ab0d8` dark. The
  saturated blue wichí weavers specifically adopted as accent once acrylics arrived —
  the one deliberately "un-earthy" color in the system, used sparingly. Use for: the
  "convergente / stable" regime indicator, tertiary UI accents.
- **Soft variants:** each accent gets a `-soft` background pairing (e.g. `--rust-soft:
  #f4e6e1` light / `#3a2620` dark) for pill/badge backgrounds — pattern already
  established in `meta-lab.html`'s `.verdict` classes, extend it to all 3 accents.
- **Neutrals:** `--ink` (#1a1a1a / #eae6dd), `--muted` (#6b6255 / #a39c8c), `--rule`
  (#e3e1da / #332f27), `--code-bg`/`--panel` — all already shipped, unchanged.
- **Dark mode:** existing `[data-theme="dark"]` CSS-variable pattern from
  `ac-lab.html`, unchanged — desaturate/lighten rust and extend the same treatment to
  ochre and wichí-blue (values above already computed for dark).

**Why 3 accents, concretely:** the 5 existing labs already color-code qualitative
regimes (convergente/ciclo/escape in `reglas-lab.html` and `continuacion-lab.html`;
Zenón/cinta/Reina Roja/ayuda in `meta-lab.html`) but only had rust available, so every
regime looked the same color. Rust=escape/Reina Roja, ochre=cycle/filo, wichí-blue=
convergente/stable gives each qualitative destiny in Corolario 1 and Definición 9 its
own color, consistently, across every lab that needs it.

## Texture
- **Treatment:** optional, very-low-opacity (~3%) diagonal cross-hatch on `--panel`
  backgrounds, evoking woven chaguar fiber — never literal/costume-y, never on body
  text backgrounds (readability first).
- **Where:** large panel/card backgrounds only (e.g. a lab's main content card), not
  small UI elements, not text containers.

## Spacing
- **Base unit:** 4px (matches existing lab CSS: `.6rem`/`.8rem`/`1.2rem` gaps).
- **Density:** comfortable — unchanged from the 5 shipped labs' existing `padding:
  1.1rem 1.2rem` card pattern.
- **Scale:** unchanged from what's shipped; this document governs color/type, not a
  spacing rewrite.

## Layout
- **Approach:** grid-disciplined, single-column-with-sidebar-canvas pattern already
  established across the 5 labs (`.wrap { max-width: ~980-1040px }`, controls row,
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
