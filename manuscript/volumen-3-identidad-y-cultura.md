---
id: 7c108629-60e3-4853-93d6-7c61ab4faedd
title: "Identidad y cultura"
series: "Libertad cuantificada y reglas de autómatas — volumen 3"
lang: es
---

## Resumen

Una persona que vive en un grupo cambia al grupo, y el grupo la cambia a ella. Cuando gana la persona
se habla de liderazgo; cuando gana el grupo, de socialización.
Cada persona resiste el cambio contra una copia lenta de sí misma. Lo que transmite al grupo se compara
con lo que el grupo disuelve, y el cociente decide. El umbral está en uno, como en la segunda libertad. Es un cociente,
así que no depende de la unidad de tiempo. Y en esta cuenta no tiene memoria.

## De dónde viene

El volumen 2 midió la segunda libertad, seguir siendo uno mismo, con un factor cuyo umbral está en
uno; este reencuentra ese umbral en lo que una persona deja en su grupo. Se puede leer solo.

## 1. La pregunta

Kurt Lewin estudió cómo cambia un grupo. Su respuesta tenía tres tiempos: descongelar la norma,
moverse, y volver a congelarla (Lewin, 1947). Detrás hay una pregunta más vieja: cuando una persona y
su grupo no coinciden, ¿quién se pliega a quién?

La respuesta habitual es que depende de la fuerza de cada uno. Este volumen dice de qué fuerzas y en
qué proporción, y pone a prueba una parte del ciclo de Lewin.

**Lo que cambia para el lector:** «¿quién se pliega?» pasa a ser una comparación entre dos tasas.

## 2. Una copia lenta de uno mismo

Una persona no cambia de un paso al otro sin resistencia. Lleva consigo una **copia lenta** de sí
misma, un promedio de lo que fue en los pasos anteriores, y en cada paso tira un poco hacia ella.
Cuánto tira es la **rigidez** de su identidad. Un grupo hace lo mismo con la suya; esa rigidez del grupo
no es la norma de la sección 3.

La copia lenta no retiene un pasado fijo. Si la persona y su copia se separan, la diferencia se achica
en cada paso. Pero cuando las dos coinciden, nada las mueve de ahí: la copia lenta sostiene a la persona
donde está ahora, no donde estuvo.

**Resultado 1 (la copia lenta).** Sin otra fuerza que esa, la diferencia entre la persona y su copia
lenta se multiplica en cada paso por un factor fijo, que depende de la rigidez y del ritmo del promedio. Ese factor tiene tamaño
menor que uno mientras la suma de las dos quede entre 0 y 2. Cuando la persona y su copia coinciden, se
quedan donde están: ahí el factor vale exactamente uno.

La copia lenta es lo que hace de la identidad algo que resiste. Pero la rigidez decide cuánto tarda
la persona en volver a sí misma, no si su grupo la adopta: eso lo deciden dos tasas, en la sección 3.

**Lo que cambia para el lector:** la identidad es una resistencia al cambio, no un ancla en el pasado.

## 3. Cuánto de uno adopta el grupo

Llámese **cultura adoptada** a la fracción del grupo que tomó algo de la persona, un número $c$ entre
0 y 1. Dos tasas la mueven, y ninguna de las dos es la rigidez de la sección 2. La persona la hace
crecer con una **tasa de transmisión** $a$, que combina cuánto actúa y con qué fuerza transmite lo
suyo. La **norma** del grupo la disuelve con una **tasa de disolución** $d$.

Cómo cambia $c$ se escribe con un punto encima, $\dot c$: es su velocidad de cambio, lo que crece o
decrece por unidad de tiempo. Mientras $c$ es chica cambia como $(a-d)\,c$. Cerca de 1 la
transmisión se frena, porque queda poco grupo por adoptar:
$$\dot c = a\,c\,(1-c) - d\,c.$$

Hay dos **puntos de asiento**, lugares donde $c$ no cambia: $c=0$, ninguna cultura adoptada, y
$c^*=1-d/a$. El segundo existe, con $c^*>0$, sólo si $a>d$.

