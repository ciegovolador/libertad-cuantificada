# Revisión de árbitro — "Libertad cuantificada" (paper.md actual, 3575 líneas)

Fecha: 2026-08-01. Base: **paper.md actual** (post-correcciones parciales). La revisión
previa (`review-nonsense.md`) fue hecha sobre una versión de 3305 líneas; varias de sus
banderas **ya están resueltas** y otras siguen vivas con numeración desplazada. Esta
revisión es del estado actual y **no hereda** las líneas viejas.

Convenciones: **💀** = fatal para el resultado como está enunciado · **🚩** = defecto
estructural de rigor que un árbitro de revista exigiría cerrar antes de aceptar ·
**⚠️** = dudoso/presentación · **✓** = limpio (marcador de control).

---

## Veredicto sintético

El paper es matemáticamente competente y **excepcionalmente honesto** sobre su propio
alcance: declara hipótesis por nombre, marca cada celda del mapa epistémico con su
estatus, y anuncia sus propios fracasos (Observación 5) antes de que el lector los
descubra. No hay fraude ni incoherencia interna evidente. **El problema es el título y el
resumen**: prometen un resultado sobre "libertad cuantificada" y "el juego lento", y lo
que está demostrado es un teorema **condicional** sobre una EDO límite que, para la
instancia que motiva el marco (softmax real), tiene una hipótesis central **falsa** en el
único caso resuelto en forma cerrada. Un árbitro serio aceptaría el marco como *working
paper* pero exigiría reencuadrar el resumen, el título y el §4.5 antes de enviarlo a una
revista de matemática.

---

## A. Defectos fatales (💀)

### A.1 El resultado central es condicional, y la instancia que lo motiva lo incumple
**§4.5 entero, en particular L580-588 (Alcance del Teorema 1), L1040-1100 (§4.5.10),
L1051-1058 (Observación 5).**

- Teorema 1 es un teorema **sobre la EDO lenta** `θ̇ = −ḡ(θ)`, no sobre el iterado real
  `θ_{k+1} = θ_k − η_s g(x_k,θ_k)`. El puente iterado→EDO es el Hecho 5 (importado de
  Borkar), que exige pasos decrecientes y ruido de martingala; el sistema real usa pasos
  **constantes** y es determinista. La brecha se declara (§4.5.2 L703-710, §5 ítem 1a),
  pero eso significa que **lo único probado es sobre un objeto idealizado** que el paper
  no implementa. Esto ya lo decía la revisión previa y sigue vivo. **🚩→💀** por
  acumulación con lo siguiente.
- Para la instancia softmax que motiva todo el marco, el paper prueba que **la estabilidad rápida es
  falsa** en el único caso resuelto en forma cerrada: `V_+=1, V_-=-1` (denoiser de
  difusión, Apéndice C) da `F'(p*) = 1 + η/T > 1` para todo `η,T>0` (Observación 5,
  G.20). Es decir: no es que el teorema "no se haya verificado" para su caso principal —
  **es que el caso principal contradice una hipótesis necesaria**. El papel lo declara
  con honestidad (L1100, §6.1 ítem 1), pero la estructura argumentativa entera
  (Resumen, Introducción, §4.5) sigue presentando el softmax como la "instancia que
  motiva todo el marco" mientras el resultado demostrado la excluye.
- **Fix mínimo**: el Resumen debe abrir con "El resultado es condicional a las cuatro hipótesis del puente;
  la instancia softmax aditiva real está abierta, y la estabilidad rápida es falsa en el único caso
  resuelto en forma cerrada (§4.5.10)". Reencuadrar §4.5 para que la Proposición 7
  (LQ, instancia **verificada**) sea el ejemplo protagonista y el softmax sea el
  problema abierto, no la motivación. El plan-fix.md Tramo 3 ya lo prescribe
  (3.1, 3.2, 3.3); está sin aplicar.

### A.2 "Dos regímenes lo cierran por completo" es un sobre-anuncio
**Resumen L22-24; §4.5.7 L962-973.**

El Resumen dice que "dos regímenes lo cierran por completo". El texto real (§4.5.7)
dice: el régimen K.2 (núcleo linealizado) compra un teorema **incondicional**; el
régimen K.3 (cableado amortiguado, softmax intacto) compra un teorema **condicional
sobre T**: `T ≥ ‖W_q‖‖W_k‖‖W_v‖R_E²` (Apéndice K.3, L2829). "Condicional sobre T" no
es "cerrar por completo": es demostrar la estabilidad rápida en un subconjunto de parámetros de la
instancia amortiguada, que **además no es la recursión de la Definición 1** (cambia el
cableado). El Resumen borra esa distinción de grado. **🚩** (el cuerpo es correcto;
el Resumen vende más de lo que hay).

