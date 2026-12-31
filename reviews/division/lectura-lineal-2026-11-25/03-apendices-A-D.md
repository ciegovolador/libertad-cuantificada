# Tramo 03 — Apéndices A–D y el comienzo de E (paper.md, líneas 1234–1847)

Lector 03 de la lectura lineal del 2026-11-25. Leí las líneas 1234–1847 en orden, en cinco bloques con
`Read`, después del libro mayor y de los hallazgos 01 y 02. El tramo cubre A (símbolos y términos), B,
C, D y E.1–E.4. Para verificar abrí la Proposición 4 (643), la Observación 7 (4482, en K.13), la
Proposición 9 (3833), la Proposición 23(iii) (3487), la Proposición 24 (4169), las Observaciones 10, 11
y 13, la Proposición 16 (5594), la Proposición 21 (5822), el Corolario 6 (5918), y K.14 (3432, 4856–4909).
Leí la cabecera y las cuatro pruebas de `coq/theories/TweediePosteriorIsAttention.v`. Reconté a mano
las 48 celdas de las tablas de E.3.

**Cuenta**: 0 altas, 9 medias, 18 bajas.

**La Observación 25 en este tramo.** Ninguna frase de A–D repite el lazo $\gamma(1-|\lambda|)\le\eta$. La
única que toca la observación es la fila $m_G$ del Apéndice A (1268), y dice sólo la parte verdadera: la
susceptibilidad es a lo sumo $1/m_G$. Pero el tramo contiene **dos veces el principio que refuta el
nombre** de la observación: B.3 (1378–1379) usa como margen la parte real mínima del espectro, y B.5
(1425–1431) dice que en un operador no normal los autovalores deciden el destino y la parte simétrica
sólo el tránsito. Ver C1.

---

## 1. Errores

### A1 (media) — líneas 1236–1242: «Un símbolo, un significado» es falso, y la lista de usos locales está incompleta

Cita: «Un símbolo, un significado; los nombres propios de otras literaturas están en el Apéndice I.»

La frase siguiente ya la contradice, y la lista no alcanza. Los tramos 01 y 02 y este encontraron, sin
declarar en A: $r$ con cuatro objetos (radio del vecindario, tasa de cierre, cociente de rotación en la
Observación 25, parámetro logístico en 1797); $f$ con tres (empujón, mapa rápido de la Observación 26,
$T_c/T$); $S$, $A$ y $v$ en la Observación 25 ($DG=S+A$, modo lento); $g$ como campo lento en la
Observación 26; $m$ como $\mu_{\mathrm{cult}}$ en la Observación 21; $\mu$ como tasa de la brecha en B.4
(1403); $M$ con tres (matriz de Prop. 3, $I-\eta_sJ$ en 1366, dinámica reducida en 1496); $u$ como función de
transición (1399) y vector singular (1424); $\mathcal F$ con cuatro ($-\ln Z$, $-T\ln Z$, $\mathcal F[q]$ de C,
el objetivo $\mathcal F_X$ de las reglas); $N$ como número de puntos (1552).

Corrección, líneas 1236–1242, enteras:

> Cada símbolo tiene un significado principal, el de esta tabla; los nombres propios de otras
> literaturas están en el Apéndice I. Algunas letras tienen además un uso local, declarado donde
> aparece:
> - $N$ cuenta celdas en la Proposición 18 y virtudes en la Observación 13 (Apéndice L.3);
> - $m$ es la dimensión de $\Theta$, el número de vecindarios en la Proposición 1 y el Apéndice F, y el
>   grado de la penalización en la Proposición 23(v);
> - $g$ es $\Vert b^P\Vert$ en §4.6 y el Apéndice J, y el margen de la Proposición 16;
> - $\beta$ es la tasa de la copia lenta en la Observación 18, y $\beta=s^k$ en el rayo de la Proposición 23;
> - $\mathcal F$ es $-\ln Z$ en esta tabla, $-T\ln Z$ y el funcional $\mathcal F[q]$ en el Apéndice C, y el
>   objetivo de cada jugador, $\mathcal F_X$, en el Apéndice K;
> - $M$ es la matriz de acoplamiento de la Proposición 3, $I-\eta_sJ$ en el Apéndice B.3 y la dinámica
>   reducida de un subespacio en el Apéndice B.5.

