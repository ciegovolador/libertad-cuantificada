# El juego lento de reglas está congelado en el equilibrio rápido (2026-09-24)

**Origen.** Encargo directo: ejecutar el procedimiento de Hopf del Apéndice K.1 —calcular el
coeficiente cúbico $l_1$ en el cruce $\min\Re\lambda=0$ y leer su signo— sobre una instancia
*softmax* concreta.

**Resultado.** El cálculo no se ejecutó, y la razón es un resultado: **en todo punto fijo del
mapa acoplado $F$ de §2.2, con $W_v$ inyectiva, el campo lento miope se anula
idénticamente**. Luego $J=D\bar g=0$, $\det J=0$, y el cruce —que pide $\det J>0$— **no tiene
instancia sobre $F$**. La Definición 8, que pide $0\notin\mathrm{spec}\,J$, tampoco se puede
satisfacer ahí.

Mecanizado en `coq/theories/SlowRuleGameFrozenAtFastEquilibrium.v` (17 `Qed`, 0 `Admitted`,
0 `Axiom`, 0 `Hypothesis`; `check.sh` y `coqc` nativo, ambos código 0).

> **Nota de proceso.** La primera versión de este documento acotaba el resultado a la **rama
> saciada** y ponía la hipótesis sobre $W_q$. Eso era el caso particular. Al buscar conexiones
> de segundo orden apareció la causa raíz —la hipótesis correcta es sobre $W_v$, y no hace
> falta ninguna atadura—, y el archivo `.v`, el probe, la guarda y las cinco registraciones se
> rehicieron a la generalidad real en vez de dejar el enunciado angosto con una nota.

---

## 1. La cadena, en cuatro pasos

**(1) En un punto fijo de $F$ el *teacher* iguala al jugador.** De
$p'=(1-\beta)p'+\beta p$ con $\beta\neq0$ sale $p'=p$.

