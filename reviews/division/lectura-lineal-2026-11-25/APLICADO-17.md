# Aplicado — tercera pasada: COQ-NUEVO-3 y 17-verificacion-2 (2026-11-26)

Fuentes: `COQ-NUEVO-3-2026-11-26.md` (tres cierres) y `17-verificacion-2.md` (V1–V16). Cada ítem se
verificó contra su `.v` antes de editar. Todo nombre de Coq citado abajo se abrió y existe en el archivo
que la fila nombra.

## Lo que cambió para el lector

Tres filas del Apéndice O pasan de ◐ a ⊢: Proposición 11, Proposición 23(vi) y Apéndice K.14. El ledger
pasa de 63 ⊢ y 12 ◐ a 66 ⊢ y 9 ◐ (`counts.py`). Las 16 correcciones de la segunda verificación están
aplicadas, salvo V13, que el cierre de K.14 dejó sin objeto.

## Los tres cierres

| Ítem | Decisión | Verificación y razón |
|---|---|---|
| Proposición 23(vi) | aplicado, ◐ → ⊢ | `rqe_equilibrium_exists`, `rqe_equilibrium_selection` (vía `choice`), `rqe_threshold_minimizer_composed`, `rqe_reduced_value_convex`, `rqe_objective_selection_free`, `rqe_second_moment_runaway_composed` leídos: descargan `Hqs`. La bola del casco se escribe $r_C$, no $\rho$ (la guarda de notación lo exige). Se agregó el desborde compuesto a la fila. |
| Apéndice O.1, axiomas | aplicado | `ClassicalChoice` da también la selección de la atención de equilibrio (`rqe_equilibrium_selection` usa `choice`). |
| Apéndice K.14 | aplicado, ◐ → ⊢ | `lyapunov_closed_form`, `cholesky_closed_form`, `cbl_euler_contracts_in_P`, `planar_game_tracking`, `cycle_branch_needs_the_P_norm` leídos. `cycle_branch_needs_the_P_norm` pide $0<a$ y $a(a+2)<1$, así que la fila dice «en la rama del ciclo con $\alpha_{\text{fast}}>0$», no la rama entera. La bola rápida hasta el horizonte y $K$ acotado quedan dichos como hipótesis del enunciado. La $P\succ0$ general en dimensión $n$ sigue en la fila del Teorema 1. |
| K.14, prosa | aplicado | «Contrae en las coordenadas $y=P^{1/2}x$…» → la norma $\Vert x\Vert_P$ con $P$ de forma cerrada en todo $\alpha\beta<1$, y las coordenadas de Cholesky $y=Tx$, como en el `.v`. |
| Teorema 1, fila | aplicado | «(K.14, ◐: ⊢ en $\mathbb R^n$…)» → «(K.14, ⊢ … y en la rama del ciclo)». La sonda de `test_ledger_cross_mark_detector_is_not_vacuous` se movió: ahora inyecta el ◐ viejo. |
| N.1(a) | aplicado | «◐: ⊢ con cualquier arranque rápido, salvo la instancia de la Proposición 9» → «⊢ …, también en la rama del ciclo de la Proposición 9, con la norma $\Vert\cdot\Vert_P$ explícita». |
| Proposición 11 | aplicado, ◐ → ⊢ | `normal_opnorm_spectral`, `normal_sigma_min_spectral`, `nsm_sigma_attained`, `normality_is_needed` leídos en `theories_native/NormalSigmaMinSpectral.v` (44 `Qed`). La fila no nombra `tests/…` (STYLE_GUIDE §VIII: el paper no cita archivos del repositorio fuera del ledger de `.v`); dice «término a término». `NormalSigmaMinSpectral.v` agregado a «Archivos». |
| Cabecera de `Proposicion11SigmaBound.v` | aplicado | «Not proved here» dice ahora que el paso normal está probado en el bloque nativo, y que la identificación $l=\lambda_{\max}$ para $D_xF$ simétrica no está probada, aunque el caso normal ya cubre a la simétrica. Sólo comentario; `coqc` código 0. |
| Tablas | aplicado | `sources/coq-verification-table.md`: filas de la Proposición 11, K.14, Proposición 23(vi) (umbral y convexidad). `coq/TEST_SUMMARY.md`: filas nuevas de `Proposicion23viExistence.v` (31 `Qed`) y `CycleBranchLyapunovTracking.v` (49 `Qed`), y la fila de `Proposicion11SigmaBound.v`. |

## V1–V16

