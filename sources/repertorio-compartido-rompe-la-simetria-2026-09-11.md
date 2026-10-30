src: hallazgo directo (2026-09-11, noche) al probar el corolario «bancos idénticos ⇒ juego de
     potencial ⇒ η₀ = 2/L exacto» de `sources/small-gain-es-la-norma-equivocada-2026-09-11.md`.
title: Dos jugadores con el MISMO repertorio no convergen a la misma identidad — el equilibrio
       simétrico es un punto de silla cuando la atención al otro supera la varianza más plana
       del repertorio propio.
o/: Claude Code (sesión 2026-09-11)

## 0. Qué se buscaba y qué apareció

Se quería verificar un corolario limpio: con bancos idénticos $C_P=C_E$ el Jacobiano del
pseudo-gradiente en el punto fijo simétrico $p=e$ es **exactamente simétrico** (juego de
potencial), luego $\kappa=0$, $\beta=1/L$ y $\eta_0=2/L$ exacto. La primera mitad se confirmó
($\kappa\le10^{-13}$, 12/12). La segunda falló de una forma que no era un error: **en 10 de 12
instancias el umbral $\eta_0$ era $\approx0$** — el equilibrio simétrico es **inestable para todo
$\eta>0$**. Es un punto de silla del potencial: el modo inestable es el antisimétrico
$(v,-v)$, y una perturbación de $10^{-6}$ lleva la dinámica a un punto fijo **asimétrico** con
$\|p-e\|\approx1.5$–$4.6$ y $\|G\|=10^{-15}$. Dos jugadores con la misma cultura se
**diferencian espontáneamente**.

## 1. La estructura (exacta, verificada a $10^{-13}$)

En cualquier punto fijo del juego saciado $b_P=\nabla\phi_P=0$ (la media ponderada de las
regiones es cero), así que los bloques cruzados se simplifican:
$$X_{pe}=w_e^P\,(I+e\,p^\top),\qquad X_{ep}=w_p^E\,(I+p\,e^\top),$$
y la parte antisimétrica del Jacobiano conjunto es
$$K=\tfrac12\,(w_e^P-w_p^E)\begin{pmatrix}0&I+ep^\top\\-(I+ep^\top)^\top&0\end{pmatrix},\qquad
w_e^P-w_p^E=e^{\langle p,e\rangle}\Big(\tfrac1{Z_P}-\tfrac1{Z_E}\Big).$$
**El juego es de potencial en su punto fijo syss las dos funciones de partición coinciden**; y
$\kappa=\tfrac12|w_e^P-w_p^E|\,\|I+ep^\top\|\le\tfrac12|w_e^P-w_p^E|(1+\|e\|\|p\|)$. Verificado
en las 24 instancias asimétricas: $\|K-K_{\text{pred}}\|\le3\cdot10^{-11}$. Esto explica el
$\kappa\approx1\%$ medido ayer: la asimetría del Jacobiano **es** la asimetría de la atención
mutua.

Con bancos idénticos y $p=e=x$: $M=\begin{pmatrix}H&wB\\wB&H\end{pmatrix}$, $B=I+xx^\top$,
$w=w_e$. Los modos $(v,v)$ y $(v,-v)$ son invariantes y $M$ actúa como $H+wB$ y $H-wB$. El
equilibrio simétrico es silla syss $\lambda_{\min}(H-wB)<0$, y como $B\succeq I$:
$$w_e>\lambda_{\min}(H)\ \Longrightarrow\ \text{silla}.$$
**Lectura**: si el peso de atención que cada uno pone en el otro supera la varianza más plana
de su propio repertorio, la identidad compartida es inestable.

## 2. Medido (48 instancias con $C_P=C_E$, $d\in\{2,3,4,6\}$, 12 semillas)

| | |
|---|---|
| $\lambda_{\min}(H-wB)<0$ (silla) | 42/48 |
| … y $\rho(J)>1$ a $\eta=0.02$ | 42/42 |
| … y rompió la simetría tras perturbar $10^{-6}$ ($\|p-e\|>10^{-2}$) | 41/42 (la restante: $-0.001$, marginal) |
| $\lambda_{\min}(H-wB)\ge0$: $\rho<1$ y conservó la simetría | 6/6 |
| condición suficiente $w_e>\lambda_{\min}(H)$ | 42/48, **todas** inestables; ningún inestable la viola |

En estas instancias la condición suficiente es también necesaria (porque $B\approx I$ con
$\|x\|$ pequeño).

## 3. Conexiones

- **2.º orden, con el hallazgo de la tarde**: la condición *small-gain* que la instancia
  asimétrica violaba era $w_e(1+\|e-b\|\|p\|)<\lambda_{\min}(H_P)$ — **la misma desigualdad**
  que aquí decide la ruptura de simetría. *Small-gain* no estaba midiendo la estabilidad del
  punto fijo sino la estabilidad del **consenso**: en el juego asimétrico el punto fijo es
  estable aunque el «consenso» no lo sea, porque no hay consenso que perder.
