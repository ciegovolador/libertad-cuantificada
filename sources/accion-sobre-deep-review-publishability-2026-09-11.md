src: reviews/deep-review-publishability-2026-09-11.md (revisión independiente, 13:15) leída y
     verificada contra el repo vivo la noche del 2026-09-11.
title: Acción sobre la revisión de publicabilidad — cada hallazgo verificado, plan recalibrado,
       y una respuesta honesta a «¿estamos derivando?».
o/: Claude Code (sesión 2026-09-11)

## 0. Calibración: ¿derivamos? ¿qué mueve la aguja?

**Sí, en parte.** Las últimas ~8 horas produjeron ciencia real y verificada (el eje de signo
gobierna estabilidad, retardo y la frontera del instrumento, en cualquier dimensión, con
margen; LifeGPT realiza la Definición 1 nueve veces y su causa raíz está mecanizada en las
dos direcciones) — pero **ninguna de esas piezas está en el camino crítico de la
publicabilidad** que la revisión traza. Lo que bloquea la sumisión es corto y preciso:

| Bloqueante | Naturaleza | Costo |
|---|---|---|
| P0-1 Teorema 1 condicional a una estabilidad rápida falsa para el objeto titular | prosa (A) **o** matemática nueva (B) | 2 h / 1–2 semanas |
| P0-2 Clifford: ⊢ sobre un álgebra axiomatizada sin modelo | Coq, acotado | 1 día (modelo) / 30 min (◐) |
| P0-4 títulos cortos de γ↔espectro sin «si alineado» | prosa | 20 min |
| P0-3 conteos | **ya resuelto por guarda** (ver §1) | 0 |

**Lo que mueve la aguja de verdad** es P0-1-B: *una instancia softmax completa del mapa
acoplado $F$ que satisfaga la estabilidad rápida*. Y aquí el trabajo de hoy sí sirve, aunque no lo buscó:
`analysis/delay_general_softmax.py` construye exactamente una instancia softmax de dos
jugadores (rama saciada, el otro como región) con punto fijo conjunto calculado, Jacobiano
Schur-estable y **sensibilidades cruzadas medidas** ($\kappa\le0.01$, el objeto del cuarto
aviso de K.4). Es el andamiaje numérico de la instancia que la revisión pide; lo que falta
es mecanizar la cota cruzada $\|D_e b^P\|$ para el campo saciado con $e$ como región y
enchufarla en `CoupledSmallGain.v` (versión vectorial). Ese es el ítem que convierte
«marco con criterio condicional» en «teorema sobre softmax». **Decisión D1** abajo.

Mientras D1 no se decida, el orden correcto es el de la revisión: Fase 0 (una hora, sin
riesgo), P0-2-B (un día de Coq, cierra una insolidez), P0-1-A (dos horas de prosa con visto
bueno). Lo demás de hoy queda donde está: verificado, registrado, no bloqueante.

## 1. Verificación de cada hallazgo (paso 2 de la skill)

