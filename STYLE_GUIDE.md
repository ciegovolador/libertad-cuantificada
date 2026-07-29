# Guía de Estilo de Escritura y Desarrollo (Writing Style Guide)

Este documento compila los principios filosóficos y arquitectónicos para garantizar que todo el material escrito y el código generado mantengan una alta calidad, coherencia y mantenibilidad. Debe ser consultado antes de redactar cualquier sección técnica o narrativa extensa.

## I. Principios Fundamentales del Software (Arquitectura y Diseño)

Adoptar patrones sólidos en la escritura es tan crucial como adoptarlos en el código.

*   **SOLID:** Asegurar que los conceptos escritos sigan los principios SOLID:
    *   **S**ingle Responsibility Principle (SRP): Cada concepto o módulo debe tener una única razón para cambiar. La documentación debe reflejar esta atomicidad de responsabilidad.
    *   **O**pen/Closed Principle (OCP): El código y la escritura deben estar abiertos a la extensión, pero cerrados a la modificación. Se deben describir mecanismos que permitan añadir funcionalidades sin alterar el núcleo del diseño existente.
    *   **L**iskov Substitution Principle (LSP): Las implementaciones o ejemplos de casos específicos deben sustituir a sus bases conceptuales sin romper la funcionalidad o la lógica general esperada.
    *   **I**nterface Segregation Principle (ISP): Evitar interfaces o documentos demasiado grandes. Dividir las guías en partes más pequeñas y específicas, dedicando solo la documentación necesaria al usuario.
    *   **D**ependency Inversion Principle (DIP): Las altas dependencias conceptuales deben depender de abstracciones, no de implementaciones concretas.

