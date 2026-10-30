src: investigación + mecanización propia (Claude Code, sesión 2026-08-22)
title: El "muro espectral" (Proposición 14(iv), Teorema 1 P≻0) — qué bloquea de verdad, qué se cerró instalando números complejos nativos
o/: Claude Code

# Contexto

Este proyecto cita el mismo bloqueo — "teoría espectral general para matrices reales no
simétricas" — como la razón para diferir dos ítems distintos, repetidamente, desde hace
semanas: **Proposición 14(iv)** (Apéndice L: `det J = det S_J · ∏_k(1+μ_k²)`, con `±iμ_k`
los autovalores de una matriz antisimétrica conjugada por `S_J^{-1/2}`, dimensión general
`m`) y **Teorema 1(i)**'s existencia de `P≻0` resolviendo la ecuación de Lyapunov para un
`J` positivo-estable general. El propio `PsdRepeller.v` (2026-08-21) documenta el límite:
"Coq.Reals only, no complex numbers", y el mismo texto se repite, casi palabra por
palabra, en `NearTiedLineLocalStability.v`, `MonotoneForcesGradientTied.v`, y en
`TODOS.md`'s entrada del 2026-08-21 sobre la Vectorization Audit.

Hasta esta sesión, nadie había verificado esa afirmación contra el toolchain nativo real
(`opam switch libertad-coq`, Rocq 9.1.1 + mathcomp) — se repetía como hecho conocido, sin
comprobar si el switch nativo, que sí carga mathcomp-algebra/analysis/field, realmente
carecía de números complejos o si sólo faltaba instalar un paquete.

Disparador inmediato, mismo día: `sources/campo-libre-ataque-plan-2026-08-22.md` (el plan
de ataque a la estabilidad rápida para el campo libre) cita este mismo muro en su sección "Ceiling" como
razón por la que un diagrama de fases completo queda fuera de alcance — trabajo genuinamente
distinto del de ese plan (no es parte del ataque a la estabilidad rápida), pero el mismo objeto citado ahí
como "diferido correctamente". Este documento es el que investiga si esa deferencia seguía
siendo necesaria.

# 1. Investigación: ¿el toolchain nativo tiene lo que hace falta?

**Hallazgo 1 — sí hay teoría espectral general, pero necesita un cuerpo algebraicamente
cerrado.** `mathcomp/algebra/spectral.v` (ya instalado, `coq-mathcomp-algebra`) tiene
`eigenvalue_closed` (todo operador en dimensión `n>0` sobre un `numClosedFieldType` tiene
al menos un autovalor), descomposición de Schur, matrices unitarias/normales — exactamente
lo que Proposición 14(iv) necesita. Pero está parametrizada sobre un `numClosedFieldType`
abstracto.

**Hallazgo 2 — el único `numClosedFieldType` instalado (`algC`) es el cuerpo equivocado.**
`algC` es la clausura algebraica de ℚ (números algebraicos, contable) — **no** contiene
`Coq.Reals.R` (que tiene `π`, `e`, transcendentes). No hay ningún módulo `complex.v`/`R[i]`
instalado, y no está en la lista de paquetes ya presentes.

**Hallazgo 3 — tampoco hay exponencial de matriz.** `mathcomp-analysis` (instalado, 1.16.0)
trae una biblioteca de análisis real genuinamente grande — integración de Lebesgue
completa (`lebesgue_integral*.v`), teoría de la medida, `derive.v`, `normedtype.v` — pero
**ningún** `expmx`/exponencial de matriz ya construido. Los ingredientes existen (series de
potencias sobre un módulo normado vía `pseries`/`normed_module.v`), pero nadie los había
ensamblado; construirlo desde cero (serie, convergencia absoluta, caracterización como
solución de la EDO matricial) es un proyecto de varios días, no de una sesión.

**Conclusión de la investigación**: las dos rutas clásicas a `P≻0` (fórmula integral
`P=∫₀^∞e^{Jᵀt}Qe^{Jt}dt`, necesita exponencial de matriz + integral impropia; ruta
algebraica del operador de Sylvester, necesita autovalores complejos de `J`) están
**ambas** genuinamente bloqueadas — la primera por falta de exponencial de matriz e
integración impropia (Coquelicot tampoco está instalado, mismo problema que en WASM salvo
que aquí SÍ hay Lebesgue), la segunda por falta de números complejos. Esto confirma, con
evidencia concreta y no sólo por repetición, por qué este proyecto ha diferido el ítem
correctamente cada vez que apareció.

# 2. Acción: instalar lo que realmente falta

`rocq-mathcomp-real-closed` (2.0.6) **sí existe en el repositorio opam** aunque no estaba
instalado. Provee `mathcomp/real_closed/complex.v`: la construcción `R[i]` (`complex R`)
para cualquier `R : rcfType` (cuerpo real cerrado), incluyendo la prueba de que `R[i]` es
algebraicamente cerrado (`Field_isAlgClosed.Build R[i] complex_acf_axiom`, línea 1239 de
`complex.v`) — es decir, el Teorema Fundamental del Álgebra para esta construcción, ya
probado en la biblioteca, no algo que hubiera que rehacer.

**El paso decisivo**: `Coq.Reals.R` ya está registrado como `rcfType` en
`mathcomp/reals_stdlib/Rstruct.v` (`Num.RealField_isClosed.Build R Rreal_closed_axiom`,
línea 380) — este proyecto ya dependía de esa instancia para todo su trabajo nativo
existente (`SlowGameStability.v`, `OperatorNormAttention.v`). Eso significa que
`(Coq.Reals.R)[i]`, una vez instalado `real-closed`, es un **`numClosedFieldType`
genuino** sobre los números reales reales de este proyecto — no un cuerpo distinto, no una
aproximación. `mathcomp/algebra/spectral.v` queda directamente utilizable.

```
opam install -y rocq-mathcomp-real-closed
```

Instalado en el switch `libertad-coq` (2026-08-22), sin tocar el switch base `coq` ni
ningún otro proyecto.

# 3. Lo que se cerró con esto

## 3.1 Cita explícita para Teorema 1(i)'s `P≻0`

No se derivó `P≻0` desde cero (los dos bloqueos de la sección 1 siguen en pie incluso con
números complejos — el bloqueo de `P≻0` era sobre todo de exponencial de matriz/integral,
no de números complejos puros). Lo que sí se hizo: reemplazar la nota "importado, mismo
estatus que Hecho 5/Borkar" por una cita real y verificable — Horn, R. A. y Johnson, C. R.
(1991). *Topics in Matrix Analysis*. Cambridge University Press, doi:10.1017/CBO9780511840371,
§2.2 (Teorema 2.2.1 y su recíproco, Teorema 2.2.3): el teorema clásico de Lyapunov,
existencia y unicidad de `P≻0` simétrica dado `J` con todo autovalor de parte real
positiva y `Q≻0` simétrica. Añadido al encabezado de
`coq/theories/Teorema1LocalStabilityAssembled.v` y a la fila de Teorema 1 en
`sources/coq-verification-table.md`.

