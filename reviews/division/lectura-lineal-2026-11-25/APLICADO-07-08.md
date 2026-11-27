# Aplicado: tramos 07 y 08 (paper.md, Apéndice K.8 a K.13)

Aplicador de `07-K8-K12.md` y `08-K13.md`, 2026-11-26. Texto: de «### K.8» hasta antes de «### K.14».
Cada hallazgo se buscó por su texto y se verificó antes de editar. Se abrieron K.18, K.21, la
Proposición 11, la Proposición 13 (E.3), la Proposición 14, el Corolario 1, la Proposición 23(iii),
las filas de O de las Proposiciones 7, 8, 13, 24, 25 y de la Observación 6, y en Coq las cabeceras y
los enunciados de `PursuitMarginBridge.v`, `BendixsonBoundOptimalGauge.v`, `DelaySignAxis.v` (que ya
trae, sin commit, `own_delay_destabilizes`) y `SatiatedDelayedCouplingLQ.v`.

**Cuenta**: 45 aplicados, 3 aplicados en parte (su resto, rechazado o diferido abajo), 2 diferidos
fuera del paper.

## Las tres altas

**07-A1, Observación 6.** Verificada. `observacion6_contraction` prueba que $A$ no se identifica.
El régimen depende de $J=H+G\,D_\theta\tilde x^*$, y $\{GD\}$ son las matrices con columnas en la imagen
de $G$. Con $m_P=m_E=1$ y el bloque de $E$ nulo, $J$ es triangular en toda completación. El enunciado
baja a «$A$ —y por tanto $B_A$— es no identificable», y suma «si además $G$ tiene rango $m$, … el
régimen tampoco se identifica». El contraejemplo va en un párrafo después del enunciado. La $g$ de
§3.2 se quita («cambiar la pendiente de $u$ en $v_0$»): chocaba con $G$ en el mismo enunciado. «Para todo
$K$» antes de definir $K$ sale. En el cuerpo no hay otra afirmación sobre el régimen (grep de «no
identificable», «en reposo»).

**07-A2, la Reina Roja escalar como origen del signo.** Verificada: el Jacobiano del par es
$\bigl(\begin{smallmatrix}-f'&f'\\-g'&g'\end{smallmatrix}\bigr)$, determinante nulo, espectro real, producto
cruzado negativo para toda razón; `PursuitMarginBridge.v` lo dice. «De dónde sale el signo» cierra
ahora en «lo da la persecución, no la Reina Roja escalar. Y no alcanza: … espectro real». «El mismo
patrón, dos escalas» se parte: la escalar es una pendiente, y su lectura como autovalor real que cruza
$1$ se ata al caso bilateral ($a=1$).

**08-A1, «con potencial, el retardo sólo enlentece».** Verificada a mano: $\lambda^2-\lambda+a$, estable
syss $0<a<1$; sin retardo, $0<a<2$. El caso $1<a<2$ ya está mecanizado (`own_delay_destabilizes`). El
título pasa a «Retardo en la observación del otro», el párrafo dice qué lectura se retarda y nombra el
contraejemplo del retardo propio. «Un canal» pasa a lo que `SatiatedDelayedCouplingLQ.v` es: el modo de
volteo de dos jugadores simétricos. «Produce Hopf» → «puede hacerlo». El puntero de la Proposición 25
sigue el título nuevo.

## Tramo 07 (K.8–K.12)