*   **KISS (Keep It Simple, Stupid):** La explicación debe ser lo más simple y directa posible sin sacrificar la precisión técnica. Evitar la complejidad innecesaria en el lenguaje o en los ejemplos de código.
*   **DRY (Don't Repeat Yourself):** Eliminar redundancia conceptual. Si una idea se explica más de una vez, se debe consolidar en un único lugar y referenciar desde allí.
*   **YAGNI (You Ain't Gonna Need It):** No describir o implementar funcionalidades o conceptos que no sean estrictamente necesarios para resolver el problema actual. Mantener el enfoque en lo esencial.

## II. Guías Filosóficas de Escritura

El tono y la estructura narrativa deben alinearse con metodologías probadas:

*   **Filosofía Unix:** Los componentes escritos deben ser pequeños, enfocados y reutilizables (como las herramientas Unix). Cada sección o "módulo" debe poder funcionar bien de forma aislada, siendo ensamblado por el lector/desarrollador.
*   **Zen Python:** Adoptar una prosa clara y elegante. Priorizar la legibilidad (`The Zen of Python` como guía metaforica). La sintaxis del lenguaje natural debe ser intuitiva, concisa y expresiva.

## III. Enfoques Avanzados de Modelado y Ejemplos

*   **Combinaciones y Permutaciones en el Diccionario de Tokens (Complejidad Combinatoria):** Al explicar sistemas o vocabulario técnico, tratarlo como un conjunto formal de tokens con reglas claras de combinación y permutación. La escritura debe ser lo suficientemente precisa para manejar la complejidad combinatoria sin caer en la sobrecarga informativa.
*   **Dependencia de Caminos:** Siempre trazar explícitamente el flujo de información y dependencia entre diferentes secciones o módulos conceptuales (el "camino" que sigue una idea).

## IV. Materiales y Recursos Adicionales para Estilo

*   **Zen Python / Filosofía Unix:** (Ver puntos II.2)
*   **South Park Theorfor But, Not Then:** Aplicar un rigor crítico y una capacidad de refutación constante, cuestionando las premisas asumidas sin perder el hilo narrativo.
*   **Demostraciones en Apéndice, Cuerpo Solo Afirmaciones (regla aplicada, no aspiracional):** El cuerpo —introducción hasta la sección de alcance/problemas abiertos— contiene únicamente enunciados: Definición, Observación, Proposición, Teorema, Lema, Corolario, con su enunciado completo y sin ambigüedad, pero **sin** el bloque "*Demostración.*". Cada enunciado cierra con un puntero de una línea al lugar exacto de la prueba, con este formato exacto: `*(Demostración: Apéndice X.n.)*` (o `*(Verificación: ...)*` / `*(Formalización: ...)*` cuando el argumento no es una demostración formal sino una comprobación directa). Toda la mecánica —cálculos, inducciones, cotas, construcciones de Lyapunov— vive en el apéndice de demostraciones dedicado de `manuscript/paper.md` (la letra exacta varía si el paper se reordena; ver el mapa de lectura en §6.3 del paper), organizado en el mismo orden en que los resultados aparecen en el cuerpo. Un apéndice que además introduce resultados propios (como una construcción algebraica nueva) puede llevar su demostración inline, ya que ahí el lector ya está en "modo prueba": la separación importa en el cuerpo, no dentro de un apéndice. Objetivo medible: si un lector se salta todos los apéndices, el cuerpo debe seguir siendo una lectura completa y correcta de *qué* es verdad, sólo sin el *por qué* formal.

## V. Las 5 W (Checklist Periodístico de Contexto)

Antes de dar por cerrada una sección narrativa (resumen, introducción, motivación), verificar que responde, en este orden, a las preguntas clásicas del periodismo — el orden importa porque cada respuesta depende de la anterior (no hay "por qué" sin saber antes "qué"):

*   **Qué (What):** Este proyecto define, formaliza y **cuantifica** una noción de libertad para sistemas dinámicos acoplados de dos jugadores, `libertad = (V·N)/C`, con dos niveles: conducta instantánea (atención, `softmax(QKᵀ/T)·V`) y libertad dinámica dentro del juego (`1 − γ`, generalizada a un espectro). El resultado central es un criterio exacto y demostrado de estabilidad para el "juego lento" en que cada jugador reescribe su propia regla (Teorema 1, `manuscript/paper.md` §4.5).
*   **Quién (Who):** Autoría del "Proyecto libertad" (repositorio `libertad`), desarrollado en colaboración entre el usuario (`ciegovolador`) y dos agentes de IA que comparten el mismo sustrato de archivos vía git — Claude Code (terminal/IDE) y Claude Science (web) — según establece `CLAUDE.md`.
*   **Cuándo (When):** Trabajo activo desde julio de 2026 (primeros commits: 2026-07-02); la versión del manuscrito referenciada en `manuscript/paper.md` está fechada el 9 de julio de 2026; el mapa conceptual (`MAPA_CONCEPTUAL.md`) se actualizó el 2026-07-09.
*   **Dónde (Where):** No hay una ubicación física relevante — es un proyecto de investigación teórica/matemática que vive enteramente en este repositorio git (`manuscript/` para el paper, `sources/` para los materiales intermedios, `analysis/` y `data/` para lo empírico, `artifacts/` para las salidas exportadas).
*   **Por qué (Why):** Porque el problema del acoplamiento lento entre dos jugadores que reescriben sus propias reglas estaba **abierto** (sin criterio de estabilidad exacto), y porque las nociones previas de "libertad" en el marco (`S/C`, atención, Lewin) carecían de una cuantificación única que las conectara — ver `NUCLEO.md` §0 para el origen conceptual y la motivación de unificar percepción (`|λ|`) y acción (`1−γ`) bajo una sola cantidad medible.
*   **Cómo (How) — opcional, sexta W:** Vía separación de escalas (aproximación estocástica a dos escalas, importada de Borkar): el iterado lento se estudia como una EDO de pseudo-gradiente, y la estabilidad local se decide por el signo de la parte real de los autovalores del Jacobiano del juego.

## VI. Ejemplos de "Crossover Groundbreakers"

*   **Citado no es lo mismo que leído:** Los papers más *citados* de la historia (p. ej. Lowry 1951, con más de 300.000 citas) rara vez son los más *leídos* o entendidos: son manuales de laboratorio o de métodos estadísticos, citados por obligación instrumental, no por ser lecturas memorables. El objetivo de esta guía es el otro tipo de éxito: el *crossover groundbreaker*, el trabajo que además de influir masivamente puede ser leído y comprendido por casi cualquiera.
*   **Watson & Crick (1953), "Molecular Structure of Nucleic Acids":** Introdujo la doble hélice del ADN en poco más de una página. En vez de abrumar con matemática densa o datos crudos, se apoya en un modelo físico visual y cierra con una frase memorable ("mic-drop") que sugiere directamente la implicación más importante del hallazgo.
*   **Turing (1950), "Computing Machinery and Intelligence":** Texto fundacional de la IA, planteado como una pregunta simple ("¿Pueden pensar las máquinas?"). Evita el manual de ingeniería denso a favor de una prosa conversacional y un experimento mental accesible —el "Imitation Game" (hoy Test de Turing)— para explicar conceptos computacionales abstractos a un lector no especializado.
*   **Vaswani et al. (2017), "Attention Is All You Need":** Introdujo la arquitectura Transformer, motor de los LLM modernos. Tiene un título memorable (poco común en ciencias de la computación) y, sobre todo, propone una arquitectura radicalmente simplificada: descarta sistemas legacy complejos y enredados a favor de un diseño modular fácil de escalar y extender por otros desarrolladores.
*   **Por qué funcionan — ganchos conceptuales, brevedad y reusabilidad:** Anclan ideas complejas a algo intuitivo (una escalera de doble hélice, un juego de imitación, una palabra pegadiza como "attention"); no ahogan al lector en jerga —plantean el problema, proponen la solución y se apartan—; y entregan una herramienta, modelo o marco que otros pueden tomar y aplicar de inmediato a su propio trabajo.
*   **Cómo replicar el estilo:** Tratar el borrador como un plano arquitectónico por capas —separar lo conceptual/estructural de lo técnico/metodológico, de modo que el lector vea la "planta" de la idea antes de que se le exija mirar el cableado—; que el abstract y la introducción no solo resuman sino que vendan la visión, indicando en lenguaje llano qué está roto y cómo se arregla; y empaquetar el resultado (flujo de trabajo, filosofía o código) de forma modular y "plug-and-play", de manera que el lector pueda extraerlo y aplicarlo directamente a su propio proyecto.

## VII. Protocolo de Doble Audiencia (Máximo Rigor + Máxima Accesibilidad)

El objetivo declarado (§VI) de escribir un *crossover groundbreaker* choca en la práctica
con la exigencia de rigor tipo *Nature*/*Science*: notación pesada, definiciones formales y
demostraciones no se pueden simplemente "escribir más simple" sin perder precisión. La
resolución **no es diluir el cuerpo riguroso**, sino **separar en capas independientes** que
un mismo lector puede o no atravesar —igual que el §III del Apéndice ya separa enunciado
(cuerpo) de demostración (apéndice); esta es la misma idea aplicada un nivel más arriba, a
la audiencia en vez de a la prueba.

*   **Regla de capas, no de dilución:** Cada nivel de rigor vive en su propia capa textual, nunca mezclado en el mismo párrafo. El cuerpo riguroso (definiciones, notación, teoremas) **no se reescribe** para simplificarlo — se le antepone una capa de acceso, igual que el apéndice de demostraciones contiene lo que el cuerpo sólo referencia.
*   **Capa 0 — apertura accesible (obligatoria, tejida en el Resumen, no una sección aparte):** El Resumen técnico abre con 2-4 frases sin fórmulas ni jerga sin explicar, en prosa llana, antes de que aparezca el primer símbolo — no como una segunda sección rotulada "Resumen accesible" con las 5 W (§V) explícitas, sino como el punto de entrada natural del mismo párrafo. Las 5 W se responden **implícitas** en esa apertura y en el resto del Resumen (qué se cuantifica, por qué importaba que estuviera abierto), nunca como una lista rotulada Qué/Quién/Dónde/Cuándo/Por qué. Es el equivalente al *significance statement* de PNAS o al *lay summary* de *Nature*, fusionado con el resumen técnico en vez de duplicado junto a él. Prueba de aceptación: si un lector de bachillerato lee sólo esas primeras frases, entiende *qué se afirma* y *por qué importa*, aunque no pueda verificar *cómo* — y no hay una segunda sección que repita esa misma promesa con otras palabras.
*   **Capa 1 — Ancla intuitiva por sección mayor:** Cada sección `##` que introduce un objeto formal nuevo (una Definición, un Teorema) abre con **una o dos frases de anclaje** en prosa, sin símbolos, antes de la notación — al estilo del "Imitation Game" de Turing (§VI): una analogía o pregunta concreta que el lector no técnico puede sostener en la cabeza mientras cruza el bloque formal que sigue. No sustituye a la definición formal; la antecede.
*   **Capa 2 — Cuerpo riguroso (intacto):** Definiciones, notación, enunciados de Proposición/Teorema y su empaquetado lógico se mantienen exactamente al nivel de rigor que exigiría una revista como *Nature* o *Science*: sin recortes, sin "para simplificar". Esta capa es la que ya rige el resto de la guía (§I–§IV).
*   **Capa 3 — Demostraciones (ya resuelto, §IV):** Vive en el apéndice de demostraciones dedicado; no cambia con este protocolo.
*   **Glosario de notación de una pasada:** Todo símbolo nuevo se explica en su primer uso con una glosa entre paréntesis en español llano (p. ej. "$\gamma$ (cuánto responde el entorno a mi esfuerzo)"), además de figurar en la tabla canónica de símbolos (Apéndice A / `NUCLEO.md`). Esto cuesta una frase y evita que la Capa 2 excluya al lector que sí quiere intentar seguir la notación sin ser especialista.
*   **Prueba de coherencia (aplicar en cada auditoría):** (a) ¿Existe Capa 0 y pasa la prueba de aceptación de secundaria? (b) ¿Cada sección mayor tiene su ancla de Capa 1 antes del primer símbolo? (c) ¿La Capa 2 no fue recortada para "ayudar" al lector no técnico (el rigor se protege ahí, no se sacrifica)? (d) ¿Todo símbolo nuevo tiene su glosa en la primera aparición? Si una capa falta, se agrega esa capa — nunca se reescribe otra capa para compensar.

## VIII. El Sesgo del Autor (No Hables Contigo Mismo)

<!-- Nota para el usuario: esta sección se agrega después de tres rondas de auditoría en
     manuscript/paper.md donde encontré instancias reales de cada patrón de abajo — no es
     una regla preventiva especulativa, es la destilación de bugs ya cazados. La lista de
     "detectores" (greps) es literalmente lo que usé para encontrarlos; podés correrlos
     directo si querés re-auditar en el futuro sin pedírmelo. -->

Un documento escrito incrementalmente, sesión por sesión, con notas de trabajo (`sources/`,
`NUCLEO.md`, auditorías, planes) conviviendo en el mismo repositorio que el texto final,
tiende a un bug específico: el texto final termina citando o comentando su propio proceso
de escritura, como si el lector hubiera estado presente en las sesiones de edición. Un
lector real —de un PDF, de un libro impreso— nunca vio esas sesiones, nunca tuvo acceso a
esas notas, y no tiene con qué resolver la referencia. El documento debe leerse como si se
hubiera escrito de una sola vez, por alguien que ya sabía adónde iba.

*   **Sin citas a archivos internos de trabajo.** Nunca citar, en el texto final, un archivo que el lector del documento terminado no puede abrir: notas de sesión, auditorías, planes, `sources/*.md`, `NUCLEO.md`, `STYLE_GUIDE.md` (este mismo archivo), `reviews/MATH_AUDIT.md`, `reviews/MANUSCRIPT_REVIEW.md`, o cualquier `.md`/`.py`/`.sh` del repositorio de desarrollo. Si el contenido citado es sustantivo y falta en el documento, **se incorpora** (nueva sección/apéndice, o se resume inline); si es prescindible, se borra la cita entera, no se deja el nombre del archivo. Detector: `grep -n '\.md\|`sources/\|`NUCLEO\|`analysis/\|`coq/' <documento>` — cualquier resultado fuera de un "Material suplementario" declarado al final es sospechoso.
*   **Sin numeración fantasma.** Nunca referenciar una sección, ítem o número que existió en una versión anterior del documento pero ya no existe en la actual ("§2.3 original", "la antigua Proposición 1", "el ítem que era X"). Si el lector busca esa sección y no la encuentra, el documento parece roto aunque esté completo. Si renombrar/renumerar dejó una nota de compatibilidad tipo "esto se llamaba X, ahora es Y", esa nota se borra en cuanto ya no queda ningún rastro de X en el documento — no tiene destinatario. Detector: buscar "original", "antigu[ao]", "ahora es", "ya no es" cerca de un número de sección o de resultado.
*   **Sin narrar el proceso de edición.** Nunca describir, en el texto final, qué se movió, qué se reescribió, qué "se queda aquí en el lugar que ya tenía", o "en el sitio donde antes iba" algo. Esas frases hablan del archivo, no del tema. La convención editorial (p. ej. "el cuerpo afirma, el apéndice prueba") se explica en presente, como una regla del documento tal como es — nunca como el resultado de una reorganización que el lector debería reconstruir. Detector: "reubicad", "se movió", "reescrito/a", "en el lugar que ya tenía", "donde antes iba", "versión anterior/previa del documento".
*   **Sin comparar con un borrador fantasma.** Nunca escribir como si el lector ya hubiera leído una versión previa del mismo párrafo ("hasta aquí, cierto y trivial", "el contenido nuevo está en...", "esto ya señalaba que..."). Si una idea es simple, se afirma como simple, sin el "hasta aquí" que presupone una comparación que el lector nunca vio. Detector: "hasta aquí", "el contenido nuevo", "ya señalaba", "como ya se dijo antes" — cualquiera de estos exige leer el párrafo completo para confirmar si describe matemática (válido) o versiones del texto (bug).
*   **Sin metadatos de sesión.** Nunca dejar fechas de revisión, nombres de modelo/agente ("revisión fable", "referee 2026-07-07", "Claude Code"), ni checkpoints de auditoría dentro del texto final — esos viven en el control de versiones (`git log`), no en el documento. Detector: `grep -niE '2026-[0-9]{2}-[0-9]{2}|revisión (fable|opus)|referee|checkpoint|claude|sonnet|opus\b'`.
*   **Prueba de coherencia (aplicar en cada auditoría, además de la de §VII):** leer el documento como si fuera la primera y única versión que existió alguna vez. Cualquier frase que sólo tiene sentido sabiendo que hubo una versión anterior —una cita a un archivo de notas, un número de sección que ya no está, una comparación "antes/ahora" del propio texto— se reescribe o se borra. Ninguna nota de proceso sobrevive a la sesión en la que se volvió irrelevante.

## IX. Una Advertencia, No Un Peldaño (Contra el Sprawl de Cautelas)

<!-- Nota para el usuario: esta sección se agrega después de una auditoría de
     manuscript/paper.md que encontró ~135 marcadores de cautela/desambiguación en
     ~3200 líneas (~1 cada 24 líneas), incluyendo un enunciado de teorema
     interrumpido a mitad de camino por una desambiguación de símbolos que Apéndice A
     ya resuelve. No es una regla preventiva especulativa: es la destilación de ese
     bug, encontrado y corregido una vez, para que no vuelva a acumularse. -->

Un documento editado incrementalmente, sesión por sesión, acumula cautelas del mismo
modo que acumula contenido: cada sesión que encuentra una posible confusión de
símbolos o una duda legítima le agrega una nota en el sitio donde la encontró, sin
revisar si esa nota ya existe en otro lado. El resultado, sesión tras sesión, es un
documento que suena más inseguro de sí mismo de lo que su matemática lo es —el lector
tropieza con la misma advertencia varias veces en vez de leerla una sola vez donde
corresponde.

*   **Un símbolo, una nota, un lugar.** Cuando dos objetos del paper comparten letra o forma (`S` vs `S_J` vs `S/C`; `F` combustible vs Apéndice F; `H` entropía vs Apéndice H; `λ'` vs `λ`), la desambiguación se escribe **una sola vez**, en la tabla de símbolos (Apéndice A en `manuscript/paper.md`), no en cada sitio de uso. El cuerpo y los demás apéndices usan el símbolo sin comentario, salvo que el *lugar mismo* introduzca la colisión por primera vez —ahí sí, una nota breve con puntero a Apéndice A, no una repetición del argumento completo. Detector: `grep -c "≠\|Nota:\|no es un\|no es una\|no confundir" <archivo>` — más de ~2 cada 100 líneas es sospechoso; localizar duplicados con `grep -n` y verificar si Apéndice A ya cubre el mismo par de símbolos.
*   **La demostración no es el lugar del descargo.** Un enunciado (Definición, Proposición, Teorema) se interrumpe sólo con lo que hace falta para que sea verdadero y completo — nunca con una nota de por qué un símbolo no es otro símbolo. Si la colisión es real y nueva, va en una frase aparte, después del enunciado, no dentro de él. Detector: leer cada bloque `> **Proposición/Teorema/Definición...**` de punta a punta; si un paréntesis o nota interrumpe el enunciado matemático antes de que termine, es candidato a mover.
*   **Una posición se justifica una vez, no se repite por sección.** Cuando el documento tiene un orden declarado (p. ej. el orden de los apéndices), la justificación va en el lugar que ya existe para eso (el mapa de lectura) con una cláusula breve por elemento — no se repite la razón en cada apéndice individual ("esto va acá porque..."). Detector: `grep -n "no hace falta para\|opcional\|profundidad opcional"` fuera del mapa de lectura declarado — si la misma justificación de orden aparece en más de un lugar, consolidar.
*   **El lector no necesita saber que hubo una duda.** Frases del tipo "no es un mecanismo nuevo", "salvo isomorfismo", "nada de esto es una capa nueva" están bien **una vez**, al principio de la sección que lo declara — repetirlas en cada subsección subsiguiente de la misma sección es ruido, no rigor. Detector: dentro de un mismo `## Apéndice X` o `## N.`, contar repeticiones casi-literales de la misma frase declarativa; más de una es sospechoso.

---

## X. Cerrar la Causa, No Sólo Nombrarla (Contra el Aviso como Sustituto del Arreglo)

<!-- Nota para el usuario: esta sección se agrega después de la revisión de coherencia
     de 2026-07-28, que marcó (H1) —la estabilidad global de la capa rápida, no
     verificada para la atención softmax real— como el riesgo estructural más grave del
     paper. El arreglo rápido disponible era un aviso de alcance al inicio de §4.5
     ("el Teorema 1 no cubre todavía este caso"); el usuario frenó esa edición
     específicamente para trabajar en cerrar (H1) en su lugar. No es una regla
     preventiva especulativa: es la distinción que ese momento dejó clara entre
     *nombrar* un hueco y *cerrarlo*. -->

Cuando una auditoría, una revisión externa o el propio proceso de integración de
fuentes encuentra un hueco real —una hipótesis no verificada, una prueba que falta, una
condición como (H1) sin cerrar—, hay dos movimientos posibles: escribir un aviso que lo
declara, o trabajar la causa hasta cerrarlo. El primero es más rápido y a veces es lo
correcto (cuando cerrarlo de verdad está fuera del alcance de la sesión), pero no es el
movimiento por defecto — es la salida de emergencia, no la primera opción.

*   **Proponer el arreglo de la causa antes que el aviso.** Ante un hueco real, la
    primera propuesta es cómo cerrarlo (una demostración, una instancia que sí lo
    satisface, una generalización) — el aviso de alcance ("esto no cubre todavía el
    caso X") se ofrece como *fallback*, explícitamente marcado como tal, no como la
    solución. Si cerrar la causa excede la sesión actual, decirlo y preguntar, no
    aplicar el aviso en silencio.
*   **Un aviso que reemplaza un arreglo posible es deuda, no rigor.** La honestidad
    epistémica de este proyecto (`⊢/~/≈/∅`) es una virtud cuando documenta un límite
    genuino — no cuando documenta pereza. Antes de escribir "queda abierto" o "no se
    prueba aquí", verificar que de verdad no hay un camino razonable para cerrarlo en
    esta pasada; si lo hay, tomarlo.
*   **Esto aplica más allá de la prosa del paper.** Un `Admitted` en Coq, un hallazgo de
    review sin resolver, una hipótesis (H1)–(H4) sin verificar: la misma disciplina —
    intentar la causa antes que la nota— rige para matemática, no sólo para texto.

Detector: no es un patrón de grep limpio (esto es una decisión de proceso, no una
frase repetida) — pero `grep -n "queda abierto\|no se prueba aquí\|sigue sin resolver\|conjetura de trabajo\|Aviso crítico"` da los candidatos a revisar a mano: para cada uno, preguntar si alguien intentó cerrarlo antes de escribir el aviso, o si el aviso fue la primera y única jugada.

---

## XI. Nombre en Español Llano, No Sólo Símbolo (Contra las Siglas Huérfanas)

<!-- Nota para el usuario: esta sección se agrega después de una revisión de
     manuscript/paper.md que encontró tres instancias reales: (H2), (H3), (H4)
     usadas 47 veces combinadas sin que ninguna recibiera nunca un nombre en
     español llano (a diferencia de (H1), que sí lo tiene: "el umbral
     rápido-lento"); RR1/RR2 (Proposición 18, agregada esa misma sesión)
     introducidas sin decir nunca qué abrevian las letras; TTT (Apéndice
     H.12, también de esa sesión) usada sin desplegar "test-time training"
     en ningún lugar del documento. No es una regla preventiva especulativa:
     es la destilación de esos tres casos, encontrados y corregidos una vez,
     para que no vuelvan a acumularse — dos de los tres eran del propio autor
     de esta nota, en la sesión anterior. -->

Un documento con muchas hipótesis, regímenes o abreviaturas numeradas (H1–H4, RR1/RR2,
siglas del inglés técnico) acumula, sesión tras sesión, códigos que quien escribió el
párrafo entiende perfectamente —los usó ayer— pero que un lector nuevo no puede
reconstruir sin volver atrás. El síntoma no es "el símbolo existe" (símbolos matemáticos
como $S_J$, $J_{PP}$, $\gamma$ ya tienen su lugar en el Apéndice A) — es "el símbolo se
usa muchas veces sin que, en **ningún** punto del documento, aparezca junto a una glosa
breve en español llano que un lector pueda memorizar".

*   **Toda hipótesis, régimen o sigla que se repita más de una vez recibe, en su primera
    aparición, un nombre corto en español llano** —no una definición matemática completa
    (eso ya lo exige la Capa 0/§VII), sino algo memorable que sobreviva sin que el lector
    vuelva atrás—. Ejemplo del bug ya corregido: `(H2)` pasó de aparecer sin nombre a
    `**(H2) Lipschitz global de $h,g$**` en su primera aparición (Hecho 5); igual para
    (H3)/(H4); `RR1`/`RR2` pasaron a decir explícitamente "abreviatura de la Reina Roja
    escalar / de reglas"; `TTT` pasó a desplegar "*test-time training* (TTT: reentrenar
    el modelo con cada entrada, en el momento de usarlo)".
*   **Reusar el nombre ya acuñado en otro lugar del documento, no inventar uno nuevo.** Si
    una tabla o sección posterior ya tiene una descripción corta de la hipótesis (p. ej.
    la tabla de §4.5.10 ya decía "Pasos decrecientes" para (H3)), esa es la que va en la
    primera aparición — no una paráfrasis nueva que obligue al lector a notar que son la
    misma cosa.
*   **Una sigla del inglés técnico (TTT, GAN, SGA, RSI...) siempre se despliega en su
    primera aparición en el cuerpo**, aun si también vive en el glosario de términos
    externos (Apéndice I) — el glosario es de consulta, no lectura lineal (nota del propio
    Apéndice A), así que no sustituye al despliegue local.
*   **No hace falta nombrar símbolos matemáticos puros** ($\gamma$, $J$, $S_J$,
    $\Lambda$...) que ya tienen su entrada en el Apéndice A — esta regla es sobre códigos
    **conceptuales** (hipótesis, regímenes, abreviaturas), no sobre notación.
*   **Una fila de tabla que ya trae un nombre corto en su propia columna no es un caso
    huérfano** (p. ej. F1–F8 en la tabla de §6.2, cada una con su nombre en la misma
    celda) — el detector de abajo produce falsos positivos ahí; verificar a mano antes de
    "arreglar" algo que ya está bien.

Detector: `grep -oE '\([A-Z]{1,3}[0-9]\)|\b[A-Z]{2,5}[0-9]?\b' <documento> | sort | uniq
-c | sort -rn` — cualquier código usado 3 o más veces es candidato; leer su primera
aparición y verificar si trae una glosa en español llano o sólo la definición
matemática/import formal sin nombre.

---
***Instrucción para la IA:*** *Al redactar contenido basado en estos principios, prioriza siempre la claridad (KISS), la modularidad (SRP/Unix) y el rigor estructural (SOLID). Nunca asumas conocimiento previo del lector.*