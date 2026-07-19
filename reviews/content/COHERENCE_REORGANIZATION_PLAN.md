**Estado: Prioridades 0, 1 y 3 aplicadas a `paper.md` (autorizado por el usuario). Detalle
de verificación en `sources/coherence-fixes-staged.md`. Prioridad 2 (obras internas de
$S$) sigue pendiente; Prioridad 4 es sólo una convención, sin edición.**

# Plan de coherencia y reorganización — `manuscript/paper.md`

Fecha: 2026-07-18. Origen: revisión ABT (And/But/Therefore) de todo el paper (Opus,
lectura completa), más una instrucción de reorganización del usuario: todo lo relacionado
con autómatas celulares (AC) es para **ejemplificar y visualizar**; life2vec,
Levenshtein y complejidad combinatoria son las **obras internas de la Subjetividad**
($S=V\cdot N$); todo lo demás relacionado con IA/LLM son **áreas de aplicabilidad**.

Ordenado por prioridad descendente: primero lo que, sin arreglar, hace que el paper
**se sienta incoherente o sobreclamado** al lector — no por tamaño del cambio, sino por
cuánto daño hace la brecha si queda como está.

**Actualización (sesión continuada):** el usuario pidió intentar de todos modos un "por
lo tanto" real entre las dos libertades, que este plan había dejado explícitamente fuera
de alcance. Se investigó con una derivación matemática genuina (no búsqueda de
resemblance) y el resultado fue mejor de lo esperado: **el puente ya existe, demostrado,
en Proposición 3(iv)/Corolario 1** — sólo falta que §4.4 lo señale. Sube a
**Prioridad 0** por delante de todo lo demás: mismo costo que la Prioridad 1 (una frase),
mayor valor (resuelve la brecha lógica más señalada de toda la revisión ABT). Detalle
completo en `sources/coherence-fixes-staged.md` §"Prioridad 0"; `MAPA_CONCEPTUAL.md`
(nodo `filo`) y su artefacto ya corregidos para reflejar el hallazgo.

---

## Prioridad 0 — El "por lo tanto" entre las dos libertades (ya demostrado, falta la cita)

**Resuelto, no solo planeado.** Cerrando el lazo de persecución ($v=v(s)$), el umbral
$\gamma=1$ resulta invariante a la ganancia de realimentación — un hecho estructural, no
forzado. El paper **ya contiene** el caso exacto: Proposición 3(iv) da
$|\lambda_\pm|=\sqrt{|\gamma|}$ cuando $a=1$, con Corolario 1 tabulando el eje completo.
§4.4 (líneas 453-467) presenta $\gamma$ y $|\lambda|$ lado a lado sin señalar esto — el
"y" más débil que la revisión ABT encontró es honesto en general (Proposición 4 no tiene
la brecha $s$ como coordenada de su Jacobiano — no hay "por lo tanto" general sin una ley
de realimentación añadida) **pero no en el caso particular que el paper ya resolvió**.

**Arreglo propuesto**: una frase al final de §4.4 citando Proposición 3(iv)/Corolario 1
como el puente exacto en el caso lineal bilateral — texto completo en
`sources/coherence-fixes-staged.md`. Cero matemática nueva; sólo la referencia cruzada
que falta.

**Riesgo de no tocarlo**: la brecha lógica que la revisión ABT señaló como la más débil de
todo el documento queda sin resolver pese a que la solución ya está demostrada dos
secciones antes — el costo de no arreglarlo es enteramente evitable.

---

## Prioridad 1 — El sobreclamo del Resumen (barato, alto daño si no se toca)

**El problema.** Resumen, línea 19: *"el Teorema 1 (§4.5) es el paso **necesario** para
extenderla..."* Esto es lo primero que lee cualquiera, y es la afirmación que la propia
§4.5.10 contradice explícitamente: *"El Teorema 1 no es un teorema sobre la atención
softmax real"* — ninguna de (H1)–(H4) está verificada para la instancia que motiva todo
el marco. La revisión ABT lo marcó como el "therefore" menos ganado de todo el documento.

