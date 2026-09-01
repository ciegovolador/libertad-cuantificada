# Auditoría de legibilidad, cadencia, congruencia y STYLE_GUIDE — manuscript/paper.md (4573 líneas, 2026-08-31)

**Fecha:** 2026-08-31
**Base:** `manuscript/paper.md:1` (4573 líneas, HEAD, venv active) — tras `git checkout` que revirtió working directory de 5057 a 4573
**Método:** `wc -l` + `grep -n` detectores `STYLE_GUIDE.md:92,116,208,262` + ventana deslizante `§1-§7` + `Ap. A-M`, sin editar. Verificación `tests/test_coq_table_drift.py`.

---

## 1. Cadencia y legibilidad lineal — bosque, no árboles

**Pasa:**
- **Doble audiencia capas 0-3 intactas** `STYLE_GUIDE.md:68`. `Resumen:10-15` abre con 2 frases sin símbolo antes de `$\mathcal L=1-\gamma$` (`Resumen:14`) — mínimo Capa 0 cumplido; 4 Anclas `manuscript/paper.md:150,302,418,639` una por sección mayor. Capa 2 no diluida.
- **Cuerpo vs apéndice** `STYLE_GUIDE.md:36` — cuerpo `§1-§7:118-1161` (~1040 líneas, 23%) solo enunciados con puntero `*(Demostración: Apéndice G.n)*` `manuscript/paper.md:283,381,505`; mecánica en `Ap. G:1913` y `Ap. K:2744` inline (permitido).
- **Mapa de lectura** `§6.3:1038` justifica orden `A→B→C→D→E→F→G→H→I→K→L→M` (J omitida a propósito) — `STYLE_GUIDE.md:118` cumplido.

**P0 — Regresión:**
- **Resumen 113 líneas** `manuscript/paper.md:8-120` — 3× Intro (`27` líneas). Entierra titular honesto `Resumen:29` bajo taxonomía `Prop.16`/escalera. **Fix:** Resumen ≤40 líneas, mover `Prop.16`/`escalera` a `§6.3`.

**P1:**
- **`Ap. G numeración rota`** `manuscript/paper.md:1913` `G.1-9` salta a `G.18-19` (Lema 1/Prop.1). `G.10-17` desaparecidos tras `git checkout` (HEAD 4573 vs working 5057 auditado). `tests/test_coq_table_drift.py:184` ahora **FAIL** `G.10` huérfano en `sources/gaps-demostrados.md:15`. Viola `STYLE_GUIDE.md:296`.
- **`Ap. H` 330 líneas** `manuscript/paper.md:1998-2330` 7 entradas con lemas demostrados inline — cadencia se corta. Ya condensado en `sources/apendice-h-detalles-2026-08-31.md` pero `paper.md` restaurado lo trae completo. **P1:** re-condensar.
- **`§4.6` desbalance** `§4.6:627-670` *Lewin-former* interrumpe `§4.5→§5` con tabla + advertencia. **P1:** mover `§4.6` a `Ap. J`/`§6.1`.

---

## 2. Congruencia — ventana deslizante

**P0:**
- **Forward reference `Prop.12`/`Cor.4`** `manuscript/paper.md:841,958,2015` en `§4.5.8`/`K.8`/`F.3` — 1900 líneas antes de `Ap. L:3821` donde se define. Viola `STYLE_GUIDE.md:279`. **Fix:** en `§4.5.8:2910` añadir cita autocontenida de una línea.
- **G.10 desaparecido** — ver cadencia P0 arriba.

**P1:**
- **S/C partición** `Ap. A:1177` `S/C` dos lecturas `no confundir` + `§2.1:227` repite “La misma notación S/C reaparece… ver Apéndice A”. `STYLE_GUIDE.md:116` “un símbolo, una nota, un lugar” — eco innecesario.

---

## 3. STYLE_GUIDE I–XVII — muestreo

**Pasa:**
- **VIII No self-reference** `manuscript/paper.md:1146` solo `` `sources/coq-verification-table.md` `` en `Ap. E.3`/`§6.4` como fuente única — fuera de `Material suplementario` pero declarado como “no repetido aquí (`STYLE_GUIDE §VIII`)”. `grep` fuera de material 0.
- **IX Cautela** `grep -c` → `33`/`4573` = 0.72/100 (<2/100 umbral) y 90% en `Ap. A`.
- **XI Siglas** `H1` 75× con glosa `—el umbral rápido-lento` en `Resumen:63` y `Hecho 5:2693`; `H2` 7×, `H3` 4×, `H4` 24× primera individual en `Hecho 5:2693-2698`; `RR1/RR2` 7-8× con `RR1 —abreviatura de la Reina Roja escalar—` `manuscript/paper.md:2910`; `bis/ter` 0×.
- **XII Reemplazo no es oración** — no hay `Segundo:` sin `Primero:`.
- **XVII Mecanismo correcto** `Ap. K.2:2522` ahora honesto — bug `ℱ` cuadrática corregido.

**P1:**
- **IV Cuerpo solo afirmaciones** — `Demostración:` en cuerpo son solo punteros `manuscript/paper.md:283` etc. — pasa, pero `Ap. G` salto `G.9→G.18` rompe “mismo orden”.
- **VII d) Glosa a primer uso** — `γ` con glosa en `§3.1:336` — pasa.

---

## 4. Simplificar generalizando — STYLE_GUIDE.md:359

**Oportunidad P1:** `K.3` (`T>‖Wq‖…` vía `Popoviciu+Cauchy-Schwarz`) y `Obs.11` (`c<0` vía `Baillon-Haddad`) cierran **(H1) de un jugador** con misma maquinaria `Brouwer+Opial` (`coq/theories/KrasnoselskiiMannConvergence.v`). Paper lo admite en `Obs.11:3240` entre paréntesis, pero mantiene dos derivaciones completas. Extraer lema `NoExpansivo ⇒ ∃ fijo + KM converge` ahorraría ~40 líneas.

---

## 5. Punch list priorizado (sin editar sin sign-off)

**P0 (bloqueante para cierre sin pérdida):**
1. **Restaurar `paper.md` a 5057-líneas auditado** — re-aplicar `plan-fix-2026-08-31.md` patches no-H. Sin esto, auditoría miente y `G.10` huérfano persiste.
2. **Fix forward `Prop.12` en `§4.5.8:2910`**

**P1 (alto apalancamiento):**
3. **Resumen 113→40 líneas**, 4. **Re-condensar `Ap. H`**, 5. **Mover `§4.6` Lewin-former**, 6. **Extraer lema común `K.3/Obs.11`**

**Traducción** diferida en todos como pediste; web ya prod-ready.

*Verificación:* `wc -l` 4573, `grep -n` detectores, `tests/test_coq_table_drift.py` 1 fail (G.10 huérfano) confirma regresión.
