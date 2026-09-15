# Referee review a fondo — pasada ruda de revista de matemáticas

- **Fecha:** 2026-09-13
- **Objetivo de la revisión:** `manuscript/paper.md` (5,988 líneas, ~506KB, español)
- **Estado:** solo lectura. **No se editó nada** del paper. Persistido como revisión + plan de acción.
- **Referencia de líneas:** tomadas contra el árbol git actual (`a37a781`, 2026-09-12); cualquier edición posterior debe re-verificar cada cita contra el archivo vivo (disciplina de revisión del proyecto).
- **Método:** lectura completa (8 subagentes), ~10 lecturas de verificación directas de ventanas críticas, 3 inmersiones adversariales (núcleo de bifurcación; cadena dinámica/caos; claims de framework) + auditoría propia del ledger §6.4 y de la tabla K.2.

---

## Veredicto de portada

El paper es **honesto donde importa** (el ledger: 0 `Admitted`, dos `Axiom` con contenido declarados, ~82 `Hypothesis` externas declaradas por fila, marcas ‍⊢/◐/∅ por resultado) pero su **prosa promocional supera al ledger en al menos seis puntos de carga**, y tres de ellos no son fallos de presentación sino **overclaims matemáticos falsos exactamente en el régimen donde se aplican**. Un árbitro de revista tope invitaría a revisión — no rechazo — por la solidez de la maquinaria de divulgación, pero haría de los tres overclaims y de las contradicciones ledger-vs-prosa condiciones de aceptación.

---

## A. Errores / overclaims matemáticos (condiciones de reenvío)

### A1. "Λ=0 marca la misma frontera" es falso en la propia frontera que afirma marcar
- El enunciado del cuerpo (L742–744): "$\Lambda=0$ … marca la misma frontera entre contraer y expandir."
- El **contraejemplo está en el propio Apéndice** (L1511–1513): "$x_{t+1}=x_t-x_t^3$ tiene $\lambda=1$ … estable, $…\Lambda=0$; $x_{t+1}=x_t+x_t^3$ tiene el mismo $\lambda=1$ y es inestable" — mismo Λ, misma |λ|=1, destinos opuestos; L1508 marca esa fila "inconclusa".
- El cuerpo concede (L691–694): "**Ni Λ ni ρ particionan los destinos.**"
- **Diagnóstico:** un exponente de Lyapunov a cero es solo signo; en el punto no hiperbólico la frontera de separación la da |λ|=1 de la linealización, no Λ=0. La frase del cuerpo contradice al apéndice del mismo paper.
- **Arreglo (3 líneas):** restringir Λ a la frontera hiperbólica/punto fijo con $\rho \neq 1$: "Λ=0 no separa en la frontera no hiperbólica; el separador es |λ|=1 en la linealización."

### A2. La "cuarta escala" κ₀=0 no es la frontera exacta — es el límite η_s→0
- L956–957: "$\gamma=1$, $|\lambda|=1$, $\Lambda=0$ y $\kappa_0=0$ son la misma frontera a cuatro escalas" — **falso como está escrito**.
- El cómputo exacto discreto del apéndice (L1537–1538): "$|\mu|<1 \iff \eta_s<2\,\mathrm{Re}\,\lambda/|\lambda|^2$"; L1540–1541 "κ₀>0 es **necesario pero no suficiente**"; L1544–1545 "en el límite $\eta_s\to0^+$ se recupera exactamente $\kappa_0>0$".
- κ₀=0 es la degeneración de continuo de otra curva, no una cuarta lectura del mismo cruce.
- **La rama γ≥0 SÍ está documentada** (Ap. B, L1523–1524; §6, L990) — el apéndice está bien; es el cuerpo el que la omite.
- **Tres frases afectadas:** L744–746 (versión "a tres escalas", con κ₀ como paréntesis), L956–957 ("a cuatro escalas"), L3420 ("tres umbrales γ=1/|λ|=1/Λ=0").

