# La esencia, leída entera (2026-11-12)

El autor: «do it again, but read all, persist the finding, learning and plan». La segunda vuelta
(`esencia-ruido-2026-11-12.md`) midió por script y leyó sólo la puerta. Esta lee todo.

## Cobertura

- **Leído entero, en orden:** las 7.841 líneas de `manuscript/paper.md`, en once tramos consecutivos,
  y los nueve volúmenes, en dos tramos y en orden. Cada lector leyó también el primer borrador entero,
  el resumen y §1. Las notas de cada tramo, con sus líneas, están en `esencia-lectura-2026-11-12/`,
  `01`–`13`; el método y el resumen de lectura están en su `README.md`.
- **Verificado a mano por la síntesis, contra el texto:** cada hallazgo marcado «(verificado)». Los
  demás son de un lector y llevan su número de tramo.
- **No verificado:** las propuestas de corte una por una. Sus totales son cotas superiores: dos lectores
  proponen cortar la misma afirmación en sitios distintos, y una de las copias tiene que quedar.

## 1. Lo que la lectura entera encontró y la medida no

La medida de la segunda vuelta vio el **peso**: cuánto ocupa cada hilo y cuánto ruido hay. La lectura
encontró un tercer nivel. **Las raíces están nombradas, pero casi nunca trabajadas.** Una raíz está
trabajada cuando un resultado la usa. Hoy la mayoría aparece como palabra o imagen, y el resultado que
la sostiene vive en otro lugar, sin nombrarla.

| Raíz | Dónde se nombra | Dónde está trabajada, sin nombrarla | Tramo |
|---|---|---|---|
| `lewin` | el resumen (una vez) | K.4: «la agencia es una propiedad del acoplamiento y no del agente» (3881) | 01, 06 |
| `respuesta` | §1, §3 | Prop. 25: reciprocidad ⇒ una energía libre, «el entorno es un segundo jugador» como teorema | 08 |
| `medir` | §3.2, volumen 1 | K.21–K.22 (dos niveles, un piso arriba); la ventana medida de LifeGPT | 09, 13 |
| `seguir-jugando` | §4.4, a 3.477 palabras de abrir §4 | Obs. 13 y su tabla: el estado absorbente contra «certeza sin muerte» (6743–6785) | 02, 09 |
| `identidad-cultura` | §1, §4.6, volumen 3 | K.4: «aprender rápido o una identidad floja, pero no las dos» (3543, 3566); Prop. 22, «temperatura crítica de una identidad compartida» | 06, 08 |
| `patron-persona` | §1 (el *glider*) | en ninguna parte: ningún resultado pregunta si un *glider* sobrevive a una perturbación | 01, 02, 04 |
| `cierre` | resumen, §7 | — | 02 |

**Lo que cambia:** el plan devolvió las palabras de las raíces; lo que falta es que los resultados que
ya las sostienen las nombren, y que la puerta los cite.

## 2. Hallazgos de esencia

**E1. La puerta abre con Lewin y cierra con autómatas.** (verificado) El resumen empieza en Lewin. §7
dice la línea de cierre del origen, «saberlo exige perturbarse y mirar la respuesta», y le agrega «y
para reglas universales ni eso alcanza en general» (Culik y Yu). Después viene un párrafo entero que
termina en «explicar reglas». El origen terminaba en la libertad. «Qué es nuevo» no dice «libert»
ninguna vez (verificado), y §1 no nombra a Lewin (verificado).

**E2. El teorema que une las dos libertades no tiene enunciado.** (verificado) La ligadura
$\gamma R_0^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, «más libertad-de-meta va con más margen de
continuación», está mecanizada (`MonotoneForcesGradientTied.v`). Vive en dos lugares: el ítem 10 de
los problemas abiertos (línea 7376) y su fila del Apéndice O (7506). En el Apéndice J,
«La libertad-de-meta sola es degenerada» (3035–3047, ⊢) muestra que un campo muerto y uno dominado
dan la misma libertad-de-meta, y que sólo $R_0$ los separa. Juntas son la razón de que haya **dos**
libertades, y ninguna es un resultado numerado (tramos 05, 10).

**E3. El *glider* tiene dos lecturas y ningún trabajo.** §1 (95) lo hace «la imagen de la segunda
libertad». §2.3, §3 y el Apéndice F lo llaman «locomoción pura» (131, 383, 2256). §4 abre con la vida
quieta y el oscilador, y gasta 37 palabras en descartar el cañón de *gliders*. Ningún resultado
pregunta lo que la imagen promete: si el patrón vuelve después de un empujón (tramos 01, 02, 04).

**E4. La identidad del origen y la de hoy son objetos distintos, y nada los conecta.** En el origen, la
rigidez de la persona (identidad) y la del entorno (norma) deciden socialización o liderazgo. Hoy
deciden dos tasas, transmisión y disolución (§4.6, Apéndice J), que §4.6 y el volumen 3 dicen que **no**
son la rigidez. El volumen 3 presenta la rigidez en §2 (223 palabras) y no la usa. La pieza que falta
es cómo dependen las tasas de la identidad y de la norma. Parte ya está en K.4 y en la Prop. 22, sin
ensamblar (tramos 05, 06, 08, 12).

