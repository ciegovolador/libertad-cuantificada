# Aplicado — tramo 11 (Apéndices M, N, O, Referencias y Material suplementario), 2026-11-26

Aplicador de `11-M-N-O.md` y de los pendientes para el tramo 11 de `APLICADO-01-02`, `-03-04`,
`-05-06`, `-07-08`, `-09-10` y `-14-15`. Texto: de «## Apéndice M.» hasta el final. Cada hallazgo se
buscó por su texto y se verificó contra el enunciado, el `.v` o el artefacto antes de editar.

Una comprobación mecánica cubrió el Apéndice O entero: todo nombre entre comillas invertidas de O.2
existe como declaración en `coq/` y vive en un archivo que su propia fila nombra. Las únicas
excepciones son de la biblioteca estándar (`ClassicalChoice`, `pow_lt_1_zero`, `Pow_x_infinity`).

## Las marcas del Apéndice O

La regla de O.1 dice que la marca es la del enunciado numerado. Ocho filas marcaban ⊢ un enunciado
que dice más que su `.v`, y bajan a ◐ con el eslabón nombrado. Los conteos son plantilla: `counts.py`
los llevó de 66 ⊢ y 9 ◐ a 58 ⊢ y 17 ◐.

| Fila | Lo que el enunciado dice y el `.v` no |
|---|---|
| Proposición 1 | que las trayectorias coincidan en el límite, y que con regla no constante ninguna $T_0>0$ dé la igualdad puntual (prosa, G.11) |
| Observación 6 | el régimen con $G$ de rango $m$: que $\Sigma=G\,D_\theta\tilde x^*$ recorra todas las matrices $m\times m$ |
| Proposición 11 | el paso $\Vert\Sigma\Vert_2\le\Vert G\Vert\Vert D_\theta F\Vert/\sigma_{\min}(I-D_xF)$ y la forma $1-\rho$ con $D_xF$ normal; $\Vert\Sigma\Vert_2$ entra como `HSig_opnorm` |
| Corolario 3 | el contraejemplo $m=4$ al recíproco |
| Observación 10 | $W_q,W_k$ rectangulares de rango $d$; el archivo pide cuadradas con inversa bilateral |
| Observación 12 | la distancia de Kantorovich, que compone sus cotas con `proposicion17_sandwich` en prosa |
| Proposición 23(vi) | la existencia de la atención de equilibrio: entra como `Hqs`; la da `FastEquilibriumExistsInteriorHull.v` (nativo), sin composición escrita |
| Apéndice K.14 | el término de arranque fuera del equilibrio que se apaga con $\eta_s/\eta$ (cola geométrica, en prosa); la rama del ciclo de la Proposición 9 en coordenadas $P^{1/2}$ |

La retractación llegó a las dos tablas: las ocho filas de `sources/coq-verification-table.md` bajaron a ◐
con la misma razón (la guarda `test_detailed_table_never_claims_more_than_the_paper` lo exigió para
seis; K.14 y la Observación 12 se bajaron por coherencia). La fila del Teorema 1 cita ahora
«(K.14, ◐: ⊢ … con arranque rápido en equilibrio …)», y N.1(a) dice lo mismo.

## Hallazgos de `11-M-N-O.md`

