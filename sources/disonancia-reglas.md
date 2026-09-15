src: idea del usuario, 2026-07-09 (checkpoint, sin destilar del todo)
title: Disonancia entre reglas — trabajo futuro, no desarrollado
o/: Claude Code

# Disonancia como relación entre la regla de P y la regla de E

**Trabajo futuro.** No está construido; esta nota fija qué existe realmente en la
literatura, qué hay ya en el paper que podría servir de andamiaje, y por qué no alcanza
todavía para una proposición.

## 1. El origen de la idea

El usuario señaló <https://aatishb.com/dissonance/>, la demostración interactiva de Aatish
Bhatia de la curva de disonancia sensorial entre dos tonos puros (y, para espectros
arbitrarios, la generalización de Sethares) y <https://sethares.engr.wisc.edu/ttss.html>,
la página de William Sethares sobre *Tuning, Timbre, Spectrum, Scale*. Ninguna de las dos
es una fuente académica citable por sí misma (son páginas web/demos), pero ambas apuntan a
trabajo real y sí citable:

- **Plomp, R. y Levelt, W. J. M. (1965).** Tonal consonance and critical bandwidth.
  *Journal of the Acoustical Society of America*, 38(4), 548–560.
  doi:10.1121/1.1909741 — el hallazgo empírico original: la disonancia entre dos tonos
  puros es máxima cuando su diferencia de frecuencia es aproximadamente un cuarto del
  ancho de banda crítico del oído, y decae a cero fuera de esa banda (consonancia).
- **Sethares, W. A. (2005).** *Tuning, Timbre, Spectrum, Scale* (2ª ed.). Springer.
  ISBN 978-1-85233-797-1 — generaliza la curva de Plomp–Levelt a espectros arbitrarios
  (no sólo tonos puros): la disonancia total de dos espectros es una suma de curvas de
  disonancia par a par sobre todas las parciales de ambos, función cerrada de las
  frecuencias y amplitudes.

## 2. La pregunta del usuario

¿Puede la interacción entre la regla de $P$ y la regla de $E$ (§2.2, §4.5 del paper)
leerse como una disonancia, en el sentido de Plomp–Levelt/Sethares? Es decir: ¿existe una
curva $d(\text{regla}_P, \text{regla}_E)$, máxima para cierta relación entre ambas reglas
y mínima (consonante) para otras, análoga a la curva de disonancia entre dos tonos?

## 3. Por qué no es inmediato

La disonancia de Plomp–Levelt/Sethares es una función de **dos frecuencias** (o dos
espectros de frecuencias): mide el conflicto entre **dos osciladores**. Para trasladarla,
cada regla necesitaría su propia frecuencia característica. El paper sí tiene una
frecuencia exacta —$\omega=\sqrt{2/D}$, Proposición 8(iv)— pero es la frecuencia del
**juego lento acoplado en su conjunto** (el ciclo de $\theta=(\theta_P,\theta_E)$
alrededor del punto estacionario), no una frecuencia propia de $\theta_P$ y otra,
distinta, de $\theta_E$. No hay en el paper, tal como está, dos osciladores separados que
comparar.

## 4. Lo que se necesitaría (no hecho)

1. Generalizar el caso lineal-cuadrático (Proposición 8) a una capa rápida donde cada
   jugador tenga su propio término oscilatorio con frecuencia propia
   $\omega_P \neq \omega_E$ antes del acoplamiento —algo más rico que la matriz
   $M=\begin{pmatrix}0&a_0\\c_0&0\end{pmatrix}$ actual, que no separa frecuencias propias
   por jugador—.
2. Sólo entonces preguntar si una curva tipo Sethares de $(\omega_P,\omega_E)$ —máxima
   lejos de razones simples $\omega_P/\omega_E\in\{1,2,3/2,\dots\}$— predice algo real
   sobre la estabilidad o el régimen del juego lento (Teorema 1, Proposición 7).
3. Decidir qué desempeña el papel de "amplitud"/"timbre" de cada regla (Sethares pesa
   cada pareja de parciales por sus amplitudes) — candidato: la norma de $\theta_X$ o de
   $\nabla_{\theta_X}\mathcal{F}_X$, sin verificar.

Nada de esto está construido. No se afirma ninguna relación entre disonancia musical y
estabilidad de reglas: es una analogía con un puente pendiente de construir, señalada
como problema abierto (paper §5, ítem 6).

## 5. Conexión con lo ya construido

Si el Apéndice E (`sources/algebra-clifford.md` §5) se lee como "acoplamiento entre dos
objetos de dos jugadores", la disonancia sería un candidato *alternativo* de lectura al
bivector $\kappa$ — pero mide algo distinto (conflicto entre frecuencias de oscilación,
no ángulo entre vectores estáticos $b^P,b^E$). No se identifican; son dos propuestas de
lectura independientes sobre el mismo par de reglas, ninguna demostrada.

## 6. Por qué la Proposición 8 no puede dar las dos frecuencias — no es que falte, es
que el sistema es demasiado chico (2026-07-27)

**Disparador.** `sources/metrica-adaptacion-agente-entorno-gemini.md` (sesión Gemini
sobre "vector $p$ en matriz-entorno $E$") volvió a plantear la posibilidad de leer
$t=E\cdot p$ como una fuente de frecuencias — no cierra el hueco de esta nota (sigue
siendo una única transformación lineal, no dos osciladores; ver el archivo citado, su
propia sección de integración), pero motivó revisar §4 con más cuidado: ¿por qué,
exactamente, la Proposición 8 no da $\omega_P\neq\omega_E$?

**Hallazgo (creativo → riguroso, autocontenido, no necesita Coq — es álgebra lineal
elemental ya usada en todo el proyecto).** No es que la Proposición 8 "todavía" no dé
dos frecuencias: **no puede**, tal como está formulada, porque su espacio de estados es
demasiado chico.

- La Proposición 8 fija $\theta_P,\theta_E\in\mathbb R$ (escalares): el Jacobiano $J$ del
  juego lento es $2\times2$.
- Un autovalor complejo de una matriz **real** siempre viene acompañado de su
  conjugado (coeficientes del polinomio característico son reales). Una matriz
  $2\times2$ tiene exactamente **dos** autovalores; si son complejos, son
  necesariamente ese único par conjugado $\alpha\pm i\omega$ — no hay lugar para una
  tercera o cuarta raíz que traiga una segunda frecuencia independiente. Es
  exactamente el mecanismo detrás de $\mathrm{spec}(J)=\{\pm i\omega\}$,
  $\omega=\sqrt{2/D}$ (Proposición 8(iv)): **un** par, porque sólo hay espacio para uno.
- Por tanto **ningún** rediseño de $a_0,c_0$ dentro del caso $2\times2$ puede producir
  $\omega_P\neq\omega_E$ — no es un límite de la parametrización actual, es un límite de
  la dimensión.

