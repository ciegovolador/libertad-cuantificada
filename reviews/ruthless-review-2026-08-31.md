# Revisión independiente — manuscript/paper.md (5055 líneas, 31-08-2026, español)

**Manuscript:** `manuscript/paper.md` (5055 líneas, ~411 KB, español)
**Reviewer stance:** top general-mathematics / mathematical-foundations journal, ruthless rigor.
**Verification performed:** lectura completa de 5055 líneas contra estado vivo + greps de consistencia (`grep -n "\.md\|sources/\|NUCLEO"`, `grep -n "Demostración:"`, `grep -n "incondicionalmente"`, `grep -n "no confundir"`) + cotejo `sources/coq-verification-table.md` vs `§6.4` + muestreo de pruebas `G.6`, `K.3`, `K.13`.
**Fecha:** 2026-08-31. Base: commit vivo `paper.md` 5055 líneas (tras cierres `K.3` Banach general-R, `Obs.11` Baillon-Haddad, `K.14` tracking).

---

## 1. Recomendación

**Rechazo en forma actual para revista de matemática pura top; R&R fuerte y defendible para revista interdisciplinaria / sistemas dinámicos / fundamentos-ML tras recorte y traducción.**

Razón no es incorrección — lo probado está probado y, inusualmente, marcado honesto. Razón es **densidad de novedad vs longitud y desajuste objeto-teorema**: el contenido de teorema nuevo es delgado para 80+ páginas equivalentes, y el teorema insignia sigue condicional con hipótesis vacía (de hecho **falsa en entorno abierto**, `Obs.7:3620` + `Obs.8:3628`) sobre el objeto que lo motiva (*softmax*). Esto no se cura con más cautelas — ya están — sino con recorte estructural, re-encuadre y un teorema discreto→continuo incondicional o un coeficiente de Hopf computable.

---

## 2. Calibración — lo que es genuinamente fuerte

1. **Corrección interna.** `G.6:2191` (`M²=ac·I`, `δ_{2m}=(ac)^m δ0`), `G.8:2212`, `K.3 Lema Banach:2830` (cota `||Db||≤||Wq||·||Wk||·||Wv||R_E²/T`, valor medio vectorial, `||D_xF||≤(1-α)+αc<1`), `K.13 Obs.11/11bis:3557,3752` son elementales pero correctos. No se halló error aritmético en muestreo.
2. **Honestidad como método.** Declara condicionalidad a `(H1)-(H4)` ya en `Resumen:66-69`, degrada *softmax* libre a problema abierto `Resumen:77-79,92-98`, declara falsedad en bola abierta `Resumen:94-97` + `K.4 cuarto aviso:3027-3045` + `Alcance Teorema 1:2934-2964`. Raro y valioso. `grep "incondicionalmente"` → 0 — el sobre-anuncio previo ya está corregido.
3. **LQ cerrado.** `Prop.9:3370` tricotomía `c0-a0≶2` + `Cor.1:514` (`|λ|=√|γ|`) + `Prop.12:det=detS+||B||²` son limpios y autocontenidos. Es el mejor objeto matemático del paper — no el Teorema 1.
4. **Coq a escala inédita en esta literatura.** `§6.4:1281` partición `⊢/◐/∅` ya no es eslogan: 94 teorías WASM / ~22k líneas + 31 nativas, `0 Admitted` en núcleo, tabla en `sources/coq-verification-table.md` como fuente única. `K.3 Banach` cierre general-`R` `2830-2853` y `Obs.11` Baillon-Haddad con `SatiatedDescentLemma` son cierres reales desde la última ronda.
5. **`Prop.16:59` autodominancia de Gram.** `g:=min_i(<Ci,Ci>-max_{j≠i}<Ci,Cj>)>0` generaliza `Prop.1` sin ortonormalidad, con cota exponencial `2Vmax(m-1)e^{-g/T}` y `g≥½min||Ci∧Cj||²`. Elemental pero útil, y corrige `G.11:2240` que asumía ortonormal.

---

## 3. P0 — bloqueantes para top matemática pura (no curables con redacción)

### P0-1 — Teorema 1 es composición de resultados importados; delta a nivel teorema es nulo.

`K.5 Hecho 5 (Borkar 1997/2008:3090)` + `Teorema 1:3177` (Lyapunov converso para `M=-J`, Khalil 2002 cap.4) + `Prop.7 Bendixson 1902` es exactamente la teoría de Ratliff–Burden–Sastry 2016 / Mazumdar–Ratliff–Sastry 2020 citada en `§6.2:1094`. Falta el párrafo de una página **"Relación con Ratliff et al. y Borkar"** que fije qué hipótesis/conclusión/objeto difiere. Si tras escribirlo nada difiere, `Teorema 1` debe degradarse a `Proposición (especialización de [Ratliff-MRS 2020] al campo de Def.1)` y promocionar `Prop.9`.

