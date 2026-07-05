---
title: "La libertad como acoplamiento: definiciones operativas, resultados elementales y una clasificación teoría-independiente"
author: "Proyecto libertad"
date: "5 de julio de 2026"
lang: es
---

## Resumen

Este trabajo formaliza una noción de libertad para sistemas dinámicos acoplados de dos
jugadores. Se construye en cuatro capas. Primero, una formalización mínima de la teoría de
campo de Lewin, $B = f(P,E)$, produce como conducta exactamente la atención de producto
escalar escalado, $\operatorname{softmax}(QK^{\top}/T)\,V$; presentamos esa identidad como
lo que es —un desempaque de definiciones (Observación 1)—, cuyo contenido está en el
modelado, no en el álgebra. Segundo, cuando el entorno responde al esfuerzo con una curva de
reacción $u(v)$, definimos la **libertad-de-meta** como el margen $\mathcal{L} = 1-\gamma$
con $\gamma = u'(v)$; esa cantidad no es identificable a esfuerzo constante (Observación 2)
y sí lo es perturbando (Proposición 2, un estimador de dos niveles con teorema del valor
medio). Tercero, la **libertad-de-continuación** —seguir siendo uno mismo— se formaliza en
el nivel de operador lineal: el caso bilateral afín se resuelve por completo, incluidos los
acoplamientos negativos (Proposición 3 y Corolario 1), y el criterio general linealizado es
$\rho(J)=1$, con sus límites declarados: en el filo la linealización es inconclusa
(Proposición 4). Cuarto, una **clasificación teoría-independiente** de los sistemas guiados
por reglas —estructura de la regla por destino cualitativo— registra el estatus epistémico
de cada celda: demostrado, conjetura, heurística o vacío. Como ejemplo trabajado se prueba
que un autómata celular clásico es la misma computación de atención a temperatura cero bajo
una codificación one-hot —una semi-conjugación construida, no un teorema profundo
(Proposición 5)— y se cita la escalera de memoria que ancla el puente nivel por nivel. Los
resultados formales son elementales; la contribución es el marco: definiciones operativas,
la separación exacta entre lo demostrado y lo abierto, y un mapa donde los huecos quedan a
la vista.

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
  $\rho(J)=1$, y $\Lambda = 0$ en el régimen no lineal): ¿puedo seguir siendo yo mientras
  lo intento?

En este marco la persona es un **vector** $p$ y el entorno una **matriz** $E$; una red *es*
una matriz. Esa es la distinción **individuo ↔ estructura**: $p$ es el objeto de la
**psicología computacional** —habilidad, posición en el embedding— y $E$ el de la
**sociología computacional** y la ciencia de redes. El formalismo $(V\cdot N)/C$ las une: un
individuo-vector que atiende a una estructura-matriz, con libertad **medible**. Es la vieja
tensión agencia ↔ estructura, hecha medible.

### 1.1 Contribuciones, a su peso real

Cada ítem lleva su estatus. No hay teoremas profundos nuevos; el valor está en las
definiciones operativas, en el ensamblaje y en el mapa epistémico.

1. **Observación 1** (definicional). La formalización mínima del campo de Lewin —valencia
   bilineal más contemporaneidad como normalización— produce como conducta exactamente la
   atención de Vaswani et al. (2017). El álgebra es inmediata; el contenido es de modelado.
2. **Observación 2 y Proposición 2** (elementales, demostradas). A esfuerzo constante
   $\gamma$ no es identificable; con dos niveles de esfuerzo, el estimador
   $\hat\gamma = 1 + \Delta\dot s/\Delta v$ tiene esperanza $\gamma(\xi)$ por el teorema del
   valor medio. Es análisis de primer curso; su interés es operativo: la libertad se mide,
   no se siente.
3. **Proposición 3 y Corolario 1** (elementales, demostrados). El juego bilateral afín se
   resuelve por completo para pendientes reales arbitrarias: autovalores $\pm\sqrt{ac}$,
   módulo $\sqrt{|ac|}$, estabilidad global si y sólo si $|ac|<1$. El corolario corrige una
   lectura ingenua: un entorno que "ayuda" ($\gamma<0$) oscila, y con $\gamma<-1$ escapa.
4. **Proposición 4** (elemental, demostrada; límites declarados). En el nivel linealizado,
   la continuación exige $\rho(J) = 1$; en ese filo la linealización es inconclusa para el
   mapa no lineal, y el objeto del régimen a largo plazo es el exponente de Lyapunov
   $\Lambda$ (Oseledets, 1968).
5. **Clasificación teoría-independiente** (§5; taxonomía con estatus epistémico explícito).
   Sistemas guiados por reglas, clasificados por estructura de la regla y por **destino
   cualitativo**; cada celda marcada como demostrada, conjetura, heurística, vacía o
   imposible. Los huecos son el punto.
6. **Proposición 5** (construcción, demostrada; modesta). Un autómata celular clásico es la
   computación de atención a temperatura cero bajo claves one-hot: una semi-conjugación
   —bisimulación funcional— construida. Es una búsqueda en diccionario, y se dice así.
7. **Hechos citados** que anclan el puente: la escalera de memoria (Pérez, Barceló y
   Marinković, 2021; Cook, 2004), con la advertencia de precisión arbitraria (Merrill y
   Sabharwal, 2023), y la irreducibilidad como teorema (Turing, 1936; Culik y Yu, 1988).
8. **Problemas abiertos** (§7), declarados: el juego de gradientes acoplados a dos escalas
   de tiempo (la "etapa 4"), la métrica de bisimulación a temperatura positiva, la
   alcanzabilidad más allá de la interpolación, y la aperiodicidad de la regla 30.

*Nota de numeración.* Este manuscrito conserva la numeración del corpus de trabajo: la
antigua Proposición 1 es ahora la Observación 1; las Proposiciones 2–4 y las Definiciones
1–5 mantienen su número.

### 1.2 Trabajo relacionado

El marco toma piezas con nombre y dueño. La teoría de campo y la contemporaneidad son de
Lewin (1936, 1943). La persecución como juego es de Isaacs (1965); la frontera de igual
velocidad es el "león y el hombre" de Besicovitch (Littlewood, 1953/1986). Las curvas de
reacción bilaterales y su umbral son Richardson (1960) y el teorema de la telaraña (Kaldor,
1934); su lectura biológica es la Reina Roja (Van Valen, 1973; Dawkins y Krebs, 1979). El
test secuencial es de Wald (1945) y el costo de sondear es el control dual de Feldbaum
(1960–1961). La atención es de Vaswani et al. (2017) y su Turing-completitud idealizada de
Pérez, Barceló y Marinković (2021). Las clases de autómatas celulares son de Wolfram (1984,
2002), la universalidad de la regla 110 de Cook (2004), el borde del caos de Langton (1990)
—objetado por Mitchell, Hraber y Crutchfield (1993)— y la indecidibilidad de la
clasificación de Culik y Yu (1988). La bisimulación es de Park (1981) y Milner (1989), en
su forma coalgebraica de Rutten (2000). Lo que este trabajo agrega es el ensamblaje: las
dos libertades como definiciones operativas sobre ese material, y la clasificación de §5
con su contabilidad epistémica.

### 1.3 Mapa de lectura

§2 fija las definiciones: el campo, la conducta como atención y el juego acoplado de dos
jugadores. §3 define y mide la libertad-de-meta. §4 define la libertad-de-continuación y
resuelve el caso lineal. §5 da la clasificación teoría-independiente. §6 la instancia en
autómatas celulares y prueba el puente a temperatura cero. §7 delimita alcance y deja la
lista de problemas abiertos. Los apéndices recogen los símbolos (A), el detalle
$\Lambda$–$\rho$ (B) y las tres lecturas de la misma computación (C).

## 2. Preliminares: el campo, la conducta y el juego acoplado

### 2.1 El campo y la conducta

