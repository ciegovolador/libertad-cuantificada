# Revisión adversarial doble — `manuscript/paper.md` — 2026-07-10

Alcance: lectura completa del paper (2528 líneas, sin muestreo), en dos pasadas
independientes. Pasada 1: revisor de revista matemática top (enunciados, citas internas,
exhaustividad de casos, punteros de demostración, notación). Pasada 2: cumplimiento de
`STYLE_GUIDE.md`, con peso máximo en §VIII (El Sesgo del Autor). Se cruzó contra
`reviews/MATH_AUDIT.md`, `reviews/MANUSCRIPT_REVIEW.md` y `reviews/STYLE_GUIDE_AUDIT.md`
para no re-reportar lo ya corregido. No se editó `paper.md`.

## Veredicto — Pasada 1 (matemática)

El paper sigue siendo internamente consistente: recomputé de forma independiente el álgebra
central (Jacobiano LQ de la Proposición 8, traza, determinante, umbral `c₀−a₀=2`,
`ω=√(2/D)`, la descomposición `S_J+A` con el signo de `B_A` del Corolario 2, la identidad
`det(S_J+A)=det S_J+‖B_A‖²` de la Proposición 13, la identidad de Lagrange de la
Proposición 11, `e₂(J)=e₂(S_J)+‖B_A‖²` y ambos contraejemplos de la Proposición 16(v) con
sus tres condiciones de Routh–Hurwitz, la cota `2V_max(m−1)e^{−g/T}` y el umbral `T*` de la
Proposición 14, el Pitágoras de la Observación 6, la construcción de Lyapunov de F.9) y
todo coincide con lo impreso; las particiones de casos reclamadas como exhaustivas
(Corolario 1: 6 filas; Corolario 4: 5 ramas por signo de `det S_J+ω²` y luego de
`tr S_J`; tricotomía de la Proposición 8(iv)) las rehíce y son exhaustivas y mutuamente
excluyentes; los cinco fixes de la ronda anterior (Obs. 7 con `G≠0`, Cor. 5 "consistente
con", Prop. 15 con estacionarios aislados, F.9 con `M:=−J`, Prop. 16(v) con las tres
condiciones) están efectivamente aplicados. Ningún hallazgo invalida un resultado; lo que
queda son tres residuos de consistencia (abajo), el más notable un puntero que quedó a
mitad de camino del fix de F.9.

## Veredicto — Pasada 2 (estilo, §VIII al frente)

El texto está casi limpio del sesgo del autor, pero **no del todo**: sobreviven dos
menciones a "el corpus" (líneas 448–449 y 665) que citan la historia editorial del proyecto
—un objeto que el lector del PDF no puede resolver— exactamente en la clase de bug que §VIII
existe para cazar. Los detectores de metadatos de sesión (fechas de revisión, nombres de
modelo, "referee", "checkpoint") salen limpios; no hay citas a `sources/`, `NUCLEO.md` ni a
ningún archivo interno; no queda numeración fantasma (`§2.3 original` ya no está en el
paper); las convenciones de §IV y las capas de §VII se mantienen sin violaciones nuevas.
Las dos menciones al "corpus" son los únicos hallazgos de severidad real de esta pasada.

---

## Pasada 1 — Hallazgos

| # | Línea | Hallazgo | Severidad |
|---|---|---|---|
| 1.1 | 617–618 | El puntero del Teorema 1 dice `*(Demostración: Apéndice F.9 — vía función de Lyapunov cuadrática construida a partir de $A=-J$.)*`. Pero F.9 (línea 2229) ya fue corregido a `M := −J` precisamente para no colisionar con la `A` antisimétrica de la Proposición 7 — que se define nueve líneas más abajo del puntero (línea 628), sobre **este mismo** `J`. El fix A.4 de `MATH_AUDIT.md` renombró la demostración pero dejó el puntero del cuerpo sin actualizar: hoy el cuerpo anuncia la colisión que el apéndice ya eliminó. Cambiar a `M=−J` (o quitar la coletilla). | Cosmético, pero es la mitad no aplicada de un fix ya acordado |
| 1.2 | 1098–1111 | El mapa de lectura de §6.3 lista los apéndices A, B, C, D, E, G, H, I, F — y **omite el Apéndice J**, que existe (línea 2348), es referenciado desde §5 (líneas 930, 937) y tiene siete entradas. Un lector que use §6.3 como índice no sabe que J existe. | Cosmético (consistencia del índice) |
| 1.3 | 2496, 2497, 2502, 2524 | Referencias huérfanas: Monderer y Shapley (1996), Neubert y Caswell (1997), Pinkard y Waller (2022) y Zhai et al. (2023) figuran en la bibliografía pero **no se citan en ninguna parte del texto** (verificado por grep: una sola aparición cada una, la de la lista). O se citan donde correspondía, o se eliminan. | Cosmético (higiene bibliográfica) |
| 1.4 | 1563–1574 | Proposición 14: el enunciado dice "En la construcción de la Proposición 5, sean las claves arbitrarias", pero en la Proposición 5 la consulta es `N=δ_{i*}` (one-hot); con claves arbitrarias la consulta debe ser `N=C_{i*}`, cosa que sólo la *demostración* declara (línea 1586). El enunciado debería fijar `N=C_{i*}` explícitamente para ser autocontenido. La matemática es correcta tal como se prueba. | Menor (precisión de enunciado, no de resultado) |