**Lo que sí permite el marco general.** El Teorema 1 (paper §2.2, L533) no fija
$\theta_P,\theta_E$ a $\mathbb R$: son $\theta_P\in\mathbb R^{m_P}$,
$\theta_E\in\mathbb R^{m_E}$, con $m_P,m_E$ libres. La restricción a escalares es sólo
de **esta instancia LQ concreta**, no de la teoría. Con $m_P,m_E\ge2$, $J$ es al menos
$4\times4$ y **puede** tener dos pares conjugados distintos —genéricamente lo hace, en
el límite de acoplamiento débil donde $J\to\mathrm{blockdiag}(J_P,J_E)$ con
$J_P,J_E$ cada uno $2\times2$ y su propio $\omega_P,\omega_E$—.

**Lo que esto NO hace.** No construye la instancia LQ de $m_P=m_E=2$ (elegir los
Hessianos/acoplamientos concretos, verificar que el par de frecuencias sobrevive al
acoplamiento fuerte y no colapsa en resonancia, y sólo entonces preguntar si Sethares
mide algo real) — sigue siendo trabajo futuro, ahora con un blanco preciso en vez de
vago. Tampoco se probó el caso genérico de acoplamiento fuerte (el límite débil es el
único caso donde "dos pares distintos" se sigue por continuidad simple; con
acoplamiento fuerte, los pares pueden fusionarse — lo que, de hecho, sería la lectura
más interesante para Sethares: el "cruce evitado" entre modos normales es exactamente el
tipo de fenómeno que la curva de disonancia predice como máximo conflicto).

**Estatus:** hallazgo estructural (por qué, no sólo que), autoconsistente, no aplicado a
`paper.md` como resultado nuevo — pero sí usado para **precisar** (no expandir) la
redacción de §5 ítem 6 del paper: ver ese ítem, ahora dice "$2\times2\Rightarrow$ un
único par conjugado" en vez del genérico "Proposición 8 no lo da". Cambio de precisión,
no de contenido; el ítem sigue abierto.

## 7. Por qué $m_P,m_E\ge2$ debería alcanzar — y un intento fallido de construirlo
(2026-07-28)

**Disparador.** "¿Qué habilita §6?" — seguir el proceso creativo→riguroso→adversarial un
paso más, ahora que §6 dio un blanco preciso (`m_P,m_E\ge2`) en vez de uno vago.

### 7.1 Conexión creativa: el paper ya tiene la maquinaria que explica *por qué* $m=2$ está
atascado en una frecuencia

El bivector `B_A` (Lema 3, Corolario 2, Apéndice L) identifica la parte antisimétrica `A`
de `J` con un elemento de `$\Lambda^2(\Theta)$`. Para la Proposición 8, `$\Theta=\mathbb
R^2$`, y `$\Lambda^2(\mathbb R^2)$` es **1-dimensional** — un solo plano de rotación, una
sola frecuencia. Es la razón estructural detrás del hallazgo de §6, no sólo una
coincidencia de conteo: `$\mathrm{spec}(J)=\{\pm i\omega\}$` en Proposición 8(iv) tiene un
único par porque **no hay lugar** para un segundo. `$\Lambda^2(\mathbb R^4)$`
($m_P=m_E=2$) es **6-dimensional** — espacio para dos planos de rotación independientes.
Todo antisimétrico real se descompone (ortogonalmente, exacto) en esa cantidad de bloques
$2\times2$, cada uno con su propia frecuencia angular — forma canónica clásica para
matrices antisimétricas, no maquinaria nueva.

### 7.2 Riguroso: el blanco correcto es la rebanada $S_J\equiv0$, no el caso general

En el filo "ciclo exacto" de Proposición 8 ($c_0-a_0=2$, $\mathrm{tr}(S_J)=0$), $J=A$
exactamente. Generalizado a $m=4$: si $S_J\equiv0$ (la rebanada de codimensión análoga a
$c_0-a_0=2$), entonces $J=A$ es antisimétrico $4\times4$ puro, y su espectro es **exacto**:
dos pares conjugados $\pm i\omega_1,\pm i\omega_2$, genéricamente distintos ($\omega_1=
\omega_2$ es una condición de medida cero sobre los 6 parámetros libres de $A$). Esto
evita por completo el problema de perturbación de autovalores que haría falta para el
caso mixto $S_J\neq0$ — es álgebra lineal pura, sin aproximación.

### 7.3 Chequeo adversarial (a mí mismo, antes de sobrevender): "dos frecuencias" no es
"una frecuencia por jugador"

Que existan dos frecuencias no implica que cada una sea identificable como "la de P" o
"la de E" — eso es lo que la curva de disonancia tipo Sethares necesita (dos
**osciladores** distinguibles, no sólo un sistema conjunto con dos armónicos). Los dos
planos de rotación de un `A` genérico $4\times4$ mezclan coordenadas de $\theta_P$ y
$\theta_E$ arbitrariamente — nada obliga a que un plano sea "puro P" y el otro "puro E".

**Primer instinto, revisado y corregido:** pensé que esto era un obstáculo estructural
—que el bloque propio $A_{PP}$ (restringido a las dimensiones propias de $\theta_P$) debía
anularse por el teorema de Schwarz (las derivadas parciales cruzadas de una $F_P$ suave
conmutan, así que cualquier Hessiano es simétrico). **Es un error**: la Proposición 12 ya
establece que `A` viene enteramente de `$\Sigma:=G\cdot\partial_\theta x^*$` (el término de
sensibilidad de la capa rápida), no de los Hessianos congelados `H` (que sí son siempre
simétricos y no aportan nada a `A`). `$\Sigma$` no es el Hessiano de nada — es una
sensibilidad mediada por la capa rápida —, así que su bloque propio no está obligado a ser
simétrico. Un `$A_{PP}\neq0$` (frecuencia propia de P, sin necesitar acoplamiento cruzado)
no está descartado por ningún teorema ya probado en el paper.

### 7.4 Intento de construcción explícita — fallido, pero informativo

Intento más barato: mantener la capa rápida $x=(x_P,x_E)\in\mathbb R^2$ **igual** que en la
Proposición 8, y sólo darle a cada jugador un segundo parámetro de regla
($\theta_{P1},\theta_{P2}$ en vez de un solo $\theta_P$), entrando linealmente:
$$x_P^{t+1} = a_0 x_E^t + \theta_{P1} + b_0\theta_{P2}, \qquad
x_E^{t+1} = c_0 x_P^t + \theta_{E1} + d_0\theta_{E2}.$$
Con $F_P,F_E$ idénticas a la Proposición 8. Cómputo directo (mismo método que la
Proposición 8, sustituyendo $\theta_P\to\theta_{P1}+b_0\theta_{P2}$,
$\theta_E\to\theta_{E1}+d_0\theta_{E2}$): el gradiente propio de $P$ resulta
$\nabla_{\theta_P}F_P = g_P\cdot(1,b_0)$ — **siempre a lo largo de la misma dirección
fija** $(1,b_0)$ en el plano $\theta_P$, sin importar el punto. El Hessiano propio
$\partial^2_{\theta_P}F_P$ es entonces de **rango 1**, no rango 2: los dos parámetros
$\theta_{P1},\theta_{P2}$ son, en efecto, un solo grado de libertad reparametrizado
(`$\theta_{P1}+b_0\theta_{P2}$` es la única combinación que importa). Este intento
**colapsa** al caso $m=2$ de siempre, sólo que escrito con más símbolos — no construye
nada nuevo.

