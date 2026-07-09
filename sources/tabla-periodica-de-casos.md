src: síntesis (sesión de diseño)
title: Tabla periódica de sistemas acoplados por reglas — un mapa epistémico
o/: Claude Code

# Tabla periódica de sistemas acoplados por reglas

Un mapa **general e independiente de la teoría `(V·N)/C`**: clasifica los sistemas de agentes
que evolucionan por reglas, y en cada celda marca **nuestro estado de conocimiento** —qué se
**demuestra**, qué se **conjetura**, qué es **heurística**, qué es **vacío** (por descubrir)—.
Como la tabla de Mendeléiev, los **huecos** son el punto: predicen dónde falta trabajo. La
teoría del proyecto entra sólo al final, como **una** interpretación sobre este mapa (§4).

**Relación con `tabla-periodica-extensiva.md`.** Esta nota es la vista **gruesa**: dos ejes
binarios (`2×2`), cuatro columnas. `tabla-periodica-extensiva.md` es la vista **fina**: tres
ejes (`2×2×2`, con el eje discreto/continuo desdoblado en bloques A/B) y seis columnas —
estrictamente más fina, no una segunda opinión (cada columna de aquí se abre ahí en dos: filo
→ ciclo + complejidad-marginal, expansión → caos-acotado + escape). El paper usa el esquema
**fino** (§5.2–§5.3 reproduce el Bloque A/B de `extensiva` casi literalmente); esta tabla se
mantiene como resumen de un vistazo, no como una clasificación alternativa. Para cualquier
detalle —argumento de `Λ`/`|λ|`, notas por celda, fuentes— ir directo a `extensiva`.

## 0. Marcas epistémicas

| marca | significado |
|---|---|
| **⊢** | **demostrable** — teorema o hecho establecido (con referencia) |
| **~** | **conjetura** — plausible, **no** probado |
| **≈** | **heurística / analogía** — alineación, no equivalencia |
| **∅** | **vacío** — no explorado; hueco reservado para hallazgos futuros |

**Una marca por afirmación**: si una celda lleva varias marcas, etiquetan **afirmaciones
distintas** (un hecho ⊢ junto a una conjetura ~), separadas en el texto de la celda o su nota.

## 1. Construcción desde el suelo

Objeto mínimo: un **estado** `x` y una **regla** `φ` con `x_{t+1} = φ(x_t)`. Tres preguntas
—dos sobre la regla, una sobre la dinámica— generan los ejes. Nada de esto usa `S/C`.

**Eje A — ¿la regla es estática o adaptativa?**
`φ` fija (sistema **autónomo**) vs `φ_t` que cambia (**no-autónomo**; requiere una meta-regla
`φ_{t+1}=Ψ(·)`).

**Eje B — ¿una regla o varias (agentes)?**
**homogénea**: una regla para todos (`φ_P=φ_E`) vs **heterogénea**: reglas distintas
(`φ_P≠φ_E`) sobre un sustrato compartido.

`A × B` = **cuatro estructuras de regla** (las filas).

**Eje C — el régimen dinámico, con el objeto riguroso correcto (las columnas).**
El régimen se mide por el **exponente de Lyapunov máximo `Λ`** (Oseledets), válido para
sistemas **no lineales**; en el caso **lineal** se especializa al radio espectral `ρ=máx|λ|`
(con `Λ = ln ρ` **sólo en un punto fijo hiperbólico**, `ρ≠1`; en el filo la linealización es
inconcluyente — ver `tabla-periodica-extensiva.md` §4).

El **signo** de `Λ` da tres regiones, pero la **continuación** no es tricótoma: los dos
**extremos degenerados** son las **dos muertes** de §4 del paper, y con ellos son **cuatro**
columnas (ordenadas por `|λ|`, la lectura lineal de la continuación; `Λ` es el análogo no
lineal):

- **aniquilación** — `|λ|=0` (`Λ→−∞`): colapso total (`E p = 0`) → `</s>`. *(Clase 1: se
  apaga a homogéneo.)*
- **absorción** — `0<|λ|<1` (`Λ<0`): contrae a un atractor no trivial → **socialización**
  (converge al modo del otro). *(Clase 2 fijo.)*
