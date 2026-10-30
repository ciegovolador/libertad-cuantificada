# Changelog

Todos los cambios notables sobre la rama por defecto, con fecha. Formato
basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/); las
versiones son etiquetas `git tag` cuando existen (el proyecto todavía no
parte de versiones formales — hasta entonces, el encabezado es el `HEAD`).

El paper, los `.v` y los laboratorios viven en `manuscript/`, `coq/` y
`artifacts/`; las auditorías de rigor quedan registradas en `reviews/`.

## HEAD (sin versionar)

### Corregido (2026-10-30, auditoría independiente)
- **Observación 19 sin margen supuesto** (`Observacion19Margin.v`, `observacion19`): el margen $r_0$ es una fórmula de los datos derivada de la admisibilidad, $p^*$ lo da la Observación 11, y la (i) entra como la enuncia el paper —una cota $D<r_0$ de la forma cuadrática de $\Delta$— en vez de la constante por entradas, que queda como caso (`o19_cov_explicit`). Las cotas de la consulta pasan a `SoftmaxQueryBounds.v`, compartido por las dos cadenas.
- Marcas en el cuerpo del paper que contradecían el Apéndice O (Proposición 5, Observación 15); notas que seguían describiendo Opial y la cota $o(\Vert x\Vert)$ como importadas (`coq/README.md`, `coq/TEST_SUMMARY.md`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, la tabla de verificación y tres notas de `sources/`); el registro de resultados regenerado.
- **Guardas nuevas**: `test_inline_body_marks_match_apendice_o`, `test_generated_links_open_the_paper_at_a_real_heading`; la guarda de la composición de la Observación 11 ya no depende de una frase.
- **Para quien llega**: los links de la guía de lectura, NUCLEO y MAPA abren el paper en la sección del resultado (antes eran `ref:<uuid>`, que ningún visor sigue); la guía suma γ y λ, une las dos lecturas de las virtudes y explica cómo comprobar un ⊢ con `Print Assumptions`; el paper glosa a Lewin y las copias lentas en su primera mención; el README une sus secciones de build; `mpmath` y Playwright quedan declarados (`analysis/pyproject.toml`) y la suite tiene un solo comando.
- **Segunda revisión independiente**: la guarda de la composición de las Observaciones 11 y 19 buscaba nombres como texto y pasaba con una prueba que suponía el margen y el punto fijo (el nombre estaba en un comentario); ahora sigue la prueba sin comentarios, exige que $p^*$ se produzca y que el margen sea el derivado, y fija las premisas de cada `Section`, verificada contra cinco defectos inyectados. Además: el encabezado de dos archivos con el número de `Qed` desfasado, un `Require` duplicado en `Observacion19Margin.v` (59451 líneas), filas superadas que empezaban por el estado viejo (`coq/TEST_SUMMARY.md`, tabla de verificación), «propuesta» en NUCLEO, y para quien contribuye: cómo compilar en nativo un archivo con dependencias, el devcontainer, `ALL_THEORIES`, y un `Print Assumptions` que no toca el archivo original.
- **Barrido de la misma clase, en todo el paper**: 52 citas de teoremas en el Apéndice O sin su archivo (16 filas; guarda nueva `test_apendice_o_rows_name_the_file_of_each_theorem`, verificada contra el paper de esta mañana); siete frases que narraban la historia de la edición («ya no es», «se cerró») en presente; «regiones admisibles» y «acotación casi segura» al Apéndice A, y la admisibilidad con su radio $\rho$ en el enunciado de la Observación 11; Brouwer junto a Opial entre los hechos importados del §6.4; dos punteros de fila con la dirección equivocada.

### Añadido (2026-10-29)
- **Observaciones 11, 19 y la ley reducida del observable (◐ → ⊢; §6.4: 60/8/0)**. La Observación 11(a) entera sin hechos importados (`Observacion11FixedPointExists.v`, `observacion11_a`): el punto fijo existe por Banach sobre la retracción radial a una bola más coercividad en su borde, es único por monotonía fuerte entre dos puntos, y toda órbita converge a él a tasa geométrica (cocoercividad + monotonía fuerte, `Observacion11GeometricConvergence.v`); $\rho(D_pF)<1$ en todo punto (`Observacion11SpectralRadius.v`). Opial deja el bundle: `opial_convergence` era el único `Axiom` que sostenía un resultado numerado. La Observación 19(ii) para la dinámica real sin cota $o(\Vert x\Vert)$ supuesta (`Observacion19RealDynamics.v`). La ley reducida en dimensión general (`ReducedObservableLawGeneralDim.v`, nativo): $\dot B=-2\mu B$, decaimiento a lo largo de toda solución y autonomía del observable sobre la rebanada. Para que `check.sh` (que aplana dependencias) acepte la composición, la cadena saciada renombró `dotp`/`vsub` → `sdotp`/`svsub` y cuatro lemas auxiliares.

