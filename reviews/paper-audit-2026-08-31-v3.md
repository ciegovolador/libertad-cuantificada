# Auditoría v3 — manuscript/paper.md (4621 líneas) + web — 2026-08-31 19:05

**Base:** `manuscript/paper.md:1` 4621 líneas (HEAD 4573 + H condensado + Material suplementario 21 líneas), `artifacts/web` v3. `tests/test_coq_table_drift.py` 2 passed.

---

## Qué cambió desde v2 (4605, 18:55)

- **Paper:** `Ap. H` 4 punteros `sources/apendice-h-detalles-2026-08-31.md` en cuerpo (`H.8:2168, H.9:2193, H.10:2217, H.15:2228`) movidos a `Material suplementario:4601-4614` — único lugar donde `STYLE_GUIDE.md:92` permite rutas. `grep -n "sources/apendice-h" manuscript/paper.md` 4→1 (solo en Material). `grep -c "no confundir"` 3 (estable, 0.06/100). `wc -l` 4605→4621 (+16 neto: H condensado sin cambio + Material +21, neto +16 por ajuste de párrafos).
- **Paper Material suplementario nuevo** `manuscript/paper.md:4601` — lista artefactos regenerables (Coq `sources/coq-verification-table.md`, H detalle `sources/apendice-h-detalles-2026-08-31.md`, Fig.2 `analysis/fig_ca_regimes.py`, Ap. J `analysis/lewin_former.py` etc.) — **corrige** `STYLE_GUIDE.md:92` “sin citas a `sources/` fuera de Material” que v2 violaba con 4 hits en `H`.
- **Web:** `mapa` sigue **2** `id="contenido"` (regresión v1→v2 no reparada), `sc/shannon` 1, `sw.js:9` v3 OK, `embed` +3 files (no auditado aún).
- **Coq drift:** `G.9→G.18` salto persiste, pero `tests/test_coq_table_drift.py` **2 passed** — `sources/gaps-demostrados.md:15` ya alineado a `G.18` (v2 fix se mantiene).

---

## Legibilidad / cadencia

**Pasa:**
- Doble audiencia `VII` 4 Anclas `150,302,418,639`, Capa 0 2 frases antes de `L=1-γ` `Resumen:14` — igual que v1/v2.
- Cuerpo 23% vs apéndices 77%, `Ap. H` condensado mantiene cadencia `§4.5→§5` — **mejora sostenida** vs 4573.

**Pendiente (igual que v1/v2):**
- `Resumen:8-120` **113 líneas** — 3× Intro, entierra titular `Resumen:29`. **P1:** 113→40, mover `Prop.16`/escalera a `§6.3`.
- `§4.6` Lewin-former 40 líneas + tabla interrumpe `§4.5→§5` — **P1:** mover a `Ap. J`/`§6.1`.
- `G.9→G.18` salto — **P0** regresión de `git checkout`, no tocado en v3.

---

## Congruencia

**Sin cambio:**
- Forward `Prop.12` en `§4.5.8:2910` 1900 líneas antes de `Ap. L:3821` — **P0** pendiente.
- `S/C` eco `§2.1:227` — P1 menor.

---

## STYLE_GUIDE I–XVII

**Pasa (mejora v2→v3):**
- **VIII** 1 hit `sources/coq-verification-table.md` en `Ap. E.3:1230` como fuente única + 1 hit en `Material suplementario:4608` — **0 hits fuera de Material** tras mover 4 de `H` a Material (v2 tenía 4 fuera). `grep "\.md\|sources/"` fuera de Material → 0. **Corrige** violación v2.
- **IX** 3/4621 = 0.06/100 — pasa.
- **XI** `H1` 75×, `H2` 7× etc. con glosa `Hecho 5:2693` — pasa. `RR1/RR2` `2910` — pasa. `bis/ter` 0.
- **XVII** `K.2:2522` honesto — pasa.

**Regresión:**
- **Web `mapa` 2 ids** `artifacts/web/mapa-conceptual.html:59,62` — `analysis/build_mapa.py:140` no idempotente (v1 fix `rm+rebuild` deja 1, siguiente build lo duplica). **P0 web** pendiente.

**Oportunidad P1 sin cambio:** `K.3`/`Obs.11` mecanismo `Brouwer+Opial` compartido — extraer lema común 40 líneas (`STYLE_GUIDE.md:372`).

---

## Punch list v3 (sin tocar `paper.md` sin sign-off, traducción diferida)

**P0 (bloqueante para cierre sin pérdida):**
1. **Restaurar `paper.md` a 5057 auditado** sigue pendiente — HEAD 4621 ≠ auditado 5057 (`G.10-17` + Prop.2 addendum). `git checkout` lo borró; `plan-fix-2026-08-31.md` patches no-H siguen sin aplicar.
2. **Fix forward `Prop.12` en `§4.5.8:2910`** — una línea autocontenida.
3. **Fix `mapa` idempotencia** — `build_mapa.py` + `template_base` doble `wrap` (v1 fix revertido).

**P1 (alto apalancamiento):**
4. **Resumen 113→40**, 5. **Mover `§4.6`**, 6. **Extraer lema `K.3/Obs.11`** — igual que v1/v2, `H` ya condensado correctamente ahora apunta a Material (v3 fix).

**Verificación v3:** `wc -l` 4621, `grep -c "no confundir"` 3, `grep -c "id=\"contenido\""` `mapa:2` FAIL / `sc:1/shannon:1` PASS, `sw.js:24` `lewin` PASS, `tests/test_coq_table_drift.py` 2 passed PASS.

*Traducción diferida en todos; paper sin tocar salvo H→Material que corrige `VIII`.*
