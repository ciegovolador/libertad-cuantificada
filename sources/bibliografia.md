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
- `[impl]` = referencia de implementación (cómo funciona esto en la práctica).
- `[ref]` = marco o herramienta para estudiar/cuantificar (complejidad, redes).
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
- aporta: la persecución a **igual velocidad** de Besicovitch (el perseguidor se acerca infinitamente pero no captura) = la frontera γ = 1.

## 3. Umbrales de acoplamiento (acción-reacción)

### `[P]` Richardson 1960 — Arms and Insecurity
- Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
- id: (libro; sin DOI)
- aporta: EDO acopladas de carrera armamentista; convergencia vs. explosión según los coeficientes = el umbral de acoplamiento en versión bilateral.
- notación: ⚠ nuestro `γ` (acoplamiento) ≡ sus **coeficientes de reacción `k, l`**; la `β` (y `α`) de Richardson son coeficientes de **fatiga**. Ver § Concordancia.

### `[P]` Kaldor 1934 — Determinateness of equilibrium
- Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136.
- id: doi:10.2307/2967618
- aporta: teorema de la telaraña (cobweb) — el análogo económico limpio de la tricotomía (pendiente demanda vs. oferta).

### `[P]` Van Valen 1973 — A new evolutionary law
- Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
- id: (revista sin DOI)
- aporta: hipótesis de la **Reina Roja** — coevolución que exige "correr para quedarse en el mismo lugar" (γ ≥ 1).

### `[P]` Dawkins & Krebs 1979 — Arms races between and within species
- Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511.
- id: doi:10.1098/rspb.1979.0081
- aporta: escalada recíproca inestable; la lectura biológica del mundo γ ≥ 1.

## 4. Estimación en lazo cerrado y control dual

### `[P]` Wald 1945 — Sequential tests of statistical hypotheses
- Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186.
- id: doi:10.1214/aoms/1177731118
- aporta: el **SPRT** — decidir γ<1 vs γ≥1 con ruido perturbando hasta cruzar el umbral de confianza.

### `[P]` Feldbaum 1960–1961 — Theory of dual control
- Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control (Avtomatika i Telemekhanika)*, vols. 21–22.
- id: (serie de 4 partes; sin DOI unificado)
- aporta: **control dual** — la tensión sondear-vs-actuar; el costo de saber (medir γ gasta progreso).

## 5. Mapeo a redes neuronales (procedencia de la forma)

### `[P]` Vaswani et al. 2017 — Attention is all you need
- Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30.
- id: arXiv:1706.03762
- aporta: QKᵀ / softmax / agregación por valores / conexión residual = la forma matemática de §2.

## 6. Trasfondo del problema estático (distancia desconocida, recurso agotable)

### `[bg]` Fine 1947 — The Jeep Problem
- Fine, N. J. (1947). The jeep problem. *American Mathematical Monthly*, 54(1), 24–31.
- id: doi:10.1080/00029890.1947.11991770 · JSTOR 2304657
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

### `[bg]` Langton 1990 — Computation at the edge of chaos
- Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37.
- id: doi:10.1016/0167-2789(90)90064-V
- aporta: un parámetro de control (fracción de transiciones activas) que barre orden→caos; el **borde del caos** (Clase 4, `Λ ≈ 0`) donde vive la libertad-como-continuación. ⚠ Es una **hipótesis**, no un teorema (ver Mitchell+ 1993).
- notación: ⚠ su parámetro se nota `λ`; **no** es nuestra `λ` (identidad). Acá `λ_L`. El régimen se ordena por el **exponente de Lyapunov `Λ`**, no por el radio espectral `ρ` (el AC es no lineal).

### `[bg]` Mitchell, Hraber & Crutchfield 1993 — Revisiting the edge of chaos
- Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130.
- id: arXiv:adap-org/9303003 · (Santa Fe Institute WP 1993-03-014)
- aporta: **objeta** la hipótesis Langton/Packard — al evolucionar AC por algoritmo genético para computar, las reglas capaces **no** se concentran en el valor crítico. Convierte "Clase 4 = borde del caos = cómputo" de hecho establecido en **conjetura discutida**; obliga a enunciar la correspondencia como analogía.

