# Estrategia editorial (2026-11-06)

**Decisión del autor.** Todo se publica en línea y en papel, en tres lugares: el repositorio de
GitHub, el sitio propio y los PDF descargables. El paper (`manuscript/paper.md`) es para la
academia. Los ocho volúmenes de la serie también son los papers fundamentales, escritos para un
público general. El paper es adonde se va a refutar lo que la serie dice, así que los dos tienen
que estar alineados por completo.

Este documento integra esa decisión con tres modelos verificados. La estructura en capas viene de
Pearl, el formato del libro de HoTT y la alineación del *blueprint* de Tao. Taleb y Wolfram aportan
el resto. El orden y el formato de cada volumen siguen en `plan-volumenes-2026-10-30.md`, y el
título y el volumen fundacional en `editorial-serie-2026-10-30.md`.

## 1. Las capas, como Pearl

> **Reemplazada por el §8** (autor, 2026-11-06, más tarde ese día): las capas son cuatro y los laboratorios no son una capa. La tabla de abajo queda como registro de la primera lectura.

Pearl escribió una sola teoría en tres capas. *The Book of Why* (2018) es para cualquiera,
*Causal Inference in Statistics: A Primer* (2016) para el principiante con lápiz, y *Causality*
(2000; 2009) es la referencia. Este proyecto tiene las mismas tres, más una cuarta debajo:

| Capa | Pearl | Aquí | Lector | Qué promete |
|---|---|---|---|---|
| Divulgación | *The Book of Why* | los ocho volúmenes | público general | cada afirmación, dicha en llano, con su ejemplo |
| Manual | *Primer* | los laboratorios, jsCoq y la guía de lectura | quien aprende haciendo | correr el ejemplo de cada volumen y empujarlo |
| Referencia | *Causality* | el paper | la academia | el enunciado exacto, con prueba, donde se refuta |
| Verificación | — | `coq/theories*/` | quien no confía | cada ⊢ se puede volver a correr |

**La regla que cruza las capas:** la divulgación simplifica el camino, nunca el enunciado. Un
volumen puede saltear la prueba. No puede soltar una hipótesis, cambiar un «existe» por un
«para todo», ni llamar garantía a una medición. El comité del 2026-11-06 encontró tres
violaciones de esta regla en un día: la Observación 6 sin $m\ge2$, el crédito del [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25] y
una oración falsa del [volumen 4, *La carrera de las reglas*][v:90e04893] (`editorial-comite-2026-11-06.md`, §4).

**La capa del medio es la que falta.** El comité dio la misma nota en dos casas: O'Reilly pide un
cuaderno ejecutable por volumen y Santillana pide ejercicios. Las dos piden la capa del *Primer*.

**Lo que cambia para el lector:** cada lector sabe en qué capa está y adónde bajar para
comprobar.

## 2. El formato, como el libro de HoTT

El libro de HoTT vive en un repositorio de GitHub (HoTT/book), con licencia CC BY-SA. Del mismo
repositorio salen el PDF para pantalla, para lector electrónico y para imprimir. Lulu imprime bajo
demanda la última versión subida, las erratas se llevan aparte y una biblioteca de Coq formaliza
la teoría. Este proyecto ya tiene casi todo eso:

- **Una sola fuente.** Los `.md` de `manuscript/` generan el sitio y los PDF. El PDF se construye a pedido, nunca a mano (CLAUDE.md).
- **Ediciones numeradas.** Cada edición impresa o en PDF es una etiqueta de git, con un identificador de archivo citable, y lleva impresos su número y su etiqueta. La web puede corregirse todos los días. El papel no, y quien refuta tiene que poder citar contra qué refuta.
- **Erratas por edición.** Una página de erratas por edición, en el repositorio y en el sitio, como HoTT. Una errata que toca un enunciado entra también en el `CHANGELOG.md`.
- **El papel bajo demanda.** Sin tirada: cada pedido imprime la última edición etiquetada.
- **Licencia.** El texto ya está bajo CC BY 4.0 (`LICENSE`, `CITATION.cff`), elegida por defecto el 2026-09-16. HoTT usa CC BY-SA. `LICENSE` dice que no cubre `analysis/` ni el Coq. *Decisión del autor: confirmar CC BY o pasar a CC BY-SA, y elegir la licencia del código.*

