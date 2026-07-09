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