### Añadido (2026-10-26)
- **Definición 6 (◐ → ⊢; §6.4: 58/10/0)** (`Definicion6DestiniesPartition.v`, 13 `Qed`): los seis destinos codificados con su precedencia, y la partición que la definición afirma —exhaustivos y excluyentes—, más sus dos destinos imposibles por construcción (sin escape en un espacio acotado; en un tablero finito, toda órbita eventualmente periódica).
- **Tres filas más a ⊢ (§6.4: 57/11/0)**, en el bloque nativo:
  - **Observación 6** (`ContractionBranchDifferentiable.v`, 20 `Qed`): bajo su propia hipótesis, la contracción uniforme en $x$ (en cualquier norma equivalente a la del máximo), las ramas de $\tilde F$ existen —el mínimo de $\nu(gx-x)$ sobre una bola invariante compacta es cero, sin completitud—, son únicas y diferenciables sin función implícita, y $I-D_xF$ es invertible por la propia contracción. Apéndice K.21 sigue esa ruta.
  - **Proposición 6** (`Proposicion6SecondOrder.v`, 15 `Qed`): la condición de segundo orden en dimensión $n$, por Taylor de una variable a lo largo del segmento y la compacidad de la esfera. «Pide Taylor multivariado» no era el obstáculo. Apéndice K.16 sigue esa ruta.
  - **Definición 9** (`Definicion9RedQueenGeneralDim.v`, 13 `Qed`): en dimensión general sobre el espectro complejo, con las dos condiciones necesarias del texto ($A\neq0$, $S_J\not\succ0$) y el régimen no vacío.
- **Fila desfasada en la tabla de verificación**: la de las Definiciones 5–9 decía ∅ para 5, 6, 8 y 9, que tienen fila propia con ⊢ o ◐; queda como la fila de la Definición 7.
- **Lema 2 entero (∅ → ⊢; §6.4: 54/14/0)** (`coq/theories_native/Lema2EquilibriumSensitivity.v`, 63 `Qed` con la Observación 6, mathcomp-analysis). El ∅ decía «necesita el teorema de la función implícita»; leído desde su hipótesis no lo necesita: la estabilidad rápida local ya es una rama $C^1$ de puntos fijos con $\rho<1$. (i) es la regla de la cadena sobre $x^*=F(x^*;\theta)$ y la inversión de $I-D_xF$ (también sobre la tangente de una hoja); (ii) los cuatro bloques, la continuidad de $J$ y un testigo de que no es simétrica. Apéndice K.15 sigue esa ruta.
- **Observación 6 desde el Lema 2(i), en un solo núcleo** (`observacion6_full`): misma observación en $\theta_0$, $D_\theta\tilde x^*$ cualquiera, $A$ no identificable. Sigue ◐ por un paso: que la contracción uniforme del enunciado dé la rama $C^1$ de $\tilde F$ (función implícita).
- **Ítem 9 de §6.1 estaba desfasado**: daba las Proposiciones 9 y 23(vi) por ◐ y la 6 por ∅; son ⊢, ⊢ y ◐ en el Apéndice O.
- **Proposición 4 entera (∅ → ⊢; §6.4: 53/14/1)** (`coq/theories_native/Proposicion4SpectralRadiusCriterion.v`, 73 `Qed`, mathcomp nativo): el criterio $\rho(D_xF)$ en dimensión $n$ sobre un Jacobiano real. (i) decaimiento exponencial con $\rho<1$; (ii) una perturbación **real** que explota con un autovalor de módulo $>1$; (iii) las órbitas acotadas forman un subespacio propio, con el ejemplo $\mathrm{diag}(2,1)$; el filo, a lo sumo polinómico; el caso escalar. Por la triangulación de Schur de mathcomp y una norma reescalada, sin Gelfand ni Jordan: el motivo del ∅, «necesita normas de operador», no era el obstáculo. Apéndice G.9 sigue ahora esa ruta. De paso: la cabecera de `Continuation.v` y una fila de `coq/TEST_SUMMARY.md` atribuían a la Proposición 4 lo que es de la 3.

