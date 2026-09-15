src: reviews/ruthless-referee-review-2026-09-13.md (revisión de árbitro, solo lectura) leída y
     verificada contra el repo vivo en la sesión 2026-09-14, tras el cierre de Proposición
     3(ii) (`Prop3iiBilateralFixedPoint.v`, ver `sources/series-plan.md` §3.1 y `TODOS.md`
     2026-09-14).
title: Acción sobre la revisión de árbitro — Fase 2 (P0 prosa) ejecutada; A3-instrumento,
       C4 y Fases 3–5 diferidas con sus gates y decisiones.
o/: Claude Code (sesión 2026-09-14)

## 0. Estado de la respuesta

La revisión propone un plan Fase 0–5. Esto es la **Fase 2 — arreglos P0 a nivel de frase**,
los «condiciones de reenvío» A1–A4, B1–B4 (partición), más C2 (rama + protocolo) y C3
(flecha ↔). El gate Coq del plan —Proposición 3(ii), que mantenía a Corolario 1 en ◐— ya
estaba cerrado el 2026-09-14 y quedó registrado en `sources/series-plan.md` (§3.1, P1 gate
CERRADO). Esta pasada verifica cada cita contra el árbol vivo (la disciplina de línea-a-árbol
de la propia revisión), corrige lo que estaba mal, y **no** toca Fase 3/4 (estilo) ni Fase 5
(guardas de estilo) porque están gateadas por las decisiones D1–D4.

## 1. Verificación de cada hallazgo (paso 2 de la skill: no se confía en las citas)

| ID | Afirmación de la revisión | Verificado contra el árbol vivo | Veredicto |
|---|---|---|---|
| A1 | Λ=0 «marca la misma frontera» es falso en la frontera no hiperbólica (contraejemplo del Ap. B) | `paper.md` L742–748 (pre-edición) decía exactamente eso; el contraejemplo `x±x³` está en el Ap. B; el cuerpo en L691–694 ya concedía «ni Λ ni ρ particionan» | **Confirmado** — ejecutado |
| A2 | «cuatro escalas» con κ₀=0 falsa como está escrita; κ₀ es límite η_s→0⁺; rama γ≥0; 3 frases afectadas | L744–746, L957, L3421 en vivo; el Ap. B (L1539–1550) ya era correcto (κ₀ necesario-no-suficiente; límite exacto en η_s→0⁺) | **Confirmado** — ejecutado (cuerpo + enunciado canónico Ap. B L1486; el apéndice detallado se dejó intacto, como pedía la revisión) |
| A3 | alineación contrastable solo en medida cero en la familia mecánica; instancia softmax la instala de diseño; cruce interpolado; demanda interior + cota | Prose en L740 y B.4 L1581 en vivo. La afirmación técnica de fuerza «2×2, a=1 ⇒ γ=1, λ=−1» **no está en ningún `.v` ni fuente** del árbol (solo en cabeza de la revisión); no se adoptó a ciegas a la prosa | **Confirmada la sobre-carga de «falsable»** — re-escalado el volumen de contrastación en §4.4 y B.4. **No verificada** la derivación específica «fuerza γ=1, λ=−1»: se difiere a la pasada P1 con el instrumento (fila 2) |
| A4 | «reglas divergen» excede el ledger; «no es una patología numérica» contradice el soporte | L3285–3291: la parentética previa ya declaraba «no está probado; con paso constante se observa»; el párrafo siguiente sobre-nombraba | **Confirmado** — ejecutado (se ata «divergen» a K.14/observación; la no-coercividad queda como lo demostrado) |
| B1 | §6.1 «demostrados» para 5 resultados que el ledger marca ◐/∅/⊢ | Ledger L1375 (P7 ⊢), L1390 (T1 ◐), L1395 (P9 ◐), L1413 (P6 ∅), L1417 (Lema 2 ∅) | **Confirmado** — ejecutado |
| B2 | «promedio 2.0 demostrado (Corolario 6)» vs fila ◐ | Corolario 6 ◐ en L1404 («instancia Regla 30, T=2 ⊢; general n ∅») | **Confirmado** — ejecutado (tres registros declarados) |
| B3 | columna softmax de K.2 dice (H1)/(H4) «Conjeturada» aun cuando §6.4 marca lo contrario | L3511–3512 en vivo («Conjeturada»); (H1) global falsa y (H4) lenta sin-piso están en filas §6.4 | **Confirmado** — ejecutado con estados single-valued |
| B4 | «exactamente una fila» violada por Proposición 3 (dos filas) | L1374 («3(i,iii–iv)») y L1411 («3(ii)») | **Confirmado** — ejecutado (cláusula de partes mecanizadas por separado) |
| C2 | «se mide» es protocolo sin ejecutar; estimador ∅; rama multiestable no nombrada | Título K.11 L4096; Prop 10 fila ∅ (L1414); Obs 6 ∅ (L1418) | **Confirmado** — ejecutado (título + dos costos nuevos) |
| C3 | «AC↔atención» conserva flecha bidireccional vs §2.3 | 5 sitios en vivo (L1410, L3323, L5233, L5244, L5964) | **Confirmado** — ejecutado (↔→→) |
| C4 | conteo 20/17/9 no se compone; «≈20/96» vs «17» | L2325 «Veinte lecturas —17 cabezas, nueve desplazamientos»; L348 «≈20/96 cabezas» | **No ejecutado**: pide el reparto actual (cabeza, desplazamiento) de LifeGPT — datos que no están derivados en el repo. Se difiere como verificación de datos (fila 3) |

