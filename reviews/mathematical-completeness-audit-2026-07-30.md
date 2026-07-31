---
title: Auditoría de completitud matemática — ¿lee el paper como un teorema 0-Admitted?
date: 2026-07-30
scope: read-only. No se editó paper.md ni ningún .v. Se ejecutó coq/check.sh (solo compila).
method: se siguió cada puntero (Demostración/Verificación/Formalización) al apéndice; se corrió
  el checker jsCoq sobre los archivos que respaldan las afirmaciones centrales; se contrastó el
  auto-reporte §6.4 (⊢/◐/∅) contra la realidad; control negativo confirmó que check.sh sí falla
  ante una prueba falsa (broken.v → 3 líneas [Error]).
---

# 1. Respuesta directa

**No — y honestamente no.** El paper **no** lee como un único teorema 0-Admitted mecanizado, y
**no lo afirma**. Dos hechos separados:

1. **0 `Admitted` es literalmente cierto.** `grep '^\s*Admitted\.'` da cero en las 43 teorías
   (~8070 líneas). Hay exactamente dos `Axiom`, ambos `: True` (vacuos, no afirman nada):
   `Fact5_Borkar_two_time_scale_NOTE : True` (RouthHurwitzLQ.v:198 — el marcador honesto de que
   Borkar/Hecho 5 es importado) y `phi_deriv : True` (LinearAttention.v:187 — stub inerte, no
   portante). Ninguno inyecta una falsedad.
2. **Pero el 0-Admitted no equivale a "un teorema cerrado".** La mecanización es un mosaico de
   lemas componentes + la instancia LQ 2×2; **no** una prueba máquina-verificada de extremo a
   extremo del resultado central. El Teorema 1 en dimensión general vive como prosa + un paso
   importado (Khalil 2002); su reducción descansa en Borkar (importado, no probado); y su
   aplicación a la atención *softmax* real está **bloqueada por (H1)–(H4) abiertas** (y (H1)
   *falsa* en el único caso cerrado, Observación 9).

Lo decisivo para la pregunta del usuario: **no encontré ninguna brecha silenciosa.** Cada paso no
mecanizado es, o bien un import correctamente citado (Borkar 1997/2008; Khalil 2002; teorema de la
función implícita), o bien una hipótesis abierta declarada con nombre en §4.5.9, §4.5.10, §5 y
§6.4. El auto-reporte §6.4 **coincide con la realidad** — no infla cobertura (es lo opuesto al modo
de fallo histórico "prueba N=2 citada como si fuera el caso general"). El paper es un **marco** con
un teorema condicional completo en prosa (Teorema 1) más una instancia LQ genuinamente cerrada
(Proposición 8), no una única cadena mecánica cerrada.

# 2. Cadena de dependencias de Teorema 1

Teorema 1 (enunciado §4.5.4, L738–749; prueba G.9, L2066–2093). Es, de fondo, el **método
indirecto de Lyapunov** (linealización): si $J$ es positivo-estable, $-J$ es Hurwitz y el
estacionario es localmente exp. estable.

| Dependencia | paper.md | Estatus real | Coq / checker |
|---|---|---|---|
| **T1(i)** estab. exp. local desde $J$ pos-estable | G.9 L2075–2088 | **Prosa autocontenida y correcta** (ecuación de Lyapunov $P=\int e^{M^\top t}e^{Mt}dt$, cota Jordan). Dim. general. | 2×2 solo: `Stage4.v` (regime_convergente/ciclo/escape, ✅ 0 err) |
| **T1(ii)** inestabilidad por autovalor $\Re>0$ | G.9 L2089–2091 | **Importado, citado**: Khalil 2002 cap. 4 (resultado estándar real) | no mecanizado |
| **T1(iii)** cruce $\min\Re=0$ inconcluso | G.9 L2092 | Prosa (ejemplo $x\mp x^3$) | — |
| **Lema 2** regularidad $x^*\in C^1$, $\bar g\in C^1$ | §4.5.1 L636–649; G.7 | **Prosa** vía teorema de la función implícita (**importado**, estándar) | ∅ (tabla: "necesita TFI") |
| **Hecho 5 (Borkar)** reduce iterado lento → EDO lenta | §4.5.2 L653–665 | **Importado, citado** Borkar 1997; 2008 cap. 6. Alcance releído con cuidado (L667–686) | `Axiom …NOTE : True` (marcador honesto), RouthHurwitzLQ.v:198 |
| **(H1)** estab. global capa rápida | L599–604 | **Softmax: ABIERTA** (§4.5.10) — y **FALSA** en el caso cerrado (Obs. 9, `H1ExactCriterionN2.v` ✅). **LQ: teorema** (Prop 3). Declarada en caja de alcance L563, L1056 | Obs.9 caso N=2 ⊢ |
| **(H2)** Lipschitz global de $h,g$ | Hecho 5; §4.5.10 | **Softmax: parcial/no probado** (crece lineal por estructura residual). Declarada | — |
| **(H3)** pasos decrecientes | §4.5.10; §5.1a | **NO se cumple**: el sistema usa pasos constantes $(\eta,\eta_s)$; *tracking* $O(\eta+\eta_s/\eta)$ no probado. Declarada | — |
| **(H4)** acotación c.s. de iterados | §4.5.10; L683–686 | **Softmax: ABIERTA** (deriva residual posible). Declarada | — |
| Estacionario $\theta^*$ (Def. 8) | §4.5.3 L696 | Definición | — |

