src: pedido directo del usuario («focus on lifegpt», sesión 2026-09-11), sobre la pregunta
     abierta 6 de PLAN-FALSABILIDAD.md y el peldaño 5 de la escalera de ablación (P1.3).
title: LifeGPT como instrumento — un transformer entrenado en el Juego de la Vida realiza la
       Definición 1 nueve veces (una región por cabeza, atención casi dura, independiente del
       contenido, repartida por la máscara causal) y deja la regla al MLP; la construcción
       de la Proposición 1 no es lo que el descenso de gradiente encontró.
o/: Claude Code (sesión 2026-09-11)

## 0. Estado

**Medido sobre pesos públicos, reproducible.** `analysis/lifegpt_probe.py` →
`artifacts/lifegpt_probe.json`; `tests/test_lifegpt_probe.py` (10 tests; se saltea sin el
checkpoint, `LIBERTAD_REQUIRE_LIFEGPT=1` convierte el salteo en fallo). Coq: `SoftmaxGatherMargin.v` (6 `Qed`) — el margen a $T>0$ de una cabeza de recolección,
cuya predicción (temperatura de fusión $\Delta/\ln m$) se contrasta con la curva medida en (f).

**Fuente externa, verificada esta sesión desde el PDF** (arXiv:2409.12182, versión de
2024-10-18; publicado como npj AI 1:23, doi:10.1038/s44387-025-00014-w, ya en
`bibliografia.md`): decoder-only construido con `x-transformers`, 12 capas, 8 cabezas,
$d_{\text{model}}=256$, $d_k=64$, `max_seq_len` 2071, RPE, tokens de byte, Adam
$10^{-4}$, *forgetful causal masking* 15 %; grilla toroidal $32\times32$; *prompt*
`@PredictNextState<IC> [NS]$`; 12 735 744 parámetros (archivo `info.txt` del
checkpoint); código y pesos en `github.com/lamm-mit/LifeGPT` (checkpoint
`LifeGPT_epoch_50.pt`, 51 MB, entrenado con IC de entropía amplia). Verificado aquí:
100 % de exactitud autoregresiva (temperatura 0) y *teacher-forced* sobre grillas
aleatorias de densidad 0.2–0.5.

## 1. La pregunta y el veredicto a priori

El paper (§2.3, línea de LifeGPT) dice que los transformers que computan la Vida son
«modelos entrenados, sin enunciado de equivalencia», y la Proposición 1 da el enunciado:
un AC es el límite $T\to0$ de $(V\cdot N)/C$ con **una** cabeza cuyas claves son las
$2^n$ configuraciones del vecindario. Pregunta: ¿es eso lo que SGD encontró?

Veredicto declarado antes de medir (docstring del script): esperaba **cabezas contadoras**
—atención uniforme sobre los 8 vecinos, sumando estados— o sea la reducción convolucional
de Gilpin escrita en atención. **Falló.**

## 2. Lo medido

Geometría del *prompt*: la celda de entrada $i$ está en la posición $18+i$; la consulta que
emite la celda de salida $j$ está en $1044+j$. Con RPE, cada desplazamiento del vecindario
es un *offset* relativo fijo, aprendible.

**(a) Enrutamiento.** Veinte lecturas —**17** de las 96 cabezas, tres de ellas con dos
desplazamientos cada una— ponen $>0.4$ de su masa en **un solo** desplazamiento de entrada
(diecinueve en los nueve de Moore; una en $(2,-1)$, fuera del vecindario y sin costo al
anularla); las mejores, $0.85$–$0.99$ (L8H3 y L3H2 al centro $(0,0)$ con
$0.99$ y $0.95$; L2H7 a $(1,1)$ con $0.95$; L6H5 a $(0,1)$ con $0.85$; L8H7 a $(1,1)$ con
$0.87$; L8H6 a $(-1,1)$ con $0.80$). Los **nueve** desplazamientos de Moore tienen cabeza
dedicada. Ninguna cabeza es contadora: el coeficiente de variación entre los 8 vecinos es
$\sim2.5$ (una sola celda por cabeza).

**(b) Reparto causal.** Los desplazamientos causalmente pasados $(-1,-1)$, $(-1,0)$,
$(0,-1)$ se recogen **del lado de la entrada** (la celda $i$ del *prompt* atiende a sus
vecinos ya vistos: L1H3 $(-1,0)$ con $0.97$, L3H2 $(-1,-1)$ con $0.80$, L2H2 $(0,-1)$ con
$0.84$) y los futuros $(0,1)$, $(1,\cdot)$ más el centro **del lado de la salida**. La
máscara no obliga a eso (la salida ve toda la entrada): es una economía que el
entrenamiento eligió.