### `[bg]` Oseledets 1968 — Teorema ergódico multiplicativo (fundamento de `Λ`)
- Oseledets, V. I. (1968). A multiplicative ergodic theorem. Lyapunov characteristic numbers for dynamical systems. *Transactions of the Moscow Mathematical Society*, 19, 197–231. (orig. *Tr. Mosk. Mat. Obs.* 19, 179–210.)
- id: (sin DOI; mathnet.ru/eng/mmo214)
- aporta: el **fundamento riguroso** del exponente de Lyapunov `Λ` (los números característicos existen para casi toda órbita). Justifica usar `Λ` —no `|λ|`/`ρ`— como el objeto del régimen **no lineal**: las columnas de `tabla-periodica-de-casos.md`.

### `[bg]` Feigenbaum 1978 — Universalidad cuantitativa (doblaje de periodo)
- Feigenbaum, M. J. (1978). Quantitative universality for a class of nonlinear transformations. *Journal of Statistical Physics*, 19(1), 25–52.
- id: doi:10.1007/BF01020332
- aporta: la **ruta al caos por doblaje de periodo** en mapas suaves (p. ej. el logístico), con constantes universales `δ, α`. Es el caso **demostrable ⊢** de "un barrido de parámetro que cruza `Λ=0`" (fila A3 de la tabla periódica), frente al borde-del-caos de un AC, que es heurístico.

### `[bg]` Sato & Crutchfield 2003 — Aprendizaje acoplado en multiagentes (caos)
- Sato, Y. y Crutchfield, J. P. (2003). Coupled replicator equations for the dynamics of learning in multiagent systems. *Physical Review E*, 67(1), 015206(R).
- id: doi:10.1103/PhysRevE.67.015206 · arXiv:nlin/0204057
- aporta: agentes que **aprenden** (cada uno su modelo, sin compartir) generan una **dinámica de juego** que puede **ciclar y caotizar** (piedra-papel-tijera → cuasiperiodicidad, ciclos límite, caos determinista). Respalda la celda **A4-caótica** (co-evolución sin cierre) y "la co-adaptación no siempre converge": evidencia de que la **etapa 4** es genuinamente abierta.

### `[bg]` Jakobson 1981 — Caos de medida positiva en el mapa logístico
- Jakobson, M. V. (1981). Absolutely continuous invariant measures for one-parameter families of one-dimensional maps. *Communications in Mathematical Physics*, 81(1), 39–88.
- id: doi:10.1007/BF01941800
- aporta: **teorema** — en la familia logística hay un conjunto de parámetros de **medida positiva** con medida invariante absolutamente continua (y `Λ>0`). Convierte "caos en mapas suaves" de observación numérica en hecho probado: sostiene el **⊢** de caos-acotado en F5/F7 de `tabla-periodica-extensiva.md`. (Verificado 2026-07-05.)

### `[bg]` Lanford 1982 — Prueba (asistida) de las conjeturas de Feigenbaum
- Lanford, O. E., III (1982). A computer-assisted proof of the Feigenbaum conjectures. *Bulletin of the American Mathematical Society (N.S.)*, 6(3), 427–434.
- id: doi:10.1090/S0273-0979-1982-15008-X
- aporta: prueba **rigurosa** (asistida por computadora) de la universalidad de Feigenbaum: el punto fijo del operador de renormalización y sus constantes `δ, α`. Establece el **inicio del caos** (`Λ=0` en el punto de acumulación del doblaje) como teorema: sostiene el **⊢** de complejidad-marginal en F5/F7 (la lectura "marginal = complejo tipo Clase 4" sigue siendo ≈). (Verificado 2026-07-05.)

### `[bg]` Benedicks & Carleson 1991 — El atractor de Hénon
- Benedicks, M. y Carleson, L. (1991). The dynamics of the Hénon map. *Annals of Mathematics*, 133(1), 73–169.
- id: doi:10.2307/2944326
- aporta: **teorema** — para un conjunto de parámetros de medida positiva, el mapa de Hénon tiene un **atractor extraño** (caos acotado en dimensión 2, disipativo). Extiende el ⊢ de caos en mapas suaves de 1-D (Jakobson) a 2-D. (Verificado 2026-07-05.)

## 9. Implementación en la práctica (cómo se representa esto)

Cómo el modelo elegante (atención, secuencias, embeddings) se **representa y corre** en
sistemas reales. Complementa §5 (Vaswani) y `../NUCLEO.md` §2–§5; ver también
`caso-autovector-y-general.md`.

