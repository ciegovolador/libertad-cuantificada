# Tramo 01 — la puerta y la libertad-de-meta (paper.md, líneas 1–490)

Lector 01 de la lectura lineal del 2026-11-25. Leí las líneas 1–490 en orden, en cuatro bloques con
`Read`. Abrí, para verificar, §4.2–§4.4 (Proposición 3, Corolario 1, Proposición 4, Observación 25), §4.6
(definición de $R_0$), F.1, F.6.1, G.11, K.4 (Observación 5), K.7 (Teorema 1), L.3–L.4 (Proposiciones 16
y 21, Corolario 6), el Apéndice O y las referencias. Leí los `.v` de las Observaciones 25 y el Corolario 8 y
la guarda de unidades. Corrí `analysis/glider_push.py` (no es prueba): da 13 «otro» y 9 «vacío» en los
tres tableros, como dice el texto. Comparé con el origen, `git show af11d5a:manuscript/paper.md`.

**Cuenta**: 1 alta, 7 medias, 8 bajas. Cuatro clases de defecto, al final.

---

## 1. Errores

### A1 (alta) — líneas 26–27 y Observación 25: el margen de continuación es una cota, no el multiplicador

Cita: «En todo juego monótono, con paso chico, la pendiente de la reacción por el margen».

El resumen presenta $\gamma(1-|\lambda|)\le\eta$ como resultado nuevo. Viene de la Observación 25 (línea 742),
que llama a $|\lambda|_{\text{lenta}}:=1-\eta m_G$ «el multiplicador del modo de continuación más lento».
Eso es cierto sólo si el Jacobiano del campo $DG$ es normal, por ejemplo simétrico. En general $m_G$ es
el menor autovalor de la parte simétrica, y por Bendixson las partes reales del espectro de $DG$ están
por encima de $m_G$. Entonces el margen verdadero, $1-\rho(I-\eta DG)$, puede superar a $\eta m_G$.

**Contraejemplo verificado** (numpy): $DG=\begin{pmatrix}1&1{,}5\\0&1\end{pmatrix}$. La parte simétrica da
$m_G=0{,}25$, y la cota $\gamma_{\max}m_G=0{,}5$ se cumple. La susceptibilidad es $\gamma_{\max}=1/\sigma_{\min}(DG)=2$. Con
$\eta=0{,}1$, $\rho(I-\eta DG)=0{,}9$ y el margen es $0{,}1$. El producto es $2\cdot0{,}1=0{,}2=2\eta>\eta$.

El `.v` no lo atrapa. `freedom_product_is_the_step`, en `coq/theories/GoalFreedomMeetsContinuation.v`,
toma `rho = 1 - eta * mu` como **hipótesis**. Lo mecanizado es $\eta m_G\lVert\Delta x\rVert\le\eta\lVert f\rVert$, la
primera cota multiplicada por $\eta$. Que ese `rho` sea un radio espectral no está en ningún archivo.
El ⊢ de la fila de Apéndice O cubre el álgebra, no la identificación.

Corrección del resumen, líneas 26–27, entera:

> En todo juego fuertemente monótono, la pendiente de la reacción no pasa de la inversa de la constante
> de monotonía. Si además el campo no rota, con paso chico, la pendiente por el margen de continuación
> no pasa del paso, $\gamma(1-|\lambda|)\le\eta$.

Para el tramo 02 (Observación 25, línea 746): o se agrega «si $DG$ es simétrica» antes de llamar
multiplicador a $1-\eta m_G$, o se lo nombra «la cota de Bendixson del margen» y se dice que el margen
verdadero puede ser mayor. La raíz no es la prosa: es un nombre que hace una afirmación. Habría que
mecanizar $\rho(I-\eta DG)=1-\eta m_G$ para $DG$ simétrica y $\eta\lambda_{\max}(DG)\le1$, y poner el
contraejemplo de arriba dentro del archivo, para que podar la hipótesis rompa la compilación.

Por qué es la causa: el resumen hereda la afirmación de la Observación 25, y la Observación 25 hereda
un nombre. Corregir sólo el resumen dejaría la observación diciendo lo mismo.

### A2 (media) — línea 335: $m_G$ y $G$ se usan antes de definirse

Cita: «con pendiente a lo sumo $1/m_G$ (Observación 25)».

Un lector en orden llega a §3.1 sin saber qué es $m_G$ ni qué campo es $G$. Se definen en la línea 742.
Además el resumen dice «monótono» y la hipótesis es monotonía **fuerte** (Apéndice A, fila $m_G$).

