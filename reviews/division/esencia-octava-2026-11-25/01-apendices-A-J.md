# Tramo 01: Apéndices A–J (`manuscript/paper.md` 1248–2695)

Lector del relevo, 2026-11-25. Leí enteros los tres textos de origen, el resumen y §1 (1–98), y el
tramo 1248–2695 en orden. Las palabras se contaron con Python (`split()` sobre el texto con las
marcas `>` de cita quitadas y sin las anclas `<!-- id -->`). Con ese criterio el tramo tiene hoy
**20.119 palabras**.

Siglas de origen, para citar líneas: **Ses** = `af11d5a:sources/lewin-former-session.md`;
**B1** = `af11d5a:manuscript/paper.md` (primer borrador); **Sín** = `ae06e4f:manuscript/paper.md`
(la síntesis del 07-03). Los números de línea de hoy son los de `manuscript/paper.md` del 2026-11-25.

---

## 1. Ideas del origen en el tramo

### Conservadas

- «Un símbolo, un significado» (Sín 323) abre hoy el Apéndice A (1250), palabra por palabra.
- La tabla de lecturas de la computación (Sín 407–418) es hoy la tabla de C (1523–1534), fila por
  fila. Las identidades exactas (Sín 420–428) siguen en C 1536–1541.
- «La moneda es la información» y «la entropía no es la complejidad» (Sín 430–440) siguen en C
  1623–1629, con la misma conclusión: «más entropía» no es «más libre».
- La vida entre ⟨s⟩ y ⟨/s⟩, y el fin de seguir jugando (Sín 16–18, 129–141), abren el Apéndice D
  (1649–1651). Carse sigue en A 1276 y D 1660.
- «Los dos extremos son muerte, sólo el filo es vida» (Sín 269–273) vive en E.1 1741–1742: «las dos
  columnas extremas son muerte […]; la vida es la banda central». Es la imagen de una raíz.
- «Todo lo anterior tiene un modelo donde se lo ve correr» (Sín 277) abre el Apéndice F (1859), y
  el patrón como persona sigue ahí. El cañón de *gliders* como juego infinito (Sín 285) está en F.3
  1935.
- Λ y no ρ en el autómata (Sín 351), el *blinker* como Clase 2 (Sín 361) y el borde del caos como
  conjetura objetada (Sín 366–371) siguen en B 1337–1342 y F.3 1939–1946.
- «La libertad no se siente; se mide» (B1 §4) cierra F.5 (1989–1991).
- La Reina Roja como imagen de γ>1 (B1 §3) está en el glosario I (2419–2426). Wald (B1 §4) está en I
  2519–2527, con el alcance afilado: la optimalidad vale sólo para hipótesis simples.

### Fortalecidas

- **Los tres «unos» son ahora cuatro.** Sín 377–383 decía que γ=1, |λ|=1 y Λ=0 son una frontera a
  tres escalas. B 1361–1383 agrega κ₀=0, el nivel de las reglas, con su cota de paso η_s.
- **El único puente γ↔λ** (Sín 374) es hoy la Proposición 3 (B 1363) más la hipótesis de alineación
  de B.4 (1407–1415), que es necesaria y suficiente y está mecanizada en 2×2.
- **La irreducibilidad como no-introspección** (Sín 299–304) recibe en F.5 «su respaldo y su límite»
  (1990): ni intervenir alcanza en el caso universal.
- **El test de dos niveles** (B1 §4) se generaliza a vectores (Proposición 5, B 1480–1502) y se valida
  sobre una dinámica entrenada (J 2577–2586).
- **La computación como óptimo**: el *softmax* minimiza la energía libre variacional, con la brecha
  igual a T·KL (C 1543–1545). Sín sólo nombraba 𝓕=−ln Z.

### Transformadas

- **Persona y norma como inercias** (Ses §3.4; Sín 120–122): λ′, μ′ siguen en A 1277. El instrumento
  usa otras dos, λ_cult y μ_cult (A 1278), y A advierte que no son las mismas.
- **Socialización y liderazgo** (Ses §3.6; B1 §4, «Lectura lewiniana») son hoy fases de R₀ en J
  2572–2573. Ya no salen de comparar λ con μ sino de R₀=gλ_cult/μ_cult.
- **Tokens/contexto rápido contra pesos lentos** (Sín 457–459) es hoy el par capa rápida / capa
  lenta (A 1314).
- **Maximizar las conductas alcanzables** (Sín 117, 139) es hoy el empoderamiento de D (1660–1686),
  declarado «propuesta de lectura, no un resultado».
