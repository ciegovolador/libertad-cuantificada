src: derivación propia + referencia externa
title: Ruido/desruido en modelos de difusión — verificación de la conexión con el marco de libertad
o/: Claude Code (sesión 2026-07-16, revisión tras corrección de proceso)

# Estatus

**Promovida.** La parte exacta (2 puntos) está en `coq/theories/DiffusionDenoiser.v`
(0 admits) y en `manuscript/paper.md` Apéndice C ("El denoiser exacto de un modelo de
difusión es esta misma atención") + fila en la tabla de cobertura §6.4. Citas (Chen 2026,
Efron 2011, Ramsauer et al. 2020) agregadas a la bibliografía del paper. El material
heurístico (δ, RSI, Levenshtein — sección de abajo) **no** se promovió, tal como
recomienda este archivo.

Historial: primera pasada promovida por error directamente al paper (Apéndice J.14) sin
verificación propia y con una identificación RSI que no resistía revisión; se revirtió.
Segunda pasada (contenido de abajo) corrigió el proceso: exacto y heurístico separados
explícitamente antes de promover.

## Lo exacto (verificado)

**Afirmación.** Para la distribución empírica de dos puntos $\{+1,-1\}$ convolucionada
con ruido gaussiano de varianza $t$ (el proceso de difusión hacia adelante,
$dx_t = dw_t$), el denoiser exacto de Tweedie —la media posterior
$\hat x_t(x) = \mathbb E[x_0 \mid x_t=x]$, que es también el score exacto vía
$s_t(x) = (\hat x_t(x)-x)/t$ (Chen 2026, Ec. 6)— es **literalmente** la `behavior` de
este paper (Definición 1, atención softmax) instanciada con dos regiones
($C_+=+1$, $C_-=-1$), valores $V_+=+1,V_-=-1$, afinidades $\alpha_\pm=\pm x$ y
temperatura $T=t$:

$$\hat x_t(x) = \tanh(x/t) = \frac{e^{x/t}-e^{-x/t}}{e^{x/t}+e^{-x/t}} = w_+\cdot(+1) + w_-\cdot(-1), \quad w_\pm = \frac{e^{\pm x/t}}{e^{x/t}+e^{-x/t}}$$

**Derivación (a mano, verificada término a término).** Con
$p_t(x)=\tfrac12\phi(\tfrac{x-1}{\sqrt t})+\tfrac12\phi(\tfrac{x+1}{\sqrt t})$
($\phi$ = densidad normal estándar), $\tfrac{d}{dx}\log p_t(x)$ se reduce, escribiendo
$a=e^{-(x-1)^2/2t}$, $b=e^{-(x+1)^2/2t}$, a $\tfrac1t\big[\tfrac{a-b}{a+b}-x\big]$; y
$a/b=e^{2x/t}$ da $\tfrac{a-b}{a+b}=\tanh(x/t)$ directamente. Coincide con la Ec. 6 de
Chen (2026) con $\hat x_t(x)=\tanh(x/t)$.

**Verificación en Coq (hecha, no sólo propuesta).** Se probó como prueba de factibilidad
(archivo temporal, no incorporado a `coq/theories/` todavía) que, reusando
`FieldTheory.v` sin modificarlo:

```coq
Require Import Libertad.FieldTheory.
Definition alpha2 (x : R) (i : nat) : R := if Nat.eq_dec i 0 then x else (-x).
Definition V2 (i : nat) : R := if Nat.eq_dec i 0 then 1 else (-1).

Theorem diffusion_denoiser_is_attention (x t : R) (Ht : t > 0) :
  behavior 1 (alpha2 x) V2 t = (exp (x/t) - exp (-x/t)) / (exp (x/t) + exp (-x/t)).
Proof.
  unfold behavior, weight, Zpart.
  cbn [sum_f_R0].
  unfold expw, alpha2, V2.
  destruct (Nat.eq_dec 0 0) as [_|Hne]; [| exfalso; apply Hne; reflexivity].
  destruct (Nat.eq_dec 1 0) as [Hbad|_]; [discriminate Hbad|].
  assert (Ha : exp (x / t) > 0) by apply exp_pos.
  assert (Hb : exp (- x / t) > 0) by apply exp_pos.
  replace (- x / t) with (- (x / t)) by (unfold Rdiv; ring).
  replace (- x / t) with (- (x / t)) in Hb by (unfold Rdiv; ring).
  field. lra.
Qed.
```

Compila limpio con `./check.sh` (jsCoq/WASM), 0 admits. La única sorpresa del proceso:
`FieldTheory.v`'s `Section` generaliza `behavior` sobre `n, alpha, V, T` (no sobre la
hipótesis `T>0`, que ninguna definición usa) — un recordatorio de que la generalización
de Section captura sólo las variables que la *definición* usa, no las de sus lemas.

**Generalización a $N$ puntos (citada, no re-derivada acá).** El mismo cálculo para una
distribución empírica de $N$ puntos $\{\mu_i\}$ da
$\hat x_t(x)=\sum_i w_i(x)\mu_i$, $w_i(x)=\mathrm{softmax}_i(\langle x,\mu_i\rangle/t-\|\mu_i\|^2/2t)$
— la fórmula de Tweedie estándar (Robbins 1956, vía correspondencia con M. C. K. Tweedie;
Efron, B. (2011). Tweedie's formula and selection bias. *Journal of the American
Statistical Association*, 106(496), 1602–1613) es exactamente la regla de actualización
de las **redes de Hopfield modernas**, que Ramsauer et al. demuestran es, término a
término, la atención de Vaswani 2017 (Ramsauer, H. et al. (2020). Hopfield Networks is
All You Need. arXiv:2008.02217). Es decir: la equivalencia score-exacto↔atención no es
una observación nueva de esta nota — ya es un resultado publicado y citable (Ramsauer et
al., vía Ridnik/Efron para el lado Tweedie) del que este paper hereda una instancia
gratis, porque su propio objeto de atención (Definición 1) ya es el mismo objeto.