**Lo que cambia para el lector:** el libro que tiene en la mano dice qué versión es, y la web
dice qué cambió desde entonces.

## 3. La alineación, como el *blueprint* de Tao

En el proyecto PFR, cada enunciado escrito para humanos está enlazado a su forma en Lean. Un grafo
de dependencias se genera solo y pinta de verde lo que ya está verificado. Aquí la cadena es más
larga, porque tiene un eslabón más:

> afirmación del volumen → resultado del paper (id estable) → marca del Apéndice O → teorema de Coq

**«Dónde refutarlo».** Cada volumen cierra con esa tabla, y la tabla se genera desde
`manuscript/result-ids.json` y el Apéndice O, nunca a mano. Una guarda falla en tres casos:
- un resultado del volumen no tiene fila;
- la fila cita un id que no existe;
- la marca del volumen es más fuerte que la del Apéndice O.

Lo que ninguna guarda ve es si el enunciado llano conserva las hipótesis del paper. Eso lo hace la
lectura de árbitro de cada volumen (`plan-volumenes-2026-10-30.md`, §4, paso 5), con la tabla
como lista.

**El grafo.** El sitio muestra el grafo de las cuatro capas con los colores del Apéndice O: ⊢, ◐
y ∅. Hoy los volúmenes citan Coq directamente y no nombran el paper ni una vez, así que ese camino
no existe para el lector.

**La otra dirección.** Taleb no cita sus libros desde sus artículos, y la referencia no necesita la
divulgación. Una columna «volumen» en el Apéndice A, o la tabla de la guía de lectura, le daría al
académico la versión llana. *Decisión del autor: si el paper nombra la serie.*

**Lo que cambia para el lector:** de cualquier frase de un volumen se llega en tres clics a la
prueba que la sostiene o la refuta.

## 4. Lo que se toma de Taleb y de Wolfram

- **Taleb** publica la capa técnica entera y gratis en arXiv, y la revisa en el lugar (*Statistical Consequences of Fat Tails*, arXiv:2001.10488, revisado hasta 2025). Se toma eso. No se toma la falta de mapa: no hay una tabla pública que diga qué artículo sostiene qué libro, y la tabla «Dónde refutarlo» es justamente eso.
- **Wolfram** publicó *A New Kind of Science* gratis en línea desde 2004, y entero desde 2017. Las críticas se concentraron en el crédito al trabajo previo y en un alcance mayor que lo mostrado. Por lo tanto cada volumen acredita el trabajo previo con identificador, igual que el paper, y la mesa del forastero de `editorial-review` corre sobre cada volumen.

## 5. Lo que esto reordena

La lista de trabajo del comité (`editorial-comite-2026-11-06.md`, §4) se lee ahora en este orden:

1. **Discrepancias entre la serie y el paper**, que ahora bloquean la publicación: los ítems 1, 2 y 4, las condiciones del Resultado 2 en el [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] (ítem 6) y los identificadores distintos (ítem 12).
2. **La tabla «Dónde refutarlo», generada y con guarda**, en los ocho volúmenes.
3. **El rigor de la referencia:** los axiomas de §6.4 (ítem 3) y las hipótesis de la Proposición 25 (ítem 5).
4. **El formato:** etiqueta, edición y erratas para la primera edición en PDF.
5. **La capa del medio:** un cuaderno por volumen.

## 6. Decisiones del autor

