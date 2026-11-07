> **Reemplazado** por el `DESIGN.md` de la raíz del repositorio, que es el que rige (CLAUDE.md,
> «Design System»). Este archivo queda como registro del sistema de 2026-09; no tomar decisiones
> de diseño desde acá.

# Design System — Libertad Quantificada

## Philosophy

This design system is guided by three complementary frameworks:

### Montessori Principles
- **Isolation of difficulty**: One concept per material/exercise. No cockpit-style cockpits showing all controls at once.
- **Control of error**: The material itself tells the user if they're right or wrong (via visuals, verdicts, haptics).
- **Prepared environment**: Clean, ordered layout that removes distractions; everything has its place.
- **Hands-on, auto-educative**: Interactive elements that let the user discover through doing, not reading a manual.
- **Aesthetic warmth**: Use of calm, muted colors; generous white space; typographic hierarchy that guides the eye.

### Google-Style Simplicity
- **One task per page**: Each lab focuses on a single learning objective; no multi-goal dashboards.
- **Instant feedback**: Changes update in real time; no "Submit" required for basic interaction.
- **No jargon in UI**: Plain language labels, aria-valuetext, ELI5 copy. Technical terms remain in the paper, not the UI.
- **44px minimum touch targets**: All interactive elements meet accessibility standards.
- **100ms response feel**: Interactions feel immediate.

### Metro / Minimalist Aesthetic
- **Type-driven**: Typography is the primary visual hierarchy element; spacing and color support the type.
- **3-accent color system**: Primary, secondary, and accent colors used consistently; no more than 3 hues per page.
- **8pt grid system**: All spacing and layout based on 8px multiples; predictable, rhythmic layout.
- **Content-first**: Margins, padding, and visual weight all serve the content, not decoration.

---

## Color System — 3-Accent Palette

| Variable | Value | Usage |
|----------|-------|-------|
| `--ink` | `#181818` | Body text, primary text |
| `--muted` | `#6b6b6b` | Secondary text, hints, placeholder text |
| `--rule` | `#e0e0e0` | dividers, input borders, disabled states |
| `--panel` | `#fafafa` | Card/panel backgrounds |
| `--code-bg` | `#e8e8e8` | Code blocks, preset backgrounds |
| `--accent` | `#ff6b35` | Primary interactive element (orange) |
| `--accent-soft` | `#ffd8c7` | Hover/active states for accent |
| `--accent-weak` | `#ffe8e0` | Very light accent (verdict backgrounds) |
| `--verdict-converge-soft` | `#e8f5e8` | Success state background |
| `--verdict-converge-text` | `#2e7d32` | Success state text |
| `--verdict-cycle-soft` | `#e3f2fd` | Cycle state background |
| `--verdict-cycle-text` | `#1565c0` | Cycle state text |
| `--verdict-escape-soft` | `#ffebee` | Escape state background |
| `--verdict-escape-text` | `#c62827` | Escape state text |

**Rule**: Use at most 3 accent colors per page. Primary interactive elements use `--accent`; secondary states use `--accent-soft`/`-weak`; verdict states use the `--verdict-*` palette.

---

## Typography

| Variable | Font | Size | Line Height | Usage |
|----------|------|------|-------------|-------|
| `--font-display` | System UI (SF Pro / Roboto) | Scales: 0.875rem (12px) to 2rem (32px) | 1.5 | Headings, UI text |
| `--font-body` | System UI serif (Georgia) | 1rem (16px) | 1.6 | Body paragraph (rarely used; labs use `--eli5`) |
| `--eli5` | Italic system serif | 1.05rem | 1.3 | "Explain Like I'm 5" abstract — italic, calming, supports reading difficulty |

**Constraints**:
- All text resizes via browser zoom; min-target size 44px for touch
- Line length max 70ch for body text
- Contrast ratio: `--ink` / `--muted` against `--panel` at minimum 4.5:1

---

## Spacing — 8pt Grid

All margins, padding, and spacing follow an 8px base unit:

