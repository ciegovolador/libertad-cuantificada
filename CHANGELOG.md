# Changelog

Todos los cambios notables sobre la rama por defecto, con fecha. Formato
basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/); las
versiones son etiquetas `git tag` cuando existen (el proyecto todavía no
parte de versiones formales — hasta entonces, el encabezado es el `HEAD`).

El paper, los `.v` y los laboratorios viven en `manuscript/`, `coq/` y
`artifacts/`; las auditorías de rigor quedan registradas en `reviews/`.

## HEAD (sin versionar)

### Mecanizado (2026-11-19, los huecos que dejaron las lecturas)

Seis afirmaciones que el paper hacía con más fuerza que su Coq, ahora probadas en las dos toolchains:
- **Observación 7**: con paso $\eta L<2$, toda órbita del mapa converge a ritmo geométrico
  (`TanhResidualMapConvergence.v`), sin compacidad.
- **Apéndice C**:
  - el principio de Gibbs con $R$ general, borde del símplex incluido (`GibbsVariationalGeneralR.v`);
  - la posterior del denoiser como atención en cualquier dimensión (`TweediePosteriorIsAttention.v`);
  - la identidad de Gini para vectores (`VectorGiniIdentity.v`).

  Las dos filas del Apéndice O pasan de ◐ a ⊢.
- **Proposición 7(iii-bis)**: la cota de Bendixson es exacta con $bc>0$ de cualquier signo.
- **Proposición 23(v)**: «no es mínimo local» a $k$ y $m$ generales.

La reducción de K.2 a la Proposición 9, como estaba escrita, era falsa: con la regla multiplicando
al estado, el campo lento no es lineal. K.2 la limita ahora a la instancia de la Proposición 9. Una guarda nueva,
`test_result_pointers_name_where_the_result_lives`, comprueba que cada «Resultado N (Apéndice X)» nombre el
lugar correcto, y encontró dos punteros equivocados. Una relectura de los cambios dejó cinco medios, arreglados.

### Corregido (2026-11-19, los 67 hallazgos medios de las lecturas, y el PDF que parecía viejo)

- **El PDF**, por cuarta vez. No había nada desactualizado: el pie nombraba sólo el último commit, de cinco
  días antes, porque el trabajo no estaba commiteado. Ahora el pie dice la hora de construcción y la fecha
  del commit, y «con cambios sin commit» cuando los hay (`test_the_footer_says_when_the_pdf_was_built_…`).
- **Las lecturas**:
  - 47 hallazgos medios de los tramos 03–13 arreglados, 2 rechazados con razón y 2 que ya estaban arreglados;
  - los 12 de 01 y 02 arreglados aquí, entre ellos la Observación 25, que acota el margen por la
    susceptibilidad y no «el producto de las dos libertades»;
  - el estado de cada uno, en `reviews/division/lecturas-edicion-1-2026-11-14/SINTESIS.md`.
- **Las monografías**:
  - el artículo traía dos portadas y ninguna referencia;
  - «Lo que usa» no traía las definiciones que cita cada enunciado;
  - el extractor no veía enunciados en cita anidada;
  - las piezas chicas sólo repetían lo citado dos veces.

  Cada caso tiene su guarda en `tests/test_monographs.py`.
- **Scripts nuevos**: `analysis/delay_sign_axis_sweep.py`, para el barrido de retardo y signo. El censo de reglas
  balanceadas queda certificado para todo $T>0$ con una cuenta de Sturm exacta.

### Cortado (2026-11-19, séptima pasada de esencia)

El origen (`af11d5a`, `2ab3148`) contra el paper de hoy: las siete raíces y las 51 ideas siguen
(`reviews/division/esencia-septima-2026-11-19.md`). Se cortaron 629 palabras:
- en el resumen, el autómata y la tesis dichos dos veces;
- en §1, la lista de monografías, que contaba mal;
- en §6.1, dos recapitulaciones sin literatura;
- en §6.2, RSI y DPO, que viven en `sources/`, con las ocho referencias que sólo ellos citaban.

Se arreglaron dos copias de defectos de las lecturas (§6.1 ítem 6, el delta de §6.2). El resumen pasó de
438 a 409 palabras y la autodescripción de 7,8 a 7,2 %, con los techos bajados.

### Corregido (2026-11-19, las lecturas de la edición 1)

Trece lectores leyeron entero el artículo, sus cuatro monografías, el aparato y la serie, en dos papeles:
recién llegado y árbitro hostil (`reviews/division/lecturas-edicion-1-2026-11-14/`). Con la suite en verde
encontraron 11 defectos altos. Los 11 se verificaron contra el texto y se arreglaron:
- **Observación 24**: el margen de continuación es $\eta\mu(R_0-1)$ sólo con paso chico. Con paso mayor es
  $2-\eta\mu(R_0-1)$, y pasado 2 la cultura es inestable. Hay cuatro lemas nuevos en `TwoFreedomsJointLaw.v`.
- **Observación 7**: el criterio exacto es el local del mapa; la estabilidad global vale para la ecuación
  diferencial. La global del mapa queda abierta.
- **Observación 4 y §2.1**: la transmisión es cero sólo con regiones fijas y sin *weight decay*. En el juego
  acoplado las regiones las mueve el otro jugador.
- **K.1**: sólo 5 de los 12 estacionarios medidos son instancias del Teorema 1(ii).
- **Resto**:
  - F.4 nombra las 8 reglas lineales y cuenta 16 afines;
  - el corolario de H.7 queda limitado a conjugaciones que llevan virtudes a virtudes;
  - B.4 declara el orden de coordenadas;
  - la Proposición 25 nombra sus cláusulas no mecanizadas;
  - la apertura de L no ata dos bivectores de espacios distintos;
  - la constante de monotonía es $m_G$;
  - el juego lento repite §2.2 en «Lo que usa del artículo», con guarda.

Quedan unos cincuenta hallazgos medios, listados en la síntesis.

### Agregado (2026-11-13, tarde, las tres preguntas sobre las monografías)

- **Cada monografía se lee sola en lo que usa.** El PDF de cada una trae «Lo que usa del artículo»: los
  enunciados de los que depende (toda Definición citada y todo resultado citado dos veces o más),
  cortados de `paper.md` al construir. Guarda: `test_each_monograph_restates_what_it_relies_on`.
- **`analysis/edition_check.py`** responde cuándo etiquetar `edicion-1` con una lista de bloqueos. Hoy
  hay cinco, entre ellos la última corrida de CI en `main`, que falló.
- Los borradores de las puertas de K, E, J y H, para la firma del autor, están en
  `reviews/division/editorial-monografias-2026-11-13.md`, §5.

### Corregido (2026-11-14, el PDF viejo, tercera vez)

- **Causa:** las fuentes cambiaron después de la última construcción del PDF (las puertas de las
  monografías, los volúmenes 7 y 9), y nada lo notaba.
- **Arreglo:** cada PDF del sitio guarda el hash de la fuente con la que se construyó
  (`<nombre>.srchash`). `test_site_pdfs_are_built_from_the_current_source` falla cuando una fuente cambió
  y su PDF no, y el enlace dice «(desactualizado)».
- Los 16 PDF (paper, nueve volúmenes, seis piezas de la capa académica) se reconstruyeron.

### Corregido (2026-11-13, tarde, el PDF viejo otra vez)

- **El archivo era nuevo; el navegador mostraba el viejo.** El servidor local no mandaba `Cache-Control`.
  Sin él, un navegador da por fresco un archivo durante cerca del 10 % de su edad, y el PDF del 2026-10-30
  quedaba «fresco» un día y medio. El *service worker* tampoco ayudaba: su `fetch()` de red respondía
  desde la caché HTTP del navegador.
- **Arreglo, en tres capas.**
  - `server_handler.py` manda `Cache-Control: no-cache`.
  - El *service worker* revalida cada pedido de red (`cache: 'no-cache'`).
  - Cada enlace a un PDF (paper, portada y volúmenes) lleva el hash de su contenido,
    `paper.pdf?v=<hash>`, como ya lo llevaba `site.css`: un PDF nuevo tiene una URL que ninguna caché
    vio.
- **La guarda** ve los enlaces con hash, falla si el hash no coincide con el archivo (el PDF se
  reconstruyó y la página no), y falla si deja de encontrar enlaces.

### Agregado (2026-11-13, el artículo y sus monografías compañeras)

- **La capa académica se lee como seis piezas de una sola fuente**, por decisión del autor («cada
  apéndice es una monografía compañera»):
  - el artículo *Libertad cuantificada* (cuerpo, B, C, D, G);
  - tres monografías: *El juego lento de las reglas* (K, L.1–L.2), *Reglas de autómatas que
    sobreviven al calor* (E, F, L.3–L.4) y *La instancia softmax, medida* (J);
  - *Lecturas y propuestas* (H, M);
  - el aparato (A, I, N, O, referencias).
  Nada se movió ni se renumeró.
- **El registro, la guarda y la construcción.** `analysis/monographs.py` declara cada pieza con su
  lector y su promesa. `tests/test_monographs.py` exige que cada palabra pertenezca a una sola pieza y
  pone techos a las citas entre monografías. `build_all.sh` construye los seis PDF en
  `artifacts/monografias/`, cada uno con su puerta «Qué promete». §1 nombra las tres monografías.
- **El PDF de una fuente sin tablas** (H y M) ya no se toma como un cambio de formato de pandoc: la
  alarma sólo suena si hay tablas en una forma desconocida.

### Corregido (2026-11-13, el PDF viejo después de construir)

- **Causa.** La copia del PDF al sitio esperaba una etiqueta `edicion-N` sobre un árbol limpio. Nunca hubo
  ninguna, así que el sitio local servía un PDF sin seguimiento del 2026-10-30, llamado «la última
  edición». Las páginas, además, decidían el enlace mirando `artifacts/paper.pdf`, que es otro archivo,
  y los volúmenes nunca llegaban al sitio.
- **Arreglo.** `build_pdf_typst.py` copia siempre el PDF del paper y los de los volúmenes al sitio
  local, con «Borrador, no es una edición» en cada página. Borra los PDF de volúmenes cuyo fuente ya
  no existe (seis, de la numeración vieja). Los enlaces miran el archivo que enlazan. `--html-only`
  deja el sitio sin PDF, ni uno viejo. `publish_web.py` se niega a publicar un borrador: la regla de
  ERRATA se cumple al publicar, no al construir.
- **Guardas** (`tests/test_build_pdf_sources.py`):
  - todo enlace a un PDF del sitio apunta a un archivo;
  - se detectan los PDF de volúmenes viejos;
  - el borrador lo dice en el pie;
  - publicar rechaza un borrador.

### Corregido (2026-11-13, noche, quinta vuelta: todas las capas)

- **Los apéndices y la serie se leen como el origen.** Las frases se partieron sin cortar contenido. En los apéndices pasaron de 40,6 a 22,5 palabras por frase y de 41,6 % a 3,5 % de frases de más de 40. En la serie, de 24,6 a 19,7 palabras y de 10,6 % a 0,4 %. El primer borrador tenía 23,4 y 7,9 %. No se perdió ninguna afirmación, fórmula ni número.
- **La medida cubre todas las capas.** `layer_noise` parte por párrafo, así que un título, un ítem o un pie no se pegan a la frase siguiente, y una frase puede empezar con «, $ o «(ii)». Guardas: `APPENDIX_NOISE_CEILING` y `SERIES_NOISE_CEILING`.
- **§3.1 decía «el único puente formal»** entre la pendiente y la conducta. Era falso desde la Observación 25, y además remitía a un ítem de N sobre otro par. §6.1 suma las ligaduras de las Observaciones 23–25.
- El resumen bajó de 471 a 438 palabras.

### Corregido (2026-11-13, noche, la cuarta vuelta: idea por idea)

- **Un libro de 51 ideas del origen** (`ORIGIN_IDEAS`, guarda `test_no_idea_of_the_origin_leaves_the_paper_silently`). Una idea sólo sale del paper con su razón y su commit. Encontró dos ideas raíz que la serie no tenía:
  - la subjetividad del campo («el mismo entorno, leído por otra persona, da otro campo»), ahora en el volumen 6;
  - el cuasi-equilibrio estacionario de Lewin como el umbral de la segunda libertad, ahora en el volumen 2, con Lewin (1947) y su DOI.
- **El Apéndice F remite a §2.3** en vez de repetirlo.
- **Las frases del cuerpo, partidas sin cortar contenido.** 23 → 0 frases de más de 60 palabras y 82 → 7 de más de 40. La frase media de `prose_noise` pasó de 31,2 a 21,7 palabras, por debajo del primer borrador (23,4). Los techos bajaron. La prueba de no vacuidad del detector de ruido ahora fija los números del borrador, en vez de exigir que el borrador sea «más silencioso que hoy», premisa que falló por éxito.

### Corregido (2026-11-13, tarde, lo diferido)