**Por qué falla, en una frase:** agregarle a un jugador un segundo *canal lineal* hacia la
misma capa rápida escalar no le da una dirección propia genuinamente nueva; para que
$A_{PP}\neq0$ tenga contenido real, la capa rápida de cada jugador necesita **su propia**
dimensión ($x_P\in\mathbb R^2$, no $\mathbb R$) — expandir sólo la regla, dejando el estado
rápido en $\mathbb R^2$ total, no alcanza. Esto es más grande que el intento barato: exige
rehacer la capa rápida completa (forma cerrada del equilibrio, $D_\theta x^*$, $G$) en
$\mathbb R^4$, esencialmente una nueva Proposición 8 a mayor escala.

### 7.5 Estatus (2026-07-28)

Progreso real, no cerrado: (a) razón estructural clara de por qué $m=2$ da una sola
frecuencia (§7.1, reutiliza Apéndice L, ya probado); (b) blanco reducido a la rebanada
$S_J\equiv0$ donde el espectro es exacto, no perturbativo (§7.2); (c) la lectura "una
frecuencia por jugador" no está descartada por ningún teorema del paper, corrigiendo un
primer instinto equivocado (§7.3); (d) un camino barato de construcción —agregar un
segundo parámetro lineal por jugador sin expandir la capa rápida— **descartado**, con la
razón exacta por la que colapsa (§7.4). Lo que falta: una capa rápida genuinamente
$\mathbb R^4$ (dos componentes de estado por jugador), construida y resuelta en forma
cerrada como la Proposición 8, con $S_J\equiv0$ y $A_{PP},A_{EE}\neq0$ verificados. Es un
proyecto del tamaño de la propia Proposición 8, no un ajuste menor. No hecho aquí; no
aplicado a `paper.md`. Ningún chequeo adversarial independiente (agente separado)
todavía — sólo autocrítica en línea (§7.3). Sin Coq: no hay instancia concreta que
verificar todavía.

## 8. La capa rápida $\mathbb R^4$ — construida, $A_{PP},A_{EE}\neq0$ verificado; $S_J\equiv0$
con frecuencias distintas, sólo sugerido, no cerrado (2026-07-28)

**Disparador.** "Follow the process" sobre §7.5's blanco preciso: construir la capa
rápida $2\times2$ por jugador que §7.4 mostró necesaria.

### 8.1 La construcción

Generalización directa de Proposición 8 con $x_P,x_E,\theta_P,\theta_E\in\mathbb R^2$ y
matrices de acoplamiento $A_0,C_0\in\mathbb R^{2\times2}$ (en vez de escalares $a_0,c_0$):
$$x_P^{t+1}=A_0x_E^t+\theta_P,\qquad x_E^{t+1}=C_0x_P^t+\theta_E,$$
$$\mathcal F_P=\tfrac12\|x_P^+-x_E\|^2,\qquad \mathcal F_E=\tfrac12\|x_E^++x_P\|^2.$$
Mismo molde que Proposición 8, con normas vectoriales en vez de cuadrados escalares.

### 8.2 $A_{PP},A_{EE}\neq0$ — **ERROR, corregido 2026-07-28 (tercera pasada). El
resultado correcto es $A_{PP}\equiv A_{EE}\equiv0$, siempre, y es demostrable.**

**No se borra el error — se deja visible, con la corrección al lado, per la disciplina
de este proyecto.** El texto original de esta subsección afirmaba:

> *A mano (siguiendo Proposición 12: $A=\tfrac12(\Sigma-\Sigma^\top)$,
> $\Sigma=G\cdot\partial_\theta x^*$, $H$ no aporta): con
> $A_0=\begin{pmatrix}0&\alpha\\0&0\end{pmatrix}$,
> $C_0=\begin{pmatrix}0&0\\\gamma&0\end{pmatrix}$ (triangulares estrictas),
> $A_{PP}=\frac{\gamma}{2(1-\alpha\gamma)}\begin{pmatrix}0&1\\-1&0\end{pmatrix}$,
> $A_{EE}=\frac{\alpha}{2(1-\alpha\gamma)}\begin{pmatrix}0&1\\-1&0\end{pmatrix}$.
> Verificado numéricamente (Jacobiano por diferencias finitas, $\alpha=0.7,\gamma=0.4$):
> coincide con la fórmula a $10^{-7}$.*

**Esto es falso, y se puede demostrar que es falso con un argumento de tres líneas —
no una instancia particular donde el álgebra salió mal, sino un teorema general que la
construcción entera de §8.1 no puede evitar.**

**Demostración (Clairaut/Schwarz, no requiere Coq — es cálculo elemental).** Bajo
gradient play puro (cada jugador sigue $\dot\theta_P=-\nabla_{\theta_P}\mathcal F_P$,
$\dot\theta_E=-\nabla_{\theta_E}\mathcal F_E$, exactamente el marco de la Proposición
12), el bloque $J_{PP}$ del Jacobiano del juego lento es, por definición,
$J_{PP}=-\partial^2\mathcal F_P/\partial\theta_P\partial\theta_P$ — el bloque diagonal
del Hessiano **total** de $\mathcal F_P$ vista como función de **todo** $\theta$
(sustituyendo el punto fijo $x^*(\theta)$ ya resuelto, exactamente como Lema 2(i)/
Proposición 12 definen $D_\theta x^*$). Por Clairaut, las derivadas segundas mixtas de
cualquier función escalar suave conmutan — **todo** bloque diagonal de **todo** Hessiano
de una función escalar es simétrico, sin excepción, para cualquier $\mathcal F_P$ suave,
no sólo la cuadrática de §8.1. Por tanto $J_{PP}=J_{PP}^\top$ y
$A_{PP}=\tfrac12(J_{PP}-J_{PP}^\top)\equiv0$ — idénticamente, para **cualesquiera**
$A_0,C_0$ (no sólo el caso triangular) y **cualquier** forma cuadrática $\mathcal F_P$
(no sólo $\|\cdot\|^2$, incluida la versión con pesos $Q_P$ que §8.5 explora). Simétrico
para $A_{EE}$.