- **La persona como autovector del entorno** (Sín 232–243) aparece en B 1419–1421 como supuesto
  tácito de la Definición 5. La imagen («uno es un modo de su mundo») vive en el cuerpo, §4.1, 547.
- **La codificación predictiva** era una de cuatro lecturas equivalentes (Sín 102–106). Hoy es un
  «diccionario de modelado, no una identidad derivada» (C 1518–1519). Es una corrección justa.

### Invertidas

- **Las dos rutas de la inferencia activa** (Sín 442–452) eran los dos términos de S/C. Hoy A 1266
  dice que «se leen sobre ella sin coincidir con numerador y denominador», y el cuerpo (§2.1,
  211–215) explica por qué: la percepción y la acción entran por α en las dos mitades.

### Enterradas

- **La complejidad combinatoria** (Sín 460–464, Hidalgo–Hausmann) y **la percolación** (Sín 465–468)
  viven sólo como propuesta en H.5 (2322–2331). El *insight* y el *tipping point* desaparecieron.
- **La lectura t-SNE del tablero** (Sín 385–398) no aparece en ninguna línea. Sín mismo la declaraba
  metáfora sin mecanismo. No propongo devolverla.
- **Lewin.** En las 20.119 palabras del tramo, Lewin aparece sólo en la tabla A (dos celdas, 1262 y
  1267, y dos avisos de notación, 1299 y 1302) y en el nombre *Lewin-former* (2557). El Apéndice J
  mide ese modelo, el de la sesión de origen, y ninguna frase dice qué tiene de Lewin. Es la
  propuesta J5.
- **El ciclo descongelar → mover → recongelar** (Ses §3.6, B1 §4) no está en el tramo, pero sí en el
  cuerpo, §4.6 897–910, con su alcance honesto. El tramo no necesita repetirlo.

---

## 2. Grasa, frase por frase

### A (2.174 palabras)

- 1250–1253: texto sobre el texto. Describe qué contiene la tabla. Propuesta A1.
- 1304–1305: «Nombres que el texto usa como vocabulario…» repite el título en bold. Propuesta A2.
- 1299 y 1302 avisan dos veces que la B genérica no es la de Lewin. Basta la de 1302. Propuesta A3.
- El resto de las notas son dueños de letras (guarda OWNED). No las toco.

### B (2.689 palabras)

- 1361: el título lleva un puntero dentro, «(cuatro con el juego lento — ver cuarto umbral
  abajo)». Propuesta B1, que además dice la imagen entera.
- 1399–1402: párrafo puntero. Su contenido vive en K.4 (3045–3058). Propuesta B2.
- 1413 repite §4.4 749–752 casi literal (ver R1 abajo). Lo dejo: B.4 es la casa de la prueba.
- 1417: tercera casa de la lectura del instrumento, después de §4.6 (910–914) y de J. Propuesta B3.
- 1444–1450: proceso («Hoy ese espacio…»), y anuncia tres instancias que la tabla de 1472 repite.
  Propuesta B4. La frase de 1469 vuelve a decir «no un resultado nuevo cada vez». Propuesta B5.
- 1504–1505: «acompaña, no reemplaza» repite lo que la Proposición 5 ya delimita en 1487–1488.
  Propuesta B6.
- **Estructura.** B tiene una sola subsección, B.4, sin B.1–B.3. Todo lo que sigue a 1419 (qué
  reemplaza a λ, el Principio, la Proposición 5, el subespacio invariante) cae bajo el título «La
  brecha como observable del espectro» sin serlo. Sugiero un `### B.5 Qué reemplaza a λ` en 1419,
  con su ancla generada por `build_result_registry.py`. No lo cuento como corte.

### C (1.864 palabras)

- **Contradicción en 1551–1558.** La línea 1551 dice que Cov_w(V,C) «se deriva del propio *softmax*»,
  sin sondeo. La 1555–1558 dice que «sin perturbar deliberadamente el insumo, la sensibilidad no se
  revela». La tabla de B (1476) da la razón a la primera: «(a) trivial». Propuesta C1.
- 1634: texto sobre el texto, «este párrafo, *dentro de* un paso». La frase anterior ya delimita.
  Propuesta C2.
- Observación 3 (1581–1586): «literalmente, no por analogía» es calificación. Su exclusión de la
  versión diacrónica es historia: la Observación 4, en la línea siguiente, la da. Propuestas C3, C4.