**(c) Independencia del contenido.** Peso medio sobre un vecino vivo $\approx$ sobre uno
muerto ($0.118$ vs $0.117$, $0.121$ vs $0.118$, …): la atención lee **posición**, no estado.
En el vocabulario de la Definición 1: $C_i$ = posición relativa, $N$ = «qué
desplazamiento necesito», $V_i$ = estado de la celda. La consulta es puramente
posicional; el estado viaja por el canal de valor.

**(d) Temperatura.** Dividiendo los logits de **todas** las cabezas por $T$:

| $T$ | 0.5 | 1.0 | 1.25 | 1.5 | 2.0 | 3.0 | 5.0 | 10 |
|---|---|---|---|---|---|---|---|---|
| exactitud | 0.998 | 1.000 | 0.999 | 0.936 | 0.730 | 0.670 | 0.673 | 0.654 |

Enfriar no cuesta nada; calentar rompe la regla entre $1.25$ y $2$ y cae a una meseta
$\approx0.65$ (predecir «muerta»). Es la lectura de la Proposición 1: la regla vive en el
vértice $T\to0$, y el modelo entrenado ya está ahí.

**(e) Ablación por anulación (causal, no correlacional).** Anulando la salida de las 17
cabezas de recolección distintas, la exactitud cae a **0.54** (por debajo de predecir
«muerta»); anulando 17 cabezas al azar entre las otras 79, queda en 0.92–0.99 (tres
sorteos). Por desplazamiento, anular sus cabezas cuesta entre 0 y 14 % —hay rutas
redundantes: los desplazamientos pasados llegan también por el lado de la entrada—.

**(f) Temperatura de fusión por cabeza, y el teorema (`coq/theories/SoftmaxGatherMargin.v`,
6 `Qed`, WASM).** Para una cabeza cuyo objetivo gana por brecha $\Delta$ a $m$ rivales:
$w_t\ge1/(1+m e^{-\Delta/T})$ (`gather_weight_lower_bound`); enfriar nunca reduce $w_t$
(`cooling_never_hurts`); $w_t\ge\tfrac12$ hasta $T_m=\Delta/\ln m$ (`melting_temperature`);
la salida es una copia salvo $(1-w_t)D$ (`copy_error_bound`). Medido en celdas interiores
(sin envoltura toroidal), $T_m$ mediana por cabeza: L1H4 1.25, L3H5 1.45, L8H6 1.46, L6H5
1.49, L2H2 1.57, L8H7 1.61, L8H5 1.62, L3H4 1.66, L3H2 2.00, L2H7 2.23, L8H3 2.28
($m_{\text{ef}}$ 1.4–6.3 rivales al nivel del segundo). **Es la ventana del colapso**:
0.999 en $T=1.25$ (nadie fundió), 0.936 en $1.5$ (las tres más débiles fundieron), 0.730 en
$2.0$ (todas menos el centro), meseta desde $3$. Teorema → predicción → curva medida, con
la brecha $\Delta$ leída de los pesos, sin parámetro libre.

**(g) La frontera toroidal — resuelta a medias, y con una lección estructural.** Las
cabezas de recolección son cabezas de **desplazamiento de secuencia** fijo: el histograma
del índice atendido menos el índice alineado da un solo valor en $\ge96\,\%$ de las
celdas ($0$, $\pm1$, $\pm31$, $32$, $33$, $63$) y un segundo pico en las ~3 % de celdas del
borde. Consecuencia: el **envolvimiento por columnas es gratis** —en la grilla aplanada
los desplazamientos $\pm31$ y $\pm33$ *son* los vecinos envueltos de columna de otros
desplazamientos—, y el **envolvimiento por filas** necesita la familia $\pm992$, que sólo
algunas cabezas cubren débilmente. Cobertura medida (peso $>0.3$ por alguna cabeza, una
grilla): 784/1024 celdas con los 8 vecinos toroidales cubiertos; los fallos se concentran
en las filas 0 y 31 (64 de 240). Como la exactitud es 100 % también ahí, el resto llega
por rutas blandas (pesos $<0.3$ repartidos, o de dos saltos), no identificadas. **Lección
para la Def. 1**: como la regla es totalística, a una cabeza no le hace falta ser «el
vecino $(0,-1)$»: basta que el **multiconjunto** recogido sea el correcto celda por celda
— y eso es exactamente lo que SGD explota (la misma cabeza recoge $(0,-1)$ en el interior
y otro vecino envuelto en el borde). Coherente con los errores raros de borde que el
propio paper de LifeGPT reporta («struggled to understand the toroidal grid topology»).
`toroidal_coverage` en el script; test asociado.

