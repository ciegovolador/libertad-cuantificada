# Plan: devolver las raíces a la puerta (2026-11-07)

Nace de `la-esencia-2026-11-07.md` y de estrategia editorial §10. Cada ítem dice:
- qué raíz devuelve;
- quién decide («autor» cuando toca el paper, el título o la serie);
- qué guarda lo sostiene;
- su estado.

Las cifras son las de `python3 analysis/essence_check.py`, el 2026-11-07:
- **raíces en la puerta:** 1 de 7;
- **raíces sin volumen:** 6;
- **raíces sin hogar:** 4;
- **texto sobre el texto:** 33,1 % del cuerpo;
- **la serie en volúmenes-raíz:** 26,4 %.

Cuando un ítem se cumple, se mueve en el mismo cambio la cota que le corresponde en
`tests/test_essence.py`. Es la regla que evita perderlo.

## Orden

Primero lo que devuelve más esencia por palabra cambiada, después lo que pide decisión, al final lo que
pide escribir un volumen.

| # | Ítem | Raíz | Decide | Guarda que se mueve | Estado |
|---|---|---|---|---|---|
| 1 | «Si el campo es cautivo, conviene dejar de empujar y cambiar el juego», en el [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0], donde cierra §5. Está en el paper (§3.2), con su parte medible demostrada | `medir` | — | `ROOTS_WITHOUT_A_VOLUME_CEILING` 6 → 5 | abierto |
| 2 | La imagen de la vida en el [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]: un juego que no se gana sino que se sigue jugando, entre un nacimiento y una muerte. Va en la apertura, antes del primer símbolo | `seguir-jugando` | — | sin volumen 5 → 4 | abierto |
| 3 | El *glider* en el mismo volumen: un patrón que sigue siendo él mismo mientras se mueve. Es la segunda libertad hecha visible, y la portada pensada para el libro | `patron-persona` | — | sin volumen 4 → 3, sin hogar 4 → 3 (`VOLUME_CARRIES`) | abierto |
| 4 | Lewin como sujeto en la primera oración del resumen del paper: «Una formalización mínima de la teoría de campo de Lewin, $B=f(P,E)$, da como conducta la fórmula de atención…», en lugar de la oración que entra por los modelos de lenguaje | `lewin` | **autor** (paper) | `ROOTS_AT_THE_DOOR_FLOOR` 1 → 2 | abierto |
| 5 | Lewin en la apertura del volumen 1: la pregunta del borrador con su campo, $B=f(P,E)$, en palabras llanas | `lewin` | — | sin volumen y sin hogar, −1 | abierto |
| 6 | El resto de las raíces en la puerta del paper: `medir` con «cambiar el juego», `seguir-jugando` con su imagen, `identidad-cultura` con $R_0$ como lectura rotulada, y `cierre`. Se escriben en el espacio que libera el ítem 7, no además | todas | **autor** (paper) | puerta 2 → 7 | abierto |
| 7 | Cortar el texto sobre el texto: §1.1, §5, §6.1, §6.3 y §6.4 cuentan los mismos resultados que el resumen y los enunciados. Se funden en una sola sección, con el skill `self-description-cutter` y la auditoría por oraciones | — | **autor** (paper) | `SELF_DESCRIPTION_CEILING` 33,2 → bajo 15 | abierto |
| 8 | Un volumen sobre identidad y cultura | `identidad-cultura` | **autor** (la serie) | sin volumen y sin hogar, −1; parte de la serie en raíces, hacia el 50 % | abierto |
| 9 | El ciclo de Lewin, descongelar, mover y recongelar, como lectura rotulada de $R_0$ y de las dos libertades, en el volumen del ítem 8 | `identidad-cultura` | autor | — | abierto; verificar antes |
| 10 | El cierre del borrador como cierre de la serie: en la página de la serie y al final del volumen 2 | `cierre` | — | sin volumen −1 | abierto |
| 11 | El segundo hilo nombrado como tal en la página de la serie y en el README («Las capas»): los volúmenes 3–8 se apoyan en una raíz y no son la tesis | — | — | — | abierto |
| 12 | Un subtítulo con Lewin para el título fijado el 2026-10-30 | `lewin` | **autor** | — | decisión |

## Lo que pide cada ítem antes de escribirse

**Ítems 1 a 3, 5 y 10, en los volúmenes:**
- tercera persona y la voz de la capa (STYLE_GUIDE §XXIV–§XXV);
- cadencia (§XXIII);
- toda afirmación con su fila en «En el paper»;
- una palabra-imagen nueva («juego», «glider») se registra en `TERMS` si funciona como término;
- después, la lectura en orden de la serie (`read-the-series-in-order`).

**Ítems 4, 6 y 7, en el paper:**
- sólo con la firma del autor en ese turno;
- copia de respaldo y auditoría de pérdida por oraciones;
- `RESTATEMENTS` en verde: una raíz devuelta a la puerta no puede perder la hipótesis de su resultado.

**Ítem 8**, el volumen nuevo. Antes de escribirlo:
1. listar los resultados del paper que lo sostienen (§2.2, §4.6, Apéndice J, y las filas del Apéndice O
   de los dos acoplamientos que fallan);
2. si una afirmación del volumen no tiene enunciado en el paper, enunciarla primero en el paper;
3. llevar el alcance de $R_0$: las tres fases son un umbral de lectura, no hay transición temporal entre
   ellas, y el instrumento mide el mapa de transmisión con el campo de $P$ ya entrenado;
4. ubicarlo por dependencias (después del 2, que define la continuación y la copia lenta);
5. darle un `id:` al crearlo, y una entrada en `VOLUME_CARRIES`, en `sw_template.js` y en la página de la
   serie.

**Ítem 9:** verificar contra §4 y el Apéndice J qué se mueve en cada paso del ciclo. La hipótesis es que
descongelar baja $\mu_{\mathrm{cult}}$ hasta $R_0>1$, y que recongelar vuelve a un punto fijo estable. Si
no se sostiene, se escribe lo que sí, o nada (`mechanizing-is-a-test-of-the-claim`).

## Para no perderlo

- La guarda `tests/test_essence.py` falla si una raíz sale de la puerta o de un volumen, o si el texto
  sobre el texto crece. También falla si aparece una sección del cuerpo sin clasificar.
- El skill `essence-finder` se corre al empezar cada edición, después de cada ronda del comité y cada vez
  que alguien diga que «se perdió algo».
- Este plan se actualiza ítem por ítem, con fecha: el estado pasa a «hecho (fecha, commit)», nunca se
  borra una fila.
- `TODOS.md` lleva una línea que apunta acá.
