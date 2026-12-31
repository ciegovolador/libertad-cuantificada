# Tramo 12 — la serie, volúmenes 1 a 5, en orden

Lector 12. Leí entero y en orden, con `Read`, línea por línea: `manuscript/volumen-1-la-libertad-se-mide.md`
(228 líneas), `volumen-2-seguir-siendo-uno-mismo.md` (249), `volumen-3-identidad-y-cultura.md` (174),
`volumen-4-la-carrera-de-las-reglas.md` (179) y `volumen-5-la-reina-roja-de-las-reglas.md` (232). Antes leí
el `README.md` del relevo y `libro.md` enteros, y los resúmenes de 01 a 10.

Verifiqué a mano o con numpy cada cuenta de los ejemplos: los tiempos de vol. 1 §3, la tabla de vol. 2 §3,
$c^*$ y los factores de vol. 3, $J$, traza, determinante y la tabla de distancias de vol. 4 §5 (con `expm`), y
$S_J$, $\Vert A\Vert$, $\omega$, $\rho$ y $\det J^{\mathrm{full}}$ de vol. 5. **Todas coinciden.** Las marcas de cada
tabla «En el paper» las comparé con las filas del Apéndice O.

## Resumen

Una alta, cinco medias, trece bajas. Los volúmenes 1 a 3 están limpios de las sobredichas del paper: ninguno
repite la Observación 25, ni «sin rigidez no hay *small-gain*», ni el retardo, ni «$V=C$ nunca atractor».
Las dos fallas de clase que sí aparecen están en los volúmenes 4 y 5, que leen el juego lento de reglas:

1. **Alta.** El volumen 5 repite el estiramiento de la Observación 6: de «$A$ no se identifica» pasa a «el
   giro no se ve». La causa está cuarenta líneas antes: el volumen llama a $A$ «la parte que hace girar»,
   después de decir que $A$ no siempre gira.
2. **Media.** Los volúmenes 4 y 5 dicen que las reglas «giran para siempre». Eso vale para la ecuación
   lenta, no para la corrección por pasos que el resumen describe. Es la clase dominante del tramo 10.
3. **Media.** El resumen del volumen 2 dice que el factor «sale del acoplamiento» cuando dos personas se
   responden, sin «respuestas rectas, una con pendiente 1». Es la misma omisión que volvió falsa a la
   Observación 25 en el paper; aquí el §9 la recupera, pero la puerta no.

---

## 0. Los pendientes del relevo, contra los volúmenes 1–5

| Sobredicha del paper | ¿En vols. 1–5? |
|---|---|
| Obs. 25, $\gamma(1-\lvert\lambda\rvert)\le\eta$ «en todo juego monótono» | **No.** El vol. 2 sólo ata las dos libertades en el caso bilateral ($a=1$), con $1-\sqrt{\lvert\gamma\rvert}$, que es correcto. Pero el resumen suelta la hipótesis (A3). |
| «Sin rigidez de identidad no hay vía *small-gain*» | **No.** El vol. 3 dice sólo que la rigidez no entra en $R_0$ (correcto, paper L854). |
| «Con potencial el retardo sólo enlentece» | **No aparece.** |
| «El bivector nunca perjudica a $m=2$» | **No literal**, pero el vol. 5, Resultado 1, dice «sea cual sea $A$ … eso es converger» sin decir que es la ecuación lenta (A2). |
| «$V=C$ nunca atractor» | **No aparece.** |
| Obs. 6, «el régimen Reina Roja no se identifica» | **Sí**, vol. 5 (A1). |
| «Reina Roja» con varios objetos | Dos objetos, **declarados**: vol. 1 (escalar, $\gamma>1$) y vol. 5 (rotacional), con el Resultado 2 del vol. 5 que los separa. Sólo la atribución difiere (B11). |
| «Persecución» con varios objetos | Dos usos compatibles: vol. 1 (la persona persigue una meta) y vols. 4–5 (el par de la Prop. 9, perseguidor $P$ y evasor $E$). Los papeles coinciden: $\beta$ es la reacción del perseguido, como $\gamma$. Sin contradicción. |
| Una medición leída como teorema | **No.** Los tres usos de medición (vol. 2 *glider*, vol. 3 §6) llevan la palabra «medición». |
| Ecuación lenta leída como juego iterado (clase del tramo 10) | **Sí**, vols. 4 y 5 (A2). |

---

## 1. Errores

### A1 (alta) — vol. 5, líneas 22–23, 166, 176 y 188–189: del «$A$ no se identifica» al «el giro no se ve»