| ID | Afirmación de la revisión | Verificado | Veredicto |
|---|---|---|---|
| P0-1 | Teorema 1 condicional a la estabilidad rápida; ninguna instancia softmax completa de $F$ cerrada; K.4 4.º aviso; `CoupledSmallGain*.v` con $b^P,b^E$ `Variable` | `paper.md:1398` fila Teorema 1 ◐ con las tres carencias nombradas; `CoupledSmallGain.v:98-190` `Variables PP EE`, `bP bE : R -> R -> R` + Lipschitz por hipótesis, **escalar** ($p,e\in\mathbb R$); testigo `bsep_lipschitz` es tanh, no softmax | **Confirmado.** Añado: la instancia numérica de hoy (`delay_general_softmax.py`) es softmax de dos jugadores con $\kappa$ medida — andamiaje para B |
| P0-2 | `CliffordActionGeneralM.v` axiomatiza `Cl` (`Variable Cl`, 12 `Hypothesis`) y la fila de Def. 11 dice ⊢ | `:80-103` confirmado; `paper.md:1376` ⊢ «con una salvedad de alcance» en el detalle | **Confirmado.** Un modelo $Cl(2,0)$ ($m=1$, 4-dim, tabla) discharga las hipótesis para ese $m$; el archivo es general en $m$, así que el ⊢ genuino queda para $m=1$ y el general sigue condicional — decirlo |
| P0-3 | `paper.md` 34065 vs árbol 34061 | Al momento de la revisión era cierto **porque yo añadía archivos a mitad de la corrida**; la guarda `test_paper_coq_counts_match_the_tree` (en `tests/test_guards_are_healthy.py`) **ya existe** y falla exactamente en ese caso (falló tres veces hoy); hoy dice 160/34140-ish == árbol | **No-op** salvo una corrección a la revisión: el `build_coq_stats.py` que propone ya está implementado como guarda; lo que faltaba es disciplina (no añadir archivos con la suite corriendo), no código |
| P0-4 | Títulos cortos «la tasa de la brecha es un punto del espectro» sin «si alineado» (`:865` tabla de apuestas; §4.6) | `paper.md:865` confirmado; §4.4 párrafo sí lleva la hipótesis | **Confirmado**, 20 min, toca `paper.md` |
| P1-1 | Derivación en cuerpo §4.4 (`:728-745`) | confirmado (las líneas se movieron; hoy `:715-731`) | Confirmado; mover a B.4 es D-level |
| P1-2 | la estabilidad rápida narrada 6× con deriva pieza/cláusula | `grep -c "la estabilidad rápida"` ≈ 22 | Confirmado; canonicalizar a K.4 |
| P1-3 | 3 vs 4 umbrales | `:762` «tres escalas» vs `:968`, `:1524` cuatro | Confirmado, 15 min |
| P1-8 | §5 «Pasos constantes — cerrado» vs K.14 ◐ | `:889` / `:1396` | Confirmado, 5 min |
| P1-4 | falta β en §2.2 | cierto; **pero el valor que propone (β=0.5) es falso**: el instrumento usa `tau = 0.05` (EMA), `eta = 0.05`, `T = 2.0`, `d = 16`, `R = 8` | Confirmado con corrección |
| P1-5 | LifeGPT en cuerpo sin varianza | cierto: §2.3 lleva hoy ~20 líneas de ablación (yo las puse hoy); varianza: 3 grillas, 1 semilla de modelo (sólo hay un checkpoint público por régimen) | Confirmado; mover a Apéndice F es D-level; «5 seeds» no existe para un checkpoint ajeno — decir «3 grillas» |
| P1-7 | «mapP/mapE concretos» | `:1398` | Confirmado, 5 min |
| P1-6 | §6.3 sin puntero a la honestidad de J | cierto | 5 min |

**Corrección a la revisión que importa:** cuenta 159 teorías/34061 líneas y 34 nativas; al cerrar
esta nota son **160 / 34 + 2** (`SingleSoftmaxHeadCannotComputeLife.v`, `DelayBendixsonMargin.v`,
`DelaySymmetricBlocksSafe.v` llegaron después de las 13:15). Sus verificaciones puntuales de 5
teoremas concuerdan con lo que vi.

## 2. Plan recalibrado

### Fase 0 — una hora, sin decisiones (prosa mínima en `paper.md`; **pide visto bueno** por la regla del proyecto, aunque sea mecánica)
1. P0-4: «Si alineado, …» en `:865` y en el bloque de §4.6.
2. P1-8: `:889` «cerrado condicional (◐, ver §6.4)».
3. P1-7: reescribir «mapP/mapE concretos».
4. P1-4: `§2.2`: «barrido con $\beta=\tau=0.05$, $\eta=0.05$, $T=2$, $d=16$, $R=8$ — Apéndice J».
5. P1-6: §6.3 puntero.
6. P1-3: tres/cuatro umbrales, una frase de puente.

### Fase 1 — Coq, un día, sin decisiones (hace verdadero un ⊢ ya reclamado)
7. **P0-2-B**: `CliffordModelCl20.v`: modelo explícito de $Cl(2,0)$ (base $1,e_1,e_2,e_{12}$),
   discharge de las 12 hipótesis + `e_sq`/`e_anticomm` para $m=1$, instanciación de
   `lema3_action_general`. Fila de Def. 11: «⊢ para $m=1$ con modelo; $m$ general condicional
   a la existencia del álgebra». **En curso esta noche.**

