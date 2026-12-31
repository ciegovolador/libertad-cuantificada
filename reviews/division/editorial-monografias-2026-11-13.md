# Editorial: el artículo y sus monografías compañeras (2026-11-13)

El autor: «in a sense every appendix is a companion monograph. Use editorial skill to solve it.» Venía
de la pregunta de la cuarta vuelta: el Apéndice K es el 36 % del paper. Su orden y su numeración están
decididos (STYLE_GUIDE §XIII), así que cortarlo no lo achica.

## Cobertura

- **Medido por script sobre `manuscript/paper.md`:** palabras por sección y el grafo de citas entre el
  cuerpo y cada apéndice, por letra de apéndice y por el hogar de cada resultado numerado.
- **Construidas** las seis piezas en PDF desde la fuente única, y leída la primera página de una.
- **No releído:** el texto entero. Esta decisión es de estructura, no de redacción.

## 1. Estante

La capa académica es una fuente y una numeración, y se lee como seis piezas. Cada una tiene un lector
y una promesa (`PIECES` en `analysis/monographs.py`):

| Pieza | Secciones | Palabras | Lector | Promesa | Casa |
|---|---|---|---|---|---|
| **El artículo**, *Libertad cuantificada* | cuerpo, B, C, D, G | 22.400 | un investigador de otra disciplina que conoce cálculo y probabilidad | la libertad como respuesta del entorno, en dos partes con umbral, y cómo se mide cada una | revista de largo aliento; comp: Lewin (1936) |
| **Monografía I**, *El juego lento de las reglas* | K, L.1–L.2 | 37.500 | un especialista en dinámica de aprendizaje y teoría de juegos | el Teorema 1, y qué hipótesis de su puente cumple la atención real | Springer, monografía; comp: Borkar (2008) |
| **Monografía II**, *Reglas de autómatas que sobreviven al calor* | E, F, L.3–L.4 | 9.600 | un investigador de autómatas celulares o de funciones booleanas | qué reglas recupera la atención a temperatura positiva, con el crédito previo | nota técnica; comp: O'Donnell (2014) |
| **Monografía III**, *La instancia softmax, medida* | J | 2.200 | un experimentalista que quiere reproducir la medición | las dos libertades y $R_0$ medidas sobre un par entrenado | informe de método |
| **Lecturas y propuestas** | H, M | 3.500 | quien busca puentes abiertos con otras literaturas | identificaciones rotuladas como propuesta, con lo que falta | notas de investigación |
| **Aparato** | A, I, N, O, referencias | 20.300 | cualquier lector de las otras piezas | símbolos, términos, lo abierto y la marca de verificación | — |

El título fijado se parte por la misma costura: «Libertad cuantificada» es el artículo, y «reglas de
autómatas» es la Monografía II.

## 2. Veredicto

**Firmar como artículo con monografías compañeras, sin mover ni renumerar nada.**

La razón está en el grafo de citas:
- J cita casi sólo al cuerpo, así que ya era una pieza;
- G, B, C y D se apoyan sobre todo en el cuerpo, y por eso van con el artículo;
- K y L están enredados en las dos direcciones (K→L 23 citas, L→K 48), pero L se parte limpio: L.1–L.2
  son el bivector del Jacobiano del juego, la historia de K, y L.3–L.4 son el límite de autómata, la de E y F;
- A, I, N y O los usan todos, así que son aparato, no monografías.

Separar K en otro documento rompería la fuente única y las 94 citas del cuerpo a K. Leerlo como pieza
de la misma fuente no rompe nada.

## 3. Carta de estructura

- **Una fuente, una numeración.** Cada pieza es una lista de secciones de `paper.md`. Se corta al
  construir (`analysis/monographs.py --write`), nunca se copia ni se edita por separado.
- **Cada pieza abre con su puerta.** «Qué promete» dice el lector y la promesa. Se genera desde el
  registro, no se escribe en el paper.
- **Dependencias.**
  - Una monografía cita al artículo y al aparato.
  - Cita a otra monografía sólo por resultado numerado.
  - Las citas entre monografías tienen techos que sólo bajan (`tests/test_monographs.py`). Una
    monografía que se apoya cada vez más en otra deja de ser compañera del artículo y pasa a ser un
    capítulo de la otra.
- **El artículo lo dice una vez.** §1 nombra las tres monografías con sus letras, sin agregar punteros.
- **Construcción.** `build_all.sh` corta las seis piezas y construye sus PDF en
  `artifacts/monografias/`. Una copia va al sitio local, marcada «Borrador» hasta que haya edición.

