# Auditoría matemática adversarial — `manuscript/paper.md` + `coq/`

Fecha: 2026-07-10. Método: recomputación manual independiente de toda el álgebra en forma
cerrada (Prop. 3, 8, 12, 13, 14, 16; Corolarios 1, 2, 4, 5; Observaciones 5, 6, 8; F.1–F.16),
verificación de cada cita interna resultado-por-resultado, y re-ejecución de los 9 archivos
de `coq/theories/` con `coq/check.sh` (kernel real de Coq vía jsCoq/WASM) más los 9 de
`coq/tests/`. No se editó `paper.md`.

## Veredicto

**El paper es internamente consistente.** No encontré ningún error matemático que invalide
un resultado: cada fórmula que recomputé (Jacobiano LQ, traza, determinante, umbral
`c₀−a₀=2`, `ω=√(2/D)`, descomposición `S_J+A`, signo de `A₁₂`, verificaciones LQ de Props.
12 y 13, la identidad `(2+c₀−a₀)²−(a₀+c₀)²=4(1+c₀)(1−a₀)`, el wedge de la Obs. 5(b), la
cota `e^{−g/T}` de Prop. 14, el criterio Routh–Hurwitz a m=3 de Prop. 16 incl. sus dos
contraejemplos) coincide con lo impreso. Las case-splits reclamadas como exhaustivas lo son
(verificado rehaciéndolas): Corolario 1 (6 filas particionan ℝ), Corolario 4 (5 ramas por
signo de `det S_J+ω²` y luego de `tr S_J`, mutuamente excluyentes y exhaustivas), la
dicotomía acierto/error de Props. 5/14, la tricotomía de Prop. 8(iv). Cada puntero
`*(Demostración: Apéndice F.n.)*` apunta al lugar correcto y F.n prueba lo que el cuerpo
enuncia. El rename `S → S_J` está **100% completo en el paper** (83 usos de `S_J`, cero `S`
sueltas con sentido de parte simétrica; los avisos de homónimo de §4.5.5, Apéndice A y
Prop. 12 son exactos). Los seis destinos de la Definición 6 se nombran consistentemente
(la variación "caos acotado"/"caos-acotado" es prosa vs. etiqueta, mismo referente).

**El desarrollo Coq es verificación real pero estrecha, y honesta en su mayor parte.** Los
9 archivos de `theories/` compilan hoy (exit 0, cero `Admitted`/`admit`), y lo que prueban
lo prueban de verdad. Pero cubre una fracción pequeña del paper, la `J` de Prop. 8 entra
como *definición* (no derivada de las energías libres), y hay tres afirmaciones falsas o
infladas en los comentarios/README (abajo). Los 9 archivos de `tests/` **no compilan**
(exit 1 los nueve) y `tests/PursuitTests.v:60-61` contiene el único `admit`/`Admitted` del
repo — `TEST_SUMMARY.md` ya lo advierte correctamente ("do not cite them as evidence").

---

## Issues genuinos, por prioridad

### A. En el paper (ninguno invalida un resultado)

1. **Observación 7 (§4.5.7, paper.md:792-804; F.13:1976-1981) — hipótesis faltante en el
   caso degenerado.** La conclusión "A es no identificable a reglas quietas" se infiere de
   que `D_θx̃*(θ₀)` recorre todo `ℝ^{n×m}`. Pero `A = ½(Σ−Σᵀ)` con `Σ = G·D_θx*`: si
   `G = 0` (energías libres sin término cruzado `∇²_{θx}𝓕`), entonces `A ≡ 0` para todo
   `K` y `A` **sí** es identificable (trivialmente cero, y la Reina Roja imposible por
   Prop. 12(i)). Más en general, la no-identificabilidad genuina exige que
   `K ↦ ½(G(I−D_xF)^{-1}K − ...)ᵀ` no sea constante — cierto genéricamente, nunca
   enunciado. En el caso LQ `G ≠ 0` y todo vale. Impacto: cosmético-a-menor; basta añadir
   "`G ≠ 0`" (o la salvedad `G=0 ⇒ A≡0`, caso en que no hay nada que identificar).

