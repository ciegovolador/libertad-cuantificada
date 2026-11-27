# Aplicado: Apéndice K, primera parte (2026-11-25)

Autor: «fix them all from root cause, double check before edit». Procedimiento de
`../esencia-lectura-2026-11-12/APLICAR.md`: cada pasaje se buscó por su texto, se leyó con sus
vecinos y se buscó su otro hogar con grep antes de decidir. Copia previa: `paper.before-K1.md` en el
scratchpad de la sesión. Propuestas: `02-K-primera.md`.

**Palabras del tramo** (de «## Apéndice K.» hasta la lectura de la Proposición 9 que cierra en
«Proposición 9(vi).», sin anclas): **18.722 → 17.021 (−1.701)**. De eso, 618 palabras se mudan a
K.26 y unas 70 a §6.2. El paper entero baja **990** palabras netas (95.418 → 94.428). Las palabras por
fila son aproximadas (≈).

## Propuestas

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| P1 | aplicado | la pregunta repetida se funde con la primera; se borra el separador «---», «Lo que sigue dice qué hipótesis…» y «los números de subsección son identificadores estables» (§XIII ya lo dice). La entrada nombra la ruta de percepción de la tabla de §4 | ≈ −25 |
| P2 | aplicado en parte | sale «no es algo que este paper pruebe en general» y el «recorrido de segundo orden»; el alcance queda («resuelto sólo en el caso lineal-cuadrático»). Se conservan $S$ y la forma del tablero (las dos rutas y el patrón como persona). **Error corregido:** el eslogan vive en §2.1, no en §1 | ≈ −60 |
| P3 | diferido en parte | la cadena proverbial queda: la nota misma dice que es del autor (`sources/aristoteles-habito-caracter-destino.md`: la pidió el autor como marco). Sale «de ahí el nombre de esa noción en este paper» y «literalmente»; el párrafo se parte, y su cierre lee la Proposición 9 como el $B=f(P,E)$ de Lewin | ≈ −5 |
| P4 | aplicado | la frontera de la Proposición 24 vive en K.13; la Observación 9 y la bola abierta, en sus enunciados. Se **conserva** «con los iterados dentro de la bola donde vale», hipótesis de la vía de K.14 que la reescritura propuesta soltaba | ≈ −110 |
| P5 | aplicado, con dos rescates | se conservan el alcance «estado rápido fijo, fuera del equilibrio rápido», la silla $u^*$ y que la regla nula es Nash miope estricto con $J=\mu I$ en cualquier dimensión: este pasaje es su único hogar en K (B.3 apunta aquí) | ≈ −120 |
| P6 | aplicado | §4.5 y K.1 | −23 |
| P7 | aplicado | historia del proceso; las tres piezas mecanizadas quedan en una oración | ≈ −45 |
| P8 | aplicado, movido | el teorema de bloques simétricos y 144/144 viven en K.13; el barrido ($\tau\in\{0.05,0.2,0.5\}$, paso a ½ y ¼ del umbral) no tenía otro hogar y pasa a la frase de K.13 | ≈ −95 en el tramo |
| P9 | aplicado en parte | se conserva el canal escalar $\bigl(\begin{smallmatrix}a&b\\\tau&1-\tau\end{smallmatrix}\bigr)$ con su margen (único hogar tras P8) y los términos cruzados estado↔copia | ≈ −10 |
| P10 | aplicado | «La pregunta es natural», «La aritmética… funciona», «no es un artefacto… de la forma más dura», «que conviene decir en el vocabulario del marco» | ≈ −40 |
| P11 | aplicado | el párrafo de la banda dice lo mismo con su alcance | −42 |
| P12 | aplicado, reescrito | «La misma inversión aparece en K.13:» | ≈ −8 |
| P13 | aplicado | se conserva el título «El umbral rápido-lento», que K.2, K.3 y el Hecho 5 citan por nombre | ≈ −55 |
| P14 | aplicado | las dos viñetas y el procedimiento de tres pasos salen: es Kuznetsov (2004, §3.4), ya citado. Queda la advertencia de signo ($-J$ contra $+J$) y se define $l_1$ en su primera mención. El puntero del Apéndice N pasa a «Kuznetsov, 2004, §3.4, con la convención de signo del Apéndice K.1» | ≈ −200 |
| P15 | aplicado en parte | sale la independencia de los pesos (K.1); queda la identidad hasta $3\cdot10^{-11}$, que aquí es la de la proyección-I con *prior* (`artifacts/equilibrium_max_entropy_check.json` mide las dos con un solo barrido) | ≈ −12 |
| P16 | aplicado | el título decía «preservada» y el párrafo decía que la contemporaneidad se pierde | ≈ −40 |
| P16b | movido | a §6.2, viñeta «Atención», nombrando el régimen del Apéndice K.2; las tres referencias siguen citadas | −78 en el tramo |
| P17 | aplicado, reescrito | queda una oración: el umbral $T\ge\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ y Popoviciu, porque el primer Lema remite «subiendo $T$ (más abajo)» a este párrafo | ≈ −75 |
| P18 | aplicado | la acotación vive en K.4 y en la tabla de K.2 | ≈ −40 |
| P19 | movido | las cinco demostraciones de la Proposición 23 pasan a **K.26**, como K.15–K.25; el enunciado dice «(Demostración: Apéndice K.26.)». Ninguna prueba fijaba su lugar; el ancla de K.26 la generó `build_result_registry.py`. Al salir de la cita, sus oraciones largas contaban en el ruido de los apéndices y se partieron | −618 en el tramo |
| P20 | aplicado, reescrito | la literatura vive en §6.1, ítem 3. **Error corregido:** «en cualquier estacionario, en una silla» era falso para la regla nula (Nash miope estricto); dice «estacionario no trivial» | ≈ −80 |
| P21 | aplicado | | ≈ −30 |
| §2.3 restantes | aplicado | «—identidad, no analogía—», «Lo que sobrevive es preciso», «dicho con precisión», «Conviene decir qué mide», «explícito y no menor», «La lectura vale la pena», «y aquí en su sentido genuino, no sólo por analogía» | ≈ −45 |
| §2.2, 3311 | aplicado | «El objeto que el paper ejecuta» → «La *softmax* real con el cableado aditivo de la Definición 1» | −3 |