- **filo** — `|λ|=1` (`Λ=0`): preservación → **continuación / vida**, el **juego infinito**
  ("libertad de seguir"). *(Clase 2 periódica —lineal— y Clase 4 borde —no lineal—.)*
- **expansión** — `|λ|>1` (`Λ>0`): amplificación. Dos destinos distintos que `Λ` **no**
  separa: **caos acotado** (atractor aperiódico; Clase 3, p. ej. regla 30) y **escape no
  acotado** (crecimiento sin cota → Reina Roja → `</s>`). Los separa la **acotación** de la
  trayectoria. Sólo el escape es muerte; un AC de alfabeto acotado **no puede** explotar en
  magnitud, así que en el bloque discreto esta columna sólo contiene caos acotado.

> ⚠ **Por qué 4 y no 3.** El *signo* de `Λ` es tricótomo, pero los **dos extremos** —`|λ|=0`
> (disolución) y `|λ|→∞` (explosión)— son **ambos `</s>`** (muerte), y **sólo el filo `|λ|=1`
> es vida**: un filo con muerte a los dos lados (paper §4). Meter `|λ|=0` dentro de "ordenado"
> ocultaba **una de las dos muertes**; por eso la columna se abre en cuatro. (Esto vale en el
> nivel **lineal**, donde `|λ|>1` implica escape; en el no lineal la expansión **acotada**
> —el caos— no es muerte.)

> ⚠ **Rigor (no repetir el error).** `Λ` y `|λ|` **guían, no particionan** el eje —no
> confundirlos, y no leer `Λ=0`/`|λ|=1` como frontera exacta de cada destino. Un solo
> lugar tiene el argumento completo, con tabla y contraejemplo, para no repetirlo aquí:
> `tabla-periodica-extensiva.md` §1 y §4 (cf. `paper.md` Ap. B).

> ⚠ **Eje independiente, no dinámico:** el **crecimiento de soporte/población** (¿crece la
> extensión del patrón?). Un cañón de gliders es **ordenado** (`Λ≈0`) con población **no
> acotada**: crecer en extensión **no** es `Λ>0`. Se anota, no se tabula como columna.

## 2. La tabla

Contenido = ejemplo canónico (independiente de la teoría). Marca = estado epistémico.
**`</s>`** = muerte (aniquilación siempre; expansión **sólo si escapa** — el caos acotado no).

| estructura de la regla ↓ \ continuación → | **aniquilación**<br>`\|λ\|=0` · `</s>` | **absorción**<br>`0<\|λ\|<1` | **filo · vida**<br>`\|λ\|=1` | **expansión**<br>`Λ>0` · `</s>` **si escapa** |
|---|---|---|---|---|
| **A1 · estática · homogénea**<br>(1 regla fija — Conway) | Clase 1: se apaga a homogéneo **⊢** | Clase 2 fijo: still-life converge **⊢** | Clase 4 (regla 110, *Life*) / Clase 2 oscilador. 110 universal **⊢** (Cook 2004); "borde↔cómputo" **~≈** (Langton; objetado, Mitchell+ 1993). ⚠ `\|λ\|=1` necesaria no suficiente | Clase 3 (regla 30): **caos acotado** — `Λ>0` medido **≈**; aperiodicidad **~** (abierto, Wolfram). Explosión de magnitud **imposible** (alfabeto acotado): **no** es `</s>` |
| **A2 · estática · heterogénea**<br>(reglas fijas distintas) | una regla **borra** al patrón de la otra **∅** | patrón capturado por la regla ajena **∅** | glider que **sobrevive** cruzando reglas **∅**; ciclos en AC **híbrido** (p. ej. 90/150) **≈** | dinámica desordenada en AC **no uniforme** **≈**; la **interfaz espacial** de dos reglas **∅** &nbsp;·&nbsp; *(la reducción **escalar** —curva `u(v)`, `γ`— sí está: Prop. 2 **⊢**)* |
| **A3 · adaptativa · homogénea**<br>(1 regla que cambia = barrido) | extremo del barrido → orden congelado / muerte **⊢** | fase ordenada del barrido **⊢** (bifurcaciones) | doblaje de periodo → caos **⊢** (Feigenbaum, mapa logístico; inicio del caos `Λ=0` probado: Lanford 1982); barrido `λ_L` de un AC → "borde del caos" **≈/~** (Langton) | fase caótica del barrido **⊢** |
| **A4 · adaptativa · heterogénea**<br>(reglas distintas que co-cambian) | una regla **absorbe/mata** a la otra **∅** | co-adaptación → una **domina** (punto fijo) **~ ∅** | co-adaptación **estable** (¿equilibrio? Nash) **~**; ejemplares **evolutivos** discretos **≈** (Mitchell+ 1993; programación celular de Sipper) | co-evolución **sin cierre** (cicla/caotiza; Sato–Crutchfield 2003) **~** |

