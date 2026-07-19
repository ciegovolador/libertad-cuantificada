# El puente $\gamma\leftrightarrow|\lambda|$ más allá de $a=1$: una condición estructural
real (diagonal cero), no una propiedad de la atención — y por qué la atención
específicamente la viola

**Origen**: el usuario señaló, correctamente, que "ausencia de prueba no es prueba de
ausencia" y pidió, si las dos libertades están conectadas, dejar la atención y buscar el
modelo adecuado. Releyendo Proposición 3/4 directamente (no la atención) se encuentra la
pieza real: Proposición 3(iv) restringe a $a=1$ no porque la fórmula
$|\lambda|=\sqrt{|ac|}$ (Proposición 3(i)) necesite $a=1$ —esa fórmula **ya vale para
cualquier $a,c$**, sin restricción—, sino porque $a=1$ es donde $\gamma$ se identifica
limpiamente con $c$ solo. La verdadera condición estructural detrás de todo el puente es
que la matriz $M=\begin{pmatrix}0&a\\c&0\end{pmatrix}$ tiene **diagonal cero** —sin
términos propios, sólo acoplamiento cruzado—. **Precisión importante, tras chequeo
adversarial**: lo que se generaliza sin restricción a "cualquier sistema acoplado 2D" es
sólo la parte algebraica ($\lambda^2=$producto cruzado); la identificación con $\gamma$
específicamente sigue necesitando coordenadas de persecución reconocibles (ver
correcciones más abajo) — el título de esta sección es la conclusión final, no el punto
de partida ingenuo.

**Estatus (actualizado tras chequeo adversarial)**: la parte puramente algebraica
(diagonal cero $2\times2$ $\Rightarrow\lambda^2=$producto cruzado) sobrevivió intacta y
es genuinamente general, sin restricción a persecución. Dos afirmaciones más fuertes
**no** sobrevivieron como estaban escritas y se corrigen inline: (a) "Corolario 1 aplica
verbatim" era falso — sólo el criterio de umbral $|\lambda|=\sqrt{|\gamma|}$, local, se
hereda, no la tabla completa de destinos globales (eso necesita la estructura afín que
sólo Proposición 3, no Proposición 4, prueba); (b) la identificación $J_{uv}=\gamma$
sigue necesitando coordenadas de persecución reconocibles, no "cualquier" sistema
acoplado — más angosto que el título de esta sección prometía. También se corrigió una
sobre-unificación de tres fallos previos que en realidad tienen distinto grado de
conexión con esta causa (uno confirmado, uno plausible-no-reverificado, uno de tipo
distinto). Pendiente: Coq del hecho algebraico puro.

## Lo que Proposición 3(i) ya prueba, sin restricción a $a=1$

$$M=\begin{pmatrix}0&a\\c&0\end{pmatrix} \implies \lambda^2=ac, \quad |\lambda_\pm|=\sqrt{|ac|}$$
—esto es álgebra lineal elemental de una matriz $2\times2$ con diagonal cero, cierto para
**cualquier** $a,c\in\mathbb{R}$, no sólo para $a=1$—. Proposición 3(iv) restringe a
$a=1$ únicamente para que la identificación $\gamma:=c$ sea **limpia** (sin el factor
extra $\sqrt{|a|}$): con $a=1$, $|\lambda|=\sqrt{|c|}=\sqrt{|\gamma|}$ exactamente; con
$a\neq1$ general, $|\lambda|=\sqrt{|a|}\cdot\sqrt{|\gamma|}$ —**una fórmula igual de
exacta, sólo con un factor de escala adicional**—. Esto ya estaba en el paper, sin
enunciarlo así: **no hay ninguna brecha en extender Proposición 3(i) a $a\neq1$** — la
brecha real, correctamente identificada por Priority 0 de sesiones anteriores, es otra:
ir de este sistema afín **específico** (v,u escalares, dinámica lineal explícita) al $J$
**general** de Proposición 4 (el Jacobiano de un mapa $F$ arbitrario, posiblemente no
lineal, posiblemente de más de dos variables, posiblemente sin que $s$ ni $\gamma$ sean
siquiera coordenadas reconocibles de $F$).

## La condición estructural real: diagonal cero en el punto fijo

