src: bibliografía verificada (Crossref + búsqueda web)
title: Bibliografía del proyecto libertad — identificadores reales
o/: Claude Code
verificado: 2026-07-02

# Bibliografía

Archivo **intermedio** y vivo. Identificadores verificados contra la web en la
fecha de arriba. Convención del repo: se citan identificadores reales (DOI, ISBN,
JSTOR), nunca valores de memoria. Al agregar una entrada, verificá su id y anotá
qué aporta.

- `[P]` = citada en el paper actual (`manuscript/paper.md`).
- `[bg]` = trasfondo; mencionada en las fuentes, aún no citada en el paper.
- Entradas sin DOI confirmado quedan marcadas `(sin DOI confirmado)`.

---

## 1. Teoría de campo (Lewin)

### `[P]` Lewin 1936 — Principles of Topological Psychology
- Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill.
- id: doi:10.1037/10019-000
- aporta: el espacio vital y su topología; la persona-en-entorno como campo.

### `[P]` Lewin 1943 — Defining the "field at a given time"
- Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310.
- id: doi:10.1037/h0062738
- aporta: el **principio de contemporaneidad** (solo el campo presente determina la conducta presente).

### Lewin 1951 — Field Theory in Social Science
- Lewin, K. (1951). *Field Theory in Social Science: Selected Theoretical Papers* (D. Cartwright, ed.). Nueva York: Harper.
- id: (libro; sin DOI) — colección canónica; ver ediciones Harper & Brothers / Harper & Row.
- aporta: valencia, tensión, locomoción, cuasi-equilibrio y el ciclo *unfreeze→move→refreeze*.

## 2. Persecución-evasión y juegos diferenciales

### `[P]` Isaacs 1965 — Differential Games
- Isaacs, R. (1965). *Differential Games: A Mathematical Theory with Applications to Warfare and Pursuit, Control and Optimization*. Nueva York: Wiley.
- id: ISBN 0-471-42860-4
- aporta: la captura como juego; clasificación de blancos alcanzables (condición de alcanzabilidad).

### `[bg]` Littlewood 1953/1986 — el "león y el hombre" (Besicovitch)
- Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen. Rev. y ampl.: *Littlewood's Miscellany* (B. Bollobás, ed.), Cambridge University Press, 1986.
- id: ISBN 0-521-33702-X (ed. 1986)
- aporta: la persecución a **igual velocidad** de Besicovitch (el perseguidor se acerca infinitamente pero no captura) = la frontera β = 1.

## 3. Umbrales de acoplamiento (acción-reacción)

### `[P]` Richardson 1960 — Arms and Insecurity
- Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
- id: (libro; sin DOI)
- aporta: EDO acopladas de carrera armamentista; convergencia vs. explosión según los coeficientes = el umbral de acoplamiento en versión bilateral.
- notación: ⚠ nuestro `β` (acoplamiento) ≡ sus **coeficientes de reacción `k, l`**; la `β` (y `α`) de Richardson son coeficientes de **fatiga**. Ver § Concordancia.

### `[P]` Kaldor 1934 — Determinateness of equilibrium
- Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136.
- id: doi:10.2307/2967618
- aporta: teorema de la telaraña (cobweb) — el análogo económico limpio de la tricotomía (pendiente demanda vs. oferta).

### `[P]` Van Valen 1973 — A new evolutionary law
- Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
- id: (revista sin DOI)
- aporta: hipótesis de la **Reina Roja** — coevolución que exige "correr para quedarse en el mismo lugar" (β ≥ 1).

### `[P]` Dawkins & Krebs 1979 — Arms races between and within species
- Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511.
- id: doi:10.1098/rspb.1979.0081
- aporta: escalada recíproca inestable; la lectura biológica del mundo β ≥ 1.

## 4. Estimación en lazo cerrado y control dual

### `[P]` Wald 1945 — Sequential tests of statistical hypotheses
- Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186.
- id: doi:10.1214/aoms/1177731118
- aporta: el **SPRT** — decidir β<1 vs β≥1 con ruido perturbando hasta cruzar el umbral de confianza.

