# Tramo 02: la segunda libertad, el alcance, las contribuciones y el cierre

**Cobertura.** Leídas enteras, en orden, con Read: `manuscript/paper.md` líneas 1–128 (resumen y §1,
como contexto) y 571–1422 (§4, §5, §6, §7), más el borrador de origen entero
(`git show af11d5a:manuscript/paper.md`). Ninguna parte del tramo se leyó por grep. Los conteos de
palabras son de Python (`split()` sobre las líneas citadas), no a ojo.

**Pesos del tramo.** El tramo tiene 10.455 palabras; el origen entero tenía 2.255. §4 pesa 4.994 (intro
799, 4.1 718, 4.2 666, 4.3 627, 4.4 920, 4.5 676, 4.6 588). §5 pesa 1.686 y 5.1 223. §6.1 pesa 1.292,
§6.2 2.077 y §7 179. La palabra «Apéndice» aparece 114 veces en el tramo: una cada 92 palabras.
«Lewin» aparece 6 veces; «barrera dinámica», la imagen lewiniana del origen §4, no aparece.

## 1. Señal

- **573**, ancla de §4: «¿puede el jugador seguir siendo uno mismo mientras intenta cambiar el
  mundo?». Raíz seguir-jugando, con disolverse y explotar como los dos fines.
- **624–627**: absorbe (socialización), amplifica (liderazgo), preserva, «el cuasi-equilibrio
  estacionario de Lewin». Raíces identidad-cultura y lewin, en cuatro líneas.
- **637–639**: «la identidad no está dada: se defiende». La mejor frase de la raíz identidad en el tramo.
- **641–643 y 664–668**: medir la continuación es «perturbar una vez y esperar». Raíz medir, con su
  diferencia exacta frente a $\gamma$ (pendiente contra destino).
- **728–733**: «más ayuda» compra libertad-de-meta y cuesta continuación. Raíz respuesta, con la
  única consecuencia nueva que cruza las dos libertades.
- **852–858**: la vida como secuencia de $\langle s\rangle$ a $\langle/s\rangle$, «seguir jugando»,
  Carse. Raíz seguir-jugando en las palabras del 07-03.
- **880–882**: el juego lento es «la misma locomoción de Lewin, un piso arriba». Buena imagen.
- **975–981**: el ciclo descongelar → mover → recongelar leído sobre la Observación 21, con lo que el
  instrumento no representa. Raíces lewin e identidad-cultura; es el único lugar del cuerpo con el ciclo.
- **996–1002**: «La medida es local y relativa», casi literal del origen §5. Se conserva.
- **1116–1117**: la libertad-de-meta «está en el acoplamiento y no en el espacio vital». Es la barrera
  dinámica del origen, sin su nombre.
- **1293–1301**: la tradición estática (Berlin, Sen, Pattanaik y Xu): «género distinto, no un
  refinamiento». Sostiene la raíz respuesta frente a la literatura.
- **1410**: la frase de cierre del origen, ahora con «seguir jugando sin disolverse ni explotar».

## 2. Texto sobre el texto

| Línea | Palabras | Qué dice | ¿Único hogar? |
|---|---|---|---|
| 611–615 | 67 | mapa de las subsecciones de §4 | no: los títulos lo dicen |
| 661–662 | 17 | «Cada afirmación de este trabajo… dice en cuál de las dos lecturas está» | no |
| 721, 734–735 | 26 | «El corolario no corrige a la Definición 4»; «no una advertencia contra» | no |
| 831–835 | 69 | estado de mecanización de la alineación y punteros a §4.6, J, B.4 | no: Apéndice O |
| 872–874 | 37 | «Nada del cuerpo depende de esta lectura… está en el Apéndice D» | no |
| 941–944 | 45 | recuadro de estatus de §4.6 | parcial: «evidencia numérica» sí carga |
| 1017–1024 | 113 | qué es teorema, definición y apuesta; cómo se refuta cada clase | sí, para la tripartición: conservar 40 |
| 1087–1090 | 49 | dónde vive el desglose y cuántos problemas abiertos hay | no |
| 1100–1102 | 47 | qué es la contribución y dónde está cada marca | no: repite §1 y 1402 |
| 1356–1358 | 40 | «re-verificada mecánicamente en Coq WASM (WebAssembly…)» | no: Apéndice O |
| 1402–1405 | 40 | «Lo que este trabajo agrega es el ensamblaje» | no: repite 1100 |