- **Observación 25 (el paso ata las dos libertades).** Bajo monotonía fuerte, la susceptibilidad del equilibrio a un empujón es a lo sumo $1/\mu$. Con el multiplicador lento $1-\eta\mu$, el producto de las dos libertades queda acotado por el paso. Estaba mecanizada (`GoalFreedomMeetsContinuation.v`) sin fila en el Apéndice O, y su único hogar era la lista de problemas abiertos. Es la gemela de la Observación 24: la primera ata las dos libertades por el paso, la segunda por el esfuerzo compartido.
- **N.11 atribuía «está mecanizada» a la identidad de Parseval**, que no tiene archivo Coq. Lo mecanizado es el camino de la Observación 16, y Parseval es de O'Donnell (2014).
- Guarda nueva: dentro del Apéndice N, toda afirmación de mecanización nombra su resultado. Sobre el texto anterior encuentra 3.
- Decididos y conservados, con su razón en el plan: la comparación de motivos de K.4, el §2 del volumen 3, la medición k=3 y las reexplicaciones de los volúmenes 6–9.
- La guarda que leía el conteo de axiomas acepta la frase al comienzo de oración. El alcance de la regla nula («estado rápido fijo, fuera del equilibrio rápido») volvió a su fila.
- `APLICAR.md` corre todas las pruebas que leen el paper, unas 300 en 16 segundos, en vez de una lista elegida.

### Corregido (2026-11-13, el corte grande, verificado ítem por ítem)

- **El paper pasó de 106.336 a 95.203 palabras** (−10,5 %). La serie perdió unas 650. Ningún enunciado,
  demostración, hipótesis, *id* ni fila del Apéndice O se tocó.
- **Cómo se aplicó.** Trece lectores fueron uno por uno sobre el paper y dos sobre la serie, con un
  procedimiento común (`reviews/division/esencia-lectura-2026-11-12/APLICAR.md`). Cada propuesta se
  verificó contra el texto actual y contra sus usos antes de aplicarla. Cada decisión (aplicada,
  movida, rechazada o diferida, con su razón) está en la tabla «Aplicado (2026-11-13)» de su tramo.
- **Rechazos con razón**, por ejemplo:
  - H.2 y H.3 no tenían desarrollo en `sources/`;
  - el *denoiser* de C es el contraejemplo de K.14;
  - H.5 y H.6 los citan los laboratorios;
  - el censo de E.3 lo guarda una prueba;
  - varias referencias tenían su única cita en el pasaje propuesto.
- **Lo que se corrigió al cortar:**
  - una oración falsa del Apéndice B, que decía que la parte (a) del Principio no estaba mecanizada y
    está ⊢;
  - el nombre *Game of Life*, devuelto a §1;
  - el contraste con Hopfield y Ramsauer, llevado a K.3;
  - la divergencia escalar de las reglas, devuelta a su fila del Apéndice O.
- **El Apéndice M se queda** (ítem 20), con sus resultados numerados; sólo se acortó su prosa.
- **Verificación cruzada entre tramos:** ninguna fórmula ni número del paper previo al corte falta.
  Las 159 fórmulas que el detector marcó eran pares de `$` mal emparejados, o están con otra notación.
- **Techos:** paredes 22 → 16, frases largas 55 → 48, punteros 13,6 → 12,0 por mil, meta 3,3 → 2,5 por
  mil. El piso de la serie en raíz sube a 34,8 %.

### Corregido (2026-11-12, noche, el resto del plan de la esencia)

- **El protocolo de la Proposición 10, ejecutado.** K.11 prometía «se mide por protocolo» sin estimador. En el caso lineal-cuadrático, $\widehat A$ recupera la forma cerrada con error menor que $10^{-10}$, y el régimen coincide con la Proposición 9(iv) en 447 de 447 pares (`analysis/k11_protocol.py`, `tests/test_k11_protocol.py`).
- **La rigidez no decide quién se pliega.** No entra en $R_0$ y fija sólo cuánto tarda la persona en volver a sí misma (Observación 18). Lo dicen §4.6 y el volumen 3, y la docstring del instrumento distingue su `lambda_identity`, la tasa de transmisión, de la rigidez de §2.2.
- **El recongelar de Lewin tiene forma en el juego de reglas.** Con $W_v$ inyectiva y sin *weight decay*, las reglas se congelan donde la capa rápida equilibra (K.1). La lectura descongelar = salir del cono disipativo no se sostuvo, y el mover queda fuera de la teoría (§4.6).
- K.13 dice por qué importa la estabilidad rápida: sin ella no hay $\gamma$.
- **La serie.** El volumen 1 cierra en «saberlo exige perturbarse y mirar la respuesta» y dice que la medida es relativa a una meta. Los volúmenes 4 y 5 nombran a la persona y al entorno, el 7 conserva a la persona, y el 8 y el 9 se atan a la tesis.
- **Cortes.** §6.2 RSI y DPO, de 725 a 272 palabras con todas sus citas. K.12, de 568 a 234. Los ítems de §6.1 que eran una lista de apéndices.
- Texto sobre el texto: 7,9 % del cuerpo. Los techos de ruido bajaron.

### Corregido (2026-11-12, la esencia leída entera: el trabajo de las raíces)

Una lectura completa por relevo (trece lectores, `reviews/division/esencia-completa-2026-11-12.md`)
encontró raíces nombradas pero no trabajadas, y resultados sin hogar.
- **El teorema que dice por qué hay dos libertades tiene enunciado.** Observación 24: en el instrumento,
  $\gamma R_0^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ por encima de la frontera, y más libertad-de-meta
  va con más margen de continuación. Observación 23: la libertad-de-meta sola no distingue un campo
  muerto de uno dominado. Observación 22: las tres lecturas de la frontera coinciden en signo. Las tres
  estaban mecanizadas y vivían en los problemas abiertos o en el Apéndice O.
- **La puerta dice la tesis.** El resumen pasó de 584 a 477 palabras, y «Qué es nuevo» dice qué es nuevo
  sobre la libertad. §1 nombra a Lewin y $B=f(P,E)$, que el Apéndice A ya le atribuía. El texto sobre el
  texto de §1 y §4.5 se cortó, y §7 termina en la línea de cierre del origen.
- **El *glider*, medido.** Ninguna de las 22 perturbaciones de una celda que lo tocan lo deja volver
  (`analysis/glider_push.py`): es la imagen del filo, no de un margen. Lo dicen §1, §2.3, §4 y el volumen 2.
- Lecturas rotuladas en los resultados que ya trabajaban una raíz: K.4, Proposiciones 22 y 25,
  Observación 13. El glosario tiene las filas de la tesis.

Guardas:
- `PROVED_IN_OPEN_PROBLEMS_CEILING`, ahora en 0;
- `NOISE_CEILING`, bajado;
- una regla horizontal ya no cuenta como párrafo de prosa en la cadencia;
- `tests/test_glider_push.py`.
- las fichas «probalo en el lab» del paper se buscan por id del registro y número de encabezado, no por *slug*: renombrar §4.5 rompió la construcción (`PAPER_LAB_CHIPS`, `build_web.chip_labs`);
- las tres Observaciones nuevas tienen su fila en `sources/coq-verification-table.md`, con su ubicación anterior entre paréntesis.

### Agregado (2026-11-12, el volumen 3, *Identidad y cultura*)

- **La raíz que faltaba tiene volumen.** El [volumen 3, *Identidad y cultura*][v:7c108629] trata la copia lenta (Observación 18) y la cultura que dura mientras la identidad transmitida supere a la norma (Observación 21). Muestra que el umbral es un cociente que el reloj no mueve, y prueba la parte del ciclo de Lewin que la cuenta representa: descongelar funciona, y subir la norma de nuevo disuelve lo adoptado. No refuta a Lewin: la norma del modelo no tiene contenido, y no puede representar el recongelar, que hace de lo nuevo la norma. Lo acredita a Lewin (1947, doi:10.1177/001872674700100103) y a Diekmann, Heesterbeek y Metz (1990), y lo corre en `lewin-lab#r0`.
- **La serie pasa a nueve volúmenes.** Los volúmenes 3–8 son ahora 4–9, y los ids sostienen todas las citas. Por decisión del autor, la regla de dependencias admite una segunda costura (`MAX_SEAMS = 2`): tres hilos nacen del volumen 2.
- **El constructor de la serie borra las páginas de volúmenes que ya no existen.** El renombre había dejado seis páginas viejas alcanzables.
- **El README** lista el volumen nuevo y deja de narrar su escritura («se escribe cuando…»). CITATION y `.zenodo.json` dicen «nueve».
- **Sin subtítulo con Lewin**, por decisión del autor.
- Todas las raíces tienen volumen (antes, una de siete), y el 33,8 % de la serie está en volúmenes-raíz (antes, 26,4 %).

### Corregido (2026-11-12, el volumen 3 después de su primera lectura de recién llegado)

El volumen pasaba todas las guardas, y una lectora sin contexto encontró trece defectos:
- **el ejemplo del reloj iba al revés**: con pasos dobles, cada tasa por unidad de tiempo se duplica (3, 2 → 6, 4), y el cociente sigue en 1,5;
- **«norma» nombraba dos objetos**, la rigidez de la copia lenta y la tasa de disolución; ahora son dos nombres, y la sección 3 dice que ninguna tasa es la rigidez;
- **la «refutación» de Lewin** era más de lo que el modelo puede decir;
- **los puntos, la estabilidad y las letras** estaban sin definir: $\dot c$, «estable», ⊢, y una $u$ y una $m$ que el volumen 2 usa con otro sentido;
- faltaban hipótesis: la suma entre 0 y 2 de la copia lenta, y $h(a-d)<2$ para que la cultura adoptada sea la que queda.

Lo que lo sostiene ahora:
- **`culture_multiplier_stable`** (`RateIsNotAMultiplier.v`, 16 Qed): con $R_0>1$ y $0<\eta(a-m)<2$, el factor en $u^*$ tiene tamaño menor que uno. La Observación 21 lo enuncia, y su fila del Apéndice O lo cita.
- **`LATIN_SHARED_BASELINE`** (`tests/test_series_symbols.py`): una letra latina que comparten dos volúmenes consecutivos tiene que estar reconocida. Antes, la guarda veía sólo las griegas.
- **Los conteos fuera de `DOCS` también se calculan.** `CITATION.cff` y `.zenodo.json` entran en `PLAIN`, donde `counts.py` reescribe y comprueba la frase. ERRATA entra en `DOCS`. ERRATA, la guía de estilo y el skill editorial dejan de decir cuántos volúmenes hay. La regla está en la guía de estilo, junto a «Un conteo se calcula».
- **La página de la serie y la prueba de los PDF cuentan los volúmenes desde los archivos.** La descripción de la página seguía diciendo «ocho», y la prueba de los PDF esperaba 8. Ahora ambas leen `counts.VALUES`, con una guarda en `tests/test_volume_pages.py`.

### Corregido (2026-11-12, el texto sobre el texto, por debajo del 15 %)

- **§6.1 reescrita frente a la literatura**, de 2.828 a 1.263 palabras. Cada ítem dice qué añade y a quién se lo debe, y conserva todas sus citas, dos de las cuales no aparecían en ningún otro lugar. Los enunciados repetidos y las marcas de estatus se fueron: viven en sus resultados y en el Apéndice O. El recuento de celdas del Apéndice E pasó a E.3, junto a sus tablas.
- **§5.1 condensada** a dos párrafos: el problema, dónde está y dónde está el detalle. Conserva las hipótesis que viajan con cada enunciado (regiones admisibles, borde semidefinido, horizonte finito, copias congeladas).
- **Texto sobre el texto: 18,2 % → 8,7 % del cuerpo.** §6.1 sigue contada como autodescripción, así que la cifra mide el corte y no una reclasificación. La cadencia mejoró y sus techos bajaron: muros 25 → 22, frases largas 66 → 59, corridas largas 3 → 2.
- **Guardas reapuntadas, no aflojadas.** El recuento de E.3 se busca donde esté, y sus números se comparan con las tablas. La sonda de marcas en línea inyecta su propio defecto. Cada resultado que el corte dejó sin puntero lo tiene donde ahora se lo nombra primero.

### Corregido (2026-11-07, el plan de la esencia, ejecutado)

- **Las siete raíces en la puerta del paper** (antes, una). El resumen abre con la línea de cierre del primer borrador y con Lewin como sujeto: «la idea viene de la teoría de campo de Kurt Lewin». Dice también «cambiar el juego» y «seguir jugando», y en §1 entran la socialización y el liderazgo ($R_0$, como lectura) y el *glider*.
- **La serie lleva seis raíces** (antes, una):
  - volumen 1: Lewin (1936, doi:10.1037/10019-000) y «dejar de empujar y cambiar el juego»;
  - volumen 2: la vida como un juego que se sigue jugando (Carse, 1986), el *glider* como ciclo en un tablero cerrado (verificado por simulación) y la línea de cierre.
- **Observación 21**: la cultura dura mientras la identidad transmitida supere a la norma. El cruce es transcrítico y sin histéresis, y la frontera es la razón $R_0$, invariante al reloj (`RateIsNotAMultiplier.v`, ya mecanizado). La lectura del ciclo de Lewin de la sesión de origen («subir la norma recongela») no se sostiene. Como la norma del modelo no tiene contenido, no representa el recongelar de Lewin, que hace de lo nuevo la norma; §4.6 lo dice desde el 2026-11-12.
- **El texto sobre el texto, de 33,1 % a 18,2 % del cuerpo.** 8,8 puntos son reclasificación: §5 es alcance y refutación, y sólo su lista de estado, ahora §5.1, es un resumen. El resto son cortes:
  - se cortaron §1.1 y §6.3, con sus frases propias llevadas a §2, §5 y L.3;
  - §6.4 pasó a ser el Apéndice O.1;
  - el resumen perdió un párrafo duplicado.
