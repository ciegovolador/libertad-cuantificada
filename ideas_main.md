contenido 

demostraciones con coq
migracion a clifford
produco bivectorial. automatas S/C
eml
combinaciones y permitaciones en el diccionarrio de tokens(complejidad combinatiria)
dependecia de caminos

agrega distancia de Levenshtein como diferencia entre p-p' y e->e' como distancias a los ideales o como medidaes de cambio 


en Automatas celulares, al alfabeto de tokens se va generando como una codificacion de su propia forma actual, la forma de su entorno, las variaciones en las formas se interpretan como reglas (ejemplo: en conway clasico p aprende las reglas a partir de sus variaciones de forma, de aca se demuesta que un still life no puede aprenderlas, velocidad constante, un glider si, quedan pendientes y como tal vez futuro trabajo, que figuras conocidas pueden aprender las reglas apartir de sus variaciones, cuales no y por que)



---

## Estado (revisado 2026-07-09, actualizado tras la reescritura completa de Coq y la
segunda/tercera pasada de Clifford)

- **demostraciones con coq** — ✅ **hecho (2026-07-09), reemplazando el estado anterior**:
  las 9 teorías en `coq/theories/*.v` fueron reescritas desde cero y **compilan de verdad**
  (0 `admit`), verificadas con `coq/check.sh` (jsCoq/WASM, sin sudo — ver `coq/README.md`).
  `FieldTheory.v`, `Pursuit.v`, `Continuation.v`, `SlowRuleGameLQ.v`, `Bisimulation.v` tienen
  demostraciones reales y completas; `Classification.v`, `PeriodicTable.v`,
  `ThreeReadingTable.v`, `SVDJacobianLyapunov.v` son taxonomía/datos, no teoremas. Se
  encontraron y corrigieron dos errores reales en el intento: un bug de la build de jsCoq
  (`ring` falla con división) y un error matemático genuino (`A_nonzero_iff` tenía el signo
  del umbral invertido). `coq/tests/*.v` **no** se tocó en esta pasada — asumir que tiene
  los mismos problemas que tenían las teorías hasta que alguien lo revise igual.
  `coq/TEST_SUMMARY.md` y `coq/README.md` están reescritos y son honestos sobre esto.
- **migración a clifford** — ✅ construido con tres resultados adicionales
  (revisión "postdoc advisor", 2026-07-09): `manuscript/paper.md` Apéndice D
  (Definición 10, Lema 3, Corolario 2, y ahora también **Proposición 12** — el bivector de
  la Reina Roja es retroalimentación pura del equilibrio rápido, nunca de los Hessianos
  congelados, con una cota real entre escalas — y **Proposición 13** — criterio exacto de
  estabilidad a `m=2`, `det J = det S + ‖B_A‖²`, cubriendo todo el caso LQ en cerrado) y
  `sources/algebra-clifford.md` §4.
- **producto bivectorial · autómatas S/C** — ✅ construido y generalizado (2026-07-09):
  Apéndice D, Proposición 9 (el bivector se anula en el límite AC, `T→0`) más
  **Proposición 14**, que muestra que la ortonormalidad de las claves no era necesaria
  (basta autodominancia de Gram) y da una cota exponencial y un umbral `T*` de
  conjugación exacta, fijados por la norma mínima del bivector de conflicto — la
  cuantificación que D.3 dejaba como candidata para la métrica de bisimulación.
  Adicionalmente, Apéndice E ganó una **Observación 5**: se intentó identificar el
  bivector de estados `b^P∧b^E` con el bivector de reglas `B_A` y **falla** en el caso LQ
  bajo las dos lecturas canónicas (contraejemplo explícito) — cierre negativo honesto de
  una pregunta que quedaba abierta.
- **eml** — ✅ descifrado (2026-07-09, aclarado por el usuario): "exponencial menos
  logaritmo", $\mathrm{eml}(x,y)=\exp(x)-\ln(y)$, un preprint muy reciente y **aún no
  revisado por pares** (Odrzywołek, 2026, arXiv:2603.21852) que propone generar todas las
  funciones elementales por composición de ese único operador. No es "auto-destilación
  EMA" (§2.2), era una idea distinta. Citado en el paper (Apéndice C, nota de pasada) sólo
  como curiosidad de vocabulario —el aparato del paper ya vivía en $\exp$/$\ln$—, sin
  ninguna carga argumental.