| Hallazgo | Decisión | Razón | Antes → después |
|---|---|---|---|
| A1 Observación 25 en N.10 y O | aplicado en la sesión principal | N.10 y la fila ya separan contracción de un paso y tasa asintótica; la fila cita `one_step_tie_sharp` y el contraejemplo | — |
| A2 «calcular $J$» abierto | aplicado | K.6 lo certifica por intervalos y lo mide en los factorizados | «y calcular $J$ en un estacionario» → «$J$ ya está calculado … Falta mecanizarlo sobre $F$» |
| A3 «la deciden … la Proposición 25» | aplicado | la 25 da el conjunto de equilibrios, sin unicidad ni recíproca | N.1(b), fila de existencia y fila de la Definición 7: «convergencia global» → «toda órbita va al conjunto de equilibrios» |
| A4 título de N.1(b) | aplicado | verificado en la tabla de hipótesis de K.13: mitades lentas refutadas, Lipschitz rápida sólo con regiones fijas | el título nombra sólo la estabilidad; una frase da el estado de las otras dos, con la Lipschitz rápida «con las regiones fijas», no «teorema» |
| A5 N.1(c) a $m=2$ | aplicado | el iterado es un mapa del plano (§4.5 lo dice) | «parcialmente cerrado» → «cerrado sólo para la ecuación lenta … el iterado … a $m=2$ sigue abierto» |
| A6 K.14 sin horizonte | aplicado | K.14, 5044–5049 | «(a) … cerrado condicional (⊢)» → «… en horizonte finito (⊢ con arranque rápido en equilibrio)»; la uniformidad en $t_f$ entra en la prescripción |
| A7 23(vi) y `Hqs` | aplicado | ver arriba | ⊢ → ◐; la fila nombra `Hqs`, el archivo nativo y la cota $r$ de `rso_second_moment_runaway` |
| A8 Observación 10 | aplicado | regla de O.1 | ⊢ → ◐, «Estrechamiento declarado» → «◐: …» |
| A9 seis filas | aplicado | Observación 6, Proposición 11: ◐; Proposición 7: cita `pursuit_gauge_kills_the_cross_term` ($bc<0$, cota $\max(a,d)$); Proposición 12: «criterio exacto» → «identidad exacta», con sus tres teoremas y la lectura de la ecuación lenta; Proposición 15: la cota pasó a la Observación 12 (10-A9), que baja a ◐; Observación 9: archivo y lema nombrados (A18) | — |
| A10 Corolario 5 sin vecindario | aplicado | la hipótesis es regla **y** vecindario | «portan reglas distintas» → «las conductas dejan de ser proporcionales: reglas distintas … o la misma regla leyendo vecindarios distintos» |
| A11 «conjeturada arriba» | aplicado | arriba no hay conjetura | «produce la identidad conjeturada arriba» → «da una identidad entre $b^P\wedge b^E$ y $B_A$»; «Esto cierra, en sentido negativo…» → «En el caso lineal-cuadrático, por lo tanto, … no son el mismo bivector» |
| A12 frontera sin $a=1$ | aplicado | N.7 y la fila de la Observación 22 | «en la rama $\gamma\ge0$» → «en el caso bilateral ($a=1$), rama $\gamma\ge0$» |
| A13 «caso lineal» por bilateral | aplicado | N.10 (título, cuerpo, cierre) y la fila de la Observación 24 | «caso lineal» → «caso bilateral»; el registro regeneró el título de N.10 |
| A14 símbolos | aplicado en parte | $\theta\to\vartheta$ para el ángulo en la Proposición 20 y el Corolario 5; $N\to\#\{V_i\text{ distintos}\}$ en la fila de la Observación 13 (la notación del enunciado); $\mu$ de la fila de la Proposición 24 declarado como el de la demostración. Diferidos: $e_1,e_2$ (lo comparte el Corolario 3), $\gamma$ en «más libertad-de-meta» | — |
| A14, $b^X$ como tercera lectura | rechazado | la Observación 15(b) ya dice «Leyendo $b^X:=-\nabla_x\mathcal F_X$» | — |
| A15 referencias | aplicado en parte | Fiez: identificador de `sources/bibliografia.md`. Page (121) y Hautus (68): sin identificador en la bibliografía; no se agrega ninguno de memoria | +`proceedings.mlr.press/v119/fiez20a.html` |
| A16 Material suplementario | aplicado | cada guion y artefacto comprobado con `ls`; todos los guiones en git salvo `delay_sign_axis_sweep.py` | `k11_protocol.py` → `k11_protocol.json`; `gamma_two_level.py`; nuevas: bancos de conectoma, presupuesto del cruce, proyección-I, ley del grado y contraste, regla nula, 23(vi); `h1_exploration.py` «imprime sus tablas y no escribe artefacto»; la frase de entrada → «su guion, y su artefacto cuando el guion lo escribe» |
| A17 «O queda fuera» | aplicado | | → «Lo que queda fuera del alcance de `Coq.Reals` por diseño se declara en su fila.» |
| A18 diez observaciones sin archivo | aplicado | archivos de `sources/coq-verification-table.md`, comprobados con `ls` | «— (9: …» → «Archivos: 1, `FieldTheory.v`; 2, `Pursuit.v` …» |
| C1 Observación 14 contra 335 | rechazado | el cuerpo ya no iguala la susceptibilidad con la pendiente de §3.2 (la Observación 25 y la fila $\gamma_{\max}$ del Apéndice A lo separan); la Observación 14 trata $\langle\kappa\rangle_0$ y $\gamma$, no $\vert\lambda\vert$ | — |
| C2 «refuta» | aplicado | | «refuta las dos identificaciones» → «refuta, con un contraejemplo lineal-cuadrático, …» |
| G1 filas de 300 a 700 palabras | diferido | mover la historia a la tabla de `sources/` es una pasada propia, fila por fila, con grep de cada `Hypothesis` | — |
| G2 «se exploró» | aplicado | `sources/disonancia-rango-ape-demostrado.md`: rango$(A_{PE})\le1$ bajo $S_J\equiv0$, demostrado | «se exploró y no separa frecuencias» → «con $S_J\equiv0$, el bloque cruzado $A_{PE}$ tiene rango a lo sumo uno, y no hay dos frecuencias» |
| F1 abiertos fuera de N | aplicado | la constante $2\times10^{-4}$ (J) y la necesidad de $r_S+r_A<1$ (K.13). La pertenencia del instrumento a la Observación 23 es un ∅ de mecanización, no un abierto matemático; el iterado a $m=2$ y la uniformidad en $t_f$ entraron por A5 y A6 | ítem 12 nuevo, id generado por `build_result_registry.py` |
| F2 recongelar | aplicado | §4.6, líneas 862–868 | ítem 13 nuevo, id generado |

## Pendientes de otros tramos

| Pendiente | Decisión |
|---|---|
| 01-02: fila de la Observación 26, $c_f\to c_\Psi$ | aplicado, y $g,f\to h,\Psi$ en la misma fila |
| 01-02: M ~6283, susceptibilidad = pendiente | ya aplicado en la sesión principal (N.10) |
| 03-04: fila de la Observación 25 puede citar G.13 | no aplicado: ninguna fila de O cita la demostración en prosa. Pero el enunciado de la Observación 25 no lleva «(Demostración: Apéndice G.13)»: **pendiente para la sesión principal** |
| 05-06: «$W_v$ singular» en O | aplicado: proyección-I «no inyectiva»; dicotomía de la Proposición 23 «no suprayectiva» ($\ell\in\ker W_v^\top$) |
| 05-06 y 07-08: Material suplementario | aplicado (A16) |
| 07-08: Observación 6, Proposición 7, Proposición 25, retardo propio | aplicados; el retardo cita `own_delay_destabilizes` |
| 09-10: K.14, 23(vi), Observación 6 (orden de factores), Corolario 3 y Proposición 11, 11(ii), Proposición 13, Proposiciones 16 y 17 | aplicados; la fila de la 13 dice «⊢ sólo el campo lento lineal, que incluye el de la Proposición 9»; la de 16 y 17 no lleva título y su contenido coincide con los enunciados |
| 09-10: guion del intervalo $\rho$-SP de $n=11$ | **pendiente para la sesión principal**: no existe |
| 14-15 A10: N como lista completa | N ahora tiene los ítems 12 y 13; la guía decide la sesión principal |
| Observación 21 en O | aplicado: $a,m\to a_{\mathrm c},m_{\mathrm c}$ |

## Archivos tocados fuera del paper

- `sources/coq-verification-table.md`: ocho celdas de estado, ⊢ → ◐ con la razón.
- `tests/test_coq_table_drift.py`: la sonda de `test_ledger_cross_mark_detector_is_not_vacuous` pasa a
  «(K.14, ◐: ⊢ en …» e inyecta ⊢; sin la nueva sonda la guarda fallaba por «the probe moved».
- `manuscript/result-ids.json` y anclas de N.12–N.13: `analysis/build_result_registry.py`.
- `manuscript/volumen-5-la-reina-roja-de-las-reglas.md`: `analysis/donde_refutarlo.py` refrescó la
  marca de la Observación 6 (⊢ → ◐).
- Conteos: `analysis/counts.py`.

## Pendientes para la sesión principal

- Volúmenes y guía que digan «mecanizado» de las ocho filas que bajaron (sólo el volumen 5 tenía una
  marca generada; el texto libre no se revisó).
- Mecanizar los ocho eslabones: los más baratos son el contraejemplo $m=4$ del Corolario 3, la
  cláusula de $T_0$ de la Proposición 1, el rango $m$ de la Observación 6 y la cola geométrica de
  `k14_tracking_vector` (09-A2).
- Referencias 68 y 121: buscar el identificador en la fuente y agregarlo a la bibliografía primero.
- `h1_exploration.py` debe escribir su JSON; `delay_sign_axis_sweep.py` y su artefacto, a git.
- G1: las filas largas de O (Proposición 25, 23, Definición 7, existencia) a tres frases.

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 357 pasan. Antes de los
generadores fallaban cinco: la tabla detallada (seis filas), la cita cruzada de K.14 y su sonda, el
volumen 5 y el registro sin los ítems nuevos. Volúmenes, esencia, capas y `test_doc_refs.py`: 69 pasan.