1. **Decidido (2026-11-06):** el texto sigue en CC BY 4.0, y el código va bajo MIT (`LICENSE`, `LICENSE-CODE`, `CITATION.cff`).
2. **Decidido (2026-11-06):** cada edición es una etiqueta `edicion-N` con su DOI de Zenodo. La abre un cambio en un enunciado, una hipótesis o una marca, y el PDF de la web es siempre la última edición etiquetada (`ERRATA.md`, `.zenodo.json`).
3. **Decidido (2026-11-06, con el skill `editorial-review`):** tercera persona, como el paper (STYLE_GUIDE §XXIV). Lo que hace leíble a un libro de divulgación es la cuenta hecha frente al lector, con números chicos, un ejemplo que corre y oraciones cortas, y eso ya lo exigen la prueba de Paenza, la de contexto y la cadencia. Una primera persona que convence acercaría la serie al registro de manifiesto, el riesgo del §4 del skill. La segunda persona queda en los laboratorios, que son la capa del medio.
4. **Decidido (2026-11-06):** el paper no nombra la serie. Lo decide la regla de las capas del §8: una capa inferior no conoce a una superior.
5. Cómo cierra el [volumen 9, *El peso de la clave correcta*][v:94a8b2bf] mientras el noveno no exista.
6. Cuándo se traduce, siempre sobre una edición congelada.


## 7. Construido el 2026-11-06

> **Reemplazado en parte por el §8** (2026-11-07): los laboratorios hechos son académicos y ya no citan volúmenes con `[[vol:]]`; la guarda `test_every_volume_is_run_by_some_lab` se volvió `test_every_volume_page_links_the_lab_that_runs_its_example`. Las notas de «capa del medio» de los §1 y §5 son la lectura anterior a las cuatro capas.

- **Capa del medio.** Los volúmenes 5 y 8 tienen su panel: en el laboratorio del campo, la persona sola en una dimensión; en el del autómata blando, el paso sorteado contra el redondeado. Los ocho volúmenes están citados por algún laboratorio con `[[vol:<id>]]`, que la plantilla resuelve. Guarda: `test_every_volume_is_run_by_some_lab`.
- **Formato.** `analysis/build_volumes_web.py` publica en el sitio `serie.html` y una página por volumen, desde la misma fuente que el paper. Las citas al paper llevan al enunciado en `paper.html`. `analysis/build_pdf_typst.py` da a cada volumen su PDF, con el commit de git en la huella.
- **Alineación.** La columna «En el paper» de cada volumen (§3) la genera `analysis/donde_refutarlo.py`, y los conteos son plantillas (`analysis/counts.py`).
- **Ediciones.** `ERRATA.md` fija el esquema y `.zenodo.json` los metadatos del archivo. Falta encender la integración de Zenodo con GitHub, que pide la cuenta del autor, y etiquetar `edicion-1`.

## 8. Las cuatro capas (autor, 2026-11-06)

La hoja de ruta del trabajo, publicada en `README.md` («Las capas») y en STYLE_GUIDE §XXV:

| Capa | Textos | Laboratorios | Estado |
|---|---|---|---|
| 1. Divulgación | notas para el público general | de divulgación | por escribir |
| 2. Introductoria | los ocho volúmenes | introductorios | escrita |
| 3. Académica | el paper | académicos | escrita |
| 4. Datos duros | Coq y el código | demostraciones y software real | escrita |

**La regla** es la de una arquitectura de software en capas. Una capa cita sólo a la que tiene
inmediatamente debajo, y nunca a una de arriba. Los laboratorios no son una capa: cada uno
pertenece a una, como los cursos de un nivel. La voz sigue a la capa, así que los volúmenes, que
son la capa introductoria, hablan en tercera persona.

**Lo que la regla contradice en el árbol del 2026-11-06**, medido:

| Dirección | Qué hay | Por qué viola |
|---|---|---|
| volúmenes → Coq | las columnas «Teorema» y «Archivo» de cada tabla «Verificación», y la frase sobre `coq/` | baja dos capas |
| paper → serie | el enlace «La serie» en la barra de `paper.html` (`analysis/build_web.py`) | sube |
| Coq → volúmenes | 7 archivos `.v` nombran el título de un volumen (la regla de `tests/test_volume_refs.py` lo pedía) | sube dos capas |
| Coq → paper | 170 archivos `.v` nombran un resultado del paper en sus comentarios | sube |
| laboratorios | ninguno tiene capa asignada, así que sus citas no se pueden juzgar | sin capa |