Citas: «Y el giro no se ve con las reglas quietas: hay que empujarlas» (22–23); «con $A=0$ y con
$A\neq0$: con y sin la parte que hace girar» (166); «el giro del juego de reglas se mide con un protocolo»
(176); «la parte que hace girar no se identifica» (188–189).

La Observación 6 (libro, tramo 07, A1) prueba que $A$ y $B_A$ no se identifican en reposo. Que el
**régimen** tampoco se identifique pide además que $G$ tenga rango $m$. Con $m_P=m_E=1$ y el bloque de $E$ en
$G$ nulo, $J$ es triangular para todo $K$: no gira en ninguna completación, aunque $A$ recorra $\mathbb R$.

El volumen dice en las líneas 74–75 que $A$ no siempre gira: con efectos cruzados del mismo signo, un cambio
de unidades la borra. Y en la línea 68–69 glosa a $A$ como «lo que a uno lo acerca, al otro lo aleja», que es
una propiedad de las entradas de $A$, no de los efectos cruzados de $J$. Después, Resultado 5 llama a $A$
«la parte que hace girar», y el resumen y la línea 176 concluyen sobre el giro.

Corrección, vol. 5, líneas 67–69, desde «En la simétrica»:

> En la simétrica, el efecto de la regla de $P$ sobre la corrección de $E$ es igual al de la regla de $E$
> sobre la de $P$. La antisimétrica guarda la diferencia entre esos dos efectos, con signos opuestos en sus
> dos entradas.

Corrección, vol. 5, línea 166, la frase final del Resultado 5, entera:

> Por lo tanto, la misma observación es compatible con $A=0$ y con $A\neq0$. Si además lo que corrige cada
> jugador depende de las posiciones en todas las direcciones de las reglas, la sensibilidad libre alcanza
> para que la misma observación sea compatible con un juego que converge sin girar y con uno que gira. Sin
> esa condición el reposo puede decidir: si la corrección del evasor no depende de las posiciones, $J$ queda
> triangular y no gira en ninguna versión del juego.

Corrección, vol. 5, líneas 22–23: «Y la parte antisimétrica no se ve con las reglas quietas, y el giro
tampoco cuando las correcciones dependen de las posiciones en todas las direcciones: hay que empujarlas.»

Corrección, vol. 5, líneas 176–177: «**Lo que cambia para el lector:** la parte antisimétrica del juego de
reglas se mide con un protocolo, empujar y esperar, y no con observación en reposo; el giro también, cuando
las correcciones dependen de las posiciones en todas las direcciones.»

Corrección, vol. 5, líneas 188–189: «y la prueba de que, con las reglas quietas, la parte antisimétrica no se
identifica.»

La fila de la tabla (214) queda: «5, lo quieto no distingue $A$ | [Observación 6][813c0cf1] ⊢». La cláusula
del régimen, con rango completo, es prosa en el paper; el volumen no puede marcarla ⊢.

Por qué es la causa: el nombre «la parte que hace girar» le dio a $A$ la propiedad del régimen. Es la misma
deriva que el tramo 07 encontró en el paper, y el volumen la heredó palabra por palabra. Clase: **un nombre
que afirma**. Buscar en los volúmenes 6–9 «la parte que gira» o «la rotación» por $A$ o $B_A$.

### A2 (media) — vols. 4 y 5: la órbita cerrada es de la ecuación lenta, y el resumen habla de la corrección

Citas: «Dos jugadores … cada uno corrige despacio su propia regla» y «giran para siempre en el borde exacto»
(vol. 4, 10–13); «las reglas giran para siempre en una órbita cerrada» (vol. 4, 113); «a veces las reglas
giran para siempre» (vol. 5, 10); «sea cual sea $A$, y en este juego eso es converger» (vol. 5, 79–80).

Los Resultados 3 del vol. 4 y 1 del vol. 5 son de $\dot\theta=-J\theta$. La corrección que describen los
resúmenes es por pasos. Con paso fijo $h$, la órbita cerrada no sobrevive. En el borde, $J$ tiene autovalores
$\pm i\omega$, y cada paso multiplica el radio por $\lvert1-ih\omega\rvert=\sqrt{1+h^2\omega^2}>1$: las reglas
se alejan despacio, para todo $h>0$. Y con $S_J\succ0$ y $A$ grande, el paso converge sólo si
$h<2\,\mathrm{Re}\lambda/\lvert\lambda\rvert^2$ (paper B.3). Con $S_J=I$, $\omega=2$, $h=\tfrac12$ diverge.

El vol. 4, §7, ya dice que el seguimiento es «un teorema aparte». No dice que la órbita cerrada es la parte
que ese teorema no transporta. El vol. 5 no tiene frase de alcance sobre esto.