**(2) Entonces el término de auto-destilación se cancela exactamente.** La ecuación del
estado, $p=(1-\lambda')p+\lambda'p'+\eta b$, colapsa a $\eta b=0$, o sea $b=0$ — **para todo
$\lambda'$**. La rigidez de la identidad no sostiene el juego lento; no hay fuga. Este paso es
el que hace que el resultado no dependa de ningún régimen de parámetros.

**(3) $b$ es la imagen lineal del centroide.** $b=\sum_iw_iW_ve_i=W_v\langle e\rangle_w$ con
$\langle e\rangle_w=\sum_iw_ie_i$, así que con $W_v$ inyectiva, $b=0$ fuerza
$\langle e\rangle_w=0$.

**(4) Los dos gradientes lentos son múltiplos de ese mismo centroide.** Con
$\alpha_j=(W_qp)^\top(W_ke_j)$,

$$\nabla_{W_q}\ln Z=\tfrac1T\,W_k\langle e\rangle_w\,p^\top,\qquad
\nabla_{W_k}\ln Z=\tfrac1T\,W_qp\,\langle e\rangle_w^\top,$$

y $\nabla_{W_v}\ln Z=0$ ya por la Observación 5. Los tres se anulan a la vez.

Nada de esto usa la atadura saciada $V_i=cW_q^\top C_i$, ni $W_k=I$, ni un valor particular
de $\lambda'$, $\beta$ o $T$: vale en el campo **libre**.

## 2. La dicotomía

Los pesos *softmax* son **estrictamente positivos**, así que $\langle e\rangle_w=0$ exige que
$0$ esté en el casco convexo de las regiones. Por lo tanto:

- **(A)** la capa rápida equilibra ⟹ el juego lento está **congelado**;
- **(B)** no equilibra ⟹ la estabilidad rápida falla por **ausencia** de equilibrio, no por
  inestabilidad.

Ninguna de las dos ramas deja un juego lento no trivial sobre $F$ que el Teorema 1 pueda
gobernar.

## 3. $J=0$ es una cancelación, no dos ceros — y eso corrige una fuente

$\bar g(\theta)=g(x^\star(\theta),\theta)$ es una **composición**, así que

$$J=D_\theta\bar g=\underbrace{\nabla^2_{\theta\theta}\mathcal F}_{\text{término directo}}
\;+\;\underbrace{\nabla^2_{\theta x}\mathcal F\cdot D_\theta x^\star}_{\Sigma=G\,(I-D_xF)^{-1}D_\theta F}.$$

`sources/lectura-anti-atada-umbral-rapido-lento-reina-roja.md` §7.2 calcula **sólo** el
segundo término y lo encuentra no nulo — correcto—, y de ahí §7.3–7.4 concluyen sobre $J$,
sobre $A$ y sobre el régimen Reina Roja rotacional. Pero $\Sigma$ es exactamente **menos** el
término directo. Medido (`analysis/slow_field_frozen_probe.py`, diferencias finitas
centradas, $h=10^{-5}$):

| $d$ | $R$ | $\lVert p^\star\rVert$ | $\lVert\bar g\rVert$ | $\lVert J\rVert$ | $\lVert\Sigma\rVert$ | $\lVert\nabla^2_{\theta\theta}\mathcal F\rVert$ | $\lVert$suma$\rVert$ |
|---|---|---|---|---|---|---|---|
| 2 | 4 | 3,03 | $1{,}1\cdot10^{-9}$ | $1{,}8\cdot10^{-9}$ | $11{,}1$ | $11{,}1$ | $3{,}9\cdot10^{-9}$ |
| 3 | 5 | 1,05 | $6{,}9\cdot10^{-11}$ | $4{,}0\cdot10^{-11}$ | $3{,}02$ | $3{,}02$ | $2{,}6\cdot10^{-10}$ |
| 3 | 6 | 3,77 | $1{,}7\cdot10^{-10}$ | $6{,}3\cdot10^{-8}$ | $129$ | $129$ | $6{,}5\cdot10^{-8}$ |
| 4 | 6 | 1,37 | $2{,}8\cdot10^{-12}$ | $5{,}0\cdot10^{-10}$ | $8{,}26$ | $8{,}26$ | $6{,}7\cdot10^{-10}$ |

Los dos términos valen entre $3$ y $129$ por separado y se cancelan a nueve o diez órdenes.
Que $J=0$ **no** es que sus dos mitades sean chicas.

*Detalle de método que importa*: los puntos fijos se buscan resolviendo
$\langle e\rangle_w(p)=0$, no iterando. Iterar desde $p=0$ con un banco centrado es una prueba
**degenerada** —ahí $b=0$ vale trivialmente y el punto es además un repulsor (Observación 8)—;
la primera versión de esta medición cayó exactamente en eso. Por eso la tabla reporta
$\lVert p^\star\rVert$ y la guarda exige $\lVert p^\star\rVert>0{,}5$.

## 4. Causa raíz

$\mathcal F=-\ln Z$ **no contiene $W_v$** (Observación 5) y su gradiente en $\theta$ es
proporcional al **mismo** $\langle e\rangle_w$ del que $b$ es imagen lineal. Dicho sin
símbolos: *«la ruta deja de sorprender»* y *«el paso residual se detiene»* son **la misma
condición**. Por eso el equilibrio rápido apaga el juego lento.

La Observación 5 ya nombra el arreglo —«mover $W_v$ exige otro objetivo (p. ej. un error de
predicción completo); queda declarado»—, y §7.1 de la fuente anti-atada dice lo mismo. Lo que
se añade acá es el peso: **esa salvedad no es una nota al pie sobre el canal de valor, es la
que sostiene todo el juego lento**. Con un objetivo de error de predicción completo,
$\nabla_\theta$ deja de ser proporcional a $\langle e\rangle_w$ y el juego lento revive.

## 5. Alcance, sin inflar

**No dice** que el Teorema 1 sea falso: es un teorema condicional correcto sobre la EDO lenta.
**No toca** las clausuras del paper sobre objetos **reducidos** —el par escalar con las copias
EMA congeladas, la rama saciada, o la instancia LQ de la Proposición 9, donde
$\bar g=J\theta\neq0$ precisamente porque su capa rápida **no** es el mapa residual de
atención—. **Sí toca** leer esas clausuras como si hablaran de $F$.

**$l_1$ sigue sin calcularse.** Lo que se probó es que no hay dónde evaluarlo sobre $F$.

## 6. Lección de método

Fui a calcular un coeficiente y encontré que el conjunto de instancias estaba vacío — tercera
vez que este proyecto registra el motivo (`mechanizing-is-a-test-of-the-claim`). Y el primer
enunciado que escribí era **correcto pero angosto**: la hipótesis sobre $W_q$ y el alcance
«rama saciada» eran artefactos de haber derivado dentro de una parametrización particular. La
generalidad apareció al preguntar, no por el resultado, sino por **cuál era la condición que
de verdad lo causaba**.
