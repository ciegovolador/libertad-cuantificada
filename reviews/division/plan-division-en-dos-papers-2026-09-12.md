src: veredicto del árbitro de la auditoría completa (`sources/auditoria-completa-2026-09-12.md`
     §1) y el mapa de secciones de `manuscript/paper.md` (5984 líneas, 2026-09-12).
title: División en dos papers en inglés — decisión DIFERIDA. Qué va a cada uno, qué se corta,
       qué falta para cada sumisión, y por qué no se hace todavía.
o/: Claude Code (sesión 2026-09-12)

## 0. Estado: diferido (decisión del usuario, 2026-09-12: «log and defer»)

La auditoría concluyó *reject* en la forma actual para una revista top de matemáticas, con
aliento a resometer **dos** papers separados en inglés de 20–30 páginas. Este documento fija
el plan con detalle suficiente para ejecutarlo más adelante sin rederivar nada. **No se ha
tocado `paper.md` por esto**: `paper.md` sigue siendo la fuente única en español y el lugar
donde se hace la ciencia; los dos papers serían **derivados** (nuevos archivos bajo
`manuscript/`, con su propio `build`), no una reescritura destructiva.

## 1. Por qué no ahora

1. `paper.md` es el sustrato compartido con la sesión concurrente y con Claude Science; una
   división es una operación de semanas con muchos sitios movidos — el riesgo de pérdida
   (regla del 09-06: auditoría por oraciones tras cada movimiento) es alto mientras haya dos
   editores vivos.
2. Hay un ítem científico previo que cambia qué entra en el núcleo: cerrar el eslabón de
   vector-cálculo (Jacobiano puntual → cotas de μ,β sobre la bola) o su alternativa por
   ε-red. Con eso, «Teorema 1 para la instancia con certificado» entra como teorema y no
   como medición, y el paper 1 gana su resultado principal.
3. La traducción sólo tiene sentido sobre un texto congelado.

## 2. Paper 1 — «Local stability of the slow game of rules under attention» (dinámica)

Revista objetivo: *Dynamic Games and Applications* o *Journal of Nonlinear Science*
(alternativa: *SIAM J. Applied Dynamical Systems* si el eslabón de §1.2 se cierra).
Extensión: 20–30 páginas. Idioma: inglés.

**Contenido (de `paper.md`, con líneas del 2026-09-12):**
- Preliminares: Definición 1 (campo de atención, l. 160–263) + identidad
  fluctuación-disipación $D_pb=(1/T)\,\mathrm{Cov}_w(V,C)W_q$; Definición 7 (juego lento,
  K.4 l. 3029+); las hipótesis de la estabilidad rápida en θ, la estabilidad rápida local, las otras tres hipótesis del puente tal como quedaron el
  2026-09-12.
- Un jugador: Obs. 10 (gradiente syss atado, K.13 + G.12), Obs. 7/8/9 (signo de
  $\mathrm{Cov}_w(V,C)$: repulsor en $V=C$ y en una bola, K.23/K.25), Obs. 11 (rama saciada,
  Baillon–Haddad/Opial).
- Dos jugadores saciados (K.13 + los Coq del 09-11): cierre local monótono-cocoercivo sobre
  bola con certificado (`MonotoneGameClosesH1OnBall.v`, `BanachOnInvariantBall.v`,
  `PerturbedBaillonHaddad.v`), EMA (`EmaObservationNeverDestabilizes.v`), retardo
  (`DelaySignAxis.v` + nativos), **T_c = σ_min(C)** y la ley de amplitud
  (`SharedIdentityCriticalTemperature.v`, `SymmetricExpansionIsInstability.v`),
  multiestabilidad (`SharedRepertoireSwapSymmetry.v`).
- Juego lento: Lema 2 (K.15), **Teorema 1 bajo la estabilidad rápida local** (K.7/K.17), Prop. 7 (Bendixson,
  K.18), Prop. 9 + Cor. 2 (LQ, K.19–K.20), Obs. 6 / Prop. 10 (sondeo, K.21–K.22).
- Puente iterado→EDO: Hecho 5 + K.14 (*tracking*) como corolario aparte con sus hipótesis.
- Un párrafo de «qué es clásico» (MVT, Gelfand, Lyapunov, Banach, Jury, Bendixson,
  Baillon–Haddad) — sin numerar como resultados.
- Coq: un párrafo + tabla en suplemento (no el inventario de §6.4).

**Se corta:** §2.1 (eslogan/Lewin), §2.3 (LifeGPT), §3 (γ, Prop. 2: a preliminares),
§4.1–4.3 (Prop. 3/4: a preliminares), §4.4 (life2vec), §5/§6.1/§6.4 (auto-resúmenes),
Apéndices C, D, E, H, I, M, L.1–L.2, K.9 «cadena proverbial», K.11, todas las «Ancla
intuitiva», el vocabulario «libertad» → «dos márgenes de estabilidad».