El vocabulario de Lewin, en una línea cada término. El **espacio vital** es la persona y su
entorno tal como existen para ella ahora. La **contemporaneidad** dice que la conducta
presente depende sólo del campo presente. Una **valencia** atrae o repele; una **tensión**
es una necesidad sin resolver; una **barrera** bloquea; la **locomoción** es el
desplazamiento. La forma de origen del proyecto es un eslogan: la libertad instantánea de
un agente es su subjetividad sobre sus condiciones, $S/C = (V\cdot N)/C$. Las definiciones
siguientes le dan forma y muestran que ese eslogan, formalizado, es la conducta. En una
lectura, $S$ es el lado **informacional** —la regla, *qué* computa el agente— y $C$ el
**sustrato físico** que la ejecuta; en un modelo de lenguaje, $S$ es el **modelo** (los
pesos) y $C$ el **harness** (el entorno de ejecución y su memoria), lo que conecta con la
escalera de memoria de §6.

> **Definición 1 (campo y conducta).** Un **campo** es una tupla
> $(p, \{e_i\}_{i=1}^{R}, W_q, W_k, W_v, T)$, donde $p \in \mathbb{R}^{d_p}$ es el estado de
> la persona, $e_1,\dots,e_R \in \mathbb{R}^{d_e}$ son las regiones del entorno,
> $W_q \in \mathbb{R}^{d\times d_p}$ y $W_k, W_v \in \mathbb{R}^{d\times d_e}$ son matrices
> de lectura, y $T > 0$ es una **temperatura**. La **necesidad** es $N := W_q\,p \in
> \mathbb{R}^d$; las **condiciones** son $C_i := W_k\,e_i \in \mathbb{R}^d$; los **valores**
> son $V_i := W_v\,e_i \in \mathbb{R}^d$. La **valencia** de la región $i$ es
> $$\alpha_i := \langle N, C_i\rangle = (W_q\,p)^{\top}(W_k\,e_i);$$
> los **pesos** son $w_i := \exp(\alpha_i/T)/Z$ con $Z := \sum_{j=1}^{R}
> \exp(\alpha_j/T)$; la **conducta** y su efecto sobre el estado son
> $$b := \sum_{i=1}^{R} w_i\,V_i, \qquad p_{t+1} = p_t + \eta\, b_t, \quad \eta > 0.$$
> El *transformer* estándar es la instancia $T = \sqrt d$.

Cada pieza realiza un término de Lewin. La valencia es bilineal: el mismo entorno con
distinta persona da un campo distinto. Los pesos imponen la contemporaneidad: ponderan sólo
lo presente, normalizado por las condiciones que compiten. Una tensión es la distancia a un
estado-meta $p^\star$. Una barrera es una región con $w_i \to 0$. La locomoción es el
efecto acumulado de $b$. La conducta $b$ no es una etiqueta: es un vector de
transformación que se aplica al estado, como el *output* de un modelo de lenguaje.

> **Definición 2 (convenciones del eslogan).** El eslogan $(V\cdot N)/C$ no introduce
> objetos nuevos: renombra la conducta $b$ de la Definición 1. El producto $V\cdot N$
> denota la agregación de los valores pesada por la afinidad necesidad–condición,
> $$S := \sum_{i=1}^{R} \exp\big(\alpha_i/T\big)\,V_i,$$
> y la división $/C$ denota la normalización por la partición de esas mismas condiciones,
> $Z(C) = \sum_{j} \exp\big(\alpha_j/T\big)$.

> **Observación 1 (la conducta es atención).** Con las Definiciones 1 y 2,
> $$\frac{V\cdot N}{C} \;=\; \frac{S}{Z} \;=\; b \;=\;
> \operatorname{softmax}\!\big(QK^{\top}/T\big)\,V,$$
> con $Q = W_q\,p$ y las filas de $K$, $V$ dadas por $W_k\,e_i$, $W_v\,e_i$.
>
> *Verificación.* El término $i$-ésimo de $S/Z$ es $w_i\,V_i$; la componente $i$-ésima de
> $\operatorname{softmax}(QK^{\top}/T)$ es $\exp(\alpha_i/T)/\sum_j \exp(\alpha_j/T) = w_i$.
> Sumando en $i$, ambas expresiones son $b$. $\square$

Esto es un desempaque de definiciones, no un teorema; por eso lleva el rótulo de
Observación. Su contenido está en el **modelado**: que la formalización *mínima* del campo
lewiniano sea *exactamente* la atención de producto escalar escalado (Vaswani et al.,
2017), y no una de muchas formas posibles. Dos precisiones. Primera: la partición ingenua
$(V\cdot Q)/K$ es dimensionalmente incoherente; las condiciones $C$ intervienen dos veces a
través de **un solo** *softmax* —en los pesos del numerador y, contraídas a escalar, en el
denominador $Z(C)$—, una sola cantidad leída de dos formas. Segunda: la misma computación
admite dos lecturas más —ciclo de codificación predictiva y promedio térmico—, alineadas
término a término en el Apéndice C; el cuerpo del texto usa sólo el vocabulario de campo.

### 2.2 Dos jugadores: el juego acoplado

El entorno no es pasivo. Tiene sus propios valores, necesidades y condiciones; produce su
propia conducta $b^{E}$; reorganiza sus valencias en respuesta a cómo se mueve la persona.
Es un segundo jugador con la misma forma de la Definición 1.

Cada jugador se autorregula contra una copia lenta de sí mismo (su *teacher* por media
móvil exponencial, $p'_t$ y $E'_t$). Para la persona,
$$p_{t+1} \;=\; (1-\lambda')\,p_t \;+\; \lambda'\,p'_t \;+\; \eta\, b^{P}_t(p_t, E_t),$$
y el entorno se actualiza por la forma simétrica con $(\mu', E'_t, b^{E}_t)$ en lugar de
$(\lambda', p'_t, b^{P}_t)$. Los parámetros $\lambda', \mu' \in [0,1]$ son **de diseño**,
no cantidades medidas: $\lambda'$ es la rigidez de la **identidad** de la persona y $\mu'$
la de la **norma** del entorno; fijan las escalas de tiempo del juego. La prima distingue
estos parámetros del autovalor $\lambda$ de §4. Linealizando este mapa alrededor de un
punto fijo, la continuación de cada jugador queda gobernada por el radio espectral del
Jacobiano (Proposición 4); el caso lineal bilateral se resuelve por completo en la
Proposición 3.

### 2.3 Una lectura, no una derivación: la vida como secuencia

La iteración $p_{t+1} = p_t + \eta\,b_t$ admite leerse como una secuencia autoregresiva:
una vida que va de un token de inicio $\langle s\rangle$ (nacimiento) a uno de fin
$\langle/s\rangle$ (muerte), formalizable como estado absorbente. En esa lectura, ninguno
de los dos jugadores juega para *ganar* —alcanzar $\langle/s\rangle$— sino para **seguir
jugando**: es la distinción entre juego finito e infinito de Carse (1986). Nada de §3–§6
depende de esta lectura; sí da nombre a los dos desenlaces extremos de §4 y §5 (las dos
muertes: disolución y explosión), y por eso se fija aquí.

## 3. La libertad-de-meta

### 3.1 Persecución y acoplamiento

Cuando la meta se mueve y responde —cuando la meta es el otro jugador— el problema es una
persecución.

> **Definición 3 (curva de reacción y acoplamiento).** Sea $s(t)$ la **brecha** (la
> distancia a la meta), $v \ge 0$ el esfuerzo propio y $u \ge 0$ el de la meta, con
> $$\dot{s} = u - v.$$
> Se supone que, en un entorno del punto de operación, la respuesta de la meta es una
> función de clase $C^1$ del esfuerzo propio, $u = u(v)$: la **curva de reacción**. La
> **tasa de cierre** es $r(v) := v - u(v)$, con $\dot s = -r(v)$, y el **acoplamiento** es
> $$\gamma(v) := u'(v), \qquad r'(v) = 1 - \gamma(v).$$

La hipótesis $C^1$ es de **régimen**, no universal. Donde el entorno cambia de régimen de
golpe, $u(v)$ es discontinua; donde hay histéresis, multivaluada; y sólo se la supone
estacionaria durante el sondeo (Proposición 2). En esos puntos $\gamma$ no está definido y
la medida vale sólo localmente, entre discontinuidades. Esto es coherente con el carácter
local y relativo de toda la medida (§7).

La **alcanzabilidad** exige que exista un esfuerzo con $v > u(v)$: la curva de reacción
debe cruzar por debajo de la diagonal de $45°$. La pregunta operativa es otra: qué pasa
cuando uno empuja más fuerte. La decide el signo de $1 - \gamma$ (Figura 1):

| Régimen | Condición | Al acelerar | Imagen |
|---|---|---|---|
| Zenón | $\gamma < 1$ | la brecha cierra más rápido | Aquiles y la tortuga: parece asintótico, es finito |
| Cinta | $\gamma = 1$ | no cambia nada | escalera mecánica que baja al paso de quien sube |
| Reina Roja | $\gamma > 1$ | cierra más lento o se abre | "correr para quedarse en el mismo lugar" |

La persecución a igual velocidad —el "león y el hombre" de Besicovitch (Littlewood,
1953/1986)— es la frontera $\gamma = 1$.

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\gamma$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\gamma$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=78%}

