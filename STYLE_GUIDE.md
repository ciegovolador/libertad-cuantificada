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

*   **Qué (What):** Este proyecto define, formaliza y **cuantifica** una noción de libertad para sistemas dinámicos acoplados de dos jugadores, `libertad = (V·N)/C`, con dos niveles: conducta instantánea (atención, `softmax(QKᵀ/T)·V`) y libertad dinámica dentro del juego (`1 − γ`, generalizada a un espectro). Cuando además cada jugador reescribe su propia regla aparece un "juego lento" con un criterio local de estabilidad (Teorema 1, `manuscript/paper.md` §4.5), condicional a la estabilidad rápida local; su instancia exacta en reglas de autómatas celulares es el otro hilo del título.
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
*   **Cómo replicar el estilo:** Tratar el borrador como un plano arquitectónico por capas —separar lo conceptual/estructural de lo técnico/metodológico, de modo que el lector vea la "planta" de la idea antes de que se le exija mirar el cableado—; que el abstract y la introducción no solo resuman sino que digan la visión (§XXIV: describir, no convencer), indicando en lenguaje llano qué está roto y cómo se arregla; y empaquetar el resultado (flujo de trabajo, filosofía o código) de forma modular y "plug-and-play", de manera que el lector pueda extraerlo y aplicarlo directamente a su propio proyecto.

## VII. Protocolo de Doble Audiencia (Máximo Rigor + Máxima Accesibilidad)

