src: demostración (respuesta a revisor externo, fase rigurosa)
title: Género dinámico vs. estático — por qué L(v) y ρ(J) no son funcionales de conjuntos de oportunidad
o/: Claude Code, 2026-07-13

# Demostración: la libertad-de-meta/continuación no es expresable en el formalismo Pattanaik–Xu/Carter/Sen

Continúa `medicion-formal-libertad.md` (síntesis) con el argumento que ahí quedó
prometido: hacer **riguroso**, no solo asertivo, el reclamo de que la Definición 4 y
la Proposición 4 del paper son de un **género matemático distinto** al de la
literatura de medición formal de la libertad — no una versión mejor ni peor de lo
mismo. Citas verificadas en `bibliografia.md §22`.

Convención de notación: los símbolos del paper se usan tal cual —
$\mathcal{L}(v)=r'(v)=1-\gamma(v)$ con $\gamma(v):=u'(v)$ (Definición 4, §3),
$J:=\partial F/\partial p|_{p^\star}$ y $\rho(J)$ (Proposición 4, §4.3),
$N=W_q p$, $C_i=W_k e_i$, $V_i=W_v e_i$ (Definición 1). Para la literatura de
elección social uso $A$ (conjunto universal de alternativas), $X\subseteq A$
(conjunto de oportunidad), $\succsim$ (preorden de ranking), siguiendo la notación
estándar de Pattanaik–Xu.

## 1. El formalismo Pattanaik–Xu, enunciado con precisión

Sea $A$ un conjunto finito de alternativas ($|A|\ge 3$) y sea
$\mathcal{X} := 2^A\setminus\{\emptyset\}$ la familia de conjuntos de oportunidad no
vacíos. Pattanaik & Xu (1990) estudian preórdenes totales $\succsim$ sobre
$\mathcal{X}$ ("$X$ ofrece al menos tanta libertad de elección como $Y$") que
satisfagan tres axiomas:

- **(INS) Indiferencia entre situaciones sin elección:** para todo $x,y\in A$,
  $\{x\}\sim\{y\}$. Un conjunto unitario no ofrece elección, sea cual sea su
  contenido.
- **(SM) Monotonía estricta:** para $x\neq y$, $\{x,y\}\succ\{x\}$. Añadir una
  alternativa genuina a un singleton aumenta estrictamente la libertad.
- **(IND) Independencia:** para $X,Y\in\mathcal{X}$ y $x\notin X\cup Y$,
  $X\succsim Y \iff X\cup\{x\}\succsim Y\cup\{x\}$.

**Teorema (Pattanaik–Xu 1990).** El único preorden total sobre $\mathcal{X}$ que
satisface INS, SM e IND es la **regla de cardinalidad**:
$X\succsim Y \iff |X|\ge|Y|$.

Dos rasgos estructurales que importan abajo: (a) el objeto medido es un
**subconjunto finito de un conjunto estático** $A$; (b) la salida es un **orden**,
no un número — y aunque se numerice ($X\mapsto|X|$), el dominio del funcional es
$\mathcal{X}$, la familia de subconjuntos.

## 2. Carter: de orden a medida, mismo dominio

Carter (1999) argumenta que la libertad tiene valor **no-específico** (poder hacer
cosas en general, independientemente de cuáles) además del valor **específico** de
cada opción, y que ese valor no-específico exige una **medida** — juicios de grado y
de proporción, no solo un ranking. Su propuesta (informal en lo matemático, cap.
7–9): la libertad global de un agente es, en primera aproximación, la extensión del
conjunto de **acciones disponibles** (combinaciones de actos físicamente
compatibles), medida contra el conjunto de acciones disponibles-más-impedidas.
Esquemáticamente, un funcional
$$F:\ \mathcal{X}\ \longrightarrow\ \mathbb{R}_{\ge 0},$$
más fino que $|\cdot|$ (pondera acciones por su extensión físico-temporal), pero con
el **mismo dominio**: una familia de conjuntos de acciones disponibles *en un
momento dado*. Carter refina el codominio (de orden a medida) y la individuación de
las alternativas; no cambia el tipo del objeto medido. No hay en su marco índice
temporal sobre el que la medida sea una derivada, ni ecuación de movimiento del
conjunto $X$.

