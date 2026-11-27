# 17 — Verificación de la segunda pasada (lector de verificación, 2026-11-26)

## Cobertura

- `manuscript/paper.md`: los 36 trozos de `diff paper.before16.md paper.md` (la base de la segunda pasada),
  leídos en orden con su párrafo. Además, las filas del Apéndice O de la Observación 6, el Corolario 3 y
  la Proposición 1, el enunciado de la Proposición 1 (§2.3), G.11, G.13, K.4, el enunciado del Teorema de
  K.14 y su Corolario, la Observación 10, la Observación 12, la Proposición 11 y N.1(a), N.1(b), N.2.
- Coq: abiertos los cinco archivos nuevos (`Proposicion1TrajectoryLimit.v`, `Proposicion11SigmaBound.v`,
  `Observacion10Rectangular.v`, `Observacion12KantorovichSandwich.v`, `ConstantStepTrackingSharp.v`) y
  `obs6_sigma_surjective` de `Lema2EquilibriumSensitivity.v`. Existen, con el archivo que dice la fila, los
  48 nombres citados en esas filas. Se leyeron los enunciados, no sólo los nombres.
- `NUCLEO.md` (línea 399 y la viñeta de la Proposición 11), volumen 3 (líneas 120–123), volumen 4
  (149–151), las dos notas de `sources/` con su corrección, `sources/coq-verification-table.md` (filas de
  las cinco) y `coq/TEST_SUMMARY.md` (filas 267–270). Las referencias de Hautus y Page.
- Clase de la Proposición 1: grep de «trayectoria», «órbita», «temperatura cero» y del id `b4d563a4` en
  los nueve volúmenes, `README.md`, la GUIA y `NUCLEO.md`. Ninguno reenuncia la cláusula de trayectorias:
  los volúmenes 7–9 citan la Proposición 16 (órbita redondeada), que no pide continuidad. No hay que
  propagar nada fuera del paper y de las dos tablas.

Correcto y sin cambios: §1 (E5, E6), el resumen (E9), el ancla de §4, la Observación 25 (E1), la
Observación 26 (E8), F.3 (G2), la frase de la unidad de $\gamma$ (su hogar en J existe), K.4 (E2, E7, G3),
el enunciado de K.14, la fila y el enunciado de la Observación 10, NUCLEO.md:399, el volumen 4, la cita de
Page. Los cortes de 2526, 3230, 3850, 4247 y 5787 tienen hogar verificado (Proposición 12 y §6.2, K.4,
K.13 y la tabla de símbolos, el enunciado de la Proposición 13, Proposición 16(ii) en 5804).

## Errores

### V1 — media — paper.md:281, 2216, 6622 (Proposición 1: la continuidad es uniforme)

Texto (2216): «Con toda extensión de la codificación continua en los tableros del alfabeto».

`Q_cont` pide un único radio para **todos** los tableros del alfabeto, con la distancia del supremo sobre
las celdas. El tablero de la Proposición 1 puede ser $\mathbb Z$ o $\mathbb Z^2$, con infinitos tableros del
alfabeto. La continuidad en cada uno no da un radio común, y la prueba lo usa en la inducción. Las dos
instancias lo cumplen, pero el enunciado general suelta la palabra. Misma frase en las tres apariciones
del paper, en `sources/coq-verification-table.md:21` y en `coq/TEST_SUMMARY.md:267`.

Reemplazo en 281–282:

> si la extensión de $\mathrm{enc}$ a los tableros reales que la iteración lee es continua, uniformemente,
> en los del alfabeto (Apéndice G.11)—.

Reemplazo en la fila (6622), primera frase de la cláusula:

> Para toda codificación de tableros reales que extienda la one-hot y sea continua en los tableros del
> alfabeto, con un mismo radio para todos y la distancia del supremo sobre las celdas, una vez que
> $2m\sum_i\vert V_i\vert\,e^{-1/(2T)}$ cae bajo ese radio, la trayectoria blanda queda a esa distancia de la
> dura en todo paso y toda celda (`stl_trajectory_rate`).

