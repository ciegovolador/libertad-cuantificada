---
title: "Libertad cuantificada y reglas de autómatas"
date: "30 de octubre de 2026"
lang: es
---

## Resumen

Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por su entorno, y
que puede seguir siendo uno mismo mientras tanto. La idea viene de la teoría de campo de Kurt Lewin: lo
que alguien hace depende a la vez de quién es y de su entorno. Formalizada con dos elecciones ajenas a Lewin, valencia bilineal y pesos exponenciales, la
idea da la fórmula de atención de los modelos de lenguaje.

La libertad de un jugador $P$ acoplado a su entorno $E$ tiene dos componentes con su umbral, y
ninguna se lee mirando hacia adentro. La **libertad-de-meta** es
$\mathcal{L}=1-\gamma$, con $\gamma$ lo que se aleja la meta por cada empujón extra. Se mide
empujando y observando la respuesta; si el entorno cancela el esfuerzo, conviene cambiar el juego,
no empujar más. La **libertad-de-continuación** dice si el estado del jugador se preserva,
se disuelve o explota. Se mide perturbando una vez y mirando si vuelve, porque el fin no
es ganar sino seguir jugando.

**Qué es nuevo.** Las dos libertades se miden, con teoremas mecanizados en Coq. Dos niveles de
esfuerzo estiman $\gamma$ con sesgo acotado por la curvatura de la reacción. Con curvatura
chica, repetir la medición decide de qué lado del umbral está el campo. En la primera instancia
*softmax* medida, la libertad-de-meta sola no distingue un entorno que no reacciona de uno dominado.
En un juego fuertemente monótono cuya rotación deja quieto un modo lento, el paso acota la pendiente
de la reacción por el margen de continuación, $\gamma(1-|\lambda|)\le\eta$. La instancia mide
también una lectura de la socialización: la cultura adopta la identidad transmitida si la
transmisión supera la disolución de la norma, $R_0>1$. Queda abierta la **estabilidad rápida**
para dos jugadores *softmax* acoplados en general: que, con las reglas quietas, el estado vuelva a
un equilibrio. Sin ella el entorno no tiene curva de reacción ni hay $\gamma$ que medir.

Un segundo hilo pregunta qué reglas sobreviven al suavizarlas. Con claves en los vértices normalizados
de un cubo, la atención a temperatura $T$ es el operador de ruido del análisis booleano (O'Donnell,
2014). Con ese diccionario se leen dos resultados de Weinberger y Shayevitz (2018/19). Las reglas
lineales se recuperan a toda temperatura. Las que se factorizan como una vecina por una función no
balanceada y no constante de las demás fallan en algún vecindario a temperatura alta.

---

<!-- id: 927c002a-30bf-48f6-8ce2-79bf659ecf36 -->
## 1. Introducción

¿Puede definirse la libertad con precisión, y no sólo invocarse? La lectura habitual es
estática: alguien es libre si nada se lo impide. Esa lectura falla en los dos sentidos. Hay campos
sin ningún muro visible donde todo esfuerzo se cancela. Hay campos que se sienten cerrados
y ceden.

La idea viene de la teoría de campo de Kurt Lewin (1936): la conducta es función a la vez de la
persona y de su entorno, $B=f(P,E)$, y Lewin dejó «campo», «fuerza» y «barrera» como nociones
cualitativas. La tesis es que, hecho preciso y dinámico, ese campo deja definir la libertad para
sistemas acoplados. Lo que la decide no es la distancia ni la presencia de barreras sino
**cómo responde el entorno cuando uno empuja**. De ahí salen dos cantidades distintas. Cada una tiene un umbral que vale $1$:

- la **libertad-de-meta** $\mathcal{L} = 1 - \gamma$, donde $\gamma = u'(v)$ es la pendiente
  de la reacción $u$ del entorno al esfuerzo propio $v$: ¿puede el jugador cambiar el mundo?
- la **libertad-de-continuación**: ¿puede seguir siendo uno mismo mientras lo intenta? Continuar es
  no caer ni en la disolución ni en la explosión. Su umbral es que una perturbación ni
  crezca ni se apague, un factor de amplificación $|\lambda|=1$ por paso. El §4 lo precisa para
  sistemas de varias dimensiones y para el régimen no lineal, y dice cuándo volver al equilibrio
  es sostenerse y cuándo es disolverse. El fin de cada jugador no es ganar sino seguir jugando
  (Carse, 1986).

En este marco la persona es un **vector** $p$ y el entorno una **matriz** $E$; una red *es*
una matriz. Esa es la distinción **individuo ↔ estructura**: $p$ es el objeto de la
**psicología computacional** y $E$ el de la **sociología computacional** y la ciencia de
redes (§6.2). El formalismo $(V\cdot N)/C$ —lo que uno
quiere y necesita, $V\cdot N$, sobre sus condiciones materiales, $C$ (§2.1)— las une: un
individuo-vector que atiende a una estructura-matriz, con libertad **medible**. Como lectura,
no como resultado, ofrece un lenguaje para la tensión agencia ↔ estructura. La pregunta de la
socialización toma forma ahí: si la identidad que una persona transmite supera la tasa con que la
norma la disuelve, $R_0>1$, la cultura del entorno la adopta —lo que el marco lee como liderazgo—. Si no, la
disuelve —socialización— (§4.6: una lectura, con su instrumento medido). El ciclo de Lewin
—descongelar, mover, recongelar— también tiene forma. Si el estado vuelve con una contracción
uniforme y las reglas aprenden despacio frente a ella, lo que se mueve queda acotado por cuánto se lo sacó del equilibrio (Observación 26).

**Un segundo hilo: reglas explicables, y cuáles sobreviven al suavizarlas.** Un **autómata
celular clásico** —Conway, Regla 30, Regla 90— es
el caso todo-o-nada de la misma fórmula (§2.3). En el Juego de la Vida (*Game of Life*) un *glider*, que se
mueve sin dejar de ser el mismo patrón, es la imagen de la segunda libertad sin margen. Sigue
siendo él mismo mientras nada lo toca, y todo empujón de una celda que lo toque lo deshace. La
pregunta es otra: dada una regla, ¿qué propiedades garantizan que el redondeo por temperatura la
recupera exactamente, para qué reglas falla, y por qué? Con claves en los vértices de un cubo,
el kernel de atención a temperatura $T$ es el operador de ruido del análisis de funciones
booleanas (Proposición 21, Apéndice L.4). Con él se leen desde la atención dos resultados de
Weinberger y Shayevitz (2018/19). Las reglas lineales se recuperan a toda temperatura. Una regla
que es una vecina por una función no balanceada y no constante de las demás falla a temperatura
alta en algún vecindario (Corolario 6, Apéndice L.4). La clasificación general queda abierta (Apéndice N).

**Cuando las reglas también cambian.** Si cada jugador reescribe su propia regla mientras el otro
reescribe la suya, aparece una escala más lenta, el **juego lento de reglas**. Si la capa rápida es
estable, el espectro del Jacobiano del juego decide su estabilidad local (Teorema 1, Apéndice K.7). Es el aparato que hace medibles las dos libertades
en ese régimen, no una tercera libertad.

Las demostraciones están enteras en los apéndices. Las marcas ⊢, ◐ y ∅ dicen si un resultado está
mecanizado en Coq por completo, en parte o no. ∅ dice sólo que no hay archivo Coq, no que falte la
demostración. El Apéndice O las da resultado por resultado. El Apéndice A da los símbolos. Los apéndices largos se leen también como monografías compañeras, con la misma numeración. Son el
juego lento (K, L.1–L.2), las reglas de autómatas (E, F, L.3–L.4), la instancia medida (J) y las
lecturas (H, M). El aparato reúne A, I, N y O.

<!-- id: 603d8e61-c6a6-4e3f-ad64-59b56a1a0ca0 -->
## 2. Preliminares: el campo, la conducta y el juego acoplado

**Ancla intuitiva.** El "campo" de Lewin, hecho preciso: la **conducta** es lo que uno quiere y necesita, repartido sobre sus condiciones. Formalizado al mínimo, ese campo es la fórmula de atención de los *transformers*. «La conducta depende de la persona y de su entorno» lo satisface toda función de los dos, así que la forma es una elección. En símbolos, la conducta es $(V\cdot N)/C$ (Definición 2).

<!-- id: 794b329a-77e5-4c7e-ad97-6d70d7634ea3 -->
### 2.1 El campo y la conducta

El vocabulario de Lewin, en una línea cada término. El **espacio vital** es la persona y su
entorno tal como existen para ella ahora. La **contemporaneidad** dice que la conducta
presente depende sólo del campo presente. Una **valencia** atrae o repele; una **tensión**
es una necesidad sin resolver; una **barrera** bloquea; la **locomoción** es el
desplazamiento.

El eslogan del que nació el proyecto es $S/C=(V\cdot N)/C$, la subjetividad sobre las
condiciones. Formalizado, no mide la libertad: *es* la conducta. La libertad sale después, de cómo
responde el entorno a esa conducta (§3, §4).

<!-- id: 66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8 -->
> **Definición 1 (campo y conducta).** Un **campo** es una tupla
> $(p, \{e_i\}_{i=1}^{R}, W_q, W_k, W_v, T)$, donde $p \in \mathbb{R}^{d_p}$ es el estado de
> la persona, $e_1,\dots,e_R \in \mathbb{R}^{d_e}$ son las regiones del entorno ($R$ regiones en total),
> $T > 0$ es una **temperatura**, y $W_q \in \mathbb{R}^{d\times d_p}$, $W_k \in \mathbb{R}^{d\times d_e}$ y
> $W_v \in \mathbb{R}^{d_v\times d_e}$ son matrices de lectura **de la persona** —sus pesos; en el juego
> lento, sus reglas (Definición 7, Apéndice K.4)—. Cada una lee algo distinto: $W_q$, aplicada al
> estado propio $p$, qué busca la persona —su necesidad—; $W_k$, aplicada a cada región, cómo la
> reconoce —sus condiciones—; y $W_v$, aplicada a cada región, qué vale para ella —sus virtudes—. La **necesidad** es $N := W_q\,p \in \mathbb{R}^d$; las **condiciones** son $C_i := W_k\,e_i \in \mathbb{R}^d$; las **virtudes**
> son $V_i := W_v\,e_i \in \mathbb{R}^{d_v}$, con $d_v = d_p$. La **valencia** de la región $i$ es
> $$\alpha_i := \langle N, C_i\rangle = (W_q\,p)^{\top}(W_k\,e_i);$$
> los **pesos** son $w_i := \exp(\alpha_i/T)/Z$ con $Z := \sum_{j=1}^{R} \exp(\alpha_j/T)$
> ($Z$: la suma normalizadora de todo lo que compite por atención, para que los pesos sumen
> 1); la **conducta** y su efecto sobre el estado son
> $$b := \sum_{i=1}^{R} w_i\,V_i, \qquad p_{t+1} = p_t + \eta\, b_t, \quad \eta > 0 \text{ (paso de aprendizaje)}.$$
> La dimensión de comparación $d$, donde se encuentran necesidad y condiciones, es independiente
> de la de valor $d_v$, como en un *transformer* estándar. La única atadura es $d_v=d_p$, para que
> $p_{t+1}=p_t+\eta b_t$ esté definida; en la Proposición 1 las claves son one-hot de dimensión
> $m$ y las virtudes, escalares. El *transformer* estándar es la instancia $T = \sqrt d$.

Cada pieza realiza un término de Lewin. La valencia es bilineal: el mismo entorno con
distinta persona da un campo distinto. Los pesos imponen la contemporaneidad: ponderan sólo
lo presente, normalizado por las condiciones que compiten. Una tensión es la distancia a un
estado-meta $p_{\mathrm{meta}}$. Una barrera es una región con $w_i \to 0$. A $T>0$ ningún peso es cero, así que una barrera dura, una
máscara, queda fuera del campo. Esa positividad es la que usa el congelamiento del juego lento
(Apéndice K.1). La locomoción es el efecto acumulado de $b$. La conducta $b$ no es una etiqueta: es un vector de
transformación que se aplica al estado, como el *output* de un modelo de lenguaje.
El vector $C_i$ es la **firma** de una región: lo que permite que la necesidad la encuentre, vía
$\alpha_i$. El vector $V_i$ es esa región **ejercida** —lo que hace cuando la atención la
selecciona, lo que el agente **quiere** de ella en la glosa de §1—, en el sentido de una
capacidad invocada. Es afín a *tool-calling*: la capacidad es del entorno; la lectura $W_v$ con que el agente la invoca y la valora es suya. A $T\to0$, con un único máximo, esa lectura es literalmente una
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
> > contenido está en el **modelado**: elegidas una valencia bilineal y una normalización
> > exponencial —elecciones, no consecuencias de Lewin—, el campo lewiniano es *exactamente*
> > la atención de producto escalar escalado (Vaswani et al., 2017).
>

Dos precisiones sobre el eslogan. Primera: la partición ingenua $(V\cdot Q)/K$ es
dimensionalmente incoherente. Las condiciones $C$ intervienen dos veces a través de **un
solo** *softmax*: en los pesos del numerador y, contraídas a escalar, en el denominador
$Z(C)$. Es una sola cantidad leída de dos formas. El argumento fija la ranura de **condiciones**, porque "$/C$" *significa* $/Z(C)$. No fija cuál de $V$ y
$N$ es el que se agrega. La asignación $V\to$ virtud, $N\to$ necesidad se apoya en la aridad
(una necesidad, $R$ virtudes) y en la Proposición 1 (la tabla de reglas es lo que se agrega),
no en la notación del eslogan. Segunda: la misma computación admite dos lecturas más, el
ciclo de codificación predictiva y el promedio térmico, alineadas término a término en el
Apéndice C; el cuerpo del texto usa sólo el vocabulario de campo.

**La identidad tiene dos partes, y esa partición $S/C$ se repite en todo el trabajo.** Se lee
como **bits y átomos**. Es una lectura de la Definición 2, no un teorema: las dos mitades leen
las mismas regiones, y las condiciones entran en las dos —como pesos en $S$, solas en
$Z(C)$—. Lo que las separa es el **papel**. La mitad $S$ suma virtudes, lo que cada región
**produce** cuando se la atiende: el lado **informacional**, *qué* computa el agente. La mitad $Z(C)$
suma sólo **cuánto encaja** cada región con la necesidad: el lado **físico**, la materia
presente tal como el agente la reconoce. En un autómata celular las condiciones son la
**forma** —las configuraciones de celdas que la regla distingue; la configuración presente
elige cuál está ahí a través de la consulta— y las virtudes, la tabla de la regla
(Apéndice F). En un modelo de lenguaje las condiciones son lo que el entorno de ejecución
(*harness*) pone delante del modelo —contexto, memoria, herramientas— leído por sus claves. La
mitad $S$ es lo que los pesos hacen con eso, y eso conecta con la escalera de memoria del Apéndice F.

**Bits y átomos no reparten dueños.** El
numerador $S=V\cdot N$ es la subjetividad del agente en el sentido de **ponderación, no de
propiedad**: es el mundo tal como este agente lo pondera. La distinción importa y el propio
formalismo la fuerza. La necesidad $N=W_qp$ es del agente, y las virtudes $V_i=W_ve_i$ son **de los
dos**: la región $e_i$ es del entorno, y la lectura $W_v$ con que el agente la valora es suya
(Definición 7). Pero esa lectura no la reescribe su propia sorpresa, el error que su
aprendizaje lento de reglas minimiza (el juego lento de §4.5). La Observación 5 (Apéndice K.4)
prueba que, sin *weight decay*, el flujo de reglas del agente **deja $W_v$ intacta**. Por eso $S$ es ponderación y no
propiedad: el agente pondera, con un criterio de valor que su propia sorpresa no mueve, un mundo
que no es suyo. El denominador $C$ son las
condiciones que el entorno le permite, y también son de los dos. La región $e_i$ es del
entorno y la clave $W_k$ con que el agente la reconoce es suya, $C_i=W_ke_i$. A diferencia de
$W_v$, esa lectura sí la reescribe su sorpresa (Observación 5).

**$S$ no es un número recalculado desde cero.** Con el entorno quieto, la atención se
redistribuye sobre un repertorio **fijo** de virtudes, al ritmo de la covarianza de
fluctuación-disipación (Apéndice C, Observación 4). El *weight decay* sólo lo achica. A temperatura
cero, el cambio es un salto entre virtudes del repertorio (Apéndice F). El repertorio mismo cambia por
dos canales: las regiones que mueve el otro jugador, y un token nuevo, que es trasfondo (Apéndice H.8).

<!-- id: 71c3ff50-b662-4b20-a910-4687d21959e8 -->
### 2.2 Dos jugadores: el juego acoplado

El entorno no es pasivo. Tiene sus propias virtudes, necesidades y condiciones; produce su
propia conducta $b^{E}$; reorganiza sus valencias en respuesta a cómo se mueve la persona.
Es un segundo jugador con la misma forma de la Definición 1. Como lectura, si la persona es la necesidad que
consulta, el entorno es el campo, o el inconsciente, que también quiere y responde. Las regiones $e_i$ que lee la
persona se leen del estado $E$ del entorno, y las que lee el entorno, del estado $p$ de la
persona (Definición 7, Apéndice K.4). Esa lectura mutua es lo que acopla a los dos.

Cada jugador se autorregula contra una **copia lenta** de sí mismo, $p'_t$ y $E'_t$: una media
móvil exponencial de su propio estado (en aprendizaje profundo, su *teacher* por media móvil).
Esa autorregulación es la **auto-destilación** del jugador. Para la persona,
$$p_{t+1} \;=\; (1-\lambda')\,p_t \;+\; \lambda'\,p'_t \;+\; \eta\, b^{P}_t(p_t, E_t),$$
y el entorno se actualiza por la forma simétrica con $(\mu', E'_t, b^{E}_t)$ en lugar de
$(\lambda', p'_t, b^{P}_t)$. Las copias lentas son medias móviles exponenciales de sus propios
jugadores,
$$p'_{t+1} = (1-\beta_P)\,p'_t + \beta_P\,p_t, \qquad
  E'_{t+1} = (1-\beta_E)\,E'_t + \beta_E\,E_t,$$
con tasas $\beta_P,\beta_E\in(0,1]$ también de diseño. Con esas cuatro ecuaciones el estado
$x=(p,p',E,E')$ tiene su mapa completo: es el $F$ sobre el que se enuncian la Definición 7,
la hipótesis de la estabilidad rápida y el Teorema 1. Los parámetros $\lambda', \mu' \ge 0$ son **de diseño**,
no cantidades medidas: $\lambda'$ es la rigidez de la **identidad** de la persona y $\mu'$
la de la **norma** del entorno; fijan las escalas de tiempo del juego. La prima distingue
estos parámetros del autovalor $\lambda$ de §4. En $[0,1]$ la actualización es una
**mezcla convexa** entre el estado y su copia lenta; con $\lambda'>1$ deja de serlo y pasa a ser
una **extrapolación** más allá de la copia lenta (sobre-corrección).

> **Nota.** $\lambda'$ y $\mu'$ fijan cómo cada jugador *defiende* su dirección contra el arrastre del otro; el acoplamiento $\gamma = u'(v)$ de §3 mide cómo el entorno *reacciona* cuando uno empuja. Son capas de modelado distintas, y su relación no se deriva aquí (Apéndice K.11, Apéndice N). La socialización de §1 tampoco la decide $\mu'$: la decide $R_0$, una razón entre dos tasas del instrumento de §4.6, distintas de estas rigideces.

Linealizando este mapa alrededor de un
punto fijo, la continuación del juego queda gobernada por el radio espectral del
Jacobiano del mapa completo (Proposición 4); el caso lineal bilateral se resuelve por completo en la
Proposición 3. En todo esto las reglas $W$ están fijas; el juego lento en que cada jugador
reescribe la suya se trata en Apéndice K. El Apéndice M propone una capa adicional, no
demostrada. Lee la interacción entre $b^P$ y $b^E$ como un producto de Clifford.

<!-- id: 4acf3771-9b2c-449f-bbc1-9f7b64d5dc70 -->
### 2.3 Un caso trabajado: Conway y las máquinas celulares

El campo de la Definición 1 no es sólo una fórmula. Tiene un ejemplo concreto donde se lo
ve correr sin ningún transformer de por medio. En un autómata celular el **tablero**
es el entorno $E$. Un **patrón** —un subconjunto de celdas— es la persona $P$. La **regla**
de cada jugador es su subjetividad $S=V\cdot N$ (la tabla de la regla es $V$ indexada por
las condiciones-vecindario) y su **forma** es $C$. Conway (el Juego de la Vida; Gardner, 1970)
es el caso más simple: una única regla fija, $B3/S23$ (nace con 3 vecinos vivos,
sobrevive con 2 o 3). La comparten ambos lados del campo: persona y entorno leen la
misma tabla.

<!-- id: b4d563a4-f4b6-4e96-a42d-92019cee816d -->
> **Proposición 1 (el autómata clásico es atención a temperatura cero).** Sea
> $\varphi: \mathsf A^{2r+1} \to \mathsf A$ la regla local de un autómata con alfabeto finito
> $\mathsf A \subset \mathbb{R}$ (p. ej. $\mathsf A = \{0,1\}$) y $2r+1$ el tamaño del vecindario ($r=1$
> para un autómata elemental como Regla 30), $m := |\mathsf A|^{2r+1}$ vecindarios posibles, y sea
> $F_{CA}$ el mapa global inducido. Codifíquese cada vecindario $i$ como
> clave one-hot $C_i = \delta_i \in \mathbb{R}^m$, con virtud $V_i := \varphi(i)$; para una
> celda cuyo vecindario actual es $i^\star$, la consulta es $N = \delta_{i^\star}$. Sea
> $G_{att}(T)$ el mapa que actualiza cada celda por
> $b(T) = \sum_i \operatorname{softmax}(\langle N, C\rangle/T)_i\,V_i$, con **reemplazo**
> del estado (sin conexión residual). Entonces, con $\mathrm{enc}$ la codificación
> configuración → embeddings que alimenta las consultas y claves,
> $$F_{CA} \;=\; \lim_{T \to 0^+} G_{att}(T) \circ \mathrm{enc}$$
> —aplicar el autómata da lo mismo que codificar y aplicar la atención fría: en el límite, las dos
> dinámicas sobre configuraciones coinciden; también sus trayectorias, uniformemente en el número de pasos,
> si la extensión de $\mathrm{enc}$ a los tableros reales que la iteración lee es continua, uniformemente,
> en los del alfabeto (Apéndice G.11)—. Si la
> regla no es constante, no es la igualdad puntual $F_{CA}=G_{att}(T_0)\circ\mathrm{enc}$ para ningún $T_0>0$ fijo —el softmax
> nunca es exactamente un $\arg\max$ a temperatura positiva—, sino el límite de esa
> aproximación cuando $T\to0^+$. *(Demostración: Apéndice G.11; alcance exacto, la
> métrica a $T>0$, y la generalización a Clifford: Apéndice F, Apéndice L.)*

**Qué es nuevo acá y qué no.** Una representación exacta, no aprendida, de un autómata
clásico como red neuronal no es nueva. Gilpin (2019) la prueba para cualquier autómata con
redes **convolucionales**. Que la atención blanda simule
atención dura al bajar la temperatura es de Yang, Strobl, Chiang y Angluin (2024). Con la misma forma
de teorema cambia el destino: la convolución explica el autómata con
filtros locales; la **atención** lo pone en el vocabulario de la Definición 1 —necesidad,
condiciones, virtudes—. Del cuerpo al autómata pasa la lectura $b(T)$ y lo que depende sólo de
ella. Las dos libertades se definen
sobre la actualización aditiva, y el autómata reemplaza el estado (Apéndice F): no pasan solas.

Los transformadores que computan el Juego de la Vida (LifeGPT: Berkovich y Buehler, 2025) son
modelos **entrenados**, sin enunciado de equivalencia, pero con pesos públicos, así que la
equivalencia que realizan se puede **medir**. Medida, no es la construcción de la Proposición 1:
la atención recoge **posiciones** y la regla vive repartida en las capas densas (MLP, perceptrón
multicapa). Ninguna cabeza ciega al contenido realiza la regla de la Vida, y tampoco una cuyas
claves y virtudes lean sólo el estado de cada vecina. La Proposición 1 lo logra porque
$\mathrm{enc}$ pone la configuración en la consulta. La lectura
$T\to0$ se sostiene: enfriar no daña y calentar destruye la regla (Apéndice F.6.1).

La consulta $N=\delta_{i^\star}$ es **un miembro de la propia familia de
claves** $\{C_i\}=\{\delta_i\}$ —ambas salen del mismo codificador $\mathrm{enc}$—, de modo que en
el autómata la necesidad de la celda es coincidir con su situación actual. La Proposición 16 (Apéndice L.3)
lo toma como hipótesis explícita. De
ahí se sigue que el puente **no** distingue el rol de necesidad del de condición. Quien
quiera argumentar que esa asignación está forzada debe apoyarse en el origen de la
Definición 1 —la persona es el lado que consulta, $B=f(P,E)$— y no en este puente, que es
invariante bajo el intercambio. Lo que el puente sí fuerza es la ranura de **virtud**: la
salida del autómata es la salida de la regla, luego la tabla de reglas es lo que se agrega y
no lo que se compara.

**Alcance.** La proposición se enuncia en una dimensión, pero su prueba (Apéndice G.11) no
usa la dimensión, sino que los vecindarios posibles son finitos. Vale igual en dos, para el Juego de la
Vida con $m=2^9=512$. Atención dura con claves ortonormales más una tabla de virtudes **es** una
búsqueda en diccionario. Lo que se agrega son dos imposibilidades mecanizadas y un margen
garantizado a temperatura finita (Apéndice F.6.1; verificación mecánica en el Apéndice O). En el Juego de la
Vida cada concepto del marco tiene su patrón. Un *glider* es locomoción pura: cada cuatro pasos recupera su forma una celda más allá en diagonal. Así, en un tablero cerrado sobre sí mismo y bastante grande, es un ciclo: se mueve y sigue siendo el mismo patrón, pero sin margen. Cada una de las 22 perturbaciones de una celda que lo tocan lo deshace, en tableros de 24, 32 y 48 celdas de lado (medido; Material suplementario). Un *still life*
es un punto fijo —la regla devuelve el mismo patrón, $b=p$—, y un oscilador es una órbita periódica. Una semilla es
$\langle s\rangle$, el token de nacimiento, y la extinción es $\langle/s\rangle$, el de muerte (§4.4). Más patrones, la Figura 2, la
escalera de memoria y la alineación con las clases de Wolfram están en el Apéndice F.

<!-- id: 3680067f-018e-4eb9-9463-2700e93dbe6d -->
## 3. La libertad-de-meta

**Ancla intuitiva.** ¿Puede el jugador cambiar el mundo a su favor? Lo decide el **acoplamiento**, cuánto más se aleja la meta por cada empujón extra de uno: si más que el empujón, uno está cautivo; si menos, empujar más acerca. No se ve quedándose quieto, pero se *mide* variando el esfuerzo (Proposición 2). En símbolos es la pendiente $\gamma = u'(v)$, con el cautiverio en $\gamma>1$.

<!-- id: feebe5cc-d460-4f50-a1c5-6f691d56e042 -->
### 3.1 Persecución y acoplamiento

Cuando la meta se mueve y responde, el problema es una persecución. Quien la mueve es el otro
jugador, que juega su propio juego. En un juego cuyo campo $G$ es fuertemente monótono, con
constante $m_G>0$, el corrimiento del equilibrio ante un empujón constante tiene susceptibilidad a
lo sumo $1/m_G$, y la parte del entorno en ese corrimiento también (Observación 25).
Con la brecha alineada, la tasa propia de la brecha, no $\gamma$, es un autovalor del mapa acoplado (§4.4). Fuera de esos dos casos
nada liga la curva a las matrices de lectura (Observación 14, Apéndice M.3), y el modelo de esta
sección es **escalar**.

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
la medida vale sólo localmente, entre discontinuidades.

La **alcanzabilidad** exige que exista un esfuerzo con $v > u(v)$: la curva de reacción
debe cruzar por debajo de la diagonal de $45°$. La pregunta operativa es otra: qué pasa
cuando uno empuja más fuerte. La decide el signo de $1 - \gamma$ (Figura 1):

| Régimen | Condición | Al acelerar | Imagen |
|---|---|---|---|
| Zenón | $\gamma < 1$ | la brecha cierra más rápido | Aquiles y la tortuga: la serie de etapas de Zenón suma un tiempo finito; si además $v>u(v)$, con $\dot s=-r$ constante la brecha se cierra en $s_0/r$ |
| Cinta | $\gamma = 1$ | no cambia nada | escalera mecánica que baja al paso de quien sube |
| Reina Roja | $\gamma > 1$ | cierra más lento o se abre | el entorno acelera más que quien lo persigue; "correr para quedarse en el mismo lugar" es su frontera, la cinta |

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\gamma$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\gamma$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=78%}

<!-- id: ecba2324-fd38-45c6-b2a8-36f6a53ed2d0 -->
> **Definición 4 (libertad-de-meta).** En las condiciones de la Definición 3, la
> **libertad-de-meta** de una persona respecto de una meta —uno de los dos ejes, no la
> libertad sin más— en un campo dado y en un punto de operación $v$, es
> $$\mathcal{L}(v) := r'(v) = 1 - \gamma(v),$$
> el progreso neto que compra cada unidad de esfuerzo. **El signo de $\mathcal{L}$ es la
> tricotomía, y su valor el grado**: $\mathcal{L}>0$ es libre y dice cuánto ($\gamma<1$);
> $\mathcal{L}=0$ es la cinta ($\gamma=1$); $\mathcal{L}<0$ es cautivo y dice cuánto
> ($\gamma>1$, el esfuerzo se vuelve en contra). El grado es $1-\gamma$ **con su signo**,
> no su magnitud: tomar magnitud daría el mismo número a condiciones opuestas —$\gamma=0$,
> entorno inerte, y $\gamma=2$, cautivo, dan ambos $|1-\gamma|=1$—.

**Por qué el umbral $\gamma=1$ significa algo.** El acoplamiento $\gamma$ es un cociente entre la respuesta
del entorno y el esfuerzo propio, así que una relectura de las unidades lo reescala. Si $u$ y $v$
se miden en unidades distintas, con razón de escala $c>0$, el $\gamma$ leído pasa a ser
$c\gamma$. La cantidad es invariante para todo juego **si y sólo si** (en adelante, syss) las dos se miden en la misma unidad —un $\gamma=0$ aislado no cambia nunca—.
Sin esa conmensurabilidad el **signo** de $\mathcal{L}$ puede darse vuelta: hay juegos con
$\gamma=1/2$ —libres— que en otras unidades se leen $\gamma=2$ —cautivos—. Lo que fuerza la
conmensurabilidad es la resta de la Definición 3: $\dot s = u - v$ sólo tiene sentido si ambos
términos son la misma clase de cantidad. Con unidades comunes **todo** valor de $\gamma$ es
invariante, de modo que la invariancia sola no elige el $1$. Lo que lo elige es la misma resta:
la tasa de cierre es $r=v-u$ y su pendiente es $1-\gamma$. El valor $\gamma=1$ es la pendiente de la
diagonal $u=v$, donde empujar más deja de cambiar la tasa (mecanizado, con el contraejemplo de
signo: Apéndice O).

Esa tricotomía por signo es también una **taxonomía de campos** —libres, de cinta,
cautivos—, y es la que el Apéndice E lleva a los sistemas guiados por reglas. La lectura es
literal también donde el campo ayuda ($\gamma<0$): cada unidad de esfuerzo compra **más** de
una unidad de progreso, y $\mathcal{L}>1$ lo dice. Lo que no compra es **continuación**, el otro
eje. En el juego bilateral discreto, cuando la persona traslada uno a uno el
esfuerzo observado (Corolario 1), con $\gamma<-1$ el destino es oscilación creciente y escape, igual
de inestable que $\gamma>1$ desde el otro lado. Los dos ejes no se corrigen entre sí: se
miden aparte.

<!-- id: 19fa57a4-d2bb-4a5a-aa8e-80fd6175f0a2 -->
### 3.2 La libertad no se siente; se mide

<!-- id: 35364ed1-13ac-413e-abb4-b55e4dc26f5a -->
> **Observación 2 (no identificabilidad a esfuerzo constante).** A esfuerzo constante
> $v_0$ se observa $\dot s = u(v_0) - v_0$: el valor de la reacción en un punto, nada de su
> pendiente. Una persecución a velocidad fija no puede distinguir Zenón de Reina Roja.
> *(Formalización: Apéndice G.4.)*

De ahí la ilusión de sentirse atrapado siendo libre, y su recíproca. Para conocer $\gamma$
hay que variar el esfuerzo. Es el **principio de medición por perturbación**: una cantidad
sólo revela su *pendiente* variando el insumo y mirando la respuesta; a insumo constante
sólo se ve su *nivel*. La forma mínima usa dos niveles:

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
> —existencia de valor medio, no insesgadez en $v_1$; el sesgo respecto de la pendiente en $v_1$ es $\gamma(\xi)-\gamma(v_1)$, a lo sumo $M\,\Delta v$ si $|u''|\le M$, y depende de la curvatura no observada—.
> En particular, si $\gamma$ es constante en el tramo, $\hat\gamma$ es insesgado.
> *(Demostración: Apéndice G.5.)*
>
> El $\Delta v$ óptimo (*tradeoff* sesgo-varianza) queda abierto; la varianza de varias
> repeticiones y el lado del filo son el Corolario 8.

<!-- id: ad11491d-e6e5-49a2-a62b-124064b179c4 -->
> **Corolario 8 (repetir el test decide el lado).** Repítase el test de la Proposición 2
> $k+1$ veces con los mismos niveles, con errores no correlacionados entre repeticiones y
> varianza de cada estimación a lo sumo $\sigma^2$, y sea $\bar\gamma$ el promedio de las
> $k+1$ estimaciones. Si $|u''|\le M$ en $[v_1,v_2]$ y $M\,\Delta v<|\gamma(v_1)-1|$, la
> probabilidad de que $\bar\gamma$ no quede estrictamente del mismo lado de $1$ que
> $\gamma(v_1)$ es a lo sumo
> $$\frac{\sigma^2}{(k+1)\,\big(|\gamma(v_1)-1|-M\,\Delta v\big)^2},$$
> que tiende a cero con las repeticiones. El promedio tiene varianza a lo sumo
> $\sigma^2/(k+1)$, y la cota es la de Chebyshev a la distancia que el sesgo deja libre.
> *(Verificado mecánicamente en Coq: Apéndice O.)*

La lectura es directa. Si al acelerar la brecha cierra más rápido ($\Delta\dot s<0$),
$\hat\gamma<1$: campo libre. Si no cambia, filo. Si cierra más lento o se abre,
$\hat\gamma>1$: campo cautivo; conviene dejar de empujar y cambiar el juego.

**Con ruido**, la decisión "¿libre o cautivo?" tiene dos formas. Con hipótesis simples
$\gamma=\gamma_0$ contra $\gamma=\gamma_1$ y una zona de indiferencia declarada, es la prueba
secuencial de Wald (1945) en su forma exacta (Apéndice I; SPRT, *Sequential Probability Ratio
Test*, prueba de razón de probabilidad secuencial). Con un $\gamma$ continuo, el Corolario 8 da
una regla de tamaño fijo: la zona de indiferencia es el sesgo $M\Delta v$, y el error baja como
$1/(k+1)$. La versión secuencial del caso compuesto no está desarrollada aquí.

**Conocer la propia libertad cuesta**: cada sondeo desvía esfuerzo de la persecución para
comprar información; es control dual (Feldbaum, 1960–1961). **La barrera es dinámica**:
$\gamma>1$ no está en el espacio vital, donde no hay ninguna región bloqueada, sino en el
acoplamiento; el campo cancela el esfuerzo sin ningún muro. Es cautividad invisible para toda
medida de libertad negativa basada en obstáculos (Berlin, 1958/2002; Carter, 1999). Lo es porque
$\gamma$ mide interferencia atribuible a **otro agente** —el entorno como segundo jugador,
§2.2— en el sentido exacto que esa tradición exige, pero como tasa marginal, no como
conteo de barreras.

> **Prescripción algorítmica (recuperar $\mathcal{L}$ y gastarlo).** Un agente puede usar su
> libertad-de-meta $\mathcal{L}=1-\gamma$ como señal de control mediante un bucle de dos pasos:
> (1) **Sondear**: aplicar dos niveles de esfuerzo $v_1,v_2$ (p. ej., $v$ y $1.2v$) manteniendo
> el entorno estacionario, calcular $\hat\gamma=1+\Delta\dot s/\Delta v$ (Proposición 2);
> (2) **Ajustar**: si $\hat\gamma\ge 1$, reducir el esfuerzo o cambiar la estrategia de
> acción hasta que $\hat\gamma<1$, y volver a sondear. En el régimen $\gamma<1$ el esfuerzo marginal todavía cierra la
> brecha, así que aumentar gradualmente $v$ mientras $\hat\gamma$ permanece $<1$ sube el
> progreso neto hasta donde $\hat\gamma$ llega a $1$. El paso (2) recupera $\mathcal L>0$
> cambiando de estrategia; subir $v$ lo **gasta**: $\mathcal L\to0$ es su criterio de
> parada, no su objetivo, y lo que el bucle maximiza es el progreso neto.
>
> Es el control dual de arriba, hecho explícito, y no tiene garantías: el Corolario 8 asegura que repetir el
> sondeo decide el lado del filo, pero no fija el $\Delta v$ óptimo ni la convergencia del
> lazo — y, donde el entorno tiene una frontera de
> continuación, **no tiene punto fijo a través de ella**: si la reacción es plana por debajo
> de una frontera y arranca por encima con pendiente mayor que $1$, el lazo manda aumentar el
> esfuerzo por debajo de la frontera y reducirlo por encima (mecanizado, Apéndice O; la
> instancia de §4.6 es un ejemplo); que además oscile, y cómo, no está probado. Como esa pendiente de arranque es justamente lo que el test de dos
> niveles estima, el criterio se puede contrastar **antes** de confiar en el lazo.

<!-- id: 1a842e16-383c-4b47-bee7-779a7d402282 -->
## 4. La libertad-de-continuación

**Ancla intuitiva.** La **libertad-de-continuación** pregunta: ¿puede el jugador seguir siendo uno mismo mientras intenta cambiar el mundo? En el caso ideal, el entorno lo devuelve en su misma dirección, multiplicado por un factor: si el factor tiene tamaño uno, sigue siendo el mismo; si es menor, se disuelve; si es mayor, explota. En el Juego de la Vida, una configuración quieta (*still life*), un oscilador y un *glider* son imágenes de seguir siendo el mismo patrón, no instancias de la Definición 5. El *glider* muestra que esa imagen no tiene margen: un empujón de una celda que lo toque lo deshace (§2.3). Un cañón de *gliders* es la imagen de seguir jugando: posterga el fin indefinidamente (Apéndice F.3). En símbolos, el factor es un autovalor $\lambda$ y el filo es $|\lambda|=1$ —$\lambda=1$ la configuración quieta, $\lambda=-1$ el oscilador de período dos—; el caso general pide Jacobiano y exponentes de Lyapunov.

Las dos libertades tienen su umbral en $1$ y miden cosas distintas. Se **leen** sobre la
partición $S/C$ de §2.1, cada una con su ruta de la inferencia activa (Friston, 2010) para cerrar
el error: actuar sobre el mundo es la meta, persistir en $S$ es la continuación. Es una lectura:
§3 define $\gamma$ sobre un modelo escalar aparte, y las dos rutas tocan las dos mitades.

| Ruta | Revisa | En $S/C$ | Acoplamiento | Libertad |
|---|---|---|---|---|
| **Percepción** — cambiarse | el **enrutamiento**: a qué se atiende ($W_q,W_k$) | $S$ **y** $Z(C)$, a través de $\alpha$; no $W_v$, lo único sólo de $S$ (Observación 5) | $\mu'/\lambda'$: la cultura moldea la subjetividad (memes como priors; Dawkins, 1976), sin derivación (Nota de §2.2) | continuación ($\lvert\lambda\rvert$, esta sección) |
| **Acción** — cambiar el mundo | las **regiones** $e_i$: lo que hay en el mundo | $C$ **y** $S$: las mismas regiones dan condiciones y virtudes ($V_i=W_ve_i$); no las lecturas | $\gamma$: el entorno reacciona al esfuerzo | de-meta ($1-\gamma$, §3) |

Ninguna ruta es un escape libre. El entorno alcanza a $C$ reaccionando ($\gamma$) y, en la
lectura cultural de la tabla, alcanza a $S$ por transmisión (la rigidez del entorno, $\mu'$, se
instala como priors y compite con la identidad $\lambda'$). En el símil de un modelo de lenguaje, la ruta de acción vive
en los tokens y el contexto (rápido); la de percepción, en los parámetros (lento).

Cada ruta tiene su paso. Con las reglas quietas, un paso de $b$ mueve sólo el estado, que es una
región del otro jugador: lo **tangible**. El paso lento de las reglas reescribe lo **intangible**,
qué busco y cómo reconozco ($W_q$, $W_k$), y no qué valoro ($W_v$). Los dos pasos pueden correr a
la vez, y valen igual para los dos jugadores, porque $E$ tiene la forma de $p$ (§2.2).

<!-- id: 05638003-1e15-4d0b-a1c2-74ceb340a599 -->
### 4.1 El caso ideal

Un caso ideal ilumina la segunda libertad. Cuando la persona es un autovector del entorno,
$$L_E\,p = \lambda\,p,$$
el entorno la devuelve en su misma dirección, escalada por $\lambda$. En ese límite la
identidad de la persona es un modo del propio entorno. El módulo de $\lambda$ nombra los
regímenes. Con $|\lambda|<1$ el entorno la **absorbe** (socialización). Con $|\lambda|>1$
la **amplifica** (liderazgo; sin freno, escalada: Kaldor, 1934; Richardson, 1960). Con $|\lambda|=1$ la
**preserva**. El cuasi-equilibrio estacionario de Lewin, un nivel al que las fuerzas devuelven, no es
este filo neutro: es la identidad sostenida de la Proposición 4, cuyas perturbaciones se apagan.

<!-- id: a63e28d0-0f17-4805-8dc2-1264b499e795 -->
> **Definición 5 (libertad-de-continuación, caso ideal).** En el límite ideal
> $L_E\,p = \lambda\,p$ —$L_E$ es la acción lineal del entorno sobre la persona; $E$ sigue
> siendo su estado de §2.2—, la iteración escala la norma como $\|L_E^t p\,\| = |\lambda|^t\,\|p\|$.
> Con $p\neq0$, la persona **continúa** si y sólo si $|\lambda| = 1$: con $|\lambda|<1$ se disuelve y con
> $|\lambda|>1$ explota. La **libertad-de-continuación** es la capacidad de sostenerse en
> ese filo; es máxima en $|\lambda| = 1$.

El encaje perfecto es raro: casi ninguna persona es autovector de su entorno. En general el
campo la rota y la mezcla, y la identidad no está dada: se defiende. El juego de
auto-destilación de §2.2 es ese trabajo, y $\lambda'$ es la rigidez de esa defensa —con su
propio espectro (Observación 18, Apéndice K.4), que no es el $\lambda$ de esta definición—. El autovalor
nombra el límite; el caso general se trata en la Proposición 4. Medir la continuación perturbando una vez y esperando
a ver si el estado vuelve es el tiempo de retorno de la ecología (Pimm, 1984), que crece cerca
de un cambio de régimen (Scheffer et al., 2009).

**Qué es continuar fuera del caso ideal.** La Definición 5 escala a la persona alrededor del
estado degenerado $p=0$, el punto fijo de un mapa lineal, y por eso ahí continuar exige estar en
el filo. En general, continuar es lo que la clasificación de destinos del Apéndice E.1 llama la
**banda central**. En ella la órbita no termina en el vacío (disolución) ni escapa (explosión), sino que
converge a un punto fijo no degenerado, cae en un ciclo o sostiene una dinámica acotada. La
linealización admite, por lo tanto, dos lecturas, según alrededor de qué punto fijo se haga.
Alrededor del estado degenerado vale la de esta definición, y decide sólo entre quedarse y
partir: $|\lambda|<1$ es disolverse, y $|\lambda|>1$ es dejar el vacío. Qué encuentra la órbita
al dejarlo no lo decide la linealización sino los términos no lineales: en el límite lineal de
esta definición, la explosión; en un mapa que satura, una identidad. Es el caso del
instrumento de §4.6: pasado $R_0=1$ (la ganancia de transmisión sobre la disolución, definida
ahí), el estado sin cultura cede su estabilidad a una identidad en una bifurcación
transcrítica. En ella los dos equilibrios se cruzan e intercambian su estabilidad.

La segunda lectura vale alrededor de una identidad $p^*\neq0$, y es la de la Proposición 4: $\rho<1$ es que la
identidad resiste, y $1-\rho$ es su **margen de continuación**. El umbral es el mismo círculo
unidad en las dos; lo que cambia es de qué lado se continúa.

**Medir $|\lambda|$, a diferencia de $\gamma$, no exige dos niveles de esfuerzo: exige una
perturbación y esperar.** La perturbación también es un sondeo, pero uno solo. El
protocolo de dos niveles de la Proposición 2 mide $\gamma$ porque $\gamma$ es una
derivada: hace falta comparar dos esfuerzos para leer una pendiente. El módulo $|\lambda|$ no es
una derivada, es el destino de una órbita. La propia Definición 5 da su fórmula de
medición, $\|L_E^t p\,\|=|\lambda|^t\,\|p\|$. Perturbar $p$ una vez y observar la razón de
normas $\|L_E^{t+1}p\,\|/\|L_E^t p\,\|$ sobre $t$ suficientemente grande estima $|\lambda|$
directamente, como el método de la potencia. En el flujo no lineal ese rol lo cumple
$\Lambda$ (Apéndice B). La asimetría es de protocolo: una **pendiente** pide dos mediciones; un **destino asintótico**,
una perturbación y paciencia.

<!-- id: e9a1230b-872b-448b-bea4-d8dacf18720e -->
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
> **(iv)** La curva de reacción del entorno tiene pendiente $\gamma = c$, para todo $a$. Si además la
> persona traslada uno a uno el esfuerzo observado ($a = 1$), $|\lambda_\pm| = \sqrt{|\gamma|}$;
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
> | $0\le\gamma<1$ | $<1$ | contrae (autovalores reales $\pm\sqrt\gamma$; $\gamma=0$: $M^2=0$, converge en dos pasos) |
> | $\gamma=1$ | $=1$ | filo (sin punto fijo único) |
> | $\gamma>1$ | $>1$ | expansión: escape |
>
> *(Demostración: Apéndice G.8 — casos de la Proposición 3 con $a=1$.)*

«Contrae» es volver al punto fijo $x^*=(I-M)^{-1}k$, y qué significa eso depende del
punto fijo (§4.1). Con términos independientes ($k\neq0$) $x^*$ es un esfuerzo sostenido y
vale la lectura de la Proposición 4: volver es sostenerlo, con margen de continuación
$1-\sqrt{|\gamma|}$, máximo en $\gamma=0$ y nulo en $\gamma=\pm1$. Sin ellos ($v_0=u_0=0$)
$x^*$ es el estado degenerado —el esfuerzo se apaga— y vale la de la Definición 5: sólo
$|\gamma|=1$ continúa (el vacío y el ciclo neutro de la fila de dos mapas fijos, F6, del Apéndice E.3). En la
lectura con términos independientes, que el campo "ayude" ($\gamma<0$) sube el margen
$1-\gamma$ —literalmente más libertad-de-meta— y a la vez baja el margen de continuación. La
ayuda **oscila** (los autovalores son imaginarios) y, pasado $\gamma=-1$, **escapa**:
sobre-corrige con amplitud creciente, igual de letal que $\gamma>1$. Sobre $0\le\gamma<1$, en cambio, los dos márgenes crecen juntos al bajar $\gamma$.

<!-- id: 1114ad24-0317-4f32-88c3-573a0de440d8 -->
### 4.3 El criterio general linealizado, con sus límites

El caso ideal de la Definición 5 casi nunca ocurre exactamente. En general, cerca de un
punto de equilibrio, el entorno estira en algunas direcciones y contrae en otras. En vez de
un único autovalor se mira el más grande de todos (el radio espectral $\rho(D_xF)$).

<!-- id: 3dcb503c-93d8-4dbb-95cf-871040121ebf -->
> **Proposición 4 (continuación, nivel lineal).** Sea $F$ el mapa acoplado de §2.2, de clase
> $C^1$, con estado conjunto $x=(p,p',E,E')$; sea $x^*$ un punto fijo y sea
> $D_xF := \partial F/\partial x\,\big|_{x^*}$ **el Jacobiano del mapa completo**, no el de un
> bloque. (Restringirlo a $\partial F/\partial p$ es el caso particular en que el entorno y
> las copias lentas están **congelados**; ahí $\partial F/\partial p$ es un bloque diagonal de $D_xF$ y las
> conclusiones se leen sobre el subsistema de la persona, no sobre el juego.) Para la
> dinámica linealizada $\delta_{t+1} = D_xF\,\delta_t$ (perturbación pequeña):
> **(i)** si $\rho(D_xF) < 1$, $\|\delta_t\| \to 0$ exponencialmente: la trayectoria vuelve a
> $x^*$ —disolución si $x^*$ es el estado degenerado, persistencia de la identidad
> $p^*$ si no lo es—;
> **(ii)** si $\rho(D_xF) > 1$, existe $\delta_0$ con $\|\delta_t\| \to \infty$
> exponencialmente (explosión);
> **(iii)** en consecuencia, para una perturbación **genérica** $\delta_0$ —con componente
> no nula en el autoespacio de módulo espectral máximo—, $\rho(D_xF)=1$ es la frontera entre
> volver a $x^*$ y alejarse de él: con $\rho(D_xF)<1$ toda perturbación muere
> por (i); con $\rho(D_xF)>1$ una perturbación genérica crece por (ii), aunque direcciones no
> genéricas —contenidas enteramente en un autoespacio invariante de módulo $\le 1$— pueden no
> hacerlo (p. ej. $D_xF=\mathrm{diag}(2,1)$ y $\delta_0=(0,1)$: $\rho(D_xF)=2$ y sin embargo
> $\|\delta_t\|=\|\delta_0\|$ para todo $t$). Con $\rho(D_xF)=1$, el crecimiento es a lo sumo
> polinómico según la estructura de Jordan de los modos sobre el círculo unidad. En el caso
> ideal en que $E$ actúa como escalar sobre una dirección invariante y $x^*$ es el estado
> degenerado, $\rho(D_xF) = |\lambda|$ y se recupera la Definición 5: ahí perturbación y persona
> coinciden, y continuar —ni disolverse ni explotar— exige $\rho(D_xF)=1$. Alrededor de una
> identidad no degenerada, en cambio, sostenerse es $\rho(D_xF)<1$, que es exactamente lo que pide
> la estabilidad rápida del juego lento (Apéndice K.4).
> *(Demostración: Apéndice G.9.)*

**Límites de la Proposición 4.**

1. **En el filo, la linealización no decide.** $\rho(D_xF)=1$ es la frontera de la
   linealización, no un diagnóstico del mapa no lineal $F$: en $\rho(D_xF)=1$ deciden los
   términos no lineales (variedad central). Contraejemplo mínimo en el Apéndice B.
2. **El objeto del régimen no lineal a largo plazo es $\Lambda$**, el exponente de Lyapunov
   máximo (Oseledets, 1968), no $\rho$. Es la tasa promedio, a largo plazo, a la que dos trayectorias
   vecinas se separan (positivo) o se juntan (negativo): el análogo de $\ln|\lambda|$ cuando
   ya no hay un único autovalor que gobierne todo el recorrido. En un punto fijo
   $\Lambda = \ln \rho(D_xF)$, pero sólo si $\rho \neq 1$ el signo de
   $\Lambda$ decide la estabilidad: en $\rho=1$, $\Lambda=0$ y deciden los términos no lineales.
   Detalle en el Apéndice B.
3. **Ni $\Lambda$ ni $\rho$ particionan los destinos.** $\Lambda > 0$ no separa caos
   acotado de escape (los separa la acotación de la trayectoria), y un ciclo atractor tiene
   $\Lambda < 0$. Por eso la clasificación del Apéndice E se define por destinos cualitativos y usa
   $\Lambda$ sólo como brújula.

<!-- id: 196f61aa-1cae-4a97-b660-5b160800d6ec -->
### 4.4 Las dos libertades no son simétricas

Los puntos $0$ y $1$ completan el cuadro:

| valor | $\gamma$ (libertad-de-meta $=1-\gamma$) | $\lvert\lambda\rvert$ (libertad-de-continuación en el caso ideal de la Definición 5, máxima en $\lvert\lambda\rvert=1$) |
|---|---|---|
| $=1$ | cinta: libertad-de-meta **nula** | filo: continuación **máxima** |
| $=0$ | entorno inerte: libertad-de-meta **máxima sobre $\gamma\ge0$** ($1-\gamma=1$; para $\gamma<0$ es mayor que $1$, ver §3.1 y Corolario 1) | aniquilación ($L_E\,p=0$): continuación **nula**, muerte por absorción total |

La asimetría es estructural. El acoplamiento $\gamma$ mide **resistencia**: su punto neutro es $0$ y la
libertad es un margen con cruce en $\gamma=1$. En el caso ideal, $|\lambda|$ mide
**preservación**: su punto neutro es $1$ y la libertad es un filo con muerte a ambos lados,
de modo que ahí sólo $|\lambda|=1$ es vida. Las dos formas de $\langle/s\rangle$ son
$|\lambda|=0$ (disolución) y $|\lambda|\to\infty$ (explosión). Fuera del caso ideal, vida es la
banda central de destinos, y alrededor de una identidad la sostiene $\rho<1$ (§4.1,
Proposición 4).

La tabla hace parecer independientes las dos libertades. En el caso lineal bilateral ($a=1$,
la persona traslada uno a uno el esfuerzo observado) no lo son: la Proposición 3(iv) da
$|\lambda_\pm|=\sqrt{|\gamma|}$. Así, $\gamma=1$ y $|\lambda|=1$ son **el mismo
cruce** en la rama $\gamma\ge0$: el punto de ganancia-de-lazo unitaria (Nyquist, 1932; Black, 1934; en varias variables, MacFarlane y
Postlethwaite, 1977). En $\gamma=-1$ hay otro punto $|\lambda|=1$, la
rotación neutra (Corolario 1). Lo que
se liga es el cruce, no la valoración de cada lado. Sin términos independientes la tabla de
arriba vale literal (con $\gamma=0$ el esfuerzo se apaga en dos pasos). Con ellos, el mismo
cruce separa sostener el equilibrio de escapar de él (Corolario 1).

Fuera de ese caso lineal, la brecha se lee como una función lineal del estado conjunto,
$s=\ell^\top x$. La relación general es **condicional a alineación**: que la brecha
evolucione sola, sin depender del resto del estado. En términos técnicos, que $\ell$
sea autovector izquierdo del Jacobiano del mapa acoplado (Apéndice B.4). Sin alineación no
existe función de transición alguna para $s$, lineal o no (la no identificabilidad de la
Observación 2 vista desde el otro lado).

La restricción es falsable: **si alineado, la tasa propia de la brecha es un autovalor del
mapa acoplado**. Lo que se hereda es el cruce —el autovalor en el círculo unitario, $|\lambda|=1$, donde se anula la tasa en tiempo continuo de §4.6—, no el valor de
$\gamma$. En el caso bilateral con $a=1$, $\gamma$ cae en el espectro sólo en $\gamma\in\{0,1\}$.

Un tercer umbral se suma a $\gamma=1$ y $|\lambda|=1$: en el flujo no lineal, $\Lambda=0$ marca
la misma frontera **fuera del filo ($\rho\neq1$)**, y en el filo no separa destinos (§4.3). Donde
vale, $\gamma=1$, $|\lambda|=1$ y $\Lambda=0$ son una sola frontera vista a tres escalas
—esfuerzo, estado, trayectoria— (rama $\gamma\ge0$; para $\gamma<0$ el Corolario 1 las separa;
Observación 22). Se puede *ver*: Figura 2
(Apéndice F.3) muestra los tres regímenes —orden, borde, caos acotado— en autómatas
celulares reales, ordenados por clase de Wolfram, que la literatura alinea, heurísticamente,
con el signo de $\Lambda$.

<!-- id: 60a2e0d5-7048-4093-8977-4212a7958520 -->
> **Observación 22 (las tres lecturas de la frontera coinciden en signo).** Sea $\gamma\ge0$, sea
> $|\lambda|=\sqrt\gamma$, como en el caso lineal bilateral con $a=1$ (Proposición 3, rama $\gamma\ge0$), y
> sea $\Lambda=\ln|\lambda|$ en un punto fijo con $|\lambda|>0$. Entonces $\gamma<1$ syss
> $|\lambda|<1$ syss $\Lambda<0$, y lo mismo con $=$ y con $>$. *(Verificación mecánica: Apéndice O.)*

<!-- id: 999d5d64-f2ce-4299-82e2-26af2d1a737f -->
> **Observación 25 (el paso ata las dos libertades).** Sean $G$ el campo de un juego, $x_1$ un
> equilibrio ($G(x_1)=0$) y $x_2$ el equilibrio bajo un empujón constante $f$ ($G(x_2)=f$), y supóngase
> $m_G\lVert x_1-x_2\rVert^2\le\langle G(x_1)-G(x_2),x_1-x_2\rangle$ con $m_G>0$, la constante de monotonía de $G$. Entonces
> $m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$: la susceptibilidad del equilibrio conjunto, $\gamma_{\max}$, es a lo
> sumo $1/m_G$, y también la pendiente de la reacción de §3.2, que es la parte del entorno en esa respuesta.
> En el punto fijo, sean $DG=S_G+A_G$, con $S_G$ simétrica, $A_G$ antisimétrica, $m_G$ el menor autovalor
> de $S_G$ y $w$ un modo lento ($S_Gw=m_Gw$). Entonces $\lVert DG\,w\rVert^2=m_G^2\lVert w\rVert^2+\lVert A_Gw\rVert^2$,
> así que $1/\sqrt{1+r_G^2}\le\gamma_{\max}m_G\le1$ con $r_G=\lVert A_Gw\rVert/(m_G\lVert w\rVert)$, y la cota $1/m_G$
> se alcanza syss la rotación $A_G$ anula un modo lento. Con paso $\eta\ge0$, toda contracción de un paso
> $c$ ($\lVert(I-\eta DG)x\rVert\le c\lVert x\rVert$ para todo $x$) cumple $c\ge1-\eta m_G$ y $\gamma_{\max}(1-c)\le\eta$.
> Si además $A_Gw=0$, el radio espectral del paso y toda tasa que acote sus órbitas cumplen $|\lambda|\ge1-\eta m_G$, y
> $\gamma_{\max}(1-|\lambda|)\le\eta$: más margen de continuación obliga a menos libertad-de-meta. Si la
> rotación mueve todo modo lento, el producto asintótico puede pasar del paso: con
> $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ es $m_G=1/4$, todo autovalor del paso vale $1-\eta$ y,
> con $0<\eta\le1$, $\gamma_{\max}(1-|\lambda|)\ge\tfrac{\sqrt{13}}{2}\,\eta$. *(Verificación mecánica: Apéndice O.)*

En las 24 instancias del juego saciado la linealización da $\gamma_{\max}m_G$
entre $0{,}9996$ y $1$, con $r_G<0{,}1$: la rotación casi no toca el modo lento, y el margen asintótico
medido coincide con $\eta m_G$ hasta $4\cdot10^{-4}$. La respuesta del entorno sola, la pendiente de
§3.2, queda entre $0{,}012/m_G$ y $0{,}21/m_G$, lejos de la cota. El $1{,}004$ de un empujón finito es el resto no lineal,
y no contradice la cota, que usa la constante entre los dos equilibrios.

**Una lectura, no una derivación: la vida como secuencia.** La iteración
$p_{t+1}=p_t+\eta\,b_t$ admite leerse como una secuencia autoregresiva: una vida que va de
un token de inicio $\langle s\rangle$ (nacimiento) a uno de fin $\langle/s\rangle$ (muerte),
formalizable como estado absorbente. De ahí salen los dos $\langle/s\rangle$ de arriba. En
esa lectura ninguno de los dos jugadores juega para *ganar*, es decir para alcanzar
$\langle/s\rangle$, sino para **seguir jugando**: la distinción entre juego finito e
infinito de Carse (1986).

*life2vec* (Savcisens et al., 2024) entrena esa estructura, eventos de vida como tokens de un
*transformer*, sobre datos reales. Es un codificador, no un generador: la mortalidad es una tarea de
ajuste posterior, no un token de muerte hacia el que genere (Apéndice D).


<!-- id: 3c0c1930-2ea5-4fd5-8483-fe65521c9445 -->
### 4.5 El juego lento de las reglas: un teorema local

**Ancla intuitiva.** El **juego lento de reglas** sube un piso. Ya no se mueve el estado, se
mueven las **reglas**. Es la misma locomoción de Lewin, un piso arriba: el espacio vital se
deforma mientras uno se mueve en él. En el Juego de la Vida, la regla fija de Conway —nacer con tres
vecinas, sobrevivir con dos o tres— es la subjetividad: la tabla nunca cambia; lo que cambia,
tablero a tablero, son las condiciones. Esta sección pregunta qué pasa si la regla misma se
reescribe.

Cuando cada jugador reescribe su propia regla —sus tres matrices de lectura de la
Definición 1, $\theta=(W_q,W_k,W_v)$, no sólo su estado $p$—, el acoplamiento tiene una escala más
lenta, que la libertad-de-continuación de arriba no cubre. Esa escala tiene su propio criterio
local de estabilidad, condicional a la estabilidad rápida (Teorema 1, Apéndice K.7), y su caso lineal-cuadrático se resuelve en forma
cerrada (Proposición 9, Apéndice K.9).

El Teorema 1 vale **bajo la estabilidad rápida local** —una rama local de equilibrios
rápidos; su alcance fuera de ella, en §5—. Las reglas bajan por $\dot\theta=-\bar g(\theta)$,
con $\bar g$ el campo lento promediado, y el Jacobiano del juego lento es $J=S_J+A$, su parte
simétrica más la antisimétrica. Donde aplica, el criterio es exacto: si $J$ es
positivo-estable —$\kappa_0:=\min\Re\lambda>0$— el estacionario es localmente estable; si
algún autovalor tiene parte real negativa, es inestable; y en el filo $\kappa_0=0$ es
inconcluso, como en la Proposición 4.

Con paso de aprendizaje de las reglas pequeño, $\kappa_0=0$ es una cuarta lectura de la
frontera que §4.4 lee como $\gamma=1$, $|\lambda|=1$ y $\Lambda=0$ (Apéndice B). Cuando la
convergencia se pierde, se pierde girando —la "Reina Roja rotacional", ciclos sin
convergencia— si todo autovalor sin parte real positiva tiene parte imaginaria no nula
(Definición 9, Apéndice K.8). Girar exige una parte antisimétrica $A\neq0$ que ningún cambio de unidades quite, pero no
basta: aun así el fallo puede ser un punto de silla —estable en unas direcciones, inestable
en otras—. Y $A$ tampoco es la causa de perder la convergencia: si la parte simétrica es
definida positiva, el juego converge con cualquier $A$ (Proposición 7(ii), Apéndice K.8).

**El juego lento sobre el mapa acoplado $F$ mismo.** Sobre $F$ aparecen cuatro obstrucciones:
congelamiento, hoja conservada, silla y dirección neutra, la que deja la redundancia de las
reglas e impide la hiperbolicidad. La primera se esquiva y las otras tres se reparan (Apéndice
K.4; Proposición 23(iii), Apéndice K.6).

1. **Se congela.** Con $W_v$ inyectiva, en todo punto fijo el campo lento se anula y $J=0$
   —con *weight decay* queda sólo la penalización, $J=\mu I$— (Apéndice K.1).
2. **Una cantidad conservada.** Con $W_v$ singular, una cantidad conservada impide
   $\rho(D_xF)<1$, y la estabilidad rápida se enuncia relativa a esa **hoja** —los estados
   donde la cantidad conservada vale lo mismo— (Apéndice K.1).
3. **Una silla.** Con reglas factorizadas $(W_q,W_k)$, ningún estacionario no trivial es
   Nash miope —un punto donde cada jugador, con el estado congelado, ya no mejora con cambios
   pequeños de su regla (Definición 8)— (Proposición 23, Apéndice K.6).
4. **Una dirección neutra.** A $d\ge2$ ningún estacionario no trivial es hiperbólico, con o sin *weight
   decay*: la conducta ve sólo $\overline W=W_q^\top W_k$, y la órbita de rotación de las reglas
   es una dirección neutra (Proposición 23(iii), Apéndice K.6).

Aprender $\overline W=W_q^\top W_k$ con penalización cuadrática quita la silla y la dirección
neutra; cambiar sólo la
parametrización no alcanza. Con eso, la parte de estabilidad del Teorema 1 tiene sobre $F$ una
instancia no trivial demostrada, con prueba asistida por computadora (Apéndice K.6).

<!-- id: 492e28a6-c2ba-49ea-8110-9f4a94250178 -->
### 4.6 La instancia softmax, leída

> **Estatus: las mediciones son evidencia numérica, regenerable (Apéndice J); las Observaciones 21,
> 23 y 24 son teoremas sobre el instrumento.** Es la primera instancia *softmax* real donde
> $|\lambda|$ se **mide** como autovalor.

El *Lewin-former* es una implementación del marco. Entrena dos jugadores de campo de atención —persona $P$ y entorno $E$— en
un bucle adversarial con copias lentas. Lo que se mide es más chico: una variable escalar $u$, la fracción de la cultura de $E$
adoptada de $P$. El campo de $P$ la hace crecer con ganancia $\lambda_{\mathrm{cult}}$ y la
norma $\mu_{\mathrm{cult}}$ la disuelve —tasas del instrumento, distintas de las rigideces
$\lambda',\mu'$ de §2.2—. La cultura adoptada sigue una logística con
decaimiento cuya bifurcación es transcrítica. El estado sin cultura pierde estabilidad
exactamente en
$$R_0:=\frac{g\lambda_{\mathrm{cult}}}{\mu_{\mathrm{cult}}}=1,\qquad g=\|b^P\|,$$
la identidad transmitida sobre la norma —una razón análoga al eslogan $S/C$ de la Definición
2, no la misma cantidad—. El multiplicador del estado sin cultura,
$1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$, cruza el círculo unitario en $R_0=1$: es
la frontera $|\lambda|=1$ de la Definición 5 en este instrumento. De un lado la cultura se
disuelve; del otro aparece una identidad estable, porque la logística satura. Esa frontera se **mide**:
el autovalor del Jacobiano acoplado coincide con esa predicción. El cruce medido cae donde
$R_0=1$ salvo un desplazamiento de signo sistemático —la frontera medida pide un poco más de
transmisión—. Ese desplazamiento gasta $2\times10^{-4}$ del presupuesto $O(\eta\mu_{\mathrm{cult}})$ que la
lectura concede (Apéndice J).

La rigidez de la identidad no entra en $R_0$: queda fija en el barrido, y en la
copia lenta decide cuánto tarda la persona en volver a sí misma, no si su cultura se instala
(Observación 18). En el origen del marco, quién se pliega a quién lo decidía la comparación de las
dos rigideces; aquí lo decide la razón de dos tasas.

<!-- id: 0472834f-84d0-40ca-a852-442e17dd64fd -->
> **Observación 21 (la cultura dura mientras la identidad transmitida supere a la norma).** Sea
> $u$ la fracción de la cultura del entorno adoptada de la persona, con
> $\dot u=a_{\mathrm c}\,u(1-u)-m_{\mathrm c}\,u$, $a_{\mathrm c}=g\lambda_{\mathrm{cult}}>0$, $m_{\mathrm c}=\mu_{\mathrm{cult}}>0$, y paso de
> Euler $\eta>0$. Sus puntos fijos son $u=0$ y $u^*=1-m_{\mathrm c}/a_{\mathrm c}$. El multiplicador de Euler en $u=0$
> supera $1$ syss $u^*>0$ syss $R_0=a_{\mathrm c}/m_{\mathrm c}>1$, y los multiplicadores en $0$ y en $u^*$ suman $2$; con
> $R_0>1$ y $0<\eta(a_{\mathrm c}-m_{\mathrm c})<2$, el de $u^*$ está en $(-1,1)$, así que la cultura establecida es la que queda.
> Cambiar la unidad de tiempo deja fijos los dos multiplicadores y $R_0$, y mueve la diferencia
> $a_{\mathrm c}-m_{\mathrm c}$. En particular, no hay histéresis: si $R_0$ vuelve a caer debajo de $1$, la cultura
> adoptada pierde su punto fijo positivo. *(Verificación mecánica: Apéndice O.)*

Leído con el ciclo de Lewin —descongelar, mover, recongelar—, la Observación 21 dice qué parte
del ciclo sostiene este instrumento. Descongelar es bajar la norma hasta que $R_0>1$, y entonces
la identidad transmitida se instala. Subir la norma de nuevo no la fija: la disuelve, porque el
cruce es transcrítico y no tiene memoria. Eso no refuta el ciclo: en Lewin, recongelar es que lo nuevo
pase a ser la norma, y aquí la norma sólo disuelve y no tiene contenido, así que el instrumento no
representa ese paso. Lo que muestra es más estrecho: con una norma que sólo disuelve, una cultura
adoptada dura lo que dura la ventaja de quien la transmite.

En el juego de reglas la norma sí tiene contenido: es la regla del entorno, y el aprendizaje la
reescribe. Ahí el recongelar tiene forma. Sin *weight decay* y con $W_v$ inyectiva, o la capa rápida
equilibra y el juego lento se congela, o no hay equilibrio (Apéndice K.1). Las reglas de los dos
jugadores quedan entonces donde estaban cuando el estado se asentó, con lo que aprendieron. Las reglas
sólo cambian mientras el estado está fuera de su equilibrio, y cuánto cambian lo acota el resultado
siguiente.

<!-- id: 5bcdd859-111d-4808-935f-4704017cc6b0 -->
> **Observación 26 (mover cuesta lo que costó descongelar).** Sean $\theta_k$ las reglas y $p_k$ el
> estado rápido, con $\theta_{k+1}=\theta_k+\varepsilon\,h(\theta_k,p_k)$ y $p_{k+1}=\Psi(\theta_k,p_k)$, y sea
> $p^*(\theta)$ un equilibrio rápido de cada regla, $\Psi(\theta,p^*(\theta))=p^*(\theta)$. Supóngase que el
> campo lento se anula en el equilibrio, $h(\theta,p^*(\theta))=0$, y es $L$-Lipschitz en el estado; que
> con las reglas quietas $\Psi$ contrae a tasa $c_\Psi<1$; y que el equilibrio se mueve $L_*$-Lipschitz con las
> reglas. Sean $q:=c_\Psi+\varepsilon LL_*<1$ y $d_0:=\lVert p_0-p^*(\theta_0)\rVert$. Entonces la distancia al
> equilibrio cae como $q^kd_0$, el recorrido total de las reglas es a lo sumo $\varepsilon Ld_0/(1-q)$ y
> las reglas convergen. Con $d_0=0$ no se mueven nunca, y la cota del primer paso se alcanza.
> *(Verificación mecánica: Apéndice O.)*

Leída con Lewin, la Observación 26 da el ciclo entero en el juego de reglas. Descongelar es sacar el
estado de su equilibrio, $d_0>0$. Mover es la deriva de las reglas mientras el estado vuelve, finita y
acotada por un múltiplo de ese empujón. Recongelar es el congelamiento de arriba, al que se llega geométricamente.
La hipótesis que carga el peso es la contracción uniforme, la estabilidad rápida del Apéndice K.4, con un paso lento chico frente a ella ($q<1$).
Para un jugador con canal de valor lineal, $W_q$ invertible y regiones admisibles, la Proposición 24 (Apéndice K.13)
decide, con el paso bajo su umbral, si su equilibrio rápido es globalmente estable. La tasa uniforme que
pide esta observación es más que eso. Fuera de ella la cota no vale.

La predicción de §4.4 —que, con la brecha alineada, su tasa sea un autovalor del sistema
completo; en el instrumento la alineación es de diseño— se cumple. Una variante del instrumento que ignora el tamaño del campo la viola: la prueba no
es vacía. La pendiente $\gamma$, que los barridos no varían, se mide aparte con el estimador de la Proposición 2 y coincide con la forma cerrada
del instrumento.

Las dos libertades se miden sobre el mismo esfuerzo $v=g$, y por eso el instrumento dice algo de
las dos a la vez. Por encima de la frontera la reacción es $u^*(v)=1-\mu_{\mathrm{cult}}/(v\lambda_{\mathrm{cult}})$,
con pendiente $\gamma(v)=\mu_{\mathrm{cult}}/(\lambda_{\mathrm{cult}}v^2)$; por debajo, $u^*=0$ y $\gamma=0$.
Esa $\gamma$ tiene unidad de tiempo: su umbral $1$ no tiene lectura (Apéndice J).

<!-- id: a92ecf10-256f-40c8-9983-0fa8d2663b89 -->
> **Observación 23 (la libertad-de-meta sola es degenerada).** En el instrumento, $\mathcal L=1-\gamma$
> vale $1$ por debajo de la frontera, donde el entorno no reacciona, y tiende a $1$ a esfuerzo grande,
> donde el esfuerzo lo domina. Para todo $\delta>0$ hay dos esfuerzos cuyas libertades-de-meta distan
> menos de $\delta$ y cuyos $R_0$ caen a lados opuestos de $1$. Lo mismo vale para toda reacción cuya
> pendiente sea $0$ bajo una frontera y que esté acotada por un techo, sin forma cerrada.
> *(Verificación mecánica: Apéndice O. Que el instrumento pertenezca a esa clase se ve de su punto fijo
> y no está mecanizado.)*

Por eso hacen falta dos ejes: $\mathcal L$ no distingue un campo muerto de uno dominado, y $R_0$ sí.
Los dos ejes, además, no son independientes.

<!-- id: d3e366f4-5ce6-4af5-92cb-04bfc8293d05 -->
> **Observación 24 (más libertad-de-meta va con más margen de continuación).** En el instrumento,
> con $R_0(v)=v\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$,
> $$\gamma(v)\,R_0(v)^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}\qquad\text{siempre que } R_0(v)>1,$$
> y por debajo de la frontera el producto vale $0$: la ley falla ahí. Con paso $\eta>0$, el
> multiplicador de la cultura establecida es $1-\eta\mu_{\mathrm{cult}}(R_0-1)$. Mientras el paso
> cumpla $\eta\mu_{\mathrm{cult}}(R_0-1)\le1$, su margen de continuación es $\eta\mu_{\mathrm{cult}}(R_0-1)$,
> que en términos de $\gamma$ es $\eta\mu_{\mathrm{cult}}\bigl(\sqrt{\lambda_{\mathrm{cult}}/(\mu_{\mathrm{cult}}\gamma)}-1\bigr)$,
> y más esfuerzo baja $\gamma$ y sube ese margen a la vez. Con un paso mayor el margen es
> $2-\eta\mu_{\mathrm{cult}}(R_0-1)$, y pasado $2$ la cultura deja de ser estable.
> *(Verificación mecánica: Apéndice O.)*

Las dos se leen con la misma vara (§4.1): crecer $R_0$ es alejarse de la disolución. El margen es además convexo en $L=1-\gamma$, así que crece cada vez más rápido; eso es cálculo de
una variable y no está mecanizado. El caso lineal dice lo mismo con otro mecanismo: allí el margen es
$1-\sqrt\gamma$, también decreciente en $\gamma$ (Proposición 3). Las dos libertades son dos ejes. En el instrumento y en
el caso lineal con $\gamma\ge0$ se mueven juntas; con $\gamma<0$ el caso lineal las separa (Corolario 1).

---


<!-- id: e2d1392b-3925-4686-b533-e54eed710af3 -->
## 5. Alcance, limitaciones y problemas abiertos

**La medida es local y relativa.** El acoplamiento $\gamma$ se define respecto de una meta y un campo, en
un punto de operación. Nada obliga a que sea constante, y en las discontinuidades de
$u(v)$ no está definida (§3.1). No es una medida global ni lleva carga moral: un campo
puede ser liberador para una meta y cautivo para otra. Tampoco se afirma que toda
situación humana se reduzca a una brecha escalar. La brecha $s$ y el esfuerzo $v$ son la forma más simple donde
la definición se ve con nitidez. Ninguna definición liga a $\gamma$ el juego de dos matrices de
§2.2 (Observación 14); la Observación 25 acota su análogo vectorial.

**Ninguna subjetividad es universalmente mejor; el destino lo fija el acoplamiento.**
Promediado sobre todos los entornos posibles, ningún algoritmo de búsqueda domina (No
Free Lunch: Wolpert y Macready, 1997): a entorno desconocido, ninguna regla $S$ es
universalmente mejor. Pero en coevolución con *self-play* los teoremas NFL (No-Free-Lunch: no existe almuerzo gratis) no se
trasladan: sí hay almuerzos gratis (Wolpert y Macready, 2005). El juego acoplado concreto
es determinado, y qué destino alcanza cada jugador lo fija el acoplamiento —$\gamma$, $|\lambda|$, $\rho(D_xF)$—.
Esa segunda mitad es lo que este marco mide (§3–§4), no un teorema de NFL; NFL sólo despeja el terreno.

**El puente simbólico tiene un límite declarado.** Leer los pesos $w$ como cuantificación
del uso-en-contexto se apoya en la tesis del significado como uso (Wittgenstein, 1953) vía
la hipótesis distribucional. Es una licencia de modelado, no la afirmación de que la
atención *sea* el significado: la forma sola no da el significado (Bender y Koller, 2020).

**Qué podría resultar falso, y con qué observación.** El Apéndice O dice qué está demostrado;
esta lista dice qué podría refutarse. Conviene separar antes tres clases de afirmaciones,
porque no se refutan igual. Los **teoremas** (todo lo que el texto demuestra; las marcas del Apéndice O dicen
cuánto de cada uno está mecanizado) sólo caen por un error de prueba. Las **definiciones** ($\gamma$, $|\lambda|$, la Definición 1) sólo
caen por resultar inútiles. Las **apuestas sobre el mundo** —que un sistema que nadie
construyó para producir el número lo produzca— son las únicas que una medición puede
tumbar. Éstas son las apuestas, en orden de daño si fallan, con la observación que las
refuta:

Para contrastar las apuestas fuera de los instrumentos propios hace falta un banco de regiones
que nadie haya elegido a favor del marco. En estas tablas, ese **sustrato externo** es el conectoma de la mosca de la fruta
(*Drosophila*) y, en el ajuste del umbral, el del gusano *C. elegans* (Cook y col., 2019). Un
conectoma es el grafo medido de las conexiones neuronales de un animal. De la mosca se usan el de
la larva (Winding y col., 2023) y el del sistema nervioso central del macho adulto, MaleCNS (Berg y
col., 2026). Los tres grafos se usan como bancos de regiones que nadie diseñó para este marco.

**Sostenidas en instancia propia.** Son las que salen de un teorema propio y no
de una extrapolación, y por eso las que más daño harían.

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **El acoplamiento cruzado no desplaza la tasa de la brecha** (§4.4, Apéndice B.4; en el instrumento la logística de adopción tiene su tasa como autovalor por construcción, y la apuesta es el acoplamiento que el diseño no controla): la tasa leída del punto fijo cae sobre el espectro del mapa completo, y la frontera $\vert \lambda\vert=1$ es donde esa tasa cambia de signo | una tasa leída del punto fijo cuyos multiplicadores $1\mp\eta\cdot$tasa no sean autovalores del Jacobiano medido del mismo sistema; o un cruce medido del círculo unitario que no coincida con $R_0=1$ | **sostenida** en la única instancia propia, con alineación aproximada: la tasa cae sobre el espectro, el cruce medido cae donde $R_0=1$, y una variante ciega del instrumento la viola (cifras: §4.6 y Apéndice J) |
| **El juego saciado de dos jugadores es multiestable en un abierto de parámetros** (Apéndice K.13): con repertorios distintos, siete de veinticuatro sorteos tienen dos equilibrios estables alcanzables desde inicios aleatorios — la **unicidad** global no puede valer en todo $\Theta$; la convergencia sí, en las condiciones de la Proposición 25 (◐), y los dos equilibrios son dos mínimos locales de su log-partición conjunta | un barrido de inicios aleatorios sobre esos siete sorteos que converja siempre al mismo punto; o una prueba de unicidad global para el pseudo-gradiente saciado | medido en 7 de 24 sorteos, regenerable; en conectoma real, sin conclusión en ningún sentido (Apéndice K.13); **no probada** contra ningún sistema externo |

**Medidas en instrumento propio; sustrato externo parcial o pendiente:**

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **Repertorio compartido no implica identidad compartida** (Apéndice K.13): dos agentes con el mismo repertorio centrado $C$ comparten identidad sólo por debajo de $T_c=\sigma_{\min}(C)$; por encima el equilibrio simétrico pierde estabilidad transversal —expansión de norma del bloque transversal, no silla espectral completa— y se diferencian de forma continua, con $\Vert p-e\Vert^2/4\approx1-(T_c/T)^2$ | a $f:=T_c/T=0.95$, una pareja simétrica estable con $T>\sigma_{\min}(C)$; un onset discontinuo; una amplitud fuera del rango $1.95$–$2.15$ veces $\sqrt{1-(T_c/T)^2}$ | umbral ajustado en sintético y en conectoma real; amplitud en la banda en sintético y, a $f=0.95$, en los corridos de conectoma que asentaron, con un punto fuera de banda a $f=0.90$ (cifras y protocolo: Apéndice K.13): **sostenida** en sustrato externo donde el escape asentó; mecanizadas la expansión transversal, el crecimiento de norma y, por debajo del umbral y con paso acotado, la no expansión |
| **Retardo y signo** (Apéndice K.13): retardar la observación del otro jugador nunca desestabiliza con ganancias cruzadas escalares del mismo signo ($b_1b_2>0$) ni con bloques simétricos; con $b_1b_2<0$ puede, y con rotación dentro de un jugador también, salvo dentro del margen $r_S+r_A<1$ | dos agentes con bloques simétricos y $b_1b_2>0$ que un retardo desestabilice; un par con $b_1b_2<0$ que ningún retardo desestabilice; o un sistema dentro del margen que un retardo desestabilice | sostenida en las instancias propias, en el barrido de bloques y en 4 pares de bancos de conectoma (Apéndice K.13); **no probada** contra ningún sistema externo |
| **Observación 8** (Apéndice K.13): con claves que llenan el espacio ($\Sigma_C\succ0$), virtudes centradas ($\sum_iV_i=0$), $W_q=I$ y cada $V_i$ a menos de $r^*$ de su $C_i$ —$r^*$ el radio explícito de la observación—, el equilibrio de la persona repele, $\rho(D_pF)>1$; la conclusión persiste con radios explícitos en $(W_q,W_k)$ y en las lecturas $W_v$ que mantienen $\sum_iV_i=0$ | una cabeza preentrenada con $V$ dentro de la bola y espectro dentro del disco | **premisa sin medir en LifeGPT**: no hay todavía una medición regenerable de si alguna de sus 96 cabezas, en algún contexto, cumple las premisas de la observación (cada $V_i$ a menos de $r^*$ de su $C_i$ se cumple si $\Vert W_v-W_k\Vert\max_i\Vert e_i\Vert<r^*$): ni refutada ni sostenida |

**Sin medir.** Son prescripciones, no resultados.

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **La acotación casi segura lenta no tiene piso sin regularizar** (Apéndice K.4): bajo $-\ln Z$ puro la energía libre no está acotada por abajo a lo largo del rayo de escala, y en la instancia escalar las reglas divergen desde todo arranque fuera de los ejes | $\Vert W_q\Vert$ que se estanque entrenando sin *weight decay* con alguna valencia positiva | no medida |
| **El optimizador real se comporta como gradiente más $\mu\theta$** (Apéndice B): para descenso de gradiente puro, en un punto que sigue estacionario al regularizar (el origen), $J\mapsto J+\mu I$ es una identidad —$\kappa_0\mapsto\kappa_0+\mu$ con pendiente $1$ **por definición**, no una apuesta; en los demás estacionarios la penalización los mueve y no hay corrimiento rígido (Proposición 23(iii))—; lo falsable es que el entrenamiento real (momento, Adam, normalización de capa, *clipping*) preserve ese corrimiento rígido del espectro del juego | pendiente ajustada de $\kappa_0$ contra $\mu$ distinta de $1$ en un entrenamiento real, o dependiente de cuán adversarial es el juego | no medida; con descenso puro la pendiente es $1$ y la fila sería vacía |
| **Piso del canal de valor** (Apéndice K.4): $c_V=\Vert W_v\Vert$ independiente de $T$ | $\Vert D_Eb^P\Vert \to0$ con $T\to\infty$ bajo perturbación coherente | no medida |
| **Corolario 2** (Apéndice K.9): con $\alpha_{\text{fast}}\beta_{\text{fast}}>0$, la frecuencia del ciclo lento diverge como $(1-\rho^2)^{-1/2}$ | exponente ajustado fuera de $-0.50\pm0.05$ en un sistema de dos escalas | no medida |

**Contrastada con un sistema que otros entrenaron:**

| Afirmación | Qué la refuta | Estado |
|---|---|---|
| **Un autómata es el límite $T\to0$ de la atención** (Proposición 1; margen a $T>0$ en el Apéndice F.6.1): un modelo entrenado que compute un autómata debe tolerar enfriar su atención y perder la regla al calentarla | un transformer que compute el Juego de la Vida cuya exactitud caiga al enfriar, o no caiga al calentar | **sostenida** en LifeGPT (Berkovich y Buehler, 2025), pesos públicos: $0.998$ en $T=0.5$, $1.000$ en $T=1$, $0.73$ en $T=2$, $0.65$–$0.67$ en $T\ge3$ (Apéndice F.6.1) |

Las tres primeras filas del tercer grupo caben en un modelo de lenguaje pequeño con pesos
públicos y un optimizador que separe los grupos con y sin *weight decay*. También caben en el propio
LifeGPT, que ya tiene pesos públicos y en el que $V_i$ y $C_i$ se leen cabeza por cabeza. Son
de **un jugador**, que es su límite: un modelo de lenguaje no tiene mapa acoplado. La del
Corolario 2 pide en cambio dos agentes que aprendan a dos escalas. Por ejemplo, una red generativa
adversarial (GAN) con pasos desbalanceados, o aprendizaje por refuerzo (RL) multiagente con
actor rápido y meta-aprendizaje lento (Apéndice H.4).

<!-- id: 36aca5de-24d1-4e4d-8bfd-610e27764422 -->
### 5.1 El problema abierto que motivó el marco

Es la estabilidad rápida para la instancia *softmax* libre sobre el mapa acoplado de dos
jugadores. La estabilidad rápida es que, con las reglas quietas, el estado vuelva a su equilibrio. Localmente es teorema
donde las dos constantes de su bola están certificadas (Apéndice K.4). Eso basta a la vía
propia del Teorema 1, a pasos constantes, para seguir la ecuación lenta en horizonte finito
(Apéndice K.14). En su forma global es falsa en instancias concretas, de tres maneras: por
ausencia de equilibrio, por repulsor o por multiestabilidad (Apéndice K.13).

Con canal de valor lineal está decidida. Para un jugador con $W_q$ invertible la decide, sobre las
regiones admisibles y salvo el borde semidefinido, el signo del lazo consulta–valor (Proposición 24, Apéndice K.13). Para dos, con acoplamiento recíproco y las copias
congeladas, el par converge con los dos lazos disipativos y la unicidad no vale (Proposición 25, cuyo
paso al límite usa LaSalle).
Sigue abierta con canal no lineal, con acoplamiento no recíproco y con las copias lentas vivas.

El desglose por régimen está en el Apéndice N (ítem 1), con otros
<!--#open_problems_es-->trece<!--/#--> problemas abiertos y su prescripción donde la hay.

---

<!-- id: 65d0a545-9a94-4cc3-b233-2759019ee806 -->
## 6. Contribuciones y trabajo relacionado

<!-- id: 45613028-db02-4781-aa67-5769f9ceac3e -->
### 6.1 Contribuciones, frente a la literatura

La contribución es **cuantificar la libertad**: dos cantidades con umbral, un procedimiento para
medirlas y la frontera de dónde ese procedimiento vale.

**La libertad cuantificada y su protocolo de medida**

1. **Libertad-de-meta medible** (Observación 2, Proposición 2, Corolario 8; Proposición 5,
   Apéndice B.5). El acoplamiento $\gamma$ es la variación conjetural de la teoría del oligopolio cuando coincide
   con la reacción efectiva (Bresnahan, 1981). No identificar a esfuerzo constante y sí
   perturbando es conocido en otros dos campos. Un lazo cerrado sin
   excitación externa no revela su planta (Forssell y Ljung, 1999). La conducta de un oligopolio
   se identifica cuando la demanda rota, no sólo cuando se desplaza (Bresnahan, 1982; Lau, 1982).
   Sondear para hallar una pendiente es la aproximación estocástica por diferencias finitas (Kiefer
   y Wolfowitz, 1952) y el control por búsqueda de extremos (Krstić y Wang, 2000). Su costo es el
   del control dual (Feldbaum, 1960–1961).

    Lo que el marco añade es la lectura: la libertad-de-meta está en el acoplamiento y no en el
   espacio vital, y por eso ninguna medida de libertad negativa basada en obstáculos la ve.

2. **Dos ejes, no uno.** La libertad-de-meta sola no distingue un entorno muerto de uno dominado
   (Observación 23). En el instrumento las dos se mueven juntas (Observación 24). En un juego
   fuertemente monótono el paso acota la susceptibilidad por la contracción de un paso, y por el
   margen asintótico si la rotación no toca el modo lento (Observación 25). Con $a=1$ y términos
   independientes, sobre $\gamma<0$ más ayuda compra libertad-de-meta y cuesta margen de
   continuación (Corolario 1). El signo del acoplamiento y la Reina Roja escalar tampoco se implican
   (Proposición 8, Apéndice K.8; Observación 14, Apéndice M.3).

**Resultados sobre el juego de atención acoplado**

3. **Las cuatro obstrucciones del juego lento sobre el mapa acoplado —congelamiento, hoja
   conservada, silla y dirección neutra— y su reparación** (Apéndice K.1, Proposición 23, Apéndice
   K.6). Que una simetría de la parametrización imponga leyes de conservación al flujo de gradiente
   es conocido (Du, Hu y Lee, 2018; Kunin et al., 2021). Marcotte, Gribonval y Peyré (2025) dan
   la lista completa para una capa de atención. El balance y la identidad con la norma nuclear, en
   rango general, son de Kobayashi, Akram y von Oswald (2024).

    Lo que se añade es la consecuencia **de juego**: el cero cae sobre un Jacobiano no simétrico y
   vacía el Nash diferencial sobre el que Ratliff, Burden y Sastry (2016) y Mazumdar, Ratliff y
   Sastry (2020) construyen su criterio. La reparación de §4.5 da al Teorema 1 una instancia
   sobre $F$ mismo.

4. **Atención y operador de ruido** (Proposición 21 y Corolario 6, Apéndice L.4; Observación 16,
   Apéndice K.13).
   El operador de ruido sobre claves de cubo es el del análisis de funciones booleanas (O'Donnell,
   2014). Lo que se deduce de él no es nuevo como enunciado: «sobrevivir el redondeo a toda
   temperatura» es la *uniform self-prediction* de Weinberger y Shayevitz (2018/19). La
   Proposición 21(ii) es su Proposición 3.4, la 21(iii) su resultado sobre funciones balanceadas o
   constantes, y el Corolario 6 un corolario de su Proposición 3.9. El delta: la forma mecanizada
   de (iii) es **cuantitativa y efectiva**, con umbral $\rho\sum|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$,
   donde la suya es existencial. Todo está mecanizado en **general $n$**.

5. **El bivector del juego** (Apéndice L). Que la parte antisimétrica del Jacobiano del juego de reglas sea, salvo isomorfismo, un bivector de
   Clifford del espacio de reglas (Corolario 3, Apéndice L.2) es el mismo movimiento algebraico que
   hacen las redes equivariantes de Clifford. Lo hacen GATr (Brehmer et al., 2023),
   Ruhe et al. (2023), y en otros dominios Pustejovsky (2026) y Ji (2026). Lo distintivo es leer
   el grado 2 como conflicto y mostrar que se anula **cuantizado** en el límite $T\to0$
   (Proposición 15, Apéndice L.3).

**Aparato de soporte**

6. **El caso bilateral y el filo lineal** (Proposición 3, Corolario 1, Proposición 4). La
   estabilidad del juego bilateral afín, $|ac|<1$, es la condición de Theocharis (1960) para la
   dinámica de mejor respuesta de Cournot. Lo propio es la lectura con signo: con $a=1$, un
   entorno que «ayuda» ($\gamma<0$) oscila, y con $\gamma<-1$ escapa.

7. **El juego lento de reglas** (Apéndice K; Teorema 1; Proposiciones 6, 7, 9 y 23; Lema 2, Apéndice K.4). La
   reducción a una ecuación diferencial es la aproximación estocástica a dos escalas (Borkar, 1997,
   2008) a pasos decrecientes, y el *tracking* propio del Apéndice K.14 a pasos constantes en
   horizonte finito. El criterio local es el método indirecto de Lyapunov sobre esa ecuación, en
   el marco de Mazumdar, Ratliff y Sastry (2020). La Reina Roja de reglas, $J=S_J+A$, es la
   descomposición de Balduzzi et al. (2018), cuya contrapartida global en juegos de suma cero es la
   recurrencia de Poincaré de Mertikopoulos, Papadimitriou y Piliouras (2018). Lo propio es el caso
   lineal-cuadrático resuelto (Proposición 9). Es un Nash diferencial estricto que existe para casi
   todo parámetro y que el juego de gradientes sólo **alcanza** en el régimen convergente.

<!-- id: 20bc003a-67dd-474f-bd5f-9b9023070ae7 -->
### 6.2 Trabajo relacionado

El marco toma piezas con nombre y dueño.

*   **Teoría de campo y contemporaneidad** — Lewin (1936, 1943).
*   **Persecución como juego** — Isaacs (1965); la frontera de igual velocidad recuerda el
    "león y el hombre" de Besicovitch (Littlewood, 1953/1986).
*   **Sondear para conocer una pendiente** — aproximación estocástica por diferencias finitas,
    Kiefer y Wolfowitz (1952); control por búsqueda de extremos, Krstić y Wang (2000).
*   **Curvas de reacción bilaterales y su umbral** — Richardson (1960) y el teorema de la
    telaraña (Kaldor, 1934); su lectura biológica es la Reina Roja (Van Valen, 1973; Dawkins
    y Krebs, 1979).
*   **Test secuencial y costo de sondear** — Wald (1945); control dual de Feldbaum
    (1960–1961).
*   **Atención** — Vaswani et al. (2017). Su Turing-completitud idealizada, Pérez, Barceló y
    Marinković (2021). La atención blanda que simula atención dura al bajar la temperatura, Yang,
    Strobl, Chiang y Angluin (2024). La autoatención como sistema de partículas, Geshkovski,
    Letrouit, Polyanskiy y Rigollet (2023a, 2023b). La capa rápida del régimen linealizado del
    Apéndice K.2 tampoco es atómica: la equivalencia entre entrenamiento en tiempo de prueba y
    atención lineal (Liu et al., 2026) muestra que su desenrollado recurrente expone una escala
    temporal a nivel de token, gobernada por la misma forma de condición de contracción —radio
    espectral menor a uno— que ese régimen prueba para el mapa de equilibrio rápido, un nivel más
    abajo (Zhou et al., 2026; Hatamizadeh, Choi y Kautz, 2026).
*   **Autómatas celulares** — clases de Wolfram (1984, 2002). Universalidad de la regla 110,
    Cook (2004). Borde del caos, Langton (1990) —objetado por Mitchell, Hraber y Crutchfield
    (1993)—. Indecidibilidad de la clasificación, Culik y Yu (1988). Autómatas **neuronales**, que
    construyen un autómata diferenciable en vez de reducir uno clásico: Mordvintsev, Randazzo,
    Niklasson y Levin (2020), Grattarola, Livi y Alippi (2021) y, con autoatención como regla de
    actualización, Tesfaldet, Nowrouzezahrai y Pal (2022).
*   **Bisimulación** — Park (1981) y Milner (1989); forma coalgebraica, Rutten (2000).
*   **Juego lento de Apéndice K** — aproximación estocástica a dos escalas, Borkar (1997, 2008).
    Equilibrios de Nash diferenciales y sus condiciones de segundo orden, Ratliff, Burden y
    Sastry (2016). Patologías del juego de gradientes —Nash evitados, atractores que no son
    Nash—, Mazumdar, Ratliff y Sastry (2020). Dinámica de aprendizaje a **dos escalas** en
    juegos diferenciables jerárquicos, con análisis de convergencia local determinista y
    estocástico y tratamiento explícito del comportamiento **rotacional** en GANs, Fiez,
    Chasnov y Ratliff (2020). Descomposición de juegos diferenciables en
    parte potencial y hamiltoniana, Balduzzi et al. (2018). Cota espectral de la parte
    simétrica, Bendixson (1902). Ciclos y caos de aprendizaje acoplado, Sato y Crutchfield
    (2003).

    **El delta frente a ellos.** El escalonamiento temporal y la lectura rotacional son de Fiez et
    al. (2020), y el criterio espectral, de Mazumdar, Ratliff y Sastry (2020). En el juego de
    atención con $-\ln Z$ ese criterio no se aplica a ningún punto no trivial, por las cuatro
    obstrucciones de §4.5 —congelamiento, hoja conservada, silla y dirección neutra—, que no registra. Sin la reparación, su única instancia es la regla nula con *weight decay* y
    canales de valor cruzados opuestos, que la hacen rápido-estable; con ella, el Apéndice K.6
    certifica un estacionario no trivial. Por eso el Teorema 1 se enuncia para estacionarios del
    **flujo**, sin pedir Nash, con la estabilidad rápida relativa a la hoja.

*   **Medición formal de la libertad, tradición estática** — origen de la distinción
    negativa/positiva en Berlin (1958/2002). Le siguen Pattanaik y Xu (1990); Carter (1999); Sen
    (1985, 1992); Sugden (1993, reseña crítica de Sen; 1998, sobre diversidad de
    opciones); van Hees (1998, sobre libertad negativa; 2004, sobre diversidad). Esa
    literatura rankea o mide conjuntos de oportunidad, capacidades o pares $(F,X)$ de
    conjunto factible/conjunto de oportunidad (van Hees, 1998) en un instante. La libertad-de-meta
    $\mathcal{L}(v)=1-\gamma(v)$ (Definición 4) es la derivada local de una curva de
    reacción en un punto de operación de un sistema dinámico acoplado. Es un género distinto,
    no un refinamiento del mismo objeto.

**Identificaciones señaladas, no desarrolladas.** El resto es paralelismo de nombre, no
resultado. Cada una se queda en la observación, y ninguna se prueba aquí:

*   **El entorno-matriz es el objeto de la ciencia de redes** — una red es una matriz. La
    acumulación de grado por posición y no por mérito (Barabási y Albert, 1999; Borondo, Borondo,
    Rodríguez-Sickert y Hidalgo, 2014) es una propiedad de $E$, no de $p$. El marco no la modela.

*   **$S_J=0$ es exactamente el mundo sin ganador de No Free Lunch** — un juego
    puramente antisimétrico es, bajo el marco de §5, el régimen "ninguna subjetividad
    gana" (Wolpert y Macready, 1997). Un $S_J\neq0$ da un ganador, un *free lunch*
    coevolutivo (Wolpert y Macready, 2005). Un $S_J$ puro es un juego potencial en el
    sentido de Monderer y Shapley (1996). En la capa **rápida** esto ya es resultado: con
    encuentro recíproco, el par es un juego de potencial ordinal con potencial la
    log-partición de la unión (Proposición 25(i)). Falta para el juego **lento**: un
    enunciado formal que ate el signo/nulidad de $S_J$ a la existencia de un Nash
    diferencial alcanzable en el sentido de la Proposición 9(vi), más allá del caso lineal-cuadrático ya
    resuelto.
*   **El caso lineal-cuadrático, en su umbral, es un centro como el Dirac-GAN** — la Proposición 9,
    con $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$, tiene el espectro imaginario puro del modelo
    mínimo de Mescheder, Geiger y Nowozin (2018) para diagnosticar la no-convergencia de GANs
    (**Generative Adversarial Network**: Red Generativa Adversarial). El Jacobiano no es el mismo:
    allá es antisimétrico, acá una silla de traza nula más rotación. El
    criterio de estabilización giroscópica de la Proposición 12 (Apéndice L.2)
    ($\|B_A\|>\sqrt{-\det S_J}$ cuando $S_J$ es silla) es, bajo esa identificación, una
    predicción sobre cuándo entrena un GAN de ese tipo. Vale con paso de entrenamiento menor que
    $2\,\mathrm{Re}\,\lambda/|\lambda|^2$ en cada modo (Apéndice B.3). A paso fijo la rotación agranda $|\lambda|$ y
    puede impedir la convergencia que la ecuación continua promete. Esa predicción no está verificada contra ningún GAN
    real aquí.
*   **Precedente económico del umbral $m=2$/$m\ge3$** — Theocharis (1960): el equilibrio
    de Cournot con *best-response* dinámico es estable con dos firmas pero oscila o
    diverge con tres o más. Es el mismo umbral de dimensión que la Proposición 13/14 (Apéndice L.2)
    rederiva vía Poincaré–Bendixson, en un dominio distinto.
*   **Precedente epidemiológico del umbral $\rho=1$** — el número reproductivo básico
    $R_0$ (Diekmann, Heesterbeek y Metz, 1990; Diekmann, Heesterbeek y Roberts, 2010) es el radio espectral de la matriz de
    próxima generación. El umbral $R_0=1$ separa estabilidad de inestabilidad exactamente como
    $\rho(D_xF)=1$ en la Proposición 4/Apéndice B: el mismo criterio espectral, con una tradición propia en ese dominio.
*   **Precedente ruliológico del Lema 1 (Apéndice E.1)** — Wolfram (2026, *Games Between Programs*, blog,
    no revisado por pares)
    aplica el mismo argumento de *pigeonhole* del Lema 1 (periodicidad por finitud) a
    dos programas deterministas acoplados. Los dos juegan repetidamente leyendo la historia de
    acciones del otro: *"the sequence of moves ultimately has to become periodic — with
    a period equal at most to the product of the number of states in each machine"*. Es la
    versión de dos sistemas del mismo lema que este paper aplica a uno.

<!-- id: 0034c80c-84e9-44a9-8e5a-d632061388fb -->
## 7. Conclusión

Una regla de autómata celular es la fórmula con la que un agente reparte su atención, llevada a
«todo o nada». Con claves en los vértices del cubo, las reglas lineales sobreviven a suavizarla a
cualquier temperatura. Cuáles sobreviven en general sigue abierto, y para reglas universales ni
perturbar alcanza (Culik y Yu, 1988).

El marco es la ecuación de Lewin con la persona y el entorno como dos jugadores. Una identidad se vuelve
cultura cuando lo que transmite supera la tasa con que la norma la disuelve, $R_0>1$.

Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el campo, y que puede seguir jugando sin disolverse ni explotar. Como nada de eso se percibe desde adentro —a esfuerzo constante la pendiente no está en el dato—, saberlo exige perturbarse y mirar la respuesta.

---

<!-- id: 1cd7ec10-d5aa-4155-a4ce-b6055ec167b0 -->
## Apéndice A. Símbolos y equivalencias

Cada símbolo tiene un significado principal, el de la tabla; los nombres propios de otras
literaturas están en el Apéndice I. Algunas letras tienen además un uso local, declarado donde aparece:
- $N$ cuenta celdas en la Proposición 18 y virtudes en la Observación 13 (Apéndice L.3);
- $m$ es la dimensión de $\Theta$, el número de vecindarios en la Proposición 1 y el Apéndice F, y el
  grado de la penalización en la Proposición 23(v);
- $g$ es $\Vert b^P\Vert$ en §4.6 y el Apéndice J, y el margen de la Proposición 16;
- $r$ es el radio del vecindario en la Proposición 1 y la tasa de cierre $r(v)=v-u(v)$ de la
  Definición 3; con subíndice ($r_G$, $r_C$, $r_S$, $r_A$) es otro objeto, con su fila en la tabla;
- $a_{\mathrm c}$ y $m_{\mathrm c}$ son la ganancia y la disolución de la logística de la Observación 21;
- $h$ y $\Psi$ son el campo lento y el mapa rápido de la Observación 26; $h$ es además el campo
  rápido del Apéndice K.4, y $\Psi$ el potencial de la Observación 10;
- $\alpha$ es además el amortiguamiento del cableado del Apéndice K.3, $p_{t+1}=p_t+\alpha(b_t-p_t)$;
- $\beta$ es la tasa de la copia lenta en la Observación 18, y $\beta=s^k$ en el rayo de la Proposición 23;
- $\mathcal F$ es $-\ln Z$ en la tabla, $-T\ln Z$ y el funcional $\mathcal F[q]$ en el Apéndice C, y el
  objetivo de cada jugador, $\mathcal F_X$, en el Apéndice K.

| Símbolo | Significado | Equivalente en la literatura |
|---|---|---|
| $p,\ E,\ e_i$ | persona / entorno / región · Nota: $E$ es el estado del entorno, de la misma forma que $p$ (§2.2); su **acción lineal** sobre la persona, en la Definición 5, es $L_E$ | *life space*, $B=f(P,E)$ (Lewin) |
| $N$ | necesidad (lo que se consulta) | *query* $Q$ (Vaswani) |
| $C_i$ | condiciones (claves), $C_i=W_ke_i$: la región $e_i$ (del entorno) reconocida por $W_k$ (del agente, que su sorpresa sí reescribe) | *keys* $K$ (Vaswani) |
| $V_i$ | virtudes, $V_i=W_ve_i$: la región $e_i$ (del entorno) leída por $W_v$ (del agente) | *values* $V$ (Vaswani) |
| $S/C$ | $S=V\cdot N$ (subjetividad), $C$ (condiciones) — Definición 2 | Nota: se lee como bits y átomos —$S$ suma lo que cada región produce, $Z(C)$ cuánto encaja— (§2.1); las dos rutas de la inferencia activa (Friston, 2010) se leen sobre ella sin coincidir con numerador y denominador (tabla de rutas de §4) |
| $\alpha$ | valencia (afinidad $\langle N, C_i\rangle$) | *valence* (Lewin) |
| $T$ | temperatura del *softmax* ($T=\sqrt d$ en el *transformer*; $T\to 0$: regla dura, Apéndice F) · Nota: el horizonte del teorema de *tracking* del Apéndice K.14 es $t_f$, no $T$, y el factor de Cholesky de su norma adaptada es $\mathcal T$ | escala $1/\sqrt{d_k}$ (Vaswani); temperatura (física estadística) |
| $b$ | conducta = vector de transformación | *output* / conexión residual (Vaswani) |
| $Z,\ \mathcal{F}$ | partición del *softmax* / energía libre $\mathcal{F}=-\ln Z$ | *partition function* / *free energy* (Jaynes; Friston) |
| $\varphi$ | log-partición $\ln Z$ como función del estado: $\varphi=-\mathcal F$ con la convención de esta tabla, $\varphi=-\mathcal F/T$ con la $\mathcal F=-T\ln Z$ del Apéndice C (Proposición 24); en la Proposición 23(v), de la temperatura inversa del rayo | *log-sum-exp* |
| $\varphi$ (autómata) | la regla local del autómata (Proposiciones 1 y 21, Apéndices F y L.4); en la Definición 6 (Apéndice E), el mapa cuyas órbitas se clasifican | — |
| $V(\cdot)$, $V_k$ | con argumento o con subíndice temporal, en las demostraciones (Apéndices K y G), una función de Lyapunov declarada en su sitio; $V_i$, y $V$ suelta como el vector de virtudes ($V=C$, $\mathrm{Cov}_w(V,C)$), son las virtudes | — |
| $\mathfrak{E}$ | empoderamiento: capacidad del canal acción→sensor (Apéndice D; Observación 13, Apéndice L.3) | *empowerment* (Klyubin, Polani y Nehaniv) |
| $H$ | entropía de Shannon de la conducta, $-\sum_i w_i\ln w_i$ | (Shannon, 1948) · Nota: entropía ≠ complejidad; esta $H$ (entropía, espacio de estados) $\neq$ $H$ (Hessiano congelado por bloques, espacio de reglas, Apéndice L, Proposición 11) |
| $\langle s\rangle,\ \langle/s\rangle$ | nacimiento / muerte (tokens; Apéndice D) | juego finito / infinito (Carse) |
| $\lambda',\ \mu'$ | identidad / norma (parámetros de diseño, §2.2) | auto-destilación / *teacher* de media móvil (aprendizaje profundo) · Nota: $\lambda'$ tiene espectro propio (Observación 18), pero no es el $\lambda$ de la Definición 5 |
| $\lambda_{\mathrm{cult}},\ \mu_{\mathrm{cult}}$ | ganancia de transmisión de la identidad de $P$ a la cultura de $E$ / tasa con que esa cultura se disuelve, en el instrumento de §4.6 y el Apéndice J; $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ · Nota: no son la identidad y la norma $\lambda',\mu'$ de §2.2 | — |
| $s,\ u,\ v$ | brecha / esfuerzo meta / esfuerzo propio (§3) · Nota: $u$ tiene otros tres usos, cada uno declarado donde empieza: la cultura adoptada del instrumento (§4.6, Apéndice J), la coordenada escalar de $\overline W$ en la rebanada balanceada (Apéndice K.4 y sus filas del Apéndice O) y un vector de prueba en la Proposición 24(iii) | persecución (Isaacs) |
| $\eta,\ \eta_s$ | paso de la capa rápida / paso de la capa lenta (§2.2, Definición 7) | tasa de aprendizaje |
| $t$ | tiempo: índice de paso en los mapas discretos ($p_{t+1}$) o variable de las ecuaciones diferenciales; otros usos de $t$ (parámetro de un segmento, escala de los logits) se declaran en su sitio | — |
| $\gamma = u'(v)$ | acoplamiento (§3) | Nota: no la $\beta$ de Richardson (fatiga) ni la de Wald (error II); ≈ coeficientes de reacción (Richardson), pendientes oferta/demanda (Kaldor) |
| $\mathcal{L} = 1-\gamma$ | libertad-de-meta (Definición 4) | — |
| $m_G$ | constante de monotonía fuerte del campo $G$ de un juego: $m_G\Vert x-y\Vert^2\le\langle G(x)-G(y),x-y\rangle$ (Observación 25); en un punto fijo, el menor autovalor de la parte simétrica $S_G$ de $DG=S_G+A_G$. Acota la contracción de un paso, $c\ge1-\eta m_G$; el margen asintótico lo da el espectro de $DG$ (Apéndice B.5) | *strong monotonicity* |
| $\gamma_{\max}$, $r_G$ | susceptibilidad del equilibrio conjunto, cuánto se mueve el estado de los dos jugadores por unidad de empujón, a lo sumo $1/m_G$ / cociente $\Vert A_Gw\Vert/(m_G\Vert w\Vert)$ en un modo lento $w$ (Observación 25) | Nota: no es $\gamma=u'(v)$ de §3, escalar y con signo |
| $\upsilon_X$ | en el régimen linealizado del Apéndice K.2, el peso con que la regla de $X$, desplazamiento del canal de valor, entra en su conducta: $b=\alpha x+\upsilon\theta$, $\upsilon=\sum_i\langle q,k_i\rangle c_i$; $K=\mathrm{diag}(\upsilon_P,\upsilon_E)$ | — |
| $\lambda$, $\rho(D_xF)$ | autovalor de $L_E\,p=\lambda p$ / radio espectral del mapa linealizado (§4), con $D_xF$ el Jacobiano de estados; $J$ sin más es el del juego lento |  regímenes por $\lvert\lambda\rvert$; estabilidad lineal · Nota: donde se usa la Proposición 21, $\rho=\tanh(1/(nT))$ es el parámetro del operador de ruido $T_\rho$, otra cosa |
| $\Lambda$ | exponente de Lyapunov máximo (régimen no lineal, Apéndice B) | (Oseledets, 1968) · Nota: no confundir con $\rho$; Apéndice B |
| $\theta_X$ | regla del jugador $X$ (capa lenta, Apéndice K): $(W_q^X, W_k^X, W_v^X)$ | parámetros / pesos (aprendizaje); *policy* (multiagente) |
| $\overline W$ | invariante de gauge $W_q^\top W_k$: lo único de $(W_q,W_k)$ que la conducta ve (§4.5, Proposición 23, Apéndice K.6) · Nota: no es $A$, la parte antisimétrica de $J$ | regla efectiva; el circuito consulta–clave (QK) de Elhage et al. |
| $\mu$ | *weight decay*: coeficiente de la penalización sobre las reglas (§4.5, Apéndice K.4); $\mathcal F^\mu_X$ es el objetivo con esa penalización · Nota: $\mu\neq\mu'$, la norma de §2.2 | regularización $L^2$ |
| $R_E,\ R_C$ | cota de la norma de las regiones, $\max_i\Vert e_i\Vert$, y de las claves, $\max_i\Vert C_i\Vert$ (Apéndice K.4, Proposición 24) | — |
| $r_C$, $c_{qv}$ | radio de una bola centrada en el origen dentro de $\mathrm{conv}\{C_i\}$ (la admisibilidad; $R_C$ acota las claves desde afuera, $r_C$ desde adentro) / constante de disipación del lazo consulta–valor, $c_{qv}:=-\lambda_{\max}\bigl(\tfrac12(W_{qv}+W_{qv}^\top)\bigr)$ (Proposición 24) | — |
| $r_S$, $r_A$ | radios numéricos de las partes simétrica y antisimétrica de los bloques de un jugador (Apéndice K.13, retardo); en una matriz antisimétrica real el radio numérico es su norma | margen de retardo $r_S+r_A<1$ · Nota: $r_A$ no es $A$, la parte antisimétrica de $J$; es su tamaño en los bloques |
| $s$, $\beta=s^k$ (rayo) | en la Proposición 23, $s$ es la escala del rayo $s\,\theta_X$ y $\beta=s^k$ la temperatura inversa que ese rayo induce · Nota: no la brecha $s$ de §3 ni la tasa $\beta$ de las copias lentas | — |
| $\bar g$, $J = S_J + A$ | pseudo-gradiente del juego lento / Jacobiano del juego, partes simétrica ($S_J$) y antisimétrica ($A$) (Apéndice K) | *game gradient / game Jacobian* (Mazumdar et al., 2020); potencial + hamiltoniano (Balduzzi et al., 2018) · Nota: este $J$ (reglas) no es $D_xF$, el Jacobiano de estados de la Proposición 4; el subíndice de $S_J$ (Apéndice K.8) la distingue de la $S=V\cdot N$ de la Definición 2 |
| $\alpha_{\text{fast}}, \beta_{\text{fast}}, \Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}}$ | pendientes fijas de la capa rápida y su discriminante (Proposición 9, Apéndice K.9) | — |
| $\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$, $\kappa_0$ | frecuencia del ciclo exacto / parte real mínima del espectro de $J$ (Apéndice K.7, Apéndice K.9) | período $2\pi/\omega_{\text{cycle}}$ (Proposición 9(iv)) · Nota: $\kappa_0$ (parte real mínima) $\neq$ $\kappa(P,E)$ (acoplamiento de Clifford, abajo) |
| $N\wedge C_i$, $\langle\cdot\rangle_k$ | conflicto (bivector, grado 2) de la valencia multivector / proyección de grado $k$ (Apéndice L) | producto cuña de Clifford; $\alpha_i=\langle NC_i\rangle_0$ es la valencia de siempre |
| $\iota$, $B_A$ | isomorfismo bivectores↔antisimétricas / bivector de $A$ (Apéndice L, Lema 3, Corolario 3) | Nota: $\iota$ no es una inclusión genérica ni $\rho(D_xF)$ |
| $\kappa(P,E)=b^Pb^E$ | acoplamiento de Clifford entre las dos conductas (Apéndice M): la definición y su estructura —Proposiciones 19–20, Corolario 5— están demostradas; sus lecturas son propuesta, y la Observación 15 (Apéndice M.3) refuta las dos canónicas | Nota: $\langle\kappa\rangle_2$ vive en $\Lambda^2(\mathbb{R}^{d_v})$ (estados), no en $\Lambda^2(\Theta)$ (reglas) — no es $B_A$; $\langle\kappa\rangle_0$ no es $\gamma$ |
| $\Gamma$ | $\Gamma(\vec v):=D\vec u(\vec v)\in\mathbb R^{n\times n}$, el Jacobiano de reacción vectorial que generaliza $\gamma=u'(v)$ (Apéndice B, Proposición 5) | $\gamma$ (acoplamiento escalar) $\neq$ $\Gamma$ (su versión vectorial); no es $\kappa=b^Pb^E$ (Apéndice M) |
| $\mathrm{Cl}(d,0)$, $B_{\text{val}}$ / $\mathrm{Cl}(m,0)$, $B_{\text{game}}$ | Clifford sobre el espacio de embedding $\mathbb{R}^d$, donde vive el bivector de valencia $N\wedge C_i$ (Apéndice L, Definición 10) / sobre el espacio de reglas $\Theta\cong\mathbb{R}^m$, donde vive $B_A$, isomorfo a $A$ (Apéndice L: Lema 3, Corolario 3) | Nota: dos espacios distintos; $B_{\text{Lewin}}$, la $B=f(P,E)$ de la Introducción, es notación de origen, no un símbolo del aparato |

**Términos propios del marco.**

| Término | Significado | Dónde |
|---|---|---|
| libertad-de-meta | $\mathcal L=1-\gamma$: cuánto acorta la brecha cada unidad extra de esfuerzo; se mide empujando a dos niveles | §3, Definición 4 |
| libertad-de-continuación | si el estado se preserva, se disuelve o explota bajo la acción del entorno. Alrededor del vacío el umbral es $\vert\lambda\vert=1$ (Definición 5); alrededor de una identidad ya formada, continuar es que las perturbaciones se apaguen, $\rho(D_xF)<1$, con margen $1-\rho$ (Proposición 4) | §4, Definición 5, Proposición 4 |
| barrera dinámica | un entorno que cancela el esfuerzo sin ninguna región bloqueada, $\gamma>1$ | §3.2 |
| Zenón, cinta, Reina Roja | los tres regímenes de la reacción: $\gamma<1$, empujar más cierra la brecha más rápido; $\gamma=1$, no cambia nada; $\gamma>1$, la cierra más lento o la abre | §3.1 |
| seguir jugando | el fin de cada jugador no es alcanzar el estado final sino no caer en él (Carse, 1986) | §4.4 |
| capa rápida / capa lenta | la dinámica de los estados con las reglas quietas / la de las reglas, mucho más lenta | §2.2, Apéndice K.4 |
| mapa acoplado $F$ | la actualización conjunta de los dos jugadores y sus copias lentas, $x=(p,p',E,E')$ | §2.2 |
| copia lenta | media móvil exponencial del propio estado, contra la que cada jugador se autorregula (*teacher* de media móvil, en aprendizaje profundo) | §2.2 |
| estabilidad rápida | con las reglas quietas, el estado vuelve a su equilibrio al perturbarlo; **local** si vale cerca de un estacionario (una rama $C^1$ de equilibrios rápidos), **global** si vale en todo el espacio | §5, Apéndice K.4 |
| juego lento de reglas | cada jugador reescribe su propia regla mientras el otro reescribe la suya | Definición 7, §4.5 |
| rama saciada | la lectura $V_i=cW_q^\top C_i$ con $c<0$, donde la recursión de la Definición 1 es un paso de descenso de gradiente sobre $\ln Z$ | Observaciones 10 y 11 |
| regiones admisibles | $0\in\mathrm{int}\,\mathrm{conv}\{C_i\}$ —o sea, una bola de radio $r_C>0$ alrededor del origen cabe en $\mathrm{conv}\{C_i\}$— y $\{C_i\}$ genera afinmente el espacio; da la coercividad de $\ln Z$, y $r_C$ fija el margen de monotonía fuerte en cada bola | Proposición 24, Observaciones 11 y 19 |
| acotación casi segura | con probabilidad 1 las iteraciones de las dos escalas quedan acotadas, $\sup_k(\Vert x_k\Vert+\Vert\theta_k\Vert)<\infty$; una de las hipótesis del teorema de dos escalas, junto con la estabilidad rápida y la Lipschitz global de los campos; tiene una mitad **rápida** (el estado) y una **lenta** (las reglas) | Hecho 5, Apéndices K.4 y K.5 |
| hoja conservada | con $W_v$ singular, el conjunto de nivel de una cantidad que la capa rápida no puede mover; la estabilidad rápida se enuncia relativa a ella | §4.5, Apéndice K.1 |
| lazo consulta–valor | la matriz $W_{qv}=W_qW_v$ (o $W_k^\top W_qW_v$); si es disipativo o expansivo decide la estabilidad rápida global de un jugador con canal lineal y $W_q$ invertible, sobre toda configuración admisible de regiones. Con el lazo disipativo, el mínimo de $\varphi$ es el cuasi-equilibrio estacionario de Lewin (§4.1) | Proposición 24 |
| regla nula | la regla $\theta=0$, a la que el *weight decay* lleva las reglas cuando el juego lento está congelado | §4.5, Apéndice K.6 |
| claves *one-hot* | una clave por patrón, un vector con un único $1$: dos claves distintas son ortogonales | Proposición 1 |
| regla balanceada | $\varphi:\{0,1\}^n\to\{-1,+1\}$ con $\hat\varphi(\emptyset)=0$: toma $+1$ y $-1$ el mismo número de veces | Proposición 21, Apéndice L.4 |

<!-- id: c619d486-e34b-46c7-a0f2-6c39104510a3 -->
## Apéndice B. $\Lambda$, $\rho$ y los límites de la linealización

El cuerpo mide la libertad-de-continuación con $|\lambda|$ (Definición 5), un objeto que
sólo existe donde el sistema es lineal o se lo puede aproximar como tal cerca de un punto
fijo. Este apéndice dice qué lo reemplaza lejos del punto fijo, o en un autómata celular,
donde no hay operador lineal del que sacar un autovalor.

<!-- id: 9f94b1d1-dec7-4a4c-b487-d9c49808f37b -->
### B.1 El objeto de cada nivel

Para un operador lineal (o un mapa linealizado en un punto
fijo) el objeto es el radio espectral $\rho = \max|\lambda|$. Para el flujo no lineal a
largo plazo el objeto es el exponente de Lyapunov máximo $\Lambda$, cuya existencia para
casi toda órbita la da el teorema ergódico multiplicativo (Oseledets, 1968). Un autómata celular es un
mapa no lineal sobre secuencias de símbolos: salvo las reglas aditivas (90, 150,
lineales sobre $\mathrm{GF}(2)$), no hay operador lineal cuyo $\rho$ gobierne la dinámica. Para las reglas 30 y 110, $\rho$ carece de referente.

<!-- id: 1409664b-d0e8-4829-88f7-9a6734eeeedf -->
### B.2 La correspondencia, y dónde se rompe

En un punto fijo $\Lambda = \ln|\lambda|$, con
$\lambda$ el autovalor de mayor módulo (el radio espectral). Lo que vale **sólo** fuera del filo
($|\lambda| \neq 1$) es que el signo de $\Lambda$ decida la estabilidad:

| $\lvert\lambda\rvert$ | linealización | $\Lambda$ |
|---|---|---|
| $<1$ | concluyente: contrae | $\Lambda = \ln\lvert\lambda\rvert < 0$ |
| $=1$ | **inconclusa** | $\Lambda = 0$, que no decide: deciden los términos no lineales (variedad central) |
| $>1$ | concluyente: expande | $\Lambda = \ln\lvert\lambda\rvert > 0$ |

Contraejemplo del filo: $x_{t+1} = x_t - x_t^3$ tiene $\lambda = 1$ en $x^* = 0$ y es
estable, con convergencia polinómica y $\Lambda = 0$; $x_{t+1} = x_t + x_t^3$ tiene el
mismo $\lambda = 1$ y es inestable. Y la corrección a "periódico = $\Lambda = 0$": un
ciclo-$k$ atractor tiene $\Lambda < 0$; $\Lambda = 0$ lo dan la rotación neutra y los puntos fijos no hiperbólicos como el $x-x^3$ de arriba. Por eso
los destinos de la Definición 6 se definen por el comportamiento cualitativo, no por
$\Lambda$.

<!-- id: 55fe1f04-dd58-4179-9b82-619fc990ccf5 -->
### B.3 Cuatro umbrales, una frontera

La diagonal de $45°$ ($\gamma = 1$, escalar), el círculo unidad ($|\lambda| = 1$, operador
lineal), $\Lambda = 0$ (flujo no lineal) y $\kappa_0=0$ (reglas, abajo) son la misma frontera
entre contraerse y expandirse, a cuatro escalas. La Proposición 3(iv), con $a=1$, y la
Observación 22 colapsan las tres primeras en el caso lineal bilateral, y la Proposición 4 fija el
peldaño intermedio. En general se usa el objeto propio de cada escala, con las salvedades de la
tabla de arriba. Este colapso vale en la rama $\gamma\ge0$; para $\gamma<0$ el Corolario 1
la separa —$\gamma=-1$ da $|\lambda|=1$ por rotación neutra, no por el mismo cruce escalar—.

**Un cuarto umbral: el nivel de las reglas.** El juego lento (Definición 7, Apéndice K)
añade una cuarta escala a la misma frontera, con su propio objeto. Ese objeto es $\kappa_0 :=
\min_{\lambda\in\mathrm{spec}(J)}\mathrm{Re}\,\lambda$ (Teorema 1, Apéndice K.7), con
$J=D\bar g(\theta^*)$ el Jacobiano del juego de reglas. Considérese la discretización de
Euler, a paso $\eta_s$, de la ecuación lenta $\dot\theta=-\bar g(\theta)$ cerca de $\theta^*$. El Apéndice K.14 muestra que el iterado real de la Definición 7 rastrea ese esquema con error $C(t_f)(\eta_s/\eta+\eta_s)$, en horizonte finito $k\le t_f/\eta_s$, bajo las hipótesis de ese apéndice: estabilidad rápida uniforme, campos Lipschitz e iterados lentos en un compacto. Linealizada, es
$\theta_{t+1}-\theta^*\approx M_s(\theta_t-\theta^*)$ con $M_s:=I-\eta_sJ$. Es el mismo tipo de mapa linealizado de la Proposición 4, un piso más arriba: $\theta-\theta^*$ es la perturbación
de una regla $\theta^*$ no degenerada, como $\delta$ lo es de una identidad $p^*$.
Para cada autovalor $\lambda$ de $J$, con autovalor correspondiente $\lambda_{M_s}=1-\eta_s\lambda$
de $M_s$, álgebra elemental de complejos da
$$|\lambda_{M_s}|^2 = 1-2\eta_s\,\mathrm{Re}\,\lambda+\eta_s^2|\lambda|^2 \quad\Longrightarrow\quad
|\lambda_{M_s}|<1 \iff \eta_s<\frac{2\,\mathrm{Re}\,\lambda}{|\lambda|^2}\ \ (\mathrm{Re}\,\lambda>0).$$
Esto dice con precisión en qué sentido $\kappa_0=0$ es la misma frontera que $|\lambda|=1$,
un nivel más arriba: $\kappa_0>0$ es **necesario pero no suficiente** para que el esquema de Euler contraiga en todo modo. Hace falta además $\eta_s$ menor que ese umbral, como la estabilidad rápida a nivel de estados pide su cota de paso ($\eta^*$ en la Observación 11; en el Apéndice K.3 la cota es de temperatura). En el límite $\eta_s\to0^+$ se recupera exactamente $\kappa_0>0$. En el filo mismo,
$\kappa_0=0$, ningún $\eta_s>0$ hace contraer a ese modo linealizado: la misma
inconclusión de la tabla de arriba, ahora a nivel de reglas —deciden los términos no
lineales, igual que en el filo de la Proposición 4—.

**Y una vez leída así, $\kappa_0$ admite un precio.** $\kappa_0$ es a la regla lo que el
margen de continuación $1-\rho$ es a una identidad (§4.1). Agregar un término
$\tfrac{\mu}{2}\|\theta\|^2$ a la energía —*weight decay*— suma $\mu\theta$ al gradiente lento,
o sea $J\mapsto J+\mu I$, y **eso corre todo el espectro rígidamente**:
$$\kappa_0 \;\longmapsto\; \kappa_0 + \mu .$$
El corrimiento es exacto **en un punto que sigue siendo estacionario** después de regularizar. Ese punto es el origen, donde el gradiente de la energía y el de la penalización se anulan a la vez. Ahí el *weight decay* compra margen uno a uno, sin depender de $J$. En $m=2$, donde la
positivo-estabilidad es $\mathrm{tr}>0\wedge\det>0$, da un umbral explícito pasado el cual
el Jacobiano en ese punto se vuelve positivo-estable. *(Mecanizado: ver Apéndice O, Teorema 1.)*
En cualquier otro estacionario la cuenta no se traslada, porque la penalización **mueve los
estacionarios**: el Jacobiano del juego regularizado se evalúa en otro punto, no es el de
antes más $\mu I$. Y ahí el resultado es el contrario: a $d\ge2$ el cero del gauge de
rotación sobrevive al *weight decay* (Proposición 23(iii)). En la instancia escalar (estado rápido fijo, fuera de su equilibrio), el equilibrio no trivial pasa a ser una silla, la frontera de
la cuenca (Apéndice K.4). El precio vale para el margen del origen, no para todo el juego. Y ese
margen sirve al Teorema 1 sólo donde la capa rápida es estable en el origen (Apéndice K.6).

<!-- id: a7d06025-c873-4899-bb0a-258f4afb6e8b -->
### B.4 La brecha como observable del espectro — sólo si alineada

La Proposición 4 no contiene la brecha $s$ como coordenada de su Jacobiano. Fuera del caso lineal bilateral ($a=1$, Proposición 3(iv) con $|\lambda_\pm|=\sqrt{|\gamma|}$), la relación general entre $\gamma=u'(v)$ y el espectro del mapa acoplado **no se deriva incondicionalmente**. Se deriva sólo bajo una hipótesis con nombre:

> **Hipótesis de alineación.** El funcional de brecha es autovector izquierdo del mapa acoplado. Entonces la brecha tiene tasa propia y esa tasa **es** un autovalor del mapa.

Y es también necesaria: para todo mapa lineal y todo funcional de brecha no nulo, existe una función de transición $\Phi_s$ con $s_{t+1}=\Phi_s(s_t)$ —lineal o no— **si y sólo si** el funcional es autovector izquierdo. Sin alineación, el vector $(-h_2,h_1)$ anula la brecha pero no su imagen, y $\Phi_s(0)$ tendría que valer dos cosas. Es la no identificabilidad de la Observación 2 vista desde el otro lado. Mecanizado en el caso lineal $2\times2$ en las dos direcciones (Apéndice O); dimensión general y caso no lineal ∅.

La consecuencia es una restricción **falsable** sobre cualquier medición (condicional): **si alineado, la tasa propia de la brecha es un autovalor del mapa acoplado** — no puede caer fuera del espectro. La cantidad restringida es esa tasa, no $\gamma=u'(v)$: en el caso bilateral $|\lambda_\pm|=\sqrt{|\gamma|}$ (Proposición 3(iv)), y $\gamma$ mismo es raíz de su propio polinomio característico sólo en $\gamma\in\{0,1\}$ (mecanizado con el contraejemplo $\gamma=4$, espectro $\{2,-2\}$). Sin la hipótesis, la brecha no es observable del espectro — no hay contradicción, sólo no-identificación.

Cuánto se puede contrastar depende de las unidades en que se lee la brecha. **Sin pesos** —los dos jugadores comparados en unidades crudas, $h=(1,-1)$— la ecuación del autovector fuerza $\gamma=1$ y una tasa $\tau=-1$: la alineación sólo sería contrastable en la frontera, un conjunto de medida cero. En las unidades del propio juego se ordenan las coordenadas como $(u,v)$, donde el mapa bilateral, $v_{t+1}=u_t$ y $u_{t+1}=\gamma v_t$, es $\bigl(\begin{smallmatrix}0&\gamma\\1&0\end{smallmatrix}\bigr)$. Ahí la brecha $u-\sqrt\gamma\,v$, es decir $h=(1,-\sqrt{\gamma})$, vale para **todo** $\gamma>0$, con tasa $\tau=-\sqrt{\gamma}$ —la de la Proposición 3(iv)— que anula el polinomio característico, y con $|\tau|\neq1$ en todo el interior. El funcional sigue siendo una brecha, antisimétrico y nulo exactamente sobre la diagonal reescalada. **Alineación y cruce quedan desacoplados**: la frontera sigue en $\gamma=1$ y la hipótesis se contrasta en un conjunto de medida plena. Las dos mitades están mecanizadas, incluido el bicondicional que confina a la brecha sin pesos (Apéndice O); para $\gamma<0$ no hay brecha alineada real.

En la instancia *softmax* la alineación es de diseño (§4.6): lo que se mide es cuánto la mueve el
acoplamiento no planeado, y dónde cae la frontera. Tasa $=0$, $R_0=1$ y $|\lambda|=1$ son tres
lecturas de ese cruce (Apéndice J).

<!-- id: 75e7e57d-9b38-4f70-b92f-087feb409e38 -->
### B.5 Qué reemplaza a $\lambda$ cuando un autovalor real no basta

La Definición 5 asume tácitamente que la persona es un autovector real de $L_E$
cerca del punto fijo. El caso genérico es que no lo sea (§4.1), y la Proposición 4 la trata
entonces por el radio espectral. Hay además tres estructuras de $L_E$ en las que leer un solo
autovalor real no basta, cada una con su propio sustituto:

- **Autovalor complejo** ($L_E$ real, sin dirección real invariante): la persona no se
  disuelve ni explota en línea recta, **rota/espirala**. El destino lo sigue decidiendo $|\lambda|$, tomando el módulo del autovalor complejo. Ya no hay una dirección fija que preservar, sino un plano que gira. El Corolario 1 ya ilustra este régimen exacto
  ($\gamma<0$: "los autovalores son imaginarios").
- **$L_E$ defectuosa** (menos autovectores que dimensiones, bloques de Jordan): el sustituto
  es el **autovector generalizado**, $L_Ep_k=\lambda p_k+p_{k-1}$ (cadena de Jordan). La identidad no se preserva limpio, se preserva **con deriva** hacia el eslabón anterior de
  la cadena.
- **$L_E$ no cuadrada** (espacio-persona $\neq$ espacio-entorno): no hay autovalor; el objeto
  es el **valor singular** ($L_E$ lleva un vector unitario a $\sigma$ veces otro, en la descomposición en valores singulares, SVD). **$L_E$ no normal**
  ($L_EL_E^{\top}\neq L_E^{\top}L_E$ — el caso genérico de la atención, que no es simétrica): tiene
  autovalores, y deciden el destino asintótico, pero no el tránsito; el tránsito lo mide el
  valor singular. La consecuencia más filosa: incluso con $|\lambda|<1$ en todo punto, un operador no
  normal puede amplificar **transitoriamente** antes de contraer. En el mapa discreto de la
  Definición 5 la amplificación de un paso es el mayor valor singular, $\|L_E\|_2$, que puede superar $1$ con $\rho(L_E)<1$. En tiempo continuo, $\dot x=L_Ex$, el mismo hueco lo mide la
  **reactividad** (Neubert y Caswell, 1997), $\lambda_{\max}\!\big(\tfrac12(L_E+L_E^{\top})\big)$. Tiene la misma forma que la parte simétrica $S_J$ que la Proposición 7 ya usa para acotar $J=S_J+A$.
  Las dos cuantifican el hueco entre "estable a largo plazo" y "seguro paso a paso". En análisis
  numérico la reactividad es la **abscisa numérica** o **norma logarítmica** (Dahlquist, 1958;
  Lozinskii, 1958–59), y en ciencia de redes explica la amplificación transitoria no normal
  (Asllani y Carletti, 2018).

**El mismo hueco, al nivel del esfuerzo.** $\gamma=u'(v)$ (Definición 3) asume lo que la
Definición 5 asume para $|\lambda|$: que el esfuerzo propio y la reacción del entorno viven en el
mismo espacio, aquí unidimensional ($v,u\ge0$, §3.1). Con $\vec v,\vec u$ de dimensión distinta,
$D\vec u(\vec v)$ es una matriz Jacobiana no necesariamente cuadrada, como $L_E$, y vale la
sustitución por valores singulares de arriba. El caso cuadrado, $\dim\vec v=\dim\vec u=n$, es una
instancia de este principio:

> **Principio (medición por perturbación, forma general).** Sea $f:\mathbb R^p\to\mathbb
> R^q$ de clase $C^1$, $x_0$ un punto de operación, $\Phi(x):=Df(x)\in\mathbb
> R^{q\times p}$. **(a)** *No identificable en reposo*: observar $f(x_0)$ solo no revela
> $\Phi(x_0)$ —para cualquier $K\in\mathbb R^{q\times p}$, $\tilde
> f(x):=f(x_0)+K(x-x_0)$ coincide con $f$ en $x_0$ y tiene $D\tilde f(x_0)=K$ arbitrario.
> **(b)** *Medición exacta, sondeo infinitesimal eje por eje*: para $l=1,\ldots,p$,
> $\lim_{\Delta\to0}\big(f(x_0+\Delta e_l)-f(x_0)\big)/\Delta$ da exactamente la columna
> $l$ de $\Phi(x_0)$; ensamblando las $p$ columnas se obtiene $\Phi(x_0)$ sin promediar.
> **(c)** *Medición por par finito, puntual sólo si $q=1$*: con $q=1$, el valor medio
> sobre el segmento da $f(x_2)-f(x_1)=\nabla f(\xi)\cdot(x_2-x_1)$, con $\xi$ en él; para $q>1$ sólo
> sobrevive la versión promediada del teorema fundamental del cálculo,
> $f(x_2)-f(x_1)=\bar\Phi(x_2-x_1)$ con
> $\bar\Phi:=\int_0^1\Phi\big(x_1+t(x_2-x_1)\big)\,dt$ —exacta como identidad, pero
> $\bar\Phi$ no es, en general, $\Phi$ en ningún punto del segmento. **(d)** *Cuando
> $p=q$*: $\Phi=S+A$, parte simétrica/antisimétrica —cita la Proposición 7, no se
> re-prueba.

Sus cuatro instancias, como sustituciones de $(p,q,f,x_0)$:

| Instancia | $p{=}q$ | $f$ | $x_0$ | Ruta usada |
|---|---|---|---|---|
| §3.2 (Definición 3/4, Proposición 2) | $1$ | $u(\cdot)$ | $v_0$ | (a) Observación 2; (c) Proposición 2, exacta por ser $p=q=1$ |
| Apéndice K.11 (Observación 6, Proposición 10) | $p=m,\,q=n$ ($x^*:\mathbb R^m\to\mathbb R^n$, Definición 7, no $p=q=m$) | $x^*(\cdot)$ | $\theta_0$ | (a) Observación 6; (b) Proposición 10, eje por eje —ruta (b) no exige $p=q$— |
| Apéndice C (fluctuación-disipación) | $p=d,\,q=d_v$ (cuadrada sólo si $d_v=d$, que la Definición 1 no exige) | $b(\cdot)$ | $N_0$ | (a) trivial —$\mathrm{Cov}_w(V,C)$ es cerrada, no exige sondeo—; (d) $S+A$ vía Proposición 7, cuando $d_v=d$ |
| Proposición 5, a continuación (γ vectorial) | $n$ | $\vec u(\cdot)$ | $\vec v_0$ | (c) primero, exacta como promedio; (b) con $n$ sondeos eje por eje |

<!-- id: 4b07ec5c-e9ee-4b60-aea4-33aa18e942ca -->
> **Proposición 5 (el test de dos niveles, caso vectorial).** Sea $\vec u(\cdot)$ de
> clase $C^1$ en un entorno de $[\vec v_1,\vec v_2]\subset\mathbb R^n$, con
> $\Gamma(\vec v):=D\vec u(\vec v)\in\mathbb R^{n\times n}$ generalizando $\gamma=u'(v)$.
> Por la parte (c) del Principio,
> $$\vec u(\vec v_2)-\vec u(\vec v_1) = \bar\Gamma\,(\vec v_2-\vec v_1), \qquad
> \bar\Gamma:=\int_0^1\Gamma\big(\vec v_1+t(\vec v_2-\vec v_1)\big)\,dt,$$
> una identidad **exacta**, insesgada para el Jacobiano **promediado a lo largo del
> segmento** $\bar\Gamma$ —se pierde la lectura puntual $\xi$ del caso escalar (Proposición
> 2), no la insesgadez—. Con sondeos eje por eje, $n$ sondeos —uno por eje— reconstruyen $\Gamma$
> completo (no sólo $\bar\Gamma\delta$), por la parte (b) del Principio, que en Coq es la
> definición de $\Gamma$ por sus derivadas parciales; que ningún número menor alcance no está
> demostrado, y no vale con estructura conocida (una $\Gamma$ dispersa pide menos) —el costo de
> sondeo ya declarado para el caso escalar, ahora escalando con $n$—. Cuando $\vec v,\vec
> u$ viven en el mismo espacio ($\Gamma$ cuadrada), $\Gamma=S+A$ por la parte (d) del
> Principio (Proposición 7) —la misma dicotomía contracción/rotación aplicada al esfuerzo
> en vez de al juego de reglas.
> **Qué se generaliza y qué no.** Lo que pasa al caso vectorial es el **Jacobiano** y su
> partición $S+A$, no un margen escalar: la lectura informal de $\mathcal{L}=1-\gamma$ como
> *«progreso neto por unidad de esfuerzo»* exige además una norma sobre $\vec v$ —decidir
> qué cuenta como *una unidad* de esfuerzo cuando el esfuerzo tiene $n$ componentes—, y este
> paper **no elige ninguna**. No hace falta para el espectro, que no depende de la norma. Sí
> depende de las unidades: el espectro de $\Gamma$ es invariante bajo reescalados que traten igual
> a $\vec u$ y a $\vec v$, y no bajo otros, como en el caso escalar (§3.1).
> *(Verificación mecánica: Apéndice O.)*

Cuando la identidad no es una sola dirección sino un **subespacio** de comportamientos, el
objeto que la preserva no es un vector propio sino una matriz $Q_P$ cuyas columnas generan un
subespacio invariante: $L_EQ_P=Q_PM_P$, con $M_P$ la dinámica reducida dentro de ese subespacio. El autovector es el caso $\dim=1$ ($M_P$ escalar). Las cuatro sustituciones son álgebra lineal
estándar: $|\lambda|$ no es la única lectura posible del "vuelve en su misma dirección".

<!-- id: ab92906d-5b40-408a-b2e0-c4d40190b7fa -->
## Apéndice C. Tres lecturas de la misma computación

La conducta de la Definición 1 es un solo objeto con tres relecturas: la identidad de la
Observación 1 se lee, término a término, como atención, como un ciclo de codificación
predictiva y como un promedio térmico. La columna de física estadística y las lecturas
bayesianas de la de codificación predictiva (prior, posterior, evidencia) son **identidades
exactas** (se derivan abajo). El resto de esa columna es un diccionario de **modelado**, no una
identidad derivada acá. Friston mismo conecta su marco de
inferencia activa con la atención de los *transformers*, que según él funciona porque codifica
implícitamente un modelo generativo no-markoviano (Parr, Pezzulo y Friston, 2025).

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
Gibbs, $Z$ es una función de partición (a la vez la evidencia bayesiana $p(y)$). La conducta $b$ es una media posterior y un promedio térmico, y $\mathcal{F} = -\ln Z$ es la energía libre
(el puente entropía↔partición es Jaynes, 1957). Una salvedad de escala: con la
temperatura dimensional $T$ y energías $E_i = -\alpha_i$, la energía libre es $\mathcal{F} = -T\ln Z$. La forma compacta $\mathcal{F} = -\ln Z$ vale en la convención
adimensional $T=1$ con energías escaladas $E_i = -\alpha_i/T$. Difieren en el factor $T$ y
no se mezclan.

**El filtro rápido es óptimo en divergencia de Kullback–Leibler (KL).** Bajo la lectura de física estadística, la conducta $b=(V\cdot N)/C$ no es sólo una normalización elegida a mano, sino la solución de un problema variacional. Sea $q=(q_1,\ldots,q_R)$ una distribución sobre regiones y $E_i:=-\alpha_i$ la energía; defínase la **energía libre variacional** como $\mathcal{F}[q]:=\sum_i q_i E_i - T(-\sum_i q_i\ln q_i)$ (energía esperada menos $T$ por la entropía). Entonces: (1) el *softmax* $w_i=e^{\alpha_i/T}/Z$ es el **único minimizador** de $\mathcal{F}[q]$; (2) el mínimo vale $\mathcal{F}[w]=-T\ln Z$, la energía libre termodinámica ya en la tabla; (3) para toda $q$,
$$\boxed{\;\mathcal{F}[q]-\mathcal{F}[w]\;=\;T\cdot \mathrm{KL}(q\,\Vert\,w)\;\ge\;0\;}$$
con igualdad syss $q=w$ — la desigualdad de Gibbs / Donsker–Varadhan (Jaynes, 1957; ver también Amari, 2016). Esto confirma que el numerador $S=V\cdot N$ suministra el término de *evidencia*×*virtud*, y la división $/C=/Z$ **es** el costo entrópico/KL de comprometerse con la distribución $w$. **Nota:** esta $\mathcal{F}$ es la *entrópica* del régimen softmax real; el régimen linealizado de Apéndice K.2 usa una $\mathcal{F}$ *cuadrática* complementaria, no conflictiva. Las tres afirmaciones están mecanizadas con $R$ general, sobre todo el símplex (Apéndice O).

**La respuesta es la covarianza (fluctuación-disipación).** La conducta $b$ responde a la
necesidad $N$ exactamente como un observable de física estadística responde a un campo
aplicado: $\partial b/\partial N = (1/T)\,\mathrm{Cov}_w(V,C)$, con
$\mathrm{Cov}_w(V,C):=\sum_i w_i V_iC_i^{\top} - b\,\langle C\rangle_w^{\top}$ la
covarianza bajo la propia distribución de atención $w$ entre las virtudes $V$ y las claves $C$. Es el teorema de fluctuación-disipación / respuesta lineal (Kubo, 1957), aplicado término a término al renglón "campo aplicado" de la tabla. El bloque que la
genera, el Jacobiano del softmax $\partial w/\partial\alpha=(1/T)(\mathrm{diag}(w)-ww^{\top})$,
es a la vez la covarianza del indicador bajo $w$ y la información de Fisher de la
familia exponencial con parámetro natural $\alpha/T$ (Amari, 2016). Es el mismo Jacobiano que aparece en la literatura de redes neuronales como la derivada del *softmax* (Bridle,
1990). Es el principio de medición por perturbación (§3.2, Apéndice B.5) un piso más abajo, con una
covarianza en vez de $\gamma=u'(v)$. Quien conoce el modelo tiene $\mathrm{Cov}_w(V,C)$ en forma
cerrada, sin sondeo. Desde afuera, con la conducta observada a necesidad constante, la
sensibilidad no se revela: hay que perturbar $N$. Verificado en Coq en dimensión y número de regiones
generales (Apéndice O).

**El denoiser exacto de un modelo de difusión es esta misma atención.** Considérese la distribución empírica de dos puntos $\{+1,-1\}$ convolucionada con ruido gaussiano de
varianza $t$ (proceso de difusión hacia adelante $dx_t=dw_t$). Para ella, la media posterior exacta
de Tweedie $\hat x_t(x)=\mathbb E[x_0\mid x_t=x]$ es literalmente la conducta $b$ de la Definición
1 instanciada con dos regiones ($C_+=+1,C_-=-1$), virtudes $V_+=+1,V_-=-1$ y temperatura $T=t$. En fórmula, $\hat x_t(x)=\tanh(x/t)=w_+\cdot(+1)+w_-\cdot(-1)$, con $w_\pm$ el *softmax* usual. Esa media posterior es también el score exacto vía $s_t(x)=(\hat x_t(x)-x)/t$ (Chen, 2026).
La identidad general es la fórmula de Tweedie estándar (Efron, 2011): para $R$ puntos $c_i$, la
posterior es el *softmax* de $\langle x,c_i\rangle-\lVert c_i\rVert^2/2$ a temperatura $t$, y
$\hat x_t(x)=\sum_iw_i(x)c_i$. Con puntos de igual norma el sesgo se cancela y queda la valencia
bilineal de la Definición 1; con normas distintas es la Definición 1 con un sesgo por región. Coincide, término a término, con la regla de actualización de las redes de Hopfield
modernas (Ramsauer et al., 2020). La equivalencia score-exacto↔atención es un resultado
publicado, del que la Definición 1 hereda una instancia.

**Nota:** esta instancia exacta,
$V_+=1,V_-=-1$, es la misma con que la Observación 7 (Apéndice K.13) muestra que la estabilidad rápida es **falsa**: $p^*=0$ es repulsor, $F'(0)=1+\eta/T>1$ para todo $\eta,T>0$. La Observación 8 extiende el fallo a una bola abierta de virtudes centradas alrededor de $V=C$. Dos
consecuencias no requieren demostración nueva: el
límite $T\to0$ del *softmax* (Apéndice F.1) ya implica que el denoiser colapsa al vecino más cercano cuando $t\to0$. La entropía $H(w)$ ya mide, sin ecuación adicional,
el "efecto de interpolación" de Chen (2026) (interpolación = $H(w)$ alta; memorización =
$H(w)\to0$). Que la media posterior es esta atención, con $R$ puntos y en cualquier dimensión,
está mecanizado (Apéndice O): con un sesgo por región, o sin él si los puntos tienen igual norma.
La relación con el score es la fórmula de Tweedie, citada.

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
> $\Delta V_i=W_v\,\Delta e_i+\Delta W_v\,e_i+\Delta W_v\,\Delta e_i\neq0$: que cambien las regiones o $W_v$. $W_v$ está
> fijo a escala rápida (§2.2), y la Observación 5 (Apéndice K) prueba que el flujo de reglas lento
> no lo empuja ($\nabla_{W_v}\mathcal{F}=0$): sólo el *weight decay* lo achica. Con las regiones
> fijas y sin *weight decay*, el término de transmisión es, por lo tanto, **idénticamente
> cero** en las dos escalas: todo el cambio de $b$ es **selección pura**. A escala rápida, con
> las reglas quietas, su tasa es la respuesta de $b$ al movimiento de la necesidad $N=W_qp$, la
> covarianza de fluctuación-disipación de más arriba, $\partial b/\partial N=(1/T)\,\mathrm{Cov}_w(V,C)$.
> A escala lenta se suma la respuesta al movimiento de las claves, que la sorpresa reescribe a
> través de $W_k$. La Observación 5 prueba
> $\nabla_{W_v}\mathcal{F}=0$ para **lo que sea que ocupe la ranura de valor**, porque $Z$ no
> la contiene; leerlo como "el repertorio de **virtudes** es fijo" usa además que las virtudes
> son lo que ocupa esa ranura, cosa que da la Proposición 1 —la salida del autómata es la
> salida de la regla— y no la Observación 5 sola. En el juego acoplado las regiones se leen del
> estado del otro jugador (Definición 7), y su movimiento es transmisión. El otro canal que la
> activa —agregar o quitar un token del repertorio $\{V_a\}$ mismo— se trata como
> trasfondo aquí y se desarrolla en el Apéndice H.8 (la red de $S$: qué mueve, y qué no
> mueve, el repertorio de virtudes). *(Demostración: Apéndice
> G.3.)*

**La covarianza tiene una compañera del lado-virtud.** La dispersión de las virtudes bajo
la propia atención, $\mathrm{Var}_w(V):=\sum_iw_i\|V_i-b\|^2=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2$
(identidad de varianza de Gini), le da a la métrica $c(a,b):=\|V_a-V_b\|$ del Apéndice
H.8 un rol dinámico. Con lectura atada $W_v=W_k$ (luego $V=C$),
$\mathrm{tr}\,\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$. Por lo tanto, la sensibilidad de
fluctuación-disipación tiene traza igual a la mitad de la longitud-de-arista cuadrática
media de la red de virtudes,
$\mathrm{tr}\,(\partial b/\partial N)=(1/2T)\sum_{i,j}w_iw_j\|V_i-V_j\|^2$. Verificado en Coq en dimensión general (Apéndice O).

**La moneda es la información.** Los pesos $w$ son una distribución. Su entropía
$H(w) = -\sum_i w_i \ln w_i$ (Shannon, 1948) mide cuán enfocada ($H$ baja) o difusa ($H$
alta) es la conducta. La temperatura la regula: el límite $T \to 0$ de la Proposición 1
es $H(w) \to 0$, la conducta máximamente enfocada. Minimizar el error es minimizar la
sorpresa $-\ln p(y)$. Con un aviso que importa: **la entropía no es la complejidad**. $H(w)$
mide cuán enfocada está la conducta de un paso, no el destino de la órbita: a temperatura cero
es nula en todo patrón de la Vida, vivo o muerto (Apéndice D). Por eso «más entropía» no es «más libre».
El rincón frío, $H(w)\to0$, no es un óptimo sino un borde, y tiene un eco empírico en la
dinámica de **aprendizaje**, no en la conducta $b$ de un paso. Zhai et al. (2023) documentan
que el colapso de la entropía de atención **desestabiliza** el entrenamiento de
*transformers*, y proponen una reparametrización espectral ($\sigma$Reparam) para evitarlo.

**El límite opuesto recupera cardinalidad.** Cuando $T\to\infty$, $\alpha_i/T\to0$,
$w_i\to1/R$, y $H(w)\to\ln R$: la regla de cardinalidad de Pattanaik y Xu (1990) —contar
opciones— es exactamente el límite de temperatura infinita del conteo efectivo
$e^{H(w)}$ de este campo. A $T$ finita, $e^{H(w)}\le R$, y contar opciones sobreestima la
libertad en la medida exacta en que la atención está concentrada. Es la misma simetría que
la Proposición 1 en el otro extremo del eje ($T\to0$ da el autómata celular clásico). Y
una opción añadida $e_{R+1}$ no vale $+1$ sino $\varepsilon\|V_{R+1}-b\|$: su propio peso de atención, $\varepsilon=e^{\alpha_{R+1}/T}/(Z+e^{\alpha_{R+1}/T})$, por su distancia a la conducta vigente. Ese valor se anula si la opción es inatendible (Sen, 1985) o si su virtud es la conducta
vigente, $V_{R+1}=b$, sin axioma adicional. Duplicar una opción con $V_i\ne b$ mueve $b$ hacia $V_i$
y sí vale; la objeción de los duplicados (Sugden, 1998; van Hees, 2004) se recupera sólo cuando la
virtud duplicada ya es la conducta, $V_i=b$.

<!-- id: 27f4b266-dc72-42cd-ad04-a4c2bc1a56e1 -->
## Apéndice D. Vida como secuencia: precisiones y empoderamiento

Una vida va del nacimiento, $\langle s\rangle$, a la muerte, $\langle/s\rangle$, y el fin no es
ganar sino seguir jugando: es la lectura de $p_{t+1}=p_t+\eta\,b_t$ como secuencia
autoregresiva de §4.4, con life2vec como instancia real. Primero, una precisión negativa: la entropía $H(w)$ de la conducta
(Apéndice C) **sola no distingue vida de muerte**. Por la Definición 1, una persona que se disuelve ($p\to0$) lleva todas las valencias
a cero y la atención a la uniforme, así que la disolución tiene $H(w)$ en su **techo**, igual que una persona que recién empieza. En el caso trabajado de temperatura cero (Proposición 1)
$H(w)=0$ en todo patrón, vivo o muerto, porque la atención es siempre una selección dura. La
entropía mide cuán enfocada está la conducta, no si el estado se sostiene.

Lo que sí separa los
desenlaces es el par de la Observación 13 —$H(w)$ junto con el número de virtudes distintas
alcanzables— y, sobre la trayectoria, los destinos del Apéndice E. La muerte, $\langle/s\rangle$, es un destino del que no se vuelve, no un valor de $H(w)$. Es la lectura de §4.4, cuyos dos casos son los destinos vacío (un estado absorbente) y escape de la Definición 6.

> **Nota (seguir jugando, leído como opcionalidad).** Seguir jugando (Carse, 1986) es no
> disolverse ni explotar. Una lectura de qué es: mantener alcanzables muchos futuros distintos,
> la **opcionalidad**, que la teoría de control formaliza como **empoderamiento** (*empowerment*):
> la capacidad del canal **actuación–percepción**, entre las acciones propias y lo que el agente
> después **percibe**,
> $$\mathfrak{E} := \max_{p(\text{acción})} I(\text{acción}_{1:k}\,;\,\text{sensor}_{t+k}),$$
> el máximo, sobre cómo el agente elige actuar, de la información mutua $I$ (cuánto predice su
> acción su propia percepción futura: si predice mucho, el agente tiene control; si predice poco,
> da lo mismo lo que haga) entre sus próximas $k$ acciones y el estado de sus sensores al llegar
> (Klyubin, Polani y Nehaniv, 2005; para el tratamiento canónico, Salge, Glackin y Polani,
> 2014). El canal termina en el **sensor** y no en el estado del mundo: esa centralidad en el
> agente es lo que hace de $\mathfrak{E}$ una medida de control *propio* y no de influencia
> objetiva, y es la razón por la que se define sin referencia a ninguna tarea.
> Un estado absorbente ($\langle/s\rangle$) tiene opcionalidad nula ($\mathfrak{E}=0$, nada de
> lo que se haga cambia el futuro). Que sostenerse en la banda central (Apéndice E.1) la mantenga
> positiva pide leer $w$ como política de muestreo (Observación 13); con la conducta determinista de
> la Definición 1, $\mathfrak E$ no tiene contenido. La opcionalidad está acotada por el tamaño del **alfabeto combinatorio** de
> estados alcanzables, $\mathfrak{E}\le \ln|\mathcal{A}|$ (cota estándar de capacidad de canal,
> Shannon, 1948): más combinaciones distintas del diccionario de tokens dan más techo. Contra la
> literatura de medición de la libertad, la cota pone un **tercer descuento** sobre la regla de
> contar opciones que axiomatizan Pattanaik y Xu (1990). Las objeciones clásicas a esa regla son
> que las opciones no son igual de **diversas** y que no todas se **valoran** igual (Sen, 1985);
> el descuento de $\mathfrak{E}$ es de **controlabilidad**: $\ln|\mathcal{A}|$ es la cardinalidad
> nominal del conjunto alcanzable a $k$ pasos y $\mathfrak{E}$ es cuánto de ella se ejerce. Es
> una **propuesta de lectura**, no un resultado: no se prueba aquí que $\mathfrak{E}$ gobierne
> ninguna de las dinámicas del cuerpo, ni que coincida con $1-\gamma$ o con $|\lambda|$. La
> Observación 13 (Apéndice L.3) liga $\mathfrak{E}$ con $H(w)$, bajo una lectura adicional de $w$.

<!-- id: e8c0507c-68e5-4c6c-91e6-506667d0cc5c -->
## Apéndice E. La clasificación teoría-independiente

Aquí los sistemas guiados por reglas se clasifican por su destino, con el estado del conocimiento
de cada celda. E.1–E.3 no dependen del cuerpo, que aparece sólo como ejemplar de una celda; las dos
libertades entran al final (E.4), como lectura del mapa.

El objeto mínimo es un estado $x$ y una regla $\varphi$ con $x_{t+1} = \varphi(x_t)$.

<!-- id: e6b97a10-1dbd-4782-931c-105661bbea16 -->
### E.1 El eje de destinos

Cualquier sistema guiado por una regla que se repite en el tiempo termina en uno de un
puñado de finales cualitativos, sin importar de qué sistema se trate. Se apaga, se estanca
en un punto, cae en un ciclo, sostiene una complejidad persistente, se vuelve caótico pero
acotado, o escapa sin límite.

<!-- id: 12ecc9d2-c308-49f3-abfa-968ce7335aa2 -->
> **Definición 6 (destinos cualitativos).** Sea $\varphi: X \to X$ un mapa sobre un espacio
> métrico y $O(x)$ la órbita de $x$. Se distinguen seis **destinos**:
> **vacío** (la órbita converge a un estado degenerado designado: el tablero homogéneo, el
> origen), **atractor-fijo** (converge a un punto fijo no degenerado), **ciclo** (cae en
> una órbita periódica, o es atraída por una), **complejidad-marginal** (acotada,
> no eventualmente periódica ni atraída por una órbita periódica, y sin converger a un punto:
> con estructuras localizadas persistentes que interactúan —su forma típica en autómatas
> celulares— o, sin ellas, sin cumplir la condición del caos-acotado —la rotación neutra,
> cuasi-periódica con $\Lambda=0$, o la acumulación en un ciclo heteroclínico—),
> **caos-acotado** (acotada, con conjunto $\omega$-límite que no está formado sólo por puntos
> fijos, órbitas periódicas y órbitas que conectan puntos fijos, y con sensibilidad exponencial
> sobre él, $\Lambda>0$; una órbita acotada con $\Lambda>0$ que converge a una silla, o que
> se acumula en un ciclo repulsor, **no** es caos) y **escape** (la órbita no está acotada:
> sale de todo conjunto acotado). Las condiciones de complejidad-marginal y de caos-acotado
> no son disjuntas —una órbita con estructuras localizadas persistentes puede tener
> $\Lambda>0$—; cuando una órbita cumple las dos se la clasifica como complejidad-marginal, y
> con esa precedencia los seis destinos parten las órbitas: toda órbita acotada que no
> converge a un punto, no termina en un ciclo y no es caos-acotado es, por definición,
> complejidad-marginal.

Candidato de lectura para el **atractor-fijo**, no desarrollado aquí: los **puntos
focales** de Schelling (1960), como equilibrio de coordinación al que converge un juego de dos reglas heterogéneas sin que nada en el marco las coordine explícitamente. Un punto focal es una opción que todos eligen sin comunicarse, sólo porque se destaca.

La complejidad-marginal es la clase peor definida del eje, y se usa como etiqueta
descriptiva, no como invariante calculable. La pertenencia a las clases de comportamiento de
un autómata celular es indecidible (Hecho 4, Apéndice F.5), de modo que ninguna definición
efectiva podría partir el eje con exactitud. Por eso cada celda lleva su estatus.

Las dos columnas extremas son muerte —disolución y explosión, los $\langle/s\rangle$ del
Apéndice D—; la vida es la banda central.

**$\Lambda$ y $|\lambda|$ ordenan el eje pero no lo particionan.** Tres hechos. El vacío es un subcaso de contracción y lo separa el atractor, no $\Lambda$. Un ciclo atractor tiene $\Lambda < 0$, no $\Lambda = 0$ (Apéndice B.2). Caos-acotado y escape pueden tener ambos $\Lambda > 0$, y los separa la acotación. Y una heurística,
que no es un hecho: la literatura de clasificación asocia la complejidad-marginal con
$\Lambda\approx0$ (Apéndice F.3). Pero en un autómata celular el valor de $\Lambda$ depende
del exponente que se elija para definirlo, y la precedencia de la Definición 6 no lo usa. El discriminador real es el destino cualitativo; $\Lambda$ es la brújula, no la
frontera (Apéndice B).

<!-- id: e41510d1-c767-4a21-ad66-8f141ac7209b -->
> **Lema 1 (finito implica eventualmente periódico).** Si el espacio de estados $X$ es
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

Marcas epistémicas: **✓** demostrado (con referencia) · **~** conjetura · **≈** heurística
o evidencia empírica · **∅** vacío (no explorado) · **—** imposible por construcción. Es otro
eje que el del resto del paper: allí ⊢/◐/∅ dicen si un resultado está **mecanizado** en Coq
(Apéndice O), y una celda ✓ aquí no dice nada de eso. Cada
celda afirma: *existe un ejemplar de esta combinación, con este estatus*. Si una celda
lleva dos marcas, son dos afirmaciones distintas (detalladas en las notas).

**Bloque A — reglas discretas.** Las celdas se leen sobre el tablero **infinito**: con alfabeto
finito el espacio de configuraciones es compacto, así que la columna escape es imposible y se
deja en `—`. En un tablero **finito** el Lema 1 dice más: toda órbita cae en un ciclo, de modo
que también c-marginal y caos-acotado quedan vacíos ahí. La universalidad de la regla 110 y el caos de la regla 30 son fenómenos del tablero no acotado. Por eso la regla 30 es
caos-acotado, nunca escape, y lo es en el tablero infinito.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F1** 1 autómata fijo | ✓ | ✓ | ✓ | ✓ ~ | ≈ ~ | — |
| **F2** 2 autómatas distintos | ∅ | ∅ | ≈ | ∅ | ≈ | — |
| **F3** barrido de parámetro | ≈ | ≈ | ≈ | ≈ ~ | ≈ | — |
| **F4** adaptativa·heterogénea | ∅ | ∅ | ≈ | ≈ | ∅ | — |

Notas del bloque A. **F1** (Conway/Wolfram): vacío = regla 128 se apaga; atractor-fijo =
*still life*; ciclo = *blinker*; c-marginal = regla 110 y el Juego de la Vida. La universalidad de la regla 110 es teorema (✓, Cook, 2004); la lectura "marginal ↔ cómputo" es conjetura (~, Langton, 1990; objetada). Caos-acotado = regla 30, donde $\Lambda > 0$ es medición
empírica (≈) y la aperiodicidad es problema abierto (~, Wolfram, 2002). **F2** (dos reglas
fijas distintas): los autómatas no uniformes dan ejemplares empíricos: ciclos largos en híbridos
aditivos 90/150 (≈), dinámica desordenada en mezclas (≈). Lo inexplorado (∅) es la interfaz espacial de dos reglas. **F3** (barrido de una regla compartida): el barrido de
Wolfram/Langton; sus fases son empíricas (≈) y el borde suma la conjetura "borde ↔
cómputo" (~, objetada por Mitchell, Hraber y Crutchfield, 1993). **F4** (reglas discretas
que co-adaptan): existe por vía evolutiva: autómatas evolucionados por algoritmo genético
(Mitchell, Hraber y Crutchfield, 1993) y la programación celular de Sipper (1997), con
sincronización (→ ciclo, ≈) y cómputo por partículas (→ c-marginal, ≈). Sólo la vía por gradiente está mal formada (no hay gradiente sobre reglas discretas). El resto queda ∅,
no —.

**Bloque B — reglas continuas.** El estado no está acotado: el escape aplica.

| fila | vacío | atractor-fijo | ciclo | c-marginal | caos-acotado | escape |
|---|---|---|---|---|---|---|
| **F5** 1 mapa fijo | ✓ | ✓ | ✓ | ✓ ≈ | ✓ | ✓ |
| **F6** 2 mapas fijos | ✓ | ✓ | ✓ | ∅ | ~ | ✓ |
| **F7** barrido / aprendizaje | ~ | ✓ | ✓ | ✓ ≈ | ✓ | ✓ |
| **F8** co-aprendizaje | ∅ | ✓ | ✓ | ∅ | ~ | ✓ |

Notas del bloque B. **F5**: punto fijo, ciclo atractor (logístico $x\mapsto3.2\,x(1-x)$) y escape son estándar (✓). El caos acotado en mapas suaves es teorema: parámetros de medida positiva
con $\Lambda>0$ en la familia logística (✓, Jakobson, 1981) y atractor extraño de Hénon en
dimensión 2 (✓, Benedicks y Carleson, 1991). En c-marginal hay dos afirmaciones: el
inicio del caos en el punto de acumulación del doblaje de período está probado (✓,
Feigenbaum, 1978; prueba de Lanford, 1982) y leerlo como "complejidad tipo Clase 4" es
heurística (≈).

**F6**: el punto fijo acoplado y el escape del caso lineal son la
Proposición 3 (✓, para pendientes reales arbitrarias). También lo son el vacío y el ciclo. Vacío: sin términos independientes el punto fijo es el origen, y con $|ac|<1$ toda órbita converge a él. Ciclo: con $ac=-1$ toda trayectoria es periódica de período 4, un ciclo **neutro** como el de F8. El caos acoplado queda ~. **F7**: el barrido continuo de un parámetro es el ejemplar canónico y ahí casi todo es
teorema (Feigenbaum, Lanford, Jakobson). La lectura de aprendizaje aporta convergencia
convexa y divergencia con paso grande (✓). Los ciclos y el caos *de aprendizaje* siguen
siendo ~.

**F8** (dos reglas continuas que co-adaptan — la frontera): la Proposición 9
(Apéndice K) resuelve el caso lineal-cuadrático y puebla tres celdas con teorema. Son atractor-fijo
(✓, régimen $\beta_{\text{fast}} - \alpha_{\text{fast}} < 2$), ciclo (✓, órbitas cerradas exactas en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$; ciclo
**neutro**, no atractor) y escape (✓, $\beta_{\text{fast}} - \alpha_{\text{fast}} > 2$). El caos de dinámicas de
aprendizaje acopladas tiene respaldo en **replicadores acoplados** (Sato y Crutchfield, 2003), que exhiben caos en el análogo de aprendizaje evolutivo. Ese respaldo **no prueba** caos para gradientes de atención, pero sugiere la misma patología (rotación adversarial $A \neq 0$ en $J$). Precisión de alcance: para reglas **escalares** ($m_P=m_E=1$, el caso que resuelve la
Proposición 9) el caos acotado de la ecuación lenta está **excluido** —Poincaré–Bendixson, Proposición 13 (Apéndice L), bajo la
estabilidad rápida y con estacionarios aislados—. El iterado de paso finito es un mapa del plano, que sí puede ser caótico
(F5), así que la marca `~` de esta celda vive en $m\ge3$ para la ecuación y en todo $m$ para el iterado.

**Recuento de las dos tablas.** De las 48 celdas, 22 llevan al menos una marca **✓**, 9 son
**∅** puro y 4 son **—** (imposibles por construcción). Las **13** restantes se reparten en 3 de
sólo **~**, 8 de sólo **≈** y 2 que llevan ambas. Contadas como marcas y no como celdas, **~**
aparece 6 veces y **≈** 12, porque algunas conviven con un **✓** en la misma celda.

<!-- id: dff0584a-5860-4c31-bee7-d30c4bce551f -->
### E.4 El eje de interacción y la lectura del proyecto

Las columnas miden el destino de la trayectoria. La **interacción** entre dos subsistemas
tiene otro eje: el acoplamiento $\gamma = u'(v)$, la pendiente con que el entorno responde al esfuerzo propio. Un entorno inerte es el caso $\gamma=0$. Lo que hace falta para que sea
distinto de cero es un entorno que **responda**, es decir un segundo jugador con curva de
reacción. En las filas heterogéneas (F2, F4, F6, F8) hay dos reglas. En las que comparten una
(F1, F3, F5, F7), el tablero como $E$ y el patrón como $P$ es una imagen (§2.3), y las dos
libertades no pasan solas a ellas. En el caso bilateral afín, la Proposición 3 lo resuelve por
completo; con $a=1$, el Corolario 1 lo lee en $\gamma$, signo incluido.

Qué revela el mapa. Lo demostrable se concentra en F1 (regla única fija) y F5/F7 (mapas
suaves): territorio de Wolfram y de la teoría clásica de sistemas dinámicos. Las
conjeturas se apilan en el borde (c-marginal) y en las filas adaptativas, y los vacíos
dominan las filas heterogéneas. Se sabe casi todo de una regla fija; de varias reglas que
cambian, sólo lo local y lo lineal-cuadrático.

La lectura del proyecto, separada del mapa: la libertad-de-continuación es el eje de
columnas (continuar es la banda central y morir son los extremos: §4.1). La libertad-de-meta es el eje de interacción (Corolario 1). La fila F8, y su sombra discreta F4, es el
juego lento de reglas: su teoría local está en Apéndice K (Teorema 1, Proposición 9) y lo que falta, en el Apéndice N.

<!-- id: f70f4550-1d54-4342-88d8-60c0ed1937bd -->
## Apéndice F. Ejemplo trabajado: autómatas celulares y atención a temperatura cero

Todo lo anterior tiene un modelo donde se lo ve correr, el de §2.3. En esa imagen el
tablero es el entorno, un patrón la persona y la regla su subjetividad $S=V\cdot N$. Su **forma** es $C$: cada condición-vecindario
es una configuración de celdas —átomos; la regla son bits—, y la configuración presente del
tablero elige, a través de la consulta, cuál de esas formas está ahí (Proposición 1). La regla no
es $\gamma$: $\gamma$ es la pendiente de un entorno que responde, y con una regla compartida que
reemplaza el estado no hay curva de reacción que medir (§2.3).

<!-- id: 33acb515-8c1b-457d-bf3c-630a9b110bb7 -->
### F.1 El puente exacto

La identidad de la Proposición 1 (§2.3) dice que el autómata clásico es atención a temperatura cero. Pide tres salvedades. La salvedad (i) es que el autómata **reemplaza** el estado ($p_{t+1} = b$) y arma la
consulta siguiente con los valores de las vecinas, mientras la Definición 1 **suma** la conducta al estado
($p_{t+1}=p_t+\eta b_t$). Ninguna es una versión suave de la otra: son dos cableados de la **misma lectura** $b(T)$,
con puntos fijos distintos ($b=p$ en el reemplazo, $b=0$ en la suma). La familia que sí contiene el reemplazo
es el cableado amortiguado del Apéndice K.3, $p_{t+1}=p_t+\alpha(b_t-p_t)$, en su extremo $\alpha=1$. Por eso un resultado sobre la dinámica aditiva (la Proposición 24, por ejemplo) no se traslada solo al autómata; lo que sí se traslada es lo que depende únicamente de $b(T)$.

La salvedad (ii) es que la construcción usa **dimensión de comparación y dimensión de valor distintas**: las claves son one-hot en $\mathbb{R}^m$ y las virtudes son escalares, $\varphi(i)\in \mathsf A$. Es justamente lo que la Definición 1 permite al no atar $d_v$ a $d$. Esa separación fuerza que la tabla de reglas
ocupe la ranura de valor y no la de clave.

La salvedad (iii) es que la identidad exige que las claves cumplan una condición de
autodominancia de Gram (Apéndice L, Proposición 16). Cualquier familia de vectores unitarios **distintos** la cumple; no hace falta ortogonalidad. Sin ella (claves no
unitarias mal escaladas, por ejemplo) el $\arg\max$ puede no recuperar la regla, aun con
claves linealmente independientes. A $T > 0$ la igualdad se
rompe y el objeto correcto es una **métrica de bisimulación** (Ferns, Panangaden y Precup, 2004): la distancia entre la conducta blanda y su sombra dura, como función de $T$. Es la versión cuantitativa de la bisimulación probabilística de Larsen y Skou (1991). Las Proposiciones 16–18
(Apéndice L) la acotan, en un paso por $2V_{\max}(m-1)e^{-g/T}$, y también en trayectorias de
tablero acotado, con un umbral $T^\star$ por debajo del cual el redondeo la colapsa a $0$. En el campo medio determinista, con una codificación continua con radio común, la distancia queda bajo $2m\sum_i\vert V_i\vert e^{-1/(2T)}$ en todo paso también en tablero no acotado, a toda $T$ chica (Apéndice G.11). Bajo la lectura de muestreo, el tablero no acotado queda abierto (Apéndice N).

Persona y tablero pueden portar reglas distintas —una atención cada uno—; el autómata clásico de
regla única es el caso en que coinciden.

> **Corolario (cambio de la conducta en el rincón determinista $T\to0$).** En el límite de
> temperatura cero de la Proposición 1, los pesos colapsan a una selección dura,
> $w_i\to\mathbb 1[i=i^\star]$ con $i^\star=\arg\max_i\langle N,C_i\rangle$ único, y la conducta
> se vuelve una **virtud única**, $b=V_{i^\star}$. La conducta $b=S/Z$ deja de ser una media
> ponderada y pasa a ocupar un **vértice** del repertorio de virtudes; su cambio en el
> tiempo es un **paseo discreto**: mientras el estado $p$ permanece en una celda
> poliédrica del espacio de estados, $i^\star$ no cambia y $b$ es constante; al cruzar
> una de las fronteras lineales $\langle W_qp,C_i-C_j\rangle=0$ (lineal en $p$, porque
> $\alpha_i-\alpha_j$ lo es), el ganador conmuta y $b$ **salta** de $V_{i^\star}$ a
> $V_{j^\star}$, con magnitud de salto $\|V_{j^\star}-V_{i^\star}\|$: la métrica
> $c(a,b)=\|V_a-V_b\|$ de la red de virtudes (Apéndices C y H.8), que es el costo de sustitución de
> la distancia de edición ponderada por *embedding* $\phi=W_v$ (Apéndice H.6). En este régimen la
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
varios peldaños abajo.

> **Nota (la escalera y el *harness*).** Si $C$ es lo que el *harness* pone delante del modelo
> (§2.1), extender el contexto o las herramientas es una acción sobre $C$, y subir un peldaño es un
> salto de clase computacional entera (autómata finito → Turing-completo, Hecho 1), que un modelo
> de lenguaje grande (LLM) con *harness* creciente atraviesa. No es una instancia de
> $\mathcal{L}=1-\gamma$: la escalera no define una curva de reacción $u(v)$.

<!-- id: 23ca5e33-9ad7-4f87-bccd-3429537c1d69 -->
### F.3 Las clases de Wolfram: alineación heurística

A los patrones del Juego de la Vida (Gardner, 1970) que nombra §2.3 se suma uno: un cañón de *gliders* posterga $\langle/s\rangle$ indefinidamente, y crece su **soporte**, no su magnitud. No es inestabilidad dinámica.

Wolfram (1984, 2002) clasificó el comportamiento asintótico de los autómatas en cuatro clases,
que **se alinean** con los destinos del Apéndice E (Figura 2). Clase 1 → vacío; Clase 2 → atractor-fijo o ciclo; Clase 3 → caos-acotado; Clase 4 → complejidad-marginal. La alineación
es heurística, no una equivalencia, y tres precisiones la acotan. Primera: el objeto del
régimen es $\Lambda$, no el radio espectral (el autómata es no lineal; Apéndice B), y la Clase 3
es caos **acotado**, nunca escape (bloque A, Apéndice E.3). Segunda: ningún umbral fija la Clase 4 —ni $|\lambda|=1$, que
en un autómata no aditivo no tiene referente (Apéndice B), ni $\Lambda\approx0$, que también lo
cumple un modo periódico neutro como el *blinker*, de Clase 2—.
Tercera: la asociación Clase 4 ↔ borde del caos ↔ computación es la conjetura de Langton
(1990), puesta en cuestión por Mitchell, Hraber y Crutchfield (1993). Al evolucionar autómatas para computar, las reglas capaces no se concentraron en el valor crítico predicho. La
universalidad de la regla 110 (Hecho 2) es un hecho computacional independiente de
cualquier medida de marginalidad dinámica. El debate sigue abierto: Teuscher (2022)
documenta problemas de reproducibilidad en los estudios fundacionales. Zhang et al.
(2024/2025), al entrenar LLMs sobre reglas de complejidad variable, encuentran un óptimo de
complejidad intermedia que correlaciona con capacidad de razonamiento. Es evidencia débil a favor de Clase 4 ↔ cómputo.

![**Figura 2. Los cuatro regímenes de Wolfram.** Diagramas espacio-tiempo de cuatro autómatas celulares elementales evolucionados desde la **misma** condición inicial aleatoria (el tiempo baja; celda viva = tinta). Ordenados por clase de Wolfram: orden (Clases 1–2), el **borde** (Clase 4, regla 110) y caos acotado (Clase 3, regla 30). La literatura de clasificación alinea esas clases con el signo del exponente de Lyapunov máximo $\Lambda$ ($\le0$, $\approx0$, $>0$). Esa alineación es heurística (≈, Apéndice F.3) y **no** se mide en esta figura. Para la regla 30 en particular, $\Lambda>0$ es medición de la literatura, no prueba (Apéndice E.3, nota F1). Las reglas mismas son exactas y deterministas: es una simulación, no un esquema. Protocolo reproducible (script en Material suplementario): semilla 7, ancho $121$, $90$ pasos, frontera periódica, misma condición inicial para las cuatro reglas. Los $90$ pasos muestran el transitorio de un tablero finito; la clase se refiere al tablero infinito.](../artifacts/fig2_ca_regimes.png){width=100%}

<!-- id: 3627369e-ebb1-4a9f-aae7-4f51e084ed03 -->
### F.4 Existencia de regla no es alcanzabilidad

Para cualquier conjunto finito de pares (condición → virtud deseada) existe una regla que
los ajusta: la interpolación de Lagrange da un polinomio por los puntos (forma baricéntrica
estable: Berrut y Trefethen, 2004). Toda tabla de regla booleana es un polinomio sobre
$\mathrm{GF}(2)$ (su forma normal algebraica). Las lineales de tres celdas son las sumas módulo 2 de un subconjunto de
las tres: 0, 60, 90, 102, 150, 170, 204 y 240; con sus complementos son 16, las afines, y son las
que cubre la Proposición 21(ii): en salida $\pm1$, un único carácter con signo. Pero infinitas reglas pasan por la misma muestra finita y divergen fuera de
ella: es la subdeterminación de Kripke (1982). Y ajustar la muestra es estrictamente más
débil que alcanzar un estado-meta **como atractor** y retenerlo: esa alcanzabilidad es una afirmación aparte, y queda abierta (Apéndice N, ítem 3).

<!-- id: 3659414d-94da-4acd-8573-96c8662c0b18 -->
### F.5 Irreducibilidad: cuatro anclas distintas

Wolfram llama irreducibilidad computacional al hecho de que, para saber qué hará un
sistema así, no hay atajo: hay que correrlo. Es un límite sobre sistemas **decidibles**: simular sí termina y sí responde, sólo que ningún método lo adelanta. Los Hechos 3–4
prueban algo **más fuerte**, la **indecidibilidad**: ningún algoritmo decide, ni corriendo.
Comparten con la irreducibilidad la moraleja, sin atajo desde afuera del cómputo, no el teorema:

> **Hecho 3 (Turing, 1936).** El problema de la parada es indecidible.

> **Hecho 4 (Culik y Yu, 1988).** La pertenencia de un autómata a las clases de comportamiento
> de Wolfram es indecidible.

El eslogan exacto es **«predecir exige correr»**, nunca «verificar exige correr»: verificar un
resultado dado puede ser mucho más barato que recomputarlo. Son **cuatro límites distintos** a lo
que se sabe sin intervenir, emparentados con la medición por perturbación (§3.2) por la moraleja y
no por el remedio. Los tres primeros son cada vez más duros:

- **Identificabilidad** (Observación 2, Proposición 2): a esfuerzo constante no se lee la
  pendiente; se remedia variando $v$.
- **Falta de atajo** (la irreducibilidad de Wolfram, un principio y no un teorema): dentro de lo
  decidible, se remedia simulando, nunca calculando de antemano.
- **Indecidibilidad** (Hechos 3–4): no hay remedio general, ni perturbando ni simulando
  indefinidamente.
- **Ningún test certifica** (Wolfram, 2026, *Towards a Theory of Bugs*): por la irreducibilidad, un
  programa puede coincidir con su especificación en toda entrada probada y fallar en una posterior.
  Es la falta de atajo leída sobre programas, como ninguna medición a esfuerzo constante certifica
  $\gamma<1$ ni ninguna corrida finita certifica la clase de Wolfram de un autómata (Hecho 4).

La afirmación central del trabajo, que la libertad se mide y no se siente, recibe aquí su respaldo
y su límite: sentir no alcanza nunca, medir exige intervenir, y en el caso universal ni intervenir
alcanza. La misma afirmación, un piso más arriba en el juego de reglas, es el Apéndice K.11.

<!-- id: 46027b36-5c2d-4296-a9e7-24d62fa085bc -->
### F.6 El puente, verificado: una instancia numérica completa

Esta subsección verifica numéricamente las cotas de las Proposiciones 16–17 sobre las reglas
110 y 30 y el Juego de la Vida; todo número es regenerable (Material suplementario). Por qué
ciertas reglas nunca fallan el redondeo, para ningún $T>0$, lo explica la Proposición 21
(Apéndice L).

Las claves de esta subsección —para un vecindario de $n$ bits— son los vértices del cubo
$\{-1,+1\}^n$ normalizado. No son ortonormales, así que el resultado aplicable es la
Proposición 16 (autodominancia de Gram), no la construcción one-hot de la Proposición 1. Dos claves cuyas palabras de $n$ bits difieren en $k$
posiciones tienen $\langle C_i,C_j\rangle=(n-2k)/n$. El máximo sobre $j\neq i$ ocurre en $k=1$ (el vecino de Hamming más cercano). Por vértice-transitividad del cubo, esto es uniforme sobre las $2^n$ claves, dando la brecha de autodominancia de Gram de la
Proposición 16 en forma cerrada:
$$g(n) = 1 - \frac{n-2}{n} = \frac{2}{n}\qquad\text{(exacto, uniforme, todo }n\text{)}.$$
El caso elemental 1D de F.1–F.3 es $n=3$ ($g=2/3$). El vecindario de Moore del Juego de la
Vida (una celda más sus 8 vecinas) es $n=9$ ($g=2/9$). Ambos verificados por cómputo
directo, no sólo por la fórmula.

Con $V_{\max}=1$, $\delta_{\mathsf A}=2$ (alfabeto $\{-1,+1\}$), la Proposición 16(iii) da
$T^\star=g/\ln(4(m-1)/\delta_{\mathsf A})$: $T^\star\approx0.2526$ para el caso elemental
($m=8$), $T^\star\approx0.0321$ para el Juego de la Vida ($m=512$). Barrido completo, sin muestreo, de los **8** vecindarios del caso elemental (Reglas 110 y 30), en una grilla de temperaturas, y de los **512** del Juego de la Vida en el borde $T=T^\star$. La cota de la Proposición 16(ii) se sostiene en el
100% de los casos. El redondeo recupera $F_{CA}$ exactamente en cada vecindario. En la Vida lo
hace en el borde mismo, donde la garantía estricta de la Proposición 16(iii) ya no aplica; en las
reglas elementales, en cada temperatura de la grilla por debajo de $T^\star$. El margen de conservadurismo de $T^\star$ —la temperatura real a la que
el redondeo empieza a fallar, contra la garantizada— es $3{,}34\times$ para el Juego de la
Vida (regenerable, Material suplementario).

**Sobre esta familia, la capa de atención *es* una capa tanh.** Con $C_j=s(j)/\sqrt n$,
$s(j)\in\{-1,+1\}^n$, y consulta $N$ **cualquiera** —no sólo un vértice—, los pesos
*softmax* **factorizan** por coordenada:
$$w(N)=\prod_{l=1}^{n}P(s_l=\pm1),\qquad \mathbb E[s_l]=\tanh\!\Big(\frac{N_l}{T\sqrt n}\Big),$$
es decir que bajo $w$ las $n$ coordenadas del vecindario son **independientes**. De ahí
$\mathbb E_w[C]=\tanh(N/(T\sqrt n))/\sqrt n$, la covarianza
$\mathrm{Cov}_w(C,C)=\mathrm{diag}\big((1-\tanh^2(N_l/(T\sqrt n)))/n\big)$ es **diagonal**,
y para transporte **lineal** $V=MC$ la conducta queda en forma cerrada,
$$b(N)=\frac{1}{\sqrt n}\,M\,\tanh\!\Big(\frac{N}{T\sqrt n}\Big).$$

Tres hechos que parecían sueltos se siguen de ahí. **Primera**: la factorización por coordenada del núcleo de ruido que la
Proposición 21(i) usa **es** esta independencia, leída en la base de Fourier-Walsh.
**Segunda**: los vértices son especiales porque ahí todos los $|N_l|$ coinciden, de modo
que la diagonal de la covarianza se vuelve **escalar**. Fuera de los vértices sigue siendo diagonal, pero ya no escalar, y las equivalencias limpias que eso permite dejan de valer.
**Tercera**: con $M$ **diagonal** y $W_q=I$ el sistema se **desacopla**, porque $b_l$ depende sólo de $p_l$. La capa rápida son entonces $n$ copias independientes del sistema $R=2$ de la Observación 7, a temperatura $T\sqrt n$ y con virtudes $\pm M_{ll}/\sqrt n$. Su forma cerrada $b(p)=\tfrac{V_++V_-}{2}+\tfrac{V_+-V_-}{2}\tanh(p/T)$ es, en su parte centrada
($V_++V_-=0$, que es lo que el transporte lineal $V_\pm=\pm M$ impone), el caso $n=1$ de la de
arriba. Es la misma fórmula a $R=2^n$.

*(Alcance: transporte **lineal** —uno no lineal no tiene por qué dar una suma de
$\tanh$—; para $V$ arbitraria sin atadura a $C$ el enunciado aplicable es la Observación
16. Mecanizado para todo $n$ y toda consulta real (`eur_fwE`, fila de la Observación 16 en Apéndice O). **No** se afirma acá
lo que ese desacoplamiento sugiere sobre heredar la inestabilidad de la Observación 7 al
caso diagonal: eso está argumentado y comprobado numéricamente sobre el Jacobiano, no
demostrado.)*

#### F.6.1 LifeGPT: la medición, y por qué una cabeza no alcanza

**Censo.** En LifeGPT (Berkovich y Buehler, 2025) la atención no es la construcción de la Proposición 1 (una cabeza, claves de configuración) sino recolecciones casi duras. Veinte lecturas de recolección —17 cabezas distintas de sus 96, tres de ellas con dos desplazamientos cada una— ponen más de $0.4$ de su masa en un único desplazamiento de entrada: diecinueve caen en los nueve del vecindario de Moore, que quedan todos cubiertos, y la mejor de cada celda pone entre $0.66$ y $0.99$ de su masa en una sola posición. La restante cae en $(2,-1)$, fuera del vecindario, y anularla no cuesta nada (exactitud $1.00$). Las del lado de la salida que ponen más de $0.75$ en una posición pesan igual un vecino vivo que uno muerto: leen posición, no estado. Los desplazamientos causalmente pasados se recogen del lado del *prompt* y los futuros del lado de la salida. La regla totalística vive en los MLP, repartida y redundante:

| Ablación | Exactitud | Nota |
|---|---|---|
| 17 cabezas específicas (las de recolección) | $0.54$ | |
| 17 cabezas al azar | $0.92$–$0.99$ | tres sorteos ($0.99$, $0.92$, $0.99$): media $0.97$, desviación estándar $0.04$ |
| 12 MLP | $0.68$ | |
| Peor MLP solo | $0.98$ | ningún MLP solo es necesario |

<!-- id: 55de28b0-1eae-40b7-b69a-e5fb6d4885cf -->
> **Observación 20 (margen de una cabeza de recolección).** Sea una cabeza de atención cuya clave
> objetivo $i^\star$ supera por al menos $\Delta>0$ el logit de cada una de sus $m$ rivales. Para toda
> temperatura $T>0$, el peso de la clave objetivo cumple
> $$w_{i^\star}\;\ge\;\frac{1}{1+m\,e^{-\Delta/T}},$$
> y ese peso no aumenta con $T$: enfriar nunca empeora la recolección. En particular,
> $w_{i^\star}\ge\tfrac12$ —la clave objetivo pesa al menos tanto como todas sus rivales juntas— si
> $T\ln m\le\Delta$. Es una condición **suficiente**: $\Delta/\ln m$ es una cota inferior de la
> temperatura de fusión, no la temperatura medida.

**Temperatura.** Temperaturas de fusión por cabeza de recolección (celdas interiores), medidas como el cruce $w_{i^\star}=\tfrac12$ —el peso en la celda objetivo $i^\star$— por bisección sobre la fila completa de puntajes: la mediana por cabeza va de $1.25$ a $2.3$. La garantía es la de la Observación 20, una condición suficiente. Calculada celda por celda con su propia brecha y su número de rivales, más de mil, la temperatura que garantiza $w_{i^\star}\ge\tfrac12$ tiene mediana por cabeza entre $0.24$ y $0.88$. En ninguna celda supera el cruce medido: da una región segura y no ubica el borde. La caída de la exactitud, entre $T=1.25$ y $T=2$, cae dentro de la ventana medida:

| $T$ | Exactitud | Régimen |
|---|---|---|
| $\le1.25$ | $\ge0.998$ | enfriar no daña |
| $1.5$ | $0.94$ | empieza la caída (medido $0.9362$) |
| $2.0$ | $0.73$ | |
| $\ge3$ | meseta $0.65$–$0.67$ | calentar destruye |

96 cabezas, $m$ rivales por cabeza, $\Delta$ brecha de logits; la temperatura de fusión se mide por cabeza, no global. Protocolo: pesos públicos de Berkovich y Buehler (2025) —un solo checkpoint por régimen, sin semillas de entrenamiento propias—, tres grillas de prueba, tres sorteos en la ablación al azar; scripts y artefactos en Material suplementario (ver Apéndice O, Proposición 1).

**Imposibilidad: por qué la regla no puede vivir en una cabeza.** Hay tres obstrucciones a que una cabeza realice la regla. La primera alcanza sola en la primera capa. Las otras dos cubren una cabeza ciega al contenido y una que lee sólo el estado de cada vecina. Una cabeza con claves de posición y estado a la vez, en una capa posterior, queda fuera de las tres. *(i)* La Proposición 1 pone la configuración del vecindario en la
**consulta**, a través del codificador $\mathrm{enc}$. Un *decoder* no tiene ese codificador: en su primera capa la consulta de una celda conoce sólo su propio estado y su posición. Por eso la configuración debe **ensamblarse** antes de poder consultarse. *(ii)* Una recolección ciega al contenido es **afín** en los estados que recoge. Es lo que hacen las recolecciones casi duras del censo: pesan igual un vecino vivo que uno muerto. La regla del Juego de la Vida, en cambio, no es afín en el conteo: una celda muerta con $2,3,4$ vecinos vivos da $0,1,0$. La no linealidad tiene
que venir después, y por eso viene en los MLP. *(iii)* Una cabeza que **sí** leyera el
estado de los vecinos tampoco alcanzaría: con claves y valores por estado computa una
función de Möbius del conteo, que es **monótona**, y $0,1,0$ no lo es (mecanizado, Apéndice O).
Las tres juntas dicen que ninguna cabeza de esas formas realiza la Proposición 1, aun entrenada
hasta el óptimo. Lo que mide el censo de cabezas es la factorización que esas formas imponen, no
un entrenamiento incompleto.

<!-- id: a973dbaf-86bd-4058-b2db-90e592bcef66 -->
## Apéndice G. Demostraciones (§2–§4)

Aquí se prueban los resultados de §2–§4 que no se prueban en su lugar: las Observaciones 1, 2 y
25, las Proposiciones 1–4 y el Corolario 1. También las Observaciones 3–5, el Lema 1 y el paso de
realizabilidad de la Observación 10. Las Observaciones 21–24 y 26 se verifican sólo mecánicamente
(Apéndice O). Los Apéndices L y M llevan sus pruebas consigo.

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

*Formalización.* Para cualquier $\gamma_0 \in \mathbb{R}$, la curva
$\tilde u(v) := u(v_0) + \gamma_0\,(v - v_0)$ es $C^1$, produce la misma observación en $v_0$ y
tiene $\tilde u'(v_0) = \gamma_0$. $\square$

<!-- id: a9e43780-a0d9-499f-a07b-d76e590d9688 -->
### G.5 Proposición 2 (el test de dos niveles)

*Demostración.* $\mathbb{E}[\Delta\dot s] = [u(v_2)-v_2] - [u(v_1)-v_1] = \Delta u - \Delta v$, de modo que $\mathbb{E}[\hat\gamma] = 1 + \Delta u/\Delta v - 1 = \Delta u/\Delta v$. Por el teorema del valor medio, ese cociente es $\gamma(\xi)$ con
$\xi \in (v_1, v_2)$. Si $|u''|\le M$, el valor medio aplicado a $\gamma=u'$ da
$|\gamma(\xi)-\gamma(v_1)|\le M(\xi-v_1)\le M\Delta v$; si $\gamma$ es constante en el tramo,
$\gamma(\xi)=\gamma(v_1)$. $\blacksquare$

<!-- id: 8497154d-6799-4f9f-ac5d-7dcbdf1611e8 -->
### G.6 Proposición 3 (caso lineal bilateral, pendientes reales)

*Demostración.* (i) $\det(M - \lambda I) = \lambda^2 - ac$. (ii) Con $x_t = (v_t, u_t)$ y
$k = (v_0, u_0)$, el sistema es $x_{t+1} = M x_t + k$. Si $1 \notin \operatorname{spec}(M)$
—es decir, $ac \neq 1$— existe el único punto fijo $x^* = (I - M)^{-1}k$, y la
desviación $\delta_t := x_t - x^*$ satisface $\delta_{t+1} = M\,\delta_t$. Como
$M^2 = ac\,I$, se tiene $\delta_{2m} = (ac)^m\,\delta_0$ y
$\delta_{2m+1} = (ac)^m\,M\,\delta_0$, de donde $\|\delta_t\| \to 0 \iff |ac| < 1$,
$\|\delta_t\| \to \infty$ para $\delta_0 \neq 0 \iff |ac| > 1$, y $\|\delta_t\|$ queda
acotada y sin decaer si $|ac| = 1$. Con $ac = -1$, $M^4 = I$. En $ac = 1$, $1 \in \operatorname{spec}(M)$ con multiplicidad $1$ (el otro autovalor es $-1 \neq 1$), luego
$\operatorname{rango}(I-M) = 1$: si $k \notin \operatorname{im}(I-M)$, $x = Mx+k$ no tiene solución. Si $k \in \operatorname{im}(I-M)$, el conjunto de soluciones es la recta
afín $x_0 + \ker(I-M)$ para cualquier solución particular $x_0$. En ningún caso es un punto aislado. (iii) Componiendo,
$v_{t+2} = ac\,v_t + (a\,u_0 + v_0)$. (iv) $\gamma=c$ por definición de la curva de reacción
(Definición 3): $u_{t+1}=c\,v_t+u_0$ es la respuesta del entorno al esfuerzo propio, cualquiera sea $a$.
Con $a=1$, $\lambda^2=ac=\gamma$ y $|\lambda_\pm|=\sqrt{|\gamma|}$. $\blacksquare$

<!-- id: bb159617-3fd8-40cb-a3ca-31d5d4b05076 -->
### G.7 Observación 5 ($W_v$ no aprende de $\mathcal{F}$)

*Verificación.* $Z_X = \sum_j \exp(\alpha_j^X/T)$ no contiene $W_v^X$ ($W_v^X$ entra sólo en las virtudes $V_i=W_v^Xe_i$, es decir en el numerador $S$ de la conducta, y no en las valencias de las que se arma $Z_X$). Como $\mathcal F_X=-\ln Z_X$, su derivada parcial en $W_v^X$, con el estado congelado como la toma el gradiente miope (Apéndice K.4), es idénticamente cero. Con *weight decay* $\mu$ el flujo de $W_v^X$ queda $\dot W_v^X=-\mu W_v^X$, que la lleva a cero. $\blacksquare$

<!-- id: 0ab8772e-853e-4e99-8158-815bd6fe56e2 -->
### G.8 Corolario 1 (el eje $\gamma$, con signo)

*Demostración.* Casos de la Proposición 3 con $a=1$. $\blacksquare$

*Concavidad de la frontera (Apéndice N, ítem 10).* Con $a=1$, $|\lambda|=\sqrt{|\gamma|}$;
escribiendo $L:=1-\gamma$ (libertad-de-meta) para $\gamma\in[0,1)$, la curva
$|\lambda|(L)=\sqrt{1-L}$ tiene $d^2|\lambda|/dL^2=-\tfrac14(1-L)^{-3/2}<0$ en todo
$(0,1)$: estrictamente cóncava, no lineal. El margen de continuación $1-|\lambda|$ de la
lectura con términos independientes es, por lo tanto, convexo y creciente en $L$. $\blacksquare$

<!-- id: cf01681e-1711-4bf0-af3a-76a2dfa4dae1 -->
### G.9 Proposición 4 (continuación, nivel lineal)

*Demostración.* $\delta_t = (D_xF)^t \delta_0$. Por la triangulación de Schur hay una $P$
unitaria con $U=P\,D_xF\,P^{-1}$ triangular superior, cuya diagonal son los autovalores. Con
$D_\varepsilon=\mathrm{diag}(\varepsilon^{-i})$, $B=D_\varepsilon UD_\varepsilon^{-1}$ tiene la misma
diagonal y sus entradas de fuera de ella multiplicadas por $\varepsilon^{j-i}\le\varepsilon$
($j>i$, $0<\varepsilon\le1$). Por eso cada fila de $B$ suma en módulo a lo sumo $|U_{ii}|+\varepsilon\tau$,
con $\tau$ la suma de los módulos de $U$. En la norma de máxima suma por filas esa cota se multiplica
en las potencias de $B$, y $(D_xF)^t=P^{-1}D_\varepsilon^{-1}B^tD_\varepsilon P$ la devuelve a $D_xF$ por
una constante. Si $\rho(D_xF)<1$, sea $\nu:=1-\rho(D_xF)>0$, de modo que $|U_{ii}|\le1-\nu$ para
todo $i$; con $\varepsilon\tau\le\nu/2$ queda $\|\delta_t\|\le K(1-\nu/2)^t\|\delta_0\|$:
esto da (i). Para (ii), sea $\lambda$ un autovalor con $|\lambda|>1$ y $z=u+\mathrm i\,w$ un
autovector, con $u,w$ reales. De $(D_xF)^tz=\lambda^tz$, $(D_xF)^tu$ es
$|\lambda|^t(\cos\vartheta_t\,u-\sin\vartheta_t\,w)$. Si la matriz de Gram de $(u,w)$ es
definida, su menor autovalor —al menos $\det/\mathrm{tr}$— acota por abajo esa combinación, y
$\|(D_xF)^tu\|^2\ge(\det/\mathrm{tr})\,|\lambda|^{2t}$. Si es singular, $\lambda$ es real y $u$ o
$w$ es un autovector real. Con $\delta_0$ ese vector real, $\|\delta_t\|\ge c\,|\lambda|^t$ con
$c>0$. (iii): las perturbaciones de órbita acotada son cerradas por suma y por escalar, así que
forman un subespacio, y por (ii) es **propio** cuando $\rho(D_xF)>1$. Fuera de él, que es un conjunto de medida nula, la perturbación no queda acotada. Con $\rho(D_xF)\le1$ la misma norma con
$\varepsilon=1/((\tau+1)(t+1))$ da filas de suma $\le1+1/(t+1)$ y, como $(1+1/(t+1))^t\le e$, $\|\delta_t\|\le
K(t+2)^n\|\delta_0\|$ en dimensión $n$: crecimiento a lo sumo polinómico, cuyo grado exacto
fijan los bloques de Jordan de módulo $1$. En el caso escalar $D_xF=\lambda I$ todo autovalor es
$\lambda$ y $\rho(D_xF)=|\lambda|$. $\blacksquare$

<!-- id: d5e61459-4793-44e5-8463-80082d958abb -->
### G.10 Lema 1 (finito implica eventualmente periódico)

*Demostración.* Una órbita en un conjunto finito repite algún estado (casillero); por
determinismo, desde la primera repetición la órbita es periódica. $\blacksquare$

<!-- id: fc06f734-9c52-401d-8fb8-a8f5a9cb6b85 -->
### G.11 Proposición 1 (el autómata clásico es atención a temperatura cero)

*Demostración.* Con claves ortonormales, $\alpha_{i^\star} = 1$ y $\alpha_i = 0$ para
$i \neq i^\star$: la brecha entre el máximo y el resto es 1, sin empates. Cuando
$T \to 0^+$, $\operatorname{softmax}(\alpha/T)$ converge al vector one-hot del
$\arg\max$, de modo que $b(T) \to V_{i^\star} = \varphi(\text{vecindario})$. Aplicado
celda a celda, el diagrama conmuta. La convergencia es uniforme en configuraciones y celdas,
porque los vecindarios son $m$: $|b(T)-V_{i^\star}|\le2V_{\max}(m-1)e^{-1/T}$ en toda celda
(Proposición 16(ii) con $g=1$).

Iterar $G_{att}(T)$ pide leer tableros reales, porque un paso blando sale del alfabeto. Sea la
extensión de la codificación continua, con radio común, en los tableros del alfabeto, y sea $r_{\mathrm{enc}}$ el
radio que deja cada consulta a menos de $1/4$ del código one-hot. Un tablero a menos de $r_{\mathrm{enc}}$ del duro
relee entonces con brecha $1/2$, y el paso cae a $2m\sum_i\vert V_i\vert\,e^{-1/(2T)}$ del sucesor duro.
Cuando esa cota es menor que $r_{\mathrm{enc}}$, lo que pasa a toda $T$ chica, el tablero siguiente vuelve a estar a
menos de $r_{\mathrm{enc}}$: el error no se acumula, y las trayectorias convergen uniformemente en el número de
pasos. Sin esa continuidad pueden no converger: con una extensión discontinua y la regla identidad, la
trayectoria blanda queda bajo $1/2$ al segundo paso, a toda $T>0$, mientras la dura vale $1$. A $T>0$ fijo, la distancia entre las trayectorias de tablero acotado la acotan las Proposiciones 17 y 18
(Apéndice L.3). Y no hay igualdad a $T_0>0$ fijo: con claves *one-hot*,
$b(T_0)=w_{i^\star}V_{i^\star}+(1-w_{i^\star})\bar V_{-i^\star}$, con $\bar V_{-i^\star}$ el promedio de las
otras virtudes y $w_{i^\star}<1$. Igualar $V_{i^\star}$ en todo vecindario obliga a
$V_i=\tfrac1m\sum_jV_j$ para todo $i$: la regla constante. $\blacksquare$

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

**(3) Los rango 1 abarcan $\mathrm{Sym}(d)$.** Con $\{\varepsilon_k\}_{k=1}^d$ la base canónica,
$E_{kk}=\varepsilon_k\varepsilon_k^{\top}$ ya es de rango 1, y por polarización
$$E_{kl}+E_{lk}=(\varepsilon_k+\varepsilon_l)(\varepsilon_k+\varepsilon_l)^{\top}-\varepsilon_k\varepsilon_k^{\top}-\varepsilon_l\varepsilon_l^{\top}.$$
Estas $d(d+1)/2$ matrices son una base de $\mathrm{Sym}(d)$, y todas están en el generado
de $\{vv^{\top}\}$. Como el generado admite coeficientes de cualquier signo, la restricción
$c>0$ de (2) no cuesta nada. Por lo tanto $\operatorname{span}\mathcal{C}=\mathrm{Sym}(d)$.
$\blacksquare$

**Por qué basta.** La condición de la Observación 10 es que
$W_{cv}\,\Sigma\,W_q$ sea simétrica para toda covarianza realizable $\Sigma$. Esa condición es
**lineal y homogénea** en $\Sigma$, de modo que vale sobre un conjunto si y sólo si vale sobre su generado. Es homogénea en particular bajo el factor positivo $w_1w_2$, que por
lo tanto se divide sin costo. Por la afirmación de arriba, exigirla sobre las covarianzas
realizables es exactamente exigirla sobre $\mathrm{Sym}(d)$ entero, que es la hipótesis
desde la cual el álgebra concluye $W_{cv}=cW_q^{\top}$ con $c$ único.

*(Verificación mecánica: Apéndice O. Los pesos se derivan de la exponencial con $T>0$, y las
regiones se exhiben desde una inversa a derecha de $W_k$: el enunciado cuantifica sobre regiones,
no sobre condiciones.)*

<!-- id: 26defa72-320d-429d-9e5c-7c60cd8ef44b -->
### G.13 Observación 25 (el paso ata las dos libertades)

*Demostración.* **La cota.** Con $G(x_1)=0$ y $G(x_2)=f$, la monotonía y Cauchy–Schwarz dan
$m_G\lVert x_1-x_2\rVert^2\le\langle -f,x_1-x_2\rangle\le\lVert f\rVert\,\lVert x_1-x_2\rVert$. Dividiendo,
$m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$.

**El corchete.** Linealizado en el punto fijo, el empujón $f$ mueve el equilibrio en $DG^{-1}f$, así
que $\gamma_{\max}=1/\sigma_{\min}(DG)$. Como $A_G$ es antisimétrica, $\langle x,A_Gx\rangle=0$ para todo
$x$. En el modo lento, $\langle S_Gw,A_Gw\rangle=m_G\langle w,A_Gw\rangle=0$, y por Pitágoras
$\lVert DG\,w\rVert^2=m_G^2\lVert w\rVert^2+\lVert A_Gw\rVert^2$. Por eso
$\sigma_{\min}\le\lVert DG\,w\rVert/\lVert w\rVert=m_G\sqrt{1+r_G^2}$. Del otro lado,
$\langle DG\,x,x\rangle=\langle S_Gx,x\rangle\ge m_G\lVert x\rVert^2$, y Cauchy–Schwarz da
$\lVert DG\,x\rVert\ge m_G\lVert x\rVert$, o sea $\sigma_{\min}\ge m_G$. Juntas dan
$1/\sqrt{1+r_G^2}\le\gamma_{\max}m_G\le1$.

**Cuándo se alcanza.** Si $A_Gw=0$, $r_G=0$ y el corchete se cierra en $1$. Recíprocamente, si
$\sigma_{\min}=m_G$, un $x\ne0$ que la alcanza cumple
$m_G\lVert x\rVert^2\le\langle S_Gx,x\rangle=\langle DG\,x,x\rangle\le\lVert DG\,x\rVert\,\lVert x\rVert=m_G\lVert x\rVert^2$.
Las dos igualdades dicen que $x$ es un modo lento y que $DG\,x=m_Gx$, luego $A_Gx=DG\,x-S_Gx=0$.

**El lazo de un paso.** En un modo lento,
$\langle w,(I-\eta DG)w\rangle=\lVert w\rVert^2-\eta\langle w,S_Gw\rangle-\eta\langle w,A_Gw\rangle=(1-\eta m_G)\lVert w\rVert^2$.
Por Cauchy–Schwarz y la contracción, ese producto es a lo sumo
$\lVert(I-\eta DG)w\rVert\,\lVert w\rVert\le c\lVert w\rVert^2$. Luego $c\ge1-\eta m_G$ para todo $\eta\ge0$,
sin condición sobre el paso. Con la cota, $\gamma_{\max}(1-c)\le(1/m_G)\,\eta m_G=\eta$; si $c>1$, el
producto es negativo.

**El lazo asintótico.** Si $A_Gw=0$, $(I-\eta DG)w=(1-\eta m_G)w$: $w$ es autovector del paso. Así el
radio espectral del paso cumple $|\lambda|\ge|1-\eta m_G|$, y también toda tasa que acote sus órbitas,
$\lVert x_k\rVert\le K|\lambda|^k\lVert x_0\rVert$, porque la órbita de $w$ es $(1-\eta m_G)^kw$. Con la
cota, $\gamma_{\max}(1-|\lambda|)\le\eta$ cuando $A_Gw=0$, en las dos lecturas.

**El contraejemplo.** Con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$, la parte simétrica tiene
autovalores $7/4$ y $1/4$: $m_G=1/4$, con modo lento $(1,-1)$, que la rotación mueve. El paso
$I-\eta DG$ es triangular con diagonal $1-\eta$, así que, con $0<\eta\le1$, todo autovalor tiene
módulo $1-\eta$. El empujón $f=(0,1)$, de norma $1$, mueve el equilibrio a $x=(-3/2,1)$, de norma
$\sqrt{13}/2$. Luego $\gamma_{\max}\ge\sqrt{13}/2$ y $\gamma_{\max}(1-|\lambda|)\ge\tfrac{\sqrt{13}}{2}\,\eta>\eta$.
El multiplicador del margen, $1-\eta/4$, no es autovalor del paso. $\blacksquare$
*(Verificación mecánica: Apéndice O.)*

<!-- id: 4081bada-1c7f-433a-96d6-92ef5b80745b -->
## Apéndice H. Puentes con la literatura externa (propuesta, no desarrollada)

Varios objetos de este trabajo tienen nombre propio en otras literaturas. La descomposición del
Jacobiano del juego es la de Balduzzi et al. (2018), y el juego lento tiene la forma de la ecuación
canónica de la dinámica adaptativa. Cada entrada dice la identificación, qué traería desarrollarla y qué falta para
ser resultado; los paralelismos de nombre sin argumento propio viven en §6.2.

<!-- id: 5c7455bb-d94e-4228-a756-ed2883b8b757 -->
**H.1 (`J=S_J+A` es la descomposición potencial/hamiltoniana de Balduzzi et al., 2018,
no un análogo).** La Proposición 7 descompone el Jacobiano del juego lento en parte
simétrica $S_J$ y antisimétrica $A$. Balduzzi et al. (2018) descomponen el campo de un
juego diferenciable en parte **potencial** (con función objetivo, converge por
*best-response*) y parte **hamiltoniana** (conservativa, cicla): término a término, es la
misma descomposición. Candidata, no establecida: su **Symplectic Gradient Adjustment** (**SGA: Ajuste de Gradiente Simpléctico**) estabilizaría el régimen rotacional que la Definición 9 (Reina Roja rotacional) diagnostica por el espectro, sin ofrecer remedio. Vale la salvedad de la Proposición 7(iii-bis): con $J=\begin{pmatrix}a&b\\c&d\end{pmatrix}$ a $m=2$, la partición $S_J+A$ sobre la que SGA opera depende de las unidades, y con $bc>0$ un cambio de unidades le quita el objeto sobre el que actúa. La rotación es irremovible, y la conexión con SGA robusta, cuando $bc<0$, o cuando $bc=0$ con $b\ne c$. El estabilizador **consensus optimization**
(Mescheder, Nowozin y Geiger, 2017) es, algebraicamente, agregar una parte simétrica
$S_J\succ0$, la misma cura que la Proposición 12 describe. En el caso lineal-cuadrático **sí mueve el umbral**. En el filo exacto de la Proposición 9 ($\mathrm{tr}\,S_J=0$,
$\det J=2/\Delta_{\text{fast}}>0$ por 9(ii)), *consensus optimization* añade a $J$ el término $\varepsilon J^{\top}J$, el gradiente de $\tfrac12\|\text{campo}\|^2$ en el punto fijo. Es simétrico, así que sólo modifica $S_J$ y deja $A$ (y $B_A$) intactos. Con $J$ invertible
en el filo, $J^{\top}J\succ0$, luego $\mathrm{tr}\,S_J'=\varepsilon\|J\|_F^2>0$ para todo
$\varepsilon>0$, y $\det S_J'+\|B_A\|^2$ —continuo en $\varepsilon$, ya positivo en $\varepsilon=0$—
sigue positivo para $\varepsilon$ suficientemente chico. Por la Proposición 12, ambas
condiciones de estabilidad se cumplen y la órbita cerrada pasa a espiral convergente.
**SGA queda abierto**: inyecta un término construido desde $A$ mismo, que no se lee directamente de la Proposición 12 de la misma manera. La magnitud exacta de
$\varepsilon$ que hace falta en un GAN (**Generative Adversarial Network**: Red Generativa Adversarial) real sigue siendo una pregunta empírica.

<!-- id: ad489ea3-71c2-4f0d-b07e-8695f0cf3721 -->
**H.2 (El juego lento de reglas y la ecuación canónica de la dinámica adaptativa).** Sea la
reducción de Borkar $\dot\theta=-\bar g(\theta)$, con la capa rápida en equilibrio
$x^*(\theta)$ (Apéndice K.4). Tiene la forma de la ecuación canónica de la dinámica adaptativa
en biología matemática (Dieckmann y Law, 1996). Ésta es el gradiente de la aptitud de invasión,
$\partial_ys(y,x)\vert_{y=x}$, escalado por la tasa y la varianza de mutación, por $\tfrac12$ y por el tamaño de
población de equilibrio $\hat n(x)$. La identidad pide mostrar que
$-\bar g$ es ese gradiente para alguna $s$, y eso falta. No es sólo el eslogan de la Reina Roja (Van
Valen, 1973) ya citado, sino su maquinaria formal. Trae dos objetos que este paper no tiene. El primero es la distinción entre estabilidad de **convergencia** (¿el gradiente lleva a la
regla estacionaria?) y estabilidad **evolutiva** (¿es invadible por una regla vecina?): dos condiciones de Jacobiano distintas, más finas que el criterio único del Teorema 1
(Geritz, Kisdi, Meszéna y Metz, 1998). El segundo es el **branching evolutivo** (una regla que se
bifurca en dos reglas coexistentes), un destino cualitativo sin columna propia en la
clasificación del Apéndice E. Falta para ser resultado: definir la aptitud de invasión $s$ de una regla
mutante contra la residente y mostrar que $-\bar g$ es su gradiente. Falta también verificar si el juego lineal-cuadrático de la
Proposición 9 exhibe *branching* al variar $(\alpha_{\text{fast}},\beta_{\text{fast}})$ fuera del régimen ya resuelto.

<!-- id: f2bad8be-4f5b-443b-a837-eb18ee4eaebb -->
**H.3 (El origen de $A$ es el objeto que el *opponent shaping* manipula a propósito).**
La Proposición 11 prueba que toda la parte antisimétrica $A$ proviene de
$\partial_\theta x^*$, la sensibilidad del equilibrio rápido a la regla del otro jugador. Sin ella, $J$ es simétrico y no hay rotación. Ese mismo objeto es el que LOLA (Learning with Opponent-Learning Awareness; Foerster,
Chen, Al-Shedivat, Whiteson, Abbeel y Mordatch, 2018) y su versión con garantías de
convergencia SOS (Stable Opponent Shaping; Letcher, Foerster, Balduzzi, Rocktäschel y Whiteson, 2019) incluyen deliberadamente en el aprendizaje. Es una tercera cura candidata para la Reina Roja
rotacional, junto con H.1. La Proposición 10 (test de dos niveles que estima
$\partial_\theta x^*$ sondeando eje por eje) es, bajo esta lectura, un protocolo de
*opponent modeling* con un análisis de identificabilidad que esa literatura no formula
así. Falta para ser resultado: mostrar qué hace el término de LOLA con $A$ en el caso lineal-cuadrático.

<!-- id: 5069f2a1-2717-4aec-b204-c068d340f878 -->
**H.4 (El umbral de la Proposición 9 es Hamiltoniano; parentesco con Lotka–Volterra, y
una predicción de escala del Corolario 2).** En $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$: $\mathrm{spec}\,J=\{\pm i\sqrt{2/\Delta_{\text{fast}}}\}$, órbita cerrada exacta, período $2\pi\sqrt{\Delta_{\text{fast}}/2}$. Autovalores puramente
imaginarios más órbitas cerradas más un invariante conservado es, estructuralmente, un
sistema conservativo/Hamiltoniano —el mismo tipo que el sistema clásico de
Lotka–Volterra depredador-presa, cuyas órbitas cerradas neutras también son Hamiltonianas
y también frágiles ante cualquier término disipativo—. Esa fragilidad conocida predice
que el umbral $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ es estructuralmente inestable. Cualquier $\mathrm{tr}\,S_J\neq0$ lo vuelve espiral. El umbral es exactamente $\mathrm{tr}\,S_J=0$, de modo
que una perturbación simétrica no nula **pero de traza nula** deja el centro en pie. Eso ya coincide con la Proposición 12 ($\det J=\det S_J+\|B_A\|^2$), pero la fragilidad da la razón: la misma no-genericidad de las órbitas cerradas de un sistema
Hamiltoniano. Además, el Corolario 2 ($\omega^2(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2)=2$)
predice una **ley de escala falsable** para cualquier sistema de dos agentes que aprende
en dos escalas de tiempo (RL multiagente con actor rápido y meta-aprendizaje lento; GAN
con pasos de discriminador/generador desbalanceados). En la rama $\alpha_{\text{fast}}\beta_{\text{fast}}>0$, la frecuencia del ciclo lento
debería **divergir** como $(1-\rho^2)^{-1/2}$ cuando el radio espectral $\rho$ de la capa rápida se acerca a su borde, y su período **achicarse** como $(1-\rho^2)^{1/2}$. En la rama $\alpha_{\text{fast}}\beta_{\text{fast}}<0$ el ciclo se enlentece, $\omega=\sqrt2(1+\rho^2)^{-1/2}$. No verificado contra ningún sistema real aquí.

<!-- id: 7ffad3e3-1e6b-4a7b-82c7-856576d9fd8e -->
**H.5 (Complejidad combinatoria: productos complejos exigen combinar productos
previos).** Principio abstracto, no una identificación con la literatura económica; la economía es sólo una instancia. Un producto complejo se genera combinando productos
simples ya existentes. $S=V\cdot N$ (Definición 2) y $C_i:=W_ke_i$ (Definición 1) son ya dos instancias de esa combinatoria. La propuesta es leer la cota de empoderamiento $\mathfrak
E\le\ln|\mathcal A|$ (Apéndice D) como el techo de esa complejidad, de modo que buscar complejidad y buscar opcionalidad
sean la misma cantidad vista desde dos lados. Falta
para ser resultado: formalizar la combinatoria de tokens como objeto único y definir su complejidad. Después, verificar
monotonía con $\mathfrak E$ en el caso lineal-cuadrático (Proposición 9), y percolación explosiva
(Achlioptas, D'Souza y Spencer, 2009) como candidato de crecimiento a saltos, no suave.
*Desarrollo completo, con las citas externas (Hidalgo y Hausmann, 2009; el espacio de productos, Hidalgo,
Klinger, Barabási y Hausmann, 2007; Klyubin, Polani y Nehaniv, 2005): Material suplementario.*

<!-- id: 0421e09e-1b1b-4d91-b112-28880ab1477a -->
**H.6 (Distancia de edición de Levenshtein para la alcanzabilidad abierta en F.4).**
Advertencia previa: nada aquí postula una forma "deseada" externa. Eso violaría la Definición 6, que clasifica destinos por el comportamiento de la órbita, no contra un ideal previo. Un candidato de comparación $\tilde C$ es herramienta de medición, no meta
impuesta. Las Proposiciones 17 y 18 usan Hamming para el mismo tablero; Levenshtein
generaliza cuando el soporte cambia de tamaño (dos palabras de soporte de 5 y 4 celdas), el caso
que la alcanzabilidad de F.4 deja abierto:

> **Lema (H.6', demostrado).** En autómatas unidimensionales, $\bar d([C],[C']):=d_{Lev}(w(C),w(C'))$ sobre
> palabras de soporte módulo traslación es una métrica bien definida en clases, y
> $\bar d\le d_{Ham}(w(C),w(C'))$ cuando las dos palabras tienen igual longitud (Levenshtein, 1966).
> *(Demostración: la palabra de soporte no cambia al trasladar, y dos clases con la misma palabra son la
> misma, así que $\bar d$ hereda los axiomas de $d_{Lev}$. A igual longitud, cada letra distinta se corrige con
> una sustitución.)*
>
> **Corolario (compatibilidad con Proposición 16).** Para $T<T^\star$, $d_{Ham}=0$ luego
> $\bar d=0$: la cota de Levenshtein queda dominada por la de Proposición 16 ahí. Para
> $T\ge T^\star$ la Proposición 16 ya no garantiza $d_{Ham}=0$ y la cota no se hereda
> —$T^\star$ es suficiente, no la temperatura a la que el redondeo empieza a fallar
> (Apéndice F.6)—; la clase de Wolfram de la regla no entra en esta cuenta.

Para Conway (2D) el Lema no se extiende sin cocientar también por el grupo diedral
(rotación), no automático. Un addendum generaliza el Lema H.6' a
costo ponderado por *embedding* $\phi$ ($\phi=W_k$ da distancia entre formas, $\phi=W_v$
entre virtudes), demostrado bajo las mismas hipótesis vía Wagner y Fischer (1974). Lo que
falta para ser resultado, y el desarrollo completo del addendum ponderado, quedan en el Material suplementario.

<!-- id: 8cd6e48a-aa48-47e3-a3dc-00970ce092fd -->
**H.7 (alcanzabilidad de Kalman aplicada al autoespacio de continuación).** La Proposición 4
decide la continuación por $\rho(D_xF)$. Para un jugador solo, con regiones fijas, no hay
obstrucción: $D_pb=\sum_iV_i\nabla w_i^\top$ tiene imagen en $\mathcal V:=\mathrm{span}\{V_a\}$, así
que todo autovector de $D_pF=I+\eta D_pb$ con autovalor $\lambda\ne1$ ya está en $\mathcal V$. La
pregunta vive en el juego acoplado. Ahí sea $E_\lambda$ la proyección sobre $p$ de un autoespacio
de $D_xF$: si $E_\lambda\not\subseteq\mathcal V$, hay direcciones de la continuación que ningún
token alcanza, una instancia estática del criterio de rango de Kalman (1960; 1963):

> **Lema (codimensión de generación, demostrado).** $k_{\mathrm{gen}}(\mathcal V,E_\lambda):=\dim
> E_\lambda-\dim(E_\lambda\cap\mathcal V)\ge0$, con $k_{\mathrm{gen}}=0$ syss $E_\lambda\subseteq
> \mathcal V$; agregar un token nuevo sube $\dim(E_\lambda\cap\mathcal V)$ en a lo sumo 1;
> el mínimo de tokens para llevar $k_{\mathrm{gen}}$ a 0 es exactamente $k_{\mathrm{gen}}$ (cota ajustada si los tokens
> se eligen libremente en $E_\lambda$, cota inferior si restringidos a la imagen de
> $W_v$).
> *(Demostración: $\dim(E_\lambda\cap\mathcal V)\le\dim E_\lambda$, con igualdad syss $E_\lambda\subseteq\mathcal V$.
> Agregar un vector a $\mathcal V$ sube su dimensión en a lo sumo 1, y la de la intersección con
> $E_\lambda$ también. Elegidos en $E_\lambda$, $k_{\mathrm{gen}}$ vectores que completen una base de $E_\lambda\cap\mathcal V$ a
> una de $E_\lambda$ llevan $k_{\mathrm{gen}}$ a $0$.)*
>
> **Corolario (la dimensión obstruye la conjugación lineal exacta).** Si dos instancias de la
> Definición 1 tienen $\dim\mathcal V_A\ne\dim\mathcal V_B$, ningún mapa lineal lleva
> $\mathcal V_A$ sobre $\mathcal V_B$ de forma biyectiva (rango-nulidad): la dimensión certifica que no
> hay conjugación **lineal** exacta que lleve virtudes a virtudes, sin examinar la dinámica. Una
> conjugación de los estados que no respete las virtudes no queda excluida. Si $A$ tiene $W_v=0$
> ($\dim\mathcal V_A=0$) y $B$ dos regiones de claves iguales y virtudes $\pm v$ ($\dim\mathcal V_B=1$),
> los pesos de $B$ valen siempre $\tfrac12$, su conducta es $0$, y las dos dinámicas son la identidad,
> conjugadas por la identidad. No obstruye una relación no lineal entre espacios de dimensión
> distinta: la Proposición 1 factoriza el autómata a través de la atención. La misma condición de rango, con $\{C_i\}$ en
> vez de $\{V_a\}$, es la "generación afín" que usa Observación 11 (K.13) — instancia
> distinta, mismo rango: ahí un déficit de generación bloquea la unicidad del punto fijo, acá la
> alcanzabilidad.

Falta para ser resultado: condiciones sobre $W_v$ para cota ajustada; el criterio
equivalente de Hautus (1969). Ambas demostraciones completas, en el Material
suplementario.

<!-- id: 151f02f4-57ab-44b7-8605-103e9ca13d5f -->
**H.8 (la red de $S$: esqueleto fijo, medida que fluye).** Los tokens $\{V_a\}$ forman
una nube con la métrica del *Addendum a H.6*. Es una red de $S$ literal, que completa la tríada que el marco ya usa (red de $p$, de $E$, de $C$). Con regiones fijas y sin *weight decay*, los nodos son fijos a las dos escalas
del marco (Observaciones 4 y 5); lo que
evoluciona es la medida $w_t$, con $b=\mathbb E_{w_t}[V]$ como baricentro móvil. El único
mecanismo que mueve el esqueleto mismo es insertar un símbolo nuevo (cambia $\mathcal V$,
H.7; y el techo $\mathfrak E$, H.5) — ahí, y sólo ahí, la analogía con complejidad
económica es genuina para $S$. Falta para ser resultado: la ley con que $w_t$ recorre esa red, y su
baricentro medido en un modelo entrenado. Desarrollo completo en el Material suplementario.

---

<!-- id: 0c822f92-3ee6-4636-993f-e06c9b3a45ba -->
## Apéndice I. Glosario de términos externos

Términos con nombre propio de otras literaturas, en una o dos frases (la precisión completa
vive en la cita), con dónde se usan.

**Teoría de campo (Lewin, 1936).** La conducta es función a la vez de la persona y de su entorno,
$B=f(P,E)$, leídos juntos como un espacio vital: valencias que atraen o repelen, barreras y
tensiones hacia una meta. Es la ecuación que la Definición 1 formaliza (§2.1), y su
cuasi-equilibrio estacionario es la identidad sostenida de la Proposición 4 (§4.1).

**Juego finito e infinito (Carse, 1986).** Un juego finito se juega para ganar y termina; uno
infinito se juega para seguir jugando. Es la lectura de la libertad-de-continuación: no caer en
un estado del que no se vuelve (§4.4, Apéndice D).

**Equilibrio de Nash / Nash miope.** Un perfil de estrategias donde ningún jugador mejora
cambiando la suya solo, dado lo que hace el otro. Es la noción estándar de "todos están
haciendo lo mejor que pueden, dado el resto" en teoría de juegos. "Miope" (Definición 8)
es la versión donde cada jugador deriva su propia energía libre tratando fija la regla del
otro, sin anticipar cómo su cambio mueve el equilibrio rápido. Usado en Apéndice K.7–Apéndice K.9.

**Reina Roja (hipótesis de la).** En *A través del espejo* (Lewis Carroll), la Reina le
dice a Alicia que hace falta correr todo lo posible para quedarse en el mismo lugar; Van Valen
(1973) tomó la imagen para la coevolución. El paper la usa para dos regímenes que comparten sólo
el nombre: $\gamma>1$ (§3.1: empujar más cierra la brecha más lento, o la abre más rápido) y el régimen rotacional del
juego de reglas (Definición 9, autovalores complejos: oscilación, no no-alcanzabilidad monótona).
Ninguno implica el otro (Proposición 8, Apéndice K.8).

**Mejor respuesta (*best-response*).** La estrategia que más le conviene a un jugador,
dado lo que está haciendo el otro en este momento. Es la pieza con la que se arma la
definición de equilibrio de Nash (arriba) y las dinámicas de aprendizaje que convergen
persiguiéndola paso a paso. Usado en Apéndice H.1; §6.2.

**Oligopolio de Cournot.** Modelo económico clásico de competencia entre pocas empresas
que eligen cuánto producir, cada una respondiendo a lo que espera que produzcan las
demás. Theocharis (1960) mostró que ese ajuste dinámico es estable con dos empresas pero
puede oscilar o divergir con tres o más. Es el precedente económico del patrón "`m=2`
dócil, `m≥3` salvaje" que este paper rederiva para el juego de reglas (§6.2).

**Teorema de la telaraña (Kaldor, 1934).** En un mercado donde el precio de hoy depende
de la oferta decidida ayer (típico de bienes agrícolas, con retraso entre sembrar y
cosechar), el ajuste puede converger, oscilar en un ciclo estable, o divergir, según la pendiente relativa de oferta y demanda. Traza una figura en espiral que le da el
nombre. Es la contraparte económica de la curva de reacción de la Proposición 3 (§4.2).

**Sistema de Lotka–Volterra.** El modelo clásico depredador-presa: las poblaciones de
ambas especies oscilan para siempre en ciclos cerrados, ni creciendo ni extinguiéndose,
porque el sistema conserva una cantidad a lo largo del tiempo (es "Hamiltoniano", ver
abajo). Usado en Apéndice H.4 como el pariente estructural del umbral de ciclo exacto de
la Proposición 9.

**Juego potencial / juego Hamiltoniano.** Dos maneras opuestas en que puede comportarse
un juego con muchos jugadores actualizando su estrategia por gradiente. En un juego **potencial** (Monderer y Shapley, 1996) todos los incentivos vienen de una única función
compartida y el ajuste converge. En uno **Hamiltoniano** el ajuste es puramente
conservativo y cicla para siempre, como un péndulo sin fricción. Balduzzi et al. (2018)
prueba que todo juego diferenciable se descompone en una parte de cada tipo — la misma
descomposición que este paper llama `J=S_J+A` (Proposición 7). Usado en Apéndice H.1.

**GAN / Dirac-GAN.** Una *Generative Adversarial Network* enfrenta dos redes —un
generador y un discriminador— en un juego de suma aproximadamente cero. Es notoriamente difícil de entrenar establemente porque el ajuste por gradiente de ese juego tiende a
ciclar en vez de converger. El Dirac-GAN (Mescheder, Geiger y Nowozin, 2018) es el ejemplo
mínimo —dos parámetros— donde eso se prueba exactamente: su Jacobiano es puramente antisimétrico.
La Proposición 9 comparte con él, en su umbral, el espectro imaginario puro y la órbita cerrada (§6.2).

**Opponent shaping / LOLA / *consensus optimization* / *Symplectic Gradient
Adjustment*.** Algoritmos que estabilizan el ajuste por gradiente en juegos que ciclan. LOLA
(Foerster et al., 2018), ejemplar del *opponent shaping*, incluye el término que el gradiente
miope (arriba) omite: cómo el propio cambio mueve al otro jugador. *Consensus optimization*
(Mescheder et al., 2017) suma el gradiente de $\tfrac12\Vert\text{campo}\Vert^2$, y SGA (Balduzzi
et al., 2018) un término construido desde la parte antisimétrica. Candidatas de cura para la Reina
Roja rotacional, Apéndices H.1 y H.3.

**Criterio de Routh–Hurwitz.** Un método clásico de teoría de control (siglo XIX) para
decidir si todas las raíces de un polinomio —o, equivalentemente, todos los autovalores
de una matriz— tienen parte real negativa (o positiva), mirando sólo los coeficientes,
sin calcular las raíces. Usado para decidir positivo-estabilidad del Jacobiano del juego
en dimensión 2 y 3 (Apéndice L, Proposiciones 12 y 14).

**Teorema de Poincaré–Bendixson.** En un sistema dinámico continuo de **dos** dimensiones
(y sólo dos), con puntos fijos aislados, el conjunto $\omega$-límite de una trayectoria acotada es un punto
fijo, una órbita periódica o puntos fijos unidos por órbitas que los conectan: nunca es caótico. Por eso el caos acotado es imposible para la ecuación lenta del juego de
reglas a `m=2`, bajo estabilidad rápida (Proposición 13); el iterado de paso finito sí puede ser
caótico. Por eso también
hace falta `m≥3` para que ese régimen exista (Apéndice N, ítem 1(c); §6.2).

**Variedad central / bifurcación de Hopf.** Cuando la linealización de un sistema
dinámico en un punto fijo no decide (autovalor exactamente en el filo, `|λ|=1` o
`Re λ=0`), la teoría de la variedad central da el procedimiento estándar para que
decidan los términos no lineales de orden superior. Una bifurcación de Hopf es el caso en
que, al cruzar ese filo, un punto fijo estable da lugar a un ciclo límite. El paper
declara ese cálculo como abierto en vez de desarrollarlo (§4.3, Apéndice N, ítem 1(c)).

**Exponente de Lyapunov / teorema ergódico multiplicativo (Oseledets, 1968).** El
exponente de Lyapunov mide la tasa promedio, a largo plazo, a la que dos trayectorias
vecinas de un sistema no lineal se separan o se juntan. Es el reemplazo de "el autovalor"
cuando ya no hay un único operador lineal que gobierne todo el recorrido. El teorema de
Oseledets es el resultado técnico que garantiza que ese promedio existe para casi cualquier
punto de partida, y que no depende de él si la medida es ergódica. Usado en Apéndice B.

**Estrategia evolutivamente estable (ESS) / *branching* evolutivo.** En dinámica
adaptativa (Geritz et al., 1998), una estrategia es evolutivamente estable si ninguna
variante cercana puede invadirla una vez establecida. Es una noción de estabilidad más exigente que "el gradiente converge ahí". El *branching* evolutivo es cuando, en cambio, la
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
"más" hasta ahora y diverge después). No hay hecho observable, por más datos que se
acumulen, que fije de forma única cuál regla se está siguiendo. Usado como límite
declarado en Apéndice F.4.

**Prueba secuencial de Wald / SPRT (Wald, 1945; Wald–Wolfowitz, 1948).** Para decidir
entre dos hipótesis simples $H_0:\gamma=\gamma_0$ vs $H_1:\gamma=\gamma_1$ ($\gamma_1<\gamma_0$)
con ruido i.i.d. de distribución conocida, se acumula el log-cociente de verosimilitudes
$\ell_n = \sum_{k\le n}\ln[f_1(\dot s_k)/f_0(\dot s_k)]$. La prueba se detiene al cruzar
$\ln\frac{\beta}{1-\alpha}$ (declarar $H_0$) o $\ln\frac{1-\beta}{\alpha}$ (declarar $H_1$),
con $\alpha,\beta$ las tasas de error buscadas. Entre las pruebas con esas garantías
minimiza el número esperado de sondeos, pero sólo **para esas dos hipótesis simples**. La optimalidad no se extiende automáticamente a las compuestas $H_0:\gamma\ge\gamma_0$ vs
$H_1:\gamma<\gamma_0$ sin una zona de indiferencia declarada. Usado en §3.2 como la prueba
con ruido para "¿libre o cautivo?".

**Autómata celular elemental (Wolfram, 1983).** Vecindario de $n=3$ celdas binarias
(la celda y sus dos vecinas), regla determinada por una tabla de $2^3=8$ entradas. Es el dominio de las "Reglas 30, 90, 110, 150" que este paper usa como ejemplos concretos. Es distinto de Conway (radio 1, pero vecindario de Moore en dos dimensiones, no esta
familia unidimensional). Usado en Apéndices E–F.

**Tabla de regla / numeración de Wolfram.** Convención para nombrar una regla de
autómata celular por el entero cuyo desarrollo binario da la salida —0 o 1— para cada
una de las $2^n$ configuraciones posibles del vecindario, ordenadas de mayor a menor.
"Regla 30" es el entero 30 leído en esa tabla. Usado desde §1 y en Apéndice F.1 y ss.

**Clases de Wolfram (Wolfram, 1984).** Clasificación heurística —no una prueba— del
destino cualitativo de largo plazo de un autómata celular en cuatro clases: I (homogéneo), II (periódico/fijo), III (caótico), IV (complejidad marginal, el régimen de
Conway). Usado en Apéndice F.3, Figura 2.

**Vecindario y radio.** El conjunto de celdas cuyo estado determina la actualización de
una celda dada; el radio $r$ es cuántos pasos a cada lado entran en ese conjunto (radio
1 para un autómata elemental de $n=3$, como Regla 30). Usado en §2.3 (Proposición 1) y
Apéndice F.1.

<!-- id: c0ad7abb-8ca3-4674-92cc-32427243d0a3 -->
## Apéndice J. La instancia *softmax*, leída — metodología y barrido completo

¿Se pueden medir las dos libertades en un sistema que aprendió, y no sólo en uno escrito a mano? El
instrumento entrena dos jugadores de atención y mide, sobre el par ya entrenado, la pendiente $\gamma$ y
el factor de continuación; la cultura adoptada da $R_0$. La frontera medida cae donde $R_0=1$, con un
corrimiento acotado. Es una medición sobre un sistema propio, no un teorema: los teoremas que lo
leen son las Observaciones 21, 23 y 24, y la 23 se le aplica por la forma de su punto fijo (abajo).

**Qué mide.** El *Lewin-former* escribe la conducta de Lewin, $B=f(P,E)$, como dos campos de
atención que se leen uno al otro (código en Material suplementario). Entrena dos jugadores de
campo de atención (persona $P$, entorno $E$) en un *loop* adversarial con auto-destilación con media móvil. Cada uno tiene su propio banco de $8$ regiones y valores en dimensión $d=16$ ($W_q,W_k,W_v$ entrenados, no una forma cerrada lineal-cuadrática). El **mapa de tiempo de ejecución**
cuyo espectro se mide no incluye a las copias lentas ni al campo de $E$: es la transmisión de
identidad, con el campo de $P$ ya entrenado. La ganancia de transmisión $\lambda_{\mathrm{cult}}$ mide cuánto la conducta de $P$ transmite hacia la cultura de $E$. La norma $\mu_{\mathrm{cult}}$ mide cuánto la cultura establecida de $E$ disuelve esa identidad adoptada. La tasa de la copia lenta de §2.2, $\beta_P=\beta_E$, se llama $\tau$ en el instrumento, y el barrido usa $\beta=\tau=0.05$, $\eta=0.05$, $T=2$, $d=16$, $R=8$. La cultura adoptada
$u$ —la componente del estado de $E$ a lo largo de la dirección de la conducta de $P$—
sigue la logística de la Observación 21 (§4.6) con $a_{\mathrm c}=g\lambda_{\mathrm{cult}}$, $m_{\mathrm c}=\mu_{\mathrm{cult}}$ y
$g=\|b^P\|$. La **lectura** del instrumento es $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, un número
adimensional que **no** es $|\lambda|$ sino el que dice de qué lado del círculo unitario cae
el multiplicador del estado sin cultura: $|\lambda_0|>1\iff R_0>1$, y con paso chico también $|\lambda_0|<1\iff R_0<1$. La **medición** es ese
multiplicador: el autovalor del Jacobiano del mapa de $(p,E)$ en el estado sin
cultura más cercano a $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$. La magnitud $g$ del campo de $P$ es
donde viven $W_q,W_k,W_v,T$: dos parametrizaciones que difieren sólo en la escala del
canal de valor dan lecturas distintas. **Dos acoplamientos alternativos fallan**, y los dos
están mecanizados como advertencia (Apéndice O). Acoplar por la dirección $b^P/\|b^P\|$ da
$\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ para cualquier campo: la magnitud no entra en la ecuación. Leer la **tasa** $g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ con la frontera en «tasa $=1$» no da una frontera de la dinámica. El multiplicador de una tasa cruza el círculo en tasa $=0$, y «tasa $=1$» se mueve
con la unidad de tiempo ($a_{\mathrm c}-m_{\mathrm c}$ cambia al reescalar el reloj; $a_{\mathrm c}/m_{\mathrm c}=R_0$ no: Observación 21). La clasificación en tres fases
—socialización ($R_0<0.85$), equilibrio, liderazgo ($R_0>1.15$)— es un umbral de lectura sobre $R_0$. La frontera dinámica es $R_0=1$. No hay aquí transición temporal entre
fases, sólo un punto fijo estable por configuración.

**La pendiente, medida aparte.** $\gamma=u'(v)$ no se mide en las tablas de barrido: ahí el
esfuerzo no se varía, y la Observación 2 dice que a esfuerzo constante la pendiente no está en
el dato. Sí se mide **aparte**, sobre el mismo instrumento, abriendo una perilla de esfuerzo en el canal de valor. La curva de equilibrio $u^*(v)=1-\mu_{\mathrm{cult}}/(v\lambda_{\mathrm{cult}})$, que hace aquí de curva de reacción, existe en él como efecto lateral de realizar $R_0$, con el esfuerzo $v$ igual, en este instrumento, a la magnitud $g$ del campo. El estimador de dos niveles de la Proposición 2 la recupera: $\hat\gamma=0.5491$ contra $0.5497$ en forma cerrada tras cancelar el sesgo de primer orden
(error relativo $9.5\times10^{-4}$), con la razón entre el sesgo medido y el
$\tfrac12u''\Delta v$ predicho subiendo a $0.97$ al afinar el paso. Es validación del
**estimador** sobre una dinámica entrenada, no la medición de una $\gamma$ desconocida en un
sistema externo: la referencia es la forma cerrada del propio instrumento. Con esta pendiente,
$\mathcal L=1-\gamma$ no separa un campo muerto de uno dominado (Observación 23). La curva $u^*$ cumple lo
que esa observación pide: colapsa a $0$ cuando $v\lambda_{\mathrm{cult}}\le\mu_{\mathrm{cult}}$ y tiene techo $1$. Que
la cumple se ve de su forma; no está mecanizado.

**Qué la restringe.** §4.4 deriva, bajo alineación, que la tasa de la brecha es un
autovalor del mapa acoplado. En este instrumento la brecha es $u$ y su tasa es
$g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$. La predicción es que sus dos multiplicadores, $1-\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$
en la cultura establecida y $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$ en el estado sin cultura, son
autovalores del Jacobiano del mapa de $(p,E)$, sin las copias lentas (los $2d=32$ estados de $P$ y $E$,
diferenciado automáticamente). Lo que puede fallar, dicho antes de medir: el mapa no es triangular por bloques. En él, $E$ tira de $P$ con ganancia $\eta\mu_{\mathrm{cult}}$ y la dirección de $P$ depende de su estado. Por eso la coincidencia es exacta sólo salvo un término de
acoplamiento cruzado que crece con $\mu_{\mathrm{cult}}$ y con la cultura adoptada (en el estado sin cultura casi desaparece). Y en el estado establecido la identificación es inequívoca sólo
donde el autovalor de adopción se separa del cúmulo de deriva de $P$, que vive en $1-\eta\mu_{\mathrm{cult}}$. Los dos se cruzan sobre la curva $g\lambda_{\mathrm{cult}}=2\mu_{\mathrm{cult}}$, donde adoptar la
identidad y disolverla tienen la misma tasa. La columna *residuo espectral* es la
distancia del multiplicador predicho al autovalor más cercano en el estado asentado (el
establecido si $R_0>1$, el neutro si no). El valor $|\lambda_0|$ es el autovalor **medido** en el
estado sin cultura, contra su forma cerrada $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$.

**Barrido 1 — identidad $\lambda_{\mathrm{cult}}$ variable, norma $\mu_{\mathrm{cult}}=0.5$ fija** (datos en Material
suplementario; con $g\approx0.56$ la frontera $R_0=1$ cae en $\lambda_{\mathrm{cult}}\approx0.9$):

| $\lambda_{\mathrm{cult}}$ | $\mu_{\mathrm{cult}}$ | $g$ | $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ | tasa $g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ | $\lvert\lambda_0\rvert$ medido | $1+\eta\cdot$tasa | residuo espectral | fase |
|---|---|---|---|---|---|---|---|---|
| 0.5 | 0.5 | 0.565 | 0.565 | −0.217 | 0.98913 | 0.98913 | $2.1\times10^{-5}$ | socialización |
| 0.7 | 0.5 | 0.565 | 0.791 | −0.104 | 0.99478 | 0.99478 | $8.5\times10^{-6}$ | socialización |
| 0.9 | 0.5 | 0.565 | 1.016 | +0.008 | 1.00041 | 1.00042 | $2.3\times10^{-4}$ | equilibrio |
| 1.0 | 0.5 | 0.563 | 1.125 | +0.063 | 1.00312 | 1.00313 | $1.1\times10^{-4}$ | equilibrio |
| 1.2 | 0.5 | 0.559 | 1.342 | +0.171 | 1.00855 | 1.00856 | $3.9\times10^{-4}$ | liderazgo |
| 1.5 | 0.5 | 0.556 | 1.669 | +0.334 | 1.01671 | 1.01672 | $1.1\times10^{-3}$ | liderazgo |
| 3.0 | 0.5 | 0.551 | 3.304 | +1.152 | 1.05758 | 1.05760 | $9.9\times10^{-4}$ | liderazgo |

**Barrido 2 — identidad $\lambda_{\mathrm{cult}}=3.0$ fija, norma $\mu_{\mathrm{cult}}$ variable** (datos en Material
suplementario; frontera $R_0=1$ en $\mu_{\mathrm{cult}}\approx1.7$; $\mu_{\mathrm{cult}}=0$ queda fuera a propósito: sin
norma nada retiene a $P$, la adopción no asienta y $R_0$ no está definido):

| $\lambda_{\mathrm{cult}}$ | $\mu_{\mathrm{cult}}$ | $g$ | $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ | tasa $g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ | $\lvert\lambda_0\rvert$ medido | $1+\eta\cdot$tasa | residuo espectral | fase |
|---|---|---|---|---|---|---|---|---|
| 3.0 | 0.5 | 0.551 | 3.304 | +1.152 | 1.05758 | 1.05760 | $9.9\times10^{-4}$ | liderazgo |
| 3.0 | 1.0 | 0.569 | 1.707 | +0.707 | 1.03534 | 1.03536 | $3.7\times10^{-3}$ | liderazgo |
| 3.0 | 1.4 | 0.580 | 1.242 | +0.339 | 1.01691 | 1.01693 | $9.6\times10^{-4}$ | liderazgo |
| 3.0 | 1.65 | 0.585 | 1.064 | +0.106 | 1.00530 | 1.00531 | $2.9\times10^{-4}$ | equilibrio |
| 3.0 | 1.9 | 0.589 | 0.930 | −0.134 | 0.99330 | 0.99331 | $1.2\times10^{-5}$ | equilibrio |
| 3.0 | 2.2 | 0.590 | 0.805 | −0.430 | 0.97850 | 0.97852 | $4.1\times10^{-5}$ | socialización |
| 3.0 | 2.6 | 0.591 | 0.682 | −0.826 | 0.95869 | 0.95871 | $8.7\times10^{-5}$ | socialización |

Las 13 configuraciones convergen ($(\lambda_{\mathrm{cult}},\mu_{\mathrm{cult}})=(3.0,\,0.5)$ está en las dos tablas). El multiplicador medido $|\lambda_0|$
coincide con $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$ a $3\times10^{-5}$ en las 13, y **cruza $1$ donde $R_0$ cruza $1$**. El desplazamiento entre los dos cruces está acotado más abajo, y no interpolado entre filas. En ambos barridos la frontera $|\lambda|=1$ es la
que $g\lambda_{\mathrm{cult}}=\mu_{\mathrm{cult}}$ predice, y por debajo de ella la cultura adoptada se disuelve de
verdad (a $0$, no a un valor congelado). La tasa cae sobre el espectro en las 13. En el estado sin cultura el residuo es $\le9\times10^{-5}$ (el acoplamiento cruzado casi desaparece con
$u\to0$); en el establecido, $10^{-4}$–$4\times10^{-3}$. Eso es un desvío de tasa del
$1{,}7$–$10{,}5\,\%$ en siete de las ocho filas con $R_0>1$, calculado como
residuo$/(\eta\cdot\lvert\mathrm{tasa}\rvert)$ fila por fila. La octava, $(\lambda_{\mathrm{cult}},\mu_{\mathrm{cult}})=(0{,}9,\,0{,}5)$,
sube a $55\,\%$ porque su margen espectral, $4\times10^{-4}$, el más chico de las dos tablas, anula casi el denominador. Su residuo absoluto, $2{,}3\times10^{-4}$, es del orden de los demás. Los dos multiplicadores son espejo alrededor de $1$ con defecto $\le4\times10^{-3}$. A norma baja ($\mu_{\mathrm{cult}}\le0.1$,
fuera de las tablas, en las pruebas del Material suplementario) el desvío de tasa baja al
$0.2$–$0.3\,\%$, el margen al autovalor siguiente sube a 200–400×. El gradiente del
observable de brecha es autovector izquierdo del Jacobiano con residuo relativo
$2\times10^{-3}$: la alineación que §4.4 pide se cumple hasta el precio de $\mu_{\mathrm{cult}}$. Sobre
seis semillas de entrenamiento en $(\lambda_{\mathrm{cult}},\mu_{\mathrm{cult}})=(3.0,0.1)$, con $g$ entre $0.49$ y
$1.18$, las seis caen sobre el espectro. La lectura del instrumento ciego,
$\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$, falla el espectro por más de $10^{-2}$ con razón $>20\times$ contra la lectura reparada, tanto más cuanto más lejos de $1$ está $g$. Una lectura inflada un
$10\,\%$ rompe la prueba (pruebas del Material suplementario; el espectro no se archiva por barrido).

**El cruce, medido contra su presupuesto.** Ninguna fila de las dos tablas tiene tasa
$=0$, así que el cruce de arriba se lee interpolando entre filas. A la vez, el término de desalineación que este apéndice concede ($E$ tira de $P$ con ganancia $\eta\mu_{\mathrm{cult}}$, de modo
que la factorización triangular por bloques es sólo aproximada) es $O(\eta\mu_{\mathrm{cult}})$, unas
$10^2$ veces el residuo de la fila más cercana. Un acuerdo citado dentro de un presupuesto
$10^2$ veces mayor no es evidencia, así que el presupuesto se comparó contra lo que acota.
Los dos cruces se **bisecan por separado**: el predicho, $g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}=0$; el medido, $\lambda_0-1=0$. Hay una corrida completa del instrumento por evaluación y sin interpolación en ningún lado: 18 cruces y 595 corridas, sobre $\mu_{\mathrm{cult}}\in[0.1,\,2.2]$ (un
rango de $22\times$), tres semillas, los dos ejes y las dos variantes del instrumento. Una es la de registro, cuyo punto fijo es una variedad casi conservada; en la otra, $\mu_{\mathrm{cult}}$ disuelve también la cultura transversal y el punto fijo queda aislado.

El desplazamiento entre los dos cruces escala como $\mu_{\mathrm{cult}}^{0.96}$: la forma $O(\eta\mu_{\mathrm{cult}})$ es la correcta. La **fracción del presupuesto que gasta
es constante**: entre $1.98$ y $2.15\times10^{-4}$ en las 18 configuraciones, un
$\pm4\,\%$ alrededor de $2.06\times10^{-4}$, con desplazamiento peor de
$2.31\times10^{-5}$ en unidades de multiplicador contra un presupuesto de hasta $0.11$. El signo es sistemático en las 18: la frontera medida pide un poco **más** transmisión que la forma cerrada. Y las dos variantes del instrumento dan el mismo desplazamiento a menos del
$1.7\,\%$, y la conversión a primer orden del residuo reproduce el valor biseccionado a
menos del $4.2\,\%$. De dónde sale la constante $2\times10^{-4}$ queda abierto: la
explicación natural —el cruce es transcrítico, así que $u^*=1-1/R_0$ se anula ahí y apaga el
acoplamiento— **no** es lo que ocurre, porque la cultura adoptada medida en el cruce vale
$1.4$–$4.2\times10^{-2}$.

La regla con que el instrumento elige el autovalor, el más cercano al multiplicador predicho,
**entrega la selección al cúmulo conservado** dentro de
$|\lambda_{\mathrm{cult}}-\lambda_{\mathrm{cult}}^{\text{cruce}}|<2\times10^{-4}$, que es justo la ventana en cuestión. Ahí el autovalor elegido deja de depender de $\lambda_{\mathrm{cult}}$ y el desplazamiento se lee como
**exactamente cero**. La selección se hace entonces por **autovector**: el modo que lleva la
cultura a lo largo de la dirección de identidad de $P$. Esa selección es continua a través del cruce y no necesita una predicción a la cual apuntar. Por eso no puede fabricar acuerdo con
aquello contra lo que se la compara (solapamiento $0.70$–$0.73$ en los 18 cruces y $0.52$–$0.96$ en las
13 filas releídas, contra un segundo de a lo sumo $0.06$). Las 13 filas impresas arriba se releyeron con esa regla independiente: las
dos reglas eligen el mismo autovalor en las 13, con segundo solapamiento
$\le6\times10^{-4}$, y la lectura coincide con la registrada a $8.2\times10^{-7}$. La ventana de traspaso no toca la tabla: su fila más cercana a la frontera está a
$76\times$ el borde medido de esa ventana ($5.2\times10^{-6}$ en unidades de
multiplicador, biseccionado igual que los cruces).

En el cruce del multiplicador del instrumento de registro el modo de transmisión pasa por $1$,
que es donde vive su variedad
conservada, y los dos quedan degenerados a $2\times10^{-9}$. Ninguna regla los separa ahí
porque ahí coinciden. El cruce lo **localizan** las dos variantes; lo **certifica** sólo la
que disuelve la variedad. Código, artefacto y protocolo completos en Material suplementario.

**Alcance.** Esto es una lectura numérica sobre un instrumento cuyos parámetros
de diseño son $\lambda_{\mathrm{cult}}$ y $\mu_{\mathrm{cult}}$ (§4.6), no una medición independiente de una cantidad
predicha por otra teoría. La forma cerrada $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ es exacta *porque* el
instrumento está construido para realizarla. Lo que no está construido es la coincidencia
con el espectro: el Jacobiano se mide sobre el mapa de $(p,E)$, que el instrumento no controla. Tanto la frontera $|\lambda|=1$ como la restricción de §4.4 salen de un
teorema propio, no de una extrapolación lineal-cuadrática. Su límite: un
instrumento, y una identificación de la tasa que se degrada sobre la curva
$g\lambda_{\mathrm{cult}}=2\mu_{\mathrm{cult}}$. La
lección de los dos acoplamientos que fallan queda en su lugar: cada lectura declara su unidad
—adimensional, $1/$tiempo o multiplicador— y una frontera se compara sólo entre objetos de
la misma unidad. La pendiente medida aparte tiene la suya: $u^*$ es un nivel y $v=g$ una
velocidad, así que $\gamma=(u^*)'(v)$ tiene unidad de tiempo. Al reescalar el reloj cambia, y
su umbral $1$ no tiene lectura (§3.1). Las Observaciones 23 y 24 usan sólo $\gamma=0$, $\gamma\to0$ y
el orden en $\gamma$, que el reloj no mueve.

<!-- id: c892438e-ab8d-4848-8727-b074e75748be -->
## Apéndice K. El juego lento de las reglas: Teorema 1 y su caracterización

¿Qué pasa cuando cada jugador, además de moverse, reescribe su propia regla? En todo lo anterior
las reglas están fijas: los pesos $W_q, W_k, W_v$ de cada jugador no cambian, y lo que evoluciona
es el estado. Pero una persona también aprende a valorar distinto, y el entorno se reajusta. Es la
ruta de percepción de la tabla que abre §4, cambiarse en los parámetros, jugada por los dos a la
vez: cada jugador reescribe su regla mientras el otro reescribe la suya. La pregunta es si ese
proceso se estabiliza o se dispara.

Mirar a cada jugador por separado no alcanza. Un juego en el que cada uno está en su mejor regla
puede girar para siempre o escaparse: el Nash diferencial existe, y en esos regímenes la dinámica
no lo alcanza (Proposición 9). El movimiento es separar escalas. Con las reglas lentas, el juego de
reglas sigue una ecuación lenta. El puente lo importa el Hecho 5 (Apéndice K.5; Borkar, 1997), con
cuatro hipótesis: estabilidad rápida global, campos globalmente Lipschitz, pasos decrecientes y
trayectorias acotadas casi seguramente. El Teorema 1 da el criterio de estabilidad local de esa
ecuación, bajo la estabilidad rápida local. El resultado es **local** y **condicional**: cada
hipótesis lleva nombre, y lo que no cierra queda listado en el Apéndice K.12 y en el Apéndice N.
K.4, el sistema a dos escalas, se lee primero, porque K.1–K.3 lo usan.

En la locomoción de Lewin (§2.1) la conducta $b$ mueve a $p$ dentro de un espacio vital de forma
fija. Acá se mueve la regla, $\theta=(W_q,W_k,W_v)$. Sin *weight decay*, la sorpresa reescribe cómo
el jugador consulta y gatea, $W_q$ y $W_k$, y deja quieta la tabla de virtudes $W_v$ (Observación 5,
abajo). Las condiciones $C_i := W_k e_i$ cambian; lo que cada región devuelve, $V_i=W_ve_i$, no. Así
la regla **determina** la forma. En el autómata celular del Apéndice F, $C$ es la forma del
tablero. El juego lento no camina por el espacio vital: camina por las formas que ese espacio vital
puede tomar. Los seis destinos cualitativos de una órbita (vacío, atractor-fijo, ciclo,
complejidad-marginal, caos-acotado, escape; Apéndice E) valen también para $\theta_t$, y cuál se
alcanza está resuelto sólo en el caso lineal-cuadrático de la Proposición 9.

Una cadena proverbial ordena pensamiento → acción → comportamiento → hábito → carácter →
destino. Vale como andamio, no como cita: el pensamiento es la valencia $\alpha_i$, que
condiciona la acción $b$ a $T>0$ y la determina a $T\to0$ cuando el máximo es único (§2.1). La acción repetida sin cambiar la regla es el comportamiento, la órbita de la capa rápida. El comportamiento repetido reescribiendo la regla es el juego lento de esta
sección, y esa reescritura sostenida es el hábito. El hábito asentado en $\theta^*$, con
su tipo de estabilidad $(S_J,A)$, es el carácter. Y el carácter cae en uno de los seis
destinos de la Definición 6.

El último eslabón, sin embargo, no se hereda del carácter **individual**, y eso está demostrado: la
Proposición 9 exhibe dos jugadores impecables por separado —objetivo estrictamente
convexo, Nash miope único, sorpresa nula— cuyo juego acoplado igual escapa. Lo que decide el destino es el acoplamiento, $\beta_{\text{fast}}-\alpha_{\text{fast}}$, que sólo
aparece en el carácter **conjunto** $(S_J,A)$, no en el de ninguno de los dos por
separado: es el $B=f(P,E)$ de Lewin, leído en las reglas.

> **Aviso notacional.** Con subíndice $J$ ($S_J$, $J_{PP}$, $J_{EE}$…) los símbolos viven en el **espacio de reglas** $\Theta$; sin él ($S=V\cdot N$ de la Definición 2, $B$ de bivector), en el **espacio de estados** o en el trasfondo estático. $H$ es entropía (Apéndice C) o Hessiano congelado por bloques (Apéndice L). Diccionario completo: Apéndice A.

> **Alcance del Teorema 1.** El teorema pide sólo la estabilidad rápida local en el estacionario
> considerado. El puente al iterado lento pide más. Por la vía importada (Hecho 5), las cuatro
> hipótesis del puente, que la atención *softmax* real con la recursión aditiva de la Definición 1 no
> satisface en general: en el campo **libre** la estabilidad rápida global es falsa en un entorno
> abierto de virtudes centradas (Observaciones 7 y 8). Por la vía propia a pasos constantes
> (Apéndice K.14), en horizonte finito, la estabilidad rápida local, uniforme a lo largo de la
> trayectoria y con los iterados dentro de la bola donde vale. Las instancias que la satisfacen, con
> qué grado y bajo qué condición cada una, están en el Apéndice K.10; el estado de cada hipótesis, en
> el Apéndice K.13.
>
> **Una obstrucción previa a las hipótesis del puente: la dirección neutra.** La conducta depende de
> $(W_q,W_k)$ sólo a través de $W_q^\top W_k$. El generador de esa redundancia cae en el núcleo del
> Jacobiano lento en **todo** equilibrio no trivial del campo sin regularizar, así que ahí
> $0\in\mathrm{spec}(J)$ y la hipótesis $\kappa_0>0$ del Teorema 1(i) **no es satisfacible tal
> cual** (⊢ el núcleo, instancia escalar; Apéndice O). En la instancia escalar, con el estado rápido
> **fijo** y fuera del equilibrio rápido, el *weight decay* quita ese cero de escala (K.4, la rebanada
> balanceada) y parte el cuadro en dos: en el origen $J=\mu I$; en el equilibrio no trivial $u^*$
> queda una silla, la frontera de la cuenca (Apéndice O, fila del Teorema 1). Sobre los puntos fijos
> de $F$ con $W_v$ inyectiva, con el *weight decay* sobre $(W_q,W_k)$ y $W_v$ fija, el único
> estacionario es la regla nula, un Nash miope estricto con $J=\mu I$ en cualquier dimensión
> (mecanizado, Apéndice O); su estabilidad rápida pide canales de valor cruzados de signos opuestos
> (K.6). A $d\ge2$ el *weight decay* no basta, porque queda el cero del gauge de rotación (Proposición 23(iii)), y
> lo que lo quita es parametrizar por $\overline W=W_q^\top W_k$. Es independiente del congelamiento de
> K.1: aquél vacía el cruce de Hopf sobre $F$; éste, la hiperbolicidad del campo lento sin
> regularizar, incluso en la instancia escalar reducida.

<!-- id: e7bedece-25c1-477d-af1c-c6d3f7a69a99 -->
### K.4 El sistema a dos escalas

<!-- id: 3586c6d5-f2eb-41d6-a692-d54c464b5b0c -->
> **Definición 7 (juego lento de reglas).** Sea $x \in \mathbb{R}^n$ el estado rápido
> conjunto —los estados de ambos jugadores y sus copias lentas, $x = (p, p', E, E')$— y sea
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
reaparece en la Proposición 6(iii) (Apéndice K.6).

<!-- id: d0a88d1b-5c52-4c70-b577-fc86a567357f -->
> **Observación 5 ($W_v$ no aprende de $\mathcal{F}$).** En la instancia de atención,
> $Z_X$ no contiene $W_v^X$; por lo tanto $\nabla_{W_v^X}\mathcal{F}_X = 0$ y el flujo
> lento de $\mathcal F$ deja $W_v$ intacto; con *weight decay* sobre $\theta_X$, la penalización
> sola lo lleva hacia cero. Por eso la regla nula de la Proposición 23 penaliza sólo $(W_q,W_k)$:
> con $W_v=0$ no queda canal de valor, y la capa rápida tiene un autovalor $1$ (K.6). La sorpresa reescribe cómo el jugador consulta y gatea
> ($W_q, W_k$), no lo que devuelve ($W_v$). Mover $W_v$ exige otro objetivo (p. ej. un
> error de predicción completo); queda declarado.
> *(Verificación: Apéndice G.7.)* $\square$

<!-- id: e5ffe6cd-34ae-4816-ae10-96d581d88ff8 -->
> **Observación 17 (dos canales independientes de acoplamiento).** $b=\sum_i w_iV_i$
> acopla por **dos** canales estructuralmente independientes: el enrutamiento —los pesos
> $w_i$, vía $W_q,W_k,T$— y el paso de valor —$V_i=W_ve_i$, vía $W_v$—. Si $W_v=0$,
> $b\equiv0$ para cualquier enrutamiento: el canal de enrutamiento no puede compensar la
> pérdida del canal de valor. Si los pesos son uniformes ($T\to\infty$ o $W_k\to0$,
> idealizado), el canal de valor se preserva exactamente, sólo reescalado por $1/R$: el
> canal de enrutamiento se apaga sin apagar el de valor. Ninguno de los dos canales puede
> sustituir al otro.
> *(Verificación mecánica: Apéndice O.)* $\square$

<!-- id: e3b30f34-da5e-4bfd-bcf8-5529f4fd118b -->
> **Observación 18 (el espectro de la auto-destilación).** Sea $\beta\in(0,1]$ la tasa de
> la media móvil de la copia lenta, $p'_{t+1}=(1-\beta)p'_t+\beta p_t$ —la actualización de §2.2,
> con $\beta:=\beta_P$—. Entonces el bloque de auto-destilación
> $(p,p')$, con la conducta apagada, se diagonaliza exactamente: la **diferencia**
> $d_t:=p_t-p'_t$ cumple $d_{t+1}=\bigl(1-(\lambda'+\beta)\bigr)d_t$, y la combinación
> $\beta p_t+\lambda' p'_t$ se **conserva**. Su espectro es, por lo tanto,
> $$\{\,1,\;1-(\lambda'+\beta)\,\}.$$
> Tres consecuencias. Primera: $\lambda'$ **sí** es un hecho espectral —determina un
> espectro propio—, aunque siga sin probarse identidad alguna con el $\lambda$ de la
> Definición 5. Segunda: leídos como multiplicadores —el eje de continuación, no el de
> meta—, la dirección de **consenso** tiene autovalor exactamente $1$: es el filo $|\lambda|=1$
> con una recta de puntos fijos, el caso «filo, sin punto fijo único» del Corolario 1 —mover
> juntos al jugador y a su copia lenta no cuesta nada—. Tercera: la tricotomía del eje es $0<\lambda'+\beta<2$ contrae hacia el consenso,
> $\lambda'+\beta=2$ da autovalor $-1$ (período 2), y $\lambda'+\beta>2$ separa. (El barrido
> del Apéndice J **no** recorre este $\lambda'$: barre la ganancia de transmisión
> $\lambda_{\mathrm{cult}}$ del instrumento, y la frontera que cruza es $R_0=1$, §4.6.)
> *(Verificación mecánica: Apéndice O.)* $\square$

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
> $F(\cdot;\theta)$ con $\rho\big(D_xF(x^*(\theta);\theta)\big) < 1$ en todo $U$. Si $F$ conserva
> funcionales lineales que no dependen de $\theta$ —las hojas de $\ker W_v^\top$ (K.1)—, $x^*$ se
> toma dentro de una hoja fija y $\rho$ es el de $D_xF$ restringido a su tangente. Es todo lo que el
> Lema 2 y el Teorema 1 consumen. La estabilidad rápida global alrededor de $\theta^*$ implica la estabilidad rápida local (función
> implícita), y no al revés: la estabilidad rápida local admite otros equilibrios lejos de la rama, que es
> exactamente la situación medida en la rama saciada de dos jugadores (K.13), y basta con
> exhibir **un** equilibrio con $\rho<1$ y su cuenca (el cierre local del cuarto aviso).

Cuatro avisos sobre la estabilidad rápida. Primero: la Proposición 4 es su certificado **local** —si
$|\lambda| < 1$ para todo autovalor de $D_xF$, entonces $\mathrm{Re}\,\lambda - 1 < 0$ y
tanto el mapa como la ecuación diferencial contraen localmente—. La globalidad es una hipótesis más fuerte, exigida por el Hecho 5, no un corolario. Segundo: mapa y ecuación diferencial
comparten los equilibrios pero no, en general, la globalidad; la estabilidad rápida se enuncia para la ecuación diferencial
porque es lo que consume el teorema importado. Tercero: en el ejemplo de la Proposición 9,
la estabilidad rápida es teorema (el mapa es afín y la Proposición 3 la da entera). **Cuarto — el aviso del mapa acoplado, del que depende
todo lo que sigue:** la estabilidad rápida se enuncia sobre $F$, el mapa acoplado de
*dos* jugadores más sus copias lentas (Definición 7, $x=(p,p',E,E')$ arriba). Ninguna
clausura de este apéndice —ni el núcleo linealizado (Apéndice K.2), ni el cableado
amortiguado (Apéndice K.3), ni la rama saciada (Observación 10/11/19, Apéndice
K.13)— analiza ese mapa. Todas analizan el subsistema de un solo jugador con el entorno **congelado**: la recursión de la Definición 1. Esa recursión ni siquiera es una instancia particular de $F$, porque la Definición 1 no tiene segundo jugador que congelar. Hay tres excepciones, todas con las
copias lentas congeladas. La Proposición 25 (K.13) analiza el par $(p,E)$ entero, con canal lineal y
acoplamiento recíproco, y da **convergencia** global sin unicidad con los dos lazos disipativos. Las
otras dos son las vías de abajo: *small-gain* y el certificado monótono y cocoercivo. El cierre del mapa acoplado real **con las
copias vivas** sigue **abierto**. Un argumento *small-gain* sobre las sensibilidades cruzadas
$\|D_Eb^P\|,\|D_pb^E\|$ cierra el par, con su alcance exacto. Si cada jugador amortigua su propia desviación más la ganancia que recibe del otro,
$$|1-\lambda'| + \eta\big(\|D_pb^P\| + \|D_Eb^P\|\big) < 1, \qquad
|1-\mu'| + \eta\big(\|D_pb^E\| + \|D_Eb^E\|\big) < 1,$$
entonces el par $(p,E)$ contrae en norma del máximo y tiene exactamente un punto fijo
conjunto, y toda órbita **discreta**, desde cualquier estado inicial, converge a él
geométricamente,
$$d_\infty(x_k,x^*)\,\le\,q^k\,d_\infty(x_0,x^*),\qquad
q:=\max\{\,|1-\lambda'|+\eta(\|D_pb^P\|+\|D_Eb^P\|),\ 
|1-\mu'|+\eta(\|D_pb^E\|+\|D_Eb^E\|)\,\}<1 .$$
*(Mecanizadas la contracción, la unicidad y la iteración que da la convergencia global: Apéndice O,
Definición 7.)*

Esa vía cierra las tres cláusulas sobre el par. La contracción es **global** en $\mathbb R^2$, así que Banach da la
**existencia** del punto fijo y no sólo su unicidad. Y la misma cota da la estabilidad del **flujo**: con $V:=d_\infty(x,x^*)$, todo paso de Euler de $\dot x=F(x)-x$ cumple
$V\bigl(x+h(F(x)-x)\bigr)\le\bigl(1-h(1-q)\bigr)V(x)$ para $h\in[0,1]$, que es la cota de Dini $D^+V\le-(1-q)V$. Esa cota es la norma logarítmica $\mu_\infty(D_xF-I)\le q-1$ (Dahlquist, 1958;
Lozinskii, 1958), la versión en norma del máximo de lo que el Apéndice B llama reactividad, que allí es la norma logarítmica euclídea. Las dos están mecanizadas. El paso de la cota de Dini a
$V(x(t))\le e^{-(1-q)t}V(x(0))$ es el lema de comparación, clásico y sin mecanizar. Lo que la vía no cierra son
dos cosas.

*Primero, el objeto.* Este par es más chico que $F$: dos jugadores **escalares** con las
copias lentas $p',E'$ **congeladas** —dos de las cuatro componentes de $x=(p,p',E,E')$—. Más
abajo se muestra que en la norma del máximo la extensión a las cuatro **no** se consigue,
porque las filas de la copia lenta son combinaciones convexas y suman 1. Éste es el único límite que sí es
de la norma.

*Segundo, el alcance.* La condición *small-gain* es suficiente y no necesaria, y
la instancia *softmax* saciada la **viola**. A la mitad de su umbral, el Jacobiano conjunto es
Schur-estable y contrae en norma **euclídea** en 24 de 24 instancias. Cumple la desigualdad por bloques en 4 de 24. La ganancia cruzada supera al margen propio $\eta\lambda_{\min}(H_P)$ en 20 de 24, y la ganancia propia
$1-\eta\lambda_{\min}(H_P)$ va de $0.58$ a $0.99$ (Apéndice O). En norma euclídea la misma conclusión
—existencia, unicidad, invariancia y Lyapunov de la ecuación diferencial— sale con una hipótesis que la instancia
sí cumple, puesta sobre el pseudo-gradiente $G$ del par y sin derivadas. Si en una bola alrededor de un equilibrio calculado $\hat x$ vale
$$\langle G x-G y,\,x-y\rangle\ \ge\ m_G\|x-y\|^2\quad\text{y}\quad
\langle G x-G y,\,x-y\rangle\ \ge\ \varsigma\|G x-G y\|^2$$
—monótono con la constante $m_G$ de la Observación 25, aquí en la bola, y cocoercivo con constante $\varsigma$—, entonces para $\eta<2\varsigma$ el paso $x-\eta G(x)$ contrae con
factor $1-2\eta m_G+\eta^2m_G/\varsigma$. Es un factor de **un paso**, en norma: el objeto del lazo de un paso de la Observación 25. Con $c$ la raíz de ese factor y $r$ el radio de la bola, si el residuo cumple $\|F\hat x-\hat x\|\le(1-c)r$ la bola es
invariante y el punto fijo **existe** y es único en ella (Banach sobre bola con certificado). El equilibrio es $1/m_G$-Lipschitz en el parámetro (la mitad rápida de la Lipschitz global de los campos). Y $V=\|x-x^*\|^2$ decae a tasa $2m_G$ a lo largo de la ecuación diferencial, la norma en la que
el certificado de Lyapunov sí aplica. La constante $\varsigma$ no se mide: se **acota** desde el
Jacobiano, $\varsigma\ge1/(\sqrt L+r_A/\sqrt{m_G})^2$ con $L$ la parte simétrica y $r_A$ la
antisimétrica (Baillon–Haddad perturbado). En las 24 instancias, $r_A<1\,\%$ de $L$. La cota da $\varsigma\ge0{,}93/L$, y el valor exacto coincide con $1/L$ a $2\times10^{-4}$, de modo que el umbral $\eta_0$ de K.13 es $2/L$. Ese $r_A$ es un efecto de
unidades: en las unidades $\mathcal P^{1/2}$ de la Proposición 25 es exactamente cero, y el umbral
es $\eta_0=2/\lambda_{\max}(\mathcal P^{1/2}H\mathcal P^{1/2})$ sin aproximación. La copia lenta en movimiento
tampoco desestabiliza la instancia: en esas unidades los bloques son simétricos, y el teorema de
bloques simétricos de K.13 se le aplica.

**La estabilidad rápida local del par —existencia, unicidad y estabilidad en una bola alrededor
del equilibrio observado— es teorema bajo las dos constantes $m_G$ y $\varsigma$ de la bola. En las 24 instancias esas constantes están certificadas por un cálculo, no por muestreo** (Apéndice O).
La **unicidad** global es falsa: el Apéndice K.13 muestra multiestabilidad en la rama saciada de
dos jugadores.

**Y la desigualdad *small-gain*, donde vale, paga más de lo que se le pidió.** El Hecho 5 no exige sólo la estabilidad rápida:
exige además la **Lipschitz global de los campos** y la **acotación casi segura**,
$\sup_k(\|x_k\|+\|\theta_k\|)<\infty$. Sobre la mitad rápida, las tres salen de la misma
condición y sin hipótesis nueva:

- **la estabilidad rápida** por la iteración de arriba;
- **la Lipschitz global de los campos**, para el campo rápido, porque las constantes $\|D_pb^P\|,\|D_Eb^P\|,\dots$ que
  la condición *small-gain* usa **son** las constantes de Lipschitz globales que la Lipschitz global de los campos pide:
  suponerla es concederla;
- **la acotación casi segura**, porque una contracción **acota gratis**: como $q^k\le1$, la órbita nunca se aleja
  del punto fijo más que su distancia inicial, $d_\infty(x_k,x^*)\le d_\infty(x_0,x^*)$
  para todo $k$. No hace falta converger para estar acotado — basta no alejarse
  (`orbit_bounded_by_initial_distance`, `coupled_orbit_bounded`).

**¿Alcanza con subir la temperatura?** El régimen amortiguado
del Apéndice K.3 cierra la estabilidad rápida de **un** jugador bajo un umbral de temperatura. Y lo que ese umbral prueba —$\|(1/T)\mathrm{Cov}_w(V,C)W_q\|_{op}\le1$— **es** una cota sobre $\|D_pb\|$
por la identidad de fluctuación-disipación del Apéndice C, o sea sobre una de las cantidades
que *small-gain* necesita acotadas. Si las cuatro
sensibilidades estuvieran bajo $C/T$, bastaría $T>2\eta C/\min(\lambda',\mu')$
(mecanizado, Apéndice O).

**La respuesta es no.** Las
sensibilidades **cruzadas** —que son las que cargan todo el contenido de *small-gain*— no decaen a cero con $T$. Se descomponen (Observación 17) en un canal de **enrutamiento**, que sí se apaga, y un canal de **valor** con piso $c_V=\|W_v\|$ independiente de la temperatura. El enrutamiento decae como $1/T$: la cota mecanizada detrás de ese umbral acota el **cuadrado** de la norma por $K_{\mathrm r}^2/T^2$, con $K_{\mathrm r}:=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$, así que la norma queda bajo $K_{\mathrm r}/T$. Con
el piso de valor, ningún $C$ satisface $\|D_Eb^P\|\le C/T$, de modo que la hipótesis de la composición
es insatisfacible justamente cuando el acoplamiento es no trivial. La forma separada,
$\|D_Eb^P\| \le K_{\mathrm r}/T + c_V$, es una hipótesis: la identidad de fluctuación-disipación
mecanizada es la de $D_pb$, no la cruzada (abajo). Bajo ella, la región *small-gain* es no vacía **si y sólo si**
$$|1-\lambda'| + \eta\,c_V < 1,$$
el **criterio del canal de valor** (`value_channel_iff_smallgain_reachable`, que sólo usa que el
término de enrutamiento se anula); si falla,
**ninguna** temperatura satisface *small-gain* en esta forma (`temperature_cannot_rescue`). **La temperatura
apaga el canal que enruta, no el que transporta valor**: el peso queda en $\|W_v\|$, como
en el Apéndice K.13, y el criterio no depende de $T$.

**Sin rigidez de identidad, la forma separada no alcanza.** La desigualdad de arriba separa la
rigidez de la sensibilidad propia, $|1-\lambda'|+\eta\|D_pb^P\|$, por la desigualdad triangular. Con
$\lambda'=0$ pide $\eta(\|D_pb^P\|+\|D_Eb^P\|)<0$, imposible para paso y sensibilidades no negativas
salvo acoplamiento exactamente nulo, a cualquier temperatura
(`no_damping_forces_zero_coupling`). Con $0\le\lambda'\le1$, lo que pide es
$$\eta\,\big(\|D_pb^P\|+\|D_Eb^P\|\big) \,<\, \lambda' ,$$
o sea **paso por sensibilidad menor que rigidez de identidad**
(`small_gain_needs_damping_above_gain`). La temperatura entra por el lado izquierdo,
achicando las sensibilidades; $\lambda'$ entra por el derecho y no se compensa con ella.

Es un límite de esa forma, no de la vía. La forma por bloques,
$\|(1-\lambda')I+\eta D_pb^P\|+\eta\|D_Eb^P\|<1$ para cada jugador, también hace contraer el
linealizado del par en norma del máximo. Un campo propio disipativo puede cumplirla con
$\lambda'=0$: la instancia saciada, que no tiene $\lambda'$, la cumple en 4 de 24 (arriba).

*Lectura.* $\lambda'$ es la rigidez de la **identidad** (§2.2). En la forma separada no se puede a la
vez dar pasos grandes en el estado y tener una identidad floja, y la desigualdad da el cambio exacto
entre una y otra.

La Observación 7 lo confirma por otro camino. Allí la estabilidad rápida se resuelve por completo para $R=2$
y falla por el **signo** de la realimentación ($V_+>V_-$) o porque el punto fijo no existe, no por falta de
amortiguación. En la rama $V_+<V_-$ donde el punto fijo existe, $|V_++V_-|<|V_+-V_-|$, la Observación 7 da estabilidad con
$\lambda'=0$ (global para la ecuación diferencial y para el mapa con $\eta L<2$), es decir sin amortiguación ninguna. De modo que $\lambda'>0$ **no** es
necesario para la estabilidad rápida; lo es sólo para la forma separada de *small-gain*.

Las dos condiciones suficientes son por lo tanto distintas y **ninguna contiene a la
otra**: el criterio de signo mira la dirección de la realimentación propia y no la magnitud del acoplamiento. La forma separada de *small-gain* mira sólo magnitudes. La rama
estable de la Observación 7 es un caso donde la estabilidad rápida vale y la forma separada no lo ve. Y el régimen amortiguado de dos jugadores es un caso que el criterio de signo, escrito para un jugador
sobre la recta, no alcanza.

En la forma separada, la auto-destilación pone el único término del lado derecho. Fuera de ella, un
lazo consulta–valor disipativo cumple el mismo papel. Con $W_q$ invertible y regiones admisibles, la
Proposición 24 da estabilidad global de un jugador en la recursión, con el paso bajo su umbral. En
tiempo continuo la da también con la copia lenta, para todo $\lambda'\ge0$.

De las cuatro hipótesis del Hecho 5 quedan entonces, sobre este mapa, las **mitades lentas**
de la Lipschitz global de los campos y la acotación casi segura, y **los pasos decrecientes**. Las mitades lentas hablan de $\theta$, sobre el cual la condición *small-gain* no dice nada. Los pasos decrecientes son una decisión de diseño del *schedule* y no un hecho del sistema.
Sobre las dos mitades lentas la respuesta es, en los dos casos, **negativa tal como están
enunciadas**: en su forma global son falsas, y por la misma estructura. Lo que queda abierto
es más chico: sus versiones restringidas a lo que la dinámica alcanza (abajo) y la hipótesis
del *schedule*.

**Empezando por la acotación casi segura.** La mitad lenta de
**la acotación casi segura** es falsa para la energía libre de la Definición 7 tal como está escrita, sin
regularizador. Escalar la regla, $W_q\mapsto cW_q$, escala todas las valencias; un solo
término de la partición ya da $Z(c)\ge e^{c\alpha_1/T}$, de donde
$$\mathcal F(c)\;\le\;-\,\frac{c\,\alpha_1}{T}\;\xrightarrow[c\to\infty]{}\;-\infty$$
siempre que alguna valencia sea positiva. La energía **no está acotada por abajo** a lo largo
del rayo de escala: no existe argumento de coercividad para la acotación casi segura, y a lo largo de ese rayo el
descenso no se detiene. Que los **iterados** diverjan es otra afirmación, y en la instancia
escalar está demostrada: con el estado fijo, el paso de Euler de las reglas cumple
$q_{n+1}k_{n+1}\ge q_nk_n\,(1+\eta_s\tanh q_nk_n)^2$. El desbalance $q-k$ sólo suma, así que
$|u|=|qk|$ crece sin cota desde todo $\theta_0$ fuera de los ejes y con cualquier paso (el signo
negativo es el mismo caso por $k\mapsto-k$). Y $\|\theta\|^2\ge2|u|$ crece con él (mecanizado, Apéndice O). Para el juego acoplado general no está
probado.

En el vocabulario del marco: **si el entorno es en promedio atractivo, el objetivo no tiene
piso —su energía se va a $-\infty$ a lo largo del rayo de escala— y las reglas divergen,
afilando la atención sin límite** (mecanizado, Apéndice O; la divergencia, en la instancia escalar).
Por eso, sin regularizador, la acotación sólo es teorema en el caso lineal-cuadrático: ahí la
energía es cuadrática y tiene mínimo. Con *weight decay* por encima de un umbral también lo es (abajo).

**Qué rompe exactamente, y qué no.** El Teorema 1 es un enunciado sobre la **ecuación lenta** y
sólo necesita la estabilidad rápida, vía el Lema 2; sigue siendo cierto. Lo que necesita la acotación casi segura es el **Hecho 5**,
la reducción del algoritmo discreto a esa ecuación diferencial. Sin la acotación casi segura, la ecuación lenta **no es el límite del
algoritmo real**: el Teorema 1 no se vuelve falso, deja de hablar del sistema que se corre.

**Y la reparación que todo el mundo ya aplica repara, pero sólo por encima de un umbral.**
Agréguese un término cuadrático $\tfrac{\mu}{2}\|\theta\|^2$ —*weight decay*—. A lo largo del
rayo de **un** factor, $W_q\mapsto cW_q$, la valencia es de grado uno y la penalización de grado
dos, y el cuadrático le gana al lineal para todo $\mu>0$:
$$\mathcal F^\mu(c)\;\ge\;\frac{\mu}{2}c^2-\frac{c\,\alpha_{\max}}{T}-\ln R
\;\xrightarrow[c\to\infty]{}\;+\infty$$
(`regularized_energy_coercive`, mecanizado con $R=2$). Pero las reglas se aprenden juntas, y a lo largo del rayo
**conjunto** $\theta\mapsto s\theta$ la valencia es bilineal: de grado dos, el mismo que la
penalización —el caso $k=m=2$ de la ley del grado, Proposición 23(v)—. Entre grados iguales
decide el coeficiente. Con $\alpha_j\le\|p\|R_E\|\theta\|^2/2$ —Cauchy–Schwarz y
$\|W_q\|\|W_k\|\le\|\theta\|^2/2$, con $R_E$ una cota de las regiones—,
$$\mathcal F^\mu(\theta)\;\ge\;\Bigl(\mu-\frac{\|p\|R_E}{T}\Bigr)\frac{\|\theta\|^2}{2}-\ln R ,$$
así que con $\mu>\|p\|R_E/T$ la energía es coerciva y los conjuntos de subnivel del objetivo
**propio** son acotados. Por debajo, la cota se alcanza —alineando $W_qp$ con $W_ke_j$— y la
energía regularizada **tampoco tiene piso**: en la instancia escalar, sobre $q=k$, es
$-\ln(2\cosh u)+\mu u$, que se va a $-\infty$ para todo $\mu<1$ (mecanizado, Apéndice O).

Ese mismo umbral gobierna los iterados. El juego no desciende ninguna función única —cada
jugador baja la suya mientras el estado del otro se mueve—, pero una cuenta de una línea basta.
El gradiente de $\ln Z$ en las reglas es
$\bigl(\tfrac1TW_k\langle e\rangle_wp^\top,\ \tfrac1TW_qp\,\langle e\rangle_w^\top\bigr)$
(Apéndice K.1), de norma a lo sumo $\|\theta_X\|\,R_E\|p\|/T$, así que el paso lento
$\theta_{k+1}=(1-\eta_s\mu)\theta_k+\eta_s\nabla\ln Z$ cumple, para $\eta_s\mu\le1$,
$$\|\theta_{k+1}\|\;\le\;\Bigl(1-\eta_s\bigl(\mu-\|p_k\|R_E/T\bigr)\Bigr)\,\|\theta_k\|$$
(mecanizada en la instancia escalar, donde $\|p\|R_E/T=1$). Con
$\mu>\sup_k\|p_k\|R_E/T$ —la mitad rápida ya acota el estado y las regiones— los iterados
lentos quedan acotados, y de hecho tienden al origen. Y como un estacionario es un punto fijo del
paso, por encima del umbral el único estacionario es $\theta=0$: los no triviales sólo pueden
vivir por debajo. En la instancia escalar viven ahí —$u^*=\mathrm{artanh}(\mu)$, que existe
syss $\mu<1$— y los iterados **no** quedan acotados desde cualquier arranque. El paso cumple
$u_{n+1}\ge u_n\bigl(1+\eta_s(\tanh u_n-\mu)\bigr)^2$, así que desde fuera de la cuenca
$|u|<\mathrm{artanh}(\mu)$ el score crece sin cota con cualquier paso $\eta_s\mu\le1$
(mecanizado). Lo que queda abierto por debajo del umbral, para el juego acoplado general, es
dónde está la frontera de la cuenca y si los iterados que arrancan dentro se quedan (Apéndice
K.14). Las tres lecturas —piso, iterados,
equilibrios— cambian en el mismo $\mu$ porque las tres comparan la penalización con la valencia
en el mismo grado.

El *weight decay* por encima del umbral es, entonces, **la condición que hace legítima la
reducción a dos escalas**: sin él no hay piso ni ecuación lenta que aproximar. El precio: por encima del umbral los iterados van a la regla nula —donde
la capa rápida es estable sólo con canales de valor cruzados de signos opuestos (K.6, «La regla nula»)—. Las reglas que atienden —los equilibrios no triviales— viven por debajo, donde el piso falta y la
acotación depende de la cuenca. La parametrización por el invariante de gauge lo evita:
aprendiendo $\overline W=W_q^\top W_k$ con $\tfrac\mu2\|\overline W\,\|_F^2$ la valencia es de grado uno y la
penalización de grado dos ($k=1$, $m=2$). Y el piso vale para todo $\mu>0$: es la cuenta del rayo de un factor, ahora sobre el objeto que la conducta ve.

**Y sobre la otra mitad lenta la respuesta también es negativa, por la misma estructura.** La mitad lenta de **la Lipschitz global de los campos** —Lipschitz global del campo lento— es **falsa**, no un hueco abierto. Las valencias $\alpha_i=p^\top W_q^\top W_k e_i$ son **bilineales** en las reglas: como función de $\overline W:=W_q^\top W_k$ la energía es un *log-sum-exp* de Hessiano acotado. Pero $\theta\mapsto \overline W$ es **cuadrático**, de modo que el gradiente crece linealmente y su Jacobiano cuadráticamente. En la instancia escalar $R=2$, $c=(+1,-1)$, $T=1$ el campo lento es exactamente $g(q,k)=k\tanh(qk)$ y sobre el rayo $\theta_n=(u/n,n)$ el numerador crece como $n$ mientras la distancia cae como $1/n$: el cociente de Lipschitz crece como $n^2$.

Es el **mismo rayo de escala** que refuta la mitad lenta de la acotación casi segura, visto en la derivada en vez de en el valor. Pero la reparación **no se hereda**: el *weight decay* le resta $\mu q$ al campo, que es un término globalmente Lipschitz. Una perturbación Lipschitz no puede reparar lo que no lo es. Las dos mitades lentas fallan por la misma estructura y sólo una se arregla con lo mismo.

Lo que sobrevive reemplaza a la Lipschitz global de los campos: el campo **sí** es Lipschitz en toda caja, con constante explícita $M+KL_mQ+K^2L_m$ en la caja $|q|\le Q$, $|k|\le K$. Ahí $M$ y $L_m$ son la cota y la constante de Lipschitz de la función de mezcla ($M=L_m=1$ para $\tanh$). **Con *weight decay*** la brecha es entonces exactamente global-contra-local, no una falla de regularidad, de modo que la versión del Hecho 5 que este mapa puede usar es la que pide **Lipschitz local más iterados acotados**. Los iterados acotados los da el *weight decay* por encima del umbral de arriba. Por debajo fallan fuera de la cuenca (instancia escalar). Dentro, en horizonte finito, el *tracking* los mantiene en un tubo alrededor de la trayectoria, si los iterados rápidos quedan en la bola de la estabilidad rápida local y la cota del teorema cabe en el tubo (Apéndice K.14). Todo esto está mecanizado (Apéndice O). El teorema de dos escalas bajo esa hipótesis es el tercero de K.14: compone Borkar y Benaïm en prosa, sin mecanizar, y por debajo del umbral es condicional a la permanencia en la cuenca.

*Alcance.* El contraejemplo es válido pero **no es alcanzable por la dinámica**. El paso lento conserva —de hecho **contrae**— el desbalance $q^2-k^2$: un paso de Euler lo multiplica por $(1-\eta_s^2\tanh^2(qk))$ exactamente. Ese factor tiene módulo $\le1$ mientras $\eta_s^2\tanh^2(qk)\le2$, que es la condición bajo la cual el paso no agranda el desbalance. Y $|\tanh|\le1$ y $\eta_s^2\le2$ la garantizan. Y el rayo $(u/n,n)$ que rompe la constante de Lipschitz **sale de toda banda** $|q^2-k^2|\le c_{qk}$, porque a lo largo de él el desbalance diverge. Juntas, las dos cosas dicen que desde cualquier inicialización la trayectoria queda confinada a una banda, y que la banda corta sólo un tramo **acotado** del rayo: sobre ese rayo, el cociente de Lipschitz de lo alcanzable no diverge. Y ese invariante es arte previo: es el caso escalar de $QQ^\top-KK^\top$, cuya conservación en atención está demostrada, y demostrada completa, por Marcotte, Gribonval y Peyré (2025).

**Y la redundancia paga algo, no sólo cuesta.** Como la conducta ve únicamente el producto $u=W_q^\top W_k$, la pregunta natural es cuál es la dinámica **del observable**. Existe, y es autónoma, sobre la rebanada balanceada $W_qW_q^\top=W_kW_k^\top$. Esa rebanada no es una hipótesis: con *weight decay* el desbalance $\Delta_{qk}$ cumple $\dot \Delta_{qk}=-2\mu \Delta_{qk}$ (identidad algebraica, ⊢), así que decae a tasa $2\mu$ y el flujo **se fija el gauge de escala solo**. El de rotación $(W_q,W_k)\mapsto(OW_q,OW_k)$ deja $\Delta_{qk}=0$ invariante y sobrevive a $d\ge2$ (Proposición 23(iii)). También está mecanizado que a lo largo de toda solución $\Delta_{qk}(t)=\Delta_{qk}(0)e^{-2\mu t}$.

Desbalance nulo es $|q|=|k|$, o sea **dos** ramas invariantes: en $q=k$ vale la ley de abajo y en $q=-k$ vale $\dot u=-2u(\tanh u+\mu)$, con umbral en $-\mathrm{artanh}(\mu)$ —la misma cuenca $|u|<\mathrm{artanh}(\mu)$, por simetría—. En la instancia escalar la ley reducida es
$$\dot u \;=\; 2u\,(\tanh u-\mu).$$
Con $\mu=0$ el lado derecho es $\ge0$ **siempre**: el juego lento empuja el score hacia arriba para siempre. Es la mitad lenta de la acotación casi segura fallando, vista ahora como un signo en **una** variable. Con $\mu>0$ el signo cambia exactamente donde $\tanh u=\mu$, y ese punto es único: **$u^*=\mathrm{artanh}(\mu)$**. Debajo de $u^*$ el score vuelve a cero; encima, escapa —y el escape no pide la rebanada: es la desigualdad del paso discreto de arriba, que el desbalance sólo refuerza—.

Y conviene ponerla al lado de la
logística del Apéndice J, porque es **la misma forma normal con los papeles invertidos**. Allí $\dot u=u\,(g\lambda_{\mathrm{cult}}(1-u)-\mu_{\mathrm{cult}})$, con un término de crecimiento **decreciente** en $u$ —autolimitado—, y el intercambio de estabilidad deja el equilibrio no trivial **estable**. Acá el término de crecimiento es $2\tanh u$, **creciente** —autorreforzante—, y el mismo intercambio deja el no trivial **inestable**. Un sistema se asienta y el otro escapa por la monotonía de un solo término. La misma inversión aparece en K.13: el umbral $T_c=\sigma_{\min}(C)$ rompe la simetría **por encima** de $T_c$, es decir en el borde espectral **inferior** y al **calentar**. Curie–Weiss y las familias tipo Hopfield, en cambio, rompen al **enfriar**, en el borde superior fijado por $\lambda_{\max}$. Eso sugiere que la inversión no es una rareza de K.13 sino lo que distingue un acoplamiento autorreforzante de uno autolimitado. Leído así, el coeficiente de *weight decay* deja de ser higiene y pasa a ser **el radio de la cuenca**: cuánto puede crecer el score antes de que el entrenamiento deje de volver. Dentro de la cuenca la regla sigue jugando; fuera, escapa. Están ⊢ el signo a cada lado, la unicidad y la existencia, con la forma cerrada $u^*=\tfrac12\ln\frac{1+\mu}{1-\mu}$ para $\mu<1$, y la ausencia de no triviales para $\mu\ge1$ (instancia escalar, Apéndice O).

Lo que queda abierto: **que el campo sea Lipschitz sobre la banda** no está probado en su composición —pero su paso de una variable sí: $\sup_u|u\tanh'(u)|\le1$ está ⊢ (holgado: el valor real es $\approx0.45$; `band_slope_sup` de
`SlowFieldNotGloballyLipschitz.v`), y la banda es invariante bajo el paso (⊢). Lo que falta es la composición, y ahí el obstáculo es real: la banda $|q^2-k^2|\le c_{qk}$ **no es convexa** (diagonal $(t,t)$ y $(t,-t)$ están dentro, su punto medio $(t,0)$ fuera). Por eso el segmento recto sale de la banda y la vía del promedio de segmento no aplica: la composición pide cálculo a lo largo de la banda, no un segmento. Numéricamente la pendiente tiende a $1/T$. Esto pesa sólo donde los iterados no quedan en una caja: con *weight decay* por encima del umbral quedan, y basta la constante por cajas, que está ⊢. Por debajo del umbral, dentro de la cuenca, y sin *weight decay*, lo alcanzable es la banda, que no es acotada. Hasta que la composición cierre, «la falla de la Lipschitz global no toca al sistema que se corre» es la lectura que la evidencia sostiene, no un teorema (Apéndice O).

Qué mide la condición *small-gain* se identifica exactamente sobre la familia de claves del
puente autómata→atención (los vértices normalizados de $\{-1,+1\}^n$, Apéndice F.6). Ahí la *softmax* factoriza por coordenada, de modo que la media de
cada coordenada es un $\tanh$ de su propio campo. Luego **cualquier** transporte lineal
$V=MC$ da una **suma** de $\tanh$ —$b_1=\tfrac{m_1}{s}\tanh a_1+\tfrac{m_2}{s}\tanh a_2$—
sin que haya que suponerlo: la forma separable es lo que la estructura de producto obliga.
Y entonces la ganancia cruzada **es** el término fuera de la diagonal del transporte,
acotada por $|m_2|/s$. Con $m_2=0$ la constante cruzada no es chica sino **cero**: la conducta de una coordenada no depende en absoluto de la otra. Y el problema acoplado degenera en dos problemas de un jugador: la parte cruzada de la condición *small-gain* se anula, y queda la de cada jugador.
Todo su contenido vive, por lo tanto, en $m_2\neq0$, y lo que mide es **cuánta
off-diagonal de transporte tolera el par**. *(Alcance: es la familia de claves de cubo con
transporte **lineal**, $n=2$ coordenadas. Un transporte no lineal no tiene por qué dar una suma de $\tanh$. Y esta partición por coordenadas no se compone con el reparto $1/R$ en regiones: son dos instancias del mismo modelo, no una composición.)*

Para que eso sea la estabilidad rápida falta algo: las copias lentas $p',E'$ quedan congeladas —dos de las cuatro
componentes de $x$—. Descongelarlas no es cuestión de agrandar la matriz de ganancias:
la actualización de media móvil es una combinación convexa, de modo que su fila suma exactamente uno. Y la fila del propio jugador pasa a valer $|1-\lambda'|+|\lambda'|=1$ más el término de
conducta en cuanto $p'$ deja de ser constante. En norma del máximo lisa el argumento no es
difícil sino imposible, y ponderar las componentes tampoco lo salva: si toda fila suma uno
o más, no hay pesos positivos que den factor menor que uno. Es una obstrucción de la
**norma**, no del sistema: en norma euclídea la misma fila tiene norma cuadrada
$(1-\beta)^2+\beta^2<1$ para $0<\beta<1$, con $\beta$ la tasa de la copia. En el canal escalar la matriz
$\bigl(\begin{smallmatrix}a&b\\\beta&1-\beta\end{smallmatrix}\bigr)$ es Schur-estable para todo
$0<\beta\le1$ bajo el margen $|a|+|b|<1$ del retardo (mecanizado). En la instancia saciada,
linealizada, el sistema de cuatro componentes es estable en 144 de 144 corridas (K.13; medido y
local, no un teorema), aunque su norma contractiva necesita términos cruzados
estado↔copia, no un peso por bloque.

La razón es estructural. El bloque de auto-destilación es una matriz
**estocástica** —cada fila es una mezcla convexa—, luego tiene autovalor uno con autovector
constante: la dirección de **consenso** $p=p'$ es neutra. Sin término de conducta, el
conjunto de equilibrios de la auto-destilación no es un punto sino una **recta**, y la
unicidad que la estabilidad rápida pide falla de entrada; ninguna norma contrae sobre un continuo de puntos
fijos. Lo que rompe la degeneración es la conducta: con el término $\eta b$, un punto de la
diagonal es fijo si y sólo si $b$ se anula ahí. Así, la conducta **recorta** la recta
de consenso al conjunto de sus ceros. La unicidad del equilibrio bajo auto-destilación,
entonces, no se decide con argumentos de contracción sino contando ceros de $b$ —y sobre la
familia de claves-cubo ese cero es único—. El argumento es además escalar.

Cuándo la región *small-gain* es **no vacía** lo decide el
criterio del canal de valor (arriba). En el régimen de pesos uniformes, donde el criterio se
decide, $c_V$ se calcula sin diferenciar la *softmax*: ahí la conducta es
$b=(W_v/R)\sum_ie_i$, lineal en el entorno. Y el cálculo matiza el reescalado por $1/R$ de
la Observación 17, porque el descuento depende de **cómo** cambia el entorno. Si cambia
una sola región, la conducta se mueve $(W_v/R)\,d$ y el $1/R$ protege. Si el entorno se
desplaza **coherentemente** —todas las regiones a la vez—, se mueve $W_v d$ exactamente: el
promedio se cancela contra las $R$ regiones que se movieron y **no hay descuento alguno**.
Como $|W_v|$ se alcanza, la constante es óptima y el criterio queda
$$|1-\lambda'| + \eta\,|W_v| < 1.$$
Así, repartir el entorno en muchas regiones amortigua el cambio
**puntual**, no el **sistémico**. Un entorno que se desplaza entero atraviesa el canal de
valor a fuerza completa, con cualquier número de regiones y a cualquier temperatura.

La consecuencia para el juego lento es qué puede aprender un jugador. El criterio **del canal de valor** depende sólo de $W_v$. La Observación 5 prueba que el flujo lento, sin *weight decay*, deja $W_v$ intacto, porque $Z$ no lo contiene. Por **esta** vía —la condición *small-gain*, suficiente y no necesaria— la región
estable queda fijada en la inicialización. La rebanada $W_v$ constante por la que se
desplaza el flujo está entera dentro o entera fuera de ella. Pero la condición exacta no es
ésa. Con canal de valor lineal, $W_q$ invertible y regiones admisibles, la estabilidad rápida de un jugador la decide el signo del lazo
$W_{qv}=W_qW_v$ (Proposición 24). En el par recíproco la deciden los dos lazos (Proposición 25):
el factor $W_q$ **sí** lo reescribe el flujo lento. Lo que el aprendizaje de reglas no puede
mover es la mitad de valor del lazo; la mitad de consulta, sí, de modo que un jugador puede
entrar o salir del cono disipativo aprendiendo qué consulta. Mover también $W_v$ exige el otro
objetivo que la propia Observación 5 declara pendiente —el error de predicción completo—.

Instanciado, la conducta es lineal en $W_v$, $b=W_v\bar e$ con $\bar e:=\sum_iw_ie_i$ la región promedio ponderada. Y $\bar e$ no depende de $W_v$ —eso *es* la Observación 5—, de modo que el error
de predicción es exactamente cuadrático y su descenso, resoluble en forma cerrada. Su
gradiente, a diferencia del de la energía libre, se anula sólo cuando la conducta ya reproduce el objetivo. En el canal escalar el paso es afín y contrae hacia
$$W_v^\star=\frac{y}{\bar e},$$
el único paso de valor que reproduce exactamente el objetivo $y$. Aprender a predecir, por
lo tanto, **sí** mueve la estabilidad, pero no la garantiza. El $W_v$ aprendido cumple el
criterio del canal de valor si y sólo si
$$|1-\lambda'| + \eta\,\frac{|y|}{|\bar e|} < 1,$$
es decir **sólo si el objetivo es chico frente a la escala del entorno que se lee**. En el caso límite $y=0$ —predecir que no hay que moverse— el paso
de valor aprendido es nulo, y el criterio se cumple siempre que $0<\lambda'<2$. El análisis es del descenso
en $W_v$ con $y$ y $\bar e$ congelados: en el juego completo ambos se mueven, porque los
pesos dependen de $W_q,W_k$, que el flujo lento sí reescribe. Con $T$ finita el término de
enrutamiento sí depende de $W_q,W_k,T$ y sí se mueve, de modo que la invariancia es exacta
para el criterio del canal de valor y aproximada fuera de él. Queda
pendiente la identidad de fluctuación-disipación en la dirección **cruzada** fuera del
régimen uniforme: la mecanizada es $D_pb$, no $D_Eb$.

*Lectura.* Si el objetivo $y$ es el paso hacia un estado-meta $p_{\mathrm{meta}}$, $|y|$ es la
tensión de §2.1. Una meta lejana respecto de la señal ambiental enseña un paso de valor grande, y con
él el jugador pierde el certificado *small-gain* de su estabilidad rápida. La tensión es una
distancia, no la libertad-de-meta, que es una pendiente. Vale en el canal escalar, con $y$ y $\bar e$
congelados.

El único resultado que trata dos jugadores co-evolucionando sin congelar nada, la Proposición 9 (Apéndice K.9), sigue siendo la
excepción, y aun ahí sin los términos de la copia lenta que $F$ incluye.

**El umbral rápido-lento.** La estabilidad rápida es la puerta entre la conducta de un instante,
$b=(V\cdot N)/C$ (Definición 1), y el juego lento $\dot\theta=-\bar g(\theta)$, un objeto sobre
**trayectorias de reglas**. No mide *cuándo* una cantidad cruza un valor, como
$\gamma=1$/$|\lambda|=1$/$\Lambda=0$ (§4.4), sino si existe siquiera un lado estable del que
partir. Su versión **local** es todo lo que consumen el Lema 2 y el Teorema 1; la **global** la pide
el Hecho 5, y es falsa en instancias concretas de la atención *softmax* real (K.13).

<!-- id: 73652025-8216-4bfd-9cf7-0251504aa2e9 -->
> **Lema 2 (regularidad y sensibilidad del equilibrio).** Bajo la estabilidad rápida local en $\theta^*$ —con su
> entorno $U$ y su rama $x^*$—, con $F \in C^1$ y $\mathcal{F}_X \in C^2$:
> **(i)** $x^* \in C^1(U)$, con ($D_\theta$: Jacobiano respecto de $\theta$)
> $$D_\theta x^*(\theta) = \big(I - D_xF\big)^{-1} D_\theta F\,\Big|_{(x^*(\theta);\,\theta)};$$
> si $F$ conserva funcionales lineales, la inversa se toma sobre la tangente de la hoja, donde cae
> $D_\theta F$ y donde $I-D_xF$ es invertible;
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
### K.1 El juego lento sobre $F$: congelado o con una hoja, y el cruce de Hopf, con $l_1$ sin calcular

En la instancia lineal-cuadrática de la Proposición 9 el campo reducido es exactamente lineal
($\bar g=J\theta$). Luego el primer coeficiente de Lyapunov $l_1$, el cúbico de la forma normal de
Hopf, es idénticamente nulo: centro lineal degenerado, no Hopf genérico (Proposición 9(iv)). En la
instancia *softmax* no hay forma cerrada para evaluar $l_1$. El cruce es $\min\Re\lambda=0$, a
$m=2$ con $\mathrm{tr}(S_J)=0$ y $\det J>0$ ($S_J$, la parte simétrica de $J$, Apéndice K.8). Donde
lo hubiera, el signo de $l_1$ decidiría entre un ciclo límite atractor (Hopf supercrítico, $l_1<0$)
y uno repulsor con el punto fijo inestable (subcrítico, $l_1>0$); las órbitas cerradas de la
Proposición 9(iv), en cambio, son neutras. Se calcula por el procedimiento de Kuznetsov (2004, §3.4)
sobre la ecuación lenta tal como es, $\dot\theta=-\bar g(\theta)$, cuya parte lineal es $-J$:
usar $+J$ calcularía el $l_1$ del flujo invertido en el tiempo e intercambiaría supercrítico con
subcrítico.

**Y sobre el mapa acoplado $F$ el cruce no tiene instancia, porque el juego lento está
congelado.** En un punto fijo de $F$ la ecuación de la copia lenta da $p'=p$, así que el término
de auto-destilación **se cancela exactamente**. Y la ecuación del estado colapsa a $b=0$ para todo $\lambda'$: la rigidez de la identidad no sostiene el juego lento. Como
$b=\sum_iw_iW_ve_i=W_v\langle e\rangle_w$, con $\langle e\rangle_w$ el centroide ponderado
de las regiones, $W_v$ inyectiva fuerza $\langle e\rangle_w=0$; y los dos gradientes lentos
miopes son múltiplos de **ese mismo** centroide,
$$\nabla_{W_q}\ln Z=\tfrac1T\,W_k\langle e\rangle_w\,p^{\top},\qquad
\nabla_{W_k}\ln Z=\tfrac1T\,W_qp\,\langle e\rangle_w^{\top},$$
con $\nabla_{W_v}\ln Z=0$ ya por la Observación 5. Luego, sin *weight decay*, $\bar g\equiv0$, $J=D\bar g=0$ y
$\det J=0$, mientras el cruce pide $\det J>0$ —y el régimen de Reina Roja rotacional (Definición 9) pide
$0\notin\mathrm{spec}\,J$, que tampoco se puede satisfacer—. Con *weight decay* queda $\bar g=\mu\theta$ y
$J=\mu I$, de espectro real, y tampoco hay cruce (Proposición 23(iii)). Nada de esto usa la atadura
saciada: vale en el campo **libre**.

**La dicotomía.** Los pesos *softmax* son estrictamente positivos, así que
$\langle e\rangle_w=0$ exige que $0$ esté en el casco convexo de las regiones. Por lo tanto,
o la capa rápida equilibra —y entonces el juego lento está congelado— o no equilibra —y
entonces la estabilidad rápida falla por **ausencia** de equilibrio, no por inestabilidad—.

*Causa raíz, y qué habría que cambiar.* $\mathcal{F}=-\ln Z$ no contiene $W_v$
(Observación 5) y su gradiente en $\theta$ es proporcional al mismo $\langle e\rangle_w$ del
que $b$ es imagen lineal: «la ruta deja de sorprender» y «el paso residual se detiene» son
**la misma condición**. El arreglo que la Observación 5 nombra —otro objetivo, por ejemplo un
error de predicción completo— es lo que haría revivir **todo** el juego lento, no sólo $W_v$.

*Lectura.* Un error de predicción hacia un estado-meta $p_{\mathrm{meta}}$ mide la tensión de Lewin
(§2.1). Su gradiente se anula sólo cuando la conducta reproduce el objetivo (K.4), no cuando la ruta
deja de sorprender: el juego lento de $-\ln Z$ se congela porque la sorpresa no tiene meta.

*Alcance.* $l_1$ **sigue sin calcularse**: lo que se prueba es que no hay dónde
evaluarlo sobre $F$. Esto **no** refuta el Teorema 1, que sigue siendo un teorema condicional
correcto sobre la ecuación lenta, ni toca las clausuras de este apéndice sobre objetos **reducidos**: el par escalar con las copias lentas congeladas, la rama saciada, o la instancia lineal-cuadrática de la Proposición 9. En esta última, $\bar g=J\theta$ **no** es nulo precisamente porque su capa rápida no es el mapa residual de atención. Lo que sí queda tocado es leer esas clausuras
como si hablaran de $F$. La hipótesis de inyectividad de $W_v$ es necesaria: si
$W_v$ no es inyectiva, el equilibrio admite $\langle e\rangle_w\in\ker W_v$ no nulo y el campo lento
no se anula. Mecanizado con su contraejemplo dentro del archivo (Apéndice O).

**Lo que atiende un jugador en equilibrio, y por qué sólo el otro puede cambiarlo.** Para un
jugador, con las regiones dadas y el origen en el interior de su casco, el equilibrio fija más que
su existencia. Reglas, temperatura y estado entran en las valencias sólo
por la consulta efectiva $q=W_k^\top W_q\,p/T$, con $Z(q):=\sum_ie^{\langle q,e_i\rangle}$ y la temperatura dentro de $q$. La condición de equilibrio
$\langle e\rangle_w=0$ elige un único $q^*$ (Apéndice O): los pesos de equilibrio $w^*$ dependen **sólo de las
regiones**. Cambiar $W_q$, $W_k$, $W_v$ o $T$ mueve el estado que los realiza
—$p^*=T\,(W_k^\top W_q)^{-1}q^*$ cuando $W_k^\top W_q$ es invertible—, no lo que se atiende. Y como
$\ln Z(q)=H(w_q)+\langle q,\langle e\rangle_{w_q}\rangle$ para todo $q$, en el equilibrio la
energía libre vale $-H(w^*)$, y $w^*$ es la distribución de **máxima entropía** entre todas las de
centroide cero sobre esas regiones (desigualdad de Gibbs; Jaynes, 1957):
$\mathcal F_P(x^*)=-H_{\max}(\text{regiones})$, un invariante geométrico de la configuración,
independiente de las reglas y de la temperatura, demostrado sin usar la unicidad (Apéndice O). Las
regiones de $P$ se leen del estado de $E$ (Definición 7), así que el objetivo reducido de la
Proposición 6(iii) se factoriza por el otro jugador:
$\bar{\mathcal F}_P(\theta)=-H_{\max}\big(\text{regiones}(E^*(\theta))\big)$. Contra un entorno
inerte es **constante**: el juego de reglas no está sólo congelado para el gradiente miope, tampoco
hay nada que ganar mirando a través del equilibrio. Con dos jugadores, todo lo que las reglas de
$P$ pueden hacer por su propia energía libre pasa por la respuesta de $E$. Es la forma exacta, en
esta instancia, de que la agencia es una propiedad del acoplamiento y no del agente: el $B=f(P,E)$ de
Lewin, leído en las reglas.

Eso vale en la rama inyectiva. Con $W_v$ no inyectiva el equilibrio sólo pide $\langle e\rangle_w\in\ker
W_v$, la atención de equilibrio deja de estar fijada por las regiones, las reglas vuelven a
importar, y por eso la instancia demostrada del Teorema 1 vive ahí. Medido sobre 300
configuraciones al azar, $\ln Z(q^*)=H(w^*)$ hasta $3\cdot10^{-11}$.

**Y el lado no suprayectivo cobra otra cosa: la estabilidad rápida sobre el espacio entero.** Si
$W_v$ no es suprayectiva, todo $\ell\neq0$ con $\ell^\top W_v=0$ hace de $\ell\cdot(\beta p+\lambda'p')$ una
cantidad **conservada** del mapa acoplado completo, para cualquier conducta. El término de conducta entra sólo por $\mathrm{im}\,W_v$ y la auto-destilación conserva esa combinación
(Observación 18). Luego $D_xF$ tiene un autovalor $1$ y $\rho(D_xF)<1$ es imposible en
$\mathbb R^n$. El cuadro completo, entonces. Con $W_v$ cuadrada, como en las instancias de este
apéndice, los dos lados agotan los casos: **sobre $F$ con $-\ln Z$ y sin *weight decay*, «$\rho(D_xF)<1$» y
«$J\neq0$» no valen nunca a la vez en el espacio de estados entero** —$W_v$ inyectiva congela el
juego; $W_v$ singular deja una dirección neutra—. Con $W_v$ rectangular, suprayectiva y no inyectiva,
no hay congelamiento ni hoja, y ese caso queda sin tratar. La salida: como
$W_v$ no aprende (Observación 5), las hojas $\{\ell\cdot(\beta p+\lambda'p')=c\}$ **no dependen de $\theta$** y $F$ las deja invariantes. Así, la estabilidad rápida local de K.4 se enuncia
**relativa a la hoja** —rama $C^1$ de puntos fijos con $\rho(D_xF|_{\text{hoja}})<1$—, que es
todo lo que el Teorema 1 consume. Mecanizado (`value_kernel_gives_a_conserved_leaf`, Apéndice O).
Sobre la hoja el juego lento sí tiene dinámica; qué dinámica tiene es la Proposición 23.

**Y qué bifurcación tiene: un nodo-silla, no un Hopf.** Con reglas $\overline W=W_q^\top W_k$ —la parametrización con la que el Teorema 1(i) tiene instancia sobre $F$ (K.6); las
factorizadas a $d\ge2$ no la tienen (Proposición 23(iii))— el espectro de $J$ es **real** en
todos los estacionarios medidos (parte imaginaria máxima $\sim10^{-7}$, ruido de diferencias finitas). El bloque directo, $\mu I$ menos el Hessiano de $\ln Z$ en $\overline W$, es simétrico por ser un
Hessiano. El término indirecto vía $x^*(\overline W)$, de rango bajo, no aportó
rotación. Sin par complejo, el cruce de este apéndice no tiene instancia en esa clase. Dónde
puede entonces cambiar de signo un autovalor real lo fija Schur: $\det J=\det DG/\det H_s$, con
$DG$ el jacobiano del sistema conjunto y $H_s$ su bloque rápido —un **cero** en un pliegue
conjunto, un **polo** en un pliegue rápido, donde la estabilidad rápida ya se perdió—. Medido en
una familia de un parámetro (la constante de hoja): un pliegue conjunto donde un único autovalor
real pasa por cero en el punto de retorno: silla de un lado, $\kappa_0>0$ del otro, el siguiente
autovalor en $\ge0{,}02$. Se mantiene $\rho(D_xF|_{\text{hoja}})<0{,}9999$, con $\det H_s$ lejos de cero a ambos lados: es un **nodo-silla del juego lento dentro de la región rápido-estable**. Ese pliegue está en una rama **vecina** de la silla de partida;
continuada sin saltos de rama, la rama propia de la silla pliega donde la capa rápida ya es
inestable ($\rho>1$). Probe regenerable y determinista, con las dos cosas guardadas (Apéndice O).

<!-- id: 6845e707-e221-4608-8902-71893b2f9014 -->
### K.2 Régimen linealizado: atención lineal + energía libre cuadrática

El umbral rápido-lento (Apéndice K.4) tiene dos ejes de relajación independientes: el
**núcleo** de la capa rápida (*softmax* real vs. atención lineal, este apéndice) y el
**cableado** de su actualización (aditivo vs. amortiguado tipo Krasnoselskii-Mann
—Krasnosel'skii, 1955; Mann, 1953—, Apéndice K.3). Cada uno, tocado por separado, cierra **la
estabilidad rápida de un jugador** (K.4, aviso del mapa acoplado) por un mecanismo distinto. La *softmax* real con el cableado aditivo de la Definición 1 es la esquina
donde ninguno de los dos se toca, y su estado está en K.10.

Sustituir el *softmax* por una atención **bilineal pura** con una energía libre
**cuadrática** cierra la estabilidad rápida, con $\rho(M_{\text{lin}})<1$ comprobable, y la Lipschitz
global del campo lento, que es lineal. La del campo rápido también vale en todo el espacio, porque la conducta es afín en el estado y en la
regla. Cierra también la acotación casi segura como teorema en los regímenes convergente y de
ciclo; el de escape no es acotado por diseño (ver la tabla). Cierra la definitud positiva de
$S_J$ como condición **comprobable** (Sylvester), no como teorema. Los pasos constantes quedan en el
Teorema de K.14, en horizonte finito:

| Componente | *Softmax* (Transformer estándar) | Atención lineal (este régimen) |
|------------|----------------------------------|--------------------------------|
| Capa rápida $F(x;\theta)$ | No lineal (*softmax*) | **Afín en $(x,\theta)$** (sin mapa de rasgos; la regla, desplazamiento del valor) |
| Energía libre $\mathcal{F}$ | $-\ln Z$ (*log-sum-exp*) | **Cuadrática** $\frac{1}{2}\Vert b(\theta) - \text{target}\Vert^2$, $b=Q(K^\top V)$ |
| Hessiano $\nabla^2\mathcal{F}$ | Dependiente del estado | **Constante**, $\upsilon_X^2$ para cada jugador: la conducta es afín en la regla |
| ecuación lenta | $\dot\theta = -\bar g(\theta)$ (pseudo-gradiente) | **$\dot\theta = -KJK\,\theta$**, con $K=\mathrm{diag}(\upsilon_P,\upsilon_E)$ y $J$ **constante**; con $\upsilon=1$, $\dot\theta=-J\theta$ — lineal, pero **no** simétrica ni semidefinida positiva: $\bar g$ concatena los gradientes de **dos** objetivos distintos y no es el gradiente de ninguna escalar (Lema 2, K.4), de modo que $J=H+\Sigma$ con $\Sigma\neq0$ genérico (Proposición 9(v)). Si fuera $-H\theta$ con $H\succeq0$ simétrica, los regímenes de **ciclo** y **escape** de la Proposición 9 serían imposibles |
| Borkar (Hecho 5) | Importado, no verificado para *softmax* | Importado, con la Lipschitz de los dos campos en todo el espacio y la acotación sólo en los regímenes convergente y de ciclo |
| Estabilidad de la capa rápida | **Local, teorema en la bola de un equilibrio calculado (K.4); global, según el subsistema** (K.13: la unicidad falla por multiestabilidad en 7/24 instancias con repertorios distintos; la convergencia vale con canal lineal y lazos disipativos, bajo las hipótesis de las Proposiciones 24 y 25) | **Teorema**: $\rho(M_{\text{lin}})<1$ comprobable ($M_{\text{lin}}$, la matriz lineal propia de la capa rápida de este régimen — no la $A$ antisimétrica de Proposición 7/Apéndice L, símbolo distinto) |
| Acotación casi segura | **Mitad rápida ⊢; mitad lenta sin piso** —falsa en la instancia real sin regularizador; el *weight decay* la restaura por encima de $\mu>\sup_k\Vert p_k\Vert R_E/T$, y por debajo falla fuera de la cuenca (Apéndice O, K.4) | **Teorema**: sistema lineal $\Rightarrow$ acotado **en los regímenes convergente y de ciclo** (el régimen de escape, por diseño, no es acotado — ver los tres regímenes más abajo) |
| Pasos constantes | **Teorema** en horizonte finito (Apéndice K.14), bajo la estabilidad rápida local y uniforme, con los iterados en la bola donde vale | **Teorema**: el de K.14, en horizonte finito, con las constantes de un compacto |
| $S_J \succ 0$ | Conjetura | **Comprobable**: $\operatorname{tr}(S_J)>0 \land \det(S_J)>0$ (criterio de **Sylvester** para una simétrica $2\times2$ — no Routh–Hurwitz, que es sobre localización de raíces) |
| Proposición 9 | "Ejemplo trabajado" | **Exacta**: $J$ en forma cerrada. No es $\nabla^2\mathcal{F}$: la propia verificación de la Proposición 11 da $J=H+\Sigma$ con $H=I$ y $\Sigma\neq0$ |

**Definición del régimen.** El *kernel trick* de Performer/Linear Transformer sí usa un mapa de rasgos $\phi$ no lineal,
típicamente $\mathrm{elu}(\cdot)+1$ o, en la variante más cercana a *softmax*,
$\phi(x)=\exp(x/\sqrt d)$. A diferencia de él, este régimen descarta el mapa de rasgos por completo, dejando el producto
crudo:
$$
b = Q\,(K^\top V), \qquad
\mathcal{F}(\theta) = \frac{1}{2}\|b(\theta) - \text{target}\|^2,
$$
con consultas y claves fijas, y valores que leen el estado $x$ del otro jugador con pendiente fija y
llevan la regla como desplazamiento, $V_i=v_ix+c_i\theta$. Entonces $b=\alpha x+\upsilon\theta$, con
$\alpha=\sum_i\langle q,k_i\rangle v_i$ y $\upsilon=\sum_i\langle q,k_i\rangle c_i$: es afín en el estado y en la
regla, luego $\mathcal F$ es una forma cuadrática genuina en $\theta$ y $\nabla^2\mathcal F$ es constante
sin aproximar nada: **no** la versión kernelizada de
Katharopoulos et al. (2020), cuyo mapa de rasgos no lineal (exponencial o de otro tipo)
hace que su propia energía libre no sea cuadrática ni su Hessiano constante para ningún
$\theta$ genérico. Esa versión, junto con la *softmax* real, queda del lado "problema
abierto" de la tabla de arriba, no de este régimen. Su capa rápida es la de la Proposición 9 en las reglas reescaladas $\upsilon\theta$, con
$\alpha_{\text{fast}},\beta_{\text{fast}}$ las pendientes $\alpha$ de los dos jugadores y
$\Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}}\in(0,2)$, es decir $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$. Con los objetivos de persecución y evasión,
el campo lento en el equilibrio rápido es $KJK\,\theta$, con $K=\mathrm{diag}(\upsilon_P,\upsilon_E)$ y $J$ el
de la Proposición 9; con la regla en sus propias unidades, $\upsilon=1$, es exactamente $\dot\theta=-J\theta$.
Una regla que multiplica al estado queda fuera: su curvatura en $\theta$ depende del estado, y no hay $J$
constante. Con $\upsilon=1$, los tres regímenes —convergencia
($\beta_{\text{fast}}-\alpha_{\text{fast}}<2$), ciclo exacto
$\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$ ($\beta_{\text{fast}}-\alpha_{\text{fast}}=2$),
escape ($\beta_{\text{fast}}-\alpha_{\text{fast}}>2$)— son teoremas directos del criterio
de Routh-Hurwitz 2$\times$2 demostrado desde cero (formalizado y verificado
mecánicamente). Con $\upsilon\neq1$ el campo es $KJK$, semejante a $JK^2$: su determinante
$\upsilon_P^2\upsilon_E^2\det J$ sigue positivo, y el régimen lo decide el signo de la traza
$\upsilon_P^2J_{11}+\upsilon_E^2J_{22}$.

**Lo que se pierde de Lewin.** Los pesos dejan de estar normalizados, así que el principio de
contemporaneidad (pesos probabilísticos vía normalización *softmax*) se relaja: queda una versión
linealizada del campo de Lewin (§2.1). La estabilidad rápida global sobre el mapa acoplado con las
copias vivas y $S_J\succ0$ quedan como **problemas abiertos para el régimen no lineal**, el del
*softmax* y el de la atención lineal kernelizada.

> *(Verificación mecánica: la reducción y los tres regímenes, en la fila de la Proposición 9 del
> Apéndice O.)*

<!-- id: 2fb61a63-1682-4307-a040-d245f8845927 -->
### K.3 Régimen amortiguado: mismo núcleo *softmax*, cableado tipo Krasnoselskii-Mann/PageRank

El segundo eje del umbral rápido-lento (Apéndice K.4): relaja el **cableado** en vez del núcleo, con *softmax* real intacto.

| Componente | Recursión aditiva (Definición 1) | Recursión amortiguada (este régimen) |
|------------|----------------------------------------|----------------------------------------|
| Núcleo de atención | *Softmax* real | **Sin cambios** |
| Cableado de capa rápida | $p_{t+1}=p_t+\eta\,b(p_t)$ | $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ |
| Existencia de punto fijo | No incondicional | **Teorema** (Brouwer: $b:K\to K$ siempre, $K=\mathrm{conv}\{V_i\}$) |
| la estabilidad rápida de un jugador, $T=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ exacto | **Falsa** en el ejemplo trabajado (Observación 7) | **Parcial**: no-expansividad da existencia + convergencia de Krasnoselskii-Mann a *un* punto fijo (Opial, 1967) — no unicidad, $R$ general |
| la estabilidad rápida de un jugador, $T>\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ **estricto** | **Falsa** en el ejemplo trabajado (Observación 7) | **Teorema completo**, $R$ **general**: contracción de Banach en $K$, constante $c=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2/T<1$ — existencia, unicidad y $\rho(D_xF)<1$ estricto, ver Lema abajo |
| Mecanismo de prueba | — | Banach (umbral estricto, $R$ general); Krasnoselskii–Mann/Brouwer+Opial (umbral no estricto, existencia sin unicidad) |
| Requiere $W_v=W_k$ | — | **No** (la vía de reemplazo puro de Hopfield/Ramsauer, Apéndice C, sí) |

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
> **uniforme en $p$** (desigualdad de Popoviciu, 1935, + Cauchy-Schwarz ponderada, la misma desigualdad que da
> la no-expansividad de arriba)—, si $T>\|W_q\|\|W_k\|\|W_v\|R_E^2$ **estrictamente**,
> sea $c:=\|W_q\|\|W_k\|\|W_v\|R_E^2/T<1$. Entonces, para $K$ convexo (el mismo casco de
> virtudes de arriba): **(i)** $b$ es $c$-Lipschitz en $K$ —la desigualdad del valor
> medio vectorial sobre el segmento $[x,y]\subset K$ (convexidad), integrando la cota
> puntual del Jacobiano a lo largo del segmento—; **(ii)** por Banach, $b$ tiene un
> **único** punto fijo $p^*\in K$, y **todo** $\alpha\in(0,1]$ —incluido $\alpha=1$,
> Picard directo sobre $b$, ya no excluido como en el Lema anterior— converge
> geométricamente a él: $\|p_{t+1}-p^*\|\le\big((1-\alpha)+\alpha c\big)\|p_t-p^*\|$;
> **(iii)** la ecuación diferencial $\dot x=b(x)-x$ es globalmente exponencialmente estable en $p^*$
> —$\tfrac{d}{dt}\|x-p^*\|^2=2\langle x-p^*,b(x)-b(p^*)\rangle-2\|x-p^*\|^2\le
> 2(c-1)\|x-p^*\|^2<0$ para $x\ne p^*$—; **(iv)** $D_xF(p^*)=(1-\alpha)I+\alpha\,Db(p^*)$
> satisface $\|D_xF(p^*)\|\le(1-\alpha)+\alpha c<1$ estrictamente. Las tres cláusulas de
> la estabilidad rápida —único equilibrio, estabilidad global, $\rho(D_xF)<1$— quedan cubiertas **para el
> subsistema de un jugador** (K.4, aviso del mapa acoplado), para $R$
> **general**, no sólo $R=2$. *(Verificación mecánica: Apéndice O.)*

**Definición del régimen.** El cableado amortiguado, $\alpha\in(0,1)$:
$$
p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t) \;=\; p_t+\alpha\big(b(p_t)-p_t\big),
$$
es una combinación convexa explícita entre el estado actual y la salida de atención —estructuralmente la misma familia que la actualización de PageRank (Page, Brin, Motwani y Winograd, 1999) y una iteración de Krasnoselskii-Mann sobre $b$—. Con $T\ge\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$, que siempre se alcanza subiendo $T$, $b$ es no-expansiva (desigualdad de Popoviciu y Cauchy-Schwarz ponderada sobre las virtudes $\{V_i\}$), y el primer Lema da existencia y convergencia.

**Alcance, como en el régimen anterior.** Lo que se relaja: la lectura de "paso pequeño hacia el equilibrio" (Apéndice C, codificación predictiva, fila "actualización") deja de ser una conexión residual y pasa a ser una media ponderada explícita entre el estado y la salida de atención.
Con $p'_t:=b(p_t)$ y $\eta:=0$, la auto-destilación de §2.2, $p_{t+1}=(1-\lambda')p_t+\lambda'p'_t+\eta b_t$, es este cableado con $\alpha=\lambda'$. El ancla deja de ser una copia lenta separada y pasa a ser la propia salida de atención, y desaparece el término aditivo que §2.2 suma aparte.
La recursión aditiva real de la Definición 1 no se toca (Apéndice K.4); este régimen es una alternativa paralela, no un reemplazo.

**El umbral es suficiente, no ajustado.** Para la familia $C=(-1,0,1)$, $V=C$ (las mismas
claves del párrafo de multiplicidad de Apéndice K.13), el umbral verdadero de no-expansividad es
$T^*=2/3$ en forma cerrada ($\sup_p\mathrm{Var}_{w(p)}(C)=2/3$, alcanzado exactamente en $p=0$). Frente a eso, la mejor realización posible de $\|W_q\|\|W_k\|\|W_v\|R_E^2$ para esa instancia da $T\ge1$: una brecha de $50\%$, probada. La holgura viene de que la desigualdad de Popoviciu es estricta para $R\ge3$
(los pesos *softmax* nunca son una distribución de dos puntos): el umbral de este
apéndice es una cota suficiente, no la más ajustada posible.

> *(Verificación mecánica: Apéndice O.)*

<!-- id: cbb42061-1c65-48b7-8e04-17d59b94f5f3 -->
### K.5 La reducción: el iterado lento sigue una ecuación diferencial (la ruta de la literatura)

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
> invariante internamente encadenado-transitivo de la **ecuación lenta**
> $$\dot\theta = -\bar g(\theta), \qquad \bar g(\theta) = g\big(x^*(\theta),\theta\big).$$

*Alcance del Hecho 5.* La conclusión sobre $\theta_k$ **no** exige que la ecuación lenta tenga un equilibrio
globalmente estable: "converge a un conjunto invariante internamente
encadenado-transitivo" es la forma general. El iterado lento **rastrea** la ecuación diferencial en el
sentido de pseudo-trayectoria asintótica (Benaïm, 1999; Borkar y Meyn, 2000). Y la forma general cubre por diseño los casos en que esa ecuación diferencial no converge a un punto: un ciclo límite o, como en la
Proposición 9, una órbita cerrada neutra son conjuntos internamente encadenado-transitivos
tan legítimos como un punto fijo. Lo que el Hecho 5
exige está en sus cuatro hipótesis: estabilidad rápida (para que $x^*(\cdot)$ exista y sea
Lipschitz), Lipschitz global de los dos campos, pasos decrecientes y acotación casi segura. Ninguna
pide que la dinámica lenta converja.

Una precisión: el sistema de la Definición 7 tiene pasos **constantes** $(\eta, \eta_s)$ y es
determinista; el Hecho 5 cubre la idealización con pasos decrecientes y ruido de martingala. Con
pasos constantes el *tracking* tiene error $C(t_f)(\eta_s/\eta+\eta_s)$ en horizonte finito $t_f$, con
$C(t_f)$ exponencial en $t_f$ —perturbación singular / convergencia débil—, teorema condicional a la estabilidad rápida local y uniforme (Apéndice K.14).

Lo que el Hecho 5 compra: el objeto de estudio correcto del juego lento de reglas es la ecuación lenta
$\dot\theta = -\bar g(\theta)$. Y una precisión de vocabulario: $\bar g$ es un
**pseudo-gradiente**. Concatena los gradientes propios de dos objetivos distintos y en
general **no es el gradiente de ninguna función escalar** —su Jacobiano no es simétrico
(Lema 2)—. Es un juego, no un descenso. Toda la teoría que sigue es sobre esa ecuación diferencial.

<!-- id: f290ddd5-d003-4b68-b810-1a221c4c549e -->
### K.6 Estacionariedad: necesaria para Nash, no suficiente

<!-- id: 69fbb3fb-cc81-4333-929c-30c5101cbbc6 -->
> **Definición 8 (estacionario; Nash miope).** Sea $\theta^*$ con la estabilidad rápida
> local (K.4), de modo que la rama $x^*(\theta)$ está definida en un entorno de $\theta^*$.
> $\theta^*$ es **estacionario** si $\bar g(\theta^*) = 0$; equivalentemente, cada jugador cumple
> $\nabla_{\theta_X}\mathcal{F}_X\big(x^*(\theta^*);\theta_X^*\big) = 0$: condición de
> primer orden en la propia regla, con el estado de equilibrio congelado. $\theta^*$ es un
> **Nash local miope** si además cada $\theta_X^*$ es un mínimo local de
> $\theta_X \mapsto \mathcal{F}_X\big(x^*(\theta^*);\theta_X\big)$.

<!-- id: 187a887c-180d-49e7-8fdb-640275124ece -->
> **Proposición 6 (primer orden: necesario, no suficiente).**
> **(i)** Todo Nash local miope es estacionario.
> **(ii)** El recíproco es falso en general (basta una silla en un jugador); si además
> $\nabla^2_{\theta_X\theta_X}\mathcal{F}_X\big(x^*(\theta^*);\theta_X^*\big) \succ 0$
> para ambos jugadores, con ese Hessiano continuo en $\theta^*$, $\theta^*$ es un Nash local miope **estricto** —la condición de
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
del juego de gradientes es Mazumdar, Ratliff y Sastry (2020). En la instancia de atención, el
término extra de (iii) es exactamente el lazo a través del otro jugador. En la rama inyectiva, el
objetivo reducido de un jugador depende de sus reglas sólo vía el estado de equilibrio del otro
(Apéndice K.1).

<!-- id: 4a57d885-f1c2-431a-bee0-4619970f141a -->
> **Proposición 23 (el rayo de escala: el juego de $-\ln Z$ no tiene Nash miope no trivial).**
> Sea $\theta_X=(W_q^X,W_k^X)$, con valencias $\alpha_j=(W_q^Xp)^\top(W_k^Xe_j)$ y objetivo
> propio $\mathcal F_X^\mu(x;\theta_X)=-\ln Z_X+\tfrac\mu2\Vert\theta_X\Vert^2$, $\mu\ge0$. Para
> **todo** estado $x$ y todo $\theta_X\neq0$ con $\nabla_{\theta_X}\mathcal F^\mu_X(x;\theta_X)=0$:
> **(i)** a lo largo del rayo de escala,
> $\frac{d^2}{ds^2}\mathcal F^\mu_X(x;s\,\theta_X)\big|_{s=1}=-\frac{4}{T^2}\,\mathrm{Var}_w(\alpha)$
> —el *weight decay* se cancela exactamente—;
> **(ii)** si las valencias no son todas iguales, $\theta_X$ **no** es mínimo local de
> $\mathcal F^\mu_X(x;\cdot)$: no es Nash miope (Definición 8) en ningún estado, y en particular
> en ningún punto fijo de $F$;
> **(iii)** si $d\ge2$ y $\theta_X\neq0$, el Jacobiano del juego $J$ tiene un autovalor **cero**,
> luego $\kappa_0\le0$ y el Teorema 1(i) **no se aplica en ningún estacionario no trivial** con
> reglas factorizadas —con o sin *weight decay*—; en el trivial, $\theta_X=0$ con $\mu>0$, en
> los puntos fijos de $F$ con $W_v$ inyectiva el campo es exactamente $\mu\theta$ y $J=\mu I$, y
> el Teorema 1(i) se aplica donde además la capa rápida es estable en él (abajo, «La regla nula»);
> **(iv)** si $\mu>0$, todo estacionario es **balanceado**, $W_qW_q^\top=W_kW_k^\top$, y su
> $\overline W=W_q^\top W_k$ es proporcional a $p\,\langle e\rangle_w^\top$, de rango a lo sumo uno; ahí
> $\tfrac12\Vert\theta_X\Vert^2=\Vert \overline W\,\Vert_F$, así que el juego factorizado, cociente por su
> gauge, es el juego en $\overline W$ con penalización $\mu\Vert \overline W\,\Vert_F$ —**de grado uno** en $\overline W$—, y sobre
> el rayo de $\overline W$ su segunda derivada es $-\mathrm{Var}_w(\alpha)/T^2$: la silla de (i) **sobrevive
> al cociente**;
> **(v)** (la ley del grado) en general, si la valencia es homogénea de grado $k\ge1$ en las
> reglas aprendidas y la penalización de grado $m\ge1$, en todo estacionario del rayo con $\mu>0$
> $$\frac{d^2}{ds^2}\,\mathcal F^\mu_X(x;s\,\theta_X)\Big|_{s=1}=k(m-k)\,\varphi'(1)-k^2\,\varphi''(1),
> \qquad \varphi'(1)=\frac{\langle\alpha\rangle_w}{T}>0,\quad \varphi''(1)=\frac{\mathrm{Var}_w(\alpha)}{T^2},$$
> así que con $m\le k$ la curvatura es estrictamente negativa en cuanto las valencias no son todas
> iguales: **la silla es forzada**; y la curvatura es positiva **exactamente** cuando
> $(m-k)\,T\,\langle\alpha\rangle_w>k\,\mathrm{Var}_w(\alpha)$, así que $m>k$ es necesario
> —no suficiente— para un mínimo en el rayo. (i) es $k=m=2$; (iv) es $k=m=1$; aprender $\overline W$ con $\tfrac\mu2\Vert \overline W\,\Vert_F^2$ es $k=1$,
> $m=2$, con curvatura $\varphi'-\varphi''$ sin signo forzado. En particular, con *weight decay*
> ordinario ($m=2$), reglas que sean producto de $k\ge2$ matrices aprendidas no tienen Nash miope
> no trivial. Y la misma comparación de grados decide el **valor**, no sólo la curvatura: si
> alguna valencia es positiva, sobre el rayo $\varphi$ crece como $s^k\alpha_{\max}/T$ y la
> penalización como $s^m$, así que con $m>k$ el objetivo es coercivo en el rayo para todo
> $\mu>0$, y con $m=k$ lo es syss el coeficiente de la penalización supera $\alpha_{\max}/T$
> —con reglas factorizadas y *weight decay* ordinario, $\tfrac\mu2\Vert\theta_X\Vert^2>\alpha_{\max}/T$,
> que vale en todo $\theta_X$ syss $\mu>\Vert p\Vert R_E/T$, el umbral de K.4—; por debajo no tiene piso;
> **(vi)** (la ley del grado, reducida al equilibrio) si las reglas inclinan las valencias con un
> término propio de cada región, $\alpha_i/T=s_i(\Theta)+\langle q,e_i\rangle$ con $s$ afín en
> $\Theta$, y el origen en el interior del casco convexo de las regiones —para que la atención de
> equilibrio exista (Apéndice K.13)—, la energía libre de equilibrio de un jugador contra regiones dadas es $-L(\Theta)$, con
> $L(\Theta)=\min_q\ln Z$ **convexa** en $\Theta$ y de subgradiente la atención de equilibrio,
> $\nabla L=\langle\partial s/\partial\Theta\rangle_{w^*}$. Con el acoplamiento de segundo momento
> $s_i=\langle e_i,\Theta e_i\rangle$ es $\nabla L=\langle ee^\top\rangle_{w^*}\succ0$, que no se
> anula nunca: sin penalización el objetivo del jugador no tiene mínimo local en ningún $\Theta$, y el
> descenso infla $\Theta$ sin cota mientras la atención de equilibrio se concentra en las regiones
> extremas. Con *weight decay* $\mu\Vert\Theta\Vert_F^2$ y $2\mu>R_e^4$ ($R_e=\max_i\Vert e_i\Vert$) el
> objetivo regularizado es fuertemente convexo y tiene un único mínimo global, la covarianza
> autoconsistente $\Theta^*=\langle ee^\top\rangle_{w^*(\Theta^*)}/(2\mu)$. Es (v) con $k=1$ y $m=2$,
> ahora global y sobre el objetivo reducido.
> *(Demostración: Apéndice K.26.)*

**Qué dice, y qué no.** Los ingredientes de (iii) y la mitad de (iv) que no es de juego son
conocidos (§6.1). El ítem (iv) obtiene el caso de rango uno de la estructura del gradiente y añade lo
que el cociente hace con la curvatura del rayo. Lo que la proposición añade, sobre todo, es la
consecuencia **de juego**. En el juego de atención factorizado es **vacío**, salvo valencias
constantes, el Nash diferencial sobre el que Ratliff, Burden y Sastry (2016) y Mazumdar, Ratliff y
Sastry (2020) construyen su criterio de estabilidad: el de Hessianos propios definidos positivos. Cada jugador está, en
cualquier estacionario no trivial, en una silla de su propio objetivo: leído como juego, el
equilibrio no es que alguien gane.

Por (i)–(ii) solas no se sigue que el **flujo** sea inestable —$J$ no es
simétrico, y esos mismos autores exhiben atractores no-Nash—. Lo que cierra la puerta en sentido
hiperbólico es (iii): a $d\ge2$ un atractor no-Nash con $\kappa_0>0$ es **imposible** con reglas
factorizadas, porque la órbita de rotación es una dirección neutra. Esa dirección y la de escala de
K.4 son un solo hecho. El núcleo de $J$ contiene la tangente a la órbita del grupo de simetrías
del objetivo **regularizado** —$GL(d)$, $(W_q,W_k)\mapsto(GW_q,G^{-\top}W_k)$, con $\mu=0$; $O(d)$
con $\mu>0$—, porque el conjunto de estacionarios es invariante por ese grupo y la órbita queda contenida en él. Que una simetría de rotación con *weight decay* restringe el aprendizaje a
soluciones de rango bajo es el resultado general de Ziyin (2024). Como $O(1)=\{\pm1\}$ es discreto, en la instancia escalar el *weight decay* quita
el cero, y eso es todo lo que dice la hipótesis $d\ge2$ de (iii). Queda sólo la estabilidad
**módulo la órbita** —en el lenguaje de la dinámica equivariante, que la órbita de estacionarios
sea una variedad **normalmente hiperbólica** atractora, la noción cuya persistencia bajo
perturbación da Fenichel (1972)—. Y ésa se mide: sobre $F$ con las copias lentas vivas, relativo a la hoja de
K.1, en todos los estacionarios no triviales hallados $J$ tiene, además del cero de la órbita, un autovalor estrictamente negativo. Sólo son instancias del Teorema 1(ii) los que además tienen la
hoja rápida estable: 5 de los 12 estacionarios factorizados medidos (Material suplementario), cuatro de ellos con
radios a menos de $2\cdot10^{-4}$ de $1$ y dos a menos de $4\cdot10^{-5}$, sin certificar; en los
otros 7 el radio de la hoja pasa de 1 y falla su hipótesis de estabilidad rápida. El término indirecto vía $x^*$
**sí puede** rescatar el rayo. En uno de los estacionarios medidos el cociente de Rayleigh de $J$
completo sobre el rayo es positivo, aunque la curvatura directa sea la de (i); la inestabilidad
vive entonces en otra dirección.

La causa de la silla es el grado **relativo** de la valencia y de la penalización, (v). Medida a $k=3$ sobre $F$ con las copias lentas
vivas —reglas $\overline W=W_1^\top W_2W_3$ y *weight decay* ordinario, mismas semillas y búsqueda—: en los
56 rayos de 34 estacionarios la curvatura directa coincide con (v) hasta $10^{-10}$ y nunca supera $-\mu$. A $k=3$ el término $(2-k)\mu$ mantiene la silla estricta aun con atención saturada, donde a
$k=2$ la curvatura tiende a cero. El cociente de Rayleigh de $J$ completo sobre el rayo no es
positivo en ninguno, de modo que el término indirecto no rescata ningún rayo; $\kappa_0<0$ en los 34. Y los autovalores nulos de $J$ son exactamente dos por jugador con reglas no nulas, la dimensión
de la órbita del gauge $(W_1,W_2,W_3)\mapsto(OW_1,OW_2O',O'^\top W_3)$ a $d=2$. Aprender
directamente $\overline W=W_q^\top W_k$ con penalización $\tfrac\mu2\Vert \overline W\,\Vert_F^2$ hace **dos** cosas distintas: quita el núcleo de
gauge, y sube la penalización de grado uno a grado dos en $\overline W$. La primera sola no alcanza. El
cociente del juego factorizado es el juego en $\overline W$ con $\mu\Vert \overline W\,\Vert_F$ (iv), donde la silla sigue. Y medido sobre $F$ con las copias lentas vivas, en los cuatro estacionarios distintos de ese
juego con las dos reglas no nulas, $\kappa_0<0$: ninguna instancia del Teorema 1(i), contra tres de veinticinco con $\tfrac\mu2\Vert \overline W\,\Vert_F^2$. Tres de esos estacionarios se obtienen proyectando los estacionarios factorizados, que resultan balanceados, de rango uno y estacionarios para él, y uno más por búsqueda directa.

Con esa parametrización, el $-\ln Z$ del paper y esa penalización, el
Teorema 1(i) **tiene instancia sobre $F$, demostrada**. La instancia: $d=2$, tres regiones de banco más el estado del otro jugador,
$W_v$ exactamente de rango uno, $\lambda'=\beta=0{,}3$, $\eta=0{,}1$, $T=1$, $\mu=0{,}05$. Ahí una prueba asistida por computadora en aritmética de intervalos (200 bits, redondeo hacia afuera,
jacobianos por diferenciación automática sobre intervalos, sin diferencias finitas) establece tres hechos. Primero (a), el sistema conjunto —punto fijo de $F$ sobre la hoja más estacionariedad lenta— tiene
un cero **único** en una caja de radio $10^{-40}$ (test de Krawczyk). Segundo (b), ahí
$\rho(D_xF|_{\text{hoja}})<1$, por una matriz de Lyapunov $P\succ0$ con $P-R^\top PR\succ0$
verificada por Cholesky de intervalos para todo $R$ del encierro. Tercero (c), $J$ es positivo-estable,
por $P\succ0$ con $PJ+J^\top P\succ0$, con $J$ encerrado por la fórmula de la función implícita. Su bloque rápido queda certificado invertible, lo que da la rama $C^1$ de K.4. Es una
instancia con atención blanda (peso máximo $0{,}29$), $\kappa_0\approx0{,}033$ y
$\rho\approx0{,}9998$; el probe halla otras dos, saturadas. El certificador **puede fallar**, y
falla donde debe: invertir el signo de $W_v$ deja intactos el punto fijo conjunto y $J$ —la
condición es $W_v\langle e\rangle_w=0$ y el campo lento no ve $W_v$— y niega el Jacobiano
continuo de la conducta. Así, en el límite de $\eta$ chico, el signo decide la estabilidad
rápida: a $\eta=0{,}01$ el signo original certifica y el invertido no ($\rho\approx1+7\cdot10^{-6}$). A $\eta=0{,}1$ el amortiguamiento de segundo orden en $\eta$ estabiliza los dos.

**La regla nula, y por qué su estabilidad rápida no es gratis.** (iii) da $J=\mu I$ en la regla
nula: es la mitad lenta de una instancia del Teorema 1(i). La otra mitad es la hipótesis del
teorema, la estabilidad rápida local en $\theta=0$, y ahí la estructura cambia. Con las reglas
nulas todas las valencias son cero, los pesos son uniformes para cualquier estado y $F$ es afín:
la conducta de cada jugador depende sólo de la región que lee del otro, $b^P=c_PE+\text{cte}$ y
$b^E=c_Ep+\text{cte}$, con $c_X=\eta W_v^X/R$. Cada bloque $(p,p')$, por sí solo, tiene su
dirección de consenso con autovalor $1$ (Observación 18), y lo único que la mueve es el lazo
cruzado. En el caso
escalar el polinomio característico de $D_xF$ es
$$\chi(z)=(z-1)^2(z-1+\lambda'+\beta_P)(z-1+\mu'+\beta_E)-c_Pc_E\,(z-1+\beta_P)(z-1+\beta_E),$$
con $\chi(1)=-c_Pc_E\beta_P\beta_E$: con $c_Pc_E>0$ hay un autovalor real mayor que $1$, con
$c_Pc_E=0$ uno igual a $1$, y sólo con signos opuestos puede la regla nula ser rápido-estable. Lo
es en una región abierta: con $\lambda'=\mu'=\beta_P=\beta_E=c_P=-c_E=\tfrac12$ una matriz de
Lyapunov entera certifica $\Vert(D_xF)^tx\Vert^2\le46\,(91/92)^t\Vert x\Vert^2$ (las tres cosas
mecanizadas, Apéndice O). En dimensión general «signos opuestos» pasa a ser una condición sobre el espectro del lazo
cruzado $W_v^PW_v^E$, y se mide. En 20 000 sorteos la regla nula no es rápido-estable en ninguno
de los 14 249 con algún autovalor de $W_v^PW_v^E$ de parte real no negativa. Con todo el espectro
en el semiplano izquierdo lo es en 3885 de 4456 si es real, y en 2 de 1295 si tiene un par
complejo (Material suplementario). La instancia trivial del Teorema 1(i) existe, entonces, donde
los dos canales de valor cruzados se oponen, y no en cualquier parametrización.

**Una sola convexidad detrás del congelamiento y la silla.** Con la parametrización estándar, toda regla
actúa sobre las valencias sólo a través de la consulta efectiva $q=W_k^\top W_q\,p/T$:
$\alpha_j/T=\langle q,e_j\rangle$. Y $\ln Z$ es convexa en $q$, con $\nabla_q\ln Z=\langle e\rangle_w$.
Con $W_v$ inyectiva el equilibrio rápido es $\langle e\rangle_w=0$, o sea el **mínimo global** de $\ln Z$ en $q$. El campo lento propio, $-(\partial q/\partial\theta_X)^\top\langle e\rangle_w$, se
anula ahí por la regla de la cadena: cancelado el término de auto-destilación, eso es todo el
congelamiento de K.1. La recíproca también vale: un acoplamiento cuyo promedio de Gibbs se anula en
todo equilibrio rápido, para toda configuración de regiones, es lineal y homogéneo en la región (Apéndice O). Y la reparación por el segundo momento consiste en añadir un estadístico suficiente cuya
media la capa rápida no fija.

La silla del rayo es la misma convexidad leída a lo largo de un rayo:
es el término $-k^2\varphi''$ de (v). Leída en la temperatura inversa $s^k$ —el rayo sólo
reescala las valencias—, (v) es $f''(1)=k^2\,[(m/k-1)\varphi'-\varphi'']$: $\varphi''$ es la
capacidad calorífica de la *softmax* (salvo un factor $s^{2k}$), y un mínimo en el rayo pide una
penalización estrictamente convexa en $s^k$ que le gane. El congelamiento y la silla son, así, los dos
primeros cumulantes de las valencias bajo $w$: $\langle\alpha\rangle_w=T\langle q,\langle
e\rangle_w\rangle$ se **anula** en el equilibrio rápido con $W_v$ inyectiva —el congelamiento, y la
razón por la que ahí no hay estacionario no trivial del rayo, que pide $k\varphi'=mc>0$—, y
$\mathrm{Var}_w(\alpha)>0$ es la silla. La misma función hace un tercer trabajo: en la rama saciada
la capa rápida es un descenso de gradiente sobre esa misma $\ln Z$, leída en el estado (Observación 11). Por eso las
hipótesis de la Observación 11, llevadas a $F$ con las copias lentas vivas, se leen con el cuadro de
K.1: con regiones de dimensión $d$, $W_v=cW_q^\top W_k$ es inyectiva y el juego lento se congela. Con más, $W_v$ deja de ser inyectiva pero sigue siendo suprayectiva, porque $W_q$ es invertible: no aparece hoja conservada, y es el caso rectangular que K.1 deja sin tratar. Las dos lecturas son sobre el objetivo **propio**; el término
indirecto vía $x^*$ queda fuera de ellas, y es justamente por donde el rayo puede rescatarse.

**El juego lento es un juego sobre *priors*.** Si las reglas también inclinan las valencias con un
término propio de cada región, $\alpha_i/T=s_i(\Theta)+\langle q,e_i\rangle$ —el acoplamiento de
segundo momento $\langle e_i,\Theta e_i\rangle$ es el caso mínimo—, el equilibrio rápido sigue
siendo $\langle e\rangle_w=0$, existe y es único con las mismas hipótesis. Ese equilibrio es la **proyección-I** del *prior* $\pi_\Theta\propto e^{s(\Theta)}$ sobre las distribuciones de
centroide cero (Csiszár, 1975):
$$\mathcal F_P(x^*)=\min_{\langle e\rangle_v=0}\mathrm{KL}(v\,\Vert\,\pi_\Theta)-\ln\sum_ie^{s_i(\Theta)}$$
(Apéndice O). Eso separa exactamente las dos maneras en que una regla puede entrar en las valencias. Si
mueve sólo la **variable dual** $q$ —el parámetro natural del estadístico restringido $e$, que es
todo lo que hace un acoplamiento de primer momento—, el equilibrio la absorbe entera y la regla no
cambia nada: es el congelamiento y su clasificación. Si mueve la **medida de referencia** $\pi$, el
equilibrio no puede absorberla y el juego vive.

Lo que el jugador hace con esa libertad no es, en
general, acercarse a la restricción en KL. Con inclinaciones no normalizadas domina el término
$-\ln\sum_ie^{s_i(\Theta)}$, la energía libre de equilibrio es **cóncava** en $\Theta$ y el jugador
**infla su función de partición**. Sin penalización no tiene mínimo local, y con *weight decay* por
encima de un umbral explícito tiene uno solo (Proposición 23(vi)). La lectura en KL —cada
jugador aprende el *prior* menos sorprendido por la restricción que le impone el otro, la de
energía libre de Friston (2010)— es exacta sólo para *priors* normalizados, y ahí el óptimo es
cualquier *prior* ya centrado. La matemática
(familias exponenciales, proyección-I) es clásica; lo que se añade es su consecuencia para el
juego. Medido sobre 300 configuraciones con *prior* al azar, la identidad vale hasta
$3\cdot10^{-11}$, y ninguna de 1495 distribuciones alternativas de centroide cero queda más cerca
del *prior* que el equilibrio.

Precisión (la Observación 2 y la Proposición 6(iii) no son el mismo fenómeno). La primera
es **epistémica** —identificabilidad: a $v$ constante los datos no llevan la derivada; se
remedia sondeando (Observación 6, Proposición 10, más abajo en Apéndice K.11)—. La segunda es **algorítmica** —el gradiente miope omite un término que puede conocerse sin error; se
remedia sólo cambiando el algoritmo, no con más datos—. Testigo de que son independientes:
en el caso lineal-cuadrático (Proposición 9) todo se conoce en forma cerrada —brecha de identificación
nula— y aun así el gradiente miope y el reducido siguen difiriendo punto a punto (mismo
cero, flujos distintos: Proposición 9(vi)) —y no sólo eso: pueden discrepar hasta en el
**tipo** de estabilidad, no sólo en la trayectoria (Corolario 7, más abajo)—. Recíprocamente, la construcción de la
Observación 6 bloquea incluso a un agente que sí quiera computar el gradiente reducido.
Comparten sólo el objeto: el término que la Proposición 6(iii) dice que el miope no
computa es exactamente el $D_\theta x^*$ que la Observación 6 muestra invisible en reposo
y la Proposición 10 muestra comprable sondeando. El algoritmo miope es, en este sentido
preciso, el agente que no sondea.

<!-- id: c73609a9-0bef-46a3-bbb4-838a22f3b944 -->
### K.7 El teorema de estabilidad local

<!-- id: d3eedbcc-131e-4d62-8af1-cc5caa667c09 -->
> **Teorema 1 (estabilidad local del juego lento).** Sea $\theta^*$ estacionario del campo
> lento promediado $\bar g$, con la estabilidad rápida local en $\theta^*$ —una rama $C^1$ de
> equilibrios rápidos con $\rho(D_xF)<1$ en un entorno de $\theta^*$, medido sobre la tangente de la hoja conservada cuando $W_v$ no es suprayectiva (K.1, K.4)—, y sea
> $J := J(\theta^*)$ el Jacobiano del juego (Lema 2). Para la ecuación lenta
> $\dot\theta = -\bar g(\theta)$:
> **(i)** si $J$ es **positivo-estable**, es decir
> $\kappa_0 := \min_{\lambda\in\mathrm{spec}(J)}\mathrm{Re}\,\lambda > 0$, $\theta^*$ es
> localmente exponencialmente estable: existen $\delta, c, \zeta > 0$
> tales que $\|\theta(0)-\theta^*\| < \delta$ implica
> $\|\theta(t)-\theta^*\| \le c\,e^{-\zeta t}\|\theta(0)-\theta^*\|$ para todo $t \ge 0$;
> **(ii)** si algún autovalor de $J$ tiene parte real negativa, $\theta^*$ es inestable;
> **(iii)** si $\min \mathrm{Re}\,\mathrm{spec}(J) = 0$, la linealización es inconclusa:
> deciden los términos de orden superior, como en el filo de la Proposición 4.
> *(Demostración: Apéndice K.17. Verificación mecánica: Apéndice O.)*

**Qué es y dónde se aplica.** Es el método indirecto de Lyapunov sobre la ecuación lenta; la
relación exacta con Ratliff, Burden y Sastry, con Mazumdar, Ratliff y Sastry y con Borkar
está en §6.2. $\kappa_0$ es el margen asintótico de estabilidad: la tasa $\zeta$ de (i) puede tomarse
tan cerca de $\kappa_0$ como se quiera, a costa de $c$. Es el margen de la regla que sigue jugando, como
$1-\rho$ el de la identidad (Apéndice B.3), y en el filo del Hopf de la Proposición 9 tiende a $0$. La verificación mecánica cubre el caso $2\times2$ completo y, en
dimensión general, el núcleo algebraico de (i): el certificado de Lyapunov y su tasa de
decaimiento, sin espectro de $J$. En dimensión general no están mecanizados (ii), con su paso de lo
linealizado a lo no lineal, ni la existencia de $P\succ0$, que es el teorema clásico de Lyapunov. La hipótesis la satisfacen la rama saciada de dos jugadores, en la
cuenca de su equilibrio calculado (K.4, cuarto aviso), y el mapa acoplado $F$ mismo con las
copias lentas vivas, relativa a la hoja de K.1, en las instancias de K.6. Fuera de ellas, véanse la Observación 7 y K.13.

**Puente iterado →ecuación diferencial (corolario del Teorema 1 con el Hecho 5).** Si además vale la estabilidad rápida
global alrededor de $\theta^*$, la Lipschitz global de los campos, los pasos decrecientes y la acotación casi segura, el iterado lento de la Definición 7 rastrea la ecuación diferencial $\dot\theta=-\bar g(\theta)$. Esas son las hipótesis del Hecho 5, y es **aquí**, no en el Teorema 1, donde se consumen. Los atractores locales de esa ecuación son candidatos legítimos al conjunto
invariante internamente encadenado-transitivo al que converge el iterado. El Hecho 5, por sí solo, no da una probabilidad positiva de que la convergencia ocurra cerca de un atractor
dado en particular en vez de otro conjunto invariante. En el caso (ii), el punto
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
> simultáneamente en todas y puede **minimizarse** sobre ellas. En $m=2$, cuando $bc>0$, el mínimo se
> alcanza y la cota optimizada **es exactamente** el autovalor. La holgura que queda en el
> caso $bc<0$ no es un defecto de la desigualdad: es la parte rotacional que ninguna elección de
> unidades puede tocar.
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

El mismo eje de signo decide, en la capa **rápida**, la robustez al retardo con que cada jugador lee
al **otro** (Apéndice K.13).

<!-- id: 78a3e7a6-a40a-4aa2-9fe9-3eea127c6366 -->
> **Definición 9 (Reina Roja rotacional).** Un punto estacionario $\theta^*$ está en
> **régimen Reina Roja rotacional** si $J(\theta^*)$ es no degenerado
> ($0 \notin \mathrm{spec}\,J$), no es positivo-estable, y todo autovalor con
> $\mathrm{Re}\,\lambda \le 0$ tiene $\mathrm{Im}\,\lambda \neq 0$: la estabilidad falla
> por **rotación**, no por silla. En el flujo linealizado, las componentes de
> $\delta\theta(t) = e^{-Jt}\,\delta\theta(0)$ sobre esos modos oscilan con amplitud
> constante o creciente: las reglas se persiguen y el juego lento no se asienta.

La Reina Roja a nivel de regla tiene tres partes probadas y una frontera declarada. **(a)** El régimen existe: la Proposición 9
lo exhibe en forma cerrada. **(b)** Por la Proposición 7, exige $A \neq 0$ (sin parte
adversarial no hay rotación) y $S_J \not\succ 0$ (la parte cooperativa no domina): ambas son
condiciones necesarias demostradas. **(c)** El umbral del juego lento de reglas no es un escalar
$\gamma$ un piso más arriba: es el **eje imaginario**. La convergencia del juego de reglas
se pierde cuando el espectro de $J$ lo cruza, y el análogo del filo $\gamma = 1$ es
$\min\mathrm{Re}\,\mathrm{spec}(J) = 0$. La frontera declarada: en el cruce exacto deciden
los términos no lineales (escenario tipo Hopf, no resuelto aquí), y lejos del régimen
local puede haber ciclos y caos de aprendizaje (Sato y Crutchfield, 2003). Nada de eso se
afirma como teorema.

<!-- id: 904a7afe-0941-4139-a577-6d118b197170 -->
> **Proposición 8 (las dos Reina Roja son formalmente independientes).** Sea la **Reina Roja
> escalar** la condición $\gamma=u'(v)>1$ del régimen de persecución (§3.1), y la **Reina Roja
> rotacional** la condición de la Definición 9. Existen instancias del marco que satisfacen la
> escalar sin la rotacional, y viceversa:
> ninguna implica la otra.
> *(Demostración: Apéndice K.24.)*

**Por qué son independientes, y no sólo que lo sean.** La Proposición 8 exhibe la
independencia con instancias; el motivo es estructural, y separa las dos condiciones por
**tipo matemático**. La condición de signo —la que la rotación requiere— es **de orden**:
con velocidades $\mathrm{vel}_P=f(e-p)$ y $\mathrm{vel}_E=g(e-p)$ para $f,g$
**cualesquiera** estrictamente crecientes, el criterio entero sale en forma de **secantes**,
sin derivadas, sin linealidad y sin constantes. La condición de magnitud es **métrica**:
constantes de Lipschitz, razones, normas. Ninguna puede implicar a la otra porque no viven
en la misma estructura. La Proposición 7(iii-bis) lo dice un piso más abajo: la de signo
es un **invariante** frente a cambios de unidades y la de magnitud no lo es.

**De dónde sale el signo.** De la geometría de persecución-huida, y sin maquinaria: los dos
jugadores responden a la **misma** brecha $(e-p)$ —el perseguidor la cierra, el que huye la abre—. Como $p$ entra **restando**, la respuesta cruzada del segundo lleva el signo dado vuelta. El producto de las dos ganancias cruzadas es negativo.
Lo es cualquiera sea la razón entre las dos respuestas: en Zenón, en la cinta y en la Reina Roja
escalar. El signo que la rotacional requiere lo da la persecución, no la Reina Roja escalar. Y no
alcanza: el par solo tiene determinante nulo y espectro real, y con la Reina Roja escalar escapa
sin girar.

**Y la condición de signo, en dimensión dos.** El Corolario 1 da el caso bilateral
—$\gamma<0$ vuelve imaginarios los autovalores $\pm\sqrt{ac}$—. En dimensión dos el enunciado
general es que **todo** régimen rotacional tiene las entradas fuera de la diagonal de signo
opuesto, porque la identidad de anillo
$(a-d)^2+4bc=(a+d)^2-4(ad-bc)$ hace que el criterio de antisimetría **sea** la condición de
discriminante. A partir de dimensión tres el signo de las entradas deja de decidir: la
permutación cíclica de tres coordenadas tiene todas sus entradas fuera de la diagonal no
negativas y autovalores complejos. Lo que sí vale en toda dimensión es la Proposición 7(iii)
—todo modo rotante exige parte antisimétrica no nula— y, como diagnóstico invariante, el
espectral de la Definición 9. *(Alcance: el criterio por discriminante es sobre un Jacobiano. Lo probado en forma de secantes es la versión sin derivadas, y pasar de una a otra pide
diferenciabilidad —en ese límite la monotonía estricta da $b\ge0\ge c$ no necesariamente
estricto, de modo que el signo puede degenerar a cero. Verificación mecánica: Apéndice O.)*

**El mismo patrón, dos escalas.** El caso bilateral con $\gamma<0$ del Corolario 1, arriba, es un
régimen rotacional que ya aparece en la capa **rápida**, y con el mismo requisito que el juego lento:
la parte antisimétrica de $M=\bigl(\begin{smallmatrix}0&1\\\gamma&0\end{smallmatrix}\bigr)$ vale
$\tfrac12(1-\gamma)\neq0$. Con $bc=\gamma<0$ ningún cambio de unidades la quita
(Proposición 7(iii-bis)). La Reina Roja de reglas es el mismo mecanismo un piso arriba: en
**ambas** escalas la rotación pide una parte antisimétrica que las unidades no pueden quitar
—$\gamma<0$ abajo, $bc<0$ en el Jacobiano del juego arriba—.

La Reina Roja escalar de §3.1 es una pendiente, $\gamma>1$, y con ella la rotacional comparte sólo
el nombre y la metáfora de Van Valen (1973). En el caso bilateral ($a=1$, Corolario 1) la escalar
se lee como un autovalor real que cruza $1$, con escape monótono u oscilatorio, no como un par
complejo que cruza el eje imaginario. Ahí el producto cruzado es $\gamma>0$, y un cambio de unidades
quita la parte antisimétrica entera. Lo que las une es un patrón, un piso de distancia: en ambas el
entorno reacciona al empuje propio, una vez al esfuerzo y otra a las reglas. Es un patrón
compartido, no la misma cantidad (Proposición 8).

La Reina Roja rotacional, en su forma **neutra** —el ciclo exacto de la Proposición 9—, es el
juego infinito de Carse (1986) a nivel de regla: las reglas nunca se congelan y exploran para
siempre. En el vocabulario de las dos libertades **continúa** con margen nulo: el ciclo está en la
banda central de destinos (§4.1), y el Nash reducido existe y sigue siendo estricto pero nunca se
alcanza (Proposición 9(vi)). La libertad-de-meta no tiene lectura ahí, porque el juego de reglas no
tiene una $\gamma$ escalar. Cualquier perturbación con $\mathrm{tr}\,S_J\neq0$ lo vuelve espiral
(Apéndice H.4). La escalar ($\gamma>1$) es cautiva en la meta ($\mathcal L<0$) y, en el caso
bilateral, no continúa: el campo gana y el jugador escapa (Corolario 1). La rotacional en espiral
**creciente**, que la Definición 9 también incluye, tampoco continúa. El mismo nombre cubre así
objetos distintos: uno se lee en el eje de la meta, el otro sólo en el de la continuación.

<!-- id: b08088d1-4d2d-4a3b-ab91-8ff7811608bb -->
### K.9 El caso lineal-cuadrático, resuelto por completo

El ejemplo mínimo no trivial: estados escalares, reglas escalares, y todo en forma
cerrada. La capa rápida es el juego afín de la Proposición 3 con pendientes fijas
$(\alpha_{\text{fast}}, \beta_{\text{fast}})$ —la física rápida— y las reglas como términos independientes: lo que cada
jugador inyecta por paso. Las energías libres son sorpresas gaussianas —el análogo lineal-cuadrático de
$-\ln Z$, no la instancia softmax, que no es cerrada—: la persona espera **encontrarse**
con el entorno (persecución) y el entorno espera **evitarla** en el punto opuesto
(anti-coordinación).

<!-- id: fd9648e7-6f62-40a1-921b-3c7b501027ff -->
> **Proposición 9 (persecución–evasión de reglas, forma cerrada).** Estados
> $x = (x_P, x_E) \in \mathbb{R}^2$, reglas $\theta = (\theta_P, \theta_E) \in \mathbb{R}^2$. Capa rápida, con $\alpha_{\text{fast}}, \beta_{\text{fast}}$ (pendientes fijas del acoplamiento rápido) y $|\alpha_{\text{fast}} \beta_{\text{fast}}| < 1$:
> $$x_P^{t+1} = \alpha_{\text{fast}}\,x_E^{t} + \theta_P, \qquad x_E^{t+1} = \beta_{\text{fast}}\,x_P^{t} + \theta_E.$$
> (Notación: $\alpha_{\text{fast}}, \beta_{\text{fast}}$ son las **pendientes de la capa rápida**; $\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$ es la **frecuencia angular del ciclo**; $x_i^{+}$ es el **próximo estado propio bajo la regla propia**, la actualización de la línea anterior evaluada en $i$.) Los objetivos propios son:
> $$\mathcal{F}_P(x;\theta_P) = \tfrac12\big(x_P^{+} - x_E\big)^2, \qquad
> \mathcal{F}_E(x;\theta_E) = \tfrac12\big(x_E^{+} + x_P\big)^2.$$
> Sea $\Delta_{\text{fast}} := 1-\alpha_{\text{fast}}\beta_{\text{fast}} \in (0,2)$ (medida de estabilidad de la capa rápida). Entonces:
> **(i)** la estabilidad rápida vale **globalmente**: para el mapa es la Proposición 3(ii)
> ($\rho = \sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|} < 1$, mapa afín), y para la ecuación rápida
> $\mathrm{spec}(M - I) = \{\pm\sqrt{\alpha_{\text{fast}}\beta_{\text{fast}}} - 1\}$ tiene partes reales negativas —la raíz es
> real si $\alpha_{\text{fast}}\beta_{\text{fast}} \ge 0$ y imaginaria pura si $\alpha_{\text{fast}}\beta_{\text{fast}} < 0$—. El equilibrio es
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
> $\mathrm{tr}\,J$, y la ecuación lenta $\dot\theta = -J\theta$ —lineal, de modo que el
> veredicto es **global**, no sólo local— tiene exactamente tres regímenes:
> - **convergente** ($\beta_{\text{fast}} - \alpha_{\text{fast}} < 2$): $J$ positivo-estable; toda trayectoria converge
>   exponencialmente a $\theta^*$ —en espiral si $(2+\alpha_{\text{fast}}-\beta_{\text{fast}})^2 < 8\Delta_{\text{fast}}$, en nodo si no—;
> - **ciclo exacto** ($\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$): $\mathrm{spec}(J) = \{\pm i\omega\}$ con
>   $\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$ (frecuencia angular del ciclo); toda trayectoria no trivial es una **órbita cerrada** (elipse)
>   de período $2\pi/\omega$: las reglas giran para siempre alrededor del equilibrio sin
>   alcanzarlo —régimen de **medida cero**, la frontera exacta entre convergente y
>   escape dentro de esta familia lineal-cuadrática, destruido por cualquier perturbación fuera de ella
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
y sin embargo el juego acoplado de gradientes deja de converger en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$. La desestabilización viene **enteramente** de la retroalimentación por el equilibrio rápido. Por el
Lema 2, $J_{PP}=1+(\alpha_{\text{fast}}-1)\beta_{\text{fast}}/\Delta_{\text{fast}}$: el $1$ es el Hessiano congelado, y el resto
—como todo $J_{PE}=(\alpha_{\text{fast}}-1)/\Delta_{\text{fast}}$— es la sensibilidad $\nabla^2_{\theta x}\mathcal{F}\cdot\partial x^*$, con
$\nabla^2_{\theta x}\mathcal{F}$ hecho de $(\alpha_{\text{fast}}-1)$ y $(1+\beta_{\text{fast}})$.

Es la patología de Mazumdar, Ratliff y Sastry (2020) —un Nash evitado por el juego de
gradientes— en forma cerrada. Y $\theta^*=0$ es ese Nash reducido por la Proposición 9(vi).

La capa rápida es estable en **todo** el rango ($|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$)
mientras la lenta cicla o escapa (Reina Roja rotacional): la estabilidad de la capa rápida y la
convergencia de las reglas son ejes distintos.

<!-- id: 2b5855b6-ad0b-4353-8827-975f214947e8 -->
> **Corolario 2 (las escalas se acoplan, versión lineal-cuadrática exacta).** Con
> $\rho:=\rho(M)=\sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|}$ (Proposición 3(i)) y $\Delta_{\text{fast}}=1-\alpha_{\text{fast}}\beta_{\text{fast}} =1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2$, la frecuencia del ciclo exacto (Proposición 9(iv),
> $\omega_{\text{cycle}}=\sqrt{2/\Delta_{\text{fast}}}$) satisface
> $$\omega^2\big(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\,\rho^2\big)=2 \quad\text{exactamente}.$$
> Para $\alpha_{\text{fast}}\beta_{\text{fast}}>0$ (rama admisible del ciclo, p. ej. $\alpha_{\text{fast}}\in(0,\sqrt2-1)$, $\beta_{\text{fast}}=\alpha_{\text{fast}}+2$),
> $\omega=\sqrt2\,(1-\rho^2)^{-1/2}\to\infty$ cuando $\rho\to1^-$: **las reglas giran cada
> vez más rápido exactamente cuando la capa rápida pierde su margen de continuación** —la
> instancia exacta de la cota de la Proposición 11(ii), $1/\sigma_{\min}(I-M)$, que aquí diverge como
> $(1-\rho)^{-1}$ porque $\det(I-M)=\Delta_{\text{fast}}$, mientras que la tasa exacta es
> $(1-\rho^2)^{-1/2}\sim(1-\rho)^{-1/2}$: la cota general captura la divergencia pero no
> es ajustada—; para $\alpha_{\text{fast}}\beta_{\text{fast}}<0$ el signo
> se invierte y un acoplamiento rápido oscilatorio **enlentece** el ciclo lento
> ($\omega=\sqrt2(1+\rho^2)^{-1/2}<\sqrt2$).
> *(Demostración: Apéndice K.20.)*

<!-- id: 1fdfbb65-9ca2-4814-9721-6ab2771000c3 -->
> **Corolario 7 (el juego reducido puede ser una silla donde el miope es estable).**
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
> *(Alcance: caso lineal-cuadrático, $n=1$; dimensión general no intentada. Verificación mecánica:
> Apéndice O.)*

**Extensión: (i), (ii) y (v) de Proposición 9 generalizan a reglas vectoriales, sin
conmutatividad.** Con $x_P,x_E,\theta_P,\theta_E\in\mathbb R^n$ y $A_{\text{fast}},C_{\text{fast}}\in\mathbb
R^{n\times n}$ en el papel de $\alpha_{\text{fast}},\beta_{\text{fast}}$: la relación
$\lambda^2=\alpha_{\text{fast}}\beta_{\text{fast}}$ de (i) generaliza a
$\mathrm{spec}(M)^2=\mathrm{spec}(A_{\text{fast}}C_{\text{fast}})$ **sin pedir que $A_{\text{fast}},C_{\text{fast}}$ conmuten** —de $A_{\text{fast}}q=\lambda_M p$,
$C_{\text{fast}}p=\lambda_M q$ sigue $A_{\text{fast}}C_{\text{fast}}p=\lambda_M^2p$ directamente—. Así, $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$
generaliza exactamente a $\rho(A_{\text{fast}}C_{\text{fast}})<1$. Con $P_{\text{fast}}:=(I-A_{\text{fast}}C_{\text{fast}})^{-1}$ y $Q_{\text{fast}}:=(I-C_{\text{fast}}A_{\text{fast}})^{-1}$, el punto
fijo y el Jacobiano lento de (ii) generalizan a
$$x_P^*=P_{\text{fast}}\theta_P+P_{\text{fast}}A_{\text{fast}}\theta_E,\quad x_E^*=Q_{\text{fast}}C_{\text{fast}}\theta_P+Q_{\text{fast}}\theta_E,\qquad
J=\begin{pmatrix}P_{\text{fast}}-Q_{\text{fast}}C_{\text{fast}}&P_{\text{fast}}A_{\text{fast}}-Q_{\text{fast}}\\P_{\text{fast}}+Q_{\text{fast}}C_{\text{fast}}&P_{\text{fast}}A_{\text{fast}}+Q_{\text{fast}}\end{pmatrix},$$
que reduce exactamente a la fórmula de (ii) cuando $n=1$ ($P_{\text{fast}}=Q_{\text{fast}}=1/\Delta_{\text{fast}}$, los
escalares siempre conmutan). $S_J$ y la parte antisimétrica $A$ de (v) generalizan sin cambios, definidos para
cualquier matriz cuadrada. **Lo que no generaliza**: la clasificación de tres regímenes
de (iv), que lee el signo de $\mathrm{tr}\,J$ —válido en $2\times2$ con $\det J>0$, pero
no a partir de $n\ge2$. Con $A_{\text{fast}}=-I$ y $C_{\text{fast}}=\begin{pmatrix}0&-1\\ 1/2&0\end{pmatrix}$
vale $\rho(A_{\text{fast}}C_{\text{fast}})=1/\sqrt2$ y $\mathrm{tr}\,J=2/3>0$, pero $J$ tiene un par de autovalores
de parte real $\approx-0{,}14$: el juego lento escapa con traza positiva. *(Verificación: cálculo directo,
para la relación espectral, el punto fijo y el contraejemplo; el Jacobiano sale del cálculo de (ii), sin mecanizar.)*

<!-- id: 130dc95a-5eaa-446b-bd87-9f18659b9f65 -->
### K.10 Cuatro regímenes cierran la estabilidad rápida de un jugador: uno de naturaleza distinta, tres condicionales

Cuatro instancias cierran la estabilidad rápida de un jugador con el entorno congelado, cada una
relajando un eje distinto de la instancia *softmax* real. Ninguna trata el mapa acoplado $F$ de la
Definición 7 (K.4):

| Eje relajado | Hipótesis | Alcance |
|---|---|---|
| **Núcleo** → atención bilineal (caso lineal-cuadrático, Prop. 9) | $\lvert\alpha_{\text{fast}}\beta_{\text{fast}}\rvert<1$ | **modelo distinto** (dos jugadores sin copia lenta), teorema incondicional |
| **Cableado** → promedio amortiguado Krasnoselskii–Mann/PageRank (K.3) | $T>\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ estricto (suficiente, no ajustado) | *softmax* real, un jugador |
| **Rama** → saciada $V_i=cW_q^\top C_i$, $c<0$ (Obs. 11) | paso $0<\eta<\eta^*$ + coercividad y $W_q$ invertible | Definición 1 exacta, un jugador |
| **Lazo** → canal lineal $V_i=W_vC_i$ disipativo (Prop. 24) | $W_{qv}+W_{qv}^\top\prec0$ con $W_{qv}=W_qW_v$, paso explícito + la misma coercividad y $W_q$ invertible | Definición 1 exacta, un jugador, **también con la copia lenta viva** (en tiempo continuo); contiene la fila anterior |

El **núcleo** relajado es atención bilineal pura, sin mapa de rasgos —no la versión kernelizada
de Katharopoulos et al. (2020): ver Apéndice K.2—, con energía libre cuadrática y Hessiano
constante en vez de dependiente del estado. Ahí la estabilidad rápida de un jugador y la Lipschitz
del campo lento quedan resueltas, la del campo rápido vale en compactos, y la acotación casi segura
salvo en el régimen de escape (Apéndice K.2). El umbral del **cableado** es suficiente y está probado **no ajustado**
(Apéndice K.3). La **rama** saciada (Observación 11, Apéndice K.13) pide, además del paso,
coercividad y $W_q$ invertible, porque ahí la recursión **es**, literalmente, descenso de gradiente
convexo. La coercividad pone una bola alrededor del origen dentro de $\mathrm{conv}\{C_i\}$, lo que ya
obliga a que $\{C_i\}$ genere afinmente $\mathbb R^d$ y a $R\ge d+1$.

La atadura saciada dice que la familia que se **agrega** es $cW_q^\top$ por la familia contra la
que se **compara**. La virtud y la condición dejan de ser lecturas independientes del entorno, así
que su buen comportamiento no es evidencia a favor de ninguna asignación de esos dos roles.

El cuarto régimen quita el reparo: basta que el **lazo** consulta–valor $W_{qv}=W_qW_v$ sea
disipativo, $W_{qv}+W_{qv}^\top\prec0$ (Proposición 24, Apéndice K.13). Es un cono **abierto** de
canales de valor, en el que $W_v$ y $W_q$ son independientes y la atadura es un solo rayo. Lo que la
Observación 11 usaba no era la estructura de gradiente sino la disipación. Sobre el par, con las
copias congeladas, canal lineal y acoplamiento recíproco, la Proposición 25 da la convergencia
global con los dos lazos disipativos y muestra que lo que falla es la unicidad. El mapa acoplado de
la Definición 7, y aun el campo **libre** con canal de valor **no lineal**, siguen abiertos (K.13).

> *(Verificación mecánica: Apéndice O.)*

<!-- id: 206afe49-5094-44db-ae7e-a29cb463f915 -->
### K.11 La Reina Roja tampoco se siente: se mide por protocolo

<!-- id: 813c0cf1-fba7-4044-809b-65eec9502e7d -->
> **Observación 6 (no-identificabilidad de $A$ a reglas quietas).** Fijado $\theta_0$,
> bajo la estabilidad rápida con $F$ contracción uniforme en $x$ (forma suficiente y verificable de la estabilidad rápida;
> cierta en el caso lineal-cuadrático), y con $G\neq0$ ($G$: la matriz apilada de bloques
> $\nabla^2_{\theta_X x}\mathcal{F}_X$, Proposición 11, Apéndice L; por la Proposición 11(i) la parte
> antisimétrica $A=\tfrac12(\Sigma-\Sigma^\top)$ viene enteramente de $\Sigma$, y el
> Hessiano $H$ no le aporta nada; si $G=0$ entonces $A\equiv0$ y no hay nada
> que identificar: la Reina Roja es imposible por esa misma proposición, no meramente
> invisible), y con al menos dos coordenadas de regla ($m\ge2$; con una sola, $A$ es $1\times1$ y
> vale $0$, así que no hay nada que ocultar), para cualquier $K\in\mathbb{R}^{n\times m}$ defínase
> $\tilde F(x;\theta):=F(x;\theta)+K(\theta-\theta_0)$. Entonces $\tilde F(x;\theta_0) =F(x;\theta_0)$ —capa rápida, punto fijo y toda observación en $\theta=\theta_0$,
> idénticos— pero $D_\theta\tilde x^*(\theta_0)=(I-D_xF)^{-1}(D_\theta F+K)$ recorre
> **todo** $\mathbb{R}^{n\times m}$ cuando $K$ lo hace. Por la Proposición 11(i): **$A$ —y
> por tanto $B_A$— es no identificable a partir de observación con las reglas quietas**.
> Si además $G$ tiene rango $m$, $\Sigma=G\,D_\theta\tilde x^*$ recorre todas las matrices
> $m\times m$ y el **régimen** tampoco se identifica: un juego de reglas observado en reposo
> no distingue un Nash cooperativo de una espiral Reina Roja aún no alcanzada. Es el principio de medición por
> perturbación (§3.2) un piso más arriba —allí cambiar la pendiente de $u$ en $v_0$ deja $u(v_0)$
> intacto y hace $\gamma=u'(v_0)$ arbitrario; aquí el mismo argumento, con
> $(v,u,\gamma)$ reemplazados por $(\theta,x^*,D_\theta x^*)$ —instancia
> $(p,q,f,x_0)=(m,n,x^*(\cdot),\theta_0)$ del principio general, Apéndice B.
> *(Demostración: Apéndice K.21.)*

Con $G$ de rango menor que $m$ el régimen puede quedar identificado aunque $A$ no lo esté. Con una
coordenada de regla por jugador y el bloque de $E$ en $G$ nulo, la segunda fila de $\Sigma$ es nula
para todo $K$. Entonces $J=H+\Sigma$ es triangular, su espectro es real en toda completación y la
Reina Roja rotacional es imposible, aunque $A$ recorra todos los valores.

<!-- id: ab937ad4-2858-4607-bfee-fe57377d74ea -->
> **Proposición 10 (test de dos niveles para la sensibilidad de reglas).** Bajo la estabilidad rápida y
> Lema 2: sondear $\theta'=\theta_0+\Delta e_l$ eje por eje, dejar reequilibrar la capa
> rápida (la estabilidad rápida lo garantiza), medir $x^*(\theta')-x^*(\theta_0)$. Por el teorema del valor medio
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

**Costos del protocolo.** Sobre el mapa acoplado $F$ entero, el protocolo no tiene sentido. Con
$W_v$ inyectiva y $-\ln Z$ sola, $J\equiv0$ (K.1) y el árbol devuelve siempre «degenerado», porque la
Definición 9 pide $0\notin\mathrm{spec}\,J$. Con *weight decay*, $J=\mu I$ y devuelve siempre
«atractor-fijo» en la regla nula, donde el sondeo sólo es posible si la capa rápida es estable en
ella (K.6, «La regla nula»). Relativo a la hoja de K.1 sí lo tiene, con reglas
$\overline W=W_q^\top W_k$, donde $J\neq0$; con reglas factorizadas y $d\ge2$ vuelve a ser degenerado en todo
estacionario no trivial, por el cero del gauge de rotación (Proposición 23(iii)). Sobre los objetos
reducidos que K.1 exime, también lo tiene.

El sondeo cuesta tiempo y excitación: espera la escala rápida (control dual, §3.2), y los bloques
cruzados $J_{XY}$ piden sondear a los dos jugadores (excitación persistente en $\Theta$). Con ruido
de martingala, la falta de sesgo es exacta sólo en el caso lineal (Proposición 2).

El estimador $\widehat B_A$ está ejecutado sólo en el caso lineal-cuadrático de la Proposición 9.
Con la capa rápida reequilibrada por iteración y un sondeo por eje, recupera
$A_{12}=(\alpha_{\text{fast}}-\beta_{\text{fast}}-2)/(2\Delta_{\text{fast}})$ con error menor que
$10^{-10}$, y el régimen leído de $\widehat J$ coincide con la Proposición 9(iv) en 447 de 447 pares
de pendientes: 441 convergentes, 2 sobre el ciclo y 4 de escape (medición; Material suplementario).
Ahí la capa rápida es afín y sin ruido, así que el cociente incremental es exacto a todo paso: el
error mide la tolerancia del punto fijo, y el límite $\Delta\to0$ no se ejerce. Se mide
$D_\theta x^*$; $G$ y $H$ se toman de la forma cerrada. Sobre la atención *softmax*, sin ejecutar.
Y donde la unicidad global falla (instancias multiestables con repertorios distintos, K.13) no hay un
$x^*(\theta)$ único que observar (la Observación 6 y la Proposición 10 lo suponen): el protocolo debe **nombrar la rama** que sondea, y
esa elección no está especificada.

<!-- id: c0a27da0-fb2e-43d7-a842-7c6a9484b984 -->
### K.12 Una función, dos escalas, tres fallos

**Una función, dos escalas.** Con las regiones dadas, todo lo que este apéndice prueba sobre un
jugador es una afirmación sobre una sola función convexa, $\ln Z$, o sobre su mínimo parcial
$L=\min_q\ln Z$:

| Escala | Objeto | Afirmación de convexidad | Consecuencia |
|---|---|---|---|
| Rápida | $\ln Z(q)$ | convexa; coerciva syss el origen es interior al casco | existencia y unicidad (Apéndice O) |
| Rápida | $\ln Z$ a lo largo de $\dot p=W_v\langle C\rangle_w$ | $\dot\varphi=\tfrac1T\langle C\rangle_w^\top W_{qv}\langle C\rangle_w$ | con $W_q$ invertible, atracción global con cualesquiera regiones admisibles si el lazo es disipativo, y sobre toda configuración admisible syss lo es, salvo el borde semidefinido (Proposición 24) |
| Rápida, dos jugadores | $\Phi=\ln Z$ de la unión (encuentro recíproco, contado una vez) | convexa en cada jugador, no conjuntamente; $\dot\Phi$ = suma de los dos lazos | convergencia global al conjunto de equilibrios con los dos lazos disipativos; varios mínimos = multiestabilidad (Proposición 25) |
| Lenta, primer momento | $L$ | constante en las reglas que sólo mueven $q$ | congelamiento (K.1) |
| Lenta, segundo momento | $L$ | convexa, $\nabla L=\langle ee^\top\rangle_{w^*}\succ0$ | desborde; reparado si la penalización la supera (Proposición 23(vi)) |
| Lenta, rayo de escala | $\ln Z$ en la temperatura inversa $s^k$ | $\varphi''\ge0$ (capacidad calorífica) | silla forzada syss $m\le k$; con $m>k$, mínimo syss $(m-k)T\langle\alpha\rangle_w>k\,\mathrm{Var}_w(\alpha)$ (Proposición 23(v)) |

Leído como un solo enunciado: cuando el lazo consulta–valor es disipativo, la capa rápida desciende
una función de partición logarítmica, que es su función de Lyapunov y es su potencial sólo en la
rama saciada; la capa lenta asciende su mínimo parcial. Cada obstrucción lenta es ese mínimo plano o convexo, y cada reparación es una
penalización que lo supera en curvatura. Con dos jugadores la misma función sigue sirviendo si
se cuentan una vez las regiones que comparten: el encuentro recíproco hace de la unión una sola
partición, y lo que el acoplamiento rompe es la convexidad conjunta, no el descenso.

**Tres modos de fallo, cada uno con su causa, y una rotación que no es un fallo.** Sobre la
familia de canal lineal, la estabilidad rápida global falla de tres maneras, con causas
disjuntas:

| Fallo | Causa | Dónde |
|---|---|---|
| ausencia | el origen fuera del casco de un banco: $\ln Z$ no es coerciva | Apéndice O, existencia |
| repulsor | un lazo con $W_{qv}+W_{qv}^\top\not\preceq0$ —salvo el borde semidefinido, alguna dirección con $u^\top W_{qv}u>0$— | Proposición 24(ii)–(iii) |
| multiestabilidad | el encuentro bilineal: $\Phi$ no es conjuntamente convexa | Proposición 25(iii), K.13 |

La rotación no es una cuarta: un par que gira mientras converge cumple la estabilidad rápida.
Tiene dos fuentes. Un encuentro no recíproco —aun con el mismo signo— deja al par sin $\Phi$
conjunta (Proposición 25(v)), y con él sin la prueba de convergencia, aunque en todo lo medido
el giro se amortigua. Y, con encuentro recíproco, un lazo propio disipativo pero no simétrico
hace girar a cada jugador por su cuenta (Proposición 25(iv) pide lazos simétricos; el
contraejemplo está mecanizado, Apéndice O). Es el mismo eje simétrico/antisimétrico ($S_J$/$A$) que
K.8 y la Proposición 7 trazan para el juego **lento**, y el signo de $bc$ es su lectura en el
canal escalar. Ninguna de las dos fuentes da un ciclo en la rama saciada del canal escalar: el
flujo contrae área y no hay órbitas periódicas para ningún acoplamiento (Proposición 25(vi)).
Lo que queda fuera es el canal de valor no lineal y las copias lentas vivas sobre el mapa
acoplado.

**El umbral de dimensión, dos veces.** «$m=2$ dócil, $m\ge3$ salvaje» (Theocharis, 1960) separa la
dinámica lenta de reglas y, por otro mecanismo, la multiplicidad de puntos fijos de la atención
(K.13). Como a $m=2$ la ecuación lenta no tiene caos acotado (Proposición 13, con estabilidad
rápida y estacionarios aislados), la ecuación lenta en su forma más rica pide $m\ge3$ reglas: una
condición necesaria, no suficiente. Es un patrón
cualitativo que comparten, no una misma cantidad.

**Dos resultados negativos.** Sobre el mapa acoplado $F$ con $W_v$ inyectiva, el campo lento miope de
$-\ln Z$ se anula en todo punto fijo, así que $J=0$, o $J=\mu I$ con *weight decay* (K.1). Lo que este apéndice cierra vive sobre objetos reducidos o relativos a la hoja de K.1, donde el Teorema 1(i) tiene
una instancia demostrada (K.6). Y dos hipótesis del puente están **refutadas** en su mitad lenta: la
acotación casi segura sin *weight decay*, y la Lipschitz global con o sin él (K.4, K.13). No falta
verificarlas: está verificado que no valen sobre todo el espacio de reglas. Con *weight decay*, el
campo es Lipschitz en toda caja y los iterados quedan acotados por encima de un umbral explícito (K.4).

<!-- id: d3f44503-e8a3-4e51-82aa-44daca37d41d -->
### K.13 Verificación de las cuatro hipótesis del puente para la atención *softmax*

La primera hipótesis importa para las dos libertades, no sólo para el puente. La pendiente $\gamma$ es
la de la curva de reacción del entorno (§3.2), y cada punto de esa curva es el equilibrio del entorno
ante un esfuerzo dado; $|\lambda|$ se lee en un equilibrio (Definición 5). Sin equilibrio del entorno
no hay curva de reacción, y sin ella no hay $\gamma$ que medir.

| Hipótesis | Estado | Comentario |
|---|---|---|
| **Estabilidad global de la capa rápida** ($x^*(\theta)$ único, globalmente asintóticamente estable, $\rho(D_xF)<1$) | **Falsa en instancias (K.12: ausencia, repulsor, multiestabilidad); local, teorema (K.4; Teorema 1); un jugador con canal lineal: decidida por el signo del lazo (Proposición 24); el par con copias congeladas y encuentro recíproco: Proposición 25 (◐); sobre $F$ con copias vivas, abierta, no refutada.** | La Proposición 4 da el criterio local ($\rho(D_xF)<1$); las Observaciones 7–9 lo evalúan y en el punto canónico $V=C$, con $W_q=I$, dan repulsor. |
| **Lipschitz global de $h,g$** | **Mitad rápida condicional; mitad lenta FALSA** | $F\in C^\infty$, así que es Lipschitz en compactos. **Rápida**: con las regiones fijas la global vale en general, porque el Jacobiano $(1/T)\,\mathrm{Cov}_w(V,C)\,W_q$ está acotado (los pesos suman $1$ y las regiones son finitas). Con las regiones leídas del estado del otro, las valencias $(W_qp)^\top(W_ke_j)$ son bilineales en el par y la derivada crece con $\Vert x\Vert$: la global **no está probada**. Bajo *small-gain* las sensibilidades acotadas **son** las constantes pedidas, pero la instancia saciada viola la forma por bloques en 20 de 24 instancias y la cumple en 4 (Apéndice O). **Lenta, falsa**, no abierta: las valencias son bilineales en $\theta$, la energía es un *log-sum-exp* de $W_q^\top W_k$ compuesto con un mapa **cuadrático**, y el Jacobiano crece cuadráticamente; en $R=2$ el campo es $k\tanh(qk)$ y sobre el rayo $(u/n,n)$ el cociente de Lipschitz crece como $n^2$. El *weight decay* **no** lo repara. Sobrevive la versión por cajas, con constante explícita (mecanizado, Apéndice O). |
| **Pasos decrecientes**, $b_k/a_k\to0$ | **No se cumple** | El sistema usa pasos **constantes** $(\eta,\eta_s)$. El *tracking* discreto→ecuación diferencial no depende de los pasos decrecientes: el Apéndice K.14 lo prueba directo para pasos constantes, en horizonte finito y condicional a la estabilidad rápida local y uniforme. |
| **Acotación casi segura** de iterados | **Rápida: ⊢ (acotada en la bola / bajo *small-gain*). Lenta: sin piso** | La conducta $b$ es acotada (promedio convexo de $V$) y en la bola de la estabilidad rápida local la órbita rápida queda acotada. La mitad **lenta** no tiene piso sin regularizar, y el *weight decay* lo restaura por encima de $\mu>\sup_k\Vert p_k\Vert R_E/T$ (K.4); dentro de la cuenca, en horizonte finito, los iterados quedan en un tubo alrededor de la trayectoria lenta si los rápidos quedan en la bola de la estabilidad rápida local (K.14); en horizonte infinito, abierta. |

**Un solo criterio, siete instancias.** Las observaciones que siguen no son resultados
independientes: todas leen el signo del **mismo** objeto. Por la identidad de
fluctuación-disipación (Apéndice C), en un punto fijo $p^*$ el Jacobiano de la conducta es
$D_pb(p^*)=(1/T)\,\mathrm{Cov}_{w(p^*)}(V,C)\,W_q$. Así, la recursión
$p_{t+1}=p_t+\eta\,b(p_t)$ es localmente exponencialmente estable si el espectro de
$I+(\eta/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q$ cae en el disco unidad abierto, e inestable si sale de él;
en el círculo decide el resto no lineal. Una condición suficiente: parte simétrica de $\mathrm{Cov}_{w(p^*)}(V,C)W_q$ definida negativa, con $\eta$ por debajo del umbral correspondiente. Cada observación de abajo instancia ese criterio en una familia
distinta de virtudes $V$:

| Instancia | Familia $V$ | Veredicto |
|---|---|---|
| Observación 7 | $R=2$, $C_\pm=\pm1$, $V_\pm$ libres | signo de $V_+-V_-$; criterio exacto local del mapa, global con $\eta L<2$, existencia incluida |
| Observación 9 (más abajo) | $R$ general, $d=1$ | $\mathrm{Cov}_w(V,C)<0$, con umbral en $\eta$ |
| Observación 8 | $V=C+\Delta$, $\sum_iV_i=0$ | el signo persiste en una bola explícita (Cauchy-Schwarz) |
| "Multiplicidad a $R\ge3$" (su caso $V=C$) | $V=C$, $W_q=I$ | $\mathrm{Cov}_w(C,C)\succeq0$: nunca atractor |
| Observación 11/19 | $V_i=cW_q^\top C_i$, $c<0$ | definida negativa por construcción; **y** convexidad, que además da la conclusión **global** |
| Proposición 24 | canal lineal $V_i=W_vC_i$ (clave y valor del mismo token) | $W_{qv}+W_{qv}^\top\prec0$ con $W_{qv}=W_qW_v$: conclusión **global** sin atadura, con recíproca; contiene la fila anterior como el rayo $W_v=cW_q^\top$ |
| Proposición 25 | dos jugadores, canal lineal, encuentro recíproco | los dos lazos disipativos: convergencia **global** del par al conjunto de equilibrios (◐: LaSalle sin mecanizar), sin unicidad (una silla por mínimo de más); por turnos, sin cota de paso conjunta; sin reciprocidad —aun con el mismo signo—, rotación: sin ciclos en el canal escalar (teorema), amortiguada en todo lo medido |

Las tres últimas filas son las únicas cuya conclusión excede el criterio local. En la
Observación 11 la convergencia global viene de convexidad (cocoercividad de Baillon–Haddad y
monotonía fuerte en bolas), no del signo de la covarianza; en la Proposición 24, de la
**disipación** del lazo consulta–valor, sea o no $b$ un gradiente.

<!-- id: f642847a-f06b-420c-9f9a-ce45ff377422 -->
> **Proposición 24 (la energía libre es la función de Lyapunov de la capa rápida; el lazo
> consulta–valor decide su signo).** Sea un jugador con regiones dadas $\{C_i\}$ **admisibles** —con
> $0\in\mathrm{int}\,\mathrm{conv}\{C_i\}$, lo que ya obliga a que $\{C_i\}$ genere afinmente el espacio—; canal
> de valor lineal $V_i=W_vC_i$ —acá $W_v\in\mathbb R^{d_p\times d}$ actúa sobre la clave;
> en la notación de la Definición 1, donde actúa sobre la región, el canal es $W_vW_k$—; consulta $W_qp/T$ con $W_q$ invertible; y
> $\varphi(p):=\ln Z(W_qp/T)$ su log-partición —salvo signo y escala, la energía libre del
> Apéndice C, $\varphi=-\mathcal F/T$—, convexa y con mínimo único en el equilibrio
> rápido $p^*$ (Apéndice O). Sea $W_{qv}:=W_qW_v$ el **lazo** consulta–valor —en la notación de K.1,
> $W_{qv}=W_k^\top W_qW_v$: el circuito consulta–clave (QK) compuesto con el circuito salida–valor (OV) (Elhage et al., 2021) y
> cerrado sobre sí mismo—. A lo largo de $\dot p=b(p)$,
> $$\dot\varphi=\tfrac1T\,\langle C\rangle_w^\top W_{qv}\,\langle C\rangle_w .$$
> **(i) Rama disipativa.** Si $W_{qv}+W_{qv}^\top\prec0$, $\varphi$ es función de Lyapunov estricta y
> $p^*$ es **globalmente asintóticamente estable**. Para la recursión
> $p_{t+1}=p_t+\eta b_t$ vale lo mismo bajo el umbral explícito
> $\eta/T<\min\{c_{qv}/(2\Vert W_{qv}\Vert^2R_C^2),\,1/(2\Vert W_{qv}\Vert R_C^2)\}$, con
> $c_{qv}:=-\lambda_{\max}\bigl(\tfrac12(W_{qv}+W_{qv}^\top)\bigr)$ y $R_C:=\max_i\Vert C_i\Vert$.
> **(ii) Rama expansiva.** Si $W_{qv}+W_{qv}^\top\succ0$, $\varphi$ crece estrictamente fuera de $p^*$.
> Y basta $W_{qv}+W_{qv}^\top\succeq0$ para que ninguna órbita que arranque fuera de $p^*$ se le
> acerque, para **todo** paso $\eta>0$.
> **(iii) Recíproca.** Si $u^\top W_{qv}u>0$ para algún $u$, existe una configuración admisible de regiones
> cuyo equilibrio es linealmente inestable. Por lo tanto la estabilidad rápida global es
> uniforme sobre las configuraciones admisibles de regiones **syss** $W_{qv}+W_{qv}^\top\prec0$, salvo el borde
> semidefinido.
> **(iv) La copia lenta no la rompe.** Con la auto-destilación de §2.2 en tiempo continuo
> ($\eta$ absorbida en $W_v$), $\dot p=\lambda'(p'-p)+b$, $\dot p'=\beta_P(p-p')$, la función
> $\varphi_{\mathrm{par}}:=\varphi(p)+(\lambda'/\beta_P)\,\varphi(p')$ cumple
> $$\dot\varphi_{\mathrm{par}}=\tfrac1T\,\langle C\rangle_w^\top W_{qv}\langle C\rangle_w-\lambda'\,\bigl\langle p-p',\,\nabla\varphi(p)-\nabla\varphi(p')\bigr\rangle\;\le\;0,$$
> y con $W_{qv}+W_{qv}^\top\prec0$ el par $(p^*,p^*)$ es globalmente asintóticamente estable para todo
> $\lambda'\ge0$ y todo $\beta_P>0$.
> *(Verificación mecánica: Apéndice O.)*

*Demostración.* Por la identidad de familia exponencial, $\nabla\varphi=W_q^\top\langle
C\rangle_w/T$, y $\dot\varphi=\nabla\varphi\cdot W_v\langle C\rangle_w$ es la fórmula. (i)
$\dot\varphi\le-(c_{qv}/T)\Vert\langle C\rangle_w\Vert^2$, y con la cota del subnivel de abajo,
$\dot\varphi\le-(c_{qv}\nu/T)(\varphi-\varphi^*)$: la brecha cae exponencialmente, y como
$\nu\Vert q-q^*\Vert^2\le4(\varphi-\varphi^*)$ —convexidad en el punto medio y monotonía fuerte
ahí—, también la distancia, con la estabilidad incluida. En tiempo
discreto la consulta se mueve en $(\eta/T)W_{qv}g$, con $g=\langle C\rangle_w$, y la valencia de la
región $i$ en $x_i=(\eta/T)\langle W_{qv}g,C_i\rangle$, con $|x_i|\le(\eta/T)\Vert W_{qv}\Vert R_C^2\le\tfrac12$.
De $e^x\le1+x+2x^2$ para $x\le\tfrac12$ —que sale de $e^{-x}\ge1-x$— y de $\ln y\le y-1$,
$$\varphi(p_{t+1})\le\varphi(p_t)+\tfrac{\eta}{T}\,g^\top W_{qv}g+2\max_ix_i^2\le\varphi(p_t)-\tfrac{\eta}{T}\Bigl(c_{qv}-\tfrac{2\eta}{T}\Vert W_{qv}\Vert^2R_C^2\Bigr)\Vert g\Vert^2 .$$
Como $\varphi$ baja en cada paso, la órbita no sale del subnivel
$\{\varphi\le\varphi(p_0)\}$. Y el subnivel es acotado: en la consulta $q=W_qp/T$, si la bola de
radio $r_C$ está en $\mathrm{conv}\{C_i\}$, toda dirección $u$ ve una región con
$\langle u,C_i\rangle\ge r_C\Vert u\Vert$. Con $w^*$ los pesos del equilibrio,
$\varphi(q)-\varphi(q^*)\ge\ln w_i^*+\langle q-q^*,C_i\rangle$.
Ahí las valencias relativas $x_i=\langle q-q^*,C_i\rangle$ quedan acotadas por algún $L$, y de
$x(e^x-1)\ge e^{-L}x^2$ sale $\langle g(q),q-q^*\rangle\ge\nu\Vert q-q^*\Vert^2$ con
$\nu=e^{-2L}r_C^2\min_iw_i^*$; con la convexidad y Cauchy–Schwarz,
$\varphi(q_t)-\varphi(q^*)\le\Vert g_t\Vert^2/\nu$. El decremento es entonces una fracción fija de la
brecha $\varphi(q_t)-\varphi(q^*)$, que es $\ge0$ porque un equilibrio es el mínimo global, y
$p_t\to p^*$ a tasa geométrica. No hacen falta cocoercividad, Opial ni compacidad. (ii) Por convexidad, $\varphi(p+\Delta)\ge\varphi(p)+\nabla\varphi\cdot\Delta$
(que es $e^x\ge1+x$), y $\nabla\varphi\cdot\Delta=(\eta/T)\,g^\top W_{qv}g\ge0$, sin cota de paso;
de ahí que $\varphi$ no baje nunca a lo largo de la órbita, y con $W_{qv}+W_{qv}^\top\succ0$ sube
estrictamente mientras $g\neq0$. Fuera del equilibrio $\varphi(p_0)>\varphi(p^*)$, y cerca de él
$\varphi(q)-\varphi(q^*)\le e^LR_C^2\Vert q-q^*\Vert^2$, de $e^x-1-x\le x(e^x-1)\le e^Lx^2$: una órbita
que se acercara a $p^*$ haría bajar a $\varphi$. (iii) Sea $a:=W_{qv}u$ y
$\mu:=u^\top W_{qv}u>0$ (así $a\neq0$). Las regiones son $\pm u$ y $\pm g_j$, con
$g_j:=e_j-(a_j/\Vert a\Vert^2)\,a$ —los ejes proyectados fuera de $a$; alguno puede ser nulo, siempre en $d=1$, y una región nula repetida es legítima—. Son centradas, así que
la consulta nula es el equilibrio —con $p=0$ la partición no ve a las regiones y
$b(0)=W_v\bar C=0$—. Su segundo momento es
$\Sigma_C=\bigl(uu^\top+I-aa^\top/\Vert a\Vert^2\bigr)/(d+1)$, definido positivo, de modo que
llenan el espacio. Entonces $\Sigma_Ca=\mu\,u/(d+1)$ y $W_{qv}\Sigma_Ca=\mu\,a/(d+1)$: con
$y:=W_vu\neq0$, el Jacobiano local $(1/T)W_v\Sigma_CW_q$ manda $y$ a $\mu\,y/((d+1)T)$, así que
$D_pF(0)$ tiene el autovalor exacto $1+\eta\mu/((d+1)T)>1$ para **todo** paso $\eta>0$. Es un
autovector explícito, sin límite y sin teorema espectral. (iv) La identidad es expansión directa. El segundo término es $\ge0$
porque el gradiente de una función convexa es monótono, y se anula con $\langle C\rangle_w=0$
sólo si $p=p'$, por convexidad estricta. Para la estabilidad global, como el segundo término es
$\le0$ en todo punto, $p$ no sale del subnivel de $\varphi_{\mathrm{par}}(p_0,p'_0)$. La distancia de la copia, $D=\Vert p'-p^*\Vert^2$, cumple $\dot D\le-\beta_PD+\beta_P\Vert p-p^*\Vert^2$ y queda acotada. Y con la cota de arriba, $\varphi_{\mathrm{par}}-\varphi_{\mathrm{par}}(p^*,p^*)+kD$, con
$k>0$ chico, decae como $e^{-ct}$ para algún $c>0$, para todo $\lambda'\ge0$. $\square$

*Lectura.* El cuasi-equilibrio estacionario de Lewin, el nivel al que las fuerzas del campo
devuelven, es aquí el mínimo de $\varphi$: con el lazo disipativo, la persona y su copia lenta
vuelven a él con cualquier rigidez de identidad $\lambda'$, en tiempo continuo.

**Lo que reorganiza.** La Observación 19 (más abajo) ensancha localmente el rayo de la
Observación 11. La rama expansiva de la Observación 11, la rama $V_+>V_-$ de la Observación 7 en su
caso de canal lineal, $V_++V_-=0$ —su testigo $V_\pm=\pm1$—, y la fila "$V=C$: nunca atractor" son la parte (ii). Queda
fuera el campo libre **no lineal** en las claves —el $V_\pm$ libre de las Observaciones 7–8 con
$V_++V_-\neq0$—; las regiones **acopladas**, que sobre el mapa $F$ son el estado del otro, las trata
la Proposición 25. La
log-partición como energía de la atención es de Ramsauer et al. (2020), que también hacen pasar
las virtudes por la clave y prueban la convergencia de la actualización de reemplazo de Hopfield. La Proposición 24 trata la actualización aditiva de la Definición 1, con el lazo sin simetría, y
agrega la recíproca (iii) y la copia lenta (iv). El otro precedente es la lectura de la
autoatención como sistema de partículas (Geshkovski, Letrouit, Polyanskiy y Rigollet, 2023a,
2023b), donde el comportamiento a tiempo largo lo
decide el espectro de la matriz de valores y aparece estructura de gradiente bajo hipótesis
de simetría. Lo que la Proposición 24 agrega, para una consulta frente a claves fijas y sin
normalización, es que basta la **disipación** del lazo, sin simetría, con recíproca exacta.
Leída como una capa iterada con pesos atados sobre un contexto fijo, es además un resultado de
**equilibrio implícito**. Los modelos de equilibrio profundo (Bai, Kolter y Koltun, 2019) aplican
esa iteración a *transformers* sin garantía de convergencia. Las redes de equilibrio de operador
monótono (Winston y Kolter, 2020) la garantizan parametrizando el operador lineal con parte
simétrica definida negativa y parte antisimétrica libre —la forma exacta del cono disipativo—,
para no linealidades de tipo ReLU y por partición de operadores. Lo que se agrega acá es la
*softmax*, con $\ln Z$ como certificado, la recíproca sobre contextos y la copia lenta.

Parametrizar el lazo de una cabeza iterada como $W_{qv}=-(\Xi^\top\Xi+\varepsilon I)+(\Upsilon-\Upsilon^\top)$,
con $\Xi,\Upsilon$ matrices libres y $W_q$ invertible, garantiza convergencia a un único punto fijo
sobre cualquier contexto con el origen interior al casco de las claves. En tiempo continuo vale sin
más; para la cabeza iterada, con el paso bajo el umbral de (i), que depende del contexto por $R_C$.

**Dos jugadores.** Sobre el mapa acoplado la energía libre de cada jugador ya no sirve sola: sus
regiones incluyen el estado del otro, que se mueve. Sirve otra función, que no es la suma de las
dos. En la instancia de K.13 cada jugador lee al otro como una región más, y el **encuentro**
—el producto interno entre los dos estados— entra en las dos particiones. Si los dos lo puntúan
con el mismo número, se lo cuenta una vez y todas las regiones comparten una partición.

<!-- id: 2e8d8441-42ff-4aee-bd64-5b577bfb0c8e -->
> **Proposición 25 (dos jugadores, una energía libre; con lazos simétricos, la reciprocidad excluye la rotación).**
> Sean dos jugadores con estados $p,e$, bancos propios $\{c_i\}$ y $\{d_j\}$ con el origen
> interior a cada casco, y cada uno leyendo al otro como una región más: logits
> $p^\top Mc_i$ y $p^\top Me$ para $P$, $e^\top Nd_j$ y $e^\top Np$ para $E$, y canales de valor
> lineales $\dot p=W_P\bar g_P$, $\dot e=W_E\bar g_E$, con $\bar g_X$ el centroide de Gibbs de las
> regiones de $X$ —su banco más el otro—. Llámese **recíproco** al acoplamiento si $N=M^\top$:
> los dos puntúan el encuentro con el mismo número $p^\top Me$ (el circuito QK de $E$ es el de
> $P$ traspuesto). Sea
> $$\Phi(p,e):=\ln\Bigl(\textstyle\sum_i e^{p^\top Mc_i}+\sum_j e^{e^\top M^\top d_j}+e^{p^\top Me}\Bigr)=\ln Z,$$
> la log-partición de la **unión** de los dos repertorios más el encuentro, y $Z_P$, $Z_E$ las
> particiones propias de cada jugador (su banco más el encuentro), de modo que
> $Z=Z_P+Z_E-e^{p^\top Me}$. Con acoplamiento recíproco y $M$ invertible:
> **(i) Identidad.** $\partial_p\Phi=(Z_P/Z)\,M\bar g_P$ y $\partial_e\Phi=(Z_E/Z)\,M^\top\bar g_E$; a lo
> largo del flujo acoplado
> $$\dot\Phi=\tfrac{Z_P}{Z}\,\bar g_P^\top W_{qv}^P\,\bar g_P+\tfrac{Z_E}{Z}\,\bar g_E^\top W_{qv}^E\,\bar g_E,\qquad W_{qv}^P:=M^\top W_P,\quad W_{qv}^E:=MW_E :$$
> el lazo de cada jugador (Proposición 24), pesado por la parte de la partición conjunta que
> ese jugador posee, y ningún término cruzado. Equivalentemente, con $\varphi_P:=\ln Z_P$ el
> costo propio de $P$ y $Z_E^{\circ}:=\sum_j e^{e^\top M^\top d_j}$ el banco propio de $E$, que no
> depende de $p$, $\Phi=\ln\bigl(e^{\varphi_P}+Z_E^{\circ}\bigr)$: con $e$ fijo, $\Phi$ sube y baja
> con el costo propio de $P$, y lo mismo para $E$. El juego es un **juego de potencial ordinal**
> en el sentido de Monderer y Shapley (1996), con potencial $\Phi$.
> **(ii) Existencia y convergencia global al conjunto de equilibrios.** $\Phi$ es coerciva —por el origen interior a cada
> casco—, y para cualesquiera $W_P,W_E$ invertibles existe un equilibrio conjunto: el mínimo de
> $\Phi$. Si además $W_{qv}^P+(W_{qv}^P)^\top\prec0$ y $W_{qv}^E+(W_{qv}^E)^\top\prec0$, $\Phi$ decrece estrictamente
> fuera de los equilibrios; toda órbita es acotada y su
> conjunto $\omega$-límite está hecho de equilibrios. El juego rápido acoplado **no tiene
> órbitas periódicas**. Actualizando **por turnos** —$P$ con $e$ fijo, después $E$ con el nuevo
> $p$—, todo paso propio que baja el costo propio baja $\Phi$, sin cota de paso conjunta.
> **(iii) La unicidad falla por una sola causa, y deja una huella.** $\Phi$ es convexa en $p$ y
> en $e$ por separado, pero no conjuntamente, porque el encuentro es bilineal; puede tener
> varios mínimos locales. Cada mínimo de más trae un punto crítico que no es mínimo: dos
> mínimos locales estrictos de una $\Phi$ coerciva fuerzan un tercer punto crítico de tipo
> paso de montaña, y si $\Phi$ es de Morse, $\sum(-1)^{\mathrm{índice}}=1$ sobre todos sus
> puntos críticos.
> **(iv) Rama saciada.** Si además $W_{qv}^P$ y $W_{qv}^E$ son simétricas —y disipativas, como en (ii)— —sin esa condición la
> conclusión de espectro real es falsa aun con encuentro recíproco: un lazo propio disipativo
> con parte antisimétrica ya hace girar a su jugador—, el campo es
> $-\mathcal P(x)\nabla\Phi$ con $\mathcal P\succ0$ diagonal por bloques, y en todo equilibrio
> el Jacobiano $-\mathcal PH$, $H=\nabla^2\Phi$, es semejante a $-\mathcal P^{1/2}H\mathcal P^{1/2}$: en
> las unidades $\mathcal P^{1/2}$ los bloques propios y cruzados son **simétricos**, el espectro
> es **real**, un equilibrio no degenerado es estable syss es mínimo local de $\Phi$, y el
> umbral de paso del mapa es exactamente $\eta_0=2/\lambda_{\max}(\mathcal P^{1/2}H\mathcal P^{1/2})$.
> **(v) Reciprocidad, no signo.** Si $E$ puntúa el encuentro con $c$ veces la puntuación de
> $P$, no hay $\Phi$ conjunta salvo en $c=1$. En la rama saciada, el encuentro entra en el centroide de cada jugador
> **dos veces**, como lugar —la región es el estado del otro— y como puntuación —su logit—;
> en el canal escalar —un estado por jugador y $M=g$ un número—, en un equilibrio, el producto de los dos acoplamientos cruzados tiene el
> signo de $c\,(1+g\,pe)(1+cg\,pe)$. Con $c=1$ es un cuadrado; con $c\neq1$ es negativo en una
> ventana de $pe$ **aunque $c>0$**, y ahí el espectro puede ser complejo. Con $c=-1$
> (persecución–huida) y bancos isótropos, la linealización en el punto simétrico es
> $-\bigl(\begin{smallmatrix}hI&gI\\-gI&hI\end{smallmatrix}\bigr)$, de espectro $-h\pm ig$.
> **(vi) Girar no es ciclar.** En la rama saciada ($M=I$, $W_P=W_E=-I$, el campo $-\bar g$), el
> bloque propio de cada jugador es la covarianza de sus regiones
> bajo su propia atención, así que la traza del Jacobiano es $-\mathrm{tr}\,\mathrm{Cov}_P-\mathrm{tr}\,\mathrm{Cov}_E<0$
> para **todo** acoplamiento: el flujo contrae volumen. En el canal escalar, un estado por
> jugador, eso excluye órbitas periódicas para cualquier $c$, recíproco o no.
> *(Verificación mecánica parcial, Apéndice O: la identidad, el paso de descenso y el reescalado. La
> existencia del mínimo, el paso al límite, el conteo de (iii) y Bendixson se demuestran abajo con
> teoremas clásicos que no están mecanizados.)*

*Lectura.* Es, como teorema, la frase de origen del marco: el entorno es un segundo jugador. Cuando
los dos puntúan el encuentro con el mismo número, juegan un solo juego, con una sola energía libre:
con los lazos disipativos convergen, quizás a lugares distintos, y con lazos simétricos ni siquiera
giran. El juego adversarial puro, que puntúa el encuentro con el signo opuesto ($c=-1$,
persecución–huida), no tiene energía libre conjunta y gira; en todo lo medido, el giro se amortigua.

*Demostración.* (i) La derivada del término de banco y la del encuentro en $p$ suman
$\sum_ie^{p^\top Mc_i}Mc_i+e^{p^\top Me}Me=Z_P\,M\bar g_P$, y se divide por $Z$; igual en $e$. En
$\dot\Phi=\partial_p\Phi\cdot\dot p+\partial_e\Phi\cdot\dot e$ no aparecen términos cruzados
porque el encuentro es **un** logit visto desde los dos lados: lo que mueve $e$ en él entra por
$\partial_e\Phi$, que es el centroide propio de $E$. (ii) Como $\ln Z$ domina cada logit,
$\Phi\ge\max_i\langle M^\top p,c_i\rangle\ge r_P\,\sigma_{\min}(M)\Vert p\Vert$ con el origen
interior al casco, y lo mismo en $e$: $\Phi$ es coerciva y sus conjuntos de nivel son
compactos, así que $\Phi$ alcanza su mínimo; en él $\nabla\Phi=0$, es decir $\bar g_P=\bar g_E=0$,
que con $W_P,W_E$ invertibles es un equilibrio del par. $\dot\Phi\le0$, con igualdad syss $\bar g_P=\bar g_E=0$, que con $W_P,W_E$
invertibles es un equilibrio; LaSalle concluye. Por turnos: con $e$ fijo, $Z_E^{\circ}$ no cambia
y $\ln(\,\cdot\,+Z_E^{\circ})$ es creciente, así que bajar $Z_P$ baja $\Phi$; después lo mismo con
los papeles cambiados. El incremento bilineal $\Delta p^\top M\Delta e$, que obliga a la cota de
paso sobre el conjunto de nivel, aparece sólo cuando los dos se mueven a la vez. (iii) El
Hessiano del logit del encuentro es
$\bigl(\begin{smallmatrix}0&M\\M^\top&0\end{smallmatrix}\bigr)$, indefinido. $\Phi$ es coerciva, así
que cumple Palais–Smale, y el teorema del paso de montaña (Ambrosetti y Rabinowitz, 1973) da el
tercer punto crítico; el conteo es Poincaré–Hopf para un campo gradiente que apunta hacia afuera
en una esfera grande. (iv) De (i),
$\dot p=-(Z/Z_P)M^{-\top}(-W_{qv}^P)M^{-1}\partial_p\Phi$, simétrico definido positivo por bloque. En un
equilibrio $\nabla\Phi=0$, así que la derivada de $\mathcal P$ no contribuye y $J=-\mathcal PH$.
Conjugar por la diagonal por bloques $\mathcal P^{1/2}$ conserva cuál bloque es propio y cuál
cruzado, y vuelve simétricos a los dos. Los autovalores de $I-\eta\mathcal PH$ son
$1-\eta\mu$ con $\mu$ real, y el primero en salir del disco lo hace por $-1$ en
$\eta=2/\mu_{\max}$. En la rama saciada, por la ley de inercia de Sylvester, el índice de
Morse de un equilibrio es su número de direcciones inestables. (v) Derivando el centroide de
$P$ respecto de $e$, con $\pi_X$ el peso que la atención de $P$ pone en el encuentro: la región $ge$ aporta $\pi_Xg$ y su logit $p\cdot ge$ aporta
$\pi_Xg\,(ge-\bar g_P)p^\top$, que en un equilibrio ($\bar g_P=0$) suman $\pi_Xg\,(1+g\,pe)$ en el canal escalar. Para $E$, con su peso $\pi'_X$ en el encuentro, $\pi'_Xcg\,(1+cg\,pe)$. El caso $c=-1$ es cálculo directo en el
origen, con pesos uniformes. (vi) Con logit $p\cdot r_k$, la derivada del centroide propio
respecto del estado propio es $\sum_k\pi_kr_k(r_k-\bar g)^\top=\mathrm{Cov}_\pi(r)\succeq0$; la
región del otro no depende del estado propio. En el plano, Bendixson (1902) concluye. $\square$

**Lo que reorganiza.**
- **La multiestabilidad medida** es $\Phi$ con varios mínimos locales, y nada más: la **convergencia** global vale, y lo que falla es la **unicidad** global, por la convexidad que el encuentro bilineal rompe. La medición da siete de veinticuatro instancias con dos equilibrios estables, con 12 inicios aleatorios por sorteo y residuo $10^{-8}$. En conectoma real, 0 de 24 corridas (4 pares de bancos, seis semillas) con dos o más atractores: con 4 pares, compatible con azar contra la tasa sintética, sin conclusión.
  Y (iii) predice la forma: buscando **todos**
  los equilibrios por Newton en las veinticuatro instancias, $\sum(-1)^{\mathrm{índice}}=1$ en las veinticuatro. Y las siete multiestables son exactamente dos mínimos y una silla de índice
  uno cada una —la silla cuya variedad estable es la frontera entre las dos cuencas—. Es la
  misma cuenta 7/24, obtenida por otro cálculo.
- **La asimetría $r_A$ de K.13 es un efecto de unidades.** El Jacobiano de la rama saciada
  tiene parte antisimétrica exacta $\tfrac12(w^P_e-w^E_p)(I+ep^\top)$, con $w^P_e$ y $w^E_p$ los pesos
  que cada jugador pone en el encuentro. Eso es (iv): la
  diferencia entre las dos razones $Z/Z_P$ y $Z/Z_E$ actuando sobre el bloque cruzado de un
  Hessiano simétrico. Es la Proposición 7(iii-bis) por bloques, pero la razón no es un signo:
  los dos bloques cruzados son **el mismo** bloque $H_{pe}$ de un Hessiano simétrico,
  multiplicado a izquierda por partes positivas, así que, con un estado por jugador, su producto es
  $\mathcal P_P\mathcal P_EH_{pe}^2$, un cuadrado. En dimensión general son $\mathcal P_PH_{pe}$ y
  $\mathcal P_EH_{pe}^\top$, traspuestos uno del otro salvo factores positivos. Por lo tanto el juego saciado recíproco es
  **siempre** simetrizable. Por eso los teoremas de retardo y de copia lenta con bloques
  simétricos se aplican a la **instancia** («Retardo en la observación del otro», más abajo), el modo que
  cruza es el de volteo y $\eta_0$ es exacto, por (iv). La Proposición 22(ii) (más abajo) es el
  caso en que $\mathcal P$ es escalar, porque en el punto simétrico $Z_P=Z_E$.
- **El eje es la reciprocidad, no el signo.** El mismo signo nominal no basta: con $E$
  puntuando el encuentro $c$ veces lo que lo puntúa $P$, en el canal escalar la fórmula de (v)
  acierta el signo del producto cruzado en 2225 de 2225 equilibrios. El espectro es real en los
  568 de $c=1$ y complejo en 22 de 559 con $c=0{,}2$ y en 36 de 572 con $c=5$. La parte
  recíproca del acoplamiento rápido es un potencial y la no recíproca es lo único **del
  acoplamiento** que puede rotar —un lazo propio no simétrico rota por su cuenta, (iv)—.

Los precedentes son los de las redes con acoplamiento simétrico. Cohen y Grossberg (1983) y
Hopfield (1984) construyen una energía cuando los acoplamientos son simétricos y la
amplificación positiva, con convergencia y multiestabilidad. Acá la amplificación es la parte
de la partición, $Z/Z_P$, y la simetría es la reciprocidad del encuentro. Del lado opuesto,
Fruchart, Hanai, Littlewood y Vitelli (2021) muestran que las interacciones no recíprocas
convierten un orden estático en fases dependientes del tiempo. El ítem (v) es el germen de eso, el
espectro complejo. Y (vi) dice que en el canal escalar el giro no se cierra en ciclo: el flujo contrae
área y Bendixson excluye órbitas periódicas. En dimensión dos o más, (vi) sólo da contracción de
volumen, que no excluye ciclos; ahí lo que hay es medido. Medido: ninguna oscilación
sostenida en 108 instancias no recíprocas de dimensión dos y tres con bancos propios chicos y encuentro fuerte. El único caso que pasa la prueba corta es una espiral débilmente amortiguada,
que una continuación diez veces más larga lleva al equilibrio. Con persecución–huida pura, si
las covarianzas propias dominan a los términos de puntuación, el juego es diagonalmente
estrictamente convexo en el sentido de Rosen (1965) y tiene un equilibrio único y globalmente estable. La atención de suma cero converge por monotonía, no por un potencial. Como $\Phi$ es analítica
real, la desigualdad de Łojasiewicz, en la forma de condiciones de descenso fuerte (Absil,
Mahony y Andrews, 2005), eleva (ii) a convergencia de cada órbita a **un** equilibrio. Ese
paso no está mecanizado.

Alcance. Las copias lentas vivas **sobre el mapa acoplado** no están cubiertas. La función
$\varphi(p)+(\lambda'/\beta_P)\varphi(p')$ de la Proposición 24(iv) usa la monotonía de $\nabla\varphi$,
y $\Phi$ no es conjuntamente convexa. Lo medido sigue siendo local (144 de 144). En tiempo
discreto, el mapa baja $\Phi$ bajo una cota de paso que depende del conjunto de nivel inicial,
por el incremento bilineal $\Delta p^\top M\Delta e$, si los dos se mueven a la vez. Por turnos no hace falta, por (ii). La desigualdad de un paso está mecanizada, y la cota explícita sobre el
conjunto de nivel para el paso simultáneo no lo está. Los ciclos límite bajo acoplamiento no
recíproco en dimensión dos o más no están excluidos ni exhibidos.

Queda abierta, además, la pregunta de las familias no lineales: **¿para qué familias no lineales de $V$ es la parte simétrica de
$\mathrm{Cov}_w(V,C)W_q$ definida negativa en un punto fijo, y cuándo eso se puede promover
de local a global?**

<!-- id: d69b169c-9f5c-4d56-9a0a-14b19b4c7e3a -->
> **Observación 16 (la covarianza, en forma cerrada, sobre las claves de cubo).** En la
> familia de claves del Apéndice F.6 —vecindario de $n$ bits, $C_j$ los vértices
> normalizados de $\{-1,+1\}^n$, consulta $N=C_{i^\star}$— con virtudes dadas por una
> regla arbitraria $V=\varphi$ **sin atadura a $C$**, la covarianza que decide el criterio
> de arriba tiene forma cerrada:
> $$\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\sqrt n}\,\bigl(T_\rho D_lV\bigr)(i^\star),
> \qquad \rho=\tanh\!\Big(\frac{1}{nT}\Big),$$
> con $D_lf:=\sum_{U\ni l}\hat f(U)\chi_{U\setminus\{l\}}$ la derivada discreta en la
> coordenada $l$ y $T_\rho$ el operador de ruido de la Proposición 21(i): **la covarianza
> es el gradiente discreto de la regla, suavizado por el mismo canal**. Como $T_\rho$ y $D_l$ son ambos diagonales en la
> base de Fourier-Walsh, $T_\rho D_l=\rho^{-1}D_lT_\rho$, y por lo tanto
> $$\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\rho\sqrt n}\,\bigl(D_l\,b\bigr)(i^\star),$$
> con $b=T_\rho\varphi$ **la conducta blanda misma** (Definición 1). Es decir: sobre esta
> familia de claves el criterio de estabilidad de la Observación 9, $\mathrm{Cov}_w(V,C)\,W_q<0$,
> pide que **la conducta decrezca en la dirección que la consulta mira**: es el gradiente
> discreto $(D_l b)(i^\star)$ contraído con $W_q$ el que debe ser negativo, no cada una de sus
> componentes por separado. En particular,
> cuando $T\to\infty$, $\mathrm{Cov}_w(V,C)_{l}$ tiende a $\hat\varphi(\{l\})/\sqrt n$ —los
> coeficientes de Chow, grado 1—, el compañero exacto en grado 1 del argumento de grado 0
> de la Proposición 21(iii): ahí $b(T)\to\hat\varphi(\emptyset)$ decide el redondeo, acá
> el grado 1 decide la estabilidad. Cuando $T\to0$, $1-\rho^2\to0$ y la respuesta se
> apaga, consistente con el límite duro de la Proposición 1.
>
> **Para toda consulta real.** Con pesos $w_x\propto e^{\tau\langle a,x\rangle}$ sobre los
> vértices $x\in\{-1,+1\}^n$ y una consulta $a\in\mathbb R^n$ cualquiera (con la normalización
> de arriba, $a=\sqrt n\,N$ y $\tau=1/(nT)$), los bits son independientes:
> $\mathbb E_a[\chi_U]=\prod_{l\in U}\tanh(\tau a_l)$. Empujar la coordenada $l$ de la consulta
> mueve la conducta $b(a)=\mathbb E_a[\varphi]$ a tasa $\partial b/\partial a_l=\tau\,\mathrm{Cov}_a(\varphi,x_l)$.
> Y voltear el bit $l$ la determina:
> $\tanh(\tau)\,\partial b/\partial a_l=\tau\,\bigl(1-\tanh^2(\tau a_l)\bigr)\,\tfrac12\bigl(b(a|_{a_l=1})-b(a|_{a_l=-1})\bigr)$.
> En las esquinas, la tasa es la covarianza de arriba.
>
> *Demostración.* Bilinealidad de $\mathrm{Cov}_w(\cdot,C)$ más la identidad de la
> Proposición 21(i) aplicada término a término, usando
> $\chi_U\chi_{\{l\}}=\chi_{U\triangle\{l\}}$: los términos con $l\notin U$ cancelan
> contra el producto de medias y los que tienen $l\in U$ dejan $\rho^{|U|-1}$, que es
> $\rho^{|U\setminus\{l\}|}$, con el factor $(1-\rho^2)$ saliendo de la diferencia entre
> el peso propio y la media. Para toda consulta real, la suma sobre el cubo de un producto por
> coordenada factoriza; derivar ese producto da la covarianza, y cada coordenada tiene sólo dos
> puntos, así que el volteo da la tasa exacta. $\blacksquare$
> *(Verificación mecánica: Apéndice O.)*

Es la forma cerrada sobre **esta** familia de claves, no un criterio general sobre $V$, y no
dice nada sobre existencia ni estabilidad global —las otras dos piezas de la estabilidad
rápida—.

**Las dos escalas, diagonales en la misma base.** Sobre claves de cubo, el equilibrio y su
estabilidad son el mismo operador de ruido aplicado a dos cosas. El **primer** momento, la conducta
$b$, cuyo anularse es la condición de equilibrio, es $T_\rho\varphi$ (Proposición 21(i)). El
**segundo**, $\mathrm{Cov}_w(V,C)$, que decide la estabilidad por fluctuación-disipación (Apéndice
C), es $T_\rho D_l\varphi$, el mismo operador sobre el gradiente discreto de la regla. Toda la
estructura de dos escalas es diagonal en la base de Fourier-Walsh: el equilibrio lee la regla, y la
estabilidad, su derivada. Por eso el mismo $\rho=\tanh(1/(nT))$ aparece en las dos. Es una
identificación, no una dependencia: la cadena de autómatas celulares no depende del Apéndice K. El
reparto por orden de momento —primer momento para el equilibrio y el campo lento, segundo para la
estabilidad— está mecanizado en general (Apéndice O), no sólo sobre claves de cubo.

<!-- id: 6e5dc71d-f2bd-46be-93c4-9b933466d7ec -->
> **Observación 7 (criterio exacto de la estabilidad rápida para $R=2$).** Para
> $R=2$ regiones con claves fijas $C_\pm=\pm1$ y virtudes $V_+,V_-\in\mathbb{R}$
> generales, el punto fijo de $F(p)=p+\eta b(p)$ existe, es único y es linealmente estable,
> $|F'(p^*)|<1$, si y sólo si $|V_++V_-|<|V_+-V_-|$ (existencia), $V_+<V_-$ (dirección de
> realimentación negativa) y $0<\eta<2/s$, con $s:=\frac{|V_+-V_-|}{2T}(1-z^2)$ y $z$ el valor de $\tanh(p^*/T)$.
> En esa rama la ecuación diferencial $\dot p=b(p)$ es además globalmente estable, y también el
> mapa si $\eta L<2$, con $L:=|V_+-V_-|/(2T)$ la pendiente máxima de $b$: toda órbita converge a
> $p^*$, a ritmo geométrico. Si
> $V_+>V_-$, el punto fijo **repele** para todo $\eta,T>0$.
> *(Verificación: Apéndice K.23.)*

Las **tres** piezas que la estabilidad rápida pide están, y no sólo la local: sobre la rama
$V_+<V_-$ la conducta $b(p)=\tfrac{V_++V_-}2+\tfrac{V_+-V_-}2\tanh(p/T)$ es **estrictamente
decreciente**, de donde el punto fijo es **único** y $(p-p^*)\,b(p)<0$ para todo $p\neq p^*$. La derivada de $\tfrac12(p-p^*)^2$ a lo largo de $\dot p=b(p)$ es negativa en **toda** la
recta, no en un entorno. Luego $p^*$ es **globalmente** asintóticamente estable para la ecuación diferencial, que es la
forma en que la estabilidad rápida se enuncia (segundo aviso). El umbral $2/s$ traslada al mapa la
estabilidad **local**. La global del mapa pide controlar el sobrepaso lejos de $p^*$, donde la
pendiente llega a $L\ge s$. Con $\eta L<2$ el factor de cada paso queda por debajo de $1$ en toda bola
alrededor de $p^*$, y la órbita no sale de su bola. Entre $2/L$ y $2/s$ queda sin decidir. La rama $V_+>V_-$ incluye una instancia
resuelta en forma cerrada (Apéndice C, $V_+=1,V_-=-1$): ahí la estabilidad rápida
no es una conjetura sin probar, es **falsa**.

<!-- id: b99e3869-09ce-4f8d-ba3b-529d945548de -->
> **Observación 8 (la inestabilidad de Observación 7 persiste en un abierto de virtudes centradas, no es un punto
> aislado).** Para cualquier $d\ge1$ y $R$ regiones con virtudes centradas, $\sum_iV_i=0$, y
> condiciones que llenan el espacio, $\Sigma_C:=\frac1R\sum_iC_iC_i^\top\succ0$, con
> $W_q:=I_d$ existe un radio explícito $r^*:=\lambda_{\min}(\Sigma_C)/R_C>0$
> ($R_C:=\max_i\|C_i\|$) tal que **toda** perturbación $V_i=C_i+\Delta_i$ con
> $\delta:=\max_i\|\Delta_i\|<r^*$ deja a $p^*=0$ como punto fijo exacto y repulsor estricto:
> todo autovalor de $D_pF(0)$ tiene módulo
> $\ge1+\frac\eta T\big[\lambda_{\min}(\Sigma_C)-\delta R_C\big]>1$, para todo $\eta,T>0$.
> El único centrado que hace falta es el de las virtudes: en $p=0$ la necesidad $N=W_qp$ es
> nula, toda valencia vale 0 y la partición $Z(C)=R$ de la Definición 2 no ve a las
> condiciones, así que $b(0)=\frac1R\sum_iV_i$; con $V_i=W_ve_i$ la condición es
> $W_v\sum_ie_i=0$, que regiones centradas dan para toda lectura $W_v$. Claves y perturbación
> centradas, $\sum_iC_i=0=\sum_i\Delta_i$, son una instancia. La conclusión persiste con radios
> explícitos fuera de $W_q=I_d$: con $\delta_q:=\|W_q-I_d\|$ el corchete pierde a lo sumo
> $(R_C+\delta)R_C\,\delta_q$, y si además cada condición se mueve a lo sumo $\delta_C$ —un cambio
> de $W_k$—, con $\delta$ medido contra las condiciones de partida, el corchete queda
> $\ge\lambda_{\min}(\Sigma_C)-2R_C\delta_C-(\delta+\delta_C)(R_C+\delta_C)-(R_C+\delta+2\delta_C)(R_C+\delta_C)\,\delta_q$.
> Es un entorno de $(W_q,W_k)$ entero; en $W_v$, de las lecturas que mantienen $W_v\sum_ie_i=0$
> —fuera de ellas el punto fijo deja el origen—.
> *(Demostración: en $p=0$ la identidad de fluctuación-disipación da
> $D_pb(0)\,x=\frac1{TR}\sum_iV_i\langle C_i,W_qx\rangle$, sin término de $\bar C$ porque
> $\bar V=0$; Cauchy-Schwarz acota lo que cada perturbación resta a la forma
> $\langle x,D_pb(0)\,x\rangle\ge\frac1T[\cdots]\|x\|^2$, y con ella
> $\|D_pF(0)\,x\|\ge(1+\frac\eta T[\cdots])\|x\|$ en toda dirección, lo que acota todo autovalor
> sin números complejos ni teorema espectral. El simplex regular centrado —$d+1$ vértices
> unitarios en $\mathbb R^d$, con $\Sigma_C=I_d/d$ y $r^*=1/d$— es el testigo concreto de que la
> familia es no vacía en toda dimensión, con el mínimo posible de regiones: con
> $\sum_iV_i=0$ un corchete positivo exige $R\ge d+1$, porque si $R\le d$ hay un $x\ne0$
> ortogonal a $V_1,\dots,V_{R-1}$ —menos ecuaciones que incógnitas—, el centrado lo hace
> ortogonal también a $V_R$, y entonces $\langle x,D_pb(0)\,x\rangle=0$.)*

Entre las configuraciones centradas, las que tienen $\Sigma_C\succ0$ son abiertas y densas. Y el simplex regular centrado de la
demostración es, con $d=1$, exactamente $C_\pm=\pm1$. Esto caracteriza sólo la estabilidad
**local** de $p^*=0$ dentro de la bola: la instancia estable de "Multiplicidad a $R\ge3$" queda
fuera de ella por no tener virtudes centradas.

<!-- id: a00a795b-5c76-46e8-8dcd-c573d6afe587 -->
> **Observación 9 (estabilidad local, $R$ general: covarianza negativa).** En cualquier
> punto fijo $p^*$ ($b(p^*)=0$), la identidad de fluctuación-disipación (Apéndice C,
> $D_pb(p)=(1/T)\mathrm{Cov}_w(V,C)\,W_q$, válida para $R$ general) da la condición exacta de
> estabilidad **local** para $W_q=I$ (caso escalar $d=1$, donde $W_q$ es un multiplicador
> real): $\mathrm{Cov}_{w(p^*)}(V,C)<0$, para
> $\eta<-2T/\mathrm{Cov}_{w(p^*)}(V,C)$; para $W_q\ne I$ el umbral es
> $\eta<-2T/(\mathrm{Cov}_{w(p^*)}(V,C)\,W_q)$. Generaliza el criterio de dirección de
> Observación 7 ($V_+<V_-$, que es exactamente este signo en $R=2$) a cualquier número de
> regiones —sin resolver la estabilidad global, y la existencia sólo en una familia, las dos
> piezas de la estabilidad rápida que siguen abiertas para $R$ general—. Esa familia es la de
> las virtudes centradas: el origen es punto fijo **syss** $\sum_iV_i=0$, porque con $p=0$ la
> necesidad es nula, la partición de la Definición 2 no ve a las condiciones y $b(0)=\bar V$; ahí
> $\mathrm{Cov}_{w(0)}(V,C)=\frac1R\sum_iV_iC_i$, y el criterio viene con la existencia incluida,
> como el de la Observación 7. La Observación 8 es su lado expansivo, con radio explícito.
> *(Demostración: Apéndice K.25.)*

Ese signo hace un segundo trabajo, visible desde la Proposición 4 leída sobre el Jacobiano
**completo**. El bloque de auto-destilación $(p,p')$
—la persona y su copia lenta— satisface la identidad exacta
$$\det(M-I) = -\,\eta\,\frac{\partial b}{\partial p}\,\beta,$$
con $\beta$ la tasa de la copia lenta. Con la conducta localmente plana el bloque es estocástico
por filas y el vector $(1,1)$ queda fijo: **mover a la persona y a su copia lenta juntos
no cuesta nada**, un modo neutro que pone la arquitectura y no el campo. Y con $\beta\neq0$, ese
modo vale exactamente 1 **si y sólo si** $\partial b/\partial p=0$; el signo de la derivada
decide de qué lado del círculo unidad cae. Es el mismo signo que esta Observación usa para la
estabilidad local, de modo que el criterio de covarianza negativa y la ruptura del modo
neutro no son dos condiciones sino una vista dos veces. *(Mecanizado, Apéndice O; el alcance —bloque $2\times2$, y la lectura
$\rho(D_xF)\ge1$ heredando invariancia del bloque— se declara ahí.)*

<!-- id: 2f006d85-6e36-4e96-81ea-5a673187e3af -->
> **Observación 10 (unicidad de la lectura "$V_i$ es $C_i$ transportada").** Sea
> $W_{cv}\in\mathbb{R}^{d_p\times d}$ y $V_i:=W_{cv}C_i$ para todo $i$ —en vez de $V_i$ libre—, con
> $\mathrm{rank}(W_q)=\mathrm{rank}(W_k)=d$. Para todo campo con esos $W_q,W_k$ dados
> —variando el conjunto de regiones $\{e_i\}$ y su número $R$—, la capa rápida $b$ es un
> campo gradiente en $p$ (existe $\Psi$ con $b=\nabla_p\Psi$) si y sólo si $W_{cv}=cW_q^\top$
> para un único escalar $c$; en ese caso $\Psi=cT\ln Z$ —a campo fijo la simetría sólo
> restringe $W_{cv}$ sobre el generado de $\{C_j-C_k\}$, y la unicidad se pierde—. La lectura
> $V_i=C_i$ de más arriba es el caso particular $c>0$ con $W_q$ conforme a la identidad; la
> lectura opuesta, $c<0$, hace de la recursión un descenso de gradiente sobre $T\ln Z$
> —el soft-máximo de las valencias— y sacia la valencia atendida en vez de reforzarla.
> *(Demostración: cálculo directo —simetría de
> $D_pb=\tfrac1TW_{cv}\,\mathrm{Cov}_w(C,C)\,W_q$ sobre covarianzas realizables de rango 1—; el
> paso de realizabilidad —que variando $\{e_i\}$ y $R$ con $\mathrm{rank}(W_k)=d$ las
> covarianzas de rango 1 abarcan $\mathrm{Sym}(d)$, para lo cual basta $R=2$— en el Apéndice
> G.12. Verificación mecánica, del bicondicional, de la unicidad de $c$ y del paso de
> realizabilidad: Apéndice O.)*

<!-- id: 4b1f7844-c6a8-4250-b496-4c4e29ea34e4 -->
> **Observación 11 (la rama saciada cierra la estabilidad rápida de un jugador).** En la
> lectura "saciada" de Observación 10 ($V_i=cW_q^\top C_i$, $c<0$), la recursión de la
> Definición 1 es exactamente un paso de descenso de gradiente,
> $p_{t+1}=p_t-\eta_{\mathrm{ef}}\nabla\varphi(p_t)$ con $\varphi(p):=\ln Z(W_qp)$
> **convexa** y $\eta_{\mathrm{ef}}:=\eta|c|T$. Si además $0\in
> \mathrm{int}(\mathrm{conv}\{C_i\})$ (coercividad; **admisibilidad**: una bola de radio $r_C>0$
> alrededor del origen cabe en $\mathrm{conv}\{C_i\}$, lo que obliga a que $\{C_i\}$ genere
> afinmente $\mathbb R^d$ y a $R\ge d+1$) y $W_q$ es invertible (convexidad estricta), para todo
> $0<\eta<\eta^*:=2T/(|c|\,\|W_q\|^2\|W_k\|^2R_E^2)$:
> **(a)** existe un **único** punto fijo $p^*$, la recursión converge a él desde
> **cualquier** arranque y $\rho(D_pF(p^*))<1$;
> **(b)** $b$ es globalmente Lipschitz en $\mathbb R^d$, no sólo en compactos;
> **(c)** $\|p_t-p^*\|$ es no creciente en $t$.
> La rama opuesta, $c>0$ ("refuerzo" en vez de "saciedad"), es **estrictamente expansiva**
> para todo $\eta,T>0$ bajo la misma admisibilidad y $W_q$ invertible.
> *(Demostración: con
> $L:=\|W_q\|_{\mathrm{op}}^2\|W_k\|_{\mathrm{op}}^2R_E^2/T^2$ la cota de suavidad de
> $\varphi$ (mecanizada, ver Apéndice O), por Baillon–Haddad (1977,
> doi:10.1007/BF03007664) $\nabla\varphi$ es $(1/L)$-cocoercivo en **todo** $\mathbb R^d$.
> La admisibilidad da además monotonía fuerte en cada bola: con $x_i=\langle q-q',C_i\rangle$
> centrado en su media bajo los pesos de $q'$, la desigualdad $x(e^x-1)\ge e^{-\ell}x^2$ en
> $|x|\le\ell$ y una región a cada lado del origen a altura $\ge r_C\Vert q-q'\Vert$ dan
> $\langle\nabla\varphi(p)-\nabla\varphi(p'),p-p'\rangle\ge m\Vert p-p'\Vert^2$, con $m>0$
> explícito, que decrece con el radio de la bola. Juntas, el paso
> $S(p):=p-\eta_{\mathrm{ef}}\nabla\varphi(p)$ contrae en cada bola con factor
> $1-\eta_{\mathrm{ef}}(2-\eta_{\mathrm{ef}}L)m<1$ —ahí entra $\eta<\eta^*$—. *Existencia*: $S$
> compuesto con la retracción radial sobre una bola grande contrae en todo $\mathbb R^d$, así
> que tiene un punto fijo $p$ (Banach); fuera de la bola sería $p=S(z)$ con $z$ en el borde y
> $z=tp$, $t<1$, lo que exige $\langle\nabla\varphi(z),z\rangle<0$, mientras que con $0$ en el
> interior del casco $\langle\nabla\varphi(z),z\rangle>0$ en ese borde. Así $p$ está en la bola
> y es un cero de $\nabla\varphi$; la monotonía fuerte lo hace **único**. *Convergencia*: por
> cocoercividad la distancia a $p^*$ no crece (Fejér), la órbita queda en una bola fija y allí
> el paso contrae, de modo que $\Vert p_t-p^*\Vert^2\le\Vert p_0-p^*\Vert^2r^t$ con $r<1$. La
> cláusula $\rho(D_pF)<1$ sale, en todo punto, de una cota cruzada sobre el Jacobiano,
> $\Vert DG\,v\Vert^2\le c_G\langle v,DG\,v\rangle$, y del mismo margen de la admisibilidad, sin
> teorema espectral.)*
> *(Verificación mecánica: Apéndice O.)*

**Alcance de la Observación 11.** Es la Definición 1 tal cual, evaluada en ese subconjunto de campos. Y $\varphi$ es, salvo signo y escala, la energía libre del Apéndice C —con la temperatura
dentro de los logits de $Z$, que la Proposición 24 escribe $\ln Z(W_qp/T)$—. Ahí la conducta **es** descenso de gradiente sobre ese objeto. (a), (b) y (c) son, para un jugador y sin
restricción a $R=2$, la estabilidad rápida, la Lipschitz global de los campos y la mitad rápida
de la acotación casi segura. Valen para el
subsistema reducido, no para el mapa acoplado $F$ de la Definición 7 (K.4, aviso del mapa
acoplado). La convergencia es geométrica desde todo arranque, pero su tasa depende del arranque. La constante de monotonía fuerte decae exponencialmente con $\Vert p_0-p^*\Vert$, y la
convergencia puede ser lenta donde la atención casi satura sobre un subconjunto de regiones
(Hessiano casi singular). El campo **libre** ($V_i$ sin relación con $C_i$) queda fuera de
este cierre **por esta vía**: nada garantiza signo constante de $\mathrm{Cov}_w(V,C)$ en todo $p$ sin la
atadura $V_i=cW_q^\top C_i$ que hace de $b$ un gradiente. Hay una tercera familia, y es la
que un sistema entrenado por terceros exhibe (§2.3): la cabeza **posicional casi dura**, cuyos
pesos son casi una masa puntual sobre una región elegida por posición, no por contenido. Ahí
la covarianza no tiene signo porque casi no tiene magnitud:
$\Vert\mathrm{Cov}_w(V,C)\Vert\le(1-w_{i^\star})(2-w_{i^\star})D_VD_C$ —norma de operador, con $D_V:=\max_i\Vert V_i-V_{i^\star}\Vert$ y $D_C:=\max_i\Vert C_i-C_{i^\star}\Vert$—, exactamente cero en $w_{i^\star}=1$ (`NearHardHeadCovarianceBoundVec.v`), y en
LifeGPT la cota se cumple en las 96 cabezas con cociente $\le0.35$ y parte simétrica
indefinida. No es saciado ni reforzado: es un campo ciego a su propio contenido, cuya
respuesta la acota su margen de dureza.

**La hipótesis de coercividad es *necesaria*, y dos de las tres conclusiones no necesitan la
atadura.** La condición de punto fijo de la Definición 1 con canal de valor inyectivo es
$\langle e\rangle_w=0$ —$\langle C\rangle_w=0$ en la notación de este apéndice, donde el
canal de valor actúa sobre la clave (Proposición 24)—. Esa condición **no menciona $W_v$**: el *conjunto* de equilibrios es el mismo para todo canal de valor inyectivo
(Apéndice O). Por lo tanto la atadura saciada no compra la existencia ni la unicidad —que son
propiedades de $\varphi=\ln Z$ sola— sino la **convergencia** hacia ellos. Y si alguna dirección
ve todas las regiones estrictamente positivas, **no hay punto fijo en absoluto** (Apéndice O): un
equilibrio exhibe el origen como combinación convexa estricta de las regiones, o sea en el interior
relativo del casco. La coercividad $0\in\mathrm{int}(\mathrm{conv}\{C_i\})$ es necesaria para la
existencia **y la unicidad** que esta observación supone. Con $C_\pm=(\pm1,0)$ en $\mathbb R^2$ el
origen está en el casco y no en su interior, y los puntos fijos forman una recta.

**Retardo en la observación del otro: el signo decide.** Retardar la lectura que cada jugador hace
del otro revela una parte rotacional que el espectro síncrono esconde, sin tocar la regla: es la
no-introspección de §3, un piso más abajo. Con acoplamiento simetrizable ese retardo no
desestabiliza; con rotación puede hacerlo. Es el eje de signo de la Proposición 7(iii-bis), aplicado
a los bloques de la capa rápida y no al juego lento. Retardar la lectura **propia** es otra cosa: aun
un gradiente escalar, $x_{t+1}=x_t-a\,x_{t-1}$, es estable sin retardo para $0<a<2$ y con un paso de
retardo sólo para $0<a<1$; el crecimiento con $1<a<2$ está mecanizado.

*Un canal.* En una reducción lineal-cuadrática de dos jugadores simétricos ($p_{t+1}=p_t+\eta b_t$,
$b=-\nabla\varphi$), con ganancia propia $1-a$ inmediata y ganancia cruzada $a$ leída con $k\ge1$
pasos de retardo, el modo de volteo —la diferencia entre los dos— es $x_{t+1}=(1-a)\,x_t-a\,x_{t-k}$. Para $0<a<1$ ninguna raíz del polinomio característico
cae fuera ni sobre el disco unitario, para todo $k$: el umbral es el mismo que sin retardo, y tolera
una perturbación acotada y explícita de $a$. En $a=1$ las raíces tocan el círculo. El mapa retardado
no es un gradiente (Jacobiano simétrico sólo en $a=-1$), así que la cocoercividad de Baillon–Haddad
no se traslada; la reemplaza un certificado de Lyapunov discreto. Con $k=1$, en forma cerrada: el
decremento exacto $V_{t+1}=V_t-4a(1-a)d_t^2$, $V\ge0$, el presupuesto exacto
$4a(1-a)\sum_{t\le N}d_{t+1}^2\le V(d_1,d_0)$ y la contracción de dos pasos
$V_{t+2}\le(1-2a^4(1-a))V_t$. El decremento y el presupuesto están mecanizados para todo $k\ge1$,
condicionales a $V_k\ge0$, que está probada para $k=1$ y $k=2$. Siguen abiertas $V_k\ge0$ para $k$
general, la cocoercividad no lineal del mapa retardado y la Observación 11 general en $R,d$.

*Dos jugadores.* Con bloque propio $G_{\mathrm p}$ diagonal y cruzado $G_{\mathrm c}$ antidiagonal,
cambiar el signo de un jugador conjuga $G_{\mathrm p}+G_{\mathrm c}$ en $G_{\mathrm p}-G_{\mathrm c}$,
y el modo $\lambda=-1$ ve uno con $k$ par y el otro con $k$ impar: el cruce de volteo no ve el
retardo, para cualquier signo del acoplamiento y en cualquier dimensión (mecanizado en el bloque
nativo, para toda partición bipartita de las coordenadas). Con acoplamiento de **mismo signo**
($b_1b_2>0$, el caso saciado, con las dos ganancias cruzadas iguales a $-\eta w$) y ganancias
propias cualesquiera, la estabilidad de Schur en $k=0$ —$f(1)>0$, $f(-1)>0$, $|a_1+a_2|<2$ para
$f(\lambda)=(\lambda-a_1)(\lambda-a_2)-b^2$— deja todo modo retardado estrictamente dentro del disco
para todo $k$ (mecanizado): sobre el círculo, $|\lambda-a_1|^2|\lambda-a_2|^2$ es una cuadrática en
$\cos\theta$ con mínimo en $\theta\in\{0,\pi\}$. Con ganancias cruzadas distintas del mismo signo,
un cambio de unidades diagonal, que conmuta con el retardo, lleva al caso de ganancias iguales; ese
paso no está mecanizado. Con **signo opuesto** ($b_1b_2<0$: el signo que en dimensión dos toda
rotación pide, necesario y no suficiente, porque el par de persecución-huida de K.8 lo tiene con
espectro real) el retardo puede desestabilizar: $a=\tfrac12$, $b_1=-b_2=\tfrac{39}{50}$ es estable sin retardo y con
$k=1$ tiene la raíz exacta $\tfrac9{10}+\tfrac6{10}i$, de módulo cuadrado $1.17$. Un barrido
aleatorio de bloques escalares lo desestabiliza en un $30\,\%$ de los casos estables, contra $0$ de
$11\,871$ del mismo signo (medido, $k\le6$; Material suplementario).

*Dimensión general.* Con bloques propios y cruzados **simétricos**, la estabilidad en $k=0$ (rango
numérico de $G_{\mathrm p}\pm G_{\mathrm c}$ en $(-1,1)$) implica que ningún modo retardado alcanza
el círculo, para todo $k$. Está mecanizado en el bloque nativo: la forma cuadrática compleja de una
simétrica real es real, y el modo se reduce a $\lambda^{k+1}d=\lambda^kq_{\mathrm p}+q_{\mathrm c}$
con $|q_{\mathrm p}|+|q_{\mathrm c}|<d$. Con rotación dentro de un jugador el retardo vuelve a poder
desestabilizar (Material suplementario), y la rotación que tolera la dice la Proposición 7(i). Con
$G_{\mathrm p}=S_{\mathrm p}+A_{\mathrm p}$, $G_{\mathrm c}=S_{\mathrm c}+A_{\mathrm c}$, $r_S$ el
radio numérico de $S_{\mathrm p}\pm S_{\mathrm c}$ y $r_A:=r_{\mathrm p}+r_{\mathrm c}$ el de las
partes antisimétricas, el margen $r_S+r_A<1$ basta para que ningún retardo desestabilice
(mecanizado; el contraejemplo rotacional tiene $r_S+r_A=1.28$). Si el margen es también necesario
no está probado; lo medido sugiere que no (Material suplementario).

*La instancia.* Por la Proposición 25(iv), en las unidades $\mathcal P^{1/2}$ los bloques del juego
*softmax* saciado son simétricos exactamente, $r_A=0$, así que el teorema de bloques simétricos se
aplica sin margen que medir: en cada equilibrio, la estabilidad en $k=0$ implica la estabilidad
para todo retardo. La medición coincide. En 24 instancias de la rama saciada con dos jugadores
(Apéndice K.4) —cada uno con el estado del otro como región extra; $d=2$ a $6$, $R=4$ a $9$, seis semillas— el
umbral en $\eta$ es el mismo para $k=0,\dots,10$ (idéntico a $10^{-5}$), nada cruza antes, el modo
que cruza es el de volteo, la parte antisimétrica de los bloques llega a $9.6\cdot10^{-3}$ en las
unidades de partida y a $2.7\cdot10^{-11}$ en las unidades $\mathcal P^{1/2}$, y $\eta_0$
coincide con la bisección con error relativo $9\cdot10^{-13}$. En 4 pares de bancos de conectoma
(24 corridas) el umbral se preserva en $k=0..6$, con margen $r_S+r_A<1$. Leer al otro a través de
una copia lenta en vez de con retardo tampoco desestabiliza: con tasa de copia
$\beta\in\{0.05,0.2,0.5\}$ y paso a la mitad y a la cuarta parte del umbral, el sistema de cuatro
componentes es estable en 144 de 144, con umbral nunca inferior al instantáneo. Sin probar: el caso
no lineal.

*La latencia como detector de rotación.* Sobre los bloques del juego saciado, añadir un
acoplamiento cruzado antisimétrico deja **estable** el sistema síncrono (radio $0.91$–$0.99$ en
$k=0$) y desestabiliza el retardado desde $r_S+r_A\approx1.24$ (radio hasta $1.23$ con $k\le6$).
Dónde cae el umbral real depende de la familia.
*(Verificación mecánica: Apéndice O.)*

<!-- id: db9f2cfc-0c81-4537-b77f-c68f1dcf830e -->
> **Proposición 22 (la temperatura crítica de una identidad compartida).** Sean dos
> jugadores con el **mismo** repertorio centrado $C=\{c_0,\dots,c_R\}$, $\sum_k c_k=0$
> —claves de la Definición 1 leídas con $W_q=I$, y virtudes proporcionales a esas mismas claves
> con signo **negativo**, de modo que cada paso es un paso de descenso de gradiente sobre el
> $\ln Z$ propio, con el otro jugador fijo: la rama saciada ($V_i=cW_q^\top C_i$, $c<0$)—, cada
> uno leyendo al otro como una región más, con logits $\langle q,c_k\rangle/T$ para el banco
> (regiones $c_k/T$) y $\langle q,e\rangle$, sin escalar, para el otro jugador, y $T>0$.
> Escríbase $Q_C(v):=\sum_k\langle c_k,v\rangle^2$. Entonces **(i)** el origen $p=e=0$ es
> punto fijo del juego acoplado; **(ii)** el modo antisimétrico —la diferencia $p-e$— es
> invariante bajo la linealización, y el operador transversal en el origen es autoadjunto;
> **(iii)** si $Q_C(v)\ge T^2\lVert v\rVert^2$ para toda dirección $v$, la forma cuadrática
> transversal es no negativa, y con paso $\eta$ que no pase de $2$ por encima de la forma
> —$\eta\langle v,T_{op}v\rangle\le2\lVert v\rVert^2$ para toda $v$, con $T_{op}$ el operador
> transversal; basta $\eta\sum_k\lVert c_k\rVert^2\le2NT^2$, con $N=R+2$ el número de regiones— el
> equilibrio simétrico **no expande transversalmente** —en
> la frontera $T=\sigma_{\min}(C)$ la forma se anula en la dirección del menor valor singular,
> y ahí es neutro, no estable—;
> **(iv)** si existe $v\neq0$ con $Q_C(v)<T^2\lVert v\rVert^2$, esa dirección **expande**, y
> la iteración transversal linealizada crece geométricamente: hay $r>1$ tal que
> $r^k\lVert v\rVert^2\le\lVert J_\perp^k v\rVert^2$ para todo $k$. Por la caracterización
> variacional del menor valor singular,
> $\sigma_{\min}(C)^2=\min_{v\neq0}Q_C(v)/\lVert v\rVert^2$, las hipótesis de (iii) y (iv)
> son $T\le\sigma_{\min}(C)$ y $T>\sigma_{\min}(C)$: **la temperatura crítica de una
> identidad compartida es $T_c=\sigma_{\min}(C)$**.
> *(Verificación mecánica: Apéndice O.)* $\square$

*Lectura.* Es la pregunta de la identidad y la cultura con un repertorio común. Por debajo de $T_c$
la identidad compartida no se separa: los dos jugadores son un mismo modo del mundo que comparten.
Por encima, la diferencia entre los dos crece. No expandir no es ser estable: en la frontera el modo
transversal tiene multiplicador $1$, el filo de la libertad-de-continuación (Definición 5), leído en
la diferencia entre dos identidades que comparten repertorio.

**Alcance de la Proposición 22.** Tres cosas **no** son parte del enunciado. Primero, la **ley de amplitud** $\lVert p-e\rVert^2/4\approx1-(T_c/T)^2$: es
medida, no demostrada. Segundo, el paso de «existe $v$ con la desigualdad estricta» a
«$T>\sigma_{\min}(C)$» es la caracterización variacional del menor valor singular usada
como **definición**, no derivada acá —las cuatro partes se prueban en la forma cuadrática
$Q_C$—. Tercero, el régimen es el **linealizado** en el origen: la diferenciación no lineal
del par está medida, no probada.

**La ley de amplitud, medida.** En sintético la razón $\lVert p-e\rVert/\sqrt{1-f^2}$, con $f:=T_c/T$, que la
ley predice igual a $2$, cae en $2.009$–$2.074$ a $f=0.95$ y
en $2.068$–$2.127$ a $f=0.90$ (48 mediciones de amplitud sobre 24 configuraciones sintéticas, $d\le8$). En conectoma real
el umbral se ajusta en 16 corridas, y en las 8 asentadas por gradiente (residuo $<10^{-10}$) la
razón cae en $2.05$–$2.14$ a $f=0.95$. La mitad analítica de las 12 instancias de umbral no puede
fallar: la bisección invierte el operador transversal del propio teorema. Cerca de $f=1$ el escape
es arbitrariamente lento y un presupuesto fijo de iteraciones no lo ve. A $f=0.90$ la razón deriva
hacia arriba en todos los bancos, con un bloque MaleCNS asentado en $2.19$, fuera de banda: una
corrección de profundidad finita, no una refutación de la banda a $f=0.95$ (bancos e iteraciones:
Material suplementario).

Y una lectura que evita un malentendido: la temperatura no mueve la atención de equilibrio
(Apéndice K.1). En el origen de esta proposición, para todo $T$, cada jugador atiende
uniformemente a su repertorio centrado más el otro, que es la distribución de máxima entropía de
centroide cero. Lo que $T_c$ cambia es la **estabilidad** de ese equilibrio, porque el Jacobiano
rápido lleva $\mathrm{Cov}_w/T$, no el equilibrio mismo.

<!-- id: f89d6e5e-403f-47da-b7c0-df343d4ccde9 -->
> **Observación 19 (la estabilidad local sobrevive a salir de la rama saciada, en un
> entorno abierto de $V$ y de $p$).** Sea $V=cW_q^\top C+\Delta$, con $c<0$ y $\Delta$ no de la
> forma $W_{cv}C$, y sea $p^*$ el punto fijo de la Observación 11 para $\Delta=0$. Sea
> $K=\{\Vert p-p^*\Vert\le r\}$ y $r_0$ el margen de coercividad de la parte atada-saciada
> de $D_pb$ en $K$: $r_0>0$, explícito en los datos.
> **(i)** Si la contribución $(1/T)\mathrm{Cov}_w(\Delta,C)\,W_q$ a la parte simétrica de
> $D_pb$ queda estrictamente dentro de ese margen —su forma cuadrática está bajo $D\Vert v\Vert^2$
> en $K$, con $D<r_0$—, la linealización de $b$ en $p^*$ es una contracción cuadrática estricta.
> **(ii)** Si además el paso en $p^*$ cabe en $K$
> —$\eta\Vert\sum_iw_i(p^*)\Delta_i\Vert\le(1-c_K)r$, con $c_K<1$ el factor de contracción—,
> entonces, para $\eta$ bajo un umbral explícito, el paso discreto **no lineal** contrae
> estrictamente en $K$ y tiene en ella un único punto fijo.
> *(Verificación mecánica: Apéndice O.)*

**Alcance de la Observación 19.** La Observación 11 cierra la estabilidad rápida de un
jugador exactamente **sobre** la línea atada-saciada; fuera de ella $b$ deja de ser un campo
gradiente. Se excluye $\Delta=W_{cv}C$ porque, mientras $W_q(cW_q^\top+W_{cv})$ siga en el cono
disipativo $W_{qv}+W_{qv}^\top\prec0$ —**abierto**, y con el rayo gradiente de la Observación 10
dentro—, esa familia la cubre globalmente la Proposición 24. La bilinealidad de $\mathrm{Cov}_w(\cdot,C)$ en su primer argumento separa
$D_pb=D_pb|_{\Delta=0}+(1/T)\mathrm{Cov}_w(\Delta,C)\,W_q$. La parte atada-saciada es simétrica y
semidefinida negativa, la de $\Delta$ es en general **no simétrica**, y la monotonía de $b$ sólo
pide que la **parte simétrica** de $D_pb$ siga semidefinida negativa.

El margen no es una hipótesis: en $K$ los logits están acotados por un $M$ que dan $r$, $\Vert p^*\Vert$, $\Vert W_k\Vert$,
$\Vert W_q\Vert$ y $R_E$. Cada peso es entonces $\ge e^{-2M}/R$, y la admisibilidad da
$r_0=(-c/T)\,e^{-2M}r_C^2/\big(R\,(\Vert W_q^{-1}\Vert_F^2+1)\big)$, con $r_C$ el radio de
la bola centrada en el origen contenida en el casco de las regiones. El (i) generaliza la
Observación 9 a dimensión general cerca de la línea sin autovalores de un Jacobiano no
simétrico. El (ii) da la dinámica real, no
sólo la linealización, y no supone nada sobre el resto no lineal. El Jacobiano del campo
*softmax* tiene cotas por entradas hechas de los datos, y su promedio sobre el segmento entre dos
puntos de $K$ hereda el margen. Es el método indirecto de Lyapunov para sistemas discretos
(Elaydi, 2005, doi:10.1007/0-387-27602-5, cap. 1), con Cauchy-Schwarz y completar el cuadrado,
como la Observación 8, de la que es el espejo exacto del lado estable: aquélla hace persistir la
inestabilidad de $V=C$ en una bola abierta de virtudes centradas. Ésta hace persistir la estabilidad de la rama saciada en una bola abierta de $V$ alrededor de la línea atada. No resuelve la estabilidad rápida
para $V$ libre arbitrario —el contraejemplo de "Multiplicidad a $R\ge3$" (abajo) sigue en pie— ni
globalmente en $p$: exigirla para todo $p\in\mathbb R^d$ colapsa de vuelta a la línea atada
exacta.

**Multiplicidad a $R\ge3$.** Con $R\ge3$, $b(p)$ puede tener varios ceros simples que
**alternan** estabilidad, por continuidad. La instancia $C=(-1,0,1)$, $V=(-1,10,-1)$ tiene dos. La
clasificación de estabilidad de cualquier raíz está verificada en Coq sin necesitar su valor; la
existencia de las raíces es numérica. Es un umbral de la misma forma que «dócil a dos, salvaje a
tres» de K.12, sobre otro número —regiones, no reglas— y por otro mecanismo: conteo de raíces, no
topología de flujos. Con $V=C$ (autoatención pura) y $W_q=I$, la covarianza de fluctuación-disipación
(Apéndice C, válida para $R$ y $d$ generales) es una varianza, nunca negativa, así que el punto fijo,
si existe, nunca es atractor: es la rama $V_+>V_-$ de la Observación 7 a todo $R$ y $d$. Con $W_q$
general el Jacobiano es $\mathrm{Cov}_w(C,C)\,W_q/T$ y el signo lo pone $W_q$: con $W_q=-I$, $V=C$ es la
rama saciada ($c=-1$ en la Observación 10), globalmente estable por la Observación 11. La Observación 8 lo extiende a una bola abierta de virtudes
centradas, para claves que llenan el espacio; en $V=C$, centrar las virtudes es centrar las claves.
La inestabilidad no alcanza a todo $R\ge3$: en la instancia de dos ceros, con claves centradas y
virtudes racionales no centradas ($\sum_iV_i\neq0$, fuera de la Observación 8), uno de los ceros es
localmente **estable**.
*(Verificación mecánica: Apéndice O.)*

<!-- id: 0a1194e5-5bf1-45c5-a43f-b08835a1ff8a -->
### K.14 El puente pasos-constantes→ecuación diferencial: teorema de *tracking*, y el filo de Hopf que queda

El Hecho 5 (Apéndice K.5) exige pasos decrecientes; el
sistema real de la Definición 7 usa pasos **constantes** $(\eta,\eta_s)$. Esa brecha
(Apéndice N, ítem 1(a)) se cierra aquí en horizonte finito, con un teorema
autónomo que no importa ninguna aproximación estocástica adicional. En horizonte infinito queda
abierta (ítem 2 más abajo).

**Hipótesis**, localizadas a un compacto $K$ que contiene la trayectoria de la ecuación lenta
en $[0,t_f]$ desde $\theta_0$ —no hace falta que la estabilidad rápida valga globalmente en $K$, sólo
la forma local y uniforme del primer ítem— ($t_f$ es el **horizonte temporal**):

- **La estabilidad rápida uniforme en $K$**: el mapa de Euler de la capa rápida,
  $x\mapsto x+\eta\,h(x,\theta)$, contrae hacia $x^*(\theta)$ con tasa $c>0$
  uniforme en $\theta\in K$ y $\eta\in(0,\bar\eta)$. Y los iterados de la Definición 7
  permanecen en la bola de radio $r$ donde vale esa contracción (forma local de la acotación casi segura).
- **La Lipschitz uniforme en $K$**: $x^*,g,\bar g$ Lipschitz sobre $K$, con constantes
  $L_{x^*},L_g,L_{\bar g}$, y $g,\bar g$ acotadas en $K$ por $\|g\|_\infty,\|\bar g\|_\infty$. Todo
  campo localmente Lipschitz la cumple en un compacto. No se pide la global, que en la mitad lenta
  es falsa sin *weight decay*. El error de truncación local de Euler cumple
  $\|\tau_k\|\le\tfrac12M_2\eta_s^2$ con $M_2:=L_{\bar g}\|\bar g\|_\infty$, **consecuencia** de esas
  constantes y no una hipótesis: la derivación compara la trayectoria con la parábola de la cota, sin
  Taylor, así que no supone $\bar g$ derivable (mecanizado, Apéndice O). La demostración aplica las
  constantes en los iterados lentos $\theta_k$, y que queden en $K$ tampoco se supone: si $K$ es el
  tubo cerrado de radio $r_\theta$ alrededor de la trayectoria y la cota del teorema no pasa de
  $r_\theta$, los iterados no salen de él, por inducción en $k$ (mecanizado, Apéndice O).
- **La separación de escalas**: $\eta_s/\eta\le c/(2L_{x^*}L_g)$, y la cota del teorema no pasa del
  radio $r_\theta$ del tubo. Las dos valen con $\eta_s/\eta$ chico (basta $\eta_s=\eta^{1+\varepsilon}$ con $\eta$ chico).

> **Teorema (*tracking* a pasos constantes).** Bajo las tres hipótesis uniformes, con $\theta_0=\theta(0)$,
> para todo $k\le t_f/\eta_s$,
> $$\|\theta_k-\theta(k\eta_s)\| \le C(t_f)\Big(\frac{\eta_s}{\eta}+\eta_s\Big), \qquad
> \|x_k-x^*(\theta_k)\| \le \Big(1-\tfrac{c}{2}\eta\Big)^k\|x_0-x^*(\theta_0)\| +
> \frac{2L_{x^*}\|g\|_\infty}{c}\,\frac{\eta_s}{\eta},$$
> con $C(t_f)=e^{L_{\bar g}t_f}\max\{2L_{x^*}L_g\|g\|_\infty/(cL_{\bar g}),\,M_2/(2L_{\bar g})\}$.
> La cota de $\theta_k$ es la del arranque rápido en equilibrio, $x_0=x^*(\theta_0)$. Si no, con
> $d_0:=\|x_0-x^*(\theta_0)\|$, sumar la cola geométrica del residual rápido le agrega
> $e^{L_{\bar g}t_f}\,\tfrac{2L_gd_0}{c}\,\tfrac{\eta_s}{\eta}$, que también se apaga con $\eta_s/\eta$.

*Demostración*, tres pasos. **(i) Residual rápido.** Con $\delta_k:=x_k-x^*(\theta_k)$ y
$h(x^*(\theta),\theta)=0$, la contracción del paso rápido y la Lipschitz de $x^*$ sobre
$\theta_{k+1}-\theta_k=-\eta_s\,g(x_k,\theta_k)$ dan
$\|\delta_{k+1}\|\le(1-c\eta)\|\delta_k\|+\eta_sL_{x^*}\|g(x_k,\theta_k)\|$, sin resto, y
acotando $\|g(x_k,\theta_k)\|\le\|g\|_\infty+L_g\|\delta_k\|$ queda
$$\|\delta_{k+1}\|\le\big(1-c\eta+\eta_sL_{x^*}L_g\big)\|\delta_k\|
  +\eta_sL_{x^*}\|g\|_\infty;$$
es **ese** término proporcional a $\|\delta_k\|$ el que absorbe la condición
$\eta_sL_{x^*}L_g\le c\eta/2$ (que la separación de escalas garantiza), dejando la tasa en
$1-\tfrac c2\eta$. Con ella, la recurrencia escalar
$d_{k+1}\le(1-\tfrac c2\eta)d_k+\eta_sB$ (con $B=L_{x^*}\|g\|_\infty$, acotado en $K$)
itera —por inducción elemental: si $0\le d_{k+1}\le(1-a)d_k+b$ con $0<a<1$, entonces
$d_k\le(1-a)^kd_0+b/a$— a $d_k\le(1-\tfrac c2\eta)^kd_0+\tfrac{2B}{c}\tfrac{\eta_s}\eta$.
**(ii) Euler perturbado.** Descomponiendo $g(x_k,\theta_k)=\bar g(\theta_k)+\Delta g_k$ con
$\|\Delta g_k\|\le L_g\|\delta_k\|=O(\eta_s/\eta)$ por (i), la recursión lenta es
$\theta_{k+1}=\theta_k-\eta_s\bar g(\theta_k)-\eta_s\Delta g_k$. Con $e_k:=\theta_k-\theta(k\eta_s)$
y el error de truncación local de Euler $\tau_k=O(\eta_s^2)$ (consistencia; derivado de la Lipschitz uniforme en $K$, no supuesto),
$\|e_{k+1}\|\le(1+\eta_sL_{\bar g})\|e_k\|+\eta_sM_{\Delta g}+\tfrac12M_2\eta_s^2$ con
$M_{\Delta g}=O(\eta_s/\eta)$ una cota de $\|\Delta g_k\|$. **(iii) Gronwall discreto.** La desigualdad escalar
$e_{k+1}\le(1+a)e_k+b$ da, por la misma inducción elemental con el signo invertido,
$e_k\le(1+a)^ke_0+\tfrac ba\big((1+a)^k-1\big)$; con $a=\eta_sL_{\bar g}$ y $ak\le
L_{\bar g}t_f$ para $k\le t_f/\eta_s$, se obtiene la cota anunciada. $\blacksquare$

> **Corolario (rastreo cerrado en horizonte finito, pasos constantes).** Con el arranque rápido en
> equilibrio, o fuera de él con la cota sumada de arriba, el interpolado
> escalonado $\hat\theta(t):=\theta_k$ para $t\in[k\eta_s,(k+1)\eta_s)$ satisface, para
> **todo horizonte finito fijo $t_f$**, $\sup_{t\in[0,t_f]}\|\hat\theta(t)-\theta(t)\|\to0$
> cuando $\eta_s/\eta\to0$. Esto **no** es todavía una pseudo-trayectoria asintótica en el
> sentido de Benaïm (1999, Def. 1.1) —esa noción exige la cota uniforme en $t_f\to\infty$
> simultáneamente con $\eta_s/\eta\to0$, y $C(t_f)=e^{L_{\bar g}t_f}(\dots)$ crece
> exponencialmente en $t_f$ en la cota de arriba, así que el límite no es uniforme en $t_f$—;
> el teorema de Benaïm (1999, Thm. 5.7) sobre conjuntos internamente
> encadenado-transitivos **no** se aplica aquí a pasos constantes sin esa uniformidad, que
> este documento no prueba (ítem 2 más abajo). La conclusión de acumulación en el conjunto
> internamente encadenado-transitivo de la ecuación lenta sí vale, sin esta laguna, para el
> iterado a pasos **decrecientes** vía el Hecho 5 (teorema siguiente).

Qué compra esto: el margen $\kappa_0$ y la Reina Roja rotacional (Definición 9) —las lecturas de la
libertad un piso arriba, sobre las reglas— se computan sobre la ecuación lenta, un objeto continuo. El teorema dice que el objeto discreto que el marco ejecuta —la Definición 7, no su
idealización— los realiza en el límite $\eta_s/\eta\to0$, sobre **cualquier horizonte finito fijo $t_f$**,
aunque no se concluye nada sobre $t_f\to\infty$ (ítem 2 más abajo).

En el caso lineal-cuadrático (Proposición 9) las Lipschitz del
teorema son **globales**. Las cotas $\Vert g\Vert_\infty$, $\Vert\bar g\Vert_\infty$ y $M_2$ no lo son, porque los campos son
lineales, y se toman en un tubo compacto alrededor de la elipse. La contracción se lee en una norma
adaptada. La capa rápida es $h=(M-I)x+\theta$, y con $\alpha_{\text{fast}}\beta_{\text{fast}}>0$ en la rama del ciclo la
parte simétrica de $M-I$ tiene el autovalor $\vert\alpha_{\text{fast}}+1\vert-1>0$: el paso de Euler no contrae en la
norma euclídea. Contrae en la norma $\Vert x\Vert_P$, con $P\succ0$ la solución de
$(M-I)^\top P+P(M-I)=-I$, que en todo $\alpha_{\text{fast}}\beta_{\text{fast}}<1$ tiene forma cerrada. En las
coordenadas $y=\mathcal Tx$, con $\mathcal T$ el factor de Cholesky de $P$ ($\mathcal T^\top\mathcal T=P$), se aplica el teorema, con constantes que cambian
por $\Vert\mathcal T\Vert$ y $\Vert\mathcal T^{-1}\Vert$ (Apéndice O). Con ese tubo y esas coordenadas, el ciclo exacto de la
Proposición 9 es, hasta $C(t_f)(\eta_s/\eta+\eta_s)$, el
comportamiento del iterado real, no sólo de su límite continuo.

Es una vía distinta, autónoma y determinista, de la que
exploran Kwon, Dotson, Chen y Xie (2024) y Shen y Chen (2022) para el caso lineal con ruido. Esos trabajos relajan los pasos decrecientes con ruido markoviano y convergencia a una distribución
estacionaria, no necesariamente al punto exacto que el iterado lento necesita rastrear. Esta vía no usa esas hipótesis, ni las de Borkar (2025) para el caso general de dos escalas, que
tampoco alcanzan a la Definición 7.

**La otra vía de K.5: pasos decrecientes, ahora sobre el iterado.**
Si el marco *adopta* pasos decrecientes $(\eta_k,\eta_{s,k})$ en vez de constantes, el
Hecho 5 deja de ser una idealización y se aplica directo al sistema real:

> **Teorema (Hecho 5 aplicado al iterado).** Con $\eta_k,\eta_{s,k}\to0$,
> $\sum_k\eta_k=\sum_k\eta_{s,k}=\infty$, $\sum_k(\eta_k^2+\eta_{s,k}^2)<\infty$,
> $\eta_{s,k}/\eta_k\to0$, bajo la estabilidad rápida (refinado uniformemente como la estabilidad rápida uniforme en $K$), la Lipschitz global de los campos y la acotación casi segura, el
> sistema $x_{k+1}=x_k+\eta_kh(x_k,\theta_k)$, $\theta_{k+1}=\theta_k-\eta_{s,k}g(x_k,\theta_k)$
> satisface $\|x_k-x^*(\theta_k)\|\to0$, y $\theta_k$ converge al conjunto invariante
> internamente encadenado-transitivo de la ecuación lenta.

*Demostración.* Es exactamente el Hecho 5 con ruido $M^{(i)}\equiv0$ —o, en su versión
determinista, Benaïm (1999): el interpolado con escala $\tau_k=\sum_{j<k}\eta_{s,j}$ es una
pseudo-trayectoria asintótica de la ecuación lenta. Es el
teorema importado, con sus hipótesis satisfechas por el propio iterado. $\blacksquare$

Lo que este segundo teorema no cambia: el aprendizaje se ralentiza ($\eta_k\to0$ es la
definición misma de "cada vez aprende menos por paso"). Y los pasos decrecientes no compran por sí
solos la acotación casi segura: en el barrido de la capa
rápida citado en el Apéndice N, ítem 1(a), el paso se apaga antes de que la trayectoria llegue a
un punto fijo, y en ningún caso aparece unicidad. La estabilidad rápida sigue siendo el umbral
real, y ninguno de los teoremas de esta sección lo toca.

> **Teorema (Hecho 5 local aplicado al iterado).** Con los mismos pasos
> decrecientes del teorema anterior, más *weight decay* $\mu>0$ fijo, bajo la
> estabilidad rápida local y uniforme en $K$ —con los iterados rápidos en la bola donde vale la
> contracción, como en el primer teorema—, Lipschitz del campo lento en toda caja (constante
> explícita, Apéndice O) y ruido vacuo ($M^{(i)}\equiv0$, el iterado es
> determinista), el interpolado lento es pseudo-trayectoria asintótica de la
> ecuación lenta (Benaïm, 1999, Prop. 4.1, vía A2': campo Lipschitz y acotado en un
> entorno de los iterados —la caja se toma conteniendo los iterados, que por
> encima del umbral de K.4 da la cuenta de un paso y por debajo es la
> permanencia en cuenca declarada abajo—), y $\theta_k$ converge a
> su conjunto internamente encadenado-transitivo (Benaïm, 1999, §5–§6),
> condicional a permanencia en cuenca. El campo reducido hereda Lipschitz
> local vía Lema 2 (K.15); por debajo
> del umbral, la permanencia de los iterados en la cuenca queda abierta
> —fuera de ella escapan (K.4)—.

*Demostración.* Es la composición Borkar (separación de escalas, Hecho 5) con
Benaïm Prop. 4.1 en la escala lenta: A2' se satisface con la caja y el
compacto de arriba, A1 es vacua por determinismo. Es el teorema importado, con la estabilidad rápida
global reemplazada por la local más la permanencia de los iterados rápidos en su bola. Las demás
hipótesis las satisface el propio iterado, salvo la permanencia lenta declarada. La composición no está mecanizada. $\blacksquare$

**Dos límites que ninguno de los tres teoremas cierra:**

1. **Acotación casi segura.** Es hipótesis. El primer teorema la localiza en la estabilidad rápida uniforme en $K$; el segundo la asume. El tercero la obtiene por encima del umbral de *weight decay* de K.4, donde la da una cuenta directa y los iterados tienden al origen, y, por debajo, la deja como permanencia en la cuenca. El
   escape lineal del caso canónico ($R=2$, Observación 7) es comportamiento real del
   iterado que ningún *tracking* rescata: ahí no hay ecuación lenta que rastrear, porque la
   capa rápida ni siquiera es acotada. Leído en el marco, el jugador explota en vez de seguir
   jugando. El *tracking* empieza donde la estabilidad rápida ya funciona.
2. **Convergencia con pasos constantes.** El primer teorema da *tracking* en
   horizontes finitos, no convergencia de $\theta_k$ a un punto:
   con pasos constantes el iterado puede quedar orbitando el atractor con error residual
   $O(\eta_s/\eta)$. Convergencia exacta exige el segundo teorema (pasos decrecientes). Una
   función de Lyapunov de la ecuación diferencial con control del error da algo menor, uniforme en el
   tiempo: $\limsup_k\mathrm{dist}(\theta_k,\mathcal O)\le C(\eta_s/\eta)$, con $\mathcal O$ el atractor. Esa vía está disponible donde la ecuación lenta tiene
   una función de Lyapunov explícita: en el caso lineal-cuadrático, en el régimen convergente, la cuadrática
   $\theta^\top P\theta$ de la demostración del Teorema 1 (K.17), aunque $\bar g$ no sea un gradiente.

Queda el filo de Hopf: una instancia con cruce $\min\Re\lambda=0$ y, en ella, el signo del coeficiente cúbico (Apéndice N, ítem 1(c)).

---

<!-- id: a20a2fa1-70df-43b7-aec8-572ce725d760 -->
### K.15 Lema 2 (regularidad y sensibilidad del equilibrio)

*Demostración.* (i) La estabilidad rápida local da la rama: $x^*\in C^1(U)$ y
$x^*(\theta)=F(x^*(\theta);\theta)$ en $U$. Derivando esa identidad (regla de la cadena):
$D_\theta x^* = D_xF\,D_\theta x^* + D_\theta F$. Como $\rho(D_xF)<1$, $1$ no es autovalor de $D_xF$,
$I-D_xF$ es invertible y se despeja. Si $x^*$ se toma dentro de una hoja fija de funcionales
conservados (K.1), $1$ sí es autovalor de $D_xF$ en todo el espacio. Pero $D_\theta x^*$ cae en la
tangente de la hoja y, con $\rho$ medido sobre esa tangente, es allí la única solución de la misma
ecuación. La función implícita no interviene: es la ruta de la estabilidad rápida global a la
local, no un paso de este lema. (ii) Regla de la cadena sobre
$\bar g_X(\theta)=g_X(x^*(\theta);\theta_X)$, con $g_X=\nabla_{\theta_X}\mathcal{F}_X$:
$J=\partial_\theta g+\partial_xg\,D_\theta x^*$, y como $g_X$ depende de $\theta$ sólo por $\theta_X$
sus bloques son los del enunciado. $\theta\mapsto J(\theta)$ es continua por ser suma de productos
de funciones continuas ($x^*\in C^1$, $\mathcal{F}_X\in C^2$), así que $\bar g\in C^1$. Que $J$ no es
simétrica en general lo muestra un caso: con $x\in\mathbb R$, $\theta_P\in\mathbb R^2$,
$\theta_E\in\mathbb R$, $F(x;\theta)=\theta_{P,1}$ (así $D_xF=0$), $\mathcal{F}_P=\theta_{P,2}\,x$ y
$\mathcal{F}_E=\theta_E\,x$, el bloque $J_{PP}$ tiene $\partial\bar g_{P,2}/\partial\theta_{P,1}=1$ y
$\partial\bar g_{P,1}/\partial\theta_{P,2}=0$, y en los cruzados
$\partial\bar g_{P,1}/\partial\theta_E=0$ mientras $\partial\bar g_E/\partial\theta_{P,1}=1$. $\blacksquare$

<!-- id: 3af5025d-cb34-470a-8c02-7865c5e7707d -->
### K.16 Proposición 6 (primer orden: necesario, no suficiente)

*Demostración.* (i) Condición necesaria de primer orden de cada mínimo local, jugador
por jugador. (ii) Condición suficiente de segundo orden, jugador por jugador: con
$f(\theta_X)=\mathcal F_X(x^*(\theta^*);\theta_X)$, gradiente nulo en $\theta_X^*$ y Hessiano
definido positivo, la compacidad de la esfera da $h^\top\nabla^2f\,h\ge\lambda\Vert h\Vert^2$ con
$\lambda>0$, la continuidad del Hessiano conserva $\lambda/2$ cerca, y a lo largo del segmento
$s\mapsto f(\theta_X^*+sh)$ el desarrollo de Taylor con resto de Lagrange da $f(\theta_X^*+h)-f(\theta_X^*)=
\tfrac12\,h^\top\nabla^2f(\theta_X^*+sh)\,h>0$ para algún $s\in(0,1)$. (iii) Regla de la cadena sobre
$\bar{\mathcal{F}}_X$: $\nabla_{\theta_X}\bar{\mathcal F}_X=g_X+(\partial_{\theta_X}x^*)^\top\nabla_x\mathcal F_X$. El término extra no se
anula en general. En el ejemplo de K.15, $\bar g_P=(0,\theta_{P,1})$ se anula en $\theta_{P,1}=0$, mientras
$\bar{\mathcal F}_P=\theta_{P,1}\theta_{P,2}$ tiene gradiente $(\theta_{P,2},0)\neq0$ si $\theta_{P,2}\neq0$. $\blacksquare$

<!-- id: 193c6605-a79a-43e3-a0dc-3ebcc5c8581f -->
### K.17 Teorema 1 (estabilidad local del juego lento)

*Demostración.* Sea $M := -J$ (letra local a esta demostración) y
$\delta\theta := \theta - \theta^*$. Como
$\bar g \in C^1$ (Lema 2) y $\bar g(\theta^*) = 0$, la ecuación diferencial se escribe
$\dot{\delta\theta} = M\,\delta\theta + r(\delta\theta)$ con
$\|r(\delta\theta)\| = o(\|\delta\theta\|)$.
(i) $M$ es Hurwitz: $\max\mathrm{Re}\,\mathrm{spec}(M) = -\kappa_0 < 0$, y por la forma
de Jordan $\|e^{Mt}\| \le C(1+t^{m-1})e^{-\kappa_0 t} \le C' e^{-\kappa_1 t}$ para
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
$\zeta = 1/(4\lambda_{\max}(P))$ y $c = \sqrt{\lambda_{\max}(P)/\lambda_{\min}(P)}$. Tomando $P$ con
$M+\kappa_1I$ en lugar de $M$, que sigue siendo Hurwitz para todo $\kappa_1<\kappa_0$, la misma cuenta da
una tasa tan cerca de $\kappa_0$ como se quiera, con $c$ mayor y $\delta$ menor.
(ii) Es el teorema de inestabilidad del método indirecto de Lyapunov: si la
linealización $M = -J$ tiene un autovalor con parte real positiva, el equilibrio del
sistema no lineal es inestable (paso importado: Khalil, 2002, cap. 4).
(iii) El par $x_{t+1} = x_t \mp x_t^3$ del Apéndice B, leído como flujo, da los dos desenlaces
con la misma linealización. Es el juego de un jugador sin estado con $\mathcal F_P=\pm\theta^4/4$:
$\bar g=\pm\theta^3$ y $J=0$ en el origen, y $\dot\theta=-\theta^3$ es estable mientras $\dot\theta=\theta^3$ es
inestable. $\blacksquare$

<!-- id: 2c887a74-448a-4a21-82de-fe0dbca13948 -->
### K.18 Proposición 7 (descomposición y cotas de Bendixson)

*Demostración.* (i) Sea $Jz = \lambda z$ con $z \in \mathbb{C}^m$, $\|z\| = 1$. Entonces
$\lambda = z^*Jz = z^*S_Jz + z^*Az$. Como $S_J$ es real simétrica (hermítica), $z^*S_Jz$ es
real y pertenece a $[\lambda_{\min}(S_J), \lambda_{\max}(S_J)]$ (cociente de Rayleigh). Como
$A$ es real antisimétrica, $(z^*Az)^* = z^*A^{\top}z = -z^*Az$: $z^*Az$ es imaginario
puro, con $|z^*Az| \le \|A\|_2$. Luego $\mathrm{Re}\,\lambda = z^*S_Jz$ y
$\mathrm{Im}\,\lambda = \mathrm{Im}(z^*Az)$, con las dos cotas. (ii) De (i),
$\mathrm{Re}\,\lambda \ge \lambda_{\min}(S_J) > 0$. (iii) Simétrica real implica espectro
real; y $\mathrm{Im}\,\lambda\neq0$ exige $A\neq0$ por la cota $|\mathrm{Im}\,\lambda|\le\|A\|_2$ de (i).

(iii-bis) Sean $J=\begin{pmatrix}a&b\\c&d\end{pmatrix}$, $D=\mathrm{diag}(d_1,d_2)$ y $t=d_1/d_2$. Fuera de la
diagonal, $DJD^{-1}$ tiene $bt$ arriba y $c/t$ abajo, así que es simétrica syss $bt^2=c$. Eso tiene
solución syss $bc>0$, con $t=\sqrt{c/b}$, o $b=c=0$; con $b=1,c=4$ sirve $t=2$. La parte simétrica
tiene fuera de la diagonal $s=(bt+c/t)/2$, y $\lambda_{\max}(S_J)=\tfrac{a+d}2+\sqrt{(\tfrac{a-d}2)^2+s^2}$.
Si $bc>0$, la desigualdad aritmético-geométrica da $s^2\ge bc$, con igualdad en $t=\sqrt{c/b}$. Ahí la
cota vale $\tfrac{a+d}2+\sqrt{(\tfrac{a-d}2)^2+bc}$, el autovalor mayor de $J$, que es real. Si $bc<0$,
$t^2=-c/b$ anula el cruzado, $s=0$, y la cota baja a $\max(a,d)$, el mínimo sobre las unidades porque $s^2\ge0$. El
mayor $\mathrm{Re}\,\lambda$ es $\tfrac{a+d}2+\sqrt{\max\{0,(\tfrac{a-d}2)^2+bc\}}$, que con $bc<0$ queda
por debajo de $\max(a,d)$ salvo con $a=d$: esa diferencia es la holgura del enunciado.

(iv) $\mathrm{tr}(A) = 0$ y
$\mathrm{tr}(J) = \sum_\lambda \mathrm{Re}\,\lambda$ por ser $J$ real; si la suma es
negativa, algún sumando lo es. $\blacksquare$

<!-- id: 70d1bb32-249e-4183-811c-a8a143daad99 -->
### K.19 Proposición 9 (persecución–evasión de reglas, forma cerrada)

*Demostración.* (i) La Proposición 3 con $(a, c) = (\alpha_{\text{fast}}, \beta_{\text{fast}})$: el mapa afín con
$\rho(M) = \sqrt{|\alpha_{\text{fast}}\beta_{\text{fast}}|} < 1$ tiene un único punto fijo globalmente exponencialmente
estable. Para la ecuación diferencial $\dot x = (M - I)x + \theta$: si $\alpha_{\text{fast}}\beta_{\text{fast}} \ge 0$ los autovalores son
$\pm\sqrt{\alpha_{\text{fast}}\beta_{\text{fast}}} - 1 < 0$; si $\alpha_{\text{fast}}\beta_{\text{fast}} < 0$ son $-1 \pm i\sqrt{-\alpha_{\text{fast}}\beta_{\text{fast}}}$, de parte real $-1$. En ambos casos el sistema lineal es globalmente asintóticamente estable. El punto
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
$\omega_{\text{cycle}} = \sqrt{2/\Delta_{\text{fast}}}$. Una matriz real $2\times2$ con autovalores $\pm i\omega$ es
conjugada, sobre $\mathbb{R}$, a la rotación $\omega\binom{0\ -1}{1\ \ 0}$, de modo que
$e^{-Jt}$ es una rotación en coordenadas adecuadas y toda órbita es una elipse de
período $2\pi/\omega$. Escape: $-J$ es positivo-estable, luego el flujo invertido en el
tiempo es exponencialmente estable, $\|e^{Jt}\| \le Ce^{-\zeta t}$. Luego
$\|\theta_0\| = \|e^{Jt}e^{-Jt}\theta_0\| \le Ce^{-\zeta t}\|e^{-Jt}\theta_0\|$, es
decir $\|e^{-Jt}\theta_0\| \ge \|\theta_0\|\,e^{\zeta t}/C \to \infty$ para
$\theta_0 \neq 0$.
(v) Cálculo directo de $S_J$ y $A$; $\mathrm{tr}(S_J) = \mathrm{tr}(J) = (2+\alpha_{\text{fast}}-\beta_{\text{fast}})/\Delta_{\text{fast}}$ se
anula exactamente en $\beta_{\text{fast}} - \alpha_{\text{fast}} = 2$. Con $\det J>0$, $0\notin\mathrm{spec}\,J$. El ciclo
($\mathrm{tr}=0$) y el escape en espiral ($\mathrm{tr}<0$, discriminante negativo) tienen todo autovalor de parte
real $\le0$ con parte imaginaria no nula: es la Definición 9. El escape real tiene autovalores reales
negativos y no la cumple.
(vi) Sustituyendo $x_E^*(\theta)$ en $x_P^+ := \alpha_{\text{fast}}x_E+\theta_P$:
$\alpha_{\text{fast}}x_E^*(\theta)+\theta_P = [\alpha_{\text{fast}}\beta_{\text{fast}}\theta_P+\alpha_{\text{fast}}\theta_E+\Delta_{\text{fast}}\theta_P]/\Delta_{\text{fast}} = [(\alpha_{\text{fast}}\beta_{\text{fast}}+\Delta_{\text{fast}})\theta_P+\alpha_{\text{fast}}\theta_E]/\Delta_{\text{fast}} = [\theta_P+\alpha_{\text{fast}}\theta_E]/\Delta_{\text{fast}} = x_P^*(\theta)$ (usando
$\alpha_{\text{fast}}\beta_{\text{fast}}+\Delta_{\text{fast}}=1$), como identidad en $\theta$, no sólo en $\theta^*$; luego
$\bar{\mathcal{F}}_P(\theta) = \tfrac12(x_P^*(\theta)-x_E^*(\theta))^2 = \tfrac12\,\bar g_P(\theta)^2$ idénticamente, y simétricamente para $E$. Como $\bar g_P$ es
lineal en $\theta_P$ con coeficiente $J_{PP}$,
$\partial_{\theta_P}\bar{\mathcal{F}}_P = \bar g_P\cdot J_{PP}$ y
$\partial^2_{\theta_P}\bar{\mathcal{F}}_P = J_{PP}^2 + \bar g_P\cdot 0 = J_{PP}^2$
(constante en $\theta$); análogo para $E$. Como $\bar{\mathcal{F}}_P\ge 0$ con único cero
en $\bar g_P=0$, y $\det J\neq 0$ da $\theta^*=0$ como único cero simultáneo, $\theta^*=0$
es el mínimo global de ambos. Es *estricto* en cada variable propia exactamente cuando
$J_{PP}\neq0$ y $J_{EE}\neq0$, es decir $\beta_{\text{fast}}\neq1$ y $\alpha_{\text{fast}}\neq-1$. $\blacksquare$

<!-- id: 3517542d-b848-4e63-bd7f-6c4f97743605 -->
### K.20 Corolario 2 (las escalas se acoplan, versión lineal-cuadrática exacta)

*Demostración.* Si $\alpha_{\text{fast}}\beta_{\text{fast}}\ge0$, $\rho^2=\alpha_{\text{fast}}\beta_{\text{fast}}$ y $\Delta_{\text{fast}}=1-\rho^2$; si $\alpha_{\text{fast}}\beta_{\text{fast}}<0$,
$\rho^2=-\alpha_{\text{fast}}\beta_{\text{fast}}$ y $\Delta_{\text{fast}}=1+\rho^2$; en ambos casos $\Delta_{\text{fast}}=1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2$.
Sustituyendo en $\omega^2=2/\Delta_{\text{fast}}$ (Proposición 9(iv)) da la identidad
$\omega^2(1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2)=2$. La rama $\alpha_{\text{fast}}\beta_{\text{fast}}>0$ exige $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ y
$|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$; con $\beta_{\text{fast}}=\alpha_{\text{fast}}+2$, $\alpha_{\text{fast}}>0$: $\alpha_{\text{fast}}(\alpha_{\text{fast}}+2)<1 \iff \alpha_{\text{fast}}<\sqrt2-1$, rango no
vacío. $\blacksquare$

<!-- id: ee340c73-882a-4497-ad5c-3c243d6c3817 -->
### K.21 Observación 6 (no-identificabilidad de $A$ a reglas quietas)

*Demostración.* $\tilde F(x;\theta_0)=F(x;\theta_0)+K\cdot0=F(x;\theta_0)$, y $\tilde F$ contrae en $x$ con
la misma constante $c<1$ que $F$. Sus puntos fijos existen —el mínimo de $\nu(\tilde F(x)-x)$ sobre la
bola invariante $\{\nu(x)\le\nu(\tilde F(0))/(1-c)\}$, que es compacta, es cero—, son únicos, y la
rama $\tilde x^*$ es diferenciable en $\theta_0$: de $\nu(\Delta)\le c\,\nu(\Delta)+\nu(\tilde F(x_0;\theta_0+h)-
\tilde F(x_0;\theta_0))$ sale $\Vert\Delta\Vert=O(\Vert h\Vert)$. Y la expansión de primer orden de $\tilde F$ da
$(I-D_xF)\Delta=D_\theta\tilde F\,h+o(\Vert h\Vert)$, con $I-D_xF$ invertible porque la contracción acota
$\nu(D_xF\,y)\le c\,\nu(y)$. Derivando, $D_\theta\tilde F(\theta_0)=D_\theta F(\theta_0)+K$, y el Lema 2(i) da
$D_\theta\tilde x^*(\theta_0)=(I-D_xF)^{-1}(D_\theta F+K)$; $K$ libre cubre $\mathbb{R}^{n\times m}$ entero.

Falta pasar a $A$, y ahí entran las dos hipótesis. $G$ no depende de $K$. Como $G\neq0$, existe $y$ con
$u:=Gy\neq0$. Para cada $w\in\mathbb R^m$, la elección $D_\theta\tilde x^*=y\,w^\top$ da $\Sigma=u\,w^\top$, cuya
parte antisimétrica $\tfrac12(uw^\top-wu^\top)$ es nula con $w=0$ y no nula con $w$ no paralelo a $u$, que
existe porque $m\ge2$. Dos completaciones dan la misma observación en $\theta_0$, con $A=0$ en una y $A\neq0$
en la otra. Si además $G$ tiene rango $m$, $\Sigma$ recorre todas las matrices $m\times m$, y con ellas
$J=H+\Sigma$ y el régimen. $\blacksquare$

<!-- id: d0982bd4-0a3a-4a5e-b418-f8e2c6936981 -->
### K.22 Proposición 10 (test de dos niveles para la sensibilidad de reglas)

*Demostración.* Teorema del valor medio coordenada a coordenada, igual que la Proposición 2 (Apéndice G.5) un
piso más abajo, sustituyendo $(v,u)$ por $(\theta_l,x^*)$; la fórmula de $\Sigma$ y la
cancelación de $H$ son la Proposición 11(i). $\blacksquare$

<!-- id: a70017fb-2606-492f-b10f-d177f67889bc -->
### K.23 Observación 7 (criterio exacto de la estabilidad rápida para $R=2$)

*Demostración.* Con claves fijas $C_\pm=\pm1$ y virtudes $V_+,V_-\in\mathbb{R}$
(Definición 1, $R=2$ regiones), $b(p)=\frac{V_++V_-}{2}+\frac{V_+-V_-}{2}\tanh(p/T)$, así
que $db/dp=\frac{V_+-V_-}{2T}(1-\tanh^2(p/T))$. Como $1-\tanh^2(\cdot)\ge0$ con igualdad
sólo en $p\to\pm\infty$, $db/dp$ tiene signo constante —el de $V_+-V_-$— para todo $p$
finito: $b$ es estrictamente monótona salvo en el caso degenerado $V_+=V_-$. Un punto
fijo de $F(p)=p+\eta b(p)$ exige $b(p^*)=0$, i.e. $\tanh(p^*/T)=z:=-(V_++V_-)/(V_+-V_-)$,
soluble con $p^*$ finito syss $|V_++V_-|<|V_+-V_-|$; por la monotonicidad estricta, ese
$p^*$ es único cuando existe. Ahí, $F'(p^*)=1+\eta\frac{V_+-V_-}{2T}(1-z^2)$, de
signo igual al de $V_+-V_-$: si $V_+>V_-$, $F'(p^*)>1$ para todo $\eta,T>0$ (repulsor,
sin excepción); si $V_+<V_-$, $F'(p^*)=1-\eta s$ con $s:=\frac{|V_+-V_-|}{2T}(1-z^2)>0$,
y $|F'(p^*)|<1 \iff 0<\eta<2/s$ (atractor, para $\eta$ suficientemente pequeño). Para la
convergencia global del mapa, el valor medio sobre $\tanh$ da $F(p)-p^*=(1-\eta L\sigma)(p-p^*)$, con
$L=|V_+-V_-|/(2T)$ y $\sigma=1-\tanh^2(\xi/T)\in(0,1]$, con $\xi$ entre $p$ y $p^*$. En la bola
$|p-p^*|\le r$ vale $\sigma\ge1-\tanh^2\bigl((|p^*|+r)/T\bigr)>0$. Con $\eta L<2$ el factor es entonces a lo
sumo un $k_r<1$, la órbita no sale de la bola y $|p_n-p^*|\le k_r^n|p_0-p^*|$. En el
caso $V_+=1,V_-=-1$ (Apéndice C, denoiser de difusión), $p^*=0$ y $F'(0)=1+\eta/T>1$
para todo $\eta,T>0$: en esta instancia, resuelta en forma cerrada, la estabilidad rápida es falsa.
Verificado en Coq: el caso $V_\pm=\pm1$, la dicotomía completa y la convergencia global del mapa
con $\eta L<2$.
$\blacksquare$

<!-- id: 258ae7cb-2e5f-4234-8f88-4433c08796c7 -->
### K.24 Proposición 8 (independencia de las dos Reina Roja)

*Demostración.* Formalizada en Coq, con testigos explícitos dentro del caso lineal-cuadrático ya
resuelto (Proposición 9). **Escalar sin rotacional**: $\alpha_{\text{fast}}=0,\beta_{\text{fast}}=3/2$ da $\gamma=\beta_{\text{fast}}=1.5>1$
(escalar; $\beta_{\text{fast}}$ es la pendiente de la reacción de $x_E$ a $x_P$, el $\gamma$ de la Definición 3, para todo $\alpha_{\text{fast}}$;
con $\alpha_{\text{fast}}=0$ la capa rápida no tiene la lectura $|\lambda|=\sqrt{\gamma}$ del caso bilateral, que pide
$\alpha_{\text{fast}}=1$) pero $\mathrm{tr}\,J=0.5>0$, $J$ positivo-estable (no rotacional). Su espectro, $0.25\pm1.39i$,
es complejo: gira, pero hacia el estacionario, y la Definición 9 excluye ese caso. **Rotacional
sin escalar**: $\alpha_{\text{fast}}=-1.1,\beta_{\text{fast}}=0.9$ da $\mathrm{tr}\,J=0$ con discriminante negativo
(espectro complejo puro, rotacional) pero $\gamma=\beta_{\text{fast}}=0.9\le1$ (no escalar). Ambas instancias
viven en el mismo caso cerrado (Proposición 9). Las dos Reina Roja comparten sólo el nombre y la metáfora de Van Valen (1973): nunca
colapsan a la misma condición ni una implica la otra.
$\blacksquare$

<!-- id: be5afed9-e375-4076-ad48-dbcae4bac90e -->
### K.25 Observación 9 (estabilidad local, covarianza negativa)

*Demostración.* En un punto fijo, $F(p)=p+\eta b(p)$ tiene $F'(p^*)=1+\eta b'(p^*)$; por
la identidad de fluctuación-disipación, $b'(p^*)=\mathrm{Cov}_{w(p^*)}(V,C)\,W_q/T$ (escalar, $d=1$).
Estabilidad local lineal pide $|F'(p^*)|<1$, i.e.
$-2<\eta\,\mathrm{Cov}_{w(p^*)}(V,C)\,W_q/T<0$; con $\mathrm{Cov}\,W_q<0$ fijo, esto
equivale exactamente a $0<\eta<-2T/(\mathrm{Cov}_{w(p^*)}(V,C)\,W_q)$ (cota bien definida y
positiva, pues el denominador es negativo). Fuera de $|F'(p^*)|=1$ el criterio es exacto. En $p=0$ las
valencias son nulas, $w$ es uniforme y $b(0)=\bar V$: el origen es punto fijo syss $\sum_iV_i=0$, y ahí
$\mathrm{Cov}_{w(0)}(V,C)=\tfrac1R\sum_iV_iC_i-\bar V\bar C=\tfrac1R\sum_iV_iC_i$. En $R=2$, $C_\pm=\pm1$, con $W_q=1$:
$\mathrm{Cov}=(V_+-V_-)/2$, recuperando exactamente $V_+<V_-$ de Observación 7. $\blacksquare$

<!-- id: 607fd264-2cc8-47a1-802a-3abea7c4669c -->
### K.26 Proposición 23 (el rayo de escala)

*Demostración de (i)–(ii).* La valencia es homogénea de grado $2$ en $\theta_X$, así que sobre el rayo
$\mathcal F^\mu_X=-\varphi(s^2)+\tfrac c2 s^2$, con $\varphi=\ln Z$ convexa en $t=s^2$ —su
segunda derivada es la varianza de Gibbs— y $c=\mu\Vert\theta_X\Vert^2$ lineal en $t$. La
estacionariedad fija $c=2\varphi'(1)$ y deja $-4\varphi''(1)$. Mecanizada en dimensión y
número de regiones generales; (ii) sin postular segundas derivadas, por la definición de
derivada y el valor medio; Apéndice O.

*Demostración de (iii).* La conducta ve sólo $\overline W=W_q^\top W_k$, y la rotación
$(W_q,W_k)\mapsto(OW_q,OW_k)$ deja fijos $\overline W$ y $\Vert\theta\Vert^2$. Para $\Omega$ antisimétrica,
$d\overline W=W_q^\top(\Omega^\top+\Omega)W_k=0$, así que el campo es equivariante,
$\bar g(O\theta)=O\cdot\bar g(\theta)$, y derivando en un estacionario,
$J(\Omega W_q,\Omega W_k)=\Omega\cdot\bar g(\theta^*)=0$. Con $d\ge2$ y $\theta_X\neq0$ existe $\Omega$ con
$(\Omega W_q,\Omega W_k)\neq0$, y ése es el vector del núcleo. El otro jugador no lo siente: ve sólo
$\overline W$. Mecanizada a $d$ general, con la sensibilidad de $x^*$ como mapa lineal arbitrario.
El *weight decay* rompe el gauge de escala de K.4, no éste.

*Demostración de (iv).* $\mu W_qW_q^\top=-W_kG^\top W_q^\top$ y $\mu W_kW_k^\top=-W_qGW_k^\top$, con
$G$ el gradiente de $-\ln Z$ en $\overline W$, son traspuestas una de la otra, y la primera es simétrica.
Con $G=-p\,\langle e\rangle_w^\top/T$ de rango uno, las condiciones despejan $W_q=s\,u^\top$ y
$W_k=r\,v^\top$, y el balance fuerza $s\parallel r$ y $\vert s\vert\vert u\vert=\vert r\vert\vert v\vert$,
de donde $\Vert \overline W\,\Vert_F=\vert s\vert^2\vert u\vert^2=\tfrac12\Vert\theta_X\Vert^2$. En rango uno
$\Vert \overline W\,\Vert_F=\Vert \overline W\,\Vert_*$, así que el balanceado alcanza el mínimo de la caracterización
$\Vert \overline W\,\Vert_*=\min_{\overline W=U^\top V}\tfrac12(\Vert U\Vert_F^2+\Vert V\Vert_F^2)$ (Srebro, Rennie y
Jaakkola, 2005, Lema 1). La curvatura es la de (i) con penalización lineal en el parámetro
natural. Mecanizada a $d$ general; Apéndice O.

*Demostración de (v).* Sobre el rayo $\mathcal F^\mu_X=-\varphi(s^k)+c\,s^m$; la
estacionariedad fija $k\varphi'(1)=mc$, con $c>0$ si $\mu>0$, y al sustituirla en
$-k(k-1)\varphi'-k^2\varphi''+m(m-1)c$ queda la ley. Con $m\le k$ los dos términos son
$\le0$ y el segundo es $<0$ por la positividad de la varianza de Gibbs; de la curvatura
negativa a «no es mínimo local», el argumento de (ii). El criterio exacto sale de factorizar
$k(m-k)\varphi'-k^2\varphi''=k\,[(m-k)\varphi'-k\varphi'']$ con $k>0$. La curvatura está mecanizada para
$k$ y $m$ generales, y el paso a «no es mínimo local» también; con el criterio, las tres instancias y la de $k=3$ como corolarios. El valor:
$\varphi$ es convexa en $t=s^k$ con $\varphi'(t)\uparrow\alpha_{\max}/T$, así que
$t\,\alpha_{\max}/T\le\varphi(t)\le t\,\alpha_{\max}/T+\ln R$, y el signo de
$c-\alpha_{\max}/T$ decide a grados iguales; la cota $\alpha_j\le\Vert p\Vert R_E\Vert\theta_X\Vert^2/2$
se alcanza alineando $W_qp$ con $W_ke_j$. Mecanizado con dos regiones para $k=m=2$ y para
$k=1$, $m=2$; Apéndice O.

*Demostración de (vi).* $\ln Z$ es conjuntamente convexa en $(q,\Theta)$ —*log-sum-exp* de un
mapa afín— y minimizar parcialmente preserva la convexidad. El mínimo en $q$ existe y es único porque
el origen es interior al casco de las regiones (Apéndice K.13). La desigualdad de convexidad tomada en
el equilibrio, donde el centroide se anula, da $L(\Theta')\ge L(\Theta)+\langle
s(\Theta')-s(\Theta),w^*\rangle$: es el subgradiente, y tomada desde un punto intermedio hacia los
dos extremos da la convexidad. Sumar $tI$ a $\Theta$ sube cada $s_i$ en $t\Vert e_i\Vert^2$, así que,
por el subgradiente, $L$ sube al menos $t\sum_iw_i^*\Vert e_i\Vert^2>0$: positivo porque cada $w_i^*>0$ y las
regiones que rodean al origen no están todas en él.

Para el umbral, el Hessiano de
$L$ está acotado por el de $\ln Z$ en $\Theta$ a $q$ fijo —un complemento de Schur—, que es
$\mathrm{Cov}_{w^*}(\mathrm{vec}\,ee^\top)\preceq R_e^4I$. Con el lema de Hoeffding la cota de suavidad es
$L(\Theta')\le L(\Theta)+\langle w^*,s'-s\rangle+\tfrac{R_e^4}{2}\Vert\Theta'-\Theta\Vert_F^2$. En el punto
medio de dos puntos los términos de primer orden se cancelan, así que con $2\mu>R_e^4$ no hay dos
mínimos y toda sucesión minimizante es de Cauchy, cuyo límite alcanza el ínfimo y cumple
$2\mu\Theta^*=\langle ee^\top\rangle_{w^*}$. Mecanizados la convexidad conjunta, el subgradiente, la
convexidad de $L$, la cota de suavidad, el desborde y el umbral entero: Apéndice O. Comprobado también numéricamente:
límite único desde tres arranques en 30 de 30 juegos con $\mu=0.6R_e^4$, desborde en 30 de 30 sin
penalización, convexidad sin excepción en 400 rectas y envolvente hasta $3\cdot10^{-9}$. $\blacksquare$

---

<!-- id: cffa5935-21b0-432b-b69d-1b68d2b5ebc8 -->
## Apéndice L. El bivector: de la valencia al juego de reglas

La valencia se generaliza a un multivector de Clifford (L.1). Su parte de grado
2 es el "conflicto" que el escalar descarta. La parte antisimétrica $A$ de Bendixson del Jacobiano
del juego lento de reglas (Apéndice K.8) también es un bivector, salvo isomorfismo, pero en el
espacio de reglas $\Theta$ (L.2): el mismo objeto algebraico en otro espacio, y ningún resultado
ata el uno al otro. En el límite de autómata
celular de la Proposición 1 ese mismo grado está cuantizado —nulo en el acierto, unitario
en cualquier error— (L.3).

Ningún resultado del cuerpo requiere este apéndice. La lectura rotacional de la Reina Roja de L.2
descansa sobre el juego lento de reglas del Apéndice K: es el Jacobiano de **ese** juego el
que se descompone, así que si K cayera, L.2 caería con él. La cadena de los autómatas —Proposición 1,
Proposición 16 (L.3), Proposición 21 y Corolario 6 (L.4)— no depende de K ni de L.1–L.2 más allá
de la Definición 10.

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

Por sí sola, la Definición 10 re-etiqueta el producto interno; el contenido está en lo que le pasa
a $N\wedge C_i$ en el juego lento de reglas y en el autómata celular.

<!-- id: 4764bcb5-6313-49fe-8d8e-7205c2aed010 -->
### L.2 El bivector es la parte antisimétrica del Jacobiano del juego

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
> $\iota$ manda la base $\{e_ie_j\}_{i<j}$ en la base $\{E_{ij}-E_{ji}\}_{i<j}$ de $\mathfrak{so}(m)$, luego es un
> isomorfismo. $\blacksquare$

<!-- id: 94515021-7317-489f-bbd1-74fcf3ff9438 -->
> **Corolario 3 (la parte antisimétrica del Jacobiano es un bivector).** Sea $J=S_J+A$ la descomposición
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
> tómese $B_A:=\iota^{-1}(A)$. Caso lineal-cuadrático: de la Proposición 9(v),
> $A=\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\begin{pmatrix}0&-1\\1&0\end{pmatrix}$, y del Lema 3 con $i=1,j=2$,
> $\iota(e_1e_2)=E_{12}-E_{21}=\begin{pmatrix}0&1\\-1&0\end{pmatrix}$; luego
> $A=-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}\,\iota(e_1e_2)=\iota\big(-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2\big)$, y por
> la inyectividad de $\iota$, $B_A=-\frac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2$. $\blacksquare$

<!-- id: 6ce8a7df-d279-4db5-b3cf-83ab7ade122b -->
> **Proposición 11 (la parte antisimétrica del Jacobiano del juego es retroalimentación pura).** Bajo la estabilidad rápida,
> con $\mathcal{F}_X\in C^2$: sea $H:=\mathrm{blockdiag}\big(\nabla^2_{\theta_P\theta_P} \mathcal{F}_P,\ \nabla^2_{\theta_E\theta_E}\mathcal{F}_E\big)$ (simétrica, por bloques
> diagonales cada uno Hessiano) y $G$ la matriz apilada de bloques
> $\nabla^2_{\theta_X x}\mathcal{F}_X$; con $\Sigma:=G\,D_\theta x^*(\theta)$ (Lema 2(i))
> ($\Sigma$: el efecto indirecto que cada jugador siente a través del reajuste del
> equilibrio rápido, no de su propio Hessiano), el Lema 2(ii) da $J=H+\Sigma$. Entonces:
> **(i)** $A=\tfrac12(\Sigma-\Sigma^\top)$: $H$ no aporta nada a la parte antisimétrica.
> En particular, si $D_\theta x^*(\theta^*)=0$, $J=H$ es simétrico, el espectro es real
> (Proposición 7(iii)), y el régimen Reina Roja de la Definición 9 es **imposible** —sin
> sensibilidad del equilibrio rápido a las reglas, Nash miope estricto (Proposición 6(ii))
> y estabilidad dinámica coinciden exactamente.
> **(ii)** $|\mathrm{Im}\,\lambda|\le\|A\|_2\le\|\Sigma\|_2\le\|G\|_2\|D_\theta F\|_2\,/\, \sigma_{\min}(I-D_xF)$ para todo
> $\lambda\in\mathrm{spec}(J)$. Si $D_xF$ es normal, $\sigma_{\min}(I-D_xF)=\min_i|1-\lambda_i(D_xF)|\ge1-\rho(D_xF)$:
> la cota sólo puede crecer sin límite cuando un autovalor de la capa rápida se acerca a $+1$, y su
> forma gruesa $1/(1-\rho)$ diverge en todo el borde $\rho\to1$ (Proposición 4). La velocidad de
> rotación del juego lento de reglas queda acotada por el inverso de esa distancia.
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
> **Verificación lineal-cuadrática.** Con $\mathcal{F}_P,\mathcal{F}_E$ de la Proposición 9, $H=I$ y
> $G=\begin{pmatrix}0&\alpha_{\text{fast}}-1\\1+\beta_{\text{fast}}&0\end{pmatrix}$; $H+G\,D_\theta x^*$ reproduce la $J$ de
> la Proposición 9(ii) entrada por entrada, y $\tfrac12(\Sigma-\Sigma^\top)$ da exactamente
> $A_{12}=-(2+\beta_{\text{fast}}-\alpha_{\text{fast}})/2\Delta_{\text{fast}}$ de la Proposición 9(v).

<!-- id: be4dfbf1-86c1-4624-a84b-5ae31f88e44c -->
> **Proposición 12 (criterio exacto en $m=2$, en vocabulario de bivector).** Para $m=2$
> ($\Theta\cong\mathbb{R}^2$), en un estacionario $\theta^*$ con las hipótesis del Teorema 1, con $J=S_J+A$ (Proposición 7) y $B_A=A_{12}\,e_1e_2$
> (Corolario 3, $\|B_A\|=|A_{12}|$):
> $$\det J = \det S_J + \|B_A\|^2, \qquad \mathrm{tr}\,J=\mathrm{tr}\,S_J \text{ (ya Proposición 7(iv))};$$
> por tanto $\theta^*$ es exponencialmente estable para la ecuación lenta $\iff \mathrm{tr}\,S_J>0$ y
> $\det S_J+\|B_A\|^2>0$. En particular: **(a)** en la ecuación lenta, la parte rotacional nunca desestabiliza a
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
> **Verificación lineal-cuadrática.** $\det S_J+A_{12}^2 = \big[(1-\beta_{\text{fast}})(1+\alpha_{\text{fast}})-\tfrac{(\alpha_{\text{fast}}+\beta_{\text{fast}})^2}{4} +\tfrac{(2+\beta_{\text{fast}}-\alpha_{\text{fast}})^2}{4}\big]/\Delta_{\text{fast}}^2$; usando $(2+\beta_{\text{fast}}-\alpha_{\text{fast}})^2-(\alpha_{\text{fast}}+\beta_{\text{fast}})^2=4(1+\beta_{\text{fast}})(1-\alpha_{\text{fast}})$,
> el corchete colapsa a $2\Delta_{\text{fast}}$, dando $2/\Delta_{\text{fast}}=\det J$: coincide exactamente con la Proposición
> 9(ii). Esto muestra, en vocabulario de bivector, por qué la ecuación lenta de la Proposición 9 sólo
> pierde la estabilidad al cruzar $\mathrm{tr}\,S_J=0$ (en tiempo continuo la parte adversarial nunca es la
> causa; para el iterado, ver «Continuo vs. discreto» más abajo) y da a la Definición 9 una
> caracterización cerrada que cubre todo el caso lineal-cuadrático.

<!-- id: 10b692c4-9263-4ea6-a089-a0434c30ee46 -->
> **Corolario 4 (árbol de decisión completo a $m=2$).** Con $\omega:=\|B_A\|$ y
> $(\mathrm{tr}\,S_J,\det S_J,\omega)$ de la Proposición 12, todo estacionario $\theta^*$ a
> $m=2$, con las hipótesis del Teorema 1, cae en exactamente una rama de la ecuación lenta:
> **(i)** $\det S_J+\omega^2<0$: espectro real de signos opuestos (silla) — inestable
> (Teorema 1(ii)), sin rotación, no es destino de aprendizaje;
> **(ii)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J>0$: atractor-fijo (Teorema 1(i)) — nodo si
> $\omega\le\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$, espiral si no;
> **(iii)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J<0$: repulsor, no destino — Reina Roja
> (Definición 9) exactamente cuando $\omega>\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$ (espiral
> saliente), escalada monótona sin rotación si no;
> **(iv)** $\det S_J+\omega^2>0$, $\mathrm{tr}\,S_J=0$: filo (Teorema 1(iii)) — centro lineal,
> espectro $\pm i\sqrt{\det J}$, y por lo tanto **siempre** Reina Roja en el sentido de la
> Definición 9: con $\mathrm{tr}\,S_J=0$ es $\det S_J=-\lambda_1(S_J)^2\le0$, y
> $\det S_J+\omega^2>0$ ya es $\omega>\sqrt{-\det S_J}=\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$.
> Para la ecuación diferencial no lineal es inconcluso: lo deciden los términos no lineales (el primer
> coeficiente de Lyapunov, si no se anula); en el caso lineal (Proposición 9) toda órbita es un ciclo exacto;
> **(v)** $\det S_J+\omega^2=0$: $0\in\mathrm{spec}(J)$, degenerado, inconcluso —incluye
> $\mathrm{tr}\,S_J=0=\det S_J+\omega^2$ simultáneo—.
> Las cinco ramas son mutuamente excluyentes y agotan $(\mathrm{tr}\,S_J,\det S_J,\omega)$: (i)
> y (v) parten según el signo de $\det S_J+\omega^2$; dentro de $\det S_J+\omega^2>0$, (ii)–(iv)
> parten según el signo de $\mathrm{tr}\,S_J$.
>
> *Demostración.* $\lambda_\pm=\tfrac12(\mathrm{tr}\,J\pm\sqrt{(\mathrm{tr}\,J)^2-4\det J})$
> con $\mathrm{tr}\,J=\mathrm{tr}\,S_J$, $\det J=\det S_J+\omega^2$ (Proposición 12);
> $(\mathrm{tr}\,J)^2-4\det J=(\mathrm{tr}\,S_J)^2-4\det S_J-4\omega^2 =(\lambda_1(S_J)-\lambda_2(S_J))^2-4\omega^2$ (pues $S_J$ es simétrica), que cambia de signo
> exactamente en $\omega=\tfrac12(\lambda_1(S_J)-\lambda_2(S_J))$; sustituyendo en cada rama de
> $\det J$ (positivo/negativo/nulo) y el signo de $\mathrm{tr}\,S_J$ da la lista. $\blacksquare$

<!-- id: 7b816721-32c2-4ac6-94dc-67faec17a4ed -->
> **Proposición 13 (a $m=2$, la ecuación lenta no tiene caos acotado; Poincaré–Bendixson).** Para
> $m_P=m_E=1$ ($\theta\in\mathbb{R}^2$, la dimensión de la Proposición 9, con un campo lento $C^1$ cualquiera), bajo la estabilidad rápida con
> $\mathcal{F}_X\in C^2$ (luego $\bar g\in C^1$, Lema 2(ii)), toda órbita acotada hacia
> adelante de la ecuación lenta $\dot\theta=-\bar g(\theta)$ tiene, como conjunto
> $\omega$-límite —**si los estacionarios de ese conjunto $\omega$-límite son aislados**, y
> entonces son finitos, porque el conjunto es compacto (el caso genérico, el de la forma clásica
> del teorema)—, un
> punto estacionario, una órbita periódica, o una conexión finita de esos estacionarios por
> órbitas homoclínicas/heteroclínicas. (Si los estacionarios **no** son aislados, el
> conjunto $\omega$-límite puede contener infinitos puntos fijos —un continuo— en vez de una
> conexión finita; ese caso queda fuera de la tricotomía anterior, pero no de la conclusión
> que sigue: en el plano, si el conjunto $\omega$-límite no contiene una órbita periódica,
> cada punto no estacionario suyo tiene sus límites $\alpha$ y $\omega$ hechos de puntos
> fijos —el argumento de la sección transversal no usa que sean finitos—, así que el conjunto
> sigue hecho sólo de puntos fijos y de órbitas que los conectan.) En particular,
> **la ecuación lenta del juego escalar no tiene el destino caos-acotado** (Definición 6, leída
> sobre el flujo): la Definición 6 lo pide a un conjunto $\omega$-límite que no esté hecho sólo de
> puntos fijos, ciclos y conexiones entre puntos fijos, y en el plano no hay otro —hace falta
> $m\ge3$—. El iterado de paso finito no está cubierto (último párrafo). Una órbita acotada sí puede tener $\Lambda>0$ en el plano (la que converge a una
> silla por su variedad estable), y por eso la Definición 6 no define el caos por $\Lambda$
> sola. El destino complejidad-marginal sobrevive sólo como acumulación en un ciclo
> heteroclínico o, con estacionarios no aislados, en un continuo de ellos (Definición 6).
>
> *Demostración.* Aplicación directa del teorema de Poincaré–Bendixson a
> $\dot\theta=-\bar g(\theta)$ con $\bar g\in C^1(\mathbb{R}^2)$: resultado clásico de
> sistemas dinámicos planos —el conjunto $\omega$-límite de una órbita acotada de un flujo
> autónomo $C^1$ en $\mathbb{R}^2$ es un punto fijo, un ciclo, o una conexión de puntos
> fijos—, que excluye por construcción el comportamiento caótico acotado. Para el campo
> lineal de la Proposición 9 no hace falta el teorema: con $\tilde J=-J$ y $\det\tilde J=2/\Delta_{\text{fast}}>0$,
> la forma $W:=\det\tilde J\,|\theta|^2+|\tilde J\theta|^2$ cumple $\dot W=2\,\mathrm{tr}\tilde J\,|\tilde J\theta|^2$
> (por Cayley–Hamilton, $\tilde J^2=\mathrm{tr}\tilde J\,\tilde J-\det\tilde J\,I$). Si $\mathrm{tr}\tilde J<0$, $\dot W\le-\zeta W$
> para algún $\zeta>0$ y toda órbita converge a $0$; si $\mathrm{tr}\tilde J>0$, $W$ crece
> exponencialmente salvo en el origen, la única órbita acotada; si $\mathrm{tr}\tilde J=0$ —el
> régimen $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ de la Proposición 9—, $\tilde J^2=-\det\tilde J\,I$ y
> $\theta(t)=\cos(\omega t)\,\theta_0+\omega^{-1}\sin(\omega t)\,\tilde J\theta_0$, $\omega=\sqrt{\det\tilde J}$, es la
> única solución por $\theta_0$, periódica. $\blacksquare$
>
> La acotación hacia adelante es una **hipótesis**: no se produce aquí una región de
> atrapamiento (*trapping region*) para $\bar g$ que la garantice a priori. La conclusión no se
> vacía, porque el destino caos-acotado (Definición 6) sólo está definido para órbitas
> acotadas. Decidir si una órbita dada es acotada sigue abierto, caso por caso: no es una
> consecuencia de $\bar g\in C^1$.
>
> Lectura vía el Hecho 5, con la misma cautela que en el Teorema 1: lo anterior es sobre la
> ecuación diferencial, no directamente sobre el iterado; el Hecho 5 sólo garantiza convergencia a un
> conjunto invariante internamente encadenado-transitivo, y verificar que esa noción
> coincide con la tricotomía de Poincaré–Bendixson en el caso acotado queda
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
> Proposición 12(a) **no generaliza**, y el $\det$ deja de ser monótono en $\|B_A\|$: con
> $S_J=\mathrm{diag}(1,1,-1)$ ($\mathrm{tr}\,S_J=1>0$) y eje $\omega=(0,0,\omega_3)$,
> $\det J=-1-\omega_3^2$ decrece estrictamente en $\|B_A\|$ —la rotación profundiza una silla
> que ya estaba—. Con $S_J=\mathrm{diag}(2,1,-1)$ y
> $\omega=(0,\omega_2,0)$, en cambio, $\det J=-2+\omega_2^2$; para que "estabiliza"
> signifique positivo-estable (no sólo $\det J>0$) hace falta verificar las tres
> condiciones de (iii): $\mathrm{tr}\,S_J=2>0$ ✓; $\det J>0\iff\omega_2^2>2$; y
> $\mathrm{tr}\,S_J\cdot(e_2(S_J)+\omega_2^2)>\det J$, es decir
> $2\big((2\cdot1+2\cdot(-1)+1\cdot(-1))+\omega_2^2\big)>-2+\omega_2^2 \iff 2(\omega_2^2-1)>\omega_2^2-2\iff\omega_2^2>0$,
> siempre cierta. Las tres se satisfacen exactamente cuando $\omega_2^2>2$, así que
> $J$ **estabiliza** para
> $\omega_2>\sqrt2$. Y la rotación **sí** desestabiliza un juego estable: en
> $\omega=(0,2,0)$ el Jacobiano es positivo-estable, y sumar rotación sobre un segundo eje,
> $\omega=(0,2,2)$ —$\|B_A\|^2$ de $4$ a $8$—, da $\det J=-2<0$, que ningún Jacobiano
> positivo-estable tiene. Lo que decide a $m\ge3$ no es la norma $\|B_A\|$ sino el eje relativo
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
> conjugados $\pm i\mu_k$); $\det(I+\tilde A)=\prod_k(1+i\mu_k)(1-i\mu_k) =\prod_k(1+\mu_k^2)$. **(v)** Sustitución directa en (ii) para los tres $\det J$; el segundo caso
> además verifica las tres condiciones de (iii) explícitamente (texto principal arriba),
> no sólo $\det J>0$. $\blacksquare$

**Continuo vs. discreto: la doble vida del bivector.** Las Proposiciones 12–14 son hechos de
**tiempo continuo**: gobiernan la ecuación lenta de reglas $\dot\theta=-\bar g(\theta)$ vía
Routh-Hurwitz, que a $m=2$ pide $\mathrm{tr}\,J>0$ y $\det J>0$, sin techo. La capa **rápida** —el
mapa discreto $x_{t+1}=F(x;\theta)$ de la estabilidad rápida— se rige en cambio por Schur-Cohn: ambos
autovalores de una matriz real $2\times2$ con traza $\tau$ y determinante $\delta$ caen en
$|\lambda|<1$ syss $|\delta|<1$ **y** $|\tau|<1+\delta$. La misma identidad algebraica vale
($\det(S'+A')=\det(S')+\omega^2$ para $A'$ antisimétrica $2\times2$ con entrada $\omega$), y la
condición $|\tau|<1+\delta$ sigue mejorando con el acoplamiento. Pero el techo $|\delta|<1$
**puede romperse**. Para cualquier acoplamiento
$\omega\ne0$ fijo existe un régimen con $\delta$ ya suficientemente cerca de $1$ donde
sumar $\omega^2$ lo empuja por encima: aparece un autovalor fuera del disco que no existía en
$\omega=0$ (un par complejo conjugado si $\tau^2<4\delta$).

El juego lento tiene la misma doble vida. El bivector nunca perjudica a la **ecuación** lenta a
$m=2$. Pero el juego de la Definición 7 es el **iterado** de paso $\eta_s$, y ahí sí puede: cada modo
contrae syss $\eta_s<2\,\mathrm{Re}\,\lambda/|\lambda|^2$ (Apéndice B.3), y la rotación agranda $|\lambda|$ sin mover
$\mathrm{Re}\,\lambda$. Con $S_J=I$ y $\eta_s=\tfrac12$, $\omega=0$ da $\lambda=1$ y el modo contrae; $\omega=2$ da
$\lambda=1\pm2i$, el umbral baja a $2/5$, y $|1-\tfrac12(1\pm2i)|^2=1{,}25>1$. Esto no reabre la
estabilidad rápida del cableado amortiguado de un jugador: ahí el Lema de Banach del Apéndice K.3
acota la norma entera de $D_xF$ por $(1-\alpha)+\alpha c<1$ a temperatura alta, rotación incluida. En la
recursión aditiva de la Definición 1, en cambio, subir $T$ no protege: $D_pb\to0$ y $D_xF\to I$, el
borde neutro. *(Verificación mecánica de la identidad y del cruce de $\delta$: Apéndice O.)*

<!-- id: a6c36731-9442-42b9-accb-18a347274c1b -->
### L.3 El grado 2 se anula en el límite de autómata celular

A temperatura cero la atención colapsa a un autómata celular clásico (Proposición 1, §2.3):
sólo importa acertar o no acertar el vecindario. En ese mismo límite el bivector —el "conflicto"
de L.1, lo que la necesidad y una condición no comparten; aquí la necesidad es una clave, así que
mide lo que dos opciones no comparten— también es todo-o-nada, pero no porque
se apague: cada término queda cuantizado, y lo que se apaga es su peso.

<!-- id: c875b005-c80f-447e-af11-9aa3e63306be -->
> **Proposición 15 (el conflicto en el puente autómata→atención: nulo en el acierto, unitario en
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
> Por lo tanto la Proposición 1 vive entera en el grado 0 de la valencia multivector:
> generalizar a Clifford no cambia el límite duro. Lo que depende de $T$ y se anula con
> $T\to0$ es el **peso** $\exp(\alpha_i/T)/Z$ de cada término (§2.1, Definición 1), no el
> bivector de cada error. El grado 2 agregado es la suma de esos bivectores unitarios pesada
> por los pesos de los errores (Observación 12, más abajo).
>
> *Demostración.* (i) $a\wedge a := \tfrac12(a^2-a^2)=0$ para todo vector $a$ (definición
> del producto cuña); con $a=\delta_{i^\star}$ se sigue la identidad. (ii) Para vectores
> ortonormales distintos $\delta_{i^\star}, \delta_i$ ($i\neq i^\star$), el producto
> geométrico es $\delta_{i^\star}\delta_i = \langle\delta_{i^\star},\delta_i\rangle + \delta_{i^\star}\wedge\delta_i = 0 + \delta_{i^\star}\wedge\delta_i$ (el producto interno
> se anula por ortonormalidad), y $\delta_{i^\star}\wedge\delta_i$ **es**, por definición,
> el elemento de la base ortonormal canónica de $\Lambda^2(\mathbb{R}^m)$ asociado al par
> $(i^\star,i)$; su norma en esa base es $1$ por construcción. $\blacksquare$

La Proposición 15 asumió claves ortogonales entre sí (`one-hot`). No hace falta: alcanza
con que cada clave se parezca más a sí misma que a cualquier otra. Eso mide la brecha $g$ de abajo,
que fija qué tan rápido se endurece la regla cuando $T\to0$.

<!-- id: 4cc3f233-fedc-4cde-8247-31c484c1f32f -->
> **Proposición 16 (la ortonormalidad no es necesaria; la brecha de Gram fija la tasa).** En la
> construcción de la Proposición 1 —consulta $N=C_{i^\star}$ para el vecindario acertado
> $i^\star$—, sean las claves $C_i\in\mathbb{R}^d$ **arbitrarias**
> (no necesariamente ortonormales). Sea la brecha de autodominancia de Gram
> $g:=\min_i\big(\langle C_i,C_i\rangle-\max_{j\neq i}\langle C_i,C_j\rangle\big)$.
> **(i)** Si $|\mathsf A|\ge2$, $F_{CA}=\lim_{T\to0^+}G_{att}(T)\circ\mathrm{enc}$ vale **para toda regla** $\varphi$
> **si y sólo si** $g>0$; en particular **cualquier familia de
> vectores unitarios distintos** cumple $g>0$, sin necesidad de ortogonalidad, mientras que
> familias linealmente independientes pero **no unitarias** pueden tener $g\le0$ y romper el
> puente (contraejemplo en la demostración). El cuantificador sobre la regla es parte del
> enunciado: para una regla fija el "sólo si" no vale —el puente puede sobrevivir aunque
> $g\le0$, por coincidencia de virtudes o porque una tercera clave absorbe el peso de las dos
> que colisionan—.
> **(ii)** Para $T>0$, con $V_{\max}:=\max_i|V_i|$ y $m$ vecindarios, $|b(T)-V_{i^\star}| \le 2V_{\max}(m-1)e^{-g/T}$ uniformemente; para claves unitarias,
> $g\ge\tfrac12\min_{i\neq j}\|C_i\wedge C_j\|^2$ (la Proposición 15(ii) es el caso extremal
> $\|C_i\wedge C_j\|=1$, $g=1$): la brecha, y con ella la tasa de la aproximación blanda, está
> acotada por debajo por la norma mínima del bivector de conflicto entre claves distintas. La cota no
> se invierte: claves opuestas tienen bivector nulo y $g=2$.
> **(iii)** Sea $\delta_{\mathsf A}:=\min_{a\neq a'\in \mathsf A}|a-a'|$ y $\psi$ el redondeo al elemento más
> cercano de $\mathsf A$. Si $T<T^\star:=g\,/\,\ln\!\big(4V_{\max}(m-1)/\delta_{\mathsf A}\big)$, entonces
> $\psi\circ G_{att}(T)\circ\mathrm{enc}=F_{CA}$ **exactamente**, para todo
> $T\in(0,T^\star)$ —una factorización exacta a temperatura finita, no sólo en el límite, con
> lectura de redondeo—. El logaritmo es positivo en cuanto alguna virtud difiere de $V_{i^\star}$
> (entonces $\delta_{\mathsf A}\le2V_{\max}$ y $m\ge2$); si ninguna difiere, $b(T)=V_{i^\star}$ a toda
> $T$ y no hace falta umbral. Con el mismo umbral vale para toda la órbita: si la regla no es
> constante y $T\in(0,T^\star)$, el recorrido redondeado coincide con el del autómata en todos
> los pasos, $(\psi\circ G_{att}(T)\circ\mathrm{enc})^k=F_{CA}^k$ para todo $k\ge0$, con
> cualquier regla de desempate del redondeo.
>
> *Demostración.* (i) Con $\alpha_i:=\langle N,C_i\rangle$, $N=C_{i^\star}$: si $g>0$,
> $\alpha_i-\alpha_{i^\star}\le-g<0$ para $i\neq i^\star$, luego
> $\mathrm{softmax}(\alpha/T)_i\to0$ y $\mathrm{softmax}(\alpha/T)_{i^\star}\to1$ cuando
> $T\to0^+$, dando la Proposición 1. Si $g\le0$, hay claves $i^\star\neq i$ con
> $\alpha_i\ge\alpha_{i^\star}$, luego $w_{i^\star}\le w_i$ y, como $w_{i^\star}+w_i\le1$,
> $w_{i^\star}\le\tfrac12$ a toda temperatura; con dos letras $a\neq a'$ de $\mathsf A$ y la regla
> $V_{i^\star}=a$, $V_k=a'$ para $k\neq i^\star$, queda $b(T)-a=(a'-a)(1-w_{i^\star})$, luego
> $|b(T)-V_{i^\star}|\ge|a'-a|/2$ para todo $T>0$ y el puente falla. Con una sola letra
> toda regla es constante, $b(T)=V_{i^\star}$ a toda $T$, y el «sólo si» no vale. Unitarias
> distintas: $\langle C_i,C_i\rangle=1>\cos\theta_{ij}=\langle C_i,C_j\rangle$ para
> $C_i\neq C_j$ ($\theta_{ij}\in(0,\pi]$). Contraejemplo no unitario: $C_1=(1,0)$,
> $C_2=(2,0.1)$ (linealmente independientes); $\langle C_1,C_1\rangle=1<2=\langle C_1,C_2\rangle$, luego $g\le-1$ y el vecindario de $C_1$ recupera erróneamente $V_2$.
> (ii) $w_i:=\mathrm{softmax}(\alpha/T)_i\le e^{(\alpha_i-\alpha_{i^\star})/T}\le e^{-g/T}$
> para $i\neq i^\star$ (con $w_{i^\star}\le1$); $|b(T)-V_{i^\star}|=|\sum_{i\neq i^\star} w_i(V_i-V_{i^\star})|\le2V_{\max}(m-1)e^{-g/T}$. Para claves unitarias,
> $\langle C_i,C_i\rangle-\langle C_i,C_j\rangle=1-\cos\theta_{ij}=2\sin^2(\theta_{ij}/2) \ge\tfrac12\sin^2\theta_{ij}=\tfrac12\|C_i\wedge C_j\|^2$ (pues
> $\cos^2(\theta_{ij}/2)\le1$, y $\|a\wedge b\|=\sin\theta$ para vectores unitarios). (iii)
> La cota de (ii) es $<\delta_{\mathsf A}/2$ exactamente cuando $T<T^\star$; luego, para todo
> $a\in \mathsf A\setminus\{V_{i^\star}\}$, $|b(T)-a|\ge|V_{i^\star}-a|-|b(T)-V_{i^\star}|> \delta_{\mathsf A}-\delta_{\mathsf A}/2=\delta_{\mathsf A}/2>|b(T)-V_{i^\star}|$, luego $\psi(b(T))=V_{i^\star}$.
> $\blacksquare$

La dependencia del umbral en la brecha tiene precedente. Yang, Strobl, Chiang y Angluin (2024)
simulan atención dura con atención blanda usando una temperatura que depende de la menor brecha
entre el puntaje máximo y los demás. Lo propio de la Proposición 16 es el umbral explícito $T^\star$
y su mecanización.

<!-- id: 932ae7c9-744f-488e-b42d-017742047896 -->
> **Proposición 17 (la distancia de Kantorovich de un paso a $T>0$, sin redondear).** En las
> condiciones de la Proposición 16, léase $w(T):=(w_1(T),\dots,w_m(T))$ —con
> $w_i(T)=\mathrm{softmax}(\alpha/T)_i$— como una distribución de probabilidad sobre el
> codebook $\{V_1,\dots,V_m\}$ (la lectura de política de muestreo de la Observación 13,
> no la media determinista $b(T)=\sum_iw_iV_i$ de la Definición 1), y sea $d$
> **cualquier** métrica sobre los vecindarios $\{1,\dots,m\}$ —en particular la distancia de Hamming
> entre sus configuraciones—, con $d_V(V_i,V_j):=d(i,j)$. Defínase la distancia de Kantorovich
> entre la transición blanda $G_{att}(T)$ y su sombra dura $F_{CA}=\delta_{V_{i^\star}}$
> como
> $$\mathcal K(T) := W_1\big(w(T),\,\delta_{V_{i^\star}}\big) = \inf_{\pi\in\Pi(w(T),\delta_{V_{i^\star}})}\sum_{i,j}\pi(i,j)\,d_V(V_i,V_j).$$
> Entonces, para todo $T>0$:
> **(i)** $\mathcal K(T)=\sum_{i}w_i(T)\,d_V(V_i,V_{i^\star})$ **exactamente** —sin brecha de
> optimización—.
> **(ii)** $\mathcal K(T)\le d_{\max}\,(m-1)\,e^{-g/T}$, con
> $d_{\max}:=\max_{i\neq i^\star}d_V(V_i,V_{i^\star})$ (finito: codebook de tamaño
> $m$); en particular $\mathcal K(T)\to0$ cuando $T\to0^+$, a la misma tasa exponencial
> $e^{-g/T}$ de la Proposición 16(ii), y para $d_V=|\cdot|$ (Euclídea) $\mathcal K(T)$
> **domina** —no reproduce— esa cota: $|b(T)-V_{i^\star}|\le \mathcal K_{|\cdot|}(T)$.
>
> *Demostración.* **(i)** El conjunto de acoplamientos $\Pi(w(T),\delta_{V_{i^\star}})$
> —distribuciones conjuntas con primera marginal $w(T)$ y segunda marginal
> $\delta_{V_{i^\star}}$— tiene un único elemento: la segunda marginal fuerza toda la masa
> sobre la fibra $y=V_{i^\star}$, y la primera marginal fuerza
> $\pi(V_i,V_{i^\star})=w_i(T)$ para cada $i$; no hay optimización que resolver, y el
> costo de ese único acoplamiento es $\sum_iw_i(T)d_V(V_i,V_{i^\star})$. **(ii)** Por la
> demostración de la Proposición 16(ii), $w_i(T)\le e^{-g/T}$ para $i\neq i^\star$, y el
> término $i=i^\star$ no aporta ($d_V(V_{i^\star},V_{i^\star})=0$); luego
> $\mathcal K(T)=\sum_{i\neq i^\star}w_i(T)d_V(V_i,V_{i^\star})\le d_{\max}\sum_{i\neq
> i^\star}w_i(T)\le d_{\max}(m-1)e^{-g/T}$. Para $d_V=|\cdot|$,
> $|b(T)-V_{i^\star}|=\big|\sum_iw_i(T)(V_i-V_{i^\star})\big|\le\sum_iw_i(T)|V_i-V_{i^\star}|=\mathcal K_{|\cdot|}(T)$
> por la desigualdad triangular. $\blacksquare$

> **Nota (la masa fuera de blanco encierra a la métrica de Kantorovich).** Con
> $d_{\min}:=\min_{i\neq i^\star}d_V(V_i,V_{i^\star})$,
> $$d_{\min}\,(1-w_{i^\star}(T)) \;\le\; \mathcal K(T) \;\le\; d_{\max}\,(1-w_{i^\star}(T)),$$
> pues $\mathcal K(T)=\sum_{i\neq i^\star}w_i(T)d_V(V_i,V_{i^\star})$ y cada
> $d_V(V_i,V_{i^\star})\in[d_{\min},d_{\max}]$. La entropía, el grado 2 agregado (Observación
> 12, más abajo) y la distancia de Kantorovich son funcionales de la misma cola
> $1-w_{i^\star}(T)$, cada uno con su constante.

<!-- id: 6a944442-c4ce-488f-9b12-f76cfeafdad0 -->
> **Proposición 18 (extensión a trayectorias completas, tablero acotado).** Sea el
> tablero de $N$ celdas ($N<\infty$, el caso "memoria acotada" del Apéndice F.2),
> $d_{\text{tab}}(c,c'):=\#\{\ell : c_\ell\neq c'_\ell\}$ la distancia de Hamming entre
> tableros ($0\le d_{\text{tab}}\le N$), y $\varepsilon(T):=(m-1)e^{-g/T}$ la cota de la masa
> fuera de blanco, $1-w_{i^\star}$, de la demostración de la Proposición 16(ii). Léase la transición blanda **por celda e independiente entre celdas**
> —extensión explícita de la política de muestreo de la Observación 13 a $N$ celdas, no
> una consecuencia de ella—: dado el tablero $c$, cada celda $\ell$ muestrea su próximo
> valor de $w^{(\ell)}(T)$ de forma independiente de las demás. Sea $X_k:=F_{CA}^k(c_0)$
> la órbita dura (determinista) desde $c_0$, y $(Y_k)_{k\ge0}$ la órbita blanda,
> $Y_0=c_0$, $Y_{k+1}\sim G_{att}(Y_k;T)$. Para todo factor de descuento
> $c_{\text{disc}}\in(0,1)$, defínase
> $$D_T(c_0) := \sum_{k=0}^\infty c_{\text{disc}}^k\,\mathbb{E}\big[d_{\text{tab}}(X_k,Y_k)\big].$$
> Entonces $D_T(c_0)$ converge para todo $T>0$, y
> $$D_T(c_0) \;\le\; \frac{c_{\text{disc}}}{(1-c_{\text{disc}})^2}\,N^2\,\varepsilon(T) \;\xrightarrow[T\to0^+]{}\;0,$$
> a la misma tasa exponencial $e^{-g/T}$ de la Proposición 17. Esto extiende la
> métrica de un paso a una divergencia de trayectoria completa descontada, en el
> espíritu de la construcción de Ferns, Panangaden y Precup (2004) —adaptada al caso
> aquí presente, donde un lado de la comparación es determinista—; no se prueba una
> equivalencia formal con su operador de punto fijo general (que en su forma abstracta
> exige una recompensa o etiqueta por estado que este marco no tiene), y el tablero no
> acotado ($N=\infty$) queda fuera: $d_{\text{tab}}\le N$ deja de ser una cota trivial
> y la serie exigiría un control de sumabilidad sobre infinitas celdas no hecho aquí.
>
> *Demostración.* $X_k$ es determinista, así que $\mathbb E[d_{\text{tab}}(X_k,Y_k)]$
> depende sólo de la ley $\mu_k$ de $Y_k$, una función sobre los finitos tableros:
> $\mu_0=\delta_{c_0}$ y $\mu_{k+1}(c')=\sum_c\mu_k(c)\,K_T(c,c')$, con
> $K_T(c,c')=\prod_\ell q^{(\ell)}_c(c'_\ell)$ por la independencia entre celdas y
> $q^{(\ell)}_c(a)=\sum_{i:\,V_i=a}w^{(\ell)}_i(T)$. Sea $P_k:=1-\mu_k(X_k)=P(Y_k\neq X_k)$.
> En $X_k$ cada celda lee su vecindario **verdadero** —el caso $N=C_{i^\star}$ de la
> Proposición 16—, así que $q^{(\ell)}_{X_k}\big((X_{k+1})_\ell\big)\ge w^{(\ell)}_{i^\star}\ge1-\varepsilon(T)$,
> y como $\prod_\ell(1-a_\ell)\ge1-\sum_\ell a_\ell$ para $a_\ell\in[0,1]$,
> $K_T(X_k,X_{k+1})\ge1-N\varepsilon(T)$. Entonces
> $\mu_{k+1}(X_{k+1})\ge\mu_k(X_k)\,K_T(X_k,X_{k+1})\ge\mu_k(X_k)-N\varepsilon(T)$, es decir
> $P_{k+1}\le P_k+N\varepsilon(T)$ con $P_0=0$, y $P_k\le kN\varepsilon(T)$. Como
> $d_{\text{tab}}(X_k,X_k)=0$ y $d_{\text{tab}}\le N$ siempre,
> $\mathbb{E}[d_{\text{tab}}(X_k,Y_k)]\le N\,P_k\le kN^2\varepsilon(T)$.
> Sumando la serie geométrica-ponderada
> $\sum_{k\ge0}k\,c_{\text{disc}}^k=c_{\text{disc}}/(1-c_{\text{disc}})^2$ (válida para
> $c_{\text{disc}}\in(0,1)$) da la cota. La prueba usa sólo la ley de cada $Y_k$, no la de la
> trayectoria entera. $\blacksquare$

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
> distintos de $w$— pero ambas colapsan **juntas**, gobernadas por la misma
> $\varepsilon:=1-w_{i^\star}\le(m-1)\,e^{-1/T}$ (las claves one-hot tienen brecha $g=1$ en la
> Proposición 16), y en esta construcción las dos son exactas:
> $(m-1)\,\|\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\|^2=\varepsilon^2$ y
> $H(w)=\ln\!\big(1+(m-1)e^{-1/T}\big)+\varepsilon/T$, así que
> $\varepsilon/T\le H(w)\le(m-1)e^{-1/T}(1+1/T)$. La entropía lleva un factor $1/T$ de más:
> colapsa con el mismo exponente, pero no a la tasa $e^{-1/T}$ del grado 2. La conducta "máximamente
> enfocada" ($H(w)\to0$, Apéndice C) y el
> acoplamiento "sin conflicto" (grado 2 agregado $\to0$, L.3) son, en el límite duro, la
> misma afirmación leída dos veces. Como los bivectores de error son ortonormales,
> $\Vert\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\Vert\le1-w_{i^\star}\le\sqrt{m-1}\,\Vert\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\Vert$
> (Cauchy–Schwarz), y con la Nota tras la Proposición 17 la distancia de Kantorovich queda entre
> $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces esa norma.
> *(Demostración: $\{\delta_{i^\star}\wedge\delta_i\}_{i\neq i^\star}$ son elementos
> distintos de la base ortonormal canónica de $\Lambda^2(\mathbb{R}^m)$ (Proposición
> 15(ii)), luego mutuamente ortogonales y de norma unitaria; por Pitágoras,
> $\|\sum_{i\neq i^\star} w_i\,\delta_{i^\star}\wedge\delta_i\|^2 = \sum_{i\neq i^\star} w_i^2$, usando que el término $i=i^\star$ se anula por la Proposición 15(i).
> La entropía sale de la Definición 2 sin más: $-\ln w_i=\ln Z-\alpha_i/T$ da
> $H(w)=\ln Z-\sum_iw_i\alpha_i/T$ para cualesquiera valencias, y con $\alpha_i=\delta_{i,i^\star}$
> es $Z=e^{1/T}+m-1$, $w_i=1/Z$ fuera de blanco y $\sum_iw_i\alpha_i=w_{i^\star}$.)*

<!-- id: 1724e8f6-c281-4eb1-96ac-5bb92b9e3eb4 -->
> **Observación 13 (empoderamiento y $H(w)$, bajo una lectura adicional de $w$).** El
> vínculo cuantitativo que el Apéndice D deja pendiente exige leer $w$ como una **política de
> muestreo** —el jugador samplea $V_i\sim w$ en vez de promediar determinísticamente
> $b=\sum_iw_iV_i$ (Definición 1)—: es una **lectura adicional propuesta, no una
> consecuencia de las definiciones del marco** (todas heredan la conducta de la Definición 1,
> un promedio determinista, y bajo ese campo medio el canal acción→estado es degenerado y
> $\mathfrak{E}$ no tiene contenido). Bajo esa lectura: la opcionalidad **ejercida** por paso es
> $I(\text{acción};p_{t+1})=H(w)$ cuando los $V_i$ son distintos —canal determinista: la
> acción se recupera del resultado, y $H(w)$ es exactamente la información mutua
> ejercida—; si hay virtudes repetidas, $I(\text{acción};p_{t+1})<H(w)$ en general (la
> desigualdad de procesamiento de datos da $\le$, estricta salvo que la repetición no
> borre información); y el techo de un paso es
> $\max_{p(\text{acción})}I=\ln\#\{V_i\text{ distintos}\}\le\ln|\mathcal{A}|$ (capacidad de
> un canal determinista = log del tamaño de la imagen), lo que hace **exacta** la cota
> $\mathfrak{E}\le\ln|\mathcal{A}|$ del Apéndice D. Y
> $H(w)\to0$ (conducta enfocada, Apéndice C) y $\langle/s\rangle$ (estado absorbente) **no son
> la misma certeza** —en ambos $H(w)\to0$, pero en un estado absorbente nada de lo que se haga
> cambia el futuro, así que su opcionalidad es nula y en este canal de un paso eso pide un solo
> valor de virtud, $\#\{V_i\}=1$, mientras el techo de la conducta enfocada viva es
> $\ln\#\{V_i\}>0$—: $\mathfrak{E}$ distingue "certeza sin muerte" de
> $\langle/s\rangle$ donde $H(w)$ por sí solo no puede.
> *(Demostración: canal determinista $\text{acción}\to V_{\text{acción}}$ con $V_i$
> distintos ⇒ la acción se recupera exactamente del resultado ⇒ $I(\text{acción}; p_{t+1})=H(\text{acción})=H(w)$; en general $I\le H(w)$ por la desigualdad de
> procesamiento de datos. El techo de un canal determinista es el logaritmo del tamaño de
> su imagen, $\ln\#\{V_i\text{ distintos}\}$, alcanzado por la política uniforme sobre esas
> virtudes. Un estado absorbente tiene $\mathfrak{E}=0$ (en la lectura de §4.4: la órbita ya no
> depende de lo que se haga), y en un paso eso es techo nulo, $\#\{V_i\text{ distintos}\}=1$;
> la recíproca no vale —con una sola virtud $V\neq0$ la conducta es constante y el estado
> deriva, no se absorbe—.)*

*Lectura.* Bajo la política de muestreo, el techo $\ln\#\{V_i\text{ distintos}\}$ cuenta las
consecuencias distintas que un paso deja alcanzables. Es la forma exacta, a un paso, de seguir
jugando leído como mantener abiertas las conductas alcanzables (Apéndice D). Con
$\mathfrak{E}>0$ el jugador no está en un estado absorbente: sigue jugando, en el sentido de
§4.4. La recíproca no vale.

**El par $(H(w), d)$, con $d:=\#\{V_i\text{ distintos}\}$, separa cuatro casos.** $H(w)$
lee cuán repartida está la atención, $d$ cuántas consecuencias distintas puede tener. Por la
Definición 1 son independientes, porque los pesos dependen de las valencias y no de las
virtudes. Un estado absorbente pide $d=1$ (Observación 13), con $H(w)$ cualquiera: las dos filas con
$d=1$ son compatibles con $\langle/s\rangle$, y ninguna lo implica.

| $H(w)$ | $d$ | Lectura |
|---|---|---|
| $\to0$ | $=1$ | sin opcionalidad y sin exploración |
| $\to0$ | $>1$ | vivo-pero-enfocado ("certeza sin muerte") |
| $>0$ | $>1$ | exploratorio |
| $>0$ | $=1$ | atención repartida sin efecto: lo que se atiende no cambia lo que se hace |

**Qué queda abierto (L.1–L.3).** Lo anterior son isomorfismos y cancelaciones exactas, no una
arquitectura ni una dinámica: no se afirma que una "atención de Clifford" (Brehmer et al., 2023;
Ruhe et al., 2023) resuelva mejor la semántica $S/C$. Falta un flujo lento sobre el grado 2
mismo, o una valencia multivector que alimente la conducta $b$ y no sólo la decore.

<!-- id: d292d175-a6bb-4ecc-ab39-a7f30478fd47 -->
### L.4 Robustez incondicional para reglas afines

Sobre la familia de claves de cubo del Apéndice F.6, el kernel de la Proposición 16 tiene una
forma cerrada exacta, que explica por qué las 16 reglas afines del Apéndice F.4 —las 8 lineales, como
la 90 y la 150, y sus complementos— nunca fallan el redondeo, para ningún $T>0$.

<!-- id: 63d1f692-786f-4cd6-8873-cb2f79a4a405 -->
> **Proposición 21 (el kernel de la Proposición 16, sobre claves de cubo, es el operador
> de ruido de Boole; robustez incondicional para reglas afines).** En la construcción
> del Apéndice F.6 —vecindario de $n$ bits, claves $C_i$ los vértices normalizados
> de $\{-1,+1\}^n$, consulta $N=C_{i^\star}$—, sea $\varphi:\{0,1\}^n\to\{-1,+1\}$ la regla
> (Apéndice F.1), con expansión de Fourier-Walsh $\varphi=\sum_{U\subseteq[n]}\hat\varphi(U)\chi_U$,
> donde $\chi_U(x):=\prod_{l\in U}s_l(x)$, $s_l(x):=2x_l-1\in\{-1,+1\}$ el bit $l$-ésimo
> de $x$. **(i)** La conducta blanda en $i^\star$ es
> $$b(T) = \sum_{U\subseteq[n]} \hat\varphi(U)\,\rho^{|U|}\,\chi_U(i^\star), \qquad \rho:=\tanh\!\Big(\frac{1}{nT}\Big)\in(0,1)\text{ para todo }T>0,$$
> el operador de ruido $T_\rho$ estándar del análisis de funciones booleanas (O'Donnell,
> 2014) actuando diagonalmente sobre el espectro de $\varphi$. **(ii)** Si $\varphi$ es
> un **carácter con signo** ($\hat\varphi$ concentrado en un único $U_0$, $|\hat\varphi(U_0)|=1$; en salida $\pm1$
> son las 16 reglas afines del Apéndice F.4, que incluyen las 8 lineales y las 2 constantes),
> entonces $b(T)/\varphi(i^\star)=\rho^{|U_0|}>0$ **para todo $T>0$**: el redondeo recupera
> $F_{CA}$ en cada vecindario sin umbral de temperatura —estrictamente más fuerte que la
> Proposición 16(iii) para esta subclase, que sólo garantiza $T<T^\star$—. **(iii)** Si
> $\varphi$ no es balanceada ($\hat\varphi(\emptyset)\neq0$) ni constante, existe un
> vecindario **minoritario** $i^\star$ —de valor opuesto al signo de $\hat\varphi(\emptyset)$—
> donde el redondeo falla en cuanto
> $\rho\sum_{U}|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$ —umbral explícito, del que se
> sigue el enunciado existencial «para todo $T$ suficientemente grande»—.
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
> $\hat\varphi(\emptyset)$ siempre que $\hat\varphi(\emptyset)\neq0$ (una regla no constante
> con valores $\pm1$ toma los dos signos); por
> continuidad de $b(T)$ en $T$ y el límite no nulo, existe $T$ finito a partir del cual
> $\mathrm{sign}(b(T))=\mathrm{sign}(\hat\varphi(\emptyset))\neq\varphi(i^\star)$: el
> redondeo falla ahí. $\blacksquare$
>
> *(Verificación mecánica, con el alcance exacto de cada inciso: Apéndice O.)*

**Atribución.** La identidad de (i), $e^{\theta xy}/(2\cosh\theta)=(1+\tanh\theta\,xy)/2$, es la definición del par
$\rho$-correlacionado (O'Donnell, 2014, cap. 2). Lo de este trabajo es la lectura: el *softmax* sobre claves de cubo
es esa ley posterior, con $\rho=\tanh(1/(nT))$, y su mecanización. Bajo esa identificación «sobrevivir el redondeo
para todo $T>0$» es la *uniform self-prediction* de Weinberger y Shayevitz (2018/19,
arXiv:1801.04103). Una función es *self-predicting* en $\rho$ ($\rho$-SP) syss
$\mathrm{sgn}(T_\rho f)=f$, y *uniformly self-predicting* (USP) syss lo es para todo $\rho$. Como
(i) da $\rho=\tanh(1/(nT))\in(0,1)$ para todo $T>0$, sólo ese tramo entra por este puente: los
extremos y $\rho<0$ no. Por lo tanto **(ii)** es su Proposición 3.4 («All the characters are
USP») y **(iii)** su resultado sobre funciones balanceadas o constantes. Lo que sí se añade: la
forma mecanizada de (iii) es **cuantitativa** —el umbral explícito
$\rho\sum_U|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$, del que se sigue el enunciado
existencial—. Y (i), (ii) y (iii), en su forma cuantitativa y en la existencial, están
mecanizadas en **general $n$** (Apéndice O). La verificación numérica, a $n=3$ y a $n=9$ (el
vecindario de Moore del Juego de la Vida) e incluida la Regla 110, está en el Material
suplementario.

> **Nota (lectura de canal ruidoso).** $T_\rho$ es, por su propia definición de texto,
> $(T_\rho\varphi)(x):=\mathbb E_y[\varphi(y)]$ con $y$ una copia $\rho$-correlacionada de
> $x$ —cada coordenada conservada con probabilidad $(1+\rho)/2$, volteada con
> $(1-\rho)/2$—: la definición literal de un **canal binario simétrico** (Shannon, 1948)
> con probabilidad de cruce $p(T):=(1-\rho)/2$, $n$ usos independientes. Verificado:
> $b(T)$ es exactamente el valor esperado de $\varphi$ tras corromper $i^\star$ bit a bit
> por ese canal (Material suplementario). Capacidad $n(1-H_2(p(T)))\to n$ cuando
> $T\to0^+$ (canal perfecto, el límite duro de la Proposición 1) y $\to0$ cuando
> $T\to\infty$ (canal sin capacidad, el colapso de (iii)).

> **Nota (el peso propio, en forma cerrada, para las claves de cubo).** La misma
> factorización de la demostración de (i) da, para $U=\emptyset$ dividido entre sí
> mismo, el peso individual exacto en cualquier vecindario, en particular
> $w_{i^\star}(T)=e^{n\theta}/(2\cosh\theta)^n$ (verificado numéricamente). Esto hace
> **exacta**, no sólo acotada, la "masa fuera de blanco" $1-w_{i^\star}(T)$ que la
> Observación 12 y el sándwich de Kantorovich tras la Proposición 17 usan —para esta
> familia de claves en particular, no en general—.

**Qué (ii)/(iii) explican y qué no.** Balanceada-o-constante es **necesaria** —(iii),
demostrada— para no fallar nunca, pero no suficiente: entre las 70 reglas elementales
balanceadas de 8 bits y las 2 constantes, sólo 48 sobreviven para todo $T>0$. El «para todo $T$» es exacto: a $n=3$, $b(T)$ es un polinomio en $\rho=\tanh(1/(3T))\in(0,1)$, y una cuenta de Sturm
certifica su signo (Material suplementario).
Afín es **suficiente** para robustez incondicional en $T$ —(ii), demostrada— pero
cubre sólo 16 de esas 48 (Apéndice F.4). Las 32
sobrevivientes restantes son balanceadas y no afines. A $n=3$ son exactamente las no separables
(enumeración, abajo); en general, por qué sobreviven queda abierto. La otra
mitad, por qué fallan las 24 que fallan, está demostrada:

<!-- id: 681b8a02-2594-4f0e-8d5b-c8ba59ca020c -->
> **Corolario 6 (una regla separable por coordenada con el resto no balanceado ni constante falla el redondeo a temperatura alta; corolario de
> Weinberger y Shayevitz, 2018/19, Proposición 3.9).** Sea
> $\varphi(x_1,\dots,x_n)=s_i(x_i)\cdot g(x_{[n]\setminus i})$ para alguna coordenada
> $i\in[n]$ y alguna función $g$ de las otras $n-1$ —una **regla separable por
> coordenada**—. Si $g$ no es balanceada ni constante ($\hat g(\emptyset)\neq0$ y $g$ toma los
> dos valores —con $g$ constante, $\varphi=\pm s_i$ es un solo carácter y sobrevive a toda
> temperatura por la Proposición 21(ii)—; a $n=3$ esto es
> necesariamente cierto si $\varphi$ es balanceada y no un solo carácter, pero a
> $n\ge4$ ya no —p. ej. $s_1\cdot\mathrm{Maj}_3$ en $n=4$ es balanceada,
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
> correspondiente. Como $g$ no es balanceada ni constante, la Proposición 21(iii) —aplicada
> directamente a $g$, sin modificación— da la conclusión. $\blacksquare$
> *(Verificación mecánica: Apéndice O.)*

En la mecanización el corolario vale en general $n$ y para cualquier coordenada de separación
(Apéndice O); la instancia Regla 30, $T=2$, está completa aparte.

La dirección contraria —**irreducible por coordenada $\Rightarrow$ sobrevive**— está
**refutada**. Con ella cae la lectura candidata por influencia total, $I[f]=\sum_S|S|\,\hat f(S)^2$:
«sobrevive syss $I[f]<2$». Falla en las dos direcciones. Que el nivel de Fourier promedio sea $I[f]$ es Parseval (O'Donnell, 2014): el
espectro de una función a valores $\pm1$ es una distribución de probabilidad. En $n=3$ ese
umbral separa bien, verificado exhaustivamente sobre las $56$ balanceadas no afines y para todo
$T>0$, y coincide con la separabilidad. Las 24 reglas de nivel-promedio $2.0$ son separables
por coordenada, sin excepción; de las 32 de nivel-promedio $1.5$ ninguna lo es, para ninguna de
las 3 coordenadas (enumeración). La media **no** ponderada sobre el soporte del espectro da el
mismo censo, así que los conteos no arbitran entre las dos lecturas: arbitra Parseval.

**No es suficiente**, ya en $n=5$. La función umbral lineal (LTF, *linear threshold function*:
el signo de una suma pesada de los bits) balanceada de pesos $(8,27,58,8,23)$ no sobrevive. Su
expansión de Fourier tiene grado $5$, es irreducible por coordenada —no es separable en ninguna de las cinco— y
de $I[f]=11/8=1{,}375<2$. Su espectro de grado uno es $(1,1,7,1,1)/8$: al enfriar,
el operador de ruido la lee como un dictador sobre $x_3$. En $x=(1,1,-1,1,1)$ y $\rho=1/100$
vale $f(x)=+1$ mientras $(T_\rho f)(x)<0$, con certificado exacto, sin punto flotante (Material
suplementario).

El contraejemplo publicado es mayor: el Ejemplo 3.3 de Weinberger y Shayevitz, una LTF
balanceada en $n=11$ de pesos $(13,43,67,67,67,117,153,165,165,179,179)$, $\rho$-SP salvo en
un intervalo de extremos $0{,}31292\ldots$ y $0{,}54274\ldots$ (cálculo sobre sus $2048$ puntos). Con todos los pesos positivos es monótona, luego no es separable
por coordenada: una $f=x_i\cdot g$ monótona en $x_i$ obliga $g\equiv1$, un dictador. La LTF de
$n=5$ refuta la recíproca del Corolario 6 con menos de la mitad de ese vecindario.

**Tampoco es necesaria:** *Majority* es USP para todo $n$ impar (su Teorema 3.5), con
$I[\mathrm{Maj}_7]=2{,}1875$ e $I[\mathrm{Maj}_9]=2{,}4609$, ambos $>2$. Como
$I[\mathrm{Maj}_5]=1{,}875<2$, esa familia no delata el primer contraejemplo, que aparece ya en
$n=5$. Lo refutado es el umbral, no el observable. Lo mecanizado en general $n$ es el camino de
la atención a esos coeficientes (Observación 16). Son la covarianza de dos caracteres bajo la
medida de atención y la derivada discreta $D_l$, que no se postula: queda de una cancelación
exacta. La identidad de Parseval misma no tiene archivo Coq.

<!-- id: 3308e096-9f86-4ca7-9863-5af13b59ed93 -->
## Apéndice M. El acoplamiento de Clifford entre $b^P$ y $b^E$ (propuesta)

Un vocabulario para leer la interacción de las dos conductas del juego de §2.2: su producto de
Clifford. Ningún resultado de §2–§5 ni de otro apéndice lo usa como hipótesis, y no identifica
nada: la Observación 15 (M.3) refuta, con un contraejemplo lineal-cuadrático, las dos
identificaciones canónicas con el bivector del juego.

<!-- id: 5dd91e70-7b81-4211-a495-d982bd70a964 -->
### M.1 El acoplamiento

<!-- id: 2b226741-5ce0-4cd1-a70a-e5dfb0b4e11b -->
> **Definición 11 (acoplamiento de Clifford).** Sean $b^P, b^E \in \mathbb{R}^{d_v}$ las
> conductas de los dos jugadores (Definición 1, §2.2; cada una $=S_X/C_X$ por la
> Definición 2 y la Observación 1), vistas como vectores (grado 1) de un mismo
> $\mathrm{Cl}(d_v,0)$ —se asume que ambos jugadores comparten el espacio de salida
> $\mathbb{R}^{d_v}$; si no lo comparten, $\kappa$ exige primero una identificación lineal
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
> independientes).** Para todo par de conductas $b^P,b^E\in\mathbb{R}^{d_v}$,
> $$\langle\kappa(P,E)\rangle_0^{\,2} \;+\; \big\|\langle\kappa(P,E)\rangle_2\big\|^2
> \;=\; \|b^P\|^2\,\|b^E\|^2,$$
> es decir $\langle b^P,b^E\rangle^2 + \|b^P\wedge b^E\|^2 = \|b^P\|^2\|b^E\|^2$ (la
> identidad de Lagrange en $\mathbb{R}^{d_v}$). Escribiendo $\langle b^P,b^E\rangle = \|b^P\|\,\|b^E\|\cos\vartheta$ para el ángulo $\vartheta\in[0,\pi]$ entre las dos conductas
> (cuando ambas son no nulas), $\|b^P\wedge b^E\| = \|b^P\|\,\|b^E\|\sin\vartheta$: grado 0 y
> grado 2 de $\kappa$ no son dos observables sueltos, sino las dos coordenadas —coseno y
> seno, a escala $\|b^P\|\|b^E\|$— de un mismo ángulo. La Proposición 19(iii) es
> exactamente el caso límite $\vartheta\in\{0,\pi\}$ (norma del bivector nula) de esta
> identidad; aquí se ve que fuera de ese límite alineamiento y desacuerdo **se reparten a
> costa el uno del otro** —lo que gana el coseno lo pierde el seno, a escala fija
> $\|b^P\|\|b^E\|$ (para $b^P,b^E$ dados)—, nunca de forma independiente.
>
> *Demostración.* En una base ortonormal de $\mathbb{R}^{d_v}$,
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
conducta. Comparten sólo la intuición cooperación/oposición, y la Observación 14 muestra que el
marco no las liga.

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
> $u(\cdot)$ y $W_v$ conjuntamente, no se sigue de ninguna definición del marco.

Grado 2, $b^P\wedge b^E \in \Lambda^2(\mathbb{R}^{d_v})$: el plano orientado de desacuerdo entre
las dos conductas, **en el espacio de estados**. Una relación entre ese desacuerdo (rápido, por
paso) y la rotación $B_A$ del juego de reglas (lento, asintótico) no se afirma aquí.

<!-- id: ec1be526-74d1-4ff9-80b1-dc6455bedf4d -->
> **Observación 15 (las dos lecturas canónicas fallan en el caso lineal-cuadrático; contraejemplo explícito).** En
> el caso lineal-cuadrático (Proposición 9) ninguna identificación canónica entre
> $b^P\wedge b^E$ y $B_A$ sobrevive. **(a)** Con las conductas propias del §2
> ($b^P,b^E\in\mathbb{R}$, escalares en este ejemplo), $\Lambda^2(\mathbb{R}^1)=0$
> idénticamente: $b^P\wedge b^E=0$ para toda regla, mientras $B_A\neq0$ salvo en
> $\beta_{\text{fast}}-\alpha_{\text{fast}}=-2$ (Corolario 3) — sin relación posible por dimensión. **(b)** Leyendo
> $b^X:=-\nabla_x\mathcal{F}_X$ en el espacio de estados conjunto $\mathbb{R}^2$ —la
> lectura que sí da $d_v=m=2$—, un cálculo directo desde las energías libres de la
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
> $B_A=-\tfrac{1+\beta_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2\neq0$. Ninguna de las dos lecturas da una identidad
> entre $b^P\wedge b^E$ y $B_A$; si existe una relación genuina, no es entre los bivectores
> instantáneos sino entre $B_A$ y la *sensibilidad* del equilibrio rápido —$B_A$ es, por la
> Proposición 11, la parte antisimétrica de $\Sigma=G\,\partial_\theta x^*$, no de ninguna
> conducta congelada—. En el caso lineal-cuadrático, por lo tanto, el desacuerdo de las
> conductas y la rotación de las reglas no son el mismo bivector.

**Por qué no hay identificación canónica.** $B_A$ vive en $\Lambda^2(\Theta)$, el espacio de
reglas, y $b^P\wedge b^E$ en $\Lambda^2(\mathbb{R}^{d_v})$, el de estados: **álgebras de Clifford
distintas** (Apéndice A), sin mapa canónico entre ellas. Con $d_v=m=2$, como en el caso
lineal-cuadrático de la Proposición 9, los dos tienen dimensión $\binom{2}{2}=1$: un conteo, no
una identificación. Que **ninguna** relación sobreviva está probado sólo en el caso
lineal-cuadrático (Observación 15). La parte antisimétrica de $\Sigma=G\,\partial_\theta x^*$
(Proposición 11) sí vive en el mismo $\Lambda^2(\Theta)$ que $B_A$.

<!-- id: 9c73d081-b0a0-454b-9b1b-6ab606507d86 -->
### M.4 Instancia en autómatas celulares: regla compartida vs. reglas distintas

En el ejemplo del Apéndice F, $b^P$ y $b^E$ son las conductas de cada jugador sobre su
vecindario acertado —$S=$ regla, $C=$ forma, en el diccionario ya fijado en el Apéndice F—.

<!-- id: 66866ab6-ceb8-45eb-bd57-c08915e858ba -->
> **Corolario 5 (el bivector se anula bajo regla y lectura compartidas).** Si ambos
> jugadores comparten regla y leen el mismo vecindario, de modo que $b^P=b^E$ —el caso
> Conway estándar de una única regla, fila F1 de Apéndice E.3—, entonces $b^P\wedge b^E=0$ por la
> Proposición 19(iii): el acoplamiento de Clifford es puramente de grado 0, sin componente
> de desacuerdo ($\vartheta=0$ en la Proposición 20: todo $\|b^P\|\|b^E\|$ va al coseno,
> nada al seno). El grado 2 sólo puede activarse cuando las conductas dejan de ser
> proporcionales: **reglas distintas** —las filas heterogéneas F2/F4 y F6/F8 de
> Apéndice E.3, el juego de dos jugadores con reglas propias de §2.2—, o la misma regla leyendo
> vecindarios distintos. Entonces la Proposición 20 dice
> exactamente cuánto: $\|b^P\wedge b^E\|=\|b^P\|\|b^E\|\sin\vartheta$, creciendo a costa del
> grado 0 según se abre el ángulo entre las dos conductas.
>
> *Demostración.* Caso particular de la Proposición 19(iii) con $b^E=b^P$ (equivalente a
> $a\wedge a=0$, ya usado en la Proposición 15); también el caso $\vartheta=0$ de la
> Proposición 20. $\blacksquare$

**Aviso de vacuidad, y cómo evitarla.** En la codificación literal del Apéndice F ($V_i=\varphi(i) \in \mathsf A\subset\mathbb{R}$, escalar), $b^P,b^E\in\mathbb{R}$ y $\Lambda^2(\mathbb{R})=0$
idénticamente. El Corolario 5 es cierto pero **no activable** en esa instancia: el grado 2
es cero también en las filas heterogéneas F2/F4, no sólo en F1. Es el mismo
colapso dimensional de la Observación 15(a). La salida natural es la de las claves de las
Proposiciones 1 y 15, aplicada a las virtudes: re-codificar cada virtud
one-hot, $\tilde V_i:=e_{\varphi(i)}\in\mathbb{R}^{|\mathsf A|}$ (la lectura estándar de
"salida como distribución" de un modelo de lenguaje). A $T\to0$, con ambos jugadores
leyendo el mismo vecindario $i$, $b^X\to e_{\varphi_X(i)}$. Entonces la Proposición 19(iii) más la
Proposición 15(i)–(ii) dan la dicotomía booleana exacta
$\langle\kappa\rangle_0=\mathbb{1}\{\varphi_P(i)=\varphi_E(i)\}$,
$\|\langle\kappa\rangle_2\|=\mathbb{1}\{\varphi_P(i)\neq\varphi_E(i)\}$. Promediando sobre
celdas, la norma media de grado 2 es exactamente el desacuerdo empírico (tipo Hamming) de
las dos reglas a lo largo de la distribución de vecindarios realizada. Es el observable que le
faltaba a la fila F2/F4 del Apéndice E.3 («interfaz espacial de dos reglas»), y la instancia
mínima que hace el Corolario 5 no vacío.

Que el acoplamiento $\kappa$ gobierne alguna dinámica —un flujo que lo use para actualizar $p$ o $E$— queda por
hacer.

<!-- id: c8ccb8bd-bf4e-441d-8e03-260b16e452a7 -->
## Apéndice N. Problemas abiertos, con su prescripción

Ningún resultado del cuerpo depende de este apéndice. El primer problema es el de §5.1.

1. <!-- id: 07d376e4-8cd7-4f27-9100-d4c7a4a0be4f -->**Lo que falta del juego lento de reglas.** El teorema local está en el Apéndice K.
   Quedan tres frentes: el primero, cerrado condicionalmente; los otros dos, abiertos.

   **(a) Pasos constantes — cerrado condicional en horizonte finito (⊢ con cualquier arranque rápido, también en la rama del ciclo de la Proposición 9, con una norma adaptada explícita; ver Apéndice O).** El Hecho 5
   exige pasos decrecientes; el *tracking* con error $C(t_f)(\eta_s/\eta+\eta_s)$ para $(\eta,\eta_s)$
   constantes es un teorema condicional a la estabilidad rápida local y uniforme, sobre un horizonte
   $[0,t_f]$ fijo, con $C(t_f)$ exponencial en $t_f$ (Apéndice K.14).
   *Prescripción:* quedan abiertos la uniformidad en $t_f$, sin la cual no hay pseudo-trayectoria
   asintótica (Benaïm, 1999, Thm. 5.7), y diseñar un *schedule*
   $(\eta_k,\eta_{s,k})$ con convergencia casi segura **sin ralentizar el aprendizaje**. La
   vía de pasos decrecientes tiene, para la capa rápida sola, literatura de aproximación
   estocástica a dos escalas con hipótesis locales en vez de globales (Borkar, 2002,
   *lock-in probability*; Sarkar y Aggarwal, 2026, arXiv:2606.14488, transferencia local a
   aproximación estocástica no lineal a dos escalas). Pero **relocaliza** el problema —a la
   permanencia en la cuenca— en vez de cerrarlo, y sigue vacía exactamente donde la estabilidad rápida ya lo
   era (Observación 7). Un barrido numérico de la capa rápida —la recursión de la
   Definición 1, 720 combinaciones de parámetros, seis arranques cada una— es consistente con ese
   diagnóstico. Re-corridos con $\eta_t=\eta_0/(1+t)$ el mismo campo y los mismos arranques, los
   casos que con paso constante no se asentaban y los que divergían desde todo arranque **no se
   asientan**. El paso se apaga con la trayectoria lejos de todo punto fijo
   ($\Vert b\Vert\ge10^{-2}$ al final) en 270 de 294 y 3410 de 3726 arranques. **Ningún** caso
   llega a un punto fijo único. Lo que el paso decreciente compra en un presupuesto finito es
   quietud, no asentamiento: con $\sum_t\eta_t=\infty$ una trayectoria que escapa a velocidad
   constante sigue escapando, sólo que logarítmicamente. Y el umbral $T$ del
   cableado amortiguado (Apéndice K.3) no muestra una transición análoga en la recursión
   sin amortiguar.

   **(b) La estabilidad rápida global para la instancia *softmax* libre — falsa en instancias concretas y
   decidida con canal lineal; la local, teorema.** Las otras dos hipótesis del Hecho 5 tienen su mitad
   lenta refutada: la acotación sin *weight decay*, la Lipschitz global con o sin él (tabla de hipótesis
   del Apéndice K.13). La tabla del Apéndice K.4
   resume el estado por régimen. Para **un**
   jugador saciado la estabilidad rápida está resuelta vía operadores monótonos
   (Observación 11, Apéndice K.13). Para **dos** jugadores saciados la versión global es falsa
   —multiestabilidad en un abierto de parámetros, pares espejo forzados por encima de $T_c$—
   y la local es teorema en la cuenca del equilibrio calculado (K.4, cuarto aviso). Del lado
   expansivo del lazo es **falsa en un entorno abierto** de virtudes centradas (Observación 8,
   Apéndice K.13). Con canal de valor lineal, la Proposición 24 la decide para un jugador: el lazo
   disipativo basta y, salvo borde, hace falta. Para el par con encuentro recíproco, copias congeladas y
   los dos lazos disipativos, la Proposición 25 da que toda órbita va al conjunto de equilibrios, sin
   unicidad; no da recíproca. Quedan el campo libre **no lineal**, el acoplamiento no recíproco y las
   copias lentas vivas sobre el par. $J$ ya está calculado en estacionarios del juego de atención:
   certificado por intervalos con reglas $\overline W$ y medido en los factorizados (Apéndice K.6). Falta
   mecanizarlo sobre $F$ (Apéndice O, fila de la Definición 7). *Prescripción:* la teoría de
   operadores monótonos y métricas de Wasserstein ya cubre la rama saciada, un entorno abierto
   monótono-no-gradiente de esa rama (Observación 19, Apéndice K.13) y, con canal lineal, todo el
   cono disipativo (Proposición 24). Falta llevarla a canales no lineales lejos de ese entorno.

   **La cláusula de *existencia*.** El criterio de casco convexo, en sus dos direcciones, y el
   reparto de las tres cláusulas —la atadura compra la convergencia, no los equilibrios— están en
   el Apéndice K.13. Lo abierto es la existencia **conjunta** sobre el mapa acoplado fuera del
   acoplamiento recíproco de la Proposición 25: no tiene enunciado general.

   **(c) La dinámica lenta global — abierto.** A $m=2$ está cerrado sólo para la ecuación lenta:
   Poincaré–Bendixson excluye su caos acotado (Proposición 13, Apéndice L; ◐, mecanizada en el caso
   lineal). El iterado de paso $\eta_s$, que es el juego de la Definición 7, es un mapa del plano y
   puede ser caótico: a $m=2$ sigue abierto. Queda el
   coeficiente de Hopf exacto en el cruce $\mathrm{Re}\,\lambda=0$, que no tiene instancia: sobre
   $F$, $W_v$ inyectiva congela el juego, y relativo a la hoja el espectro medido es real. Lo que
   hay es un **nodo-silla** del juego lento (Apéndice K.1).
   A $m\ge3$ sigue abierto también para la ecuación lenta, y ahí el caos de aprendizaje (Sato y
   Crutchfield, 2003) vuelve a ser un candidato genuino. *Prescripción:* hallar una instancia con
   cruce $\min\Re\lambda=0$ fuera de la Proposición 9, donde $l_1\equiv0$. Ahí, calcular el
   signo del coeficiente cúbico (variedad central más coeficiente de Lyapunov, Kuznetsov, 2004, §3.4, con la convención de
   signo del Apéndice K.1). Su mitad **espectral** sí está mecanizada: en el cruce el par es conjugado puro, sin
   autovalor real, con $\kappa_0=0$ y ningún paso contractivo (Apéndice O). Después, construir, o excluir, un caos acotado concreto a $m=3$ (replicadores
   acoplados, Sato y Crutchfield, 2003, como modelo base).

   **Por qué nada de esto se traslada a las reglas discretas.** El gradiente existe sólo en
   el régimen blando (regla continua). No hay gradiente para la convergencia determinista
   de *este* Teorema sobre las 256 reglas discretas — ahí la co-adaptación existe por vía
   evolutiva (F4, Apéndice E.3). La estabilidad de una regla individual **fija** (no su
   co-adaptación) sí tiene ruta discreta nativa, *damage spreading*, pero es una
   pregunta distinta de la que este ítem deja abierta. Para la co-adaptación misma, el gap
   espectral de una cadena de Markov de mutación-selección sobre pares de reglas es
   numéricamente calculable incluso a esta escala (256 reglas por jugador, verificado).
   Pero no da una cota general rigurosa del tipo del Teorema 1: es un candidato que existe,
   sin cerrar, no un sustituto.

2. <!-- id: 025e8ede-ffbf-46a8-94e4-2caea776f004 -->**La métrica de bisimulación a $T>0$** para el puente de la Proposición 1. El kernel de
   un paso y su extensión a trayectorias en tablero acotado están resueltos (Proposiciones 17 y
   18, Apéndice L.3). Lo están bajo la **lectura de política de muestreo** de la Observación 13,
   no bajo el campo medio determinista de la Definición 1. En el campo medio determinista, con una codificación
   continua con radio común, la distancia de trayectorias en cualquier tablero la acota el Apéndice G.11 a toda $T$ chica. Abiertos: el tablero **no**
   acotado ($N=\infty$) bajo la lectura de muestreo y la equivalencia formal con el operador de punto
   fijo de Ferns, Panangaden y Precup (2004).
3. <!-- id: 22299883-454d-45f5-b0eb-815abffef84c -->**Alcanzabilidad.** ¿Cuándo la dinámica lleva la forma $C$ a una forma-meta como
   atractor y la retiene? *Lectura:* es el patrón que sigue siendo él mismo **con** margen; el
   *glider* sigue siendo él mismo sin margen (§2.3). La interpolación (Apéndice F.4) sólo da
   ajuste sobre la muestra.
   *Prescripción:* definir la meta como atractor fijo en el espacio de formas $C$ y
   probar o negar que desde $C_0$ exista una trayectoria que converja a $C_\text{meta}$ y
   permanezca en su cuenca.
4. <!-- id: 746395db-fcbd-45ce-a6ca-2cf8ef1af921 -->**Aperiodicidad de la regla 30** (abierto en la literatura: Wolfram, 2002) y, en
   general, el estatus de las celdas ∅ del Apéndice E.
5. <!-- id: 05b592dc-d595-44ce-ade7-fe5b75e0dcb3 -->**El marco como sistema formal.** El peldaño Turing-completo de la escalera de memoria
   sugiere que preguntas sobre el largo plazo del propio marco pueden ser indecidibles
   dentro de él (Gödel, 1931).
6. <!-- id: 82abc094-2a63-44d9-9563-5d376bc943b2 -->**Disonancia entre reglas** (no desarrollado). Formalizar "disonancia de reglas" vía
   la psicoacústica de Plomp y Levelt (1965) y Sethares (2005) exigiría una instancia lineal-cuadrática con
   $m_P,m_E\ge2$ (dos pares conjugados distintos); la Proposición 9, siendo
   $2\times2$, no puede darla. Tampoco el caso $m_P=m_E=2$ con capa rápida en $\mathbb R^4$ y
   $\mathcal F_X$ cuadrática en una sola combinación lineal de las reglas: con $S_J\equiv0$, el bloque
   cruzado $A_{PE}$ tiene rango a lo sumo uno, y no hay dos frecuencias. Queda abierta la vía
   no cuadrática o de mayor dimensión.
7. <!-- id: bfb70924-4d5c-41db-81ad-c1757f846070 -->**Dependencia de caminos en la frontera crítica.** $\gamma=1$, $|\lambda|=1$ y
   $\Lambda=0$ leen la misma frontera a tres escalas, con el mismo signo —en el caso bilateral
   ($a=1$), rama $\gamma\ge0$, con $\Lambda$ restringido al régimen hiperbólico (Apéndice B; Observación 22, §4.4)—.
   $\kappa_0=0$ la entrega a nivel de reglas sólo en el límite de paso $\eta_s\to0^+$ (a paso
   finito $\kappa_0>0$ es necesario, no suficiente). Esa cuarta lectura queda **no** probada,
   porque un límite no es una equivalencia. Queda abierto si de qué lado cae una trayectoria puede
   depender del **orden** en que se acumulan los pasos —no sólo de su suma—. Así ocurre en la
   percolación explosiva (Achlioptas, D'Souza y Spencer, 2009), donde la regla de adición decide
   si la transición es continua o abrupta. Es, por ahora, una analogía sin desarrollar.
8. <!-- id: 0bad4188-12cb-48f2-8aa6-846b9d48d965 -->**Observabilidad de $p$, $E$, $S$, $C$ en un modelo real** (no desarrollado). Todo el
   marco asume que la persona, el entorno, la valencia $\alpha$, la regla $S$ y las
   condiciones $C$ son objetos legibles; en un modelo real, leerlos exige interpretabilidad
   mecanicista, no evaluada aquí contra este marco. El candidato más cercano es el **lente
   de Jacobiano** (*J-lens*, "espacio-J") de Gurnee et al. (2026), que localiza el patrón
   de activación que un modelo usa para razonar en silencio. Su "espacio-J" es de
   activaciones; el $J=S_J+A$ del Apéndice K.8 es de reglas. Otros candidatos con método propio, tampoco
   evaluados aquí: los diccionarios dispersos de rasgos monosemánticos (Bricken et al.,
   2023), el marco matemático de circuitos de atención (Elhage et al., 2021), y el
   trazado causal de asociaciones factuales (Meng, Bau, Andonian y Belinkov, 2022).
   *Prescripción:* comparar el Jacobiano de activaciones (J-lens) con el $J=S_J+A$ del
   juego de reglas y ver qué subespacios coinciden.
9. <!-- id: 8a933009-9663-43c2-9321-88cb6b746ac3 -->**La Reina Roja rotacional ya tiene maquinaria externa, no explotada:** el
    estabilizador SGA de Balduzzi et al. (2018) y la dinámica adaptativa (Apéndices H.1–H.2).
10. <!-- id: 6b9fb453-3eba-4c65-b6a2-01f4ed0d9f0e -->**La región factible de $(1-\gamma, |\lambda|)$: resuelta en el caso bilateral,
    abierta en general.** En el caso bilateral ($a=1$, Corolario 1), sobre la rama $\gamma\in[0,1)$ la relación
    $|\lambda|=\sqrt{1-L}$ es **estrictamente cóncava** en $L:=1-\gamma$ (Apéndice
    G.8). A medida que crece la libertad-de-meta, el multiplicador se aleja del filo cada
    vez más rápido, no linealmente. Con términos independientes eso es más margen de
    continuación; sin ellos, disolverse antes (Corolario 1, §4.2). Fuera de ese caso —dentro de él, $|\lambda|=1\Leftrightarrow|\gamma|=1$, es decir $\gamma=1$ en la rama $\gamma\ge0$
    (§4.4)—, las dos libertades son ejes independientes **en el marco** —la
    Proposición 4 no contiene la brecha $s$ como coordenada de su Jacobiano—. Es
    independencia por no especificación, y no impide que una **instancia** las ate. Y hay
    **dos** instancias que las atan, por mecanismos sin relación entre sí. **Definición
    (ligadura)**: un parámetro compartido que ata los dos ejes, con su dominio declarado:

| Instancia | Parámetro compartido | Forma | Dominio |
|---|---|---|---|
| juego saciado | paso $\eta$ | $\gamma_{\max}(1-c)\le\eta$ para la contracción de un paso $c$; $\gamma_{\max}(1-\vert\lambda\vert)\le\eta$ para la tasa asintótica si la rotación anula un modo lento (linealizado: $1/\sqrt{1+r_G^2}\le\gamma_{\max}m_G\le1$) | 24 instancias del juego saciado |
| instrumento J | esfuerzo $v$ | $\gamma(v)R_0(v)^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ (igualdad) | $R_0(v)>1$; por debajo la ley **falla** (la cultura colapsa, la pendiente es $0$) |

La primera las ata
    a través del **paso**. En el juego saciado la susceptibilidad $\gamma_{\max}$ del equilibrio
    conjunto a un empujón constante satura; la respuesta del entorno sola, la pendiente de §3.2, no.
    El margen de continuación queda acotado por el paso cuando la rotación no toca el modo lento
    (Observación 25, §4.4). En las 24 instancias la rotación es chica
    ($r_G<0{,}1$) y $\gamma_{\max}m_G$ queda entre $0{,}9996$ y $1$. La segunda las ata a través del
    **esfuerzo compartido**, en el instrumento del Apéndice J (Observación 24, §4.6), y dice lo
    mismo que el caso bilateral: **más libertad-de-meta va con más margen de continuación**. Sigue
    abierta la región factible **general**, que una instancia no determina, y con ella si existe
    un óptimo conjunto, que aún no tiene enunciado preciso.
11. <!-- id: 33c2c64c-d8cf-4259-85da-aeeeed73315a -->**Qué reglas de autómata celular sobreviven el redondeo, en general.** El caso
   **general $n$** de la Proposición 21 y del Corolario 6 está cerrado. La pieza que lo decide es
   que la suma sobre el hipercubo de un producto por coordenada factoriza (Apéndice O). La
   recíproca del Corolario 6 y la lectura por influencia total están refutadas (Apéndice L.4).
   Abierto en la literatura queda el problema del que esto es un caso, el **Problema 8.1** de
   Weinberger y Shayevitz (2018/19): caracterizar la familia USP. *Prescripción:* usar el puente
   de la Proposición 21(i) en la dirección **contraria**, que es lo que ellos no tienen. Con
   él, importar el instrumental de funciones booleanas (hipercontractividad, el teorema de
   Kahn–Kalai–Linial, Friedgut) a la pregunta de qué puede implementar una cabeza de atención.
12. <!-- id: f2f59b6a-a71f-4a06-be94-11d34c7d32d3 -->**Dos constantes abiertas en su apéndice.** De dónde sale la constante $2\times10^{-4}$ del
    presupuesto del cruce (Apéndice J), y si el margen de retardo $r_S+r_A<1$ es también necesario
    (Apéndice K.13). *Prescripción:* explicar la primera desde la cultura adoptada en el cruce, que no
    se anula; buscar para el segundo una instancia con $r_S+r_A>1$ estable con todo retardo, que lo
    medido sugiere.
13. <!-- id: e9d916e4-dbbc-4f00-9cdf-b7bab1052672 -->**Recongelar.** El instrumento del Apéndice J no representa el tercer paso del ciclo de Lewin:
    su norma sólo disuelve y no tiene contenido (§4.6). En el juego de reglas la norma es la regla del
    entorno, y la Observación 26 acota cuánto se mueve. *Prescripción:* un instrumento donde lo
    adoptado pase a ser la norma, y medir ahí si subir la norma de nuevo fija la cultura en vez de
    disolverla.

<!-- id: e6c74be4-df72-4f92-848f-f2a48ded379f -->
## Apéndice O. Verificación mecánica, resultado por resultado

<!-- id: b6bb104b-d67c-4610-8e8c-160c254100ff -->
### O.1 Cobertura de verificación mecánica (Coq)

Las marcas de O.2 miden la mecanización en Coq, no la prueba en prosa, que es el eje E del
Apéndice E.3: **⊢** mecanizado completo · **◐** mecanizado en parte, con el eslabón sin cerrar
nombrado en su fila · **∅** no mecanizado. La marca es la del enunciado numerado: un ∅ o un «medido»
dentro de una fila ⊢ nombra algo que el enunciado no afirma.

Verificación formal en Coq (WASM): <!--#wasm_theories-->259<!--/#--> teorías, <!--#wasm_lines-->66936<!--/#--> líneas, 0
`Admitted`. Aparte, un segundo bloque en mathcomp nativo (<!--#native_theories-->48<!--/#--> teorías, <!--#native_lines-->11887<!--/#--> líneas, que
necesitan Coq instalado y no corren en el navegador) cubre resultados que necesitan álgebra lineal que
este proyecto no carga en WASM, el Coq compilado a WebAssembly que corre en el navegador.

«Cero `Admitted`» no cuenta lo que queda fuera. El bundle contiene **un**
`Axiom` con contenido, declarado: `non_identifiability`, que asume la
no-identificabilidad de un circuito de prueba de conocimiento cero y del que su teorema
adjunto es corolario inmediato —no sostiene ningún resultado numerado de este paper—. Más **<!--#hypothesis_files-->130<!--/#--> archivos** que declaran premisas como `Hypothesis` explícita. Casi siempre son las hipótesis del propio enunciado, escritas como premisas de sección ($T>0$, $\eta>0$, una cota). En unos pocos son un hecho externo importado, declarado en su fila cuando el resultado
depende de él (Brouwer y Opial en el régimen no estricto del Apéndice K.3, la definitud del certificado de retardo para $k$ general en el Apéndice K.13, $P\succ0$ del Teorema 1).

Además de los axiomas que ya trae `Coq.Reals`, el bloque WASM usa dos de la biblioteca estándar. La lógica clásica (`Classical_Prop.classic`) sostiene, según `Print Assumptions`, el Lema 1, la Proposición 2 con ruido, la Proposición 24(i)–(ii), la Proposición 23(vi), la Observación 11(a) y la Observación 19(ii) (las dos del Apéndice K.13), entre otros. También el teorema de *tracking* del Apéndice K.14, por el teorema del valor medio de la biblioteca. El axioma de elección (`ClassicalChoice`) da la existencia del mínimo de la Proposición 23(vi) y la selección de su atención de equilibrio, una para cada *prior*. En el bloque nativo, los archivos de la Proposición 4 y de la Definición 9 usan, además de los de `Coq.Reals`, extensionalidad funcional y `epsilon_statement`. Los del Lema 2, la contracción de la Observación 6, el segundo orden de la Proposición 6 (Apéndice K.6) y la partición de la Definición 6 (Apéndice E.1) usan extensionalidad funcional y proposicional y descripción indefinida, de mathcomp-analysis.

**En resumen**: de las <!--#ledger_rows-->75<!--/#--> filas, <!--#ledger_full-->66<!--/#--> están mecanizadas por completo (⊢), <!--#ledger_partial-->9<!--/#--> en parte (◐) y <!--#ledger_none-->0<!--/#--> no (∅). La tabla es O.2: una fila por resultado numerado —algunas agrupan varios— más una por
cada afirmación del cuerpo que no lleva número, con el archivo que la prueba cuando lo hay y, donde
falta algo, el eslabón concreto. Los conteos son de filas, no de resultados.

<!-- id: 7e88810c-9973-44ca-b707-06e06c7e19f4 -->
### O.2 Resultado por resultado

En una definición la marca dice si está codificada en Coq, y los resultados mecanizados la toman
de ese código (⊢), si lo está en parte o en una instancia nombrada (◐), o si no lo está (∅).

La tabla es una partición sobre los resultados numerados. Cada uno está en exactamente una fila, o
en una por parte si se verifica por partes, como la Proposición 3 —(i, iii–iv) y (ii)—. Lo que queda fuera del alcance de `Coq.Reals` por
diseño se declara en su fila.

| Resultado | Estado | Detalle |
|---|---|---|
| Definiciones 1–4 | ⊢ | — Archivos: `BaillonHaddadSatiatedConvergence.v`, `BothFreedomsAreGaugeInvariant.v`, `CubePushResponse.v`, `FieldTheory.v`, `PriceAttention.v`, `Pursuit.v`, `SatiatedConvexity.v`. |
| Definición 10 (valencia multivector) | ⊢ | — Archivos: `BivectorLagrange.v`, `CliffordActionGeneralM.v`, `CliffordModelGeneralM.v`. |
| Definición 11 (acoplamiento de Clifford) | ⊢ | la base de Corolario 3 y Proposiciones 14–15 es la Definición 10, no ésta. `CliffordModelGeneralM.v` construye $\mathrm{Cl}(d,0)$ para todo $d$ (matrices $2\times2$ anidadas, sin álgebra postulada) y prueba $b^Pb^E=\langle b^P,b^E\rangle+b^P\wedge b^E$, con la parte de bivector leída de vuelta como la cuña, de modo que la descomposición es única (`definicion11_geometric_product`, `definicion11_wedge_coef`). |
| Observaciones 1, 2, 3, 4, 5, 7, 9, 14, 17, 18 | ⊢ | Archivos: 1, `FieldTheory.v`; 2, `Pursuit.v` (`non_identifiability`); 3 y 4, `PriceAttention.v`; 5, `Observacion5GradWvZero.v`; 7, `AttentionStabilityExactCriterionN2.v`, `HopfieldResidualInstability.v`, `Observacion7GlobalStability.v`, `TanhResidualMapConvergence.v`; 9, `FluctuationDissipation.v` (`local_stability_from_negative_covariance`, $R$ general, $d=1$); 14, `Observacion14GenericIndependence.v`; 17, `PlayerAgencyTwoChannels.v`; 18, `SelfDistillationSpectrum.v`. (9: también la existencia en el origen, que es punto fijo del mapa real **syss** $\sum_iV_i=0$, `origin_is_equilibrium_iff_values_centered` de `ExplicitRepellerRadius.v`. 18: la diagonalización exacta del bloque de auto-destilación —diferencia geométrica, invariante conservado, espectro $\{1,1-(\lambda'+\beta)\}$— con la tricotomía del eje) |
| Observaciones 11, 19 | ⊢ | **sin hechos importados.** Observación 11(a), para $0<\eta<\eta^*$ y en $d$ y número de regiones generales: existe el punto fijo, es el único cero de la conducta, y toda órbita converge a él a tasa geométrica (`observacion11_a`, `Observacion11FixedPointExists.v`). La existencia sale de Banach sobre la retracción radial a una bola más la coercividad en su borde, sin compacidad; la convergencia, de la cocoercividad de Baillon–Haddad —demostrada para el campo saciado concreto— más la monotonía fuerte entre dos puntos de cada bola, sin Opial. $\rho(D_pF)<1$ en todo punto, sin teorema espectral (`observacion11_spectral_radius`, `Observacion11SpectralRadius.v`). (b) la Lipschitz global (`observacion11_b_lipschitz`, `Observacion11GeometricConvergence.v`), (c) $\Vert p_t-p^*\Vert$ no creciente; la rama $c>0$, estrictamente expansiva. Observación 19: (i) la linealización, y (ii) para la dinámica real —cotas explícitas del Jacobiano *softmax* y su promedio sobre el segmento dan la contracción del paso no lineal en la bola y un único punto fijo en ella, sin suponer una cota $o(\Vert x\Vert)$ del resto (`observacion19_ii_real`, `Observacion19RealDynamics.v`)—; ensamblada en `observacion19` (`Observacion19Margin.v`): $p^*$ lo da la Observación 11 y el margen $r_0$ es la fórmula del alcance, derivada de la admisibilidad (`o19_margin_derived`); la condición de (i) es la del enunciado, una cota $D<r_0$ de la forma cuadrática de $\Delta$, de la que la constante por entradas es un caso (`o19_cov_explicit`, `Observacion19RealDynamics.v`). Testigos de no vacuidad en cada archivo. |
| Proposición 2 | ⊢ | **con su ruido**: `proposicion2_noisy_local` de `Proposicion2NoisyProbe.v` prueba $\mathbb E[\hat\gamma]=\gamma(\xi)$ con errores de media cero, una esperanza lineal y $u$ derivable sólo en $[v_1,v_2]$, y `proposicion2_bias_bound_local` acota el sesgo, $\lvert\gamma(\xi)-\gamma(v_1)\rvert\le M\,\Delta v$ si $u'$ es derivable en $[v_1,v_2]$ con $\lvert u''\rvert\le M$. La versión sin ruido es `two_level_estimator` de `Pursuit.v`. |
| Corolario 8 | ⊢ | `rp_wrong_side_bound` de `RepeatedProbeChebyshev.v`: con errores no correlacionados de segundo momento a lo sumo $\sigma^2$, el promedio de $k+1$ repeticiones cae del lado equivocado de $1$ con probabilidad a lo sumo $\sigma^2/((k+1)(\lvert\gamma(v_1)-1\rvert-b)^2)$, donde $b=M\,\Delta v$ es la cota del sesgo de `proposicion2_bias_bound_local`; `rp_dev_sq` da la varianza del promedio y `rp_chebyshev` la desigualdad, para una esperanza lineal y monótona. Archivos: `RepeatedProbeChebyshev.v`, `Proposicion2NoisyProbe.v`. |
| Proposición 3(i, iii–iv) | ⊢ | ambas ramas de (i) —$ac\ge0$ con autovalores reales, $ac<0$ sin ellos— mecanizadas, no sólo (iii–iv). Archivos: `Continuation.v`, `Prop3iiBilateralFixedPoint.v`. |
| Proposición 7 | ⊢ | descomposición y cotas de Bendixson, $J=S_J+A$, en dimensión general. Del inciso **(iii-bis)** (unidades): el **signo** de $bc$ —y con él todo el eje de signo— es invariante bajo similaridad diagonal, la comparación de **magnitudes** no lo es, con testigo en ambas direcciones, y la cota de (i) optimizada sobre unidades es **exacta** siempre que $bc>0$, con los dos signos. Con $bc<0$ un cambio de unidades anula el término cruzado de $S_J$ ($b>0>c$, `pursuit_gauge_kills_the_cross_term`), y la cota queda en $\max(a,d)$, sobre la parte real $(a+d)/2$. El **bicondicional de simetrización** —syss $bc>0$ **o** $b=c=0$, con la disyunción sin la cual el enunciado es falso— también ⊢, con el contraejemplo a la versión sin ella. **∅** la optimización general sobre unidades. Archivos: `BendixsonBoundOptimalGauge.v`, `BendixsonGeneralDim.v`, `BivectorLagrange.v`, `DiagonalGaugeSymmetrization.v`, `PotentialRotationalIsGaugeDependent.v`, `SlowRuleGameLQ.v`. |
| Proposición 8 | ⊢ | independencia de las dos Reina Roja, caso lineal-cuadrático, y la **razón**: el eje de **signo** es de orden —el criterio entero sale para un par persecución-huida arbitrario con sólo monotonía estricta, sin derivadas ni constantes— y el de **magnitud** es métrico, luego ninguno puede implicar al otro. El origen del signo y la generalidad de la condición, vía la identidad de anillo que iguala el criterio de antisimetría con el del discriminante, también mecanizados. **∅**: pasar de la versión de secantes a las entradas del Jacobiano pide diferenciabilidad. Archivos: `MonotonePursuitSigns.v`, `PursuitGivesOppositeSigns.v`, `RedQueenIndependence.v`, `RotationRequiresOppositeSigns.v`. |
| Proposición 11 | ⊢ | **(i), (ii) y (iii) enteras, en dimensión general.** La parte antisimétrica de $J=H+\Sigma$ es la de $\Sigma$ (`prop10_J_eq`, `prop10_A_antisym`). Con $Z=D_\theta x^*$ definida por $(I-D_xF)Z=D_\theta F$ y $\sigma_{\min}(I-D_xF)$ como cota inferior $\Vert(I-D_xF)y\Vert\ge\sigma\Vert y\Vert$, vale $\Vert\Sigma\Vert_2\le\Vert G\Vert_2\Vert D_\theta F\Vert_2/\sigma_{\min}(I-D_xF)$ (`p11s_sigma_opnorm`). Con `prop10_A_opnorm` y `bendixson_imag_part`, $\vert\mathrm{Im}\,\lambda\vert$ queda acotada por esa cantidad (`p11s_imag_part`). Además $\sigma_{\min}(I-D_xF)\ge1-\Vert D_xF\Vert_2$ si $\Vert D_xF\Vert_2<1$ (`p11s_sigma_from_opnorm`), y $\ge1-l$ si la forma cuadrática de $D_xF$ queda bajo $l<1$ (`p11s_sigma_from_form`), con igualdad si hay un autovector con autovalor $l$ (`p11s_sigma_sharp`). Las cotas compuestas son `p11s_imag_part_opnorm` y `p11s_imag_part_form`. Para $D_xF$ real normal, $\Vert D_xF\Vert_2\le\rho(D_xF)$ y $\sigma_{\min}(I-D_xF)\ge1-\rho(D_xF)$, por la diagonalización unitaria (`normal_opnorm_spectral`, `normal_sigma_min_spectral`). Sobre $\mathbb C$, el mínimo $\min_i\vert1-\lambda_i\vert$ se alcanza (`nsm_sigma_attained`), y es al menos $1-\rho$. Sin normalidad la cota falla (`normality_is_needed`). Con $\rho\le1$, que da la estabilidad rápida, la conclusión nativa es, con $\sigma=1-\rho$, la hipótesis `HKlow` de `Proposicion11SigmaBound.v`, término a término. El certificado de Weyl de (iii) es `prop10_iii_stable`. Archivos: `BendixsonGeneralDim.v`, `Proposicion11SigmaBound.v`, `NormalSigmaMinSpectral.v` (bloque nativo). |
| Proposición 12 | ⊢ | identidad exacta a $m=2$, $\det J=\det S_J+\Vert B_A\Vert^2$ (`det_splits_symmetric_plus_omega_sq`), con (a) y (b) (`rotational_part_never_lowers_det_m2`, `gyroscopic_stabilization_threshold`). La lectura dinámica es de la ecuación lenta, bajo el Teorema 1; para el iterado, el cruce de la capa rápida discreta está en `BivectorDiscreteSchurCohn.v`. Archivos: `BivectorDiscreteSchurCohn.v`, `BivectorE2GeneralDim.v`, `BivectorLagrange.v`. |
| Proposición 14 | ⊢ | los incisos (i), (ii), (iii), **(iv)** y (v) ⊢. **(iv)** (en el bloque nativo): `Proposicion14ivClosed.v` compone `RealSpectralInduction.v` (`real_spectral_theorem` da `B,Dg` con `B B^\top=1`, `B S B^\top=\mathrm{diag}`) con `GeneralizedEigenvalueMetric.v` (`proposicion14iv_determinant_identity` suponía esa diagonalización) — `B,Dg` no son hipótesis: se obtienen del teorema espectral; `HPD` ($S\succ0$) entra como hipótesis de la proposición —no se "descarga"— y `Hn : 0<n` se elimina tipando el teorema en `n.+1`; el caso `n=0` no está mecanizado en ningún lado (trivial a mano). Lo demás del inciso —autovalores de una matriz antisimétrica en la métrica de $S_J$, dimensión general— está cerrado vía el teorema espectral real clásico más un teorema combinatorio de emparejamiento |
| Proposición 15 | ⊢ | conflicto autómata→atención vía identidad de Lagrange. Archivos: `BivectorLagrange.v`. |
| Proposición 19 | ⊢ | simetría de $\kappa$. Archivos: `BivectorLagrange.v`. |
| Proposición 20 | ⊢ | identidad de Lagrange. Archivos: `BivectorLagrange.v`. |
| Corolario 2 | ⊢ | caso lineal-cuadrático, $\omega^2\Delta_{\mathrm{fast}}=2$. Archivos: `SlowRuleGameLQ.v`. |
| Corolario 7 | ⊢ | el juego reducido puede ser silla donde el miope es estable, región abierta. Archivos: `CouplingNonMyopicLQ.v`. |
| §3, ¿está bien definido el umbral $\gamma=1$? | ⊢ | $\gamma$ es invariante de gauge para todo juego **syss** $u$ y $v$ comparten unidad (`gamma_invariant_iff_commensurable` de `BothFreedomsAreGaugeInvariant.v`); sin eso el **signo** de $\mathcal L$ se da vuelta (un juego libre se lee cautivo), la resta de la Definición 3 es lo que fuerza la conmensurabilidad. Con unidades comunes todo umbral es invariante; el $1$ lo elige la resta misma, como pendiente de la diagonal $u=v$ (prosa, no un teorema aparte). Contraejemplo de signo dentro del archivo |
| §3.2, la prescripción algorítmica en la frontera | ⊢ | la curva de reacción es continua en la frontera de continuación pero su pendiente salta, así que el lazo «sondear $\gamma$; reducir si $\ge1$, aumentar si $<1$» **no tiene punto fijo** a través de ella: manda aumentar por debajo y reducir por encima, con testigos racionales. Y la condición es general —colapso más pendiente de arranque $>1$—, de modo que es contrastable con el propio test de dos niveles antes de confiar en el lazo. ∅ el comportamiento global del lazo. Archivos: `FrontierIsADiscontinuityOfGamma.v`, `OnsetSlopeForcesOscillation.v`. |
| Observación 22, las tres lecturas de la frontera coinciden en **signo** | ⊢ | bajo $\vert \lambda\vert=\sqrt\gamma$ (caso bilateral $a=1$, rama $\gamma\ge0$) y $\Lambda=\ln\vert\lambda\vert$ con $\vert\lambda\vert>0$, los seis bicondicionales entre $\gamma\lessgtr1$, $\vert \lambda\vert \lessgtr1$ y $\Lambda\lessgtr0$. ∅ la cuarta lectura $\mathrm{sign}(\kappa_0)$, que el Apéndice N da sólo en el límite $\eta_s\to0^+$, y el ensamblaje de los términos de error en una cota única. Archivos: `QuantitativeFrontier.v`. |
| Observación 24, la ligadura entre los dos ejes en el instrumento del Apéndice J | ⊢ | $\gamma(v)R_0(v)^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, constante en $v$ **por encima** de la frontera; por debajo la cultura colapsa, la pendiente es $0$ y la ley **falla** — probado dentro del archivo. Leída con el margen de continuación de la Proposición 4 en la identidad, la ligadura da margen $\eta\mu_{\mathrm{cult}}(R_0-1)=\eta\mu_{\mathrm{cult}}(\sqrt{\lambda_{\mathrm{cult}}/(\mu_{\mathrm{cult}}\gamma)}-1)$ mientras $\eta\mu_{\mathrm{cult}}(R_0-1)\le1$; con paso mayor el margen es $2-\eta\mu_{\mathrm{cult}}(R_0-1)$ y pasado $2$ la cultura es inestable, los dos casos probados dentro del archivo. Con paso chico es decreciente en $\gamma$ como el $1-\sqrt\gamma$ del caso bilateral: en las dos instancias más libertad-de-meta va con más margen de continuación. ∅ la convexidad en $1-\gamma$, que es cálculo de una variable. Archivos: `TwoFreedomsJointLaw.v`. |
| Observación 25, el paso ata las dos libertades | ⊢ | la susceptibilidad del equilibrio a un empujón constante es a lo sumo $1/m_G$ bajo monotonía fuerte entre los dos equilibrios (`susceptibility_bounded_by_monotonicity`). En el punto fijo, con $DG=S_G+A_G$ y $w$ un modo lento de $S_G$, $\lVert DG\,w\rVert^2=m_G^2\lVert w\rVert^2+\lVert A_Gw\rVert^2$ (`srb_slow_mode_pythagoras`), $m_G\lVert x\rVert\le\lVert DG\,x\rVert$ con igualdad syss $S_Gx=m_Gx$ y $A_Gx=0$ (`srb_lower`, `srb_equality_iff_rotation_vanishes_on_slow_mode`). Toda contracción de un paso $c$ cumple $c\ge1-\eta m_G$ y $\gamma_{\max}(1-c)\le\eta$, por Cauchy–Schwarz sobre $w$ (`one_step_tie_sharp`). Si $A_Gw=0$, $w$ decae exactamente como $(1-\eta m_G)^k$ (`srb_step_multiplier`, `slow_mode_orbit`), toda tasa asintótica cumple $\vert\lambda\vert\ge1-\eta m_G$ y $\gamma_{\max}(1-\vert\lambda\vert)\le\eta$ (`asymptotic_tie_when_rotation_spares_a_slow_mode`). El contraejemplo está en el archivo: $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ tiene margen $1/4$ (`cx_margin`, `cx_margin_attained`), todo autovalor del paso igual a $1-\eta$ (`cx_step_spectrum`) y un empujón unitario que mueve el equilibrio $\sqrt{13}/2$ (`cx_push`, `cx_tie_fails_for_the_asymptotic_multiplier`); y la igualdad no vale aunque $A_Gw=0$ (`cx2_rotating_plane_rate`). Que el menor autovalor de $S_G$ sea margen de monotonía y tenga un modo lento real también está probado (`slow_mode_exists`, por la diagonalización unitaria y un determinante, sin compacidad). Archivos: `GoalFreedomMeetsContinuation.v`, `SusceptibilityRotationBracket.v`, `OneStepContractionTiesTheFreedoms.v`, `SymmetricSlowModeExists.v`. |
| Observación 26, mover cuesta lo que costó descongelar | ⊢ | la recursión $d_{k+1}\le c_\Psi d_k+L_*s_k$, $s_k\le\varepsilon Ld_k$ da $d_k\le q^kd_0$ (`lewin_refreeze_geometric`), $\sum_{k\le N}s_k\le\varepsilon Ld_0/(1-q)$ (`lewin_move_total_finite`) y la cola de Cauchy (`lewin_move_tail_finite`); sobre la iteración $\theta_{k+1}=\theta_k+\varepsilon h$, $p_{k+1}=\Psi(\theta_k,p_k)$, las dos desigualdades salen de las hipótesis del enunciado (`lewin_step_bound`, `lewin_tracking_bound`), las reglas convergen coordenada a coordenada (`lewin_rules_converge`) y sin empujón no se mueven (`lewin_no_push_rules_stay`); un testigo unidimensional con $q=3/4$ alcanza la cota del primer paso (`lewin_witness_first_step_exact`). La contracción uniforme es hipótesis: dónde vale es la estabilidad rápida. Archivo: `LewinCycleMoveIsFinite.v`. |
| Observación 23, la libertad-de-meta sola es **degenerada** | ⊢ | $\mathcal L=1-\gamma$ alcanza su máximo en dos regímenes opuestos —campo muerto y campo dominado— y sólo el eje de continuación los separa, con testigos constructivos para todo $\delta>0$. Y no depende de la instancia: basta **colapso** (pendiente $0$ bajo una frontera) más **techo** ($u\le$ cap), sin forma cerrada. ∅ la pertenencia del instrumento del Apéndice J a esa clase, que se ve de su punto fijo pero no está mecanizada. Archivos: `GoalFreedomIsDegenerate.v`, `DegeneracyNeedsNoClosedForm.v`. |
| Existencia del equilibrio rápido sobre $F$ (cláusula 1 de 3 de la estabilidad rápida) | ⊢ | **las dos direcciones, en general $d$ y número de regiones, y la unicidad.** No existencia: en un punto fijo de $F$ con $W_v$ inyectiva, $\langle e\rangle_w=0$, así que un equilibrio **exhibe el origen en el casco convexo de las regiones**, y una dirección que vea todas las regiones positivas **certifica que no hay equilibrio**: un tercer modo de fallo de la estabilidad rápida, por **ausencia**, distinto del repulsor a $R=2$ y de la multiestabilidad saciada. Testigo de existencia incluido (dos regiones en $\pm1$). **La recíproca**, con las regiones dadas: si una caja alrededor del origen está hecha de combinaciones convexas de las regiones —el origen en el **interior** del casco—, existe una consulta efectiva con $\langle e\rangle_w=0$, y es **única** —también con un *prior* en los logits—; con la consulta $q=pM$ y $M$ invertible, el estado de equilibrio existe y es único. La compacidad la pone el bloque nativo (mathcomp-analysis, sólo para alcanzar el mínimo de $Z$ en una caja). Testigo de que la hipótesis no es vacía incluido. **El canal de valor no mueve los equilibrios** (`fast_equilibrium_is_exactly_zero_centroid` de `FastEquilibriumNeedsOriginInHull.v`, `equilibrium_set_ignores_the_value_channel`): el **conjunto** de equilibrios rápidos de un jugador es el mismo para todo canal de valor inyectivo, así que existencia y unicidad son propiedades de $\ln Z$ sola y la estabilidad es la única de las tres donde vive $V$ (K.13). **No** cierra la estabilidad rápida: existencia y unicidad valen **con las regiones dadas**; sobre el mapa acoplado las regiones incluyen el estado del otro jugador y se mueven con la capa rápida, y la existencia conjunta no es esto. La estabilidad asintótica global la decide, con regiones dadas y canal lineal, el lazo $W_{qv}=W_qW_v$ (Proposición 24); sobre el mapa acoplado, con canal lineal, encuentro recíproco, copias congeladas y los dos lazos disipativos, toda órbita va al conjunto de equilibrios, sin unicidad —multiestabilidad saciada— (Proposición 25; su paso al límite es ∅ en su fila); fuera de eso sigue abierta, y es falsa del lado expansivo del lazo. |
| Atención y energía libre de equilibrio rápido (K.1, K.6: proyección-I) | ⊢ | con logits $s_i+\langle q,e_i\rangle$ —$s$ un *prior*, $s=0$ la atención estándar— y el centroide de Gibbs cero del equilibrio con $W_v$ inyectiva: la desigualdad de Gibbs para toda distribución; $\ln Z=H(w)+\langle s\rangle_w$ en el equilibrio; el equilibrio **maximiza** $H(v)+\langle s\rangle_v$ entre todas las distribuciones de centroide cero —la proyección-I del *prior*; sin *prior*, la de máxima entropía—; y dos consultas cualesquiera que equilibran sobre las mismas regiones dan la **misma** energía libre, cualesquiera reglas y temperatura, sin usar la unicidad. No vacuidad incluida. En el bloque nativo, existencia y unicidad **con *prior***. **No** cubre $W_v$ no inyectiva, donde la atención de equilibrio no queda fijada por las regiones. Archivos: `EquilibriumIsIProjection.v`. |
| Proposición 24 (la energía libre es la función de Lyapunov de la capa rápida) | ⊢ | **las cuatro partes y la fórmula de $\dot\varphi$, en $d$ y número de regiones generales, con *prior* en los logits.** Convexidad sin derivadas, $\varphi(q')\ge\varphi(q)+\langle q'-q,g(q)\rangle$; descenso de un paso, $\varphi(q+\delta)\le\varphi(q)+\langle\delta,g\rangle+2B$ si toda valencia se mueve a lo sumo $\tfrac12$ y su cuadrado a lo sumo $B$; monotonía del campo de atención; un equilibrio es el mínimo global; el paso de la conducta con lazo disipativo baja $\varphi$ en al menos $\eta c_{qv}\Vert g\Vert^2-2B$; con lazo expansivo $\varphi$ no baja nunca, **para todo paso**, a lo largo de la órbita entera; el presupuesto de disipación, acotado por $\varphi(q_0)-\varphi(q^*)$; la identidad de la copia lenta, $\dot V=\langle\nabla\varphi(p),b\rangle-\lambda'\langle p-p',\nabla\varphi(p)-\nabla\varphi(p')\rangle$, y su signo por monotonía, trasladada al estado por $\nabla\varphi=W_q^\top g/T$. Testigo de no vacuidad incluido. **⊢ también el paso al límite de la recursión de (i)**, sin compacidad y a tasa geométrica: bajo el umbral del enunciado, con la admisibilidad como una bola de radio $r_C$ dentro de $\mathrm{conv}\{C_i\}$ y un equilibrio $p^*$, $\Vert p_t-p^*\Vert^2\le c_0r^t$ con $c_0>0$ y $r<1$, por la cota de soporte, la coercividad del subnivel y la monotonía fuerte en él (`proposicion24_i_recursion` de `FreeEnergyRecursionConverges.v`). La existencia de $p^*$ la da `proposicion24_i_closed` de `Proposicion24Closed.v`, que compone con `o11x_fixed_point_exists` de `Observacion11FixedPointExists.v` en un solo teorema, pidiendo de «$W_q$ invertible» sus dos mitades (inversa a izquierda y $W_q^\top$ inyectiva). La parte (ii) vale en el estado, no sólo en la consulta, y su mitad «ninguna órbita se acerca» pide sólo el lazo semidefinido positivo, $W_{qv}+W_{qv}^\top\succeq0$: `proposicion24_ii_state` de `Proposicion24StateSpace.v`. **⊢ también los límites en tiempo continuo**, sin LaSalle ni compacidad: a lo largo de toda solución, $\dot\varphi=(1/T)\,g^\top W_{qv}g$ (`proposicion24_dphi` de `FreeEnergyExpansiveNoApproach.v`); con lazo disipativo, $p^*$ es globalmente asintóticamente estable —atracción con tasa exponencial y estabilidad de Lyapunov uniforme— (`proposicion24_i_flow` de `FreeEnergyFlowConverges.v`, con una órbita explícita que se mueve como testigo, $\sinh q(t)=e^{-t}$); y el par con la copia lenta, para todo $\lambda'\ge0$ y $\beta_P>0$, con $\varphi_{\mathrm{par}}$ más un término de distancia de la copia, por la suavidad $\varphi-\varphi^*\le e^LR_C^2\Vert q-q^*\Vert^2$ (`proposicion24_iv_flow` de `FreeEnergyPairFlowConverges.v`). Las soluciones se toman dadas: el enunciado es sobre toda solución y su existencia no se usa. **⊢ también (ii) entera**: sube estrictamente fuera de los equilibrios y ninguna órbita que arranque fuera de $p^*$ se le acerca, porque su distancia queda acotada por debajo, para todo paso (`proposicion24_ii_strict`, `proposicion24_ii_no_approach`). **⊢ también la recíproca (iii)**, en toda dimensión y con un autovector exacto: regiones $\pm u,\pm g_j$ que llenan el espacio, equilibrio en el origen del mapa real y $D_pF(0)\,W_vu=(1+\eta\mu/((d+1)T))\,W_vu$, con $\mu:=u^\top W_{qv}u>0$ el de la demostración, y ningún hiperplano por el origen deja a todas las regiones de un mismo lado, que es el origen en el interior de su envolvente convexa (`cv_no_supporting_halfspace` de `ExpansiveLoopConverse.v`, `expansive_loop_has_unstable_configuration`). Con regiones dadas; el mapa acoplado lo trata la Proposición 25 |
| Proposición 25 (dos jugadores, una energía libre; con lazos simétricos, la reciprocidad excluye la rotación) | ◐ | **la identidad, el paso de descenso acoplado y el reescalado, para cualquier número de regiones y de encuentros.** La partición de la unión es la suma de las propias menos lo compartido, $Z=Z_P+Z_E-X$, descrita con indicadores de pertenencia; el término de primer orden de un paso que mueve cada logit en $u+v+c$ —lo que mueve $P$, lo que mueve $E$, y el término cruzado bilineal— es $(Z_P/Z)\,m_P+(Z_E/Z)\,m_E+\langle c\rangle_w$, con $m_X$ la media del cambio en la atención **propia** de $X$ (los términos cruzados se cancelan); cotas de un paso para $\ln Z$ en los logits; con los dos lazos disipativos ($m_X\le-D_X$), un paso del juego acoplado baja $\Phi$ en al menos $(Z_P/Z)D_P+(Z_E/Z)D_E$ menos el término cruzado y el resto de segundo orden; $\ln Z$ domina cada logit (coercividad); la parte antisimétrica de $\mathcal PH$ es exactamente $(d_i-d_j)H_{ij}$ y el reescalado $\mathcal P^{1/2}$ la anula conservando qué bloque es propio y cuál cruzado; sin reciprocidad, $-\bigl(\begin{smallmatrix}h&g\\-g&h\end{smallmatrix}\bigr)$ no tiene autovalor real. Testigo de no vacuidad incluido. **Potencial ordinal**: $\Phi=\ln(Z_P+Z_E^{\circ})$ con $Z_E^{\circ}$ el banco propio de $E$, así que con $e$ fijo un paso unilateral que baja $Z_P$ baja $\Phi$, estricto si baja estricto; por turnos, cada paso propio baja $\Phi$ sin cota de paso conjunta. **El bloque propio es una varianza**: $\sum_k w_k(r_k-\bar r)^2=\langle r^2\rangle-\bar r^2\ge0$, de donde la traza del Jacobiano es $-(\mathrm{Var}_P+\mathrm{Var}_E)$. **Reciprocidad, no signo**: con $c=1$ el producto cruzado $c(1+gx)(1+cgx)$ es un cuadrado, y con $c=5$, $gx=-1/2$, negativo, que es lo que pide un espectro complejo. **La simetría de los lazos es hipótesis necesaria**: con encuentro recíproco, un lazo propio disipativo pero no simétrico, $W_{qv}=-kI+wR$ ($k>0$, $w\neq0$), ya da un bloque propio sin autovalor real, así que (iv) es falsa sin su hipótesis; el contraejemplo está en el archivo. **∅**: Bendixson–Dulac (topología planar, como la Proposición 13), el paso de montaña y el conteo de Poincaré–Hopf de (iii); la existencia del mínimo de $\Phi$ (compacidad, como la del bloque nativo para un jugador), el paso al límite (LaSalle; con Łojasiewicz, a un solo punto), la composición de la similaridad de (iv) con el teorema espectral real —que sí está mecanizado en el bloque nativo, `real_spectral_theorem` de `RealSpectralInduction.v` (fila de la Proposición 14)—, la cota explícita de paso del mapa **simultáneo** sobre un conjunto de nivel —por turnos no hace falta—, y las copias lentas vivas sobre el mapa acoplado, donde $\Phi$ no es conjuntamente convexa. La forma del lazo de cada jugador entra como premisa, que la fila de la Proposición 24 identifica con $\eta\,g^\top W_{qv}g$ |
| Proposición 23(vi) (la ley del grado, reducida al equilibrio) | ⊢ | **la convexidad del objetivo reducido y el desborde, en $d$ y número de regiones generales, con inclinaciones arbitrarias.** $\ln Z$ es convexa conjuntamente en la consulta y en las inclinaciones, con su cota de descenso de un paso; en el equilibrio la atención es un **subgradiente** de $L=\min_q\ln Z$ —la envolvente, sin derivar—; $L$ es convexa; cota de suavidad con el mismo subgradiente; si todas las inclinaciones suben al menos $c$, $L$ sube al menos $c$, y para el segundo momento $\Theta\mapsto\Theta+tI$ sube $L$ al menos $tr$, así que sin penalización ningún $\Theta$ es mínimo local. Testigo de no vacuidad incluido. **⊢ también el umbral**, sin Hessiano: el lema de Hoeffding da la cota de suavidad con constante $R_e^4/2$ (`rso_upper_sharp`, `th_upper`), y con $2\mu>R_e^4$ el objetivo regularizado tiene un único mínimo global (`proposicion23_vi_unique_minimizer`, `proposicion23_vi_minimizer_exists`, `ReducedObjectiveUniqueBelowThreshold.v`), que es la covarianza autoconsistente (`proposicion23_vi_self_consistent`). La existencia usa el axioma de elección de la biblioteca estándar (`ClassicalChoice`) para elegir la sucesión minimizante. **⊢ también la composición** (`Proposicion23viExistence.v`). Con el origen interior al casco, una bola de radio $r_C>0$ de combinaciones convexas de las regiones, la atención de equilibrio existe para todo *prior* (`rqe_equilibrium_exists`). La prueba usa coercividad, convexidad fuerte del punto medio sobre el subnivel acotado, completitud de $\mathbb R$ y la condición de primer orden por un paso de descenso, sin compacidad. Eso descarga `Hqs`, la hipótesis de sección del archivo del umbral. Con $2\mu>R_e^4$ el objetivo regularizado tiene un mínimo global y único, que es la covarianza autoconsistente (`rqe_threshold_minimizer_composed`). $L$ es convexa sin equilibrio supuesto (`rqe_reduced_value_convex`), y el objetivo no depende del equilibrio elegido (`rqe_objective_selection_free`). La selección usa `ClassicalChoice`. El desborde de `rso_second_moment_runaway` (`ReducedSlowObjectiveIsConvex.v`), compuesto con la existencia en `rqe_second_moment_runaway_composed`, sube $L$ al menos $tr$ con $r$ una cota inferior de $\Vert e_i\Vert^2$, que es positiva cuando ninguna región está en el origen. |
| Proposición 22 (temperatura crítica de una identidad compartida) | ⊢ | las cuatro partes, en dimensión y número de regiones generales: `origin_is_fixed` (el origen es punto fijo con banco centrado), `antisymmetric_mode_is_invariant` + `tstep_adjoint` (el modo transversal es invariante y el operador autoadjunto), `stable_below_critical_temperature` (forma transversal no negativa cuando $Q_C(v)\ge T^2\lVert v\rVert^2$) + `no_transverse_expansion_below_critical_temperature` y `no_transverse_expansion_with_explicit_step` (con paso acotado —en forma variacional, o $\eta\sum_k\lVert c_k\rVert^2\le2NT^2$— el equilibrio simétrico no expande transversalmente; `TransverseNonExpansionBelowCriticalTemperature.v`) y `saddle_above_critical_temperature` + `linearized_blowup_above_critical_temperature` (una dirección expande, y la iteración crece geométricamente con razón $r>1$ explícita) — `SharedIdentityCriticalTemperature.v` y `TransverseNonExpansionBelowCriticalTemperature.v`, sobre `SharedRepertoireSymmetryBreaking.v` y `SharedRepertoireSwapSymmetry.v`. **Alcance**: todo se prueba en la **forma cuadrática** $Q_C$; llamarla $T_c=\sigma_{\min}(C)$ usa la caracterización variacional del menor valor singular como **definición**, y el archivo lo declara así —no se deriva acá—. **∅** la ley de amplitud $\lVert p-e\rVert^2/4\approx1-(T_c/T)^2$, que es medida (§5) y no demostrada; y **∅** el régimen no lineal: lo mecanizado es la linealización en el origen.  |
| Proposición 23 (rayo de escala) y la dicotomía hoja/congelamiento sobre $F$ | ◐ | **las cinco primeras partes y la dicotomía, en dimensión y número de regiones generales; (vi) tiene fila propia, más arriba.** Proposición 23: la valencia es homogénea de grado 2 en $(W_q,W_k)$, la segunda derivada de $\ln Z$ en el parámetro natural es la varianza de Gibbs (cociente de sumas derivado, no postulado), y en un estacionario del rayo $f''(1)=-4\,\mathrm{Var}_w$; (ii), no es mínimo local, sin segundas derivadas postuladas. Dicotomía: con $W_v$ no suprayectiva, $\ell\cdot(\beta p+\lambda'p')$ se conserva para todo $\ell\in\ker W_v^\top$ y cualquier conducta. (iii), el gauge de rotación, a $d$ general: la dirección $(\Omega W_q,\Omega W_k)$ deja $\overline W$ fijo, la linealización la manda a $\Omega$ por el campo, y no es nula si las reglas no lo son —autovalor cero de $J$ en todo estacionario, con la sensibilidad de $x^*$ como mapa lineal arbitrario—. **Demostrado fuera de Coq** (prueba asistida por computadora, aritmética de intervalos de 200 bits, re-ejecutada por la guarda): la instancia del Teorema 1(i) sobre $F$ con $\overline W=W_q^\top W_k$ —cero único por Krawczyk, $\rho(D_xF\vert_{\text{hoja}})<1$ y $J$ positivo-estable por certificados de Lyapunov con Cholesky de intervalos—, con un control que el certificador rechaza; esa instancia usa la penalización $\tfrac\mu2\Vert \overline W\,\Vert_F^2$, que no es el cociente del juego factorizado. (iv), a $d$ general: con $\mu>0$ todo estacionario es balanceado, de rango uno, con $\Vert \overline W\,\Vert_F=\tfrac12\Vert\theta\Vert^2$, y con esa penalización de grado uno la curvatura del rayo de $\overline W$ es $-\mathrm{Var}_w$ —la silla sobrevive al cociente—. (v), la ley del grado, para $k$ y $m$ generales: en un estacionario del rayo $f''(1)=k(m-k)\varphi'-k^2\varphi''$, estrictamente negativa si $m\le k$, con (i), (iv), la reparación y $k=3$ como corolarios; el paso de la curvatura negativa a «no es mínimo local», también a $k$ y $m$ generales; medida a $k=3$ sobre $F$ (K.6); y el criterio exacto: la curvatura es positiva syss $(m-k)\varphi'>k\varphi''$. **La instancia trivial**, en $d$ general: con *weight decay*, en todo punto fijo de $F$ con $W_v$ inyectiva el campo regularizado es exactamente $\mu\theta$, de modo que el único estacionario es la regla nula y, sobre cualquier rama de puntos fijos, $J=\mu I$; y la regla nula es un Nash miope estricto, con el centrado de las valencias y la cota $\vert\alpha_j\vert\le\Vert p\Vert R_E\Vert\theta\Vert^2/2$ como hipótesis sobre los números $a_j$. Esa es la mitad lenta; la hipótesis del Teorema 1, estabilidad rápida en la regla nula, **no** es automática: en el caso escalar, con $c_X=\eta W_v^X/R$, $c_Pc_E>0$ da un autovalor real $>1$, $c_Pc_E=0$ un autovalor $1$, y con signos opuestos un testigo es rápido-estable, $\Vert(D_xF)^tx\Vert^2\le46(91/92)^t\Vert x\Vert^2$. En dimensión general, **medido, no demostrado** (K.6). El valor de (v) a grados iguales, con dos regiones —con más regiones es lo que falta para ⊢—: sin piso si el coeficiente de la penalización queda por debajo de $\alpha_{\max}/T$ y coercivo por encima —con reglas factorizadas, el umbral $\mu>\Vert p\Vert R_E/T$ de K.4—, y su instancia escalar (umbral $1$) con la cuenta de un paso, el escape de los iterados desde fuera de la cuenca y la existencia de $u^*$. El congelamiento, como clasificación: un acoplamiento cuyo promedio de Gibbs se anula en todo equilibrio rápido de a lo sumo tres regiones es lineal homogéneo en la región, y con la suficiencia es un syss. **Medido, no demostrado**: que todo estacionario factorizado hallado tenga, además del cero de la órbita, un autovalor negativo —el término indirecto **puede** rescatar el rayo, y en uno lo hace—, y el contraste a grado 1. Archivos: `GaugeQuotientBalanced.v`, `RayDegreeLaw.v`, `ReducedObjectiveUniqueBelowThreshold.v`, `ReducedSlowObjectiveIsConvex.v`, `RotationGaugeGeneralDim.v`, `ScaleRayNoMyopicNash.v`, `WeightDecayFloorThreshold.v`. |
| Apéndice K.1, el cruce de Hopf | ◐ | la mitad **espectral** ⊢ bajo $\mathrm{tr}=0,\det>0$: par conjugado puro, sin autovalor real, $\kappa_0=0$, ningún paso contractivo. ∅ **sólo** el coeficiente cúbico $l_1$ de Lyapunov, que es el que decide super/subcrítico. **(⊢) El cruce no tiene instancia sobre $F$, porque el juego lento está congelado ahí.** `SlowRuleGameFrozenAtFastEquilibrium.v` mecaniza la cadena entera, para todo $\lambda'$: en un punto fijo de $F$ con $W_v$ inyectiva, $\bar g\equiv0$, $J=0$, $\det J=0$ y la condición $\det J>0$ del cruce falla (el régimen de la Definición 9, $0\notin\mathrm{spec}\,J$, tampoco se puede satisfacer); con *weight decay* queda $J=\mu I$, de espectro real, y tampoco hay cruce. Campo **libre**: sin atadura saciada. **Dicotomía**: o la capa rápida equilibra —juego lento congelado— o no equilibra —la estabilidad rápida falla por ausencia de equilibrio—. Alcance: $l_1$ **sigue** ∅ —no se calculó, se mostró que no hay dónde evaluarlo—; **no** refuta el Teorema 1 ni toca las clausuras sobre objetos reducidos (par escalar con copias lentas congeladas, rama saciada, el caso lineal-cuadrático de la Proposición 9); sí toca leerlas como si hablaran de $F$. La inyectividad de $W_v$ es hipótesis exacta, con contraejemplo dentro del archivo (`w_is_fast_equilibrium` + `w_slow_field_nonzero`) y no vacuidad por el otro lado (`identity_rule_is_injective`). Sobre $F$ con reglas $\overline W=W_q^\top W_k$, relativo a la hoja, el espectro medido de $J$ es real y la bifurcación es un nodo-silla dentro de la región rápido-estable —medido, no demostrado (K.1)— |
| §4.4, si alineado la relación general $\gamma$ ↔ espectro | ◐ | falta la dimensión general y el caso no lineal. ⊢ el caso lineal $2\times2$: si el funcional de brecha es autovector izquierdo del mapa acoplado, la brecha tiene tasa propia y esa tasa anula el polinomio característico; el recíproco también, así que la alineación es una **caracterización**, no una hipótesis cómoda — y para todo mapa y todo funcional no nulo existe función de transición para $s$, lineal o no, **syss** hay alineación. Conecta el **cruce**, no los valores: la cantidad es la tasa propia de la brecha, no $\gamma$, y el archivo lleva el contraejemplo. Archivos: `GapObservableClosesTheTwoFreedoms.v`, `GoalFreedomMeetsContinuation.v`. |
| Apéndice J, el instrumento | ⊢ | las dos advertencias contra las que se reparó el instrumento, no resultados del cuerpo: que un acoplamiento por la **dirección** de la conducta lee $\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ para cualquier campo mientras el acoplamiento por **magnitud** sí depende de él, con contraejemplo dentro del archivo (`DirectionOnlyCouplingIsBlind.v`); y que una **tasa no es un multiplicador** (`RateIsNotAMultiplier.v`, fila de la Observación 21) |
| Corolario 3 | ⊢ | **la existencia y unicidad de $B_A$ en dimensión general, la implicación, el contraejemplo $m=4$ al recíproco y la forma cerrada lineal-cuadrática.** Un autovector real con autovalor real $\le0$ excluye el régimen (`real_nonpositive_eigen_excludes`), y $J=\begin{pmatrix}-1&-\omega\\\omega&-1\end{pmatrix}\oplus\mathrm{diag}(-2,3)$ tiene $J^\top\neq J$ y el autovalor real $-2$ (`converse_fails_m4`). $B_A$ existe y es único porque $\iota$ es un isomorfismo (fila del Lema 3); el régimen de la Definición 9 exige $A\neq0$ (`definicion9_needs_rotation`); en el caso lineal-cuadrático, $B_A=-\tfrac{2+\beta_{\text{fast}}-\alpha_{\text{fast}}}{2\Delta_{\text{fast}}}e_1e_2$, con $A=0$ syss $\beta_{\text{fast}}-\alpha_{\text{fast}}=-2$ (`lq_bivector_value`, `lq_antisym_is_iota_bivector`, `lq_antisym_nonzero_iff`, `lq_bivector_zero_iff`). Archivos: `BivectorLagrange.v`, `CliffordModelGeneralM.v`, `Definicion9RedQueenGeneralDim.v` (bloque nativo). |
| Corolario 4 | ⊢ | árbol de decisión exhaustivo a $m=2$. Archivos: `BivectorLagrange.v`, `Corolario4TreeM2.v`, `RuleSensitivityProbe.v`. |
| Corolario 5 | ⊢ | caso trivial de colinealidad de Proposición 20. Archivos: `BivectorLagrange.v`. |
| Lema 1 | ⊢ | caso general. Archivos: `Bisimulation.v`. |
| Lema 3 | ⊢ | `CliffordModelGeneralM.v` da un modelo de $\mathrm{Cl}(m,0)$ para todo $m$ en el que los generadores y los productos $e_ie_j$ ($i<j$) son independientes. Ahí $\iota$ está bien definido y es un isomorfismo lineal sobre los bivectores (`lema3_iota_iso`, `lema3_iota_onto`), la identidad de acción vale sin hipótesis sobre el álgebra (`lema3_action_model`) y las coordenadas de $\tfrac12(Bv-vB)$ son las de $\iota(B)v$ (`lema3_commutator_coordinates`). |
| Desigualdad de Gibbs / filtro óptimo en divergencia de Kullback–Leibler (KL) (Apéndice C) | ⊢ | Con $R$ general y sobre todo el símplex, borde incluido: la descomposición $\mathcal F[q]-\mathcal F[w]=T\,\mathrm{KL}(q\Vert w)$, el mínimo $-T\ln Z$, $\mathrm{KL}\ge0$ con igualdad sólo en $q=w$, y por lo tanto la unicidad del minimizador. Archivos: `GibbsVariationalGeneralR.v`, `GibbsVariationalKL.v`. |
| Fluctuación-disipación, denoiser de dos puntos y traza igual a la varianza (Apéndice C) | ⊢ | $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ en dimensión y número de regiones generales; la media posterior del denoiser con $R$ puntos, en cualquier dimensión, es la atención con valencias $\langle x,\mu_i\rangle-\Vert\mu_i\Vert^2/2$ a $T=t$, y en $\pm1$ es $\tanh(x/t)$; con lectura atada, $\mathrm{tr}\,\mathrm{Cov}_w(V,V)=\mathrm{Var}_w(V)=\tfrac12\sum_{i,j}w_iw_j\Vert V_i-V_j\Vert^2$ en dimensión general. La relación con el score es la fórmula de Tweedie, citada. Archivos: `DiffusionDenoiser.v`, `FluctuationDissipation.v`, `FluctuationDissipationGeneralDim.v`, `TweediePosteriorIsAttention.v`, `VectorGiniIdentity.v`. |
| Teorema 1 | ◐ | **Enunciado bajo la estabilidad rápida local —rama local de equilibrios rápidos—; la estabilidad rápida global y las otras tres hipótesis sólo en la vía importada (Hecho 5) del puente iterado→ecuación diferencial; la vía propia a pasos constantes (K.14, ⊢ en $\mathbb R^n$ en horizonte finito, también con arranque rápido fuera del equilibrio y en la rama del ciclo) pide sólo la local y uniforme. Sobre la estabilidad rápida: local, teorema; global, según el subsistema —falsa en instancias concretas, decidida con canal lineal, abierta sobre $F$ completo— (K.13).** Con una hipótesis sobre el pseudo-gradiente —monotonía y cocoercividad en una bola alrededor de un equilibrio calculado—. **Una condición estructural precede a todas: la parametrización por reglas es redundante** —la conducta depende de $(W_q,W_k)$ sólo por $W_q^\top W_k$—, de modo que el generador de esa redundancia está en el núcleo del Jacobiano lento en todo equilibrio **no trivial** del campo sin regularizar (en el origen el generador se anula, pero $J$ es la matriz nula): $0\in\mathrm{spec}(J)$, ninguno es hiperbólico y el Teorema 1(i), que pide $\kappa_0>0$, no aplica (⊢ el núcleo; instancia escalar). Con *weight decay*, en esa instancia escalar —estado rápido fijo, fuera del equilibrio rápido (K.4)—, el Jacobiano del origen es $\mu I$ y $\kappa_0=\mu>0$ —el fijado de gauge, la identidad $J\mapsto J+\mu I$ del Apéndice B—, y el equilibrio no trivial $u^*$ es una **silla**, la **frontera de la cuenca**: su autovalor sobre la rebanada es el $f'(u^*)$ de la ley reducida, y los dos están en esa fila (`eigenvalues_at_the_basin_boundary` de `WeightDecayObservableDynamics.v`). Sobre los puntos fijos de $F$ con $W_v$ inyectiva ese $u^*$ no existe: el único estacionario regularizado es la regla nula, con $J=\mu I$, instancia del Teorema 1(i) donde la capa rápida es estable en ella, lo que exige canales de valor cruzados de signos opuestos (fila de la Proposición 23). Bajo esa hipótesis quedan ⊢ la existencia y unicidad en la bola, la contracción con su factor explícito, la mitad rápida de la Lipschitz global de los campos y la acotación casi segura, y la tasa de la ecuación diferencial; las dos mitades **lentas** están ⊢ como **refutaciones** —la acotación casi segura por energía sin piso, con reglas que divergen en la instancia escalar, la Lipschitz global de los campos por cociente de Lipschitz que crece como $n^2$ sobre el mismo rayo de escala—, y el *weight decay* le devuelve a la primera el piso y la acotación de los iterados, los dos por encima del mismo umbral $\mu>\Vert p\Vert R_E/T$ —por debajo, con reglas factorizadas, la energía regularizada tampoco tiene piso y los iterados escapan desde fuera de la cuenca (K.4; ⊢ en la instancia escalar)— pero no repara la segunda, que sólo sobrevive en su versión por cajas; el eslabón Jacobiano→bola también en forma cerrada —condicional a la fórmula de $DG$ para el *softmax* explícito y su constante, que quedan a mano—. La vía *small-gain* da lo mismo bajo una condición suficiente que la instancia saciada **viola** (24/24 contrae en norma euclídea, 4/24 cumple la desigualdad por bloques). **∅ lo que queda**: que el pseudo-gradiente *softmax* explícito tenga el campo Jacobiano que el instrumento usa, la derivación de la constante de Lipschitz de $DG$ en forma cerrada, la cota de la contribución del resto no lineal ($Hcross$ de `Teorema1NonlinearPerturbation.v` — $2\,\mathrm{CrossR}\le\mu\,\theta^\top Q\theta$ con $\mu<1$, que se descargaría con la anterior módulo encoger la bola: el resto es cúbico contra disipación cuadrática), el paso linealizado→no lineal de la inestabilidad y la existencia de $P\succ0$ (teorema clásico de Lyapunov: Horn y Johnson, 1991, §2.2). |
| Corolario 1 | ⊢ | el eje $\gamma$, con signo: la comparación de magnitud $\sqrt{\vert \gamma\vert}\lessgtr1$ está ⊢ para los seis rangos de $\gamma$; la clasificación dinámica por destino es la Proposición 3(ii) instanciada en $a=1$, y la instancia está escrita: `cor1_converges_iff` (converge desde todo arranque syss $\vert\gamma\vert<1$, fuera de la frontera) y `cor1_gamma_zero_two_steps` ($\gamma=0$: desviación nula en dos pasos) (`Prop3iiBilateralFixedPoint.v`, con la frontera $ac=1$ de la fila de la Proposición 3(ii)) |
| Proposición 5 | ⊢ | partes (b), (c) y (d) del Principio de medición por perturbación, y (a), la no identificabilidad en reposo en forma vectorial: con esfuerzo fijo $v_0$, $\tilde u(v):=u(v_0)+G(v-v_0)$ da la misma observación para toda matriz $G$ y tiene Jacobiano exactamente $G$ (`proposicion5_a_not_identifiable_at_rest`, `RuleSensitivityProbe.v`) |
| Proposición 9 | ⊢ | derivada de sus propios datos, la capa rápida y los dos objetivos (`Proposicion9FromTheFastFixedPoint.v`): (i) el mapa converge desde todo arranque porque $M^2=\alpha\beta I$ (`proposicion9_i_fast_map`), y $\mathrm{spec}(M-I)$ está en el semiplano izquierdo (`proposicion9_i_fast_ode`); (ii) cada gradiente miope, con el estado congelado y evaluado en el punto fijo rápido, es $J\theta$ (`proposicion9_ii_derived`), así que las entradas de $J$ no se toman como definición; (iii) los dos Hessianos congelados valen $1$ (`proposicion9_iii_hessians`); (iv) los tres regímenes como enunciados sobre **trayectorias** de $\dot\theta=-J\theta$: convergencia exponencial, escape de toda trayectoria no trivial y ciclo exacto con $\omega=\sqrt{2/\Delta_{\text{fast}}}$ (`proposicion9_iv_convergent_exponential`, `proposicion9_iv_escape`, `proposicion9_iv_cycle`, vía `PlanarLinearNoBoundedChaos.v`), y antes como enunciados espectrales (`regime_convergente`, `regime_ciclo`, `regime_escape_spectral` en `SlowRuleGameLQ.v`); (v) en `SlowRuleGameLQ.v`; (vi) $\bar{\mathcal F}_X=\tfrac12\bar g_X^2$, mínimo global en $\theta^*=0$, y Nash local estricto salvo $\beta_{\text{fast}}=1$ o $\alpha_{\text{fast}}=-1$ (`proposicion9_vi_strict_nash`, `proposicion9_vi_strict_nash_E`). La reducción del régimen de K.2: atención lineal con la regla como desplazamiento del valor tiene la capa rápida de la Proposición 9 en las reglas $\upsilon\theta$ y campo lento $KJK\,\theta$, exactamente $J\theta$ con $\upsilon=1$ (`la_slow_field_is_KJK`, `la_unit_rules_give_the_closed_form`, en `LinearAttentionValueBiasGame.v`) |
| Observación 8 | ⊢ | el enunciado completo, en dimensión y número de regiones generales, sobre el mapa real $p\mapsto p+\eta\,b(p)$, con el único centrado que hace falta, $\sum_iV_i=0$ —las claves no necesitan estar centradas—: el origen es punto fijo (`origin_is_fixed_point` de `ExplicitRepellerRadius.v`), su derivada en toda dirección es $x+\frac\eta T Mx$ (`DF_is_the_derivative`) y todo autovalor —en la forma real de su autovector— tiene módulo $\ge1+\frac\eta T[\lambda_{\min}(\Sigma_C)-\max_i\lVert\Delta_i\rVert\max_i\lVert C_i\rVert]$, que con $W_q=I$ y $\max_i\lVert\Delta_i\rVert<r^*$ es $>1$ (`repeller_explicit_radius`); en las primitivas de la Definición 1 el centrado es $W_v\sum_ie_i=0$, sin nada de $W_k$ (`values_centered_iff`, `repeller_from_regions`); los radios explícitos en $(W_q,W_k)$ y en las lecturas $W_v$ con $W_v\sum_ie_i=0$ (`repeller_near_identity`, `repeller_joint_radius`); y el testigo de la prosa: el simplex regular de $d+1$ vértices unitarios es centrado, regular y de $\Sigma_C=I_d/d$, con $r^*=1/d$ en toda dimensión y $\pm1$ en $d=1$ (`regular_simplex_repels`, `Csimp_regular`, `simplex_d1_is_obs7`). Y el conteo de regiones: con $\sum_iV_i=0$ un corchete positivo exige $R\ge d+1$, que el simplex alcanza (`positive_margin_needs_d_plus_1_regions`, por eliminación, sin teoría de rango) |
| Observación 12 | ⊢ | **entera**, sobre los pesos *softmax* reales de su construcción: la igualdad $\Vert \langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}\Vert^2=\Vert w\Vert_2^2-w_{i^\star}^2$ en dimensión general, la cota $\Vert\cdot\Vert\le1-w_{i^\star}$ para todo vector de probabilidad (`off_target_norm_le_mass` de `Observacion12KantorovichSandwich.v`), y la mitad de la entropía (`observacion12_entropy_collapse` de `AggregateWedgeNormObservacion12.v`): $\varepsilon=1-w_{i^\star}\le(m-1)e^{-1/T}$, $(m-1)\Vert\cdot\Vert^2=\varepsilon^2$ y $H(w)=\ln(1+(m-1)e^{-1/T})+\varepsilon/T$ exactas, vía la identidad de energía libre $H(w)=\ln Z-\langle\alpha\rangle_w/T$ (`softmax_entropy_free_energy`, mismo archivo). La entropía lleva un factor $1/T$ de más que el grado 2: mismo exponente, no la tasa $e^{-1/T}$. En esta construcción la cota $1-w_{i^\star}\le\sqrt{m-1}\,\Vert\cdot\Vert$ es la igualdad de `wedge_exact` (`AggregateWedgeNormObservacion12.v`), y la cota general, para todo vector de probabilidad, es `bivector_norm_brackets_mass`. La distancia de Kantorovich del enunciado es la composición con `proposicion17_sandwich` de `Proposicion16GramSelfDominance.v`: con claves one-hot queda entre $d_{\min}\sqrt{m-1}$ y $d_{\max}\sqrt{m-1}$ veces la norma (`kantorovich_onehot_sandwich`, `Observacion12KantorovichSandwich.v`). Con claves cualesquiera la distancia queda entre $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces $\Vert\delta_{i^\star}\wedge w\Vert$, que ya no es el grado 2 agregado (`kantorovich_bivector_sandwich`). |
| Observación 15 | ⊢ | (a) el producto cuña de dos escalares es $0$ (`observacion15_a`); (b) con $b^X:=-\nabla_x\mathcal F_X$ en el equilibrio rápido, derivado de los objetivos de la Proposición 9 (`observacion15_gradients`), $b^P\wedge b^E=-(\alpha_{\text{fast}}-1)(1+\beta_{\text{fast}})\bar g_P\bar g_E$ (`observacion15_b_wedge`), y con $\alpha_{\text{fast}}=1$ el producto se anula idénticamente mientras $B_A\neq0$ (`observacion15_counterexample`, `Proposicion9FromTheFastFixedPoint.v`); la mitad $B_A$ vía Lema 3, compartida con el Corolario 3 |
| Observación 10 | ⊢ | el álgebra, la unicidad de $c$ y el paso de realizabilidad, mecanizados; para éste basta $R=2$, con los pesos *softmax* derivados positivos y las dos regiones exhibidas (G.12). Para $W_q,W_k$ rectangulares de rango $d$ basta una inversa a un lado, $W_qH=I_d$, que el rango da por eliminación (`rank_gives_right_inverse`). Con ella el bicondicional y la unicidad valen con $W_{cv}\in\mathbb R^{d_p\times d}$ (`rect_regions_symmetry_iff`, `rect_scalar_unique`, `Observacion10Rectangular.v`, nativo). En `Coq.Reals` (`GradientTiedReadUniqueness.v`) la inversa sigue siendo de dos lados, para matrices cuadradas. |
| Apéndice K.3 | ◐ | el combinador genérico de punto fijo con su convergencia, la no-expansividad en dimensión general y el umbral **literal** en dimensión general (la instanciación concreta con $W_q,W_k,W_v,R_E$) están ⊢; también la cota de contracción explícita del régimen estricto y el ensamblaje final de Banach sobre $\mathbb R^n$. La cota de Jacobiano no es hipótesis en ninguno de los dos regímenes: derivada de la propia *softmax*, $b$ es no expansiva bajo el umbral y contracción bajo el umbral estricto, $\Vert\Delta b\Vert^2\le(K/T^2)\Vert\Delta v\Vert^2$ con $K=\Vert W_v\Vert^2R_E^2\Vert W_k\Vert^2R_E^2\Vert W_q\Vert^2$, es decir con el factor $c$ del Lema de K.3 (`k3_softmax_nonexpansive`, `k3_softmax_contractive`, `SoftmaxAttentionNonExpansive.v`, que compone `fluctuation_dissipation_general_direction` de `FluctuationDissipationGeneralDirection.v` con `nonexpansive_from_jacobian_bound` de `JacobianSegmentIntegralBound.v`), y en el régimen estricto Banach da el punto fijo único (`k3_strict_regime_fixed_point`). **∅** sólo que el régimen **no estricto** importa Brouwer y Opial como hipótesis explícitas |
| Apéndice K.14 | ⊢ | **en $\mathbb R^n$**, con la norma euclídea: las dos recurrencias de error se derivan de la iteración de la Definición 7 y la truncación de Euler vale con la misma $M_2$, y que los iterados lentos queden en $K$ se deriva, no se supone, tomando $K$ como el tubo de radio $r_\theta$ alrededor de la trayectoria cuando la cota cabe en él (`k14_tracking_vector`, `ksv_iterates_stay_in_K`, `ConstantStepTrackingVector.v`). Sobre la cadena escalar que eso alimenta: el núcleo cuantitativo y el ensamblaje de los tres pasos bajo una única hipótesis Lipschitz; y la mitad Euler del Paso (ii), $\tau_k=O(\eta_s^2)$, derivada de la Lipschitz uniforme en $K$ que ya se declara, sin Taylor y sin pedir $\bar g$ derivable (el archivo lleva un campo Lipschitz no derivable); la composición se ejecuta, y la cota del Teorema queda sin parámetro $M_2$. Que la trayectoria de la ecuación lenta exista y quede en el compacto $K$ durante $[0,t_f]$ no se prueba: es parte de las hipótesis del enunciado, que se localizan en $K$. Con arranque rápido fuera del equilibrio, la cola geométrica del residual rápido, $(1-\tfrac c2\eta)^kd_0$, se acota por inducción, sin escribir la suma (`kss_forced_gronwall`). El término $e^{L_{\bar g}t_f}\,\tfrac{2L_gd_0}{c}\,\tfrac{\eta_s}{\eta}$, que se apaga con $\eta_s/\eta$, queda mecanizado (`tracking_sharp_euclidean`, `ConstantStepTrackingSharp.v`). El teorema vale para cualquier norma del error rápido con desigualdad triangular (`kss_tracking_nu`). También vale en coordenadas lineales $y=\mathcal Tx$, con la contracción en esas coordenadas, el resto de las hipótesis euclídeas y las constantes transportadas por $\Vert\mathcal T\Vert$ y $\Vert\mathcal T^{-1}\Vert$ (`tracking_sharp_linear_coordinates`); con cualquier $\mathcal T^\top\mathcal T=P$ es la norma $\Vert x\Vert_P$. En el caso lineal-cuadrático la norma adaptada es explícita. En todo $\alpha_{\text{fast}}\beta_{\text{fast}}<1$, la $P$ de forma cerrada, con $q=(\alpha_{\text{fast}}+\beta_{\text{fast}})/(4\Delta_{\text{fast}})$, $p=\tfrac12+\beta_{\text{fast}}q$ y $s=\tfrac12+\alpha_{\text{fast}}q$, resuelve $(M-I)^\top P+P(M-I)=-I$ (`lyapunov_closed_form`). Su factor de Cholesky $\mathcal T$ da $\Vert x\Vert_P=\vert\mathcal Tx\vert$ (`cholesky_closed_form`), y el paso de Euler contrae ahí con $c=1/(4\,\mathrm{tr}P)$ para $\eta\le1/(2\,\mathrm{tr}P\,\Vert M-I\Vert_F^2)$ (`cbl_euler_contracts_in_P`). Con eso el teorema se instancia para el juego plano, con las constantes de Lipschitz y las cotas de los campos derivadas (`planar_game_tracking`, `CycleBranchLyapunovTracking.v`). En la rama del ciclo con $\alpha_{\text{fast}}>0$ la norma euclídea no contrae para ningún paso (`cycle_branch_needs_the_P_norm`). Siguen siendo hipótesis del enunciado que la bola rápida se mantenga hasta el horizonte y que el conjunto lento $K$ esté acotado. |
| Ley reducida del observable y radio de la cuenca | ⊢ | sobre la rebanada balanceada el observable $u=W_q^\top W_k$ obedece $\dot u=2u(\tanh u-\mu)$: ⊢ la identidad de la rebanada, la reducción **sobre la rama $q=k$**, el signo a cada lado del umbral, su **unicidad** y su **existencia** en forma cerrada, $u^*=\tfrac12\ln\frac{1+\mu}{1-\mu}$ para $\mu<1$ y ninguno para $\mu\ge1$; y fuera de la rebanada, el escape del paso discreto desde $\tanh u_0>\mu$ (el desbalance sólo suma) y el umbral del piso del rayo conjunto, $\mu>\Vert p\Vert R_E/T$ (K.4). ⊢ también la lectura de ecuación diferencial (`WeightDecayObservableDynamics.v`): a lo largo de toda solución el desbalance es $\Delta_{qk}(0)e^{-2\mu t}$ (`balance_decays_exponentially`), las ramas $q=k$ y $q=-k$ son invariantes, en $q=-k$ vale $\dot u=-2u(\tanh u+\mu)$ con umbral $-\mathrm{artanh}(\mu)$, y los autovalores del campo decaído son $2u^*(1-\mu^2)$ sobre la rebanada y $-2\mu$ a través de ella en el borde de la cuenca, $-\mu I$ en el origen (`eigenvalues_at_the_basin_boundary`, `jacobian_at_the_origin`). Y en dimensión general ($W_q,W_k$ de $m\times d$; `ReducedObservableLawGeneralDim.v`): $\dot \Delta_{qk}=-2\mu \Delta_{qk}$ para el desbalance matricial (`imbalance_identity`), $\Delta_{qk}(t)=\Delta_{qk}(0)e^{-2\mu t}$ a lo largo de toda solución (`imbalance_decays_exponentially`), y la **autonomía** del observable sobre la rebanada $\Delta_{qk}=0$ —dos pares balanceados con el mismo $u$ tienen la misma velocidad, porque la raíz semidefinida de $uu^\top$ es única (`observable_autonomous`)—. La ley en $\tanh$ y el radio de la cuenca se afirman sólo en la instancia escalar $R=2$, $c=(+1,-1)$, $T=1$. |
| Apéndice K.13 (retardo en la observación) | ◐ | la forma cerrada del decremento y el presupuesto telescopado están ⊢ para **todo** $k\ge1$; la definitud y el presupuesto finito **incondicional**, sólo para $k=1,2$. Del eje de signo está ⊢ la invariancia del modo de volteo $\lambda=-1$ bajo retardo, en cualquier dimensión y cualquier partición bipartita (bloque nativo). Retardar la lectura **propia**, en cambio, desestabiliza: con $x_{t+1}=x_t-a\,x_{t-1}$ y $1<a<2$, estable sin retardo, toda órbita no nula crece (`own_delay_destabilizes`, `DelaySignAxis.v`). **∅**: la definitud del patrón general $k$ —servida como hipótesis, no probada—, la re-derivación de cocoercividad no lineal del mapa aumentado, y la contracción de dos pasos más allá de $k=1$. Archivos: `DelayLyapunovGeneralKCore.v`, `DelaySignAxis.v`, `DelayFlipBlocks.v`, `DelaySymmetricBlocksSafe.v`, `DelayBendixsonMargin.v`. |
| Proposición 21 | ⊢ | **(i), (ii) y (iii) valen en general $n$.** La pieza clave es una sola —la suma sobre el hipercubo de un producto por coordenada **factoriza**—, sobre los átomos por coordenada. (i) es la identidad del operador de ruido $\sum_jw_j\chi_U(j)=\rho^{\vert U\vert}\chi_U(i^\star)$ para todo $n$, todo $U$ y todo vector de signos; (ii) da el cociente $\rho^{\vert U_0\vert}>0$ sin umbral de temperatura para reglas lineales; y (iii) se mecaniza en forma **cuantitativa** —si $\rho\sum\vert \hat\varphi(U)\vert<\vert \hat\varphi(\emptyset)\vert$ la conducta blanda toma el signo de la media, cualquiera sea el vecindario—, que es más fuerte que el «existe $T$ suficientemente grande» del enunciado. La lectura de **medida producto** sobre claves de cubo sigue mecanizada para $n=2$, y la igualdad suma cruda $=$ forma agrupada para Regla 30, $T=2$. Y la forma existencial de (iii) —existe un vecindario donde el redondeo falla— también: una regla que toma los dos valores $\pm1$ toma en alguno el signo opuesto a $\hat\varphi(\emptyset)$, y ahí el umbral cuantitativo da la falla. Ese paso es sobre los **vecindarios**; no es el lema de que una media ponderada no puede oponerse a todo su soporte, que habla de los puntos del cubo con el vecindario fijo y está mecanizado aparte. Y la herencia de la inestabilidad de la Observación 7 al caso diagonal sigue **sin afirmarse**: comprobada numéricamente sobre el Jacobiano, no demostrada (Apéndice F.6). Archivos: `CubeExpectationIsLinear.v`, `FourierWalshGeneralN.v`, `MeanCannotOpposeEveryValue.v`, `MinorityNeighbourhoodFails.v`, `Proposicion21RuidoPositividad.v`, `Proposicion21iInstanciaRegla30.v`. |
| Corolario 6 | ⊢ | **el caso general $n$, para cualquier coordenada de separación $k$**: la expansión de $\varphi=s_k\cdot g$ es la de $g$ con el bit $k$ encendido, de donde la identidad de la razón $b(T)/\varphi(i^\star)=\rho\,g_\rho/g$, escrita sin división, y la falla de $g$ por la Proposición 21(iii) se traslada a $\varphi$ (los términos de $g$ se piden de la longitud del vecindario, que es lo que hace bien definido insertar el bit). Aparte, la instancia concreta Regla 30, $T=2$, libre de hipótesis —el cambio de signo del valor real de atención, con el paso de agrupación cruda $=$ agrupada— Archivos: `Corolario6InstanciaRegla30.v`, `MinorityNeighbourhoodFails.v`. |
| Definición 5 (libertad-de-continuación, caso ideal) | ⊢ | codificada (`d5_continues`), con su tricotomía: con $\vert\lambda\vert<1$ la persona se disuelve, con $\vert\lambda\vert=1$ conserva la norma y con $\vert\lambda\vert>1$ explota (`definicion5_trichotomy`, `ContinuationAndRedQueenDefinitions.v`) |
| Definición 6 (destinos cualitativos) | ⊢ | los seis destinos codificados para un mapa sobre un espacio con distancia, con la precedencia del enunciado (`vacio`, `atractor_fijo`, `ciclo`, `complejidad_marginal`, `caos_acotado`, `escape`), y lo que la definición afirma de ellos: que con esa precedencia parten las órbitas, porque la complejidad-marginal es por definición el resto acotado —exhaustivos (`definicion6_exhaustive`, con $\varphi$ continuo para que el límite de una órbita sea un punto fijo) y excluyentes (`definicion6_exclusive`)—, que en un espacio acotado no hay escape (`no_escape_in_bounded_space`) y que en un espacio finito toda órbita es eventualmente periódica, de modo que su destino es vacío, atractor-fijo o ciclo (`definicion6_finite_board`, `Definicion6DestiniesPartition.v`, bloque nativo); la cláusula del caos-acotado que usa la Proposición 13, también en `PlanarLinearNoBoundedChaos.v` (`p13_omega_point`). El exponente $\Lambda$ y las estructuras localizadas entran como datos de la órbita, y la complejidad-marginal sigue siendo una etiqueta, no un invariante calculable, como dice la propia definición |
| Definición 7 (juego lento de reglas) | ◐ | la capa rápida acoplada está instanciada con las copias lentas congeladas —dos de las cuatro componentes de $x=(p,p',E,E')$, caso escalar—: bajo una condición *small-gain* sobre las sensibilidades cruzadas el par contrae globalmente y tiene un **único** punto fijo conjunto —existencia por Banach sobre la iterada— y el flujo contrae hacia él con la norma logarítmica $\mu_\infty\le q-1$ (cota de Dini de cada paso de Euler; el lema de comparación, no), lo que da las tres cláusulas de la estabilidad rápida sobre ese par. Esa región es no vacía **syss** se cumple el criterio del canal de valor, que a pesos uniformes se calcula en forma cerrada — la temperatura sola no la abre. **∅**: $F$ entero, con los términos de la copia lenta y el juego lento en $\theta$, sigue sin instanciar **en Coq** —fuera de Coq ya tiene una instancia del Teorema 1(i) **demostrada** por aritmética de intervalos, relativa a la hoja de K.1 y con reglas $\overline W=W_q^\top W_k$ (Proposición 23)— — y descongelar las copias lentas está probado que **no** se resuelve en norma del máximo ni en su variante ponderada: el bloque de auto-destilación es estocástico y su dirección de consenso es neutra, así que la unicidad pasa a decidirse por los ceros de la conducta y no por contracción —para **un** jugador con las regiones dadas, una función de Lyapunov que no es una norma sí lo resuelve: $\varphi(p)+(\lambda'/\beta_P)\varphi(p')$, con lazo consulta–valor disipativo (Proposición 24(iv)); y para el par con las copias congeladas, otra que tampoco es una norma, la log-partición de la unión, lleva toda órbita al conjunto de equilibrios con encuentro recíproco y los dos lazos disipativos (Proposición 25), sin unicidad— Archivos: `ConstantStepTrackingLemma.v`, `ConstantStepTrackingVector.v`, `CoupledSmallGainGlobalDecay.v`, `EulerTruncationFromLipschitz.v`, `FastEquilibriumNeedsOriginInHull.v`, `SlowRuleGameFrozenAtFastEquilibrium.v`, `TwoTimescaleTracking.v`. |
| Definición 8 (estacionario; Nash miope) | ⊢ | codificada (`definicion8_stationary`, `definicion8_myopic_local_nash`), con la Proposición 6(i) enunciada en sus términos (`proposicion6_i_def8`, `MyopicNashFirstOrder.v`) |
| Definición 9 (Reina Roja rotacional) | ⊢ | codificada en dimensión general sobre el espectro complejo de $J$ (`red_queen_rotational`, `Definicion9RedQueenGeneralDim.v`, bloque nativo), con las dos condiciones necesarias del texto en toda dimensión —exige $A\neq0$ (`definicion9_needs_rotation`) y $S_J\not\succ0$ (`definicion9_needs_noncooperative`), por las identidades de Bendixson sobre un autovector complejo— y el régimen no vacío (`definicion9_regime_exists`); a $m=2$, donde la usan la Proposición 9 y el Corolario 4, vale si y sólo si $\mathrm{disc}<0$ y $\mathrm{tr}\,J\le0$ (`definicion9_m2`), y la Proposición 9 con $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ está en el régimen (`definicion9_prop9_cycle`, `ContinuationAndRedQueenDefinitions.v`) |
| Proposición 1 | ⊢ | **el puente, la cláusula de temperatura fija y las trayectorias en el límite.** A toda $T_0>0$ los pesos son positivos, así que con una regla binaria no constante la salida blanda queda estrictamente entre $0$ y $1$ y no iguala a la dura (`proposicion1_no_fixed_temperature` de `Proposicion16GramSelfDominance.v`). ⊢ el puente mismo, para todo autómata con la numeración de vecindarios del enunciado y uniforme en configuraciones y celdas (`proposicion1_bridge` de `AutomatonBridgeSampledChain.v`), con las 256 reglas elementales sobre $\mathbb Z$ y el Juego de la Vida sobre $\mathbb Z^2$ como instancias cerradas (`proposicion1_elementary`, `proposicion1_conway`); su contenido por celda, $b(T)\to V_{i^\star}$ en cada clave cuando $T\to0^+$, es el caso one-hot de la Proposición 16(i), con $g=1$ (`proposicion1_per_cell` de `Proposicion16GramSelfDominance.v`). ⊢ por qué un *decoder* no realiza la construcción de una cabeza: una recolección ciega al contenido es afín y la regla del Juego de la Vida no lo es en el conteo (`ContentBlindHeadCannotComputeLife.v`), y una cabeza dependiente del contenido da una función de Möbius monótona del conteo (`SingleSoftmaxHeadCannotComputeLife.v`); ⊢ el margen a temperatura finita de una cabeza de recolección, que es lo que LifeGPT realiza (§2.3): la cota de la fila de la Observación 20, que acota por debajo la temperatura de fusión medida (F.6.1), y la salida es una copia salvo $(1-w_{i^\star})D$ (`SoftmaxGatherMargin.v`). ⊢ que las trayectorias coincidan en el límite. Para toda codificación de tableros reales que extienda la one-hot y sea continua en los tableros del alfabeto, con un mismo radio para todos en la distancia del supremo sobre las celdas, sea $r_{\mathrm{enc}}$ el radio que deja cada consulta a menos de $1/4$ del código one-hot. Una vez que $2m\sum_i\vert V_i\vert\,e^{-1/(2T)}$ cae bajo $r_{\mathrm{enc}}$, la trayectoria blanda queda a no más de esa cota de la dura en todo paso y toda celda (`stl_trajectory_rate`). Converge cuando $T\to0^+$, uniformemente en el número de pasos (`stl_trajectory_limit`). Hay instancias cerradas para el redondeo y, sin redondear nada, para las 256 reglas elementales con la codificación multilineal (`stl_round_trajectory_limit`, `stl_ml_trajectory_limit`). La continuidad es necesaria: con una extensión discontinua la trayectoria blanda queda bajo $1/2$ al segundo paso, a toda $T>0$, mientras la dura vale $1$ (`stl_bad_encoder_breaks_the_limit`, `Proposicion1TrajectoryLimit.v`). |
| Observación 20 | ⊢ | `gather_weight_lower_bound`, `melting_temperature` y `cooling_never_hurts` de `SoftmaxGatherMargin.v`: la cota $w_{i^\star}\ge1/(1+m\,e^{-\Delta/T})$, la condición suficiente $T\ln m\le\Delta$ y que el peso no crece con $T$, con la brecha $\Delta$ sobre cada rival como hipótesis |
| Observación 21 | ⊢ | `transcritical_frontier` y `culture_multiplier_stable` de `RateIsNotAMultiplier.v`; el segundo da la estabilidad de $u^*$ con $0<\eta(a_{\mathrm c}-m_{\mathrm c})<2$: con $a_{\mathrm c},m_{\mathrm c},\eta>0$, el multiplicador de Euler en $u=0$ supera $1$ syss $a_{\mathrm c}>m_{\mathrm c}$ syss $u^*=1-m_{\mathrm c}/a_{\mathrm c}>0$ syss $a_{\mathrm c}/m_{\mathrm c}>1$; `multipliers_sum_to_two`, los dos multiplicadores suman $2$; `multiplier_is_time_invariant` y `ratio_is_time_invariant`, el reloj no mueve ni los multiplicadores ni $R_0$; `additive_reading_is_not_time_invariant`, sí mueve $a_{\mathrm c}-m_{\mathrm c}$. La ausencia de histéresis es la equivalencia $u^*>0\iff R_0>1$ leída hacia atrás. Archivos: `RateIsNotAMultiplier.v`. |
| Proposición 3(ii) | ⊢ | existencia/unicidad del punto fijo del caso lineal bilateral (`fp_unique`, prueba libre de división), convergencia según $\vert ac\vert$ (`prop3_ii_converges_iff`: $\vert ac\vert<1$ ⟹ convergencia al punto fijo; $\vert ac\vert>1$ ⟹ divergencia; contraejemplos explícitos $(1+\mathrm{fp1},\mathrm{fp2})$ en $\vert ac\vert=1$) y la frontera excluida $ac=1$ (existe punto fijo syss $aku+kv=0$, testigo $(0,ku)$, puntos fijos en la línea $p_v=ap_u+kv$; sin punto fijo ninguna trayectoria converge, y con la línea las que arrancan fuera de ella no convergen — `Prop3iiBilateralFixedPoint.v`; `pow_lt_1_zero`/`Pow_x_infinity` importados como oráculos) — 3(i, iii–iv) arriba |
| Proposición 4 | ⊢ | sobre un Jacobiano real $D$ de dimensión $n$ cualquiera, con $\rho(D)$ el mayor módulo de sus autovalores complejos: (i) $\rho<1\Rightarrow\Vert D^t\delta\Vert_1\le Kq^t\Vert\delta\Vert_1$ con $q<1$ (`proposicion4_i`); (ii) un autovalor de módulo $>1$ da una perturbación **real** con $\Vert D^t\delta_0\Vert^2\ge m\vert\lambda\vert^{2t}$, $m>0$ (`proposicion4_ii`); (iii) las perturbaciones de órbita acotada forman un subespacio, **propio** si $\rho>1$ (`proposicion4_iii`), con el ejemplo $\mathrm{diag}(2,1)$, $\delta_0=(0,1)$ (`ex_d0_fixed`, `ex_D_eig2`); con $\rho\le1$, $\Vert D^t\delta\Vert_1\le K(t+2)^n\Vert\delta\Vert_1$ —una cota polinómica, no el grado exacto que fijan los bloques de Jordan— (`proposicion4_poly`); y el caso escalar $D=\lambda I$, donde todo autovalor es $\lambda$ (`proposicion4_scalar_case`). Por la forma triangular de Schur y una norma reescalada, sin la fórmula de Gelfand ni la forma de Jordan (`Proposicion4SpectralRadiusCriterion.v`, bloque nativo) |
| Proposición 6 | ⊢ | (i) en toda dimensión (`proposicion6_i`, `MyopicNashFirstOrder.v`); (ii) el recíproco falla en el propio juego de $-\ln Z$, cuyos estacionarios no son mínimos locales (`stationary_point_is_not_a_local_min_on_the_ray` de `ScaleRayNoMyopicNash.v`, Proposición 23), y en una silla mínima (`proposicion6_ii_saddle`); la condición de segundo orden en dimensión $n$: gradiente nulo y Hessiano definido positivo dan un mínimo local estricto de cada jugador (`proposicion6_ii_second_order_n`, `Proposicion6SecondOrder.v`, bloque nativo; para reglas escalares, `proposicion6_ii_second_order` de `MyopicNashFirstOrder.v`), por Taylor de una variable a lo largo del segmento y la compacidad de la esfera; (iii) con un contraejemplo explícito (`proposicion6_iii`) |
| Proposición 10 | ⊢ | bajo el Lema 2 que el enunciado supone: el cociente incremental de cada eje es una derivada en un punto intermedio (`p10_mean_value`), la matriz medida converge con un solo tamaño de sondeo (`p10_matrix`), y $\hat A$ y $\hat S_J$ convergen a $A$ y $S_J$ (`proposicion10_two_level_test`, `RuleSensitivityProbe.v`) |
| Observación 16 (covarianza en forma cerrada sobre claves de cubo) | ⊢ | **mecanizada, general en $n$, en el número de términos y sin hipótesis de simetría sobre la regla.** El **mecanismo** (`CharacterCovarianceUnderAttention.v`) vale para dos caracteres cualesquiera —$\mathrm{Cov}(\chi_U,\chi_W)=(\rho^{\lvert U\triangle W\rvert}-\rho^{\lvert U\rvert+\lvert W\rvert})\chi_{U\triangle W}(i^\star)$, de la que esta observación es la instancia $W=\{l\}$—, y de él sale que los caracteres de soporte **disjunto** son exactamente no correlacionados. La **instancia del *singleton*** (`DiscreteDerivativeFromCovariance.v`) da las dos mitades: $\rho^{\lvert U\setminus l\rvert}(1-\rho^2)\chi_{U\setminus l}$ si $l\in U$, y **cero** si no. El **ensamblaje** (`Observacion16ClosedForm.v`) suma por linealidad sobre la expansión de la regla, y la mitad que se anula borra exactamente los términos que $D_l$ descarta, así que la derivada discreta no se postula. Los dos eslabones hasta el objeto real también son ⊢: la **bilinealidad** de la covarianza (`rule_cov_is_the_bilinear_covariance`) y que la esperanza de cubo de la regla **entera**, definida para una función arbitraria, sea esa combinación lineal (`CubeExpectationIsLinear.v`). **⊢ también compuesta con la Observación 9**: `cube_push_response_en_el_cubo` de `CubePushResponse.v` muestra que empujar la coordenada $l$ de la consulta mueve la conducta, en los vértices, a tasa $t(1-\rho^2)(T_\rho D_l\varphi)(a)$ —con $t$ la escala de los logits del archivo, pesos $w_x\propto e^{t\langle a,x\rangle}$ y $\rho=\tanh t$—, y que el volteo del bit $l$ mide esa tasa exacta (`cube_push_response`, para toda consulta real, con $\mathbb E_a[\chi_U]=\prod_{l\in U}\tanh(ta_l)$ de `eur_fwE`). **∅** el límite de Chow a $T\to\infty$ |
| Proposición 13 | ◐ | ⊢ sólo el campo lento lineal, que incluye el de la Proposición 9, el que usa la tabla de destinos (su $\det J>0$): para todo $\dot\theta=-J\theta$ plano con $\det J>0$ cada punto $\omega$-límite de una órbita acotada es el punto fijo o está en un ciclo, que es la única solución por él (`proposicion13_linear` de `PlanarLinearNoBoundedChaos.v`, `proposicion13_prop9`); ∅ el enunciado $C^1$ general, que necesita Poincaré–Bendixson, teorema de topología planar no disponible en `Coq.Reals` |
| Proposiciones 16, 17 | ⊢ | sobre los pesos *softmax* de la Definición 2 con claves arbitrarias (la órbita entera de (iii), por inducción: `rounded_orbit_is_exact` de `RoundedOrbitExact.v`): (i) en las dos direcciones, con el «sólo si» por un testigo de dos letras que falla por la mitad de su distancia a toda temperatura (`proposicion16_i` de `Proposicion16GramSelfDominance.v`, `proposicion16_i_alphabet`) y el caso de una regla fija, donde el «sólo si» no vale (`proposicion16_fixed_rule_only_if_fails`), las claves unitarias distintas y el contraejemplo no unitario; (ii) la tasa y la cota por el bivector (`proposicion16_ii`, `proposicion16_ii_wedge`); (iii) el redondeo exacto bajo $T^\star$ (`proposicion16_iii`); la 17 entera: costo único de los acoplamientos, tasa, dominancia y sándwich (`proposicion17_i`, `proposicion17_ii`, `proposicion17_sandwich`) |
| Proposición 18 | ⊢ | sobre la cadena muestreada misma, con claves arbitrarias de brecha $g$: la ley de $Y_k$ es una suma finita sobre tableros, y de ella salen $P(Y_{k+1}\neq X_{k+1})\le P(Y_k\neq X_k)+N\varepsilon$ y $\mathbb E[d_{\text{tab}}(X_k,Y_k)]\le N\,P(Y_k\neq X_k)$ (`proposicion18_sampled_chain` de `AutomatonBridgeSampledChain.v`); de esas dos, la convergencia de $D_T$ y la cota $\frac{c}{(1-c)^2}N^2\varepsilon$ (`proposicion18_converges` de `Proposicion16GramSelfDominance.v`), con $\varepsilon(T)=(m-1)e^{-g/T}$ la masa fuera de blanco por celda (`proposicion16_offtarget_mass`) y $\varepsilon(T)\le(m-1)T/g$ (`cab_eps_linear`) |
| Lema 2 | ⊢ | desde su hipótesis: la estabilidad rápida local ya es una rama $C^1$ de puntos fijos con $\rho(D_xF)<1$, así que (i) es la regla de la cadena sobre $x^*=F(x^*;\theta)$ en un entorno y la inversión de $I-D_xF$ (`lema2_i`), también sobre la tangente de una hoja fija (`lema2_i_leaf_fixed`); (ii) los cuatro bloques (`lema2_ii_PP`, `lema2_ii_PE`, `lema2_ii_EE`, `lema2_ii_EP`), la continuidad de $J$ (`lema2_ii_C1`) y un caso que cumple las hipótesis donde $J$ no es simétrica, ni en el bloque diagonal ni en los cruzados (`lema2_J_not_symmetric`), en dimensión $n$ (`Lema2EquilibriumSensitivity.v`, bloque nativo). La función implícita no hace falta: es la ruta de la estabilidad rápida global a la local, que el lema no toma |
| Observación 6 | ⊢ | **la no-identificabilidad de $A$, y la del régimen con $G$ de rango $m$:** con una inversa a derecha $H$ de $G$ ($GH=I$), toda matriz $m\times m$ es $\Sigma=G\,D_\theta\tilde x^*$ para algún $K$ (`obs6_sigma_surjective`: para la matriz $M$ que se quiera basta $K=(I-D_xF)HM-D_\theta F$, que da $D_\theta\tilde x^*=HM$ y $\Sigma=M$), y toda parte antisimétrica se alcanza con la misma observación (`obs6_any_rotation`). La parte ⊢, bajo su propia hipótesis, con $m\ge2$ coordenadas de regla (`i1 != i2` en `observacion6_contraction`; `observacion6_A_not_identifiable` en WASM), en un solo núcleo: con $F$ contracción uniforme en $x$ en cualquier norma equivalente a la del máximo, las ramas de $\tilde F=F+K(\theta-\theta_0)$ existen, son únicas y diferenciables en $\theta_0$ sin función implícita (`contraction_fixed_exists`, `contraction_fixed_unique`, `contraction_branch_differentiable`), $I-D_xF$ es invertible por la propia contracción (`contraction_unit`), $D_\theta\tilde x^*=(I-D_xF)^{-1}(D_\theta F+K)$ recorre todas las matrices (`observacion6`, `observacion6_surjective`, `ftil_at_th0`), y dos elecciones de $K$ dan la misma observación en $\theta_0$ con $A=0$ en una y $A\neq0$ en la otra (`observacion6_contraction`, `ContractionBranchDifferentiable.v`, bloque nativo, sobre el Lema 2(i) de `Lema2EquilibriumSensitivity.v`); en WASM, desde la ecuación linealizada (`RuleSensitivityProbe.v`) |
| Observación 13 | ⊢ | bajo la lectura de muestreo que el enunciado propone: $I=H(q)$ con $q$ la ley de las letras (`observacion13_I_is_H_of_letters`), $I\le H(w)$ con igualdad si las virtudes son distintas, techo $\ln\#\{V_i\text{ distintos}\}$, alcanzado por pesos estrictamente positivos, y $0\le\ln\#\{V_i\text{ distintos}\}\le\ln\vert\mathcal A\vert$ (`EmpowermentDeterministicChannel.v`) |

---

## Referencias

1. Absil, P.-A., Mahony, R. y Andrews, B. (2005). Convergence of the iterates of descent methods for analytic cost functions. *SIAM Journal on Optimization*, 16(2), 531–547. doi:10.1137/040605266
2. Achlioptas, D., D'Souza, R. M. y Spencer, J. (2009). Explosive percolation in random networks. *Science*, 323(5920), 1453–1455. doi:10.1126/science.1167782
3. Amari, S. (2016). *Information Geometry and Its Applications*. Applied Mathematical Sciences 194. Tokio: Springer. doi:10.1007/978-4-431-55978-8
4. Ambrosetti, A. y Rabinowitz, P. H. (1973). Dual variational methods in critical point theory and applications. *Journal of Functional Analysis*, 14(4), 349–381. doi:10.1016/0022-1236(73)90051-7
5. Asllani, M. y Carletti, T. (2018). Topological resilience in non-normal networked systems. *Physical Review E*, 97(4), 042302. arXiv:1706.02703 doi:10.1103/PhysRevE.97.042302
6. Bai, S., Kolter, J. Z. y Koltun, V. (2019). Deep equilibrium models. *Advances in Neural Information Processing Systems* 32 (NeurIPS 2019). arXiv:1909.01377
7. Baillon, J.-B. y Haddad, G. (1977). Quelques propriétés des opérateurs angle-bornés et n-cycliquement monotones. *Israel Journal of Mathematics*, 26(2), 137–150. doi:10.1007/BF03007664
8. Balduzzi, D., Racanière, S., Martens, J., Foerster, J., Tuyls, K. y Graepel, T. (2018). The mechanics of n-player differentiable games. *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 354–363. arXiv:1802.05642
9. Barabási, A.-L. y Albert, R. (1999). Emergence of scaling in random networks. *Science*, 286(5439), 509–512. doi:10.1126/science.286.5439.509
10. Benaïm, M. (1999). Dynamics of stochastic approximation algorithms. En *Séminaire de Probabilités XXXIII* (J. Azéma, M. Émery, M. Ledoux y M. Yor, eds.), Lecture Notes in Mathematics 1709, 1–68. Berlín: Springer. doi:10.1007/BFb0096509
11. Bender, E. M. y Koller, A. (2020). Climbing towards NLU: on meaning, form, and understanding in the age of data. *Proceedings of the 58th Annual Meeting of the ACL*, 5185–5198. doi:10.18653/v1/2020.acl-main.463
12. Bendixson, I. (1902). Sur les racines d'une équation fondamentale. *Acta Mathematica*, 25, 359–365. doi:10.1007/BF02419030
13. Benedicks, M. y Carleson, L. (1991). The dynamics of the Hénon map. *Annals of Mathematics*, 133(1), 73–169. doi:10.2307/2944326
14. Berg, S. y col. (2026). Sexual dimorphism in the complete *Drosophila* male central nervous system connectome. *Cell*, 189(18), 5504–5526.e15. doi:10.1016/j.cell.2026.08.015 — conjunto de datos **MaleCNS v1.0**, Janelia FlyEM, publicado 2026-06-08, licencia CC-BY, `gs://flyem-male-cns/v1.0/` (male-cns.janelia.org).
15. Berkovich, J. A. y Buehler, M. J. (2025). LifeGPT: topology-agnostic generative pretrained transformer model for cellular automata. *npj Artificial Intelligence*, 1, 23. doi:10.1038/s44387-025-00014-w
16. Berlin, I. (1958). *Two Concepts of Liberty: An Inaugural Lecture delivered before the University of Oxford on 31 October 1958*. Oxford: Clarendon Press. Reimpresión citada por paginación: Berlin, I. (2002). *Liberty* (ed. H. Hardy). Oxford: Oxford University Press, pp. 166–217. ISBN 9780199249893. doi:10.1093/019924989X.001.0001
17. Berrut, J.-P. y Trefethen, L. N. (2004). Barycentric Lagrange interpolation. *SIAM Review*, 46(3), 501–517. doi:10.1137/S0036144502417715
18. Black, H. S. (1934). Stabilized feed-back amplifiers. *Bell System Technical Journal*, 13(1), 1–18. doi:10.1002/j.1538-7305.1934.tb00652.x
19. Borkar, V. S. (1997). Stochastic approximation with two time scales. *Systems & Control Letters*, 29(5), 291–294. doi:10.1016/S0167-6911(97)90015-3
20. Borkar, V. S. (2002). On the lock-in probability of stochastic approximation. *Combinatorics, Probability and Computing*, 11(1), 11–20. doi:10.1017/S0963548301004953
21. Borkar, V. S. (2008). *Stochastic Approximation: A Dynamical Systems Viewpoint*. Cambridge: Cambridge University Press. ISBN 978-0-521-51592-4
22. Borkar, V. S. (2025). Stochastic approximation with two time scales: the general case. *Stochastic Processes and their Applications*, 190, 104759. doi:10.1016/j.spa.2025.104759
23. Borkar, V. S. y Meyn, S. P. (2000). The O.D.E. method for convergence of stochastic approximation and reinforcement learning. *SIAM Journal on Control and Optimization*, 38(2), 447–469. doi:10.1137/S0363012997331639
24. Borondo, J., Borondo, F., Rodríguez-Sickert, C. y Hidalgo, C. A. (2014). To each according to its degree: the meritocracy and topocracy of embedded markets. *Scientific Reports*, 4, 3784. doi:10.1038/srep03784
25. Brehmer, J., de Haan, P., Behrends, S. y Cohen, T. (2023). Geometric algebra transformer. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). arXiv:2305.18415
26. Bresnahan, T. F. (1981). Duopoly models with consistent conjectures. *American Economic Review*, 71(5), 934–945. RePEc:aea:aecrev:v:71:y:1981:i:5:p:934-45
27. Bresnahan, T. F. (1982). The oligopoly solution concept is identified. *Economics Letters*, 10(1–2), 87–92. doi:10.1016/0165-1765(82)90121-5
28. Bricken, T., Templeton, A., Batson, J., Chen, B., Jermyn, A. et al. (2023). Towards monosemanticity: decomposing language models with dictionary learning. *Transformer Circuits Thread*. transformer-circuits.pub/2023/monosemantic-features
29. Bridle, J. S. (1990). Probabilistic interpretation of feedforward classification network outputs, with relationships to statistical pattern recognition. En *Neurocomputing: Algorithms, Architectures and Applications*, F. Fogelman Soulié y J. Hérault (eds.), NATO ASI Series F68, 227–236. Berlín: Springer. doi:10.1007/978-3-642-76153-9_28
30. Brouwer, L. E. J. (1911). Über Abbildung von Mannigfaltigkeiten. *Mathematische Annalen*, 71(1), 97–115. doi:10.1007/BF01456931
31. Carse, J. P. (1986). *Finite and Infinite Games*. Nueva York: The Free Press. ISBN 978-1-4767-3171-1
32. Carter, I. (1999). *A Measure of Freedom*. Oxford: Oxford University Press. ISBN 0-19-829453-0. doi:10.1093/0198294530.001.0001
33. Chen, Z. (2026). On the interpolation effect of score smoothing in diffusion models. *Proceedings of the 14th International Conference on Learning Representations (ICLR 2026)*. arXiv:2502.19499
34. Cohen, M. A. y Grossberg, S. (1983). Absolute stability of global pattern formation and parallel memory storage by competitive neural networks. *IEEE Transactions on Systems, Man, and Cybernetics*, SMC-13(5), 815–826. doi:10.1109/TSMC.1983.6313075
35. Cook, S. J., Jarrell, T. A., Brittin, C. A. y col. (2019). Whole-animal connectomes of both *Caenorhabditis elegans* sexes. *Nature*, 571, 63–71. doi:10.1038/s41586-019-1352-7
36. Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40. doi:10.25088/ComplexSystems.15.1.1
37. Csiszár, I. (1975). I-divergence geometry of probability distributions and minimization problems. *The Annals of Probability*, 3(1), 146–158. doi:10.1214/aop/1176996454
38. Culik, K., II y Yu, S. (1988). Undecidability of CA classification schemes. *Complex Systems*, 2(2), 177–190. complex-systems.com/abstracts/v02_i02_a02/
39. Dahlquist, G. (1958). Stability and error bounds in the numerical integration of ordinary differential equations. Tesis doctoral, Uppsala. Open Library: OL5962678W
40. Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press. ISBN 0-19-857519-X
41. Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511. doi:10.1098/rspb.1979.0081
42. Dieckmann, U. y Law, R. (1996). The dynamical theory of coevolution: a derivation from stochastic ecological processes. *Journal of Mathematical Biology*, 34(5-6), 579–612. doi:10.1007/BF02409751
43. Diekmann, O., Heesterbeek, J. A. P. y Metz, J. A. J. (1990). On the definition and the computation of the basic reproduction ratio $R_0$ in models for infectious diseases in heterogeneous populations. *Journal of Mathematical Biology*, 28, 365–382. doi:10.1007/BF00178324
44. Diekmann, O., Heesterbeek, J. A. P. y Roberts, M. G. (2010). The construction of next-generation matrices for compartmental epidemic models. *Journal of the Royal Society Interface*, 7(47), 873–885. doi:10.1098/rsif.2009.0386
45. Doran, C. y Lasenby, A. (2003). *Geometric Algebra for Physicists*. Cambridge: Cambridge University Press. ISBN 0-521-48022-1. doi:10.1017/CBO9780511807497
46. Du, S. S., Hu, W. y Lee, J. D. (2018). Algorithmic regularization in learning deep homogeneous models: layers are automatically balanced. *Advances in Neural Information Processing Systems* 31 (NeurIPS 2018). arXiv:1806.00900
47. Efron, B. (2011). Tweedie's formula and selection bias. *Journal of the American Statistical Association*, 106(496), 1602–1614. doi:10.1198/jasa.2011.tm11181
48. Elaydi, S. (2005). *An Introduction to Difference Equations* (3.ª ed.). Nueva York: Springer. doi:10.1007/0-387-27602-5
49. Elhage, N., Nanda, N., Olsson, C., Joseph, N., Mann, B., Askell, A. et al. (2021). A mathematical framework for transformer circuits. *Transformer Circuits Thread*. transformer-circuits.pub/2021/framework/index.html
50. Feigenbaum, M. J. (1978). Quantitative universality for a class of nonlinear transformations. *Journal of Statistical Physics*, 19(1), 25–52. doi:10.1007/BF01020332
51. Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control*, 21–22. Math-Net.Ru: at12624, at12665, at12149, at12179
52. Fenichel, N. (1972). Persistence and smoothness of invariant manifolds for flows. *Indiana University Mathematics Journal*, 21(3), 193–226. doi:10.1512/iumj.1972.21.21017
53. Ferns, N., Panangaden, P. y Precup, D. (2004). Metrics for finite Markov decision processes. *Proceedings of UAI 2004*, 162–169. arXiv:1207.4114
54. Fiez, T., Chasnov, B. y Ratliff, L. J. (2020). Implicit learning dynamics in Stackelberg games: equilibria characterization, convergence analysis, and empirical study. *Proceedings of the 37th International Conference on Machine Learning*, PMLR 119, 3133–3144. proceedings.mlr.press/v119/fiez20a.html
55. Foerster, J., Chen, R. Y., Al-Shedivat, M., Whiteson, S., Abbeel, P. y Mordatch, I. (2018). Learning with opponent-learning awareness. *Proceedings of the 17th International Conference on Autonomous Agents and MultiAgent Systems (AAMAS)*, 122–130. arXiv:1709.04326
56. Forssell, U. y Ljung, L. (1999). Closed-loop identification revisited. *Automatica*, 35(7), 1215–1241. doi:10.1016/S0005-1098(99)00022-9
57. Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138. doi:10.1038/nrn2787
58. Fruchart, M., Hanai, R., Littlewood, P. B. y Vitelli, V. (2021). Non-reciprocal phase transitions. *Nature*, 592, 363–369. doi:10.1038/s41586-021-03375-9
59. Gardner, M. (1970). Mathematical Games: the fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123. doi:10.1038/scientificamerican1070-120
60. Geritz, S. A. H., Kisdi, É., Meszéna, G. y Metz, J. A. J. (1998). Evolutionarily singular strategies and the adaptive growth and branching of the evolutionary tree. *Evolutionary Ecology*, 12(1), 35–57. doi:10.1023/A:1006554906681
61. Geshkovski, B., Letrouit, C., Polyanskiy, Y. y Rigollet, P. (2023a). The emergence of clusters in self-attention dynamics. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). doi:10.52202/075280-2493, arXiv:2305.05465
62. Geshkovski, B., Letrouit, C., Polyanskiy, Y. y Rigollet, P. (2023b). A mathematical perspective on Transformers. *Bulletin of the American Mathematical Society*, 62(3) (2025), 427–479. doi:10.1090/bull/1863, arXiv:2312.10794
63. Gilpin, W. (2019). Cellular automata as convolutional neural networks. *Physical Review E*, 100(3), 032402. arXiv:1809.02942 doi:10.1103/PhysRevE.100.032402
64. Grattarola, D., Livi, L. y Alippi, C. (2021). Learning graph cellular automata. *Advances in Neural Information Processing Systems*, 34, 20983–20994. arXiv:2110.14237
65. Gurnee, W., Sofroniew, N., Pearce, A., Piotrowski, M., Kauvar, I. et al. (2026). Verbalizable representations form a global workspace in language models. *Transformer Circuits Thread*. transformer-circuits.pub/2026/workspace/index.html
66. Gödel, K. (1931). Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I. *Monatshefte für Mathematik und Physik*, 38, 173–198. doi:10.1007/BF01700692
67. Hatamizadeh, A., Choi, Y. y Kautz, J. (2026). Gated DeltaNet-2: decoupling erase and write in linear attention. *arXiv preprint*. arXiv:2605.22791
68. Hautus, M. L. J. (1969). Controllability and observability conditions of linear autonomous systems. *Indagationes Mathematicae* (Proc. Nederl. Akad. Wetensch., Ser. A), 72(5), 443–448.
69. Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *Proceedings of the National Academy of Sciences*, 106(26), 10570–10575. doi:10.1073/pnas.0900943106
70. Hidalgo, C. A., Klinger, B., Barabási, A.-L. y Hausmann, R. (2007). The product space conditions the development of nations. *Science*, 317(5837), 482–487. doi:10.1126/science.1144581
71. Hopfield, J. J. (1984). Neurons with graded response have collective computational properties like those of two-state neurons. *Proceedings of the National Academy of Sciences*, 81(10), 3088–3092. doi:10.1073/pnas.81.10.3088
72. Horn, R. A. y Johnson, C. R. (1991). *Topics in Matrix Analysis*. Cambridge: Cambridge University Press. doi:10.1017/CBO9780511840371
73. Isaacs, R. (1965). *Differential Games*. Nueva York: Wiley. ISBN 0-471-42860-4
74. Jakobson, M. V. (1981). Absolutely continuous invariant measures for one-parameter families of one-dimensional maps. *Communications in Mathematical Physics*, 81(1), 39–88. doi:10.1007/BF01941800
75. Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630. doi:10.1103/PhysRev.106.620
76. Ji, Z. (2026). CliffordNet: all you need is geometric algebra. *arXiv preprint*. arXiv:2601.06793
77. Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136. doi:10.2307/2967618
78. Kalman, R. E. (1960). On the general theory of control systems. *Proceedings of the First International Congress of the International Federation of Automatic Control*, Moscú, 491–502. doi:10.1016/S1474-6670(17)70094-8
79. Kalman, R. E. (1963). Mathematical description of linear dynamical systems. *SIAM Journal on Control*, 1(2), 152–192. doi:10.1137/0301010
80. Katharopoulos, A., Vyas, A., Pappas, N. y Fleuret, F. (2020). Transformers are RNNs: fast autoregressive transformers with linear attention. *Proceedings of the 37th International Conference on Machine Learning*, PMLR 119, 5156–5165. arXiv:2006.16236
81. Khalil, H. K. (2002). *Nonlinear Systems* (3ª ed.). Upper Saddle River: Prentice Hall. ISBN 978-0-13-067389-3
82. Kiefer, J. y Wolfowitz, J. (1952). Stochastic estimation of the maximum of a regression function. *Annals of Mathematical Statistics*, 23(3), 462–466. doi:10.1214/aoms/1177729392
83. Klyubin, A. S., Polani, D. y Nehaniv, C. L. (2005). Empowerment: a universal agent-centric measure of control. *2005 IEEE Congress on Evolutionary Computation*, vol. 1, 128–135. doi:10.1109/CEC.2005.1554676
84. Kobayashi, S., Akram, Y. y von Oswald, J. (2024). Weight decay induces low-rank attention layers. *Advances in Neural Information Processing Systems* 37 (NeurIPS 2024), 4481–4510. doi:10.52202/079017-0146. arXiv:2410.23819
85. Krasnosel'skii, M. A. (1955). Two remarks on the method of successive approximations. *Uspekhi Matematicheskikh Nauk*, 10(1), 123–127. Math-Net.Ru: rm7954
86. Kripke, S. A. (1982). *Wittgenstein on Rules and Private Language*. Cambridge, MA: Harvard University Press. ISBN 978-0-674-95401-4
87. Krstić, M. y Wang, H.-H. (2000). Stability of extremum seeking feedback for general nonlinear dynamic systems. *Automatica*, 36(4), 595–601. doi:10.1016/S0005-1098(99)00183-1
88. Kubo, R. (1957). Statistical-mechanical theory of irreversible processes. I. General theory and simple applications to magnetic and conduction problems. *Journal of the Physical Society of Japan*, 12(6), 570–586. doi:10.1143/JPSJ.12.570
89. Kunin, D., Sagastuy-Brena, J., Ganguli, S., Yamins, D. L. K. y Tanaka, H. (2021). Neural mechanics: symmetry and broken conservation laws in deep learning dynamics. *International Conference on Learning Representations (ICLR 2021)*. arXiv:2012.04728
90. Kuznetsov, Yu. A. (2004). *Elements of Applied Bifurcation Theory* (3ª ed.). Applied Mathematical Sciences 112. Nueva York: Springer. doi:10.1007/978-1-4757-3978-7
91. Kwon, J., Dotson, C., Chen, Y. y Xie, Z. (2024). Two-timescale linear stochastic approximation: constant stepsizes go a long way. *arXiv preprint*. arXiv:2410.13067
92. Lanford, O. E., III (1982). A computer-assisted proof of the Feigenbaum conjectures. *Bulletin of the AMS (N.S.)*, 6(3), 427–434. doi:10.1090/S0273-0979-1982-15008-X
93. Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37. doi:10.1016/0167-2789(90)90064-V
94. Larsen, K. G. y Skou, A. (1991). Bisimulation through probabilistic testing. *Information and Computation*, 94(1), 1–28. doi:10.1016/0890-5401(91)90030-6
95. Lau, L. J. (1982). On identifying the degree of competitiveness from industry price and output data. *Economics Letters*, 10(1–2), 93–99. doi:10.1016/0165-1765(82)90122-7
96. Letcher, A., Foerster, J., Balduzzi, D., Rocktäschel, T. y Whiteson, S. (2019). Stable opponent shaping in differentiable games. *International Conference on Learning Representations (ICLR)*. arXiv:1811.08469
97. Levenshtein, V. I. (1966). Binary codes capable of correcting deletions, insertions, and reversals. *Soviet Physics Doklady*, 10(8), 707–710. Original ruso: *Doklady Akademii Nauk SSSR*, 163(4) (1965), 845–848, Math-Net.Ru: dan31411
98. Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
99. Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
100. Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen (rev. *Littlewood's Miscellany*, Cambridge University Press, 1986). ISBN 0-521-33702-X
101. Liu, J., Elflein, S., Litany, O., Gojcic, Z. y Li, R. (2026). Test-time training with KV binding is secretly linear attention. *Proceedings of the 43rd International Conference on Machine Learning (ICML 2026)*. arXiv:2602.21204
102. Lozinskii, S. M. (1958–59). Error estimate for numerical integration of ordinary differential equations. *Izvestiya Vysshikh Uchebnykh Zavedenii. Matematika*, 1958, n.º 5, 52–90. Math-Net.Ru: ivm2980
103. MacFarlane, A. G. J. y Postlethwaite, I. (1977). The generalized Nyquist stability criterion and multivariable root loci. *International Journal of Control*, 25(1), 81–127. doi:10.1080/00207177708922217
104. Mann, W. R. (1953). Mean value methods in iteration. *Proceedings of the American Mathematical Society*, 4(3), 506–510. doi:10.1090/S0002-9939-1953-0054846-3
105. Marcotte, S., Gribonval, R. y Peyré, G. (2025). Transformative or Conservative? Conservation laws for ResNets and Transformers. *ICML 2025* (PMLR 267). arXiv:2506.06194. doi:10.48550/arXiv.2506.06194
106. Mazumdar, E., Ratliff, L. J. y Sastry, S. S. (2020). On gradient-based learning in continuous games. *SIAM Journal on Mathematics of Data Science*, 2(1), 103–131. doi:10.1137/18M1231298
107. Meng, K., Bau, D., Andonian, A. y Belinkov, Y. (2022). Locating and editing factual associations in GPT. *Advances in Neural Information Processing Systems* 35 (NeurIPS 2022). arXiv:2202.05262
108. Merrill, W. y Sabharwal, A. (2023). The parallelism tradeoff: limitations of log-precision transformers. *Transactions of the ACL*, 11, 531–545. doi:10.1162/tacl_a_00562
109. Mertikopoulos, P., Papadimitriou, C. H. y Piliouras, G. (2018). Cycles in adversarial regularized learning. *Proceedings of the 29th Annual ACM-SIAM Symposium on Discrete Algorithms (SODA 2018)*. doi:10.1137/1.9781611975031.172, arXiv:1709.02738
110. Mescheder, L., Geiger, A. y Nowozin, S. (2018). Which training methods for GANs do actually converge? *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 3481–3490. arXiv:1801.04406
111. Mescheder, L., Nowozin, S. y Geiger, A. (2017). The numerics of GANs. *Advances in Neural Information Processing Systems (NeurIPS)*, 30. arXiv:1705.10461
112. Milner, R. (1989). *Communication and Concurrency*. Hemel Hempstead: Prentice Hall. ISBN 978-0-13-114984-7
113. Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130. arXiv:adap-org/9303003
114. Monderer, D. y Shapley, L. S. (1996). Potential games. *Games and Economic Behavior*, 14(1), 124–143. doi:10.1006/game.1996.0044
115. Mordvintsev, A., Randazzo, E., Niklasson, E. y Levin, M. (2020). Growing neural cellular automata. *Distill*, 5(2), e23. doi:10.23915/distill.00023
116. Neubert, M. G. y Caswell, H. (1997). Alternatives to resilience for measuring the responses of ecological systems to perturbations. *Ecology*, 78(3), 653–665. doi:10.1890/0012-9658(1997)078[0653:ATRFMT]2.0.CO;2
117. Nyquist, H. (1932). Regeneration theory. *Bell System Technical Journal*, 11(1), 126–147. doi:10.1002/j.1538-7305.1932.tb02344.x
118. O'Donnell, R. (2014). *Analysis of Boolean Functions*. Cambridge: Cambridge University Press. doi:10.1017/CBO9781139814782
119. Opial, Z. (1967). Weak convergence of the sequence of successive approximations for nonexpansive mappings. *Bulletin of the American Mathematical Society*, 73(4), 591–597. doi:10.1090/S0002-9904-1967-11761-0
120. Oseledets, V. I. (1968). A multiplicative ergodic theorem. Lyapunov characteristic numbers for dynamical systems. *Transactions of the Moscow Mathematical Society*, 19, 197–231. Math-Net.Ru: mmo214
121. Page, L., Brin, S., Motwani, R. y Winograd, T. (1999). *The PageRank Citation Ranking: Bringing Order to the Web*. Stanford InfoLab Technical Report 1999-66. http://ilpubs.stanford.edu:8090/422/
122. Park, D. (1981). Concurrency and automata on infinite sequences. En *Theoretical Computer Science (5th GI-Conference)*, LNCS 104, 167–183. Berlín: Springer. doi:10.1007/BFb0017309
123. Parr, T., Pezzulo, G. y Friston, K. (2025). Beyond Markov: transformers, memory, and attention. *Cognitive Neuroscience*. doi:10.1080/17588928.2025.2484485
124. Pattanaik, P. K. y Xu, Y. (1990). On ranking opportunity sets in terms of freedom of choice. *Recherches Économiques de Louvain*, 56(3-4), 383–390. doi:10.1017/S0770451800043955
125. Pimm, S. L. (1984). The complexity and stability of ecosystems. *Nature*, 307, 321–326. doi:10.1038/307321a0
126. Plomp, R. y Levelt, W. J. M. (1965). Tonal consonance and critical bandwidth. *The Journal of the Acoustical Society of America*, 38(4), 548–560. doi:10.1121/1.1909741
127. Popoviciu, T. (1935). Sur les équations algébriques ayant toutes leurs racines réelles. *Mathematica (Cluj)*, 9, 129–145. ictp.acad.ro/on-algebraic-equations-having-all-their-roots-real/
128. Price, G. R. (1970). Selection and covariance. *Nature*, 227, 520–521. doi:10.1038/227520a0
129. Pustejovsky, J. (2026). Toward a functional geometric algebra for natural language semantics. *arXiv preprint*. arXiv:2604.25902
130. Pérez, J., Barceló, P. y Marinković, J. (2021). Attention is Turing-complete. *Journal of Machine Learning Research*, 22(75), 1–35. (Versión previa: arXiv:1901.03429, 2019.)
131. Ramsauer, H., Schäfl, B., Lehner, J., Seidl, P., Widrich, M., Gruber, L. et al. (2020). Hopfield networks is all you need. *arXiv preprint*. arXiv:2008.02217
132. Ratliff, L. J., Burden, S. A. y Sastry, S. S. (2016). On the characterization of local Nash equilibria in continuous games. *IEEE Transactions on Automatic Control*, 61(8), 2301–2307. doi:10.1109/TAC.2016.2583518
133. Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press. ISBN 978-0-910286-09-1
134. Rosen, J. B. (1965). Existence and uniqueness of equilibrium points for concave N-person games. *Econometrica*, 33(3), 520–534. doi:10.2307/1911749
135. Ruhe, D., Brandstetter, J. y Forré, P. (2023). Clifford group equivariant neural networks. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023). arXiv:2305.11141
136. Rutten, J. J. M. M. (2000). Universal coalgebra: a theory of systems. *Theoretical Computer Science*, 249(1), 3–80. doi:10.1016/S0304-3975(00)00056-6
137. Salge, C., Glackin, C. y Polani, D. (2014). Empowerment — an introduction. En M. Prokopenko (ed.), *Guided Self-Organization: Inception*, 67–114. Berlín: Springer. arXiv:1310.1863 doi:10.1007/978-3-642-53734-9_4
138. Sarkar, D. y Aggarwal, V. (2026). Nonlinear two-time-scale stochastic approximation: a sharp phase transition and how to beat it. *arXiv preprint*. arXiv:2606.14488
139. Sato, Y. y Crutchfield, J. P. (2003). Coupled replicator equations for the dynamics of learning in multiagent systems. *Physical Review E*, 67(1), 015206(R). doi:10.1103/PhysRevE.67.015206
140. Savcisens, G., Eliassi-Rad, T., Hansen, L. K., Mortensen, L. H., Lilleholt, L., Rogers, A., Zettler, I. y Lehmann, S. (2024). Using sequences of life-events to predict human lives. *Nature Computational Science*, 4(1), 43–56. doi:10.1038/s43588-023-00573-5
141. Scheffer, M., Bascompte, J., Brock, W. A., Brovkin, V., Carpenter, S. R., Dakos, V., Held, H., van Nes, E. H., Rietkerk, M. y Sugihara, G. (2009). Early-warning signals for critical transitions. *Nature*, 461, 53–59. doi:10.1038/nature08227
142. Schelling, T. C. (1960). *The Strategy of Conflict*. Cambridge, MA: Harvard University Press. ISBN 978-0-674-84031-7
143. Sen, A. (1985). *Commodities and Capabilities*. Amsterdam: North-Holland. ISBN 0-444-87730-2
144. Sen, A. (1992). *Inequality Reexamined*. Oxford: Clarendon Press / Cambridge, MA: Harvard University Press. ISBN 0-19-828334-2
145. Sethares, W. A. (2005). *Tuning, Timbre, Spectrum, Scale* (2ª ed.). Londres: Springer. ISBN 978-1-85233-797-1
146. Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656. doi:10.1002/j.1538-7305.1948.tb01338.x
147. Shen, H. y Chen, T. (2022). A single-timescale analysis for stochastic approximation with multiple coupled sequences. *Advances in Neural Information Processing Systems* 35 (NeurIPS 2022). arXiv:2206.10414
148. Sipper, M. (1997). *Evolution of Parallel Cellular Machines: The Cellular Programming Approach*. LNCS 1194. Berlín: Springer. ISBN 978-3-540-62613-8
149. Srebro, N., Rennie, J. D. M. y Jaakkola, T. S. (2005). Maximum-margin matrix factorization. *Advances in Neural Information Processing Systems* 17 (NIPS 2004), 1329–1336. papers.nips.cc/paper_files/paper/2004/hash/e0688d13958a19e087e123148555e4b4-Abstract.html
150. Sugden, R. (1993). Welfare, resources, and capabilities: a review of *Inequality Reexamined* by Amartya Sen. *Journal of Economic Literature*, 31(4), 1947–1962. RePEc:aea:jeclit:v:31:y:1993:i:4:p:1947-62
151. Sugden, R. (1998). The metric of opportunity. *Economics and Philosophy*, 14(2), 307–337. doi:10.1017/S0266267100003874
152. Tesfaldet, M., Nowrouzezahrai, D. y Pal, C. (2022). Attention-based neural cellular automata. *Advances in Neural Information Processing Systems*, 35. doi:10.52202/068431-0593, arXiv:2211.01233
153. Teuscher, C. (2022). Revisiting the edge of chaos: again? *BioSystems*, 218, 104693. doi:10.1016/j.biosystems.2022.104693
154. Theocharis, R. D. (1960). On the stability of the Cournot solution on the oligopoly problem. *The Review of Economic Studies*, 27(2), 133–134. doi:10.2307/2296135
155. Turing, A. M. (1936/37). On computable numbers, with an application to the Entscheidungsproblem. *Proceedings of the London Mathematical Society*, s2-42(1), 230–265. doi:10.1112/plms/s2-42.1.230
156. Van Hees, M. (1998). On the analysis of negative freedom. *Theory and Decision*, 45(2), 175–197. doi:10.1023/A:1004938512267
157. Van Hees, M. (2004). Freedom of choice and diversity of options: some difficulties. *Social Choice and Welfare*, 22(1), 253–266. doi:10.1007/s00355-003-0285-z
158. Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30. mn.uio.no/cees/english/services/van-valen/evolutionary-theory/volume-1/vol-1-no-1-pages-1-30-l-van-valen-a-new-evolutionary-law.pdf
159. Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30. arXiv:1706.03762
160. Wagner, R. A. y Fischer, M. J. (1974). The string-to-string correction problem. *Journal of the ACM*, 21(1), 168–173. doi:10.1145/321796.321811
161. Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186. doi:10.1214/aoms/1177731118
162. Wald, A. y Wolfowitz, J. (1948). Optimum character of the sequential probability ratio test. *Annals of Mathematical Statistics*, 19(3), 326–339. doi:10.1214/aoms/1177730197
163. Weinberger, N. y Shayevitz, O. (2018/2019). Self-predicting Boolean functions. *Presentado en ITA 2018 e ISIT 2018*. arXiv:1801.04103
164. Winding, M. y col. (2023). The connectome of an insect brain. *Science*, 379(6636), eadd9330. doi:10.1126/science.add9330 — matrices de adyacencia de *Supplementary Data S1*.
165. Winston, E. y Kolter, J. Z. (2020). Monotone operator equilibrium networks. *Advances in Neural Information Processing Systems* 33 (NeurIPS 2020). arXiv:2006.08591
166. Wittgenstein, L. (1953). *Philosophical Investigations* (trad. G. E. M. Anscombe). Oxford: Blackwell. (4ª ed.: ISBN 978-1-4051-5928-9)
167. Wolfram, S. (1983). Statistical mechanics of cellular automata. *Reviews of Modern Physics*, 55(3), 601–644. doi:10.1103/RevModPhys.55.601
168. Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D*, 10(1–2), 1–35. doi:10.1016/0167-2789(84)90245-8
169. Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media. ISBN 1-57955-008-8
170. Wolfram, S. (2026). Games between programs: the ruliology of competition. *Blog post, no revisado por pares*, 28 de junio de 2026. writings.stephenwolfram.com/2026/06/games-between-programs-the-ruliology-of-competition/
171. Wolfram, S. (2026). Towards a theory of bugs: the ruliology of the unexpected. *Blog post, no revisado por pares*, 21 de julio de 2026. writings.stephenwolfram.com/2026/07/towards-a-theory-of-bugs-the-ruliology-of-the-unexpected/
172. Wolpert, D. H. y Macready, W. G. (1997). No free lunch theorems for optimization. *IEEE Transactions on Evolutionary Computation*, 1(1), 67–82. doi:10.1109/4235.585893
173. Wolpert, D. H. y Macready, W. G. (2005). Coevolutionary free lunches. *IEEE Transactions on Evolutionary Computation*, 9(6), 721–735. doi:10.1109/TEVC.2005.856205
174. Yang, A., Strobl, L., Chiang, D. y Angluin, D. (2024). Simulating hard attention using soft attention. *arXiv preprint*. arXiv:2412.09925
175. Zhai, S., Likhomanenko, T., Littwin, E., Busbridge, D., Ramapuram, J., Zhang, Y., Gu, J. y Susskind, J. M. (2023). Stabilizing transformer training by preventing attention entropy collapse. *Proceedings of the 40th International Conference on Machine Learning*, PMLR 202, 40770–40803. arXiv:2303.06296
176. Zhang, S. et al. (2024/2025). Intelligence at the edge of chaos. *International Conference on Learning Representations* (ICLR 2025). arXiv:2410.02536
177. Zhou, C., Li, H., Liu, Y., Lin, J., Ge, D. y Ye, Y. (2026). OSDN: improving delta rule with provable online preconditioning in linear attention. *arXiv preprint*. arXiv:2605.13473
178. Ziyin, L. (2024). Symmetry induces structure and constraint of learning. *Proceedings of the 41st International Conference on Machine Learning*, PMLR 235, 62847–62866. arXiv:2309.16932

## Material suplementario

Cada número citado como «regenerable» o «verificable» tiene aquí su guion, y su artefacto cuando el
guion lo escribe. Es el
único lugar donde la prosa nombra rutas del repositorio, aparte de las imágenes de las Figuras 1 y 2:

- **Verificación mecánica en Coq** (Apéndice O): el detalle archivo por archivo — qué prueba
  cada resultado, con qué hipótesis — vive en `sources/coq-verification-table.md`; el
  código fuente en `coq/theories/`.
- **Desarrollo completo de Apéndice H** (H.5–H.7, H.8, condensados en el cuerpo del
  apéndice a su enunciado y alcance): `sources/apendice-h-detalles-2026-08-31.md`.
- **Figura 2** (los cuatro regímenes de Wolfram): `analysis/fig_ca_regimes.py`.
- **El protocolo de la Proposición 10, ejecutado** (K.11: $\widehat A$ contra la forma cerrada de la Proposición 9): `analysis/k11_protocol.py` →
  `artifacts/k11_protocol.json`.
- **El *glider* empujado** (§2.3: ninguna perturbación de una celda que lo toca lo deja volver): `analysis/glider_push.py`.
- **Apéndice J** (la instancia *softmax* leída, el *Lewin-former*):
  `analysis/lewin_former.py`, `analysis/run_sweep.py` (la lectura inflada que rompe la prueba:
  `test_blind_reading_misses_the_spectrum`), los datos de barrido en
  `artifacts/lewin_sweep_lambda_prime.json` y `artifacts/lewin_sweep_mu_prime.json`, y la versión
  interactiva, que se **genera** con `analysis/build_lewin_lab.py` (el HTML resultante es un producto de build y por eso no vive en el repositorio).
- **Apéndice L.4** (el contraejemplo en $n=5$ a las dos lecturas, con certificado en
  aritmética exacta): `analysis/usp_small_counterexample.py`.
- **La banda de $T_c=\sigma_{\min}(C)$ sobre sustrato externo** (§5, fila «repertorio
  compartido no implica identidad compartida»; Apéndice K.13): `analysis/connectome_probe.py`
  y `analysis/connectome_tc_probe.py`, con los artefactos
  `artifacts/connectome_tc_probe.json` (gusano y larva completos) y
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
- **Apéndice F.6 y Proposición 21** (el puente autómata→atención, verificado numéricamente;
  la identidad del operador de ruido y sus dos consecuencias): `analysis/ca_bridge_sweep.py`,
  `analysis/ca_bridge_general_neighborhood.py` y `analysis/ca_bridge_noise_operator.py`, con
  sus salidas en `artifacts/ca_bridge_sweep.json`, `artifacts/ca_bridge_general_neighborhood.json`
  y `artifacts/ca_bridge_noise_operator.json`. La mitad de positividad de (ii) está mecanizada
  en `coq/theories/Proposicion21RuidoPositividad.v`, con las cotas de $\tanh$ de
  `coq/theories/RelaxationGlobalContraction.v`. El barrido de nivel de Fourier promedio —cuya lectura como criterio está
  refutada (Apéndice L.4)— y el Corolario 6 (cierre de
  Apéndice L.4): `analysis/balanced_rule_level_distribution.py`,
  `artifacts/balanced_rule_level_distribution.json`,
  `analysis/coordinate_separable_rules.py`, `artifacts/coordinate_separable_rules.json`.
  La forma cerrada de la covarianza sobre las claves de cubo (Observación 16) y su límite
  de Chow: `analysis/covarianza_fourier_cubo.py`. La identidad influencia = tasa de
  *damage spreading*, sobre las 256 reglas: `analysis/influencia_damage_spreading.py`.
  La lectura de canal binario simétrico: `analysis/noise_operator_bsc_channel.py`,
  `artifacts/noise_operator_bsc_channel.json`. El Corolario 6 a $n$ general (verificado
  $n=9,15$): `analysis/corolario6_general_n.py`, `artifacts/corolario6_general_n.json`. Su
  instancia Regla 30, $T=2$: `coq/theories/Corolario6InstanciaRegla30.v`, sobre
  `coq/theories/Proposicion21iInstanciaRegla30.v`.
- **Apéndice N, ítem 1** (el gap espectral de la cadena de Markov de co-adaptación de reglas, la
  ruta discreta candidata para el Teorema 1): `analysis/rule_coadaptation_spectral_gap.py`,
  con su salida en `artifacts/rule_coadaptation_spectral_gap.json`. El barrido de la capa rápida
  con paso constante y con paso decreciente (ítem 1(a)): `analysis/h1_exploration.py`, que imprime
  sus tablas y no escribe artefacto.
- **La medición de $\gamma$ con perilla de esfuerzo** (Apéndice J, §4.6): `analysis/gamma_two_level.py` →
  `artifacts/gamma_two_level.json`, guarda `test_gamma_measurement_matches_the_artifact`.
- **El juego saciado de dos jugadores** (§5; Apéndices K.4 y K.13: la multiestabilidad 7/24,
  los certificados de bola en las 24 instancias, el retardo y la copia lenta —144 de 144—, la
  temperatura crítica y su ley de amplitud): `analysis/delay_general_softmax.py` →
  `artifacts/delay_general_softmax.json`.
- **El retardo y el eje de signo** (Apéndice K.13: el barrido de bloques escalares, $30\,\%$ contra $0$):
  `analysis/delay_sign_axis_sweep.py` → `artifacts/delay_sign_axis_sweep.json`.
- **Los bancos de conectoma en el juego saciado** (Apéndice K.13: multiestabilidad y retardo sobre
  pares de cableado medido): `analysis/bank_pairs_probe.py` → `artifacts/bank_pairs_probe.json`.
- **El presupuesto del cruce** (Apéndice J: el desplazamiento del cruce medido contra su presupuesto):
  `analysis/crossing_budget.py` → `artifacts/lewin_crossing_budget.json`.
- **Proposición 24** (la energía libre como función de Lyapunov de un jugador, con su recíproca
  y la copia lenta): `analysis/fast_lyapunov_check.py` → `artifacts/fast_lyapunov_check.json`.
- **Proposición 25** (dos jugadores, una energía libre: convergencia, el conteo de Morse en las 24
  instancias, el barrido de reciprocidad de 2225 equilibrios, la divergencia plana y la búsqueda
  de ciclos en 108 instancias): `analysis/coupled_free_energy_check.py` →
  `artifacts/coupled_free_energy_check.json`.
- **Proposición 23, la hoja conservada y la instancia del Teorema 1(i) sobre $F$** (Apéndices
  K.1, K.4, K.6): desarrollo en `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`; prueba en
  Coq `coq/theories/ScaleRayNoMyopicNash.v`; los estacionarios y el contraste de grado en
  `analysis/scale_ray_no_nash_probe.py` → `artifacts/scale_ray_no_nash_probe.json`; la prueba
  asistida por computadora de la instancia en `analysis/certify_theorem1_instance.py` →
  `artifacts/certify_theorem1_instance.json` (la guarda la **re-ejecuta**); el espectro real y el
  nodo-silla en `analysis/slow_game_saddle_node_probe.py` →
  `artifacts/slow_game_saddle_node_probe.json`. Los tres guiones son deterministas (un hilo de
  BLAS; dos corridas idénticas byte a byte).
- **La atención de equilibrio como proyección-I** (Apéndices K.1 y K.6):
  `analysis/equilibrium_max_entropy_check.py` → `artifacts/equilibrium_max_entropy_check.json`.
- **La ley del grado y el contraste de grado uno** (Apéndice K.6): `analysis/ray_degree_law_probe.py` →
  `artifacts/ray_degree_law_probe.json`; `analysis/regularizer_degree_probe.py` →
  `artifacts/regularizer_degree_probe.json`.
- **La regla nula en dimensión general** (Apéndice K.6): `analysis/null_rule_fast_stability.py` →
  `artifacts/null_rule_fast_stability.json`.
- **La Proposición 23(vi), comprobación numérica** (Apéndice K.26):
  `analysis/reduced_slow_objective_check.py` → `artifacts/reduced_slow_objective_check.json`.

---