(Honestidad: Carter no da una definición matemática cerrada de $F$; lo anterior es
la reconstrucción estándar de su propuesta, y la afirmación precisa que uso es solo
esta: *el argumento de $F$, como quiera que se formalice, es un conjunto de acciones
disponibles en un instante*. Eso sí es textualmente defendible.)

## 3. Sen: el conjunto de capacidad, enunciado con precisión

Sen (1985, 1992): sea $b\in\mathbb{R}^m$ (o un espacio abstracto $B$) un vector de
**funcionamientos** (estados y actividades logrables: estar nutrido, moverse,
participar). Dado el conjunto de canastas alcanzables por la persona y sus mapas de
utilización, la **capacidad** es
$$Q(p) := \{\, b \in B : b \text{ es alcanzable por la persona } p \text{ con sus recursos y características}\,\}
\subseteq B,$$
la imagen del conjunto factible bajo el mapa de conversión de recursos a
funcionamientos. La libertad de la persona se evalúa por $Q(p)$ — un
**subconjunto de un espacio de funcionamientos, tomado en un momento fijo**. Es más
rico que $\mathcal{X}$ finito (B puede ser continuo, y la evaluación puede ser
parcial, no total), pero el tipo del objeto es el mismo: la libertad es una
propiedad (orden o valor) **de un conjunto de opciones dado ahora**. Sugden (1993)
critica que falte el procedimiento operacional para ponderar $Q(p)$; esa crítica es
interna al género — discute *cómo* evaluar el conjunto, no *si* el objeto correcto
es un conjunto.

**Forma común de los tres marcos.** En los tres casos la medida/orden de libertad es
un funcional
$$\Phi:\ \mathsf{Sets}(A\ \text{o}\ B)\ \longrightarrow\ (\text{orden o }\mathbb{R}),$$
cuyo argumento es un conjunto de opciones $X$ (u $Q$) sin estructura temporal:
$\Phi$ no recibe ninguna otra información sobre el mundo que el conjunto mismo.
Llamo a esta clase **medidas estático-conjuntistas**. Esta es la premisa que un
defensor de esos marcos debería aceptar: es la definición de sus propios objetos.

## 4. Proposición: $\mathcal{L}(v)$ y $\rho(J)$ no son medidas estático-conjuntistas

**Proposición A (libertad-de-meta).** No existe funcional
$\Phi:\mathsf{Sets}\to\mathbb{R}$ tal que, para toda persecución que satisfaga la
Definición 3, $\mathcal{L}(v)=\Phi(X_v)$ donde $X_v$ es el conjunto de opciones
(esfuerzos disponibles, resultados alcanzables, o cualquier conjunto construible
sin usar la derivada de $u$) en el punto de operación $v$.

*Demostración (por separación de instancias).* Basta exhibir dos persecuciones
donde **todo objeto conjuntista disponible es idéntico** — mismo conjunto de
esfuerzos disponibles, mismo punto de operación, misma tasa de cierre observada, e
incluso el mismo **conjunto de tasas de cierre alcanzables** (la imagen completa de
$r$, lo más parecido a un "conjunto de oportunidad" que este marco puede ofrecer) —
pero con distinta $\mathcal{L}$. Sea el dominio de esfuerzos $[0,1]$ y el punto de
operación $v_0=\tfrac12$.

- Instancia 1: $r_1(v) := \tfrac12 v$. Entonces $r_1(v_0)=\tfrac14$, la imagen es
  $r_1([0,1])=[0,\tfrac12]$, y $\mathcal{L}_1(v_0)=r_1'(v_0)=\tfrac12$ (libre,
  $\gamma_1=\tfrac12$).