Verificación: `K.17:3188` cita prueba `Apéndice K.17` pero es construcción estándar `P=∫e^{M^T t}e^{Mt}dt`. Ninguna hipótesis nueva sobre el juego.

**Fix:** 1 página en `§6.2` o tras `Teorema 1:3188` pinning delta exacto.

### P0-2 — Lengua y longitud = desk reject.

5055 líneas (~80pp equivalentes), español, `§6.3:1208` y `Apéndices A-M` ocupan ~60% del PDF. Revistas top son **English-only** y exigen ≤30pp. No es juicio sobre matemática.

Verificación: `wc -l manuscript/paper.md` → 5055.

### P0-3 — Hipótesis del teorema insignia vacía sobre objeto insignia, aun tras honestidad.

`Alcance Teorema 1:2934-2945` y `K.4:3027-3045` ahora dicen explícitamente: ninguna clausura establece `(H1)` para `F` acoplado de `Def.7` (`x=(p,p',E,E')`); `K.3` y `Obs.11/11bis` cierran sólo **subsistema de un jugador con entorno congelado**. Falta `small-gain` sobre `||D_E b^P||,||D_p b^E||` no intentado. `Resumen:77-79` ya no vende `K.2` como cerrado — bien — pero el titular sigue siendo "marco para atención" cuyo teorema central no aplica a atención.

Verificación: `grep -n "queda abierto" manuscript/paper.md` → `K.2:2743` `abiertos`, `Resumen:77` `queda abierto`, `K.10:2767` `sin resolver`.

### P0-4 — Iterado real vs EDO: `Hecho 5` exige pasos decrecientes, implementación usa pasos constantes.

`K.5:3116-3125` y `§5 ítem 1(a):791-830` lo declaran; `K.14:3120` invoca *tracking* `O(η_s/η+η_s)` **condicional a (H1) local uniforme (A1-A3)** — misma circularidad. Sin teorema incondicional discreto→continuo con constantes explícitas, el objeto probado (flujo) no es el que corre.

Verificación: `sources/coq-verification-table.md:132` fila `K.14` marca `◐` — núcleo cuantitativo `⊢`, ensamblaje `∅`.

---

## 4. P1 — alto apalancamiento (exigibles en R&R interdisciplinario)

### P1-1 — `Prop.2:377` sobresoldada como estimador.

`E[γ̂]=γ(ξ)` es existencia de valor medio, no insesgadez en `v0`; sesgo `γ(ξ)-γ(v0)` depende de `u''` desconocida. No hay varianza/consistencia ni `Δv` óptimo (tradeoff sesgo-varianza). Wald `§3.2:396` cubre `H0:γ=γ0 vs γ=γ1` simples, no estimación compuesta de `γ` continuo. Misma crítica aplica a `Prop.5/10`.

Fix: degradar retórica "la libertad se mide" a remark de primer orden o desarrollar estadística (varianza `σ²/Δv²`, consistencia `Δv→0, N→∞`).

### P1-2 — `Apéndice K.1:2726` forma normal de Hopf no computa nada.

En LQ `ḡ=Jθ` es exactamente lineal — término cúbico idénticamente cero — umbral `c0-a0=2` es centro lineal degenerado (`Prop.9(iv)` órbitas cerradas exactas), no Hopf con `l1` computable. En *softmax* no hay forma cerrada. `K.1:2733` da procedimiento `l1` que nunca se evalúa. Bien declarado, pero entonces `K.1` debe ser remark de un párrafo o construir la **extensión no lineal mínima** de `Prop.9` donde `l1` sí sea computable.

### P1-3 — "Ciclo exacto" frágil.

`Prop.9(iv) ω²Δfast=2` + `H.7:2304` es medida cero, destruido por cualquier `S_J≠0` (`Prop.12`/`H.1 SGA` ya lo muestra). Titular sin calificador `no-genérico` induce lectura de que borde de *softmax* cicla.

### P1-4 — Clifford no es load-bearing.

`Prop.12/13/14` (`detJ=detS_J+||B_A||²`, `trJ=trS_J`, `Poincaré-Bendixson m=2`) son `ring` + Bendixson + `tr(AS)=0` (`Prop.14(i)`). `Def.10/Lema 3` iso `Λ²≅so(m)` no se necesita para enunciar ni probar ninguno; es barniz expositivo sobre `J=S_J+A`. Si la estructura debe quedarse, exhibir un resultado que **no** se obtenga sin ella.

Verificación: `coq/TEST_SUMMARY.md` filas `BendixsonGeneralDim`, `Proposicion13BivectorGeneralDim` — probados sin `CliffordAction`.

### P1-5 — Definición de libertad sin anclaje axiomático.

`Def.4:346 L=1-γ`, `Def.5:462 |λ|=1` + `§6.2:1101` citan Pattanaik-Xu/Sen/Carter/Sugden/van Hees como **género distinto** (`deriva local vs ranking de conjuntos`) sin recuperar desiderata (monotonía por inclusión, axiomas Pattanaik-Xu) ni disclaimer de término técnico. Título "Libertad cuantificada" queda sin carga filosófica.

