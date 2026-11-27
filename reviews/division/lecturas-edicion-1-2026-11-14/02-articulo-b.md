# Lectura 02: `articulo.md`, §4–§7 (líneas 520–1278)

Lector 02, 2026-11-14. Dos papeles: recién llegado y árbitro hostil. Las líneas son de
`manuscript/paper.md`. En este tramo, `articulo.md` lleva un desfase constante de +10 (por ejemplo, la
Observación 22 está en la 773 de `articulo.md` y en la 763 de `paper.md`).

## Hallazgos

| Gravedad | Dónde | Qué dice | Qué está mal | Evidencia |
|---|---|---|---|---|
| alta | paper.md 930–934 (Observación 24); se repite en 936–939 y en el resumen, 28 | «el margen de continuación de la cultura establecida es $\eta\mu_{\mathrm{cult}}(R_0-1)$ … Más esfuerzo … sube ese margen» | Según la Proposición 4, el margen es $1-\rho$, y aquí $\rho=\lvert1-\eta\mu(R_0-1)\rvert$. Coincide con $\eta\mu(R_0-1)$ sólo mientras $\eta\mu(R_0-1)\le1$. Más allá, el margen baja. Con $\eta(a-m)>2$, la cultura establecida es **inestable**: es la ventana $0<\eta(a-m)<2$ de la propia Observación 21 (885–889). «Más esfuerzo sube el margen», sin cota superior sobre $v$, es falso con paso finito. | `coq/theories/TwoFreedomsJointLaw.v`: `margin_inst eta v := eta*mu*(R0_inst v - 1)` es una definición, y el comentario dice «its continuation margin (Proposicion 4)». `effort_buys_goal_freedom_and_margin` vale para todo $v<w$ sin cota superior. No hay ningún valor absoluto. La Observación 21 pide $0<\eta(a-m)<2$ (`culture_multiplier_stable`, `RateIsNotAMultiplier.v`; fila de O.2). |
| media | paper.md 936–939; 1068–1072 (§6.1, ítem 2) | «en las dos instancias resueltas se mueven juntas»; «En dos instancias resueltas quedan atados» | Contradice §4.2 (654–657): «sobre $\gamma<0$, "más ayuda" es más libertad-de-meta y menos margen». Contradice también el mismo ítem 2 (1071–1072). El caso lineal mueve los dos ejes juntos sólo en la rama $\gamma\ge0$. Además, el ítem 2 nombra como «dos instancias» las Observaciones 24 y 25, pero 939 nombra la Observación 24 y la Proposición 3. La Observación 25 es una cota general, no una instancia. | `linear_margin_decreasing` pide `0 <= g1` (`TwoFreedomsJointLaw.v`). Corolario 1 (630–642). |
| media | paper.md 763–766 (Observación 22) | «en un punto fijo hiperbólico, $\lvert\lambda\rvert>0$ … y lo mismo con $=$» | «Hiperbólico» significa $\lvert\lambda\rvert\neq1$. Con ese significado, el caso «$=$» es vacío y la frontera queda fuera del enunciado. El Coq llama «hiperbolicidad» a $0<\lambda$, que no es hiperbolicidad. Además $\Lambda=\ln\lvert\lambda\rvert$ entra como hipótesis, no se deriva. El contenido es la monotonía de $\sqrt{\cdot}$ y de $\ln$. | `QuantitativeFrontier.v`, `three_thresholds_agree`: `(Hpos : 0 < lambda) (* régimen hiperbólico: rho <> 0 *)`, `(HL : Lambda = ln lambda)`. |
| media | paper.md 769–777 (Observación 25) | «el producto de las dos libertades queda acotado por el paso» | Lo acotado es (margen de continuación) × (susceptibilidad), y la susceptibilidad es la pendiente $\gamma$, no la libertad-de-meta $1-\gamma$. El enunciado debería decir «margen × $\gamma$ ≤ $\eta$»: más margen obliga a menos $\gamma$. Además, en el Coq, $\lvert\lambda\rvert_{\text{lenta}}=1-\eta\mu$ es una definición (`rho = 1 - eta*mu`), no un multiplicador del sistema. | `GoalFreedomMeetsContinuation.v`, `freedom_product_is_the_step`: `(1-rho)^2 * nsq(x1-x2) <= eta^2 * nsq f` con `rho = 1 - eta*mu` como hipótesis. El docstring de `analysis/delay_general_softmax.py:813` llama a chi «goal-freedom». |
| media | paper.md 776–777 (Observación 25, medición) | «en las 24 instancias del juego saciado, $\gamma_{\max}\mu=1\pm0{,}5\,\%$» | Las cifras están en el artefacto. Pero $\chi\mu$ llega a $1{,}004>1$, así que la medición **supera** la cota que el teorema da ($\chi\le1/\mu$). La $\mu$ medida es el autovalor mínimo de la parte simétrica **en el punto fijo**, no la constante de monotonía entre $x_1$ y $x_2$ que pide la hipótesis. Leído así, el dato no es «igualdad a lo largo del modo lento», sino que la hipótesis del teorema no se comprobó con esa $\mu$. | `artifacts/delay_general_softmax.json`, `susceptibility`: 24 filas, `chi_slow_mode_times_mu` ∈ [0,9992; 1,0040]. `analysis/delay_general_softmax.py:821-823`: `mu = eigvalsh(sym(M)).min()` en `x0`. |
| media | paper.md 1176–1178 (§6.2, «El delta frente a ellos») | «La única instancia es la regla nula con *weight decay*» | Contradice §4.5 (845–847) y K.6 (3639–3650): con $\overline W$ y la penalización $\tfrac\mu2\lVert\overline W\rVert_F^2$, el Teorema 1(i) tiene sobre $F$ una instancia no trivial, certificada con intervalos ($\kappa_0\approx0{,}033$). Si la frase habla sólo del criterio de Mazumdar, que pide un Nash, no lo dice, y el recién llegado lee que no hay instancia no trivial. | paper.md 3639–3650; `analysis/certify_theorem1_instance.py` (citado en 6791). |
| media | paper.md 1033–1035 (§5.1) | «Para dos … el par converge con los dos lazos disipativos y la unicidad no vale» | Se presenta como cerrado, pero la Proposición 25 es ◐. Faltan, con ∅, la existencia del mínimo de $\Phi$ y el paso al límite (LaSalle/Łojasiewicz), es decir, justo la convergencia. La tabla de §5 (990) sí marca «◐». | Fila «Proposición 25» de O.2: «∅ … la existencia del mínimo de $\Phi$ (compacidad…), el paso al límite (LaSalle…)». |
| baja | paper.md 1007 (tabla de §5, Corolario 2) | «la frecuencia del ciclo lento diverge como $(1-\rho^2)^{-1/2}$» | Vale sólo con $\alpha_{\text{fast}}\beta_{\text{fast}}>0$. El Corolario 2 da $\omega^2(1-\mathrm{sgn}(\alpha\beta)\rho^2)=2$, y con $\alpha\beta<0$ no hay divergencia. La fila omite la condición de signo. | paper.md 3987–3990 (Corolario 2); H.4, 2319. |
| baja | paper.md 852 (estatus de §4.6) | «las Observaciones 21, 23 y 24 son teoremas sobre el instrumento» | La 23 dice que la pertenencia del instrumento a su clase **no** está mecanizada (921–922). La 24 es sobre la forma cerrada del punto fijo, no sobre la dinámica entrenada, y la identificación de $u^*$ con la curva de reacción es una elección de modelado. | Encabezado de `TwoFreedomsJointLaw.v`, «ALCANCE». Fila de la Observación 23 en O.2. |
| baja | paper.md 921–922 y la Observación 24 | «con pendiente $\gamma(v)=\mu/(\lambda v^2)$» | En el Coq, $\gamma$ es una `Definition`; no se prueba que sea $u^{*\prime}(v)$. Es cálculo trivial, pero la fila ⊢ no lo dice. | `TwoFreedomsJointLaw.v`: `gamma_above v := mu/(lam*v*v)`, sin `derivable`. `grep -c derivable` da 0. |
| baja | paper.md 868–870 (§4.6) | «del otro aparece una identidad estable, porque la logística satura» | Con paso de Euler, la estabilidad pide además $\eta(a-m)<2$ (Observación 21). La prosa la omite. | Fila de la Observación 21 en O.2. |
| baja | paper.md 825 (§4.5) | «si la parte simétrica es definida positiva, el juego converge con cualquier $A$» | La Proposición 7(ii) da estabilidad **local** bajo el Teorema 1(i), con su hipótesis de estabilidad rápida, no «converge». | paper.md 3780–3782. |
| baja | paper.md 649 | «la fila de dos mapas fijos, F6, del Apéndice E.3» | «F6» es una etiqueta sin explicar para el recién llegado. | Lectura. |
| baja | paper.md 750 | «donde se anula la tasa en tiempo continuo de §4.6» | Remite hacia adelante a una tasa que todavía no se definió. El recién llegado no sabe qué tasa es. | Lectura. |
| baja | paper.md 512 (ancla de §4) | «Eso vale alrededor del vacío; alrededor de una identidad … radio espectral menor que uno» | El párrafo de apertura usa ya la distinción vacío/identidad, el radio espectral, el Jacobiano y Lyapunov, antes de definirlos (§4.1–§4.3). Es un párrafo de 200 palabras, por encima de las 120 de la regla de cadencia. | Lectura. STYLE_GUIDE §XXIII. |