- Observación 4, 1608–1612: el puntero a H.8 lleva su título entre paréntesis. Propuesta C5.
- 1561–1573 (261 palabras) es una pared. No se corta: se parte en «**Nota:**» (1567).

### D (568 palabras)

- 1652: «dos precisiones, no vinculantes para el cuerpo» es texto sobre el texto. Propuesta D1.
- 1684–1686: frase cuyo único contenido es un puntero a la Observación 13, ya nombrada en 1657.
  Propuesta D2.
- 1649–1658 (204 palabras) es una pared: partir en «Lo que sí separa» (1656).

### E (2.122 palabras)

- 1691–1696 queda: es la puerta de la monografía de autómatas (`analysis/monographs.py`, piezas E,
  F, L.3, L.4).
- 1698–1700: texto sobre el texto («Este primer apéndice…»). Propuesta E1.
- 1710: «Esta sección nombra esos seis finales…». Propuesta E2.
- 1733–1734: lectura candidata, «no desarrollado aquí», sin enunciado ni alcance. Propuesta E3.
- 1744–1745: repite B 1356–1357 (ver R8) y califica, «Tres hechos elementales» (§IX-bis). Propuesta E5.
- 1828–1832: el recuento de celdas es texto sobre el texto, con siete números tecleados a mano que
  derivarán. Propuesta E4.
- 1810–1826 (373 palabras) es la pared más larga del tramo: partir antes de **F6** y de **F8**.

### F (3.279 palabras con F.6)

- 1873–1874: «no es un detalle de conveniencia» es calificación. Propuesta F1.
- 1869–1880 (353 palabras): partir en tres párrafos, uno por salvedad (i), (ii), (iii).
- 1924–1930: la nota se declara a sí misma «de vocabulario, no una identidad». La lectura de C como
  *harness* vive en §2.1, 195. Propuesta F2.
- 1969–1973: «no una instancia de lo mismo» y «no se funden aquí» repiten la lista que viene.
  Propuesta F3.
- 1980–1992 (280 palabras): la pared esconde la raíz «la libertad se mide, no se siente». La lista de
  cuatro límites es de verdad paralela, así que se gana el respiro. Propuesta F4.
- **2047, dos rangos para lo mismo.** «La mejor de cada celda pone entre 0,66 y 0,99» y, cinco líneas
  después, «Las mejores llegan a 0.85–0.99». Mezcla además coma y punto decimal. Propuesta F5.

### G (1.453 palabras)

- Las pruebas ganan su lugar. Dos cortes menores: la entrada de 2089–2092 (G1) y la glosa de
  WebAssembly en 2248, que es texto del aparato (G2).
- G.4 (2116–2118) no cierra con □ ni ■. Menor.

### H (2.002 palabras)

- H entero es «propuesta, no desarrollada». Sirve a la tesis sólo por H.5–H.8 (la red de S).
- 2268: «(ver el cierre de esta entrada)» es puntero interno. Propuesta H1.
- 2354–2356: la matriz de Johari se descalifica sola («sólo una taxonomía», «no como resultado»).
  Su desarrollo vive en `sources/apendice-h-detalles-2026-08-31.md` (línea 33). Propuestas H2, H3.

### I (1.662 palabras)

- Un glosario repite por oficio. Recorto sólo dos entradas que repiten afirmaciones con estatus:
  Reina Roja (I1) y *opponent shaping*, que repite el alcance de H.1 (I2).

### J (2.306 palabras)

- 2557–2575 (370 palabras): pared. Partir en «La **lectura**» y en «**Dos acoplamientos**».
- 2574–2575: puntero sin contenido, «misma advertencia sobre "régimen" que en el Apéndice K». J1.
- 2628–2630: nombra el campo `converged: true` de un archivo (STYLE_GUIDE §VIII). Propuesta J2.
- 2645–2646: «la guarda viva es la que vale» habla de la suite, no de la medición. Propuesta J3.
- 2648–2681 (586 palabras): historia del proceso («exigió además cambiar la regla», «se
  releyeron»), y cifras de control que ya viven en
  `sources/cruce-medido-contra-el-presupuesto-2026-09-18.md` (líneas 51–136). Propuesta J4.
- **Lo que falta**: ninguna frase dice qué tiene de Lewin el *Lewin-former*. Propuesta J5.

### Repeticiones, con sus hipótesis, para cruzar tramos