- **La página de la serie** separa «La tesis» del «segundo hilo» según `VOLUME_CARRIES`, y deja de escribir «ocho» a mano.
- **Guardas:**
  - el registro escribe el ancla de una subsección nueva de apéndice;
  - la guarda de conteos ve el número después del sustantivo («problemas abiertos —diez»);
  - Proposición 6 con su puntero;
  - techos bajados: frases largas 76 → 66, texto sobre el texto 33,2 → 18,3;
  - pisos subidos: raíces en la puerta 1 → 7.
- **Bloqueado, del autor:** el volumen de identidad y cultura necesita una segunda costura en la serie.

### Agregado (2026-11-07, las raíces y el peso)

- **Las siete raíces del trabajo**, leídas en la sesión de origen y en las versiones del 2, 3 y 9 de julio, con su mapa a los volúmenes y cuatro reglas de peso: estrategia editorial §10. La lectura es `reviews/division/la-esencia-2026-11-07.md`, y el plan, `reviews/division/plan-esencia-2026-11-07.md`.
- **`analysis/essence_check.py`** mide dónde está cada raíz (la puerta del paper, el cuerpo, los volúmenes) y cuánto pesa cada parte del cuerpo y de la serie. **`tests/test_essence.py`** guarda esas cifras con techos que sólo bajan y pisos que sólo suben, y exige que toda sección del cuerpo tenga clase.
- **Dos skills:** `essence-finder` (el control contra la deriva, desde el origen) y `self-description-cutter` (cortar el texto cuyo tema es el texto). `editorial-review` gana un §0 con las raíces y una mesa de esencia en el comité.

### Corregido (2026-11-07, comité editorial, ronda 3)

La lista entera de `reviews/division/editorial-comite-2026-11-07-ronda3.md`, cada punto desde la causa.

- **Matemática que el texto afirmaba sin teorema.**
  - **Corolario 8** (repetir el test de dos niveles decide el lado del filo): la probabilidad de equivocarse de lado es a lo sumo $\sigma^2/((k+1)(\lvert\gamma(v_1)-1\rvert-M\Delta v)^2)$. Lo prueba `RepeatedProbeChebyshev.v`, con Chebyshev para una esperanza abstracta. El volumen 1 lo afirmaba («repitiendo la medición») y el paper lo daba por abierto.
  - **Proposición 2** con la derivabilidad sólo en $[v_1,v_2]$, como dice su enunciado (`proposicion2_noisy_local`, `proposicion2_bias_bound_local`). Antes Coq pedía derivabilidad en toda la recta.
  - **Observación 20** (el margen de la reunión de la *softmax*) queda numerada, con su fila ⊢ en el Apéndice O. El volumen 8 citaba un párrafo sin número.
- **Hipótesis que faltaban en los enunciados:**
  - Proposición 25: $M$, $W_P$ y $W_E$ invertibles, en la existencia del equilibrio (la convergencia ya los implica, porque pide los dos lazos disipativos);
  - Proposición 24: $W_q$ invertible, en la tabla del K.10 y en el Apéndice N, con una guarda nueva (`prop24_wq` en `RESTATEMENTS`);
  - K.14: Lipschitz local, no global;
  - la raya degenerada: «tiende a 1».
- **Crédito:**
  - en el resumen, O'Donnell (el ruido booleano) y Ramsauer et al. (la energía de la atención);
  - en el volumen 5, Geshkovski et al. y Elhage et al.;
  - después de la Definición 5, Pimm (1984) y Scheffer et al. (2009);
  - Yang et al. (2024), después de la Proposición 16.
- **Capas.** `EmpujarUnaRegla.v` pasa a `CubePushResponse.v`, porque el nombre de un `.v` no puede llevar el título de un volumen. `tests/test_layers.py` detecta ahora títulos de volúmenes en `coq/`, y nombres de resultados del paper escritos como identificadores (`lema3_…`, `K.14`).
- **Guardas nuevas:**
  - una fila del Apéndice O sin archivo (`ledger_rows_without_a_file`);
  - un conteo de `Qed` de la tabla suplementaria que no coincide con su archivo;
  - una sección con más ⊢ que su tabla;
  - un resultado nuevo sin ancla, que ahora escribe `build_result_registry.py` reutilizando el id;
  - los enlaces de la página de la serie;
  - el desacuerdo entre README, CITATION, `.zenodo.json` y LICENSE;
  - las imágenes de la tesis que no aterrizan en un volumen.
- **El §VIII también en los volúmenes.** El volumen 8 narraba su propia escritura («Se escribe cuando…»); ahora dice el hecho. La guarda de autorreferencia leía sólo el paper, y ahora lee los ocho volúmenes, con un patrón para el proceso de escritura.
- **Ediciones.** El PDF lleva «Edición N» cuando hay una etiqueta, y la copia web de los PDF de los volúmenes queda atada a la edición.

### Corregido (2026-11-07, la tesis recupera el tono)

- La tesis vuelve a sus imágenes y conserva el rigor: «la derivada del vínculo entre una persona y su entorno, leída desde ella»; «es un giro», porque la parte antisimétrica es el giro de lo cercano; «un autómata la muestra a escala»; «su lectura depende de cada celda según el promedio…». «Lectura» se usa en su sentido registrado.

### Corregido (2026-11-07, la tesis tras una lectura adversarial)

- **La tesis** pasa a decir «la derivada de lo que hacen juntos la persona y su entorno, vista desde la persona». «Acoplamiento» es $\gamma$ en la Definición 3 y en los volúmenes 1–2, así que su derivada era una derivada segunda. La segunda parte «hace girar» en vez de «es un giro», y las reglas dan un ejemplo de la derivada, no de la libertad.
- **Guarda:** `tests/test_thesis.py`, cada palabra de `TERMS` que use la tesis declara su sentido registrado. «Sensibilidad», definida en el volumen 4, entra en `TERMS` y en la tabla de la guía de lectura.

### Agregado (2026-11-07, la tesis)

- **La tesis del trabajo** abre el README, que es su fuente única (`<!-- tesis -->`): «La libertad es la derivada del acoplamiento entre la persona y su entorno…». La página de la serie la copia al construirse (`thesis()` en `analysis/build_volumes_web.py`), en vez de guardar una segunda copia. Es una definición: las dos libertades del paper son dos lecturas de esa derivada. El §9 de la estrategia editorial lleva cada expresión a su resultado, y explica qué se descartó y por qué.

### Corregido (2026-11-06, la regla de las capas aplicada)

- **Cada página tiene su capa** (`layer` en `analysis/nav_map.py`). Los laboratorios hechos son académicos, así que dejan de citar volúmenes. La página de cada volumen enlaza el laboratorio que corre su ejemplo (`VOLUME_LABS`).
- **Volúmenes:** terminan en «En el paper», una tabla de dos columnas que cita el paper por id. Ya no nombran teoremas, archivos ni Coq; eso está en el Apéndice O, una capa más abajo. `analysis/donde_refutarlo.py` no tiene más registro de teoremas.
- **Paper:** su página no enlaza la serie, y los chips y la barra filtran por capa.
- **Coq:** ningún `.v` ni `coq/TEST_SUMMARY.md` nombra un volumen. Los archivos que nombran el paper quedan bajo un techo de 211 que sólo baja.
- **Guarda:** `tests/test_layers.py`, una dirección por prueba, verificada sobre el árbol anterior (91 líneas de Coq en los volúmenes).

### Decidido (2026-11-06, las capas y la publicación)

- **Cuatro capas**, que son la hoja de ruta (README «Las capas», STYLE_GUIDE §XXV). Son
  divulgación, introductoria (los volúmenes), académica (el paper) y datos duros (Coq y el código).
  Cada capa cita sólo a la de abajo y nunca a una de arriba, y cada laboratorio pertenece a una capa.
  Por esa regla, el paper no nombra la serie.
- **Licencias:** el texto sigue en CC BY 4.0 y el código pasa a MIT (`LICENSE-CODE`).
- **Ediciones:** cada una es una etiqueta `edicion-N` con su DOI de Zenodo (`ERRATA.md`, `.zenodo.json`).
- **La voz de los volúmenes** es la tercera persona, porque son la capa introductoria.

### Agregado (2026-11-06, el *tracking* a pasos constantes en $\mathbb R^n$)

- `coq/theories/ConstantStepTrackingVector.v`: el Apéndice K.14 en $\mathbb R^n$, con la norma euclídea. Las dos recurrencias de error se derivan de la iteración de la Definición 7, y la truncación de Euler vale con la misma $M_2$. Que los iterados lentos queden en $K$, que la demostración usaba sin enunciar, se deriva por inducción tomando $K$ como el tubo alrededor de la trayectoria. K.14 pasa a ⊢ (Apéndice O: 61 ⊢, 8 ◐), y el enunciado del paper nombra esa condición.
- El §6.4 nombra al K.14 entre los resultados que usan `classic`, por el teorema del valor medio de la biblioteca. La fila del Teorema 1 y dos frases sobre la acotación de los iterados lentos se actualizan.
- **Guarda:** `test_ledger_rows_quote_each_other_correctly`. Una fila del Apéndice O que cita la marca de otra debe coincidir con ella.

### Agregado (2026-11-06, el álgebra de Clifford tiene modelo para todo $m$)

- `coq/theories/CliffordModelGeneralM.v`: $\mathrm{Cl}(d,0)$ para toda dimensión, como matrices $2\times2$ anidadas sobre $\mathbb R$. Las 19 hipótesis de `CliffordActionGeneralM.v` se prueban por inducción, y la identidad de acción del Lema 3 vale sin álgebra postulada. Como un tipo de un punto también cumplía esas hipótesis, el archivo prueba además lo que les da contenido: la independencia de generadores y bivectores, $\iota$ como isomorfismo sobre los bivectores, y la Definición 11 con la cuña leída de vuelta. El Lema 3 y la Definición 11 pasan a ⊢ en el Apéndice O (60 ⊢, 9 ◐), en la tabla de verificación, en `TEST_SUMMARY.md`, en el mapa del §1.1 y en NUCLEO. El archivo va al paquete del navegador.
- El encabezado de `CliffordModelCl20.v` y `TEST_SUMMARY.md` decían 18 hipótesis; son 19.
- **Conteos:** el tamaño del paquete del navegador («curaduría de N» en el README) es ahora un valor de plantilla, `bundle_theories` en `analysis/counts.py`, y `tests/test_counts.py` falla si se escribe a mano.

### Corregido (2026-11-06, las marcas de pytest desde la raíz)

- `tests/conftest.py` registra las marcas de `analysis/pyproject.toml`, que pytest sólo lee cuando corre desde `analysis/`. La corrida autoritativa, que arranca en la raíz, veía `after_build` como marca desconocida: 32 avisos. Guarda: `test_every_marker_used_is_registered`, verificada con una marca inyectada.
- La corrida autoritativa de la mañana terminó con 14 fallos sobre un árbol a medio escribir: 13 por una función agregada después de que arrancara, y uno real, una sección del documento de estrategia escrita después del bloque de definiciones generado. La suite sobre el árbol actual pasa: 974, sin salteos.

### Agregado (2026-11-06, la serie llega al sitio y a los laboratorios)

- `analysis/build_volumes_web.py`: `serie.html` y una página por volumen, con el mismo pipeline de markdown y KaTeX que el paper. Las citas por id llevan al enunciado en `paper.html`, y los enlaces entre volúmenes, a sus páginas. Va en la fase 1 del orquestador, después de `build_web.py`. El service worker las cachea, y la barra del paper enlaza la serie.
- **Laboratorios:** el panel del volumen 5 está en el laboratorio del campo, y el del volumen 8 en el del autómata blando, con las cotas del volumen junto a lo medido. Los siete laboratorios afectados citan su volumen con `[[vol:<id>]]`.
- **Volumen 8:** «sortear la conserva en promedio» pasa a «la aparta poco en promedio, con una cota que sólo informa a temperatura baja».
- **Guardas:** `tests/test_volume_pages.py` (enlaces a ids reales del paper, entradas en el service worker, orden del orquestador, cada volumen citado por un laboratorio, tokens desconocidos).

### Agregado (2026-11-06, los conteos se queman en la construcción)

- `analysis/counts.py`: cada conteo que describe el árbol es una plantilla, `<!--#nombre-->N<!--/#-->`, calculada desde los archivos. Cubre teorías y líneas de los dos bloques, archivos con `Hypothesis`, filas del Apéndice O por marca, resultados, volúmenes y referencias. `analysis/build_all.sh` lo corre primero, y el PDF lo aplica en memoria.
- Los conteos a mano del paper (§6.4), el README y CLAUDE.md pasaron a marcadores. Las guardas que leían esos números leen ahora el texto visible.
- `tests/test_counts.py` falla si un conteo está desactualizado, si un marcador está dentro de código o si una frase de conteo se escribe fuera de un marcador. En HEAD habría encontrado 237, 59451, 46 y 10824, todos desactualizados.

### Corregido (2026-11-06, volúmenes, proceso y un PDF por fuente)