**Por qué es prioridad 1, no una nota al pie.** Es la única brecha de esta lista que un
lector nota **sin leer el resto del paper** — el Resumen es lo único que muchos lectores
leen. Dejarlo así arriesga que el primer párrafo prometa más certeza de la que §4.5.10,
tres mil líneas después, admite tener.

**Arreglo propuesto**, una frase, sin tocar nada más: cambiar "es el paso necesario para
extenderla" por una formulación que no implique necesidad lograda —p. ej. "es el
resultado técnico que la extiende, condicional a las hipótesis (H1)–(H4) verificadas para
el régimen lineal (§4.5.7) y todavía abiertas para *softmax* (§4.5.10)"— citando el propio
§4.5.10 en vez de prometer algo que se retracta después.

**Riesgo de no tocarlo**: alto — es el lugar donde el desajuste entre promesa y prueba es
más visible, más rápido de encontrar, y más barato de arreglar. No arreglarlo cuesta
credibilidad por una sola frase.

---

## Prioridad 2 — Las obras internas de $S$: Levenshtein, complejidad combinatoria y
life2vec no viven cerca de la Definición 2 (caro en contenido, pero ya está demostrado)

**El problema.** Verificado, no asumido: life2vec vive sólo en `NUCLEO.md`/
`sources/bibliografia.md` (nunca llegó al paper); Levenshtein es H.9, un apéndice
periférico enmarcado como "candidata para alcanzabilidad" (Apéndice F.4), no como parte
de la definición de $S$; complejidad combinatoria tiene estatus **∅** en
`MAPA_CONCEPTUAL.md` — no está en el paper en absoluto. Las tres piezas son, de hecho,
**la misma idea**: $S=V\cdot N$ se construye con tokens embebidos (life2vec es el
precedente empírico de leer una vida como secuencia de tokens, ya anclando el
$\langle s\rangle/\langle/s\rangle$ del Apéndice D); Levenshtein es literalmente cómo se
compara un perfil de valores con otro.

**Por qué es prioridad 2.** A diferencia de la Prioridad 1 (una frase), esto es una
brecha de **contenido real** — pero la pieza matemática más difícil ya está resuelta esta
sesión: la identidad delta-rule-loss = costo-H.9 con $\phi=W_v$ está probada y
Coq-verificada en `sources/delta-rule-sequence-layers.md` §7.2. No hay que inventar
matemática nueva, hay que **trasladarla** al lugar correcto y envolverla en la Definición
2. Es la brecha con mayor retorno por esfuerzo de toda la lista.

**Arreglo propuesto** (nueva subsección, no tocar Definición 1/2 mismas):
1. Nueva subsección §2.3 ("La estructura interna de $S$") o un apéndice consolidado y
   **promovido** (no periférico) que declare: los valores $V_i$ son tokens de un alfabeto
   combinatorio (trasladar el contenido de `complejidad-combinatoria.md`, hoy ∅); la
   distancia entre dos perfiles de $S$ es el costo de edición ponderado por embedding del
   Apéndice H.9-Addendum, con $\phi=W_v$ como elección motivada (ya está probado, sólo
   falta la mención); life2vec (Savcisens et al., 2024, ya con entrada en
   `bibliografia.md`) como precedente empírico de tratar una trayectoria como secuencia de
   tokens.
2. Renumerar/mover H.9 fuera de Apéndice H (que pasa a ser sólo aplicabilidad, Prioridad
   4) hacia este nuevo lugar consolidado — real, no cosmético: cambia qué letra de
   apéndice apunta a qué, con el mismo cuidado de huecos/duplicados usado toda esta
   sesión.

**Riesgo de no tocarlo**: medio-alto — no es un error visible como la Prioridad 1, pero
es la razón estructural por la que $S$, el objeto central del paper, no tiene "por dentro"
formalizado en ningún lado — exactamente el tipo de brecha que hace que el paper "se
sienta como una lista" en vez de una construcción, per la revisión ABT.