**Lo que le falta para sumisión (bloqueantes):**
1. ~~Eslabón Jacobiano→bola~~ **Reducido el 2026-09-12** (`JacobianBoundsOnBallGiveMonotoneCocoercive.v`):
   queda escribir en el paper los dos hechos de análisis que el archivo toma como hipótesis —el
   promedio de segmento del Jacobiano (TFC) y $L_{DG}\le16R_c^3$ (tercer cumulante)— con su
   derivación de una página; el certificado cierra 24/24 sin muestreo en la bola.
2. Enunciar la instancia softmax de dos jugadores **dentro** del paper como objeto principal
   (hoy vive en K.13 y en el script).
3. Derivación de la ley de amplitud $a^2\approx1-\sigma_{\min}^2/T^2$ (reducción 1-D) o
   dejarla como conjetura con la medición.
4. Traducción + 20–30 páginas.

## 3. Paper 2 — «Attention over the hypercube is a noise operator: which rules survive
rounding» (AC / análisis booleano)

Revista objetivo: *Physica D*, *Journal of Cellular Automata* o *Artificial Life*.

**Contenido:** Prop. 1 (AC = atención a $T\to0$, G.11), Prop. 16 (claves no ortonormales),
Apéndice L.3–L.4 (el grado 2 se anula en el límite; robustez incondicional para reglas
lineales: atención sobre $\{\pm1\}^n/\sqrt n$ = operador $T_\rho$ de Bonami–Beckner con
$\rho=\tanh(1/(nT))$, Prop. 21(i); Cor. 6: reglas separables no balanceadas fallan; Obs. 16:
Jacobiano $=(1-\rho^2)/\sqrt n\,T_\rho D_l\phi$), F.1–F.5 (puente exacto, escalera de
memoria, Wolfram heurístico, existencia ≠ alcanzabilidad, irreducibilidad), F.6/F.6.1
(LifeGPT como instancia numérica: nueve recolecciones, temperaturas de fusión) con
`SoftmaxGatherMargin.v`, `ContentBlindHeadCannotComputeLife.v`,
`SingleSoftmaxHeadCannotComputeLife.v`, `NearHardHeadCovarianceBound(Vec).v`.

**Lo que le falta (bloqueantes):**
1. Clasificación completa de qué reglas de $n$ bits sobreviven al redondeo a todo $T$, en
   las dos direcciones y en $n$ general — hoy la ida está para reglas lineales y la vuelta
   es conjetura (§5 ítem 11b); L.4 no está mecanizado en $n$ general (§6.4).
2. Separar «la regla en los MLP» (LifeGPT) de la construcción de una cabeza de la Prop. 1:
   son dos mecanismos; el paper debe decirlo desde el resumen.
3. Traducción.

## 4. Qué queda en `paper.md` y no va a ninguno (segunda ola o libro)

Lewin y la lectura psicológica (§2.1, §3.2 «la libertad no se siente, se mide»), life2vec
(§4.4), Apéndices C (tres lecturas), D (vida como secuencia), E (clasificación
teoría-independiente), H (puentes propuestos), I (glosario), M (Clifford, conjetura), K.11
(Reina Roja medida), y la tabla de apuestas de §5 como documento de método. Es material del
libro («zapatos de goma») y de un paper de marco (*Entropy* / *Complexity*), no de una revista
de matemáticas.

## 5. Procedimiento cuando se ejecute

1. Congelar `paper.md` (commit) y abrir `manuscript/paper-1-slow-game.md` y
   `manuscript/paper-2-noise-operator.md` como **extractos**, nunca moviendo texto fuera de
   `paper.md`.
2. Por cada resultado extraído: copiar enunciado + demostración + fila de verificación;
   correr `analysis/audit_information_loss.py` contra el extracto para ver qué dependencias
   (definiciones, lemas) faltan — la pérdida aquí es la señal de qué importar, no un error.
3. Renumerar desde cero en cada extracto y recomputar el mapa desde el archivo (STYLE §XVI).
4. Traducir al final, sobre el extracto congelado; mantener los nombres de archivos Coq.
5. Guardas: los conteos de §6.4 y `test_paper_numbers_match_artifacts.py` siguen sobre
   `paper.md`; los extractos necesitan su propia guarda de cifras (copiar el test).

## 6. Decisión pendiente

- ¿Se ejecuta la división, y cuándo? (Recomendación: después de cerrar §2.1 del paper 1, no
  antes.)
- ¿Paper 1 va a *DGA*/*JNS* con la instancia como medición certificada, o se espera al
  eslabón para *SIADS*?
- ¿El paper 2 incluye LifeGPT (F.6) o sólo la teoría (L.4 + F.1–F.5)?
