src: síntesis (destilado del paper §4.5)
title: Etapa 4 — el juego lento de las reglas: teorema de estabilidad local
o/: Claude Code

# Etapa 4: el juego de dos escalas de tiempo

Nota de referencia del resultado central de la **etapa 4** (reglas distintas que co-cambian).
Destila `manuscript/paper.md` §4.5. ⚠ **Estado:** resultado **local**, con un ejemplo exacto
verificado a máquina. Primera revisión de pares independiente (referee 2026-07-06/07):
Teorema 1 corregido (la equivalencia con positivo-estabilidad es sólo para estabilidad
**exponencial**, no para estabilidad simple — ver §2); Hecho 5 (la reducción de Borkar)
verificado en detalle contra la literatura primaria y confirmado tal como estaba enunciado
(§2); el enlace con Mazumdar–Ratliff–Sastry 2020 acotado a lo que realmente se prueba (§4).
Persisten como abiertos: la estabilidad rápida/la acotación casi segura para la instancia softmax libre, dinámica
lenta global (§5). Pasos constantes está cerrado desde 2026-08-08 (paper Apéndice K.14;
`sources/umbral-rapido-lento-tracking-pasos-constantes.md`): el iterado real rastrea la
EDO lenta, condicional a la estabilidad rápida local y uniforme, no a la estabilidad rápida global.

## 1. El sistema (dos escalas de tiempo)

- **Capa rápida (estados, reglas `θ` fijas).** `x_{t+1} = F(x;θ)` — el mapa acoplado de §2 con
  las reglas congeladas. **la estabilidad rápida**: para cada `θ` tiene un equilibrio `x*(θ)` global y
  asintóticamente estable (`ρ(D_xF)<1`). Prop. 4 da sólo el certificado **local**; la
  globalidad es un supuesto extra, declarado.
- **Capa lenta (reglas).** `θ ← θ − η_s·g(x,θ)`, `η_s ≪ η`, con `g` el **gradiente parcial
  miope** (cada jugador deriva su propia energía libre `𝓕_X = −ln Z_X` en su propia regla, al
  estado congelado). La **atención mutua** = `𝓕_P` depende del estado del otro jugador: los
  gradientes se acoplan.
- `∇_{W_v}𝓕_X = 0` (Obs. 3): bajo `−ln Z` la capa lenta sólo reescribe `(W_q, W_k)`; `W_v` no
  aprende de la sorpresa.

## 2. El teorema (local)

- **Reducción (Hecho 5, importado — Borkar 1997/2008):** con separación de escalas y la estabilidad rápida, el
  iterado lento sigue la EDO `θ̇ = −ḡ(θ)`, donde `ḡ` es el **pseudo-gradiente** del juego (en
  general **no** es un gradiente: es un juego, no un descenso). Precisión verificada
  2026-07-07 (referee): la conclusión "converge a un conjunto invariante internamente
  encadenado-transitivo" **no** exige que esa EDO tenga un equilibrio globalmente estable —
  cubre por diseño ciclos límite y órbitas neutras (mecanismo: pseudo-trayectoria asintótica,
  Benaïm 1999; Borkar–Meyn 2000). Se triangularon fuentes secundarias independientes antes de
  aceptarlo (Yaji–Bhatnagar, arXiv:1611.05961, restatement explícito de la reducción
  clásica). Existe una generalización 2025 (Borkar, *Stochastic Processes and their
  Applications* 190:104759) que releva la unicidad del equilibrio **rápido**; no es la que
  hace falta acá, porque la estabilidad rápida ya la exige.
- **Puntos estacionarios = Nash diferencial** (necesario, no suficiente; Prop. 6).
- **Teorema 1 (demostrado, autocontenido salvo un paso):** en `θ*` con Jacobiano del juego
  `J = Dḡ(θ*)`:
  - `J` **positivo-estable** (`min Re spec J > 0`) ⇒ estabilidad **exponencial local** (prueba
    por la ecuación de Lyapunov `AᵀP+PA=−I`);
  - algún `Re λ < 0` ⇒ inestable (paso importado: Khalil 2002);
  - `min Re λ = 0` ⇒ **inconcluso** (el filo, declarado — como `x±x³`).

## 3. La Reina Roja de reglas, hecha precisa