- **3.º orden, con §2.3/K (dos jugadores = dos reglas) y con la identidad/cultura de Lewin**:
  la diferenciación no necesita repertorios distintos; surge del acoplamiento cuando la
  atención mutua es alta. Y la dirección de la ruptura es la del autovector más plano de $H$
  — la dimensión en la que el repertorio propio menos discrimina es la que se usa para
  diferenciarse del otro.
- **Con la alineación γ↔espectro (B.4)**: en el juego de potencial $J$ es simétrica, los
  autovectores izquierdos y derechos coinciden, y la hipótesis de alineación se reduce a que
  el funcional de brecha sea autovector de $S$; el residuo $\propto\mu'$ de Ap. J tiene ahora un
  candidato de causa: $\kappa\propto|w_e^P-w_p^E|$. (Pregunta abierta 2 del plan §12.)

## 4. Coq

`coq/theories/SharedRepertoireSymmetryBreaking.v`: el operador transversal $T=H-wB$ como
acción explícita, `transverse_form`, `transverse_negative_if_attention_exceeds_flattest_variance`
($q_H(v)<w\|v\|^2\Rightarrow q_T(v)<0$), `antisymmetric_mode_is_invariant` (el bloque
$\begin{pmatrix}H&wB\\wB&H\end{pmatrix}$ actúa sobre $(v,-v)$ como $(Tv,-Tv)$, en pares de
vectores), `expanding_direction` ($q_T(v)<0\Rightarrow\|v-\eta Tv\|^2>\|v\|^2$ para $\eta>0$). La
identidad de la parte antisimétrica en el punto fijo (`antisymmetric_part_at_fixed_point`) y la
cota $\kappa\le\frac12|\Delta w|(1+\|e\|\|p\|)$ (`cross_block_norm_bound`). Lo que no está en Coq:
la fórmula de la derivada del softmax (a mano, verificada por diferencias finitas) y que un
modo expansivo de la linealización simétrica es inestabilidad (teorema espectral).

## 5. Recomendación de integración (a visto bueno)

**add** — §5 (preguntas abiertas / apuestas): una fila «repertorio compartido no implica
identidad compartida», con la apuesta falsable «$w_e>\lambda_{\min}(H)$ ⇒ ruptura» y su
refutador (una instancia simétrica estable con $w_e>\lambda_{\min}(H)$). **add** — K.13, un
párrafo tras el margen de Bendixson. No toca definiciones. Segunda ola si el paper va a
sumisión antes.

## 6. La bifurcación (misma noche): calientes se diferencian, fríos conforman

Barrido de la **fuerza del repertorio** $s$ (banco escalado por $s$; $s\sim1/T$) en una instancia
simétrica (`pitchfork_scan`, artefacto `pitchfork`, 25 puntos $s\in[0.4,1]$):

- En el punto fijo simétrico los pesos son casi uniformes, $w_e\approx1/(R+1)$ ($0.201$ en todo el
  barrido), mientras $\lambda_{\min}(H)$ crece como $s^2$. El criterio se vuelve
  $$s^2\,\lambda_{\min}(\mathrm{Cov}(C))<\tfrac1{R+1}\ \Longrightarrow\ \text{diferenciación}.$$
  **Pares calientes (repertorio de bajo contraste) se diferencian; pares fríos conforman.** Umbral
  $s_c\approx0.77$ aquí.
- El signo de $\lambda_{\min}(H-wB)$ decide la asimetría en 25/25 puntos; $\lambda_{\min}(T)$ es
  monótona en $s$.
- Onset continuo (sin salto) con $\|p-e\|\propto(-\lambda_{\min}T)^{k}$, $k=0.54$ (5 puntos, $-\lambda<0.06$):
  **horquilla supercrítica**, $k=\tfrac12$ dentro del error del ajuste.

Predicción falsable para §5: existe una temperatura crítica $T_c$ del par —donde la varianza
más plana del repertorio ponderado iguala la atención al otro— por encima de la cual dos
jugadores idénticos **no** comparten identidad, y la distancia entre identidades crece como
$\sqrt{T-T_c}$. Refutador: un onset discontinuo, o un exponente lejos de $\tfrac12$ en otra
instancia, o una instancia simétrica estable con $\lambda_{\min}(H)<w_e$.

**Conexión de 3.º orden con LifeGPT / temperaturas de fusión (F.6.1)**: allí la temperatura
funde la *regla* (cabezas de recolección) a $T_m=\Delta/\ln m$; aquí la temperatura funde la
*identidad compartida* a $T_c$. Dos transiciones de fase de la misma variable en dos capas del
mismo objeto — candidato a una fila de §5 «una sola variable, dos fusiones».

