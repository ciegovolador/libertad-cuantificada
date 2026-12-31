# Tramo 02 — la continuación y el cierre (paper.md, líneas 491–1233)

Lector 02 de la lectura lineal del 2026-11-25. Leí las líneas 491–1233 en orden, en siete bloques con
`Read`, después del libro mayor y de los hallazgos del tramo 01. Para verificar abrí la Proposición 7
(línea 3703), la Proposición 8 (3764), el Teorema 1 (3666), la Proposición 24 (4169), la Proposición 25
(4275), la Observación 8 (4505), la Observación 14 (6047), K.6 «La regla nula» (3583–3602), el retardo
de K.13 (4670–4700), la fila de la Observación 25 en el Apéndice O (6364) y M (6280–6290). Leí enteros
`coq/theories/GoalFreedomMeetsContinuation.v` y `coq/theories/SusceptibilityRotationBracket.v`, la
cabecera de `BendixsonGeneralDim.v`, la función `susceptibility` de `analysis/delay_general_softmax.py`
y las secciones `susceptibility`, `susceptibility_bracket` y `multistability` de
`artifacts/delay_general_softmax.json`. Las cuentas con numpy de abajo son mías, no pruebas.

**Cuenta**: 1 alta, 7 medias, 13 bajas. Las clases, al final.

---

## 0. La Observación 25, exactamente (pedido del tramo 01)

**Qué dice el enunciado (líneas 742–754).** Tres cosas. (a) Con monotonía fuerte entre los dos
equilibrios, $m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$, y la susceptibilidad es a lo sumo $1/m_G$.
(b) Con $|\lambda|_{\text{lenta}}=1-\eta m_G$, **llamado** «el multiplicador del modo de continuación más
lento», $(1-|\lambda|_{\text{lenta}})\lVert x_1-x_2\rVert\le\eta\lVert f\rVert$, y «más margen obliga a menos
$\gamma$». (c) En el punto fijo, con $DG=S+A$: Pitágoras en un modo lento, el corchete
$1/\sqrt{1+r^2}\le\gamma_{\max}m_G\le1$, la cota alcanzada syss $A$ anula un modo lento, y «ahí
$\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$ es una igualdad».

**Qué prueba Coq.** (a) es `susceptibility_bounded_by_monotonicity`: correcto, Cauchy-Schwarz.
(b) es `freedom_product_is_the_step`, que toma `rho = 1 - eta * mu` como **hipótesis**: es (a)
multiplicada por $\eta^2$. Ningún archivo dice que ese `rho` sea un radio espectral. (c) es
`SusceptibilityRotationBracket.v`: `srb_lower`, `srb_slow_mode_pythagoras`,
`srb_equality_iff_rotation_vanishes_on_slow_mode`, todo correcto. `srb_step_multiplier` prueba que, si
$Sv=m_Gv$ y $Av=0$, $v$ es autovector de $I-\eta DG$ con multiplicador $1-\eta m_G$. Es **un**
multiplicador, no el más lento: el archivo no compara con los demás autovalores.

**Qué es falso.** El margen verdadero es $1-\rho(I-\eta DG)$. Dos contraejemplos, verificados con numpy,
$\eta=0{,}1$:

- $DG=\begin{pmatrix}1&1{,}5\\0&1\end{pmatrix}$ (el del tramo 01). $m_G=0{,}25$, $\gamma_{\max}=2$, $\rho=0{,}9$.
  El producto vale $2\eta$. Ningún modo lento tiene $Av=0$.
- $DG=\mathrm{diag}\Bigl(1,\begin{pmatrix}1&2\\-2&1\end{pmatrix}\Bigr)$. $A$ anula el modo lento $e_1$, la cota
  satura ($\gamma_{\max}m_G=1$), pero $\rho=0{,}922>1-\eta m_G=0{,}9$. El producto vale $0{,}78\,\eta$: la
  «igualdad» de (c) falla, porque el modo rotante es más lento que el modo lento de $S$.

