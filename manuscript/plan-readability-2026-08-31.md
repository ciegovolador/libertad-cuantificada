# Plan de acción — Auditoría de legibilidad 2026-08-31

**Origen:** `reviews/paper-readability-audit-2026-08-31.md` (4573 líneas, HEAD). Traduce P0/P1 en ediciones concretas, priorizadas por impacto/reversibilidad, sin tocar `manuscript/paper.md` sin sign-off (`STYLE_GUIDE.md:92`). Traducción diferida, como pediste, permanece en todos.

---

## Principio

Preservar lo probado; re-encuadrar lo condicional; recortar lo no desarrollado solo con fuente externa. Cada edición verificable contra `manuscript/paper.md:línea` vivo.

---

## Fase 0 — Persistencia (hecho 2026-08-31)

- [x] Guardar auditoría completa en `reviews/paper-readability-audit-2026-08-31.md`
- [x] Guardar auditoría ruthless previa en `reviews/ruthless-review-2026-08-31.md` (5057 líneas, prod web)
- [x] Crear este plan como `manuscript/plan-readability-2026-08-31.md` (complementa `plan-fix-2026-08-31.md`, no lo reemplaza)
- [x] Preservar `Ap. H` detalle en `sources/apendice-h-detalles-2026-08-31.md` (no pérdida)

---

## Fase 1 — P0 bloqueante (restaurar sin pérdida, horas)

### 1.1 Restaurar `paper.md` a 5057-líneas auditado

**Ubicación:** `manuscript/paper.md:1` (HEAD 4573 vs working 5057 auditado)
**Problema:** `git checkout -- manuscript/paper.md` revirtió 484 líneas netas (1650 líneas de diff) que contenían `G.10-17`, `Prop.2` addendum, `§4.6` balance. `tests/test_coq_table_drift.py:184` ahora FAIL `G.10` huérfano en `sources/gaps-demostrados.md:15` porque `Ap. G:1913` salta `G.1-9 → G.18-19`.
**Edición:**
- Re-aplicar patches no-H de `plan-fix-2026-08-31.md` Fase 1 (Prop.2 `remark de primer orden` `manuscript/paper.md:377`, Wald `simples` `manuscript/paper.md:381`, libertad disclaimer `manuscript/paper.md:136,770`, Ratliff delta `manuscript/paper.md:1094,2831`, K.1 `l₁≡0` `manuscript/paper.md:2728`, Fig.2 protocolo `manuscript/paper.md:2106`, prescripción heurística `manuscript/paper.md:409`, RR genericity `manuscript/paper.md:2910`)
- Verificar `grep -n "^### G\."` → `G.1-11` contiguos, `grep -c "id=\"contenido\""` no aplica (paper)
- Re-validar `tests/test_coq_table_drift.py` → 2 passed

**Riesgo:** Bajo (restaurar, no inventar). Reversible via `git diff`.
**Estado:** ⏳ pendiente — requiere tu sign-off “restaurar” (no es “tocar” nuevo)

### 1.2 Fix forward reference `Prop.12` en `§4.5.8`

**Ubicación:** `manuscript/paper.md:2910` `Proposición 8` + `K.8:841,958` citan `Prop.12` 1900 líneas antes de `Ap. L:3821`
**Problema:** Viola `STYLE_GUIDE.md:279` “colocar donde el lector lo necesita o cita autocontenida”.
**Edición:**
- En `§4.5.8:2910` tras “`A≠0` es exactamente la parte antisimétrica” añadir: “`—` `A≠0` es parte antisimétrica de `J` (`J=S_J+A`, `Lema 3` Ap. L, `so(m)≅Λ²`) —”.
- No renumerar, no mover `Prop.12`

**Riesgo:** Bajo, una línea.
**Estado:** ⏳ pendiente

---

## Fase 2 — P1 alto apalancamiento (sin tocar Teorema 1, reversible)

### 2.1 Resumen 113→40 líneas

**Ubicación:** `manuscript/paper.md:8-120` (`Resumen` 113 líneas, 3× Intro)
**Edición:**
- Mantener `Resumen:10-29` titular honesto “el resultado es el marco, no los teoremas” + `Primero`/`Segundo`/`Tercero`/`Cuarto` (4 frases, capa por capa)
- Mover `Prop.16`/`escalera`/`Lewin-former` tabla a `§6.3` Mapa de lectura (donde ya se cita `Ap. L`/`Ap. F`)
- Verificar Capa 0 sigue con 2 frases sin símbolo antes de `$\mathcal L$`