Corrección, líneas 334–335, entera:

> En un juego cuyo campo $G$ es fuertemente monótono, con constante $m_G>0$, el corrimiento del
> equilibrio ante un empujón constante **es** la curva de reacción, con pendiente a lo sumo $1/m_G$
> (Observación 25).

Por qué es la causa: el puntero lleva la cifra y deja la definición en su hogar, dos tramos más abajo.

### A3 (media) — línea 84: el Corolario 6 citado sin su hipótesis

Cita: «Una familia de reglas separables por coordenada falla a temperatura alta».

El Corolario 6 (línea 5918) exige que $g$ no sea balanceada ni constante. Dice él mismo que con $g$
constante la regla $\pm s_i$ sobrevive a toda temperatura. También que $s_1\cdot\mathrm{Maj}_3$ es separable con
$g$ balanceada. Leída como «las reglas separables», la frase es falsa con el contraejemplo del propio
paper. El resumen (líneas 36–37) sí lleva la hipótesis.

Corrección, líneas 83–85, entera:

> Las reglas lineales se recuperan a toda temperatura. Una regla que es una vecina por una función no
> balanceada y no constante de las demás falla a temperatura alta en algún vecindario (Corolario 6,
> Apéndice L.4). La clasificación general queda abierta (Apéndice N).

Por qué es la causa: la reformulación resumió el nombre de la familia y soltó la condición que la define.

### A4 (media) — línea 89: «criterio exacto» para un teorema local y condicional

Cita: «con su propio criterio exacto de estabilidad (Teorema 1, Apéndice K.7)».

El Teorema 1 (línea 3666) es **local**, supone la estabilidad rápida local en $\theta^*$, y su inciso (iii)
es inconcluso cuando $\min\mathrm{Re}\,\mathrm{spec}(J)=0$. Apéndice O le pone ◐. «Exacto» califica sin restringir,
y además borra la hipótesis que el resumen declara abierta (líneas 29–31).

Corrección, líneas 88–89, entera:

> Si cada jugador reescribe su propia regla mientras el otro reescribe la suya, aparece una escala más
> lenta, el **juego lento de reglas**. Su estabilidad local la decide el espectro del Jacobiano del juego,
> si la capa rápida es estable (Teorema 1, Apéndice K.7).

Por qué es la causa: un adjetivo de calificación ocupó el lugar de la hipótesis.

### A5 (media) — líneas 297–298: un «sólo si» que el apéndice no prueba

Cita: «una cabeza sola es el Juego de la Vida sólo si su consulta ya trae».

F.6.1 da tres obstrucciones para formas concretas de cabeza. Dice también que «una cabeza con claves de
posición y estado a la vez, en una capa posterior, queda fuera de las tres». El cuerpo afirma una
condición necesaria general que el apéndice deja abierta. Las líneas 317–319 lo dicen bien, y repiten.

Corrección, líneas 296–299, entera (fusiona las dos apariciones; las líneas 317–319 se cortan):

> Medida, no es la construcción de la Proposición 1: la atención recoge **posiciones** y la regla vive
> repartida en las capas densas (MLP, perceptrón multicapa). Ninguna cabeza ciega al contenido realiza la
> regla de la Vida, y tampoco una cuyas claves y virtudes lean sólo el estado de cada vecina; la
> Proposición 1 lo logra porque $\mathrm{enc}$ pone la configuración en la consulta (Apéndice F.6.1). La
> lectura $T\to0$ se sostiene: enfriar no daña y calentar destruye la regla.

Y las líneas 315–319 quedan:

> Atención dura con claves ortonormales más una tabla de virtudes **es** una búsqueda en diccionario. Lo
> que se agrega son dos imposibilidades mecanizadas y un margen garantizado a temperatura finita
> (Apéndice F.6.1; verificación mecánica en el Apéndice O).

Por qué es la causa: el cuerpo generalizó tres obstrucciones a una caracterización.

### A6 (media) — líneas 328 y 361: la pendiente leída como nivel

Citas: «si menos, avanza» (328); «con $\dot s=-r$ constante la brecha se cierra en $s_0/r$» (361).

$\gamma<1$ dice que empujar más **acerca más**: es el signo de $r'$. Que la brecha se cierre es el signo de
$r$, la alcanzabilidad, que las líneas 355–357 separan a propósito. Con $\gamma<1$ y $u(v)>v$ la brecha se
abre igual. Es justo la confusión que la Observación 2 nombra: leer la pendiente desde el nivel.

