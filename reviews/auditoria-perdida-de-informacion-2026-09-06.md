# Auditoría de pérdida: ¿los cambios de hoy borraron información?

**Pregunta**: los cambios de esta sesión sobre `manuscript/paper.md` —resumen reescrito,
§1.1 nuevo, §6.3 disuelto, G.12 agregado— ¿perdieron algo?

**Método**, y esto importa porque el primer intento se equivocó. Comparar línea por línea
contra `HEAD` **no sirve**: al mover y reflowear texto, casi toda línea cambia y el ruido
tapa la señal (dio 95 falsos positivos). La comparación válida es **por unidad de sentido
contra el documento entero normalizado**: partir el texto viejo en 2.512 frases, y para cada
una preguntar si alguna ventana de 8 palabras suyas sobrevive en algún lugar del texto nuevo.

**Resultado bruto: 51 de 2.512 unidades sin rastro.** Todas revisadas a mano. Se clasifican
en cuatro grupos, y sólo el último es una pérdida.

---

## Grupo 1 — Reformulado, no perdido (5 unidades)

Frases del resumen viejo cuyo contenido está en el resumen nuevo o en §1.1, con otras
palabras:

| Frase vieja | Dónde vive ahora |
|---|---|
| «Lo que faltaba era esa formalización misma» | «Lo que no existía antes es la definición operativa que los conecta de punta a punta» |
| «un mapa donde los huecos quedan a la vista» | «el estatus epistémico de cada pieza —demostrado, condicional, conjetura o vacío— declarado donde se usa» (más fuerte, no más débil) |
| «deja abiertos problemas concretos: …» | §1.1, «**Lo que queda abierto**, en concreto: …», con la lista completa |
| «Un hilo aparte, autocontenido, clasifica sistemas guiados por reglas…» | §1, «Un segundo hilo: reglas explicables» |
| «casos trabajados sobre datos o reglas reales, no sólo juguetes» | resumen nuevo, casi literal |

## Grupo 2 — Duplicados que se borraron una vez (7 unidades)

El recuento §2/§3/§4/§5 que abría §6.3 repetía lo que §1 ya dice, igual que la cadena
**E → F → L.3 → L.4**, que estaba **palabra por palabra** en §1 y en §6.3. Se borró la
segunda copia; la primera sigue en pie.

## Grupo 3 — Descripciones de apéndices, redundantes con el propio apéndice (37 unidades)

Éste es el grueso, y la verificación fue una por una: **cada afirmación sustantiva de las
trece viñetas de §6.3 se comprobó contra el apéndice que describía.**

| Reclamo de la viñeta borrada | Verificado en |
|---|---|
| A: «un símbolo, un significado» | apertura de A, literal |
| B: extiende el detalle $\Lambda$–$\rho$ | apertura de B |
| C: tres lecturas de la misma computación | apertura de C, literal |
| D: dos precisiones, régimen intermedio de $H(w)$, nota de *empowerment* | apertura de D — **con las mismas palabras** («dos precisiones más», «no vinculantes para el cuerpo»), y la banda donde $H(w)$ ni es 0 ni su techo, y la nota de *empowerment* completa |
| E: clasificación teoría-independiente | apertura de E |
| F: salvedades, escalera de memoria, clases de Wolfram, subdeterminación de alcanzabilidad, autodominancia de Gram, los 8/512/256 de F.6 | **los seis** presentes en F |
| G: las cuatro excepciones (Obs 3/4 de C, Obs 5 de K, Lema 1 de E) | apertura de G, **más precisa que la viñeta** |
| H, I, J, M: estatus y contenido | apertura de cada uno |
| K: maquinaria de soporte, no contribución central | §6.1, §6.3 nueva, y apertura de K |
| L.4: contenido de peso propio, autocontenida salvo el kernel de L.3 | L.4 misma |

Ninguna se perdió. Lo que sí desapareció de este grupo es la **justificación del orden**
(«B sigue a A porque…», «H va después de E y F porque cita sus resultados», «J va antes de K
para no interrumpir con parámetros de entrenamiento»). Eso era criterio editorial sobre la
secuencia, y es exactamente lo que un editor quiere que sobre: si el orden hay que explicarlo
en una sección aparte, el problema es el orden.

## Grupo 4 — Una pérdida real, y una afirmación falsa que se fue con ella

**La pérdida.** Una de las viñetas no daba orden sino **dependencia**: que el Apéndice K va
antes de las dos construcciones grandes porque, *a diferencia de ellas*, «si se cae rompe la
Reina Roja rotacional de L.2». Eso no es gusto editorial: es la estructura del argumento —qué
resultado se lleva puesto a qué otro—, y no vivía en ningún otro lado. Verificado: cero
apariciones en el texto nuevo.