| Hallazgo | Decisión | Razón | Antes → después |
|---|---|---|---|
| A1 Observación 6 | aplicado | arriba | «$A$ —y por tanto $B_A$ y el régimen Reina Roja— es no identificable» → «$A$ —y por tanto $B_A$— … Si además $G$ tiene rango $m$ … el **régimen** tampoco»; +4 frases de contraejemplo |
| A2 origen del signo | aplicado | arriba | «Eso da contenido a la Reina Roja escalar como **origen** del signo» → «El signo … lo da la persecución, no la Reina Roja escalar. Y no alcanza» |
| A3 Proposición 7(iii-bis) | aplicado | K.18 prueba el mínimo sólo con $bc>0$; con uno de $b,c$ nulo el ínfimo no se alcanza. El retardo es de la capa rápida, sobre otros bloques | «en $m=2$ el mínimo se alcanza y, cuando $bc>0$» → «En $m=2$, cuando $bc>0$, el mínimo se alcanza»; la frase del retardo sale del enunciado y va, con «del **otro**», al final de la «Lectura de juego» |
| A4 «$m=2$ caos imposible» | aplicado | la Proposición 13 es sobre la ecuación lenta; E.3 ya dice que el iterado puede ser caótico | «el juego en su forma más rica» → «la ecuación lenta …; el iterado de pasos finitos no está cubierto» |
| A5 fila de K.12 | aplicado | la Proposición 24 escribe $\langle C\rangle_w$ | $\langle e\rangle_w$, $g^\top W_{qv}g$ → $\langle C\rangle_w$ |
| A6 «descenso de gradiente» | aplicado | contradice «no era la estructura de gradiente sino la disipación» | «es un descenso de gradiente» → «desciende … su función de Lyapunov y su potencial sólo en la rama saciada» |
| A7 dos celdas de K.10 | aplicado | | «ninguna» → $\lvert\alpha\beta\rvert<1$ (con `\lvert`: la barra vertical rompía la tabla); «(en tiempo continuo)» |
| A8 «dos hipótesis geométricas» | aplicado | la bola en el casco ya da la generación afín y $R\ge d+1$; la rama es de la Observación 11, no de la 10 | «dos hipótesis geométricas» → «coercividad y $W_q$ invertible», en el párrafo y las dos filas |
| A9 Corolario 2 | aplicado | $M$ no es normal; $\det(I-M)=\Delta_{\text{fast}}$ | «que diverge como $(1-\rho)^{-1}$» → «$1/\sigma_{\min}(I-M)$, que aquí diverge como $(1-\rho)^{-1}$ porque $\det(I-M)=\Delta_{\text{fast}}$» |
| A10 Proposición 23(iii) | aplicado | el enunciado pide $d\ge2$ | «con reglas factorizadas» → «… y $d\ge2$» |
| A11 «refutadas sin *weight decay*» | aplicado | K.4: la Lipschitz no se repara | «sin *weight decay*, la acotación … y la Lipschitz» → «la acotación … sin *weight decay*, y la Lipschitz global con o sin él» |
| A12 «los unos de la diagonal» | aplicado | verificado: $J_{PP}=1+(\alpha-1)\beta/\Delta=(1-\beta)/\Delta$ | +1 frase |
| A13 `k11_protocol.py` sin artefacto | diferido | fuera del paper | — |
| A14 símbolos | aplicado en parte | $g$ de la Observación 6 quitada; $K$ antes de definirse quitada; $\beta=s^k$ → «la temperatura inversa $s^k$». $D$ del Corolario 7, $f,g$ de K.8 y $n$ de la extensión vectorial quedan: ligados en su párrafo | — |
| C1 Reina Roja en el plano meta/continuación | aplicado | «lado $S$» contradecía la Observación 5; «baja-meta» con $\gamma>1$ es cautiva ($\mathcal L<0$); el Corolario 1 pide $a=1$ | «baja-meta y **continúa**» → «**continúa** con margen nulo … la libertad-de-meta no tiene lectura ahí»; «baja-meta y sin continuación» → «cautiva en la meta y, en el caso bilateral, no continúa» |
| C2 «la libertad de las formas» | aplicado | | → «la estabilidad de la capa rápida» |
| C3 puntero de la multiestabilidad | aplicado | | «(Observación 6)» → «(la Observación 6 y la Proposición 10 lo suponen)» |
| G1 $\Delta_{\text{fast}}$ dos veces, «discriminante» | aplicado | no es un discriminante; hogar: la segunda definición | −1 cláusula; −«(se separan ambos casos en la demostración)» |
| G2 Nash reducido tres veces | aplicado | hogar: Proposición 9(vi) y 6(iii) | −52 palabras |
| G3 cadencia | aplicado | partido en «La Reina Roja escalar de §3.1 es una pendiente» | 0 |
| F1 Carse | aplicado | | «el juego infinito de Carse (1986)» |

## Tramo 08 (K.13)