**Esto en realidad afina la Proposición 12(i) del paper, no la contradice.** La
Proposición 12(i) ya dice "$H$ no aporta nada a la parte antisimétrica" — este argumento
muestra algo más, **válido en esta construcción y no en general**: acá tampoco los
bloques diagonales de $\Sigma=G\,\partial_\theta x^*$ aportan, porque acá $J_{PP}$ tiene
forma de congruencia $-D_P^\top Q_P D_P$ con $Q_P$ simétrica, y $D^\top Q D$ es simétrica
cuando $Q$ lo es (`coq/theories/DisonanciaBlockSymmetry.v`). Bajo esa forma, la parte
antisimétrica de $J$ vive exclusivamente en los bloques cruzados
$A_{PE}=-A_{EP}^\top$. **⚠ No generalizar** (corregido 2026-09-02): sin la forma de
congruencia el enunciado es falso, y el argumento por Clairaut/Schwarz **no** lo salva —
$J_{XX}$ no es un bloque de ningún Hessiano, porque el campo lento es el gradiente miope
(le falta $(\partial_{\theta_X}x^*)^\top\nabla_x\mathcal F_X$, la omisión que la
Proposición 6(iii) del paper nombra), y el Lema 2(ii) del paper afirma lo contrario ("ni
los diagonales son simétricos"). Esto es consistente con el propio
Corolario 2/Proposición 13 del paper ($m=2$: un único bivector $B_A$, no hay bloque
"propio" que romper porque con $m=2$ sólo hay un bloque, punto).

**Verificado dos formas independientes (2026-07-28), no una:** (i) fórmula cerrada por
bloques ($J_{PP}=-D_P^\top Q_P D_P$ con $D_P:=\partial(x_P^*-x_E^*)/\partial\theta_P$)
evaluada en 2000+ instancias aleatorias de $(A_0,C_0,Q_P,Q_E)$, $\max|A_{PP}|,
\max|A_{EE}|<10^{-10}$ en todas; (ii) diferencias finitas centradas de segundo orden
directamente sobre $\mathcal F_P(\theta)$ (sin pasar por la fórmula de bloques),
confirmando simetría del Hessiano a $10^{-6}$. Ambas contradicen el $10^{-7}$ que el
texto original afirmaba haber verificado — la verificación original tenía un error no
identificado (índices, o cierre incompleto del punto fijo acoplado al diferenciar); no
se pudo determinar cuál exactamente sin el código original, pero el resultado correcto
no admite duda: es Clairaut, no una medición.

**Verificado una tercera forma, en Coq (2026-07-28, misma sesión):**
`coq/theories/DisonanciaBlockSymmetry.v` prueba el hecho algebraico exacto detrás de
Clairaut acá — sin cálculo, sin punto fijo, sólo álgebra de matrices $2\times2$: para
cualquier $D$ y cualquier $Q$ simétrica, $(D^\top QD)_{12}=(D^\top QD)_{21}$
(`DtQD_symmetric_when_Q_symmetric`), con el mecanismo general expuesto aparte
(`DtQD_gap_is_asymmetry_times_det`: la brecha entre ambas entradas es exactamente
$(q_{12}-q_{21})\det(D)$, cero para cualquier $D$ en cuanto $Q$ es simétrica — ni
siquiera hace falta $D$ invertible). Compila limpio, 0 `Admitted`, 3 `Qed`
(`check.sh theories/DisonanciaBlockSymmetry.v`, código de salida 0). Esta es, de las
tres verificaciones, la más fuerte: no depende de ningún parámetro numérico particular
ni de tolerancia — es la identidad algebraica para **todo** $D,Q$ simultáneamente.

**Qué sobrevive de §8.2 y qué no.** No sobrevive: la fórmula cerrada citada arriba, ni
la conclusión "¿$A_{PP}\neq0$ alcanzable? — sí". Si sobrevive, reforzada: la pregunta de
fondo (§7, §7.4) de si $m_P,m_E\ge2$ da algo que $m=2$ no puede — la respuesta ahora es
más precisa: **no vía los bloques propios** —en esta construcción, por la forma de
congruencia de $J_{PP}$; no por Clairaut, ver la corrección de §8.2— sólo vía el bloque
cruzado $A_{PE}$, que sigue siendo libre. Ver §8.5 para la búsqueda rehecha con esto en
claro, y §8.6 para el efecto en cascada sobre §9.

### 8.3 $S_J\equiv0$ con frecuencias distintas — sugerido, NO cerrado (búsqueda numérica,
no confiable todavía) — **valores numéricos bajo sospecha, ver nota 2026-07-28**

> **Nota de corrección (2026-07-28).** Los valores de esta subsección
> ($A_{PP}=-A_{EE}$ "en magnitud", autovalores $\pm0.629i$; la corrida con dos módulos
> $\{0.005,0.053\}$) se calcularon con el mismo método de Jacobiano cuyo resultado de
> referencia §8.2 demostró ahora ser incorrecto (Clairaut da $A_{PP}\equiv A_{EE}\equiv0$
> siempre, no los valores no nulos que se reportaban). No se puede confirmar ni refutar
> los números específicos de abajo sin el código original — quedan como **no
> verificados**, ni aplicados en ningún lado. Ver §8.5 para la búsqueda rehecha con
> Jacobiano verificado dos formas independientes, y §8.6 para el efecto en §9.

Con el ejemplo triangular de 8.2, $S_J\neq0$ (verificado: no está en el filo). Una
búsqueda numérica (Gauss-Newton propio, sin `scipy` disponible en este entorno) sobre
$A_0,C_0$ generales ($8$ parámetros libres) para forzar $S_J\equiv0$:

- **Con arranque simétrico:** converge limpio ($\|S_J\|<10^{-10}$) pero a una solución
  **degenerada** —$A_{PP}=-A_{EE}$ en magnitud, autovalores $\pm0.629i$ con
  multiplicidad 2, **una sola frecuencia**, no dos—. La optimización, sin nada que la
  empuje a la asimetría, encuentra la solución simétrica más cercana al arranque.
- **Con arranque asimétrico:** una corrida encontró autovalores con dos módulos
  distintos ($|\mathrm{Im}\,\lambda|\in\{0.005,0.053\}$, genuinamente dos frecuencias)
  — pero **no convergió limpio** ($\|S_J\|\approx0.05$, no $\approx0$; partes reales de
  los autovalores no nulas, $\approx\pm0.01$–$0.05$) y los parámetros crecieron a
  valores grandes ($|A_0|,|C_0|\sim20$–$30$), señal de un óptimo mal condicionado, no de
  una instancia limpia.

**No se afirma un resultado acá.** Lo que 8.3 muestra es sugerente —dos frecuencias con
$S_J$ chico parecen coexistir en algún lugar del espacio de parámetros— pero **no** una
instancia verificada: la búsqueda de fuerza bruta sobre 8 parámetros simultáneos no es
confiable (mal condicionamiento, sin garantía de convergencia al filo exacto). El
siguiente paso correcto no es más fuerza bruta: es imponer $S_J\equiv0$ **analíticamente**
primero (como restricción simbólica sobre $A_0,C_0$, generalizando $c_0-a_0=2$) y recién
ahí buscar, entre los parámetros que sobran, dónde $A_{PP}\neq A_{EE}$ — no hecho aquí.
(Esta última frase resultó, además, estar mal planteada: §8.2 corregido muestra que
$A_{PP}\neq A_{EE}$ nunca es alcanzable por construcción — el objetivo correcto, per
§8.5, es rango$(A_{PE})\ge2$, no $A_{PP}\neq A_{EE}$.)