**(h) Ablación de los MLP.** Anular los 12 MLP: 0.675 (meseta); cada uno solo: ≥0.976
(ninguno es necesario); mitades: 0.84 / 0.76. La regla vive en los MLP **colectiva y
redundantemente**; la atención sola (sin MLP) no computa la regla — coherente con que
«nace con 3» no es lineal en el conteo.

**(i) Respuesta de fluctuación-disipación y el tercer régimen
(`coq/theories/NearHardHeadCovarianceBound.v`, 8 `Qed`).** Por cabeza, en consultas de
salida: $\mathrm{Cov}_w(v,k)$ ($64\times64$). Cota mecanizada
$|\mathrm{Cov}|\le(1-w_t)(2-w_t)D_vD_k\le2(1-w_t)D_vD_k$ (exacta en $w_t=1$: masa
puntual); medida: cociente máximo 0.347 sobre las 96 cabezas; las de recolección más duras
($1-w_{\max}\approx0.02$–$0.04$) tienen $|\mathrm{Cov}|_F\approx1.5$ contra 7–20 las
blandas; parte simétrica **indefinida** (autovalores $+3.4$ / $-3.5$ en promedio). **Versión vectorial ⊢** (`NearHardHeadCovarianceBoundVec.v`): toda contracción
$x^\top\mathrm{Cov}\,y$ con $\|x\|,\|y\|\le1$ obedece la cota escalar (bilinealidad +
Cauchy–Schwarz de `BendixsonGeneralDim.v`), o sea la norma de operador de la covarianza.
Lectura
para Obs. 10/11: el campo posicional no es saciado ni reforzado — un tercer régimen, sin
signo y con magnitud acotada por la dureza. Es el **primer dato de un sistema real** sobre
la cláusula difícil de la estabilidad rápida (campo libre): en LifeGPT el campo libre no es «libre», es
posicional, y su Jacobiano de consulta está acotado por $(1-w_t)$.

**(j) El signo del MLP (P1.4, medido, no en el paper).** Jacobiano del sub-mapa por
token $h\mapsto h+\mathrm{FF}(\mathrm{LN}(h))$ en tokens de salida, 16 celdas, por capa:
radio espectral medio $1.08$–$1.29$ en las capas 0–10 y $1.69$ en la última (máximos hasta
$2.3$); parte simétrica de $J-I$ **indefinida** en todas ($+0.2$…$+2.2$ / $-0.4$…$-1.7$).
Es decir: la atención (recolección casi dura) es **neutra** ($|\lambda|\approx1$, campo
ciego al contenido) y la no linealidad que carga la regla es **expansiva** en algunas
direcciones en las 12 capas. Lectura en el vocabulario del paper, con cautela: la regla se
computa por **expansión** —empujar el estado fuera del centro indeciso hacia un vértice—,
que es la firma del repulsor de Obs. 7/8 usada como decisión, no como patología. Cautela:
es el radio espectral del sub-mapa a lo largo de la trayectoria, no un repulsor en un
punto fijo; y LN acota la expansión acumulada. No integrado al paper (P1.4 del plan pide
más: composición de las 12 capas, y separar expansión útil de ruido).

**(k) La bola de Obs. 8 (P1.5, medido).** Por cabeza, sobre las 1024 celdas de entrada:
ajuste escalar $V\approx cC$ (la línea atada de Obs. 10): $R^2\le0.08$ en las 96 cabezas
—**ninguna** está en la bola de Obs. 8—; ajuste lineal general $V\approx AC$: $R^2\ge0.9$
en 94/96 (mediana 0.995), porque claves y valores son imágenes lineales del mismo estado
oculto, de rango bajo en las celdas. Es decir, las cabezas viven en la familia $V=AC$ con
$A$ **no escalar**: por Obs. 10 no son gradiente, y como la atención es posicional, tampoco
importa — el Jacobiano de consulta está acotado por $(1-w_t)$ (i). Tabla de apuestas, fila
Obs. 8: «premisa ausente».

## 3. Lectura

**LifeGPT realiza la Definición 1 nueve veces, no una.** Cada cabeza de recolección es
una instancia con $R=1$ región efectiva y $T\approx0$; la regla totalística (nace con 3,
sobrevive con 2–3) **no** está en la atención: está en el MLP que combina los nueve
valores recogidos. La construcción de la Proposición 1 (una cabeza, claves = las $2^9$
configuraciones, la regla como *lookup*) es correcta y exacta, pero **no es lo que el
descenso de gradiente encuentra**: SGD factoriza «vecindario» (atención posicional) y
«regla» (MLP). Es un resultado de la escalera de ablación desde arriba: el componente
arquitectónico que carga la regla es el MLP; la atención carga el vecindario.

