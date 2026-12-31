# Tramo 04 — Apéndices F, G, H e I (paper.md, líneas 1848–2538)

Lector 04 de la lectura lineal del 2026-11-25. Leí las líneas 1848–2538 en orden, en cinco bloques con
`Read`, después del libro mayor y de los hallazgos 01, 02 y 03. El nombre del archivo sigue el pedido del
relevo (`04-apendices-F-I.md`); el README lo llama `04-apendices-E-I.md`, pero E.1–E.4 ya los leyó el
tramo 03 y mi tramo empieza en F.

Para verificar abrí: la Proposición 1 (263–281), la Proposición 2 (419–431), la Observación 5 y K.4
(2760–2786), K.3 (3337), la Proposición 7 (3703–3725), la Definición 9 (3744), la Proposición 9
(3833–3860), el Corolario 2 (3912), las Proposiciones 10 y 11 (4030, 5340), la Proposición 12 (5376), la
Proposición 13 (5434), la Observación 7 (4482), la Observación 10 (4572), la Proposición 16 (5594–5621),
la Proposición 21 (5822–5861), la Definición 6 (1701), los ítems de N (6147–6265) y la bibliografía. Leí
`artifacts/lifegpt_probe.json`, `artifacts/ca_bridge_sweep.json`,
`artifacts/ca_bridge_general_neighborhood.json`, `melting_temperatures` de `analysis/lifegpt_probe.py`,
la cabecera de `analysis/fig_ca_regimes.py`, `cooling_never_hurts` de `SoftmaxGatherMargin.v` y la
diferencia de Möbius de `SingleSoftmaxHeadCannotComputeLife.v`. Las cuentas de abajo son mías, a mano.

**Cuenta**: 0 altas, 6 medias, 15 bajas.

**La Observación 25 en este tramo.** Ninguna frase de F–I repite el lazo $\gamma(1-|\lambda|)\le\eta$
(verificado con grep: ni $m_G$, ni «lenta», ni «multiplicador», ni «susceptib»). Pero el tramo contiene
la **causa** de que el error sobreviviera: el Apéndice G, que dice probar «los resultados del cuerpo», no
tiene prueba de la Observación 25. Su única prueba es el `.v` que toma `rho = 1 - eta * mu` como
hipótesis. Ver A1, con la prueba escrita.

**Cifras verificadas, todas coinciden con su artefacto.** F.6: $g(3)=2/3$, $g(9)=2/9$, $T^\star=0{,}2526$
y $0{,}0321$, conservadurismo $3{,}34\times$, $0$ de $512$ mal redondeados. F.6.1: $20$ lecturas, $17$
cabezas, tres con dos desplazamientos, $19$ en el Moore y los nueve cubiertos, el resto en $(2,-1)$ con
exactitud $1{,}0$, mejor por celda $0{,}656$–$0{,}99$, ablación $0{,}5358$, al azar
$0{,}9932/0{,}9167/0{,}986$ (media $0{,}97$, desvío $0{,}04$), MLP $0{,}6751$ y peor solo $0{,}9762$,
fusión $1{,}253$–$2{,}303$, garantía $0{,}242$–$0{,}877$, la tabla de exactitud por $T$, «más de mil»
rivales. Figura 2: semilla 7, ancho 121, 90 pasos, frontera periódica. F.4: las ocho lineales
($0,60,90,102,150,170,204,240$) y las 16 afines. Excepción: A5.

---

## 1. Errores

### A1 (media) — líneas 2086–2087: G dice probar los resultados del cuerpo, y la Observación 25 no tiene prueba

Cita: «Aquí se prueban los resultados del cuerpo, las Observaciones 3–5, el Lema 1».

G prueba las Observaciones 1–5, las Proposiciones 1–4, el Corolario 1 y el Lema 1. Las Observaciones
21–26 y el Corolario 8, del cuerpo, sólo remiten a «Verificación mecánica: Apéndice O» (verificado con
grep sobre cada enunciado). Para la Observación 25 eso significa que la afirmación falsa nunca se escribió
como argumento: vive en un nombre (`rho`) que el `.v` toma como hipótesis. Una prueba en prosa habría
mostrado el paso que falta, porque $\rho\ge1-\eta m_G$ sólo se sigue si $1-\eta m_G$ es autovalor.

