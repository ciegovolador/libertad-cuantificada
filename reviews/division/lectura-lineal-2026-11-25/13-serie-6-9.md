# Tramo 13 — la serie, volúmenes 6 a 9, en orden

Lector 13. Leí entero y en orden, con `Read`, línea por línea: `manuscript/volumen-6-la-atencion-tiene-energia-libre.md`
(237 líneas), `volumen-7-empujar-una-regla.md` (216), `volumen-8-reglas-que-sobreviven-al-calor.md` (198) y
`volumen-9-el-peso-de-la-clave-correcta.md` (182). Antes leí el `README.md` del relevo, `libro.md` entero (tramos
01–10), los títulos de los hallazgos de 01 a 10 y `12-serie-1-5.md` entero.

Contra el paper abrí los enunciados que los volúmenes citan: Proposición 24 (paper 4169–4238), Observaciones 8, 9,
10 y 11 (4504–4623), Observación 16 (4423–4479), Proposición 16 (5594–5653), Proposición 17 y 18 (5656–5733),
Proposición 21, su atribución y el Corolario 6 (5815–5974), y F.6.1 (2062–2079).

Verifiqué con Python o a mano cada cifra de los ejemplos. Vol. 6: la órbita $p\leftarrow p-\tfrac14\tanh p$
desde 2 (1,76; 1,52; 1,30; 1,08; 0,014 a los veinte pasos), $\ln(2\cosh2)=2{,}02$, la órbita de período dos con
$\eta=3$, la órbita con $c=+1$. Vol. 7: Resultados 1–4 derivados a mano, y el ejemplo de la paridad ($-0{,}32$).
Vol. 8: $g=\tfrac23$, $T^\star=0{,}25$, cota 0,97, $\sigma=0{,}87$, $b=0{,}76$, Vida $g=\tfrac29$, $T^\star=0{,}032$,
140 de 512, el umbral $\sigma<\sqrt2-1$ de $x_1\mathrm{OR}(x_2,x_3)$. Vol. 9: 0,009, 178, 0,23, 0,89, y las cifras de
LifeGPT contra el libro (tramo 04, F.6.1). **Todas coinciden.** Las referencias (DOI, arXiv) coinciden con la
bibliografía del paper.

## Resumen

Ninguna alta, cinco medias, nueve bajas. La serie 6–9 está limpia de las sobredichas grandes del paper: ninguna
cita la Observación 25 (ni la versión vieja ni la reescrita), ni «sin rigidez no hay *small-gain*», ni el
retardo, ni el bivector, ni la Observación 6. Las tres fallas que importan:

1. **Media.** Vol. 6 repite «$V=C$ nunca atractor» sin $W_q=I$ (162–163, 186–187). Dentro del mismo volumen, con
   $W_q=-I$ y $W_v=I$ el lazo es $-I$, disipa, y el Resultado 2 dice que la persona llega.
2. **Media.** Vol. 6, Resultado 2 (122–123), dice «toda trayectoria llega» sin «en tiempo continuo», y la línea
   176 dice que con paso grande la persona no vuelve aunque el lazo disipe. Es la clase del tramo 10 y del 12 A2.
3. **Media.** Vol. 6, 174–175: «los Resultados 2 y 5 valen lejos del punto»; el 5 es lineal, y el propio
   Alcance (208–209) lo dice. Debe ser el 3.

---

## 0. Los pendientes del relevo, contra los volúmenes 6–9