## 3. Qué revela el mapa

- **La vida es una sola columna.** De las cuatro, sólo el **filo `|λ|=1`** es continuación; las
  **dos extremas** son `</s>` — `aniquilación` siempre, `expansión` sólo en su lectura **no
  acotada** (escape); el caos acotado (regla 30) es `Λ>0` sin muerte por explosión. La
  libertad-de-continuación es máxima en el centro y muere hacia ambos bordes (paper §4) — la
  tabla lo hace visible.
- **Lo demostrable (⊢) se concentra arriba** (fila A1, regla única, y las bifurcaciones
  clásicas de A3): territorio de Wolfram y de la teoría de sistemas dinámicos.
- **Las conjeturas y heurísticas (≈, ~) se apilan en el filo** —el "borde del caos" (regla 30,
  Langton)— y en la fila adaptativa: honestamente marcadas, **no** probadas.
- **Los vacíos (∅) dominan la fila heterogénea** (A2 y A4): el **AC heterogéneo espacial** y la
  **co-adaptación multi-agente** son las tierras por cartografiar. Aquí se **reservan celdas**
  para hallazgos futuros —el sentido de tabla periódica—.
- **Frase:** sabemos casi todo de *una regla fija*; casi nada de *varias reglas que cambian*.

## 4. Dónde entra la teoría `(V·N)/C` (capa de interpretación, separada)

La teoría del proyecto es **una lectura** sobre este mapa general, no el mapa. Su
correspondencia, con su propio estado epistémico:

- **regla = subjetividad `S`; forma = condiciones `C`** (`regla-forma-el-puente-ca.md`).
- **AC = `(V·N)/C` a temperatura cero** bajo codificación one-hot **⊢** (construcción exacta,
  = búsqueda en diccionario; modesta).
- **filas A1–A3 ↔ etapas 1–3** del marco (regla fija / heterogénea fija / barrido
  sincronizado); **A3** *reencuadra* a Wolfram/Langton.
- **fila A4 ↔ etapa 4 ↔ F8** (la aportación): juego de gradientes a dos escalas por atención
  mutua, en el régimen **blando** (el AC duro es la sombra `T→0`). El teorema local, su
  alcance, y el bivector de la Reina Roja viven en `etapa-4-teorema.md` y
  `tabla-periodica-extensiva.md` §3 (F8) — no se repiten aquí. En la fila **discreta** (A4)
  nada de eso aplica —no hay gradiente sobre reglas discretas—: la vía sigue siendo
  evolutiva (**≈/~**), el análogo de F4.
- **alineación 4-clases ↔ régimen por `Λ`** **≈** (heurística, en todo el corpus).

## Fuentes

Λ / clases de Wolfram: Wolfram 1984, 2002; regla 110 universal: Cook 2004; borde del caos:
Langton 1990 y Mitchell–Hraber–Crutchfield 1993; bifurcaciones: Feigenbaum (mapa logístico);
conjeturas de Feigenbaum probadas: Lanford 1982; caos de medida positiva (logístico):
Jakobson 1981; atractor de Hénon: Benedicks–Carleson 1991; regla 30 (aperiodicidad abierta):
Wolfram 2002. Verificar identificadores en `bibliografia.md`
antes de citar en el paper. Deriva de `regla-forma-el-puente-ca.md`, `NUCLEO.md` (§0, §7, §8) y
`manuscript/paper.md` (Ap. B–C, Prop. 3–4).