Corrección, líneas 2086–2087, enteras:

> Aquí se prueban los resultados de §2–§4 que no se prueban en su lugar: las Observaciones 1–5 y 25, las
> Proposiciones 1–4, el Corolario 1, el Lema 1 y el paso de realizabilidad de la Observación 10. Las
> Observaciones 21–24 y 26 y el Corolario 8 se verifican sólo mecánicamente (Apéndice O). Los Apéndices L
> y M llevan sus pruebas consigo.

Y una sección nueva al final de G, que prueba la Observación 25 en la forma corregida del tramo 02 (A1),
con sus símbolos $S_G,A_G,w,r_G$:

> ### G.13 Observación 25 (la susceptibilidad y el margen)
>
> *Demostración.* (a) Con $G(x_1)=0$ y $G(x_2)=f$, la monotonía fuerte y Cauchy-Schwarz dan
> $m_G\lVert x_1-x_2\rVert^2\le\langle -f,x_1-x_2\rangle\le\lVert f\rVert\,\lVert x_1-x_2\rVert$; dividiendo,
> $m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$. (b) En el punto fijo, $DG=S_G+A_G$ y $S_Gw=m_Gw$. Como $A_G$ es
> antisimétrica, $\langle w,A_Gw\rangle=0$, y $\lVert DG\,w\rVert^2=m_G^2\lVert w\rVert^2+\lVert A_Gw\rVert^2$. La
> susceptibilidad linealizada es $\gamma_{\max}=1/\sigma_{\min}(DG)$. Por un lado
> $\sigma_{\min}\le\lVert DG\,w\rVert/\lVert w\rVert=m_G\sqrt{1+r_G^2}$; por otro,
> $\langle DG\,x,x\rangle=\langle S_Gx,x\rangle\ge m_G\lVert x\rVert^2$ da $\sigma_{\min}\ge m_G$. De ahí el corchete.
> Si $\sigma_{\min}=m_G$, un $x$ que la alcanza cumple
> $m_G\lVert x\rVert^2\le\langle S_Gx,x\rangle\le\lVert DG\,x\rVert\,\lVert x\rVert=m_G\lVert x\rVert^2$: es modo lento y
> $DG\,x=m_Gx$, luego $A_Gx=0$. La recíproca es (b) con $r_G=0$. (c) Si $A_Gw=0$,
> $(I-\eta DG)w=(1-\eta m_G)w$. El radio espectral acota el módulo de todo autovalor, así que
> $\rho(I-\eta DG)\ge|1-\eta m_G|\ge1-\eta m_G$, y $\gamma_{\max}(1-\rho)\le(1/m_G)\,\eta m_G=\eta$. Si además $DG$
> es simétrica y $\eta\lambda_{\max}(DG)\le1$, el espectro de $I-\eta DG$ cae en $[0,1-\eta m_G]$ y vale la
> igualdad. Sin $A_Gw=0$ no hay tal cota: con $DG=\begin{pmatrix}1&1{,}5\\0&1\end{pmatrix}$ y $\eta=0{,}1$,
> $m_G=0{,}25$, $\gamma_{\max}=2$, $\rho(I-\eta DG)=0{,}9$, y el producto vale $2\eta$. $\blacksquare$

Verifiqué a mano el contraejemplo: $DG^\top DG$ tiene traza $4{,}25$ y determinante $1$, autovalores $4$ y
$0{,}25$, así que $\sigma_{\min}=0{,}5$. Y el modo lento de $S_G$ es $(1,-1)/\sqrt2$, con $r_G=3$:
$1/\sqrt{10}\le0{,}5\le1$.

Por qué es la causa: el tramo 02 cortó la cadena script → `.v` → paper. Falta el eslabón que la habría
roto: un resultado del cuerpo sin prueba escrita sólo tiene el `.v`, y un `.v` prueba lo que le dan como
hipótesis. Clase: **resultado sin prueba en prosa cuya única prueba toma su conclusión como hipótesis**.
Revisar las Observaciones 21–24, 26 y el Corolario 8 con la misma pregunta.

### A2 (media) — líneas 278–279 y 2188–2196: «no para ningún $T_0>0$» es falso para la regla constante, y G.11 no lo prueba