| Hallazgo | Decisión | Razón; antes → después |
|---|---|---|
| V1 | aplicado | `Q_cont` pide un radio para todos los tableros del alfabeto. §2.3: «es continua en los del alfabeto» → «es continua, uniformemente, en los del alfabeto»; fila de la Proposición 1: «con un mismo radio para todos y la distancia del supremo sobre las celdas, … cae bajo ese radio»; las dos tablas: «con un radio común (`Q_cont`)». G.11 lo lleva por V2. |
| V2 | aplicado | La inducción de `stl_trajectory_rate` usa $\eta=1/4$ en `Q_cont` y pide $B(T)<\rho$. G.11 reescrito con el radio nombrado; el radio se llama $r_{\mathrm{enc}}$, no $\rho$, porque $\rho$ es del radio espectral (guarda de letras con dueño). El párrafo se partió en dos: el argumento de trayectorias abre párrafo. |
| V3 | aplicado | `kantorovich_bivector_sandwich` acota por $\Vert\delta_s\wedge w\Vert$, el grado 2 agregado sólo con claves one-hot. «La última frase también.» borrada; «de la última frase» → «del enunciado». Las dos tablas, con la salvedad. |
| V4 | aplicado | `obs6_sigma_surjective` está en convención de filas; en la del paper la elección es $K=(I-D_xF)HM-D_\theta F$, que da $D_\theta\tilde x^*=HM$ y $GHM=M$. |
| V5 | aplicado | La fórmula de la recurrencia, con cuatro letras sin dueño, → «la cola geométrica del residual rápido, $(1-\tfrac c2\eta)^kd_0$, se suma por inducción, sin sumas (`kss_forced_gronwall`)». |
| V6 | aplicado | N.1(b): «la acotación sin *weight decay*, la Lipschitz global con o sin él», verificado contra las dos filas de la tabla de K.13. |
| V7 | aplicado | Las dos notas de `sources/` (`libertad-de-meta-…`, `variedad-neutra-…`): «y, con $0<\eta\le1$, el producto es…». |
| V8 | aplicado | `stl_trajectory_rate` no pide tablero finito (cabecera: «Neither the board nor the lattice need be finite»). F.1 y N.2 dicen ahora que el campo medio determinista queda acotado en cualquier tablero a $T$ chica, y que lo abierto es el tablero no acotado bajo la lectura de muestreo. |
| V9 | aplicado | `stl_bad_encoder_breaks_the_limit` enuncia el paso 2: «bajo $1/2$ al segundo paso, a toda $T>0$» en G.11, la fila y `TEST_SUMMARY`. |
| V10 | aplicado | G.13 reescrito con el reemplazo propuesto; el enunciado de la Observación 25 dice «el radio espectral del paso y toda tasa que acote sus órbitas». `asymptotic_tie_when_rotation_spares_a_slow_mode` es la lectura de tasa; la del radio espectral sale de que $w$ es autovector. |
| V11 | aplicado | `p11s_sigma_from_opnorm` pide $\Vert D_xF\Vert_2<1$; `p11s_sigma_from_form` usa $l<1$. El ∅ propuesto no se escribió: el cierre nativo lo reemplaza. La identificación $l=\lambda_{\max}$ no hace falta para el enunciado y queda dicha en la cabecera del `.v`. |
| V12 | aplicado | Volumen 3: la contracción uniforme pasa a ser la condición de las dos conclusiones. |
| V13 | sin objeto | El ∅ de Lyapunov que el paréntesis explicaba ya está cerrado; N.1(a) se reescribió por el cierre. |
| V14 | aplicado | «sólo usa que los vecindarios posibles son finitos» → «no usa la dimensión, sino que los vecindarios posibles son finitos». |
| V15 | aplicado | `TEST_SUMMARY`: $B(T)=2m\sum_k\vert V_k\vert\,e^{-1/(2T)}$, y $(\rho=1-\tfrac c2\eta,\ \beta=\eta_sL_gd_0)$ tras la recurrencia, verificado contra la cabecera de `ConstantStepTrackingSharp.v`. |
| V16 | aplicado | Renombrados en `theories/BivectorLagrange.v` y en su copia `theories_native/BivectorLagrange.v`: `corolario2_LQ_value` → `lq_bivector_value`, `corolario2_LQ_bivector` → `lq_antisym_is_iota_bivector`, `corolario2_A_nonzero_iff` → `lq_antisym_nonzero_iff` (cuarto lema con el mismo prefijo, no citado fuera del archivo) y `corolario2_A_zero_iff` → `lq_bivector_zero_iff`. Ningún nombre nuevo existía en `coq/`. Citas actualizadas en la fila del Corolario 3 y en `sources/coq-verification-table.md`. `coqc` nativo código 0 en el archivo y en sus 12 dependientes transitivos de `_CoqProject`, y en la copia nativa; `./check.sh theories/BivectorLagrange.v` código 0. `reviews/architecture/COQ_COVERAGE.md` conserva los nombres viejos: las revisiones son registro histórico. El techo de `test_layers.py` no baja por esto: el archivo sigue nombrando otros resultados en su cabecera. |

## Guardas

- `test_layers.py::test_coq_naming_the_paper_only_goes_down` daba 218 > 217: `Proposicion23viExistence.v`
  usa los lemas `proposicion23_vi_*` del archivo del umbral, y el patrón de identificadores lo cuenta. No
  se subió el techo. Se limpió otro comentario: `PerturbedBaillonHaddad.v` decía «the measured eta_0 = 2
  beta of K.13» y ahora dice «measured on the satiated game» (sólo comentario; `coqc` código 0 en él y en
  su dependiente). Vuelve a 217.
