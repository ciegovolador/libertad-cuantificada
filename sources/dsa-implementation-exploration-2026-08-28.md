# Exploración: qué estructuras de datos/algoritmos sirven para implementar y explicar el marco

Fecha: 2026-08-28. Disparado por la pregunta del usuario "¿qué DSA son mejores para
manejar y explicar toda la teoría?", leída en el contexto de
`reviews/research-audit-2026-08-28.md` §5.2 — su recomendación de mayor valor es
implementar el "Lewin-former" (ya presupuestado en `analysis/ROADMAP.md` §1 pero nunca
construido) y medir γ/|λ| en un transformer real entrenado.

## 0. Lo que ya está especificado (no reinventar)

`analysis/ROADMAP.md` §1 ya fija: dos `nn.Module` (P y E), loop adversarial alternado,
dos *teachers* EMA, hiperparámetros `λ'` (identidad), `μ'` (norma), `η` (paso), `τ`
(EMA), `R` (nº regiones), `n,m,d` (dimensiones), y las métricas ya elegidas:
`‖Δp‖→0`, entropía de atención, divergencia student-teacher, `γ̂`. Esta exploración NO
reemplaza esa especificación — responde una pregunta más abajo en la pila: dado ese
diseño, ¿qué estructura de datos/algoritmo concreto calcula cada pieza sin ser
prohibitivo a escala real?

`artifacts/web/` ya tiene 11 labs interactivos (`ac-lab`, `ac-blando-lab`,
`attention-lab`, `campo-lab`, `continuacion-lab`, `levenshtein-lab`, `meta-lab`,
`reglas-lab`, `sc-lab`, `shannon-lab`, `tabla-periodica`) — cualquier sugerencia
pedagógica de abajo debe verificar primero si ya existe ahí antes de proponerse como
nueva.

## 1. Para la implementación EMPÍRICA (medir γ/|λ| en un modelo real)

### 1.1 Pesos de atención / regiones — no hace falta nada nuevo
`R` en el paper (nº de regiones/vecindarios que un jugador atiende) corresponde, al
portar a un transformer real, al recuento de tokens atendidos — de cientos a miles.
La atención *softmax* estándar ya es DENSA por construcción (no dispersa salvo que se
use una variante de atención dispersa) — el tensor denso `[batch, heads, seq, seq]`
que PyTorch ya produce ES la estructura correcta; no hay ganancia en reinventarla.

### 1.2 El certificado de estabilidad ρ(D_xF) — iteración de potencia, no eigendescomposición completa
la estabilidad rápida sólo necesita `ρ(D_xF) < 1` — el AUTOVALOR DOMINANTE, no el espectro completo.
A escala de transformer real, `d` (dimensión del estado rápido, normalmente la
dimensión oculta del modelo) puede ser 768–4096+; una eigendescomposición completa es
`O(d^3)`, cara para monitoreo continuo. La **iteración de potencia** es la elección
natural: sólo necesita productos Jacobiano-vector (computables sin materializar el
Jacobiano completo, vía `torch.func.jvp`/`vmap`), da la magnitud del autovalor
dominante en `O(d)` por iteración × pocas iteraciones (típicamente <20 para converger
con margen razonable) — coincide EXACTAMENTE con lo que la estabilidad rápida necesita, ni más ni
menos. Ésta es la pieza más directamente accionable de todo lo explorado: convierte
un certificado abstracto de estabilidad en un diagnóstico barato, ejecutable dentro
del propio loop de entrenamiento.

### 1.3 Trayectoria del juego lento θ_t — resumen en streaming, no snapshots completos
Guardar `θ_t` completo en cada paso es prohibitivo a escala real. La estructura
correcta es la que el propio ROADMAP ya insinúa con sus *teachers* EMA: un resumen
en streaming (media móvil exponencial / buffer circular acotado) de `γ_t`, `|λ|_t`,
y `‖Δp‖_t` — series temporales de escalares, no snapshots de parámetros. Esto es
literalmente lo que cualquier logger de entrenamiento (TensorBoard/W&B) ya hace bien;
no hace falta estructura nueva, sólo instrumentar los puntos correctos del loop.

### 1.4 La convergencia Krasnoselskii-Mann es YA un algoritmo en streaming — la conexión más directa encontrada
La propia actualización KM, `x_{t+1} = (1-α)x_t + α·b(x_t)` (mecanizada en
`KrasnoselskiiMannConvergence.v`/`BaillonHaddadSatiatedConvergence.v`), sólo necesita
el estado ACTUAL — sin historia — por construcción es ya un algoritmo online. Esto
sugiere la conexión más directa con la sugerencia del review: si el propio loop de
inferencia de la capa rápida del modelo real se parece a esta actualización (paso de
descenso de gradiente en la rama saciada), se puede instrumentar DIRECTAMENTE el loop
de inferencia como la iteración KM misma, registrando `‖x_t - x*‖` por paso —
exactamente la métrica `‖Δp‖→0` que el ROADMAP ya pide, ahora con una ruta
algorítmica concreta para calcularla sin overhead adicional de estructura.

## 2. Para la explicación PEDAGÓGICA (labs interactivos)

### 2.1 Campo de atención multi-región — estructura de grafo
Nodos = regiones/virtudes, aristas = magnitud del peso de atención, nodo resaltado
por el peso *softmax* `w_i`. Verificar primero si `campo-lab.html`/`tabla-periodica.html`
ya cubren esto antes de construir algo nuevo — probable solape.

### 2.2 Estructura de grado 2 (bivector/Clifford, Apéndice L) — reusar la convención de índices ya usada en Coq
Un selector de dos regiones `(i,j)` con visualización del plano orientado
`δ_i∧δ_j`, magnitud = producto de pesos. La estructura de datos correcta es
exactamente la matriz de coeficientes triangular-superior (`i<j`) que
`BivectorLagrange.v`'s `TriCoef`/`lift` ya usa — reusar esa MISMA convención de
índices en el lab mantiene consistencia visual/matemática entre la prueba y la
demo, en vez de inventar una indexación paralela.

### 2.3 Tabla de diagnóstico de vitalidad (H(w),d) — ya es una tabla de decisión finita
Los 4 casos de la tabla `(H(w),d)` (paper.md ~línea 4219) no necesitan estructura
nueva — es una tabla de decisión de 4 entradas; un lab interactivo sólo necesita
calcular `H(w)` y `d` en vivo desde los pesos actuales de cualquier lab existente y
resaltar la celda correspondiente.

## 3. Ranking: qué desbloquea más directamente la sugerencia del review

1. **§1.2 (iteración de potencia para ρ(D_xF))** y **§1.4 (KM como loop de streaming
   ya existente)** son las dos piezas que más directamente convierten "implementar
   el Lewin-former" de una tarea de ingeniería genérica a una con una ruta
   algorítmica concreta y barata — ambas son la diferencia entre "medible en teoría"
   y "medible durante el entrenamiento real sin overhead prohibitivo."
2. **§1.1 y §1.3** son necesarias pero no nuevas — son exactamente lo que la
   infraestructura de ML ya provee; no hay nada que inventar, sólo instrumentar.
3. **§2.1–2.3** son pulido pedagógico genuino pero secundario frente a lo que el
   review realmente pidió (medición empírica, no más visualización) — vale la pena
   hacerlo, pero después, no en lugar de, la implementación del Lewin-former.
