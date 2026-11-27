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
| 1 | «Si el campo es cautivo, conviene dejar de empujar y cambiar el juego», en el [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0], donde cierra §5. Está en el paper (§3.2), con su parte medible demostrada | `medir` | — | `ROOTS_WITHOUT_A_VOLUME_CEILING` 6 → 5 | hecho (2026-11-07): §5 del volumen 1, «la empeora» y no «la aleja», como la tabla del volumen |
| 2 | La imagen de la vida en el [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]: un juego que no se gana sino que se sigue jugando, entre un nacimiento y una muerte. Va en la apertura, antes del primer símbolo | `seguir-jugando` | — | sin volumen 5 → 4 | hecho (2026-11-07): en §1, rotulada como interpretación, con Carse (1986) como en el paper |
| 3 | El *glider* en el mismo volumen: un patrón que sigue siendo él mismo mientras se mueve. Es la segunda libertad hecha visible, y la portada pensada para el libro | `patron-persona` | — | sin volumen 4 → 3, sin hogar 4 → 3 (`VOLUME_CARRIES`) | hecho (2026-11-07): en §7, como ciclo en un tablero cerrado; verificado por simulación (período 4n en n×n, n = 5, 6, 8, 10) y enunciado antes en el paper (§2.3) |
| 4 | Lewin como sujeto en la primera oración del resumen del paper: «Una formalización mínima de la teoría de campo de Lewin, $B=f(P,E)$, da como conducta la fórmula de atención…», en lugar de la oración que entra por los modelos de lenguaje | `lewin` | **autor** (paper) | `ROOTS_AT_THE_DOOR_FLOOR` 1 → 2 | hecho (2026-11-07): sin fórmula, por la regla del Nivel 0 |
| 5 | Lewin en la apertura del volumen 1: la pregunta del borrador con su campo, $B=f(P,E)$, en palabras llanas | `lewin` | — | sin volumen y sin hogar, −1 | hecho (2026-11-07): Lewin (1936) con doi:10.1037/10019-000, verificado en Crossref |
| 6 | El resto de las raíces en la puerta del paper: `medir` con «cambiar el juego», `seguir-jugando` con su imagen, `identidad-cultura` con $R_0$ como lectura rotulada, y `cierre`. Se escriben en el espacio que libera el ítem 7, no además | todas | **autor** (paper) | puerta 2 → 7 | hecho (2026-11-07): 7 de 7 en la puerta; identidad-cultura en §1, como lectura de §4.6 |
| 7 | Cortar el texto sobre el texto: §1.1, §5, §6.1, §6.3 y §6.4 cuentan los mismos resultados que el resumen y los enunciados. Se funden en una sola sección, con el skill `self-description-cutter` y la auditoría por oraciones | — | **autor** (paper) | `SELF_DESCRIPTION_CEILING` 33,2 → bajo 15 | hecho (2026-11-07 y 11-12): §1.1 y §6.3 cortadas, §6.4 → Apéndice O.1, §5.1 condensada a dos párrafos, §6.1 reescrita frente a la literatura (2.828 → 1.263 palabras, cada cita conservada), el recuento de E.3 llevado a E.3; 33,1 % → **8,7 %** (8,8 puntos de la caída son reclasificación de §5) |
| 8 | Un volumen sobre identidad y cultura | `identidad-cultura` | **autor** (la serie) | sin volumen y sin hogar, −1; parte de la serie en raíces, hacia el 50 % | hecho (2026-11-12): el autor eligió una segunda costura (`MAX_SEAMS = 2`). [volumen 3, *Identidad y cultura*][v:7c108629], sobre la Observación 21, la 18 y la medición de §4.6; los volúmenes 3–8 pasan a 4–9; laboratorio `lewin-lab#r0` |
| 9 | El ciclo de Lewin, descongelar, mover y recongelar, como lectura rotulada de $R_0$ y de las dos libertades, en el volumen del ítem 8 | `identidad-cultura` | autor | — | hecho en el paper (2026-11-07), y **no se sostiene como estaba**: Observación 21 y la lectura que la sigue en §4.6 |
| 10 | El cierre del borrador como cierre de la serie: en la página de la serie y al final del volumen 2 | `cierre` | — | sin volumen −1 | hecho (2026-11-07): en §4 del volumen 2, donde se juntan las dos libertades; y abre el resumen del paper |
| 11 | El segundo hilo nombrado como tal en la página de la serie y en el README («Las capas»): los volúmenes 3–8 se apoyan en una raíz y no son la tesis | — | — | — | hecho (2026-11-07): la página de la serie agrupa por `VOLUME_CARRIES`; una frase en el README |
| 12 | Un subtítulo con Lewin para el título fijado el 2026-10-30 | `lewin` | **autor** | — | decidido por el autor (2026-11-12): sin subtítulo; Lewin ya es el sujeto del resumen y del volumen 1 |