**Qué es verdadero, y está a un paso de Coq.** Para todo autovalor $\mu$ de $DG$,
$\rho(I-\eta DG)\ge|1-\eta\mu|\ge1-\eta\,\mathrm{Re}\,\mu$. Con $\kappa_G:=\min\mathrm{Re}\,\mathrm{spec}(DG)$:
$$\gamma_{\max}\bigl(1-\rho(I-\eta DG)\bigr)\le\eta\,\kappa_G/m_G,\qquad \kappa_G\ge m_G\ \text{(Bendixson)}.$$
Si $A$ anula un modo lento, $1-\eta m_G$ es multiplicador (`srb_step_multiplier`), así que
$\rho\ge1-\eta m_G$ y el producto es $\le\eta$ **para todo $\eta>0$**. Es igualdad si además $DG$ es
simétrica y $\eta\lambda_{\max}(DG)\le1$. Sin $Av=0$ el producto puede pasar de $\eta$ (primer ejemplo).

**En las 24 instancias** vale numéricamente. `susceptibility` mide `rho_slow` como la mayor parte real
del espectro de $J$, y $\eta/(1-\rho_{\text{slow}})$ coincide con $1/m_G$ a $4\cdot10^{-4}$. Con $r<0{,}1$ la
rotación casi no toca el modo lento. Pero $r>0$ en las 24: el teorema exacto ($Av=0$) no las cubre.

**Frases que lo sobredicen, en todo el proyecto** (para la pasada de corrección):

| Línea | Texto | Qué sobredice |
|---|---|---|
| paper 26–27 | «En todo juego monótono, con paso chico, … $\gamma(1-\lvert\lambda\rvert)\le\eta$» | sin «fuertemente», sin $Av=0$; ver tramo 01, A1 |
| paper 335 | «el corrimiento del equilibrio … **es** la curva de reacción» | la identificación (A2 abajo) |
| paper 746–748 | «$\lvert\lambda\rvert_{\text{lenta}}=1-\eta m_G$ el multiplicador del modo … más lento» | nombre que afirma |
| paper 748 | «más margen obliga a menos $\gamma$» | sólo con $Av=0$, y es susceptibilidad, no $\gamma$ |
| paper 749 | «En el punto fijo la cota es exacta en los dos sentidos» | sin decir cuáles |
| paper 753–754 | «ahí $\gamma_{\max}(1-\lvert\lambda\rvert_{\text{lenta}})=\eta$ es una igualdad» | falla con modo rotante más lento |
| paper 1067–1068 | «En todo juego monótono quedan atados (Observación 25)» | A3 abajo |
| paper 6283–6286 | «la susceptibilidad … —la pendiente de la curva de reacción medida, §3.2— satura» | identificación y «satura» |
| paper 6364 (O) | «y ahí el multiplicador es $1-\eta m_G$ (`srb_step_multiplier`)» | «el» por «un» |
| `GoalFreedomMeetsContinuation.v` 10, 15, 25, 70 | «gamma_max * (1 - \|lambda\|_slow) = eta», «the multiplier of the slowest» | igual |
| `SusceptibilityRotationBracket.v` 21–22 | «chi * (1 - (1 - eta mu)) = eta» | correcto como álgebra; no dice «más lento» |
| `sources/coq-verification-table.md` 178 | «$1/\mu=\eta/(1-\rho_{\text{lenta}})$» | igual que 746 |
| `analysis/delay_general_softmax.py` 815 | «for a symmetric Jacobian 1/mu = eta / (1 - rho_slow)» | **correcto**: dice «symmetric» |

El docstring del script es el único lugar que lleva la hipótesis. Se perdió al pasar al `.v` y al paper.

---

## 1. Errores

### A1 (alta) — líneas 742–754: Observación 25, el margen nombrado no es el margen

Cita: «$|\lambda|_{\text{lenta}}=1-\eta m_G$ el multiplicador del modo de continuación más lento».

Lo verificado está en §0. Corrección, la Observación 25 entera:

> **Observación 25 (el paso ata las dos libertades donde la rotación no toca el modo lento).** Sean $G$
> el campo de un juego, $x_1$ un equilibrio ($G(x_1)=0$) y $x_2$ el equilibrio bajo un empujón
> constante $f$ ($G(x_2)=f$), y supóngase $m_G\lVert x_1-x_2\rVert^2\le\langle G(x_1)-G(x_2),x_1-x_2\rangle$ con
> $m_G>0$. Entonces $m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$: la susceptibilidad del equilibrio conjunto,
> $\gamma_{\max}$, es a lo sumo $1/m_G$. En el punto fijo, sean $DG=S_G+A_G$, con $S_G$ simétrica y $A_G$
> antisimétrica, $m_G$ el menor autovalor de $S_G$ y $w$ un modo lento ($S_Gw=m_Gw$). Entonces
> $\lVert DG\,w\rVert^2=m_G^2\lVert w\rVert^2+\lVert A_Gw\rVert^2$, y $1/\sqrt{1+r_G^2}\le\gamma_{\max}m_G\le1$, con
> $r_G=\lVert A_Gw\rVert/(m_G\lVert w\rVert)$. La cota $1/m_G$ se alcanza syss $A_G$ anula un modo lento. Ahí,
> con paso $\eta>0$, $1-\eta m_G$ es un multiplicador de $I-\eta DG$; el margen de continuación,
> $1-\rho(I-\eta DG)$, no pasa de $\eta m_G$, y $\gamma_{\max}\bigl(1-\rho(I-\eta DG)\bigr)\le\eta$: más margen
> obliga a menos susceptibilidad. Es igualdad si $DG$ es simétrica y $\eta\lambda_{\max}(DG)\le1$. Si la
> rotación toca todo modo lento, el producto puede pasar del paso: con
> $DG=\begin{pmatrix}1&1{,}5\\0&1\end{pmatrix}$ vale $2\eta$. *(Verificación mecánica: Apéndice O.)*

Raíz y mecanización: el `.v` debe probar $\rho\ge1-\eta m_G$ desde `srb_step_multiplier`, con $\rho$ como
cota de todo módulo de autovalor (es la definición). Así `rho = 1 - eta * mu` deja de ser hipótesis. El
contraejemplo va dentro del archivo, para que podar «$A_Gw=0$» rompa la compilación (CLAUDE.md, «poner su
contraejemplo dentro del archivo»).

Por qué es la causa: el script decía «for a symmetric Jacobian»; el `.v` convirtió la condición en una
hipótesis con nombre, y el paper leyó el nombre. Corregir sólo el resumen deja la fuente diciendo lo mismo.

### A2 (media) — líneas 745–746 y 756–758: la susceptibilidad conjunta no es la pendiente de §3.2

Cita: «la susceptibilidad del equilibrio, la pendiente de la reacción medida en §3.2».

La pendiente de §3.2 es $u'(v)$: cuánto cambia el esfuerzo de la meta cuando la persona cambia el suyo.
$\gamma_{\max}$ es otra cosa: cuánto se mueve el estado **conjunto** por unidad de empujón al campo
**conjunto**. El artefacto lo separa. Con el empujón sobre la persona sola, la respuesta del entorno es
$\chi_E m_G\in[0{,}012;\,0{,}21]$; la del estado entero, $[0{,}043;\,0{,}994]$. Lo que satura en $1$ es el
empujón conjunto a lo largo del modo lento (`chi_slow_mode`). La cabecera del `.v` dice «a constant push
f on one player's field», y el cálculo que satura empuja a los dos.

Además $\gamma_{\max}\ge0$ es un cociente de normas: no puede ser negativa, y la libertad-de-meta con
$\gamma<0$ (§3.1, Corolario 1) no tiene análogo aquí.

Corrección de las líneas 756–758, entera:

> En las 24 instancias del juego saciado la linealización da $\gamma_{\max}m_G$ entre $0{,}9996$ y $1$, con
> $r_G<0{,}1$: la rotación casi no toca el modo lento, y el margen medido coincide con $\eta m_G$ a
> $4\cdot10^{-4}$. Lo que satura es el empujón a los dos jugadores a lo largo del modo lento. Si sólo la
> persona empuja, el entorno se mueve a lo sumo $0{,}21/m_G$: la pendiente de la reacción de §3.2 queda
> bien debajo de la cota. El $1{,}004$ de un empujón finito es el resto no lineal, y no contradice la
> cota, que usa la constante entre los dos equilibrios.

La corrección de la Observación 25 ya dice «susceptibilidad del equilibrio conjunto» en vez de «pendiente
de la reacción medida en §3.2».