> **Definición 4 (libertad-de-meta).** En las condiciones de la Definición 3, la
> **libertad** de una persona respecto de una meta, en un campo dado y en un punto de
> operación $v$, es el margen
> $$\mathcal{L}(v) := r'(v) = 1 - \gamma(v),$$
> el progreso neto que compra cada unidad de esfuerzo. La persona es **libre** respecto de
> esa meta cuando $\gamma < 1$; el grado es la magnitud de $1-\gamma$.

La tricotomía se vuelve una taxonomía de campos: libres ($\gamma<1$), de cinta
($\gamma=1$) y cautivos ($\gamma>1$, el esfuerzo se vuelve en contra). El caso $\gamma<0$
—el campo ayuda— eleva el margen por encima de 1, pero no es un régimen dinámicamente
mejor: ver el Corolario 1.

### 3.2 La libertad no se siente; se mide

> **Observación 2 (no identificabilidad a esfuerzo constante).** A esfuerzo constante
> $v_0$ se observa $\dot s = u(v_0) - v_0$: el valor de la reacción en un punto, nada de su
> pendiente. Formalmente: para cualquier $g \in \mathbb{R}$, la curva
> $\tilde u(v) := u(v_0) + g\,(v - v_0)$ es $C^1$, produce la misma observación en $v_0$ y
> tiene $\tilde u'(v_0) = g$. Una persecución a velocidad fija no puede distinguir Zenón de
> Reina Roja. $\square$

De ahí la ilusión de sentirse atrapado siendo libre, y su recíproca. Para conocer $\gamma$
hay que variar el esfuerzo. La forma mínima usa dos niveles:

> **Proposición 2 (el test de dos niveles).** Sea $u(\cdot)$ de clase $C^1$ en
> $[v_1, v_2]$ y estacionaria durante el sondeo. Obsérvese la brecha bajo dos niveles de
> esfuerzo $v_1 < v_2$, con mediciones $\dot s_k = u(v_k) - v_k + \varepsilon_k$ y ruido de
> media cero, $\mathbb{E}[\varepsilon_k] = 0$. Entonces el estimador
> $$\hat{\gamma} := 1 + \frac{\Delta \dot s}{\Delta v}, \qquad
> \Delta\dot s := \dot s_2 - \dot s_1, \quad \Delta v := v_2 - v_1,$$
> satisface
> $$\mathbb{E}[\hat\gamma] \;=\; \frac{u(v_2)-u(v_1)}{v_2-v_1} \;=\; \gamma(\xi)
> \quad \text{para algún } \xi \in (v_1, v_2).$$
> En particular, si $\gamma$ es constante en el tramo, $\hat\gamma$ es insesgado.
>
> *Demostración.* $\mathbb{E}[\Delta\dot s] = [u(v_2)-v_2] - [u(v_1)-v_1] = \Delta u -
> \Delta v$, de modo que $\mathbb{E}[\hat\gamma] = 1 + \Delta u/\Delta v - 1 =
> \Delta u/\Delta v$. Por el teorema del valor medio, ese cociente es $\gamma(\xi)$ con
> $\xi \in (v_1, v_2)$. $\blacksquare$

La lectura es directa. Si al acelerar la brecha cierra más rápido ($\Delta\dot s<0$),
$\hat\gamma<1$: campo libre. Si no cambia, filo. Si cierra más lento o se abre,
$\hat\gamma>1$: campo cautivo; conviene dejar de empujar y cambiar el juego.

Tres complementos operativos. **Con ruido**, la decisión "¿libre o cautivo?" —$H_0:
\gamma\ge 1$ contra $H_1: \gamma<1$, con ruido i.i.d. de distribución conocida— admite la
prueba secuencial de Wald (1945): se acumula el log-cociente de verosimilitudes
$\ell_n = \sum_{k\le n}\ln[f_1(\dot s_k)/f_0(\dot s_k)]$ y se detiene al cruzar
$\ln\frac{\beta}{1-\alpha}$ (declarar cautivo) o $\ln\frac{1-\beta}{\alpha}$ (declarar
libre), con $\alpha, \beta$ las tasas de error buscadas; entre las pruebas con esas
garantías minimiza el número esperado de sondeos. **Conocer la propia libertad cuesta**:
cada sondeo desvía esfuerzo de la persecución para comprar información; es control dual
(Feldbaum, 1960–1961). **La barrera es dinámica**: $\gamma>1$ no está en el espacio vital
—no hay región bloqueada— sino en el acoplamiento; el campo cancela el esfuerzo sin ningún
muro.

## 4. La libertad-de-continuación

La libertad-de-meta mide si uno puede cambiar el mundo. Queda la otra cara: seguir siendo
uno mismo mientras se lo intenta. Las dos se confunden con facilidad porque ambas tienen su
umbral en un "uno"; miden cosas distintas, y el Apéndice C muestra que corresponden a las
dos rutas con que un agente cierra su error (acción y percepción).

### 4.1 El caso ideal

Un caso ideal ilumina la segunda libertad. Cuando la persona es un autovector del entorno,
$$E\,p = \lambda\,p,$$
el entorno la devuelve en su misma dirección, escalada por $\lambda$. En ese límite la
identidad de la persona es un modo del propio entorno. El módulo de $\lambda$ nombra los
regímenes: con $|\lambda|<1$ el entorno la **absorbe** (socialización); con $|\lambda|>1$
la **amplifica** (liderazgo; sin freno, escalada tipo Reina Roja: Kaldor, 1934;
Richardson, 1960; Van Valen, 1973; Dawkins y Krebs, 1979); con $|\lambda|=1$ la
**preserva**: el cuasi-equilibrio estacionario de Lewin.

> **Definición 5 (libertad-de-continuación, caso ideal).** En el límite ideal
> $E\,p = \lambda\,p$, la iteración escala la norma como $\|E^t p\| = |\lambda|^t\,\|p\|$.
> La persona **continúa** si y sólo si $|\lambda| = 1$: con $|\lambda|<1$ se disuelve y con
> $|\lambda|>1$ explota. La **libertad-de-continuación** es la capacidad de sostenerse en
> ese filo; es máxima en $|\lambda| = 1$.

El encaje perfecto es raro: casi ninguna persona es autovector de su entorno. En general el
campo la rota y la mezcla, y la identidad no está dada: se defiende. El juego de
auto-destilación de §2.2 es ese trabajo, y $\lambda'$ es la rigidez de esa defensa, no un
hecho espectral. El autovalor nombra el límite; el caso general se trata en la Proposición
4.

