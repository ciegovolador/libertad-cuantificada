src: nota de trabajo (derivación)
title: La fórmula S/C formalizada con transformers (atención + juego adversarial)
o/: Claude Code

# De S/C a un transformer

Nota **intermedia**. Deriva, paso a paso, cómo `libertad₀ = S/C = (V·N)/C` se realiza
como una computación de **atención**, y cómo dos de esas computaciones —persona y
entorno— forman el juego adversarial que se auto-destila. Expande `../NUCLEO.md` §0–§2 y
`lewin-former-session.md`. Notación canónica; referencia base: Vaswani et al. 2017
(`bibliografia.md` §5).

---

## 1. La fórmula de origen

La libertad de origen es **subjetividad sobre condiciones**. La subjetividad es lo que las
cosas valen para el agente *según lo que necesita* —valores por necesidades—:

$$S = V \cdot N, \qquad \text{libertad}_0 = \frac{S}{C} = \frac{V \cdot N}{C}.$$

- `N` = **necesidad**: qué busca el agente.
- `V` = **valores**: qué ofrece cada región del entorno.
- `C` = **condiciones**: qué gatea la relevancia (lo que compite y normaliza); la **codificación de lo material** —*world model*, capacidades / tool-calling, "hardware"— (ver `bibliografia.md` §10). `V·N` (subjetividad) se cuantifica con embeddings (*word2vec*).

Esta cantidad es, formalizada, la **conducta** del agente en un instante; la libertad
*madura* (dinámica) es `1-γ` y aparece recién con el juego (§5).

## 2. De la fórmula a la atención (la persona)

Sea la persona un estado `p` y el entorno un conjunto de `R` regiones `e_1,…,e_R`. Tres
proyecciones lineales realizan los tres factores:

$$Q = W_q\, p \ \ (\text{necesidad } N), \qquad K_i = W_k\, e_i \ \ (\text{condiciones } C), \qquad V_i = W_v\, e_i \ \ (\text{valores } V).$$

La **valencia** de la región `i` es la afinidad necesidad–condición, una forma bilineal:

$$\alpha_i = Q\, K_i^{\top} = (W_q\, p)(W_k\, e_i)^{\top}.$$

Ahora la clave. La conducta es

$$b = \sum_i \frac{\exp(\alpha_i/\sqrt{d})}{Z}\, V_i = \operatorname{softmax}\!\Big(\frac{Q K^{\top}}{\sqrt{d}}\Big) V, \qquad Z = \sum_j \exp(\alpha_j/\sqrt{d}).$$

Esto **es** `(V·N)/C` —una **identidad**, no una analogía—, bajo **dos convenciones de
notación** que redefinen el producto y la división del eslogan (no son el producto y el
cociente ordinarios):

| en la fórmula | en la atención |
|---|---|
| numerador `V·N` (subjetividad `S`) | valores `V_i` ponderados por la afinidad necesidad–condición `exp(α_i)` — es decir, valores pesados por la necesidad |
| denominador `C` (condiciones) | la **partición** `Z = Σ_j exp(α_j)`: la suma de las condiciones que compiten |
| la división `S / C` | la **normalización** softmax (dividir por `Z` = dividir por las condiciones presentes) |

En concreto, `V·N` denota el **numerador sin normalizar** `S = Σᵢ exp(⟨N,Cᵢ⟩/√d)·Vᵢ` (los
valores agregados por la afinidad necesidad–condición, **no** un producto escalar), y `/C`
denota la división por la **partición** `Z = Σⱼ exp(⟨N,Cⱼ⟩/√d)` (**no** un cociente lineal).
Con esas dos convenciones la igualdad es exacta:

$$(V\cdot N)/C \;=\; S/Z \;=\; \operatorname{softmax}\!\Big(\frac{QK^{\top}}{\sqrt d}\Big) V \;=\; b.$$