### `[impl]` Mikolov et al. 2013 — word2vec
- Mikolov, T., Chen, K., Corrado, G. y Dean, J. (2013). Efficient estimation of word representations in vector space. arXiv:1301.3781. · Mikolov, T., Sutskever, I., Chen, K., Corrado, G. y Dean, J. (2013). Distributed representations of words and phrases and their compositionality. *NeurIPS* 26. arXiv:1310.4546.
- aporta: representar significado/entidades como **vectores** en un espacio; la aritmética de vectores (rey − hombre + mujer ≈ reina) = valencias como geometría. Es cómo se representan `p`, `eᵢ`, `V`, `N`.

### `[impl]` van der Maaten & Hinton 2008 — t-SNE
- van der Maaten, L. y Hinton, G. (2008). Visualizing data using t-SNE. *Journal of Machine Learning Research*, 9, 2579–2605.
- id: (JMLR v9; jmlr.org/papers/v9/vandermaaten08a.html)
- aporta: inmersión de datos de alta dimensión en 2-D **preservando la estructura local de vecindad**. Da la lectura complementaria de §8: el tablero de un AC (regla local de Moore) como *t-SNE dinámico* del espacio de embeddings de alta dim — metáfora de **visualización** (localidad), no mecanismo.

### `[impl]` Savcisens et al. 2024 — life2vec
- Savcisens, G., Eliassi-Rad, T., Hansen, L. K., Mortensen, L. H., Lilleholt, L., Rogers, A., Zettler, I. y Lehmann, S. (2024). Using sequences of life-events to predict human lives. *Nature Computational Science*, 4(1), 43–56.
- id: doi:10.1038/s43588-023-00573-5 · arXiv:2306.03009
- aporta: la **vida como secuencia de tokens** (eventos de vida) con un transformer, que predice desenlaces **hasta la mortalidad**. Es la realización empírica de §4 del núcleo (la vida entre `<s>` y `</s>`).

### `[impl]` Karpathy — nanoGPT
- Karpathy, A. *nanoGPT*. https://github.com/karpathy/nanoGPT (repo educativo; ~300 líneas de modelo + entrenamiento; deprecado desde 2025 a favor de *nanochat*, pero sigue siendo la referencia mínima legible).
- aporta: la **implementación mínima** del transformer autoregresivo (atención + residual + generación token a token) = §2 y §4 en código.

### `[impl]` Huyen 2025 — AI Engineering
- Huyen, C. (2025). *AI Engineering: Building Applications with Foundation Models*. Sebastopol: O'Reilly Media.
- id: ISBN 978-1-098-16630-4
- aporta: la **ingeniería** de construir con modelos de fundación; el lado "una cosa es el modelo elegante y otra la implementación".

### `[impl]` Vaswani et al. 2017 — Attention is all you need (ver §5)
- La atención `softmax(QKᵀ/√d)·V` es la forma de §2 y la representación de `E` sobre *cualquier* `p` (`caso-autovector-y-general.md`). Entrada completa en §5.

## 10. Complejidad y capacidades (la condición material `C`)

`C` (condiciones) = la **codificación de lo material**: qué *permite* el mundo. Se lee como un
*world model*, como las **capacidades / tool-calling** de un agente, o como la representación
"hardware". Cuánto hay y a qué ritmo crece:

### `[ref]` Hidalgo & Hausmann 2009 — The building blocks of economic complexity
- Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *PNAS*, 106(26), 10570–10575.
- id: doi:10.1073/pnas.0900943106 · arXiv:0909.3890
- aporta: **complejidad = diversidad de capacidades/estados alcanzables**; la "cantidad de estados/tokens" posibles de un sistema. Una métrica de `C`.
- término del proyecto: **complejidad combinatoria** — la complejidad = **cómo se combinan** los elementos (building blocks), no cuántos hay. Aplica a `N`, `V`, `S=V·N` y `C`; la "económica" es la **instancia sobre `C`**, y hay otra sobre `S` (modos de valorar/necesitar; en un LLM, los **parámetros**). Mismo principio en Wolfram/Conway (reglas simples que se combinan → comportamiento complejo). El elemento crítico dispara percolación → insight/tipping point (ver Broadbent–Hammersley 1957, Granovetter 1978).

### `[ref]` Hidalgo 2015 — Why Information Grows
- Hidalgo, C. A. (2015). *Why Information Grows: The Evolution of Order, from Atoms to Economies*. Nueva York: Basic Books.
- id: ISBN 978-0-465-03971-5
- aporta: el crecimiento del orden/información encarnado en capacidades (el crecimiento de `C`).