Por qué es la causa: el mismo símbolo $\gamma$ nombra dos objetos (clase 4 del tramo 01), y el nombre
arrastra la medición escalar de §3.2 a una cantidad vectorial que ninguna definición le liga (C1 abajo).

### A3 (media) — líneas 1067–1072: §6.1, ítem 2, mezcla dos pares de ejes y extiende la Observación 25

Cita: «En todo juego monótono quedan atados (Observación 25)».

Tres defectos. «Monótono» sin «fuertemente» y sin la condición de rotación (§0). La Proposición 8 no
trata de $\gamma$ y $|\lambda|$: separa la Reina Roja escalar ($\gamma>1$) de la rotacional (Definición 9).
La Observación 14 separa $\gamma$ del signo de $\langle b^P,b^E\rangle$, tampoco de $|\lambda|$. El ítem
atribuye a esas dos la independencia de las dos libertades.

Corrección, ítem 2 entero:

> 2. **Dos ejes, no uno** (Corolario 1; Observaciones 23, 24 y 25). La Observación 23 muestra por qué
>    hacen falta los dos: la libertad-de-meta sola no distingue un entorno muerto de uno dominado. En el
>    instrumento se mueven juntas (Observación 24). En un juego fuertemente monótono cuya rotación no
>    toca el modo lento, el paso acota la susceptibilidad por el margen (Observación 25); si la rotación
>    toca todo modo lento, ese producto puede pasar del paso. Con $a=1$ y términos independientes, el
>    Corolario 1 da el caso opuesto: sobre $\gamma<0$, más ayuda compra libertad-de-meta y cuesta margen
>    de continuación. Aparte, el signo del acoplamiento y la Reina Roja escalar tampoco se implican
>    (Proposición 8; Observación 14, Apéndice M.3): el eje de signo es de orden y el de magnitud, métrico.

Por qué es la causa: el ítem se escribió como lista de etiquetas, y cada etiqueta perdió el objeto que
nombra. Clase: «reformulación que suelta una hipótesis» y «puntero que no lleva la afirmación».

### A4 (media) — líneas 1167–1168: la regla nula sin su condición de estabilidad rápida

Cita: «su única instancia es la regla nula con *weight decay*, donde la capa rápida es estable».

K.6 (líneas 3583–3602) dice lo contrario como regla general. Con $c_Pc_E>0$ hay un autovalor mayor que
$1$. Sólo con canales de valor cruzados opuestos puede ser rápido-estable. En 20 000 sorteos no lo es en
ninguno de los 14 249 con algún autovalor de $W_v^PW_v^E$ de parte real no negativa.

Corrección, la frase entera:

> Sin la reparación de §4.5, su única instancia es la regla nula con *weight decay*, y sólo donde los dos
> canales de valor cruzados se oponen, que es donde la capa rápida es estable en ella (Apéndice K.6).

Por qué es la causa: es la instancia exacta del error que la memoria registra («pass 14 called the null
rule a Theorem 1(i) instance without checking fast stability»). K.6 se corrigió; esta copia no.

### A5 (media) — líneas 899–900: la Proposición 24 no da la contracción uniforme que pide la Observación 26

Cita: «con canal de valor lineal la decide el cono disipativo (Proposición 24, Apéndice K.13)».

La Observación 26 supone que $f$ contrae a tasa $c_f<1$, uniforme en las reglas. La Proposición 24 da
estabilidad asintótica **global** con una función de Lyapunov, para **un** jugador, con $W_q$
invertible y regiones admisibles. Una función de Lyapunov no da una tasa de contracción en norma. Y en
el juego de reglas las regiones de cada jugador son el estado del otro, que se mueve.

Corrección, líneas 899–900, entera:

> La hipótesis que carga el peso es la contracción uniforme, la estabilidad rápida del Apéndice K.4.
> Para un jugador con canal de valor lineal, $W_q$ invertible y regiones admisibles, la Proposición 24
> decide si su equilibrio rápido es globalmente estable; la tasa uniforme que pide esta observación es
> más que eso. Fuera de ella la cota no vale.

