# Revisión de árbitro (2ª ronda) — "Libertad cuantificada" (paper.md actual, 4094 líneas)

Fecha: 2026-08-08. Base: **paper.md actual** (post-cierre del arco de ataque la estabilidad rápida,
commit `7edec4e`; 4094 líneas, 48 teorías Coq / ~9890 líneas, 0 `Admitted` + 4 teorías
nativas mathcomp). La revisión previa (`review-ruthless.md`, 2026-08-01) se hizo sobre la
versión de 3575 líneas; esta revisión **actualiza** su veredicto, marca qué banderas se
resolvieron y detecta las nuevas.

Convenciones: **💀** = fatal para el resultado como está enunciado · **🚩** = defecto
estructural de rigor que un árbitro de revista exigiría cerrar antes de aceptar ·
**⚠️** = dudoso/presentación · **✓** = limpio (marcador de control).

---

## Veredicto sintético

El paper mejoró de forma **sustancial** desde la ronda anterior y es hoy
matemáticamente sólido y **notablemente honesto** sobre su propio alcance. El arco de
ataque la estabilidad rápida produjo progreso real, no cosmético: la Observación 8/9 (rama **saciada** del
campo, $V_i=cW_q^\top C_i$, $c<0$) convierte la recursión de la Definición 1 **sin
reescritura** en descenso de gradiente convexo y cierra la estabilidad rápida–las otras tres hipótesis del puente en un subconjunto
real de campos —el primer cierre no amortiguado, no $R=2$, de la hipótesis que motivó el
marco. El Resumen ahora declara la condicionalidad del Teorema 1, degrada el softmax
libre a problema abierto, y anuncia su propia **falsedad** en un entorno abierto
(Observación 6) — nada que ocultar. La contabilidad Coq (§6.4) es por fin comprobable, el
Apéndice H quedó podado, el Apéndice B corrigió la salvedad $\gamma<0$, y la clasificación
epistémica da conteos.

**El problema que queda es exactamente el mismo de la ronda anterior, y recurre en el
lugar más visible del paper nuevo**: el Resumen —y la caja "Alcance del Teorema 1" que lo
sigue palabra por palabra— dice que la rama saciada cierra la estabilidad rápida "**incondicionalmente en
$\eta$**", y la Observación 9 que cita exige $0<\eta<\eta^*$ con un umbral explícito.
Es el mismo patrón de sobre-anuncio que la ronda anterior marcó como A.2, en un claim
nuevo. La honestidad mejoró en lo declarado; el hábito de redondear hacia arriba en el
empaque sigue intacto.

**Juicio**: rechazo para una revista de **matemática pura** de primer nivel en su forma
actual — no por error matemático, sino porque el núcleo demostrado es elemental y local
(método indirecto de Lyapunov, Routh–Hurwitz, descenso de gradiente, álgebra de Clifford
elemental), el teorema central sigue sin puente probado al iterado real de pasos
constantes, y el Resumen aún sobre-anuncia (A.1). Para una revista **interdisciplinaria o
aplicada** (o como monografía), está cerca de aceptable: las correcciones de la sección E
son horas, no semanas.

---

## A. Defectos fatales (💀)

### A.1 "Incondicionalmente en $\eta$" contradice la Observación 9 que se cita
**Resumen L70-73; caja "Alcance del Teorema 1" L2429-2433; contra Observación 9 L3018-3020.**

- Resumen: "la rama saciada del campo ($V_i=cW_q^\top C_i$, $c<0$, Observación 8),
  **incondicionalmente en $\eta$**, para la Definición 1 exactamente como está escrita".
- Caja de Alcance: "lo cierra **incondicionalmente en $\eta$**, para el núcleo y el
  cableado **exactamente como los escribe la Definición 1** —sin relajar nada—".
- La Observación 9 (misma sección que se cita, Apéndice K.13) dice literalmente: "para
  todo $0<\eta<\eta^*:=2T/(|c|\,\|W_q\|^2\|W_k\|^2R_E^2)$: existe un **único** punto fijo
  $p^*$, la recursión converge a él desde **cualquier** arranque… la estabilidad rápida se cumple…".