**Verificado sin hallazgo (para respaldar el veredicto):** cada cita interna "por la
Proposición N(x)" que aparece en §4.5, Apéndices D, E y F la crucé contra el enunciado real
de N(x) — ninguna descarta hipótesis ni invierte desigualdades; en particular la cadena
Obs. 7 → Prop. 12(i) → Prop. 17 → Corolario 4 usa las hipótesis exactas (incluida la nueva
`G≠0`), y la clasificación Reina-Roja de la Prop. 8(v) contra la Definición 9 es correcta
en las tres ramas (ciclo: Re=0, Im≠0 ✓; escape espiral: Im≠0 ✓; escape monótono: espectro
real, excluido ✓). El rename `S_J` sigue completo (cero `S` sueltas con sentido de parte
simétrica); los avisos de homónimo (J estados/reglas, H Hessiano/entropía, M de F.9,
Cl(d,0)/Cl(m,0), B de Lewin) están todos en pie, con la única excepción del hallazgo 1.1.
Ningún "demostrado"/"exacto" del texto excede lo que su prueba muestra; el estatus
epistémico (Hecho 5 importado, H1–H4 declaradas, Apéndices E y J como propuesta) es honesto.

---

## Pasada 2 — Hallazgos, por sección de STYLE_GUIDE.md

### §VIII — El Sesgo del Autor (los hallazgos que esta revisión existe para cazar)

| # | Línea | Hallazgo | Severidad |
|---|---|---|---|
| 2.1 | 448–449 | "*Numeración*: los resultados nuevos continúan cada contador **del corpus**; por eso la Proposición 5 y el Lema 1, **anteriores en el corpus**, aparecen después en el texto." — "El corpus" es la historia editorial del proyecto: el lector del documento terminado no tiene ningún corpus que consultar, y la frase sólo tiene sentido sabiendo que hubo versiones/materiales anteriores. Es exactamente la clase "cita a archivo/historia interna" de §VIII. El hecho que la nota quiere explicar (la numeración es global al documento y algunos resultados numerados antes viven en apéndices posteriores) se puede afirmar **en presente, como regla del documento**: p. ej. "*Numeración*: los contadores son únicos y globales a todo el documento, cuerpo y apéndices; por eso la Proposición 5 y el Lema 1, enunciados en los Apéndices I y H, llevan números menores que los resultados de esta sección." | **Violación §VIII** (la más clara del documento) |
| 2.2 | 665 | "Esto convierte **la conjetura del corpus** («Reina Roja a nivel de regla») en un enunciado con tres partes probadas…" — misma clase: atribuye la conjetura a un corpus que el lector no vio. Basta "la conjetura informal" o "el eslogan «Reina Roja a nivel de regla»" — la frase entre comillas ya carga todo el contenido. | **Violación §VIII** |
| 2.3 | 437–438 | "La «etapa 4» del marco […] **era hasta aquí** el primer problema abierto." — Disparó el detector "hasta aquí". Leído con caridad, "hasta aquí" es orden de lectura del propio documento (hasta esta sección, dentro del texto, el problema estaba abierto) y eso §VIII lo permite. Pero junto a las dos menciones al corpus del mismo tramo, la lectura "abierto en la historia del proyecto" queda disponible. Reescritura barata que elimina la ambigüedad: "era, hasta esta sección, el primer problema abierto del marco" o directamente "es el problema central que esta sección cierra localmente". | Borde (no violación por sí sola; conviene desambiguar al tocar 2.1–2.2) |
| 2.4 | 50 | "más débil que la ortonormalidad **originalmente supuesta**" (Resumen) — Disparó el detector "original". Verificado: se refiere a la hipótesis de la Proposición 5 *dentro de este mismo documento* (que en efecto supone claves one-hot ortonormales, y la Prop. 14 la debilita), no a un borrador. Es válido; si se quiere blindar, "supuesta en la Proposición 5" es aún más preciso. | Ya-está-bien, sólo verificado |
| 2.5 | 2526–2527 | "*Material suplementario: [PLACEHOLDER — enlace a la versión web con **notas de trabajo**, tablas periódicas completas y bibliografía verificada, a publicar].*" — §VIII permite un "Material suplementario declarado al final", y esto lo es; pero (a) es un PLACEHOLDER sin resolver, y (b) promete publicar "notas de trabajo" en bruto, que es la clase de material que §VIII quiere fuera del alcance del lector o incorporada con forma. No es violación hoy; es una deuda que hay que saldar antes de publicar (resolver el enlace y decidir qué de las notas se publica con qué forma). | Aviso (deuda de publicación, no violación) |

