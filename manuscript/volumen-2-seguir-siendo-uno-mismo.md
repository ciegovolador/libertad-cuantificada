---
id: 5e21a45c-953d-4366-b592-3ab269b1ec3d
title: "Seguir siendo uno mismo"
series: "Libertad cuantificada y reglas de autómatas — volumen 2"
lang: es
---

## Resumen

Cambiar el mundo no alcanza: también importa seguir siendo uno mismo mientras se lo intenta. Algo desplaza a una persona de donde estaba, y la pregunta es
qué pasa después: si el desplazamiento se apaga, si se queda, o si crece hasta romperla. La
respuesta es un factor: cuánto se multiplica el desplazamiento en cada paso. En el caso ideal, con un factor
menor que uno el desplazamiento se apaga, con uno se conserva y con más de uno crece. Cuando dos
personas se responden con respuestas rectas, una de ellas con pendiente 1, ese factor sale del acoplamiento, el mismo número que mide la libertad de
cambiar el mundo. Las dos libertades van juntas en un tramo y opuestas en otro. En ese juego,
medir el factor pide un solo desplazamiento
y esperar. Y con muchas direcciones manda la que más amplifica.

## De dónde viene

El volumen 1 midió la libertad de cambiar el mundo, allí llamada libertad-de-meta: $1-\gamma$, con
$\gamma$ el **acoplamiento**. Este termina reencontrando ese mismo $\gamma$. Se puede leer solo.

## 1. La pregunta

Una persona actúa y el entorno le devuelve algo. Seguir siendo uno mismo es que lo que la persona
es no se disuelva ni explote mientras actúa. Como en el volumen 1, eso no se lee mirando hacia
adentro en un instante: se lee en lo que pasa con un desplazamiento a lo largo del tiempo.

Una imagen lo resume, y es una interpretación, no un resultado. Una vida va de un nacimiento a una muerte,
como una secuencia que empieza y termina. Quien la vive no juega para ganar, porque ganar sería llegar
al final: juega para seguir jugando, la distinción entre juego finito e infinito de Carse (1986, *Finite
and Infinite Games*). Seguir siendo uno mismo es poder seguir en el juego.

**Lo que cambia para el lector:** «seguir siendo uno mismo» pasa a ser una pregunta sobre el
destino de un desplazamiento.

## 2. Un solo factor

El **estado** de una persona es la lista de números que la describe. El caso más simple: en cada
paso, el entorno devuelve ese estado en su misma dirección, es decir, multiplica la lista entera por
un número $\lambda$. Si $\lambda$ es negativo, además lo invierte.
Después de $t$ pasos, el tamaño es $\lvert\lambda\rvert^t$ veces el inicial. Acá lo que se
multiplica es el estado entero, y con $\lambda\neq1$ el único estado que no se mueve es el cero: apagarse es
disolverse.

- Con $\lvert\lambda\rvert<1$ la persona se **disuelve**: con $\lambda=0{,}9$, a los diez pasos
  queda un 35 %.
- Con $\lvert\lambda\rvert=1$ **continúa**: el tamaño no cambia.
- Con $\lvert\lambda\rvert>1$ **explota**: con $\lambda=1{,}1$, a los diez pasos es 2,6 veces más
  grande.

Disolverse y explotar son las dos maneras de terminar; en este caso sólo el filo sigue jugando.

**Resultado 1 (el caso ideal).** Si el entorno multiplica el estado de la persona por $\lambda$ en
cada paso, la persona se disuelve si $\lvert\lambda\rvert<1$, conserva su tamaño si
$\lvert\lambda\rvert=1$, y, si su estado no es nulo, explota si $\lvert\lambda\rvert>1$.

Este caso es raro: casi nadie es devuelto por su entorno exactamente en la misma dirección. Fuera de
ese caso la identidad no está dada: se defiende, y las secciones 3 y 6 miden esa defensa. El caso sirve
para fijar el umbral: $\lvert\lambda\rvert=1$. Es un 1 como el $\gamma=1$ del volumen 1, pero
acá cuenta el tamaño del factor y no su signo, así que el umbral tiene dos lados, $1$ y $-1$.