| Sobredicha del paper | ¿En vols. 6–9? |
|---|---|
| Obs. 25, el lazo $\gamma(1-\lvert\lambda\rvert)\le\eta$ (reescrita: vale siempre con el margen de un paso; el asintótico sólo si la rotación respeta un modo lento) | **No aparece.** Ningún volumen 6–9 usa $\gamma$ ni la Observación 25 (grep: las únicas «Observación» son 8, 11, 16 y 20). Nada que juzgar contra la reescritura. |
| «Sin rigidez de identidad no hay vía *small-gain*» | **No.** Vol. 6 no trae la rigidez; ver F1, donde la Prop. 24(iv) la contradice a favor. |
| «Con potencial el retardo sólo enlentece» | **No aparece.** |
| «La rotación / el bivector nunca perjudica a $m=2$» | **No aparece.** Vol. 6, 114–116, dice que la parte antisimétrica no entra en la condición de disipar; correcto para la Prop. 24, que no la pide. |
| «$V=C$ nunca atractor» sin $W_q=I$ | **Sí**, vol. 6 (A1). |
| Obs. 6 estirada al régimen; «la parte que gira» por $A$ o $B_A$ | **No aparece.** |
| «Para siempre», «sea cual sea» del tiempo continuo leído como el juego por pasos | **Sí**, vol. 6, Resultado 2 (A2). Vol. 9, 92, «para siempre» es correcto: la Prop. 16(iii) vale para todo $k$ del iterado. |
| Resumen que suelta la hipótesis que el alcance repone | **Sí**: vol. 6 (A4, valores que leen la clave), vol. 7 (A5, claves de cubo; el alcance tampoco la repone), vol. 8 (B3). |
| Una medición leída como teorema | **No.** Vol. 9 rotula la de LifeGPT como medición en el texto (121) y en la tabla (171). |

---

## 1. Errores

### A1 (media) — vol. 6, líneas 162–163 y 186–187: «$V=C$ nunca atractor» sin la consulta igual al estado

Citas: «una atención que devuelve lo mismo que reconoce empuja a la persona lejos» (162–163); «con valores iguales
a las claves, la persona se aleja (Resultado 4)» (186–187).

El Resultado 4 (= Observación 8) supone que la consulta es el estado mismo, $W_q=I$; el enunciado lo dice (156).
Las dos frases lo sueltan. Sin él son falsas, y el propio volumen lo muestra: con $W_q=-I$ (invertible) y $W_v=I$
(valores iguales a las claves), el lazo es $W_qW_v=-I$, disipa, y el Resultado 2 da la llegada. Es la
Observación 10 del paper: $V=C$ es $c>0$ sólo con $W_q$ conforme a $+I$; con $W_q=-I$ es la rama saciada
(libro, tramo 08, Obs. 10 y A2).

Corrección, vol. 6, 162–163, entera:

> **Lo que cambia para el lector:** cuando la consulta es el propio estado, una atención que devuelve lo mismo
> que reconoce empuja a la persona lejos de su punto de asiento.

Corrección, vol. 6, 186–187, desde «Este volumen suma»:

> Este volumen suma la conducta al estado, y ahí, con la consulta igual al estado y valores iguales a las
> claves, la persona se aleja (Resultado 4): la diferencia entre reemplazar y sumar es la que decide.

Por qué es la causa: el «Lo que cambia» se escribe como moraleja y no carga la hipótesis del resultado. Es la
misma deriva que el tramo 08 encontró en la fila «Multiplicidad a $R\ge3$» del paper; el volumen la heredó.
Clase: **reformulación que suelta una hipótesis**. Buscar «valores iguales a las claves» y «$V=C$» en todo
`manuscript/` y `sources/`.

### A2 (media) — vol. 6, líneas 122–123: «toda trayectoria llega» sin «en tiempo continuo»

Cita: «Si el lazo disipa, existe un punto de asiento y toda trayectoria llega a él».

La Proposición 24(i) da estabilidad global para $\dot p=b(p)$. Para la repetición $p\leftarrow p+\eta b$ la da
sólo bajo el umbral, que es la segunda frase del Resultado. La primera frase, sin calificar, afirma la llegada de
la repetición, y la línea 176 la refuta: con $\eta=3$ en el ejemplo la persona no vuelve aunque el lazo disipe.
La tabla (221) ya separa «llegada en tiempo continuo»; el texto no.