- **Volúmenes 2 a 8:** cada uno deja de simplificar su enunciado.
  - Volumen 2: el caso ideal y el juego de dos.
  - Volumen 3: lo local, y el Hessiano continuo.
  - Volumen 4: «existe un cambio de unidades», efectos cruzados, y lo que cada jugador ya sabe para reconstruir $A$ y $S_J$.
  - Volumen 5: las partes simétrica y antisimétrica definidas, la tolerancia real, Winston y Kolter, Bai, Kolter y Koltun, y Friston.
  - Volumen 6: «conocida la temperatura», y el operador de ruido sólo en las esquinas.
  - Volúmenes 7 y 8: una cota, no una tasa.
- **Identificadores de los volúmenes iguales a los del paper** (doce citas). Guarda: `test_volumes_cite_with_the_papers_identifiers`.
- **Paper:** la Definición 5 con $p\neq0`, y la Proposición 6(ii) con el Hessiano continuo.
- **Guía de lectura:** filas de acoplamiento, efectos cruzados, lazo y brecha; «punto de asiento» en sus dos sentidos. Guarda: todo término de `TERMS` tiene fila.
- **Proceso:**
  - `claude-science-connection` ya no manda `git add -A && git push`;
  - los informes van a `reviews/<tema>/`;
  - el campo libre es «falso en general, abierto como caracterización»;
  - la regla de edición del paper tiene su lugar en CLAUDE.md;
  - una sola corrida autoritativa;
  - la regla 4 de CONTRIBUTING es verdadera;
  - `attack-coq-gap` apunta al Apéndice O;
  - `manuscript/DESIGN.md` queda marcado como reemplazado.
- **El esqueleto `CliffordGeneralMDerivation.v`** pasó a `coq/drafts/`: el bloque nativo tiene 45 teorías. Los conteos del README, CLAUDE.md y el paper quedan bajo guarda (`test_theory_counts_in_the_front_door_match_the_files`).
- **Axiomas:** la guarda existente de axiomas de biblioteca (`test_library_axiom_imports_are_disclosed`) cubre `Classical`; se quitó la guarda duplicada que se había agregado el mismo día.
- **PDF:** `analysis/build_pdf_typst.py` acepta cualquier fuente y da a cada volumen `artifacts/volumenes/<nombre>.pdf`. La huella impresa dice el commit de git.

### Corregido (2026-11-06, la serie y el paper alineados)

- **«Dónde refutarlo».** Cada fila de «Verificación» de los ocho volúmenes lleva su resultado del paper y su marca del Apéndice O, en la columna «En el paper». La genera `analysis/donde_refutarlo.py`, con citas por id que sincroniza `analysis/doc_refs.py`. Guarda: `tests/test_series_refutation.py`.
- **Lo que los volúmenes afirmaban y el paper no enunciaba:** la órbita redondeada entera (Proposición 16(iii)) y la conducta para toda consulta real (Observación 16), con sus filas en el Apéndice O y en la tabla suplementaria.
- **Observación 6:** con al menos dos coordenadas de regla, como pedían el Coq y el volumen 4.
- **§6.4 nombra `classic`**, con los resultados que lo usan según `Print Assumptions`. Guarda: `test_64_names_every_standard_library_axiom_module`.
- **Lema 3 baja a ◐:** la acción en $m$ general es condicional a la existencia de $\mathrm{Cl}(m,0)$, como la Definición 11. El Apéndice O pasa a 69 filas: 58 ⊢ y 11 ◐.
- **Crédito y alcance en el resumen, §1, §5 y §7:** Weinberger y Shayevitz, Ramsauer et al.; $W_q$ invertible en la Proposición 24 y su «syss» sin la copia lenta; la Proposición 25 con sus hipótesis y su ◐.
- **Datos viejos corregidos:** «diferenciar la *softmax* sigue sin mecanizar» en NUCLEO, la tabla y `TEST_SUMMARY`; «no formalizable» en NUCLEO §14; «Definición 6» por el juego lento en cinco notas de `sources/`. La tabla suplementaria ya no se contradice en su fila de retardo.

### Corregido (2026-11-06, ronda 2 del comité)

- Regresiones del día en el cuerpo: §4.5 lista ahora las cuatro obstrucciones; §6.2 las nombra y dice cuál se esquiva; §6.1 define la clase degenerada; la línea 657 ya no identifica las dos rutas con $S/C$; la nota del glosario de $T$ apunta a $t_f$; «Con él» pasa a «Con el Teorema 1».
- F.6.1 usa $m$ rivales, como su tabla, el Apéndice O y el Coq.
- Volúmenes: el 7 da a Weinberger y Shayevitz las tres familias; el 3 corrige su oración falsa sobre los estacionarios; el 1 lleva «en promedio» y el sesgo de curvatura.
- Guardas: el registro de nombres duplicados de Coq enumera axiomas (`non_identifiability`, reconocido); «teacher» sin cursiva y «margen» para $1-\gamma$ en CITATION y MAPA ya se detectan, y se barrieron.
- `reviews/INDEX.md` regenerado.

### Agregado (2026-11-06, estrategia editorial)

- `reviews/division/estrategia-editorial-2026-11-06.md`, la estrategia en vigor. Todo se publica en línea y en papel. Los volúmenes son los papers fundamentales para el público y el paper es donde se los refuta. Las capas siguen a Pearl, el formato al libro de HoTT y la alineación al *blueprint* de Tao, con una tabla «Dónde refutarlo» por volumen.
- La skill `editorial-review`, el índice de `reviews/division/` y el plan de volúmenes apuntan a ella. `analysis/volume_refs.py` también la vigila.

### Corregido (2026-11-06, comité editorial: lo que las ediciones del día rompieron)

- Cinco fórmulas con un comando pegado a la letra nueva (`\lec_G`, `\led_{\max}`, `\etac_{qv}`). Guarda nueva: `test_every_latex_command_in_the_paper_exists`.
- §6.1 marcaba ⊢ algo que no está mecanizado. §4.5 contaba tres obstrucciones y nombraba una cuarta. §2.3 llamaba garantía a la temperatura de fusión medida. «margen» seguía nombrando a $1-\gamma$ en el resumen. Todo con guarda.
- Los renombres y dos retracciones no habían llegado a la tabla suplementaria, a `TEST_SUMMARY.md` ni a NUCLEO. `RETIRED_DOCS` ahora escanea las dos tablas, y `test_nucleo_marks_never_claim_more_than_the_paper` compara las marcas de NUCLEO con el Apéndice O.
- `tests/` pasa el control de ruff de CI (`ruff format`).
- Informe y lista de trabajo: `reviews/division/editorial-comite-2026-11-06.md`.

### Corregido (2026-11-06, un trabajo por sección de resumen)

- La revisión editorial del 2026-10-31 pedía colapsar las autodescripciones de §5 y §6.1. Lo que
  lo impedía: la degeneración de la libertad-de-meta sola (mecanizada) estaba enunciada sólo en
  §6.1, con su fila del Apéndice O rotulada «§6.1». Ahora vive en el Apéndice J, y §6.1 la resume
  en una frase con puntero.
- §6.1 pierde el ítem que repetía la primera capa de §1.1 (Observación 1) y la cola del ítem 9
  sobre el puente, que §5 ya dice. §1.1 pierde la frase sobre *life2vec*, que §4.4 ya dice.
- Tres citas que apuntaban al resumen apuntan al resultado: Proposición 9(vi), Observación 14 y
  el Apéndice N, ítem 10. Guarda nueva: `test_no_result_lives_only_in_a_summary_section`.
- El bloque «Cadence: no wall of text» de las siete skills, que la revisión del 2026-10-31 encontró
  divergido, tiene ahora guarda: `test_skill_cadence_blocks_are_identical`.

### Corregido (2026-11-06, los tres que pedían decisión)

- §2: un paso de $b$ con las reglas quietas mueve sólo el estado —lo tangible, porque el estado de
  cada jugador es una región del otro—; el paso lento reescribe el enrutamiento. La Observación 5
  lleva su salvedad (la sorpresa no mueve $W_v$; el *weight decay* sólo lo achica), y la guarda
  `obs5_decay` atrapa ahora «no toca / no mueve / no puede mover».
- El margen a temperatura finita se enuncia en F.6.1; las citas del cuerpo apuntan ahí y a
  «Imposibilidad», con el Apéndice O como verificación.
- Apéndice K **no** se renumera: STYLE_GUIDE §XIII lo había medido y rechazado; re-medido (unas 400
  citas; K.4 ya está físicamente primero). La primera regla de §XIII se reescribió para que no
  choque con la segunda. Lo que el lector necesitaba era otra cosa: cinco citas de un resultado
  antes de su enunciado no llevaban puntero (Proposiciones 18 y 22, Observaciones 9, 11, 13, 19); ahora
  sí, con guarda `test_appendix_forward_citations_carry_a_pointer`.

### Corregido (2026-11-06, notación, referencias y los hallazgos bajos del relevo)

- **Una letra, un dueño.** $\rho$ tenía siete significados y $\kappa$ ocho. Quedan $\rho$ radio espectral
  y $T_\rho$ (la notación de la literatura citada, declarada) y $\kappa$ el acoplamiento de Clifford.
  El resto pasa a símbolos propios: $r_C$ (admisibilidad), $r_S,r_A$ (margen de retardo, con los bloques
  $G_{\mathrm p}=S_{\mathrm p}+A_{\mathrm p}$, $G_{\mathrm c}$), $c_{qv}$ (disipación, Proposición 24),
  $\zeta$ (tasa del Teorema 1), $d_V$, $\mathcal K$, $d_{\text{tab}}$, $\Delta g_k$, $a$; el alfabeto del
  autómata es $\mathsf A$, la matriz de transporte de la Observación 10 $W_{cv}$, el desbalance de K.4
  $\Delta_{qk}$ con cota $c_{qk}$, el horizonte de K.14 $t_f$, el peso de la celda objetivo $w_{i^\star}$.
  Apéndice A gana filas para $r_C$, $c_{qv}$, $r_S$, $r_A$ y $t$. «Margen» sin calificar es $1-\rho$;
  $1-\gamma$ es la libertad-de-meta. Guardas: `OWNED` (una letra con dueño aparece suelta sólo junto a
  uno de ellos; marca 21 párrafos del texto anterior) y grafías nuevas en `RETIRED`.
- **Referencias.** Las 58 DOI e id de arXiv del paper resuelven a la obra citada (verificado en la
  fuente). Corregidas las páginas de Kalman 1960 (491–502) y Efron 2011 (1602–1614); Geshkovski 2023b
  ya está publicado (*Bull. AMS* 62(3), 2025); 28 entradas ganan identificador. Black 1934 y
  MacFarlane y Postlethwaite 1977 vuelven a citarse donde una reescritura las había soltado, y Hidalgo
  et al. 2007 y Diekmann et al. 2010 donde las soltó una condensación. `sources/bibliografia.md` gana
  67 entradas verificadas. Guarda nueva `tests/test_paper_references.py`: cada referencia citada con su
  año, con identificador o razón, sin duplicados, y registrada en la bibliografía.
- **Hallazgos del relevo del 2026-10-31.** Las notas vivían en un directorio temporal y se habían
  perdido; se recuperaron de las transcripciones a `reviews/division/relevo-2026-10-31/`. De 120
  hallazgos, 32 ya estaban arreglados, 18 no eran defectos y 57 de 58 se aplicaron, cada uno contra su
  `.v` o script cuando afirmaba algo nuevo (entre ellos el término transitorio de la cota de K.14, el
  enunciado del Teorema 1 relativo a la hoja, la Proposición 25(v) con $g$ y $\pi_X$ definidos).

### Corregido (2026-11-06, «obstrucciones» con nombre)

- El juego lento tiene cuatro obstrucciones —congelamiento, hoja conservada, silla y dirección
  neutra—, y el paper las contaba en listas de dos y de tres que agrupaban miembros distintos con
  la misma palabra: «quita las dos obstrucciones» no decía cuáles. Ahora todo conteo nombra sus
  miembros (§4.5, §1, el delta frente a Mazumdar–Ratliff–Sastry, K.3, K.6). Guarda nueva
  `obstruction_count` en `RESTATEMENTS` (`tests/test_paper_restated_facts.py`), no vacía sobre las
  oraciones de antes.

### Corregido (2026-10-31, lectura secuencial del paper entero)

- Siete lectores en relevo leyeron `paper.md` en orden, de la primera a la última línea, con un
  archivo de notas compartido; la revisión anterior del mismo día lo había leído por búsqueda y
  tramos, y lo decía mal. Informe: `reviews/division/editorial-proyecto-2026-10-31.md` §7.
- Reformulaciones que perdían una hipótesis, ahora con ella: Observación 8 (virtudes centradas),
  Proposición 25 (los dos lazos disipativos), Corolario 6 (temperatura alta), Observación 5 (sin
  *weight decay*); guarda `RESTATEMENTS` ampliada a las cuatro clases.
- K.14 y §4.4 a ◐ en Apéndice O (§6.4: 58/10/0); Proposición 24(ii) con $\succeq0$; invariancia de
  unidades «para todo juego»; Proposición 2 con $v_1$; F.6 para todo $n$; §IX-bis; K.2; Lema 1;
  corolario de F.1; siete punteros a Apéndice O.
- La puerta de entrada presenta la serie (README, guía de lectura con tabla serie↔paper,
  CITATION); guardas nuevas: la puerta lista los volúmenes en orden, CLAUDE.md = AGENTS.md, los `.v`
  nombran volúmenes por título.

### Corregido (2026-10-31, la serie es una línea)

- **Nuevo orden**: 1 *La libertad no se siente; se mide*, 2 *Seguir siendo uno mismo*, 3 *La
  carrera de las reglas*, 4 *La Reina Roja de las reglas*, 5 *La atención tiene energía libre*, 6
  *Empujar una regla*, 7 *Reglas que sobreviven al calor*. Una lectura en orden encontró que el
  orden anterior era un árbol recorrido en profundidad: *La carrera de las reglas* nombraba al
  volumen anterior y usaba sólo el juego del 2, y «regla» cambiaba de sentido en esa costura. Ahora
  hay una sola costura, nombrada (el 5 vuelve a la persona sola del 2).
- *Empujar una regla* §6, qué reglas sobreviven al ruido, pasa a *Reglas que sobreviven al calor*
  como su Resultado 4: el 6 queda con un concepto y el 7 es el único de supervivencia.
- De la misma lectura: *Seguir siendo uno mismo* decía «menos de uno disuelve» en el resumen y medía
  la libertad de continuación con $1-\rho$, mayor justo ahí (ahora: lo que se apaga es el
  desplazamiento, y qué significa depende del punto de asiento); *Empujar una regla* §8 decía que las
  libertades no pasan al autómata, contra el Resultado 5 del 2; la regla $\theta$ se describía como
  sumada a la propia posición y la fórmula la suma a la respuesta al otro; «un solo concepto» en el
  resumen de *La Reina Roja de las reglas*; «exactamente» sin el borde en *La atención tiene
  energía libre*; «silla» con dos sentidos en volúmenes seguidos; $u$, $v$ reusados como vectores.
- **Cuarta pasada (largo).** *Reglas que sobreviven al calor* había llegado a 2.898 palabras con
  cuatro ideas, contra la regla de una sentada; se parte en *Reglas que sobreviven al calor*
  (redondeo: separación, temperatura que garantiza, tres familias) y *El peso de la clave correcta*
  (el peso perdido como probabilidad: sortear un paso, un recorrido sorteado, LifeGPT), que repite
  lo que necesita. Guarda nueva `MAX_WORDS` en `tests/test_series_volumes.py`; las notas que citaban
  LifeGPT por el volumen 7 apuntan al 8 por su id.
- **Tercera pasada (palabras y autocontención).** Una lectura en orden y una sin contexto, en
  paralelo: «lectura», «margen», «regla» y «conducta» cambiaban de sentido entre volúmenes, y el
  puente sobre «regla» de *Empujar una regla* contradecía a *La carrera de las reglas*. Ahora
  «lectura» es sólo la salida de la atención (6, 7), «margen» sólo $1-\rho$ (2, 4; en 5 pasa a
  «tolerancia», en 7 a «ventaja»), y el único cambio de «regla» lo nombra una oración. Guarda nueva
  `TERMS`/`BRIDGES` en `tests/test_series_symbols.py`. De la lectura sin contexto: $\dot\theta$ y el
  tiempo lento definidos en 3 y 4; «lazo» y «conducta» antes de usarse en 5; la regla 90 es
  $-x_1x_3$; el Resultado 5 de *La Reina Roja de las reglas* vale para juegos generales (en el juego
  de la sección 2 la sensibilidad sale de las pendientes); $t\to\tau$ en 6; los resúmenes glosan su
  vocabulario.
- Guarda nueva en `tests/test_series_volumes.py`: cada volumen usa al anterior **en el cuerpo**,
  no sólo en la transición; ninguno usa uno posterior fuera de «Alcance» y «Lo que sigue»; a lo sumo
  una costura, declarada en `SEAMS`. Falla con el orden anterior (verificado sobre la copia previa).

### Agregado (2026-10-31, citas a los volúmenes por ID)

- Cada volumen lleva `id: <uuid>` en su encabezado. Las notas que duran (`coq/TEST_SUMMARY.md`,
  `sources/`, los skills, el plan de volúmenes) lo citan como `[volumen N, *Título*][v:<8 hex>]`;
  `analysis/volume_refs.py` regenera la etiqueta y el link, y `tests/test_volume_refs.py` falla con
  un «volumen N» escrito a mano. Después de las dos renumeraciones, seis notas decían «volumen 2»
  por lo que hoy es el 1, y «volumen 1» por lo que hoy es el 4.
- `tests/test_series_symbols.py` también exige que todo comando de LaTeX de los volúmenes exista:
  renombrar $\varphi$ por sustitución había dejado `\dotF` en el volumen 3, una fórmula que no se
  dibujaba.

### Corregido (2026-10-31, la serie leída en orden)

- Un símbolo, un sentido de un volumen al siguiente: la correlación $\tanh t$ pasa a $\sigma$
  (volúmenes 4 y 5; $\rho$ queda como factor de contracción, 2 y 7), la energía libre del volumen 3
  pasa a $\Phi$ ($\varphi$ es la regla del 4), la «brecha» entre claves del volumen 5 pasa a
  «separación» (la brecha es la distancia del volumen 1), y el volumen 5 nombra $L$ las celdas y $h$
  el margen de una cabeza. Lo guarda `tests/test_series_symbols.py`.
- El autómata celular se define donde se usa por primera vez (volumen 4, con la regla de la Vida),
  no en el 2; los volúmenes 2 y 3 definen la dinámica linealizada y el autovalor que usan; el
  volumen 4 corrige la escala de sus claves ($1/\sqrt n$) y abre desde el ejemplo del volumen 3; el
  volumen 2 dice que su ejemplo es la meta de Zenón del volumen 1.
- El volumen 6 se parte en dos, *La carrera de las reglas* y *La Reina Roja de las reglas*: cargaba
  cinco conceptos nuevos.

### Agregado (2026-10-30, volúmenes 5 y 6)

- `manuscript/volumen-5-reglas-que-sobreviven-al-calor.md`, revisado con una lectura sin contexto y
  una de árbitro, y el juego de reglas de dos escalas en forma cerrada, partido el 2026-10-31 en
  `manuscript/volumen-6-la-carrera-de-las-reglas.md` (los tres destinos) y
  `manuscript/volumen-7-la-reina-roja-de-las-reglas.md` (el giro), cada resultado con su teorema de Coq.
- `coq/theories/RoundedOrbitExact.v`: por debajo de $T^\star$, el recorrido redondeado coincide con
  el del autómata en todos los pasos (`rounded_orbit_is_exact`). El volumen 5 lo afirmaba a partir
  de un teorema de un solo paso.
- `analysis/lifegpt_probe.py` emite, para cada cabeza, la temperatura que garantiza
  `melting_temperature` celda por celda (`guaranteed_T_median`), y su prueba comprueba que en
  ninguna celda supera el cruce medido. `artifacts/lifegpt_probe.json` regenerado: las mediciones
  no cambian, y el JSON trae por primera vez `toroidal_coverage`, que el script ya calculaba.

### Corregido (2026-10-30, volúmenes 5 y 6)

- La región segura de LifeGPT, «0,23–0,93», era una cuenta a mano con la brecha mediana y números
  de rivales mezclados. La cuenta del script, celda por celda, da medianas por cabeza entre 0,24 y
  0,88. Corregido en el Apéndice F.6.1, la cabecera de `SoftmaxGatherMargin.v` y el volumen 5, que
  además llama medianas a las temperaturas medidas.
- Volumen 5: el máximo de la suma descontada era 100, no 200, porque el término del paso 0 vale
  cero.
- Volumen 7 (entonces parte del 6): la aceleración del giro cerca del borde de la capa rápida vale sólo con pendientes del
  mismo signo; el ejemplo del volumen tiene signos opuestos y el giro se frena.

### Agregado (2026-10-30, revisión editorial)

- `coq/theories/EmpujarUnaRegla.v`: sobre claves de cubo, la respuesta de la conducta a un
  empujón de la consulta es $t\,\mathrm{Cov}(\varphi,x_l)$ para toda consulta real. En los vértices,
  compuesta con la Observación 16, es la derivada discreta de la regla suavizada por el
  operador de ruido, y el volteo de un bit la mide exacta.
- `coq/theories/Proposicion24Closed.v`: la Proposición 24(i) sin suponer el equilibrio; la
  existencia y la convergencia son un solo teorema.
- `tests/test_corrected_claims_stay_corrected.py`: diez afirmaciones corregidas desde los
  primeros borradores no pueden volver con el tono que se recupera.
- STYLE_GUIDE §XXIII, **cadencia y flujo contra la pared de texto**, con el modelo de manual de
  campo de Pascal Finette (*Built for Turbulence*): cada sección cierra en lo que el lector puede
  hacer ahora. La guarda `cadence()` de `tests/test_paper_readability.py` exige la cadencia del
  primer borrador a la guía de lectura y a cada volumen de la serie, y pone al cuerpo del paper un
  techo que sólo baja. Todas las skills de revisión aplican la regla, también a sus propios informes.
- `reviews/division/`: todas las propuestas de división del paper en un lugar, con la revisión
  editorial bajo el título fijo «Libertad cuantificada y reglas de autómatas».

### Corregido (2026-10-30, revisión editorial)

- **La serie se lee en un orden.** La numeración es el orden de lectura y de escritura: 1 *La
  libertad no se siente; se mide*, 2 *Seguir siendo uno mismo*, 3 *La atención tiene energía
  libre*, 4 *Empujar una regla*. Cada volumen abre con «De dónde viene» y cierra con «Lo que
  sigue»; guarda `tests/test_series_volumes.py`.
- **Volúmenes 2 y 3, escritos y revisados.** De sus lecturas de árbitro: la Proposición 24(ii)
  estaba probada para la consulta y no para el estado (`Proposicion24StateSpace.v` la lleva al
  estado); «medir $|\lambda|$ no exige sondear» pasa a «no exige dos niveles de esfuerzo: exige una
  perturbación y esperar».

- **Volumen 2, *La libertad no se siente; se mide*.** Su lectura de árbitro encontró tres
  afirmaciones del monográfico más fuertes que su respaldo. La Proposición 2 tiene ruido y una
  esperanza, y su Coq era determinista: `Proposicion2NoisyProbe.v` la prueba entera, con la cota
  del sesgo por la curvatura. «Reconstruir Γ exige n sondeos» pasa a «n sondeos alcanzan»: la
  necesidad no estaba demostrada y el teorema citado repetía su hipótesis (guarda nueva:
  `tests/test_coq_restated_hypotheses.py`). Bresnahan (1982) identifica la conducta por una
  rotación de la demanda, no por desplazamientos; se agregan Lau (1982), Kiefer y Wolfowitz
  (1952) y Krstić y Wang (2000). La imagen de la Reina Roja en la tabla de la Definición 3 era la
  de la cinta, su frontera.

- **El resumen y §2.3 decían más que los resultados.** El autómata es el *límite* de temperatura
  cero de la atención, con el estado reemplazado; las dos libertades no pasan solas al autómata
  (§2.3 lo afirmaba con otras palabras después de la corrección del Apéndice F); el Corolario 6
  pide el resto no balanceado ni constante; la fila de la Proposición 24 lleva sus hipótesis.
  Guardas nuevas en `tests/test_corrected_claims_stay_corrected.py`, por significado.
- **Créditos:** Yang, Strobl, Chiang y Angluin (2024) en la Proposición 1, Geshkovski et al.
  (2023b) en §6.2 y Ramsauer et al. en la Proposición 24.
- **La voz (STYLE_GUIDE §XXIV):** el paper y los textos que presentan el trabajo hablan en
  tercera persona y describen; diecisiete adjetivos valorativos fuera. Los laboratorios conservan
  la segunda persona. Guarda: `tests/test_paper_voice.py`.
- `tests/test_result_registry.py` reemplazaba un título que ya no existía y no probaba nada;
  ahora reemplaza por patrón y falla si no reemplaza.

- Apéndice F decía que la conexión residual es «la versión suave» del reemplazo del autómata.
  Leídas desde la Definición 1 son dos cableados de la misma lectura $b(T)$, con puntos fijos
  distintos; la familia que contiene al reemplazo es la amortiguada del Apéndice K.3.

### Corregido (2026-10-30, auditoría independiente)
- **Observación 19 sin margen supuesto** (`Observacion19Margin.v`, `observacion19`): el margen $r_0$ es una fórmula de los datos derivada de la admisibilidad, $p^*$ lo da la Observación 11, y la (i) entra como la enuncia el paper —una cota $D<r_0$ de la forma cuadrática de $\Delta$— en vez de la constante por entradas, que queda como caso (`o19_cov_explicit`). Las cotas de la consulta pasan a `SoftmaxQueryBounds.v`, compartido por las dos cadenas.
- Marcas en el cuerpo del paper que contradecían el Apéndice O (Proposición 5, Observación 15); notas que seguían describiendo Opial y la cota $o(\Vert x\Vert)$ como importadas (`coq/README.md`, `coq/TEST_SUMMARY.md`, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, la tabla de verificación y tres notas de `sources/`); el registro de resultados regenerado.
- **Guardas nuevas**: `test_inline_body_marks_match_apendice_o`, `test_generated_links_open_the_paper_at_a_real_heading`; la guarda de la composición de la Observación 11 ya no depende de una frase.
- **Para quien llega**: los links de la guía de lectura, NUCLEO y MAPA abren el paper en la sección del resultado (antes eran `ref:<uuid>`, que ningún visor sigue); la guía suma γ y λ, une las dos lecturas de las virtudes y explica cómo comprobar un ⊢ con `Print Assumptions`; el paper glosa a Lewin y las copias lentas en su primera mención; el README une sus secciones de build; `mpmath` y Playwright quedan declarados (`analysis/pyproject.toml`) y la suite tiene un solo comando.
- **Segunda revisión independiente**: la guarda de la composición de las Observaciones 11 y 19 buscaba nombres como texto y pasaba con una prueba que suponía el margen y el punto fijo (el nombre estaba en un comentario); ahora sigue la prueba sin comentarios, exige que $p^*$ se produzca y que el margen sea el derivado, y fija las premisas de cada `Section`, verificada contra cinco defectos inyectados. Además: el encabezado de dos archivos con el número de `Qed` desfasado, un `Require` duplicado en `Observacion19Margin.v` (59451 líneas), filas superadas que empezaban por el estado viejo (`coq/TEST_SUMMARY.md`, tabla de verificación), «propuesta» en NUCLEO, y para quien contribuye: cómo compilar en nativo un archivo con dependencias, el devcontainer, `ALL_THEORIES`, y un `Print Assumptions` que no toca el archivo original.
- **Barrido de la misma clase, en todo el paper**: 52 citas de teoremas en el Apéndice O sin su archivo (16 filas; guarda nueva `test_apendice_o_rows_name_the_file_of_each_theorem`, verificada contra el paper de esta mañana); siete frases que narraban la historia de la edición («ya no es», «se cerró») en presente; «regiones admisibles» y «acotación casi segura» al Apéndice A, y la admisibilidad con su radio $\rho$ en el enunciado de la Observación 11; Brouwer junto a Opial entre los hechos importados del §6.4; dos punteros de fila con la dirección equivocada.

### Añadido (2026-10-29)
- **Observaciones 11, 19 y la ley reducida del observable (◐ → ⊢; §6.4: 60/8/0)**. La Observación 11(a) entera sin hechos importados (`Observacion11FixedPointExists.v`, `observacion11_a`): el punto fijo existe por Banach sobre la retracción radial a una bola más coercividad en su borde, es único por monotonía fuerte entre dos puntos, y toda órbita converge a él a tasa geométrica (cocoercividad + monotonía fuerte, `Observacion11GeometricConvergence.v`); $\rho(D_pF)<1$ en todo punto (`Observacion11SpectralRadius.v`). Opial deja el bundle: `opial_convergence` era el único `Axiom` que sostenía un resultado numerado. La Observación 19(ii) para la dinámica real sin cota $o(\Vert x\Vert)$ supuesta (`Observacion19RealDynamics.v`). La ley reducida en dimensión general (`ReducedObservableLawGeneralDim.v`, nativo): $\dot B=-2\mu B$, decaimiento a lo largo de toda solución y autonomía del observable sobre la rebanada. Para que `check.sh` (que aplana dependencias) acepte la composición, la cadena saciada renombró `dotp`/`vsub` → `sdotp`/`svsub` y cuatro lemas auxiliares.

### Añadido (2026-10-26)
- **Definición 6 (◐ → ⊢; §6.4: 58/10/0)** (`Definicion6DestiniesPartition.v`, 13 `Qed`): los seis destinos codificados con su precedencia, y la partición que la definición afirma —exhaustivos y excluyentes—, más sus dos destinos imposibles por construcción (sin escape en un espacio acotado; en un tablero finito, toda órbita eventualmente periódica).
- **Tres filas más a ⊢ (§6.4: 57/11/0)**, en el bloque nativo:
  - **Observación 6** (`ContractionBranchDifferentiable.v`, 20 `Qed`): bajo su propia hipótesis, la contracción uniforme en $x$ (en cualquier norma equivalente a la del máximo), las ramas de $\tilde F$ existen —el mínimo de $\nu(gx-x)$ sobre una bola invariante compacta es cero, sin completitud—, son únicas y diferenciables sin función implícita, y $I-D_xF$ es invertible por la propia contracción. Apéndice K.21 sigue esa ruta.
  - **Proposición 6** (`Proposicion6SecondOrder.v`, 15 `Qed`): la condición de segundo orden en dimensión $n$, por Taylor de una variable a lo largo del segmento y la compacidad de la esfera. «Pide Taylor multivariado» no era el obstáculo. Apéndice K.16 sigue esa ruta.
  - **Definición 9** (`Definicion9RedQueenGeneralDim.v`, 13 `Qed`): en dimensión general sobre el espectro complejo, con las dos condiciones necesarias del texto ($A\neq0$, $S_J\not\succ0$) y el régimen no vacío.
- **Fila desfasada en la tabla de verificación**: la de las Definiciones 5–9 decía ∅ para 5, 6, 8 y 9, que tienen fila propia con ⊢ o ◐; queda como la fila de la Definición 7.
- **Lema 2 entero (∅ → ⊢; §6.4: 54/14/0)** (`coq/theories_native/Lema2EquilibriumSensitivity.v`, 63 `Qed` con la Observación 6, mathcomp-analysis). El ∅ decía «necesita el teorema de la función implícita»; leído desde su hipótesis no lo necesita: la estabilidad rápida local ya es una rama $C^1$ de puntos fijos con $\rho<1$. (i) es la regla de la cadena sobre $x^*=F(x^*;\theta)$ y la inversión de $I-D_xF$ (también sobre la tangente de una hoja); (ii) los cuatro bloques, la continuidad de $J$ y un testigo de que no es simétrica. Apéndice K.15 sigue esa ruta.
- **Observación 6 desde el Lema 2(i), en un solo núcleo** (`observacion6_full`): misma observación en $\theta_0$, $D_\theta\tilde x^*$ cualquiera, $A$ no identificable. Sigue ◐ por un paso: que la contracción uniforme del enunciado dé la rama $C^1$ de $\tilde F$ (función implícita).
- **Ítem 9 de §6.1 estaba desfasado**: daba las Proposiciones 9 y 23(vi) por ◐ y la 6 por ∅; son ⊢, ⊢ y ◐ en el Apéndice O.
- **Proposición 4 entera (∅ → ⊢; §6.4: 53/14/1)** (`coq/theories_native/Proposicion4SpectralRadiusCriterion.v`, 73 `Qed`, mathcomp nativo): el criterio $\rho(D_xF)$ en dimensión $n$ sobre un Jacobiano real. (i) decaimiento exponencial con $\rho<1$; (ii) una perturbación **real** que explota con un autovalor de módulo $>1$; (iii) las órbitas acotadas forman un subespacio propio, con el ejemplo $\mathrm{diag}(2,1)$; el filo, a lo sumo polinómico; el caso escalar. Por la triangulación de Schur de mathcomp y una norma reescalada, sin Gelfand ni Jordan: el motivo del ∅, «necesita normas de operador», no era el obstáculo. Apéndice G.9 sigue ahora esa ruta. De paso: la cabecera de `Continuation.v` y una fila de `coq/TEST_SUMMARY.md` atribuían a la Proposición 4 lo que es de la 3.

### Añadido (2026-10-25)
- **Proposición 24 entera (◐ → ⊢; §6.4: 52/14/2)**: el flujo de (i) (`FreeEnergyFlowConverges.v`, 29 `Qed`), el par con la copia lenta de (iv) (`FreeEnergyPairFlowConverges.v`, 17 `Qed`) y la fórmula de $\dot\varphi$ con (ii) entera (`FreeEnergyExpansiveNoApproach.v`, 3 `Qed`), sin LaSalle ni compacidad y con tasas exponenciales. La demostración de K.13 sigue ahora la ruta mecanizada.
- **Proposición 24(i), el paso al límite de la recursión, sin compacidad** (`FreeEnergyRecursionConverges.v`, 31 `Qed`): bajo el umbral del paper y con regiones admisibles, $\Vert p_t-p^*\Vert^2\le Ar^t$ con $r<1$. La «compacidad» que la fila daba como razón del ∅ no hacía falta: la desigualdad de la unicidad, $x(e^x-1)\ge0$, hecha cuantitativa en el subnivel acotado, da monotonía fuerte y una tasa geométrica. La fila sigue ◐ por el flujo continuo y el par de (iv).
- **Proposición 23(vi) entera (◐ → ⊢)**: el mínimo existe y es la covarianza autoconsistente (`proposicion23_vi_minimizer_exists`, `proposicion23_vi_self_consistent`). Primer uso del axioma de elección de la biblioteca estándar (`ClassicalChoice`), declarado en el archivo, en su fila y en §6.4, y guardado por `test_library_axiom_imports_are_disclosed`. §6.4: 51/15/2.
- **La lectura de EDO de la ley reducida** (`WeightDecayObservableDynamics.v`): decaimiento exponencial del desbalance a lo largo de toda solución, las dos ramas invariantes, la ley y el umbral de la rama $q=-k$, y los autovalores del campo decaído.
- **El umbral $2\mu>R_e^4$ de la Proposición 23(vi), para la unicidad** (`ReducedObjectiveUniqueBelowThreshold.v`): el lema de Hoeffding en forma finita y la cota de suavidad con su constante exacta; falta la existencia del mínimo.
- **Apéndice K.3 sin hipótesis de Jacobiano** (`SoftmaxAttentionNonExpansive.v`): la cota que antes se importaba sale de la propia *softmax*; $b$ es no expansiva bajo el umbral del paper, contracción con factor $K/T^2<1$ bajo el estricto, y ahí tiene punto fijo único (Banach). La fila sigue ◐ sólo por Brouwer y Opial en el régimen no estricto.
- **Proposiciones 5 y 9 y Observación 15 (◐ → ⊢)** (§6.4: 50/16/2): la Proposición 9 derivada de su propia capa rápida y sus objetivos (`Proposicion9FromTheFastFixedPoint.v`, 28 `Qed`): punto fijo, convergencia del mapa por $M^2=\alpha\beta I$, $J$ derivada en vez de definida, Hessianos, trayectorias con convergencia exponencial (`p13_exponential`), Nash estricto del juego reducido; la Observación 15 desde los gradientes de esos objetivos; la parte (a) de la Proposición 5 en `RuleSensitivityProbe.v`.
- **Ocho filas salen de ∅** (§6.4: 47/19/2): Proposición 10 y Observación 13 ⊢ (`RuleSensitivityProbe.v`, `EmpowermentDeterministicChannel.v`); Definiciones 5 y 8 ⊢, codificadas como definiciones de Coq y usadas (`ContinuationAndRedQueenDefinitions.v`, `MyopicNashFirstOrder.v`); Observación 6, Proposición 6 y Definiciones 6 y 9 ◐, cada una con lo que falta nombrado. Quedan ∅ sólo el Lema 2 (función implícita en $n$ dimensiones) y la Proposición 4 (radio espectral en $n$ dimensiones).
- **Proposición 13 (∅ → ◐)**, en `PlanarLinearNoBoundedChaos.v` (36 `Qed`): para el caso escalar de la Proposición 9 que el enunciado nombra, y que usa la tabla de destinos, el caos acotado es imposible sin Poincaré–Bendixson. El campo lento es lineal con $\det J>0$, y $W=\det A|\theta|^2+|A\theta|^2$ cumple $\dot W=2\,\mathrm{tr}A|A\theta|^2$: converge, escapa, o (con $c_0-a_0=2$) es la única solución periódica por cada punto. El enunciado $C^1$ general sigue ∅. §6.4: 43/15/10.
- **Proposición 1 entera (◐ → ⊢)**, en `AutomatonBridgeSampledChain.v` (48 `Qed`, en el bundle web): `proposicion1_bridge` para todo autómata con la numeración de vecindarios del enunciado, uniforme en configuraciones y celdas, e instancias cerradas `proposicion1_elementary` (256 reglas sobre $\mathbb Z$) y `proposicion1_conway` (Juego de la Vida sobre $\mathbb Z^2$).
- **Proposición 18 (◐ → ⊢)** sobre la cadena muestreada misma (`proposicion18_sampled_chain`): la ley exacta de $Y_k$ como suma finita sobre tableros, de la que salen las dos desigualdades que `proposicion18_converges` tomaba como hipótesis. §6.4: 43/14/11.
- **El conteo de regiones de la Observación 8, mecanizado** (`positive_margin_needs_d_plus_1_regions`, `ExplicitRepellerRadius.v`, ahora 96 `Qed`): con $\sum_iV_i=0$ un margen positivo exige $R\ge d+1$. Si $R\le d$, `underdetermined_has_nonzero_solution` (menos ecuaciones que incógnitas, por eliminación, sin teoría de rango) da un $x\ne0$ ortogonal a toda virtud, y la forma $\langle x,D_pb(0)x\rangle$ se anula contra el margen. El simplex muestra que la cota se alcanza.
- **La Observación 12 entera (◐ → ⊢)**, sobre los pesos *softmax* reales de su construcción (`observacion12_entropy_collapse`, `AggregateWedgeNormObservacion12.v`, 43 `Qed`), vía la identidad de energía libre $H(w)=\ln Z-\langle\alpha\rangle_w/T$ (`softmax_entropy_free_energy`). No usa la Proposición 16: con claves one-hot, $g=1$ y los pesos se calculan.
- **Proposiciones 16 y 17 (∅ → ⊢) y la capa analítica de la 18 (∅ → ◐)**, en `Proposicion16GramSelfDominance.v` (42 `Qed`), desde la Definición 2 con claves arbitrarias. 16(i) en las dos direcciones (`proposicion16_i`): el «sólo si» lo da un testigo binario que falla por $\ge\tfrac12$ a toda temperatura. 16(ii) es la tasa más la cota por el bivector; 16(iii) es el redondeo exacto bajo $T^\star$. La 17 está entera: costo único de los acoplamientos, tasa, dominancia y sándwich. De la 18 están la serie y la convergencia; el modelo de probabilidad de la cadena queda abierto. Tabla de §6.4: 68 filas, 41/16/11.

### Corregido (2026-10-25)
- **Auxiliares repetidos que impedían importar dos archivos juntos**: los de `FluctuationDissipationGeneralDirection.v` (iguales a los de `BendixsonGeneralDim.v`) pasan a `fdg_`, y el `vsub` de `JacobianSegmentIntegralBound.v` (igual al de `BanachContractionDecay.v`) a `jsb_vsub`. La guarda de duplicados también falla ahora cuando un nombre pierde un dueño.
- **La guarda de tablas paraba en la primera línea sin `|`**, y GFM no termina una tabla ahí: la sigue como fila. Así una fila de `coq-verification-table.md` partida en 83 líneas escondía unas 200 filas de toda revisión, y siete de ellas tenían una cuarta celda que GFM descarta en silencio (sus notas «Ver `sources/…`» nunca se veían). La guarda ahora marca la línea y sigue; las ocho filas quedaron unidas y una línea de demostración del paper (Corolario, G.8) que se mostraba como celda quedó separada.
- **Apéndice K.3 decía que la derivada de la *softmax* no estaba mecanizada**: lo estaba (`fluctuation_dissipation_general_direction`); lo que falta es componerla con `nonexpansive_from_jacobian_bound`. Corregido en la fila, en el cuerpo y en la tabla de verificación.
- **Dos filas de tabla rotas** por un $|\theta|^2$ sin escapar (la corrida 10 falló sólo en `test_markdown_tables_are_wellformed.py`); ahora `\vert`, y esa guarda está en la lista barata de la skill.
- **Dos motivos de ∅ eran falsos.** «`Coq.Reals` no tiene alfabetos finitos ni autómatas» (Proposición 1) y «pide una medida sobre trayectorias» (Proposición 18). La prueba de la 18 en el paper pasó del tiempo de primer desvío a la ley de cada $Y_k$, que es lo que el archivo verifica; G.11 dice ahora que la convergencia es uniforme.
- **`Bisimulation.v` decía en el navegador que el puente no estaba formalizado**, con la numeración vieja («Proposicion 5»); su cabecera apunta ahora a los archivos que lo prueban.
- **La tasa de la entropía en la Observación 12.** Decía que $H(w)$ colapsa «a la tasa $e^{-g/T}$ de la Proposición 16». Exactamente, $H(w)=\ln(1+(m-1)e^{-1/T})+\varepsilon/T$, así que $H/\varepsilon\sim1/T\to\infty$: mismo exponente, un factor $1/T$ de más. El grado 2 sí va a la tasa de $\varepsilon$, $(m-1)\Vert\cdot\Vert^2=\varepsilon^2$. Lo encontró la mecanización y lo confirmó la numérica antes de editar ($H/\varepsilon=11{,}00$ a $T=0{,}1$).
- **Una guarda leía la redacción vieja de §6.4** (`test_paper_coq_preamble_side_counts_match_the_tree` buscaba «importan hechos externos»; la frase corregida dice «declaran premisas como `Hypothesis`»). La corrida autoritativa de 1 h falló por eso; la guarda sigue ahora a la frase, con inyección verificada.
- **El enunciado de la Proposición 16, al mecanizarlo.** (i) pedía «toda regla con virtudes $V_i$ distintas», condición vacía para un autómata binario, y su «sólo si» se apoyaba en que un peso «no se anula en el límite». Ahora cuantifica sobre la regla y prueba el «sólo si» con la regla binaria. (iii) necesitaba $\ln(4V_{\max}(m-1)/\delta_A)>0$ sin decirlo; ahora lo deduce de que alguna virtud difiera de $V_{i^\star}$.
- **Un paso de la skill attack-coq-gap repetía el número 6b**; ahora es 6k.
- **Dos afirmaciones del paper sin teorema, encontradas por una revisión independiente.** La fila de la Proposición 1 decía que su contenido por celda «es ⊢ como caso one-hot de la Proposición 16(i)», pero ningún archivo hacía esa instanciación; ahora la hace `proposicion1_per_cell` ($g=1$). Y la cautela «para una regla fija el «sólo si» no vale» vivía sólo en un comentario; ahora es `proposicion16_fixed_rule_only_if_fails` (claves iguales, regla constante), así que podarla rompe la compilación. Además (i) pide $|A|\ge2$, el «sólo si» usa dos letras cualesquiera de $A$ (`proposicion16_i_alphabet`), y «tasa exacta» pasó a «tasa explícita» en §1.1, `MAPA_CONCEPTUAL.md` y NUCLEO: la (ii) es una cota, lo exacto es el redondeo de la (iii).
- **README decía «curaduría de 27»** teorías en el sitio y `ALL_THEORIES` tiene 29; nada ataba el número a la lista. Guarda nueva: `test_web_showcase_count_in_readme_matches_build_list`, verificada no vacía reponiendo el 27.
- **El grep de colisiones de la skill (paso 6k) sólo miraba el primer nombre** tras `rewrite`/`apply`; ahora mira todo identificador. Los pasos 6k y 6l van después del 6j.
- **Corolarios**: el orden de lectura 1, 2, 7, 3, 4, 6, 5 queda, medido por la regla de STYLE_GUIDE (101 citas externas a 3–5 quedarían ambiguas); el caso quedó registrado ahí junto a los del Apéndice H y K.

### Añadido (2026-10-24)
- **La recíproca de la Proposición 24, (iii), mecanizada en toda dimensión** (`ExpansiveLoopConverse.v`, 24 `Qed`): con $a=W_{qv}u$ y $\mu=u^\top W_{qv}u>0$, las regiones $\pm u$, $\pm g_j$ (los ejes proyectados fuera de $a$) son admisibles (`cv_no_supporting_halfspace`) y $W_vu$ es autovector **exacto** de $D_pF(0)$ con autovalor $1+\eta\mu/((d+1)T)>1$. Reemplaza el argumento con $\varepsilon\to0$ de la prosa, y la letra vieja $K$ del enunciado pasa a $W_{qv}$.
- **La Observación 9 con existencia incluida en una familia**: el origen es punto fijo **syss** $\sum_iV_i=0$ (`origin_is_equilibrium_iff_values_centered`), leído desde la Definición 2.
- **La cota de la Observación 12**, $\le1-w_{i^\star}$ (`observacion12_off_target_bound`); la fila sigue ◐ porque la mitad de la entropía usa la tasa de la Proposición 16.
- **Lectura**: tabla de resultados principales al cierre de §1.1, guardada contra el Apéndice O (`test_section_11_results_table_matches_apendice_o`); el Resumen sin números de resultado; la Definición 1 partida en una lista de lecturas; qué significa ∅ (no «sin demostrar»); `manuscript/GUIA_DE_LECTURA.md`, citada por id y sincronizada por `analysis/doc_refs.py`.
- **Numeración y guardas**: «Corolario 2bis» es el Corolario 7; la guarda de sufijos bis/ter cubre ahora todos los tipos de resultado, y la de la letra vieja $K$ también la forma cuadrática $u^\top Ku$, que se le había escapado.
- **La Observación 8, desde la Definición 2** (`ExplicitRepellerRadius.v`, 85 `Qed`): el único centrado que hace falta es el de las virtudes, $\sum_iV_i=0$ —en $p=0$ la partición $Z(C)$ no ve a las claves—, así que la hipótesis de claves centradas cae; en la Definición 1 es $W_v\sum_ie_i=0$. Radios explícitos en $(W_q,W_k)$ y en las $W_v$ que mantienen $\sum_iV_i=0$ (`repeller_joint_radius`), el simplex regular de la prosa construido (`regular_simplex_repels`, $r^*=1/d$, $\pm1$ en $d=1$), y el archivo registrado en el bundle del navegador (`analysis/build_coq_web.py`), que el port anterior había omitido. El §6.4 deja de listar la bola de la Observación 8 entre los límites sin maquinaria espectral.

### Añadido (2026-10-16)
- **La mitad dinámica de la Proposición 22(iii), mecanizada**: por debajo de $T_c$ y con paso
  acotado, el equilibrio simétrico no expande transversalmente
  (`TransverseNonExpansionBelowCriticalTemperature.v`, 14 `Qed`): un mapa autoadjunto lineal con
  forma acotada por $\pm\lVert x\rVert^2$ no expande, por polarización, sin teorema espectral; y
  basta $\eta\sum_k\lVert c_k\rVert^2\le2NT^2$.

### Cambiado (2026-10-13 → 2026-10-16)
- **Numeración y glifos**: las Observaciones 5bis/5ter/11bis son 17/18/19; el lazo
  consulta–valor es $W_{qv}$ (antes $K$, la letra de las claves); en el Apéndice E, la tabla
  periódica del sitio y el mapa, «demostrado» es ✓, y ⊢/◐/∅ queda sólo para la mecanización. La
  fila F6 de la tabla del sitio vuelve a coincidir con el Apéndice E.3.
- **Título único** «Libertad cuantificada y reglas de autómatas»; siglas desplegadas en el
  paper; la partición resultado por resultado (⊢/◐/∅) pasa del §6.4 al **Apéndice O**.
- **Citas por id estable fuera del paper**: los laboratorios usan `[[ref:<uuid>]]`
  (`analysis/paper_refs.py`) y NUCLEO.md/MAPA_CONCEPTUAL.md `[etiqueta][8-hex]`
  (`analysis/doc_refs.py`, `tests/test_doc_refs.py`).
- **Un símbolo, un significado**: el invariante de gauge pasa a `\overline W`, el autovalor
  de `M` a `λ_M`, el instrumento del Apéndice J a `λ_cult/μ_cult`, el Jacobiano de estados a
  `D_xF`, el codificador de la Proposición 1 a `enc` y la acción lineal de la Definición 5 a
  `L_E` (notación retirada vigilada en `tests/test_paper_notation.py`).
- **`S/C` como bits y átomos, una lectura de la Definición 2**: `S` suma lo que cada región
  produce (bits) y `Z(C)` sólo cuánto encaja cada región con la necesidad (átomos; en un
  autómata, la forma; en un modelo de lenguaje, lo que el harness pone en contexto). Las dos
  mitades leen las mismas regiones, así que es una lectura, no una consecuencia.
- **Reformulaciones con sus hipótesis** (`tests/test_paper_restated_facts.py`), primera
  mención de cada resultado de apéndice con su apéndice (`tests/test_paper_readability.py`),
  y la relación `Λ = ln ρ` corregida: vale en todo punto fijo; la hiperbolicidad es lo que
  deja decidir a su signo.
- **Build**: se quitó el paso de Chromium (nada lo usaba; el PDF lo hace Typst);
  `build_orchestrator.py --skip` hace que `build_all.sh --skip-coq-web` saltee de verdad el
  Coq interactivo; el devcontainer usa Rocq 9.1.1 y MathComp como `coq/README.md`
  (`tests/test_toolchain_versions_agree.py`). Un solo `.venv` en la raíz, desde
  `analysis/pyproject.toml` con `[dev]`, para construir y para correr la suite;
  `run_tests.sh` ya no se corta tras la primera suite que pasa; el link al PDF aparece sólo
  si el build lo generó, y la comprobación posterior a publicar lo sigue.

### Añadido

Los conteos de `Qed` de cada entrada son los de su fecha; los archivos pudieron crecer después.

- **El Teorema 1 tiene instancia sobre `F` mismo, y el delta con Mazumdar–Ratliff–Sastry es un enunciado**
  (2026-10-01). Tres obstrucciones estructurales, cada una con reparación exacta:
  (1) con `W_v` singular, `ℓ·(βp+λ'p')` se conserva para todo `ℓ ∈ ker W_vᵀ`, así que
  `ρ(D_xF)<1` es imposible en el espacio entero —junto con el congelamiento a `W_v`
  inyectiva, «ρ<1» y «J≠0» nunca valen a la vez— y la estabilidad rápida se enuncia
  **relativa a la hoja**, que no depende de θ; (2) **Proposición 23**: con reglas
  factorizadas `(W_q,W_k)` la valencia es de grado 2 y en todo estacionario
  `f''(1) = −4 Var_w(α)/T²` sobre el rayo de escala, luego **ningún estacionario no
  trivial es Nash miope**, en ningún estado; (3) aprender el invariante de gauge
  `A = W_qᵀW_k` (grado 1) quita la silla y el gauge, y con él el Teorema 1(i) tiene una
  instancia **medida** sobre `F` con EMA vivas y atención blanda. `ScaleRayNoMyopicNash.v`
  (27 `Qed`), `analysis/scale_ray_no_nash_probe.py`, `tests/test_scale_ray_no_nash_probe.py`,
  `sources/rayo-de-escala-sin-nash-miope-2026-10-01.md`.
- **El juego lento de reglas está congelado sobre el mapa acoplado `F`, y se sabe
  por qué** (2026-09-24/25). En todo punto fijo de `F` con `W_v` inyectiva el campo
  lento miope se anula —el *teacher* iguala al jugador, el término de
  auto-destilación se cancela para **todo** `λ'`, y la condición colapsa a `b=0`,
  que con `b = W_v⟨e⟩_w` mata a la vez los dos gradientes lentos—, luego `J=0` y el
  cruce de Hopf del Apéndice K.1 **no tiene instancia** ahí.
  `SlowRuleGameFrozenAtFastEquilibrium.v` (17 `Qed`).
  **La causa es el orden del momento** (`MomentOrderDecidesTheSlowField.v`, 8 `Qed`):
  muere exactamente el acoplamiento **lineal homogéneo** en `e` —clasificación
  completa por argumento de anulador—, y la parametrización de la atención acopla
  sólo a ese primer momento. Corolario del reparto: la **estabilidad** rápida la
  decide el **segundo** momento, así que las dos escalas leen momentos distintos de
  la misma distribución.