Corrección, línea 328, la frase: «si más que el empujón, uno está cautivo; si menos, empujar más acerca.»

Corrección, fila Zenón de la tabla, columna Imagen, entera:

> Aquiles y la tortuga: la serie de etapas de Zenón suma un tiempo finito; si además $v>u(v)$, con
> $\dot s=-r$ constante la brecha se cierra en $s_0/r$

Por qué es la causa: la imagen del origen («se siente asintótico, es finito») presupone alcanzabilidad,
y la fila la atribuye al signo de $\gamma$.

### A7 (baja) — líneas 397–399: el Corolario 1 sin $a=1$

Cita: «En el juego bilateral discreto (Corolario 1), con $\gamma<-1$ el destino».

El Corolario 1 vale con $a=1$, la persona que traslada uno a uno el esfuerzo observado. Sin esa
hipótesis el destino lo decide $|ac|$ (Proposición 3(ii)), no $\gamma$.

Corrección, líneas 397–399, entera:

> En el juego bilateral discreto, cuando la persona traslada uno a uno el esfuerzo observado
> (Corolario 1), con $\gamma<-1$ el destino es oscilación creciente y escape, igual de inestable que
> $\gamma>1$ desde el otro lado.

Por qué es la causa: la misma clase que A3, una reformulación que suelta la hipótesis.

### A8 (baja) — línea 336: «su tasa» parece la de la curva de reacción

Cita: «Con la brecha alineada, su tasa es un autovalor del mapa acoplado».

El sujeto anterior es la curva de reacción. Pero §4.4 (línea 722) dice que lo que es autovalor es la
tasa propia de la **brecha**, y que $\gamma$ cae en el espectro sólo en $\gamma\in\{0,1\}$.

Corrección: «Con la brecha alineada, la tasa propia de la brecha —no $\gamma$— es un autovalor del mapa
acoplado (§4.4).»

### A9 (baja) — líneas 274–277: «semi-conjugación» y «bisimulación» por una factorización

Cita: «una **semi-conjugación en el límite** entre los dos sistemas, una **bisimulación funcional**».

La identidad es $F_{CA}=\lim G_{att}(T)\circ\mathrm{enc}$: una factorización. Una semi-conjugación pide
$h\circ F=G\circ h$ con el mismo $h$ a los dos lados. G.11 ya dice lo que vale: los dos sistemas son
deterministas y coinciden en el límite, así que sus trayectorias son las mismas.

Corrección, líneas 275–277, entera:

> —aplicar el autómata da lo mismo que codificar y aplicar la atención fría: en el límite, las dos
> dinámicas sobre configuraciones coinciden, y con ellas sus trayectorias (Apéndice G.11)—.

Las citas de coálgebras (Park, Milner, Rutten) ya tienen otro hogar verificado con grep: §6.2, línea
1152, y G.11 nombra a Milner. Cortarlas aquí no deja ninguna referencia huérfana.

### A10 (baja) — línea 101: un puntero que no lleva la afirmación

Cita: «lo satisface toda función de los dos (Observación 1)».

La Observación 1 dice que, elegidas las dos piezas, el campo es la atención. No dice que toda función
de $P$ y $E$ cumpla a Lewin. Corrección: borrar «(Observación 1)» de esa frase.

### A11 (baja) — líneas 145–146: $b=V_{i^\star}$ sin máximo único

Cita: «A $T\to0$ esa lectura es literalmente una llamada, $b=V_{i^\star}$».

Con empates el límite promedia. Corrección: «A $T\to0$, con un único máximo, esa lectura es literalmente
una llamada, $b=V_{i^\star}$ (Apéndice F.1).»

---

## 2. Coherencia lineal

### C1 (media) — líneas 112–113 contra la Definición 4: el eslogan llama libertad a la conducta

Cita: «la libertad instantánea de un agente es su subjetividad sobre sus condiciones».

La línea siguiente dice que, formalizado, el eslogan **es la conducta**. Doscientas líneas después la
libertad-de-meta es $1-\gamma$, la respuesta del entorno a esa conducta. Un lector en orden ve tres
cosas llamadas libertad. La raíz «respuesta» dice que la libertad no está en la conducta sino en cómo
responde el entorno.

Corrección, líneas 112–113, entera:

> El eslogan del que nació el proyecto es $S/C=(V\cdot N)/C$, la subjetividad sobre las condiciones.
> Formalizado, no mide la libertad: *es* la conducta. La libertad sale después, de cómo responde el
> entorno a esa conducta (§3, §4).