### P1-6 — Protocolo Figura 2.

`F.3:2104` correctamente marca `Λ` en AC como `≈` empírico. Falta protocolo reproducible por celda `≈` de `E.3` (tamaño lattice, semilla, transitorio, estimador `Λ` por *damage spreading* vs Jacobiano, ejemplar citado por celda).

### P1-7 — `Observación 11bis:3752` local en `p` y en `V`.

`NearTiedLineLocalStability` + `TiedLineMultiRegionInstance` + `LinearizationImpliesLocalStability` cierran estabilidad **en bola `K` acotada** (no global) y en entorno de `V`. `K.13:3836` lo declara — bien — pero `Resumen:90-92` debe repetir "local en `p`, entorno de `V`", no sólo "entorno abierto".

### P1-8 — Coq partición ya honesta, riesgo de drift.

`§6.4:1286` declara partición exhaustiva. `grep -c "⊢|◐|∅" → 50` marcas ahora con `K.2→∅` reparado (`STYLE_GUIDE XVII` incidente `LinearAttention.v` ya corregido: `K.2:2798` `∅`). Verificar con `tests/test_coq_table_drift.py`.

---

## 5. P2 — pulido

- **Anclas intuitivas.** 4 bloques `manuscript/paper.md:150,302,418,639` textbook-style. En artículo de revista, párrafos normales.
- **Cautelas.** `grep -c "no confundir" → 4` ahora sólo en `Apéndice A` — correcto (`STYLE_GUIDE IX`).
- **Sufijos `bis`.** `Obs.11bis` única excepción — aceptable (`STYLE_GUIDE XIII`).
- **Referencias.** 143 entradas, DOIs reales. Blogs `Weco 2026:132`, `Wolfram 2026:136,137`, `Chen 2026:29` ahora `"no revisado por pares"` — bien.

---

## 6. Qué cambió desde `review-ruthless.md` / `review-ruthless-2.md`

| Hallazgo previo | Estado vivo 2026-08-31 |
|---|---|
| `K.2` vendido como `ℱ` cuadrática + Hessiano constante | **Corregido.** `K.2:2743` `Estatus: abiertos`, `Resumen:77` `queda abierto` |
| `Resumen` "incondicionalmente en η" vs `Obs.11 η<η*` | **Corregido.** `grep "incondicionalmente"` → 0 |
| `(H1)` `K.3/K.13` como cierre de `F` acoplado | **Corregido.** `K.4:3027-3045` distingue `F` acoplado vs 1-jugador |
| `Brouwer` sin acotación, `α∈(0,1]` | **Corregido.** `K.3:2815` exige `K` acotado, `α∈(0,1)` |
| `Baillon-Haddad` sin entrada | **Corregido.** `Referencias:5` |
| `H` 15 entradas manifiesto | **Podado.** 7 entradas con lema propio |

Patrón `B.1` ("auditoría de claims del Resumen") sigue sin checklist mecánico — único proceso pendiente.

---

## 7. Plan de revisión concreto (orden de prioridad)

1. **Añadir párrafo "Relación con Ratliff-MRS & Borkar"** (1 página) y decidir si `Teorema 1` se degrada.
2. **Probar *tracking* a pasos constantes incondicional** o restringir todo a pasos decrecientes en título/abstract. `K.14` condicional no alcanza.
3. **Cortar `H` y `M` o spin-off.** `§6.1:1401` ya dice que nada de `§2-§5` depende de ellos. Ahorra ~40% longitud.
4. **Recortar `L` a álgebra lineal** — dejar `Prop.12/13/14/16` con pruebas `ring`/`Bendixson`, relegar `Def.10/Lema 3` a remark.
5. **Computar `l1` en extensión mínima de `Prop.9`** (cúbica en `ℱ̄`) o recortar `K.1` a remark. Es el teorema nuevo de mayor valor disponible.
6. **Desarrollar o degradar `Prop.2`.** Varianza, consistencia, `Δv` óptimo; o titular "remark de valor medio".
7. **Fijar estatus de `libertad`.** O recuperar monotonicidad/cardinalidad, o disclaimer técnico.
8. **Split + traducción.** Artículo ≤30pp en inglés (Teorema 1 honesto + LQ + `Obs.7/8` negativo + Gram + Coq) + ensayo de fundamentos separado.

*Sin 1+2+8 el paper sigue rechazado en top puras por forma, aun con matemática correcta. Con 3+8 es fuerte candidato en `SIAM Review` (expositivo), `Physica D`, `J. Nonlinear Sci.` o venue fundamentos-ML.*

---

*Preparado tras lectura completa de 5055 líneas y verificación contra estado vivo. Ningún claim descansa en valor recordado.*