### A3. La hipótesis de alineación es satisfacible solo en la frontera en la familia mecánica, y falta el presupuesto de error del cruce
- Hipótesis (B.4/H.2, L1576): "El funcional de brecha es autovector izquierdo del mapa acoplado."
- En el único caso **mecanizado** (2×2, a=1), la ecuación del autovector fuerza γ=1, λ=−1: **la alineación vale exactamente en la frontera que el teorema pretende certificar, y en ningún interior**.
- La "restricción falsable" (L740, L1580) es, por tanto, contrastable solo en un conjunto de parámetros de medida cero dentro de la familia probada.
- La instancia estrella *softmax* instala la hipótesis **por diseño** (L850: "en el instrumento la alineación es de **diseño**, la logística de adopción tiene su tasa como autovalor por construcción"); §4.6 mide "¿el acoplamiento P↔E no planeado mueve un autovalor de construcción?", que es otra proposición.
- Residuos cuantificados (L805–807, Ap. J L2921–22, $2\times10^{-3}$ a norma baja μ′≤0.1) pero el cruce mismo se **interpola** entre puntos de grilla (ninguna fila con rate=0; L2888 vs L2891) con residuo ≲2.3×10⁻⁴ mientras el término de desalineación es O(μ′)=O(1) en el cruce.
- **Demanda:** exhibir parámetros alineados en el interior de un régimen (|γ|≠1) y acotar el desplazamiento del cruce medido contra el término O(μ′).

### A4. La frase de "divergencia" de (H4) excede el ledger, y "no es una patología numérica" se contradice con los propios números
- Resultado en el ledger — exacto y bien acotado (L3290): "(H4) … sube de «conjeturada» a **sin piso —refutada como coercividad—**"; el `.v` declara su propio alcance (`FreeEnergyUnboundedBelow.v`, mitad LENTA, a lo largo del rayo de escala).
- El exceso (L3288–3289): "**el jugador afila su atención sin límite y sus reglas divergen.** No es una patología numérica ni un artefacto del paso."
- Las propias líneas previas (L3283–3286): "Que $\|\theta_k\|$ diverja desde un θ₀ genérico **no está probado** —el descenso podría estancarse en un estacionario fuera del rayo—; con paso constante **se observa**".
- Sin-piso ⟹ no-coercividad es teorema; "las reglas divergen genéricamente" no lo es. Y "no es una patología numérica" contradice retóricamente el propio soporte (la observación numérica).
- **Arreglo:** atar "diverge" a la observación con paso constante (K.14) o quedarse en "refutada como coercividad".

---

## B. Contradicciones ledger-vs-prosa (confirmadas contra la tabla §6.4, L1366–1419)

### B1. §6.1 dice "demostrados" para piezas que el ledger marca ◐/∅
- L1020: "**Teorema 1, Proposiciones 6, 7 y 9, Lema 2** (Apéndice K; **demostrados** …)".
- Ledger: Teorema 1 **◐** (L1392), Proposición 6 **∅** (L1413), Proposición 9 **◐** (L1395), Lema 2 **∅** (L1417). Solo Proposición 7 es ⊢ (L1375).
- §6.4 lleva el preámbulo de "dos ejes" (L1345–1346) que reconcilia, pero §6.1 nunca lo enuncia.

### B2. "promedio 2.0 está **demostrado** (Corolario 6)" (L5596) vs fila Corolario 6 = **◐** (L1404)
- Solo "la instancia concreta Regla 30, T=2" está ⊢; "el caso general n sigue ∅".
- Los 24/24 y 32/32 (L5583–5589) son enumeración numérica, no Coq.
- **Arreglo:** declarar los tres niveles en la misma frase — analítico para todo n (caso n=3), Coq ⊢ para Regla 30/T=2, numérico para la clasificación 24/32.