**Detectores corridos que salieron limpios** (se listan para que conste qué se buscó):
`grep` de citas a archivos internos (`.md`, `.py`, `.sh`, `sources/`, `NUCLEO`, `coq/`,
`analysis/`, `STYLE_GUIDE`, `reviews/`): sólo los dos hits de "corpus" ya reportados y las
rutas de figura `../artifacts/*.png`, que son inclusiones de compilación, no citas;
numeración fantasma ("§2.3", "antigua Proposición", "ahora es", "ya no es"): cero hits —el
"§2.3 original" que `MATH_AUDIT.md` había visto en paper.md:1096 ya no existe en el paper
(sobrevive sólo en `NUCLEO.md`, fuera de alcance de esta revisión)—; narración de edición
("reubicad", "se movió", "reescrit", "en el lugar que ya tenía", "donde antes iba",
"versión anterior/previa"): cero hits salvo "versión previa 2019" del Hecho 1, que es la
versión previa *del paper de Pérez et al.*, no de este documento (válido); borrador
fantasma ("el contenido nuevo", "ya señalaba", "como ya se dijo"): cero hits;
metadatos de sesión (`2026-XX-XX`, "revisión fable/opus", "referee", "checkpoint",
"claude", "sonnet"): cero hits — la única fecha del documento es la de portada en el YAML
(legítima) y los años de las citas. Además, lectura cercana completa de Resumen,
§4.5, §6 y los cierres de apéndice buscando comparaciones sutiles con borradores no
declarados: no encontré más que lo listado.

### §IV — Demostraciones en apéndice: sin violaciones nuevas

Re-verifiqué los 16 punteros del cuerpo contra F.1–F.16: cada uno apunta a la entrada
correcta, en formato exacto, y F conserva el orden de aparición del cuerpo; los bloques
`*Demostración.*` inline de los Apéndices D y E siguen amparados por la excepción de la
guía (apéndices con resultados propios), declarada en presente en la cabecera de F
(líneas 2154–2159) sin narrar ninguna reorganización. Único roce: el hallazgo 1.1
(el puntero de Teorema 1 con `A=−J`), ya reportado en la Pasada 1.

### §VII — Doble audiencia: sin violaciones nuevas

Las anclas y glosas añadidas en la ronda anterior están todas en su sitio (Apéndice A
línea 1115, Apéndice B 1149, D.3 1517 y 1557, H.1 1884, aviso de vacuidad de E 1799;
glosas de `Z` 141, `J(θ)` 505, `Σ` 1343, `C¹` 212, exponente de Lyapunov 404–407,
información mutua 1857–1860). El Resumen accesible (líneas 70–83) sigue sin fórmulas y
pasa la prueba de secundaria. No encontré símbolo nuevo sin glosa ni ancla faltante que
las auditorías previas no hubieran ya tratado.

### §I–§III, §V, §VI — sin hallazgos

Nada nuevo respecto de `STYLE_GUIDE_AUDIT.md`: no detecté redundancia DRY nueva, digresión
YAGNI nueva (la nota Odrzywołek sigue correctamente en nota al pie), ni pérdida de las 5 W
en Resumen/Introducción.

---

## Resumen de acciones recomendadas (en orden)

1. **(§VIII)** Reescribir la nota de numeración de las líneas 448–449 sin "corpus", como
   regla en presente del documento (propuesta de texto en 2.1).
2. **(§VIII)** Línea 665: "la conjetura del corpus" → "la conjetura informal" (o similar).
3. **(§VIII, opcional)** Línea 438: desambiguar "era hasta aquí".
4. **(Pasada 1)** Línea 618: `A=−J` → `M=−J` en el puntero del Teorema 1.
5. **(Pasada 1)** Añadir el Apéndice J al mapa de lectura de §6.3.
6. **(Pasada 1)** Citar o eliminar las cuatro referencias huérfanas (Monderer y Shapley;
   Neubert y Caswell; Pinkard y Waller; Zhai et al.).
7. **(Pasada 1, menor)** Explicitar `N=C_{i*}` en el enunciado de la Proposición 14.
8. **(Deuda de publicación)** Resolver el PLACEHOLDER de Material suplementario antes de
   cualquier versión pública.

No se fabricaron hallazgos: fuera de esta lista, la recomputación matemática y la lectura
de estilo no encontraron nada más.