- Instancia 2: cualquier $r_2\in C^1([0,1])$ con $r_2(v_0)=\tfrac14$,
  $r_2'(v_0)=-1$, e imagen $r_2([0,1])=[0,\tfrac12]$. Existe: se exhibe
  explícitamente. Sea la spline cúbica de Hermite por tramos (nudos en
  $0,\tfrac14,\tfrac12,\tfrac34,1$; cada tramo fija valor y derivada en sus dos
  extremos, lo que garantiza $C^1$ automáticamente en los nudos internos):
  $$r_2(v)=\begin{cases}
  -64v^3+24v^2 & v\in[0,\tfrac14]\\[2pt]
  16v^3-20v^2+7v-\tfrac14 & v\in[\tfrac14,\tfrac12]\\[2pt]
  16v^3-28v^2+15v-\tfrac94 & v\in[\tfrac12,\tfrac34]\\[2pt]
  -32v^3+84v^2-72v+\tfrac{81}{4} & v\in[\tfrac34,1]
  \end{cases}$$
  *Verificación.* (i) *Continuidad de valor y derivada en los nudos:* evaluando
  cada par de tramos en el nudo común se obtiene, en $v=\tfrac14$: valor $\tfrac12$
  por ambos lados, derivada $0$ por ambos lados; en $v=\tfrac12$: valor $\tfrac14$
  por ambos lados, derivada $-1$ por ambos lados (en particular $r_2(v_0)=\tfrac14$
  y $r_2'(v_0)=-1$, como se pide); en $v=\tfrac34$: valor $0$ por ambos lados,
  derivada $0$ por ambos lados. Por construcción de Hermite (cada tramo interpola
  exactamente valor+derivada en sus dos extremos) esto basta para $r_2\in
  C^1([0,1])$ — no hace falta verificar más nudos. (ii) *Imagen exacta, sin
  desbordar:* en cada tramo, escribiendo $t=(v-a)/(b-a)\in[0,1]$ la variable local,
  la derivada del tramo tiene signo constante en $(0,1)$:
  tramo 1, $dr_2/dt=3t(1-t)\ge 0$ (creciente monótono, de $0$ a $\tfrac12$: barre
  toda la imagen $[0,\tfrac12]$ ya en este tramo; nota: una versión anterior de este
  archivo tenía aquí $6t(1-t)$ por error aritmético de factor 2 — corregido
  2026-07-14 tras referí adversarial; el signo, y por tanto la monotonía y el
  resultado, no cambian);
  tramo 2, $dr_2/dt=t(0.75t-1)\le 0$ en $[0,1]$ (decreciente monótono, de $\tfrac12$
  a $\tfrac14$: imagen $[\tfrac14,\tfrac12]$);
  tramo 3, $dr_2/dt=0.25(3t+1)(t-1)\le 0$ en $[0,1]$ (decreciente monótono, de
  $\tfrac14$ a $0$: imagen $[0,\tfrac14]$);
  tramo 4, mismo perfil creciente que el tramo 1 escalado a la mitad (de $0$ a
  $\tfrac14$: imagen $[0,\tfrac14]$).
  Cada tramo es monótono, así que su imagen es exactamente el intervalo entre sus
  valores extremos — ninguno excede $[0,\tfrac12]$, y el tramo 1 ya alcanza ambos
  extremos $0$ y $\tfrac12$. La unión de las cuatro imágenes es $[0,\tfrac12]\cup
  [\tfrac14,\tfrac12]\cup[0,\tfrac14]\cup[0,\tfrac14]=[0,\tfrac12]$, exactamente lo
  pedido (no un superconjunto). Perfil resultante: sube de $0$ a $\tfrac12$, baja de
  $\tfrac12$ a $0$, vuelve a subir hasta $\tfrac14$ — una curva en forma de N
  invertida. Entonces $\mathcal{L}_2(v_0)=r_2'(v_0)=-1$ (cautivo, $\gamma_2=2$).

Las dos instancias comparten: el conjunto de esfuerzos $[0,1]$, la brecha $s$, la
tasa de cierre observada $r(v_0)=\tfrac14$, y el conjunto de tasas de cierre
alcanzables $[0,\tfrac12]$. Todo funcional $\Phi$ cuyo argumento sea alguno de esos
conjuntos (o cualquier combinación de ellos) toma el mismo valor en ambas;
$\mathcal{L}$ las separa ($\tfrac12$ vs. $-1$, signo incluido). La razón: la imagen
de $r$ no determina la **parametrización** de $r$, y $\mathcal{L}$ es una derivada
de la parametrización en un punto. ∎

Obsérvese que esto es exactamente la **Observación 2 del paper** (no
identificabilidad a esfuerzo constante) releída como imposibilidad de representación:
lo que no se puede *observar* sin variar $v$ tampoco se puede *definir* como función
de lo observado a $v$ fijo. La información que $\mathcal{L}$ usa —el **germen de
primer orden** de $u$ en $v_0$, la clase de equivalencia de curvas con el mismo valor
y la misma derivada— no es reconstruible desde ningún conjunto de opciones: dos
campos con idénticas opciones difieren en su germen.

**Proposición B (libertad-de-continuación).** Lo mismo, con más fuerza, para
$\rho(J)$: sean $F_1(p) := p^\star + \tfrac12(p-p^\star)$ y
$F_2(p) := p^\star + 2(p-p^\star)$. Ambas fijan $p^\star$, viven en el mismo espacio
de estados, y en el instante presente la persona está en el mismo punto $p^\star$
con el mismo conjunto de funcionamientos actuales. Pero $\rho(J_1)=\tfrac12$
(disolución) y $\rho(J_2)=2$ (explosión): destinos opuestos bajo cualquier
perturbación genérica (Proposición 4 (i)–(ii)). $\rho(J)$ es una función de la
**linealización del mapa $F$ en $p^\star$** — un objeto del espacio de operadores
sobre el tangente, no del espacio de opciones. ∎ (El contraejemplo es trivial una
vez enunciado; lo no trivial es la observación de tipo: en Pattanaik–Xu/Carter/Sen
no existe siquiera un mapa $F$ del cual tomar Jacobiano — el marco no contiene el
objeto sobre el que $\rho$ se define.)

**Matiz que evita una trampa (elección del "conjunto").** Un defensor podría
replicar: "elige como conjunto de oportunidad el conjunto de *trayectorias* futuras
alcanzables, no el de opciones instantáneas — entonces $\mathcal{L}$ y $\rho$ sí son
funcionales de un conjunto". Cierto en sentido lato — casi cualquier cantidad es
funcional de un objeto suficientemente enriquecido. Pero ese movimiento **abandona el
formalismo, no lo defiende**: (i) el conjunto de trayectorias no es un subconjunto
finito de un $A$ fijo — es un subconjunto de un espacio de funciones
$[0,\infty)\to\mathbb{R}^d$, que exige topología para hablar de cercanía de
trayectorias y de perturbación; (ii) los axiomas de Pattanaik–Xu dejan de tener
sentido ahí: IND (añadir "una alternativa" $x\notin X\cup Y$) presupone alternativas
discretas individuables; SM presupone que añadir una trayectoria más aumenta la
libertad, que es falso en este marco (un campo cautivo puede ofrecer *más*
trayectorias distintas que uno libre — la cardinalidad de trayectorias no covaría con
$1-\gamma$, como muestra la Proposición A: mismas opciones, distinta $\mathcal{L}$);
(iii) el teorema de cardinalidad es directamente inaplicable a conjuntos infinitos.
Es decir: para *expresar* $\mathcal{L}(v)$ o $\rho(J)$ como propiedad de un
"conjunto", hay que añadir al marco exactamente lo que lo convierte en un sistema
dinámico — índice temporal, ecuación de movimiento, estructura diferenciable en el
punto de operación — y en ese momento los axiomas sobre conjuntos finitos de
alternativas ya no restringen nada. Eso es lo que significa "género distinto".

## 5. Qué queda demostrado y qué no

**Demostrado (nivel: contraejemplo elemental, robusto):**
- Ninguna medida estático-conjuntista (§3, forma común $\Phi$) puede coincidir con
  $\mathcal{L}(v)$ ni con $\rho(J)$ en todas las instancias: Proposiciones A y B.
  El mecanismo es el mismo en ambas — la cantidad del paper vive en el **jet de
  primer orden** de un mapa (curva de reacción, mapa acoplado) en un punto, y el jet
  no es función de la imagen estática del mapa en ese punto.
- Para siquiera *enunciar* $\mathcal{L}$ o $\rho(J)$ dentro de un marco tipo
  Pattanaik–Xu habría que añadir: un índice temporal, un mapa de evolución $C^1$, y
  un punto de operación/punto fijo con su estructura local — tras lo cual INS/SM/IND
  no se aplican (§4, matiz).

**No demostrado / no reclamado:**
- **No** se reclama que $\mathcal{L}$ o $\rho(J)$ sean *mejores* medidas de libertad
  que las estático-conjuntistas. Miden otra cosa: "cuánto puede desviarse la
  trayectoria ahora mismo, y esa desviación ¿se disipa o se amplifica?" vs. "¿cuántas
  opciones tengo?". Un preso con $\gamma<1$ frente a una meta trivial tendría alta
  libertad-de-meta y un conjunto de oportunidad miserable; las dos medidas divergen
  legítimamente porque responden preguntas distintas.
- **No** se resuelve la crítica de Sugden (1993) a Sen: la operacionalidad de pesar
  capacidades entre personas queda intacta e intocada. Lo más que puede decirse es
  que la Proposición 2 del paper (test de dos niveles) da un procedimiento de
  estimación para *su propia* cantidad, no para la de Sen.
- **No** se ha probado ningún teorema de imposibilidad axiomática fuerte (del tipo
  "todo $\succsim$ que satisfaga axiomas dinámicos X,Y,Z es inconsistente con
  INS/SM/IND"). Las Proposiciones A–B son separaciones por contraejemplo — muestran
  no-expresabilidad, no inconsistencia. Un teorema de traducción/imposibilidad más
  fino sería el paso siguiente si se quisiera publicar esta comparación como
  resultado y no como posicionamiento.
- La reconstrucción de Carter (§2) es esquemática por necesidad: Carter no formaliza
  su medida hasta el nivel de un funcional cerrado. La Proposición A no depende de
  ese detalle (solo usa que el argumento es un conjunto instantáneo), pero cualquier
  cita textual de Carter en el paper debe reflejar esa cautela.

**Estado: demostración por contraejemplo sólida en A y B (elemental, verificable a
mano); Proposición A **⊢** — Instancia 2 ya no se afirma sin exhibir: la spline de
Hermite por tramos de §4 da la fórmula cerrada y su verificación explícita (valor,
derivada y monotonía por tramos, imagen exacta $[0,\tfrac12]$ sin desbordar). El
"matiz" de §4 es argumentado pero no es un teorema — un defensor podría proponer un
enriquecimiento del marco que yo no anticipé, y la respuesta honesta es que todo
enriquecimiento suficiente reconstruye un sistema dinámico. §2 (Carter) es
reconstrucción, no cita formal. No incorporado a `manuscript/paper.md`; home
candidato: §6.2 o sub-apartado tras Definición 4, decisión pendiente del usuario
(ver `medicion-formal-libertad.md`).**