Corrección, vol. 6, 122–123, desde «Si el lazo disipa»:

> **Resultado 2 (convergencia).** Si el lazo disipa, existe un punto de asiento, y en el límite de tiempo continuo
> toda trayectoria llega a él; por lo tanto es el único. En la repetición con paso $\eta$, la llegada está
> garantizada, a velocidad geométrica, cuando

Corrección, vol. 6, resumen, 16–18, desde «Si el lazo disipa»:

> Si el lazo disipa, es decir, empuja siempre hacia atrás, la persona llega a su punto de asiento, con un tamaño
> de paso que se calcula y lo garantiza; con un paso mayor puede no llegar.

Por qué es la causa: el Resultado 1 abre con «en el límite de tiempo continuo», y el 2 lo hereda en silencio.
Clase: **ecuación lenta (aquí, el flujo continuo) leída como la repetición por pasos**, la dominante de los tramos
10 y 12. Vol. 6 es el único de 6–9 con esa forma.

### A3 (media) — vol. 6, líneas 174–175 contra 208–209: «los Resultados 2 y 5 valen lejos del punto»

Cita: «los Resultados 2 y 5 valen lejos del punto, no sólo cerca».

El Resultado 5 (Prop. 24(iii)) es inestabilidad **lineal**: «la repetición linealizada tiene ahí una dirección
que se agranda» (172). El Alcance dice lo mismo: «Los resultados 4 y 5 hablan de la repetición linealizada; el
3, de toda trayectoria» (208–209). Los globales son el 2 y el 3.

Corrección, vol. 6, 174–176, desde «En el lenguaje»:

> En la primera interpretación del volumen 2, volver al punto de asiento es seguir siendo uno mismo. A diferencia
> del criterio de aquel volumen, los Resultados 2 y 3 valen lejos del punto, no sólo cerca. Con un paso demasiado
> grande, como $\eta=3$ en el ejemplo, la persona deja de volver aunque el lazo disipe.

Por qué es la causa: un puntero a un número de resultado escrito a mano, sin guarda que lo compare con el
alcance. Clase: **puntero al resultado equivocado**.

### A4 (media) — vol. 6, resumen 10–20: el lazo sin «valores que leen la clave», que el Alcance repone

Cita: «Cuál de los dos casos ocurre lo decide un solo objeto, el **lazo**» (13).

El lazo $W_qW_v$ existe sólo si $V_i=W_vC_i$, con $W_q$ invertible y claves que rodean al origen (62–69). El
Alcance lo repone: «Si el valor no pasa por la clave, la energía libre no tiene por qué bajar» (207). La puerta
no dice ninguna de las tres condiciones.

Corrección, vol. 6, 13–14, desde «Cuál de los dos»:

> Cuando lo que la persona obtiene de cada región es una lectura lineal de su clave, cuál de los dos casos ocurre
> lo decide un solo objeto, el **lazo**: lo que la persona lee del entorno, compuesto con lo que obtiene de él.

Por qué es la causa: es la clase 3 del tramo 12, **la puerta suelta la hipótesis que el alcance recupera**.

### A5 (media) — vol. 7, resumen 13–17 y Alcance 189–190: el operador de ruido sin las claves de cubo

Citas: «La temperatura agrega a la regla un ruido con nombre propio, el operador de ruido» (13–14); «El volumen
trata una sola lectura, no una dinámica en el tiempo» (189).

La Proposición 21(i) y la Observación 16 valen con claves en los vértices normalizados del cubo y consulta igual
a la clave del vecindario. Con las claves *one-hot* de la Proposición 1, que son las del puente principal del
paper, la temperatura no actúa carácter por carácter: los pesos no factorizan. El §3 (83–87) fija las claves de
cubo, y el §6 (183) las nombra; ni la puerta ni el Alcance lo hacen. Además, la respuesta como «derivada discreta
vista a través de ese ruido» (15–16) pide que la consulta sea una esquina (Resultado 3).

