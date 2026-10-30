src: exploración numérica (simulación reproducible)
title: Mapa empírico de la estabilidad rápida para la capa rápida — barrido numérico del mapa no amortiguado
o/: Claude Code (sesión 2026-08-06), agente dedicado a exploración puramente numérica

# Mapa empírico de la estabilidad rápida: qué hace en la práctica $p_{t+1}=p_t+\eta\,b(p_t)$

**Encargo y alcance.** Esta nota es terreno común empírico para dos líneas de trabajo
analítico sobre la estabilidad rápida — una intentando probarla, otra intentando refutarla, para la capa
rápida de la Definición 1 con paso constante. No prueba ni refuta nada: es un barrido
numérico reproducible que reporta qué se observó, honestamente, incluidos los límites de
lo que un barrido finito puede establecer. **No toca** `manuscript/paper.md` ni
`coq/`.

**Script**: `analysis/h1_exploration.py` (numpy puro, sin scipy — no está instalado en
este entorno; ya es dependencia declarada `analysis/pyproject.toml`). Cuatro fases:

```
python analysis/h1_exploration.py sanity     # reproduce Observación 5 y la instancia R=3
python analysis/h1_exploration.py sweep      # barrido amplio (tabla principal, abajo)
python analysis/h1_exploration.py schedule   # ¿rescata eta_t=eta0/(1+t)^p los casos que fallan?
python analysis/h1_exploration.py boundary   # barrido fino en T, ¿hay umbral limpio vs. K.3?
python analysis/h1_exploration.py all        # las cuatro, en orden (~3-4 min en total)
```

Todo corre en segundos-minutos en CPU; ninguna fase requiere GPU. Semillas fijas
(`np.random.default_rng` con semilla `zlib.crc32` de los parámetros de cada combinación) —
cada fila del barrido es reproducible exactamente por separado y entre procesos. **Las cifras
de esta nota son las de la corrida con semillas estables.** Una versión anterior derivaba la
semilla con `hash()` de una tupla con cadenas, que Python sala por proceso
(`PYTHONHASHSEED`): dos corridas muestreaban campos distintos, y la fase de *schedule* además
regeneraba los arranques con otra semilla. Las tablas de entonces no eran reproducibles y se
reemplazaron.

---

## 1. Sanity checks (antes de creer nada más)

**R=2 escalar, $C_\pm=\pm1$, $V_\pm=\pm1$ (Apéndice C, denoiser exacto; Observación 5).**
El simulador reproduce la predicción del paper: $p^*=0$ **repele** para los 9 pares
$(T,\eta)\in\{0.1,1,5\}\times\{0.01,0.5,3\}$ probados. Para los dos pares donde
$F'(0)=1+\eta/T$ está muy cerca de 1 (p.ej. $T=1,\eta=0.01\Rightarrow F'(0)=1.01$), el
crecimiento en 60 pasos es imperceptible (`p_60 ≈ 1.8e-4` desde `p_0=1e-4`); extendiendo
a 5000 pasos el mismo arranque sí escapa (`p_5000 ≈ 41.4`). Confirma que el simulador
mide correctamente incluso el régimen "casi neutral" — el criterio analítico exacto
$F'(0)>1$ es lo que gobierna, no una lectura visual a 60 pasos.