Cita: «No es la igualdad puntual $F_{CA}=G_{att}(T_0)\circ\mathrm{enc}$ para ningún $T_0>0$ fijo».

G.11 prueba el límite y la uniformidad; no prueba la cláusula negativa. Con claves *one-hot*,
$b(T_0)=w_{i^\star}V_{i^\star}+(1-w_{i^\star})\bar V_{-i^\star}$, con $\bar V_{-i^\star}$ el promedio de las otras $m-1$
virtudes y $w_{i^\star}<1$. Igualar $V_{i^\star}$ en todo vecindario pide $\bar V_{-i^\star}=V_{i^\star}$ para todo
$i^\star$, es decir $V_i=\tfrac1m\sum_jV_j$: todas las virtudes iguales. Con la regla constante (reglas 0 y
255) la igualdad vale a toda $T_0$. La Proposición 16(iii) sí lo dice («si ninguna difiere, $b(T)=V_{i^\star}$
a toda $T$»). Ningún `.v` enuncia la cláusula (verificado en `AutomatonBridgeSampledChain.v`).

Corrección de la Proposición 1, líneas 278–280, desde «No es la igualdad»:

> Si la regla no es constante, no es la igualdad puntual $F_{CA}=G_{att}(T_0)\circ\mathrm{enc}$ para ningún
> $T_0>0$ fijo —el *softmax* nunca es exactamente un $\arg\max$ a temperatura positiva—, sino el límite de
> esa aproximación cuando $T\to0^+$.

Y agregar al final de G.11, antes de la frase de Milner:

> Y no a $T_0>0$ fijo: con claves *one-hot*, $b(T_0)=w_{i^\star}V_{i^\star}+(1-w_{i^\star})\bar V_{-i^\star}$, con
> $\bar V_{-i^\star}$ el promedio de las otras virtudes y $w_{i^\star}<1$; igualar $V_{i^\star}$ en todo vecindario
> obliga a $V_i=\tfrac1m\sum_jV_j$ para todo $i$, la regla constante.

Por qué es la causa: el enunciado tomó el «nunca exactamente» del *softmax* (verdadero sobre los pesos)
como si valiera sobre la conducta. Clase: reformulación que suelta una hipótesis (la de 16(iii)).

### A3 (media) — línea 2452 (y §6.2, línea 1198): el Dirac-GAN no «coincide» con la Proposición 9

Cita: «el ejemplo mínimo —dos parámetros— donde eso se puede probar exactamente, y coincide con el».

El Jacobiano del Dirac-GAN (Mescheder, Geiger y Nowozin, 2018) es antisimétrico, $\begin{pmatrix}0&-c\\c&0\end{pmatrix}$.
El de la Proposición 9 es $\tfrac1{\Delta}\begin{pmatrix}1-\beta&\alpha-1\\1+\beta&1+\alpha\end{pmatrix}$; ser antisimétrico pide
$\beta=1$ y $\alpha=-1$, o sea $\alpha\beta=-1$, fuera de $|\alpha\beta|<1$. En el umbral $\beta=\alpha+2$ los dos
comparten espectro imaginario puro, pero la parte simétrica de la Proposición 9 es
$\tfrac{1+\alpha}{\Delta}\begin{pmatrix}-1&1\\1&1\end{pmatrix}$: una silla de traza nula ($\det S_J=-2(1+\alpha)^2/\Delta^2$) que la
rotación vuelve centro (Proposición 12). Fuera del umbral, la Proposición 9 converge o diverge; el
Dirac-GAN, bajo flujo continuo, es siempre un centro. La línea 1198 dice aun más: «coincide, término a
término». El tramo 02 no la marcó.

Corrección, línea 2451–2453, desde «El Dirac-GAN»:

> El Dirac-GAN (Mescheder, Geiger y Nowozin, 2018) es el ejemplo mínimo —dos parámetros— donde eso se
> prueba exactamente: su Jacobiano es puramente antisimétrico. La Proposición 9 comparte con él, en su
> umbral, el espectro imaginario puro y la órbita cerrada; ahí su parte simétrica no es nula sino una
> silla de traza nula, que la rotación vuelve centro (Proposición 12; §6.2).

Corrección, línea 1198–1201, desde el título del ítem:

> *   **El caso lineal-cuadrático, en su umbral, es un centro como el Dirac-GAN** — la Proposición 9, con
>     $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$, tiene el espectro imaginario puro del modelo mínimo de
>     Mescheder, Geiger y Nowozin (2018) para diagnosticar la no-convergencia de GANs; el Jacobiano no es
>     el mismo: allá es antisimétrico, acá una silla de traza nula más rotación.

Por qué es la causa: la identificación se hizo por el espectro y se escribió sobre la matriz. Clase: **un
nombre que afirma** (como «multiplicador» en la Observación 25).

### A4 (media) — líneas 2355–2360: la obstrucción de Kalman de H.7 es vacía para un jugador

Cita: «si $E_\lambda\not\subseteq\mathcal V$, hay direcciones de la continuación que ningún token alcanza».

Para un jugador con regiones fijas, $D_pb=\sum_iV_i\nabla w_i^\top$ tiene imagen en $\mathcal V$. Si
$D_pF\,v=\lambda v$ con $D_pF=I+\eta D_pb$ y $\lambda\neq1$, entonces $v=\eta D_pb\,v/(\lambda-1)\in\mathcal V$. Todo
autoespacio con $\lambda\ne1$ ya está en $\mathcal V$, y la codimensión $g$ vale $0$. Verificado a mano. En el
juego acoplado, $E_\lambda$ es un autoespacio de $D_xF$ sobre $x=(p,p',E,E')$ y no vive en
$\mathbb R^{d_p}$, donde vive $\mathcal V$: la intersección no está definida sin proyectar. **Sospecha**, sin
verificar del todo: con regiones móviles la componente $p$ de un autovector cae en la imagen de $W_v$, no
en $\mathcal V$; el Lema ya lo insinúa al decir «restringidos a la imagen de $W_v$».

Corrección, líneas 2355–2360, desde «Proposición 4 decide»:

> La Proposición 4 decide la continuación por $\rho(D_xF)$. Para un jugador solo, con regiones fijas, no
> hay obstrucción: $D_pb$ tiene imagen en $\mathcal V:=\mathrm{span}\{V_i\}$, así que todo autovector de
> $D_pF=I+\eta D_pb$ con autovalor $\lambda\ne1$ ya está en $\mathcal V$. La pregunta vive en el juego
> acoplado. Ahí sea $E_\lambda$ la proyección sobre $p$ de un autoespacio de $D_xF$: si
> $E_\lambda\not\subseteq\mathcal V$, hay direcciones de la continuación que ningún token alcanza, una instancia
> estática del criterio de rango de Kalman (1960; 1963):

Y en el Lema, $g$ pasa a $k_{\mathrm{gen}}$ (choca con siete $g$; ver C4).

Por qué es la causa: el lema es álgebra lineal correcta, aplicada a un objeto que no se escribió. Clase:
un lema «demostrado» cuya instancia es vacía donde se la nombra.

### A5 (baja) — líneas 2011–2012: el barrido «a $T=T^\star$», donde la Proposición 16(iii) no aplica

Cita: «Barrido completo a $T=T^\star$: los **8** vecindarios del caso elemental».

La Proposición 16(iii) pide $T<T^\star$ estricto. En `ca_bridge_sweep.json` el punto del caso elemental es
$T=0{,}25262>T^\star=0{,}252615$, con `below_tstar: false` y `rounding_recovers_F_CA_exactly: null`. El
redondeo exacto se sigue igual de `max_dev` $=0{,}365<\delta_{\mathsf A}/2=1$, pero el artefacto no lo
registra. Para la Vida sí está (`misrounded_out_of_512: 0`).

Corrección, la frase: «Barrido completo en el borde, $T=T^\star$ (la garantía de la Proposición 16(iii) es
estricta; ahí la cota vale $\delta_{\mathsf A}/2$): los **8** vecindarios…». Y que el script registre el
redondeo en ese punto para las reglas 110 y 30.

### A6 (baja) — líneas 2156–2175: cuatro descuidos en la prueba de la Proposición 4

Citas: «$T=P\,D_xF\,P^{-1}$ triangular»; «en $\mathbb C$ no hay un máximo que tomar»; «por Bernoulli».