### B3. La columna softmax de K.2 sigue diciendo (H1)/(H4) "Conjeturada" (L3510–3511)
- vs "(H1) **global** … es **falsa**" (L3195), "(H4) … **refutada como coercividad** en su mitad lenta" (L3290), y la fila Teorema 1 del propio ledger "(H1) … global, falsa" (L1392).
- **La columna de la tabla comparativa quedó obsoleta;** debe heredar los estados single-valued de §6.4.
- Nota K.2: la misma tabla dice correctamente "Borkar (Hecho 5) | Importado, **no verificado para softmax**" (L3509) — el formato es honesto, solo los estados (H1)/(H4) están vencidos.

### B4. El paso decisorio de la frontera lleva ∅, y la partición "exactamente una fila" falla en su propia frase
- Corolario 1 (◐) es "Proposición 3(ii) especializada a a=1, y esa proposición sigue **∅**" (L1393, L1411).
- La comparación de magnitud √|γ|≷1 está ⊢ para los seis rangos; la **clasificación dinámica completa** (destino: escape, rotación neutra, contracción, filo, sin punto fijo único) no está mecanizada.
- Partición (L1362–64): "cada Definición, Proposición, Lema, Corolario y Observación aparece en **exactamente** una fila" — violada por la propia Proposición 3 (dos filas: L1374 "3(i,iii–iv)", L1411 "3(ii)").

---

## C. Problemas estructurales / conceptuales

### C1. Boletín del propio ledger
Aprox. **24 ⊢ / 16 ◐ / 16 ∅** filas. La maquinaria central se aglomera en ◐/∅: Teorema 1 ◐, Corolario 1 ◐ (sobre ∅), Proposición 9 ◐ (clasificación de trayectorias ∅), Proposición 10 ∅ (sonda nunca construida), Observación 6 ∅, Lema 2 ∅. El paper se declara así **un paper-de-hipótesis cuya dinámica titular está a medio probar**; la pregunta es si la prosa (L744, L956, L3288) permite confundir ◐ con ⊢.

### C2. La refutación de (H1) global se propaga a la sonda y al no-go
(H1) global **falsa** (L3195–96; 7/24 instancias con repertorios distintos) es a la vez el resultado más afilado y lo que anula la premisa de observación-en-reposo de **ambos**: la Observación 6 (L4098–4111; sin x\*(θ) único no hay qué observar en instancias multiestables) y la sonda Reina Roja de dos niveles (Proposición 10). El paper declara costos honestos (L4138–42) pero **nunca nombra la elección de rama**.
Además: "La Reina Roja tampoco se siente: se mide" (L4095) es un protocolo, no una medición: **estimador ∅** (L1414), Observación 6 **∅** (L1418), y el Apéndice J reporta |λ₀| y cruces R₀=1 — nunca un B̂_A medido. Debe leerse "protocolo no ejecutado" donde "se mide" suena a hecho.

### C3. La flecha "↔" del puente CA excede la dirección probada
Proposición 1 (L313–330) es honestamente una semi-conjugación de límite CA→atención bajo claves one-hot + φ + reemplazo-sin-residual, con tres salvedades declaradas (L2088–2096: "A T>0 la igualdad se rompe"). Pero el resumen "el puente **exacto AC↔atención** a T→0" (L5243) conserva la flecha bidireccional, y §2.3 niega atención→CA para cabezas reales sin φ (L346–359). Reemplazar ↔ por → en cada sitio de resumen.

### C4. El conteo 20/17/9 no se compone
L2324: "Veinte lecturas de recolección —17 cabezas distintas, sobre nueve desplazamientos—": quedan 3 lecturas sin explicar, y el "≈20/96 **cabezas**" de §2.3 (L348) colisiona con "17 cabezas específicas" de F.6.1 (L2328) bajo un "≈" que oculta la diferencia. Reportar los 20 pares (cabeza, desplazamiento) o corregir el "≈".

---

## D. Retiradas / degradaciones de la pasada anterior (disciplina de cross-reference)