**Observación (no un teorema nuevo, una relectura de Proposición 3(i) como criterio
general).** Sea $F:\mathbb{R}^2\to\mathbb{R}^2$ **cualquier** mapa acoplado de clase
$C^1$ (no necesariamente afín, no necesariamente atención), con punto fijo $p^\star=(v^\star,u^\star)$
y Jacobiano $J=\begin{pmatrix}J_{vv}&J_{vu}\\J_{uv}&J_{uu}\end{pmatrix}$ ahí. **Si**
$J_{vv}=J_{uu}=0$ —**sin auto-acoplamiento**: el esfuerzo propio no depende linealmente
de sí mismo, sólo del esfuerzo ajeno, en el punto fijo— **entonces**, por el mismo
álgebra de Proposición 3(i) (aplicada ahora al Jacobiano de $F$, no a $F$ mismo,
legítimo porque Proposición 4 ya establece que la estabilidad la decide $J$, no $F$
directamente):
$$\lambda^2=J_{vu}J_{uv}, \qquad |\lambda_\pm|=\sqrt{|J_{vu}J_{uv}|}.$$
**Corrección tras chequeo adversarial, en dos puntos reales.**

**Primero**: la identificación $J_{uv}=\gamma$ **no es "para cualquier $F$"** — es
"**para cualquier $F$ ya expresado en coordenadas de persecución $v,u$**, con una curva
de reacción $u=u(v)$ reconocible". Esto no es un detalle menor: es exactamente el punto
que Priority 0 ya señaló ("Proposición 4 no contiene la brecha $s$ como coordenada") y
que esta sección, en su redacción original, diluía con la frase "cualquier sistema
acoplado 2D" — más fuerte de lo que la derivación sostiene. Lo genuinamente general,
sin esta restricción, es **sólo** la parte algebraica pura: cualquier $J$ $2\times2$ con
diagonal cero satisface $\lambda^2=J_{vu}J_{uv}$, sin necesitar que $J_{vu},J_{uv}$
signifiquen nada en particular. La identificación con $\gamma$ específicamente sigue
necesitando que el sistema ya tenga la forma de persecución —no es circular (Definición
3 define $\gamma$ así, no hay problema lógico), pero sí es **más angosto** que
"cualquier modelo acoplado", que es lo que la versión original prometía.

**Segundo, más serio**: "Corolario 1 aplica verbatim" es **falso tal como estaba
escrito**. Corolario 1 no es sólo la fórmula $|\lambda|=\sqrt{|\gamma|}$ —es una
clasificación de **destino global de la trayectoria** (converge/oscila/escapa), que
Proposición 3(ii)-(iii) prueban mediante la forma cerrada explícita del sistema
**afín**, no mediante $\rho(J)$ solo. Proposición 4 —el objeto que este archivo
generaliza— da únicamente **estabilidad lineal local**, y sus propios "límites
declarados" (justo después de su enunciado) dicen explícitamente que en el filo
($\rho(J)=1$, i.e. $|\gamma|=1$) "la linealización no decide" — los términos de orden
superior deciden. Así que ni siquiera la fila del filo de Corolario 1 se hereda
automáticamente para un $F$ no afín general; sólo se hereda, con la condición de
diagonal cero, la fórmula $|\lambda|=\sqrt{|\gamma|}$ misma como criterio **local y
necesario** —no la tabla completa de destinos—.

$$|\lambda_\pm|=\sqrt{|\gamma|} \quad \text{(criterio local, no la tabla completa de Corolario 1).}$$

**Lo que sí sobrevive, más angosto pero real**: la parte puramente algebraica
—diagonal cero $2\times2$ $\Rightarrow$ $\lambda^2=$ producto de entradas cruzadas— es
una generalización genuina, sin restricción a la persecución afín, de la Proposición
3(i). La identificación con $\gamma$ y la tabla completa de destinos **sí** siguen
necesitando, respectivamente, coordenadas de persecución reconocibles y la estructura
afín global que sólo Proposición 3 (no Proposición 4) prueba.

## Por qué la atención, específicamente, viola esta condición — y por qué eso, no la
matemática, es lo que impidió el puente todas las veces que se intentó esta sesión