### `[ref]` Dawkins 1976 — The Selfish Gene (memética)
- Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press.
- id: ISBN 0-19-857519-X (cap. 11 "Memes: the new replicators")
- aporta: el **meme** como unidad de transmisión cultural. En el proyecto es el mecanismo del **acoplamiento en `S`**: cómo la cultura/entorno (la norma `μ'`) escribe en la subjetividad y se instala como priors, compitiendo con la identidad `λ'`. Por eso la ruta de percepción (cambiar `S`) **también** está acoplada, no es un escape libre.

### `[ref]` Orban 2025 — Jolting Technologies
- Orban, D. (2025). Jolting technologies: superexponential acceleration in AI capabilities and implications for AGI. arXiv:2507.06398.
- aporta: hipótesis de aceleración **super-exponencial** (tercera derivada, "jolt") de las capacidades de IA = `C` acelerando su propia aceleración.

## 11. Ciencia de redes (propiedades de `p` y `E`)

Herramientas para estudiar las **matrices** del modelo: propiedades *psicológicas* como
propiedades del **vector `p`**, y propiedades *socio-culturales* como propiedades de la
**matriz/red `E`**.

### `[ref]` Watts & Strogatz 1998 — Small-world networks
- Watts, D. J. y Strogatz, S. H. (1998). Collective dynamics of "small-world" networks. *Nature*, 393(6684), 440–442.
- id: doi:10.1038/30918
- aporta: alto clustering + caminos cortos; una propiedad estructural de `E`.

### `[ref]` Barabási & Albert 1999 — Preferential attachment / scale-free
- Barabási, A.-L. y Albert, R. (1999). Emergence of scaling in random networks. *Science*, 286(5439), 509–512.
- id: doi:10.1126/science.286.5439.509 · arXiv:cond-mat/9910332
- aporta: **preferential attachment** → redes libres de escala; cómo se forma la estructura de `E` y por qué unas regiones acumulan valencia.

### `[ref]` Borondo, Borondo, Rodríguez-Sickert & Hidalgo 2014 — To Each According to its Degree
- Borondo, J., Borondo, F., Rodríguez-Sickert, C. y Hidalgo, C. A. (2014). To each according to its degree: the meritocracy and topocracy of embedded markets. *Scientific Reports*, 4, 3784.
- id: doi:10.1038/srep03784
- aporta: **meritocracia** (recompensa por la habilidad = propiedad del **vector `p`**) vs **topocracia** (recompensa por la posición en la red = propiedad de la **matriz `E`**). La distinción vector/matriz, exacta.

### `[ref]` Barabási 2018 — The Formula (con Sinatra et al. 2016)
- Barabási, A.-L. (2018). *The Formula: The Universal Laws of Success*. Nueva York: Little, Brown. ISBN 978-0-316-50549-9. · Sinatra, R., Wang, D., Deville, P., Song, C. y Barabási, A.-L. (2016). Quantifying the evolution of individual scientific impact. *Science*, 354(6312), aaf5239. doi:10.1126/science.aaf5239.
- aporta: la "ciencia del éxito"; el **factor `Q`** (habilidad intrínseca, casi constante en la carrera) = una propiedad cuantificable del **vector `p`**, separada de la suerte y de la red.

### `[ref]` Broadbent & Hammersley 1957 — Percolation processes
- Broadbent, S. R. y Hammersley, J. M. (1957). Percolation processes I: crystals and mazes. *Proceedings of the Cambridge Philosophical Society*, 53(3), 629–641.
- id: (origen de la teoría de percolación)
- aporta: la **transición de fase** de conectividad: bajo el umbral `p_c`, clústeres aislados; en `p_c` emerge de golpe un componente gigante. En el proyecto: al combinar (§10), **un solo elemento** —meme/token/capacidad— puede cruzar `p_c` y reorganizar todo → el **elemento crítico**; = borde del caos / umbral a tres escalas.

### `[ref]` Granovetter 1978 — Threshold models of collective behavior
- Granovetter, M. (1978). Threshold models of collective behavior. *American Journal of Sociology*, 83(6), 1420–1443.
- id: doi:10.1086/226707
- aporta: **umbrales** individuales → cascadas colectivas; un elemento marginal dispara un **tipping point**. El análogo social de la percolación del lado de `C` (acción/entorno); del lado de `S`, el **insight** (reorganización súbita del modelo).