- **combinaciones y permutaciones en el diccionario de tokens (complejidad combinatoria)**
  — ✅ parcialmente cerrado (2026-07-09): conectado a la opcionalidad/*empowerment* (ver
  ítem nuevo abajo) vía la cota estándar de capacidad de canal, `𝔈≤ln|alfabeto|`. Sigue sin
  un resultado propio más allá de esa cota elemental.
- **dependencia de caminos** — parcialmente reencuadrado (2026-07-09): propuesto como
  percolación explosiva (Achlioptas, D'Souza y Spencer, 2009) sobre la frontera crítica del
  Apéndice B — abierto en paper §7 ítem 7, sin desarrollar. Sigue sin resultado.
- **distancia de Levenshtein entre `p→p'` y `E→E'`** (ítem del usuario, sin fecha) —
  evaluado (2026-07-09, `sources/automatas-celulares.md` §6b). No aplica al régimen
  **continuo** (§2–§4): ahí los estados son vectores reales, Levenshtein no está definido,
  y la distancia euclídea ya hace el trabajo. Donde **sí** aporta algo que Hamming no da es
  el régimen **discreto** (§6, AC): un lema elemental y probado (⊢) muestra que
  `d_L(x_t,x_{t+τ}) ≤ 2δ` para un patrón que se traslada `δ` celdas —**independiente del
  tamaño del patrón**—, mientras Hamming puede ser `Θ(tamaño)` para el mismo
  desplazamiento. Da una candidata precisa a "identidad conservada bajo locomoción" (lectura
  discreta de `λ'`) — el glider como caso mínimo. **No cerrado:** falta caracterizar qué
  patrones tienen esa cota acotada (portadores de forma) y cuáles no (osciladores que
  cambian de forma, sopas genéricas), y falta un `γ̂` basado en `d_L` que reemplace al de
  Hamming en §6. No promovido al paper todavía — vive sólo en `sources/`.
- **alfabeto de tokens generado por la propia forma en autómatas celulares** (ítem del
  usuario, sin fecha; fuente cruda `sources/aprendisaje-reglas-conway.md`) — parcialmente
  evaluado (2026-07-09): el caso *still life* está **ya cubierto**, no por un teorema nuevo
  sino por uno existente. Un still life es exactamente "sin excitación persistente" —no
  varía—, y la Observación 2 (`coq/theories/Pursuit.v`, no-identificabilidad: sin variar la
  variable de interés ningún estimador identifica el parámetro) da la razón formal de por
  qué no puede aprender nada de sí mismo: es el mismo argumento de no-introspección
  (`NUCLEO.md` §6), aplicado a un caso donde la variación es literalmente cero. Lo que
  **sigue sin desarrollar** es la traducción de ese argumento al escenario general que pide
  el usuario —caracterizar, para patrones conocidos (glider, blinker, pulsar, cañón GGG...),
  cuánta variación propia hace falta para identificar la tabla completa de la regla, y por
  qué unos alcanzan y otros no—; eso es trabajo futuro real, no cerrado por la observación
  anterior. Conecta también con `regla-forma-el-puente-ca.md`.

## Ítems añadidos por el usuario, 2026-07-09 (checkpoint, ver `sources/`)

- **disonancia entre reglas de P y E** (Plomp–Levelt 1965; Sethares 2005; origen:
  aatishb.com/dissonance/, sethares.engr.wisc.edu/ttss.html) — no desarrollado, requiere
  generalizar la Proposición 8 a frecuencias propias por jugador. Ver
  `sources/disonancia-reglas.md`.
- **opcionalidad como objetivo, no sólo "seguir jugando"** (empoderamiento: Klyubin, Polani
  y Nehaniv, 2005) — parcialmente construido: nota en paper §2.3, con la cota combinatoria
  de arriba. Ver `sources/complejidad-combinatoria.md` §4b.
- **`<s>`/`</s>` como extremos de entropía** (máxima incertidumbre / máxima certeza) —
  parcialmente construido: extensión de la lectura de §2.3 usando $H(w)$ ya definido en el
  Apéndice C.
- **observabilidad de `p`,`E`,`S`,`C` vía interpretabilidad mecanicista** (lente de
  Jacobiano / espacio-J, Gurnee et al. 2026; monosemanticidad, Bricken et al. 2023; marco
  matemático de circuitos, Elhage et al. 2021; trazado causal, Meng et al. 2022) — no
  desarrollado más allá de citarlos como puente instrumental faltante; nuevo ítem en paper
  §7 (ítem 8). ⚠ homónimo: el "espacio-J" de Gurnee et al. no es el `J=S_J+A` del paper.