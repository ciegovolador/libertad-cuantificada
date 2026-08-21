src: transcripción externa (usuario, sesión de exploración ELI5, no de este proyecto)
title: Word2Vec → Wittgenstein/Firth → BERT/Agentes → Complejidad Económica/Levenshtein → Conway/Wolfram
o/: pegado por el usuario, 2026-07-30 — NO editado, NO reformateado; ver abajo para el
     texto completo tal como se recibió. Pendiente de integración (source-integration).

# Nota de estatus

Este archivo es una **transcripción cruda**, pegada por el usuario en el chat, de una
exploración externa ELI5 encadenada en varios turnos: (1) qué es Word2Vec, (2) su
relación con la filosofía del lenguaje de Wittgenstein (*Investigaciones filosóficas*,
1953, "el significado es el uso"), (3) la cadena Firth ("se conoce una palabra por la
compañía que mantiene") → BERT → agentes de IA, (4) la relación de BERT con complejidad
económica (Hidalgo–Hausmann) y distancia de Levenshtein, (5) una revisión organizada de
todo lo anterior buscando conexiones de 2do/3er orden, y (6) la conexión con las reglas
de Conway/Wolfram (autómatas celulares, *Game of Life*).

**Todavía no se aplicó el proceso de integración de fuentes** (`.claude/skills/source-integration/SKILL.md`)
— no se buscaron conexiones perdidas contra `sources/` existente, no se verificó rigor,
no se aplicó nada a `manuscript/paper.md`. Este archivo es sólo el material crudo,
guardado tal como llegó, para que el proceso de integración parta de un texto fijo y
citable (no de un mensaje de chat que se pierde en el historial).

---

## Texto completo (crudo, sin editar)

### Turno 1: eli5word2vec

[texto del usuario sobre Word2Vec — mapa de palabras, aprendizaje por contexto
("fill in the blank" / "guess the neighbors"), aritmética de vectores
(King−Man+Woman=Queen) — ver el mensaje original del usuario en esta conversación para
el texto íntegro; resumen: Word2Vec convierte palabras en vectores numéricos tales que
la distancia geométrica codifica similitud semántica, aprendida por co-ocurrencia en
texto masivo.]

### Turno 2: relate with wittgenstein

[texto del usuario relacionando Word2Vec con Wittgenstein — "el significado de una
palabra es su uso en el lenguaje" (*Investigaciones filosóficas*, 1953); Word2Vec no
tiene diccionario, aprende el significado puramente por el uso observado; "juegos de
lenguaje" ↔ ventana de contexto deslizante; diferencias: alcance de "uso" (Word2Vec =
sólo texto; Wittgenstein = acción humana, cultura, "formas de vida"), y polisemia
(Word2Vec da un vector fijo por palabra; Wittgenstein ya notaba que "banco" juega
distintos "juegos" según el contexto — resuelto después por BERT). Cita a Firth: "se
conoce una palabra por la compañía que mantiene".]

### Turno 3: expand on firth and bert, and scope of use in relation with agents

[texto del usuario: Firth y la semántica distribucional (1950s) — la similitud
semántica es similitud distribucional; limitación Firthiana de Word2Vec (vector único,
estático, promedia todos los sentidos de una palabra polisémica); BERT (2018,
Google) resuelve esto con *embeddings* contextuales dinámicos vía atención bidireccional
— "banco" no tiene identidad fija hasta que se rodea de su "compañía"; tabla de alcance
de "contexto/uso" creciente: Word2Vec (±5 palabras) → BERT (oración/pasaje completo) →
LLMs (documentos/código/chat multi-turno) → Agentes de IA (herramientas, APIs, UI,
entornos, metas físicas); conexión con "formas de vida" (*Lebensform*) de Wittgenstein —
los modelos de lenguaje puro sufren el "problema del anclaje" (*grounding problem*):
saben cómo se relacionan las palabras entre sí, no cómo se relacionan con causa y efecto
en el mundo real; los agentes de IA cierran esa brecha vía uso de herramientas,
percepción del entorno, y bucles de intención-acción.]

### Turno 4: relate bert with economic complexity and levenshtein distance

[texto del usuario: tres nociones de "distancia" — Levenshtein (distancia sintáctica,
mínimo de ediciones de caracteres, ignora significado — "kitten"→"sitting"), BERT
(distancia semántica en contexto, alta dimensión, ignora ortografía), Complejidad
Económica (distancia de capacidad — Hausmann–Hidalgo, "Product Space": productos están
"cerca" si los países que exportan el producto A también exportan frecuentemente el
producto B); puente conceptual: Levenshtein mide costo de edición estructural, BERT mide
distancia semántica contextual, Complejidad Económica mide probabilidad de conocimiento
productivo compartido; tabla comparativa completa de qué mide cada métrica y qué se le
escapa a cada una; experimento mental: Levenshtein limpia datos (typos), BERT lee texto
de política comercial, Complejidad Económica calcula potencial estructural de un país
para pasar de ensamblar electrónica de consumo a fabricar dispositivos médicos.]

### Turno 5: review this whole convo, expand it eli5 organize, look for hidden connection 2nd and 3rd order

[texto del usuario: tabla ELI5 de "7 pilares" (Levenshtein, Word2Vec, Wittgenstein,
Firth, BERT, Agentes de IA, Complejidad Económica); conexiones de 2do orden — expansión
de la "ventana de contexto" (Word2Vec ±5 palabras → BERT documento completo → Agentes:
herramientas/bases de datos/entornos físicos/cadenas de suministro); "el Product Space
ES un espacio de vectores de palabras" (productos co-exportados ↔ palabras co-ocurrentes);
"costo de edición estructural vs. distancia de transformación económica" (Levenshtein
↔ cuánto re-herramentaje necesita un país para pasar de textiles a microchips);
conexiones de 3er orden — "el principio universal de co-ocurrencia distribucional"
(lingüística: Firth/BERT: palabras definidas por texto circundante; genómica: genes que
se activan juntos comparten vías funcionales; macroeconomía: industrias que aparecen
juntas comparten conocimiento técnico tácito — "no hace falta entender la esencia
interna de un objeto, sólo observar su red de relaciones"); "la muerte de las categorías
estáticas" (diccionarios/PBI = definiciones aisladas, fallan cuando el sistema se vuelve
complejo — la riqueza de un país no es su PBI total, es la geometría de su red de
capacidades); "los agentes de IA completan la 'forma de vida' de Wittgenstein" (el
lenguaje sin acción real es sólo un juego vacío — los agentes de IA cierran el problema
del anclaje).]

### Turno 6: both, can you relate with conway/wolfram rules on game of life

[texto del usuario: cuatro puentes — (1) la regla de Firth/Word2Vec ("se conoce una
palabra por su compañía") ES la regla de vecindad de Conway (una célula vive/muere según
sus 3 vecinos, sin "saber" qué es un planeador o un bloque, exactamente como Word2Vec no
sabe qué es un perro, sólo cuenta vecinos); (2) Levenshtein vs. BERT como forma vs.
significado (dos grillas con la misma nave espacial desplazada un píxel: Levenshtein las
ve completamente distintas —casi ningún píxel coincide—, BERT/una IA semántica reconoce
"son la misma nave", igual que reconoce que "banco" y "institución financiera" significan
lo mismo sin compartir letras); (3) Complejidad Económica como "la capacidad de
construir" (una grilla con pocas células aisladas se estanca —igual que un país de sólo
materias primas—; una grilla con un clúster denso y diverso genera patrones
autorreplicantes complejos —igual que un país con manufactura+educación+tecnología
interconectadas—, la complejidad exige la mezcla inicial correcta de partes que
interactúan); (4) Wittgenstein/Agentes como "el problema del anclaje" (un planeador
pausado son sólo cinco puntos sin significado; en movimiento, choca, destruye, construye
— los LLM base son la grilla pausada, los agentes de IA son la grilla en movimiento, que
usa las palabras/estructuras como herramientas para cambiar el entorno). Se generó
además un simulador interactivo de Conway (fuera de alcance de este archivo — es un
artefacto de la sesión externa, no parte del texto a integrar).]

