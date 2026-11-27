# La esencia, séptima pasada (2026-11-19)

El autor, por séptima vez: «double down on the review of these two early versions and compare with current
… cut the fat … every word should earn his place». Esta pasada viene después de las trece lecturas de la
edición 1 (`lecturas-edicion-1-2026-11-14/`), que ya leyeron todo el proyecto entero.

## Cobertura

- Leídos enteros: el primer borrador (`af11d5a`, 2.255 palabras), el resumen y §1 de `2ab3148`, y el resumen,
  §1, §5, §6.1 y §6.2 de hoy.
- Medido por script: todo el paper, por sección y por apéndice (`analysis/essence_check.py`).
- El resto del cuerpo y los apéndices: por las trece lecturas del 2026-11-14/19, no releídos aquí.

## Lo que el origen dice y hoy sigue

Las siete raíces están en la puerta, y las 51 ideas del origen están en el paper (`ORIGIN_IDEAS`, ninguna
falta). Una ausencia aparente resultó ser un artefacto del detector: «barrera dinámica» falta como frase,
pero la lectura está en §3.2 («el campo cancela el esfuerzo sin ningún muro») y en el volumen 1.

Lo que cambió de forma, y está bien: una cantidad se volvió dos libertades; el ciclo de Lewin se volvió
la Observación 21. Lo que no cambió y debía: el primer borrador cerraba en una frase, y §7 hoy también.

## El peso, medido

| Parte | Palabras | % del paper | Origen |
|---|---|---|---|
| cuerpo | 15.367 | 16 | 2.255, todo |
| Apéndice K, el juego lento | 34.442 | 36 | no existía |
| Apéndice O, el registro | 9.071 | 9,5 | no existía |
| Apéndice L, el bivector | 7.442 | 7,8 | no existía |
| resto de los apéndices | unas 24.000 | 25 | no existían |

K ya es su propia monografía (ítem 43). El artículo, cuerpo más B, C, D y G, ronda las 22.000 palabras.

## Lo que se cortó (con el permiso del autor: «cut the fat»)

- El resumen decía el autómata dos veces y la tesis dos veces: −29 palabras.
- §1 contaba «tres» monografías (son cuatro y el aparato); la lista se fue, porque la puerta de cada
  monografía ya la dice.
- §6.1 repetía la Proposición 1 sin literatura, y una lista de «cinco refutaciones» que sólo recapitulaba
  estados; los dos ítems se fueron, con sus resultados en su sitio.
- §6.2 traía la auto-mejora recursiva y DPO, dos paralelos sin resultado ni raíz. Viven enteros en
  `sources/recursive-self-improvement.md` y `sources/dpo.md`; ocho referencias quedaron sin cita y salieron.
- Dos defectos de la misma clase que las lecturas: §6.1 ítem 6 repetía la sobreafirmación del bivector, y
  el «delta» de §6.2 decía «la única instancia» contra el Apéndice K.6.

Total: −629 palabras. Resumen 438 → 409; autodescripción 7,8 → 7,2 %, con los techos bajados en la guarda.

## La grasa que queda, propuesta

Ítems 49–52 del plan. El mayor es §5: sus tablas de apuestas restatean resultados de apéndice con todas
sus hipótesis, que es el mecanismo que las lecturas encontraron una y otra vez. Una fila por apuesta, con
el resultado citado, la observación que la refuta y su estado, alcanza.