Corrección, vol. 7, 13–17, desde «La temperatura agrega»:

> Con cada vecindario como una esquina de un cubo, la temperatura agrega a la regla un ruido con nombre propio,
> el operador de ruido; a temperatura cero, la regla vuelve intacta. En las esquinas, la respuesta a un empujón
> es la derivada discreta de la regla, cuánto cambia al dar vuelta un bit, vista a través de ese ruido. Y,
> conocida la temperatura, fijar un solo bit en sus dos valores alcanza para conocer esa respuesta.

Corrección, vol. 7, 189–190, entera:

> El volumen trata una sola lectura, no una dinámica en el tiempo, y una sola elección de claves, las esquinas
> del cubo; con otras claves la temperatura no es el operador de ruido. No dice todavía cuándo redondear la
> lectura devuelve la regla; eso, también a lo largo del tiempo, es el tema del volumen 8.

Por qué es la causa: el volumen fija las claves en el ejemplo y las da por supuestas desde ahí. Clase:
**la puerta suelta la hipótesis**; aquí el alcance tampoco la repone, que es peor. Es la misma omisión del paper
en §7 (libro, tramo 02, L1226: «reglas lineales sobreviven a toda $T$» sin claves de cubo).

### B1 (baja) — vol. 6, líneas 33 y 174 contra vol. 2, 173–176: volver al origen, ¿conservarse o apagarse?

Cita: «Ese punto no es la nada: volver a él es conservarse, no desaparecer» (33).

El vol. 2 dice que volver al punto de asiento es conservarse o apagarse según el punto, y que con el punto de
asiento en cero «volver ahí es apagarse» (173). El ejemplo del vol. 6 llega exactamente al origen. Un lector en
orden lee una contradicción. No lo es: en el vol. 6 el estado es una posición frente a las regiones, y el origen
es sólo el centro de las claves. El volumen no lo dice.

Corrección, vol. 6, 33–34, desde «Ese punto»:

> Ese punto no es la nada: aquí el estado es una posición frente a las regiones, y su origen es sólo el centro
> de las claves. Volver a él es conservarse, no desaparecer, la primera interpretación del volumen 2.

La corrección de 174 va en A3. Clase: **una interpretación del vol. 2 usada sin decir cuál de las dos**.

### B2 (baja) — vol. 6, línea 82: «un solo número, $c$, separa a una persona que vuelve»

Con $c=-1$ y $\eta\ge2$ la persona no vuelve (132–134). Corrección: «**Lo que cambia para el lector:** un solo
número, $c$, separa a una persona que vuelve de una que se va, siempre que el paso sea chico.»

### B3 (baja) — vol. 8, resumen 21–23 y Alcance 170–171: las tres familias sin «claves de cubo»

El Resultado 4 lo dice (131); la puerta y el Alcance no, y «De dónde viene» promete «cualquier elección de claves»
(28). Que la Vida falle a temperatura alta vale con cualquier familia finita de claves (los pesos se emparejan);
que un solo término acierte a toda temperatura es de las claves de cubo.

Corrección, vol. 8, 21–23: «Con claves en las esquinas del cubo, algunas reglas aguantan cualquier temperatura y
otras no; en tres familias la forma de la regla lo decide, y en general la pregunta sigue abierta.»

Corrección, vol. 8, Alcance, agregar al final: «Los Resultados 1 a 3 valen con cualquier familia de claves; el 4,
con las esquinas del cubo.»

### B4 (baja) — vol. 7, líneas 38 y 153: «el empujón más chico posible es cambiar un bit»

La consulta es real (86–87) y el Resultado 2 es una derivada: el empujón es infinitesimal, y la línea 153 lo
dice («El empujón infinitesimal no se observa»). Lo que el bit da es el empujón finito más chico que se observa.
Corrección, 38–39, desde «Acá ese error»: «Acá ese error desaparece, porque la lectura depende de cada bit de la
consulta a través de una forma conocida, $\tanh(\tau a_l)$, y dos valores del bit la fijan entera.»

