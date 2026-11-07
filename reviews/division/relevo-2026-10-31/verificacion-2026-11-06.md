# Verificación de los hallazgos del relevo contra el paper (2026-11-06)

Registro histórico. Cada hallazgo de `notas.md`, `ediciones-sin-ancla.md` y `hallazgos-lector-1.md` se
clasificó contra el paper del 2026-11-06 (detalle por hallazgo, con el texto viejo y el nuevo, en
`verificacion-2026-11-06.json`). Antes de aplicar, cada arreglo con una afirmación nueva se comprobó
contra su fuente: el `.v` (`ConstantStepTrackingLemma.v`, `NearHardHeadCovarianceBoundVec.v`,
`SlowFieldNotGloballyLipschitz.v`) o el script (`delay_general_softmax.py`, `crossing_budget.py`).

| Veredicto | Cantidad |
|---|---|
| PRESENT | 58 |
| FIXED | 32 |
| NOT-A-DEFECT | 18 |
| NOTATION | 9 |
| NEEDS-DECISION | 3 |

**Aplicados:** 57 de los 58 PRESENT; L1-18b con otra redacción (nombra el rayo $\theta_n=(u/n,n)$
de K.4 en vez de «el parámetro de escala»).

**No aplicado:** L1-06. El hallazgo es cierto (un paso de $b$ con las reglas quietas mueve sólo el
estado, y el párrafo de §2 dice que «puede cambiar» $W_q,W_k$), pero la redacción propuesta seguía
diciendo que un paso que cierra el error cambia $W_q,W_k$. Pide reescribir el párrafo sobre las dos
rutas, que es decisión del autor.

**Resuelto aparte:** E5-04 ($g$ y $\pi_X$ sin definir en la Proposición 25(v)): $M=g$ en el canal
escalar y $\pi_X$ el peso de la atención en el encuentro, leídos de la demostración.

**Decididos el 2026-11-06:**
- L1-06 (el párrafo de §2 sobre qué cambia un paso de $b$): reescrito; un paso de $b$ mueve el
  estado, el paso lento reescribe el enrutamiento, y la Observación 5 lleva su salvedad (guarda
  `obs5_decay` ampliada).
- L1-20 (contenido que vivía sólo en filas del Apéndice O): el margen a temperatura finita se
  enuncia en F.6.1 y las citas del cuerpo apuntan a F.6.1 y a «Imposibilidad», con O como
  verificación.
- E5-08 (orden de K y de los resultados): **no se renumera**; los números son identificadores
  (STYLE_GUIDE §XIII, re-medido), K.4 ya está primero físicamente, y las citas adelantadas llevan
  puntero, con guarda.

**Pedían decisión del autor (registro):**
- L1-20: Apéndice O cited as the place where content lives (e.g. the T>0 margin and melting temperature, L449, L1092)
- E5-08: result order: K.4 before K.1; K.13 results out of numeric order (Prop 22 cited before stated); Prop 11, Obs 12–13, Props 19–21 out of order across L/M

**Notación** (resuelta en la pasada de notación del mismo día; ver CHANGELOG):
- L1-12: u in §4.6 (adopted culture) vs u(v) of Def 3
- L1-17: symbol overloads ρ, κ, μ, m, β, s, g, b_1b_2, C
- L1-18c: used before defined: Λ, ⟨s⟩, Reina Roja, claves, Θ, δ
- R6-b01: K.14: T horizon vs T_{θ,η} Euler map in the same subsection
- R6-b08: K.17 homonym note M vs Prop 25's M and K.19's M
- R6-coll: new collisions T, A, ρ, κ, g, N, d, m, c, δ, e_i, H, F, μ_k
- E3-07: K.4: s and Λ undefined
- E4-04: collisions p,q / β / R / K / v / Θ / b,c in K.1–K.12
- E5-09: K.13 collisions ρ, κ, φ, μ, W_v; β bare