El objetivo declarado (§VI) de escribir un *crossover groundbreaker* choca en la práctica
con la exigencia de rigor tipo *Nature*/*Science*: notación pesada, definiciones formales y
demostraciones no se pueden simplemente "escribir más simple" sin perder precisión. La
resolución **no es diluir el cuerpo riguroso**, sino **separar en capas independientes** que
un mismo lector puede o no atravesar —igual que el §III del Apéndice ya separa enunciado
(cuerpo) de demostración (apéndice); esta es la misma idea aplicada un nivel más arriba, a
la audiencia en vez de a la prueba.

*   **Regla de niveles, no de dilución** (niveles de lectura dentro de un texto; las capas de la obra son las de §XXV): Cada nivel de rigor vive en su propia capa textual, nunca mezclado en el mismo párrafo. El cuerpo riguroso (definiciones, notación, teoremas) **no se reescribe** para simplificarlo — se le antepone una capa de acceso, igual que el apéndice de demostraciones contiene lo que el cuerpo sólo referencia.
*   **Nivel 0 — apertura accesible (obligatoria, tejida en el Resumen, no una sección aparte):** El Resumen técnico abre con 2-4 frases sin fórmulas ni jerga sin explicar, en prosa llana, antes de que aparezca el primer símbolo — no como una segunda sección rotulada "Resumen accesible" con las 5 W (§V) explícitas, sino como el punto de entrada natural del mismo párrafo. Las 5 W se responden **implícitas** en esa apertura y en el resto del Resumen (qué se cuantifica, por qué importaba que estuviera abierto), nunca como una lista rotulada Qué/Quién/Dónde/Cuándo/Por qué. Es el equivalente al *significance statement* de PNAS o al *lay summary* de *Nature*, fusionado con el resumen técnico en vez de duplicado junto a él. Prueba de aceptación: si un lector de bachillerato lee sólo esas primeras frases, entiende *qué se afirma* y *por qué importa*, aunque no pueda verificar *cómo* — y no hay una segunda sección que repita esa misma promesa con otras palabras.
*   **Nivel 1 — Ancla intuitiva por sección mayor:** Cada sección `##` que introduce un objeto formal nuevo (una Definición, un Teorema) abre con **una o dos frases de anclaje** en prosa, sin símbolos, antes de la notación — al estilo del "Imitation Game" de Turing (§VI): una analogía o pregunta concreta que el lector no técnico puede sostener en la cabeza mientras cruza el bloque formal que sigue. No sustituye a la definición formal; la antecede.
*   **Nivel 2 — Cuerpo riguroso (intacto):** Definiciones, notación, enunciados de Proposición/Teorema y su empaquetado lógico se mantienen exactamente al nivel de rigor que exigiría una revista como *Nature* o *Science*: sin recortes, sin "para simplificar". Esta capa es la que ya rige el resto de la guía (§I–§IV).
*   **Nivel 3 — Demostraciones (ya resuelto, §IV):** Vive en el apéndice de demostraciones dedicado; no cambia con este protocolo.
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
*   **Sin narrar el proceso de edición.** Nunca describir, en el texto final, qué se movió, qué se reescribió, qué "se queda aquí en el lugar que ya tenía", o "en el sitio donde antes iba" algo. Esas frases hablan del archivo, no del tema. La convención editorial (p. ej. "el cuerpo afirma, el apéndice prueba") se explica en presente, como una regla del documento tal como es — nunca como el resultado de una reorganización que el lector debería reconstruir. Detector: "reubicad", "se movió", "reescrito/a", "en el lugar que ya tenía", "donde antes iba", "versión anterior/previa del documento". Vale también para los volúmenes, que son texto terminado: uno anunciaba el siguiente con «Se escribe cuando su resultado central esté demostrado entero». Se dice el hecho («una parte de su resultado central todavía no está demostrada»), no el plan de escritura. Guarda: `self_references` en `tests/test_paper_readability.py`, sobre el paper y cada volumen (2026-11-07).
*   **Sin comparar con un borrador fantasma.** Nunca escribir como si el lector ya hubiera leído una versión previa del mismo párrafo ("hasta aquí, cierto y trivial", "el contenido nuevo está en...", "esto ya señalaba que..."). Si una idea es simple, se afirma como simple, sin el "hasta aquí" que presupone una comparación que el lector nunca vio. Detector: "hasta aquí", "el contenido nuevo", "ya señalaba", "como ya se dijo antes" — cualquiera de estos exige leer el párrafo completo para confirmar si describe matemática (válido) o versiones del texto (bug).
*   **Sin metadatos de sesión.** Nunca dejar fechas de revisión, nombres de modelo/agente ("revisión fable", "referee 2026-07-07", "Claude Code"), ni checkpoints de auditoría dentro del texto final — esos viven en el control de versiones (`git log`), no en el documento. Detector: `grep -niE '2026-[0-9]{2}-[0-9]{2}|revisión (fable|opus)|referee|checkpoint|claude|sonnet|opus\b'`.
*   **Regla del diagnóstico: si el arreglo necesita una nota que lo explique, el arreglo
    está mal.** Es la señal más fiable de que se está tapando un síntoma en vez de
    resolver la causa, y se detectó tres veces en una sola sesión (2026-09-02), siempre
    con la misma forma: una nota que justifica una decisión editorial reciente. Los tres
    casos, con su arreglo correcto:
    - *Nota que explica una notación* («$\mathcal A$ no es el $A$ antisimétrico») $\Rightarrow$
      la notación es mala. Elegir nombres que no puedan confundirse —aquí, la propia
      convención de subíndices del paper: $A_{\text{fast}}$, no $\mathcal A$— y borrar la nota.
    - *Nota que explica por qué una demostración anterior no servía* («no vale invocar
      Clairaut acá porque…») $\Rightarrow$ o el enunciado es falso y se borra, o es
      condicional y se enuncia condicional; en ningún caso se discute con el borrador
      anterior dentro del texto final.
    - *Nota que explica la numeración* $\Rightarrow$ renumerar, salvo que el número sea un
      identificador estable (§XIII), y ahí la nota declara una clave, no narra una
      historia.
    En los tres casos el arreglo correcto **acorta** el texto. Si una corrección lo
    alarga con prosa sobre la corrección misma, revisarla.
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

## IX-bis. El Alcance Se Declara, el Mérito No Se Juzga (Contra la Auto-Demolición)

<!-- Nota para el usuario: esta sección se agrega el 2026-09-24, después de una revisión
     independiente que encontró trece sitios donde el paper argumenta contra su propia
     importancia. §IX ya prohibía que el documento "suene más inseguro de sí mismo de lo que
     su matemática lo es", pero acotaba la regla a SÍMBOLOS y CAUTELAS. El registro que
     faltaba es el del MÉRITO, y es donde más daño hace: cinco de los seis sitios peores
     estaban en §6.1, la sección de contribuciones. -->

§IX cubre la cautela que se repite. Esta cubre la cautela que se **generaliza**: el
documento enuncia un límite de alcance correcto sobre **un** resultado y después agrega una
segunda oración que convierte ese límite en un **veredicto sobre el valor de todo el
trabajo**. Lo primero es un hecho; lo segundo es una opinión que el ledger refuta.

*   **La regla, en una línea.** **Conservar toda oración que nombre lo que NO está probado;
    borrar toda oración que CALIFIQUE lo que sí lo está.** "Mecanizado sólo para $n=2$" se
    queda. "Elemental", "no es un teorema profundo", "análisis de primer curso", "modesta",
    "maquinaria técnica", "a su peso real" se van: ninguna es una afirmación sobre el
    contenido, todas son una nota de calificación que el autor no tiene por qué poner.
*   **La sección de contribuciones enuncia, no gradúa.** Un ítem de §6.1 dice qué se hizo y
    con qué estatus (⊢/◐/∅). El lector gradúa. Un paréntesis que funde las dos cosas
    —"(elementales, demostradas)"— hay que partirlo: el estatus se queda, el juicio de
    dificultad se va.
*   **Antes de escribir una concesión, mirar el ledger.** Tres de las concesiones
    encontradas eran **falsas** contra §6.4: el resumen llamaba "aproximación estocástica
    importada" a un puente que el propio Apéndice K.12 declara *autocontenido* y que elimina
    una constante que la ruta clásica ni siquiera puede enunciar. Una concesión no
    verificada es un error, no humildad.
*   **No regalar autoría.** Si un resultado coincide con uno de la literatura *como está
    enunciado* pero la versión propia es más fuerte (cuantitativa donde la otra es
    existencial, general donde la otra es una instancia), la atribución va **con el delta en
    la misma oración**. Detector: `grep -n "no como resultados propios\|no como resultados
    nuevos\|no es de este trabajo"` y contrastar cada golpe con la fila de §6.4.
*   **Detector de registro.** `grep -cniE "elemental|trivial|modesta|no es un teorema|primer
    curso|maquinaria (técnica|de soporte)|a su peso real|sin inflar"` — y **leer cada golpe
    a mano antes de contarlo**: en la pasada que originó esta sección, 24 de 30 apariciones
    de "elemental" eran el término técnico legítimo (autómata celular elemental, función
    simétrica elemental, álgebra elemental). Un número correcto con una lectura falsa es el
    modo de fallo de §XII.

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
    epistémica de este proyecto (`✓/~/≈/∅`, y `⊢/◐/∅` para la mecanización) es una virtud cuando documenta un límite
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
    vuelva atrás—. **Nota de mantenimiento (2026-09-19).** Los rótulos `(H1)`–`(H4)` se retiraron del proyecto y se reemplazaron por sus nombres en prosa. Las apariciones **en esta sección** sobreviven a propósito: la regla es *sobre* rótulos pelados, así que reescribirlas destruye el ejemplo y deja la regla circular («…ya decía Pasos decrecientes para los pasos decrecientes»). No renombrar acá. Misma exención que `reviews/`.

Ejemplo del bug ya corregido: `(H2)` pasó de aparecer sin nombre a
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
*   **Mecanizada (2026-10-13).** `tests/test_acronyms_spelled_out.py` exige que toda sigla del
    cuerpo del paper esté registrada con su forma desplegada y que ésta aparezca junto a su
    primer uso; una sigla nueva sin registrar llega como test rojo. Hacía falta: con la regla
    sólo escrita se habían vuelto a juntar quince siglas huérfanas (EMA usada en §1.1 y
    desplegada recién en §2.2; MLP, KL, LTF, KKL, QK/OV, nunca).
*   **Desplegar una vez no alcanza: las siglas propias se escriben siempre (2026-10-13).** La
    regla de arriba dejaba pasar "EDO" desplegada una sola vez y usada 73 veces sueltas, hasta
    6.800 líneas después; EMA 46, LQ 21, AC 34. Un lector que encuentra "LQ" tres mil líneas
    más abajo no la recupera. Ahora: una sigla se queda sólo si es **el nombre que el lector
    buscaría en la literatura citada** (GAN, BERT, SGA, LOLA, DPO, MLP, KL, SPRT, la USP de
    Weinberger y Shayevitz…), desplegada en su primer uso; las abreviaturas que acuñó el
    proyecto o que abrevian matemática general (ecuación diferencial, copia lenta / media
    móvil, lineal-cuadrático, autómata, Reina Roja escalar/rotacional, teorema del valor
    medio…) se escriben con palabras **cada vez**. Mecanizada en el mismo test
    (`WRITTEN_OUT`): una abreviatura propia que vuelve llega roja, con la palabra que la
    reemplaza. Vale también para el texto que ven los lectores del sitio (laboratorios,
    mapa conceptual).
*   **Los rótulos internos que se usan como sustantivos, igual.** "K.4" o "Hecho 5" en el
    cuerpo obligan a ir a buscar qué son: en el cuerpo, un código de apéndice lleva
    "Apéndice" delante, y un resultado importado se glosa en su primer uso ("Hecho 5: el
    teorema de aproximación a dos escalas de Borkar"). Los términos propios del marco
    (estabilidad rápida, rama saciada, hoja conservada…) tienen su fila en el Apéndice A.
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

## XII. Ejecutar una Auditoría No Es Aplicarla a Ciegas (Y Revisarla No Es Deshacerla)

<!-- Nota para el usuario: esta sección se agrega el 2026-07-30, después de una pasada
     de auditoría (encontrar duplicación de "Aviso de homónimo" §IX, narración de Coq
     inline §VIII, colisión N/región-count) cuya EJECUCIÓN mecánica —reemplazos de texto
     aplicados sin releer cada oración completa— dejó fragmentos gramaticalmente rotos
     (un "Segundo:" sin su "Primero:", una oración con paréntesis sin cerrar, un
     renombre de símbolo propagado a la caja principal de un teorema pero no a media
     docena de apéndices que lo citan). Un reviewer posterior encontró esos fragmentos
     rotos y, en vez de arreglar la gramática, **restauró el contenido verboso que la
     auditoría había borrado a propósito** — deshaciendo una decisión correcta (§VIII,
     §IX) por confundir "esto se ve roto" con "esto se borró de más". No es una regla
     preventiva especulativa: es la distinción que esta sesión tuvo que aprender dos
     veces, primero al ejecutar, después al revisar la ejecución. -->

*   **Un reemplazo de texto no es una oración terminada.** Borrar o comprimir una frase
    dentro de un párrafo más largo (un "Aviso de homónimo", una nota de verificación)
    exige releer la oración **completa**, no sólo confirmar que el patrón buscado ya no
    aparece. Los síntomas de un reemplazo mal cortado: un conector ("Segundo:", "por lo
    tanto", "esto es") sin su contraparte ("Primero:") en el mismo párrafo; un paréntesis
    o cursiva `*(...)*` que abre pero no cierra, o que cierra sin haber abierto; una
    cláusula que terminaba una oración y ahora cuelga sin verbo tras el punto de corte.
    Detector: tras cualquier pasada de reemplazos, releer cada párrafo tocado de punta a
    punta — no sólo el `diff` de la línea cambiada — y contar paréntesis/cursivas
    abiertas vs. cerradas en el rango tocado.
*   **Antes de "restaurar" contenido borrado, verificar si el borrado era correcto.**
    Si una auditoría o pasada de edición borró contenido y el resultado quedó roto, hay
    dos causas posibles y son opuestas: (a) el borrado estaba mal y hay que deshacerlo,
    o (b) el borrado estaba bien (aplicando §VIII o §IX) pero se ejecutó sin cuidar la
    gramática del corte. Confundir (b) con (a) deshace una decisión de estilo correcta.
    Antes de traer de vuelta una frase completa, comprobar contra §VIII/§IX si esa frase
    tenía razón de sobrar en primer lugar (¿ya está esa información en Apéndice A? ¿es
    una cita a un archivo interno, aunque no nombre el archivo?) — si sí, el arreglo
    correcto es **completar el puntero breve**, no revivir el párrafo largo.
*   **Narrar la cobertura interna de Coq (qué incisos, qué falta, "compila sin
    `Admitted` para X pero no Y") es una cita a un archivo interno aunque no se nombre el
    archivo** — viola §VIII igual que citar `coq/theories/Archivo.v` por su nombre. La
    cobertura de verificación mecánica tiene un solo lugar en el documento final (el
    Apéndice O: su cobertura en O.1, la tabla ⊢/◐/∅ en O.2; fue §6.4 hasta el 2026-11-07) — el
    mismo principio de "un símbolo, una nota, un lugar" de §IX, generalizado a estatus de
    verificación. Un enunciado en el cuerpo señala esa tabla con `*(Verificación mecánica:
    Apéndice O.)*`, sin narrar el desglose ahí mismo.
*   **Un renombre de símbolo se propaga a todo el documento o no se hace.** Renombrar un
    símbolo colisionante (p. ej. por §IX) sólo en el enunciado principal de un Teorema o
    Proposición, dejando el nombre viejo en los apéndices de demostración que lo citan,
    es peor que no renombrar: ahora el documento tiene **dos** nombres para el mismo
    objeto, repartidos según la sección, en vez de uno colisionante pero consistente.
    Detector: tras cualquier renombre, `grep -c` del símbolo viejo en **todo** el
    documento debe dar cero — no sólo cero en la sección donde se hizo el cambio.

## XIII. Insertar Donde Conviene Hoy Rompe la Lectura de Mañana (Contra la Numeración por Conveniencia)

<!-- Nota para el usuario: esta sección se agrega el 2026-07-30, tras una auditoría de
     consolidación (`reviews/consolidation-audit-2026-07-30.md`) que encontró que el
     propio texto tiene que **disculparse por su numeración** ("los enunciados se
     numeran por contador global... no por orden de aparición", §4.5) y que esa misma
     costumbre de insertar-donde-convenga produjo un caso concreto de dependencia hacia
     adelante: el cuerpo usa "Proposición 12(i)" en §4.5.8 —para afirmar que $A$ no es
     identificable— 1900 líneas antes de que la Proposición 12 se enuncie o pruebe en
     el Apéndice L. Un lector de punta a punta llega a esa cita sin la menor idea de qué
     es la Proposición 12. No es un caso aislado: la familia de sufijos `1bis`/`1ter`/
     `3bis`/`7bis` y entradas de Apéndice G fuera de secuencia (`G.3bis` entre `G.4` y
     `G.5`) son el mismo síntoma, repetido cada vez que un resultado nuevo se insertó
     donde era cómodo escribirlo, no donde el lector lo necesitaba. -->

*   **Un resultado nuevo no se numera "donde convenga hoy" — se coloca donde el lector
    lo necesita, o se le da una cita autocontenida donde se lo usa.** Antes de agregar
    una Proposición/Observación/Lema nueva a un apéndice porque es más fácil escribirlo
    ahí, preguntar: **¿el cuerpo (§1–§7) va a citar este resultado antes de que el
    lector llegue a ese apéndice?** Si la respuesta es sí, el resultado necesita, en el
    punto de cita, un enunciado autocontenido de una línea (el hecho que el cuerpo
    realmente usa, no el enunciado completo) con puntero a la prueba completa en el
    apéndice — nunca sólo "Por la Proposición N" sin que N se haya visto todavía en
    ningún orden de lectura razonable.
*   **Sufijos `bis`/`ter` son una señal de alarma, no una solución.** Un `bis`/`ter`
    aislado (una inserción, una vez) es aceptable — es exactamente lo que este mismo
    proyecto usó para Observación 1ter (§4.5, sesión 2026-07-30) de forma correcta,
    porque en ese caso no crea dependencia hacia adelante. Pero una familia creciente de
    sufijos (`1bis`, `1ter`, `3bis`, `7bis`, `G.3bis`) es la marca de que el esquema de
    numeración global dejó de ser abierto a la extensión sin modificación (violación de
    OCP) — cuando eso pase, es momento de considerar una renumeración dedicada, no de
    agregar el siguiente sufijo.
*   **Si el texto tiene que excusar su numeración, la numeración ya falló.** Una nota como
    "los enunciados se numeran por contador global, no por orden de aparición" excusa un
    artefacto de la escritura —huecos, sufijos, inserciones donde convenía— y narra el proceso
    de construcción del documento al lector (mismo principio que §VIII) en vez de resolver el
    problema. Declarar que los números son **identificadores estables** no es una excusa: es
    la clave de lectura que corresponde cuando renumerar cuesta más de lo que gana el lector,
    según la regla que sigue. Las dos reglas no chocan; la primera dice qué nota delata una
    numeración fallida, la segunda cuándo arreglarla renumerando.
*   **Renumerar no es gratis aunque exista la tabla de redirecciones: crea ambigüedad.**
    Desde 2026-09-03 cada resultado y subsección lleva un UUID anclado y las etiquetas
    viejas se resuelven por `manuscript/result-aliases.json`, así que renumerar dejó de
    romper citas. Pero el costo no es cero: una etiqueta que existe hoy **y** existió
    antes con otro significado queda **ambigua**, y todo lector de un documento fechado
    tiene que preguntarse de qué época es. La regla práctica es comparar dos números
    antes de renumerar:
    - **cuántas citas externas** quedan ambiguas (las que apuntan a etiquetas que
      sobreviven con otro contenido), y
    - **qué gana el lector** del paper.
    Los dos casos reales, decididos así:
    - *Apéndice H, renumerado.* Tenía siete huecos visibles (H.1, H.3, H.4, H.7…H.15) que
      el lector lee como contenido faltante. Renumerar a H.1–H.8 dejó ambiguas cuatro
      etiquetas con **18** citas externas en total. Se hizo, y la nota que excusaba los
      huecos se borró.
    - *Apéndice K, NO renumerado.* No tiene huecos: los 25 números están y son únicos.
      Lo único no monótono es el orden de lectura (K.4 se lee primero, porque K.1–K.3
      dependen de él). Rotarlo dejaría ambiguas K.1–K.4 con **147** citas externas —K.3
      sola tiene 101— a cambio de borrar una nota de tres líneas. No se hace: es
      exactamente el caso donde el número es un identificador con dependientes y la nota
      declara una clave. *Re-medido el 2026-11-06*, cuando una revisión volvió a pedirlo:
      unas 130 citas en el paper y unas 270 en unos 60 archivos vivos, más los registros
      fechados que no se reescriben; y el lector no pierde nada, porque K.4 ya está
      **físicamente** primero, donde K.1–K.3 lo necesitan (enuncia la Definición 7 y la
      estabilidad rápida). Se mantiene. Lo que sí se arregló es el lado del lector: toda cita
      de un resultado antes de su enunciado lleva puntero
      (`test_appendix_forward_citations_carry_a_pointer`).
    - *Corolarios, NO renumerados (2026-10-25).* Tampoco tienen huecos (1–7, únicos);
      el orden de lectura es 1, 2, 7, 3, 4, 6, 5, porque cada uno vive junto al resultado
      del que sale (el 7, ex «2bis», tomó el siguiente número libre). Ordenarlos cambiaría
      el significado de Corolario 3, 4, 5 y 7, con **101** citas externas a 3–5, a cambio
      de una secuencia monótona que ninguna nota excusa. No se hace, por la misma razón
      que K. Un corolario nuevo toma el siguiente número libre y se coloca junto a su
      resultado.
    Si el balance vuelve a discutirse, está medido acá; no hace falta re-derivarlo.

*   **Excepción, y la única: números que funcionan como identificadores estables.** Todo
    lo de arriba es sobre numeración de **presentación** —la que el lector usa para
    orientarse—, y ahí renumerar es el arreglo correcto. Pero en este proyecto algunos
    números son **identificadores**, no ordinales: los nombres de archivo Coq los
    codifican literalmente (`Proposicion21RuidoPositividad.v`,
    `Corolario6InstanciaRegla30.v`, `Teorema1LocalStabilityAssembled.v`),
    `sources/coq-verification-table.md` los usa como clave de fila, y los `sources/*.md`
    fechados los citan como registro de un momento. Renumerar esos **no** es el arreglo
    root-cause: desincroniza el paper de sus propios artefactos de verificación, y
    falsifica registros históricos o los deja rotos. Un hueco en la numeración (una
    entrada borrada en revisión) o un orden de lectura no monótono son el comportamiento
    **correcto** de un sistema de identificadores estables — no se renumeran las entradas
    de un registro porque una se dio de baja.
    **Salvedad, y es distinta: un identificador que ya no identifica.** Lo de arriba
    protege un número que **sigue apuntando a lo que decía**. Si el número quedó
    *desincronizado* —un archivo llamado `Proposicion13*.v` que hoy prueba la Proposición
    14—, no es un identificador estable sino una etiqueta rota, y conservarla no preserva
    nada: engaña. Ahí el arreglo es renombrar **a un nombre de contenido, sin número**
    (`BivectorE2GeneralDim.v`), no al número nuevo, que volvería a envejecer en la
    siguiente renumeración. Hecho el 2026-09-03 con cuatro archivos que arrastraban
    numeración anterior al 2026-08-07; los documentos fechados que los citan se dejaron
    como estaban. La regla general sigue siendo: **no codificar números de display en
    nombres de archivo**; los que ya existen se toleran mientras sigan siendo correctos.
    **Cómo decidir, en una pregunta:** ¿algo fuera de `manuscript/paper.md` depende de
    este número? Si no, renumerar. Si sí, el número se queda, y entonces —y sólo
    entonces— una nota de una línea es legítima, porque no está narrando el proceso de
    edición sino declarando que el número es una clave. Mantener la nota **mínima**: qué
    es el número, no la historia de cómo llegó a serlo.
    *(Añadido 2026-09-02: esta distinción faltaba y el punto se re-litigó tres veces en
    una sola sesión —Apéndices H, K y M—, cada vez llegando a la misma conclusión desde
    cero.)*
*   **Antes de agregar contenido cross-cutting (una tabla de símbolos, una nota de
    colisión, un glosario), comprobar si ya existe un hogar único para eso.** El mismo
    tipo de duplicación que §IX ya nombra para notas de una frase también aplica a
    estructuras completas: este proyecto llegó a tener dos tablas de símbolos casi
    idénticas (Apéndice A y Apéndice J) porque cada una se agregó cuando convenía, sin
    verificar si la otra ya cumplía la misma función. Detector: antes de crear una tabla
    o glosario nuevo, `grep` el conjunto de símbolos/términos que va a cubrir contra los
    apéndices de referencia existentes (A, I, J) — si el solape es alto, extender el
    existente, no crear uno nuevo.

## XIV. Una Revisión Limpia No Es Un Documento Limpio (No Confiar, Verificar)

<!-- Nota para el usuario: esta sección se agrega el 2026-07-31, después de una cadena
     de auditorías de contradicción/consolidación sobre el mismo documento en el mismo
     día. El patrón observado, con evidencia concreta: una auditoría (segunda pasada)
     encontró y corrigió 8 problemas; una tercera pasada, independiente, sobre el MISMO
     texto ya "corregido", encontró 5 problemas mecánicos nuevos más varios menores —
     todos causados o expuestos por la propia pasada de renumeración que una auditoría
     previa ya había dado por buena. Peor: uno de los arreglos aplicados entre pasadas
     —una traducción manual de números bajo presión de tiempo— introdujo un error real
     que una auditoría *posterior*, independiente, tuvo que encontrar y revertir. Ninguna
     pasada individual fue negligente; el patrón es estructural: cada revisión tiene
     alcance y atención limitados, y "ya se revisó" no es lo mismo que "está limpio". -->

*   **Pasar una auditoría no gradúa al documento — sólo agota la lista de esa auditoría
    en particular.** Un documento que acaba de recibir una corrección (manual, mecánica,
    o por agente) es, si acaso, **más sospechoso** en ese punto exacto, no menos: es
    donde más cambió recientemente y donde una traducción, un `sed`, o un juicio rápido
    tuvo más oportunidad de introducir algo nuevo. Tratar "recién revisado" como sinónimo
    de "confiable" invierte la prioridad correcta.
*   **Una corrección manual bajo presión (traducir un rango de números, reescribir una
    cita, resolver una ambigüedad rápido) es exactamente el punto de mayor riesgo.** El
    patrón de este proyecto: las correcciones mecánicas con verificación automática
    (`grep -c` antes/después, `check.sh` para Coq) sostuvieron su corrección de punta a
    punta; el único error real que sobrevivió una pasada completa vino de una traducción
    **manual** de números hecha de memoria, sin ese mismo tipo de verificación cruzada.
    Cuando la corrección no puede ser mecánica, verificarla contra una fuente
    independiente (otro archivo, otra cita del mismo objeto, una relectura del contexto
    completo) antes de confiar en ella — no basta con que "suene bien".
*   **Cada pasada de revisión adicional, sobre el mismo texto, encuentra cosas reales que
    las anteriores no vieron — esto no es ruido, es la firma de que el alcance de
    atención de una sola pasada es finito.** No es evidencia de que las pasadas
    anteriores fallaron: es evidencia de que "una revisión" y "el documento está limpio"
    son afirmaciones de fuerza distinta, y sólo la segunda garantiza algo. Para un cambio
    de alcance grande (una renumeración completa, una fusión de tablas, cualquier pasada
    que toque decenas de sitios), presupuestar más de una ronda de verificación
    independiente antes de declarar terminado — no como desconfianza en el trabajo
    anterior, sino porque el propio patrón de este proyecto muestra que hace falta.
*   **"No confiar, verificar" aplica también a la propia auditoría, no sólo al
    documento.** Una auditoría externa puede estar basada en una numeración vieja, citar
    una línea que ya se movió, o proponer un arreglo que en el estado *actual* del
    documento apunta a otra cosa (caso real: una auditoría sugirió repuntar una cita a
    "Proposición 15", correcto bajo la numeración de cuando se escribió la sugerencia,
    pero bajo la numeración vigente esa etiqueta ya nombraba un resultado distinto).
    Verificar cada hallazgo contra el texto *vivo* antes de aplicarlo — nunca aplicar el
    texto de reemplazo de una auditoría al pie de la letra sin releer el destino.

---

## XV. Un Mecanismo Compartido Enterrado en una Nota No Es una Exposición Unificada

<!-- Nota para el usuario: esta sección se agrega el 2026-08-08. Incidente concreto:
     Apéndice K.3 (régimen amortiguado) y Observación 11 (rama saciada) prueban (H1)
     citando el mismo teorema importado (Opial, 1967) para el mismo propósito
     —convergencia dado que el operador es no-expansivo—, con dos argumentos distintos
     para establecer esa no-expansividad (K.3: temperatura suficientemente grande, vía
     Popoviciu+Cauchy-Schwarz; Observación 11: convexidad, vía cocoercividad de
     Baillon-Haddad). Se leyó inicialmente como maquinaria idéntica compartida
     —Brouwer+Opial en ambos, sólo cambiando el argumento previo—, y esa lectura vivió
     acá sin verificar durante varias sesiones. **Corrección (2026-09-01):** una
     verificación completa de ambas demostraciones encontró que NO comparten Brouwer: el
     dominio de Observación 11 es no acotado, así que Brouwer (que exige dominio acotado)
     nunca se invoca ahí — sólo la mitad de convergencia de Opial se reutiliza,
     genuinamente, vía una ruta distinta a la de K.3. La cita compartida (Opial 1967) era
     real; la "misma maquinaria exacta" no lo era. El ejemplo sigue siendo la mejor
     ilustración de la lección de abajo, ahora en su forma correcta: compartir una cita
     es una señal para investigar, no una confirmación. -->

*   **Cuando dos resultados numerados por separado invocan el mismo teorema importado con
    la misma hipótesis estructural, sospechar que uno es corolario del otro, no un
    resultado paralelo — pero "sospechar" es literal: es el inicio de la verificación,
    no su conclusión.** La señal es específica, no genérica: ambos citan la misma pieza
    externa (mismo autor, mismo año, mismo teorema) para el mismo propósito. Eso basta
    para investigar; no basta para fusionar (ver el detector sintáctico y su límite,
    abajo).
*   **La prueba de que hay algo que consolidar es sintáctica antes que semántica, pero
    sólo como punto de partida**: buscar la misma cita externa (autor+año del teorema
    importado) apareciendo en dos demostraciones distintas del documento es un detector
    barato, ejecutable con `grep -n "<Autor, Año>" manuscript/paper.md` — pero el
    detector encuentra candidatos, no confirma mecanismo compartido (ver el incidente de
    arriba: encontró a K.3/Observación 11 compartiendo la cita a Opial, y **no**
    compartían Brouwer, la otra mitad de lo que parecía "la misma maquinaria").
*   **No todo lo que comparte una cita comparte mecanismo — verificar antes de fusionar,
    leyendo ambas demostraciones completas, no sólo comparando qué citan.** Dos
    contraejemplos confirmados en este documento: Apéndice K.2 (núcleo lineal) también
    cierra (H1), pero vía análisis espectral de un sistema afín, sin ninguna cita
    compartida con K.3/Observación 11 —caso obvio, se descarta sin leer las
    demostraciones—; y K.3/Observación 11 mismos, que sí comparten una cita (Opial) pero
    **no** comparten la otra mitad del mecanismo (Brouwer, por la razón de dominio
    acotado/no acotado explicada arriba) —caso no obvio, sólo se descarta leyendo ambas
    demostraciones completas hasta el final—. El segundo caso es el que realmente importa
    recordar: la fusión propuesta sobrevivió sin verificar durante semanas precisamente
    porque el detector sintáctico (cita compartida) es real y el error estaba en no
    verificar más allá de él.
*   **Consolidar cambia el número/nombre de un resultado ya citado — tratar esa
    renumeración con el mismo rigor de la §XIV/§XVI, no como edición de prosa.** Un
    resultado destinado a convertirse en corolario típicamente ya tiene entradas de
    tabla de verificación Coq, comentarios de encabezado en archivos `.v`, y menciones en
    `NUCLEO.md`/`sources/bibliografia.md` que lo citan por su nombre/número actual — la
    consolidación no es sólo "escribir un lema y mover texto", es una operación de
    renumeración con el mismo radio de explosión que insertar una referencia nueva.

## XVI. Renumerar Contra el Archivo, No Contra el Mapeo Anterior

<!-- Nota para el usuario: esta sección se agrega el 2026-08-08, tras un incidente
     concreto en la misma sesión que ya documentaba la lección abstracta en §XIV pero no
     impidió repetirla en una forma nueva. Al insertar 12 referencias nuevas en la lista
     de 130 de `manuscript/paper.md` (orden alfabético estricto, así que casi todo el
     resto se renumera), el texto nuevo citó "Borkar (2025)" sin agregarle entrada —cita
     colgante, encontrada recién al grepear después—. Arreglarla exigió una SEGUNDA
     inserción (130→142→143), y el parche se aplicó por ARITMÉTICA INCREMENTAL ("todo
     número ≥18 sube en 1") sobre el mapeo ya calculado de la primera pasada, en vez de
     recalcular contra el archivo ya modificado. Esa aritmética compuesta produjo DOS
     números equivocados más (Neubert–Caswell, Van Hees) que sólo aparecieron al
     recalcular desde cero contra el archivo real, no contra el mapeo previo. -->

*   **Un mapeo de renumeración calculado una vez deja de ser válido en cuanto el archivo
    cambia otra vez — no lo reutilices, ni siquiera "sólo para un ajuste chico".**
    Cada inserción adicional en una lista numerada invalida cualquier mapeo
    viejo→nuevo calculado antes de esa inserción. Componer aritmética sobre aritmética
    ("ya sé que 80→86, y ahora todo lo que era ≥18 sube 1, así que 86→87") es exactamente
    el tipo de "traducción manual de números... sin verificación cruzada" que la §XIV ya
    identificó como el único tipo de arreglo que sobrevivió una pasada completa sin ser
    detectado — la composición de dos aritméticas es la misma clase de riesgo dos veces,
    no una vez.
*   **Después de CUALQUIER renumeración, recalculá el mapeo completo leyendo el archivo
    ya modificado directamente (nombre → número actual, por búsqueda exacta), nunca por
    aritmética sobre el mapeo anterior.** Es el mismo costo computacional y elimina la
    clase entera de error: `grep -n "^[0-9]*\. <Apellido>" archivo` da la verdad, una
    suma de enteros hecha de memoria no.
*   **Antes de dar por buena una referencia nueva insertada en prosa, greppeá esa cita
    específica para confirmar que también tiene entrada en la lista de referencias —una
    cita colgante (mencionada en el cuerpo, ausente de la lista) es el error más barato
    de cometer al escribir texto nuevo con citas, y el más caro de encontrar tarde.**
*   **Antes de renumerar, greppear el repositorio completo por el patrón de cita
    ("referencia N", "\[N\]", etc.) para inventariar cada mención externa al número —no
    sólo dentro de `manuscript/paper.md`.** Los archivos `sources/*.md` que documentan
    "esto se citó como referencia N" quedan huérfanos si sólo se actualiza el paper.
*   **Fuera del paper, una cita al paper va por ID estable, no por número escrito a mano.**
    `NUCLEO.md` §0–11 citaba por número y el 2026-10-15 tenía «D.9» (Apéndice D había
    pasado a L), «§5 ítem 9» (la lista había pasado al Apéndice N), «Definición 1/8» (8 ya
    era otro resultado) y «Apéndice L, Observación 6» (vive en K.11). El último caso no lo
    ve ningún test de números: el número existía, con otro contenido. La solución es la
    del registro (`manuscript/result-ids.json`): cada resultado, subsección, sección e ítem
    del Apéndice N tiene un UUID anclado invisible en el paper, y la cita es un link
    de referencia `[Proposición 6][187a887c]` —las 8 cifras son el comienzo del UUID, y el
    bloque de definiciones del final del archivo, generado, lo completa— cuyo texto es una copia
    en caché de la etiqueta actual. Las partes van fuera del link (`[Proposición 6][…](ii)`); con
    el tipo ya dicho en plural, el link lleva sólo el número (`Proposiciones [3][…] y [4][…]`); un
    rango se escribe con cada número. La regla vale para `NUCLEO.md` §0–11 y para
    `MAPA_CONCEPTUAL.md` entero.
    `analysis/build_result_registry.py` reescribe esas etiquetas al reconstruir el registro;
    `analysis/doc_refs.py --check` (y `tests/test_doc_refs.py`) falla con una etiqueta
    desactualizada, un ID que ya no existe o una cita al paper escrita a mano en §0–11. Las
    páginas generadas hacen lo mismo con `[[ref:<uuid>]]` (`analysis/paper_refs.py`). Las
    entradas fechadas (§12 en adelante) conservan la numeración de su fecha; si un puntero
    suyo ya no resuelve, se le agrega al lado dónde vive hoy, sin reescribirlo
    (`tests/test_coq_table_drift.py::test_nucleo_citations_resolve`). La misma deriva apareció
    en dos sitios más el mismo día: cuatro `Section` de Coq con el número viejo del resultado
    (`Proposicion8` por la 9) —renombradas a nombres de contenido, que no envejecen; guarda
    `tests/test_result_registry.py::test_numbered_coq_sections_match_their_result`— y 22 enlaces
    «Demostración: Apéndice G.n» del sitio armados con un esquema de nombres que sólo tenía el
    Apéndice F —ahora salen de los ids reales y un destino inexistente rompe el build; guarda
    `tests/test_build_web.py::test_every_in_page_link_of_the_built_paper_has_a_target`—.

---

## XVII. Citar el Mecanismo Correcto No Prueba la Propiedad Que Se le Atribuye

<!-- Nota para el usuario: esta sección se agrega el 2026-08-31, tras una revisión
     ruthless (Opus, vía subagente) de `manuscript/paper.md` completo que encontró un
     bloque de Apéndice K.2 afirmando que sustituir *softmax* por "atención lineal"
     (Performer/Linear Transformer, Katharopoulos et al., 2020, mapa de rasgos real
     $\phi(x)=\exp(x/\sqrt d)$) daba una energía libre CUADRÁTICA con Hessiano
     CONSTANTE, cerrando (H1)–(H4) "como teoremas, sin hipótesis pendientes" — repetido,
     textualmente casi idéntico, en el abstract, en el Alcance del Teorema 1 ("la
     instancia protagonista, verificada de punta a punta"), y en tres lugares más. La
     cita era la correcta (Katharopoulos et al. 2020 es de verdad el paper de atención
     lineal) y el mapa de rasgos citado era el real de ese paper — pero la propiedad
     afirmada (energía cuadrática, Hessiano constante) sólo es cierta para una
     construcción DISTINTA (atención bilineal pura, sin mapa de rasgos, $b=Q(K^\top V)$),
     nunca sustituida de vuelta en la fórmula. Verificado por cómputo directo:
     $\mathcal F(\theta)=\tfrac12\|\phi(Q(\theta))-\text{target}\|^2$ con
     $Q=W_q(\theta)p$ y $\phi$ no lineal es la norma al cuadrado de una EXPONENCIAL de
     $\theta$ — nunca cuadrática, para ningún $\theta$ genérico. Una segunda pieza del
     mismo incidente: la sección citaba verificación mecánica "completa" apoyándose en
     `coq/theories/LinearAttention.v` — un archivo cuyo propio comentario de cabecera
     dice que mecaniza "Proposicion 8 (persecución-evasión de reglas)", el juego LQ de
     la Proposición 9, sin relación con el mapa de rasgos ni con ninguna propiedad de
     K.2; el nombre del archivo coincidía con la afirmación, su contenido no. -->

Un documento que cita una fuente externa real, con el mecanismo técnico real de esa
fuente (un mapa de rasgos, una arquitectura, un teorema), puede aun así afirmar sobre
ese mecanismo una propiedad que **no se sigue de él** — porque la propiedad en realidad
pertenece a una construcción vecina, más simple, que nunca se sustituyó de vuelta en la
fórmula final. La cita es correcta; el paso que falta es re-derivar la propiedad
concreta a partir de la definición concreta, no asumir que "cité la fuente correcta"
implica "la propiedad que quiero es cierta aquí."

*   **Antes de afirmar una propiedad fuerte ("exacto", "cerrado", "sin aproximación",
    "sin hipótesis pendientes") sobre un objeto compuesto (una energía, un Hessiano, un
    Jacobiano), recomputar al menos un término directamente desde la definición dada dos
    líneas antes — no desde la intuición de qué debería pasar con una construcción
    "lineal".** Si la definición incluye una no-linealidad explícita (un mapa de rasgos
    $\phi$ no afín, una exponencial, un logaritmo), una propiedad de linealidad/cuadraticidad
    sobre el objeto compuesto necesita mostrarse, no heredarse del nombre de la sección.
*   **"Lineal" en el nombre de una arquitectura (atención lineal, capa lineal, red
    lineal) casi nunca significa "cada cantidad derivada de ella es lineal/cuadrática
    exacta" — típicamente nombra una propiedad ESTRUCTURAL más estrecha (complejidad
    computacional, ausencia de una normalización específica), no una propiedad
    algebraica global.** Verificar cuál de las dos está en juego antes de heredar
    adjetivos fuertes del nombre propio de la arquitectura citada.
*   **Cuando un archivo Coq respalda una afirmación, leer su comentario de cabecera y
    sus nombres de lema reales — nunca inferir el contenido del nombre del archivo.**
    Un proyecto construido incrementalmente acumula archivos cuyo nombre quedó fijado
    temprano y cuyo contenido real migró (aquí: `LinearAttention.v` mecaniza el juego LQ
    de la Proposición 9, no atención lineal). El mismo detector de §XIV ("no confiar,
    verificar") aplica a archivos `.v`, no sólo a texto.
*   **Cuando la propiedad no se sostiene, la corrección se propaga a TODO sitio que la
    citó, no sólo a la definición original.** Este incidente exigió corregir seis
    lugares distintos (abstract, Alcance del Teorema 1, K.10, dos notas de sección, y la
    nota de verificación mecánica de §6.4) porque cada uno repetía la misma afirmación
    en sus propias palabras — mismo principio que §XV (mecanismo compartido) y §XVI
    (renumeración), aplicado a una propiedad matemática en vez de a un número.

Detector: no es un patrón de grep limpio (esto es una verificación matemática, no una
frase repetida) — pero cualquier ocurrencia de "exacto"/"cerrado"/"sin aproximación"/"sin
hipótesis pendientes" adyacente al nombre de una arquitectura o método importado
(`grep -niE '"lineal"|linear|exp\(|softmax'` cerca de esas palabras) es candidata a
recomputar a mano antes de confiar en ella.

## XVIII. Un Índice Interno Es Una Segunda Copia (Y Las Segundas Copias Se Pudren)

Una sección del paper que describe otras secciones del paper —un "mapa de lectura", un
índice comentado de apéndices, un recuento de lo ya visto— guarda la misma información dos
veces. La copia que el lector consulta se actualiza; la copia del índice no. Es el mismo
mecanismo de §XV (mecanismo compartido enterrado) y §XVI (renumerar contra el mapeo
anterior), aplicado a la estructura del documento en vez de a un número o a una definición.

**El incidente que fijó esta regla.** §6.3 "Mapa de lectura" tenía 85 líneas describiendo
los trece apéndices, uno por uno. Al auditarlo:

*   **Los trece apéndices ya abrían declarando qué son y con qué estatus.** El índice
    describía cosas que se describen solas.
*   Donde el índice y el apéndice decían lo mismo, **el apéndice lo decía mejor**: la
    apertura del Apéndice G enumera sus cuatro excepciones con más precisión que la viñeta
    que las resumía.
*   Y donde divergían, **el índice estaba mal**: afirmaba que el Apéndice L es "el más largo
    del paper". Medido, K = 1.653 líneas y L = 686 — y §1 dice, correctamente, que K es "el
    aparato más largo". El índice contradecía al cuerpo *y* a los hechos, en silencio,
    porque nadie recomputa una afirmación de tamaño al crecer un apéndice.

**Regla.** Antes de escribir —o de conservar— una sección que describe otras: comprobar si
el destino se describe solo. Si lo hace, el índice sobra. Si no lo hace, **el arreglo es que
el destino se presente**, no que un índice lo presente desde lejos. Un mapa de lectura dentro
del propio paper es un síntoma de que el orden no se explica solo; un editor pide
reestructurar hasta que el mapa sobre, no que el mapa mejore.

**La excepción que sí hay que rescatar.** Un índice a veces esconde, entre justificaciones
de orden, una afirmación de **dependencia** —"esto va antes que aquello porque si cae, se
lleva puesto a aquello"—. Eso no es gusto editorial: es estructura del argumento, no vive en
ningún otro lado, y al borrar el índice se pierde. Va **al sitio dependiente**, donde muerde,
no de vuelta al índice. (Aquí: que la Reina Roja rotacional de L.2 descansa sobre el Apéndice
K se movió a la apertura de L.2.)

**Cómo auditar la pérdida al borrar, porque el método obvio no sirve.** Comparar línea por
línea contra `git HEAD` **no mide pérdida de información**: al mover y reflowear texto casi
toda línea cambia, y el ruido tapa la señal (un intento así dio 95 falsos positivos sobre
200 líneas borradas). El método válido es **por unidad de sentido contra el documento entero
normalizado**:

1.  Partir el texto **viejo** en frases (no en líneas).
2.  Normalizar el texto **nuevo** entero a un solo flujo de palabras.
3.  Para cada frase vieja, buscar si **alguna ventana de ~8 palabras suyas** aparece en el
    flujo nuevo. Si ninguna aparece, es candidata a pérdida.
4.  Revisar los candidatos a mano y clasificarlos: reformulado / duplicado eliminado una vez
    / redundante con el destino / **pérdida real** / afirmación falsa que se fue con la
    poda.

Sólo la cuarta categoría exige acción, y la quinta es ganancia. Este método convirtió 2.512
unidades y 51 candidatos en **una** pérdida real, localizada y reubicada.

**Correrlo también sobre las propias reescrituras, no sólo sobre las podas.** Una reescritura
de prosa borra tanto como una poda, y más calladamente. En la misma sesión, al bajar la
densidad de incisos de §4.4 y §3.2, la reescritura se construyó a partir de lo que un
`sed -n 'N,N+kp'` había impreso — y ese rango **truncaba el párrafo**, así que el reemplazo se
llevó la cola: cuatro afirmaciones, entre ellas la precisión de que *life2vec* muestra que el
marco es **entrenable** sobre datos reales, no que "predecir hasta la muerte" sea literalmente
su objetivo de entrenamiento. La truncadura es invisible: la salida termina a mitad de frase y
parece un corte de línea. Regla doble: leer el párrafo hasta su **límite real** (la línea en
blanco), y pasar la auditoría de pérdida después de **cada** reescritura, no sólo después de
cada borrado.

**Un estatus se cuenta una vez en el cuerpo (2026-10-13).** El estatus de la estabilidad
rápida estaba contado seis veces —§1.1, §4.5, §5, §6.1, §6.2 y §6.4—, y la de §1.1 eran 630
palabras antes de que §2 definiera nada. Cada copia era correcta el día que se escribió; seis
copias de un estatus que cambia cada semana son seis lugares donde envejece. Regla: cada
estatus tiene **un** hogar en el cuerpo (para la estabilidad rápida, §5) y los demás lugares
lo nombran en una frase llana y apuntan ahí. La apertura (Resumen, §1) dice qué está en juego
sin el vocabulario técnico; la tabla de verificación vive en un apéndice (Apéndice O) y §6.4
lleva sólo sus conteos, derivados por un test.

**Un resumen nunca es el único hogar de un resultado (2026-11-06).** La revisión editorial del
2026-10-31 pidió colapsar las autodescripciones de §5 y §6.1, y no se podía. Debajo había una
causa: un resultado mecanizado (la libertad-de-meta sola es degenerada) estaba enunciado **sólo**
en §6.1, su fila del Apéndice O se rotulaba «§6.1», y dos frases del cuerpo citaban
«§6.1, ítem N» en vez del resultado. Acortar un resumen así borra la afirmación, y por eso el
resumen crecía. Regla: cada sección de resumen tiene **un** trabajo. §5 es el alcance y el
problema abierto, y §6.1 sitúa cada contribución frente a la literatura. (El mapa de §1.1 se
cortó el 2026-11-07: repetía §2–§4 y el Apéndice O, y sus dos frases propias pasaron a §2 y a §5;
`reviews/division/plan-esencia-2026-11-07.md`, ítem 7.) Todo lo
que un resumen enuncia vive antes en su resultado, y las citas apuntan al resultado. La guarda
es `test_no_result_lives_only_in_a_summary_section` en `tests/test_paper_readability.py`: falla
con «§6.1, ítem N» y con una fila del Apéndice O rotulada por §1.1, §5, §6.1, §7 o el Resumen.
Arreglado así: la degeneración pasó al Apéndice J, el ítem de §6.1 que repetía la primera capa
de §1.1 (Observación 1) se borró, y el estado del puente quedó sólo en §5.

**Un conteo se calcula, no se escribe (2026-11-06).** El bloque nativo pasó de 46 a 45 teorías,
y el «46» escrito a mano estaba en siete lugares. El día anterior el README decía 237 teorías WASM
cuando había 242. Una guarda por número encuentra el desvío después; una plantilla lo impide. Todo
conteo que describe el árbol es un marcador `<!--#nombre-->N<!--/#-->` que `analysis/counts.py`
reescribe desde los archivos, y la construcción lo corre primero. Fuera de un marcador, una frase de
conteo hace fallar `tests/test_counts.py`.

**La plantilla cubre sólo los archivos que conoce (2026-11-12).** Con todos los marcadores al día, la
página de la serie decía «ocho volúmenes» y una prueba esperaba 8, porque un generador en Python y una
prueba quedan fuera de `DOCS`. ERRATA y esta guía también lo decían. Tres reglas:
- un generador o una prueba lee el conteo de `counts.VALUES` o de los archivos, nunca lo escribe;
- un formato sin comentarios (YAML, JSON) va en `PLAIN`, donde `counts.py` reescribe la frase;
- un texto que no necesita el número no lo dice: «cada volumen», no «los nueve volúmenes».

Al agregar un volumen, buscar el número viejo en cifras y en palabras en `tests/` y `analysis/`.

**Las páginas generadas citan el paper por identificador, también las secciones.** La
portada, el sitio y el mapa conceptual citaban «§5.4», «Ap. I» o «Proposición 8 (LQ)» a mano,
y cada renumeración los dejaba apuntando a otra cosa —el laboratorio de autómatas llevaba al
glosario—. Toda sección y todo apéndice tienen ahora un UUID en `manuscript/result-ids.json`
(`headings`), y la guarda `tests/test_lab_paper_refs.py` prohíbe cualquier ubicación del
paper escrita a mano en los generadores de páginas y en `MAPA_CONCEPTUAL.md`. El README y
`CITATION.cff`, que no se generan, describen con palabras en vez de citar números
(`tests/test_front_door_docs.py`).

---
***Instrucción para la IA:*** *Al redactar contenido basado en estos principios, prioriza siempre la claridad (KISS), la modularidad (SRP/Unix) y el rigor estructural (SOLID). Nunca asumas conocimiento previo del lector.*
---

## XIX. Una Retractación Que Llega a Un Solo Documento No Es Una Retractación

El 2026-09-10 una revisión independiente encontró dieciséis incoherencias en el proyecto.
**Seis de las ocho más importantes eran el mismo mecanismo**, y no era un error de
matemática: una corrección de alcance —bajar una afirmación de «cerrado» a «una de tres
cláusulas, sobre un objeto más chico»— se aplicaba a `manuscript/paper.md` y a la cabecera
del `.v`, y `sources/coq-verification-table.md` más la nota `sources/*.md` que originó el
resultado se quedaban con la versión vieja, más optimista.

Es peor que dejar la prosa vieja en un solo lugar. Un lector que quiera **chequear** una
marca ⊢/◐/∅ va justamente a la tabla detallada, que es donde sobrevivía el sobre-anuncio;
la corrección quedaba en el documento que el escéptico no usa para verificar.

**Regla.** Una retractación se aplica a la **superficie completa** de la afirmación, y la
superficie se enumera antes de editar, no después: el paper, la tabla detallada, la nota de
`sources/` que la introdujo, la cabecera del `.v`, y `NUCLEO.md` si la nombra. Un `grep` de
la frase original por todo el repo es el paso mínimo, y es barato.

**Y el titular cuenta como afirmación.** Tres de los seis casos eran filas o secciones cuyo
**cuerpo** ya decía la verdad mientras el **titular en negrita** seguía anunciando la versión
fuerte: «El umbral de temperatura compone hacia *small-gain*» encabezando un párrafo que
explica por qué no compone; «(i)-(v) todos, incluido (iv), cerrado en su totalidad»
encabezando una celda que más abajo enumera qué le falta a (iv). El titular es lo único que
se lee al escanear.

**Guarda mecánica**: `tests/test_coq_table_drift.py::test_detailed_table_never_claims_more_than_the_paper`
compara los glifos de §6.4 con los de la tabla detallada y falla si la tabla declara **más**.
La asimetría es a propósito: que la tabla sea más conservadora que el paper es legítimo (es
per-archivo y puede cubrir parte de un resultado); lo contrario es el sobre-anuncio. La
guarda se verificó no vacua inyectando el defecto, y en su primera corrida encontró un caso
que **ninguno de los dos revisores independientes había reportado** (la Proposición 5, ⊢ en
la tabla y ◐ en el paper porque su parte (a) no está mecanizada).

**Un renombre de notación es una retractación, y además tiene que compilar (2026-11-06).** El
paso de notación del día renombró $\rho$, $\kappa$, $A$, $B$ y $t$ en el paper con guiones y
guardas. El comité de la misma tarde encontró dos defectos de ese trabajo. Cinco fórmulas tenían
el comando pegado a la letra nueva ($\le$+$c_G$ dio `\lec_G`, una macro que no existe). Y los
nombres viejos seguían en la tabla suplementaria, en `TEST_SUMMARY.md` y en NUCLEO. Regla: un
script de renombre deja un espacio después de todo comando que reemplaza. El barrido cubre las
mismas superficies que una retractación. Las guardas son `test_every_latex_command_in_the_paper_exists`
y `RETIRED_DOCS`, que escanea las dos tablas.

## XX. Una Fila Que Se Contradice a Sí Misma, y un Conteo Que Mezcla Protocolos

El 2026-09-22 una pasada de refutación encontró, entre nueve hallazgos reales, dos
mecanismos nuevos —ninguno era matemática falsa, los dos eran prosa que no se había
leído a sí misma—:

**Una fila de §6.4 puede contradecir su propia cláusula ∅.** El caso: la fila del
Teorema 1 afirmaba el eslabón Jacobiano→bola «sin muestrear nada» mientras su propio
∅ enumeraba la constante de Lipschitz de $DG$ en forma cerrada como abierta —la
premisa de la vía sin muestreo—. La guarda de glifos (§XIX) no lo ve: compara
veredictos entre documentos, no coherencia dentro de una celda. **Regla**: al tocar
una fila, leer su ⊢ contra su propio ∅ antes de confiar en cualquiera de los dos; si
el ∅ nombra la premisa del ⊢, el ⊢ es condicional y se escribe como tal.

**Una mitad analítica no es una instancia, y un conteo no mezcla protocolos.** El
caso: «36 instancias» sumaba 12 de umbral —bisección que invierte el operador del
propio teorema, circular por construcción— con 24 de amplitud sobre 9
configuraciones compartidas (27 distintas); y «7 bancos» mezclaba presupuesto fijo
(0/6, superseded por enlentecimiento crítico) con asentamiento por gradiente (3/3).
**Regla**: lo analítico se declara circular y no cuenta como confirmación empírica;
todo conteo nombra su protocolo y su denominador por protocolo («10 corridos, 3
asentados»), nunca un total mezclado.

## XXI. Una Lección Que Vive Sólo en Prosa No Se Vuelve a Correr (Y una Guarda Nueva Barre Toda su Clase)

El 2026-09-24 siete revisores independientes leyeron `manuscript/paper.md` entero buscando
contradicciones y **ninguno** vio que dieciocho filas de nueve tablas estaban rotas al
renderizar: un `|` sin escapar dentro de matemática —`$|\lambda|=1$`— parte la celda en
tres, y una de las tablas afectadas era el ledger §6.4, la que un árbitro mira primero. Lo
encontró `awk -F'|' '{print NF}'` en un segundo. La conclusión se escribió en el review
—«para integridad de formato, un chequeo determinista gana a cualquier número de lectores
cuidadosos»— y ahí habría muerto.

**Regla, dos mitades.**

**(a) Si la lección es un chequeo, se escribe como guarda, no como oración.** Una frase en
`reviews/` no se ejecuta nunca más; un `tests/test_*.py` se ejecuta en cada corrida. Es el
mismo movimiento que §X (cerrar la causa, no nombrarla) aplicado al proceso en vez de al
texto. Y la guarda se verifica **no vacua** inyectando el defecto real que la motivó —no un
defecto de juguete— y viéndola fallar.

**(b) La guarda barre toda la clase del archivo, no el archivo que la motivó.** Al
automatizar la de arriba apareció lo que la pasada a mano nunca había mirado: el mismo
defecto estaba en `coq/TEST_SUMMARY.md` (60 filas) y en `sources/coq-verification-table.md`
(45), **las dos tablas que registran qué está demostrado**. Arreglar sólo el paper habría
dejado el defecto exactamente donde más caro sale — §XIX otra vez, con otro disfraz. Un
detector escrito contra un archivo es una hipótesis sobre un archivo; corrido sobre su
clase entera es evidencia.

**Corolario para lo viejo e intocable.** Cuando quedan casos legítimamente congelados
(archivo histórico, superficie de otra sesión), no se baja el alcance de la guarda: se
registran con su número en un archivo de reconocimiento —`tests/known-broken-tables.txt`,
igual que `coq/known-stdlib-collisions.txt` y `known-duplicate-names.txt`— de modo que el
conjunto **no pueda crecer** en silencio, y que una entrada obsoleta también falle. Un
alcance recortado esconde; un registro declara.


**Corolario, aprendido el mismo día que se escribió §XXI.** La revisión independiente del
2026-09-25 encontró que la guarda recién escrita (a) no veía el defecto en las **dos** tablas
que registran qué está demostrado —contaba **pipes** cuando lo que GFM cuenta son **celdas**, y
una fila con un `|` interno de más *y* sin `|` de cierre tiene los mismos pipes que la cabecera
y una celda de sobra, que GFM descarta en silencio—, (b) no veía las tablas indentadas ni las
que viven dentro de un blockquote, porque exigía `|` en la columna cero, y (c) al mismo tiempo
el arreglo hermano, a la guarda de Coq, cambió una pantalla de `s` por una pantalla de `.`:
seguía sin leer el código de salida de `check.sh`, y sondeaba la instalación de jsCoq **desde
otro directorio** que el que usa `check.sh`.

El patrón no es «faltó una guarda». Es **una guarda que mide una cosa parecida a la que dice
medir**: un conteo de pipes no es un conteo de celdas; resolver un paquete desde `analysis/` no
es resolverlo desde `wasm/`; filtrar `[Error]` no es leer un código de salida.

**Regla**: una guarda nueva se valida inyectando **dos** defectos — el que la motivó y el
**vecino que ella no cubre**. Si el vecino pasa, eso se declara en el registro o en el
docstring, en vez de descubrirse en la revisión siguiente. Y la pregunta que hay que hacerse en
voz alta antes de confiar en el verde es **«¿qué mide exactamente esto, y en qué se diferencia
de lo que quiero saber?»** — no «¿pasa?».

## XXII. Una Reformulación Lleva Sus Hipótesis, y Un Símbolo Tiene Un Solo Dueño

<!-- Se agrega el 2026-10-15, tras una auditoría de coherencia con cuatro revisores
     independientes (definiciones en contexto, notación, estatus de cada afirmación en todas
     sus superficies, NUCLEO/MAPA contra el paper). Ningún hallazgo estaba en la matemática. -->

**Lo que se encontró, por mecanismo.** (1) *Reformulaciones que perdieron una hipótesis*:
§1.1, §5, §6.1 y el resumen reescriben a mano resultados formales, y siete veces la versión
corta perdió una condición que el enunciado lleva —el puente del Teorema 1 descrito sólo por su
vía importada cuando el Apéndice K.14 demuestra otra que pide menos; «se quita
reparametrizando» sin la penalización cuadrática que K.6 dice necesaria; el Corolario 6 sin
«no constante»; la Proposición 24 «con cualesquiera regiones» sin las condiciones sobre las
regiones y su «syss» sin el borde semidefinido; «con $A$ no removible se pierde girando», que
es falso (girar exige $A\neq0$ pero no basta: Definición 9); «los seis destinos parten las
órbitas», falso para la rotación neutra—. (2) *Un rango donde había una razón*: «no
consecuencia de las Definiciones 1–4» cuando la razón era sólo la Definición 1 y el rango
dejaba fuera la 5. (3) *Un símbolo con dos dueños*: $A$ era la parte antisimétrica de $J$ y, en
la misma sección, el invariante $W_q^\top W_k$; $\mu$ era *weight decay* y un autovalor;
$\varphi=\ln Z$ se llamaba «energía libre» con el signo opuesto al del Apéndice A; $V$ era
virtud y función de Lyapunov en la misma proposición. (4) *Un concepto atribuido a la
definición equivocada*: «la Definición 8 pide $0\notin\mathrm{spec}\,J$» (es la 9), «$\gamma$
(Definición 4)» (es la 3), «estado absorbente (Definición 6)» (lo introduce §4.4).

*   **Una reformulación copia las hipótesis o nombra la que suelta.** Antes de resumir un
    resultado en el cuerpo, leer su enunciado y listar sus hipótesis; la versión corta las
    nombra («con regiones admisibles», «salvo el borde semidefinido») o dice cuál deja fuera.
    Cuando una hipótesis se repite en muchas reformulaciones, se le da **un nombre una vez**
    en el enunciado (así nació «regiones admisibles» en la Proposición 24) y el nombre viaja.
*   **Una razón, no un rango.** Si una afirmación vale «por la Definición 1», se cita la
    Definición 1, no «las Definiciones 1–4»: el rango dice algo distinto, es más débil o más
    fuerte que la razón, y una renumeración lo cambia en silencio.
*   **Un símbolo, un significado, como ya dice el Apéndice A.** Un objeto nuevo recibe una
    letra libre (se busca con `grep` antes de elegirla); si una sobrecarga es inevitable, se
    declara en el Apéndice A y en el sitio. Nunca dos significados en la misma sección.
*   **Una clasificación que dice «parte» se construye exhaustiva**: la última clase es el
    resto, por definición, y su forma típica es un ejemplo, no la condición.
*   **Una notación que necesita un aviso necesita otro símbolo.** $\lambda'$ era la rigidez
    de la copia lenta (§2.2) y la ganancia de transmisión del instrumento del Apéndice J, con
    tres notas que lo explicaban; $J$ era el Jacobiano del mapa acoplado (Proposición 4) y el
    del juego lento. Las notas eran el síntoma: el instrumento pasó a
    $\lambda_{\mathrm{cult}},\mu_{\mathrm{cult}}$ y el Jacobiano de estados a $D_xF$, y
    `tests/test_paper_notation.py` retira las grafías viejas y el texto «Aviso de notación».
*   **Una afirmación sin artefacto se saca, no se disculpa.** Una celda de §5 decía de su
    propio número «sin artefacto ni guion que lo regenere, y por eso sin cifras acá»: dos
    defectos a la vez —autorreferencia al repositorio (§VIII) y un dato que nada regenera—.
    El arreglo es decir lo que se sabe («sin medir»), no confesar el estado del repositorio.
    Guarda: `tests/test_paper_readability.py::test_finished_text_never_refers_to_its_own_process`,
    que además hace ejecutables los detectores de §VIII.
*   **El cuerpo dice la conclusión una vez; el detalle vive una vez, en su apéndice.** El
    estado de la estabilidad rápida se contaba cuatro veces (Resumen, §1.1, §4.5, §5), y §4.5
    y §4.6 llevaban cifras y derivaciones que el Apéndice K y el J ya tenían. Antes de acortar
    un pasaje del cuerpo se verifica que cada dato que sale esté en el apéndice —y si no está,
    se lo lleva primero (así pasaron al Apéndice J la validación de $\hat\gamma$ y la
    advertencia sobre «regímenes»)—.
*   **Condensar no es borrar las definiciones.** La revisión siguiente encontró §1.1, §4.5 y
    §4.6 *más difíciles* que antes de acortarlos: el texto conservó el vocabulario de
    obstrucción y arreglo («silla», «gauge», «Nash miope», «hoja», «lectura ciega») y perdió
    las frases que lo definían. Al acortar, o se baja el término a palabras llanas o se
    conserva su definición en una cláusula; un término técnico sin definición en el cuerpo es
    una referencia hacia adelante, aunque el párrafo sea más corto. Y acortar tampoco puede
    afinar una afirmación: «el cruce medido cae donde $R_0=1$» perdió el desplazamiento
    sistemático que el Apéndice J mide, y «las tres tienen arreglo» perdió que la primera
    obstrucción sólo se esquiva.
*   **Un renombre va por significado en todo el archivo, no por subcadena.** El renombre de
    $\lambda'$ en la portada cambió sólo «(λ′)» y «(μ′)» y dejó en la misma frase
    «|λ| = γ̂ = λ′ − μ′», que además el laboratorio contradice. Después de renombrar, buscar
    cada forma vieja en el archivo entero y en el sitio construido (guarda:
    `tests/test_lab_html.py::test_site_never_shows_the_retired_instrument_notation`).
*   **La primera mención en el cuerpo de un resultado del apéndice dice dónde vive.** Un
    lector nuevo encontraba «Observación 5ter», «Hecho 5» o «Teorema 1(i)» sin saber que
    viven en un apéndice; treinta y una primeras menciones no lo decían. No hace falta en
    cada mención —eso inflaría el texto—, sí en la primera, y el apéndice nombrado tiene que
    ser el del resultado, no el de otro citado en la misma oración (guarda:
    `tests/test_paper_readability.py::test_first_body_mention_of_an_appendix_result_names_the_appendix`).
*   **Un nombre por idea.** La copia lenta $p'$ se llamaba también *teacher*, media móvil y
    ancla; el Juego de la Vida tenía cuatro nombres. Se elige uno y el término de otra
    literatura queda sólo como glosa junto a su definición (guarda:
    `tests/test_paper_notation.py::test_one_name_per_idea`).
*   **No se mueve un archivo que un registro histórico cita.** Ordenar la raíz moviendo
    `TODOS.md` o `PLAN*.md` rompería unas cincuenta referencias desde revisiones fechadas que
    no se reescriben; el arreglo es decir qué es cada archivo (README, «Estructura del
    repositorio», con su guarda), no moverlo.
*   **Una tabla que el párrafo siguiente desmiente se corrige en la celda, no en el párrafo.**
    La tabla de rutas de §4 decía «numerador $S=V\cdot N$» para la percepción y el párrafo de
    abajo explicaba por qué eso no es exacto; el lector escaneando lee sólo la celda. La celda
    dice ahora lo exacto ($S$ y $Z(C)$ a través de $\alpha$, no $W_v$) y el párrafo la explica.
*   **Dos variantes de una letra son un solo símbolo para el lector.** $\varphi$ (la regla) y
    $\phi$ (el codificador) convivían en la Proposición 1, y en el texto plano de NUCLEO las dos
    eran «φ». El codificador es $\mathrm{enc}$ (retirado en `RETIRED`). Antes de tomar una
    variante tipográfica de una letra ya usada, tomar otra letra o un nombre.
*   **Un símbolo con significado fijo no se reusa como variable suelta.** «unidades $\alpha$ y
    $\beta$» chocaba con la atención $\alpha$ y la inversa de la temperatura $\beta$, y
    «$N\to\infty$» con la consulta $N$; el ejemplo dice ahora «razón de escala $c$» y «cada vez
    más muestras».
*   **Una letra con dueño se vigila por contexto, no por grafía.** La regla de arriba ya
    existía y, aun así, una lectura en orden (2026-10-31) encontró $\rho$ con siete
    significados —radio espectral, parámetro de $T_\rho$, radio de admisibilidad, margen de
    retardo, una ganancia «en este párrafo», una métrica y un residuo— y $\kappa$ con ocho.
    Cada uso nuevo nació local, en una demostración o un párrafo, con la letra a mano, y
    `RETIRED` sólo detiene una grafía que ya ocurrió. Por eso las letras con dueño están en
    `OWNED` (`tests/test_paper_notation.py`): aparecen sueltas sólo en un párrafo que nombra a
    uno de sus dueños declarados, y un tercer significado llega como test rojo. Los
    reemplazos siguen un patrón visible —$r_\bullet$ para radios ($r_C$, $r_S$, $r_A$),
    $c_\bullet$ para constantes locales ($c_{qv}$, $c_G$)—, y la sobrecarga que se conserva
    ($\rho$ radio espectral y $T_\rho$) es la de la literatura citada, declarada una vez.
    Antes de usar una letra griega suelta en una prueba, buscar si tiene dueño.
*   **Un documento operativo no escribe un conteo que el código decide.** «24 `STATIC_ASSETS`»
    (eran 26), «Labs (10)» (son 11), y un paso de Chromium que descargaba 180 MB para un PDF que
    hace Typst sobrevivieron porque nadie relee la documentación cuando el código cambia. Se
    nombra el objeto sin el número, o se lo deriva; y una bandera del script de arriba tiene que
    llegar al orquestador de abajo (`--skip-coq-web` no salteaba nada del orquestador hasta
    `build_orchestrator.py --skip`).
*   **Una lectura del eslogan se deriva de la definición, no se le agrega al lado.** §2.1 decía
    «$S$ es el modelo (los pesos) y $C$ el *harness*» y, veinte líneas más abajo, derivado de
    la Definición 1, que $S$ y $C$ son «de los dos»; y «$C$ es la forma» no decía por qué, en la
    Proposición 1, la forma presente entra por la consulta. La lectura que queda —**bits y
    átomos**, decisión del autor— se apoya en la definición: $C$ es el lado físico porque cada
    $C_i=W_ke_i$ es una región del entorno tal como el agente la reconoce; $S$ el informacional
    porque suma virtudes. Antes de escribir una glosa de $S$, $C$, $V$ o $N$, escribir de qué
    término de la Definición 1 sale; si no sale de ninguno, es una analogía y se dice así.
*   **Toda celda de una tabla resumen define sus símbolos o apunta a dónde se definen.** La
    tabla de §5 usaba $f$, $bc$, $\rho+\kappa$ y $r^*$ sin decir qué eran; $f$ no estaba
    definida en ningún lugar del paper (era $T_c/T$, leída del código de la medición).
*   **Un link a un artefacto bajo demanda depende de que el artefacto exista.** El PDF no se
    versiona y la integración continua construye sólo el HTML, pero la portada y el paper
    interactivo lo linkeaban siempre, y la comprobación posterior a publicar lo exigía: la
    primera publicación iba a fallar. Ahora el link aparece sólo si el build tiene el PDF
    (`nav_map.paper_pdf_available`), y la comprobación sigue al link.
*   **Una glosa agregada a un enunciado formal se verifica contra la dinámica mecanizada.** Al
    unificar «$C$», la Proposición 22 recibió «cada $c_k$ es a la vez condición y virtud»: falso.
    El paso del `.v` es $x-\eta\,\mathrm{softmean}$, así que las virtudes son las claves con signo
    **negativo** (la rama saciada); con virtudes iguales a las claves el origen repele (la
    Observación 8) y la parte (iii) sería falsa. Antes de escribir qué *es* un objeto dentro de
    un enunciado, leer la definición del paso en el archivo que lo demuestra.
*   **Un renombre barre el objeto, no una grafía.** «$E\to L_E$» cambió «$E\,p=\lambda p$» y
    dejó el mismo operador en el vocabulario matricial del Apéndice B.4 («$E$ defectuosa»,
    «$\|E\|_2$», «$\rho(E)$»); la guarda tenía el patrón de la grafía, no del objeto. Antes de
    renombrar, listar todas las formas en que el objeto aparece (producto, potencia, norma,
    radio espectral, adjetivos) y poner cada una en la guarda.
*   **Una lectura no se presenta como derivación.** «Bits y átomos, y la Definición 1 la
    sostiene» decía más de lo que la Definición 1 da: $V_i=W_ve_i$ también lee una región. Lo
    honesto es «una lectura de la Definición 2» y decir qué separa las mitades (el papel: lo que
    se suma frente a lo que normaliza). La glosa se escribe una vez, después de las definiciones
    que usa, no antes.
*   **Tres trampas de los scripts de guarda, todas vistas acá.** `curl … | grep -q` bajo
    `pipefail` falla justo cuando `grep` encuentra temprano (SIGPIPE): capturar primero.
    `((n++))` con `n=0` devuelve 1 y mata un script con `set -e`: usar `n=$((n+1))`. Un array
    vacío bajo `set -u` aborta en bash 3.2 (macOS): `${a[@]+"${a[@]}"}`. Y un `pyproject.toml`
    de scripts sin `[tool.setuptools] packages = []` deja de instalarse el día que aparece
    `node_modules/` al lado.
*   **Una retirada vale en todo documento que reformula el paper, no sólo en el paper.**
    «Empuja de vuelta» y `E p = λ p` se retiraron del paper y sobrevivieron en el README y en
    NUCLEO, porque la guarda leía un solo archivo. `test_paper_notation.py` corre ahora las
    formas de texto plano sobre README, CITATION, CONTRIBUTING, MAPA y la parte viva de NUCLEO.
*   **Dos copias que coinciden no prueban que ninguna esté bien.** La línea de instalación de
    `coq/README.md` y el devcontainer coincidían entre sí y les faltaban los dos paquetes que
    importan 35 de los 39 archivos nativos; la guarda de versiones comparaba copia contra copia.
    Una guarda de dependencias compara contra lo que el código **usa** (los `From mathcomp.X`),
    y una suite se colecciona en un entorno limpio: `--system-site-packages` escondía que
    `scipy` no estaba declarado.
*   **Lo que dos renderizadores aceptan distinto se escribe para el más estricto.** Un párrafo
    de continuación de lista con 3 espacios queda en la lista para Pandoc (PDF) y fuera para
    Python-Markdown (sitio). Usar 4; lo vigila `test_paper_readability.py`.
*   **La correspondencia $S/C$ ↔ dos libertades es una lectura, y las dos rutas tocan las dos
    mitades.** La percepción reescribe $W_q,W_k$ (en $\alpha$, en las dos mitades) y la acción
    cambia regiones (que leen condiciones **y** virtudes); sólo $W_v$ queda de un lado, y la
    percepción no lo mueve. Decir «la acción cambia $C$» a secas, o «revisar qué valoro» como
    acto de percepción, contradice la Observación 5.
*   **Si la oración dice más que la prueba, primero se mecaniza el paso que falta.** La
    Proposición 22(iii) decía «no expande transversalmente» y el `.v` sólo tenía la forma
    transversal no negativa. Reescribir la oración para que dijera menos era el arreglo fácil
    y equivocado; el paso faltante era un archivo (`TransverseNonExpansionBelowCriticalTemperature.v`):
    un mapa autoadjunto lineal con $-\lVert x\rVert^2\le\langle x,Mx\rangle\le\lVert x\rVert^2$ no
    expande, por polarización, sin teorema espectral. Debilitar sólo si el paso está fuera de
    alcance, y preguntando.
*   **Un resultado nuevo toma el número libre siguiente, nunca un sufijo.** «Observación 5bis/
    5ter/11bis» se leían como erratas; ahora son 17/18/19, y `RETIRED` rechaza `\d+bis/ter`.
*   **Un glifo, un eje.** ⊢ era «demostrado» en el Apéndice E y en el mapa del sitio, y
    «mecanizado en Coq» en el Apéndice O, §5, §6.1 y NUCLEO. El eje epistémico usa ✓; ⊢/◐/∅ es
    sólo mecanización (guardas en `test_paper_notation.py`).
*   **Una letra con varios dueños se parte por el dueño que el lector ve primero.** $K$ era
    la matriz de claves de la Observación 1 y también el lazo consulta–valor $W_qW_v$; el lazo es
    ahora $W_{qv}$, en el estilo de $\overline W=W_q^\top W_k$. Los otros $K$ locales (un
    compacto, una perturbación de una demostración) quedan, porque viven dentro de su prueba.
*   **Lo que el sitio muestra de una tabla del paper tiene que ser esa tabla.** La fila F6 de
    la tabla periódica del sitio seguía en «~ ✓ ~» después de que el paper probara el vacío y el
    ciclo; ahora una guarda compara las filas una por una.

**Guardas** (validadas inyectando el defecto original, que vuelven a encontrar):
`tests/test_paper_restated_facts.py::test_restatements_carry_their_hypotheses` (cada
afirmación con la hipótesis que debe viajar con ella en la misma oración),
`::test_no_hand_typed_range_of_definitions_outside_table_labels`,
`tests/test_paper_notation.py` (notación retirada que no puede volver, y fila en el Apéndice A
para cada sobrecarga declarada), y `tests/test_lab_html.py::test_every_mapa_edge_joins_two_existing_nodes`.
**Lo que no cubren, dicho por §XXI**: la guarda de reformulaciones conoce siete afirmaciones,
no todas; una reformulación nueva de otro resultado sigue siendo trabajo de lectura, y la
atribución a la definición equivocada (mecanismo 4) no tiene guarda —la cubre la cita por
número **y** nombre—.

**Lo que dice un volumen, el paper lo enuncia igual (2026-11-06).** La serie es la puerta para el
público y el paper es adonde se va a refutarla. El comité de ese día encontró el desvío en las dos
direcciones. La Observación 6 había perdido «al menos dos coordenadas de regla», que el volumen y el
Coq tenían. Los volúmenes 6, 7 y 8 afirmaban resultados que el paper no enunciaba como numerados.
Regla: cada fila de «Verificación» de un volumen nombra su resultado del paper y su marca, en una
columna generada por `analysis/donde_refutarlo.py`. Si la serie corrigió algo, el paper lo sigue en
el mismo cambio. Si el paper no enuncia lo que el volumen afirma, se enuncia, mecanizando, nunca
debilitando el volumen. Guarda: `tests/test_series_refutation.py`.

## XXIII. Cadencia y Flujo (Contra la Pared de Texto)

**El defecto, medido el 2026-10-30.** El primer borrador (`af11d5a`) nunca encadenó más de tres
párrafos de prosa sin un respiro, su párrafo mediano tenía 60 palabras y su oración media 19. El
cuerpo del paper ese día: corridas de hasta seis párrafos seguidos, 25 párrafos de más de 120
palabras, 78 oraciones de más de 40 y una media de 31; el Apéndice K solo, 68 paredes. Ninguna oración era falsa. El lector se
cansaba antes de llegar a la que importaba. Eso es una pared de texto: no un párrafo largo, sino
una **cadencia** que no deja descansar el ojo ni dice qué hacer con lo que se acaba de leer.

**El modelo.** Pascal Finette, *Built for Turbulence* (vol. 1, *OUTLEARN*, 2026): una serie de
manuales de campo cortos, donde «cada capítulo termina con acciones concretas para cuando volvés
al escritorio» (rdcl.is/outlearn). De ahí la regla de cierre: una sección termina en lo que el
lector puede hacer o creer ahora, no en la última salvedad.

*   **Una afirmación por oración.** Unas veinte palabras de media; ninguna de más de 40 en el
    resumen, la introducción y la conclusión. La salvedad va en la oración siguiente, no entre
    rayas dentro de la primera.
*   **El párrafo abre con su afirmación.** La primera oración dice lo que el párrafo sostiene, en
    menos de 30 palabras; el resto la apoya. Un párrafo de más de 120 palabras son dos (el
    resumen, que por convención es uno, puede llegar a 160).
*   **Respiro cada cuatro párrafos como mucho.** Un encabezado, una lista, una fórmula destacada,
    una tabla o un enunciado. El respiro se gana: una lista sólo para cosas de verdad paralelas,
    una fórmula destacada sólo para la que el lector va a usar. Partir un argumento en viñetas
    para "airearlo" rompe la ilación y es otra forma del mismo defecto.
*   **Flujo por lógica, no por acumulación.** Cada párrafo responde a la pregunta que dejó el
    anterior. «Además», «por otro lado» y «cabe señalar» son síntomas de párrafos apilados; «por
    lo tanto», «pero» y «eso exige» son de párrafos encadenados. Y «por lo tanto» o «luego» para la
    implicación; «entonces» sólo para una secuencia en el tiempo.
*   **Cierre de campo.** Cada sección termina en una oración que dice qué cambió para el lector:
    qué puede medir, qué ya no tiene que suponer, qué sigue. La última salvedad va antes de ese
    cierre o en el «Alcance», no al final.
*   **Los informes de revisión también.** Una revisión, un plan o un informe editorial que es una
    pared de texto esconde su hallazgo principal igual que el paper. Las mismas reglas valen para
    todo lo que vive en `reviews/`.

**Guardas.** `tests/test_paper_readability.py`: `test_series_texts_keep_the_first_draft_cadence`
exige estas reglas a la guía de lectura y a todo `manuscript/volumen-*.md` (ningún párrafo de
más de 120 palabras, salvo un resumen de hasta 160; ninguna corrida de más de cuatro; oración
media de 25 palabras como máximo). `test_paper_body_cadence_does_not_get_worse` pone un techo al
cuerpo del paper con los valores del 2026-10-30: baja cuando el texto mejora y no sube nunca.
El detector se validó contra el texto: el primer borrador pasa, el tercero (`ae06e4f`) falla por
paredes y por largo de oración, y un ancla de resultado (`<!-- id -->`) encima de un encabezado ya no oculta el
encabezado, que fue el primer falso positivo encontrado al leer la corrida más larga a mano.
La revisión de todo el proyecto, ese mismo día, encontró dos más al leer las corridas a mano: el
código entre ``` contaba como prosa, y las entradas de glosario «**Término.** definición» como
una pared de 27 párrafos. Ahora las dos cuentan como respiro.
**Lo que no cubren, dicho por §XXI:** el flujo por lógica y el cierre de campo son trabajo de
lectura; la guarda mide la forma, no si cada párrafo responde al anterior.

## XXIV. La Voz: Tercera Persona, Describir, Verbos y Sustantivos

**La regla, del autor (2026-10-30).** El paper habla en tercera persona, nunca en segunda. Para los volúmenes, se confirmó el 2026-11-06 contra una voz de divulgación: lo que los hace leíbles es la cuenta hecha frente al lector, no el pronombre. Describe;
no convence. Usa verbos y sustantivos; no adjetiva. Los laboratorios son otro caso de uso: le
hablan al lector y la segunda persona está permitida ahí. La frontera es el propósito del texto,
no su formato.

*   **Dónde rige.** El paper, cada volumen de la serie (`manuscript/volumen-*.md`) y los textos que
    presentan el trabajo: `README.md`, la guía de lectura, `CITATION.cff`. No rige en los
    laboratorios ni en la interfaz del sitio, donde «arrastrá la bolita» es una instrucción.
*   **Tercera persona.** Ni «vos», «te», «tu», «podés», «arrastrá», ni «yo», «mi», «puedo». La pregunta
    que el lector se haría se escribe con su sujeto: «¿puede el jugador cambiar el mundo?», no
    «¿puedo cambiar el mundo?». El impersonal «uno» y el «se» son tercera persona.
*   **Describir, no convencer.** Una oración dice qué es, qué hace o qué se demostró. «Este trabajo
    convierte esas dos ideas en cantidades medibles» describe; «una contribución fundamental»
    convence. Una aplicación grande se nombra con su alcance, no con su tamaño.
*   **Verbos y sustantivos.** Un adjetivo que clasifica es contenido: «lineal», «convexa»,
    «admisible», «balanceada». Un adjetivo o adverbio que valora no lo es: «crucial», «profundo»,
    «notable», «elegante», «realmente», «genuinamente», «simplemente». Se borra, y si la oración
    pierde algo, lo perdido era un dato que hay que escribir como sustantivo («la recíproca
    exacta» → «la recíproca, que vale salvo el borde semidefinido»).
*   **«Exactamente» sólo frente a una aproximación.** «Se anula exactamente» dice que no es
    aproximado y es contenido; «es exactamente lo que» es énfasis. En el resumen, «el autómata es
    exactamente la atención a temperatura cero» decía más que la Proposición 1, que es un límite.
*   **Una sola glosa por concepto.** La libertad-de-continuación es «seguir siendo uno mismo» en
    todas partes; la guía de lectura decía «cambiarse uno mismo sin disolverse», que es otra idea.

**Guardas.** `tests/test_paper_voice.py`: ninguna forma de segunda o primera persona en el paper
fuera de las fórmulas y del código, ni en los textos que presentan el trabajo; los adjetivos y
adverbios valorativos tienen un techo en el paper que sólo baja y son cero en los volúmenes y en
la portada del repositorio. El detector se validó leyendo sus coincidencias: las primeras
«tu» y «ti» del paper estaban dentro de fórmulas, y las palabras francesas de la bibliografía
terminan en «-és»; las dos se excluyen.

## XXV. Las Capas: Cada Una Cita Sólo a la de Abajo

**La regla, del autor (2026-11-06).** El trabajo tiene cuatro capas, como un curso con niveles:

| Capa | Textos | Laboratorios |
|---|---|---|
| 1. Divulgación | notas para el público general (por escribir) | de divulgación |
| 2. Introductoria | los volúmenes de la serie | introductorios |
| 3. Académica | el paper | académicos |
| 4. Datos duros | Coq y el código | demostraciones y software real |

La guía es la arquitectura de software en capas. Una capa conoce sólo a la que tiene
inmediatamente debajo. Una capa inferior no sabe que existe una superior.

*   **Hacia abajo, un solo escalón.** Un volumen cita el paper, por id, y no cita teoremas ni
    archivos de Coq: eso es bajar dos capas. El paper cita Coq y el código.
*   **Nunca hacia arriba.** El paper no nombra la serie ni sus volúmenes. Un `.v` no nombra un
    volumen ni un resultado del paper. Que el paper nombre la serie fue una pregunta abierta hasta
    esta regla, que la contesta: no.
*   **Los laboratorios no son una capa.** Cada laboratorio pertenece a una capa y obedece su regla.
    Uno introductorio puede citar los volúmenes de su misma capa y el paper; uno académico, el
    paper y el código.
*   **La voz sigue a la capa.** La capa introductoria y la académica hablan en tercera persona
    (§XXIV). La voz de la divulgación se elige cuando se escriba esa capa. La segunda persona es la
    de los laboratorios.
*   **La refutación baja de a una capa.** Desde un volumen se llega al enunciado del paper, y desde
    el paper, por el Apéndice O, al teorema de Coq. Las tablas que unen dos capas viven en la de
    arriba.

*   **Cada página tiene su capa** (`layer` en `analysis/nav_map.py`). Los laboratorios hechos hasta
    hoy son académicos: cada uno está anclado a una sección del paper. Por eso la página de un
    volumen enlaza el laboratorio que corre su ejemplo (`VOLUME_LABS`), y el laboratorio no nombra
    el volumen. La página del paper enlaza sólo laboratorios de su capa o de abajo.
*   **Las tablas puente viven arriba.** Un volumen termina en «En el paper», que cita cada resultado
    por id; el teorema de Coq de ese resultado está en el Apéndice O. `coq/TEST_SUMMARY.md` y
    `coq/README.md` viven en la carpeta de Coq pero son documentos puente de la capa 3: pueden
    nombrar el paper y sus resultados, nunca un volumen. Un `.v` es capa 4 y no nombra ninguno de
    los dos (comité, ronda 3, 2026-11-07).
*   **Una frase que cruza capas usa cada palabra en el sentido de la capa de abajo.** La tesis del
    README decía «la derivada del acoplamiento», y en los volúmenes 1–2 «acoplamiento» es $\gamma$,
    así que la frase leía una derivada segunda. Toda palabra registrada en `TERMS`
    (`tests/test_series_symbols.py`) que aparezca en la tesis declara su sentido en
    `tests/test_thesis.py`, y ese sentido tiene que ser uno de los registrados. Una palabra que una
    capa define en negrita se registra en `TERMS`, aunque aparezca en un solo volumen.
*   **Un comentario de Coq describe la matemática**, no el paper. Los archivos que todavía nombran
    un resultado del paper están bajo un techo que sólo baja.

**Guarda.** `tests/test_layers.py`: una dirección por prueba, y cada una verificada sobre el árbol
anterior a la corrección (91 líneas de Coq en los volúmenes). Las violaciones del 2026-11-06 y cómo
se corrigieron están en `reviews/division/estrategia-editorial-2026-11-06.md`, §8.