(1) Con $D_\varepsilon=\mathrm{diag}(\varepsilon^i)$, la entrada $(i,j)$ de $B$ es $\varepsilon^{i-j}T_{ij}$: achica sólo si
$T$ es triangular **inferior**. (2) Los autovalores son finitos: $\max_i|T_{ii}|=\rho$ existe. El producto
funciona, pero la razón dada es falsa. (3) $(1+1/(t+1))^t\le e$ es la cota de la exponencial; Bernoulli
da la desigualdad opuesta. (4) $T$ es la temperatura y $\delta$ la perturbación, y aquí son otra matriz
y un margen.

Corrección, líneas 2156–2165, desde «Por la triangulación»:

> Por la triangulación de Schur hay una $P$ unitaria con $U=P\,D_xF\,P^{-1}$ triangular inferior, cuya
> diagonal son los autovalores. Con $D_\varepsilon=\mathrm{diag}(\varepsilon^i)$, $B=D_\varepsilon UD_\varepsilon^{-1}$ tiene la
> misma diagonal y sus entradas de fuera de ella multiplicadas por $\varepsilon^{i-j}\le\varepsilon$ ($i>j$,
> $0<\varepsilon\le1$), así que cada fila de $B$ suma en módulo a lo sumo $|U_{ii}|+\varepsilon\tau$, con $\tau$ la
> suma de los módulos de $U$. En la norma de máxima suma por filas esa cota se multiplica en las potencias
> de $B$, y $(D_xF)^t=P^{-1}D_\varepsilon^{-1}B^tD_\varepsilon P$ la devuelve a $D_xF$ por una constante. Si
> $\rho(D_xF)<1$, sea $\nu:=1-\rho(D_xF)>0$, de modo que $|U_{ii}|\le1-\nu$ para todo $i$; con
> $\varepsilon\tau\le\nu/2$ queda $\|\delta_t\|\le K(1-\nu/2)^t\|\delta_0\|$: esto da (i).

Y en la línea 2174: «…da filas de suma $\le1+1/(t+1)$ y, como $(1+1/(t+1))^t\le e$, $\|\delta_t\|\le
K(t+2)^n\|\delta_0\|$…». El resto de la prueba, (ii) y (iii), lo verifiqué y es correcto.

### A7 (baja) — líneas 2118–2119: G.5 no prueba la cota del sesgo que el enunciado afirma

La Proposición 2 afirma el sesgo «a lo sumo $M\Delta v$ si $|u''|\le M$» y la insesgadez con $\gamma$
constante. G.5 se detiene en el valor medio. Agregar al final de G.5, antes de $\blacksquare$:

> Si $|u''|\le M$, el valor medio aplicado a $\gamma=u'$ da $|\gamma(\xi)-\gamma(v_1)|\le M(\xi-v_1)\le M\Delta v$; si
> $\gamma$ es constante en el tramo, $\gamma(\xi)=\gamma(v_1)$.

### A8 (baja) — línea 2140: G.7 no dice qué derivada es cero, ni prueba la cláusula del *weight decay*

Cita: «Como $\mathcal F_X=-\ln Z_X$, la derivada es idénticamente cero.»

Es la derivada **parcial** con el estado congelado, la del gradiente miope (K.4, 2773). A través del
equilibrio rápido no es cero: $p^*$ depende de $W_v$. Un lector que viene de §2 (línea 199) no lo sabe.
Corrección, la última frase de G.7:

> Como $\mathcal F_X=-\ln Z_X$, su derivada parcial en $W_v^X$, con el estado congelado como la toma el
> gradiente miope (Apéndice K.4), es idénticamente cero. Con *weight decay* $\mu$ el flujo de $W_v^X$ queda
> $\dot W_v^X=-\mu W_v^X$, que la lleva a cero.

### A9 (baja) — línea 2263: H.1, la rotación irremovible también con $bc=0$, y $b,c$ sin definir

Cita: «El régimen donde la rotación es irremovible, … es $bc<0$.»

Por la Proposición 7(iii-bis), se simetriza syss $bc>0$ o $b=c=0$. Con $b=0\ne c$ tampoco se puede. Además
$b,c$ (entradas fuera de la diagonal de $J$) no se definen en H.1, y $b$ es la conducta. La frase «el
régimen rotacional $A\neq0$ que la Definición 9 diagnostica» confunde la etiqueta $A\ne0$ con el criterio
espectral; 7(iii-bis) dice que son distintos. Corrección, desde «estabilizaría»:

> estabilizaría el régimen rotacional que la Definición 9 diagnostica por el espectro, sin ofrecer
> remedio. Vale la salvedad de la Proposición 7(iii-bis): con $J=\begin{pmatrix}a&b\\c&d\end{pmatrix}$ a $m=2$, la
> partición $S_J+A$ sobre la que SGA opera depende de las unidades, y con $bc>0$ un cambio de unidades le
> quita el objeto sobre el que actúa. La rotación es irremovible, y la conexión con SGA robusta, cuando
> $bc<0$, o cuando $bc=0$ con $b\ne c$.

### A10 (baja) — líneas 2331–2333: H.6 apunta a F.1/F.4 por Hamming, y motiva un lema 1D con objetos 2D

Cita: «F.1/F.4 (Proposiciones 17/18) usan Hamming para el mismo tablero».

F.4 no menciona Hamming ni las Proposiciones 17–18; viven en L.3. El *glider* y el *block* son de la Vida,
en 2D, y el lema vale sólo en 1D (2348). Corrección, líneas 2331–2333:

> Las Proposiciones 17 y 18 (Apéndice L.3) usan Hamming para el mismo tablero; Levenshtein generaliza
> cuando el soporte cambia de tamaño (dos palabras de soporte de 5 y 4 celdas), el caso que la
> alcanzabilidad de F.4 deja abierto:

### A11 (baja, sospecha en la segunda mitad) — líneas 1880–1895: el corolario de F.1, sin máximo único y con un puntero que no llega

Citas: «con $i^\star=\arg\max_i\langle N,C_i\rangle$»; «exactamente la distancia de edición ponderada por embedding $c$».

Con empates el límite promedia (tramo 01, A11). El puntero va a H.8, que remite al «Addendum a H.6», que
está en el Material suplementario y usa $\phi$, no $c$. Sospecha: una distancia de edición con borrado e
inserción baratos puede ser menor que la sustitución, así que «exactamente» pide una hipótesis sobre los
costos. Corrección, desde «$w_i\to$»: «$w_i\to\mathbb 1[i=i^\star]$ con $i^\star=\arg\max_i\langle N,C_i\rangle$ único»;
y desde «con magnitud»: «con magnitud de salto $\|V_{j^\star}-V_{i^\star}\|$, el costo de sustitución de la
distancia de edición ponderada por *embedding* (Apéndice H.6, con $\phi=W_v$)».

### A12 (baja) — líneas 1873–1874: «tasa exponencial en $T$»

La cota de la Proposición 16(ii) es $2V_{\max}(m-1)e^{-g/T}$: exponencial en $1/T$. Corrección: «la acotan
por $2V_{\max}(m-1)e^{-g/T}$, para un paso y para trayectorias de tablero acotado».

### A13 (baja) — líneas 2031–2033: «$n$ copias del sistema $R=2$» pide $W_q=I$ y otra temperatura

$b_l$ depende de $N_l=(W_qp)_l$; las copias son independientes en $p$ sólo con $W_q$ diagonal. Y cada copia
corre a temperatura $T\sqrt n$, con virtudes $\pm M_{ll}/\sqrt n$. Corrección, desde «Tercera»:

> **Tercera**: con $M$ y $W_q$ **diagonales** el sistema se **desacopla**, porque $b_l$ depende sólo de $p_l$.
> La capa rápida son entonces $n$ copias independientes del sistema $R=2$ de la Observación 7, a
> temperatura $T\sqrt n$.

### A14 (baja) — líneas 1953–1954 contra la Proposición 21(ii): «lineal» nombra 8 reglas o 16

F.4 llama lineales a las 8 sumas módulo 2 y afines a las 16. La Proposición 21(ii) remite a F.4 para
«lineal» y la define por $|\hat\varphi(U_0)|=1$, que con salida $\pm1$ incluye los complementos: las 16.
Corrección en F.4: «…0, 60, 90, 102, 150, 170, 204 y 240; con sus complementos son 16, las afines, y son
las que la Proposición 21(ii) llama lineales (en salida $\pm1$, un único carácter con signo).»

### A15 (baja) — Apéndice I: cinco entradas que sueltan una hipótesis o apuntan mal