### 8.4 Estatus (superado por §8.5-§8.6, dejado para trazabilidad)

**Progreso real:** 8.2 cierra, con fórmula cerrada y verificación numérica, la pregunta
que §7.5 dejaba como "lo que falta" — la capa rápida $\mathbb R^4$ SÍ da
$A_{PP},A_{EE}\neq0$ independientes. **No cerrado:** el filo $S_J\equiv0$ con frecuencias
genuinamente distintas — 8.3 es evidencia sugestiva de una búsqueda numérica no
confiable, no una instancia. No aplicado a `paper.md` — ni siquiera como candidato: 8.3
no alcanza el estándar de este proyecto para citarse como hallazgo. Sin Coq (nada aún
verificado en forma cerrada que valga la pena mecanizar). Sin chequeo adversarial
independiente. Siguiente paso, concreto: resolver $S_J\equiv0$ simbólicamente para $A_0,
C_0$ generales antes de volver a buscar numéricamente.

> **Este estatus ya no es correcto — ver §8.5.** "8.2 cierra... SÍ da $A_{PP},A_{EE}\neq0$
> independientes" es exactamente lo que la corrección de 2026-07-28 revierte. Dejado sin
> borrar, con este señalador, per la disciplina del proyecto contra el borrado
> silencioso.

### 8.5 Mold enriquecido, Jacobiano correcto, búsqueda rehecha (2026-07-28)

**Disparador.** "Follow the process", con la instrucción del usuario de intentar un
mold genuinamente distinto (no más parámetros en el mismo acoplamiento lineal) — la
recomendación exacta que §9.4 (corregida) ya había dejado como candidato: forma
cuadrática $\mathcal F_X$ con pesos propios $Q_P,Q_E$ (simétricas $2\times2$, no sólo
$\|\cdot\|^2$), en vez de más entradas en $A_0,C_0$. Al construir el Jacobiano correcto
para este mold —cerrado por bloques, verificado contra diferencias finitas centradas
directamente sobre $\mathcal F_P,\mathcal F_E$ a $\max|{\cdot}|<10^{-9}$— apareció la
corrección de §8.2 (ver ahí la demostración completa).

**Con el error corregido, la pregunta correcta ya no es "$A_{PP}\neq A_{EE}$" (imposible,
Clairaut) sino: dado $A=\begin{pmatrix}0&B\\-B^\top&0\end{pmatrix}$ (forzado por
$A_{PP}=A_{EE}=0$), con $B:=A_{PE}\in\mathbb R^{2\times2}$ — los autovalores de esta $A$
son $\pm i\sigma_1(B),\pm i\sigma_2(B)$ (valores singulares de $B$; hecho estándar para
bloques antisimétricos de esta forma) — ¿existe, sujeto a $S_J\equiv0$, algún punto con
$\sigma_1(B)\neq\sigma_2(B)$ (dos frecuencias genuinas) en vez de $\sigma_2(B)=0$ (una
sola)?**

**Búsqueda (Gauss-Newton propio, Jacobiano cerrado por bloques —no diferencias finitas
anidadas—, 14 parámetros libres: $A_0,C_0$ [8] $+\,Q_P,Q_E$ simétricas [6]) con
normalización $\|B\|_F=1$ fija (para evitar el colapso trivial $J\equiv0$, que domina
sin esa normalización — primer intento sin normalizar, 25/25 corridas convergentes
colapsaron a $B\equiv0$ también):**

**Resultado: 25/60 arranques convergen limpio a $S_J\equiv0$ ($\max|S_J|<10^{-9}$,
típicamente $<10^{-12}$), y en **las 25**, sin excepción, $\sigma_2(B)/\sigma_1(B)<
10^{-9}$ — $B$ colapsa a **rango 1** en cada solución encontrada.** Ningún arranque dio
dos valores singulares comparables. El mecanismo exacto no está probado (se investigó:
en la solución examinada, $D_P$ y $S_E$ tienen un valor singular pequeño pero no
exactamente nulo —$\sim10^{-3}$ tras converger a tolerancia $10^{-9}$—, junto con $Q_P,
Q_E$ indefinidas con un autovalor pequeño —consistente con una cancelación de
$D_P^\top Q_PD_P=0$ vía una dirección casi-nula compartida entre ambos factores, no vía
un solo factor exactamente singular; no se llegó a una prueba limpia de por qué rango$(B)
\le1$ en $S_J=0$, sólo a evidencia numérica consistente y a un candidato de mecanismo).

**Estatus.** Resultado **negativo, esta vez sobre un mold genuinamente más rico** (14
parámetros contra los 8 anteriores, con 4 grados de libertad de sobra tras las 10
restricciones de $S_J=0$, no $-2$ como antes) — y aun así, cero de 25 soluciones rompe
la degeneración. Más fuerte evidencialmente que §8.3 original (que nunca tuvo una
corrida limpia con dos frecuencias) y más limpio metodológicamente (Jacobiano cerrado
por bloques, no diferencias finitas anidadas —el primer intento con éstas se colgó por
costo computacional—). No prueba que **ningún** mold puede dar dos frecuencias — sólo
que este, enriquecido con pesos cuadráticos, tampoco lo logra.

**Siguiente paso real — hecho (2026-07-29).** `sources/disonancia-rango-ape-demostrado.md`
prueba rango$(B)\le1$ **analíticamente**, no sólo numéricamente: $J_{PP}=0$ con $Q_P\neq0$
fuerza $D_P$ singular (demostrado, Coq-verificado en
`coq/theories/CongruenceForcesSingular.v`), lo que fuerza rango$(J_{PE})\le1$, y bajo
$S_J=0$ completo $A_{PE}=J_{PE}$ exactamente — cadena completa, cierra el "mecanismo no
probado" de arriba. La otra generalización de §9.4 (capa rápida $3$D por jugador) sigue
sin intentar.

### 8.6 Efecto en cascada sobre §9 — qué sigue en pie y qué no

**Todo §9 (9.1–9.8) se escribió sobre la premisa de §8.2 —que $A_{PP},A_{EE}$ podían ser
no nulos e independientes— sin saber que era falsa. Esto cambia qué significa cada
hallazgo, no necesariamente si es correcto:**

- **§9.1 (von Neumann–Wigner, no-crossing).** El diagnóstico en sí —una familia
  hermítica-tipo de un parámetro necesita dos condiciones para degenerar— sigue siendo
  matemáticamente válido como herramienta. Pero el objeto al que se aplicaba (la
  degeneración de $A_{PP}$ vs $A_{EE}$) ya no es el objeto correcto: con
  $A_{PP}\equiv A_{EE}\equiv0$ probado, la "degeneración" real a explicar es
  $\sigma_1(B)=\sigma_2(B)$ (o $\sigma_2(B)=0$) del bloque cruzado — von Neumann–Wigner
  puede seguir aplicando ahí, no verificado todavía.