### Añadido (2026-10-25)
- **Proposición 24 entera (◐ → ⊢; §6.4: 52/14/2)**: el flujo de (i) (`FreeEnergyFlowConverges.v`, 29 `Qed`), el par con la copia lenta de (iv) (`FreeEnergyPairFlowConverges.v`, 17 `Qed`) y la fórmula de $\dot\varphi$ con (ii) entera (`FreeEnergyExpansiveNoApproach.v`, 3 `Qed`), sin LaSalle ni compacidad y con tasas exponenciales. La demostración de K.13 sigue ahora la ruta mecanizada.
- **Proposición 24(i), el paso al límite de la recursión, sin compacidad** (`FreeEnergyRecursionConverges.v`, 31 `Qed`): bajo el umbral del paper y con regiones admisibles, $\Vert p_t-p^*\Vert^2\le Ar^t$ con $r<1$. La «compacidad» que la fila daba como razón del ∅ no hacía falta: la desigualdad de la unicidad, $x(e^x-1)\ge0$, hecha cuantitativa en el subnivel acotado, da monotonía fuerte y una tasa geométrica. La fila sigue ◐ por el flujo continuo y el par de (iv).
- **Proposición 23(vi) entera (◐ → ⊢)**: el mínimo existe y es la covarianza autoconsistente (`proposicion23_vi_minimizer_exists`, `proposicion23_vi_self_consistent`). Primer uso del axioma de elección de la biblioteca estándar (`ClassicalChoice`), declarado en el archivo, en su fila y en §6.4, y guardado por `test_library_axiom_imports_are_disclosed`. §6.4: 51/15/2.
- **La lectura de EDO de la ley reducida** (`WeightDecayObservableDynamics.v`): decaimiento exponencial del desbalance a lo largo de toda solución, las dos ramas invariantes, la ley y el umbral de la rama $q=-k$, y los autovalores del campo decaído.
- **El umbral $2\mu>R_e^4$ de la Proposición 23(vi), para la unicidad** (`ReducedObjectiveUniqueBelowThreshold.v`): el lema de Hoeffding en forma finita y la cota de suavidad con su constante exacta; falta la existencia del mínimo.
- **Apéndice K.3 sin hipótesis de Jacobiano** (`SoftmaxAttentionNonExpansive.v`): la cota que antes se importaba sale de la propia *softmax*; $b$ es no expansiva bajo el umbral del paper, contracción con factor $K/T^2<1$ bajo el estricto, y ahí tiene punto fijo único (Banach). La fila sigue ◐ sólo por Brouwer y Opial en el régimen no estricto.
- **Proposiciones 5 y 9 y Observación 15 (◐ → ⊢)** (§6.4: 50/16/2): la Proposición 9 derivada de su propia capa rápida y sus objetivos (`Proposicion9FromTheFastFixedPoint.v`, 28 `Qed`): punto fijo, convergencia del mapa por $M^2=\alpha\beta I$, $J$ derivada en vez de definida, Hessianos, trayectorias con convergencia exponencial (`p13_exponential`), Nash estricto del juego reducido; la Observación 15 desde los gradientes de esos objetivos; la parte (a) de la Proposición 5 en `RuleSensitivityProbe.v`.
- **Ocho filas salen de ∅** (§6.4: 47/19/2): Proposición 10 y Observación 13 ⊢ (`RuleSensitivityProbe.v`, `EmpowermentDeterministicChannel.v`); Definiciones 5 y 8 ⊢, codificadas como definiciones de Coq y usadas (`ContinuationAndRedQueenDefinitions.v`, `MyopicNashFirstOrder.v`); Observación 6, Proposición 6 y Definiciones 6 y 9 ◐, cada una con lo que falta nombrado. Quedan ∅ sólo el Lema 2 (función implícita en $n$ dimensiones) y la Proposición 4 (radio espectral en $n$ dimensiones).
- **Proposición 13 (∅ → ◐)**, en `PlanarLinearNoBoundedChaos.v` (36 `Qed`): para el caso escalar de la Proposición 9 que el enunciado nombra, y que usa la tabla de destinos, el caos acotado es imposible sin Poincaré–Bendixson. El campo lento es lineal con $\det J>0$, y $W=\det A|\theta|^2+|A\theta|^2$ cumple $\dot W=2\,\mathrm{tr}A|A\theta|^2$: converge, escapa, o (con $c_0-a_0=2$) es la única solución periódica por cada punto. El enunciado $C^1$ general sigue ∅. §6.4: 43/15/10.
- **Proposición 1 entera (◐ → ⊢)**, en `AutomatonBridgeSampledChain.v` (48 `Qed`, en el bundle web): `proposicion1_bridge` para todo autómata con la numeración de vecindarios del enunciado, uniforme en configuraciones y celdas, e instancias cerradas `proposicion1_elementary` (256 reglas sobre $\mathbb Z$) y `proposicion1_conway` (Juego de la Vida sobre $\mathbb Z^2$).
- **Proposición 18 (◐ → ⊢)** sobre la cadena muestreada misma (`proposicion18_sampled_chain`): la ley exacta de $Y_k$ como suma finita sobre tableros, de la que salen las dos desigualdades que `proposicion18_converges` tomaba como hipótesis. §6.4: 43/14/11.
- **El conteo de regiones de la Observación 8, mecanizado** (`positive_margin_needs_d_plus_1_regions`, `ExplicitRepellerRadius.v`, ahora 96 `Qed`): con $\sum_iV_i=0$ un margen positivo exige $R\ge d+1$. Si $R\le d$, `underdetermined_has_nonzero_solution` (menos ecuaciones que incógnitas, por eliminación, sin teoría de rango) da un $x\ne0$ ortogonal a toda virtud, y la forma $\langle x,D_pb(0)x\rangle$ se anula contra el margen. El simplex muestra que la cota se alcanza.
- **La Observación 12 entera (◐ → ⊢)**, sobre los pesos *softmax* reales de su construcción (`observacion12_entropy_collapse`, `AggregateWedgeNormObservacion12.v`, 43 `Qed`), vía la identidad de energía libre $H(w)=\ln Z-\langle\alpha\rangle_w/T$ (`softmax_entropy_free_energy`). No usa la Proposición 16: con claves one-hot, $g=1$ y los pesos se calculan.
- **Proposiciones 16 y 17 (∅ → ⊢) y la capa analítica de la 18 (∅ → ◐)**, en `Proposicion16GramSelfDominance.v` (42 `Qed`), desde la Definición 2 con claves arbitrarias. 16(i) en las dos direcciones (`proposicion16_i`): el «sólo si» lo da un testigo binario que falla por $\ge\tfrac12$ a toda temperatura. 16(ii) es la tasa más la cota por el bivector; 16(iii) es el redondeo exacto bajo $T^\star$. La 17 está entera: costo único de los acoplamientos, tasa, dominancia y sándwich. De la 18 están la serie y la convergencia; el modelo de probabilidad de la cadena queda abierto. Tabla de §6.4: 68 filas, 41/16/11.

