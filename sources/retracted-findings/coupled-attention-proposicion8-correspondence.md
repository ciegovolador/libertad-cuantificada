# Atención acoplada (2 agentes): no una instancia literal de Proposición 8 —cae
exactamente en la frontera que Proposición 8 excluye—, pero un resultado propio real
sobrevive limpio

**Origen**: el usuario pidió, tras notar que la analogía con $\gamma$ (single-agent) era
débil, construir la correspondencia correcta: dejar de congelar $E$ y analizar el sistema
acoplado de dos agentes, buscando si sus pendientes cruzadas encajan literalmente en el
marco ya existente de Proposición 8 ($a_0,c_0$, la "física rápida" del juego lento).

**Resultado (actualizado tras chequeo adversarial — la afirmación central de la primera
versión de este archivo no sobrevivió, y esto se corrige aquí, no se oculta).** La
primera versión afirmaba una correspondencia **literal** con Proposición 8. El chequeo
adversarial encontró un problema real, no cosmético: Proposición 8 exige, como hipótesis
de partida (línea 767), $|a_0c_0|<1$, con $D:=1-a_0c_0\in(0,2)$ —un intervalo
**abierto**—. La instancia construida abajo tiene $a_0c_0=-1$ exactamente: $|a_0c_0|=1$
(no $<1$) y $D=2$, el extremo **excluido**. Esto no es casualidad de esta instancia
particular: como $\tanh'(0)=1$ y los términos cruzados entran linealmente (sin escalar
por $T$), **toda la familia de instancias de esta forma** tiene $|a_0c_0|=1$ exactamente
—incluida la variante "simétrica" que la sección "Qué falta" proponía como contraste
($a_0c_0=1$, $D=0$, el otro extremo excluido—. **Conclusión honesta: esta construcción no
es una instancia de Proposición 8 —cae exactamente en la frontera que Proposición 8
declara fuera de su propio dominio—, es una construcción estructuralmente adyacente pero
distinta.**

**Segundo problema real, encontrado por el mismo chequeo**: la cita de la línea 776-777
("raíz imaginaria si $a_0c_0<0$") es sobre la **EDO continua** de la capa rápida, donde
esa raíz —imaginaria o real— **siempre tiene parte real negativa, i.e. es establemente
estable**; el hallazgo de este archivo es sobre el **mapa discreto** $D_xF$, con una
conclusión de **inestabilidad**. Son conclusiones opuestas sobre objetos distintos —el
mismo tipo exacto de confusión continuo/discreto que
`bivector-fast-layer-discrete-stability.md` ya había señalado y corregido una vez esta
sesión—; citar la línea 776-777 como si confirmara el hallazgo era engañoso, no
corroborante.

**Lo que sí sobrevive, limpio, verificado independientemente por el chequeo adversarial
además de por esta derivación:** el cálculo directo de los autovalores de $D_xF$ (sin
apoyarse en Proposición 8 en absoluto) —inestabilidad rotacional incondicional, para
todo $\eta,T>0$, en esta instancia acoplada concreta— y la conexión con
`bivector-fast-layer-discrete-stability.md` (la descomposición $S+A$ de $M$ reproduce
exactamente $\det(M)=\det(S)+\alpha^2$ con $\alpha=1$, confirmada por el chequeo como la
única de las conexiones propuestas que sobrevive intacta). El archivo se reescribe abajo
para reflejar esto: **no** hay una correspondencia literal con Proposición 8; **sí** hay
un resultado propio, real, y una conexión genuina (no de Proposición 8, sino del
bivector) que sobrevive.

## La construcción: atención acoplada mínima, con cruce genuino (no el caso congelado)

Los archivos previos (`puente-energia-hopfield-inestabilidad-punto-fijo.md`,
`umbral-rapido-lento-criterio-exacto-n2.md`) analizaron $b^P(p)$ con $E$ **congelado** — un
mapa de un solo agente. Aquí, ambos lados se mueven, con la misma forma mínima de
atención de dos regiones ($N=2$, claves fijas $\pm1$) que el resto de la sesión, pero
dejando que el **valor** de cada lado dependa del estado del otro:
$$b^P(p,E) := E + \tanh(p/T), \qquad b^E(p,E) := -p + \tanh(E/T).$$
(Instancia mínima e ilustrativa, no la Definición 1 general con $R$ regiones vectoriales
— igual que el resto de esta sesión usó $N=2$ escalar por tratabilidad. La asimetría de
signo, $+E$ del lado de $P$ pero $-p$ del lado de $E$, es una elección de modelado
—"P se deja atraer por $E$; $E$ se aleja de $P$"— análoga a una persecución, no derivada
de un principio más profundo; se justifica sólo por dar un caso instructivo, igual que
$V_+=1,V_-=-1$ en los archivos anteriores no se derivó de nada más profundo tampoco.)

$$F_P(p,E)=p+\eta\,b^P(p,E), \qquad F_E(p,E)=E+\eta\,b^E(p,E).$$

## El punto fijo y su Jacobiano

$(0,0)$ es punto fijo: $b^P(0,0)=0+\tanh(0)=0$, $b^E(0,0)=-0+\tanh(0)=0$. ✓.

Jacobiano de $(b^P,b^E)$ en $(0,0)$:
$$\frac{\partial b^P}{\partial p}=\frac1T(1-\tanh^2(0))=\frac1T, \qquad
\frac{\partial b^P}{\partial E}=1, \qquad
\frac{\partial b^E}{\partial p}=-1, \qquad
\frac{\partial b^E}{\partial E}=\frac1T.$$

**Esto tiene la MISMA FORMA que el molde de Proposición 8** ($x_P^{t+1}=a_0x_E^t+\theta_P$,
$x_E^{t+1}=c_0x_P^t+\theta_E$), con pendientes cruzadas
$$a_0 := \frac{\partial b^P}{\partial E}\Big|_{(0,0)} = 1, \qquad
c_0 := \frac{\partial b^E}{\partial p}\Big|_{(0,0)} = -1, \qquad a_0c_0=-1.$$
**Corrección tras chequeo adversarial: esto NO es una instancia admisible de Proposición
8.** Proposición 8 exige $|a_0c_0|<1$ (línea 767) — aquí $|a_0c_0|=1$ exactamente, el
valor límite excluido. Peor aún: por construcción ($\tanh'(0)=1$, términos cruzados sin
escalar por $T$), **cualquier** instancia de esta familia tiene $|a_0c_0|=1$ exactamente
— nunca $<1$. No hay forma de ajustar $T$ para entrar al dominio de Proposición 8 con
esta construcción. Es, en el mejor de los casos, un caso límite adyacente al dominio de
Proposición 8, no una instancia de él.

## El régimen $a_0c_0<0$: por qué la cita de la línea 776-777 no aplica aquí

**Retirado.** La versión original de esta sección citaba la línea 776-777 de Proposición
8 ("la raíz es real si $a_0c_0\ge0$ y imaginaria pura si $a_0c_0<0$") como si confirmara
la inestabilidad encontrada abajo. El chequeo adversarial mostró que esto es exactamente
lo opuesto de lo que hace falta: esa línea es sobre la **EDO continua** de la capa
rápida, donde la raíz —real o imaginaria— **siempre tiene parte real negativa** (i.e.,
esa EDO es establemente estable en ambos casos). El hallazgo de este archivo es sobre el
**mapa discreto** $D_xF$, con una conclusión de **inestabilidad**. Citar esa línea como
apoyo era, sin querer, presentar una confirmación de estabilidad como si fuera una
confirmación de inestabilidad — el mismo tipo de error continuo/discreto que
`bivector-fast-layer-discrete-stability.md` ya había encontrado y corregido una vez.

## La inestabilidad, verificada directamente sobre $D_xF$ — el resultado que sí sobrevive,
sin apoyarse en Proposición 8 en absoluto

$D_xF$ en $(0,0)$ es $I+\eta M$, $M=\begin{pmatrix}1/T & 1\\ -1 & 1/T\end{pmatrix}$.
$\mathrm{tr}(M)=2/T$, $\det(M)=1/T^2-(1)(-1)=1/T^2+1>0$. Discriminante de
$M$: $\mathrm{tr}(M)^2-4\det(M) = 4/T^2-4/T^2-4=-4<0$ — **autovalores complejos**,
$\lambda_M = 1/T\pm i$, para **todo** $T>0$ (el discriminante es $-4$ exactamente,
independiente de $T$ — no es un caso límite frágil).

Autovalores de $D_xF=I+\eta M$: $\lambda_{D_xF}=(1+\eta/T)\pm i\eta$.
$$|\lambda_{D_xF}|^2 = (1+\eta/T)^2+\eta^2 \ge 1 \quad\text{(estrictamente, ya que }(1+\eta/T)^2>1\text{ para todo }\eta,T>0\text{)}.$$

**Inestable, incondicionalmente, para todo $\eta>0,T>0$** — una inestabilidad
**rotacional** (autovalores complejos con módulo $>1$: una espiral que se aleja del
origen, no una repulsión a lo largo de una sola dirección como en el caso de un solo
agente). Esto es, en el vocabulario del propio paper, una **Reina Roja** —del tipo
exacto que Apéndice L/Proposición 12/13 describen para el nivel de reglas, pero aquí
aparece en el nivel de la **capa rápida misma**, con la parte antisimétrica de $M$
(el par $(+1,-1)$ fuera de la diagonal) jugando el papel del bivector de esa
maquinaria —conectando, esta vez de forma literal y no analógica, con
`bivector-fast-layer-discrete-stability.md`: la parte antisimétrica aquí tiene
$\alpha=1$ (en la notación de ese archivo), y el criterio de Schur-Cohn de ese archivo
predice exactamente esto: con $\delta_S:=\det(I+\eta\cdot(1/T)I)$-ajustado y
$\alpha^2=\eta^2$ empujando $\delta$ hacia arriba, la condición (i) ($|\delta|<1$) se
rompe—.

## Qué es esto, con precisión, y qué no

**Esto NO es una prueba de que la capa rápida de atención acoplada sea siempre
inestable.** Es, exactamente como Proposición 8 mismo, **un caso trabajado**: una
instancia concreta, mínima, del molde $a_0,c_0$, elegida para tener forma cerrada —no
una demostración sobre la Definición 1 general con matrices $W_q,W_k,W_v$ arbitrarias y
$R$ regiones—. Lo que sí establece, con rigor completo dentro de esa instancia:

1. **Retirado.** La correspondencia con Proposición 8 NO es literal — la instancia cae
   exactamente en la frontera $|a_0c_0|=1$ que Proposición 8 excluye de su propio
   dominio ($|a_0c_0|<1$ es hipótesis, no consecuencia). Lo que sí es literal: la
   **forma** algebraica ($x_P^{t+1}=a_0x_E+\theta_P$, etc.) coincide, y las pendientes
   cruzadas se calculan con el mismo tipo de objeto ($\partial b^P/\partial E$) — pero
   la instancia concreta construida aquí no satisface la hipótesis de admisibilidad de
   Proposición 8, así que no hereda ninguna de sus conclusiones ya probadas. El
   resultado de inestabilidad de este archivo se sostiene **por cuenta propia**
   (cálculo directo de autovalores de $D_xF$, sección de arriba), no por herencia de
   Proposición 8.
2. **La inestabilidad rotacional que resulta es del mismo tipo que la Reina Roja de
   reglas** (Apéndice L/M, Proposición 12/13) —pero un nivel más abajo, en la capa
   rápida misma, no en el juego de reglas—. Esto es genuinamente nuevo: nadie en esta
   sesión había mostrado una Reina Roja **de capa rápida** con esta precisión.
3. **No depende de η ni de T** para revertirse —a diferencia del Caso B del criterio
   exacto $N=2$ de un solo agente, donde reducir $\eta$ sí ayudaba—. La rotación crece
   con $\eta$ (el módulo al cuadrado es $(1+\eta/T)^2+\eta^2$, estrictamente creciente en
   $\eta$), así que ni siquiera hay un régimen de $\eta$ pequeño que rescate esta
   instancia particular.

## Lo que falta para que esto sea más que un caso trabajado

Exactamente lo que Proposición 8 mismo declara sobre sí mismo (línea 507): "sólo el caso
lineal-cuadrático de la Proposición 8 se resuelve por completo. Cualquier [generalización]
[...] es un programa de investigación nuevo". Para ir de esta instancia a una afirmación
sobre la Definición 1 general, haría falta:
1. Derivar $a_0,c_0$ para la atención **general** (matrices $W_q,W_k,W_v$, $R$ regiones
   vectoriales) — no construida a mano como aquí, sino como consecuencia de
   $\partial b^P/\partial E$ real (que involucra cómo cambian las *keys* y *values* de
   $P$ cuando $E$ se mueve, un cálculo genuino, no hecho en este archivo).
2. Verificar si el signo $a_0c_0<0$ (inestabilidad rotacional) es genérico para atención
   real o específico de la asimetría elegida aquí ($+E$ vs $-p$) — un experimento mental
   con la asimetría opuesta ($-E$, $+p$) daría $a_0c_0=(-1)(1)=-1<0$ también (mismo
   signo, ya que invertir ambos signos simultáneamente no cambia el producto) — pero una
   asimetría **simétrica** ($+E$, $+p$, ambos atrayendo) daría $a_0c_0=(1)(1)=1$ —
   **corrección**: también $|a_0c_0|=1$ exactamente, el otro extremo excluido
   ($D=1-a_0c_0=0$), no una instancia admisible tampoco. La familia completa de esta
   construcción ($\tanh'(0)=1$ fijo) nunca entra al dominio $|a_0c_0|<1$ de Proposición
   8, en ninguna de sus variantes de signo — para eso haría falta escalar el término
   cruzado (p. ej. $\beta E$ en vez de $E$, con $\beta<1$ ajustable), no sólo cambiar
   signos.

## Siguiente paso

1. **Hecho.** Chequeo adversarial de esta derivación — encontró que la correspondencia
   "literal" con Proposición 8 no se sostiene (frontera excluida, ver arriba) y que la
   cita de la línea 776-777 estaba en el régimen equivocado (continuo, no discreto);
   ambos corregidos inline. El cálculo de $D_xF$ y la conexión con el bivector
   sobrevivieron intactos.
2. Coq: formalizar el cálculo de autovalores complejos de $D_xF=I+\eta M$ y la cota
   $|\lambda|^2\ge1$ — álgebra elemental con `Coq.Reals`, sin necesidad de números
   complejos si se trabaja con $|\lambda|^2=(\mathrm{Re}\,\lambda)^2+(\mathrm{Im}\,\lambda)^2$
   directamente vía la fórmula cuadrática. No hecho todavía.
3. Si se persigue, derivar $a_0,c_0$ para la Definición 1 general (no la instancia
   mínima aquí) — el paso que convertiría este caso trabajado en un resultado sobre el
   marco real, en vez de una instancia ilustrativa más.