## 3.2 `AntisymmetricPurelyImaginary.v` — la pieza foundacional de Proposición 14(iv)

Proposición 14(iv) da por sentado que los autovalores de una matriz real antisimétrica
son de la forma `±iμ_k` (puramente imaginarios) — ese hecho en sí mismo nunca se había
mecanizado en este proyecto (ni WASM ni nativo), pese a ser el punto de partida de todo
el enunciado.

**Teorema mecanizado** (`coq/theories_native/AntisymmetricPurelyImaginary.v`,
`antisym_eigenvalue_purely_imaginary`): para `A : 'M[R]_n` real con `A i j = -A j i` para
todo `i,j`, embebida en `C := R[i]` como `Ac`, todo autovalor `a` de `Ac` (con autovector
`v`, `v *m Ac = a *: v`, `v≠0`) satisface `a + a^* = 0`, es decir `Re a = 0`.

**Prueba, elemental, sin descomposición espectral**: con
`dot := Σᵢ vᵢ·v̄ᵢ` (real, `>0` porque `v≠0` — un índice con `vᵢ≠0` existe por `rV0Pn`, cada
término es `≥0` por `mul_conjC_ge0`, el término no nulo es `>0` por `mul_conjC_gt0`),

```
lhs  := Σᵢ (v·Ac)ᵢ · v̄ᵢ = a · dot
rhs' := Σᵢ vᵢ · ((v·Ac)ᵢ)^* = a^* · dot
```

Expandiendo `rhs'` como doble suma sobre las entradas de la matriz e intercambiando los
dos índices de sumación (`exchange_big`), usando sólo que `A` es antisimétrica y que sus
entradas son reales (iguales a su propio conjugado, `conj_Creal` + `complex_realP`),
`rhs' = -lhs` exactamente. Combinando: `a^*·dot = -a·dot`, y `dot≠0` en un cuerpo fuerza
`a^*+a=0`.

0 `Admitted`, 3 `Qed`. Compiló limpio tras una sesión larga de iteración contra el
compilador real (no nombres de lema adivinados sin verificar) — el obstáculo recurrente
fue que `^*` bajo `ring_scope` resuelve a la proyección de estructura genérica
`Num.conj` (`numfield.v`), no directamente a `conjc` (`complex.v`); varios `rewrite lemma`
directos fallaban por esa razón hasta enrutarlos por `conj_Creal`/`complex_realP` o por
`congr` en vez de coincidencia de patrón literal.

# 4. Lo que falta para cerrar Proposición 14(iv) del todo

**Actualizado 2026-08-22, mismo día**: la pieza (2) de abajo, que este archivo dejaba como
"no intentado todavía, pero la técnica ya está verificada", se cerró en la misma sesión —
`coq/theories_native/SymmetricRealEigenvalues.v` (`sym_eigenvalue_real`, 0 `Admitted`,
3 `Qed`), reutilizando exactamente la forma de prueba de la Sección 3.2 con el signo
invertido (simétrica: `Ac i j = Ac j i`, no `= -Ac j i`), compiló limpio al primer
intento.

1. **`S_J^{-1/2}` real**: construir la raíz cuadrada de una matriz real simétrica
   definida positiva — necesita descomposición espectral **real** genuina (autovectores
   reales ortonormales, no sólo la realidad de sus autovalores). **Avanzado
   2026-08-22 en dos pasos**: (a) `HermitianSquareRootExists.v` construye una raíz
   **hermítica compleja** directamente sobre el teorema espectral ya probado de
   `mathcomp/algebra/spectral.v` — hermítica no es real, así que esto NO cerró (1) por sí
   solo. (b) `RealEigenvectorExists.v` (`real_eigenvector_exists`, 0 `Admitted`, 6 `Qed`)
   corrige la predicción del propio encabezado de (a) (que decía que faltaría análisis
   real) — con álgebra pura (partes real/imaginaria de un autovector complejo, mismo
   estilo que las piezas 2/3), prueba que $S$ tiene un autovector genuinamente real. Da
   UN autovector por autovalor, no una autobase completa — falta la inducción
   (complemento ortogonal invariante, dimensión `n-1`) para la descomposición espectral
   real completa que $S_J^{-1/2}$ necesita.
2. ~~El hecho complementario: "los autovalores de una matriz real simétrica son
   reales"~~ — **cerrado 2026-08-22**, `SymmetricRealEigenvalues.v` (ver arriba).
3. **Ensamblar la identidad determinante completa** `det J = det S_J · ∏_k(1+μ_k²)` a
   partir de (1)+(2)+este archivo, para `m` general.
4. **La inducción para la descomposición espectral real completa** — dado un autovector
   real (2), y ahora (2026-08-22) el hecho de que su complemento ortogonal es invariante
   por `S` (`coq/theories_native/OrthogonalComplementInvariant.v`,
   `orthogonal_complement_invariant`, 0 `Admitted`, 3 `Qed`, álgebra real pura, sin
   necesitar `rocq-mathcomp-real-closed`), falta recursar en dimensión `n-1` sobre ese
   complemento, ortonormalizar vía Gram-Schmidt, y ensamblar la autobase completa. Pieza
   mecánica y estándar, no la que parecía más difícil — no intentada todavía.

# 5. Verificación

- `coq/theories_native/AntisymmetricPurelyImaginary.v`: `cd coq/theories_native && eval
  $(opam env --switch=libertad-coq) && coqc -R . Libertad
  AntisymmetricPurelyImaginary.v` — exit 0, 0 `Admitted`, 3 `Qed`.
- `coq/theories_native/SymmetricRealEigenvalues.v`: same command, target
  `SymmetricRealEigenvalues.v` — exit 0, 0 `Admitted`, 3 `Qed`, compiled clean on the
  first attempt (verified with a from-scratch rebuild, `.vo`/`.glob` artifacts removed
  first).
- `coq/theories_native/HermitianSquareRootExists.v`: same command, target
  `HermitianSquareRootExists.v` — exit 0, 0 `Admitted`, 6 `Qed`, verified with a
  from-scratch rebuild.
- `coq/theories_native/RealEigenvectorExists.v`: same command, target
  `RealEigenvectorExists.v` — exit 0, 0 `Admitted`, 6 `Qed`, verified with a
  from-scratch rebuild. The longest iteration of the session (many rounds of real
  `coqc` errors around `mxE` unfolding transparent `pose`-bound local names too
  eagerly, and `apply/`-view direction mismatches) — genuinely fought for, not
  guessed.
- `coq/theories_native/OrthogonalComplementInvariant.v`: same command, target
  `OrthogonalComplementInvariant.v` — exit 0, 0 `Admitted`, 3 `Qed`, verified with a
  from-scratch rebuild. Fastest of the five files (two rounds) — pure real algebra, no
  complex-number notation to trip over.
