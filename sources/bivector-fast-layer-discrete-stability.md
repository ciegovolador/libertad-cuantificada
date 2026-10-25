# El bivector, aplicado a la capa rápida (no a las reglas): el acoplamiento
antisimétrico es un arma de doble filo en tiempo discreto, no "nunca desestabiliza"

> **Numeración (nota 2026-10-24):** esta nota usa la numeración de su fecha. Su «Proposición 13» es la **Proposición 12** actual del paper (criterio exacto en $m=2$: la parte rotacional nunca desestabiliza sola); la Proposición 13 actual es Poincaré–Bendixson.

**Origen**: usuario pide implementar el cruce Clifford/bivector propuesto en la
conversación anterior — ¿la Proposición 13 ("el bivector nunca desestabiliza solo, a
veces estabiliza") ayuda a cerrar la estabilidad rápida para la capa rápida, combinada con la
no-expansividad de $b$ ya derivada en `network-science-combinatorial-bridge.md`?

**Resultado, adelantado**: **no de la forma esperada** — y es un hallazgo genuino, no un
fracaso vacío. La Proposición 13 es un resultado de **tiempo continuo** (la EDO lenta
$\dot\theta=-\bar g(\theta)$, criterio de Routh-Hurwitz); la estabilidad rápida para la capa rápida es sobre
un **mapa discreto** ($x_{t+1}=F(x;\theta)$, criterio de Schur-Cohn/Jury). Son regímenes
distintos, y el mismo objeto algebraico (descomposición simétrica+antisimétrica de una
matriz $2\times2$) da una conclusión **diferente y más matizada** en cada uno — no un
simple trasplante del resultado ya probado.

## Por qué no es un trasplante directo (verificado antes de derivar nada)

Grep sobre `paper.md`: Teorema 1 y Proposición 13 usan "positivo-estable" ($\min\mathrm{Re}\,\lambda>0$
para la EDO $\dot\theta=-\bar g$) y el criterio de Routh-Hurwitz $2\times2$ (línea 882,
892, 898: "tr$(S_J)>0\land$det$(S_J)>0$", "criterio de Routh-Hurwitz $2\times2$
demostrado desde cero"). Esto es un objeto de **tiempo continuo**. La estabilidad rápida, en cambio, exige
$\rho(D_xF)<1$ para el **mapa** $F$ (línea 568) — tiempo discreto, criterio de Schur-Cohn,
no Routh-Hurwitz. Además, $J$ (Proposición 13) vive en el **espacio de reglas** $\Theta$
(el aviso de homónimo del propio paper, línea 525, ya distingue esto de $D_xF$, que vive
en el **espacio de estados**). Usar el resultado de Proposición 13 directamente sobre
$D_xF$ sería exactamente el tipo de error de categoría que esta sesión ya corrigió varias
veces (RSI-como-$R$-regiones, colapso-de-rango-en-una-fila) — así que se deriva desde cero
para el objeto y el régimen correctos, no se reusa la proposición ya probada.

## La derivación, para el caso escalar más simple ($d_p=d_e=1$, sin auto-destilación)

Simplificando Definición 7 al núcleo relevante ($\lambda'=\mu'=0$, sin *teachers*, caso
más simple donde el álgebra es tratable a mano):
$$F_p(p,E)=p+\eta\,b^P(p,E), \qquad F_E(p,E)=E+\eta\,b^E(p,E).$$
El Jacobiano de la capa rápida es $D_xF=I+\eta J_b$, con
$J_b=\begin{pmatrix}\partial b^P/\partial p & \partial b^P/\partial E\\ \partial b^E/\partial p & \partial b^E/\partial E\end{pmatrix}$.
Descomponiendo $J_b=S+A$ (parte simétrica + antisimétrica, $A=\begin{pmatrix}0&a\\-a&0\end{pmatrix}$
para algún $a\in\mathbb{R}$ — la magnitud del acoplamiento cruzado no recíproco entre
$\partial b^P/\partial E$ y $\partial b^E/\partial p$):
$$D_xF = \underbrace{(I+\eta S)}_{=:S'\text{, simétrica}} + \underbrace{\eta A}_{=:A'\text{, antisimétrica}}.$$

**El hecho algebraico genérico $2\times2$ (el mismo que subyace a la Proposición 13,
aplicado aquí a una matriz distinta):** para cualquier matriz real $2\times2$
$M=S'+A'$ con $S'$ simétrica y $A'=\begin{pmatrix}0&\alpha\\-\alpha&0\end{pmatrix}$,
$$\mathrm{tr}(M)=\mathrm{tr}(S'), \qquad \det(M)=\det(S')+\alpha^2.$$
(Verificación directa: $S'=\begin{pmatrix}s_{11}&s_{12}\\s_{12}&s_{22}\end{pmatrix}$,
$M=\begin{pmatrix}s_{11}&s_{12}+\alpha\\s_{12}-\alpha&s_{22}\end{pmatrix}$,
$\det M=s_{11}s_{22}-(s_{12}+\alpha)(s_{12}-\alpha)=s_{11}s_{22}-s_{12}^2+\alpha^2=\det(S')+\alpha^2$.)
Con $\alpha=\eta a$: $\tau:=\mathrm{tr}(D_xF)=2+\eta\,\mathrm{tr}(S)$ (no depende de $a$),
$\delta:=\det(D_xF)=\det(I+\eta S)+\eta^2a^2$ (crece con $a^2$).

## Las dos condiciones de Schur-Cohn, y por qué el acoplamiento es un arma de doble filo

Para un mapa discreto $2\times2$, ambos autovalores satisfacen $|\lambda|<1$ si y sólo si
$$\text{(i)}\ |\delta|<1 \qquad\text{y}\qquad \text{(ii)}\ |\tau|<1+\delta.$$

- **Condición (ii) — el bivector siempre ayuda**, exactamente como en Proposición 13: al
  crecer $a^2$, $\delta$ crece, y el lado derecho $1+\delta$ crece con él, dando más
  margen a $|\tau|$. Ésta es la parte que **sí** se traslada del resultado continuo.
- **Condición (i) — el bivector puede desestabilizar, y esto NO tiene análogo en tiempo
  continuo.** En tiempo continuo (Routh-Hurwitz), la estabilidad sólo pide
  $\det(J)>0$ — no hay techo, así que $a^2$ (que sólo puede sumar) nunca puede violar esa
  condición: de ahí "el bivector nunca desestabiliza solo". En tiempo discreto, la
  condición análoga es $|\delta|<1$ —**con techo**—, así que **para cualquier
  $a\neq0$ fijo existe un $\det(I+\eta S)<1$ suficientemente próximo a $1$ (a distancia
  menor que $\eta^2a^2$) tal que la condición (i) se rompe** —el orden lógico correcto es
  "para todo acoplamiento, hay un régimen que rompe", no "cualquier acoplamiento, por
  pequeño que sea, rompe cualquier régimen cercano a 1"—, creando una inestabilidad de
  tipo espiral (autovalores complejos conjugados con módulo $>1$) que no existía con
  $a=0$.

**Conclusión honesta**: la intuición "el bivector nunca desestabiliza solo" —cierta y ya
probada para la EDO lenta de reglas (Proposición 13)— **no se sostiene en general para el
mapa discreto de la capa rápida**. Es un hallazgo genuino, no una réplica: el mismo objeto
algebraico ($2\times2$, simétrico+antisimétrico) da una conclusión cualitativamente
distinta según el régimen (continuo vs. discreto), precisamente porque el criterio de
estabilidad discreto tiene una cota superior en $|\det|$ que el continuo no tiene.

## Cómo esto se conecta con la no-expansividad ya derivada (y qué NO cierra)

La cota de no-expansividad de `network-science-combinatorial-bridge.md`
($\|\partial b/\partial p\|\le L(\theta,T)$, vía $\mathrm{Cov}_w(V,C)$) acota la norma de
**todo** $J_b$, incluidos sus bloques diagonales y cruzados a la vez —no distingue $S$ de
$A$—. Con esa cota, $|a|\le\|J_b\|_{op}\le L(\theta,T)$, así que $\eta^2a^2\le\eta^2L^2$:
el acoplamiento cruzado **también** queda acotado por la misma condición de $T$ grande.
Esto sí ayuda: con $T$ suficientemente grande, $\eta^2a^2$ es pequeño, y si además
$\det(I+\eta S)$ no está ya al borde de $1$, la condición (i) sobrevive con margen. Pero
esto es exactamente la vía de no-expansividad **ya derivada** —no una vía nueva vía el
bivector—; el bivector no aporta un mecanismo de cierre adicional para el mapa discreto,
sólo describe **por qué** la misma cota de $T$ grande, una vez que se tiene, también
protege la condición (i) (evita que $a^2$ por sí solo cruce el techo). Es una
**explicación**, no un **cierre nuevo**.

## Estatus

**Actualizado — chequeo adversarial y Coq hechos, mismo turno.** El chequeo adversarial
independiente confirmó la derivación (identidad algebraica, condiciones de Schur-Cohn, y
la comparación con Routh-Hurwitz) sin errores significativos — sólo un matiz de orden de
cuantificadores en la prosa (∃/∀), ya corregido arriba. Formalizado en
`coq/theories/BivectorDiscreteSchurCohn.v`: la identidad $\det(S'+A')=\det(S')+\alpha^2$
(por `ring`, sin necesidad de `nra`), las dos condiciones de Schur-Cohn, el hecho de que
la condición (ii) sólo mejora con $\alpha^2$, y —con el orden de cuantificadores
corregido— que para todo $\alpha\neq0$ existe un régimen que rompe la condición (i). Sin
`coqc` nativo disponible en esta sesión (confirmado ausente); verificado a mano,
incluyendo la corrección de un uso indebido de `nra` sobre una hipótesis de desigualdad
($\alpha\neq0$), que `nra`/`lra` no pueden usar directamente sin un `destruct` previo —
mismo tipo de error ya atrapado en archivos Coq anteriores de esta sesión. Ejecutar
`check.sh theories/BivectorDiscreteSchurCohn.v` antes de confiar en los `Qed`.

Pendiente, no hecho todavía: verificar que la fórmula generaliza correctamente al caso con
auto-destilación ($\lambda',\mu'\neq0$) — el archivo Coq formaliza sólo el caso genérico
$2\times2$, no la instancia específica con los parámetros de la Definición 7.

## Siguiente paso, si se persigue
   en absoluto, y las dos condiciones de Schur-Cohn como corolario directo.