**E5. «Se mide» se promete donde todavía no se mide.** (verificado) K.11 se titula «La Reina Roja
tampoco se siente: se mide por protocolo», y su texto dice que el estimador $\widehat B_A$ «no está
construido» y que el protocolo está «sin ejecutar». Sobre $F$ el árbol de decisión devuelve siempre
«degenerado» (tramo 07). Ninguno de los once problemas abiertos es sobre la raíz `medir`: cuándo dejar
de empujar, el control dual, el test secuencial (tramo 10).

**E6. La estabilidad rápida no dice por qué importa.** K.13, 10.767 palabras, es la sección más larga
del paper, y nunca dice para qué sirve a la tesis: sin equilibrio del entorno no hay curva de
reacción, y sin curva no hay $\gamma$. «La no-introspección de §3, otra vez» (5630) es su única línea de
raíz (tramo 08).

**E7. La serie pierde a la persona en una frase.** (verificado) El volumen 7: «$b$ es la
**lectura**; el volumen 6 la llamó conducta, porque allí movía a una persona». Después, «persona»
aparece 0 veces en el volumen 8 y 1 en el 9. Los volúmenes 8 y 9 no tienen ninguna frase que los
ate a la tesis. Los volúmenes 4 y 5 nunca dicen que el perseguidor y el evasor son la persona y el
entorno (tramos 12, 13).

**E8. El volumen 1 no termina en su propia línea.** El cierre del origen, «saberlo exige perturbarse y
mirar la respuesta», es el tema del volumen 1. El volumen 1 termina en su alcance y su tabla. La línea
aparece una vez en la serie, en el volumen 2, sin su segunda mitad (tramo 12).

**Hipótesis, no hallazgo: el ciclo de Lewin en el juego de las reglas.** En el instrumento de $R_0$ la
norma no tiene contenido, así que no puede recongelar. En el juego lento, la regla sí lo tiene. K.1
prueba que el juego de reglas se congela en todo equilibrio con $W_v$ inyectiva. K.4 muestra que un
jugador sale del cono disipativo aprendiendo lo que consulta (3750–3752). Leído así: descongelar es
salir del cono, mover es el juego lento, recongelar es el congelamiento en el equilibrio. Hay que
probarlo contra los enunciados antes de escribirlo (essence-finder §5b); la primera lectura del ciclo,
el 2026-11-07, no se sostuvo (tramo 06).

## 3. Defectos que se arreglan sin decidir nada

Cada uno es un error, no una elección:

| Defecto | Dónde | Tramo |
|---|---|---|
| El Apéndice A remite a la «Introducción» para $B=f(P,E)$, dos veces, y la Introducción no lo dice (verificado) | 1468, 1473 | 01 |
| El título de K.11 promete una medición sin estimador (verificado) | 4827 | 07 |
| Dos hechos ⊢ viven sólo en los problemas abiertos, ítems 7 y 10 (verificado; guarda nueva) | 7376, 7506 | 10 |
| El *glider* se lee de dos maneras incompatibles | 95, 131, 383, 2256 | 01, 04 |
| El único hogar de los números «30 de 30» de la Prop. 23(vi) es una celda del Apéndice O | 7512 | 11 |
| El Apéndice J nombra un archivo de pruebas en la prosa (STYLE_GUIDE §VIII) | 3120 | 05 |
| El Apéndice O promete «una línea» por fila; la mediana es 82 palabras y la del Teorema 1, 707 | 7468 | 11 |
| El glosario «Términos propios» no tiene ninguna fila de la tesis: ni las dos libertades, ni la barrera dinámica, ni Zenón, cinta y Reina Roja | 1480–1492 | 03 |

## 4. La repetición entre tramos

Afirmaciones enunciadas tres o más veces, cada una con sus sitios en las notas:

| Afirmación | Veces | Tramos |
|---|---|---|
| El operador de ruido con claves en el cubo; las lineales sobreviven, las factorizadas fallan | 4 (resumen, §1, §6.1, §7) | 01, 02 |
| Conway como el límite $T\to0$ | 5 en el tramo 01 | 01 |
| Las cuatro obstrucciones del juego lento y su reparación por $\overline W$ | 3 en el cuerpo (§4.5, §6.1, §6.2), más K.1 y K.4 | 02, 06 |
| El juego de reglas se congela con $W_v$ inyectiva | 4 | 06 |
| «Multiestabilidad: falla la unicidad, no la convergencia» | 6 | 08 |
| «7 de 24» | 7 | 08 |
| «144 de 144» | 5 | 06 |
| La instancia del Teorema 1(i) por aritmética de intervalos | 5 | 07 |
| Las dos Reinas Rojas, «la misma partición leída a dos escalas» | 4 en K.8 | 07 |
| Espacio finito ⇒ eventualmente periódico | 6 | 04 |
| La acotación casi segura es hipótesis salvo sobre el umbral de *weight decay* | 4 en 30 líneas de K.14 | 09 |
| «No es una tercera libertad» | 2 (§1, §4.5) | 01, 02 |