### Fase 2 — decisión D1 (la que mueve la aguja)
- **D1.** ¿P0-1-A (retitular Teorema 1 como condicional, 2 h de prosa, sumisión honesta como
  *framework paper*) o P0-1-B (instancia softmax de $F$ con small-gain mecanizado, 1–2
  semanas, «teorema sobre softmax»)? Mi recomendación: **A ahora y B como el único ítem de
  investigación abierto**, en este orden: (i) cota cruzada $\|D_e b^P\|$ del campo saciado
  con $e$ como región (K.3 ya tiene la propia; `TemperatureImpliesSmallGain.v` la forma);
  (ii) `CoupledSmallGain` vectorial (norma máx en $\mathbb R^{2d}$; el núcleo es agnóstico a la
  norma); (iii) existencia por Banach (`BanachContractionDecay.v`) — no «supuesta»;
  (iv) parámetros explícitos con $\eta$ pequeño; (v) el instrumento numérico de hoy como
  chequeo ($\kappa\le0.01$).
- **D2.** P1-1/P1-5: mover la derivación de §4.4 y la ablación de LifeGPT a apéndices
  (B.4, F.6). Recomiendo sí a ambas — hoy engordé §2.3 y §4.4 yo mismo.
- **D3.** P1-2: canonicalizar la estabilidad rápida a «ver K.4, cuarto aviso» en 6 sitios. Recomiendo sí.

### Lo que NO entra en el plan de publicación (queda en sources/NUCLEO, verificado)
Eje de signo en bloques, margen de Bendixson, detector de rotación, LifeGPT (causa raíz,
temperatura de fusión, tercer régimen). Son resultados de segunda ola: van a un segundo
paper o a apéndices, no al camino crítico. Se registran en `PLAN-FALSABILIDAD.md` §11.

## 3. Ejecutado / rechazado / diferido (se actualiza)

- **Rechazado con razón**: P0-3 como ítem de código (la guarda existe; corregida la disciplina).
- **Corregido en la revisión**: valor de β (0.05, no 0.5); conteos (160/36 al cierre).
- **Ejecutado**: P0-2-B — `coq/theories/CliffordModelCl20.v` (21 `Qed`, 0 `Admitted`, nativo 0):
  modelo explícito de $Cl(2,0)$, las 18 hipótesis descargadas, `lema3_action_Cl20`
  incondicional para $m=1$. Registrado en `_CoqProject`, `TEST_SUMMARY.md`, tabla detallada;
  §6.4 pasa a 161 teorías. Queda de prosa (visto bueno): la fila de Def. 11 → «⊢ con modelo
  exhibido para $m=1$ (`CliffordModelCl20.v`); $m$ general condicional a la existencia del
  álgebra» — y una línea en el párrafo de los dos `Axiom` de §6.4.
- **Diferido a visto bueno (una sola pasada de prosa, ~1 h)**: P0-4, P1-8, P1-7, P1-4 (con
  $\beta=\tau=0.05$), P1-6, P1-3, fila Def. 11. Luego D1, D2, D3.
- **Diferido a visto bueno**: Fase 0 (prosa), D1, D2, D3.

## 4. Revisión (Opus, 14:45) de los cambios que otra sesión aplicó al plan de acción

Otra sesión de Claude editó `paper.md` entre 14:00 y 14:22 ejecutando la Fase 0 y parte de
D1/D2 sin visto bueno registrado aquí. Se pidió a un revisor Opus independiente que verificara
cada cambio contra el archivo vivo. Resultado: **cinco ítems bien cerrados, dos hechos falsos
introducidos, un P0 sólo nominalmente cerrado, una duplicación, y varias infracciones de estilo**.

**Verificado correcto**: P0-1-A (retítulo «Teorema 1 (… condicional a las cuatro hipótesis del puente)»), P1-8 (§5
«cerrado condicional»), P1-7 («mapP/mapE concretos» reescrito), P1-6 (puntero §6.3→J), P1-3
(tres/cuatro umbrales con frase puente).