## 3. Punteros que no ganan su lugar

- **606–609**: «tokens que se combinan… principio con nombre (Apéndice H.5); Wolfram/Conway… (F.3)».
  El contenido es sólo dos punteros; 51 palabras.
- **887–897**: un párrafo con nueve punteros (K.7, §6.1, K, Def. 9, Prop. 9, §5, K.10). Repite §1
  108–113.
- **916–936**: cada uno de los cuatro ítems termina en un puntero a K.1 o K.6; seis en total.
- **1038–1047**: cada fila de las tablas de §5 cita su apéndice dos veces (en «Afirmación» y en «Estado»).
- **1195–1212**, ítems 10–13 de §6.1: «Material de referencia» es una lista de apéndices, no de
  contribuciones.
- **670–673**: un paréntesis sobre *power iteration*, el método de la potencia y el teorema ergódico
  multiplicativo, 52 palabras, dentro de una frase ya larga.

## 4. Repetición

Cada línea: la afirmación, con sus hipótesis, y dónde se enuncia.

- **Juego lento no es tercera libertad, es aparato que hace medibles las dos**: §1 112–113; §4.5
  892–893.
- **Cuatro obstrucciones del juego lento sobre $F$** (congelamiento con $W_v$ inyectiva, hoja con $W_v$
  singular, silla con reglas factorizadas, dirección neutra a $d\ge2$): §4.5 916–931; §6.1 ítem 3
  1130–1143; §6.2 1261–1275. Tres veces.
- **Reparación por $\overline W=W_q^\top W_k$ con penalización cuadrática; instancia de la parte de
  estabilidad del Teorema 1 sobre $F$**: 933–936; 1141–1143; 1286–1289. Tres veces.
- **Única instancia trivial: regla nula con *weight decay*, donde la capa rápida es estable**: 1140–1141;
  1277–1279.
- **Claves de cubo, atención a temperatura $T$ = operador de ruido con $\rho=\tanh(1/(nT))$**: resumen
  29–31 y 40–41; §1 99–101; §6.1 1147–1148; §7 1413. Cuatro hogares, uno de ellos en el resumen dos veces.
- **Reglas lineales se recuperan a toda $T$; factorizadas con resto no balanceado ni constante fallan a
  $T$ alta en algún vecindario; general abierta**: resumen 33–36; §1 102–104; §6.1 1149–1152; §7
  1414–1417. Cuatro veces.
- **Autómata celular = atención a $T\to0$ con claves one-hot y reemplazo**: resumen 24–27; §1 93–95;
  §5 1062; §6.1 1157–1161; 1383.
- **Estabilidad rápida: abierta para *softmax* libre de dos jugadores; local donde las constantes de la
  bola están certificadas; falsa globalmente por ausencia, repulsor o multiestabilidad**: resumen 52–55;
  5.1 1075–1080; §5 1039; §6.1 ítem 7 1170–1172.
- **Prop. 24: un jugador, $W_q$ invertible, regiones admisibles, salvo borde semidefinido, decide el
  signo de la parte simétrica de $W_qW_v$**: resumen 46–50; 5.1 1082–1083.
- **Prop. 25: encuentro recíproco, copias congeladas, lazos disipativos ⇒ convergencia, sin unicidad**:
  5.1 1084; §5 1039; §6.2 1310–1312.
- **$\gamma=1$, $|\lambda|=1$, $\Lambda=0$ son una frontera (rama $\gamma\ge0$, fuera del filo
  $\rho\ne1$)**: 4.3 780–786; 4.4 837–847; 4.5 907–908 («cuarta lectura», $\kappa_0=0$); 834 («tres
  lecturas de un cruce»: tasa, $R_0$, $|\lambda|$). Dos tríadas distintas con el mismo nombre.
- **$R_0=1$ es una bifurcación transcrítica donde el estado sin cultura cede a una identidad**: 655–657;
  953–962; 965–973; 834; precedente epidemiológico 1330–1334.
- **Con $\gamma<0$ la ayuda oscila y con $\gamma<-1$ escapa (con $a=1$ y términos independientes)**:
  728–733; 1123–1124; 1181–1182.
- **$\Lambda$ es el objeto del régimen largo (Oseledets)**: 780–786; 1182–1183.
- **$|ac|<1$ es la condición de Theocharis**: 1180–1181; 1324–1329.
- **No identificabilidad de $\gamma$ a esfuerzo constante (Obs. 2)**: 1108–1111; 1362–1367; 1387–1388.
- **life2vec es un *encoder* enmascarado, no autoregresivo**: §1 116; 860–874; §6.1 1205–1207.
- **Qué añade el trabajo**: «cuantificar la libertad» 1100; «el ensamblaje» 1402–1405.