**Arreglado en la raíz, no restaurando el mapa.** El reclamo se puso donde el lector lo
necesita, al abrir **L.2**: la lectura rotacional descansa sobre el juego lento del Apéndice
K, de modo que si K cayera, L.2 caería con él — mientras que L.3 y L.4 no dependen de K más
allá de la Definición 10. Ahora la dependencia se lee en el lugar donde muerde, no en un
índice a mil líneas de distancia.

**Lo que se fue y estaba mal.** La misma viñeta afirmaba que el Apéndice L es «el más largo
del paper». Medido: **K = 1.653 líneas, L = 686**. Y §1 dice, correctamente, que K «es el
aparato más largo del paper». O sea que §6.3 **contradecía a §1 y a los hechos**. Borrarlo
no perdió información: quitó un error.

---

## Veredicto

**No se perdió información sustantiva.** De 2.512 unidades, 51 sin rastro: 5 reformuladas,
7 duplicados eliminados una vez, 37 redundantes con el apéndice que describían —cada una
verificada contra su destino—, 1 pérdida real ya reubicada en L.2, y 1 afirmación falsa
eliminada.

Lo único que desapareció a propósito y sin reemplazo es la **justificación del orden de los
apéndices**. Es una decisión, no un descuido, y es reversible: está en el historial de git.

**Comprobaciones colaterales**, porque una reestructuración rompe punteros más seguido que
contenido:

- Cero referencias colgadas a un «mapa» que ya no existe (`mapa de lectura`, `el mapa
  completo`, `mapa de apéndices`: 0 apariciones).
- Las tres citas restantes a §6.3 siguen siendo correctas: la sección nueva sigue diciendo lo
  que citan (que K es maquinaria de soporte, no la contribución central).
- Los trece apéndices abren declarando qué son — que es la afirmación sobre la que se apoya
  todo el corte, y se verificó archivo en mano, no de memoria.
- Registro de resultados regenerado; guardas 41/41.

---

## Segunda pasada: después de las reescrituras de prosa (A5 y A6)

La primera pasada auditó la poda (§6.3, resumen). Después vinieron **reescrituras**: quitar
la repetición del deferimiento a K, y bajar la densidad de incisos anidados en §1.1, §2.1,
§3.2 y §4.4. Una reescritura borra tanto como una poda, y más calladamente, así que se
re-auditó.

**57 candidatos.** Clasificación completa:

| grupo | n | veredicto |
|---|---|---|
| Viñetas del mapa §6.3 | 44 | redundantes con la apertura del apéndice que describían, verificadas una por una en la primera pasada |
| Frases del resumen viejo | 5 | reformuladas en el resumen nuevo y en §1.1 |
| Reescrituras de §1.1, §2.1, §3.2 | 4 | reformuladas — **los 11 reclamos verificados uno por uno** contra el texto nuevo |
| De-duplicación del deferimiento a K | 2 | la afirmación sigue en pie en §4.5 y en la «Nota sobre el peso relativo» de §6.1 |
| Observación 10, «sigue sin mecanizar» | 1 | superado: ahora está mecanizado |
| Dependencia K → L.2 | 1 | **pérdida real de la primera pasada, ya reubicada** en la apertura de L.2 |
| «L es el más largo del paper» | 1 | **era falso** (K = 1.653 líneas, L = 686) y contradecía a §1 |

**Y una pérdida real introducida por la propia reescritura, ya reparada.** Las reescrituras
de §4.4 y §3.2 se construyeron a partir de lo que un `sed` con rango fijo había impreso, y ese
rango **truncaba el párrafo**: el reemplazo se llevó la cola. Cuatro afirmaciones perdidas,
entre ellas la precisión de que *life2vec* muestra que el marco es **entrenable** sobre datos
reales, **no** que "predecir hasta la muerte" sea literalmente su objetivo de entrenamiento.

Lo detectó `analysis/audit_information_loss.py` a los minutos de introducirlo — la herramienta
escrita esa misma mañana, contra un error propio, que es la única prueba que cuenta para una
herramienta así. Restaurado y reverificado reclamo por reclamo. La regla que salió de ahí está
en STYLE_GUIDE §XVIII: leer el párrafo hasta su límite real, y pasar la auditoría después de
**cada** reescritura, no sólo de cada borrado.

## Veredicto final

**No se perdió información sustantiva.** Dos pérdidas reales en toda la sesión, ambas
detectadas por el método y ambas reparadas: la dependencia K → L.2 (reubicada donde muerde) y
las colas de párrafo de §4.4/§3.2 (restauradas). Una afirmación falsa se fue con la poda, lo
cual es ganancia. Lo único que desapareció a propósito y sin reemplazo es la justificación del
orden de los apéndices, y está en git.