En las dos tablas, «sea continua en los del alfabeto» → «sea continua en los del alfabeto, con un radio
común (`Q_cont`)».

### V2 — media — paper.md:2216–2219 (G.11: falta la condición sobre $T$)

Texto: «un tablero cercano al duro relee con brecha $1/2$, y el paso cae».

La inducción de `stl_trajectory_rate` pide $2m\sum_i|V_i|e^{-1/(2T)}<\rho$, con $\rho$ el radio que deja las
consultas a menos de $1/4$ del código one-hot. Sin esa condición el paso siguiente no relee con brecha
$1/2$, y «el error no se acumula» no se sigue. La fila lo dice; la demostración no. «Cercano» no tiene medida.

Reemplazo de «Con toda extensión … número de pasos.»:

> Sea la extensión de la codificación continua, con radio común, en los tableros del alfabeto, y sea
> $\rho$ el radio que deja cada consulta a menos de $1/4$ del código one-hot. Un tablero a menos de $\rho$ del
> duro relee entonces con brecha $1/2$, y el paso cae a $2m\sum_i\vert V_i\vert\,e^{-1/(2T)}$ del sucesor
> duro. Cuando esa cota es menor que $\rho$, lo que pasa a toda $T$ chica, el tablero siguiente vuelve a
> estar a menos de $\rho$: el error no se acumula, y las trayectorias convergen uniformemente en el número
> de pasos.

### V3 — media — paper.md:6608, `coq/TEST_SUMMARY.md:269`, `sources/coq-verification-table.md:40` (Observación 12, «claves cualesquiera»)

Texto (6608): «la distancia de Kantorovich queda entre $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces la norma, para claves cualesquiera».

`kantorovich_bivector_sandwich` acota por $\Vert\delta_{i^\star}\wedge w\Vert$, un bivector en el espacio de
los pesos. El grado 2 agregado de la Observación 12 es $\sum_iw_i\,(N\wedge C_i)=N\wedge\sum_iw_iC_i$, en el
espacio de las claves. Los dos coinciden sólo con claves one-hot. Con claves cualesquiera «la norma» nombra
otro objeto que el del enunciado. Es la clase «un nombre de Coq es una afirmación».

Además la fila repite la cota $\Vert\cdot\Vert\le1-w_{i^\star}$ dos veces y dice «La última frase también.»,
texto sobre el texto que un lector no puede resolver.

Reemplazo desde «En esta construcción la cota…» hasta el final de la celda:

> En esta construcción la cota $1-w_{i^\star}\le\sqrt{m-1}\,\Vert\cdot\Vert$ es la igualdad de `wedge_exact`
> (`AggregateWedgeNormObservacion12.v`), y la cota general, para todo vector de probabilidad, es
> `bivector_norm_brackets_mass`. La distancia de Kantorovich de la última frase es la composición con
> `proposicion17_sandwich` de `Proposicion16GramSelfDominance.v`: con claves one-hot queda entre
> $d_{\min}\sqrt{m-1}$ y $d_{\max}\sqrt{m-1}$ veces la norma (`kantorovich_onehot_sandwich`,
> `Observacion12KantorovichSandwich.v`). Con claves cualesquiera la misma cota vale para
> $\Vert\delta_{i^\star}\wedge w\Vert$, que ya no es el grado 2 agregado (`kantorovich_bivector_sandwich`).

En las dos tablas: «para claves cualesquiera» → «para $\Vert\delta_s\wedge w\Vert$ con claves cualesquiera,
que es el grado 2 agregado sólo con claves one-hot».

### V4 — media — paper.md:6634 (fila de la Observación 6: símbolos sin dueño y otra convención)

Texto: «con $K=(HT)^\top(I-D_xF)-B$».

