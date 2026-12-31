# 00 — El cuerpo contra el origen entero (resumen, §1–§7)

Lector: la sesión principal, 2026-11-25. Líneas de `manuscript/paper.md` de ese día.

## Cobertura

Leídos enteros, en orden: la sesión del 07-02 (888 palabras), el primer borrador del 07-02 (2.255), la
síntesis del 07-03 (5.628) y el cuerpo de hoy, líneas 1–1247 (15.529 palabras). Medido por script: el
peso por sección y las 51 ideas de `ORIGIN_IDEAS`, cada coincidencia leída en su contexto.

## 1. Lo que el origen dice y el cuerpo perdió o enterró

**H1. La juntura del borrador se volvió teorema, y el cuerpo la presenta de espaldas.** El 07-02, §4
abría «Las dos partes se juntan aquí»: el arrastre del entorno en respuesta al esfuerzo *es* la curva de
reacción. Hoy §3.1 (345–351, 113 palabras) abre diciendo lo contrario: $\gamma$ y $b$ son «ejes
independientes por no especificación». Después admite «dos puentes formales». Uno de ellos, la
Observación 25, ya prueba la juntura en todo juego monótono: la pendiente de la reacción es a lo sumo
$1/m_G$, y es igual syss la rotación anula un modo lento. Es el resultado que une el campo de §2 con la
persecución de §3, y vive en §4.4, después de la Observación 22. La independencia por no especificación
es verdad sin el juego monótono, y ya tiene hogar en la Observación 14 (Apéndice M.3).

**H2. La puerta cita la ligadura del instrumento, no la general.** El resumen (27) dice «con paso chico,
más libertad-de-meta va con más margen». Eso es la Observación 24, en un instrumento. La Observación 25
dice lo mismo para todo juego monótono: $\gamma_{\max}(1-|\lambda|_{\text{lenta}})\le\eta$, con igualdad
cuando la rotación no toca el modo lento. La raíz `respuesta` gana una ley general en la puerta con una
frase cambiada.

**H3. Tres ideas de la sesión faltan, y la guarda dice que están.** Son detecciones falsas, la misma
clase que `three-findings-were-detector-artifacts`:

| Idea | Patrón | Lo que encuentra | Lo que dice el origen |
|---|---|---|---|
| S1 varias cabezas = sistemas de tensión | `cabezas\|multi-?head` | «sus 96 cabezas» de LifeGPT (1008, 2047) | hambre, ambición, afiliación parcelan el campo |
| S2 capas = diferenciación del espacio vital | `diferenciaci[oó]n` | «diferenciación automática» (K.6) y «la diferenciación no lineal del par» | capas sucesivas diferencian el espacio vital |
| S3 máscaras = barreras | `m[aá]scara` | «enmascarado de tokens» de *life2vec* (796) | barreras duras como máscaras aprendidas |

Ninguna de las tres está en el paper. La barrera del cuerpo es $w_i\to0$ (143), que es la del borrador.
La máscara de la sesión es otra cosa: una barrera **dura**, donde el *softmax* no llega nunca.

**H4. Seis ideas de la síntesis del 07-03 no están en el registro.** Ninguna pasada leyó el 07-03 entero.

| Idea del 07-03 | Dónde estaba | Hoy |
|---|---|---|
| E1 el entorno como el inconsciente, que también quiere y responde | §3 | ausente en todo el paper |
| E2 el entorno maximiza sus propias transiciones: **por eso** la meta se mueve | §3 | ausente; el cuerpo dice que el entorno reacciona, no por qué |
| E3 la persona autovector: su identidad es un modo del entorno | §6 | conservada (4.1, 547) |
| E4 la irreducibilidad de Wolfram es la no-introspección, un respaldo independiente | §7, el clímax | enterrada: sólo F.5; el cuerpo no la nombra |
| E5 *insight* del lado de $S$, *tipping point* del lado de $C$ (Granovetter) | Ap. C | ausente |
| E6 la entropía no es la complejidad: «más entropía no es más libre» | Ap. C | sólo en apéndices |

E2 es la que más importa. Es la razón de la raíz `respuesta`: la meta se mueve porque el otro juega su
propio juego. Hoy §3.1 dice «cuando la meta es el otro jugador» y no dice qué juega el otro. La
Proposición 25(i) ya lo tiene en la capa rápida: con encuentro recíproco, los dos bajan una misma
log-partición, el potencial ordinal del par.

**H5. El cañón de *gliders* perdió su lectura en el cuerpo.** El 07-03 lo leía como juego infinito, que
posterga ⟨/s⟩. El cuerpo lo nombra una sola vez, para decir que no ilustra la explosión (511). La lectura
del 07-03 sobrevive en F.3 (1935). Es la única imagen de «seguir jugando» que el Juego de la Vida da, y la
puerta la necesita más que el apéndice.