2. **Corolario 5 (paper.md:775-787) — slip lógico en la glosa, no en la matemática.**
   "la cota de la Proposición 12(ii), que ya predice que $|\mathrm{Im}\,\lambda|$ diverge
   en $\rho\to1$": una **cota superior** que diverge no predice divergencia de la cantidad
   acotada; sólo el cálculo LQ exacto la muestra. El propio texto luego dice que la cota
   "no es ajustada", así que la matemática está bien; la frase "ya predice" debería decir
   "es consistente con" o "permite". Prosa, no teorema.

3. **Proposición 15 (paper.md:1423-1439) — enunciado impreciso del caso lateral de
   Poincaré–Bendixson.** "o —si los estacionarios no son aislados— una conexión finita de
   estacionarios por órbitas homoclínicas/heteroclínicas": la tricotomía clásica con
   conexiones exige estacionarios **aislados/finitos** en la región; con estacionarios no
   aislados el conjunto ω-límite puede ser un continuo de equilibrios, que no es una
   "conexión finita". La conclusión titular (caos acotado imposible en el plano, que es lo
   que citan §5, H.1 y H.3) no depende de ese caso lateral y queda intacta.

4. **F.9 (paper.md:1888) — colisión de notación sin aviso.** "Sea $A := -J$" reutiliza
   `A` para menos-el-Jacobiano dentro de la demostración del Teorema 1, en el mismo paper
   donde `A` es la parte antisimétrica de ese mismo `J` (Prop. 7) y que es obsesivo con
   los avisos de homónimo. Local a F.9 y sin ambigüedad real, pero merece un renombre
   (`M := −J`) o un aviso. Cosmético.

5. **Proposición 16(v) (paper.md:1464-1471) — justificación incompleta de "estabiliza".**
   El segundo ejemplo (`S_J=diag(2,1,−1)`, `ω=(0,ω₂,0)`) afirma que "**estabiliza** para
   `ω₂>√2`" mostrando sólo `det J>0`; positivo-estabilidad a m=3 exige las tres condiciones
   de (iii). Las verifiqué: `tr=2>0`, `e₂(J)=ω₂²−1`, y `tr·e₂>det ⟺ 2(ω₂²−1)>ω₂²−2 ⟺
   ω₂²>0` — la afirmación es **verdadera**, pero el paso está omitido. Menor.

### B. Deriva entre documentos (no dentro del paper)

6. **`NUCLEO.md` no recibió el rename `S_J`** pese a su propia regla "si un término cambia
   acá, cambia en todos lados": NUCLEO.md:92 ("`J = S + A` (Bendixson): `S ≻ 0`"),
   :96, :98, :100 y la fila de tabla :206 usan `S` a secas para la parte simétrica.
7. **`NUCLEO.md`:103/161 citan "paper §2.3"** para el empoderamiento; §2.3 ya no existe
   (movido al Apéndice G en la reestructuración; el paper mismo dice "§2.3 original",
   paper.md:1096).
8. **Forma del puente AC↔atención:** NUCLEO.md:125 lo escribe `φ∘F_CA = G_att(T→0)∘φ`;
   la Prop. 5 (paper.md:2213) escribe `F_CA = lim G_att(T)∘φ` (sin la `φ` izquierda,
   válido porque la salida de `G_att` ya es una configuración escalar). Compatibles en
   sustancia, pero no son la misma ecuación; NUCLEO debería reflejar la forma final.

### C. En el desarrollo Coq

9. **`coq/theories/SVDJacobianLyapunov.v:8-10` — afirmación falsa.** Dice que "Proposicion
   4's linearized criterion — is proved in full in Continuation.v (see rrp_forward_real &
   co. there)". Doble error: `rrp_forward_real` vive en **Stage4.v**, no en Continuation.v,
   y no es la Prop. 4 (es el criterio de raíces de una cuadrática); `Continuation.v:5-12`
   declara explícitamente que la Prop. 4 **no** está formalizada. Es el único lugar del
   corpus Coq que reclama mecanizado algo que no lo está.