- `coq/theories/Teorema1LocalStabilityAssembled.v` (WASM, sin cambios de contenido, sólo
  el encabezado con la cita): `./coq/check.sh
  theories/Teorema1LocalStabilityAssembled.v` — exit 0 (verificado antes de este archivo,
  no vuelto a correr aquí ya que sólo cambió un comentario).
- `tests/test_coq_table_drift.py`: 2 passed, tras actualizar
  `sources/coq-verification-table.md`.
- Suite completa (`pytest tests/`): 367 passed, corrida antes de este archivo tras la
  cadena Tier 0–2 del campo libre; no vuelto a correr tras el trabajo nativo de esta
  sección porque no toca ningún archivo WASM (`coq/theories/`).

# 6. Recomendación de integración

**No** se propone ningún cambio a `manuscript/paper.md` en este archivo. El usuario pidió
explícitamente, en esta misma sesión, que no se editara `paper.md` sin preguntar primero
— eso sigue en pie. Si en algún momento se decide reflejar esto en el paper, el lugar
natural sería una nota en Apéndice L junto a Proposición 14, marcando (iv) como "pieza
foundacional cerrada, identidad completa pendiente" en vez de "sin intentar" — pero esa
decisión de framing y el mismo pedido de no tocar `paper.md` sin aprobación quedan para
cuando el usuario lo pida explícitamente.

Lo que sí está actualizado, siguiendo el proceso (STYLE_GUIDE, sin rutas de archivo en
prosa terminada — este documento vive en `sources/`, no en el paper): `TODOS.md`,
`NUCLEO.md` (dos bullets, el de Teorema 1 y el de Proposición 14, ambos estaban
desactualizados tras el cierre y se corrigieron), `sources/coq-verification-table.md`
(filas de Teorema 1 y Proposición 14), `coq/theories_native/README.md`.

# 7. Plan: la inducción que falta, para el teorema espectral real completo