- **La cláusula de existencia de la estabilidad rápida, sobre `F` y en general**
  (`FastEquilibriumNeedsOriginInHull.v`, 16 `Qed`): un equilibrio rápido exhibe el
  origen en el casco convexo de las regiones, y una dirección separadora **certifica
  que no hay equilibrio** — un tercer modo de fallo, por **ausencia**. Además, el
  conjunto de equilibrios **no depende del canal de valor**, lo que reparte de nuevo
  las tres cláusulas: existencia y unicidad no dependen de `V`, sólo la estabilidad.
- **La librería de Fourier-Walsh finito, y con ella la Proposición 21 en general `n`**
  (`FourierWalshGeneralN.v`, 21 `Qed`): (i) la identidad del operador de ruido para
  todo `n`, `U` y vector de signos; (ii) las reglas lineales sobreviven sin umbral de
  temperatura; (iii) en forma **cuantitativa**, más fuerte que el «existe `T`
  suficientemente grande» del enunciado. **El Corolario 6 NO pasa a ⊢** —una primera versión de
  esta entrada lo afirmaba y era falso—: su demostración aplica 21(iii) directamente a $g$, y el
  paso combinatorio de (iii) sigue ∅, así que el corolario queda ◐ con la instancia Regla 30
  ⊢. Lo que se cerró es su insumo, 21(i)/(ii) en general $n$.