**Lectura.** Como *teorema condicional abstracto* (dado H1–H4), Teorema 1 está **cerrado en prosa**
con un solo paso importado (Khalil) y una reducción importada (Borkar): matemáticamente sólido. Su
mecanización Coq cubre **solo** la instancia LQ 2×2. Su **aplicación a la atención softmax real**
—la instancia que motiva todo el marco— **no cierra**: H1, H2, H4 abiertas y H3 falsa. Todo esto
está declarado de forma prominente (caja de alcance L563; §4.5.9 lista; §4.5.10 tabla completa; §5
ítem 1). El incidente histórico (H1–H4 no verificadas para el caso motivador) está hoy **corregida y
prominentemente divulgado**, no solo cierto de pasada.

# 3. Cadena de la Proposición 8 (instancia LQ, el mejor candidato a "cerrado")

Prop 8 (enunciado §4.5.6 L836–894; prueba G.11 L2108–2148). Es el caso donde el paper afirma cierre
"por completo en forma cerrada".

| Inciso | Contenido | Estatus prosa | Coq (`Stage4.v`/`RouthHurwitzLQ.v`, ✅ 0 err) |
|---|---|---|---|
| **(i)** capa rápida: punto fijo único glob. estable | G.11 L2110–2115 | **Cerrado**, descansa en **Prop 3(ii)** [`Continuation.v` ⊢] | **∅** (no mecanizado aquí) |
| **(ii)** campo lento lineal $\bar g=J\theta$, $\det J=2/\Delta$ | L2116–2121 | Cerrado (álgebra directa) | **⊢** `detJ_eq`, `trJ_eq` |
| **(iii)** Hessianos $\equiv1$, Nash miope estricto | L2122 | Cerrado | **⊢** `hessians_are_one : (1:R)>0` (+ Prop 6(ii)) |
| **(iv)** tres regímenes conv/ciclo/escape | L2123–2135 | Cerrado | **◐** el signo (`trJ<0` etc.) y $\omega$ **⊢** (`regime_*`, `ciclo_omega`); las conclusiones de **trayectoria** (converge/órbita/diverge) descansan en la prosa de **T1(i)** + teoría EDO 2×2, **no** mecanizadas |
| **(v)** descomposición $S_J+A$, $\|A\|_2$ | L2136–2137 | Cerrado | **⊢** `S_symmetric_part`, `A_antisymmetric_part`, `A_nonzero_at_regime_ciclo` |
| **(vi)** Nash diferencial del juego reducido | L2138–2148 | **Cerrado** (álgebra elemental, identidad $\bar{\mathcal F}_X\equiv\tfrac12\bar g_X^2$) | **∅** (no mecanizado) |

**Veredicto Prop 8.** En **prosa está completa, sin brechas y sin admits**, descansando en (a) Prop 3
[Coq ⊢], (b) Teorema 1(i) [prosa/Lyapunov], (c) álgebra elemental. **Mecanizada de extremo a extremo:
NO** — Coq cubre el **álgebra matricial** de (ii)–(v) (identidades $\det/\text{tr}$, clasificación de
signo, split $S_J/A$, $\omega$), con 0 `Admitted`; pero (i) y (vi) son solo prosa, y las conclusiones
*dinámicas* de (iv) descansan en el Teorema 1 en prosa. Es el fragmento más cerrado del paper, y aun
así **el "0-Admitted mecanizado de punta a punta" no se alcanza ni aquí**: lo mecanizado son los
hechos algebraico-espectrales, no el enunciado dinámico completo.

# 4. Brechas silenciosas encontradas