### `[P]` Feldbaum 1960–1961 — Theory of dual control
- Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control (Avtomatika i Telemekhanika)*, vols. 21–22.
- id: (serie de 4 partes; sin DOI unificado)
- aporta: **control dual** — la tensión sondear-vs-actuar; el costo de saber (medir β gasta progreso).

## 5. Mapeo a redes neuronales (procedencia de la forma)

### `[P]` Vaswani et al. 2017 — Attention is all you need
- Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30.
- id: arXiv:1706.03762
- aporta: QKᵀ / softmax / agregación por valores / conexión residual = la forma matemática de §2.

## 6. Trasfondo del problema estático (distancia desconocida, recurso agotable)

### `[bg]` Fine 1947 — The Jeep Problem
- Fine, N. J. (1947). The jeep problem. *American Mathematical Monthly*, 54(1), 24–31.
- id: (sin DOI confirmado; JSTOR 2304657 — verificar)
- aporta: maximizar penetración con depósitos de combustible; "recurso agotable".

### `[bg]` Baeza-Yates, Culberson & Rawlins 1993 — Searching in the plane
- Baeza-Yates, R., Culberson, J. y Rawlins, G. (1993). Searching in the plane. *Information and Computation*, 106(2), 234–252.
- id: doi:10.1006/inco.1993.1054
- aporta: cow-path / búsqueda lineal con **distancia desconocida**; razón competitiva.

### `[bg]` Eco-driving / Breguet / range anxiety (áreas, no una sola cita)
- aporta: el trade-off velocidad/consumo (g(v) en U, sweet spot v*), maximización de alcance con combustible fijo, y autonomía como variable aleatoria. Elegir citas primarias antes de usar en el paper.

## 7. Juego, vida y objetivo (finitos e infinitos)

### `[bg]` Carse 1986 — Finite and Infinite Games
- Carse, J. P. (1986). *Finite and Infinite Games: A Vision of Life as Play and Possibility*. Nueva York: The Free Press.
- id: ISBN 978-1-4767-3171-1 (reed. Free Press)
- aporta: el objetivo como **seguir jugando** — un juego finito se juega para *ganar* (llegar a `</s>`), uno infinito para *continuar* (diferir `</s>`).
- notación: nuestros `<s>` / `</s>` (nacimiento / muerte) y "seguir jugando" ≡ su distinción juego finito / infinito.
- estado: marco del objetivo en `../NUCLEO.md` §5; por decidir en el paper.

## 8. Autómatas celulares (ejemplo concreto)

### `[bg]` Conway / Gardner 1970 — Game of Life
- Gardner, M. (1970). Mathematical Games: The fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123.
- id: (sin DOI confirmado)
- aporta: el ejemplo canónico — tablero = entorno, patrón = persona, reglas = interacción; gliders (locomoción), still lifes (punto fijo), cañones (juego infinito).
- notación: nuestro nacimiento/muerte `<s>`/`</s>` ≡ las reglas *birth/death* de Life.

### `[bg]` Wolfram 1984 — Universality and complexity in cellular automata
- Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D: Nonlinear Phenomena*, 10(1–2), 1–35.
- id: doi:10.1016/0167-2789(84)90245-8
- aporta: las **cuatro clases** (punto fijo / ciclo / caos / complejo) = la taxonomía de regímenes; la Clase 4 = filo del caos / juego infinito.

### `[bg]` Wolfram 2002 — A New Kind of Science
- Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media.
- id: ISBN 1-57955-008-8
- aporta: catálogo exhaustivo de programas simples; **irreducibilidad computacional** ≡ no-introspección (hay que correr para saber el régimen).

### `[bg]` Cook 2004 — Universality in Elementary Cellular Automata
- Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40.
- id: (Complex Systems; sin DOI — ver complex-systems.com/abstracts/v15_i01_a01)
- aporta: prueba que la **regla 110 es Turing-completa** (Clase 4): computación universal desde reglas mínimas.

---

