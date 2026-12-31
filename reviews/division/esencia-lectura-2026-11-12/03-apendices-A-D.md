# Tramo 03: Apéndices A–D (`manuscript/paper.md` 1423–1942)

**Cobertura.** Leí enteras, en orden y con Read, las líneas 1423–1942 de `manuscript/paper.md`. Leí
enteros el origen (`git show af11d5a:manuscript/paper.md`), el README de este relevo y las líneas
1–128 del paper. Como contexto, por grep, vi las líneas 850–876 (§4.4, la vida como secuencia) y
1292–1296 (§6.1). Conté las palabras con Python (`split()` sobre las líneas unidas).

**Medidas.** El tramo tiene 7.928 palabras: 3,5 veces el origen entero (2.255). A tiene 1.984
(símbolos 1.474, términos 406), B 3.102 (B.4 sola 565), C 2.122 y D 720. En el tramo, «barrera»,
«Zenón», «dejar de empujar» y «cambiar el juego» aparecen 0 veces; «Apéndice» aparece 81.

## 1. Señal

- **Medir (raíz 3), en B.** El Principio de medición por perturbación (1647–1662) dice en forma
  general la frase del origen: «no se infiere por introspección, se mide perturbando». La parte (a),
  «No identificable en reposo» (1649), es la raíz. La Proposición 5 (1675–1697) es el test de dos
  niveles en vectores. No se corta.
- **Medir, en C.** En 1764–1767, la respuesta como covarianza «sin perturbar deliberadamente el
  insumo, la sensibilidad no se revela». Es la raíz, un piso más abajo.
- **Respuesta (raíz 2), en B.** La tabla de 1517–1521 y el párrafo de 1530–1536: $\gamma=1$,
  $|\lambda|=1$ y $\Lambda=0$ son una sola frontera. Es la tricotomía del origen hecha general.
- **Lewin (raíz 1), en A.** La fila 1435 ($p,E$ con *life space*, $B=f(P,E)$) y la 1440 (valencia).
  Son las dos únicas filas que nombran el vocabulario de Lewin.
- **La libertad medida contra la literatura, en C.** En 1867–1876, contar opciones (Pattanaik y Xu)
  es el límite $T\to\infty$, y una opción añadida vale su peso por su distancia. Sostiene «la
  libertad se mide» frente a la tradición estática.
- **Seguir jugando (raíz 4), en D.** La línea 1905, «Seguir jugando» (Carse, 1986), y la 1920–1923:
  un estado absorbente tiene $\mathfrak{E}=0$. La 1893–1903 dice algo útil: $H(w)$ no separa vida de
  muerte.

## 2. Texto sobre el texto

| Líneas | Palabras | Qué dice | ¿Único hogar? |
|---|---|---|---|
| 1425–1431 | 98 | «Esta tabla es el diccionario del paper», cómo usarla | no |
| 1497 | 84 | «Este apéndice explica qué reemplaza al autovalor…», en negrita | no: 1499–1503 lo repite |
| 1499–1503 | 75 | «Este apéndice responde qué lo reemplaza…» | no: repite 1497 |
| 1561–1563 | 44 | «No es un resultado nuevo… se nombra aquí para que…» | no |
| 1589–1591 | ~35 | «tener el precio escrito en las dos monedas es lo que un marco… puede ofrecer» | no: es autoelogio |
| 1699–1702 | 64 | qué partes del Principio están mecanizadas | no: es el oficio del Apéndice O |
| 1707–1709 | ~35 | «no resultados de este paper; se nombran aquí para que…» | no |
| 1714–1723 | 134 | qué columnas son identidad y cuáles diccionario | en parte: la salvedad sobre la codificación predictiva vale, el resto no |
| 1888–1893 | 72 | dónde está la lectura (§4.4) y «dos precisiones más… igual de no vinculantes» | no |
| 1936–1940 | ~60 | «Es una propuesta de lectura, no un resultado…» | sí, es el alcance de $\mathfrak{E}$; queda en una frase |

## 3. Punteros que no ganan su lugar

- **1444, fila $\varphi$.** Hay siete punteros en una celda (Prop. 24, Obs. 11, K.13, Prop. 23(v),
  Props. 1 y 21, Def. 6). Es una fila de colisiones, y ahí se justifica. Pero se puede partir en dos
  filas: $\varphi$ log-partición y $\varphi$ regla.
- **1497.** Cuatro punteros en una sola frase de 84 palabras.
- **1557.** Un paréntesis con dos punteros (Obs. 11, K.3) dentro de un aparte con raya.
- **1641–1645.** Una raya que remite a F.5 sólo para decir que F.5 no es esto.
- **1785–1789.** Cinco punteros (Obs. 7, Teorema 1, K.13, Obs. 8, Apéndice O) para decir que el
  ejemplo del denoiser cae donde falla la estabilidad rápida.