## Segunda vuelta: el peso y el ruido (2026-11-12)

Nace de `esencia-ruido-2026-11-12.md`. El plan de arriba devolvió la **presencia** de las raíces; esta
vuelta mide su **peso** y el ruido de la prosa que las rodea. La guarda es `NOISE_CEILING` en
`tests/test_essence.py`, con techos que sólo bajan.

| # | Ítem | Raíz | Decide | Guarda que se mueve | Estado |
|---|---|---|---|---|---|
| 13 | El resumen de 583 a ≤ 250 palabras; «Qué es nuevo» abre con lo nuevo sobre la libertad | todas | **autor** (paper) | `resumen_palabras` | propuesto |
| 14 | «Cómo está repartido el texto» (§1) de 206 a una frase | — | **autor** (paper) | `meta_por_mil` | propuesto |
| 15 | «No es una tercera libertad» una sola vez; fuera las listas de lugares de §1 y §4.5 y el «en el Apéndice K» del título de §4.5 | — | **autor** (paper) | `punteros_por_mil`, `meta_por_mil` | propuesto |
| 16 | Barabási y Borondo et al. de §1 a §6.2 | — | **autor** (paper) | — | propuesto |
| 17 | Lewin en §1, con $B=f(P,E)$ en palabras | `lewin` | **autor** (paper) | — | propuesto |
| 18 | Frases largas del cuerpo de 27,3 % hacia 10 %: la glosa en su frase, no en un aparte | — | **autor** (paper) | `frases_largas_pct`, `frase_media` | propuesto |
| 19 | Un puntero por párrafo, no por resultado; la guarda de primera mención lo acepta | — | **autor** (regla) | `punteros_por_mil` | propuesto |
| 20 | Apéndices H y M (4.467 palabras), que se declaran prescindibles: a `sources/` o a un apéndice corto | — | **autor** (numeración) | — | propuesto |
| 21 | Apéndice K: lectura por relevo buscando paráfrasis repetida, antes de cortar | — | — | — | propuesto |
| 22 | Volumen 1: «un campo puede liberar para una meta y atrapar para otra», con su fila en «En el paper» | `respuesta` | — | — | propuesto |
| 23 | La serie hacia el 50 % en raíz, escribiendo en los volúmenes-raíz, sin fundir ni cortar el segundo hilo | — | autor | `SERIES_ROOT_SHARE_FLOOR` | propuesto |

## Tercera vuelta: leído entero (2026-11-12)

Nace de `esencia-completa-2026-11-12.md`, con las notas de los trece tramos en
`esencia-lectura-2026-11-12/`. La segunda vuelta midió el peso; esta encontró el **trabajo**: qué
resultado usa cada raíz. Los ítems 13–23 siguen en pie, y las notas por tramo los detallan línea por
línea.

**Primero, los defectos** (errores, no elecciones; tocan el paper, así que piden la firma del autor):

| # | Ítem | Raíz | Decide | Guarda | Estado |
|---|---|---|---|---|---|
| 24 | El Apéndice A remite a la «Introducción» para $B=f(P,E)$ (líneas 1468 y 1473), y no está ahí: o vuelve a §1 (ítem 17) o el puntero va a §2.1 | `lewin` | **autor** (paper) | — | propuesto |
| 25 | K.11 promete «se mide por protocolo» sin estimador. Lo que arregla la causa es construir y correr $\widehat B_A$ en el caso lineal-cuadrático y sobre $F$ (`attack-coq-gap`); sólo si no se alcanza, el título dice «es medible» | `medir` | **autor** | — | hecho en parte (verificado 2026-11-19): K.11 construye y corre $\widehat B_A$ en el caso lineal-cuadrático (error $<10^{-10}$); sobre $F$ el árbol devuelve «degenerado» por K.1, y K.11 lo dice |
| 26 | La ligadura $\gamma R_0^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ (ítem 10 de N) y la degeneración de la libertad-de-meta sola (Apéndice J) pasan a ser resultados numerados en §4.6, citados desde la puerta: son la razón de que haya dos libertades. Lo mismo para el ítem 7 de N | `respuesta`, `seguir-jugando` | **autor** (paper) | `PROVED_IN_OPEN_PROBLEMS_CEILING` 2 → 0 | hecho (2026-11-12, verificado 2026-11-19): Observaciones 22 y 24, techo en 0 |
| 27 | El *glider*: una sola lectura en §1, §2.3, §3 y F. Y el trabajo que la imagen promete: si un *glider* vuelve después de un empujón, medido como la segunda libertad (perturbar y esperar) | `patron-persona` | **autor** | — | propuesto |
| 28 | Los números «30 de 30» de la Proposición 23(vi) pasan a K.6 antes de acortar su celda del Apéndice O | — | **autor** (paper) | — | propuesto |
| 29 | J deja de nombrar un archivo de pruebas en la prosa (STYLE_GUIDE §VIII) | — | **autor** (paper) | — | propuesto |