- **La Observación 16, cerrada** (`CharacterCovarianceUnderAttention.v`,
  `DiscreteDerivativeFromCovariance.v`, `Observacion16ClosedForm.v`): la covarianza
  de dos caracteres bajo la medida de atención, la instancia del *singleton* con sus
  dos mitades, y el ensamblaje por linealidad. **La derivada discreta no se postula:
  sale de una cancelación exacta.** La fila pasa de ∅ a ⊢.
- **Proposición 22** (la temperatura crítica de una identidad compartida): promovida
  de celda de tabla a resultado numerado, con ancla estable y las cuatro partes ⊢.
- `STYLE_GUIDE.md` **§IX-bis** (contra la auto-demolición): conservar toda oración
  que nombre lo que NO está probado; borrar toda oración que CALIFIQUE lo que sí.

### Corregido
- **Nueve tablas se renderizaban rotas**: dieciocho filas llevaban `|` sin escapar
  dentro de matemática (`$|\lambda|=1$` parsea como tres celdas), incluidas siete del
  ledger §6.4 y cinco de las tablas de falsabilidad de §5. Reescrito a
  `\vert`/`\Vert`; 28/28 tablas consistentes.
- **Un número del cuerpo falsado por su propia tabla**: el «desvío de tasa 2–11 %» de
  §4.6/Apéndice J excluía en silencio la fila de margen espectral más chico, que da
  **55 %**. Ahora se declara, con su mecanismo.