status: Tier A CLOSED 2026-08-22 (`GramSchmidtStep.v`, 0 `Admitted`, 8 `Qed`); Tier B
CLOSED 2026-08-22/23 in full — invariant, construction, and span preservation
unconditional, no independence hypothesis needed (`GramSchmidtList.v`,
`GramSchmidtConstruct.v`, `GramSchmidtResidualCombination.v`,
`GramSchmidtSpanPreservation.v`, together 0 `Admitted`, 22 `Qed`). Tier C CLOSED IN
FULL 2026-08-22/24: the abstract restriction machinery
(`RestrictSymmetricSubmatrix.v`, 0 `Admitted`, 3 `Qed`), the seq↔matrix bridges
(`GramSchmidtOrthonormalMatrix.v`, `GramSchmidtNoDrop.v`, `GramSchmidtSubmxBridge.v`,
`GramSchmidtSubspaceEq.v`, together 0 `Admitted`, 9 `Qed`), the explicit orthogonal-
complement basis by direct Gaussian elimination — not `mxalgebra.v`'s
`kermx`/`row_base` — spanning the ENTIRE complement (`OrthogonalComplementBasis.v`,
0 `Admitted`, 10 `Qed`), and finally, 2026-08-24, **`restrict_intertwine`'s own
hypothesis proven for a genuine instance** (`RestrictSymmetricInstance.v`,
`eigenvector_complement_intertwine`, 0 `Admitted`, 6 `Qed`): for `S` symmetric, `u`
a real eigenvector, `k` with `u 0 k != 0`, `B := mxof n (gram_schmidt n (vbasis n u
k))`, genuinely `B *m S = restrict B S *m B` — no longer an abstract hypothesis left
dangling. **Tier D opened, same day, 2026-08-24 (new session)**: the exact-length
gap `GramSchmidtNoDrop.v` had left open (`vbasis u k`'s independence, not just its
membership in `restrict_intertwine`'s hypothesis) closed in
`VbasisIndependent.v` (`vbasis_indep_list`, `vbasis_gram_schmidt_size`, 0
`Admitted`, 4 `Qed`) — `gram_schmidt (vbasis u k)` has EXACTLY `n-1` rows, not just
`<=n-1`, by reading one coordinate of each `vbasis` vector (an identity
submatrix), no rank argument. This is exactly what the induction step needs to
type at all. Then `RealSpectralOneStep.v` (0 `Admitted`, 13 `Qed`) closes the
FIRST FULL STEP of the induction, for arbitrary dimension `n`: for any symmetric
`S : 'M[R]_n.+1`, an explicit orthogonal `Bfull` with
`Bfull *m S *m Bfull^T` equal, entrywise, to `a0` in the `(0,0)` corner, `0` off
it, and `restrict B S` in the remaining `n x n` block — the standard "peel one
eigenvector, restrict, recurse" step, machine-checked, not yet recursed. The
final wrapper `real_spectral_one_step` needs only `S` and `S^T = S`.
**Tier D CLOSED IN FULL, same day**: `RealSpectralInduction.v` (0 `Admitted`,
3 `Qed`) repeats the one step by structural induction on `n` (restricting drops
the dimension by exactly one, so plain structural induction suffices — no
course-of-values machinery needed) and proves the classical real spectral
theorem unconditionally: for ANY real symmetric `S : 'M[R]_n`, an explicit
orthogonal `B` and row of eigenvalues `Dg` with `B *m S *m B^T = diag_mx Dg`.
Base case `n = 0` trivial (`'I_0` empty, `matrixP` vacuous); inductive step
combines `real_spectral_one_step`'s peeled eigenvector with the recursively
diagonalized restriction, via two reusable generic lemmas (`dotv_row_mul`,
`row_scale_comb`) that let the whole assembly work at the matrix/row level
instead of re-deriving bigop identities by hand at each step. **What remains
for Proposición 14(iv)**: the final determinant identity
`det J = det S_J · Π_k(1+μ_k²)` itself, and assembling `real_spectral_theorem`
applied to `S_J` (which also needs `S_J` positive-definite, to take square
roots of its eigenvalues and build `S_J^{-1/2}`) with
`AntisymmetricPurelyImaginary.v` (already closed) for `B := S_J^{-1/2} A
S_J^{-1/2}`. Neither attempted — but the classical real spectral theorem
itself, the piece both of those still need, is now fully closed and verified.

**Both remaining pieces CLOSED, same day, same session**:
`PositiveDefiniteInverseSqrt.v` (0 `Admitted`, 10 `Qed`) builds `S_J^{-1/2}`
itself — real, symmetric, a genuine two-sided inverse square root
(`Sinvhalf_sqr_S : Sinvhalf *m Sinvhalf *m S = 1%:M`) — directly from
`real_spectral_theorem` plus positive-definiteness (`eigenvalues_pos` reads
off that every eigenvalue in `Dg` is strictly positive by substituting a unit
row of `B` into the positive-definiteness hypothesis, transported through the
spectral intertwining identity). `GeneralizedEigenvalueMetric.v` (0
`Admitted`, 5 `Qed`) then closes the ACTUAL `+-i*mu_k` claim (iv) needs — not
just the auxiliary ordinary problem for `S_J^{-1/2}*A*S_J^{-1/2}` that was
already available, but the genuine GENERALIZED eigenvalue problem `w *m A = a
*: (w *m S)` ("eigenvalues of A in the S-metric", the paper's own phrase) —
by conjugating to the ordinary case, invoking `eigenvalue_closed` +
`antisym_eigenvalue_purely_imaginary` there, and transporting the solution
back via `Sinvhalf_sqr_S`'s complexification used twice. 22 native files,
full clean rebuild confirmed.

**PROPOSICIÓN 14(iv) CLOSED IN FULL, same day, same session**: the
remaining "algebraic substitution" turned out to be a genuinely new,
nontrivial combinatorial theorem, not bookkeeping.
`AntisymmetricDeterminantIdentity.v` (0 `Admitted`, 13 `Qed`) proves that
for ANY real antisymmetric matrix, its full characteristic-polynomial root
multiset (with multiplicity) pairs into conjugates `±i*mu_k` (at most one
unpaired zero), giving `det(1+A) = Π_k(1+mu_k^2)` explicitly — strictly
more than `AntisymmetricPurelyImaginary.v`'s individual-eigenvalue fact.
Built via `closed_field_poly_normal` (explicit root list),
`eigenvalue_root_char`, the already-closed purely-imaginary fact, real-poly
self-conjugacy (`map_char_poly`/`conjc_real`), unique factorization
(`prod_XsubC_eq`) to get multiset negation-invariance, and a brand-new
strong-induction pairing lemma (`prod_one_plus_pairs`, no mathcomp
precedent) that consumes that invariance a pair (or unpaired zero) at a
time. `GeneralizedEigenvalueMetric.v`'s new
`proposicion14iv_determinant_identity` assembles this with the already-closed
`det_S_congruent` in one line, giving Proposición 14(iv) exactly as stated
in the paper: `det(S+A) = det S · Π_k(1+mu_k^2)`, no hypothesis left open.
23 native files, full clean rebuild confirmed. **The entire Tier A-D thread
this section opened is now closed.**

**Nota histórica (texto original de 2026-08-22, dejado sin tocar salvo esta
aclaración para no perder el registro del razonamiento original)**: en esa
fecha, cinco piezas cerradas (§3 + las piezas 2 y 4 de la §4) dejaban
exactamente **una** pieza real entre este proyecto y la descomposición
espectral real completa de una matriz simétrica: la inducción misma que
ensambla la autobase completa a partir de un autovector a la vez —
investigado ese mismo día qué necesitaba exactamente esa inducción, tiereado
por tamaño (mismo estilo que `sources/campo-libre-ataque-plan-2026-08-22.md`),
para no repetir la escritura de un archivo grande de una sola vez sin poder
verificar cada pieza por separado. **Esa inducción se cerró el 2026-08-24**
(status: arriba); lo que sigue abierto ahora es sólo la identidad
determinante final, no la inducción.

**Ya disponible, sin necesitar prueba nueva** — el conteo de dimensión: `kermx` y
`mxrank_ker` (`mathcomp/algebra/mxalgebra.v:219,1281`) dan, para cualquier
`A : 'M_(m,n)`, `\rank (kermx A) = m - \rank A` — aplicado a `A := u^\top : 'M_(n,1)`
(`u` el autovector real ya construido; `\rank u^\top = \rank u` vía `mxrank_tr`, y
`\rank u = (u != 0)` vía `rank_rV` (`mxalgebra.v:681`, coerción booleana a 0/1) — ambas ya
en la biblioteca, verificadas por nombre y firma antes de citarlas aquí, `u≠0` ya lo da
`RealEigenvectorExists.v` — así que `\rank u^\top = 1`), esto da directamente que el
complemento ortogonal de `u` tiene dimensión `n-1`, sin ninguna prueba nueva — es
exactamente rango-nulidad, ya mecanizada en la biblioteca.

**Tier A — el paso atómico de Gram-Schmidt sobre `R` (bloque más pequeño y reutilizable).**
`mathcomp/algebra/spectral.v` sí tiene Gram-Schmidt (`schmidt`, `schmidt_unitarymx`,
líneas ~444-521), pero está escrito para `'M[C]_(m,n)` sobre un `numClosedFieldType` —
usa `conjC`/`dotmx` (producto Hermítico), no el producto interno real puro que hace falta
aquí. En vez de adaptar el proceso completo (una recursión sobre una lista de vectores) de
una sola vez, cerrar primero el paso ATÓMICO que esa recursión repite: dado un vector `e`
ya unitario (`dotv e e = 1`) y un vector `v` cualquiera, `w := v - (dotv v e) *: e` es
ortogonal a `e` (`dotv w e = 0`) — la proyección de Gram-Schmidt en una línea, sin
necesitar raíz cuadrada en absoluto (la raíz sólo entra al NORMALIZAR `w`, un paso
separado y trivial dado `w≠0`). Reutilizable directamente por la recursión completa de
Tier B sin volver a probarse.

**Tier B — el proceso completo, recursión sobre una lista de vectores.** Dada una base
(no necesariamente ortogonal) de `n-1` vectores de `kermx(u^\top)`, aplicar Tier A
repetidamente (cada nuevo vector, proyectado contra todos los anteriores ya
ortonormalizados, después normalizado) para producir una base ortonormal completa del
complemento. Necesita inducción sobre la LISTA (no sobre `n` mismo todavía) y una prueba
de que el generado (span) no cambia en cada paso — mecánico pero con más bookkeeping que
Tier A.

**CERRADO (invariante) 2026-08-22**: `coq/theories_native/GramSchmidtList.v`
(`project_all_orthogonal`, 0 `Admitted`, 4 `Qed`, primer import cruzado entre archivos
nativos de esta sesión — `Require Import Libertad.GramSchmidtStep`) prueba que
`project_all v es` (plegar la resta atómica de Tier A sobre toda la lista `es`, en orden)
deja el residuo ortogonal a **cada** elemento de una lista ortonormal `es`, no sólo al
último contra el que se plegó — el invariante clave que la recursión de arriba necesita
para que "proyectar contra todo lo ya construido, luego normalizar" produzca de verdad una
lista ortonormal en cada paso. Cerrado en dos rondas, mucho más rápido que Tier A (la forma
de la prueba ya estaba probada). **Todavía no ensamblado (en ese momento)**: el `Fixpoint`
en sí que CONSTRUYE la lista ortonormalizada a partir de una lista arbitraria de entrada
(este archivo probaba el invariante que esa construcción necesitaría, no la construcción),
y la prueba de preservación de span que Tier B también requiere.

**CERRADO (construcción) 2026-08-22, mismo día**: `coq/theories_native/
GramSchmidtConstruct.v` (`gram_schmidt_orthonormal`, 0 `Admitted`, 4 `Qed`) construye ese
`Fixpoint`: `gs_step es v` proyecta `v` contra todo lo ya construido (`project_all`) y, si
el residuo no es cero, lo normaliza y lo añade — lo descarta si es cero (`v` era
linealmente dependiente de `es`), así la construcción es total sobre CUALQUIER lista de
entrada, no sólo una linealmente independiente; `gram_schmidt vs := foldl gs_step [::] vs`
procesa la lista completa de izquierda a derecha. El teorema principal prueba que la salida
es siempre una `orthonormal_list`, para cualquier entrada. Necesitó una lema nueva de Tier
A, `normalize_preserves_orthogonal` (`dotv w e = 0 -> dotv (normalize w) e = 0`) — este
mismo documento y varios otros (`NUCLEO.md`, `TODOS.md`, `coq/theories_native/README.md`,
`sources/coq-verification-table.md`) la citaban como ya cerrada en `GramSchmidtStep.v`
desde el cierre de Tier A, pero nunca se había escrito de verdad (7 lemas en el archivo,
ninguno con ese nombre); descubierto al necesitarla aquí, añadida con una prueba de una
línea (`dotv_scale_l` más la hipótesis) en vez de dejar la cita corregida sin más.
**Todavía no probado**: preservación de span (que `gram_schmidt vs` genere el mismo
subespacio que `vs` — Tier C necesita esto para llamar a la salida una base completa del
complemento ortogonal, no sólo alguna lista ortonormal contenida en él).

**Tier C — ensamblaje: restringir `S` al complemento como una matriz `(n-1)×(n-1)`.**
Con `B` la base ortonormal de Tier B (como matriz `(n-1)×n`), `S' := B *m S *m B^\top` es
simétrica genuina de dimensión `n-1` (`OrthogonalComplementInvariant.v` ya da que `S`
mapea el complemento en sí mismo, el hecho que hace esto bien definido). Álgebra de
cambio de base estándar.

**CERRADO (parcial) 2026-08-22, mismo día**: `coq/theories_native/
RestrictSymmetricSubmatrix.v` (`restrict_sym`, `restrict_intertwine`,
`orthonormal_rows_reconstruct`, 0 `Admitted`, 3 `Qed`, las tres compiladas limpias al
primer intento) cierra las dos piezas de álgebra que no dependen del gap de span de Tier
B: `restrict_sym` (`restrict B S := B *m S *m B^\top` es simétrica siempre que `S` lo
sea, incondicional, sólo transposición) y `restrict_intertwine` (DADO `B *m S = restrict
B S *m B`, `restrict B S` actúa genuinamente como `S` sobre el subespacio que las filas
de `B` generan). **Lo que NO se cierra aquí, a propósito**: la hipótesis de
`restrict_intertwine` en sí — derivarla necesita `B *m B^\top = 1` (filas ortonormales,
ya dado por construcción) MÁS que el espacio-fila de `B` sea EXACTAMENTE el complemento
ortogonal completo, no sólo estar contenido en él, que es precisamente la preservación
de span todavía abierta de Tier B. `orthonormal_rows_reconstruct` (`v *m (B *m B^\top)
*m B = v *m B` dado `B *m B^\top = 1`) es la pieza que un archivo futuro usaría para
cerrar esa derivación en cuanto la preservación de span esté probada — dejada como
hipótesis explícita en vez de simulada, visible en el tipo de `restrict_intertwine`, no
sólo en la prosa.

**CERRADO (mitad inferior) 2026-08-22, mismo día — de vuelta en Tier B**:
`coq/theories_native/GramSchmidtResidualCombination.v` (`project_all_affine`,
`project_all_zero_combination`, 0 `Admitted`, 2 `Qed`, ambas compiladas limpias al
primer intento) ataca la preservación de span que Tier B había dejado abierta.
`project_all_affine`: el residuo `project_all v es` es SIEMPRE `v` menos alguna
combinación $R$-lineal explícita de los elementos de `es` — prueba por inducción que
refleja la propia recursión `foldl` de `project_all`, construyendo los coeficientes
paso a paso (no sólo mostrando existencia abstracta); el paso más delicado
(`big_ord_recl`/`lift0`/`eq_bigr` para partir el término inicial de una suma indexada
por `'I_(size es)`) compiló al primer intento. Corolario directo,
`project_all_zero_combination`: si ese residuo llega a ser `0` alguna vez, `v` mismo es
una combinación explícita de `es` — leído por contrapositiva, `gs_step`
(`GramSchmidtConstruct.v`) descarta un vector exactamente cuando ya era linealmente
dependiente de lo anterior, nunca de otro modo: el hecho de "no se descarta nada si la
entrada es independiente" que la preservación de span necesita. **Alcance honesto**: da
la herramienta, no el corolario terminado — falta todavía (a) una noción de
independencia lineal para listas COMPLETAS (esto sólo da "un vector dependiente de una
lista fija", no "toda la lista es independiente entre sí") y (b) un argumento de
rango/dimensión (`mxalgebra.v`, `mxrank`/`row_base`) que conecte la lista basada en
`seq` con un subespacio matricial real, para poder concluir igualdad de espacios-fila
en vez de sólo "no se pierde nada al descartar". Ninguno de los dos intentado aquí.

**CERRADO (caso descartado) 2026-08-23, mismo hilo**: `coq/theories_native/
GramSchmidtSpanPreservation.v` (`in_span`, `same_span`, `in_span_rcons_l`,
`in_span_rcons_dep`, `gs_step_same_span_dropped`, 0 `Admitted`, 3 `Qed`) ataca
directamente la preservación de span, definiendo `in_span`/`same_span` por combinación
explícita (sin tocar `mxalgebra.v`, mismo estilo `seq`/bigop que el resto del hilo) y
probando que cuando `gs_step` DESCARTA `v` (residuo ya `0`), el span de la lista
acumulada no cambia — `in_span_rcons_l` da que extender una lista sólo agranda lo que
genera, `in_span_rcons_dep` que si `v` ya está generado por `base`, añadirlo no cambia
el span (sustituyendo la combinación de `v` en la de `x`). Costó varios intentos de
compilación fallidos por la MISMA clase de trampa que la lección de `sqr_sqrtr` en
`GramSchmidtStep.v`: `nth_map`/`nth_iota` (reescrituras condicionales) ponen su
condición lateral como meta 1 y la meta principal reescrita como meta 2 en esta versión
de mathcomp — al revés de lo que sugiere la intuición `first`/`last` — costó dos
suposiciones equivocadas antes de que una prueba con `Show.` sobre una reproducción
aislada lo resolviera. **Alcance honesto**: sólo el caso DESCARTADO. Falta el caso
RETENIDO (`gs_step` añade `normalize (project_all v es)` — argumento paralelo vía
`project_all_affine` más una lema estilo `in_span_rcons_r`, ninguno de los dos
construido aquí) y el ensamblaje final sobre todo el `foldl`/`gram_schmidt`.

**Extendido 2026-08-23, mismo día — kit de álgebra de span**: además del caso
descartado, se cerraron `in_span_add`/`in_span_scale` (el span de una lista es cerrado
bajo suma y escalado — hecho general, no específico del caso descartado) e
`in_span_rcons_r` (el vector recién añadido está trivialmente en el span de la lista
extendida — la lema que el párrafo anterior señalaba como faltante). 6 `Qed` en total
ahora. Un ajuste necesario: el testigo de `in_span_rcons_r`
(`nseq (size vs) 0`/`1`) falló al principio con una ambigüedad de inferencia de tipo en
los literales numéricos (nada fijaba el tipo de un `0`/`1` aislado en la declaración de
la lema en sí, antes de que se elaborara junto a su uso) — corregido con anotación `:R`
explícita. **Decisión deliberada de alcance en su momento**: estas tres lemas se
cerraron primero porque son útiles con independencia de cómo se ensamblara finalmente
el caso retenido, y eran de menor riesgo que intentar el teorema completo de una sola
vez.

**CERRADO EN FORMA COMPLETA 2026-08-23, mismo día, sesión siguiente**: se construyó
exactamente la lema de descomposición que faltaba, `in_span_rcons_split` (la inversa
exacta de la sustitución de `in_span_rcons_dep`: dado `x ∈ span(rcons vs y)`, extrae
`x = x₀ + a·y` con `x₀ ∈ span(vs)`), y con ella se ensambló todo lo que quedaba:
`same_span_kept_generic` (el contenido combinatorio del caso RETENIDO, desacoplado de
`project_all`/`normalize` — dado `v=w+s` con `s` generado por `es`, y `nw=c·w` con
`c≠0`, añadir `nw` a `es` genera exactamente lo que añadir `v` a `base` genera);
`gs_step_same_span_kept` (envoltorio concreto, con `w:=project_all v es`,
`c:=(√(dotv w w))⁻¹`, exactamente la propia definición de `normalize`); `gs_step_
same_span` (ambos casos de `gs_step` ensamblados en un solo teorema: el span nunca
cambia, se descarte o se retenga); y finalmente `gram_schmidt_foldl_same_span`/
`gram_schmidt_same_span` — EL teorema que este plan pedía desde el principio:
`gram_schmidt` nunca cambia lo que genera su entrada, sin ninguna hipótesis de
independencia. 12 `Qed` en total, 0 `Admitted`, reconstrucción completa desde cero de
los 11 archivos nativos confirmada.

**Lección de depuración de este tramo**: llamar a una lema de OTRO archivo/sección
(`project_all_affine`, `in_span_rcons_split` mismo) vía `have ... := lema arg` sin
todos los argumentos posicionales anteriores hace que el argumento dado rellene la
posición EQUIVOCADA silenciosamente en vez de fallar con un error claro; incluso
`apply: lema Hprueba.` falló ("Cannot apply lemma") por la misma razón una vez —
arreglado escribiendo cada argumento explícitamente (`apply: (lema a b c Hprueba).`)
en vez de confiar en que la unificación parcial lo resuelva.

**Lo que sigue faltando, con precisión**: conectar `in_span`/`same_span` (basado en
`seq`, combinación explícita) con el rango/espacio-fila de `mxalgebra.v` (basado en
matrices) — necesario para derivar de verdad la hipótesis de `restrict_intertwine`
(`RestrictSymmetricSubmatrix.v`), lo que a su vez necesita el argumento de que una
lista ortonormal (luego independiente) que genera un espacio de dimensión conocida
`n-1` tiene exactamente `n-1` elementos. Ninguno de los dos intentado todavía.

**CERRADA la mitad de ORTOGONALIDAD, 2026-08-23, mismo día**: `coq/theories_native/
GramSchmidtOrthonormalMatrix.v` (`mxof`, `orthonormal_list_dotv`, `mxof_gram`, 0
`Admitted`, 2 `Qed`) da la primera mitad del puente: apilando una lista `vs` en una
matriz `mxof vs := \matrix_(i<size vs) vs`_i`, si `vs` es `orthonormal_list` entonces
`mxof vs · (mxof vs)ᵀ = 1` — exactamente la hipótesis `B·Bᵀ=1` que
`orthonormal_rows_reconstruct` (`RestrictSymmetricSubmatrix.v`) necesitaba. Construida
reformulando `orthonormal_list` (definida recursivamente sobre la lista) como un
enunciado indexado (`orthonormal_list_dotv`: `dotv (vs`_i)(vs`_j)=(i==j)%:R` para
`i,j:'I_(size vs)`), usando `unliftP` — el idioma estándar de mathcomp para partir un
índice de `'I_n.+1` en cabeza/cola — que calza exactamente con la propia recursión de
`orthonormal_list`. **Sigue faltando (en ese momento)**: la mitad de SPAN (que el
espacio-fila de `mxof (gram_schmidt vs)` sea exactamente un subespacio objetivo — el
argumento de rango de "lista independiente que genera un espacio de dimensión conocida
tiene exactamente esa cantidad de elementos").

**CERRADA la mitad de LARGO, 2026-08-23, mismo día — sin tocar `mxalgebra.v`**:
`coq/theories_native/GramSchmidtNoDrop.v` (`indep_list`, `gram_schmidt_take_step`,
`gram_schmidt_size_preserved`, 0 `Admitted`, 2 `Qed`) cierra la mitad restante por otra
vía, evitando el argumento de rango de `mxalgebra.v` por completo: `indep_list vs`
(cada elemento no es combinación $R$-lineal de los que lo preceden en la lista —
exactamente el orden que `gram_schmidt` chequea, vía `project_all` contra el
acumulador ya construido) da que ningún `gs_step` descarta un vector — hacerlo
exhibiría, vía `project_all_zero_combination` (`GramSchmidtResidualCombination.v`) y
`gram_schmidt_same_span` (`GramSchmidtSpanPreservation.v`, ya probados ambos), justo la
combinación que `indep_list` prohíbe. La prueba clave, `gram_schmidt_take_step`, conecta
`take`/`foldl` (`take_nth`/`foldl_rcons`) para poder inducir sobre el largo del prefijo
directamente. **Alcance honesto**: cierra el LARGO — combinado con el span (ya cerrado)
y la ortonormalidad (ya cerrada), `gram_schmidt` de una lista independiente da una base
genuina del subespacio que esa lista genera. Falta todavía producir una lista EXPLÍCITA
que sea base de $\ker(u^\top)$ (el conteo de dimensión ya es gratis, per el plan, la
lista concreta no) y la traducción final de "mismo span + mismo largo + ortonormal" a
la identidad matricial $B\cdot S=\mathrm{restrict}\,B\,S\cdot B$ en sí — ninguno
intentado en ese momento. La mitad de largo y la de ortogonalidad sí estaban cerradas.

**CERRADO el puente `in_span`↔`submx`, 2026-08-23, mismo día**:
`coq/theories_native/GramSchmidtSubmxBridge.v` (`mul_row_mxof`, `in_span_iff_submx`, 0
`Admitted`, 2 `Qed`) da el eslabón que faltaba entre este hilo entero (seq/bigop,
`in_span`/`same_span`) y `mxalgebra.v` (matrices, `submx`): `in_span vs x ↔ (x ≤ mxof
vs)_{MS}$, vía la propia caracterización de `submxP` (`(A≤B)_{MS} ↔ ∃D, A=D·B`).
`mul_row_mxof` (`D·mxof vs = Σᵢ D₀ᵢ·vsᵢ`) es el hecho mecánico que hace el resto
trivial — un producto fila-por-matriz contra la lista apilada ES la combinación lineal
que `in_span` ya usaba, sólo empaquetada como matriz en vez de `seq R`. Tres rondas de
depuración: (1) el mismo error `first`/`last` de siempre en un `nth_map` condicional;
(2) el argumento `n` de `nth_enum_ord` resultó ser IMPLÍCITO, al revés de la
convención de todo este proyecto (`n` siempre explícito vía `Section...Variable n`),
invalidando los primeros intentos posicionales; (3) la conclusión `:>nat` de
`nth_enum_ord` y el `\val` de la meta no coinciden sintácticamente pese a ser iguales
— resuelto con `nth_ord_enum` (igualdad de ordinales directa), no con `val_inj`.
**Alcance honesto (en ese momento)**: sólo la lema conectiva — faltaba todavía
convertir `same_span`/`gram_schmidt_size_preserved` en una IGUALDAD de subespacio de
`mxalgebra.v` para un `vs` concreto (una base de $\ker(u^\top)$) y la traducción final
a la hipótesis de `restrict_intertwine` en sí. Ninguno intentado en ese momento.

**CERRADA la traducción a igualdad de subespacio (abstracta), 2026-08-23, mismo día**:
`coq/theories_native/GramSchmidtSubspaceEq.v` (`row_mxof`, `same_span_mxof_submx`,
`same_span_mxof_eqmx`, 0 `Admitted`, 3 `Qed`, **las tres compiladas limpias al primer
intento** — el pago de las cuatro rondas de depuración acumuladas en los archivos
anteriores de este mismo hilo) eleva `GramSchmidtSubmxBridge.v`'s puente de UN vector
a LISTAS ENTERAS: `same_span vs ws` se traduce en la igualdad de subespacio genuina de
`mxalgebra.v`, $(\mathrm{mxof}\,vs==\mathrm{mxof}\,ws)_{MS}$ — exactamente la forma
que `restrict_intertwine` necesita. `row_mxof` (`row i (mxof vs) = vs`_i`, extraer
una fila de la matriz apilada da de vuelta el elemento original de la lista) más
`row_subP` (submx se reduce a un chequeo fila-por-fila) y `row_sub` (una fila SIEMPRE
está en el espacio-fila de su propia matriz, trivialmente) dan `same_span_mxof_submx`
sin necesitar construir ningún vector de base elemental a mano; las dos direcciones de
`same_span` combinadas dan `same_span_mxof_eqmx`. **Alcance honesto (en ese
momento)**: seguía siendo un puente ABSTRACTO — aplica a cualquier `vs`/`ws` con
`same_span`, todavía no a la instancia CONCRETA que `RestrictSymmetricSubmatrix.v`
necesita (`vs:=gram_schmidt` de una base explícita de $\ker(u^\top)$, `ws:=` esa
misma base, dando $(\mathrm{mxof}(\mathrm{gram\_schmidt}\,vs)==\mathrm{mxof}\,vs)_{MS}$
vía `gram_schmidt_same_span`). Producir esa lista base concreta, y el paso final de
esta igualdad de subespacio a la hipótesis real de `restrict_intertwine`
($B\cdot S=\mathrm{restrict}\,B\,S\cdot B$), no intentados en ese momento.

**EMPEZADA la lista explícita, 2026-08-23, mismo día — mitad de ORTOGONALIDAD**:
`coq/theories_native/OrthogonalComplementBasis.v` (`e`, `basis_expand`,
`nonzero_has_nonzero_entry`, `dotv_e`, `vbasis`, `vbasis_orthogonal`/
`vbasis_all_orthogonal`, 0 `Admitted`, 5 `Qed`) construye la lista concreta que TODO
este hilo necesitaba, por eliminación gaussiana directa contra una coordenada no nula
de `u` (`k` con `u_k\ne0`, dado por `nonzero_has_nonzero_entry`), sin tocar
`kermx`/`row_base` de `mxalgebra.v` en absoluto: `vbasis u k` da `n-1` vectores
`e_{\mathrm{lift}\,k\,j} - (u_{\mathrm{lift}\,k\,j}/u_k)\cdot e_k` indexados vía
`lift k` (la biyección estándar de mathcomp sobre `'I_n\setminus\{k\}`), cada uno un
vector base estándar en una posición ≠`k` con su coordenada `k` eliminada contra la
restricción de ortogonalidad de `u` — y cada uno GENUINAMENTE ortogonal a `u`
(`vbasis_orthogonal`, álgebra directa: la coordenada eliminada se cancela
exactamente). Tres rondas de depuración: (1) `e`, siendo una `Definition` nombrada
que envuelve notación `\row_`, necesita un `/e` explícito antes de que `mxE` la vea —
un `rewrite mxE` desnudo no hace nada sobre una aplicación de `e`sin desplegar; (2)
dos discordancias de orientación `i==j` vs `j==i` en las condiciones laterales
residuales de `bigD1`/`big1` necesitaron `eq_sym` antes de que `negbTE` las cerrara
— la misma causa raíz que las necesidades de `dotv_sym` en archivos anteriores, esta
vez en un combinador nuevo; (3) `(a/b)\cdot b=a` NO es la forma exacta de `mulfK`
(que es `(a\cdot b)/b=a`, el otro orden) — cerrado en cambio con
`-mulrA (mulVf Hk) mulr1`, reasociando y cancelando `b^{-1}\cdot b=1` directamente en
vez de seguir buscando el nombre exacto. **Alcance honesto (en ese momento)**: sólo
la mitad de ORTOGONALIDAD — faltaba la mitad más difícil, que `vbasis u k` GENERE el
complemento completo (`\mathrm{dotv}\,x\,u=0 \to \mathrm{in\_span}\,n\,(\mathrm{vbasis}
\,u\,k)\,x` para TODO `x` así, no sólo que sus propios elementos estén en el
complemento).

**AVANZADA la mitad de SPAN, 2026-08-23, mismo día**: se construyeron las dos piezas
que esa prueba necesita. `vbasis_key_coord`: dado `x` con `dotv x u=0`, la coordenada
`k` de `x` queda determinada por las demás — `x_k = -(\sum_j x_{\mathrm{lift}\,k\,j}
\cdot u_{\mathrm{lift}\,k\,j})/u_k` — vía `bigD1_ord` (`fintype.v`), el lema estándar
de mathcomp para partir una suma sobre `'I_n` en un punto arbitrario `k`
(reindexando el resto vía `lift k`) — la lema de partición que el párrafo anterior
decía que faltaba construir en realidad YA EXISTÍA, sencillamente no se había
buscado bajo el nombre correcto todavía. `vbasis_basis_split`:
`x=(x_k)\cdot e_k+\sum_j(x_{\mathrm{lift}\,k\,j})\cdot e_{\mathrm{lift}\,k\,j}`, vía
`basis_expand` combinado con el mismo `bigD1_ord`. 7 `Qed` en total ahora.

**"Bug de entorno" (en ese momento) — resultó no serlo**: combinar `vbasis_key_coord`
dentro de `vbasis_basis_split` para reconocer el resultado como exactamente la
combinación de `vbasis` es álgebra pura, verificada correcta a mano (sustituir,
factorizar $1/u_k$, cancelar). Una derivación Coq vía `apply: eq_bigr`/`congr`, una
vez cerrada con `Qed`, parecía dejar al elaborador en un estado donde el SIGUIENTE
comando vernáculo — sin importar su contenido, confirmado insertando una lema señuelo
`1+1=2` justo después — fallaba con un "Cannot apply lemma eq_bigr" espurio, como si
un existencial/meta sin resolver sobreviviera a `Qed`. Reproducido de forma idéntica
como `have`s anidados o como `Lemma`s separadas, en cualquier orden, y sustituyendo
`apply: eq_bigr` por `under` — parecía un problema de entorno genuino.

**CERRADO EN FORMA COMPLETA 2026-08-24, "keep working, fix it"**: NO era un bug de
entorno. La causa real: la COTA de un bigop (`size [seq G j|j<-enum 'I_m]`) necesita
reescribirse hasta una forma literal — `size_map` sola no basta, hace falta también
`size_enum_ord` — antes de que `eq_bigr`/`apply:` puedan unificar contra ella; sin
eso, `eq_bigr` falla, y el reporte de errores de Coq en modo batch, por razones no
del todo entendidas, atribuye el fallo al comando SIGUIENTE en vez de a la línea que
realmente falla — exactamente lo que producía la apariencia de "corrupción tras
`Qed`". Encontrado escribiendo la combinación como un lema auxiliar mínimo y aislado
(`in_span_of_ord_sum`, el puente reutilizable de una suma indexada por `'I_m` a
`in_span`) en vez de dentro de una prueba más grande — todo cerró al primer intento
posterior una vez añadido el `size_enum_ord` que faltaba. Con `vbasis_spans_eq` (el
pago algebraico: `x` ES la combinación lineal de `vbasis`, vía `sumrB`/
`scaler_suml`/`mulr_suml`, sin `rowP`), `in_span_of_ord_sum`, y `vbasis_spans` (el
teorema principal: `dotv x u=0 \to \mathrm{in\_span}\,n\,(\mathrm{vbasis}\,u\,k)\,x`
— `vbasis u k` genera el complemento ortogonal COMPLETO), `OrthogonalComplementBasis.v`
queda cerrado en forma completa: 0 `Admitted`, 10 `Qed`, reconstrucción limpia desde
cero de los 16 archivos nativos confirmada. **Lección para la próxima**: cuando la
UBICACIÓN reportada de un error no tiene sentido (una lema autónoma "corrompiendo"
otra no relacionada más adelante), sospechar primero de la ubicación, no del
toolchain — aislar la unidad reproducible más pequeña y re-derivarla desde cero en
vez de confiar en el sitio del error.

**CERRADA LA HIPÓTESIS DE `restrict_intertwine`, 2026-08-24, mismo hilo — para una
instancia genuina**: `coq/theories_native/RestrictSymmetricInstance.v`
(`dotv_sum`, `in_span_orthogonal`, `mem_in_span`/`in_span_nth`,
`orthogonal_complement_invariant'`, `eigenvector_complement_intertwine`, 0
`Admitted`, 6 `Qed`) ensambla TODO este hilo Tier A–C: para `S` simétrica, `u` un
autovector real, `k` con $u_k\ne0$, y
$B:=\mathrm{mxof}\,n\,(\mathrm{gram\_schmidt}\,n\,(\mathrm{vbasis}\,n\,u\,k))$,
genuinamente $B\cdot S=\mathrm{restrict}\,B\,S\cdot B$. Prueba: cada fila de `B` es
ortogonal a `u` (vía `same_span` de vuelta a `vbasis`); por
`orthogonal_complement_invariant'` (reprobado inline para evitar una colisión de
nombre entre el `dotv` local de `OrthogonalComplementInvariant.v` y el de
`GramSchmidtStep.v`), también lo es esa fila por `S`; por `vbasis_spans` (span
COMPLETO, no sólo contención) y `same_span` de ida, ese producto vuelve a ser
`in_span` de las propias filas de `B`; por `submxP`, algún `y` da
`(fila i de B)·S=y·B`; y por la ortonormalidad de `B` (`mxof_gram`),
`y·B·Bᵀ·B=y·B` — cierra fila por fila, luego como matriz completa vía
`row_matrixP`. Seis clases NUEVAS de lección de depuración (ambigüedad de tipo en
literales `1`/`0` otra vez; `case: eqP` da una igualdad a nivel NAT que no
reescribe directamente una hipótesis de tipo ordinal, arreglado con `val_inj`;
`index`/`index_mem` chocando de nuevo con la sobrecarga de notación de `order.v`
— evitado usando el existencial de `nthP` en vez de calcular `index` a mano; la
convención de argumentos siempre explícitos de este proyecto, otra vez; un
`let`-binder necesitando `fold` explícito tras una sustitución que reintroduce la
forma sin plegar; y `mulmxA`/`-mulmxA` sin argumentos agarrando la asociación
equivocada entre varios productos anidados, arreglado dando las tres matrices
explícitamente). Reconstrucción limpia desde cero de los 17 archivos nativos
confirmada. **Esto cierra la ÚLTIMA hipótesis abierta de `restrict_intertwine`**
para una instancia genuina — ya no queda como hipótesis abstracta.

**Tier D — la recursión en `n` y el ensamblaje final.** Inducción fuerte en `n`: aplicar
la hipótesis de inducción a `S'` (dimensión `n-1`) para obtener su propia autobase
ortonormal, transformar de vuelta con `B^\top`, combinar con `u` normalizado. Da la
descomposición espectral real completa. Ninguna trampa de números complejos esperada en
B–D (álgebra real pura, mismo perfil que `OrthogonalComplementInvariant.v`, no
`RealEigenvectorExists.v`).

**Tier C está CERRADO EN FORMA COMPLETA desde 2026-08-24** (ver arriba, y el
`status:` al inicio de esta sección): la preservación de span de Tier B, ambas
mitades del puente a matrices, el puente `in_span`↔`submx` y su elevación a listas
enteras, la lista explícita completa (`OrthogonalComplementBasis.v`, ortogonalidad
y span), y finalmente la hipótesis de `restrict_intertwine` en sí para una
instancia genuina (`RestrictSymmetricInstance.v`). **No intentado todavía**: Tier D
entero (la inducción en `n` misma, recursando esta construcción sobre el operador
restringido de dimensión `n-1`) y la identidad determinante final de Proposición
14(iv). Cada uno es su propio archivo, verificado por separado, mismo patrón que
Tier 0–2 de `campo-libre-ataque-plan-2026-08-22.md`.