- **1822–1834 (Observación 4).** Seis punteros. Es un resultado y se queda, pero la frase de
  1828–1831, sobre qué da la Obs. 5 y qué da la Prop. 1, es una glosa de procedencia.

## 4. Repetición (afirmación, con sus hipótesis)

- **«$H(w)$ mide cuán enfocada está la conducta, no si el estado se sostiene».** Sin hipótesis.
  Aparece en 1851, en 1857 y en 1899, casi con las mismas palabras. En D es el argumento; en C sobra.
- **Contar opciones es el límite $T\to\infty$ de $e^{H(w)}$**, para la Definición 1 a $R$ regiones.
  Está en 1867–1876 (C) y de nuevo en 1927–1936 (D), con la objeción de Sen. §6.1 (1292–1296) cita la
  misma literatura.
- **Las dos rutas de Friston (percepción reescribe $W_q,W_k$; acción cambia regiones) no coinciden
  con numerador y denominador.** Está en A 1439, en C 1878–1883 y en la tabla de rutas de §4. La
  hipótesis es que $\alpha$ vive en las dos mitades.
- **Con *weight decay* $\mu$, $J\mapsto J+\mu I$ y $\kappa_0\mapsto\kappa_0+\mu$, exacto sólo en un
  estacionario que sigue siéndolo (el origen).** Está en B 1565–1583. Lo mismo, más o menos, en
  K.4 (≈3615) y en §4.5 (922, $J=\mu I$). Conviene que el tramo 06 lo confirme.
- **El *weight decay* repara la acotación casi segura sobre $\mu>\Vert p\Vert R_E/T$, con reglas
  factorizadas.** B 1585–1587. Hogar: K.4.
- **La tasa de la brecha de §4.6 coincide con un autovalor a $3\times10^{-5}$, con un gasto de
  $2\times10^{-4}$, constante sobre $22\times$ en $\mu_{\mathrm{cult}}$.** B.4 1602. Hogar: Apéndice J.
  Es la instancia *softmax* con alineación de diseño.
- **El denoiser $V_\pm=\pm1$ es la instancia donde la estabilidad rápida es falsa ($F'(0)=1+\eta/T$).**
  C 1782–1789. Hogar: Observación 7.
- **$W_v$ no se mueve: fijo a escala rápida y $\nabla_{W_v}\mathcal F=0$ sin *weight decay*.** C
  1821–1823. Ya está en 238 y 256 del cuerpo, y en la Obs. 5.
- **$\lambda'$ y el $\lambda$ de la Definición 5 son espectros distintos.** A 1449. Probablemente
  también en §2.2; a confirmar por el tramo 01.

## 5. Frases que no ganan su lugar

- **1497.** Una frase de 84 palabras, en negrita, con dos apartes con raya.
- **1555–1557.** Más de 40 palabras dentro de una raya: «el mismo tipo de cota… nunca gratis».
- **1596 y 1602.** 1602 es un solo párrafo de 388 palabras. Lleva más de seis glosas con raya y los
  números medidos del Apéndice J. Supera tres veces el tope de 120.
- **1629–1633.** Historia de la reactividad («~40 años anterior… tres campos, el mismo autovalor»).
  Es erudición; no restringe nada.
- **1719–1723.** La glosa sobre Parr, Pezzulo y Friston, 2025, termina en «un vínculo grueso,
  propuesto por terceros». Califica sin restringir.
- **1795–1798.** El $\delta$ de Chen «no es este mismo $T$» y queda fuera. Es una exclusión de algo
  que nadie afirmó.
- **1862–1865.** «es evidencia externa… de que el filo del *softmax* es real, no sólo metáfora».
  Se defiende de una objeción que nadie hizo.
- **1908, 1920.** «Una lectura más afilada», «más afilado que "seguir jugando"». Califica la raíz
  como roma frente a una propuesta que, según 1936, «no es un resultado».

## 6. Peso

| Parte | Palabras | Tesis | Segundo hilo | Ninguno |
|---|---|---|---|---|
| A símbolos | 1.474 | ~250 (filas $p,E$; $\alpha$; $s,u,v$; $\gamma$; $\mathcal L$; $\lambda$; $\lambda',\mu'$) | ~900 (K, L, M, Clifford) | ~300 (filas duplicadas y notas largas) |
| A términos | 406 | 0 | 406 | — |
| B | 3.102 | ~1.300 (umbrales, Principio, Prop. 5, sustitutos de $\lambda$) | ~1.100 (cuarto umbral, *weight decay*, B.4 medida) | ~450 (introducciones, autoelogio, historia) |
| C | 2.122 | ~600 (respuesta como covarianza, cardinalidad, KL) | ~900 (tabla, Price, Obs. 3–4) | ~600 (denoiser, Gini, «de pasada», Zhai, Friston repetido) |
| D | 720 | ~350 | 0 | ~150 (introducción, discusión de Sen repetida) |

La tabla de **términos propios** (1480–1492) tiene once filas. Las once son maquinaria del segundo
hilo y del Apéndice K: capa lenta, rama saciada, acotación casi segura, hoja conservada, regla nula.
Ninguna es un término de la tesis. Faltan libertad-de-meta, libertad-de-continuación, barrera
dinámica, Zenón, cinta y Reina Roja, y seguir jugando. El glosario de un trabajo sobre la libertad
no define las dos libertades como término.

Dentro de los símbolos, el bloque Clifford (1467–1475) tiene nueve filas. Cinco de ellas (1471–1475)
repiten las desambiguaciones de 1467–1468. $B_{\text{Lewin}}$ (1473) vuelve a decir que la $B$ de
Lewin no es un símbolo del aparato, y eso ya está en 1468.

**Juicio por entrada de A.** Ganan su lugar las filas que evitan una colisión real: $\varphi$, $V$,
$H$, $u$, $s$, $\rho$, $\mu$ y $\mu'$, $J$. También las del vocabulario de la tesis ($p,E$; $\alpha$;
$\gamma$; $\mathcal L$; $\lambda$; $\langle s\rangle$). No lo ganan las filas de símbolos locales,
declarados en su único sitio: $r_S,r_A$ (1462, sólo K.13), $\alpha_{\text{fast}}$, $\omega$ y
$\kappa_0$ (1465–1466, sólo K.7 y K.9), y $B_{\text{val}}$ … $\mathrm{Cl}(m,0)$ (1471–1475). $\kappa_0$
es la excepción: lo usa B. Se queda en una fila corta.