### 4.2 El caso lineal bilateral, completo

> **Proposición 3 (caso lineal bilateral, pendientes reales).** Considérese el juego en que
> cada jugador ajusta su esfuerzo como función afín del esfuerzo del otro en el paso
> anterior,
> $$v_{t+1} = a\,u_t + v_0, \qquad u_{t+1} = c\,v_t + u_0, \qquad a, c \in \mathbb{R}$$
> (la forma discreta de las curvas de reacción de Richardson, 1960, y de la telaraña de
> Kaldor, 1934). Sea $M = \begin{pmatrix} 0 & a \\ c & 0 \end{pmatrix}$ la parte lineal.
> Entonces:
> **(i)** los autovalores de $M$ satisfacen $\lambda^2 = ac$: son $\pm\sqrt{ac}$ si
> $ac \ge 0$ e imaginarios puros $\pm i\sqrt{-ac}$ si $ac < 0$; en ambos casos
> $|\lambda_\pm| = \sqrt{|ac|}$.
> **(ii)** Si $ac \neq 1$ el sistema afín tiene un único punto fijo. Toda trayectoria
> converge a él si y sólo si $|ac| < 1$; si $|ac| > 1$, toda trayectoria distinta del punto
> fijo diverge; si $|ac| = 1$, las desviaciones ni decaen ni crecen (con $ac = -1$, el
> sistema rota con período 4).
> **(iii)** La pendiente de la reacción compuesta —el mapa $v_t \mapsto v_{t+2}$— es
> $ac = \lambda_\pm^2$.
> **(iv)** Si la persona traslada uno a uno el esfuerzo observado ($a = 1$), la curva de
> reacción del entorno tiene pendiente $\gamma = c$ y $|\lambda_\pm| = \sqrt{|\gamma|}$;
> en particular $|\lambda| = 1 \iff |\gamma| = 1$.
>
> *Demostración.* (i) $\det(M - \lambda I) = \lambda^2 - ac$. (ii) Con $x_t = (v_t, u_t)$ y
> $k = (v_0, u_0)$, el sistema es $x_{t+1} = M x_t + k$; si $1 \notin \operatorname{spec}(M)$
> —es decir, $ac \neq 1$— existe el único punto fijo $x^\star = (I - M)^{-1}k$, y la
> desviación $\delta_t := x_t - x^\star$ satisface $\delta_{t+1} = M\,\delta_t$. Como
> $M^2 = ac\,I$, se tiene $\delta_{2m} = (ac)^m\,\delta_0$ y
> $\delta_{2m+1} = (ac)^m\,M\,\delta_0$, de donde $\|\delta_t\| \to 0 \iff |ac| < 1$,
> $\|\delta_t\| \to \infty$ para $\delta_0 \neq 0 \iff |ac| > 1$, y $\|\delta_t\|$ queda
> acotada y sin decaer si $|ac| = 1$; con $ac = -1$, $M^4 = I$. (iii) Componiendo,
> $v_{t+2} = ac\,v_t + (a\,u_0 + v_0)$. (iv) Con $a = 1$, $\gamma = c$ y
> $|\lambda_\pm| = \sqrt{|c|}$. $\blacksquare$

> **Corolario 1 (el eje $\gamma$, con signo).** Con $a = 1$, el destino del juego bilateral
> queda decidido por $\gamma$:
>
> | $\gamma$ | $\lvert\lambda\rvert=\sqrt{\lvert\gamma\rvert}$ | destino |
> |---|---|---|
> | $\gamma<-1$ | $>1$ | oscilación creciente: escape |
> | $\gamma=-1$ | $=1$ | rotación neutra (período 4) |
> | $-1<\gamma<0$ | $<1$ | oscilación amortiguada: contrae |
> | $0\le\gamma<1$ | $<1$ | contracción monótona ($\gamma=0$: $M^2=0$, converge en dos pasos) |
> | $\gamma=1$ | $=1$ | filo (sin punto fijo único) |
> | $\gamma>1$ | $>1$ | expansión: escape |
>
> *Demostración.* Casos de la Proposición 3 con $a=1$. $\blacksquare$

El corolario corrige una lectura ingenua. Que el campo "ayude" ($\gamma<0$) sube el margen
$1-\gamma$ de la Definición 4, pero dinámicamente la ayuda **oscila** (los autovalores son
imaginarios) y la sobre-reacción a favor ($\gamma<-1$) **escapa**: sobre-corrige con
amplitud creciente, igual de letal que $\gamma>1$. El mínimo de $|\lambda|$ está exactamente
en $\gamma=0$. "Más ayuda" no es "más libre".

### 4.3 El criterio general linealizado, con sus límites

> **Proposición 4 (continuación, nivel lineal).** Sea $F$ el mapa acoplado de §2.2 para la
> persona, de clase $C^1$, sea $p^\star$ un punto fijo y sea
> $J := \partial F/\partial p\,\big|_{p^\star}$. Para la dinámica linealizada
> $\delta_{t+1} = J\,\delta_t$:
> **(i)** si $\rho(J) < 1$, $\|\delta_t\| \to 0$ exponencialmente (disolución hacia
> $p^\star$);
> **(ii)** si $\rho(J) > 1$, existe $\delta_0$ con $\|\delta_t\| \to \infty$
> exponencialmente (explosión);
> **(iii)** por lo tanto la continuación lineal —ni disolverse ni explotar— exige
> $\rho(J) = 1$, con crecimiento a lo sumo polinómico según la estructura de Jordan de los
> modos sobre el círculo unidad. En el caso ideal en que $E$ actúa como escalar sobre una
> dirección invariante, $\rho(J) = |\lambda|$ y se recupera la Definición 5.
>
> *Demostración.* $\delta_t = J^t \delta_0$ y, por la fórmula de Gelfand,
> $\lim_t \|J^t\|^{1/t} = \rho(J)$; esto da (i). Para (ii), sea $\lambda$ un autovalor con
> $|\lambda| = \rho(J) > 1$ y $z$ un autovector; si $\lambda$ es real se toma
> $\delta_0 = z$, y si es complejo se toma $\delta_0$ la parte real de $z$, con
> $\|\delta_t\| \ge c\,|\lambda|^t$ para algún $c > 0$. (iii) es la disyunción de (i) y
> (ii), con el crecimiento polinómico dado por la forma normal de Jordan de los bloques con
> $|\lambda| = 1$. $\blacksquare$

**Límites de la Proposición 4, declarados.** Tres, y los tres importan.

1. **En el filo, la linealización no decide.** $\rho(J)=1$ es condición *necesaria* de la
   continuación, no un diagnóstico del mapa no lineal $F$: en $\rho(J)=1$ deciden los
   términos no lineales (variedad central). Contraste mínimo: $x_{t+1} = x_t - x_t^3$ tiene
   $\lambda = 1$ en $0$ y es estable (convergencia polinómica, $\Lambda = 0$), mientras
   $x_{t+1} = x_t + x_t^3$ tiene el mismo $\lambda = 1$ y es inestable.
2. **El objeto del régimen no lineal a largo plazo es $\Lambda$**, el exponente de Lyapunov
   máximo (Oseledets, 1968), no $\rho$. La relación es $\Lambda = \ln \rho(J)$ **sólo** en
   un punto fijo hiperbólico ($\rho \neq 1$). Detalle en el Apéndice B.
3. **Ni $\Lambda$ ni $\rho$ particionan los destinos.** $\Lambda > 0$ no separa caos
   acotado de escape (los separa la acotación de la trayectoria), y un ciclo atractor tiene
   $\Lambda < 0$. Por eso la clasificación de §5 se define por destinos cualitativos y usa
   $\Lambda$ sólo como brújula.