| Hallazgo | Decisión | Razón | Antes → después |
|---|---|---|---|
| A1 retardo propio | aplicado | arriba | título, primer párrafo y «Un canal» reescritos |
| A2 «$V=C$ nunca atractor» | aplicado | con $W_q=-I$ es la rama saciada | «Con $V=C$» → «Con $V=C$ y $W_q=I$ … con $W_q$ general el signo lo pone $W_q$»; fila «$V=C$, $W_q=I$»; celda del estado «con $W_q=I$» |
| A3 coercividad «necesaria de la existencia» | aplicado | el `.v` da interior relativo; $C_\pm=(\pm1,0)$ tiene una recta de equilibrios (verificado) | → «necesaria para la existencia **y la unicidad**», con el contraejemplo |
| A4 «(vi) dice que acá el giro se amortigua» | aplicado | (vi) excluye ciclos sólo en el canal escalar | +2 frases; celda de la tabla: «sin ciclos en el canal escalar (teorema), amortiguada en todo lo medido» |
| A5 $\gamma$ como respuesta del equilibrio conjunto | aplicado | identificación de la Observación 25 | → «la de la curva de reacción del entorno …» |
| A6 «persecución-huida, la contraparte … rotacional» | aplicado en parte | el signo es necesario, no suficiente; el par de K.8 lo tiene con espectro real | → «el signo que en dimensión dos toda rotación pide, necesario y no suficiente …», «puede desestabilizar». El renombre de la Proposición 25(v), rechazado: abajo |
| A7 «viola esa condición (4/24)» | aplicado | 4 cumplen, 20 violan (registro 05-06, artefacto) | → «viola la forma por bloques en 20 de 24 instancias y la cumple en 4» |
| A8 la parametrización sin paso | aplicado | la cabeza iterada es el mapa, que pide el umbral de (i); la factorización pide $W_q$ invertible | párrafo propio, +1 frase |
| A9 «exactamente cuando … disco unidad» | aplicado | en el círculo decide el resto | → «localmente exponencialmente estable si … abierto, e inestable si sale» |
| A10 fila de la Observación 9 | aplicado | | «$R$ general, $d=1$» |
| A11 generación afín aparte | aplicado | clase de 07-A8 | Proposición 24 y Observación 11: «lo que ya obliga a que $\{C_i\}$ genere afinmente»; «bajo la misma admisibilidad y $W_q$ invertible» |
| A12 copia lenta sin «tiempo continuo» | aplicado | la celda de 4140 salió en G1; la Lectura de la Proposición 24 lo lleva | +3 palabras |
| A13 $r_A$ «va de … a …» | aplicado | son dos máximos en dos unidades; instancias de la rama saciada de dos jugadores (K.4) | → «llega a $9.6\cdot10^{-3}$ en las unidades de partida y a $2.7\cdot10^{-11}$ en las unidades $\mathcal P^{1/2}$» |
| A14 «mismo signo (mecanizado)» | aplicado | el `.v` pide ganancias iguales | +1 frase: el cambio de unidades diagonal no está mecanizado |
| A15 bancos de conectoma en el Material suplementario | diferido | lista fuera del tramo: tramo 11 | — |
| A16 rama $V_+>V_-$ | aplicado | sólo su caso $V_++V_-=0$ | «en su caso de canal lineal, $V_++V_-=0$» |
| A17 «dócil a dos, salvaje a tres» | aplicado | K.12 cuenta reglas; aquí, regiones | → «un umbral de la misma forma … sobre otro número» |
| A18 «muro espectral» | aplicado | verificado: la Proposición 14(iv) no habla de muro, y la frase no aparece en otro lugar | cortado el puntero |
| A19 Observación 19, $\Delta=W_{cv}C$ | aplicado | la Proposición 24 cubre sólo mientras el lazo quede en el cono | reescrita la cláusula |
| A20 $H_{pe}^2$ con bloques matriciales | aplicado | | «con un estado por jugador», + la forma general |
| A21 «la razón», «16 corridos» | aplicado | `test_connectome_tc_probe.py` sólo lo nombra en un docstring | razón definida, con $f$ antes de usarse; «16 corridas», «las 8 asentadas» |
| A22 símbolos | aplicado en parte | $w^P_e,w^E_p$ definidos; $\tau\to\beta$ (pendiente del registro 05-06). Diferidos: abajo | — |
| C1 «convergencia global» | aplicado | 25(ii) da el conjunto de equilibrios | título de (ii), la fila de K.12 y la de K.13 |
| C2 la fila «Multiplicidad» | aplicado | | «(su caso $V=C$)» |
| C3 | aplicado | dentro de A13 | — |
| G1 celda «Estado» | aplicado | cada pieza tiene hogar (K.12, K.4, Proposiciones 24 y 25, fila de la 25 en la misma tabla) | 120 → 55 palabras |
| G2 verificación numérica de la Observación 16 | aplicado | historia del proceso; ⊢ en $n$ general; el guion está en el Material suplementario | −1 frase |
| G3 cadencia | aplicado | partidos en «Parametrizar el lazo» y «El margen no es una hipótesis» | 0 |
| F1 el filo en la Proposición 22 | aplicado | multiplicador $1$ en la frontera: la forma se anula y $J_\perp=I-\eta T_{op}$ | «en la frontera es neutro» → «el modo transversal tiene multiplicador $1$, el filo de la libertad-de-continuación (Definición 5)…» |