- **R1.** «Si alineado, la tasa propia de la brecha es un autovalor del mapa acoplado.» Hipótesis: el
  funcional de brecha es autovector izquierdo del Jacobiano. Casas: §4.4 749–752, B.4 1409–1413, J
  2588–2591, §4.6 912–914.
- **R2.** «Tasa = 0, R₀ = 1 y |λ| = 1 son un cruce; "tasa = 1" depende de la unidad de tiempo.»
  Hipótesis: la logística de la Observación 21. Casas: Observación 21 (894), B.4 1417, J 2571–2572.
- **R3.** «A esfuerzo constante la pendiente no está en el dato» (Observación 2). Hipótesis: u de
  clase C¹, observada en un solo v₀. Casas: §3.2, B 1454–1456, C 1555–1558, F.5 1981, J 2577–2578,
  G.4.
- **R4.** «W_v no aprende de 𝓕» (Observación 5). Hipótesis: sin *weight decay*. Casas: §2.1 205,
  C 1597–1606, G.7, H.8 2397.
- **R5.** «Consensus optimization sólo modifica S_J; SGA queda abierto.» Hipótesis: el caso
  lineal-cuadrático en el filo de la Proposición 9. Casas: H.1 2270–2277, I 2469–2470.
- **R6.** «Clase 4 ↔ borde del caos ↔ cómputo es conjetura (Langton), objetada (Mitchell et al.).»
  Casas: E.3 1789 y 1794–1795, F.3 1944–1946, I 2538–2541.
- **R7.** «La entropía no es la complejidad.» Casas: C 1627–1629, A 1275.
- **R8.** «Un ciclo atractor tiene Λ<0; Λ=0 lo dan la rotación neutra y los puntos fijos no
  hiperbólicos.» Casas: B 1356–1357, E.1 1744–1745.

---

## 3. Propuestas de corte

Cada fila: línea, texto de hoy (≤15 palabras), palabras hoy → después, y adónde va lo que sale.
«—» en la reescritura es borrar. Las reescrituras largas van enteras debajo de la tabla.

