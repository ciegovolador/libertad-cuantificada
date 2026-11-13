---
id: dee69cb0-b295-48ff-b3ad-7f90ab779f60
title: "La libertad no se siente; se mide"
series: "Libertad cuantificada y reglas de autómatas — volumen 1"
lang: es
---

## Resumen

Ser libre no es que nada lo frene a uno: es que el propio esfuerzo cambie algo. Este volumen
convierte esa idea en un número. Alguien persigue una meta que también se mueve, y la meta
responde a su esfuerzo. Lo que decide si correr más acerca o aleja es la pendiente de esa
respuesta, el acoplamiento $\gamma$. La libertad de alcanzar la meta es lo que queda de cada
unidad extra de esfuerzo después de que la meta reacciona: $1-\gamma$. A esfuerzo
constante, $\gamma$ no se puede conocer: dos situaciones opuestas producen la misma observación.
Con dos niveles sí, en promedio y salvo un sesgo de curvatura. Y el umbral $\gamma=1$ tiene
sentido sólo si el esfuerzo y la respuesta se miden en la misma unidad. Por eso la libertad no
se lee desde adentro: se mide empujando y observando la respuesta.

## 1. La pregunta

La idea habitual de la libertad es la ausencia de obstáculos: alguien es libre si nada se lo
impide. Esa idea falla en los dos sentidos. Hay situaciones sin ningún muro en las que todo
esfuerzo extra se cancela, y situaciones que parecen cerradas y ceden al primer empujón distinto.

La psicología tiene una fórmula vieja para esto. Kurt Lewin escribió que la conducta es función de la
persona y de su entorno a la vez, $B=f(P,E)$ (Lewin, 1936, *Principles of Topological Psychology*,
doi:10.1037/10019-000). Lewin dejó «campo», «fuerza» y «barrera» como nociones cualitativas.

Lo que separa unas situaciones de otras no es la distancia a la meta ni la presencia de barreras. Es
cómo responde el entorno cuando uno empuja más. Este volumen mide esa respuesta, la parte del campo de
Lewin que se puede medir empujando.

**Lo que cambia para el lector:** la pregunta «¿es libre?» pasa a ser «¿qué hace el entorno
cuando el esfuerzo crece?».

## 2. Una persecución

Una persona corre hacia una meta que se mueve. La **brecha** $s$ es la distancia entre las dos, y
empieza en 100 metros. La persona pone un esfuerzo $v$, su velocidad en metros por segundo; la
meta se aleja a velocidad $u$. Cada segundo la brecha cambia en $u-v$ metros:

$$\dot s = u - v .$$

$\dot s$ se lee «cuánto cambia la brecha por segundo»: negativa, se cierra; positiva, se abre.
La meta no es indiferente: su velocidad depende del esfuerzo de la persona. Esa dependencia,
$u=u(v)$, es la **curva de reacción**. El ejemplo de este volumen usa curvas rectas,

$$u(v)=c+\gamma\,v ,$$

donde $c$ es lo que la meta hace sola y $\gamma$ es cuánto más se aleja por cada metro por
segundo extra de esfuerzo. Las curvas del ejemplo valen cerca de los ritmos que se usan, entre 3
y 6 m/s, donde todas las velocidades son positivas.

**Lo que cambia para el lector:** una persecución queda descrita por una sola curva, cuánto se
aleja la meta según cuánto se esfuerza quien la persigue.

## 3. Tres regímenes

El **acoplamiento** es la pendiente de la curva de reacción, $\gamma=u'(v)$: cuánto cambia $u$
cuando $v$ sube un poco. Un metro por segundo extra de esfuerzo acerca la persona un metro por
segundo, y la meta responde alejándose $\gamma$ metros por segundo más. Lo que queda es la
**libertad-de-meta**:

$$\mathcal L := 1-\gamma .$$

El **filo** es $\mathcal L=0$. De un lado, el esfuerzo extra rinde; del otro, se vuelve en contra.

