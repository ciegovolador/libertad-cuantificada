# Qué cuenta la coordenada del entorno — una decisión pendiente del paper

Fecha: 2026-09-04. Estado: `coq/theories/EffortReadingAmbiguity.v` (3 resultados) y
`coq/theories/ValueChannelNormDependence.v` (4 resultados), 0 `Admitted`, `check.sh` código 0.

**Esto no es un hueco técnico. Es una decisión de modelado que el proyecto nunca tomó, y que
tiene consecuencias medidas.**

## Cómo apareció

Una revisión adversarial del arco del techo encontró que el factor $R$ de la asimetría de
contención —el contenedor sostiene $R$ veces el nivel de acuerdo que el contenido— **depende
de la norma**: en norma del máximo las dos ganancias cruzadas son $|W_v|$ y $|W_v|/R$; en L1
(desplazamiento total) **coinciden**, y la asimetría desaparece entera.

Siguiendo el hilo, la pregunta se afila. No es abstractamente «cuál norma». Es:

> El mapa acoplado de `CoupledSmallGain.v` colapsa un entorno de $R$ **regiones** en **una**
> coordenada escalar $e$. **¿Qué cuenta esa coordenada?**

## La ambigüedad, exhibida

`same_event_two_constants`: para **un mismo evento físico** —el entorno se desplaza
coherentemente por $d$— las dos igualdades valen **a la vez**:

$$|\Delta b| = |W_v|\cdot|d| \qquad\text{y}\qquad |\Delta b| = \frac{|W_v|}{R}\cdot|R\,d|$$

La conducta **no** es lo ambiguo: `behaviour_is_reading_independent` da $\Delta b = W_v d$ y
punto. Lo ambiguo es la **vara**. Y `the_ambiguity_is_exactly_R` mide la brecha: un factor $R$
exacto, ni más ni menos.

**Ningún teorema va a resolver esto.** Lo resuelve una decisión sobre qué se cobra.

## Los dos argumentos — los dos internos al proyecto

**(i) A favor del máximo (por componente).** `dinf` de `CoupledSmallGain.v` compara
$|p-p'|$ con $|e-e'|$ vía `Rmax`, o sea **exige que las dos coordenadas sean
conmensurables**. La persona es una coordenada que se mueve $d$; leer $e$ como «cada región
se mueve $d$» es la comparación peso a peso. **Todo el arco del techo y de la contención
supone ésta** — y con ella la asimetría de contención es real y forzada.

**(ii) A favor de L1 (total).** El núcleo define
$$\mathcal L = 1-\gamma = \frac{dr}{dv}$$
como *«progreso neto **por unidad de esfuerzo**»*. Si $v$ es esfuerzo —lo que el jugador
**paga**— entonces mover $R$ regiones cuesta $R$ veces mover una, el denominador natural es el
**costo total**, y la asimetría de contención **desaparece**.

## La raíz, dicha derecho

El planteo escalar **confunde desplazamiento con costo**: con $\dot s = u - v$ el mismo número
$v$ es las dos cosas a la vez, y nada obliga a distinguirlas. **Se separan exactamente cuando
un jugador es multi-región** — que es justo el caso de la contención.

Así que la ambigüedad no es un descuido de este arco: es una **conflación heredada del planteo
escalar**, y este arco es el primero que la fuerza a la superficie. La Proposición 5 ya
vectoriza $\gamma$ ($\bar u(\vec v_2)-\bar u(\vec v_1)=\bar\Gamma(\vec v_2-\vec v_1)$) pero
**no declara norma** sobre $\vec v$, así que tampoco la resuelve.

## Qué depende de la decisión

| se elige | consecuencia |
|---|---|
| **máximo** (por componente) | $c_V=\|W_v\|$, óptima; la asimetría de contención es **real**: techo del contenedor $=R\times$ el del contenido, `contained_is_the_min`, fracción antisimétrica $(R-1)/(R+1)$ — todo el eje de **magnitud** de `NUCLEO.md` §15 queda en pie |
| **L1** (total) | $c_V=\|W_v\|/R$; las dos ganancias cruzadas **coinciden**, la asimetría de contención **desaparece**, y con ella el punto (3) de §15 y la fracción antisimétrica |

**Lo que NO depende de la decisión**: todo el eje de **signo** — que la rotación pide
$bc<0$, que la contención a signo común nunca rota, que el signo sale de **monotonía sola**
(y por lo tanto no usa ninguna norma), y la separabilidad derivada de claves-cubo. Ese lado
del arco es indiferente a la vara.

