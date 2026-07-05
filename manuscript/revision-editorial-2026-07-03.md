---
title: "Revisión editorial extensiva: paper.md y anexos"
date: 2026-07-03
scope: manuscript/paper.md (foco) + sources/*.md + NUCLEO.md
criterio: SOLID/KISS/DRY aplicados a escritura; legibilidad y cadencia pedagógica;
  doble registro (revista matemática de primer nivel + divulgación), con prioridad
  del rigor académico según decisión del autor (2026-07-03).
---

# Revisión editorial — `paper.md` y anexos

Este informe diagnostica y propone; cada hallazgo cita `archivo:línea` verificado
contra los fuentes al 2026-07-03 **antes de aplicar las correcciones**. Las
correcciones se aplicaron el mismo día (mismo ciclo de trabajo): los números de
línea citados refieren a la versión **pre-revisión**, recuperable en el historial
de git. Estado de aplicación: todos los P0, los P1 y los P2 de la tabla del §5.1
fueron aplicados, salvo la compresión de `NUCLEO.md` §8 y la fusión de
`svd-jacobiano-lyapunov.md` (marcado con nota de procedencia en su lugar), por ser
material de trabajo interno sin efecto sobre la publicabilidad.

---

## 1. Resumen ejecutivo

Prioridades: **P0** = bloqueante para coherencia interna o publicabilidad;
**P1** = estructural (cambia el esqueleto, no el contenido); **P2** = pulido.

| # | P | Hallazgo | Dónde |
|---|---|----------|-------|
| 1 | P0 | El anexo-fuente `[P]` usa `β` para el acoplamiento en **todas** sus fórmulas (18 ocurrencias); el canon del proyecto lo renombró a `γ` y reservó `β` para la β-reducción. La fuente primaria contradice la tabla de símbolos que se apoya en ella. | `sources/problema-persecucion-destino-movil.md:88,95,143,150`; canon en `NUCLEO.md:168`, `sources/calculo-lambda.md:11-15` |
| 2 | P0 | El paper cita el directorio `sources/` como desarrollo del fondo estático y usa $v^\star=(c/2k)^{1/3}$ con $c$ y $k$ **no definidos** en el texto. Irrecibible en revista: toda cantidad debe definirse o eliminarse. | `manuscript/paper.md:148-150` |
| 3 | P0 | La afirmación central del paper —la identidad $(V\cdot N)/C = \operatorname{softmax}(QK^{\top}/\sqrt d)\,V$— vive en un **blockquote de notación**, no en un entorno Definición + Proposición con demostración. Es el resultado más demostrable del trabajo y es el único que una revista exigiría formalizado. | `manuscript/paper.md:89-107` |
| 4 | P0 | Referencia interna rota: §6 invoca "el juego de auto-destilación de §3", pero ese término **no aparece en §3** (que dice "se autorregulan, cada una contra una copia lenta de sí misma"). | `manuscript/paper.md:247` vs `123-124` |
| 5 | P0 | Cita de trazabilidad dudosa: "Sethi, A., et al. (2020)" en un anexo, **sin entrada en** `bibliografia.md` (la fuente de verdad). Viola la convención del proyecto ("cite real identifiers"). | `sources/procesamiento-predictivo.md:59` |
| 6 | P1 | §6 concentra **dos conceptos** (libertad-de-meta y libertad-de-continuación) y lo delatan tres avisos de "no confundir" en 75 líneas. Pide dividirse en dos secciones. | `manuscript/paper.md:198-201, 253-259, 261-273` |
| 7 | P1 | La "Nota de procedencia y notación" de §2 (19 líneas de blockquote) mezcla **cuatro responsabilidades**: atribución, defensa de la notación, refutación de la lectura ingenua y adelanto del Apéndice C. | `manuscript/paper.md:89-107` |
| 8 | P1 | La Definición de libertad carece de marco formal (espacio, regularidad de $u(v)$, punto de operación); el estimador $\hat\gamma$ y el test de Wald carecen de supuestos. | `manuscript/paper.md:191-196, 213-221` |
| 9 | P1 | El párrafo final del Apéndice C apila **seis ideas** en un solo bloque (dos rutas, memes/priors, tokens vs parámetros, complejidad combinatoria, percolación/insight/tipping point, Lewin). Residuo de sesión de síntesis. | `manuscript/paper.md:457-476` |
| 10 | P1 | Duplicación casi literal entre `lewin-former-session.md` (fuente cruda `[L]`) y `formula-sc-transformers.md` (reescritura canónica), **con notación divergente** (`λ/μ` vs `λ'/μ'` — la fuente cruda tiene 0 ocurrencias de `λ'`). Dos copias vivas de la misma arquitectura. | `sources/lewin-former-session.md` §3 vs `sources/formula-sc-transformers.md` §4 |
| 11 | P2 | El Resumen introduce ~8 conceptos sin jerarquía (Lewin, $(V\cdot N)/C$, atención, dos matrices, tokens de vida, seguir jugando, $\gamma$, autómatas). | `manuscript/paper.md:8-24` |
| 12 | P2 | Un concepto, tres nombres: "libertad$_0$" (§2), "libertad madura" (§2), "libertad de origen $S/C$" (Ap. C). | `manuscript/paper.md:53,55,448` |
| 13 | P2 | Duplicación bidireccional NUCLEO §8 ↔ `automatas-celulares.md` (diccionario de fenómenos ítem por ítem); Shannon replicado en ≥4 sitios (el propio anexo lo declara: "Ya integrado en:"). | `NUCLEO.md:101-111`; `sources/shannon-entropia-informacion.md:45` |
| 14 | P2 | `sources/README.md` documenta un esquema (`YYYY-MM-DD_slug.md`, header `source/captured`) que **ningún archivo del directorio cumple** (el header real es `src/title/o:`). | `sources/README.md:8-16` |
| 15 | P2 | Párrafos-muro con guiones anidados y citas intercaladas en el punto de máxima densidad conceptual del paper. | `manuscript/paper.md:230-243` |

---

## 2. Metodología: los principios traducidos a escritura

| Principio | En código | Aquí, en escritura |
|---|---|---|
| **S**ingle responsibility | una clase, una razón de cambio | una sección responde **una** pregunta; un anexo posee **un** concepto. Síntoma de violación: avisos repetidos de "no confundir", títulos con "y" |
| **O**pen/closed | extender sin modificar | el cuerpo se extiende por apéndices y referencias, no reabriendo argumentos ya cerrados. Síntoma: el mismo argumento re-explicado al reutilizarse |
| **L**iskov (sustitución) | subtipo sustituible sin romper | un término/símbolo es sustituible por su definición **en cualquier punto del corpus** sin cambiar de significado. Síntoma: homónimos, renombres a medias, referencias a términos nunca definidos |
| **I**nterface segregation | no depender de lo que no se usa | el lector académico no atraviesa la capa divulgativa ni viceversa: capas separables (imagen → formalización → caveat) |
| **D**ependency inversion | depender de abstracciones | cada sección depende de **definiciones ya dadas**, no de material futuro ("aviso más abajo") ni externo al texto (`sources/`) |
| **KISS** | lo más simple que funcione | una idea por párrafo; fórmula solo si trabaja; la imagen más corta que ancle el concepto |
| **DRY** | una fuente de verdad | cada concepto tiene **un dueño** (la sección/anexo donde se define con autoridad); el resto lo referencia, no lo re-explica |

---

## 3. El archivo principal: `manuscript/paper.md`

### 3.1 Responsabilidad única — mapa de secciones

| Sección | Pregunta que responde | Veredicto SRP |
|---|---|---|
| Resumen | — | ⚠ sobrecargado (ver §3.4) |
| §1 Introducción | ¿qué tesis y qué ruta? | ✔ limpia; buen contrato con el lector (líneas 40-45) |
| §2 $(V\cdot N)/C$ | ¿de dónde sale la conducta? | ⚠ la derivación es una responsabilidad; la nota 89-107 son cuatro más |
| §3 Dos jugadores | ¿por qué el entorno es agente? | ✔ corta y única |
| §4 La vida como secuencia | ¿cuál es el objetivo del juego? | ✔ corta y única |
| §5 Persecución | ¿qué pasa cuando la meta responde? | ⚠ arrastra el fondo estático sin definirlo (148-150) |
| §6 La libertad | ¿qué es la libertad? | ✘ **dos** conceptos, tres avisos de no confundir |
| §7 Autómatas | ¿dónde se ve correr? | ✔ única |
| §8 Alcance | ¿qué no afirma? | ✔ ejemplar — la mejor sección del paper en disciplina |
| Ap. A Símbolos | diccionario | ✔ |
| Ap. B Autómatas | precisión de la analogía | ✔ (con una repetición interna, ver §3.2) |
| Ap. C Tres lecturas | equivalencias formales | ⚠ el último párrafo (457-476) es otra sección disfrazada |

**El caso §6.** Entre las líneas 184 y 273 conviven: (a) la definición de
libertad-de-meta y su taxonomía; (b) cuatro consecuencias operativas; (c) el caso
autovector y la identidad $\lambda$; (d) la libertad-de-continuación; (e) la tabla de
asimetría 0/1. El texto necesita advertir **tres veces** que no se confundan (198-201:
"no debe confundirse con ésta: viven en umbrales distintos (aviso más abajo)"; 253:
"Aquí está la distinción que hay que no confundir"; y la tabla 261-273 que existe para
lo mismo). Cuando una sección necesita tres carteles de "cuidado con mezclar", la
sección ya mezcló. Propuesta:

- **§6 La libertad como acoplamiento**: definición, taxonomía, las cuatro
  consecuencias. Termina en la línea 228 actual.
- **§7 (nueva) La segunda libertad: identidad y continuación**: caso autovector,
  defensa de la identidad, asimetría 0/1 con su tabla. Un solo aviso de distinción,
  al abrirla: "esta sección define una libertad distinta de la de §6".
- Los autómatas pasan a §8 y Alcance a §9.

Con la división, los tres avisos colapsan en uno y la tabla 261-273 deja de ser un
parche para volverse el cierre natural de la sección nueva.

**La nota de §2 (89-107).** Sus cuatro responsabilidades y su destino natural:

1. *Atribución* ("la forma de esta sección es el mecanismo de atención de Vaswani") —
   una frase en el cuerpo de §2, donde ya está insinuada (línea 84: "como el de un
   modelo de lenguaje").
2. *La identidad formal* $(V\cdot N)/C = S/Z = \operatorname{softmax}(\cdot)V$ — es el
   **resultado principal**: merece Definición + Proposición numeradas en el cuerpo
   (boceto A, §5 de este informe).
3. *Refutación de la lectura ingenua* $(V\cdot Q)/K$ — un Remark de dos líneas tras
   la Proposición.
4. *Adelanto de las tres lecturas y punteros bibliográficos* — sobra: el Apéndice C ya
   existe; basta "(las tres lecturas equivalentes, en el Apéndice C)".

**El párrafo final del Apéndice C (457-476).** Un solo bloque encadena: las dos rutas
como no-escape, memes como priors, tokens/contexto vs parámetros/pesos, complejidad
combinatoria (Hidalgo–Hausmann, Wolfram–Conway), percolación + umbral crítico +
insight + tipping point (Granovetter), y el cierre lewiniano. Son tres párrafos como
mínimo (rutas y acoplamientos / complejidad combinatoria / fenómenos de umbral), y
cabe preguntarse si percolación–Granovetter aportan al argumento o son conexiones de
sesión de síntesis que el paper puede ceder a `sources/cuadro-comparativo-teorias.md`.
El propio texto ya hedgea ("análogo —no idéntico—", 474): cuando un pasaje necesita
hedgear su propia pertinencia, suele ser señal de recorte.

### 3.2 DRY interno

Regla propuesta: **cada concepto se explica una vez con autoridad (su dueño) y después
se referencia**. Violaciones:

1. **Las dos libertades** se explican en §6 líneas 198-201 (presentación), 253-259
   (la distinción desarrollada), 261-273 (tabla), y otra vez en Ap. C 457-463 ("Por
   eso hay dos libertades (§6)…"). Con la división de §6 propuesta, quedan: una
   presentación (nueva §7) + la tabla; Ap. C referencia sin re-explicar.
2. **Las tres lecturas** aparecen en la nota de §2 (102-107, "admite tres lecturas
   equivalentes… el Apéndice C las alinea término a término") y completas en Ap. C.
   La versión de §2 debe reducirse al puntero.
3. **El caveat del borde del caos** ("alineación heurística, no equivalencia") aparece
   en §7 (293-297), en la introducción del Ap. B (348-349) y de nuevo dentro del
   Ap. B (366-372, "es una hipótesis, no un teorema"). Dueño natural: Ap. B. En §7
   basta una mención con puntero, que ya existe (295-297) — puede recortarse la
   primera mitad del caveat.
4. **El eslogan $(V\cdot N)/C$ re-derivado**: la nota de §2 (93-98) y Ap. C (402-405)
   enuncian la misma identidad con las mismas palabras ("término a término"). Dueño:
   la Proposición del cuerpo (boceto A); Ap. C la *usa*, no la re-enuncia.

### 3.3 Sustituibilidad terminológica (Liskov)

1. **Un concepto, tres nombres.** La cantidad $S/C$ se llama "libertad$_0$" (53),
   "la libertad madura de §6" por oposición (55), y "la libertad de origen $S/C$"
   (448). El lector que llegue al Ap. C debe adivinar que "de origen" = "$_0$".
   Elegir **un** nombre (sugerencia: *libertad de origen*, que es descriptivo y no
   requiere subíndice) y usarlo en las tres apariciones.
2. **Referencia rota** (P0): "El juego de auto-destilación de §3" (247). §3 describe
   el mecanismo ("se autorregulan, cada una contra una copia lenta de sí misma",
   123-124) pero nunca lo **nombra**. Arreglo mínimo: introducir el término en §3
   ("…una copia lenta de sí misma —un juego de *auto-destilación*—") o cambiar la
   invocación de 247 por la frase descriptiva. La palabra además carga jerga de
   *machine learning* (distillation) que el paper nunca presenta: si se conserva,
   necesita su fila en el Ap. A.
3. **Doble nomenclatura $N\to Q$, $C\to K$, $V$.** Cada concepto lewiniano carga dos
   símbolos (el de campo y el de atención). El paper lo gestiona con el Ap. A, pero el
   cuerpo alterna sistemas: §2 define con $W_q p$, $W_k e_i$; el Ap. C tabula ambos.
   Esto es un costo asumido conscientemente (el puente *es* la tesis), pero la regla
   debe ser explícita y única: **en el cuerpo, símbolos de campo; los de atención solo
   en la Proposición-puente y en las tablas de equivalencia**. Hoy la nota de §2 los
   mezcla en una misma oración (97-98).
4. **$\gamma$ "antes $\beta$"** (Ap. A, 340). Dentro del paper el renombre está
   completo y el aviso es correcto. El problema es de corpus: la fuente primaria `[P]`
   sigue íntegramente en `β` (hallazgo #1). Mientras no migre, cualquier lector que
   siga la cadena paper → NUCLEO → `[P]` encuentra la contradicción.
5. **$\lambda$ vs $\lambda'$ vs $\mu'$.** La convención (prima = concepto, sin prima =
   autovalor; coinciden solo en el límite ideal, 235) es defendible y está declarada
   (Ap. A, 338). Riesgo real: en composición tipográfica de revista, la prima se
   pierde con facilidad y el enunciado "el autovalor $\lambda$ es su identidad
   $\lambda'$" (234-235) se vuelve tautología. Alternativa robusta: letra distinta
   para el concepto (p. ej. $\iota$ de identidad, $\nu$ de norma), reservando
   $\lambda$ solo para espectros. Decisión de autor; el informe solo señala la
   fragilidad.

### 3.4 KISS, legibilidad y cadencia pedagógica

**Perfil de rampa.** Densidad conceptual estimada por sección: §1 baja → **§2 alta**
→ §3-§4 baja → §5 media-alta → **§6 muy alta** → §7 baja → §8 baja. Dos observaciones:

- La subida más empinada (§2: siete términos lewinianos + cuatro ecuaciones + la nota)
  llega inmediatamente después de la introducción, sin un ejemplo previo que ancle.
  Las imágenes fuertes del paper (Aquiles, la escalera mecánica, la Reina Roja) viven
  todas en §5: el lector divulgativo atraviesa 100 líneas de álgebra antes de la
  primera imagen memorable. Mover una viñeta de dos frases al final de §1 (el caso
  "sin muro visible donde todo esfuerzo se cancela" de 31-34 casi lo es ya —
  concretarlo en una situación) abarataría la rampa sin costo académico.
- §6 es el clímax y a la vez el pico de densidad, con la deuda cognitiva de §2 aún
  viva. La división propuesta en §3.1 reparte esa carga en dos mesetas.

**El Resumen (8-24).** Encadena Lewin, $(V\cdot N)/C$, atención, dos matrices,
tokens de nacimiento/muerte, seguir jugando, $\gamma$, $1-\gamma$ y autómatas — ocho
conceptos en un párrafo, cada uno con una frase. Un resumen de revista necesita
jerarquía: **una** afirmación central (la libertad es $1-\gamma$, medible por
perturbación), **dos** apoyos (la formalización del campo lewiniano como atención; el
modelo en autómatas), y el resto se descubre en el texto. Boceto C en §5.

**§5, el fondo estático (145-150).** El párrafo introduce un compromiso
velocidad-consumo, la forma de U, y $v^\star = (c/2k)^{1/3}$ — con $c$ y $k$ que no se
definen **en ningún punto del paper** — y despacha el desarrollo a "(desarrollado en
`sources/`)". Para una revista esto es doblemente inaceptable: símbolos indefinidos y
una cita a un directorio del repositorio. Dos arreglos posibles:
(a) *recorte* (recomendado): el fondo estático se comprime a dos frases sin fórmula
("ir más rápido consume más que proporcionalmente; con distancia desconocida no hay
óptimo calculable, solo criterios") — la tesis de §5 no usa $v^\star$;
(b) *promoción*: definir $c$ (consumo basal) y $k$ (coeficiente del término
cuadrático) en una nota y derivar $v^\star$ en un apéndice. Solo si el resultado se
usa después, que hoy no ocurre.

**Párrafos-muro (230-243).** Un solo párrafo contiene el caso autovector, los tres
regímenes de $|\lambda|$, y una ristra de citas intercaladas dentro de un paréntesis
dentro de un guion ("sin acotar, escala sin freno: Reina Roja, con el umbral de la
telaraña de Kaldor, 1934, la carrera de Richardson, 1960, y la Reina Roja de Van
Valen, 1973, y Dawkins–Krebs, 1979"). Es el pasaje menos legible del paper en su
punto conceptualmente más delicado. Arreglo: un párrafo por régimen (absorción /
amplificación / preservación) y las cuatro citas movidas a una sola frase de cierre o
al Ap. A. En general: **máximo un nivel de guiones por oración**; el paper anida dos
y hasta tres (p. ej. 235-243).

**Doble registro en capas.** Decisión del autor: capas con prioridad de rigor. La
micro-estructura recomendada por sección:

1. *Imagen* — un párrafo divulgativo que ancla (la escalera mecánica, el león de
   Besicovitch). Sin símbolos nuevos.
2. *Formalización* — definiciones y proposiciones numeradas, demostraciones o
   referencia a apéndice. Sin metáforas nuevas.
3. *Caveat* — caja o párrafo final marcado (homónimos, límites de la analogía).

§5 ya casi cumple el patrón (tabla + imágenes + figura); §6 lo invierte (define
primero, ilustra a medias, advierte tres veces); §2 mezcla las tres capas en la nota.
Aplicar el patrón uniformemente es la reforma de cadencia de mejor relación
costo/beneficio: cada lector "se suscribe" a su capa, y las capas nunca se
interrumpen mutuamente (principio I).

**Activos a conservar.** El informe también debe decir qué funciona: la tricotomía
Zenón/cinta/Reina Roja con sus tres imágenes (175-180) es el mejor pasaje divulgativo
del corpus; §8 (Alcance) es ejemplar en honestidad y brevedad; la tabla del Ap. C es
un formato correcto para equivalencias; la conclusión de una sola frase (316-319)
cierra bien. La revisión estructural no debe diluirlos.

### 3.5 Rigor matemático — brecha contra revista de primer nivel

El paper hoy es un ensayo interdisciplinario con esqueleto matemático implícito. Una
revista matemática seria exige que ese esqueleto sea explícito: entornos numerados,
hipótesis declaradas, demostraciones (aunque sean de tres líneas), y una frontera
nítida entre resultado e interpretación. Inventario:

**Lo que merece entorno formal y hoy no lo tiene:**

| Enunciado | Hoy | Debería ser |
|---|---|---|
| El campo: $p\in\mathbb{R}^d$, $e_i\in\mathbb{R}^d$, matrices $W_q,W_k,W_v$ | prosa de §2 (64-67), sin espacios ni dimensiones declaradas | **Definición 1** (el marco). Nada en el paper dice siquiera $p\in\mathbb{R}^d$ |
| Valencia, pesos, conducta | ecuaciones sueltas (70-81) | parte de la Definición 1 o **Definición 2** |
| $(V\cdot N)/C = S/Z = \operatorname{softmax}(QK^{\top}/\sqrt d)V$ | blockquote (92-98), "es una identidad, no una analogía" | **Proposición 1** con las dos convenciones como definiciones previas y demostración término a término (boceto A) |
| Lectura ingenua $(V\cdot Q)/K$ descartada | paréntesis (100-102) | **Remark** tras la Proposición 1 |
| Curva de reacción $u(v)$ | prosa de §5 (158) | **Definición 3** con hipótesis: $u:\mathbb{R}_{\ge0}\to\mathbb{R}_{\ge0}$, $C^1$ en un entorno del punto de operación |
| Libertad $\mathcal{L}=1-\gamma$ | ya es "Definición" (191-196) ✔ | conservar; ahora hereda el marco de la Def. 3 en vez de flotar |
| Puente $\gamma\leftrightarrow\lambda$ en el caso lineal | prosa del Ap. B (374-383): "las pendientes de reacción **son** los autovalores" | **Proposición 2**: en el sistema lineal bilateral 2×2 (Richardson/Kaldor), enunciar y demostrar — es álgebra de una matriz 2×2 — que la condición de pendiente $=1$ equivale a un autovalor en el círculo unidad. Es la única pieza del puente a tres escalas que es un teorema; demostrarla compra la honestidad de llamar heurística al resto |
| Estimador $\hat\gamma = 1+\Delta\dot s/\Delta v$ | fórmula suelta (216) | **Proposición 3** con supuestos: $\gamma$ constante entre los dos niveles de $v$, ruido aditivo de media cero, estacionariedad de $u(\cdot)$ durante el sondeo. El test de Wald (221) requiere declarar el modelo de ruido; hoy "con ruido se contrasta $H_0$" es un gesto, no un procedimiento |
| $\lambda'$ (identidad como rigidez de defensa) | oscila entre espectral (235: "aquí coinciden") y programática (249: "no un hecho espectral") | o **Definición** operativa (p. ej.: peso del término de auto-destilación en el objetivo del jugador — el material existe en `sources/formula-sc-transformers.md` §4) o declaración explícita de noción programática fuera del aparato formal |

**Lo que es interpretación y debe presentarse como tal.** Las identidades del Ap. C
(softmax = Gibbs, $Z$ = partición, $\mathcal{F}=-\ln Z$) son formalmente correctas y
pueden enunciarse como proposiciones; pero las **lecturas** (prior/posterior,
inferencia activa, "la vida como secuencia", el inconsciente como segundo jugador) son
interpretación. El paper ya es honesto en varios puntos (§8; "alineación heurística",
294; "metáfora de visualización", 393-394) — la reforma es estructural, no de
honestidad: separar tipográficamente resultado (entorno numerado) de lectura (prosa),
para que el referee matemático pueda verificar la cadena Def → Prop sin adjudicar la
filosofía.

**Género y jerarquía.** Tal como está ordenado, el paper pide al referee matemático
atravesar Lewin, Carse y el inconsciente antes de llegar a la primera cantidad bien
definida. Para revista matemática conviene invertir: motivación breve (§1) →
Definiciones y Proposiciones 1-3 (§§2, 5, 6) con sus demostraciones → interpretación
lewiniana y de juego como discusión (§§3-4 actuales, comprimidas) → autómatas como
ejemplo → apéndices. Las secciones §3 y §4 (dos jugadores, la vida como secuencia)
son las más costosas de sostener frente a un referee: no contienen matemática nueva y
sí las afirmaciones más especulativas; comprimirlas a una subsección de motivación
("el entorno como segundo optimizador") reduce superficie de ataque sin perder el
argumento. Alternativa legítima: mantener el orden actual y apuntar a revista de
ciencia cognitiva matemática / sistemas complejos, donde el ensayo con esqueleto
formal es género aceptado. La decisión es del autor; lo no negociable en cualquier
caso son las filas de la tabla anterior.

### 3.6 Dependencias (D) e interfaces (I)

- **Dependencias hacia adelante**: "aparece al cerrar la sección… (aviso más abajo)"
  (200-201) obliga al lector a cargar una advertencia sin contenido durante 50 líneas.
  Con la división de §6 desaparece la necesidad.
- **Dependencias externas al texto**: `sources/` citado en el cuerpo (150) y
  `sources/bibliografia.md` en la nota (107) y el Ap. A (325). En revista, eso es
  *material suplementario* formal con su propio identificador, o nada. La nota final
  (507-508) puede sobrevivir como agradecimiento/disponibilidad de materiales.
- **Interfaces**: hoy el lector académico tropieza con imágenes dentro de las
  definiciones (la nota de §2 intercala eslogan, fórmula y refutación) y el lector
  general con avisos de homónimos en medio de las imágenes (335-336, 340 dentro de la
  tabla del Ap. A está bien; 427-429 dentro del flujo del Ap. C, peor). El patrón de
  tres capas de §3.4 es la solución transversal.

---

## 4. Los anexos (`sources/`)

### 4.1 Dos generaciones de anexos

El hallazgo estructural: conviven **notas canónicas** (header `src:/title:/o/:`,
notación de NUCLEO, español consistente) y **residuo crudo de chat** (sin header,
notación ajena, restos de UI de conversación).

| Anexo | Estado | Veredicto |
|---|---|---|
| `bibliografia.md` | canónico | ✔ columna vertebral; cerrar huecos (§4.4) |
| `cuadro-comparativo-teorias.md` | canónico | ✔ el mapa del proyecto; sus §3 y §6 son metaeditorial (notas de autor, no de lector) |
| `formula-sc-transformers.md` | canónico | ✔ dueño de la derivación $S/C$; el paper depende de él más que de ningún otro |
| `caso-autovector-y-general.md` | canónico | ✔ núcleo argumental de las dos libertades; su §5 es TODO de implementación |
| `automatas-celulares.md` | canónico | ✔ dueño del ejemplo; §6-§7 son planificación |
| `cuatro-casos-libertad-0-1.md` | canónico | ✔ el que mejor desarrolla en vez de repetir (la asimetría 0/1) |
| `calculo-lambda.md` | canónico | ✔ conservar; podar el §5 de auto-evaluación ("el guiño se descartó") — meta-comentario de proceso |
| `shannon-entropia-informacion.md` | canónico | ⚠ se autodeclara redundante (línea 45: "Ya integrado en:" paper Ap. C, NUCLEO, cuadro, bibliografia). Degradar a stub con puntero |
| `problema-persecucion-destino-movil.md` | fuente primaria `[P]`, cruda | ✘ **P0**: toda su notación en `β` (ver §4.2) |
| `lewin-former-session.md` | fuente primaria `[L]`, cruda | ⚠ duplicada casi literal por `formula-sc` con notación divergente; marcar como *raw source*, deduplicar |
| `procesamiento-predictivo.md` | chat de Gemini crudo | ✘ fórmulas rotas por el copiado (94-112), portugués residual (1, 128), cita dudosa (59); su único aporte perdurable (la tabla de unificación) ya fue absorbido y superado por el cuadro comparativo (que lo declara en su línea 7) |
| `apoteiosis.md` | chat crudo, sin header | ✘ su tema central (holografía AdS/CFT) fue **abandonado por el propio corpus** (`cuadro:80`: "Holografía AdS/CFT: abandonada"; `cuadro:168`: "holografía descartada"); referencia a una "simulación interactiva" inexistente (49); la autopoiesis ya está sintetizada en el cuadro. Candidato #1 a eliminación |
| `svd-jacobiano-lyapunov.md` | transcripción cruda | ⚠ contenido pedagógico bueno (la mejor explicación de la cadena Jacobiano→SVD→Lyapunov) pero en notación de libro de texto, con la pregunta del usuario como línea 1 y cierre de chat ("¿Te gustaría explorar…?", 54). Reescribir en notación del proyecto y fusionar |
| `README.md` | desactualizado | ✘ documenta esquema `YYYY-MM-DD_slug` + header `source/captured` que ningún archivo cumple |

### 4.2 Notación — las cinco colisiones (Liskov a nivel corpus)

| # | Colisión | Canon | Infractor |
|---|---|---|---|
| 1 | **`β` vs `γ`** para el acoplamiento | `γ` (`NUCLEO.md:168`; `β` reservada para β-reducción, `calculo-lambda.md:11-15`) | `problema-persecucion-destino-movil.md` — 18 ocurrencias: definición (88), tricotomía (95-101), no-introspección (143-144), estimador `β̂` (150), test `H₀:β≥1` |
| 2 | `λ/μ` vs `λ'/μ'` para identidad/norma | prima = concepto (`NUCLEO`, Ap. A del paper) | `lewin-former-session.md` — 0 ocurrencias de `λ'`; usa `λ`, `μ` sin prima |
| 3 | `b` aerodinámico vs `k` | `k` (porque `b` = conducta) | `problema-persecucion` usa `b v²` y `v*=(c/2b)^{1/3}` |
| 4 | `g(p)/c(E)` vs `p*/e*` para los objetivos | `p*`, `e*` | `lewin-former-session.md` |
| 5 | `s` (nº de regiones) vs `s` (brecha) | `R` para regiones (resuelto en `formula-sc`) | `lewin-former-session.md` |

La #1 es la grave: `[P]` es la fuente primaria del núcleo del paper (§5-§6), y su
notación contradice frontalmente la tabla de símbolos que el paper publica (Ap. A,
340, que además dedica su aviso justamente a "no la β de Richardson… ni la de Wald").
Migración mecánica y segura: `β→γ`, `β̂→γ̂`, `b(aero)→k`.

### 4.3 Mapa de duplicación (concepto → archivos → dueño propuesto)

| Concepto | Aparece en | Dueño propuesto |
|---|---|---|
| Derivación $(V\cdot N)/C = \operatorname{softmax}$ | formula-sc §2 · NUCLEO §0 · cuadro §4 · lewin-former §3.2 · paper §2+Ap.C | **formula-sc** (fuente) → paper Prop. 1 (publicación) |
| Juego adversarial + destilación teacher-EMA | lewin-former §3 ↔ formula-sc §4 (casi literal, notación divergente) | **formula-sc**; lewin-former queda como procedencia |
| Caso autovector raro / identidad defendida | caso-autovector · formula-sc §5 · NUCLEO §5 · automatas §4 | **caso-autovector** |
| Cuatro lecturas equivalentes | formula-sc §2b · cuadro §1+§4 · NUCLEO:29 · shannon | **paper Ap. C** (es su única función) |
| Tricotomía + estimador $\hat\gamma$ | problema-persecucion §3-4 · NUCLEO §4 · cuadro §1-2 · automatas §6 | **problema-persecucion** (tras migrar β→γ) |
| Diccionario de fenómenos CA + 4 clases | automatas §2-3 ↔ NUCLEO §8 (ítem por ítem, bidireccional) | **automatas**; NUCLEO §8 se comprime a índice |
| `\|λ\|=1` necesaria-no-suficiente | automatas · NUCLEO:111 · calculo-lambda §4 | **automatas** (o paper Ap. B) |
| Jacobiano→SVD→Lyapunov | svd-jacobiano · cuadro §5 · caso-autovector §2 | **caso-autovector** (absorbe svd-jacobiano) |
| Shannon / $\mathcal{F}$ / Ruelle-Pesin / entropía≠complejidad | shannon · NUCLEO:127 · cuadro · formula-sc §2b · paper Ap. C | **paper Ap. C** + bibliografia §13; shannon → stub |
| Bloques "→ analysis/ (próximos pasos)" | formula-sc §6 · caso-autovector §5 · automatas §7 · lewin-former §4 | **un** doc de roadmap (p. ej. `analysis/ROADMAP.md`); exposición ≠ TODO |

### 4.4 Citas y trazabilidad

- **"Sethi, A., et al. (2020)"** (`procesamiento-predictivo.md:59`): sin entrada en
  `bibliografia.md` y de atribución dudosa (la revisión canónica de psicosis y
  procesamiento predictivo se suele atribuir a Sterzer et al. 2018). Verificar contra
  la fuente real o eliminar. Mientras tanto, el anexo no es citable.
- **Clark 2013/2016, Barrett 2017** (mismo anexo) y **Nadaraya/Watson 1964** (cuadro
  §1): mencionados sin entrada propia en `bibliografia.md`. Agregar entradas
  verificadas o retirar las menciones.
- **"Dawkins–Kreps"** (`problema-persecucion:198`): errata por **Krebs** (correcto en
  `bibliografia.md` §3 y en el paper, referencia 10).
- Lo positivo: `bibliografia.md` es ejemplar (DOIs, arXiv, ISBN, marca honesta de
  "sin DOI confirmado") y las citas del paper son consistentes con ella. El sistema
  de marcas `[P]/[bg]/[impl]/[ref]` del cuadro y la bibliografía es una buena práctica
  que debería propagarse a los anexos crudos.

### 4.5 Recomendación estructural de `sources/`

- **Corregir (P0)**: migrar la notación de `problema-persecucion` (β→γ, b→k) y de
  `lewin-former` (λ→λ', g/c→p\*/e\*, s→R); o, mínimo, estampar en su header
  "notación pre-renombre, ver NUCLEO:168".
- **Fusionar**: `svd-jacobiano-lyapunov` → sección de `caso-autovector-y-general`
  reescrita en notación del proyecto; los cuatro bloques "→ analysis/" → un roadmap.
- **Degradar**: `apoteiosis` (eliminar §1-holografía, ya abandonada; dejar a lo sumo
  un stub de autopoiesis que apunte al cuadro); `procesamiento-predictivo` (stub de
  procedencia: su tabla ya vive superada en el cuadro); `shannon` (stub con puntero
  al paper Ap. C, como su propia sección "Ya integrado en" sugiere).
- **Reescribir**: `README.md` para reflejar la realidad: dos clases de anexo (nota
  canónica con header `src/title/o:` vs fuente cruda) y la convención real de nombres.

---

## 5. Recomendaciones priorizadas y bocetos

### 5.1 Tabla de acciones

| P | Acción | Archivo | Esfuerzo |
|---|---|---|---|
| P0 | Migrar β→γ, b→k (y errata Kreps) | `sources/problema-persecucion-destino-movil.md` | bajo (mecánico) |
| P0 | Definir o eliminar $v^\star=(c/2k)^{1/3}$; quitar la cita a `sources/` del cuerpo | `paper.md:148-150` | bajo |
| P0 | Elevar la identidad S/C a Definición + Proposición 1 con demostración (boceto A) | `paper.md` §2 | medio |
| P0 | Reparar "auto-destilación de §3" (nombrar en §3 o describir en §6) | `paper.md:123-124, 247` | trivial |
| P0 | Verificar/eliminar "Sethi et al. 2020"; completar Clark/Barrett/Nadaraya-Watson en bibliografia o retirar menciones | `sources/procesamiento-predictivo.md`, `bibliografia.md` | bajo |
| P1 | Dividir §6 en dos secciones (boceto B) | `paper.md` §6 | medio |
| P1 | Desarmar la nota de §2 en sus cuatro destinos | `paper.md:89-107` | medio |
| P1 | Marco formal: Definiciones 1-3, Proposiciones 2-3 con hipótesis (tabla de §3.5) | `paper.md` §§2,5,6, Ap. B | alto |
| P1 | Partir el párrafo final del Ap. C en tres; evaluar recorte de percolación/Granovetter | `paper.md:457-476` | bajo |
| P1 | Deduplicar lewin-former ↔ formula-sc; migrar notación de lewin-former | `sources/` | medio |
| P2 | Reescribir el Resumen con jerarquía 1+2 (boceto C) | `paper.md:8-24` | bajo |
| P2 | Unificar "libertad₀ / madura / de origen" en un solo término | `paper.md:53,55,448` | trivial |
| P2 | Comprimir NUCLEO §8 a índice; degradar shannon/apoteiosis/proc-predictivo a stubs | `NUCLEO.md`, `sources/` | bajo |
| P2 | Reescribir `sources/README.md` según la convención real | `sources/README.md` | trivial |
| P2 | Partir 230-243 en un párrafo por régimen; regla "un nivel de guiones por oración" | `paper.md` | bajo |
| P2 | Aplicar el patrón de tres capas (imagen → formalización → caveat) en §§2, 6 | `paper.md` | medio |

### 5.2 Boceto A — la nota de §2 como Definición + Proposición

> **Definición 1 (campo).** Un *campo* es una tupla $(p, \{e_i\}_{i=1}^R, W_q, W_k,
> W_v)$ con $p \in \mathbb{R}^{d_p}$ (la persona), $e_i \in \mathbb{R}^{d_e}$ (las
> regiones del entorno) y $W_q \in \mathbb{R}^{d\times d_p}$, $W_k, W_v \in
> \mathbb{R}^{d\times d_e}$. La *valencia* de la región $i$ es $\alpha_i = (W_q
> p)^{\top}(W_k e_i)$; los *pesos* son $w_i = \exp(\alpha_i/\sqrt d)/Z$ con $Z =
> \sum_j \exp(\alpha_j/\sqrt d)$; la *conducta* es $b = \sum_i w_i (W_v e_i)$.
>
> **Definición 2 (convenciones del eslogan).** Escribimos $N := W_q p$ (necesidad),
> $C_i := W_k e_i$ (condiciones), $V_i := W_v e_i$ (valores). El producto $V\cdot N$
> denota la agregación $S := \sum_i \exp(\langle N, C_i\rangle/\sqrt d)\, V_i$ y la
> división $/C$ denota la normalización por $Z(C) := \sum_j \exp(\langle N,
> C_j\rangle/\sqrt d)$.
>
> **Proposición 1.** Con las Definiciones 1-2, $(V\cdot N)/C = S/Z = b =
> \operatorname{softmax}(QK^{\top}/\sqrt d)\,V$, donde $Q = W_q p$, $K$ y $V$ apilan
> $W_k e_i$ y $W_v e_i$. *Demostración.* Inmediata por sustitución: el término
> $i$-ésimo de $S/Z$ es $w_i V_i$ con $w_i$ de la Def. 1, que es la fila del softmax
> aplicada a los valores. ∎
>
> **Observación (lectura ingenua).** La partición $(V\cdot Q)/K$ es dimensionalmente
> incoherente: $C$ interviene dos veces a través de un solo softmax — en los pesos del
> numerador y, contraída a escalar, en $Z(C)$.
>
> *Procedencia:* la computación de la Prop. 1 es el mecanismo de atención de Vaswani
> et al. (2017). Sus lecturas equivalentes (predictiva, térmica): Apéndice C.

Esto convierte el resultado central en objeto verificable en diez líneas, y libera al
cuerpo de §2 del blockquote.

### 5.3 Boceto B — partición de §6 (esqueleto)

```
§6 La libertad como acoplamiento          [= actual 184-228]
   imagen: empujar y que el mundo empuje de vuelta
   Definición 4 (libertad-de-meta): L(v) = 1 − γ(v)   [ya existe, 191-196]
   taxonomía: libre / cinta / cautivo
   cuatro consecuencias (medir≠sentir, test, costo, barrera dinámica)
   cierre-puente: "esta libertad mide cambiar el mundo; queda medir
   seguir siendo uno mismo" → §7