### Corregido (2026-10-25)
- **Auxiliares repetidos que impedían importar dos archivos juntos**: los de `FluctuationDissipationGeneralDirection.v` (iguales a los de `BendixsonGeneralDim.v`) pasan a `fdg_`, y el `vsub` de `JacobianSegmentIntegralBound.v` (igual al de `BanachContractionDecay.v`) a `jsb_vsub`. La guarda de duplicados también falla ahora cuando un nombre pierde un dueño.
- **La guarda de tablas paraba en la primera línea sin `|`**, y GFM no termina una tabla ahí: la sigue como fila. Así una fila de `coq-verification-table.md` partida en 83 líneas escondía unas 200 filas de toda revisión, y siete de ellas tenían una cuarta celda que GFM descarta en silencio (sus notas «Ver `sources/…`» nunca se veían). La guarda ahora marca la línea y sigue; las ocho filas quedaron unidas y una línea de demostración del paper (Corolario, G.8) que se mostraba como celda quedó separada.
- **Apéndice K.3 decía que la derivada de la *softmax* no estaba mecanizada**: lo estaba (`fluctuation_dissipation_general_direction`); lo que falta es componerla con `nonexpansive_from_jacobian_bound`. Corregido en la fila, en el cuerpo y en la tabla de verificación.
- **Dos filas de tabla rotas** por un $|\theta|^2$ sin escapar (la corrida 10 falló sólo en `test_markdown_tables_are_wellformed.py`); ahora `\vert`, y esa guarda está en la lista barata de la skill.
- **Dos motivos de ∅ eran falsos.** «`Coq.Reals` no tiene alfabetos finitos ni autómatas» (Proposición 1) y «pide una medida sobre trayectorias» (Proposición 18). La prueba de la 18 en el paper pasó del tiempo de primer desvío a la ley de cada $Y_k$, que es lo que el archivo verifica; G.11 dice ahora que la convergencia es uniforme.
- **`Bisimulation.v` decía en el navegador que el puente no estaba formalizado**, con la numeración vieja («Proposicion 5»); su cabecera apunta ahora a los archivos que lo prueban.
- **La tasa de la entropía en la Observación 12.** Decía que $H(w)$ colapsa «a la tasa $e^{-g/T}$ de la Proposición 16». Exactamente, $H(w)=\ln(1+(m-1)e^{-1/T})+\varepsilon/T$, así que $H/\varepsilon\sim1/T\to\infty$: mismo exponente, un factor $1/T$ de más. El grado 2 sí va a la tasa de $\varepsilon$, $(m-1)\Vert\cdot\Vert^2=\varepsilon^2$. Lo encontró la mecanización y lo confirmó la numérica antes de editar ($H/\varepsilon=11{,}00$ a $T=0{,}1$).
- **Una guarda leía la redacción vieja de §6.4** (`test_paper_coq_preamble_side_counts_match_the_tree` buscaba «importan hechos externos»; la frase corregida dice «declaran premisas como `Hypothesis`»). La corrida autoritativa de 1 h falló por eso; la guarda sigue ahora a la frase, con inyección verificada.
- **El enunciado de la Proposición 16, al mecanizarlo.** (i) pedía «toda regla con virtudes $V_i$ distintas», condición vacía para un autómata binario, y su «sólo si» se apoyaba en que un peso «no se anula en el límite». Ahora cuantifica sobre la regla y prueba el «sólo si» con la regla binaria. (iii) necesitaba $\ln(4V_{\max}(m-1)/\delta_A)>0$ sin decirlo; ahora lo deduce de que alguna virtud difiera de $V_{i^\star}$.
- **Un paso de la skill attack-coq-gap repetía el número 6b**; ahora es 6k.
- **Dos afirmaciones del paper sin teorema, encontradas por una revisión independiente.** La fila de la Proposición 1 decía que su contenido por celda «es ⊢ como caso one-hot de la Proposición 16(i)», pero ningún archivo hacía esa instanciación; ahora la hace `proposicion1_per_cell` ($g=1$). Y la cautela «para una regla fija el «sólo si» no vale» vivía sólo en un comentario; ahora es `proposicion16_fixed_rule_only_if_fails` (claves iguales, regla constante), así que podarla rompe la compilación. Además (i) pide $|A|\ge2$, el «sólo si» usa dos letras cualesquiera de $A$ (`proposicion16_i_alphabet`), y «tasa exacta» pasó a «tasa explícita» en §1.1, `MAPA_CONCEPTUAL.md` y NUCLEO: la (ii) es una cota, lo exacto es el redondeo de la (iii).
- **README decía «curaduría de 27»** teorías en el sitio y `ALL_THEORIES` tiene 29; nada ataba el número a la lista. Guarda nueva: `test_web_showcase_count_in_readme_matches_build_list`, verificada no vacía reponiendo el 27.
- **El grep de colisiones de la skill (paso 6k) sólo miraba el primer nombre** tras `rewrite`/`apply`; ahora mira todo identificador. Los pasos 6k y 6l van después del 6j.
- **Corolarios**: el orden de lectura 1, 2, 7, 3, 4, 6, 5 queda, medido por la regla de STYLE_GUIDE (101 citas externas a 3–5 quedarían ambiguas); el caso quedó registrado ahí junto a los del Apéndice H y K.