Y renombrar en su sitio lo que la lista no debe absorber: $S_G,A_G,w,r_G$ en la Observación 25 (tramo 02,
A1); $h,\Psi$ en la Observación 26 y $a_{\mathrm c},m_{\mathrm c}$ en la Observación 21 (tramo 02, A11);
$\ell$ en la Proposición 1 (tramo 01, C7); $\tau$ por $\mu$ en B.4; $\Phi_s$ por $u$ en 1399; $R$ por $N$ en
1552; $r_{\log}$ o $a$ por el $r$ logístico de 1797.

Por qué es la causa: la tabla crece sólo cuando alguien agrega una fila; nada la compara con el texto.
La guarda `OWNED` de `tests/test_paper_notation.py` cubre $\rho$ y $\kappa$. Esta lista dice qué más
necesita: $r,f,S,A,u,v,g,m,\mu,M,\mathcal F$. Clase: «un nombre, dos objetos».

### A2 (media) — línea 1268 y fila 1266: falta $\gamma_{\max}$, el segundo objeto que se llama $\gamma$

Cita: «la susceptibilidad es a lo sumo $1/m_G$».

La fila es verdadera. Pero la tabla tiene una sola $\gamma$, $u'(v)$, y la Observación 25 usa $\gamma_{\max}$,
cociente de normas del equilibrio conjunto, $\ge0$. Es la confusión del tramo 02 (A2): el nombre arrastra la
medición escalar de §3.2. Tampoco está $|\lambda|_{\text{lenta}}$, el nombre que afirma. La tabla es el lugar
donde la distinción quedaría escrita una vez.

Corrección: la fila $m_G$, entera, y una fila nueva debajo:

> | $m_G$ | constante de monotonía fuerte del campo $G$ de un juego: $m_G\Vert x-y\Vert^2\le\langle G(x)-G(y),x-y\rangle$ (Observación 25); en un punto fijo, el menor autovalor de la parte simétrica de $DG$. Acota por debajo la parte real del espectro de $DG$ (Bendixson), y no la fija: el margen asintótico lo da el espectro (Apéndice B.5) | *strong monotonicity* |
> | $\gamma_{\max}$ | susceptibilidad del equilibrio conjunto: cuánto se mueve el estado de los dos jugadores por unidad de empujón al campo; a lo sumo $1/m_G$ (Observación 25) | Nota: no es $\gamma=u'(v)$ de §3, que es escalar y puede ser negativa; ninguna definición liga las dos (Observación 14) |

Por qué es la causa: la tabla declara un objeto donde el texto usa dos con el mismo nombre.

### A3 (media) — línea 1293: la libertad-de-continuación definida sobre la perturbación con el umbral del estado

Cita: «si una perturbación del estado se apaga, se preserva o crece; su umbral es $\vert\lambda\vert=1$».

La Definición 5 habla del estado mismo, autovector de $L_E$: continúa si $|\lambda|=1$. Alrededor de una
identidad ya formada, continuar es que la perturbación **se apague**, $\rho<1$ (Proposición 4; libro, tramo
02, L555–565). La fila mezcla las dos lecturas: toma el objeto de una y el umbral de la otra. Leída al pie de
la letra, una perturbación que «se preserva» sería continuar.

Corrección, la celda «Significado», entera:

> si el estado se preserva, se disuelve o explota bajo la acción del entorno. Alrededor del vacío el umbral es $\vert\lambda\vert=1$ (Definición 5); alrededor de una identidad ya formada, continuar es que las perturbaciones se apaguen, $\rho(D_xF)<1$, con margen $1-\rho$ (Proposición 4)

Y la columna «Dónde»: «§4, Definición 5, Proposición 4».

Por qué es la causa: es la misma doble valuación de $|\lambda|$ que la memoria registra («persona vs
perturbación», 2026-10-12). Se arregló en la Proposición 4 y un piso más abajo; el glosario quedó atrás.