**Ninguna material.** Ésta es la conclusión fuerte del audit: no hay ningún lugar donde la prosa lea
como resuelto mientras el respaldo real no exista y no se declare. Contrasté los ∅/◐ de §6.4 y de
`sources/coq-verification-table.md` contra los archivos y todos cuadran. Puntos menores, ninguno un
"gap por descuido":

- **`phi_deriv : True` (LinearAttention.v:187)** — axioma vacuo, cosmético. `phi(x)=exp(x/√d)` se
  define pero su derivada nunca se establece como hecho; como `grad_free_energy` es una `Definition`
  (fórmula) y los teoremas del régimen prueban el álgebra LQ (Routh-Hurwitz), el axioma **no es
  portante**. Es un `Axiom` inerte, no una falsedad; conviene saber que está.
- **§4.5.7 régimen lineal, fila "Borkar (Hecho 5) → Teorema SA lineal (estándar, sin hipótesis)"**
  (L948) — es el punto **más blando** de fraseo: la convergencia de la aproximación estocástica
  lineal a dos escalas se invoca como "estándar" sin un teorema mecanizado ni una cita puntual (a
  diferencia de la fila softmax, que sí marca Borkar como import explícito). Es un hecho conocido y
  verdadero; el reproche es de trazabilidad de cita, no de corrección. No lo cuento como brecha
  matemática.
- **Prop 7** (tabla: ◐ 2×2, "cotas Rayleigh ausentes") — nótese que la prueba G.10 (L2097–2106) **sí**
  da las cotas de Bendixson/Rayleigh en **dimensión general** en prosa, correctamente; Coq solo cubre
  2×2. Consistente con la divulgación; no hay contradicción.

# 5. Bottom line — qué faltaría para que TODO el paper fuese un teorema 0-Admitted, cerrado

Ordenado por centralidad respecto de la afirmación principal (la definición cuantificada de libertad
+ su extensión a etapa 4 vía Teorema 1):

1. **(H1)–(H4) para atención *softmax* real.** El bloqueo central. Hoy: (H1)/(H2)/(H4) abiertas,
   (H3) falsa (pasos constantes), y (H1) *demostrada falsa* en el caso $R=2$ cerrado (Obs. 9). Sin
   esto, Teorema 1 **no** se aplica a la instancia que motiva el marco — solo a instancias donde
   H1–H4 se verifican (LQ, régimen lineal §4.5.7, régimen amortiguado §4.5.7bis). Es *el* problema
   abierto (§5 ítem 1b).
2. **Mecanizar Teorema 1 en dimensión general.** Hoy: prosa (ecuación de Lyapunov) + import Khalil
   para (ii); Coq solo 2×2. Requiere una librería Coq de linealización/Lyapunov que el proyecto no
   carga.
3. **Hecho 5 (Borkar) — probar o aceptar como import permanente.** Hoy `Axiom …:True` honesto.
   Mecanizarlo es una tesis en sí; lo razonable es dejarlo como import citado (como Khalil, TFI).
4. **Error de *tracking* con pasos constantes** $O(\eta+\eta_s/\eta)$ — abierto (§5 ítem 1a); necesita
   perturbación singular / convergencia débil.
5. **Completar la mecanización de Prop 8**: (i) punto-fijo/espectral, (vi) Hessianos del juego
   reducido, y las conclusiones de *trayectoria* de (iv). Elemental en prosa; falta pasarlo a Coq.
6. **Coeficiente de Hopf** en el filo $\min\Re\lambda=0$ y **dinámica lenta global a $m\ge3$**
   (caos de aprendizaje) — §5 ítem 1c.
7. **Librería de álgebra lineal (rango/SVD/norma de operador)** para los ∅ restantes: Props 12–17
   (bivector/Gram), empaquetado de Popoviciu como norma de operador, disonancia §8.5. Catalogados en
   `sources/coq-verification-table.md` como el mismo hueco recurrente.

**Síntesis.** El paper es rigurosamente honesto: 0 `Admitted`, 0 brechas silenciosas, auto-reporte
§6.4 fiel. Pero "un teorema 0-Admitted" en el sentido fuerte (una cadena mecánica cerrada de extremo
a extremo para el resultado central aplicado a su caso motivador) **no existe** — y el paper es
explícito en que no existe. Lo que sí existe: un teorema condicional completo en prosa (T1), una
instancia LQ cerrada en prosa (Prop 8), un puñado de lemas componentes genuinamente ⊢ en Coq
(Routh-Hurwitz 2×2, split $S_J/A$, identidad de Lagrange Props 9–11 dim. general, Obs. 9 N=2, Lema
1), y una frontera de lo abierto trazada con nombre. Cerrar el todo pasa, ante todo, por el ítem 1.
