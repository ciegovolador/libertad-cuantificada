# Roadmap de implementación (→ `analysis/`)

Consolidado (2026-07-03) de los bloques "próximos pasos" que vivían dispersos en
`sources/` (`formula-sc-transformers.md` §6, `caso-autovector-y-general.md` §5,
`automatas-celulares.md` §7; el §4 de `lewin-former-session.md` queda como registro
histórico). **Única fuente** del TODO de implementación: los anexos son exposición.

## 1. Lewin-former (PyTorch)

Dos `nn.Module`, loop adversarial alternado, dos teachers EMA.

- **Hiperparámetros:** `λ'` (identidad), `μ'` (norma), `η` (paso), `τ` (EMA),
  `R` (nº de regiones), `n, m, d` (dims).
- **Funciones a definir:** `p*` (estado-meta) y `e*` (atractores), MLPs aprendidos o
  fijos por experimento; máscaras de atención aprendidas como **barreras**.
- **Métricas:** `‖Δp‖ → 0` (distancia al equilibrio), entropía de atención
  (diferenciación del campo), divergencia student–teacher por lado, y `γ̂` (régimen).
- **Experimentos:** barrido `λ'/μ'` para reproducir socialización vs. liderazgo;
  multi-agente (varias personas, un entorno compartido).
- **Ruta algorítmica concreta (2026-08-28, respondiendo "qué DSA sirve," ver
  `sources/dsa-implementation-exploration-2026-08-28.md`)**: el certificado de
  estabilidad `ρ(D_xF) < 1` la estabilidad rápida sólo necesita el autovalor DOMINANTE, no el espectro
  completo — con `d` en el rango de una dimensión oculta real (768–4096+), una
  eigendescomposición completa es `O(d^3)`, cara para monitoreo continuo dentro del
  loop de entrenamiento. **Iteración de potencia** vía productos Jacobiano-vector
  (`torch.func.jvp`/`vmap`, sin materializar el Jacobiano completo) da la magnitud del
  autovalor dominante en `O(d)` por iteración — la pieza más directamente accionable
  para convertir la estabilidad rápida de "certificado abstracto" a "diagnóstico barato, ejecutable en
  vivo." Separadamente: la propia actualización Krasnoselskii-Mann,
  `x_{t+1}=(1-α)x_t+α·b(x_t)` (mecanizada en `KrasnoselskiiMannConvergence.v`/
  `BaillonHaddadSatiatedConvergence.v`), es YA un algoritmo en streaming (sólo el
  estado actual, sin historia) — si el loop de inferencia de la capa rápida real se
  parece a este paso (rama saciada), instrumentar ese loop DIRECTAMENTE como la
  iteración KM misma da `‖Δp‖ → 0` (la métrica ya elegida arriba) sin overhead de
  estructura adicional. Pesos de atención y trayectoria `θ_t` no necesitan estructura
  nueva — el tensor denso `[batch,heads,seq,seq]` de PyTorch y un resumen en streaming
  (EMA/buffer acotado, lo   que cualquier logger de entrenamiento ya hace) alcanzan.