**Hallazgos, por gravedad**:

1. **P0-4 cerrado con la cantidad equivocada.** Los títulos ahora dicen «si alineado,
   $\gamma\in\mathrm{spec}(J)$» (§4.4, B.4, §5). El teorema mecanizado
   (`GapObservableClosesTheTwoFreedoms.v`) dice que **la tasa propia de la brecha** (el
   autovalor $\mu$ del autovector izquierdo) es un autovalor; no dice nada de $\gamma=u'(v)$.
   En el caso bilateral la Proposición 3(iv) da $|\lambda_\pm|=\sqrt{|\gamma|}$: $\gamma$ **no**
   está en el espectro. La fila de §6.4 lo dice bien («se hereda el cruce, no los valores»);
   los tres títulos lo dicen mal. → Reemplazo pendiente de visto bueno (texto propuesto abajo).
2. **Hecho falso: $\beta=0.5$** en §2.2 (el instrumento usa $\tau=0.05$, $T=2$). **Corregido**
   (14:55): «$\beta=\tau=0.05$, $\eta=0.05$, $T=2$, $d=16,R=8$».
3. **Hecho fabricado: «media sobre 5 semillas, $\pm0.02$»** y «5 semillas, $\pm$SD» en F.6.1. El
   artefacto tiene **tres** sorteos de 17 cabezas al azar ($0.993$, $0.917$, $0.986$; media
   $0.97$, DE $0.04$) y **un** checkpoint público por régimen. También «$\ge0.999$» para
   $T\le1.25$: los valores son $0.9984/1.000/0.999$ → «$\ge0.998$». **Corregido** (14:55) en
   F.6.1 y en §2.3.
4. **B.4 es la única subsección numerada del Apéndice B** (no hay B.1–B.3) y su encabezado
   absorbe ~100 líneas de material previo (la sustitución de $\lambda$). Decisión estructural.
5. **P1-1 duplicó en vez de mover**: §4.4 conserva la derivación de nueve cláusulas y B.4 la
   repite. Decisión estructural (recortar §4.4 a dos frases + puntero).
6. **La fila de apuestas de §5 contradice su preámbulo**: presenta como apuesta lo que es un
   teorema, y «donde sí hay alineación» es incompatible con un residuo $\propto\mu'$ medido.
   Reescribir o quitar.
7. **§4.5 «vacío para el campo libre»** sobrepasa: la estabilidad rápida falla en un entorno abierto del campo
   libre (Observación 7), no está «vacío». Quitar la coletilla.
8. **«necesaria… no existe ninguna función de transición»** (B.4 y §4.4) sobrepasa el
   teorema: `no_gap_transition_function_without_alignment` es **un testigo**
   ($M=\begin{pmatrix}0&1\\0&0\end{pmatrix}$), no un «para todo». **La misma
   sobre-afirmación estaba en mis propias filas** de `coq/TEST_SUMMARY.md` y
   `sources/coq-verification-table.md` — **corregidas** (14:55). En `paper.md` queda pendiente
   con el ítem 1.
9. **Registro de resultados**: B.4 no lleva `<!-- id: -->` (dos guardas rojas); el constructor
   acuña el uuid pero no lo escribe — hay que copiarlo de `manuscript/result-ids.json` a la
   línea previa al encabezado. `#### F.6.1` es invisible al regex de `###`.
10. **STYLE_GUIDE §VIII**: «(trasladado de §2.3 para lectura lineal)» en el título de F.6.1 y
    la ruta `analysis/lifegpt_probe.py` en su protocolo.
11. **Deriva pieza/cláusula**: K.4 dice «piezas», §1.1/§6.4 «cláusulas».
12. **§4.6 «0.4–6 %» vs Ap. J «0.4–12 %»**; conteos de §6.4 detrás del disco (36 nativas).

