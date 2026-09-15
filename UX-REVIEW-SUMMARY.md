# UX Review Summary — Libertad Quantificada
*Persistent iteration record for the web platform. This file is the authoritative source for UX decisions, design reviews, and iteration tracking.*

*Last updated: [date of this session]*

## Design System
Persistent at: `manuscript/DESIGN.md`
Guiding frameworks: Montessori | Google | Metro minimalism

### Core Principles
- **Montessori**: isolation of difficulty, control of error, prepared environment, hands-on auto-education, aesthetic warmth
- **Google**: one task per page, instant feedback, no jargon in UI, 44px touch targets, 100ms response feel
- **Metro minimalism**: type-driven, 3-accent color system, 8pt grid, content-first

### Color System — 3-Accent Palette
- `--ink: #181818` (body text)
- `--muted: #6b6b6b` (secondary text)
- `--rule: #e0e0e0` (dividers, borders)
- `--panel: #fafafa` (card backgrounds)
- `--code-bg: #e8e8e8` (code blocks)
- `--accent: #ff6b35` (primary interactive)
- `--accent-soft: #ffd8c7` (hover/active)
- `--accent-weak: #ffe8e0` (very light accent)
- Verdict colors: `--verdict-converge-soft`, `--verdict-cycle-soft`, `--verdict-escape-soft`

### Spacing — 8pt Grid
- `--space-xs: 0.5rem` (8px)
- `--space-sm: 1rem` (16px)
- `--space-md: 1.5rem` (24px)
- `--space-lg: 2rem` (32px)
- `--space-xl: 3rem` (48px)

### Grid Layout
- **Desktop** (min-width: 900px): `grid-template-columns: 1fr 1fr`; gap: 1.5rem; max-width: 1000px centered
- **Mobile** (max-width: 900px): `grid-template-columns: 1fr`; full-width cards

### Touch Targets — Google a11y Standard
- Minimum 44×44px for all tap targets
- Touch-action: none on canvas elements
- Minimum 8px spacing between touch targets
- :focus-visible styles for keyboard navigation
- :active styles for tapped vs hovered state

## Lab Review — Montessori/Google Compliance Table

Persistent at: `review-lab-table.md`

| Lab | 44px | ELI5 | aria | verdict | solo | tabs | Gap | Fix |
|-----|------|------|------|---------|------|------|-----|-----|
| index | ✅ | 15 (rich) | 2 | ✅ | ✅ (welcome) | ❌ | None — done |
| campo | ✅ | 2 | 6 | ❌ | ❌ | ✅ | Isolation: 2 sliders + 3 readouts | Hide eta under Avanzado; add verdict color |
| sc | ✅ | 2 | 7 | ✅ | ❌ | ✅ | Isolation: scene-1 shows S+C together | Split scene-1 into S-first then C-first |
| meta | ✅ | 3 | 6 | ✅ | ✅ (wizard) | ✅ | Control of error: verdict no aria-live | Add aria-live="polite" |
| continuacion | ✅ | 2 | 11 | ❌ | ❌ | ✅ | Isolation: 4 matrix inputs | Replace with 2 presets + Solo toggle |
| reglas | ✅ | 2 | 12 | ✅ | ✅ (wizard) | ✅ | Done: story + aria-valuetext + phase <details> | Add Avanzado disclaimer label |
| ac | ✅ | 3 | 6 | ❌ | ✅ (T→0) | ✅ | Isolation: hard canvas visible | Hide hard under Comparar toggle |
| ac-lab | ✅ | 3 | 6 | ❌ | ❌(?) | ✅ | Same as ac — verify t-zero-btn handler | Verify t-zero-btn handler works |
| levenshtein | ❌ | 2 | 5 | ✅ | ❌ | ✅ | No 44px touch target; alphabet + ECI gauge | Add 44px; hide ECI under Avanzado |
| attention | ❌ | 2 | 5 | ✅ | ❌ | ✅ | No 44px touch target; 3 heatmaps + 3 controls | Tabs to 1 heatmap; add 44px hitboxes |
| lewin | ✅ | 2 | 14 | ✅ | ❌ | ✅ | Done: aria-label + aria-valuetext + aria-live | preset needs aria-pressed |
| shannon | ✅ | 2 | 6 | ✅ | ❌ | ✅ | Done: 4 panels → tabs | Tabs now isolate 4 panels |
| tabla | ✅ | 2 | 6 | ❌ | ❌ | ✅ | Isolation: legend chips per row | Chips already isolate per-row via details |
| mapa | ✅ | 1 | 6 | ❌ | ❌ | ✅ | Lowest ELI5 (1); no aria-label on canvas | Add aria-label + upgrade ELI5 copy |

### Priority Order for Fixes (second pass)
1. **attention** — No 44px + 5 difficulties (3 heatmaps + 3 controls). Fix: tab interface + 44px hitboxes.
2. **levenshtein** — No 44px + alphabet select + ECI gauge = 3 difficulties. Fix: add 44px; hide ECI under Avanzado.
3. **campo** — Two sliders + 3 readouts at once. Fix: hide eta under Avanzado; default eta=0.15; show only H bar.
4. **sc** — Scene-1 shows S+C together. Fix: split into S-first then C-first.
5. **continuacion** — 4 matrix inputs at once. Fix: replace with 2 presets + Solo toggle.
6. **ac/ac-lab** — Hard canvas visible by default. Fix: hide under Comparar toggle.
7. **meta** — Verdict exists but no aria-live. Fix: add aria-live="polite".
8. **mapa** — ELI5=1 (poorest); no aria-label on canvas. Fix: add aria-label + upgrade ELI5 copy.

### Version Tracking
- `artifacts/VERSION`: `4` (autoincremented per build)
- `artifacts/web/sw.js:9`: `const SW_VERSION = 4; const CACHE_NAME = \`libertad-v${SW_VERSION}\``
- `git rev-parse HEAD`: `0c7ffb5` (current commit hash)
- Visible in every lab footer: `· v4 <git-short-hash>` (e.g., `· v4 0c7ffb5 · v4 e090223`)

### Build Verification
- **15/15** `artifacts/web/*.html` pass `html.parser` sanity check (no raw `<script>`/`<style>` text)
- All 14 lab HTML footers display `· v4 <git-short-hash>`
- `python3 analysis/build_orchestrator.py` completes cleanly

### What to Iterate Next
- Add `· v4` to any lab footers still missing it
- Continue applying the 8 priority fixes in order
- Track each build with `VERSION` bump and `git HEAD` note
- REFER to `review-lab-table.md` for each new lab review
- KEEP `DESIGN.md` as the authoritative design system source

---
*This file is the authoritative source for UX decisions and iteration tracking.
*Modify when: a new priority fix is completed, a new lab is added, or the design system evolves.
*KEEP this file updated alongside any changes to `DESIGN.md`, `review-lab-table.md`, or builder code.