- **Cero referencias de conectoma** en la bibliografía pese a citar sus datos:
  añadidas con DOI (Winding 2023; Berg 2026 / MaleCNS v1.0; Cook 2019).
  Bibliografía 154→158 (la tercera tanda añade Wolfram 1983, *Statistical mechanics of
  cellular automata*, doi:10.1103/RevModPhys.55.601, verificado contra Crossref: la cita
  «(Wolfram, 1983)» del cuerpo no resolvía contra ninguna entrada). Y los guiones de conectoma, ausentes del Material
  suplementario, ahora listados —con el alcance honesto: el conectoma entra sólo
  como matriz de repertorio, no se predice ninguna observable del animal.
- **Tres cifras sin fuente regenerable** (margen de conservadurismo sobre las 256
  reglas elementales) borradas: ningún guión las produce y contradecían el cartel
  «todo número es regenerable» de su propia subsección.
- Dos concesiones del paper que su **propio ledger refuta** —el resumen llamando
  «aproximación estocástica importada» a un puente que K.12 declara autocontenido, y
  K.14 diciendo que un resultado suyo ⊢ «exige el teorema de Taylor»—, el signo
  invertido de la última oración de §7, y la obstrucción de gauge que no aparecía en
  ninguna de las ~2.000 líneas del Apéndice K. Detalle en
  `reviews/revision-multifrente-2026-09-24-25.md`.