**H6. «Cambiar el juego» está dicho como consejo y demostrado lejos.** El resumen y §3.2 lo aconsejan
(18, 469). La Proposición 24 lo hace teorema: aprender qué consulta saca o mete al jugador en el cono
disipativo (K, 3146). Ninguna frase del cuerpo ata el consejo al teorema.

**H7. El ciclo de Lewin tiene dos tercios y el cuerpo dice cuál falta.** §4.6 (906–911) da el
recongelar: el juego lento se congela en el equilibrio rápido. Dice que el mover «no está descrito». La
pieza que falta es un teorema, no una frase. Dentro del cono disipativo el estado rápido converge
geométricamente, así que lo que las reglas derivan antes de congelarse es finito y está acotado por el
transitorio. Es el ítem 34 del plan, y es alcanzable con lo que ya está mecanizado.

**H8. El cierre abre con el segundo hilo.** §7 (1235–1241, 96 palabras) empieza por las reglas de
autómata y la indecidibilidad. Después viene la línea del origen. El 07-02 cerraba en una sola frase. Es el
ítem 30 del plan, propuesto desde el 11-07 y todavía sin aplicar.

## 2. Grasa, frase por frase

Las palabras se contaron con Python sobre los rangos de líneas citados.

| Línea | Hoy (≤15 palabras) | Clase | Palabras hoy → después | Adónde va |
|---|---|---|---|---|
| 101 | «Ancla intuitiva. Esta sección hace preciso el "campo" de Lewin» | texto sobre el texto | 84 → 45 | queda la fórmula; sale «Esta sección hace preciso» |
| 112–114 | «Las definiciones siguientes muestran que ese eslogan, formalizado, *es* la conducta» | texto sobre el texto | 37 → 22 | lo dice la Observación 1 |
| 131–138 | «La dimensión de comparación $d$ … son independientes» | glosa dentro de una definición | 117 → 30 | una cláusula: $d$ libre, $d_v=d_p$ para que la actualización esté definida; el resto, a G.1 |
| 174–183 | «Nótese qué alcanza ese argumento y qué no» | calificación | 146 → 90 | el contenido queda; sale la frase de anuncio |
| 185–222 | cuatro párrafos en negrita: bits y átomos, dueños, rutas, $S$ no recalculado | lecturas apiladas | 539 → 220 | las rutas (212–216) repiten la tabla de §4; «El Apéndice C no trae las rutas» es texto sobre el texto |
| 242–251 | «es el $F$ sobre el que se enuncian la Definición 7, la hipótesis…» | punteros | 143 → 80 | los hogares los da el Apéndice A |
| 253–260 | «El Apéndice M propone una capa adicional, no demostrada» | puntero a una propuesta | 127 → 70 | M se anuncia en §1 |
| 295–311 | «Qué es nuevo acá y qué no» y LifeGPT | literatura en el cuerpo | 224 → 140 | Gilpin y Yang et al. a §6.1; LifeGPT queda en una frase con su número |
| 313–322 | la simetría de roles necesidad/condición | delimitación real, larga | 135 → 70 | el contenido queda entero, en la mitad de las palabras |
| 340 | «Ancla intuitiva» de §3 | repite la Definición 4 | 64 → 40 | — |
| 345–351 | «ejes independientes por no especificación … Hay dos puentes formales» | inversión de la juntura (H1) | 113 → 50 | reescrita, abajo |
| 363–367 | «Esto es coherente con el carácter local y relativo de toda la medida» | calificación | 63 → 45 | §5 ya lo dice |
| 379–381 | Besicovitch, «comparte con ella la igualdad de velocidades, no el modelo» | literatura repetida | 39 → 0 | queda en §6.2 (1140) |
| 397–408 | «Por qué el umbral $\gamma=1$ significa algo» | demostración en prosa | 197 → 100 | el contraejemplo de signo ya está mecanizado (Apéndice O) |
| 410–419 | «Que puedan discrepar es el contenido del marco, no una salvedad sobre él» | texto sobre el texto | 142 → 70 | el Corolario 1 da la tricotomía |
| 430–434 | «Reaparece cada vez que el marco mide una sensibilidad» | texto sobre el texto | 72 → 45 | — |
| 471–485 | «Tres complementos operativos» | anuncio | 170 → 140 | sale el anuncio; Berlin y Carter quedan |
| 487–506 | Prescripción algorítmica | heurística con cuatro calificaciones | 287 → 120 | el contraejemplo del lazo queda; «Heurística operativa, no algoritmo con garantías» sale, porque lo dice «prescripción» |
| 511 | «Ancla intuitiva» de §4: *glider*, cañón, explosión | negaciones | 213 → 90 | queda el factor y el filo; el cañón vuelve a su lectura del 07-03 (H5) |
| 513–539 | las rutas: dos párrafos, una tabla y dos párrafos | lectura que se anuncia como lectura dos veces | 392 → 180 | la celda de percepción, de 60 palabras, a una línea; «La lectura orienta, no deriva» sale, porque el rótulo de lectura ya lo dice |
| 588–598 | «No es una asimetría entre las cantidades sino entre sus protocolos» | repetición dentro del párrafo | 145 → 90 | — |
| 604–627 | Proposición 3(ii), el caso excluido $ac=1$ | demostración dentro del enunciado | 320 → 230 | el rango de $I-M$ a G.6 |
| 644–657 | «Dicho en una línea» y «la discrepancia que el marco existe para hacer medible» | repetición, texto sobre el texto | 186 → 110 | — |
| 697 | «Límites de la Proposición 4, declarados. Tres, y los tres importan.» | anuncio | 11 → 4 | «Límites de la Proposición 4.» |
| 769–784 | la Observación 25 lleva la medición dentro del enunciado | medición en un enunciado | 260 → 200 | las 24 instancias y el $1{,}004$ a la prosa de después |
| 794–798 | *life2vec*, «No muestra más» | literatura con descargo | 75 → 30 | el descargo, al Apéndice D |
| 1137 ss. | §6.2, «Identificaciones señaladas, no desarrolladas»: cinco precedentes | paralelos de nombre | unas 560 → 250 | quedan los dos con resultado ($S_J$ y NFL, Dirac-GAN); Theocharis, $R_0$ y Wolfram en una frase cada uno |
| 955–1031 | §5, las tablas de apuestas | restatean hipótesis de K.13 | 1.876 → unas 1.100 | ítem 49, que quedó a medias: una fila por apuesta, con el resultado citado por id |