- **Estado (2026-08-31): IMPLEMENTADO** en `analysis/lewin_former.py` (+
  `run_sweep.py`, `tests/test_lewin_former.py`). Los dos `nn.Module`, loop acoplado y
  teachers EMA están; el instrumento mide el RÉGIMEN como la ganancia de transmisión de
  identidad `|λ| = γ̂` (el mismo cruce de ganancia unitaria del paper), y el barrido
  `λ'/μ'` reproduce la tricotomía socialización / equilibrio / liderazgo. Diseño clave:
  el liderazgo NO es una explosión — la adopción de cultura en `E` es una **curva-S
  logística acotada** (capacidad de carga finita), y la competencia identidad-vs-norma
  da `|λ| ≈ λ' − μ'` en el punto fijo (cultura establecida iff `λ' > μ'`); el frente
  `|λ|=1` es el de socialización↔liderazgo. Herramientas: `run_sweep.py --axis lam|mu
  --out <json>`, y el mic-check de que `|λ|_medido ≈ λ' − μ'` confirma el instrumento.
  **Integración (2026-08-31):** el resultado vive ya en el paper (§4.6 "La instancia
  softmax, medida" — evidencia numérica, no teorema; nuevo ítem 10 en §6.1; problemas
  abiertos 1(b) y 8 marcados parcialmente resueltos para esta instancia; "Material
  suplementario") y en el documento web como un nuevo lab interactivo
  (`build_lewin_lab.py` → `artifacts/web/lewin-lab.html`, un rail stop en `nav_map.py`,
  registrado en `build_portada.py` y el orquestador), que reimplementa la EDO escalar en
  JS a la vez que cruza cada punto contra la referencia real del barrido. En el lab: tres
  regímenes (socialización/equilibrio/liderazgo) leídos de `|λ|=γ̂=g·λ'−μ'` (con
  `g=‖b_P‖` la magnitud del campo, deslizador propio; `g≡1` es el instrumento ciego,
  corregido 2026-09-11), curva-S acotada, y diagrama de fases `λ'×μ'` con la diagonal
  `u*=0` y el frente `|λ|=1`, ambos móviles con `g`.

## 2. Identidad y espectro (caso autovector vs. general)

- Medir la **dirección** de `p`: coseno con su teacher; coseno con el modo dominante
  de `E`.
- Barrer `λ'` y observar disolución vs. persistencia.
- **Valores singulares** de la atención por paso (no-normalidad → crecimiento
  transitorio); Lyapunov para el largo plazo.
- Conectar con los autómatas: gliders/osciladores = caso autovector (raro); sopa
  genérica = caso general.

## 3. Autómatas celulares

- Simulador de *Life*: seguir un glider frente a un eater; medir locomoción y `b→0`.
- AC elemental 1D: barrer las 256 reglas, clasificar la clase de Wolfram y
  relacionarla con `λ_L` y con `γ̂`; ubicar el borde del caos (regla 110, Clase 4).
- Conectar con el juego persona–entorno de `formula-sc-transformers.md`: un patrón
  aprendido (`P`) que maximiza su continuación en un tablero adversario (`E`).
- Protocolo de medición de `γ̂` en un AC: `automatas-celulares.md` §6.

## 4. Métrica de bisimulación del puente (abierto)

- Construir la **métrica de bisimulación** concreta para nuestro mapa: la distancia
  `d(F_CA, G_att(T))` como función de la temperatura `T` (Kantorovich/Wasserstein;
  Larsen–Skou 1991, Ferns–Panangaden–Precup 2004). A `T→0` debe anularse (semi-conjugación
  exacta); cuantificar cómo crece al descongelar. Fundamentos en `NUCLEO.md` §8 y
  `sources/bisimulacion.md`.

## 5. Preguntas teóricas abiertas (no implementación)

- **Alcanzabilidad vs. interpolación.** La interpolación de Lagrange da existencia de una
  regla que ajusta finitos pares condición→valor (`godel-lagrange-wittgenstein.md` §1); falta
  la versión fuerte: ¿cuándo la dinámica lleva la forma `C` a la forma-meta **como atractor**
  y la retiene? (reachability, más fuerte; abierta).
- **¿Dónde cae el marco como sistema formal?** El peldaño Turing-completo de la escalera de
  memoria (`bisimulacion.md` §2) sugiere que preguntas sobre el largo plazo del propio marco
  podrían ser indecidibles dentro de él (Gödel; `godel-lagrange-wittgenstein.md` §3). Trabajo
  futuro, no paso de carga.
- **Modificar el acoplamiento P/E** (2026-08-28, ver
  `sources/coupling-modification-exploration-2026-08-28.md` para el detalle completo).
  Cinco variaciones concretas del acoplamiento por atención mutua de la Definición 7,
  rankeadas por novedad/tractabilidad: **(d) acoplamiento no-miope** (dejar que
  `g_P` dependa de `θ_E` a través del equilibrio rápido, no sólo del estado congelado)
  es la más lista para atacar — la Proposición 6(iii) ya da el término que falta y el
  Lema 2(i) ya da `D_θx*` en forma cerrada, sólo falta ensamblar el teorema de
  comparación contra el Jacobiano miope de Teorema 1, más natural primero en el caso LQ
  ya cerrado (Proposición 9). **(c) acoplamiento con retardo** (P lee el estado de E de
  hace `k` pasos) es la más interesante SI funciona — ¿el retardo de observación induce
  una bifurcación de Hopf incluso en la rama saciada, donde la Observación 11 recién
  cerrada hoy da convergencia global incondicional para `k=0`? — pero cuesta más prueba
  nueva (la cocoercividad habría que re-derivarla para el mapa aumentado). Las otras
  tres ((a) lectura parcial/ponderada, (b) `T_P≠T_E`, (e) generalización a N jugadores)
  son de menor novedad o de horizonte largo, no próximos pasos.