La pasada ruda **retira dos y degrada tres** ítems que yo mismo listé como P0/P1 en la primera entrega:

- **Δ_fast = 1−αβ vs β−α ≶ 2: NO es una contradicción.** Son capas distintas: `tr J = (2+α−β)/Δ` (L3926–27), el criterio de régimen ES el signo de tr J (K.9, L3934–37; F8, L2036–38). Δ_fast = det(I−M_fast) es el denominador del resolvente / hipótesis de estabilidad de la capa rápida. **Retirado** — sin embargo el rótulo "medida de estabilidad" (L3914) es genuinamente engañoso (Δ→2 es el borde neutro período-4, γ=−1; el margen verdadero es el simétrico |λ|=√|αβ|).
- **m (K.12) vs R (K.13): objetos distintos**, con descargo explícito de no-identificación (L4162–67, L4541–42). **Retirado.**
- **Apéndice H "no desarrollada" + "lemas demostrado": consistente.** "demostrado" modifica lemas internos (métrica de Levenshtein; codimensión de generación); el marco autoriza la categoría en la misma oración (L2517; "SGA queda genuinamente abierto", L2537). Degradado a riesgo de lectura (estilo).
- **Residuo 10⁻⁵ vs 10⁻⁴: se resuelve en texto** — Apéndice J desambigua (L2911, L2914–17); "10⁻⁵ en las 13" de §4.6 es un peligro de presentación, no un error. Absorbido por el punto del cruce-interpolado de A3.
- **B.4 vs F.5 (familia de cuatro anclas, L1617–20 vs L2233–46): aún NO verificado** — se mantiene como P1 de verificación, no como contradicción confirmada.
- **K.1 Hopf "atractor" vs "no atractoras" (L3468):** sin verificar; se mantiene P2 abierto.
- **Count C15 (§6.1 "dos de ellas de afirmaciones propias", L1156–60):** la lista menciona cuatro refutaciones de las que (H1) y (H4) son hipótesis propias; "dos" no se compone de forma obvia. P2.

---

## E. El registro de chat (la queja original) — ahora clasificado como síntoma, no como enfermedad

Contadores sobre el archivo vivo: "más abajo" ×19, "más arriba" ×11, "de arriba" ×26, "un piso más/arriba" ×10 (~70 punteros espaciales), "conviene" ×14, "acá" ×15, "honest(…)"/"Alcance honesto" ×16, cabeceras de estatus-tipo-plantilla ~25 ("El estatus de (H1), en corto." L113; "Qué es nuevo acá y qué no." L332; "Sin inflar." L373; "De regalo." L4361; "Alcance, dicho sin rodeos" L4522; "Qué es y qué no es esto." L5783; "Cierre de §5, ítem 1(a)." L4577; "Falta para ser resultado:" ×3), diálogos con auto-respuesta (L3212/3220, L5225–27, L5264–66), y el motivo de edición de sesión ("dos versiones anteriores se retiraron" L776, L2851–52; "trasladado de §2.3" L2322; el changelog dentro del teorema, L4601–603).

**La tesis estructural:** el registro es el **corolario en prosa de un ledger que se auto-cronica** — filas de §6.4 que narran su propia revisión ("**(iv) cerrado 2026-09-11**", L1379; "el propio archivo lo dice en un comentario desde julio de 2026", L1395). Es el mismo bug de §VIII (no auto-referencia) con otro disfraz, y es también el mecanismo por el que entraron los overclaims de la sección A: una frase más escrita respondiendo a un objetor, una cabecera más sin calificar.

---

## F. Lo que sobrevive al escalpelo (un árbitro debe ser justo)