### A.3 El título vende el marco como "cuantifica la libertad"; lo demostrado es local y condicional
**Título, Resumen L10-26, §6.1 ítem 1.**

"Libertad cuantificada: definición, formalización y medida de un acoplamiento dinámico
de dos jugadores" — el cuerpo es honesto (§5 L1116-1122: "La medida es local y
relativa"), pero el título y el Resumen no lo son del todo. La cantidad `L = 1−γ` es un
margen local en un punto de operación; la libertad-de-continuación es un filo espectral
que sólo se define donde hay punto fijo y linealización. Un árbitro pediría que el
título diga "un marco para..." o "condicional a..." y que el Resumen no afirme que se
mide la libertad sino que se define un protocolo de medición en los regímenes donde el
objeto existe.

---

## B. Defectos de rigor estructurales (🚩)

### B.1 Pasos constantes vs. teorema importado (vivo, no cerrado)
**§4.5.2 L703-710; §4.5.11; §5 ítem 1a; L1142-1143.**

El paper usa `(η, η_s)` constantes; el Hecho 5 exige pasos decrecientes y
`b_k/a_k → 0`. El paper admite que el tracking `O(η + η_s/η)` "no probamos aquí".
Esto convierte el Teorema 1 en un enunciado sobre un objeto (la EDO) que el iterado
real no está probado que siga. Es el hueco que más daño hace al claim central. Está
declarado — bien —, pero la declaración no lo cierra. **Prescripción**: o se importa
una versión de perturbación singular para pasos fijos (p. ej. la teoría de dos escalas
con pasos constantes de Benveniste–Métivier–Priouret, o la convergencia débil de
Kushner–Yin con ruido reemplazado por cero), o el Teorema 1 se enuncia explícitamente
"sólo para la EDO límite" en el Resumen.

### B.2 Cobertura Coq vs. claims del cuerpo (inconsistencia verificable)
**§4.5.5 L849-851 "Las tres rutas están verificadas mecánicamente (§6.4)"; §6.4 L1404-1413.**

§6.4 dice: Teorema 1 **◐ (sólo 2×2 Routh-Hurwitz)**; Proposición 7 **◐** con incisos
(i) y (vi) **∅**. Pero el cuerpo afirma (L849-851) que "las tres rutas" (LQ, K.2, K.3)
están verificadas mecánicamente. Tres inconsistencias concretas:
1. El Teorema 1 en general **no está** mecanizado — sólo su caso 2×2. El claim
   "verificado" es sólo para el caso escalar por bloques.
2. La Proposición 7(vi) (el Nash reducido inalcanzable, pieza central de la lectura
   de juego) está **∅** — no verificada. Es precisamente el inciso que el Resumen cita
   como logro ("un Nash diferencial estricto... resulta dinámicamente inalcanzable").
3. K.2/K.3 no aparecen en la lista de §6.4: la frase "las tres rutas están verificadas
   mecánicamente" no se puede comprobar contra la tabla.
**Fix**: hacer que la tabla §6.4 liste explícitamente K.2 y K.3, marcar Teorema 1
general como ◐/∅, y en el cuerpo decir "las tres rutas se verifican en los casos
cerrados que §6.4 lista" — no "están verificadas mecánicamente" sin más.

### B.3 Apéndice H sin podar: sigue siendo un manifiesto
**Apéndice H completo (L2276-2629+), §6.3 L1390.**

La revisión previa pidió podar H (14 → 3-4 entradas). No se podó: hay 15 entradas
(H.1–H.15), cada una "propuesta, no desarrollada". La única mejora: los blogs (Weco
L2610/L3566, Wolfram L2619/L3570) ahora están marcados como "blog post, no revisado por
pares" y degradados a "ilustración anecdótica" — bien. Pero 15 propuestas no
desarrolladas en un paper de revista siguen siendo ruido; un árbitro diría: muévalas a
§6.2 (trabajo relacionado) como párrafos de 2-3 líneas, o a un documento técnico
separado. La regla AGENTS.md del proyecto ("fix de raíz, no disclaimer") aplica acá:
no es un problema de redacción, es exceso de alcance no desarrollado.

### B.4 Observación 6bis marcada "no verificado mecánicamente" — excepción al estándar declarado
**§4.5.10 L1069-1081.**

