# Revisión multifrente 2026-09-24/25 — siete pasadas, y lo que encontraron

**Origen.** «review the whole paper looking for nonsense and contradictions», seguido de
«keep looking» y «read the full paper line by line». Siete revisores independientes con
contexto fresco, en dos tandas, más una pasada determinista de integridad hecha a mano.

**Estado:** todos los hallazgos verificados contra el archivo vivo antes de aplicarse; los
aplicados están marcados. No queda nada pendiente de esta revisión salvo lo que se dice al
final.

---

## Cobertura, y sus huecos

| tanda | frente | región | resultado |
|---|---|---|---|
| 1 | auto-demolición | todo el paper | 13 hallazgos, 8 descartados por ser alcance honesto |
| 1 | publicabilidad / estructura | todo el paper | veredicto + punch list |
| 1 | contradicciones | murió por límite de sesión → relanzado | 4 hallazgos |
| 1 | sobre-afirmaciones | murió por límite de sesión → relanzado | 5 hallazgos, parcial |
| 2 | §2–§4.4, §7, Ap. A–D, G | región no cubierta | 2 P1 + 7 P2 |
| 2 | Apéndice K entero | ~2.000 líneas no leídas | 2 P0 + 5 P1 |
| 2 | Ap. E, F, H, I, J, L.1–L.2, M | región no cubierta | 1 P0 + 3 P1 |
| — | integridad de texto | las 6.474 líneas, determinista | 2 defectos reales |

**Hueco declarado**: las dos primeras pasadas leyeron por prioridad, no línea por línea; la
cobertura exhaustiva se logró con chequeos deterministas, no con lectura.

---

## Lo más grave: tres cosas que el paper decía y que su propio material refutaba

### 1. El resumen concedía debilidad que el ledger desmiente

> «El resultado es el marco, no los teoremas. Cada resultado formal es, tomado por separado,
> elemental: álgebra lineal, juegos de dos personas, **aproximación estocástica importada**.»

Las tres partes son falsas contra §6.4. La fila K.14 es ⊢ y dice que la mitad Euler **deja de
ser hipótesis** —derivada de la constante Lipschitz ya declarada, sin Taylor, sobre un campo
deliberadamente **no derivable** donde la ruta clásica no puede ni enunciar $M_2$—, y K.12 la
llama «excepción **autocontenida**». La Proposición 14 necesitó el teorema espectral real más
uno combinatorio de emparejamiento. La Proposición 21 necesitó construir una librería de
Fourier-Walsh finito.

**Aplicado**: reemplazado por «Qué es nuevo», sin la concesión.

### 2. K.14 decía que un resultado suyo ⊢ no estaba mecanizado

> «Lo que queda a nivel de análisis, **no** mecanizado, es la otra mitad del Paso (ii) —el
> truncamiento de Euler, que **exige el teorema de Taylor**—»

Contradicho por su propia subsección 135 líneas antes, por la fila ⊢ del ledger, y por
`EulerTruncationFromLipschitz.v`, que existe **precisamente para eliminar Taylor** y lleva
adentro un testigo no derivable. **Aplicado**: reescrito.

### 3. Las tablas estaban rotas al renderizar

Dieciocho filas de nueve tablas llevaban `|` **sin escapar dentro de matemática**:
`$|\lambda|=1$` se parsea como **tres celdas**, `$\|W_q\|\|W_k\|\|W_v\|$` como **siete**.
Afectaba **siete filas del ledger §6.4** —la tabla que un árbitro revisa primero— y **cinco de
las tablas de falsabilidad de §5**.

**Aplicado**: dentro de matemática y sólo en filas de tabla, `\|`→`\Vert`, `|`→`\vert`. Después:
28/28 tablas consistentes, matemática cerrando en cada párrafo, total de `$` sin cambio (9.830).

**Ninguno de los cuatro revisores de contenido lo vio**, porque todos leían el contenido y
ninguno el formato. Un `awk -F'|' '{print NF}'` por tabla lo encuentra en un segundo.

---

## Contradicciones internas (4 confirmadas, 2 eran del mismo día)

- **§5 ítem 11** decía que la librería de Fourier-Walsh **se construyó** y, 37 líneas después,
  que **falta** — y su *Prescripción* apuntaba a esa infraestructura ya existente. Causa: el
  cierre llegó al ledger y no barrió sus citas. **Aplicado.**
