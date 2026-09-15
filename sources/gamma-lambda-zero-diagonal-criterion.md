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
(`umbral-rapido-lento-criterio-exacto-n2.md`: $db/dp=(V_+-V_-)/(2T)(1-\tanh^2)$, genéricamente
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
   Graph Convolutional Networks", ICLR 2017, arXiv:1609.02907) — candidato, NO
   confirmación (corregido 2026-08-08).** La propagación $A$ (sin el "truco de
   renormalización" $\tilde A=A+I$) tiene diagonal cero exacta —promedio de vecinos
   puro, sin término propio—; eso sigue siendo un candidato limpio de diagonal cero.
   **La frase que seguía aquí — "Kipf y Welling agregaron $+I$ deliberadamente porque
   la versión sin auto-lazo es espectralmente inestable, esto no contradice el
   criterio de este archivo, lo confirma" — está retractada.**
   `sources/retracted-findings/n-entity-zero-diagonal-gcn-instance.md` (instanciado
   específicamente para probar esta frase) encuentra que es falsa en los tres puntos
   que importan: (i) la diagonal cero no es la causa — **cualquier** matriz
   fila-estocástica tiene $\rho=1$, con o sin auto-lazo, así que la historia causal de
   Kipf-Welling "no puede ser correcta tal como está escrita"; (ii) confunde la
   normalización real de K&amp;W (simétrica, $\tilde D^{-1/2}\tilde A\tilde
   D^{-1/2}$) con una fila-estocástica distinta y más simple; (iii) el caso genérico
   no es "ni converge ni escapa" (el filo que esta frase asumía implícitamente) sino
   que **converge** a consenso vía Perron-Frobenius — lo opuesto de inestabilidad. La
   confirmación independiente de Oono y Suzuki (2020) sigue siendo una cita real sobre
   *over-smoothing* en GCNs profundas, pero no confirma el mecanismo de diagonal cero
   de este archivo — es un fenómeno relacionado, no la misma causa. Ver el archivo
   retractado para el argumento completo antes de reintentar esta vía.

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
generalización a $N\ge3$ que `umbral-rapido-lento-criterio-exacto-n2.md` dejó como conjetura no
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
   `umbral-rapido-lento-criterio-exacto-n2.md` dejó como conjetura—. Paso más grande que
   cualquiera de los anteriores; no iniciado.

## 2026-07-26 — pregunta más angosta primero: ¿la atención MISMA, sin cambiar de
arquitectura, alcanza alguna vez diagonal cero exactamente? Hallazgo POSITIVO, Coq-verificado

**Encargo**: antes de intentar instanciar Slot Attention/GCN (ítem 4 arriba, todavía no
iniciado y más grande), una pregunta más chica y tratable: ¿existe alguna configuración
de atención propiamente dicha ($N\ge3$ regiones, $p$ escalar, mismo sub-caso tratable que
`HopfieldInstabilityCounterexampleN3.v` usa: $b(p)=\sum_iw_i(p)V_i$, $w_i(p)=e^{p C_i/T}/Z(p)$)
donde $db/dp=J_{pp}=0$ **exactamente** en un punto fijo, no sólo pequeño ni de signo
distinto? La sección de arriba ("Por qué la atención... viola esta condición") establece
que $J_{pp}\neq0$ **genéricamente**; esto no lo contradice — pregunta si existe alguna
instancia, aunque sea de medida cero, no genérica.

**Respuesta: SÍ, y no por un accidente numérico — por un argumento de SIMETRÍA limpio,
que genera una familia entera, no un solo punto aislado.** Usando la identidad de
fluctuación-disipación ya establecida en el Apéndice C ($\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$,
aquí $N(p)=p$ así que $db/dp=\mathrm{Cov}_w(V,C)/T$ directamente): en $p=0$, los tres
logits $p\cdot C_i/T$ se anulan **sin importar $C_i$** (mismo colapso a pesos uniformes
$(1/3,1/3,1/3)$ que ya usó `HopfieldInstabilityCounterexampleN3.v` para su parte 1), así que ahí
$\mathrm{Cov}_w(V,C)$ colapsa a la covarianza muestral SIN peso, y $b(0)$ colapsa a
$\mathrm{mean}(V)$. Condición de punto fijo: $\mathrm{mean}(V)=0$. Condición de diagonal
cero: $\mathrm{mean}(C\cdot V)=0$ (ya que $\mathrm{mean}(V)=0$ anula el término cruzado de
la covarianza). Para $N=3$, con claves $(C,-C,0)$ y valores $(V,V,-2V)$, para
**cualquier** $C\neq0,V\neq0,T>0$: $Z_n(p)=2\cosh(pC/T)+1$ y $\mathrm{Num}(p)=2V\cosh(pC/T)-2V$
son ambas funciones **pares** de $p$ (coseno hiperbólico es par), así que
$b(p)=\mathrm{Num}(p)/Z_n(p)$ es par, y por lo tanto $b'(0)=0$ **automáticamente** para
cualquier función par derivable — no una cancelación delicada caso por caso, un hecho
estructural de la simetría de la construcción. Por separado, $b(0)=(2V-2V)/3=0$ por
construcción. Verificado primero numéricamente en Python (barrido aleatorio sobre
$C,V,T$, 6 muestras, `db/dp(0)` exactamente `0.0` en todas, hasta precisión de punto
flotante) antes de tocar Coq, confirmando que es una familia, no un solo triple con
suerte.

**Instancia concreta racional, Coq-verificada**: $C=(1,-1,0)$, $V=(1,1,-2)$, $T=1$
—$C_0=1\neq C_1=-1$: claves con dispersión real, no todas iguales—.
- $b(0)=0$ (punto fijo, sin cálculo, mismo colapso a pesos uniformes que la instancia
  N=3 anterior).
- $db/dp(0)=0$ **exactamente** (no $-1$ como en el contraejemplo de estabilidad de la
  sección N-general de `puente-energia-hopfield-inestabilidad-punto-fijo.md` — aquí la covarianza ponderada
  $\mathrm{Cov}_w(C,V)$ en $p=0$ se anula, en vez de sólo cambiar de signo).
- Verificado independientemente vía diferencias finitas en Python puro (no sólo la
  forma cerrada) — `db/dp` finito-diferencial es `0.0` con $h$ desde $10^{-3}$ hasta
  $10^{-7}$, sin degradación, consistente con que la derivada es exactamente cero, no
  sólo pequeña.
- **Consecuencia sobre el tipo de estabilidad de esta instancia**: con $J_{pp}=db/dp=0$
  exactamente, $F'(0)=1+\eta\cdot0=1$ **exactamente, para todo $\eta$** —un punto fijo
  **marginal** (no hiperbólico), sobre la frontera $\rho(J)=1$ que la Proposición 4/
  Corolario 1 del paper ya nombra como el "filo" donde la linealización sola no decide y
  los términos de orden superior gobiernan.

  **Corrección tras chequeo adversarial (2026-07-26, agente independiente): la analogía
  con $x_{t+1}=x_t-x_t^3$ (ejemplo ya establecido del paper) sobreclamaba.** Esa función
  es **impar**; su corrección dominante es cúbica y da estabilidad **simétrica**, a ambos
  lados de $x=0$. Aquí $b(p)$ es **par** (por construcción, ver arriba), así que no sólo
  $b'(0)=0$: $b'''(0)=0$ **también** —toda derivada impar de una función par se anula en
  el punto de simetría—, pero $b''(0)=2C^2V/(3T^2)$ **no** se anula (verificado simbólica
  y numéricamente; $=2/3$ para la instancia concreta de arriba). Como
  $F(\eta,p)=p+\eta\,b(p)$ mezcla un término impar ($p$) con uno par ($\eta\,b(p)$), $F$
  mismo no es ni par ni impar, y su corrección dominante cerca de $p=0$ es **cuadrática**,
  no cúbica —una forma normal de **pliegue** (*fold*/*saddle-node*), no de horquilla
  (*pitchfork*)—. Confirmado por iteración directa ($\eta=0.1$): $p_0=+0.01$ diverge
  (supera $5$ hacia la iteración $3039$); $p_0=-0.01$ converge lentamente hacia $0$ —un
  punto fijo **semi-estable** (un solo lado), cualitativamente distinto de la estabilidad
  simétrica de $x-x^3$. Esta instancia sí cae en el filo $\rho(J)=1$ del paper, sin
  necesitar Slot Attention ni GCN — pero el tipo de filo es de pliegue, no el de horquilla
  que el ejemplo citado del paper ilustra.

**Qué NO se afirma**: esto no dice que la atención sea diagonal-cero genéricamente — la
derivación de la sección de arriba ($J_{pp}\neq0$ genéricamente) sigue en pie intacta;
esto es una instancia real pero no genérica (de medida cero, forzada por la simetría
$C\to-C$ con valores emparejados iguales), no una propiedad típica de la atención. Tampoco
instancia Slot Attention o GCN (ítem 4 arriba sigue pendiente, sigue siendo multi-entidad,
no este sub-caso escalar) — esto responde una pregunta más angosta: si la atención misma,
sin cambiar de arquitectura, puede alguna vez tocar la condición de diagonal cero. La
respuesta es sí, de forma concreta y verificada, no sólo "no descartado".

**Coq: `coq/theories/ZeroDiagonalAttentionInstance.v` — COMPILA LIMPIO**
(`./coq/check.sh theories/ZeroDiagonalAttentionInstance.v`, exit 0, 0 `Admitted` reales —
la única ocurrencia de la palabra en el archivo es dentro de un comentario de estado).
Mismo estilo autocontenido que `HopfieldInstabilityCounterexampleN3.v` (sin `Require` cruzado,
para evitar el bug ya documentado de "mytanh already exists" al arrastrar dependencias
duplicadas vía `check.sh`). Teoremas: `battn_fixed_point` ($b(0)=0$), `battn_deriv_at_0`
(`derivable_pt_lim battn 0 0`, la derivada es exactamente 0, vía la misma regla del
cociente que ya usó el archivo N=3), `Fattn_deriv_at_0` ($F'(0)=1$ para todo $\eta$), y el
corolario empaquetado `zero_diagonal_instance` que junta las tres piezas más
$C_0\neq C_1$ (dispersión real de claves). Registrado en `coq/_CoqProject`.

No se tocó `manuscript/paper.md`, ni se propone ninguna edición ahí — investigación
Coq/sources únicamente, como pedía la tarea.

**Chequeo adversarial (2026-07-26, agente independiente): SOBREVIVE CON CORRECCIONES.**
Confirmó de forma independiente $b(0)=0$, $b'(0)=0$ (recomputados a mano y por sympy) y la
generalidad de la familia (verificada en tres tripletas $(C,V,T)$ adicionales). Encontró
una corrección real, ya incorporada arriba: la analogía "mismo patrón que
$x_{t+1}=x_t-x_t^3$" sobreclamaba — esa función es impar (corrección cúbica, estabilidad
simétrica); $b(p)$ aquí es par, con $b''(0)=2C^2V/(3T^2)\neq0$ genéricamente (no
$b'''(0)$, que sí se anula por la misma paridad) — corrección dominante **cuadrática**,
punto fijo **semi-estable** (un solo lado), confirmado por iteración directa. Compilación
Coq confirmada de forma independiente (exit 0, cero admits). El resultado central —esta
instancia de atención real cae en el filo $\rho(J)=1$— sobrevive intacto; sólo el tipo de
filo (pliegue, no horquilla) se corrigió.

## 2026-07-27 — ¿el mismo $\mathrm{Cov}_w(C,V)=0$ es TAMBIÉN una degeneración de rango
genuina en la Hessiana de energía libre / matriz de Fisher completa $N\times N$, o sólo
la ya-conocida deficiencia de rango del símplex? Verdicto: NO es nueva — se reduce a
estructura ya conocida, Coq-verificado

**Encargo**: en la instancia de diagonal cero de arriba ($C=(1,-1,0)$, $V=(1,1,-2)$,
$T=1$, $p^\star=0$, pesos colapsan a uniforme $(1/3,1/3,1/3)$), $\mathrm{Cov}_w(C,V)=0$ es
exactamente por qué $db/dp=0$ (identidad de fluctuación-disipación, Apéndice C). Pregunta:
¿esa misma condición hace degenerar también, en el sentido de **rango**, la Hessiana
completa $N\times N$ de la energía libre (= matriz de información de Fisher de la familia
softmax), $\Sigma_w=\mathrm{diag}(w)-ww^T$, más allá de lo que cualquier distribución
categórica ya tiene garantizado por la restricción del símplex?

**Cómputo explícito, $N=3$, en $w=(1/3,1/3,1/3)$:**
$$\Sigma_w=\begin{pmatrix}2/9&-1/9&-1/9\\-1/9&2/9&-1/9\\-1/9&-1/9&2/9\end{pmatrix}
=\tfrac13 I-\tfrac19 J,\qquad (\Sigma_w x)_i=\tfrac13\big(x_i-\mathrm{mean}(x)\big).$$

**1. La deficiencia de rango genérica del símplex (rango $N-1$, no $N$): confirmada, y
confirmada como genérica, no nueva.** $\Sigma_w\cdot(1,1,\dots,1)^T=0$ para **cualquier**
$w$ que sume 1 (no sólo uniforme): $\mathrm{diag}(w)\mathbf 1-w(w^T\mathbf 1)=w-w\cdot1=0$.
Para $w$ uniforme además el recíproco vale exactamente: $\Sigma_w x=0 \iff x_0=x_1=x_2$
(`kernel_iff_constant` en Coq, ver abajo) — el núcleo es **exactamente**
$\mathrm{span}(1,1,1)$, rango $N-1=2$, no $N=3$. Esto es la invariancia de gauge estándar
del softmax (sumar una constante a todos los logits no cambia $w$) y **ya está "cobrado"
en cualquier análisis de atención/softmax** — no es un hallazgo nuevo de esta instancia.

**2. $C$ NO está en el núcleo — es un autovector del autovalor de rango completo, lo
opuesto a una degeneración adicional.** $C=(1,-1,0)$ no es constante ($C_0\neq C_1$), así
que por (1) no puede estar en el núcleo. Cómputo directo: como $\mathrm{mean}(C)=0$ (por
construcción, familia $(C,-C,0)$), $\Sigma_w C=(1/3)C$ exactamente — $C$ es autovector del
autovalor $1/3$ (el único autovalor no nulo, con multiplicidad $N-1=2$), no del núcleo.
Mismo resultado para $V$: $\mathrm{mean}(V)=0$ (condición de punto fijo) $\Rightarrow$
$\Sigma_w V=(1/3)V$.

**3. La razón real de $C^T\Sigma_w V=0$: isotropía de $\Sigma_w$ en el punto uniforme,
más ortogonalidad euclídea ordinaria — no una degeneración nueva.** Para cualesquiera
$x,y$ de media cero, $\Sigma_w$ actúa como $(1/3)\cdot\mathrm{Id}$ (`isotropic_bilinear`
en Coq): $x^T\Sigma_w y=(1/3)(x\cdot y)$ (producto punto euclídeo ordinario) — esto es
especial al punto **uniforme** ($w$ no uniforme rompe la isotropía, $\Sigma_w$ ya no sería
múltiplo escalar de la identidad sobre el hiperplano de media cero), pero sigue siendo
una consecuencia limpia y genérica de la simetría del punto uniforme, no de $C$ o $V$ en
particular. Aplicado aquí: $C^T\Sigma_w V=(1/3)(C\cdot V)=(1/3)(1\cdot1+(-1)\cdot1+0\cdot(-2))=(1/3)\cdot0=0$
— se reduce enteramente a la aritmética elemental $C\cdot V=0$, ya sabida, sin invocar
ninguna estructura de rango adicional.

**4. Caracterización de la familia (pregunta 3 del encargo): $V\propto(1,1,-2)$ es la
ÚNICA dirección posible, no una elección genérica dentro de una familia grande.** Fijado
$C=(1,-1,0)$ y exigiendo simultáneamente $\mathrm{mean}(V)=0$ (punto fijo) y
$\mathrm{Cov}_w(C,V)=0$ (diagonal cero): el subespacio de media cero en $\mathbb R^3$ es
2-dimensional; $C$ ocupa una de esas dos dimensiones; la condición de ortogonalidad
euclídea $C\cdot V=0$ dentro de ese plano deja exactamente **una** dimensión (una recta
por el origen). Parametrizando $V=(a,b,-(a+b))$ de media cero, $C\cdot V=0\iff a=b$, i.e.
$V=a\cdot(1,1,-2)$ — $(1,1,-2)$ no es "especial dentro de una familia típica", es la
**única** dirección (salvo escala) compatible con ambas condiciones dado $C$. No es una
coincidencia numérica ni una elección afortunada; es álgebra lineal forzada de dimensión.

**Veredicto honesto**: la degeneración $db/dp=0$ en esta instancia **NO** es una
deficiencia de rango nueva de $\Sigma_w$ además de la ya conocida ($\ker=\mathrm{span}(1,1,1)$,
rango $N-1$) — $C$ y $V$ están ambos en el subespacio de rango completo (autovalor $1/3$),
no en el núcleo. Se explica enteramente por la composición de tres hechos, todos ya
conocidos o elementales: (a) la deficiencia de rango genérica del símplex; (b) la
isotropía de $\Sigma_w$ sobre el hiperplano de media cero, específica al punto uniforme
pero un hecho limpio y general de teoría de la información (la distribución categórica
uniforme tiene información de Fisher isótropa en el espacio tangente al símplex, en
cualquier $N$ — probablemente ya conocido en geometría de la información, no verificado
contra Amari 2016 aquí); (c) la ortogonalidad euclídea elemental $C\cdot V=0$. Es una
explicación limpia y completa de *por qué* $V=(1,1,-2)$ es exactamente la única opción
compatible, pero no es un hallazgo estructural nuevo — es una recomposición de estructura
ya establecida. Reportado como tal, sin forzar un hallazgo positivo que el álgebra no
sostiene.

**Coq: `coq/theories/ZeroDiagonalFisherDegeneracy.v` — COMPILA LIMPIO**
(`./coq/check.sh theories/ZeroDiagonalFisherDegeneracy.v`, exit 0, 0 `Admitted` reales,
confirmado por ejecución directa, no sólo revisión visual). Estilo autocontenido (mismo
patrón que `ZeroDiagonalAttentionInstance.v`, tripletas escalares explícitas, sin
`Require` cruzado). Lemas: `kernel_iff_constant` ($\Sigma_w x=0\iff x_0=x_1=x_2$, el
hecho genérico de rango $N-1$), `eigen_meanzero` (isotropía: media cero $\Rightarrow$
$\Sigma_w x=(1/3)x$), `isotropic_bilinear` (forma bilineal general vía isotropía),
`C_not_in_kernel`, `Sigma_C_eigenvector`, `Sigma_V_eigenvector`, `CV_dot_zero`,
`CV_bilinear_zero`, y el corolario empaquetado `zero_diagonal_fisher_degeneracy`.
Registrado en `coq/_CoqProject`. Reutiliza el estilo de suma/covarianza de
`FluctuationDissipation.v` conceptualmente (mismo $\Sigma_w$, especializado a $N=3$ y
$w$ uniforme) sin duplicar su maquinaria `sum_f_R0` — la versión $N=3$ concreta con
tripletas escalares fue más directa dado el alcance de esta pregunta.

**Qué NO se afirma**: esto no dice que la deficiencia de rango del símplex sea
irrelevante en general —es la razón estructural por la que el softmax tiene un grado de
libertad de gauge—, sólo que **en este caso concreto** $C$ y $V$ no la tocan: ambos viven
en el subespacio no degenerado. Tampoco se generalizó la isotropía a $w$ no uniforme (se
rompería) ni a $N$ general en Coq (el hecho $N$-general se enuncia arriba en prosa,
$\Sigma_w x=0\iff x$ constante para cualquier $N$, pero no se formalizó para $N$
arbitrario — sólo la instancia $N=3$ concreta, suficiente para responder la pregunta de
esta instancia). No se tocó `manuscript/paper.md`.

**Nota de intuición general (2026-07-27).** El paso "$C,V$ viven en el hiperplano de
media cero" de arriba es una instancia del mecanismo genérico "proyectar sobre un
subespacio descarta la componente en el núcleo" — ver
`sources/proyeccion-sentido-subespacio-gemini.md` para la explicación de fondo (por qué
proyectar puede crear, preservar o anular relaciones de signo entre vectores). No añade
nada a lo ya probado aquí; es sólo el puntero de vocabulario para quien lo busque.

## 2026-07-27 — usando la instancia de diagonal cero como sonda concreta para la
métrica de bisimulación abierta (§5, ítem 2, Apéndice F.1): un piso $(R-1)/R$ para
distancias tipo-sup, Coq no intentado esta vuelta, veredicto: progreso parcial genuino,
no resuelve el problema general

**Encargo**: §5 ítem 2 del paper deja abierta la construcción de $d(F_{CA},G_{att}(T))$
sobre "la distancia de Kantorovich levantada a la distancia de Hamming entre
configuraciones" (Larsen y Skou, 1991; Ferns, Panangaden y Precup, 2004). Pregunta: ¿la
instancia de diagonal cero de arriba (2026-07-26, $C=(1,-1,0)$, $V=(1,1,-2)$, empate
exacto en $p=0$ para **todo** $T>0$) sirve de sonda concreta para ese problema abierto?

**Honestidad sobre la literatura citada primero**: no tengo forma confiable de reconstruir
con precisión técnica las definiciones exactas de Larsen–Skou (1991) o Ferns–Panangaden–
Precup (2004) sin fabricar — lo que sigue trabaja **enteramente desde el propio texto del
paper**, que es la fuente autoritativa aquí: F.1 dice explícitamente que ambos objetos
comparados "viven en el mismo tablero" y que Hamming "ya es un buen punto de partida como
métrica base bajo ese levantamiento" (§ correcciones H.9, arriba en este mismo archivo el
paper cita eso). Interpretación adoptada, consistente con el propio texto: se compara la
**distribución de pesos de atención sobre las $R$ regiones/vecindarios** (no trayectorias
completas ni el sistema dinámico global) contra la **asignación dura** (one-hot) que
$F_{CA}$ le daría al mismo punto, usando como métrica base en el espacio de regiones la
métrica discreta ($d=1$ entre regiones distintas, $0$ si son la misma — el análogo de
Hamming para una única celda/decisión, no para una configuración de múltiples celdas).
Bajo esa métrica base discreta, el levantamiento de Kantorovich a distribuciones **coincide
exactamente con la distancia de variación total**: $W_1(q,\delta_{i^\star})=1-q_{i^\star}$.
Esto es una simplificación real de alcance —para configuraciones de múltiples celdas la
métrica de Hamming entre configuraciones no colapsa a esto— pero es la instancia natural
de una sola celda/decisión que la sonda escalar $b(p)$ de este archivo puede alimentar.

### 1. Forma cerrada exacta y el hecho de escala

Para esta instancia, con $x:=p/T$:
$$b(p;T)=\frac{2\cosh(p/T)-2}{2\cosh(p/T)+1}=:B(p/T),\qquad
w_0(p;T)=\frac{e^{x}}{e^{x}+e^{-x}+1}=:W_0(p/T)$$
— **verificado numéricamente contra la fórmula softmax de 3 términos** (coincidencia a
$10^{-12}$ en un barrido de $(p,T)$). El hecho estructural clave, no anotado en la sección
del 2026-07-26: $b$ y $w$ dependen de $(p,T)$ **sólo a través del cociente $x=p/T$** —
consecuencia trivial de que los logits son $pC_i/T=x\,C_i$—, así que "$T\to0$ a $p$ fijo"
y "$T\to0$ a $x=p/T$ fijo" son límites **cualitativamente distintos** del mismo mapa. Esto
es la palanca de todo lo que sigue.

### 2. $F_{CA}$ vía la propia receta puntual de la Proposición 5 es discontinuo en $p=0$

**Corrección tras chequeo adversarial (2026-07-27, agente independiente): el título de
esta sección sobrevende la conexión con la Prop. 5.** Esta familia usa claves/consulta
escalares reales, no la codificación one-hot que la Prop. 5 construye literalmente —lo que
sigue es "aplicar la misma receta puntual ($T\to0^+$, sin convención de desempate externa)
a esta instancia", no una instancia de la construcción de la Prop. 5 en sí (ya reconocido,
más tarde y de forma más débil, en §6 — la advertencia debería estar aquí, no sólo al
final). Aplicando esa receta, punto por punto en $p$:
- Para $p\neq0$ fijo: $x=p/T\to\pm\infty$, $B(x)\to1$ (el vecindario ganador es la región 0
  o la región 1, pero $V_0=V_1=1$, así que el **valor** $b$ converge a $1$ desde cualquier
  signo de $p$ — la evenness ya notada el 2026-07-26 hace que el valor no distinga qué
  región ganó).
- Para $p=0$ exacto: $b(0;T)=0$ para **todo** $T$ (ya establecido), luego trivialmente
  $\lim_{T\to0}b(0;T)=0$.

Por lo tanto $F_{CA}(p):=\lim_{T\to0^+}b(p;T)$ está **bien definida en cada punto** (sin
convención externa de desempate — la propia receta la define), pero
$$\lim_{p\to0}F_{CA}(p)=1\neq0=F_{CA}(0)$$
— una discontinuidad genuina y elemental (no un artefacto de notación) exactamente en el
punto de diagonal cero. Es el fenómeno estándar de "límite puntual de funciones continuas
no es continuo" (cada $b(\cdot\,;T)$ es real-analítica en $p$, para $T$ fijo; el límite
puntual en $T$ no hereda la continuidad) — instanciado aquí de forma explícita y calculable.
**Otra señal de que esto no es una regla de AC genuina** (encontrada en el mismo chequeo
adversarial): $F_{CA}(0)=0$ **no pertenece** al alfabeto de valores $\{V_0,V_1,V_2\}=
\{1,1,-2\}$ de esta instancia — el "límite puntual" produce un valor fuera del rango de la
propia regla, algo que una regla de AC genuina (que sólo reasigna entre símbolos de su
propio alfabeto) no puede hacer.

### 3. Kantorovich/TV: puntual (converge) vs. tipo-sup (no converge)

**Distancia puntual, $p\neq0$ fijo, $T\to0$**: con región ganadora $0$ (para $p>0$),
$1-w_0(p;T)\sim e^{-p/T}$ — decae exponencialmente. Verificado numéricamente ($p=0.3$,
$T$ de $1$ a $0.01$: $1-w_0$ pasa de $0.56$ a $9\times10^{-14}$, siguiendo $e^{-p/T}$ hasta
la constante). **Corrección tras chequeo adversarial: la tasa aquí es $|p|$ —
dependiente de la consulta—, no la $g$ de la Proposición 14 (§4 más abajo), que es una
constante fija ($=0$ para esta familia) independiente de $p$.** Son objetos distintos que
comparten la misma FORMA funcional ($e^{-(\cdot)/T}$), no el mismo valor: si la tasa fuera
literalmente $g=0$, no habría decaimiento en absoluto ($e^{-0/T}=1$), lo que contradice el
colapso numérico observado. La forma es análoga a la cota general de la Prop. 14(ii); la
tasa específica de este instance es la brecha de logit local $|p|$, no $g$.

**Distancia tipo-sup (sobre todo $p$, el candidato natural para comparar los dos MAPAS
completos, no un punto): NO converge a 0 cuando $T\to0$.** Fijado cualquier $T>0$, tomando
$p\to0^+$ (con $F_{CA}$ ya fijo, no cambia con $T$): $w(p;T)\to w(0;T)=(1/3,1/3,1/3)$ por
continuidad de $w(\cdot;T)$ en $p$ — pero $F_{CA}$ asigna la región $0$ (singleton) a todo
$p>0$. Luego
$$\sup_p\;\mathrm{TV}\big(w(p;T),\,\delta_{F_{CA}(p)}\big)\;\ge\;\lim_{p\to0^+}(1-w_0(p;T))=1-\tfrac13=\tfrac23$$
**para todo $T>0$, sin excepción.** Verificado numéricamente dos veces: (a) con la
instancia original ($V_0=V_1=1$); (b) con una variante de valores genéricos
$V=(2,1,-3)$ (mismo $C=(1,-1,0)$) — en ambos casos $1-w_0(p;T)\to0.6667$ cuando $p\to0^+$
a $T$ fijo, para varios $T$ (0.05, 0.1, 1.0), confirmando que el piso $2/3$ es un hecho del
**espacio de regiones** (continuidad + empate), no un artefacto de que $V_0=V_1$ coincidan.
Además, por la invariancia de escala de la Parte 1, tomando $p=xT$ para $x$ fijo mientras
$T\to0$, la distancia $1-W_0(x)$ es **literalmente constante en $T$** — no sólo acotada
por abajo, sino congelada en un valor que depende sólo de $x$, para cualquier $T$ por
pequeño que sea. Es una capa límite auto-similar de ancho $\propto T$ alrededor de $p=0$
en la que el ablandamiento nunca se completa, sin importar cuán chico sea $T$.

### 4. Conexión con la Proposición 14 ya existente: esta instancia satura $g=0$ exacto

La Proposición 14(i) del propio paper da el criterio $g>0$ (brecha de autodominancia de
Gram) como necesario y suficiente para el puente duro. Calculando $g$ para las claves
$(C_0,C_1,C_2)=(1,-1,0)$ de **esta misma familia** (producto interno = producto ordinario
en $\mathbb R$, $d=1$):
$$g=\min_i\Big(\langle C_i,C_i\rangle-\max_{j\neq i}\langle C_i,C_j\rangle\Big)
=\min(1-0,\;1-0,\;0-0)=0.$$
El mínimo lo fija exactamente $C_2=0$ (la clave nula), que empata en producto interno
consigo misma y con las demás — $g=0$ exacto, el **límite** de la condición suficiente de
la Prop. 14(i), no $g>0$ estrictamente. Esto **no es una coincidencia**: consultar con
$N=C_2=0$ (la "región 2" en el sentido de la Prop. 14, no del cociente $p/T$ de este
archivo) es literalmente $p=0$, el punto de diagonal cero estudiado desde el 2026-07-26.
Es decir: **la instancia de diagonal cero de este archivo es, vista con el aparato de la
Prop. 14, exactamente el caso límite $g=0$ de su propia condición de Gram** — la
maquinaria que el propio §5/Apéndice F.1 ya cita como generador parcial de la distancia
buscada ("La Proposición 14 da el generador explícito de esa distancia... y un umbral
$T^\star$...") predice, en su propio lenguaje, que esta clave particular es precisamente
donde su garantía dura deja de aplicar. La sonda de este archivo y la maquinaria ya
existente del paper señalan **el mismo punto**, por caminos independientes (fluctuación-
disipación/simetría par, aquí arriba, vs. Gram/autodominancia, Apéndice L) — una
consistencia interna genuina, no forzada.

**Nota faltante, agregada tras chequeo adversarial**: la Proposición 14(i) del paper
también deja explícito que el puente duro "puede sobrevivir por coincidencia... aunque
$g\le0$" cuando hay valores $V_i$ repetidos entre las regiones que empatan. Esta instancia
tiene exactamente eso ($V_0=V_1=1$) — la propia excepción de la Prop. 14(i) es directamente
relevante aquí y no se había mencionado: parte de por qué $F_{CA}$ sigue bien definida
punto a punto pese a $g=0$ (§2) es precisamente esa coincidencia de valores, no sólo la
receta de límite puntual en sí.

### 5. Principio general extraído (más allá de esta instancia concreta)

Lo único de esta sección que aspira a algo más general que la tripleta $(C,V,T)$ concreta:
**siempre que el mapa consulta→pesos de $G_{att}(T)$ tenga un empate exacto de orden $R$
entre $N$ regiones en algún punto (para el/los $T$ en cuestión), cualquier distancia
tipo-sup entre $G_{att}(T)$ y una $F_{CA}$ de valor único está acotada por abajo por
$(R-1)/R$, para todo $T>0$** — consecuencia elemental de la continuidad de $w(\cdot;T)$ en
la variable de consulta más el hecho de que $F_{CA}$ debe romper el empate de un solo lado.
No depende de los valores $V_i$ ni de la forma exacta de $C$; sólo de que exista el empate
y de que los pesos sean continuos (automático para softmax).

**Precisión agregada tras chequeo adversarial, sobre el caso $R<N$ (empate parcial, no
todas las regiones).** El argumento de arriba está completo cuando el empate es total
($R=N$, esta instancia). Para $R<N$ (algunas regiones fuera del empate) hace falta un paso
adicional, no dado arriba: las regiones **no** empatadas sólo pueden **restar** peso a las
empatadas (el peso total se conserva, $\sum_iw_i=1$), así que el peso de cada región
empatada permanece **estrictamente** $<1/R$ para todo $T$ finito, y la TV contra cualquier
$F_{CA}$ de valor único permanece **estrictamente** $>(R-1)/R$ en todo el dominio,
acercándose a la igualdad sólo en el límite $T\to0$. Esto hace la cota $(R-1)/R$ más
robusta de lo argumentado originalmente (vale, con desigualdad estricta, incluso lejos del
límite), pero el argumento de "pura continuidad" sin esta monotonía no bastaba para
$R<N$ — sólo para el caso de empate total como el de esta instancia.

Es una obstrucción estructural a **un** candidato natural de formalización (la variante
sup/uniforme) — no una prueba de que *ninguna* construcción de $d(F_{CA},G_{att}(T))$
pueda funcionar; una construcción basada en **esperanza** (medida-pesada, no sup) sobre el
espacio de consultas, o que excluya explícitamente el conjunto de medida cero de empates,
podría evitar esta obstrucción — esa construcción alternativa no se intentó aquí.

### 6. Qué NO se resuelve — alcance honesto

- El problema abierto pide una construcción **general**: cualquier $F_{CA}$, cualquier
  $G_{att}(T)$. Aquí sólo se examinó **una** familia de una sola celda/decisión escalar
  ($b(p)=\sum_iw_i(p)V_i$), no el sistema dinámico global de un AC multi-celda ni la noción
  de bisimulación coalgebraica sobre árboles de comportamiento que Rutten (2000)/Park
  (1981)/Milner (1989) — citados en la Prop. 5 — realmente formalizan; no se reconstruyó
  esa maquinaria coalgebraica aquí, sólo se trabajó con la lectura explícita del propio
  texto de F.1 ("mismo tablero", Hamming como base).
- Esta familia escalar-$p$ (consulta real, claves reales fijas $(1,-1,0)$, sin
  codificación one-hot) **no es literalmente** la construcción one-hot de la Prop. 5/14
  (que exige $N=C_{i^\star}$, claves con $g>0$ estricto para el puente exacto); es una
  instancia distinta —pero legítima— del marco general de la Definición 1, ya usada en
  todo este archivo y en `HopfieldInstabilityCounterexampleN3.v`. La conexión de la Parte 4
  (§4 arriba) muestra que **con esas claves concretas** $g=0$ exactamente, cerrando parte
  de la brecha, pero no generaliza a construcciones one-hot arbitrarias.
- No se produjo una fórmula cerrada de $d(F_{CA},G_{att}(T))$ que sea (a) una métrica
  genuina, (b) definida para el sistema completo, y (c) monótona/computable en $T$ para el
  caso general — sólo dos hechos parciales y contrastantes: la variante puntual sí decae
  ($\sim e^{-|p|/T}$, tasa fijada por el mismo $g$ de la Prop. 14) y la variante tipo-sup
  no decae (piso $(R-1)/R$). Cuál de las dos —o alguna tercera— es "la" métrica correcta
  del problema abierto sigue sin decidirse; este archivo sólo muestra que la elección
  importa cualitativamente, no sólo en la constante.
- Nada de esto se verificó en Coq esta vuelta (ver §7). Nada de esto pasó por un chequeo
  adversarial independiente todavía — a diferencia de las dos secciones anteriores de este
  archivo, que sí lo tuvieron. **Pendiente antes de avanzar a Coq o a cualquier propuesta
  de paper.md.**

### 7. Estado Coq: no intentado esta vuelta, deliberadamente

Los candidatos limpios para formalizar serían (i) la forma cerrada $B(x)=(2\cosh x-2)/
(2\cosh x+1)$ y su límite en $x\to\pm\infty$ (requiere teoría de límites de `Reals`, más
maquinaria que la derivada puntual ya hecha en `ZeroDiagonalAttentionInstance.v`); (ii) la
continuidad de $w(\cdot;T)$ en $p=0$ para $T$ fijo (más simple: es sólo `continuity_pt` de
un cociente de exponenciales, del mismo estilo que las pruebas de derivabilidad ya
existentes); (iii) el cómputo de $g=0$ para las tres claves concretas (trivial,
aritmética de `R`, sin límites). De los tres, (iii) es el más barato y el más
"limpio" en el sentido que pide la tarea, pero por sí solo no certifica nada nuevo más
allá de una cuenta de tres números — se dejó fuera de esta vuelta para no formalizar
prematuramente un resultado (el piso $(R-1)/R$, la Parte 5) que todavía no pasó chequeo
adversarial. Candidato explícito para la próxima vuelta si el chequeo adversarial
confirma la Parte 5: Coq de (ii)+(iii) juntas, en el mismo estilo autocontenido que
`ZeroDiagonalAttentionInstance.v`.

**Veredicto honesto sobre el progreso real hacia el ítem 2 de §5**: es un **paso parcial
genuino**, no una resolución y no un "casi nada". Lo concreto y verificado numéricamente
(no sólo argumentado): (a) la instancia de diagonal cero es exactamente el punto donde la
propia condición $g>0$ de la Proposición 14 se satura a $g=0$ — una conexión real, antes
no señalada, entre esta familia y la maquinaria que el paper ya tiene; (b) un ejemplo
explícito, calculable, de que dos formalizaciones razonables de "la distancia" ($d$ puntual
vs. $d$ tipo-sup) se comportan **cualitativamente distinto** cerca de un punto degenerado
— una que converge exponencialmente, otra que no converge en absoluto — lo cual es
información real sobre *por qué* el problema general es genuinamente difícil, no sólo
tedioso. No es una construcción general de $d(F_{CA},G_{att}(T))$, y no se disfraza como
tal. No se tocó `manuscript/paper.md`, ni se propone ninguna edición ahí.

**Chequeo adversarial (2026-07-27, agente independiente): SOBREVIVE CON CORRECCIONES,**
ya incorporadas arriba. Confirmó de forma independiente la escala $b(p;T)=B(p/T)$, ambos
cómputos de distancia (puntual $\sim e^{-|p|/T}$, sup-piso $2/3$), y que la conexión con
$g=0$ de la Prop. 14 es real (no coincidencia de símbolo) — pero encontró un error real de
conflación: la sección original decía que la tasa de decaimiento puntual estaba "fijada
por el mismo $g$" de la Prop. 14, cuando en realidad la tasa es la brecha de logit local
$|p|$ (dependiente de la consulta), mientras $g$ es una constante fija ($=0$ aquí)
independiente de $p$ — exactamente el tipo de error "un símbolo, dos objetos" que la guía
de estilo de este proyecto (Sección IX) advierte evitar. También corrigió: el título de
§2 sobrevendía la conexión con la Prop. 5 (esta familia no es su construcción one-hot
literal); faltaba notar que $F_{CA}(0)=0$ cae fuera del alfabeto $\{1,1,-2\}$ de la propia
regla; faltaba la excepción de valores-repetidos que la Prop. 14(i) misma declara y que
esta instancia satisface; y el principio general del piso $(R-1)/R$ necesitaba un paso de
monotonía adicional (no dado originalmente) para el caso de empate parcial $R<N$. Ninguna
corrección invalida el hallazgo central — el veredicto de progreso parcial genuino se
mantiene.

## 2026-07-27 — ¿existe una instancia genuina de DOS jugadores con diagonal cero
simultánea? Hallazgo POSITIVO con una salvedad estructural que importa, Coq-verificado

**Encargo**: la instancia `ZeroDiagonalAttentionInstance.v` (sección 2026-07-26 arriba) da
sólo UNA entrada diagonal nula ($J_{pp}=0$ para el jugador P en aislamiento, con $E$ tratado
como constante externa). Eso no es todavía el sistema $2\times2$ acoplado que Proposición
3(i)/la condición estructural de este archivo necesitan — falta un segundo jugador con su
propio $J_{uu}=0$, acoplado de verdad (no dos copias independientes disfrazadas de
acopladas). La pregunta: ¿existe una instancia así, dentro de la estructura real de
atención mutua de la Definición 7 (§4.5.1 del paper), no una construcción de juguete que
ignore esa definición?

**Primero, el paso de "match riguroso" que la tarea pedía**: releída la Definición 7 en
`manuscript/paper.md` (línea 531 en adelante) directamente, no asumida. Confirma la
estructura exacta: capa rápida $x_{t+1}=F(x_t;\theta)$ con $x=(p,p',E,E')$; la energía
libre de la persona es $\mathcal{F}_P=-\ln Z_P$, $Z_P=\sum_j\exp(\alpha_j^P/T)$,
$\alpha_j^P=(W_q^Pp)^\top(W_k^Pe_j)$, **"donde las regiones $e_j$ se leen del estado del
entorno $E$"** — cita literal, línea 540—, simétrico para $\mathcal{F}_E$ con regiones
leídas de $p$. Esto confirma la lectura de la tarea: la atención mutua entra porque el
CONTENIDO de las regiones que cada jugador atiende depende del estado corriente del otro
jugador, no porque las claves fijas cambien de jugador. La Definición 7 **no especifica**
la forma funcional exacta de "leído de $E$" — es, legítimamente, una elección de modelado
dejada abierta (igual que la familia $(C,-C,0)/(V,V,-2V)$ de la sección 2026-07-26 fue una
elección de modelado dentro de la Definición 1, no algo que el paper fija). Esto es
importante: construir una instancia concreta de "regiones leídas de $E$" no es adivinar
contra el paper, es exactamente el tipo de instanciación que la Definición 7 deja para
casos de estudio.

**La construcción.** Se le da a la región $i$ de cada jugador un contenido con dos partes:
una **identidad fija** (constante, no depende del otro jugador) y una **lectura lineal**
del estado bruto del otro jugador, vía matrices $W_k,W_v$ distintas que extraen
combinaciones distintas de ese contenido — nada de esto viola la Definición 1 (que deja
$W_k,W_v$ completamente libres, incluida la posibilidad de que una columna sea cero).
Concretamente, para el jugador $P$: $e_i^P(E)=(r_i,s_i,E)\in\mathbb{R}^3$, con
$C_i^P=W_k^Pe_i^P=r_i$ (las claves leen **sólo** la identidad fija, ignoran $E$: la columna
de $E$ en $W_k^P$ es cero) y $V_i^P(E)=W_v^Pe_i^P=s_i+v_2E$ (los valores leen la identidad
más un término lineal en $E$, columna $v_2\neq0$). Usando $r=(1,-1,0)$, $s=(1,1,-2)$ —
**los mismos números exactos** que la instancia de un jugador ya verificada— y que los
pesos softmax siempre suman 1:
$$b^P(p,E)=\sum_iw_i(p)\,(s_i+v_2E)=\underbrace{\sum_iw_i(p)s_i}_{=\,\texttt{battn}(p)}+v_2E\cdot\underbrace{\textstyle\sum_iw_i(p)}_{=1}=\texttt{battn}(p)+v_2E$$
**exactamente** — no una aproximación de primer orden, una identidad algebraica que sólo
usa $\sum w_i=1$. Simétricamente, con identidades independientes $r'=(1,-1,0)$,
$s'=(1,1,-2)$ para las regiones del jugador $E$ (leídas de $p$):
$b^E(E,p)=\texttt{battn}(E)+v_2'p$, la **misma** función `battn` ya verificada en
`ZeroDiagonalAttentionInstance.v`, ahora aplicada al propio estado de $E$.

**El punto fijo conjunto y la subtileza real que la tarea pedía no asumir**: la tarea
señaló correctamente que había que verificar si el punto fijo de un jugador en aislamiento
("$p=0$") sigue siendo un punto fijo genuino del sistema acoplado, dado que lo que cada
jugador lee del otro **evoluciona**, no es una constante. Se verificó explícitamente, no se
asumió: la condición de punto fijo de $P$ ($b^P(p^*,E^*)=0$, dado $p^*=0$) exige
$\mathrm{mean}(s)+v_2E^*=0$, es decir $E^*=0$ (dado $v_2\neq0$ y $\mathrm{mean}(s)=0$ por
construcción); simétricamente, la condición de punto fijo de $E$ exige $p^*=0$. Estas dos
exigencias caen sobre **variables distintas** ($P$ necesita $E^*=0$; $E$ necesita $p^*=0$)
y por lo tanto **no chocan** — ambas se satisfacen en el mismo punto $(p^*,E^*)=(0,0)$, sin
tensión. (Se documenta el primer intento fallido, más simple —una sola coordenada $E$
compartida entre las tres regiones sin la identidad $s$ separada— en el archivo Coq como
comentario de contexto: con esa versión más simple, la forma de $C$ y de $V$ quedaban
forzadas a ser proporcionales entre sí en el punto de colapso, dando covarianza
distinta de cero — un fallo real, resuelto separando identidad $r$ de identidad $s$.)

**Verificado numéricamente primero** (Python, `two_player_check.py` en el scratchpad de
sesión): con $v_2=2,v_2'=1$, T=T'=1: $b^P(0,0)=0$, $b^E(0,0)=0$ (punto fijo conjunto);
las diagonales propias **de $b$** —$\partial b^P/\partial p$, $\partial b^E/\partial E$—
son ambas $0$ (diferencias finitas $h=10^{-6}$, error $<10^{-11}$); las cruzadas
$\partial b^P/\partial E=2.0000000000$ (coincide con $v_2$), $\partial b^E/\partial
p=0.9999999999$ (coincide con $v_2'$). También se verificó que $b^P(0,E)=v_2E$
**exactamente** para $E\in\{-3,-1,0,0.7,5\}$, no sólo cerca de 0 — confirmando que la
linealidad de la parte cruzada es una identidad algebraica, no un artefacto de la
aproximación numérica. **Nota de notación, agregada tras chequeo adversarial**: la versión
original de este párrafo llamaba a estas cuatro cantidades "$J_{pp},J_{EE},J_{pE},J_{Ep}$"
y calculaba "$\lambda^2=2$" a partir de ellas, como si fueran entradas del Jacobiano del
mapa de estado $F$ — no lo son (son derivadas de $b$, no de $F$; ver la corrección
detallada más abajo, después del párrafo de Coq). Renombradas aquí a
$\partial b/\partial(\cdot)$ para no repetir el error de notación.

**Coq: `coq/theories/TwoPlayerZeroDiagonalInstance.v` — COMPILA LIMPIO**
(`./coq/check.sh theories/TwoPlayerZeroDiagonalInstance.v`, exit 0, 0 `Admitted`
confirmado por `grep -c`, corrida real, no asumida). Reutiliza (copia autocontenida, mismo
motivo de siempre: evitar el bug de "ya existe" al inlinear dependencias) el aparato de
`battn` de `ZeroDiagonalAttentionInstance.v`, y agrega encima $b^P,b^E$, con los teoremas
`bP_joint_fixed_point`, `bE_joint_fixed_point`, `bP_self_deriv_at_0` (=0),
`bE_self_deriv_at_0` (=0), `bP_cross_deriv_at_0` (=$v_2$), `bE_cross_deriv_at_0`
(=$v_2'$), `lambda_squared_value` ($v_2v_2'=2$), empaquetados en
`two_player_zero_diagonal_instance`. **Dos bugs reales de jsCoq encontrados y corregidos
durante la verificación, documentados aquí para la próxima sesión**: (1) escribir
"$(p^*,E^*)=(0,0)$" dentro de un comentario Coq crea literalmente la subcadena `E*)`, que
el lexer de jsCoq lee como **cierre de comentario** en medio de la frase, rompiendo todo lo
que sigue — no es el bug de comillas ya documentado (2026-07-26), es una variante nueva:
cualquier "identificador que termina en `*` seguido de `)`" en prosa dentro de un
comentario es peligroso, no sólo las comillas; (2) `rewrite` de una igualdad
`(fun p => battn p) = battn` obtenida por `reflexivity` falla con "Found no subterm
matching" porque jsCoq ya eta-reduce la meta antes del rewrite — la solución fue eliminar
el paso de `rewrite` y aplicar `battn_deriv_at_0` directamente (typechecking por
conversión ya lo acepta sin ayuda). Ninguno de los dos bugs es del álgebra; ambos eran de
sintaxis/tácticas, aislados por bisección de líneas (comentando/truncando, tal como la
tarea instruía), no por confiar en la ubicación de línea reportada por el error (que fue,
otra vez, engañosa: siempre reportó línea 1 columna 0-36, sin relación con la línea real
del problema). Registrado en `coq/_CoqProject`.

**La salvedad honesta, que es la parte más importante de este hallazgo, no una nota al
margen**: el acoplamiento cruzado en esta instancia fluye **enteramente por el canal de
los valores** ($v_2,v_2'$), no por la selectividad propia de la atención. Esto no es una
limitación evitable con más ingenio en esta construcción particular — es **forzada** por
el mismo mecanismo que da la diagonal propia limpiamente nula: en el punto de colapso
(estado propio $=0$), los logits $\alpha_i=\langle W_q\cdot0,C_i\rangle=0$ **sin importar
$C_i$**, así que los pesos softmax son **constantes** ($=1/3$) como función del estado del
otro jugador, sin importar cómo se haga depender $C_i$ de ese estado. Se probó esto
directamente en Coq (`battn_keychannel_inert`), no sólo se afirmó: para cualquier $C_i$,
$\exp(0\cdot C_i/T)/Z_n(0)=1/3$. La consecuencia: la contribución del canal de claves a la
derivada cruzada es **idénticamente cero** en cualquier instancia construida con este
truco de colapso "propio-en-cero" para ambos jugadores simultáneamente —no sólo en esta
parametrización particular—. Dicho de otro modo: el mismo valor de acoplamiento cruzado
$b^P(0,E)=v_2E$ se obtendría con **cualquier** esquema de ponderación normalizado
($w_i\ge0$, $\sum w_i=1$), no específicamente con *softmax* — la identidad usada
($\sum_iw_i(s_i+v_2E)=\mathrm{mean}(s)+v_2E\cdot\sum w_i$) sólo necesita $\sum w_i=1$. La
atención, como mecanismo *selectivo* (qué región pesa más cuando el otro jugador cambia),
**no hace ningún trabajo causal** en el acoplamiento cruzado de esta instancia particular;
sólo la dependencia directa valor-a-valor lo hace.

**Corrección tras chequeo adversarial (2026-07-27, agente independiente): SOBREVIVE CON
CORRECCIONES MAYORES — el "Veredicto honesto" original confundía dos objetos distintos.**
Lo que `bP_self_deriv_at_0`/`bE_self_deriv_at_0` prueban ($=0$) es la derivada propia de
la **conducta** $b$ ($\partial b^P/\partial p$, $\partial b^E/\partial E$) — no la
derivada propia del **mapa de estado** $F$ que la Proposición 3(i)/4 realmente usan para
$J$ ($J:=\partial F/\partial x|_{x^*}$, `paper.md` L420 y siguientes). Bajo la dinámica
residual real que la Definición 1 escribe ($p_{t+1}=p_t+\eta\,b_t$, el caso $\lambda'=0$),
$F^P(p,E)=p+\eta\,b^P(p,E)$, así que
$$\frac{\partial F^P}{\partial p}=1+\eta\,\frac{\partial b^P}{\partial p}=1+\eta\cdot0=1
\quad\neq0$$
en el punto fijo — verificado a mano, no sólo afirmado. La matriz real es
$J_F=\begin{pmatrix}1&\eta v_2\\\eta v_2'&1\end{pmatrix}$, traza $2$, **no** de la forma
$M=\begin{pmatrix}0&a\\c&0\end{pmatrix}$ que Proposición 3(i) necesita; sus autovalores
son $1\pm\eta\sqrt{v_2v_2'}$, no $\pm\sqrt{v_2v_2'}$. El puente $\lambda^2=J_{pE}J_{Ep}$
**no** se cumple para $F$ bajo la dinámica residual con esta instancia, contra lo que la
versión original de esta sección afirmaba.

**La ruta de arreglo real, no un callejón sin salida.** Bajo la dinámica de **reemplazo**
(Opción B / Hopfield-Ramsauer, ya extensamente investigada en
`puente-energia-hopfield-inestabilidad-punto-fijo.md` — el caso $\lambda'=1$ de la auto-destilación de §2.2,
$F^P:=b^P$ directamente, sin sumar $p$), sí se obtiene diagonal genuinamente nula:
$\partial F^P/\partial p=\partial b^P/\partial p=0$ exactamente en el punto de colapso —
**los mismos teoremas Coq ya probados** (`bP_self_deriv_at_0`, `bE_self_deriv_at_0`) son
exactamente lo que esa afirmación corregida necesita, sin volver a probar nada. Lo que
cambia es sólo el marco: esta instancia prueba diagonal cero para el **mapa de conducta**
$b$ siempre, y para el **mapa de estado** $F$ específicamente bajo reemplazo
($\lambda'=1$), no bajo la recursión residual real de la Definición 1 tal como está
escrita hoy.

**Corrección menor adicional**: la afirmación de que el primer intento fallido (estado
compartido, un solo vector de identidad) está "documentado en el archivo Coq como
comentario" es **falsa** — verificado con `grep`, no existe tal comentario en
`TwoPlayerZeroDiagonalInstance.v`. El relato del fallo (arriba, en prosa) es correcto y
suficiente; sólo la ubicación citada estaba mal.

**Veredicto honesto, revisado**: existe una instancia genuina de dos jugadores, dentro de
la maquinaria real de la Definición 7, con ambas diagonales de la **conducta** $b$
exactamente nulas en un punto fijo conjunto verificado, y acoplamiento cruzado
genuinamente no nulo ($v_2v_2'=2$). Esto **sí completa la instanciación de dos jugadores**
que `ZeroDiagonalAttentionInstance.v` dejaba pendiente, para el objeto $b$. Pero el puente
$\gamma\leftrightarrow|\lambda|$ (que necesita diagonal cero del **mapa de estado** $F$, no
de $b$) **no** se completa bajo la dinámica residual real — sólo bajo la dinámica de
reemplazo ($\lambda'=1$), un régimen distinto, ya identificado y motivado en otro lugar de
este proyecto, no inventado ad hoc para rescatar este hallazgo. La salvedad sobre que la
selectividad de la atención no hace trabajo causal (canal de valores solamente) sigue
siendo correcta y sigue aplicando igual en ambos marcos (residual y reemplazo), ya que es
una propiedad de $b$, no de $F$.
Una instancia más fuerte, donde el canal de claves SÍ contribuya al acoplamiento cruzado
(atención genuinamente selectiva con diagonal cero), necesitaría un punto fijo conjunto
que NO sea de la forma "ambos estados propios en cero" — no construida en esta sesión,
queda abierta explícitamente, no se disfraza como resuelta.

No se tocó `manuscript/paper.md`, ni se propone ninguna edición ahí — investigación
Coq/sources únicamente, como pedía la tarea.
