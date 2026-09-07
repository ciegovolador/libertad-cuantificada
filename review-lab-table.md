# Comprehensive Montessori/Google Lab-by-Lab Review

**Status:** 15/15 `html.parser` OK, P0 (JS/CSS wrapping, duplicate ids, sw.js v3) resolved. Now evaluating **P1 explainability** — can a toddler understand each lab without reading the paper?

| Lab | 44px | ELI5 | aria | verdict | solo | tabs | Gap | Fix |
|-----|------|------|------|---------|------|------|-----|-----|
| **index** | ✅ | 15 (rich) | 2 | ✅ | ✅ (welcome) | ❌ | None — done |
| **campo** | ✅ | 2 | 6 | ❌ | ❌ | ✅ | **Isolation:** 2 sliders (T, eta) + 3 readouts at once. **Control of error:** no verdict. | Hide `eta` under `Avanzado`; add `verdict` color cue |
| **sc** | ✅ | 2 | 7 | ✅ | ❌ | ✅ | **Isolation:** scene-1 shows S+C together (2 difficulties). Split: first S alone (C=50 fixed), then C alone. | Split scene-1 into S-first then C-first |
| **meta** | ✅ | 3 | 6 | ✅ | ✅ (wizard) | ✅ | **Control of error:** `verdict` exists but no `aria-live`. | Add `aria-live="polite"` on verdict |
| **continuacion** | ✅ | 2 | 11 | ❌ | ❌ | ✅ | **Isolation:** 4 matrix inputs `e11…e22` at once. **Done:** mini `p→E·p` canvas, but 4 inputs remain. | Replace 4 inputs with 2 presets + `Solo` toggle |
| **reglas** | ✅ | 2 | 12 | ✅ | ✅ (wizard) | ✅ | **Done:** story + `aria-valuetext` + `phase` `<details>`. Remaining: `fast-canvas` hidden but `Avanzado` label missing. | Add `Avanzado` disclaimer label |
| **ac** | ✅ | 3 | 6 | ❌ | ✅ (T→0) | ✅ | **Isolation:** `hard` canvas visible by default. | Hide `hard` under `Comparar` toggle |
| **ac-lab** | ✅ | 3 | 6 | ❌ | ❌(?) | ✅ | Same as `ac` — needs `T→0` bridge story already done. | Verify `t-zero-btn` handler works |
| **levenshtein** | ❌ | 2 | 5 | ✅ | ❌ | ✅ | **No 44px touch target.** **Isolation:** 6 alphabet options + ECI gauge = 3 difficulties. | Add 44px hitbox; hide `ECI` under `Avanzado` |
| **attention** | ❌ | 2 | 5 | ✅ | ❌ | ✅ | **No 44px touch target.** **Isolation:** 3 heatmaps + heads/temp/len = 5 difficulties. | Add 44px hitbox; tab to 1 heatmap only (like `continuacion` tabs) |
| **lewin** | ✅ | 2 | 14 | ✅ | ❌ | ✅ | **Done:** `aria-label` + `aria-valuetext` + `aria-live` already. | `preset` needs `aria-pressed` |
| **shannon** | ✅ | 2 | 6 | ✅ | ❌ | ✅ | **Done:** 4 panels → tabs `canal/conexion/blahut/analogy` just added. | Tabs now isolate 4 panels |
| **tabla** | ✅ | 2 | 6 | ❌ | ❌ | ✅ | **Isolation:** legend chips per row are good, but 6 columns visible at once. | Chips already isolate per-row via `details` |
| **mapa** | ✅ | 1 | 6 | ❌ | ❌ | ✅ | **Lowest ELI5 (1).** **No `aria-label` on canvas.** | Add `aria-label="Grafo, arrastrá nodos"` + ELI5 copy upgrade |

### Priority Order for Fixes

1. **`attention`** — No 44px touch target + 5 difficulties (3 heatmaps + 3 controls). **Fix:** tab interface to show one heatmap at a time (Encoder/Cross/Decoder), add 44px hitboxes.
2. **`levenshtein`** — No 44px touch target + alphabet select + ECI gauge = 3 difficulties. **Fix:** add 44px; hide ECI under `Avanzado`.
3. **`campo`** — Two sliders + 3 readouts at once. **Fix:** hide `eta` under `Avanzado`, default `eta=0.15`, show only `H` bar.
4. **`sc`** — Scene-1 shows S+C together. **Fix:** split into S-first then C-first (already have scene-rail, just reorder).
5. **`continuacion`** — 4 matrix inputs at once. **Fix:** replace with 2 presets + `Solo` toggle (mini canvas already done).
6. **`ac`/`ac-lab`** — `hard` canvas visible by default. **Fix:** hide under `Comparar` toggle (already have `t-zero-btn`, just need hard/hide).
7. **`meta`** — verdict exists but no `aria-live`. **Fix:** add `aria-live="polite"`.
8. **`mapa`** — ELI5=1 (poorest), no `aria-label` on canvas. **Fix:** add `aria-label="Grafo, arrastrá nodos"` + upgrade ELI5 copy.

### Already-Done P1 Fixes (verified in builders)
- `index.html` welcome `×` → `44px` + `Entendido` text (`build_portada.py:160`)
- `reglas` story + `aria-valuetext` + `phase` `<details>` (`build_reglas_lab.py:265,272`)
- `continuacion` mini `p→E·p` canvas + readout (`build_continuacion_lab.py:312,158`)
- `lewin` `aria-label` + `aria-valuetext` + `aria-live` (`build_lewin_lab.py:112`)
- `shannon` 4 panels → tabs `canal/conexion/blahut/analogy` (`build_shannon_lab.py:60,27-31`)
- `ac-blando` `t-zero-btn` "Ver a T→0" (`build_ac_blando_lab.py:214`)
- `levenshtein` ELI5 "Dos collares de cuentas..." (`build_levenshtein_lab.py:155`)
- `mapa` ELI5 "52 ideas con flechas: tocá una..." (`build_mapa.py:155` + `build_portada.py:44`)

### Next Execution
Proceed with the 8 priority fixes above, editing the relevant `.py` builders, rebuilding via `python3 analysis/build_*.py`, and verifying `15/15 html.parser` OK after each.