### Añadido (2026-10-24)
- **La recíproca de la Proposición 24, (iii), mecanizada en toda dimensión** (`ExpansiveLoopConverse.v`, 24 `Qed`): con $a=W_{qv}u$ y $\mu=u^\top W_{qv}u>0$, las regiones $\pm u$, $\pm g_j$ (los ejes proyectados fuera de $a$) son admisibles (`cv_no_supporting_halfspace`) y $W_vu$ es autovector **exacto** de $D_pF(0)$ con autovalor $1+\eta\mu/((d+1)T)>1$. Reemplaza el argumento con $\varepsilon\to0$ de la prosa, y la letra vieja $K$ del enunciado pasa a $W_{qv}$.
- **La Observación 9 con existencia incluida en una familia**: el origen es punto fijo **syss** $\sum_iV_i=0$ (`origin_is_equilibrium_iff_values_centered`), leído desde la Definición 2.
- **La cota de la Observación 12**, $\le1-w_{i^\star}$ (`observacion12_off_target_bound`); la fila sigue ◐ porque la mitad de la entropía usa la tasa de la Proposición 16.
- **Lectura**: tabla de resultados principales al cierre de §1.1, guardada contra el Apéndice O (`test_section_11_results_table_matches_apendice_o`); el Resumen sin números de resultado; la Definición 1 partida en una lista de lecturas; qué significa ∅ (no «sin demostrar»); `manuscript/GUIA_DE_LECTURA.md`, citada por id y sincronizada por `analysis/doc_refs.py`.
- **Numeración y guardas**: «Corolario 2bis» es el Corolario 7; la guarda de sufijos bis/ter cubre ahora todos los tipos de resultado, y la de la letra vieja $K$ también la forma cuadrática $u^\top Ku$, que se le había escapado.
- **La Observación 8, desde la Definición 2** (`ExplicitRepellerRadius.v`, 85 `Qed`): el único centrado que hace falta es el de las virtudes, $\sum_iV_i=0$ —en $p=0$ la partición $Z(C)$ no ve a las claves—, así que la hipótesis de claves centradas cae; en la Definición 1 es $W_v\sum_ie_i=0$. Radios explícitos en $(W_q,W_k)$ y en las $W_v$ que mantienen $\sum_iV_i=0$ (`repeller_joint_radius`), el simplex regular de la prosa construido (`regular_simplex_repels`, $r^*=1/d$, $\pm1$ en $d=1$), y el archivo registrado en el bundle del navegador (`analysis/build_coq_web.py`), que el port anterior había omitido. El §6.4 deja de listar la bola de la Observación 8 entre los límites sin maquinaria espectral.

### Añadido (2026-10-16)
- **La mitad dinámica de la Proposición 22(iii), mecanizada**: por debajo de $T_c$ y con paso
  acotado, el equilibrio simétrico no expande transversalmente
  (`TransverseNonExpansionBelowCriticalTemperature.v`, 14 `Qed`): un mapa autoadjunto lineal con
  forma acotada por $\pm\lVert x\rVert^2$ no expande, por polarización, sin teorema espectral; y
  basta $\eta\sum_k\lVert c_k\rVert^2\le2NT^2$.

### Cambiado (2026-10-13 → 2026-10-16)
- **Numeración y glifos**: las Observaciones 5bis/5ter/11bis son 17/18/19; el lazo
  consulta–valor es $W_{qv}$ (antes $K$, la letra de las claves); en el Apéndice E, la tabla
  periódica del sitio y el mapa, «demostrado» es ✓, y ⊢/◐/∅ queda sólo para la mecanización. La
  fila F6 de la tabla del sitio vuelve a coincidir con el Apéndice E.3.
- **Título único** «Libertad cuantificada y reglas de autómatas»; siglas desplegadas en el
  paper; la partición resultado por resultado (⊢/◐/∅) pasa del §6.4 al **Apéndice O**.
- **Citas por id estable fuera del paper**: los laboratorios usan `[[ref:<uuid>]]`
  (`analysis/paper_refs.py`) y NUCLEO.md/MAPA_CONCEPTUAL.md `[etiqueta][8-hex]`
  (`analysis/doc_refs.py`, `tests/test_doc_refs.py`).
- **Un símbolo, un significado**: el invariante de gauge pasa a `\overline W`, el autovalor
  de `M` a `λ_M`, el instrumento del Apéndice J a `λ_cult/μ_cult`, el Jacobiano de estados a
  `D_xF`, el codificador de la Proposición 1 a `enc` y la acción lineal de la Definición 5 a
  `L_E` (notación retirada vigilada en `tests/test_paper_notation.py`).
- **`S/C` como bits y átomos, una lectura de la Definición 2**: `S` suma lo que cada región
  produce (bits) y `Z(C)` sólo cuánto encaja cada región con la necesidad (átomos; en un
  autómata, la forma; en un modelo de lenguaje, lo que el harness pone en contexto). Las dos
  mitades leen las mismas regiones, así que es una lectura, no una consecuencia.
- **Reformulaciones con sus hipótesis** (`tests/test_paper_restated_facts.py`), primera
  mención de cada resultado de apéndice con su apéndice (`tests/test_paper_readability.py`),
  y la relación `Λ = ln ρ` corregida: vale en todo punto fijo; la hiperbolicidad es lo que
  deja decidir a su signo.
