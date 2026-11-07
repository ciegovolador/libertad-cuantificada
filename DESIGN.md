# Design System — libertad cuantificada

## Product Context
- **What this is:** a mathematical framework with local, conditional results (quantified
  freedom for coupled two-player dynamical systems), published as a rigorous paper,
  a partial Coq formalization, a set of interactive web labs, and a forthcoming narrative
  popular-science book series, under the work's one title ("Libertad cuantificada y
  reglas de autómatas"; fixed by the author 2026-10-30, no subtitle).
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
- **Mono/Kicker:** JetBrains Mono — used for exhibition-register labels: the portada's
  kicker (`LA LIBERTAD COMO ACOPLAMIENTO`), the index title (`TRECE PARADAS · ÍNDICE`),
  and the stop numerals (`01..13`). Uppercase, `.18em` letter-spacing, `.72rem`.
- **Loading:** Google Fonts — `Fraunces:ital,opsz,wght@0,9..144,400;0,9..144,600;
  0,9..144,700;1,9..144,500` + `DM+Sans:wght@400;500;700` + `JetBrains+Mono:wght@400;500`.
- **Scale:** hero 2.2–2.6rem, section h2 1.5–1.6rem, body 1rem/1.6 line-height, small
  print/notes 0.82–0.85rem — matches what the labs already use structurally; only
  the font-family changes, not the scale.

## Color
- **Approach:** restrained-to-balanced — 3 named accents plus a verdict-only green,
  each with a meaning, not decoration.
- **Crudo (base):** `#fbfaf7` light / `#15130f` dark — already shipped across all
  labs, unchanged. Reads as raw chaguar fiber.
- **Rust — primary accent:** `#8a3b2f` light / `#e0a08a` dark — historically the
  single accent in all labs. Reads as natural bark dye. Use for: primary buttons,
  links, the "escape / Reina Roja" regime indicator. (2026-09-10: in dark mode the
  labs' *interactive* accent — buttons, kicker rule, active tabs — now follows the
  K3 lead and becomes monte green; barro `#e0a08a` is still what the escape/Regina
  Roja *regime indicator* (`--verdict-escape`) reads. Light `--accent` stays rust.)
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
- **Role tokens (editorial layer, 2026-09-08):** on top of the semantic accent
  tokens sit three *role* tokens — `--primary` / `--secondary` / `--tertiary`, each
  with `-ink` (text-on-solid) and `-soft` (background) variants — explicitly
  **swappable per theme**: roles carry the meaning, colors carry the dyestuff. The
  user-approved light/dark mapping (K2 claro / K3 oscuro, Exposición register):
  - **Light (K2):** `--primary` = barro rust `#8a3b2f` · `--secondary` = corteza brown
    `#6b4a2f` · `--tertiary` = monte green `#5a6b3d`.
  - **Dark (K3):** `--primary` = monte green `#a8b78c` · `--secondary` = barro
    `#e0a08a` · `--tertiary` = corteza brown `#c9a17e`.
  Each role's `-ink` is white in light mode (`#fff`) and its warm-dark complement in
  dark mode (`#141c0e`/`#2b120e`/`#241a10`); `-soft` pairs per accepted wireframe
  swatch (light: `#f4e6e1`/`#f2ece4`/`#eef1e6`; dark: `#252e1e`/`#3a2620`/`#31281f`).
  Importantly, **dark mode may assign a different color to a role than light does** —
  the K3 dark lead being monte green (not rust) is deliberate and approved. The
