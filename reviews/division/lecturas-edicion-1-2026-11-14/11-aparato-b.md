# 11 — aparato.md, líneas 433–823 (Apéndice O, Referencias, Material suplementario)

Lector: recién llegado y árbitro hostil. Las líneas de «Dónde» son de `manuscript/paper.md`. La
correspondencia es línea de `aparato.md` + 5974, verificada en cinco filas.

## Hallazgos

| Gravedad | Dónde | Qué dice | Qué está mal | Evidencia |
|---|---|---|---|---|
| media | 6493 (Apéndice K.3) | «contracción con factor $K/T^2<1$ … $K=\Vert W_v\Vert R_E^2\Vert W_k\Vert R_E^2\Vert W_q\Vert$» | El factor no coincide con el del Lema de K.3. El paper da $c=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2/T$ (línea 3389). Coq prueba $\Vert\Delta b\Vert^2\le(K'/T^2)\Vert\Delta v\Vert^2$ con `bv`, `bk`, `bq` cotas de la norma de operador **al cuadrado** (`opnorm2_le`: $\Vert Mx\Vert^2\le B\Vert x\Vert^2$) y `RE2`$=R_E^2$. Con normas sin elevar, como escribe la fila, la «$K/T^2$» no es $c^2$ ni $c$: le faltan los cuadrados de las tres normas, y no dice que acota normas al cuadrado. | `SoftmaxAttentionNonExpansive.v` l. 212–220, 240–261; `BendixsonGeneralDim.v` l. 105–106; paper l. 3385–3390 |
| media | 6475 (Proposición 23) | «el paso de la curvatura negativa a «no es mínimo local» … no re-mecanizado a $k$ general» | La fila tiene ⊢. El enunciado (v) afirma «**la silla es forzada**» para todo $k$, y en particular que no hay Nash miope con $k\ge2$ (paper l. 3521–3531). Lo mecanizado es sólo el signo de $f''(1)$ (`ray_degree_law_forces_the_saddle`). El paso a «no es mínimo local» la propia fila lo declara no mecanizado, así que la marca es más fuerte que el archivo, según la leyenda de O.1 («⊢ mecanizado completo»). Pedir ◐, o mecanizar el paso: $f'(1)=0$ y $f''(1)<0$ en una variable, que es corto. | `RayDegreeLaw.v` l. 126–130; fila 6475 |
| media | 6453, 6454, 6464, 6465, 6466, 6467, 6468, 6474, 6497, 6511 (clase) | «⊢ … **∅** la optimización general sobre unidades» (y análogos) | Diez filas ⊢ llevan dentro un «∅» o un «medido, no demostrado»: Proposiciones 7, 8, 21 y 22, §3.2, Observaciones 16, 22, 23, 24 y 25. En las que comprobé (7, 22, 25 y 22-Prop), lo ∅ queda **fuera** del enunciado numerado, así que la marca es defendible. Pero la leyenda de O.1 no dice que ⊢ se refiere sólo al enunciado y que un ∅ dentro de la fila nombra algo que el enunciado no afirma. Un árbitro lee «⊢ … ∅» como una contradicción. No comprobé las seis restantes una por una. | O.1, l. 6412–6414; enunciados en l. 763, 769, 3775, 4813 |
| baja | 6451 (Corolario 8) | «donde $b=M\,\Delta v$ es la cota del sesgo de `proposicion2_bias_bound_local`» | La composición no está en ningún archivo. `RepeatedProbeChebyshev.v` no importa `Proposicion2NoisyProbe.v`: toma `b` abstracto con `Hbias : Rabs (g-gamma1) <= b`. El paso que cierra es trivial, pero la fila lo presenta como hecho. | `RepeatedProbeChebyshev.v` l. 24, 138–140 |
| baja | 6485 (Teorema 1) | «lo que exige canales de valor cruzados de signos opuestos (fila de la Proposición 23)» | La fila de la Proposición 23 lo prueba sólo en el **caso escalar** y dice «en dimensión general, medido, no demostrado». «Exige», sin restricción, va más allá. | fila 6475 |
| baja | 6465 (Observación 22) | «$\Lambda=\ln\rho(D_xF)$ en un punto fijo hiperbólico» | El enunciado (l. 765) define $\Lambda=\ln\lvert\lambda\rvert$. Hay dos objetos para una misma letra entre el enunciado y su fila. | paper l. 763–766 |
| baja | 6440 | «O queda fuera del alcance de `Coq.Reals` por diseño, declarado como tal.» | La oración se lee como si hablara del Apéndice O. Falta el sujeto: probablemente «o queda fuera…», con minúscula y unida a la oración anterior. No se entiende en una lectura. | aparato l. 466 |
| baja | 6457 (Proposición 14) | «el caso `n=0` no está mecanizado en ningún lado (trivial a mano)» | La fila es ⊢ y declara un caso sin mecanizar. Es trivial, pero contradice la leyenda. | `Proposicion14ivClosed.v` l. 16 (`'M[R]_n.+1`) |
| baja | 6505 (Observación 20) | «la cota $w_{i^\star}\ge1/(1+m\,e^{-\Delta/T})$» | En Coq aparece `INR (S m)` con rivales indexados $0..m$, o sea $m+1$ rivales. Es consistente con el «$m$ rivales» del paper sólo con un corrimiento de índice, y nadie lo declara. No es un error. | `SoftmaxGatherMargin.v` l. 43–47, 118–121 |
| baja | 6712–6776 (Material suplementario) | «Cada número citado … tiene aquí su artefacto y su guion» | `artifacts/gamma_two_level.json` aparece sin su guion. El guion existe (`analysis/gamma_two_level.py`) y no se nombra. Además, `test_blind_reading_misses_the_spectrum` está en `tests/test_gamma_hat_on_coupled_spectrum.py`, no en `analysis/run_sweep.py`, como sugiere la frase. | `ls analysis/gamma_two_level.py`; `grep -n` en tests |
| baja | 6560–6561, 6590–6591, 6656–6657 (Referencias) | «Cook, S. J. … / Cook, M.»; «Gurnee … / Gödel»; «Pustejovsky … / Pérez» | Hay tres pares fuera de orden alfabético. | lista de referencias |
| baja | 6587 (Geshkovski 2023b) | «(2023b) … *Bull. AMS*, 62(3) (2025)» | La etiqueta lleva el año del preprint y la revista el de la publicación. Conviene unificarlos. | — |
| baja | 6579, 6593 (Hautus), 6628 (Luft e Ingham), 6648 (Page y col.) | Fiez y col. 2020, PMLR 119 | Cuatro referencias sin identificador: ni DOI, ni arXiv, ni URL. Fiez y col. tiene arXiv:1906.01217 (sin verificar). | lista de referencias |

## Verificaciones que pasaron (muestra de filas del ledger, más de 25)

Abrí los `.v` y comparé el enunciado con la fila. Coinciden en objetos, cuantificadores e hipótesis:
- Definición 11 (`definicion11_geometric_product`) y Lema 3 (`lema3_iota_iso`).
- Observación 9 (`origin_is_equilibrium_iff_values_centered`).
- Observación 11(a) (`observacion11_a`, rama $c<0$, existencia, unicidad y tasa geométrica). Las ocho `Hypothesis` son premisas del enunciado; no hay hechos importados.
- Observación 19: las hipótesis `Hmargin`, `Hcov` y `Hgap` son las del enunciado.
- Proposición 2 (`proposicion2_noisy_local`, `proposicion2_bias_bound_local`).
- §3, umbral $\gamma=1$ (`gamma_invariant_iff_commensurable`).
- Observación 25 (`susceptibility_bounded_by_monotonicity`, `freedom_product_is_the_step`).
- Existencia del equilibrio rápido (`fast_equilibrium_is_exactly_zero_centroid`, `equilibrium_set_ignores_the_value_channel`).
- Proposición 24 (`proposicion24_i_recursion`, `proposicion24_ii_state` con lazo semidefinido).
- Proposición 23(vi) (`proposicion23_vi_unique_minimizer`, $R_e^4<2\mu$).
- Proposición 22(iii) (`no_transverse_expansion_with_explicit_step`).
- Ley reducida (`eigenvalues_at_the_basin_boundary`).
- Corolario 1 (`cor1_converges_iff`, con $\gamma\neq1$).
- Proposición 5(a), Proposición 9(iv) y (vi), Observación 8 (`repeller_explicit_radius`, `positive_margin_needs_d_plus_1_regions`) y Observación 12.
- Apéndice K.14 (`k14_tracking_vector`, con `Htraj_K` declarado como hipótesis, tal como dice la fila).
- Definiciones 5, 6 y 9 (`definicion9_m2`).
- Proposición 1 (`proposicion1_bridge`), Observación 21 (`culture_multiplier_stable`), Proposición 4(ii) y Proposición 6(ii) de orden 2 en $n$.
- Proposición 10, Observación 16 (`cube_push_response_en_el_cubo`), Proposición 13 (`proposicion13_linear`) y Proposición 18 (`proposicion18_sampled_chain`, cota $c/(1-c)^2N^2\varepsilon$).
- Lema 2 (`lema2_J_not_symmetric`), Observación 13 y Proposiciones 16(i) y 14(iv) (`real_spectral_theorem`).

Pasaron también estas comprobaciones de conjunto:
- Existen los **97** nombres de archivo `.v` de la tabla, y todo identificador entre comillas invertidas está declarado en `coq/`. Las únicas excepciones son `ClassicalChoice`, `pow_lt_1_zero` y `Pow_x_infinity`, que vienen de la stdlib, como dice la fila.
- No hay ningún `Admitted.` en `coq/theories` ni en `coq/theories_native`. Hay un solo `Axiom` (`non_identifiability`, en `ZeroKnowledgeProofSystem.v`) y 116 archivos WASM con `Hypothesis`, como dice O.1.
- Conteo de filas: 73 en total, 8 con ◐ y ninguna con ∅. Coincide con l. 6429.
- **Material suplementario**: existen todas las rutas (62). También existen las dos guardas nombradas.
- **DOIs** (sólo el formato, sin consultarlos): Absil, Baillon–Haddad, Bendixson, Benedicks–Carleson, Borkar 1997, Csiszár, Neubert–Caswell (SICI con corchetes, válido), Kalman 1960, Cook M. 2004, Gödel y Pattanaik–Xu. Los once están bien formados.

## Cobertura

Leí entero y en orden `artifacts/monografias/aparato.md` 433–823 con Read. Abrí los enunciados Coq
de las filas listadas, unas 40 de las 73. Los nombres los busqué con un script sobre toda la tabla. Leí
en `paper.md` los enunciados de las Observaciones 20, 22 y 25 y de las Proposiciones 7, 8, 22 y 23,
y el Lema de K.3. No corrí coqc, check.sh ni la suite.