$T$ y $B$ no se definen en la fila; en el paper $T$ es la temperatura y $B$ es $B_A$ o la cota del Teorema.
La fórmula viene de mathcomp, con vectores fila, y en la convención del paper sale transpuesta. Con
$D_\theta\tilde x^*=(I-D_xF)^{-1}(D_\theta F+K)$, la elección que da $\Sigma=M$ es $K=(I-D_xF)HM-D_\theta F$:
entonces $D_\theta\tilde x^*=HM$ y $G\,HM=M$.

Reemplazo del paréntesis:

> (`obs6_sigma_surjective`: para la matriz $M$ que se quiera basta $K=(I-D_xF)HM-D_\theta F$, que da
> $D_\theta\tilde x^*=HM$ y $\Sigma=M$)

### V5 — media — paper.md:6612 (fila de K.14: $\beta$, $\rho$, $a$, $b$ sin definir)

Texto: «inducción sobre $e_k\le\frac{\beta}{1-\rho}\big((1+a)^k-\rho^k\big)+\frac ba\big((1+a)^k-1\big)$».

Ninguna de las cuatro letras se define en la fila. $\rho$ y $\beta$ tienen dueño en el paper (radio
espectral, tasas de la copia lenta). En el `.v`, $\rho=1-\tfrac c2\eta$ y $\beta=\eta_sL_gd_0$. La fórmula no
agrega nada al lector de la fila: el término que importa ya está escrito después.

Reemplazo de «Con arranque rápido fuera del equilibrio, … $\big((1+a)^k-1\big)$.»:

> Con arranque rápido fuera del equilibrio, la cola geométrica del residual rápido,
> $(1-\tfrac c2\eta)^kd_0$, se suma por inducción, sin sumas (`kss_forced_gronwall`).

### V6 — media — paper.md:6376–6377 (N.1(b): una hipótesis suelta)

Texto: «Las otras dos hipótesis del Hecho 5 tienen su mitad lenta refutada».

La acotación lenta está refutada **sin** *weight decay*; con él recupera el piso por encima de
$\mu>\sup_k\Vert p_k\Vert R_E/T$ (K.4, tabla de K.13, fila 4268). El corte de la segunda pasada borró el
calificativo. La Lipschitz global sí cae con o sin él.

Reemplazo:

> Las otras dos hipótesis del Hecho 5 tienen su mitad lenta refutada: la acotación sin *weight decay*, la
> Lipschitz global con o sin él (tabla de hipótesis del Apéndice K.13).

### V7 — media — las dos notas de `sources/`, línea 10 (el contraejemplo sin $0<\eta\le1$)

Texto: «todo autovalor del paso vale $1-\eta$ y el producto es $\ge\tfrac{\sqrt{13}}{2}\eta$».

Es la clase de E1, corregida en la Observación 25 y en G.13 pero no en las notas. Con $1<\eta<2$,
$1-|\lambda|=2-\eta$ y la desigualdad falla cerca de $\eta=2$. Las dos notas llevan el mismo párrafo.

Reemplazo, en las dos:

> … con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ es $\mu=1/4$, todo autovalor del paso vale $1-\eta$ y,
> con $0<\eta\le1$, el producto es $\ge\tfrac{\sqrt{13}}{2}\eta$.

## Coherencia y lo que falta

### V8 — media — paper.md:1889 y 6426–6431 (el tablero no acotado ya no está abierto en el campo medio)

Texto (1889): «El tablero no acotado queda abierto (Apéndice N).»

N.2 dice que las Proposiciones 17 y 18 valen bajo la lectura de muestreo, «no bajo el campo medio
determinista». `stl_trajectory_rate` es justamente el campo medio determinista a $T>0$: una cota
$2m\sum_i|V_i|e^{-1/(2T)}$ en todo paso y toda celda, sin pedir tablero finito (la cabecera del `.v` lo
dice). Cierra la mitad determinista de lo que N.2 y F.1 llaman abierto. Es un eslabón de segundo orden
que la pasada no propagó.

Reemplazo de la frase de 1889:

