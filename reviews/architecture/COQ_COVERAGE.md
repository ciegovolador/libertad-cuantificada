# Coq coverage map — `manuscript/paper.md` vs. `coq/theories/`

Fecha: 2026-07-10. Método: enumeración independiente de todo enunciado formal del paper
(Defs. 1–11, Obs. 1–8, Props. 2–17, Teorema 1, Lemas 1–3, Cors. 1–5, Hechos 1–5) y
lectura directa de las **declaraciones** `Theorem`/`Lemma`/`Definition` de los 11 archivos
`.v` (no sólo cabeceras), con grep explícito de `Admitted`/`Axiom`/`admit`. Cruce contra
`MATH_AUDIT.md`, `coq/README.md`, `coq/TEST_SUMMARY.md`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`
y los 27 `sources/*.md`.

## Veredicto

Confirmo el mapa del `MATH_AUDIT.md` re-derivándolo desde el código: **el Coq es real pero
estrecho**. Los 11 archivos de `theories/` compilan con **cero `Admitted`/`admit`** y el
único `Axiom` (`Stage4.v:217 Fact5_Borkar_two_time_scale_NOTE : True`) es de tipo `True`,
inofensivo — ningún hueco escondido. Se mecanizan de verdad **12 enunciados** del paper, varios
de ellos como instancia/caso especial (LQ 2×2, versión determinista, o `J` postulada como
`Definition` en vez de derivada). El resultado central — **Teorema 1 en dimensión general** —
y la mayor parte de la maquinaria de Bendixson/bivector/Poincaré–Bendixson (Props. 7, 9,
12–17, Cors. 3–5, Lema 2, y Lema 3 en dimensión general m) **no** tienen contraparte Coq;
los archivos lo declaran honestamente (falta de librería de álgebra lineal/análisis: sólo
`Coq.Reals`, sin MathComp/Coquelicot). Actualización 2026-07-10: `BivectorLagrange.v`
mecaniza ahora las Props. 10 y 11 en **dimensión general d** (identidad de Lagrange por
inducción, dependencia lineal ⟺ cuña nula en ambas direcciones) y el Lema 3 **sólo en
m=2** con el Corolario 2 en el caso LQ (conectado a `Stage4.v : A12/A21`). Cuatro de
los 11 `.v` (`Classification`, `PeriodicTable`, `ThreeReadingTable`, `SVDJacobianLyapunov`)
son **datos/taxonomía, no teoremas**. Las 27 notas de `sources/` no contienen ningún
resultado formal ausente del paper — son exposición de lo ya enunciado. El file-list de
`_CoqProject` coincide exactamente con `theories/` (11 archivos, ver §Build).

## Tabla de cobertura

| Enunciado del paper | Coq file : declaración | Cobertura | Prioridad |
|---|---|---|---|
| Def. 1–11 (campo, acoplamiento, libertades, Reina Roja, Clifford…) | — (Classification.v/PeriodicTable.v/ThreeReadingTable.v codifican taxonomía como tipos, no las definiciones matemáticas) | none | n/a (definiciones) |
| **Obs. 1** (conducta = atención, `b=S/Z`) | `FieldTheory.v : slogan_identity` | **full** (instancia escalar; vectorial se reduce componente a componente) | imported/covered |
| **Obs. 2** (no-identificabilidad a esfuerzo cte.) | `Pursuit.v : non_identifiability` | **full** (versión determinista) | covered |
| **Prop. 2** (test de dos niveles, γ) | `Pursuit.v : two_level_estimator` | **partial** (MVT real de `Coq.Reals`; sin el modelo de ruido/esperanza del enunciado) | partial |
| **Prop. 3** (juego lineal bilateral, pendientes reales) | `Continuation.v : eigenvalue_squared, two_step_slope` | **partial** — sólo (i) caso real `a·c≥0`, (iii), (iv); **(ii)** (convergencia ⟺ `|ac|<1`, filo `ac=1`) NO | partial |
| **Prop. 4** (continuación, nivel lineal, dim. general) | — | none | declared-out-of-scope (`Continuation.v:5-12`) |
| **Prop. 5** (AC clásico = atención a T→0) | — | none | declared-out-of-scope |
| **Prop. 6** (primer orden necesario no suficiente) | — | none | high |
| **Prop. 7** (descomposición + cotas de Bendixson, dim. general) | — | none | high |
| **Prop. 8** (persecución–evasión LQ, forma cerrada) | `Stage4.v : trJ_eq, detJ_eq, detJ_pos, regime_{convergente,ciclo,escape}, ciclo_omega, S_symmetric_part, A_antisymmetric_part, A_nonzero_at_regime_ciclo` | **partial** — (iii)(iv)(v) verificados pero `J` entra como `Definition` (no derivada de `𝓕_P,𝓕_E`); **(i)(ii)(vi)** NO; `hessians_are_one` es decorativo (`1>0`) | partial |
| 2×2 Routh–Hurwitz (alimenta **Prop. 13** / instancia 2×2 del **Teorema 1**) | `Stage4.v : root1_solves, root2_solves, rrp_forward/backward_real/complex, root_real_part_pos` | **partial** (sólo `m=2`, cuadrática `x²−tr·x+det` con `Cplx:=R*R` a mano) | partial |
| **Teorema 1** (estabilidad local, dimensión general) | — (sólo la instancia 2×2 vía `root_real_part_pos`) | none (general) | **high — resultado central** |
| **Prop. 9** (conflicto en el puente AC↔atención) | — | none | high |
| **Prop. 10** (simetría de κ) | `BivectorLagrange.v : ip_sym, wcoef_antisym, wsq_sym, prop10_iii, wsq_self_zero, wsq_left_zero` | **full** (dimensión general d; (iii) en ambas direcciones) | covered |
| **Prop. 11** (identidad de Lagrange para κ) | `BivectorLagrange.v : lagrange_identity` (+ `cross_sum`) | **full** (dimensión general d, inducción sobre `sum_f_R0`; sin estructura de Clifford, cuña vía fórmula de componentes) | covered |
| **Prop. 12** (bivector Reina Roja = retroalimentación pura; cota `|Im λ|`) | — | none | high |
| **Prop. 13** (criterio exacto `m=2` en vocabulario de bivector) | `Stage4.v` (vía el motor RH 2×2, `root_real_part_pos`) | **partial** (el criterio de signos sí; el envoltorio `det J=det S_J+‖B_A‖²` no está como teorema propio) | partial |
| **Prop. 14** (ortonormalidad innecesaria; cota `e^{−g/T}`) | — | none | partial |
| **Prop. 15** (`m=2`: caos acotado imposible; Poincaré–Bendixson) | — | none | declared-out-of-scope (necesita análisis) |
| **Prop. 16** (bivector a dimensión general; RH grado 3) | — | none | high |
| **Prop. 17** (test de dos niveles para sensibilidad de reglas) | — | none | partial |
| **Cor. 1** (eje γ, con signo) | `Continuation.v : gamma_axis_modulus, gamma_axis_table` | **partial** — sólo la **columna de módulos** (`|λ|=√|γ|` vs 1); la columna de destinos depende de Prop. 3(ii), NO | partial |
| **Cor. 2** (bivector de la Reina Roja) | `BivectorLagrange.v : corolario2_LQ_value, corolario2_LQ_bivector, corolario2_A_nonzero_iff, corolario2_A_zero_iff` | **partial** — caso LQ (m=2) completo, conectado a `Stage4.v : A12/A21`; la parte general-m y la restricción a modos `Re λ≤0` NO | partial |
| **Cor. 3** (bivector se anula bajo regla+lectura compartidas) | — | none | partial |
| **Cor. 4** (árbol de decisión completo `m=2`) | — (ensambla Prop. 13+Teorema 1+Def. 9, ninguno completo en Coq) | none | high |
| **Cor. 5** (las escalas se acoplan, LQ exacto) | — | none | partial |
| **Lema 1** (acotado ⇒ eventualmente periódico) | `Bisimulation.v : lema1_eventually_periodic, lema1_periodic_from, lema1_no_escape, not_NoDup_dup` | **full** (pigeonhole desde cero, sin `Finite` typeclass) | covered |
| **Lema 2** (regularidad/sensibilidad del equilibrio) | — | none | declared-out-of-scope (`Stage4.v` header; necesita IFT/análisis) |
| **Lema 3** (bivectores ↔ matrices antisimétricas) | `BivectorLagrange.v : iota_antisym, iota_inj, iota_surj, iota_add, iota_scale, iota_zero_iff, iota_action` | **partial** — sólo m=2 (el único caso que Cor. 2 instancia); dimensión general m y la identidad de conmutador de Clifford NO (necesitan estructura de Clifford graduada) | partial |
| **Obs. 3–8** | — | none | partial/imported |
| **Hecho 1** (Pérez–Barceló–Marinković 2021, transformer memoria) | — | none | imported (externo) |
| **Hecho 2** (Cook 2004, regla 110 Turing-completa) | — | none | imported (externo) |
| **Hecho 3** (Turing 1936, parada indecidible) | — | none | imported (externo) |
| **Hecho 4** (Culik–Yu 1988, clases de AC indecidibles) | — | none | imported (externo) |
| **Hecho 5** (Borkar 1997/2008, aprox. estocástica a dos escalas) | `Stage4.v:217 Axiom …_NOTE : True` (marcador, no prueba) | none | imported (externo) — declarado |

**Archivos Coq que son datos, no teoremas** (así se declaran): `Classification.v`
(tipos `Destiny`/`EpistemicStatus`/`RuleType`/`WolframClass`), `PeriodicTable.v`
(`blockA_table`/`blockB_table`), `ThreeReadingTable.v` (diccionario tri-lectura),
`SVDJacobianLyapunov.v` (vocabulario escalera de tres escalas). `Libertad.v` sólo importa
(`sanity_check : True`).

## Gaps de mayor valor a formalizar próximos (priorizado)

1. **Teorema 1 en dimensión general** — el resultado central del paper (estabilidad local
   ⟺ Jacobiano del juego positivo-estable); hoy sólo la instancia 2×2 LQ está mecanizada
   (`root_real_part_pos`). Requiere un criterio Routh–Hurwitz general (o MathComp).
2. **Prop. 7 (cotas de Bendixson, `J=S_J+A`, dim. general)** — carga a Cors. 2/4, Props.
   12/13/16; puramente algebraica sobre matrices reales, mecanizable sin análisis.
3. ~~Props. 10 y 11~~ — **hecho** (2026-07-10, `BivectorLagrange.v`, dimensión general d).
4. **Lema 3 en dimensión general m (bivector ↔ 𝔰𝔬(m))** — el caso m=2 (el que usa Cor. 2)
   ya está en `BivectorLagrange.v`; el caso general con el conmutador de Clifford
   ι(B)v=(Bv−vB)/2 necesita construir el álgebra graduada desde cero.
5. **Prop. 8(i)(ii)(vi) — derivar `J` desde `𝓕_P,𝓕_E` y `x*(θ)`** — cerrar el hueco de que
   `Stage4.v` postula `J` como `Definition`; convertiría una verificación algebraica en una
   derivación genuina del enunciado.
6. **Prop. 3(ii) + columna de destinos del Cor. 1** — el único pedazo dinámico faltante de
   Continuation.v (convergencia ⟺ `|ac|<1`, filo `ac=1`); sin él, Cor. 1 queda a medias.
7. **Prop. 13 como teorema propio (`det J = det S_J + ‖B_A‖²`, criterio de estabilización
   giroscópica)** — el motor RH ya está; falta el envoltorio en vocabulario de bivector que
   el paper realmente enuncia.
8. **Prop. 16 a `m=3` (RH grado 3, `det J = det S_J + ωᵀS_Jω`)** — extensión natural del motor
   2×2 de Stage4.v; el paper ya da el álgebra y dos contraejemplos verificables.

`Prop. 4`, `Prop. 5`, `Prop. 14`, `Prop. 15`, `Lema 2` quedan **fuera de alcance declarado**
(necesitan Coquelicot/análisis: IFT, exponenciales, Poincaré–Bendixson) — prioridad menor
por ser honestas sobre el hueco.

## Math en `sources/` sin contraparte en paper.md ni Coq

Ninguna. Los 27 `sources/*.md` son notas de trabajo y exposición; cada afirmación formal
(incluidas las marcadas ⊢ en `NUCLEO.md` líneas 91–102, 126) mapea a una Prop./Cor./Lema
ya en el paper. `caso-autovector-y-general.md` discute el caso general (SVD, no
diagonalizable, no cuadrado) de forma **cualitativa/expositiva** — no enuncia un teorema
más fuerte que el paper; es glosa, no resultado. `formula-sc-transformers.md`,
`algebra-clifford.md`, `svd-jacobiano-lyapunov.md` etc. desarrollan el álgebra que el paper
resume, sin claims independientes. No hay resultado que viva sólo en `sources/`.

## Chequeo build (`_CoqProject` vs `theories/`)

Coinciden exactamente: `_CoqProject` (`-Q theories Libertad`) lista los 11 `.v`
(`FieldTheory, Pursuit, Continuation, Stage4, Classification, PeriodicTable, Bisimulation,
SVDJacobianLyapunov, ThreeReadingTable, BivectorLagrange, Libertad`) y `ls theories/` da esos 11. **Ningún
archivo huérfano ni faltante.** `coq/dune` declara `(coq.theory (name Libertad))` y advierte
que no se verificó contra un `coqc` real (sólo jsCoq/WASM vía `check.sh`). `tests/` está
fuera del `_CoqProject` y no compila (9/9 fallan, único `Admitted` del repo en
`PursuitTests.v`) — correctamente excluido del build y ya advertido en README/TEST_SUMMARY.