Corrección, vol. 4, líneas 11–13, desde «En el caso más chico»:

> En el caso más chico que la contiene, con la corrección tratada como un movimiento continuo, todo se
> calcula a mano, y la respuesta es una de tres: las reglas se asientan, giran en una órbita cerrada en el
> borde exacto, o se alejan sin cota.

Corrección, vol. 4, §7, agregar después de «con sus propias condiciones» (línea 149):

> Lo hace en un horizonte fijo, no para siempre. La órbita cerrada no sobrevive a pasos de tamaño fijo: en
> el borde, cada paso agranda la distancia a $\theta=0$ por $\sqrt{1+h^2\omega^2}$, y las reglas se alejan
> despacio.

Corrección, vol. 5, línea 10: «Dos jugadores corrigen despacio sus reglas, y en el límite continuo de esa
corrección las reglas a veces giran para siempre alrededor de un punto al que ninguno llega.»

Corrección, vol. 5, §8, agregar al final del primer párrafo (línea 195):

> Los Resultados 1 a 4 son de la corrección tratada como movimiento continuo, $\dot\theta=-J\theta$. Por
> pasos de tamaño $h$, la parte antisimétrica sí puede desestabilizar: con $S_J$ definida positiva el paso
> converge sólo si $h$ es menor que $2\,\mathrm{Re}\lambda/\lvert\lambda\rvert^2$ en cada autovalor, y un giro
> grande achica esa cota.

Por qué es la causa: el volumen nombra «la corrección» y enuncia su límite continuo. Clase: **ecuación
lenta leída como juego iterado**, la que el tramo 10 encontró en L.2 y en la Prop. 13. Buscar en los
volúmenes 6–9 «para siempre», «nunca desestabiliza», «sea cual sea».

### A3 (media) — vol. 2, líneas 13–15, 103–104 y 147–148: la puerta suelta «respuestas rectas, con pendiente 1»

Citas: «Cuando dos personas se responden, ese factor sale del acoplamiento» (13–14); «cuando dos se
responden, el mismo número decide» (103–104); «en un juego de dos, un solo desplazamiento y una espera
bastan» (147–148).

El cálculo vale para $v_{t+1}=u_t+1$, $u_{t+1}=\gamma v_t+1$: respuestas rectas, y la primera con pendiente 1
(Prop. 3(iv), Cor. 1). El §9 lo dice (216–218). Pero la puerta y dos «Lo que cambia» lo afirman de todo par
que se responde. Con pendientes $a$ y $c$, el factor es $\sqrt{\lvert ac\rvert}$, no $\sqrt{\lvert\gamma\rvert}$. Y
en el paper esa misma generalización volvió falsa a la Observación 25.

Corrección, vol. 2, líneas 13–15, desde «Cuando dos»:

> Cuando dos personas se responden con respuestas rectas, y una copia el esfuerzo de la otra, ese factor
> sale del acoplamiento, el mismo número que mide la libertad de cambiar el mundo, y las dos libertades van
> juntas en un tramo y opuestas en otro.

Corrección, vol. 2, líneas 103–104: «**Lo que cambia para el lector:** cuando dos se responden así, el mismo
número decide si una puede cambiar a la otra y si las dos siguen siendo quienes eran.»

Corrección, vol. 2, líneas 147–148: «**Lo que cambia para el lector:** en este juego de dos, un solo
desplazamiento y una espera bastan para conocer las dos libertades.»

Por qué es la causa: el resumen y los «Lo que cambia» son la superficie que más se cita, y ahí la hipótesis
no viaja. Clase: **reformulación que suelta una hipótesis**, la misma del tramo 01 A1.

### A4 (media) — vol. 2, líneas 188–189: el *glider* «en su filo», y toda perturbación lo deshace

Cita: «pero sin margen: si se cambia una sola celda … no vuelve. Es una imagen de esta libertad en su filo».

El filo, en el mismo volumen (§2), es que el desplazamiento «ni se apaga ni crece». Las 22 perturbaciones de
una celda lo deshacen (paper L320): eso es margen negativo, no neutro. Lo neutral es la traslación por su
propia órbita. Es el hallazgo C4 del tramo 01, repetido.

Corrección, vol. 2, líneas 188–189, desde «Se mueve»:

> Se mueve y sigue siendo el mismo patrón mientras nada lo toca; si se cambia una sola celda de las que lo
> tocan, no vuelve. Es una imagen de esta libertad sin margen, no una medida de su factor.