### B5 (baja) — vol. 7, líneas 41–42 y 148–149: «qué permite una regla», sin definición

«Medir una libertad es empujar» (32) y después «lo que una regla deja hacer» (148). Ninguna de las dos libertades
de la serie es la sensibilidad de una regla a su entrada. Clase del tramo 12, **un nombre que afirma**.
Corrección, 148–149: «**Lo que cambia para el lector:** lo que una regla responde en la dirección de un bit es su
derivada discreta en ese bit, vista a través del mismo ruido.» Y 41–42: «“cuánto responde una regla” pasa a ser
una cuenta sobre la respuesta a un empujón.»

### B6 (baja) — vol. 6, tabla, línea 218: la identidad $(V\cdot N)/C=b$ citada a la Definición 2

La identidad es la Observación 1 (`4190e4b7`, «la conducta es atención»); la Definición 2 define $S$ y $Z$. Clase
5 del tramo 12, **tabla que cita una definición por un hecho**. Corrección de la fila: «la conducta como
$(V\cdot N)/C$ … | [Observación 1][4190e4b7] ⊢, [Definición 2][35dbd699]». La definición del enlace la regenera
`analysis/doc_refs.py`.

### B7 (baja) — vol. 9, Alcance 156–159: el sorteo mismo es una lectura agregada

El Alcance dice que la independencia entre celdas es un supuesto agregado. El paper dice más: el sorteo por pesos
es la «lectura de política de muestreo» (Obs. 13), no la conducta $b$ de la Definición 1 (Prop. 17, 5659–5660).
Corrección, 157: «El sorteo es una lectura agregada al modelo, cuya conducta es el promedio $b$; y el recorrido
sorteado supone además que las celdas sortean por separado, otro supuesto y no una consecuencia.»

### B8 (baja) — vol. 9, líneas 145–147: el Resultado 2 junto a las métricas de bisimulación

«distancias … que descuentan los pasos futuros como el Resultado 2» invita a leerlo como una de ellas. La Prop. 18
dice que no se prueba la equivalencia (5714–5716). Corrección: agregar «El Resultado 2 se inspira en ellas, sin
ser una: no hay equivalencia probada con su construcción.»

### B9 (baja, sospecha) — vol. 9, tabla 171: «Apéndice F.6» para una medición que está en F.6.1

El enlace `46027b36` es F.6, la instancia del puente; la medición de LifeGPT está en F.6.1 (paper 2070). No
encontré un id propio de F.6.1 en `result-ids.json`; si existe, la fila debe citarlo. Si no, «F.6» es el ancla
más cercana y el hallazgo cae.

---

## 2. Coherencia lineal

- **Cadena «Lo que sigue» → «De dónde viene».** 5→6 promete «una sola persona, que actúa por atención … para toda
  trayectoria» y el 6 la cumple. 6→7, 7→8 y 8→9 se cumplen palabra por palabra. El 9 anuncia un volumen 10 «no
  en esta edición»: la serie cierra en una promesa abierta, dicha como tal.
- **Símbolos.** Vol. 6 llama $F$ a $\ln Z$; el vol. 2 no usa $F$, y los volúmenes 7–9 no lo usan, así que no hay
  choque dentro de la serie. Al pasar al paper, $F$ es el mapa rápido (Def. 7, Prop. 4); anotarlo para el tramo
  14. Vol. 7 renombra $\rho$ del paper como $\sigma$ y $T_\rho$ como $\mathsf R_\sigma$, y evita así el choque con
  el radio espectral $\rho$ de los vols. 2 y 5: bien, y el vol. 8 lo sigue. Vol. 9 renombra la Δ y la $m$ de la
  Obs. 20 como $h$ y $r$, y la $N$ de celdas de la Prop. 18 como $L$: evita el choque con la consulta $N$.
  Vol. 9 usa $\mu$ como descuento; en la serie no tiene otro dueño.