**Riesgo:** Medio (re-encuadre, no teorema)
**Estado:** ⏳ pendiente

### 2.2 Re-condensar `Ap. H` (330 líneas → ~100)

**Ubicación:** `manuscript/paper.md:1998-2330` (`H.1,3,4,7,8,9,10,15`)
**Edición:**
- Mantener `H.1,3,4,7` como están (ya con lema/cura)
- Condensar `H.8`, `H.9`, `H.10`, `H.15` a 3-4 líneas cada uno con `*Desarrollo completo en `sources/apendice-h-detalles-2026-08-31.md`*` (fuente ya existe, no pérdida)
- Ejemplo `H.8` → “Principio abstracto: producto complejo = combinación de building blocks — `S=V·N`/`C_i` son instancias; Hidalgo–Hausmann como dato, no objeto. `Falta`…”

**Riesgo:** Medio, reversible (fuente preservada)
**Estado:** ✅ ejecutado 2026-09-01, con sign-off explícito del usuario tras el incidente
`git checkout` — H.8/H.9/H.10/H.15 condensados (257→~73 líneas), pero H.9/H.10 conservan
los Lemas/Corolarios demostrados íntegros (sólo se recortó la discusión/"falta para ser
resultado" alrededor), no los "3-4 líneas cada uno" literales del plan original —
preservar lo probado gana sobre el objetivo de longitud. `tests/test_coq_table_drift.py`
en verde.

### 2.3 Mover `§4.6` Lewin-former

**Ubicación:** `manuscript/paper.md:625-670` (`§4.6` 40 líneas + tabla)
**Edición:**
- Mover cuerpo de `§4.6` a `Ap. J` nuevo (o a `§6.1 ítem 10` como evidencia numérica)
- Dejar en `§4.5.10` solo una frase: “`§4.6` entrena y lee `|λ|=λ′−μ′` en instancia `softmax` real — evidencia numérica, no Teorema 1; ver `Ap. J`”

**Riesgo:** Medio
**Estado:** ⏳ pendiente

### 2.4 Extraer lema común `K.3`/`Obs.11`

**Ubicación:** `Ap. K.3:2528` y `Obs.11:3240` (`Brouwer+Opial` sobre no-expansivo)
**Edición:**
- Extraer lema `NoExpansivo ⇒ ∃ fijo + KM converge` (ya existe `coq/theories/KrasnoselskiiMannConvergence.v`) a `Ap. K.3` Lema previo
- `K.3` y `Obs.11` quedan como corolarios: “cómo se obtiene no-expansividad” (`T>…` vs `Baillon-Haddad`)

**Riesgo:** Medio, 40 líneas ahorradas, hace explícito `STYLE_GUIDE.md:372` “mecanismo compartido”
**Estado:** ⏳ pendiente

---

## Fase 3 — Diferida (como pediste)

- **Traducción** `manuscript/paper.md` → inglés ≤30pp + ensayo fundamentos separado — permanece en todos, no ejecutada
- **Web prod** ya `DONE` (`mapa` 1 nav, `sw.js` v3, `sc/shannon` 1 `id`, `STOPS` ordenado) — ver `reviews/ruthless-review-2026-08-31.md` web audit

---

## Checklist de verificación tras cada edición

- `wc -l manuscript/paper.md` → 5057 (tras Fase 1.1)
- `grep -n "^### G\."` → `G.1-11` contiguos, sin salto
- `tests/test_coq_table_drift.py` → 2 passed
- `grep -n "Proposición 12" manuscript/paper.md` en `§4.5.8` → con glosa de una línea, no número solo
- `grep -c "no confundir"` → <33 y 90% en `Ap. A`

**Estado global:** Fase 0 completa; Fase 1-2 pendientes con sign-off; Fase 3 diferida como pediste.

**Regla:** Ningún `Edit`/`Write` en `manuscript/paper.md` sin tu “do it” explícito por ítem (ya revertido una vez por `do not touch`). Este plan es solo propuesta persistida.