**Lo que no viola:** la columna «En el paper» de los volúmenes baja una capa, y los laboratorios
que corren el ejemplo de un volumen son introductorios, así que citar ese volumen y el paper les
corresponde.

**El orden para corregirlas:** primero asignar a cada laboratorio su capa, en un registro. Después,
una guarda de dependencias que lea el registro y falle en cada cita hacia arriba o de dos capas. Se
arreglan las cuatro direcciones, y la de Coq → paper baja con un techo que sólo puede bajar, como
la cadencia. Las tablas que unen dos capas se mudan a la de arriba: la de volumen → Coq ya existe
como el Apéndice O del paper.

**Corregido el mismo día** (guarda `tests/test_layers.py`):
- cada página tiene su capa en `analysis/nav_map.py`. Los laboratorios hechos son académicos, así que ninguno cita un volumen; la página de cada volumen enlaza el suyo (`VOLUME_LABS`);
- los volúmenes terminan en «En el paper», con dos columnas, y no nombran Coq ni código;
- la página del paper no enlaza la serie, y sus chips y su barra filtran por capa;
- ningún `.v` ni `coq/TEST_SUMMARY.md` nombra un volumen;
- los `.v` que nombran el paper quedan bajo un techo de 211 que sólo baja. Los dos archivos del día ya no lo nombran.

Queda abajo de ese techo, a propósito: los nombres de teoremas como `proposicion24_ii_state` y `lema3_action_model`. Son identificadores, y cambiarlos rompe a quien los cita.

## 9. El puente entre la divulgación y la capa introductoria (autor, 2026-11-07)

> *La libertad es la derivada del vínculo entre una persona y su entorno, leída desde ella. Esa
> derivada tiene dos partes: una es la forma de un paisaje, con pozos y lomas; la otra es la semilla
> de un giro que ningún paisaje produce. Un autómata la muestra a escala: si una regla lee con algo de duda, su
> lectura depende de cada celda según el promedio de cuánto cambia la regla al dar vuelta esa celda.*

**Por qué es un puente.** Funciona en las dos capas. En la divulgación se lee sin matemática, y
cada expresión corresponde a un término de un resultado, así que al bajar a los volúmenes no hay nada
que corregir. Quien la cambie tiene que conservar cada correspondencia.

| Expresión | Qué es | Dónde |
|---|---|---|
| la libertad es la derivada del vínculo entre una persona y su entorno, leída desde ella | una **definición**: el jacobiano del sistema acoplado, leído desde la persona. Las dos libertades del paper son dos lecturas suyas: la pendiente $1-\gamma$ (Definición 4) y cuánto se multiplica un desplazamiento de la persona, $\lvert\lambda\rvert$ (Definición 5). «Vista desde la persona» deja afuera lo que el entorno hace solo. **Alcance:** en el filo $\lvert\lambda\rvert=1$ decide la derivada a lo largo del recorrido (el exponente de Lyapunov, §4.3); donde la dinámica es sólo Lipschitz, las mediciones del paper son diferencias finitas, y la derivada es su límite | Definiciones 4–5, §4.3, Proposición 7 |
| es la forma de un paisaje, con pozos y lomas | la parte simétrica, el hessiano de una energía; «lomas» incluye los puntos de silla | Proposición 7; Proposiciones 24 y 25 |
| es la semilla de un giro que ningún paisaje produce | la parte antisimétrica $A$, el **giro** (*spin*) de la mecánica de medios continuos: cuánto rotan los estados vecinos unos respecto de otros. Un campo que baja por un paisaje tiene $A=0$. **No promete que las trayectorias den vueltas**, cosa que pide autovalores complejos (Proposición 7(i) sólo acota $\lvert\mathrm{Im}\,\lambda\rvert\le\lVert A\rVert$), y la separación depende de las unidades (`DiagonalGaugeSymmetrization.v`) | Proposición 7(i), Proposición 25 |
| con algo de duda | $\sigma=\tanh\tau<1$; sin duda el factor se anula y no hay respuesta | [volumen 7, *Empujar una regla*][v:8b1b0f28], Resultado 3 |
| su lectura depende de cada celda | «lectura» con su sentido registrado de los volúmenes 6–8: $\partial b/\partial a_l$; se deriva la lectura, con la regla fija | ídem |
| según (y «a escala», que enmarca el ejemplo) | la proporción: el factor $\tau(1-\sigma^2)$, positivo y el mismo para todas las celdas. «Según» no afirma igualdad, así que no hace falta otro «a escala» | ídem |
| el promedio de | el operador $\mathsf R_\sigma$, sobre los vecindarios que la duda mezcla | ídem |
| cuánto cambia la regla al dar vuelta esa celda | $D_l\varphi$, salvo el ½ que absorbe la escala | ídem |