## 5. Frases que no ganan su lugar

- **573** (190 palabras en una línea): el aparte sobre el cañón de *gliders*, «crece en soporte, no en
  magnitud», 37 palabras, defiende una imagen que nadie propuso aquí.
- **583**, celda «Acoplamiento» de la fila Percepción: 37 palabras con dos glosas en aparte (memes,
  Nota de §2.2) dentro de una celda.
- **586–594**: 140 palabras para explicar la columna «En $S/C$»; la regla «no superponer los ejes»
  cierra un párrafo que los superpone.
- **721 y 734–735**: defensas contra una lectura que el texto no atribuye a nadie. Historia del proceso
  disfrazada de cautela.
- **1038, 1045, 1047**: celdas de tabla de 60 a 120 palabras, con hipótesis anidadas en rayas.
- **1257–1259**: «Ni el escalonamiento temporal ni la lectura rotacional son aportes de este trabajo»
  repite lo que la lista «Ya existía» acaba de decir.
- **1340–1358**: una frase de 170 palabras sobre auto-mejora recursiva, con cuatro apartes en raya.
- **1410**: el cierre añade la indecidibilidad de Culik y Yu (25 palabras). Desplaza el final del origen,
  «saberlo exige perturbarse y mirar la respuesta», que deja de ser lo último.

## 6. Peso

- **Tesis**: §4 intro 573; 4.1 entera; 4.2 721–735; 4.4 795–818 y 852–858; 4.6 975–981; §5 996–1010;
  §6.1 ítems 1–2; §6.2 1219–1227 y 1293–1301; §7 1410. Unas 2.600 palabras, un cuarto del tramo.
- **Segundo hilo** (juego lento, cubo, Clifford, autómatas): 4.5 entera; §5 filas de K.13, K.4, K.9 y
  LifeGPT; 5.1; §6.1 ítems 3–7 y 9; §6.2 1229–1291 y 1306–1329. Unas 4.500 palabras.
- **Ninguno**: 586–594 y 601–609 (la columna $S/C$ y los tokens que se combinan, que no sostienen ni
  la segunda libertad ni el juego lento); 860–874 (lo que life2vec no es); §6.1 ítems 10–13; §6.2
  auto-mejora recursiva 1335–1373, DPO 1374–1393 y Wolfram 1394–1400, que declaran ellos mismos
  «paralelismo de nombre, no resultado» (1303). Unas 1.750 palabras. Son los candidatos más fuertes.

## 7. Lo que falta

- **El *glider* no está en §4.** §1 95 lo promete: «la imagen de la segunda libertad». §4 abre (573) con
  la configuración quieta y el oscilador, y gasta 37 palabras en descartar el cañón. El patrón que se
  mueve sin dejar de ser él mismo es la raíz patrón-persona y la imagen exacta de «seguir siendo uno
  mismo mientras intenta cambiar el mundo». Debería ser la primera imagen de §4.
- **«Seguir jugando» llega tarde y en voz baja.** Aparece en 852, después de 3.477 palabras del tramo,
  bajo el rótulo «Una lectura, no una derivación», al final de la subsección de la asimetría. El origen
  07-03 lo hacía objetivo de cada jugador. Merece abrir §4, junto al ancla de 573.
- **La barrera dinámica.** El origen §4: $\beta>1$ «no está en el espacio vital… el campo cancela el
  esfuerzo sin ningún muro». El tramo la dice sin nombre (1116–1117) y en §6, no en la definición.
- **«Conviene dejar de empujar y cambiar el juego»** no aparece en el tramo. §5 y §7 hablan de medir,
  no de qué hacer con la medida.
- **Lewin en §6.1.** Ninguna de las trece contribuciones nombra a Lewin; sólo el ítem 1 dice «espacio
  vital». La raíz lewin vive en una viñeta de §6.2 (1219), entre doce.
- **El cierre termina en el segundo hilo.** La última frase de §7 (1417–1418) es «pasa de explicar la
  libertad a explicar reglas». La última palabra del paper es «reglas», no la libertad. El origen
  terminaba en «perturbarse y mirar la respuesta».
- **«Por el campo» frente a «por su entorno».** §7 1410 dice «campo»; el resumen 9 dice «entorno». Una
  de las dos.

