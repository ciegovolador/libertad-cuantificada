src: síntesis (destilada de una sesión cruda con Gemini; errores de la fuente corregidos)
title: Bisimulación — el estatus formal del puente CA↔atención y la escalera de memoria
o/: Claude Code

# Bisimulación: qué relación es el puente CA↔atención

Nota **intermedia**. Da nombre formal a la relación que `regla-forma-el-puente-ca.md` §2
construye entre el autómata celular y la atención `(V·N)/C`, y la extiende en una escalera
por niveles de memoria. Notación de `../NUCLEO.md`; resumen compacto en `NUCLEO.md` §8.
Identificadores verificados en `bibliografia.md` §14–§15.

## 1. El puente es una semi-conjugación (bisimulación funcional)

Sea `F_CA` el paso del autómata, `G_att` el paso de atención con claves one-hot, y `φ` la
codificación configuración → embeddings del puente. Lo que ese puente demuestra es

    φ ∘ F_CA = G_att(T→0) ∘ φ.

Esa igualdad es una **semi-conjugación en el límite**, no la igualdad puntual
`φ∘F_CA = G_att(T₀)∘φ` para algún `T₀>0` fijo (falsa siempre: softmax nunca es exactamente
`argmax` a temperatura positiva). Con esa salvedad: cada transición de un sistema se
replica en el otro, y los estados relacionados por `φ` se mantienen relacionados, en el
límite `T→0`. Es la noción estándar de "mismo comportamiento" de la teoría de la
concurrencia —**bisimulación** (Park 1981; Milner 1989; historia: Sangiorgi 2009)— en su
versión funcional/coalgebraica (Rutten 2000: los sistemas de transición son coálgebras y la
bisimulación es su equivalencia canónica), tomada también en ese límite.

- **A `T→0` la relación es exacta** (⊢ por construcción: es la identidad de
  `regla-forma-el-puente-ca.md` §2, con sus dos salvedades — sin residual, codificación
  one-hot).
- **A `T>0`** el softmax es blando y la igualdad se rompe. El objeto correcto deja de ser
  una relación exacta y pasa a ser una **métrica de bisimulación**: bisimulación
  probabilística (Larsen–Skou 1991) y sus métricas sobre la distancia de
  Kantorovich/Wasserstein (Ferns–Panangaden–Precup 2004). Eso da una **distancia
  principista al AC congelado** —cuánto dista la conducta blanda de su sombra dura, como
  función de `T`—. Construirla para nuestro mapa concreto es trabajo pendiente; la
  herramienta existe y es estándar.

⚠ **Traza ≠ bisimulación.** Para sistemas **no deterministas**, igualar las secuencias
observables (equivalencia de trazas) es estrictamente más débil que la bisimulación —el
punto clásico de Milner: la traza no ve *dónde* se ramifica la elección—. Coinciden en el
caso **determinista**: el AC y la atención a `T→0` lo son, así que aquí la distinción no
muerde; se vuelve esencial apenas hay muestreo (`T>0`, política estocástica). La fuente
cruda las confundía; se corrige.

## 2. La escalera de memoria (la pieza clave)

La bisimulación no vale en un solo nivel computacional: vale **nivel por nivel de
memoria**, y en cada nivel los dos lados del puente caen en la **misma clase**.

| memoria | transformer | autómata celular | clase común |
|---|---|---|---|
| acotada (contexto finito) | autómata finito | tablero **acotado** | estados finitos ⇒ eventualmente periódico |
| no acotada (contexto = cinta) | Turing-completo (Pérez+ 2019/2021) | tablero **no acotado** (regla 110: Cook 2004) | universal |

- **Nivel finito (⊢).** Un transformer sin memoria externa procesa un contexto acotado: es
  un autómata de estados finitos. Un AC en tablero acotado también: finitas configuraciones
  ⇒ toda órbita es **eventualmente periódica** (casillero). Esto le pone nombre riguroso al
  "acotado ⇒ sin escape" del bloque A de `tabla-periodica-extensiva.md`: no solo no escapa —
  cae en un ciclo.