## Lecturas devueltas (síntesis §1)

| propuesta | dónde | qué |
|---|---|---|
| H1 | K.4, tras $\eta(\cdot)<\lambda'$ | *Lectura.* aprender rápido o identidad floja, no las dos, con su alcance (vía *small-gain*, suficiente y no necesaria; la rama de signo favorable de la Observación 7 es estable con $\lambda'=0$). El párrafo de diseño se queda con la auto-destilación |
| H2 | K.4, tras el descenso en $W_v$ | *Lectura.* con $y$ el paso hacia $p_{\mathrm{meta}}$, $\vert y\vert$ es la tensión de §2.1 y la libertad-de-meta cobra continuación; canal escalar, $y$ y $\bar e$ congelados. La pared de 470 palabras se parte en tres |
| H3 | K.1, tras «Causa raíz» | *Lectura.* un error de predicción hacia un estado-meta mide la tensión de Lewin; su gradiente se anula sólo en la meta (K.4), y el de $-\ln Z$ cuando la ruta deja de sorprender |
| H4 | título de K.1 | «El juego lento sobre $F$: congelado o con una hoja, y el cruce de Hopf, con $l_1$ sin calcular». El número no cambia; `build_result_registry.py` regeneró la etiqueta en `result-ids.json`, `NUCLEO.md` y la guía |
| P3/K.1 | entrada de K y K.1 | el $B=f(P,E)$ de Lewin, leído en las reglas, cierra la lectura de la Proposición 9 en la entrada; en K.1 el párrafo de 340 palabras se parte para que la frase cierre el suyo |

«Lewin» en el tramo: 5 → 6.

## Pruebas

Todas las que leen el paper, más las tablas: **349 pasan**. Se bajó `APPENDIX_NOISE_CEILING["frases_largas_pct"]`
de 3.5 a 3.4, lo medido después de los cortes.

La auditoría de pérdida por oraciones da 54 trozos perdidos. Todos son cortes de esta tabla o
reformulaciones. No hay pérdidas reales: lo que no tenía otro hogar (el barrido de la copia lenta, la
silla $u^*$, la regla nula como Nash miope estricto, la hipótesis de la bola de K.14, el canal escalar
de la copia lenta) se conservó o se movió a su resultado.