Para la capa rápida de atención (Definición 1/7), el Jacobiano de la conducta $b^P$
respecto a su propio estado $p$ es, en general, **no nulo**:
$$J_{pp} = \frac{\partial b^P}{\partial p}\Big|_{p^\star} \neq 0$$
—ya derivado esta sesión, vía $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$
(Apéndice C) y también en el caso escalar $N=2$
(`h1-exact-criterion-n2-attention.md`: $db/dp=(V_+-V_-)/(2T)(1-\tanh^2)$, genéricamente
no nulo salvo en el límite $T\to\infty$ o en puntos de saturación $|\tanh|\to1$)—. La
atención tiene **auto-atención estructural**: el estado propio influye en la propia
conducta a través de cómo cambia la afinidad $\alpha_i=\langle N,C_i\rangle$ cuando $p$
cambia, incluso sin que el otro jugador se mueva. Esto es, precisamente, lo que rompe la
condición de diagonal cero que Proposición 3 necesita para dar el puente limpio.

**Corrección tras chequeo adversarial: esto explica limpiamente sólo UNO de los tres
intentos, no los tres por igual — la "misma causa, vista tres veces" era más fuerte de
lo que la evidencia sostiene.**
- **La correspondencia con Proposición 8** (`retracted-findings/coupled-attention-proposicion8-correspondence.md`):
  coincidencia limpia y verificada. La construcción de juguete, al fijar $\tanh'(0)=1$
  para el término cruzado, terminó con $J_{vv}=J_{uu}=1/T\neq0$ —diagonal **no** cero,
  violando exactamente la condición identificada aquí—. Esto sí es una instancia directa.
- **La unificación de Euler/centro**: **consistente con** esta explicación (ambos
  ejemplos tenían $J_{vv}\neq0$ contribuyendo a la parte real positiva), pero **no
  re-derivado aquí de forma independiente** —se apoya en el álgebra ya hecha en el otro
  archivo, no verificado de nuevo en éste—. Marcar como plausible, no confirmado.
- **La analogía de un solo agente** ($V_+$ vs. $V_-$): **un tipo de fallo distinto, no
  la misma causa**. Ese caso no tenía $J_{uv}$ en absoluto —le faltaba la segunda
  coordenada/agente por completo—, no es "diagonal distinta de cero con ambas
  coordenadas presentes". Es un fallo relacionado (ambos son, en última instancia,
  sobre qué estructura necesita el puente) pero **no** una instancia del mismo mecanismo
  preciso; agruparlo bajo "la misma causa" sobreclamaba.

**Balance honesto**: uno de los tres casos es una confirmación directa y verificada;
uno es plausible pero no re-verificado; uno es un fallo relacionado pero de un tipo
distinto. Es una explicación parcial, no una unificación completa de los tres.

## "Ditchear la atención por un modelo adecuado": ¿qué modelo real SÍ tiene diagonal cero?

Siguiendo la instrucción del usuario de buscar un modelo adecuado en vez de forzar la
atención: la condición de diagonal cero —"mi próximo esfuerzo depende sólo del esfuerzo
ajeno, nunca del mío propio"— es exactamente la estructura de una **persecución pura**
(Richardson 1960, telaraña de Kaldor 1934, ya citados en Proposición 3) o, en el
vocabulario de teoría de juegos, una **mejor respuesta pura** (*best-response dynamics*)
sin inercia: cada jugador, en cada turno, ignora completamente su propio esfuerzo previo
y responde sólo al del otro. Esto es un modelo real, estudiado, con nombre —dinámica de
mejor respuesta, Cournot (1838) siendo el ejemplo canónico en economía—, no una
construcción de juguete ad hoc.

**Investigado (agente de investigación externo, verificado): dos candidatos reales, no
inventados, con acoplamiento propio genuinamente cero por diseño.**