| Régimen | $\gamma$ | Al correr más | Imagen |
|---|---|---|---|
| Zenón | menor que 1 | la brecha mejora: se cierra más rápido o se abre más lento | Aquiles alcanza a la tortuga |
| Cinta | igual a 1 | nada cambia | una escalera mecánica que baja al paso de quien sube: correr para quedarse en el mismo lugar |
| Reina Roja | mayor que 1 | la brecha empeora | la meta acelera más que quien la persigue |

La Reina Roja de Carroll corría todo lo posible para quedarse en el mismo lugar. Acá el nombre queda
para el régimen que está más allá de esa cinta: correr más aleja.

En el ejemplo, la meta de Zenón tiene $c=1$ y $\gamma=\tfrac12$. A 4 m/s la meta se aleja a 3 m/s,
la brecha se cierra a 1 m/s y los 100 metros se cubren en 100 segundos; a 6 m/s se cierra a 2 m/s
y alcanzan 50 segundos. En la cinta ($c=0$, $\gamma=1$) la meta copia cada paso y la brecha no se
mueve. La meta de la Reina Roja tiene $c=-5$ y $\gamma=2$: a 4 m/s también se cierra a 1 m/s, pero
a 6 m/s se abre a 1 m/s, y a 3 m/s se cierra a 2 m/s. Para quien persigue a esa meta, ir más
despacio la acerca más rápido.

Leída con Lewin, la Reina Roja es una barrera sin muro. No hay ninguna región bloqueada en el
camino, y aun así el entorno cancela el esfuerzo extra: la barrera está en la respuesta, no en el
camino.

$\mathcal L$ habla del esfuerzo **extra**, no de si la meta se alcanza: a 4 m/s, las metas de
Zenón y de la Reina Roja se alcanzan las dos en 100 segundos. El grado lleva signo. Un entorno
inerte ($\gamma=0$, $\mathcal L=1$) y uno que castiga el esfuerzo ($\gamma=2$, $\mathcal L=-1$)
están a la misma distancia del filo, en lados opuestos.

**Lo que cambia para el lector:** la libertad de alcanzar una meta es la pendiente de una
respuesta, y su signo dice si empujar más ayuda o daña.

## 4. Lo que no se ve a esfuerzo constante

Quien corre siempre al mismo ritmo observa un solo número: cuánto cambia la brecha por segundo.
Ese número es el valor de la curva de reacción en un punto, y no dice nada de su pendiente.

En el ejemplo, a 4 m/s, la meta de Zenón y la de la Reina Roja se alejan las dos a 3 m/s, y la
brecha se cierra a 1 m/s en los dos casos. En una, correr más ayuda; en la otra, daña. A ritmo
constante no hay forma de distinguirlas.

**Resultado 1 (no identificable a esfuerzo constante).** Para todo esfuerzo $v_0$ y todo número
$g$, existe una curva de reacción con pendiente $g$ en $v_0$ que da en $v_0$ la misma velocidad de la meta que la observada. Por lo tanto da también la misma tasa de la brecha. A esfuerzo
constante, cualquier valor de $\gamma$ es compatible con lo observado.

Lo que una persona percibe de su situación, si corre a ritmo
fijo, es esa observación: un punto de la curva, no su pendiente. Sentirse atrapado y estar libre
son compatibles con la misma observación, y también lo contrario.

**Lo que cambia para el lector:** mirar no alcanza; para conocer $\gamma$ hay que cambiar el
esfuerzo.

## 5. Dos niveles de esfuerzo

La salida es correr a dos ritmos, $v_1<v_2$, y comparar. Si la brecha cambia a tasas $\dot s_1$ y
$\dot s_2$, el acoplamiento estimado sale de que la brecha cambia a $\dot s=u-v$: su pendiente
respecto del esfuerzo es $\gamma-1$, así que se le suma 1:

$$\hat\gamma := 1+\frac{\dot s_2-\dot s_1}{v_2-v_1}.$$

En el ejemplo, a 4 y a 6 m/s, la meta de Zenón da $\dot s_1=-1$ y $\dot s_2=-2$, y la cuenta da
$\hat\gamma=\tfrac12$. La de la Reina Roja da $\dot s_1=-1$ y $\dot s_2=+1$, y la cuenta da
$\hat\gamma=2$. Las dos metas que eran iguales a ritmo constante quedan separadas.

