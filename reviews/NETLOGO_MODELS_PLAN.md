# Plan: modelos interactivos "tipo NetLogo" para los conceptos del paper

Fecha: 2026-07-11. Documento de decisión y alcance — **no** implementa nada.
Pedido original: "NetLogo models for each concept of the paper, to run on the wasm
engine, goal: visually probe and understand each concept."

---

## 1. Veredicto técnico

**Recomendación: simulaciones propias en vanilla JS + canvas, una página HTML
autocontenida por modelo, siguiendo exactamente el patrón de `analysis/build_ac_lab.py` →
`artifacts/web/ac-lab.html`. Ningún motor NetLogo real, ningún WASM.**

Evidencia investigada, opción por opción:

### Opción A — NetLogo Web (oficial, CCL Northwestern): descartada

- NetLogo Web **no es WASM**: es el compilador Tortoise (NetLogo → JavaScript vía
  Scala.js/GWT). Compilar modelos localmente exigiría el toolchain Scala/sbt, que este
  repo no tiene ni quiere (contrasta con jsCoq, que se vendorea pre-compilado por
  `npm install`).
- Sí existe una salida sin toolchain: el botón **"Export: HTML"** de netlogoweb.org
  produce un único archivo autocontenido con runtime + modelo embebidos. Pero cada
  export pesa **~5 MB** (reportado en netlogo-devel), y el runtime se duplicaría en cada
  uno de los ~5 modelos planeados: ~25 MB de artefactos para dinámicas que caben en
  200 líneas de JS cada una. Además el paso de export depende de un servicio web
  externo, no de un `build_*.py` reproducible — rompe la convención "todo artefacto se
  regenera desde analysis/".
- El lenguaje NetLogo (turtles/patches/links) está pensado para **colectivos de agentes
  sobre una grilla**. Los conceptos de este paper son casi todos **sistemas dinámicos de
  baja dimensión** (una brecha escalar, un vector iterado por una matriz 2×2, un plano
  de fases θ ∈ ℝ²). El paradigma turtle/patch no aporta nada ahí; lo único genuinamente
  "ABM" del paper (los autómatas celulares) **ya está construido** en ac-lab.html sin
  ningún motor.

### Opción B — agentscript u otra librería ABM ligera en JS: descartada

- agentscript (agentscript.org, backspaces/agentscript) es minimalista y con semántica
  NetLogo, pero se distribuye como **módulos ES** (npm/CDN). Los módulos ES son
  exactamente la restricción que golpeó a `build_coq_web.py`: los navegadores los
  bloquean sobre `file://` (sin origen válido). Habría que inlinear/bundlear —trabajo
  extra para evitar una dependencia que, de nuevo, modela colectivos de agentes que el
  paper no tiene.
- Adoptarla contradiría la política explícita de la casa ("pure vanilla JS/canvas, no
  dependencies, self-contained — same policy as build_web.py", docstring de
  build_ac_lab.py), que ya evitó deliberadamente librerías de simulación de AC.

### Opción C — simulaciones propias vanilla JS/canvas: elegida

- **Funciona desde `file://`** con doble click, sin banner de advertencia ni servidor
  local — a diferencia de la página Coq, cuya restricción dura (ES modules + Worker ⇒
  sólo http) está documentada en su docstring. Ninguna dinámica del paper necesita
  Worker ni WASM: son iteraciones de mapas 1D–4D a 60 fps, triviales para el hilo
  principal.
- **Cero dependencias, cero build-toolchain**: cada `build_*.py` sólo escribe un HTML,
  como build_ac_lab.py. Tema claro/oscuro por variables CSS ya resuelto (copiar el
  bloque `:root`/`data-theme` de ac-lab.html).
- Costo real: escribir ~150–300 líneas de JS por modelo. Es menos trabajo que vendorear
  y adaptar cualquier motor.

