# Roadmap del proyecto (2026-08-28)

Disparado por `reviews/research-audit-2026-08-28.md` — una auditoría externa fresca que
llegó justo después de una sesión de cuatro pasadas de `/full-project-audit` cerrando
gaps de Coq pequeños, y que dice, en efecto: "eso ya rindió lo que tenía que rendir; lo
que falta es otra cosa." Este documento no reemplaza `analysis/ROADMAP.md` (que sigue
siendo la única fuente del TODO de implementación técnico) — lo enmarca, junto con las
cuatro exploraciones pedidas el mismo día (`coupling-modification`, `dsa-implementation`,
`player-agency-coupling-modification`, `didactic-dsa`, todas en `sources/`), en un plan
legible de qué sigue.

## ELI5 — de qué trata todo esto

Este proyecto mide **libertad** con dos números, para cualquier sistema de dos jugadores
que se afectan mutuamente (una persona y su entorno, dos jugadores de un juego, incluso
un modelo de IA "prestando atención" a algo):

1. **¿Puedo cambiar el mundo?** — un número, `γ`, que dice qué tan fuerte reacciona el
   entorno a lo que yo hago. Si `γ` es chico, tengo margen de maniobra; si es grande, el
   entorno me devuelve todo lo que intento, y no logro nada nuevo.
2. **¿Puedo seguir siendo yo mientras lo intento?** — otro número, `|λ|`, que dice si,
   después de una sacudida, vuelvo a mi forma o me deshago (exploto, oscilo sin control,
   me quedo pegado sin poder reaccionar). Si `|λ|<1` vuelvo a mi forma; si `|λ|≥1`, no.