## 7. Lo que falta

- **D no lleva su imagen: la delega.** El título es «Vida como secuencia», pero la imagen
  (nacimiento, muerte, «no ganar sino seguir jugando») vive en §4.4 (852–858). D la nombra por
  puntero (1888–1892). El 67 % de D (482 de 720 palabras) es la nota del empoderamiento. Encima, esa
  nota reescribe la raíz como «no sólo sobrevivir» (1905) y se proclama «más afilada». El origen
  dice «no es ganar sino seguir jugando». La raíz no se opone a ganar contra sobrevivir: se opone a
  ganar.
- **La barrera dinámica.** El origen dice que $\gamma>1$ «es una barrera dinámica: no está en el
  espacio vital». B es el apéndice de los umbrales y no la nombra nunca; tampoco A la define.
- **«Conviene dejar de empujar y cambiar el juego».** Está ausente del Principio de medición (B),
  que es su lugar formal. La parte (a) dice que no se ve en reposo, pero no qué se hace al saberlo.
- **Patrón es persona (raíz 6).** El glosario no tiene la fila: tablero $=E$, patrón $=p$. $T\to0$
  aparece sólo como «regla dura».
- **Identidad y cultura (raíz 5).** Están en A (1449–1450), pero sólo como desambiguación de dos
  pares de símbolos, sin la lectura (socialización y liderazgo).

## 8. Propuestas de corte

Las palabras ahorradas se cuentan sobre el rango citado. Los destinos marcados «→ K.4», «→ J», etc.
deben verificar que ya hay hogar antes de cortar.