> En el campo medio determinista, con una codificación continua, la distancia queda bajo
> $2m\sum_i\vert V_i\vert e^{-1/(2T)}$ en todo paso también en tablero no acotado, a toda $T$ chica
> (Apéndice G.11). Bajo la lectura de muestreo, el tablero no acotado queda abierto (Apéndice N).

Reemplazo en N.2, de «Abiertos: el tablero» al final del ítem:

> En el campo medio determinista la distancia de trayectorias, en cualquier tablero, la acota G.11 a toda
> $T$ chica. Abiertos: el tablero **no** acotado ($N=\infty$) bajo la lectura de muestreo y la equivalencia
> formal con el operador de punto fijo de Ferns, Panangaden y Precup (2004).

### V9 — baja — paper.md:2219–2220 y 6622 (el contraejemplo, a los dos pasos)

Texto: «la trayectoria blanda queda bajo $1/2$ a toda $T>0$ mientras la dura vale $1$».

`stl_bad_encoder_breaks_the_limit` prueba el valor del paso 2, no de toda la órbita. (Por la cuenta, vale
$1/(1+e^{1/T})$ en todo paso desde el 2, pero el archivo no lo enuncia.)

Reemplazo, en G.11 y en la fila: «la trayectoria blanda queda bajo $1/2$ al segundo paso, a toda $T>0$,
mientras la dura vale $1$».

### V10 — baja — paper.md:2303–2306 y 744 (G.13: dos lecturas de $|\lambda|$)

Texto (2304): «Una tasa asintótica $|\lambda|$ acota toda órbita, $\lVert x_k\rVert\le K|\lambda|^k\lVert x_0\rVert$».

El contraejemplo toma $|\lambda|$ como módulo de autovalor, y el paso del ejemplo es un bloque de Jordan:
$1-\eta$ no acota sus órbitas con ninguna $K$. Así el lazo habla de una tasa y el contraejemplo de otra.
El contraejemplo sigue valiendo, porque hay tasas admisibles tan cerca de $1-\eta$ como se quiera. El lazo
vale para las dos lecturas, y decirlo une el párrafo.

Reemplazo de «**El lazo asintótico.** … cuando $A_Gw=0$.»:

> **El lazo asintótico.** Si $A_Gw=0$, $(I-\eta DG)w=(1-\eta m_G)w$: $w$ es autovector del paso. Así el
> radio espectral del paso cumple $|\lambda|\ge|1-\eta m_G|$, y también toda tasa que acote sus órbitas,
> $\lVert x_k\rVert\le K|\lambda|^k\lVert x_0\rVert$, porque la órbita de $w$ es $(1-\eta m_G)^kw$. Con la
> cota, $\gamma_{\max}(1-|\lambda|)\le\eta$ cuando $A_Gw=0$, en las dos lecturas.

### V11 — baja — paper.md:6571, `coq/TEST_SUMMARY.md:268`, `sources/coq-verification-table.md:48` (Proposición 11, dos condiciones)

Texto: «$\sigma_{\min}(I-D_xF)\ge1-\Vert D_xF\Vert_2$ para toda $D_xF$».

`p11s_sigma_from_opnorm` pide $\Vert D_xF\Vert_2<1$. Y `p11s_sigma_from_form` usa la cota superior $l<1$ de
la forma cuadrática; que esa cota sea $\lambda_{\max}$ para $D_xF$ simétrica es también el teorema espectral
(la cabecera del `.v` lo dice). El ∅ de la fila nombra sólo un uso.

Reemplazo de «Además … `p11s_imag_part_form`.»:

> Además $\sigma_{\min}(I-D_xF)\ge1-\Vert D_xF\Vert_2$ si $\Vert D_xF\Vert_2<1$ (`p11s_sigma_from_opnorm`), y
> $\ge1-l$ si la forma cuadrática de $D_xF$ queda bajo $l<1$ (`p11s_sigma_from_form`), con igualdad si hay
> un autovector con autovalor $l$ (`p11s_sigma_sharp`). Las cotas compuestas son `p11s_imag_part_opnorm` y
> `p11s_imag_part_form`.

