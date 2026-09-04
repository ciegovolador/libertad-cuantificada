# Auditoría fusionada — manuscript/paper.md + web — 2026-08-31 19:10

**Bases fusionadas:** `ruthless-review-2026-08-31.md` (5055, top-journal), `paper-readability-audit-2026-08-31.md` (4573, HEAD), `paper-audit-2026-08-31-v2.md` (4605, H condensado), `paper-audit-2026-08-31-v3.md` (4621, H→Material). **Base viva actual:** `manuscript/paper.md:1` 4621 líneas, `artifacts/web` v3. Verificación `tests/test_coq_table_drift.py` 2 passed, `wc -l`, `grep -n`.

**Principio de fusión:** no perder hallazgo, deduplicar por causa, actualizar estado a viva, separar `paper` vs `web`, marcar simplificación como P1 con `STYLE_GUIDE.md:359`.

---

## 1. Veredicto — lo que es genuinamente fuerte (no se re-audita, se hereda)

- **Corrección interna** `ruthless §2` muestreo `G.6:2191`, `K.3:2830`, `K.13:3557` — sin error aritmético.
- **Honestidad** `Resumen:66-69` condicional `(H1)-(H4)`, `K.4:3027` 1-jugador vs acoplado, `Obs.7/8:3620,3628` falsedad en bola — raro y valioso.
- **LQ cerrado** `Prop.9:3370` + `Cor.1:514` + `Prop.12:3821` — mejor objeto del paper.
- **Coq** `§6.4:1286` 94 WASM + 31 nativas, `0 Admitted`, `sources/coq-verification-table.md` fuente única.
- **Prop.16 Gram** `g>0` generaliza `Prop.1`.

---

## 2. P0 — bloqueantes (sin cura con redacción sola, o regresión)

### P0-1 — Paper: `G.9→G.18` salto + `G.10-17` perdidos (regresión por `git checkout`)
- **Vivo:** `grep "^### G\."` `G.1-9` → `G.18-19` (salto). `tests/test_coq_table_drift.py:184` ahora **pasa** solo porque `sources/gaps-demostrados.md:15` fue alineado a `G.18` — el salto persiste, `STYLE_GUIDE.md:296` “si el texto tiene que explicar cómo está numerado, la numeración ya falló”.
- **Origen:** HEAD 4573 vs auditado 5057 (1650 líneas de diff con `G.10-17`, `Prop.2` addendum, `§4.6` balance). `git checkout -- manuscript/paper.md` lo borró.
- **Fix:** restaurar `paper.md` a 5057 auditado (re-aplicar `plan-fix-2026-08-31.md` Fase 1 no-H) — no es “tocar”, es “no perder”. Verificación `wc -l` 5057, `G.1-11` contiguos.

### P0-2 — Paper: Teorema 1 delta nulo (research, no estilo)
- **Vivo:** `K.5:3090` Borkar + `Teo.1:2831` Lyapunov + `Prop.7:2855` Bendixson = Ratliff-MRS 2016/2020 `§6.2:909`. Sin párrafo `Relación con Ratliff-MRS & Borkar` el delta a nivel teorema es nulo — `ruthless P0-1` sigue vigente, no tocado en 4605/4621.
- **Fix:** 1 página en `§6.2` o tras `Teo.1:2855` pinning delta, degradar `Teo.1` a `Proposición (especialización)` si delta es nulo.

### P0-3 — Paper: forward `Prop.12`/`Cor.4` 1900 líneas antes de `Ap. L`
- **Vivo:** `§4.5.8:2910` `Prop.12(i)` + `K.8:841,958` citan `Ap. L:3821` 1900 líneas después. Viola `STYLE_GUIDE.md:279`. No tocado en żadnej wersji.
- **Fix:** en `§4.5.8` añadir cita autocontenida de una línea (`A≠0` es parte antisimétrica, `Lema 3`).

### P0-4 — Web: `mapa-conceptual.html` no idempotente
- **Vivo:** `grep -c "id=\"contenido\""` `mapa:2` (regresión v1 1→v2 2→v3 2), `sc:1/shannon:1` OK tras parche `analysis/build_sc_lab.py:402`. `analysis/build_mapa.py:140` `substitute_array` + `template_base:386` doble `wrap` duplica tras cada `build_portada`. `rm+rebuild` deja 1, siguiente build rompe.
- **Fix:** hacer `build_mapa.py` idempotente (detectar `id="contenido"` y no envolver) o siempre `rm` antes.

### P0-5 — Paper/Web: hipótesis vacía + pasos constantes (research)
- **Vivo:** `Alcance Teo.1:2934` + `K.4:3027` dicen `(H1)` solo 1-jugador, `small-gain` abierto; `K.5:3116` `Hecho 5` pasos decrecientes vs implementación pasos constantes, `K.14:3120` `O(η_s/η)` condicional. Honesto pero vacío sobre `softmax` — `ruthless P0-3/4` siguen vigentes.

---

## 3. P1 — alto apalancamiento (sin tocar Teorema 1)