## 4. Lo que queda (lista de tareas)

1. **Una puerta propia en el texto de cada monografía.** Hoy la puerta generada dice lector y
   promesa. Una puerta con la pregunta de la pieza, la razón por la que la respuesta corriente falla y
   el movimiento, en unas 150 palabras, la escribe el autor o se aprueba por pieza. *Decide el autor.*
2. **Que cada monografía se lea sola.** Hoy remite al artículo para las definiciones (§2). Para una
   casa como Springer eso alcanza, porque la monografía es compañera; para un lector suelto, no.
   *Decide el autor.*
3. **El sitio.** La página del paper enlaza un PDF. Enlazar las seis piezas es trabajo de interfaz:
   `DESIGN.md` primero.
4. **Una edición.** Ningún PDF es de una edición hasta la primera etiqueta `edicion-N`
   (`ERRATA.md`). Etiquetar es del autor.

**Lo que cambia:** la capa académica ya no es un paper de 95.000 palabras. Es un artículo de 22.000,
tres monografías y un aparato, sacados de la misma fuente y con la misma numeración.

## 5. Las tres preguntas del autor, respondidas con el skill (2026-11-13, tarde)

### Pregunta 1: ¿puerta escrita a mano o la página generada?

**Escrita a mano**, una por monografía, de 150 palabras como mucho.
- **Por qué** (skill §2.1 y §3): la página generada dice lector y promesa, pero no tiene gancho ni
  pregunta. Además dos de las cuatro aperturas actuales hablan del texto: K abre con «Este apéndice
  prueba…» y E con «Este apéndice clasifica…».
- **Dónde:** la puerta reemplaza la apertura de la primera sección de cada monografía, dentro de
  `paper.md`. Así sirve a quien lee el paper entero y a quien lee la monografía, y la fuente sigue
  siendo una.
- **Estado:** cambiar el paper pide la firma del autor en el turno. Los borradores, cada uno verificado
  contra los enunciados que cita, son:

**K, *El juego lento de las reglas*:**
> ¿Qué pasa cuando cada jugador, además de moverse, reescribe su propia regla? Mirar a cada jugador por
> separado no alcanza. Un juego en el que cada uno está en su mejor regla puede girar para siempre o
> escaparse, porque el Nash diferencial existe y la dinámica no lo alcanza (Proposición 9). El movimiento
> es separar escalas: con las reglas lentas, el juego de reglas sigue una ecuación lenta, y el Teorema 1
> da su criterio exacto de estabilidad local, bajo la estabilidad rápida. Lo que sigue dice qué
> hipótesis de ese puente cumple la atención real, una por una. No se afirma convergencia global, ni
> nada sin separación de escalas.

**E, *Reglas de autómatas que sobreviven al calor*:**
> ¿Qué reglas de autómata recupera la atención cuando se la suaviza con temperatura? Un autómata celular
> es la fórmula de la atención llevada a «todo o nada». Al subir la temperatura, la regla se lee borrosa.
> Con claves en los vértices de un cubo, esa borrosidad es el operador de ruido del análisis booleano, y
> lo que decide es la forma de la regla en su expansión de Fourier. Las reglas lineales se recuperan a
> toda temperatura, y una familia de reglas factorizadas falla en algún vecindario (Weinberger y
> Shayevitz). Esta pieza empieza por clasificar los sistemas guiados por reglas según su destino. Qué
> reglas sobreviven en general sigue abierto.

**J, *La instancia softmax, medida*:**
> ¿Se pueden medir las dos libertades en un sistema que aprendió, y no sólo en uno escrito a mano? El
> instrumento entrena dos jugadores de atención y mide, sobre el par ya entrenado, la pendiente $\gamma$ y
> el factor de continuación. La cultura adoptada da $R_0$. La frontera medida cae donde $R_0=1$, con un
> corrimiento acotado. Es una medición sobre un sistema propio, no un teorema: los teoremas sobre el
> instrumento son las Observaciones 21, 23 y 24.

**H, *Lecturas y propuestas*:**
> Varios objetos de este trabajo tienen nombre propio en otras literaturas. La descomposición del
> Jacobiano del juego es la de Balduzzi et al. (2018), y el juego lento es la ecuación canónica de la
> dinámica adaptativa. Cada entrada dice la identificación, qué traería desarrollarla y qué falta para
> ser resultado.