| # | Línea | Texto de hoy | Hoy → después | Reescritura | Adónde va / otro hogar |
|---|---|---|---|---|---|
| A1 | 1250–1253 | «Un símbolo, un significado, para los objetos del marco: cada uno con…» | 56 → 25 | «Un símbolo, un significado; los nombres propios de otras literaturas están en el Apéndice I. Algunas letras tienen además un uso local, definido donde aparece:» | descripción de la tabla: se cae |
| A2 | 1304–1305 | «Nombres que el texto usa como vocabulario, con su significado en una frase…» | 21 → 4 | «**Términos propios del marco.**» | la tabla lo muestra |
| A3 | 1299 | «; $B$ genérico no es la $B=f(P,E)$ de Lewin (Introducción)» | 10 → 0 | — | A 1302 |
| B1 | 1361–1362 | «Tres umbrales, una frontera (cuatro con el juego lento — ver cuarto umbral…)» | 53 → 41 | abajo | — |
| B2 | 1399–1402 | «El mismo término hace otro trabajo en el Apéndice K.4: por encima…» | 49 → 0 | — | K.4 3045–3058 |
| B3 | 1417 | «En la instancia *softmax* la alineación es de **diseño** (§4.6), así que…» | 106 → 16 | «En la instancia *softmax* la alineación es de diseño, y la frontera se mide (Apéndice J).» | Obs. 21 (894), §4.6 912–914, J; «tres lecturas de un cruce» puede pasar a la puerta de J |
| B4 | 1444–1450 | «El mismo hueco, ahora desarrollado, al nivel del esfuerzo. $\gamma=u'(v)$…» | 125 → 55 | abajo | tabla de 1472 |
| B5 | 1469–1470 | «Cuatro instancias del mismo principio, como sustituciones de $(p,q,f,x_0)$ —no un…» | 21 → 7 | «Sus cuatro instancias, como sustituciones de $(p,q,f,x_0)$:» | — |
| B6 | 1504–1505 | «La Proposición 5 acompaña, no reemplaza, a la Proposición 2…» | 26 → 0 | — | Prop. 5, 1487–1488 |
| C1 | 1555–1558 | «Es el principio de medición por perturbación (§3.2) un piso más abajo…» | 40 → 0 | — | contradice 1551; R3 tiene seis casas |
| C2 | 1634 | «Ellos miden entropía a través de *pasos de gradiente*; este párrafo…» | 15 → 0 | — | 1630–1631 ya delimita |
| C3 | 1581–1586 | «aplicado literalmente, no por analogía, a un instante fijo. La identidad vale…» | 68 → 40 | abajo | Obs. 4 |
| C4 | 1589–1590 | «La versión diacrónica que la Observación 3 dejó fuera de alcance sí…» | 16 → 1 | «Con» | — |
| C5 | 1608–1612 | «El otro canal que la activa —agregar o quitar un token…» | 41 → 19 | «El otro canal que la activa, agregar o quitar un token del repertorio $\{V_a\}$, es el del Apéndice H.8.» | H.8 2396 |
| D1 | 1651–1652 | «Este apéndice le da dos precisiones, no vinculantes para el cuerpo…» | 15 → 4 | «Primero, una precisión negativa:» | — |
| D2 | 1684–1686 | «Un vínculo cuantitativo entre $\mathfrak{E}$ y $H(w)$, condicionado a una lectura…» | 22 → 0 | — | D 1657; Obs. 13 (L.3) |
| E1 | 1698–1700 | «Este primer apéndice clasifica los sistemas guiados por reglas por su destino…» | 50 → 31 | «Aquí los sistemas guiados por reglas se clasifican por su destino, con el estado del conocimiento de cada celda. Las dos libertades entran sólo al final (E.4), como lectura del mapa.» | — |
| E2 | 1710 | «Esta sección nombra esos seis finales y los ordena en un eje.» | 12 → 0 | — | Definición 6 |
| E3 | 1733–1734 | «Candidato de lectura para el **atractor-fijo**, no desarrollado aquí: los puntos focales…» | 52 → 0 | — | ningún enunciado; borrar Schelling (1960) de la bibliografía, sólo citado aquí |
| E4 | 1828–1832 | «**Recuento de las dos tablas.** De las 48 celdas, 22 llevan…» | 83 → 0 | — | las tablas de 1781 y 1803 |
| E5 | 1744–1745 | «Un ciclo atractor de un mapa tiene $\Lambda<0$, no $\Lambda=0$ (…)» | 32 → 9 | «Un ciclo atractor tiene $\Lambda<0$, no $\Lambda=0$ (Apéndice B).» y «Tres hechos elementales» → «Tres hechos» | B 1356–1357 |
| F1 | 1873–1874 | «Esa separación no es un detalle de conveniencia, porque es la que…» | 28 → 18 | «Esa separación fuerza que la tabla de reglas ocupe la ranura de valor y no la de clave.» | — |
| F2 | 1924–1930 | «Nota (la escalera y la libertad-de-meta, informal). Si $C$ es lo que…» | 95 → 0 | — | §2.1 195 (el *harness* como C) |
| F3 | 1969–1973 | «Los Hechos 3–4 que siguen prueban algo **más fuerte**, no una instancia…» | 41 → 14 | «Los Hechos 3–4 prueban algo **más fuerte**, la **indecidibilidad**: ningún algoritmo decide, ni corriendo.» | lista de F4 |
| F4 | 1980–1992 | «El eslogan exacto es **"predecir exige correr"** —nunca "verificar exige correr"…» | 280 → 190 | abajo | Hecho 4 ya dice que ninguna corrida certifica la clase |
| F5 | 2047 | «**Censo.** En LifeGPT (Berkovich y Buehler, 2025) la atención no es…» | 160 → 111 | abajo | desplazamientos pasados y futuros: `sources/lifegpt-como-instrumento-2026-09-11.md` 54 |
| G1 | 2089–2092 | «Cada entrada prueba un resultado que señala hacia acá con…» | 53 → 32 | «Las pruebas de los resultados del cuerpo, de las Observaciones 3–5, del Lema 1 y del paso de realizabilidad de la Observación 10. Los Apéndices L y M llevan las suyas consigo.» | — |
| G2 | 2248 | «mecanizado en Coq WASM (**WebAssembly**: el *bytecode* portable que corre…» | 19 → 6 | «*(Verificación: mecanizado en Coq, sin `Admitted`.» | — |
| H1 | 2268 | «Consecuencia no explotada, y **candidata, no establecida** (ver el cierre de esta entrada):» | 14 → 4 | «Candidata, no establecida: su» | — |
| H2 | 2354–2356 | «La matriz de Johari (Luft e Ingham, 1955; popularizada como "known unknowns"…» | 61 → 0 | — | `sources/apendice-h-detalles-2026-08-31.md` 33; borrar Luft e Ingham (103) y Rumsfeld (137) de la bibliografía |
| H3 | 2358–2359 | «y el desarrollo completo de la matriz de Johari y el addendum…» | 13 → 7 | «y el desarrollo completo del addendum ponderado,» | — |
| I1 | 2419–2426 | «**Reina Roja (hipótesis de la).** En *A través del espejo* (Lewis Carroll)…» | 143 → 82 | abajo | §3.1, Def. 9, Prop. 8 |
| I2 | 2463–2471 | «**Opponent shaping / LOLA / *consensus optimization* / *Symplectic Gradient Adjustment*.**» | 137 → 79 | abajo | H.1 (R5) |
| J1 | 2573–2575 | «(misma advertencia sobre "régimen" que en el Apéndice K)» | 23 → 14 | se borra el paréntesis | — |
| J2 | 2628–2630 | «Las 14 filas —13 configuraciones distintas: … (marcadas `converged: true`…» | 30 → 10 | «Las 13 configuraciones convergen ($(3.0,\,0.5)$ está en las dos tablas).» | — |
| J3 | 2645–2646 | «el espectro no se archiva por barrido, así que no hay intervalo…» | 24 → 4 | «(pruebas del Material suplementario).» | — |
| J4 | 2648–2681 | «**El cruce, medido contra su presupuesto.** Ninguna fila de las dos tablas…» | 586 → 361 | abajo | `sources/cruce-medido-contra-el-presupuesto-2026-09-18.md` 51–136 |
| J5 | 2557–2558 | «El *Lewin-former* (código en Material suplementario) entrena» | 7 → 21 | «El *Lewin-former*, la teoría de campo de Lewin escrita como dos atenciones que se leen mutuamente (código en Material suplementario), entrena» | **agrega** una raíz |

**Total: 2.627 → 1.204 palabras en los pasajes tocados, 1.423 menos.** El tramo pasa de
**20.119 a 18.696** (−7,1 %). La cuenta está en el script de la sesión; cada fila se verificó como
subcadena del texto de hoy antes de contarla.

### Reescrituras enteras

**B1** (1361–1362):

> **Cuatro umbrales, una frontera.** La diagonal de $45°$ ($\gamma = 1$, escalar), el círculo unidad
> ($|\lambda| = 1$, operador lineal), $\Lambda = 0$ (flujo no lineal) y $\kappa_0=0$ (reglas, abajo)
> son la misma frontera entre contraerse y expandirse, a cuatro escalas.

**B4** (1444–1450):

> **El mismo hueco, al nivel del esfuerzo.** $\gamma=u'(v)$ (Definición 3) es escalar porque $v$ y
> $u$ lo son (§3.1). Con esfuerzo y reacción vectoriales, $D\vec u(\vec v)$ es una matriz Jacobiana,
> no necesariamente cuadrada, y vale la sustitución por valores singulares de arriba. El caso
> cuadrado, $\dim\vec v=\dim\vec u=n$, es una instancia de este principio:

**C3** (final de la Observación 3, 1581–1586):

> el término de selección de la ecuación de Price (Price, 1970) en un instante fijo. La identidad
> vale para cualquier $w_i\ge0$ con $\sum w_i=1$, no sólo *softmax*, y no dice nada de $\gamma$. La
> versión diacrónica es la Observación 4.

**F4** (1980–1992):

> El eslogan exacto es **«predecir exige correr»**, nunca «verificar exige correr»: verificar un
> resultado dado puede ser mucho más barato que recomputarlo. Son **cuatro límites distintos** a lo
> que se sabe sin intervenir, emparentados con la medición por perturbación (§3.2) por la moraleja y
> no por el remedio.
>
> - **Identificabilidad** (Observación 2, Proposición 2): a esfuerzo constante no se lee la
>   pendiente; se remedia variando $v$.
> - **Falta de atajo** (Wolfram; un principio, no un teorema): dentro de lo decidible, se remedia
>   simulando.
> - **Indecidibilidad** (Hechos 3–4): no hay remedio general, ni sondeando ni simulando.
> - **Ningún test certifica** (Wolfram, 2026, *Towards a Theory of Bugs*): un programa puede
>   coincidir con su especificación en toda entrada probada y fallar en la siguiente, como ninguna
>   medición a esfuerzo constante certifica $\gamma<1$. Es la falta de atajo, leída sobre programas.
>
> La afirmación central del trabajo, que la libertad se mide y no se siente, recibe aquí su respaldo
> y su límite: sentir no alcanza nunca, medir exige intervenir, y en el caso universal ni intervenir
> alcanza. La misma afirmación, un piso más arriba en el juego de reglas, es el Apéndice K.11.

**F5** (2047):

> **Censo.** En LifeGPT (Berkovich y Buehler, 2025) la atención no es la construcción de la
> Proposición 1 (una cabeza, claves de configuración) sino recolecciones casi duras. Veinte lecturas
> —17 cabezas de 96, tres con dos desplazamientos— ponen más de $0.4$ de su masa en un único
> desplazamiento de entrada. Diecinueve caen en el vecindario de Moore y lo cubren entero; la mejor
> de cada celda pone entre $0.66$ y $0.99$ en una sola posición. La restante cae en $(2,-1)$, fuera
> del vecindario, y anularla no cuesta nada (exactitud $1.00$). Pesan igual un vecino vivo que uno
> muerto: leen posición, no estado. La regla totalística vive en los MLP, repartida y redundante:

Antes de aplicar F5, el autor decide qué rango es el correcto: 0,66–0,99 (la mejor por celda) o
0,85–0,99 (las mejores en total). Hoy el párrafo da los dos sin decir que miden cosas distintas.

**I1** (2419–2426):

> **Reina Roja (hipótesis de la).** En *A través del espejo* (Lewis Carroll), la Reina le dice a
> Alicia que hace falta correr todo lo posible para quedarse en el mismo lugar; Van Valen (1973)
> tomó la imagen para la coevolución. El paper la usa para dos regímenes que comparten sólo el
> nombre: $\gamma>1$ (§3.1, la brecha cierra más lento o se abre) y el régimen rotacional del juego
> de reglas (Definición 9, autovalores complejos). Ninguno implica el otro (Proposición 8,
> Apéndice K.8).

**I2** (2463–2471):

> **Opponent shaping / LOLA / *consensus optimization* / *Symplectic Gradient Adjustment*.**
> Algoritmos que estabilizan el ajuste por gradiente en juegos que ciclan. LOLA (Foerster et al.,
> 2018) incluye el término que el gradiente miope omite: cómo el propio cambio mueve al otro
> jugador. *Consensus optimization* (Mescheder et al., 2017) suma el gradiente de
> $\tfrac12\Vert\text{campo}\Vert^2$, y SGA (Balduzzi et al., 2018) un término construido desde la
> parte antisimétrica. Candidatas de cura para la Reina Roja rotacional, Apéndices H.1 y H.3.

**J4** (2648–2681, dos párrafos que pasan a ser tres):

> **El cruce, medido contra su presupuesto.** Ninguna fila tiene tasa $=0$, y el término de
> desalineación ($E$ tira de $P$ con ganancia $\eta\mu_{\mathrm{cult}}$) es $O(\eta\mu_{\mathrm{cult}})$,
> unas $10^2$ veces el residuo de la fila más cercana. Un acuerdo dentro de un presupuesto así no es
> evidencia, así que los dos cruces, el predicho ($g\lambda_{\mathrm{cult}}=\mu_{\mathrm{cult}}$) y el
> medido ($\lambda_0=1$), se bisecan por separado: 18 cruces y 595 corridas sobre
> $\mu_{\mathrm{cult}}\in[0.1,2.2]$, tres semillas, los dos ejes y dos variantes del instrumento. En la
> de registro el punto fijo es una variedad casi conservada; en la otra, $\mu_{\mathrm{cult}}$ disuelve
> también la cultura transversal y el punto fijo queda aislado.
>
> El desplazamiento entre los cruces escala como $\mu_{\mathrm{cult}}^{0.96}$: la forma
> $O(\eta\mu_{\mathrm{cult}})$ es la correcta. Gasta una fracción constante del presupuesto,
> $2.06\times10^{-4}$ con $\pm4\,\%$ en las 18 configuraciones (peor desplazamiento
> $2.31\times10^{-5}$ en unidades de multiplicador, contra un presupuesto de hasta $0.11$). El signo
> es sistemático: la frontera medida pide un poco **más** transmisión que la forma cerrada. Las dos
> variantes coinciden a menos del $1.7\,\%$, y la conversión a primer orden del residuo reproduce el
> valor biseccionado a menos del $4.2\,\%$. De dónde sale la constante queda abierto: no es que el
> cruce transcrítico apague el acoplamiento, porque la cultura adoptada en el cruce vale
> $1.4$–$4.2\times10^{-2}$.
>
> El autovalor se elige por **autovector**: el modo que lleva la cultura a lo largo de la dirección
> de identidad de $P$. La regla del instrumento, el autovalor más cercano al predicho, cede la
> selección al cúmulo conservado en una ventana de $2\times10^{-4}$ alrededor del cruce, y ahí lee un
> desplazamiento de exactamente cero. La selección por autovector es continua a través del cruce y
> no apunta a ninguna predicción (solapamiento $0.70$–$0.73$, contra a lo sumo $0.06$ del segundo
> modo). Sobre las 13 filas impresas elige el mismo autovalor que la otra regla, a
> $8.2\times10^{-7}$, y la ventana no toca la tabla: su fila más cercana está a $76\times$ su borde.
> En el instrumento de registro el modo de transmisión y la variedad conservada coinciden en el
> cruce, a $2\times10^{-9}$: el cruce lo localizan las dos variantes y lo certifica sólo la que
> disuelve la variedad. Protocolo completo en Material suplementario.

Lo que sale de J4 sin otra frase en el paper: «un rango de 22×» (se deduce de [0.1, 2.2]), el
solapamiento 0,52–0,96 de las 13 filas y el borde 5,2×10⁻⁶. Los tres están en
`sources/cruce-medido-contra-el-presupuesto-2026-09-18.md` (líneas 126–136).

### Avisos para quien aplique

- E3 y H2 dejan sin cita a Schelling (1960), Luft e Ingham (1955) y Rumsfeld (2002). Hay que
  borrarlos de la bibliografía en el mismo cambio, o `tests/test_paper_references.py` falla.
- B3 deja la frase «Tasa $=0$, $R_0=1$ y $|\lambda|=1$ son tres lecturas de un cruce» sin casa. Es
  buena: propongo moverla a la puerta de J (2551–2555), +17 palabras, no contadas arriba.
- Ningún corte toca un enunciado numerado, una hipótesis ni un alcance sin otro hogar verificado
  con grep (columna derecha).

---

## 4. Peso

| | Hoy | Después | Secciones |
|---|---|---|---|
| Tesis (las dos libertades, medidas) | 9.166 | 8.341 | B, C, D, G (salvo G.11), F.5, J |
| Segundo hilo (reglas que sobreviven al suavizar) | 5.115 | 4.771 | E, F (salvo F.5), F.6, G.11 |
| Ninguno | 5.838 | 5.584 | A (aparato), H (propuestas), I (glosario) |
| **Total** | **20.119** | **18.696** | |

La tesis pesa el 46 % del tramo y el segundo hilo el 25 %. Un 29 % no sirve a ninguno: es aparato
o propuesta. Los cortes recaen sobre todo en la tesis (825 palabras). No es que la tesis sobre: es
donde más texto habla de sí mismo (B.4, F.5, J). H e I son el peso muerto más grande, pero un
glosario y una lista de puentes se recortan entrada por entrada, no de un golpe. Dejo esa decisión
al autor: H podría ir entero al Material suplementario, salvo H.1, que prueba algo.

---

## 5. Las tres propuestas que más esencia devuelven por palabra cambiada

1. **J5 (+14 palabras).** Devuelve a Lewin a la única medición del paper. Hoy el *Lewin-former* se
   mide sin que una frase diga qué tiene de Lewin, y Lewin sólo aparece en la tabla de símbolos. Es la raíz
   «Lewin hecho preciso», puesta donde se mide.
2. **B1 (−12 palabras).** «Cuatro umbrales, una frontera» dice la imagen de Sín 377–383, ahora con κ₀,
   en el título mismo. Hoy el título la anuncia con un puntero entre rayas.
3. **F4 (−90 palabras).** La raíz «la libertad se mide, no se siente» deja de estar al final de una
   pared de 280 palabras. Cierra una lista de cuatro límites paralelos, como pide el cierre de campo
   de §XXIII.

El corte más grande es J4 (−225), y el que repara un error es C1 (−40): quita una frase que
contradice a la anterior.

---

**Cobertura.** Leí enteros: el brief, los tres textos de origen (`af11d5a` sesión y borrador,
`ae06e4f` síntesis), `manuscript/paper.md` 1–98 y 1248–2695 en orden, y STYLE_GUIDE §IX-bis y
§XXIII. Del cuerpo leí sólo los pasajes que usé como «otro hogar»: 195, 205–215, 547, 562–563,
738–752, 893–920 y 3045–3058. De `sources/` leí por grep las líneas citadas de tres archivos. No
leí el resto del cuerpo, K–O, los volúmenes ni las notas de los otros tramos.
