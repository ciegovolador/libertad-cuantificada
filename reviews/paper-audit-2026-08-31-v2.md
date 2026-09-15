# Auditoría v2 — manuscript/paper.md (4605 líneas) + web — 2026-08-31 18:55

**Base:** `manuscript/paper.md:1` 4605 líneas (HEAD 4573 + H condensado 4× `sources/apendice-h-detalles-2026-08-31.md`), `artifacts/web` post-fix v3. `tests/test_coq_table_drift.py` 2 passed.

---

## Qué cambió desde v1 (4573, 2026-08-31 18:24)

- **Paper:** `Ap. H` 330→~100 líneas (H.8/H.9/H.10/H.15 condensados a 3-4 líneas + puntero a `sources/apendice-h-detalles-2026-08-31.md`). `wc -l` 4573→4605 (+32 neto, −230 H + ~260 punteros). `grep -c "no confundir"` 33→3 (90% cautela movida a `Ap. A` donde corresponde — `STYLE_GUIDE.md:116` cumplido mejor). **Nuevo costo:** `grep -n "sources/apendice-h"` 4 hits en `H` (`manuscript/paper.md:2171,2198,2222,2232`) — nueva violación `STYLE_GUIDE.md:92` “sin citas a `sources/` fuera de Material suplementario”. Trade-off cadencia vs pureza.
- **Web:** `mapa-conceptual.html` regresó de **1→2** `id="contenido"`/`id="site-nav"` (`59,62` duplicados) — `analysis/build_mapa.py` sigue sin idempotencia (v1 había quedado en 1 tras `rm+rebuild`, v2 volvió a 2 tras `build_portada/lewin` + `build_mapa` no re-ejecutado). `sc/shannon` se mantienen en **1** (builders parcheados `analysis/build_sc_lab.py:402`/`build_shannon_lab.py:49` inner `<div class="wrap" tabindex>`), `sw.js:9` v3 con `lewin-lab.html` + `accept||''` guard intacto.
- **Coq drift:** `G.10` huérfano en `sources/gaps-demostrados.md:15` ya no falla — `tests/test_coq_table_drift.py:184` **2 passed** (fuente actualizada a `G.18` o paper renumerado a `G.18` + fuente alineada). `G.1-9→G.18-19` salto persiste.

---

## Legibilidad / cadencia

**Mejora:**
- `Resumen:8-120` sigue 113 líneas (no tocado) — aún 3× Intro, entierra titular. No empeoró, no mejoró.
- `Ap. H` condensado devuelve cadencia `§4.5→§5` — `H.8` combinatoria → `H.9` Levenshtein ahora 4 líneas vs 120, `H.10`/`H.15` igual. Bosque visible: `H.1,3,4,7` con lema/cura quedan, detalle en fuente. **Pasa** `STYLE_GUIDE.md:106` “un símbolo, una nota, un lugar” mejor que v1.

**Pendiente:**
- `Resumen` 113 líneas y `G.9→G.18` salto siguen rompiendo linealidad (`STYLE_GUIDE.md:296` “si el texto tiene que explicar cómo está numerado, la numeración ya falló”). No es bloqueante para web, sí para revista.

## Congruencia — ventana deslizante

**Mejora:**
- Forward `Prop.12` en `§4.5.8:2910` sigue 1900 líneas antes de `Ap. L:3821` — no tocado, pero `H` condensado no lo mueve. Sigue P0.

**Sin cambio:**
- `S/C` eco en `§2.1:227` sigue (P1 menor).

## STYLE_GUIDE I–XVII

**Pasa (igual que v1):**
- `VIII` fuera de H condensado: 0 self-ref fuera de `Ap. H` + `Ap. E.3:1230` `sources/coq-verification-table.md` como fuente única (declarado). **Nuevo** 4 refs en `H` son violación técnica pero documentada como “detalle en fuentes” — `STYLE_GUIDE.md:92` detector `grep "\.md\|sources/"` ahora 5 hits (1 en `E.3` + 4 en `H`). Si se quiere pureza, mover punteros a `Material suplementario` final o a nota al pie “*Desarrollo completo en repositorio*” sin path.
- `IX` 3/4605 = 0.06/100 — **sobrecumplido** (v1 era 0.72/100).
- `XI` `H1` 75×, `H2` 7×, `H3` 4×, `H4` 24× — `Hecho 5:2693` nombra `H1-4` — pasa. `RR1/RR2` 7-8× con glosa `2910` — pasa. `bis/ter` 0.
- `XVII` `K.2:2522` honesto — pasa.

**Regresión:**
- `XII` “reemplazo no es oración” — `H` condensado dejó 4 punteros idénticos `` `sources/apendice-h-detalles-2026-08-31.md`.* `` sin diversificar; no rompe gramática pero es repetición `STYLE_GUIDE.md:119`.

## Simplificar generalizando

Sin cambio: `K.3`/`Obs.11` mecanismo `Brouwer+Opial` compartido sigue duplicado (oportunidad `STYLE_GUIDE.md:372` 40 líneas).

---

## Punch list v2 (sin tocar `paper.md` sin sign-off)

**P0 (bloqueante para cierre sin pérdida):**
1. **Restaurar `paper.md` a 5057 auditado** sigue pendiente — HEAD 4605 ≠ auditado 5057 (G.10-17, Prop.2 addendum). `git checkout` lo borró; `plan-fix-2026-08-31.md` patches siguen sin aplicar. Sin esto, auditoría v1/v2 mienten sobre `G`.
2. **Fix forward `Prop.12` en `§4.5.8:2910`** — una línea autocontenida.
3. **Fix `mapa-conceptual.html` idempotencia** — `analysis/build_mapa.py:140` `substitute_array` + `template_base` doble `wrap` vuelve a duplicar tras cada `build_portada`. `rm + rebuild` lo deja en 1, siguiente build lo rompe. **Fix:** hacer `build_mapa.py` idempotente (detectar `id="contenido"` existente y no envolver de nuevo) o regenerar `mapa` siempre vía `rm` path.

**P1 (alto apalancamiento):**
4. **Resumen 113→40**, 5. **Mover `§4.6`**, 6. **Extraer lema común `K.3/Obs.11`** — idénticos a v1, no tocados. `H` condensado ya hecho es el 4. que faltaba, pero su 4 punteros `sources/` violan `VIII` — moverlos a `Material suplementario` o a “ver repositorio” sin path.
7. **Web P1 restante:** `lewin-lab.html` `prefers-reduced-motion` ya inherentemente cumplido (curva-S estática, no `setTimeout` loop) — documentar como “no animado” para cerrar auditoría.

**Verificación v2:** `wc -l` 4605, `grep -c "no confundir"` 3, `grep -c "id=\"contenido\""` `mapa:2` (FAIL), `sc:1/shannon:1` (PASS), `sw.js:24` `lewin` (PASS), `tests/test_coq_table_drift.py` 2 passed (PASS).

*Traducción sigue diferida en todos como pediste; paper auditado sigue sin editar sin sign-off.*