- **«Regla».** Vols. 4–5: número que se suma; vol. 7, 30–31, avisa el cambio de sentido. Bien.
- **El *glider*.** Vol. 8, 121–123, «el calor no le quita la identidad» por debajo de $T^\star$: correcto (Prop.
  16(iii), toda la órbita), y compatible con el vol. 2 corregido (tramo 12 A4): sin perturbación no hay pérdida.
- **«Persona» en el autómata.** Vol. 7, 59–60, dice que la celda lee como una persona y que la persona es el
  patrón: dos mapeos en una frase. Menor; se lee.
- **Voz.** Tercera persona en los cuatro («Supóngase», «Sea»); sin segunda persona. Ningún párrafo pasa de 120
  palabras salvo la línea 190 del vol. 6 (referencias) y el Resultado 2 del vol. 9 (76), que son enunciado y cita.

## 3. Grasa

- **G1 (baja).** «se puede leer solo» (vol. 6, 26; 7, 22; 8, 28–29; 9, 22–23), como en el tramo 12: revisar
  `tests/test_series_volumes.py` antes de cortar.
- **G2 (baja).** Vol. 8, 40–41, «la temperatura deja de ser un sí o un no y pasa a tener un precio»: no restringe
  nada que el Resultado 3 no diga. Candidata a cortar; el «Lo que cambia» puede ser «la temperatura que la regla
  aguanta se calcula: depende sólo de la separación entre claves y del número de vecindarios».
- Los «Trabajo previo» delimitan qué es propio; ganan su lugar.

## 4. Lo que falta

### F1 (media) — vol. 6: la Proposición 24(iv) y el cuasi-equilibrio de Lewin

El paper, justo después de la Prop. 24 (4240–4242): «El cuasi-equilibrio estacionario de Lewin … es aquí el mínimo
de $\varphi$: con el lazo disipativo, la persona y su copia lenta vuelven a él con cualquier rigidez de identidad
$\lambda'$». El vol. 6 nombra a Lewin (44–47, 58) pero no dice que su punto de asiento es el cuasi-equilibrio que
el vol. 2 (64–67) presentó, ni trae la parte (iv). Pierde dos raíces a la vez, Lewin y la identidad (la rigidez
del vol. 3), en el único volumen donde la matemática las une. Y la (iv) es la respuesta directa a «sin rigidez no
hay *small-gain*»: aquí cualquier rigidez sirve.

Corrección, vol. 6, agregar al final de §5 (después de 137), con fila nueva en la tabla:

> El punto de asiento es el cuasi-equilibrio de Lewin del volumen 2, ahora para toda trayectoria. Y la rigidez del
> volumen 3 no lo cambia: si la persona arrastra una copia lenta de sí misma, en el límite de tiempo continuo la
> persona y su copia vuelven juntas a él con cualquier rigidez, siempre que el lazo disipe.

Fila: «2, la copia lenta, con cualquier rigidez, en tiempo continuo | [Proposición 24][f642847a] ⊢».

### F2 (baja) — vols. 7–9: la raíz «medir» aparece; «seguir jugando» no

Vol. 7 (32–34) y vol. 9 (121–122) dicen la raíz «medir»; vol. 8 (37–38) y vol. 9 (92) dicen «seguir siendo uno
mismo» de una regla. Ninguno ata el recorrido exacto bajo $T^\star$ al juego que sigue, raíz 4. Es el segundo hilo
y no lo exige; anotado para la síntesis, sin corrección propuesta.

---

## Clases que se repiten (para el tramo 14 y la síntesis)

1. **Reformulación que suelta una hipótesis**, en el «Lo que cambia» y en la puerta (A1, A4, A5, B2, B3): en la
   serie entera es la clase dominante, vols. 2, 5, 6, 7 y 8. Una guarda posible: cada «Lo que cambia» nombra las
   mismas hipótesis que su Resultado.