**Lo que se descartó, y por qué.**
- **«La libertad es el hessiano…»:** un hessiano es simétrico y no puede llevar el giro, y la
  libertad-de-meta es una pendiente, no una curvatura.
- **«…es el jacobiano…», como afirmación sobre las libertades del paper:** cada una es una lectura
  del jacobiano, no la matriz. Como **definición** de la libertad en general, «es la derivada» sí
  vale, y las dos del paper quedan como sus lecturas (autor, 2026-11-07: «busco una tesis o
  definición, debería ser la libertad es»). Antes decía «se lee en».
- **«Energía libre»:** define la libertad con su propia palabra.
- **«Hace que las reglas corran»:** pide contexto que la frase no da.
- **«Suavizado por la temperatura»:** en abstracto no hay calor, y la temperatura es la duda.
- **«Empujón», «sensibilidad», «influencia», «respuesta»:**
  - «sensibilidad» ya tiene en el [volumen 5, *La Reina Roja de las reglas*][v:ef502799] un sentido más
    estrecho, el del equilibrio;
  - «influencia» es un término técnico del paper, un promedio de cuadrados;
  - «respuesta» nombra también el resultado.

  La tesis pide una sola palabra, «derivada».
- **«Su derivada… es»:** derivaba la regla en vez de lo que devuelve, y afirmaba una igualdad donde
  hay una proporción. «A escala» la arregla y se lee en las dos capas.
- **«…es, a escala, cuánto cambia la regla, en promedio, al dar vuelta…»:** decía lo mismo, pero
  con dos incisos que cortaban la oración; «el promedio de» hace del inciso un sustantivo.

- **Quitar «el promedio de»:** la frase sería falsa, no sólo menos precisa.
  - Con la mayoría en $(+1,+1,-1)$, la celda de la derecha no cambia la regla (derivada $0$), pero
    lo que devuelve con duda tiene derivada $3/8$, a escala.
  - Con duda alta, el signo se puede dar vuelta.
  - Ninguna escala lleva $1,1,0$ a $5/8,5/8,3/8$: el promedio cambia la forma, no sólo el tamaño.

- **«…del acoplamiento…»** (lectura adversarial, 2026-11-07): en la Definición 3 y en los volúmenes
  1–2 el acoplamiento es $\gamma=u'(v)$, así que «su derivada» era $u''(v)$, una derivada segunda, y
  la tesis se leía mal en su primera palabra técnica. Ahora la guarda `tests/test_thesis.py` exige
  que cada palabra registrada en `TERMS` se use con su sentido.
- **«…es un giro»:** la lectura adversarial la marcó como falsa, y la marca era exagerada. La parte
  antisimétrica sí es un giro de lo cercano, el *spin*. Lo que no garantiza es que las trayectorias
  den vueltas. «Hace girar» lo dice sin prometer eso.
- **«Un ejemplo son las reglas…»** ilustraba la libertad de una regla, algo que el paper no afirma.
  Ahora el ejemplo es de la derivada.