**Después, la esencia:**

| # | Ítem | Raíz | Decide | Estado |
|---|---|---|---|---|
| 30 | §7 termina en la libertad: la línea de cierre sin el agregado de Culik y Yu, y el segundo hilo antes de ella, no después | `cierre` | **autor** (paper) | hecho (2026-11-25): §7 abre con el segundo hilo en dos frases y cierra en la línea del origen |
| 31 | Cada resultado que ya trabaja una raíz la nombra en una frase, rotulada como lectura: K.4 (agencia del acoplamiento; identidad floja), la Prop. 25 (el entorno es un segundo jugador), la Obs. 13 (seguir jugando), K.21–K.22 (medir un piso arriba), la Prop. 22 (identidad compartida) | todas | **autor** (paper) | propuesto |
| 32 | La identidad del origen y la de hoy: un enunciado que diga cómo dependen la transmisión y la disolución de la rigidez de la persona y de la norma. Si no se alcanza, el §2 del volumen 3 se acorta a lo que usa | `identidad-cultura` | autor | propuesto |
| 33 | K.13 dice en una frase por qué importa la estabilidad rápida: sin equilibrio del entorno no hay curva de reacción, y sin ella no hay $\gamma$ | `respuesta` | **autor** (paper) | propuesto |
| 34 | El ciclo de Lewin en el juego de las reglas (hipótesis del tramo 06): descongelar es salir del cono disipativo, mover es el juego lento, recongelar es el congelamiento en el equilibrio (K.1). Probarlo contra los enunciados antes de escribirlo; si no se sostiene, se escribe lo que sí, o nada | `lewin`, `identidad-cultura` | — | hecho (2026-11-25): Observación 26, `LewinCycleMoveIsFinite.v` (33 `Qed`): descongelar es $d_0>0$, mover es una deriva finita $\le\varepsilon Ld_0/(1-q)$, recongelar es geométrico; la contracción uniforme es hipótesis |
| 35 | El glosario «Términos propios» con las filas de la tesis: las dos libertades, la barrera dinámica, Zenón, cinta y Reina Roja, seguir jugando | — | **autor** (paper) | propuesto |
| 36 | La serie: el volumen 1 cierra en «saberlo exige perturbarse y mirar la respuesta»; los volúmenes 4 y 5 dicen que el perseguidor y el evasor son la persona y el entorno; el 7 no despide a la persona; el 8 y el 9 tienen cada uno una frase que los ata a la tesis (en el 9, la ventana de LifeGPT es medir perturbando) | todas | — | propuesto |
| 37 | Los cortes por tramo de las notas `01`–`13`, ≈ 23.600 palabras en el paper y ≈ 2.100 en la serie, aplicados por clase y con la auditoría de pérdida por oraciones; cada repetición de la tabla §4 de la síntesis queda una sola vez, en su resultado | — | **autor** (paper) | propuesto |

**Orden:** primero 24–29 (errores), después 13–17 y 30 (la puerta), después 26, 31 y 33 (las raíces
trabajadas), y al final 37 (el corte grande) y 20 (H y M). Los ítems 25, 27, 32 y 34 son trabajo de
matemática o de medición, no de redacción.

