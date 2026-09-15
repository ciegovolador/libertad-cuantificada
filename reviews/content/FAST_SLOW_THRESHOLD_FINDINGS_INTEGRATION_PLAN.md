**Estado (2026-07-27): Prioridades 1 y 2 aplicadas a `paper.md`**, ambas autorizadas
explícitamente por el usuario. Prioridad 1 (2026-07-19): Nueva Observación 9 en §4.5.10
(criterio exacto de (H1) para $N=2$, generalizando el contraejemplo original a
$V_+,V_-$ libres), demostración en Apéndice G.17, fila nueva en la tabla de cobertura Coq
(§6.4). Prioridad 2 (2026-07-27): nueva subsección §4.5.7bis (régimen amortiguado) — ver
detalle en la actualización más abajo. Prioridades 3, 4 **sin aplicar** — siguen
requiriendo autorización explícita, por separado, per el orden de abajo. `sources/`
reorganizado: los seis archivos cuya afirmación central no sobrevivió chequeo adversarial
ahora viven en `sources/retracted-findings/` (ver su propio `README.md`), separados de
los hallazgos que sí sobreviven.

**Actualización (2026-07-26): (H1) recibió nombre descriptivo, aplicado a `paper.md`.**
Autorizado explícitamente ("give H1 a name... try to include the paragraph somewhere in
the paper"). Párrafo nuevo "La bisagra rápida-lenta, con nombre" insertado en §4.5.1
(entre "Tres avisos sobre (H1)" y el Lema 2, L578-594), explicando por qué (H1) es el
punto de tránsito entre la conducta de un instante ($b=(V\cdot N)/C$, Apéndice C) y el
juego lento de trayectorias de reglas (las dos libertades, Reina Roja, Hopf). Puramente
expositivo — clasificación **add** (§6 del proceso), no toca ningún resultado existente.
Menciona, sin aplicar, que un segundo eje de relajación (Prioridad 2 de este mismo plan,
"cableado" en vez de "núcleo") sigue disponible en `sources/`, sin comprometer al texto a
nada nuevo. Prioridad 2 (la subsección §4.5.7bis completa, con tabla y párrafo de
honestidad ya redactados en `network-science-combinatorial-bridge.md`) sigue **sin
aplicar** — este párrafo sólo la menciona como pista, no la incorpora. Ese día también se
formalizó en Coq un tercer candidato adicional a Prioridad 2 (relajación/Option C,
`coq/theories/RelaxationContraction.v` + `RelaxationGlobalContraction.v`, Banach global
cerrado) y se generalizó Prioridad 1 a N≥3 (`HopfieldResidualInstabilityN.v`,
**resultado negativo**: la inestabilidad NO generaliza, un ejemplo N=3 es localmente
estable) — ver `sources/hopfield-energy-bridge-h1-h4.md` para el detalle completo de
ambos.

**Actualización (2026-07-27): Prioridad 2 APLICADA a `paper.md`.** Autorizado
explícitamente (elegida como Tier 1 recomendado entre varias opciones de "path forward").
Nueva subsección **§4.5.7bis** ("Régimen amortiguado: mismo núcleo *softmax*, cableado
tipo Krasnoselskii-Mann/PageRank"), insertada inmediatamente después del box de
verificación mecánica de §4.5.7 y antes de §4.5.8 — mismo formato que §4.5.7 (tabla
componente a componente, bloque de definición, párrafo de honestidad, box de verificación
mecánica). Contenido: la tabla y el párrafo de honestidad ya redactados en
`network-science-combinatorial-bridge.md` ("Reencuadre final"), **más** el resultado
Banach/N=2 de esta sesión (`RelaxationContraction.v` + `RelaxationGlobalContraction.v`)
citado como fortalecimiento del caso $N=2$ específico —siguiendo el veredicto de la
auditoría de reescritura de Definición 1 (2026-07-26): no reemplazar Definición 1 (el
resultado Banach es más angosto, sólo $N=2$), sino usar la subsección paralela ya
recomendada, con el resultado $N=2$ como caso reforzado dentro de ella, no como ancla del
cuerpo—. También corregido: el párrafo "El umbral rápido-lento" (§4.5.1) actualizado — ya
no dice que el segundo eje "sigue abierto (§5, ítem 1b)", ahora apunta a §4.5.7bis
correctamente. Bibliografía: agregadas dos citas nuevas (Brouwer 1911, Opial 1967) más
Page–Brin–Motwani–Winograd 1999 (PageRank), insertadas alfabéticamente con renumeración
completa de la lista (121 entradas; corrigió además un salto de numeración preexistente
sin relación, #82 faltante). Tabla de cobertura Coq (§6.4, `sources/coq-verification-
table.md`) actualizada con la fila nueva. Prioridades 3 y 4 siguen **sin aplicar**.

**Balance honesto (usuario preguntó "¿esto cierra las brechas de 'por lo tanto' entre
teorías?", 2026-07-18): no, no los que más importan.** El puente γ⟺|λ| (Prioridad 0 de
`COHERENCE_REORGANIZATION_PLAN.md`) queda intacto y sin tocar por este hilo. La conjetura
(H1)–(H4) tal como el paper la define **no se cierra** — lo que se logró es (a) una
prueba de **por qué falla** en el propio ejemplo del paper (Prioridad 1 abajo), (b) un
cierre **condicional para una recursión distinta** a la que el paper usa (Prioridad 2), y
(c) una corrección que **amplía**, no cierra, la brecha entre el nivel de reglas y el
nivel de capa rápida (Prioridad 4 — Proposición 13 no transfiere). El usuario pidió
seguir afilando con el objetivo explícito de **cerrar la brecha o refutarla del todo**,
no quedarse en "un ejemplo la refuta" — ver la sección "Hacia un criterio exacto,
no sólo un ejemplo" más abajo, agregada en la sesión de continuación.

# Plan de integración — hallazgos de (H1)–(H4), sesión 2026-07-18

Origen: una sesión larga investigando el aviso de §4.5.10 ("(H1)–(H4) como conjeturas de
trabajo, no como hechos establecidos" para *softmax*). Cuatro archivos en `sources/`
resultaron de esa investigación, cada uno pasado por chequeo adversarial independiente
(algunos dos o tres veces) y con las piezas limpias formalizadas en Coq. Este documento
ordena qué de eso, si acaso, entra a `paper.md`, y en qué orden.

Regla general seguida en toda la sesión, y que este plan respeta: **stage en `sources/`,
aplicar sólo con autorización explícita, una pasada por hallazgo**. Nada de lo que sigue
está aplicado.

---

## Inventario de los cuatro hallazgos, con su estatus real

| Archivo | Qué prueba | Adversarial | Coq | ¿Aplicable? |
|---|---|---|---|---|
| `sources/retracted-findings/h4-boundedness-lambda-prime.md` | La auto-destilación ($\lambda'$) NO cierra (H4) — acotación lineal, no uniforme. La vía LayerNorm/normalización espectral para (H1)/(H2)/(H4), **retirada** (brecha de apertura de $\Theta_0$, entre otras) | Sí, encontró brechas reales, incorporadas | `LayerNormBound.v` (sólo la parte $\lambda'$) | Parcial — ver Prioridad 3 |
| `sources/hopfield-energy-bridge-h1-h4.md` | La recursión aditiva del paper ($p_{t+1}=p_t+\eta b_t$) tiene un punto fijo **repulsor**, no atractor, en el propio ejemplo trabajado del paper (Apéndice C, denoiser de difusión) — contraejemplo explícito, no sólo "no probado" | Sí, sobrevivió y se fortaleció | `HopfieldResidualInstability.v` | **Sí — Prioridad 1** |
| `sources/network-science-combinatorial-bridge.md` | (H1) se cierra —existencia (Brouwer, incondicional) + convergencia global (Opial/KM)— para una iteración **amortiguada** alternativa, no la que el paper usa hoy; requiere $T$ grande, no requiere $W_v=W_k$ | Sí, dos rondas, corrigió una cita y un error de categoría (colapso de rango no aplica) | `AttentionNonExpansive.v` | **Sí — Prioridad 2** |
| `sources/bivector-fast-layer-discrete-stability.md` | El acoplamiento antisimétrico/bivector es un arma de doble filo en tiempo discreto (capa rápida), a diferencia de "nunca desestabiliza solo" en tiempo continuo (Proposición 13, juego de reglas) | Sí, sobrevivió casi intacto | `BivectorDiscreteSchurCohn.v` | Parcial — ver Prioridad 4 |

---

## Prioridad 1 — El contraejemplo de inestabilidad (mayor valor, menor riesgo)

**Qué es.** Para el propio ejemplo trabajado del paper (Apéndice C, $V_\pm=\pm1$, el
denoiser de difusión), $F(p)=p+\eta\tanh(p/T)$ tiene $F'(0)=1+\eta/T>1$ para todo
$\eta,T>0$: el punto fijo $p^*=0$ existe (a diferencia de lo que se pensaba al empezar
esta línea de investigación) pero **repele**, no atrae. Coq-verificado
(`HopfieldResidualInstability.v`), resultado más fuerte que la linealización local: para
**todo** $p\neq0$, $|F(p)|>|p|$ estrictamente.

**Por qué es la prioridad más alta.** Es el único de los cuatro hallazgos que dice algo
**sobre la instancia que el paper ya tiene**, no sobre una instancia alternativa
hipotética. Cambia la lectura de §4.5.10 de "(H1) no probada" a "(H1) probadamente falsa,
en el único caso donde se puede verificar en forma cerrada" — información estrictamente
más fuerte y más útil para el lector que el aviso actual.

**Riesgo de aplicarlo**: bajo. No contradice ningún resultado existente —la Proposición 8
(caso LQ) y la Proposición 3(iv) (bilineal $a=1$) no analizan esta instancia—; sólo agrega
una precisión donde el paper ya declara una brecha abierta.

**Arreglo propuesto**: una entrada nueva en la tabla de §4.5.10 (junto a (H1)–(H4)) o una
nota inmediatamente después, citando el contraejemplo explícito y el archivo Coq. Texto
candidato (a refinar en la propia pasada de aplicación, no aquí):
> Más aún: para la instancia exacta del denoiser de difusión (Apéndice C, $N=2$), (H1) no
> sólo no está probada — es **falsa**: $p^*=0$ es un punto fijo repulsor
> ($F'(0)=1+\eta/T>1$ para todo $\eta,T>0$), verificado en Coq
> (`HopfieldResidualInstability.v`).

**Riesgo de no aplicarlo**: bajo-medio — el paper seguiría siendo honesto (ya dice
"Abierta"), pero perdería la oportunidad de dar la información más precisa que ya existe,
verificada, sin costo adicional de rigor.

**Actualización — generalizado a un criterio exacto, no sólo un ejemplo
(`sources/h1-exact-criterion-n2-attention.md`, sesión de continuación, adversarial y Coq
hechos).** El contraejemplo de arriba ($V_+=1,V_-=-1$) resultó ser sólo una instancia de
un fenómeno completamente caracterizado: para $N=2$ con valores $V_+,V_-$ **libres**,
$b(p)$ es siempre monótona, el punto fijo (si existe) es único, y su tipo —atractor o
repulsor— depende **enteramente** del signo de $V_+-V_-$: si $V_+>V_-$, repulsor para
**todo** $\eta,T>0$ (generaliza el contraejemplo original); si $V_+<V_-$, atractor para
$\eta$ suficientemente pequeño ($0<\eta<2/s$, umbral explícito) — el único caso en toda
la sesión donde reducir $\eta$ efectivamente ayuda. Coq completo (Caso A ya existente en
`HopfieldResidualInstability.v`, Caso B nuevo en `H1ExactCriterionN2.v`). **Esto
fortalece el texto candidato de arriba**: en vez de sólo citar un contraejemplo, el paper
podría presentar el criterio completo —en el mismo formato que Corolario 1 (la tabla de
$\gamma$)—, dando al lector el mapa exacto de cuándo (H1) se cumple y cuándo no para
$N=2$, no sólo un caso que falla. Se exploró además una analogía estructural (no una
identidad) entre este criterio de signo y $\gamma=u'(v)$ —marcada explícitamente como
categoría distinta (dos agentes vs. sistema autónomo), candidato de investigación, no
resultado—; **no** se recomienda incluirla en `paper.md` en esta pasada, sólo el criterio
exacto en sí.

---

## Prioridad 2 — El cierre condicional vía no-expansividad + Brouwer + KM

**Qué es.** Para una recursión **amortiguada** alternativa
($p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$, no la aditiva que el paper usa),
(H1) se cierra: existencia incondicional (Brouwer, $b:K\to K$ siempre) + convergencia
global (Opial 1967) cuando $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ (no-expansividad, derivada
desde la propia identidad $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ del Apéndice C,
cruzada con una derivación independiente ya existente en `gaps-demostrados.md`).
Coq-verificado el caso $N=2$ (`AttentionNonExpansive.v`).

**Actualización — reencuadrado y promovido, instrucción del usuario ("si la brecha se
cierra para un modelo equivalente, usa eso").** Verificado contra el propio paper:
§4.5.7 ("Régimen linealizado: atención lineal + energía libre cuadrática") **ya hace
exactamente este movimiento** — presenta una instancia alternativa (atención lineal en
vez de *softmax*) que cierra (H1)/(H4) como teoremas, con tabla componente a componente y
un párrafo de honestidad explícito, sin pretender resolver el caso *softmax* real. El
hallazgo de esta prioridad es la **misma clase de movimiento, por un eje distinto**: §4.5.7
relaja el **núcleo** (softmax→lineal) conservando el cableado aditivo; esto relaja el
**cableado** (aditivo→amortiguado) conservando el núcleo *softmax* real. No es una
instancia ajena al paper — el cableado amortiguado es, de hecho, una reinterpretación
natural de la auto-destilación que el paper **ya define** en §2.2 (§2.2 ya tiene la forma
$(1-\lambda')p_t+\lambda'p'_t+\eta b_t$; la variante amortiguada es el caso especial
$p'_t:=b(p_t)$, ancla = la propia salida de atención en vez de una copia EMA separada).
Con este reencuadre, ya no hace falta decidir entre "mencionar" y "comprometerse" — el
precedente de §4.5.7 hace que **presentarlo como una subsección paralela, con la misma
tabla y el mismo párrafo de honestidad**, sea la opción natural, no la más arriesgada.

**Riesgo de aplicarlo (ahora recomendado): bajo-medio**, no medio como se pensaba antes
de encontrar el precedente — el formato ya existe y ya fue aceptado por el propio paper
para un caso estructuralmente idéntico (una relajación con tabla + honestidad + brecha
original declarada abierta). El único trabajo adicional real: verificar (no hecho aún)
que Price/Apéndice C/denoiser siguen aplicando bajo la variante amortiguada específica —
ya verificado para el reemplazo puro de Hopfield, no para ésta.

**Arreglo propuesto (revisado, más comprometido que la versión anterior de este plan)**:
nueva subsección, paralela a §4.5.7 (p. ej. §4.5.7bis o inmediatamente después),
"Régimen amortiguado: mismo núcleo, cableado tipo Krasnoselskii-Mann/PageRank", con la
tabla y el párrafo de honestidad ya redactados en
`sources/network-science-combinatorial-bridge.md` ("Reencuadre final"). Mantiene, sin
tocarla, la sección existente sobre la recursión aditiva real —incluida ahora la
Prioridad 1 (contraejemplo) y el criterio exacto $N=2$ (ver más abajo, hallazgo nuevo de
la sesión de continuación)—.

**Riesgo de no aplicarlo**: bajo-medio — se perdería la oportunidad de cerrar (H1) para
una instancia real y bien fundada, con precedente directo en el propio paper, dejando la
sección de "problemas abiertos" más pesimista de lo que la investigación ya justifica.

---

## Prioridad 3 — Lo que sobrevive de la investigación LayerNorm/$\lambda'$ (bajo valor,
posiblemente ninguna acción)

**Qué es.** La auto-destilación ($\lambda'$) no cierra (H4) — acotación
$R_{t+1}\le R_t+\eta B$ es lineal en $t$, no uniforme (Coq: `LayerNormBound.v`). La vía
LayerNorm/normalización espectral para (H1)/(H2)/(H4) completo fue **retirada** tras
chequeo adversarial (brecha real: normalización espectral exacta da una subvariedad, no
un abierto $\Theta_0$; LayerNorm no se mostró no-expansiva).

**Por qué es la prioridad más baja de las accionables.** Es mayormente un resultado
**negativo sobre una vía que no funcionó** — útil como registro de qué no perseguir de
nuevo, pero de bajo valor directo para el lector del paper. La única pieza con algo de
valor propositivo (la propia derivación de $\lambda'$) ya está subsumida, con más fuerza,
por la Prioridad 1 (el contraejemplo aditivo general no necesita mencionar $\lambda'$ en
absoluto para hacer su punto).

**Arreglo propuesto**: ninguno para `paper.md`. Se recomienda **no aplicar** — dejar como
registro interno en `sources/` para que una futura sesión no reintente la misma vía sin
releer por qué falló (mismo patrón que `retracted-findings/second-moment-unification-downgraded.md`, ya
existente en el proyecto para casos análogos).

**Riesgo de no aplicarlo**: ninguno — es, correctamente, la recomendación.

---

## Prioridad 4 — El hallazgo del bivector en tiempo discreto (interesante, pero de
aplicabilidad incierta sin antes resolver Prioridad 1/2)

**Qué es.** El acoplamiento antisimétrico (bivector, Apéndice M/Proposición 13) es un
arma de doble filo para la estabilidad de la capa rápida en tiempo **discreto** —ayuda
siempre a una condición de Schur-Cohn, puede violar la otra— a diferencia de "nunca
desestabiliza solo" en tiempo **continuo** (el juego de reglas, donde Proposición 13 sí
aplica). Coq-verificado el hecho algebraico genérico y sus dos consecuencias
(`BivectorDiscreteSchurCohn.v`).

**Por qué es la prioridad más baja pero no descartable.** Es un resultado genuino y
correcto, pero es sobre la **estructura genérica** de una matriz $2\times2$
simétrica+antisimétrica —no sobre la instancia específica de atención con auto-destilación
($\lambda',\mu'\neq0$) que el paper realmente define—. Aplicarlo directamente a
`paper.md` requeriría primero (no hecho todavía, ver el propio archivo, "Siguiente paso")
verificar que la descomposición se generaliza correctamente con $\lambda',\mu'$ en juego.
Sin eso, es prematuro proponer texto para el paper.

**Arreglo propuesto**: ninguno para esta pasada. Queda como candidato para una sesión
futura, condicionado a resolver primero la generalización con auto-destilación.

**Riesgo de no aplicarlo ahora**: bajo — nada se pierde por esperar a que la pieza esté
completa.

---

## Orden de ejecución sugerido, si el usuario autoriza aplicar

1. **Prioridad 1** sola, primero — es autocontenida, de bajo riesgo, y no depende de
   decidir nada sobre las otras tres.
2. **Prioridad 2, versión conservadora** (mención de la vía, no reformulación de
   Definición 1) — en la misma pasada que la 1 si el usuario quiere, o en una pasada
   separada si prefiere space out las ediciones.
3. **Prioridades 3 y 4**: no aplicar en esta ronda. Revisar de nuevo sólo si una sesión
   futura completa el trabajo pendiente que cada una tiene (releer antes de reintentar,
   por qué la Prioridad 3 falló; completar la generalización con auto-destilación para la
   Prioridad 4).

## Fuera de alcance de este plan (explícitamente diferido por el usuario)

El hilo de life2vec/Levenshtein/complejidad combinatoria como "obras internas de $S$"
(Prioridad 2 de `COHERENCE_REORGANIZATION_PLAN.md`, distinta numeración, no confundir)
sigue pendiente y fue explícitamente pospuesto para una sesión futura durante esta misma
conversación — no se incluye aquí.