- **Nivel no acotado (⊢, idealizado).** Con memoria externa ilimitada (el contexto como
  cinta), el transformer es **Turing-completo** (Pérez, Marinković y Barceló 2019; versión
  de revista: "Attention is Turing-complete", JMLR 2021). El AC no acotado también: la
  regla 110 es universal (Cook 2004). Misma clase a cada nivel ⇒ la semi-conjugación de §1
  no es un accidente del caso finito.
- ⚠ **Honestidad sobre la idealización.** La prueba de Turing-completitud requiere
  **precisión aritmética arbitraria** (y atención dura). Un transformer *fijo* de precisión
  logarítmica es mucho más débil: sus cómputos caen en **TC⁰** (circuitos de umbral de
  profundidad constante; Merrill–Sabharwal 2023). La escalera habla de los modelos
  idealizados; los modelos reales de precisión finita viven varios peldaños abajo.

## 2b. Subir la escalera **es** ejercer libertad-de-meta sobre `C` (2026-07-10)

Conexión no hecha en el corpus: `NUCLEO.md §0` fija `C = harness = memoria externa`, y
la escalera de arriba da memoria acotada → autómata finito, memoria no acotada →
Turing-completo. Nadie las cruza con la definición de libertad. **Extender el propio
harness/contexto es actuar sobre `C` = ejercer libertad-de-meta `1−γ`**, y hacerlo mueve
al agente hacia arriba en la escalera de memoria (finito → universal). Entonces la
libertad-de-meta no es sólo "cambiar el mundo": en su instancia computacional **es
aumento de clase computacional** (más combinatoria de `C` = más capacidades = literalmente
más poder de cómputo). Tercer orden: un agente LLM que gana herramientas/memoria está
aumentando su `1−γ` sobre el harness de forma medible, y ese aumento es el mismo eje que
lo lleva de TC⁰ (precisión finita, Merrill–Sabharwal 2023) hacia Turing-completitud.
Convierte la escalera de memoria de curiosidad computacional en una instancia
cuantificable de la libertad central. No desarrollado; candidato de observación para
`NUCLEO.md §0` o para el paper §5 (observabilidad, ítem 8), donde encajaría junto al
resto de puentes instrumentales.

## 3. Ancla computacional de la no-introspección

En el nivel universal, Turing-completitud ⇒ el problema de la parada es **indecidible**
(Turing 1936): no existe atajo general —el largo plazo solo puede **correrse**, no
predecirse—. Para AC en particular: la pertenencia a las clases de Wolfram es indecidible
(Culik–Yu 1988). Esto ancla la "irreducibilidad computacional" de `NUCLEO.md` §8 en dos
teoremas.

- El eslogan preciso es **"predecir exige correr"** — *no* "verificar exige correr":
  verificar un resultado dado puede ser mucho más barato que recomputarlo (es otra
  literatura, criptográfica, y no es nuestra afirmación; la versión fuerte es
  falsa).
- ⚠ **Dos anclas distintas, no una.** La no-introspección de la Prop. 2 del paper es un
  resultado de **identificabilidad**: a esfuerzo constante se observa `u(v)`, no la
  pendiente `γ` — limitación estadística/experimental, remediable variando `v`. La de este
  §3 es **indecidibilidad**: sin remedio general ni variando nada. Misma moraleja
  (perturbar/correr), teoremas independientes; no fusionarlas.

## 4. Secundario: la bisimulación como invariante del proyecto

- **La tabla periódica es independiente de la teoría** porque sus casillas clasifican
  **comportamientos**, no implementaciones: "mismo comportamiento hasta bisimulación" es el
  invariante que la sostiene — dos realizaciones bisimilares caen en la misma casilla.