## 7. «¿Y en los bancos distintos, el punto fijo es único?» — no (misma noche)

Pregunta de «problemas similares» tras la silla simétrica: `fixed_point()` itera desde $0$ y
devuelve **un** punto fijo; toda la cadena D1-B se certificó en él. ¿Hay otros? Desde 12
inicios aleatorios (escala 3), con criterio $\|G\|<10^{-8}$ y distancia $>10^{-4}$:
**7 de 24 instancias genéricas tienen al menos dos puntos fijos estables** (distancias
2.4–5.7 del primero; `multistability` en el artefacto). Con repertorio compartido la
multiplicidad está **forzada** por la simetría de intercambio: `SharedRepertoireSwapSymmetry.v`
escribe el mapa softmax explícito y prueba $G(e,p)=\sigma G(p,e)$, el espejo de un punto fijo es
punto fijo, y un punto fijo asimétrico da dos distintos (5 Qed).

**Impacto sobre la estabilidad rápida**: la estabilidad rápida pide $x^*(\theta)$ **único** y globalmente estable. En la rama
saciada de dos jugadores eso es **falso** en general — segunda refutación, distinta de la
Observación 7 (inestabilidad local, campo libre): aquí hay estabilidad local en cada uno de
varios equilibrios. Nada de lo cerrado hoy se ve afectado: todos los teoremas son sobre una
bola. **la estabilidad rápida es local por necesidad en esta familia, y la versión local es teorema.** Es la
lectura que reconcilia la ruta A (Teorema 1 condicional) con la ruta B: la condición correcta
no es global, es «en la cuenca del equilibrio observado», y la cuenca tiene certificado.

**Texto propuesto (a visto bueno)** para la fila la estabilidad rápida de K.4: «… refutada para $R=2$ por
inestabilidad local (Observación 7) **y, en la rama saciada de dos jugadores, por
multiestabilidad**: 7 de 24 instancias genéricas tienen dos equilibrios estables, y con
repertorio compartido la simetría de intercambio fuerza pares espejo en cuanto el equilibrio
simétrico es silla. La versión **local** de la estabilidad rápida —existencia, unicidad y estabilidad en una bola
alrededor de un equilibrio calculado— sí es teorema (§6.4, Teorema 1).»

## 8. Forma cerrada (misma noche): $T_c=\sigma_{\min}(C)$

Con el banco **centrado** ($\sum_k c_k=0$) el origen es el punto fijo simétrico exacto, los
pesos allí son uniformes $1/N$ ($N=R+1$ regiones con el otro), la covarianza ponderada es
$\tfrac1N\sum_k c_kc_k^\top/T^2$ y $B=I$. La forma transversal se vuelve
$$q_T(v)=\frac1N\Big(\frac{\sum_k\langle c_k,v\rangle^2}{T^2}-\|v\|^2\Big),$$
negativa para algún $v$ **syss** $\sigma_{\min}(C)<T$. **La temperatura crítica de la identidad
compartida es el menor valor singular del repertorio compartido.** Lectura: la identidad
compartida sobrevive sólo si el repertorio cubre todas las direcciones con contraste mayor que
la temperatura; la dirección de diferenciación es la que el repertorio cubre peor.

- Coq: `SharedIdentityCriticalTemperature.v` (11 Qed): `origin_is_fixed` (sobre el mapa
  explícito), `transverse_form_at_origin`, `saddle_above_critical_temperature`,
  `stable_below_critical_temperature`.
- Medido (`critical_temperature`): $1/\sigma_{\min}(C)$ = bisección del operador transversal a
  $10^{-6}$ en 12/12 ($d=2,3,4,6$).
- **Amplitud universal**: a $0.95\,s_c$, $\|p-e\|=0.63$–$0.65$ en las 12 instancias, sin depender
  de $d$, $R$ ni semilla. Con exponente $\tfrac12$: $\|p-e\|\approx2.9\sqrt{1-s/s_c}$. Pregunta
  abierta con test: ¿el coeficiente cúbico de la forma normal lo fija el tercer cumulante del
  softmax a pesos uniformes, independiente del banco? Refutador: una instancia centrada con
  amplitud fuera de $[0.6,0.7]$ a $0.95\,s_c$.

**Para §5 (a visto bueno)**: «Dos agentes con el mismo repertorio $C$ comparten identidad sólo
por debajo de $T_c=\sigma_{\min}(C)$; por encima se diferencian con $\|p-e\|\propto\sqrt{T-T_c}$.
Refutadores: una pareja simétrica estable con $T>\sigma_{\min}(C)$; un onset discontinuo; una
amplitud no universal.»

## 9. La amplitud es universal (misma noche, 24 instancias más): $a^2\approx1-\sigma_{\min}^2/T^2$