"Descenso de gradiente convexo" no converge para todo $\eta$: converge para
$\eta_{\mathrm{ef}}<2/L$, y la Observación 9 da exactamente esa cota. El Resumen y la
caja de Alcance borran el umbral y las dos hipótesis geométricas que la Observación exige
(coercividad $0\in\mathrm{int}\,\mathrm{conv}\{C_i\}$; $\{C_i\}$ genera afinmente
$\mathbb{R}^d$ con $W_q$ invertible, $R\ge d+1$). No es una imprecisión de palabra: es el
mismo grado de sobre-anuncio que la ronda anterior marcó como A.2 ("el Resumen borra la
distinción de grado"), ahora sobre la **única** pieza de progreso genuino del arco nuevo.

**Fix (trivial, innegociable)**: "incondicionalmente en $\eta$" →
"condicionalmente al paso $0<\eta<\eta^*$ (la cota de tamaño de paso estándar del descenso
de gradiente, no una restricción de arquitectura) y a las dos hipótesis geométricas".
Aplicar en el Resumen y en la caja L2429-2433; comprobar que ninguna otra frase del
Resumen reclama incondicionalidad que la Observación no tenga.

---

## B. Defectos de rigor estructurales (🚩)

### B.1 El patrón "empaque > cuerpo" recurre: hace falta una auditoría de claims
**Resumen entero vs. Observaciones 5–9; caja de Alcance L2420-2438.**

A.1 no es un accidente aislado: es la segunda vez que el Resumen afirma de un régimen más
de lo que el cuerpo prueba (ronda 1: "dos regímenes lo cierran por completo"; ronda 2:
"incondicionalmente en $\eta$"). La prescripción estructural: una **pasada de auditoría de
claims** en la que cada frase del Resumen/cajas que afirme un cierre se compare palabra por
palabra con la lista de hipótesis de la observación citada. Es mecanizable (grep de
"incondicional|para todo|exactamente como|cualquier arranque" contra los textos fuente).
Hasta que esa pasada exista y sea parte del proceso de cierre de un arco, este defecto va a
seguir reapareciendo.

### B.2 Falta la referencia Baillon–Haddad (1977)
**L3034 vs. lista de referencias L3950-4092.**

La Observación 9 cita "cocoercividad de Baillon–Haddad (1977, doi:10.1007/BF03007664)" —
el DOI es correcto (Israel J. Math. 26, 137–150) — pero **no hay entrada en la lista de
referencias** (la lista llega a 143 entradas; Opial es la 91, Oseledets la 92; Baillon no
aparece). Defecto concreto y verificable que un árbitro cazaría en la primera hojeada.

### B.3 El estándar de mecanización se aplica desigualmente al cierre estrella
**Observación 9 L3033-3049 vs. §6.4 L1067-1083; régimen K.3 L2337-2346.**

La Observación 9 es el logro destacado del paper nuevo, pero su propio paso de convergencia
**no está mecanizado**: "la cota de suavidad $L$ y la convergencia vía Baillon–Haddad/Opial
**no** están mecanizadas" (L3042-3043), y la existencialidad del certificado del Teorema 1
general es **∅** (§6.4). Es **exactamente la misma brecha** que el paper le reprocha al
régimen K.3 (que por eso es downgradeado a "condicional a $T$"). El trato es asimétrico:
K.3 queda degradado por ese hueco; la Observación 9, que tiene el mismo hueco en su paso de
convergencia, es el titular del Resumen. No es deshonestidad (lo declara), es incoherencia
de estándar. **Prescripción**: o se mecaniza la cota $L$ (el propio texto señala la vía:
`OperatorNormAttention.v` adaptado a la definitud de $\mathrm{Cov}_w(C,C)$), o la
Observación 9 se marca **◐** en el Resumen con la misma contundencia que K.3.

### B.4 El teorema central sigue sin puente al iterado real (persistente, ahora honesto)
**§5 ítem 1(a) L645-668; K.14 L3086-3094; Resumen L57-62.**