- **Maquinaria de divulgación: ejemplar.** 0 `Admitted`, los dos `Axiom` auditaron y se muestra que no sostienen resultados numerados (L1352–1360), ~82 `Hypothesis` externas declaradas por fila, bloque nativo mathcomp honestamente separado del bundle WASM.
- **Proposición 3(iv)** (|λ±|=√|γ|, bicondicional) es exacta, con hipótesis, prueba en G.6 (L2406–07) — nada que arreglar; L740 "γ∈{0,1}" verificado correcto.
- **Proposición 13** (imposibilidad del caos acotado escalar, Poincaré–Bendixson) es grado-teorema con caveats honestos; **el caos nunca se vende como probado** — m≥3 lleva ~ y el coeficiente de Hopf decisivo se declara sin hacer (L907–12). Capítulo de dinámica: B+ de honestidad.
- **Historia de gauge (iii-bis)** de la partición S_J+A: totalmente resuelta con testigos, exactitud en el gauge óptimo y bicondicional de simetrización ⊢; la historia de R₀=1 vs "tasa=1" (artefacto de reloj, L2854–61) muestra cuidado real. **La frontera γ=1 no cuelga de unidades** (γ=u′(v) adimensional; disciplina declarada, L1580, L2940–42).
- **κ₀ ≠ κ(P,E)** explícitamente desambiguado (L1473); ω_cycle = √(2/Δ) = √(det J) verificado por álgebra directa (L3926–38); período 2π/ω correcto en el dominio continuo, sin mezcla con el "período 4" discreto.

---

## G. Conjunto de revisiones exigidas por el árbitro (antes de cualquier camino de aceptación)

1. **Corregir A1–A4 a nivel de frase** — restringir Λ al régimen hiperbólico; etiquetar κ₀ como límite η_s→0; exhibir un conjunto alineado interior + cota de desplazamiento del cruce, o re-escalar "falsable"; atar "reglas divergen" a la observación con paso constante.
2. **Igualar prosa al ledger**: §6.1 "demostrados" (B1), "2.0 está demostrado" (B2), columna softmax de K.2 (B3), flecha "↔" (C3).
3. **Resolver B4**: mecanizar la Proposición 3(ii) o dejar de apoyar la narrativa de la frontera en el Corolario 1; reparar "exactamente una fila".
4. **Nombrar la rama multiestable** en el protocolo Reina Roja y marcar "no ejecutado" el estimador de la Proposición 10 hasta construirlo (C2).
5. **Verificar B.4 vs F.5** (P1 pendiente de la pasada mía) y reportar el protocolo 20/17/9 (C4).
6. **Posicionar contra la literatura de in-context-learning-como-dinámica** (atención-como-gradiente, induction heads, attention sinks) — K.2 cita Katharopoulos, pero el árbitro necesita la frontera de novedad declarada.
7. **Bloqueo editorial en revista tope:** 12 apéndices + filas de ledger que se auto-cronican deben pasar a formato enunciado/prueba/referencia-al-ledger; adelgazar §6.4 a su resumen ⊢/◐/∅ (la regla AGENTS.md de la que el paper derivó) — que de paso mata lo peor del registro E.

---

## H. Plan de acción de ejecución (fases)

### Fase 0 — Decisiones a fijar antes de editar
- D1. Alcance de §6.4: adelgazar a símbolos compactos (detalle en `sources/coq-verification-table.md`) o conservar la tabla anotada.
- D2. Estatus canónico de (H1): "falsa en lo global, teorema en lo local, K.13 la refuta" — en una sola frase.
- D3. Contrato de rama de la frontera: γ=+1 eje de continuación, γ=−1 eje de ayuda, colapso en |γ|=1.
- D4. ¿Quién ejecuta las fases: yo, una pasada de verificación, o el autor para los claims con implicación fuerte?

### Fase 1 — Adjudicación matemática (solo lectura)
- A3: presupuesto del cruce (necesita el instrumento Ap. J).
- C2: elección de rama multiestable.
- Verificación B.4 vs F.5 y K.12 "acota" (verbo suelto, L4155).