---

## Prioridad 3 — Apéndice E necesita decir explícitamente que es AC-ilustrativo, no teoría paralela

**El problema.** Apéndice F ("Ejemplo trabajado: autómatas celulares...") ya está bien
enmarcado — es explícitamente un ejemplo. Apéndice E ("La clasificación
teoría-independiente") es más amplio que sólo AC pero se apoya pesadamente en las clases
de Wolfram, y su encabezado no aclara que es, sobre todo, una tipología ilustrada por AC
—no una segunda teoría corriendo en paralelo a §4.5—.

**Por qué es prioridad 3.** Menor que la 1 y la 2: es un problema de **encuadre**, no de
contenido faltante ni de una afirmación falsa. Un lector cuidadoso ya puede inferir esto
del propio texto de E, pero no debería tener que inferirlo.

**Arreglo propuesto**: una frase en la apertura del Apéndice E aclarando su rol
—"esta clasificación se ilustra principalmente con autómatas celulares, pero cubre
sistemas guiados por reglas en general; no es una segunda teoría, es un mapa de estados
del conocimiento sobre la pregunta que §4.5 resuelve sólo para el caso lineal-cuadrático"—
sin mover ni una tabla.

**Riesgo de no tocarlo**: bajo-medio — cosmético, pero barato de arreglar en la misma
pasada que la Prioridad 1.

---

## Prioridad 4 — Consolidar el material de IA/LLM como "áreas de aplicabilidad" explícitas

**El problema.** Apéndice H ya cumple casi todo este rol (DPO en H.13, RSI en H.12,
Wolfram en H.14) — el problema no es que falte la categoría, es que el hilo de
investigación delta-rule/GRPO/difusión de esta sesión (`sources/delta-rule-*.md`,
`sources/finette-cost-of-failure-learning-rate.md`) vive suelto en `sources/` sin una
ruta declarada hacia H cuando madure.

**Por qué es prioridad 4, la más baja de las accionables.** No hay nada roto hoy en
`paper.md` por esto — es prevención, no reparación. Sólo una de las candidatas de todo
ese hilo (el puente §4.5.7) está aplicada; el resto sigue correctamente en `sources/`
según su propio estatus epistémico.

**Arreglo propuesto**: ninguna edición a `paper.md` todavía. Sólo declarar la convención
—cuando algo del hilo delta-rule/GRPO limpie el mismo proceso que ya limpiaron H.12/H.13
(creativo → riguroso → Coq → Opus independiente), su destino por defecto es una nueva
entrada de Apéndice H, no un lugar nuevo—. Ya es, de hecho, lo que este plan y
`sources/delta-rule-review-log.md` vienen haciendo; sólo falta escribirlo como regla.

**Riesgo de no tocarlo**: bajo — es la única prioridad de esta lista donde "no tocarlo
todavía" es literalmente la recomendación correcta.

---

## Ya no está fuera de este plan

**La brecha entre las dos libertades** se creía un programa de investigación nuevo — ver
Prioridad 0 arriba: resultó ser una cita faltante a un resultado que el paper ya prueba
(Proposición 3(iv)/Corolario 1), no matemática por inventar. La única brecha que
**sigue** genuinamente sin resolver, y sin plan de resolverla, es el caso general
(Proposición 4, $\rho(J)$ sin la coordenada $s$) — eso sí seguiría siendo un programa de
investigación nuevo si alguna vez se quisiera, y no se recomienda forzarlo.

## Orden de ejecución sugerido

1. Prioridad 0, Prioridad 1 y Prioridad 3 en la misma pasada — las tres son una frase
   cada una, cero riesgo de romper algo, verificables en un minuto.
2. Prioridad 2, como su propia pasada — contenido real, necesita el mismo cuidado de
   relettering/renumeración que las candidatas delta-rule ya aplicadas esta sesión.
3. Prioridad 4: sin edición, sólo confirmar la convención (ya documentada de facto).