## 2. Lo ejecutado (Fase 2, diff-listed)

`manuscript/paper.md`:

- **A1** (§4.4): Λ restringido al régimen hiperbólico ($\rho\neq1$, donde
  $\Lambda=\ln\rho(J)$); en la frontera no hiperbólica Λ=0 no separa: decide la
  linealización $|\lambda|=1$ + variedad central / acotación de la trayectoria.
- **A2** (§4.4; §6.5 ítem 7; umbral de (H1); enunciado canónico Ap. B): «cuatro escalas»
  corregido a «tres escalas + cuarta recuperada en el límite $\eta_s\to0^+$ (necesaria, no
  suficiente, a paso finito)», en la rama γ≥0; el cuerpo ahora declara la rama que el
  apéndice ya tenía.
- **A3** (§4.4 «Restricción falsable»; B.4): re-escalado el volumen real de contrastación —
  en la familia mecánica la alineación solo se contrasta en la frontera (medida cero); en
  la instancia *softmax* es de diseño y la medición acota cuánto la mueve el acoplamiento
  no planeado (residuo $\propto\eta\mu'$). **No** se escribió la derivación «fuerza γ=1,
  λ=−1» por no estar verificada.
- **A4** (K.7, bloque «En el vocabulario del marco»): la divergencia de las reglas queda
  atada a la observación con paso constante (K.14) y marcada no-probada; la no-coercividad
  queda como lo demostrado; se eliminó «no es una patología numérica ni un artefacto del
  paso».
- **B1** (§6.1 ítem 1): «demostrados» → «demostrados en el alcance que cada fila del ledger
  §6.4 declara —P7 ⊢ completa; T1 y P9 ◐ (núcleo ⊢, eslabones ∅); P6 y Lema 2 ∅—».
- **B2** (§6.1/L.4): «promedio 2.0 demostrado» → tres registros: analítico (n=3), numérico
  (24/24 y 32/32), Coq ⊢ (Regla 30, T=2); general n ∅ (Corolario 6, ◐).
- **B3** (K.2 tabla comparativa): columna *softmax* de (H1) → «Local, teorema (H1-loc);
  global, falsa (7/24)»; (H4) → «Mitad rápida ⊢; mitad lenta sin piso —refutada como
  coercividad; el weight decay la restaura». Se eliminó el último «Conjeturada» del árbol.
- **B4** (§6.4 preámbulo de partición): «cada resultado —o cada parte de un resultado que se
  verifica por partes, como la Proposición 3— aparece en exactamente una fila».
- **C2** (K.11 + Prop 10): título → «se mide por protocolo»; nuevos costos honestos en la
  Prop 10: estimador $\widehat B_A$ sin construir (∅) y elección de rama multiestable
  nombrada como requisito no especificado.
- **C3**: 5 sitios «AC↔atención»/«Conway↔atención» → «→».

No se tocó nada de Coq en esta pasada; el diff previo (Prop 3(ii), guardas, ledger) quedó
como estaba.

## 3. Diferido (gates declarados, no olvido)

1. **A3-instrumento** (la demanda fuerte del árbitro): exhibir un conjunto alineado
   **interior** ($|\gamma|\neq1$) fuera de diseño y acotar el desplazamiento del cruce
   contra el término $O(\eta\mu')$. Los residuos ya medidos (`sources/gamma-cae-sobre-el-
   espectro-2026-09-11.md`, §2) cubren parte: interior alineado ~$10^{-3}$ en la instancia
   *softmax* a γ̂∈{0.877, 1.120, 1.364}, residuo $\propto\eta\mu'$. La pasada P1 de la serie
   (`sources/series-plan.md` §4, gate P1 «A3 (residuo F.6.1)») es el lugar: necesita el
   instrumento Ap. J (interpolación del cruce entre filas de grilla) y verificar o refutar
   la derivación «fuerza γ=1, λ=−1» de la revisión antes de decidir si entra a la prosa.
2. **C4** (20/17/9): hay que derivar el reparto actual de lecturas de LifeGPT
   (cabeza, desplazamiento) o corregir el «≈» de §2.3; los datos no están en el repo como
   tabla derivable hoy.
3. **Verificaciones pendientes de la propia revisión** (su checklist F): K.1 Hopf
   «atractor» vs «no atractoras» (L3468); C15 recuento de refutaciones propias (§6.1). La
   `G2` (B.4 vs F.5) ya quedó RESUELTA por la revisión misma; K.12 «acota» (L4155) sin
   verificar.
4. **Fase 3/4/5** (barrido de estilo, edición manual, guardas de estilo §VIII): gated por
   D1 (adelgazamiento de §6.4), D2 ((H1) canónico), D3 (contrato de rama de frontera).
   La Fase 5 además regenera `artifacts/paper.typ` y corre `LIBERTAD_REQUIRE_COQ=1`.

## 4. Decisiones que siguen abiertas para el autor (D1–D4 de la revisión)

- D1: §6.4 → tabla compacta de símbolos (la regla AGENTS.md de la que derivó el paper) o
  tabla anotada actual.
- D2: (H1) «falsa en lo global, teorema en lo local» en una sola frase canónica.
- D3: contrato de rama de la frontera (γ=+1 eje de continuación, γ=−1 eje de ayuda,
  colapso en |γ|=1).
- D4: quién ejecuta las fases restantes.