Por qué es la causa: el texto conserva una definición del origen que el resto del paper refutó.

### C2 (media) — «norma» nombra dos objetos: $\mu'$ (línea 236) y la tasa de $R_0$ (líneas 29, 71)

Citas: «$\mu'$ la de la **norma** del entorno» (236); «supera la resistencia de la norma, $R_0>1$» (71).

§2.2 dice que $\mu'$ es la rigidez de la norma. El resumen y §1 deciden la socialización con $R_0$, cuya
norma es $\mu_{\mathrm{cult}}$, una tasa del instrumento. §4.6 (línea 839) aclara que son distintas, 470
líneas después. El resumen dice además «disolución de la norma» y §1 «resistencia de la norma»: dos
palabras para el mismo denominador.

Corrección, línea 71: «si la identidad que una persona transmite supera la tasa con que la norma la
disuelve, $R_0>1$, la cultura del entorno la adopta».

Corrección, agregar al final de la línea 239:

> La socialización de §1 no la decide $\mu'$: la decide $R_0$, una razón entre dos tasas del instrumento
> de §4.6, distintas de estas rigideces.

Clase: la memoria registra la misma colisión de «norma» en el volumen 3. Conviene buscarla en los demás.

### C3 (media) — líneas 453–458 contra el Corolario 8 (línea 438)

Cita: «exige zona de indiferencia o teoría de estimación puntual, no desarrollada aquí».

Quince líneas antes, el Corolario 8 decide el lado de $1$ para un $\gamma$ continuo, con una zona de
indiferencia explícita: el sesgo $M\Delta v$. La frase quedó de antes del corolario.

Corrección, líneas 453–458, entera:

> **Con ruido**, la decisión «¿libre o cautivo?» tiene dos formas. Con hipótesis simples
> $\gamma=\gamma_0$ contra $\gamma=\gamma_1$ y una zona de indiferencia declarada, es la prueba secuencial de
> Wald (1945) en su forma exacta (Apéndice I; SPRT, *Sequential Probability Ratio Test*). Con un
> $\gamma$ continuo, el Corolario 8 da una regla de tamaño fijo: la zona de indiferencia es el sesgo
> $M\Delta v$, y el error baja como $1/(k+1)$. La versión secuencial del caso compuesto no está
> desarrollada aquí.

### C4 (media) — línea 77 y línea 320: el *glider* «en su filo» y toda perturbación lo deshace

Citas: «es la imagen de la segunda libertad en su filo» (77); «Cada una de las 22 perturbaciones … lo
deshace» (320).

El filo, según §1 (líneas 58–59), es que una perturbación «ni crezca ni se apague». La medición dice que
toda perturbación de una celda lo destruye: nueve vacían el tablero y trece dejan otra cosa. Eso no es
neutral; es margen negativo. Lo neutral es la traslación a lo largo de su propia órbita. Además la
línea 291 acaba de decir que las dos libertades no pasan solas al autómata.

Corrección, líneas 76–78, entera:

> En el Juego de la Vida (*Game of Life*) un *glider*, que se mueve sin dejar de ser el mismo patrón, es
> la imagen de la segunda libertad sin margen: sigue siendo él mismo mientras nada lo toca, y todo
> empujón de una celda lo deshace.

En la línea 320, «pero sin margen» queda, y se agrega al final de la frase: «una imagen, no una
instancia de la Definición 5». El tramo 02 tiene la misma frase en la línea 493 («caras del mismo filo»).

### C5 (baja) — línea 244: «de cada jugador» contra la Proposición 4

Cita: «la continuación de cada jugador queda gobernada por el radio espectral del Jacobiano».

La Proposición 4 insiste en que es el Jacobiano del mapa completo, «no el de un bloque». Corrección:
«la continuación del juego queda gobernada por el radio espectral del Jacobiano del mapa completo
(Proposición 4)».

### C6 (baja) — línea 475: «repetir hasta convergencia» y, seis líneas abajo, sin convergencia

Cita: «repetir hasta convergencia».

La misma caja dice que el lazo no tiene garantía de convergencia ni punto fijo a través de una frontera.
Corrección: «(2) **Ajustar**: si $\hat\gamma\ge 1$, reducir el esfuerzo o cambiar la estrategia de acción
hasta que $\hat\gamma<1$, y volver a sondear.» Se cae también la lista «(curriculum, exploración,
meta-aprendizaje)», que no restringe nada.

