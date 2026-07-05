# Lewin-former: Teoría de Campo (Lewin) → Arquitectura de Redes Neuronales

> Sesión exportada desde Claude.ai — 2026-07-02
> Propósito: contexto de diseño para implementar el modelo en Claude Code.
> **Nota (2026-07-03):** fuente primaria **cruda** `[L]`, con notación
> **pre-renombre**: usa `λ`/`μ` (canon: `λ'`/`μ'`), `g(p)`/`c(E)` (canon:
> `p*`/`e*`) y `s` para el nº de regiones (canon: `R`, porque `s` es la brecha).
> La reescritura canónica es `formula-sc-transformers.md`; ante divergencia, vale
> la canónica.

## 1. Punto de partida

Extrapolar la teoría de campo de Kurt Lewin (psicología social) a arquitecturas de redes neuronales.

**Base teórica:** B = f(P, E) — la conducta (B) es función de la persona (P) y su entorno psicológico (E). El "espacio vital" es un campo dinámico de fuerzas: valencias, tensiones, barreras, que se resuelve en cada momento presente (principio de contemporaneidad).

**Mapeos explorados:**
- **Redes de energía (Hopfield / Boltzmann):** el estado se mueve por un paisaje de energía hacia atractores ≈ locomoción hacia regiones de valencia positiva. Barreras de Lewin = barreras de energía. Conflictos aproximación-evitación = mínimos locales en competencia.
- **GNNs:** espacio vital como grafo de regiones; message passing = propagación de fuerzas; útil para dinámica grupal.
- **Energy-Based Models / predictive coding:** conducta como descenso de gradiente sobre F(P, E).
- **Transformers:** el mapeo elegido (ver §2).

## 2. Mapeo Transformer ↔ Lewin

| Componente transformer | Concepto lewiniano |
|---|---|
| Self-attention (pesos softmax) | Principio de contemporaneidad: solo pesa lo psicológicamente presente; distribución de fuerzas sobre el campo |
| Query | La persona (P): estado de necesidad, lo que busca |
| Keys | Propiedades del entorno (E) que determinan relevancia |
| QKᵀ | Valencia: afinidad persona-región. Mismo entorno + query distinta = campo distinto (subjetividad del campo) |
| Multi-head attention | Sistemas de tensión coexistentes (hambre, ambición, afiliación) que parcelan el campo de formas distintas |
| Capas sucesivas | Diferenciación progresiva del espacio vital |
| Residual stream (x + Δ) | Locomoción: posición en el espacio vital + fuerza aplicada |

**Limitaciones de la analogía (y sus fixes):**
- Sin dinámica temporal intrínseca → agregar recurrencia (el campo evoluciona en tiempo psicológico, no solo en profundidad de capas).
- Sin barreras duras (todo es accesible vía atención) → máscaras de atención aprendidas como barreras.
- Fuerzas lewinianas son vectoriales en espacio topológico, no distribuciones de similitud.

## 3. Arquitectura propuesta: juego adversarial con auto-destilación

### 3.1 Entidades

- **Persona:** vector `p ∈ ℝ^(1×n)`
- **Ambiente:** modelo `W ∈ ℝ^(n×m)` que genera regiones `E ∈ ℝ^(s×m)` (s regiones del campo)
- Ambos modelos se auto-destilan (teacher EMA de sí mismos).

### 3.2 Atención asimétrica (QKV)

```
Q = p · W_q                      # la persona proyecta su necesidad
K = E · W_k                      # regiones del ambiente como keys
V = E · W_v                      # contenido de cada región
b = softmax(Q Kᵀ / √d) · V       # conducta = resolución de fuerzas (1×d)
```

- `b` es un **desplazamiento** en el espacio vital, no una etiqueta.
- Nota de diseño: usar n = m vía W_q para que query y keys vivan en el mismo espacio → QKᵀ interpretable como afinidad persona-región.

### 3.3 Juego adversarial

Energía compartida `F(p, E)`:

- **Persona (min):** `L_p_task = ‖b − g(p)‖²` — reducir tensión: que la conducta acerque al estado-meta `g(p)`.
- **Ambiente (adversario):** `L_E_adv = ‖b − c(E)‖²` (minimiza que la conducta caiga en SUS atractores: normas, presiones, incentivos) — o directamente `max_E F`.

El ambiente no es pasivo: reorganiza sus valencias en respuesta a la locomoción de la persona. Dinámica grupal lewiniana como GAN.

### 3.4 Auto-destilación (doble)

Cada modelo mantiene una copia teacher (EMA de sus pesos):

- **Persona:** `L_p = L_p_task + λ · KL(π_student ‖ π_teacher)`
  - Interpretación: **identidad / estructura de personalidad**. λ alto = rigidez; λ bajo = fluidez/disociación.
- **Ambiente:** `L_E = L_E_adv + μ · KL(E_student ‖ E_teacher)`
  - Interpretación: **cultura / norma institucional**. μ alto = ambiente conservador; μ bajo = campo volátil.

### 3.5 Loop por paso t

1. `E_t` genera el campo (K, V) dado el estado previo del juego.
2. `p_t` emite Q, atiende, produce conducta `b_t` y se mueve: `p_{t+1} = p_t + η · b_t` (residual = locomoción).
3. Ambos actualizan pesos adversarialmente, cada uno regularizado contra su teacher (KL).
4. Teachers se actualizan por EMA: `θ_teacher ← τ·θ_teacher + (1−τ)·θ_student`.

### 3.6 Propiedades emergentes esperadas

- El equilibrio del juego no es "ganar": es un punto fijo de balance de fuerzas = **cuasi-equilibrio estacionario** de Lewin.
- Las dos destilaciones compiten en escalas de tiempo:
  - `μ ≫ λ`: la persona se adapta más rápido que la norma → **socialización**.
  - `λ ≫ μ`: el ambiente se pliega al individuo → **liderazgo / cambio social**.
- El ciclo lewiniano *unfreeze → move → refreeze* = bajar μ, dejar correr el juego, subir μ.

## 4. Pendiente / próximos pasos para implementación

- [ ] Pseudocódigo → implementación PyTorch: dos `nn.Module` (Persona, Ambiente), loop adversarial alternado, dos teachers EMA.
- [ ] Definir `g(p)` (estado-meta de la persona) y `c(E)` (atractores del ambiente): pueden ser MLPs aprendidos o fijos por experimento.
- [ ] Máscaras de atención aprendidas como barreras (regiones inaccesibles del campo).
- [ ] Hiperparámetros clave: `λ, μ, η (paso de locomoción), τ (EMA), s (nº regiones), n, m, d`.
- [ ] Métricas: distancia a equilibrio (‖Δp‖ → 0), entropía de atención (diferenciación del campo), divergencia student-teacher en cada lado.
- [ ] Experimentos sugeridos: barrido λ/μ para reproducir socialización vs. liderazgo; simulación multi-agente (varias personas, un ambiente compartido).