La idea que conecta todo el trabajo técnico (álgebra lineal, teoría de juegos, un poco
de cálculo, y sí, un formalizador de pruebas, Coq, para no confiar en "me parece que
está bien") es que **estos dos números se pueden calcular literalmente en la atención
de un transformer** — la misma arquitectura detrás de los modelos de lenguaje de hoy —
porque la atención *es*, matemáticamente, el mismo objeto que un modelo clásico de
psicología social (el "campo" de Kurt Lewin, `B=f(P,E)`, conducta como función de
persona y entorno). Un autómata celular (como el Juego de la Vida) resulta ser el caso
límite de esa misma fórmula cuando la "temperatura" llega a cero. Nada de esto es
matemática nueva por sí sola — el propio paper lo dice: "cada resultado formal... es
elemental." Lo que no existía antes es la definición que conecta todo eso de punta a
punta, y el marco para medirlo en sistemas reales.

## 1. Qué dijo la revisión, y qué tensión abre con la sesión de hoy

`reviews/research-audit-2026-08-28.md` es honesta y específica: el marco es genuino, el
paper está maduro, los 112 archivos Coq (0 `Admitted`) son un esfuerzo de verificación
real — pero **la formalización Coq ya pasó el punto de valor marginal**. Cada `Qed.`
nuevo verifica matemática conocida, no produce matemática nueva; lo genuinamente nuevo
sería medir `γ`/`|λ|` en un modelo real, algo que **todavía no existe**.

Vale decirlo sin adornos: esta misma sesión, antes de leer esa revisión, hizo exactamente
cuatro rondas de `/full-project-audit` cerrando gaps pequeños de Coq (Observación 11
ambas ramas, Observación 12, Observación 5, Observación 14) — precisamente el patrón que
la revisión nombra como rendimientos decrecientes. La cuarta ronda, por su cuenta, ya
había llegado a "no queda nada nuevo que valga la pena" (0 hallazgos) — así que la
revisión y la propia auditoría de hoy convergen en el mismo veredicto de forma
independiente, no porque una haya copiado a la otra. Eso es una señal fuerte: **pausar
la caza de gaps de Coq como actividad default de sesión**, no porque esté mal seguir
cerrando algo específico que bloquee otra cosa, sino porque ya no es, por sí sola, la
mejor inversión del tiempo.

## 2. Los cuatro ejes de trabajo que siguen

### 2.1 Validación empírica — el eje que la revisión marca como más valioso

`analysis/ROADMAP.md` §1 ya especifica el "Lewin-former" (dos `nn.Module`, loop
adversarial, *teachers* EMA, métricas `‖Δp‖→0`/entropía/`γ̂`) — **nunca construido**.
Hoy se agregó la ruta algorítmica concreta que faltaba
(`sources/dsa-implementation-exploration-2026-08-28.md`): iteración de potencia para el
certificado de estabilidad `ρ(D_xF)<1` (barato, `O(d)` por iteración, viable dentro del
loop de entrenamiento — no eigendescomposición completa `O(d^3)`), y la observación de
que la propia iteración de Krasnoselskii-Mann es ya, por construcción, un algoritmo en
streaming — si el loop de inferencia real se parece al paso de descenso de la rama
saciada, instrumentarlo directamente da `‖Δp‖→0` sin overhead nuevo. **Este es el ítem
de mayor prioridad del roadmap entero.**

### 2.2 Legibilidad — la sugerencia de la revisión, no ejecutada todavía

La revisión (§5.3) sugiere una versión más corta del manuscrito (4573 líneas hoy): los 4
definiciones + 2 casos trabajados + Teorema 1 + el mapa de la estabilidad rápida como cuerpo principal,
con los apéndices completos como material suplementario — ya es, en espíritu, la
estructura que el propio paper usa (ver el separador "El paper termina acá" antes de los
apéndices, `manuscript/paper.md` ~línea 1154). **No ejecutado todavía** porque
`manuscript/paper.md` no se toca sin pedir permiso primero (regla del proyecto) y porque
una restructuración de esta escala es una decisión de alcance, no un fix — queda como
ítem a decidir explícitamente, no como trabajo ya hecho.

### 2.3 Direcciones de investigación nuevas — modificar el acoplamiento P/E

Pedido directamente hoy, no derivado de la revisión
(`sources/coupling-modification-exploration-2026-08-28.md`): cinco variaciones del
acoplamiento por atención mutua de la Definición 7, rankeadas. **Actualizado, mismo
día — dos de las cinco ya atacadas, no sólo rankeadas:**

- **Acoplamiento no-miope: CERRADO e INTEGRADO al paper.** `coq/theories/
  CouplingNonMyopicLQ.v` prueba, caso LQ, que el juego reducido (no-miope) puede ser una
  silla exactamente donde el juego miope es estable sin ambigüedad — región completa
  `α_fast<-1 ∨ β_fast>1`, no sólo un testigo. Integrado vía `source-integration` como
  **`Corolario 2bis`**, junto al Corolario 2 existente (Apéndice K.9). 9 `Qed`, 0
  `Admitted`, en `sources/coq-verification-table.md` y §6.4.
- **Acoplamiento con retardo: PARCIALMENTE atacado — la mitad LQ saciada está integrada al paper (raíces 13ª pasada, certificado 19ª pasada; ver Actualización abajo). Dos mitades:**
  `coq/theories/DelayedCouplingLQ.v` responde, para $k=1$ (juego de persecución-evasión
  LQ, Proposición 9), la pregunta que este documento dejaba abierta: NO hay bifurcación
  de Hopf — el retardo enlentece la convergencia (`|αβ|^{1/4}` en vez de `|αβ|^{1/2}` por
  paso) pero no rompe la estabilidad, mismo umbral `|αβ|<1`. 4 `Qed`, identidad matricial
  real pura (`M1^4=αβ·I`, sin números complejos).
  **Segunda mitad, encontrada por una sesión concurrente trabajando el mismo hilo en
  paralelo (revisada e incorporada, no re-hecha)**: `coq/theories/
  SatiatedDelayedCouplingLQ.v` responde la pregunta MÁS DIFÍCIL que este documento
  dejaba explícitamente sin tocar — ¿el retardo rompe la convergencia GLOBAL
  incondicional que la rama saciada (Observación 11) da para $k=0$? Reducción LQ fiel a
  la Definición 1 ($p_{t+1}=p_t+\eta b_t$, $b=-\nabla\phi$): el retardo tampoco encoge la
  región admisible ahí (mismo umbral $0<\rho<1$ para $k=0$ y $k=1$, vía Schur-Cohn sobre
  el par traza/det, sin importar existencia de autovalores), pero SÍ cambia el TIPO del
  modo marginal en el borde compartido $\rho=1$: autovalor real $-1$ (ciclo-2) en $k=0$
  vs. el par complejo-conjugado $\pm i$ SOBRE el círculo unitario en $k=1$ — la firma
  lineal Neimark-Sacker/discreto-Hopf, apareciendo en el MISMO borde, no antes. 16 `Qed`,
  0 `Admitted`, verificado por esta sesión (`check.sh` código 0, no sólo confiado).
  **Entre las dos mitades**: la respuesta linealizada completa a la pregunta original de
  este documento es "no, el retardo no rompe la convergencia en ningún caso LQ atacado —
  ni persecución-evasión ni saciada — pero cambia cualitativamente CÓMO se pierde la
  estabilidad en el borde." La re-derivación de cocoercividad NO LINEAL para el mapa
  aumentado sigue siendo el trabajo genuinamente más duro, no intentado en ninguna
  mitad. **General-$k$ CERRADO, pero sólo para la mitad de cruce puro**
  (`coq/theories/GeneralPureDelayGeneration.v`, "simplificar generalizando" — patrón
  propio de este proyecto): para cualquier recursión de retardo puro (sin término
  propio), `x(n(m+1)+r)=b^n·x(r)`, un solo argumento por inducción en el CONTEO DE
  GENERACIONES, no en `m` — cubre toda longitud de retardo a la vez. Verificado por
  separado que esto NO cubre la recursión de la mitad saciada (tiene término propio no
  nulo); ese general-$k$ sigue abierto, sin buffer de historia todavía. **Ninguna mitad
  integrada al paper todavía.** **Conexión encontrada, no escrita todavía**: el hallazgo
  discreto Neimark-Sacker de la mitad saciada (§7) es un objeto DISTINTO del coeficiente
  exacto de Hopf continuo que Apéndice K.1 deja explícitamente sin resolver ("no
  resuelto aquí", líneas 2897/3554 de `paper.md`) — pero la ruta discreta resultó ser
  mucho más tratable que la continua, que lleva sin cerrarse toda la vida del proyecto.
  Vale la pena preguntar si la ruta discreta ofrece un atajo al problema continuo — no
  investigado, sólo señalado.

  **Actualización (12ª–14ª pasadas, mismo día, revisión posterior completa)** — el estado
  de este bloque avanzó en las tres direcciones. (i) El general-$k$ de la mitad saciada,
  que aquí se daba por abierto "sin buffer de historia", quedó **CERRADO** en
  `coq/theories/SatiatedDelayedGeneralK.v` (12ª pasada; pares complejos autocontenidos
  $Cplx=\mathbb R\times\mathbb R$ + apretón por desigualdad triangular inversa): mismo
  umbral $0<\rho<1$ para todo $k\ge1$, raíces sobre el círculo exactamente en $\rho=1$
  (firma Neimark-Sacker discreta), y con margen explícito de perturbación de $\rho$
  (Observación 11bis trasplantada al parámetro escalar,
  `satiated_delay_general_k_root_inside_perturbed`). (ii) "Ninguna mitad integrada al
  paper todavía" quedó obsoleto: la mitad saciada se **integró** en la 13ª pasada
  (párrafo "Retardo en la observación" tras Observación 11 + nota §6.4). El mismo
  análisis cerró en **negativo** la conexión señalada abajo: el atajo discreto→coeficiente
  de Hopf continuo no existe en esta reducción — el término cúbico del toy LQ es
  idénticamente cero (Verdict §9 de la exploración), así que no hay nada que ofrecer al
  $c_3$ de K.1 desde el canal LQ. (iii) La "re-derivación de cocoercividad" que este
  bloque daba como no intentada tiene ahora su respuesta mecanizada para $k=1$ (14ª
  pasada), pero NO como cocoercividad: el mapa aumentado no es un mapa gradiente
  (`augmented_map_not_gradient`, Jacobiana simétrica sólo si $\rho=-1$) — el análogo
  correcto es un **certificado de Lyapunov discreto**
  (`coq/theories/SatiatedDelayLyapunovK1.v`, 18 `Qed`, `check.sh` código 0; pasada de
  cierre: definitud $V\ge0$ y presupuesto finito mecanizados, 13→18): decremento
  exacto por paso $V_{t+1}=V_t-4\rho(1-\rho)d_t^2$, presupuesto telescópico **exacto**
  $\sum_{t=0}^{N}d_{t+1}^2=\bigl(V(d_1,d_0)-V(d_{N+2},d_{N+1})\bigr)/(4\rho(1-\rho))$, y
  **contracción uniforme de dos pasos** $V_{t+2}\le\bigl(1-2\rho^4(1-\rho)\bigr)V_t$ (tasa
  sobre pares de pasos, no por paso — el decremento de un paso sólo ve $d_t^2$).
   **19ª pasada, integrado al paper** (decisión explícita del usuario, revirtiendo la cautela de
   la exploración §12): el párrafo "Retardo en la observación" (Apéndice K.13) enuncia ahora
   el certificado (decremento exacto, definitud $V\ge0$, presupuesto finito multiplicado, contracción
   de dos pasos con tasa geométrica $\theta=1-2\rho^4(1-\rho)$; forma cerrada $k=1$ con la general-$k$
   declarada abierta), la nota §6.4 (◐) lo refleja (18 `Qed`) y el conteo agregado se refrescó (21916→22070).
   **20ª pasada, mismo día (no integrado al paper todavía)**: `coq/theories/SatiatedDelayLyapunovK2.v`
   mecaniza la primera instancia en forma cerrada más allá de $k=1$ —el mapa $d_{t+1}=(1-\rho)d_t-\rho d_{t-2}$
   admite $V_2(a,b,c)$ (3 variables) con decremento exacto por paso `delay_map_lyapunov_decrement2`,
   conservación exacta en $\rho=1$ `delay_map_lyapunov_conserved2_rho_eq_one`, definitud `lyapunov_two_lower_nonneg`
   (exceso de cuadrados libre de división) y telescopado `delay_map_lyapunov_energy_telescoping2`, 7 `Lemma`,
   0 `Admitted`, `check.sh` código 0; el patrón general-$k$ queda derivado a mano (verificado simbólicamente
   para $k\le15$) pero su inducción en Coq no se intenta — mismo estatus exploratorio que `SatiatedDelayedGeneralK.v`.
   Sigue
  genuinamente abierto: la re-derivación NO LINEAL a nivel de potencial completo (esta
  respuesta es la reducción LQ de un canal, no la Observación 11 general) y la forma
  cerrada de Lyapunov para general-$k$ (el certificado es 2-dimensional).
- **Nueva pregunta, hoy mismo — agencia del jugador, no rediseño del marco**
  (`sources/player-agency-coupling-modification-2026-08-28.md`): ¿puede P o E modificar
  su propio acoplamiento usando SÓLO sus propios grados de libertad ya existentes
  ($W_q,W_k,W_v,T$), sin rediseñar el juego? Hallazgo más fuerte: **lectura hacia atrás
  gratis de `Corolario 2bis`** — si P mantiene `α_fast≥-1` y E mantiene `β_fast≤1`,
  NINGUNO de los dos dispara la silla unilateralmente, sin cooperación ni conocimiento
  del parámetro del otro. **Cerrado, mismo día**: `unilateral_safety` en
  `CouplingNonMyopicLQ.v`, una línea de consecuencia de lo ya probado. También:

  subir `T` o achicar `‖W_k‖` mata el canal de "ruteo selectivo" del acoplamiento pero
  NO el de "paso directo de valor" (vía `W_v`) — son dos canales genuinamente separados,
  no dichos en el paper; y jugar no-miope de verdad no es realmente unilateral (necesita
  `D_xF`, que depende de ambos jugadores, Lema 2) — pero la Proposición 10 (sondeo de dos
  niveles, hoy `∅` en Coq) ya es la herramienta correcta para estimarlo, conexión nueva.

### 2.4 Labs web — auditoría y un fix real, no una reescritura

Auditado hoy contra `DESIGN.md` (arquitectura de tokens compartida vía `site.css`,
adopción de Fraunces/DM Sans, uso del sistema de 3 acentos) — en general sólido, la
revisión independiente ya lo calificó de "no stubs, fully functional." Un hallazgo real
y corregido: `--verdict-escape` usado directamente como color de texto/borde fallaba
WCAG AA en modo claro (1.80:1, necesita 4.5:1) — el mismo tipo de bug que el proyecto ya
había corregido una vez para el veredicto verde, no replicado para el rojo/escape.
Arreglado en `site.css` y en las 8 páginas que lo usaban (`--verdict-escape-text`, ver
`DESIGN.md` Decisions Log 2026-08-28). No se encontró una lista larga de pulido
pendiente — la mayoría de lo que un audit superficial sugeriría ya está hecho (log de
decisiones de 2026-07-31: WCAG AA, targets táctiles de 44px, fallback de canvas,
`prefers-reduced-motion`, breakpoints responsivos).

### 2.5 DSA como herramienta didáctica — extiende 2.1, no lo reemplaza

Pedido explícitamente como una ADICIÓN a la exploración empírica de 2.1, no un
reemplazo (`sources/didactic-dsa-exploration-2026-08-28.md`). El hallazgo central: lo
empírico y lo didáctico no son pistas separadas — la iteración de potencia (ya elegida
en 2.1 por ser barata) **es también** la animación correcta para enseñar el certificado
de estabilidad: una flecha-vector estabilizándose visualmente hacia una dirección
dominante, reusando la infraestructura de animación (`CanvasLoop.js`) que los 12 labs ya
tienen. Tres huecos reales confirmados por grep, no supuestos: **(a)** `γ` y `|λ|` —el
propio par central del paper— nunca aparecen juntos en ningún lab (`sc-lab.html` tiene
`γ` 26 veces, `|λ|` cero); **(b)** `Corolario 2bis` (cerrado hoy) no tiene ninguna forma
visual, aunque `reglas-lab.html` ya tiene exactamente los controles `(α_fast,β_fast)`
que necesitaría un mapa de calor superpuesto de silla-vs-estable; **(c)** la estructura
de bivector/Clifford (Apéndice L) sigue sin cobertura interactiva — confirmado, mismo
hueco que la exploración anterior ya había encontrado. Rankeado por cuánto de "toda la
teoría" conecta cada propuesta: el panel combinado `(γ,|λ|)` primero (reusa dos cálculos
ya cerrados), después el mapa de calor de `Corolario 2bis` (más nuevo, más atado a hoy
pero más angosto), después la cobertura de bivector (real pero desconectada de la
sesión de hoy específicamente).

## 3. Qué NO hacer por default

Ni la revisión ni la auditoría de hoy piden parar del todo el trabajo de Coq —
`sources/coq-verification-table.md` sigue teniendo celdas `∅` genuinamente abiertas
(diferenciar *softmax*, Proposición 9(i)/(vi), realizabilidad combinatoria de la
Observación 10, ensamblaje completo de K.14). Pero cerrarlas **no debería ser la
actividad default de la próxima sesión** sólo porque `/full-project-audit` puede
encontrar candidatos — la propia cuarta pasada de hoy ya demostró que ese pozo está,
por ahora, seco. Un gap de Coq vale la pena cerrarlo cuando bloquea algo de los ejes
2.1–2.3, no porque exista. **Nota, para que esto no lea como contradicho por 2.3**:
`CouplingNonMyopicLQ.v`/`DelayedCouplingLQ.v` no son una recaída en el patrón de
`/full-project-audit` — no vinieron de una auditoría cazando celdas `∅`, vinieron de un
pedido directo del usuario de explorar una dirección de investigación nueva (2.3), y el
primero se integró de verdad al paper (`Corolario 2bis`), no quedó como fila más de una
tabla. Ese es exactamente el caso "bloquea/sirve a un eje 2.1–2.3" que la regla permite.