10. **`coq/README.md:57-59` contradice `Stage4.v:217`.** README: "nothing is stubbed with
    a vacuous `Axiom foo : True`". Stage4.v: `Axiom Fact5_Borkar_two_time_scale_NOTE :
    True.` — exactamente eso. El axioma es inofensivo (`True` es demostrable; no smuggle
    nada) y su comentario es honesto, pero la afirmación del README es literalmente falsa.

11. **`coq/README.md:41` etiqueta el motor RH como "Proposicion 7".** La Prop. 7 del paper
    son las cotas de Bendixson en dimensión general; lo formalizado (`root_real_part_pos`)
    es Routh–Hurwitz 2×2 sobre `x²−tr·x+det`, que en el paper corresponde a la Prop. 13 /
    la instancia 2×2 del Teorema 1, no a la Prop. 7. El header de Stage4.v:19-27 sí lo dice
    bien ("Proposicion 7 in general dimension m ... NOT formalized"); el README infla.

12. **`Stage4.v` — la `J` de Prop. 8 se postula, no se deriva.** `J11 := (1−c0)/Dlq` etc.
    son *Definitions*: Coq verifica la álgebra aguas abajo (traza, det, tres regímenes,
    `ω=√(det J)`, `S+A`, `A≠0` en el umbral — todo correcto y coincide entrada por entrada
    con paper.md:709-733) pero **no** la derivación de `J` desde `𝓕_P,𝓕_E` y `x*(θ)`
    (Prop. 8(ii)), ni 8(i) ni 8(vi) — el header lo declara. Además
    `hessians_are_one : (1:R) > 0` (Stage4.v:361) es decorativo: no computa ningún
    Hessiano, sólo prueba `1>0` con un nombre que sugiere Prop. 8(iii).

13. **`Continuation.v` — cobertura parcial de Prop. 3 dentro de lo declarado.** (i) sólo
    en el caso real `ac ≥ 0` (el imaginario se omite; el archivo lo dice, el README no);
    (ii) —el contenido dinámico: convergencia ⟺ `|ac|<1`, el filo `ac=1`— **no** está
    formalizado (README correctamente lista sólo (i,iii,iv), pero "Corolario 1 full sign
    table" es sólo la columna `|λ|=√|γ|` vs 1, no la columna de destinos, que depende de
    la (ii) no mecanizada).

14. **Comentarios con referencias de sección obsoletas** tras la reestructuración del
    paper (commit 898d817): `Bisimulation.v:2-3` ("Section 5.1 / 6.1" → hoy Apéndices
    H.1/I.1), `Classification.v:6,33,42,79` ("Section 5.2/5.3/6.3" → Apéndice H),
    `PeriodicTable.v:3` ("paper §5" → Apéndice H). El commit 5f1060a arregló `sources/`
    pero no `coq/`.

15. **`coq/tests/` está roto entero**: los 9 archivos fallan `check.sh` (exit 1);
    `PursuitTests.v` mezcla sintaxis inexistente (`use`, `ring_simpl`, `Derivable pt`) con
    `admit.`/`Admitted.` (líneas 60-61) — el único `Admitted` del repo. `TEST_SUMMARY.md`
    ya lo declara sin adornos; el README los lista como "smoke-test files" sin repetir la
    advertencia.

---

## Mapa: Coq-verificado vs. sólo lápiz-y-papel

**Coq-verificado (re-chequeado en esta auditoría, exit 0, cero admits):**
- Observación 1 — instancia escalar (`FieldTheory.v`, `slogan_identity`); el caso
  vectorial del paper se reduce a ésta componente a componente (header honesto).
- Observación 2 y Proposición 2 — `Pursuit.v` (`non_identifiability`,
  `two_level_estimator` con el MVT real de `Coq.Reals`); versión determinista, sin el
  modelo de ruido/esperanza del enunciado del paper.
- Proposición 3(i sólo `ac≥0`, iii, iv) y Corolario 1 (columna de módulos) —
  `Continuation.v`.
- Criterio Routh–Hurwitz 2×2 (`root_real_part_pos`, con raíces complejas construidas a
  mano) y Proposición 8: tres regímenes, `trJ`, `detJ`, frecuencia del ciclo, `S+A`,
  `A≠0` en el umbral — `Stage4.v` (con `J` como definición; ver issue 12).
- Lema 1 completo (pigeonhole desde cero + periodicidad + no-escape) — `Bisimulation.v`.
- `Classification/PeriodicTable/ThreeReadingTable/SVDJacobianLyapunov.v`: datos/taxonomía,
  no teoremas (así se declaran).

**Sólo lápiz-y-papel (Apéndices F/D/E; sin contraparte Coq, declarado o no):**
Prop. 3(ii), Prop. 4, Prop. 5, Prop. 6, Prop. 7 (dimensión general), Lema 2, **Teorema 1**
(el resultado central), Hecho 5 (importado también en el paper), Prop. 8(i)(vi),
Corolarios 2–5, Lema 3, Props. 9–17, Observaciones 3–8. Los archivos declaran los
faltantes con motivo (falta de librería de álgebra lineal/análisis en el toolchain jsCoq);
la contabilidad de `README.md`/`TEST_SUMMARY.md` coincide con lo que compila, salvo los
issues 9–11.

**"Coq dice probar X pero un Admitted/Axiom esconde el hueco": ninguno en `theories/`.**
El único `Axiom` (`Stage4.v:217`) es de tipo `True` —no puede sostener nada— y está
comentado como marcador del import de Borkar. El único `Admitted` está en `tests/`, ya
declarado como no-evidencia. La afirmación falsa de mecanización es la del issue 9
(comentario de `SVDJacobianLyapunov.v`), no un axioma.

## Qué se chequeó para dar el veredicto positivo

- Recomputé a mano: equilibrio y `ḡ` de Prop. 8 (i)-(ii), `tr J`, `det J = 2/D`, espiral
  vs. nodo `(2+a₀−c₀)²≶8D`, `S_J`, `A`, `A=0 ⟺ c₀−a₀=−2`, `‖A‖₂=2/D` en el umbral, la
  identidad `x_P⁺=x_P*` de (vi) y las excepciones `c₀=1`/`a₀=−1` (su intersección con el
  umbral es exactamente `(a₀,c₀)=(−1,1)`, inadmisible — como afirma el paper); `Σ=G·D_θx*`
  de Prop. 12 reproducida entrada por entrada en LQ; `det(S+A)=det S+ω²` y el criterio de
  Prop. 13 con la equivalencia exacta con la Definición 9 (incluido el borde `tr=0`);
  exhaustividad de Corolario 4; `e₂(J)=e₂(S_J)+‖B_A‖²`, `det(S+[ω]ₓ)=det S+ωᵀSω` (expansión
  3×3 explícita), y los dos contraejemplos de Prop. 16(v); Corolario 5 en ambas ramas de
  signo; las cotas y el umbral `T*` de Prop. 14 (incluida la desigualdad
  `1−cosθ ≥ ½sin²θ`); Pitágoras de Obs. 6; el wedge LQ de Obs. 5(b) con el colapso
  `a₀=1 ⇒ b^P≡0`; toda F.1–F.16 (la construcción de Lyapunov de F.9 es completa y
  correcta; F.4, F.6, F.11 sin huecos).
- Crucé cada cita "por la Proposición N(x)" contra el enunciado de N(x): ninguna descarta
  hipótesis ni invierte desigualdades (la única laguna de hipótesis encontrada es el issue
  1, en el enunciado mismo, no en una cita).
- Grep exhaustivo de `S_J`/`S` sueltas, nombres de destinos, avisos de homónimo, y
  numeración (Defs. 1–11, Props. 2–17 sin Prop. 1 —renombrada Obs. 1, declarado—, Lemas
  1–3, Corolarios 1–5, Hechos 1–5, Teorema 1: sin colisiones ni saltos no declarados).

No fabrico hallazgos: fuera de la lista de arriba, no encontré nada más, y el nivel de
honestidad epistémica del texto (hipótesis con nombre, fronteras declaradas, refutaciones
propias como la Obs. 5) es genuinamente alto y sobrevivió la lectura adversarial.

---

## Acciones aplicadas — 2026-07-10

Los 15 issues se corrigieron:

**En el paper (A.1–5):**
1. Observación 7: añadida la hipótesis `G≠0`, con la salvedad explícita del caso `G=0`
   (Reina Roja imposible, no meramente invisible).
2. Corolario 5: "ya predice" → "cuyo techo también diverge... aunque una cota que diverge
   sólo es consistente con la divergencia real, no la prueba por sí sola".
3. Proposición 15: reescrito el caso lateral de Poincaré–Bendixson exigiendo estacionarios
   aislados para la tricotomía clásica, con una nota aparte sobre el caso no aislado (un
   continuo de equilibrios no admite sensibilidad exponencial, así que la conclusión
   titular no se ve afectada).
4. F.9: renombrado el `A := -J` local a `M := -J`, con aviso de homónimo explícito
   distinguiéndolo de la `A` antisimétrica de la Proposición 7.
5. Proposición 16(v): añadida la verificación explícita de las tres condiciones de (iii)
   para el segundo ejemplo (no sólo `det J>0`), con el álgebra completa.

**Deriva entre documentos (B.6–8), en `NUCLEO.md`:**
6. Rename `S → S_J` aplicado en todas las apariciones de la parte simétrica del Jacobiano
   del juego (incluidas dos que un primer pase había dejado pasar, líneas 162/188/206 de
   la tabla de símbolos).
7. "paper §2.3" → "paper Apéndice G" (con nota de que §2.3 era el nombre pre-reestructuración).
8. Forma del puente AC↔atención actualizada a `F_CA = lim_{T→0+} G_att(T)∘φ`, la forma
   final del paper (Apéndice I.1), reemplazando la forma con `φ` a la izquierda.

**En `coq/` (C.9–15):**
9. `SVDJacobianLyapunov.v`: eliminada la afirmación falsa de que la Proposición 4 está
   "proved in full in Continuation.v" — reescrito para decir explícitamente que no está
   formalizada en ningún archivo, y que `rrp_forward_real` es el motor Routh–Hurwitz 2×2
   (Prop. 8/13), no la Prop. 4.
10. `README.md`: la afirmación "nothing is stubbed with a vacuous `Axiom foo : True`" se
    corrigió para reconocer la excepción real y acotada de `Stage4.v`
    (`Axiom Fact5_Borkar_two_time_scale_NOTE : True`), explicando por qué es inofensiva
    sin seguir negando que existe.
11. `README.md` + `Stage4.v`: el motor Routh–Hurwitz 2×2 ya no se etiqueta como
    "Proposicion 7" (que son las cotas de Bendixson en dimensión general, fuera de
    alcance) — se re-etiqueta como lo que formaliza: la instancia 2×2 que alimenta la
    Proposición 13 / Teorema 1.
12. `Stage4.v`: `hessians_are_one` lleva ahora una nota explícita de que no computa ningún
    Hessiano — sólo registra `1>0` bajo un nombre que sugería más.
13. `README.md`: "Corolario 1 (full sign table)" corregido para aclarar que sólo la
    columna de módulos está formalizada, no la columna de destinos (que depende de la
    Proposición 3(ii), fuera de alcance).
14. Referencias de sección obsoletas actualizadas en `Bisimulation.v`, `Classification.v`,
    `PeriodicTable.v` y `SVDJacobianLyapunov.v` a la numeración de apéndices actual
    (Apéndice H.1/H.2/H.3, I.1/I.3), con nota de que son la numeración
    post-reestructuración.
15. `README.md`: añadida una advertencia explícita, junto al árbol de directorios, de que
    `tests/` no compila (9/9 fallan) y no debe citarse como evidencia — antes sólo
    `TEST_SUMMARY.md` lo decía, ahora también el punto de entrada principal.