2. **Flujo continuo leído como la repetición** (A2): vols. 4, 5 y 6.
3. **Puntero a un número de resultado escrito a mano** (A3).
4. **Tabla que cita una definición por un hecho** (B6), como el tramo 12 B6 y B10.

---

## Para el libro

Afirmaciones de la serie sobre resultados del paper, con línea. «✓» = coincide con la entrada del libro.

### Volumen 6, *La atención tiene energía libre*

- L49–53 Def. 1 con $N=W_qp$, $p\leftarrow p+\eta b$ ✓. L58–60 $(V\cdot N)/C$, «lo que uno quiere y necesita» ✓.
- L44–47 Lewin (1936), valencia, contemporaneidad, locomoción (raíz 1).
- L62–69 cuatro condiciones = Prop. 24: un jugador, regiones quietas, $V_i=W_vC_i$, $W_q$ invertible, bola
  alrededor del origen en el casco ✓ (la generación afín se omite: redundante, tramo 08 A11).
- L77 ejemplo $b=c\tanh p$ ✓; lazo $=c$ ✓.
- L87–90 $F=\ln Z=-\mathcal F_{\text{fís}}/T$ ✓ (= $\varphi$ de la Prop. 24); **$F$ choca con el mapa rápido del paper**.
- L96–99 Resultado 1 = Prop. 24, $\dot F=\tfrac1T\bar C^\top W_{qv}\bar C$, tiempo continuo ✓.
- L111–116 disipa = parte simétrica $\prec0$; antisimétrica libre ✓.
- L122–126 Resultado 2 = Prop. 24(i): umbral $\eta/T<\min\{\kappa/(2\Vert W_{qv}\Vert^2R_C^2),1/(2\Vert W_{qv}\Vert R_C^2)\}$
  ✓; **«toda trayectoria llega» sin «tiempo continuo»** (A2).
- L132–134 el ejemplo converge con $\eta<2$ = Obs. 11, $\eta^\star=2$ ✓; $\eta>2$ repele ✓.
- L144–147 Resultado 3 = Prop. 24(ii), todo $\eta$ ✓.
- L156–157 Resultado 4 = Obs. 8: $W_q=I$, $\sum V_i=0$, $\delta<r^\star$ → todo autovalor $>1$ ✓ ($\Sigma_C\succ0$ lo
  da la bola de §2). L159–160 $r^\star=\lambda_{\min}(\Sigma_C)/R_C$ ✓.
- L162–163 y L186–187 **$V=C$ aleja, sin $W_q=I$** (A1).
- L170–172 Resultado 5 = Prop. 24(iii), lineal, todo $\eta$ ✓. L174–175 «2 y 5 valen lejos» (A3).
- L183–198 prior art: Ramsauer (reemplazo converge), Geshkovski et al., Elhage, Winston–Kolter, Bai et al.,
  Friston; DOIs = bibliografía del paper ✓.
- L207–208 borde semidefinido abierto ✓ (Prop. 24(iii), «salvo el borde»).
- **No trae** la Prop. 24(iv) ni la lectura de Lewin de 4240–4242 (F1).

### Volumen 7, *Empujar una regla*

- L62–63 el autómata reemplaza, el modelo suma ✓ (F.1, salvedad (i)).
- L73–74 regla 90 $=-x_1x_3$ ✓; L98 $\mathrm{Maj}=\tfrac12(x_1+x_2+x_3)-\tfrac12x_1x_2x_3$ ✓.
- L80–81 el ejemplo del vol. 6 es $n=1$ con $\tau=1/T$ ✓.
- L105–112 Resultado 1 = Obs. 16 (toda consulta) y Prop. 21(i) (esquinas), $\sigma=\tanh(1/(nT))$ = $\rho$ del
  paper ✓; $\mathsf R_\sigma=T_\rho$.