**Estado al 2026-11-12, tarde (sin commit; cortado por límite de uso):**
- hechos en el texto: 13 (resumen 584 → 485, «Qué es nuevo» sobre la libertad), 14, 15, 16, 17 y 24
  (Lewin y $B=f(P,E)$ en §1), 26 (Observaciones 22–24), 27 (el *glider* medido: ningún empujón de una
  celda lo deja volver; `analysis/glider_push.py`, `tests/test_glider_push.py`; volumen 2), 28, 29, 30,
  31 (lecturas en K.4, Prop. 25, Obs. 13, Prop. 22) y 35;
- **hecho después (2026-11-12, noche):** las tres guardas rojas (una regla horizontal se leía como prosa; Definición 9 sin puntero; el volumen 2 recortado a su límite), la auditoría de pérdida (dos pérdidas chicas, devueltas después de la Observación 24), y los techos bajados;
- antes pendiente: tres guardas rojas de
  `tests/test_paper_readability.py` (primera mención de un resultado de apéndice, techo de cadencia del
  cuerpo, cadencia de la serie), la auditoría de pérdida por oraciones contra
  `scratchpad/esencia2/paper-before-fix.md`, y la corrida autoritativa completa;
- corrida autoritativa completa (2026-11-12, noche): 1.269 pasaron y 2 fallaron, las dos de registro (filas de la tabla Coq para las Observaciones 22–24 y el índice de revisiones), arregladas y verificadas;
- hechos después (2026-11-12, noche, segunda vuelta):
  - 33: K.13 dice por qué importa la estabilidad rápida;
  - 36 y 22: el volumen 1 cierra en su línea y lleva «relativa a una meta»; los volúmenes 4 y 5 nombran a la persona y al entorno; el 7 conserva a la persona; el 8 y el 9 se atan a la tesis;
  - 34, probado y acotado: «descongelar = salir del cono» no se sostiene (el cono es estabilidad global, no existencia), pero el recongelar sí tiene forma en el juego de reglas (K.1), y el mover queda fuera de la teoría; escrito en §4.6 como lectura;
  - 32: la rigidez no entra en $R_0$, decide cuánto tarda la persona en volver a sí misma (Observación 18); dicho en §4.6, el volumen 3 y la docstring de `lewin_former.py`, cuyo `lambda_identity` es la tasa de transmisión;
  - 25, desde la causa: el protocolo de la Proposición 10 está construido y ejecutado en el caso lineal-cuadrático (`analysis/k11_protocol.py`, 447 de 447, error en $\widehat A$ < $10^{-10}$, los tres regímenes);
  - 37, en parte: §6.2 RSI y DPO condensados (725 → 272), K.12 condensada (568 → 234), los ítems 10–13 de §6.1 cortados (160); techos bajados;
- 37, el resto: pide una pasada por tramo con verificación ítem por ítem. De tres propuestas verificadas, dos estaban mal: H.2 y H.3 no tienen desarrollo en `sources/`, y el *denoiser* de C sí sirve al segundo hilo, porque K.14 lo usa como el caso donde falla la estabilidad rápida. No se aplica ninguna sin leer su pasaje y sus usos;
- **hecho (2026-11-13):**
  - 37, el corte grande, aplicado tramo por tramo con verificación de cada propuesta (`esencia-lectura-2026-11-12/APLICAR.md` y las tablas «Aplicado» de cada tramo): el paper pasó de 106.336 a 95.203 palabras, sin pérdida de fórmulas ni números;
  - 20: el Apéndice M se queda con su numeración y sólo se acorta su prosa;
- **los diferidos, resueltos (2026-11-13, tarde):**
  - N.13: ya era la Observación 24.
  - N.14: no pedía un resultado nuevo. La identidad de Parseval es de O'Donnell (2014), y lo mecanizado es la Observación 16; N.11 atribuía «está mecanizada» a la identidad equivocada.
  - **Observación 25**, el paso ata las dos libertades: estaba mecanizada en `GoalFreedomMeetsContinuation.v`, sin fila en el Apéndice O y con N.10 como único hogar. Ahora tiene enunciado en §4.4, fila y guarda.
  - C13 de K.4 se queda: es el único lugar que ata el juego lento a la logística de cultura del Apéndice J, la raíz identidad.
  - El §2 del volumen 3 se queda: cada oración lleva el Resultado 1 o el contraste de la rigidez.
  - La medición k=3 se queda donde el Apéndice O la cita.
  - Las ~261 palabras de los volúmenes 6–9 se quedan, por la regla de que cada volumen se lee solo.