- **Aislamiento COOP/COEP solo en `/coq/`** (`analysis/server_handler.py`):
  esa ruta se sirve como origen aislado (`Cross-Origin-Opener-Policy:
  same-origin` + `Cross-Origin-Embedder-Policy: require-corp`) para que el
  worker WASM de jsCoq tenga `SharedArrayBuffer` — antes registraba "interrupts
  disabled" en consola. Acotado a `/coq/` a propósito: el resto de páginas carga
  Google Fonts cross-origin y `require-corp` las bloquearía. Guardas
  `test_coq_served_with_sharedarraybuffer_isolation` /
  `test_non_coq_pages_are_not_isolation_capped` (esta última no vacua: si el
  header se filtrara fuera de `/coq/`, la fuente externa se rompe sin error).
- **Canary de despliegue** (`.github/workflows/ci.yml`): tras
  `deploy-production`, el job `canary` sondea la URL pública y exige 404
  temático + 5 activos core en 200 (paper.html, paper.pdf, coq/index.html,
  site.webmanifest, build.json). Se saltea con nota mientras el sitio nunca se
  haya publicado — un "canary OK" contra un host 404 sería la guarda vacua que
  este repo penaliza en otros lados.
- **Guarda de higiene de build** (`tests/test_build_hygiene.py`): tres
  contratos entre lo trackeado y git. (1) El sha que `build.json` declara debe
  resolverse a un commit real y alcanzable desde HEAD — un sha inventado,
  truncado o huérfano sería una mentira que un lector copia en un issue (la
  igualdad exacta con HEAD NO se exige: tras un merge de PR el sha embebido es
  el head pre-merge, un ancestro válido). (2) `git ls-files` e `.gitignore` no
  pueden discrepar: un trackeado que el ignore matchea es un "stop tracking
  regenerables" a medio hacer — `git clean -fxd` lo borraría. (3) Cada
  regenerable trackeado (`build.json`, `site.webmanifest`) nombra su builder en
  `analysis/`. Nació del incidente 2026-09-16: `build.json` commitado decía
  `a12ecf5` con HEAD en `a5437c1`.
- **actionlint en CI**: el job `lint-and-test` valida la estructura YAML de los
  workflows (indentación, claves desconocidas, typos de expresión) en cada push
  — un bloque `if:`/`run:` anidado como el del canary no debe esperar a que un
  deploy falle para destaparse.
- **404 con tema propio**: `artifacts/web/404.html` generado por
  `analysis/build_404.py` (misma tematización/nav que el resto del sitio).
  `serve_web.sh` ahora sirve a través de `analysis/server_handler.py`, que
  responde esa página (con estado 404 real y enlaces de salida) a cualquier
  ruta inexistente — antes era el texto plano de `http.server`.
- **`CHANGELOG.md`, `CONTRIBUTING.md`, `LICENSE` (CC BY 4.0)** y plantilla de
  issue de bug (`.github/ISSUE_TEMPLATE/bug.yml`).
- CLIs: `--help` y `--version` en `build_all.sh`; `--version` en
  `publish_web.py`.
- Guarda `tests/test_web_error_page.py`: el servidor local responde el 404
  temático (estado **y** cuerpo) a rutas inexistentes, y nunca vuelve al texto
  plano de `http.server`; verifica también los enlaces de la portada.
- **`build.json`** (`analysis/build_buildinfo.py`): sha git + fecha de build en
  `artifacts/web/build.json`. La portada lo muestra en el pie ("revisión …";
  guard `test_portada_revision_matches_build_json`), `serve_web.sh version` lo
  imprime, y queda servido como archivo estático.
- **`site.webmanifest`** (`analysis/build_manifest.py`): metadatos de app
  instalable, linkeado desde el layout (`template_base`) y cacheado por el SW
  (`test_manifest_is_linked_and_installed`). De paso, `og:site_name` en las
  metas de todas las páginas.
- **`CITATION.cff`** y sección "Cómo citar" (con BiBTeX) en el README — GitHub
  muestra la cita en la esquina del repo.
- `serve_web.sh` gana subcomandos `version`/`help` (la revisión sale del
  `build.json`).

### Cambiado
- README: bloque **"Ver el sitio en 1 minuto"** (`--html-only --skip-coq-web` +
  `serve_web.sh start`), y árbol/contexto actualizados.
- `analysis/README.md` refrescado: tabla fase→builders del orquestador, entradas
  nuevas (`server_handler`, `build_sw/build_buildinfo/build_manifest/build_404`,
  `build_orchestrator`), fila `template_base` corregida (ya no es "(deferred)"), y
  el consejo de servidor pasa a `serve_web.sh` (el 404 temático ahora existe).
- Conteos de assets del changelog ajustados (SW: 24 → **26** assets).
- Conteo canónico de teorías en la documentación (177 en `coq/theories/` + 37
  en `coq/theories_native/`; el showroom web expone 25). README actualizado con
  tabla de requisitos e instalación (`uv`, `pandoc`, `typst`, `node`, Chromium).
- Hero de la portada: link de descarga de `paper.pdf` (lo que el README ya
  prometía).

### Corregido
- Favicon 404 en las páginas Coq del navegador (el template del generador
  había dejado de emitir el link; ahora apunta a `../favicon.svg`).
- `build_all.sh` fallaba con `uv: command not found` (rotura real de CI) sin
  mensaje de prerequisito; `coq/check.sh` fallaba cripticamente si faltaba
  jsCoq. Ambos ahora hacen preflight con mensaje claro y código de salida.

## 2026-09-15

### Corregido (CI, guardas)
- Entrega web: `deploy-production` usa `publish_web.py --skip-build` sobre el
  artefacto ya construido (el job no instalaba `uv` y re-correr `build_all.sh`
  redaba el job).
- Guardas Coq en Rocq 9.1.1 + mathcomp: imagen `rocq-prover`, opam por env-var
  (`OPAMROOT`/`OPAMSWITCH`), shim `coqc → rocq compile`, `coq/site.css`
  bootstrapeado antes de la guarda de espejo.
- `build_sw.py` corre último en el orquestador (su hash de contenido debe
  cubrir todos los assets cacheados antes de regenerar).

## 2026-09-12

### Paper (+ Coq mecánico)
- **la estabilidad rápida local es teorema**: la norma correcta, Banach sobre la bola, una
  hipótesis monótono-cocoerciva, `β` acotada, EMA.
- Infraestructura/Russia: repertorio simétrico compartido rompe la simetría;
  `T_c = σ_min(C)`; la estabilidad rápida global falsa / local teorema; Teorema 1 bajo la estabilidad rápida local;
  K.8/K.10 (EMA con bloques simétricos, Jury vía Rayleigh).
- "Las dos libertades se encuentran en el juego": `γ_max (1 − |λ|_lenta) = η`;
  Jacobiano por diferencias finitas; §5 1(b) al día.
- Instrumento v3 (cultura transversal decae): punto fijo aislado, monotono,
  13/13 lecturas de Ap. J; la Reina Roja rotacional cuesta libertad-de-meta.
- Retardo y eje de signo: el retardo nunca desestabiliza el mismo signo en
  ninguna dimensión, con margen.
- TFC vectorial mecanizado (`segment_average` desde la regla de la cadena).
- Plan de división en dos papers, diferido con detalle.

## 2026-09-10

### Paper + Coq
- §1.1 deja de ser la cuarta copia del estado de la estabilidad rápida.
- la estabilidad rápida sobre el mapa acoplado y la acotación casi segura lenta refutada, con su precio.
- Retracción disciplinada: una corrección que llega a un solo documento no es
  una retracción (ver `reviews/`).

### Diseño web
- FINDING-005/006: fuente `font-body` en botón close-welcome de la portada;
  `.solo-tabs` con wrap (overflow a 375px).

## 2026-08-21

Auditoría de coherencia del repo: liculpeza de caminos internos tras la
renumeración del paper, 15 entradas bibliográficas nuevas, aplicación de la
Proposición 10(i-bis), arreglos de verdad documental, 12 tests reparados
(nav/theme/BDD) y un bug vivo en levenshtein-lab.

## 2026-07

Plataforma web completa sobre el borrador del paper: paper interactivo
(búsqueda, modo oscuro), portada única con nav rail transversal, seis primeros
laboratorios (campo, S/C, persecución, continuación, juego lento, AC), mapa
conceptual y tabla periódica, Coq en el navegador (jsCoq/WASM), y la primera
mecanización de resultados del paper.