**R=3 escalar, $C=(-1,0,1)$, $V=(-1,10,-1)$ (§4.5.10, "Multiplicidad a $R\ge3$").**
Barrido + bisección localiza exactamente dos raíces de $b(p)=0$: $p^*\approx-2.2924$
(inestable, $F'(p^*)=1.0445>1$) y $p^*\approx+2.2924$ (**localmente estable**,
$F'(p^*)=0.9555<1$), con $\eta=0.05,T=1$. Iteración directa desde cinco arranques
($p_0\in\{-5,-0.5,0.05,0.5,5\}$) confirma: los cuatro arranques con $p_0>-2.29$
convergen los cuatro al **mismo** punto $2.2924$; el arranque $p_0=-5$ (del otro lado
de la raíz inestable) escapa a $-24.9$. Coincide exactamente con la lectura del paper:
existe multiplicidad de raíces que alternan estabilidad, y la raíz estable atrae desde
una cuenca amplia, no sólo puntualmente.

Ambos chequeos pasan → se confía en el simulador para el resto.

---

## 2. Barrido amplio: qué fracción de qué

**Rejilla**: $R\in\{2,3,5,10,50\}$, $d\in\{1,2,5,20\}$, estructura de
$(W_q,W_k,W_v,\{e_i\})\in\{$aleatoria gaussiana, $W_v=W_k$ ("lectura atada"),
$W_q=I$, one-hot con $d_e=R\}$, $T/\text{umbral(K.3)}\in\{0.2,1,5\}$,
$\eta\in\{0.01,0.1,1\}$ — **720 combinaciones**, 6 arranques aleatorios por
combinación, hasta 3000 pasos (con corte anticipado si todos los arranques ya
divergieron o llevan ≥40 pasos consecutivos asentados). El umbral K.3,
$\|W_q\|\|W_k\|\|W_v\|R_E^2$, se calcula **por cada draw concreto** (norma espectral),
y $T$ real se fija como ese umbral × la razón de la rejilla.

### Resultado agregado

| Categoría | Combinaciones | % |
|---|---:|---:|
| **diverge** (incluye escape lineal a velocidad constante, ver nota) | 621 | 86.2% |
| **unique_fixed_point** (todos los arranques → mismo punto) | 50 | 6.9% |
| limit_cycle | 15 | 2.1% |
| bounded_unclassified (acotado, no periódico detectado, no caótico por la prueba de sensibilidad) | 14 | 1.9% |
| mixed (unos convergen, otros no) | 10 | 1.4% |
| multiple_fixed_points (multiplicidad confirmada, arranques distintos → puntos distintos) | 8 | 1.1% |
| stalled (el último punto no anula $b$: no es punto fijo, ver §3) | 1 | 0.1% |
| chaotic | 1 | 0.1% |

**Nota metodológica importante — "escape lineal".** La primera versión del
clasificador etiquetaba como "acotado, sin clasificar" el ~74% de las combinaciones.
Inspeccionando trayectorias individuales se encontró que el incremento
$\|p_{t+1}-p_t\|$ se volvía **constante** (no decreciente, no creciente) en la mayoría
de esos casos: una región gana el softmax de forma permanente y $b(p)\to V_i$ fijo, con
lo cual $p$ camina a velocidad constante — divergencia genuina, sólo demasiado lenta
para cruzar el umbral de norma ($10^6$) dentro del presupuesto de pasos. Es exactamente
el mecanismo de Observación 5 (una vez que gana una región, $F'\approx$ constante ≠ 1)
extendido a $R,d$ generales. Se añadió un detector explícito (vector-incremento con
residuo relativo <3% sobre la media, y crecimiento neto >10× esa media en la cola) y
la categoría "acotado sin clasificar" cayó a 1.9%, absorbida casi toda por "diverge".
Esto es, en sí, un hallazgo: **lo que a simple vista parecía "ni converge ni diverge"
resultó ser, en la gran mayoría de los casos, divergencia lenta no detectada**, no un
régimen exótico nuevo.

### Desglose por R

| R | diverge | unique_fp | otros |
|---|---:|---:|---:|
| 2 | 93% | 3% | 4% (cycle/mixed/mult) |
| 3 | 86% | 10% | 4% |
| 5 | 88% | 8% | 4% |
| 10 | 87% | 8% | 6% (unclass/mixed) |
| 50 | 78% | 6% | 16% (unclass/mult/cycle/mixed) |

No hay una tendencia monótona clara con $R$: la fracción de divergencia se mantiene
dominante (78-93%) en todo el rango, y la fracción de multiplicidad/ciclos crece
levemente en $R$ grande (más regiones → más raíces posibles de $b(p)=0$, consistente con
la lectura cualitativa de §4.5.10), pero sin ser el efecto dominante.

### Desglose por $T$/umbral(K.3)

| $T$/umbral | diverge | unique_fp | otros |
|---|---:|---:|---:|
| 0.2 | 83% | 10% | 7% |
| 1.0 | 86% | 7% | 7% |
| 5.0 | 90% | 3% | 7% |

**La fracción de divergencia NO cae al subir $T$ por encima del umbral K.3** — si acaso
sube (83%→86%→90%) al pasar de $T=$umbral a $T=5\times$umbral. Esto es directamente
relevante para la pregunta de si el mapa **no amortiguado** se vuelve una contracción por
encima de ese umbral (la hipótesis que un agente de análisis está atacando): **el barrido
no encuentra evidencia de eso**. Ver además §4 (barrido fino) para una lectura más
cuidadosa punto a punto.

### Desglose por $\eta$

| $\eta$ | diverge | unique_fp | otros |
|---|---:|---:|---:|
| 0.01 | 88% | 2% | 10% (cycle/mixed/unclass/mult) |
| 0.1 | 86% | 8% | 6% |
| 1.0 | 85% | 11% | 4% |

Contra-intuitivo a primera vista: $\eta$ grande da *más* puntos fijos únicos, no menos.
Interpretación: con $\eta$ pequeño el mapa tarda mucho en resolverse dentro del
presupuesto de pasos (aunque el detector de "escape lineal" ya captura la mayoría de esos
casos como divergencia, algunos quedan como ciclo/mixto/multiplicidad genuina porque el
tránsito es demasiado lento para que la cola registrada sea representativa). Con $\eta$
grande, las trayectorias se resuelven rápido — hacia un punto fijo *o* hacia divergencia —
dentro del mismo presupuesto de pasos.

### Desglose por estructura

Las cuatro estructuras (aleatoria, lectura atada $W_v=W_k$, $W_q=I$, one-hot) dan
fracciones de divergencia muy similares (82-89%). **La estructura $W_v=W_k$
("autoatención pura") no muestra menos divergencia que la aleatoria** — algo que podría
sorprender dado que Observación 6bis liga esa lectura a un campo gradiente; un campo
gradiente $b=\nabla_p\Psi$ no es automáticamente estable (el gradiente puede ser
ascendente, no descendente, según el signo $c$ de esa observación) y el barrido no fija
ese signo, así que el resultado es consistente con la teoría, no un cuestionamiento de
Observación 6bis.

### Robustez frente a la escala del punto de arranque

Para descartar que la divergencia sea sólo un artefacto de arrancar lejos, se
recorrió —en la corrida anterior, con las semillas saladas, y sin fase propia en el script, así
que esta tabla no está regenerada— una submuestra (120 de las 720 combinaciones, cada 6ª) con tres escalas de
arranque relativas a $\|V\|_{\max}$: $3\times$ (lejos), $0.5\times$ (cerca),
$0.05\times$ (muy cerca, prácticamente en el origen):

| escala de arranque | diverge |
|---|---:|
| 3× (lejos) | 86% |
| 0.5× (cerca) | 88% |
| 0.05× (muy cerca del origen) | 90% |

**La divergencia es igual de dominante empezando casi en el origen que empezando lejos.**
No es un efecto de "cuenca de atracción pequeña que sólo se ve si arrancas lejos": para
parámetros **aleatorios** genéricos, la mayoría de las instancias simplemente no tienen
un punto fijo atractor accesible desde ningún punto de arranque razonable. Esto contrasta
con la instancia $R=3$ construida a mano del §1 (Sanity check 2), donde el punto fijo
estable atrae desde una cuenca amplia y verificable. La lectura honesta: **la
estabilidad de la estabilidad rápida no es "rara pero existe si buscas", es "genérica-en-contra bajo
parámetros aleatorios, pero alcanzable con instancias construidas a propósito"** — el
mismo patrón cualitativo que Observación 5 ya establece para $R=2$, extendido
empíricamente (no analíticamente) a $R,d$ generales.

---

## 3. ¿Rescata un *schedule* decreciente lo que falla con $\eta$ constante?

Se re-corrieron con $\eta_t=\eta_0/(1+t)^p$, $p\in\{0.5,1.0\}$, mismo presupuesto de pasos
(3000), **el mismo campo y los mismos arranques** (reconstruidos desde la semilla de la fila),
dos grupos: los 49 casos que con $\eta$ constante **no se asientan** (ni punto fijo único ni
divergencia desde todo arranque: 15 ciclos, 14 acotados sin clasificar, 10 mixtos, 8
multiplicidad, 1 estancado, 1 caótico), y los 621 que **divergen desde todo arranque**.

**Un punto fijo es $b(p)=0$, no un incremento chico.** Con paso decreciente el incremento
$\eta_t\Vert b\Vert$ se achica solo, y el clasificador original llamaba «punto fijo» a todo
arranque cuyo paso se había apagado, y «ciclo» a todo arranque con
$\Vert p_t-p_{t-k}\Vert\le k\eta_t\Vert b\Vert$ chico. El clasificador actual exige
$\Vert b(p_{\text{final}})\Vert<10^{-2}$ para un punto fijo (el criterio de incremento a
$\eta=0.01$, así que con paso constante no cambia ningún punto fijo), y con paso decreciente
llama **estancado** a un arranque que no se mueve sin anular $b$.

| grupo | $p$ | estancado | diverge | multiplicidad | otro | arranques que divergen | arranques estancados |
|---|---|---:|---:|---:|---:|---:|---:|
| no se asientan (49) | 0.5 | 34 | 14 | 1 | 0 | 111/294 | 163/294 |
| no se asientan (49) | 1.0 | 48 | 0 | 1 | 0 | 6/294 | 270/294 |
| divergen (621) | 0.5 | 250 | 368 | 0 | 3 | 2412/3726 | 1307/3726 |
| divergen (621) | 1.0 | 584 | 37 | 0 | 0 | 309/3726 | 3410/3726 |

Con $\eta$ constante, 125 de los 294 arranques del primer grupo ya divergían: «no se asienta»
no quería decir «acotado».

**Lectura.** Con $p=1$ el paso decreciente detiene casi todas las trayectorias, y casi ninguna
en un punto fijo: 270 de 294 y 3410 de 3726 arranques terminan quietos con
$\Vert b\Vert\ge10^{-2}$. **Ningún** caso llega a un punto fijo único, y sólo uno a
multiplicidad confirmada. Lo que el *schedule* compra en un presupuesto finito es **quietud,
no asentamiento**: con $\sum_t\eta_t=\infty$ (que Robbins–Monro exige) una trayectoria que
escapa a velocidad $\eta_t\Vert V_i\Vert$ sigue escapando, sólo que logarítmicamente, y con
$\sum_t\eta_t<\infty$ se detiene donde esté. El barrido no da evidencia de que un *schedule*
decreciente rescate la acotación casi segura ni la unicidad de la estabilidad rápida.

**La versión anterior de esta sección decía lo contrario** —«rescata la acotación de forma
dramática… 59/70 en multiplicidad confirmada»— y era un artefacto del clasificador por
incremento, sumado a las semillas no reproducibles de arriba.

---

## 4. Barrido fino en $T$: ¿hay un umbral empírico limpio, y coincide con K.3?

Cuatro instancias fijas $(R,d,\text{estructura})$, $\eta=0.02$ fijo y pequeño, 24 valores
de $T/\text{umbral(K.3)}$ en escala logarítmica de 0.01 a 30, 8 arranques, 800 pasos:

- **$R=3,d=1$, aleatoria**: `diverge` de 0.01× a 10.6×, `limit_cycle` de 15× a 30×; sin
  transición hacia unicidad.
- **$R=5,d=2$, aleatoria**: `diverge` en 23 de las 24 muestras (un `bounded_unclassified`
  aislado en 0.33×), en todo el rango 0.01×–30× el umbral.
- **$R=10,d=5$, lectura atada** ($W_v=W_k$): acotado sin escape detectado
  (`bounded_unclassified`/`stalled`) para $T/\text{umbral}\le0.33$, y **`diverge` para
  $T/\text{umbral}\ge0.46$, sin excepción hasta 30×**.
- **$R=5,d=2$, one-hot**: `diverge` por debajo de 0.08×, acotado sin escape detectado entre
  0.11× y 0.65×, `diverge` limpio desde 0.92× hasta 30×.

**Ninguna de las cuatro instancias muestra una transición hacia `unique_fixed_point` al
cruzar el umbral K.3** (ni cerca de él, ni en ningún punto del rango de dos órdenes de
magnitud barrido). En las dos instancias donde SÍ hay una transición limpia (lectura
atada y one-hot), **va en la dirección contraria a la que predeciría el teorema del
régimen amortiguado**: subir $T$ por encima de $\sim 0.3$-$0.5\times$ el umbral K.3
empeora el resultado (de "acotado, sin escape detectado" a "divergencia limpia"), no lo
mejora. La lectura cualitativa es coherente con lo esperado del mecanismo: a $T$ alto el
softmax se acerca a la media no ponderada de las $V_i$, y si esa media es un vector no
nulo, $b(p)$ queda empujando de forma casi constante en esa dirección para casi todo
$p$ — el mismo mecanismo de "escape lineal" de §2, más pronunciado cuanto más uniforme
es el softmax.

**Esto es evidencia empírica directa en contra de la conjetura de que el mapa NO
amortiguado se vuelve por sí mismo una contracción por encima del umbral K.3** — ese
umbral se dedujo para el cableado *amortiguado* ($p_{t+1}=(1-\alpha)p_t+\alpha b(p_t)$,
Apéndice K.3), y el barrido no encuentra que transfiera al cableado aditivo real de la
Definición 1. Si un agente de análisis está intentando construir esa prueba de
contracción para el mapa aditivo, este barrido sugiere que no va a funcionar tal cual, al
menos no vía el mismo umbral — la señal empírica apunta más bien al revés.

---

## 5. Honestidad: límites de esta exploración

- **No es una prueba.** Es un barrido finito (720 combinaciones principales + 670 de
  *schedule* + 4×24 de frontera) sobre distribuciones concretas (gaussiana i.i.d. con
  escala $1/\sqrt d$, cuatro estructuras). Otras familias de parámetros (por ejemplo,
  $W_k, W_v$ con estructura de bajo rango, o $e_i$ correlacionados) podrían dar
  fracciones muy distintas.
- **"Caótico" aquí es un proxy crudo**: pendiente positiva de la regresión log-lineal de
  la distancia entre dos trayectorias vecinas en las primeras 80 iteraciones. No es un
  exponente de Lyapunov calculado correctamente (no hay reortogonalización tipo
  Benettin), y sólo se evaluó en trayectorias que ya habían sido descartadas como
  fijo/cíclico/lineal — una fracción pequeña del total (0.1% "chaotic" en el barrido
  final). **Distinguir "caos genuino" de "transiente muy largo que decae muy despacio"
  sigue siendo, en general, numéricamente ambiguo** con el presupuesto de pasos usado
  aquí; el detector de "escape lineal" y el de "convergencia lenta" (regresión log-lineal
  de incrementos) mitigan el problema para los dos casos más comunes que se encontraron,
  pero no lo eliminan para el 1.9% restante sin clasificar.
- **El umbral K.3 usado es el de la norma espectral exacta del draw concreto**, no una
  cota general — cambia con cada semilla. Esto es correcto para la pregunta que se hace
  (¿el umbral predice el comportamiento *de esa instancia*?) pero significa que "T/umbral
  = 5" en una fila y en otra no son directamente comparables en magnitud absoluta de $T$.
- **El barrido de arranques (6-8 por combinación) no es una cobertura exhaustiva de
  cuencas de atracción**; "unique_fixed_point" significa "los arranques muestreados
  coincidieron", no "está probado que es global". La sección de robustez de escala (§2)
  reduce, pero no elimina, esta preocupación.
- **La detección de ciclos límite** busca únicamente periodos enteros ≤30 con tolerancia
  fija; ciclos de periodo mayor, o cuasi-periódicos (toro invariante, coherente con la
  salvedad de la Proposición 12 del paper sobre equilibrios no aislados) caerían en
  "acotado sin clasificar" o "caótico" por el proxy de sensibilidad, no en su propia
  categoría.
- **Este documento no reemplaza el trabajo analítico** de ninguno de los dos agentes: es
  un mapa de qué observó un simulador concreto en una rejilla concreta, ofrecido como
  terreno común, no como veredicto.

---

## 6. Resumen para referencia rápida

| Pregunta del encargo | Respuesta empírica |
|---|---|
| ¿El simulador reproduce Observación 5 (R=2 repulsor) y el R=3 estable? | Sí, ambos, exactamente (§1). |
| ¿Qué fracción del espacio de parámetros converge a un único punto fijo? | ~6.9% del barrido principal (720 combinaciones); domina la divergencia (86.2%, en su mayoría escape lineal lento, no detectado a simple vista). |
| ¿Un *schedule* decreciente rescata la convergencia donde falla el paso constante? | **No.** Con $p=1.0$ detiene casi todas las trayectorias lejos de todo punto fijo (270/294 y 3410/3726 arranques terminan con $\Vert b\Vert\ge10^{-2}$); ningún caso llega a punto fijo único y uno solo a multiplicidad. Compra quietud, no asentamiento (§3). |
| ¿Hay un umbral empírico limpio en $T$, y coincide con la fórmula K.3? | No se observó transición hacia unicidad en ningún punto del rango barrido (0.01×–30× el umbral, 4 instancias). En 2 de 4 instancias sí hay una transición limpia, pero en la dirección **contraria** a K.3 (más divergencia al subir T, no menos). |

**Archivos**: script `analysis/h1_exploration.py` (cuatro fases, ver cabecera del
archivo); esta nota `sources/umbral-rapido-lento-barrido-numerico.md`. Ningún archivo bajo `coq/` ni
`manuscript/paper.md` fue tocado.