## 8. Propuestas de corte

| # | Líneas | Hoy → después | A dónde va lo que sale |
|---|---|---|---|
| 1 | 611–615, mapa de §4 | 67 → 0 | nada; los títulos lo dicen |
| 2 | 661–662 | 17 → 0 | nada |
| 3 | 721, 734–735, defensas de la Def. 4 | 26 → 0 | nada |
| 4 | 606–609, tokens que se combinan | 51 → 0 | Apéndice H.5, que ya lo tiene |
| 5 | 586–594, columna $S/C$ | 140 → 40 | una frase: $W_v$ es lo único sólo de $S$ y la percepción no lo mueve; el resto a K.4 |
| 6 | 573, aparte del cañón | 37 → 20 | el cañón a F.3; en su lugar, el *glider* (añade unas 20) |
| 7 | 670–673, paréntesis de la potencia | 52 → 15 | Apéndice B |
| 8 | 831–835, estado de la alineación | 69 → 0 | Apéndice O y B.4 |
| 9 | 837–850, tercer umbral $\Lambda$ | 179 → 50 | ya está en 4.3 780–786; el detalle a B |
| 10 | 860–874, life2vec | 175 → 50 | la precisión BERT/enmascarado al Apéndice D |
| 11 | 887–897, punteros de 4.5 | 138 → 50 | §1 108–113 ya lo dice |
| 12 | 941–944, recuadro de estatus | 45 → 15 | conservar «evidencia numérica, no teorema» |
| 13 | 1064–1070, cómo medir las filas sin medir | 103 → 0 | Apéndice N, con las prescripciones |
| 14 | 1087–1090 | 49 → 15 | conservar el número de problemas abiertos |
| 15 | 1145–1155, ítem 4 de §6.1 | 141 → 110 | quitar la primera frase, que repite el resumen; conservar la atribución a Weinberger y Shayevitz |
| 16 | 1195–1212, ítems 10–13 | 160 → 0 | la cita de Cook y Culik y Yu ya está en §6.2 1233–1235; life2vec en 4.4 |
| 17 | 1248–1291, delta frente a Ratliff, Fiez, Mazumdar, Borkar | 441 → 60 | las cuatro obstrucciones ya viven en 4.5; la lista «Ya existía» se queda; el resto a K.6 |
| 18 | 1335–1373, auto-mejora recursiva | 506 → 100 | Apéndice H; en §6.2 una frase con el Teorema 1 como criterio de convergencia |
| 19 | 1374–1393, DPO | 219 → 0 | Apéndice H; el propio texto dice que ninguna definición lo modela |
| 20 | 1394–1400, Wolfram 2026 | 88 → 0 | Apéndice E.1, junto al Lema 1 |
| 21 | 1402–1405, «el ensamblaje» | 40 → 0 | 1100 ya lo dice |
| 22 | 1410, Culik y Yu en el cierre | 25 → 0 | §6.2 1235 ya lo cita; el cierre vuelve a terminar en «mirar la respuesta» |
| 23 | 1412–1418, segundo párrafo de §7 | 96 → 40 | una frase que nombre el segundo hilo; la lista de familias ya está en el resumen, §1 y §6.1 |

**Total**: salen 2.299 palabras (2.864 → 565 en las filas; las 20 del *glider* ya están en la fila 6).
El tramo bajaría de 10.455 a unas 8.156, un 22 %. Ninguna fila borra una hipótesis ni un
enunciado sin otro hogar: cada una apunta al hogar que ya existe.

**Orden sugerido**: primero 6 y 22 (las dos imágenes del origen, el *glider* y el final), luego 17–20
(el mayor peso que no sirve a ninguno de los dos hilos), y al final los recortes finos de §4.

## Aplicado (2026-11-13)