El paper declara (L1406) "43 teorías, ~8240 líneas, 0 Admitted". La Observación 6bis
se despide con "(Cálculo directo..., no verificado mecánicamente)". Es la única pieza
del cuerpo con ese estatus. O se mecaniza (parece un cálculo corto) o se mueve a un
apéndice de "observaciones sin verificación mecánica" — pero que el estándar declarado
de 0 Admitted tenga una excepción sin marcar en el cuerpo es inconsistencia de estándar.

### B.5 γ en discontinuidades: teoría local, y el §3.2 lo vende como medición universal
**§3.1 L247-251; §3.2 L280-321.**

Correcto y honesto que `u ∈ C¹` es "de régimen, no universal" y que en
discontinuidades γ no está definido. Pero el §3.2 ("La libertad no se siente; se
mide") y el protocolo de dos niveles de la Proposición 1 asumen `C¹` en `[v₁,v₂]` y
"estacionaria durante el sondeo". Para un lector no especialista esto parece un método
general; para el árbitro es un estimador local que asume exactamente lo que hay que
asumir. No es error, pero el título del §3.2 es más categórico que el contenido. **⚠️**

---

## C. Hallazgos nuevos (no en la revisión previa)

### C.1 Observación 5 y Apéndice C: la instancia "denoiser" celebrada es la que mata la estabilidad rápida
**Apéndice C L1561-1579; Observación 5 L1051-1058; G.20 L2232-2249.**

El Apéndice C celebra que el denoiser exacto de difusión (`V_+=1, V_-=-1`) **es** la
conducta de la Definición 1. Pero esa instancia exacta es la que la Observación 5 usa
para demostrar que la estabilidad rápida es falsa: `F'(p*) = 1 + η/T > 1`, repulsor para todo η,T>0.
Es decir, la identidad más vistosa del paper (atención = denoiser exacto) vive
**precisamente** en el único punto del espacio de parámetros donde el resultado central
falla. El paper no lo oculta (Observación 5 lo cita explícitamente), pero la **lectura
estratégica** de Apéndice C no lo señala: un lector sale de Apéndice C pensando que la
identidad es una victoria, cuando es el testigo del contraejemplo. Sugerencia: en
Apéndice C, una nota de una línea — "nótese que esta instancia, V_+=1,V_-=-1, es
exactamente la de la Observación 5: su punto fijo es repulsor" — convierte el
contraejemplo en la misma página que la identidad.

### C.2 "Tres umbrales, una frontera" se rompe para γ<0
**§4.4 L514-520; Apéndice B L1505-1510.**

El paper dice "γ=1, |λ|=1 y Λ=0 son la misma frontera a tres escalas". Pero en el
propio caso lineal (Corolario 1) γ=−1 da `|λ|=1` (rotación de período 4): el cruce en
γ negativo no es la frontera de la libertad-de-meta (que es γ=1), sino la misma
`|λ|=1` de la continuación. "Una sola frontera" es cierto en la rama γ≥0 y falso en
γ<0, y el paper lo sabe (Corolario 1 L440-444: "el campo ayuda oscila, la
sobre-reacción a favor escapa"). El enunciado coloquial "una sola frontera" es
matemáticamente vago. **Fix**: decir "tres umbrales que colapsan en el caso lineal
bilateral con γ≥0; para γ<0 se separan (Corolario 1)".

### C.3 Inconsistencia de referencias internas: "Observación 9" resuelta en el Apéndice L
**§6.1 ítem 6 L1278; Observación 9 L3197.**

El §6.1 cita "(Observación 9)" refiriéndose al vínculo grado-2↔entropía del Apéndice
L. Correcto — pero en la versión previa "Observación 9" era el contraejemplo de la estabilidad rápida
(ahora Observación 5). La re-numeración está consistente; no es error, pero es un
recordatorio de que el paper creció con re-numeraciones y convendría un chequeo
automático de referencias cruzadas antes de enviar.

### C.4 §4.5.7 dice "núcleo linealizado se reduce al caso LQ de la Proposición 7" — el Resumen no lo dice
**L583-585; L964-973.**

En el cuerpo está: K.2 "se reduce al caso LQ de la Proposición 7". En el Resumen no se
hace esa identificación; el lector del Resumen no sabe que el régimen "incondicional"
es el mismo LQ ya resuelto. Esto es parte del sobre-anuncio A.2. **Fix**: en el
Resumen, una frase: "el régimen linealizado coincide con el caso LQ resuelto en forma
cerrada (Proposición 7); el régimen amortiguado mantiene el softmax y cierra la estabilidad rápida
condicionalmente a temperatura suficientemente alta".

### C.5 La clasificación del Apéndice E promete "estatus epistémico de cada celda" y el §5 reconoce celdas abiertas
**§6.1 ítem 8 L1290-1293; §5 ítems 4-8.**

La clasificación es la contribución "teoría-independiente"; §5 admite (ítem 4:
aperiodicidad de la regla 30 abierta; ítem 5: Gödel abierta; ítem 7: dependencia de
caminos "analogía sin desarrollar"). Coherente con el mapa de huecos, pero el §6.1
ítem 8 ("cada celda marcada") no deja claro cuántas celdas están en ∅. Un árbitro
preguntaría: "¿cuál es la proporción de celdas demostradas vs. vacías?" — el paper no
da el conteo. **Fix**: un número en §6.1 ítem 8 (p. ej. "de N celdas, k demostradas,
m conjetura, l vacías").

---

## D. Lo que ya está resuelto desde la revisión previa (verificado en texto actual)

| Hallazgo previo | Estado actual |
|---|---|
| Footnote Odrzywołek (Ap. C) | **Eliminado** (ya no está en el texto) ✓ |
| ref 42 Gürcan, ref 82 Orban tangenciales | **Eliminadas** (re-numeradas) ✓ |
| Blogs Weco (ref 118) y Wolfram (ref 122) | **Marcados** "no revisado por pares" + degradados a "ilustración anecdótica" ✓ |
| "Advertencia epistémica" §6.1 ("no hay teoremas profundos nuevos") | **Reemplazada** por "Nota sobre el peso relativo" (L1312): "La contribución principal es el Teorema 1 y el marco... los demás son elementales pero necesarios" ✓ |
| §4.5 sin advertencia de alcance al abrir | **Añadido** "Alcance del Teorema 1" (L580-588) + "Aviso notacional global" (L578) ✓ |
| Ancla intuitiva en recuadro (4 bloques) | **Sigue vivo** (L108, L224, L334, L522) — el plan 1.2 (des-recuadrar) no se aplicó ⚠️ |
| Proposición 7 "Ejemplo trabajado" | **Re-encuadrada** como caso resuelto por completo (ahora protagonista en §4.5.6) ✓ (parcial) |

---

## E. Oportunidades de mejora, priorizadas

1. **(Fatal, barato)** Reencuadrar el Resumen y el título para decir "condicional" y
   "para la EDO límite"; degradar el softmax a problema abierto y la Proposición 7 a
   instancia verificada. Costo: horas, no días. (plan-fix 3.1-3.3)
2. **(Rigor, barato)** Corregir §4.5.5 "las tres rutas están verificadas
   mecánicamente" para que sea comprobable contra §6.4; marcar Teorema 1 general y
   Prop 7(i)(vi) como ◐/∅ en las citas del cuerpo. (plan-fix 1.5)
3. **(Rigor, barato)** Cerrar o declarar la Observación 6bis (mecanizar o mover a
   apéndice de "sin verificación"). 
4. **(Alcance, caro)** Podar Apéndice H (15 → 4-6 entradas, mover el resto a §6.2).
   (plan-fix 2.1)
5. **(Precisión, barato)** Corregir "una sola frontera" (Apéndice B, §4.4) con la
   salvedad γ<0. (nuevo, C.2)
6. **(Coherencia, barato)** Nota en Apéndice C conectando la instancia denoiser con la
   Observación 5 (la identidad celebrada es el contraejemplo). (nuevo, C.1)
7. **(Presentación)** Des-recuadrar los 4 "Ancla intuitiva" o convertirlos en párrafos
   normales (textbook-style en un paper de revista). (plan-fix 1.2)
8. **(Dato)** Dar conteo de celdas demostradas/vacías en §6.1 ítem 8. (nuevo, C.5)

---

## F. Tabla de control final

| Categoría | Conteo |
|---|---|
| 💀 Fatal (A.1-A.3) | 3 |
| 🚩 Estructural (B.1-B.4) | 4 |
| ⚠️ Nuevo dudoso (C.1-C.5) | 5 |
| ✓ Resuelto desde revisión previa | 6 |
| Sigue vivo de la revisión previa | Ancla intuitiva (4 bloques), Apéndice H sin podar, pasos constantes |

**Juicio de aceptación**: rechazar para revista de matemática en su forma actual, con
invitación a reenviar tras reencuadrar el Resumen/título (§A) y alinear la contabilidad
Coq (§B.2). Como working paper, el contenido matemático es sólido y la honestidad
epistémica es ejemplar; el problema no es lo que demuestra, sino lo que el empaque
dice que demuestra.