1. **Slot Attention (Locatello et al., 2020, "Object-Centric Learning with Slot
   Attention", NeurIPS 2020, arXiv:2006.15055) — la mejor coincidencia.** Los *slots*
   atienden únicamente a los tokens de entrada, vía atención normalizada de dos
   pasadas; **no hay término de atención slot-a-slot** en la formulación original —la
   diagonal cruzada entre slots es cero por construcción, no por límite ni
   coincidencia—. Aviso: variantes posteriores (2023+) sí agregan lecturas
   slot-a-slot para *binding*/seguimiento de objetos; citar Locatello 2020
   específicamente, no descendientes, si se quiere preservar la propiedad.
2. **GCN sin auto-lazos (Kipf y Welling, 2017, "Semi-Supervised Classification with
   Graph Convolutional Networks", ICLR 2017, arXiv:1609.02907) — con una confirmación
   independiente valiosa.** La propagación $A$ (sin el "truco de renormalización"
   $\tilde A=A+I$) tiene diagonal cero exacta —promedio de vecinos puro, sin término
   propio—. **Kipf y Welling agregaron $+I$ deliberadamente porque la versión sin
   auto-lazo es espectralmente inestable** (confirmado también por Oono y Suzuki,
   2020, ICLR, "Graph Neural Networks Exponentially Lose Expressive Power for Node
   Classification", arXiv:1905.10947) — **esto no contradice el criterio de este
   archivo, lo confirma de forma independiente**: diagonal cero da la dicotomía
   delicada de Corolario 1 (estable sólo para $|\gamma|<1$), no estabilidad
   automática; el hallazgo empírico de Kipf y Welling —que hubo que añadir el término
   propio para evitar inestabilidad— es exactamente el tipo de fragilidad que
   Corolario 1 ya predice para el régimen de diagonal cero.

**Lo que NO funcionó como candidato**: Perceiver/Perceiver IO (Jaegle et al., 2021,
ICML, arXiv:2103.03206; y arXiv:2107.14795) intercala atención cruzada con bloques de
**auto-atención estándar** sobre los latentes —la capa compuesta, a diferencia de la
sub-capa de atención cruzada aislada, no tiene diagonal cero—. Descartado como
candidato limpio.

**No se encontró** ningún trabajo que enmarque explícitamente "con/sin auto-lazo" como
"diagonal cero/no cero del Jacobiano" en esos términos exactos —la literatura lo discute
vía espectro de la matriz de adyacencia, no vocabulario de Jacobiano—; ese encuadre
parece ser una contribución propia de este archivo, no algo ya publicado, y se reporta
como tal, no como hallazgo verificado en la literatura.

**Precisión honesta antes de proponer aplicación**: ni Slot Attention ni GCN son
sistemas de **dos** agentes como la persecución de Proposición 3 —Slot Attention tiene
múltiples slots atendiendo a múltiples tokens; GCN tiene un grafo de $n$ nodos—. Pasar
de "diagonal cero en un sistema 2D" a estos casos multi-entidad necesitaría la misma
generalización a $N\ge3$ que `h1-exact-criterion-n2-attention.md` dejó como conjetura no
perseguida (multiplicidad de puntos fijos, alternancia de estabilidad) — instanciar el
puente $\gamma\leftrightarrow|\lambda|$ concretamente en Slot Attention o GCN es un paso
más, no hecho aquí, no sólo "encontrar el nombre correcto".

## Qué es esto, con precisión, y qué no

**No cierra la brecha de Proposición 4 en general** —Proposición 4 sigue sin tener $s$
como coordenada para un $F$ arbitrario; este archivo da una condición **suficiente**
(diagonal cero) bajo la cual el puente se recupera exactamente, no una prueba de que
$\rho(J)$ y $\gamma$ se relacionen siempre—. **Sí es, genuinamente, una extensión real
del puente** más allá de $a=1$, con una condición estructural nombrada y verificable, y
una explicación —no una excusa— de por qué la atención específicamente no la satisface.

## Siguiente paso

1. **Hecho.** Chequeo adversarial — encontró y corrigió dos sobreclamos reales
   ("Corolario 1 verbatim", "cualquier sistema acoplado"), ver correcciones inline
   arriba. La parte algebraica pura sobrevivió intacta.
2. **Hecho.** Coq: `coq/theories/ZeroDiagonalGammaLambda.v` — formaliza el polinomio
   característico ($\mathrm{tr}=0$, $\det=-ac$), el hecho de módulo en ambos casos de
   signo ($ac\ge0$ real, $ac<0$ imaginario puro, mismo $\sqrt{|ac|}$ en ambos), y el
   corolario específico para $\gamma$. Sin `coqc` nativo disponible, verificado a mano.
3. **Hecho.** Investigación de instancias reales con diagonal estructuralmente cero:
   Slot Attention (Locatello et al. 2020) y GCN sin auto-lazos (Kipf y Welling 2017,
   con confirmación independiente de Oono y Suzuki 2020) — ver arriba. Ninguno
   instanciado todavía como ejemplo concreto de dos entidades (ambos son sistemas
   multi-entidad, necesitan la generalización $N\ge3$ pendiente, no sólo un nombre).
4. **Pendiente**: instanciar el puente extendido concretamente en Slot Attention o GCN
   —requiere primero resolver, o al menos acotar, la generalización a $N\ge3$ que
   `h1-exact-criterion-n2-attention.md` dejó como conjetura—. Paso más grande que
   cualquiera de los anteriores; no iniciado.
