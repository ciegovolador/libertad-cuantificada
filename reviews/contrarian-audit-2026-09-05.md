# Auditoría contraria — intento de refutación del proyecto entero (2026-09-05)

**Encargo**: refutar el proyecto, no revisarlo. Todo hallazgo se verificó contra el archivo
vivo antes de escribirlo; los falsos positivos se retractan explícitamente más abajo, con su
causa. **Aviso de independencia**: esta pasada corre en la misma sesión que escribió
`DelayLyapunovGeneralKClosed.v` hoy, así que comparte sus puntos ciegos. Una pasada
genuinamente independiente es `/code-review ultra`.

---

## La refutación que sobrevive

No es un error técnico. Es que **el marco no puede fallar**.

`Definición 1` **es** el bloque de atención de un *transformer*: $N=W_qp$, $C_i=W_ke_i$,
$V_i=W_ve_i$, $\alpha=\langle N,C\rangle$, $w=\mathrm{softmax}(\alpha/T)$, $b=\sum w_iV_i$,
$p_{t+1}=p_t+\eta b_t$; el propio texto lo dice ("el *transformer* estándar es la instancia
$T=\sqrt d$") y concede que la Observación 1 es "un desempaque de definiciones".

De ahí salen tres cosas que el paper no reconcilia:

1. **El verbo del Resumen no describe lo que ocurrió.** Dice que la formalización de Lewin
   *"produce como conducta exactamente la atención"*. $B=f(P,E)$ no tiene contenido
   matemático: **toda** función de $P$ y $E$ lo satisface — un máximo, una media, una lectura
   lineal, un núcleo RBF. Elegir *softmax* no es una consecuencia de Lewin: es una decisión
   de modelado. El paper lo admite en la línea siguiente ("cuyo contenido está en el
   modelado, no en el álgebra") — y aun así deja el verbo "produce". Las dos frases no pueden
   ser ambas verdaderas.

2. **La completitud de Turing es un defeater, no un logro.** El paper cita con aprobación el
   Hecho 1 (Pérez, Barceló y Marinković, 2021: la atención es Turing-completa) como fuerza
   del puente. Pero si la clase de modelos es Turing-completa, entonces para **cualquier**
   trayectoria de conducta observada existen $(W_q,W_k,W_v,T)$ que la reproducen. Luego
   ninguna observación es inconsistente con la Definición 1, y $1-\gamma$, $|\lambda|$ y
   $\rho(J)$ son propiedades **del ajuste elegido**, no del sistema medido. El §5 enumera
   once problemas abiertos y **ninguno** es "qué observación refutaría esto". El ítem 5 roza
   el tema (Gödel) pero lo plantea como límite de razonar *sobre* el marco, no como que el
   marco carezca de contenido empírico.

3. **Los dos "casos trabajados sobre datos o reglas reales" no prueban nada, por
   construcción.**
   - *Proposición 1*: con claves **one-hot** $\delta_i$, el softmax a $T\to0^+$ degenera en
     `argmax` y la suma en una búsqueda en tabla. El propio §2.3 lo dice sin rodeos ("**Sin
     inflar.** No es un teorema profundo... **es** una búsqueda en diccionario"). Un
     resultado que no puede fallar no es evidencia a favor del marco: es una comprobación de
     consistencia.
   - *life2vec*: es el modelo **de otro equipo**, entrenado por otros, sobre datos que este
     proyecto no toca. Nada del marco se usó para construirlo, predecirlo ni restringirlo. El
     §4.4 es escrupulosamente honesto sobre esto ("el paralelo real es más angosto"); el
     Resumen no.

**Conclusión de la refutación**: el proyecto es un **vocabulario formal con bookkeeping
interno inusualmente honesto y contenido empírico esencialmente nulo**. Eso no lo invalida —
un marco de medición es una contribución legítima— pero **sí invalida la retórica del Resumen**,
que vende dos validaciones empíricas donde hay una identidad definicional y la descripción del
modelo de un tercero.

---

## P0 — el Resumen contradice al cuerpo, en sus dos afirmaciones más visibles

### P0.1 — La condición de Gram está mal atribuida (VERIFICADO)

Resumen (línea 21): *"un autómata celular clásico —Conway— resulta ser exactamente la misma
computación de atención a temperatura cero, **bajo una condición de autodominancia de Gram
(Proposición 1, §2.3)**"*.

La Proposición 1 (líneas 309–326) **no contiene ninguna condición de Gram**: usa claves
one-hot, que la satisfacen trivialmente. La condición es de la **Proposición 16**, y el propio
paper lo dice dos veces:

- línea 2123: *"Proposición 16 (autodominancia de Gram), **no la construcción one-hot de la
  Proposición 1**"*;
- línea 1219: *"La condición que hace exacta esa identidad —autodominancia de Gram... **es la
  Proposición 16** (Apéndice L)"*.

Agravante: la Proposición 16 está marcada **∅ (no mecanizada)** en §6.4 (línea 1322). El
Resumen importa la generalidad de un resultado ∅ al titular de un resultado ⊢.

### P0.2 — life2vec: el Resumen afirma lo que §4.4 niega (VERIFICADO)

Resumen (línea 22): *"la propia vida, leída como **secuencia autoregresiva** de nacimiento a
muerte, **es el modelo que life2vec entrena** sobre datos reales"*.

§4.4 (líneas 664–668): *"life2vec es un *encoder* estilo BERT (preentrenado con enmascarado de
tokens y predicción de orden, **no autoregresivo**), y la mortalidad no es su objetivo
generativo — es una de varias tareas de *fine-tuning downstream*"*.

El paréntesis del Resumen ("con la precisión exacta de qué entrena y qué no") apunta a la
corrección, pero **la oración afirma justo lo que la corrección desmiente**. Un lector de
resumen se lleva la afirmación falsa.

---

## P1 — las métricas de integridad son las equivocadas

### P1.1 — El conteo de §6.4 está desfasado en 26 archivos (VERIFICADO, medido)

§6.4 (línea 1267): *"Verificación formal en Coq (WASM): **110 teorías, 25441 líneas**, 0
`Admitted`."*

Medido hoy en el árbol:

| | paper dice | real |
|---|---|---|
| teorías WASM (`coq/theories/*.v`) | 110 | **136** |
| líneas WASM | 25441 | **29331** |
| bloque mathcomp nativo | 31 | 31 ✓ |

El desfase **precede a esta sesión** (135 archivos en `HEAD`). El bloque nativo sí está bien.
Es un número concreto y comprobable, falso en el texto terminado.

### P1.2 — "0 `Admitted`" es cierto pero es la métrica equivocada (VERIFICADO)

`Admitted` reales en `theories/` + `theories_native/` + `tests/`: **0**. La afirmación
sobrevive. Pero el árbol contiene **tres `Axiom`**, y la palabra "Axiom" no aparece en §6.4:

- `ZeroKnowledgeProofSystem.v:90` — **`Axiom non_identifiability`**, sustantivo (no `: True`):
  asume que dos pares admisibles con el mismo signo de `trJval` dan la misma evaluación de
  circuito. El "teorema" que le sigue, `zk_from_nonidentifiability`, es un corolario trivial
  de ese axioma (análisis de casos + dos aplicaciones). **La fila de ese archivo en
  `TEST_SUMMARY.md` dice, entera: "Abstract ZKP proof system + instance"** — cinco palabras, y
  **no menciona el axioma**. Es el único archivo del bundle con un axioma con contenido y el
  que menos se explica.
  *Atenuante*: 0 menciones en `paper.md` y en `sources/coq-verification-table.md`, o sea no
  sostiene ninguna afirmación del paper. Pero sí entra en el "0 `Admitted`" del titular.
- `LinearAttention.v:187` — `Axiom phi_deriv : True.` No afirma nada; el nombre sugiere que
  afirma la derivada de `phi`. Cuatro líneas antes:
  **`Theorem hessians_are_one : (1 : R) > 0. Proof. lra. Qed.`** — un teorema cuyo *nombre*
  habla de Hessianos y cuyo *enunciado* es $1>0$. Este es exactamente el patrón que la
  memoria del proyecto registra haber pagado ya una vez ("una revisión citó un archivo Coq
  como formalización completa; resultó ser ~30 líneas con un axioma no-op") y que la revisión
  de 2026-08-31 encontró en la prosa de K.2. **La prosa se arregló; el archivo sigue igual.**
- `RouthHurwitzLQ.v:199` — `Axiom Fact5_..._NOTE : True.` **Defendible**: el comentario
  adyacente es explícito ("Recorded with its provenance, not with a vacuous body standing in
  for content"). Aun así usa `Axiom` como comentario, y aparece en `Print Assumptions`.

**Prescripción**: sustituir el titular "N teorías, M líneas, 0 `Admitted`" por el par que sí
mide confianza — *`Admitted` = 0, `Axiom` con contenido = 1 (nombrado y localizado),
`Hypothesis` importadas = 67 archivos* — y borrar o renombrar `hessians_are_one` y
`phi_deriv`.

### P1.3 — 19 de 136 archivos de teoría no están en el informe de cobertura (VERIFICADO)

`coq/TEST_SUMMARY.md` se presenta como *"coverage report (per-file table)"*. Faltan 19:

```
AttentionFixedPointMultiplicityN3  AttentionNonExpansive  AttentionStabilityExactCriterionN2
CongruenceForcesSingular  DeltaRuleSequence  DisonanciaBlockSymmetry  GibbsVariationalKL
HopfieldInstabilityCounterexampleN3  LevenshteinHammingBound  LQPotentialRotational
PotentialRotationalSplit  RelaxationContraction  RelaxationGlobalContraction
RowStochasticSpectralBound  SigmoidSaturationBound  TwoPlayerZeroDiagonalInstance
ZeroDiagonalAttentionInstance  ZeroDiagonalFisherDegeneracy  ZeroDiagonalGammaLambda
```

Un informe de cobertura con un 14 % de agujero no es un informe de cobertura.

### P1.4 — §6.4 se declara partición y omite la Observación 16 (VERIFICADO)

§6.4 (línea 1273): *"cada Definición, Proposición, Lema, Corolario y Observación aparece en
exactamente una fila de la tabla, **o queda fuera de alcance de `Coq.Reals` por diseño
(declarado como tal, no omitido)**"*.

La **Observación 16** ("la covarianza, en forma cerrada, sobre las claves de cubo", línea
3641) tiene **cero** filas en §6.4. El "16" que aparece en la tabla es *Proposición* 16, otro
resultado. Está sí en `sources/coq-verification-table.md` — por eso
`test_coq_table_drift.py` pasa: **ese test audita la tabla de `sources/`, no la tabla propia de
§6.4**, que no tiene test.

---

## P2 — menor

- **`Chen, Z. (2026)` con `arXiv:2502.19499`** (ref. 29). **Diagnóstico inicial corregido tras
  verificar contra arXiv**: el identificador y el año son **ambos correctos** — el v1 es del 26
  de febrero de 2025, pero el paper se publicó en **ICLR 2026** (*On the Interpolation Effect
  of Score Smoothing in Diffusion Models*, Zhengdao Chen), así que "Chen (2026)" es la cita
  correcta. Lo que estaba mal era la **etiqueta de venue**: decía "*arXiv preprint*" para un
  artículo con actas. Corregido a las actas de ICLR 2026, año e identificador intactos.
  *(Este ítem es el mejor argumento del informe a favor de verificar antes de "arreglar":
  aplicar mi diagnóstico original —2026→2025— habría introducido un error donde no lo había.)*
- **"exactamente una fila"** se viola además por la Proposición 3, partida en dos filas
  (`3(i, iii–iv)` y `3(ii)`). Es una partición sobre **incisos**, no sobre resultados —
  defecto de redacción, no de contenido.

### P1.5 — `coq/theories/` no es una librería construible con `coqc` (DESCUBIERTO al arreglar)

Reconstruyendo los 136 archivos en el orden de `_CoqProject` con `coqc` nativo: **46 fallan**.
36 de esos 46 son cascada ("Unable to locate library"); las raíces son ~10 archivos que usan
nombres (`R`, `mytanh`, `lia`, `Vec`, `Mat`, `le_lt_or_eq`) que **sólo existen porque
`check.sh` inlinea el código fuente de las dependencias** en vez de `Require`-ir módulos
compilados — p. ej. `SlowRuleGameLQ.v` hace `Require Import Libertad.RouthHurwitzLQ` y usa `R`,
pero Coq no re-exporta (`Require Import` ≠ `Require Export`), así que `R` no está en alcance.

**Es preexistente y anterior a esta sesión** (verificado contra `HEAD`), y en cierto sentido es
**por diseño**: `CLAUDE.md` dice que el bundle WASM es el artefacto canónico y que `coqc` nativo
es "sólo para desarrollo de pruebas en tiempo de autor". La consecuencia práctica que nadie
declara: **quien clone el repo y corra `coqc` ve 46 fallos**, y no hay ningún objetivo de build
nativo que funcione. No se arregló acá (es una refactorización de imports en ~10 archivos, fuera
del punch list).

---

## Falsos positivos — retractados, con su causa

Un auditor que sólo acusa no sirve. Estos parecían hallazgos y no lo son:

1. **"4 desajustes año/arXiv en la bibliografía"** → 4 de 5 son **práctica correcta**: el año
   es el de publicación y el identificador el del preprint anterior (Asllani 2018/1706,
   Foerster LOLA 2018/1707, Letcher 2019/1802, Pérez 2021/1901 — esta última incluso dice
   "Versión previa"). Sólo Chen es real.
2. **"79 referencias sin identificador"** → mi regex no contaba ISBN. Son libros y artículos
   clásicos pre-DOI. No es un defecto.
3. **"Observaciones 7, 9, 14 omitidas de §6.4"** → **están** en la fila
   `Observaciones 1, 2, 3, 4, 5, 5bis, 5ter, 7, 9, 14`. Mi clase de caracteres no aceptaba
   "bis" y cortó la lista en el 5. Falso positivo mío.
4. **"Observación 5 / 11 / Corolario 2 duplicados en §6.4"** → son `5` vs `5bis`/`5ter`,
   `11` vs `11bis`, `2` vs `2bis`. Resultados distintos. Falso positivo mío.
5. **Violaciones de STYLE_GUIDE §VIII (autorreferencia) en el cuerpo** → **ninguna**. Los
   únicos aciertos del grep son en "Material suplementario" (donde nombrar archivos es
   legítimo) y una "versión previa 2019" que se refiere al *paper citado*, no a este.

---

## Lo que resistió el ataque

- **`Admitted` = 0**: verificado en 136 + 31 + 10 archivos. Cierto.
- **Los tres archivos general-$k$ compilan**: `coqc` nativo (Rocq 9.1.1) y `check.sh` (WASM),
  ambos código 0, recompilados en esta pasada.
- **§5 es honesto**: los once problemas abiertos coinciden con lo que encontré. §2.3 y §4.4
  desinflan sus propios resultados por iniciativa propia. El problema está en el Resumen, no
  en el cuerpo.
- **§6.4 distingue bien los dos ejes** (demostrado en prosa vs. mecanizado) y no los confunde.
- **La bibliografía no tiene citas fabricadas** en la muestra revisada, consistente con la
  auditoría de 2026-08-07.

---

## Autoauditoría: el trabajo de hoy

Dos hallazgos apuntan a mi propio trabajo de esta misma sesión.

**A1 — "los escalones $k=1,2,3$ son instancias" era una afirmación sobre un CAS, no un
teorema. CERRADO en esta pasada.** `DelayLyapunovGeneralKClosed.v` no tenía **ningún**
vínculo Coq con `SatiatedDelayLyapunovK1/K2/K3.v`: `Vq`/`Pmat` son definiciones nuevas, y
"$V_1$ y $V_2$ son los casos $k=1,2$" venía de una comprobación externa reportada en prosa.
Añadidos y verificados (`coqc` + WASM, código 0):

- `Vq_k1_is_SatiatedDelayV` : `Vq (Pmat rho (INR 1)) 1 x = SatiatedDelayV rho (x 0) (x 1)`
- `step_k1_is_SatiatedDelayMap`
- `Vq_k2_is_SatiatedDelayV2` : idem para el certificado de tres variables
- `step_k2_is_SatiatedDelayMap2`

Ahora la afirmación es un teorema. El archivo pasa de 18 a **22 resultados**.

**A2 — sigue abierto**: `delay_lyapunov_energy_budget_general_k` toma la no negatividad del
$V$ terminal como **hipótesis explícita** porque la definitud $V_k\ge0$ general-$k$ no está
probada. Ya está declarado en el archivo, en `TODOS.md` y en las dos tablas. No lo cerré.

---

## Punch list — estado final

Todo aplicado en esta pasada salvo P1.5. `test_coq_table_drift.py`: **3 pasan** (era 2).

| | Acción | Estado |
|---|---|---|
| P0.1 | Autodominancia de Gram: es la Proposición 16 (y está ∅), no la Proposición 1 | **aplicado** (Resumen) |
| P0.2 | life2vec: quitar "autoregresiva"; decir *encoder* no autoregresivo, mortalidad como tarea posterior | **aplicado** (Resumen) |
| P0.3 | "produce como conducta exactamente la atención" → "**identifica**", con la razón explícita ($B=f(P,E)$ es un esquema que toda función satisface) | **aplicado** (Resumen) |
| P1.1 | 110→**136** teorías, 25441→**29382** líneas; añadidas las 6179 líneas del bloque nativo | **aplicado** (§6.4) |
| P1.2 | Declarado el `Axiom` con contenido en §6.4, en la fila de `TEST_SUMMARY.md` y en la cabecera del propio archivo; `hessians_are_one` → `strict_convexity_constant_positive` (2 archivos); `Axiom phi_deriv : True` **eliminado**; marcador `Fact5_..._NOTE` degradado de `Axiom` a comentario | **aplicado** |
| P1.3 | Los 19 archivos ausentes, documentados con una fila cada uno. Cobertura ahora **136/136** | **aplicado** |
| P1.4 | Fila para Observación 16 (**∅**, no ⊢ — ver abajo) + tercer test que audita la tabla propia de §6.4 | **aplicado** |
| P2.1 | Chen: era el **venue**, no el año — corregido a ICLR 2026 | **aplicado** |
| P1.5 | 46/136 no compilan con `coqc` nativo | **no arreglado**, documentado arriba |
| A1 | Puente Coq entre el certificado general-$k$ y `SatiatedDelayLyapunovK1/K2.v` | **cerrado** (4 lemas) |
| A2 | Definitud $V_k\ge0$ general-$k$ | **sigue abierto** |

### Un error mío, atrapado antes de terminar

La primera versión de la fila de la Observación 16 la marcaba **⊢**, atribuyéndola a
`ProductMeasureCubeKeysN2.v`. **Falso**: `sources/coq-verification-table.md` la tiene como
**∅ — no mecanizada** (identidad exacta verificada numéricamente en
`analysis/covarianza_fourier_cubo.py`; el $n$ general topa con la laguna de Fourier-Walsh
finito). Corregida a ∅ antes de cerrar. Es literalmente el fallo que el paso 6 del skill
`deep-review-pass` anticipa —creerle a una revisión sin verificar contra el archivo vivo— y lo
cometí dentro de la auditoría que lo denuncia.

### Verificación

- `coqc` nativo (Rocq 9.1.1): los archivos editados que sí son standalone compilan
  (`RouthHurwitzLQ.v`, `ZeroKnowledgeProofSystem.v`, los cuatro `DelayLyapunovGeneralK*.v`).
  `LinearAttention.v` y `SlowRuleGameLQ.v` fallan por P1.5, igual que en `HEAD`.
- `check.sh` (WASM, canónico): los cuatro archivos editados, código 0.
- `pytest tests/test_coq_table_drift.py`: 3 pasan. El test nuevo se comprobó **no vacío**:
  quitando la fila de la Observación 16 falla, y con ella pasa.