En el ejemplo de este volumen, $a=1{,}5$ y $d=0{,}5$: la persona transmite tres veces más rápido de lo
que la norma disuelve. Entonces $c^*=2/3$, y dos tercios del grupo terminan adoptando lo suyo. Con
$a=0{,}4$ y la misma disolución, $c^*$ sería negativo: no hay cultura adoptada que se sostenga, y la
que hubiera se apaga.

Un punto de asiento es **estable** si una pequeña desviación de él se apaga, como en el volumen 2.

**Resultado 2 (la cultura dura mientras la transmisión supere a la disolución).** En la ecuación
continua, el estado sin cultura adoptada deja de ser estable exactamente cuando el cociente $R_0=a/d$
supera 1. Entonces, y sólo entonces, existe una cultura adoptada positiva.

Medida por pasos de duración $h$, esa cultura adoptada es la que queda mientras $h\,(a-d)<2$: una
desviación de $c^*$ se apaga. El cociente
$R_0$ se llama así por la epidemiología, donde decide si una enfermedad se propaga (Diekmann,
Heesterbeek y Metz, 1990). Acá decide si algo de una persona se propaga en su grupo.

**Lo que cambia para el lector:** liderazgo y socialización son los dos lados de un mismo umbral.

## 4. Un cociente, no una diferencia

Medido paso a paso, el estado sin cultura multiplica una pequeña cultura adoptada por un factor
$1+h\,(a-d)$. Ese factor cruza 1 en $a=d$, que es $R_0=1$: el umbral
en uno de la segunda libertad, ahora en la cultura. Con $R_0<1$ el factor queda por debajo de 1, y la
cultura se apaga mientras el paso cumpla $h\,(d-a)<2$; con un paso mayor, oscila y crece.

La diferencia $a-d$ da el lado de la frontera, pero su tamaño no significa nada fijo.
Con $a=3$ y $d=2$ la diferencia vale 1 y el cociente $1{,}5$. Si el mismo proceso se mide con un
reloj que cuenta en pasos dobles, cada tasa por unidad de tiempo se duplica: $a=6$ y $d=4$. La
diferencia pasa a valer 2, y el cociente sigue en $1{,}5$. Un umbral escrito sobre el tamaño de la
diferencia, como «$a-d$ mayor que 1», se mueve con el reloj: habla del reloj, no del grupo.

**Resultado 3 (el reloj no mueve la frontera).** Si se cambia la unidad de tiempo y cada paso dura lo
mismo que antes, el factor de cada paso y el cociente $R_0$ no cambian, y la diferencia $a-d$ sí.

**Lo que cambia para el lector:** para saber cuánto supera la transmisión a la disolución, se divide;
restar sólo dice de qué lado se está.

## 5. Descongelar, mover, recongelar

El ciclo de Lewin tiene una parte que esta cuenta puede probar. Descongelar es bajar la disolución
$d$ hasta que $R_0$ pase de 1. Entonces el grupo empieza a adoptar lo de la persona y se asienta en
$c^*$. Hasta ahí, el ciclo funciona.

Si después la disolución vuelve a su valor anterior, $R_0$ cae otra vez debajo de 1, $c^*$ deja de ser
positivo y la cultura adoptada se disuelve. En esta cuenta el cruce no tiene memoria: subir la norma
de nuevo no fija lo adoptado.

Eso no refuta a Lewin. En su ciclo, recongelar es que lo nuevo pase a ser la norma. Acá la norma sólo
disuelve y no tiene contenido propio, así que la cuenta no puede representar ese paso. Lo que sí dice
es más estrecho: mientras la norma sea sólo una fuerza que disuelve, un cambio dura lo que dura la
ventaja de quien lo transmite.

En el paper hay otro sistema donde recongelar sí tiene forma: un aprendizaje que se detiene cuando el
estado está en equilibrio. Ahí descongelar es sacar el estado de su equilibrio. Mover es lo que se aprende
mientras el estado vuelve. Si vuelve con una contracción uniforme, y el aprendizaje es lento frente a esa
vuelta, mover es una cantidad finita y acotada por un múltiplo de ese empujón. Recongelar es el reposo, al que se llega geométricamente.