Total propuesto en el cuerpo: unas **2.300 palabras**, el 15 %. Ningún corte toca un enunciado, una
hipótesis ni un alcance sin otro hogar. Los hogares están en la columna de la derecha.

## 3. Reescrituras propuestas

**§3.1, apertura (H1), 113 → unas 60 palabras.**

> Cuando la meta se mueve y responde, el problema es una persecución, y quien la mueve es el otro
> jugador, que juega su propio juego. En un juego de campo monótono el arrastre del equilibrio ante un
> empujón **es** la curva de reacción, con pendiente a lo sumo $1/m_G$ (Observación 25). Fuera de ese
> caso nada liga la curva a las matrices de lectura (Observación 14), y el modelo de esta sección es
> escalar.

**Resumen, «Qué es nuevo» (H2): una frase cambia.** Hoy: «con paso chico, más libertad-de-meta va con
más margen para seguir siendo uno mismo». Propuesta: «en todo juego monótono, la pendiente de la reacción
por el margen de continuación no pasa del paso, $\gamma(1-|\lambda|)\le\eta$, y la igualdad la rompe sólo
la rotación». Más corto y más general. Pide verificar que la Observación 24 no pierda su único lugar en la
puerta: su contenido propio, la degeneración, ya lo lleva la Observación 23 en la frase anterior.

**§7 (H8), 154 → unas 90 palabras.** La línea del origen primero; el segundo hilo en dos frases después,
o antes de ella en una. Decisión del autor (ítem 30).

## 4. Peso

| Parte del cuerpo | Palabras | % |
|---|---|---|
| núcleo (§2–§4 sin el segundo hilo) | unas 8.950 | 57,7 |
| segundo hilo | unas 1.580 | 10,2 |
| alcance (§5) | 1.876 | 10,8 |
| puerta (resumen y §1) | 1.127 | 7,3 |
| autodescripción | unas 1.100 | 7,1 |
| trabajo relacionado | unas 1.090 | 7,0 |

El núcleo sirve a la tesis. Lo que no sirve a ninguna, y es el candidato más fuerte a salir: los
anuncios, las calificaciones y los precedentes de nombre de §6.2.

## 5. Las tres propuestas que más esencia devuelven por palabra cambiada

1. **H1 y H2, juntas**: la juntura del 07-02 vuelve a la entrada de §3 y a la puerta como teorema.
   Unas 60 palabras cambiadas, y el lector ve en la primera página que las dos libertades están atadas
   por una ley general.
2. **H3 y H4 en la guarda**: arreglar los tres patrones falsos y agregar E1, E2, E4 y E5 a `ORIGIN_IDEAS`.
   Cada idea se restituye o sale con su razón en `ORIGIN_IDEAS_REMOVED`. Es lo único que impide que la
   próxima pasada vuelva a no ver lo que el 07-03 decía.
3. **H7**: el teorema del mover, que completa el ciclo de Lewin donde el cuerpo ya dice que falta.