Sólo el **primer paso** —parsear `(V·N)/C` como `S/Z`— es convención; de ahí en más es
álgebra exacta (definición de softmax). Las condiciones `C` intervienen **dos veces por un
solo softmax** —en los pesos del numerador y, contraídas a escalar, en el denominador
`Z = Z(C)`—: son **una sola** cantidad leída de dos formas, no dos (por eso la lectura
ingenua `(V·Q)/K` es falsa, y además dimensionalmente incoherente). La conducta

$$p_{t+1} = p_t + \eta\, b_t$$

es un **vector de transformación** (el *output* del agente, como el de un LLM) aplicado por
locomoción residual. *Nota de diseño (de `lewin-former-session.md`):* tomar `n = m` vía
`W_q` para que `Q` y `K` vivan en el mismo espacio hace `QK^{\top}` interpretable como
afinidad persona–región.

### 2b. Cuatro lecturas equivalentes de la misma computación

`(V·N)/C = S/Z = softmax(QKᵀ/√d)·V` se lee, término a término, en cuatro vocabularios. Las
identidades son exactas: `softmax` = distribución de **Gibbs**, `Z` = **función de partición**
(= la evidencia `p(y)` bayesiana), `b` = **media posterior** = **promedio térmico**, y
`𝓕 = −ln Z` = **energía libre**. La columna predictiva es el **caso base** (la atención como
un ciclo de percepción); la inferencia activa (actuar para que el mundo coincida con la
predicción) es el entorno-jugador de §3 y el acoplamiento `γ`.

| componente | `(V·N)/C` (campo) | atención (Vaswani) | codificación predictiva (Friston) | física estadística |
|---|---|---|---|---|
| necesidad/consulta | `N` | query `Q=W_q p` | **prior**/predicción | campo aplicado (sesga energías) |
| condiciones | `C` | keys `K=W_k eᵢ` | hipótesis/datos | **microestados** `i` |
| valores | `V` | values `W_v eᵢ` | consecuencia de la hipótesis | **observable** `Oᵢ` |
| afinidad | `αᵢ=⟨N,Cᵢ⟩` | `QKᵢᵀ` | (log)verosimilitud | energía `−Eᵢ` (`Eᵢ=−αᵢ`) |
| escala | `√d` | escalado `1/√d` | precisión | **temperatura** `T=√d` |
| pesos | `wᵢ=e^{αᵢ/√d}/Z` | softmax | **posterior** `p(i\|·)` | **Boltzmann** |
| numerador `S=V·N` | `Σᵢ e^{αᵢ/√d}Vᵢ` | numerador sin normalizar | evidencia×valor | `Σᵢ e^{−Eᵢ/T}Oᵢ` |
| división `/C` | `Z=Σⱼ e^{αⱼ/√d}` | normalizador softmax | **evidencia** `p(y)` | **partición** `Z`; `𝓕=−ln Z` |
| conducta `b=S/Z` | `(V·N)/C` | `softmax(QKᵀ/√d)V` | **media posterior** (percepto) | **promedio térmico** `⟨O⟩` |
| actualización | `p+η·b` (residual) | conexión residual | actualizar prior / **inferencia activa** | relajación al equilibrio |

⚠ Homónimo: `𝓕=−ln Z` (energía libre) ≠ `F` (combustible = costo de aprendizaje) ≠ `Φ`
(energía-potencial). Ver `cuadro-comparativo-teorias.md` §4 y paper Apéndice C.

## 3. El entorno como segundo transformer

La **misma** construcción, con roles simétricos, modela al entorno: `E` tiene sus propias
proyecciones y produce su propia conducta `b_E`, arrastrando sus atractores `e*`. Son **dos
matrices que se leen mutuamente**; `B = f(P,E)` es la función conjunta. Lectura: `P` = el
agente consciente (la necesidad que consulta), `E` = el campo o el inconsciente (que
también valora, necesita y responde).

## 4. El juego adversarial y la auto-destilación