- **§9.2/§9.3 (rango 7 de 8, curva con $A_{PP}=-A_{EE}$ exacto).** Los **números**
  ($10^{-15}$ a lo largo de la curva) son ahora sospechosos por la misma razón que 8.3
  —posible mismo Jacobiano con error—, pero la **conclusión cualitativa** (degeneración
  persistente) resultó, con Jacobiano verificado y un mold más rico, **igual de
  cierta, por una razón más limpia y ahora demostrada, no sólo observada**
  (rango$(A_{PE})\le1$ bajo $S_J=0$, probado analíticamente y en parte en Coq —
  `sources/disonancia-rango-ape-demostrado.md`, 2026-07-29) — no una coincidencia frágil
  de una búsqueda, una consecuencia forzada de la estructura del problema.
- **§9.4 (corregida en esta misma sesión antes de este hallazgo)** ya había identificado
  correctamente que hacía falta "otro molde, no más parámetros en el mismo" — la
  búsqueda de 8.5 es exactamente ese molde, y **confirma** la predicción de §9.4 sobre
  la necesidad de un cambio estructural, aunque con un resultado igual de negativo.
- **§9.7/§9.8 (correspondencia de Kalman/codimensión, nombre KKT).** El **aparato**
  (Jacobiano de restricción, rango, codimensión de generación, nombre correcto del
  fenómeno) sigue siendo válido en abstracto — es matemática general sobre mapas de
  restricción, no depende de qué función concreta se restringe. Pero el **funcional
  específico** que se decía anulado ($f=A_{PP}-A_{EE}$) es ahora la función cero
  **trivialmente, en todas partes, no sólo en la curva** —así que §9.7(b)'s "hallazgo
  más fino" (el gradiente de $f$ alineado con el núcleo) es **vacuo**: el gradiente de
  la función cero es cero, trivialmente ortogonal a cualquier cosa, no por una alineación
  interesante. **El aparato de §9.7/9.8 debería re-aplicarse al funcional correcto**
  —$\sigma_1(B)-\sigma_2(B)$, o $\det(B)$— no rehacerse desde cero, sólo re-apuntarse.
  No hecho en esta sesión — candidato directo para la próxima.

**Qué NO se afirma.** Esto no es una purga completa de §9 — es un mapa honesto de qué
sobrevive (el marco conceptual, la conclusión cualitativa de degeneración, la
corrección de §9.4) y qué no (los números específicos de §9.2/9.3, el funcional
estudiado en §9.7/9.8). No aplicado a `paper.md` — nunca lo estuvo. Ver
`NUCLEO.md §12` y `sources/coq-verification-table.md` para las entradas que este
hallazgo hace obsoletas — actualizadas en la misma sesión.

## 9. Bibliografía de mecánica cuántica para el problema de §8.3 (2026-07-28)

**Disparador.** El usuario, en una nota separada sobre sus primeros pasos en mecánica
cuántica (espacios de Hilbert, operadores hermíticos, autovalores reales como lo
medible), pidió traer bibliografía de esa área para el problema de "resonancia" de §8.3
—dos frecuencias que colapsan a una en vez de mantenerse distintas—.

### 9.1 El diagnóstico correcto: von Neumann–Wigner, "no-crossing rule"

La pregunta de §8.3 —¿por qué el arranque simétrico da una frecuencia repetida en vez de
dos?— tiene nombre en mecánica cuántica: **von Neumann y Wigner (1929)**, *Über das
Verhalten von Eigenwerten bei adiabatischen Prozessen*, muestran que forzar una
degeneración de autovalores en una familia de operadores hermíticos que depende de
parámetros reales es **no genérico** —hace falta ajustar **dos** parámetros a la vez
(familia real simétrica) para topar con un cruce; con un parámetro solo, los niveles se
**repelen** en vez de cruzar ("*avoided crossing*")—. Esto **no es una analogía
importada sin cuidado**: $A$ (antisimétrica real) es, salvo el factor $i$, exactamente
del mismo tipo espectral que un operador anti-hermítico —autovalores puramente
imaginarios, igual que $A$—, así que el resultado se aplica literalmente, no por
parecido de vocabulario. Esto **confirma**, con nombre y cita, lo que §7.2 ya intuía
("$\omega_1=\omega_2$ es una condición de medida cero"): la degeneración es la excepción,
no la regla, en el espacio $\Lambda^2(\mathbb R^4)$ completo (6-dimensional).

### 9.2 Por qué esto NO resolvió §8.3 al aplicarlo — y qué revela en cambio

Se re-intentó la búsqueda numérica arrancando **desde** el punto ya-asimétrico de §8.2
($A_{PP}\neq A_{EE}$ conocido) y empujando sólo hacia $S_J\equiv0$, esperando que la regla
de no-cruce garantizara que la cercanía no forzara simetría. **No funcionó limpio**: el
optimizador volvió a converger a una solución con $A_{PP}=-A_{EE}$ (una sola frecuencia),
incluso arrancando asimétrico. Un tercer intento, con un término que empuja
$|A_{PP}|\neq|A_{EE}|$ explícitamente, sí dio dos módulos distintos
($|\mathrm{Im}\,\lambda|\in\{0.86,1.26\}$) pero **a costa de** $S_J\not\equiv0$
($\|S_J\|\approx0.15$, autovalores con parte real $\approx0.2$, lejos del filo).

**Esto no contradice 9.1 — lo afina.** La regla de no-cruce garantiza genericidad en el
espacio **completo** $\Lambda^2(\mathbb R^4)$ (6 dimensiones libres). Pero $A$ acá no se
alcanza libremente: es la imagen de un mapa **no lineal**, $(A_0,C_0)\mapsto A$, desde
sólo **8** parámetros (las entradas de las matrices de acoplamiento $2\times2$), y la
restricción $S_J\equiv0$ recorta esos 8 a lo que sobra. La pregunta correcta, más nítida
que antes: **¿la imagen de este mapa, restringida a $S_J=0$, es un subconjunto genérico
de $\Lambda^2(\mathbb R^4)$, o cae en una sub-variedad especial (simétrica) por la propia
estructura de $(A_0,C_0)\mapsto A$, no por mala suerte del optimizador?** Los tres
intentos numéricos son consistentes con la segunda opción —simetría **estructural**,
no accidente de arranque—, aunque no lo prueban.

### 9.3 Resuelto (parcialmente, en negativo): no es la búsqueda — es la variedad

Se calculó el rango del Jacobiano de la restricción $S_J=0$ (10 entradas simétricas) en
el punto degenerado de §9.2, respecto de los 8 parámetros de $(A_0,C_0)$: **rango 7**,
así que el conjunto solución es localmente **1-dimensional** (no un punto aislado — hay
una curva genuina para recorrer). Se recorrió esa curva completa, con corrección de
Newton en cada paso para permanecer exactamente en $S_J=0$
($\max|S_J|\lesssim10^{-15}$ en todo el recorrido, $t\in[0.5,8]$, un rango amplio):
**$A_{PP}=-A_{EE}$ exactamente, y el espectro se mantiene degenerado (un único
$|\mathrm{Im}\,\lambda|$, multiplicidad 4) en cada punto de la curva, sin excepción.**