### Fase 2 — Arreglos P0 (diff-listed, ~7 líneas-clase)
A1–A4; B1–B3; B4 (partición "exactamente una fila").

### Fase 3 — Barrido mecánico de estilo (bajo riesgo, orden fijo)
S-espacial (~70 punteros → referencias estructurales o cortar) → "conviene"×14 / "acá"×15 → cabeceras de estatus → coloquialismos mecánicos.

### Fase 4 — Estilo manual (sensible)
Narración de proceso (L776, L2851–52, L2322, L4601–603, filas §6.4 auto-crónicas — gated por D1); desactivar Q&A (L3212/3220, L5225–27, L5264–66, L4477, L949); motivo honest-×16; humor quirúrgico (L829–30).

### Fase 5 — Guarda (no vuelva a ocurrir)
- Detector en `STYLE_GUIDE.md` §VIII (lista grep: `conviene`, `más abajo`, `más arriba`, `un piso más`, `vuélvase acá`, `Falta para ser resultado`, `Alcance honesto|honest`, `se retiraron`, `acá`).
- Regenerar `artifacts/paper.typ` (`python3 analysis/build_pdf_typst.py`) y `typst compile` tras Fases 2 y 4 (el `.typ` en disco sigue corrupto del trabajo de sesiones previas — stream separado).
- `LIBERTAD_REQUIRE_COQ=1 pytest tests/` si se movió alguna frase adyacente a matemática.

---

## I. Simplificar por generalización — repeticiones, duplicados y omisiones (añadido 2026-09-13)

Pasada DRY/KISS/GRI con evidencia sobre el archivo vivo. Todo verificado; sin ediciones al paper.

### G — Oportunidades de generalización (patrón productivo del proyecto: un enunciado + instancias)

- **G1. La "frontera crítica": una sola afirmación canónica.** La misma claim aparece **6 veces** ("una sola frontera" ×1, "misma frontera" ×5; "tres lecturas de un cruce" ×2) en L745, L956 y L3420 — conjuntamente inconsistentes en el número de escalas (tres vs "cuatro con κ₀" L744–46, cuatro L956–57, tres umbrales L3420). La redundancia protectora guardaba un enunciado y degeneró en la contradicción A2 (la rama γ≥0 y el carácter de límite η_s→0 de κ₀ están solo en el apéndice). **Propuesta:** una afirmación canónica con rama (γ≥0) + una línea sobre la escala κ₀; las otras cinco remiten. Mata A2 y la repetición juntos.
- **G2. El "principio de medición por perturbación": un canon + tabla de anclas.** El mismo principio está enunciado en **5+ sitios**: §3.2 (Obs 2), B.4 ("forma general", bloque-cita L1622–24), Apéndice C (filtro KL, R=2), K.11 (bivectors), F.5 ("cuatro anclas distintas del mismo principio", L2232–33; + la cuarta ancla de no-certificación-por-tests, Wolfram 2026, L2238–42), más §6.2 (precedente ruliológico). **Cierre del P1 pendiente B.4 vs F.5: RESUELTO, consistente.** B.4 (L1617–20) describe con fidelidad el quad de F.5 y "F.5 mismo las mantiene distintas" es exacto — no hay contradicción; la dispersión es lo que genera la niebla ("comparte nombre y moral pero no esta forma matemática precisa") y el sesgo de las pasadas anteriores. **Propuesta:** enunciado canónico en §3.2/B.4 + una tabla de anclas (identificabilidad / irreducibilidad / indecidibilidad / no-certificación-por-tests, con sus remedios); recorta 60–90 líneas y elimina la clase de confusión C6.
- **G3. El andamiaje por instancias — una laguna repetida ≥6 veces.** El patrón "instancia concreta ⊢ / caso general n ∅" aparece en Corolario 6 (L1404), Proposición 21 (L1403), Observación 16 (L1415), K.3 (L1400), K.14 (L1401), K.13 (L1402) y otras filas §6.4, todas con "misma laguna declarada que el caso general". **Esvanecer la brecha general-n una vez** (producto indexado / Fourier–Walsh finito) colapsaría ~6 filas del ledger + 5 notas de apéndice en una. Es un proyecto de matemáticas, no de prosa — y refuerza la lectura del árbitro: el andamiaje repetido es el síntoma de que la generalidad es la brecha. Mientras tanto, DRY barato: declarar el patrón "instancia ⊢ / general ∅" **una sola vez** en el preámbulo de §6.4 en vez de repetirlo por fila.
- **G4. Observación 2 → Observación 6.** La Obs 6 es "análogo matricial de la Obs 2" (L1418) y **nunca fue construida** (∅); la no-identificabilidad de la Obs 2 tampoco tiene mecanización propia. Son una afirmación con dos instancias (campo de estados / Jacobiano de reglas). Un enunciado único con instancias elimina el resultado numerado fantasma.