### A4 (media) — líneas 1552 y 1561: la media de Tweedie es «esta atención» sólo con puntos de igual norma

Citas: «para $N$ puntos, el mismo cálculo da $\hat x_t(x)=\sum_iw_i(x)\mu_i$» (1552); «Que la media
posterior es esta atención, con $R$ puntos y en cualquier dimensión, está mecanizado» (1561).

Verificado en `coq/theories/TweediePosteriorIsAttention.v`. La posterior es el *softmax* de
$\langle x,\mu_i\rangle-\lVert\mu_i\rVert^2/2$ (`tw_posterior_is_softmax`). La valencia de la Definición 1 es
$\langle N,C_i\rangle$, sin término $-\lVert\mu_i\rVert^2/2$. Coinciden sólo con puntos de igual norma
(`tw_equal_norms`). El párrafo además usa $N$ y $R$ para el mismo número, y $\mu_i$ choca con el *weight decay*.

Corrección, la frase de 1552 desde «La identidad general»:

> La identidad general es la fórmula de Tweedie estándar (Efron, 2011): para $R$ puntos $c_i$, la
> posterior es el *softmax* de $\langle x,c_i\rangle-\lVert c_i\rVert^2/2$ a temperatura $t$, y
> $\hat x_t(x)=\sum_iw_i(x)c_i$. Con puntos de igual norma el sesgo se cancela y queda la valencia
> bilineal de la Definición 1; con normas distintas es la Definición 1 con un sesgo por región.

Y en 1561: «Que la media posterior es esta atención —con un sesgo por región, o sin él si los puntos
tienen igual norma—, con $R$ puntos y en cualquier dimensión, está mecanizado (Apéndice O)».

Por qué es la causa: el `.v` separa los dos casos en dos teoremas; el paper citó la conclusión del segundo
con la hipótesis del primero. Clase: «reformulación que suelta una hipótesis».

### A5 (media) — líneas 1589–1592: la tasa de la selección no es sólo $\partial b/\partial N$ a escala lenta

Cita: «su tasa —la respuesta de $b$ al movimiento de la necesidad $N=W_qp$— es exactamente».

La frase vale «en las dos escalas». A escala lenta las claves $C_i=W_ke_i$ se mueven aunque las regiones
estén fijas, porque la sorpresa reescribe $W_k$. Lo dice la tabla de este mismo tramo (1248) y la
Observación 5 (libro, L204–205). Mover las claves cambia los pesos sin mover $N$: es selección y no pasa
por $\partial b/\partial N$. Además dice «todo el cambio de $S$» donde la fórmula es de $b$.

Corrección, líneas 1588–1592, desde «Con las regiones»:

> Con las regiones fijas y sin *weight decay*, el término de transmisión es, por lo tanto,
> **idénticamente cero** en las dos escalas: todo el cambio de $b$ es **selección pura**. A escala rápida,
> con las reglas quietas, su tasa es la respuesta de $b$ al movimiento de la necesidad, la covarianza de
> fluctuación-disipación de más arriba, $\partial b/\partial N=(1/T)\,\mathrm{Cov}_w(V,C)$. A escala lenta
> se suma la respuesta al movimiento de las claves, que la sorpresa reescribe a través de $W_k$.

Por qué es la causa: la frase hereda «$W_v$ quieta» de la Observación 5 y la extiende a toda la regla.

### A6 (media) — líneas 1486–1491: «el espectro no depende de la norma», pero sí de las unidades

Cita: «la generalización que el marco usa es espectral/estructural, y el espectro no depende de la norma».

§3.1 prueba que $\gamma$ es invariante en todo juego syss $u$ y $v$ comparten unidad (Coq
`gamma_invariant_iff_commensurable`; libro, L380–390). En el caso vectorial el reescalado es
$D_u\Gamma D_v^{-1}$. Es semejante a $\Gamma$ sólo si $D_u=D_v$. «$\Gamma$ cuadrada» es una cuenta de
dimensiones, no una unidad común. Con unidades distintas el espectro, y con él $\Gamma=S+A$, cambia.

Corrección, líneas 1490–1491, desde «No hace falta»:

> No hace falta para el espectro, que no depende de la norma. Sí depende de las unidades: el espectro de
> $\Gamma$ es invariante bajo reescalados que traten igual a $\vec u$ y a $\vec v$, y no bajo otros, como
> en el caso escalar (§3.1).

Por qué es la causa: la proposición generaliza la forma y suelta la condición que §3.1 mecanizó.

### A7 (baja) — línea 1279: la nota cita «el $J$ de la Prop. 4», que no existe

Cita: «este $J$ (reglas) no es el $J$ de la Prop. 4 (estados)».

La Proposición 4 sólo usa $D_xF$ (verificado: 643–700). La fila de 1270 dice además «$J$ sin más es el del
juego lento». Corrección de la nota: «Nota: este $J$ (reglas) no es $D_xF$, el Jacobiano de estados de la
Proposición 4; el subíndice de $S_J$ (Apéndice K.8) la distingue de la $S=V\cdot N$ de la Definición 2».

### A8 (baja) — líneas 1356 y 1834: el colapso de umbrales y «por completo» sin $a=1$

Citas: «La Proposición 3 colapsa las tres primeras exactamente en el caso lineal bilateral» (1356); «el
Corolario 1 lo resuelve por completo, signo incluido» (1834).

La Proposición 3 no menciona $\Lambda$; $\gamma\leftrightarrow|\lambda|$ pide $a=1$ (3(iv)) y $\Lambda$ es la
Observación 22. El caso bilateral afín general lo resuelve $|ac|$ (Proposición 3(ii)), no el Corolario 1.

Corrección, 1356: «La Proposición 3(iv), con $a=1$, y la Observación 22 colapsan las tres primeras en el
caso lineal bilateral». Corrección, 1834: «En el caso bilateral afín, la Proposición 3 lo resuelve por
completo; con $a=1$, el Corolario 1 lo lee en $\gamma$, signo incluido». Clase: tramo 01, A7.

### A9 (baja) — líneas 1365 y 1383–1385: K.14 y el precio del origen sin sus hipótesis

Citas: «rastrea ese esquema con error $O(\eta_s/\eta+\eta_s)$» (1365); «Ahí el *weight decay* compra
margen uno a uno» (1383).

K.14 lo prueba bajo estabilidad rápida uniforme, campos Lipschitz e iterados lentos en un compacto, con
constante $C(t_f)$ exponencial (4880–4909). El precio del origen corre el espectro de $J$, pero el Teorema 1
pide además estabilidad rápida, que en la regla nula vale sólo con canales cruzados opuestos (K.6; tramo
02, A4).

Corrección, 1365: «…rastrea ese esquema con error $C(t_f)(\eta_s/\eta+\eta_s)$ en horizonte finito
$k\le t_f/\eta_s$, bajo las hipótesis de ese apéndice». Corrección, al final de 1390: «Y ese margen sirve
al Teorema 1 sólo donde la capa rápida es estable en el origen (Apéndice K.6).»

### A10 (baja) — línea 1559: la Proposición 1 no da el colapso al vecino más cercano

Cita: «la Proposición 1 ($T\to0$) ya implica que el denoiser colapsa a memorización exacta».

La Proposición 1 es el puente con el autómata: claves *one-hot*, reemplazo del estado. Lo que da el
colapso es el límite duro del *softmax* (Apéndice F.1), con máximo único. Y es el vecino más cercano por
el sesgo $-\lVert c_i\rVert^2/2$ (A4). Corrección: «el límite $T\to0$ del *softmax* (Apéndice F.1) ya
implica que el denoiser colapsa al vecino más cercano cuando $t\to0$».

### A11 (baja) — línea 1732: el escape no siempre tiene $\Lambda>0$

Cita: «Caos-acotado y escape tienen ambos $\Lambda > 0$ y los separa la acotación».

$x_{t+1}=x_t+1$ escapa con $\Lambda=0$. Corrección: «Caos-acotado y escape pueden tener ambos
$\Lambda>0$, y los separa la acotación».

### A12 (baja) — líneas 1779–1780: un ✓ citado en una fila sin ✓