- (antes) diferido por los lectores, para el autor:
  - la comparación de motivos de K.4 (C13);
  - los 261 palabras de reexplicaciones de la atención en los volúmenes 6–9;
  - el §2 del volumen 3;
  - los ítems 13 y 14 del Apéndice N, que piden resultados nuevos;
  - la medición k=3, que el Apéndice O cita en su lugar. y bajar `NOISE_CEILING` y
  `PROVED_IN_OPEN_PROBLEMS_CEILING` (2 → 0) cuando las guardas estén verdes.

## Cuarta vuelta: idea por idea (2026-11-13)

Nace de `esencia-cuarta-2026-11-13.md`. La guarda es `test_no_idea_of_the_origin_leaves_the_paper_silently`:
51 ideas del origen, cada una en el paper, o con su salida anotada en `ORIGIN_IDEAS_REMOVED`.

| # | Ítem | Raíz | Decide | Estado |
|---|---|---|---|---|
| 38 | La subjetividad del campo en la serie (volumen 6) | `lewin` | — | hecho (2026-11-13) |
| 39 | El cuasi-equilibrio estacionario de Lewin en el volumen 2, como lectura del umbral $\lvert\lambda\rvert=1$ | `lewin`, `seguir-jugando` | — | hecho (2026-11-13) |
| 40 | El Apéndice F remite a §2.3 en vez de repetirlo | — | autor (paper) | hecho (2026-11-13) |
| 41 | Partir las frases largas del cuerpo: 82 de más de 40 palabras y 23 de más de 60 (`esencia-lectura-2026-11-12/14-frases-largas.md`) | — | autor (paper) | hecho (2026-11-13): 82 → 7 de más de 40 palabras, 23 → 0 de más de 60; `prose_noise` 31,2 → 21,7 palabras por frase |
| 42 | El resumen: el párrafo del segundo hilo (117 palabras) a §1, que ya lo dice. Decide qué promete la puerta | — | **autor** | decidido (2026-11-14, skill editorial-review): se queda, condensado, porque es el único lugar del resumen que cumple la mitad «reglas de autómatas» del título fijado |
| 44 | Partir las frases largas de los apéndices: 40,6 → 22,5 palabras por frase y 41,6 → 3,5 % de frases largas; `APPENDIX_NOISE_CEILING` | — | autor (paper) | hecho (2026-11-13) |
| 45 | Partir las frases largas de la serie: 24,6 → 19,7 y 10,6 → 0,4 %; `SERIES_NOISE_CEILING` | — | — | hecho (2026-11-13) |
| 46 | §3.1 «el único puente formal», falso desde la Observación 25; §6.1 sin las ligaduras de las Observaciones 23–25 | `respuesta` | autor (paper) | hecho (2026-11-13) |
| 43 | El Apéndice K (36 %) como monografía compañera: es una decisión de publicación, no un corte | — | **autor** | decidido por el autor (2026-11-13): «cada apéndice es una monografía compañera». Hecho: artículo + tres monografías + lecturas + aparato, de la misma fuente y con la misma numeración (`editorial-monografias-2026-11-13.md`, `analysis/monographs.py`, `tests/test_monographs.py`) |
| 47 | Séptima pasada: el resumen repetía el autómata y la tesis; §1 contaba mal las monografías; §6.1 repetía Proposición 1 y una lista de refutaciones; §6.2 traía RSI y DPO sin resultado ni raíz | `cierre` | autor (paper) | hecho (2026-11-19): −629 palabras, resumen 438 → 409, autodescripción 7,8 → 7,2 %; los dos paralelos viven en `sources/` |
| 48 | §6.1 ítem 6 repetía la sobreafirmación del bivector que se arregló en la apertura de L | — | autor (paper) | hecho (2026-11-19) |
| 49 | Las tablas de apuestas de §5 (unas 900 palabras) restatean resultados de apéndice con sus hipótesis: una fila por apuesta con el resultado, la observación que la refuta y su estado | `medir` | autor (paper) | hecho (2026-11-26): cuatro filas comprimidas a la afirmación y su puntero. 2026-11-19: multiestabilidad (Proposición 25) y Observación 8. 2026-11-26: el acoplamiento cruzado (las hipótesis viven en §4.4, §4.6 y B.4; se queda la razón de la alineación de diseño, que sólo vivía ahí) y retardo y signo (K.13, Apéndice A para $r_S,r_A$, Proposición 25(iv) en K.13). Se quedan enteras las filas que son el único hogar de un alcance: repertorio compartido («no silla espectral completa», grep: sólo §5) y el optimizador (el corrimiento rígido, grep: sólo §5); las demás ya eran una línea |
| 50 | NFL aparece dos veces, en §5 y en §6.2: una sola vez, en §5, que es la que sirve a la raíz | `respuesta` | autor (paper) | rechazado (2026-11-19): §5 explica NFL y §6.2 lo usa para otra afirmación, $S_J=0$, con su pendiente; no es copia |
| 51 | «Qué es nuevo» del resumen, 150 palabras, contra 156 del resumen entero del primer borrador | `medir` | autor (paper) | hecho (2026-11-19): 409 → 407 palabras, con la cláusula de paso chico de la Observación 24 restituida y el problema abierto en una frase |
| 52 | Punteros: 11,7 por mil en el cuerpo contra 3,9 en el origen; §1 tiene 18 por mil | — | autor (paper) | hecho en parte (2026-11-19): 11,7 → 11,4 por mil; los punteros restantes de §1 nombran el apéndice de la primera mención, que la guarda de legibilidad exige |
| 53 | Observación 25: «la igualdad a lo largo del modo lento es medición, no teorema». Cerrado con un teorema exacto: linealizado, $1/\sqrt{1+r^2}\le\gamma_{\max}m_G\le1$ con $r=\lVert Av\rVert/(m_G\lVert v\rVert)$, e igualdad syss la rotación anula un modo lento | `respuesta` | autor (paper, 2026-11-19: «fix from root cause») | hecho (2026-11-19): `SusceptibilityRotationBracket.v`, 21 `Qed`, las dos toolchains; medido en 24 instancias ($0{,}9996$ a $1$, $r<0{,}1$) y guardado en `test_delay_general_softmax.py`. El modo lento y el margen, sin teorema espectral externo: `SymmetricSlowModeExists.v` (nativo, 20 `Qed`), con la costura guardada en `test_susceptibility_bracket_seam.py` |
| 54 | Octava pasada (`esencia-octava-2026-11-25.md`): la juntura del 07-02, «el arrastre del entorno *es* la curva de reacción», ya es teorema (Observación 25) y §3.1 abre al revés. §3.1 abre con ella; el resumen cita la ligadura general $\gamma(1-\lvert\lambda\rvert)\le\eta$ en vez de la del instrumento | `respuesta`, `lewin` | **autor** (paper) | hecho (2026-11-25) |
| 55 | Ocho resultados demuestran una frase del origen sin decirlo (síntesis de la octava, §1): una frase rotulada como lectura junto a cada uno. Amplía el ítem 31 | todas | **autor** (paper, serie) | hecho (2026-11-25): las lecturas, rotuladas, junto a sus resultados (cuerpo, J, K, L, N), registro en `APLICADO-*.md` |
| 56 | Doce errores encontrados al leer (síntesis de la octava, §3); E1 y E2 verificados | — | **autor** (paper) | hecho (2026-11-25): los doce, verificados uno por uno; la guarda de punteros lee ahora la forma «(Resultado N, Apéndice X)», que dejó pasar E1 |
| 57 | `ORIGIN_IDEAS`: S1–S3 coinciden con otro texto (verificado), y el 07-03 trae ideas sin registrar (el entorno como inconsciente, el entorno que maximiza sus transiciones, *insight* y *tipping point*). Se ajustan los patrones; cada idea se restituye o sale con su razón (guarda: `test_essence.py`) | — | **autor** (decide) | hecho (2026-11-25): S1–S3 con su frase, `ORIGIN_IDEAS_DECOYS` y su prueba; seis ideas del 07-03 (Y1–Y6); S3 e Y2 restituidas, S1, S2 e Y4 salen con su razón |
| 58 | Los cortes por tramo de la octava, unas 8.300 palabras del paper (8,6 %, cota superior) y 1.560 de la serie, aplicados por `APLICAR.md` (guarda: techos de `test_essence.py`) | — | **autor** (paper, serie) | hecho (2026-11-25): paper 97.100 → unas 92.300 palabras; serie 18.515 → 17.615; registros `APLICADO-*.md`; el ítem 49 (§5) sigue a medias |
| 59 | Proposición 1: mecanizar que las trayectorias blanda y dura coincidan en el límite, por inducción en los pasos sobre un tablero finito (lectura lineal, 2026-11-25; la fila del Apéndice O queda en ◐) | patrón-persona | Claude Code | hecho (2026-11-26): `Proposicion1TrajectoryLimit.v`, ⊢; pide una codificación continua en los tableros del alfabeto, ya escrita en §2.3 y G.11 |
| 60 | Proposición 11(ii): mecanizar el paso de $\sigma_{\min}$, hoy la hipótesis `HSig_opnorm` (lectura lineal, 2026-11-25) | — | Claude Code | hecho en parte (2026-11-26): `Proposicion11SigmaBound.v` descarga `HSig_opnorm`; queda ∅ el teorema espectral de la forma $1-\rho$, la fila sigue ◐ |
| 61 | Observación 10: extender a $W_q,W_k$ rectangulares (lectura lineal, 2026-11-25) | — | Claude Code | hecho (2026-11-26): `Observacion10Rectangular.v` (nativo), ⊢ |
| 62 | Observación 12: componer con `proposicion17_sandwich` (Kantorovich de un paso) (lectura lineal, 2026-11-25) | — | Claude Code | hecho (2026-11-26): `Observacion12KantorovichSandwich.v`, ⊢ |
| 63 | Proposición 23(vi): componer `Hqs` con la existencia del bloque nativo (lectura lineal, 2026-11-25) | — | Claude Code | abierto |
| 64 | K.14: la cola geométrica fuera del equilibrio y las coordenadas $P^{1/2}$ en `ConstantStepTrackingVector.v` (lectura lineal, 2026-11-25) | lewin | Claude Code | hecho en parte (2026-11-26): `ConstantStepTrackingSharp.v`; queda ◐ la existencia de $P\succ0$ de Lyapunov para la rama de la Proposición 9 |