**Esto ya no es una búsqueda numérica sin convergencia — es una comprobación estructural:
la componente conexa de la variedad $S_J=0$ que contiene esta construcción está
**enteramente** confinada al lugar simétrico/degenerado.** Von Neumann–Wigner explica
por qué esto es *esperable* si la familia $(A_0,C_0)$ no aporta los grados de libertad
independientes que la ruptura de degeneración necesita — y esta comprobación muestra que,
en efecto, no los aporta, **en esta rama**. Sigue abierto si existe una rama **distinta**
(desconectada de ésta) con frecuencias genuinamente separadas — no descartado, sólo no
encontrado por continuación desde este punto.

### 9.4 Qué haría falta para responderlo — corregido (2026-07-28, segunda pasada)

**Corrección real, encontrada al verificar antes de proponer.** La primera versión de
esta sección decía "enriquecer $(A_0,C_0)$ con entradas diagonales propias" como si esa
libertad no estuviera ya en juego. Falso: la búsqueda de §9.2-9.3 **ya** usaba $A_0,C_0$
como matrices $2\times2$ **completamente generales** —las 4 entradas de cada una, diagonal
incluida, todas libres (verificado releyendo el propio arranque numérico:
$A_0=\begin{pmatrix}0.1&0.7\\-0.2&0.15\end{pmatrix}$, diagonal ya no nula)—. No hay
entradas diagonales que "agregar": esa libertad ya se agotó, y aun así la variedad
$S_J=0$ resultó degenerada. La conclusión correcta es más fuerte que la de la primera
versión: no es que falten entradas dentro de $(A_0,C_0)$ lineal — es que el molde
**"acoplamiento lineal, capa rápida $2\times2$"** en sí mismo, agotado por completo, no
alcanza. El remedio genuino no es agregar parámetros al mismo molde: es otro molde —
capa rápida $3$D por jugador, o forma cuadrática $\mathcal F_X$ con pesos propios (no
sólo $\|\cdot\|^2$) — cambios de tamaño comparable al de la Proposición 8 original, no
un ajuste de parámetros.

### 9.5 Referencia

von Neumann, J. y Wigner, E. (1929). Über das Verhalten von Eigenwerten bei
adiabatischen Prozessen. *Physikalische Zeitschrift*, 30, 467–470. Agregada a
`sources/bibliografia.md §25` (2026-07-28) con identificador verificado (Bibcode ADS
1929PhyZ...30..467V; sin DOI nativo — revista pre-DOI, confirmado por búsqueda, no
supuesto).

### 9.6 Estatus

**Resultado negativo, riguroso, para esta rama de la construcción**: la simetría no es
un artefacto del optimizador, es una propiedad de la variedad $S_J=0$ restringida a esta
familia $(A_0,C_0)$ lineal. No cierra la pregunta general (queda la posibilidad de una
rama desconectada, o de una familia más rica per §9.4) pero cierra, con evidencia
numérica sólida (no sólo "no convergió"), la pregunta más estrecha "¿esta construcción
específica puede dar frecuencias distintas moviéndose sobre su propia variedad de
soluciones?" — no. No aplicado a `paper.md`. Sin Coq (verificar el rango 7 simbólicamente
sería el candidato, no intentado). Sin chequeo adversarial independiente. Ver §9.7 para
la lectura de este resultado en el vocabulario de `complejidad-combinatoria.md §10/§11`.

### 9.7 Correspondencia exacta con "codimensión de generación" (§10/§11 de
`complejidad-combinatoria.md`)

**Disparador.** `complejidad-combinatoria.md §11` ya identificó que la
"codimensión de generación" $g=\dim(E_\lambda)-\dim(E_\lambda\cap V)$ de §10 **es**
—no se parece a, **es**— la matriz de controlabilidad de Kalman $\mathcal C=[B,AB,\dots]$
en el caso estático de este proyecto, donde no hay dinámica iterada y por tanto
$\mathcal C=B$: $g$ mide cuánto del espacio objetivo *no* alcanza la imagen de $B$. El
cómputo de rango de §9.3 es, literalmente, una instancia de ese mismo cómputo, no una
analogía.

**(a) El mapeo exacto.** Sea $\Phi:\mathbb R^8\to\mathbb R^{10}$ la restricción
$S_J\equiv0$ (10 entradas simétricas de una matriz $4\times4$, como función de las 8
entradas de $(A_0,C_0)$), evaluada en el punto degenerado de §9.2. En el vocabulario de
§10/§11:

| §10/§11 (Kalman, caso estático) | §9.3 (esta sección) |
|---|---|
| $B:\mathbb R^m\to\mathbb R^n$ (matriz de alcance) | $D\Phi(p^*):\mathbb R^8\to\mathbb R^{10}$ (Jacobiano de $\Phi$ en el punto) |
| $\mathrm{im}(B)\subseteq\mathbb R^n$ (subespacio alcanzable) | $\mathrm{im}(D\Phi(p^*))\subseteq\mathbb R^{10}$ (espacio tangente a la variedad de restricciones) |
| $E_\lambda$ (subespacio objetivo, un autoespacio) | $\mathbb R^{10}$ completo — o, más precisa, la dirección específica $\partial_{(A_{PP}-A_{EE})}$ (ver (b)) |
| $g=\dim(E_\lambda)-\dim(E_\lambda\cap\mathrm{im}\,B)$ | $g=8-\mathrm{rango}(D\Phi(p^*))=8-7=1$ |

$g=1$ no es una cifra nueva — es el número que §9.3 ya reportó ("rango 7", por tanto
solución local 1-dimensional) leído en las unidades de §10/§11: **una** dirección de
salida de $\Phi$ (equivalentemente, del espacio $\mathbb R^{10}$ de restricciones
posibles) queda fuera del alcance de mover $(A_0,C_0)$ cerca de $p^*$.