## Lectura desde las ciencias sociales (investigación 2026-09-04)

La pregunta «¿el entorno se mueve barato o caro?» **no es nueva**, y las ciencias sociales la
tienen bastante trabajada. Tres anclas, con las tres escalas posibles:

- **Coste alto (≈ L1).** Olson, *The Logic of Collective Action* (Harvard UP, 1965),
  [doi:10.4159/9780674041660](https://doi.org/10.4159/9780674041660): la acción coherente de
  un grupo **hay que pagarla**, y el problema del *free-rider* **empeora con el tamaño** del
  grupo. Un agregado no organizado **no puede** moverse coherentemente gratis. Eso empuja
  hacia $\alpha=1$: el movimiento coherente cuesta $R$ veces el local.
- **Coste intermedio (≈ $\sqrt{R}$).** Penrose, «The Elementary Statistics of Majority
  Voting», *J. R. Stat. Soc.* 109(1):53–57, 1946,
  [doi:10.2307/2981392](https://doi.org/10.2307/2981392): con votantes **independientes**, el
  poder individual escala como $1/\sqrt N$, no como $1/N$. La ley depende **críticamente** de
  la independencia; con correlaciones cambia.
- **Coste nulo (≈ máximo).** Coleman, *The Asymmetric Society* (Syracuse University Press,
  1982; sin DOI localizado): la tesis central es exactamente la asimetría entre **personas
  naturales** y **actores corporativos**. Un actor corporativo —empresa, Estado, norma
  instalada— se mueve coherentemente **de forma barata**, porque la coherencia ya está
  institucionalizada. Eso es $\alpha=0$, y es el caso donde la asimetría de contención es
  **real y $R$-veces**.

Y la herramienta estándar para «cuántas unidades **efectivamente** se movieron» es el
**número efectivo** $N=1/\sum_i s_i^2$ (Laakso & Taagepera, *Comparative Political Studies*
12(1):3–27, 1979, [doi:10.1177/001041407901200101](https://doi.org/10.1177/001041407901200101)),
el inverso del índice de participación: vale $R$ para un desplazamiento coherente de $R$
regiones iguales y $1$ para una sola región. O sea que la convención estándar de las ciencias
sociales para contar el tamaño de una acción colectiva **coincide con L1** en los dos casos
extremos.

### La síntesis, y es lo que hay que llevarse

**El exponente no es una convención de modelado: es una propiedad empírica de la estructura
de correlación del entorno.** Escribiendo la ganancia cruzada como $\propto R^{-\alpha}$:

| $\alpha$ | entorno | ancla |
|---|---|---|
| $0$ | **organizado** — coherencia institucionalizada, se mueve junto sin pagar | Coleman 1982 |
| $1/2$ | **independiente** — regiones sin correlación | Penrose 1946 |
| $1$ | **agregado no organizado** — la coherencia hay que comprarla | Olson 1965 |

**La lectura del máximo y la de L1 no son dos convenciones rivales: son los dos extremos de
un mismo eje, y el eje es «¿qué tan organizado está el entorno?».** La asimetría de contención
es real **exactamente en la medida en que el entorno es un actor organizado** — que es,
palabra por palabra, la tesis de Coleman.

Consecuencia para el proyecto: en vez de elegir una vara, conviene **parametrizar** $\alpha$ y
decir que codifica el grado de organización del entorno. Los resultados del arco valen tal
como están para $\alpha=0$; para $\alpha=1$ la asimetría desaparece; y en el medio degrada
suavemente. Además esto **conecta con el propio `μ'/λ'` del núcleo**, que ya modela la cultura
como lo que instala coherencia: la cultura es, precisamente, el mecanismo que baja $\alpha$.

## Recomendación de alcance, no de contenido

La decisión es del autor. Lo único que este documento recomienda es que se **declare
explícitamente** allí donde el paper introduce la coordenada del entorno, porque ahora mismo
una conveniencia técnica —el máximo, adoptado porque el small-gain es natural en esa norma—
está cargando un compromiso de modelado sustantivo que nunca se pidió justificar.

Ver también: `sources/contencion-asimetria-2026-09-04.md`,
`sources/techo-del-acuerdo-2026-09-04.md`, y `NUCLEO.md` §15 (4quinquies) y (4sexies).
