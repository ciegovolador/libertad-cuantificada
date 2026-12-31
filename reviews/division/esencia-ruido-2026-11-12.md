# La esencia, segunda vuelta: el peso y el ruido (2026-11-12)

El autor, después de cerrar el plan de la esencia: «double down on the review of these two early
versions… lets cut the fat. reduce noise to signal. every word should earn his place».

## Cobertura

- **Leído entero:** el primer borrador (`af11d5a`, 2.255 palabras) y la sesión de origen
  (`af11d5a:sources/lewin-former-session.md`); el resumen y §1 del 07-03 (`ae06e4f`); el resumen, §1
  y §1.1 del 07-09 (`2ab3148`); el resumen, §1 y §4.5 de hoy.
- **Medido por script, no leído:** cada sección del cuerpo y cada apéndice de hoy, y los nueve
  volúmenes. La medida es `prose_noise` en `analysis/essence_check.py`. Antes de usarla se leyó una
  muestra: las «frases» más largas eran tablas hasta que se las excluyó.
- **No leído:** los apéndices enteros y los volúmenes 4–9. Lo que se dice de ellos es una medida, no
  una lectura.

## 1. Lo que el plan arregló, y lo que no midió

El plan de la esencia devolvió las siete raíces a la puerta. Ahora todas tienen volumen. El texto
sobre el texto bajó del 33,1 % al 8,7 % del cuerpo. Pero la guarda cuenta **presencia**: una raíz está
en la puerta si están sus marcadores. Una raíz puede estar presente y pesar poco. La prosa que la
rodea puede pesar más que ella.

**Lo que cambia:** el número que faltaba es el peso y el ruido de la puerta y del cuerpo, no la
presencia.

## 2. Las cifras, contra el origen

Prosa del cuerpo, sin tablas ni enunciados citados:

| | 07-02 | 07-03 | 07-09 | hoy |
|---|---|---|---|---|
| palabras del cuerpo | 1.822 | 2.871 | 7.598 | 13.662 |
| palabras por frase | 23,4 | 27,1 | 34,5 | 34,5 |
| frases de más de 40 palabras | 7,9 % | 18,4 % | 26,1 % | 27,3 % |
| punteros a otra sección, por mil | 3,9 | 7,7 | 7,4 | 14,4 |
| texto sobre el texto, por mil | 1,1 | 1,0 | 2,9 | 4,0 |
| resumen, palabras | 156 | 195 | 622 | 583 |

La frase se alargó el 9 de julio y no volvió. Los punteros se duplicaron después del 9 de julio. Las
rayas por mil palabras no cambiaron (19 entonces, 17 hoy): son estilo, no ruido nuevo.

**Lo que cambia:** el ruido tiene fecha, como la deriva. Entró con la versión larga del 9 de julio.

## 3. Hallazgos

**H1. La puerta anuncia como nuevo sólo el segundo hilo.** De las 583 palabras del resumen:
- 202 (35 %) dicen la tesis;
- 320 (55 %) son el autómata, el cubo y «Qué es nuevo»;
- 60 (10 %) son el problema abierto y el estatus.

Los tres resultados de «Qué es nuevo» son el operador de ruido, la derivada discreta y la
Proposición 24. Ninguno es sobre la libertad. Es el mecanismo «la herramienta del momento tomó la
puerta» (estrategia §10), todavía activo: en octubre fue el análisis booleano.

**H2. §1 no nombra a Lewin.** El resumen sí lo hace, desde el 2026-11-07. La introducción del
primer borrador decía «un campo lewiniano hecho dinámico». La del 9 de julio lo nombraba sólo dentro de la lista de
contribuciones, y la de hoy, que ya no la tiene, no lo nombra. $B=f(P,E)$, la primera fórmula del trabajo, aparece una vez en el cuerpo, dentro de
una salvedad de §2.3.

**H3. §1 tiene 300 palabras sobre el texto, fuera de la clase que se mide.**
- «Cómo está repartido el texto», 206 palabras: qué vive dónde y qué significan las marcas.
- «Es el aparato más largo del paper y vive íntegro en el Apéndice K».
- Repetido en §4.5: el título («…en el Apéndice K»), y un párrafo de 138 palabras que es casi todo
  una lista de dónde vive cada cosa.

`SECTION_CLASS` clasifica secciones enteras, así que el texto sobre el texto dentro de la puerta y del
núcleo escapa al techo. La medida nueva `meta_por_mil` lo ve: §1 tiene 15,7 por mil, el cuerpo 4,0 y
el primer borrador 1,1.

**H4. Los punteros se triplicaron, y en parte por una guarda.** §5.1 tiene 36 por mil, §6.1 24, §4.5 22
y §1 21. La guarda de primera mención pide que cada resultado de apéndice nombre su apéndice la
primera vez que el cuerpo lo cita. El corte del 2026-11-12 agregó varios de esos punteros para
cumplirla (Proposición 6, Proposiciones 12 y 13, Observaciones 7 y 12). Cada puntero es honesto; juntos son ruido. Es una tensión entre dos reglas, y la decide el
autor (ítem 19).

**H5. La frase se alargó por apartes que cargan glosas técnicas.** Muestra leída de frases de 40 a 60
palabras: el aparte entre rayas define un término en mitad de la afirmación («que la brecha evolucione
sola… —en términos técnicos, que $\ell$ sea autovector izquierdo…—»). La glosa es necesaria, pero en su
propia frase.

**H6. Dos apéndices se declaran prescindibles.**
- El Apéndice M (2.497 palabras) dice de sí mismo: «Ningún resultado de §2–§5 ni de otro apéndice la
  necesita como hipótesis».