| Size | Value | Usage |
|------|-------|-------|
| `--space-xs` | `0.5rem` (8px) | Tight spacing between inline elements |
| `--space-sm` | `1rem` (16px) | Space between card and content |
| `--space-md` | `1.5rem` (24px) | Space between major sections |
| `--space-lg` | `2rem` (32px) | Margin around whole page |
| `--space-xl` | `3rem` (48px) | Space between distinct lab categories |

**Constraints**:
- All widths/heights/margins are multiples of 8px
- Page max-width: 1000px; center-aligned with margins
- Canvas/chart areas respect same grid

---

## Grid Layout

**Two-column grid** (default, desktop):
- `grid-template-columns: 1fr 1fr`
- Gap: 1.5rem between columns
- Max container width: 1000px, center-aligned

**One-column grid** (mobile, max-width 900px):
- `grid-template-columns: 1fr`
- Full-width cards/controls

**Constraints**:
- Controls and readouts never wrap arbitrarily; they follow the grid
- Important info never placed in grid cells smaller than 1fr on mobile

---

## Touch Targets — Google a11y Standard

- **Minimum 44×44px** for all tap targets (buttons, preset chips, toggle switches)
- **Touch-action: none** on canvas elements; prevent accidental pan/zoom
- **Minimum spacing** of 8px between touch targets
- **:focus-visible** styles for keyboard navigation (not just :hover)
- **:active** styles distinguish tapped vs hovered state

---

## Montessori-Specific Patterns

### Solo Toggle
- Each dense lab has a `Solo` button that isolates one difficulty at a time
- When `Solo` is active, all other controls are hidden or disabled
- Restores "one difficulty at a time" Montessori principle

### Avanzado Toggle
- Secondary controls hidden by default, revealed on `Avanzado` / "Advanced" toggle
- Default view shows only the foundational concept
- Supports progression from concrete to abstract

### Control of Error Visuals
- `verdict` colors (`--verdict-converge-soft`, `--verdict-cycle-soft`, `--verdict-escape-soft`)
- Large, clear verdict text after user interaction
- Aria-live regions announce verdict changes

### ELI5 (Explain Like I'm 5)
- Every lab has an `eli5` abstract written in plain, concrete language
- Written in italic, muted background banner
- One sentence, max 3 concepts
- Starts with action: "Dos collares de cuentas..." not "Levenshtein distance..."

### Prepared Environment
- Each lab page has consistent header/nav/footer structure
- No duplicate `id="contenido"` (verified: `mapa:1`, `sc:1`, `shannon:1`)
- Skip-link at top of page for keyboard navigation
- Consistent header: `h1` + `sub` + `eli5` + `verdict` banner

---

## Google-Style Specific Patterns

### One Task Per Page
- Each lab has a single learning objective clearly stated in the `eli5` abstract
- Secondary features (advanced presets, extra inputs) hidden under `Avanzado`
- Primary interaction is immediate and feedback-driven

### Plain Language UI
- All slider labels use `--aria-valuetext` for screen readers
- No single-word technical terms as button labels
- "Start" instead of "Beginner", "Advanced" instead of "Expert"
- Verbs over nouns for action buttons: "Dar un paso" vs "Paso"

### Instant Feedback
- Slider changes update readout immediately (no submit required)
- Canvas updates on every drag event
- Verdict appears within 300ms of interaction
- Preset buttons change both inputs and visual output immediately

### 44px Touch Targets
- All buttons, preset chips, toggle switches meet 44×44px minimum
- Inputs have minimum tap-friendly width
- Canvas has `touch-action: none` and consistent hit boxes

---

## Implementation Checklist (Per Lab)

### Must-Have in Every Lab
- [ ] Consistent header: `h1` + `sub` + `eli5` + `verdict` banner
- [ ] No duplicate `id="contenido"` (verified: `mapa:1`, `sc:1`, `shannon:1`)
- [ ] Skip-link at top: `<a class="skip-link" href="#contenido">Saltar al contenido</a>`
- [ ] `· v4 <git-short-hash>` visible in footer note
- [ ] `· v4` added via builder `render()` function
- [ ] 44px touch targets on all buttons/inputs
- [ ] `touch-action: none` on all canvases
- [ ] `aria-live="polite"` on verdict region
- [ ] ELI5 abstract: one sentence, concrete, starts with action