- **Build**: se quitó el paso de Chromium (nada lo usaba; el PDF lo hace Typst);
  `build_orchestrator.py --skip` hace que `build_all.sh --skip-coq-web` saltee de verdad el
  Coq interactivo; el devcontainer usa Rocq 9.1.1 y MathComp como `coq/README.md`
  (`tests/test_toolchain_versions_agree.py`). Un solo `.venv` en la raíz, desde
  `analysis/pyproject.toml` con `[dev]`, para construir y para correr la suite;
  `run_tests.sh` ya no se corta tras la primera suite que pasa; el link al PDF aparece sólo
  si el build lo generó, y la comprobación posterior a publicar lo sigue.

### Añadido

Los conteos de `Qed` de cada entrada son los de su fecha; los archivos pudieron crecer después.

- **El Teorema 1 tiene instancia sobre `F` mismo, y el delta con Mazumdar–Ratliff–Sastry es un enunciado**
  (2026-10-01). Tres obstrucciones estructurales, cada una con reparación exacta:
  (1) con `W_v` singular, `ℓ·(βp+λ'p')` se conserva para todo `ℓ ∈ ker W_vᵀ`, así que
  `ρ(D_xF)<1` es imposible en el espacio entero —junto con el congelamiento a `W_v`
  inyectiva, «ρ<1» y «J≠0» nunca valen a la vez— y la estabilidad rápida se enuncia
  **relativa a la hoja**, que no depende de θ; (2) **Proposición 23**: con reglas
  factorizadas `(W_q,W_k)` la valencia es de grado 2 y en todo estacionario
  `f''(1) = −4 Var_w(α)/T²` sobre el rayo de escala, luego **ningún estacionario no
  trivial es Nash miope**, en ningún estado; (3) aprender el invariante de gauge
  `A = W_qᵀW_k` (grado 1) quita la silla y el gauge, y con él el Teorema 1(i) tiene una
  instancia **medida** sobre `F` con EMA vivas y atención blanda. `ScaleRayNoMyopicNash.v`
  (27 `Qed`), `analysis/scale_ray_no_nash_probe.py`, `tests/test_scale_ray_no_nash_probe.py`,
  `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.
- **El juego lento de reglas está congelado sobre el mapa acoplado `F`, y se sabe
  por qué** (2026-09-24/25). En todo punto fijo de `F` con `W_v` inyectiva el campo
  lento miope se anula —el *teacher* iguala al jugador, el término de
  auto-destilación se cancela para **todo** `λ'`, y la condición colapsa a `b=0`,
  que con `b = W_v⟨e⟩_w` mata a la vez los dos gradientes lentos—, luego `J=0` y el
  cruce de Hopf del Apéndice K.1 **no tiene instancia** ahí.
  `SlowRuleGameFrozenAtFastEquilibrium.v` (17 `Qed`).
  **La causa es el orden del momento** (`MomentOrderDecidesTheSlowField.v`, 8 `Qed`):
  muere exactamente el acoplamiento **lineal homogéneo** en `e` —clasificación
  completa por argumento de anulador—, y la parametrización de la atención acopla
  sólo a ese primer momento. Corolario del reparto: la **estabilidad** rápida la
  decide el **segundo** momento, así que las dos escalas leen momentos distintos de
  la misma distribución.
- **La cláusula de existencia de la estabilidad rápida, sobre `F` y en general**
  (`FastEquilibriumNeedsOriginInHull.v`, 16 `Qed`): un equilibrio rápido exhibe el
  origen en el casco convexo de las regiones, y una dirección separadora **certifica
  que no hay equilibrio** — un tercer modo de fallo, por **ausencia**. Además, el
  conjunto de equilibrios **no depende del canal de valor**, lo que reparte de nuevo
  las tres cláusulas: existencia y unicidad no dependen de `V`, sólo la estabilidad.
- **La librería de Fourier-Walsh finito, y con ella la Proposición 21 en general `n`**
  (`FourierWalshGeneralN.v`, 21 `Qed`): (i) la identidad del operador de ruido para
  todo `n`, `U` y vector de signos; (ii) las reglas lineales sobreviven sin umbral de
  temperatura; (iii) en forma **cuantitativa**, más fuerte que el «existe `T`
  suficientemente grande» del enunciado. **El Corolario 6 NO pasa a ⊢** —una primera versión de
  esta entrada lo afirmaba y era falso—: su demostración aplica 21(iii) directamente a $g$, y el
  paso combinatorio de (iii) sigue ∅, así que el corolario queda ◐ con la instancia Regla 30
  ⊢. Lo que se cerró es su insumo, 21(i)/(ii) en general $n$.
- **La Observación 16, cerrada** (`CharacterCovarianceUnderAttention.v`,
  `DiscreteDerivativeFromCovariance.v`, `Observacion16ClosedForm.v`): la covarianza
  de dos caracteres bajo la medida de atención, la instancia del *singleton* con sus
  dos mitades, y el ensamblaje por linealidad. **La derivada discreta no se postula:
  sale de una cancelación exacta.** La fila pasa de ∅ a ⊢.
- **Proposición 22** (la temperatura crítica de una identidad compartida): promovida
  de celda de tabla a resultado numerado, con ancla estable y las cuatro partes ⊢.