## Lo que se encontró al ejecutarlo (2026-11-07)

- **El ciclo de Lewin no se sostiene tal como lo leía la sesión de origen** (corregido el 2026-11-12: la
  primera redacción decía «en ninguno de los dos modelos», y es más de lo que vale; en estos modelos la
  norma no tiene contenido y no puede representar el recongelar de Lewin, que hace de lo nuevo la norma). En el instrumento de $R_0$, el
  cruce es transcrítico y no tiene memoria: subir la norma de nuevo disuelve la cultura adoptada en vez
  de fijarla. En la autodestilación de §2.2, el punto fijo no depende de la rigidez, y la dirección de
  consenso es neutra (Observación 18). Lo que sí vale, y quedó mecanizado como Observación 21, es más
  estrecho: una cultura adoptada dura lo que dura la ventaja de quien la transmite, $R_0>1$.
- **El volumen de identidad y cultura choca con la regla de una sola costura.** Ese volumen se apoya en
  el volumen 2 (el factor y su umbral) y en el 5 (la conducta $b$, que da $g$), nunca en el anterior a
  él. Como volumen 3, el hoy 3 (la carrera de reglas) se apoya en el 2 y no en él: segunda costura.
  Como volumen 9, se apoya en el 2 o el 5: segunda costura. Las salidas son tres, todas del autor:
  1. permitir una segunda costura (`MAX_SEAMS = 2`), con su razón: un tercer hilo, la cultura, que nace
     del volumen 2 como los otros dos;
  2. una sección del volumen 2 en vez de un volumen, partiendo el 2 si pasa de `MAX_WORDS`;
  3. reescribir la carrera de reglas para que dependa de verdad del volumen nuevo (las dos escalas de
     tiempo de la copia lenta), no sólo que lo nombre.
- **El 33 % de texto sobre el texto estaba inflado por la clase.** §5 es alcance y lo que podría refutar
  el trabajo: contenido. Sólo su lista final de estado (ahora §5.1) repite el Apéndice N. Una clase por
  sección cuenta de más cuando sólo una parte de la sección es de esa clase.
- **Cortar mueve también las primeras menciones.** La única mención en el cuerpo de la Proposición 6
  estaba en §6.4; al moverla, su primera cita quedó en K.5 antes del enunciado en K.6, y la guarda de
  citas adelantadas lo marcó. Se arregló donde se cita, con «(Apéndice K.6)».
- **El registro no escribía el ancla de una subsección nueva de apéndice** («### O.2»): cada corrida le
  daba un uuid nuevo. Ahora la escribe, con prueba.
- **Una cuenta escrita a mano contradecía a la plantilla**: «Los demás problemas abiertos —diez» en §5,
  junto al «otros once» de §1.1. La guarda de conteos no veía el número después del sustantivo; ahora sí.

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