El Teorema 1 sigue siendo sobre la EDO límite; el Hecho 5 exige pasos decrecientes y el
sistema real usa pasos constantes; el *tracking* con error $O(\eta+\eta_s/\eta)$ sigue sin
prueba. Esto es hoy **declarado con honestidad** (Resumen, §5, K.14) — el defecto de
empaque de la ronda 1 está resuelto — pero el **hueco matemático persiste** y es la razón
de fondo por la que el título "cuantifica la libertad" no está respaldado por un teorema
sobre el objeto que el marco implementa. Lo mantengo como 🚩 estructural (no como 💀, ya
que ya no hay engaño): el paper debería decidir explícitamente si su claim es "un teorema
sobre la EDO límite" (y entonces decirlo también en el título) o "sobre el iterado" (y
entonces el tracking es el problema abierto número uno, como está).

---

## C. Hallazgos nuevos (⚠️)

### C.1 "Tres regímenes cierran la estabilidad rápida" agrupa cosas de distinta naturaleza
**Resumen L63-73; caja de Alcance L2422-2438.**

La lista agrupa: (1) el núcleo linealizado, que "se reduce exactamente al caso LQ de la
Proposición 7" — esto es el **modelo afín** LQ, *otro modelo*, no un subconjunto del
espacio de parámetros softmax; (2) el cableado amortiguado — subconjunto softmax, condicional
a $T$; (3) la rama saciada — subconjunto softmax, condicional a $\eta$. El Resumen revela
la reducción a LQ en un paréntesis, pero el titular "Tres regímenes cierran la estabilidad rápida" suena a
tres regímenes de la **instancia motivadora**, y sólo dos lo son. Un lector del Resumen
sale con la impresión de que el problema softmax quedó casi cerrado cuando, del espacio
softmax real, se ha cerrado un subconjunto medible (atadura $V$–$C$) y un cableado
amortiguado. **Fix**: distinguir "instancias del marco (LQ)" de "subconjuntos de la
instancia softmax", o listar los tres con su etiqueta exacta.

### C.2 El bicondicional de la Observación 8 descansa en una afirmación no mecanizada
**Observación 8 L2987-3005.**

El "si y sólo si $A=cW_q^\top$" (unicidad de $c$) se apoya en que las covarianzas de rango
1 realizables abarquen $\mathrm{Sym}(d)$ al variar $\{e_i\}$ y $R$ con
$\mathrm{rank}(W_k)=d$. El propio texto declara que eso "sigue sin mecanizar" (realizabilidad
combinatoria, no álgebra lineal). La **suficiencia** (atadura ⇒ gradiente) es directa y no
necesita el abarcado, así que el cierre de la estabilidad rápida no depende de ello; pero el "único escalar
$c$" sí. Es honesto; quede como ⚠️: el Resumen dice "es literalmente un paso de descenso
de gradiente", y eso es cierto por suficiencia, pero el lector no distingue el eslabón no
mecanizado.

### C.3 La marca ⊢ de la Observación 6 en §6.4 merece una línea
**§6.4 L1072-1073; Observación 6 L2951-2976.**