Contraste con la frase actual del paper: «modelos entrenados, sin enunciado de
equivalencia» — cierto, pero el enunciado que sí se cumple es más interesante que el que
falta: la equivalencia es **por cabeza y por región**, y el $T\to0$ es medido.

**Causa raíz, mecanizada (`coq/theories/ContentBlindHeadCannotComputeLife.v`, 8
resultados).** La Prop. 1 supone un codificador $\phi$ que pone la configuración entera en
la consulta; un *decoder* no lo tiene, así que debe ensamblarla (recolección). Y la
recolección ciega al contenido es **afín** en los estados (`content_blind_head_is_affine`,
también para sumas de cabezas), mientras la regla no es afín en el conteo
(`life_birth_not_affine`: 0, 1, 0 en 2, 3, 4). Luego «vecindario en la atención, regla en el
MLP» no es un accidente de entrenamiento: es la única factorización disponible para un
*decoder* con cabezas ciegas al contenido. Lo medido (independencia del contenido; MLPs
anulados → 0.675) es la instancia del teorema. Y la cabeza *dependiente* del contenido tampoco (`SingleSoftmaxHeadCannotComputeLife.v`):
con claves/valores por estado la salida es la función de Möbius
$g(n)=(n\alpha v_1+(8-n)\beta v_0)/(n\alpha+(8-n)\beta)$, monótona en $n$; $0,1,0$ no lo es.
Ninguna cabeza sola es la Vida salvo que la consulta traiga la configuración (el $\phi$ de
la Prop. 1).

## 4. Segundo y tercer orden

- **Prop. 1 ↔ Gilpin ↔ LifeGPT.** El paper contrasta reducir a convolución (Gilpin) con
  reducir a atención (Prop. 1). LifeGPT es un tercer objeto: atención **posicional casi
  dura** = convolución de un tap por cabeza; la suma de los taps es la convolución, y la
  no linealidad de la regla va aparte. Es la reducción de Gilpin *implementada con*
  atención, no la de la Prop. 1 — y el paper puede decirlo con datos.
- **Apéndice F / Prop. 21 (redondeo a $T>0$).** La meseta de $T$ hasta $1.25$ es el margen
  de redondeo: el modelo no sólo está en el vértice, tiene holgura. Medible por cabeza
  (margen de logits), no hecho aquí.
- **P2 de un jugador.** Con pesos públicos y un *forward* de 8 s en CPU, las apuestas de
  §5 sobre $c_V$ y la Observación 8 son ahora experimentos de una tarde sobre LifeGPT, no
  sobre nanoGPT: ya hay un sistema real, entrenado por terceros, en el que $V_i$ y $C_i$
  se pueden leer cabeza por cabeza. Nada de eso se hizo hoy.
- **Lo que NO se afirma**: nada sobre dos jugadores (LifeGPT es un jugador); nada sobre
  el juego lento (los pesos están congelados); la independencia del contenido es sobre 3
  grillas aleatorias, no un teorema.

## 5. Integración al paper (propuesta; una frase aplicada)

- **§2.3, frase de LifeGPT** (*replace*): de «modelos entrenados, sin enunciado de
  equivalencia» a: entrenados, y en el que se puede **medir** qué equivalencia realizan —
  nueve cabezas posicionales casi duras (una región de Moore cada una, masa 0.8–0.99,
  independientes del estado, repartidas por la máscara causal) y la regla en el MLP; la
  regla sobrevive a enfriar la atención y muere al calentarla ($T\ge2$). **Aplicada.**
- **§5, tabla de apuestas**: fila nueva — «un AC es el límite $T\to0$ de la atención»
  medido sobre un sistema externo: enfriar no daña, calentar rompe. **Aplicada.**
- **Apéndice F**: un párrafo opcional con la tabla de temperatura y el mapa de cabezas.
  No aplicado (pide visto bueno: es un apéndice cerrado).

## 6. Bitácora

- `pip install x-transformers==1.27.21` en el venv (la versión del `LifeGPT_env.yml`);
  `load_state_dict` estricto: «All keys matched».
- Exactitud autoregresiva 1024/1024 en una grilla de densidad 0.3 (75 s en CPU);
  *teacher-forced* 1.000 sobre 3 grillas (8 s por *forward*).
- Tests: 5/5 con el checkpoint; 1 salteado sin él; guardas verdes.
- El clon de LifeGPT (809 MB) vive fuera del repo (`LIFEGPT_DIR`); no se versiona.