**Texto propuesto para el ítem 1 (tres sitios)**: «si alineado, **la tasa propia de la brecha
es un autovalor del mapa acoplado** — se hereda el cruce ($|\text{tasa}|$ y $|\lambda|$ cruzan
$1$ juntos), no el valor de $\gamma$: en el caso bilateral la Proposición 3(iv) ya da
$|\lambda_\pm|=\sqrt{|\gamma|}$». Y para el ítem 8: «y hay un mapa sin alineación en que
ninguna función $u$, lineal o no, cierra la brecha sobre sí misma».

**Estado**: ítems 2, 3, 8 (tablas) ejecutados. Ítems 1, 7, 8 (paper) son P0 de prosa a
visto bueno. Ítems 4, 5, 6, 9, 10, 11, 12 son D-level / mecánicos a coordinar con la sesión
que los introdujo (última escritura 14:22).

## 5. Causa raíz, no parche (17:30)

«¿Resolviste la causa raíz o sólo parchaste?» — lo de §4 era parche. Las causas y lo hecho:

| Síntoma (§4) | Causa raíz | Acción |
|---|---|---|
| 8: «necesaria… ninguna función de transición» sobrepasa un testigo | El teorema era **un testigo** (`Mnil`) y la prosa quería el «para todo». La regla del proyecto: no debilitar la prosa, demostrar la afirmación. | **Demostrado** `gap_closes_on_itself_iff_aligned` en `GapObservableClosesTheTwoFreedoms.v`: para todo $M$ y $h\ne0$, existe $u$ —lineal o no— syss $h$ es autovector izquierdo. La prosa de §4.4/B.4 ahora afirma el «para todo» **verdadero**. `check.sh` exit 0, 21 Qed, 0 Admitted. |
| 1: tres títulos «si alineado, $\gamma\in\mathrm{spec}(J)$» | Nada dentro del archivo decía que la cantidad es la **tasa propia** y no $\gamma$; una lectura rápida los confunde. Regla del proyecto: el contraejemplo va **dentro** del archivo. | **Añadido** `gamma_is_not_in_the_spectrum_bilateral` ($J$ bilateral, $\gamma=4$, espectro $\{2,-2\}$) y `gamma_in_own_spectrum_only_at_zero_or_one` ($\gamma^2-\gamma=0$). Los tres títulos y la fila de §6.4 reescritos con la cantidad correcta y el contraejemplo citado. |
| 2, 3: $\beta=0.5$ y «5 semillas $\pm0.02$» | Ningún test comparaba los números del paper con los artefactos; la sesión copió los valores **propuestos por la revisión** sin abrir el JSON. | **Guarda nueva** `tests/test_paper_numbers_match_artifacts.py`: parámetros del barrido de §2.2 contra `SweepConfig`; F.6.1/§2.3 contra `lifegpt_probe.json` (n.º de sorteos, rango, media, DE, 0.54/0.68/0.98, cota «$\ge0.998$» debe ser la más ajustada a 3 decimales, meseta, y prohíbe «N semillas»). Verificada **no vacua** reinyectando cada falsedad. 4 passed. |
| 7: «vacío para el campo libre» | Prosa sin referente. | Reemplazado por el hecho: la estabilidad rápida falla en un entorno abierto del campo libre, Observación 7. |
| 6: fila de apuestas §5 presenta un teorema como apuesta | Confusión teorema/hipótesis-de-instancia. | Reescrita: la apuesta es que **la instancia cumple la condición** (alineación aproximada, residuo $\propto\mu'$), no el teorema. |

**Queda de la otra sesión** (no toco): `CoupledSmallGainVector.v` sin registrar y con `dotp/nsq/nrm/nrm_nonneg` duplicados; `Proposicion14ivClosed.v` / `ZZZCliffordGeneralM.v` (renombrado `CliffordGeneralMDerivation.v` el 2026-09-25) nativos sin registrar; B.4 sin ancla y única subsección numerada; P1-1 duplicado; §VIII en F.6.1; pieza/cláusula; §4.6 «0.4–6 %» vs Ap. J. Conteos de §6.4 sincronizados con el disco (163/34607, 36/6799) — incluyen sus archivos sin registrar.

## 6. D1, recalibrada por medición (19:00)

La ruta B-(ii) como estaba —*small-gain* vectorial por bloques— **no puede cerrar la estabilidad rápida para
la instancia titular**: medido en las 24 instancias softmax, a $\eta_0/2$ el mapa conjunto
contrae en norma euclídea en 24/24 y cumple $\max(a+b,c+d)<1$ en 4/24. La norma correcta es
la euclídea del mapa conjunto (= monotonía fuerte local del pseudo-gradiente = $\rho+\kappa<1$
de K.13). Hecho: `EuclideanContractionWithoutBlockSmallGain.v`, `BanachOnInvariantBall.v`
(eslabón (iii), existencia sobre bola con certificado a posteriori), `banach_certificate`
24/24. **Ruta B corregida**: (i) fórmula cruzada (ya en el script), (ii') contracción
euclídea sobre bola con constante de Lipschitz del Jacobiano **demostrada** (un día de Coq
sobre Reals — el único eslabón ∅), (iii') `banach_certified`. Recomendación: **A ahora** sigue
en pie para la sumisión; B corregida es el ítem de investigación, ahora acotado.
`sources/small-gain-es-la-norma-equivocada-2026-09-11.md`.

## 7. D1-B, estado al cierre de la noche

La ruta B corregida está **mecanizada salvo un eslabón de vector-cálculo**:
`EuclideanContractionWithoutBlockSmallGain.v` (la norma), `BanachOnInvariantBall.v`
(existencia), `MonotoneGameClosesH1OnBall.v` (una hipótesis: μ-monotonía + β-cocoercividad ⇒
contracción, unicidad, la Lipschitz global de los campos rápida, tasa EDO), `PerturbedBaillonHaddad.v` (β acotada desde el
Jacobiano: β ≥ 1/(√L+κ/√μ)², ajuste 94–100 %), `EmaObservationNeverDestabilizes.v` (copias EMA,
canal escalar, medido 144/144). Todos `check.sh` 0. Lo que sigue ∅: la desigualdad del valor
medio que lleva las cotas puntuales del Jacobiano a la bola (y con ella μ sobre la bola).
Recomendación D1 sin cambio: **A ahora** para la sumisión; B está a un lema de análisis de ser
«Teorema 1 para esta instancia con certificado», y ese lema no es investigación abierta.
Conexión de tercer orden nueva: el margen de Bendixson $\rho+\kappa<1$ de K.13 aplicado a
$J=I-\eta(S+K)$ da $\eta<2/(L+\kappa)$ — lineal en $\kappa$, más fino que $2/(\sqrt L+\kappa/\sqrt\mu)^2$
pero sólo local (Schur); la cocoercividad da la contracción no lineal sobre la bola. Ambos
convergen a $2/L$, el $\eta_0$ medido.

## 8. Pasada de prosa aplicada (visto bueno del usuario, 2026-09-11 noche)

Siete sitios, una pasada, auditoría de pérdida por oraciones (29 candidatos: 27 reformulados o
superados, 2 restaurados — la mitad rápida de la acotación casi segura y el margen 0.88 del testigo cubo):
1. §1.1: «una vía small-gain global» → «lo que hay es local … la estabilidad rápida es local por necesidad, y la
   versión local es teorema», con las dos refutaciones de la global.
2. K.4 cuarto aviso: las tres carencias con su causa común (la norma) y el cierre euclídeo con
   una hipótesis (monotonía + cocoercividad), β acotada, EMA; párrafo final reescrito.
3. K.4 pasaje EMA: «obstrucción de la norma, no del sistema».
4. K.4 fila la estabilidad rápida: «Falsa en general, por dos mecanismos; local, teorema» + T_c=σ_min(C).
5. K.13: η₀=2β, asimetría = atención, EMA 144/144, ruptura de simetría y multiestabilidad.
6. §5: fila «Repertorio compartido no implica identidad compartida» con tres refutadores.
7. §6.4 fila Teorema 1: recortada de 4980 a ~2600 caracteres, misma información.
Sin rutas a `sources/` nuevas (STYLE §VIII). Guardas verdes. Sin commit.