§6.4 lista "Obs. 5, 6, 7, 8, 9" como ⊢ (además "Obs. 1, 7, 8" en la primera pasada — las 7
y 8 aparecen dos veces, desorden de lista). La Observación 6 tiene dos partes: el cálculo
en el punto (mecanizable, ⊢ plausible) y la **bola abierta por continuidad del espectro** en
$(W_q,W_k,W_v)$ (paso analítico, que según las convenciones del propio paper sería ∅-ish).
Qué exactamente se mecanizó de la Observación 6 no se distingue. No es error, es
verificabilidad: una frase en §6.4 ("Obs. 6: el cálculo en $p^*=0$ es ⊢; el entorno abierto
por continuidad no está formalizado").

### C.4 La métrica de bisimulación "resuelta" cuelga de una lectura propuesta
**§5 ítem 2 L681-693; Observación 13 L3718-3744.**

Las Proposiciones 16–17 (kernel de un paso y trayectorias de tablero acotado) se anuncian
en §5 y en el Resumen como "resueltas en forma cerrada". Pero toda la construcción
Kantorovich depende de leer $w$ como **política de muestreo** — y la Observación 13 lo dice
explícitamente: es "una lectura adicional propuesta, no una consecuencia de las Definiciones
1–4". Bajo el campo medio determinista de la Definición 1, $w$ es un promedio, no una
política. §5.2 y el Resumen no marcan esa dependencia; el lector cree que la bisimulación
del puente Conway↔atención quedó cerrada cuando lo que quedó cerrado es su versión bajo una
lectura añadida. **Fix**: "resuelta para el kernel de un paso **bajo la lectura de política
de muestreo de la Observación 13**" (una cláusula).

### C.5 Título (persistente)
El título sigue siendo "Libertad cuantificada: definición, formalización y medida…" sin
marcar condicionalidad ni "marco". El Resumen lo compensa casi del todo; el título no. Un
subtítulo ("…: un marco para sistemas acoplados, con resultados locales y condicionales")
costaría una línea y cerraría A.3 de la ronda anterior.

---

## D. Lo que ya está resuelto desde la revisión previa (verificado en el texto actual)

| Hallazgo previo (2026-08-01) | Estado actual |
|---|---|
| **A.1** El resultado central condicional y la instancia softmax que lo motiva lo incumple, sin decirlo | **Resuelto en honestidad**: el Resumen declara la condicionalidad a las cuatro hipótesis del puente, dice que es sobre la EDO límite, degrada el softmax libre a problema abierto y anuncia que la estabilidad rápida es **falsa** en un entorno abierto (L70-78) ✓ |
| **A.2** "Dos regímenes lo cierran por completo" borraba grados | **Resuelto en parte**: ahora se distinguen "incondicional / condicional a T" — pero ver A.1 (el grado se vuelve a borrar en la rama saciada) 🚩 |
| **A.3** Título vende de más | **Persistente**: ver C.5 ⚠️ |
| **B.1** Pasos constantes vs. Hecho 5 | **Declarado con honestidad** en Resumen + §5.1a + K.14; el hueco matemático persiste (B.4) ✓ (parcial) |
| **B.2** Cobertura Coq no comprobable ("las tres rutas verificadas") | **Resuelto**: §6.4 lista ⊢/◐/∅ explícito por resultado; Teorema 1 general ◐, Prop. 7(i)(vi) ∅, K.2/K.3 trazables ✓ |
| **B.3** Apéndice H sin podar (15 entradas) | **Resuelto**: 6 entradas con criterio explícito + un lema demostrado (H.9'); los paralelismos de nombre viven en §6.2 ✓ |
| **B.4** Observación 6bis "no verificado mecánicamente" | **Resuelto**: re-numerada a Observación 8 y ahora verificada en Coq (`GradientTiedReadUniqueness.v`, 0 `Admitted`) ✓ |
| **C.1** Apéndice C celebraba la instancia que mata la estabilidad rápida | **Resuelto**: la conexión estratégica está explícita en la Observación 5 (L2947-2948) y en el Resumen (L74-78) ✓ |
| **C.2** "Tres umbrales, una frontera" se rompe para γ<0 | **Resuelto**: Apéndice B L1180-1181 añade la salvedad γ<0 (Corolario 1) ✓ |
| **C.3** Referencias cruzadas tras re-numeración | **Resuelto**: rename H1-style completo en `7edec4e`; muestreo sin referencias rotas ✓ |
| **C.4** Resumen no identificaba el núcleo linealizado con el LQ | **Resuelto**: el Resumen dice "se reduce exactamente al caso LQ de la Proposición 7" ✓ |
| **C.5** Sin conteo de celdas demostradas/vacías | **Resuelto**: §6.1 ítem 8 da los conteos (48 celdas: 20 ⊢, 9 ∅, 4 —, 8 ~, 12 ≈) ✓ |
| Ancla intuitiva en recuadros (4 bloques) | **Persistente** (L600 y análogos) ⚠️ cosmético |

---

## E. Oportunidades de mejora, priorizadas

1. **(Fatal, 10 min)** Corregir "incondicionalmente en $\eta$" en el Resumen (L70-73) y en
   la caja de Alcance (L2429-2433): añadir $0<\eta<\eta^*$ y las dos hipótesis geométricas.
   (A.1) — **Resuelto 2026-08-08**: Resumen, caja de Alcance y §4.5 corregidos ("condicionalmente
   al paso $0<\eta<\eta^*$" + hipótesis geométricas).
2. **(Rigor, 5 min)** Añadir Baillon–Haddad (1977), Israel J. Math. 26, 137–150,
   doi:10.1007/BF03007664, a las referencias. (B.2) — **Resuelto 2026-08-08**: insertada en
   posición alfabética #5 (antes de Balduzzi); lista renumerada, 144 entradas secuenciales.
3. **(Rigor, 1 h)** Marcar la Observación 9 como **◐** en el Resumen (paso de convergencia
   no mecanizado), con la misma contundencia con que se degrada K.3; o mecanizar la cota
   $L$. (B.3) — **Resuelto 2026-08-08 por la segunda vía**: la cota $L=bq\,bk\,RE2/T^2$ está
   mecanizada en Coq (`HessianSmoothness`, `OperatorNormAttention.v`, 0 `Admitted`);
   hessiano ⟦T^2 x^T Hess x ≤ (bq bk RE2) nsq x⟧ y nota de mecanización en el paper §5.
4. **(Presentación, 15 min)** Título con subtítulo de marco/condicionalidad. (C.5) — **Resuelto
   2026-08-08**: subtítulo añadido al título.
5. **(Precisión, 30 min)** Reescribir "Tres regímenes cierran la estabilidad rápida" para distinguir
   instancias del marco de subconjuntos de la instancia softmax. (C.1) — **Resuelto 2026-08-08**:
   Resumen y caja de Alcance ahora distinguen los dos subconjuntos *softmax* del modelo LQ
   distinto.
6. **(Claridad, 30 min)** Anclar las Proposiciones 16–17 en §5.2/Resumen a la lectura de
   política de muestreo de la Observación 13. (C.4) — **Resuelto 2026-08-08**: §5.2 ítem 2 y
   Resumen anclados explícitamente.
7. **(Proceso, 2 h)** La auditoría de claims del Resumen (B.1): mecanizarla como checklist
   del cierre de cada arco. — **Pendiente**.
8. **(Verificabilidad, 30 min)** Una línea en §6.4 precisando qué de la Observación 6 está
   ⊢ (cálculo en el punto) y qué no (bola abierta por continuidad). (C.3) — **Resuelto
   2026-08-08**: línea añadida en §6.4; lista de cobertura des-duplicada (Obs. 7/8 ya no
   aparecen dos veces).

---

## F. Tabla de control final

| Categoría | Conteo |
|---|---|
| 💀 Fatal (A.1) | 1 — **resuelto 2026-08-08** |
| 🚩 Estructural (B.1-B.4) | 4 — B.2, B.3 resueltos; B.1 (proceso) pendiente; B.4 persistente (hueco, ahora honesto) |
| ⚠️ Nuevo dudoso (C.1-C.5) | 5 — todos resueltos 2026-08-08 |
| ✓ Resuelto desde revisión previa | 12 |
| Resuelto en esta ronda (2026-08-08) | A.1, B.2, B.3, C.1, C.3, C.4, C.5 |
| Persistente | B.1 (auditoría de claims como proceso), B.4 (hueco, ahora honesto), Ancla intuitiva (cosmético) |

**Juicio de aceptación**: tras el cierre 2026-08-08 el único motivo de rechazo fuerte de la
ronda anterior —A.1, el "incondicionalmente en $\eta$"— está corregido de raíz (ahora
"condicionalmente al paso $0<\eta<\eta^*$ y a las dos hipótesis geométricas"), la cota de
suavidad $L$ de la Observación 9 está **mecanizada** (B.3, segunda vía), y la
referencia Baillon–Haddad (1977) está presente (B.2). Quedan, honestamente declarados, los
huecos genuinos del proyecto (convergencia global del Teorema 1, bola abierta de la
Observación 6, tablero no acotado) y un ítem de proceso (B.1: auditoría de claims como
checklist). Para matemática pura de revista top el desajuste núcleo-elemental/alcance-vasto
sigue siendo el punto discutible; para una revista interdisciplinaria o aplicada el marco
es defendible. El progreso desde la ronda anterior es real: 12 banderas previas + 7 más
cerradas en esta ronda (A.1, B.2, B.3, C.1, C.3, C.4, C.5), y el cierre de la estabilidad rápida en la rama
saciada es un resultado genuino — empaquetado, otra vez, un peldaño por encima de lo
demostrado.