## Concordancia de notación

Cómo se llama cada símbolo/término **nuestro** en cada fuente, para que el lector
pueda decir "`N` equivale a `Q` en Vaswani". La tabla de símbolos canónica (interna)
está en `../NUCLEO.md`. Los ⚠ marcan **homónimos**: mismo signo, otro significado.

| nuestro | concepto | equivalente en la fuente | fuente |
|---|---|---|---|
| `N` → `Q` | necesidad / consulta | **Q** (*query*) | Vaswani 2017 |
| `C` → `K` | condiciones | **K** (*keys*) | Vaswani 2017 |
| `V` | valores | **V** (*values*) | Vaswani 2017 |
| `Z`, `√d` | normalizador / escala | *softmax*, `√dₖ` | Vaswani 2017 |
| `b` (locomoción) | conducta | conexión **residual** `x + Δ` | Vaswani 2017 |
| `α` | valencia | *valence* (Valenz) | Lewin 1936/1951 |
| `p`, `E`, campo | persona/entorno/campo | *life space*, `B = f(P, E)` | Lewin 1936/1943 |
| `p*`, tensión, barrera | meta / tensión / barrera | *goal region*, *tension system*, *barrier* | Lewin 1951 |
| `β = du/dv` | acoplamiento (reacción) | ⚠ coef. de **reacción/defensa `k, l`** — **no** la `β` de Richardson (= fatiga) | Richardson 1960 |
| `β = 1` | filo de cuchillo | pendientes/elasticidades de oferta = demanda | Kaldor 1934 |
| `β < 1` | libre (converge) | demanda más elástica que la oferta (cobweb converge) | Kaldor 1934 |
| `β > 1` | cautivo (escala) | coevolución Reina Roja | Van Valen 1973; Dawkins–Krebs 1979 |
| `v = u` (β=1) | frontera de captura | "león y hombre" (Besicovitch) | Littlewood 1953/86; Isaacs 1965 |
| `β̂`, SPRT | test secuencial | razón de verosimilitud, umbrales **A, B**; H₀/H₁ | Wald 1945 |
| `F` (sondeo) | costo de saber | *probing* vs. *control* (control dual) | Feldbaum 1960–61 |
| `F` (estático) | combustible / energía | *fuel*; funcional de energía `∫` | Fine 1947; eco-driving |
| `s` desconocida | distancia desconocida | cow-path | Baeza-Yates+ 1993 |
| `<s>`/`</s>`, seguir jugando | vida / objetivo | juego **finito** (ganar) vs **infinito** (continuar) | Carse 1986 |
| tablero / subset / reglas | entorno / persona / acoplamiento | *board* / *pattern* / *update rules* | Conway–Gardner 1970 |
| regímenes (tricotomía+) | taxonomía dinámica | **cuatro clases** (punto fijo / ciclo / caos / complejo) | Wolfram 1984 |
| no-introspección | hay que perturbar/correr | **irreducibilidad computacional** | Wolfram 2002 |

**⚠ Las dos trampas de `α` y `β`.** En estadística (Wald) `α, β` son las
probabilidades de error **tipo I y II**. En Richardson `α, β` son coeficientes de
**fatiga**. En este proyecto `β` es **solo** el acoplamiento `du/dv` y `α` es
**solo** la valencia. Al citar cualquiera de esas fuentes, renombrar sus símbolos
para no pisar los nuestros.

---

## Cómo agregar una referencia

Verificá el identificador (Crossref/DOI, arXiv, ISBN) antes de pegar. Plantilla:

```
### <Autor Año> — <título corto>
- <cita completa: Autor(es) (Año). Título. Revista/Editorial, vol(nº), pp.>
- id: doi:… | arXiv:… | ISBN:… | (sin DOI confirmado)
- aporta: <una línea: qué pieza del argumento sostiene>
- notación: <cómo llama la fuente a nuestros símbolos; ⚠ homónimos> (agregar fila en § Concordancia)
- estado: [P] citada en el paper | [bg] trasfondo | por decidir
```