## 12. Cálculo lambda (identidad, reducción, no-terminación)

Vocabulario para el split `λ`/`λ'` y para la dinámica como reducción (`calculo-lambda.md`).

### `[ref]` Church 1936 — An unsolvable problem of elementary number theory
- Church, A. (1936). An unsolvable problem of elementary number theory. *American Journal of Mathematics*, 58(2), 345–363.
- id: doi:10.2307/2371045
- aporta: introduce el cálculo lambda y la indecidibilidad; el marco abstracción / aplicación / reducción.

### `[ref]` Barendregt 1984 — The Lambda Calculus
- Barendregt, H. P. (1984). *The Lambda Calculus: Its Syntax and Semantics*. Studies in Logic and the Foundations of Mathematics 103. Ámsterdam: North-Holland.
- id: (ISBN sin confirmar)
- aporta: la referencia estándar; α/β/η-conversión, forma normal, combinador Y (punto fijo = identidad), Ω (no-terminación = seguir jugando).

### `[ref]` Howard 1980 — The formulae-as-types notion of construction
- Howard, W. A. (1980). The formulae-as-types notion of construction. En *To H. B. Curry: Essays on Combinatory Logic, Lambda Calculus and Formalism* (pp. 479–491). Academic Press. (circulado en 1969)
- id: (capítulo de libro; sin DOI)
- aporta: la **correspondencia de Curry-Howard** — proposiciones ↔ tipos, pruebas ↔ programas, normalización ↔ evaluación (β-reducción). El puente **formal → computacional**.

### `[ref]` Wadler 2015 — Propositions as Types
- Wadler, P. (2015). Propositions as types. *Communications of the ACM*, 58(12), 75–84.
- id: doi:10.1145/2699407
- aporta: exposición moderna de Curry-Howard; el pasaje del modelo formal a la implementación (programa / transformer). Ver `calculo-lambda.md`.

## 13. Codificación predictiva, energía libre e información

La capa que lee `(V·N)/C` como percepción/termodinámica/información (paper Apéndice C). El
softmax es una distribución de Gibbs, `Z` la función de partición, `𝓕=−ln Z` la energía libre,
y todo se mide en bits (Shannon). Ver `procesamiento-predictivo.md`.

### `[ref]` Shannon 1948 — A Mathematical Theory of Communication
- Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656.
- id: doi:10.1002/j.1538-7305.1948.tb01338.x
- aporta: la **entropía** `H=−Σ p ln p` (incertidumbre), la **autoinformación/sorpresa** `−ln p`, la información mutua. Es la **moneda** de la capa `𝓕`: `H(w)` = cuán enfocada/difusa es la conducta; minimizar el error = minimizar la sorpresa. ⚠ entropía ≠ complejidad.

### `[ref]` Jaynes 1957 — Information Theory and Statistical Mechanics
- Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630.
- id: doi:10.1103/PhysRev.106.620
- aporta: el **puente** Shannon↔física estadística (máxima entropía → distribución de Gibbs y función de partición `Z`). Justifica que `softmax`=Gibbs y `𝓕=⟨E⟩−T·H` no son analogía sino identidad.

### `[ref]` Friston 2010 — The free-energy principle
- Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138.
- id: doi:10.1038/nrn2787
- aporta: minimizar el **error de predicción** = minimizar la **energía libre** `𝓕` (cota de la sorpresa). Dos rutas: **percepción** (cambiar el modelo, `S`) o **acción/inferencia activa** (cambiar el mundo, `C`). Es la lectura del caso base de la atención (ver `procesamiento-predictivo.md`).