La cuenta dice también qué hacer. Con $\hat\gamma<1$, correr más mejora la brecha. Con
$\hat\gamma>1$, la empeora, y lo que conviene es dejar de empujar y cambiar el juego: otra manera de
perseguir la meta, no más esfuerzo.

Las mediciones reales tienen errores. Si cada tasa medida trae un error que en promedio es cero,
la cuenta sigue siendo útil en promedio.

**Resultado 2 (el test de dos niveles).** Si la curva de reacción no tiene quiebres y los errores
de medición tienen promedio cero, el promedio de $\hat\gamma$ es la pendiente de la curva en algún ritmo $\xi$
entre $v_1$ y $v_2$, $\gamma(\xi)$. La pendiente puede cambiar de un ritmo a otro. Si además la pendiente cambia a lo sumo $M$ por cada
metro por segundo, esa pendiente difiere de la pendiente en $v_1$ en a lo sumo $M\,(v_2-v_1)$.

Con curvas rectas, $M=0$ y la cuenta da la pendiente exacta. Con curvas que se doblan, la
diferencia queda acotada por la curvatura y por la distancia entre los dos ritmos. Sondear aparta
además el esfuerzo del ritmo que la persona quería; cuándo eso cuesta y cuánto es el tema del
control dual, que estudia el costo de aprender mientras se actúa.

Repetir la medición achica el error. Con $k+1$ repeticiones independientes, la probabilidad de quedar del lado
equivocado del filo baja como $1/(k+1)$, mientras la persecución esté más lejos del filo que esa diferencia, $M\,(v_2-v_1)$.

**Lo que cambia para el lector:** dos ritmos de esfuerzo bien elegidos alcanzan, repitiendo la medición,
para saber de qué lado del filo está una persecución que no esté más cerca del filo que esa diferencia.

## 6. Por qué el filo está en 1

$\gamma$ es un cociente entre la velocidad de la meta y el esfuerzo. Si las dos se midieran en
unidades distintas, el número cambiaría con la vara. Con la velocidad de la meta en kilómetros por
hora y el esfuerzo en metros por segundo, la meta de Zenón, con $\gamma=\tfrac12$, se leería con
$\gamma=1{,}8$: del otro lado del filo.

**Resultado 3 (el umbral necesita una sola unidad).** Un cambio de unidades deja igual el
acoplamiento de toda meta si y sólo si multiplica la respuesta y el esfuerzo por el mismo factor. Si los factores difieren, hay metas cuyo acoplamiento cambia.
Sin eso, el signo de $\mathcal L$ puede darse vuelta: una meta con $\gamma=\tfrac12$, libre, leída
con una vara cuatro veces distinta en un lado, da $\gamma=2$, cautiva.

Lo que obliga a usar una sola unidad es la ecuación de la brecha: $\dot s=u-v$ es una resta, y sólo
se resta lo que es de la misma clase. Con eso, $\gamma=1$ es la pendiente de la diagonal $u=v$,
donde empujar más deja de cambiar la tasa a la que se cierra la brecha. El resultado trata cambios
de unidad, que son cambios de escala; otras transformaciones de las cantidades no están cubiertas.

**Lo que cambia para el lector:** el filo entre libre y cautivo es un hecho de la persecución, no
de la forma de medirla, siempre que esfuerzo y respuesta compartan unidad.

## 7. Trabajo previo

La pendiente de la reacción es lo que la teoría del oligopolio llama variación conjetural cuando
coincide con la reacción efectiva (Bresnahan, 1981, *American Economic Review* 71(5), RePEc:aea:aecrev:v:71:y:1981:i:5:p:934-45). Que no se
identifique sin moverla tiene antecedentes en tres campos. En economía, la conducta de un
oligopolio se identifica cuando la demanda rota, no sólo cuando se desplaza (Bresnahan, 1982,
*Economics Letters* 10, 87–92, doi:10.1016/0165-1765(82)90121-5; Lau, 1982, *Economics Letters* 10,
93–99, doi:10.1016/0165-1765(82)90122-7). En control, un lazo
cerrado sin excitación externa no revela el sistema que controla (Forssell y Ljung, 1999,
*Automatica* 35(7), 1215–1241, doi:10.1016/S0005-1098(99)00022-9).