- El Apéndice H (1.970 palabras) se titula «propuesta, no desarrollada».

Juntos son 4.467 palabras. Ningún volumen los cita. El cuerpo cita M siete veces y H tres. Tienen
resultados numerados con id, archivo Coq y fila en el Apéndice O. Sacarlos del paper es una decisión
sobre la numeración, del autor (STYLE_GUIDE §XIII).

**H7. El Apéndice K es el 36 % del paper** (38.396 palabras), el juego lento, la herramienta de julio.
En el cuerpo ocupa §4.5 y un párrafo de §1, y §1 y §4.5 dicen dos veces que «no es una tercera
libertad». Como capa de referencia, el tamaño no es grasa por definición: una monografía guarda la
demostración entera. No se propone cortarlo sin leerlo; se propone una lectura por relevo que busque
repetición por paráfrasis, que el conteo de 8-gramas no ve (repetición literal: 2,7 %).

**H8. La serie pesa al revés de la tesis.** Seis de nueve volúmenes son del segundo hilo, el 65,6 % de
las palabras. La puerta del lector general dice en dos tercios lo que no es la tesis.

**H9. Pérdidas pequeñas contra el origen.**
- «La medida es local y relativa… un campo puede ser liberador para una meta y cautivo para otra»
  está en §5 del paper y en ningún volumen. Es la salvedad que impide leer la tesis como moral.
- La pregunta de la persecución («la meta se mueve y responde») vive en el volumen 1 y en §3.1, no en
  la puerta del paper. El resumen la dice como «lo que se aleja la meta por cada empujón extra», y
  basta.

**Lo que cambia:** el plan devolvió las raíces; lo que las tapa ahora es el ruido de la prosa y el
peso del segundo hilo en la puerta y en la serie.

## 4. Lo que no se corta

Lo que el origen tenía y hoy está más fuerte:
- la barrera dinámica (§3.2, con Berlin y Carter);
- el costo de conocerse (Feldbaum, §3.2);
- las tres imágenes de la tricotomía (§3.1);
- el cuasi-equilibrio de Lewin (§4.1);
- la línea de cierre (§7);
- el ancla intuitiva de §4.5.

El volumen 1 lleva el primer borrador casi entero: la persecución, Zenón, la escalera mecánica, la
barrera y el costo. Cortar no es tocar esto.

## 5. Qué cortar, con sus palabras

| # | Dónde | Hoy | Después | Qué pasa con lo cortado | Decide |
|---|---|---|---|---|---|
| 13 | resumen | 583 | ≤ 250 | La tesis queda (202 → ~170). El autómata, una frase. El cubo y Weinberger–Shayevitz, una frase. «Qué es nuevo» abre con lo nuevo sobre la libertad; los tres enunciados técnicos, con sus hipótesis, ya viven en §6.1 y en sus resultados (`RESTATEMENTS`). La frase de estatus (22) se va | autor |
| 14 | §1, «Cómo está repartido el texto» | 206 | ~30 | Una frase de navegación, una vez: las demostraciones en los apéndices, las marcas en el Apéndice O | autor |
| 15 | §1, «Cuando las reglas también cambian», y §4.5, segundo párrafo y título | 88 + 138 | ~30 + ~50 | «No es una tercera libertad» una sola vez, en §4.5; la lista de lugares se va | autor |
| 16 | §1, individuo ↔ estructura | 157 | ~90 | Barabási y Borondo et al. pasan a §6.2, donde hoy no están; quedan la glosa de $(V\cdot N)/C$ y la frase de $R_0$ | autor |
| 17 | §1, Lewin | 0 | +1 cláusula | «la teoría de campo de Lewin hecha dinámica», con $B=f(P,E)$ en palabras | autor |
| 18 | frases largas del cuerpo | 27,3 % | hacia 10 % | Una pasada por sección con la cadencia (§XXIII): la glosa en su frase, no en un aparte. Primero §2.3, §4.6 y §6.2 (25 rayas por mil) | autor |
| 19 | punteros | 14,4 por mil | hacia 7 | Un puntero por párrafo, no por resultado; pide cambiar la guarda de primera mención para aceptar «(Apéndice K)» al comienzo del párrafo | autor |
| 20 | Apéndices H y M | 4.467 | ~800, o fuera | A `sources/` como nota de investigación, o fundidos en un apéndice corto «Lecturas propuestas»; los resultados numerados se quedan con su número | autor |
| 21 | Apéndice K | 38.396 | — | Lectura por relevo buscando paráfrasis repetida, antes de cortar | — |
| 22 | volumen 1 | — | +1 frase | «Un campo puede liberar para una meta y atrapar para otra», con su fila en «En el paper» (§5) | — |
| 23 | la serie | 34,4 % raíz | hacia 50 % | Sin fundir volúmenes: el 4 y el 5 se separaron a propósito el 2026-10-31 (cinco conceptos en uno), y el segundo hilo se nombra, no se corta (estrategia §10). El peso sube escribiendo en los volúmenes-raíz, primero lo que falta (ítem 22) | autor |

Los ítems 13–17 devuelven más por palabra: unas 600 palabras menos en la puerta, sin tocar un
resultado.

## 6. Para no perderlo

- `prose_noise` en `analysis/essence_check.py` mide las cinco cifras de la sección 2.
- `NOISE_CEILING` en `tests/test_essence.py` las guarda con techos que sólo bajan.
- `test_the_noise_detector_is_not_vacuous` exige que el primer borrador sea más silencioso en las
  cinco, y que una fila de tabla no cuente como frase.
- Los ítems 13–23 van al plan de la esencia, con su estado.

**Lo que cambia para quien lee esto:** el ruido ya tiene número, y el número sólo puede bajar.