## Comprobado sin hallazgo

- Proposición 3, Corolario 1, Proposición 4 y Definición 5: las filas son ⊢ y los enunciados coinciden en
  objetos y cuantificadores (`Prop3iiBilateralFixedPoint.v`, fila de la Proposición 4).
- Observación 21: las afirmaciones coinciden con los teoremas citados en `RateIsNotAMultiplier.v` (según la fila).
- Números de LifeGPT (1013): coinciden con `artifacts/lifegpt_probe.json`
  (`accuracy_vs_attention_temperature`: 0,9984, 1,0, 0,7295, 0,6702/0,6732/0,654). Detalle menor: en
  $T=10$ da 0,654, levemente por debajo de «0,65–0,67»; redondeado, entra.
- «Siete de veinticuatro» (990): coincide con 4444.
- «Cinco refutaciones» (1111): son cinco las enumeradas.
- Proposición 21 y Corolario 6, «general $n$» (1096): filas ⊢ en general $n$.

## Cobertura

Leí entero y en orden `articulo.md` 17–110 y 520–1278, con Read. De `paper.md` leí las filas de O.2:
Proposiciones 2, 3, 4, 7, 9, 14, 21, 23, 24 y 25; Corolarios 1, 2, 3 y 6; Observaciones 8, 16, 21, 22, 23,
24 y 25; Definiciones 5, 7 y 9; Teorema 1; K.1. Leí además los enunciados de la Proposición 7
(3775–3800) y del Corolario 2 (3987–3990), y K.6 (3632–3650). Del Coq leí `QuantitativeFrontier.v`,
`GoalFreedomMeetsContinuation.v` (líneas 42–100) y `TwoFreedomsJointLaw.v` (60–135 y 205–260). Comprobé
`analysis/delay_general_softmax.py:809-856` y los artefactos `delay_general_softmax.json` y `lifegpt_probe.json`.
No leí `RateIsNotAMultiplier.v`, `GoalFreedomIsDegenerate.v` ni el certificador de K.6. No corrí coqc,
check.sh ni la suite.