- **§6.4** describía las Proposiciones 16/17/18 **en el orden equivocado** (16↔18), contra
  §1.1, §6.1 y los enunciados mismos. **Aplicado.**
- **Apéndice C** afirmaba **en negrita** que las dos rutas de inferencia activa **son** los dos
  términos de $S/C$ — **citando §4 como respaldo**, que es donde el paper dice que esa
  alineación *no* es limpia y «no hay que superponerlos». El paper contradiciéndose con un
  puntero adosado. **Aplicado.**
- **Apéndice C** llamaba «el único punto del espacio de parámetros» a lo que otras cuatro
  partes declaran un abierto (la Observación 8 lo dice en su propio título). **Aplicado.**

## Sobre-afirmaciones y números

- **§4.6 y Apéndice J**: «desvío de tasa 2–11 %», **falsado por una fila de su propia tabla**.
  Siete de ocho filas dan 1,7–10,5 %; la octava da **54,5 %** — y es la de **margen espectral
  más chico**, justo aquella sobre la que se apoya el titular de la sección. Recalculado
  independientemente desde `artifacts/lewin_sweep_lambda_prime.json`. **Aplicado**: se declara
  la fila y su mecanismo (el denominador colapsa cerca de la frontera; el residuo **absoluto**
  es del mismo orden que el de las demás), en vez de excluirla.
- **F.6**: el margen de conservadurismo sobre las 256 reglas elementales («1,96×–4,33×, media
  2,89×») **no tiene fuente regenerable** — ningún guión produce márgenes regla por regla,
  ningún artefacto los contiene, y el archivo fuente al que se atribuyen sólo tiene un chequeo
  de la Regla 110. Contradecía el cartel «todo número es regenerable» de la propia subsección.
  **Aplicado**: borrados; se conserva el 3,34× del Juego de la Vida, que sí regenera.
- **§7**: la última oración sustantiva del paper tenía el mecanismo **invertido** («por
  identificabilidad» donde todo el punto es la **no** identificabilidad). **Aplicado.**
- **K.13**: «universal en 36 mediciones» cuando el propio paréntesis dice que 12 son circulares
  por construcción. **Aplicado**: «las 24 no circulares».
- **Regalo de autoría**: §6.1 y L.4 cedían a Weinberger–Shayevitz la Proposición 21(ii)/(iii)
  sin declarar el delta — la forma mecanizada de (iii) es **cuantitativa** donde la de ellos es
  existencial. **Aplicado** en los dos sitios, incluido el enunciado de 21(iii).

## Huecos de aterrizaje en Apéndice K

- La **obstrucción de gauge** —⊢ en el ledger, y hace **no satisfacible** la hipótesis
  $\kappa_0>0$ del Teorema 1(i) sin *weight decay*— **no aparecía en ninguna** de las ~2.000
  líneas del apéndice que es dueño del Teorema 1. **Aplicado**: al cuadro de alcance, junto a
  K.1, como dos obstrucciones independientes.
- **K.12** («qué prueba este apéndice y qué no») no había absorbido **ninguno** de los dos
  resultados negativos del apéndice. **Aplicado.**
- **K.11** no decía que su protocolo es **vacuo sobre $F$** ($J\equiv0$ ⟹ siempre
  «degenerado»). **Aplicado.**
- **§6.2/K.2** decían que los tres regímenes del trilema LQ son teoremas de Routh-Hurwitz,
  cuando el de escape sólo probaba $\operatorname{tr}J<0$. **Arreglado en la raíz, no en la
  prosa**: se probó `regime_escape_spectral` en `SlowRuleGameLQ.v`, y la prosa quedó verdadera.

## Datos: dos violaciones de la regla del propio proyecto

CLAUDE.md dice «citar identificadores reales (DOIs, accesiones); nunca valores recordados».

- **Cero referencias de conectoma** en la bibliografía, con 8 artefactos y 2 guiones en disco.
  **Aplicado**: Winding y col. 2023 (doi:10.1126/science.add9330), Berg y col. 2026 / MaleCNS
  v1.0 (doi:10.1016/j.cell.2026.08.015, CC-BY), Cook y col. 2019
  (doi:10.1038/s41586-019-1352-7), tomados de las notas de procedencia de `data/raw/`.
  Bibliografía 154→157, renumerada 1..157 sin huecos.