semantic tokens (`--accent`, `--ochre`, `--wichi`, verdicts) keep their regime
   meanings: the mapping (rust=escape/Reina Roja, wichí-blue=ciclo, verdict-green=stable,
   ochre=warning) still governs every qualitative indicator, so `--verdict-escape` and
   the other regime registers keep their colors in both themes. Only the *interactive*
   role relocates: in light, `--accent` is rust `#8a3b2f`; in dark it takes the K3 lead
   and becomes monte green `#a8b78c` (2026-09-10, user pass "dark mode with green in
   all labs") — lab kicker rules, active tabs, and primary buttons lead green in dark
   while escape still reads barro. Role tokens drive the *editorial* surface the same
   way — portada CTA, kicker, stop index numbers — so dark "leads" with a different
   dyestuff than light, in labs and portada alike. Colors
   sourced from the lab project's own Chaco palette language (barro/corteza/monte),
   matching the existing crudo/bark-dye grounding; no invented values.
- **Neutrals:** `--ink` (#1a1a1a / #eae6dd), `--muted` (#6b6255 / #a39c8c), `--rule`
  (#e3e1da / #332f27), `--code-bg`/`--panel` — all already shipped, unchanged.
- **Dark mode:** existing `[data-theme="dark"]` CSS-variable pattern from
  `ac-lab.html`, unchanged — desaturate/lighten rust and extend the same treatment to
  ochre and wichí-blue (values above already computed for dark). The labs' interactive
  accent is the single exception: monte green in dark since 2026-09-10 (see role-token
  note above).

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

Same pattern extended to ochre (2026-09-09): `--ochre` (`#c9962e` light) also doubles as a
canvas/data color everywhere, but the 2026-09-09 portada audit measured it at 2.8:1 on
caption text (`.card-ref .meta`, `.card-num::after` "visto", levenshtein `.result-value.warning`)
— so text now uses `--ochre-text` (`#7d6118` light, 5.6:1 on `--bg`; `#e0bb6a` in dark, same as
`--ochre`, already 10:1). `--ochre` itself is untouched as fill/stroke/warning. Guarded by
`test_text_role_tokens_meet_wcag_aa_on_light_bg` (all `-text` role tokens ≥4.5:1 on light `--bg`).

## Texture (aspirational — not yet implemented)
- **Treatment:** optional, very-low-opacity (~3%) diagonal cross-hatch on `--panel`
  backgrounds, evoking woven chaguar fiber — never literal/costume-y, never on body
  text backgrounds (readability first).
- **Where:** large panel/card backgrounds only (e.g. a lab's main content card), not
  small UI elements, not text containers.
- **Status:** no builder (`lab_theme.py`, any `build_*_lab.py`) currently applies a
  texture. If implemented, the CSS belongs in `REGISTER_CSS` (shared panel scope) and
  the guard `test_site_css_matches_css_theme_token_sets` would catch token drift but
  not the texture's visual presence — a manual visual check would be needed.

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

## Guard Coverage
Every invariant rule above has at least one automated test. When a future edit breaks
a rule, the relevant test fails — don't re-litigate the design principle, fix the code.

| Design rule | Guard test | What it catches |
|---|---|---|
| CSS_THEME token sets (light + dark) must ship in every lab and portada | `test_site_css_matches_css_theme_token_sets` | A builder dropped a token, or a lab forgot to link `site.css` |
| `site.css` nav rail is a verbatim copy of `lab_theme.NAV_CSS` | `test_site_css_nav_block_mirrors_nav_css` | Mirror drift — the most frequent historical failure mode (FINDING-004, 2026-09-10) |
| Fraunces + DM Sans font links present in every lab | `test_font_links_reference_fraunces_and_dm_sans` | A builder regressed to `-apple-system` or dropped the Google Fonts link |
| All labs use shared theme variables (no hardcoded hex for accent/verdict) | `test_all_labs_use_shared_theme_and_new_fonts` + `test_verdict_classes_use_css_vars_not_hardcoded_hex` | A lab hardcodes `#8a3b2f` instead of `var(--accent)`, breaking theme switches |
| `-text` role tokens ≥ 4.5:1 on light `--bg` | `test_text_role_tokens_meet_wcag_aa_on_light_bg` | Ochre/verdict text regresses below WCAG AA contrast |
| SW_VERSION is a quoted JS string literal | `test_sw_js_is_valid_javascript` | `build_sw.py` injects an unquoted hash → invalid JS → SW never installs |
| All 24 STATIC_ASSETS hashes match SW_VERSION | `test_sw_version_matches_current_assets` | A cached asset changed but SW wasn't regenerated |
| Nav route has exactly 7 stops, all unique, all with paper anchors | `test_route_has_seven_rail_stops_in_lab_order` + `test_route_slugs_unique` + `test_every_entry_has_nonempty_paper_anchor` | A stop was added/dropped/reordered without updating the nav |

**What's NOT guarded automatically:** the texture (aspirational), the portada's visual
layout (regenerated from `build_portada.py` + `lab_theme.py`, not snapshot-tested), and
font-rendering fidelity (depends on the reader's OS/browser). These need manual visual
checks during audits.

## Locked vs. Evolving
Some DESIGN.md rules are **invariant** — they define the identity and must not be
changed without explicit user approval. Others are **evolving** — they reflect the
current implementation and may shift as the project grows.

### Invariant (locked — do not change without user approval)
- **Two-register principle:** paper untouched; labs + book get the design system.
- **Chaco / wichí-qom sourcing:** palette grounded in real textile tradition, not invented.
- **3-accent system:** rust = escape/Reina Roja, wichí-blue = ciclo, ochre = warning/secondary.
- **Regime-color mapping:** each qualitative destiny in Corolario 1 / Definición 9 keeps its own accent, consistently, across every lab.
- **Exposición register:** mono kicker, role tokens (`--primary`/`--secondary`/`--tertiary`), side plate, `.rule` divider, stop numerals `01..13` + `✓` Coq — the portada's editorial vocabulary.
- **44px touch target floor:** `button.act`, `.preset`, `.seq-btn`, `.step-btn`, `#theme-toggle`, nav `.arrow` — WCAG 2.5.5/2.5.8 reachability.
- **`site.css` is a hand-maintained mirror** of `lab_theme.py` tokens + nav; never let it drift (the mirror guard catches this).

### Evolving (may shift — guard catches drift)
- Specific hex values for accents/role tokens (they've changed 4 times already).
- Dark `--accent` mapping (currently monte green per K3; may re-map if a new theme register is approved).
- Role-token `-ink`/`-soft` background values (tuned for contrast as the palette evolves).
- The SW's `STATIC_ASSETS` list (grows as labs are added).
- Nav stop count (currently 7; grows with new labs).
- Typography scale values (hero/rem sizes, line-height) — font families are locked, scale is not.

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
| 2026-09-08 | Portada moves to **Exposición register** with **role tokens** (`--primary`/`--secondary`/`--tertiary` + `-ink`/`-soft`) that are swappable per theme: light K2 = barro/corteza/monte, dark K3 = monte/barro/corteza — dark may pick a different color per role than light | Design-shotgun (HTML-wireframe fallback; design binary needs OpenAI key that isn't configured) → user approved K2 light + K3 dark; requirement was "primary/secondary as role names, colors interchangeable", plus explicit dark-mode mandate. Role layer sits on top of the untouched semantic tokens (`--accent`/`--ochre`/`--wichi`/verdicts) so regime mapping and F1–F7 contrast fixes survive; labs keep meaning-true regime colors, the portada "leads" with a different dyestuff per theme |
| 2026-09-09 | Portada interior rebuilt to the **full Exposición register** from the approved K2/K3 wireframe — not just the palette: mono kicker (`LA LIBERTAD COMO ACOPLAMIENTO`, JetBrains Mono, uppercase `.18em`), 3px `--primary` masthead border-top, side `.plate` with the two measures as accent chips, `.rule` divider, mono index title (`TRECE PARADAS · ÍNDICE`), stop numerals renumbered `01..13` (+ `✓` Coq) in mono `--primary`, Fraunces card titles, sharpen CTA radius to 2px; `--font-mono` token added to the shared theme + `--font-mono` fiber | User: "implement the whole new theme not just color palette." The wireframe's swatch-row (token legend) is a design artifact, deliberately omitted from the shipped page — the plate carries the meaning, not the token dump. Regime mapping untouched; labs unchanged |
| 2026-09-09 | Ochre caption text moves to `--ochre-text` (`#7d6118` light, 5.6:1 on `--bg`; `#e0bb6a` dark) — `--ochre` (`#c9962e`) stays as fill/stroke/canvas color | Closure of the portada audit's deferred a11y finding: base ochre at caption size is 2.8:1 on light; same `-text`-variant pattern as `--verdict-*-text`. Guarded by `test_text_role_tokens_meet_wcag_aa_on_light_bg`, verified non-vacuous |
| 2026-09-10 | Labs' dark `--accent` follows the K3 lead: monte green `#a8b78c` (soft `#252e1e`, text `#141c0e`) in both dark blocks of `lab_theme.CSS_THEME`, mirrored to `site.css`/`coq/site.css` — kicker rule, active tabs, primary buttons turn green in dark across all labs | User: "I want to see the new dark mode with green in all labs." Root cause: the K3 green role token (`--primary`) was portada-only — lab chrome runs on `--accent`, which stayed barro `#e0a08a` in dark. Light `--accent` (rust) and the regime/verdict colors unchanged; `--accent-text` `#141c0e` on green passes AA. Paper keeps its own typesetting |
| 2026-09-10 | **Design audit** (localhost, light + dark): 6 findings fixed — [HIGH] default-browser-blue `.note` links on mapa + tabla (`a { color: var(--accent) }` now in REGISTER_CSS); [MED] sub-44px touch targets (`#theme-toggle`, `.arrow`, `.note a` get min-height/padding); [HIGH] stale `site.css` nav mirror silently winning cascade (rewritten verbatim from NAV_CSS + `test_site_css_nav_block_mirrors_nav_css` guard); [LOW] portada `.close-welcome` UA-default font; [LOW] `.solo-tabs` 2px overflow at 375px (`flex-wrap: wrap`). 2 low items left open (cosmetic) | Found via /design-review audit (gstack `browse` at 1440×900 + 375/768 responsive). Root causes traced to shared layers, not per-lab patches: `REGISTER_CSS` lacked anchor styling, `NAV_CSS` lacked touch-target floor, and the mirror (`site.css`) was hand-maintained without a parity guard. All fixes landed in shared layers + guards so the pattern can't recur. Score: 9.0/10 design, 0/10 AI slop |