- Línea 2411, Nash: «Apéndice H.3» no lo usa. Corrección: «Usado en Apéndice K.7–K.9.»
- Líneas 2469–2473, Poincaré–Bendixson: la Proposición 13 vale para la **ecuación** lenta, bajo
  estabilidad rápida y con estacionarios aislados (libro, L1815). Corrección: «…imposible para la ecuación
  lenta del juego de reglas a $m=2$, bajo estabilidad rápida (Proposición 13; el iterado sí puede)…».
- Línea 2486, Oseledets: el límite existe en casi todo punto; no depender del punto pide una medida
  ergódica. Corrección: «…garantiza que ese promedio existe para casi cualquier punto de partida, y que no
  depende de él si la medida es ergódica.»
- Línea 2507, Kripke: H.6 no lo usa. Corrección: «Usado como límite declarado en Apéndice F.4.»
- Línea 2530, clases de Wolfram: «I (todo muere)» contra «vacío = tablero homogéneo» (Definición 6).
  Corrección: «I (homogéneo)».

---

## 2. Coherencia lineal

### C1 (media) — líneas 1850–1855 y 1928: el tablero como entorno, con $\gamma$ «presente ya con una sola regla»

Citas: «presente ya con una sola regla compartida» (1855); «locomoción que conserva su forma en el filo,
sin margen» (1928).

§2.3 dice que las dos libertades no pasan solas al autómata, porque la Proposición 1 reemplaza el estado
(libro, L283–291). El tramo 03 (C4) corrigió la misma frase en E.4. Aquí F la repite en su primera
frase: con una regla compartida que reemplaza el estado no hay curva de reacción, y sin ella no hay
$\gamma$. Y el *glider* «en el filo» es la clase C4 del tramo 01: toda perturbación de una celda lo deshace.

Corrección, líneas 1850–1855, enteras:

> Todo lo anterior tiene un modelo donde se lo ve correr, el de §2.3. La imagen del origen es que el
> tablero es el entorno, un patrón la persona y la regla su subjetividad $S=V\cdot N$. Su **forma** es $C$:
> cada condición-vecindario es una configuración de celdas —átomos; la regla son bits—, y la
> configuración presente del tablero elige, a través de la consulta, cuál de esas formas está ahí
> (Proposición 1). La regla no es $\gamma$: $\gamma$ es la pendiente de un entorno que responde, y con una
> regla compartida que reemplaza el estado no hay curva de reacción que medir (§2.3).

Corrección, línea 1928, la primera frase:

> Entre los patrones del Juego de la Vida (Gardner, 1970) que nombra §2.3 está el *glider*, locomoción que
> conserva su forma mientras nada lo toca: toda perturbación de una celda lo deshace, así que es una
> imagen sin margen, no una instancia de la Definición 5.

Por qué es la causa: es la cuarta copia de la clase «imagen leída como instancia» (tramo 01 C4, tramo 02
C3, tramo 03 C4). Las copias están en las entradas de sección, que resumen.

### C2 (baja) — línea 2380: «la Proposición 1 es una [semi-conjugación]»

El tramo 01 (A9) mostró que la Proposición 1 es una factorización, $F_{CA}=\lim G_{att}(T)\circ\mathrm{enc}$, no una
semi-conjugación ($h\circ F=G\circ h$ con el mismo $h$). La Proposición 16(iii) repite «semi-conjugación
puntual» (5615). Corrección en H.7: «No obstruye una relación no lineal entre espacios de dimensión
distinta: la Proposición 1 factoriza el autómata a través de la atención.» Para el tramo 10: la misma
corrección en 16(iii).

### C3 (baja) — líneas 2415–2418: «dos regímenes» de Reina Roja, y la pendiente leída como nivel

El tramo 02 (C2) encontró tres usos; si se aplica su corrección de la línea 528, quedan dos y esta
entrada vale. «La brecha cierra más lento o se abre» suelta el «al empujar más» (tramo 01, A6).
Corrección: «$\gamma>1$ (§3.1: empujar más cierra la brecha más lento, o la abre más rápido)».

### C4 (baja) — símbolos con dos dueños dentro del tramo

- $n$: bits del vecindario (F.6, 1999) y número de cabezas, «$n=96$» (2072). Corrección: «96 cabezas».
  Y «$T_m$» (2072) no se usa antes: «la temperatura de fusión, medida por cabeza».
