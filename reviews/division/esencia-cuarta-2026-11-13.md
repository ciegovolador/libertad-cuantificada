# La esencia, cuarta vuelta: idea por idea (2026-11-13)

El autor, después del corte grande: «double down on the review of these two early versions and compare
with current… lets cut the fat… every word should earn his place».

## Cobertura

- **Leído entero**, en esta sesión:
  - el primer borrador (`af11d5a`) y la sesión de origen;
  - el resumen y §1 del 07-03 (`ae06e4f`);
  - el resumen, §1 y §1.1 del 07-09 (`2ab3148`).
- **Medido por script:**
  - el paper de hoy (95.183 palabras);
  - los nueve volúmenes;
  - un libro de ideas de 51 entradas sacadas del origen, cada una con su patrón (`scratchpad/esencia2/ledger.py`).
- **Verificado a mano:** cada idea que el script marcó como ausente, o como ausente de la serie. Tres
  marcas eran artefactos del patrón, y se dicen abajo.

Las vueltas anteriores miraron las siete raíces: presencia, peso y trabajo. Ésta mira **cada idea**
del origen, no sólo las raíces.

## 1. Lo que el corte cambió, y lo que no

| | 07-02 | 2026-11-12 | hoy |
|---|---|---|---|
| paper, palabras | 2.255 | 106.734 | 95.183 |
| resumen, palabras | 156 | 583 | 473 |
| resumen dedicado a la tesis | todo | 35 % | 75 % |
| palabras por frase (cuerpo) | 23,4 | 34,5 | 31,2 |
| frases de más de 40 palabras | 7,9 % | 27,3 % | 23,1 % |
| punteros por mil palabras | 3,9 | 14,4 | 12,0 |
| texto sobre el texto, por mil | 1,1 | 4,0 | 2,5 |

El corte sacó repetición, no longitud. La frase sigue en 31 palabras, contra 23 del origen. El Apéndice
K sigue en 36 % del paper (34.294 palabras), más del doble del cuerpo entero (15.688). El corte fue
parejo, así que el peso relativo no se movió.

**Lo que cambia:** lo que queda por ganar ya no es repetición. Es la longitud de la frase y el peso del
juego lento.

## 2. El libro de ideas del origen

De 51 ideas, 29 están en el paper y en la serie, y el script marcó 22. Diecisiete de las marcadas están
en el paper y no en la serie, y así está bien: la serie lleva la tesis, no cada pieza formal. Por ejemplo,
la contemporaneidad como normalización, la tensión como distancia, la barrera como peso nulo, la tasa
de cierre, las máscaras como barreras y los dos niveles, instantáneo y dinámico. Las demás, en grupos:

**Bien así** (están donde deben):
- el vocabulario de Lewin (valencia, tensión, barrera, locomoción) en §2.1;
- la excitación persistente y el test de Wald, en el cuerpo y en el apéndice: en la serie los dice el
  Corolario 8 con palabras llanas;
- el león y el hombre de Besicovitch, en el trabajo relacionado: en la serie su imagen es la cinta;
- individuo ↔ estructura y agencia ↔ estructura, en §1, rotulados como lectura.

**Artefactos del patrón** (estaban; el patrón no los vio):
- la norma como rigidez del entorno: §2.2 dice «$\mu'$ la de la **norma**»;
- el tablero como entorno: §2.3 y el Apéndice F lo dicen, y repetido palabra por palabra;
- la ilusión de Zenón: el volumen 1 dice «Sentirse atrapado y estar libre son compatibles con la
  misma observación, y también lo contrario».

**Faltaban, y ya están (2026-11-13):**
- **la subjetividad del campo**: «el mismo entorno con distinta persona da un campo distinto». Es el
  contenido de $B=f(P,E)$ y vivía sólo en §2.1. Ahora el volumen 6 lo dice: «el mismo entorno, leído
  por otra persona, da otro campo».
- **el cuasi-equilibrio estacionario de Lewin.** El ciclo de descongelar del origen se transformó el
  primer día en el cuasi-equilibrio, que creció hasta ser la segunda libertad. §4.1 lo dice, pero el
  volumen de la segunda libertad no nombraba a Lewin. Ahora el volumen 2 lo hace, con Lewin (1947) y
  su DOI: el umbral $|\lambda|=1$ es ese cuasi-equilibrio.

**Se fue a propósito:** el viaje con recurso agotable y consumo en U, el fondo estático del origen. Lo
sacó la reconstrucción del 2026-07-05 («desde primeros principios»). Era otro problema, y lo que
enseñaba (que el óptimo no se calcula, se sondea) vive en «se mide».