### `[ref]` Ruelle 1978 / Pesin 1977 — entropía ↔ exponentes de Lyapunov
- Ruelle, D. (1978). An inequality for the entropy of differentiable maps. *Boletim da Sociedade Brasileira de Matemática*, 9, 83–87. · Pesin, Ya. B. (1977). Characteristic Lyapunov exponents and smooth ergodic theory. *Russian Mathematical Surveys*, 32(4), 55–114.
- id: (Ruelle: Bol. Soc. Bras. Mat. 9; Pesin: Russian Math. Surveys 32(4); DOIs sin confirmar)
- aporta: el **puente entropía↔dinámica**: la tasa de entropía de Kolmogorov–Sinai `h_KS ≤ Σ λ⁺` (**desigualdad de Ruelle**), con **igualdad** para medidas suaves/SRB (**fórmula de Pesin**). Conecta el `Λ` de §8 (autómatas, borde del caos) con la entropía de Shannon: el exponente de Lyapunov **es** (esencialmente) una tasa de producción de entropía.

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
| `γ = du/dv` | acoplamiento (reacción; antes `β`) | ⚠ coef. de **reacción/defensa `k, l`** — **no** la `β` de Richardson (= fatiga) | Richardson 1960 |
| `γ = 1` | filo de cuchillo | pendientes/elasticidades de oferta = demanda | Kaldor 1934 |
| `γ < 1` | libre (converge) | demanda más elástica que la oferta (cobweb converge) | Kaldor 1934 |
| `γ > 1` | cautivo (escala) | coevolución Reina Roja | Van Valen 1973; Dawkins–Krebs 1979 |
| `v = u` (γ=1) | frontera de captura | "león y hombre" (Besicovitch) | Littlewood 1953/86; Isaacs 1965 |
| `γ̂`, SPRT | test secuencial | razón de verosimilitud, umbrales **A, B**; H₀/H₁ | Wald 1945 |
| `F` (sondeo) | costo de saber | *probing* vs. *control* (control dual) | Feldbaum 1960–61 |
| `F` (estático) | combustible / energía | *fuel*; funcional de energía `∫` | Fine 1947; eco-driving |
| `s` desconocida | distancia desconocida | cow-path | Baeza-Yates+ 1993 |
| `<s>`/`</s>`, seguir jugando | vida / objetivo | juego **finito** (ganar) vs **infinito** (continuar) | Carse 1986 |
| tablero / subset / reglas | entorno / persona / acoplamiento | *board* / *pattern* / *update rules* | Conway–Gardner 1970 |
| regímenes (tricotomía+) | taxonomía dinámica | **cuatro clases** (punto fijo / ciclo / caos / complejo) | Wolfram 1984 |
| no-introspección | hay que perturbar/correr | **irreducibilidad computacional** | Wolfram 2002 |
| `λ_L` (esfuerzo/control) | régimen del campo | parámetro de orden→caos, **borde del caos** (⚠ ≠ nuestra `λ`=identidad) | Langton 1990 |
| Clase 4 ↔ cómputo | (analogía, no equivalencia) | **objeción** al borde-del-caos-como-cómputo | Mitchell–Hraber–Crutchfield 1993 |
| tablero 2-D ↔ espacio alta dim | proyección que preserva vecindad | **t-SNE** (inmersión de vecindad) | van der Maaten–Hinton 2008 |
| vida = secuencia (`<s>`…`</s>`) | vida como eventos-token; predice hasta la muerte | *life2vec* | Savcisens+ 2024 |
| `p`, `eᵢ`, `V`, `N` como vectores | embeddings (significado como geometría) | *word2vec* | Mikolov+ 2013 |
| la implementación | el transformer en código / ingeniería | *nanoGPT* · *AI Engineering* | Karpathy · Huyen 2025 |
| `C` (condiciones) | codificación material / capacidades | complejidad económica; *world model* | Hidalgo–Hausmann 2009 |
| `C` acelerando | capacidades (super-exponencial) | *jolting* | Orban 2025 |
| propiedades de `p` / de `E` | psicología (vector) / socio-cultura (red) | mérito vs topocracia · factor Q · small-world · scale-free | Borondo–Hidalgo 2014 · Barabási |
| `λ'` (identidad) · seguir jugando | punto fijo · no-terminación | combinador Y · Ω = `(λx.xx)(λx.xx)` · α-equivalencia | Church 1936 · Barendregt 1984 |
| modelo formal → implementación | especificación → programa | **Curry-Howard** (proposiciones↔tipos · normalización↔evaluación) | Howard 1980 · Wadler 2015 |

**⚠ Homónimos de `α` y `β`.** En estadística (Wald) `α, β` son errores **tipo I y II**;
en Richardson `α, β` son coeficientes de **fatiga**. En este proyecto el acoplamiento se
nota **`γ`** (renombrado desde `β`), `α` es **solo** la valencia, y **`β` queda reservada
para la β-reducción** del cálculo lambda (`calculo-lambda.md`). Al citar esas fuentes,
renombrar sus símbolos para no pisar los nuestros.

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