## Pendientes de otros registros que eran de este tramo

| Pendiente | Decisión |
|---|---|
| 05-A7 / 05-06: $\tau\to\beta$ en la tasa de la copia lenta de K.13 | aplicado |
| 06-A1: «$W_v$ singular» | sin instancias en K.8–K.13; las dos menciones dicen «$W_v$ inyectiva», que es lo correcto |

## Rechazados

- 08-A6, renombrar «persecución–huida» en la Proposición 25(v) y su Lectura a «encuentro
  anti-recíproco»: los dos son juegos de persecución, y el texto nombra cada vez su matriz ($c=-1$, o el
  par de K.8). El defecto era la inferencia signo → rotación, corregida donde nacía (K.8 y el retardo).
- 07-A14, $D$ del Corolario 7 y $f,g$ de K.8: ligados dentro de su enunciado o párrafo.

## Pendientes para otros tramos y la sesión principal

- **Apéndice O (tramo 11)**:
  - Observación 6: agregar «el régimen, sólo con $G$ de rango $m$ (prosa); con rango menor puede
    identificarse (contraejemplo en prosa, K.11)». Sin bajar ⊢: el enunciado bajó a lo que el `.v` prueba.
  - Proposición 7: el enunciado ya no dice que el mínimo se alcance fuera de $bc>0$; la fila puede
    citar `pursuit_gauge_kills_the_cross_term` para $bc<0$.
  - Proposición 25: «convergencia global al conjunto de equilibrios».
  - Retardo: citar `own_delay_destabilizes` (`DelaySignAxis.v`) para el retardo propio.
  - Material suplementario: `analysis/bank_pairs_probe.py` → `artifacts/bank_pairs_probe.json`
    (08-A15).
- **K.18 (tramo 09)**: la demostración de (iii-bis) trata sólo $bc>0$; una frase para $bc<0$
  ($t^2=-c/b$ anula el cruzado, cota $\max(a,d)$) la alinearía con el `.v`.
- **Proposición 13 (tramo 10)**: el título dice «a $m=2$» y prueba sobre la ecuación lenta (07-A4).
- **Apéndice A, línea ~1292** (tramo 03): «su discriminante» para $\Delta_{\text{fast}}$ → «su medida de
  estabilidad».
- **Símbolos diferidos** (renombrar pide tocar enunciado, demostración y fila de O): $\bar g_X$ centroide
  de la Proposición 25 contra $\bar g$ campo lento; $N$ matriz QK de $E$ (Proposición 25) y $N=R+2$
  (Proposición 22) contra $N=W_qp$; $\mu$ local en la prueba de 24(iii); $R+1$ regiones en la 22; $h$ de
  25(v) contra $h=F-x$; $K$ bola de la Observación 19; $e_j$ base canónica en la prueba de 24(iii).
- **Sesión principal**:
  - `analysis/counts.py`: el conteo de líneas de Coq (63847 en el paper, 63888 en el árbol) cambió por
    las ediciones sin commit en `coq/theories/` (`DelaySignAxis.v` y otros). Es lo único que falla.
  - `DelaySignAxis.v`, cabecera ítem 3: «pursuit-flight, the rotational Red Queen of Definicion 9» repite
    el defecto de 08-A6; propuesta: «opposite sign, necessary and not sufficient for rotation in 2x2».
  - `analysis/k11_protocol.py` debe escribir `artifacts/k11_protocol.json`, con una prueba que lea 447,
    441/2/4 (07-A13).
  - `analysis/delay_sign_axis_sweep.py` y su JSON sin seguir en git (08-A15).
  - `tests/test_connectome_tc_probe.py`, docstring «16 corridos» → «16 corridas».

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 352 pasan, 2 fallan. Las
dos son el conteo de líneas de Coq (`test_coq_line_count_in_paper_matches_theories`,
`test_paper_coq_counts_match_the_tree`), por archivos `.v` editados fuera de este tramo. En el camino
rompió y se arregló en el texto la tabla de K.10 (el `|` de $|\alpha\beta|$, ahora `\lvert`). Los techos
de ruido, de cadencia y de autodescripción pasan; ninguno se subió. Una auditoría de pérdida por frases
(`analysis/loss_audit.py`, ventana 5) contra la copia previa lista siete fragmentos, todos cortes o
reescrituras decididos arriba.