- **La definición sin «vista desde la persona»:** incluía lo que el entorno hace solo, como una marea
  que oscila; eso no es libertad de nadie.

- **Recuperar el tono (2026-11-07).** La versión corregida tras la lectura adversarial era exacta y
  plana. Se volvió a «vínculo», «es la forma», «es un giro», «a escala». Dos de los descartes
  adversariales eran exagerados: el giro sí es un giro, de lo cercano, y la dinámica propia del
  entorno sí cuenta cuando está acoplada, por eso «leída desde ella» y no un recorte. «Derivada»
  aparece dos veces. Al bajar la carga se cambia el orden, no las imágenes; «en proporción al
  promedio» se probó y se descartó por apagar el tono.

- **«La semilla de un giro» (comité, ronda 3, 2026-11-07).** «Es un giro» seguía leyéndose como
  una promesa de que las trayectorias dan vueltas, y la parte antisimétrica no la hace: sólo la
  permite. «Semilla» conserva la imagen y dice lo que el resultado da. Las imágenes de la tesis
  aterrizan ahora en un volumen: «paisaje» y «giro» en el [volumen 5, *La Reina Roja de las reglas*][v:ef502799], «duda» en el
  [volumen 7, *Empujar una regla*][v:8b1b0f28] (`IMAGE_WORDS` en `tests/test_thesis.py`).
- **Los dos «dos».** La tesis dice que la derivada «tiene dos partes», y el paper tiene dos
  libertades. No son lo mismo: las dos libertades son dos **lecturas** de la derivada (la pendiente
  y el factor de un desplazamiento), no sus dos partes (la simétrica y la antisimétrica). El README
  lo dice en «Cómo se mide», en una frase, para que nadie empareje partes con libertades.

Las reglas no son una segunda tesis: son un ejemplo de la primera.

## 10. Las raíces y el peso (autor, 2026-11-07)

**Por qué existe.** Cuatro meses después del primer borrador todas las guardas pasaban y la esencia
faltaba en la puerta. Lewin, sujeto de la primera oración del 2 de julio, no aparecía en ninguno de los
ocho volúmenes. El experimento con el que empezó el proyecto no tenía volumen. Y el texto que habla del
texto ocupaba un tercio del cuerpo. La lectura que lo encontró es `reviews/division/la-esencia-2026-11-07.md`.
El proceso para repetirla es el skill `essence-finder`.

**Las siete raíces.** Vienen de la sesión de origen (`sources/lewin-former-session.md`), del primer
borrador (`git show af11d5a:manuscript/paper.md`) y de la versión del 3 de julio. Sus marcadores viven en
`analysis/essence_check.py`, y la guarda en `tests/test_essence.py`.

| Raíz | La idea | En el paper | Volumen que la lleva | Lo que falta |
|---|---|---|---|---|
| `lewin` | la conducta es la persona leyendo su entorno, $B=f(P,E)$; formalizado al mínimo, eso es la atención. Lewin es el sujeto | Definición 1, Observación 1 (§2.1); el resumen | [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] (2026-11-07) | — |
| `respuesta` | el entorno es un segundo jugador, y la libertad es su respuesta, una derivada: $1-\gamma$ | Definiciones 3–4 (§3.1) | [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] | — |
| `medir` | no se siente, se mide, y medir cuesta; si el campo es cautivo, dejar de empujar y cambiar el juego | Proposición 2, Corolario 8 (§3.2) | [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] | — (2026-11-07) |
| `seguir-jugando` | la vida es una secuencia entre nacimiento y muerte; el fin no es ganar sino seguir jugando | §4, §4.4, Apéndice D | [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] | — (2026-11-07) |
| `identidad-cultura` | identidad y cultura son dos autodestilaciones; su competencia da socialización o liderazgo, $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$; el ciclo descongelar, mover, recongelar | §2.2, §4.6 (Observaciones 18 y 21), Apéndice J | [volumen 3, *Identidad y cultura*][v:7c108629] (2026-11-12, con una segunda costura que el autor aprobó) | — |
| `patron-persona` | el autómata es una persona en su tablero: un *glider* sigue siendo él mismo mientras se mueve | §2.3 | [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] (2026-11-07) | — |
| `cierre` | libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el campo, y que puede seguir jugando | §7 y el resumen | [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] (2026-11-07) | — |