Por qué es la causa: la imagen se escribió para el filo, y la medición de §2.3 la corrigió después. Clase:
**una imagen que sobrevive a su medición**. Buscar «filo» junto a *glider* en vols. 6–9.

### B1 (baja) — vol. 1, líneas 142–143 y 211: el Corolario 8 es una cota, y pide varianza acotada

Cita: «la probabilidad de quedar del lado equivocado del filo baja como $1/(k+1)$».

El Corolario 8 acota esa probabilidad por $\sigma^2/((k+1)(\lvert\gamma(v_1)-1\rvert-M\Delta v)^2)$, con errores
no correlacionados de varianza a lo sumo $\sigma^2$.

Corrección, líneas 142–143:

> Repetir la medición achica el error. Con $k+1$ repeticiones independientes, de error con varianza
> acotada, la probabilidad de quedar del lado equivocado del filo queda bajo una cota que baja como
> $1/(k+1)$, mientras la persecución esté más lejos del filo que esa diferencia, $M\,(v_2-v_1)$.

Tabla, línea 211: «2, repetir la medición acota el lado equivocado».

### B2 (baja) — vol. 1, líneas 132–135: el Resultado 2 sin «quieta durante el sondeo»

La Proposición 2 pide $u$ estacionaria durante el sondeo. El volumen lo dice en §8 (189), no en el enunciado.
Corrección, línea 132: «**Resultado 2 (el test de dos niveles).** Si la curva de reacción no tiene quiebres
y no cambia durante el sondeo, y los errores de medición tienen promedio cero, …».

### B3 (baja) — vol. 4, líneas 149–152: «sin demostrar» por «verificado en parte», y sin estabilidad rápida

Cita: «Las reglas se asientan cuando su parte real es positiva. Ese teorema general tiene partes todavía sin
demostrar.»

El Teorema 1 está demostrado en K.17; ◐ dice que la verificación por programa cubre el caso de dos reglas y el
núcleo del general. Además pide estabilidad rápida local, y la parte real es de **todos** los autovalores.

Corrección, líneas 149–152, desde «Para un juego general»:

> Para un juego general vale una versión local con los autovalores de $J$, los números $\lambda$ con
> $Jz=\lambda z$ para algún $z\neq0$, como en el volumen 2 pero en tiempo continuo. Cerca de un estacionario
> donde la parte rápida se asienta, las reglas se asientan si todos tienen parte real positiva, y se alejan
> si alguno la tiene negativa. Ese teorema está demostrado; su verificación por programa cubre el caso de dos
> reglas y sólo el núcleo del caso general.

Agregar la fila «alcance, la versión local | [Teorema 1][d3eedbcc] ◐».

### B4 (baja) — vol. 5, líneas 169–170: «y con ellas el destino»

$A$ y $S_J$ dan $J$, y con $J$ el destino **local** (Teorema 1), salvo con $\kappa_0=0$, que es justo el ciclo.
En el juego lineal de este volumen el destino es global. Corrección: «se reconstruyen $A$ y $S_J$, y con ellas
el destino cerca del estacionario, salvo en el borde, donde el teorema local no decide.»

### B5 (baja) — vol. 5, líneas 137–138: «Las dos cosas valen salvo en $\beta=1$ o $\alpha=-1$»

El mínimo global de $\tfrac12\bar q_X^2$ en $\theta=0$ vale siempre; la excepción es sólo del Nash estricto
(Prop. 9(vi)). Corrección: «Para el juego que anticipa, $\theta=0$ es el mínimo de los dos errores, y, salvo
en $\beta=1$ o $\alpha=-1$, es un Nash estricto, un punto donde ninguno gana cambiando sólo su regla.»

### B6 (baja) — vol. 5, línea 208: la caracterización en dos dimensiones citada a la Definición 9

«En dos dimensiones eso pasa exactamente cuando los autovalores de $J$ son complejos y la traza … no es
positiva» (91–92) es un hecho, no la definición. Su hogar es la Proposición 12(c) y el Corolario 4.
Corrección de la fila: «1, Reina Roja rotacional en dos dimensiones | [Definición 9][78a3e7a6] ⊢,
[Corolario 4][10b692c4] ⊢».

### B7 (baja) — vol. 5, líneas 197–198 contra 194: «Lo que este volumen dice de $J$ es de juegos donde la regla es un número»

Tres líneas antes, el Resultado 1 «vale en toda dimensión» y los 5 y 6 «para juegos generales».
Corrección, línea 197: «Lo que este volumen **calcula** de $J$ es de juegos donde la regla es un número que
se suma; no se traslada solo a juegos donde la regla es otra cosa, como una matriz ajustada por gradiente.»

