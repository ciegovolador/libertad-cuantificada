src: reviews/ruthless-referee-review-2026-09-13.md (revisión de árbitro, solo lectura) leída y
     verificada contra el repo vivo en la sesión 2026-09-14, tras el cierre de Proposición
     3(ii) (`Prop3iiBilateralFixedPoint.v`, ver `reviews/division/series-plan.md` §3.1 y `TODOS.md`
     2026-09-14).
title: Acción sobre la revisión de árbitro — Fase 2 (P0 prosa) ejecutada 2026-09-14;
       checklist F (K.1, C15, K.12) y C4 cerrados 2026-09-17 (§5); A3 CERRADA entera
       —primera mitad 2026-09-17 (§6), segunda mitad 2026-09-18 (§7)—; Fases 3–5
       siguen diferidas con sus gates y decisiones D1–D4.
o/: Claude Code (sesiones 2026-09-14 y 2026-09-17)

## 0. Estado de la respuesta

La revisión propone un plan Fase 0–5. Esto es la **Fase 2 — arreglos P0 a nivel de frase**,
los «condiciones de reenvío» A1–A4, B1–B4 (partición), más C2 (rama + protocolo) y C3
(flecha ↔). El gate Coq del plan —Proposición 3(ii), que mantenía a Corolario 1 en ◐— ya
estaba cerrado el 2026-09-14 y quedó registrado en `reviews/division/series-plan.md` (§3.1, P1 gate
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
| B3 | columna softmax de K.2 dice la estabilidad rápida/la acotación casi segura «Conjeturada» aun cuando §6.4 marca lo contrario | L3511–3512 en vivo («Conjeturada»); la estabilidad rápida global falsa y la acotación casi segura lenta sin-piso están en filas §6.4 | **Confirmado** — ejecutado con estados single-valued |
| B4 | «exactamente una fila» violada por Proposición 3 (dos filas) | L1374 («3(i,iii–iv)») y L1411 («3(ii)») | **Confirmado** — ejecutado (cláusula de partes mecanizadas por separado) |
| C2 | «se mide» es protocolo sin ejecutar; estimador ∅; rama multiestable no nombrada | Título K.11 L4096; Prop 10 fila ∅ (L1414); Obs 6 ∅ (L1418) | **Confirmado** — ejecutado (título + dos costos nuevos) |
| C3 | «AC↔atención» conserva flecha bidireccional vs §2.3 | 5 sitios en vivo (L1410, L3323, L5233, L5244, L5964) | **Confirmado** — ejecutado (↔→→) |
| C4 | conteo 20/17/9 no se compone; «≈20/96» vs «17» | L2325 «Veinte lecturas —17 cabezas, nueve desplazamientos»; L348 «≈20/96 cabezas» | **Confirmado y EJECUTADO el 2026-09-17** — la deferencia era errónea: los datos **sí** estaban en `artifacts/lifegpt_probe.json`. Ver §5 |

## 2. Lo ejecutado (Fase 2, diff-listed)

`manuscript/paper.md`:

- **A1** (§4.4): Λ restringido al régimen hiperbólico ($\rho\neq1$, donde
  $\Lambda=\ln\rho(J)$); en la frontera no hiperbólica Λ=0 no separa: decide la
  linealización $|\lambda|=1$ + variedad central / acotación de la trayectoria.
- **A2** (§4.4; §6.5 ítem 7; umbral de la estabilidad rápida; enunciado canónico Ap. B): «cuatro escalas»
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
- **B3** (K.2 tabla comparativa): columna *softmax* de la estabilidad rápida → «Local, teorema la estabilidad rápida local;
  global, falsa (7/24)»; la acotación casi segura → «Mitad rápida ⊢; mitad lenta sin piso —refutada como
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

1. ~~**A3-instrumento**~~ **CERRADA ENTERA**: primera mitad el 2026-09-17 (§6: la premisa
   «sólo en la frontera» era de la brecha sin pesos, no de la familia — y la derivación
   «fuerza γ=1, λ=−1» de la revisión quedó **verificada**, como bicondicional, para la
   brecha sin pesos); segunda mitad el 2026-09-18 (§7: los dos cruces biseccionados por
   separado, desplazamiento medido a $2\times10^{-4}$ del presupuesto $O(\eta\mu')$ sobre
   18 configuraciones). Los residuos previos (`sources/gamma-cae-sobre-el-espectro-2026-09-11.md`,
   §2) quedan como contexto: interior alineado ~$10^{-3}$ a γ̂∈{0.877, 1.120, 1.364}. El gate
   P1 de la serie (`reviews/division/series-plan.md` §4, «A3 (residuo F.6.1)») ya no espera esto.
2. ~~**C4** (20/17/9)~~ **CERRADO 2026-09-17** (§5). La premisa de esta fila era falsa:
   el reparto sí es derivable, de `artifacts/lifegpt_probe.json`.
3. ~~**Verificaciones pendientes de la propia revisión**~~ **CERRADAS 2026-09-17** (§5):
   K.1 Hopf, C15 y K.12 «acota», las tres confirmadas contra el árbol vivo y corregidas. La
   `G2` (B.4 vs F.5) ya había quedado RESUELTA por la revisión misma.
4. **Fase 3/4/5** (barrido de estilo, edición manual, guardas de estilo §VIII): gated por
   D1 (adelgazamiento de §6.4), D2 (la estabilidad rápida canónico), D3 (contrato de rama de frontera).
   La Fase 5 además regenera `artifacts/paper.typ` y corre `LIBERTAD_REQUIRE_COQ=1`.

## 4. Decisiones que siguen abiertas para el autor (D1–D4 de la revisión)

- D1: §6.4 → tabla compacta de símbolos (la regla AGENTS.md de la que derivó el paper) o
  tabla anotada actual.
- D2: la estabilidad rápida «falsa en lo global, teorema en lo local» en una sola frase canónica.
- D3: contrato de rama de la frontera (γ=+1 eje de continuación, γ=−1 eje de ayuda,
  colapso en |γ|=1).
- D4: quién ejecuta las fases restantes.

## 5. Pasada del 2026-09-17 — las cuatro diferencias que quedaban sin decisión de autor

Ejecutada con aprobación explícita («do it»). Las tres verificaciones abiertas del checklist F
de la revisión, más C4, que estaba mal diferida.

- **K.1 (Hopf)** — la analogía se anulaba a sí misma: «emerge un **ciclo límite atractor**
  (órbitas cerradas, **como** en la Proposición 9(iv) … —neutras … **no atractoras**…)». Un Hopf
  supercrítico da un ciclo atractor; la Proposición 9(iv) es un centro lineal degenerado
  ($l_1\equiv0$), que el propio preámbulo de K.1 ya declaraba. La referencia es el **contraste**,
  no el parecido: «como en» → «a diferencia de». **Ejecutado.**
- **C15 (§6.1)** — «Cuatro resultados … **dos** de ellas de afirmaciones propias» no componía
  contra su propia lista: la estabilidad rápida refutada dos veces (Observaciones 7 y 8), la mitad lenta de la acotación casi segura,
  y la Proposición 14(v), que —lo dice la misma frase— «refuta el eslogan que el propio
  vocabulario de bivectores sugería». Son **cuatro de cuatro** sobre afirmaciones propias: el
  número verdadero era más fuerte que el impreso. **Ejecutado.**
- **K.12 («acota»)** — «$m=2$ dócil, $m\ge3$ salvaje … **acota** tanto la dinámica lenta … como
  … la multiplicidad de puntos fijos» afirmaba una cota no probada de ningún lado, en un párrafo
  que a renglón seguido niega toda identificación formal. Verbo corregido a «**separa el
  régimen** de», que es lo que el material sostiene. **Ejecutado.**
- **C4 (20/17/9)** — **la deferencia era el error**. Los datos estaban en
  `artifacts/lifegpt_probe.json` (y su script en `analysis/`), no fuera del repo. Derivado:
  **20 lecturas** (pares cabeza–desplazamiento) de **17 cabezas distintas** —tres cabezas
  (L2H2, L2H7, L3H2) aportan dos desplazamientos cada una—, masa mínima $0.403$. El conteo nunca
  componía porque mezclaba **tres denominadores**: pares, cabezas y desplazamientos de Moore.
  **Y había un segundo error que nadie había marcado**: de las 20 lecturas, **19** caen en los
  nueve desplazamientos de Moore y **una en $(2,-1)$, fuera del vecindario** —y anularla no
  cuesta nada (exactitud $1.00$ en `per_offset_knockout`)—. §2.3 llamaba «cabezas» a las
  lecturas; F.6.1 metía las veinte dentro de Moore. Corregido en las **tres** superficies que
  cargaban el número: `manuscript/paper.md` §2.3 y F.6.1, `sources/lifegpt-como-instrumento-2026-09-11.md`
  §(a), y `reviews/division/series-plan.md`. **Ejecutado.**

**Causa raíz atacada, no sólo el síntoma.** `tests/test_paper_numbers_match_artifacts.py`
existía desde el 2026-09-11 para exactamente esta clase de fallo —«el paper declara un número
medido, el repo tiene la medición, deben coincidir»— y **pasaba en verde con el error dentro**:
guardaba las exactitudes de ablación y las temperaturas, pero **ninguno de los conteos** que
describen el mismo artefacto. Extendida con `test_lifegpt_gather_counts_match_the_probe_artifact`
(lecturas, cabezas distintas, cabezas con dos desplazamientos, reparto Moore/fuera, cobertura de
los nueve, y masa mínima > 0.4, todo derivado del artefacto y no de la prosa). Verificada **no
vacua** inyectando los dos errores reales («20 cabezas», «veinte caen en Moore») más un conteo
de duplicados falso: los tres fallan. Suite del paper en verde (25 passed antes de la extensión;
6 passed en el archivo extendido).

**Lo que esta pasada NO tocó**, y sigue esperando decisión del autor: D1–D4 (§4) y, con ellas,
las Fases 3/4/5. (La demanda fuerte A3-instrumento, que esta sección daba por pendiente, cerró
después: §6 y §7.)

## 6. A3, primera mitad: la alineación no vive sólo en la frontera (2026-09-17)

`coq/theories/AlignedGapInTheInterior.v` (9 `Qed`, 0 `Admitted`; verificado en las **dos**
toolchains: `coqc` 9.1.1 nativo y `./coq/check.sh` código 0).

La demanda A3 pedía «exhibir parámetros alineados en el interior de un régimen ($|\gamma|\neq1$)».
La premisa de la que partía —«en el único caso mecanizado la ecuación del autovector **fuerza**
$\gamma=1$, $\lambda=-1$»— resultó **cierta de la brecha sin pesos y falsa de la familia**, y esa
distinción es todo el resultado:

- `unweighted_gap_aligned_iff_frontier` — con $h=(1,-1)$, alineado **syss** $\gamma=1$ y
  $\mu=-1$. Es exactamente la cuenta del árbitro, mecanizada como bicondicional y dejada
  **dentro** del archivo: podar la distinción de unidades rompe la compilación.
- `weighted_gap_is_aligned` — con $h=(1,-c)$, autovector izquierdo de $J_{\text{bil}}(c^2)$ con
  autovalor $-c$. **Sin hipótesis.**
- `aligned_gap_exists_in_the_interior` — para todo $\gamma>0$ con $\gamma\neq1$ hay brecha
  alineada cuya tasa anula el polinomio característico y cae **estrictamente fuera** del círculo
  unidad ($|\mu|=\sqrt{\gamma}$, la de la Proposición 3(iv)). **El interior no está vacío.**
- `alignment_and_frontier_are_decoupled` — y sin embargo el cruce sigue en $\gamma=1$. Esa es la
  carga: antes la hipótesis sólo se contrastaba donde el teorema ya sabía la respuesta; ahora se
  contrasta en un conjunto de **medida plena** y el cruce sigue siendo un hecho separado que
  puede fallar.
- `weighted_gap_vanishes_on_the_diagonal` — el funcional que funciona **sigue siendo una brecha**:
  antisimétrico, nulo exactamente sobre la diagonal reescalada $v_2=v_1/c$. Que existan
  autovectores izquierdos es trivial; que el que sirve sea una comparación entre los dos
  jugadores, no. El cambio de unidades ya es vocabulario del marco
  (`DiagonalGaugeSymmetrization.v`).
- `no_real_aligned_gap_when_gamma_negative` — alcance declarado: la rama $\gamma<0$ no tiene
  brecha alineada real.

**Prosa actualizada** (la concesión que este teorema refuta): §4.4 y Apéndice B.4 decían «en la
familia mecánica probada la alineación sólo se contrasta en la frontera (conjunto de parámetros
de medida cero)»; ahora declaran la dependencia de unidades y el desacople alineación/cruce.
Registro: `coq/_CoqProject`, fila en `coq/TEST_SUMMARY.md`, fila de §4.4 ampliada en
`sources/coq-verification-table.md`, y conteos de §6.4 **177→178 teorías / 38058→38245 líneas**
(los atrapó `test_paper_coq_counts_match_the_tree`, que falló en rojo hasta actualizarlos).

**Lo que NO cerraba entonces**: la segunda mitad de A3 —acotar el desplazamiento del cruce
**medido** contra el término $O(\eta\mu')$ en la instancia *softmax*, con el cruce interpolado
entre filas de grilla— es medición con el instrumento del Apéndice J, no álgebra. Cerró al día
siguiente: §7.

## 7. A3, segunda mitad: el cruce, biseccionado y gastado contra su presupuesto (2026-09-18)

Instrumento `analysis/crossing_budget.py`, artefacto `artifacts/lewin_crossing_budget.json`,
detalle completo en `sources/cruce-medido-contra-el-presupuesto-2026-09-18.md`.

Se deja de interpolar: los dos cruces se **bisecan por separado** —el predicho
($g\lambda'-\mu'=0$) y el medido ($\lambda_0-1=0$)—, con una corrida completa del instrumento
por evaluación. 18 cruces, 595 corridas, $\mu'\in[0.1,\,2.2]$ (rango de 22×), tres semillas,
los dos ejes del Apéndice J y las dos variantes del instrumento.

- **La forma $O(\eta\mu')$ es la correcta**, y eso se midió en vez de suponerse: el
  desplazamiento escala como $\mu'^{0.96}$ sobre el rango de 22×.
- **La constante es $2\times10^{-4}$**: la fracción gastada del presupuesto es constante,
  $\rho\in[1.98,\,2.15]\times10^{-4}$ en las 18 configuraciones ($\pm4\,\%$ alrededor de
  $2.06\times10^{-4}$), con desplazamiento peor $2.31\times10^{-5}$ en multiplicador contra un
  presupuesto de hasta $0.11$. **El cruce gasta el 0.02 % de lo que la teoría le concede.**
- El signo es sistemático en las 18 (la frontera medida pide algo **más** transmisión que la
  forma cerrada), las dos variantes del instrumento coinciden a menos del 1.7 %, y la
  conversión a primer orden reproduce el valor biseccionado a menos del 4.2 %.

**Dos hallazgos sobre la lectura, no sobre la matemática.** (a) La regla de selección del
propio instrumento —el autovalor más cercano al multiplicador predicho— **entrega la selección
al cúmulo conservado** dentro de $|\lambda'-\lambda'_{\text{cruce}}|<2\times10^{-4}$, que es
justo la ventana sobre la que pregunta A3, y ahí devuelve un desplazamiento de **exactamente
cero**: la primera corrida de este trabajo reportó ese cero en las ocho configuraciones del
instrumento registrado. Reemplazada por selección **por autovector** (el modo que lleva la
cultura a lo largo de la identidad de $P$), continua a través del cruce y sin predicción a la
cual apuntar. (b) En el cruce del multiplicador del instrumento de registro el modo de
transmisión pasa por $1$, que es donde vive su variedad conservada, y quedan degenerados a
$2\times10^{-9}$: **ninguna regla los separa ahí**. El cruce lo *localizan* las dos variantes;
lo *certifica* sólo la v3.

**Y la comprobación que importa más que el hallazgo**: las 13 filas impresas del Apéndice J se
releyeron con la regla independiente — las dos reglas eligen el mismo autovalor en las 13,
segundo solapamiento $\le6\times10^{-4}$, y la lectura reproduce la registrada a
$8.2\times10^{-7}$. La ventana de traspaso no toca la tabla publicada (su fila más cercana a la
frontera está a 76× el borde, que también se biseca).

**Prosa actualizada**: Apéndice J (dos párrafos nuevos, y la afirmación «cruza 1 **exactamente**
donde $R_0$ cruza 1» deja de ser una interpolación), §4.6, §4.4, Apéndice B.4 y la fila del
ledger de §5. **Guarda**: `test_crossing_budget_numbers_match_the_artifact` en
`tests/test_paper_numbers_match_artifacts.py` ata las cifras impresas al artefacto —conteo de
configuraciones, corridas, rango de $\mu'$, exponente, ventana de $\rho$, desplazamiento peor,
las dos verificaciones cruzadas y la relectura de las 13 filas—, verificada **no vacua** con
cuatro inyecciones (intervalo más apretado que la medición, exponente copiado de la hipótesis,
conteo de configuraciones inflado, una fila perdida en la relectura).

**Lo que queda abierto, dicho como tal**: de dónde sale la constante $2\times10^{-4}$. La
explicación natural —el cruce es transcrítico, así que $u^*=1-1/R_0$ se anula ahí y apaga el
acoplamiento— **no** es lo que ocurre: la cultura adoptada medida en el cruce vale
$1.4$–$4.2\times10^{-2}$. La constante está medida, no derivada.