### 4.4 Las dos libertades no son simétricas

Los puntos $0$ y $1$ completan el cuadro:

| valor | $\gamma$ (libertad-de-meta $=1-\gamma$) | $\lvert\lambda\rvert$ (libertad-de-continuación, máxima en $\lvert\lambda\rvert=1$) |
|---|---|---|
| $=1$ | cinta: libertad-de-meta **nula** | filo: continuación **máxima** |
| $=0$ | entorno inerte: libertad-de-meta **máxima** ($1-\gamma=1$; para $\gamma<0$, ver Corolario 1) | aniquilación ($E\,p=0$): continuación **nula**, muerte por absorción total |

La asimetría es estructural. $\gamma$ mide **resistencia**: su punto neutro es $0$ y la
libertad es un margen con cruce en $\gamma=1$. $|\lambda|$ mide **preservación**: su punto
neutro es $1$ y la libertad es un filo con muerte a ambos lados —$|\lambda|=0$ (disolución)
y $|\lambda|\to\infty$ (explosión) son las dos un $\langle/s\rangle$—. Sólo $|\lambda|=1$
es vida.

## 5. La clasificación teoría-independiente

Esta sección no usa nada de §2–§4. Clasifica los sistemas guiados por reglas —autómatas,
mapas acoplados, dinámicas de aprendizaje— y registra, celda por celda, el estado del
conocimiento. La teoría de las dos libertades entra recién al final, como una lectura
sobre este mapa.

El objeto mínimo es un estado $x$ y una regla $\varphi$ con $x_{t+1} = \varphi(x_t)$.

### 5.1 El eje de destinos

> **Definición 6 (destinos cualitativos).** Sea $\varphi: X \to X$ un mapa sobre un espacio
> métrico y $O(x)$ la órbita de $x$. Se distinguen seis **destinos**:
> **vacío** (la órbita converge a un estado degenerado designado: el tablero homogéneo, el
> origen), **atractor-fijo** (converge a un punto fijo no degenerado), **ciclo** (cae en
> una órbita periódica, o es atraída por una), **complejidad-marginal** (acotada,
> no eventualmente periódica, con estructuras localizadas persistentes que interactúan),
> **caos-acotado** (acotada, con sensibilidad exponencial a condiciones iniciales,
> $\Lambda > 0$) y **escape** (la órbita no está acotada: sale de todo conjunto acotado).

Una honestidad de entrada: la complejidad-marginal es la clase peor definida del eje, y se
usa como etiqueta descriptiva, no como invariante calculable. No es un defecto reparable
con más cuidado: la pertenencia a las clases de comportamiento de un autómata celular es
indecidible (Culik y Yu, 1988), de modo que ninguna definición efectiva podría partir el
eje con exactitud. El estatus de cada celda se marca precisamente por eso.

Las dos columnas extremas son muerte —disolución y explosión, los $\langle/s\rangle$ de
§2.3—; la vida es la banda central.

**$\Lambda$ y $|\lambda|$ ordenan el eje pero no lo particionan.** Cuatro hechos
elementales: el vacío ($\Lambda \to -\infty$) es un subcaso de contracción y lo separa el
atractor, no $\Lambda$; un ciclo atractor de un mapa tiene $\Lambda < 0$, no $\Lambda = 0$
(sólo la rotación neutra da $\Lambda = 0$); ciclo neutro y complejidad-marginal comparten
$\Lambda \approx 0$; caos-acotado y escape tienen ambos $\Lambda > 0$ y los separa la
acotación. El discriminador real es el destino cualitativo; $\Lambda$ es la brújula, no la
frontera (Apéndice B).

> **Lema 1 (acotado implica eventualmente periódico).** Si el espacio de estados $X$ es
> finito y $\varphi$ es determinista, toda órbita es eventualmente periódica. En particular,
> el destino escape es imposible.
>
> *Demostración.* Una órbita en un conjunto finito repite algún estado (casillero); por
> determinismo, desde la primera repetición la órbita es periódica. $\blacksquare$

### 5.2 El eje de reglas

Tres preguntas binarias sobre la regla: ¿**discreta** (autómata) o **continua** (mapa
suave, pesos)? ¿**estática** o **adaptativa** (cambia en el tiempo)? ¿**homogénea** (una
regla compartida) o **heterogénea** (dos reglas distintas sobre un sustrato compartido)?
Las filas se agrupan en dos bloques: discreto (F1–F4) y continuo (F5–F8).

### 5.3 Las tablas

Marcas epistémicas: **⊢** demostrado (con referencia) · **~** conjetura · **≈** heurística
o evidencia empírica · **∅** vacío (no explorado) · **—** imposible por construcción. Cada
celda afirma: *existe un ejemplar de esta combinación, con este estatus*. Si una celda
lleva dos marcas, son dos afirmaciones distintas (detalladas en las notas).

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
(Proposición 2, ⊢). **F3** (barrido de una regla compartida): el barrido de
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
| **F8** co-aprendizaje | ∅ | ~ | ~ | ∅ | ~ | ~ |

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
siendo ~. **F8** (dos reglas continuas que co-adaptan — la frontera): equilibrio o ciclo
como candidatos; el caos de dinámicas de aprendizaje acopladas tiene respaldo en
replicadores acoplados (Sato y Crutchfield, 2003), que lo apoya (~) pero no lo prueba para
atención.

### 5.4 El eje de interacción y la lectura del proyecto

Las columnas miden el destino de la trayectoria. La **interacción** entre dos subsistemas
tiene otro eje: el acoplamiento $\gamma = u'(v)$, que sólo vive en las filas heterogéneas
(F2, F4, F6, F8). En el caso bilateral afín, el Corolario 1 lo resuelve por completo,
signo incluido.

Qué revela el mapa. Lo demostrable se concentra en F1 (regla única fija) y F5/F7 (mapas
suaves): territorio de Wolfram y de la teoría clásica de sistemas dinámicos. Las
conjeturas se apilan en el borde (c-marginal) y en las filas adaptativas. Los vacíos
dominan las filas heterogéneas: la interfaz espacial de dos reglas (F2) y el
co-aprendizaje (F8/F4) son las tierras por cartografiar. En una frase: sabemos casi todo
de una regla fija; casi nada de varias reglas que cambian.

La lectura del proyecto, separada del mapa: la libertad-de-continuación es el eje de
columnas (máxima en la banda central, muerte en los extremos, §4.4); la libertad-de-meta
es el eje de interacción (Corolario 1); la fila F8 —y su sombra discreta F4— es la
"etapa 4" del marco, el problema abierto de §7.

## 6. Ejemplo trabajado: autómatas celulares y atención a temperatura cero

Todo lo anterior tiene un modelo donde se lo ve correr. En un autómata celular (AC) el
**tablero** es el entorno $E$; un **patrón** —un subconjunto de celdas— es la persona $P$;
la **regla** de cada jugador es su subjetividad $S = V \cdot N$ (la tabla de la regla es
$V$ indexada por las condiciones-vecindario) y su **forma** es $C$. El acoplamiento
$\gamma$ no es la regla: es la sensibilidad de la respuesta del entorno que la regla
induce, presente ya con una sola regla compartida.

### 6.1 El puente exacto