---

## Qué NO es este archivo

- No es una fuente académica citable por sí misma (es una transcripción de una
  conversación de exploración, con afirmaciones de nivel ELI5 —correctas en espíritu,
  no todas con la precisión técnica que este proyecto exige antes de citar en
  `manuscript/paper.md`—). Cualquier cita real (Wittgenstein 1953, Firth, Hausmann y
  Hidalgo, Devlin et al. 2018 para BERT, Mikolov et al. 2013 para Word2Vec, Levenshtein
  1966) debe verificarse contra la fuente primaria antes de usarse, no tomarse de este
  resumen de segunda mano.
- No se afirma que las "conexiones de 2do/3er orden" ya descritas arriba (co-ocurrencia
  universal, muerte de categorías estáticas, agentes completan la forma de vida) sean
  correctas o aplicables a este proyecto tal como están — eso es exactamente lo que el
  proceso de integración de fuentes debe evaluar, no asumir.

---

## 1. Integración de fuentes (Claude Code, 2026-07-30)

Aplicado `.claude/skills/source-integration/SKILL.md`, paso por paso. **Resultado
global: casi todo el material ya está en el proyecto, en forma más rigurosa (varias
piezas Coq-verificadas); un solo candidato sobrevive el filtro, y es una nota
bibliográfica menor, no una conexión nueva.** Es un desenlace "revisado, filtrado, nada
nuevo" — legítimo por la convención del proyecto, no un fracaso.