| # | Líneas | Hoy → después | Qué sale y a dónde va |
|---|---|---|---|
| 1 | 1425–1431 | 98 → 25 | Queda una frase: «Un símbolo, un significado; nombres propios de otras literaturas en el Apéndice I». |
| 2 | 1471–1475 | 116 → 0 | Las filas $B_{\text{val}}$, $B_{\text{game}}$, $B_{\text{Lewin}}$, $\mathrm{Cl}(d,0)$, $\mathrm{Cl}(m,0)$ salen. La desambiguación queda en 1467–1468, más una nota en 1467 con los dos $\mathrm{Cl}$. |
| 3 | 1465–1466 | 59 → 0 | $\alpha_{\text{fast}}$ y $\omega$ quedan en K.9, donde se declaran. Una fila corta de $\kappa_0$ (~15) vuelve a 1455. Cuenta neta: 59 sale y ~15 entra, es decir 44 netas; uso 59 en el total bruto. |
| 4 | 1462 | 55 → 0 | $r_S,r_A$ quedan en K.13. |
| 5 | 1439 | 73 → 25 | Se va la nota de Friston; vive en §4 y en C. |
| 6 | 1449 | 73 → 20 | Queda «no es el $\lambda$ de la Definición 5»; el espectro de la auto-destilación vive en K.4, Obs. 18. |
| 7 | 1444 | 82 → 40 | Se parte en dos filas sin los siete punteros. |
| 8 | 1497 + 1499–1503 | 159 → 40 | Una sola apertura, sin negrita. |
| 9 | 1561–1563 | 44 → 0 | Sale. |
| 10 | 1565–1583 | 263 → 40 | El precio de $\kappa_0$ va a K.4 (≈3615), si no está ya; queda una frase con el resultado. |
| 11 | 1585–1591 | 109 → 30 | Queda «el mismo término hace dos trabajos»; sale el autoelogio. |
| 12 | 1602 | 388 → 150 | Los números medidos van al Apéndice J, la mecanización al Apéndice O; quedan la restricción falsable y el desacople alineación–cruce, en dos párrafos. |
| 13 | 1629–1633 | 58 → 15 | Queda «la abscisa numérica (Dahlquist, 1958)». |
| 14 | 1641–1645 | 67 → 15 | Sale la raya sobre F.5. |
| 15 | 1699–1702 | 64 → 0 | Va al Apéndice O. |
| 16 | 1707–1709 | 44 → 10 | Sale «no resultados de este paper; se nombran aquí para que…». |
| 17 | 1714–1723 | 134 → 50 | Queda la salvedad: dos columnas son identidad, una es diccionario. |
| 18 | 1770–1798 | 350 → 40 | El denoiser de difusión va a `sources/`. Queda una frase: «es la conducta con dos regiones, $T=t$; Ramsauer et al. 2020». |
| 19 | 1837–1844 | 72 → 0 | La identidad de Gini va a H.8, donde vive la métrica $c(a,b)$. |
| 20 | 1846–1848 | 30 → 0 | Sale «Nota, de pasada». |
| 21 | 1857–1865 | 121 → 30 | Sale la frase repetida de 1857 (queda en D 1899); Zhai et al. queda en una frase. |
| 22 | 1878–1883 | 80 → 0 | Repite A 1439 y §4. |
| 23 | 1888–1893 | 72 → 30 | La apertura de D pasa a decir la imagen, con las palabras del origen, en vez de señalar a §4.4. |
| 24 | 1927–1936 | 147 → 37 | La discusión de Pattanaik, Xu y Sen ya está en C 1867–1876; queda «el descuento de $\mathfrak E$ es de controlabilidad». |

**Total de los cortes: 2.161 palabras** (A 446, B 896, C 667, D 152). El tramo pasa de 7.928 a unas
5.770 palabras. Contra eso, propongo añadir unas 80 palabras: en «Términos propios», filas para
las dos libertades, la barrera dinámica, Zenón, cinta y Reina Roja, y patrón $=$ persona.

**Una reescritura sin ahorro, la más importante del tramo.** En la nota de D (1905–1910),
cambiar «no sólo sobrevivir» y «una lectura más afilada» por la raíz dicha primero: «el fin no es
ganar sino seguir jugando». El empoderamiento queda como una lectura de qué es seguir jugando, no
como su corrección. Ahí no se ahorran palabras: lo que se ordena es el peso.

## Aplicado (2026-11-13)