- L116–117 límite $T\to0$ devuelve la regla = Prop. 16 ✓ (con reemplazo).
- L132–134 Resultado 2: $\partial b/\partial a_l=\tau\,\mathrm{Cov}_a(\varphi,x_l)$ ✓.
- L140–143 Resultado 3: en una esquina $=\tau(1-\sigma^2)(\mathsf R_\sigma D_l\varphi)(a)$ ✓ (Obs. 16 con $C=x/\sqrt n$).
- L156–162 Resultado 4: $\tanh\tau\,\partial b/\partial a_l=\tau(1-\tanh^2(\tau a_l))\tfrac12[b(1)-b(-1)]$ ✓; factor
  $\tau(1-\sigma^2)/\sigma$ en las esquinas ✓. Ejemplo $-0{,}32$ ✓.
- L183–185 lo propio = la lectura (atención sobre el cubo = operador de ruido) ✓ (paper 5875).
- **Puerta y Alcance sin claves de cubo** (A5).

### Volumen 8, *Reglas que sobreviven al calor*

- L66 $g$ = brecha de autodominancia de Gram, llamada «separación».
- L72–75 Resultado 1 = Prop. 16(i), $|\mathsf A|\ge2$, para toda regla ✓; unitarias distintas $g>0$ ✓; L77–78 el
  «sólo si» falla para una regla fija ✓.
- L87–90 Resultado 2 = Prop. 16(ii) ✓. No menciona el bivector: limpio de la sobredicha del título (tramo 10 A5).
- L96–99 Resultado 3 = Prop. 16(iii), $T^\star$, regla no constante ✓; L116–118 toda la órbita ✓.
- L101–114 cubo $n=3$: $g=\tfrac23$, $T^\star\approx0{,}25$, cota 0,97, mayoría $b=0{,}76$ en $(1,1,-1)$ ✓.
- L120–123 Vida: $g=\tfrac29$, $T^\star\approx0{,}032$; *glider* exacto bajo $T^\star$ (instancia de la órbita).
- L131–138 Resultado 4 = Prop. 21(ii), (iii), Cor. 6, con claves de cubo ✓; «un solo término» = carácter con signo
  (16 reglas), sin la palabra «lineal»: evita el choque de 8 contra 16 (tramo 10 A4).
- L140 Vida 140/512 ✓. L141–145 $x_1\mathrm{OR}(x_2,x_3)$, falla con $\sigma<\sqrt2-1$ ✓.
- L147–150 mayoría USP por W&S Teorema 3.5 ✓.
- L157–166 prior art: Yang et al.; W&S 3.4, balanceadas, 3.9 ✓.

### Volumen 9, *El peso de la clave correcta*

- L63–65 Resultado 1 = Prop. 17(i)–(ii) ✓; L67–68 $7e^{-20/3}\approx0{,}009$ ✓.
- L76–80 Resultado 2 = Prop. 18, tablero finito de $L$ celdas, sorteo independiente, descuento $\mu$ ✓.
- L87–90 cota 178 a $T=0{,}1$ (no informa), 0,23 a $T=0{,}05$, 0,89 por paso ✓.
- L92–93 «redondear conserva la regla para siempre» = Prop. 16(iii), iterado ✓.
- L109–115 Resultado 3 = Obs. 20 ($h=\Delta$, $r=m$): $T\ln r\le h\Rightarrow w^\star\ge\tfrac12$ ✓.
- L117–136 LifeGPT: más de mil rivales, garantía 0,24–0,88, cruce 1,25–2,3, exactitud 0,998/0,94/0,73/0,65–0,67,
  garantía nunca sobre el cruce ✓ (paper 2070; libro tramo 04). Rotulada medición ✓.
- L157–158 la independencia entre celdas es supuesto agregado ✓; el sorteo mismo, no dicho (B7).
- L175–176 anuncia un volumen 10 sobre la energía libre compartida (Prop. 25), fuera de la edición.