Kurt Lewin llamó cuasi-equilibrio estacionario a un nivel en el que las fuerzas que mueven a una
persona y las que la sostienen se compensan, y al que vuelven si algo la aparta (Lewin, 1947, *Human
Relations* 1(1), 5–41, doi:10.1177/001872674700100103). Ese nivel no es el umbral $\lvert\lambda\rvert=1$,
que ni devuelve ni aparta: es un punto de asiento al que las desviaciones vuelven, la primera interpretación
de la sección 7.

**Lo que cambia para el lector:** la segunda libertad tiene un umbral, y está en 1.

## 3. Dos personas que se responden

Dos personas ajustan su esfuerzo cada una al de la otra. La primera repite el último esfuerzo de
la segunda y le suma 1; la segunda responde con $\gamma$ veces el último esfuerzo de la primera,
más 1:

$$v_{t+1}=u_t+1,\qquad u_{t+1}=\gamma\,v_t+1 .$$

La segunda hace el papel de la meta del volumen 1: $\gamma$ es cuánto responde a cada unidad de
esfuerzo de la primera. Con $\gamma=\tfrac12$ es la meta de Zenón del volumen 1, la que responde con medio
metro por segundo a cada uno de quien la persigue, $u=1+\tfrac12v$. Los esfuerzos se asientan donde la meta iba a 3 m/s con el corredor a 4: $v=4$, $u=3$, el
**punto de asiento**, lo que las dos sostienen juntas.

Ahora un desplazamiento: la primera se esfuerza una unidad de más. La desviación pasa de una a la
otra y vuelve: $(1,0)\to(0,\gamma)\to(\gamma,0)\to(0,\gamma^2)\to\dots$ Cada dos pasos queda
multiplicada por $\gamma$, con su signo. Si dos pasos multiplican el tamaño por
$\lvert\gamma\rvert$, un paso lo multiplica, en promedio, por el número que multiplicado por sí
mismo da $\lvert\gamma\rvert$: el factor por paso es $\sqrt{\lvert\gamma\rvert}$.

| $\gamma$ | Libertad de cambiar el mundo, $1-\gamma$ | Factor por paso | La desviación cada dos pasos |
|---|---|---|---|
| $\tfrac12$ | 0,5 | 0,71 | $1\to0{,}5\to0{,}25$: se apaga |
| $-\tfrac12$ | 1,5 | 0,71 | $1\to-0{,}5\to0{,}25$: se apaga, cambiando de signo |
| $1$ | 0 | 1 | no hay punto de asiento: los esfuerzos crecen sin tope |
| $-2$ | 3 | 1,41 | $1\to-2\to4$: crece, cambiando de signo |

**Resultado 2 (el eje $\gamma$).** Con $\gamma\ne1$, las dos personas vuelven a su punto de
asiento desde cualquier arranque si y sólo si $\lvert\gamma\rvert<1$. Después de $2m$ pasos, el
tamaño de la desviación queda multiplicado por $\lvert\gamma\rvert^m$. Con $\gamma=0$ desaparece en
dos pasos.

**Lo que cambia para el lector:** cuando dos se responden así, el mismo número decide si una puede
cambiar a la otra y si las dos siguen siendo quienes eran.

## 4. Las dos libertades, juntas y opuestas

La segunda libertad se mide con lo que le falta al
factor para llegar a 1: el **margen de continuación**, $1-\sqrt{\lvert\gamma\rvert}$. Las dos libertades dependen de $\gamma$, y no de
la misma manera.

- Entre $\gamma=0$ y $\gamma=1$, las dos crecen juntas cuando $\gamma$ baja.
- Por debajo de $\gamma=0$, el entorno ayuda: a medida que $\gamma$ baja, $1-\gamma$ sube, más
  libertad de cambiar el mundo. Pero la ayuda hace oscilar a las dos personas, el margen de
  continuación baja, y pasado $\gamma=-1$ la oscilación crece. En la tabla, $\gamma=-2$ tiene la
  mayor libertad de cambiar el mundo, 3, y la desviación se duplica cada dos pasos.

Con $\gamma$ negativo, más ayuda es más libertad de cambiar el mundo y menos de seguir siendo uno
mismo.