Por qué es la causa: «la decide» cita la conclusión de un resultado vecino como si fuera la hipótesis de
éste. Misma clase que A4.

### A6 (baja) — línea 786: «criterio de estabilidad exacto»

Cita: «Esa escala tiene su propio criterio de estabilidad exacto (Teorema 1, Apéndice K.7)».

Es la clase A4 del tramo 01. El párrafo siguiente (789–795) pone bien la condición. Corrección, líneas
785–787:

> lenta, que la libertad-de-continuación de arriba no cubre. Esa escala tiene su propio criterio local de
> estabilidad, condicional a la estabilidad rápida (Teorema 1, Apéndice K.7), y su caso
> lineal-cuadrático se resuelve en forma cerrada (Proposición 9, Apéndice K.9).

### A7 (baja) — línea 996: el margen de retardo citado a la Proposición 7(i)

Cita: «salvo dentro del margen $r_S+r_A<1$ (…; Proposición 7(i), Apéndice K.18)».

La Proposición 7(i) son las cotas de Bendixson. El margen $r_S+r_A<1$ y su mecanización están en K.13
(líneas 4694–4700). Además la fila dice «con bloques simétricos … con $b_1b_2<0$ puede»: con $b_1b_2<0$
el bloque cruzado escalar no es simétrico. K.13 separa el caso escalar (signo) del general (simetría).

Corrección, el primer tramo de la celda «Afirmación»:

> **Retardo y signo** (Apéndice K.13): con bloques escalares, retardar la observación del otro jugador
> nunca desestabiliza si las dos ganancias cruzadas —lo que cada jugador mueve al otro— tienen el mismo
> signo ($b_1b_2>0$), y con $b_1b_2<0$ puede. En dimensión general, con bloques propios y cruzados
> simétricos, nunca desestabiliza. Con rotación **dentro** de un jugador sí puede, salvo dentro del
> margen $r_S+r_A<1$ ($r_S$ y $r_A$: radios numéricos de las partes simétrica y antisimétrica; mecanizado,
> Apéndice K.13).

### A8 (baja) — línea 1110: «un entorno que ayuda oscila» sin $a=1$

Cita: «un entorno que «ayuda» ($\gamma<0$) oscila, y con $\gamma<-1$ escapa».

Clase A7 del tramo 01. Corrección: «Lo propio es la lectura con signo: si la persona traslada uno a uno
el esfuerzo observado, un entorno que «ayuda» ($\gamma<0$) oscila, y con $\gamma<-1$ escapa.»

### A9 (baja) — línea 1226: la conclusión suelta las claves de cubo

Cita: «Las reglas lineales sobreviven a suavizarla a cualquier temperatura».

La Proposición 21 lo da con claves en vértices normalizados del cubo (libro, tramo 01, L34). Corrección:
«Con claves en los vértices del cubo, las reglas lineales sobreviven a suavizarla a cualquier
temperatura; cuáles sobreviven en general sigue abierto, y para reglas universales ni perturbar alcanza
(Culik y Yu, 1988).»

### A10 (baja) — línea 724: un hecho del caso bilateral dicho en el párrafo general

Cita: «no el valor de $\gamma$, que cae en el espectro sólo en $\gamma\in\{0,1\}$».

$\pm\sqrt\gamma=\gamma$ sólo en $\{0,1\}$: es la Proposición 3(iv), con $a=1$. El párrafo empieza «Fuera de
ese caso lineal». Corrección: «…no el valor de $\gamma$, que en el caso bilateral con $a=1$ cae en el
espectro sólo en $\gamma\in\{0,1\}$.»

### A11 (baja) — símbolos con dos dueños dentro del tramo

- $S$: numerador de la Definición 2 y parte simétrica de $DG$ (749). $v$: esfuerzo (§3) y modo lento (750).
  $r$: radio, tasa de cierre (tramo 01) y cociente de rotación (752). La corrección de A1 usa $S_G$, $A_G$,
  $w$, $r_G$.
- $g$: $\lVert b^P\rVert$ (843) y campo lento de la Observación 26 (887), cuarenta líneas después; $\bar g$
  (790) es otro. $f$: empujón (743), mapa rápido (887) y $T_c/T$ (995). $m$: $\mu_{\mathrm{cult}}$ en la
  Observación 21 (862), junto a $m_G$ y al $m$ de la Proposición 1. $u$: esfuerzo de la meta (Def. 3) y
  fracción de cultura adoptada (837).