Encontrar una pendiente sondeando a dos ritmos es la idea de la aproximación estocástica por diferencias finitas (Kiefer y
Wolfowitz, 1952, *Annals of Mathematical Statistics* 23(3), 462–466,
doi:10.1214/aoms/1177729392). Es también la idea del control por búsqueda de extremos (Krstić y Wang, 2000,
*Automatica* 36(4), 595–601, doi:10.1016/S0005-1098(99)00183-1). El costo de sondear para
aprender es el del control dual (Feldbaum, 1960–1961, Math-Net.Ru at12624).

Lo que este volumen agrega es una interpretación: la libertad de alcanzar una meta se mide en el
acoplamiento, no en los obstáculos. Las medidas de libertad negativa que cuentan obstáculos
(Berlin, 1958, reimpreso en *Liberty*, 2002, doi:10.1093/019924989X.001.0001; Carter, 1999, doi:10.1093/0198294530.001.0001) no registran $\gamma$, porque
$\gamma$ es una tasa marginal y no una barrera.

## 8. Alcance

Todo es local: $\gamma$ es la pendiente cerca de un ritmo de esfuerzo, y la curva de reacción se supone sin quiebres y quieta durante el sondeo. Donde el entorno cambia de golpe, la medida vale sólo entre los saltos. Alcanzar la meta es otra pregunta, que depende de la curva entera y no de
su pendiente. Y es relativa: $\gamma$ se define para una meta, así que un mismo entorno puede liberar
para una meta y atrapar para otra, y la medida no lleva carga moral. La curva de reacción se toma como
dato: ningún resultado de la serie la deduce de un modelo del entorno.

**Lo que cambia para el lector:** libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es
cancelado por su entorno; como eso no se siente desde adentro, saberlo exige perturbarse y mirar la
respuesta.

## 9. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| definiciones: acoplamiento, libertad-de-meta | [Definición 3][d3826d50] ⊢, [Definición 4][ecba2324] ⊢ |
| relativa a una meta: un entorno puede liberar para una y atrapar para otra (sección 8) | [Definición 4][ecba2324] ⊢ |
| 1, no identificable a esfuerzo constante | [Observación 2][35364ed1] ⊢ |
| 2, el test de dos niveles, con errores de promedio cero | [Proposición 2][b207168f] ⊢ |
| 2, la cota por la curvatura | [Proposición 2][b207168f] ⊢ |
| 2, sin errores | [Proposición 2][b207168f] ⊢ |
| 2, repetir la medición decide el lado | [Corolario 8][ad11491d] ⊢ |
| 3, una sola unidad, si y sólo si | [§3.1][feebe5cc] ⊢ |
| 3, el signo se da vuelta sin ella | [§3.1][feebe5cc] ⊢ |
| 3, la resta obliga a la misma unidad | [§3.1][feebe5cc] ⊢ |

## Lo que sigue

El volumen 2 mide la otra libertad: seguir siendo uno mismo mientras se lo intenta. Empieza
donde termina este. Cuando la persona y la meta reaccionan una a la otra, en el caso lineal más
simple el mismo acoplamiento $\gamma$ decide si un desplazamiento se apaga o crece.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[35364ed1]: paper.md#32-la-libertad-no-se-siente-se-mide "ref:35364ed1-13ac-413e-abb4-b55e4dc26f5a"
[ad11491d]: paper.md#32-la-libertad-no-se-siente-se-mide "ref:ad11491d-e6e5-49a2-a62b-124064b179c4"
[b207168f]: paper.md#32-la-libertad-no-se-siente-se-mide "ref:b207168f-0c50-49be-9ff5-405ed65f722b"
[d3826d50]: paper.md#31-persecución-y-acoplamiento "ref:d3826d50-5363-4b67-8da6-008ff5eee5ce"
[ecba2324]: paper.md#31-persecución-y-acoplamiento "ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0"
[feebe5cc]: paper.md#31-persecución-y-acoplamiento "ref:feebe5cc-d460-4f50-a1c5-6f691d56e042"
