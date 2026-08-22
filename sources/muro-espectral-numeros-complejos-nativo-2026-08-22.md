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
de ataque a (H1) para el campo libre) cita este mismo muro en su sección "Ceiling" como
razón por la que un diagrama de fases completo queda fuera de alcance — trabajo genuinamente
distinto del de ese plan (no es parte del ataque a (H1)), pero el mismo objeto citado ahí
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

# 7. La inducción que falta — alcance preciso, investigado antes de escribir código

Cinco piezas cerradas (§3 + las piezas 2 y 4 de la §4) dejan exactamente **una** pieza
real entre este proyecto y la descomposición espectral real completa de una matriz
simétrica: la inducción misma que ensambla la autobase completa a partir de un autovector
a la vez. Investigado el 2026-08-22 (mismo día, antes de escribir ningún archivo nuevo,
para no repetir intentos a ciegas) qué necesita exactamente esa inducción y qué de eso ya
existe en el toolchain nativo:

**Ya disponible, sin necesitar prueba nueva** — el conteo de dimensión: `kermx` y
`mxrank_ker` (`mathcomp/algebra/mxalgebra.v:219,1281`) dan, para cualquier
`A : 'M_(m,n)`, `\rank (kermx A) = m - \rank A` — aplicado a `A := u^\top : 'M_(n,1)`
(`u` el autovector real ya construido; `\rank u^\top = \rank u` vía `mxrank_tr`, y
`\rank u = (u != 0)` vía `rank_rV` (`mxalgebra.v:681`, coerción booleana a 0/1) — ambas ya
en la biblioteca, verificadas por nombre y firma antes de citarlas aquí, `u≠0` ya lo da
`RealEigenvectorExists.v` — así que `\rank u^\top = 1`), esto da directamente que el
complemento ortogonal de `u`
tiene dimensión `n-1`, sin ninguna prueba nueva — es exactamente rango-nulidad, ya
mecanizado en la biblioteca.

**Lo que sí falta, con precisión** — no la dimensión, sino una **base ortonormal
explícita**: `kermx (u^\top)` da una base (sus filas generan el complemento ortogonal),
pero no necesariamente ORTOGONAL entre sí ni normalizada. `mathcomp/algebra/spectral.v`
sí tiene Gram-Schmidt (`schmidt`, `schmidt_unitarymx`, líneas ~444-521), pero está
escrito para `'M[C]_(m,n)` sobre un `numClosedFieldType` — usa `conjC`/`dotmx` (producto
Hermítico), no el producto interno real puro que hace falta aquí. Dos rutas, ninguna
intentada todavía:

1. **Adaptar `schmidt` a `R` directamente** — su prueba usa `normc`/`sqrtc` vía la
   estructura de cuerpo cerrado; para `R` (real, no cerrado — no todo real tiene raíz
   cuadrada real, pero sí todo real **no negativo**, que es lo único que aparece en
   Gram-Schmidt), habría que re-probarla con `Num.sqrt` en vez de `sqrtc`, la misma
   sustitución que ya hizo `HermitianSquareRootExists.v` para `Sc_half_hermsym`.
2. **Embeber en `C` y descender** — hacer Gram-Schmidt sobre `map_mx (real_complex R)`
   de la base real de `kermx`, usando el `schmidt` de `spectral.v` tal cual, y después
   mostrar que el resultado es real usando exactamente la técnica de
   `RealEigenvectorExists.v` (partes real/imaginaria) en cada vector de la base
   resultante — más indirecto, pero reutiliza la prueba ya cerrada de Gram-Schmidt sin
   tocarla, al costo de repetir la extracción real/imaginaria vector por vector.

**Después de tener la base ortonormal** (cualquiera de las dos rutas): el paso de
ensamblaje en sí —expresar la restricción de `S` al complemento ortogonal como una matriz
simétrica genuina de dimensión `n-1` (`S' := B *m S *m B^\top` con `B` la base
ortonormal), aplicar la hipótesis de inducción a `S'`, transformar sus autovectores de
vuelta con `B^\top`, y combinar con `u` normalizado— es álgebra de cambio de base
estándar, sin trampas de notación esperadas (no toca números complejos en absoluto, así
que no debería repetir ninguno de los problemas de `%:C`/`ring_scope` que retrasaron
`RealEigenvectorExists.v`).

**No intentado en esta sesión** — parada aquí deliberadamente en vez de abrir un sexto
archivo especulativo: cada una de las cinco piezas ya cerradas necesitó entre 1 y ~15
rondas contra el compilador real; la inducción completa (Gram-Schmidt real + cambio de
base + recursión en `n`) es de un tamaño distinto — más comparable a las cinco piezas
juntas que a una sola— y merece su propia sesión con presupuesto para iterar, no un
intento apurado al final de esta. Este apartado es exactamente lo que el proceso de
`sources/` pide registrar: qué se investigó, qué ya existe, qué falta con precisión —
para que la próxima sesión (de este agente o de otro) empiece desde aquí, no desde cero.
