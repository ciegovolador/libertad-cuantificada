# Tramo 02: Apéndice K, primera parte (líneas 2696–4000)

Lector del relevo de la octava pasada. Leí el brief, los tres textos del origen enteros y el tramo
entero, en orden. Para contexto leí el resumen y §1 (1–98), §4.5–4.6 (802–954) y STYLE_GUIDE §IX-bis
y §XXIII. Todos los conteos están hechos con Python (`str.split`, sin anclas `<!-- id -->`).

El tramo tiene **18.678 palabras**: la introducción de K (1.336), K.4 (6.460), K.1 (1.466), K.2
(1.179), K.3 (968), K.5 (488), K.6 (3.760), K.7 (496), K.8 (1.522) y K.9 hasta la línea 4000
(1.003). K.4 sola pesa un tercio del tramo.

---

## 1. Ideas del origen en el tramo

Siglas de fuente: **S** = la sesión (`af11d5a:sources/lewin-former-session.md`), **B** = el primer
borrador (`af11d5a:manuscript/paper.md`), **Σ** = la síntesis del 07-03 (`ae06e4f:manuscript/paper.md`).
Las líneas son las de cada archivo en su commit.

| Idea del origen | Dónde | Forma hoy en el tramo |
|---|---|---|
| Doble auto-destilación con teacher EMA | S 64–78 | **Fortalecida.** La Observación 18 (2833–2849) da el espectro exacto $\{1,1-(\lambda'+\beta)\}$ del bloque $(p,p')$. |
| «λ alto = rigidez; λ bajo = fluidez/disociación» | S 69 | **Fortalecida, y enterrada.** Con $\lambda'=0$ ninguna temperatura alcanza la vía *small-gain* (2973–2982). La imagen «aprender rápido o identidad floja, no las dos» vive sólo en 2997–2999. |
| La identidad no está dada: se defiende, y λ′ «no es un hecho espectral» | Σ 245–251 | **Invertida en la mitad, conservada en la otra.** La Observación 18 dice «$\lambda'$ **sí** es un hecho espectral». La defensa sobrevive como la desigualdad $\eta\cdot$sensibilidad $<\lambda'$ (2978). |
| Objetivo de la persona $\|b-g(p)\|^2$, «reducir tensión» | S 59 | **Enterrada.** El paper cambió ese objetivo por $-\ln Z$, y $-\ln Z$ congela el juego (K.1). El arreglo que nombra, «un error de predicción completo» (2815, 3147, 3227), es el objetivo con que el marco nació. Nadie lo dice. |
| El entorno reorganiza sus valencias; «dinámica grupal como GAN» | S 60–62 | **Conservada y fortalecida.** La Proposición 9 es la persecución–evasión de reglas en forma cerrada (3931–3991). |
| El equilibrio del juego «no es ganar» | S 82 | **Transformada.** La Proposición 23 prueba que todo estacionario no trivial es una silla del objetivo propio (3527–3530). El tramo no lo lee como «nadie gana». |
| μ ≫ λ socialización, λ ≫ μ liderazgo | S 84–85 | **Enterrada.** En K las dos rigideces sólo aparecen por separado, $\vert 1-\lambda'\vert $ y $\vert 1-\mu'\vert $, y juntas en $\min(\lambda',\mu')$ (2958). §4.6 ya dice que la comparación pasó a $R_0$. |
| Descongelar → mover → recongelar | S 86, B 188 | **Ausente del tramo.** §4.6 lee el congelamiento de K.1 como recongelar. K.1 no devuelve la imagen. Está bien así: su hogar es §4.6. |
| $B=f(P,E)$ | S 10 | **Fortalecida, y enterrada.** K.1 prueba que el objetivo reducido de $P$ depende de sus reglas sólo por el equilibrio de $E$: «la agencia es una propiedad del acoplamiento… el $B=f(P,E)$ de Lewin, leído en las reglas» (3252–3254). Está a mitad de un párrafo de 340 palabras, bajo un título sobre la forma normal de Hopf. |
| Las dos rutas: percepción en los pesos (lento), acción en los tokens (rápido) | Σ 442–459 | **Conservada, dispersa.** Las dos escalas de K son exactamente esas dos rutas. Se dice sólo en 2716 («la regla ($S$…)») y en 3906–3907 («lado $C$… lado $S$»). La tabla del origen sigue en el cuerpo (al abrir §4, 520–533). La entrada de K no la usa. |
| Reina Roja (Van Valen) y la tricotomía | B 160–166, Σ 238–241 | **Fortalecida.** K.8 separa la Reina Roja escalar de la rotacional (Proposición 8) y dice que comparten sólo nombre y patrón (3903–3908). |
| Seguir jugando; juego infinito (Carse) | Σ 135–141, 285 | **Conservada.** «La Reina Roja rotacional, en su forma neutra… es el juego infinito a nivel de regla» (3910–3911). |
| Las dos libertades y sus filos | Σ 253–273 | **Conservada.** 3912–3917 ubica cada Reina Roja en el plano meta/continuación. |
| Irreducibilidad = no-introspección: se mide, no se siente | Σ 299–304, B 160 | **Transformada.** «El algoritmo miope es, en este sentido preciso, el agente que no sondea» (3755–3756). |
| La meta grande frente a la propia continuación | Σ 253–259 (dos libertades distintas) | **Nueva forma, enterrada.** «Un jugador que persigue una meta grande respecto de su señal ambiental aprende un paso de valor grande y se desestabiliza» (3156–3158). Es la libertad-de-meta cobrando continuación en el juego lento. |
| El autómata: el patrón como persona | Σ 277–287 | **Mínima.** Sólo 2716 («$C$ es la forma del tablero») y el puente de claves de cubo (3094–3104). Es lo esperable en K. |

Lo que el tramo **debería** llevar y no lleva: la frase de la sesión sobre la tensión. El juego lento
con $-\ln Z$ se congela porque la sorpresa no tiene meta. El objetivo $y$ de 3151–3158 es el
estado-meta $p_{\mathrm{meta}}$ de §2.1, cuya distancia es la tensión de Lewin. Decirlo une la causa raíz de K.1 con la
raíz del origen, en una frase y sin citar `sources/`.

---

## 2. Grasa, frase por frase

### 2.1 Repeticiones (con sus hipótesis, para cruzar tramos)

| # | Afirmación | Hipótesis | Líneas en el tramo | Otro hogar |
|---|---|---|---|---|
| R1 | El Teorema 1 pide sólo la estabilidad rápida local; el puente pide las cuatro; la *softmax* real no las cumple | estacionario, rama $C^1$, $\rho<1$ en la tangente de la hoja si $W_v$ es singular | 2739–2753, 2867–2870, 3175–3178, 3787–3793 | §4.5 (818), K.13 |
| R2 | Regla nula: $J=\mu I$, rápido-estable sólo con canales de valor cruzados de signos opuestos | *weight decay* sobre $(W_q,W_k)$, $W_v$ fija, puntos fijos de $F$ con $W_v$ inyectiva | 2767–2773, 2812–2813, 3072–3073, 3532–3534, 3678–3697 | Apéndice N (6528) |
| R3 | Dirección neutra de rotación | $d\ge2$, reglas factorizadas, con o sin *weight decay* | 2775–2776, 3530–3534, 3584–3589, 3632–3640, 3656–3657 | §4.5 ítem 4 |
| R4 | Congelamiento: $\bar g\equiv0$, $J=0$ | punto fijo de $F$, $W_v$ inyectiva, $-\ln Z$ | 2776–2778, 2818–2819, 3205–3216, 3702–3704 | §4.5 ítem 1, §4.6 |
| R5 | La copia lenta viva no desestabiliza: 144 de 144 | 24 instancias saciadas, $\tau\in\{0.05,0.2,0.5\}$, paso a ½ y ¼ del umbral | 2929–2933, 3114–3116 | K.13 (4830), Apéndice O (6824) |
| R6 | En norma del máximo las cuatro componentes no contraen (filas convexas suman 1) | par escalar, copias vivas | 2907–2911, 3106–3113 | — (3106–3113 es el hogar) |
| R7 | Los pesos de equilibrio coinciden hasta $3\cdot10^{-17}$, $\ln Z=H$ hasta $3\cdot10^{-11}$ | 300 configuraciones al azar | 3257–3259, 3739–3741 | — |
| R8 | «No toca al sistema que se corre» es lectura, no teorema, hasta que cierre la composición sobre la banda | instancia escalar, banda $\lvert q^2-k^2\rvert\le c_{qk}$ | 3084, 3092 | — |
| R9 | Du–Hu–Lee, Kunin, Marcotte, Kobayashi: lo conocido de (iii)–(iv) | — | 3618–3624 | §6.1 ítem 3 (1086–1096) |
| R10 | $W_v$ no aprende de $\mathcal F$ | instancia de atención | 2809–2815, 3139, 3148, 3223–3224, 3268 | — (Observación 5 es el hogar) |
| R11 | Pasos constantes: *tracking* $O(\eta_s/\eta+\eta_s)$ en K.14 | estabilidad rápida local y uniforme | 2742–2744, 3321–3322, 3333, 3470–3474 | K.14 |
| R12 | Acotación: mitad rápida ⊢, mitad lenta sin piso salvo $\mu>\Vert p\Vert R_E/T$ | sin regularizador / con *weight decay* | 3008–3076, 3332, 3474–3476, 3555–3556 | K.4 3008–3076 es el hogar |
| R13 | $\alpha=1$ queda fuera de Krasnoselskii–Mann y dentro de Banach | — | 3394–3396, 3414–3415, 3425–3426 | los dos lemas |

### 2.2 Texto sobre el texto

- 2705–2708: orden de lectura de K y «los números de subsección son identificadores estables». Lo primero sirve, porque K.4 va antes que K.1; lo segundo sobra.
- 2722: «no es algo que este paper pruebe en general».
- 2730: «de ahí el nombre de esa noción en este paper».
- 3089: «Es la segunda vez que aparece el mismo motivo en este trabajo».
- 3202–3203: «el procedimiento estándar, declarado como tal, no ejecutado sobre ninguna instancia concreta de este paper».
- 3311: «El objeto que el paper ejecuta».
- 3848–3849: «Esto convierte la intuición… en un enunciado con tres partes probadas y una frontera declarada».

### 2.3 Calificaciones que no restringen nada

- 2954: «La pregunta es natural, porque…».
- 2957: «La aritmética de la composición funciona».
- 2973–2974: «no es un artefacto de la cota. Es un hecho, y de la forma más dura».
- 2994: «que conviene decir en el vocabulario del marco».
- 3078: «—identidad, no analogía—».
- 3082: «Lo que sobrevive es preciso».
- 3091: «dicho con precisión».
- 3094: «Conviene decir qué mide».
- 3106: «explícito y no menor».
- 3135: «La lectura vale la pena».
- 3999–4000: «y aquí en su sentido genuino, no sólo por analogía».

### 2.4 Punteros e historia del proceso

- 2739–2753: una sola oración de unas 170 palabras con ocho punteros (K.10, K.14, K.13, Proposición 24, Observaciones 7, 8 y 9, K.13 otra vez).
- 2818–2819: oración cuyo único contenido es un puntero a K.1, que llega 380 líneas después y repite §4.5.
- 3170–3178: nueve punteros en un párrafo de 129 palabras.
- 3744–3746: cinco punteros antes de la afirmación.
- Proceso: «ya está construido y mecanizado» (2886), «aunque el criterio local ya se generalizó» (2750), «La iteración está mecanizada aparte de la contracción y la unicidad» (2896).

### 2.5 Glosas entre rayas que sólo repiten

- 2749: «—lo abierto es dónde termina ese entorno—».
- 2761–2762: «—el estado rápido **fijo** y fuera del equilibrio rápido…—», que repite K.4.
- 3289: «—estables en el sentido de Lyapunov, no atractoras: da un ciclo, no una espiral que colapsa a él—».

### 2.6 Cadencia

Un detector rápido cuenta **51 bloques de más de 120 palabras** en el tramo. Separa mal los enunciados
con ancla de la prosa. Los peores de prosa son 3106–3133 (448), 3699–3718 (351), 3236–3259 (340),
3632–3650 (323) y 2920–2933 (311). La Proposición 23 es un solo bloque citado de 1.293 palabras,
con cinco demostraciones dentro del enunciado.

---

## 3. Propuestas de corte

Cada fila da la línea, hasta 15 palabras del texto de hoy, las palabras antes y después, y adónde va
lo que sale. Las reescrituras enteras van debajo de la tabla. Ninguna corta un enunciado, una
hipótesis ni un alcance sin otro hogar verificado con grep.

| P | Línea | Texto de hoy | Hoy → después | Adónde va lo que sale |
|---|---|---|---|---|
| P1 | 2698–2713 | «¿Qué pasa cuando cada jugador, además de moverse, reescribe su propia regla?» | 230 → 122 | La pregunta repetida en 2712–2713 se funde con 2698. «Números de subsección son identificadores» se cae (STYLE §XIII lo dice). |
| P2 | 2715–2723 | «Acá el objeto que se mueve es la regla ($S$, en el eslogan» | 206 → 90 | «no es algo que este paper pruebe en general» se cae; el alcance queda («resuelto sólo en el caso lineal-cuadrático»). |
| P3 | 2725–2735 | «Una cadena proverbial ordena pensamiento → acción → comportamiento → hábito → carácter →» | 180 → 57 | La cadena se cae. Lo que $\alpha$ hace a $T>0$ y $T\to0$ vive en la Proposición 1. El nombre «destino» vive en la Definición 6. Queda la afirmación probada, atada a Lewin. Decisión del autor: la cadena no es una raíz, pero es suya. |
| P4 | 2739–2753 | «El teorema de este apéndice aplica a **toda instancia** que» | 255 → 81 | El campo libre falso en un entorno abierto: Observación 8 y Apéndice N (6284). La frontera de la Proposición 24: K.12 y K.13. |
| P5 | 2755–2779 | «Y una obstrucción que precede a todas las hipótesis del puente» | 395 → 101 | La regla nula: K.6 (3678–3697) y Apéndice N (6528). El cero de escala que decae a $2\mu$: 3086. La silla $u^*$: 3061–3064 y 3088. |
| P6 | 2818–2819 | «Con $W_v$ inyectiva, en un punto fijo del mapa acoplado el juego lento» | 23 → 0 | §4.5 ítem 1 y K.1 (3205–3216). |
| P7 | 2885–2897 | «Pero el candidato natural —un argumento tipo *small-gain* sobre las sensibilidades cruzadas» | 141 → 87 | Sólo sale historia del proceso («ya está construido», «hay que iterarla»). Las tres piezas mecanizadas quedan en una oración. |
| P8 | 2929–2933 | «Las copias lentas en movimiento tampoco desestabilizan: en el canal escalar» | 128 → 10 | K.13 (4826–4830): teorema de bloques simétricos y 144 de 144, con «umbral nunca inferior al instantáneo». |
| P9 | 3114–3116 | «El canal escalar con la copia lenta es Schur-estable para todo $\tau$» | 46 → 21 | Igual que P8. Se conserva «términos cruzados estado↔copia, no un peso por bloque», que no tiene otro hogar. |
| P10 | 2954, 2973–2974, 2994 | «Es un hecho, y de la forma más dura.» | 48 → 17 | Nada: son calificaciones. Ver la reescritura del encabezado. |
| P11 | 3084 | «La lectura es que la refutación toca **el dominio en que la hipótesis**» | 42 → 0 | 3092 dice lo mismo con su alcance («es la lectura que la evidencia sostiene, no un teorema»). |
| P12 | 3088–3089 | «Es la segunda vez que aparece el mismo motivo en este trabajo.» | 25 → 1 | Nada. El motivo queda enunciado en la oración que sigue. |
| P13 | 3170–3178 | «La conducta $b=(V\cdot N)/C$ (Definición 1) es un objeto de **un instante**» | 129 → 46 | Lo local que consumen el Lema 2 y el Teorema 1: 2867. Lo global falso: K.13 y la Observación 7. |
| P14 | 3199–3203, 3287–3302 | «Lo que sigue es el procedimiento estándar, declarado como tal, no ejecutado» | 292 → 73 | El procedimiento es el de Kuznetsov (2004, §3.4), que ya se cita. Queda la advertencia de signo ($-J$ contra $+J$), que delimita. **Arrastra un puntero:** el Apéndice N (≈6307) dice «el procedimiento estándar está en el Apéndice K.1»; pasa a «Kuznetsov, 2004, §3.4». |
| P15 | 3739–3741 | «los pesos de equilibrio, idénticos hasta $3\cdot10^{-17}$ entre reglas y temperaturas» | 16 → 0 | K.1 (3257–3259). Queda en K.6 sólo lo nuevo: ninguna de 1.495 alternativas queda más cerca del *prior*. |
| P16 | 3368 | «**Interpretación de Lewin preservada.** El principio de contemporaneidad … se relaja» | 93 → 51 | El encabezado dice «preservada» y el párrafo dice que la contemporaneidad se pierde. La reescritura dice lo que pasa. |
| P16b | 3370 | «La capa rápida de este régimen tampoco es atómica: la equivalencia» | 78 → 0 en K | **Se muda** a §6.2 (Trabajo relacionado). Es su único hogar hoy, y no enuncia nada de K.2. Las tres referencias están en la bibliografía (6643, 6677, 6755). |
| P17 | 3425–3426, 3430 | «Por el Lema de arriba, basta ver que $b$ es no-expansiva» | 106 → 0 | Los dos lemas de K.3 (3390–3423): Brouwer, Opial, Popoviciu, el umbral en $T$ y la exclusión de $\alpha=1$. |
| P18 | 3470–3476 | «Dos precisiones. Primera: el sistema de la Definición 7 tiene pasos **constantes**» | 90 → 48 | La segunda precisión (acotación) vive en K.4 (3008–3076) y en la tabla de K.2 (3332). |
| P19 | 3569–3616 | «*(Demostración de (vi): $\ln Z$ es conjuntamente convexa en $(q,\Theta)$» | 654 → 4 en K.6 | **Se muda**, entero, a una subsección de demostraciones al final de K, como K.15–K.25 hacen con los demás resultados. Pide ancla nueva con `build_result_registry.py`; nunca a mano. |
| P20 | 3618–3630 | «El ingrediente de (iii) es conocido: una simetría de la parametrización impone» | 198 → 100 | La literatura vive en §6.1 ítem 3 (1086–1096). Se conserva el delta de (iv), que §IX-bis pide en la misma oración que la atribución. |
| P21 | 3848–3849, 3880–3881 | «Esto convierte la intuición de "Reina Roja a nivel de regla" en un enunciado» | 36 → 3 | Nada: texto sobre el texto y una cláusula que repite el párrafo anterior. |

**Total del tramo: 3.411 → 912 palabras en los pasajes tocados.** El tramo pasa de 18.678 a 16.179
palabras (−2.499). De eso, 728 se mudan (P19 a una subsección de demostraciones, P16b a §6.2). El
paper entero baja unas **1.771** palabras.

### 3.1 Reescrituras enteras

**P1 (2698–2713).**

> ¿Qué pasa cuando cada jugador, además de moverse, reescribe su propia regla? Una persona también
> aprende a valorar distinto, y el entorno se reajusta: es la ruta de percepción de la tabla que abre
> §4, cambiarse en los parámetros, jugada por los dos a la vez. Mirar a cada jugador por separado no
> alcanza: dos jugadores impecables por separado pueden girar para siempre o escapar (Proposición 9).
> El movimiento es separar escalas. Con las reglas lentas, el juego sigue una ecuación lenta (Hecho 5),
> y el Teorema 1 da su criterio exacto de estabilidad local bajo la estabilidad rápida. Cada hipótesis
> lleva nombre; lo que no cierra está en K.12 y en el Apéndice N. K.4 va primero porque K.1–K.3 lo usan.

**P2 (2715–2723).**

> En la locomoción de Lewin (§2.1) la conducta mueve a $p$ dentro de un espacio vital de forma fija.
> Acá se mueve la regla, y la regla determina la forma: las condiciones $C_i:=W_ke_i$ de la
> Definición 1 dependen de $W_k$, la matriz que el juego lento reescribe. El juego lento no camina por
> el espacio vital: camina por las formas que ese espacio puede tomar. Los seis destinos de una órbita
> (Apéndice E) valen también para $\theta_t$, y cuál se alcanza está resuelto sólo en el caso
> lineal-cuadrático (Proposición 9).

**P3 (2725–2735).**

> El destino del juego de reglas no se hereda del carácter de cada jugador. La Proposición 9 exhibe
> dos jugadores impecables por separado —objetivo estrictamente convexo, Nash miope único, sorpresa
> nula— cuyo juego acoplado escapa. Lo decide el acoplamiento $\beta_{\text{fast}}-\alpha_{\text{fast}}$,
> que sólo aparece en el carácter conjunto $(S_J,A)$: es el $B=f(P,E)$ de Lewin, leído en las reglas.

**P4 (2739–2753).**

> **Alcance del Teorema 1.** El teorema pide sólo la estabilidad rápida local en el estacionario. El
> puente al iterado lento pide más. Por la vía importada (Hecho 5), las cuatro hipótesis del puente,
> que la atención *softmax* real con la recursión aditiva de la Definición 1 no satisface en general.
> Por la vía propia a pasos constantes (K.14), la estabilidad rápida local, uniforme a lo largo de la
> trayectoria. Qué instancias la cumplen: K.10; el estado de cada hipótesis: K.13.

**P5 (2755–2779).**

> **Una obstrucción previa a las hipótesis del puente: la dirección neutra.** La conducta depende de
> $(W_q,W_k)$ sólo por $W_q^\top W_k$. El generador de esa redundancia cae en el núcleo de $J$ en todo
> equilibrio no trivial del campo sin regularizar, así que la hipótesis $\kappa_0>0$ del Teorema 1(i)
> no es satisfacible tal cual (⊢, instancia escalar). El *weight decay* quita el cero de escala (abajo,
> la rebanada balanceada), no el de rotación a $d\ge2$ (Proposición 23(iii)); lo quita parametrizar
> por $\overline W=W_q^\top W_k$. Es independiente del congelamiento de K.1: aquél vacía el cruce de
> Hopf sobre $F$; éste, la hiperbolicidad.

**P7 (2885–2897).** El texto entre «Pero el candidato natural» y «contracción—.)*» pasa a:

> Un argumento *small-gain* sobre las sensibilidades cruzadas $\|D_Eb^P\|,\|D_pb^E\|$ cierra el par.
> Si cada jugador amortigua su propia desviación más la ganancia que recibe del otro, [las dos
> desigualdades de hoy], el par $(p,E)$ contrae en norma del máximo, tiene exactamente un punto fijo
> conjunto, y toda órbita discreta, desde cualquier estado inicial, converge a él geométricamente, [la
> cota de hoy con $q$]. *(Mecanizadas la contracción, la unicidad y la iteración que da la convergencia
> global: Apéndice O, Definición 7.)*

**P8 (2929–2933).** «La copia lenta en movimiento no desestabiliza la instancia (K.13).»

**P9 (3114–3116).** «El sistema de cuatro componentes es estable (K.13), pero su norma contractiva
necesita términos cruzados estado↔copia, no un peso por bloque.»

**P10.** 2973–2974 pasa a «**Sin rigidez de identidad no hay vía *small-gain*.**». 2954 empieza en «El
régimen amortiguado…». 2994 queda «Y tiene una consecuencia de diseño:».

**P13 (3170–3178).**

> **El umbral rápido-lento.** La estabilidad rápida es la puerta entre la conducta de un instante
> (Definición 1) y el juego sobre trayectorias de reglas: no mide cuándo una cantidad cruza un valor,
> como $\gamma=1$ o $|\lambda|=1$ (§4.4), sino si existe un lado estable del que partir.

**P14 (3199–3203 y 3287–3302).** El párrafo de entrada de K.1 pasa a:

> En la instancia lineal-cuadrática de la Proposición 9 el campo reducido es lineal, $l_1\equiv0$:
> centro degenerado, no Hopf genérico (Proposición 9(iv)). En la instancia *softmax* no hay forma
> cerrada para $l_1$. Donde hubiera cruce $\min\Re\lambda=0$ ($m=2$, $\mathrm{tr}\,S_J=0$, $\det J>0$),
> el signo de $l_1$ decidiría entre ciclo atractor (supercrítico) y repulsor (subcrítico), por el
> procedimiento estándar (Kuznetsov, 2004, §3.4) aplicado a $\dot\theta=-\bar g(\theta)$, cuya parte
> lineal es $-J$: usar $+J$ intercambia los dos casos.

Las dos viñetas y el procedimiento de tres pasos (3287–3302) salen.

**P16 (3368).**

> **Lo que se pierde de Lewin.** Los pesos dejan de estar normalizados, así que la contemporaneidad no
> se conserva: queda una versión linealizada del campo de §2.1. La estabilidad rápida global del mapa
> acoplado con las copias vivas y $S_J\succ0$ siguen abiertas para el *softmax* y para la atención
> lineal kernelizada.

**P18 (3470–3476).**

> Una precisión: el sistema de la Definición 7 tiene pasos **constantes** $(\eta, \eta_s)$ y es
> determinista; el Hecho 5 cubre la idealización con pasos decrecientes y ruido de martingala. Con
> pasos constantes el *tracking* tiene error $O(\eta_s/\eta+\eta_s)$, teorema condicional a la
> estabilidad rápida local y uniforme (Apéndice K.14).

**P20 (3618–3630).**

> **Qué añade.** Los ingredientes de (iii) y la mitad de (iv) que no es de juego son conocidos (§6.1);
> (iv) obtiene el caso de rango uno de la estructura del gradiente y añade lo que el cociente hace con
> la curvatura del rayo. Lo que la proposición añade es la consecuencia **de juego**: el Nash
> diferencial sobre el que Ratliff, Burden y Sastry (2016) y Mazumdar, Ratliff y Sastry (2020)
> construyen su criterio es **vacío** salvo valencias constantes. Cada jugador está, en cualquier
> estacionario, en una silla de su propio objetivo: el equilibrio del juego no es que alguien gane.

La última cláusula devuelve S 82 («el equilibrio del juego no es "ganar"»), con la Proposición 23
como prueba.

### 3.2 Propuestas que no cortan: devolver una raíz

- **H1, la identidad contra la velocidad de aprender (2994–2999).** Hoy cierra un bloque de 46 líneas en
  K.4. Es la forma probada de S 69 y de Σ 245–251. Propongo que abra el bloque *small-gain* y que §4.5
  la cite en una frase (tramo 00). Lleva su alcance: es la vía *small-gain*, suficiente y no necesaria.
  La rama de signo favorable de la Observación 7 es estable con $\lambda'=0$ (2984–2987).
- **H2, la meta grande cobra continuación (3153–3159).** Es la única frase del tramo donde la
  libertad-de-meta y la de continuación chocan dentro del juego lento. Propongo nombrar el objetivo $y$
  como el estado-meta de §2.1 y subir la frase a la entrada del párrafo. Hipótesis que viajan con ella:
  canal escalar, régimen de pesos uniformes, $y$ y $\bar e$ congelados, criterio del canal de valor.
- **H3, la causa raíz de K.1 es el objetivo del origen (3223–3227).** Reescritura de la última oración:
  «El arreglo que la Observación 5 nombra, un error de predicción hacia un estado-meta, que es la
  tensión de Lewin de §2.1, es lo que haría revivir todo el juego lento, no sólo $W_v$.» Son +9
  palabras. No nombra `sources/` (STYLE §VIII).
- **H4, el título de K.1.** Hoy dice «Forma normal de Hopf… coeficiente cúbico no instanciado». El
  contenido es el congelamiento, la dicotomía, la hoja y la agencia como propiedad del acoplamiento.
  Propongo «K.1 El juego lento sobre $F$: congelado, o con una hoja; y el cruce de Hopf sin instancia».
  El número no cambia (STYLE §XIII). El ancla de subsección se regenera con el registro.

---

## 4. Peso

Clasifiqué por pasajes. Un pasaje sirve a **la tesis** si una de sus frases nombra una raíz o una de las
dos libertades. Son la entrada (2712–2735), la Observación 18, el bloque de la rigidez (2954–2999), qué
puede aprender un jugador (3139–3168), la agencia en el acoplamiento (3236–3259), el agente que no
sondea (3744–3756), K.8 entero y la lectura de la Proposición 9 (3993–4000).

| Destino | Palabras | Parte del tramo |
|---|---|---|
| La tesis | 3.914 | 21 % |
| El segundo hilo (claves de cubo, 3094–3104) | 204 | 1 % |
| Ninguno: aparato del juego lento | 14.560 | 78 % |

El aparato no es grasa por ser aparato: §1 lo declara «el aparato que hace medibles las dos libertades
en ese régimen». Pero sólo una de cada cinco palabras lo dice. «Apéndice O» aparece 33 veces en el
tramo y «mecanizad-» 26. Los cortes de §3 bajan el aparato a unas 12.300 palabras sin tocar ningún
enunciado.

---

## 5. Las tres propuestas que más esencia devuelven por palabra cambiada

1. **P3 + H3, Lewin donde la prueba lo pide.** P3 cambia 180 palabras por 57 y H3 suma 9. La cadena
   proverbial sale. Entran $B=f(P,E)$ leído en las reglas y la tensión de §2.1 como el objetivo que
   haría revivir el juego. Dos raíces (Lewin y la tensión de la sesión) vuelven a la puerta de K.
2. **P4 + P5, los dos avisos de la entrada.** 650 palabras pasan a 182. Hoy el lector cruza 650
   palabras de alcance antes de la Definición 7; cada afirmación que sale tiene su hogar (K.6, K.13,
   Apéndice N, Proposición 23(iii)).
3. **H1, la identidad contra la velocidad de aprender.** Cero palabras de más: mover una oración de 2997
   al frente del bloque *small-gain*. Es la única forma demostrada en todo el tramo de «λ bajo =
   disociación» (S 69) y de «la identidad se defiende» (Σ 247).

Hoy → después en el tramo: **18.678 → 16.179** (−2.499; −1.771 netas en el paper, 728 mudadas).

---

*Cobertura.* Leí enteros el brief, la sesión, el primer borrador, la síntesis y `manuscript/paper.md`
2696–4000 en orden. Para contexto leí 1–98, 802–954, STYLE_GUIDE §IX-bis y §XXIII. Leí por grep, no
entero, 140–145, 509–534, 545–556, 1086–1096, K.12 (4177–4200), trozos de K.13 (4515–4525, 4728–4740,
4784–4792, 4826–4831) y el Apéndice N (6284, 6300–6312, 6528). K.9 queda cortado en la línea 4000 y su
resto (4001–4066) es del tramo 03. No corrí pruebas, ni `coqc`, ni `check.sh`.