- $\rho$ en 1095 es el ruido de la Proposición 21, a dos párrafos del radio espectral $\rho$ de §4.

Corrección mínima en la Observación 26: «$\theta_{k+1}=\theta_k+\varepsilon\,h(\theta_k,p_k)$ y
$p_{k+1}=\Psi(\theta_k,p_k)$», con $h$ y $\Psi$ en las cuatro apariciones de las líneas 887–890 y $c_\Psi$ por
$c_f$. En la Observación 21, $a,m$ pasan a $a_{\mathrm c},m_{\mathrm c}$. La guarda `OWNED` de
`tests/test_paper_notation.py` cubre $\rho/\kappa$; esta lista dice qué más le falta.

### A12 (baja, sospecha) — líneas 907–909: la $\gamma$ del instrumento compara una fracción con una norma

Cita: «Las dos libertades se miden sobre el mismo esfuerzo $v=g$».

$u^*$ es una fracción de cultura y $v=\lVert b^P\rVert$ una norma. Por §3.1 (línea 380, Coq
`gamma_invariant_iff_commensurable`), sin unidad común el umbral $\gamma=1$ no es invariante. Las
Observaciones 23 y 24 no usan ese umbral (sólo $\gamma=0$ y $\gamma\to0$), así que no las toca. Lo rotulo
sospecha para el tramo 05 (Apéndice J): si J lee «libre» o «cautivo» con $\gamma$ contra $1$, es error.
Agregado propuesto al final de la línea 909: «$u$ y $v$ no comparten unidad, así que aquí el umbral
$\gamma=1$ no tiene lectura (§3.1); las Observaciones 23 y 24 no lo usan.»

---

## 2. Coherencia lineal

### C1 (media) — línea 952 contra la Observación 25 (746) y la línea 335

Citas: «El juego de dos matrices de §2.2 … que ninguna definición liga todavía a $\gamma$ (§3)» (952);
«la susceptibilidad del equilibrio, la pendiente de la reacción medida en §3.2» (745).

Doscientas líneas antes, la Observación 25 liga el juego a $\gamma$. La línea 335 dice que el corrimiento
del equilibrio **es** la curva de reacción. La Observación 14 (6047) da la razón a la 952. Corregida la
Observación 25 (A1, A2), la 952 queda verdadera y se puede decir del todo:

> El juego de dos matrices de §2.2 es el modelo de más dimensiones. Ninguna definición lo liga a la
> $\gamma$ escalar de §3 (Observación 14); la Observación 25 acota su análogo vectorial, la
> susceptibilidad del equilibrio conjunto.

Y la línea 335 (tramo 01, A2) pierde el «**es**»: «el corrimiento del equilibrio ante un empujón
constante tiene susceptibilidad a lo sumo $1/m_G$ (Observación 25)».

### C2 (baja) — «Reina Roja» nombra tres objetos

Líneas 528 ($|\lambda|>1$, escalada), 753 («la rotación $A$, la parte de la Reina Roja») y 799 (Definición
9). El tramo 01 la fijó en $\gamma>1$ (línea 359), y la Proposición 8 separa sólo dos. Correcciones:
línea 528, «(liderazgo; sin freno, escalada: Kaldor, 1934; Richardson, 1960)»; línea 753, «syss la
rotación $A_G$ anula un modo lento» (ya en A1). Van Valen y Dawkins y Krebs conservan hogar en la línea
1133, verificado con grep.

### C3 (baja) — línea 493: el *glider* y el oscilador como «caras del mismo filo»

Cita: «un oscilador y un *glider* son caras del mismo filo».

Es C4 del tramo 01. Ninguno es un autovector de un mapa lineal, y el *glider* tiene margen negativo, no
nulo. Corrección, desde «En el Juego de la Vida» hasta «(§2.3).»:

> En el Juego de la Vida, una configuración quieta (*still life*), un oscilador y un *glider* son imágenes
> de seguir siendo el mismo patrón, no instancias de la Definición 5; el *glider* muestra que esa imagen
> no tiene margen: un empujón de una celda lo deshace (§2.3).