Copia previa: `paper-before-03.md` (scratchpad de la sesión). Palabras medidas con Python
(`split()`) sobre A–D antes y después: A 2.159 → 1.994, B 3.102 → 2.699, C 2.122 → 1.826,
D 720 → 597; **987 palabras menos**, todas dentro del tramo. Guardas de APLICAR.md (144) en verde
tras cada lote. La auditoría de pérdida dio 38 trozos: todos reformulados, duplicados, redundantes
con destino o una afirmación falsa (el n.º 15); ninguna pérdida real.

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| 1 apertura de A | aplicar | instrucciones de uso; queda «un símbolo, un significado» y el puntero al Apéndice I | ≈60 |
| 2 filas Clifford | aplicar, fundidas en una fila | §L (Definición 10) y Apéndice M remiten a A para distinguir $\mathrm{Cl}(d,0)$, $\mathrm{Cl}(m,0)$, $B_{\text{val}}$, $B_{\text{game}}$, $B_{\text{Lewin}}$: la distinción se queda, en una fila | ≈45 |
| 3 $\alpha_{\text{fast}}$, $\omega$, $\kappa_0$ | rechazar | $\alpha_{\text{fast}}$ aparece 97 veces y $\kappa_0$ 35, en §4.5, B, K y O; no son de un solo sitio, y la fila separa $\kappa_0$ de $\kappa$ | 0 |
| 4 $r_S,r_A$ | rechazar | se usan en el cuadro de §5, K.13, K.14 y Apéndice O; la fila separa $r_A$ de $A$ | 0 |
| 5 nota de Friston en $S/C$ | aplicar | queda el puntero a la tabla de rutas de §4, su hogar | ≈30 |
| 6 nota de $\lambda'$ | aplicar | el espectro vive en la Observación 18, que dice también que no es el $\lambda$ de la Definición 5 | ≈45 |
| 7 fila $\varphi$ | aplicar, partida en dos filas | log-partición / regla del autómata; se fueron los punteros a usos, no a definiciones (los pide la guarda de citas hacia adelante) | ≈15 |
| 8 apertura de B | aplicar | dos aperturas en una, sin negrita; la restricción hiperbólica de $\Lambda$ y el «necesario, no suficiente» siguen en la tabla y en el cuarto umbral | ≈90 |
| 9 «no es un resultado nuevo» | aplicar | autodescripción; también «nunca gratis, ni aquí ni allá» | ≈45 |
| 10 precio de $\kappa_0$ | aplicar en parte | B es su hogar (el cuadro de predicciones de §5 cita «Apéndice B»; K.4 no lo enuncia): se queda entero, sin la pregunta retórica | ≈25 |
| 11 dos trabajos del *weight decay* | aplicar | sale el autoelogio; el umbral $\mu>\Vert p\Vert R_E/T$ vive en K.4 | ≈40 |
| 12 B.4, párrafo de 388 | aplicar | tres párrafos; las cifras ($3\times10^{-5}$, $0{,}3\,\%$, $2\times10^{-4}$, $22\times$) ya están en el Apéndice J, al que se remite; quedan la restricción, las unidades, el desacople, la mecanización y el cruce | ≈90 |
| 13 historia de la reactividad | aplicar en parte | Dahlquist lo cita K («lo que el Apéndice B llama reactividad») y Asllani y Carletti sólo se cita aquí: las dos citas quedan, sale la erudición | ≈20 |
| 14 raya sobre F.5 | aplicar | la distinción con F.5 ya la dice §3.2 | ≈35 |
| 15 qué está mecanizado | aplicar | además **falso**: decía «(a) queda sin mecanizar» y el Apéndice O marca (a) ⊢ | ≈45 |
| 16 «no resultados de este paper» | aplicar | autodescripción | ≈20 |
| 17 salvedad de C | aplicar | queda identidad / diccionario y la cita de Parr, Pezzulo y Friston (única) | ≈30 |
| 18 denoiser | **rechazar como estaba**; recortar | la Observación 7 (K) lo usa como la instancia donde la estabilidad rápida es falsa; sale sólo su repetición de Obs. 7/8, del Apéndice O y del Teorema 1, y la exclusión del $\delta$ de Chen, que nadie afirmó | ≈100 |
| 19 identidad de Gini → H.8 | rechazar | único hogar, verificada en Coq, y la usa la fluctuación-disipación de C | 0 |
| 20 «Nota, de pasada» | aplicar | sin usos | ≈40 |
| 21 $H(w)$ repetida y Zhai | aplicar | la frase queda en D; Zhai et al. en dos frases, cita intacta | ≈60 |
| 22 rutas de Friston en C | aplicar | repite §4 (tabla de rutas y su párrafo, con la Observación 17) | ≈65 |
| 23 apertura de D | aplicar | dice la imagen primero (nacimiento, muerte, seguir jugando); life2vec y su precisión viven en §4.4 | ≈45 |
| 24 Pattanaik, Xu y Sen en D | aplicar en parte | el descuento de controlabilidad y la cota $\mathfrak E\le\ln\vert\mathcal A\vert$ sólo viven aquí (los citan L.3 y la red de E): quedan; sale la repetición | ≈40 |
| 25 reescritura de la nota de D | aplicar | la raíz va primero y el empoderamiento es «una lectura de qué es» seguir jugando; salen «no sólo sobrevivir» y «más afilado»; la Observación 13 no se toca | (en 23–24) |

Recuento: 18 aplicadas, 4 en parte, 3 rechazadas, 0 movidas, 0 diferidas. Queda abierto, fuera
del tramo: §2.1 dice «el Apéndice C da la correspondencia completa con las dos rutas»; tras el
corte 22, eso lo da la columna de codificación predictiva de la tabla de C, y la discusión de las
rutas vive en §4.