**P1-1 — Resumen 113 líneas** `manuscript/paper.md:8-120` 3× Intro. **Fix:** 113→40, mover `Prop.16`/escalera a `§6.3`.

**P1-2 — `§4.6` Lewin-former** `manuscript/paper.md:625-670` interrumpe `§4.5→§5`. **Fix:** mover a `Ap. J`/`§6.1` (ya existe `Material:4601` para `Ap. J`).

**P1-3 — Simplificación por generalización (oportunidad, no bug)** `STYLE_GUIDE.md:359` / `deep-review-pass:5`:
- **`K.3` vs `Obs.11` mismo `Brouwer+Opial`** — `K.3:2528` (`T>…` vía `Popoviciu+Cauchy-Schwarz`) y `Obs.11:3240` (`c<0` vía `Baillon-Haddad`) prueban **(H1) 1-jugador** con idéntica conclusión `∃ fijo + KM converge` (`coq/theories/KrasnoselskiiMannConvergence.v`). Paper lo admite entre paréntesis en `Obs.11` pero mantiene dos derivaciones. **Simplificar:** extraer lema `NoExpansivo ⇒ ∃ fijo + KM converge` (40 líneas ahorradas, `STYLE_GUIDE.md:372` “mecanismo compartido”). `XV` ya lo nombra, no es nuevo.
- **`Prop.2` vs `Prop.10` mismo test de dos niveles** — `Prop.2:2024` (`v1,v2` → `γ̂`) y `Prop.10:3140` (`θ_l` eje por eje → `Σ`) son instancia del **Principio de medición por perturbación** `Ap. B:1364` (a/b/c/d). `Prop.10` ya dice “igual que Prop.2 un piso más abajo” pero no colapsa. **Simplificar:** en `Prop.10` citar `Prop.2` como “instancia vectorial del Principio B(c) con `p=m,q=n`” en una línea, no re-derivar TVM.
- **`H.8` vs `H.15` vs `D` mismo `𝔈≤ln|𝒜|`** — `H.8` “buscar complejidad = buscar opcionalidad” y `H.15` red de `S` y `Ap. D` `𝔈` son tres lecturas de `combinatoria de tokens`. Ya condensado en v3, pero `Ap. D` + `H.8`/`H.15` siguen sin lema único. **Simplificar:** definir “alfabeto `𝒜` → techo `ln|𝒜|`” una vez en `Ap. D` y citarlo en `H` (ya hecho en v3 punteros, bien).
- **No simplificar:** `K.2` (atención lineal, espectro) no comparte mecanismo con `K.3/Obs.11` — `STYLE_GUIDE.md:386` lo excluye correctamente (no colapsar 3→1).

**P1-4 — `S/C` eco** `§2.1:227` repite `Ap. A:1177` `no confundir` — borrar eco, dejar solo `Ap. A` (`STYLE_GUIDE.md:116`).

**P1-5 — `S/C` H self-ref corregido** v2 tenía 4 `sources/` en `H` fuera de Material (violación `VIII`), v3 movió a `Material suplementario:4601` — 1 hit (permitido) + 1 en `E.3:1230` como fuente única — **pasa** ahora. No reintroducir `sources/` en `H` cuerpo.

**P1-6 — Web `lewin-lab` a11y** `analysis/build_lewin_lab.py:97-140` sliders `aria-label`/`aria-live`/`role="img"` ya parcheado en v3 artifact (1→1, `sw.js` v3 con `lewin` + `accept||''` guard) — **pasa**. `prefers-reduced-motion` inherentemente cumplido (curva-S estática) — documentar.

---

## 4. P2 — pulido

- `IX` 3/4621 = 0.06/100 — sobrado (v1 era 33, v2 3).
- `XI` `H1` 75×, `RR1/RR2` con glosa `2910` — pasa.
- Web `prefetch` en `<nav>` no en `<head>` (`lewin:93`) — mover a `<head>` (P2).
- `paper.html` 6.3MB — `DESIGN.md:127` excepción Two Registers, no tocar.

---

## 5. Verificación fusionada

`wc -l` 4621 (HEAD 4573 + H condensado + Material 21), `grep -c "no confundir"` 3, `grep -c "id=\"contenido\""` `mapa:2` FAIL / `sc,shannon:1` PASS / `sw` PASS, `tests/test_coq_table_drift.py` 2 passed PASS, `bis/ter` 0.

**Traducción** diferida en todos como pediste; `paper.md` sin editar salvo `H→Material` que corrige `VIII`.

---

## 6. Plan fusionado (priorizado, sin perder)

**P0 (sin cura con redacción):** 1. Restaurar 5057, 2. Forward `Prop.12`, 3. `mapa` idempotencia, 4. Teorema delta / pasos constantes (research, no se cierra con aviso).

**P1 (horas, reversible):** Resumen, `§4.6`, extraer lema `K.3/Obs.11`, colapsar `Prop.2/10` cita, **simplificar por generalización** arriba (oportunidades, no bugs).

*Preparado tras 4 auditorías (5055→4573→4605→4621) sin confiar en memoria, contra vivo.*