Una interpretación, no un resultado: las dos libertades se leen sobre las dos rutas con que la
inferencia activa cierra el error entre lo que se espera y lo que llega (Friston, 2010,
doi:10.1038/nrn2787). La acción cambia el mundo y es la ruta de la primera; la percepción revisa a qué
se atiende y es la ruta de la segunda.

Ser libre pide las dos. Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado
por el entorno, y que puede seguir jugando sin disolverse ni explotar. Como nada de eso se siente desde
adentro, saberlo exige perturbarse y mirar la respuesta.

**Lo que cambia para el lector:** las dos libertades son dos ejes, y en un tramo una se compra con
la otra.

## 5. Medir: un desplazamiento y esperar

La primera libertad es una pendiente, y el volumen 1 la midió con dos niveles de esfuerzo. La
segunda se mide con uno solo: desplazar el esfuerzo una vez desde el punto de asiento y mirar qué
queda después. El desplazamiento también es un sondeo; lo que cambia es que alcanza con uno,
porque la respuesta del otro se ve en el tiempo.

Hace falta conocer el punto de asiento, para medir la
desviación desde ahí.

**Resultado 3 (la espera mide el acoplamiento).** En el juego de dos personas, con $\gamma\ne1$,
la desviación respecto del punto de asiento, dos pasos después, es $\gamma$ veces la actual, desde
cualquier arranque.

**Lo que cambia para el lector:** en este juego de dos, un solo desplazamiento y una espera bastan
para conocer las dos libertades.

## 6. Muchas direcciones

En general el entorno no devuelve a la persona en su misma dirección. Pero suele haber algunas
direcciones que sí devuelve sobre sí mismas, cada una con su factor; esos factores son sus
**autovalores**. A
veces el factor es un número complejo, y la dirección gira en lugar de volver sobre sí misma: pasa
en el juego de dos personas con $\gamma<0$. Lo que cuenta es el tamaño del factor, y el que decide
es el de mayor tamaño, el **radio espectral** $\rho$. Cerca de un punto de asiento, la
**dinámica linealizada** reemplaza la respuesta del entorno por la recta que mejor la aproxima ahí,
como una pendiente reemplaza a una curva en un tramo corto.

**Resultado 4 (el criterio general).** Para la dinámica linealizada cerca de un punto de asiento,
si $\rho<1$ todo desplazamiento se apaga, por lo menos tan rápido como $K\,q^t$ para algún $K$ y algún $q<1$. Si $\rho>1$, hay un desplazamiento que crece a velocidad exponencial.

Con $\rho<1$, $1-\rho$ es el margen de continuación en general. En el juego de dos personas
$\rho=\sqrt{\lvert\gamma\rvert}$, y se recupera el margen de la sección 4.

## 7. Dos interpretaciones del mismo umbral

El punto al que se vuelve importa, y nombrarlo es una interpretación, no un cálculo. En el ejemplo, las
dos personas se asientan en esfuerzos sostenidos, $v=4$ y $u=3$: volver ahí es que la identidad
compartida resiste, y $\rho<1$ es seguir siendo uno mismo.

Sin el «más 1» de las dos ecuaciones, el punto de asiento es el esfuerzo cero. Volver ahí es apagarse: con
$\rho<1$ la persona se disuelve, y sólo con $\lvert\gamma\rvert=1$ la desviación ni se apaga ni
crece. La cuenta de la desviación es la misma en las dos interpretaciones; lo que cambia es si volver al
punto de asiento es conservarse o apagarse. Con $\gamma=1$ no hay margen que medir: no hay un único
punto de asiento.

Con finitos estados posibles, como un tablero de celdas vivas o muertas que cambia siempre de la
misma manera, explotar es imposible: todo recorrido termina repitiéndose. Ahí disolverse es terminar en el estado vacío, y seguir siendo uno mismo es volver al mismo patrón,
quieto o en un ciclo. Terminar en otro patrón no vacío no es ninguna de las dos.