Copia previa: `paper-before-02.md` (scratchpad de la sesión). Tramo §4–§7: 10.393 → 9.362 palabras
(−1.031, medido con `split()` entre «## 4.» y «## Apéndice A.»). Guardas del lote: 144 pasan.

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| 1, mapa de §4 | aplicar | los títulos lo dicen; seis punteros | −67 |
| 2, «Cada afirmación… en cuál de las dos lecturas» | aplicar | texto sobre el texto, sin usos | −17 |
| 3, defensas de la Def. 4 junto al Corolario 1 | aplicar | defienden contra una lectura que nadie atribuye | −26 |
| 4, tokens que se combinan | aplicar | dos punteros; el principio vive en el Apéndice H.5 | −51 |
| 5, columna $S/C$ | aplicar (125 → 37) | queda una frase: $\alpha$ en las dos mitades, $W_v$ el único parámetro sólo de $S$ y la percepción no lo mueve (Obs. 5). El contraste enrutamiento/valor sigue en el párrafo del paso; el *weight decay* que achica $W_v$ está en §2.2 | −88 |
| 6, aparte del cañón | ya aplicado (2026-11-12) | §4 abre con el *glider* | 0 |
| 7, paréntesis de la potencia | aplicar (43 → 23) | Oseledets está en §4.3; el teorema ergódico multiplicativo, en los Apéndices A e I | −20 |
| 8, estado de la alineación en §4.4 | aplicar | el 2×2 ⊢ y el general ∅ están en la fila de Apéndice O; el cruce medido, en §4.6 y B.4 | −69 |
| 9, tercer umbral $\Lambda$ | aplicar (≈150 → 64) | el filo y la variedad central ya están en §4.3, límites 1–2; queda la frontera a tres escalas, la rama $\gamma\ge0$, la Observación 22 y la Figura 2 | −88 |
| 10, life2vec | aplicar (175 → 70) | tres descargos que se repetían. Queda la única precisión (encoder enmascarado, no autoregresivo; mortalidad como tarea posterior), que no tenía otro hogar: el Apéndice D no la tiene. Savcisens sigue citado | −105 |
| 11, punteros de §4.5 | ya aplicado (2026-11-12) | | 0 |
| 12, recuadro de estatus de §4.6 | rechazar | §4.6 queda entera por decisión del 2026-11-12; sí se cortó el cierre «Detalle completo… Apéndice J», que repetía el recuadro | −7 |
| 13, filas sin medir de §5 | rechazar | el Apéndice N no tiene esas prescripciones (dónde medir, un jugador frente a dos escalas): §5 es su único hogar | 0 |
| 14, cierre de §5.1 | aplicar (49 → 22) | conserva el número de problemas abiertos (marcador de conteo intacto) y el ítem 1 del Apéndice N | −27 |
| 15, ítem 4 de §6.1 | aplicar (103 → 75) | sale la fórmula de $\rho$ (resumen, §1, Prop. 21), el conteo de 3 bits (L.4) y la justificación; quedan O'Donnell y la atribución a Weinberger y Shayevitz | −28 |
| 16, ítems 10–13 de §6.1 | ya aplicado (2026-11-12) | | 0 |
| 17, delta frente a Ratliff, Fiez, Mazumdar, Borkar | aplicar (441 → 102) | las cuatro obstrucciones viven en §4.5 (nombradas otra vez, como pide `obstruction_count`); la lista «Ya existía» repetía la viñeta de arriba; «Lo que se añade» repetía §6.1 ítems 3, 7 y 9. Queda la regla nula como única instancia (condición de signos en K.6) y por qué el Teorema 1 se enuncia sobre el flujo. Todas las citas conservan su frase | −339 |
| 3 (tarea), ítem 3 de §6.1, «Lo que se añade» | aplicar (90 → 37) | repetía la reparación de §4.5; la instancia trivial y su condición quedan en §6.2 y K.6 | −53 |
| 18–19, RSI y DPO | ya aplicado (2026-11-12) | | 0 |
| 20, Wolfram 2026 a E.1 | diferir | fuera del tramo: el Apéndice E.1 no tiene la cita, y moverla no es necesario para ningún corte de aquí | 0 |
| 21, «el ensamblaje» | aplicar | repite la apertura de §6.1; la clasificación del Apéndice E salió de las contribuciones con los ítems 10–13 | −40 |
| 22–23, cierre de §7 | ya aplicado (2026-11-12) | §7 termina en la frase del origen; no se toca | 0 |

Auditoría de pérdida por oraciones contra la copia: 52 fragmentos, todos reformulados, duplicados o
redundantes con destino (§2.2, §4.3, §4.5, K.4, K.6, B.4, Apéndice O, H.5). Ninguna pérdida real.

Medidas de `essence_check` después: autodescripción 7,7 % (techo 7,9), frase media 31,5 (32,3),
frases largas 22,3 % (23,6), punteros 12,5 por mil (13,6), meta 2,6 por mil (3,3). Los techos de ruido
pueden bajar; no se tocaron porque `tests/` está fuera del tramo.