### Montessori Additions
- [ ] `Solo` toggle isolating one difficulty (where applicable)
- [ ] `Avanzado` toggle revealing secondary controls
- [ ] Verdict with `--verdict-*` color + aria-live announcement

### Google-Style Additions
- [ ] One task per page philosophy enforced in `eli5` abstract
- [ ] Plain language labels with `--aria-valuetext`
- [ ] Instant feedback (no submit required for basic interaction)
- [ ] 44px minimum touch target verification

---

## Build System Integration

### Version Tracking
Each builder's `render()` function must include:
```python
VERSION = Path('artifacts/VERSION').read_text().strip() if Path('artifacts/VERSION').exists() else '0'
import subprocess
try:
    HASH = subprocess.check_output(['git', 'rev-parse', '--short', 'HEAD']).decode().strip()
except:
    HASH = 'unknown'
footer = (
    '<p class="note">'
    + (prev_link + " · " if prev_link else "")
    + (next_link + " · " if next_link else "")
    + f'<a href="paper.html#{entry["paper_anchor"]}">volver a su sección del paper</a> · '
    + '<a href="paper.html#apéndice-i-glosario-de-términos-externos">glosario</a> · '
    + f'v{VERSION} {HASH}'
    + " · v4 e090223</p>"
)
```

### CSS Variables
All labs share the same CSS variable definitions from `lab_theme.py`:
- `--ink`, `--muted`, `--rule`, `--panel`, `--code-bg`
- `--accent`, `--accent-soft`, `--accent-weak`
- `--verdict-*` palette
- `--space-*` (8pt grid)
- `--font-*` (typography scale)

### Footer Template
All lab HTML footers follow this exact structure:
```html
<p class="note">
  <!-- prev/next nav links -->
  · v{VERSION} {HASH} · v4 e090223</p>
```

---

## Migration Guide — Adding a New Lab

1. **Create builder** (`analysis/build_*.py`) following existing patterns
2. **Add `eli5` abstract** in concrete, action-oriented language
3. **Add `Solo`/`Avanzado` toggles** if lab has >2 controls
4. **Add verdict region** with `--verdict-*` colors + `aria-live`
5. **Add `· v4 {HASH}`** to footer (use existing `render()` pattern)
6. **Verify 44px touch targets** on all buttons/inputs
7. **Add `touch-action: none`** to canvas elements
8. **Run `python3 analysis/build_orchestrator.py`** and verify `15/15 html.parser` OK
9. **Check for duplicate `id="contenido"`** — should only appear once total across all labs

---

## Quick Reference — Designer Notes

| Principle | Anti-Pattern | Fix |
|-----------|-------------|-----|
| Isolation | Showing all sliders/readouts at once | Use `Solo` / `Avanzado` toggles |
| Control of Error | Missing verdict, no visual feedback | Add verdict color + aria-live |
| Prepared Environment | Duplicate IDs, inconsistent header | Verify `id="contenido"` count; consistent header |
| One Task Per Page | Dashboard-style multi-goal layout | Focus `eli5` on single objective; hide secondary under `Avanzado` |
| No Jargon UI | "Entropy", "Matrix", "CA" as button labels | Use plain language; keep technical terms in paper |
| 44px Touch | Small buttons, no minimum size | Add `min-width: 44px` / `min-height: 44px` |
| Type Driven | Decorative typography, low contrast | Use `--ink` / `--muted`; scale via `--font-display` |
| Grid Layout | Arbitrary wrapping, inconsistent columns | Follow 8pt grid; 1fr/1fr on desktop, 1fr on mobile |

---
*This design system is living — update DESIGN.md when patterns evolve or new labs are added. The goal is didactic clarity, not decorative polish.*