- Los guiones de conectoma **no estaban** en Material suplementario, siendo la única afirmación
  con sustrato externo. **Aplicado**, con el alcance honesto del uso: el conectoma entra sólo
  como matriz de repertorio; no se predice ninguna observable del animal.

## Integridad de texto — chequeo determinista sobre las 6.474 líneas

Limpio: **cero** caracteres de control, cero TABs, delimitadores `\left`/`\right` balanceados,
matemática cerrando en **todos** los párrafos, sin saltos de nivel de encabezado, **cero**
referencias cruzadas colgadas (los 23 candidatos eran citas externas o subsecciones del
Apéndice H, que existen como etiquetas en negrita y no como `###`), **cero** oraciones
duplicadas entre las 1.674 de ≥12 palabras.

Defectuoso: las tablas (arriba) y **ocho rutas del Material suplementario que no resolvían**
—siete de ellas escritas ese mismo día con nombres de archivo pelados—. **Aplicado**: las 39
rutas son explícitas y las 39 existen.

---

## Lecciones que se llevaron a regla

- **`STYLE_GUIDE.md` §IX-bis** (nueva): *conservar toda oración que nombre lo que NO está
  probado; borrar toda oración que CALIFIQUE lo que sí lo está.* §IX ya prohibía que el
  documento suene más inseguro de lo que su matemática es, pero acotaba la regla a **símbolos y
  cautelas**; faltaba el registro del **mérito**, que es donde más daño hacía — cinco de los
  seis peores sitios estaban en §6.1, la sección de contribuciones.
- **Validar el detector antes de contar** (§XII, reforzado): de 30 apariciones de «elemental»,
  **24 eran el término técnico legítimo** (autómata celular elemental, función simétrica
  elemental). Reportar «30 instancias» habría sido un número correcto con lectura falsa.
- **Para integridad de formato, un chequeo determinista gana a cualquier número de lectores
  cuidadosos.** Siete revisores de alto esfuerzo no vieron las tablas rotas.
- **Y una lección que sólo vive en un review no se vuelve a correr.** La de arriba pasó a
  guarda —`tests/test_markdown_tables_are_wellformed.py`, con registro en
  `tests/known-broken-tables.txt`—, y al automatizarla apareció lo que la pasada a mano no
  había mirado: el mismo defecto estaba en **`coq/TEST_SUMMARY.md` (60 filas)** y en
  **`sources/coq-verification-table.md` (45 filas)**, es decir en las dos tablas que
  **registran qué está demostrado**. Arreglar sólo el paper habría dejado el defecto
  exactamente donde más caro sale: `retraction-must-reach-every-table`, otra vez. Total del
  barrido: 406 escapes de `|`, seis filas sin celda de cierre y cinco tablas más en
  `PLAN.md` y `sources/`. La guarda se verificó **no vacua** inyectando el defecto real
  (`$|S|$` en una fila del registro) y viéndola fallar.

## Lo que queda abierto de esta revisión

Nada aplicable.

**La fila corrupta de `coq/TEST_SUMMARY.md` se reconstruyó el 2026-09-25**, que era lo que
pedía: no arreglar los caracteres de control —eso la habría dejado corrupta silenciando el
detector— sino rehacer el enunciado desde el `.v`. La corrupción era de escapes de Python no
crudo (`\alpha`→BEL, `\theta`/`\tanh`→TAB, `\rho`→CR, que además partía la fila en tres
líneas) y se había comido la cláusula de los dos cocientes normalizados, reescrita desde
`cociente_atomo_impar`/`cociente_atomo_par`. La misma pasada quitó de esa fila el alcance
**ya falso** («el ensamblaje sobre el cubo sigue ∅»), cerrado el día anterior. Hoy el repo
tiene **cero** TABs y cero caracteres de control en `.md`.

Queda **deliberadamente sin tocar** `coq/theories_native/CubeNoiseOperatorGeneralN.v`
(trabajo vivo de otra sesión: cierra la Proposición 21(i) en la convención mathcomp), y en
`tests/known-broken-tables.txt` quedan nueve reviews fechados de julio/agosto con tablas
rotas — registro histórico, congelado por la guarda para que no crezca.