**Lo que cambia para el lector:** para que un cambio dure, o el cociente sigue arriba de 1, o lo nuevo
tiene que volverse norma, cosa que esta cuenta no mide.

## 6. Cómo se mide

En el paper hay un sistema construido para poner esta cuenta a prueba: una persona y un grupo que
aprenden uno del otro, cada uno con su copia lenta. En ese sistema la disolución $d$ y la fuerza de transmisión
son parámetros del montaje; cuánto actúa la persona se mide, y con eso $a$. El factor del estado sin cultura se mide como en el volumen 2: se lo desplaza un poco y se
mira si el desplazamiento crece o se apaga.

El cruce medido cae donde $R_0=1$, con un corrimiento sistemático hacia el mismo lado: la frontera
medida pide un poco más de transmisión. Es una medición en un sistema propio, no un teorema.

## 7. Trabajo previo

El ciclo de descongelar, mover y recongelar es de Lewin (1947, *Human Relations* 1(1), 5–41,
doi:10.1177/001872674700100103). $R_0$ es el número reproductivo básico (Diekmann, Heesterbeek y Metz, 1990, *Journal of Mathematical Biology* 28,
365–382, doi:10.1007/BF00178324).

Lo que este volumen agrega es una interpretación y una prueba acotada. La interpretación lee
liderazgo y socialización como los dos lados de $R_0=1$. La prueba muestra que, con una norma que sólo
disuelve, subirla de nuevo no fija lo adoptado.

## 8. Alcance

Todo descansa en una sola fracción, la cultura adoptada, con dos tasas que no cambian mientras se la
mira. Los nombres socialización, equilibrio y liderazgo son nombres para tramos de $R_0$: por debajo
de 1, cerca de 1 y por encima. La frontera es una sola, $R_0=1$, y en cada caso hay un único punto de
asiento estable, sin paso de un tramo a otro en el tiempo. El sistema medido observa la transmisión
cuando la persona ya aprendió, no mientras aprende. La norma no tiene contenido: no puede volverse la
cultura nueva.

## 9. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso; la
medición de la sección 6 no es un teorema y lleva su nombre:

| Resultado | En el paper |
|---|---|
| 1, la copia lenta: la diferencia se achica y, donde coinciden, no se mueven | [Observación 18][e3b30f34] ⊢ |
| 2, la cultura dura mientras la transmisión supere a la disolución, y es la que queda | [Observación 21][0472834f] ⊢ |
| 3, el reloj no mueve la frontera | [Observación 21][0472834f] ⊢ |
| sin memoria: subir la norma de nuevo no fija lo adoptado (sección 5) | [Observación 21][0472834f] ⊢ |
| el ciclo entero, en un aprendizaje que se detiene en el equilibrio (sección 5) | [Observación 26][5bcdd859] ⊢ |
| el cruce medido cae donde $R_0=1$ (sección 6) | [§4.6][492e28a6] medición |

## Lo que sigue

El volumen 4 vuelve al juego de dos personas del volumen 2 y deja que cambie: lo que cada una suma a
su respuesta pasa a ser algo que corrige para equivocarse menos. La pregunta pasa a ser si esa carrera
se asienta, gira o se aleja sin cota.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[0472834f]: paper.md#46-la-instancia-softmax-leída "ref:0472834f-84d0-40ca-a852-442e17dd64fd"
[492e28a6]: paper.md#46-la-instancia-softmax-leída "ref:492e28a6-c2ba-49ea-8110-9f4a94250178"
[5bcdd859]: paper.md#46-la-instancia-softmax-leída "ref:5bcdd859-111d-4808-935f-4704017cc6b0"
[e3b30f34]: paper.md#k4-el-sistema-a-dos-escalas "ref:e3b30f34-da5e-4bfd-bcf8-5529f4fd118b"