### R — Repeticiones a eliminar/mergear (DRY)

- **R1 [verificado] Bloque de alineación duplicado casi verbatim.** Las mismas 4 frases — "restricción falsable: si alineado…", "caso bilateral |λ±|=√|γ|…", "única instancia softmax… 10⁻⁴ (0.3 % a norma baja)", "tasa=0, R₀=1, |λ|=1: tres lecturas de un cruce" — aparecen en **L740–745 (§4.4)** y en **L1580–1582 (B.4)**. Debe quedar una; la otra referencia. (Es además el bloque con los defectos A1/A3: arreglar dos copias arriesga arreglar una.)
- **R2 [verificado] "Dos versiones retiradas del instrumento" contada dos veces** (L776 y L2851–52) + alusiones (L2940–41). Cada una sirve a su contexto (diseño del instrumento vs historia de calibración), pero leen como repetición; merge de referencias.
- **R3 §6.4 restate del cuerpo.** La fila de Teorema 1 (L1392) es una mini-crónica que re-enuncia §4 + Ap B + Ap K con detalle. Adelgazar el ledger (G7 del informe) es la mayor masa duplicada del paper, y elimina de paso lo peor del registro E.

### O — Omitibles (YAGNI)

- **O1 [verificado] Corolario 5** = "caso trivial de colinealidad de Proposición 20" (L1389): no es un resultado, es un remark. Pasar a observación dentro de la Prop 20.
- **O2 Definiciones 8 y 9** (∅: "clasificación usada como hipótesis por resultados que sí están arriba", "ídem"): taxonomías sin proposiciones propias; pasar a remark de la Definición 9 (o de la 8).
- **O3 [verificado] Familia "análogo del filo γ=1" en tres sitios** (L743, L3806, L2233): retórica de transición, no parte del enunciado; conservar una (la de K, que es la que tiene contenido), cortar las otras.

### Regla de la casa que refuerza toda esta sección

La redundancia de claims de carga es protectora **solo si sincronizada** (la disciplina de guards del proyecto la aplica a Coq); la repetición manual de prosa degeneró en la contradicción A2. La medicina es la misma para outlets y para el papel: **generalizar → single-source → referenciar**, y que todo detector de la Fase 5 busque no solo el registro chatbot sino los duplicados semánticos ("tres lecturas de un cruce", "espectro sólo en", "restricción falsable").

---

## Verificación pendiente (lo que falta leer antes de editar)
- [x] B.4 vs F.5 (cuatro anclas): **RESUELTO** — consistente; la tensión era dispersión, no contradicción (ver G2).
- [ ] K.1 Hopf "atractor" vs "no atractoras" (L3468).
- [ ] C15: recuento de refutaciones propias (§6.1, L1156–60).
- [ ] Confirmación de la fila "10⁻⁵ en las 13" vs tabla Ap. J (a cargo del árbitro A3, si se quieren números exactos).
- [ ] Selección del punto exacto de §4.6 donde se interpola el cruce (para A3, con Ap. J).