- **Un piso arriba:** `P` y `E` "como LLMs" que se simulan mutuamente es la misma relación.
  El modelo que cada jugador tiene del otro es adecuado exactamente *hasta bisimulación* —
  en la práctica, hasta una métrica de bisimulación (§1): nunca los pesos del otro, solo su
  conducta observable.

## Descartes de la fuente cruda

Se elimina todo el material de VDFs / pruebas de conocimiento cero / blockchain: es de otra
pregunta ("verificar sin recomputar") y, tomado en serio, **refuta** el eslogan equivocado
"verificar exige correr" — motivo de más para no importarlo. Se corrige la confusión
traza/bisimulación (§1).

Fuentes: `bibliografia.md` §14 (bisimulación) y §15 (computabilidad).

## 5. Vetting (2026-08-06)

§2b ("Subir la escalera es ejercer libertad-de-meta sobre `C`") propuesto candidato
para `paper.md` §5 ítem 8 o `NUCLEO.md` §0 — ambos destinos eran incorrectos: §5 ítem 8
resultó ser sobre interpretabilidad mecanicista (J-lens), un tema distinto. Chequeado
contra la Definición 4: `γ=u'(v)` es la pendiente de una curva de reacción de un juego
de esfuerzo escalar; la escalera de memoria no define ese `v` ni ese `u`, así que
"extender el harness = ejercer `1−γ`" no es una identidad probable con la maquinaria
del §3 — es un eco de vocabulario. Lo que sí sobrevive, verificado: extender memoria/
herramientas es una acción sobre `C` en el sentido informal de la pregunta motivadora
de §3, y su efecto es un salto de clase computacional real y ya probado (Hecho 1,
autómata finito → Turing-completo), no una mejora gradual. Integrado en `paper.md`
Apéndice F.2, como nota explícitamente informal (no reclama identidad con `γ`).

## 6. Cierre de la métrica de bisimulación a T>0 (2026-08-06)

§1 marcaba "construirla para nuestro mapa concreto es trabajo pendiente; la herramienta
existe y es estándar" — cierto, y la Proposición 15 (`paper.md` Apéndice L) ya traía las
piezas sin extraerlas: la cota por-peso `w_i(T)≤e^{-g/T}` de su propia demostración es
exactamente lo que hace falta para la distancia de Kantorovich, no sólo para la cota
sobre `|b(T)-V_{i*}|`. Verificado: cuando el marginal objetivo es una masa puntual
(`F_CA=δ_{V_{i*}}`), el conjunto de acoplamientos de Kantorovich tiene un único elemento
—no hay optimización—, así que `W_1(w(T),δ_{V_{i*}})=Σ_i w_i(T)ρ(V_i,V_{i*})` es exacto
para cualquier métrica base `ρ` (Hamming incluida, como pedía §2 de este archivo), y la
misma cota `e^{-g/T}` de la Prop. 15 la acota. Añadido como Proposición 16 ("15bis" hasta
la renumeración de 2026-08-07, ver §8) (`paper.md`, Apéndice L, tras Proposición 15).
Requiere la lectura de política de muestreo de la Observación 13 (no la media
determinista de la Definición 1) para que
`w(T)` sea una distribución de la que tomar Kantorovich — mismo requisito ya usado ahí,
no una condición nueva. Lo que **no** cierra: la métrica de bisimulación completa de
Ferns–Panangaden–Precup es un punto fijo tipo Bellman sobre trayectorias completas con
descuento; lo construido es el kernel de un paso. `paper.md` actualizado en 5 puntos
(Resumen, §5 ítem 2, §6.1 ítem 11, Apéndice F.1 ×2, Apéndice L junto a Proposición 14)
para reflejar el cierre parcial sin sobreclamar la extensión a trayectorias.