### C4 (baja) — líneas 502 y 511: «la norma $\mu'$ se instala como priors»

Es C2 del tramo 01. Aquí la norma es $\mu'$; en §4.6 (839) la socialización la decide $\mu_{\mathrm{cult}}$.
Corrección, línea 511: «(la rigidez del entorno, $\mu'$, se instala como priors y compite con la identidad
$\lambda'$)».

---

## 3. Grasa

### G1 (media) — las dos lecturas de la linealización, siete veces en doscientas líneas

Que alrededor del vacío continuar es el filo y alrededor de una identidad es $\rho<1$ aparece en las
líneas 493, 531, 549–565, 622–627, 638–640, 651–652 y 663–667, y 701–703. El hogar es 549–565, y la
Proposición 4 lo enuncia en (i) y (iii). Cortes propuestos:

- Línea 493: cortar «Eso vale alrededor del vacío; alrededor de una identidad ya formada, seguir siendo el
  mismo es que las perturbaciones se apaguen (radio espectral menor que uno, §4.1).»
- Líneas 638–640: cortar «Un cuidado antes de leerlo: acá lo que se escala es una **perturbación**
  alrededor de un punto fijo $x^*$, no la persona misma, y qué significa que muera depende de ese punto
  fijo (§4.1).»

Las otras quedan: 622–627 aplica la distinción al caso bilateral, y 701–703 delimita la tabla.

### G2 (baja) — líneas 505–508 repiten la celda de la tabla

La celda «En $S/C$» dice «no $W_v$, lo único sólo de $S$ (Observación 5)». El párrafo 505–508 lo dice
otra vez, y 517 una tercera; el tramo 01 lo tiene en 200. Corte: el párrafo 505–508 entero. Hogar
verificado: la celda y la Observación 5.

### G3 (baja) — líneas 831–834: caja de estatus que habla del texto

Corrección, la caja entera:

> **Estatus: las mediciones son evidencia numérica, regenerable (Apéndice J); las Observaciones 21, 23 y 24
> son teoremas sobre el instrumento.** Es la primera instancia *softmax* real donde $|\lambda|$ se **mide**
> como autovalor.

---

## 4. Lo que falta

### F1 (baja) — §7 no nombra a Lewin ni la raíz identidad-cultura

La conclusión lleva respuesta, medir, seguir jugando y la línea de cierre. Faltan Lewin (raíz 1) e
identidad-cultura (raíz 5), que el tramo sí trabaja (777, 836–876). Agregado propuesto entre las líneas
1227 y 1229:

> Es la ecuación de Lewin con la persona y el entorno como dos jugadores. Una identidad se vuelve cultura
> cuando lo que transmite supera la tasa con que la norma la disuelve, $R_0>1$.

Las demás raíces viven en el tramo: patrón y persona (493), seguir jugando (760–766), el ciclo de Lewin
(870–898), medir (567–576, 1229), cierre (1229).

---

## Clases que se repiten (para los tramos siguientes)

1. **Una hipótesis que vive en un docstring y muere en el `.v`**: «for a symmetric Jacobian» (script) →
   `rho = 1 - eta * mu` (hipótesis) → «el multiplicador más lento» (paper). Buscar en todo `.v` citado ⊢
   una `Hypothesis` o un argumento de igualdad `x = expr` que fije una cantidad con nombre espectral
   (`rho`, `margin`, `kappa`, `lambda`). Comparar con el docstring del script que la midió.
2. **Reformulación que suelta una hipótesis**: A3, A4, A5, A6, A8, A9 (y tramo 01: A1, A3, A4, A5, A7).
   Las instancias de este tramo están todas en §5–§7, que resumen: los resúmenes son la superficie.
3. **Un nombre, dos objetos**: $\gamma$ (escalar y susceptibilidad), «Reina Roja» (tres), «norma», y los
   símbolos de A11. Para M (6280–6290) y J: la misma identificación de A2 está en 6283–6286.
4. **Puntero que no lleva la afirmación**: Proposición 7(i) por K.13 (A7); Proposición 8 y Observación
   14 por la independencia de las dos libertades (A3).