### B8 (baja) — vol. 3, líneas 124–126: «las tasas $a$ y $d$ son parámetros del montaje»

$a=g\lambda_{\mathrm{cult}}$, y $g=\Vert b^P\Vert$ se mide, no se fija (paper J, L2553). El propio volumen dice
que $a$ «combina cuánto actúa y con qué fuerza transmite» (56). Corrección: «En ese sistema la disolución
$d$ y la fuerza de transmisión son parámetros del montaje; cuánto actúa la persona se mide, y con eso $a$.»

### B9 (baja) — vol. 2, líneas 179–182 contra 188: «seguir siendo uno mismo es quedar en un estado no vacío … o en un ciclo»

Con esa definición, un *glider* perturbado que termina en un bloque quieto «sigue siendo uno mismo», y la
línea 188 dice que no vuelve. Trece de las veintidós perturbaciones dejan otra cosa no vacía.
Corrección, líneas 180–182, desde «Ahí»:

> Ahí disolverse es terminar en el estado vacío, y seguir siendo uno mismo es volver al mismo patrón, quieto
> o en un ciclo. Terminar en otro patrón no vacío no es ninguna de las dos.

### B10 (baja) — vol. 1, líneas 212–214: el Resultado 3 cita una sección

«§3.1 ⊢» es el único resultado de los vols. 1–5 sin enunciado numerado en el paper. La fila de O (6360) lo
marca ⊢, pero dice que el $1$ elegido por la resta es «prosa, no un teorema aparte». La fila «3, la resta
obliga a la misma unidad ⊢» queda así sin hogar mecanizado propio. Corrección: «3, la resta obliga a la misma
unidad | [§3.1][feebe5cc], prosa». La causa de fondo es del paper: el resultado de L380–390 merece número.

### B11 (baja) — vol. 5, línea 186 contra vol. 1, línea 71: Van Valen y Carroll

El vol. 1 atribuye el nombre a Carroll; el vol. 5, a Van Valen, sin nombrar a Carroll. Corrección, vol. 5,
186: «La Reina Roja es la de Carroll, que Van Valen (1973, *Evolutionary Theory* 1, 1–30) llevó a la
evolución.»

### B12 (baja) — vol. 3, línea 36: la rigidez del grupo, y «norma» para otra cosa