### 1.1 Qué revisé (paso 1–2: dónde aterriza cada pilar)

| Pilar de la fuente | Ya en el proyecto | Estatus |
|---|---|---|
| Word2Vec (embeddings) | `NUCLEO.md §0` ("S se cuantifica"), Concordancia (`bibliografia.md §21`), Mikolov 2013 (`bibliografia.md §198`) | **presente** |
| Wittgenstein "significado = uso" | `NUCLEO.md §0` ("puente simbólico"), `godel-lagrange-wittgenstein.md §2`, `paper.md:1154–1157`, `calculo-lambda.md §6` (dualidad `S`/`C` dato-función); Wittgenstein 1953 + Bender–Koller 2020 en biblio | **presente, con el matiz epistémico exacto** |
| Firth "compañía que mantiene" | La **hipótesis distribucional** ya se usa (`paper.md:1156`, `NUCLEO.md §0`, `godel-lagrange §2`) pero **Firth nunca se nombra** y no tiene entrada en `bibliografia.md` | **hueco de cita — único candidato** |
| BERT (embeddings contextuales, polisemia) | El mecanismo (`b=ΣwᵢVᵢ` vía softmax = conducta dependiente del contexto, "no una etiqueta", `NUCLEO.md §1`) ya es atención contextual (Vaswani 2017). BERT/Devlin no está citado. | **redundante con Vaswani** |
| Agentes / *grounding* / *form of life* | `NUCLEO.md §0` (`C`=tool-calling/harness = ruta de acción); Bender–Koller 2020 **es** la cita del problema de anclaje (forma ≠ significado) | **presente** |
| Complejidad económica (Product Space) | `complejidad-combinatoria.md` (archivo entero), `NUCLEO.md §10`, Hidalgo–Hausmann 2009 | **presente, más riguroso** |
| Levenshtein | `complejidad-combinatoria.md §8–§11`, Apéndice H.9 (corregido 2026-08-19, decía "J.9" — Apéndice J ya no existe, fusionado a H), `LevenshteinHammingBound.v`, `automatas-celulares.md §6b` (lema de traslación `d_L≤2δ`, ⊢) | **presente, mucho más riguroso** |
| Conway/Wolfram | `NUCLEO.md §8`, Apéndice F, `automatas-celulares.md`, `aprendisaje-reglas-conway.md`, `wolfram-games-between-programs.md`, `Bisimulation.v` | **presente, Coq-verificado** |

### 1.2 Paso 3 (pase creativo) y paso 4 (filtro riguroso)

Candidatos generados y su veredicto contra las definiciones reales (leídas, no
recordadas):

- **(A) Firth 1957 como cita primaria de la hipótesis distribucional ya invocada.**
  **SOBREVIVE**, pero como refinamiento bibliográfico, no como conexión nueva. El paper
  (`:1155–1156`) dice literalmente "vía la hipótesis distribucional" sin atribución. El
  eslogan "you shall know a word by the company it keeps" es de Firth (1957, *A synopsis
  of linguistic theory*); la hipótesis distribucional *stricto sensu* suele atribuirse a
  Harris (1954, *Distributional structure*). Es una cita faltante de algo ya en uso —
  categoría bibliográfica, sin riesgo de conflación de variables. Ver 1.4.