### Pregunta 2: ¿cada monografía se lee sola?

**Sí, en lo que usa.** Regla del skill (§3): una pieza reafirma lo que **usa** y sólo puede remitir a lo
que **menciona**. Medido sobre la fuente, cada monografía usa estos enunciados del artículo:

| Monografía | Enunciados del artículo que usa |
|---|---|
| *El juego lento* | 10 |
| *Reglas de autómatas* | 5 |
| *La instancia medida* | 1 |
| *Lecturas* | 4 |

«Usa» quiere decir toda Definición citada y todo resultado citado dos veces o más. Los que se citan una
sola vez son menciones.

**Hecho, sin tocar el paper.** `monographs.py` corta esos enunciados de `paper.md` al construir y los pone
en una sección «Lo que usa del artículo», después de la puerta. Son el texto mismo, no una paráfrasis,
así que no pueden derivar. La guarda es `test_each_monograph_restates_what_it_relies_on`.

### Pregunta 3: ¿cuándo se etiqueta edicion-1?

**Cuando `analysis/edition_check.py` no encuentre bloqueos.** Las condiciones salen de ERRATA y del
skill (§6c y §7). Hoy hay cinco:
1. HEAD no está en `main`: hay que unir `paper/refine-for-publication`;
2. hay cambios sin commit;
3. **la última corrida de CI en `main` falló**: es lo primero, con el skill `fix-ci`;
4. `CITATION.cff` no tiene DOI: se publica el release y Zenodo lo asigna;
5. falta que cada pieza pase una lectura de recién llegado y una de árbitro hostil después de su
   último cambio de estructura. Las seis piezas son de hoy, así que ninguna la pasó todavía.

El orden: CI verde, commit y unión con `main`, las lecturas (un relevo de agentes por pieza), y al final
la etiqueta, el release y el DOI. Todo eso es del autor, porque son commits y una publicación.

## 6. Las preguntas que quedaban, respondidas con el skill (2026-11-14)

### El resumen: ¿sale el párrafo de los autómatas?

**No sale.** El título fijado, «Libertad cuantificada y reglas de autómatas», es el de todo `paper.md`. El
skill trata al título como una afirmación: su promesa se comprueba contra el texto (§5, prueba de
contexto 7). Ese párrafo es el único lugar del resumen que cumple «reglas de autómatas», y ya está en
unas 66 palabras. El ítem 42 del plan se cierra como decidido.

### Las ~261 palabras de reexplicación en los volúmenes 6–9

**Se quedan.** La regla de la serie (autor, 2026-10-30) es «lineal y autocontenida a la vez», y cada
volumen reafirma toda definición que usa (§3). El lector del tramo 13 confirmó que cada volumen las
necesita para leerse solo. Lo que sí se puede pedir es que la reafirmación diga lo mismo con las mismas
palabras en cada volumen. Eso lo cuida `TERMS` (`tests/test_series_symbols.py`).

### El camino a `edicion-1`

El orden sale del escritorio de ediciones (§6c), de la regla de lecturas independientes (§7) y de
`analysis/edition_check.py`:
1. **CI en verde en la rama.** Ya lo está: `bbee7ab` pasó lint-and-test, coq-guards y build.
2. **Un *pull request*** de `paper/esencia-y-monografias` a `main`. `main` es ancestro de la rama, así
   que la unión no tiene conflictos. Al unirse, `deploy-production` prueba en el lugar real el arreglo del
   despliegue, y publica el sitio sin PDF, porque CI construye sólo HTML. Eso cumple ERRATA. Abrir el
   PR y unirlo es del autor.
3. **Las lecturas independientes de cada pieza terminada** (§7, §7b): una de recién llegado y una de
   árbitro hostil. Son el artículo, las tres monografías, las lecturas y la serie. Las seis piezas de la
   capa académica son de 2026-11-13, así que ninguna las pasó todavía. Cada lectura se anota en ERRATA,
   «Lecturas: …».
4. **El *release* y el DOI.** Se etiqueta `edicion-1` sobre `main` limpio y se publica el release en
   GitHub. Zenodo, ya conectado al repositorio por el autor, asigna el DOI, que va a `CITATION.cff`.
5. `edition_check.py` sin bloqueos.

**Lo que cambia:** las tres preguntas tienen respuesta. Lo que queda pendiente son acciones del autor
(el PR, la conexión con Zenodo, la etiqueta) y las lecturas.