**(b) El hecho más fino, y la razón de escribir esto ahora.** §10/§11, tal como están
escritas, preguntan si un $E_\lambda$ objetivo (un autoespacio) es alcanzable — una
pregunta de subespacio. La pregunta de §9.3 es distinta y más aguda: no "¿es alcanzable
un subespacio objetivo?" sino "¿el funcional escalar $f(A):=A_{PP}-A_{EE}$ (la dirección
de ruptura de simetría, la que separaría las dos frecuencias) puede tomar valores
distintos de cero **sobre la variedad tangente que sí es alcanzable**, $\ker(D\Phi(p^*))$
—el complemento del $g=1$ perdido?" El recorrido de curva de §9.3
($\max|S_J|\lesssim10^{-15}$, $t\in[0.5,8]$) responde que no: $f\equiv0$ en cada punto
de la curva, no sólo en el punto de arranque. Eso es más fuerte que "$g=1$": dice que
el gradiente $\nabla f\in\mathbb R^8$ (respecto de las 8 entradas de $(A_0,C_0)$) es, en
este punto, **ortogonal a** $\ker(D\Phi(p^*))\subseteq\mathbb R^8$ —equivalentemente,
pertenece al espacio fila de $D\Phi(p^*)$, $\mathrm{im}(D\Phi(p^*)^\top)$— y no
simplemente algún covector genérico fuera de ese núcleo. (Corrección de una versión
anterior de este párrafo, que decía "$\nabla f$ normal a $\mathrm{im}(D\Phi(p^*))$" —
un error de dimensión: $\mathrm{im}(D\Phi(p^*))\subseteq\mathbb R^{10}$, mientras que
$\nabla f\in\mathbb R^8$ vive en el dominio, no en el codominio; el objeto correcto del
lado del dominio es $\ker(D\Phi(p^*))$, no $\mathrm{im}(D\Phi(p^*))$.) En notación de
Kalman: no basta con que $g\geq1$ (típico, casi seguro para un mapa $8\to10$
cualquiera); lo que se verificó es que el **específico** codimensión-1 perdido es la
dirección de ruptura de simetría, no una dirección arbitraria no relacionada con ella.

**(c) Dónde esto es instancia exacta y dónde es extensión — honesto.** Exacto: el
cómputo de rango en sí ($8\to10$, rango 7, $g=1$) es una instancia literal, sin
metáfora, del aparato estático de §10/§11 — mismo objeto matemático ($D\Phi(p^*)$ hace
el papel de $B$), sólo aplicado a esta restricción concreta. Extensión, no instancia:
§10/§11 formalizan alcanzabilidad de *subespacios* ($E_\lambda\cap\mathrm{im}\,B$); el
hecho (b) —que un *funcional escalar específico* se anula idénticamente sobre
$\ker(D\Phi(p^*))$, no sólo que un subespacio objetivo no se alcanza— es una pregunta
relacionada pero no idéntica: equivale a preguntar si $\nabla f\in\mathrm{im}
(D\Phi(p^*)^\top)$ —el espacio fila de $D\Phi(p^*)$— equivalentemente si
$\nabla f\perp\ker(D\Phi(p^*))$ (nótese: $\ker$, no $\mathrm{im}$ — ver la corrección de
(b) arriba), lo cual sí se verificó numéricamente pero no está en el enunciado de
§10/§11 tal como están escritas hoy. Si se retoma esta línea, el paso natural sería
escribir esa pregunta —"¿se anula un funcional lineal dado sobre el núcleo de un mapa de
restricción?"— como una generalización explícita de §10/§11, con su propio nombre — ver
§9.8, donde se le da nombre, en vez de forzarla dentro del enunciado actual de
codimensión de generación.

**Qué NO se afirma.** Esto no resuelve la pregunta abierta de §9.6 (si existe una rama
desconectada con frecuencias distintas) — sólo da el vocabulario exacto para describir
por qué *esta* rama falla, y muestra que el fallo es estructural y específico (la
dirección perdida es precisamente la de ruptura de simetría), no un artefacto genérico
de "faltó un grado de libertad cualquiera". No aplicado a `paper.md`. Sin Coq (mismo
hueco de §9.6: verificar $\nabla f\perp\ker(D\Phi(p^*))$ simbólicamente, no sólo
numéricamente, no intentado). Ver `complejidad-combinatoria.md §14` para la conexión
paralela (Church encoding, life2vec) bajo el mismo §10/§11.

### 9.8 El nombre correcto de (b)/(c) — y por qué NO es ninguno de los otros tres
"Lagrange"/"multiplicador" ya presentes en el proyecto (2026-07-28)

**El hecho de (b) tiene nombre en optimización con restricciones: es la condición de
estacionariedad de Lagrange (parte del sistema KKT).** $\nabla f\in\mathrm{im}
(D\Phi(p^*)^\top)$ dice exactamente que existe $\lambda\in\mathbb R^{10}$ (un
**multiplicador de Lagrange**) tal que $\nabla f=D\Phi(p^*)^\top\lambda$ — la condición
de primer orden que caracteriza un punto donde $f$ no puede cambiar moviéndose sobre la
variedad $\Phi=0$. **Precisión, no sobreventa:** esto no invoca el teorema completo de
multiplicadores de Lagrange (que es sobre *extremos* de $f$ sujeta a $\Phi=0$) — lo que
tenemos es más fuerte y más simple: $f\equiv0$ en **toda** la curva, no sólo estacionaria
en un punto, así que la existencia de $\lambda$ es consecuencia directa del teorema
fundamental del álgebra lineal (espacio fila = complemento ortogonal del núcleo), no del
teorema de Lagrange como tal. El nombre es útil para la intuición (da un $\lambda$
concreto, interpretable como "precio sombra" de la restricción $S_J=0$ en la dirección
de ruptura de simetría) — no para importar maquinaria de optimización que no se necesita
acá.

**Por qué se revisó esto antes de escribirlo, no después.** El proyecto ya tiene *tres*
objetos que comparten vocabulario con "Lagrange"/"multiplicador", y confundirlos sería
exactamente el error que `retracted-findings/gyroscopic-stabilization-named-theorem.md`
ya documentó como categoría de fallo (fusionar por parecido de forma, no de estructura).
Verificado, uno por uno, que ninguno es éste:

1. **Identidad de Lagrange** (`coq/theories/BivectorLagrange.v`,
   `sources/algebra-clifford.md §6`, Proposición 9-11 del paper): la identidad
   $\|a\|^2\|b\|^2-\langle a,b\rangle^2=\|a\wedge b\|^2$ — álgebra de productos internos
   y cuñas, sin restricciones ni multiplicadores.
2. **Interpolación de Lagrange** (`sources/godel-lagrange-wittgenstein.md §1`): "siempre
   existe una regla por los puntos dados" — polinomios, sin optimización.
3. **Multiplicador de Kahn/Keynes** (`sources/multiplier-feedback-gamma.md`): la lectura
   de $1/(1-\gamma)$ como multiplicador macroeconómico — comparte la palabra
   "multiplicador" en español, no la palabra "Lagrange"; el origen (Kahn 1931,
   `doi:10.2307/2223697`) no tiene relación con optimización restringida.

Ningún cruce real entre los cuatro — comparten nombre, no estructura, la misma
disciplina de `godel-lagrange-wittgenstein.md`'s propia distinción entre sus tres
"piezas". **Al citar el hecho de (b) en cualquier lugar futuro, usar "multiplicador de
Lagrange (KKT)" en la primera mención**, nunca "Lagrange" a secas, para que quede
distinguido de los otros tres sin tener que releer esta sección.

**Estatus.** Nombre correcto asignado, disambiguación explícita hecha y verificada
(los cuatro archivos releídos, no supuestos por el título). No aplicado a `paper.md` —
mismo régimen que el resto de §9.7 (sources/-only, Coq ∅ por falta de forma cerrada de
$p^*$).