- `test_paper_notation.py`: $\rho$ sin dueño en G.11 y en la fila de 23(vi) → $r_{\mathrm{enc}}$ y $r_C$.
- `test_paper_restated_facts.py`: la fila de `TEST_SUMMARY` de `Proposicion11SigmaBound.v` atribuía el
  conteo al último archivo nombrado; el conteo propio va al final y el nativo no lleva conteo ahí.
- `build_result_registry.py` regenerado; `counts.py` corrido después de cada edición.
- Corrida final, sin tubería: 399 passed, 3 deselected. Además `test_series*`, `test_volume*`,
  `test_essence`, `test_layers`, `test_doc_refs`, `test_guards_are_healthy`,
  `test_normal_sigma_min_seam`: 88 passed.

## Pasajes escritos en esta pasada (para la lectura de verificación)

`manuscript/paper.md`, en orden:
1. §2.3, enunciado de la Proposición 1: «si la extensión de $\mathrm{enc}$ … es continua, uniformemente,».
2. §2.3, «**Alcance.** La proposición se enuncia en una dimensión, pero su prueba (Apéndice G.11) no usa la dimensión, sino…».
3. Observación 25, enunciado: «Si además $A_Gw=0$, el radio espectral del paso y toda tasa…».
4. F.1: «En el campo medio determinista, con una codificación continua con radio común, la distancia…».
5. G.11, párrafo nuevo: «Iterar $G_{att}(T)$ pide leer tableros reales…» hasta «mientras la dura vale $1$».
6. G.13: «**El lazo asintótico.** Si $A_Gw=0$, $(I-\eta DG)w=(1-\eta m_G)w$: $w$ es autovector…».
7. K.14, caso lineal-cuadrático: «norma euclídea. Contrae en la norma $\Vert x\Vert_P$, …(Apéndice O).».
8. N.1(a), título: «(⊢ con cualquier arranque rápido, también en la rama del ciclo…».
9. N.1(b): «lenta refutada: la acotación sin *weight decay*, la Lipschitz global con o sin él».
10. N.2, ítem 2: «En el campo medio determinista la distancia de trayectorias, en cualquier tablero…».
11. Apéndice O.1, axiomas: «El axioma de elección (`ClassicalChoice`) da la existencia del mínimo … y la selección…».
12. Fila Proposición 11 (entera: marca, apertura «(i), (ii) y (iii) enteras», «Además $\sigma_{\min}$…» hasta «término a término», «Archivos»).
13. Fila Proposición 23(vi): marca, «**⊢ también la composición**…» hasta «`ClassicalChoice`.», y «compuesto con la existencia en `rqe_second_moment_runaway_composed`».
14. Fila Corolario 3: los tres nombres nuevos.
15. Fila Teorema 1: «(K.14, ⊢ en $\mathbb R^n$ …, también con arranque rápido fuera del equilibrio y en la rama del ciclo)».
16. Fila Observación 12: «En esta construcción la cota $1-w_{i^\star}$…» hasta el final de la celda.
17. Fila Apéndice K.14: marca, «Con arranque rápido fuera del equilibrio, la cola geométrica…», «(`tracking_sharp_euclidean`, …)», y «En el caso lineal-cuadrático la norma adaptada es explícita…» hasta el final.
18. Fila Proposición 1: «Para toda codificación … con un mismo radio para todos…» y «bajo $1/2$ al segundo paso».
19. Fila Observación 6: «(`obs6_sigma_surjective`: para la matriz $M$ que se quiera basta…)».

Otros archivos:
- `sources/coq-verification-table.md`: filas de la Proposición 1 («con un radio común»), la Observación 12
  («para $\Vert\delta_s\wedge w\Vert$ con claves cualesquiera…»), la Proposición 11 (estado y archivos),
  el Corolario 3 (nombres), K.14 (estado y archivos), la Proposición 23(vi) (convexidad, umbral y archivos).
- `coq/TEST_SUMMARY.md`: filas de `Proposicion1TrajectoryLimit.v`, `Proposicion11SigmaBound.v`,
  `Observacion12KantorovichSandwich.v`, `ConstantStepTrackingSharp.v`, y las nuevas
  `Proposicion23viExistence.v` y `CycleBranchLyapunovTracking.v`.
- `sources/libertad-de-meta-encuentra-a-la-continuacion-2026-09-12.md` y
  `sources/variedad-neutra-del-instrumento-2026-09-12.md`, línea 10: «y, con $0<\eta\le1$, el producto».
- `manuscript/volumen-3-identidad-y-cultura.md`: «Si el estado vuelve con una contracción uniforme, mover…».
- `coq/theories/Proposicion11SigmaBound.v`: cabecera, «Not proved here, but proved in the native block…».
- `coq/theories/PerturbedBaillonHaddad.v`: cabecera, «the eta_0 = 2 beta measured on the satiated game».
- `coq/theories/BivectorLagrange.v`, `coq/theories_native/BivectorLagrange.v`: los cuatro nombres.
- `tests/test_coq_table_drift.py`: la sonda de `test_ledger_cross_mark_detector_is_not_vacuous`.
