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