Chequeo de segundo orden (mismo día): `d_ρ(T)` no es un objeto aislado — está
sandwicheado, `ρ_min(1-w_{i*})≤d_ρ(T)≤ρ_max(1-w_{i*})`, por la misma "masa fuera de
blanco" `1-w_{i*}` que la Observación 12 ya usa para atar `H(w)` y el grado 2 agregado de
la valencia; nota añadida junto a la Proposición 16. `sources/coq-verification-table.md`
actualizado: fila de la Proposición 15 extendida a "15, 16", ambas `∅` — 16 reusa
la cota de 15 sin mecanizar, misma laguna de análisis real con exponenciales, no una
regresión nueva. Sin citas nuevas (Larsen-Skou y Ferns-Panangaden-Precup ya en
`bibliografia.md`).

## 7. Extensión a trayectorias completas (2026-08-07)

§2b del prompt original de este archivo nunca pidió esto explícitamente, pero era el
resto declarado abierto tras el cierre §6: la Proposición 16 (entonces "15bis") resuelve
el kernel de un paso, no la trayectoria completa. Construido: Proposición 17 (entonces
"15ter") (`paper.md`, Apéndice L, tras la Nota-sandwich de la Proposición 16) — una
divergencia descontada `D_T(c_0)=Σ_k c_disc^k·E[ρ_tab(X_k,Y_k)]` entre la órbita dura
(determinista) y la órbita blanda (estocástica, lectura por-celda-independiente,
extensión explícita de la Observación 13), acotada por
`(c_disc/(1-c_disc)^2)·N²·ε(T)` con la misma tasa `e^{-g/T}`. Método:
primer-tiempo-de-divergencia `τ` + cota de unión sobre `N` celdas por paso + serie
`Σk·c^k` — no una instanciación literal del operador de punto fijo de
Ferns-Panangaden-Precup (que exige recompensa/etiqueta por estado, ausente aquí),
sino una construcción ad hoc aprovechando que un lado de la comparación es
determinista, honestamente marcada como tal en el paper. Alcance explícito: **sólo
tablero acotado** (`N<∞`); tablero no acotado queda abierto — `ρ_tab≤N` deja de ser
cota trivial y haría falta control de sumabilidad sobre infinitas celdas, no intentado.
`paper.md` actualizado en los mismos 5 puntos de cierre §6 más la Proposición 17
misma. `coq-verification-table.md`: fila extendida a "15, 16, 17", todas `∅`
consistentemente (mismo motivo: análisis real con exponenciales/series fuera del
alcance actual de Coq.Reals sin librería adicional). Sin citas nuevas.

## 8. Renumeración (2026-08-07)

Una revisión de tres agentes de todo el proyecto encontró que la familia de sufijos
`bis`/`ter` había crecido a cinco miembros esta sesión (Observación "5bis"/"6bis"/"6ter",
Proposición "15bis"/"15ter") — exactamente el umbral que `STYLE_GUIDE.md` §XIII nombra
para hacer una renumeración dedicada en vez de seguir agregando sufijos. Hecho:
renumeración completa de `paper.md` vía script (single-pass regex + verificación de
secuencia/duplicados/diff), sin sufijos remanentes. Mapa final relevante a este archivo:
"15bis"→**Proposición 16**, "15ter"→**Proposición 17**, "10"→**Observación 13**
(lectura de política de muestreo), "9"→**Observación 12** (grado 2 agregado/entropía).
Todas las referencias de este archivo (§5-§7 arriba) actualizadas a los números nuevos;
las fechas y la narrativa de "qué se hizo cuándo" se conservan tal como ocurrieron.

## Mecanizado (2026-10-25), en la numeración vigente

Las Proposiciones 16 (autodominancia de Gram) y 17 (Kantorovich al blanco duro) están ⊢, y
la 18 (trayectorias) está ◐, en `coq/theories/Proposicion16GramSelfDominance.v` (37 `Qed`,
nativo y `check.sh`). La «laguna de análisis real con exponenciales» que este log daba como
motivo no existía: alcanzó $e^x>1+x$ para el $T_0$ explícito del límite, y la forma cerrada
de $\sum_k k c^k$ para la serie de la 18. Se construyó desde la Definición 2, con la
consulta $N=C_{i^\star}$, las valencias $\alpha_k=\langle C_{i^\star},C_k\rangle$ y los pesos
del mismo $Z(C)$ que la Observación 12. Tres correcciones al enunciado salieron de la
mecanización:

- **16(i) cuantifica sobre la regla.** «Para toda regla φ con virtudes $V_i$ distintas» era
  vacío para un autómata binario: un autómata elemental tiene $m=8$ vecindarios y sólo dos
  letras, así que no admite virtudes distintas dos a dos. El «si» vale para toda regla. El «sólo si» lo da una regla binaria
  ($V_{i^\star}=0$, las demás 1), que falla por $\ge\tfrac12$ a **toda** temperatura, sin
  límite. Para una regla fija el «sólo si» es falso: una tercera clave puede absorber la
  masa de las dos que colisionan. La prueba en prosa («su peso no se anula en el límite»)
  no lo veía.
- **16(iii) necesitaba $\ln(4V_{\max}(m-1)/\delta_A)>0$** para que $T^\star$ tuviera
  sentido. No hay que suponerlo: si alguna virtud difiere de $V_{i^\star}$, entonces
  $\delta_A\le2V_{\max}$ y $m\ge2$. Si ninguna difiere, $b(T)=V_{i^\star}$ a toda $T$.
- **17 usa de la métrica sólo** $\rho(x,x)=0$ y $\rho\ge0$.

Más tarde el mismo día se cerraron la 18 y la 1, en `coq/theories/AutomatonBridgeSampledChain.v`
(48 `Qed`, nativo, aplanado y `check.sh`, en el bundle web):

- **18 ⊢ sin medida sobre trayectorias.** Como $X_k$ es determinista, $\mathbb E[\rho_{\text{tab}}(X_k,Y_k)]$
  depende sólo de la ley $\mu_k$ de $Y_k$, y en un tablero finito esa ley es una suma finita
  sobre tableros: $\mu_{k+1}(c')=\sum_c\mu_k(c)K_T(c,c')$, con $K_T$ el producto por celdas de
  $q^{(\ell)}_c(a)=\sum_{i:V_i=a}w^{(\ell)}_i$. Caer justo en $X_{k+1}$ cuesta a lo sumo
  $N\varepsilon$ porque $\prod(1-a_\ell)\ge1-\sum a_\ell$, así que
  $P(Y_{k+1}\ne X_{k+1})\le P(Y_k\ne X_k)+N\varepsilon$, y
  $\mathbb E[\rho_{\text{tab}}]\le N\,P(Y_k\ne X_k)$ sale de $\rho(c,c)=0$, $\rho\le N$ y
  $\sum\mu_k=1$ (Fubini sobre tableros, por inducción en el número de celdas). La prueba del
  paper con el tiempo de primer desvío $\tau$ era correcta pero pedía la ley de la trayectoria;
  ahora usa sólo la de cada $Y_k$. Verificado antes en números: tablero de 4 celdas, Regla 30,
  ley exacta, tres temperaturas.
- **1 ⊢.** El motivo del ∅, «`Coq.Reals` no tiene alfabetos finitos ni autómatas», era falso:
  el autómata son configuraciones, celdas, una regla local y la numeración «cada vecindario
  $i$» que el propio enunciado usa. `proposicion1_bridge` da la convergencia **uniforme** en
  configuraciones y celdas, con instancias cerradas para las 256 reglas elementales y para el
  Juego de la Vida sobre $\mathbb Z^2$.
- **16(i) pide $|A|\ge2$.** Con una sola letra toda regla es constante y el «sólo si» cae.
  El «sólo si» vale con dos letras cualesquiera de $A$ (`proposicion16_i_alphabet`), y la
  cautela de la regla fija tiene su testigo en el archivo
  (`proposicion16_fixed_rule_only_if_fails`: claves iguales y regla constante).