**Sobre "wasm engine"**: en este repo, "correr sobre el motor WASM" significa lo que hace
`artifacts/web/coq/` — un kernel real vendoreado, con la restricción http:// declarada.
Para estos modelos no existe ningún kernel que valga ese costo: NetLogo Web ni siquiera
es WASM, y las dinámicas no lo necesitan. Se cumple el objetivo del usuario ("probar
visualmente cada concepto") con la interpretación *NetLogo-style* que el propio repo ya
acuñó en ac-lab.html.

---

## 2. Inventario de conceptos

Leído: Resumen accesible, §1–§6 completos, Apéndices A–K (D, E, G, H, I en detalle).

| Concepto | Sección | Decisión | Qué se manipula/observa | Por qué vale (o no) la pena |
|---|---|---|---|---|
| Campo y conducta: B=f(P,E) = atención softmax | §2.1–2.2, Def. 1–2, Obs. 1, Ap. C | **INCLUDE** | Arrastrar regiones e_i y la persona p en el plano; slider T; ver valencias α_i, pesos w_i, vector conducta b y la trayectoria p_{t+1}=p_t+ηb | La identidad "campo lewiniano = atención" es la base de todo; ver los pesos redistribuirse al mover p/e_i/T construye una intuición que la fórmula no da |
| Libertad-de-meta: tricotomía Zenón/cinta/Reina Roja | §3, Def. 3–4, Obs. 2, Prop. 2, Fig. 1 | **INCLUDE** | Persecución viva: slider de esfuerzo v y curva de reacción u(v) editable (γ); ver la brecha s(t); botón "sondear" que ejecuta el test de dos niveles y estima γ̂ | El corazón conceptual del paper ("la libertad no se siente; se mide"): sentir la no-identificabilidad —a v constante Zenón y Reina Roja se ven idénticos— y luego romperla sondeando es la demo perfecta |
| Libertad-de-continuación: iteración vectorial, autovalores, caso bilateral | §4.1–4.4, Def. 5, Prop. 3–4, Cor. 1 | **INCLUDE** | Matriz E 2×2 editable (o slider γ para el caso bilateral a=1); nube de vectores iterada; autodirecciones y ρ superpuestos; los 6 destinos del Corolario 1 al mover γ, incluida la oscilación de γ<0 | "Absorción/preservación/amplificación" y "más ayuda no es más libre" (γ<−1 escapa oscilando) son cinéticos por naturaleza; la tabla del Cor. 1 se vuelve obvia viéndola |
| Juego lento de reglas, caso LQ: convergencia/ciclo/escape, Reina Roja de reglas | §4.5 (Teo. 1, Prop. 7–8, Def. 9, Cor. 5) | **INCLUDE** | Sliders a₀, c₀; plano de fases θ=(θ_P,θ_E) con el flujo −Jθ animado + capa rápida x en miniatura; lectura viva de c₀−a₀ vs. el umbral 2, tr J, ‖A‖, ω; botón "sondear reglas" (Obs. 7 / Prop. 17) | Es el resultado central del paper y tiene forma cerrada exacta — el caso ideal para un modelo: el usuario cruza el umbral c₀−a₀=2 y ve el Nash volverse inalcanzable (la espiral no cae). También hace visible S_J+A: el ciclo exige rotación |
| Puente AC↔atención a T→0 | Ap. I, Prop. 5, Prop. 14 | **INCLUDE** | AC 1D *blando*: la misma regla de ac-lab pero por softmax con slider de temperatura T; ver el diagrama espacio-tiempo nítido↔difuso, y el umbral T* donde el redondeo recupera la regla exacta | ac-lab.html ya cubre el AC duro (no re-construir eso); lo que falta y sólo una simulación muestra es el *descongelamiento*: el AC clásico como esquina T=0 de la atención |
| Test de dos niveles / prueba de Wald | §3.2, Prop. 2 | SKIP (propio) | — | Se integra como botón "sondear" dentro de los modelos 2 y 4; no amerita página propia |
| Auto-destilación λ′, μ′ (teacher EMA) | §2.2 | SKIP | — | Parámetro de diseño sin teorema propio; aparece como slider opcional en el modelo 1 si acaso |
| Λ vs ρ, el filo x±x³ | §4.3, Ap. B | SKIP (inset) | — | El contraste del filo (mismo λ=1, destinos opuestos) cabe como mini-inset de dos curvas en el modelo 3; no da para modelo |
| Bivector de Clifford / conflicto (grado 2) | Ap. D | SKIP | — | Es un cambio de vocabulario (D lo dice: A de Bendixson = bivector, salvo isomorfismo); su contenido dinámico —‖A‖, rotación— ya se ve en el modelo 4. Visualizarlo aparte no agrega nada a los captions del paper |
| Acoplamiento κ=b^P b^E (Ap. E) | Ap. E | SKIP | — | Propuesta explícitamente no demostrada, con identificaciones refutadas por el propio paper; animar una conjetura induciría a leerla como resultado |
| Clasificación teoría-independiente, 6 destinos | Ap. H, Def. 6 | SKIP | — | tabla-periodica.html ya existe y es el formato correcto para un mapa epistémico (⊢/~/≈/∅/—); los destinos *vivos* ya aparecen en los modelos 3 y 4 — basta cross-linkear cada celda demostrada al modelo que la exhibe |
| AC elemental 1D y Game of Life | Ap. I, H.3, §2.1, Ap. G | SKIP (hecho) | — | **Ya construido**: ac-lab.html cubre las 256 reglas y Life con presets del paper. No duplicar |
| Vida como secuencia ⟨s⟩…⟨/s⟩ | Ap. G | SKIP | — | Es una lectura, no una dinámica; nada que correr |
| Demostraciones (Ap. F) / Coq | Ap. F | SKIP (hecho) | — | Ya cubierto por artifacts/web/coq/ (jsCoq); las desigualdades no se "corren" |
| Escalera de memoria / irreducibilidad | Ap. I.2, I.5 | SKIP | — | Teoremas citados (Turing, Cook); no hay parámetro que girar |

**Conclusión del corte: 5 modelos nuevos, no 15.** El paper tiene muchas proposiciones
pero pocos *diales*: γ, T, (a₀,c₀), la matriz E. Cada modelo incluido posee un parámetro
continuo cuyo cruce de umbral cambia el destino cualitativo — eso es lo que una
simulación enseña y una ecuación no. Todo lo excluido es (a) ya construido (ac-lab,
tabla-periódica, Coq), (b) una prueba/definición sin dial, o (c) una propuesta no
demostrada que no debe escenificarse como resultado.

---

## 3. Plan de ejecución

Referencias de complejidad: **small** ≈ ac-lab.html (un canvas, controles simples);
**large** ≈ build_coq_web.py (integración de motor — ninguno de estos lo es).

### Modelo 1 — `campo-lab.html`: el campo es atención (§2, Def. 1–2, Obs. 1)
- **Manipula**: arrastra p y 4–8 regiones e_i en un canvas 2D; sliders T y η; toggle
  "reemplazo vs. residual" (la salvedad (i) de la Prop. 5).
- **Observa**: barras de pesos w_i en vivo (el softmax como competencia por atención),
  flecha de conducta b, trayectoria de p; con T→0 la atención colapsa a la región argmax
  (anticipa el modelo 5); una barrera es w_i→0, visible.
- **Legibiliza**: Definición 1–2, Observación 1, la entropía H(w) del Ap. C.
- **Complejidad**: medium (drag & drop + layout de paneles).

### Modelo 2 — `meta-lab.html`: persecución y γ (§3, Def. 3–4, Obs. 2, Prop. 2)
- **Manipula**: slider de esfuerzo propio v (en vivo, durante la corrida); selector de
  curva de reacción u(v) — lineal con pendiente γ ajustable, más presets Zenón (γ<1),
  cinta (γ=1), Reina Roja (γ>1), ayuda (γ<0); ruido on/off.
- **Observa**: animación 1D perseguidor/meta + gráfico de la brecha s(t); panel "lo que
  se siente" (ṡ actual — idéntico entre regímenes a v constante) vs. "lo que se mide";
  botón **Sondear** que corre el test de dos niveles y muestra γ̂ = 1 + Δṡ/Δv con su
  veredicto libre/filo/cautivo.
- **Legibiliza**: Definiciones 3–4, Observación 2, Proposición 2, Figura 1.
- **Complejidad**: small.

### Modelo 3 — `continuacion-lab.html`: seguir siendo uno mismo (§4.1–4.4, Prop. 3–4, Cor. 1)
- **Manipula**: dos pestañas (patrón tabs de ac-lab). **(a) Autovalores**: matriz E 2×2
  editable o presets (contracción, expansión, rotación neutra, cizalla ρ=1 con bloque de
  Jordan); **(b) Bilateral**: slider γ ∈ [−2, 2] con a=1 (Cor. 1).
- **Observa**: (a) nube de vectores iterada por E, autodirecciones superpuestas, ‖p_t‖
  en log — disolución/preservación/explosión; (b) trayectoria (v_t, u_t) recorriendo los
  6 destinos del Corolario 1, incluida la oscilación amortiguada/creciente de γ<0
  ("más ayuda no es más libre"). Inset del filo: x±x³ con el mismo λ=1 (Ap. B).
- **Legibiliza**: Definición 5, Proposición 3–4, Corolario 1, la asimetría de §4.4.
- **Complejidad**: medium.

### Modelo 4 — `reglas-lab.html`: el juego lento LQ (§4.5, Teo. 1, Prop. 7–8, Def. 9, Cor. 5)
- **Manipula**: sliders a₀, c₀ (restringidos a |a₀c₀|<1); condición inicial θ(0) por
  click en el plano de fases; velocidad; botón **Sondear reglas** (protocolo de la
  Prop. 17: perturba θ eje por eje, reestima Ĵ y Â).
- **Observa**: plano de fases θ=(θ_P,θ_E) con la trayectoria de la EDO lenta θ̇=−Jθ
  animada; miniatura de la capa rápida (x_P,x_E) reequilibrándose (dos escalas visibles);
  panel en vivo: c₀−a₀ vs. umbral 2, tr J, det J, ‖A‖, ω, veredicto
  convergente/ciclo/escape con la etiqueta **Reina Roja de reglas** cuando corresponde
  (Def. 9); Cor. 5: al subir ρ=√|a₀c₀|→1 sobre la rama de ciclo, ver ω dispararse.
- **Legibiliza**: el resultado central completo — Teorema 1, Proposición 7 (S_J+A: sin
  parte antisimétrica no hay rotación), Proposición 8, Definición 9, Corolario 5,
  Observación 7 (en reposo, convergente y Reina Roja son indistinguibles).
- **Complejidad**: medium (el más rico; toda la matemática está en forma cerrada en la
  Prop. 8, así que el JS es corto).

### Modelo 5 — `ac-blando-lab.html`: el AC a temperatura T (Ap. I, Prop. 5 y 14)
- **Manipula**: regla 0–255 (mismos presets que ac-lab), slider T (de ~2 a 0), toggle
  "redondear salida" (la lectura de la Prop. 14).
- **Observa**: diagrama espacio-tiempo del AC blando (celdas en escala de grises =
  b(T) ∈ [0,1]) que se **nitidiza** al bajar T hasta coincidir con el AC duro; indicador
  del umbral T* por debajo del cual el redondeo reproduce la regla exacta; comparación
  lado a lado duro/blando desde la misma semilla.
- **Legibiliza**: Proposición 5 (semi-conjugación en el límite), Proposición 14, el
  problema abierto 2 de §5 (la métrica de bisimulación a T>0, mostrada como divergencia
  creciente entre las dos columnas).
- **Complejidad**: small/medium (reusa el motor 1D de ac-lab con softmax por celda).

**Orden sugerido de implementación**: 2 → 4 → 3 → 1 → 5 (del más barato y más central al
más decorativo). Cada modelo enlaza al paper (`index.html#seccion`) y viceversa; agregar
los 5 enlaces a la fila de herramientas donde hoy están ac-lab y coq.

---

## 4. Convención de nombres

Siguiendo el precedente `analysis/build_ac_lab.py` → `artifacts/web/ac-lab.html`
(un script por artefacto, contenido estático embebido en el .py, cableado en
`build_all.sh`):

| Script | Artefacto |
|---|---|
| `analysis/build_campo_lab.py` | `artifacts/web/campo-lab.html` |
| `analysis/build_meta_lab.py` | `artifacts/web/meta-lab.html` |
| `analysis/build_continuacion_lab.py` | `artifacts/web/continuacion-lab.html` |
| `analysis/build_reglas_lab.py` | `artifacts/web/reglas-lab.html` |
| `analysis/build_ac_blando_lab.py` | `artifacts/web/ac-blando-lab.html` |

Sufijo `-lab` compartido con ac-lab: identifica la familia "playground interactivo".
Todos los HTML copian el bloque de tema (variables CSS + toggle + localStorage
`libertad-theme`) de ac-lab.html para consistencia visual y de comportamiento. Ninguno
necesita servidor: doble click sobre el archivo alcanza, sin el banner http:// de la
página Coq.
