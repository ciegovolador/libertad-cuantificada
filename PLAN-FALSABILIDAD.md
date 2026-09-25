# Plan de acción — falsabilidad y conexión de la teoría

**Origen.** Sesión 2026-09-10/11. Pregunta que lo disparó: *«¿qué cosas del paper son
falseables? ¿qué puedo escribir como demostración de que esto funciona o no? si no es
falseable no es ciencia»*. Lo que siguió fueron cuatro revisiones —dos agentes
independientes lanzados en esta sesión, una revisión de falsabilidad escrita por otra
sesión, y el barrido de contradicciones de la mañana— más dos teorías nuevas de Coq.

**Estado de las guardas al escribir esto:** `test_guards_are_healthy`,
`test_coq_table_drift`, `test_stdlib_name_collisions` en verde. Corrida autoritativa
pendiente (la última completa fue 667 passed / 1 skipped / exit 0, anterior a las dos
teorías nuevas).

**Actualización de cierre (2026-09-11):** P0.1 + P0.2 A/B/C **aplicados** a `paper.md`
y a la tabla, y verificados contra los objetos de Coq reales (definitud $k=1$ Y $k=2$
presentes, contrato de la guarda `test_every_theory_cited_in_the_paper_has_a_detailed_row`
intacto — ninguna teoría nueva nombrada aún en el paper). Guardas rápidas: **41 passed**;
suite de drift de tabla: **5 passed**. El silencio del bundle jsCoq (micromega) de la
mañana **se resolvió como caché incompleta**, no matemática: `/tmp/jscoq` repoblado,
`LinearAttention.v`, `PsdRepeller.v`, `RankOnePrimitives.v` pasan el path WASM; sigue
pendiente una guarda estructural de higiene WASM (no hay una que falle cuando la caché
se vacía). Barrido de casos similares del audit: los 4 sitios de `normalize` en
`lewin_former.py` (171/190/253/319) son la familia de la ceguera (253 = el mecanismo de
P0.1); los kernels de `ca_bridge_*.py` normalizan claves de cubo a vectores unitarios
por **diseño** (vértices de la Prop. 1/F.6), no ceguera; el bug de normalización que
`PsdRepeller.v` dejó abierto ya se corrigió en `TiedLineMultiRegionInstance.v` — familia
resuelta.

---

## 0. El diagnóstico en una línea

El paper tiene un hueco de **medición**, no de demostración. Sus 153 teorías siguen todas
en pie; lo que no existe es la cadena que conecta cualquiera de ellas con un sistema que
no hayamos construido nosotros:

```
sistema real → instancia de Definición 1 → mapa acoplado → espectro → γ, |λ|
```

| Flecha | Estado | Evidencia |
|---|---|---|
| real → Definición 1 | **rota** | `LayerNormBound.v` registra que el intento (LayerNorm + norma espectral + $T$ grande ⇒ la estabilidad rápida,la Lipschitz global de los campos,la acotación casi segura) no sobrevivió chequeo adversarial |
| Definición 1 → mapa acoplado | existe, mal instanciado | §2.2 lo define; `lewin_former.py` es la única instancia y está ciega |
| mapa acoplado → espectro | LQ ⊢, *softmax* ∅ | `sources/coq-verification-table.md` |
| espectro → γ, \|λ\| | **parcialmente cerrada hoy** | §4.4 `:720` decía «declarada, no derivada»; `GapObservableClosesTheTwoFreedoms.v` la deriva bajo alineación |

---

## 1. P0 — bloqueantes de coherencia (el paper afirma algo falso)

Riesgo: **alto** — un referí que abra el código lo ve. Impacto: **alto**. Costo: bajo.

### P0.1 — Dos frases del paper son falsas, y ahora hay un teorema que lo dice

`manuscript/paper.md:2769` (Apéndice J) y `:753` (§4.6) afirman que el barrido es *«la
primera instancia softmax real… donde la cantidad se lee de un punto fijo genuino en vez de
asumirse»*.

Verificado falso leyendo `analysis/lewin_former.py`: `settled_transmission()` hace
`return lam, lam, adopted` con `lam = λ'·adopt`, y `adopt` es el punto fijo de una logística
escalar que sólo ve `id_p = normalize(b_p)` — una dirección. La magnitud del campo, donde
viven $W_q,W_k,W_v,T$, no entra. `tests/test_lewin_former.py:109` «verifica» la unificación
$\gamma=|\lambda|$ comparando un `float` consigo mismo.

Mecanizado en `coq/theories/DirectionOnlyCouplingIsBlind.v`
(`reported_gain_is_blind_to_the_field`): dos parametrizaciones cualesquiera del campo dan la
misma ganancia.

**Acción:** reescribir las dos frases; el punto fijo es genuino pero es el de la logística,
no el del campo de atención.

### P0.2 — Tres contradicciones paper↔Coq↔tabla (de `reviews/auditoria-falseabilidad-2026-09-10.md`, las tres verificadas)

| | Dónde | Qué pasa |
|---|---|---|
| A | `paper.md:4186` | dice que la definitud $V_k\ge0$ está probada «sólo para $k=1$»; `SatiatedDelayLyapunovK2.v:130,197` la prueba para $k=2$. El paper **sub**-declara. Lo único exclusivo de $k=1$ es la contracción de dos pasos. |
| B | `sources/coq-verification-table.md:152` | dice «no está integrado al paper»; `paper.md:4174` lo integra. |
| C | `paper.md:4190` | `(Verificación mecánica: §6.4.)` y §6.4 no tiene fila de retardo. |

**Nota sobre la guarda:** `test_detailed_table_never_claims_more_than_the_paper` (escrita
esta mañana) es **asimétrica a propósito** y no habría atrapado A ni B, que van en la
dirección contraria. La asimetría sigue siendo correcta —una tabla más conservadora es
legítima— pero no es suficiente. Sub-declarar tiene su costo: B hace creer que hay trabajo
pendiente que ya está hecho.

---

## 2. P1 — alto apalancamiento (convierten el proyecto en algo refutable)

### P1.1 — Reparar el instrumento, contra una especificación ya mecanizada

Riesgo de no hacerlo: **el paper no tiene ninguna medición sobre un sistema *softmax* que
no haya sido construido para producir el número.** Costo: un día.

La especificación ya existe y es un teorema: `mag_fixed_gain` en
`DirectionOnlyCouplingIsBlind.v` dice que con acoplamiento por magnitud la ganancia es
$g\lambda'u=g\lambda'-\mu'$ — y **depende del campo**, a diferencia de $\lambda'-\mu'$. Ése
es el veredicto *a priori* del instrumento reparado.

Referencia de cómo se hace bien, dentro del propio proyecto: `analysis/h1_exploration.py`
—`Field` lleva $W_q,W_k,W_v,E,T$, calcula `V = E @ Wv.T`, itera la recursión real—.