**El segundo hilo.** Los volúmenes 3 a 8 no son raíces, y no por eso sobran. Cada uno se apoya en una:
- [volumen 4, *La carrera de las reglas*][v:90e04893] y [volumen 5, *La Reina Roja de las reglas*][v:ef502799] llevan la
  `respuesta` al nivel de las reglas, con su tercer régimen, la Reina Roja;
- [volumen 6, *La atención tiene energía libre*][v:e4265d85] es el mecanismo de `lewin`;
- [volumen 7, *Empujar una regla*][v:8b1b0f28], [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25] y
  [volumen 9, *El peso de la clave correcta*][v:94a8b2bf] hacen de los autómatas una pregunta propia, qué
  reglas sobreviven, que no es `patron-persona`.

Se presentan como segundo hilo, no como la tesis.

**El peso: que lo principal sea lo principal.** Cuatro reglas, medidas por `essence_check.py`:
1. **En la puerta van las raíces, con sus palabras, y el mecanismo después.** La puerta es el resumen y
   §1 del paper, la página de la serie y la apertura de cada volumen-raíz. Meta: las siete raíces en la
   puerta del paper (hoy, una).
2. **El texto sobre el texto sólo baja.** Hoy es el 33 % del cuerpo: §1.1, §5, §6.1, §6.3 y §6.4. En el
   primer borrador era cerca del 5 %, y la meta es volver a menos del 15 %. Lo corta el skill
   `self-description-cutter`.
3. **La serie pesa en las raíces.** Hoy el 26 % de sus palabras está en volúmenes que son hogar de una
   raíz, y la meta es la mitad. Se llega agregando volúmenes-raíz, no recortando el segundo hilo.
4. **La herramienta del momento no entra a la puerta.** En julio fue el juego lento y en octubre el
   análisis booleano. El resultado más difícil de probar no es por eso el más importante. Antes de
   poner un resultado técnico en el resumen o en un título, se pregunta a qué raíz sirve.

**Cada cuánto.** Al empezar una edición, después de cada ronda del comité, y siempre que alguien diga
que «se perdió algo». El plan que nace de esta sección es `reviews/division/plan-esencia-2026-11-07.md`.

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:46cbea25]: ../../manuscript/volumen-8-reglas-que-sobreviven-al-calor.md "vol:46cbea25-a588-482f-a0d4-3013e5c1bd88"
[v:5e21a45c]: ../../manuscript/volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:7c108629]: ../../manuscript/volumen-3-identidad-y-cultura.md "vol:7c108629-60e3-4853-93d6-7c61ab4faedd"
[v:8b1b0f28]: ../../manuscript/volumen-7-empujar-una-regla.md "vol:8b1b0f28-0d38-419a-ad40-24271dac97b1"
[v:90e04893]: ../../manuscript/volumen-4-la-carrera-de-las-reglas.md "vol:90e04893-b645-40ee-9ce5-2c7215902e52"
[v:94a8b2bf]: ../../manuscript/volumen-9-el-peso-de-la-clave-correcta.md "vol:94a8b2bf-80f7-40c4-8608-5332b817a790"
[v:dee69cb0]: ../../manuscript/volumen-1-la-libertad-se-mide.md "vol:dee69cb0-b295-48ff-b3ad-7f90ab779f60"
[v:e4265d85]: ../../manuscript/volumen-6-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17-4e2e-84b0-a7c0f9b881cb"
[v:ef502799]: ../../manuscript/volumen-5-la-reina-roja-de-las-reglas.md "vol:ef502799-8b23-444f-9566-57348bad9485"