> **Proposición 5 (el AC clásico es atención a temperatura cero).** Sea
> $\varphi: A^{2r+1} \to A$ la regla local de un AC con alfabeto finito $A \subset
> \mathbb{R}$ (p. ej. $A = \{0,1\}$), $m := |A|^{2r+1}$ vecindarios posibles, y sea
> $F_{CA}$ el mapa global inducido. Codifíquese cada vecindario $i$ como
> clave one-hot $C_i = \delta_i \in \mathbb{R}^m$, con valor $V_i := \varphi(i)$; para una
> celda cuyo vecindario actual es $i^\star$, la consulta es $N = \delta_{i^\star}$. Sea
> $G_{att}(T)$ el mapa que actualiza cada celda por
> $b(T) = \sum_i \operatorname{softmax}(\langle N, C\rangle/T)_i\,V_i$, con **reemplazo**
> del estado (sin conexión residual). Entonces, con $\phi$ la codificación
> configuración → embeddings,
> $$\phi \circ F_{CA} \;=\; \lim_{T \to 0^+} G_{att}(T) \circ \phi:$$
> una **semi-conjugación** entre los dos sistemas —una bisimulación funcional en el sentido
> coalgebraico (Rutten, 2000; la noción viene de Park, 1981, y Milner, 1989)—.
>
> *Demostración.* Con claves ortonormales, $\alpha_{i^\star} = 1$ y $\alpha_i = 0$ para
> $i \neq i^\star$: la brecha entre el máximo y el resto es 1, sin empates. Cuando
> $T \to 0^+$, $\operatorname{softmax}(\alpha/T)$ converge al vector one-hot del
> $\arg\max$, de modo que $b(T) \to V_{i^\star} = \varphi(\text{vecindario})$. Aplicado
> celda a celda, el diagrama conmuta. Ambos sistemas son deterministas, de modo que la
> equivalencia de trazas y la bisimulación coinciden aquí (la distinción muerde sólo en el
> caso no determinista: Milner, 1989). $\blacksquare$

**Estatus, sin inflar.** La Proposición 5 es una construcción: atención dura con claves
ortonormales más una tabla de valores **es** una búsqueda en diccionario. No es un teorema
profundo. Lo sustantivo es el encuadre: $(V\cdot N)/C$ es una regla de AC *blanda*, y
Conway–Wolfram es el rincón de temperatura cero de la misma computación —la conducta
máximamente enfocada, $H(w) \to 0$ (Apéndice C)—. Dos salvedades hacen falta para la
identidad: (i) el AC **reemplaza** el estado ($p_{t+1} = b$); la conexión residual es la
versión suave; (ii) la identidad depende de la codificación one-hot: con una codificación
no ortonormal el $\arg\max$ no recupera la regla (hay empates). A $T > 0$ la igualdad se
rompe y el objeto correcto es una **métrica de bisimulación** (Larsen y Skou, 1991; Ferns,
Panangaden y Precup, 2004): la distancia principista entre la conducta blanda y su sombra
dura, como función de $T$. Construirla para este mapa concreto queda abierto (§7).

Persona y tablero pueden portar reglas distintas —una atención cada uno—; el AC clásico de
regla única es el caso en que coinciden.

### 6.2 La escalera de memoria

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

### 6.3 Las clases de Wolfram: alineación heurística

En el *Game of Life* (Gardner, 1970) cada concepto del marco tiene su patrón: un *glider*
es locomoción pura; un *still life* es $b \to 0$, punto fijo; un oscilador es una órbita
periódica; un cañón de *gliders* difiere $\langle/s\rangle$ indefinidamente (crece su
**soporte**, no su magnitud: no es inestabilidad dinámica); una semilla es
$\langle s\rangle$ y la extinción es $\langle/s\rangle$.

Wolfram (1984, 2002) clasificó el comportamiento asintótico de los AC en cuatro clases,
que **se alinean** con los destinos de §5 —Clase 1 → vacío; Clase 2 → atractor-fijo o
ciclo; Clase 3 → caos-acotado; Clase 4 → complejidad-marginal— (Figura 2). La alineación
es heurística, no una equivalencia, y tres precisiones la acotan. Primera: el objeto del
régimen es $\Lambda$, no el radio espectral (el AC es no lineal; Apéndice B); y por el
Lema 1 la Clase 3 es caos **acotado**, nunca escape. Segunda: $|\lambda| = 1$ es necesaria
y no suficiente para la Clase 4 —un *blinker* es un modo periódico neutro y es Clase 2—.
Tercera: la asociación Clase 4 ↔ borde del caos ↔ computación es la conjetura de Langton
(1990), puesta en cuestión por Mitchell, Hraber y Crutchfield (1993): al evolucionar AC
para computar, las reglas capaces no se concentraron en el valor crítico predicho. La
universalidad de la regla 110 (Hecho 2) es un hecho computacional independiente de
cualquier medida de marginalidad dinámica.

![**Figura 2. Los cuatro regímenes de Wolfram.** Diagramas espacio-tiempo de cuatro autómatas celulares elementales evolucionados desde la **misma** condición inicial aleatoria (el tiempo baja; celda viva = tinta). Ordenados por el signo del exponente de Lyapunov máximo $\Lambda$: orden (Clases 1–2, $\Lambda\le 0$), el **borde** (Clase 4, regla 110, $\Lambda\approx 0$) y caos acotado (Clase 3, regla 30, $\Lambda>0$). Las reglas son exactas y deterministas: es una simulación, no un esquema.](../artifacts/fig2_ca_regimes.png){width=100%}

### 6.4 Existencia de regla no es alcanzabilidad

Para cualquier conjunto finito de pares (condición → valor deseado) existe una regla que
los ajusta: la interpolación de Lagrange da un polinomio por los puntos (forma baricéntrica
estable: Berrut y Trefethen, 2004), y toda tabla de regla booleana es un polinomio sobre
$\mathrm{GF}(2)$ (su forma normal algebraica; las reglas aditivas 90 y 150 son exactamente
las lineales). Pero infinitas reglas pasan por la misma muestra finita y divergen fuera de
ella: es la subdeterminación de Kripke (1982). Y ajustar la muestra es estrictamente más
débil que alcanzar un estado-meta **como atractor** y retenerlo: esa alcanzabilidad es una
afirmación aparte, y queda abierta (§7).

### 6.5 Irreducibilidad: dos anclas distintas

Wolfram llama irreducibilidad computacional al hecho de que, para saber qué hará un
sistema así, no hay atajo: hay que correrlo. En el nivel universal eso es un teorema, dos
veces:

> **Hecho 3 (Turing, 1936).** El problema de la parada es indecidible.

> **Hecho 4 (Culik y Yu, 1988).** La pertenencia de un AC a las clases de comportamiento
> de Wolfram es indecidible.

El eslogan exacto es **"predecir exige correr"** —nunca "verificar exige correr":
verificar un resultado dado puede ser mucho más barato que recomputarlo—. Y son **dos
anclas distintas** de la misma moraleja. La de la Observación 2 y la Proposición 2 es
**identificabilidad**: a esfuerzo constante no se lee la pendiente; se remedia variando
$v$. La de los Hechos 3–4 es **indecidibilidad**: sin remedio general. Misma conclusión
—perturbar y mirar—, teoremas independientes. La afirmación central del trabajo —la
libertad se mide, no se siente— recibe aquí su respaldo más duro.

## 7. Alcance, limitaciones y problemas abiertos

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
universalmente mejor. Pero en coevolución con *self-play* los teoremas NFL no se
trasladan: sí hay almuerzos gratis (Wolpert y Macready, 2005). El juego acoplado concreto
es determinado, y quién gana lo fija el acoplamiento —$\gamma$, $|\lambda|$, $\rho(J)$—.
Esa segunda mitad es resultado de este marco, no de NFL; NFL sólo despeja el terreno.

**El puente simbólico tiene un límite declarado.** Leer los pesos $w$ como cuantificación
del uso-en-contexto se apoya en la tesis del significado como uso (Wittgenstein, 1953) vía
la hipótesis distribucional. Es una licencia de modelado, no la afirmación de que la
atención *sea* el significado: la forma sola no da el significado (Bender y Koller, 2020).

**Problemas abiertos**, en orden de importancia:

1. **La etapa 4: el juego lento de las reglas.** La capa rápida (la forma, la conducta
   $b$) está formalizada; la capa lenta —cada jugador reescribe su propia regla $S_X$ por
   la atención mutua, $S_X \leftarrow S_X - \eta_s \nabla_{S_X}\mathcal{F}_X$ con
   $\eta_s \ll \eta$— tiene forma fijada pero teoría abierta: existencia, unicidad y
   estabilidad de sus puntos estacionarios, y la validez de la separación de escalas
   (la herramienta estándar es la aproximación estocástica a dos escalas: Borkar, 1997).
   Un punto estacionario del flujo lento es condición de primer orden, no un equilibrio de
   Nash; y la "Reina Roja de reglas" es conjetura estructural, no derivación. El gradiente
   existe sólo en el régimen blando (regla continua): no hay gradiente sobre las 256
   reglas discretas, cuya co-adaptación existe por vía evolutiva (F4, §5.3).
2. **La métrica de bisimulación a $T>0$** para el puente de la Proposición 5: construir
   $d(F_{CA}, G_{att}(T))$ sobre la distancia de Kantorovich y cuantificar cómo crece al
   descongelar.
3. **Alcanzabilidad.** ¿Cuándo la dinámica lleva la forma $C$ a una forma-meta como
   atractor y la retiene? La interpolación (§6.4) sólo da ajuste sobre la muestra.
4. **Aperiodicidad de la regla 30** (abierto en la literatura: Wolfram, 2002) y, en
   general, el estatus de las celdas ∅ de §5.
5. **El marco como sistema formal.** El peldaño Turing-completo de la escalera de memoria
   sugiere que preguntas sobre el largo plazo del propio marco pueden ser indecidibles
   dentro de él (Gödel, 1931). Es una pregunta, no un paso de carga.

**Conclusión.** Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es
cancelado por el campo, y que puede seguir jugando sin disolverse ni explotar. Como nada
de eso se percibe desde adentro —por identificabilidad en el caso medible, por
indecidibilidad en el universal—, saberlo exige perturbarse y mirar la respuesta.

## Apéndice A. Símbolos y equivalencias

Un símbolo, un significado. El vocabulario operativo del cuerpo es la columna izquierda;
las equivalencias de la derecha son puentes de trazabilidad, una lectura a la vez. La
concordancia completa, con los avisos de homónimos, está en el material suplementario
(`sources/bibliografia.md`).

| Símbolo | Significado | Equivalente en la literatura |
|---|---|---|
| $p,\ E,\ e_i$ | persona / entorno / región | *life space*, $B=f(P,E)$ (Lewin) |
| $N$ | necesidad (lo que se consulta) | *query* $Q$ (Vaswani) |
| $C_i$ | condiciones (claves) | *keys* $K$ (Vaswani) |
| $V_i$ | valores | *values* $V$ (Vaswani) |
| $\alpha$ | valencia (afinidad $\langle N, C_i\rangle$) | *valence* (Lewin) |
| $T$ | temperatura del *softmax* ($T=\sqrt d$ en el *transformer*; $T\to 0$: regla dura, §6) | escala $1/\sqrt{d_k}$ (Vaswani); temperatura (física estadística) |
| $b$ | conducta = vector de transformación | *output* / conexión residual (Vaswani) |
| $Z,\ \mathcal{F}$ | partición del *softmax* / energía libre $\mathcal{F}=-\ln Z$ | *partition function* / *free energy* (Jaynes; Friston) · ⚠ $\mathcal{F}\neq F$ (combustible) ni $\Phi$ (potencial) |
| $H$ | entropía de Shannon de la conducta, $-\sum_i w_i\ln w_i$ | (Shannon, 1948) · ⚠ entropía ≠ complejidad |
| $\langle s\rangle,\ \langle/s\rangle$ | nacimiento / muerte (tokens; §2.3) | juego finito / infinito (Carse) |
| $\lambda',\ \mu'$ | identidad / norma (parámetros de diseño, §2.2) | auto-destilación / *teacher* EMA (aprendizaje profundo); en el límite ideal $\lambda'=\lambda$ |
| $s,\ u,\ v$ | brecha / esfuerzo meta / esfuerzo propio (§3) | persecución (Isaacs) |
| $\gamma = u'(v)$ | acoplamiento (§3) | ⚠ no la $\beta$ de Richardson (fatiga) ni la de Wald (error II); ≈ coeficientes de reacción (Richardson), pendientes oferta/demanda (Kaldor) |
| $\mathcal{L} = 1-\gamma$ | libertad-de-meta (Definición 4) | — |
| $\lambda$, $\rho(J)$ | autovalor de $E\,p=\lambda p$ / radio espectral del mapa linealizado (§4) | regímenes por $\lvert\lambda\rvert$; estabilidad lineal |
| $\Lambda$ | exponente de Lyapunov máximo (régimen no lineal, §5–§6) | (Oseledets, 1968) · ⚠ no confundir con $\rho$; Apéndice B |

## Apéndice B. $\Lambda$, $\rho$ y los límites de la linealización

**El objeto de cada nivel.** Para un operador lineal (o un mapa linealizado en un punto
fijo) el objeto es el radio espectral $\rho = \max|\lambda|$. Para el flujo no lineal a
largo plazo el objeto es el exponente de Lyapunov máximo $\Lambda$, cuya existencia para
casi toda órbita la da el teorema ergódico multiplicativo (Oseledets, 1968). Un AC es un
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

**Tres umbrales, una frontera.** La diagonal de $45°$ ($\gamma = 1$, escalar), el círculo
unidad ($|\lambda| = 1$, operador lineal) y $\Lambda = 0$ (flujo no lineal) son la misma
frontera crítica —entre contraerse y expandirse— a tres escalas crecientes. La Proposición
3 las colapsa exactamente en el caso lineal bilateral; la Proposición 4 fija el peldaño
intermedio; en general se usa el objeto propio de cada escala, con las salvedades de la
tabla de arriba.

## Apéndice C. Tres lecturas de la misma computación

La conducta de la Definición 1 es un solo objeto con tres relecturas equivalentes. La
identidad de la Observación 1 se lee, término a término, como atención, como un ciclo de
codificación predictiva y como un promedio térmico:

| Componente | $(V\cdot N)/C$ (campo) | Atención (Vaswani, 2017) | Codificación predictiva (Friston, 2010) | Física estadística |
|---|---|---|---|---|
| necesidad / consulta | $N$ | *query* $Q=W_q\,p$ | **prior** / predicción | campo aplicado (sesga las energías) |
| condiciones / opciones | $C$ | *keys* $K=W_k\,e_i$ | hipótesis / datos sensoriales | **microestados** $i$ |
| valores / contenido | $V$ | *values* $W_v\,e_i$ | consecuencia de cada hipótesis | **observable** $O_i$ |
| afinidad / valencia | $\alpha_i=\langle N,C_i\rangle$ | $Q K_i^{\top}$ | (log)verosimilitud | energía $-E_i$ (con $E_i=-\alpha_i$) |
| escala | $T$ | escalado $1/\sqrt d$ ($T=\sqrt d$) | precisión | **temperatura** $T$ |
| pesos | $w_i=e^{\alpha_i/T}/Z$ | *softmax* | **posterior** $p(i\mid\cdot)$ | distribución de **Boltzmann** |
| numerador $S=V\cdot N$ | $\sum_i e^{\alpha_i/T}V_i$ | numerador sin normalizar | evidencia $\times$ valor | $\sum_i e^{-E_i/T}O_i$ |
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
no se mezclan. (Aviso de homónimo: $\mathcal{F}$ no es el combustible $F$ ni el potencial
$\Phi$.)

**La moneda es la información.** Los pesos $w$ son una distribución; su entropía
$H(w) = -\sum_i w_i \ln w_i$ (Shannon, 1948) mide cuán enfocada ($H$ baja) o difusa ($H$
alta) es la conducta, y la temperatura la regula: el límite $T \to 0$ de la Proposición 5
es $H(w) \to 0$, la conducta máximamente enfocada. Minimizar el error es minimizar la
sorpresa $-\ln p(y)$. Con un aviso que importa: **la entropía no es la complejidad**. La
entropía máxima es ruido (caos) y la nula es orden congelado; la complejidad-marginal de
§5 vive en entropía intermedia. Por eso "más entropía" no es "más libre": la
libertad-de-continuación está en el filo, no en el caos.