«Un grupo hace lo mismo con la suya.» El paper llama a esa rigidez «de la norma» ($\mu'$, §2.2); el volumen
llama «norma» a la disolución $d$ (57). Dentro del volumen no choca, porque la línea 55 los separa. Al pasar al
paper, sí. Corrección, línea 36: «Un grupo hace lo mismo con la suya; esa rigidez del grupo no es la norma
de la sección 3.» Clase: «norma», dos objetos (tramo 01 C2).

### B13 (baja) — vol. 5, líneas 13 y 101–102: «Girar exige … signos opuestos», sin «con dos reglas»

Desde tres reglas el giro no pide signos opuestos (paper L3787–3792, permutación cíclica). El volumen dice en
la misma página que el Resultado 1 vale en toda dimensión. Corrección, línea 13: «Con dos reglas, girar
exige que los efectos cruzados tengan signos opuestos». Línea 101: «la condición de giro, con dos reglas,
pide que …».

---

## 2. Coherencia lineal

- **Símbolos.** $c$ es lo que la meta hace sola (vol. 1, 50) y la cultura adoptada (vol. 3, 54); $g$ es una
  pendiente cualquiera (vol. 1, 103); $K$ una constante (vol. 2, 162); $\rho$ el radio espectral (vol. 2,
  157), que vol. 5 retoma con el mismo sentido (110). Cada volumen los define de nuevo y ninguno los usa
  antes de definirlos. Sin hallazgo.
- **Cadena «Lo que sigue» → «De dónde viene».** 1→2, 2→3, 3→4, 4→5: cada promesa se cumple. El 5→6 promete
  «una sola persona, que actúa por atención», y ningún volumen 1–5 nombra la atención; es el primer contacto,
  para el tramo 13.
- **$\gamma$ a lo largo de la serie.** Vol. 1: pendiente de la meta. Vol. 2: la del segundo jugador, con el
  primero en pendiente 1. Vol. 4: el juego del vol. 2 es $\alpha=1$, $\beta=\gamma$ (133). Vol. 5: la Reina
  Roja del vol. 1 es $\beta>1$ (95). Las cuatro son la misma lectura, la de la Definición 3, y coinciden con el
  libro (tramo 09, K.24). Correcto.
- **«Regla».** Vols. 4–5: un número que se suma. Vol. 5, §8, avisa que no se traslada a matrices. Bien.
- **Vol. 1, 191–192**, «ningún resultado de la serie la deduce de un modelo del entorno»: verdadero en la
  serie (ningún volumen 6–9 usa $\gamma$). El paper sí la acota (Obs. 25, §4.6), y la Obs. 25 es la sobredicha.
  La serie queda limpia justamente por no importarla.
- **Vol. 4 → vol. 5, repetición deliberada.** El vol. 5, §2, repite el juego y $J$; lo anuncia (27–28). Bien.

## 3. Grasa

- **G1 (baja).** «Se puede leer solo.» (vol. 2, 22; vol. 3, 19; vol. 5, 28) es texto sobre el texto. No lo
  corto: la guarda de orden de la serie (`tests/test_series_volumes.py`) cuenta las costuras, y esa frase
  puede estar declarando una. Revisar la guarda antes.
- **G2 (baja).** El párrafo que explica ⊢ («Cada resultado tiene su enunciado en el paper … paso a paso») se
  repite cinco veces. Es el único hogar de esa explicación en cada volumen suelto; se queda.
- **Cadencia.** Ningún párrafo de prosa pasa de 120 palabras; las frases de más de 40 son celdas de tabla o
  fórmulas. Voz en tercera persona en los cinco («Llámese», «Tómese»); sin segunda persona.

## 4. Lo que falta

### F1 (media) — vol. 3, §5: el recongelar de Lewin tiene hogar en el paper, y la serie dice que no

Cita: «o lo nuevo tiene que volverse norma, cosa que esta cuenta no mide» (119–120).

Es cierto del instrumento. Pero el paper tiene el ciclo entero en otro sistema: la Observación 26 (paper
886–898), «mover cuesta lo que costó descongelar». Ningún volumen la cita (grep de `5bcdd859` en
`manuscript/volumen-*.md`: vacío). El lector de la serie se queda con la raíz de Lewin a medias. Ojo con el
hogar: la Obs. 26 pide que el campo de las reglas se anule en el equilibrio, y el juego del vol. 4 no lo
cumple ($\bar q=J\theta\neq0$). No va en el vol. 4; va como puntero en el vol. 3 o como resultado en el vol. 6.

Corrección, vol. 3, agregar al final de §5 (después de 117):

> En el paper hay otro sistema donde el recongelar sí tiene forma: un juego de reglas cuyo campo se anula
> cuando el estado está en equilibrio. Ahí descongelar es sacar el estado de su equilibrio, mover es la
> deriva finita de las reglas mientras el estado vuelve, proporcional a ese empujón, y recongelar es el
> reposo al que se llega geométricamente, si el estado vuelve con una contracción uniforme.

Y la fila «el ciclo entero, en un juego de reglas que se congela | [Observación 26][5bcdd859] ⊢».

### F2 (baja) — vol. 5: el ciclo no se ata a «seguir jugando»

El vol. 2 trae a Carse: jugar para seguir jugando. El ciclo del vol. 5 es eso en su filo: un juego que no
termina, con margen nulo. El volumen no lo dice, ni nombra a Lewin. Corrección, vol. 5, agregar al final de
§1 (después de 34):

> Es el juego infinito del volumen 2 en su filo: nadie gana ni sale, y el giro sigue sin margen. Cualquier
> cambio de $\beta-\alpha$, por chico que sea, lo vuelve espiral hacia adentro o hacia afuera.

---

## Clases que se repiten (para el tramo 13)

1. **Un nombre que afirma**: $A$ llamada «la parte que hace girar» (A1). Buscar el mismo nombre para $A$,
   $B_A$ o «el bivector» en los volúmenes 6–9, y cualquier conclusión sobre el régimen desde $A$.
2. **Ecuación lenta leída como corrección por pasos** (A2): «para siempre», «nunca desestabiliza», «sea cual
   sea». Afecta a todo volumen que enuncie el juego lento.
3. **La puerta suelta la hipótesis que el alcance recupera** (A3): comparar cada resumen y cada «Lo que
   cambia» con su §Alcance.
4. **Una imagen que sobrevive a su medición** (A4): el *glider* en el filo.
5. **Tabla «En el paper» que cita una definición o una sección por un hecho** (B6, B10).

---

## Para el libro

Afirmaciones de la serie sobre resultados del paper, con línea. «✓» = coincide con la entrada del libro.

### Volumen 1, *La libertad no se siente; se mide*

- L56–61 Def. 3–4: $\gamma=u'(v)$, $\mathcal L=1-\gamma$ ✓. L65–69 Zenón $\gamma<1$, cinta $=1$, Reina Roja $>1$,
  por la pendiente («al correr más») ✓.
- L71–72 «Reina Roja» = $\gamma>1$, «más allá de esa cinta», nombre de Carroll.
- L74–79 ejemplo: Zenón $u=1+\tfrac12v$, Reina Roja $u=-5+2v$, a 4, 6 y 3 m/s ✓ (verificado).
- L102–104 Resultado 1 = Obs. 2: todo $g$ compatible a esfuerzo constante ✓.
- L132–135 Resultado 2 = Prop. 2: sin quiebres, errores de media cero → $\mathbb E\hat\gamma=\gamma(\xi)$;
  $\le M(v_2-v_1)$ con $|u''|\le M$. **Omite la estacionariedad** (en §8, L189).
- L142–143 Cor. 8: «la probabilidad … baja como $1/(k+1)$» — es una cota, y falta varianza acotada.
- L152–155 Resultado 3 = §3.1 (sin número): invariante para toda meta syss mismo factor; $\tfrac12\to2$ con
  vara 4, $\tfrac12\to1{,}8$ con km/h ✓.
- L184–185 libertad negativa (Berlin, Carter) no registra $\gamma$ ✓ (paper L462–467).
- L191–192 «ningún resultado de la serie deduce la curva de reacción de un modelo» (verdadero en la serie).
- L194–196 cierre: raíz 7 y «saberlo exige perturbarse».
- L219–220 «en el caso lineal más simple el mismo $\gamma$ decide si un desplazamiento se apaga o crece».

### Volumen 2, *Seguir siendo uno mismo*

- L13–15 resumen: «cuando dos personas se responden, ese factor sale del acoplamiento» — **sin $a=1$**.
- L30–33 Carse, jugar para seguir jugando (raíz 4), rotulado interpretación.
- L55–57 Resultado 1 = Def. 5 ✓. L47–50 $0{,}9^{10}=35\,\%$, $1{,}1^{10}=2{,}6$ ✓.
- L64–68 cuasi-equilibrio de Lewin = punto de asiento con $\rho<1$, no el filo ✓ (paper L531).
- L78 juego $v_{t+1}=u_t+1$, $u_{t+1}=\gamma v_t+1$ ($a=1$, $c=\gamma$); asiento $v=4$, $u=3$ con $\gamma=\tfrac12$ ✓.
- L98–101 Resultado 2 = Prop. 3(ii)/(iv), Cor. 1: con $\gamma\ne1$, converge syss $|\gamma|<1$; $|\gamma|^m$ cada
  $2m$ pasos; $\gamma=0$ en dos pasos ✓.
- L109 margen $1-\sqrt{|\gamma|}$; L112–118 juntas en $[0,1)$, opuestas bajo $0$, escape pasado $-1$ ✓ (con $a=1$).
- L121–124 Friston: acción → primera libertad, percepción → segunda (interpretación).
- L143–145 Resultado 3 = Prop. 3(iii): desviación a dos pasos $=\gamma$ veces ✓.
- L155–156 autovalores complejos con $\gamma<0$ ✓.
- L161–162 Resultado 4 = Prop. 4 sobre la linealización: $\rho<1\Rightarrow\le Kq^t$; $\rho>1$ alguno crece ✓.
- L164 margen de continuación general $1-\rho$ ✓ (paper L564).
- L184–189 *glider*: tablero = entorno, patrón = persona (raíz 6); «en su filo» — **contra** la medición de
  §2.3 (L320 del paper).
- L191–192 Resultado 5 = Lema 1 ✓.
- L216–218 alcance: respuestas rectas, primera con pendiente 1.

### Volumen 3, *Identidad y cultura*

- L23–24 ciclo de Lewin (1947): descongelar, mover, recongelar.
- L42–45 Resultado 1 = Obs. 18: factor $1-(\lambda'+\beta)$, $|\cdot|<1$ syss suma en $(0,2)$; modo
  conservado con factor 1 ✓.
- L47–48 la rigidez no decide la adopción ✓ (paper L854).
- L57 «norma» = disolución $d=\mu_{\mathrm{cult}}$; L55 separada de la rigidez.
- L62 $\dot c=ac(1-c)-dc$; $c^*=1-d/a$ ✓; ejemplo $a=1{,}5$, $d=0{,}5$, $c^*=2/3$ ✓.
- L74–79 Resultado 2 = Obs. 21: $c=0$ inestable syss $R_0=a/d>1$; $c^*$ estable con paso $h(a-d)<2$ ✓.
- L87–90 factor $1+h(a-d)$; con $R_0<1$ apaga si $h(d-a)<2$ ✓.
- L98–99 Resultado 3 = Obs. 21 (`multiplier_is_time_invariant`, `ratio_is_time_invariant`) ✓.
- L106–117 descongelar = bajar $d$ (= paper L871); sin memoria (Obs. 21) ✓; «eso no refuta a Lewin» ✓.
- L129–130 cruce medido en $R_0=1$, «pide un poco más de transmisión» ✓ (paper L850), rotulado medición.
- L145–147 tres nombres para tramos de $R_0$, una sola frontera ✓.

### Volumen 4, *La carrera de las reglas*

- L40–46 capa rápida de la Prop. 9, $|\alpha\beta|<1$, punto de asiento ✓.
- L49–51 objetivos $\tfrac12(x_P^+-x_E)^2$, $\tfrac12(x_E^++x_P)^2$ ✓. L53–55 gradiente miope ✓.
- L64–70 Resultado 1 = Prop. 6(i)–(ii) ✓.
- L80–87 Resultado 2 = Prop. 9(ii): $\bar q=J\theta$, $J$, $\mathrm{tr}J$, $\det J=2/\Delta$ ✓ (verificado); $\bar q$ es
  la $\bar g$ del paper.
- L89–92 único estacionario $0$, Nash miope estricto ✓. L96–98 $J=I+\Sigma$ ✓ (Prop. 11).
- L111–115 Resultado 3 = Prop. 9(iv) **para $\dot\theta=-J\theta$**; el resumen (L10–13) lo dice de la corrección.
- L125–130 tabla con $\alpha=-\tfrac12$: trazas, período $5{,}88$, distancias en $s=20$ ✓ (verificado con `expm`).
- L133–134 el juego del vol. 2 es $\alpha=1$, $\beta=\tfrac12$, $\mathrm{tr}J=5$ ✓.
- L148–152 alcance: seguimiento «teorema aparte»; Teorema 1 local «con partes sin demostrar» (es ◐ de
  mecanización, no de prueba).

### Volumen 5, *La Reina Roja de las reglas*

- L13–15 «girar exige signos opuestos» (sólo con dos reglas); «ningún cambio de unidades lo quita» ✓.
- L22–23 «el giro no se ve con las reglas quietas» — **régimen, no sólo $A$** (Obs. 6 estirada).
- L77–80 Resultado 1 = Prop. 7(i)–(iii) ✓; «sea cual sea $A$ … converger»: ecuación lenta.
- L82–84 $S_J=0{,}4I$ con $\beta=0{,}5$; $\pm0{,}40$, $\Vert A\Vert=1{,}14$, $\omega=1{,}07$ con $\beta=1{,}5$ ✓.
- L89–92 Def. 9 en 2D: complejos y traza $\le0$ ✓ (hogar: Prop. 12(c), Cor. 4).
- L94–99 Resultado 2 = Prop. 8: $(0;1{,}5)$ converge en espiral, $(-1{,}1;0{,}9)$ gira ✓; Reina Roja escalar
  $=\beta>1$ ✓ (K.24).
- L103–105 simetrizable syss $J_{12}J_{21}>0$ o ambos nulos ✓ (Prop. 7(iii-bis)).
- L109–111 $\rho=\sqrt{|\alpha\beta|}$, margen $1-\rho$ ✓.
- L113–124 Resultado 3 = Cor. 2: $\omega^2\Delta=2$; tabla ✓ (verificada); $\alpha\beta<0$: $\omega<\sqrt2$ ✓.
- L132–135 el que anticipa minimiza $\tfrac12\bar q^2$ ✓ (Prop. 9(vi)).
- L137–146 Resultado 4 = Prop. 9(vi), Cor. 7: silla syss $\alpha<-1$ o $\beta>1$; $\det J^{\mathrm{full}}=-0{,}049$ con
  $\beta=1{,}2$ ✓; $\alpha\ge-1$, $\beta\le1$ unilaterales ✓.
- L156–166 Resultado 5 = Obs. 6: sensibilidad $\tfrac1\Delta\bigl(\begin{smallmatrix}1&\alpha\\\beta&1\end{smallmatrix}\bigr)$ ✓; $G=0\Rightarrow A=0$ ✓; con $G\ne0$, $m\ge2$, $A$ no
  identificable ✓; «con y sin la parte que hace girar» — **estirado al régimen**.
- L168–170 Resultado 6 = Prop. 10 ✓; «y con ellas el destino» (local).
- L193–195 alcance: Resultados 5–6 con contracción uniforme y punto suave.