- `STYLE_GUIDE.md` **§IX-bis** (contra la auto-demolición): conservar toda oración
  que nombre lo que NO está probado; borrar toda oración que CALIFIQUE lo que sí.

### Corregido
- **Nueve tablas se renderizaban rotas**: dieciocho filas llevaban `|` sin escapar
  dentro de matemática (`$|\lambda|=1$` parsea como tres celdas), incluidas siete del
  ledger §6.4 y cinco de las tablas de falsabilidad de §5. Reescrito a
  `\vert`/`\Vert`; 28/28 tablas consistentes.
- **Un número del cuerpo falsado por su propia tabla**: el «desvío de tasa 2–11 %» de
  §4.6/Apéndice J excluía en silencio la fila de margen espectral más chico, que da
  **55 %**. Ahora se declara, con su mecanismo.
- **Cero referencias de conectoma** en la bibliografía pese a citar sus datos:
  añadidas con DOI (Winding 2023; Berg 2026 / MaleCNS v1.0; Cook 2019).
  Bibliografía 154→158 (la tercera tanda añade Wolfram 1983, *Statistical mechanics of
  cellular automata*, doi:10.1103/RevModPhys.55.601, verificado contra Crossref: la cita
  «(Wolfram, 1983)» del cuerpo no resolvía contra ninguna entrada). Y los guiones de conectoma, ausentes del Material
  suplementario, ahora listados —con el alcance honesto: el conectoma entra sólo
  como matriz de repertorio, no se predice ninguna observable del animal.
- **Tres cifras sin fuente regenerable** (margen de conservadurismo sobre las 256
  reglas elementales) borradas: ningún guión las produce y contradecían el cartel
  «todo número es regenerable» de su propia subsección.
- Dos concesiones del paper que su **propio ledger refuta** —el resumen llamando
  «aproximación estocástica importada» a un puente que K.12 declara autocontenido, y
  K.14 diciendo que un resultado suyo ⊢ «exige el teorema de Taylor»—, el signo
  invertido de la última oración de §7, y la obstrucción de gauge que no aparecía en
  ninguna de las ~2.000 líneas del Apéndice K. Detalle en
  `reviews/revision-multifrente-2026-09-24-25.md`.

- **Aislamiento COOP/COEP solo en `/coq/`** (`analysis/server_handler.py`):
  esa ruta se sirve como origen aislado (`Cross-Origin-Opener-Policy:
  same-origin` + `Cross-Origin-Embedder-Policy: require-corp`) para que el
  worker WASM de jsCoq tenga `SharedArrayBuffer` — antes registraba "interrupts
  disabled" en consola. Acotado a `/coq/` a propósito: el resto de páginas carga
  Google Fonts cross-origin y `require-corp` las bloquearía. Guardas
  `test_coq_served_with_sharedarraybuffer_isolation` /
  `test_non_coq_pages_are_not_isolation_capped` (esta última no vacua: si el
  header se filtrara fuera de `/coq/`, la fuente externa se rompe sin error).
- **Canary de despliegue** (`.github/workflows/ci.yml`): tras
  `deploy-production`, el job `canary` sondea la URL pública y exige 404
  temático + 5 activos core en 200 (paper.html, paper.pdf, coq/index.html,
  site.webmanifest, build.json). Se saltea con nota mientras el sitio nunca se
  haya publicado — un "canary OK" contra un host 404 sería la guarda vacua que
  este repo penaliza en otros lados.
- **Guarda de higiene de build** (`tests/test_build_hygiene.py`): tres
  contratos entre lo trackeado y git. (1) El sha que `build.json` declara debe
  resolverse a un commit real y alcanzable desde HEAD — un sha inventado,
  truncado o huérfano sería una mentira que un lector copia en un issue (la
  igualdad exacta con HEAD NO se exige: tras un merge de PR el sha embebido es
  el head pre-merge, un ancestro válido). (2) `git ls-files` e `.gitignore` no
  pueden discrepar: un trackeado que el ignore matchea es un "stop tracking
  regenerables" a medio hacer — `git clean -fxd` lo borraría. (3) Cada
  regenerable trackeado (`build.json`, `site.webmanifest`) nombra su builder en
  `analysis/`. Nació del incidente 2026-09-16: `build.json` commitado decía
  `a12ecf5` con HEAD en `a5437c1`.
- **actionlint en CI**: el job `lint-and-test` valida la estructura YAML de los
  workflows (indentación, claves desconocidas, typos de expresión) en cada push
  — un bloque `if:`/`run:` anidado como el del canary no debe esperar a que un
  deploy falle para destaparse.
- **404 con tema propio**: `artifacts/web/404.html` generado por
  `analysis/build_404.py` (misma tematización/nav que el resto del sitio).
  `serve_web.sh` ahora sirve a través de `analysis/server_handler.py`, que
  responde esa página (con estado 404 real y enlaces de salida) a cualquier
  ruta inexistente — antes era el texto plano de `http.server`.
- **`CHANGELOG.md`, `CONTRIBUTING.md`, `LICENSE` (CC BY 4.0)** y plantilla de
  issue de bug (`.github/ISSUE_TEMPLATE/bug.yml`).
- CLIs: `--help` y `--version` en `build_all.sh`; `--version` en
  `publish_web.py`.
- Guarda `tests/test_web_error_page.py`: el servidor local responde el 404
  temático (estado **y** cuerpo) a rutas inexistentes, y nunca vuelve al texto
  plano de `http.server`; verifica también los enlaces de la portada.