**Lo que cambia:** de las ideas del origen no queda ninguna perdida sin razón. Las dos que faltaban en
la serie ya están.

## 3. La grasa que queda

1. **El Apéndice F repetía §2.3** palabra por palabra (tablero, patrón, regla). Ahora remite a §2.3 y
   conserva lo propio: la configuración elige la forma, y $\gamma$ no es la regla.
2. **Frases largas del cuerpo:** 82 de más de 40 palabras y 23 de más de 60. Una pasada de partición,
   sin cortar contenido, está en `esencia-lectura-2026-11-12/14-frases-largas.md`.
3. **El resumen, 473 palabras.** Tres cuartos son ya la tesis. Bajarlo más pide sacar el párrafo del
   segundo hilo (117) a §1, que ya lo dice. Es una decisión sobre qué promete la puerta: del autor.
4. **El Apéndice K, 36 %.** Es la capa de referencia del juego lento, y su orden y numeración están
   decididos (STYLE_GUIDE §XIII). La única salida que no lo recorta es separarlo como monografía
   compañera del paper, una decisión de publicación (`reviews/division/`, propuestas de división).
   Ninguna vuelta lo resolvió, y ninguna debe hacerlo sin el autor.

**Después de partir las frases (2026-11-13, misma tarde):** el cuerpo tiene 21,7 palabras por frase y
1,4 % de frases de más de 40 palabras, según `prose_noise`. El primer borrador tenía 23,4 y 7,9 %. Por
primera vez desde el 9 de julio, la prosa del cuerpo es tan llana como la del origen.

**Lo que cambia para el lector:** el trabajo ya no pierde ideas. Lo que le pesa es la longitud de sus
frases y el tamaño de su maquinaria, y lo segundo es una decisión editorial, no un corte.

## Quinta vuelta, la misma noche: la grasa que ninguna medida veía

El libro de ideas está en verde: ninguna idea del origen falta. La grasa estaba donde no se medía:
`prose_noise` medía sólo el cuerpo, unas 15.700 palabras.

| Capa | Antes | Después |
|---|---|---|
| cuerpo, palabras por frase / frases de más de 40 | 21,7 / 1,4 % | 21,6 / 1,4 % |
| apéndices (80 % del paper) | 40,6 / 41,6 % | 22,5 / 3,5 % |
| serie | 24,6 / 10,6 % | 19,7 / 0,4 % |
| primer borrador | 23,4 / 7,9 % | — |

Las frases se partieron sin cortar contenido, un tramo por vez: A–J, K y L–O en el paper, y los nueve
volúmenes. La auditoría de pérdida no encontró ninguna afirmación perdida, y ninguna fórmula ni número
del texto anterior falta.

También:
- el resumen bajó de 471 a 438 palabras: el párrafo del segundo hilo se condensó, porque el título
  fijado nombra ese hilo y no puede salir;
- §3.1 decía «El único puente formal» entre $\gamma$ y la conducta. Con la Observación 25 hay dos, y
  remitía al ítem de N que habla de otro par;
- §6.1 dice ahora que en dos instancias las dos libertades quedan atadas (Observaciones 24 y 25), y por
  qué hacen falta las dos (Observación 23).

**Lo que cambia para el lector:** las tres capas, cuerpo, apéndices y serie, se leen con la frase del
origen.

## Sexta vuelta (2026-11-14): lo que queda es decisión, no grasa

Remedido todo contra el origen:
- las 51 ideas del origen están en el paper;
- las siete raíces están en la puerta;
- frase media del cuerpo 21,6 palabras, de los apéndices 22,4, de la serie 19,7 (primer borrador 23,4);
- frases de más de 40 palabras: 1,4 %, 3,5 % y 0,4 % (borrador 7,9 %).

Lo único nuevo salió de una prueba que ninguna vuelta había corrido: la primera oración de cada volumen
(skill editorial-review, prueba de contexto 1). Los volúmenes 7 y 9 abrían con vocabulario del
proyecto. Ahora abren con una pregunta llana: «¿Qué queda de una regla cuando se la lee con duda?» y
«¿Cuánto se equivoca una regla calculada con atención, si casi siempre acierta?». La guarda es
`test_every_volume_opens_on_a_plain_hook`.

**Lo que cambia:** con las medidas en o por debajo del origen, más cortes serían cortar señal. Lo que
sigue es del autor:
- el peso de la serie (34,9 % en volúmenes-raíz), que no se arregla cortando el segundo hilo;
- las lecturas independientes de cada pieza, para la edición.