- **(B) BERT/Devlin 2018 como cita de embeddings contextuales.** **RECHAZADO por
  redundante.** El puente polisemia→contexto ("banco" no tiene identidad fija hasta que
  lo rodea su compañía) ya es la posición del proyecto: la conducta `b` es un vector de
  transformación *dependiente del contexto*, "no una etiqueta" (`NUCLEO.md §1`). El
  mecanismo es atención (Vaswani 2017, ya citado); BERT es la misma familia. Añadirlo no
  aporta objeto nuevo, sólo una segunda cita del mismo mecanismo.

- **(C) "Principio universal de co-ocurrencia" (lingüística = genómica = economía = IA).**
  **RECHAZADO** — es exactamente el patrón cross-domain apelativo-pero-superficial contra
  el que el proyecto ya se quemó. La versión disciplinada ya existe: la **complejidad
  combinatoria** (`NUCLEO.md §10`, `complejidad-combinatoria.md`) es la abstracción, y el
  proyecto trata cada dominio como **instancia**, no como identidad — cita textual:
  *"El término del proyecto es combinatoria; 'económica' es sólo la instancia sobre `C`."*
  La fuente hace la afirmación **más fuerte** (una identidad entre dominios); fusionarlos
  repetiría el error de `retracted-findings/gyroscopic-stabilization-named-theorem.md`
  (mismo fenómeno cualitativo, no el mismo objeto). La genómica sería a lo sumo otra
  instancia; el proyecto ya tiene suficientes (economía, AC, *life2vec*).

- **(D) Word2Vec estático → BERT contextual como motivo para usar atención.**
  **RECHAZADO por redundante.** El proyecto ya fue directo a la atención (contextual)
  como realización de `S`; word2vec se cita sólo para "`S` es cuantificable como
  vectores", no como mecanismo. La progresión estático→contextual ya está resuelta
  implícitamente.

- **(E) "Los agentes completan la forma de vida" / anclaje.** **RECHAZADO por redundante
  y, si se escribe, contraproducente.** El anclaje ya está: `C`=capacidades/harness es la
  ruta de acción, y Bender–Koller 2020 es su límite declarado. Escribir "los agentes
  cierran el *grounding*" **debilitaría** la salvedad del paper (`:1157`), que
  deliberadamente resiste leer atención = significado.