De `lewin-former-session.md` §3, en notación canónica. Cada modelo mantiene un *teacher*
(copia lenta EMA de sí mismo) y se regulariza contra él:

$$\theta_{\text{teacher}} \leftarrow \tau\,\theta_{\text{teacher}} + (1-\tau)\,\theta_{\text{student}}.$$

- **Persona** (minimiza tensión, conserva identidad):
  $$L_P = \lVert b - p^{*} \rVert^2 + \lambda'\, \mathrm{KL}(\pi_{\text{student}} \Vert \pi_{\text{teacher}}),$$
  con `p*` el estado-meta y `π` la distribución de atención. `λ'` = **identidad**: `λ'` alta
  = rigidez de sí; `λ'` baja = fluidez / disociación.
- **Entorno** (adversario: atrae la conducta a sus atractores, conserva la norma):
  $$L_E = \lVert b - e^{*} \rVert^2 + \mu'\, \mathrm{KL}(E_{\text{student}} \Vert E_{\text{teacher}}).$$
  `μ'` = **norma / cultura**: `μ'` alta = ambiente conservador; `μ'` baja = campo volátil.

Comparten una energía `Φ(p, E)`; el paso `t` es: `E` genera el campo `(K,V)` → `p` atiende
y emite `b` → ambos actualizan pesos adversarialmente, cada uno regularizado contra su
teacher → los teachers avanzan por EMA. Las escalas de tiempo dan los desenlaces:
`μ' ≫ λ'` = **socialización**; `λ' ≫ μ'` = **liderazgo** (`../NUCLEO.md` §7).

## 5. Del juego escalar al operador

El acoplamiento escalar `γ = du/dv` (persecución) es la reacción de `E` al esfuerzo de `P`.
En el **límite ideal**, la persona es un autovector del entorno, `E p = λ p`, con `λ = λ'`
(la **identidad**; cuánto `E` la preserva en su dirección — el autovalor `λ` coincide con la
`λ'` de la auto-destilación en el punto fijo). Ahí los regímenes van por el módulo de `λ` (`ρ` = máx del
módulo): `< 1` absorbe (socialización), `= 1` preserva (filo del caos, juego infinito), `> 1`
amplifica (liderazgo).

Pero ese límite es **raro**: casi ningún `p` es autovector (ver `caso-autovector-y-general.md`).
Acá está la razón de la implementación: la **doble atención** (§2–§3) representa la acción de
`E` sobre *cualquier* `p` —general, no-normal, no-lineal—, y la **destilación** (§4) *defiende*
una dirección aproximada. En el caso general `λ'` es la **rigidez de esa defensa** (identidad
como esfuerzo), no un autovalor; el espectro aparece sólo al linealizar la atención en un
punto (y para el efecto por-paso se miran **valores singulares**, no autovalores). La
libertad-de-meta es el margen escalar `𝓛 = 1-γ`; la libertad-continuación es sostener la
propia dirección (módulo de `λ` `= 1` en el límite ideal).

## 6. Hiperparámetros y métricas (→ `analysis/`)

Especificación para una implementación PyTorch (dos `nn.Module`, loop adversarial alternado,
dos teachers EMA):

- **hiperparámetros:** `λ'` (identidad), `μ'` (norma), `η` (paso), `τ` (EMA), `R` (nº de
  regiones), `n, m, d` (dims).
- **funciones a definir:** `p*` (estado-meta) y `e*` (atractores), MLPs aprendidos o fijos
  por experimento; máscaras de atención aprendidas como **barreras**.
- **métricas:** `‖Δp‖ → 0` (distancia al equilibrio), entropía de atención (diferenciación
  del campo), divergencia student–teacher por lado, y `γ̂` (régimen).
- **experimentos:** barrido `λ'/μ'` para reproducir socialización vs. liderazgo;
  multi-agente (varias personas, un entorno compartido).

Referencias: Vaswani et al. 2017 (atención); fuente de diseño `lewin-former-session.md`.