Y el ∅: «∅ el teorema espectral, en sus dos usos: $\Vert D_xF\Vert_2=\rho(D_xF)$ para $D_xF$ normal, que da
la forma $1-\rho$, y $l=\lambda_{\max}$ para $D_xF$ simétrica.»

### V12 — baja — volumen-3-identidad-y-cultura.md:121–123 (la contracción, en su lugar)

Texto: «una cantidad finita y acotada por un múltiplo de ese empujón. Recongelar es el».

En la Observación 26 la contracción ($q<1$) carga las dos conclusiones: que mover sea finito y que se
recongele. El volumen la pega sólo a recongelar.

Reemplazo de «Ahí descongelar … contracción uniforme.»:

> Ahí descongelar es sacar el estado de su equilibrio. Si el estado vuelve con una contracción uniforme,
> mover, lo que se aprende mientras vuelve, es una cantidad finita y acotada por un múltiplo de ese
> empujón. Recongelar es el reposo, al que se llega geométricamente.

### V13 — baja — paper.md:6351 (N.1(a): «la instancia de la Proposición 9»)

Texto: «⊢ con cualquier arranque rápido, salvo la instancia de la Proposición 9».

Un lector de N no sabe qué se instancia. La fila de K.14 lo dice: la contracción en la norma
$\Vert\cdot\Vert_P$ para la rama del ciclo, que pide la existencia de $P\succ0$.

Reemplazo del paréntesis:

> (◐: ⊢ con cualquier arranque rápido; falta, para la rama del ciclo de la Proposición 9, la existencia de
> la norma $\Vert\cdot\Vert_P$ en que contrae, el ∅ de Lyapunov; ver Apéndice O)

### V14 — baja — paper.md:318–319 (§2.3, Alcance)

Texto: «pero su prueba (Apéndice G.11) sólo usa que los vecindarios posibles son finitos».

Desde esta pasada la prueba de las trayectorias usa también la continuidad de la codificación. «Sólo»
quedó falso, aunque el punto (no depende de la dimensión) sigue en pie.

Reemplazo: «pero su prueba (Apéndice G.11) no usa la dimensión: usa que los vecindarios posibles son
finitos».

### V15 — baja — `coq/TEST_SUMMARY.md:267` y `:270` (letras sueltas)

Texto (267): «con $B(T)=m\cdot2V e^{-1/(2T)}$ bajo el radio de continuidad».

$V$ suelto no es nada; el paper escribió $\sum_i|V_i|$ por eso. Reemplazo: «con
$B(T)=2m\sum_k\vert V_k\vert\,e^{-1/(2T)}$ bajo el radio de continuidad». En 270, $\beta$ y $\rho$ son las del
`.v`; basta agregar «($\rho=1-\tfrac c2\eta$, $\beta=\eta_sL_gd_0$)» tras la recurrencia.

### V16 — baja — paper.md:6596 (fila del Corolario 3: nombres de otro resultado)

Texto: «(`corolario2_LQ_value`, `corolario2_LQ_bivector`, `corolario2_A_zero_iff`)».

Los tres lemas de `BivectorLagrange.v` prueban la forma cerrada del Corolario 3, pero su nombre dice
Corolario 2, que en el paper es otro resultado (las escalas se acoplan, 4028). La fila es correcta; el
nombre engaña a quien busque en Coq. **Pendiente para la sesión principal**: renombrar los lemas por la
matemática (p. ej. `lq_bivector_value`), lo que además baja el techo de `test_layers.py`.

## Sin hallazgo

- Hautus (1969): «*Indagationes Mathematicae* (Proc. Nederl. Akad. Wetensch., Ser. A), 72(5), 443–448» es
  la numeración con que ScienceDirect lista el volumen de *Proceedings*. No se pudo confirmar contra la
  fuente desde aquí; si la sesión principal la confirma, conviene agregar el DOI.
- Prosa: ninguna línea nueva habla del proceso, ni lleva fecha o «corregido». La única frase sobre el
  texto es «La última frase también.» (V3).