**CERRADO 2026-09-11.** `lewin_former.py` acopla ahora por **magnitud**: en `runtime_state`,
`d_adopt = λ'·‖b‖·adopt·sat − μ'·adopt`, y `settled_transmission` reporta `|λ| = γ =
‖b‖·λ'·adopt`. Punto fijo `u*=1−μ'/(gλ')` (antes `1−μ'/λ'`), exactamente `mag_fixed_gain`;
la lectura se verifica numéricamente: `|λ| ≈ g·λ'−μ'` (0.8574 vs predicho 0.8575 en
λ'=2, μ'=0.1, 0.0001 de error). El barrido de `run_sweep.py` se re-especificó: el cruce ya
no está en λ'=1.5 — es de `g·λ'−μ'=1` (λ'≈2.7 para g≈0.55) — y el λ'-sweep lo cruza de
verdad (1.0 socialización → 2.5 equilibrio → 3.0 leadership). Tests `test_lewin_former.py`:
13/13, con `test_reading_is_magnitude_weighted` (identidad del punto fijo) y
`test_reading_moves_with_field_magnitude` (dos parametrizaciones que difieren sólo en la
magnitud del canal de valor dan lecturas distintas — lo que `test_wv_invariance.py`
necesitaba y era imposible con acoplamiento por dirección). Ruff limpio.
**Propagado al paper (2026-09-11, tras «keep working, follow the process»):** §4.6
(bloque de estatus + párrafo), §4.4 (la frase «declarada, no derivada» pasa a «derivada
bajo alineación, y la alineación medida»), §1 (rango del barrido), Apéndice J entero
(fórmula $|\lambda|=g\lambda'u^*=g\lambda'-\mu'$, dos tablas regeneradas con columnas $g$,
residuo espectral y margen, párrafo «Qué la restringe», «Alcance honesto» reescrito), §6.4
(dos filas nuevas: la relación §4.4 y el instrumento) y la tabla detallada (dos filas, una
por `.v`). Barrido 2 re-especificado a $\lambda'=3.0$, $\mu'\in\{0.25,\dots,1.4\}$
($\mu'=0$ excluido: sin norma $P$ deriva y no asienta). El lab web
(`build_lewin_lab.py`) gana un deslizador $g$, lee los 13 puntos del JSON regenerado y
tiene un preset «instrumento ciego ($g\equiv1$)»; `ROADMAP.md` actualizado. Fuente:
`sources/gamma-cae-sobre-el-espectro-2026-09-11.md`.

### P1.2 — `test_delay_general_softmax.py`

De la revisión de la otra sesión, y es su mejor aporte: `paper.md:4174` afirma que *«el
retardo sólo enlentece, nunca desestabiliza»*, demostrado para la reducción LQ de **un solo
canal** y ∅ para *softmax* general. Barrer $k=1,2,3$ en el juego saciado de dos jugadores y
buscar Hopf o escape. Único ítem que testea una **transferencia** que el paper afirma, sobre
el objeto propio del proyecto, y que nadie miró nunca. Las dos salidas valen.

**CERRADO 2026-09-11 — y con sorpresa.** `analysis/delay_general_softmax.py` (veredicto a
priori: el umbral bajaría con $k$ — **falló**): en 24 instancias del juego *softmax* saciado
($d=2..6$, $k\le10$) el umbral es idéntico a $10^{-5}$ para todo $k$, nada cruza antes, el
retardo nunca acelera. La razón es estructural y es **el eje de signo de la Prop. 7/8**:
`coq/theories/DelaySignAxis.v` (41 `Qed`, 0 `Admitted`) prueba que el modo de volteo
$\lambda=-1$ no ve el retardo (cualquier signo), que con $b_1b_2>0$ y ganancias propias
cualesquiera ningún modo retardado cruza para ningún $k$, y exhibe el contraejemplo rotacional ($b_1b_2<0$) con raíz
exacta $\tfrac9{10}+\tfrac6{10}i$: **rotación + retardo = Hopf; potencial + retardo = sólo
lentitud** (0/11 884 vs 30 % en barrido aleatorio). Propagado a K.13, §6.4, Prop.
7(iii-bis), tabla detallada, `TEST_SUMMARY.md`, `_CoqProject`; 6 tests. Predicción falsable
nueva sobre retardo en sistemas externos. Fuente:
`sources/retardo-eje-de-signo-2026-09-11.md`.

### P1.3 — La escalera de ablación (arregla la flecha 1)

El proyecto atacó la flecha 1 extendiendo la teoría hasta cubrir un transformer real. Falló.
**La dirección contraria no se intentó**: construir un sistema entrenado que **sea** una
instancia de la Definición 1, y devolverle arquitectura de a una pieza.

| Peldaño | Qué se agrega |
|---|---|
| 0 | Definición 1 pura: una cabeza, sin LayerNorm, sin MLP, sin residual. Corpus: un AC. La flecha 1 es **identidad por construcción**. |
| 1 | + residual |
| 2 | + LayerNorm ← la obstrucción registrada |
| 3 | + MLP |
| 4 | + multi-cabeza |
| 5 | nanoGPT / GPT-2 / LifeGPT |

**El peldaño donde una predicción se rompe es un hallazgo, no un fracaso**: nombra qué
componente arquitectónico la teoría no cubre. Un fallo binario sobre GPT-2 no dice *dónde*.

---

## 3. P2 — las predicciones falsables, ordenadas por daño si fallan

Ninguna está corrida. Todas son de una tarde salvo la última.

| # | Afirmación | Qué la refuta | Toca |
|---|---|---|---|
| 1 | **Obs. 8** (`:4043`): $V$ dentro de la bola $r^*$ ⇒ $\rho(D_pF)>1$ | una cabeza preentrenada dentro de la bola con espectro en el disco | la primera de las cuatro refutaciones que §6.1 lista como contribución |
| 2 | **la acotación casi segura lenta** (`:3069`): $\|\theta\|$ diverge sin regularizar | $\|W_q\|$ se estanca entrenando con $-\ln Z$ puro | el resultado negativo más nuevo |
| 3 | **Weight decay** (`:1474`): pendiente **exactamente 1**, independiente de $J$ | pendiente ajustada $\ne1$, o dependiente de cuán adversarial es el juego | el único **número** que el paper compromete |
| 4 | **Piso del canal de valor** (`:3186`): $c_V=\|W_v\|$ independiente de $T$ | $\|D_Eb^P\|\to0$ cuando $T\to\infty$ bajo perturbación coherente | la obstrucción que vuelve inservible el antecedente de `TemperatureImpliesSmallGain.v` |
| 5 | **Corolario 2** (`:3772`): $\omega\sim(1-\rho^2)^{-1/2}$ | exponente fuera de $-0.50\pm0.05$ | la única predicción que el paper **ya llama** falsable (`:2466`) |

Las 1–4 encajan en **nanoGPT** (o *nanochat*, su sucesor; ambos ya en `sources/bibliografia.md:224`):
carga pesos de GPT-2, separa explícitamente los grupos con y sin *weight decay* en su AdamW.
Son todas de **un jugador**, que es su límite: un modelo de lenguaje no tiene mapa acoplado.

**Lo que NO hay que escribir:** `test_band_ceiling.py` y el colapso de banda con $\lambda'=1$,
propuestos por la revisión de la otra sesión. `grep -c "techo de acuerdo\|AgreementCeiling\|banda de acuerdo" manuscript/paper.md` → **0**.
Viven en `NUCLEO.md` y `sources/`, fuera del paper por decisión del usuario. Si fallan, el
paper no se entera.

---

## 4. Lo que ya se cerró en esta sesión

### `coq/theories/DirectionOnlyCouplingIsBlind.v` — el defecto del instrumento, como teorema

Si el entorno responde a $b/\|b\|$ y no a $\|b\|$, el punto fijo cumple
$\lambda'u=\lambda'-\mu'$ en forma multiplicada, sin división, **para todo campo**.

**Segundo orden:** la magnitud de $b$ es donde vive $W_v$, así que normalizar pone el piso
del canal de valor $c_V=\|W_v\|$ en **cero por construcción** — el instrumento vive justo
donde la obstrucción que K.4 identifica no existe. `ValueChannelNormDependence.v` ya tiene
mecanizado que $c_V=\|W_v\|$ se alcanza, así que la conexión cae sobre terreno probado.

**Tercer orden, y sólo se ve cruzando las dos revisiones:** la Observación 5 dice que $W_v$
es el parámetro que el flujo lento no puede mover; la otra revisión propone
`test_wv_invariance.py` para testear su *drift*. **Ese test es imposible en el instrumento
actual** — no se mide el *drift* de un parámetro que no afecta nada.

### `coq/theories/GapObservableClosesTheTwoFreedoms.v` — la flecha 4, parcialmente cerrada

§4.4 afirmaba que $\gamma=1$, $|\lambda|=1$ y $\Lambda=0$ son «una sola frontera vista a tres
escalas» y concedía que la relación general *«queda declarada, no derivada»*.

**La obstrucción es de OBSERVABLE, no de dinámica.** Si el funcional de brecha $h$ es
**autovector izquierdo** del mapa acoplado con autovalor $\mu$, la brecha tiene dinámica
propia $s_{t+1}=\mu s_t$ (`aligned_gap_is_autonomous`), y ese $\mu$ anula el polinomio
característico (`left_eigenvalue_is_a_characteristic_root`), o sea **es** un autovalor.
Juntos: la frontera queda **derivada**, con la hipótesis nombrada.

**Y el recíproco es inmediato** —instanciar en los dos vectores canónicos—, así que
`gap_autonomous_iff_left_eigen` vuelve la alineación **necesaria y suficiente**: es una
caracterización, no una hipótesis cómoda. De ahí el enunciado que realmente cierra el hueco:

> **`a_gap_rate_is_always_a_coupled_eigenvalue`.** Cada vez que la brecha tiene tasa propia
> —es decir, cada vez que $\gamma$ existe **como número**— esa tasa anula el polinomio
> característico del mapa acoplado.

No que $\gamma$ se *relacione* con el espectro: **$\gamma$ es un punto del espectro.** Las dos
libertades no son dos cantidades emparentadas por un puente; son la misma cantidad leída en
dos lugares. El contrapositivo (`no_gap_rate_outside_the_spectrum`) es el contenido negativo:
ninguna medición de $\gamma$ puede dar un valor fuera del espectro del mapa acoplado — lo que
convierte al Teorema en una **restricción falsable sobre cualquier medición de $\gamma$**.

**Tercer orden:** sin alineación **no existe** función $u$ con $s_{t+1}=u(s_t)$
(`no_gap_transition_function_without_alignment`). O sea: el fallo de la relación general y la
**no identificabilidad de la Observación 2** son el mismo fenómeno, que el paper trata por
separado.

**Y las dos libertades se separan de verdad:**
`annihilation_of_continuation_with_a_growing_gap` exhibe un mapa con radio espectral **0**
—la «aniquilación, continuación nula» de la tabla de §4.4— cuya brecha **crece** de 0 a 1 en
un paso. No falta el puente: sin alineación no hay puente.

### El barrido de retractaciones de la mañana

21 hallazgos reales de 23 (2 se disolvieron al verificarlos, y uno lo refutó una guarda
propia). Seis de los ocho principales eran **un** mecanismo: la corrección llegaba a
`paper.md` y no a la tabla suplementaria. Cerrado con
`test_detailed_table_never_claims_more_than_the_paper` (no vacua, encontró en su primera
corrida un caso que ningún revisor reportó), `STYLE_GUIDE.md` §XIX y la skill
`.claude/skills/retraction-sweep/`.

---

## 5. Preguntas abiertas, ordenadas por lo que desbloquean

1. ~~¿Es necesaria la alineación?~~ **Cerrada en esta sesión**: sí, y el recíproco sale de
   instanciar en los dos canónicos. §4.4 pasa de «declarada» a **caracterizada** en el caso
   lineal 2×2.
2. ~~**La restricción falsable que esto genera, y que nadie propuso todavía.**~~
   **Cerrada 2026-09-11** — `tests/test_gamma_hat_on_coupled_spectrum.py` (13 tests,
   veredicto declarado a priori en el docstring). Medido: en el régimen establecido
   ($\lambda'\in\{2,2.5,3\}$, $\mu'\in\{0.05,0.1\}$) el multiplicador predicho
   $1-\eta\hat\gamma$ cae sobre un autovalor del Jacobiano del mapa acoplado con residuo
   $1\text{–}2\times10^{-4}$, **200–400× menor** que la distancia al segundo autovalor
   (identificación inequívoca) y el gradiente del observable de brecha es autovector
   izquierdo con residuo $2\times10^{-3}$ — instanciación directa de
   `gap_autonomous_iff_left_eigen`. **Control negativo**: la lectura del instrumento
   ciego ($\lambda'-\mu'$) falla el espectro por $5\text{–}8\times10^{-2}$, 300× peor;
   una lectura inflada 10 % rompe 8 de 13 tests. El residuo es el acoplamiento cruzado
   $\eta\mu'(e-p)$ y decrece con $\mu'$ ($3.6\times10^{-3}\to1.8\times10^{-4}\to
   1.0\times10^{-4}$ para $\mu'=0.5,0.1,0.05$), como se predijo. **Alcance honesto**: la
   identificación se degrada donde $\hat\gamma\approx\mu'$ (el autovalor de adopción
   entra al cúmulo de deriva $1-\eta\mu'$) y es vacua en el régimen colapsado
   ($\hat\gamma=0$, multiplicador 1 por el clamp); no se afirma ahí. Instrumento:
   `LewinFormer.coupled_jacobian` + `gap_functional`. Texto original: Como
   $\gamma$ sólo puede tomar valores en el espectro del mapa acoplado, **medir $\gamma$ y
   medir el espectro son dos rutas al mismo número** — y discrepan sólo si el marco está mal.
   Es un test de consistencia interna que no necesita sistema externo: el instrumento
   reparado (P1.1) debería dar un $\hat\gamma$ que caiga sobre un autovalor del Jacobiano
   medido. Si cae fuera, algo del puente Definición 1 → mapa acoplado es falso. **Es la
   primera predicción falsable del proyecto que sale de un teorema propio en vez de una
   extrapolación LQ.**
3. **Dimensión general y caso no lineal.** El archivo es 2×2 y lineal. Subir a $n$ general
   necesita álgebra lineal que sólo vive en `theories_native/`; el caso no lineal necesita
   variedades invariantes. Acotado el primero, investigación abierta el segundo.
4. **¿$\Lambda=0$ entra en el mismo puente?** §4.4 mete el exponente de Lyapunov en la misma
   frase. Nada lo conecta. Si la alineación también lo cubre, los tres objetos quedan
   unificados con una sola hipótesis — que es «fully connect» en sentido literal.
5. **Dos AC acoplados como instancia finita de la Definición 7.** $256\times256$ pares,
   enumerables. Prop. 1 (verificada exhaustivamente: 8 + 512 vecindarios, sin muestreo) dice
   que un AC es el límite $T\to0$ de $(V\cdot N)/C$; §2.2 hace de $E$ un segundo jugador; y
   `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` ya prueba la obstrucción
   de rango entre dos reglas. Ese documento dice que comparar dos reglas genuinamente
   distintas *«es un caso que el paper no cubre todavía»*. **Única propuesta que toca el
   núcleo —el espectro del mapa acoplado— y no se puede falsear por diseño, porque no hay
   parámetro libre que elegir.**
6. ~~**LifeGPT y Attention-NCA como instrumento, no como contraste.**~~ **Hecho para
   LifeGPT (2026-09-11, «focus on lifegpt»)**: pesos públicos cargados (100 % de
   exactitud verificada), `analysis/lifegpt_probe.py` + `tests/test_lifegpt_probe.py`
   (5). Hallazgo: **no** la construcción de la Prop. 1 (una cabeza, claves de
   configuración) ni cabezas contadoras (mi veredicto a priori, fallado) sino **nueve
   cabezas de recolección posicionales casi duras** (una región de Moore cada una, masa
   0.8–0.99, independientes del estado, pasado causal del lado del prompt y futuro del lado
   de la salida) con la regla en el MLP; enfriar la atención no daña, calentarla rompe
   ($T=2$: 0.73; meseta 0.65) — la lectura $T\to0$ de la Prop. 1 sobre un sistema ajeno.
   §2.3 y la tabla de apuestas actualizadas. Fuente:
   `sources/lifegpt-como-instrumento-2026-09-11.md`. Queda: las apuestas 3–7 de la tabla
   (c_V, Obs. 8, …) sobre el propio LifeGPT. Texto original: `paper.md:333-338` cita
   Berkovich y Buehler (2025, *npj AI* 1:23) como *«modelos entrenados, sin enunciado de
   equivalencia»* y Tesfaldet et al. (2022, NeurIPS 35) como *«construye un AC diferenciable
   en vez de reducir uno clásico»*. **El paper tiene el enunciado de equivalencia que a
   LifeGPT le falta, y LifeGPT tiene el sistema entrenado que al paper le falta.** La
   Proposición 1 *es* el enunciado cuya ausencia el paper le señala. Se citan como
   direcciones opuestas siendo las dos mitades de lo mismo.

---

## 6. El hueco de exposición, que es el que responde la pregunta original

La palabra «falsable» aparece **una vez** en ~5700 líneas (`:2466`), dentro de un apéndice
marcado *«propuesta, no desarrollada»*, y con la nota *«No verificado contra ningún sistema
real aquí»*.

El aparato epistémico del paper es bueno —§1.1, §5, §6.1, §6.4, y el eje ⊢/◐/∅— pero **mide
demostrabilidad, no refutabilidad**. La prueba está en §5: los once problemas abiertos
llevan prescripción, y **las once son tareas de demostración**. Un lector termina §5 sabiendo
once cosas que faltan probar y **cero cosas que faltan medir**.

**Falta un §5.0**, inmediatamente antes de «Problemas abiertos» —no un apéndice: el punto es
que quien pare en §5 lo vea—, espejo de §6.4. §6.4 dice qué está probado; §5.0 diría qué
podría resultar falso y con qué observación. La tabla de la sección 3 de este plan es su
contenido.

Y debería abrir con la frase que el paper nunca escribe: **cuáles de sus afirmaciones son
teoremas** (refutables sólo por un error de prueba), **cuáles son definiciones** (refutables
sólo por ser inútiles) **y cuáles son apuestas sobre el mundo**.

---

## 7. Orden de ejecución recomendado

1. ~~**P0.1 + P0.2** — las dos frases falsas y las tres contradicciones~~ **Aplicado**
   (2026-09-11); tocaron `paper.md`, la tabla y §6.4; verificado contra los archivos Coq
   reales. Resta un `pytest tests/` completo para la corrida autoritativa en verde.
2. ~~**Pregunta abierta 2** — el test de consistencia $\hat\gamma$ contra el espectro medido.~~
   **Cerrada** (2026-09-11): la lectura cae sobre el espectro, el instrumento ciego no.
   Es la primera medición del proyecto en la que un número leído del sistema coincide con
   un número derivado de un teorema propio — sin sistema externo, sin parámetro libre.
3. ~~**P1.1** — reparar el instrumento contra `mag_fixed_gain`.~~ **Cerrado** (2026-09-11);
   el instrumento real ahora participa de la magnitud. Propagación al paper **hecha**
   (2026-09-11): §1, §4.4, §4.6, §6.4, Apéndice J, tabla detallada, lab web.
4. **Pregunta abierta 4** — dos AC acoplados. Toca el núcleo, es finito, no se puede falsear
   por diseño.
5. ~~**P1.2** — el retardo en *softmax* general.~~ **Cerrado** (2026-09-11): se
   transfiere, y la razón es el eje de signo (Coq + medición).
6. ~~**§5.0**~~ **Aplicado** (2026-09-11) como párrafo de plomo en §5 justo antes de
   «Problemas abiertos» —no subsección numerada, para no tocar el registro de anclas—:
   la frase teoremas/definiciones/apuestas y la tabla de siete apuestas (las cinco de P2
   más las dos nuevas de hoy: $\gamma$ en el espectro, retardo y signo), cada una con lo
   que la refuta y su estado. P2 (nanoGPT) sigue pendiente: es la única fila de la tabla
   que necesita un sistema externo.

**Regla que atraviesa todo:** todo instrumento nuevo declara su veredicto **a priori** y
lleva «Alcance honesto» si está construido para producir la predicción — como ya hace
`paper.md:2765`, y como `DirectionOnlyCouplingIsBlind.v` ahora vuelve verificable.

---

## 8. Segunda pasada de auditoría (2026-09-11, tarde): problema similar a P0.1

**Hallazgo.** La lectura `gλ'−μ'` es una **tasa**; la frontera `|λ|=1` del paper es un
**multiplicador** sobre el círculo. No coinciden: el cruce del multiplicador está en tasa
`=0` (`R₀=gλ'/μ'=1`, transcrítica), y «tasa `=1`» se mueve con la unidad de tiempo
(`RateIsNotAMultiplier.v`, 17 resultados). Todas las filas «socialización» de Apéndice J
tenían `R₀>1`. Mismo mecanismo que P0.1 (un número, dos objetos) y que Prop. 7(iii-bis)
(unidades).

**Hecho**: Coq, instrumento (`R₀`, multiplicador neutro medido, cultura que se disuelve,
barridos que cruzan `R₀=1`), tests, lab, NUCLEO, tablas Coq.
**Pendiente con visto bueno**: paper (§4.6, Apéndice J, §1, §4.4, §6.4, tabla de apuestas)
— plan en `sources/tasa-no-es-multiplicador-2026-09-11.md` §5.

**Regla que deja**: cada lectura del instrumento declara su **unidad** (adimensional /
1/tiempo / multiplicador) y la frontera se compara sólo entre objetos de la misma unidad.

## 9. LifeGPT (2026-09-11, «focus on lifegpt»): tres capas

1. **Mecanismo** (medido, causal): nueve cabezas de recolección posicionales casi duras +
   regla en el MLP; anularlas → 0.54, azar → 0.92–0.99.
2. **Temperatura** (medido + ⊢ `SoftmaxGatherMargin.v`): enfriar gratis, calentar rompe; las
   temperaturas de fusión medidas por cabeza (1.25–2.3) son la ventana del colapso. Primera
   vez que un teorema propio predice una curva medida en un sistema entrenado por terceros
   sin parámetro libre (la brecha $\Delta$ se lee de los pesos).
3. **Lo que falta**: el borde toroidal (ruta no identificada); ablación del MLP; apuestas
   3–7 de la tabla sobre LifeGPT; y el techo estructural — LifeGPT es **un** jugador.

**Regla que deja**: antes de citar «Proposición N» para un enunciado, `grep` el enunciado
en el paper; el número de la Prop. del $T\to0$ estaba mal en la skill y viajó a cuatro
archivos antes de que un `grep` lo atrapara.

---

## 10. Plan de acción detallado (persistido 2026-09-11, cierre de sesión)

Estado al escribirlo: 45 archivos cambiados sin commit; guardas rápidas en verde; la corrida
completa serializada (~45 min) **no** se volvió a correr tras las ediciones de la tarde.
Cada ítem lleva: veredicto a priori, qué lo refuta, archivos, y categoría (a) acotado con
técnica conocida / (b) investigación abierta / (c) exposición.

### P0 — antes de cualquier commit (categoría a, horas)

| # | Ítem | Veredicto a priori | Refuta | Archivos |
|---|---|---|---|---|
| 0.1 | ~~Corrida completa `LIBERTAD_REQUIRE_COQ=1 pytest tests/` serializada~~ **Hecha 2026-09-11 (tarde): 709 passed, 2 skipped (LifeGPT sin `LIFEGPT_DIR`), exit 0, 37 min** — incluye build nativo en frío de las 32 teorías mathcomp y las 157 WASM | — | — | — |
| 0.2 | ~~Auditoría de pérdida por oración~~ **Hecha**: sólo las oraciones retractadas a propósito quedaron sin sucesor; Obs. 11 14/14 | — | — | — |
| 0.3 | Commits por arco: (i) $\hat\gamma$/espectro + $R_0$; (ii) retardo/eje de signo (+ nativo); (iii) LifeGPT | — | — | sólo con visto bueno |

### P1 — alto apalancamiento (categoría a, un día cada uno)

| # | Ítem | Veredicto a priori | Refuta | Archivos |
|---|---|---|---|---|
| 1.1 | **Vía toroidal de LifeGPT**: qué cabezas/MLP resuelven el borde (las de recolección ponen ≈0 sobre el vecino envuelto) | otra familia de cabezas con RPE «larga» (offset ±31/±33 sobre el toro) o el MLP con rasgos de posición absoluta | ninguna ruta identificable → la exactitud 100 % en el borde sería inexplicada | `analysis/lifegpt_probe.py` |
| 1.2 | **Cota vectorial** de `NearHardHeadCovarianceBound.v` (norma de Frobenius, $d_h$ cualquiera) | misma forma $(1-w_t)(2-w_t)D_vD_k$ | — (es plomería) | `coq/theories_native/` o `coq/theories/` con vectores como `nat -> R` |
| 1.3 | ~~**«Nada cruza antes» para bloques**~~ **⊢ 2026-09-11**: `coq/theories_native/DelaySymmetricBlocksSafe.v` (17 `Qed`, nativo): $A,B$ simétricas + rango numérico de $A\pm B$ en $(-1,1)$ ⇒ ningún modo retardado alcanza el círculo, todo $k$, toda dimensión. Reducción de Rayleigh a la ecuación escalar; `lra`/`nra` de algebra-tactics para la cota triangular | — | — | K.13 y §6.4 actualizados |
| 1.4 | **Signo del MLP en LifeGPT**: Jacobiano del MLP sobre el flujo residual por capa, ¿saciado (contractivo) o reforzado? | contractivo en las capas que cargan la regla | expansivo con $\rho>1$ (sería Obs. 8 en un sistema real) | `analysis/lifegpt_probe.py` |
| 1.5 | **Apuestas 3–7 sobre LifeGPT** ($c_V$ piso, Obs. 8 bola $r^*$, $\langle V,C\rangle$ por cabeza) | $V$ fuera de la bola en las 96 cabezas (posicional ⇒ $\mathrm{Cov}\approx0$) | una cabeza dentro de la bola y estable | `analysis/lifegpt_probe.py`, §5 tabla |

### P2 — el techo estructural (categoría b, semanas)

| # | Ítem | Por qué importa |
|---|---|---|
| 2.1 | **Dos jugadores entrenados por terceros.** Todo lo medido hoy es de un jugador (LifeGPT) o del instrumento propio. La Definición 7 no tiene sistema externo. Candidatos: GAN con pasos desbalanceados (Corolario 2), *self-play* pequeño. | es la única fila de la tabla de apuestas que exige mapa acoplado |
| 2.2 | **Dos AC acoplados** (pregunta abierta 5): $256\times256$ pares, enumerables; ahora con `DelayFlipBlocks.v` el retardo entre los dos AC es delay-invariante en el volteo por construcción | toca el núcleo (espectro del mapa acoplado) sin parámetro libre |
| 2.3 | **$\Lambda=0$ en el puente** (pregunta abierta 4) | sigue fuera; sin candidato de medición |
| 2.4 | **Dimensión general de `GapObservableClosesTheTwoFreedoms.v`** | ahora que el bloque nativo compila y tiene `det`/`char_poly`, es plomería mathcomp, no investigación |

### P3 — exposición (categoría c)

| # | Ítem |
|---|---|
| 3.1 | Apéndice F: párrafo opcional con el mapa de cabezas y la tabla de temperatura de LifeGPT (pide visto bueno) |
| 3.2 | §6.4: fila propia para el bloque nativo nuevo (hoy sólo en la tabla detallada) |
| 3.3 | Skill `attack-coq-gap`/`full-project-audit`: corregir «Proposición 5» → «Proposición 1» donde hable del $T\to0$ |

### Reglas que dejó el día (para `STYLE_GUIDE`/skills, no aplicadas aún)

1. Cada lectura de un instrumento declara su **unidad**; una frontera se compara sólo entre
   objetos de la misma unidad (tasa ≠ multiplicador).
2. Antes de citar «Proposición N», `grep` el enunciado en el paper.
3. Un barrido con `stride` que divide al ancho de la grilla muestrea sólo el borde: usar
   pasos coprimos.
4. Nunca correr `check.sh` (WASM) mientras corre la suite completa.

### Añadido (misma tarde): margen de Bendixson para el retardo

`coq/theories_native/DelayBendixsonMargin.v` (3 `Qed`): $\rho+\kappa_A+\kappa_B<1$ ⇒
retardo inocuo, toda dimensión, todo $k$. Medido: suficiente (0/207 por debajo de 1), no
necesario (3 % → 98 % por encima). Abre: (i) la condición exacta; (ii) **la latencia como
detector de rotación** — predicción externa: desestabilizar por retardo ⇒ $\kappa\ge1-\rho$.
K.13, Prop. 7(iii-bis) y §6.4 actualizados; 34 teorías nativas.

---

## 11. Plan de acción (persistido al cierre, 2026-09-11, noche) — qué queda y en qué orden

**Hecho hoy, tarde-noche** (todo sin commit): `DelayFlipBlocks.v`, `DelaySymmetricBlocksSafe.v`,
`DelayBendixsonMargin.v` (nativos); `NearHardHeadCovarianceBoundVec.v`,
`ContentBlindHeadCannotComputeLife.v` (WASM); causa raíz de la transferencia *softmax*
(ρ+κ<1 en las 24 instancias, guardado por test); causa raíz del mecanismo de LifeGPT
(recolección afín ≠ regla no afín); vía toroidal (a medias); signo del MLP (medido);
bola de Obs. 8 (premisa ausente); plan §10; skill corregida.

### P0 (antes de commitear)
| # | Ítem | Estado |
|---|---|---|
| 0.1 | Corrida autoritativa limpia con los 5 archivos nuevos | corriendo al escribir esto; la anterior: 708 passed + 1 rojo de conteo (corregido) |
| 0.2 | `check.sh` + guarda de colisiones stdlib sobre `ContentBlindHeadCannotComputeLife.v` (`gather`, `life_dead`) | pendiente (cache jscoq ocupada por la corrida) |
| 0.3 | Commits por arco (con visto bueno): (i) espectro/$R_0$; (ii) retardo/signo (5 Coq); (iii) LifeGPT (3 Coq) | — |

### P1 (un día cada uno, técnica conocida)
| # | Ítem | Veredicto a priori | Refuta |
|---|---|---|---|
| 1.1 | **Condición exacta de retardo** para bloques no simétricos (el margen es suficiente: 3 %→98 % por encima de 1) — candidato: rango numérico conjunto de $(S,K)$ o el criterio de Kuruklis por modos | existe una condición por cociente de Rayleigh generalizado | un contraejemplo a cualquier condición «por vector» |
| 1.2 | ~~**Latencia como detector de rotación**, en silico~~ **Hecho** sobre los bloques del juego saciado (`rotation_detector` + test): $k=0$ estable ∀θ, retardado inestable desde ρ+κ≈1.24; K.13 lo dice. (El Lewin-former tiene modos neutros exactos en 1 y no está en la clase Schur-estable: no sirve para esta prueba.) | — | — |
| 1.3 | **Vía toroidal completa** de LifeGPT: rutas blandas ($<0.3$) y de dos saltos para las filas 0/31 | dos saltos vía las cabezas de la entrada | ninguna ruta identificable |
| 1.4 | **Composición de 12 capas** del Jacobiano por celda en LifeGPT: ¿repulsor desde el estado indeciso? | sí en la dirección de decisión, contracción en el resto | expansión isotrópica |
| 1.5 | ~~**Cabeza dependiente del contenido en una capa**~~ **⊢ 2026-09-11**: `SingleSoftmaxHeadCannotComputeLife.v` — función de Möbius monótona del conteo; 0,1,0 no es monótona (mejor que el argumento informacional: no depende de qué hay en la consulta, sólo de que claves/valores sean por estado) | — | — |

### P2 (investigación)
| # | Ítem |
|---|---|
| 2.1 | Dos jugadores entrenados por terceros (GAN desbalanceada / *self-play*): la única fila de apuestas sin sistema externo |
| 2.2 | Retardo no lineal: ¿la cota de Bendixson sobrevive a la linealización a lo largo de la trayectoria? (Lyapunov con retardo, `SatiatedDelayLyapunovK*.v` como punto de partida) |
| 2.3 | Dos AC acoplados (pregunta 5); ahora con retardo entre AC delay-invariante por construcción |
| 2.4 | Dimensión general del teorema de la brecha (`GapObservableClosesTheTwoFreedoms.v`) en mathcomp — plomería |

### P3 (exposición)
| # | Ítem |
|---|---|
| 3.1 | Un **resultado numerado** que unifique el eje de signo: estabilidad (Prop. 7), retardo (K.13, tres teoremas), frontera del instrumento — hoy está repartido en cinco lugares; necesita `build_result_registry.py` |
| 3.2 | Apéndice F: párrafo de LifeGPT (mapa de cabezas + temperatura) — visto bueno |
| 3.3 | §6.4: filas propias para los cinco nativos/WASM nuevos (hoy están en la tabla detallada y en las filas de K.13/Prop. 1/Obs. 11) |

### Reglas nuevas del día (para STYLE_GUIDE/skills)
5. Un archivo nativo se desarrolla en una **copia aislada** (`-Q scratch Libertad`) mientras
   corre la suite: el build autoritativo borra los `.vo` de `theories_native/`.
6. mathcomp 2.x/HB: `complex.Re` calificado; `/=` tras `rmorphM`; `lra`/`nra`/`ring` de
   `mathcomp/algebra/{lra,ring}.v` están en el switch — usarlos antes de encadenar lemas.
7. Un nombre nuevo se chequea contra `known-duplicate-names.txt` **antes** de escribir la
   prueba (dos renombres hoy: `qform`, `vdiff`).

## 12. Plan de acción (persistido 2026-09-11, noche tardía) — la norma equivocada era UNA obstrucción, no tres

### 12.0 Qué cambió esta noche (hechos, todos verificados)

1. **Medido**: el *small-gain* por bloques (norma del máximo) falla en 20/24 instancias del
   juego softmax saciado donde el mapa conjunto SÍ contrae en norma euclídea (24/24), a
   $\eta_0/2$. Suficiente, nunca necesario; la instancia titular vive en el hueco.
2. **Mecanizado** (`check.sh` 0 los tres, nativo 0):
   - `EuclideanContractionWithoutBlockSmallGain.v` (7 Qed): suficiencia + testigo + la fila
     EMA contrae en norma euclídea ($(1-\tau)^2+\tau^2<1$) aunque no en la del máximo.
   - `BanachOnInvariantBall.v` (16 Qed): Banach sobre bola con certificado a posteriori
     (retracción radial no expansiva ⇒ reducción al Banach global).
   - `MonotoneGameClosesH1OnBall.v` (17 Qed): con $G$ $\mu$-fuertemente monótono y
     $\beta$-cocoercivo en la bola, $F=\mathrm{id}-\eta G$ contrae con factor
     $1-2\eta\mu+\eta^2\mu/\beta$ para $\eta<2\beta$; punto fijo único; la Lipschitz global de los campos rápida con $1/\mu$;
     tasa $2\mu$ de la EDO. Sin derivadas en ningún sitio.
3. **Medido de nuevo** (`monotone_certificate`, 24/24): $\mu\in[0.02,0.32]$, $\beta\approx1/L$,
   $\mu\beta\le0.22$, $\eta_0/(2\beta)\in[0.91,1.02]$ — **el umbral $\eta_0$ de K.13 es $2\beta$**:
   la identidad de Baillon-Haddad de un flujo de gradiente, heredada porque $\kappa\approx1\%$.
   La forma Lipschitz ($\eta L^2<2\mu$) falla 24/24: hay que decir cocoercividad, no Lipschitz.
4. **Las tres obstrucciones de K.4 son una**: fila EMA «imposible en norma del máximo», puente
   mapa→EDO «el certificado de Lyapunov no se aplica a la norma del máximo», y ahora el
   *small-gain* que la instancia viola. Las tres desaparecen en la norma euclídea.

### 12.1 ELI5 del impacto

El teorema central (Teorema 1) necesita que el «juego rápido» entre persona y entorno se
asiente en un único punto. Durante meses la ruta fue «cada uno se amortigua más de lo que el
otro lo empuja» (*small-gain*), y el juego real no cumple eso — y aun así se asienta. Lo que
sí cumple es más simple y más fuerte: el empuje conjunto **apunta hacia el punto de reposo**
(monotonía) y **no sobre-reacciona** (cocoercividad). Con esas dos propiedades, medidas, y un
centro calculado con residuo $10^{-12}$, hay teorema: existe el punto, es único en una bola,
el mapa y la ecuación diferencial decaen a la misma tasa $2\mu$, y el punto se mueve
Lipschitz cuando cambian las reglas. Y la temperatura crítica $\eta_0$ que medimos ayer para el
retardo **es** la cocoercividad: $\eta_0=2\beta$. Un número, cuatro resultados.

### 12.2 Qué habilita (nuevo, no reformulación)

- **Teorema 1 por instancia con certificado**: para cada una de las 24 instancias, todas las
  hipótesis de `cocoercive_fixed_point_certified` tienen número; lo único estimado es
  $(\mu,\beta)$ por muestreo en una bola de radio $10^{-3}$–$10^{-1}$.
- **la Lipschitz global de los campos mitad rápida** deja de ser «por concesión»: `fixed_point_lipschitz_in_parameter`.
- **Carencia (iii) mapa→EDO** desaparece: `lyapunov_rate_from_monotonicity` en norma euclídea,
  donde `LyapunovGlobalStability.v` sí aplica ($P=I$).
- **Carencia (i) (copias EMA congeladas)** se vuelve atacable: la fila EMA contrae en norma
  euclídea; la obstrucción de K.4 era de norma. Predicción concreta, falsable: la linealización
  del sistema de **cuatro** componentes $(p,e,\bar p,\bar e)$ del Lewin-former contrae en una
  norma euclídea ponderada por bloques a $\eta$ pequeño.
- **Unificación K.13 ↔ la estabilidad rápida**: $\rho+\kappa<1$ (retardo) y $\eta<2\beta$ (contracción) son el
  mismo dato — $\eta_0=2\beta$ medido.

### 12.3 Acciones, por prioridad

**P0 (prosa, visto bueno; una pasada, ~1 h):**
- K.4 «cuarto aviso» (`paper.md` ≈3098–3136) y §1.1 (≈120–128): reescribir «existencia
  supuesta», «paso mapa→EDO pendiente», «norma del máximo … imposible» como lo que son ahora:
  obstrucciones de la norma del máximo, resueltas en norma euclídea sobre una bola con
  $(\mu,\beta)$ medidos; lo que queda es acotar $(\mu,\beta)$ analíticamente y ampliar al
  sistema con copias EMA. Texto en `sources/small-gain-es-la-norma-equivocada-2026-09-11.md` §6.
- K.13: una frase — «$\eta_0=2\beta$ a 10 %: el umbral del retardo es la cocoercividad».
- Fila Teorema 1 §6.4: ya actualizada; revisar longitud (es la fila más larga de la tabla).

**P1 (Coq + medición, sin decisiones):**
- (a) **HECHO (noche)** — ver `sources/small-gain-es-la-norma-equivocada-2026-09-11.md` §7: estable 144/144, umbral ≥ instantáneo, canal escalar ⊢; la contracción con un peso por bloque falla 12/144 (predicción refutada en parte). Original: medir en `lewin_former.py` la linealización con las
  copias EMA en movimiento; buscar la norma euclídea ponderada que contrae; si existe, Coq:
  `monotone_cocoercive_step_contracts` sobre el estado ampliado (misma forma). Cierra la
  carencia (i). Predicción escrita antes de medir: contrae para $\eta<2\beta$ y $\tau$ pequeño.
- (b) **HECHO (noche)** — `PerturbedBaillonHaddad.v`: β ≥ 1/(√L+κ/√μ)², 24/24, ajuste ≥0.94; ver `sources/small-gain-…` §8. Queda el valor medio Jacobiano→bola. Original: **Cota analítica de $\mu,\beta$ para log-sum-exp**: un jugador con oponente congelado es
  gradiente (Baillon-Haddad ⇒ $\beta=1/L$, $L\le\max\|c_i\|^2$, ya en `BaillonHaddad…`); el
  cruce aporta $w_e(I+(e-b)p^\top)$; acotar su parte antisimétrica por $w_e\|e-b\|\|p\|$ y
  derivar $\beta\ge1/L-\kappa$-ish. Es la única pieza que convierte «estimado» en «acotado».
- (c) **Guarda**: `test_paper_numbers_match_artifacts.py` — añadir las cifras de la fila de
  Teorema 1 (24/24, 4/24, 10 %) contra el artefacto, para que no deriven.

**P2:** NUCLEO §5 y la fila de `sources/coq-verification-table.md` de `CoupledSmallGain*.v`:
añadir «suficiente, no necesario; la instancia softmax lo viola» para que la retractación llegue
a todas las tablas (regla del 09-06).

### 12.4 Preguntas abiertas (nuevas, con test)

1. ¿Es el pseudo-gradiente del juego saciado **globalmente** monótono (no fuerte)? Si sí, la
   unicidad es global por Minty aunque la contracción sea local. Test: muestrear pares lejanos.
2. ¿Coincide la dirección casi plana de $H_P$ ($\lambda_{\min}$ pequeño) con la dirección del
   funcional de brecha? Si sí, explica el residuo de alineación $\propto\mu'$ de Ap. J desde $\mu$.
3. ¿Vale $\eta_0=2\beta$ **exactamente** en el límite $\kappa\to0$? (Teorema candidato: para
   $G$ gradiente, el umbral Schur de $\mathrm{id}-\eta\nabla\phi$ es $2/L=2\beta$.) Mecanizable
   con `BaillonHaddad…` + espectro simétrico — un día.
4. La fila EMA contrae en norma euclídea, pero el sistema ampliado tiene un modo de consenso
   ($\bar p=p$): ¿lo pina la contracción del alumno o queda un autovalor en 1? (P1-a lo mide.)

### 12.5 Añadido (noche): un hallazgo fuera del plan, con su plan

**Repertorio compartido no implica identidad compartida** (`sources/repertorio-compartido-rompe-la-simetria-2026-09-11.md`,
`SharedRepertoireSymmetryBreaking.v`). Dos hechos exactos: (a) en todo punto fijo, la parte
antisimétrica del Jacobiano es $\tfrac12(w_e^P-w_p^E)(I+ep^\top)$ — potencial syss $Z_P=Z_E$;
explica $\kappa\approx1\%$ y deja la pregunta abierta 3 como **medida** (η₀·L/2 ∈ [1.0000, 1.0001] en el juego de potencial), no probada — el umbral Schur de id−η∇φ = 2/L no está mecanizado;
(b) con bancos idénticos, $w_e>\lambda_{\min}(H)$ ⇒ silla ⇒ diferenciación espontánea.

- **P1 (prosa, visto bueno)**: fila en §5 «apuesta: $w_e>\lambda_{\min}(H)$ ⇒ ruptura; refutador:
  una instancia simétrica estable con $w_e>\lambda_{\min}(H)$»; párrafo en K.13.
- **P1 (Coq)**: «modo expansivo de linealización simétrica ⇒ inestabilidad» — nativo mathcomp
  (teorema espectral disponible), medio día. Y el recíproco medido: ¿es $\lambda_{\min}(H-wB)<0$
  también necesario? (48/48 sí; $B\succeq I$ sólo da suficiencia).
- **Pregunta abierta nueva**: ¿a qué distancia se estabiliza el par diferenciado — $\|p-e\|$ como
  función de $w_e-\lambda_{\min}(H)$ (bifurcación de horquilla: $\|p-e\|\propto\sqrt{w_e-\lambda_{\min}}$)?
  Test: barrer la temperatura de una instancia simétrica y ajustar el exponente.
- **Pregunta abierta 2 del plan (residuo de alineación ∝ μ')**: ahora tiene candidato,
  $\kappa\propto|w_e^P-w_p^E|$; medir la correlación en las 13 filas de Ap. J.

## 13. Plan de acción (persistido 2026-09-11, cierre de la noche) — *nota: los conteos y pendientes de §0–§12 son instantáneas fechadas; el estado vigente es §13 y la auditoría de 2026-09-12 (`sources/auditoria-completa-2026-09-12.md`)* — la estabilidad rápida es local por necesidad, y lo local es teorema

### 13.0 Estado verificado (todo `check.sh` 0; conteos 170/36063)

| Pieza | Archivo | Qué cierra | Medido |
|---|---|---|---|
| norma | `EuclideanContractionWithoutBlockSmallGain.v` | small-gain suficiente, no necesario; fila EMA | 24/24 vs 4/24 |
| existencia | `BanachOnInvariantBall.v` | Banach sobre bola, certificado a posteriori | residuo 1e-12 |
| una hipótesis | `MonotoneGameClosesH1OnBall.v` | μ-monotonía+β-cocoercividad ⇒ contracción, unicidad local, la Lipschitz global de los campos rápida, tasa EDO | 24/24 |
| β acotada | `PerturbedBaillonHaddad.v` | β ≥ 1/(√L+κ/√μ)² | ajuste 0.94–1.00 |
| copias EMA | `EmaObservationNeverDestabilizes.v` | canal escalar Schur ∀τ | 144/144 |
| asimetría = atención | `SharedRepertoireSymmetryBreaking.v` | K = ½(w_e^P−w_p^E)(I+epᵀ); silla si w_e>λ_min(H) | 48/48, K a 3e-11 |
| unicidad global falsa | `SharedRepertoireSwapSymmetry.v` | espejo forzado; multiestabilidad | 42/48; 7/24 |
| bifurcación | `pitchfork_scan` | horquilla supercrítica, k=0.54 | 25/25 |

### 13.1 ELI5

El teorema central necesita que persona y entorno se asienten en un punto. Hoy se cerró que
**sí se asientan, y en qué sentido**: no en «el» punto (hay varios: dos jugadores con la misma
cultura se diferencian espontáneamente si se prestan más atención de la que su repertorio
discrimina; incluso con culturas distintas, 7 de 24 pares tienen dos equilibrios), sino **en
el punto que se observa, con una cuenca certificada**. Todo lo que la estabilidad rápida pedía globalmente es
falso en general y verdadero localmente — y lo local ya es teorema, con una sola hipótesis en
la norma correcta y con su constante acotada. El precio de la honestidad se pagó con una
ganancia: la asimetría del Jacobiano **es** la asimetría de la atención mutua, y la temperatura
que funde la regla en LifeGPT es la misma que funde la identidad compartida aquí.

### 13.2 Qué habilita (nuevo)

1. **Teorema 1 en forma local con certificado** — enunciable ahora: «alrededor de un equilibrio
   calculado con residuo r₀, si el pseudo-gradiente es μ-monótono y β-cocoercivo en la bola
   (β acotada desde el Jacobiano) y η<2β, entonces la estabilidad rápida local, la Lipschitz global de los campos rápida y la tasa 2μ de la
   EDO». Es la ruta A y la ruta B reconciliadas.
2. **Una segunda refutación de la estabilidad rápida global**, estructural (multiestabilidad), independiente de la
   Observación 7 — el paper puede decir «la estabilidad rápida global falsa por dos mecanismos; local, teorema».
3. **Una predicción nueva y falsable para §5**: T_c del par, ‖p−e‖∝√(T−T_c), y su refutador.
4. **Un puente cuantitativo LifeGPT ↔ juego**: dos fusiones de la misma variable T.

### 13.3 Acciones

**P0 — prosa (visto bueno, una pasada, ~1.5 h)**:
- Fila la estabilidad rápida de K.4 (texto en `sources/repertorio-compartido-…` §7); K.4 cuarto aviso y §1.1
  (texto en `sources/small-gain-…` §6); K.13 dos frases (η₀=2β; EMA no desestabiliza).
- Fila de Teorema 1 §6.4: ya dice todo; **recortar** (es la más larga de la tabla) a: local por
  necesidad + cadena de archivos + lo que queda ∅.
- §5: fila «repertorio compartido ≠ identidad compartida» (apuesta + refutador).

**P1 — Coq (sin decisiones)**:
- (a) **HECHO** en WASM `Coq.Reals` (no hizo falta mathcomp): `SymmetricExpansionIsInstability.v`, log-convexidad — ver §13.6.
- (b) Versión en bloques simétricos, dimensión general, de `EmaObservationNeverDestabilizes.v`
  (forma de `DelaySymmetricBlocksSafe.v`), medio día.
- (c) El eslabón de vector-cálculo (valor medio Jacobiano→bola): un día; o alternativa
  **sin derivadas**: verificar μ,β sobre la bola por muestreo **con cota de Lipschitz del
  propio G** (G es Lipschitz global: ‖DG‖≤max‖c‖²+…) — convierte el muestreo en cota
  rigurosa por cubrimiento (ε-red). Recomendado: (c-alt), es acotado y sin Coq nuevo pesado.

**P2 — mediciones**:
- Exponente de la horquilla en 3 instancias más y en d=3,4 (¿k=½ robusto?).
- Correlación κ ∝ |w_e^P−w_p^E| con el residuo de alineación de Ap. J (pregunta 2).
- Techo del acuerdo (NUCLEO §15, `CeilingSpectralGap.v`) vs hueco transversal λ_min(H−wB):
  ¿la misma cantidad en dos modelos? (candidato de 3.º orden, no verificado).

### 13.4 Preguntas abiertas (con test)
1. ¿Es la multiestabilidad genérica (7/24) también una silla-espejo «rota» — i.e. ¿los dos
   equilibrios de bancos distintos descienden por continuación de un par espejo? Test:
   homotopía C_E → C_P.
2. ¿Vale k=½ en dimensión >2? (P2.)
3. ¿Hay una temperatura T_c global del juego (todas las instancias) o depende del banco?
   Predicción: T_c² = λ_min(Cov(C))·(R+1) para bancos centrados.
4. ¿La dirección de diferenciación (autovector más plano de H) coincide con la dirección del
   funcional de brecha de B.4? Si sí, «la brecha» y «la diferenciación» son la misma cosa.

### 13.5 Añadido (más tarde): pregunta 3 cerrada — $T_c=\sigma_{\min}(C)$
Cerrada en forma cerrada y mecanizada (`SharedIdentityCriticalTemperature.v`, 12/12 a 1e-6).
Nueva pregunta abierta con test: **amplitud universal** ($\|p-e\|=0.64$ a $0.95\,s_c$ en 12/12):
¿la forma normal de la horquilla tiene coeficiente cúbico independiente del banco? Test: 20
instancias centradas más, $d$ hasta 8; refutador: amplitud fuera de $[0.6,0.7]$.

### 13.6 Añadido (más tarde aún): amplitud universal confirmada y la inestabilidad cerrada
- **Amplitud universal** (24 instancias más, $d\le8$): $\|p-e\|/\sqrt{1-f^2}\in[2.01,2.13]$,
  $f=\sigma_{\min}/T$. Ley empírica $a^2\approx1-\sigma_{\min}^2/T^2$. **P1 (derivación, medio día)**:
  reducción 1-D a lo largo de la dirección singular mínima; predicción: el coeficiente cúbico lo
  fija el otro-como-región, no el banco. Test ya en la suite (rango $[1.95,2.15]$).
  **HECHO (2026-09-12, primer orden)**: el logit del otro, $\langle p,e\rangle=-a^2$, apaga su peso en
  $a^2$ y el banco restaura con $s^2\sigma_{\min}^2a$ ⇒ $a^2=1-(T_c/T)^2$; error ≤3.3 % (f=0.95),
  ≤6 % (0.90); el orden siguiente depende del banco. La reducción 1-D naive es peor (38 %).
  Ver `sources/repertorio-compartido-…` §10.
- **Coq**: `SymmetricExpansionIsInstability.v` (6 Qed) + `linearized_blowup_above_critical_temperature`
  cierran «modo expansivo ⇒ inestabilidad» sin teorema espectral. ∅ restante: linealizado ⇒ no
  lineal (variedad inestable) — prosa estándar, no bloqueante.
- **Similar-issues (revisado)**: ningún otro sitio del paper afirma unicidad global para la rama
  saciada de dos jugadores; el único texto a corregir sigue siendo la fila la estabilidad rápida de K.4 (P0).

### 13.7 Añadido (2026-09-12, tarde): las dos libertades se encuentran; regla de la cadena verificada
- **Hallazgo**: γ_max·(1−|λ|_lenta) = η en el juego saciado de dos jugadores (⊢ desigualdad,
  medido saturado 24/24). Responde a la apuesta débil «ejes independientes» con una relación
  exacta en la única instancia donde ambos ejes son computables. **P0 prosa (visto bueno)**:
  frase en §4.4 tras la restricción falsable, fila en §5 con refutador («una instancia con
  χ > 1/μ o χμ lejos de 1 en el modo lento»), ajuste en §6.1. Texto en el source.
- **Raíz corregida**: la fórmula del Jacobiano (el único hecho a mano de la cadena) ahora está
  fijada contra diferencias finitas centradas en puntos genéricos, no sólo en el punto fijo
  (`test_jacobian_formula_matches_finite_differences`).
- **Pregunta abierta nueva**: ¿vale γ_max(1−|λ|)=η en el Lewin-former (instrumento de J), donde
  γ y |λ| se miden por separado? Es la prueba cruzada natural: empujar p, leer la respuesta
  de u, comparar con η/(1−multiplicador lento). Un día de instrumento.
- **Criterio de parada, explícito**: no más plomería de derivadas en Coq (regla de la cadena
  de exp, tercer cumulante): rendimiento marginal ~0 para publicabilidad. Lo que sigue es
  prosa (P0 de arriba) y la decisión de estructura.

### 13.8 Prueba cruzada hecha, y un artefacto propio (2026-09-12, tarde)
- γ_max(1−|λ|)=η **no vale** en el Lewin-former (0.4–1.06): alcance = juegos monótonos. La fila
  propuesta de §5 lleva ese alcance y el refutador refinado (cociente 1 syss Jacobiano casi
  normal sin casi-variedad).
- El instrumento tiene 15 autovalores a ~1e-7 de 1 (cultura ortogonal casi conservada): las
  lecturas de Ap. J **no** estaban contaminadas (13/13 verificado, guarda nueva
  `test_spectral_reading_is_not_a_near_unit_mode`, barridos regenerados idénticos), pero
  «el punto fijo» es una casi-variedad y la estabilidad rápida local no vale para el instrumento. **P0 prosa
  (visto bueno)**: una frase de caveat en Ap. J. **Raíz (instrumento futuro)**: que μ′ haga
  decaer toda la cultura, no sólo u.
- Artefacto propio registrado: «15 exactamente 1» apareció por sobre-asentar hasta el clamp.

### 13.9 Raíz del instrumento corregida; la Reina Roja separa las libertades (2026-09-12, tarde)
- **Instrumento v3** (`transverse_decay`): punto fijo aislado, la estabilidad rápida local vale, monótono; las 13
  lecturas de Ap. J sobreviven a 2e-3 (guarda). Ap. J no depende de la degeneración.
- **Teorema + medición**: la rotación (parte antisimétrica) no toca μ y baja χ por debajo de
  1/μ (ley isótropa 1/√(μ²+θ²), ⊢). En v3 (κ/L≈0.3–0.4) la cota χ≤1/μ vale y el producto no
  satura (χμ=0.08–0.36): la Reina Roja es lo que separa las dos libertades.
- **P0 prosa (visto bueno)**: (i) caveat de Ap. J + frase v3; (ii) §4.4/§5: la relación
  γ_max(1−|λ|)=η para juegos monótonos casi normales, y «la rotación cuesta libertad-de-meta»
  como la forma cuantitativa del Corolario 1; (iii) §6.1 ajuste.
- **Decisión**: ¿Ap. J pasa a reportar v3 (mismos números, objeto sano) o conserva el
  registrado con caveat? Recomiendo v3 como tabla principal y el registrado en Material
  suplementario.