- **(F) Los cuatro puentes Conway de la fuente (Turno 6).** **RECHAZADOS los cuatro por
  redundantes**, todos con contraparte más nítida ya en el proyecto:
  - Puente 1 (regla de Firth = regla de vecindad): = el puente **exacto** `S`=regla,
    `C`=forma, AC=`(V·N)/C` a `T→0` (`NUCLEO.md §8`), más Kripke/subdeterminación
    (`godel-lagrange §1`).
  - Puente 2 (Levenshtein vs BERT = forma vs significado, "misma nave un píxel
    desplazado"): = `automatas-celulares.md §6b`, **lema de traslación demostrado**
    (`d_L(x_t,x_{t+τ})≤2δ`, independiente del tamaño; Hamming castiga la locomoción,
    Levenshtein la tolera) — muy por encima del gesto ELI5. El proyecto usa Levenshtein
    (sensible al orden) *a propósito*, como lectura discreta de la identidad `λ'`, no un
    "reconocedor semántico".
  - Puente 3 (complejidad económica = capacidad de construir): = `NUCLEO.md §10` +
    entropía ≠ complejidad + borde del caos (Clase 4).
  - Puente 4 (glider pausado vs en movimiento = anclaje): = (E).

### 1.3 El fallo a vigilar, explícito

La "muerte de las categorías estáticas" y el "principio universal de co-ocurrencia" son
retórica satisfactoria pero no un objeto estructural nuevo. El proyecto ya tiene la
distinción correcta y la mantiene con disciplina (instancia vs. abstracción; forma ≠
significado, Bender–Koller). Ningún puente de esta fuente pasa el criterio de "mismo
objeto estructural, no sólo suena parecido".

### 1.4 Paso 6 — clasificación de lo que sobrevive

- **(A) Firth — `integrate`, menor, propuesto no aplicado.** No toco `manuscript/paper.md`
  ni `bibliografia.md` (restricción de la tarea: sólo este archivo). Propuesta:
  1. **`bibliografia.md`** (§15/§18, junto a Wittgenstein/Kripke): añadir entrada
     `[bg] Firth 1957` — Firth, J. R. (1957). *A synopsis of linguistic theory,
     1930–1955*. En *Studies in Linguistic Analysis* (pp. 1–32). Oxford: Blackwell.
     (Opcional, si se quiere la atribución de la hipótesis propiamente dicha: Harris, Z.
     (1954). Distributional structure. *Word*, 10(2–3), 146–162.)
  2. **`paper.md:1156`** (opcional, cosmético): `"vía la hipótesis distribucional"` →
     `"vía la hipótesis distribucional (Firth, 1957)"`. Sólo si el proyecto quiere nombrar
     la fuente del eslogan ya en uso; no cambia ningún resultado.
  - ⚠ Es lo único que roza el paper, y es una atribución, no una idea nueva. Requiere
    aprobación explícita antes de aplicarse (convención del proyecto).

- **Todo lo demás — sin acción.** Redundante con trabajo existente más riguroso, o
  rechazado por el filtro (paso 4). Paso 5 (Coq) no aplica: la fuente no trae `.v`.

**Cierre.** Esta transcripción es un buen mapa ELI5 de siete temas que el proyecto ya
trabajó en profundidad e independientemente; su valor es pedagógico/expositivo, no de
contenido nuevo citable. La única deuda real que expone es el nombre de Firth detrás de
una cita ya usada. Nada más se propone para `manuscript/paper.md`.

---

## 2. Segunda pasada, tarea acotada: ¿el paper dice *por qué* `S` es medible? (Claude Code, 2026-07-30)

Esta pasada **no** repite el audit de la §1 (¿hay conexión matemática nueva? — no la hay,
y eso sigue en pie). Pregunta otra cosa, más estrecha, que el usuario planteó: **la
exposición del propio `paper.md` sobre *por qué* la subjetividad `S` puede volverse un
número, ¿es tan explícita como lo que las notas internas del proyecto ya entienden con
claridad?** Leí (no recordé): Resumen (`paper.md:8–82`), §2.1 completo (`:115–187`,
Definición 1/2 y `S=V·N`), la nota "puente simbólico" (`:1154–1157`), `NUCLEO.md §0`
(líneas 29–35), STYLE_GUIDE §VI–IX, y la lista de referencias de `paper.md`.

### 2.1 Veredicto directo: **sí, hay una mejora real y es exactamente la que el usuario señala.**

No es fabricar un cambio. El hecho concreto:

- **§2.1 introduce `S=V·N` sin ancla de medibilidad.** Su ancla de Capa 1 (`:117–129`) es
  vocabulario de Lewin (espacio vital, contemporaneidad, valencia, barrera) más la lectura
  "`S`=informacional / `C`=sustrato físico". Afirma `S=V·N` y salta a la identidad de
  atención (Definición 1/2, Observación 1). **En ningún punto responde la pregunta que un
  lector no técnico sostiene en la cabeza al ver "subjetividad = un vector": ¿cómo puede
  algo tan blando como "lo que algo vale para alguien según lo que necesita" volverse un
  número con el que se opera?** Esa es precisamente la clase de "ancla intuitiva" que
  STYLE_GUIDE §VII exige por sección mayor —"una analogía o pregunta concreta"— y §VI
  celebra (el gancho tipo "attention"). §2.1 es la sección que debería tenerla y no la tiene.

- **El único lugar del paper que toca el puente de medibilidad es `:1154–1157`, y lo hace
  sólo en negativo**: "El puente simbólico tiene un **límite** declarado". Nombra
  Wittgenstein 1953, la hipótesis distribucional y Bender–Koller 2020 —la **cautela**— pero
  nunca enuncia el movimiento constructivo positivo (poner valor/necesidad como puntos en
  un espacio) ni nombra *word2vec*. El paper pone la salvedad de un puente que su prosa
  **nunca construyó**: quien llega a §5 lee "el puente simbólico" y debe reconstruir de qué
  puente se habla, porque §2.1 no lo tendió.

- **`NUCLEO.md §0` sí tiene las dos mitades; `paper.md` sólo tiene la cautela.** Línea 31:
  *"`S` se cuantifica — los embeddings (word2vec) miden valor y necesidad como vectores: la
  subjetividad hecha número (por eso importan)"*; línea 32 enmarca el significado-como-uso
  como *"lo que autoriza cuantificar `S`"*. Es decir: la nota interna tiene la afirmación
  **constructiva** *y* la salvedad; el paper heredó sólo la salvedad. En este punto exacto,
  el framing interno **es** más claro/explícito que la prosa del paper. El usuario tiene razón.

Esto **no** contradice la §1: allí se rechazó word2vec como *objeto estructural nuevo*
(correcto, no lo hay); la propia §1 ya clasificó el valor de esta fuente como
"pedagógico/expositivo". Esta pasada actúa exactamente sobre ese registro expositivo, sin
tocar el veredicto de contenido.

### 2.2 Texto propuesto (no aplicado — sólo propuesta)

**Ubicación:** §2.1, **inserción** de un párrafo-ancla de Capa 1 **después de la línea 129
y antes del bloque de la Definición 1 (`:131`)**. Se inserta, no se reescribe: el ancla de
Lewin existente queda, y la Definición 1 queda limpia (STYLE_GUIDE §IX: el enunciado no es
el lugar del descargo). **No se toca `:1154–1157`** — la cautela sigue teniendo un solo
hogar (§IX: "un símbolo, una nota, un lugar"); ahora remite a un puente que §2.1 sí tendió.

Texto (español, voz del paper, con lead-in en negrita como el resto de §2.1):

> **¿Cómo puede la subjetividad ser un número?** La subjetividad parece lo menos
> cuantificable —"lo que algo vale para alguien según lo que necesita" no trae unidades—.
> La salida es la misma jugada que hizo *word2vec* (Mikolov et al., 2013) con el
> significado de las palabras: en vez de definir el valor por dentro, se lo coloca como un
> **punto en un espacio** y se deja que la geometría —distancia y proyección entre
> puntos— haga las veces de "cuánto se parece esto a lo que hace falta". Aquí $N$, $C_i$ y
> $V_i$ son esos puntos, y la afinidad $\langle N, C_i\rangle$ es la proyección de la
> necesidad sobre cada condición: eso es lo que vuelve operable a $S=V\cdot N$ —no una
> teoría de lo que el valor *es*, sino una representación con la que se puede computar—.
> Que la geometría deje *operar* con el valor no dice que *capture* su significado; ese
> límite se retoma en §5.

Por qué es más claro sin sobre-afirmar: da la respuesta operativa concreta ("es la jugada
de word2vec: puntos en un espacio, geometría en lugar de esencia") que hoy falta; ata el
ancla a los símbolos reales ($N$, $C_i$, $V_i$, $\langle N,C_i\rangle$) ya definidos abajo;
y la última frase **preserva** la cautela de Bender–Koller (operar ≠ capturar significado)
en vez de ablandarla, apuntando a §5 en lugar de duplicar la nota. El claim queda en su
versión defendible y estrecha: los embeddings son el **movimiento de ingeniería** que da a
"valor según necesidad" una representación vectorial computable, no que los vectores
capturen el significado.

### 2.3 Cita: Mikolov et al. 2013 — **ya está en `bibliografia.md`, pero NO en la lista de referencias de `paper.md`.**

- `bibliografia.md §198` ya tiene la entrada word2vec (Mikolov 2013a/b). **No** hace falta
  entrada nueva ahí.
- **Pero la lista numerada de `paper.md` (`:3340–3467`) no incluye a Mikolov** (salta de
  Mescheder #75 a Milner #76). El paper es autocontenido con su propia lista, así que
  aplicar el texto de 2.2 —que nombra "Mikolov et al., 2013" en el cuerpo— **exige agregar
  la entrada a `paper.md`**, en orden alfabético entre #75 (Mescheder) y #76 (Milner),
  renumerando #76–#116. Las citas del cuerpo son autor-año, así que no cambian. Entrada exacta:

  > Mikolov, T., Chen, K., Corrado, G. y Dean, J. (2013). Efficient estimation of word
  > representations in vector space. arXiv:1301.3781.

### 2.4 Estatus

Propuesta, **no aplicada**. No se editó `paper.md`, `NUCLEO.md` ni `bibliografia.md`
(restricción de la tarea; decisión humana). Requiere aprobación explícita (convención del
proyecto). Es una mejora expositiva de una comprensión que el proyecto **ya tiene** — no un
resultado nuevo, no un ablandamiento de la cautela existente.