- «triplas de bits» (2001) con $n$ general: «cuyas palabras de $n$ bits difieren en $k$ posiciones».
- $T$: matriz triangular en G.9 (A6 la renombra $U$). $\delta$: perturbación y margen en G.9 ($\nu$).
- $e_i$: regiones y base canónica en la misma prueba (G.12, 2213 y 2228). Corrección: «Con
  $\{\epsilon_k\}_{k=1}^d$ la base canónica, $E_{kk}=\epsilon_k\epsilon_k^\top$…».
- $g$: pendiente arbitraria (G.4), brecha de Gram (F.6), codimensión (H.7), además de los cuatro del libro.
  G.4: «Para cualquier $s\in\mathbb R$, la curva $\tilde u(v):=u(v_0)+s\,(v-v_0)$…».
- $\alpha$: amortiguamiento de K.3 (1864) y valencia. $c$: *embedding* (1890), constante de la Observación
  10, entrada de $J$ (H.1).

Si se aplica el tramo 01 (C7, $r\to\ell$ en la Proposición 1), cambiar también el glosario (2534).

---

## 3. Grasa

### G1 (baja) — líneas 2243–2247: la nota de verificación de G.12 habla del proceso

Cita: «mecanizado en Coq WASM (WebAssembly), 0 `Admitted`».

Corrección, entera:

> *(Verificación mecánica: Apéndice O. Los pesos se derivan de la exponencial con $T>0$, y las regiones
> se exhiben desde una inversa a derecha de $W_k$: el enunciado cuantifica sobre regiones, no sobre
> condiciones.)*

El resto del tramo gana su lugar: F y H delimitan cada identificación, y F.6.1 es medición. No propongo
más cortes. Nota de cadencia: el párrafo «Censo» de F.6.1 (2044) tiene unas 190 palabras.

---

## 4. Lo que falta

### F1 (baja) — el glosario de términos externos no tiene a Lewin ni a Carse

El Apéndice I glosa a Price, Kripke, Wald, Nash, Cournot y Kaldor. No glosa la teoría de campo de Lewin
(raíz 1), de donde nace el paper, ni el juego finito e infinito de Carse (raíz 4). Agregar, al principio:

> **Teoría de campo (Lewin, 1936).** La conducta es función a la vez de la persona y de su entorno,
> $B=f(P,E)$, leídos juntos como un espacio vital: valencias que atraen o repelen, barreras y tensiones
> hacia una meta. Es la ecuación que la Definición 1 formaliza (§2.1) y el cuasi-equilibrio que la
> Proposición 4 hace preciso (§4.1).

(El ciclo descongelar–mover–recongelar es de Lewin, 1947, que no está en la bibliografía: no lo agrego
sin la cita verificada.)
>
> **Juego finito e infinito (Carse, 1986).** Un juego finito se juega para ganar y termina; uno infinito
> se juega para seguir jugando. Es la lectura de la libertad-de-continuación: no caer en un estado del
> que no se vuelve (§4.4, Apéndice D).

Las otras raíces del tramo: patrón y persona (1850, como imagen), medir (1987–1989, F.5). Respuesta,
identidad y cultura y cierre no tienen hogar natural en F–I.

---

## Clases que se repiten (para los tramos siguientes)

1. **Resultado del cuerpo sin prueba en prosa** (A1): su única prueba es un `.v`, y el `.v` prueba lo que
   toma como hipótesis. Para cada resultado con sólo «Verificación mecánica», leer las `Hypothesis` y los
   argumentos `x = expr` del teorema citado.
2. **Un nombre que afirma**: Dirac-GAN «término a término» (A3), «semi-conjugación» (C2), «exactamente la
   distancia de edición» (A11).
3. **Un lema correcto aplicado a un objeto que no se escribió** (A4): $E_\lambda$ sin decir de qué mapa.
4. **Imagen leída como instancia** (C1): cuarta copia, siempre en la entrada de una sección.
5. **Reformulación que suelta una hipótesis**: A2 (regla no constante), A9 ($bc=0$), A13 ($W_q$ diagonal),
   A15 (Proposición 13, ergodicidad).
6. **Puntero que no llega**: A10, A11, A15 (Nash, Kripke).