## Consecuencias gratis (no requieren demostración nueva, ya están probadas)

1. **Proposición 5 (colapso $T\to0$) ya implica memorización exacta.** Como
   $\hat x_t=\text{behavior}$ con $T=t$, la Proposición 5 (puente CA↔atención,
   `Apéndice I`) ya prueba que a $t\to0$ el denoiser colapsa a un argmax de vecino más
   cercano — exactamente "memorización" en el vocabulario de Chen (2026) — sin necesitar
   una demostración nueva, sólo la instanciación.
2. **La entropía $H(w)$ de Apéndice C ya mide interpolación vs. memorización.** Una
   muestra "bien interpolada" (Chen 2026) es, en este vocabulario, atención de entropía
   alta ($w$ repartido entre varios $\mu_i$); una muestra memorizada es $H(w)\to0$ (un
   solo $w_i\to1$). El "efecto de interpolación" del título de Chen (2026) es, leído así,
   el mismo objeto que Apéndice C ya nombra, sin ecuación nueva.

## Lo heurístico (no verificado, más débil de lo que la primera pasada afirmaba)

- **El suavizado $\delta$ de Chen (2026) NO es lo mismo que $T$.** $\delta$ deforma la
  *forma* de la función de respuesta (aplana la región central a una rampa lineal,
  Ec. 9) — es un parámetro de regularización de un estimador aprendido, distinto en tipo
  del score exacto de arriba. No hay identificación algebraica con ningún objeto de este
  paper; sigue siendo candidato, no resultado.
- **RSI / "perturbar para medir" (Observación 2/Proposición 17):
  revisado y debilitado.** (Nota corregida 2026-08-19: la referencia previa "Apéndice
  J.12" ya no existe en `manuscript/paper.md` — ese material fue degradado a "análogo
  narrativo débil, no recomendado para el paper" en la misma pasada que lo revisó, y
  Apéndice J como tal fue fusionado a Apéndice H; no hace falta un número de reemplazo.)
  La primera pasada de esta nota afirmó que el proceso de
  desruido (agregar ruido, seguir el score, dar un paso) es "estructuralmente el mismo
  protocolo" que el sondeo de dos niveles de la Proposición 2/17. Con más atención: **no
  se sostiene bien**. La Proposición 2/17 son argumentos de **identificabilidad de
  control** (a esfuerzo constante, $\gamma$ no se puede leer de una sola medición; hace
  falta variar $v$ deliberadamente para separar señal de un parámetro oculto de una
  trayectoria). El score-matching de Chen (2026) es un argumento de **sesgo-varianza en
  aproximación de funciones** (regularizar para evitar sobreajuste a puntos aislados).
  Ambos "usan ruido", pero por razones distintas y con estructura matemática distinta —
  no hay una correspondencia término a término como sí la hay para la parte exacta de
  arriba. Degradar esta identificación a "análogo narrativo débil, no recomendado para
  el paper" salvo que aparezca un argumento más fuerte.
- **Levenshtein (J.9) y complejidad combinatoria (J.8):** siguen siendo candidatos de
  métrica/lectura razonables para el caso *suavizado* (memorización vs. interpolación
  medida como distancia a los datos de entrenamiento), pero no aportan nada a la parte
  exacta (que ya está cubierta por $H(w)$, arriba) y no están verificados.

## Qué falta para promover la parte exacta al paper

1. Decidir el destino correcto: **no** es un candidato natural para Apéndice J (que es
   para identificaciones *no desarrolladas*) — la parte exacta ya está desarrollada y
   probada. El lugar correcto es una fila/columna nueva en la tabla de Apéndice C ("Tres
   lecturas de la misma computación", `manuscript/paper.md` ~línea 1419), que ya tiene
   una lectura de física estadística que comparte casi todos los renglones necesarios
   (evidencia = $p_t(x)$, media posterior = $\hat x_t(x)$ = `behavior`).
2. Formalizar en Coq el caso general de $N$ puntos (arriba sólo se hizo $N=2$) — o
   decidir que el caso $N=2$ ya ilustra el punto y dejar la generalización citada, no
   probada, como hace el resto del Apéndice C con sus otras columnas.
3. Redactar la fila nueva sin introducir el material heurístico (δ, RSI, Levenshtein)
   en el mismo lugar — ese material, si sobrevive revisión futura, iría en Apéndice J
   por separado, con su propio "Falta para ser resultado".

## Referencias

- Chen, Z. (2026). On the Interpolation Effect of Score Smoothing in Diffusion Models.
  arXiv:2502.19499. https://arxiv.org/html/2502.19499v3
- Efron, B. (2011). Tweedie's formula and selection bias. *Journal of the American
  Statistical Association*, 106(496), 1602–1613.
- Ramsauer, H., Schäfl, B. et al. (2020). Hopfield Networks is All You Need.
  arXiv:2008.02217.
