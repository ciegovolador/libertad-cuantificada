# Aplicado: Apéndices L, M, N (2026-11-25)

Autor: «fix them all from root cause, double check before edit». Procedimiento de
`../esencia-lectura-2026-11-12/APLICAR.md`: cada pasaje se buscó por su texto, se leyó con sus
vecinos y se buscó su otro hogar con grep antes de decidir. Copia previa: `paper.before-LMN.md` en el
scratchpad de la sesión. Propuestas: `04-L-M-N.md`.

**Palabras del tramo** (de «## Apéndice L.» hasta «## Apéndice O.», sin anclas):
**11.790 → 10.852 (−938)**: L 7.428 → 7.319, M 1.757 → 1.592, N 2.605 → 1.941. El paper entero baja
942 (93.252 → 92.310, sin anclas). Las palabras por fila son aproximadas (≈).

## Errores (síntesis §3), verificados contra el texto

| error | estado |
|---|---|
| E1 | ya arreglado: N.11 decía «(Observación 16, Apéndice K.13)»; ese texto se mudó a L.4 y queda «(Observación 16)», que precede a L |
| E3 | ya arreglado: L.4 separa *Majority* ($n=7$, necesidad) de la LTF ($n=5$, suficiencia) |
| E4 | ya arreglado: «Las 32 sobrevivientes restantes … La otra mitad, por qué fallan las 24» |
| E5 | ya arreglado: «el sándwich de Kantorovich tras la Proposición 17» |
| E6 | ya arreglado; después la frase entera salió (propuesta 5) |
| E7 | ya arreglado; la entrada de M se reescribió (propuesta 14) |
| E9 | **arreglado de nuevo**: la frase decía «acota, hasta las constantes $d_{\min}$ y $d_{\max}$ de su nota». Esas constantes encierran a $\mathcal K$ con la masa fuera de blanco, no con la norma del grado 2. Con la norma $\nu=\sqrt{\sum_{i\neq i^\star}w_i^2}$: $\nu\le1-w_{i^\star}\le\sqrt{m-1}\,\nu$ (Cauchy–Schwarz), luego $d_{\min}\,\nu\le\mathcal K\le d_{\max}\sqrt{m-1}\,\nu$. El texto dice ahora eso |
| N, ítem 2 | no llama abierto lo que cierran las Proposiciones 17–18; se acortó (propuesta 21) |

## Propuestas

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| 1 | aplicado | la fila Cl del Apéndice A distingue $\mathrm{Cl}(d,0)$, $\mathrm{Cl}(m,0)$, $B_{\text{val}}$, $B_{\text{game}}$ y $B_{\text{Lewin}}$ | −18 |
| 2 | aplicado | la fila $H$ del Apéndice A ya distingue la entropía del Hessiano por bloques (§IX: no interrumpir un enunciado) | −7 |
| 3 | aplicado en parte | sale «Ensamblaje directo… sin insumos nuevos» (calificación); se queda la frase de exclusión, que la demostración no da | −15 |
| 4 | aplicado, con corrección | reescrito; se conserva que lo que se anula es el peso, no el bivector de cada error; la constante es la exacta (E9) | ≈ −90 |
| 5 | aplicado | dentro de la Proposición 17, sin restringir nada: la lectura de muestreo está en su encabezado, Ferns–Panangaden–Precup en la Proposición 18, que sigue | −52 |
| 6 | aplicado | dos calificaciones («no es una coincidencia», «no por coincidencia») para una afirmación | ≈ −45 |
| 7 | aplicado | salen el inciso sobre el Apéndice M, «no sólo citada» y «El punto que esto agrega» | −22 |
| 8 | aplicado, reescrito | ver «Lecturas» abajo | +32 |
| 9 | aplicado, con un rescate | se conserva la no-afirmación sobre la atención de Clifford (alcance, §IX-bis); salen las listas largas de autores (en §6, ítem 5 y en las referencias) y la frase que repetía que el vocabulario es el de las Proposiciones 1 y 7 | ≈ −35 |
| 10 | aplicado | «Se enuncian acá porque…» es texto sobre el texto; la verificación a $n=9$, $n=15$ de un corolario mecanizado en general $n$ sobra. La verificación numérica de la Proposición 21 se queda en una frase | ≈ −55 |
| 11 | ya hecho (E4) | | 0 |
| 12 | aplicado, en cuatro párrafos | L.4 recibe de N.11: Parseval, el censo de $n=3$ con la media no ponderada, el certificado en $x=(1,1,-1,1,1)$, $\rho=1/100$ (verificado aquí en aritmética exacta: $f=+1$, $T_\rho f=-299899999/8\cdot10^{10}$; $I=11/8$; grado uno $(1,1,7,1,1)/8$), el Ejemplo 3.3 con pesos y tramos, $I[\mathrm{Maj}_{5,7,9}]$ (verificados con $n\binom{n-1}{(n-1)/2}/2^{n-1}$), el camino mecanizado y la ausencia de archivo Coq para Parseval. La definición de SP/USP y el alcance $\rho\in(0,1)$ pasan al párrafo de atribución, que nombraba USP sin definirlo. Sale el puntero «(Apéndice N, ítem 11)» | ≈ +150 |
| 13 | aplicado | N.11 queda en su problema abierto (Problema 8.1) y su prescripción; el número de ítems de N no cambia (once, `open_problems_es` sin tocar). El Material suplementario apuntaba dos veces a «Apéndice N, ítem 11(b)»; ahora apunta a L.4 | ≈ −560 |
| 14 | aplicado | la entrada de M dice una vez que no identifica nada | ≈ −15 |
| 15 | rechazado | el brief pide la Observación 14 intacta | 0 |
| 16 | aplicado | las dos notas de M.3 sobre el grado 2 se funden: antes de la Observación 15 queda la pregunta («no se afirma aquí», a la que la Observación 15 responde «la pregunta dejada abierta arriba»); después, el conteo de dimensión y lo probado sólo en el caso lineal-cuadrático | ≈ −75 |
| 17 | rechazado | el brief pide la Observación 15 intacta; su «identidad conjeturada arriba» sigue teniendo referente en el título de M.3, que por eso no se cambió | 0 |
| 18 | aplicado | dentro del Corolario 5, «Es consistente con… (§M.3)» repite que no se identifica; el ciclo con $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$ vive en la Proposición 9(iv), $A=0$ syss $\beta_{\text{fast}}-\alpha_{\text{fast}}=-2$ en el Corolario 3. Sale el párrafo que «conecta» con E.2 y L sin decir cómo | ≈ −85 |
| 19 | rechazado casi entero | §5.1 dice «El desglose por régimen está en el Apéndice N (ítem 1)»: N.1(b) es ese desglose, y la reescritura propuesta lo devolvía a §5.1, un círculo. Sólo sale el puntero de vuelta a §5.1. El añadido opcional («la identidad y la norma que se autodestilan») se difiere: la copia lenta es una media móvil del estado, y llamarla identidad y norma no está verificado contra la Proposición 25 | −3 |
| 20 | aplicado, reescrito | «que sobre $F$ no lo hay» ya está en el mismo ítem; «en la Proposición 9, $l_1\equiv0$» sólo vive aquí y se queda | −5 |
| 21 | aplicado | Larsen y Skou se citan en F (1873); el carácter ad hoc de la construcción, en la Proposición 18 | ≈ −45 |
| 22 | aplicado | | −10 |
| 23 | aplicado | la salvedad de unidades (7(iii-bis)) y Dieckmann y Law viven en H.1 | −25 |
| 24 | aplicado | sale «es evidencia más fuerte contra la lectura de independencia…» (argumento); la igualdad y el dominio $R_0>1$ están en la tabla | ≈ −90 |
| 25 | aplicado, reescrito | ver «Lecturas» abajo | +16 |

## Lecturas devueltas (síntesis §1)

| propuesta | dónde | qué | verificado contra |
|---|---|---|---|
| 8 | *Lectura* de la Observación 13 | bajo la política de muestreo, el techo $\ln\#\{V_i\text{ distintos}\}$ cuenta las consecuencias distintas que un paso deja alcanzables: la forma exacta, a un paso, de seguir jugando como mantener abiertas las conductas alcanzables (Apéndice D) | Observación 13: techo de un canal determinista = log del tamaño de su imagen; absorbente ⇒ $\mathfrak E=0$, recíproca falsa (una sola virtud $V\neq0$ deriva). La nota del Apéndice D ya lee seguir jugando como opcionalidad |
| 25 | N, ítem 3 | la alcanzabilidad es el patrón que sigue siendo él mismo **con** margen; el *glider* lo hace sin margen | §2.3: las 22 perturbaciones de una celda lo deshacen. Se rechazó la forma propuesta, «como el *glider*»: el *glider* no es un atractor con cuenca, y la comparación habría afirmado lo contrario de §2.3 |

## Pruebas

Todas las que leen el paper, más las tablas y los conteos: **353 pasan**. Cuatro rojos intermedios,
arreglados desde la causa: una cita a la Observación 12 sin «más abajo»; $\kappa$ sin su dueño
(«el acoplamiento $\kappa$»); seis oraciones nuevas de más de 40 palabras, partidas hasta volver a
22,1 y 3,4 %; y la cita «Apéndice K.13» que L.4 heredó de N.11, que subía a 20 las citas de la
monografía de autómatas al juego lento (techo 19): queda «(Observación 16)». Los cortes bajaron tres
techos de `tests/test_monographs.py`: lecturas→juego lento 26 → 23, autómatas→lecturas 2 → 1,
lecturas→autómatas 15 → 14.

La auditoría de pérdida por oraciones da 47 trozos perdidos. Todos son cortes de esta tabla o
reformulaciones. No hay pérdidas reales: lo que no tenía otro hogar ($l_1\equiv0$ en la Proposición
9, la no-afirmación sobre la atención de Clifford, los datos de N.11) se conservó o se movió a L.4.