El *glider* del Juego de la Vida de Conway lo muestra; ahí el tablero es el entorno, y el patrón, la persona. En ese juego cada celda vive o muere según
cuántas de sus ocho vecinas están vivas, y el *glider* es un patrón de cinco celdas que cada cuatro
pasos recupera su forma, una celda más allá en diagonal. En un tablero cerrado sobre sí mismo y
bastante grande vuelve al estado de partida: un ciclo. Se mueve y sigue siendo el
mismo patrón mientras nada lo toca; si se cambia una sola celda de las que lo tocan, no vuelve. Es una
imagen de esta libertad sin margen, no una medida de su factor.

**Resultado 5 (tablero finito).** Si los estados posibles son finitos y el cambio es siempre el mismo, todo
recorrido termina repitiéndose.

**Lo que cambia para el lector:** antes de decir cuánta libertad de continuación hay, hay que decir
alrededor de qué punto se mide.

## 8. Trabajo previo

Las curvas de reacción de dos jugadores son, en tiempo discreto, las de la carrera armamentista de
Richardson (1960, *Arms and Insecurity*) y las de la telaraña de Kaldor (1934, *The Review of
Economic Studies* 1(2), 122–136, doi:10.2307/2967618). Que el duopolio de Cournot sea estable
cuando el producto de las pendientes de reacción es menor que 1 en valor absoluto se sigue del
mismo cálculo (Theocharis, 1960, *The Review of Economic Studies* 27(2), 133–134, doi:10.2307/2296135).

Medir la
estabilidad por lo que tarda un sistema en volver después de un desplazamiento es el tiempo de
retorno de la ecología (Pimm, 1984, *Nature* 307, 321–326, doi:10.1038/307321a0). Ese tiempo
crece cerca de un cambio de régimen (Scheffer y otros, 2009, *Nature* 461, 53–59,
doi:10.1038/nature08227).

## 9. Alcance

Todo es lineal o linealizado: el criterio general vale para la dinámica linealizada cerca de un
punto de asiento, y qué pasa lejos lo deciden los términos que la linealización descarta. Cuando la
persona deja el estado vacío, la linealización no dice qué encuentra: en un mapa lineal, la
explosión; en uno que se satura, una identidad. El juego de dos personas usa respuestas rectas y la
primera responde con pendiente 1. Fuera de esa estructura, medir el factor pide más que dos pasos:
un desplazamiento genérico y una espera larga.

## 10. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, el caso ideal | [Definición 5][a63e28d0] ⊢ |
| 2, el eje $\gamma$, si y sólo si | [Corolario 1][35871d6b] ⊢ |
| 2, $\lvert\gamma\rvert^m$ cada $2m$ pasos | [Proposición 3][08e54d89] ⊢ |
| 2, con $\gamma=0$, dos pasos | [Corolario 1][35871d6b] ⊢ |
| 3, la espera mide $\gamma$, con signo | [Proposición 3][08e54d89] ⊢ |
| 4, $\rho<1$: se apaga | [Proposición 4][3dcb503c] ⊢ |
| 4, $\rho>1$: hay uno que crece | [Proposición 4][3dcb503c] ⊢ |
| 5, tablero finito | [Lema 1][e41510d1] ⊢ |
| destinos en un tablero finito | [Definición 6][12ecc9d2] ⊢ |
| el *glider* no vuelve después de un empujón de una celda (sección 7) | [§2.3][4acf3771] medición |

## Lo que sigue

El volumen 3 mira cuánto de la persona adopta su grupo, y cuánto dura.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[08e54d89]: paper.md#42-el-caso-lineal-bilateral-completo "ref:08e54d89-7bb5-4e0b-87e2-66107ff8b84f"
[12ecc9d2]: paper.md#e1-el-eje-de-destinos "ref:12ecc9d2-c308-49f3-abfa-968ce7335aa2"
[35871d6b]: paper.md#42-el-caso-lineal-bilateral-completo "ref:35871d6b-82cf-4460-9e81-e050cfc4eb51"
[3dcb503c]: paper.md#43-el-criterio-general-linealizado-con-sus-límites "ref:3dcb503c-93d8-4dbb-95cf-871040121ebf"
[4acf3771]: paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70"
[a63e28d0]: paper.md#41-el-caso-ideal "ref:a63e28d0-0f17-4805-8dc2-1264b499e795"
[e41510d1]: paper.md#e1-el-eje-de-destinos "ref:e41510d1-c767-4a21-ad66-8f141ac7209b"