**Las dos rutas de la inferencia activa son los dos términos de $S/C$.** Minimizar el
error admite dos caminos (Friston, 2010): cambiar el modelo interno (percepción,
aprendizaje) o actuar sobre el entorno (acción, inferencia activa). En la forma de origen
$S/C$ —a nivel semántico, no como partición mecánica del *softmax*— esas rutas son sus
dos términos, y cada una lleva su acoplamiento y su libertad:

| Ruta | Revisa | En $S/C$ | Acoplamiento | Libertad |
|---|---|---|---|---|
| **Percepción** — cambiarse | la subjetividad | numerador $S=V\cdot N$ | $\mu'/\lambda'$: la cultura moldea la subjetividad (memes como priors; Dawkins, 1976) | continuación ($\lvert\lambda\rvert$, §4) |
| **Acción** — cambiar el mundo | las condiciones | denominador $C$ | $\gamma$: el entorno reacciona al esfuerzo | de-meta ($1-\gamma$, §3) |

Ninguna ruta es un escape libre: el entorno alcanza a $C$ reaccionando ($\gamma$) y
alcanza a $S$ por transmisión cultural (la norma $\mu'$ se instala como priors y compite
con la identidad $\lambda'$). En el símil de un modelo de lenguaje, la ruta de acción vive
en los tokens y el contexto (rápido); la de percepción, en los parámetros (lento).

## Referencias

1. Bender, E. M. y Koller, A. (2020). Climbing towards NLU: on meaning, form, and understanding in the age of data. *Proceedings of the 58th Annual Meeting of the ACL*, 5185–5198. doi:10.18653/v1/2020.acl-main.463
2. Benedicks, M. y Carleson, L. (1991). The dynamics of the Hénon map. *Annals of Mathematics*, 133(1), 73–169. doi:10.2307/2944326
3. Berrut, J.-P. y Trefethen, L. N. (2004). Barycentric Lagrange interpolation. *SIAM Review*, 46(3), 501–517. doi:10.1137/S0036144502417715
4. Borkar, V. S. (1997). Stochastic approximation with two time scales. *Systems & Control Letters*, 29(5), 291–294. doi:10.1016/S0167-6911(97)90015-3
5. Carse, J. P. (1986). *Finite and Infinite Games*. Nueva York: The Free Press. ISBN 978-1-4767-3171-1
6. Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40.
7. Culik, K., II y Yu, S. (1988). Undecidability of CA classification schemes. *Complex Systems*, 2(2), 177–190.
8. Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press. ISBN 0-19-857519-X
9. Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511. doi:10.1098/rspb.1979.0081
10. Feigenbaum, M. J. (1978). Quantitative universality for a class of nonlinear transformations. *Journal of Statistical Physics*, 19(1), 25–52. doi:10.1007/BF01020332
11. Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control*, 21–22.
12. Ferns, N., Panangaden, P. y Precup, D. (2004). Metrics for finite Markov decision processes. *Proceedings of UAI 2004*, 162–169.
13. Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138. doi:10.1038/nrn2787
14. Gardner, M. (1970). Mathematical Games: the fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123.
15. Gödel, K. (1931). Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I. *Monatshefte für Mathematik und Physik*, 38, 173–198. doi:10.1007/BF01700692
16. Isaacs, R. (1965). *Differential Games*. Nueva York: Wiley. ISBN 0-471-42860-4
17. Jakobson, M. V. (1981). Absolutely continuous invariant measures for one-parameter families of one-dimensional maps. *Communications in Mathematical Physics*, 81(1), 39–88. doi:10.1007/BF01941800
18. Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630. doi:10.1103/PhysRev.106.620
19. Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136. doi:10.2307/2967618
20. Kripke, S. A. (1982). *Wittgenstein on Rules and Private Language*. Cambridge, MA: Harvard University Press. ISBN 978-0-674-95401-4
21. Lanford, O. E., III (1982). A computer-assisted proof of the Feigenbaum conjectures. *Bulletin of the AMS (N.S.)*, 6(3), 427–434. doi:10.1090/S0273-0979-1982-15008-X
22. Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37. doi:10.1016/0167-2789(90)90064-V
23. Larsen, K. G. y Skou, A. (1991). Bisimulation through probabilistic testing. *Information and Computation*, 94(1), 1–28. doi:10.1016/0890-5401(91)90030-6
24. Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
25. Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
26. Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen (rev. *Littlewood's Miscellany*, Cambridge University Press, 1986). ISBN 0-521-33702-X
27. Merrill, W. y Sabharwal, A. (2023). The parallelism tradeoff: limitations of log-precision transformers. *Transactions of the ACL*, 11, 531–545. doi:10.1162/tacl_a_00562
28. Milner, R. (1989). *Communication and Concurrency*. Hemel Hempstead: Prentice Hall. ISBN 978-0-13-114984-7
29. Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130. arXiv:adap-org/9303003
30. Oseledets, V. I. (1968). A multiplicative ergodic theorem. Lyapunov characteristic numbers for dynamical systems. *Transactions of the Moscow Mathematical Society*, 19, 197–231.
31. Park, D. (1981). Concurrency and automata on infinite sequences. En *Theoretical Computer Science (5th GI-Conference)*, LNCS 104, 167–183. Berlín: Springer. doi:10.1007/BFb0017309
32. Pérez, J., Barceló, P. y Marinković, J. (2021). Attention is Turing-complete. *Journal of Machine Learning Research*, 22(75), 1–35. (Versión previa: arXiv:1901.03429, 2019.)
33. Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
34. Rutten, J. J. M. M. (2000). Universal coalgebra: a theory of systems. *Theoretical Computer Science*, 249(1), 3–80. doi:10.1016/S0304-3975(00)00056-6
35. Sato, Y. y Crutchfield, J. P. (2003). Coupled replicator equations for the dynamics of learning in multiagent systems. *Physical Review E*, 67(1), 015206(R). doi:10.1103/PhysRevE.67.015206
36. Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656. doi:10.1002/j.1538-7305.1948.tb01338.x
37. Sipper, M. (1997). *Evolution of Parallel Cellular Machines: The Cellular Programming Approach*. LNCS 1194. Berlín: Springer. ISBN 978-3-540-62613-8
38. Turing, A. M. (1936/37). On computable numbers, with an application to the Entscheidungsproblem. *Proceedings of the London Mathematical Society*, s2-42(1), 230–265. doi:10.1112/plms/s2-42.1.230
39. Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
40. Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30. arXiv:1706.03762
41. Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186. doi:10.1214/aoms/1177731118
42. Wittgenstein, L. (1953). *Philosophical Investigations* (trad. G. E. M. Anscombe). Oxford: Blackwell. (4ª ed.: ISBN 978-1-4051-5928-9)
43. Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D*, 10(1–2), 1–35. doi:10.1016/0167-2789(84)90245-8
44. Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media. ISBN 1-57955-008-8
45. Wolpert, D. H. y Macready, W. G. (1997). No free lunch theorems for optimization. *IEEE Transactions on Evolutionary Computation*, 1(1), 67–82. doi:10.1109/4235.585893
46. Wolpert, D. H. y Macready, W. G. (2005). Coevolutionary free lunches. *IEEE Transactions on Evolutionary Computation*, 9(6), 721–735. doi:10.1109/TEVC.2005.856205

*Material suplementario: `sources/` (notas de trabajo, incluidas las tablas periódicas
completas con sus notas), el índice conceptual `NUCLEO.md`, y los identificadores
verificados en `sources/bibliografia.md`. Las figuras se regeneran desde `analysis/`.*