§7 La segunda libertad: identidad y continuación   [= actual 230-273]
   apertura con la distinción ÚNICA: dos libertades, dos umbrales
   imagen: ser un modo del propio mundo
   caso ideal E·p = λp; regímenes |λ| (un párrafo por régimen)
   caso general: la identidad se defiende (auto-destilación, ya nombrada en §3)
   tabla de asimetría 0/1 como cierre natural

§8 Autómatas celulares   [= actual §7]
§9 Alcance y conclusión  [= actual §8]
```

Los tres avisos de "no confundir" colapsan en la apertura de §7; la tabla 261-273
deja de ser parche y pasa a ser conclusión.

### 5.4 Boceto C — el Resumen con jerarquía

> La teoría de campo de Lewin sostiene que la conducta es función de la persona y su
> entorno, $B = f(P,E)$, pero deja sus nociones centrales sin forma matemática. Este
> trabajo se la da, y de ella extrae una definición medible de libertad. Primero
> mostramos que el campo lewiniano, formalizado mínimamente, es exactamente un
> mecanismo de atención: la conducta resulta ser
> $\operatorname{softmax}(QK^{\top}/\sqrt d)\,V$ (Proposición 1). Segundo, cuando el
> entorno responde al esfuerzo de la persona, la dinámica queda gobernada por el
> acoplamiento $\gamma = du/dv$, y definimos la libertad como el margen $1-\gamma$:
> una cantidad que no puede conocerse por introspección, solo midiéndola —perturbando
> la propia conducta y observando la respuesta del campo—. Los autómatas celulares dan
> un modelo concreto donde la definición corre y sus regímenes se ven. El resto del
> aparato (la vida como secuencia, el juego que se juega para seguir jugando, la
> segunda libertad de continuación) se desarrolla en el texto.

Una afirmación central, dos apoyos, y una frase que promete el resto sin enumerarlo.

---

## 6. Cierre

El corpus tiene un núcleo sólido y bien citado (paper §§5-8, `formula-sc`,
`caso-autovector`, `cuatro-casos`, `automatas`, `bibliografia`) rodeado de dos tipos de
deuda: **deuda de notación** (el renombre β→γ que no llegó a la fuente primaria `[P]`,
las primas de `lewin-former`) y **deuda de estructura** (§6 con dos conceptos, la nota
de §2 con cuatro trabajos, tres anexos-residuo de chat). Ninguna de las dos exige
reescribir contenido: son operaciones de reorganización y formalización sobre material
que ya existe — incluida la única demostración nueva que el paper necesita
(Proposición 2, el caso lineal 2×2), cuyo material ya está enunciado en prosa en el
Apéndice B. Con los P0 y los tres bocetos aplicados, el texto queda con esqueleto
Def-Prop verificable para el referee matemático y con sus imágenes intactas —una por
concepto, en su capa— para el lector de divulgación.