Cita: «La versión escalar de la interacción está probada (Corolario 1, ✓)».

F2 son autómatas discretos y su fila no tiene ningún ✓. El Corolario 1 es un mapa lineal continuo: su
hogar es F6, que ya lo cita. Corrección: cortar la frase; F6 la conserva (verificado, 1804–1805).

### A13 (baja) — línea 1306: el lazo consulta–valor sin «$W_q$ invertible»

La Proposición 24 lo pide (4173). Corrección, la celda, desde «si es disipativo»: «si es disipativo o
expansivo decide la estabilidad rápida global de un jugador con canal lineal y $W_q$ invertible, sobre
toda configuración admisible de regiones».

### A14 (baja) — línea 1496: $EP=PM$ usa el estado por la acción

La tabla (1246) dice que $E$ es el estado y $L_E$ su acción lineal. Además $P$ es el jugador y $M$ ya tiene
dos dueños. Corrección: «una matriz $Q_P$ cuyas columnas generan un subespacio invariante:
$L_EQ_P=Q_PM_P$, con $M_P$ la dinámica reducida».

### A15 (baja) — línea 1502: «filas» que son columnas, y una columna «Bayes» que no existe

Cita: «Las filas de física estadística y de Bayes son **identidades exactas**».

Corrección, líneas 1504–1506: «La columna de física estadística y las lecturas bayesianas de la de
codificación predictiva (prior, posterior, evidencia) son **identidades exactas** (se derivan abajo). El
resto de esa columna es un diccionario de **modelado**, no una identidad derivada acá.»

### A16 (baja) — línea 1467: «(b) disponible sin explotar», pero la Proposición 5 la usa

La Proposición 5 dice que $n$ sondeos eje por eje reconstruyen $\Gamma$ «por la parte (b)» (1478–1480).
Corrección de la celda: «(c) primero, exacta como promedio; (b) con $n$ sondeos eje por eje».

---

## 2. Coherencia lineal

### C1 (media) — B.3 y B.5 contienen la corrección de la Observación 25; la observación no los cita

Citas: «$\kappa_0$ es a la regla lo que el margen de continuación $1-\rho$ es a una identidad» (1379);
«tiene autovalores, y deciden el destino asintótico, pero no el tránsito» (1426).

B.3 mide el margen de un piso con la parte real **mínima del espectro**, $\kappa_0$: para paso chico,
$1-\rho(I-\eta_sJ)\approx\eta_s\kappa_0$. B.5 dice que en un operador no normal la parte simétrica mide un
paso y los autovalores el destino. La Observación 25 hace lo contrario: llama multiplicador asintótico a
$1-\eta m_G$, con $m_G$ de la parte simétrica. Por la Proposición 7(i) (Bendixson), $m_G\le\kappa_G$. El
paper ya tiene en casa el objeto correcto, $\kappa_G:=\min\mathrm{Re}\,\mathrm{spec}(DG)$, que el tramo 02 propuso.

Corrección: en la Observación 25 corregida (tramo 02, A1), agregar tras «no pasa de $\eta m_G$»:

> —$1-\eta m_G$ es la contracción de un paso, a primer orden; el destino lo decide el espectro de $DG$,
> como en el Apéndice B.5, y a paso chico el margen es $\eta\kappa_G$, con
> $\kappa_G:=\min\mathrm{Re}\,\mathrm{spec}(DG)\ge m_G$, igual que $\kappa_0$ en el Apéndice B.3—

Por qué es la causa: el principio estaba escrito ochocientas líneas abajo, y la observación no lo leyó.
Ninguna frase de A–D repite el lazo falso, así que no hay copia que corregir aquí.

### C2 (media) — líneas 1617–1618 contra 1641–1642: la complejidad-marginal «en entropía intermedia»

Citas: «la complejidad-marginal del Apéndice E vive en entropía intermedia» (1617); «$H(w)=0$ en todo
patrón, vivo o muerto» (1642).