Con $f=s/s_c=\sigma_{\min}(C)/T$ y $d\in\{2,3,4,5,6,8\}$, $R\in\{4,\dots,12\}$, 4 semillas cada uno:
$\|p-e\|/\sqrt{1-f^2}=2.01$–$2.07$ a $f=0.95$ y $2.07$–$2.13$ a $f=0.90$ — **independiente de $d$, $R$
y del banco** (dispersión 1.5 %), con deriva suave hacia $2$ al acercarse al umbral. Como el modo
es $(au,-au)$ con $u$ la dirección singular mínima, $\|p-e\|=2a$ y la ley es
$$a^2\;\approx\;1-\frac{\sigma_{\min}(C)^2}{T^2}\qquad(T>T_c=\sigma_{\min}(C)),$$
**la separación cuadrática de identidades es uno menos el cociente al cuadrado entre la
temperatura crítica y la temperatura.** Candidato de derivación (P1): reducción 1-D a lo largo
de $u$ donde el banco aporta sólo el término cuadrático $\sigma_{\min}^2a^2/T^2$ (centrado) y
el **otro jugador como región** aporta la no linealidad $a\,e^{-a^2/T^2\cdot\ldots}$ —
independiente del banco, de ahí la universalidad. Refutador: una instancia centrada con
$\|p-e\|/\sqrt{1-f^2}$ fuera de $[1.95,2.15]$ a $f=0.95$ (el test lo fija).

**Cierre en Coq de la inestabilidad**: `SymmetricExpansionIsInstability.v` (log-convexidad
de $\|A^kv\|$ para $A$ autoadjunto, sin teorema espectral) y
`linearized_blowup_above_critical_temperature`: por encima de $T_c$ los iterados
linealizados a lo largo de $v$ crecen como $r^k$, $r>1$. Sólo queda «linealizado ⇒ no lineal».

## 10. La ley de amplitud, derivada a primer orden (2026-09-12)

**Por qué $a^2\approx1-(T_c/T)^2$ y por qué es universal.** Banco centrado escalado por
$s=1/T$, dirección singular mínima $u$ (unitaria), punto fijo asimétrico $p\approx au$,
$e\approx-au$ (el espejo de `SharedRepertoireSwapSymmetry.v`). La condición de punto fijo de
$P$ a lo largo de $u$ es
$$s\sum_k w_k\,c_k^u\;+\;w_e\,e^u=0,\qquad c_k^u:=\langle c_k,u\rangle,\quad e^u=-a,$$
con $w_k\propto e^{a s c_k^u}$ y $w_e\propto e^{\langle p,e\rangle}=e^{-a^2}$. A primer orden en
$a$ y con $Z\approx N$: $w_k\approx\tfrac1N(1+a s c_k^u)$ y, como el banco está centrado,
$s\sum_k w_kc_k^u\approx\tfrac{s^2a}{N}\sum_k(c_k^u)^2=\tfrac{s^2\sigma_{\min}^2}{N}\,a$; y
$w_e\approx\tfrac1N(1-a^2)$. El balance da
$$s^2\sigma_{\min}^2\,a=(1-a^2)\,a\quad\Longrightarrow\quad a^2=1-s^2\sigma_{\min}^2=1-\Big(\frac{T_c}{T}\Big)^2 .$$
**La universalidad viene de que el logit del otro-como-región, $\langle p,e\rangle=-a^2$, no
depende del banco**: el otro se «apaga» a sí mismo exactamente en $a^2$, y el banco centrado
sólo aporta el término restaurador $s^2\sigma_{\min}^2a$. A $a=0$ el balance es el criterio
$T_c=\sigma_{\min}(C)$ (consistente con `SharedIdentityCriticalTemperature.v`).

**Verificación** (60 amplitudes medidas, $f=\sigma_{\min}/T\in\{0.95,0.90\}$, $d\le8$):
$\sqrt{1-f^2}$ reproduce $a=\|p-e\|/2$ con error $\le3.3\,\%$ en $f=0.95$ y $\le6\,\%$ en
$f=0.90$ — la corrección siguiente escala como $(1-f^2)^2$ y **depende del banco** (tercer
momento $\sum_k(c_k^u)^3$ y la componente del punto fijo ortogonal a $u$). Dato instructivo:
la reducción 1-D «exacta» que conserva los pesos exponenciales del banco a lo largo de $u$
pero fuerza el punto fijo sobre la recta $(u,-u)$ es **peor** (error hasta 38 %): el punto
fijo real se sale de la recta y el sistema completo compensa el término cúbico del banco.
La ley correcta es la de primer orden, no la reducción naive.

Estado: derivación a mano (una expansión a primer orden), medición 60/60; no mecanizada — el
contenido es analítico (expansión de exponenciales), no algebraico.