**Lo que cambia:** cada fila es una afirmación que puede perder su hipótesis en una copia. Al cortar,
queda una sola, en su resultado.

## 5. Lo que no sirve a ningún hilo

Los lectores separaron lo que sirve a la tesis, lo que sirve al segundo hilo y lo que no sirve a
ninguno. Lo de ninguno es lo primero que sale:
- §6.2, los párrafos de RSI, DPO y Wolfram (813 palabras), que se llaman a sí mismos «paralelismo de
  nombre, no resultado» (02);
- el Apéndice M entero (2.096), que dice que ningún resultado lo necesita y cuyo grado 2 «se anula
  siempre» en la codificación del propio paper (10);
- las entradas de puro paralelismo del Apéndice H (H.2, H.3, H.5, Johari), que ya tienen hogar en
  `sources/`. H.1, H.6 y H.7 traen lemas demostrados y no son propuestas (05);
- el pasaje del denoiser de difusión en C (350) (03);
- unas 2.000 palabras de K.4: resúmenes de estado, comentarios sobre el razonamiento, historia del
  proceso (06);
- 767 palabras de E–G: la nota de la escalera de memoria «de vocabulario», Teuscher y Zhang, el cuarto
  ancla, el recuento de marcas (04);
- K.12 casi entero, que resume lo que vive en otro lugar (07).

## 6. Las cuentas

| Tramo | Palabras | Cortes propuestos | % |
|---|---|---|---|
| 01 resumen–§3 | 6.965 | 1.738 (+90 de raíces) | 25 |
| 02 §4–§7 | 10.455 | 2.299 | 22 |
| 03 A–D | 7.928 | 2.161 (+80 de glosario) | 27 |
| 04 E–G | 8.027 | 1.753 | 22 |
| 05 H, I, J, K | 7.955 | 2.820 | 35 |
| 06 K.4–K.5 | 11.740 | ≈ 2.000 | 17 |
| 07 K.6–K.12 | 10.559 | 1.688 | 16 |
| 08 K.13 | 10.767 | ≈ 1.760 | 16 |
| 09 K.14–L | 11.738 | 1.654 | 14 |
| 10 M, N | 5.750 | 4.389 | 76 |
| 11 O, referencias | 14.846 | 1.339 | 9 |
| **paper** | **106.730** | **≈ 23.600** | **22** |
| 12 volúmenes 1–5 | 10.784 | 896 (+85) | 8 |
| 13 volúmenes 6–9 | 8.296 | 1.240 | 15 |

Ninguna propuesta corta un enunciado, una demostración o una hipótesis sin otro hogar, salvo la de sacar
el Apéndice M, que se llevaría sus resultados numerados (Definición 11, Proposiciones 19–20,
Observaciones 14–15, Corolario 5) a una nota de investigación: decisión del autor. Las 188
referencias están citadas; ninguna sobra (11).

**Lo que cambia:** el paper puede perder una quinta parte sin perder un resultado. Lo que más devuelve por
palabra está en tres lugares: la puerta y §6, los Apéndices H y M, y el ruido de K.

## 7. Lo aprendido

- **Presencia, peso, trabajo.** Tres niveles, y cada vuelta vio uno. La primera devolvió la presencia
  (los marcadores). La segunda midió el peso (palabras por hilo, ruido). Sólo leer todo vio el
  trabajo: qué resultado usa cada raíz. Ese nivel no tiene detector, y por eso la lectura entera se
  repite en cada edición.
- **Los problemas abiertos y el registro guardan resultados.** La regla «un resumen nunca es el único
  hogar de un resultado» vale también para el Apéndice N y para el O. Dos hechos ⊢ vivían en la lista de
  problemas abiertos. Una guarda lo cuenta ahora: `PROVED_IN_OPEN_PROBLEMS_CEILING`.
- **Un puntero por nombre de sección no lo ve ninguna guarda.** «(Introducción)» apuntaba a un lugar
  que ya no tenía lo que se buscaba. Las guardas de referencias miran ids y números, no nombres.
- **El relevo paralelo funciona con un brief común.** Trece lectores sobre tramos consecutivos, con el
  mismo origen y las mismas ocho preguntas, encontraron las repeticiones entre tramos porque cada uno
  anotó cada afirmación con sus hipótesis. El brief es reutilizable:
  `esencia-lectura-2026-11-12/README.md`.
- **Quien encarga se equivoca sobre lo que no leyó.** El encargo del tramo 10 atribuía al Apéndice M
  resultados que son de L, C y K.4, y el lector lo corrigió leyendo. Los hallazgos que la síntesis no verificó llevan su
  tramo, no un «verificado».

## 8. El plan

Ítems 24–37 de `plan-esencia-2026-11-07.md`, tercera vuelta.