Veinticinco líneas después, D dice que a temperatura cero $H(w)=0$ en todo patrón. Los *gliders* de la Vida
son el ejemplar de complejidad-marginal de E.3 (F1). D dice además que $H(w)$ sola no distingue vida de
muerte. La frase de C asocia una entropía de **pesos de atención** con un destino de **órbita**, sin puente.

Corrección, líneas 1616–1618, desde «Con un aviso»:

> Con un aviso que importa: **la entropía no es la complejidad**. $H(w)$ mide cuán enfocada está la
> conducta de un paso, no el destino de la órbita: a temperatura cero es nula en todo patrón de la Vida,
> vivo o muerto (Apéndice D). Por eso «más entropía» no es «más libre».

Por qué es la causa: la frase traspasa la escala entropía–complejidad de la literatura de autómatas
(Langton) a una entropía que mide otra cosa. Clase: «un nombre, dos objetos» (entropía de la regla y
entropía de la atención).

### C3 (media, sospecha en la segunda mitad) — líneas 1662–1664 contra la Observación 13

Cita: «sostenerse en la banda central (Apéndice E.1) mantiene $\mathfrak{E}>0$».

La Observación 13 (5761–5766) dice que, con la conducta determinista de la Definición 1, el canal
acción→estado es degenerado y $\mathfrak E$ no tiene contenido. La nota afirma un valor positivo sin la
lectura adicional que la observación pide. Sospecha, sin verificar: en un atractor-fijo las perturbaciones
se apagan ($\rho<1$), así que a horizonte $k$ largo la información de la acción sobre el sensor tiende a cero.

Corrección, líneas 1662–1664, desde «Un estado absorbente»:

> Un estado absorbente ($\langle/s\rangle$) tiene opcionalidad nula ($\mathfrak{E}=0$, nada de lo que se
> haga cambia el futuro). Que sostenerse en la banda central la mantenga positiva pide leer $w$ como
> política de muestreo (Observación 13); con la conducta determinista de la Definición 1, $\mathfrak E$ no
> tiene contenido.

### C4 (media) — líneas 1829–1832: $\gamma\neq0$ en las ocho filas, contra §2.3

Cita: «las ocho filas lo tienen. Aun las que comparten una sola regla (F1, F3, F5, F7) son dos jugadores».

§2.3 dice que las dos libertades **no pasan solas** al autómata, porque la Proposición 1 reemplaza el
estado (libro, L283–291). El tablero como $E$ y el patrón como $P$ es una imagen (libro, L254). F5 es un
mapa logístico: ahí nadie define curva de reacción. La frase convierte la imagen en un $\gamma$ medible.

Corrección, líneas 1829–1834, desde «Lo que hace falta»:

> Lo que hace falta para que sea distinto de cero es un entorno que **responda**, es decir un segundo
> jugador con curva de reacción. En las filas heterogéneas (F2, F4, F6, F8) hay dos reglas; en las que
> comparten una (F1, F3, F5, F7), el tablero como $E$ y el patrón como $P$ es una imagen (§2.3), y las dos
> libertades no pasan solas a ellas. En el caso bilateral afín, la Proposición 3 lo resuelve por completo;
> con $a=1$, el Corolario 1 lo lee en $\gamma$, signo incluido.

### C5 (baja) — línea 1647: la muerte como «estado absorbente», con el escape entre sus casos

Cita: «es la llegada a un estado absorbente, no un valor de $H(w)$».

El escape de la Definición 6 no es un estado. Corrección: «La muerte, $\langle/s\rangle$, es un destino del
que no se vuelve —el vacío, un estado absorbente, o el escape—, no un valor de $H(w)$.»

### C6 (baja) — línea 1262: «la norma» en la fila cuya nota dice que no es la norma

Cita: «disolución de esa cultura por la norma, en el instrumento de §4.6».

Es la colisión «norma» del tramo 01 (C2) dentro del glosario. Corrección: «ganancia de transmisión de la
identidad de $P$ a la cultura de $E$ / tasa con que esa cultura se disuelve, en el instrumento…».

### C7 (baja) — línea 1683: «reglas factorizadas» nombra dos familias

Cita: «una familia de reglas factorizadas falla en algún vecindario».

