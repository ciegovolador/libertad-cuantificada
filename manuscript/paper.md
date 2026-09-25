---
title: "Libertad cuantificada en dinámicas acopladas de dos jugadores"
subtitle: "Un marco con resultados locales y condicionales, y su instancia exacta en reglas de autómatas celulares"
author: "Proyecto libertad"
date: "2 de septiembre de 2026"
lang: es
---

## Resumen

Este trabajo define, formaliza y **cuantifica** una noción de libertad para un jugador
$P$ acoplado a su entorno $E$ —que puede ser inerte o, él mismo, otro jugador que responde
y reescribe sus propias reglas—. La libertad no es "ausencia de barreras": es una cantidad
con dos componentes, cada una con su propio umbral. La **libertad-de-meta** —¿puedo cambiar
el mundo a mi favor?— es el margen $\mathcal{L}=1-\gamma$, donde $\gamma$ mide cuánto
empuja de vuelta el entorno. La **libertad-de-continuación** —¿puedo seguir siendo yo
mientras lo intento?— mide si mi estado se preserva, se disuelve o explota bajo la
interacción.

El marco tiene un caso trabajado sobre reglas reales, no un juguete: un autómata celular
clásico —Conway, *Game of Life*— es exactamente la computación de atención a temperatura
cero con claves one-hot (Proposición 1). Aparte, la lectura de la vida como secuencia de
eventos de nacimiento a muerte no es vacía: *life2vec* (Savcisens et al., 2024) entrena un
modelo real sobre datos reales con esa misma estructura, aunque este trabajo no aporta
resultados sobre él.

**Qué es nuevo.** La definición operativa que conecta las piezas de punta a
punta, con el estatus epistémico de cada pieza —demostrado, condicional, conjetura o
vacío— declarado donde se usa, y con el problema abierto que motivó todo el marco, la estabilidad rápida
para el campo libre, nombrado como tal y no disimulado.

---

## 1. Introducción

¿Puede definirse la libertad con precisión, y no sólo invocarse? La lectura habitual es
estática: soy libre si nada me lo impide. Esa lectura falla en los dos sentidos. Hay campos
sin ningún muro visible donde todo esfuerzo se cancela. Hay campos que se sienten cerrados
y ceden.

La tesis es que la libertad se deja definir para sistemas acoplados, y que lo que la decide
no es la distancia ni la presencia de barreras sino **cómo responde el entorno cuando uno
empuja**. De ahí salen dos cantidades distintas, cada una con su umbral en un "uno":

- la **libertad-de-meta** $\mathcal{L} = 1 - \gamma$, donde $\gamma = u'(v)$ es la pendiente
  de la reacción del entorno al esfuerzo propio: ¿puedo cambiar el mundo?
- la **libertad-de-continuación**, el filo espectral $|\lambda| = 1$ (en general
  $\rho(J)=1$ (el mayor autovalor en magnitud), y $\Lambda = 0$ (exponente de Lyapunov) en el régimen no lineal): ¿puedo seguir siendo yo mientras
  lo intento?

En este marco la persona es un **vector** $p$ y el entorno una **matriz** $E$; una red *es*
una matriz. Esa es la distinción **individuo ↔ estructura**: $p$ es el objeto de la
**psicología computacional** y $E$ el de la **sociología computacional** y la ciencia de
redes —acumulación de grado por posición, no por mérito (Barabási y Albert, 1999; Borondo,
Borondo, Rodríguez-Sickert y Hidalgo, 2014)—. El formalismo $(V\cdot N)/C$ las une: un
individuo-vector que atiende a una estructura-matriz, con libertad **medible**. Es la vieja
tensión agencia ↔ estructura, hecha medible.

**Un segundo hilo: reglas explicables.** El *softmax* a temperatura cero colapsa a una
elección todo-o-nada; un **autómata celular clásico** —Conway, Regla 30, Regla 90
(Apéndice I glosa la numeración de Wolfram)— es exactamente ese límite (§2.3). Eso abre
una pregunta distinta de las dos libertades de arriba, pero que este marco también
responde con precisión: dada una regla de autómata celular, ¿qué propiedades de esa
regla garantizan que el redondeo por temperatura la recupera exactamente, y para qué
reglas falla, y por qué? Qué reglas sobreviven con demostración, cuáles fallan y por
qué, y qué se refutó, vive en los Apéndices E, F y L.3–L.4. La cadena de
prueba en sí —Proposición 1, Proposición 16 (L.3), Proposición 21 y Corolario 6
(L.4)— no depende de K ni de L.1/L.2 más allá de la Definición 10; la clasificación de
Apéndice E, al ser una taxonomía, sí cita ejemplos de todo el paper, K incluido.

**Cuando las reglas también cambian.** En todo lo anterior la regla de cada jugador está
fija y lo que evoluciona es el estado. Si además cada jugador reescribe su propia regla
mientras el otro reescribe la suya, aparece una escala más lenta —el **juego lento de
reglas**— con su propio criterio exacto de estabilidad (Teorema 1). Es el aparato más
largo del paper y vive íntegro en el Apéndice K; es maquinaria que hace medibles las dos
libertades también en ese régimen, no una tercera libertad.

### 1.1 Qué se demuestra, y qué queda abierto

El marco se construye en cuatro capas.

**Primero**, una formalización mínima de la teoría de campo de Lewin, $B = f(P,E)$,
**identifica** la conducta con la atención de producto escalar escalado,
$\operatorname{softmax}(QK^{\top}/T)\,V$. La identificación es una decisión de modelado,
no una consecuencia: $B=f(P,E)$ es un esquema que **toda** función de $P$ y $E$ satisface,
y nada en Lewin fuerza el *softmax* sobre un máximo, una media o una lectura lineal.
Presentamos esa identidad como lo que es —un desempaque de definiciones (Observación
1)—, cuyo contenido está en el modelado, no en el álgebra.

**Segundo**, cuando el entorno responde al esfuerzo con una curva de reacción $u(v)$,
definimos la **libertad-de-meta** como el margen $\mathcal{L} = 1-\gamma$ con
$\gamma = u'(v)$; esa cantidad no es identificable a esfuerzo constante (Observación 2)
y sí lo es perturbando (Proposición 2, un estimador de dos niveles con teorema del valor
medio).

**Tercero**, la **libertad-de-continuación** —seguir siendo uno mismo— se formaliza en
el nivel de operador lineal: el caso bilateral afín se resuelve por completo, incluidos los
acoplamientos negativos (Proposición 3 y Corolario 1), y el criterio general linealizado es
$\rho(J)=1$, con sus límites declarados: en el filo la linealización es inconclusa
(Proposición 4).

**Cuarto**, una **clasificación teoría-independiente** de los sistemas guiados
por reglas —estructura de la regla por destino cualitativo— registra el estatus epistémico
de cada celda: demostrado, conjetura, heurística o vacío (el desarrollo técnico vive en
los Apéndices E y F, que abren declarando su alcance; la convención de reparto, en §6.3).

La generalización de la Proposición 1 a claves no ortonormales, bajo autodominancia de
Gram, es la Proposición 16, y no está mecanizada. Sobre *life2vec*, §4.4 precisa qué
entrena y qué no: un *encoder* no autoregresivo, con la mortalidad como tarea posterior
y no como objetivo generativo.

**El estatus de la estabilidad rápida, en corto.** El Teorema 1 es un teorema **bajo la estabilidad rápida local** —una rama
$C^1$ de equilibrios rápidos alrededor del estacionario— sobre la EDO (**ecuación diferencial
ordinaria**) límite del juego lento; la estabilidad rápida global y las otras tres hipótesis entran sólo en el **puente** que
lleva del iterado lento a esa EDO (Hecho 5), y ése es el que la atención *softmax* real no satisface.
**La estabilidad rápida local es teorema; la estabilidad rápida global es falsa en los subsistemas analizados** —un entorno abierto cerca de $V=C$, el caso $R=2$, la rama saciada de dos jugadores—, no en un punto. Sobre el mapa acoplado completo con las copias EMA vivas sigue abierta, y sobre el campo genuinamente libre lejos de la línea atada-saciada también. Tres regímenes la cierran para **un** jugador, y ninguno trata el mapa acoplado
de dos que la estabilidad rápida enuncia. El desglose por régimen, con sus condiciones exactas y su estado de
mecanización, está en §5 y en §6.4; el aparato, en el Apéndice K. Y sobre ese mapa acoplado el **juego
lento** tampoco tiene dinámica: en todo punto fijo suyo el campo lento se anula (Apéndice K.1,
mecanizado), de modo que lo que el Apéndice K cierra vive sobre objetos reducidos, no sobre
$F$.

**Un tercer hilo, propuesto y no derivado.** Un apéndice generaliza la valencia a un
multivector de Clifford —su grado 2, el "conflicto" que el escalar descarta, es salvo
isomorfismo la parte antisimétrica del Jacobiano del juego de reglas, cuantizada en el
límite de autómata celular— y de ahí obtiene el criterio exacto de estabilidad a $m=2$,
su extensión parcial a dimensión general, y la imposibilidad del caos acotado escalar vía
Poincaré–Bendixson (Apéndice L). Un segundo apéndice, propuesto y no una consecuencia del
anterior, explora la interacción entre las dos conductas como un producto de Clifford
adicional, refutado en el caso resuelto (Apéndice M).

**Lo que queda abierto** son once problemas, y §5 los enumera con prescripción
concreta donde la hay. El que motivó todo el marco es el primero: **la estabilidad rápida para la instancia
*softmax* real libre**.

## 2. Preliminares: el campo, la conducta y el juego acoplado

**Ancla intuitiva.** Esta sección introduce el concepto central: la **conducta** como $(V\cdot N)/C$, es decir, atención ponderada por virtudes. La fórmula del *softmax* de los *transformers* es el mismo objeto matemático que el "campo" de Lewin, solo que con otro nombre. Su imagen visual más simple: un *glider* del *Game of Life* es locomoción pura —conducta, sin más— (Apéndice F.3).

### 2.1 El campo y la conducta

El vocabulario de Lewin, en una línea cada término. El **espacio vital** es la persona y su
entorno tal como existen para ella ahora. La **contemporaneidad** dice que la conducta
presente depende sólo del campo presente. Una **valencia** atrae o repele; una **tensión**
es una necesidad sin resolver; una **barrera** bloquea; la **locomoción** es el
desplazamiento. La forma de origen del proyecto es un **eslogan mnemotécnico**: la libertad instantánea de
un agente es su subjetividad sobre sus condiciones, que se escribe como $S/C = (V\cdot N)/C$ —
una identidad bajo redefinición de símbolos, no una fórmula algebraica nueva. La conducta *real*
es la ecuación de atención (Definición 1 y Observación 1 abajo). Las definiciones
siguientes le dan forma y muestran que ese eslogan, formalizado, *es* la conducta. En una
lectura, $S$ es el lado **informacional** —la regla, *qué* computa el agente— y $C$ el
**sustrato físico** que la ejecuta; en un modelo de lenguaje, $S$ es el **modelo** (los
pesos) y $C$ el **harness** (el entorno de ejecución y su memoria), lo que conecta con la
escalera de memoria del Apéndice F.

<!-- id: 66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8 -->
> **Definición 1 (campo y conducta).** Un **campo** es una tupla
> $(p, \{e_i\}_{i=1}^{R}, W_q, W_k, W_v, T)$, donde $p \in \mathbb{R}^{d_p}$ es el estado de
> la persona, $e_1,\dots,e_R \in \mathbb{R}^{d_e}$ son las regiones del entorno ($R$ regiones en total),
> $W_q$ (qué busca la persona), $W_k$ (claves del entorno), $W_v$ (virtudes del entorno) son matrices
> de lectura ($W_q \in \mathbb{R}^{d\times d_p}$, $W_k \in \mathbb{R}^{d\times d_e}$ y $W_v \in \mathbb{R}^{d_v\times d_e}$), y $T > 0$ es una **temperatura**. La **necesidad** es $N := W_q\,p \in \mathbb{R}^d$; las **condiciones** son $C_i := W_k\,e_i \in \mathbb{R}^d$; las **virtudes**
> son $V_i := W_v\,e_i \in \mathbb{R}^{d_v}$, con $d_v = d_p$. La **valencia** de la región $i$ es
> $$\alpha_i := \langle N, C_i\rangle = (W_q\,p)^{\top}(W_k\,e_i);$$
> los **pesos** son $w_i := \exp(\alpha_i/T)/Z$ con $Z := \sum_{j=1}^{R} \exp(\alpha_j/T)$
> ($Z$: la suma normalizadora de todo lo que compite por atención, para que los pesos sumen
> 1); la **conducta** y su efecto sobre el estado son
> $$b := \sum_{i=1}^{R} w_i\,V_i, \qquad p_{t+1} = p_t + \eta\, b_t, \quad \eta > 0 \text{ (paso de aprendizaje)}.$$
> La dimensión de comparación $d$ —donde viven necesidad y condiciones, que sólo se
> encuentran en el producto interno— y la dimensión de valor $d_v$ —donde vive la conducta—
> son **independientes**, igual que en un *transformer* estándar. La única atadura es
> $d_v=d_p$, y es la que hace que la conducta $b\in\mathbb{R}^{d_v}$ y el estado
> $p\in\mathbb{R}^{d_p}$ vivan en el mismo espacio, de modo que la actualización
> $p_{t+1}=p_t+\eta b_t$ esté bien definida. Nada obliga en cambio a que $d$ y $d_v$
> coincidan, y no coinciden en la Proposición 1: allí las claves son one-hot de dimensión
> $m$ y las virtudes son escalares. El *transformer* estándar es la instancia $T = \sqrt d$.

Cada pieza realiza un término de Lewin. La valencia es bilineal: el mismo entorno con
distinta persona da un campo distinto. Los pesos imponen la contemporaneidad: ponderan sólo
lo presente, normalizado por las condiciones que compiten. Una tensión es la distancia a un
estado-meta $p^\star$. Una barrera es una región con $w_i \to 0$. La locomoción es el
efecto acumulado de $b$. La conducta $b$ no es una etiqueta: es un vector de
transformación que se aplica al estado, como el *output* de un modelo de lenguaje.
$C_i$ es la **firma** de una región —lo que permite que la necesidad la encuentre, vía
$\alpha_i$—; $V_i$ es esa región **ejercida** —lo que hace cuando la atención la
selecciona—, en el sentido de una capacidad invocada (afín a *tool-calling*: la
capacidad es del entorno, no del agente). A $T\to0$ esa lectura es literalmente una
llamada, $b=V_{i^\star}$ (Apéndice F.1).

<!-- id: 35dbd699-649e-49cc-9e73-bf265112f2d8 -->
> **Definición 2 (convención notacional del eslogan).** El eslogan $(V\cdot N)/C$ no introduce
> objetos nuevos: renombra la conducta $b$ de la Definición 1 bajo dos redefiniciones de
> símbolos: el producto $V\cdot N$ denota la **agregación de virtudes pesada por la afinidad
> necesidad–condición** (el numerador sin normalizar del softmax),
> $$S := \sum_{i=1}^{R} \exp\big(\alpha_i/T\big)\,V_i,$$
> y la división $/C$ denota la **normalización por la partición** de esas mismas condiciones
> (el denominador del softmax),
> $Z(C) = \sum_{j} \exp\big(\alpha_j/T\big)$.
>
> > <!-- id: 4190e4b7-2f98-4bd1-ac26-b6b13b51217c -->
> > **Observación 1 (la conducta es atención).** Bajo esta convención,
> > $$
> > \frac{V\cdot N}{C} \;\equiv\; \frac{S}{Z} \;\equiv\; b
> > \;\equiv\; \operatorname{softmax}\!\big(QK^{\top}/T\big)\,V.
> > $$
> > *(Verificación: Apéndice G.1.)* Es un desempaque de definiciones, no un teorema; su
> > contenido está en el **modelado**: que la formalización *mínima* del campo lewiniano
> > sea *exactamente* la atención de producto escalar escalado (Vaswani et al., 2017),
> > y no una de muchas formas posibles.
>

Dos precisiones sobre el eslogan. Primera: la partición ingenua $(V\cdot Q)/K$ es
dimensionalmente incoherente. Las condiciones $C$ intervienen dos veces a través de **un
solo** *softmax*: en los pesos del numerador y, contraídas a escalar, en el denominador
$Z(C)$. Es una sola cantidad leída de dos formas. Nótese qué alcanza ese argumento y qué no.
Fija la ranura de **condiciones**, porque "$/C$" *significa* $/Z(C)$. No fija cuál de $V$ y
$N$ es el que se agrega: la asignación $V\to$ virtud, $N\to$ necesidad se apoya en la aridad
(una necesidad, $R$ virtudes) y en la Proposición 1 (la tabla de reglas es lo que se agrega),
no en la notación del eslogan. Segunda: la misma computación admite dos lecturas más, el
ciclo de codificación predictiva y el promedio térmico, alineadas término a término en el
Apéndice C; el cuerpo del texto usa sólo el vocabulario de campo.

**La identidad tiene dos partes, y esa partición $S/C$ se repite en todo el trabajo.** El
numerador $S=V\cdot N$ es la subjetividad del agente en el sentido de **ponderación, no de
propiedad**: es el mundo tal como este agente lo pondera. La distinción importa y el propio
formalismo la fuerza — $N=W_qp$ es del agente, pero las virtudes $V_i=W_ve_i$ son del
entorno (arriba: "la capacidad es del entorno, no del agente"), y la Observación 5 prueba
que el flujo de reglas del agente **no puede moverlas**. El denominador $C$ son las
condiciones que el entorno le permite. Cada libertad mide un
lado: actuar sobre $C$ es libertad-de-meta (§3), persistir en $S$ es
libertad-de-continuación (§4); el Apéndice C precisa la correspondencia completa —las dos
rutas de la inferencia activa (Friston, 2010), percepción y acción— en el vocabulario de
esta sección. La misma notación $S/C$ reaparece con otra lectura en §4/Apéndice C (Apéndice A
desambigua), sin volver a explicarse, en la tabla de rutas de §4, en las dos Reina Roja
(Apéndice K.8) y en cada paso de $b$ (también §4).

**$S$ no es un número recalculado desde cero.** Cambia porque la atención se
redistribuye sobre un repertorio de virtudes **fijo** —fijo a escala rápida por
construcción (§2.2) y a escala lenta porque el flujo de reglas nunca toca $W_v$
(Observación 5, Apéndice K)—: la tasa de ese cambio es la covarianza de fluctuación-disipación
(Apéndice C, Observación 4), y en el límite de temperatura cero se vuelve un salto
discreto entre las propias virtudes del repertorio (Apéndice F). El único canal que rompe
la fijeza —agregar un token nuevo al repertorio— se trata como trasfondo, Apéndice H.8.

### 2.2 Dos jugadores: el juego acoplado

El entorno no es pasivo. Tiene sus propias virtudes, necesidades y condiciones; produce su
propia conducta $b^{E}$; reorganiza sus valencias en respuesta a cómo se mueve la persona.
Es un segundo jugador con la misma forma de la Definición 1.

Cada jugador se autorregula contra una copia lenta de sí mismo (su *teacher* por media
móvil exponencial (**EMA**, *Exponential Moving Average*), $p'_t$ y $E'_t$) — la **auto-destilación** del jugador. Para la persona,
$$p_{t+1} \;=\; (1-\lambda')\,p_t \;+\; \lambda'\,p'_t \;+\; \eta\, b^{P}_t(p_t, E_t),$$
y el entorno se actualiza por la forma simétrica con $(\mu', E'_t, b^{E}_t)$ en lugar de
$(\lambda', p'_t, b^{P}_t)$. Los *teachers* son medias móviles exponenciales de sus propios
jugadores,
$$p'_{t+1} = (1-\beta_P)\,p'_t + \beta_P\,p_t, \qquad
  E'_{t+1} = (1-\beta_E)\,E'_t + \beta_E\,E_t,$$
con tasas $\beta_P,\beta_E\in(0,1]$ también de diseño. Con esas cuatro ecuaciones el estado
$x=(p,p',E,E')$ tiene su mapa completo: es el $F$ sobre el que se enuncian la Definición 7,
la hipótesis de la estabilidad rápida y el Teorema 1, y por eso se escribe acá y no más adelante. La
Observación 5ter usa exactamente esta forma para diagonalizar el bloque
$(p,p')$. Los parámetros $\lambda', \mu' \ge 0$ son **de diseño**,
no cantidades medidas: $\lambda'$ es la rigidez de la **identidad** de la persona y $\mu'$
la de la **norma** del entorno; fijan las escalas de tiempo del juego. La prima distingue
estos parámetros del autovalor $\lambda$ de §4. En $[0,1]$ la actualización es una
**mezcla convexa** entre el estado y el ancla; con $\lambda'>1$ deja de serlo y pasa a ser
una **extrapolación** más allá del ancla (sobre-corrección). *Aviso de notación*: el
instrumento del Apéndice J usa la misma letra $\lambda'$ para otra cosa —la **ganancia de
transmisión** de la identidad de $P$ hacia la cultura de $E$, en una logística—; su rigidez
EMA es $\tau=0.05$ y no se barre (barrido de J con $\beta=\tau=0.05$, $\eta=0.05$, $T=2$, $d=16,R=8$; ver §4.6).

> **Nota.** Los parámetros $\lambda', \mu'$ gobiernan la **auto-destilación** (identidad/norma a escala lenta de aprendizaje); el acoplamiento $\gamma = u'(v)$ de §3 gobierna la **respuesta del entorno al esfuerzo** (escala rápida de persecución). Son capas de modelado distintas: la primera fija cómo cada jugador *defiende* su dirección contra el arrastre del otro; la segunda mide cómo el entorno *reacciona* cuando uno empuja. Su relación no se deriva aquí —queda declarada como arquitectura de dos escalas—; ver Apéndice K.11 y §5.

Linealizando este mapa alrededor de un
punto fijo, la continuación de cada jugador queda gobernada por el radio espectral del
Jacobiano (Proposición 4); el caso lineal bilateral se resuelve por completo en la
Proposición 3. En todo esto las reglas $W$ están fijas; el juego lento en que cada jugador
reescribe la suya se trata en Apéndice K. El Apéndice M propone, como capa adicional y no
demostrada, leer la interacción entre $b^P$ y $b^E$ como un producto de Clifford.

### 2.3 Un caso trabajado: Conway y las máquinas celulares

El campo de la Definición 1 no es sólo una fórmula: tiene un ejemplo concreto donde se lo
ve correr sin ningún transformer de por medio. En un autómata celular (AC) el **tablero**
es el entorno $E$; un **patrón** —un subconjunto de celdas— es la persona $P$; la **regla**
de cada jugador es su subjetividad $S=V\cdot N$ (la tabla de la regla es $V$ indexada por
las condiciones-vecindario) y su **forma** es $C$. Conway (*Game of Life*, Gardner, 1970)
es el caso más simple: una única regla fija, $B3/S23$ (nace con 3 vecinos vivos,
sobrevive con 2 o 3), compartida por ambos lados del campo —persona y entorno leen la
misma tabla—.

<!-- id: b4d563a4-f4b6-4e96-a42d-92019cee816d -->
> **Proposición 1 (el AC clásico es atención a temperatura cero).** Sea
> $\varphi: A^{2r+1} \to A$ la regla local de un AC con alfabeto finito
> $A \subset \mathbb{R}$ (p. ej. $A = \{0,1\}$) y $2r+1$ el tamaño del vecindario ($r=1$
> para un AC elemental como Regla 30), $m := |A|^{2r+1}$ vecindarios posibles, y sea
> $F_{CA}$ el mapa global inducido. Codifíquese cada vecindario $i$ como
> clave one-hot $C_i = \delta_i \in \mathbb{R}^m$, con virtud $V_i := \varphi(i)$; para una
> celda cuyo vecindario actual es $i^\star$, la consulta es $N = \delta_{i^\star}$. Sea
> $G_{att}(T)$ el mapa que actualiza cada celda por
> $b(T) = \sum_i \operatorname{softmax}(\langle N, C\rangle/T)_i\,V_i$, con **reemplazo**
> del estado (sin conexión residual). Entonces, con $\phi$ la codificación
> configuración → embeddings que alimenta las consultas y claves,
> $$F_{CA} \;=\; \lim_{T \to 0^+} G_{att}(T) \circ \phi$$
> — una **semi-conjugación en el límite** entre los dos sistemas, una **bisimulación
> funcional** en el sentido coalgebraico (Park, 1981; Milner, 1989; Rutten, 2000). No es
> la igualdad puntual $F_{CA}=G_{att}(T_0)\circ\phi$ para ningún $T_0>0$ fijo —el softmax
> nunca es exactamente un $\arg\max$ a temperatura positiva—, sino el límite de esa
> aproximación cuando $T\to0^+$. *(Demostración: Apéndice G.11; alcance exacto, la
> métrica a $T>0$, y la generalización a Clifford: Apéndice F, Apéndice L.)*

**Qué es nuevo acá y qué no.** Que un autómata celular clásico admita una representación
**exacta** —no aproximada, no aprendida— como cómputo de una red neuronal no es nuevo:
Gilpin (2019) lo prueba para redes **convolucionales**, con arquitectura *network-in-network*,
para cualquier AC. La forma del teorema es la misma; lo que cambia es el destino de la
reducción, y con él lo que se puede leer de ella. Reducir a convolución explica el AC en el
vocabulario de los filtros locales; reducirlo a **atención** lo pone en el mismo vocabulario
que la Definición 1 —necesidad, condiciones, virtudes—, que es lo que hace que las dos
libertades del cuerpo se apliquen al AC sin traducción intermedia. La literatura de
autómatas celulares **neuronales** (Mordvintsev, Randazzo, Niklasson y Levin, 2020;
Grattarola, Livi y Alippi, 2021; Tesfaldet, Nowrouzezahrai y Pal, 2022, que usa
autoatención como regla de actualización) va en la dirección contraria: **construye** un AC
diferenciable, en vez de reducir uno clásico. Y los transformadores que computan el Juego de
la Vida (Berkovich y Buehler, 2025) son modelos **entrenados**, sin enunciado de
equivalencia — pero con pesos públicos, así que la equivalencia que realizan se puede
**medir**. Medida, no es la construcción de la Proposición 1 —una cabeza, claves de
configuración— sino **nueve** instancias de la Definición 1 con una región cada una: la
atención recoge **posiciones**, y la regla totalística vive repartida y redundante en los
MLP. Y no puede ser de otra manera: una cabeza sola es la Vida sólo si su consulta ya trae
la configuración del vecindario, que es exactamente lo que $\phi$ le da en la Proposición 1.
La lectura $T\to0$ se sostiene: enfriar no daña y calentar destruye la regla, con el colapso
dentro de la ventana de las temperaturas de fusión medidas. *(Las tres mediciones —censo de
cabezas, ablaciones, barrido de temperatura— y el argumento de por qué una cabeza no
alcanza: Apéndice F.6.1.)*

Un detalle de la construcción que conviene no dejar tácito, porque acota qué se puede
concluir de ella. La consulta $N=\delta_{i^\star}$ es **un miembro de la propia familia de
claves** $\{C_i\}=\{\delta_i\}$ —ambas salen del mismo codificador $\phi$—, de modo que en
el autómata la necesidad de la celda es coincidir con su situación actual. La Proposición 16
lo toma como hipótesis explícita. De
ahí se sigue que el puente **no** distingue el rol de necesidad del de condición: quien
quiera argumentar que esa asignación está forzada debe apoyarse en el origen de la
Definición 1 —la persona es el lado que consulta, $B=f(P,E)$— y no en este puente, que es
invariante bajo el intercambio. Lo que el puente sí fuerza es la ranura de **virtud**: la
salida del autómata es la salida de la regla, luego la tabla de reglas es lo que se agrega y
no lo que se compara.

**Alcance.** Atención dura con claves ortonormales más una tabla de virtudes **es** una
búsqueda en diccionario; lo que la construcción añade son dos imposibilidades mecanizadas
—ninguna cabeza ciega al contenido, ni una sola cabeza *softmax*, realiza la regla de la
Vida— y el margen a temperatura finita con su temperatura de fusión (§6.4). Lo sustantivo
es el encuadre:
$(V\cdot N)/C$ es una regla de AC *blanda*, y Conway–Wolfram es su rincón de temperatura
cero —la conducta máximamente enfocada, $H(w)\to0$ (Apéndice C)—. En el *Game of Life*
cada concepto del marco tiene su patrón: un *glider* es locomoción pura; un *still life*
es $b\to0$, punto fijo; un oscilador es una órbita periódica; una semilla es
$\langle s\rangle$ y la extinción es $\langle/s\rangle$ (más patrones, la Figura 2, la
escalera de memoria, y la alineación con las clases de Wolfram: Apéndice F).

## 3. La libertad-de-meta

**Ancla intuitiva.** Aquí definimos la **libertad-de-meta**: ¿puedo cambiar el mundo a mi favor? La clave es el **acoplamiento** $\gamma = u'(v)$: si al empujar el mundo empuja de vuelta más fuerte ($\gamma>1$), estoy cautivo; si empuja menos ($\gamma<1$), avanzo. El test de dos niveles (Proposición 2) permite *medir* $\gamma$ variando el esfuerzo.

### 3.1 Persecución y acoplamiento

Cuando la meta se mueve y responde —cuando la meta es el otro jugador— el problema es una
persecución.

Esta sección resuelve la mitad medible del problema: sondear con esfuerzo y
leer la respuesta. El mismo aparato —curva de reacción, no-identificabilidad a esfuerzo
constante, sondeo activo para revelarla— reaparece un nivel más arriba, entre reglas en
vez de entre esfuerzos, en Apéndice K.11.

<!-- id: d3826d50-5363-4b67-8da6-008ff5eee5ce -->
> **Definición 3 (curva de reacción y acoplamiento).** Sea $s(t)$ la **brecha** (la
> distancia a la meta), $v \ge 0$ el esfuerzo propio y $u \ge 0$ el de la meta, con
> $$\dot{s} = u - v.$$
> Se supone que, en un entorno del punto de operación, la respuesta de la meta es una
> función de clase $C^1$ (derivable, y esa derivada además continua — sin saltos ni picos)
> del esfuerzo propio, $u = u(v)$: la **curva de reacción**. La
> **tasa de cierre** es $r(v) := v - u(v)$, con $\dot s = -r(v)$, y el **acoplamiento** es
> $$\gamma(v) := u'(v), \qquad r'(v) = 1 - \gamma(v).$$

La hipótesis $C^1$ es de **régimen**, no universal. Donde el entorno cambia de régimen de
golpe, $u(v)$ es discontinua; donde hay histéresis, multivaluada; y sólo se la supone
estacionaria durante el sondeo (Proposición 2). En esos puntos $\gamma$ no está definido y
la medida vale sólo localmente, entre discontinuidades. Esto es coherente con el carácter
local y relativo de toda la medida (§5).

La **alcanzabilidad** exige que exista un esfuerzo con $v > u(v)$: la curva de reacción
debe cruzar por debajo de la diagonal de $45°$. La pregunta operativa es otra: qué pasa
cuando uno empuja más fuerte. La decide el signo de $1 - \gamma$ (Figura 1):

| Régimen | Condición | Al acelerar | Imagen |
|---|---|---|---|
| Zenón | $\gamma < 1$ | la brecha cierra más rápido | Aquiles y la tortuga: la serie discreta de pasos suma finito, aunque la brecha de la EDO continua nunca llega exactamente a cero |
| Cinta | $\gamma = 1$ | no cambia nada | escalera mecánica que baja al paso de quien sube |
| Reina Roja | $\gamma > 1$ | cierra más lento o se abre | "correr para quedarse en el mismo lugar" |

La persecución a igual velocidad —el "león y el hombre" de Besicovitch (Littlewood,
1953/1986)— es la frontera $\gamma = 1$.

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\gamma$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\gamma$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=78%}

<!-- id: ecba2324-fd38-45c6-b2a8-36f6a53ed2d0 -->
> **Definición 4 (libertad-de-meta).** En las condiciones de la Definición 3, la
> **libertad-de-meta** de una persona respecto de una meta —uno de los dos ejes, no la
> libertad sin más— en un campo dado y en un punto de operación $v$, es el margen
> $$\mathcal{L}(v) := r'(v) = 1 - \gamma(v),$$
> el progreso neto que compra cada unidad de esfuerzo. **El signo de $\mathcal{L}$ es la
> tricotomía, y su valor el grado**: $\mathcal{L}>0$ es libre y dice cuánto ($\gamma<1$);
> $\mathcal{L}=0$ es la cinta ($\gamma=1$); $\mathcal{L}<0$ es cautivo y dice cuánto
> ($\gamma>1$, el esfuerzo se vuelve en contra). El grado es $1-\gamma$ **con su signo**,
> no su magnitud: tomar magnitud daría el mismo número a condiciones opuestas —$\gamma=0$,
> entorno inerte, y $\gamma=2$, cautivo, dan ambos $|1-\gamma|=1$—.

**Por qué el umbral $\gamma=1$ significa algo.** $\gamma$ es un cociente entre la respuesta
del entorno y el esfuerzo propio, así que una relectura de las unidades lo reescala: si $u$ se
mide en unidades $\alpha$ y $v$ en unidades $\beta$, el $\gamma$ leído pasa a ser
$(\beta/\alpha)\gamma$. La cantidad es invariante **syss** las dos se miden en la misma unidad,
y sin esa conmensurabilidad el **signo** de $\mathcal{L}$ puede darse vuelta: hay juegos con
$\gamma=1/2$ —libres— que en otras unidades se leen $\gamma=2$ —cautivos—. Lo que fuerza la
conmensurabilidad es la resta de la Definición 3: $\dot s = u - v$ sólo tiene sentido si ambos
términos son la misma clase de cantidad. De ahí que el umbral $\gamma=1$ —y no un valor
cualquiera de $\gamma$— sea el invariante: es el punto fijo del reescalado. Mecanizado (§6.4),
con el contraejemplo de signo dentro del archivo.

Esa tricotomía por signo es también una **taxonomía de campos** —libres, de cinta,
cautivos—, y es la que el Apéndice E lleva a los sistemas guiados por reglas. Sobre este
eje la lectura es literal en todo su rango, incluido el tramo en que el campo ayuda
($\gamma<0$): ahí cada unidad de esfuerzo compra **más** de una unidad de progreso, y
$\mathcal{L}>1$ dice exactamente eso. Lo que no compra es **continuación**, que es el otro
eje y decide otra cosa: con $\gamma<-1$ el destino es oscilación creciente y escape, igual
de inestable que $\gamma>1$ desde el otro lado. Los dos ejes no se corrigen entre sí; se
miden aparte, y que puedan discrepar es el contenido del marco, no una salvedad sobre él
(Corolario 1, más abajo, da la tricotomía completa por signo de $\gamma$).

### 3.2 La libertad no se siente; se mide

<!-- id: 35364ed1-13ac-413e-abb4-b55e4dc26f5a -->
> **Observación 2 (no identificabilidad a esfuerzo constante).** A esfuerzo constante
> $v_0$ se observa $\dot s = u(v_0) - v_0$: el valor de la reacción en un punto, nada de su
> pendiente. Una persecución a velocidad fija no puede distinguir Zenón de Reina Roja.
> *(Formalización: Apéndice G.4.)*

De ahí la ilusión de sentirse atrapado siendo libre, y su recíproca. Para conocer $\gamma$
hay que variar el esfuerzo — el **principio de medición por perturbación**: una cantidad
sólo revela su *pendiente* variando el insumo y mirando la respuesta; a insumo constante
sólo se ve su *nivel*. Reaparece, siempre la misma idea a otra escala, cada vez que este
marco necesita medir una sensibilidad —Apéndice K.11, Apéndice C (fluctuación-disipación),
ambas enunciadas una sola vez en forma general en el Apéndice B; Apéndice F.5
(irreducibilidad computacional) comparte el nombre y la moral, no la forma —F.5 mismo
aclara que sus cuatro anclas no se funden en un solo teorema—. La forma mínima usa dos
niveles:

<!-- id: b207168f-0c50-49be-9ff5-405ed65f722b -->
> **Proposición 2 (el test de dos niveles).** Sea $u(\cdot)$ de clase $C^1$ en
> $[v_1, v_2]$ y estacionaria durante el sondeo. Obsérvese la brecha bajo dos niveles de
> esfuerzo $v_1 < v_2$, con mediciones $\dot s_k = u(v_k) - v_k + \varepsilon_k$ (ruido de
> media cero, $\mathbb{E}[\varepsilon_k] = 0$). Entonces el estimador
> $$\hat{\gamma} := 1 + \frac{\Delta \dot s}{\Delta v}, \quad \text{(acoplamiento estimado)}
> \qquad
> \Delta\dot s := \dot s_2 - \dot s_1 \text{ (cambio neto)}, \quad \Delta v := v_2 - v_1 \text{ (cambio de esfuerzo)},$$
> satisface
> $$\mathbb{E}[\hat\gamma] \;=\; \frac{u(v_2)-u(v_1)}{v_2-v_1} \;=\; \gamma(\xi)
> \quad \text{para algún } \xi \in (v_1, v_2)$$
> —existencia de valor medio, no insesgadez en $v_0$; el sesgo es $\gamma(\xi)-\gamma(v_0)=O(\Delta v)$ y depende de la curvatura $u''$ no observada—.
> En particular, si $\gamma$ es constante en el tramo, $\hat\gamma$ es insesgado.
> *(Demostración: Apéndice G.5.)*
>
> Remark de primer orden, no un estimador desarrollado: varianza ($\sigma^2/\Delta v^2$),
> consistencia ($\Delta v\to0$, $N\to\infty$) y el $\Delta v$ óptimo (*tradeoff*
> sesgo-varianza) quedan abiertos.

La lectura es directa. Si al acelerar la brecha cierra más rápido ($\Delta\dot s<0$),
$\hat\gamma<1$: campo libre. Si no cambia, filo. Si cierra más lento o se abre,
$\hat\gamma>1$: campo cautivo; conviene dejar de empujar y cambiar el juego.

Tres complementos operativos. **Con ruido**, la decisión "¿libre o cautivo?" admite la
prueba secuencial de Wald (1945) en su forma exacta, con hipótesis simples
$\gamma=\gamma_0$ vs $\gamma=\gamma_1$ y una zona de indiferencia declarada (Apéndice I,
SPRT: *Sequential Probability Ratio Test*, prueba de razón de probabilidad secuencial). Vale
sólo para hipótesis simples: la estimación compuesta de un $\gamma$ continuo exige zona de
indiferencia o teoría de estimación puntual, no desarrollada aquí.

**Conocer la propia libertad cuesta**: cada sondeo desvía esfuerzo de la persecución para
comprar información; es control dual (Feldbaum, 1960–1961). **La barrera es dinámica**:
$\gamma>1$ no está en el espacio vital, donde no hay ninguna región bloqueada, sino en el
acoplamiento; el campo cancela el esfuerzo sin ningún muro. Es cautividad invisible para toda
medida de libertad negativa basada en obstáculos (Berlin, 1958/2002; Carter, 1999), porque
$\gamma$ mide interferencia atribuible a **otro agente** —el entorno como segundo jugador,
§2.2— en el sentido exacto que esa tradición exige, pero como tasa marginal, no como
conteo de barreras.

> **Prescripción algorítmica (maximizar $\mathcal{L}$).** Un agente puede *activamente*
> maximizar su libertad-de-meta $\mathcal{L}=1-\gamma$ mediante un bucle de dos pasos:
> (1) **Sondear**: aplicar dos niveles de esfuerzo $v_1,v_2$ (p. ej., $v$ y $1.2v$) manteniendo
> el entorno estacionario, calcular $\hat\gamma=1+\Delta\dot s/\Delta v$ (Proposición 2);
> (2) **Ajustar**: si $\hat\gamma\ge 1$, reducir el esfuerzo o cambiar la estrategia de
> acción (curriculum, exploración, meta-aprendizaje) hasta que $\hat\gamma<1$; repetir
> hasta convergencia. En el régimen $\gamma<1$, aumentar gradualmente $v$ mientras
> $\hat\gamma$ permanece $<1$ maximiza el progreso neto por unidad de esfuerzo.
> Este bucle es control dual explícito (Feldbaum, 1960–1961): sondear cuesta esfuerzo
> inmediato pero compra la información necesaria para mantenerse en el régimen libre.
> Heurística operativa, no algoritmo con garantías: hereda de la Proposición 2 la
> ausencia de varianza/consistencia formales — y, donde el entorno tiene una frontera de
> continuación, **no tiene punto fijo a través de ella**. En la instancia *softmax* la
> transcrítica de $R_0=1$ hace saltar a $\gamma$ de $0$ a $\lambda'/\mu'$ —la curva de
> reacción es continua ahí, su pendiente no—, de modo que el lazo manda **aumentar** el
> esfuerzo por debajo de la frontera y **reducirlo** apenas por encima: oscila, con testigos
> racionales (§6.4). No es ruido de estimación: es que la cantidad realimentada es
> discontinua justo donde el lazo opera. Y no es un accidente de esa instancia: basta que la
> reacción esté aplastada por debajo de una frontera y arranque por encima con pendiente mayor
> que $1$ para que el lazo mande aumentar de un lado y reducir del otro (§6.4). Como esa
> pendiente de arranque es justamente lo que el test de dos niveles estima, el criterio se puede
> contrastar **antes** de confiar en el lazo.

## 4. La libertad-de-continuación

**Ancla intuitiva.** La **libertad-de-continuación** pregunta: ¿puedo seguir siendo yo mientras intento cambiar el mundo? En el caso ideal, el entorno me devuelve en mi misma dirección (autovector): $|\lambda|=1$ es el filo; $|\lambda|<1$ me disuelve; $|\lambda|>1$ me explota. El caso general requiere Jacobiano y exponentes de Lyapunov. Otra vez el *Game of Life* da la imagen, con cuidado: un *still life* ($\lambda=1$, fijo) y un oscilador ($\lambda=-1$, periódico) son dos caras del mismo filo $|\lambda|=1$ que preserva —no dos regímenes distintos—; nada en *Life* ilustra tan limpio la explosión $|\lambda|>1$, y el cañón de *gliders* en particular no sirve para eso: crece en soporte, no en magnitud, y no es del mismo tipo (Apéndice F.3).

Las dos libertades se confunden con facilidad porque ambas tienen su
umbral en un "uno", pero miden cosas distintas: son la partición $S/C$ de §2.1, cada
término con su propia ruta de la inferencia activa (Friston, 2010) para cerrar el error.

| Ruta | Revisa | En $S/C$ | Acoplamiento | Libertad |
|---|---|---|---|---|
| **Percepción** — cambiarse | el **enrutamiento**: a qué se atiende ($W_q,W_k$) | numerador $S=V\cdot N$, vía $N$ | $\mu'/\lambda'$: la cultura moldea la subjetividad (memes como priors; Dawkins, 1976) | continuación ($\lvert\lambda\rvert$, esta sección) |
| **Acción** — cambiar el mundo | las condiciones | denominador $C$ | $\gamma$: el entorno reacciona al esfuerzo | de-meta ($1-\gamma$, §3) |

El anclaje de la columna central pide una precisión, porque la partición $S/C$ **no** se
alinea con percepción/acción tan limpiamente como sugiere leer sólo "numerador" y
"denominador". Por la Definición 2, $W_q$ y $W_k$ entran en $\alpha$, y $\alpha$ está en
**las dos** mitades —en $S$ y en $Z(C)$—; el único parámetro exclusivo del numerador es
$W_v$, y la Observación 5 prueba que es exactamente el que la percepción **no puede mover**.
El contraste que sí es exacto, y el que la tabla usa, es el de la Observación 5bis: la
percepción reescribe el **enrutamiento** ($W_q,W_k$: a qué se atiende), y el **paso de
valor** ($W_v$: qué se hace con lo atendido) queda fuera de su alcance. Son dos ejes
distintos —enrutamiento/valor y numerador/denominador— y no hay que superponerlos.

Ninguna ruta es un escape libre: el entorno alcanza a $C$ reaccionando ($\gamma$) y
alcanza a $S$ por transmisión cultural (la norma $\mu'$ se instala como priors y compite
con la identidad $\lambda'$). En el símil de un modelo de lenguaje, la ruta de acción vive
en los tokens y el contexto (rápido); la de percepción, en los parámetros (lento).

Un paso de $b$ es la misma partición $S/C$ de §2.1, a su escala más chica: puede cambiar lo
**intangible** (la regla $S$: revisar qué valoro y qué necesito) o lo **tangible** (las
condiciones $C$: actuar sobre el mundo), o ambas a la vez — y es simétrico para los dos jugadores, porque
$E$ tiene exactamente la misma forma que $p$ (§2.2). $S$ y $C$ no son objetos sueltos: son
**tokens que se combinan** —$V,N$ del lado de la percepción, $C_i$ del lado de la
capacidad— y esa combinatoria es, ella misma, un principio con nombre (Apéndice H.5);
Wolfram/Conway dan la misma idea del lado de las reglas (Apéndice F.3).

Esta sección resuelve el caso ideal (§4.1), el caso lineal completo (§4.2–4.3) y sus
límites (§4.4). Cuando además las reglas mismas cambian —no sólo el estado— ese "juego
lento" tiene su propio criterio exacto (Teorema 1); §4.5 da su alcance y su lugar en el
marco.

### 4.1 El caso ideal

Un caso ideal ilumina la segunda libertad. Cuando la persona es un autovector del entorno,
$$E\,p = \lambda\,p,$$
el entorno la devuelve en su misma dirección, escalada por $\lambda$. En ese límite la
identidad de la persona es un modo del propio entorno. El módulo de $\lambda$ nombra los
regímenes: con $|\lambda|<1$ el entorno la **absorbe** (socialización); con $|\lambda|>1$
la **amplifica** (liderazgo; sin freno, escalada tipo Reina Roja: Kaldor, 1934;
Richardson, 1960; Van Valen, 1973; Dawkins y Krebs, 1979); con $|\lambda|=1$ la
**preserva**: el cuasi-equilibrio estacionario de Lewin.

<!-- id: a63e28d0-0f17-4805-8dc2-1264b499e795 -->
> **Definición 5 (libertad-de-continuación, caso ideal).** En el límite ideal
> $E\,p = \lambda\,p$, la iteración escala la norma como $\|E^t p\,\| = |\lambda|^t\,\|p\|$.
> La persona **continúa** si y sólo si $|\lambda| = 1$: con $|\lambda|<1$ se disuelve y con
> $|\lambda|>1$ explota. La **libertad-de-continuación** es la capacidad de sostenerse en
> ese filo; es máxima en $|\lambda| = 1$.

El encaje perfecto es raro: casi ninguna persona es autovector de su entorno. En general el
campo la rota y la mezcla, y la identidad no está dada: se defiende. El juego de
auto-destilación de §2.2 es ese trabajo, y $\lambda'$ es la rigidez de esa defensa, no un
hecho espectral. El autovalor nombra el límite; el caso general se trata en la Proposición
6.

**Medir $|\lambda|$, a diferencia de $\gamma$, no exige sondear —exige esperar.** El
protocolo de dos niveles de la Proposición 2 mide $\gamma$ porque $\gamma$ es una
derivada: hace falta comparar dos esfuerzos para leer una pendiente. $|\lambda|$ no es
una derivada, es el destino de una órbita: la propia Definición 5 da su fórmula de
medición, $\|E^t p\,\|=|\lambda|^t\,\|p\|$ — perturbar $p$ una vez y observar la razón de
normas $\|E^{t+1}p\,\|/\|E^t p\,\|$ sobre $t$ suficientemente grande estima $|\lambda|$
directamente (converge al autovalor dominante por *power iteration*, el mismo mecanismo
del método de la potencia en álgebra lineal numérica; para el flujo no lineal general, el
mismo rol lo cumple $\Lambda$ vía el teorema ergódico multiplicativo, Apéndice B). No es
una asimetría real
del marco, es la asimetría entre una **pendiente** (necesita dos mediciones a la vez) y
un **destino asintótico** (necesita una perturbación y paciencia).

### 4.2 El caso lineal bilateral, completo

<!-- id: 08e54d89-7bb5-4e0b-87e2-66107ff8b84f -->
> **Proposición 3 (caso lineal bilateral, pendientes reales).** Considérese el juego en que
> cada jugador ajusta su esfuerzo como función afín del esfuerzo del otro en el paso
> anterior,
> $$v_{t+1} = a\,u_t + v_0, \qquad u_{t+1} = c\,v_t + u_0, \qquad a, c \in \mathbb{R} \text{ (pendientes de reacción)}$$
> (la forma discreta de las curvas de reacción de Richardson, 1960, y de la telaraña de
> Kaldor, 1934). Sea $M = \begin{pmatrix} 0 & a \\ c & 0 \end{pmatrix}$ (matriz de acoplamiento rápido) la parte lineal.
> Entonces:
> **(i)** los autovalores de $M$ satisfacen $\lambda^2 = ac$: son $\pm\sqrt{ac}$ si
> $ac \ge 0$ e imaginarios puros $\pm i\sqrt{-ac}$ si $ac < 0$; en ambos casos
> $|\lambda_\pm| = \sqrt{|ac|}$.
> **(ii)** Si $ac \neq 1$ el sistema afín tiene un único punto fijo. Toda trayectoria
> converge a él si y sólo si $|ac| < 1$; si $|ac| > 1$, toda trayectoria distinta del punto
> fijo diverge; si $|ac| = 1$, las desviaciones ni decaen ni crecen (con $ac = -1$, el
> sistema rota con período 4). En la frontera excluida $ac = 1$: $M$ tiene autovalores
> $+1$ y $-1$ (distintos, pues $ac=1\neq0$), así que $I-M$ tiene rango $1$ y el sistema
> $x = Mx + k$ no tiene punto fijo aislado —según $k_0=(v_0,u_0)$, no hay ninguno (si
> $k_0$ cae fuera del rango de $I-M$) o hay una recta entera de puntos fijos (si $k_0$ cae
> dentro); esto es lo que excluye el enunciado.
> **(iii)** La pendiente de la reacción compuesta —el mapa $v_t \mapsto v_{t+2}$— es
> $ac = \lambda_\pm^2$.
> **(iv)** Si la persona traslada uno a uno el esfuerzo observado ($a = 1$), la curva de
> reacción del entorno tiene pendiente $\gamma = c$ y $|\lambda_\pm| = \sqrt{|\gamma|}$;
> en particular $|\lambda| = 1 \iff |\gamma| = 1$.
> *(Demostración: Apéndice G.6.)*

<!-- id: 35871d6b-82cf-4460-9e81-e050cfc4eb51 -->
> **Corolario 1 (el eje $\gamma$, con signo).** Con $a = 1$, el destino del juego bilateral
> queda decidido por $\gamma$:
>
> | $\gamma$ | $\lvert\lambda\rvert=\sqrt{\lvert\gamma\rvert}$ | destino |
> |---|---|---|
> | $\gamma<-1$ | $>1$ | oscilación creciente: escape |
> | $\gamma=-1$ | $=1$ | rotación neutra (período 4) |
> | $-1<\gamma<0$ | $<1$ | oscilación amortiguada: contrae |
> | $0\le\gamma<1$ | $<1$ | contrae, monótona en norma ($\gamma=0$: $M^2=0$, converge en dos pasos) |
> | $\gamma=1$ | $=1$ | filo (sin punto fijo único) |
> | $\gamma>1$ | $>1$ | expansión: escape |
> *(Demostración: Apéndice G.8 — casos de la Proposición 3 con $a=1$.)*

El corolario no corrige a la Definición 4: mide el otro eje, y ahí el orden es distinto.
Que el campo "ayude" ($\gamma<0$) sube el margen $1-\gamma$ —y sobre ese eje eso es
literalmente más libertad-de-meta—, pero dinámicamente la ayuda **oscila** (los autovalores
son imaginarios) y la sobre-reacción a favor ($\gamma<-1$) **escapa**: sobre-corrige con
amplitud creciente, igual de letal que $\gamma>1$. El mínimo de $|\lambda|$ está exactamente
en $\gamma=0$. Dicho en una línea: **"más ayuda" es más libertad-de-meta y menos
libertad-de-continuación**, que es la discrepancia entre ejes que el marco existe para hacer
medible — no una advertencia contra la Definición 4.

### 4.3 El criterio general linealizado, con sus límites

El caso ideal de la Definición 5 casi nunca ocurre exactamente; en general, cerca de un
punto de equilibrio, el entorno estira en algunas direcciones y contrae en otras. Esta
sección generaliza "¿es $|\lambda|=1$?" a esa situación: en vez de un único autovalor, se
mira el más grande de todos (el radio espectral $\rho(J)$), y la misma pregunta —¿la
persona se disuelve, explota, o se sostiene?— se responde igual.

<!-- id: 3dcb503c-93d8-4dbb-95cf-871040121ebf -->
> **Proposición 4 (continuación, nivel lineal).** Sea $F$ el mapa acoplado de §2.2, de clase
> $C^1$, con estado conjunto $x=(p,p',E,E')$; sea $x^\star$ un punto fijo y sea
> $J := \partial F/\partial x\,\big|_{x^\star}$ **el Jacobiano del mapa completo**, no el de un
> bloque. (Restringirlo a $\partial F/\partial p$ es el caso particular en que el entorno y
> los *teachers* están **congelados**; ahí $J$ es un bloque diagonal de éste y las
> conclusiones se leen sobre el subsistema de la persona, no sobre el juego.) Para la
> dinámica linealizada $\delta_{t+1} = J\,\delta_t$ (perturbación pequeña):
> **(i)** si $\rho(J) < 1$, $\|\delta_t\| \to 0$ exponencialmente (disolución hacia
> $p^\star$);
> **(ii)** si $\rho(J) > 1$, existe $\delta_0$ con $\|\delta_t\| \to \infty$
> exponencialmente (explosión);
> **(iii)** en consecuencia, para una perturbación **genérica** $\delta_0$ —con componente
> no nula en el autoespacio de módulo espectral máximo—, la continuación lineal (ni
> disolverse ni explotar) exige $\rho(J) = 1$: con $\rho(J)<1$ toda perturbación se disuelve
> por (i); con $\rho(J)>1$ una perturbación genérica explota por (ii), aunque direcciones no
> genéricas —contenidas enteramente en un autoespacio invariante de módulo $\le 1$— pueden no
> hacerlo (p. ej. $J=\mathrm{diag}(2,1)$ y $\delta_0=(0,1)$: $\rho(J)=2$ y sin embargo
> $\|\delta_t\|=\|\delta_0\|$ para todo $t$). Con $\rho(J)=1$, el crecimiento es a lo sumo
> polinómico según la estructura de Jordan de los modos sobre el círculo unidad. En el caso
> ideal en que $E$ actúa como escalar sobre una dirección invariante, $\rho(J) = |\lambda|$ y
> se recupera la Definición 5.
> *(Demostración: Apéndice G.9.)*

**Límites de la Proposición 4, declarados.** Tres, y los tres importan.

1. **En el filo, la linealización no decide.** $\rho(J)=1$ es condición *necesaria* de la
   continuación, no un diagnóstico del mapa no lineal $F$: en $\rho(J)=1$ deciden los
   términos no lineales (variedad central). Contraejemplo mínimo en el Apéndice B.
2. **El objeto del régimen no lineal a largo plazo es $\Lambda$**, el exponente de Lyapunov
   máximo (Oseledets, 1968) — la tasa promedio, a largo plazo, a la que dos trayectorias
   vecinas se separan (positivo) o se juntan (negativo), el análogo de $\ln|\lambda|$ cuando
   ya no hay un único autovalor que gobierne todo el recorrido —, no $\rho$. La relación es
   $\Lambda = \ln \rho(J)$ **sólo** en
   un punto fijo hiperbólico ($\rho \neq 1$). Detalle en el Apéndice B.
3. **Ni $\Lambda$ ni $\rho$ particionan los destinos.** $\Lambda > 0$ no separa caos
   acotado de escape (los separa la acotación de la trayectoria), y un ciclo atractor tiene
   $\Lambda < 0$. Por eso la clasificación del Apéndice E se define por destinos cualitativos y usa
   $\Lambda$ sólo como brújula.

### 4.4 Las dos libertades no son simétricas

Los puntos $0$ y $1$ completan el cuadro:

| valor | $\gamma$ (libertad-de-meta $=1-\gamma$) | $\lvert\lambda\rvert$ (libertad-de-continuación, máxima en $\lvert\lambda\rvert=1$) |
|---|---|---|
| $=1$ | cinta: libertad-de-meta **nula** | filo: continuación **máxima** |
| $=0$ | entorno inerte: libertad-de-meta **máxima sobre $\gamma\ge0$** ($1-\gamma=1$; para $\gamma<0$ es mayor que $1$, ver §3.1 y Corolario 1) | aniquilación ($E\,p=0$): continuación **nula**, muerte por absorción total |

La asimetría es estructural. $\gamma$ mide **resistencia**: su punto neutro es $0$ y la
libertad es un margen con cruce en $\gamma=1$. $|\lambda|$ mide **preservación**: su punto
neutro es $1$ y la libertad es un filo con muerte a ambos lados —$|\lambda|=0$ (disolución)
y $|\lambda|\to\infty$ (explosión) son las dos formas de $\langle/s\rangle$—. Sólo $|\lambda|=1$
es vida.

**Una lectura, no una derivación: la vida como secuencia.** La iteración
$p_{t+1}=p_t+\eta\,b_t$ admite leerse como una secuencia autoregresiva: una vida que va de
un token de inicio $\langle s\rangle$ (nacimiento) a uno de fin $\langle/s\rangle$ (muerte),
formalizable como estado absorbente. De ahí salen los dos $\langle/s\rangle$ de arriba. En
esa lectura ninguno de los dos jugadores juega para *ganar*, es decir para alcanzar
$\langle/s\rangle$, sino para **seguir jugando**: la distinción entre juego finito e
infinito de Carse (1986).

*life2vec* (Savcisens et al., 2024) entrena un modelo real, sobre datos reales, exactamente
sobre esta estructura: eventos de vida como secuencia de tokens, arquitectura tipo
*transformer*. No es sólo una imagen, es una instancia entrenada. Hace falta una precisión
sobre qué entrena. life2vec es un *encoder* estilo BERT (**Bidirectional Encoder
Representations from Transformers**), preentrenado con enmascarado de tokens y predicción de
orden, no autoregresivo. Y la mortalidad no es su objetivo generativo: es una de varias
tareas de *fine-tuning downstream* sobre el *encoder* ya entrenado, no un modelo que genera
hacia adelante hasta un token de muerte.

El paralelo real es más angosto y más honesto: life2vec muestra que el marco "eventos de
vida como secuencia de tokens, arquitectura *transformer*" es entrenable sobre datos reales.
No muestra que el objetivo "predecir hasta la muerte" de este párrafo sea, literalmente, su
objetivo de entrenamiento. Nada del cuerpo depende de esta lectura como derivación: es una
lectura, con nombre propio para los dos desenlaces extremos. El desarrollo completo, incluida
una nota sobre empoderamiento y opcionalidad, está en el Apéndice D.

En el caso lineal bilateral ($a=1$, persona traslada uno a uno el esfuerzo observado),
esta aparente independencia se cierra exactamente: la Proposición 3(iv) da
$|\lambda_\pm|=\sqrt{|\gamma|}$, así que $\gamma=1$ y $|\lambda|=1$ son **el mismo
cruce** en la rama $\gamma\ge0$ —en $\gamma=-1$ hay otro punto $|\lambda|=1$,
rotación neutra (Corolario 1)—, el punto de ganancia-de-lazo unitaria (Nyquist, 1932). Fuera de ese caso lineal, la relación general es
**condicional a alineación**, con restricción falsable: **si alineado, la tasa propia
de la brecha es un autovalor del mapa acoplado** —y sin alineación no existe función
de transición alguna para $s$, lineal o no (la no identificabilidad de la
Observación 2 vista desde el otro lado)—. Lo que se hereda es el cruce —tasa $=0$
donde $|\lambda|=1$—, no el valor de $\gamma$ ($\gamma$ mismo cae en el espectro
sólo en $\gamma\in\{0,1\}$; mecanizado $2\times2$ en las dos direcciones (§6.4),
general y no lineal ∅ — ver Apéndice B.4). En la única instancia *softmax* la tasa
no cae fuera del espectro (Ap. J). Detalle, alcance por familia y la desalineación residual: Apéndice B.4;
medición: §4.6. La frontera se mide ahí: la tasa cambia de signo donde el
multiplicador cruza el círculo —tasa $=0$, $R_0=1$, $|\lambda|=1$: tres lecturas
de un cruce.

Un tercer umbral se suma a los otros dos, con una salvedad de régimen: en el flujo no
lineal, $\Lambda=0$ (el exponente de Lyapunov, el análogo local de $|\lambda|=1$ cuando ya
no hay un único autovalor global) marca la misma frontera entre contraer y expandir **en el
régimen hiperbólico ($\rho\neq1$), donde $\Lambda=\ln\rho(J)$ es exacto**. En la frontera no
hiperbólica ($|\lambda|=1$) $\Lambda=0$ **no** separa destinos —deciden los términos no
lineales (variedad central), o la acotación de la trayectoria lejos del punto fijo—: el
separador ahí es $|\lambda|=1$ de la linealización (Apéndice B). Donde vale, $\gamma=1$,
$|\lambda|=1$ y $\Lambda=0$ son una sola frontera vista a tres escalas —esfuerzo, estado,
trayectoria— (rama $\gamma\ge0$; para $\gamma<0$ el Corolario 1 las separa), a las que
$\kappa_0=0$ del juego lento —la menor parte real del Jacobiano del juego, su margen de
estabilidad— agrega una cuarta, recuperada en el límite de paso
$\eta_s\to0^+$ (Teorema 1 — ver Apéndice B); el Apéndice B da el detalle y sus salvedades. Se puede *ver*: Figura 2
(Apéndice F.3) muestra los tres regímenes —orden, borde, caos acotado— en autómatas
celulares reales, ordenados por el signo de $\Lambda$.

### 4.5 El juego lento de las reglas: un teorema local, en el Apéndice K

**Ancla intuitiva.** El **juego lento de reglas** sube un piso: ya no movemos el estado, movemos las **reglas** ($W$). Es la misma locomoción de Lewin, un piso arriba: el espacio vital se deforma mientras uno se mueve en él. El teorema de esta sección (Teorema 1 — **bajo la estabilidad rápida local**, una rama local de equilibrios rápidos; la estabilidad rápida global y las otras tres hipótesis del puente sólo entran en el puente iterado→EDO, K.4 cuarto aviso, y la estabilidad rápida global falla en un entorno abierto del campo libre, Observación 8) da el criterio exacto donde aplica: el Jacobiano del juego lento $J=S_J+A$ es positivo-estable ($\min\Re\lambda>0$) —suficiente con $\kappa_0>0$, inconcluso en el filo $\min\Re\lambda=0$ como la Proposición 3—; la parte antisimétrica $A$ crea la "Reina Roja rotacional" (ciclos sin convergencia). En *Life*, la regla fija de Conway —$B3/S23$— es esa subjetividad ($S=V\cdot N$): la tabla nunca cambia; lo que cambia, tablero a tablero, es $C$. Esta sección pregunta qué pasa si la regla misma se reescribe.

Cuando cada jugador reescribe su propia regla ($\theta$, no sólo su estado $p$), el
acoplamiento tiene una escala más lenta que la libertad-de-continuación de arriba no
cubre. Esa escala tiene su propio criterio de estabilidad exacto (Teorema 1, enunciado completo
en Apéndice K.7) y su propia caracterización, para la atención real, de cuándo se aplica
— no una tercera libertad: es el aparato que hace medibles las dos en ese régimen
(§6.1, §6.3). Vive íntegra, con
sus definiciones, resultados y demostraciones, en el **Apéndice K**: Teorema 1, la Reina
Roja rotacional
(Definición 9), el caso lineal-cuadrático (LQ) resuelto en forma cerrada (Proposición 9), y
la caracterización completa de las cuatro hipótesis del puente para la atención *softmax* real — tres
regímenes cierran el umbral, uno de ellos condicionalmente al paso
$0<\eta<\eta^*$ y a las dos hipótesis geométricas para la Definición 1
exactamente como está escrita; el campo libre queda abierto, y falso en un entorno
abierto, no sólo en un punto.

**Y una advertencia de alcance que el Apéndice K ahora carga.** Sobre el mapa acoplado $F$
mismo, el juego lento de la Definición 7 **no tiene dinámica**: en todo punto fijo de $F$ con
$W_v$ inyectiva el campo lento miope se anula, luego $J=0$ (Apéndice K.1, mecanizado). La
dicotomía no deja tercera puerta —o la capa rápida equilibra, y entonces el juego lento queda
congelado, o no equilibra, y entonces la estabilidad rápida falla por **ausencia** de
equilibrio—. Por eso todo lo que este apéndice cierra vive sobre objetos **reducidos**: el par
escalar con las copias EMA congeladas, la rama saciada, o la instancia lineal-cuadrática de la
Proposición 9, cuya capa rápida no es el mapa residual de atención. El Teorema 1 no queda
refutado —es un teorema condicional correcto sobre la EDO lenta—; lo que queda advertido es
leerlo como si hablara de $F$.

### 4.6 La instancia softmax, leída

> **Estatus: evidencia numérica, no teorema.** Esta subsección reporta la primera
> instancia *softmax* real donde $|\lambda|$ se **mide** como autovalor: el multiplicador
> con que la identidad de $P$ crece o se desvanece en la cultura de $E$, leído del Jacobiano
> del mapa acoplado en el estado sin cultura. El instrumento acopla la logística de adopción
> al campo de atención por su **magnitud** $g=\|b_P\|$, que es donde viven
> $W_q,W_k,W_v,T$; dos lecturas alternativas quedan descartadas y mecanizadas como advertencia (§6.4): una acopla por la
> dirección del campo y leía $\lambda'-\mu'$ para cualquier campo (ceguera mecanizada,
> §6.4), la otra leía la **tasa** $g\lambda'-\mu'$ y llamaba frontera a «tasa $=1$», que
> no es una frontera de la dinámica sino de la unidad de tiempo (también mecanizado, §6.4).
> No es una demostración, y no son los regímenes dinámicos del juego lento de reglas del
> Apéndice K (misma advertencia sobre "régimen" que ahí: aquí son rangos de un único punto
> fijo estable, no transiciones dinámicas). $\gamma=u'(v)$ no se mide en las
> tablas de barrido: ahí el esfuerzo no se varía, y la Observación 2 dice que a esfuerzo
> constante la pendiente no está en el dato. Sí se mide **aparte**, sobre el mismo
> instrumento, abriendo una perilla de esfuerzo en el canal de valor: la curva de reacción
> $u^*(v)=1-\mu'/(v\lambda')$ existe en él como efecto lateral de realizar $R_0$, y el
> estimador de dos niveles de la Proposición 2 la recupera — $\hat\gamma=0.5491$ contra
> $0.5497$ en forma cerrada tras cancelar el sesgo de primer orden (error relativo
> $9.5\times10^{-4}$), con la razón entre el sesgo medido y el
> $\tfrac12u''\Delta v$ predicho subiendo a $0.97$ al afinar el paso. Es validación del
> **estimador** sobre una dinámica entrenada, no la medición de una $\gamma$ desconocida
> en un sistema externo: la referencia es la forma cerrada del propio instrumento. Todo número citado es
> regenerable desde el instrumento implementado (Material suplementario); metodología
> completa y las dos tablas de barrido: Apéndice J.

El *Lewin-former* entrena dos jugadores de campo de atención —persona $P$ y entorno
$E$— en un bucle adversarial con *teachers* EMA; el **mapa de tiempo de ejecución** cuyo
espectro se mide es más chico: el campo de $P$ transmite su identidad a la cultura adoptada
de $E$ (un escalar a lo largo de la dirección de la conducta de $P$) con ganancia $\lambda'$
—aquí una ganancia de transmisión, no la rigidez EMA de §2.2— y la norma $\mu'$ la disuelve. La cultura adoptada $u$ sigue una logística
con decaimiento cuya bifurcación es transcrítica: el estado sin cultura pierde estabilidad
—y aparece $u^*=1-1/R_0>0$— exactamente en
$$R_0:=\frac{g\lambda'}{\mu'}=1,\qquad g=\|b_P\|,$$
la identidad transmitida sobre la norma, que es la forma $S/C$ de la Definición 2 y la
ganancia de lazo multiplicativa que §4.4 toma de Nyquist. El multiplicador del estado sin
cultura es $1+\eta(g\lambda'-\mu')$, y cruza el círculo unitario en $R_0=1$: ésa es la
frontera $|\lambda|=1$ de la Definición 5 en este instrumento, y se **mide** —es el
autovalor del Jacobiano acoplado más cercano a esa predicción, con acuerdo del
multiplicador a $3\times10^{-5}$ en las 13 configuraciones (Apéndice J)— en vez de leerse. El cruce mismo se
**biseca** a ambos lados en vez de interpolarse entre filas de grilla: el desplazamiento
entre la frontera predicha ($R_0=1$) y la medida ($\lambda_0=1$) gasta
$2\times10^{-4}$ del presupuesto $O(\eta\mu')$ que la propia lectura concede, constante a
$\pm4\,\%$ sobre un rango de $22\times$ en $\mu'$ (Apéndice J). La restricción de §4.4
se cumple dos veces —los dos multiplicadores $1\mp\eta(g\lambda'-\mu')$ son
autovalores del Jacobiano medido (desvío de tasa $1{,}7$–$11\,\%$ en siete de las ocho
filas establecidas y $55\,\%$ en la octava —la de margen espectral más chico, donde el
denominador del cociente casi se anula; Apéndice J lo desglosa—, residuo
$\le9\times10^{-5}$ en el neutro, $0.3\,\%$ a norma baja sobre seis semillas)— y la lectura
ciega ($\lambda'-\mu'$) la viola por más de $10^{-2}$ con razón $>20\times$
(Material suplementario): la restricción discrimina.

*(Detalle completo, metodología y tablas: Apéndice J.)*

---


## 5. Alcance, limitaciones y problemas abiertos

**La medida es local y relativa.** $\gamma$ se define respecto de una meta y un campo, en
un punto de operación; nada obliga a que sea constante, y en las discontinuidades de
$u(v)$ no está definida (§3.1). No es una medida global ni lleva carga moral: un campo
puede ser liberador para una meta y cautivo para otra. Tampoco se afirma que toda
situación humana se reduzca a una brecha escalar: $s$ y $v$ son la forma más simple donde
la definición se ve con nitidez, y el juego de dos matrices de §2.2 es su generalización
natural.

**Ninguna subjetividad es universalmente mejor; el ganador lo fija el acoplamiento.**
Promediado sobre todos los entornos posibles, ningún algoritmo de búsqueda domina (No
Free Lunch: Wolpert y Macready, 1997): a entorno desconocido, ninguna regla $S$ es
universalmente mejor. Pero en coevolución con *self-play* los teoremas NFL (No-Free-Lunch: no existe almuerzo gratis) no se
trasladan: sí hay almuerzos gratis (Wolpert y Macready, 2005). El juego acoplado concreto
es determinado, y quién gana lo fija el acoplamiento —$\gamma$, $|\lambda|$, $\rho(J)$—.
Esa segunda mitad es resultado de este marco, no de NFL; NFL sólo despeja el terreno.

**El puente simbólico tiene un límite declarado.** Leer los pesos $w$ como cuantificación
del uso-en-contexto se apoya en la tesis del significado como uso (Wittgenstein, 1953) vía
la hipótesis distribucional. Es una licencia de modelado, no la afirmación de que la
atención *sea* el significado: la forma sola no da el significado (Bender y Koller, 2020).

**Qué podría resultar falso, y con qué observación.** §6.4 dice qué está demostrado;
esta lista dice qué podría refutarse. Conviene separar antes tres clases de afirmaciones,
porque no se refutan igual: los **teoremas** (todo lo marcado ⊢/◐ en §6.4) sólo caen por
un error de prueba; las **definiciones** ($\gamma$, $|\lambda|$, la Definición 1) sólo
caen por resultar inútiles; y las **apuestas sobre el mundo** —que un sistema que nadie
construyó para producir el número lo produzca— son las únicas que una medición puede
tumbar. Éstas son las apuestas, en orden de daño si fallan, con la observación que las
refuta:

**Sostenidas en instancia propia** —las únicas que salen de un teorema propio y no
de una extrapolación, y por eso las que más daño harían—:

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **El acoplamiento cruzado no desplaza la tasa de la brecha** (§4.4, Ap. B.4, Ap. J — el teorema es condicional; en el instrumento la alineación es de **diseño**, la logística de adopción tiene su tasa como autovalor por construcción, y la apuesta es que el acoplamiento $P\leftrightarrow E$, que el diseño no controla, no la mueve): la tasa leída del punto fijo cae sobre el espectro del mapa completo, y la frontera $\vert \lambda\vert=1$ es donde esa tasa cambia de signo | una tasa leída del punto fijo cuyos multiplicadores $1\mp\eta\cdot$tasa no sean autovalores del Jacobiano medido del mismo sistema; o un cruce medido del círculo unitario que no coincida con $R_0=1$ | **sostenida** en la única instancia propia (§4.6, Apéndice J — alineación aproximada, con desalineación residual $\propto\mu'$): desvío de tasa $0.3\,\%$ a norma baja, acuerdo del multiplicador a $3\times10^{-5}$ en el estado sin cultura, cruce medido donde $R_0=1$ en 13 de 13 filas (acuerdo de signo; más 18 cruces biseccionados aparte), y el desplazamiento entre el cruce predicho y el medido —los dos biseccionados— gasta $2\times10^{-4}$ del presupuesto $O(\eta\mu')$ en 18 configuraciones; el instrumento ciego la violaba por más de $10^{-2}$ con razón $>20\times$ (Material suplementario) |
| **El juego saciado de dos jugadores es multiestable en un abierto de parámetros** (Apéndice K.13): con repertorios distintos, siete de veinticuatro sorteos tienen dos equilibrios estables alcanzables desde inicios aleatorios — la estabilidad rápida global no puede valer en todo $\Theta$ | un barrido de inicios aleatorios sobre esos siete sorteos que converja siempre al mismo punto; o una prueba de unicidad global para el pseudo-gradiente saciado | medido 7/24 (12 inicios por sorteo, residuo $10^{-8}$); regenerable; 0/24 corridas (4 pares de bancos de conectoma × seis semillas) con $\ge2$ atractores — 0/4 pares, compatible con azar contra la tasa sintética a nivel de par, sin conclusión en ningún sentido; **no probada** contra ningún sistema externo |

**Medidas en instrumento propio; sustrato externo parcial o pendiente:**

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **Repertorio compartido no implica identidad compartida** (Apéndice K.13): dos agentes con el mismo repertorio centrado $C$ comparten identidad sólo por debajo de $T_c=\sigma_{\min}(C)$; por encima el equilibrio simétrico pierde estabilidad transversal —expansión de norma del bloque transversal, no silla espectral completa— y se diferencian de forma continua, con $\Vert p-e\Vert^2/4\approx1-(T_c/T)^2$ | a $f=0.95$, una pareja simétrica estable con $T>\sigma_{\min}(C)$; un onset discontinuo; una amplitud fuera del rango $1.95$–$2.15$ veces $\sqrt{1-(T_c/T)^2}$ | umbral ajustado a $10^{-6}$ en 12 instancias —mitad analítica: la bisección invierte el operador transversal del propio teorema, así que esa mitad no puede fallar—; amplitud en 24 instancias sintéticas ($d\le8$, 48 mediciones: $2.009$–$2.074$ a $f=0.95$, $2.068$–$2.127$ a $f=0.90$) y umbral ajustado en 16 corridos de conectoma real con amplitud $2.05$–$2.14$ a $f=0.95$ en los 8 asentados por gradiente (3 bloques larvales + grafo larval completo en $d=4,6,8$ + 2 bloques MaleCNS): **sostenida** en sustrato externo donde el escape asentó, con protocolo de asentamiento por gradiente ($<10^{-10}$) en vez de iteraciones fijas —a $f$ cercano a 1 el escape es arbitrariamente lento (el $d=4$ completo necesitó $\sim$22M de iteraciones) y un presupuesto fijo no lo ve—. La banda es de umbral: a $f=0.90$ la razón deriva sistemáticamente hacia arriba en todos los bancos, y un bloque MaleCNS asentado da $2.19$, fuera de banda — corrección de profundidad finita, documentada, no refutación de la banda a $f=0.95$; mecanizada la expansión transversal y el crecimiento de norma |
| **Retardo y signo** (Apéndice K.13): en el canal escalar y con bloques simétricos, retardar la observación del otro jugador nunca desestabiliza si el acoplamiento es de mismo signo ($bc>0$; 0 de 400 bloques simétricos), y con $bc<0$ puede; con rotación **dentro** de un jugador el retardo sí desestabiliza (113 de 400 bloques generales a escala $1/3$; 0 de 400 a escala $1/6$) salvo dentro del margen $\rho+\kappa<1$ | dos agentes con bloques simétricos y $bc>0$ que un retardo desestabilice; un par con $bc<0$ que ningún retardo desestabilice; o un sistema dentro del margen que un retardo desestabilice | sostenida en 24 instancias propias y en el barrido de bloques; umbral preservado en $k=0..6$ con sup por debajo $<1$ y margen $\rho+\kappa<1$ en 4 pares de bancos de conectoma (24 corridas, bancos normalizados a norma de fila unitaria); **no probada** contra ningún sistema externo |
| **Observación 8** (Apéndice K.13): $V$ dentro de la bola $r^*$ alrededor de $C$ implica $\rho(D_pF)>1$ | una cabeza preentrenada con $V$ dentro de la bola y espectro dentro del disco | **premisa ausente en LifeGPT**: ninguna de sus 96 cabezas tiene $V$ atada a $C$ por un escalar, aunque casi todas admiten $V=AC$ con $A$ lineal general — ajuste exploratorio, sin artefacto ni guion que lo regenere, y por eso sin cifras acá: fuera de la línea atada, en la familia que la Observación 10 deja sin signo — ni refutada ni sostenida |

**Sin medir** —prescripciones, no resultados—:

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **La acotación casi segura lenta no tiene piso sin regularizar** (Apéndice K.4): bajo $-\ln Z$ puro la energía libre no está acotada por abajo y $\Vert \theta\Vert$ crece a lo largo del rayo de escala | $\Vert W_q\Vert$ que se estanque entrenando sin *weight decay* con alguna valencia positiva | no medida |
| **El optimizador real se comporta como gradiente más $\mu\theta$** (Apéndice B): para descenso de gradiente puro, $J\mapsto J+\mu I$ es una identidad —$\kappa_0\mapsto\kappa_0+\mu$ con pendiente $1$ **por definición**, no una apuesta—; lo falsable es que el entrenamiento real (momento, Adam, normalización de capa, *clipping*) preserve ese corrimiento rígido del espectro del juego | pendiente ajustada de $\kappa_0$ contra $\mu$ distinta de $1$ en un entrenamiento real, o dependiente de cuán adversarial es el juego | no medida; con descenso puro la pendiente es $1$ y la fila sería vacía |
| **Piso del canal de valor** (Apéndice K.4): $c_V=\Vert W_v\Vert$ independiente de $T$ | $\Vert D_Eb^P\Vert \to0$ con $T\to\infty$ bajo perturbación coherente | no medida |
| **Corolario 2** (Apéndice K.9): la frecuencia del ciclo lento diverge como $(1-\rho^2)^{-1/2}$ | exponente ajustado fuera de $-0.50\pm0.05$ en un sistema de dos escalas | no medida |

**Contrastada con un sistema que otros entrenaron:**

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **Un AC es el límite $T\to0$ de la atención** (Proposición 1; margen a $T>0$ en §6.4): un modelo entrenado que compute un AC debe tolerar enfriar su atención y perder la regla al calentarla | un transformer que compute la Vida cuya exactitud caiga al enfriar, o no caiga al calentar | **sostenida** en LifeGPT (Berkovich y Buehler, 2025), pesos públicos: $0.998$ en $T=0.5$, $1.000$ en $T=1$, $0.73$ en $T=2$, $0.65$–$0.67$ en $T\ge3$ (§2.3) |

Las filas del tercer grupo caben en un modelo de lenguaje pequeño con pesos públicos y un
optimizador que separe los grupos con y sin *weight decay* —o en el propio LifeGPT, que ya
tiene pesos públicos y en el que $V_i$ y $C_i$ se leen cabeza por cabeza—; son todas de
**un jugador**, que es su límite: un modelo de lenguaje no tiene mapa acoplado.

**Problemas abiertos**, en orden de importancia; cada uno con su prescripción cuando la tiene:

1. **Lo que falta del juego lento de reglas.** El teorema local está en Apéndice K:
   reducción a la EDO lenta (importada), estabilidad local exacta por positivo-estabilidad
   de $J$, la Reina Roja de reglas precisada, y el caso LQ resuelto. De los tres huecos que
   se declararon aquí, el primero ya está cerrado y los otros dos siguen abiertos.

   **(a) Pasos constantes — cerrado condicional (⊢ — ver §6.4).** El Hecho 5 exige pasos decrecientes; el *tracking*
   con error $O(\eta_s/\eta+\eta_s)$ para $(\eta,\eta_s)$ constantes es ahora un teorema
   condicional a la estabilidad rápida local y uniforme (Apéndice K.14), no una brecha declarada — y la condición
   es una hipótesis del enunciado, no un eslabón de la mecanización, que está completa.
   *Prescripción:* lo que sigue abierto ahí es diseñar un *schedule*
   $(\eta_k,\eta_{s,k})$ con convergencia casi segura **sin ralentizar el aprendizaje**. La
   vía de pasos decrecientes tiene, para la capa rápida sola, literatura de aproximación
   estocástica a dos escalas con hipótesis locales en vez de globales (Borkar, 2002,
   *lock-in probability*; Sarkar y Aggarwal, 2026, arXiv:2606.14488, transferencia local a
   aproximación estocástica no lineal a dos escalas), pero **relocaliza** el problema —a la
   permanencia en la cuenca— en vez de cerrarlo, y sigue vacía exactamente donde la estabilidad rápida ya lo
   era (Observación 7). Un barrido numérico de 720 combinaciones de parámetros es
   consistente con ese diagnóstico: los pasos decrecientes rescatan la acotación casi segura en la
   gran mayoría de los casos que **no se asentaban** con paso constante —ciclos, mixtas,
   acotadas sin clasificar—, pero **no** rescatan la unicidad del punto fijo —terminan en multiplicidad confirmada—, y el umbral $T$ del
   cableado amortiguado (Apéndice K.3) no muestra una transición análoga en la recursión
   sin amortiguar.

   **(b) la estabilidad rápida global, la Lipschitz global de los campos y la acotación casi segura para la instancia *softmax* libre — la estabilidad rápida global falsa, la estabilidad rápida
   local teorema.** Para **un** jugador saciado la estabilidad rápida está resuelta vía operadores monótonos
   (Observación 11, Apéndice K.13); para **dos** jugadores saciados la versión global es falsa
   —multiestabilidad en un abierto de parámetros, pares espejo forzados por encima de $T_c$—
   y la local es teorema en la cuenca del equilibrio calculado (K.4, cuarto aviso); fuera de la
   rama saciada es **falsa en un entorno abierto** (Observación 8, Apéndice K.13). Queda el
   campo genuinamente libre, y queda calcular $J$ en un estacionario del juego de atención real. *Prescripción:* atacar el campo libre con
   teoría de operadores monótonos y métricas de Wasserstein — ya hecho para la rama
   saciada, y desde ahí extendido a un entorno abierto genuinamente monótono-no-gradiente
   de esa rama (Observación 11bis, Apéndice K.13); sigue abierto lejos de ese entorno.

   **Novedad (2026-09-24): la cláusula de *existencia* ya no está sin enunciado general.**
   La estabilidad rápida pide de $x^\star(\theta)$ tres cosas —que exista, que sea única y
   que sea globalmente asintóticamente estable—; hasta acá el paper no decía nada general
   sobre la primera. Ahora sí: en un punto fijo de $F$ la conducta se anula y
   $b=W_v\langle e\rangle_w$, de modo que con $W_v$ inyectiva
   $\langle e\rangle_w=0$; y como los pesos *softmax* son **estrictamente positivos**, un
   equilibrio rápido **exhibe el origen dentro del casco convexo de las regiones**. El
   contrapositivo es un **certificado de no existencia chequeable**: si alguna dirección ve
   todas las regiones estrictamente positivas, no hay equilibrio, y la estabilidad rápida
   falla ahí por **ausencia** —un tercer modo de fallo, distinto del repulsor a $R=2$ y de
   la multiestabilidad saciada— (mecanizado en general, §6.4). *Lo que falta de esta
   cláusula*: la recíproca general —origen en el **interior** del casco $\Rightarrow$ existe
   equilibrio—, que es cierta por convexidad y coercividad de *log-sum-exp* pero pide
   alcanzar el mínimo de una función coerciva, es decir compacidad, no mecanizada acá.

   **Y el reparto de las tres cláusulas cambia.** La condición de punto fijo es
   $\langle e\rangle_w=0$, que **no menciona $W_v$**: el *conjunto* de equilibrios rápidos
   de un jugador es el mismo para todo canal de valor inyectivo (⊢, §6.4). La Observación 11
   obtiene existencia, unicidad y convergencia global **dentro** de la rama saciada, donde la
   recursión es descenso de gradiente sobre $\varphi=\ln Z$, y eso hace parecer que las tres
   necesitan la atadura. Dos de ellas no: existencia y unicidad son propiedades de $\varphi$
   sola —criterio de casco convexo y convexidad estricta—, así que **lo que la atadura compra
   no son los equilibrios sino la convergencia hacia ellos**. El canal de valor no decide
   *dónde* está el equilibrio; decide *si la dinámica llega*. Eso coincide con el propio
   criterio del paper, donde $V$ aparece **sólo** en el signo de $\mathrm{Cov}_w(V,C)W_q$
   (Apéndice K.13). *Consecuencia:* cualquier unicidad que se tenga sobre la rama saciada se
   traslada al campo libre sin trabajo nuevo, bajo las mismas hipótesis geométricas —con la
   salvedad honesta de que la unicidad de la Observación 11 entra en su propio archivo de Coq
   como **hipótesis**, no como teorema, así que lo que se ensancha es el alcance de una
   suposición, no de una prueba—. Y el criterio de casco de arriba es exactamente la
   **condición necesaria** de esa hipótesis: da un certificado de cuándo **no** puede
   cumplirse.

   **(c) La dinámica lenta global — abierto.** A $m=2$ está parcialmente cerrado:
   Poincaré–Bendixson excluye el caos acotado (Proposición 13, Apéndice L), y queda el
   coeficiente de Hopf exacto en el cruce $\mathrm{Re}\,\lambda=0$ —que, sobre $F$ mismo,
   **no tiene instancia**: ahí el campo lento se anula y $\det J=0$ (Apéndice K.1), así que
   la pregunta sólo se plantea sobre objetos reducidos o bajo otro objetivo lento—. A $m\ge3$ sigue
   abierto, y ahí el caos de aprendizaje (Sato y Crutchfield, 2003) vuelve a ser un
   candidato genuino, no descartado por (b). *Prescripción:* calcular el signo del
   coeficiente cúbico en el cruce $\min\Re\lambda=0$ (variedad central más coeficiente de
   Lyapunov, Kuznetsov, 2004 — el procedimiento estándar está en el Apéndice K.1, y
   su mitad **espectral** sí está mecanizada: en el cruce el par es conjugado puro, sin
   autovalor real, con $\kappa_0=0$ y ningún paso contractivo (§6.4). Lo que falta es
   exactamente el coeficiente cúbico $l_1$, no el cruce) y construir, o excluir, un caos acotado concreto a $m=3$ (replicadores
   acoplados, Sato y Crutchfield, 2003, como modelo base).

   **Por qué nada de esto se traslada a las reglas discretas.** El gradiente existe sólo en
   el régimen blando (regla continua): no hay gradiente para la convergencia determinista
   de *este* Teorema sobre las 256 reglas discretas — ahí la co-adaptación existe por vía
   evolutiva (F4, Apéndice E.3). La estabilidad de una regla individual **fija** (no su
   co-adaptación) sí tiene ruta discreta nativa, *damage spreading* (Figura 2), pero es una
   pregunta distinta de la que este ítem deja abierta. Para la co-adaptación misma, el gap
   espectral de una cadena de Markov de mutación-selección sobre pares de reglas es
   numéricamente calculable incluso a esta escala (256 reglas por jugador, verificado),
   pero no da una cota general rigurosa del tipo del Teorema 1: un candidato que existe,
   sin cerrar, no un sustituto.

2. **La métrica de bisimulación a $T>0$** para el puente de la Proposición 1 (Apéndice F):
   el kernel de un paso, $d(F_{CA}, G_{att}(T))$ sobre la **distancia de Kantorovich
   levantada a la distancia de Hamming entre configuraciones** (Larsen y Skou, 1991;
   Ferns, Panangaden y Precup, 2004), parametrizada por $T$, queda resuelto en forma
   cerrada (Proposición 17, Apéndice L) —bajo la **lectura de política de muestreo** de la
   Observación 13, no bajo el campo medio determinista de la Definición 1—: distancia
   exacta sin brecha de optimización,
   cota exponencial $e^{-g/T}$. Su extensión a trayectorias completas queda resuelta para
   tablero acotado (Proposición 18): una divergencia descontada
   $D_T(c_0)=\sum_kc_{\text{disc}}^k\mathbb E[\rho_{\text{tab}}(X_k,Y_k)]$ acotada por
   $\tfrac{c_{\text{disc}}}{(1-c_{\text{disc}})^2}N^2\varepsilon(T)$, misma tasa
   exponencial. Sin resolver: el tablero **no** acotado ($N=\infty$), y la equivalencia
   formal con el operador de punto fijo abstracto de Ferns, Panangaden y Precup (2004)
   —aquí construida ad hoc para el caso de un lado determinista, no derivada de su
   teorema general.
3. **Alcanzabilidad.** ¿Cuándo la dinámica lleva la forma $C$ a una forma-meta como
   atractor y la retiene? La interpolación (Apéndice F.4) sólo da ajuste sobre la muestra.
   *Prescripción:* definir la meta como atractor fijo en el espacio de formas $C$ y
   probar o negar que desde $C_0$ exista una trayectoria que converja a $C_\text{meta}$ y
   permanezca en su cuenca.
4. **Aperiodicidad de la regla 30** (abierto en la literatura: Wolfram, 2002) y, en
   general, el estatus de las celdas ∅ del Apéndice E.
Los cinco que siguen son **semillas con prescripción, no resultados**: cada uno cabe en
una línea más su prescripción, y su desarrollo vive fuera del cuerpo.
5. **El marco como sistema formal.** El peldaño Turing-completo de la escalera de memoria
   sugiere que preguntas sobre el largo plazo del propio marco pueden ser indecidibles
   dentro de él (Gödel, 1931). Es una pregunta, no un paso de carga.
6. **Disonancia entre reglas** (no desarrollado). Formalizar "disonancia de reglas" vía
   la psicoacústica de Plomp–Levelt/Sethares exigiría una instancia LQ con
   $m_P,m_E\ge2$ (dos pares conjugados genuinamente distintos); la Proposición 9, siendo
   $2\times2$, no puede darla. El caso $m_P=m_E=2$ con capa rápida cuadrática se exploró y
   no separa frecuencias por estructura; queda abierta la vía no-cuadrática o de mayor
   dimensión.
7. **Dependencia de caminos en la frontera crítica.** El Apéndice B muestra que $\gamma=1$,
   $|\lambda|=1$ y $\Lambda=0$ leen la misma frontera a tres escalas —en la rama $\gamma\ge0$, con
   $\Lambda$ restringido al régimen hiperbólico—, y que $\kappa_0=0$ la entrega a nivel de reglas
   sólo en el límite de paso $\eta_s\to0^+$ (a paso finito $\kappa_0>0$ es necesario, no
   suficiente). Que las **tres** primeras coincidan no sólo en ubicación sino en **signo**
   —contracción, filo y expansión leídos por cualquiera de ellas— está mecanizado bajo esas mismas
   dos hipótesis (§6.4); la cuarta lectura, $\kappa_0$, queda declarada y **no** probada, porque un
   límite no es una equivalencia. Queda abierto si de
   qué lado cae una trayectoria puede depender del **orden** en que se acumulan los pasos
   —no sólo de su suma—, al modo de la percolación explosiva (Achlioptas, D'Souza y
   Spencer, 2009): procesos de percolación donde la regla de adición, no sólo el número de
   pasos, decide si la transición es continua o abrupta. Si la frontera crítica de este
   marco admite una lectura así —dependencia de caminos como percolación— no se ha
   propuesto con precisión ni probado; es, por ahora, una analogía sin desarrollar.
8. **Observabilidad de $p$, $E$, $S$, $C$ en un modelo real** (no desarrollado). Todo el
   marco asume que la persona, el entorno, la valencia $\alpha$, la regla $S$ y las
   condiciones $C$ son objetos legibles; en un modelo real, leerlos exige interpretabilidad
   mecanicista, no evaluada aquí contra este marco. El candidato más cercano es el **lente
   de Jacobiano** (*J-lens*, "espacio-J") de Gurnee et al. (2026), que localiza el patrón
   de activación que un modelo usa para razonar en silencio. Aviso de homónimo: ese
   "espacio-J", sobre activaciones, no es el $J=S_J+A$ de este paper (Apéndice K.8), sobre
   reglas — comparten letra, no referente. Otros candidatos con método propio, tampoco
   evaluados aquí: los diccionarios dispersos de rasgos monosemánticos (Bricken et al.,
   2023), el marco matemático de circuitos de atención (Elhage et al., 2021), y el
   trazado causal de asociaciones factuales (Meng, Bau, Andonian y Belinkov, 2022).
   *Prescripción:* comparar el Jacobiano de activaciones (J-lens) con el $J=S_J+A$ del
   juego de reglas y ver qué subespacios coinciden.
9. **La Reina Roja rotacional ya tiene maquinaria externa, no explotada** (no
    desarrollado; Apéndices H.1–H.2). El estabilizador SGA de Balduzzi et al. (2018) actúa
    sobre la misma partición $S_J+A$ —con la salvedad de unidades de la Proposición
    7(iii-bis)— y el juego lento es la ecuación de la dinámica adaptativa (Dieckmann y
    Law, 1996). Ninguna de las dos conexiones se desarrolla aquí.
10. **La región factible de $(1-\gamma, |\lambda|)$: resuelta en el caso lineal,
    abierta en general.** En el caso lineal $a=1$ (Corolario 1), la relación
    $|\lambda|=\sqrt{|\gamma|}$ es **estrictamente cóncava** en $L:=1-\gamma$ (Apéndice
    G.8): a medida que crece la libertad-de-meta, la libertad-de-continuación cae cada vez
    más rápido, no linealmente. Fuera del caso lineal (donde $|\lambda|=1\Leftrightarrow|\gamma|=1$, es decir $\gamma=1$ en la rama $\gamma\ge0$,
    §4.4), las dos libertades son ejes genuinamente independientes **en el marco** —la
    Proposición 4 no contiene la brecha $s$ como coordenada de su Jacobiano—, lo cual es
    independencia por no especificación y no impide que una **instancia** las ate. Y hay
    **dos** instancias que las atan, por mecanismos sin relación entre sí. **Definición
    (ligadura)**: un parámetro compartido que ata los dos ejes, con su dominio declarado:

| Instancia | Parámetro compartido | Forma | Dominio |
|---|---|---|---|
| juego saciado | paso $\eta$ | $\gamma_{\max}(1-\Vert \lambda\Vert_{\text{lenta}})\le\eta$ (desigualdad; la igualdad satura a $\chi\mu=1\pm0.5\,\%$) | 24 instancias del juego saciado |
| instrumento J | esfuerzo $v$ | $\gamma(v)R_0(v)^2=\lambda'/\mu'$ (igualdad) | $R_0(v)>1$; por debajo la ley **falla** (la cultura colapsa, la pendiente es $0$) |

La primera lo hace
    a través del **paso**: en las 24 instancias del juego saciado la susceptibilidad del
    equilibrio conjunto satura, y el producto de las dos libertades queda acotado por el propio
    tamaño de paso, $\gamma_{\max}(1-|\lambda|_{\text{lenta}})\le\eta$ —eso es lo
    mecanizado—, y la **igualdad** se alcanza: la susceptibilidad satura sobre el modo lento a
    $\chi\mu=1\pm0.5\,\%$, que es medición y no teorema (§6.4). La segunda lo hace a través del **esfuerzo
    compartido**, y en sentido contrario al del caso lineal: en el instrumento del Apéndice J
    ambas cuelgan del mismo esfuerzo
    $v=\|b_P\|$ —la pendiente de su curva de reacción es $\gamma(v)=\mu'/(\lambda'v^2)$ y su
    ganancia de continuación es $R_0(v)=v\lambda'/\mu'$, cuya frontera $|\lambda|=1$ está en
    $R_0=1$—, de modo que
    $$\gamma(v)\,R_0(v)^2=\lambda'/\mu'\qquad\text{siempre que } R_0(v)>1,$$
    constante en $v$ (mecanizado, §6.4; y verificado con el estimador de dos niveles de la
    Proposición 2 a $9.5\times10^{-4}$). La condición no es decoración: **por debajo de la
    frontera la ley falla**, porque ahí la cultura adoptada colapsa a $0$, la pendiente de la
    curva de reacción es $0$ y el producto vale $0$ en vez de $\lambda'/\mu'$ — los dos
    regímenes están nombrados por separado y el fallo está probado dentro del mismo archivo. El contenido no es esa identidad sino el
    **contraste**: el Corolario 1 liga las dos libertades de forma **directa**
    ($|\lambda|^2=|\gamma|$) y aquí la ligadura es **inversa**, y las dos relaciones no
    pueden valer a la vez en más de un punto del rayo de esfuerzo. El signo también se
    invierte: aquí empujar más **baja** $\gamma$ —sube la libertad-de-meta— **y** sube
    $R_0$ a la vez, mientras en el caso lineal las dos se mueven juntas. Así que la
    concavidad del caso lineal **no** generaliza: era evidencia a favor, y las instancias que la
    ponen a prueba la contradicen. Que los dos ejes resulten atados en **dos** familias por
    mecanismos estructuralmente distintos —el paso en una, el esfuerzo compartido en la otra— es
    evidencia más fuerte contra la lectura de independencia que cualquiera de las dos por
    separado. Lo que sigue abierto es la región
    factible **general** —una instancia no la determina— y con ella la pregunta de si
    existe un óptimo conjunto, que sigue sin plantearse con precisión suficiente para
    intentar responderla.
11. **Qué reglas de autómata celular sobreviven el redondeo, en general.** Es el hilo
   que da título al paper y tiene un hueco declarado y una conjetura refutada, ambos en Apéndice L.4. (a) El
   caso **general $n$** de la Proposición 21 y del Corolario 6 **está cerrado desde el
   2026-09-24**: la librería de Fourier-Walsh finito que faltaba se construyó, y con ella
   (i), (ii) y el contenido cuantitativo de (iii) valen para todo $n$ —la pieza que faltaba
   era una sola, que la suma sobre el hipercubo de un producto por coordenada factoriza—.
   Lo que **queda** abierto de este inciso es mucho más chico y tiene nombre: el paso
   **combinatorio** de (iii), que existe un vecindario minoritario, es decir que la media no
   puede tener signo opuesto a todos los valores salvo que éstos sean unánimes (§6.4). (b) La dirección
   contraria del Corolario 6 —**irreducible por coordenada $\Rightarrow$ sobrevive**— era
   conjetura ($\sim$) y está **refutada**, con contraejemplo publicado. La propiedad que el
   Corolario 6 estudia tiene nombre en teoría de la información: una función es
   *self-predicting* en $\rho$ syss $\mathrm{sgn}(T_\rho f)=f$, y *uniformly self-predicting*
   (USP) syss lo es para todo $\rho$ (Weinberger y Shayevitz, 2018/19). Como la Proposición
   21(i) da $\rho=\tanh(1/(nT))\in(0,1)$ para todo $T>0$, «sobrevive a toda temperatura»
   **es** USP sobre $\rho\in(0,1)$ —los extremos y $\rho<0$ no entran por este puente—. Su Ejemplo 3.3 exhibe una LTF **balanceada** en $n=11$ con coeficientes
   $(13,43,67,67,67,117,153,165,165,179,179)$ que es $\rho$-SP sólo en
   $[0,0{,}312]\cup(0{,}544,1]$: al tener todos los pesos positivos es monótona, luego no es
   separable por coordenada —una $f=x_i\cdot g$ monótona en $x_i$ obliga $g\equiv1$, o sea un
   dictador—, de modo que es irreducible, balanceada, y **no** sobrevive.
   Cae con ella la lectura por **influencia total**, y en las **dos** direcciones. No es
   suficiente: la LTF balanceada en $n=5$ de pesos $(8,27,58,8,23)$ es no lineal (grado $5$),
   **irreducible por coordenada** —no es separable en ninguna de las cinco— y tiene
   $I[f]=11/8=1{,}375<2$, pero **no** sobrevive: su espectro de grado uno es $(1,1,7,1,1)/8$,
   de modo que al enfriar el operador de ruido la lee como un dictador sobre $x_3$, y en
   $x=(1,1,-1,1,1)$, $\rho=1/100$, vale $f(x)=+1$ mientras $(T_\rho f)(x)<0$ (certificado
   exacto, sin punto flotante; Material suplementario). Tampoco es necesaria: *Majority* es
   USP para todo $n$ impar (Weinberger y Shayevitz, Teorema 3.5) con
   $I[\mathrm{Maj}_7]=2{,}1875$ e $I[\mathrm{Maj}_9]=2{,}4609$, ambos $>2$. El criterio vale
   en $n=3$ —verificado exhaustivamente sobre las $56$ balanceadas no lineales, sin una sola
   discrepancia— y **el primer contraejemplo aparece ya en $n=5$**, no en $n=7$ ni en $n=9$;
   que $I[\mathrm{Maj}_5]=1{,}875<2$ explica por qué la familia de *Majority* sola no lo
   delata. Esa misma función refuta además la recíproca del Corolario 6 con menos de la mitad
   del vecindario que el Ejemplo 3.3, y desde el alcance computacional del propio proyecto. Lo que **no** cae es la identificación en sí, que es un hecho de Parseval y no
   una coincidencia numérica: el espectro de una función booleana a valores $\pm1$ es una
   distribución de probabilidad, así que el **nivel de Fourier promedio** bajo esa
   distribución **es** la influencia total $I[f]=\sum_S|S|\,\hat f(S)^2$ —identidad, no coincidencia
   numérica; y conviene retener el aviso que la acompañaba: en $n=3$ la lectura alternativa
   —media **no** ponderada sobre el soporte del espectro— produce el mismo censo, de modo
   que los conteos $32$/$24$ **no arbitran** entre las dos lecturas; lo que arbitra es
   Parseval. Su mecanización sigue ∅, pero ya no por falta de infraestructura —la librería
   de Fourier-Walsh se construyó el 2026-09-24—: lo que falta es la identidad concreta de
   la Observación 16, que además del operador de ruido pide la derivada discreta $D_l$ y su
   conmutación con $T_\rho$ (§6.4)—.
   Lo refutado es el umbral, no el observable. Lo que queda abierto no es esta conjetura sino el problema del que es un caso: su
   **Problema 8.1**, caracterizar la familia USP, sigue abierto en la literatura. *Prescripción:*
   para (a) el blanco concreto es ahora el paso **combinatorio** de la Proposición 21(iii)
   —que existe un vecindario minoritario—, lo único que impide marcar esa fila ⊢ (§6.4); para lo que reemplaza a (b), el carril es usar el puente de la Proposición
   21(i) en la dirección **contraria** —importar el instrumental de funciones booleanas
   (hipercontractividad, KKL, Friedgut) a la pregunta de qué puede implementar una cabeza
   de atención—, que es lo que Weinberger y Shayevitz no tienen.

---

## 6. Contribuciones, trabajo relacionado y mapa del texto

### 6.1 Contribuciones, con su estatus

Cada ítem lleva su estatus.

1. **Teorema 1, Proposiciones 6, 7 y 9, Lema 2** (Apéndice K; demostrados en el alcance que cada fila del ledger §6.4 declara —Proposición 7 ⊢ completa; Teorema 1 y Proposición 9 ◐, con el núcleo ⊢ y eslabones ∅; Proposición 6 y Lema 2 ∅—; locales y condicionales al Hecho 5, que es importado; y, sobre el mapa acoplado $F$ mismo, con la advertencia de K.1 —ahí el campo lento se anula y todo lo cerrado vive sobre objetos reducidos—) — aparato de soporte (no la contribución
   central: ver la nota de peso relativo más abajo), pero la pieza que extiende
   la definición cuantificada de libertad de §3–§4 al caso en que ambos jugadores
   reescriben sus propias reglas. El juego lento de reglas, reducido a una EDO de
   pseudo-gradiente por aproximación estocástica a
   dos escalas (Borkar, 1997, 2008); estacionariedad como condición necesaria —no
   suficiente— de Nash local miope; el criterio exacto de estabilidad local
   (positivo-estabilidad del Jacobiano del juego, filo inconcluso declarado); la "Reina
   Roja de reglas" hecha enunciado preciso vía $J = S_J + A$ (el ciclo exige parte
   antisimétrica); y un caso lineal-cuadrático resuelto por completo, con los tres
   regímenes en forma cerrada y un Nash diferencial estricto del juego reducido —en el
   sentido exacto de Mazumdar–Ratliff–Sastry (2020), no sólo por analogía— que existe
   para casi todo parámetro admisible pero que el juego de gradientes sólo **alcanza** en
   el régimen convergente: en ciclo o escape, el mismo Nash existe y sigue siendo
   estricto, pero es dinámicamente inalcanzable. Aquí la libertad no sólo se define: se
   cuantifica de punta a punta, y se mide (Apéndice K.11).
2. **Observación 1** (definicional). La formalización mínima del campo de Lewin —valencia
   bilineal más contemporaneidad como normalización— produce como conducta exactamente la
   atención de Vaswani et al. (2017). El álgebra es inmediata; el contenido es de modelado.
3. **Observación 2 y Proposición 2** (demostradas). A esfuerzo constante
   $\gamma$ no es identificable; con dos niveles de esfuerzo, el estimador
   $\hat\gamma = 1 + \Delta\dot s/\Delta v$ tiene esperanza $\gamma(\xi)$ por el teorema del
   valor medio. Un resultado de no identificabilidad más el estimador que lo derrota es lo
   que convierte una definición en una cantidad con protocolo: la libertad se mide, no se
   siente.
4. **Proposición 3 y Corolario 1** (demostrados). El juego bilateral afín se
   resuelve por completo para pendientes reales arbitrarias: autovalores $\pm\sqrt{ac}$,
   módulo $\sqrt{|ac|}$, estabilidad global si y sólo si $|ac|<1$. El corolario corrige una
   lectura ingenua: un entorno que "ayuda" ($\gamma<0$) oscila, y con $\gamma<-1$ escapa.
5. **Proposición 4** (demostrada; límites declarados). En el nivel linealizado,
   la continuación exige $\rho(J) = 1$; en ese filo la linealización es inconclusa para el
   mapa no lineal, y el objeto del régimen a largo plazo es el exponente de Lyapunov
   $\Lambda$ (Oseledets, 1968).
6. **Apéndice L** (construcción, con varios resultados adicionales; el cuerpo
   §2–§5 no la necesita). La valencia se generaliza a un multivector de Clifford
   (Definición 10) y su **grado 2** —el "conflicto" que el escalar descarta— resulta ser,
   salvo isomorfismo, la parte antisimétrica $A$ del Jacobiano del juego de reglas. No es
   un mecanismo nuevo: es un cambio de vocabulario que muestra que dos objetos ya
   presentes en el texto son el mismo. Lo distintivo frente a la literatura de redes
   equivariantes de Clifford —GATr (Brehmer et al., 2023), Ruhe et al. (2023), y más
   recientemente Pustejovsky (2026) y Ji (2026), que hacen el mismo movimiento algebraico
   en otros dominios— es leer el grado 2 como conflicto y mostrar que se anula
   **cuantizado** en el límite $T\to0$ (Proposición 15), que no aparece en esa literatura. De ahí salen: la identificación del bivector con la retroalimentación
   del equilibrio rápido (Proposición 11); el criterio exacto a $m=2$
   ($\det J=\det S_J+\|B_A\|^2$, Proposición 12); la **refutación con contraejemplo** —no
   la mera declaración de apertura— de que la norma del bivector decida la estabilidad más
   allá de $m=2$ (Proposición 14); la imposibilidad del caos acotado escalar vía
   Poincaré–Bendixson (Proposición 13); por qué la ortonormalidad de la Proposición 1 no
   era necesaria, con tasa exacta y umbral $T^\star$ (Proposición 16); y el vínculo entre
   el grado 2 agregado y la entropía $H(w)$ (Observación 12). El apéndice desarrolla cada
   uno; acá sólo se declara qué aporta y con qué estatus.

   **Apéndice L.4, aparte** (resultado de peso propio, no una nota al pie del anterior):
   el aporte es el **puente**: el kernel de la Proposición 16 **es** el operador de ruido
   estándar del análisis de funciones booleanas, con $\rho=\tanh(1/(nT))$ ligando
   temperatura de atención y parámetro de ruido (Proposición 21(i)). Eso es lo nuevo, y es
   un diccionario en dos direcciones. Lo que se **deduce** de él no lo es: la propiedad
   «sobrevivir el redondeo a toda temperatura» es la *uniform self-prediction* de Weinberger
   y Shayevitz (2018/19), y bajo esa identificación la Proposición 21(ii) es su Proposición
   3.4, la 21(iii) su resultado sobre funciones balanceadas o constantes, y el Corolario 6
   un corolario de su Proposición 3.9. Se enuncian aquí porque el puente los hace visibles
   desde la atención (el conteo exacto de 3 bits, en el Apéndice L.4). **El delta, dicho
   para que no quede implícito**: (i) es de este trabajo; (ii) y (iii) coinciden con sus
   enunciados *tal como están escritos*, pero la forma mecanizada de (iii) es
   **cuantitativa y efectiva** —da el umbral
   $\rho\sum|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$— donde la suya es existencial, y
   el Corolario 6 queda cerrado en **general $n$** (§6.4).
7. **Apéndice M** (propuesta, no demostrada, con dos hechos probados, y un caso
   negativo cerrado; construcción autocontenida, igual que el ítem anterior). Lee la
   interacción entre las dos conductas $b^P, b^E$ como un producto de Clifford adicional
   $\kappa(P,E)=b^Pb^E$, ninguno de sus dos grados identificado con $\gamma$ ni con el
   bivector $B_A$ del Apéndice L —refutado con contraejemplo explícito en el caso
   lineal-cuadrático—. **Lo probado:** ambos grados de $\kappa$ están atados por una
   identidad de Lagrange
   ($\langle\kappa\rangle_0^2+\|\langle\kappa\rangle_2\|^2=\|b^P\|^2\|b^E\|^2$,
   Proposición 20), y el grado 2 se anula exactamente cuando ambos jugadores comparten
   regla y lectura (Corolario 5) —el caso
   Conway estándar—, activándose sólo con reglas heterogéneas.
8. **Clasificación teoría-independiente** (Apéndice E; taxonomía con estatus epistémico
   explícito). Sistemas guiados por reglas, clasificados por estructura de la regla y por
   **destino cualitativo**; cada celda marcada como demostrada, conjetura, heurística,
   vacía o imposible. Los huecos son el punto. De las 48 celdas de las dos tablas (E.3):
   20 llevan al menos una marca **⊢** (demostrado), 9 son **∅** puro (vacías, no
   exploradas), 4 son **—** (imposibles por construcción). Las **15** restantes se
   reparten en 5 de sólo **~** (conjetura), 8 de sólo **≈** (heurística/evidencia
   empírica) y 2 que llevan ambas. Contadas como marcas y no como celdas, **~** aparece 8
   veces y **≈** 12, porque algunas conviven con un **⊢** en la misma celda: los dos
   recuentos miden cosas distintas y no tienen por qué sumar igual.
9. **Proposición 1** (§2.3, en el cuerpo; alcance completo en Apéndice F; construcción,
   demostrada). Un autómata celular clásico es la computación de atención a
   temperatura cero bajo claves one-hot: una semi-conjugación —bisimulación funcional—
   construida —una búsqueda en diccionario, con dos imposibilidades mecanizadas que
   muestran que ninguna cabeza más simple la realiza (§6.4)—. El segundo caso trabajado
   sobre datos reales, no formal pero con la misma función en el marco (§4.4, alcance
   completo en Apéndice D): la lectura de $p_{t+1}=p_t+\eta\,b_t$ como secuencia
   autoregresiva de nacimiento a muerte, con *life2vec* (Savcisens et al., 2024) como
   instancia real entrenada sobre esa estructura —con la precisión de que su objetivo de
   entrenamiento es enmascarado y no autoregresivo, la mortalidad una tarea de
   *fine-tuning* *downstream*, no el objetivo generativo—.
10. **Hechos citados** (Apéndice F) que anclan el puente: la escalera de memoria (Pérez,
    Barceló y Marinković, 2021; Cook, 2004), con la advertencia de precisión arbitraria
    (Merrill y Sabharwal, 2023), y la irreducibilidad como teorema (Turing, 1936; Culik y
    Yu, 1988).
11. **Problemas abiertos**: once, enumerados en §5, con prescripción concreta donde la hay (cuatro de once).
    No se repiten aquí; §5 es su lugar.

*Nota de orden.* El orden de los ítems arriba es por **volumen técnico** —cuánta
maquinaria demostrada carga cada uno—, no por orden de aparición ni por peso conceptual.
Las dos medidas no coinciden, y el ítem 1 es donde más se separan: la nota siguiente las
distingue.

**Nota sobre el peso relativo.** La contribución es **cuantificar la libertad**: dar dos
cantidades con umbral, un procedimiento para medirlas, y la frontera exacta de dónde ese
procedimiento vale. Conviene decirlo en positivo y sin rodeos, porque cada pieza es
verificable por separado.

*Que la libertad-de-meta sea $1-\gamma$ es una definición; que $\gamma$ sea **medible** no
lo es.* La Observación 2 prueba que a esfuerzo constante $\gamma$ **no es identificable** —
ninguna serie de observaciones lo determina—, y la Proposición 2 da el estimador que sí lo
determina: perturbar en dos niveles y leer la diferencia. De ahí se sigue el resultado que
da título a §3.2: la libertad **no se siente, se mide**, y medirla **cuesta** —cada sondeo
desvía esfuerzo, que es control dual (Feldbaum)—. Ese par «no identificable a esfuerzo
constante / identificable perturbando» es lo que convierte una definición en una **cantidad
con protocolo**, y es lo que ninguna medida de libertad negativa basada en obstáculos puede
dar, porque $\gamma>1$ no está en el espacio vital sino en el acoplamiento (§3.2).

*Que haya dos y no una.* La libertad-de-meta y la libertad-de-continuación son **ejes
independientes** en el marco tal como está definido, y conviene decir en qué sentido: la
Observación 14 muestra que ninguna definición de §2–§3 liga la curva de reacción $u(\cdot)$
—y por tanto $\gamma$— a las matrices de lectura —y por tanto a $b^P,b^E$—, de modo que
cualquier par de valores es realizable a la vez; es independencia **por no especificación**,
no un teorema sobre agentes: el marco no dice cómo $\gamma$ surge del juego de atención, y
las relaciones medidas entre los dos ejes son dos, por mecanismos sin relación entre sí: la
del paso en el juego saciado y la del esfuerzo compartido en el instrumento del Apéndice J,
esta última condicional a alineación (§5, ítem 10; §4.4, Ap. B.4, Ap. J). La Proposición 8 da la razón por la que ninguno puede implicar al otro —el eje de signo
es de orden y el de magnitud es métrico—. La consecuencia operativa es la
que el Corolario 1 vuelve exacta: **«más ayuda» compra libertad-de-meta y cuesta
libertad-de-continuación**. Un agente puede ser máximamente libre en un eje y estar muerto
en el otro — y en el instrumento del Apéndice J, donde los dos ejes se miden sobre el mismo sistema, la
razón es más fuerte que la no especificación de la Observación 14: ahí la libertad-de-meta
sola es **degenerada**. Vale $\mathcal L=1$ en dos regímenes **opuestos** —por debajo de la
frontera porque la cultura colapsó y el entorno no reacciona a nada, y a esfuerzo grande
porque el esfuerzo lo domina—, de modo que $\mathcal L$ no distingue «libre porque el campo
está muerto» de «libre porque lo domino», y lo único que los separa es $R_0$ (mecanizado con
testigos constructivos para todo $\delta>0$, §6.4). Y no depende de esa instancia: la
degeneración se sigue de dos propiedades estructurales —que la reacción esté **aplastada**
por debajo de una frontera y **acotada** por un techo—, sin forma cerrada y sin parámetros,
de modo que alcanza a cualquier adopción saturante con arranque transcrítico (§6.4). El segundo eje no es un número opcional:
es lo que separa un campo libre de uno muerto.

*Qué hace acá el Teorema 1.* Extiende la medición al régimen donde las reglas mismas
cambian, y al hacerlo encuentra una obstrucción que el criterio espectral importado no
tiene: la parametrización por reglas es redundante —la conducta depende de $(W_q,W_k)$
sólo por $W_q^\top W_k$—, así que $0\in\mathrm{spec}(J)$ en todo equilibrio no trivial sin
regularizar y la hipótesis de hiperbolicidad no es satisfacible tal cual; el *weight decay*
la repara (⊢, §6.4). Lo demás del aparato es Lyapunov indirecto sobre una EDO lenta
importada. Y lo que tampoco es estándar es el **mapa
epistémico** que lo rodea: qué hipótesis vale dónde, con qué instancia, y con qué eslabón
abierto nombrado en cada fila (§6.4, Apéndice K.13).

*Y qué se aprende de los negativos.* Cuatro resultados del trabajo son **refutaciones**, y las cuatro caen sobre
afirmaciones del propio marco: la estabilidad rápida es falsa para la recursión canónica de $R=2$
(Observación 7) y lo sigue siendo en toda una bola de parámetros (Observación 8); y la norma
del bivector **no** decide la estabilidad más allá de $m=2$ (Proposición 14(v)), que refuta
el eslogan que el propio vocabulario de bivectores sugería; y la mitad **lenta** de la acotación casi segura —la
acotación casi segura de la trayectoria de reglas— **no tiene piso** para *softmax* sin
regularizar, porque la energía libre no tiene piso a lo largo del rayo de escala
(Apéndice K.4). Saber dónde una cantidad deja de
medir es parte de haberla cuantificado.

Las cuatro refutaciones de arriba son las piezas que más enseñan; las demás son los
teoremas sobre los que se apoyan, y treinta y una de ellas están mecanizadas por completo
(§6.4).

### 6.2 Trabajo relacionado

El marco toma piezas con nombre y dueño:

*   **Teoría de campo y contemporaneidad** — Lewin (1936, 1943).
*   **Persecución como juego** — Isaacs (1965); la frontera de igual velocidad es el "león y
    el hombre" de Besicovitch (Littlewood, 1953/1986).
*   **Curvas de reacción bilaterales y su umbral** — Richardson (1960) y el teorema de la
    telaraña (Kaldor, 1934); su lectura biológica es la Reina Roja (Van Valen, 1973; Dawkins
    y Krebs, 1979).
*   **Test secuencial y costo de sondear** — Wald (1945); control dual de Feldbaum
    (1960–1961).
*   **Atención** — Vaswani et al. (2017); su Turing-completitud idealizada, Pérez, Barceló y
    Marinković (2021).
*   **Autómatas celulares** — clases de Wolfram (1984, 2002); universalidad de la regla 110,
    Cook (2004); borde del caos, Langton (1990) —objetado por Mitchell, Hraber y Crutchfield
    (1993)—; indecidibilidad de la clasificación, Culik y Yu (1988).
*   **Bisimulación** — Park (1981) y Milner (1989); forma coalgebraica, Rutten (2000).
*   **Juego lento de Apéndice K** — aproximación estocástica a dos escalas, Borkar (1997, 2008);
    equilibrios de Nash diferenciales y sus condiciones de segundo orden, Ratliff, Burden y
    Sastry (2016); patologías del juego de gradientes —Nash evitados, atractores que no son
    Nash—, Mazumdar, Ratliff y Sastry (2020); dinámica de aprendizaje a **dos escalas** en
    juegos diferenciables jerárquicos, con análisis de convergencia local determinista y
    estocástico y tratamiento explícito del comportamiento **rotacional** en GANs, Fiez,
    Chasnov y Ratliff (2020); descomposición de juegos diferenciables en
    parte potencial y hamiltoniana, Balduzzi et al. (2018); cota espectral de la parte
    simétrica, Bendixson (1902); ciclos y caos de aprendizaje acoplado, Sato y Crutchfield
    (2003).

    **Delta respecto a Ratliff et al. (2016), Fiez et al. (2020), Mazumdar et al. (2020) y
    Borkar (1997/2008).**
    Mazumdar–Ratliff–Sastry (MRS) ya dan criterio de estabilidad local por espectro del Jacobiano de juego
    para equilibrios diferenciales; Borkar ya da reducción a EDO lenta bajo las cuatro hipótesis del puente con
    pasos decrecientes; **Fiez et al. (2020) ya dan dinámica a dos escalas para juegos
    diferenciables, con convergencia local en los casos determinista y estocástico, y ya
    diagnostican el régimen rotacional en GANs** — de modo que ni el escalonamiento temporal
    ni la lectura rotacional son aportes de este trabajo. El aporte aquí no es un nuevo
    teorema espectral, sino
    **instanciarlo** en el campo de la Definición 1 (energía $\mathcal F=-\ln Z$,
    $\bar g=J\theta$ en el caso LQ, cotas $T>\|W_q\|\|W_k\|\|W_v\|R_E^2$), exhibir la
    tricotomía cerrada del caso LQ y el negativo de Observación 7/8 para *softmax* real.
    El criterio espectral es el de Mazumdar–Ratliff–Sastry (2020); lo que se añade es el
    campo donde se instancia, la tricotomía cerrada del caso LQ, los negativos de
    Observación 7/8, y dos obstrucciones que ese criterio no registra —el núcleo de gauge
    de la parametrización por reglas, y el congelamiento del juego lento sobre el mapa
    acoplado $F$ (ambas ⊢, §6.4).
*   **Medición formal de la libertad, tradición estática** — origen de la distinción
    negativa/positiva en Berlin (1958/2002); Pattanaik y Xu (1990); Carter (1999); Sen
    (1985, 1992); Sugden (1993, reseña crítica de Sen; 1998, sobre diversidad de
    opciones); van Hees (1998, sobre libertad negativa; 2004, sobre diversidad). Esa
    literatura rankea o mide conjuntos de oportunidad, capacidades o pares $(F,X)$ de
    conjunto factible/conjunto de oportunidad (van Hees, 1998) en un instante;
    $\mathcal{L}(v)=1-\gamma(v)$ (Definición 4) es la derivada local de una curva de
    reacción en un punto de operación de un sistema dinámico acoplado — género distinto,
    no un refinamiento del mismo objeto.

**Identificaciones señaladas, no desarrolladas.** El resto es paralelismo de nombre, no
resultado —cada una se queda en la observación, ninguna se prueba aquí—:

*   **$S_J=0$ es exactamente el mundo sin ganador de No Free Lunch** — un juego
    puramente antisimétrico es, bajo el marco de §5, el régimen "ninguna subjetividad
    gana" (Wolpert y Macready, 1997); $S_J\neq0$ da un ganador, un *free lunch*
    coevolutivo (Wolpert y Macready, 2005) — $S_J$ puro es un juego potencial en el
    sentido de Monderer y Shapley (1996). Falta para ser resultado: un enunciado formal
    que ate el signo/nulidad de $S_J$ a la existencia de un Nash diferencial alcanzable
    en el sentido de la Proposición 9(vi), más allá del caso LQ ya resuelto.
*   **El caso LQ resuelto es el Dirac-GAN** — la Proposición 9 coincide, término a
    término, con el modelo mínimo de Mescheder, Geiger y Nowozin (2018) para
    diagnosticar la no-convergencia de GANs (**Generative Adversarial Network**: Red
    Generativa Adversarial) por autovalores imaginarios puros; el
    criterio de estabilización giroscópica de la Proposición 12
    ($\|B_A\|>\sqrt{-\det S_J}$ cuando $S_J$ es silla) es, bajo esa identificación, una
    predicción sobre cuándo entrena un GAN de ese tipo — no verificada contra ningún GAN
    real aquí.
*   **Precedente económico del umbral $m=2$/$m\ge3$** — Theocharis (1960): el equilibrio
    de Cournot con *best-response* dinámico es estable con dos firmas pero oscila o
    diverge con tres o más, el mismo umbral de dimensión que la Proposición 13/14
    rederiva vía Poincaré–Bendixson, en un dominio distinto. No se afirma una
    identificación formal — sólo que el patrón cualitativo ya tenía nombre y fecha antes
    de este trabajo.
*   **Precedente epidemiológico del umbral $\rho=1$** — el número reproductivo básico
    $R_0$ (Diekmann, Heesterbeek y Metz, 1990) es el radio espectral de la matriz de
    próxima generación; $R_0=1$ separa estabilidad de inestabilidad exactamente como
    $\rho(J)=1$ en la Proposición 4/Apéndice B — el mismo criterio espectral, setenta
    años de desarrollo propio, validado empíricamente miles de veces en ese dominio; no
    se afirma una identificación formal entre ambos.
*   **Auto-mejora recursiva (RSI)** — la capa lenta de Apéndice K, un jugador que reescribe sus
    propias reglas $(W_q,W_k)$ descendiendo su propia energía libre acoplado a un entorno
    que hace lo mismo, es, término a término, la situación que la literatura de
    *recursive self-improvement* discute mayormente de forma cualitativa (Schmidhuber,
    2003; Omohundro, 2008; Bostrom, 2014; Chalmers, 2010) — con una excepción parcial:
    Yudkowsky (2013) sí formaliza dinámica de auto-mejora, vía retornos sobre reinversión
    cognitiva de una sola variable ($\dot y=my$ explosivo vs. $y=mt$ lineal), pero sin el
    régimen de ciclo que un juego de dos jugadores acoplados permite. La identificación no
    es sólo temática: el
    Teorema 1 es un criterio local de cuándo esa auto-mejora converge en
    vez de divergir —suficiente con $\kappa_0>0$ y, salvo en el filo, necesario—, y los dos regímenes de fallo que la Definición 9 y la Proposición 9
    ya caracterizan en forma cerrada corresponden a los dos modos de fallo que esa
    literatura describe sólo cualitativamente: persecución ($\gamma>1$, Definición 4) y
    Reina Roja rotacional ($A\neq0$ como nombre abreviado; el criterio exacto y libre de
     unidades es el espectral de la Definición 9, Proposición 7(iii-bis) — análogo formal del *value drift*
    oscilatorio que Bostrom y Omohundro discuten sin condición de borde exacta). Esta
    correspondencia —el trilema convergente/cíclico/escape del caso LQ, la independencia
    de las dos Reinas Rojas y la no-identificabilidad de $\gamma$, todas bajo vocabulario
    RSI— está re-verificada mecánicamente en Coq WASM, 0 `Admitted`; son los mismos
    teoremas del cuerpo bajo vocabulario RSI, no una prueba distinta —ver §6.4.
    Chalmers (2010) formula la pregunta de si una explosión de inteligencia converge,
    oscila o escapa como argumento filosófico cualitativo; el Teorema 1 más la
    Proposición 9 dan esa misma tricotomía en forma cerrada para el caso
    lineal-cuadrático. La no-identificabilidad de $\gamma$ a esfuerzo constante
    (Observación 2) y su análogo para el Jacobiano de reglas (Observación 6, Proposición
    10) responden, además, una pregunta que esa literatura deja abierta: un sistema que se
    auto-mejora no puede, desde mediciones internas a reglas quietas, saber si la mejora
    funciona — necesita sondear activamente, y el protocolo ya está construido
    (Proposición 10). La equivalencia entre *test-time training* y atención lineal (Liu et
    al., 2026) da la misma lectura condicional un piso más arriba —vale sólo si el juego
    de reglas es potencial, $A\equiv0$—, y una ilustración anecdótica y no controlada
    (Weco, 2026, blog, no revisado por pares: un agente que redujo su propia tasa de
    *reward hacking* del 63% al 34% sobre 100 iteraciones) la hace concreta. Falta para
    ser resultado: el Teorema 1 exige condiciones no verificadas para un sistema de
    auto-mejora real, y Weco (2026) no reporta $\gamma$ ni $J$ directamente.
*   **DPO (*Direct Preference Optimization*: optimización directa de preferencias)** —
    Rafailov et al. (2023): la recompensa
    implícita de la política óptima de DPO es un log-cociente de verosimilitudes
    escalado por $\beta$, estructuralmente el mismo rol que la temperatura $T$
    (Definición 1); la sobre-optimización documentada más allá del ancla
    $\pi_{\text{ref}}$ es, cualitativamente, el régimen de escape (§5) —el propio DPO deja
    ese límite como pregunta abierta sin analizar, pero Azar et al. (2023) sí lo hacen
    explícitamente para el mismo tipo de objetivo: $\pi^*(y)\propto\pi_{\text{ref}}(y)\exp(\tau^{-1}g(y))$
    colapsa de forma determinista cuando $\tau\to0^+$, exactamente el régimen de escape
    invocado aquí—; el sesgo de
    longitud, la complacencia (*sycophancy*) y la alucinación confiada (tono articulado
    confundido con exactitud por quien etiqueta) documentados en DPO son, los tres, la
    misma instancia del problema de no-identificabilidad que la Observación 2 formaliza
    —el proceso de optimización sólo tiene acceso al margen de preferencia observado, no
    al objetivo verdadero—; identificación sólo estructural, no una equivalencia formal.
    Falta para
    ser resultado: si $\beta$ mapea *exactamente* a $\gamma$ o a $T$, y si el marco tiene
    un objeto que corresponda al conjunto de datos de preferencias —ninguna Definición
    1–4 actual lo modela.
*   **Precedente ruliológico del Lema 1** — Wolfram (2026, *Games Between Programs*, blog,
    no revisado por pares)
    aplica el mismo argumento de *pigeonhole* del Lema 1 (periodicidad por acotamiento) a
    dos programas deterministas acoplados que juegan repetidamente leyendo la historia de
    acciones del otro: *"the sequence of moves ultimately has to become periodic — with
    a period equal at most to the product of the number of states in each machine"* — la
    versión de dos sistemas del mismo lema que este paper aplica a uno.

Lo que este trabajo agrega es el ensamblaje: las dos libertades como definiciones
operativas sobre ese material, el teorema local del juego lento de reglas con su
contabilidad de hipótesis, y la clasificación del Apéndice E con su contabilidad
epistémica.

### 6.3 Convención de lectura

Una sola convención gobierna el reparto entre cuerpo y apéndices, y conviene decirla antes
de que empiecen. El cuerpo lleva las dos libertades —definiciones, medición, y sus dos
casos trabajados, Conway y life2vec (§2.3, §4.4)—. Todo el aparato vive en los apéndices
**íntegro, no resumido**: quien quiera el desarrollo lo encuentra entero en un solo lugar,
y quien no, no lo atraviesa para llegar al resultado siguiente. El juego lento de reglas,
con su propio teorema (Teorema 1), entra en esa categoría: no es una tercera libertad
(§6.1).

El orden de los apéndices va de **referencia** a **propuesta**: primero lo que el cuerpo
necesita para leerse con precisión (los símbolos), después lo que lo extiende con ejemplos,
taxonomía y las demostraciones que esos ejemplos requieren, y al final —L y M— las dos
construcciones más especulativas, que ningún resultado del cuerpo requiere.

Cada apéndice abre declarando qué es y qué estatus tiene, de modo que esta sección no
sustituye a ninguno: para saber qué hay en el Apéndice D, el lugar es el Apéndice D. Ap. J es evidencia, no teorema — ver estatus en §4.6.

### 6.4 Cobertura de verificación mecánica (Coq)

Marcas de esta sección —**mismo glifo `⊢`/`∅` que el eje E de Apéndice E.3, pero un
sistema distinto: aquí "demostrado" significa *mecanizado en Coq*, no *demostrado en
prosa matemática*—: **⊢** mecanizado completo · **◐** mecanizado parcialmente, cada uno
con un eslabón concreto sin cerrar y nombrado en su fila, no un vacío genérico · **∅** no
mecanizado. Un resultado puede ser `⊢` en el eje E (demostrado en prosa) y sólo `◐` o `∅`
aquí (Coq no alcanzó todavía la prueba completa) — los dos ejes miden cosas distintas y
no coinciden celda a celda. Cómo leer la tercera columna: la fila da el **inventario**
(qué está ⊢/◐/∅) en una línea; el alcance —núcleos de gauge, sillas, radios de cuenca—
vive en una frase junto a ella, no en una demostración: el desarrollo está en el
apéndice que la fila nombra.

Verificación formal en Coq (WASM): 197 teorías, 42505 líneas, 0
`Admitted`. Aparte, un segundo bloque en mathcomp nativo (38 teorías, 7198 líneas, no
compilables bajo el bundle jsCoq/WASM) cubre resultados que necesitan álgebra lineal que
este proyecto no carga en WASM. **"Cero `Admitted`" no es, por sí solo, la medida de
confianza**, y conviene decir qué queda fuera de ese conteo: el bundle contiene **dos**
`Axiom` con contenido, ambos declarados: `non_identifiability` en `ZeroKnowledgeProofSystem.v`,
que asume la no-identificabilidad del circuito y del que su teorema adjunto es corolario
inmediato —no sostiene ningún resultado numerado de este paper—, y `opial_convergence` en
`BaillonHaddadSatiatedConvergence.v`, que es el teorema de Opial **importado**, el mismo que
las filas de las Observaciones 11/11bis ya declaran como hipótesis externa (estaba escrito
como `Hypothesis` a nivel superior, que es un axioma local con otro nombre; se hizo
explícito). Más **92 archivos** que importan hechos externos como `Hypothesis` explícita, cada uno declarado en su fila cuando el resultado
depende de él (cocoercividad de Baillon–Haddad, Opial, $P\succ0$ del Teorema 1).

**Esta sección es una partición sobre los resultados numerados del paper: cada Definición,
Proposición, Lema, Corolario y Observación —o cada parte de un resultado que se verifica por
partes, como la Proposición 3 (filas (i, iii–iv) y (ii))— aparece en exactamente una fila de
la tabla, o queda fuera de alcance de Coq.Reals por diseño (declarado como tal, no omitido).**

| Resultado | Estado | Detalle |
|---|---|---|
| Definiciones 1–4 | ⊢ | — |
| Definición 10 (valencia multivector) | ⊢ | — |
| Definición 11 (acoplamiento de Clifford) | ◐ | base que ya usan Corolario 3 y Proposición 14/15. `CliffordActionGeneralM.v` **axiomatiza** el álgebra —`Variable Cl : Type` más las relaciones, `e_sq` y `e_anticomm`— y es condicional a existencia; **modelo `Cl(2,0)` 4-D por tabla ya exhibido** en `CliffordModelCl20.v` (`lema3_action_Cl20` ⊢ incondicional para `m=1` por instanciación), general-`m` sigue condicional. |
| Observaciones 1, 2, 3, 4, 5, 5bis, 5ter, 7, 9, 14 | ⊢ | — (5ter: la diagonalización exacta del bloque de auto-destilación —diferencia geométrica, invariante conservado, espectro $\{1,1-(\lambda'+\beta)\}$— con la tricotomía del eje) |
| Observaciones 11, 11bis | ◐ | importar un hecho como hipótesis explícita es ◐, con el mismo criterio que el $P\succ0$ del Teorema 1. Los eslabones importados son **tres**: la convergencia de Opial (el único `Axiom` que sostiene un resultado numerado), la existencia del minimizador único (consecuencia estándar de las dos hipótesis geométricas del propio enunciado), y —el que carga el titular de 11bis, «para la dinámica real, no sólo linealizada»— la cota $o(\Vert x\Vert)$ del resto no lineal, tomada como hipótesis: es exactamente el paso de la linealización a la dinámica real que 11bis afirma, y derivarlo del campo *softmax* es un proyecto aparte. En cambio la **cocoercividad de Baillon–Haddad ya no se importa**: está descargada para el campo saciado concreto, en $d$ y número de regiones generales |
| Proposición 2 | ⊢ | — |
| Proposición 3(i, iii–iv) | ⊢ | ambas ramas de (i) —$ac\ge0$ con autovalores reales, $ac<0$ sin ellos— mecanizadas, no sólo (iii–iv) |
| Proposición 7 | ⊢ | descomposición y cotas de Bendixson, $J=S_J+A$, en dimensión general. Del inciso **(iii-bis)** (unidades): el **signo** de $bc$ —y con él todo el eje de signo— es invariante bajo similaridad diagonal, la comparación de **magnitudes** no lo es, con testigo en ambas direcciones, y la cota de (i) optimizada sobre unidades es **exacta** bajo $b,c>0$. El **bicondicional de simetrización** —syss $bc>0$ **o** $b=c=0$, con la disyunción sin la cual el enunciado es falso— también ⊢, con el contraejemplo que muestra que esa disyunción no es decorativa. **∅** la optimización general sobre unidades |
| Proposición 8 | ⊢ | independencia de las dos Reina Roja, caso LQ, y la **razón**: el eje de **signo** es de orden —el criterio entero sale para un par persecución-huida arbitrario con sólo monotonía estricta, sin derivadas ni constantes— y el de **magnitud** es métrico, luego ninguno puede implicar al otro. El origen del signo y la generalidad de la condición, vía la identidad de anillo que iguala el criterio de antisimetría con el del discriminante, también mecanizados. **∅**: pasar de la versión de secantes a las entradas del Jacobiano pide diferenciabilidad |
| Proposición 11 | ⊢ | bivector Reina Roja en dimensión general — misma base que 7 |
| Proposición 12 | ⊢ | criterio exacto $m=2$: $\det J=\det S_J+\Vert B_A\Vert^2$ |
| Proposición 14 | ⊢ | los incisos (i), (ii), (iii), **(iv)** y (v) ⊢. **(iv)** (en el bloque nativo): `Proposicion14ivClosed.v` compone `RealSpectralInduction.v` (`real_spectral_theorem` da `B,Dg` con `B B^\top=1`, `B S B^\top=\mathrm{diag}`) con `GeneralizedEigenvalueMetric.v` (`proposicion14iv_determinant_identity` suponía esa diagonalización) — `B,Dg` ya no son hipótesis, se obtienen del teorema espectral; `HPD` ($S\succ0$) entra como hipótesis de la proposición —no se "descarga"— y `Hn : 0<n` se elimina tipando el teorema en `n.+1`; el caso `n=0` no está mecanizado en ningún lado (trivial a mano). Lo demás del inciso, incluido —autovalores de una matriz antisimétrica en la métrica de $S_J$, dimensión general, cerrado vía el teorema espectral real clásico más teorema combinatorio de emparejamiento— |
| Proposición 15 | ⊢ | conflicto AC vía identidad de Lagrange |
| Proposición 19 | ⊢ | simetría de $\kappa$ |
| Proposición 20 | ⊢ | identidad de Lagrange |
| Corolario 2 | ⊢ | caso LQ, $\omega^2\Delta_{\mathrm{fast}}=2$ |
| Corolario 2bis | ⊢ | el juego reducido puede ser silla donde el miope es estable, región abierta |
| §3, ¿está bien definido el umbral $\gamma=1$? | ⊢ | $\gamma$ es invariante de gauge **syss** $u$ y $v$ comparten unidad; sin eso el **signo** de $\mathcal L$ se da vuelta (un juego libre se lee cautivo), la resta de la Definición 3 es lo que fuerza la conmensurabilidad, y el umbral $\gamma=1$ es el punto fijo del reescalado — por eso significa algo donde un $\gamma$ cualquiera no. Contraejemplo de signo dentro del archivo |
| §3.2, la prescripción algorítmica en la frontera | ⊢ | la curva de reacción es continua en la frontera de continuación pero su pendiente salta, así que el lazo «sondear $\gamma$; reducir si $\ge1$, aumentar si $<1$» **no tiene punto fijo** a través de ella: manda aumentar por debajo y reducir por encima, con testigos racionales. Y la condición es general —colapso más pendiente de arranque $>1$—, de modo que es contrastable con el propio test de dos niveles antes de confiar en el lazo. ∅ el comportamiento global del lazo |
| §5 ítem 7, las tres lecturas de la frontera coinciden en **signo** | ⊢ | bajo $\vert \lambda\vert=\sqrt\gamma$ (rama $\gamma\ge0$) y $\Lambda=\ln\rho(J)$ (hiperbólico), los seis bicondicionales entre $\gamma\lessgtr1$, $\vert \lambda\vert \lessgtr1$ y $\Lambda\lessgtr0$. ∅ la cuarta lectura $\mathrm{sign}(\kappa_0)$, que §5 da sólo en el límite $\eta_s\to0^+$, y el ensamblaje de los términos de error en una cota única |
| §5 ítem 10, la ligadura entre los dos ejes en el instrumento del Ap. J | ⊢ | $\gamma(v)R_0(v)^2=\lambda'/\mu'$, constante en $v$ **por encima** de la frontera; por debajo la cultura colapsa, la pendiente es $0$ y la ley **falla** — probado dentro del archivo, así que podar la hipótesis rompe la compilación. Incluye el contraste con el Corolario 1: las dos ligaduras se cruzan a lo sumo en un punto y el signo se invierte |
| §6.1, la libertad-de-meta sola es **degenerada** | ⊢ | $\mathcal L=1-\gamma$ alcanza su máximo en dos regímenes opuestos —campo muerto y campo dominado— y sólo el eje de continuación los separa, con testigos constructivos para todo $\delta>0$. Y no depende de la instancia: basta **colapso** (pendiente $0$ bajo una frontera) más **techo** ($u\le$ cap), sin forma cerrada. ∅ la pertenencia del instrumento del Ap. J a esa clase, que se ve de su punto fijo pero no está mecanizada |
| Existencia del equilibrio rápido sobre $F$ (cláusula 1 de 3 de la estabilidad rápida) | ◐ | **⊢ la dirección de no existencia, en general $d$ y número de regiones.** En un punto fijo de $F$, $b=W_v\langle e\rangle_w=0$ con $W_v$ inyectiva da $\langle e\rangle_w=0$; los pesos *softmax* son estrictamente positivos, luego un equilibrio **exhibe el origen en el casco convexo de las regiones**, y exhibir una dirección que vea todas las regiones positivas **certifica que no hay equilibrio** — un tercer modo de fallo de la estabilidad rápida, por **ausencia**, distinto del repulsor a $R=2$ y de la multiestabilidad saciada. Testigo de existencia incluido (dos regiones en $\pm1$), así que el criterio no es vacuo por ningún lado. **∅** la recíproca general —origen en el **interior** del casco $\Rightarrow$ existe equilibrio—: cierta por convexidad y coercividad de *log-sum-exp*, pero pide alcanzar el mínimo de una función coerciva, o sea compacidad en $\mathbb R^d$, que este *build* no tiene. **No** cierra la estabilidad rápida: unicidad y estabilidad asintótica global siguen abiertas, y la global es falsa en los subsistemas analizados **Y el canal de valor no mueve los equilibrios** (`fast_equilibrium_is_exactly_zero_centroid`, `equilibrium_set_ignores_the_value_channel`): la condición de punto fijo es $\langle e\rangle_w=0$, que no menciona $W_v$, así que el **conjunto** de equilibrios rápidos de un jugador es el mismo para todo canal de valor inyectivo. Reparto que eso deja: **existencia** y **unicidad** no dependen de $W_v$ —son propiedades de $\ln Z$ sola—, y **la estabilidad** es la única de las tres donde vive $V$, coincidiendo con que el criterio del paper es el signo de $\mathrm{Cov}_w(V,C)W_q$. Consecuencia para la Observación 11: lo que la atadura saciada compra no son los equilibrios sino la **convergencia** hacia ellos, y su hipótesis de coercividad resulta **necesaria**, no una comodidad técnica —además, la existencia del punto fijo entra en `BaillonHaddadSatiatedConvergence.v` como `Hypothesis`, y este archivo le da el criterio geométrico exacto, aunque no la descargue—. |
| Proposición 22 (temperatura crítica de una identidad compartida) | ⊢ | las cuatro partes, en dimensión y número de regiones generales: `origin_is_fixed` (el origen es punto fijo con banco centrado), `antisymmetric_mode_is_invariant` + `tstep_adjoint` (el modo transversal es invariante y el operador autoadjunto), `stable_below_critical_temperature` (forma transversal no negativa cuando $Q_C(v)\ge T^2\lVert v\rVert^2$) y `saddle_above_critical_temperature` + `linearized_blowup_above_critical_temperature` (una dirección expande, y la iteración crece geométricamente con razón $r>1$ explícita) — `SharedIdentityCriticalTemperature.v` sobre `SharedRepertoireSymmetryBreaking.v` y `SharedRepertoireSwapSymmetry.v`. **Alcance**: todo se prueba en la **forma cuadrática** $Q_C$; llamarla $T_c=\sigma_{\min}(C)$ usa la caracterización variacional del menor valor singular como **definición**, y el archivo lo declara así —no se deriva acá—. **∅** la ley de amplitud $\lVert p-e\rVert^2/4\approx1-(T_c/T)^2$, que es medida (24 mediciones no circulares sintéticas + 16 corridas de conectoma, §5) y no demostrada; y **∅** el régimen no lineal: lo mecanizado es la linealización en el origen. Promovido a resultado numerado el 2026-09-25; antes vivía como celda de tabla en §5 y una cláusula en K.13 |
| Apéndice K.1, el cruce de Hopf | ◐ | la mitad **espectral** ⊢ bajo $\mathrm{tr}=0,\det>0$: par conjugado puro, sin autovalor real, $\kappa_0=0$, ningún paso contractivo. ∅ **sólo** el coeficiente cúbico $l_1$ de Lyapunov, que es el que decide super/subcrítico. **Nuevo (⊢, 2026-09-24): el cruce no tiene instancia sobre $F$, porque el juego lento está congelado ahí.** `SlowRuleGameFrozenAtFastEquilibrium.v` mecaniza la cadena entera —en un punto fijo de $F$ el *teacher* iguala al jugador, el término de auto-destilación se cancela **para todo $\lambda'$** y la condición colapsa a $b=0$; y como $b=W_v\langle e\rangle_w$ mientras los dos gradientes lentos son múltiplos del **mismo** $\langle e\rangle_w$, con $W_v$ inyectiva todo se anula a la vez— de modo que $\bar g\equiv0$, $J=0$, $\det J=0$ y la condición $\det J>0$ del cruce falla (la Definición 8, $0\notin\mathrm{spec}\,J$, tampoco se puede satisfacer). Campo **libre**: sin atadura saciada. **Dicotomía**: o la capa rápida equilibra —juego lento congelado— o no equilibra —la estabilidad rápida falla por ausencia de equilibrio—. Alcance: $l_1$ **sigue** ∅ —no se calculó, se mostró que no hay dónde evaluarlo—; **no** refuta el Teorema 1 ni toca las clausuras sobre objetos reducidos (par escalar con EMA congeladas, rama saciada, LQ de la Proposición 9); sí toca leerlas como si hablaran de $F$. La inyectividad de $W_v$ es hipótesis exacta, con contraejemplo dentro del archivo (`w_is_fast_equilibrium` + `w_slow_field_nonzero`) y no vacuidad por el otro lado (`identity_rule_is_injective`); 17 `Qed`, 0 `Admitted` |
| §4.4, si alineado la relación general $\gamma$ ↔ espectro | ⊢ | caso lineal $2\times2$: si el funcional de brecha es autovector izquierdo del mapa acoplado, la brecha tiene tasa propia y esa tasa anula el polinomio característico; el recíproco también, así que la alineación es una **caracterización**, no una hipótesis cómoda — y para todo mapa y todo funcional no nulo existe función de transición para $s$, lineal o no, **syss** hay alineación. Conecta el **cruce**, no los valores: la cantidad es la tasa propia de la brecha, no $\gamma$, y el archivo lleva el contraejemplo. **∅** dimensión general y caso no lineal |
| Apéndice J, el instrumento | ⊢ | las dos advertencias contra las que se reparó el instrumento, no resultados del cuerpo: que un acoplamiento por la **dirección** de la conducta lee $\lambda'-\mu'$ para cualquier campo mientras el acoplamiento por **magnitud** sí depende de él, con contraejemplo dentro del archivo (`DirectionOnlyCouplingIsBlind.v`); y que una **tasa no es un multiplicador**: los multiplicadores de Euler de la logística en $u=0$ y en $u^*$ son espejo alrededor de $1$, el neutro cruza el círculo unitario syss $R_0=g\lambda'/\mu'>1$, y «tasa $=1$» no es invariante al reescalar el reloj mientras $R_0$ sí, con testigo $a=2,m=1$ dentro del archivo (`RateIsNotAMultiplier.v`) |
| Corolario 3 | ⊢ | bivector $B_A$ en forma cerrada, caso LQ |
| Corolario 4 | ⊢ | árbol de decisión exhaustivo a $m=2$ |
| Corolario 5 | ⊢ | caso trivial de colinealidad de Proposición 20 |
| Lema 1 y 3 | ⊢ | caso general |
| Desigualdad de Gibbs / filtro KL-óptimo (Apéndice C) | ⊢ | caso $R=2$ |
| Teorema 1 | ◐ | **Enunciado bajo la estabilidad rápida local —rama local de equilibrios rápidos—; la estabilidad rápida global y las otras tres hipótesis sólo en el puente iterado→EDO. Sobre la estabilidad rápida: local, teorema; global, falsa en los subsistemas analizados, abierta sobre $F$ completo.** Con una hipótesis sobre el pseudo-gradiente —monotonía y cocoercividad en una bola alrededor de un equilibrio calculado— **Y una condición estructural que precede a todas: la parametrización por reglas es redundante** —la conducta depende de $(W_q,W_k)$ sólo por $W_q^\top W_k$—, de modo que el generador de esa redundancia está en el núcleo del Jacobiano lento en todo equilibrio **no trivial** del campo sin regularizar —en el origen el generador $(q,-k)$ se anula y el Jacobiano es la matriz nula, así que $0\in\mathrm{spec}(J)$ igual, pero por otra razón—: ahí $0\in\mathrm{spec}(J)$, ninguno es hiperbólico y el Teorema 1(i), que pide $\kappa_0>0$, no aplica (⊢ el núcleo; instancia escalar). Con *weight decay* el cuadro se parte en dos, y conviene no colapsarlo: **en el origen** el Jacobiano se vuelve $\mu I$, luego $\kappa_0=\mu>0$ y el Teorema 1(i) **sí** aplica —es el fijado de gauge, consistente con la identidad $J\mapsto J+\mu I$ del Apéndice B—; **en el equilibrio no trivial** $u^\star$, en cambio, hay autovalores de signos opuestos —**en el campo lento** $-J$: $-2\mu$ transversal y $+2u^\star(1-\mu^2)$ sobre la rebanada; sobre $J$, $+2\mu$ y $-2u^\star(1-\mu^2)$, que es la convención de $\kappa_0$—, o sea una **silla**: el *weight decay* no lo estabiliza, lo convierte en la **frontera de la cuenca**. Las dos lecturas se cruzan exactamente: ese autovalor sobre la rebanada **es** $f'(u^\star)=2u^\star(1-\mu^2)$ de la ley reducida de más abajo. (Los valores de los autovalores se calculan aquí, no están mecanizados; lo ⊢ es el núcleo de gauge.) Bajo esa hipótesis quedan ⊢ la existencia y unicidad en la bola, la contracción con su factor explícito, la mitad rápida de la Lipschitz global de los campos y la acotación casi segura, y la tasa de la EDO; las dos mitades **lentas** están ⊢ como **refutaciones** —la acotación casi segura por energía sin piso, la Lipschitz global de los campos por cociente de Lipschitz que crece como $n^2$ sobre el mismo rayo de escala—, y el *weight decay* repara la primera pero no la segunda, que sólo sobrevive en su versión por cajas; el eslabón Jacobiano→bola también en forma cerrada —condicional a la fórmula de $DG$ para el *softmax* explícito y su constante, que quedan a mano—. La vía *small-gain* da lo mismo bajo una condición suficiente que la instancia saciada **viola** (24/24 contrae en norma euclídea, 4/24 cumple la desigualdad por bloques). **∅ lo que queda**: que el pseudo-gradiente *softmax* explícito tenga el campo Jacobiano que el instrumento usa, la derivación de la constante de Lipschitz de $DG$ en forma cerrada, la cota de la contribución del resto no lineal ($Hcross$ de `Teorema1NonlinearPerturbation.v` — $2\,\mathrm{CrossR}\le\mu\,\theta^\top Q\theta$ con $\mu<1$, que se descargaría con la anterior módulo encoger la bola: el resto es cúbico contra disipación cuadrática), el paso linealizado→no lineal de la inestabilidad y la existencia de $P\succ0$ (teorema clásico de Lyapunov: Horn y Johnson, 1991, §2.2). La acotación casi segura lenta es ⊢ **sin piso**: la energía libre no está acotada por abajo, y el *weight decay* la vuelve a acotar. Detalle archivo por archivo: Material suplementario |
| Corolario 1 | ◐ | el eje $\gamma$, con signo: la comparación de magnitud $\sqrt{\vert \gamma\vert}\lessgtr1$ está ⊢ para los seis rangos de $\gamma$; la clasificación dinámica completa por destino —escape, rotación neutra, contracción, filo, sin punto fijo único— es Proposición 3(ii) especializada a $a=1$, y esa proposición ya es ⊢ (`Prop3iiBilateralFixedPoint.v`, incluida la frontera $ac=1$: existe punto fijo syss $aku+kv=0$, y entonces los puntos fijos forman la línea $p_v=ap_u+kv$ — testigo $(0,ku)$; no todo converge en la frontera) |
| Proposición 5 | ◐ | partes (b), (c) y (d) del Principio de medición por perturbación ⊢; parte (a), no identificabilidad en reposo, sin mecanizar a propósito: observación algebraica de una línea sin contenido mecanizable propio más allá de lo que (b)–(d) ya cubren |
| Proposición 9 | ◐ | (v) ⊢. (ii) ⊢ la aritmética de traza y determinante sobre $J$ **en forma cerrada** —las entradas se toman como definición, no se derivan del punto fijo rápido, así que la derivación es definicional—. (iv): ⊢ los tres regímenes como enunciados **espectrales** — el de escape se cerró el 2026-09-24 (`regime_escape_spectral` en `SlowRuleGameLQ.v`): con $\det J>0$ ya probado, $\operatorname{tr}J<0$ fuerza ambas partes reales negativas, por el mismo argumento $2\times2$ que el caso positivo, espejado; antes ese lema sólo daba $\operatorname{tr}J<0$. Sigue ∅ la clasificación de **trayectorias** —el destino, no el espectro—. (iii) **∅**: el valor $1$ de los dos Hessianos entra por inspección. (i) y (vi) ∅ |
| Observación 8 | ◐ | la repulsión en norma ⊢ en la instancia de una región; la forma espectral y el radio $r^*$ explícito que usa la prosa, el promedio multi-región y el testigo de símplex regular, ∅ |
| Observación 12 | ◐ | la igualdad $\Vert \langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\Vert^2=\Vert w\Vert_2^2-w_{i^\star}^2$ está ⊢, dimensión general; la cota $\le1-w_{i^\star}$ —hecho separado del símplex de probabilidad— sigue ∅ |
| Observación 15 | ◐ | la mitad $B_A$ vía Lema 3 ⊢, compartida con Corolario 3; la mitad $b^P\wedge b^E$ directo sigue ∅, falta el otro lado de la comparación |
| Observación 10 | ⊢ | el álgebra y el paso de realizabilidad, ambos mecanizados; para éste basta $R=2$, con los pesos *softmax* derivados positivos y las dos regiones exhibidas (G.12). Estrechamiento declarado: el archivo pide matrices cuadradas con testigo inverso bilateral (`GradientTiedReadUniqueness.v`), así que la prosa que admite $W_q,W_k$ rectangulares de rango $d$ va un paso más allá de lo mecanizado —la derivación rango⟹testigo pide una librería SVD que el build WASM no tiene |
| Apéndice K.3 | ◐ | el combinador genérico de punto fijo con su convergencia, la no-expansividad en dimensión general y el umbral **literal** en dimensión general (la instanciación concreta con $W_q,W_k,W_v,R_E$) están ⊢; también la cota de contracción explícita del régimen estricto y el ensamblaje final de Banach sobre $\mathbb R^n$. **∅** en los dos regímenes: derivar la cota de Jacobiano diferenciando la propia *softmax*, en vez de importarla como hipótesis; y el régimen **no estricto** importa además Brouwer y Opial como hipótesis explícitas |
| Apéndice K.14 | ⊢ | el núcleo cuantitativo y el ensamblaje de los tres pasos bajo una única hipótesis Lipschitz; y la mitad Euler del Paso (ii), $\tau_k=O(\eta_s^2)$, que **deja de ser hipótesis**: la cota de truncación se deriva de la Lipschitz uniforme en $K$ que ya se declara, sin Taylor y sin pedir $\bar g$ derivable — el archivo lleva adentro un campo Lipschitz **no** derivable, donde la ruta clásica no puede siquiera enunciar $M_2$. La composición se **ejecuta**, de modo que la cota del Teorema queda sin ningún parámetro $M_2$. Escalar; la existencia de la solución de la EDO lenta sigue importada, que son las tres hipótesis uniformes mismas |
| Ley reducida del observable y radio de la cuenca | ◐ | sobre la rebanada balanceada el observable $u=W_q^\top W_k$ obedece $\dot u=2u(\tanh u-\mu)$: ⊢ la identidad de la rebanada, la reducción **sobre la rama $q=k$**, el signo a cada lado del umbral y su **unicidad**, de donde $u^\star=\mathrm{artanh}(\mu)$ es el radio de la cuenca. **∅**: la *existencia* de $u^\star$ (pide valor intermedio), la lectura de EDO —«decae exponencialmente», los autovalores del campo decaído— la rama $q=-k$ —cuya ley $\dot u=-2u(\tanh u+\mu)$ se deriva en prosa— y todo fuera de la instancia escalar $R=2$, $c=(+1,-1)$, $T=1$. |
| Apéndice K.13 (retardo en la observación) | ◐ | la forma cerrada del decremento y el presupuesto telescopado están ⊢ para **todo** $k\ge1$; la definitud y el presupuesto finito **incondicional**, sólo para $k=1,2$. Del eje de signo está ⊢ la invariancia del modo de volteo $\lambda=-1$ bajo retardo, en cualquier dimensión y cualquier partición bipartita (bloque nativo). **∅**: la definitud del patrón general $k$ —servida como hipótesis, no probada—, la re-derivación de cocoercividad no lineal del mapa aumentado, y la contracción de dos pasos más allá de $k=1$ |
| Proposición 21 | ◐ | **la laguna de Fourier-Walsh finito está cerrada (2026-09-24): (i), (ii) y (iii) valen ahora en general $n$, no en una instancia.** La pieza que faltaba era una sola —la suma sobre el hipercubo de un producto por coordenada **factoriza**—; los átomos por coordenada ya estaban. (i) es la identidad del operador de ruido $\sum_jw_j\chi_U(j)=\rho^{\vert U\vert}\chi_U(i^\star)$ para todo $n$, todo $U$ y todo vector de signos; (ii) da el cociente $\rho^{\vert U_0\vert}>0$ sin umbral de temperatura para reglas lineales; y (iii) se mecaniza en forma **cuantitativa** —si $\rho\sum\vert \hat\varphi(U)\vert<\vert \hat\varphi(\emptyset)\vert$ la conducta blanda toma el signo de la media, cualquiera sea el vecindario—, que es más fuerte que el «existe $T$ suficientemente grande» del enunciado. La lectura de **medida producto** sobre claves de cubo sigue mecanizada para $n=2$, y la igualdad suma cruda $=$ forma agrupada para Regla 30, $T=2$. **∅**: el paso **combinatorio** de (iii) —que existe un vecindario minoritario, es decir que la media no puede tener signo opuesto a todos los valores salvo que sean unánimes—, que es lo único que impide marcar la fila ⊢. Y la herencia de la inestabilidad de la Observación 7 al caso diagonal sigue **sin afirmarse**: comprobada numéricamente sobre el Jacobiano, no demostrada (Apéndice F.6) |
| Corolario 6 | ⊢ | **cerrado en general $n$ (2026-09-24)**: se apoya en la Proposición 21(i)/(ii), que ya no dependen de una instancia —la laguna de Fourier-Walsh finito está cerrada—. La instancia concreta Regla 30, $T=2$ sigue ⊢ y libre de hipótesis (el cambio de signo del valor real de atención, con el paso de agrupación cruda $=$ agrupada mecanizado el 2026-09-23) |
| Definición 5 (libertad-de-continuación, caso ideal) | ∅ | fórmula cerrada, no una proposición verificable en sí |
| Definición 6 (destinos cualitativos) | ∅ | taxonomía de seis casos, no formalizable como enunciado en `Coq.Reals` |
| Definición 7 (juego lento de reglas) | ◐ | la capa rápida acoplada está instanciada con las copias EMA congeladas —dos de las cuatro componentes de $x=(p,p',E,E')$, caso escalar—: bajo una condición *small-gain* sobre las sensibilidades cruzadas el par contrae y tiene a lo sumo un punto fijo conjunto, lo que da las piezas de unicidad y radio espectral de la estabilidad rápida sobre el mapa acoplado. Esa región es no vacía **syss** se cumple el criterio del canal de valor, que a pesos uniformes se calcula en forma cerrada — la temperatura sola no la abre. **∅**: $F$ entero, con los términos EMA y el juego lento en $\theta$, sigue sin instanciar — y descongelar las copias EMA está probado que **no** se resuelve en norma del máximo ni en su variante ponderada: el bloque de auto-destilación es estocástico y su dirección de consenso es neutra, así que la unicidad pasa a decidirse por los ceros de la conducta y no por contracción |
| Definición 8 (estacionario; Nash miope) | ∅ | clasificación usada como hipótesis por resultados que sí están arriba, no proposición separada |
| Definición 9 (Reina Roja rotacional) | ∅ | ídem |
| Proposición 1 | ◐ | el puente Conway→atención en sí, ∅ — fuera del alcance de `Coq.Reals`, que no tiene alfabetos finitos ni autómatas celulares como objeto nativo. ⊢ por qué un *decoder* no realiza la construcción de una cabeza: una recolección ciega al contenido es afín y la regla de la Vida no lo es en el conteo (`ContentBlindHeadCannotComputeLife.v`), y una cabeza dependiente del contenido da una función de Möbius monótona del conteo (`SingleSoftmaxHeadCannotComputeLife.v`); ⊢ el margen a temperatura finita de una cabeza de recolección, que es lo que LifeGPT realiza (§2.3): con brecha de logits $\Delta$ sobre $m$ rivales, $w_t\ge1/(1+me^{-\Delta/T})$, enfriar nunca reduce $w_t$, $w_t\ge\tfrac12$ hasta la temperatura de fusión $\Delta/\ln m$, y la salida es una copia salvo $(1-w_t)D$ (`SoftmaxGatherMargin.v`) |
| Proposición 3(ii) | ⊢ | existencia/unicidad del punto fijo del caso lineal bilateral (`fp_unique`, prueba libre de división), convergencia según $\vert ac\vert$ (`prop3_ii_converges_iff`: $\vert ac\vert<1$ ⟹ convergencia al punto fijo; $\vert ac\vert>1$ ⟹ divergencia; contraejemplos explícitos $(1+\mathrm{fp1},\mathrm{fp2})$ en $\vert ac\vert=1$) y la frontera excluida $ac=1$ (existe punto fijo syss $aku+kv=0$, puntos fijos en la línea $p_v=ap_u+kv$; sobre la línea no convergen, fuera de ella tampoco — `Prop3iiBilateralFixedPoint.v`, 34 `Qed`, 0 `Admitted`, ambos toolchains; `pow_lt_1_zero`/`Pow_x_infinity` importados como oráculos) — 3(i, iii–iv) arriba |
| Proposición 4 | ∅ | criterio lineal en dimensión $n$ general: necesita normas de operador que este proyecto no mecanizó para ese enunciado |
| Proposición 6 | ∅ | primer orden, necesario-no-suficiente |
| Proposición 10 | ∅ | test de dos niveles por sondeo eje a eje; ningún archivo construye el estimador de diferencias finitas que describe |
| Observación 16 (covarianza en forma cerrada sobre claves de cubo) | ⊢ | identidad exacta, verificada numéricamente a precisión de máquina ($n=3,4,5$, varias $T$, varios $i^\star$), no mecanizada. **El bloqueo cambió de naturaleza el 2026-09-24**: ya no es la ausencia de una librería de Fourier-Walsh finito —esa se construyó y cerró el general $n$ de la Proposición 21—, sino la identidad concreta de esta observación, que además del operador de ruido pide la derivada discreta $D_l$ y su conmutación con $T_\rho$. Queda como blanco acotado y con nombre, no como laguna de infraestructura **Su MECANISMO quedó demostrado el 2026-09-25, y en forma más general** (`CharacterCovarianceUnderAttention.v`): para dos caracteres cualesquiera, $\mathrm{Cov}(\chi_U,\chi_W)=(\rho^{\lvert U\triangle W\rvert}-\rho^{\lvert U\rvert+\lvert W\rvert})\chi_{U\triangle W}(i^\star)$, de la que esta observación es la instancia $W=\{l\}$; y los caracteres con soporte **disjunto** son exactamente no correlacionados. Esa cancelación es la razón de que aparezca $D_l$ y no la función entera. **La instancia del *singleton* también quedó demostrada el 2026-09-25** (`DiscreteDerivativeFromCovariance.v`, `obs16_per_character`, las dos mitades: $\rho^{\lvert U\setminus l\rvert}(1-\rho^2)\chi_{U\setminus l}$ si $l\in U$, y **cero** si no). **Y el ensamblaje se cerró el mismo día** (`Observacion16ClosedForm.v`): la suma por linealidad sobre la expansión de la regla —donde la mitad que se anula borra exactamente los términos que $D_l$ descarta, de modo que la derivada discreta **no se postula en ningún punto de la cadena: es lo que queda**— y el escalar $1/\sqrt n$, explícito y multiplicando los dos lados. La fila pasa a ⊢: general en $n$, en el número de términos, y sin hipótesis de simetría sobre la regla. |
| Proposiciones 13, 16, 17, 18 | ∅ | 13 (imposibilidad del caos acotado escalar) necesita Poincaré–Bendixson, teorema de topología planar no disponible en `Coq.Reals` y no mecanizado en este proyecto; 16/17/18 son, en ese orden, la generalización sin ortonormalidad vía autodominancia de Gram, la bisimulación de Kantorovich, y su extensión a trayectorias — 17 reusa la cota de la propia demostración de 16 sin mecanizar, 18 añade un argumento de primer-tiempo-de-divergencia tampoco mecanizado |
| Lema 2 | ∅ | regularidad del equilibrio vía teorema de la función implícita: necesita ese teorema, no mecanizado en este proyecto |
| Observación 6 | ∅ | no-identificabilidad de $A$ a reglas quietas: análogo matricial de la Observación 2, nunca construido |
| Observación 13 | ∅ | empoderamiento cuantificado leyendo $w$ como política de muestreo, no intentado |

Detalle archivo por archivo, con las técnicas y los nombres de lema exactos: ver el
Material suplementario.

## 7. Conclusión

Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el campo, y que puede seguir jugando sin disolverse ni explotar. Como nada de eso se percibe desde adentro —por **no** identificabilidad en el caso medible, por indecidibilidad en el universal—, saberlo exige perturbarse y mirar la respuesta.

---

> **El paper termina acá.** Lo que sigue son apéndices de profundidad opcional, cuyo
> orden y criterio de reparto declara §6.3. Un lector que sólo quiera la cadena de las dos
> libertades puede parar acá; el hilo de los autómatas celulares —qué reglas son explicables
> por este mecanismo y cuáles sobreviven el redondeo— vive en E, F y L.3–L.4.

## Apéndice A. Símbolos y equivalencias

Esta tabla es el diccionario del paper: para cada símbolo raro que aparezca en el cuerpo,
acá está su significado en una frase y, si existe, su nombre en la literatura que el lector
ya conozca (atención, teoría de campo, sistemas dinámicos). Úsese como referencia de
consulta, no como lectura lineal. Un símbolo, un significado. El vocabulario operativo del cuerpo es la columna izquierda;
las equivalencias de la derecha son puentes de trazabilidad, una lectura a la vez.
(Para nombres propios de otras literaturas —Nash, Reina Roja, GAN, y similares— en vez de
símbolos, ver el Apéndice I.)

| Símbolo | Significado | Equivalente en la literatura |
|---|---|---|
| $p,\ E,\ e_i$ | persona / entorno / región | *life space*, $B=f(P,E)$ (Lewin) |
| $N$ | necesidad (lo que se consulta) | *query* $Q$ (Vaswani) |
| $C_i$ | condiciones (claves) | *keys* $K$ (Vaswani) |
| $V_i$ | virtudes | *values* $V$ (Vaswani) |
| $S/C$ | $S=V\cdot N$ (subjetividad), $C$ (condiciones) — Definición 2 | Nota: dos lecturas, no confundir — (a) §2.1, componentes del eslogan conducta $=(V\cdot N)/C$; (b) §4/Apéndice C, la misma notación reaparece como partición percepción/acción de la inferencia activa (Friston, 2010) — mismo símbolo, dos particiones |
| $\alpha$ | valencia (afinidad $\langle N, C_i\rangle$) | *valence* (Lewin) |
| $T$ | temperatura del *softmax* ($T=\sqrt d$ en el *transformer*; $T\to 0$: regla dura, Apéndice F) · Nota: en Apéndice K.14, únicamente, $T$ es el horizonte temporal del teorema de *tracking*, no temperatura | escala $1/\sqrt{d_k}$ (Vaswani); temperatura (física estadística) |
| $b$ | conducta = vector de transformación | *output* / conexión residual (Vaswani) |
| $Z,\ \mathcal{F}$ | partición del *softmax* / energía libre $\mathcal{F}=-\ln Z$ | *partition function* / *free energy* (Jaynes; Friston) |
| $H$ | entropía de Shannon de la conducta, $-\sum_i w_i\ln w_i$ | (Shannon, 1948) · Nota: entropía ≠ complejidad; esta $H$ (entropía, espacio de estados) $\neq$ $H$ (Hessiano congelado por bloques, espacio de reglas, Apéndice L, Proposición 11) |
| $\langle s\rangle,\ \langle/s\rangle$ | nacimiento / muerte (tokens; Apéndice D) | juego finito / infinito (Carse) |
| $\lambda',\ \mu'$ | identidad / norma (parámetros de diseño, §2.2) | auto-destilación / *teacher* EMA (aprendizaje profundo) · Nota: $\lambda'$ **sí** determina un espectro propio —el bloque de auto-destilación tiene autovalores $1$ y $1-(\lambda'+\beta)$, con $\beta$ la tasa de la media móvil (Apéndice K.4, Observación 5ter)—, pero ninguna identidad con el $\lambda$ de la Definición 5 se prueba aquí: son dos espectros distintos que comparten la intuición de rigidez |
| $s,\ u,\ v$ | brecha / esfuerzo meta / esfuerzo propio (§3) | persecución (Isaacs) |
| $\gamma = u'(v)$ | acoplamiento (§3) | Nota: no la $\beta$ de Richardson (fatiga) ni la de Wald (error II); ≈ coeficientes de reacción (Richardson), pendientes oferta/demanda (Kaldor) |
| $\mathcal{L} = 1-\gamma$ | libertad-de-meta (Definición 4) | — |
| $\lambda$, $\rho(J)$ | autovalor de $E\,p=\lambda p$ / radio espectral del mapa linealizado (§4) | regímenes por $\lvert\lambda\rvert$; estabilidad lineal |
| $\Lambda$ | exponente de Lyapunov máximo (régimen no lineal, Apéndices F–G) | (Oseledets, 1968) · Nota: no confundir con $\rho$; Apéndice B |
| $\theta_X$ | regla del jugador $X$ (capa lenta, Apéndice K): $(W_q^X, W_k^X, W_v^X)$ | parámetros / pesos (aprendizaje); *policy* (multiagente) |
| $\bar g$, $J = S_J + A$ | pseudo-gradiente del juego lento / Jacobiano del juego, partes simétrica ($S_J$) y antisimétrica ($A$) (Apéndice K) | *game gradient / game Jacobian* (Mazumdar et al., 2020); potencial + hamiltoniano (Balduzzi et al., 2018) · Nota: este $J$ (reglas) no es el $J$ de la Prop. 4 (estados); el subíndice de $S_J$ la distingue de la $S=V\cdot N$ de la Definición 2 (Apéndice K.8) |
| $\alpha_{\text{fast}}, \beta_{\text{fast}}, \Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}}$ | pendientes fijas de la capa rápida y su discriminante (Proposición 9, Apéndice K.9) | — |
| $\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$, $\kappa_0$ | frecuencia del ciclo exacto / parte real mínima del espectro de $J$ (Apéndice K.7, Apéndice K.9) | período $2\pi/\omega_{\text{cycle}}$ (Proposición 9(iv)) · Nota: $\kappa_0$ (parte real mínima) $\neq$ $\kappa(P,E)$ (acoplamiento de Clifford, abajo) |
| $N\wedge C_i$, $\langle\cdot\rangle_k$ | conflicto (bivector, grado 2) de la valencia multivector / proyección de grado $k$ (Apéndice L) | producto cuña de Clifford; $\alpha_i=\langle NC_i\rangle_0$ es la valencia de siempre |
| $\iota$, $B_A$ | isomorfismo bivectores↔antisimétricas / bivector de $A$ (Apéndice L, Lema 3, Corolario 3) | Nota: $\iota$ no es una inclusión genérica ni $\rho(J)$; $B$ genérico no es la $B=f(P,E)$ de Lewin (Introducción) |
| $\kappa(P,E)=b^Pb^E$ | acoplamiento de Clifford entre las dos conductas (Apéndice M; propuesta, no demostrada) | Nota: $\langle\kappa\rangle_2$ vive en $\Lambda^2(\mathbb{R}^d)$ (estados), no en $\Lambda^2(\Theta)$ (reglas) — no es $B_A$; $\langle\kappa\rangle_0$ no es $\gamma$ |
| $\Gamma$ | **doble uso, sin relación entre sí — no confundir**: (i) covarianza cruzada $\mathrm{Cov}_t(S^P,S^E)\in\mathbb R^{d\times d}$ (Apéndice A, más abajo en esta tabla) — candidato a "cultura" (propuesta, no demostrada); (ii) $\Gamma(\vec v):=D\vec u(\vec v)\in\mathbb R^{n\times n}$, el Jacobiano de reacción vectorial que generaliza $\gamma=u'(v)$ (Apéndice B, Proposición 5) | distinta de $\kappa=b^Pb^E$ (instante único, Clifford): sin un escalar de $\Gamma$(i) igualado a $\kappa$, $\Gamma$(i) no es antisimétrica en general; vínculo con $\mu'$ es propuesta, no identidad; $\gamma$ (acoplamiento) $\neq$ $\Gamma$(i) (covarianza cruzada) $\neq$ $\Gamma$(ii) (Jacobiano de reacción) — tres objetos distintos, mismo glifo |
| $B_{\text{val}}$ | bivector de valencia $N\wedge C_i$ (Apéndice L, Def. 10) | grado 2 del multivector de valencia; vive en $\mathrm{Cl}(d,0)$ espacio de embedding |
| $B_{\text{game}}$ | bivector del Jacobiano del juego $B_A$ (Apéndice L, Cor. 3) | isomorfo a parte antisimétrica $A$; vive en $\mathrm{Cl}(m,0)$ espacio de reglas $\Theta$ |
| $B_{\text{Lewin}}$ | campo lewiniano $B=f(P,E)$ (Introducción) | notación de origen, no símbolo formal del aparato |
| $\mathrm{Cl}(d,0)$ | álgebra de Clifford sobre espacio de embedding $\mathbb{R}^d$ (Ap. L, Def. 10) | no es $\mathrm{Cl}(m,0)$ espacio de reglas |
| $\mathrm{Cl}(m,0)$ | álgebra de Clifford sobre espacio de reglas $\Theta\cong\mathbb{R}^m$ (Ap. L, Lema 3) | no es $\mathrm{Cl}(d,0)$ espacio de embedding |

## Apéndice B. $\Lambda$, $\rho$ y los límites de la linealización

**Este apéndice explica qué reemplaza al autovalor cuando la linealización deja de valer —lejos de un punto fijo, o en un autómata celular— y por qué los umbrales $\gamma=1$, $|\lambda|=1$ y $\Lambda=0$ del cuerpo —la misma frontera en la rama $\gamma\ge0$, con $\Lambda$ restringido al régimen hiperbólico ($\rho\neq1$)—, más $\kappa_0=0$ del juego lento de reglas (Teorema 1, Apéndice K), son la misma frontera a cuatro escalas: la cuarta se recupera en el límite de paso $\eta_s\to0^+$ y es necesaria, no suficiente, a paso finito.**

El cuerpo mide la libertad-de-continuación con $|\lambda|$ (Definición 5), un objeto que
sólo existe donde el sistema es lineal o se lo puede aproximar como tal cerca de un punto
fijo. Este apéndice responde qué lo reemplaza cuando esa aproximación deja de valer —lejos
del punto fijo, o en un autómata celular, donde no hay ningún operador lineal del que sacar
un autovalor— y traza con precisión dónde termina una noción y empieza la otra.

**El objeto de cada nivel.** Para un operador lineal (o un mapa linealizado en un punto
fijo) el objeto es el radio espectral $\rho = \max|\lambda|$. Para el flujo no lineal a
largo plazo el objeto es el exponente de Lyapunov máximo $\Lambda$, cuya existencia para
casi toda órbita la da el teorema ergódico multiplicativo (Oseledets, 1968). Un AC (autómata celular) es un
mapa no lineal sobre secuencias de símbolos: salvo las reglas aditivas (90, 150,
lineales sobre $\mathrm{GF}(2)$), no hay operador lineal cuyo $\rho$ gobierne la dinámica,
y para las reglas 30 y 110 $\rho$ carece de referente.

**La correspondencia, y dónde se rompe.** $\Lambda = \ln|\lambda|$ vale **sólo** en un
punto fijo hiperbólico ($|\lambda| \neq 1$):

| $\lvert\lambda\rvert$ | linealización | $\Lambda$ |
|---|---|---|
| $<1$ | concluyente: contrae | $\Lambda = \ln\lvert\lambda\rvert < 0$ |
| $=1$ | **inconclusa** | deciden los términos no lineales (variedad central) |
| $>1$ | concluyente: expande | $\Lambda = \ln\lvert\lambda\rvert > 0$ |

Contraejemplo del filo: $x_{t+1} = x_t - x_t^3$ tiene $\lambda = 1$ en $x^\star = 0$ y es
estable, con convergencia polinómica y $\Lambda = 0$; $x_{t+1} = x_t + x_t^3$ tiene el
mismo $\lambda = 1$ y es inestable. Y la corrección a "periódico = $\Lambda = 0$": un
ciclo-$k$ atractor tiene $\Lambda < 0$; sólo la rotación neutra da $\Lambda = 0$. Por eso
los destinos de la Definición 6 se definen por el comportamiento cualitativo, no por
$\Lambda$.

**Tres umbrales, una frontera (cuatro con el juego lento — ver cuarto umbral abajo).** La diagonal de $45°$ ($\gamma = 1$, escalar), el círculo
unidad ($|\lambda| = 1$, operador lineal) y $\Lambda = 0$ (flujo no lineal) son la misma
frontera crítica —entre contraerse y expandirse— a tres escalas crecientes. La Proposición
3 las colapsa exactamente en el caso lineal bilateral; la Proposición 4 fija el peldaño
intermedio; en general se usa el objeto propio de cada escala, con las salvedades de la
tabla de arriba. Este colapso vale en la rama $\gamma\ge0$; para $\gamma<0$ el Corolario 1
la separa —$\gamma=-1$ da $|\lambda|=1$ por rotación neutra, no por el mismo cruce escalar—.

**Un cuarto umbral: el nivel de las reglas.** El juego lento (Definición 7, Apéndice K)
añade una cuarta escala a la misma frontera, con su propio objeto: $\kappa_0 :=
\min_{\lambda\in\mathrm{spec}(J)}\mathrm{Re}\,\lambda$ (Teorema 1, Apéndice K.7), con
$J=D\bar g(\theta^*)$ el Jacobiano del juego de reglas. Considérese la discretización de
Euler, a paso $\eta_s$, de la EDO lenta $\dot\theta=-\bar g(\theta)$ cerca de $\theta^*$
—exactamente el objeto que el Apéndice K.14 ya muestra que el iterado real de la
Definición 7 rastrea, con error $O(\eta_s/\eta+\eta_s)$—: linealizada, es
$\theta_{t+1}-\theta^*\approx M(\theta_t-\theta^*)$ con $M:=I-\eta_sJ$, el mismo tipo de
mapa discreto $E$ de la Definición 5, un piso más arriba, con $\theta$ en el papel de $p$.
Para cada autovalor $\lambda$ de $J$, con autovalor correspondiente $\mu=1-\eta_s\lambda$
de $M$, álgebra elemental de complejos da
$$|\mu|^2 = 1-2\eta_s\,\mathrm{Re}\,\lambda+\eta_s^2|\lambda|^2 \quad\Longrightarrow\quad
|\mu|<1 \iff \eta_s<\frac{2\,\mathrm{Re}\,\lambda}{|\lambda|^2}\ \ (\mathrm{Re}\,\lambda>0).$$
Esto dice con precisión en qué sentido $\kappa_0=0$ es la misma frontera que $|\lambda|=1$,
un nivel más arriba: $\kappa_0>0$ es **necesario pero no suficiente** para que el
iterado discreto contraiga en todo modo —hace falta además $\eta_s$ menor que ese umbral,
el mismo tipo de cota de paso finito que ya exige cada régimen que cierra la estabilidad rápida de un
jugador a nivel de
estados ($T$ en Apéndice K.3, $\eta^*$ en Observación 11): nunca gratis, ni aquí ni allá—;
en el límite $\eta_s\to0^+$ se recupera exactamente $\kappa_0>0$. En el filo mismo,
$\kappa_0=0$, ningún $\eta_s>0$ hace contraer a ese modo linealizado: la misma
inconclusión de la tabla de arriba, ahora a nivel de reglas —deciden los términos no
lineales, igual que en el filo de la Proposición 4—. No es un resultado nuevo, es la
discretización de Euler estándar de un sistema lineal; se nombra aquí para que la
frontera de tres escalas de arriba se lea como lo que es, cuatro.

**Y una vez leída así, $\kappa_0$ admite un precio.** Si $\theta$ hace el papel de $p$ un piso
más arriba, entonces $\kappa_0$ es a la regla lo que el margen de continuación es al estado, y
cabe preguntar qué lo compra. La respuesta es exacta y de una línea: agregar un término
$\tfrac{\mu}{2}\|\theta\|^2$ a la energía —*weight decay*— suma $\mu\theta$ al gradiente lento,
o sea $J\mapsto J+\mu I$, y **eso corre todo el espectro rígidamente**:
$$\kappa_0 \;\longmapsto\; \kappa_0 + \mu .$$
El *weight decay* compra margen de estabilidad de la regla **uno a uno**, y lo hace a precio
fijo: el corrimiento no depende de $J$, de modo que cuesta lo mismo en un juego dócil que en
uno adversarial. En $m=2$, donde la positivo-estabilidad es $\mathrm{tr}>0\wedge\det>0$, eso da
un umbral explícito pasado el cual **cualquier** Jacobiano de juego se vuelve
positivo-estable, y el margen crece con $\mu$ sin saturarse. *(Mecanizado: ver §6.4, Teorema 1.)*

Vale juntarlo con lo de Apéndice K.4: allí el *weight decay* aparece como lo que **repara**
la acotación casi segura, sin lo cual la EDO lenta no es el límite del algoritmo; acá aparece como lo que
**compra** margen sobre esa misma EDO. Es el mismo término haciendo dos trabajos en dos
niveles —hacer válida la reducción, y estabilizar lo reducido—, y tener el precio escrito en
las dos monedas es justamente lo que un marco que dice cuantificar puede ofrecer y una
heurística de entrenamiento no.

<!-- id: a7d06025-c873-4899-bb0a-258f4afb6e8b -->
### B.4 La brecha como observable del espectro — sólo si alineada

La Proposición 4 no contiene la brecha $s$ como coordenada de su Jacobiano. Fuera del caso lineal bilateral ($a=1$, Proposición 3(iv) con $|\lambda_\pm|=\sqrt{|\gamma|}$), la relación general entre $\gamma=u'(v)$ y el espectro del mapa acoplado **no se deriva incondicionalmente** — se deriva sólo bajo una hipótesis con nombre:

> **Hipótesis de alineación.** El funcional de brecha es autovector izquierdo del mapa acoplado. Entonces la brecha tiene tasa propia y esa tasa **es** un autovalor del mapa.

Y es también necesaria: para todo mapa lineal y todo funcional de brecha no nulo, existe una función de transición $u$ con $s_{t+1}=u(s_t)$ —lineal o no— **si y sólo si** el funcional es autovector izquierdo; sin alineación, el vector $(-h_2,h_1)$ anula la brecha pero no su imagen, y $u(0)$ tendría que valer dos cosas. Es la no identificabilidad de la Observación 2 vista desde el otro lado. Mecanizado en el caso lineal $2\times2$ en las dos direcciones (§6.4); dimensión general y caso no lineal ∅.

La consecuencia es una restricción **falsable** sobre cualquier medición (condicional): **si alineado, la tasa propia de la brecha es un autovalor del mapa acoplado** — no puede caer fuera del espectro. El volumen real de contrastación depende de en qué unidades se lee la brecha, y conviene declararlo. Con la brecha **sin pesos** —los dos jugadores comparados en unidades crudas, $h=(1,-1)$— la ecuación del autovector fuerza $\gamma=1$ y $\mu=-1$: la alineación sólo sería contrastable en la frontera, un conjunto de medida cero. Pero leída en las unidades del propio juego, $h=(1,-\sqrt{\gamma})$, la alineación vale para **todo** $\gamma>0$, con tasa $\mu=-\sqrt{\gamma}$ —la de la Proposición 3(iv)— que anula el polinomio característico, y con $|\mu|\neq1$ en todo el interior. El funcional sigue siendo una brecha: es antisimétrico y se anula exactamente sobre la diagonal reescalada. **Alineación y cruce quedan entonces desacoplados** —la frontera sigue en $\gamma=1$ mientras la hipótesis pasa a contrastarse en un conjunto de medida plena—, y las dos mitades están mecanizadas, incluido el bicondicional que confina a la brecha sin pesos (§6.4); para $\gamma<0$ no hay brecha alineada real; en la instancia *softmax* la alineación es de **diseño** (§4.6), de modo que la medición disponible acota cuánto la mueve el acoplamiento no planeado —residuo $\propto\eta\mu'$, con los dos cruces biseccionados por separado y un gasto medido de $2\times10^{-4}$ de ese presupuesto, constante sobre $22\times$ en $\mu'$; Apéndice J—, que es una proposición distinta de la falsabilidad de la hipótesis. La cantidad restringida es esa tasa, no $\gamma=u'(v)$: en el caso bilateral $|\lambda_\pm|=\sqrt{|\gamma|}$ (Proposición 3(iv)), y $\gamma$ mismo es raíz de su propio polinomio característico sólo en $\gamma\in\{0,1\}$ (mecanizado con el contraejemplo $\gamma=4$, espectro $\{2,-2\}$). En la única instancia *softmax* de este trabajo no cae fuera: la tasa de la brecha de §4.6 coincide con un autovalor del Jacobiano medido a $10^{-4}$ en el multiplicador —un $0.3\,\%$ en tasa a norma baja—, con la desalineación residual proporcional a la norma $\mu'$ (Apéndice J). Y la frontera misma se mide ahí: la tasa cambia de signo exactamente donde el multiplicador cruza el círculo unitario —tasa $=0$, $R_0=1$, $|\lambda|=1$: tres lecturas de un cruce—, no donde la tasa vale $1$, que es un número de la unidad de tiempo. Sin la hipótesis, la brecha no es observable del espectro — no hay contradicción, sólo no-identificación.

**Qué reemplaza a $\lambda$ cuando $E$ es lineal pero no tiene autovector real útil.** La
Definición 5 asume tácitamente que $E$, cerca del punto fijo, tiene al menos un autovector
real —el caso genérico es que no lo tenga—, por tres razones independientes, cada una con
su propio sustituto:

- **Autovalor complejo** ($E$ real, sin dirección real invariante): la persona no se
  disuelve ni explota en línea recta, **rota/espirala**; $|\lambda|$ sigue decidiendo el
  destino tomando el módulo del autovalor complejo, sólo que ya no hay una dirección fija
  que preservar sino un plano que gira. El Corolario 1 ya ilustra este régimen exacto
  ($\gamma<0$: "los autovalores son imaginarios").
- **$E$ defectuosa** (menos autovectores que dimensiones, bloques de Jordan): el sustituto
  es el **autovector generalizado**, $Ep_k=\lambda p_k+p_{k-1}$ (cadena de Jordan); la
  identidad no se preserva limpio, se preserva **con deriva** hacia el eslabón anterior de
  la cadena.
- **$E$ no cuadrada** (espacio-persona $\neq$ espacio-entorno) o **no normal**
  ($EE^{\top}\neq E^{\top}E$ — el caso genérico de la atención, que no es simétrica): no
  hay autovalor que leer directamente; el objeto es el **valor singular** ($Ev=\sigma u$,
  SVD). La consecuencia más filosa: incluso con $|\lambda|<1$ en todo punto, un operador no
  normal puede amplificar **transitoriamente** antes de contraer —la **reactividad**
  (Neubert y Caswell, 1997) es $\lambda_{\max}\!\big(\tfrac12(E+E^{\top})\big)$, la misma
  forma que la parte simétrica $S_J$ que la Proposición 7 ya usa para acotar $J=S_J+A$, sólo
  que aplicada acá a $E$ en vez de a $J$—: cuantifica exactamente el hueco entre "estable a
  largo plazo" y "seguro paso a paso". El mismo objeto es, bajo otros nombres, ~40 años
  anterior en análisis numérico/control (la **abscisa numérica** o **norma logarítmica**,
  Dahlquist, 1958; Lozinskii, 1958–59) y aparece también en ciencia de redes explicando
  amplificación transitoria no-normal (Asllani y Carletti, 2018) — tres campos, el mismo
  autovalor.

**El mismo hueco, ahora desarrollado, al nivel del esfuerzo.** $\gamma=u'(v)$
(Definición 4, §3) asume tácitamente lo que la Definición 5 asume para $|\lambda|$: que el
esfuerzo propio y la reacción del entorno viven en el mismo espacio —hoy unidimensional,
$v,u\ge0$ escalares por §3.1—. Si $\vec v,\vec u$ generalizan a vectores de dimensión
distinta, $D\vec u(\vec v)$ deja de ser escalar y pasa a ser una matriz Jacobiana no
necesariamente cuadrada, por la misma razón que $E$ puede serlo —la misma sustitución por
valores singulares de arriba—. El caso cuadrado ($\dim\vec v=\dim\vec u=n$) sí se
desarrolla a continuación, como cuarta instancia de un principio que ya aparece tres veces
en el marco bajo distintos nombres —§3.2, Apéndice K.11 y Apéndice C; no la familia más
amplia de "cuatro anclas" de Apéndice F.5, que comparte el nombre y la moral pero no esta
forma matemática precisa (F.5 mismo las mantiene distintas)—.

> **Principio (medición por perturbación, forma general).** Sea $f:\mathbb R^p\to\mathbb
> R^q$ de clase $C^1$, $x_0$ un punto de operación, $\Phi(x):=Df(x)\in\mathbb
> R^{q\times p}$. **(a)** *No identificable en reposo*: observar $f(x_0)$ solo no revela
> $\Phi(x_0)$ —para cualquier $K\in\mathbb R^{q\times p}$, $\tilde
> f(x):=f(x_0)+K(x-x_0)$ coincide con $f$ en $x_0$ y tiene $D\tilde f(x_0)=K$ arbitrario.
> **(b)** *Medición exacta, sondeo infinitesimal eje por eje*: para $l=1,\ldots,p$,
> $\lim_{\Delta\to0}\big(f(x_0+\Delta e_l)-f(x_0)\big)/\Delta$ da exactamente la columna
> $l$ de $\Phi(x_0)$; ensamblando las $p$ columnas se obtiene $\Phi(x_0)$ sin promediar.
> **(c)** *Medición por par finito, exacta sólo si $p=q=1$*: el TVM (Teorema del Valor
> Medio) escalar da $f(x_2)-f(x_1)=f'(\xi)(x_2-x_1)$ puntual; para $p$ o $q>1$ sólo
> sobrevive la versión promediada del TFC (Teorema Fundamental del Cálculo),
> $f(x_2)-f(x_1)=\bar\Phi(x_2-x_1)$ con
> $\bar\Phi:=\int_0^1\Phi\big(x_1+t(x_2-x_1)\big)\,dt$ —exacta como identidad, pero
> $\bar\Phi$ no es, en general, $\Phi$ en ningún punto del segmento. **(d)** *Cuando
> $p=q$*: $\Phi=S+A$, parte simétrica/antisimétrica —cita la Proposición 7, no se
> re-prueba.

Cuatro instancias del mismo principio, como sustituciones de $(p,q,f,x_0)$ —no un
resultado nuevo cada vez, el mismo argumento a distinta escala:

| Instancia | $p{=}q$ | $f$ | $x_0$ | Ruta usada |
|---|---|---|---|---|
| §3.2 (Definición 3/4, Proposición 2) | $1$ | $u(\cdot)$ | $v_0$ | (a) Observación 2; (c) Proposición 2, exacta por ser $p=q=1$ |
| Apéndice K.11 (Observación 6, Proposición 10) | $p=m,\,q=n$ (única fila donde $p\ne q$: $x^*:\mathbb R^m\to\mathbb R^n$, Definición 7, no $p=q=m$) | $x^*(\cdot)$ | $\theta_0$ | (a) Observación 6; (b) Proposición 10, eje por eje —ruta (b) no exige $p=q$— |
| Apéndice C (fluctuación-disipación) | $d$ | $b(\cdot)$ | $N_0$ | (a) trivial —$\mathrm{Cov}_w(V,C)$ es cerrada, no exige sondeo—; (d) $S+A$ vía Proposición 7 |
| Proposición 5, a continuación (γ vectorial) | $n$ | $\vec u(\cdot)$ | $\vec v_0$ | (c) primero, exacta como promedio; (b) disponible sin explotar |

<!-- id: 4b07ec5c-e9ee-4b60-aea4-33aa18e942ca -->
> **Proposición 5 (el test de dos niveles, caso vectorial).** Sea $\vec u(\cdot)$ de
> clase $C^1$ en un entorno de $[\vec v_1,\vec v_2]\subset\mathbb R^n$, con
> $\Gamma(\vec v):=D\vec u(\vec v)\in\mathbb R^{n\times n}$ generalizando $\gamma=u'(v)$.
> Por la parte (c) del Principio,
> $$\vec u(\vec v_2)-\vec u(\vec v_1) = \bar\Gamma\,(\vec v_2-\vec v_1), \qquad
> \bar\Gamma:=\int_0^1\Gamma\big(\vec v_1+t(\vec v_2-\vec v_1)\big)\,dt,$$
> una identidad **exacta**, insesgada para el Jacobiano **promediado a lo largo del
> segmento** $\bar\Gamma$ —se pierde la lectura puntual $\xi$ del caso escalar (Proposición
> 2), no la insesgadez—. Reconstruir $\Gamma$ completo (no sólo $\bar\Gamma\delta$) exige
> $n$ sondeos independientes por la parte (b) del Principio, uno por eje —el costo de
> sondeo ya declarado para el caso escalar, ahora escalando con $n$—. Cuando $\vec v,\vec
> u$ viven en el mismo espacio ($\Gamma$ cuadrada), $\Gamma=S+A$ por la parte (d) del
> Principio (Proposición 7) —la misma dicotomía contracción/rotación aplicada al esfuerzo
> en vez de al juego de reglas.
> **Qué se generaliza y qué no.** Lo que pasa al caso vectorial es el **Jacobiano** y su
> partición $S+A$, no un margen escalar: la lectura informal de $\mathcal{L}=1-\gamma$ como
> *«progreso neto por unidad de esfuerzo»* exige además una norma sobre $\vec v$ —decidir
> qué cuenta como *una unidad* de esfuerzo cuando el esfuerzo tiene $n$ componentes—, y este
> paper **no elige ninguna**. No hace falta: la generalización que el marco usa es
> espectral/estructural, y el espectro no depende de la norma.
> *(Acompaña, no reemplaza, a la Proposición 2: el caso escalar sigue siendo exacto y más
> simple para la instancia que motiva el marco. Formalizado en Coq: partes (b),
> (c) y (d) del Principio, incluida la identidad TFC vectorial de arriba —
> sólo la parte (a) —no identificabilidad en reposo, una observación
> algebraica de una línea— queda sin mecanizar, a propósito.)*

Cuando la identidad no es una sola dirección sino un **subespacio** de comportamientos, el
objeto que la preserva no es un vector propio sino una matriz $P$ cuyas columnas generan un
subespacio invariante: $EP=PM$, con $M$ la dinámica reducida dentro de ese subespacio —el
autovector es el caso $\dim=1$ ($M$ escalar)—. Las cuatro sustituciones son álgebra lineal
estándar, no resultados de este paper; se nombran aquí para que la Definición 5 no dé a
entender que $|\lambda|$ es la única lectura posible del "vuelve en mi misma dirección".

## Apéndice C. Tres lecturas de la misma computación

La conducta de la Definición 1 es un solo objeto con tres relecturas equivalentes. La
identidad de la Observación 1 se lee, término a término, como atención, como un ciclo de
codificación predictiva y como un promedio térmico. Conviene separar dos cosas que la tabla
pone en columnas vecinas. Las filas de física estadística y de Bayes son **identidades
exactas** (se derivan abajo). La columna de **codificación predictiva** es un diccionario
de **modelado**, no una identidad derivada acá; lo que lo hace algo más que una analogía
impuesta desde afuera es que Friston mismo conecta su marco de inferencia activa con la
atención de los *transformers*, argumentando que ésta funciona porque codifica
implícitamente un modelo generativo no-markoviano (Parr, Pezzulo y Friston, 2025) —un
vínculo grueso, propuesto por terceros, no una derivación término a término.

| Componente | $(V\cdot N)/C$ (campo) | Atención (Vaswani, 2017) | Codificación predictiva (Friston, 2010) | Física estadística |
|---|---|---|---|---|
| necesidad / consulta | $N$ | *query* $Q=W_q\,p$ | **prior** / predicción | campo aplicado (sesga las energías) |
| condiciones / opciones | $C$ | *keys* $K=W_k\,e_i$ | hipótesis / datos sensoriales | **microestados** $i$ |
| virtudes / contenido | $V$ | *values* $W_v\,e_i$ | consecuencia de cada hipótesis | **observable** $O_i$ |
| afinidad / valencia | $\alpha_i=\langle N,C_i\rangle$ | $Q K_i^{\top}$ | (log)verosimilitud | energía $-E_i$ (con $E_i=-\alpha_i$) |
| escala | $T$ | escalado $1/\sqrt d$ ($T=\sqrt d$) | precisión | **temperatura** $T$ |
| pesos | $w_i=e^{\alpha_i/T}/Z$ | *softmax* | **posterior** = minimizador de $\mathcal{F}[q]$ | distribución de **Boltzmann** |
| numerador $S=V\cdot N$ | $\sum_i e^{\alpha_i/T}V_i$ | numerador sin normalizar | evidencia $\times$ virtud | $\sum_i e^{-E_i/T}O_i$ |
| división $/C$ | $Z=\sum_j e^{\alpha_j/T}$ | normalizador *softmax* | **evidencia** $p(y)$ | **función de partición** $Z$; $\mathcal{F}=-\ln Z$ |
| conducta $b=S/Z$ | $(V\cdot N)/C$ | $\operatorname{softmax}(QK^{\top}/T)\,V$ | **media posterior** (percepto) | **promedio térmico** $\langle O\rangle$ |
| actualización | $p_{t+1}=p_t+\eta\,b_t$ | conexión residual | actualizar el prior / **inferencia activa** | relajación al equilibrio |

Las identidades que sostienen la tabla son exactas: el *softmax* es una distribución de
Gibbs, $Z$ es una función de partición (a la vez la evidencia bayesiana $p(y)$), $b$ es
una media posterior y un promedio térmico, y $\mathcal{F} = -\ln Z$ es la energía libre
(el puente entropía↔partición es Jaynes, 1957). Una salvedad de escala: con la
temperatura dimensional $T$ y energías $E_i = -\alpha_i$, la energía libre es
$\mathcal{F} = -T\ln Z$; la forma compacta $\mathcal{F} = -\ln Z$ vale en la convención
adimensional $T=1$ con energías escaladas $E_i = -\alpha_i/T$. Difieren en el factor $T$ y
no se mezclan.

**El filtro rápido es KL-óptimo.** Bajo la lectura de física estadística, la conducta $b=(V\cdot N)/C$ no es sólo una normalización elegida a mano, sino la solución de un problema variacional. Sea $q=(q_1,\ldots,q_R)$ una distribución sobre regiones y $E_i:=-\alpha_i$ la energía; defínase la **energía libre variacional** como $\mathcal{F}[q]:=\sum_i q_i E_i - T(-\sum_i q_i\ln q_i)$ (energía esperada menos $T$ por la entropía). Entonces: (1) el *softmax* $w_i=e^{\alpha_i/T}/Z$ es el **único minimizador** de $\mathcal{F}[q]$; (2) el mínimo vale $\mathcal{F}[w]=-T\ln Z$, la energía libre termodinámica ya en la tabla; (3) para toda $q$,
$$\boxed{\;\mathcal{F}[q]-\mathcal{F}[w]\;=\;T\cdot \mathrm{KL}(q\,\Vert\,w)\;\ge\;0\;}$$
con igualdad syss $q=w$ — la desigualdad de Gibbs / Donsker–Varadhan (Jaynes, 1957; ver también Amari, 2016). Esto confirma que el numerador $S=V\cdot N$ suministra el término de *evidencia*×*virtud*, y la división $/C=/Z$ **es** el costo entrópico/KL de comprometerse con la distribución $w$. **Nota:** esta $\mathcal{F}$ es la *entrópica* del régimen softmax real; el régimen linealizado de Apéndice K.2 usa una $\mathcal{F}$ *cuadrática* complementaria, no conflictiva. *(Verificación mecánica: §6.4.)*

**La respuesta es la covarianza (fluctuación-disipación).** La conducta $b$ responde a la
necesidad $N$ exactamente como un observable de física estadística responde a un campo
aplicado: $\partial b/\partial N = (1/T)\,\mathrm{Cov}_w(V,C)$, con
$\mathrm{Cov}_w(V,C):=\sum_i w_i V_iC_i^{\top} - b\,\langle C\rangle_w^{\top}$ la
covarianza bajo la propia distribución de atención $w$ entre las virtudes $V$ y las
claves $C$ — el teorema de fluctuación-disipación / respuesta lineal (Kubo, 1957),
aplicado término a término al renglón "campo aplicado" de la tabla; instancia cerrada
—sin sondeo, $\mathrm{Cov}_w(V,C)$ se deriva del propio *softmax*— del principio general
de medición por perturbación (Apéndice B). El bloque que la
genera, el Jacobiano del softmax $\partial w/\partial\alpha=(1/T)(\mathrm{diag}(w)-ww^{\top})$,
es a la vez la covarianza del indicador bajo $w$ y la información de Fisher de la
familia exponencial con parámetro natural $\alpha/T$ (Amari, 2016) — el mismo Jacobiano
que aparece en la literatura de redes neuronales como la derivada del *softmax* (Bridle,
1990). Es el principio de medición por perturbación (§3.2) un piso más abajo, con
$\gamma=u'(v)$ en vez de una covarianza (variable distinta, mismo principio): sin
perturbar deliberadamente el insumo, la sensibilidad no se revela desde una sola
medición a insumo constante. Verificado en Coq (caso
escalar, 0 admits), sin límites informales.

**El denoiser exacto de un modelo de difusión es esta misma atención.** Para la
distribución empírica de dos puntos $\{+1,-1\}$ convolucionada con ruido gaussiano de
varianza $t$ (proceso de difusión hacia adelante $dx_t=dw_t$), la media posterior exacta
de Tweedie $\hat x_t(x)=\mathbb E[x_0\mid x_t=x]$ —que es también el score exacto vía
$s_t(x)=(\hat x_t(x)-x)/t$ (Chen, 2026)— es literalmente la conducta $b$ de la Definición
1 instanciada con dos regiones ($C_+=+1,C_-=-1$), virtudes $V_+=+1,V_-=-1$ y temperatura
$T=t$: $\hat x_t(x)=\tanh(x/t)=w_+\cdot(+1)+w_-\cdot(-1)$, con $w_\pm$ el *softmax* usual.
La identidad general —para $N$ puntos, el mismo cálculo da
$\hat x_t(x)=\sum_iw_i(x)\mu_i$— es la fórmula de Tweedie estándar (Efron, 2011) y
coincide, término a término, con la regla de actualización de las redes de Hopfield
modernas (Ramsauer et al., 2020): la equivalencia score-exacto↔atención no es una
observación nueva de este párrafo, ya es un resultado publicado del que la Definición 1
hereda una instancia gratis. **Nota de honestidad:** esta instancia exacta,
$V_+=1,V_-=-1$, es la misma que usa la Observación 7 para mostrar que la estabilidad rápida es **falsa**
—su punto fijo $p^*=0$ es repulsor, $F'(0)=1+\eta/T>1$ para todo $\eta,T>0$—: la
identidad más vistosa de este apéndice vive dentro del conjunto de parámetros donde la
estabilidad rápida —la hipótesis que el Teorema 1 necesita, Apéndice K.13— falla; y ese
conjunto **no es un punto**: la Observación 8 lo extiende a una bola abierta alrededor de
$V=C$, y §6.4 registra otros dos modos de fallo —multiestabilidad saciada y ausencia de
equilibrio—. Dos
consecuencias no requieren demostración nueva: la
Proposición 1 ($T\to0$) ya implica que el denoiser colapsa a memorización exacta del
vecino más cercano cuando $t\to0$, y la entropía $H(w)$ ya mide, sin ecuación adicional,
el "efecto de interpolación" de Chen (2026) (interpolación = $H(w)$ alta; memorización =
$H(w)\to0$). El parámetro de suavizado $\delta$ que Chen (2026) introduce para
regularizar el score aprendido **no** es este mismo $T$ —deforma la forma de la función
de respuesta, no la escala— y queda fuera de esta identificación. Verificado en Coq
(caso $R=2$, 0 admits); el caso $R$ general queda citado, no
re-probado aquí, como el resto de las lecturas de esta tabla.

<!-- id: 3afef2fc-0b83-46b4-9a8c-6f1daec27b07 -->
> **Observación 3 (la conducta es el término de selección de Price).** En un
> instante fijo, con $\bar V := \frac1R\sum_i V_i$ la media no ponderada de las
> virtudes y $\mathrm{Cov}(w,V):=\frac1R\sum_i w_iV_i-\bar w\bar V$ ($\bar w=1/R$), la
> conducta $b=\sum_iw_iV_i$ de la Definición 1 satisface
> $$b = \bar V + R\cdot\mathrm{Cov}(w,V),$$
> el término de selección de la ecuación de Price (Price, 1970) aplicado
> literalmente, no por analogía, a un instante fijo. La identidad vale para cualquier
> $w_i\ge0$ con $\sum w_i=1$, no sólo *softmax*; no se extiende aquí a la versión
> diacrónica (comparar $b_{t+1}$ contra $b_t$), que es estructuralmente análoga pero
> no la misma fórmula, ni a una relación con $\gamma$ — ambas quedan fuera del
> alcance de esta observación. *(Demostración: Apéndice G.2.)*

<!-- id: 72ffb0d2-8613-4d57-9670-4af74d7978ab -->
> **Observación 4 (cómo cambia la subjetividad).** La versión diacrónica que la
> Observación 3 dejó fuera de alcance sí tiene forma cerrada. Con
> $\Delta w_i:=w_i(t{+}1)-w_i(t)$, $\Delta V_i:=V_i(t{+}1)-V_i(t)$ (y $\sum_i\Delta w_i=0$,
> pues los pesos suman 1 en ambos instantes),
> $$\Delta b=\underbrace{R\cdot\mathrm{Cov}(\Delta w_i,V_i(t))}_{\text{selección}}+\underbrace{\sum_iw_i(t{+}1)\,\Delta V_i}_{\text{transmisión}},$$
> la forma completa de Price —selección más transmisión (Price, 1970)— obtenida por
> sumación por partes, exacta para pasos finitos. El término de transmisión exige
> $\Delta V_i\neq0$, es decir que $W_v$ cambie; pero $W_v$ está fijo a escala rápida
> (§2.2), y la Observación 5 (Apéndice K) prueba que el flujo de reglas lento tampoco lo toca
> ($\nabla_{W_v}\mathcal{F}=0$). El término de transmisión es, por lo tanto, **idénticamente
> cero** en las dos escalas de tiempo que este paper desarrolla: todo el cambio de $S$ es
> **selección pura**. (La Observación 5 prueba $\nabla_{W_v}\mathcal{F}=0$ para **lo que sea
> que ocupe la ranura de valor**, porque $Z$ no la contiene; leerlo como "el repertorio de
> **virtudes** es fijo" usa además que las virtudes son lo que ocupa esa ranura, cosa que da
> la Proposición 1 —la salida del autómata es la salida de la regla— y no la Observación 5
> sola.) y su tasa —la respuesta de $b$ al movimiento de la necesidad
> $N=W_qp$— es exactamente la covarianza de fluctuación-disipación de más arriba,
> $\partial b/\partial N=(1/T)\,\mathrm{Cov}_w(V,C)$. El único canal que sí activa la
> transmisión —agregar o quitar un token del repertorio $\{V_a\}$ mismo— se trata como
> trasfondo aquí y se desarrolla en el Apéndice H.8 (la red de $S$: qué mueve, y qué no
> mueve, el repertorio de virtudes). *(Demostración: Apéndice
> G.3.)*

**La covarianza tiene una compañera del lado-virtud.** La dispersión de las virtudes bajo
la propia atención, $\mathrm{Var}_w(V):=\sum_iw_i\|V_i-b\|^2=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2$
(identidad de varianza de Gini), le da a la métrica $c(a,b):=\|V_a-V_b\|$ del Apéndice
H.8 un rol dinámico: con lectura atada $W_v=W_k$ (luego $V=C$),
$\mathrm{tr}\,\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$, de modo que la sensibilidad de
fluctuación-disipación tiene traza igual a la mitad de la longitud-de-arista cuadrática
media de la red de virtudes,
$\mathrm{tr}\,(\partial b/\partial N)=(1/2T)\sum_{i,j}w_iw_j\|V_i-V_j\|^2$. Verificado en Coq (0 admits).

**Nota, de pasada.** Toda esta tabla está construida de exactamente dos primitivas:
$\exp$ (en los pesos $w_i=\exp(\alpha_i/T)/Z$ y en $S=\sum_i\exp(\alpha_i/T)V_i$) y $\ln$
(en $\mathcal{F}=-\ln Z$ y en $H=-\sum w_i\ln w_i$).

**La moneda es la información.** Los pesos $w$ son una distribución; su entropía
$H(w) = -\sum_i w_i \ln w_i$ (Shannon, 1948) mide cuán enfocada ($H$ baja) o difusa ($H$
alta) es la conducta, y la temperatura la regula: el límite $T \to 0$ de la Proposición 1
es $H(w) \to 0$, la conducta máximamente enfocada. Minimizar el error es minimizar la
sorpresa $-\ln p(y)$. Con un aviso que importa: **la entropía no es la complejidad**. La
entropía máxima es ruido (caos) y la nula es orden congelado; la complejidad-marginal del
Apéndice E vive en entropía intermedia. Por eso "más entropía" no es "más libre": la
libertad-de-continuación está en el filo, no en el caos. El mismo patrón —el rincón frío,
$H(w)\to0$, no es un óptimo sino un borde— tiene un eco empírico directo, en un dominio
distinto (dinámica de **aprendizaje**, no la conducta $b$ de un paso): Zhai et al. (2023)
documentan que el colapso de la entropía de atención durante el entrenamiento de
*transformers* **desestabiliza** el propio entrenamiento, y proponen una
reparametrización espectral ($\sigma$Reparam) precisamente para evitarlo. No es una
identificación formal —Zhai et al. miden entropía a través de *pasos de gradiente*, este
párrafo mide entropía *dentro de* un paso—, pero es evidencia externa e independiente de
que el filo del *softmax* es real, no sólo metáfora del marco.

**El límite opuesto recupera cardinalidad.** Cuando $T\to\infty$, $\alpha_i/T\to0$,
$w_i\to1/R$, y $H(w)\to\ln R$: la regla de cardinalidad de Pattanaik y Xu (1990) —contar
opciones— es exactamente el límite de temperatura infinita del conteo efectivo
$e^{H(w)}$ de este campo; a $T$ finita, $e^{H(w)}\le R$, y contar opciones sobreestima la
libertad en la medida exacta en que la atención está concentrada — la misma simetría que
la Proposición 1 en el otro extremo del eje ($T\to0$ da el autómata celular clásico). Y
una opción añadida $e_{R+1}$ no vale $+1$ sino $\varepsilon\|V_{R+1}-b\|$ —su propio peso
de atención, $\varepsilon=e^{\alpha_{R+1}/T}/(Z+e^{\alpha_{R+1}/T})$, por su distancia a
la conducta vigente—: se anula tanto si la opción es inatendible (Sen, 1985)
como si duplica lo ya presente (Sugden, 1998; van Hees, 2004), sin axioma adicional.

**Las dos rutas de la inferencia activa (Friston, 2010) —percepción y acción— se alinean
aproximadamente con los dos términos de $S/C$**, cada una con su acoplamiento y su
libertad. La alineación **no** es exacta, y §4 dice por qué: $\alpha$ vive en las dos
mitades, el único parámetro exclusivo del numerador es $W_v$, y el contraste que sí es
exacto es el de la Observación 5bis —enrutamiento contra paso de valor—. Son dos ejes
distintos y no hay que superponerlos.

## Apéndice D. Vida como secuencia: precisiones y empoderamiento

La lectura de $p_{t+1}=p_t+\eta\,b_t$ como secuencia autoregresiva —$\langle s\rangle$
nacimiento, $\langle/s\rangle$ muerte, life2vec como instancia real entrenada sobre esa
estructura— está en §4.4, con la precisión sobre qué entrena life2vec exactamente
(*encoder* BERT, mortalidad como *fine-tuning downstream*, no un objetivo generativo).
Este apéndice da dos precisiones más a esa misma lectura, igual de no vinculantes para
el cuerpo, usando la
entropía $H(w)=-\sum_i w_i\ln w_i$ de la conducta ya definida en el Apéndice C.
**$\langle s\rangle$** es el extremo de **máxima incertidumbre**: nada aún se decidió
sobre qué será la trayectoria, y la distribución de pesos más honesta sobre ese "todavía
no sé" es la de máxima entropía compatible con las restricciones del campo —$H(w)$ en su
techo—. **$\langle/s\rangle$** es el extremo opuesto, de **máxima certeza**: un estado
absorbente (vacío, Definición 6, o explosión) ya no tiene nada por decidir, $H(w)\to0$. La
vida, en esta lectura, es el tránsito de la incertidumbre máxima a la certeza máxima; lo
que ocurre en el medio es precisamente la banda donde $H(w)$ ni es $0$ ni su techo —la
misma banda central de §4.4 y el Apéndice E.1—.

> **Nota (seguir jugando es maximizar opcionalidad, no sólo sobrevivir).** "Seguir
> jugando" (Carse, 1986) nombra el desenlace —no disolverse ni explotar—, pero no dice
> **para qué**. Una lectura más afilada: el objetivo no es sólo *continuar*, es
> **maximizar la opcionalidad** —cuántos futuros distintos siguen alcanzables—, lo que la
> teoría de control formaliza como **empoderamiento** (*empowerment*): la capacidad del
> canal **actuación–percepción**, entre las acciones propias y lo que el agente después
> **percibe**,
> $$\mathfrak{E} := \max_{p(\text{acción})} I(\text{acción}_{1:k}\,;\,\text{sensor}_{t+k}),$$
> el máximo, sobre cómo elijo actuar, de la información mutua $I$ (cuánto predice mi acción
> mi propia percepción futura — si predice mucho, tengo control real; si predice poco, da lo
> mismo lo que haga) entre mis próximas $k$ acciones y el estado de mis sensores al llegar
> (Klyubin, Polani y Nehaniv, 2005; para el tratamiento canónico, Salge, Glackin y Polani,
> 2014). El canal termina en el **sensor** y no en el estado del mundo: esa centralidad en el
> agente es lo que hace de $\mathfrak{E}$ una medida de control *propio* y no de influencia
> objetiva, y es la razón por la que se define sin referencia a ninguna tarea.
> Es coherente con —y más afilado que— "seguir jugando": un estado absorbente
> ($\langle/s\rangle$) tiene opcionalidad nula ($\mathfrak{E}=0$, nada de lo que se haga
> cambia el futuro), mientras que sostenerse en la banda central (§4.4) mantiene
> $\mathfrak{E}>0$. La opcionalidad máxima posible está acotada por el tamaño del
> **alfabeto combinatorio** de estados alcanzables, $\mathfrak{E}\le \ln|\mathcal{A}|$ (cota
> estándar de capacidad de canal, Shannon, 1948): más combinaciones distintas del
> diccionario de tokens es, literalmente, más
> techo para la opcionalidad. Leída contra la literatura de medición de la libertad,
> $\mathfrak{E}\le\ln|\mathcal{A}|$ pone un **tercer descuento** sobre la misma cota de
> cardinalidad que la literatura de conjuntos de oportunidad discute desde Pattanaik y Xu
> (1990), que axiomatizan la regla de contar opciones. Las objeciones clásicas a esa regla
> son dos y distintas: que las opciones no son igual de **diversas**, y que no todas se
> **valoran** igual (Sen, 1985). El descuento de $\mathfrak{E}$ no es ninguna de las dos:
> es de **controlabilidad** —cuántas de esas opciones el agente puede efectivamente
> alcanzar—. $\ln|\mathcal{A}|$ es la cardinalidad nominal del conjunto alcanzable a $k$
> pasos y $\mathfrak{E}$ es cuánto de esa cardinalidad se ejerce, que es un eje propio y no
> una reescritura de la objeción de Sen. Es una **propuesta de lectura**, no un resultado: no se
> prueba aquí que $\mathfrak{E}$ gobierne ninguna de las dinámicas del cuerpo, ni que
> coincida con $1-\gamma$ o con $|\lambda|$ —comparte sólo la intuición de "cuánto margen
> de maniobra queda"—. Un vínculo cuantitativo entre $\mathfrak{E}$ y $H(w)$, condicionado
> a una lectura adicional de $w$, se desarrolla en el Apéndice L.3 (Observación 13).

## Apéndice E. La clasificación teoría-independiente

Esta clasificación se ilustra principalmente con autómatas celulares, pero cubre sistemas
guiados por reglas en general; no es una segunda teoría corriendo en paralelo a Apéndice K, es
un mapa del estado del conocimiento sobre la pregunta que Apéndice K resuelve por completo sólo
para el caso lineal-cuadrático. E.1–E.3 no usan nada del cuerpo —E.4 sí, $\gamma$ y el
Corolario 1—. Clasifica los
sistemas guiados por reglas —autómatas, mapas acoplados, dinámicas de aprendizaje— y
registra, celda por celda, el estado del conocimiento. La teoría de las dos libertades
entra recién al final, como una lectura sobre este mapa.

El objeto mínimo es un estado $x$ y una regla $\varphi$ con $x_{t+1} = \varphi(x_t)$.

<!-- id: e6b97a10-1dbd-4782-931c-105661bbea16 -->
### E.1 El eje de destinos

Cualquier sistema guiado por una regla que se repite en el tiempo termina en uno de un
puñado de finales cualitativos, sin importar de qué sistema se trate: se apaga, se estanca
en un punto, cae en un ciclo, sostiene una complejidad persistente, se vuelve caótico pero
acotado, o escapa sin límite. Esta sección nombra esos seis finales y los ordena en un eje.

<!-- id: 12ecc9d2-c308-49f3-abfa-968ce7335aa2 -->
> **Definición 6 (destinos cualitativos).** Sea $\varphi: X \to X$ un mapa sobre un espacio
> métrico y $O(x)$ la órbita de $x$. Se distinguen seis **destinos**:
> **vacío** (la órbita converge a un estado degenerado designado: el tablero homogéneo, el
> origen), **atractor-fijo** (converge a un punto fijo no degenerado), **ciclo** (cae en
> una órbita periódica, o es atraída por una), **complejidad-marginal** (acotada,
> no eventualmente periódica, con estructuras localizadas persistentes que interactúan),
> **caos-acotado** (acotada, con sensibilidad exponencial a condiciones iniciales,
> $\Lambda > 0$) y **escape** (la órbita no está acotada: sale de todo conjunto acotado).

Candidato de lectura para el **atractor-fijo**, no desarrollado aquí: los **puntos
focales** de Schelling (1960) —una opción que todos eligen sin comunicarse, sólo porque se
destaca— como equilibrio de coordinación al que converge un juego de dos reglas
heterogéneas sin que nada en el marco las coordine explícitamente.

Una honestidad de entrada: la complejidad-marginal es la clase peor definida del eje, y se
usa como etiqueta descriptiva, no como invariante calculable. No es un defecto reparable
con más cuidado: la pertenencia a las clases de comportamiento de un autómata celular es
indecidible (Culik y Yu, 1988), de modo que ninguna definición efectiva podría partir el
eje con exactitud. El estatus de cada celda se marca precisamente por eso.

Dos destinos son, además, imposibles por construcción según el bloque: el escape lo es en
todo sistema de estados finitos (Lema 1, más abajo); el caos-acotado lo es para el juego
lento de reglas escalar, $\theta\in\mathbb{R}^2$ (Proposición 13, Apéndice L) —dos
imposibilidades estructurales, una por cada extremo del eje, cerrando cada una un bloque
distinto de la tabla de E.3.

Las dos columnas extremas son muerte —disolución y explosión, los $\langle/s\rangle$ del
Apéndice D—; la vida es la banda central.

**$\Lambda$ y $|\lambda|$ ordenan el eje pero no lo particionan.** Cuatro hechos
elementales: el vacío ($\Lambda \to -\infty$) es un subcaso de contracción y lo separa el
atractor, no $\Lambda$; un ciclo atractor de un mapa tiene $\Lambda < 0$, no $\Lambda = 0$
(sólo la rotación neutra da $\Lambda = 0$); ciclo neutro y complejidad-marginal comparten
$\Lambda \approx 0$; caos-acotado y escape tienen ambos $\Lambda > 0$ y los separa la
acotación. El discriminador real es el destino cualitativo; $\Lambda$ es la brújula, no la
frontera (Apéndice B).

<!-- id: e41510d1-c767-4a21-ad66-8f141ac7209b -->
> **Lema 1 (acotado implica eventualmente periódico).** Si el espacio de estados $X$ es
> finito y $\varphi$ es determinista, toda órbita es eventualmente periódica. En particular,
> el destino escape es imposible.
> *(Demostración: Apéndice G.10.)*

<!-- id: e12ddff5-097c-44a5-9371-5d895990a639 -->
### E.2 El eje de reglas

Tres preguntas binarias sobre la regla: ¿**discreta** (autómata) o **continua** (mapa
suave, pesos)? ¿**estática** o **adaptativa** (cambia en el tiempo)? ¿**homogénea** (una
regla compartida) o **heterogénea** (dos reglas distintas sobre un sustrato compartido)?
Las filas se agrupan en dos bloques: discreto (F1–F4) y continuo (F5–F8).

<!-- id: 8194a3be-11e0-415b-a076-e214d182c7f6 -->
### E.3 Las tablas

Marcas epistémicas: **⊢** demostrado (con referencia) · **~** conjetura · **≈** heurística
o evidencia empírica · **∅** vacío (no explorado) · **—** imposible por construcción. (§6.4
reusa `⊢`/`∅` para un eje distinto —mecanización en Coq, no demostración en prosa— y
añade `◐`: no asumir que una celda `⊢` aquí es también `⊢` allá.) Cada
celda afirma: *existe un ejemplar de esta combinación, con este estatus*. Si una celda
lleva dos marcas, son dos afirmaciones distintas (detalladas en las notas).

> **Nota de alcance para ≈.** Las marcas `≈` en las celdas de **caos-acotado** y **c-marginal** de las filas **F2** (dos AC fijos distintos) y **F4** (co-adaptación discreta) se refieren a **ejemplares específicos reportados en la literatura** (ver Notas de cada fila), no a teoremas sobre la clase completa. Por ejemplo: F2 ciclo ≈ = híbridos 90/150; F2 caos-acotado ≈ = mezclas desordenadas; F4 ciclo ≈ = AC evolucionados con sincronización; F4 c-marginal ≈ = cómputo por partículas. (F8 caos-acotado usa `~`, no `≈` —conjetura, no evidencia empírica— vía el análogo de replicadores acoplados de Sato y Crutchfield, 2003, análogo de aprendizaje evolutivo que **no prueba** caos para gradientes de atención; fuera del alcance de esta nota.)

**Bloque A — reglas discretas.** Por el Lema 1, en alfabeto y tablero acotados la columna
escape es imposible; se deja en `—` para hacer la imposibilidad explícita. Por eso la
regla 30 es caos-acotado, nunca escape.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F1** 1 AC fijo | ⊢ | ⊢ | ⊢ | ⊢ ~ | ≈ ~ | — |
| **F2** 2 AC distintos | ∅ | ∅ | ≈ | ∅ | ≈ | — |
| **F3** barrido de parámetro | ≈ | ≈ | ≈ | ≈ ~ | ≈ | — |
| **F4** adaptativa·heterogénea | ∅ | ∅ | ≈ | ≈ | ∅ | — |

Notas del bloque A. **F1** (Conway/Wolfram): vacío = regla 128 se apaga; atractor-fijo =
*still life*; ciclo = *blinker*; c-marginal = regla 110 y *Life* —la universalidad de la
regla 110 es teorema (⊢, Cook, 2004), la lectura "marginal ↔ cómputo" es conjetura (~,
Langton, 1990; objetada)—; caos-acotado = regla 30, donde $\Lambda > 0$ es medición
empírica (≈) y la aperiodicidad es problema abierto (~, Wolfram, 2002). **F2** (dos reglas
fijas distintas): los AC no uniformes dan ejemplares empíricos —ciclos largos en híbridos
aditivos 90/150 (≈), dinámica desordenada en mezclas (≈)—; lo inexplorado (∅) es la
interfaz espacial de dos reglas; la versión escalar de la interacción está probada
(Corolario 1, ⊢). **F3** (barrido de una regla compartida): el barrido de
Wolfram/Langton; sus fases son empíricas (≈) y el borde suma la conjetura "borde ↔
cómputo" (~, objetada por Mitchell, Hraber y Crutchfield, 1993). **F4** (reglas discretas
que co-adaptan): existe por vía evolutiva —AC evolucionados por algoritmo genético
(Mitchell, Hraber y Crutchfield, 1993) y la programación celular de Sipper (1997), con
sincronización (→ ciclo, ≈) y cómputo por partículas (→ c-marginal, ≈)—; sólo la vía por
gradiente está mal formada (no hay gradiente sobre reglas discretas); el resto queda ∅,
no —.

**Bloque B — reglas continuas.** El estado no está acotado: el escape aplica.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F5** 1 mapa fijo | ⊢ | ⊢ | ⊢ | ⊢ ≈ | ⊢ | ⊢ |
| **F6** 2 mapas fijos | ~ | ⊢ | ~ | ∅ | ~ | ⊢ |
| **F7** barrido / aprendizaje | ~ | ⊢ | ⊢ | ⊢ ≈ | ⊢ | ⊢ |
| **F8** co-aprendizaje | ∅ | ⊢ | ⊢ | ∅ | ~ | ⊢ |

Notas del bloque B. **F5**: punto fijo, ciclo atractor (logístico $r=3.2$) y escape son
estándar (⊢); el caos acotado en mapas suaves es teorema —parámetros de medida positiva
con $\Lambda>0$ en la familia logística (⊢, Jakobson, 1981) y atractor extraño de Hénon en
dimensión 2 (⊢, Benedicks y Carleson, 1991)—; en c-marginal hay dos afirmaciones: el
inicio del caos en el punto de acumulación del doblaje de período está probado (⊢,
Feigenbaum, 1978; prueba de Lanford, 1982) y leerlo como "complejidad tipo Clase 4" es
heurística (≈). **F6**: el punto fijo acoplado y el escape del caso lineal son la
Proposición 3 (⊢, ahora para pendientes reales arbitrarias); ciclo y caos acoplados quedan
~. **F7**: el barrido continuo de un parámetro es el ejemplar canónico y ahí casi todo es
teorema (Feigenbaum, Lanford, Jakobson); la lectura de aprendizaje aporta convergencia
convexa y divergencia con paso grande (⊢); los ciclos y el caos *de aprendizaje* siguen
siendo ~. **F8** (dos reglas continuas que co-adaptan — la frontera): la Proposición 9
(Apéndice K) resuelve el caso lineal-cuadrático y puebla tres celdas con teorema: atractor-fijo
(⊢, régimen $\beta_{\text{fast}} - \alpha_{\text{fast}} < 2$), ciclo (⊢, órbitas cerradas exactas en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$; ciclo
**neutro**, no atractor) y escape (⊢, $\beta_{\text{fast}} - \alpha_{\text{fast}} > 2$). El caos de dinámicas de
aprendizaje acopladas tiene respaldo en **replicadores acoplados** (Sato y Crutchfield, 2003), que exhiben caos en el análogo de aprendizaje evolutivo; **no prueba** caos para gradientes de atención, pero sugiere la misma patología (rotación adversarial $A \neq 0$ en $J$). Precisión de alcance: para reglas **escalares** ($m_P=m_E=1$, el caso que resuelve la
Proposición 9) el caos acotado está **excluido**, no sólo abierto —Poincaré–Bendixson, Proposición 13 (Apéndice L)—; la marca `~` de esta celda vive enteramente en $m\ge3$.

<!-- id: dff0584a-5860-4c31-bee7-d30c4bce551f -->
### E.4 El eje de interacción y la lectura del proyecto

Las columnas miden el destino de la trayectoria. La **interacción** entre dos subsistemas
tiene otro eje: el acoplamiento $\gamma = u'(v)$, que exige **dos** jugadores acoplados
para estar siquiera definido. Las ocho filas ya tienen esa estructura de dos jugadores
incluso cuando el eje de reglas de Apéndice E.2 las cuenta como "una sola regla
compartida" —el AC de un solo tablero de F1/F5 se lee, per Apéndice F.1, como **tablero**
$=E$ y **patrón** $=P$ compartiendo esa única regla, dos jugadores igual—, así que
$\gamma$ está definido en las ocho filas, comparta la regla la fila (F1, F3, F5, F7; ver
Apéndice F.1, donde ya está presente con una sola regla compartida) o no (F2, F4, F6,
F8) — la **heterogeneidad** de reglas no es lo que activa $\gamma$, ya está activo por
tener dos jugadores; lo que cambia con la heterogeneidad es si esos dos jugadores pueden
tener curvas de reacción $u,v$ distintas o comparten una sola. En el caso bilateral afín,
el Corolario 1 lo resuelve por completo, signo incluido.

Qué revela el mapa. Lo demostrable se concentra en F1 (regla única fija) y F5/F7 (mapas
suaves): territorio de Wolfram y de la teoría clásica de sistemas dinámicos. Las
conjeturas se apilan en el borde (c-marginal) y en las filas adaptativas. Los vacíos
dominan las filas heterogéneas: la interfaz espacial de dos reglas (F2) sigue por
cartografiar, y en el co-aprendizaje (F8/F4) el caso lineal-cuadrático de Apéndice K abre tres
celdas con teorema; su banda central y su caos siguen abiertos. En una frase: sabemos casi
todo de una regla fija; de varias reglas que cambian, ahora lo local y lo LQ.

La lectura del proyecto, separada del mapa: la libertad-de-continuación es el eje de
columnas (máxima en la banda central, muerte en los extremos, §4.4); la libertad-de-meta
es el eje de interacción (Corolario 1); la fila F8 —y su sombra discreta F4— es el
juego lento de reglas: su teoría local está en Apéndice K (Teorema 1, Proposición 9) y lo que
falta, en §5.

## Apéndice F. Ejemplo trabajado: autómatas celulares y atención a temperatura cero

Todo lo anterior tiene un modelo donde se lo ve correr. En un autómata celular (AC) el
**tablero** es el entorno $E$; un **patrón** —un subconjunto de celdas— es la persona $P$;
la **regla** de cada jugador es su subjetividad $S = V \cdot N$ (la tabla de la regla es
$V$ indexada por las condiciones-vecindario) y su **forma** es $C$. El acoplamiento
$\gamma$ no es la regla: es la sensibilidad de la respuesta del entorno que la regla
induce, presente ya con una sola regla compartida.

<!-- id: 33acb515-8c1b-457d-bf3c-630a9b110bb7 -->
### F.1 El puente exacto

La Proposición 1 (§2.3) —el AC clásico es atención a temperatura cero, con su
demostración en Apéndice G.11— vive en el cuerpo, con la ilustración de Conway y
la Figura 2. Este apéndice da el alcance exacto y lo que la construcción no cubre.

Tres salvedades hacen falta para la identidad: (i) el AC **reemplaza** el estado ($p_{t+1} = b$); la conexión residual es la
versión suave; (ii) la construcción usa **dimensión de comparación y dimensión de valor distintas** —las
claves son one-hot en $\mathbb{R}^m$ y las virtudes son escalares, $\varphi(i)\in A$—, que es justamente
lo que la Definición 1 permite al no atar $d_v$ a $d$; esa separación no es un detalle de conveniencia,
porque es la que fuerza que la tabla de reglas ocupe la ranura de valor y no la de clave; (iii) la identidad exige que las claves cumplan una condición de
autodominancia de Gram (Apéndice L, Proposición 16) —cualquier familia de vectores
unitarios **distintos** la cumple, no hace falta ortogonalidad; sin ella (claves no
unitarias mal escaladas, por ejemplo) el $\arg\max$ puede no recuperar la regla, aun con
claves linealmente independientes. A $T > 0$ la igualdad se
rompe y el objeto correcto es una **métrica de bisimulación** (Larsen y Skou, 1991; Ferns,
Panangaden y Precup, 2004): la distancia principista entre la conducta blanda y su sombra
dura, como función de $T$. La Proposición 16 (Apéndice L) da el generador explícito de esa
distancia —una cota exponencial en $T$ con tasa fijada por el bivector mínimo de
conflicto— y un umbral $T^\star$ por debajo del cual una lectura de redondeo la colapsa a
$0$ exactamente; la Proposición 17 (Apéndice L) construye, sin redondeo, la métrica de
Kantorovich plena para el kernel de un paso —distancia exacta, sin brecha de
optimización— y muestra que domina la cota de la Proposición 16; la Proposición 18
extiende esa distancia a trayectorias completas de tablero acotado, con la misma tasa
exponencial. El tablero no acotado queda abierto (§5).

El Apéndice L generaliza la valencia a un multivector de Clifford y muestra (Proposición 15)
que su grado 2 —el "conflicto" entre necesidad y condición— se anula exactamente en el
acierto de este límite, cuantizado a norma 1 en cualquier error: generalizar no mueve el
puente duro; lo que se agrega es la contribución de errores en el régimen blando, cuantificada
tanto en la entropía agregada (Observación 12) como en la métrica de Kantorovich de un paso
(Proposición 17).

Persona y tablero pueden portar reglas distintas —una atención cada uno—; el AC clásico de
regla única es el caso en que coinciden.

> **Corolario (cambio de $S$ en el rincón determinista $T\to0$).** En el límite de
> temperatura cero de la Proposición 1, los pesos colapsan a una selección dura,
> $w_i\to\mathbb 1[i=i^\star]$ con $i^\star=\arg\max_i\langle N,C_i\rangle$, y la conducta
> se vuelve una **virtud única**, $b=V_{i^\star}$. La subjetividad deja de ser una media
> ponderada y pasa a ocupar un **vértice** del repertorio de virtudes; su cambio en el
> tiempo es un **paseo discreto**: mientras el estado $p$ permanece en una celda
> poliédrica del espacio de estados, $i^\star$ no cambia y $S$ es constante; al cruzar
> una de las fronteras lineales $\langle W_qp,C_i-C_j\rangle=0$ (lineal en $p$, porque
> $\alpha_i-\alpha_j$ lo es), el ganador conmuta y $S$ **salta** de $V_{i^\star}$ a
> $V_{j^\star}$, con magnitud de salto $\|V_{j^\star}-V_{i^\star}\|$ —exactamente la
> distancia de edición ponderada por embedding $c$ del Apéndice H.8—. En este régimen la
> subjetividad no cambia por reponderación gradual sino por **transiciones de argmax**
> sobre los nodos de la red de $S$, y la métrica $c$ de esa red mide el tamaño de cada
> transición: la misma temperatura que colapsa aquí la atención al autómata celular
> convierte, en el régimen suave (Observación 4, Apéndice C), el salto-de-nodo
> discreto en un flujo de reponderación continuo.

<!-- id: 7ba518c8-ef9d-44f1-8055-0989bd7b6431 -->
### F.2 La escalera de memoria

El puente vale nivel por nivel de memoria, y en cada nivel los dos lados caen en la misma
clase computacional.

| memoria | *transformer* | autómata celular | clase común |
|---|---|---|---|
| acotada (contexto finito) | autómata finito | tablero acotado | estados finitos ⇒ eventualmente periódico (Lema 1) |
| no acotada (contexto = cinta) | Turing-completo | tablero no acotado | universal |

> **Hecho 1 (Pérez, Barceló y Marinković, 2021; versión previa 2019).** El *transformer* con memoria
> externa no acotada es Turing-completo. La prueba exige precisión aritmética arbitraria y
> atención dura.

> **Hecho 2 (Cook, 2004).** La regla 110, en tablero no acotado, es Turing-completa.

La advertencia que la escalera necesita: la Turing-completitud del Hecho 1 es una
idealización. Un *transformer* fijo de precisión logarítmica cae en TC⁰ —circuitos de
umbral de profundidad constante (Merrill y Sabharwal, 2023)—: los modelos reales viven
varios peldaños abajo. En el nivel finito, el Lema 1 pone nombre al "acotado ⇒ sin escape"
del bloque A: no sólo no escapa; cae en un ciclo.

> **Nota (la escalera como instancia computacional de la libertad-de-meta, informal).**
> $C$ es el harness —el entorno de ejecución y su memoria (§1)—, y extender el propio
> contexto o herramientas es, en el sentido informal de la pregunta que abre §3 ("¿puedo
> cambiar el mundo a mi favor?"), una acción sobre $C$. No es una instancia probada de
> $\mathcal{L}=1-\gamma$: la Definición 4 opera sobre la curva de reacción $u(v)$ de un
> juego de esfuerzo escalar, y la escalera de memoria no define ese $v$ ni ese $u$ —la
> conexión es de vocabulario, no una identidad—. Lo que sí es exacto es el efecto: subir
> un peldaño (memoria acotada → no acotada) no es una mejora gradual sino un salto de
> clase computacional entera (autómata finito → Turing-completo, Hecho 1), y un agente
> que acumula herramientas o memoria externa —un LLM con harness creciente, por
> ejemplo— atraviesa ese salto de forma medible. La escalera cuantifica el efecto
> discreto de un tipo de acción sobre $C$ que la Definición 4 no fue construida para
> medir.

<!-- id: 23ca5e33-9ad7-4f87-bccd-3429537c1d69 -->
### F.3 Las clases de Wolfram: alineación heurística

En el *Game of Life* (Gardner, 1970) cada concepto del marco tiene su patrón: un *glider*
es locomoción pura; un *still life* es $b \to 0$, punto fijo; un oscilador es una órbita
periódica; un cañón de *gliders* posterga $\langle/s\rangle$ indefinidamente (crece su
**soporte**, no su magnitud: no es inestabilidad dinámica); una semilla es
$\langle s\rangle$ y la extinción es $\langle/s\rangle$.

Wolfram (1984, 2002) clasificó el comportamiento asintótico de los AC en cuatro clases,
que **se alinean** con los destinos del Apéndice E —Clase 1 → vacío; Clase 2 → atractor-fijo o
ciclo; Clase 3 → caos-acotado; Clase 4 → complejidad-marginal— (Figura 2). La alineación
es heurística, no una equivalencia, y tres precisiones la acotan. Primera: el objeto del
régimen es $\Lambda$, no el radio espectral (el AC es no lineal; Apéndice B); y por el
Lema 1 la Clase 3 es caos **acotado**, nunca escape. Segunda: $|\lambda| = 1$ es necesaria
y no suficiente para la Clase 4 —un *blinker* es un modo periódico neutro y es Clase 2—.
Tercera: la asociación Clase 4 ↔ borde del caos ↔ computación es la conjetura de Langton
(1990), puesta en cuestión por Mitchell, Hraber y Crutchfield (1993): al evolucionar AC
para computar, las reglas capaces no se concentraron en el valor crítico predicho. La
universalidad de la regla 110 (Hecho 2) es un hecho computacional independiente de
cualquier medida de marginalidad dinámica. El debate sigue abierto treinta años después
—Teuscher (2022) documenta problemas de reproducibilidad en los estudios fundacionales y
la falta de consenso— y una instancia muy reciente lo conecta, por primera vez,
directamente con *transformers* reales: Zhang et al. (2024/2025) entrenan LLMs sobre
reglas de autómata celular de complejidad variable (clasificación de Wolfram) y encuentran
un punto óptimo de complejidad intermedia que correlaciona con capacidad de razonamiento
*downstream* — evidencia reciente, específica y débil, pero a favor de la propia intuición
Clase 4↔cómputo de este documento, no sólo la objeción de 1993 en contra.

![**Figura 2. Los cuatro regímenes de Wolfram.** Diagramas espacio-tiempo de cuatro autómatas celulares elementales evolucionados desde la **misma** condición inicial aleatoria (el tiempo baja; celda viva = tinta). Ordenados por el signo del exponente de Lyapunov máximo $\Lambda$: orden (Clases 1–2, $\Lambda\le 0$), el **borde** (Clase 4, regla 110, $\Lambda\approx 0$) y caos acotado (Clase 3, regla 30, $\Lambda>0$). El signo de $\Lambda$ en cada clase es lectura empírica de esta simulación (≈), no un teorema —para la regla 30 en particular $\Lambda>0$ es medición, no prueba (Apéndice E.3, nota F1)—; las reglas mismas son exactas y deterministas: es una simulación, no un esquema. Protocolo reproducible (script en Material suplementario): semilla 7, ancho $121$, $90$ pasos, frontera periódica, misma condición inicial para las cuatro reglas; el signo de $\Lambda$ mostrado es heurística de la literatura de clasificación (Wolfram), no medido en esta figura por *damage spreading* ni por Jacobiano.](../artifacts/fig2_ca_regimes.png){width=100%}

<!-- id: 3627369e-ebb1-4a9f-aae7-4f51e084ed03 -->
### F.4 Existencia de regla no es alcanzabilidad

Para cualquier conjunto finito de pares (condición → virtud deseada) existe una regla que
los ajusta: la interpolación de Lagrange da un polinomio por los puntos (forma baricéntrica
estable: Berrut y Trefethen, 2004), y toda tabla de regla booleana es un polinomio sobre
$\mathrm{GF}(2)$ (su forma normal algebraica; las reglas aditivas 90 y 150 son exactamente
las lineales). Pero infinitas reglas pasan por la misma muestra finita y divergen fuera de
ella: es la subdeterminación de Kripke (1982). Y ajustar la muestra es estrictamente más
débil que alcanzar un estado-meta **como atractor** y retenerlo: esa alcanzabilidad es una
afirmación aparte, y queda abierta (§5).

<!-- id: 3659414d-94da-4acd-8573-96c8662c0b18 -->
### F.5 Irreducibilidad: cuatro anclas distintas

Wolfram llama irreducibilidad computacional al hecho de que, para saber qué hará un
sistema así, no hay atajo: hay que correrlo —un límite sobre sistemas **decidibles**:
simular sí termina y sí responde, sólo que ningún método lo adelanta—. Los Hechos 3–4
que siguen prueban algo **más fuerte**, no una instancia de lo mismo:
**indecidibilidad** —ningún algoritmo decide, ni corriendo—. Comparten la moraleja
("sin atajo desde afuera del cómputo"), no el teorema; no se funden aquí en una sola
irreducibilidad:

> **Hecho 3 (Turing, 1936).** El problema de la parada es indecidible.

> **Hecho 4 (Culik y Yu, 1988).** La pertenencia de un AC a las clases de comportamiento
> de Wolfram es indecidible.

El eslogan exacto es **"predecir exige correr"** —nunca "verificar exige correr":
verificar un resultado dado puede ser mucho más barato que recomputarlo—. Y son **cuatro
anclas distintas** del mismo principio de medición por perturbación (§3.2), no dos: la
de la Observación 2 y la Proposición 2 es **identificabilidad** —a esfuerzo constante no
se lee la pendiente; se remedia variando $v$—; la irreducibilidad de Wolfram citada arriba
es **falta de atajo** dentro de lo decidible —se remedia simulando, nunca calculando de
antemano—; la de los Hechos 3–4 es **indecidibilidad** —sin remedio general, ni
perturbando ni simulando indefinidamente—; y una cuarta, de un dominio distinto pero el
mismo argumento: Wolfram (2026, *Towards a Theory of Bugs*) nota que la irreducibilidad
computacional implica que un programa puede coincidir con su especificación en toda
entrada probada y fallar en una posterior —ningún número de tests pasados certifica
ausencia de *bug*, tal como ninguna medición a esfuerzo constante certifica $\gamma<1$
(Observación 2) ni ninguna corrida finita certifica la clase de Wolfram de un autómata
(Hecho 4)—, la misma familia de precedente externo que §6.2 ("Precedente ruliológico del
Lema 1") ya usa para el argumento de *pigeonhole* del Lema 1. Cuatro remedios distintos (sondear / simular /
aceptar que no lo hay / testear sin certificar), un límite cada vez más duro, teoremas
independientes. La
afirmación central del trabajo —la
libertad se mide, no se siente— recibe aquí su respaldo más duro. La misma afirmación,
un piso más arriba en el juego de reglas, es Apéndice K.11.

<!-- id: 46027b36-5c2d-4296-a9e7-24d62fa085bc -->
### F.6 El puente, verificado: una instancia numérica completa

> **Estatus: verificación numérica de las Proposiciones 16–17, no un resultado nuevo.**
> Esta subsección corre la construcción de la Proposición 1/16 contra instancias reales y
> enumerables —autómatas elementales ya nombrados en F.2/F.3 (Reglas 110, 30) y el propio
> *Juego de la Vida* de Conway (F.3, Figura 2)— y confirma numéricamente que las cotas ya
> demostradas se sostienen, con el mismo espíritu que §4.6/Apéndice J hace para la
> instancia *softmax* continua. Todo número es regenerable (Material suplementario). La
> explicación de *por qué* ciertas reglas nunca fallan el redondeo, para ningún $T>0$, es
> la Proposición 21 (Apéndice L).

Las claves de esta subsección —para un vecindario de $n$ bits— son los vértices del cubo
$\{-1,+1\}^n$ normalizado. No son ortonormales, así que el resultado aplicable es la
Proposición 16 (autodominancia de Gram), no la construcción one-hot de la Proposición 1. Dos claves cuyas triplas de bits difieren en $k$
posiciones tienen $\langle C_i,C_j\rangle=(n-2k)/n$; el máximo sobre $j\neq i$ ocurre en
$k=1$ (el vecino de Hamming más cercano), y por vértice-transitividad del cubo esto es
uniforme sobre las $2^n$ claves, dando la brecha de autodominancia de Gram de la
Proposición 16 en forma cerrada:
$$g(n) = 1 - \frac{n-2}{n} = \frac{2}{n}\qquad\text{(exacto, uniforme, todo }n\text{)}.$$
El caso elemental 1D de F.1–F.3 es $n=3$ ($g=2/3$); el vecindario de Moore del Juego de la
Vida (una celda más sus 8 vecinas) es $n=9$ ($g=2/9$). Ambos verificados por cómputo
directo, no sólo por la fórmula.

Con $V_{\max}=1$, $\delta_A=2$ (alfabeto $\{-1,+1\}$), la Proposición 16(iii) da
$T^\star=g/\ln(4(m-1)/\delta_A)$: $T^\star\approx0.2526$ para el caso elemental
($m=8$), $T^\star\approx0.0321$ para el Juego de la Vida ($m=512$). Barrido completo
—los **8** vecindarios del caso elemental (Reglas 110 y 30) y los **512** del Juego de la
Vida, sin muestreo— a $T=T^\star$: la cota de la Proposición 16(ii) se sostiene en el
100% de los casos, y el redondeo recupera $F_{CA}$ exactamente en cada vecindario, para
las tres reglas. El margen de conservadurismo de $T^\star$ —la temperatura real a la que
el redondeo empieza a fallar, contra la garantizada— es $3{,}34\times$ para el Juego de la
Vida (regenerable, Material suplementario). Sobre las 256 reglas elementales el barrido
que este proyecto conserva registra **cuántas** reglas no fallan nunca, no el margen regla
por regla, así que la comparación de márgenes entre las dos escalas de vecindario —un
factor $64\times$— queda **sin respaldo regenerable y no se afirma acá**.

*(Metodología completa, ambos scripts y los tres artefactos JSON: Material suplementario.)*

**Sobre esta familia, la capa de atención *es* una capa tanh.** Las claves del cubo tienen
una propiedad que la subsección anterior no usa y que conviene dejar dicha, porque explica
en una línea varios hechos que hasta acá aparecían sueltos. Con $C_j=s(j)/\sqrt n$,
$s(j)\in\{-1,+1\}^n$, y consulta $N$ **cualquiera** —no sólo un vértice—, los pesos
*softmax* **factorizan** por coordenada:
$$w(N)=\prod_{l=1}^{n}P(s_l=\pm1),\qquad \mathbb E[s_l]=\tanh\!\Big(\frac{N_l}{T\sqrt n}\Big),$$
es decir que bajo $w$ las $n$ coordenadas del vecindario son **independientes**. De ahí
$\mathbb E_w[C]=\tanh(N/(T\sqrt n))/\sqrt n$, la covarianza
$\mathrm{Cov}_w(C,C)=\mathrm{diag}\big((1-\tanh^2(N_l/(T\sqrt n)))/n\big)$ es **diagonal**,
y para transporte **lineal** $V=MC$ la conducta queda en forma cerrada,
$$b(N)=\frac{1}{\sqrt n}\,M\,\tanh\!\Big(\frac{N}{T\sqrt n}\Big).$$

Tres cosas se siguen, y ninguna es nueva como hecho —lo nuevo es que dejan de ser
coincidencias—. **Primera**: la factorización por coordenada del núcleo de ruido que la
Proposición 21(i) usa **es** esta independencia, leída en la base de Fourier-Walsh.
**Segunda**: los vértices son especiales porque ahí todos los $|N_l|$ coinciden, de modo
que la diagonal de la covarianza se vuelve **escalar** —fuera de los vértices sigue siendo
diagonal, pero ya no escalar, y las equivalencias limpias que eso permite dejan de valer—.
**Tercera**: con $M$ **diagonal** el sistema se **desacopla**, porque $b_l$ depende sólo de
$N_l$; la capa rápida son entonces $n$ copias independientes del sistema $R=2$ de la
Observación 7, cuya forma cerrada
$b(p)=\tfrac{V_++V_-}{2}+\tfrac{V_+-V_-}{2}\tanh(p/T)$ es el caso $n=1$ de la de arriba.
Es la misma fórmula a $R=2^n$.

*(Alcance: transporte **lineal** —uno no lineal no tiene por qué dar una suma de
$\tanh$—; para $V$ arbitraria sin atadura a $C$ el enunciado aplicable es la Observación
16. Verificado a precisión de máquina para $n=3,4,5,6$, varias $T$ y consultas arbitrarias
—incluidas muy fuera del cubo—; el caso $n=2$ está mecanizado (§6.4). **No** se afirma acá
lo que ese desacoplamiento sugiere sobre heredar la inestabilidad de la Observación 7 al
caso diagonal: eso está argumentado y comprobado numéricamente sobre el Jacobiano, no
demostrado.)*

#### F.6.1 LifeGPT: la medición, y por qué una cabeza no alcanza

**Censo.** En LifeGPT (Berkovich y Buehler, 2025) la atención no es la construcción de la Proposición 1 (una cabeza, claves de configuración) sino **nueve** instancias de la Definición 1 con una región cada una. Veinte lecturas de recolección —17 cabezas distintas de sus 96, tres de ellas con dos desplazamientos cada una— ponen más de $0.4$ de su masa en un único desplazamiento de entrada: diecinueve caen en los nueve del vecindario de Moore, que quedan todos cubiertos, y una en $(2,-1)$, fuera del vecindario y sin costo causal al anularla (exactitud $1.00$). Las mejores llegan a $0.85$–$0.99$, con peso igual sobre un vecino vivo que sobre uno muerto (leen posición, no estado); los desplazamientos causalmente pasados se recogen del lado del *prompt* y los futuros del lado de la salida. La regla totalística vive en los MLP, repartida y redundante:

| Ablación | Exactitud | Nota |
|---|---|---|
| 17 cabezas específicas (las de recolección) | $0.54$ | |
| 17 cabezas al azar | $0.92$–$0.99$ | tres sorteos ($0.99$, $0.92$, $0.99$): media $0.97$, DE $0.04$ |
| 12 MLP | $0.68$ | |
| Peor MLP solo | $0.98$ | ningún MLP solo es necesario |

**Temperatura.** Temperaturas de fusión por cabeza de recolección (celdas interiores) $T_m\in[1.25,2.3]$ (mecanizado, §6.4: $w_t\ge1/(1+me^{-\Delta/T})$, $T_m=\Delta/\ln m$):

| $T$ | Exactitud | Régimen |
|---|---|---|
| $\le1.25$ | $\ge0.998$ | enfriar no daña |
| $1.5$ | $0.94$ | empieza la caída (medido $0.9362$) |
| $2.0$ | $0.73$ | |
| $\ge3$ | meseta $0.65$–$0.67$ | calentar destruye |

$n=96$ cabezas, $m$ rivales por cabeza, $\Delta$ brecha de logits; $T_m$ medida por cabeza, no global. Protocolo: pesos públicos de Berkovich y Buehler (2025) —un solo checkpoint por régimen, sin semillas de entrenamiento propias—, tres grillas de prueba, tres sorteos en la ablación al azar; scripts y artefactos en Material suplementario (ver §6.4, Proposición 1).

**Imposibilidad: por qué la regla no puede vivir en una cabeza.** Tres obstrucciones independientes, y
cada una basta. *(i)* La Proposición 1 pone la configuración del vecindario en la
**consulta**, a través del codificador $\phi$; un *decoder* no tiene ese codificador —en su
primera capa la consulta de una celda conoce sólo su propio estado y su posición—, de modo
que la configuración debe **ensamblarse** antes de poder consultarse. *(ii)* Una recolección
ciega al contenido —que es lo que las 17 cabezas hacen: pesan igual un vecino vivo que uno
muerto— es **afín** en los estados que recoge, mientras que la regla de la Vida no es afín
en el conteo: una celda muerta con $2,3,4$ vecinos vivos da $0,1,0$. La no linealidad tiene
que venir después, y por eso viene en los MLP. *(iii)* Una cabeza que **sí** leyera el
estado de los vecinos tampoco alcanzaría: con claves y valores por estado computa una
función de Möbius del conteo, que es **monótona**, y $0,1,0$ no lo es (mecanizado, §6.4).
Las tres juntas dicen que la arquitectura de LifeGPT no podía realizar la Proposición 1 aun
entrenando perfectamente: lo que mide el censo de cabezas no es un entrenamiento incompleto
sino la factorización que la arquitectura impone.

## Apéndice G. Demostraciones (§2–§4)

Convención de este paper: el cuerpo —§2 a §5— afirma; este apéndice
demuestra. Cada entrada abajo corresponde a un resultado del cuerpo;
el punto de origen en el cuerpo señala hacia acá con
"*(Demostración: Apéndice G.n.)*", el puntero que garantiza que cada enunciado
resuelve a la prueba correcta (el orden de las entradas abajo no sigue estrictamente el
orden de aparición en el cuerpo). Los Apéndices L y M (al final de estos apéndices) siguen esta convención
internamente (afirmación y prueba conviven ahí, dentro de su propio apéndice), así que sus
demostraciones no se repiten aquí. Cuatro excepciones más a "cada entrada es del cuerpo":
G.2 y G.3 prueban las Observaciones 3 y 4, enunciadas en Apéndice C; G.7 prueba la
Observación 5, enunciada en Apéndice K; y G.10 prueba el Lema 1, enunciado en Apéndice
E —las cuatro son verificaciones breves de la misma familia que las demás entradas de
este apéndice, así que viven acá por uniformidad de estilo en vez de duplicarse dentro de
C, E o K.

<!-- id: 07d6f090-b06f-4e49-b6b3-e1f2daa58027 -->
### G.1 Observación 1 (la conducta es atención)

*Verificación.* El término $i$-ésimo de $S/Z$ es $w_i\,V_i$; la componente $i$-ésima de
$\operatorname{softmax}(QK^{\top}/T)$ es $\exp(\alpha_i/T)/\sum_j \exp(\alpha_j/T) = w_i$.
Sumando en $i$, ambas expresiones son $b$. $\square$

<!-- id: 7f1056c2-8239-443a-a337-6d18a6f1aa2d -->
### G.2 Observación 3 (la conducta es el término de selección de Price)

*Demostración.* Sustituyendo la definición de $\mathrm{Cov}$: $R\cdot\mathrm{Cov}(w,V)=\sum_iw_iV_i-R\bar w\bar V=b-\bar V$ (pues $R\bar w=1$), de donde $b=\bar V+R\cdot\mathrm{Cov}(w,V)$. $\square$

<!-- id: 629c87c9-b01a-46d5-b1c0-b8513d9cb41f -->
### G.3 Observación 4 (cómo cambia la subjetividad)

*Demostración.* Sea $\Delta w_i:=w_i(t{+}1)-w_i(t)$, $\Delta V_i:=V_i(t{+}1)-V_i(t)$. Como los pesos suman 1 en ambos instantes, $\sum_i\Delta w_i=0$, luego (mismo argumento que G.2) $\sum_i\Delta w_i\,V_i(t)=R\cdot\mathrm{Cov}(\Delta w,V(t))$. Entonces
$$\Delta b=\sum_iw_i(t{+}1)V_i(t{+}1)-\sum_iw_i(t)V_i(t)=\sum_i\Delta w_i\,V_i(t)+\sum_iw_i(t{+}1)\,\Delta V_i=R\cdot\mathrm{Cov}(\Delta w,V(t))+\sum_iw_i(t{+}1)\,\Delta V_i.$$
$\blacksquare$

<!-- id: 575287c4-5831-4a88-9cf6-5bf8c683fa62 -->
### G.4 Observación 2 (no identificabilidad a esfuerzo constante)

*Formalización.* Para cualquier $g \in \mathbb{R}$, la curva
$\tilde u(v) := u(v_0) + g\,(v - v_0)$ es $C^1$, produce la misma observación en $v_0$ y
tiene $\tilde u'(v_0) = g$.

<!-- id: a9e43780-a0d9-499f-a07b-d76e590d9688 -->
### G.5 Proposición 2 (el test de dos niveles)

*Demostración.* $\mathbb{E}[\Delta\dot s] = [u(v_2)-v_2] - [u(v_1)-v_1] = \Delta u - \Delta v$, de modo que $\mathbb{E}[\hat\gamma] = 1 + \Delta u/\Delta v - 1 = \Delta u/\Delta v$. Por el teorema del valor medio, ese cociente es $\gamma(\xi)$ con
$\xi \in (v_1, v_2)$. $\blacksquare$

<!-- id: 8497154d-6799-4f9f-ac5d-7dcbdf1611e8 -->
### G.6 Proposición 3 (caso lineal bilateral, pendientes reales)

*Demostración.* (i) $\det(M - \lambda I) = \lambda^2 - ac$. (ii) Con $x_t = (v_t, u_t)$ y
$k = (v_0, u_0)$, el sistema es $x_{t+1} = M x_t + k$; si $1 \notin \operatorname{spec}(M)$
—es decir, $ac \neq 1$— existe el único punto fijo $x^\star = (I - M)^{-1}k$, y la
desviación $\delta_t := x_t - x^\star$ satisface $\delta_{t+1} = M\,\delta_t$. Como
$M^2 = ac\,I$, se tiene $\delta_{2m} = (ac)^m\,\delta_0$ y
$\delta_{2m+1} = (ac)^m\,M\,\delta_0$, de donde $\|\delta_t\| \to 0 \iff |ac| < 1$,
$\|\delta_t\| \to \infty$ para $\delta_0 \neq 0 \iff |ac| > 1$, y $\|\delta_t\|$ queda
acotada y sin decaer si $|ac| = 1$; con $ac = -1$, $M^4 = I$. En $ac = 1$, $1 \in \operatorname{spec}(M)$ con multiplicidad $1$ (el otro autovalor es $-1 \neq 1$), luego
$\operatorname{rango}(I-M) = 1$: si $k \notin \operatorname{im}(I-M)$, $x = Mx+k$ no
tiene solución; si $k \in \operatorname{im}(I-M)$, el conjunto de soluciones es la recta
afín $x_0 + \ker(I-M)$ para cualquier solución particular $x_0$ — en ningún caso un punto
aislado. (iii) Componiendo,
$v_{t+2} = ac\,v_t + (a\,u_0 + v_0)$. (iv) Con $a = 1$, $\gamma = c$ y
$|\lambda_\pm| = \sqrt{|c|}$. $\blacksquare$

<!-- id: bb159617-3fd8-40cb-a3ca-31d5d4b05076 -->
### G.7 Observación 5 ($W_v$ no aprende de $\mathcal{F}$)

*Verificación.* $Z_X = \sum_j \exp(\alpha_j^X/T)$ no contiene $W_v^X$ (la dependencia en $W_v^X$ entra sólo por las virtudes $V_i$, que tras el softmax cancelan en el cociente $S/Z$). La derivada es idénticamente cero. $\blacksquare$

<!-- id: 0ab8772e-853e-4e99-8158-815bd6fe56e2 -->
### G.8 Corolario 1 (el eje $\gamma$, con signo)

*Demostración.* Casos de la Proposición 3 con $a=1$. $\blacksquare$

*Concavidad de la frontera (§5, ítem 10).* Con $a=1$, $|\lambda|=\sqrt{|\gamma|}$;
escribiendo $L:=1-\gamma$ (libertad-de-meta) para $\gamma\in[0,1)$, la curva
$|\lambda|(L)=\sqrt{1-L}$ tiene $d^2|\lambda|/dL^2=-\tfrac14(1-L)^{-3/2}<0$ en todo
$(0,1)$: estrictamente cóncava, no lineal. $\blacksquare$

<!-- id: cf01681e-1711-4bf0-af3a-76a2dfa4dae1 -->
### G.9 Proposición 4 (continuación, nivel lineal)

*Demostración.* $\delta_t = J^t \delta_0$ y, por la fórmula de Gelfand,
$\lim_t \|J^t\|^{1/t} = \rho(J)$; esto da (i). Para (ii), sea $\lambda$ un autovalor con
$|\lambda| = \rho(J) > 1$ y $z$ un autovector; si $\lambda$ es real se toma
$\delta_0 = z$, y si es complejo se toma $\delta_0$ la parte real de $z$, con
$\|\delta_t\| \ge c\,|\lambda|^t$ para algún $c > 0$ —y para $\delta_0$ genérico (componente
no nula en ese autoespacio) la misma cota vale, por continuidad del término dominante—.
(iii) es la disyunción genérica de (i) y (ii): fuera del conjunto de medida nula de
direcciones contenidas en autoespacios de módulo estrictamente menor que $\rho(J)$, toda
perturbación no nula sigue el modo de módulo máximo, con el crecimiento polinómico dado por
la forma normal de Jordan de los bloques con $|\lambda| = 1$ cuando $\rho(J)=1$. $\blacksquare$

<!-- id: d5e61459-4793-44e5-8463-80082d958abb -->
### G.10 Lema 1 (acotado implica eventualmente periódico)

*Demostración.* Una órbita en un conjunto finito repite algún estado (casillero); por
determinismo, desde la primera repetición la órbita es periódica. $\blacksquare$

<!-- id: fc06f734-9c52-401d-8fb8-a8f5a9cb6b85 -->
### G.11 Proposición 1 (el AC clásico es atención a temperatura cero)

*Demostración.* Con claves ortonormales, $\alpha_{i^\star} = 1$ y $\alpha_i = 0$ para
$i \neq i^\star$: la brecha entre el máximo y el resto es 1, sin empates. Cuando
$T \to 0^+$, $\operatorname{softmax}(\alpha/T)$ converge al vector one-hot del
$\arg\max$, de modo que $b(T) \to V_{i^\star} = \varphi(\text{vecindario})$. Aplicado
celda a celda, el diagrama conmuta. Ambos sistemas son deterministas, de modo que la
equivalencia de trazas y la bisimulación coinciden aquí (la distinción muerde sólo en el
caso no determinista: Milner, 1989). $\blacksquare$

<!-- id: d90f744d-89a5-4f32-9847-c23a70fb29f9 -->
### G.12 Observación 10, paso de realizabilidad (las covarianzas realizables abarcan $\mathrm{Sym}(d)$)

El álgebra de la Observación 10 —el bicondicional y la unicidad de $c$— está mecanizada
tomando como dado que las covarianzas de rango 1 realizables abarcan $\mathrm{Sym}(d)$.
Ese paso es el que se demuestra acá; no requiere más que $R=2$.

> **Afirmación (realizabilidad).** Sea $W_k$ de rango $d$ y sea
> $\mathcal{C}:=\{\mathrm{Cov}_w(C,C)\}$ el conjunto de covarianzas ponderadas que un campo
> de la Definición 1 realiza al variar el conjunto de regiones $\{e_i\}$, su número $R$, el
> estado $p$ y la temperatura $T$. Entonces $\operatorname{span}\mathcal{C}=\mathrm{Sym}(d)$.

*Demostración.* Tres pasos.

**(1) Las condiciones son libres, porque las regiones lo son.** Un campo no nombra sus
condiciones: nombra **regiones** $e_i$ y lee $C_i = W_ke_i$. Como $\mathrm{rank}(W_k)=d$,
$W_k$ tiene inversa a derecha $W_k^{+}$, y la región $e := W_k^{+}C$ realiza cualquier
condición $C\in\mathbb{R}^d$ prescrita. Elegir las condiciones equivale, pues, a elegir
puntos de $\mathbb{R}^d$ sin restricción — pero por exhibición de la región, no por
supuesto.

**(2) Con $R=2$, la covarianza es un múltiplo positivo de un rango 1 arbitrario.** Tómese
$R=2$ con $C_1=x$, $C_2=y$. Los pesos cumplen $w_1+w_2=1$, y con
$\bar C := w_1x+w_2y$,
$$\mathrm{Cov}_w(C,C)=w_1xx^{\top}+w_2yy^{\top}-\bar C\,\bar C^{\top}
= w_1w_2\,(x-y)(x-y)^{\top},$$
donde la última igualdad usa $1-w_1=w_2$ y $1-w_2=w_1$ para reunir los términos. Por (1),
$v:=x-y$ recorre todo $\mathbb{R}^d$; y $w_1w_2>0$ siempre, porque los pesos *softmax* son
estrictamente positivos. Luego $\mathcal{C}\supseteq\{c\,vv^{\top}: c>0,\ v\in\mathbb{R}^d\}$.

**(3) Los rango 1 abarcan $\mathrm{Sym}(d)$.** Con $\{e_i\}_{i=1}^d$ la base canónica,
$E_{ii}=e_ie_i^{\top}$ ya es de rango 1, y por polarización
$$E_{ij}+E_{ji}=(e_i+e_j)(e_i+e_j)^{\top}-e_ie_i^{\top}-e_je_j^{\top}.$$
Estas $d(d+1)/2$ matrices son una base de $\mathrm{Sym}(d)$, y todas están en el generado
de $\{vv^{\top}\}$. Como el generado admite coeficientes de cualquier signo, la restricción
$c>0$ de (2) no cuesta nada. Por lo tanto $\operatorname{span}\mathcal{C}=\mathrm{Sym}(d)$.
$\blacksquare$

**Por qué basta.** La condición de la Observación 10 es que
$A\,\Sigma\,W_q$ sea simétrica para toda covarianza realizable $\Sigma$. Esa condición es
**lineal y homogénea** en $\Sigma$, de modo que vale sobre un conjunto si y sólo si vale
sobre su generado; y es homogénea en particular bajo el factor positivo $w_1w_2$, que por
lo tanto se divide sin costo. Por la afirmación de arriba, exigirla sobre las covarianzas
realizables es exactamente exigirla sobre $\mathrm{Sym}(d)$ entero, que es la hipótesis
desde la cual el álgebra concluye $A=cW_q^{\top}$ con $c$ único.

*(Verificación: mecanizado en Coq WASM, 0 `Admitted`. Los pesos no se suponen positivos:
se derivan de la positividad de la exponencial sobre la *softmax* de dos regiones tal como
está definida, con $T>0$ exigido. Las regiones $e_1,e_2$ que realizan una dirección
prescrita se **exhiben**, a partir de un testigo de inversa a derecha para $W_k$ —para
$W_k$ cuadrada, ese testigo y $\mathrm{rank}(W_k)=d$ son la misma hipótesis—, y el
enunciado mecanizado cuantifica sobre esas **regiones**, no sobre condiciones elegidas
directamente: es lo que hace que el resultado hable de un campo de la Definición 1.)*

## Apéndice H. Puentes con la literatura externa (propuesta, no desarrollada)

Este apéndice es distinto en estatus de todo lo anterior, en el mismo sentido que el
Apéndice M: no es una reinterpretación de algo ya demostrado, sino un catálogo de
**identificaciones señaladas, no desarrolladas** entre objetos ya definidos en el cuerpo
y objetos con nombre propio en otras literaturas. Cada entrada da la identificación exacta, qué
traería desarrollarla, y qué falta para que deje de ser una observación y pase a ser un
resultado —las entradas de puro paralelismo de nombre, sin argumento o lema propio, viven
en §6.2; las que quedan acá traen argumento, lema demostrado o dependencia mutua propios.

<!-- id: 5c7455bb-d94e-4228-a756-ed2883b8b757 -->
**H.1 (`J=S_J+A` es la descomposición potencial/hamiltoniana de Balduzzi et al., 2018,
no un análogo).** La Proposición 7 descompone el Jacobiano del juego lento en parte
simétrica $S_J$ y antisimétrica $A$. Balduzzi et al. (2018) descomponen el campo de un
juego diferenciable en parte **potencial** (con función objetivo, converge por
*best-response*) y parte **hamiltoniana** (conservativa, cicla): término a término, es la
misma descomposición. Consecuencia no explotada, y **candidata, no establecida** (ver el cierre de esta entrada): su **Symplectic Gradient Adjustment** (**SGA: Ajuste de Gradiente Simpléctico**) estabilizaría el régimen rotacional $A\neq0$ que la Definición 9 (Reina Roja rotacional) diagnostica sin ofrecer remedio —con la salvedad de la Proposición 7(iii-bis): la partición $S_J+A$ sobre la que SGA opera depende de las unidades, y en el régimen $bc>0$ un cambio de unidades le quita el objeto sobre el que actúa; el régimen donde la rotación es irremovible, y donde por lo tanto la conexión con SGA es robusta, es $bc<0$—; el estabilizador **consensus optimization**
(Mescheder, Nowozin y Geiger, 2017) es, algebraicamente, agregar una parte simétrica
$S_J\succ0$ — la misma cura que la Proposición 12 describe ($A\neq0$ es la parte
antisimétrica de $J=S_J+A$, Lema 3, Apéndice L, $\mathfrak{so}(m)\cong\Lambda^2$), y en el caso LQ **sí mueve el
umbral**: en el filo exacto de la Proposición 9 ($\mathrm{tr}\,S_J=0$,
$\det J=2/\Delta_{\text{fast}}>0$ por 7(ii)), *consensus optimization* añade a $J$ el término
$\gamma J^{\top}J$ —el gradiente de $\tfrac12\|\text{campo}\|^2$ en el punto fijo—,
simétrico, así que sólo modifica $S_J$ y deja $A$ (y $B_A$) intactos. Con $J$ invertible
en el filo, $J^{\top}J\succ0$, luego $\mathrm{tr}\,S_J'=\gamma\|J\|_F^2>0$ para todo
$\gamma>0$, y $\det S_J'+\|B_A\|^2$ —continuo en $\gamma$, ya positivo en $\gamma=0$—
sigue positivo para $\gamma$ suficientemente chico: por la Proposición 12, ambas
condiciones de estabilidad se cumplen y la órbita cerrada pasa a espiral convergente.
**SGA queda genuinamente abierto** —inyecta un término construido desde $A$ mismo, que
no se lee directamente de la Proposición 12 de la misma manera—, y la magnitud exacta de
$\gamma$ que hace falta en un GAN (**Generative Adversarial Network**: Red Generativa Adversarial) real sigue siendo una pregunta empírica.

<!-- id: ad489ea3-71c2-4f0d-b07e-8695f0cf3721 -->
**H.2 (El juego lento de reglas es la ecuación canónica de la dinámica adaptativa).** La
reducción de Borkar $\dot\theta=-\bar g(\theta)$ con la capa rápida en equilibrio
$x^*(\theta)$ (Apéndice K.4) es, salvo notación, la ecuación canónica de la dinámica adaptativa
en biología matemática (Dieckmann y Law, 1996) — no sólo el eslogan de la Reina Roja (Van
Valen, 1973) ya citado, sino su maquinaria formal. Trae dos objetos que este paper no
tiene: la distinción entre estabilidad de **convergencia** (¿el gradiente lleva a la
regla estacionaria?) y estabilidad **evolutiva** (¿es invadible por una regla vecina?) —
dos condiciones de Jacobiano distintas, más finas que el criterio único del Teorema 1
(Geritz, Kisdi, Meszéna y Metz, 1998) —, y el **branching evolutivo** (una regla que se
bifurca en dos reglas coexistentes), un destino cualitativo sin columna propia en la
clasificación del Apéndice E. Falta para ser resultado: verificar si el juego LQ de la
Proposición 9 exhibe *branching* al variar $(\alpha_{\text{fast}},\beta_{\text{fast}})$ fuera del régimen ya resuelto.

<!-- id: f2bad8be-4f5b-443b-a837-eb18ee4eaebb -->
**H.3 (El origen de $A$ es el objeto que el *opponent shaping* manipula a propósito).**
La Proposición 11 prueba que toda la parte antisimétrica $A$ proviene de
$\partial_\theta x^*$, la sensibilidad del equilibrio rápido a la regla del otro jugador;
sin ella, $J$ es simétrico y no hay rotación. Ese mismo objeto es el que LOLA (Learning with Opponent-Learning Awareness; Foerster,
Chen, Al-Shedivat, Whiteson, Abbeel y Mordatch, 2018) y su versión con garantías de
convergencia SOS (Stable Opponent Shaping; Letcher, Foerster, Balduzzi, Rocktäschel y Whiteson, 2019) incluyen
deliberadamente en el aprendizaje — una tercera cura candidata para la Reina Roja
rotacional, junto con H.1. La Proposición 10 (test de dos niveles que estima
$\partial_\theta x^*$ sondeando eje por eje) es, bajo esta lectura, un protocolo de
*opponent modeling* con un análisis de identificabilidad que esa literatura no formula
así.

<!-- id: 5069f2a1-2717-4aec-b204-c068d340f878 -->
**H.4 (El umbral de la Proposición 9 es Hamiltoniano; parentesco con Lotka–Volterra, y
una predicción de escala del Corolario 2).** En $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$: $\mathrm{spec}\,J=\{\pm i\sqrt{2/\Delta_{\text{fast}}}\}$, órbita cerrada exacta, período $2\pi\sqrt{\Delta_{\text{fast}}/2}$. Autovalores puramente
imaginarios más órbitas cerradas más un invariante conservado es, estructuralmente, un
sistema conservativo/Hamiltoniano —el mismo tipo que el sistema clásico de
Lotka–Volterra depredador-presa, cuyas órbitas cerradas neutras también son Hamiltonianas
y también frágiles ante cualquier término disipativo—. Esa fragilidad conocida predice
que el umbral $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ es estructuralmente inestable —cualquier
$\mathrm{tr}\,S_J\neq0$ lo vuelve espiral; el umbral es exactamente $\mathrm{tr}\,S_J=0$, de modo
que una perturbación simétrica no nula **pero de traza nula** deja el centro en pie—, lo que ya coincide con la Proposición 12 ($\det J=\det S_J+\|B_A\|^2$) pero da
la razón profunda: la misma no-genericidad de las órbitas cerradas de un sistema
Hamiltoniano. Además, el Corolario 2 ($\omega^2(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2)=2$)
predice una **ley de escala falsable** para cualquier sistema de dos agentes que aprende
en dos escalas de tiempo (RL multiagente con actor rápido y meta-aprendizaje lento; GAN
con pasos de discriminador/generador desbalanceados): la frecuencia del ciclo lento
debería **divergir** como $(1-\rho^2)^{-1/2}$ —equivalentemente, su período se **achica**
como $(1-\rho^2)^{1/2}$— cuando el radio espectral $\rho$ de la capa rápida se acerca a su
borde. No verificado contra ningún sistema real aquí.

<!-- id: 7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e -->
**H.5 (Complejidad combinatoria: productos complejos exigen combinar productos
previos).** Principio abstracto, no una identificación con la literatura económica —la
economía es sólo una instancia—: un producto complejo se genera combinando productos
simples ya existentes. $S=V\cdot N$ (Definición 2) y $C_i:=W_ke_i$ (Definición 1) son ya
dos instancias de esa combinatoria; la cota de empoderamiento $\mathfrak
E\le\ln|\mathcal A|$ (Apéndice D) **es** esa misma complejidad leída como techo —buscar
complejidad y buscar opcionalidad son la misma cantidad vista desde dos lados—. Falta
para ser resultado: formalizar la combinatoria de tokens como objeto único, verificar
monotonía con $\mathfrak E$ en el caso LQ (Proposición 9), y percolación explosiva
(Achlioptas, D'Souza y Spencer, 2009) como candidato de crecimiento a saltos, no suave.
*Desarrollo completo, con las citas externas (Hidalgo–Hausmann 2009; Klyubin, Polani y
Nehaniv 2005): Material suplementario.*

<!-- id: 0421e09e-1b1b-4d91-b112-28880ab1477a -->
**H.6 (Distancia de edición de Levenshtein para la alcanzabilidad abierta en F.4).**
Advertencia previa: nada aquí postula una forma "deseada" externa —eso violaría la
Definición 6, que clasifica destinos por el comportamiento de la órbita, no contra un
ideal previo—; un candidato de comparación $\tilde C$ es herramienta de medición, no meta
impuesta. F.1/F.4 (Proposiciones 17/18) usan Hamming para el mismo tablero; Levenshtein
generaliza cuando el soporte cambia de tamaño (un *glider* de 5 celdas contra un *block*
de 4), el caso que F.4 deja abierto:

> **Lema (H.6', demostrado).** En AC 1D, $\bar d([C],[C']):=d_{Lev}(w(C),w(C'))$ sobre
> palabras de soporte módulo traslación es una métrica bien definida en clases, y
> $\bar d\le d_{Ham}$ cuando ambos soportes tienen igual longitud (Levenshtein, 1966).
>
> **Corolario (compatibilidad con Proposición 16).** Para $T<T^\star$, $d_{Ham}=0$ luego
> $\bar d=0$: la cota de Levenshtein queda dominada por la de Proposición 16 ahí. Para
> $T\ge T^\star$ (Clase 3/4) no hay tal cota — $F_{CA}$ no es Lipschitz respecto de
> $\bar d$ ni de $d_{Ham}$.

Para Conway (2D) el Lema no se extiende sin cocientar también por el grupo diedral
(rotación), no automático. La matriz de Johari (Luft e Ingham, 1955; popularizada como
"known unknowns" por Rumsfeld, 2002) es, por ahora, sólo una taxonomía —la Definición 1 no define un $C$ único, sólo la familia $C_i$, así que sus
cuatro celdas no tienen espacio medible del que ser partición—, útil como lente sobre por
qué $S$ y $C$ ya son distintos, no como resultado. Un addendum generaliza el Lema H.6' a
costo ponderado por *embedding* $\phi$ ($\phi=W_k$ da distancia entre formas, $\phi=W_v$
entre virtudes), demostrado bajo las mismas hipótesis vía Wagner y Fischer (1974). Lo que
falta para ser resultado, y el desarrollo completo de la matriz de Johari y el addendum
ponderado, quedan en el Material suplementario.

<!-- id: 8cd6e48a-aa48-47e3-a3dc-00970ce092fd -->
**H.7 (alcanzabilidad de Kalman aplicada al autoespacio de continuación).** Proposición 4
decide la continuación por $\rho(J)$; el autoespacio $E_\lambda$ decide si converge, cicla
o escapa. Pero $b=\sum_iw_iV_i$ sólo apunta dentro de $\mathcal V:=\mathrm{span}\{V_a\}$
—si $E_\lambda\not\subseteq\mathcal V$, hay direcciones de la continuación que ningún
token alcanza, una instancia estática del criterio de rango de Kalman (1960; 1963):

> **Lema (codimensión de generación, demostrado).** $g(\mathcal V,E_\lambda):=\dim
> E_\lambda-\dim(E_\lambda\cap\mathcal V)\ge0$, con $g=0$ syss $E_\lambda\subseteq
> \mathcal V$; agregar un token nuevo sube $\dim(E_\lambda\cap\mathcal V)$ en a lo sumo 1;
> el mínimo de tokens para llevar $g$ a 0 es exactamente $g$ (cota ajustada si los tokens
> se eligen libremente en $E_\lambda$, cota inferior si restringidos a la imagen de
> $W_v$).
>
> **Corolario (la dimensión obstruye la bisimulación exacta).** Si dos instancias de la
> Definición 1 tienen $\dim\mathcal V_A\ne\dim\mathcal V_B$, ningún mapa lineal entre
> ambas es a la vez inyectivo y sobreyectivo (rango-nulidad): la dimensión certifica la
> no-bisimulación sin examinar la dinámica. La misma condición de rango, con $\{C_i\}$ en
> vez de $\{V_a\}$, es la "generación afín" que usa Observación 11 (K.13) — instancia
> distinta, mismo rango.

Falta para ser resultado: condiciones sobre $W_v$ para cota ajustada; el criterio
equivalente de Hautus (1969). Ambas demostraciones completas, en el Material
suplementario.

<!-- id: 151f02f4-57ab-44b7-8605-103e9ca13d5f -->
**H.8 (la red de $S$: esqueleto fijo, medida que fluye).** Los tokens $\{V_a\}$ forman
una nube con la métrica del *Addendum a H.6* —una red de $S$ literal, completando la
tríada que el marco ya usa (red de $p$, de $E$, de $C$)—. Caracterización deliberadamente
modesta: los nodos son fijos a las dos escalas del marco (Observaciones 4 y 5); lo que
evoluciona es la medida $w_t$, con $b=\mathbb E_{w_t}[V]$ como baricentro móvil. El único
mecanismo que mueve el esqueleto mismo es insertar un símbolo nuevo (cambia $\mathcal V$,
H.7; y el techo $\mathfrak E$, H.5) — ahí, y sólo ahí, la analogía con complejidad
económica es genuina para $S$. Desarrollo completo en el Material suplementario.

---

## Apéndice I. Glosario de términos externos

El paper usa, sin volver a explicarlos, varios términos con nombre propio que vienen de
otras literaturas —teoría de juegos, economía, biología evolutiva, sistemas dinámicos,
aprendizaje automático—: son antecedentes que el lector trae puesto, no objetos que este
trabajo defina. Cada entrada da el significado en una o dos frases, sin la precisión
técnica completa (esa vive en la cita), y dónde se usa el término en este documento.

**Equilibrio de Nash / Nash miope.** Un perfil de estrategias donde ningún jugador mejora
cambiando la suya solo, dado lo que hace el otro — la noción estándar de "todos están
haciendo lo mejor que pueden, dado el resto" en teoría de juegos. "Miope" (Definición 8)
es la versión donde cada jugador deriva su propia energía libre tratando fija la regla del
otro, sin anticipar cómo su cambio mueve el equilibrio rápido — el objeto formal ya está
definido en el cuerpo; lo que se asume conocido es la noción general de equilibrio de
Nash sobre la que se construye. Usado en Apéndice K.7–Apéndice K.9, Apéndice H.3.

**Reina Roja (hipótesis de la).** En *A través del espejo* (Lewis Carroll), la Reina le
dice a Alicia que hace falta correr todo lo posible sólo para quedarse en el mismo lugar.
Van Valen (1973) tomó la imagen para la coevolución: una especie tiene que seguir
adaptándose sin parar sólo para no perder terreno frente a las que compiten con ella,
porque el "paisaje" de aptitud se mueve con ellas. El paper la usa dos veces, con firmas
espectrales distintas que comparten sólo el nombre, no el mecanismo: como metáfora del
régimen `γ>1` (§3.1, un único autovalor real que no alcanza) y como nombre del régimen
rotacional del juego de reglas (Definición 9, autovalores complejos — oscilación, no
no-alcanzabilidad monótona). La independencia formal entre ambas —ninguna implica la
otra— es la Proposición 8 (Apéndice K.8).

**Mejor respuesta (*best-response*).** La estrategia que más le conviene a un jugador,
dado lo que está haciendo el otro en este momento — la pieza con la que se arma la
definición de equilibrio de Nash (arriba) y las dinámicas de aprendizaje que convergen
persiguiéndola paso a paso. Usado en Apéndice H.1; §6.2.

**Oligopolio de Cournot.** Modelo económico clásico de competencia entre pocas empresas
que eligen cuánto producir, cada una respondiendo a lo que espera que produzcan las
demás. Theocharis (1960) mostró que ese ajuste dinámico es estable con dos empresas pero
puede oscilar o divergir con tres o más — el precedente económico del patrón "`m=2`
dócil, `m≥3` salvaje" que este paper rederiva para el juego de reglas (§6.2).

**Teorema de la telaraña (Kaldor, 1934).** En un mercado donde el precio de hoy depende
de la oferta decidida ayer (típico de bienes agrícolas, con retraso entre sembrar y
cosechar), el ajuste puede converger, oscilar en un ciclo estable, o divergir —según la
pendiente relativa de oferta y demanda—, trazando una figura en espiral que le da el
nombre. Es la contraparte económica de la curva de reacción de la Proposición 3 (§3.1).

**Sistema de Lotka–Volterra.** El modelo clásico depredador-presa: las poblaciones de
ambas especies oscilan para siempre en ciclos cerrados, ni creciendo ni extinguiéndose,
porque el sistema conserva una cantidad a lo largo del tiempo (es "Hamiltoniano", ver
abajo). Usado en Apéndice H.4 como el pariente estructural del umbral de ciclo exacto de
la Proposición 9.

**Juego potencial / juego Hamiltoniano.** Dos maneras opuestas en que puede comportarse
un juego con muchos jugadores actualizando su estrategia por gradiente: en un juego
**potencial** (Monderer y Shapley, 1996) todos los incentivos vienen de una única función
compartida y el ajuste converge; en uno **Hamiltoniano** el ajuste es puramente
conservativo y cicla para siempre, como un péndulo sin fricción. Balduzzi et al. (2018)
prueba que todo juego diferenciable se descompone en una parte de cada tipo — la misma
descomposición que este paper llama `J=S_J+A` (Proposición 7). Usado en Apéndice H.1.

**GAN / Dirac-GAN.** Una *Generative Adversarial Network* enfrenta dos redes —un
generador y un discriminador— en un juego de suma aproximadamente cero; es notoriamente
difícil de entrenar establemente porque el ajuste por gradiente de ese juego tiende a
ciclar en vez de converger. El Dirac-GAN (Mescheder, Geiger y Nowozin, 2018) es el
ejemplo mínimo —dos parámetros— donde eso se puede probar exactamente, y coincide con el
caso lineal-cuadrático de este paper (Proposición 9, §6.2).

**Opponent shaping / LOLA / *consensus optimization* / *Symplectic Gradient
Adjustment*.** Tres familias de algoritmos, todas de los últimos años del aprendizaje
multiagente, que estabilizan el ajuste por gradiente en juegos como el de arriba
incluyendo deliberadamente el término que el gradiente miope (arriba) omite: cómo el
propio cambio mueve al otro jugador. *Opponent shaping* y LOLA (Foerster et al., 2018) lo
hacen para anticipar al oponente; *consensus optimization* (Mescheder et al., 2017) y SGA
(Balduzzi et al., 2018) lo hacen para apagar la rotación. Candidatas de cura para la
Reina Roja rotacional, Apéndice H.1, H.3.

**Criterio de Routh–Hurwitz.** Un método clásico de teoría de control (siglo XIX) para
decidir si todas las raíces de un polinomio —o, equivalentemente, todos los autovalores
de una matriz— tienen parte real negativa (o positiva), mirando sólo los coeficientes,
sin calcular las raíces. Usado para decidir positivo-estabilidad del Jacobiano del juego
en dimensión 2 y 3 (Apéndice L, Proposiciones 12 y 14).

**Teorema de Poincaré–Bendixson.** En un sistema dinámico continuo de **dos** dimensiones
(y sólo dos), una trayectoria acotada que no converge a un punto fijo tiene que caer en
un ciclo — nunca puede volverse caótica. Es la razón estructural por la que el caos
acotado es imposible para el juego lento de reglas a `m=2` (Proposición 13) y por la que
hace falta `m≥3` para que ese régimen exista (§5, §6.2).

**Variedad central / bifurcación de Hopf.** Cuando la linealización de un sistema
dinámico en un punto fijo no decide (autovalor exactamente en el filo, `|λ|=1` o
`Re λ=0`), la teoría de la variedad central da el procedimiento estándar para que
decidan los términos no lineales de orden superior; una bifurcación de Hopf es el caso en
que, al cruzar ese filo, un punto fijo estable da lugar a un ciclo límite. El paper
declara ese cálculo como abierto en vez de desarrollarlo (§4.3, §5 ítem 1(c)).

**Exponente de Lyapunov / teorema ergódico multiplicativo (Oseledets, 1968).** El
exponente de Lyapunov mide la tasa promedio, a largo plazo, a la que dos trayectorias
vecinas de un sistema no lineal se separan o se juntan — el reemplazo de "el autovalor"
cuando ya no hay un único operador lineal que gobierne todo el recorrido. El teorema de
Oseledets es el resultado técnico que garantiza que ese promedio existe y no depende de
la trayectoria particular, para casi cualquier punto de partida. Usado en Apéndice B.

**Estrategia evolutivamente estable (ESS) / *branching* evolutivo.** En dinámica
adaptativa (Geritz et al., 1998), una estrategia es evolutivamente estable si ninguna
variante cercana puede invadirla una vez establecida —una noción de estabilidad más
exigente que "el gradiente converge ahí"—; *branching* evolutivo es cuando, en cambio, la
población se divide en dos subpoblaciones con estrategias distintas que coexisten. Ambos
son candidatos, no desarrollados aquí, para refinar el criterio de estabilidad del juego
lento de reglas — Apéndice H.2.

**Ecuación de Price (Price, 1970).** Descompone el cambio de un rasgo promedio en una
población en dos términos: **selección** (la covarianza entre la aptitud de cada
individuo y su rasgo) y **transmisión** (cómo cambia el rasgo dentro de cada linaje que
sobrevive). Es el resultado central de genética de poblaciones para separar "qué se
favoreció" de "qué mutó". Usado en Observación 3/4 (Apéndice C).

**Subdeterminación (Kripke, 1982).** Argumento de filosofía del lenguaje: un conjunto
finito de observaciones pasadas de cómo alguien usa una regla (p. ej. "+") es compatible
con más de una regla que las genera (p. ej. "más" y una regla "cuus" que coincide con
"más" hasta ahora y diverge después) — no hay hecho observable, por más datos que se
acumulen, que fije de forma única cuál regla se está siguiendo. Usado como límite
declarado en Apéndice F.4 y H.6.

**Prueba secuencial de Wald / SPRT (Wald, 1945; Wald–Wolfowitz, 1948).** Para decidir
entre dos hipótesis simples $H_0:\gamma=\gamma_0$ vs $H_1:\gamma=\gamma_1$ ($\gamma_1<\gamma_0$)
con ruido i.i.d. de distribución conocida, se acumula el log-cociente de verosimilitudes
$\ell_n = \sum_{k\le n}\ln[f_1(\dot s_k)/f_0(\dot s_k)]$ y se detiene al cruzar
$\ln\frac{\beta}{1-\alpha}$ (declarar $H_0$) o $\ln\frac{1-\beta}{\alpha}$ (declarar $H_1$),
con $\alpha,\beta$ las tasas de error buscadas; entre las pruebas con esas garantías
minimiza el número esperado de sondeos, pero sólo **para esas dos hipótesis simples** — la
optimalidad no se extiende automáticamente a las compuestas $H_0:\gamma\ge\gamma_0$ vs
$H_1:\gamma<\gamma_0$ sin una zona de indiferencia declarada. Usado en §3.2 como la prueba
con ruido para "¿libre o cautivo?".

**Autómata celular elemental (Wolfram, 1983).** Vecindario de $n=3$ celdas binarias
(la celda y sus dos vecinas), regla determinada por una tabla de $2^3=8$ entradas —el
dominio de las "Reglas 30, 90, 110, 150" que este paper usa como ejemplos concretos;
distinto de Conway (radio 1, pero vecindario de Moore en dos dimensiones, no esta
familia unidimensional). Usado en Apéndices E–F.

**Tabla de regla / numeración de Wolfram.** Convención para nombrar una regla de
autómata celular por el entero cuyo desarrollo binario da la salida —0 o 1— para cada
una de las $2^n$ configuraciones posibles del vecindario, ordenadas de mayor a menor.
"Regla 30" es el entero 30 leído en esa tabla. Usado desde §1 y en Apéndice F.1 y ss.

**Clases de Wolfram (Wolfram, 1984).** Clasificación heurística —no una prueba— del
destino cualitativo de largo plazo de un autómata celular en cuatro clases: I (todo
muere), II (periódico/fijo), III (caótico), IV (complejidad marginal, el régimen de
Conway). Usado en Apéndice F.3, Figura 2.

**Vecindario y radio.** El conjunto de celdas cuyo estado determina la actualización de
una celda dada; el radio $r$ es cuántos pasos a cada lado entran en ese conjunto (radio
1 para un autómata elemental de $n=3$, como Regla 30). Usado en §2.3 (Proposición 1) y
Apéndice F.1.

**Regla balanceada.** Una regla $\varphi:\{0,1\}^n\to\{-1,+1\}$ es balanceada si
$\hat\varphi(\emptyset)=0$ en su expansión de Fourier-Walsh —equivalentemente, si toma
los valores $+1$ y $-1$ el mismo número de veces sobre las $2^n$ configuraciones—.
Balanceada-o-constante es condición necesaria (Proposición 21(iii)) para no fallar el
redondeo a ninguna temperatura —balanceada sola no basta a excluir el caso constante,
que tampoco falla nunca—. Usado en Apéndice L.4.

## Apéndice J. La instancia *softmax*, leída — metodología y barrido completo

**Qué mide.** El *Lewin-former* (código en Material suplementario) entrena dos jugadores de
campo de atención (persona $P$, entorno $E$), cada uno con su propio banco de $8$
regiones y valores en dimensión $d=16$ ($W_q,W_k,W_v$ entrenados, no una forma cerrada
LQ), en un *loop* adversarial con auto-destilación EMA. El **mapa de tiempo de ejecución**
cuyo espectro se mide no incluye a los *teachers* ni al campo de $E$: es la transmisión de
identidad, con el campo de $P$ ya entrenado. La ganancia $\lambda'$ —una ganancia de
transmisión, distinta de la rigidez EMA $\lambda'$ de §2.2, que aquí es $\tau$— mide cuánto la
conducta de $P$ transmite hacia la cultura de $E$; la norma $\mu'$ mide cuánto la cultura
establecida de $E$ disuelve esa identidad adoptada. La cultura adoptada
$u$ —la componente del estado de $E$ a lo largo de la dirección de la conducta de $P$—
sigue una logística con decaimiento,
$$\dot u = g\lambda'\,u\,(1-u) - \mu' u,\qquad g=\|b_P\|,$$
con dos puntos fijos: $u=0$ (sin cultura) y $u^*=1-1/R_0$ con $R_0:=g\lambda'/\mu'$,
positivo si y sólo si $R_0>1$. Las pendientes en los dos puntos fijos son
$g\lambda'-\mu'$ y $-(g\lambda'-\mu')$, así que los dos multiplicadores de Euler
$1\pm\eta(g\lambda'-\mu')$ son espejo alrededor de $1$ —intercambio de estabilidad,
bifurcación transcrítica— y el del estado sin cultura cruza el círculo unitario
exactamente en $R_0=1$. La **lectura** del instrumento es, entonces,
$$|\lambda| := R_0 = \frac{g\lambda'}{\mu'},$$
la identidad transmitida sobre la norma (la forma $S/C$ de la Definición 2), y su
**medición** es el autovalor del Jacobiano del mapa acoplado completo en el estado sin
cultura más cercano a $1+\eta(g\lambda'-\mu')$. La magnitud $g$ del campo de $P$ es
donde viven $W_q,W_k,W_v,T$: dos parametrizaciones que difieren sólo en la escala del
canal de valor dan lecturas distintas. **Dos versiones anteriores del instrumento se
retiraron**, y las dos están mecanizadas como advertencia (§6.4): una acoplaba por la
dirección $b_P/\|b_P\|$ y leía $\lambda'-\mu'$ para cualquier campo —la magnitud no
entraba en la ecuación—; la otra leía la **tasa** $g\lambda'-\mu'$ y ponía la frontera en
«tasa $=1$», que no es una frontera de la dinámica: el multiplicador de una tasa cruza el
círculo en tasa $=0$, y «tasa $=1$» se mueve con la unidad de tiempo ($a-m$ cambia al
reescalar el reloj; $a/m$ no). Con esa lectura, todas las filas que aquella tabla llamaba
«socialización» tenían $R_0>1$: cultura establecida. La clasificación en tres fases
—socialización ($R_0<0.85$), equilibrio, liderazgo ($R_0>1.15$)— es un umbral de lectura
sobre $R_0$; la frontera dinámica es $R_0=1$, y no hay aquí transición temporal entre
fases, sólo un punto fijo estable por configuración (misma advertencia sobre "régimen"
que en el Apéndice K).

**Qué la restringe.** §4.4 deriva, bajo alineación, que la tasa de la brecha es un
autovalor del mapa acoplado. En este instrumento la brecha es $u$ y su tasa es
$g\lambda'-\mu'$; la predicción es que sus dos multiplicadores, $1-\eta(g\lambda'-\mu')$
en la cultura establecida y $1+\eta(g\lambda'-\mu')$ en el estado sin cultura, son
autovalores del Jacobiano del mapa acoplado completo (los $2d=32$ estados de $P$ y $E$,
diferenciado automáticamente). Lo que puede fallar, dicho antes de medir: el mapa no es
triangular por bloques —$E$ tira de $P$ con ganancia $\eta\mu'$ y la dirección de $P$
depende de su estado—, así que la coincidencia es exacta sólo salvo un término de
acoplamiento cruzado que crece con $\mu'$ y con la cultura adoptada (en el estado sin
cultura casi desaparece); y en el estado establecido la identificación es inequívoca sólo
donde el autovalor de adopción se separa del cúmulo de deriva de $P$, que vive en
$1-\eta\mu'$: los dos se cruzan sobre la curva $g\lambda'=2\mu'$, donde adoptar la
identidad y disolverla tienen la misma tasa. La columna *residuo espectral* es la
distancia del multiplicador predicho al autovalor más cercano en el estado asentado (el
establecido si $R_0>1$, el neutro si no); $|\lambda_0|$ es el autovalor **medido** en el
estado sin cultura, contra su forma cerrada $1+\eta(g\lambda'-\mu')$.

**Barrido 1 — identidad $\lambda'$ variable, norma $\mu'=0.5$ fija** (datos en Material
suplementario; con $g\approx0.56$ la frontera $R_0=1$ cae en $\lambda'\approx0.9$):

| $\lambda'$ | $\mu'$ | $g$ | $R_0=g\lambda'/\mu'$ | tasa $g\lambda'-\mu'$ | $\lvert\lambda_0\rvert$ medido | $1+\eta\cdot$tasa | residuo espectral | fase |
|---|---|---|---|---|---|---|---|---|
| 0.5 | 0.5 | 0.565 | 0.565 | −0.217 | 0.98913 | 0.98913 | $2.1\times10^{-5}$ | socialización |
| 0.7 | 0.5 | 0.565 | 0.791 | −0.104 | 0.99478 | 0.99478 | $8.5\times10^{-6}$ | socialización |
| 0.9 | 0.5 | 0.565 | 1.016 | +0.008 | 1.00041 | 1.00042 | $2.3\times10^{-4}$ | equilibrio |
| 1.0 | 0.5 | 0.563 | 1.125 | +0.063 | 1.00312 | 1.00313 | $1.1\times10^{-4}$ | equilibrio |
| 1.2 | 0.5 | 0.559 | 1.342 | +0.171 | 1.00855 | 1.00856 | $3.9\times10^{-4}$ | liderazgo |
| 1.5 | 0.5 | 0.556 | 1.669 | +0.334 | 1.01671 | 1.01672 | $1.1\times10^{-3}$ | liderazgo |
| 3.0 | 0.5 | 0.551 | 3.304 | +1.152 | 1.05758 | 1.05760 | $9.9\times10^{-4}$ | liderazgo |

**Barrido 2 — identidad $\lambda'=3.0$ fija, norma $\mu'$ variable** (datos en Material
suplementario; frontera $R_0=1$ en $\mu'\approx1.7$; $\mu'=0$ queda fuera a propósito: sin
norma nada retiene a $P$, la adopción no asienta y $R_0$ no está definido):

| $\lambda'$ | $\mu'$ | $g$ | $R_0=g\lambda'/\mu'$ | tasa $g\lambda'-\mu'$ | $\lvert\lambda_0\rvert$ medido | $1+\eta\cdot$tasa | residuo espectral | fase |
|---|---|---|---|---|---|---|---|---|
| 3.0 | 0.5 | 0.551 | 3.304 | +1.152 | 1.05758 | 1.05760 | $9.9\times10^{-4}$ | liderazgo |
| 3.0 | 1.0 | 0.569 | 1.707 | +0.707 | 1.03534 | 1.03536 | $3.7\times10^{-3}$ | liderazgo |
| 3.0 | 1.4 | 0.580 | 1.242 | +0.339 | 1.01691 | 1.01693 | $9.6\times10^{-4}$ | liderazgo |
| 3.0 | 1.65 | 0.585 | 1.064 | +0.106 | 1.00530 | 1.00531 | $2.9\times10^{-4}$ | equilibrio |
| 3.0 | 1.9 | 0.589 | 0.930 | −0.134 | 0.99330 | 0.99331 | $1.2\times10^{-5}$ | equilibrio |
| 3.0 | 2.2 | 0.590 | 0.805 | −0.430 | 0.97850 | 0.97852 | $4.1\times10^{-5}$ | socialización |
| 3.0 | 2.6 | 0.591 | 0.682 | −0.826 | 0.95869 | 0.95871 | $8.7\times10^{-5}$ | socialización |

Las 14 filas —13 configuraciones distintas: $(\lambda',\mu')=(3.0,\,0.5)$ es el punto de
cruce de los dos barridos y aparece en ambas tablas— convergen (marcadas
`converged: true` en ambos archivos de barrido). El multiplicador medido $|\lambda_0|$
coincide con $1+\eta(g\lambda'-\mu')$ a $3\times10^{-5}$ en las 13, y **cruza $1$ donde
$R_0$ cruza $1$** —con el desplazamiento entre los dos cruces acotado más abajo, y no
interpolado entre filas—: en ambos barridos la frontera $|\lambda|=1$ es la
que $g\lambda'=\mu'$ predice, y por debajo de ella la cultura adoptada se disuelve de
verdad (a $0$, no a un valor congelado). La tasa cae sobre el espectro en las 13: en el
estado sin cultura el residuo es $\le9\times10^{-5}$ (el acoplamiento cruzado casi desaparece con
$u\to0$); en el establecido, $10^{-4}$–$4\times10^{-3}$ —un desvío de tasa del
$1{,}7$–$11\,\%$ en siete de las ocho filas con $R_0>1$, calculado como
residuo$/(\eta\cdot\lvert\mathrm{tasa}\rvert)$ fila por fila; **la octava sube a $55\,\%$ y se
declara acá en vez de excluirse**: es la fila $(\lambda',\mu')=(0{,}9,\,0{,}5)$, la de margen
espectral más chico de las dos tablas ($4\times10^{-4}$), donde la ganancia predicha
—el denominador del cociente— casi se anula; el residuo absoluto, $2{,}3\times10^{-4}$, es
del mismo orden que el de las demás. El cociente estalla porque su denominador colapsa
cerca de la frontera, no porque la lectura espectral se degrade ahí—, y los dos multiplicadores son
espejo alrededor de $1$ con defecto $\le4\times10^{-3}$. A norma baja ($\mu'\le0.1$,
fuera de las tablas, en las pruebas del Material suplementario) el desvío de tasa baja al
$0.2$–$0.3\,\%$, el margen al autovalor siguiente sube a 200–400×, y el gradiente del
observable de brecha es autovector izquierdo del Jacobiano con residuo relativo
$2\times10^{-3}$: la alineación que §4.4 pide se cumple hasta el precio de $\mu'$. Sobre
seis semillas de entrenamiento en $(\lambda',\mu')=(3.0,0.1)$, con $g$ entre $0.49$ y
$1.18$, las seis caen sobre el espectro. La lectura del instrumento ciego,
$\lambda'-\mu'$, falla el espectro por más de $10^{-2}$ con razón $>20\times$ contra la
lectura reparada —tanto más cuanto más lejos de $1$ está $g$—, y una lectura inflada un
$10\,\%$ rompe la prueba (pruebas del Material suplementario,
`test_blind_reading_misses_the_spectrum`; el espectro no se archiva por barrido,
así que no hay intervalo tabulado: la guarda viva es la que vale).

**El cruce, medido contra su presupuesto.** Ninguna fila de las dos tablas tiene tasa
$=0$, así que el cruce de arriba se lee interpolando entre filas — mientras el término de
desalineación que este apéndice concede ($E$ tira de $P$ con ganancia $\eta\mu'$, de modo
que la factorización triangular por bloques es sólo aproximada) es $O(\eta\mu')$, unas
$10^2$ veces el residuo de la fila más cercana. Un acuerdo citado dentro de un presupuesto
$10^2$ veces mayor no es evidencia, así que el presupuesto se comparó contra lo que acota.
Los dos cruces se **bisecan por separado** —el predicho, $g\lambda'-\mu'=0$; el medido,
$\lambda_0-1=0$—, con una corrida completa del instrumento por evaluación y sin
interpolación en ningún lado: 18 cruces y 595 corridas, sobre $\mu'\in[0.1,\,2.2]$ (un
rango de $22\times$), tres semillas, los dos ejes y las dos variantes del instrumento. El
desplazamiento entre los dos cruces escala como $\mu'^{0.96}$ —la forma $O(\eta\mu')$ es
la correcta, y eso se midió en vez de suponerse— y la **fracción del presupuesto que gasta
es constante**: $\rho\in[1.98,\,2.15]\times10^{-4}$ en las 18 configuraciones, un
$\pm4\,\%$ alrededor de $2.06\times10^{-4}$, con desplazamiento peor de
$2.31\times10^{-5}$ en unidades de multiplicador contra un presupuesto de hasta $0.11$. El
signo es sistemático en las 18 —la frontera medida pide un poco **más** transmisión que la
forma cerrada—, las dos variantes del instrumento dan el mismo desplazamiento a menos del
$1.7\,\%$, y la conversión a primer orden del residuo reproduce el valor biseccionado a
menos del $4.2\,\%$. De dónde sale la constante $2\times10^{-4}$ queda abierto: la
explicación natural —el cruce es transcrítico, así que $u^*=1-1/R_0$ se anula ahí y apaga el
acoplamiento— **no** es lo que ocurre, porque la cultura adoptada medida en el cruce vale
$1.4$–$4.2\times10^{-2}$.

Localizar el cruce exigió además cambiar la regla con que se elige el autovalor, y el
motivo importa. La regla del instrumento —el autovalor más cercano al multiplicador
predicho— **entrega la selección al cúmulo conservado** dentro de
$|\lambda'-\lambda'_{\text{cruce}}|<2\times10^{-4}$, que es justo la ventana en cuestión:
ahí el autovalor elegido deja de depender de $\lambda'$ y el desplazamiento se lee como
**exactamente cero**. La selección se hace entonces por **autovector** —el modo que lleva la
cultura a lo largo de la dirección de identidad de $P$—, que es continua a través del cruce
y no necesita una predicción a la cual apuntar, de modo que no puede fabricar acuerdo con
aquello contra lo que se la compara (solapamiento $0.70$–$0.73$ en los 18 cruces y $0.52$–$0.96$ en las
13 filas releídas, contra un segundo de a lo sumo $0.06$). Las 13 filas impresas arriba se releyeron con esa regla independiente: las
dos reglas eligen el mismo autovalor en las 13, con segundo solapamiento
$\le6\times10^{-4}$, y la lectura coincide con la registrada a $8.2\times10^{-7}$ — la
ventana de traspaso no toca la tabla: su fila más cercana a la frontera está a
$76\times$ el borde medido de esa ventana ($5.2\times10^{-6}$ en unidades de
multiplicador, biseccionado igual que los cruces). Lo que sí queda declarado: en el
cruce del multiplicador del instrumento de registro el modo de transmisión pasa por $1$,
que es donde vive su variedad
conservada, y los dos quedan degenerados a $2\times10^{-9}$ — ninguna regla los separa ahí
porque ahí coinciden. El cruce lo **localizan** las dos variantes; lo **certifica** sólo la
que disuelve la variedad. Código, artefacto y protocolo completos en Material suplementario.

**Alcance honesto.** Esto es una lectura numérica sobre un instrumento cuyos parámetros
de diseño son $\lambda'$ y $\mu'$ (§2.2), no una medición independiente de una cantidad
predicha por otra teoría — la forma cerrada $R_0=g\lambda'/\mu'$ es exacta *porque* el
instrumento está construido para realizarla. Lo que no está construido es la coincidencia
con el espectro: el Jacobiano se mide sobre el mapa acoplado completo, que el instrumento
no controla, y tanto la frontera $|\lambda|=1$ como la restricción de §4.4 salen de un
teorema propio, no de una extrapolación LQ. Es la instancia *softmax* de este trabajo, con dos
jugadores entrenados y no una forma cerrada, donde $|\lambda|$ se mide como autovalor y
ese número se contrasta con otro leído en otro lugar del mismo sistema. Su límite: un
instrumento; una identificación de la tasa que se degrada sobre la curva
$g\lambda'=2\mu'$; y $\gamma=u'(v)$, que las tablas de barrido no miden porque no varían $v$ — sí se
mide aparte, abriendo una perilla de esfuerzo en el canal de valor (artefacto
`artifacts/gamma_two_level.json`, guarda `test_gamma_measurement_matches_the_artifact`;
números en §4.6). La
lección de las dos versiones retiradas queda en su lugar: cada lectura declara su unidad
—adimensional, $1/$tiempo o multiplicador— y una frontera se compara sólo entre objetos de
la misma unidad. Navegable interactivamente en el laboratorio web correspondiente; código
y datos completos, regenerables, en Material suplementario.

## Apéndice K. El juego lento de las reglas: Teorema 1 y su caracterización

(Este apéndice reúne el aparato completo del "juego lento de reglas" —Teorema 1 y la
caracterización de las cuatro hipótesis del puente que lo rodea, con sus demostraciones inline— junto con las
dos instancias que ya cierran **la estabilidad rápida de un jugador** para la atención real (K.3, cableado
amortiguado; la rama saciada de Observación 10/11, K.13 — K.2 cierra incondicionalmente
pero para un modelo distinto, no un subconjunto de la atención real, K.10; K.1 es un
procedimiento estándar declarado, no instanciado sobre ninguna de las tres — ver K.4,
cuarto aviso, para el mapa acoplado de dos jugadores que ninguna cierra). Es una
herramienta técnica que hace posible el resultado central del cuerpo, no el resultado
central en sí — ver §6.1 y §6.3 para dónde encaja.)

*Nota de orden.* K.4 —el sistema a dos escalas: Definición 7 y la estabilidad rápida— se lee primero,
porque es la base que K.1–K.3 usan; K.5 en adelante siguen su orden numérico. Los números
de subsección son identificadores estables, no el orden de lectura.

---

En todo lo anterior las reglas están fijas: los pesos $W_q, W_k, W_v$ de cada jugador no
cambian; lo que evoluciona es el estado. Pero en la vida real las reglas también cambian
—una persona no sólo actúa, también aprende a valorar distinto con el tiempo, y el entorno
también se reajusta—; la pregunta de esta sección es si ese proceso de "cambiar la forma de
jugar" se estabiliza en algo o se dispara para siempre. El juego lento de reglas
—cada jugador reescribe su
propia regla mientras el otro reescribe la suya— es, de todo lo planteado en las
secciones anteriores, el primer problema que quedaba abierto.

Es la misma locomoción de Lewin (§2.1), un piso más arriba. Ahí, la locomoción es el
desplazamiento de $p$ dentro de un espacio vital de forma fija — la conducta $b$ mueve a
la persona, pero el espacio mismo (sus regiones, sus barreras) no cambia mientras tanto.
Acá el objeto que se mueve es la regla ($S$, en el eslogan de §1: la subjetividad, no la
forma), pero esa regla **determina** la forma: en el autómata celular de Apéndice F, $C$
es la forma del tablero, y en la Definición 1 las condiciones $C_i := W_k e_i$ dependen de
$W_k$ — la misma matriz que el juego lento reescribe. Mover la regla, por lo tanto, mueve
indirectamente qué configuraciones $C_i$ el otro jugador lee. Cada $\theta_t$ del juego
lento induce, así, una versión posible distinta del mismo espacio vital: no una meta
externa hacia la que el juego "quiere" llegar, sino una parada más en un **recorrido de
segundo orden** —el juego lento no camina por el espacio vital, camina por el espacio de
las formas que ese espacio vital puede tomar—. Los seis destinos cualitativos de una órbita
(vacío, atractor-fijo, ciclo, complejidad-marginal, caos-acotado, escape; Apéndice E)
valen también para $\theta_t$, pero que este recorrido de reglas caiga en tal o cual
destino no es algo que este paper pruebe en general; sólo el caso lineal-cuadrático de la
Proposición 9 se resuelve por completo.

Hay una cadena proverbial —de circulación popular, atribuida sin fundamento a
Aristóteles— que ordena pensamiento → acción → comportamiento → hábito → carácter →
destino. Vale como andamio, no como cita: el pensamiento es la valencia $\alpha_i$, que
condiciona la acción $b$ a $T>0$ y la determina a $T\to0$ (Proposición 1); la acción
repetida sin cambiar la regla es el comportamiento, la órbita de la capa rápida; el
comportamiento repetido reescribiendo la regla es, literalmente, el juego lento de esta
sección, y esa reescritura sostenida es el hábito; el hábito asentado en $\theta^*$, con
su tipo de estabilidad $(S_J,A)$, es el carácter; y el carácter cae en uno de los seis
destinos de la Definición 6 —de ahí el nombre de esa noción en este paper—. El último
eslabón, sin embargo, no se hereda del carácter **individual**, y eso está demostrado: la
Proposición 9 exhibe dos jugadores impecables por separado —objetivo estrictamente
convexo, Nash miope único, sorpresa nula— cuyo juego acoplado igual escapa; lo que decide
el destino es el acoplamiento, $\beta_{\text{fast}}-\alpha_{\text{fast}}$, que sólo
aparece en el carácter **conjunto** $(S_J,A)$, no en el de ninguno de los dos por
separado.

Este apéndice prueba lo que hoy es demostrable, y sólo eso: la reducción del sistema de dos
escalas a una EDO lenta (importada: Hecho 5), el criterio exacto de estabilidad local de
esa EDO (Teorema 1, demostrado), la separación cooperativo/adversarial que convierte la
"Reina Roja a nivel de regla" en un enunciado preciso (Proposición 7, demostrada), y un
caso lineal-cuadrático resuelto por completo, con los regímenes convergente, cíclico y de
escape exhibidos en forma cerrada (Proposición 9, exacta). El resultado es **local** y
**condicional**: cada hipótesis se declara con nombre, y lo que no cierra queda listado en
Apéndice K.12 y §5.

> **Aviso notacional global para este apéndice y los siguientes que usan notación de reglas.** Los símbolos con subíndice $J$ ($S_J$, $J_{PP}$, $J_{EE}$, etc.) viven en el **espacio de reglas** $\Theta$; los símbolos sin subíndice ($S = V\cdot N$ de la Definición 2, $B$ de bivector) viven en el **espacio de estados** o son objetos del trasfondo estático definido en el Apéndice A. Homónimo de $H$: puede ser entropía (espacio de estados, Apéndice C) o Hessiano congelado por bloques (espacio de reglas, Apéndice L); ambas entradas en Apéndice A. La tabla de Apéndice A es el diccionario completo; los avisos inline se limitan a una nota corta con puntero a Apéndice A.

> **Alcance del Teorema 1.** El teorema de este apéndice aplica a **toda instancia** que
> satisfaga la estabilidad rápida local en el estacionario considerado; su puente al iterado lento (Hecho 5)
> pide además la estabilidad rápida global, las otras tres hipótesis del puente, y ésas no las satisface, en general, la atención
> *softmax* real con su recursión aditiva original (Definición 1) sin más estructura. Las tres instancias
> que lo satisfacen —dos subconjuntos de la instancia *softmax* real, la tercera una
> reducción a un modelo distinto—, con qué grado y bajo qué condición cada una, se
> enumeran en Apéndice K.10; el campo **libre** —sin la atadura $V_i=cW_q^\top C_i$ de la
> rama saciada— es donde la estabilidad rápida global **no vale**: es **falsa en un entorno
> abierto** de parámetros, no sólo en un punto —lo abierto es dónde termina ese entorno—: no únicamente en el caso resuelto en forma cerrada
> (Observación 7) sino en toda una bola de parámetros a su alrededor (Observación 8),
> aunque el criterio local ya se generalizó a cualquier número de regiones (Observación
> 9); el estado exacto de cada hipótesis está
> en Apéndice K.13.
>
> **Y una obstrucción que precede a todas las hipótesis del puente.** La parametrización
> por reglas es **redundante**: la conducta depende de $(W_q,W_k)$ sólo a través de
> $W_q^\top W_k$. El generador de esa redundancia cae en el núcleo del Jacobiano lento en
> **todo** equilibrio no trivial del campo sin regularizar, de modo que ahí
> $0\in\mathrm{spec}(J)$, ningún equilibrio es hiperbólico, y la hipótesis
> $\kappa_0>0$ que pide el Teorema 1(i) **no es satisfacible tal cual** (⊢ el núcleo,
> instancia escalar; §6.4). El *weight decay* la repara —mueve ese autovalor a $-\mu$— y
> es, por lo tanto, parte del enunciado y no higiene numérica. Junto con K.1 —sobre el mapa
> acoplado $F$ el campo lento se anula y $J=0$— son **dos obstrucciones independientes**:
> K.1 vacía el cruce de Hopf sobre $F$; ésta vacía la hiperbolicidad sobre el campo lento
> sin regularizar, incluso en la instancia escalar reducida.

<!-- id: e7bedece-25c1-477d-af1c-c6d3f7a69a99 -->
### K.4 El sistema a dos escalas

<!-- id: 3586c6d5-f2eb-41d6-a692-d54c464b5b0c -->
> **Definición 7 (juego lento de reglas).** Sea $x \in \mathbb{R}^n$ el estado rápido
> conjunto —los estados de ambos jugadores y sus *teachers*, $x = (p, p', E, E')$— y sea
> $\theta = (\theta_P, \theta_E) \in \Theta$ (las reglas que aprenden) un par de **reglas**, con $\Theta \subseteq \mathbb{R}^{m_P} \times \mathbb{R}^{m_E}$ abierto, donde $\theta_X = (W_q^X, W_k^X, W_v^X)$ (los pesos del jugador $X$).
> **Capa rápida.** Con $\theta$ fijo, el estado evoluciona por el mapa acoplado de §2.2,
> $$x_{t+1} = F(x_t;\theta), \qquad F \in C^1.$$
> **Energías libres.** Cada jugador tiene $\mathcal{F}_X : \mathbb{R}^n \times \Theta_X \to \mathbb{R}$ (su sorpresa/error esperado) de clase $C^2$. La instancia del marco es la energía libre de la capa de
> atención (Apéndice C): para la persona,
> $$\mathcal{F}_P(x;\theta_P) = -\ln Z_P, \qquad Z_P = \sum_{j} \exp(\alpha_j^P/T), \qquad
> \alpha_j^P = (W_q^P\,p)^{\top}(W_k^P\,e_j),$$
> donde las regiones $e_j$ se leen del estado del entorno $E$; simétricamente
> $\mathcal{F}_E$, con las regiones leídas de $p$. La dependencia en el **otro** jugador
> entra por el estado $x$: esa es la atención mutua, y es lo que acopla el juego lento.
> **Capa lenta.** Cada jugador desciende su propia energía libre en su propia regla, al
> estado corriente:
> $$\theta_{k+1} = \theta_k - \eta_s\, g(x_k, \theta_k), \qquad
> g(x,\theta) := \big(\nabla_{\theta_P}\mathcal{F}_P(x;\theta_P),\;
> \nabla_{\theta_E}\mathcal{F}_E(x;\theta_E)\big) \text{ (gradiente del juego)}, \qquad \eta_s \ll \eta \text{ (paso lento)}.$$

El campo $g$ es el gradiente **parcial y miope**: cada jugador deriva su $\mathcal{F}$
sólo en su propia regla y con el estado congelado. Es lo que el algoritmo hace; la
alternativa —derivar a través del equilibrio rápido— es otro modelo, y la diferencia
reaparece en la Proposición 6(iii).

<!-- id: d0a88d1b-5c52-4c70-b577-fc86a567357f -->
> **Observación 5 ($W_v$ no aprende de $\mathcal{F}$).** En la instancia de atención,
> $Z_X$ no contiene $W_v^X$; por lo tanto $\nabla_{W_v^X}\mathcal{F}_X = 0$ y el flujo
> lento deja $W_v$ intacto. La sorpresa reescribe cómo el jugador consulta y gatea
> ($W_q, W_k$), no lo que devuelve ($W_v$). Mover $W_v$ exige otro objetivo (p. ej. un
> error de predicción completo); queda declarado.
> *(Verificación: Apéndice G.7.)* $\square$

**Esta salvedad carga mucho más peso del que aparenta.** No es sólo que $W_v$ no aprenda: el
gradiente de $\mathcal{F}$ en $\theta$ es proporcional al centroide ponderado de las regiones
$\langle e\rangle_w$, y la conducta $b=W_v\langle e\rangle_w$ es imagen lineal de **ese mismo**
centroide. Por lo tanto, en un punto fijo del mapa acoplado —donde $b=0$— el juego lento entero
se congela, no sólo su coordenada $W_v$. El Apéndice K.1 lo enuncia y lo mecaniza; el objetivo de
error de predicción que esta observación propone es exactamente lo que haría revivir el juego
lento.

<!-- id: e5ffe6cd-34ae-4816-ae10-96d581d88ff8 -->
> **Observación 5bis (dos canales independientes de acoplamiento).** $b=\sum_i w_iV_i$
> acopla por **dos** canales estructuralmente independientes: el enrutamiento —los pesos
> $w_i$, vía $W_q,W_k,T$— y el paso de valor —$V_i=W_ve_i$, vía $W_v$—. Si $W_v=0$,
> $b\equiv0$ para cualquier enrutamiento: el canal de enrutamiento no puede compensar la
> pérdida del canal de valor. Si los pesos son uniformes ($T\to\infty$ o $W_k\to0$,
> idealizado), el canal de valor se preserva exactamente, sólo reescalado por $1/R$: el
> canal de enrutamiento se apaga sin apagar el de valor. Ninguno de los dos canales puede
> sustituir al otro.
> *(Verificación mecánica: §6.4.)* $\square$

<!-- id: e3b30f34-da5e-4bfd-bcf8-5529f4fd118b -->
> **Observación 5ter (el espectro de la auto-destilación).** Sea $\beta\in(0,1]$ la tasa de
> la media móvil del *teacher*, $p'_{t+1}=(1-\beta)p'_t+\beta p_t$ —la actualización de §2.2,
> con $\beta:=\beta_P$—. Entonces el bloque de auto-destilación
> $(p,p')$, con la conducta apagada, se diagonaliza exactamente: la **diferencia**
> $d_t:=p_t-p'_t$ cumple $d_{t+1}=\bigl(1-(\lambda'+\beta)\bigr)d_t$, y la combinación
> $\beta p_t+\lambda' p'_t$ se **conserva**. Su espectro es, por lo tanto,
> $$\{\,1,\;1-(\lambda'+\beta)\,\}.$$
> Tres consecuencias. Primera: $\lambda'$ **sí** es un hecho espectral —determina un
> espectro propio—, aunque siga sin probarse identidad alguna con el $\lambda$ de la
> Definición 5. Segunda: el segundo autovalor tiene la forma $1-\gamma$ del margen de
> libertad dinámica, con $\lambda'+\beta$ en el papel de $\gamma$; en la dirección de
> **consenso** ese margen es exactamente **cero**, que es el caso «filo, sin punto fijo
> único» del Corolario 1 —un jugador perfectamente alineado con su propio *teacher* no tiene
> margen—. Tercera: la tricotomía del eje es $0<\lambda'+\beta<2$ contrae hacia el consenso,
> $\lambda'+\beta=2$ da autovalor $-1$ (período 2), y $\lambda'+\beta>2$ separa. (El barrido
> del Apéndice J **no** recorre este $\lambda'$: su $\lambda'$ es la ganancia de transmisión del
> instrumento y la frontera que cruza es $R_0=1$, §4.6.)
> *(Verificación mecánica: §6.4.)* $\square$

La hipótesis central, con nombre:

> **la estabilidad rápida en $\theta$ — estabilidad global de la capa rápida.** El campo rápido
> $h(x,\theta) := F(x;\theta) - x$ tiene un único equilibrio $x^*(\theta)$
> —equivalentemente, $F(\cdot;\theta)$ tiene un único punto fijo—, **globalmente
> asintóticamente estable** para $\dot x = h(x,\theta)$, y además
> $\rho\big(D_xF(x^*(\theta);\theta)\big) < 1$. Se escribe $\Theta_0 := \{\theta\in\Theta : \text{la estabilidad rápida en }\theta\}$;
> «la estabilidad rápida global alrededor de $\theta^*$» es «$\Theta_0$ contiene un abierto que contiene a
> $\theta^*$», que es lo que el Hecho 5 necesita. Refutar la estabilidad rápida es exhibir $\theta$ fuera de
> $\Theta_0$; no dice nada de otros $\theta$.
>
> **la estabilidad rápida local en $\theta^*$ — rama local de equilibrios rápidos.** Existen un entorno abierto
> $U \ni \theta^*$ y una rama $C^1$, $\theta \mapsto x^*(\theta)$ en $U$, de puntos fijos de
> $F(\cdot;\theta)$ con $\rho\big(D_xF(x^*(\theta);\theta)\big) < 1$ en todo $U$. Es todo lo que el
> Lema 2 y el Teorema 1 consumen. La estabilidad rápida global alrededor de $\theta^*$ implica la estabilidad rápida local (función
> implícita), y no al revés: la estabilidad rápida local admite otros equilibrios lejos de la rama, que es
> exactamente la situación medida en la rama saciada de dos jugadores (K.13), y basta con
> exhibir **un** equilibrio con $\rho<1$ y su cuenca (el cierre local del cuarto aviso).

Cuatro avisos sobre la estabilidad rápida. Primero: la Proposición 4 es su certificado **local** —si
$|\lambda| < 1$ para todo autovalor de $D_xF$, entonces $\mathrm{Re}\,\lambda - 1 < 0$ y
tanto el mapa como la EDO contraen localmente—; la globalidad es una hipótesis
genuinamente más fuerte, exigida por el Hecho 5, no un corolario. Segundo: mapa y EDO
comparten los equilibrios pero no, en general, la globalidad; la estabilidad rápida se enuncia para la EDO
porque es lo que consume el teorema importado. Tercero: en el ejemplo de la Proposición 9,
la estabilidad rápida es teorema (el mapa es afín y la Proposición 3 la da entera). **Cuarto — el aviso del mapa acoplado, el más
importante para leer todo lo que sigue: la estabilidad rápida se enuncia sobre $F$, el mapa acoplado de
*dos* jugadores más sus *teachers* (Definición 7, $x=(p,p',E,E')$ arriba). Ninguna
clausura de este apéndice —ni el núcleo linealizado (Apéndice K.2), ni el cableado
amortiguado (Apéndice K.3), ni la rama saciada (Observación 10/11/11bis, Apéndice
K.13)— analiza ese mapa: todas analizan el subsistema de un solo jugador con el
entorno **congelado** —la recursión de la Definición 1, que ni siquiera es una
instancia particular de $F$, porque la Definición 1 no tiene segundo jugador que
congelar—. Donde este documento dice "la estabilidad rápida cierra" o "la estabilidad rápida para la Definición 1
exactamente como está escrita" sin más calificador, léase *la estabilidad rápida de un jugador*, y
vuélvase acá. El cierre del mapa acoplado real sigue **abierto**, pero el candidato
natural —un argumento tipo *small-gain* sobre las sensibilidades cruzadas
$\|D_Eb^P\|,\|D_pb^E\|$— ya está construido y mecanizado, con su alcance exacto: si cada
jugador amortigua su propia desviación más la ganancia que recibe del otro,
$$|1-\lambda'| + \eta\big(\|D_pb^P\| + \|D_Eb^P\|\big) < 1, \qquad
|1-\mu'| + \eta\big(\|D_pb^E\| + \|D_Eb^E\|\big) < 1,$$
entonces el par $(p,E)$ contrae en norma del máximo y admite a lo sumo un punto fijo
conjunto. **Y eso da una tercera pieza**, que no estaba: iterando la contracción, toda órbita
**discreta** —desde cualquier estado inicial, no sólo cerca— converge al punto fijo, y lo
hace geométricamente,
$$d_\infty(x_k,x^\star)\,\le\,q^k\,d_\infty(x_0,x^\star),\qquad
q:=\max\{\,|1-\lambda'|+\eta(\|D_pb^P\|+\|D_Eb^P\|),\ 
|1-\mu'|+\eta(\|D_pb^E\|+\|D_Eb^E\|)\,\}<1 .$$
Que la contracción dé convergencia global no es corolario sin argumento —hay que iterarla—,
y ése es el eslabón que faltaba: contracción y unicidad estaban mecanizadas desde antes, la
iteración no. *(Mecanizado: ver §6.4, Definición 7 —la iteración que convierte la contracción en convergencia global, no sólo la
contracción—.)*

**Y conviene decir con precisión qué NO cerraba esa vía, porque eran tres cosas — y las tres
tenían una causa común.**

*Primero, el objeto.* Este par es más chico que $F$: dos jugadores **escalares** con las
copias EMA $p',E'$ **congeladas** —dos de las cuatro componentes de $x=(p,p',E,E')$—. Más
abajo se muestra que en la norma del máximo la extensión a las cuatro **no** se consigue,
porque las filas EMA son combinaciones convexas y suman 1.

*Segundo, la existencia.* Lo probado por *small-gain* es contracción, **a lo sumo** un punto
fijo, y convergencia **dado** un punto fijo.

*Tercero.* la estabilidad rápida se enuncia sobre la **EDO**, y la estabilidad de la EDO no se deriva de la
contracción del mapa en norma del máximo: el certificado de Lyapunov de este proyecto declara
en su propia cabecera que no se aplica a esa norma.

**La causa común es la norma.** La condición *small-gain* es suficiente y nunca necesaria, y
la instancia *softmax* saciada la **viola**: a la mitad de su umbral, el Jacobiano conjunto es
Schur-estable y contrae en norma **euclídea** en 24 de 24 instancias, y cumple la
desigualdad por bloques en 4 de 24 —la ganancia cruzada supera al margen propio $\eta\lambda_{\min}(H_P)$ en 20 de 24; la ganancia propia
$1-\eta\lambda_{\min}(H_P)$ va de $0.58$ a $0.99$— (§6.4). En norma euclídea las tres carencias
desaparecen a la vez, con **una** hipótesis puesta sobre el pseudo-gradiente $G$ del par y sin
derivadas: si en una bola alrededor de un equilibrio calculado $\hat x$ vale
$$\langle G x-G y,\,x-y\rangle\ \ge\ \mu\|x-y\|^2\quad\text{y}\quad
\langle G x-G y,\,x-y\rangle\ \ge\ \beta\|G x-G y\|^2$$
—monótono y cocoercivo; aquí $\mu$ y $\beta$ son estas dos constantes, no la norma $\mu'$ ni la tasa EMA $\beta$ de la Observación 5ter—, entonces para $\eta<2\beta$ el paso $x-\eta G(x)$ contrae con
factor $1-2\eta\mu+\eta^2\mu/\beta$; con el residuo $\|F\hat x-\hat x\|\le(1-c)r$ la bola es
invariante y el punto fijo **existe** y es único en ella (Banach sobre bola con certificado);
el equilibrio es $1/\mu$-Lipschitz en el parámetro (la mitad rápida de la Lipschitz global de los campos, ya no por
concesión); y $V=\|x-x^\star\|^2$ decae a tasa $2\mu$ a lo largo de la EDO, la norma en la que
el certificado de Lyapunov sí aplica. La constante $\beta$ no se mide: se **acota** desde el
Jacobiano, $\beta\ge1/(\sqrt L+\kappa/\sqrt\mu)^2$ con $L$ la parte simétrica y $\kappa$ la
antisimétrica (Baillon–Haddad perturbado; $\kappa<1\,\%$ de $L$ en las 24 instancias, por lo
que $\beta=1/L$ a 2 % y el umbral $\eta_0$ de K.13 es $2/L$). Las copias EMA en movimiento
tampoco desestabilizan: en el canal escalar la matriz $\bigl(\begin{smallmatrix}a&b\\\tau&1-\tau\end{smallmatrix}\bigr)$
es Schur-estable para todo $0<\tau\le1$ bajo el mismo margen $|a|+|b|<1$ del retardo —y en dimensión general con bloques
simétricos, por la misma reducción de Rayleigh que K.13 usa para el retardo—, y el
sistema de cuatro componentes medido es estable en 144 de 144 casos con umbral nunca inferior
al instantáneo. El canal escalar está mecanizado y el barrido de 144/144 es numérico (§6.4, Teorema 1).

**Una definición, tres normas.** *El auto-amortiguamiento domina a la ganancia recibida:*

| Norma | Veredicto |
|---|---|
| máximo por bloques | contracción + unicidad + convergencia **dado** un punto fijo; existencia ∅; EDO ∅ |
| euclídea (monotonía + cocoercividad en bola) | existencia + unicidad + invariancia + Lyapunov de la EDO |
| máximo ponderada | **falla**: el bloque de auto-destilación es estocástico y su dirección de consenso es neutra (ver §6.4, Definición 7) |

De modo que lo honesto es: **la estabilidad rápida local —existencia, unicidad y estabilidad en una bola
alrededor del equilibrio observado— es teorema para el par, con $\mu$ y $\beta$ sobre la bola
estimados por muestreo y $\beta$ acotado.** El paso del Jacobiano puntual a la bola está mecanizado
—el promedio del Jacobiano a lo largo del segmento, desde la regla de la cadena para $DG$—
y, con una constante de Lipschitz de $DG$ en forma cerrada, el certificado cierra en las 24
instancias sin muestrear en la bola (§6.4); lo que queda a mano es la fórmula de $DG$ para el
softmax explícito y esa constante; y las copias EMA en dimensión general con bloques
simétricos son Schur-estables para todo $\tau$ bajo el margen del retardo (§6.4). Y la estabilidad rápida **global** no se cierra porque es falsa: el Apéndice K.13 muestra
multiestabilidad en la rama saciada de dos jugadores.

**Y esa misma desigualdad paga más de lo que se le pidió.** El Hecho 5 no exige sólo la estabilidad rápida:
exige además la **Lipschitz global de los campos** y la **acotación casi segura**,
$\sup_k(\|x_k\|+\|\theta_k\|)<\infty$. Sobre la mitad rápida, las tres salen de la misma
condición y sin hipótesis nueva:

- **la estabilidad rápida** por la iteración de arriba;
- **la Lipschitz global de los campos**, para el campo rápido, porque las constantes $\|D_pb^P\|,\|D_Eb^P\|,\dots$ que
  la condición *small-gain* usa **son** las constantes de Lipschitz globales que la Lipschitz global de los campos pide:
  suponerla es concederla;
- **la acotación casi segura**, porque una contracción **acota gratis**: como $q^k\le1$, la órbita nunca se aleja
  del punto fijo más que su distancia inicial, $d_\infty(x_k,x^\star)\le d_\infty(x_0,x^\star)$
  para todo $k$. No hace falta converger para estar acotado — basta no alejarse
  (`orbit_bounded_by_initial_distance`, `coupled_orbit_bounded`).

**¿Alcanza con subir la temperatura?** La pregunta es natural, porque el régimen amortiguado
del Apéndice K.3 cierra la estabilidad rápida de **un** jugador bajo un umbral de temperatura, y lo que ese
umbral prueba —$\|(1/T)\mathrm{Cov}_w(V,C)W_q\|_{op}\le1$— **es** una cota sobre $\|D_pb\|$
por la identidad de fluctuación-disipación del Apéndice C, o sea sobre una de las cantidades
que *small-gain* necesita acotadas. La aritmética de la composición funciona: si las cuatro
sensibilidades estuvieran bajo $C/T$, bastaría $T>2\eta C/\min(\lambda',\mu')$
(mecanizado, §6.4).

**La respuesta es no, y este trabajo ya lo había demostrado en otro lado.** Las
sensibilidades **cruzadas** —que son las que cargan todo el contenido de *small-gain*— no
decaen a cero con $T$: se descomponen en un canal de **enrutamiento**, que sí se apaga como
$K/T^2$, y un canal de **valor** con piso $c_V=\|W_v\|$ independiente de la temperatura. Con
ese piso, ningún $C$ satisface $\|D_Eb^P\|\le C/T$, de modo que la hipótesis de la composición
es insatisfacible justamente cuando el acoplamiento es no trivial. Lo dice
`temperature_cannot_rescue`: si el criterio de valor falla, **ninguna** temperatura satisface
*small-gain*. Y su recíproco, `value_channel_iff_smallgain_reachable`, da la caracterización
exacta: la región *small-gain* es no vacía **si y sólo si** el canal de valor pasa.

Lo que la composición sí aporta, entonces, es la mitad de enrutamiento y una lectura precisa
del reparto: **la temperatura apaga el canal que enruta y no toca el que transporta valor.**
Y eso deja el peso donde el Apéndice K.13 ya lo había puesto —en $\|W_v\|$—, que es el
parámetro que la Observación 5 prueba que este objetivo **no puede aprender**. Subir la
temperatura no es una vía hacia la estabilidad rápida sobre el mapa acoplado; el criterio de valor sí lo es, y
no depende de $T$.

**Que el umbral diverja cuando la rigidez tiende a cero no es un artefacto de la cota.** Es
un hecho, y de la forma más dura: con $\lambda'=0$ la desigualdad *small-gain* pide
$\eta(\|D_pb^P\|+\|D_Eb^P\|)<0$, imposible para paso y sensibilidades no negativas salvo
acoplamiento exactamente nulo — **ninguna temperatura alcanza**
(`no_damping_forces_zero_coupling`). Leído al derecho, lo que la condición exige es
$$\eta\,\big(\|D_pb^P\|+\|D_Eb^P\|\big) \,<\, \lambda' ,$$
o sea **paso por sensibilidad menor que rigidez de identidad**
(`small_gain_needs_damping_above_gain`). La temperatura entra por el lado izquierdo,
achicando las sensibilidades; $\lambda'$ entra por el derecho y no se compensa con ella. De
ahí que subir $T$ sola no cierre nada si la identidad no se sostiene.

Conviene contrastar esto con la Observación 7, y con cuidado, porque la tentación es decir
que una explica a la otra y **no es cierto**. Allí la estabilidad rápida se resuelve por completo para $R=2$
y falla por el **signo** de la realimentación ($V_+>V_-$), no por falta de amortiguación: en
la rama de signo favorable $V_+<V_-$ la Observación 7 da estabilidad **global** con
$\lambda'=0$, es decir sin amortiguación ninguna. De modo que $\lambda'>0$ **no** es
necesario para la estabilidad rápida; lo que es necesario es para la **vía** *small-gain*.

Las dos condiciones suficientes son entonces genuinamente distintas y **ninguna contiene a la
otra**: el criterio de signo mira la dirección de la realimentación y no le importa la
magnitud; la condición *small-gain* mira la magnitud y no le importa el signo. La rama
estable de la Observación 7 es un caso donde la estabilidad rápida vale y *small-gain* no lo ve; y el régimen
amortiguado de dos jugadores es un caso que el criterio de signo, escrito para un jugador
sobre la recta, no alcanza. Que el trabajo tenga dos vías disjuntas hacia la misma hipótesis
es información sobre la hipótesis, no redundancia.

Y tiene una consecuencia de diseño que conviene decir en el vocabulario del marco: la
auto-destilación **no** es una comodidad de arquitectura que se pueda apagar para simplificar
el análisis. Es lo único que pone el término del lado derecho. En los términos de §2.2,
$\lambda'$ es la rigidez de la **identidad**; la desigualdad dice entonces que se puede
aprender rápido o se puede tener una identidad floja, pero no las dos cosas — y da el cambio
exacto entre una y otra.

De las cuatro hipótesis del Hecho 5 quedan entonces, sobre este mapa, las **mitades lentas**
de la Lipschitz global de los campos y la acotación casi segura —que hablan de $\theta$, sobre el cual la condición *small-gain* no dice
nada— y **los pasos decrecientes**, que son una decisión de diseño del *schedule* y no un hecho del sistema.
Sobre las dos mitades lentas hay ahora respuesta, y en los dos casos es **negativa**: son
falsas, no abiertas, y por la misma estructura. Lo que queda abierto sobre este mapa no es
entonces una hipótesis del sistema sino la del *schedule*. Que
una sola desigualdad sobre las sensibilidades cruzadas cubra las tres mitades rápidas no es
un accidente de la demostración: es que las tres preguntan lo mismo —si el acoplamiento
devuelve menos de lo que recibe— medido de tres maneras.

**Empezando por la acotación casi segura.** La mitad lenta de
**la acotación casi segura** es falsa para la energía libre de la Definición 7 tal como está escrita, sin
regularizador. Escalar la regla, $W_q\mapsto cW_q$, escala todas las valencias; un solo
término de la partición ya da $Z(c)\ge e^{c\alpha_1/T}$, de donde
$$\mathcal F(c)\;\le\;-\,\frac{c\,\alpha_1}{T}\;\xrightarrow[c\to\infty]{}\;-\infty$$
siempre que alguna valencia sea positiva. La energía **no está acotada por abajo** a lo largo
del rayo de escala: no existe argumento de coercividad para la acotación casi segura, y a lo largo de ese rayo el
descenso no se detiene. (Que $\|\theta_k\|$ diverja desde un $\theta_0$ genérico no está
probado —el descenso podría estancarse en un estacionario fuera del rayo—; con paso constante
se observa, K.14, y con paso decreciente la acotación se recupera en la mayoría de los casos.)

En el vocabulario del marco: **si el entorno es en promedio atractivo, el objetivo no tiene
piso —su energía se va a $-\infty$ a lo largo del rayo de escala (mecanizado, §6.4)—
y con paso constante se observa que las reglas divergen, afilando la atención sin límite**
(K.14; la divergencia desde un $\theta_0$ genérico no está probada, ver arriba — la
no-coercividad es lo demostrado). Eso sube la acotación casi segura de «conjeturada» a **sin piso** —refutada como coercividad— en su mitad
lenta para la instancia real, y explica por qué sólo era teorema en el caso
lineal-cuadrático —ahí la energía es cuadrática y sí tiene mínimo—.

El contraste con lo anterior es la información: sobre el **mismo** sistema, la mitad rápida
queda **acotada** por la contracción y la mitad lenta **diverge**. No es que falte una prueba
para $\theta$; es que el objetivo que $\theta$ desciende no tiene fondo.

**Qué rompe exactamente, y qué no.** El Teorema 1 es un enunciado sobre la **EDO lenta** y
sólo necesita la estabilidad rápida, vía el Lema 2; sigue siendo cierto. Lo que necesita la acotación casi segura es el **Hecho 5**,
la reducción del algoritmo discreto a esa EDO. Sin la acotación casi segura, la EDO lenta **no es el límite del
algoritmo real**: el Teorema 1 no se vuelve falso, deja de hablar del sistema que se corre.
Esa distinción importa, porque es la diferencia entre un teorema equivocado y un teorema
sobre otra cosa.

**Y hay exactamente una reparación, que es la que todo el mundo ya aplica sin saber que la
necesita para esto.** Agréguese un término cuadrático $\tfrac{\mu}{2}\|\theta\|^2$ —*weight
decay*— y la energía pasa a ser **coerciva**: el cuadrático le gana al lineal, de modo que
$$\mathcal F_\mu(c)\;\ge\;\frac{\mu}{2}c^2-\frac{c\,\alpha_{\max}}{T}-\ln 2
\;\xrightarrow[c\to\infty]{}\;+\infty ,$$
los conjuntos de subnivel son acotados y **la acotación casi segura vale**, con umbral explícito
(`regularized_energy_coercive`). Enunciado así, el *weight decay* deja de ser higiene de
entrenamiento y pasa a ser **la condición que hace legítima la reducción a dos escalas**: sin
él no hay EDO lenta que aproximar, y el Teorema 1 —que es correcto— queda hablando de un
sistema que nadie corre. Es la clase de cosa que un marco que dice cuantificar debería poder
decir, y ésta es la forma en que la dice: no «conviene regularizar» sino **qué hipótesis del
teorema importado se cae si no se regulariza**.

**Y sobre la otra mitad lenta la respuesta también es negativa, por la misma estructura.** La mitad lenta de **la Lipschitz global de los campos** —Lipschitz global del campo lento— es **falsa**, no un hueco abierto. Las valencias $\alpha_i=p^\top W_q^\top W_k e_i$ son **bilineales** en las reglas: como función de $A:=W_q^\top W_k$ la energía es un *log-sum-exp* de Hessiano acotado, pero $\theta\mapsto A$ es **cuadrático**, de modo que el gradiente crece linealmente y su Jacobiano cuadráticamente. En la instancia escalar $R=2$, $c=(+1,-1)$, $T=1$ el campo lento es exactamente $g(q,k)=k\tanh(qk)$ —identidad, no analogía— y sobre el rayo $\theta_n=(u/n,n)$ el numerador crece como $n$ mientras la distancia cae como $1/n$: el cociente de Lipschitz crece como $n^2$.

Es el **mismo rayo de escala** que refuta la mitad lenta de la acotación casi segura, visto en la derivada en vez de en el valor — pero la reparación **no se hereda**: el *weight decay* le resta $\mu q$ al campo, que es un término globalmente Lipschitz, y una perturbación Lipschitz no puede reparar lo que no lo es. Las dos mitades lentas fallan por la misma estructura y sólo una se arregla con lo mismo.

Lo que sobrevive es preciso, y es lo que reemplaza a la Lipschitz global de los campos: el campo **sí** es Lipschitz en toda caja, con constante explícita $M+KL_mQ+K^2L_m$. La brecha es entonces **exactamente global-contra-local**, no una falla de regularidad, de modo que la versión del Hecho 5 que este mapa puede usar es la que pide **Lipschitz local más iterados acotados** — y los iterados acotados son justo lo que el *weight decay* ya compra vía la acotación casi segura, con umbral explícito. Leído así, el *weight decay* no es una hipótesis más: es **la que convierte dos hipótesis globales falsas en dos hipótesis locales verdaderas**. Todo esto está mecanizado (§6.4); lo que **no** se afirma es que esa versión local del Hecho 5 esté importada y verificada aquí — lo probado es qué hipótesis hace falta, no el teorema de dos escalas bajo ella.

*Alcance, y es el que decide cuánto pesa la refutación.* El contraejemplo es válido pero **no es alcanzable por la dinámica**. El paso lento conserva —de hecho **contrae**— el desbalance $q^2-k^2$: un paso de Euler lo multiplica por $(1-\eta^2m^2)$, identidad exacta, no aproximación —y ese factor tiene módulo $\le1$ mientras $\eta^2m^2\le2$ —que $|m|\le1$ y $\eta^2\le2$ garantizan—, que es la condición bajo la cual el paso no agranda el desbalance—. Y el rayo $(u/n,n)$ que rompe la constante de Lipschitz **sale de toda banda** $|q^2-k^2|\le B$, porque a lo largo de él el desbalance diverge. Juntas, las dos cosas dicen que desde cualquier inicialización la trayectoria queda confinada a una banda, y que la banda corta sólo un tramo **acotado** del rayo: el cociente de Lipschitz sobre lo alcanzable no diverge. La refutación es entonces una afirmación sobre **el dominio en que la hipótesis está enunciada**, no sobre el sistema que se corre —y ese invariante es arte previo: es el caso escalar de $QQ^\top-KK^\top$, cuya conservación en atención está demostrada, y demostrada completa, por Marcotte, Gribonval y Peyré (2025)—.

**Y la redundancia paga algo, no sólo cuesta.** Como la conducta ve únicamente el producto $u=W_q^\top W_k$, la pregunta natural es cuál es la dinámica **del observable**. Existe, y es autónoma, sobre la rebanada balanceada $W_qW_q^\top=W_kW_k^\top$ —y esa rebanada no es una hipótesis: con *weight decay* el desbalance $B$ cumple $\dot B=-2\mu B$ (identidad algebraica, ⊢), así que decae a tasa $2\mu$ y el flujo **se fija el gauge solo**; el paso de esa identidad a «decae exponencialmente» es lectura de EDO y no está mecanizado—. Desbalance nulo es $|q|=|k|$, o sea **dos** ramas invariantes: en $q=k$ vale la ley de abajo y en $q=-k$ vale $\dot u=-2u(\tanh u+\mu)$, con umbral en $-\mathrm{artanh}(\mu)$ —la misma cuenca $|u|<\mathrm{artanh}(\mu)$, por simetría—. En la instancia escalar la ley reducida es
$$\dot u \;=\; 2u\,(\tanh u-\mu).$$
Con $\mu=0$ el lado derecho es $\ge0$ **siempre**: el juego lento empuja el score hacia arriba para siempre, que es la mitad lenta de la acotación casi segura fallando, vista ahora como un signo en **una** variable. Con $\mu>0$ el signo cambia exactamente donde $\tanh u=\mu$, y ese punto es único: **$u^\star=\mathrm{artanh}(\mu)$**. Debajo de $u^\star$ el score vuelve a cero; encima, escapa. Y conviene ponerla al lado de la
logística del Apéndice J, porque es **la misma forma normal con los papeles invertidos**: allí $\dot u=u\,(g\lambda'(1-u)-\mu')$, con un término de crecimiento **decreciente** en $u$ —autolimitado—, y el intercambio de estabilidad deja el equilibrio no trivial **estable**; acá el término de crecimiento es $2\tanh u$, **creciente** —autorreforzante—, y el mismo intercambio deja el no trivial **inestable**. Un sistema se asienta y el otro escapa por la monotonía de un solo término. Es la segunda vez que aparece el mismo motivo en este trabajo —el umbral de K.13, $T_c=\sigma_{\min}(C)$, rompe la simetría **por encima** de $T_c$, es decir en el borde espectral **inferior** y al **calentar**, mientras Curie–Weiss y las familias tipo Hopfield rompen al **enfriar**, en el borde superior fijado por $\lambda_{\max}$—, y sugiere que la inversión no es una rareza de K.13 sino lo que distingue un acoplamiento autorreforzante de uno autolimitado. Leído así, el coeficiente de *weight decay* deja de ser higiene y pasa a ser **el radio de la cuenca** —cuánto puede crecer el score antes de que el entrenamiento deje de volver— (⊢ el signo a cada lado y la unicidad; ∅ la existencia de $u^\star$, que pide valor intermedio; instancia escalar, §6.4).

Lo que queda abierto, dicho con precisión: **que el campo sea Lipschitz sobre la banda** no está probado en su composición —pero su paso de una variable sí: $\sup_u|u\tanh'(u)|\le1$ está ⊢ (holgado: el valor real es $\approx0.45$; §6.4), y la banda es invariante bajo el paso (⊢); lo que falta es la composición, y ahí el obstáculo es real: la banda $|q^2-k^2|\le B$ **no es convexa** (diagonal $(t,t)$ y $(t,-t)$ están dentro, su punto medio $(t,0)$ fuera), así que el segmento recto sale de la banda y la vía del promedio de segmento no aplica — la composición pide cálculo a lo largo de la banda, no un segmento—. Numéricamente la pendiente tiende a $1/T$. Hasta que la composición cierre, «la brecha es global-contra-local» es la lectura que la evidencia sostiene, no un teorema (§6.4).

Conviene decir qué mide la condición *small-gain*, porque sobre la familia de claves del puente
AC→atención (los vértices normalizados de $\{-1,+1\}^n$, Proposición 1/F.6) se puede
identificar exactamente. Ahí la *softmax* factoriza por coordenada, de modo que la media de
cada coordenada es un $\tanh$ de su propio campo; luego **cualquier** transporte lineal
$V=MC$ da una **suma** de $\tanh$ —$b_1=\tfrac{m_1}{s}\tanh a_1+\tfrac{m_2}{s}\tanh a_2$—
sin que haya que suponerlo: la forma separable es lo que la estructura de producto obliga.
Y entonces la ganancia cruzada **es** el término fuera de la diagonal del transporte,
acotada por $|m_2|/s$: con $m_2=0$ la constante cruzada no es chica sino **cero** —la
conducta de una coordenada no depende en absoluto de la otra— y el problema acoplado
degenera en dos problemas de un jugador, donde la condición *small-gain* se cumple sola.
Todo su contenido vive, por lo tanto, en $m_2\neq0$, y lo que mide es **cuánta
off-diagonal de transporte tolera el par**. *(Alcance: es la familia de claves de cubo con
transporte **lineal**, $n=2$ coordenadas; un transporte no lineal no tiene por qué dar una
suma de $\tanh$, y esta partición por coordenadas no se compone con el reparto $1/R$ en
regiones —son dos instancias del mismo modelo, no una composición—.)*

Lo que falta para que eso sea la estabilidad rápida es
explícito y no menor. Las copias EMA $p',E'$ quedan congeladas —dos de las cuatro
componentes de $x$—, y descongelarlas no es cuestión de agrandar la matriz de ganancias:
la actualización EMA es una combinación convexa, de modo que su fila suma exactamente uno,
y la fila del propio jugador pasa a valer $|1-\lambda'|+|\lambda'|=1$ más el término de
conducta en cuanto $p'$ deja de ser constante. En norma del máximo lisa el argumento no es
difícil sino imposible, y ponderar las componentes tampoco lo salva: si toda fila suma uno
o más, no hay pesos positivos que den factor menor que uno. Es una obstrucción de la
**norma**, no del sistema: en norma euclídea la misma fila tiene norma cuadrada
$(1-\tau)^2+\tau^2<1$, el canal escalar con la copia EMA es Schur-estable para todo $\tau$
bajo el margen del retardo, y el sistema de cuatro componentes medido en K.13 es estable en
144 de 144 casos —aunque su norma contractiva necesita términos cruzados estado↔copia, no un
peso por bloque—. La razón es estructural y vale
la pena decirla, porque reorienta el problema. El bloque de auto-destilación es una matriz
**estocástica** —cada fila es una mezcla convexa—, luego tiene autovalor uno con autovector
constante: la dirección de **consenso** $p=p'$ es neutra. Sin término de conducta, el
conjunto de equilibrios de la auto-destilación no es un punto sino una **recta**, y la
unicidad que la estabilidad rápida pide falla de entrada; ninguna norma contrae sobre un continuo de puntos
fijos. Lo que rompe la degeneración es la conducta: con el término $\eta b$, un punto de la
diagonal es fijo si y sólo si $b$ se anula ahí, de modo que la conducta **recorta** la recta
de consenso al conjunto de sus ceros. La unicidad del equilibrio bajo auto-destilación,
entonces, no se decide con argumentos de contracción sino contando ceros de $b$ —y sobre la
familia de claves-cubo ese cero es único—. El argumento es además escalar, la estabilidad asintótica **global** de la
EDO no se deriva de la contracción del mapa. Lo que sí quedó resuelto es cuándo esa
región es **no vacía**, y la respuesta corrige la intuición inmediata. La cota de
Jacobiano de la softmax decae como $1/T^2$, lo que invita a pensar que basta subir la
temperatura para desacoplar a los jugadores; es falso, y lo dice la Observación 5bis. El
acoplamiento viaja por dos canales independientes, y con pesos uniformes el de valor
sobrevive intacto salvo el reescalado por $1/R$. Separando ambos,
$\|D_Eb^P\| \le K/T^2 + c_V$, la temperatura sólo apaga el primer sumando, y la región
*small-gain* resulta no vacía **si y sólo si**
$$|1-\lambda'| + \eta\,c_V < 1,$$
el **criterio del canal de valor**. En el régimen de pesos uniformes, donde el criterio se
decide, $c_V$ se calcula sin diferenciar la *softmax*: ahí la conducta es
$b=(W_v/R)\sum_ie_i$, lineal en el entorno. Y el cálculo matiza el reescalado por $1/R$ de
la Observación 5bis, porque el descuento depende de **cómo** cambia el entorno. Si cambia
una sola región, la conducta se mueve $(W_v/R)\,d$ y el $1/R$ protege. Si el entorno se
desplaza **coherentemente** —todas las regiones a la vez—, se mueve $W_v d$ exactamente: el
promedio se cancela contra las $R$ regiones que se movieron y **no hay descuento alguno**.
Como $|W_v|$ se alcanza, la constante es óptima y el criterio queda
$$|1-\lambda'| + \eta\,|W_v| < 1.$$
La lectura vale la pena: repartir el entorno en muchas regiones amortigua el cambio
**puntual**, no el **sistémico**; un entorno que se desplaza entero atraviesa el canal de
valor a fuerza completa, con cualquier número de regiones y a cualquier temperatura.

Y hay una consecuencia para el juego lento que conviene no pasar por alto, porque acota
dónde puede vivir el $\Theta_0$ que la estabilidad rápida postula. El criterio depende de $W_v$; la
Observación 5 prueba que el flujo lento deja $W_v$ intacto, porque $Z$ no lo contiene. El
único parámetro que decide si el juego acoplado se estabiliza es, entonces, exactamente el
único que el aprendizaje de reglas no puede mover: la sorpresa reescribe $W_q$ y $W_k$ —qué
mira el jugador y cómo lo gatea— y deja intacto cuánto lo mueve lo que ve. La estabilidad
queda fijada en la inicialización, y la rebanada $W_v$ constante por la que se desplaza el
flujo está entera dentro o entera fuera de la región estable. Un jugador no puede aprender a
estabilizar su relación con el entorno bajo este objetivo; para eso hace falta el otro
objetivo que la propia Observación 5 declara pendiente —el error de predicción completo—, y
vale la pena decir qué pasa cuando se lo instancia, porque la respuesta no es la cómoda. La
conducta es lineal en $W_v$, $b=W_v\bar e$ con $\bar e:=\sum_iw_ie_i$ la región promedio
ponderada, y $\bar e$ no depende de $W_v$ —eso *es* la Observación 5—, de modo que el error
de predicción es exactamente cuadrático y su descenso, resoluble en forma cerrada. Su
gradiente, a diferencia del de la energía libre, se anula sólo cuando la conducta ya
reproduce el objetivo; el paso es afín y contrae hacia
$$W_v^\star=\frac{y}{\bar e},$$
el único paso de valor que reproduce exactamente el objetivo $y$. Aprender a predecir, por
lo tanto, **sí** mueve la estabilidad, pero no la garantiza: el $W_v$ aprendido cumple el
criterio del canal de valor si y sólo si
$$|1-\lambda'| + \eta\,\frac{|y|}{|\bar e|} < 1,$$
es decir **sólo si el objetivo es chico frente a la escala del entorno que se lee**. Un
jugador que persigue una meta grande respecto de su señal ambiental aprende un paso de valor
grande y se desestabiliza; en el caso límite $y=0$ —predecir que no hay que moverse— el paso
de valor aprendido es nulo y la estabilidad se alcanza siempre. El análisis es del descenso
en $W_v$ con $y$ y $\bar e$ congelados: en el juego completo ambos se mueven, porque los
pesos dependen de $W_q,W_k$, que el flujo lento sí reescribe. Con $T$ finita el término de
enrutamiento sí depende de $W_q,W_k,T$ y sí se mueve, de modo que la invariancia es exacta
para el criterio del canal de valor y aproximada fuera de él. Queda
pendiente la identidad de fluctuación-disipación en la dirección **cruzada** fuera del
régimen uniforme: la mecanizada es $D_pb$, no $D_Eb$. El único resultado que trata dos
jugadores
co-evolucionando sin congelar nada, la Proposición 9 (Apéndice K.9), sigue siendo la
excepción, y aun ahí sin los términos EMA que $F$ incluye.**

**El umbral rápido-lento, con nombre.** la estabilidad rápida merece ese nombre porque es, literalmente,
el punto de tránsito entre dos objetos que de otro modo viven en registros distintos —un
umbral en el sentido de puerta, no en el de cruce numérico: no debe confundirse con los
tres umbrales $\gamma=1$/$|\lambda|=1$/$\Lambda=0$ de la frontera crítica (misma lectura en la
rama $\gamma\ge0$ y en el régimen hiperbólico; $\kappa_0=0$ es su versión de reglas en el
límite $\eta_s\to0^+$; §4.4, Apéndice B), que miden *cuándo* una cantidad cruza un valor; éste mide si existe
siquiera un lado estable del que partir—. La conducta $b=(V\cdot N)/C$ (Definición 1) es
un objeto de **un instante** —atención, filtro KL (Kullback–Leibler) óptimo, promedio térmico (Apéndice
C)—; el juego lento $\dot\theta=-\bar g(\theta)$ de arriba, con las dos libertades
($\gamma$, $|\lambda|$, §4.4), la Reina Roja rotacional (Definición 9, Apéndice K.8) y los ciclos de
Hopf (Apéndice K.14), es un objeto sobre **trayectorias de reglas**. La estabilidad rápida es exactamente la
condición que permite cruzar de uno al otro: sin un equilibrio $x^*(\theta)$ único y
globalmente estable para cada $\theta$, el Jacobiano del juego $J(\theta)$ del Lema 2(ii)
siguiente —de donde sale todo lo que sigue, Proposición 7 en adelante— no es siquiera un
objeto bien definido. Por eso el alcance condicional del Teorema 1 (arriba) no es
una nota al margen: es la declaración honesta de que, para la instancia que motiva todo el marco —atención
*softmax* real—, la estabilidad rápida es falsa ahí, Observación 7. El umbral se
cierra, condicionalmente, por dos ejes independientes (de los tres que
Apéndice K.10 enumera en total): relajar el **núcleo** de
atención (*softmax* → lineal, Apéndice K.2, sin umbral: un modelo distinto); o relajar el **cableado** en vez del núcleo,
con *softmax* real intacto y umbral en $T$ (Apéndice K.3) —el tercer eje, la rama saciada (Apéndice
K.13), cierra sin umbral en $T$, condicional en cambio al paso $\eta$—. La forma aditiva
real de la Definición 1 no se toca —permanece, comprobadamente, inestable en el ejemplo
trabajado—.

<!-- id: 73652025-8216-4bfd-9cf7-0251504aa2e9 -->
> **Lema 2 (regularidad y sensibilidad del equilibrio).** Bajo la estabilidad rápida local en $\theta^*$ —con su
> entorno $U$ y su rama $x^*$—, con $F \in C^1$ y $\mathcal{F}_X \in C^2$:
> **(i)** $x^* \in C^1(U)$, con ($D_\theta$: Jacobiano respecto de $\theta$)
> $$D_\theta x^*(\theta) = \big(I - D_xF\big)^{-1} D_\theta F\,\Big|_{(x^*(\theta);\,\theta)};$$
> **(ii)** el campo lento promediado $\bar g(\theta) := g\big(x^*(\theta), \theta\big)$
> es $C^1$, y su Jacobiano —el **Jacobiano del juego** $J(\theta) := D\bar g(\theta)$
> (quién empuja a quién, y con qué fuerza, cuando ambas reglas cambian a la vez)—
> tiene bloques (con $X \neq Y$)
> $$J_{XX} = \nabla^2_{\theta_X\theta_X}\mathcal{F}_X
> + \nabla^2_{\theta_X x}\mathcal{F}_X\;\partial_{\theta_X}x^*, \qquad
> J_{XY} = \nabla^2_{\theta_X x}\mathcal{F}_X\;\partial_{\theta_Y}x^*,$$
> todo evaluado en $(x^*(\theta);\theta)$. En general $J$ **no es simétrico**: ni los
> bloques cruzados son transpuestos mutuos, ni los diagonales son simétricos (el término
> de sensibilidad no lo es). *(Demostración: Apéndice K.15.)*

<!-- id: 71586fe0-d00b-4ddf-b708-beeb70010abd -->
### K.1 Forma normal de Hopf en el cruce $\min\Re\lambda=0$ — espectro mecanizado, coeficiente cúbico no instanciado

En la instancia LQ de la Proposición 9 el campo reducido es exactamente lineal
($\bar g=J\theta$), luego $l_1\equiv0$ — centro lineal degenerado, no Hopf genérico
(Proposición 9(iv)). En la instancia *softmax* no hay forma cerrada para evaluar $l_1$.
Lo que sigue es el procedimiento estándar, declarado como tal, no ejecutado sobre
ninguna instancia concreta de este paper.

**Y sobre el mapa acoplado $F$ el cruce no tiene instancia, porque el juego lento está
congelado.** En un punto fijo de $F$ la ecuación del *teacher* da $p'=p$, así que el término
de auto-destilación **se cancela exactamente** y la ecuación del estado colapsa a $b=0$
—para todo $\lambda'$: la rigidez de la identidad no sostiene el juego lento—. Como
$b=\sum_iw_iW_ve_i=W_v\langle e\rangle_w$, con $\langle e\rangle_w$ el centroide ponderado
de las regiones, $W_v$ inyectiva fuerza $\langle e\rangle_w=0$; y los dos gradientes lentos
miopes son múltiplos de **ese mismo** centroide,
$$\nabla_{W_q}\ln Z=\tfrac1T\,W_k\langle e\rangle_w\,p^{\top},\qquad
\nabla_{W_k}\ln Z=\tfrac1T\,W_qp\,\langle e\rangle_w^{\top},$$
con $\nabla_{W_v}\ln Z=0$ ya por la Observación 5. Luego $\bar g\equiv0$, $J=D\bar g=0$ y
$\det J=0$, mientras el cruce pide $\det J>0$ —y la Definición 8 pide
$0\notin\mathrm{spec}\,J$, que tampoco se puede satisfacer—. Nada de esto usa la atadura
saciada: vale en el campo **libre**.

**La dicotomía.** Los pesos *softmax* son estrictamente positivos, así que
$\langle e\rangle_w=0$ exige que $0$ esté en el casco convexo de las regiones. Por lo tanto,
o la capa rápida equilibra —y entonces el juego lento está congelado— o no equilibra —y
entonces la estabilidad rápida falla por **ausencia** de equilibrio, no por inestabilidad—.

*Causa raíz, y qué habría que cambiar.* $\mathcal{F}=-\ln Z$ no contiene $W_v$
(Observación 5) y su gradiente en $\theta$ es proporcional al mismo $\langle e\rangle_w$ del
que $b$ es imagen lineal: «la ruta deja de sorprender» y «el paso residual se detiene» son
**la misma condición**. La Observación 5 ya nombra el arreglo —mover $W_v$ exige otro
objetivo, por ejemplo un error de predicción completo—; lo que se añade acá es que esa
salvedad no es una nota al pie sobre el canal de valor, sino la que sostiene **todo** el
juego lento.

*Alcance, sin inflar.* $l_1$ **sigue sin calcularse**: lo que se prueba es que no hay dónde
evaluarlo sobre $F$. Esto **no** refuta el Teorema 1, que sigue siendo un teorema condicional
correcto sobre la EDO lenta, ni toca las clausuras de este apéndice sobre objetos
**reducidos** —el par escalar con las copias EMA congeladas, la rama saciada, o la instancia
LQ de la Proposición 9, donde $\bar g=J\theta$ **no** es nulo precisamente porque su capa
rápida no es el mapa residual de atención—. Lo que sí queda tocado es leer esas clausuras
como si hablaran de $F$. La hipótesis de inyectividad de $W_v$ es exacta y no cosmética: con
$W_v$ singular el equilibrio admite $\langle e\rangle_w\in\ker W_v$ no nulo y el campo lento
no se anula. Mecanizado con su contraejemplo dentro del archivo (§6.4).

En el cruce $\min\Re\lambda=0$ (i.e., $\mathrm{tr}(S_J)=0$ —$S_J$ la parte simétrica de $J$, Apéndice K.8—, $\det J>0$), el signo del coeficiente cúbico en la reducción de variedad central determina la naturaleza del Hopf:

- **Coeficiente $<0$**: Hopf **supercrítico** — emerge un **ciclo límite atractor**, a diferencia de la Proposición 9(iv) en $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$, cuyas órbitas cerradas son **neutras** —estables en el sentido de Lyapunov, no atractoras: da un ciclo, no una espiral que colapsa a él.
- **Coeficiente $>0$**: Hopf **subcrítico** — emerge un **ciclo límite repulsor** + inestabilidad del punto fijo (órbitas divergen espiralmente).

**Procedimiento de cálculo** (Kuznetsov, 2004, §3.4):

1. Centrar el sistema en el equilibrio $\theta^*=0$: $\dot\theta = J\theta + F(\theta)$ con $F(\theta)=O(\|\theta\|^2)$.
2. Calcular autovalores $\pm i\omega$ de $J$ ($\omega=\sqrt{\det J}$) y autovectores $q,\bar q$.
3. Calcular el coeficiente de Lyapunov de primer orden:
   $$l_1 = \frac{1}{2\omega}\mathrm{Re}\big(\langle p, C(q,q,\bar q)\rangle - 2\langle p, B(q, J^{-1}B(q,\bar q))\rangle + \langle p, B(\bar q, (2i\omega I - J)^{-1}B(q,q))\rangle\big)$$
   donde $B(\cdot,\cdot)$ y $C(\cdot,\cdot,\cdot)$ son los términos bilineal y trilineal del desarrollo de Taylor de $\bar g$, y $p$ es el autovector izquierdo.

<!-- id: 6845e707-e221-4608-8902-71893b2f9014 -->
### K.2 Régimen linealizado: atención lineal + energía libre cuadrática

El umbral rápido-lento (Apéndice K.4) tiene dos ejes de relajación independientes, no
uno: el **núcleo** de la capa rápida (*softmax* real vs. atención lineal, este apéndice)
y el **cableado** de su actualización (aditivo vs. amortiguado tipo Krasnoselskii-Mann,
Apéndice K.3, "el segundo eje"). Cada uno, tocado por separado, cierra **la estabilidad rápida de un
jugador** (K.4, aviso del mapa acoplado) por un
mecanismo distinto; el objeto que el paper realmente ejecuta —*softmax* real, cableado
aditivo (Definición 1)— es la esquina donde ninguno de los dos se toca, y es exactamente
la que sigue condicional o abierta (Observación 11/11bis para la rama saciada; el campo
libre en general).

Sustituir el *softmax* por una atención **bilineal pura** —sin mapa de rasgos, ni
siquiera el $\phi$ del *kernel trick* de Performer/Linear Transformer (Katharopoulos et
al., 2020), que motiva la idea general de relajar el núcleo pero cuya energía libre real
no es cuadrática (ver la nota de alcance más abajo)— con una energía libre
**cuadrática** cierra las brechas de las tres primeras hipótesis del puente como teoremas sin hipótesis pendientes, la acotación casi segura
como teorema en los regímenes convergente y de ciclo —el de escape no es acotado por
diseño, ver la tabla— y la definitud positiva de $S_J$ como condición **comprobable**
(Sylvester), no como teorema; los pasos constantes ya no son una brecha
regimen-específica —el Apéndice K.14 la cierra en general, condicional a la estabilidad rápida local—,
pero aquí sale gratis, sin siquiera esa condición:

| Componente | *Softmax* (Transformer estándar) | Atención lineal (este régimen) |
|------------|----------------------------------|--------------------------------|
| Capa rápida $F(x;\theta)$ | No lineal (*softmax*) | **Lineal en $\theta$** (bilineal cruda, sin mapa de rasgos) |
| Energía libre $\mathcal{F}$ | $-\ln Z$ (*log-sum-exp*) | **Cuadrática** $\frac{1}{2}\Vert b(\theta) - \text{target}\Vert^2$, $b=Q(K^\top V)$ |
| Hessiano $\nabla^2\mathcal{F}$ | Dependiente del estado | **Constante** (exacto, sin aproximación "congelada") |
| EDO lenta | $\dot\theta = -\bar g(\theta)$ (pseudo-gradiente) | **$\dot\theta = -J\theta$** con $J$ **constante** — lineal, pero **no** simétrica ni PSD: $\bar g$ concatena los gradientes de **dos** objetivos distintos y no es el gradiente de ninguna escalar (Lema 2, K.5), de modo que $J=H+\Sigma$ con $\Sigma\neq0$ genérico (Proposición 9(v)). Si fuera $-H\theta$ con $H\succeq0$ simétrica, los regímenes de **ciclo** y **escape** de la Proposición 9 serían imposibles |
| Borkar (Hecho 5) | Importado, no verificado para *softmax* | **Teorema de aproximación estocástica lineal** (estándar, sin hipótesis) |
| Estabilidad de la capa rápida | **Local, teorema bajo la estabilidad rápida local; global, falsa** (multi-estabilidad en 7/24 instancias con repertorios distintos; §6.4, Teorema 1) | **Teorema**: $\rho(M_{\text{lin}})<1$ comprobable ($M_{\text{lin}}$, la matriz lineal propia de la capa rápida de este régimen — no la $A$ antisimétrica de Proposición 7/Apéndice L, símbolo distinto) |
| Acotación casi segura | **Mitad rápida ⊢; mitad lenta sin piso** —refutada como coercividad en la instancia real sin regularizador; el *weight decay* la restaura (§6.4, K.4) | **Teorema**: sistema lineal $\Rightarrow$ acotado **en los regímenes convergente y de ciclo** (el régimen de escape, por diseño, no es acotado — ver los tres regímenes más abajo) |
| Pasos constantes | Cerrado en general (Teorema, Apéndice K.14), condicional a la estabilidad rápida local | **Teorema**: aproximación estocástica lineal estándar, incondicional |
| $S_J \succ 0$ | Conjetura | **Comprobable**: $\operatorname{tr}(S_J)>0 \land \det(S_J)>0$ (criterio de **Sylvester** para una simétrica $2\times2$ — no Routh–Hurwitz, que es sobre localización de raíces) |
| Proposición 9 | "Ejemplo trabajado" | **Exacta**: $J$ en forma cerrada. No es $\nabla^2\mathcal{F}$: la propia verificación de la Proposición 11 da $J=H+\Sigma$ con $H=I$ y $\Sigma\neq0$ |

**Definición del régimen.** A diferencia del *kernel trick* de Performer/Linear
Transformer —que sí usa un mapa de rasgos $\phi$ no lineal, típicamente
$\mathrm{elu}(\cdot)+1$ o, en la variante más cercana a *softmax*, $\phi(x)=\exp(x/\sqrt
d)$— este régimen descarta el mapa de rasgos por completo, dejando el producto bilineal
crudo:
$$
b = Q\,(K^\top V), \qquad
\mathcal{F}(\theta) = \frac{1}{2}\|b(\theta) - \text{target}\|^2,
$$
con $Q=W_q(\theta)p$ lineal en $\theta$ y $K,V$ fijos en este régimen (no funciones de
$\theta$). $b(\theta)$ es, por lo tanto, **lineal** en $\theta$ —composición de mapas
lineales—, luego $\mathcal F$ es una forma cuadrática genuina en $\theta$ y
$\nabla^2\mathcal F$ es constante sin aproximar nada: **no** la versión kernelizada de
Katharopoulos et al. (2020), cuyo mapa de rasgos no lineal (exponencial o de otro tipo)
hace que su propia energía libre no sea cuadrática ni su Hessiano constante para ningún
$\theta$ genérico —esa versión, junto con la *softmax* real, queda del lado "problema
abierto" de la tabla de arriba, no de este régimen bilineal—. El juego lento de reglas se
reduce al caso LQ de la Proposición 9 con $\alpha_{\text{fast}},\beta_{\text{fast}}$
pendientes fijas de la capa rápida y $\Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}}>0$
(de $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$). Los tres regímenes —convergencia
($\beta_{\text{fast}}-\alpha_{\text{fast}}<2$), ciclo exacto
$\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$ ($\beta_{\text{fast}}-\alpha_{\text{fast}}=2$),
escape ($\beta_{\text{fast}}-\alpha_{\text{fast}}>2$)— son teoremas directos del criterio
de Routh-Hurwitz 2$\times$2 demostrado desde cero (formalizado y verificado
mecánicamente).

**Interpretación de Lewin preservada.** El principio de contemporaneidad (pesos probabilísticos vía normalización *softmax*) se relaja: los pesos son no normalizados. Esto coincide con la motivación general de la arquitectura Performer/Linear Transformer, aunque no con su fórmula kernelizada exacta (ver arriba). El puente conceptual con el campo de Lewin (§2.1) se mantiene: "atención lineal = versión linealizada del campo de Lewin"; las brechas del *softmax* (la estabilidad rápida, la acotación casi segura, $S_J\succ0$) —y, junto con ellas, las de la atención lineal kernelizada real, con su mapa de rasgos no lineal— permanecen como **problemas abiertos para el régimen no lineal** —el puente pasos-constantes→EDO ya no es una de ellas: el Apéndice K.14 lo cierra ahí también, condicional a la estabilidad rápida local.

La capa rápida de este régimen tampoco es atómica: la equivalencia entre entrenamiento en tiempo de prueba y atención lineal (Liu et al., 2026) muestra que su desenrollado recurrente expone una escala temporal a nivel de token, gobernada por la misma forma de condición de contracción —radio espectral menor a uno— que este régimen ya prueba para el mapa de equilibrio rápido, un nivel más abajo (Zhou et al., 2026; Hatamizadeh, Choi y Kautz, 2026).

> *(Verificación mecánica: §6.4.)*

<!-- id: 2fb61a63-1682-4307-a040-d245f8845927 -->
### K.3 Régimen amortiguado: mismo núcleo *softmax*, cableado tipo Krasnoselskii-Mann/PageRank

El segundo eje del umbral rápido-lento (Apéndice K.4): relaja el **cableado** en vez del núcleo, con *softmax* real intacto.

| Componente | Recursión aditiva (Definición 1, hoy) | Recursión amortiguada (este régimen) |
|------------|----------------------------------------|----------------------------------------|
| Núcleo de atención | *Softmax* real | **Sin cambios** |
| Cableado de capa rápida | $p_{t+1}=p_t+\eta\,b(p_t)$ | $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ |
| Existencia de punto fijo | No incondicional | **Teorema** (Brouwer: $b:K\to K$ siempre, $K=\mathrm{conv}\{V_i\}$) |
| la estabilidad rápida de un jugador, $T=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ exacto | **Falsa** en el ejemplo trabajado (Observación 7) | **Parcial**: no-expansividad da existencia + convergencia de Krasnoselskii-Mann a *un* punto fijo (Opial, 1967) — no unicidad, $R$ general |
| la estabilidad rápida de un jugador, $T>\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ **estricto** | **Falsa** en el ejemplo trabajado (Observación 7) | **Teorema completo**, $R$ **general**: contracción de Banach en $K$, constante $c=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2/T<1$ — existencia, unicidad y $\rho(D_xF)<1$ estricto, ver Lema abajo |
| Mecanismo de prueba | — | Banach (umbral estricto, $R$ general); Krasnoselskii–Mann/Brouwer+Opial (umbral no estricto, existencia sin unicidad) |
| Requiere $W_v=W_k$ | — | **No** |

> **Lema (cierre vía Krasnoselskii–Mann, umbral no estricto).** Sea $K\subset\mathbb R^d$ convexo, cerrado,
> **acotado** y no vacío, y sea $b:K\to K$ continua. Si $b$ es **no-expansiva**
> ($\|b(x)-b(y)\|\le\|x-y\|$ para todo $x,y\in K$), entonces: **(i)** $b$ tiene al menos
> un punto fijo en $K$ (Brouwer, 1911 — exige $K$ compacto, es decir cerrado y acotado en
> $\mathbb R^d$, no sólo cerrado); **(ii)** para todo $\alpha\in(0,1)$ (intervalo abierto:
> el extremo $\alpha=1$ falla en general — la rotación del disco unitario es no-expansiva,
> tiene punto fijo, y sus iterados de Picard nunca convergen), la iteración
> de Krasnoselskii-Mann $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ converge, desde cualquier
> $p_0\in K$, a un punto fijo de $b$ (Opial, 1967) — **no necesariamente único**. Dos
> regímenes de este documento verifican la hipótesis de no-expansividad por caminos
> distintos, sin repetir este argumento: el cableado amortiguado de este apéndice, subiendo
> $T$ (más abajo); y la rama saciada de Observación 11 (Apéndice K.13), donde la
> convexidad la da gratis vía Baillon–Haddad (1977), sin necesitar cablear ningún
> $\alpha<1$ artificial.

> **Lema (cierre completo de la estabilidad rápida de un jugador vía Banach, umbral estricto).** Con la
> misma cota de
> Jacobiano que da el Lema anterior —$\|Db(p)\|\le\|W_q\|\|W_k\|\|W_v\|R_E^2/T$,
> **uniforme en $p$** (Popoviciu + Cauchy-Schwarz ponderada, la misma desigualdad que da
> la no-expansividad de arriba)—, si $T>\|W_q\|\|W_k\|\|W_v\|R_E^2$ **estrictamente**,
> sea $c:=\|W_q\|\|W_k\|\|W_v\|R_E^2/T<1$. Entonces, para $K$ convexo (el mismo casco de
> virtudes de arriba): **(i)** $b$ es $c$-Lipschitz en $K$ —la desigualdad del valor
> medio vectorial sobre el segmento $[x,y]\subset K$ (convexidad), integrando la cota
> puntual del Jacobiano a lo largo del segmento—; **(ii)** por Banach, $b$ tiene un
> **único** punto fijo $p^*\in K$, y **todo** $\alpha\in(0,1]$ —incluido $\alpha=1$,
> Picard directo sobre $b$, ya no excluido como en el Lema anterior— converge
> geométricamente a él: $\|p_{t+1}-p^*\|\le\big((1-\alpha)+\alpha c\big)\|p_t-p^*\|$;
> **(iii)** la EDO $\dot x=b(x)-x$ es globalmente exponencialmente estable en $p^*$
> —$\tfrac{d}{dt}\|x-p^*\|^2=2\langle x-p^*,b(x)-b(p^*)\rangle-2\|x-p^*\|^2\le
> 2(c-1)\|x-p^*\|^2<0$ para $x\ne p^*$—; **(iv)** $D_xF(p^*)=(1-\alpha)I+\alpha\,Db(p^*)$
> satisface $\|D_xF(p^*)\|\le(1-\alpha)+\alpha c<1$ estrictamente. Las tres cláusulas de
> la estabilidad rápida —único equilibrio, estabilidad global, $\rho(D_xF)<1$— quedan cubiertas **para el
> subsistema de un jugador** (K.4, aviso del mapa acoplado), para $R$
> **general**, no sólo $R=2$. *(Verificación mecánica: §6.4.)*

**Definición del régimen.** El cableado amortiguado, $\alpha\in(0,1)$ (el extremo $\alpha=1$ —reemplazo puro— queda fuera del alcance del Lema de arriba):
$$
p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t) \;=\; p_t+\alpha\big(b(p_t)-p_t\big),
$$
es una combinación convexa explícita entre el estado actual y la salida de atención —estructuralmente la misma familia que la actualización de PageRank (Page, Brin, Motwani y Winograd, 1999) y una iteración de Krasnoselskii-Mann sobre $b$—. Por el Lema de arriba, basta ver que $b$ es no-expansiva para tener existencia de punto fijo (Brouwer, ya que $b$ mapea el casco convexo de las virtudes $\{V_i\}$ en sí mismo) y convergencia global (Opial); esa condición se cumple siempre que $T$ sea suficientemente grande frente a la escala de $W_q,W_k,W_v$ —una condición sobre un escalar libre, siempre satisfacible subiendo $T$—; la razón de por qué basta ese umbral es la desigualdad de Popoviciu (cota de varianza) combinada con Cauchy-Schwarz ponderada, aplicadas a las virtudes $\{V_i\}$.

**Honestidad, en el mismo espíritu que el régimen anterior.** Lo que se relaja: la lectura de "paso pequeño hacia el equilibrio" (Apéndice C, codificación predictiva, fila "actualización") deja de ser una conexión residual y pasa a ser una media ponderada explícita entre el estado y la salida de atención.
No es una lectura ajena al paper: es, formalmente, la misma familia que la auto-destilación que el paper ya define en §2.2 ($p_{t+1}=(1-\lambda')p_t+\lambda'p'_t+\eta b_t$), con el caso especial $p'_t:=b(p_t)$ y $\eta:=0$ —el ancla deja de ser una copia EMA (Exponential Moving Average, media móvil exponencial) separada y pasa a ser la propia salida de atención, y desaparece el término aditivo extra que §2.2 suma aparte—.
Lo que se pierde: la lectura de "relajación paso a paso" que motiva la Definición 1 vía la conexión residual de Vaswani se reinterpreta como amortiguamiento explícito; lo que se gana: la estabilidad rápida de un jugador deja de ser una conjetura de trabajo para volverse un teorema condicional (completo, con umbral estricto, ver Lema de Banach arriba), sin necesitar $W_v=W_k$ (a diferencia de la vía de reemplazo puro de Hopfield/Ramsauer, Apéndice C).
La recursión aditiva real de la Definición 1 no se toca (Apéndice K.4); este régimen es una alternativa paralela, no un reemplazo.

**El umbral es suficiente, no ajustado.** Para la familia $C=(-1,0,1)$, $V=C$ (la misma
del párrafo de multiplicidad de Apéndice K.13), el umbral verdadero de no-expansividad es
$T^*=2/3$ en forma cerrada ($\sup_p\mathrm{Var}_{w(p)}(C)=2/3$, alcanzado exactamente en
$p=0$), frente al $T\ge1$ que da la mejor realización posible de
$\|W_q\|\|W_k\|\|W_v\|R_E^2$ para esa instancia —una brecha de $50\%$, probada, no
estimada—. La holgura viene de que la desigualdad de Popoviciu es estricta para $R\ge3$
(los pesos *softmax* nunca son una distribución de dos puntos): el umbral de este
apéndice es honesto como cota suficiente, pero no el más ajustado posible.

> *(Verificación mecánica: §6.4.)*

<!-- id: cbb42061-1c65-48b7-8e04-17d59b94f5f3 -->
### K.5 La reducción: el iterado lento sigue una EDO (importado)

> **Hecho 5 (aproximación estocástica a dos escalas: Borkar, 1997; Borkar, 2008, cap. 6).**
> Considérese el esquema
> $$x_{k+1} = x_k + a_k\big[h(x_k,\theta_k) + M^{(1)}_{k+1}\big], \qquad
> \theta_{k+1} = \theta_k + b_k\big[-g(x_k,\theta_k) + M^{(2)}_{k+1}\big],$$
> bajo: **la estabilidad rápida** —el umbral rápido-lento, arriba—, con $x^*(\cdot)$ Lipschitz en compactos
> (lo da el Lema 2); **la Lipschitz global de los campos** (del campo rápido y del lento); **los pasos decrecientes** (tamaños de paso que tienden a cero), con
> $\sum_k a_k = \sum_k b_k = \infty$, $\sum_k (a_k^2 + b_k^2) < \infty$ y $b_k/a_k \to 0$, y
> ruidos $M^{(i)}$ diferencias de martingala con segundo momento condicional acotado sobre
> trayectorias acotadas; **la acotación casi segura** (trayectorias acotadas casi seguramente): $\sup_k \big(\|x_k\| +
> \|\theta_k\|\big) < \infty$ casi seguramente. Entonces,
> casi seguramente, $\|x_k - x^*(\theta_k)\| \to 0$ y $\theta_k$ converge a un conjunto
> invariante internamente encadenado-transitivo de la **EDO lenta**
> $$\dot\theta = -\bar g(\theta), \qquad \bar g(\theta) = g\big(x^*(\theta),\theta\big).$$

Precisión sobre el alcance del Hecho 5, verificada aquí porque es fácil leerlo de más o de
menos. La conclusión sobre $\theta_k$ **no** exige que la EDO lenta tenga un equilibrio
globalmente estable: "converge a un conjunto invariante internamente
encadenado-transitivo" es la forma general —el iterado lento **rastrea** la EDO en el
sentido de pseudo-trayectoria asintótica (Benaïm, 1999; Borkar y Meyn, 2000)— y cubre por
diseño los casos en que esa EDO no converge a un punto: un ciclo límite o, como en la
Proposición 9, una órbita cerrada neutra son conjuntos internamente encadenado-transitivos
tan legítimos como un punto fijo. Lo único que el Hecho 5 exige de la EDO lenta es lo que
ya está en las cuatro hipótesis del puente: unicidad y estabilidad global de la capa **rápida** (para que
$x^*(\cdot)$ exista y sea Lipschitz) y acotación a.s. de los iterados —**no** una hipótesis
adicional sobre la propia dinámica lenta—.

Dos honestidades sobre el Hecho 5, antes de usarlo. Primera: el sistema de la Definición 7
tiene pasos **constantes** $(\eta, \eta_s)$ y es determinista; el Hecho 5 cubre la
idealización con pasos decrecientes y ruido de martingala. Con pasos constantes hay
*tracking* con error $O(\eta_s/\eta+\eta_s)$ —perturbación singular / convergencia
débil—, **cerrado como teorema condicional a la estabilidad rápida local y uniforme** (Apéndice K.14): no
se prueba aquí, se prueba ahí, con su propia lista de lo que ese cierre no compra.
Segunda: la acotación casi segura —iterados
acotados— tiene su mitad rápida probada en la bola de la estabilidad rápida local y su mitad lenta sin piso
(K.4: la energía libre no está acotada por abajo; el *weight decay* lo restaura); también
declarada.

Lo que el Hecho 5 compra: el objeto de estudio correcto del juego lento de reglas es la EDO lenta
$\dot\theta = -\bar g(\theta)$. Y una precisión de vocabulario: $\bar g$ es un
**pseudo-gradiente**. Concatena los gradientes propios de dos objetivos distintos y en
general **no es el gradiente de ninguna función escalar** —su Jacobiano no es simétrico
(Lema 2)—. Es un juego, no un descenso. Toda la teoría que sigue es sobre esa EDO.

<!-- id: f290ddd5-d003-4b68-b810-1a221c4c549e -->
### K.6 Estacionariedad: necesaria para Nash, no suficiente

<!-- id: 69fbb3fb-cc81-4333-929c-30c5101cbbc6 -->
> **Definición 8 (estacionario; Nash miope).** Un punto $\theta^* \in \Theta_0$ es
> **estacionario** si $\bar g(\theta^*) = 0$; equivalentemente, cada jugador cumple
> $\nabla_{\theta_X}\mathcal{F}_X\big(x^*(\theta^*);\theta_X^*\big) = 0$: condición de
> primer orden en la propia regla, con el estado de equilibrio congelado. $\theta^*$ es un
> **Nash local miope** si además cada $\theta_X^*$ es un mínimo local de
> $\theta_X \mapsto \mathcal{F}_X\big(x^*(\theta^*);\theta_X\big)$.

<!-- id: 187a887c-180d-49e7-8fdb-640275124ece -->
> **Proposición 6 (primer orden: necesario, no suficiente).**
> **(i)** Todo Nash local miope es estacionario.
> **(ii)** El recíproco es falso en general (basta una silla en un jugador); si además
> $\nabla^2_{\theta_X\theta_X}\mathcal{F}_X\big(x^*(\theta^*);\theta_X^*\big) \succ 0$
> para ambos jugadores, $\theta^*$ es un Nash local miope **estricto** —la condición de
> segundo orden del equilibrio de Nash diferencial (Ratliff, Burden y Sastry, 2016), aquí
> en su versión miope—.
> **(iii)** Estacionario del flujo no implica estacionario de los objetivos **reducidos**
> $\bar{\mathcal{F}}_X(\theta) := \mathcal{F}_X\big(x^*(\theta);\theta_X\big)$: la
> derivada total lleva el término extra $(\partial_{\theta_X}x^*)^{\top}\nabla_x \mathcal{F}_X$, que el algoritmo miope no computa.
> *(Demostración: Apéndice K.16.)*

Advertencia de estatus. La estacionariedad es lo que el flujo "ve", y no coincide con el
equilibrio de juego en ninguna dirección: Hessianos propios definidos positivos **no**
implican estabilidad del flujo acoplado —los términos de sensibilidad y los bloques
cruzados pueden desestabilizar; la Proposición 9 lo exhibe con Hessianos idénticamente
$1$—, y el flujo puede tener atractores que no son Nash. El catálogo de esas patologías
del juego de gradientes es Mazumdar, Ratliff y Sastry (2020).

Precisión (la Observación 2 y la Proposición 6(iii) no son el mismo fenómeno). La primera
es **epistémica** —identificabilidad: a $v$ constante los datos no llevan la derivada; se
remedia sondeando (Observación 6, Proposición 10, más abajo en Apéndice K.11)—; la segunda es
**algorítmica** —el gradiente miope omite un término que puede conocerse perfectamente; se
remedia sólo cambiando el algoritmo, no con más datos—. Testigo de que son independientes:
en el caso LQ (lineal-cuadrático, Proposición 9) todo se conoce en forma cerrada —brecha de identificación
nula— y aun así el gradiente miope y el reducido siguen difiriendo punto a punto (mismo
cero, flujos distintos: Proposición 9(vi)) —y no sólo eso: pueden discrepar hasta en el
**tipo** de estabilidad, no sólo en la trayectoria (Corolario 2bis, más abajo)—; recíprocamente, la construcción de la
Observación 6 bloquea incluso a un agente que sí quiera computar el gradiente reducido.
Comparten sólo el objeto: el término que la Proposición 6(iii) dice que el miope no
computa es exactamente el $D_\theta x^*$ que la Observación 6 muestra invisible en reposo
y la Proposición 10 muestra comprable sondeando. El algoritmo miope es, en este sentido
preciso, el agente que no sondea.

<!-- id: c73609a9-0bef-46a3-bbb4-838a22f3b944 -->
### K.7 El teorema de estabilidad local

<!-- id: d3eedbcc-131e-4d62-8af1-cc5caa667c09 -->
> **Teorema 1 (estabilidad local del juego lento — bajo la estabilidad rápida local).** Sea $\theta^*$
> estacionario del campo lento promediado $\bar g$, con la estabilidad rápida local en $\theta^*$ (K.4: una rama
> $C^1$ de equilibrios rápidos con $\rho(D_xF)<1$ en un entorno de $\theta^*$), y sea
> $J := J(\theta^*)$ el Jacobiano del juego (Lema 2). Para la EDO lenta
> $\dot\theta = -\bar g(\theta)$ (ver Alcance arriba y K.4, cuarto aviso: la rama saciada de dos
> jugadores satisface la estabilidad rápida local en la cuenca de su equilibrio calculado; ninguna instancia
> *softmax* libre no-trivial de $F$ está cerrada; ver Obs. 7, K.13):
> **(i)** si $J$ es **positivo-estable** —todo autovalor con parte real positiva,
> $\kappa_0 := \min_{\lambda\in\mathrm{spec}(J)}\mathrm{Re}\,\lambda > 0$ (la menor parte real, margen de estabilidad; en el filo del Hopf de Proposición 9, $\kappa_0\to 0$)—, entonces
> $\theta^*$ es localmente exponencialmente estable: existen $\delta, c, \kappa > 0$
> tales que $\|\theta(0)-\theta^*\| < \delta$ implica
> $\|\theta(t)-\theta^*\| \le c\,e^{-\kappa t}\|\theta(0)-\theta^*\|$ para todo $t \ge 0$;
> **(ii)** si algún autovalor de $J$ tiene parte real negativa, $\theta^*$ es inestable;
> **(iii)** si $\min \mathrm{Re}\,\mathrm{spec}(J) = 0$, la linealización es inconclusa:
> deciden los términos de orden superior, exactamente como en el filo de la Proposición 4.
> *(Demostración: Apéndice K.17; caso $2\times2$ verificado mecánicamente en Coq; el
> núcleo algebraico de (i) en dimensión general —el certificado de Lyapunov y su tasa
> de decaimiento, sin espectro de $J$— también, en mathcomp nativo (no WASM); ver §6.4.
> Ver §6.2 para la relación exacta con Ratliff–MRS y Borkar.)*

**Puente iterado → EDO (corolario del Teorema 1 con el Hecho 5).** Si además vale la estabilidad rápida
global alrededor de $\theta^*$, la Lipschitz global de los campos, los pasos decrecientes y la acotación casi segura —las hipótesis del Hecho 5, y es **aquí**,
no en el Teorema 1, donde se consumen—, el iterado lento de la Definición 7 rastrea la EDO
$\dot\theta=-\bar g(\theta)$ y sus atractores locales son candidatos legítimos al conjunto
invariante internamente encadenado-transitivo al que converge el iterado —el Hecho 5, por
sí solo, no da una probabilidad positiva de que la convergencia ocurra cerca de un atractor
dado en particular en vez de otro conjunto invariante—; en el caso (ii), el punto
estacionario existe pero **no es un destino del aprendizaje**: el juego de gradientes no lo
alcanza desde casi ninguna dirección. Para la atención *softmax* real ninguna instancia
satisface las cuatro (K.13): el Teorema 1 vale ahí, el puente no.

<!-- id: c9584388-d749-46b2-a52a-c555a343c00b -->
### K.8 Cooperativo y adversarial: $J = S_J + A$, y la Reina Roja rotacional

<!-- id: 8a3810b0-a262-4418-a4f8-c3c6837f042e -->
> **Proposición 7 (descomposición y cotas de Bendixson).** Sea $J = S_J + A$, con
> $S_J := \tfrac12(J + J^{\top})$ (parte cooperativa/simétrica) y $A := \tfrac12(J - J^{\top})$
> (parte adversarial/antisimétrica; ver Apéndice A para $S_J$ vs. $S=V\cdot N$). Entonces:
> **(i)** todo $\lambda \in \mathrm{spec}(J)$ cumple $\lambda_{\min}(S_J) \le \mathrm{Re}\,\lambda \le \lambda_{\max}(S_J)$ y $|\mathrm{Im}\,\lambda| \le \|A\|_2$
> (la cota de la parte real es Bendixson, 1902);
> **(ii)** si $S_J \succ 0$, $J$ es positivo-estable y $\theta^*$ es estable (Teorema 1(i)):
> **ninguna** intensidad de la parte antisimétrica desestabiliza un núcleo simétrico
> definido positivo;
> **(iii)** si $A = 0$, el espectro de $J$ es real: la estabilidad sólo puede perderse por
> un autovalor real cruzando $0$, nunca por rotación; recíprocamente, todo autovalor con
> $\mathrm{Im}\,\lambda \neq 0$ —el modo rotante— **exige** $A \neq 0$, y su velocidad de
> rotación está acotada por $\|A\|_2$;
> **(iii-bis)** *(unidades)* la partición $J=S_J+A$ **no es invariante** bajo un cambio de
> unidades por jugador (una similaridad diagonal $J\mapsto DJD^{-1}$, que deja el espectro
> intacto): en $m=2$, $DJD^{-1}$ es simétrica syss $b\,d_1^2=c\,d_2^2$, de modo que existe un
> cambio de unidades que vuelve $J$ simétrica **si y sólo si $bc>0$ o bien $b=c=0$** —este
> segundo caso es el degenerado en que $J$ ya es simétrica y $D=I$ sirve— y con $b=1,c=4$ la matriz tiene **parte antisimétrica no nula** como está escrita y se vuelve
> simétrica al medir un jugador en mitades, mientras que con $bc<0$ ningún cambio lo consigue. Luego «$A\neq0$» es una
> **etiqueta relativa a las unidades**, y el diagnóstico invariante de rotación es el de la
> Definición 9, por el espectro. Eso tiene una contrapartida útil: como $\mathrm{Re}\,\lambda$
> no depende de las unidades y $\lambda_{\max}(S_J)$ sí, la cota de **(i)** vale
> simultáneamente en todas y puede **minimizarse** sobre ellas; en $m=2$ el mínimo se alcanza y,
> cuando $bc>0$, la cota optimizada **es exactamente** el autovalor. La holgura que queda en el
> caso $bc<0$ no es un defecto de la desigualdad: es la parte rotacional que ninguna elección de
> unidades puede tocar. El mismo eje decide la robustez al **retardo de observación**: con
> $bc>0$ retardar al otro jugador sólo enlentece, con $bc<0$ puede desestabilizar, y en
> general la misma partición $J=S_J+A$ da el margen: radio numérico de la parte simétrica
> más norma de la antisimétrica por debajo de $1$ (Apéndice K.13).
> **(iv)** $\mathrm{tr}(J) = \mathrm{tr}(S_J)$; si $\mathrm{tr}(S_J) < 0$, algún autovalor
> tiene parte real negativa y $\theta^*$ es inestable (Teorema 1(ii)): un certificado
> computable de no-convergencia.
> *(Demostración: Apéndice K.18.)*

Lectura de juego. $S_J$ es la parte **potencial/cooperativa**: si $J(\theta)$ fuese
simétrico en todo un entorno, $\bar g$ sería localmente un gradiente (lema de Poincaré) y
el juego lento, un descenso común. $A$ es la parte **rotacional/adversarial**. La
descomposición análoga a nivel del campo entero —juegos potenciales más hamiltonianos— es
de Balduzzi et al. (2018). El Apéndice L muestra que esta $A$ no es sólo análoga a una
rotación: es un bivector de Clifford (Lema 3, Corolario 3).

<!-- id: 78a3e7a6-a40a-4aa2-9fe9-3eea127c6366 -->
> **Definición 9 (Reina Roja rotacional).** Un punto estacionario $\theta^*$ está en
> **régimen Reina Roja rotacional** si $J(\theta^*)$ es no degenerado
> ($0 \notin \mathrm{spec}\,J$), no es positivo-estable, y todo autovalor con
> $\mathrm{Re}\,\lambda \le 0$ tiene $\mathrm{Im}\,\lambda \neq 0$: la estabilidad falla
> por **rotación**, no por silla. En el flujo linealizado, las componentes de
> $\delta\theta(t) = e^{-Jt}\,\delta\theta(0)$ sobre esos modos oscilan con amplitud
> constante o creciente: las reglas se persiguen y el juego lento no se asienta.

Esto convierte la intuición de "Reina Roja a nivel de regla" en un enunciado con
tres partes probadas y una frontera declarada. **(a)** El régimen existe: la Proposición 9
lo exhibe en forma cerrada. **(b)** Por la Proposición 7, exige $A \neq 0$ (sin parte
adversarial no hay rotación) y $S_J \not\succ 0$ (la parte cooperativa no domina): ambas son
condiciones necesarias demostradas. **(c)** El umbral del juego lento de reglas no es un escalar
$\gamma$ un piso más arriba: es el **eje imaginario**. La convergencia del juego de reglas
se pierde cuando el espectro de $J$ lo cruza, y el análogo del filo $\gamma = 1$ es
$\min\mathrm{Re}\,\mathrm{spec}(J) = 0$. La frontera declarada: en el cruce exacto deciden
los términos no lineales (escenario tipo Hopf, no resuelto aquí), y lejos del régimen
local puede haber ciclos y caos de aprendizaje (Sato y Crutchfield, 2003); nada de eso se
afirma como teorema.

> **Dos "Reina Roja", un nombre.** Esta Reina Roja (espectro complejo
> cruzando el eje imaginario) no es la misma que la de §3.1 (autovalor real cruzando 1):
> allí el escape es monótono u oscilatorio con $\gamma > 1$; aquí, rotacional con
> $A \neq 0$. Ambas usan la metáfora de la Reina Roja de Van Valen (1973); el paper
> no postula una identidad entre ellas. Sí comparten un patrón, un piso de distancia: en
> ambas el entorno reacciona al empuje propio —una vez sobre el esfuerzo, lado $C$
> (autovalor real), otra sobre las reglas, lado $S$ (par complejo)— la misma partición
> $S/C$ de §2.1, leída dos escalas, no la misma cantidad (Proposición 8).

<!-- id: 904a7afe-0941-4139-a577-6d118b197170 -->
> **Proposición 8 (las dos Reina Roja son formalmente independientes).** Sea **RR1**
> —abreviatura de la **Reina Roja escalar**— la condición $\gamma=u'(v)>1$ del régimen de
> persecución (§3.1), y **RR2** —abreviatura de la **Reina Roja rotacional**— la condición de
> la Definición 9. Existen instancias del marco que satisfacen RR1 sin RR2, y viceversa:
> ninguna implica la otra.
> *(Demostración: Apéndice K.24.)*

**Por qué son independientes, y no sólo que lo sean.** La Proposición 8 exhibe la
independencia con instancias; el motivo es estructural, y separa las dos condiciones por
**tipo matemático**. La condición de signo —la que la rotación requiere— es **de orden**:
con velocidades $\mathrm{vel}_P=f(e-p)$ y $\mathrm{vel}_E=g(e-p)$ para $f,g$
**cualesquiera** estrictamente crecientes, el criterio entero sale en forma de **secantes**,
sin derivadas, sin linealidad y sin constantes. La condición de magnitud es **métrica**:
constantes de Lipschitz, razones, normas. Ninguna puede implicar a la otra porque no viven
en la misma estructura —y la Proposición 7(iii-bis) lo dice un piso más abajo: la de signo
es un **invariante** frente a cambios de unidades y la de magnitud no lo es—.

**De dónde sale el signo.** De la geometría de persecución-huida, y sin maquinaria: los dos
jugadores responden a la **misma** brecha $(e-p)$ —el perseguidor la cierra, el que huye la
abre—, y como $p$ entra **restando**, la respuesta cruzada del segundo lleva el signo dado
vuelta; el producto de las dos ganancias cruzadas es negativo. Eso da contenido a RR1 como
**origen** del signo que RR2 requiere, sin volverlas dependientes: por lo anterior, una es
de orden y la otra métrica.

**Y la condición de signo es general, no sólo bilateral.** Más abajo, el Corolario 1 da el
caso bilateral —$\gamma<0$ vuelve imaginarios los autovalores $\pm\sqrt{ac}$—; el enunciado
general es que **todo** régimen rotacional tiene las entradas fuera de la diagonal de signo
opuesto, porque la identidad de anillo
$(a-d)^2+4bc=(a+d)^2-4(ad-bc)$ hace que el criterio de antisimetría **sea** la condición de
discriminante. *(Alcance: el criterio por discriminante es sobre un Jacobiano; lo probado
en forma de secantes es la versión sin derivadas, y pasar de una a otra pide
diferenciabilidad —en ese límite la monotonía estricta da $b\ge0\ge c$ no necesariamente
estricto, de modo que el signo puede degenerar a cero. Verificación mecánica: §6.4.)*

**El mismo patrón, dos escalas.** El paralelo de la nota de arriba es más preciso que
"ambas reaccionan al empuje propio": el Corolario 1 (§4.2) muestra que, exactamente
cuando el acoplamiento escalar es de signo negativo ($\gamma<0$), los autovalores
$\pm\sqrt{ac}$ del caso bilateral se vuelven **imaginarios** y el sistema **oscila** —un
régimen rotacional que ya aparece en la capa **rápida**, sin necesitar $A\neq0$—. La
Reina Roja de reglas es el mismo mecanismo un piso arriba: la rotación aparece, en
**ambas** escalas, cuando el acoplamiento es antisimétrico o de signo cruzado —$\gamma<0$
abajo, $A\neq0$ arriba—, la misma partición $S/C$ de §2.1 leída dos veces, no la misma
cantidad (Proposición 8 ya lo prueba). En el vocabulario de las dos libertades, además,
las dos Reina Roja puntúan **distinto**: RR1 ($\gamma>1$, persecución) es baja-meta y
baja-continuación —cautiverio genuino, el campo gana y el jugador se disuelve o
escapa—; RR2 (rotacional, $A\neq0$) es baja-meta pero **alta**-continuación —el Nash
reducido existe y sigue siendo estricto, pero nunca se alcanza (§6.1 ítem 1)—, mientras
que las reglas mismas nunca se congelan: exploran para siempre, el ciclo es el juego
infinito a nivel de regla. El mismo nombre —"Reina Roja"— cubre un cuadrante distinto
del plano meta/continuación en cada caso; no son la misma falla leída dos veces, son dos
fallas distintas que comparten sólo el mecanismo (acoplamiento antisimétrico) y la
metáfora (Van Valen, 1973).

Dos mecanismos **independientes** cierran **la estabilidad rápida de un jugador** (K.4, aviso del mapa acoplado —
ninguno trata el mapa acoplado $F$ de Definición 7), no una secuencia donde cada uno
reemplaza al anterior. El primero es el **núcleo linealizado** (Apéndice K.2), cuyo juego
lento es exactamente el caso LQ de la Proposición 9 (Apéndice K.9, que lo resuelve en forma
cerrada dando las reglas como término independiente de un juego afín —el único con dos
jugadores co-evolucionando de verdad, aunque sin los términos EMA $p',E'$—): compra un
teorema incondicional pero para un **modelo distinto** —atención bilineal pura, no un
subconjunto de la *softmax* real—. El segundo es el **cableado amortiguado** (Apéndice K.3),
sobre el subsistema de un jugador (Definición 1, entorno congelado): compra un teorema
condicional sobre $T$, éste sí **sobre la instancia *softmax* real**. (K.10 trata además un
tercero, la rama saciada de Observación 10/11, Apéndice K.13, de mecanismo distinto —
operadores monótonos—.) Los dos mecanismos de este párrafo se
verifican mecánicamente en los casos que §6.4 documenta: el núcleo linealizado (K.2) completo; LQ
parcial —de la Proposición 9, (ii), (iv) y (v) mecanizados, (iii) por inspección, (i) y (vi) no; ver la fila de §6.4—; el cableado
amortiguado (K.3) completo para el umbral estricto (Lema de Banach, §6.4), parcial para
el umbral no estricto —la desigualdad de norma de operador
que da $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ está mecanizada, la derivación de esa cota desde
la *softmax* diferenciada no—. Ninguna resuelve la estabilidad rápida para la recursión aditiva real con
*softmax*
—eso sigue abierto, Apéndice K.13—; cada una es una instancia distinta donde sí se cumple.

<!-- id: b08088d1-4d2d-4a3b-ab91-8ff7811608bb -->
### K.9 El caso lineal-cuadrático, resuelto por completo

El ejemplo mínimo no trivial: estados escalares, reglas escalares, y todo en forma
cerrada. La capa rápida es el juego afín de la Proposición 3 con pendientes fijas
$(\alpha_{\text{fast}}, \beta_{\text{fast}})$ —la física rápida— y las reglas como términos independientes: lo que cada
jugador inyecta por paso. Las energías libres son sorpresas gaussianas —el análogo LQ de
$-\ln Z$, no la instancia softmax, que no es cerrada—: la persona espera **encontrarse**
con el entorno (persecución) y el entorno espera **evitarla** en el punto opuesto
(anti-coordinación).

<!-- id: fd9648e7-6f62-40a1-921b-3c7b501027ff -->
> **Proposición 9 (persecución–evasión de reglas, forma cerrada).** Estados
> $x = (x_P, x_E) \in \mathbb{R}^2$, reglas $\theta = (\theta_P, \theta_E) \in \mathbb{R}^2$. Capa rápida, con $\alpha_{\text{fast}}, \beta_{\text{fast}}$ (pendientes fijas del acoplamiento rápido) y $|\alpha_{\text{fast}} \beta_{\text{fast}}| < 1$:
> $$x_P^{t+1} = \alpha_{\text{fast}}\,x_E^{t} + \theta_P, \qquad x_E^{t+1} = \beta_{\text{fast}}\,x_P^{t} + \theta_E.$$
> (Notación: $\alpha_{\text{fast}}, \beta_{\text{fast}}$ son las **pendientes de la capa rápida**; $\Delta_{\text{fast}} := 1-\alpha_{\text{fast}}\beta_{\text{fast}}$ es el **discriminante de la capa rápida**; $\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$ es la **frecuencia angular del ciclo**; $x_i^{+}$ es el **próximo estado propio bajo la regla propia**, la actualización de la línea anterior evaluada en $i$.) Los objetivos propios son:
> $$\mathcal{F}_P(x;\theta_P) = \tfrac12\big(x_P^{+} - x_E\big)^2, \qquad
> \mathcal{F}_E(x;\theta_E) = \tfrac12\big(x_E^{+} + x_P\big)^2.$$
> Sea $\Delta_{\text{fast}} := 1-\alpha_{\text{fast}}\beta_{\text{fast}} \in (0,2)$ (medida de estabilidad de la capa rápida). Entonces:
> **(i)** la estabilidad rápida vale **globalmente**: para el mapa es la Proposición 3(ii)
> ($\rho = \sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|} < 1$, mapa afín), y para la EDO rápida
> $\mathrm{spec}(M - I) = \{\pm\sqrt{\alpha_{\text{fast}}\beta_{\text{fast}}} - 1\}$ tiene partes reales negativas —la raíz es
> real si $\alpha_{\text{fast}}\beta_{\text{fast}} \ge 0$ y imaginaria pura si $\alpha_{\text{fast}}\beta_{\text{fast}} < 0$ (se separan ambos casos en la
> demostración)—. El equilibrio es
> $$x_P^*(\theta) = \frac{\theta_P + \alpha_{\text{fast}}\theta_E}{\Delta_{\text{fast}}}, \qquad
> x_E^*(\theta) = \frac{\beta_{\text{fast}}\theta_P + \theta_E}{\Delta_{\text{fast}}}.$$
> **(ii)** El campo lento es **exactamente lineal**: usando $x_P^* = \alpha_{\text{fast}}x_E^* + \theta_P$
> y $x_E^* = \beta_{\text{fast}}x_P^* + \theta_E$,
> $$\bar g_P(\theta) = x_P^* - x_E^*, \qquad \bar g_E(\theta) = x_E^* + x_P^*, \qquad
> \text{es decir } \bar g(\theta) = J\,\theta, \quad
> J = \frac{1}{\Delta_{\text{fast}}}\begin{pmatrix} 1-\beta_{\text{fast}} & \alpha_{\text{fast}}-1 \\ 1+\beta_{\text{fast}} & 1+\alpha_{\text{fast}} \end{pmatrix},$$
> con $\mathrm{tr}\,J = \dfrac{2 + \alpha_{\text{fast}} - \beta_{\text{fast}}}{\Delta_{\text{fast}}}$ y $\det J = \dfrac{2}{\Delta_{\text{fast}}} > 0$. El único
> estacionario es $\theta^* = 0$, donde $x^*(\theta^*) = 0$ y $\mathcal{F}_P = \mathcal{F}_E = 0$: el único punto que anula las dos sorpresas a la vez.
> **(iii)** Los Hessianos congelados valen $\partial^2_{\theta_P}\mathcal{F}_P \equiv \partial^2_{\theta_E}\mathcal{F}_E \equiv 1 > 0$: $\theta^*$ es un **Nash miope
> estricto** para todo $(\alpha_{\text{fast}}, \beta_{\text{fast}})$ admisible (Proposición 6(ii)).
> **(iv)** Como $\det J > 0$, el signo de $\mathrm{Re}\,\mathrm{spec}(J)$ es el signo de
> $\mathrm{tr}\,J$, y la EDO lenta $\dot\theta = -J\theta$ —lineal, de modo que el
> veredicto es **global**, no sólo local— tiene exactamente tres regímenes:
> - **convergente** ($\beta_{\text{fast}} - \alpha_{\text{fast}} < 2$): $J$ positivo-estable; toda trayectoria converge
>   exponencialmente a $\theta^*$ —en espiral si $(2+\alpha_{\text{fast}}-\beta_{\text{fast}})^2 < 8\Delta_{\text{fast}}$, en nodo si no—;
> - **ciclo exacto** ($\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$): $\mathrm{spec}(J) = \{\pm i\omega\}$ con
>   $\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$ (frecuencia angular del ciclo); toda trayectoria no trivial es una **órbita cerrada** (elipse)
>   de período $2\pi/\omega$: las reglas giran para siempre alrededor del equilibrio sin
>   alcanzarlo —régimen de **medida cero**, la frontera exacta entre convergente y
>   escape dentro de esta familia LQ, destruido por cualquier perturbación fuera de ella
>   con $\mathrm{tr}\,S_J\neq0$ —traza, no mera no-nulidad: el ciclo vive donde
>   $\mathrm{tr}\,S_J=0$—: no es un régimen genérico de *softmax*;
> - **escape** ($\beta_{\text{fast}} - \alpha_{\text{fast}} > 2$): ambos autovalores de $J$ con parte real negativa; toda
>   trayectoria no trivial diverge —en espiral creciente mientras $(2+\alpha_{\text{fast}}-\beta_{\text{fast}})^2 < 8\Delta_{\text{fast}}$,
>   monótonamente si no—.
> **(v)** Descomposición:
> $$S_J = \frac{1}{\Delta_{\text{fast}}}\begin{pmatrix} 1-\beta_{\text{fast}} & \tfrac{\alpha_{\text{fast}}+\beta_{\text{fast}}}{2} \\ \tfrac{\alpha_{\text{fast}}+\beta_{\text{fast}}}{2} &
> 1+\alpha_{\text{fast}} \end{pmatrix}, \qquad
> A = \frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\begin{pmatrix} 0 & -1 \\ 1 & 0 \end{pmatrix}:$$
> la parte adversarial crece con $\beta_{\text{fast}} - \alpha_{\text{fast}}$; el cruce $\mathrm{tr}(S_J) = 0$ ocurre en
> $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$, donde $A \neq 0$ ($\|A\|_2 = 2/\Delta_{\text{fast}}$). El ciclo exacto y el escape en
> espiral son **Reina Roja rotacional** (Definición 9); el escape con autovalores reales es
> escalada monótona sin rotación.
> **(vi)** (Nash del juego reducido.) Sea $\bar{\mathcal{F}}_X(\theta) := \mathcal{F}_X(x^*(\theta);\theta_X)$ el objetivo reducido de la Proposición 6(iii). Vale la
> identidad $\bar{\mathcal{F}}_P(\theta) \equiv \tfrac12\,\bar g_P(\theta)^2$ y
> $\bar{\mathcal{F}}_E(\theta) \equiv \tfrac12\,\bar g_E(\theta)^2$ —consecuencia directa de
> $x_P^+ = x_P^*(\theta)$ y $x_E^+ = x_E^*(\theta)$ en el equilibrio (i)—, de donde
> $\theta^*=0$ es el **mínimo global** de ambos objetivos reducidos, y
> $$\partial^2_{\theta_P}\bar{\mathcal{F}}_P \equiv J_{PP}^2 = \Big(\frac{1-\beta_{\text{fast}}}{\Delta_{\text{fast}}}\Big)^2,
> \qquad
> \partial^2_{\theta_E}\bar{\mathcal{F}}_E \equiv J_{EE}^2 = \Big(\frac{1+\alpha_{\text{fast}}}{\Delta_{\text{fast}}}\Big)^2.$$
> Por lo tanto $\theta^*=0$ es un **Nash diferencial estricto del juego reducido** —en el
> sentido exacto de la Definición 4 de Mazumdar, Ratliff y Sastry (2020), que hereda el
> concepto de Ratliff, Burden y Sastry (2016)— para todo $(\alpha_{\text{fast}},\beta_{\text{fast}})$
> admisible salvo $\beta_{\text{fast}}=1$ o $\alpha_{\text{fast}}=-1$ (medida nula en el plano de parámetros, y que nunca
> coincide con el umbral $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$: $\beta_{\text{fast}}=1 \wedge \alpha_{\text{fast}}=-1$ forzaría $\alpha_{\text{fast}}\beta_{\text{fast}}=-1$, fuera de
> $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$).
> *(Demostración: Apéndice K.19 — cálculo cerrado parte por parte, (i)–(vi).)*

**Qué dice el ejemplo, de fondo.** El dial es $\beta_{\text{fast}} - \alpha_{\text{fast}}$: el **exceso de reactividad
rápida del entorno** sobre la de la persona. Cada jugador por separado es sano —objetivo
estrictamente convexo en su regla, Nash miope estricto, único, con ambas sorpresas nulas—
y sin embargo el juego acoplado de gradientes deja de converger en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$: la
desestabilización viene **enteramente** de la retroalimentación por el equilibrio rápido
(los términos $(\alpha_{\text{fast}} - 1)$ y $(1 + \beta_{\text{fast}})$ de $J$ son la sensibilidad
$\nabla^2_{\theta x}\mathcal{F}\cdot\partial x^*$ del Lema 2; los unos de la diagonal son
los Hessianos congelados).

Es la patología de Mazumdar, Ratliff y Sastry (2020) —un Nash evitado por el juego de
gradientes— en forma cerrada, y aquí en su sentido genuino, no sólo por analogía: el
"Nash" de Mazumdar–Ratliff–Sastry es el diferencial del juego **reducido**
$\bar{\mathcal{F}}_X(\theta) = \mathcal{F}_X(x^*(\theta);\theta_X)$, con la
retroalimentación por $x^*$ ya incluida en la derivada, a diferencia del "Nash miope" de la
Definición 8, que la congela (Proposición 6(iii) da la diferencia exacta entre ambos
gradientes) — y la Proposición 9(vi), arriba, ya prueba que $\theta^*=0$ es precisamente ese
Nash reducido.

Y una independencia que importa: la capa rápida es estable para
**todo** el rango ($|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$, Zenón de formas), mientras la capa lenta cicla o escapa
(Reina Roja rotacional): la libertad al nivel de las formas y la convergencia al nivel de
las reglas son ejes genuinamente distintos.

<!-- id: 2b5855b6-ad0b-4353-8827-975f214947e8 -->
> **Corolario 2 (las escalas se acoplan, versión LQ exacta).** Con
> $\rho:=\rho(M)=\sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|}$ (Proposición 3(i)) y $\Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}} =1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2$, la frecuencia del ciclo exacto (Proposición 9(iv),
> $\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$) satisface
> $$\omega^2\big(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\,\rho^2\big)=2 \quad\text{exactamente}.$$
> Para $\alpha_{\text{fast}}\beta_{\text{fast}}>0$ (rama admisible del ciclo, p. ej. $\alpha_{\text{fast}}\in(0,\sqrt2-1)$, $\beta_{\text{fast}}=\alpha_{\text{fast}}+2$),
> $\omega=\sqrt2\,(1-\rho^2)^{-1/2}\to\infty$ cuando $\rho\to1^-$: **las reglas giran cada
> vez más rápido exactamente cuando la capa rápida pierde su margen de continuación** —la
> instancia exacta de la cota de la Proposición 11(ii), que diverge como
> $(1-\rho)^{-1}$ mientras que aquí la tasa exacta es
> $(1-\rho^2)^{-1/2}\sim(1-\rho)^{-1/2}$: la cota general captura la divergencia pero no
> es ajustada, no leerla como óptima; el cálculo LQ de abajo es lo que efectivamente
> muestra la divergencia real—; para $\alpha_{\text{fast}}\beta_{\text{fast}}<0$ el signo
> se invierte y un acoplamiento rápido oscilatorio **enlentece** el ciclo lento
> ($\omega=\sqrt2(1+\rho^2)^{-1/2}<\sqrt2$).
> *(Demostración: Apéndice K.20.)*

<!-- id: 1fdfbb65-9ca2-4814-9721-6ab2771000c3 -->
> **Corolario 2bis (el juego reducido puede ser una silla donde el miope es estable).**
> El Jacobiano lento $J$ de Proposición 9(ii) es el del juego **miope** —cada jugador
> congela al otro al calcular su propio gradiente—; el Jacobiano **no miope** completo
> $J^{\text{full}}$, que sí deriva a través del reajuste del equilibrio rápido del otro
> jugador, satisface $J^{\text{full}}=D\cdot J$ con $D:=\mathrm{diag}(J_{PP},J_{EE})$ —los
> mismos $J_{PP},J_{EE}$ de Proposición 9(vi), consecuencia directa de la identidad
> $\bar{\mathcal F}_X\equiv\tfrac12\bar g_X^2$ ahí—. Como $\det J=2/\Delta_{\text{fast}}>0$
> siempre, $\det J^{\text{full}}=J_{PP}J_{EE}\cdot\det J$ tiene el signo de $J_{PP}J_{EE}$
> —no siempre positivo—. Dentro del dominio admisible $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$:
> $$\det J^{\text{full}}<0 \iff \alpha_{\text{fast}}<-1 \lor \beta_{\text{fast}}>1$$
> — una **región abierta**, no un punto aislado: el juego reducido (no miope) puede ser
> una silla exactamente donde el juego miope (Proposición 9(iv)) es convergente y estable
> sin ambigüedad ($\mathrm{tr}\,J>0$). Contrapositivo, leído como regla de cada jugador:
> si $P$ mantiene $\alpha_{\text{fast}}\ge-1$ y $E$ mantiene $\beta_{\text{fast}}\le1$,
> ninguno de los dos dispara la silla por sí solo, sin coordinación ni conocer el
> parámetro del otro.
> *(Alcance: caso LQ, $n=1$; dimensión general no intentada. Verificación mecánica:
> §6.4.)*

**Extensión: (i), (ii) y (v) de Proposición 9 generalizan a reglas vectoriales, sin
conmutatividad.** Con $x_P,x_E,\theta_P,\theta_E\in\mathbb R^n$ y $A_{\text{fast}},C_{\text{fast}}\in\mathbb
R^{n\times n}$ en el papel de $\alpha_{\text{fast}},\beta_{\text{fast}}$: la relación
$\lambda^2=\alpha_{\text{fast}}\beta_{\text{fast}}$ de (i) generaliza a
$\mathrm{spec}(M)^2=\mathrm{spec}(A_{\text{fast}}C_{\text{fast}})$ **sin pedir que $A_{\text{fast}},C_{\text{fast}}$ conmuten** —de $A_{\text{fast}}q=\mu p$,
$C_{\text{fast}}p=\mu q$ sigue $A_{\text{fast}}C_{\text{fast}}p=\mu^2p$ directamente—, así que $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$
generaliza exactamente a $\rho(A_{\text{fast}}C_{\text{fast}})<1$. Con $P_{\text{fast}}:=(I-A_{\text{fast}}C_{\text{fast}})^{-1}$ y $Q_{\text{fast}}:=(I-C_{\text{fast}}A_{\text{fast}})^{-1}$, el punto
fijo y el Jacobiano lento de (ii) generalizan a
$$x_P^*=P_{\text{fast}}\theta_P+P_{\text{fast}}A_{\text{fast}}\theta_E,\quad x_E^*=Q_{\text{fast}}C_{\text{fast}}\theta_P+Q_{\text{fast}}\theta_E,\qquad
J=\begin{pmatrix}P_{\text{fast}}-Q_{\text{fast}}C_{\text{fast}}&P_{\text{fast}}A_{\text{fast}}-Q_{\text{fast}}\\P_{\text{fast}}+Q_{\text{fast}}C_{\text{fast}}&P_{\text{fast}}A_{\text{fast}}+Q_{\text{fast}}\end{pmatrix},$$
que reduce exactamente a la fórmula de (ii) cuando $n=1$ ($P_{\text{fast}}=Q_{\text{fast}}=1/\Delta_{\text{fast}}$, los
escalares siempre conmutan). $S_J$ y la parte antisimétrica $A$ de (v) generalizan sin cambios, definidos para
cualquier matriz cuadrada. **Lo que no generaliza**: la clasificación de tres regímenes
de (iv), que lee el signo de $\mathrm{tr}\,J$ —válido en $2\times2$ con $\det J>0$, pero
no a partir de $n\ge2$ (contraejemplo explícito: $\mathrm{tr}\,J>0$ con un par de
autovalores de parte real negativa) — mismo hueco de dimensión general que Teorema 1 ya
declara (§6.4), no uno nuevo. *(Verificación: cálculo directo para la relación espectral;
verificación numérica extensa —miles de casos aleatorios, incluido un contraejemplo
dirigido para (iv)— para el punto fijo, el Jacobiano y el límite de (iv).)*

<!-- id: 130dc95a-5eaa-446b-bd87-9f18659b9f65 -->
### K.10 Tres regímenes cierran la estabilidad rápida de un jugador: uno de naturaleza distinta, dos condicionales

Tres instancias del marco cierran el Teorema 1 **para el subsistema de un jugador**
(K.4, aviso del mapa acoplado — ninguna trata el mapa acoplado $F$ de Definición 7), por tres ejes
independientes de la
instancia *softmax* real. Forma general —*un subsistema rápido de un jugador, con el entorno congelado, cierra la estabilidad rápida*— e instancias:

| Eje relajado | Hipótesis | Alcance |
|---|---|---|
| **Núcleo** → atención bilineal (caso LQ, Prop. 9) | ninguna | **modelo distinto** (dos jugadores sin EMA), teorema incondicional |
| **Cableado** → promedio amortiguado KM/PageRank (K.3) | $T>\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ estricto (suficiente, no ajustado) | *softmax* real, un jugador |
| **Rama** → saciada $V_i=cW_q^\top C_i$, $c<0$ (Obs. 11) | paso $0<\eta<\eta^*$ + dos hipótesis geométricas | Definición 1 exacta, un jugador |

Relajar el **núcleo** de atención a bilineal pura, sin mapa de
rasgos —no la versión kernelizada de Katharopoulos et al. (2020): ver Apéndice K.2—,
compra teoremas **incondicionales**, pero para
un *modelo distinto* (el caso LQ, Proposición 9 —la excepción que sí tiene dos jugadores
co-evolucionando, aunque sin los términos EMA—), no un subconjunto de la instancia
softmax: energía libre cuadrática, Hessiano constante en vez de dependiente del estado, y
las tres primeras hipótesis del puente de un jugador resueltas sin hipótesis pendientes y la acotación casi segura salvo en el régimen de escape (Apéndice K.2). Relajar en cambio el
**cableado** de la capa rápida a un promedio amortiguado tipo Krasnoselskii-Mann/PageRank,
con el núcleo *softmax* real intacto, compra un teorema **condicional** sobre
$T>\|W_q\|\|W_k\|\|W_v\|R_E^2$ estricto (umbral suficiente, probado **no ajustado**: Apéndice
K.3). Y, sin relajar ni el núcleo ni el cableado —para la Definición 1
exactamente como está escrita, es decir, todavía el subsistema de un jugador—, la rama
saciada del campo ($V_i=cW_q^\top C_i$, $c<0$, Observación 10) compra un teorema
**condicional** sobre el paso $0<\eta<\eta^*$ y sobre dos hipótesis geométricas
(coercividad: $0\in\mathrm{int}\,\mathrm{conv}\{C_i\}$; generación afín: $\{C_i\}$
genera $\mathbb R^d$ con $W_q$ invertible, $R\ge d+1$: Observación 11, Apéndice K.13),
porque ahí la recursión **es**, literalmente, descenso de gradiente convexo. Conviene
nombrar qué dice esa atadura estructuralmente, porque no es una condición sobre la virtud ni
sobre la condición por separado: dice que la familia que se **agrega** es $cW_q^\top$ por la
familia contra la que se **compara**. Es decir, el régimen mejor comportado de todo el marco
es exactamente aquel en que la distinción entre virtud y condición **colapsa** —las dos
lecturas del entorno dejan de ser independientes— y por eso su buen comportamiento no puede
citarse como evidencia a favor de ninguna asignación particular de esos dos roles. Ninguna de
las tres
resuelve la estabilidad rápida para el mapa acoplado real de Definición 7, ni siquiera para el campo **libre** con *softmax* real —eso sigue abierto,
Apéndice K.13—; cada una es una instancia distinta donde sí se cumple. Dos resultados
recientes de aproximación estocástica a dos escalas (Kwon, Dotson, Chen y Xie, 2024; Shen
y Chen, 2022) relajan, cada uno por su lado, exactamente el supuesto de pasos
decrecientes que el puente exige aquí —no verificado todavía si sus hipótesis (ruido
markoviano y convergencia a una distribución estacionaria, no necesariamente al punto
exacto que el iterado lento necesita rastrear) encajan con la Definición 7 real; mismo
tipo de escrutinio que ya recibió Borkar (2025) para este mismo propósito, y que ahí no
alcanzó. El puente pasos-constantes→EDO para la Definición 7 real, determinista, no
espera a que esa importación funcione: el Apéndice K.14 lo cierra por una vía autónoma,
sin pasos decrecientes ni ruido de ningún tipo.

> *(Verificación mecánica: §6.4.)*

<!-- id: 206afe49-5094-44db-ae7e-a29cb463f915 -->
### K.11 La Reina Roja tampoco se siente: se mide por protocolo

<!-- id: 813c0cf1-fba7-4044-809b-65eec9502e7d -->
> **Observación 6 (no-identificabilidad de $A$ a reglas quietas).** Fijado $\theta_0$,
> bajo la estabilidad rápida con $F$ contracción uniforme en $x$ (forma suficiente y verificable de la estabilidad rápida;
> cierta en el caso LQ), y con $G\neq0$ ($G$: la matriz apilada de bloques
> $\nabla^2_{\theta_X x}\mathcal{F}_X$, Proposición 11, Apéndice L; Proposición 11(i) ahí da la parte
> antisimétrica $A=\tfrac12(\Sigma-\Sigma^\top)$ viene enteramente de $\Sigma$, el
> Hessiano $H$ no le aporta nada; si $G=0$ entonces $A\equiv0$ para todo $K$ y no hay nada
> que identificar: la Reina Roja es imposible por esa misma proposición, no meramente
> invisible), para cualquier $K\in\mathbb{R}^{n\times m}$ defínase
> $\tilde F(x;\theta):=F(x;\theta)+K(\theta-\theta_0)$. Entonces $\tilde F(x;\theta_0) =F(x;\theta_0)$ —capa rápida, punto fijo y toda observación en $\theta=\theta_0$,
> idénticos— pero $D_\theta\tilde x^*(\theta_0)=(I-D_xF)^{-1}(D_\theta F+K)$ recorre
> **todo** $\mathbb{R}^{n\times m}$ cuando $K$ lo hace. Por la Proposición 11(i): **$A$ —y
> por tanto $B_A$ y el régimen Reina Roja— es no identificable a partir de observación con
> las reglas quietas**. Un juego de reglas observado en reposo no distingue un Nash
> cooperativo de una espiral Reina Roja aún no alcanzada. Es el principio de medición por
> perturbación (§3.2) un piso más arriba —allí $\tilde u(v):=u(v_0)+g(v-v_0)$ deja $u(v_0)$
> intacto y hace $\gamma=u'(v_0)$ arbitrario; aquí el mismo argumento, con
> $(v,u,\gamma)$ reemplazados por $(\theta,x^*,D_\theta x^*)$ —instancia
> $(p,q,f,x_0)=(m,m,x^*(\cdot),\theta_0)$ del principio general, Apéndice B.
> *(Demostración: Apéndice K.21.)*

<!-- id: ab937ad4-2858-4607-bfee-fe57377d74ea -->
> **Proposición 10 (test de dos niveles para la sensibilidad de reglas).** Bajo la estabilidad rápida y
> Lema 2: sondear $\theta'=\theta_0+\Delta e_l$ eje por eje, dejar reequilibrar la capa
> rápida (la estabilidad rápida lo garantiza), medir $x^*(\theta')-x^*(\theta_0)$. Por el TVM
> coordenada a coordenada ($x^*\in C^1$, Lema 2(i)), el cociente incremental de la
> componente $i$ converge, con $\Delta\to0$, a $\partial x^*_i/\partial\theta_l$; ensamblando
> las $m$ columnas se obtiene $\widehat{D_\theta x^*}$. Con $\widehat\Sigma:= G\cdot\widehat{D_\theta x^*}$ (cada jugador computa su propio bloque de $G= \nabla^2_{\theta x}\mathcal{F}_X$ desde su propio objetivo) y $\widehat A:= \tfrac12(\widehat\Sigma-\widehat\Sigma^\top)$, $\widehat A$ estima $A$ exactamente en la
> medida en que $\widehat\Sigma$ estima $\Sigma$ (el efecto indirecto que cada jugador siente a través del reajuste del equilibrio rápido, no de su propio Hessiano) —$H$ no interviene, Proposición 11(i)—; de
> ahí $\widehat B_A:=\iota^{-1}(\widehat A)$ —el bivector correspondiente a $\widehat A$ bajo
> el isomorfismo bivectores↔antisimétricas de Apéndice L (Corolario 3)—. $H$, a diferencia
> de $\Sigma$, no exige sondeo: cada jugador ya diferencia dos veces su propio objetivo
> conocido, luego $\widehat H:=\mathrm{blockdiag}(\nabla^2_{\theta_X\theta_X}\mathcal{F}_X)$
> es exacto (no estimado), y $\widehat S_J:=\widehat H+\tfrac12(\widehat\Sigma+\widehat\Sigma^\top)$;
> a $m=2$ la terna $(\mathrm{tr}\,\widehat S_J,\det\widehat S_J,\|\widehat B_A\|)$ alimenta
> el árbol de decisión del Corolario 4 (Apéndice L), que clasifica el estacionario —silla,
> atractor-fijo, Reina Roja, filo, o degenerado— a partir de esos tres números. **El
> destino del juego de reglas es un protocolo de medición ejecutable**, no una
> introspección.
> *(Demostración: Apéndice K.22.)*
>
> Costos honestos, y uno que decide dónde el protocolo tiene sentido: **sobre el mapa
> acoplado $F$ no lo tiene**, porque ahí $J\equiv0$ (K.1) y el árbol devuelve siempre
> «degenerado» —la Definición 9 pide $0\notin\mathrm{spec}\,J$ y no puede satisfacerse—;
> el protocolo es no vacuo exactamente sobre los objetos reducidos que K.1 exime. Los
> demás, ya declarados en otra parte del marco y que aquí no cambian: el sondeo
> exige esperar la escala rápida (control dual, §3.2); los bloques cruzados $J_{XY}$
> exigen sondeo de ambos jugadores (excitación persistente en $\Theta$); con ruido de
> martingala, la falta de sesgo es exacta sólo en el caso lineal, igual que la salvedad de
> la Proposición 2. Dos más, propios de esta proposición y del estado del ledger (§6.4): el
> estimador $\widehat B_A$ **no está construido** —lo que existe es el protocolo, sin
> ejecutar (Proposición 10, ∅)—; y el sondeo presupone la rama de equilibrio único de la estabilidad rápida:
> allí donde la estabilidad rápida global es falsa (instancias multiestables con repertorios distintos, §4.5)
> no hay un $x^*(\theta)$ único que observar (Observación 6), de modo que el protocolo debe
> **nombrar la rama** que sondea —elección que aquí no se especifica todavía—.

<!-- id: c0a27da0-fb2e-43d7-a842-7c6a9484b984 -->
### K.12 Qué prueba este apéndice, y qué no

- **Demostrado, autocontenido**: Lema 2, Proposición 6, Teorema 1(i)(iii), Proposición 7,
  Proposición 9, Corolario 2, Observación 6, Proposición 10. **Demostrado con un paso
  importado**: Teorema 1(ii) (inestabilidad por linealización: Khalil, 2002).
- **Importado, no probado aquí**: Hecho 5 (Borkar, 1997, 2008). Todo lo demostrado es
  condicional a su aplicabilidad. **Excepción autocontenida**: el puente
  pasos-constantes→EDO que la Definición 7 real necesita —Hecho 5 exige pasos
  decrecientes— sí se demuestra aquí, sin importar nada de Hecho 5 más allá de su
  conclusión final (Apéndice K.14).
- **El mismo umbral de dimensión reaparece dos veces**: "$m=2$ dócil, $m\ge3$ salvaje"
  (Theocharis, 1960, §6.2) separa el régimen tanto de la dinámica lenta de reglas (abajo)
  como, por un mecanismo enteramente distinto, de la multiplicidad de puntos fijos de la atención
  (Apéndice K.13). **Corolario directo, no perseguido más allá de nombrarlo:** si a $m=2$ el
  caos acotado es imposible (Poincaré–Bendixson, Proposición 13) —nunca complejidad
  marginal tipo Clase 4, nunca el borde del caos— entonces el juego infinito en su forma
  **más rica** sólo puede alojarse con $m\ge3$ reglas: una condición **necesaria**, no
  suficiente ($m\ge3$ no garantiza caos acotado, sólo deja de excluirlo). No se afirma
  una identificación formal con el umbral de dimensión del Apéndice E (F5–F8 clasifica
  por tipo de sistema, no por $m_P,m_E$; son ejes distintos aunque el patrón cualitativo
  "dócil a poco, salvaje a mucho" resuene) ni con la regla 110 —necesita un vecindario
  suficientemente rico para ser universal—: son tres instancias del mismo patrón
  cualitativo, no la misma cantidad.

**Dos resultados negativos que este apéndice sí prueba, y que cambian lo que significa
todo lo anterior.** Primero: sobre el mapa acoplado $F$ de la Definición 7 el campo lento
miope se anula en todo punto fijo, luego $J=0$ — el cruce de Hopf de K.1 y la Definición 9
no tienen instancia ahí, y cuanto cierra este apéndice vive sobre objetos **reducidos**
(K.1). Segundo: dos de las cuatro hipótesis del puente no están abiertas sino **refutadas**
en su mitad lenta —la acotación casi segura y la Lipschitz global— sin *weight decay*
(K.4). Leer este apéndice como «condicional a que el Hecho 5 aplique» subestima las dos
cosas: no es que falte verificar, es que en esos dos casos está verificado que **no**.

El estado exacto de las cuatro hipótesis del puente para la instancia *softmax*, y la lista completa de lo que
queda abierto —la estabilidad rápida para el campo libre, la dinámica lenta global—, está en Apéndice K.13
y en §5, ítem 1; no se repite aquí (el alcance condicional del Teorema 1 ya está declarado
arriba, en la apertura de este apéndice; el puente pasos-constantes→EDO está cerrado en
Apéndice K.14).

<!-- id: d3f44503-e8a3-4e51-82aa-44daca37d41d -->
### K.13 Verificación de las cuatro hipótesis del puente para la atención *softmax*

Para la instancia de atención *softmax* que motiva el marco, el estado de verificación de las cuatro hipótesis del puente es el siguiente:

| Hipótesis | Estado | Comentario |
|---|---|---|
| **Estabilidad global de la capa rápida** ($x^*(\theta)$ único, globalmente asintóticamente estable, $\rho(D_xF)<1$) | **Falsa en los subsistemas analizados, por dos mecanismos; local, teorema; sobre el mapa acoplado completo $F$ sigue abierta.** Refutada para $R=2$ por un testigo explícito de inestabilidad local (Observación 7, abajo), y en la rama saciada de dos jugadores por **multiestabilidad**: siete de veinticuatro instancias genéricas tienen dos equilibrios estables, y con repertorio compartido la simetría de intercambio fuerza pares espejo en cuanto el equilibrio simétrico pierde estabilidad transversal —exactamente cuando la temperatura supera el menor valor singular del repertorio, $T>\sigma_{\min}(C)$ (§6.4)—. La versión **local** —existencia, unicidad y estabilidad en una bola alrededor de un equilibrio calculado, bajo monotonía y cocoercividad del pseudo-gradiente— sí es teorema (K.4, cuarto aviso; §6.4, Teorema 1). Ninguna clausura de este apéndice analiza el mapa acoplado completo con las copias EMA vivas (K.4, cuarto aviso): ahí la estabilidad rápida global sigue abierta, no refutada | La Proposición 4 da el criterio local ($\rho(D_xF)<1$); las Observaciones 7–9 lo evalúan y en el punto canónico $V=C$ dan repulsor. Ni la **unicidad global** ni la **estabilidad asintótica global** de $x^*(\theta)$ están probadas para el mapa de atención completo, y la multiestabilidad medida las excluye en un abierto de parámetros. |
| **Lipschitz global de $h,g$** | **Mitad rápida condicional; mitad lenta FALSA** | $F \in C^\infty$ ⇒ localmente Lipschitz en compactos. **Lipschitz global en $\mathbb{R}^n$ no probado** para el campo rápido: la derivada crece linealmente con $\Vert x\Vert$ por la estructura residual $x_{t+1}=x_t+\eta b_t$. Lo que sí hay es **condicional**: bajo la condición *small-gain* las sensibilidades acotadas **son** las constantes de Lipschitz que esta hipótesis pide —pero la instancia saciada viola esa condición (4/24, §6.4), así que no se hereda sin más. La **mitad lenta es falsa**, no abierta: las valencias son bilineales en $\theta$, luego la energía es un *log-sum-exp* benigno de $W_q^\top W_k$ compuesto con un mapa **cuadrático**, y el Jacobiano del campo lento crece cuadráticamente. En $R=2$ el campo es $k\tanh(qk)$ y sobre el rayo $(u/n,n)$ el cociente de Lipschitz crece como $n^2$. El *weight decay* **no** lo repara. Sobrevive la versión por cajas, con constante explícita: la brecha es global-contra-local (mecanizado, §6.4). |
| **Pasos decrecientes**, $b_k/a_k\to0$ | **No se cumple** | El sistema usa pasos **constantes** $(\eta,\eta_s)$. Ver Apéndice K.10. El *tracking* discreto→EDO no depende de los pasos decrecientes: el Apéndice K.14 lo prueba directo para pasos constantes. |
| **Acotación casi segura** de iterados | **Rápida: ⊢ (acotada en la bola / bajo *small-gain*). Lenta: sin piso** | La conducta $b$ es acotada (promedio convexo de $V$) y en la bola de la estabilidad rápida local la órbita rápida queda acotada. La mitad **lenta** no tiene argumento de coercividad: la energía libre no está acotada por abajo a lo largo del rayo de escala (K.4, ⊢); la divergencia de $\Vert \theta_k\Vert$ se observa con paso constante y no está probada; el *weight decay* restaura el piso (⊢). |

**Un solo criterio, cinco instancias.** Las observaciones que siguen no son resultados
independientes: todas leen el signo del **mismo** objeto. Por la identidad de
fluctuación-disipación (Apéndice C), en un punto fijo $p^*$ el Jacobiano de la conducta es
$D_pb(p^*)=(1/T)\,\mathrm{Cov}_{w(p^*)}(V,C)\,W_q$, así que la recursión
$p_{t+1}=p_t+\eta\,b(p_t)$ es localmente estable exactamente cuando el espectro de
$I+(\eta/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q$ cae en el disco unidad —suficiente: parte
simétrica de $\mathrm{Cov}_{w(p^*)}(V,C)W_q$ definida negativa, con $\eta$ por debajo del
umbral correspondiente—. Cada observación de abajo instancia ese criterio en una familia
distinta de virtudes $V$:

| Instancia | Familia $V$ | Veredicto |
|---|---|---|
| Observación 7 | $R=2$, $C_\pm=\pm1$, $V_\pm$ libres | signo de $V_+-V_-$; criterio exacto, existencia incluida |
| Observación 9 | $R$ general | $\mathrm{Cov}_w(V,C)<0$, con umbral en $\eta$ |
| Observación 8 | perturbación de la anterior | el signo persiste en una bola abierta (Weyl) |
| "Multiplicidad a $R\ge3$" | $V=C$ | $\mathrm{Cov}_w(C,C)\succeq0$: nunca atractor |
| Observación 11/11bis | $V_i=cW_q^\top C_i$, $c<0$ | definida negativa por construcción; **y** convexidad, que además da la conclusión **global** |

La última fila es la única cuya conclusión excede el criterio local: ahí la rama saciada
es un descenso de gradiente convexo, y la convergencia global viene de convexidad
(Baillon–Haddad/Opial), no del signo de la covarianza. Leído así, el problema abierto de
la estabilidad rápida para el campo libre tiene una forma compacta: **¿para qué familias de $V$ es la parte
simétrica de $\mathrm{Cov}_w(V,C)W_q$ definida negativa en un punto fijo — y cuándo eso se
puede promover de local a global?**

<!-- id: d69b169c-9f5c-4d56-9a0a-14b19b4c7e3a -->
> **Observación 16 (la covarianza, en forma cerrada, sobre las claves de cubo).** En la
> familia de claves de la Proposición 1/F.6 —vecindario de $n$ bits, $C_j$ los vértices
> normalizados de $\{-1,+1\}^n$, consulta $N=C_{i^\star}$— con virtudes dadas por una
> regla arbitraria $V=\varphi$ **sin atadura a $C$**, la covarianza que decide el criterio
> de arriba tiene forma cerrada:
> $$\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\sqrt n}\,\bigl(T_\rho D_lV\bigr)(i^\star),
> \qquad \rho=\tanh\!\Big(\frac{1}{nT}\Big),$$
> con $D_lf:=\sum_{U\ni l}\hat f(U)\chi_{U\setminus\{l\}}$ la derivada discreta en la
> coordenada $l$ y $T_\rho$ el operador de ruido de la Proposición 21(i): **la covarianza
> es el gradiente discreto de la regla, suavizado por el mismo canal**. Equivalentemente,
> y en el vocabulario del propio marco: como $T_\rho$ y $D_l$ son ambos diagonales en la
> base de Fourier-Walsh, $T_\rho D_l=\rho^{-1}D_lT_\rho$, y por lo tanto
> $$\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\rho\sqrt n}\,\bigl(D_l\,b\bigr)(i^\star),$$
> con $b=T_\rho\varphi$ **la conducta blanda misma** (Definición 1). Es decir: sobre esta
> familia de claves el criterio de estabilidad de la Observación 9 dice exactamente que
> **la conducta decrece en toda dirección de bit en el vecindario de consulta** — la
> conducta actúa como potencial, y lo que decide la estabilidad local es su gradiente
> discreto. En particular,
> cuando $T\to\infty$, $\mathrm{Cov}_w(V,C)_{l}$ tiende a $\hat\varphi(\{l\})/\sqrt n$ —los
> coeficientes de Chow, grado 1—, el compañero exacto en grado 1 del argumento de grado 0
> de la Proposición 21(iii): ahí $b(T)\to\hat\varphi(\emptyset)$ decide el redondeo, acá
> el grado 1 decide la estabilidad. Cuando $T\to0$, $1-\rho^2\to0$ y la respuesta se
> apaga, consistente con el límite duro de la Proposición 1.
>
> *Demostración.* Bilinealidad de $\mathrm{Cov}_w(\cdot,C)$ más la identidad de la
> Proposición 21(i) aplicada término a término, usando
> $\chi_U\chi_{\{l\}}=\chi_{U\triangle\{l\}}$: los términos con $l\notin U$ cancelan
> contra el producto de medias y los que tienen $l\in U$ dejan $\rho^{|U|-1}$, que es
> $\rho^{|U\setminus\{l\}|}$, con el factor $(1-\rho^2)$ saliendo de la diferencia entre
> el peso propio y la media. $\blacksquare$
>
> *(Alcance: es la forma cerrada sobre **esta** familia de claves, no un criterio general
> sobre $V$, y no dice nada sobre existencia ni estabilidad global —las otras dos piezas
> de la estabilidad rápida—. Verificación numérica a precisión de máquina para $n=3,4,5$ y varias
> temperaturas: Material suplementario. No mecanizada.)*

<!-- id: 6e5dc71d-f2bd-46be-93c4-9b933466d7ec -->
> **Observación 7 (criterio exacto de la estabilidad rápida para $R=2$, más fuerte que "abierta").** Para
> $R=2$ regiones con claves fijas $C_\pm=\pm1$ y virtudes $V_+,V_-\in\mathbb{R}$
> generales, la estabilidad rápida se resuelve por completo: se cumple si y sólo si
> $|V_++V_-|<|V_+-V_-|$ (existencia), $V_+<V_-$
> (dirección de realimentación negativa) y $\eta$ menor que un umbral explícito. Las
> **tres** piezas que la estabilidad rápida pide están, y no sólo la local: sobre la rama $V_+<V_-$ la
> conducta $b(p)=\tfrac{V_++V_-}2+\tfrac{V_+-V_-}2\tanh(p/T)$ es **estrictamente
> decreciente**, de donde el punto fijo es **único** y
> $(p-p^*)\,b(p)<0$ para todo $p\neq p^*$ — la derivada de $\tfrac12(p-p^*)^2$ a lo largo
> de $\dot p=b(p)$ es negativa en **toda** la recta, no en un entorno, luego $p^*$ es
> **globalmente** asintóticamente estable, que es la forma en que la estabilidad rápida se enuncia (segundo
> aviso). El umbral en $\eta$ es lo que traslada esto de la EDO al mapa, controlando el
> sobrepaso. Cuando
> $V_+>V_-$ —incluida la única instancia resuelta en forma cerrada en este paper
> (Apéndice C, $V_+=1,V_-=-1$)— el punto fijo **repele**, para todo $\eta,T>0$: la estabilidad rápida no
> es sólo una conjetura sin probar ahí, es **falsa**. *(Verificación: Apéndice K.23.)*

<!-- id: b99e3869-09ce-4f8d-ba3b-529d945548de -->
> **Observación 8 (la inestabilidad de Observación 7 es un hecho abierto, no un punto
> aislado).** El signo desfavorable de Observación 7 no es una coincidencia del caso
> escalar $R=2$: para cualquier $d\ge1$ y $R\ge d+1$ regiones con claves centradas
> $\sum_iC_i=0$ y $\Sigma_C:=\frac1R\sum_iC_iC_i^\top\succ0$ (abierto y denso entre las
> configuraciones centradas; realizado, entre otras, por el simplex regular centrado —
> para $d=1,R=2$ es exactamente $C_\pm=\pm1$ de Observación 7), con $W_q:=I_d$ existe un
> radio explícito $r^*:=\lambda_{\min}(\Sigma_C)/\max_i\|C_i\|>0$ tal que **toda**
> perturbación centrada $V_i=C_i+\Delta_i$ ($\sum_i\Delta_i=0$, $\max_i\|\Delta_i\|<r^*$)
> deja a $p^*=0$ como punto fijo exacto y repulsor estricto,
> $\rho(D_pF(0))\ge1+\frac\eta T\big[\lambda_{\min}(\Sigma_C)-\max_i\|\Delta_i\|\max_i\|C_i\|\big]>1$,
> para todo $\eta,T>0$ — y por continuidad del espectro de $D_pF(0)$ en $(W_q,W_k,W_v)$
> (el mismo argumento de regularidad del equilibrio que el Lema 2, sin un segundo radio
> explícito), la conclusión persiste en un entorno abierto genuino de $W_q=I_d$, no sólo
> en esa rebanada. La inestabilidad del caso $V=C$ (más abajo, "Multiplicidad a $R\ge3$")
> no es, por lo tanto, un hecho de codimensión cero: persiste en una bola abierta a su
> alrededor. Esto sólo caracteriza la estabilidad **local** de $p^*=0$ dentro de esa
> bola —no excluye que existan otros puntos fijos, estables o no, en otra parte del
> mismo espacio de parámetros; la instancia estable de "Multiplicidad a $R\ge3$" es,
> de hecho, uno, fuera de esta bola por no ser centrada—. *(Demostración: cota de
> Bendixson [Proposición 7(i), Apéndice K.18,
> reutilizada verbatim para $D_pb(0)$ en vez de $J$] más perturbación de Weyl del
> autovalor mínimo — el simplex regular centrado de $d+1$ vértices en $\mathbb R^d$ es
> el testigo concreto de que la familia de configuraciones centradas y no degeneradas
> ($\Sigma_C\succ0$) es no vacía, y la extensión de $D_pF(0)$ como función continua de
> $(W_q,W_k,W_v)$ alrededor de $W_q=I_d$ da el entorno abierto sin necesitar un segundo
> radio explícito.)*

<!-- id: a00a795b-5c76-46e8-8dcd-c573d6afe587 -->
> **Observación 9 (estabilidad local, $R$ general: covarianza negativa).** En cualquier
> punto fijo $p^*$ ($b(p^*)=0$), la identidad de fluctuación-disipación (Apéndice C,
> $D_pb(p)=(1/T)\mathrm{Cov}_w(V,C)\,W_q$, válida para $R$ general —la misma fórmula que
> usa la Observación 10 más abajo—) da la condición exacta de
> estabilidad **local** para $W_q=I$ (caso escalar $d=1$, donde $W_q$ es un multiplicador
> real): $\mathrm{Cov}_{w(p^*)}(V,C)<0$, para
> $\eta<-2T/\mathrm{Cov}_{w(p^*)}(V,C)$; para $W_q\ne I$ el umbral es
> $\eta<-2T/(\mathrm{Cov}_{w(p^*)}(V,C)\,W_q)$. Generaliza el criterio de dirección de
> Observación 7 ($V_+<V_-$, que es exactamente este signo en $R=2$) a cualquier número de
> regiones —sin resolver existencia ni estabilidad global, las dos piezas de la estabilidad rápida que
> siguen abiertas para $R$ general—. *(Demostración: Apéndice K.25.)*

Ese signo hace un segundo trabajo que conviene no dejar tácito, y que sólo se ve desde la
Proposición 4 leída sobre el Jacobiano **completo**. El bloque de auto-destilación $(p,p')$
—la persona y su copia lenta— satisface la identidad exacta
$$\det(M-I) = -\,\eta\,\frac{\partial b}{\partial p}\,\beta,$$
con $\beta$ la tasa del *teacher*. Con la conducta localmente plana el bloque es estocástico
por filas y el vector $(1,1)$ queda fijo: **mover a la persona y a su *teacher* juntos no
cuesta nada**, un modo neutro que pone la arquitectura y no el campo. Y con $\beta\neq0$, ese
modo vale exactamente 1 **si y sólo si** $\partial b/\partial p=0$; el signo de la derivada
decide de qué lado del círculo unidad cae. Es el mismo signo que esta Observación usa para la
estabilidad local, de modo que el criterio de covarianza negativa y la ruptura del modo
neutro no son dos condiciones sino una vista dos veces. *(Mecanizado, §6.4; el alcance —bloque $2\times2$, y la lectura
$\rho(J)\ge1$ heredando invariancia del bloque— se declara ahí.)*

<!-- id: 2f006d85-6e36-4e96-81ea-5a673187e3af -->
> **Observación 10 (unicidad de la lectura "$V_i$ es $C_i$ transportada").** Sea
> $A\in\mathbb{R}^{d\times d}$ y $V_i:=AC_i$ para todo $i$ —en vez de $V_i$ libre—, con
> $\mathrm{rank}(W_q)=\mathrm{rank}(W_k)=d$. Para todo campo con esos $W_q,W_k$ dados
> —variando el conjunto de regiones $\{e_i\}$ y su número $R$—, la capa rápida $b$ es un
> campo gradiente en $p$ (existe $\Psi$ con $b=\nabla_p\Psi$) si y sólo si $A=cW_q^\top$
> para un único escalar $c$; en ese caso $\Psi=cT\ln Z$ —a campo fijo la simetría sólo
> restringe $A$ sobre el generado de $\{C_j-C_k\}$, y la unicidad se pierde—. La lectura
> $V_i=C_i$ de más arriba es el caso particular $c>0$ con $W_q$ conforme a la identidad; la
> lectura opuesta, $c<0$, hace de la recursión un descenso de gradiente sobre $T\ln Z$
> —el soft-máximo de las valencias— y sacia la valencia atendida en vez de reforzarla.
> *(Cálculo directo —simetría de
> $D_pb=\tfrac1TA\,\mathrm{Cov}_w(C,C)\,W_q$ sobre covarianzas realizables de rango 1—,
> verificado mecánicamente en Coq WASM (**WebAssembly**: el bytecode portable que corre
> en el navegador sin *toolchain* nativo), 0 `Admitted`; ver §6.4. Lo mecanizado es el
> álgebra —el bicondicional y la unicidad de $c$, dado que las covarianzas de rango 1
> realizables abarcan $\mathrm{Sym}(d)$— y también el paso de realizabilidad: que
> variando $\{e_i\}$ y $R$ con $\mathrm{rank}(W_k)=d$ se realice ese abarcado, para lo
> cual basta $R=2$ (Apéndice G.12).)*

<!-- id: 4b1f7844-c6a8-4250-b496-4c4e29ea34e4 -->
> **Observación 11 (la rama saciada de Observación 10 cierra la estabilidad rápida, la Lipschitz global de los campos y la mitad rápida de la acotación casi segura de un
> jugador — K.4, aviso del mapa acoplado).** En
> la lectura "saciada" de Observación 10 ($V_i=cW_q^\top C_i$, $c<0$), la recursión de
> la Definición 1 es exactamente un paso de descenso de gradiente,
> $p_{t+1}=p_t-\eta_{\mathrm{ef}}\nabla\varphi(p_t)$ con $\varphi(p):=\ln Z(W_qp)$
> **convexa** y $\eta_{\mathrm{ef}}:=\eta|c|T$ — ninguna reescritura, es la Definición 1
> tal cual, evaluada en ese subconjunto de campos; $\varphi=-\mathcal F/T$, salvo signo
> y escala la misma energía libre del Apéndice C, así que ahí la conducta no sólo se
> *lee* como relajación hacia el equilibrio (Apéndice C, fila "actualización") sino que
> **es**, literalmente, descenso de gradiente sobre ese objeto. Si además $0\in
> \mathrm{int}(\mathrm{conv}\{C_i\})$ (coercividad) y $\{C_i\}$ genera afinmente
> $\mathbb R^d$ con $W_q$ invertible (convexidad estricta; exige $R\ge d+1$), entonces
> para todo $0<\eta<\eta^*:=2T/(|c|\,\|W_q\|^2\|W_k\|^2R_E^2)$: existe un **único** punto
> fijo $p^*$, la recursión converge a él desde **cualquier** arranque —estabilidad
> asintótica **global**—, y $\rho(D_pF(p^*))<1$. La estabilidad rápida de un jugador se cumple sin
> restricción a $R=2$ ni
> a un cableado amortiguado, para la Definición 1 exactamente como está escrita —el
> subsistema reducido, no el mapa acoplado $F$ de Definición 7. De
> regalo: $b$ es globalmente Lipschitz en $\mathbb R^d$ (la Lipschitz global de los campos), no sólo en compactos, y los
> iterados son acotados de forma monótona, $\|p_t-p^*\|$ no creciente en $t$ la acotación casi segura. La
> tasa de convergencia lejos de $p^*$ no es geométrica en general —Opial da convergencia,
> no una tasa; la tasa geométrica de (c) sólo depende del Hessiano *en* $p^*$— y puede
> ser lenta donde la atención casi satura sobre un subconjunto de regiones (Hessiano
> casi singular). La rama opuesta, $c>0$ ("refuerzo" en vez de "saciedad"), es
> **estrictamente expansiva**
> para todo $\eta,T>0$ bajo las mismas dos hipótesis geométricas —la generalización
> exacta, a $R,d$ cualesquiera, del Caso A de Observación 7 ($V_+>V_-$)—. El campo
> **libre** ($V_i$ sin relación con $C_i$) queda fuera de este cierre: nada garantiza
> signo constante de $\mathrm{Cov}_w(V,C)$ en todo $p$ sin la atadura $V_i=cW_q^\top C_i$
> que hace de $b$ un gradiente. Hay una tercera familia, y es la que un sistema entrenado
> por terceros exhibe (§2.3): la cabeza **posicional casi dura**, cuyos pesos son casi
> una masa puntual sobre una región elegida por posición, no por contenido. Ahí la
> covarianza no tiene signo porque casi no tiene magnitud:
> $|\mathrm{Cov}_w(V,C)|\le(1-w_t)(2-w_t)D_VD_C$, exactamente cero en $w_t=1$ (§6.4), y
> en LifeGPT la cota se cumple en las 96 cabezas con cociente $\le0.34$ y parte simétrica
> indefinida. No es saciado ni reforzado: es un campo ciego a su propio contenido, cuya
> respuesta la acota su margen de dureza. ("Generación afín" es, para $\{C_i\}$, la misma pregunta de
> rango que el Lema de H.7 hace para $\{V_a\}$ — la posibilidad opuesta: ahí un déficit de
> generación bloquea alcanzabilidad, acá bloquea la unicidad del punto fijo.)
> *(Demostración: con
> $L:=\|W_q\|_{\mathrm{op}}^2\|W_k\|_{\mathrm{op}}^2R_E^2/T^2$ la cota de suavidad de
> $\varphi$ (mecanizada, ver §6.4), por Baillon–Haddad (1977,
> doi:10.1007/BF03007664, cocoercividad), $S(x):=x-\tfrac2L\nabla\varphi(x)$ es
> no-expansivo en **todo** $\mathbb R^d$ —a diferencia del Lema de Apéndice K.3, aquí $K=
> \mathbb R^d$ no es acotado, así que ese Lema (que exige $K$ acotado para Brouwer) no se
> cita literalmente—. La existencia y unicidad del punto fijo viene, en cambio, de
> convexidad: $\varphi$ estrictamente convexa y coerciva (las dos hipótesis geométricas de
> arriba) tiene un único minimizador global, que es el único punto fijo de $S$ —hecho
> estándar de optimización convexa, no Brouwer—. La convergencia sí reusa Opial (1967)
> directamente —esa mitad del argumento no exige $K$ acotado, sólo no-expansividad de $S$
> y un punto fijo ya existente, que el párrafo anterior ya dio—: el paso de descenso de
> gradiente $p_{t+1}=p_t-\eta_{\mathrm{ef}}\nabla\varphi(p_t)$ **es**, literalmente, la
> iteración de Krasnoselskii-Mann de $S$ con $\alpha:=\eta_{\mathrm{ef}}L/2\in(0,1)$ —cae en
> $(0,1)$ estricto exactamente porque $0<\eta_{\mathrm{ef}}<\eta^*=2/L$—, y converge sin
> cablear ningún amortiguamiento artificial: la convexidad ya lo trae puesto.)*
> *(Verificación mecánica: §6.4.)*
>
> **Nota (2026-09-24): la hipótesis de coercividad es *necesaria*, y dos de las tres
> conclusiones no necesitan la atadura.** La condición de punto fijo de la Definición 1 es
> $\langle C\rangle_w=0$, que **no menciona $W_v$**: el *conjunto* de equilibrios es el mismo
> para todo canal de valor inyectivo (§6.4). Por lo tanto la atadura saciada no compra la
> existencia ni la unicidad —que son propiedades de $\varphi=\ln Z$ sola— sino la
> **convergencia** hacia ellos. Y $0\in\mathrm{int}(\mathrm{conv}\{C_i\})$ no es una
> comodidad técnica: si alguna dirección ve todas las regiones estrictamente positivas **no
> hay punto fijo en absoluto** (§6.4), así que la coercividad es condición **necesaria** de la
> existencia que esta observación supone —y que su propio archivo de Coq toma como hipótesis—.

**Retardo en la observación.** En una reducción LQ de un solo canal fiel a la Definición
1 ($p_{t+1}=p_t+\eta b_t$, $b=-\nabla\varphi$), retardar la observación $k\ge1$ pasos no
induce una bifurcación de Hopf: ninguna raíz del polinomio característico del canal
retardado cae fuera ni sobre el disco unitario para $0<\rho<1$, para cualquier $k$ —el
**mismo** umbral que sin retardo—; exactamente en $\rho=1$ las raíces caen sobre el
círculo unitario (firma Neimark-Sacker/discreto-Hopf lineal), así que el retardo sólo
enlentece, nunca desestabiliza. El umbral tolera además una perturbación acotada y
explícita de $\rho$ (margen explícito, no continuidad abstracta) —el mecanismo de
Observación 11bis trasplantado al parámetro escalar de esta reducción, sin extender
11bis mismo a $R,d$ generales—. El mapa aumentado retardado no es un campo gradiente
(Jacobiano simétrico sólo en $\rho=-1$), así que la cocoercividad de Baillon–Haddad no se
traslada directamente; el análogo correcto es un certificado de Lyapunov discreto —forma
cerrada, $k=1$—: decremento exacto por paso $V_{t+1}=V_t-4\rho(1-\rho)d_t^2$, definitud
$V\ge0$, presupuesto finito exacto $4\rho(1-\rho)\sum_{t\le N}d_{t+1}^2\le V(d_1,d_0)$
(identidad, no sólo cota), y contracción uniforme de dos pasos
$V_{t+2}\le(1-2\rho^4(1-\rho))V_t$ —tasa geométrica por pares de pasos, no por paso.
**Enunciado general, condicional**: decremento exacto y presupuesto telescopado valen
para todo $k\ge1$ **condicionales a** la definitud $V_k\ge0$; $k=1$ y $k=2$ son las
instancias donde esa definitud está ⊢, no casos separados que re-derivar.
**Alcance honesto**: reducción LQ de un solo canal, no la Observación 11 general en
$R,d$ cualesquiera; el decremento exacto y el presupuesto telescopado están
mecanizados en forma cerrada para **todo** $k\ge1$; la definitud $V_k\ge0$ —y con ella
la forma incondicional del presupuesto finito— está probada para $k=1$ y $k=2$, y sólo
la contracción de dos pasos queda acotada a $k=1$; la definitud $V_k\ge0$ para el
patrón general $k$ —servida como hipótesis en el presupuesto general, no probada—, y la
re-derivación de cocoercividad no lineal para el mapa aumentado retardado, siguen
abiertas. **La transferencia al juego *softmax* saciado está medida, no probada**: en
24 instancias de la Observación 11 con dos jugadores —cada uno con el estado del otro
como región extra, observado con retardo $k$; $d=2$ a $6$, $R=4$ a $9$, seis semillas—
el umbral en $\eta$ es el mismo para $k=0$ y para $k=1,\dots,10$ (idéntico a $10^{-5}$),
nada cruza el círculo unitario antes, y el retardo nunca acelera; el modo que cruza es
siempre el de volteo $\lambda=-1$, no un par complejo. La mitad «mismo umbral» tiene
razón exacta: como el bloque propio es diagonal y el cruzado antidiagonal, el cambio de
signo de un jugador conjuga $A+B$ en $A-B$, y el modo $\lambda=-1$ ve $A+B$ con $k$ par y
$A-B$ con $k$ impar —el mismo espectro—, así que el cruce de volteo no ve el retardo,
**para cualquier signo del acoplamiento y en cualquier dimensión** (mecanizado en el
bloque nativo para cualquier partición bipartita de las coordenadas, §6.4). La mitad «nada cruza antes» es donde
entra el signo: con acoplamiento de **mismo signo** ($b_1b_2>0$ —los dos jugadores tiran
para el mismo lado, que es el caso saciado, con las dos ganancias cruzadas iguales a
$-\eta w$—) y ganancias propias **cualesquiera**, la estabilidad de Schur en $k=0$
—$f(1)>0$, $f(-1)>0$, $|a_1+a_2|<2$ para $f(\lambda)=(\lambda-a_1)(\lambda-a_2)-b^2$—
deja **todo** modo retardado estrictamente dentro del disco para **todo** $k$
(mecanizado): $|\lambda-a|$ crece radialmente, y sobre el círculo el producto
$|\lambda-a_1|^2|\lambda-a_2|^2$ es una cuadrática en $\cos\theta$ cuyo mínimo cae en
$\theta\in\{0,\pi\}$, donde vale exactamente $f(\pm1)^2$ más lo que $b$ aporta — así
que ninguna raíz retardada alcanza el círculo si las de $k=0$ no lo alcanzan. Con acoplamiento de **signo opuesto** ($b_1b_2<0$: persecución-
huida, la Reina Roja rotacional de la Definición 9) el retardo **sí** desestabiliza —
$a=\tfrac12$, $b_1=-b_2=\tfrac{39}{50}$ es estable sin retardo y con $k=1$ tiene la raíz
exacta $\tfrac9{10}+\tfrac6{10}i$, de módulo cuadrado $1.17$; un barrido aleatorio de
bloques escalares lo desestabiliza en un $30\,\%$ de los casos estables, contra $0$ de
$11\,884$ en el lado de mismo signo—. «El retardo sólo enlentece» es, entonces, un hecho
sobre el eje de signo de la Proposición 7(iii-bis): rotación más retardo produce Hopf;
potencial más retardo, sólo lentitud. Y en dimensión $d>1$ la condición correcta es la
del eje de signo tomado en **todo** el mapa: con bloques propios y cruzados **simétricos**
—la parte antisimétrica de la Proposición 7 nula—, la estabilidad en $k=0$ (rango
numérico de $A\pm B$ en $(-1,1)$) implica que ningún modo retardado alcanza el círculo
unitario, para todo $k$ (mecanizado en el bloque nativo, §6.4: la forma cuadrática
compleja de una matriz simétrica real es real, y eso reduce el modo retardado a la
ecuación escalar $\lambda^{k+1}d=\lambda^kq_A+q_B$ con $|q_A|+|q_B|<d$); con rotación
dentro de un jugador el retardo vuelve a poder desestabilizar (113 de 400 bloques
aleatorios de escala grande, contra 0 de 400 simétricos) — y cuánta rotación tolera un retardo lo dice
la misma descomposición de la Proposición 7(i): con $A=S_A+K_A$, $B=S_B+K_B$, radio
numérico $\rho$ de las partes simétricas $S_A\pm S_B$ y $\kappa_A,\kappa_B$ de las
antisimétricas, $\rho+\kappa_A+\kappa_B<1$ basta para que ningún retardo desestabilice
(mecanizado en el bloque nativo, §6.4; el contraejemplo rotacional tiene $\rho+\kappa=1.28$). Y ése es el
motivo de la transferencia medida arriba: en las 24 instancias del juego *softmax*
saciado, $\rho+\kappa<1$ al $99\,\%$ del umbral —con $\kappa\le0.01$, el bloque cruzado
es casi simétrico—, así que su robustez al retardo no es un hallazgo empírico sino la
conclusión del teorema sobre una hipótesis medida. Y el umbral mismo tiene nombre: $\eta_0$
es $2\beta$ a 10 %, con $\beta$ la constante de cocoercividad del pseudo-gradiente
—$\beta=1/L$ para un flujo de gradiente, y aquí a 2 % de $1/L$ porque la asimetría del
Jacobiano en un punto fijo es exactamente $\tfrac12(w_e^P-w_p^E)(I+ep^\top)$, la diferencia
entre los pesos de atención que cada jugador pone en el otro (§6.4)—. Leer al otro a través de
una copia EMA en vez de con retardo tampoco desestabiliza: canal escalar Schur-estable para
todo $\tau$ bajo el mismo margen, y el sistema de cuatro componentes estable en 144 de 144 con
umbral nunca inferior al instantáneo. La misma medición que da estos números da también el
límite de la estabilidad rápida global: con repertorio compartido el equilibrio simétrico $p=e$ pierde estabilidad transversal si
$T>\sigma_{\min}(C)$ (Proposición 22) y el par se diferencia con $\|p-e\|^2/4\approx1-\sigma_{\min}(C)^2/T^2$
(sostenida en las 24 mediciones de amplitud —las no circulares— sobre 27 configuraciones distintas; las 12 de umbral son mitad analítica y circulares por construcción, y la evidencia sobre conectoma real, con su punto fuera de banda, está en §5), y con repertorios distintos siete de veinticuatro instancias
tienen dos equilibrios estables (§5, §6.4). Lo que sigue sin probar: el caso no
lineal, y si el margen es también necesario (no lo es: por debajo del margen $0$ de $288$
bloques aleatorios se desestabilizan, como dice el teorema, y con $\rho+\kappa$ entre $1$ y
$1.25$ tampoco ninguno de $119$ — el margen es suficiente, no necesario).

<!-- id: db9f2cfc-0c81-4537-b77f-c68f1dcf830e -->
> **Proposición 22 (la temperatura crítica de una identidad compartida).** Sean dos
> jugadores con el **mismo** repertorio centrado $C=\{c_0,\dots,c_R\}$, $\sum_k c_k=0$, cada
> uno leyendo al otro como una región más, con logits $\langle q,c_k\rangle/T$ y $T>0$.
> Escríbase $Q_C(v):=\sum_k\langle c_k,v\rangle^2$. Entonces **(i)** el origen $p=e=0$ es
> punto fijo del juego acoplado; **(ii)** el modo antisimétrico —la diferencia $p-e$— es
> invariante bajo la linealización, y el operador transversal en el origen es autoadjunto;
> **(iii)** si $Q_C(v)\ge T^2\lVert v\rVert^2$ para toda dirección $v$, la forma cuadrática
> transversal es no negativa y el equilibrio simétrico es **transversalmente estable**;
> **(iv)** si existe $v\neq0$ con $Q_C(v)<T^2\lVert v\rVert^2$, esa dirección **expande**, y
> la iteración transversal linealizada crece geométricamente: hay $r>1$ tal que
> $r^k\lVert v\rVert^2\le\lVert J_\perp^k v\rVert^2$ para todo $k$. Por la caracterización
> variacional del menor valor singular,
> $\sigma_{\min}(C)^2=\min_{v\neq0}Q_C(v)/\lVert v\rVert^2$, las hipótesis de (iii) y (iv)
> son $T\le\sigma_{\min}(C)$ y $T>\sigma_{\min}(C)$: **la temperatura crítica de una
> identidad compartida es $T_c=\sigma_{\min}(C)$**.
>
> *Alcance, sin inflar.* (i)–(iv) están mecanizados. Tres cosas **no** son parte del
> enunciado. Primero, la **ley de amplitud** $\lVert p-e\rVert^2/4\approx1-(T_c/T)^2$: es
> medida, no demostrada. Segundo, el paso de «existe $v$ con la desigualdad estricta» a
> «$T>\sigma_{\min}(C)$» es la caracterización variacional del menor valor singular usada
> como **definición**, no derivada acá —las cuatro partes se prueban en la forma cuadrática
> $Q_C$—. Tercero, el régimen es el **linealizado** en el origen: la diferenciación no lineal
> del par está medida, no probada.
> *(Verificación mecánica: §6.4.)* $\square$

**Las dos escalas, diagonales en la misma base.** Con la Observación 16 cerrada (§6.4), sobre
claves de cubo los **dos** objetos que gobiernan la capa rápida son el mismo operador de ruido
aplicado a dos cosas distintas: el **primer** momento —que es la conducta $b$, y cuyo anularse
**es** la condición de equilibrio— resulta $T_\rho\varphi$ por la Proposición 21(i); y el
**segundo** —la covarianza $\mathrm{Cov}_w(V,C)$, que es lo que decide la **estabilidad** por
fluctuación-disipación (Apéndice C)— resulta $T_\rho D_l\varphi$, el mismo operador sobre el
**gradiente discreto** de la regla. De modo que en esta familia de claves toda la estructura de
dos escalas es diagonal en la base de Fourier-Walsh, con el equilibrio leyendo la regla y la
estabilidad leyendo su derivada.

Esto conecta dos hilos que §1 declara independientes —la cadena de autómatas celulares no
depende del Apéndice K, y sigue sin depender de él *como cadena de prueba*—: lo que se añade
no es una dependencia lógica sino una **identificación**, y explica por qué el mismo parámetro
$\rho=\tanh(1/(nT))$ aparece en los dos lados del texto. El reparto por orden de momento que
lo hace posible —primer momento para el equilibrio y el campo lento, segundo para la
estabilidad— está mecanizado en general (§6.4), no sólo sobre claves de cubo.

La contrapartida
convierte la latencia en un **detector de rotación**: sobre los bloques del juego saciado,
añadir un acoplamiento cruzado antisimétrico deja **estable** el sistema síncrono (radio
$0.91$–$0.99$ en $k=0$) y desestabiliza el retardado desde $\rho+\kappa\approx1.24$
(radio hasta $1.23$ con $k\le6$) — un retardo de observación revela una parte rotacional que
el espectro síncrono esconde, sin tocar la regla: la no-introspección de §3, otra vez.
*(Verificación mecánica: §6.4.)*

<!-- id: f89d6e5e-403f-47da-b7c0-df343d4ccde9 -->
> **Observación 11bis (la estabilidad local sobrevive a salir de la rama saciada, en un
> entorno abierto de $V$ y de $p$ — el espejo positivo de Observación 8).** Observación 11
> cierra la estabilidad rápida de un jugador exactamente **sobre** la línea atada-saciada, $V_i=cW_q^\top C_i$; fuera de
> ella, $b$ deja de ser un campo gradiente y esa demostración no aplica. Perturbando
> aditivamente, $V=cW_q^\top C+\Delta$ con $\Delta$ genuinamente libre (no de la forma
> $AC$: dentro de esa familia, "monótono" no es una clase más grande que "gradiente" —
> Observación 10 ya lo agota, resultado independiente verificado mecánicamente), la
> bilinealidad de $\mathrm{Cov}_w(\cdot,C)$ en su primer argumento separa
> $D_pb=D_pb|_{\Delta=0}+(1/T)\mathrm{Cov}_w(\Delta,C)\,W_q$: la parte atada-saciada sigue
> siendo simétrica y semidefinida negativa (saciación), la parte de $\Delta$ es en general
> **no simétrica** —$b$ deja de ser gradiente apenas $\Delta\ne0$— pero la monotonía de
> $b$ sólo exige que la **parte simétrica** de $D_pb$ siga siendo semidefinida negativa, y
> esa parte tolera una perturbación acotada. Concretamente: con un margen de
> coercividad $r_0$ para la parte atada-saciada (uniforme en las regiones, vía
> Cauchy-Schwarz+AM-GM sobre los datos reales indexados por región, no una hipótesis
> abstracta) y $\Delta$ acotado de modo que su contribución quede estrictamente dentro de
> ese margen, la linealización de $b$ en el punto atado sigue siendo una contracción
> cuadrática estricta —generalización de Observación 9 a dimensión general cerca de la
> línea, evitando el muro espectral (Proposición 14(iv)) con un argumento de Lyapunov/norma
> explícito en vez de autovalores de un Jacobiano no simétrico—. Más allá de la
> linealización: dado además un umbral $\varepsilon$ explícito sobre cuánto puede
> desviarse el campo real de $\Delta$ (no lineal en general) de su propia linealización
> —hipótesis importada, en la misma convención que Baillon–Haddad/Brouwer/Opial arriba;
> derivarla del cálculo del campo real es un proyecto de diferenciabilidad aparte, no
> intentado aquí—, el paso discreto **no lineal real** también contrae estrictamente, en
> una bola explícita alrededor del punto fijo (método indirecto/de Lyapunov para sistemas
> discretos, Elaydi, 2005, doi:10.1007/0-387-27602-5, cap. 1; aquí sin autovalores en
> ningún paso —a diferencia de la perturbación de Weyl que usa Observación 8, todo el
> argumento es Cauchy-Schwarz más completar el cuadrado, nunca una cota espectral—). Esto es
> **estrictamente más** que Observación 9 sola —que da la linealización, no la dinámica
> real— y el espejo exacto, del lado positivo, de Observación 8: Observación 8 muestra que
> la inestabilidad de $V=C$ persiste en una bola abierta de $V$; esto muestra que la
> estabilidad **de la rama saciada** —de la dinámica real, no sólo linealizada— también
> persiste en una bola abierta de $V$ alrededor de la línea atada, aunque más allá de esa
> línea $b$ ya no sea un campo gradiente. **Alcance, dicho sin rodeos**: esto no resuelve
> la estabilidad rápida para $V$ libre arbitrario —el contraejemplo de "Multiplicidad a $R\ge3$" (abajo)
> sigue en pie— ni globalmente en $p$: el resultado es local en $p$ (una región acotada
> $K$) porque exigirlo para todo $p\in\mathbb R^d$ colapsa, por álgebra elemental, de
> vuelta a la línea atada exacta —no hay una familia monótona-no-gradiente más grande
> escondida ahí, el mismo resultado independiente de arriba—. Extiende el cierre de la estabilidad rápida
> de "la línea atada-saciada" a "un entorno abierto de esa línea, en $V$ y en $p$
> acotado", con una garantía sobre la dinámica real, no sólo su aproximación lineal —el
> paso que §5, ítem 1(b), dejaba pendiente tras Observación 11: la vía de operadores
> monótonos, ahí sí genuinamente más allá del gradiente. *(Verificación mecánica: cuatro
> archivos WASM encadenados, 0 `Admitted` en total; ver §6.4.)*

**Multiplicidad a $R\ge3$: el mismo umbral de dimensión que en la dinámica lenta de
reglas (Apéndice K.12).** Con $R\ge3$, $b(p)$ puede tener varios ceros simples que **alternan**
estabilidad (hecho elemental de continuidad, no una hipótesis nueva), y una instancia
explícita con dos ceros —$C=(-1,0,1)$, $V=(-1,10,-1)$— muestra que la multiplicidad
ocurre de verdad, no sólo en principio; la clasificación de estabilidad de cualquier raíz
—sin necesitar su valor exacto— está verificada en Coq, aunque la existencia de las
raíces en sí queda numérica, no mecanizada. Es el mismo umbral cualitativo
"dócil a dos, salvaje a tres o más" que Apéndice K.12 documenta para la dinámica lenta de
reglas, por un mecanismo enteramente distinto (conteo de raíces acá, topología de
flujos allá). La fórmula de fluctuación-disipación (Apéndice C) ya cubre
$Db(p)=(1/T)\mathrm{Cov}_w(V,C)$ para $R$ general, cualquier $d$: cuando $V=C$
(autoatención pura, la virtud de una región es su propia clave), la covarianza se vuelve
varianza, siempre no negativa —nunca **negativa**, que es exactamente lo
que Observación 9 exige para un atractor local—, así que el punto fijo —si existe—
nunca es un atractor genuino, generalizando el Caso A de Observación 7 ($V_+>V_-$,
$R=2$ escalar) a cualquier $R$ y cualquier $d$. Esto no es un hecho aislado en el punto
$V=C$: Observación 8 (arriba) muestra que persiste en una bola abierta genuina
alrededor de él, para cualquier configuración centrada no degenerada de claves.
*(Verificación mecánica: §6.4.)*

**Conclusión**: la estabilidad rápida de un jugador (K.4, aviso del mapa acoplado) ya no es un bloque monolítico "abierto en general".
Está **cerrada**
en la rama saciada de la Observación 10 ($V_i=cW_q^\top C_i$, $c<0$: Observación 11,
arriba) — un subconjunto real y no vacío del campo de la Definición 1, sin restricción a
$R=2$ ni a un cableado amortiguado — y, más allá de esa línea, en un **entorno abierto**
genuino a su alrededor, para la dinámica real y no sólo su linealización (Observación
11bis). Está **falsa en un entorno abierto**, no sólo en el
punto $V=C$, tanto en esa misma rama con signo opuesto ($c>0$, Observación 11) como en
el caso libre centrado que generaliza a Observación 7 (Observación 8). **Esta
inestabilidad no generaliza a $R\ge3$ sin más**: existe una instancia racional de tres
regiones, no centrada ($\sum_iV_i\neq0$, fuera del alcance de Observación 8), centrada
igual que el caso trabajado en $C$, donde el punto fijo es localmente **estable** en vez
de repulsor (mismo patrón de prueba mecánico que Observación 7) — lo que deja fuera de
este cierre, con precisión, sólo el campo genuinamente **libre** lejos de la línea
atada-saciada: $V_i$ sin relación alguna con $C_i$, más allá de las ramas
saciada/reforzada de Observación 10 y del entorno abierto de Observación 11bis. Su
aplicación exige trabajo futuro (ver §5, ítem 1b, ya parcialmente resuelto por Observación
11 vía la vía de operadores monótonos que ese ítem prescribía, y extendido por Observación
11bis a un entorno genuinamente monótono-no-gradiente de esa línea).

<!-- id: 0a1194e5-5bf1-45c5-a43f-b08835a1ff8a -->
### K.14 El puente pasos-constantes→EDO: teorema de *tracking*, y el filo de Hopf que queda

**Cierre de §5, ítem 1(a).** El Hecho 5 (Apéndice K.5) exige pasos decrecientes; el
sistema real de la Definición 7 usa pasos **constantes** $(\eta,\eta_s)$. Esa brecha
—declarada, no cerrada, en la "Primera honestidad" de K.5— se cierra aquí con un teorema
autónomo, que no importa ninguna aproximación estocástica adicional.

**Hipótesis**, localizadas a un compacto $K\subset\Theta_0$ que contiene la trayectoria de
la EDO lenta en $[0,T]$ desde $\theta_0$ ($T$ aquí es **horizonte temporal**, no
temperatura —única subsección del paper donde $T$ tiene ese significado—):

- **La estabilidad rápida uniforme en $K$** —refinamiento uniforme de la estabilidad rápida—: el mapa de Euler de la capa rápida,
  $T_{\theta,\eta}(x):=x+\eta\,h(x,\theta)$, contrae hacia $x^*(\theta)$ con tasa $c>0$
  uniforme en $\theta\in K$ y $\eta\in(0,\bar\eta)$, y los iterados de la Definición 7
  permanecen en la bola de radio $r$ donde vale esa contracción (forma local de la acotación casi segura).
- **La Lipschitz uniforme en $K$** es la Lipschitz global restringida a $K$ —$x^*,g,\bar g$ Lipschitz, con constantes
  $L_{x^*},L_g,L_{\bar g}$—, con $\bar g$ acotada en $K$ por $\|\bar g\|_\infty$. La
  consistencia del esquema de Euler **no** pide nada más: el error de truncación local cumple
  $\|\tau_k\|\le\tfrac12M_2\eta_s^2$ con $M_2:=L_{\bar g}\|\bar g\|_\infty$, y ese
  $M_2$ es **consecuencia** de las dos constantes anteriores, no una hipótesis independiente
  —la derivación compara la trayectoria contra la parábola de la cota en vez de expandirla por
  Taylor, de modo que no supone $\bar g$ derivable (mecanizado, §6.4)—.
- **La separación de escalas**: $\eta_s/\eta\to0$ (basta $\eta_s=\eta^{1+\varepsilon}$).

> **Teorema (*tracking* a pasos constantes).** Bajo las tres hipótesis uniformes, con $\theta_0=\theta(0)$,
> para todo $k\le T/\eta_s$,
> $$\|\theta_k-\theta(k\eta_s)\| \le C(T)\Big(\frac{\eta_s}{\eta}+\eta_s\Big), \qquad
> \|x_k-x^*(\theta_k)\| \le \Big(1-\tfrac{c}{2}\eta\Big)^k\|x_0-x^*(\theta_0)\| +
> \frac{2L_{x^*}\|g\|_\infty}{c}\,\frac{\eta_s}{\eta},$$
> con $C(T)=e^{L_{\bar g}T}\max\{2L_{x^*}L_g\|g\|_\infty/(cL_{\bar g}),\,M_2/(2L_{\bar g})\}$.
> (El $L_g^2$ que esta constante llevaba antes venía de la cota de residual
> $2L_{x^*}L_g/c$, corregida arriba a $2L_{x^*}\|g\|_\infty/c$: el paso (ii) multiplica el
> residual por $L_g$, de modo que la constante hereda $L_g\|g\|_\infty$ y no $L_g^2$.)

*Demostración*, tres pasos. **(i) Residual rápido.** Con $\delta_k:=x_k-x^*(\theta_k)$ y
$h(x^*(\theta),\theta)=0$, el TVM sobre $\theta_{k+1}-\theta_k=-\eta_s\,g(x_k,\theta_k)$ da
$\|\delta_{k+1}\|\le(1-c\eta)\|\delta_k\|+\eta_sL_{x^*}\|g(x_k,\theta_k)\|+O(\eta_s^2)$, y
acotando $\|g(x_k,\theta_k)\|\le\|g\|_\infty+L_g\|\delta_k\|$ queda
$$\|\delta_{k+1}\|\le\big(1-c\eta+\eta_sL_{x^*}L_g\big)\|\delta_k\|
  +\eta_sL_{x^*}\|g\|_\infty+O(\eta_s^2);$$
es **ese** término proporcional a $\|\delta_k\|$ el que absorbe la condición
$\eta_sL_{x^*}L_g\le c\eta/2$ (que la separación de escalas garantiza), dejando la tasa en
$1-\tfrac c2\eta$. Con ella, la recurrencia escalar
$d_{k+1}\le(1-\tfrac c2\eta)d_k+\eta_sB$ (con $B=L_{x^*}\|g\|_\infty$, acotado en $K$)
itera —por inducción elemental: si $0\le d_{k+1}\le(1-a)d_k+b$ con $0<a<1$, entonces
$d_k\le(1-a)^kd_0+b/a$— a $d_k\le(1-\tfrac c2\eta)^kd_0+\tfrac{2B}{c}\tfrac{\eta_s}\eta$.
**(ii) Euler perturbado.** Descomponiendo $g(x_k,\theta_k)=\bar g(\theta_k)+\rho_k$ con
$\|\rho_k\|\le L_g\|\delta_k\|=O(\eta_s/\eta)$ por (i), la recursión lenta es
$\theta_{k+1}=\theta_k-\eta_s\bar g(\theta_k)+\eta_s\rho_k$; con $e_k:=\theta_k-\theta(k\eta_s)$
y el error de truncación local de Euler $\tau_k=O(\eta_s^2)$ (consistencia; derivado de la Lipschitz uniforme en $K$, no supuesto),
$\|e_{k+1}\|\le(1+\eta_sL_{\bar g})\|e_k\|+\eta_sM_\rho+\tfrac12M_2\eta_s^2$ con
$M_\rho=O(\eta_s/\eta)$ una cota de $\|\rho_k\|$. **(iii) Gronwall discreto.** La desigualdad escalar
$e_{k+1}\le(1+a)e_k+b$ da, por la misma inducción elemental con el signo invertido,
$e_k\le(1+a)^ke_0+\tfrac ba\big((1+a)^k-1\big)$; con $a=\eta_sL_{\bar g}$ y $ak\le
L_{\bar g}T$ para $k\le T/\eta_s$, se obtiene la cota anunciada. $\blacksquare$

> **Corolario (rastreo cerrado en horizonte finito, pasos constantes).** El interpolado
> escalonado $\hat\theta(t):=\theta_k$ para $t\in[k\eta_s,(k+1)\eta_s)$ satisface, para
> **todo horizonte finito fijo $T$**, $\sup_{t\in[0,T]}\|\hat\theta(t)-\theta(t)\|\to0$
> cuando $\eta_s/\eta\to0$. Esto **no** es todavía una pseudo-trayectoria asintótica en el
> sentido de Benaïm (1999, Def. 1.1) —esa noción exige la cota uniforme en $T\to\infty$
> simultáneamente con $\eta_s/\eta\to0$, y $C(T)=e^{L_{\bar g}T}(\dots)$ crece
> exponencialmente en $T$ en la cota de arriba, así que el límite no es uniforme en $T$—;
> el teorema de Benaïm (1999, Thm. 5.7) sobre conjuntos internamente
> encadenado-transitivos **no** se aplica aquí a pasos constantes sin esa uniformidad, que
> este documento no prueba (ítem 2 más abajo). La conclusión de acumulación en el conjunto
> internamente encadenado-transitivo de la EDO lenta sí vale, sin esta laguna, para el
> iterado a pasos **decrecientes** vía el Hecho 5 (teorema siguiente).

Qué compra esto, concretamente: sobre **cualquier horizonte finito fijo $T$**, la Reina
Roja rotacional (Definición 9) y los ciclos de Hopf (frontera declarada más abajo, en esta
misma sección) del iterado con pasos constantes rastrean, en el límite $\eta_s/\eta\to0$,
la trayectoria de la EDO lenta en $[0,T]$ —el rastreo yace donde la EDO manda en ese
horizonte, no es un artefacto de la idealización continua, aunque no se concluye nada
sobre $T\to\infty$ (ítem 2 más abajo)—; y en el caso LQ (Proposición 9) las constantes del
teorema son **globales** (contracción y Lipschitz sin restringir a compactos, aunque
$C(T)$ sigue creciendo en $T$), así que el ciclo exacto de la
Proposición 9 es, hasta $C(T)(\eta_s/\eta+\eta_s)$ y en cualquier horizonte fijo $T$, el
comportamiento del iterado real, no sólo de su límite continuo. Y, más en general: $\gamma$ y $|\lambda|$ (§4.4) se computan
sobre la EDO lenta, un objeto continuo; el teorema dice que el objeto discreto que el
marco realmente ejecuta —la Definición 7, no su idealización— los realiza en el límite
$\eta_s/\eta\to0$. Esta es la pieza que ancla la libertad **cuantificada** al iterado
real que corre, no sólo a la EDO que lo describe.
Es una vía distinta, autónoma y determinista, de la que
exploran Kwon, Dotson, Chen y Xie (2024) y Shen y Chen (2022) para el caso lineal con
ruido (Apéndice K.10): no depende de si sus hipótesis de ruido markoviano encajan con la
Definición 7 real, porque no las usa.

**La otra mitad de la "Primera honestidad": pasos decrecientes, ahora sobre el iterado.**
Si el marco *adopta* pasos decrecientes $(\eta_k,\eta_{s,k})$ en vez de constantes, el
Hecho 5 deja de ser una idealización y se aplica directo al sistema real:

> **Teorema (Hecho 5 aplicado al iterado).** Con $\eta_k,\eta_{s,k}\to0$,
> $\sum_k\eta_k=\sum_k\eta_{s,k}=\infty$, $\sum_k(\eta_k^2+\eta_{s,k}^2)<\infty$,
> $\eta_{s,k}/\eta_k\to0$, bajo la estabilidad rápida (refinado uniformemente como la estabilidad rápida uniforme en $K$), la Lipschitz global de los campos y la acotación casi segura, el
> sistema $x_{k+1}=x_k+\eta_kh(x_k,\theta_k)$, $\theta_{k+1}=\theta_k-\eta_{s,k}g(x_k,\theta_k)$
> satisface $\|x_k-x^*(\theta_k)\|\to0$, y $\theta_k$ converge al conjunto invariante
> internamente encadenado-transitivo de la EDO lenta.

*Demostración.* Es exactamente el Hecho 5 con ruido $M^{(i)}\equiv0$ —o, en su versión
determinista, Benaïm (1999): el interpolado con escala $\tau_k=\sum_{j<k}\eta_{s,j}$ es una
pseudo-trayectoria asintótica de la EDO lenta. No hay interpolación *ad hoc*: es el
teorema importado, con sus hipótesis satisfechas por el propio iterado. $\blacksquare$

Lo que este segundo teorema no cambia: el aprendizaje se ralentiza ($\eta_k\to0$ es la
definición misma de "cada vez aprende menos por paso", ya declarado en §5 ítem 1(a)); y
**la acotación casi segura sigue siendo hipótesis**, no un hecho probado por ninguno de los dos teoremas de
esta sección —el barrido numérico ya citado en §5, ítem 1(a), muestra que los pasos
decrecientes rescatan la acotación en la mayoría de los casos que divergían con paso
constante, pero no rescatan la unicidad del punto fijo rápido: la estabilidad rápida sigue siendo el
umbral real, y ninguno de los tres teoremas de esta sección lo toca.

> **Teorema (Hecho 5 local aplicado al iterado).** Con los mismos pasos
> decrecientes del teorema anterior, más *weight decay* $\mu>0$ fijo, bajo la
> estabilidad rápida local y uniforme en $K$, Lipschitz del campo lento en toda caja (constante
> explícita, §6.4) y ruido vacuo ($M^{(i)}\equiv0$, el iterado es
> determinista), el interpolado lento es pseudo-trayectoria asintótica de la
> EDO lenta (Benaïm, 1999, Prop. 4.1, vía A2': campo Lipschitz y acotado en un
> entorno de los iterados —la caja se toma conteniendo el compacto de
> subnivel que la coercividad con *weight decay* da—), y $\theta_k$ converge a
> su conjunto internamente encadenado-transitivo (Benaïm, 1999, §5–§6),
> condicional a permanencia en cuenca. El campo reducido hereda Lipschitz
> local vía Lema 2 (K.15, en prosa importando función implícita); la
> permanencia de los iterados en el subnivel queda declarada abierta, no
> escondida.

*Demostración.* Es la composición Borkar (separación de escalas, Hecho 5) con
Benaïm Prop. 4.1 en la escala lenta: A2' se satisface con la caja y el
compacto de arriba, A1 es vacua por determinismo. No hay interpolación *ad
hoc*: es el teorema importado, con sus hipótesis satisfechas por el propio
iterado salvo la permanencia declarada. $\blacksquare$

**Cuatro límites honestos que ninguno de los tres teoremas cierra:**

1. **Acotación casi segura.** El primer teorema la localiza en la estabilidad rápida uniforme en $K$; el segundo la asume. El
   escape lineal del caso canónico ($R=2$, Observación 7) es comportamiento real del
   iterado que ningún *tracking* rescata: ahí no hay EDO lenta que rastrear, porque la
   capa rápida ni siquiera es acotada. El *tracking* empieza donde la estabilidad rápida ya funciona.
2. **Convergencia casi segura con pasos constantes.** El primer teorema da *tracking* en
   horizontes finitos y contención del límite, no convergencia de $\theta_k$ a un punto:
   con pasos constantes el iterado genéricamente orbita el atractor con error residual
   $O(\eta_s/\eta)$. Convergencia exacta exige el segundo teorema (pasos decrecientes) o
   una función de Lyapunov de la EDO con control del error, que da
   $\limsup_k\mathrm{dist}(\theta_k,A)\le C(\eta_s/\eta)$ —valioso en el caso LQ/rama
   saciada, donde $\bar g$ es un gradiente—.
3. **La bola abierta de la Observación 8 y el Teorema 1 en dimensión general** no cambian:
   es la misma falta de maquinaria espectral (autovalores complejos / Routh-Hurwitz
   general) que la tabla de verificación ya declara (§6.4), sin relación con el puente
   discreto→EDO.
4. **Mecanización.** El núcleo cuantitativo de los Pasos (i) y (iii) —la recurrencia
   contractiva con fuente que produce el término $O(\eta_s/\eta)$, y su análogo de
   Gronwall discreto, ensamblados además en la forma exponencial $e^{L\bar gT}$ que el
   Teorema enuncia— está mecanizado en Coq, ambos toolchains (§6.4), y con él la mitad
   Lipschitz del Paso (ii): que $\rho_k$ está acotado por $L_{g,x}\delta_k$ es la
   definición misma de Lipschitz aplicada en dos puntos, combinada con la cota ya
   uniforme en $k$ que el Paso (i) entrega gratis. La otra mitad del Paso (ii) —el truncamiento
   de Euler, $\tau_k=O(\eta_s^2)$— **también está mecanizada**, y sin Taylor: la cota se
   deriva de la Lipschitz uniforme que el Paso (i) ya entrega, comparando la trayectoria
   contra la parábola de la cota en vez de expandirla, de modo que **no** pide $\bar g$
   derivable —el archivo lleva adentro un campo Lipschitz no derivable como testigo—.
   Con eso la constante $M_2$ deja de ser una hipótesis independiente y la composición se
   ejecuta entera (⊢, §6.4).

Un quinto hueco, sin cambios, ya recogido con su prescripción completa en §5 (ítem 1(c):
el coeficiente cúbico en el cruce de Hopf $\min\Re\lambda=0$) — no se repite aquí. Una
salvedad más, sin entrada propia en §5: la tricotomía de Poincaré–Bendixson
(Proposición 13) exige equilibrios **aislados**; si los estacionarios forman un continuo,
el conjunto $\omega$-límite puede ser ese mismo continuo, un caso lateral que la
Proposición 13 declara explícitamente sin cubrir (Apéndice L).

---

<!-- id: a20a2fa1-70df-43b7-aec8-572ce725d760 -->
### K.15 Lema 2 (regularidad y sensibilidad del equilibrio)

*Demostración.* (i) Sea $G(x,\theta) := x - F(x;\theta)$, de clase $C^1$, con
$G(x^*(\theta),\theta) = 0$. Como $\rho(D_xF) < 1$ en el equilibrio, $1$ no es autovalor
de $D_xF$ y $D_xG = I - D_xF$ es invertible; el teorema de la función implícita da una
rama $C^1$ de puntos fijos, que es la rama $x^*$ de la estabilidad rápida local (bajo la estabilidad rápida global, la única). Derivando la
identidad $x^*(\theta) = F(x^*(\theta);\theta)$: $D_\theta x^* = D_xF\,D_\theta x^* + D_\theta F$, y se despeja. (ii) Regla de la cadena sobre $\bar g_X(\theta) = \nabla_{\theta_X}\mathcal{F}_X(x^*(\theta);\theta_X)$, que es $C^1$ por composición de
$C^1$. $\blacksquare$

<!-- id: 3af5025d-cb34-470a-8c02-7865c5e7707d -->
### K.16 Proposición 6 (primer orden: necesario, no suficiente)

*Demostración.* (i) Condición necesaria de primer orden de cada mínimo local, jugador
por jugador. (ii) Condición suficiente de segundo orden, jugador por jugador. (iii)
Regla de la cadena sobre $\bar{\mathcal{F}}_X$. $\blacksquare$

<!-- id: 193c6605-a79a-43e3-a0dc-3ebcc5c8581f -->
### K.17 Teorema 1 (estabilidad local del juego lento)

*Demostración.* Sea $M := -J$ (aviso de homónimo local: esta $M$ vive sólo en esta
demostración y no es la $A$ antisimétrica de la Proposición 7 sobre este mismo $J$ — se
usa una letra distinta aquí a propósito para no colisionar con ella) y
$\delta\theta := \theta - \theta^*$. Como
$\bar g \in C^1$ (Lema 2) y $\bar g(\theta^*) = 0$, la EDO se escribe
$\dot{\delta\theta} = M\,\delta\theta + r(\delta\theta)$ con
$\|r(\delta\theta)\| = o(\|\delta\theta\|)$.
(i) $M$ es Hurwitz: $\max\mathrm{Re}\,\mathrm{spec}(M) = -\kappa_0 < 0$, y por la forma
de Jordan $\|e^{Mt}\| \le C(1+t^{n})e^{-\kappa_0 t} \le C' e^{-\kappa_1 t}$ para
cualquier $0 < \kappa_1 < \kappa_0$. Defínase
$$P := \int_0^{\infty} e^{M^{\top}t} e^{Mt}\,dt,$$
convergente por esa cota, simétrica, y definida positiva
($z^{\top}Pz = \int_0^\infty \|e^{Mt}z\|^2\,dt > 0$ si $z \neq 0$, porque $e^{Mt}$ es
invertible). Integrando la identidad $\tfrac{d}{dt}\big(e^{M^{\top}t}e^{Mt}\big) = M^{\top}e^{M^{\top}t}e^{Mt} + e^{M^{\top}t}e^{Mt}M$ entre $0$ e $\infty$ queda la
ecuación de Lyapunov $M^{\top}P + PM = -I$. Con $V(\delta\theta) := \delta\theta^{\top}P\,\delta\theta$:
$$\dot V = \delta\theta^{\top}\big(M^{\top}P + PM\big)\delta\theta
+ 2\,\delta\theta^{\top}P\,r(\delta\theta)
= -\|\delta\theta\|^2 + o\big(\|\delta\theta\|^2\big) \le -\tfrac12\|\delta\theta\|^2$$
en un entorno de $0$. Como $\lambda_{\min}(P)\|\delta\theta\|^2 \le V \le \lambda_{\max}(P)\|\delta\theta\|^2$, se sigue $\dot V \le -V/(2\lambda_{\max}(P))$,
luego $V(t) \le V(0)\,e^{-t/(2\lambda_{\max}(P))}$, y la estabilidad exponencial con
$\kappa = 1/(4\lambda_{\max}(P))$ y $c = \sqrt{\lambda_{\max}(P)/\lambda_{\min}(P)}$.
(ii) Es el teorema de inestabilidad del método indirecto de Lyapunov: si la
linealización $M = -J$ tiene un autovalor con parte real positiva, el equilibrio del
sistema no lineal es inestable (paso importado: Khalil, 2002, cap. 4).
(iii) El par $x_{t+1} = x_t \mp x_t^3$ de §4.3, leído como flujo, da los dos desenlaces
con la misma linealización. $\blacksquare$

<!-- id: 2c887a74-448a-4a21-82de-fe0dbca13948 -->
### K.18 Proposición 7 (descomposición y cotas de Bendixson)

*Demostración.* (i) Sea $Jz = \lambda z$ con $z \in \mathbb{C}^m$, $\|z\| = 1$. Entonces
$\lambda = z^*Jz = z^*S_Jz + z^*Az$. Como $S_J$ es real simétrica (hermítica), $z^*S_Jz$ es
real y pertenece a $[\lambda_{\min}(S_J), \lambda_{\max}(S_J)]$ (cociente de Rayleigh). Como
$A$ es real antisimétrica, $(z^*Az)^* = z^*A^{\top}z = -z^*Az$: $z^*Az$ es imaginario
puro, con $|z^*Az| \le \|A\|_2$. Luego $\mathrm{Re}\,\lambda = z^*S_Jz$ y
$\mathrm{Im}\,\lambda = \mathrm{Im}(z^*Az)$, con las dos cotas. (ii) De (i),
$\mathrm{Re}\,\lambda \ge \lambda_{\min}(S_J) > 0$. (iii) Simétrica real implica espectro
real; el recíproco es el contrapositivo de (i). (iv) $\mathrm{tr}(A) = 0$ y
$\mathrm{tr}(J) = \sum_\lambda \mathrm{Re}\,\lambda$ por ser $J$ real; si la suma es
negativa, algún sumando lo es. $\blacksquare$

<!-- id: 70d1bb32-249e-4183-811c-a8a143daad99 -->
### K.19 Proposición 9 (persecución–evasión de reglas, forma cerrada)

*Demostración.* (i) La Proposición 3 con $(a, c) = (\alpha_{\text{fast}}, \beta_{\text{fast}})$: el mapa afín con
$\rho(M) = \sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|} < 1$ tiene un único punto fijo globalmente exponencialmente
estable. Para la EDO $\dot x = (M - I)x + \theta$: si $\alpha_{\text{fast}}\beta_{\text{fast}} \ge 0$ los autovalores son
$\pm\sqrt{\alpha_{\text{fast}}\beta_{\text{fast}}} - 1 < 0$; si $\alpha_{\text{fast}}\beta_{\text{fast}} < 0$ son $-1 \pm i\sqrt{-\alpha_{\text{fast}}\beta_{\text{fast}}}$, de parte real
$-1$; en ambos casos el sistema lineal es globalmente asintóticamente estable. El punto
fijo se resuelve del sistema $2\times 2$.
(ii) $\partial_{\theta_P}\mathcal{F}_P = x_P^{+} - x_E$, y en el equilibrio
$x_P^{+} = x_P^*$; igual para $E$. Sustituyendo las fórmulas de (i):
$\bar g_P = [(1-\beta_{\text{fast}})\theta_P + (\alpha_{\text{fast}}-1)\theta_E]/\Delta_{\text{fast}}$ y
$\bar g_E = [(1+\beta_{\text{fast}})\theta_P + (1+\alpha_{\text{fast}})\theta_E]/\Delta_{\text{fast}}$. El determinante:
$(1-\beta_{\text{fast}})(1+\alpha_{\text{fast}}) + (1-\alpha_{\text{fast}})(1+\beta_{\text{fast}}) = 2(1 - \alpha_{\text{fast}}\beta_{\text{fast}}) = 2\Delta_{\text{fast}}$, luego $\det J = 2/\Delta_{\text{fast}}$. Como
$\det J \neq 0$, $\theta^* = 0$ es el único cero de $\bar g$, y allí $x^* = 0$.
(iii) Inmediato de las formas cuadráticas.
(iv) Para $2\times2$ real con $\det > 0$: si los autovalores son complejos conjugados,
$\mathrm{Re}\,\lambda = \mathrm{tr}/2$; si son reales, tienen el mismo signo (producto
positivo) que es el de la traza. Convergencia: Teorema 1(i) aplicado a un campo
exactamente lineal ($r \equiv 0$), de donde la estabilidad es global. Ciclo: con
$\mathrm{tr} = 0$ y $\det = 2/\Delta_{\text{fast}} > 0$, $\mathrm{spec}(J) = \{\pm i\omega\}$,
$\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$; una matriz real $2\times2$ con autovalores $\pm i\omega$ es
conjugada, sobre $\mathbb{R}$, a la rotación $\omega\binom{0\ -1}{1\ \ 0}$, de modo que
$e^{-Jt}$ es una rotación en coordenadas adecuadas y toda órbita es una elipse de
período $2\pi/\omega$. Escape: $-J$ es positivo-estable, luego el flujo invertido en el
tiempo es exponencialmente estable, $\|e^{Jt}\| \le Ce^{-\kappa t}$; luego
$\|\theta_0\| = \|e^{Jt}e^{-Jt}\theta_0\| \le Ce^{-\kappa t}\|e^{-Jt}\theta_0\|$, es
decir $\|e^{-Jt}\theta_0\| \ge \|\theta_0\|\,e^{\kappa t}/C \to \infty$ para
$\theta_0 \neq 0$.
(v) Cálculo directo de $S_J$ y $A$; $\mathrm{tr}(S_J) = \mathrm{tr}(J) = (2+\alpha_{\text{fast}}-\beta_{\text{fast}})/\Delta_{\text{fast}}$ se
anula exactamente en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$.
(vi) Sustituyendo $x_E^*(\theta)$ en $x_P^+ := \alpha_{\text{fast}}x_E+\theta_P$:
$\alpha_{\text{fast}}x_E^*(\theta)+\theta_P = [\alpha_{\text{fast}}\beta_{\text{fast}}\theta_P+\alpha_{\text{fast}}\theta_E+\Delta_{\text{fast}}\theta_P]/\Delta_{\text{fast}} = [(\alpha_{\text{fast}}\beta_{\text{fast}}+\Delta_{\text{fast}})\theta_P+\alpha_{\text{fast}}\theta_E]/\Delta_{\text{fast}} = [\theta_P+\alpha_{\text{fast}}\theta_E]/\Delta_{\text{fast}} = x_P^*(\theta)$ (usando
$\alpha_{\text{fast}}\beta_{\text{fast}}+\Delta_{\text{fast}}=1$), como identidad en $\theta$, no sólo en $\theta^*$; luego
$\bar{\mathcal{F}}_P(\theta) = \tfrac12(x_P^*(\theta)-x_E^*(\theta))^2 = \tfrac12\,\bar g_P(\theta)^2$ idénticamente, y simétricamente para $E$. Como $\bar g_P$ es
lineal en $\theta_P$ con coeficiente $J_{PP}$,
$\partial_{\theta_P}\bar{\mathcal{F}}_P = \bar g_P\cdot J_{PP}$ y
$\partial^2_{\theta_P}\bar{\mathcal{F}}_P = J_{PP}^2 + \bar g_P\cdot 0 = J_{PP}^2$
(constante en $\theta$); análogo para $E$. Como $\bar{\mathcal{F}}_P\ge 0$ con único cero
en $\bar g_P=0$, y $\det J\neq 0$ da $\theta^*=0$ como único cero simultáneo, $\theta^*=0$
es el mínimo global de ambos; es *estricto* en cada variable propia exactamente cuando
$J_{PP}\neq0$ y $J_{EE}\neq0$, es decir $\beta_{\text{fast}}\neq1$ y $\alpha_{\text{fast}}\neq-1$. $\blacksquare$

<!-- id: 3517542d-b848-4e63-bd7f-6c4f97743605 -->
### K.20 Corolario 2 (las escalas se acoplan, versión LQ exacta)

*Demostración.* Si $\alpha_{\text{fast}}\beta_{\text{fast}}\ge0$, $\rho^2=\alpha_{\text{fast}}\beta_{\text{fast}}$ y $\Delta_{\text{fast}}=1-\rho^2$; si $\alpha_{\text{fast}}\beta_{\text{fast}}<0$,
$\rho^2=-\alpha_{\text{fast}}\beta_{\text{fast}}$ y $\Delta_{\text{fast}}=1+\rho^2$; en ambos casos $\Delta_{\text{fast}}=1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2$.
Sustituyendo en $\omega^2=2/\Delta_{\text{fast}}$ (Proposición 9(iv)) da la identidad
$\omega^2(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2)=2$. La rama $\alpha_{\text{fast}}\beta_{\text{fast}}>0$ exige $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ y
$|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$; con $\beta_{\text{fast}}=\alpha_{\text{fast}}+2$, $\alpha_{\text{fast}}>0$: $\alpha_{\text{fast}}(\alpha_{\text{fast}}+2)<1 \iff \alpha_{\text{fast}}<\sqrt2-1$, rango no
vacío. $\blacksquare$

<!-- id: ee340c73-882a-4497-ad5c-3c243d6c3817 -->
### K.21 Observación 6 (no-identificabilidad de $A$ a reglas quietas)

*Demostración.* $\tilde F(x;\theta_0)=F(x;\theta_0)+K\cdot0=F(x;\theta_0)$; derivando,
$D_\theta\tilde F(\theta_0)=D_\theta F(\theta_0)+K$, y sustituyendo en la fórmula del
Lema 2(i) para $D_\theta x^*$ da $D_\theta\tilde x^*(\theta_0)=(I-D_xF)^{-1}(D_\theta F+K)$;
$K$ libre cubre $\mathbb{R}^{n\times m}$ entero. $\blacksquare$

<!-- id: d0982bd4-0a3a-4a5e-b418-f8e2c6936981 -->
### K.22 Proposición 10 (test de dos niveles para la sensibilidad de reglas)

*Demostración.* TVM coordenada a coordenada, igual que la Proposición 2 (Apéndice G.5) un
piso más abajo, sustituyendo $(v,u)$ por $(\theta_l,x^*)$; la fórmula de $\Sigma$ y la
cancelación de $H$ son la Proposición 11(i). $\blacksquare$

<!-- id: a70017fb-2606-492f-b10f-d177f67889bc -->
### K.23 Observación 7 (criterio exacto de la estabilidad rápida para $R=2$)

*Demostración.* Con claves fijas $C_\pm=\pm1$ y virtudes $V_+,V_-\in\mathbb{R}$
(Definición 1, $R=2$ regiones), $b(p)=\frac{V_++V_-}{2}+\frac{V_+-V_-}{2}\tanh(p/T)$, así
que $db/dp=\frac{V_+-V_-}{2T}(1-\tanh^2(p/T))$. Como $1-\tanh^2(\cdot)\ge0$ con igualdad
sólo en $p\to\pm\infty$, $db/dp$ tiene signo constante —el de $V_+-V_-$— para todo $p$
finito: $b$ es estrictamente monótona salvo en el caso degenerado $V_+=V_-$. Un punto
fijo de $F(p)=p+\eta b(p)$ exige $b(p^*)=0$, i.e. $\tanh(p^*/T)=\kappa:=-(V_++V_-)/(V_+-V_-)$,
soluble con $p^*$ finito syss $|V_++V_-|<|V_+-V_-|$; por la monotonicidad estricta, ese
$p^*$ es único cuando existe. Ahí, $F'(p^*)=1+\eta\frac{V_+-V_-}{2T}(1-\kappa^2)$, de
signo igual al de $V_+-V_-$: si $V_+>V_-$, $F'(p^*)>1$ para todo $\eta,T>0$ (repulsor,
sin excepción); si $V_+<V_-$, $F'(p^*)=1-\eta s$ con $s:=\frac{|V_+-V_-|}{2T}(1-\kappa^2)>0$,
y $|F'(p^*)|<1 \iff 0<\eta<2/s$ (atractor, para $\eta$ suficientemente pequeño). En el
caso $V_+=1,V_-=-1$ (Apéndice C, denoiser de difusión), $p^*=0$ y $F'(0)=1+\eta/T>1$
para todo $\eta,T>0$: la estabilidad rápida no sólo carece de prueba en la única instancia resuelta en
forma cerrada — es falsa ahí. Verificado en Coq (el
caso $V_\pm=\pm1$; la dicotomía completa), 0 *admits*.
$\blacksquare$

<!-- id: 258ae7cb-2e5f-4234-8f88-4433c08796c7 -->
### K.24 Proposición 8 (independencia de las dos Reina Roja)

*Demostración.* Formalizada en Coq (0 *admits*), con testigos explícitos dentro del caso LQ ya
resuelto (Proposición 9). **RR1 $\wedge\neg$RR2**: $\alpha_{\text{fast}}=0,\beta_{\text{fast}}=3/2$ da $\gamma=\beta_{\text{fast}}=1.5>1$
(RR1) pero $\mathrm{tr}\,J=0.5>0$, $J$ positivo-estable ($\neg$RR2). **RR2
$\wedge\neg$RR1**: $\alpha_{\text{fast}}=-1.1,\beta_{\text{fast}}=0.9$ da $\mathrm{tr}\,J=0$ con discriminante negativo
(espectro complejo puro, RR2) pero $\gamma=\beta_{\text{fast}}=0.9\le1$ ($\neg$RR1). Ambas instancias
viven en el mismo caso cerrado (Proposición 9), sin apelar a la libertad de parámetros
entre capas de modelado (Observación 14) que un argumento de existencia más débil
necesitaría. RR1 y RR2 comparten sólo el nombre y la metáfora de Van Valen (1973): nunca
colapsan a la misma condición ni una implica la otra.
$\blacksquare$

<!-- id: be5afed9-e375-4076-ad48-dbcae4bac90e -->
### K.25 Observación 9 (estabilidad local, covarianza negativa)

*Demostración.* En un punto fijo, $F(p)=p+\eta b(p)$ tiene $F'(p^*)=1+\eta b'(p^*)$; por
la identidad de fluctuación-disipación, $b'(p^*)=\mathrm{Cov}_{w(p^*)}(V,C)/T$.
Estabilidad local exige $|F'(p^*)|<1$, i.e.
$-2<\eta\,\mathrm{Cov}_{w(p^*)}(V,C)/T<0$; con $\mathrm{Cov}_{w(p^*)}(V,C)<0$ fijo, esto
equivale exactamente a $0<\eta<-2T/\mathrm{Cov}_{w(p^*)}(V,C)$ (cota bien definida y
positiva, pues el denominador es negativo). En $R=2$, $C_\pm=\pm1$, evaluando en el
punto simétrico $p^*=0$ ($w_+=w_-=1/2$): $\mathrm{Cov}_w(V,C)=(V_+-V_-)/2$, recuperando
exactamente $V_+<V_-$ de Observación 7. $\blacksquare$

---

## Apéndice L. El bivector: de la valencia al juego de reglas

*(Cambio de vocabulario —álgebra geométrica de Clifford— y resultados sobre él.)*

Dos direcciones de trabajo futuro se cierran
aquí, parcialmente: la valencia se generaliza a un multivector (L.1) y su parte de grado
2 —el "conflicto" que el escalar descarta— resulta ser, en el Jacobiano del juego lento de
reglas de Apéndice K.8, exactamente la parte antisimétrica $A$ (L.2); en el límite de autómata
celular de la Proposición 1 ese mismo grado está cuantizado —nulo en el acierto, unitario
en cualquier error— (L.3). Nada de esto es
una capa nueva del argumento central: es una construcción algebraica que muestra que dos
objetos ya presentes en el cuerpo del texto —la
cuña de Clifford y la parte antisimétrica de Bendixson— son, salvo isomorfismo, el mismo.

<!-- id: 470ae95c-cdc6-4dee-a2f7-73c4d48f2962 -->
### L.1 La valencia multivector

<!-- id: 1b6d96db-1fce-4b8d-adfd-1c2f1c2734dd -->
> **Definición 10 (valencia multivector).** Sea $\mathrm{Cl}(d,0)$ el álgebra de Clifford
> real generada por una base ortonormal $\varepsilon_1,\dots,\varepsilon_d$ de
> $\mathbb{R}^d$ ($\varepsilon_i\varepsilon_j+\varepsilon_j\varepsilon_i=2\delta_{ij}$), y
> sean $N, C_i\in\mathbb{R}^d\subset\mathrm{Cl}(d,0)$ la necesidad y las condiciones de la
> Definición 1, vistas como vectores (grado 1). El producto geométrico
> $N C_i = \langle NC_i\rangle_0 + \langle NC_i\rangle_2$ descompone en un escalar (grado
> 0) y un bivector (grado 2, $N\wedge C_i := \langle NC_i\rangle_2 = \tfrac12(NC_i-C_iN)$).
> La **valencia multivector** es
> $$\alpha_i^{\mathrm{mv}} := N\,C_i = \langle N,C_i\rangle + N\wedge C_i.$$
> La valencia escalar de la Definición 1 es la proyección de grado 0,
> $\alpha_i=\langle\alpha_i^{\mathrm{mv}}\rangle_0$; el sumando $N\wedge C_i$ —el
> **conflicto**— no interviene en la conducta $b$ de la Definición 1, que sólo consume
> $\alpha_i$.

(Ver Apéndice A — tabla de símbolos — para la distinción entre $\mathrm{Cl}(d,0)$, $\mathrm{Cl}(m,0)$, $B_{\text{val}}$, $B_{\text{game}}$ y $B_{\text{Lewin}}$.)

La Definición 10 por sí sola es cierta pero trivial —re-etiqueta el producto interno—; lo
que aporta esta sección es qué le pasa
a $N\wedge C_i$ en los dos límites que el paper ya trabaja: el juego lento de reglas
(Apéndice K.8) y el autómata celular (Proposición 1).

<!-- id: 4764bcb5-6313-49fe-8d8e-7205c2aed010 -->
### L.2 El bivector es la parte antisimétrica del Jacobiano del juego

**De qué depende esta subsección.** A diferencia del resto del Apéndice L —que ningún
resultado del cuerpo requiere—, la lectura rotacional de la Reina Roja que se construye acá
descansa sobre el juego lento de reglas del Apéndice K: es el Jacobiano de **ese** juego el
que se descompone, de modo que si K cayera, esta subsección caería con él. L.3 y L.4, en
cambio, no dependen de K más allá de la Definición 10.

<!-- id: af2214e8-c4b4-404a-845c-4f97227bc3c0 -->
> **Lema 3 (bivectores y matrices antisimétricas; construcción estándar, Doran y Lasenby,
> 2003).** Sea $\Lambda^2(\mathbb{R}^m)\subset \mathrm{Cl}(m,0)$ el espacio de bivectores sobre una base ortonormal $e_1,\dots,e_m$, y
> $\mathfrak{so}(m)$ el espacio de matrices reales antisimétricas $m\times m$. El mapa
> lineal $\iota:\Lambda^2(\mathbb{R}^m)\to\mathfrak{so}(m)$ dado en la base
> $\{e_i\wedge e_j\}_{i<j}$ por $\iota(e_i\wedge e_j) := E_{ij}-E_{ji}$ ($E_{ij}$ la matriz
> elemental) es un isomorfismo lineal, y para todo bivector $B=\sum_{i<j}b_{ij}\,e_ie_j$ y
> todo vector $v=\sum_k v_k e_k$,
> $$\iota(B)\,v \;=\; \tfrac12\big(Bv-vB\big),$$
> el **producto conmutador** de $B$ con $v$ en $\mathrm{Cl}(m,0)$ (que es, él mismo, un
> vector: la parte de grado 3 se cancela exactamente, no sólo en norma).
>
> *Demostración.* Por linealidad basta el caso $B=e_ie_j$ ($i<j$ fijos). Si
> $k\notin\{i,j\}$: $e_ie_je_k=e_ke_ie_j$ (cada uno de los dos intercambios
> $e_j\leftrightarrow e_k$ y $e_i\leftrightarrow e_k$ aporta un signo $-1$, y el producto
> de ambos es $+1$), y $e_ke_ie_j$ ya está en esa forma; luego $Be_k=e_ke_ie_j=e_kB$: el
> conmutador se anula en $e_k$. Si $k=i$: $Be_i=e_ie_je_i=-e_j$ (pues $e_je_i=-e_ie_j$ y
> $e_i^2=1$) y $e_iB=e_ie_ie_j=e_j$; el conmutador es $-2e_j$. Si $k=j$:
> $Be_j=e_ie_je_j=e_i$ y $e_jB=e_je_ie_j=-e_ie_je_j=-e_i$; el conmutador es $2e_i$. En
> suma, para $v=v_ie_i+v_je_j+\sum_{k\neq i,j}v_ke_k$, $\tfrac12(Bv-vB)=v_je_i-v_ie_j$
> —los términos $k\notin\{i,j\}$ se cancelan idénticamente—, que es exactamente la acción
> de la matriz $E_{ij}-E_{ji}$ sobre $v$. Por linealidad, la identidad vale para todo $B$;
> $\iota$ es lineal entre espacios de la misma dimensión $\binom{m}{2}$ y su núcleo es
> trivial por el cálculo anterior aplicado a cada elemento de base, luego es un
> isomorfismo. $\blacksquare$

<!-- id: 94515021-7317-489f-bbd1-74fcf3ff9438 -->
> **Corolario 3 (el bivector de la Reina Roja rotacional).** Sea $J=S_J+A$ la descomposición
> de Bendixson del Jacobiano del juego (Proposición 7), con $\Theta\cong\mathbb{R}^m$.
> Existe un único bivector $B_A:=\sum_{i<j}A_{ij}\,e_ie_j\in\Lambda^2(\Theta)$ tal que
> $A=\iota(B_A)$ (Lema 3); en particular $A\neq0 \iff B_A\neq0$: la parte
> "rotacional/adversarial" de la Proposición 7 **es**, salvo el isomorfismo del Lema 3, un
> bivector de Clifford, no sólo una analogía con él.
>
> La relación con el régimen de la Definición 9 es una **implicación, no una equivalencia**:
> si $\theta^*$ está en régimen Reina Roja rotacional, entonces $J$ tiene un autovalor no
> real —no es positivo-estable, y todo autovalor con $\mathrm{Re}\,\lambda\le0$ tiene
> $\mathrm{Im}\,\lambda\neq0$—, luego $J$ no es simétrica y $B_A\neq0$. El recíproco es
> **falso**: con $m=4$ y
> $$J=\begin{pmatrix}-1&-\omega\\ \omega&-1\end{pmatrix}\oplus\mathrm{diag}(-2,\,3),
>   \qquad \omega\neq0,$$
> el espectro es $\{-1\pm i\omega,\,-2,\,3\}$ y $B_A\neq0$, pero el autovalor $-2$ tiene
> $\mathrm{Re}\le0$ e $\mathrm{Im}=0$, de modo que la Definición 9 **no** se cumple. El
> diagnóstico invariante de rotación es el espectral de la Definición 9; $B_A\neq0$ es
> necesario y no suficiente. En el caso lineal-cuadrático (Proposición 9(v), $m=2$, base
> $e_1=e_{\theta_P}$, $e_2=e_{\theta_E}$),
> $$B_A = -\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\,e_1e_2, \qquad A=0 \iff \beta_{\text{fast}}-\alpha_{\text{fast}}=-2,$$
> un punto **interior** del régimen convergente (Proposición 9(iv): $\beta_{\text{fast}}-\alpha_{\text{fast}}<2$), no el
> umbral $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ que separa convergencia de ciclo/escape —ahí, al contrario,
> $A\neq0$ y $\|A\|_2=2/\Delta_{\text{fast}}$ (Proposición 9(v))—.
>
> *Demostración.* Existencia y unicidad de $B_A$: el Lema 3 da un isomorfismo lineal entre
> $\Lambda^2(\Theta)$ y $\mathfrak{so}(m)$, y $A\in\mathfrak{so}(m)$ por la Proposición 7;
> tómese $B_A:=\iota^{-1}(A)$. Caso LQ: de la Proposición 9(v),
> $A=\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\begin{pmatrix}0&-1\\1&0\end{pmatrix}$, y del Lema 3 con $i=1,j=2$,
> $\iota(e_1e_2)=E_{12}-E_{21}=\begin{pmatrix}0&1\\-1&0\end{pmatrix}$; luego
> $A=-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\,\iota(e_1e_2)=\iota\big(-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2\big)$, y por
> la inyectividad de $\iota$, $B_A=-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2$. $\blacksquare$

<!-- id: 6ce8a7df-d279-4db5-b3cf-83ab7ade122b -->
> **Proposición 11 (el bivector de la Reina Roja es retroalimentación pura).** Bajo la estabilidad rápida,
> con $\mathcal{F}_X\in C^2$: sea $H:=\mathrm{blockdiag}\big(\nabla^2_{\theta_P\theta_P} \mathcal{F}_P,\ \nabla^2_{\theta_E\theta_E}\mathcal{F}_E\big)$ (simétrica, por bloques
> diagonales cada uno Hessiano) y $G$ la matriz apilada de bloques
> $\nabla^2_{\theta_X x}\mathcal{F}_X$; con $\Sigma:=G\,D_\theta x^*(\theta)$ (Lema 2(i))
> ($\Sigma$: el efecto indirecto que cada jugador siente a través del reajuste del
> equilibrio rápido, no de su propio Hessiano), el Lema 2(ii) da $J=H+\Sigma$. (sobre el homónimo $H$, ver Apéndice A) Entonces:
> **(i)** $A=\tfrac12(\Sigma-\Sigma^\top)$: $H$ no aporta nada a la parte antisimétrica.
> En particular, si $D_\theta x^*(\theta^*)=0$, $J=H$ es simétrico, el espectro es real
> (Proposición 7(iii)), y el régimen Reina Roja de la Definición 9 es **imposible** —sin
> sensibilidad del equilibrio rápido a las reglas, Nash miope estricto (Proposición 6(ii))
> y estabilidad dinámica coinciden exactamente.
> **(ii)** $|\mathrm{Im}\,\lambda|\le\|A\|_2\le\|\Sigma\|_2\le\|G\|_2\|D_\theta F\|_2\,/\, \sigma_{\min}(I-D_xF)$ para todo $\lambda\in\mathrm{spec}(J)$; si $D_xF$ es normal,
> $\sigma_{\min}(I-D_xF)\ge1-\rho(D_xF)$, y la cota diverge exactamente cuando la capa
> rápida se acerca a su propio borde $\rho\to1$ (Proposición 4): la velocidad de rotación
> del juego lento de reglas está acotada por el margen de contracción inverso de la capa
> rápida.
> **(iii)** $\lambda_{\min}(H) > \|\Sigma\|_2 \;\Rightarrow\; S_J\succ0 \;\Rightarrow\; \theta^*$ estable (Proposición 7(ii), Teorema 1(i)): un certificado de estabilidad
> computable directamente desde los mismos ingredientes que ya evalúa el Lema 2, sin
> necesidad de diagonalizar $J$.
>
> *Demostración.* (i) $H=H^\top$ por construcción (cada bloque diagonal es un Hessiano
> simétrico; los bloques fuera de la diagonal de $H$ son cero), luego
> $\tfrac12(J-J^\top)=\tfrac12(H+\Sigma-H^\top-\Sigma^\top)=\tfrac12(\Sigma-\Sigma^\top)$.
> Si $\Sigma=0$, $A=0$ y por la Proposición 7(iii) el espectro es real. (ii) Submultiplicatividad
> de la norma de operador sobre $\Sigma=G\,(I-D_xF)^{-1}D_\theta F$ y la cota estándar
> $\|(I-D_xF)^{-1}\|_2=1/\sigma_{\min}(I-D_xF)$; si $D_xF$ es normal,
> $\sigma_{\min}(I-D_xF)=\min_i|1-\lambda_i(D_xF)|\ge1-\max_i|\lambda_i(D_xF)|=1-\rho(D_xF)$
> por la desigualdad triangular inversa. (iii) Por Weyl,
> $\lambda_{\min}(S_J)=\lambda_{\min}(H+\tfrac12(\Sigma+\Sigma^\top))\ge\lambda_{\min}(H)- \|\Sigma\|_2$; si esto es $>0$, $S_J\succ0$ y se aplica la Proposición 7(ii). $\blacksquare$
>
> **Verificación LQ.** Con $\mathcal{F}_P,\mathcal{F}_E$ de la Proposición 9, $H=I$ y
> $G=\begin{pmatrix}0&\alpha_{\text{fast}}-1\\1+\beta_{\text{fast}}&0\end{pmatrix}$; $H+G\,D_\theta x^*$ reproduce la $J$ de
> la Proposición 9(ii) entrada por entrada, y $\tfrac12(\Sigma-\Sigma^\top)$ da exactamente
> $A_{12}=-(2+\beta_{\text{fast}}-\alpha_{\text{fast}})/2\Delta_{\text{fast}}$ de la Proposición 9(v).

<!-- id: be4dfbf1-86c1-4624-a84b-5ae31f88e44c -->
> **Proposición 12 (criterio exacto en $m=2$, en vocabulario de bivector).** Para $m=2$
> ($\Theta\cong\mathbb{R}^2$), con $J=S_J+A$ (Proposición 7) y $B_A=-A_{12}\,e_1e_2$
> (Corolario 3, $\|B_A\|=|A_{12}|$):
> $$\det J = \det S_J + \|B_A\|^2, \qquad \mathrm{tr}\,J=\mathrm{tr}\,S_J \text{ (ya Proposición 7(iv))};$$
> por tanto $\theta^*$ es exponencialmente estable $\iff \mathrm{tr}\,S_J>0$ y
> $\det S_J+\|B_A\|^2>0$. En particular: **(a)** la parte rotacional nunca desestabiliza a
> $m=2$ —a $S_J$ fijo, aumentar $\|B_A\|$ sólo aumenta $\det J$—, agudizando la Proposición
> 7(ii); **(b)** si $S_J$ es una silla ($\det S_J<0$) con $\mathrm{tr}\,S_J>0$, el acoplamiento
> **estabiliza** exactamente cuando $\|B_A\|>\sqrt{-\det S_J}$ (estabilización giroscópica);
> **(c)** el régimen Reina Roja rotacional (Definición 9) es exactamente
> $$\mathrm{tr}\,S_J\le0 \quad\text{y}\quad \|B_A\| > \tfrac12\big(\lambda_1(S_J)-\lambda_2(S_J)\big).$$
>
> *Demostración.* Con $S_J=\begin{pmatrix}s_1&s_2\\s_2&s_3\end{pmatrix}$ y
> $A=\begin{pmatrix}0&-\omega\\ \omega&0\end{pmatrix}$ ($\omega=A_{21}=-A_{12}$, luego
> $\|B_A\|=|\omega|$), $\det(S_J+A)=\det\begin{pmatrix}s_1&s_2-\omega\\s_2+\omega&s_3\end{pmatrix} =s_1s_3-(s_2-\omega)(s_2+\omega)=s_1s_3-s_2^2+\omega^2=\det S_J+\omega^2$. Para una matriz
> real $2\times2$, positivo-estable $\iff \mathrm{tr}>0 \wedge \det>0$ (Routh-Hurwitz en
> grado 2), lo que da el criterio combinado con $\mathrm{tr}\,J=\mathrm{tr}\,S_J$. (a)–(b)
> son lectura directa de $\det J=\det S_J+\omega^2$ creciente en $|\omega|$. (c) Espectro
> complejo $\iff (\mathrm{tr}\,J)^2<4\det J \iff (\mathrm{tr}\,S_J)^2-4\det S_J<4\omega^2$; como
> $S_J$ es simétrica, $(\mathrm{tr}\,S_J)^2-4\det S_J=(\lambda_1(S_J)-\lambda_2(S_J))^2$, y junto con
> $\mathrm{Re}\,\lambda\le0 \iff \mathrm{tr}\,S_J\le0$ (Proposición 7(iv)) da la condición. $\blacksquare$
>
> **Verificación LQ.** $\det S_J+A_{12}^2 = \big[(1-\beta_{\text{fast}})(1+\alpha_{\text{fast}})-\tfrac{(\alpha_{\text{fast}}+\beta_{\text{fast}})^2}{4} +\tfrac{(2+\beta_{\text{fast}}-\alpha_{\text{fast}})^2}{4}\big]/\Delta_{\text{fast}}^2$; usando $(2+\beta_{\text{fast}}-\alpha_{\text{fast}})^2-(\alpha_{\text{fast}}+\beta_{\text{fast}})^2=4(1+\beta_{\text{fast}})(1-\alpha_{\text{fast}})$,
> el corchete colapsa a $2\Delta_{\text{fast}}$, dando $2/\Delta_{\text{fast}}=\det J$: coincide exactamente con la Proposición
> 7(ii). Esto muestra, en vocabulario de bivector, por qué la Proposición 9 sólo escapa por
> $\mathrm{tr}\,S_J=0$ (la parte adversarial nunca es la causa) y da a la Definición 9 una
> caracterización cerrada que cubre todo el caso LQ.

<!-- id: 10b692c4-9263-4ea6-a089-a0434c30ee46 -->
> **Corolario 4 (árbol de decisión completo a $m=2$).** Con $\omega:=\|B_A\|$ y
> $(\mathrm{tr}\,S_J,\det S_J,\omega)$ de la Proposición 12, todo estacionario $\theta^*$ a
> $m=2$ cae en exactamente una rama:
> **(i)** $\det S_J+\omega^2<0$: espectro real de signos opuestos (silla) — inestable
> (Teorema 1(ii)), sin rotación, no es destino de aprendizaje;
> **(ii)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J>0$: atractor-fijo (Teorema 1(i)) — nodo si
> $\omega\le\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$, espiral si no;
> **(iii)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J<0$: repulsor, no destino — Reina Roja
> (Definición 9) exactamente cuando $\omega>\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$ (espiral
> saliente), escalada monótona sin rotación si no;
> **(iv)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J=0$: filo (Teorema 1(iii)) — centro lineal,
> **Reina Roja** (Definición 9) si $\omega>\sqrt{-\det S_J}=\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$
> (la igualdad vale porque $\mathrm{tr}\,S_J=0$ da $\lambda_2(S_J)=-\lambda_1(S_J)$), inconcluso
> para la EDO no lineal si no (decide la variedad central); ciclo exacto sólo en el caso
> estrictamente lineal (Proposición 9);
> **(v)** $\det S_J+\omega^2=0$: $0\in\mathrm{spec}(J)$, degenerado, inconcluso —incluye
> $\mathrm{tr}\,S_J=0=\det S_J+\omega^2$ simultáneo—.
> Las cinco ramas son mutuamente excluyentes y agotan $(\mathrm{tr}\,S_J,\det S_J,\omega)$: (i)
> y (v) parten según el signo de $\det S_J+\omega^2$; dentro de $\det S_J+\omega^2>0$, (ii)–(iv)
> parten según el signo de $\mathrm{tr}\,S_J$. Ensamblaje directo de la Proposición 12, el
> Teorema 1 y la Definición 9, sin insumos nuevos.
>
> *Demostración.* $\lambda_\pm=\tfrac12(\mathrm{tr}\,J\pm\sqrt{(\mathrm{tr}\,J)^2-4\det J})$
> con $\mathrm{tr}\,J=\mathrm{tr}\,S_J$, $\det J=\det S_J+\omega^2$ (Proposición 12);
> $(\mathrm{tr}\,J)^2-4\det J=(\mathrm{tr}\,S_J)^2-4\det S_J-4\omega^2 =(\lambda_1(S_J)-\lambda_2(S_J))^2-4\omega^2$ (pues $S_J$ es simétrica), que cambia de signo
> exactamente en $\omega=\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$; sustituyendo en cada rama de
> $\det J$ (positivo/negativo/nulo) y el signo de $\mathrm{tr}\,S_J$ da la lista. $\blacksquare$

<!-- id: 7b816721-32c2-4ac6-94dc-67faec17a4ed -->
> **Proposición 13 (a $m=2$, el caos acotado es imposible; Poincaré–Bendixson).** Para
> $m_P=m_E=1$ ($\theta\in\mathbb{R}^2$, el caso escalar de la Proposición 9), bajo la estabilidad rápida con
> $\mathcal{F}_X\in C^2$ (luego $\bar g\in C^1$, Lema 2(ii)), toda órbita acotada hacia
> adelante de la EDO lenta $\dot\theta=-\bar g(\theta)$ tiene, como conjunto
> $\omega$-límite —**si los estacionarios que caen en ese conjunto $\omega$-límite son
> aislados** (no "aislados en toda la región": un aislado local basta, porque el propio
> conjunto $\omega$-límite es compacto, y un conjunto compacto de puntos aislados es
> automáticamente finito ahí; es el caso genérico y el único cubierto por la forma clásica
> del teorema)—, un
> punto estacionario, una órbita periódica, o una conexión finita de esos estacionarios por
> órbitas homoclínicas/heteroclínicas. (Si los estacionarios **no** son aislados, el
> conjunto $\omega$-límite puede ser un continuo de puntos fijos en vez de una conexión
> finita; ese caso queda fuera de la tricotomía anterior, pero sigue sin admitir
> **sensibilidad exponencial** —ningún punto de un continuo de equilibrios la tiene—, así
> que no afecta la conclusión que sigue.) En particular, **el destino caos-acotado
> (Definición 6, $\Lambda>0$
> acotado) es imposible** para el juego lento de reglas escalar: ningún flujo autónomo
> $C^1$ en el plano sostiene sensibilidad exponencial dentro de un conjunto acotado —hace
> falta $m\ge3$—. El destino complejidad-marginal sobrevive sólo en la lectura degenerada
> del ciclo heteroclínico.
>
> *Demostración.* Aplicación directa del teorema de Poincaré–Bendixson a
> $\dot\theta=-\bar g(\theta)$ con $\bar g\in C^1(\mathbb{R}^2)$: resultado clásico de
> sistemas dinámicos planos —el conjunto $\omega$-límite de una órbita acotada de un flujo
> autónomo $C^1$ en $\mathbb{R}^2$ es un punto fijo, un ciclo, o una conexión de puntos
> fijos—, que excluye por construcción el comportamiento caótico acotado. $\blacksquare$
>
> La acotación hacia adelante es una **hipótesis**, no algo que esta Proposición
> establezca: no se produce aquí una región de atrapamiento (*trapping region*) para
> $\bar g$ que la garantice a priori. Esto no vacía la conclusión —el destino
> caos-acotado (Definición 6) está definido sólo para órbitas acotadas, así que la
> Proposición cubre exactamente el caso que necesita excluir—, pero deja explícito que
> "¿es la órbita acotada, para empezar?" sigue siendo una pregunta abierta caso por caso,
> no una consecuencia de $\bar g\in C^1$.
>
> Lectura vía el Hecho 5, con la misma cautela que en el Teorema 1: lo anterior es sobre la
> EDO, no directamente sobre el iterado; el Hecho 5 sólo garantiza convergencia a un
> conjunto invariante internamente encadenado-transitivo, y verificar que esa noción
> coincide con la tricotomía de Poincaré–Bendixson en el caso acotado queda, honestamente,
> sin hacer aquí.

<!-- id: 6eccdce2-387c-42bc-9aec-b4b8877872db -->
> **Proposición 14 (el bivector a dimensión general).** Sea $J=S_J+A$ (Proposición 7),
> $B_A=\iota^{-1}(A)\in\Lambda^2(\Theta)$ (Corolario 3), $\|B_A\|^2:=\sum_{i<j}A_{ij}^2 =\tfrac12\|A\|_F^2$. Entonces:
> **(i)** (todo $m$) $\mathrm{tr}\,J=\mathrm{tr}\,S_J$ (ya Proposición 7(iv)) y
> $e_2(J)=e_2(S_J)+\|B_A\|^2$, con $e_2$ la segunda función simétrica elemental de los
> autovalores (suma de menores principales $2\times2$): el bivector alimenta aditivamente
> el segundo invariante de $J$ a cualquier dimensión. A $m=2$, $e_2=\det$ y esto **es** la
> Proposición 12.
> **(ii)** ($m=3$) Todo bivector en $m=3$ es simple: $A=[\omega]_\times$, matriz de
> producto cruzado del vector axial $\omega\in\mathbb{R}^3$, $\|\omega\|=\|B_A\|$. Entonces
> $\det J=\det S_J+\omega^\top S_J\,\omega$.
> **(iii)** ($m=3$) $J$ es positivo-estable $\iff$ $\mathrm{tr}\,S_J>0$,
> $\det S_J+\omega^\top S_J\omega>0$, y
> $\mathrm{tr}\,S_J\cdot(e_2(S_J)+\|\omega\|^2)>\det S_J+\omega^\top S_J\omega$ (Routh–Hurwitz en
> grado 3 sobre (i)–(ii)).
> **(iv)** (todo $m$, $S_J\succ0$) $\det J=\det S_J\cdot\prod_k(1+\mu_k^2)\ge\det S_J$, igualdad
> sólo si $A=0$, con $\pm i\mu_k$ los autovalores de $S_J^{-1/2}AS_J^{-1/2}$ —los $\mu_k$ son
> tasas de rotación medidas en la métrica de $S_J$—.
> **(v)** ($m=3$, refutación) El eslogan "la rotación nunca desestabiliza sola" de la
> Proposición 12(a) **no generaliza**: con $S_J=\mathrm{diag}(1,1,-1)$ ($\mathrm{tr}\,S_J=1>0$)
> y eje $\omega=(0,0,\omega_3)$, $\det J=-1-\omega_3^2$ decrece estrictamente en
> $\|B_A\|$ —la rotación profundiza la silla—. Con $S_J=\mathrm{diag}(2,1,-1)$ y
> $\omega=(0,\omega_2,0)$, en cambio, $\det J=-2+\omega_2^2$; para que "estabiliza"
> signifique positivo-estable (no sólo $\det J>0$) hace falta verificar las tres
> condiciones de (iii): $\mathrm{tr}\,S_J=2>0$ ✓; $\det J>0\iff\omega_2^2>2$; y
> $\mathrm{tr}\,S_J\cdot(e_2(S_J)+\omega_2^2)>\det J$, es decir
> $2\big((2\cdot1+2\cdot(-1)+1\cdot(-1))+\omega_2^2\big)>-2+\omega_2^2 \iff 2(\omega_2^2-1)>\omega_2^2-2\iff\omega_2^2>0$,
> siempre cierta. Las tres se satisfacen exactamente cuando $\omega_2^2>2$, así que
> $J$ **estabiliza** para
> $\omega_2>\sqrt2$. Lo que decide a $m\ge3$ no es la norma $\|B_A\|$ sino el eje relativo
> a los autovectores de $S_J$; a $m=2$ no hay eje dentro de $\Theta$ perpendicular al plano
> de rotación —por eso ahí $\|B_A\|$ solo alcanza para decidir—.
>
> *Demostración.* **(i)** $e_2(J)=\tfrac12[(\mathrm{tr}\,J)^2-\mathrm{tr}(J^2)]$;
> $\mathrm{tr}(J^2)=\mathrm{tr}(S_J^2)+2\mathrm{tr}(S_JA)+\mathrm{tr}(A^2)$; $\mathrm{tr}(S_JA)=0$
> ($S_J$ simétrica, $A$ antisimétrica: $\mathrm{tr}(S_JA)=\mathrm{tr}((S_JA)^\top) =\mathrm{tr}(A^\top S_J^\top)=-\mathrm{tr}(AS_J)=-\mathrm{tr}(S_JA)$); $\mathrm{tr}(A^2) =-\|A\|_F^2=-2\|B_A\|^2$ ($A_{ij}^2+A_{ji}^2=2A_{ij}^2$ por par fuera de la diagonal).
> Sustituyendo, $e_2(J)=\tfrac12[(\mathrm{tr}\,S_J)^2-\mathrm{tr}(S_J^2)]+\|B_A\|^2 =e_2(S_J)+\|B_A\|^2$. **(ii)** En la base ortonormal de autovectores de $S_J$
> ($S_J=\mathrm{diag}(\lambda_1,\lambda_2,\lambda_3)$), expansión directa de
> $\det(S_J+[\omega]_\times)$ da $\lambda_1\lambda_2\lambda_3+\omega_1^2\lambda_1 +\omega_2^2\lambda_2+\omega_3^2\lambda_3=\det S_J+\omega^\top S_J\omega$; la identidad es
> $SO(3)$-equivariante ($[Q\omega]_\times=Q[\omega]_\times Q^\top$, $Q\in SO(3)$) y ambos
> lados son invariantes de base, luego vale para todo $S_J$ simétrico. **(iii)**
> Routh–Hurwitz en grado 3 sobre $\mu^3-\mathrm{tr}(J)\mu^2+e_2(J)\mu-\det(J)$, sustituyendo
> (i)–(ii). **(iv)** $\det(S_J+A)=\det S_J\cdot\det(I+\tilde A)$ con
> $\tilde A:=S_J^{-1/2}AS_J^{-1/2}$ antisimétrica (autovalores imaginarios puros en pares
> conjugados $\pm i\mu_k$); $\det(I+\tilde A)=\prod_k(1+i\mu_k)(1-i\mu_k) =\prod_k(1+\mu_k^2)$. **(v)** Sustitución directa en (ii) para ambos $\det J$; el segundo caso
> además verifica las tres condiciones de (iii) explícitamente (texto principal arriba),
> no sólo $\det J>0$. $\blacksquare$

**Continuo vs. discreto: la doble vida del bivector.** Las Proposiciones 12–14 son, las
tres, hechos de **tiempo continuo**: gobiernan la EDO lenta de reglas
$\dot\theta=-\bar g(\theta)$, vía Routh-Hurwitz, donde la estabilidad sólo exige
$\det J>0$ —sin techo—, así que sumar $\|B_A\|^2\ge0$ a $\det$ (Proposición 14(i)) nunca
puede, por sí solo, cruzar ese umbral: de ahí el eslogan "la rotación nunca desestabiliza
sola". La capa **rápida** —el mapa discreto $x_{t+1}=F(x;\theta)$ de la estabilidad rápida— es un objeto
distinto, gobernado por el criterio de Schur-Cohn en vez de Routh-Hurwitz: ambos
autovalores de una matriz real $2\times2$ con traza $\tau$ y determinante $\delta$ caen en
$|\lambda|<1$ syss $|\delta|<1$ **y** $|\tau|<1+\delta$. La misma identidad algebraica
que separa $J=S_J+A$ en las Proposiciones 12–14 aplica aquí sin cambios
($\det(S'+A')=\det(S')+\alpha^2$ para $A'$ antisimétrica $2\times2$ con entrada $\alpha$),
pero el techo en $|\delta|<1$ —que Routh-Hurwitz no tiene— cambia el veredicto: la
condición $|\tau|<1+\delta$ sigue mejorando con el acoplamiento, exactamente como en
continuo, pero $|\delta|<1$ **puede romperse** — para cualquier acoplamiento
$\alpha\ne0$ fijo existe un régimen con $\delta$ ya suficientemente cerca de $1$ donde
sumar $\alpha^2$ lo empuja por encima, creando una inestabilidad espiral (autovalores
complejos conjugados con $|\lambda|>1$) que no existía en $\alpha=0$. El mismo objeto
algebraico —descomposición simétrica+antisimétrica de una matriz $2\times2$— da, pues,
una conclusión cualitativamente distinta según el régimen: nunca perjudica en el juego
lento de reglas (continuo, sin techo), pero puede desestabilizar en la capa rápida
(discreto, con techo). Esto no reabre la estabilidad rápida: la cota de no-expansividad de Apéndice K.3
acota la norma completa de $D_xF$, $\alpha$ incluido, así que $T$ suficientemente grande
sigue protegiendo ambas condiciones a la vez —el bivector no ofrece una vía de cierre
adicional para la capa rápida, sólo explica por qué la misma cota en $T$, una vez que se
tiene, también cubre esta condición—. *(Verificación mecánica: §6.4.)*

La Observación 6 y la Proposición 10 —no identificabilidad de $A$ a reglas quietas, y el
protocolo de sondeo de dos niveles que la remedia— se enuncian y prueban en Apéndice
K.11, junto al resto de la maquinaria del juego lento de reglas que consumen (Lema 2, Proposición 7,
Corolario 4); se citan desde aquí porque usan $B_A$ y $\widehat B_A$ en vocabulario de
bivector.

<!-- id: a6c36731-9442-42b9-accb-18a347274c1b -->
### L.3 El grado 2 se anula en el límite de autómata celular

La Proposición 1 (§2.3) mostró que, a temperatura cero, la atención colapsa a un
autómata celular clásico: sólo importa acertar o no acertar el vecindario, nada intermedio.
Esta subsección pregunta qué le pasa, en ese mismo límite, al bivector —el "conflicto" del
Apéndice L.1— que mide cuánto compiten entre sí las distintas opciones: ¿también se vuelve
todo-o-nada, o queda un rastro continuo? La respuesta es que también es todo-o-nada, pero
por una razón distinta de la esperada, y eso es lo que las dos proposiciones que siguen
precisan.

<!-- id: c875b005-c80f-447e-af11-9aa3e63306be -->
> **Proposición 15 (el conflicto en el puente AC→atención: nulo en el acierto, unitario en
> todo error).** En la construcción de la Proposición 1, con claves one-hot ortonormales
> $C_i=\delta_i$ (una base ortonormal de $\mathbb{R}^m$) y consulta $N=\delta_{i^\star}$
> para el vecindario acertado, el término bivector de la valencia multivector
> (Definición 10) es exacto y de dos valores, sin nada intermedio:
> **(i)** en el acierto, se anula idénticamente: $N\wedge C_{i^\star} = \delta_{i^\star}\wedge\delta_{i^\star} = 0$;
> **(ii)** en cualquier error, es un bivector unitario: para todo $i\neq i^\star$,
> $N\wedge C_i = \delta_{i^\star}\wedge\delta_i$, con $\|\delta_{i^\star}\wedge\delta_i\|=1$
> exactamente —independiente de $T$, de las virtudes $V_i$, y de cuál error $i$ se
> compare—; sólo cambia el plano $(i^\star,i)$ que el bivector señala, no su norma.
>
> Por lo tanto la Proposición 1 —el puente exacto AC→atención a $T\to0$— vive enteramente
> en el grado 0 de la valencia multivector: generalizar a Clifford no cambia el límite
> duro. Pero el grado 2 no es una cantidad que simplemente "se active en el régimen
> blando" y crezca gradualmente: por (i)–(ii) está **cuantizado** a nivel de cada término
> —cero en el acierto, norma exactamente 1 en cualquier error—; lo que sí depende de $T$ y
> desaparece en $T\to0$ es el **peso** $\exp(\alpha_i/T)/Z$ que multiplica a cada término
> antes de agregarlos (§2.1, Definición 1): a temperatura positiva, la contribución
> agregada del grado 2 es una suma de estos bivectores unitarios pesada por los pesos de
> los errores, que sí se anula cuando $T\to0$ porque los pesos de los errores lo hacen —no
> porque el bivector de cada error deje de ser unitario—. Distinguir esto es precisamente
> lo que la Proposición 17 (más abajo) cuantifica para el kernel de un paso: esa suma
> pesada de bivectores unitarios acota la métrica de Kantorovich construida ahí.
>
> *Demostración.* (i) $a\wedge a := \tfrac12(a^2-a^2)=0$ para todo vector $a$ (definición
> del producto cuña); con $a=\delta_{i^\star}$ se sigue la identidad. (ii) Para vectores
> ortonormales distintos $\delta_{i^\star}, \delta_i$ ($i\neq i^\star$), el producto
> geométrico es $\delta_{i^\star}\delta_i = \langle\delta_{i^\star},\delta_i\rangle + \delta_{i^\star}\wedge\delta_i = 0 + \delta_{i^\star}\wedge\delta_i$ (el producto interno
> se anula por ortonormalidad), y $\delta_{i^\star}\wedge\delta_i$ **es**, por definición,
> el elemento de la base ortonormal canónica de $\Lambda^2(\mathbb{R}^m)$ asociado al par
> $(i^\star,i)$; su norma en esa base es $1$ por construcción. $\blacksquare$

La Proposición 15 asumió el caso más limpio posible: claves perfectamente ortogonales entre
sí (`one-hot`). La pregunta obvia es si eso era necesario o sólo cómodo. No lo era: alcanza
con que cada clave se parezca más a sí misma que a cualquier otra —eso es lo que mide $g$
abajo—, y el bivector de conflicto no sólo sigue funcionando en ese caso más general, sino
que su tamaño fija literalmente qué tan rápido se endurece la regla cuando $T\to0$.

<!-- id: 4cc3f233-fedc-4cde-8247-31c484c1f32f -->
> **Proposición 16 (la ortonormalidad no es necesaria; el bivector fija la tasa).** En la
> construcción de la Proposición 1 —consulta $N=C_{i^\star}$ para el vecindario acertado
> $i^\star$—, sean las claves $C_i\in\mathbb{R}^d$ **arbitrarias**
> (no necesariamente ortonormales). Sea la brecha de autodominancia de Gram
> $g:=\min_i\big(\langle C_i,C_i\rangle-\max_{j\neq i}\langle C_i,C_j\rangle\big)$.
> **(i)** $F_{CA}=\lim_{T\to0^+}G_{att}(T)\circ\phi$ vale, para toda regla $\varphi$ con
> virtudes $V_i$ distintas, **si y sólo si** $g>0$; en particular **cualquier familia de
> vectores unitarios distintos** cumple $g>0$, sin necesidad de ortogonalidad, mientras que
> familias linealmente independientes pero **no unitarias** pueden tener $g\le0$ y romper el
> puente (contraejemplo en la demostración). Con virtudes repetidas ($V_i=V_j$ para
> $i\neq j$ colisionando) el "sólo si" no aplica —el puente puede sobrevivir por
> coincidencia de virtudes aunque $g\le0$—; la cuantificación relevante es sobre la regla,
> no sólo sobre las claves.
> **(ii)** Para $T>0$, con $V_{\max}:=\max_i|V_i|$ y $m$ vecindarios, $|b(T)-V_{i^\star}| \le 2V_{\max}(m-1)e^{-g/T}$ uniformemente; para claves unitarias,
> $g\ge\tfrac12\min_{i\neq j}\|C_i\wedge C_j\|^2$ (la Proposición 15(ii) es el caso extremal
> $\|C_i\wedge C_j\|=1$, $g=1$): la tasa de la aproximación blanda está acotada, hasta
> constante, por la norma mínima del bivector de conflicto entre claves distintas —la
> cuantificación que L.3 dejaba como candidata.
> **(iii)** Sea $\delta_A:=\min_{a\neq a'\in A}|a-a'|$ y $\psi$ el redondeo al elemento más
> cercano de $A$. Si $T<T^\star:=g\,/\,\ln\!\big(4V_{\max}(m-1)/\delta_A\big)$, entonces
> $\psi\circ G_{att}(T)\circ\phi=F_{CA}$ **exactamente**, para todo
> $T\in(0,T^\star)$ —una semi-conjugación puntual, no sólo en el límite, con lectura de
> redondeo—.
>
> *Demostración.* (i) Con $\alpha_i:=\langle N,C_i\rangle$, $N=C_{i^\star}$: si $g>0$,
> $\alpha_i-\alpha_{i^\star}\le-g<0$ para $i\neq i^\star$, luego
> $\mathrm{softmax}(\alpha/T)_i\to0$ y $\mathrm{softmax}(\alpha/T)_{i^\star}\to1$ cuando
> $T\to0^+$, dando la Proposición 1. Si $g\le0$, existe $i\neq i^\star$ con
> $\alpha_i\ge\alpha_{i^\star}$ y su peso no se anula (o domina) en el límite. Unitarias
> distintas: $\langle C_i,C_i\rangle=1>\cos\theta_{ij}=\langle C_i,C_j\rangle$ para
> $C_i\neq C_j$ ($\theta_{ij}\in(0,\pi]$). Contraejemplo no unitario: $C_1=(1,0)$,
> $C_2=(2,0.1)$ (linealmente independientes); $\langle C_1,C_1\rangle=1<2=\langle C_1,C_2\rangle$, luego $g\le-1$ y el vecindario de $C_1$ recupera erróneamente $V_2$.
> (ii) $w_i:=\mathrm{softmax}(\alpha/T)_i\le e^{(\alpha_i-\alpha_{i^\star})/T}\le e^{-g/T}$
> para $i\neq i^\star$ (con $w_{i^\star}\le1$); $|b(T)-V_{i^\star}|=|\sum_{i\neq i^\star} w_i(V_i-V_{i^\star})|\le2V_{\max}(m-1)e^{-g/T}$. Para claves unitarias,
> $\langle C_i,C_i\rangle-\langle C_i,C_j\rangle=1-\cos\theta_{ij}=2\sin^2(\theta_{ij}/2) \ge\tfrac12\sin^2\theta_{ij}=\tfrac12\|C_i\wedge C_j\|^2$ (pues
> $\cos^2(\theta_{ij}/2)\le1$, y $\|a\wedge b\|=\sin\theta$ para vectores unitarios). (iii)
> La cota de (ii) es $<\delta_A/2$ exactamente cuando $T<T^\star$; luego, para todo
> $a\in A\setminus\{V_{i^\star}\}$, $|b(T)-a|\ge|V_{i^\star}-a|-|b(T)-V_{i^\star}|> \delta_A-\delta_A/2=\delta_A/2>|b(T)-V_{i^\star}|$, luego $\psi(b(T))=V_{i^\star}$.
> $\blacksquare$

<!-- id: 932ae7c9-744f-488e-b42d-017742047896 -->
> **Proposición 17 (la métrica de bisimulación a $T>0$, sin redondear).** En las
> condiciones de la Proposición 16, léase $w(T):=(w_1(T),\dots,w_m(T))$ —con
> $w_i(T)=\mathrm{softmax}(\alpha/T)_i$— como una distribución de probabilidad sobre el
> codebook $\{V_1,\dots,V_m\}$ (la lectura de política de muestreo de la Observación 13,
> no la media determinista $b(T)=\sum_iw_iV_i$ de la Definición 1), y sea $\rho$
> **cualquier** métrica sobre el codebook —en particular la distancia de Hamming entre
> las configuraciones que cada $V_i$ codifica—. Defínase la distancia de Kantorovich
> entre la transición blanda $G_{att}(T)$ y su sombra dura $F_{CA}=\delta_{V_{i^\star}}$
> como
> $$d_\rho(T) := W_1\big(w(T),\,\delta_{V_{i^\star}}\big) = \inf_{\pi\in\Pi(w(T),\delta_{V_{i^\star}})}\sum_{i,j}\pi(i,j)\,\rho(V_i,V_j).$$
> Entonces, para todo $T>0$:
> **(i)** $d_\rho(T)=\sum_{i}w_i(T)\,\rho(V_i,V_{i^\star})$ **exactamente** —sin brecha de
> optimización—.
> **(ii)** $d_\rho(T)\le \rho_{\max}\,(m-1)\,e^{-g/T}$, con
> $\rho_{\max}:=\max_{i\neq i^\star}\rho(V_i,V_{i^\star})$ (finito: codebook de tamaño
> $m$); en particular $d_\rho(T)\to0$ cuando $T\to0^+$, a la misma tasa exponencial
> $e^{-g/T}$ de la Proposición 16(ii), y para $\rho=|\cdot|$ (Euclídea) $d_\rho(T)$
> **domina** —no reproduce— esa cota: $|b(T)-V_{i^\star}|\le d_{|\cdot|}(T)$.
> Esto cierra, para este mapa concreto, la métrica de bisimulación plena (sin redondeo,
> tipo Kantorovich) que el §5 (ítem 2) dejaba abierta —bajo la lectura de política de
> muestreo de la Observación 13—; lo que queda abierto es la extensión a una métrica
> invariante por **trayectorias completas** (el punto fijo tipo Bellman de Ferns,
> Panangaden y Precup, 2004, con factor de descuento), no ya el kernel de un paso, que
> aquí queda resuelto en forma cerrada.
>
> *Demostración.* **(i)** El conjunto de acoplamientos $\Pi(w(T),\delta_{V_{i^\star}})$
> —distribuciones conjuntas con primera marginal $w(T)$ y segunda marginal
> $\delta_{V_{i^\star}}$— tiene un único elemento: la segunda marginal fuerza toda la masa
> sobre la fibra $y=V_{i^\star}$, y la primera marginal fuerza
> $\pi(V_i,V_{i^\star})=w_i(T)$ para cada $i$; no hay optimización que resolver, y el
> costo de ese único acoplamiento es $\sum_iw_i(T)\rho(V_i,V_{i^\star})$. **(ii)** Por la
> demostración de la Proposición 16(ii), $w_i(T)\le e^{-g/T}$ para $i\neq i^\star$, y el
> término $i=i^\star$ no aporta ($\rho(V_{i^\star},V_{i^\star})=0$); luego
> $d_\rho(T)=\sum_{i\neq i^\star}w_i(T)\rho(V_i,V_{i^\star})\le\rho_{\max}\sum_{i\neq
> i^\star}w_i(T)\le\rho_{\max}(m-1)e^{-g/T}$. Para $\rho=|\cdot|$,
> $|b(T)-V_{i^\star}|=\big|\sum_iw_i(T)(V_i-V_{i^\star})\big|\le\sum_iw_i(T)|V_i-V_{i^\star}|=d_{|\cdot|}(T)$
> por la desigualdad triangular. $\blacksquare$

> **Nota (la métrica de Kantorovich está sandwicheada por la masa fuera de blanco de la
> Observación 12).** Con $\rho_{\min}:=\min_{i\neq i^\star}\rho(V_i,V_{i^\star})$,
> $$\rho_{\min}\,(1-w_{i^\star}(T)) \;\le\; d_\rho(T) \;\le\; \rho_{\max}\,(1-w_{i^\star}(T)),$$
> pues $d_\rho(T)=\sum_{i\neq i^\star}w_i(T)\rho(V_i,V_{i^\star})$ y cada
> $\rho(V_i,V_{i^\star})\in[\rho_{\min},\rho_{\max}]$. No es una coincidencia de notación:
> $1-w_{i^\star}(T)$ es exactamente la "masa fuera de blanco" que la Observación 12 usa
> para atar $H(w)$ y el grado 2 agregado —los tres objetos (entropía, grado 2 agregado, y
> ahora la distancia de Kantorovich) están gobernados por la misma cantidad escalar, cada
> uno hasta su propia constante de sandwich, no por coincidencia sino porque los tres son
> funcionales de la misma cola de la distribución $w(T)$.

<!-- id: 6a944442-c4ce-488f-9b12-f76cfeafdad0 -->
> **Proposición 18 (extensión a trayectorias completas, tablero acotado).** Sea el
> tablero de $N$ celdas ($N<\infty$, el caso "memoria acotada" del Apéndice F.2),
> $\rho_{\text{tab}}(c,c'):=\#\{\ell : c_\ell\neq c'_\ell\}$ la distancia de Hamming entre
> tableros ($0\le\rho_{\text{tab}}\le N$), y $\varepsilon(T):=(m-1)e^{-g/T}$ la cota de la
> Proposición 16. Léase la transición blanda **por celda e independiente entre celdas**
> —extensión explícita de la política de muestreo de la Observación 13 a $N$ celdas, no
> una consecuencia de ella—: dado el tablero $c$, cada celda $\ell$ muestrea su próximo
> valor de $w^{(\ell)}(T)$ de forma independiente de las demás. Sea $X_k:=F_{CA}^k(c_0)$
> la órbita dura (determinista) desde $c_0$, y $(Y_k)_{k\ge0}$ la órbita blanda,
> $Y_0=c_0$, $Y_{k+1}\sim G_{att}(Y_k;T)$. Para todo factor de descuento
> $c_{\text{disc}}\in(0,1)$, defínase
> $$D_T(c_0) := \sum_{k=0}^\infty c_{\text{disc}}^k\,\mathbb{E}\big[\rho_{\text{tab}}(X_k,Y_k)\big].$$
> Entonces $D_T(c_0)$ converge para todo $T>0$, y
> $$D_T(c_0) \;\le\; \frac{c_{\text{disc}}}{(1-c_{\text{disc}})^2}\,N^2\,\varepsilon(T) \;\xrightarrow[T\to0^+]{}\;0,$$
> a la misma tasa exponencial $e^{-g/T}$ de la Proposición 17. Esto extiende la
> métrica de un paso a una divergencia de trayectoria completa descontada, en el
> espíritu de la construcción de Ferns, Panangaden y Precup (2004) —adaptada al caso
> aquí presente, donde un lado de la comparación es determinista—; no se prueba una
> equivalencia formal con su operador de punto fijo general (que en su forma abstracta
> exige una recompensa o etiqueta por estado que este marco no tiene), y el tablero no
> acotado ($N=\infty$) queda fuera: $\rho_{\text{tab}}\le N$ deja de ser una cota trivial
> y la serie exigiría un control de sumabilidad sobre infinitas celdas no hecho aquí.
>
> *Demostración.* Sea $\tau:=\min\{k\ge0 : Y_k\neq X_k\}$ ($\tau=\infty$ si nunca). Para
> $k<\tau$, $Y_k=X_k$ exactamente y $\rho_{\text{tab}}(X_k,Y_k)=0$. Mientras
> $Y_j=X_j$ (i.e. $j<\tau$), cada celda en el paso $j\to j+1$ lee su vecindario
> **verdadero** de $X_j=Y_j$ —el caso $N=C_{i^\star}$ de la Proposición 16—, así que su
> masa fuera de blanco es $\le\varepsilon(T)$ por celda, independiente de $\ell,j$; por
> unión sobre las $N$ celdas, $P(\tau=j{+}1\mid\tau>j)\le N\varepsilon(T)$. Sumando sobre
> $j=0,\dots,k-1$ (eventos disjuntos $\{\tau=j+1\}$), $P(\tau\le k)\le kN\varepsilon(T)$.
> Como $\rho_{\text{tab}}(X_k,Y_k)=\rho_{\text{tab}}(X_k,Y_k)\,\mathbb{1}[\tau\le k]$ y
> $\rho_{\text{tab}}\le N$ siempre,
> $\mathbb{E}[\rho_{\text{tab}}(X_k,Y_k)]\le N\cdot P(\tau\le k)\le kN^2\varepsilon(T)$.
> Sumando la serie geométrica-ponderada
> $\sum_{k\ge0}k\,c_{\text{disc}}^k=c_{\text{disc}}/(1-c_{\text{disc}})^2$ (válida para
> $c_{\text{disc}}\in(0,1)$) da la cota. $\blacksquare$

*(Para la familia de claves de cubo de la Proposición 1/F.6 en particular, el kernel de la
Proposición 16 admite una forma cerrada exacta que da robustez incondicional en $T$ para
las reglas lineales de Apéndice F.4: Proposición 21, más adelante en este apéndice.)*

<!-- id: e2a67850-fd9a-4acb-92ec-d92af988718f -->
> **Observación 12 (el grado 2 agregado y la entropía de la conducta miden la misma masa
> fuera de blanco, sin ser la misma cantidad).** En la construcción de la Proposición 1
> con claves one-hot ortonormales, sea $\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}} :=\sum_i w_i\,(N\wedge C_i)$ el grado 2 agregado de la valencia multivector (suma
> pesada por softmax sobre todos los vecindarios, no sólo un error aislado como en la
> Proposición 15(ii)). Entonces
> $$\big\|\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\big\|^2 \;=\;
> \sum_{i\neq i^\star} w_i^2 \;=\; \|w\|_2^2 - w_{i^\star}^2,$$
> acotada por la misma **masa fuera de blanco** $1-w_{i^\star}$ (pues cada término satisface
> $w_i\le1-w_{i^\star}$) que hace $H(w)=-\sum_i w_i\ln w_i\to0$ (Apéndice C) cuando
> $T\to0^+$. No son la misma cantidad —$H(w)$ y $\sum_{i\neq i^\star}w_i^2$ son funcionales
> distintos de $w$— pero ambas colapsan **juntas**, gobernadas por el mismo
> $1-w_{i^\star}$, a la tasa $e^{-g/T}$ de la Proposición 16. La conducta "máximamente
> enfocada" ($H(w)\to0$, Apéndice D) y el
> acoplamiento "sin conflicto" (grado 2 agregado $\to0$, L.3) son, en el límite duro, la
> misma afirmación leída dos veces.
> *(Demostración: $\{\delta_{i^\star}\wedge\delta_i\}_{i\neq i^\star}$ son elementos
> distintos de la base ortonormal canónica de $\Lambda^2(\mathbb{R}^m)$ (Proposición
> 15(ii)), luego mutuamente ortogonales y de norma unitaria; por Pitágoras,
> $\|\sum_{i\neq i^\star} w_i\,\delta_{i^\star}\wedge\delta_i\|^2 = \sum_{i\neq i^\star} w_i^2$, usando que el término $i=i^\star$ se anula por la Proposición 15(i).)*

<!-- id: 1724e8f6-c281-4eb1-96ac-5bb92b9e3eb4 -->
> **Observación 13 (empoderamiento y $H(w)$, bajo una lectura adicional de $w$).** El
> vínculo cuantitativo que el Apéndice D deja pendiente exige leer $w$ como una **política de
> muestreo** —el jugador samplea $V_i\sim w$ en vez de promediar determinísticamente
> $b=\sum_iw_iV_i$ (Definición 1)—: es una **lectura adicional propuesta, no una
> consecuencia de las Definiciones 1–4** (bajo el campo medio determinista de la
> Definición 1 el canal acción→estado es degenerado y $\mathfrak{E}$ no tiene contenido;
> igual que el Apéndice M marca su acoplamiento de Clifford como capa propuesta, no
> reemplazo). Bajo esa lectura: la opcionalidad **ejercida** por paso es
> $I(\text{acción};p_{t+1})=H(w)$ cuando los $V_i$ son distintos —canal determinista: la
> acción se recupera del resultado, y $H(w)$ es exactamente la información mutua
> ejercida—; si hay virtudes repetidas, $I(\text{acción};p_{t+1})<H(w)$ en general (la
> desigualdad de procesamiento de datos da $\le$, estricta salvo que la repetición no
> borre información); y el techo de un paso es
> $\max_{p(\text{acción})}I=\ln\#\{V_i\text{ distintos}\}\le\ln|\mathcal{A}|$ (capacidad de
> un canal determinista = log del tamaño de la imagen), lo que hace **exacta**, no sólo
> citada, la cota $\mathfrak{E}\le\ln|\mathcal{A}|$ del Apéndice D. El punto que esto agrega:
> $H(w)\to0$ (conducta enfocada, Apéndice D) y $\langle/s\rangle$ (estado absorbente) **no son
> la misma certeza** —en ambos $H(w)\to0$, pero el techo $\ln\#\{V_i\}$ es positivo en el
> primero y nulo en el segundo (en un estado absorbente, por definición, nada de lo que se
> haga cambia el futuro)—: $\mathfrak{E}$ distingue "certeza sin muerte" de
> $\langle/s\rangle$ donde $H(w)$ por sí solo no puede.
> *(Demostración: canal determinista $\text{acción}\to V_{\text{acción}}$ con $V_i$
> distintos ⇒ la acción se recupera exactamente del resultado ⇒ $I(\text{acción}; p_{t+1})=H(\text{acción})=H(w)$; en general $I\le H(w)$ por la desigualdad de
> procesamiento de datos. El techo de un canal determinista es el logaritmo del tamaño de
> su imagen, $\ln\#\{V_i\text{ distintos}\}$, alcanzado por la política uniforme sobre esas
> virtudes. La distinción $H(w)\to0$ vs. techo nulo es lectura directa de la Definición 6:
> en un estado absorbente $\#\{V_i\text{ distintos}\}=1$ por definición.)*

**El par $(H(w), d)$, con $d:=\#\{V_i\text{ distintos}\}$, es un diagnóstico completo de
vitalidad.** Las dos distinciones ya establecidas arriba son las dos primeras filas de
una tabla de cuatro casos; la tercera es lectura directa de la Definición 1
($H(w)>0 \Rightarrow w$ no está concentrado en un solo $i$ $\Rightarrow$ ese $i$
puede o no repetir virtud, sin restricción); la cuarta es imposible por la misma
Definición 1 ($d=1$ fija $V_i$, y con un solo valor posible $w$ está indeterminado
salvo el caso trivial $R=1$, que colapsa a $H(w)=0$):

| $H(w)$ | $d$ | Lectura |
|---|---|---|
| $\to0$ | $=1$ | muerto ($\langle/s\rangle$, estado absorbente) |
| $\to0$ | $>1$ | vivo-pero-enfocado ("certeza sin muerte") |
| $>0$ | $>1$ | exploratorio |
| $>0$ | $=1$ | imposible bajo Definición 1 |

**Qué queda abierto (L.1–L.3).** Todo lo anterior son isomorfismos y cancelaciones
exactas, y produce un criterio de estabilidad exacto a $m=2$ (Proposición 12); no es una
arquitectura: no se afirma que una
"atención de Clifford" (GATr: Brehmer, de Haan, Behrends y Cohen, 2023; Ruhe, Brandstetter
y Forré, 2023) resuelva mejor la semántica $S/C$ de este proyecto, sólo que su
vocabulario —grado 0 y grado 2— es exactamente el que ya usan la Proposición 7 ($S_J+A$) y
la Proposición 1 ($T\to0$). Trasladar esto a una dinámica —un flujo lento sobre el grado 2
mismo, o una valencia multivector que alimente la conducta $b$ y no sólo la decore— es
trabajo futuro, no hecho aquí.

<!-- id: d292d175-a6bb-4ecc-ab39-a7f30478fd47 -->
### L.4 Robustez incondicional para reglas lineales

Se retoma acá el kernel de la Proposición 16 (Apéndice L.3), sobre la familia de claves de
cubo de la Proposición 1/F.6, para dar una identidad exacta
que explica por qué las reglas lineales de Apéndice F.4 (90, 150) nunca fallan el
redondeo, para ningún $T>0$.

<!-- id: 63d1f692-786f-4cd6-8873-cb2f79a4a405 -->
> **Proposición 21 (el kernel de la Proposición 16, sobre claves de cubo, es el operador
> de ruido de Boole; robustez incondicional para reglas lineales).** En la construcción
> de la Proposición 1/F.6 —vecindario de $n$ bits, claves $C_i$ los vértices normalizados
> de $\{-1,+1\}^n$, consulta $N=C_{i^\star}$—, sea $\varphi:\{0,1\}^n\to\{-1,+1\}$ la regla
> (Apéndice F.1), con expansión de Fourier-Walsh $\varphi=\sum_{U\subseteq[n]}\hat\varphi(U)\chi_U$,
> donde $\chi_U(x):=\prod_{l\in U}s_l(x)$, $s_l(x):=2x_l-1\in\{-1,+1\}$ el bit $l$-ésimo
> de $x$. **(i)** La conducta blanda en $i^\star$ es
> $$b(T) = \sum_{U\subseteq[n]} \hat\varphi(U)\,\rho^{|U|}\,\chi_U(i^\star), \qquad \rho:=\tanh\!\Big(\frac{1}{nT}\Big)\in(0,1)\text{ para todo }T>0\text{ (y }n\ge1\text{; a }n=0\text{ la construcción degenera)},$$
> el operador de ruido $T_\rho$ estándar del análisis de funciones booleanas (O'Donnell,
> 2014) actuando diagonalmente sobre el espectro de $\varphi$. **(ii)** Si $\varphi$ es
> **lineal** (Apéndice F.4: $\hat\varphi$ concentrado en un único $U_0$, $|\hat\varphi(U_0)|=1$),
> entonces $b(T)/\varphi(i^\star)=\rho^{|U_0|}>0$ **para todo $T>0$**: el redondeo recupera
> $F_{CA}$ en cada vecindario sin umbral de temperatura —estrictamente más fuerte que la
> Proposición 16(iii) para esta subclase, que sólo garantiza $T<T^\star$—. **(iii)** Si
> $\varphi$ no es balanceada ni constante ($\hat\varphi(\emptyset)\neq0$), existe un
> vecindario **minoritario** $i^\star$ —de valor opuesto al signo de $\hat\varphi(\emptyset)$—
> donde el redondeo falla en cuanto
> $\rho\sum_{U}|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$ —umbral explícito, del que se
> sigue el enunciado existencial «para todo $T$ suficientemente grande»—.
>
> **Atribución.** Sólo **(i)** —el puente atención↔operador de ruido, con
> $\rho=\tanh(1/(nT))$— es de este trabajo. Bajo esa identificación «sobrevivir el redondeo
> para todo $T>0$» es la *uniform self-prediction* de Weinberger y Shayevitz (2018/19,
> arXiv:1801.04103), y entonces **(ii)** es su Proposición 3.4 («All the characters are
> USP») y **(iii)** su resultado sobre funciones balanceadas o constantes. Se enuncian acá
> porque el puente las hace visibles desde la atención. Lo que sí se añade: la forma
> mecanizada de (iii) es **cuantitativa** —el umbral explícito
> $\rho\sum_U|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$, del que se sigue el enunciado
> existencial— y (i)–(iii) valen en **general $n$** (§6.4).
>
> *Demostración.* **(i)** Por construcción del cubo normalizado,
> $\alpha_j=\langle C_{i^\star},C_j\rangle=\frac1n\sum_l s_l(i^\star)s_l(j)$, luego
> $\exp(\alpha_j/T)=\prod_l\exp(\theta\,s_l(i^\star)s_l(j))$ con $\theta:=1/(nT)$: el kernel
> **factoriza** por coordenada. Para $U\subseteq[n]$,
> $\sum_j\exp(\alpha_j/T)\chi_U(j)=\prod_{l\notin U}\big[\sum_{\sigma=\pm1}e^{\theta\sigma
> s_l(i^\star)}\big]\cdot\prod_{l\in U}\big[\sum_{\sigma=\pm1}e^{\theta\sigma
> s_l(i^\star)}\sigma\big]$ (la suma sobre $j$ se separa en una suma independiente por
> coordenada, ya que tanto el kernel como $\chi_U$ son productos coordenada a coordenada).
> Cada factor fuera de $U$ da $2\cosh\theta$ (simétrico en $\sigma$, independiente de
> $s_l(i^\star)$); cada factor dentro de $U$ da $s_l(i^\star)\cdot2\sinh\theta$ (impar en
> $\sigma$, recogiendo el signo de $s_l(i^\star)$). El producto de los factores en $U$ es
> $\chi_U(i^\star)\cdot(2\sinh\theta)^{|U|}$, así que
> $\sum_j\exp(\alpha_j/T)\chi_U(j)=(2\cosh\theta)^{n-|U|}(2\sinh\theta)^{|U|}\chi_U(i^\star)$;
> con $U=\emptyset$, la normalización es $Z=(2\cosh\theta)^n$. Dividiendo,
> $\sum_jw_j(T)\chi_U(j)=\tanh(\theta)^{|U|}\chi_U(i^\star)=\rho^{|U|}\chi_U(i^\star)$. Como
> $b(T)=\sum_jw_j(T)\varphi(j)=\sum_jw_j(T)\sum_U\hat\varphi(U)\chi_U(j)$, intercambiando
> las sumas (finitas) y aplicando la identidad recién probada término a término da (i).
> **(ii)** Con $\hat\varphi$ concentrado en $U_0$, $\varphi(i^\star)=\hat\varphi(U_0)\chi_{U_0}(i^\star)$
> y (i) da $b(T)=\hat\varphi(U_0)\rho^{|U_0|}\chi_{U_0}(i^\star)$, luego
> $b(T)/\varphi(i^\star)=\rho^{|U_0|}$; $\tanh(x)>0$ para todo $x>0$, así que esto es
> estrictamente positivo para todo $T>0$, sin excepción. **(iii)** Cuando $T\to\infty$,
> $\theta\to0^+$ y $\rho\to0^+$, así que todo término con $|U|\ge1$ de (i) se anula y sólo
> sobrevive $U=\emptyset$: $b(T)\to\hat\varphi(\emptyset)$, independiente de $i^\star$. Si
> $\varphi$ no es constante, existe $i^\star$ con $\varphi(i^\star)$ de signo opuesto a
> $\hat\varphi(\emptyset)$ siempre que $\hat\varphi(\emptyset)\neq0$ (la media no puede
> tener signo opuesto a **todos** los valores salvo que éstos sean unánimes); por
> continuidad de $b(T)$ en $T$ y el límite no nulo, existe $T$ finito a partir del cual
> $\mathrm{sign}(b(T))=\mathrm{sign}(\hat\varphi(\emptyset))\neq\varphi(i^\star)$: el
> redondeo falla ahí. $\blacksquare$
>
> *(Verificación numérica en dos escalas independientes —$n=3$, el caso elemental, y
> $n=9$, el vecindario de Moore del Juego de la Vida— incluyendo una regla no simétrica ya
> nombrada en el paper (Regla 110, Apéndice F.2): Material suplementario. Verificación
> mecánica, con el alcance exacto de cada inciso: §6.4.)*

> **Nota (lectura de canal ruidoso).** $T_\rho$ es, por su propia definición de texto,
> $(T_\rho\varphi)(x):=\mathbb E_y[\varphi(y)]$ con $y$ una copia $\rho$-correlacionada de
> $x$ —cada coordenada conservada con probabilidad $(1+\rho)/2$, volteada con
> $(1-\rho)/2$—: la definición literal de un **canal binario simétrico** (Shannon, 1948)
> con probabilidad de cruce $p(T):=(1-\rho)/2$, $n$ usos independientes. Verificado:
> $b(T)$ es exactamente el valor esperado de $\varphi$ tras corromper $i^\star$ bit a bit
> por ese canal (Material suplementario). Capacidad $n(1-H_2(p(T)))\to n$ cuando
> $T\to0^+$ (canal perfecto, el límite duro de la Proposición 1) y $\to0$ cuando
> $T\to\infty$ (canal sin capacidad, el colapso de (iii)) —$T^\star$ no cae en ningún
> punto especial de esta curva, sólo se reporta el número—.

> **Nota (el peso propio, en forma cerrada, para las claves de cubo).** La misma
> factorización de la demostración de (i) da, para $U=\emptyset$ dividido entre sí
> mismo, el peso individual exacto en cualquier vecindario, en particular
> $w_{i^\star}(T)=e^{n\theta}/(2\cosh\theta)^n$ (verificado numéricamente). Esto hace
> **exacta**, no sólo acotada, la "masa fuera de blanco" $1-w_{i^\star}(T)$ que la
> Observación 12 y el sándwich de Kantorovich tras la Proposición 16 usan —para esta
> familia de claves en particular, no en general—.

**Qué (ii)/(iii) explican y qué no.** Balanceada-o-constante es **necesaria** —(iii),
demostrada— para no fallar nunca, pero no suficiente: entre las 70 reglas elementales
balanceadas de 8 bits (más las 2 constantes), sólo 48 sobreviven sin fallar, no todas.
Lineal es **suficiente** para robustez incondicional en $T$ —(ii), demostrada— pero
cubre sólo 16 de esas 48 (Apéndice F.4: 90, 150, y sus análogas de otros $n$). Para las
32 balanceadas-no-lineales restantes, la mitad de la explicación ya no es conjetura:

<!-- id: 681b8a02-2594-4f0e-8d5b-c8ba59ca020c -->
> **Corolario 6 (las reglas separables por coordenada fallan necesariamente; corolario de
> Weinberger y Shayevitz, 2018/19, Proposición 3.9).** Sea
> $\varphi(x_1,\dots,x_n)=s_i(x_i)\cdot g(x_{[n]\setminus i})$ para alguna coordenada
> $i\in[n]$ y alguna función $g$ de las otras $n-1$ —una **regla separable por
> coordenada**—. Si $g$ no es balanceada ($\hat g(\emptyset)\neq0$; a $n=3$ esto es
> necesariamente cierto si $\varphi$ es balanceada y no un solo carácter, pero a
> $n\ge4$ ya no —p. ej. $s_0\cdot\mathrm{Maj}_3$ en $n=4$ es balanceada,
> separable y con $g$ balanceada—), $\varphi$ falla el redondeo para
> algún vecindario y algún $T$ suficientemente grande.
>
> *Demostración.* Por la multiplicatividad de caracteres, $\chi_U(x)=\chi_{\{i\}}(x)\chi_{U\setminus\{i\}}(x)$
> para $U\ni i$; aplicando la Proposición 21(i) término a término,
> $b(T)/\varphi(i^\star)=\rho(T)\cdot g_\rho(i^\star_{\text{resto}})/g(i^\star_{\text{resto}})$,
> con $g_\rho$ el operador de ruido de $g$ y **el mismo** $\rho(T)=\tanh(1/(nT))$ de (i)
> —no un $\rho$ renormalizado a $n-1$ variables—. Como $\rho(T)>0$ siempre (ii), el signo
> de esta razón es exactamente el signo de $g_\rho(i^\star_{\text{resto}})/g(i^\star_{\text{resto}})$:
> la robustez de $\varphi$ en $i^\star$ **es** la robustez de $g$ en el vecindario
> correspondiente. Como $g$ no es balanceada, la Proposición 21(iii) —aplicada
> directamente a $g$, sin modificación— da la conclusión. $\blacksquare$
>
> *(La demostración nunca usa $n=3$: verificado también a $n=9$ —Juego de la Vida, dos
> coordenadas de separación distintas— y $n=15$, Material suplementario. De las 24
> reglas de nivel-promedio $2.0$ de la conjetura refutada de abajo (el caso $n=3$ concreto), las
> 24 son separables por coordenada, sin excepción; de las 32 de nivel-promedio $1.5$,
> ninguna lo es, para ninguna de las 3 coordenadas. Mecanizado en Coq —§6.4— en general $n$
> desde el 2026-09-24, además de la instancia concreta Regla 30, $T=2$; lo único que sigue
> sin mecanizar de (iii) es su paso **combinatorio** —que existe un vecindario
> minoritario—.)*

La dirección contraria —**irreducible por coordenada
$\Rightarrow$ sobrevive**— está **refutada**, y el primer contraejemplo es anterior y
más chico que el publicado: la LTF balanceada en $n=5$ de pesos $(8,27,58,8,23)$
—irreducible por coordenada, $I[f]=11/8=1{,}375<2$, espectro de grado uno
$(1,1,7,1,1)/8$ que al enfriar se lee como dictador sobre $x_3$ (§5)—, antes que el
Ejemplo 3.3 de Weinberger y Shayevitz (2018/19: LTF balanceada en $n=11$,
monótona y por tanto no separable por coordenada, que falla en
$\rho\approx0{,}4$). La lectura por nivel de Fourier promedio —influencia total $<2$— cae con
ella: vale en $n=3$ y falla ya en $n=5$ (no en $n=7$), porque *Majority* es USP para todo $n$ impar (su
Teorema 3.5) con $I[\mathrm{Maj}_7]=2{,}1875>2$. Lo que sobrevive del párrafo es el registro
numérico, no la conjetura: el mecanismo analítico de falla para $n=3$ (separable por
coordenada con función interna no balanceada ⟹ falla, Apéndice
L.4), el numérico de la clasificación 24/24 de las reglas de nivel $2.0$ y 32/32 de las de
$1.5$ (enumeración), y y el mecanizado Coq ⊢ **en general $n$** desde el
2026-09-24 —Corolario 6 es ⊢ en §6.4—, además de la instancia Regla 30 con $T=2$; de
(iii) sólo queda sin mecanizar el paso combinatorio de existencia del vecindario
minoritario.

## Apéndice M. El acoplamiento de Clifford entre $b^P$ y $b^E$ (propuesta)

Esta sección es distinta en estatus de todo lo anterior: es una **capa nueva y propuesta**,
no una reinterpretación de algo ya demostrado. Nada en §2–§5 ni en ningún otro apéndice la usa ni la necesita; el
Teorema 1, las Proposiciones 1, 3, 4, 6, 7, 9 y 15 quedan exactamente como están. Lo que
sigue ofrece un vocabulario —un producto de Clifford entre las dos conductas del juego de
§2.2— para leer su interacción, con las identificaciones candidatas marcadas explícitamente
como conjeturas, no teoremas. *(Los números de resultado son identificadores estables —los comparten los archivos de
verificación Coq—, no un orden de lectura.)*

<!-- id: 5dd91e70-7b81-4211-a495-d982bd70a964 -->
### M.1 El acoplamiento

<!-- id: 2b226741-5ce0-4cd1-a70a-e5dfb0b4e11b -->
> **Definición 11 (acoplamiento de Clifford).** Sean $b^P, b^E \in \mathbb{R}^d$ las
> conductas de los dos jugadores (Definición 1, §2.2; cada una $=S_X/C_X$ por la
> Definición 2 y la Observación 1), vistas como vectores (grado 1) de un mismo
> $\mathrm{Cl}(d,0)$ —se asume que ambos jugadores comparten el espacio de salida
> $\mathbb{R}^d$; si no lo comparten, $\kappa$ exige primero una identificación lineal
> común, no dada aquí—. El **acoplamiento de Clifford** es el producto geométrico
> $$\kappa(P,E) := b^P\,b^E \;=\; \langle b^P,b^E\rangle \;+\; b^P\wedge b^E.$$

<!-- id: 14a15a7a-99f8-4d64-9f1c-56431ae0808c -->
### M.2 Estructura elemental

<!-- id: 1b4ff5d7-6283-49c5-880e-dc7b9a1373ef -->
> **Proposición 19 (simetría de $\kappa$).**
> **(i)** $\langle\kappa(P,E)\rangle_0 = \langle\kappa(E,P)\rangle_0$;
> **(ii)** $\langle\kappa(P,E)\rangle_2 = -\langle\kappa(E,P)\rangle_2$;
> **(iii)** $\langle\kappa(P,E)\rangle_2 = 0 \iff b^P, b^E$ son linealmente dependientes
> (en particular si $b^P=0$, si $b^E=0$, o si $b^P=b^E$).
>
> *Demostración.* (i) $\langle b^P,b^E\rangle=\langle b^E,b^P\rangle$, producto interno
> simétrico. (ii) $b^P\wedge b^E = -\,b^E\wedge b^P$, definición del producto cuña. (iii)
> Si $b^E=t\,b^P$ para algún $t\in\mathbb{R}$ (o $b^P=0$), $b^P\wedge b^E=t\,(b^P\wedge b^P) =0$. Recíprocamente, si $b^P,b^E\neq0$ no son proporcionales, existe una base ortonormal
> en la que ambos tienen componentes no proporcionales en algún par de ejes $k,l$, y el
> coeficiente de $e_k\wedge e_l$ en $b^P\wedge b^E$ es
> $b^P_kb^E_l-b^P_lb^E_k\neq0$ exactamente porque $(b^P_k,b^P_l)$ y $(b^E_k,b^E_l)$ no son
> proporcionales. $\blacksquare$

<!-- id: b425b9a3-cea7-4785-894e-04899b7e6c6d -->
> **Proposición 20 (identidad de Lagrange para $\kappa$: alineamiento y desacuerdo no son
> independientes).** Para todo par de conductas $b^P,b^E\in\mathbb{R}^d$,
> $$\langle\kappa(P,E)\rangle_0^{\,2} \;+\; \big\|\langle\kappa(P,E)\rangle_2\big\|^2
> \;=\; \|b^P\|^2\,\|b^E\|^2,$$
> es decir $\langle b^P,b^E\rangle^2 + \|b^P\wedge b^E\|^2 = \|b^P\|^2\|b^E\|^2$ (la
> identidad de Lagrange en $\mathbb{R}^d$). Escribiendo $\langle b^P,b^E\rangle = \|b^P\|\,\|b^E\|\cos\theta$ para el ángulo $\theta\in[0,\pi]$ entre las dos conductas
> (cuando ambas son no nulas), $\|b^P\wedge b^E\| = \|b^P\|\,\|b^E\|\sin\theta$: grado 0 y
> grado 2 de $\kappa$ no son dos observables sueltos, sino las dos coordenadas —coseno y
> seno, a escala $\|b^P\|\|b^E\|$— de un mismo ángulo. La Proposición 19(iii) es
> exactamente el caso límite $\theta\in\{0,\pi\}$ (norma del bivector nula) de esta
> identidad; aquí se ve que fuera de ese límite alineamiento y desacuerdo **se reparten a
> costa el uno del otro** —lo que gana el coseno lo pierde el seno, a escala fija
> $\|b^P\|\|b^E\|$ (para $b^P,b^E$ dados)—, nunca de forma independiente.
>
> *Demostración.* En una base ortonormal de $\mathbb{R}^d$,
> $$\|b^P\|^2\|b^E\|^2 - \langle b^P,b^E\rangle^2 = \Big(\sum_k (b^P_k)^2\Big)
> \Big(\sum_l (b^E_l)^2\Big) - \Big(\sum_k b^P_kb^E_k\Big)^2
> = \sum_{k\neq l} (b^P_k)^2(b^E_l)^2 - \sum_{k\neq l} b^P_kb^E_kb^P_lb^E_l$$
> $$= \sum_{k<l}\Big[(b^P_k)^2(b^E_l)^2+(b^P_l)^2(b^E_k)^2 - 2\,b^P_kb^E_kb^P_lb^E_l\Big]
> = \sum_{k<l}\big(b^P_kb^E_l-b^P_lb^E_k\big)^2 = \|b^P\wedge b^E\|^2,$$
> que es la identidad buscada, reordenada. $\blacksquare$

<!-- id: 80f1b2b6-f42a-4f00-8dc8-79067a4b10d2 -->
### M.3 Lecturas candidatas — conjetura, no resultado

Grado 0, $\langle b^P,b^E\rangle$: candidato a observable de **alineamiento** entre las dos
conductas —positivo cuando empujan en una dirección compatible, negativo cuando se
oponen—. **No se identifica** con $\gamma$ ni con $1-\gamma$ (Definición 4): $\gamma$ es la
derivada de una curva de reacción escalar; esto es un producto interno de dos vectores de
conducta. Comparten sólo la intuición cooperación/oposición, no una identidad demostrada;
proponerla y probarla (o refutarla) queda abierto.

<!-- id: e03985d1-b875-43fb-8e0e-60648cb9e5a2 -->
> **Observación 14 (independencia estructural de $\langle\kappa\rangle_0$ y $\gamma$).** La
> curva de reacción $u(\cdot)$ de la Definición 3 y las matrices de lectura
> $W_q^X,W_k^X,W_v^X$ de la Definición 1 son datos **libres e independientes** del marco:
> ninguna definición de §2–§3 liga $u(\cdot)$ —y por lo tanto $\gamma=u'(v)$— a
> $W_v^P,W_v^E$ —y por lo tanto a $b^P,b^E$—. En consecuencia, para cualquier valor
> deseado de $\gamma$ y cualquier signo deseado de $\langle b^P,b^E\rangle$ existe una
> instancia del marco que realiza ambos a la vez: fíjese $u(\cdot)$ para obtener el
> $\gamma$ deseado (Definición 3, sin restricción sobre $W$), y por separado, con una sola
> región ($R=1$, de modo que $b^X=V_1^X$ literalmente), elíjanse $V_1^P,V_1^E$ con el
> producto interno del signo deseado. No es que la relación entre $\langle\kappa\rangle_0$
> y $\gamma$ sea difícil de probar: **no existe ninguna relación que probar**, porque
> son observables de capas de modelado distintas y libremente ajustables por separado
> (§2 fija el campo y sus lecturas; §3 fija, aparte, la curva de reacción escalar). Un
> vínculo entre ambos sólo podría imponerse como hipótesis adicional sobre cómo se eligen
> $u(\cdot)$ y $W_v$ conjuntamente, no se sigue de las Definiciones 1–4.

Grado 2, $b^P\wedge b^E \in \Lambda^2(\mathbb{R}^d)$: el plano orientado de desacuerdo entre
las dos conductas, **en el espacio de estados** (ver Apéndice A — $B_{\text{game}}$ vs $\kappa$, espacios distintos). Igual que el grado 0 de arriba, comparte sólo la intuición
—desacuerdo geométrico entre conductas— con el bivector de reglas $B_{\text{game}}$, sin
una identidad demostrada que los ligue: no hay, para este grado 2, ningún teorema que
conecte $b^P\wedge b^E$ con $B_{\text{game}}$ —proponerlo y probarlo (o refutarlo) queda
igual de abierto que en el grado 0.
Si $d=m$ (estados y reglas de la misma dimensión, como en el caso LQ de la Proposición 9,
donde ambos son $\mathbb{R}^2$), $\Lambda^2(\mathbb{R}^d)\cong\Lambda^2(\Theta)\cong \mathbb{R}$ son isomorfos —pero sólo porque ambos tienen dimensión 1 ($\binom{2}{2}=1$),
un hecho trivial de conteo, no una identificación canónica ni una prueba de que
$b^P\wedge b^E$ y $B_A$ coincidan salvo escala. Si existe una relación genuina entre el
desacuerdo de las conductas (rápido, por paso) y la rotación del juego de reglas (lento,
asintótico), queda por proponerse con precisión y probarse; no se afirma aquí.

<!-- id: ec1be526-74d1-4ff9-80b1-dc6455bedf4d -->
> **Observación 15 (las dos lecturas canónicas fallan en LQ; contraejemplo explícito).** En
> el caso lineal-cuadrático (Proposición 9) ninguna identificación canónica entre
> $b^P\wedge b^E$ y $B_A$ sobrevive. **(a)** Con las conductas propias del §2
> ($b^P,b^E\in\mathbb{R}$, escalares en este ejemplo), $\Lambda^2(\mathbb{R}^1)=0$
> idénticamente: $b^P\wedge b^E=0$ para toda regla, mientras $B_A\neq0$ salvo en
> $\beta_{\text{fast}}-\alpha_{\text{fast}}=-2$ (Corolario 3) — sin relación posible por dimensión. **(b)** Leyendo
> $b^X:=-\nabla_x\mathcal{F}_X$ en el espacio de estados conjunto $\mathbb{R}^2$ —la
> lectura que sí da $d=m=2$—, un cálculo directo desde las energías libres de la
> Proposición 9 (derivando $\mathcal{F}_P,\mathcal{F}_E$ respecto a $x$ y evaluando en el
> equilibrio rápido $x^*(\theta)$) da $b^P\parallel e_2$, $b^E\parallel e_1$, y
> $$b^P\wedge b^E = -(\alpha_{\text{fast}}-1)(1+\beta_{\text{fast}})\,\bar g_P(\theta)\,\bar g_E(\theta)\;e_1\wedge e_2,$$
> con coeficiente **constante** $-(\alpha_{\text{fast}}-1)(1+\beta_{\text{fast}})$ multiplicando el **producto** de las dos
> componentes del campo lento —que se anula en el estacionario $\theta^*=0$, donde el
> juego lento se detiene—, mientras $B_A$ (Corolario 3) es constante en $\theta$ y depende
> de la **diferencia** $\beta_{\text{fast}}-\alpha_{\text{fast}}$, nunca de un producto de $\bar g_P,\bar g_E$. Contraejemplo
> explícito: con $\alpha_{\text{fast}}=1$ (la normalización del Corolario 1) y cualquier $\beta_{\text{fast}}\in(-1,1)$, el
> coeficiente mismo se anula —$\mathcal{F}_P=\tfrac12((\alpha_{\text{fast}}-1)x_E+\theta_P)^2\equiv \tfrac12\theta_P^2$ no depende de $x$ en absoluto—, luego $b^P\equiv0$ idénticamente en
> todo $(x,\theta)$, no sólo en $\theta^*$: $b^P\wedge b^E\equiv0$ en todo punto, mientras
> $B_A=-\tfrac{1+\beta_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2\neq0$. Ninguna de las dos lecturas produce la identidad
> conjeturada arriba; si existe una relación genuina, no es entre los bivectores
> instantáneos sino entre $B_A$ y la *sensibilidad* del equilibrio rápido —$B_A$ es, por la
> Proposición 11, la parte antisimétrica de $\Sigma=G\,\partial_\theta x^*$, no de ninguna
> conducta congelada—. Esto cierra, en sentido negativo, la pregunta dejada abierta arriba,
> al menos para el caso LQ.

**Por qué no podía salir de otro modo.** Los dos contraejemplos de arriba no son
accidentes del caso LQ: $B_A$ vive en $\Lambda^2(\Theta)$ —el espacio de reglas— y
$b^P\wedge b^E$ vive en $\Lambda^2(\mathbb{R}^d)$ —el espacio de estados—; son
**álgebras de Clifford distintas**, sobre espacios vectoriales distintos, sin mapa
canónico entre ellas. La Observación 15 confirma con números lo que la sola
contabilidad de espacios ya predice: ninguna identificación **canónica**
podía sobrevivir —eso es lo que da la contabilidad de espacios, y vale en general; que
**ninguna** relación sobreviva está probado sólo en el caso LQ, y este apéndice concede
más abajo que a $d=m$ los dos espacios son isomorfos por un conteo trivial—. Que $B_A$ se relacione en cambio con
$\Sigma=G\,\partial_\theta x^*$ (Proposición 11) es consistente con esto —$\Sigma$ vive
en el mismo $\Lambda^2(\Theta)$ que $B_A$, no en $\Lambda^2(\mathbb{R}^d)$—.

<!-- id: 9c73d081-b0a0-454b-9b1b-6ab606507d86 -->
### M.4 Instancia en autómatas celulares: regla compartida vs. reglas distintas

En el ejemplo del Apéndice F, $b^P$ y $b^E$ son las conductas de cada jugador sobre su
vecindario acertado —$S=$ regla, $C=$ forma, en el diccionario ya fijado en el Apéndice F—.

<!-- id: 66866ab6-ceb8-45eb-bd57-c08915e858ba -->
> **Corolario 5 (el bivector se anula bajo regla y lectura compartidas).** Si ambos
> jugadores comparten regla y leen el mismo vecindario, de modo que $b^P=b^E$ —el caso
> Conway estándar de una única regla, fila F1 de Apéndice E.3—, entonces $b^P\wedge b^E=0$ por la
> Proposición 19(iii): el acoplamiento de Clifford es puramente de grado 0, sin componente
> de desacuerdo ($\theta=0$ en la Proposición 20: todo $\|b^P\|\|b^E\|$ va al coseno,
> nada al seno). El grado 2 sólo puede activarse cuando los jugadores portan **reglas
> distintas** que producen conductas no proporcionales —la fila heterogénea F4/F8 de
> Apéndice E.3, el juego de dos jugadores con reglas propias de §2.2—, y entonces la Proposición 20 dice
> exactamente cuánto: $\|b^P\wedge b^E\|=\|b^P\|\|b^E\|\sin\theta$, creciendo a costa del
> grado 0 según se abre el ángulo entre las dos conductas. Es consistente con que la Reina
> Roja de reglas del Apéndice L también exige heterogeneidad ($A\neq0$, Corolario 3), sin
> que se afirme una identidad entre ambos hechos (§M.3).
>
> *Demostración.* Caso particular de la Proposición 19(iii) con $b^E=b^P$ (equivalente a
> $a\wedge a=0$, ya usado en la Proposición 15); también el caso $\theta=0$ de la
> Proposición 20. $\blacksquare$

**Aviso de vacuidad, y cómo evitarla.** Hay una trampa técnica escondida en la instancia
concreta de autómata celular usada en el resto del paper: si las virtudes son números
sueltos en vez de vectores, el "grado 2" que este apéndice construye se anula siempre,
volviendo trivial cualquier afirmación sobre él ahí. Lo que sigue explica por qué pasa eso
y cómo evitarlo recodificando las virtudes. En la codificación literal del Apéndice F ($V_i=\varphi(i) \in A\subset\mathbb{R}$, escalar), $b^P,b^E\in\mathbb{R}$ y $\Lambda^2(\mathbb{R})=0$
idénticamente: el Corolario 5 es cierto pero **no activable** en esa instancia —el grado 2
es cero también en la fila heterogénea F4/F8, no sólo en F1—, exactamente el mismo
colapso dimensional de la Observación 15(a). La salida natural, ya sugerida por la
Proposición 1/15 (virtudes como vectores en vez de escalares): re-codificar cada virtud
one-hot, $\tilde V_i:=e_{\varphi(i)}\in\mathbb{R}^{|A|}$ (la lectura estándar de
"salida como distribución" de un modelo de lenguaje). A $T\to0$, con ambos jugadores
leyendo el mismo vecindario $i$, $b^X\to e_{\varphi_X(i)}$, y la Proposición 19(iii) más la
Proposición 15(i)–(ii) dan la dicotomía booleana exacta
$\langle\kappa\rangle_0=\mathbb{1}\{\varphi_P(i)=\varphi_E(i)\}$,
$\|\langle\kappa\rangle_2\|=\mathbb{1}\{\varphi_P(i)\neq\varphi_E(i)\}$: promediando sobre
celdas, la norma media de grado 2 es exactamente el desacuerdo empírico (tipo Hamming) de
las dos reglas a lo largo de la distribución de vecindarios realizada —el observable
concreto que el Corolario 5 le faltaba a la fila F2/F4 de Apéndice E.3 ("interfaz espacial de dos
reglas"). No se desarrolla más aquí; es la instancia mínima que hace el Corolario 5
no vacío.

**Qué es y qué no es esto.** El Corolario 5 y la Proposición 20 son los resultados
probados de este apéndice más allá del álgebra elemental de la Proposición 19; conectan
con el eje homogéneo/heterogéneo de Apéndice E.2 y con la Reina Roja rotacional del Apéndice L,
pero no prueban que $\kappa$ sea la causa de nada, ni que su grado 0 o su grado 2 gobiernen
ninguna dinámica: son hechos algebraicos exactos sobre un par de conductas ya definidas, no
un mecanismo nuevo del marco. Convertir
esta lectura en una dinámica —un flujo que use $\kappa$ para actualizar $p$ o $E$, o una
prueba de que su grado 0 se correlaciona con $\gamma$ en algún régimen— es trabajo futuro.

## Referencias

1. Achlioptas, D., D'Souza, R. M. y Spencer, J. (2009). Explosive percolation in random networks. *Science*, 323(5920), 1453–1455. doi:10.1126/science.1167782
2. Amari, S. (2016). *Information Geometry and Its Applications*. Applied Mathematical Sciences 194. Tokio: Springer. doi:10.1007/978-4-431-55978-8
3. Asllani, M. y Carletti, T. (2018). Topological resilience in non-normal networked systems. *Physical Review E*, 97(4), 042302. arXiv:1706.02703 doi:10.1103/PhysRevE.97.042302
4. Azar, M. G., Rowland, M., Piot, B., Guo, D., Calandriello, D., Valko, M. y Munos, R. (2023). A general theoretical paradigm to understand learning from human preferences. *AISTATS 2024* (preprint 2023). arXiv:2310.12036
5. Baillon, J.-B. y Haddad, G. (1977). Quelques propriétés des opérateurs angle-bornés et n-cycliquement monotones. *Israel Journal of Mathematics*, 26(2), 137–150. doi:10.1007/BF03007664
6. Balduzzi, D., Racanière, S., Martens, J., Foerster, J., Tuyls, K. y Graepel, T. (2018). The mechanics of n-player differentiable games. *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 354–363.
7. Barabási, A.-L. y Albert, R. (1999). Emergence of scaling in random networks. *Science*, 286(5439), 509–512. doi:10.1126/science.286.5439.509
8. Benaïm, M. (1999). Dynamics of stochastic approximation algorithms. En *Séminaire de Probabilités XXXIII* (J. Azéma, M. Émery, M. Ledoux y M. Yor, eds.), Lecture Notes in Mathematics 1709, 1–68. Berlín: Springer.
9. Bender, E. M. y Koller, A. (2020). Climbing towards NLU: on meaning, form, and understanding in the age of data. *Proceedings of the 58th Annual Meeting of the ACL*, 5185–5198. doi:10.18653/v1/2020.acl-main.463
10. Bendixson, I. (1902). Sur les racines d'une équation fondamentale. *Acta Mathematica*, 25, 359–365. doi:10.1007/BF02419030
11. Benedicks, M. y Carleson, L. (1991). The dynamics of the Hénon map. *Annals of Mathematics*, 133(1), 73–169. doi:10.2307/2944326
12. Berg, S. y col. (2026). Sexual dimorphism in the complete connectome of the *Drosophila* male central nervous system. *Cell*. doi:10.1016/j.cell.2026.08.015 — conjunto de datos **MaleCNS v1.0**, Janelia FlyEM, publicado 2026-06-08, licencia CC-BY, `gs://flyem-male-cns/v1.0/` (male-cns.janelia.org).
13. Berkovich, D. y Buehler, M. J. (2025). LifeGPT: topology-agnostic generative pretrained transformer model for cellular automata. *npj Artificial Intelligence*, 1, 23. doi:10.1038/s44387-025-00014-w
14. Berlin, I. (1958). *Two Concepts of Liberty: An Inaugural Lecture delivered before the University of Oxford on 31 October 1958*. Oxford: Clarendon Press. Reimpresión citada por paginación: Berlin, I. (2002). *Liberty* (ed. H. Hardy). Oxford: Oxford University Press, pp. 166–217. ISBN 9780199249893. doi:10.1093/019924989X.001.0001
15. Berrut, J.-P. y Trefethen, L. N. (2004). Barycentric Lagrange interpolation. *SIAM Review*, 46(3), 501–517. doi:10.1137/S0036144502417715
16. Black, H. S. (1934). Stabilized feed-back amplifiers. *Bell System Technical Journal*, 13(1), 1–18. doi:10.1002/j.1538-7305.1934.tb00652.x
17. Borkar, V. S. (1997). Stochastic approximation with two time scales. *Systems & Control Letters*, 29(5), 291–294. doi:10.1016/S0167-6911(97)90015-3
18. Borkar, V. S. (2002). On the lock-in probability of stochastic approximation. *Combinatorics, Probability and Computing*, 11(1), 11–20. doi:10.1017/S0963548301004953
19. Borkar, V. S. (2008). *Stochastic Approximation: A Dynamical Systems Viewpoint*. Cambridge: Cambridge University Press. ISBN 978-0-521-51592-4
20. Borkar, V. S. (2025). Stochastic approximation with two time scales: the general case. *Stochastic Processes and their Applications*, 190, 104759. doi:10.1016/j.spa.2025.104759
21. Borkar, V. S. y Meyn, S. P. (2000). The O.D.E. method for convergence of stochastic approximation and reinforcement learning. *SIAM Journal on Control and Optimization*, 38(2), 447–469. doi:10.1137/S0363012997331639
22. Borondo, J., Borondo, F., Rodríguez-Sickert, C. y Hidalgo, C. A. (2014). To each according to its degree: the meritocracy and topocracy of embedded markets. *Scientific Reports*, 4, 3784. doi:10.1038/srep03784
23. Bostrom, N. (2014). *Superintelligence: Paths, Dangers, Strategies*. Oxford: Oxford University Press. ISBN 978-0-19-967811-2
24. Brehmer, J., de Haan, P., Behrends, S. y Cohen, T. (2023). Geometric algebra transformer. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). arXiv:2305.18415
25. Bricken, T., Templeton, A., Batson, J., Chen, B., Jermyn, A. et al. (2023). Towards monosemanticity: decomposing language models with dictionary learning. *Transformer Circuits Thread*. transformer-circuits.pub/2023/monosemantic-features
26. Bridle, J. S. (1990). Probabilistic interpretation of feedforward classification network outputs, with relationships to statistical pattern recognition. En *Neurocomputing: Algorithms, Architectures and Applications*, F. Fogelman Soulié y J. Hérault (eds.), NATO ASI Series F68, 227–236. Berlín: Springer. doi:10.1007/978-3-642-76153-9_28
27. Brouwer, L. E. J. (1911). Über Abbildung von Mannigfaltigkeiten. *Mathematische Annalen*, 71(1), 97–115. doi:10.1007/BF01456931
28. Carse, J. P. (1986). *Finite and Infinite Games*. Nueva York: The Free Press. ISBN 978-1-4767-3171-1
29. Carter, I. (1999). *A Measure of Freedom*. Oxford: Oxford University Press. ISBN 0-19-829453-0. doi:10.1093/0198294530.001.0001
30. Chalmers, D. J. (2010). The singularity: a philosophical analysis. *Journal of Consciousness Studies*, 17(9-10), 7–65.
31. Chen, Z. (2026). On the interpolation effect of score smoothing in diffusion models. *Proceedings of the 14th International Conference on Learning Representations (ICLR 2026)*. arXiv:2502.19499
32. Cook, S. J., Jarrell, T. A., Brittin, C. A. y col. (2019). Whole-animal connectomes of both *Caenorhabditis elegans* sexes. *Nature*, 571, 63–71. doi:10.1038/s41586-019-1352-7
33. Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40.
34. Culik, K., II y Yu, S. (1988). Undecidability of CA classification schemes. *Complex Systems*, 2(2), 177–190.
35. Dahlquist, G. (1958). Stability and error bounds in the numerical integration of ordinary differential equations. Tesis doctoral, Uppsala.
36. Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press. ISBN 0-19-857519-X
37. Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511. doi:10.1098/rspb.1979.0081
38. Dieckmann, U. y Law, R. (1996). The dynamical theory of coevolution: a derivation from stochastic ecological processes. *Journal of Mathematical Biology*, 34(5-6), 579–612. doi:10.1007/BF02409751
39. Diekmann, O., Heesterbeek, J. A. P. y Metz, J. A. J. (1990). On the definition and the computation of the basic reproduction ratio $R_0$ in models for infectious diseases in heterogeneous populations. *Journal of Mathematical Biology*, 28, 365–382. doi:10.1007/BF00178324
40. Diekmann, O., Heesterbeek, J. A. P. y Roberts, M. G. (2010). The construction of next-generation matrices for compartmental epidemic models. *Journal of the Royal Society Interface*, 7(47), 873–885. doi:10.1098/rsif.2009.0386
41. Doran, C. y Lasenby, A. (2003). *Geometric Algebra for Physicists*. Cambridge: Cambridge University Press. ISBN 0-521-48022-1. doi:10.1017/CBO9780511807497
42. Efron, B. (2011). Tweedie's formula and selection bias. *Journal of the American Statistical Association*, 106(496), 1602–1613.
43. Elaydi, S. (2005). *An Introduction to Difference Equations* (3.ª ed.). Nueva York: Springer. doi:10.1007/0-387-27602-5
44. Elhage, N., Nanda, N., Olsson, C., Joseph, N., Mann, B., Askell, A. et al. (2021). A mathematical framework for transformer circuits. *Transformer Circuits Thread*. transformer-circuits.pub/2021/framework/index.html
45. Feigenbaum, M. J. (1978). Quantitative universality for a class of nonlinear transformations. *Journal of Statistical Physics*, 19(1), 25–52. doi:10.1007/BF01020332
46. Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control*, 21–22.
47. Ferns, N., Panangaden, P. y Precup, D. (2004). Metrics for finite Markov decision processes. *Proceedings of UAI 2004*, 162–169.
48. Fiez, T., Chasnov, B. y Ratliff, L. J. (2020). Implicit learning dynamics in Stackelberg games: equilibria characterization, convergence analysis, and empirical study. *Proceedings of the 37th International Conference on Machine Learning*, PMLR 119, 3133–3144.
49. Foerster, J., Chen, R. Y., Al-Shedivat, M., Whiteson, S., Abbeel, P. y Mordatch, I. (2018). Learning with opponent-learning awareness. *Proceedings of the 17th International Conference on Autonomous Agents and MultiAgent Systems (AAMAS)*, 122–130. arXiv:1709.04326
50. Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138. doi:10.1038/nrn2787
51. Gardner, M. (1970). Mathematical Games: the fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123.
52. Geritz, S. A. H., Kisdi, É., Meszéna, G. y Metz, J. A. J. (1998). Evolutionarily singular strategies and the adaptive growth and branching of the evolutionary tree. *Evolutionary Ecology*, 12(1), 35–57. doi:10.1023/A:1006554906681
53. Gilpin, W. (2019). Cellular automata as convolutional neural networks. *Physical Review E*, 100(3), 032402. arXiv:1809.02942 doi:10.1103/PhysRevE.100.032402
54. Grattarola, D., Livi, L. y Alippi, C. (2021). Learning graph cellular automata. *Advances in Neural Information Processing Systems*, 34, 20983–20994. arXiv:2110.14237
55. Gurnee, W., Sofroniew, N., Pearce, A., Piotrowski, M., Kauvar, I. et al. (2026). Verbalizable representations form a global workspace in language models. *Transformer Circuits Thread*. transformer-circuits.pub/2026/workspace/index.html
56. Gödel, K. (1931). Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I. *Monatshefte für Mathematik und Physik*, 38, 173–198. doi:10.1007/BF01700692
57. Hatamizadeh, A., Choi, Y. y Kautz, J. (2026). Gated DeltaNet-2: decoupling erase and write in linear attention. *arXiv preprint*. arXiv:2605.22791
58. Hautus, M. L. J. (1969). Controllability and observability conditions of linear autonomous systems. *Indagationes Mathematicae*, 72, 443–448.
59. Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *Proceedings of the National Academy of Sciences*, 106(26), 10570–10575. doi:10.1073/pnas.0900943106
60. Hidalgo, C. A., Klinger, B., Barabási, A.-L. y Hausmann, R. (2007). The product space conditions the development of nations. *Science*, 317(5837), 482–487. doi:10.1126/science.1144581
61. Horn, R. A. y Johnson, C. R. (1991). *Topics in Matrix Analysis*. Cambridge: Cambridge University Press. doi:10.1017/CBO9780511840371
62. Isaacs, R. (1965). *Differential Games*. Nueva York: Wiley. ISBN 0-471-42860-4
63. Jakobson, M. V. (1981). Absolutely continuous invariant measures for one-parameter families of one-dimensional maps. *Communications in Mathematical Physics*, 81(1), 39–88. doi:10.1007/BF01941800
64. Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630. doi:10.1103/PhysRev.106.620
65. Ji, Z. (2026). CliffordNet: all you need is geometric algebra. *arXiv preprint*. arXiv:2601.06793
66. Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136. doi:10.2307/2967618
67. Kalman, R. E. (1960). On the general theory of control systems. *Proceedings of the First International Congress of the International Federation of Automatic Control*, Moscú, 481–492.
68. Kalman, R. E. (1963). Mathematical description of linear dynamical systems. *SIAM Journal on Control*, 1(2), 152–192. doi:10.1137/0301010
69. Katharopoulos, A., Vyas, A., Pappas, N. y Fleuret, F. (2020). Transformers are RNNs: fast autoregressive transformers with linear attention. *Proceedings of the 37th International Conference on Machine Learning*, PMLR 119, 5156–5165. arXiv:2006.16236
70. Khalil, H. K. (2002). *Nonlinear Systems* (3ª ed.). Upper Saddle River: Prentice Hall. ISBN 978-0-13-067389-3
71. Klyubin, A. S., Polani, D. y Nehaniv, C. L. (2005). Empowerment: a universal agent-centric measure of control. *2005 IEEE Congress on Evolutionary Computation*, vol. 1, 128–135. doi:10.1109/CEC.2005.1554676
72. Kripke, S. A. (1982). *Wittgenstein on Rules and Private Language*. Cambridge, MA: Harvard University Press. ISBN 978-0-674-95401-4
73. Kubo, R. (1957). Statistical-mechanical theory of irreversible processes. I. General theory and simple applications to magnetic and conduction problems. *Journal of the Physical Society of Japan*, 12(6), 570–586. doi:10.1143/JPSJ.12.570
74. Kuznetsov, Yu. A. (2004). *Elements of Applied Bifurcation Theory* (3ª ed.). Applied Mathematical Sciences 112. Nueva York: Springer. doi:10.1007/978-1-4757-3978-7
75. Kwon, J., Dotson, C., Chen, Y. y Xie, Z. (2024). Two-timescale linear stochastic approximation: constant stepsizes go a long way. *arXiv preprint*. arXiv:2410.13067
76. Lanford, O. E., III (1982). A computer-assisted proof of the Feigenbaum conjectures. *Bulletin of the AMS (N.S.)*, 6(3), 427–434. doi:10.1090/S0273-0979-1982-15008-X
77. Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37. doi:10.1016/0167-2789(90)90064-V
78. Larsen, K. G. y Skou, A. (1991). Bisimulation through probabilistic testing. *Information and Computation*, 94(1), 1–28. doi:10.1016/0890-5401(91)90030-6
79. Letcher, A., Foerster, J., Balduzzi, D., Rocktäschel, T. y Whiteson, S. (2019). Stable opponent shaping in differentiable games. *International Conference on Learning Representations (ICLR)*. arXiv:1811.08469
80. Levenshtein, V. I. (1966). Binary codes capable of correcting deletions, insertions, and reversals. *Soviet Physics Doklady*, 10(8), 707–710.
81. Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
82. Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
83. Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen (rev. *Littlewood's Miscellany*, Cambridge University Press, 1986). ISBN 0-521-33702-X
84. Liu, J., Elflein, S., Litany, O., Gojcic, Z. y Li, R. (2026). Test-time training with KV binding is secretly linear attention. *Proceedings of the 43rd International Conference on Machine Learning (ICML 2026)*. arXiv:2602.21204
85. Lozinskii, S. M. (1958–59). Error estimate for numerical integration of ordinary differential equations. *Izvestiya Vysshikh Uchebnykh Zavedenii. Matematika*.
86. Luft, J. y Ingham, H. (1955). The Johari window, a graphic model of interpersonal awareness. *Proceedings of the Western Training Laboratory in Group Development*. Los Ángeles: UCLA.
87. MacFarlane, A. G. J. y Postlethwaite, I. (1977). The generalized Nyquist stability criterion and multivariable root loci. *International Journal of Control*, 25(1), 81–127. doi:10.1080/00207177708922217
88. Marcotte, S., Gribonval, R. y Peyré, G. (2025). Transformative or Conservative? Conservation laws for ResNets and Transformers. *ICML 2025* (PMLR 267). arXiv:2506.06194. doi:10.48550/arXiv.2506.06194
89. Mazumdar, E., Ratliff, L. J. y Sastry, S. S. (2020). On gradient-based learning in continuous games. *SIAM Journal on Mathematics of Data Science*, 2(1), 103–131. doi:10.1137/18M1231298
90. Meng, K., Bau, D., Andonian, A. y Belinkov, Y. (2022). Locating and editing factual associations in GPT. *Advances in Neural Information Processing Systems* 35 (NeurIPS 2022). arXiv:2202.05262
91. Merrill, W. y Sabharwal, A. (2023). The parallelism tradeoff: limitations of log-precision transformers. *Transactions of the ACL*, 11, 531–545. doi:10.1162/tacl_a_00562
92. Mescheder, L., Geiger, A. y Nowozin, S. (2018). Which training methods for GANs do actually converge? *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 3481–3490.
93. Mescheder, L., Nowozin, S. y Geiger, A. (2017). The numerics of GANs. *Advances in Neural Information Processing Systems (NeurIPS)*, 30. arXiv:1705.10461
94. Milner, R. (1989). *Communication and Concurrency*. Hemel Hempstead: Prentice Hall. ISBN 978-0-13-114984-7
95. Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130. arXiv:adap-org/9303003
96. Monderer, D. y Shapley, L. S. (1996). Potential games. *Games and Economic Behavior*, 14(1), 124–143. doi:10.1006/game.1996.0044
97. Mordvintsev, A., Randazzo, E., Niklasson, E. y Levin, M. (2020). Growing neural cellular automata. *Distill*, 5(2), e23. doi:10.23915/distill.00023
98. Neubert, M. G. y Caswell, H. (1997). Alternatives to resilience for measuring the responses of ecological systems to perturbations. *Ecology*, 78(3), 653–665. doi:10.1890/0012-9658(1997)078[0653:ATRFMT]2.0.CO;2
99. Nyquist, H. (1932). Regeneration theory. *Bell System Technical Journal*, 11(1), 126–147. doi:10.1002/j.1538-7305.1932.tb02344.x
100. O'Donnell, R. (2014). *Analysis of Boolean Functions*. Cambridge: Cambridge University Press. doi:10.1017/CBO9781139814782
101. Omohundro, S. M. (2008). The basic AI drives. En *Proceedings of the First Conference on Artificial General Intelligence*, Frontiers in Artificial Intelligence and Applications, vol. 171. Ámsterdam: IOS Press.
102. Opial, Z. (1967). Weak convergence of the sequence of successive approximations for nonexpansive mappings. *Bulletin of the American Mathematical Society*, 73(4), 591–597. doi:10.1090/S0002-9904-1967-11761-0
103. Oseledets, V. I. (1968). A multiplicative ergodic theorem. Lyapunov characteristic numbers for dynamical systems. *Transactions of the Moscow Mathematical Society*, 19, 197–231.
104. Page, L., Brin, S., Motwani, R. y Winograd, T. (1999). *The PageRank Citation Ranking: Bringing Order to the Web*. Stanford InfoLab Technical Report 1999-66.
105. Park, D. (1981). Concurrency and automata on infinite sequences. En *Theoretical Computer Science (5th GI-Conference)*, LNCS 104, 167–183. Berlín: Springer. doi:10.1007/BFb0017309
106. Parr, T., Pezzulo, G. y Friston, K. (2025). Beyond Markov: transformers, memory, and attention. *Cognitive Neuroscience*. doi:10.1080/17588928.2025.2484485
107. Pattanaik, P. K. y Xu, Y. (1990). On ranking opportunity sets in terms of freedom of choice. *Recherches Économiques de Louvain*, 56(3-4), 383–390. doi:10.1017/S0770451800043955
108. Plomp, R. y Levelt, W. J. M. (1965). Tonal consonance and critical bandwidth. *The Journal of the Acoustical Society of America*, 38(4), 548–560. doi:10.1121/1.1909741
109. Price, G. R. (1970). Selection and covariance. *Nature*, 227, 520–521. doi:10.1038/227520a0
110. Pustejovsky, J. (2026). Toward a functional geometric algebra for natural language semantics. *arXiv preprint*. arXiv:2604.25902
111. Pérez, J., Barceló, P. y Marinković, J. (2021). Attention is Turing-complete. *Journal of Machine Learning Research*, 22(75), 1–35. (Versión previa: arXiv:1901.03429, 2019.)
112. Rafailov, R., Sharma, A., Mitchell, E., Manning, C. D., Ermon, S. y Finn, C. (2023). Direct preference optimization: your language model is secretly a reward model. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). arXiv:2305.18290
113. Ramsauer, H., Schäfl, B., Lehner, J., Seidl, P., Widrich, M., Gruber, L. et al. (2020). Hopfield networks is all you need. *arXiv preprint*. arXiv:2008.02217
114. Ratliff, L. J., Burden, S. A. y Sastry, S. S. (2016). On the characterization of local Nash equilibria in continuous games. *IEEE Transactions on Automatic Control*, 61(8), 2301–2307. doi:10.1109/TAC.2016.2583518
115. Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
116. Ruhe, D., Brandstetter, J. y Forré, P. (2023). Clifford group equivariant neural networks. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). arXiv:2305.11141
117. Rumsfeld, D. (2002). DoD news briefing (12 de febrero de 2002) — origen de la frase "known unknowns" (el objeto formal es de Luft e Ingham, 1955). Departamento de Defensa de EE. UU., transcripción oficial.
118. Rutten, J. J. M. M. (2000). Universal coalgebra: a theory of systems. *Theoretical Computer Science*, 249(1), 3–80. doi:10.1016/S0304-3975(00)00056-6
119. Salge, C., Glackin, C. y Polani, D. (2014). Empowerment — an introduction. En M. Prokopenko (ed.), *Guided Self-Organization: Inception*, 67–114. Berlín: Springer. arXiv:1310.1863 doi:10.1007/978-3-642-53734-9_4
120. Sarkar, D. y Aggarwal, V. (2026). Nonlinear two-time-scale stochastic approximation: a sharp phase transition and how to beat it. *arXiv preprint*. arXiv:2606.14488
121. Sato, Y. y Crutchfield, J. P. (2003). Coupled replicator equations for the dynamics of learning in multiagent systems. *Physical Review E*, 67(1), 015206(R). doi:10.1103/PhysRevE.67.015206
122. Savcisens, G., Eliassi-Rad, T., Hansen, L. K., Mortensen, L. H., Lilleholt, L., Rogers, A., Zettler, I. y Lehmann, S. (2024). Using sequences of life-events to predict human lives. *Nature Computational Science*, 4(1), 43–56.
123. Schelling, T. C. (1960). *The Strategy of Conflict*. Cambridge, MA: Harvard University Press. ISBN 978-0-674-84031-7
124. Schmidhuber, J. (2003). Gödel machines: self-referential universal problem solvers making provably optimal self-improvements. Technical Report IDSIA-19-03. arXiv:cs/0309048
125. Sen, A. (1985). *Commodities and Capabilities*. Amsterdam: North-Holland. ISBN 0-444-87730-2
126. Sen, A. (1992). *Inequality Reexamined*. Oxford: Clarendon Press / Cambridge, MA: Harvard University Press. ISBN 0-19-828334-2
127. Sethares, W. A. (2005). *Tuning, Timbre, Spectrum, Scale* (2ª ed.). Londres: Springer. ISBN 978-1-85233-797-1
128. Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656. doi:10.1002/j.1538-7305.1948.tb01338.x
129. Shen, H. y Chen, T. (2022). A single-timescale analysis for stochastic approximation with multiple coupled sequences. *Advances in Neural Information Processing Systems* 35 (NeurIPS 2022). arXiv:2206.10414
130. Sipper, M. (1997). *Evolution of Parallel Cellular Machines: The Cellular Programming Approach*. LNCS 1194. Berlín: Springer. ISBN 978-3-540-62613-8
131. Sugden, R. (1993). Welfare, resources, and capabilities: a review of *Inequality Reexamined* by Amartya Sen. *Journal of Economic Literature*, 31(4), 1947–1962.
132. Sugden, R. (1998). The metric of opportunity. *Economics and Philosophy*, 14(2), 307–337. doi:10.1017/S0266267100003874
133. Tesfaldet, M., Nowrouzezahrai, D. y Pal, C. (2022). Attention-based neural cellular automata. *Advances in Neural Information Processing Systems*, 35. arXiv:2211.01233
134. Teuscher, C. (2022). Revisiting the edge of chaos: again? *BioSystems*, 218, 104693. doi:10.1016/j.biosystems.2022.104693
135. Theocharis, R. D. (1960). On the stability of the Cournot solution on the oligopoly problem. *The Review of Economic Studies*, 27(2), 133–134. doi:10.2307/2296135
136. Turing, A. M. (1936/37). On computable numbers, with an application to the Entscheidungsproblem. *Proceedings of the London Mathematical Society*, s2-42(1), 230–265. doi:10.1112/plms/s2-42.1.230
137. Van Hees, M. (1998). On the analysis of negative freedom. *Theory and Decision*, 45(2), 175–197. doi:10.1023/A:1004938512267
138. Van Hees, M. (2004). Freedom of choice and diversity of options: some difficulties. *Social Choice and Welfare*, 22(1), 253–266. doi:10.1007/s00355-003-0285-z
139. Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
140. Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30. arXiv:1706.03762
141. Wagner, R. A. y Fischer, M. J. (1974). The string-to-string correction problem. *Journal of the ACM*, 21(1), 168–173. doi:10.1145/321796.321811
142. Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186. doi:10.1214/aoms/1177731118
143. Wald, A. y Wolfowitz, J. (1948). Optimum character of the sequential probability ratio test. *Annals of Mathematical Statistics*, 19(3), 326–339. doi:10.1214/aoms/1177730197
144. Weco (2026). AIDE²: the first evidence of recursive self-improvement. *Entrada de blog, no revisada por pares*, 14 de julio de 2026. weco.ai/blog/first-evidence-of-recursive-self-improvement
145. Weinberger, N. y Shayevitz, O. (2018/2019). Self-predicting Boolean functions. *Presentado en ITA 2018 e ISIT 2018*. arXiv:1801.04103
146. Winding, M. y col. (2023). The connectome of an insect brain. *Science*, 379(6636), eadd9330. doi:10.1126/science.add9330 — matrices de adyacencia de *Supplementary Data S1*.
147. Wittgenstein, L. (1953). *Philosophical Investigations* (trad. G. E. M. Anscombe). Oxford: Blackwell. (4ª ed.: ISBN 978-1-4051-5928-9)
148. Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D*, 10(1–2), 1–35. doi:10.1016/0167-2789(84)90245-8
149. Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media. ISBN 1-57955-008-8
150. Wolfram, S. (2026). Games between programs: the ruliology of competition. *Blog post, no revisado por pares*, 28 de junio de 2026. writings.stephenwolfram.com/2026/06/games-between-programs-the-ruliology-of-competition/
151. Wolfram, S. (2026). Towards a theory of bugs: the ruliology of the unexpected. *Blog post, no revisado por pares, verificado por búsqueda indirecta, no por fetch directo*, 21 de julio de 2026. writings.stephenwolfram.com/2026/07/towards-a-theory-of-bugs-the-ruliology-of-the-unexpected/
152. Wolpert, D. H. y Macready, W. G. (1997). No free lunch theorems for optimization. *IEEE Transactions on Evolutionary Computation*, 1(1), 67–82. doi:10.1109/4235.585893
153. Wolpert, D. H. y Macready, W. G. (2005). Coevolutionary free lunches. *IEEE Transactions on Evolutionary Computation*, 9(6), 721–735. doi:10.1109/TEVC.2005.856205
154. Yudkowsky, E. (2013). *Intelligence Explosion Microeconomics*. Machine Intelligence Research Institute.
155. Zhai, S., Likhomanenko, T., Littwin, E., Busbridge, D., Ramapuram, J., Zhang, Y., Gu, J. y Susskind, J. M. (2023). Stabilizing transformer training by preventing attention entropy collapse. *Proceedings of the 40th International Conference on Machine Learning*, PMLR 202, 40770–40803. arXiv:2303.06296
156. Zhang, S. et al. (2024/2025). Intelligence at the edge of chaos. *International Conference on Learning Representations* (ICLR 2025). arXiv:2410.02536
157. Zhou, C., Li, H., Liu, Y., Lin, J., Ge, D. y Ye, Y. (2026). OSDN: improving delta rule with provable online preconditioning in linear attention. *arXiv preprint*. arXiv:2605.13473

## Material suplementario

Los artefactos y guiones que sostienen los números citados como "regenerable" o
"verificable" tiene un artefacto concreto detrás, listado acá — el único lugar del
documento donde se nombran rutas del repositorio de desarrollo en prosa (aparte de las
rutas de imagen de las Figuras 1 y 2, necesarias para que las figuras se muestren):

- **Verificación mecánica en Coq** (§6.4): el detalle archivo por archivo — qué prueba
  cada resultado, con qué hipótesis — vive en `sources/coq-verification-table.md`; el
  código fuente en `coq/theories/`.
- **Desarrollo completo de Apéndice H** (H.5–H.7, H.8, condensados en el cuerpo del
  apéndice a su enunciado y alcance): `sources/apendice-h-detalles-2026-08-31.md`.
- **Figura 2** (los cuatro regímenes de Wolfram): `analysis/fig_ca_regimes.py`.
- **Apéndice J** (la instancia *softmax* leída, el *Lewin-former*):
  `analysis/lewin_former.py`, `analysis/run_sweep.py`, los datos de barrido en
  `artifacts/lewin_sweep_lambda_prime.json` y `artifacts/lewin_sweep_mu_prime.json`, y la versión
  interactiva, que se **genera** con `analysis/build_lewin_lab.py` (el HTML resultante es un producto de build y por eso no vive en el repositorio).
- **§5, ítem 11(b)** (el contraejemplo en $n=5$ a las dos lecturas, con certificado en
  aritmética exacta): `analysis/usp_small_counterexample.py`.
- **La banda de $T_c=\sigma_{\min}(C)$ sobre sustrato externo** (§5, fila «repertorio
  compartido no implica identidad compartida»; Apéndice K.13): `analysis/connectome_probe.py`
  y `analysis/connectome_tc_probe.py`, con los artefactos
  `artifacts/connectome_tc_probe.json` (bancos sintéticos) y
  `artifacts/connectome_tc_probe_larval_block.json`,
  `artifacts/connectome_tc_probe_larval_full_d4.json`,
  `artifacts/connectome_tc_probe_larval_full_settle.json`,
  `artifacts/connectome_tc_probe_malecns_block.json` (conectomas reales), más
  `artifacts/connectome_probe_worm.json`, `artifacts/connectome_probe_larval.json` y
  `artifacts/connectome_probe_malecns.json`.
  **Los datos son de terceros y se citan con su identificador**: conectoma larval de
  *Drosophila* de Winding y col. (2023), doi:10.1126/science.add9330; MaleCNS v1.0 de
  Janelia FlyEM (Berg y col., 2026), doi:10.1016/j.cell.2026.08.015, `gs://flyem-male-cns/v1.0/`,
  CC-BY; *C. elegans* de Cook y col. (2019), doi:10.1038/s41586-019-1352-7. **Alcance del
  uso**: el conectoma entra sólo como **matriz de repertorio** $C$ —la ley bajo prueba usa
  únicamente su centrado—, de modo que lo externo es que $C$ venga de cableado medido y no
  de un generador; no se predice ni se mide ninguna observable del animal.
- **Apéndice F.6.1** (LifeGPT: censo de cabezas, ablaciones y barrido de temperatura sobre
  los pesos públicos de Berkovich y Buehler 2025): `analysis/lifegpt_probe.py`, con el
  artefacto `artifacts/lifegpt_probe.json`; la cota de margen de recolección está en
  `coq/theories/SoftmaxGatherMargin.v`.
- **Apéndice F.6 y Proposición 21** (el puente AC→atención, verificado numéricamente;
  la identidad del operador de ruido y sus dos consecuencias): `analysis/ca_bridge_sweep.py`,
  `analysis/ca_bridge_general_neighborhood.py` y `analysis/ca_bridge_noise_operator.py`, con
  sus salidas en `artifacts/ca_bridge_sweep.json`, `artifacts/ca_bridge_general_neighborhood.json`
  y `artifacts/ca_bridge_noise_operator.json`. La mitad de positividad de (ii) está mecanizada
  en `coq/theories/Proposicion21RuidoPositividad.v`, reutilizando la derivada y cotas
  algebraicas de $\tanh$ que `coq/theories/RelaxationGlobalContraction.v` ya tenía, para otro
  propósito. El barrido de nivel de Fourier promedio —cuya lectura como criterio está
  refutada (§5, ítem 11(b))— y el Corolario 6 (cierre de
  Apéndice L.4): `analysis/balanced_rule_level_distribution.py`,
  `artifacts/balanced_rule_level_distribution.json`,
  `analysis/coordinate_separable_rules.py`, `artifacts/coordinate_separable_rules.json`.
  La forma cerrada de la covarianza sobre las claves de cubo (Observación 16) y su límite
  de Chow: `analysis/covarianza_fourier_cubo.py`. La identidad influencia = tasa de
  *damage spreading*, sobre las 256 reglas: `analysis/influencia_damage_spreading.py`.
  La lectura de canal binario simétrico: `analysis/noise_operator_bsc_channel.py`,
  `artifacts/noise_operator_bsc_channel.json`. El Corolario 6 a $n$ general (verificado
  $n=9,15$): `analysis/corolario6_general_n.py`, `artifacts/corolario6_general_n.json`. La
  instancia concreta del Corolario 6 (Regla 30, $T=2$) está mecanizada en
  `coq/theories/Corolario6InstanciaRegla30.v`, sin hipótesis sin probar: la identidad de
  factorización de (i) está probada, no asumida, en
  `coq/theories/Proposicion21iInstanciaRegla30.v`.
- **§5, ítem 1** (el gap espectral de la cadena de Markov de co-adaptación de reglas, la
  ruta discreta candidata para el Teorema 1): `analysis/rule_coadaptation_spectral_gap.py`,
  con su salida en `artifacts/rule_coadaptation_spectral_gap.json`.

---