- **`build.json`** (`analysis/build_buildinfo.py`): sha git + fecha de build en
  `artifacts/web/build.json`. La portada lo muestra en el pie ("revisión …";
  guard `test_portada_revision_matches_build_json`), `serve_web.sh version` lo
  imprime, y queda servido como archivo estático.
- **`site.webmanifest`** (`analysis/build_manifest.py`): metadatos de app
  instalable, linkeado desde el layout (`template_base`) y cacheado por el SW
  (`test_manifest_is_linked_and_installed`). De paso, `og:site_name` en las
  metas de todas las páginas.
- **`CITATION.cff`** y sección "Cómo citar" (con BiBTeX) en el README — GitHub
  muestra la cita en la esquina del repo.
- `serve_web.sh` gana subcomandos `version`/`help` (la revisión sale del
  `build.json`).

### Cambiado
- README: bloque **"Ver el sitio en 1 minuto"** (`--html-only --skip-coq-web` +
  `serve_web.sh start`), y árbol/contexto actualizados.
- `analysis/README.md` refrescado: tabla fase→builders del orquestador, entradas
  nuevas (`server_handler`, `build_sw/build_buildinfo/build_manifest/build_404`,
  `build_orchestrator`), fila `template_base` corregida (ya no es "(deferred)"), y
  el consejo de servidor pasa a `serve_web.sh` (el 404 temático ahora existe).
- Conteos de assets del changelog ajustados (SW: 24 → **26** assets).
- Conteo canónico de teorías en la documentación (177 en `coq/theories/` + 37
  en `coq/theories_native/`; el showroom web expone 25). README actualizado con
  tabla de requisitos e instalación (`uv`, `pandoc`, `typst`, `node`, Chromium).
- Hero de la portada: link de descarga de `paper.pdf` (lo que el README ya
  prometía).

### Corregido
- Favicon 404 en las páginas Coq del navegador (el template del generador
  había dejado de emitir el link; ahora apunta a `../favicon.svg`).
- `build_all.sh` fallaba con `uv: command not found` (rotura real de CI) sin
  mensaje de prerequisito; `coq/check.sh` fallaba cripticamente si faltaba
  jsCoq. Ambos ahora hacen preflight con mensaje claro y código de salida.

## 2026-09-15

### Corregido (CI, guardas)
- Entrega web: `deploy-production` usa `publish_web.py --skip-build` sobre el
  artefacto ya construido (el job no instalaba `uv` y re-correr `build_all.sh`
  redaba el job).
- Guardas Coq en Rocq 9.1.1 + mathcomp: imagen `rocq-prover`, opam por env-var
  (`OPAMROOT`/`OPAMSWITCH`), shim `coqc → rocq compile`, `coq/site.css`
  bootstrapeado antes de la guarda de espejo.
- `build_sw.py` corre último en el orquestador (su hash de contenido debe
  cubrir todos los assets cacheados antes de regenerar).

## 2026-09-12

### Paper (+ Coq mecánico)
- **la estabilidad rápida local es teorema**: la norma correcta, Banach sobre la bola, una
  hipótesis monótono-cocoerciva, `β` acotada, EMA.
- Infraestructura/Russia: repertorio simétrico compartido rompe la simetría;
  `T_c = σ_min(C)`; la estabilidad rápida global falsa / local teorema; Teorema 1 bajo la estabilidad rápida local;
  K.8/K.10 (EMA con bloques simétricos, Jury vía Rayleigh).
- "Las dos libertades se encuentran en el juego": `γ_max (1 − |λ|_lenta) = η`;
  Jacobiano por diferencias finitas; §5 1(b) al día.
- Instrumento v3 (cultura transversal decae): punto fijo aislado, monotono,
  13/13 lecturas de Ap. J; la Reina Roja rotacional cuesta libertad-de-meta.
- Retardo y eje de signo: el retardo nunca desestabiliza el mismo signo en
  ninguna dimensión, con margen.
- TFC vectorial mecanizado (`segment_average` desde la regla de la cadena).
- Plan de división en dos papers, diferido con detalle.

## 2026-09-10

### Paper + Coq
- §1.1 deja de ser la cuarta copia del estado de la estabilidad rápida.
- la estabilidad rápida sobre el mapa acoplado y la acotación casi segura lenta refutada, con su precio.
- Retracción disciplinada: una corrección que llega a un solo documento no es
  una retracción (ver `reviews/`).

### Diseño web
- FINDING-005/006: fuente `font-body` en botón close-welcome de la portada;
  `.solo-tabs` con wrap (overflow a 375px).

## 2026-08-21

Auditoría de coherencia del repo: liculpeza de caminos internos tras la
renumeración del paper, 15 entradas bibliográficas nuevas, aplicación de la
Proposición 10(i-bis), arreglos de verdad documental, 12 tests reparados
(nav/theme/BDD) y un bug vivo en levenshtein-lab.

## 2026-07

Plataforma web completa sobre el borrador del paper: paper interactivo
(búsqueda, modo oscuro), portada única con nav rail transversal, seis primeros
laboratorios (campo, S/C, persecución, continuación, juego lento, AC), mapa
conceptual y tabla periódica, Coq en el navegador (jsCoq/WASM), y la primera
mecanización de resultados del paper.