### C7 (baja) — $r$ con dos significados en el tramo

Línea 265: $r$ es el radio del vecindario. Línea 347: $r(v)$ es la tasa de cierre. Línea 749 (tramo 02):
$r$ es el cociente de rotación. Apéndice A no declara las tres. Corrección mínima: en la Proposición 1,
«$2r+1$» pasa a «$2\ell+1$» con $\ell$ el radio, en las tres apariciones de las líneas 264–266.

---

## 3. Grasa

### G1 (baja) — las dos elecciones de modelado, tres veces en 160 líneas

Líneas 11, 101 y 164–167 dicen que la valencia bilineal y la normalización exponencial no las impone
Lewin. El hogar es la Observación 1. Corrección, línea 101: cortar «con dos elecciones de modelado que
Lewin no impone, una valencia bilineal y una normalización exponencial. No las impone porque «la conducta
depende de la persona y de su entorno» lo satisface toda función de los dos (Observación 1)», y dejar:

> Formalizado al mínimo, ese campo es la fórmula de atención de los *transformers*. «La conducta depende
> de la persona y de su entorno» lo satisface toda función de los dos, así que la forma es una elección.

### G2 (baja) — líneas 414–416: el autómata «da el mismo límite con otro remedio»

Cita: «Un autómata da el mismo límite con otro remedio: predecir qué hará exige correrlo».

No es el mismo límite: la Observación 2 habla de la pendiente a insumo constante, F.5 de la
irreducibilidad. Tiene otros hogares verificados: F.5 y §7 (línea 1227, Culik y Yu). Corte propuesto:
la frase entera; la línea 416 queda «La forma mínima usa dos niveles:».

### G3 (baja) — líneas 433–435: nota sobre la nota

Cita: «Nota de primer orden, no un estimador desarrollado».

Queda sólo lo que delimita: «El $\Delta v$ óptimo (*tradeoff* sesgo-varianza) queda abierto; la varianza
de varias repeticiones y el lado del filo son el Corolario 8.»

Nota de cadencia: 18 párrafos del tramo pasan de 120 palabras (por script). Los peores son la
Definición 1 (295), la caja de la prescripción (285) y el párrafo del *glider* (260). No propongo cortes
ahí más allá de A5, C4 y C6.

---

## 4. Lo que falta

### F1 (baja) — «seguir jugando» está en el resumen y no en §1

La raíz 4 aparece en la línea 20 y no vuelve hasta §4.4 (línea 765). §1 presenta la segunda libertad
sin ella. Corrección, agregar al final de la línea 61:

> El fin de cada jugador no es ganar sino seguir jugando (Carse, 1986).

### F2 (baja) — el ciclo de Lewin no llega a la puerta

El origen leía «descongelar → mover → recongelar» como bajar $\gamma$ bajo $1$, moverse y volver a
subirlo. Hoy el ciclo vive en §4.6 y en la Observación 26 (línea 886), y §1 no lo nombra. Corrección,
agregar tras la línea 72:

> El ciclo de Lewin —descongelar, mover, recongelar— tiene también su forma: mover cuesta lo que costó
> descongelar (Observación 26, §4.6).

Las otras raíces están en el tramo: Lewin (10, 49–53, 106–110), respuesta (53), medir (17–19, 403–416,
451, 460), identidad y cultura (69–72, 235–236), patrón y persona (254–255), cierre (9).

---

## Clases que se repiten (para los tramos siguientes)

1. **Reformulación que suelta una hipótesis**: A1 («monótono» por «fuertemente monótono» y sin «no
   rota»), A3, A4, A5, A7, A11. Para cada cita de un resultado, comparar con el libro mayor.
2. **Un nombre que afirma**: $|\lambda|_{\text{lenta}}:=1-\eta m_G$ se llama multiplicador sin serlo. El `.v`
   lo toma como hipótesis. Buscar `rho = ` y `:= 1 -` en hipótesis de teoremas citados como ⊢.
3. **Pendiente leída como nivel**: A6. Es la confusión que la Observación 2 prohíbe. Buscar «avanza»,
   «se cierra», «alcanza» atribuidos al signo de $\gamma$.
4. **Un nombre, dos objetos**: «norma» ($\mu'$ y $\mu_{\mathrm{cult}}$), $\gamma$ ($u'(v)$ escalar y la
   susceptibilidad vectorial del equilibrio, línea 335 y Observación 25), «libertad» (eslogan y
   $1-\gamma$), $r$.