En K y la Proposición 23(iii) «reglas factorizadas» es $\overline W=W_q^\top W_k$ (3489, 6373). Aquí es la
familia del Corolario 6, separable por coordenada. Ver G1, que corta la frase.

### C8 (baja) — líneas 1631–1632: la objeción de los duplicados, leída al revés

Cita: «la objeción de los duplicados (…) se recupera sólo en ese caso».

«Ese caso» es $V_i\ne b$, donde duplicar **sí** vale: ahí la objeción no se recupera. Corrección:
«Duplicar una opción con $V_i\ne b$ mueve $b$ hacia $V_i$ y sí vale; la objeción de los duplicados (Sugden,
1998; van Hees, 2004) se recupera sólo cuando la virtud duplicada ya es la conducta, $V_i=b$.»

---

## 3. Grasa

### G1 (baja) — líneas 1679–1684: el primer párrafo de E repite §1 y L.4

Cita: «¿Qué reglas de autómata recupera la atención cuando se la suaviza con temperatura?»

E clasifica destinos; el párrafo resume la Proposición 21 y el Corolario 6. Es la cuarta copia (resumen
34–37, §1 80–85, §6 1092, aquí). Hogar verificado con grep: L.4 (5822, 5918) y §1. Corte: el párrafo entero.
E empieza en «Aquí los sistemas guiados por reglas se clasifican por su destino».

### G2 (baja) — líneas 1819–1823: el recuento habla de la tabla

Recontado a mano: 22, 9, 4, 13 = 3 + 8 + 2, y marcas 6 y 12. Todo coincide. Pero la última frase («los dos
recuentos miden cosas distintas…») explica el recuento. Corte: desde «Contadas como marcas» hasta el
final. Si el recuento se queda, sus números son cuentas del texto: candidatos a `analysis/counts.py`.

### G3 (baja) — líneas 1316–1318 y 1353–1355: «la misma frontera a cuatro escalas», dos veces en cuarenta líneas

El anuncio de B (1318) dice la tesis de B.3 sin sus condiciones ($a=1$, $\gamma\ge0$). Corte en 1316–1318:
«y por qué $\gamma=1$, $|\lambda|=1$, $\Lambda=0$ y $\kappa_0=0$ son la misma frontera a cuatro escalas»; B.3
la enuncia con sus salvedades.

---

## 4. Lo que falta

### F1 (baja) — el glosario no nombra a Lewin donde la matemática es suya

La fila «lazo consulta–valor» (1306) dice que la energía libre decide la estabilidad rápida de un jugador.
Es el cuasi-equilibrio de Lewin que §4.1 nombra (libro, L531; memoria: «Prop 24 = Lewin's equilibrium»).
Agregado a la celda: «; es el cuasi-equilibrio de Lewin (§4.1): un estado sostenido por fuerzas que se
compensan, que vuelve si se lo empuja».

Las demás raíces están: Lewin (1246, 1251), respuesta (1830), medir (1443–1458, 1544–1545), seguir jugando
(1296, 1637, 1649), identidad y cultura (1262), patrón y persona (1832, como imagen, ver C4).

---

## Clases que se repiten (para los tramos siguientes)

1. **El principio correcto vive lejos del enunciado que lo viola**: B.3 y B.5 contra la Observación 25 (C1).
   Para cada «margen» o «multiplicador», preguntar si es del espectro o de la parte simétrica.
2. **Un `.v` con dos teoremas, citado con la hipótesis del más general y la conclusión del más fuerte**:
   Tweedie (A4). Buscar archivos con un teorema `*_equal_*`, `*_symmetric_*` o `*_when_*` junto a uno
   general, y ver cuál cita el paper.
3. **Reformulación que suelta una hipótesis**: A5 (escala), A6 (unidades), A8 ($a=1$), A9 (K.14, K.6), A13
   ($W_q$ invertible). En el glosario la superficie es cada celda «Significado».
4. **Un nombre, dos objetos**: A1, A2, C6, C7, y la entropía de C2. El glosario declara que no pasa.
5. **Imagen leída como instancia**: C4 (el tablero como $E$), igual que el *glider* del tramo 01 (C4).