- **Prop. 7 (Bendixson 1902):** con `J = S_J + A` (simétrica `S_J` + antisimétrica `A`), todo
  autovalor tiene `Re λ ∈ [λ_min(S_J), λ_max(S_J)]` y `|Im λ| ≤ ‖A‖`. Corolarios: `S_J ≻ 0` ⇒ estable
  (ningún `A` adversario desestabiliza un núcleo cooperativo definido positivo); la **rotación
  exige `A ≠ 0`**; `tr S_J < 0` ⇒ inestable (certificado computable).
- **La "Reina Roja de reglas" (conjetura del corpus) es ahora un enunciado:** la inestabilidad
  por rotación es cruzar el **eje imaginario** (`Im λ ≠ 0`) — **no** un escalar `γ` un piso más
  arriba. El umbral de la etapa 4 es el eje imaginario.

## 4. El caso exacto (Prop. 8, verificado a máquina)

Capa rápida = el juego afín de Prop. 3 con pendientes fijas `(a₀,c₀)`, `|a₀c₀|<1` (así la estabilidad rápida es
**teorema** aquí, global). Sorpresas gaussianas (P persigue, E evade). Entonces `ḡ(θ) = Jθ`
**exacto**, `J = (1/D)·[[1−c₀, a₀−1],[1+c₀, 1+a₀]]`, `D=1−a₀c₀`, `det J = 2/D > 0`; único
estacionario `θ*=0`. Tres regímenes (flujo lineal exacto ⇒ global):

- `c₀−a₀ < 2`: **converge** exponencialmente (espiral si `(2+a₀−c₀)² < 8D`);
- `c₀−a₀ = 2`: **órbita cerrada exacta**, `spec J = {±i√(2/D)}`, período `2π√(D/2)`;
- `c₀−a₀ > 2`: **escapa**.

Lo llamativo: `θ*` es **Nash miope estricto para todo** `(a₀,c₀)` admisible, pero
**inalcanzable** pasado el umbral — la patología de Mazumdar–Ratliff–Sastry 2020 en forma
cerrada, y **resuelta en su sentido genuino** (Prop. 8(vi), referee 2026-07-07, no sólo
analogía): el "Nash" de MRS es el del juego **reducido**
`𝓕̄_X(θ)=𝓕_X(x*(θ);θ_X)` (Def. 4 de MRS 2020, que hereda el concepto de
Ratliff–Burden–Sastry 2016), cuyo gradiente incluye la retroalimentación por `x*`
(Prop. 6(iii)); resulta la identidad `𝓕̄_X ≡ ½ḡ_X²` (consecuencia de `x_X⁺=x_X*(θ)` en el
equilibrio, válida para todo `θ`, no sólo en `θ*`) ⇒ `θ*=0` es el **mínimo global** de
ambos objetivos reducidos, con Hessiano reducido `=J_XX²` — estricto salvo `c₀=1` o
`a₀=-1` (medida nula, nunca en el umbral `c₀-a₀=2`, porque forzaría `a₀c₀=-1`, fuera de
`|a₀c₀|<1`). Verificado simbólicamente a mano y numéricamente (diferencias finitas contra
la forma cerrada `J_XX²`, ver script). La capa rápida es estable en todo el rango mientras
la lenta cicla: **son ejes independientes**.
Regenerable: `analysis/check_stage4_lq.py`.

## 5. Fronteras honestas

- **Importado, no probado:** la reducción de dos escalas (Hecho 5). Todo es condicional a ella.
- **Supuestos, no teoremas, para el softmax real:** la estabilidad rápida global y las condiciones de regularidad
  de la aproximación estocástica. Nadie las verificó para el mapa softmax.
- **Huecos declarados:** la dinámica lenta
  **global** (ciclos límite, caos de aprendizaje — Sato–Crutchfield 2003) sin tocar; gradiente
  miope vs total es un compromiso de modelado. Pasos constantes (Borkar pide decrecientes)
  ya no es un hueco: paper Apéndice K.14 cierra el *tracking* discreto→EDO condicional a
  la estabilidad rápida local y uniforme, sin importar el propio Hecho 5.
- **Alcance:** caracterización **local** sólida, no una teoría general de convergencia. El
  contenido nuevo es el encuadre y la patología en forma cerrada, no matemática nueva.

Fuentes nuevas en `bibliografia.md §19`: Borkar 2008, Ratliff–Burden–Sastry 2016,
Mazumdar–Ratliff–Sastry 2020, Balduzzi+ 2018, Bendixson 1902, Khalil 2002.
