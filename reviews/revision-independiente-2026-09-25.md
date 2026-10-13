# Revisión independiente 2026-09-25 — cuatro frentes, y dos de ellos refutan a esta sesión

**Origen.** «full review, independant», después de los cinco commits `77ca953..4ed6631`.
Cuatro revisores con contexto fresco y superficies disjuntas: la matemática de Coq, la prosa
del paper, la capa de guardas, y la consistencia entre registros. Cada hallazgo de abajo se
verificó contra el archivo vivo antes de escribirse; los que no sobrevivieron la verificación
están marcados como tales.

**Resultado en una línea**: la mecanización es real y se verificó de forma independiente
—`coqc` nativo sobre los trece archivos, `Print Assumptions` sobre los diez teoremas
cabecera: sólo los axiomas de `Coq.Reals`, cero axiomas del proyecto—. Lo que falla es el
**registro** de esa mecanización, y la **guarda** que debería atraparlo.

---

## Lo más importante: dos revisores llegaron a conclusiones OPUESTAS sobre la misma fila

Sobre **Corolario 6**:

- el revisor de registros dijo que la fila ◐ de `sources/coq-verification-table.md` estaba
  **atrasada** y debía seguir al ⊢ del paper;
- el revisor de Coq dijo que el ⊢ del paper es **falso**.

**Gana el segundo, verificado a mano.** No existe ningún `.v` que enuncie Corolario 6 en
general $n$: el único archivo es `Corolario6InstanciaRegla30.v`, cuyo único teorema de
resultado es `corolario6_rule30_instance_T2` —la instancia Regla 30, $T=2$—. Y la
demostración del propio paper termina *«Como $g$ no es balanceada, la **Proposición
21(iii)** —aplicada directamente a $g$— da la conclusión»*, mientras el paréntesis **tres
líneas más abajo** dice *«lo único que sigue sin mecanizar de (iii) es su paso
combinatorio»*. Un corolario no puede ser ⊢ sobre una proposición ◐ justamente por la
cláusula que consume.

**Corolario 6 vuelve a ◐.** El ⊢ lo introdujo esta sesión, en `paper.md:1611`, en el mensaje
de commit y en `CHANGELOG.md`; la fila que estaba por «arreglar» era la correcta.

**Lección de topología de revisión, no de matemática.** El revisor de registros razonó desde
la narrativa de cierre —§6.4 y `CHANGELOG.md`, texto de esta sesión—, así que no era
independiente del error: lo heredó. Un revisor aguas abajo de la propia prosa sólo puede
confirmarla. Misma familia que `independent-review-refuted-my-measurements`, con el signo
dado vuelta: ahí el revisor corrigió una medición; acá uno de los dos la propagó.

---

## P0

> **Estado 2026-09-25, misma sesión**: los siete P0 de abajo están **arreglados y
> verificados**, salvo el 3 (cobertura de CI), que queda abierto a propósito y con su
> severidad corregida al final de esta sección.


### 1. La guarda de Coq WASM **no puede distinguir «compiló» de «no arrancó»**

`_compile_errors` (`tests/test_coq_check.py`) filtra sólo las líneas con `[Error]` o
`error resolving dependencies` y **nunca lee `result.returncode`**. `coq/check.sh` sale con
código **2** y el mensaje `jsCoq no está instalado (no se resuelve desde wasm/).`, que no
contiene `[Error]`. Entonces `errors == []` y `test_theory_compiles` retorna temprano: **las
197 teorías pasan vacuamente**. El gemelo `test_coq_native_build.py` **sí** exige
`returncode == 0`; se reparó uno y no el otro.

### 2. El arreglo de esta sesión a la detección del toolchain **no pregunta lo que pregunta `check.sh`**

`check.sh` hace `cd "$COQ_DIR/../wasm"` y **después** resuelve; la sonda que esta sesión
escribió resuelve con `cwd=analysis/`. La resolución de Node depende del cwd, así que son
preguntas distintas — y en esta máquina dan **instalaciones distintas**:

```
desde wasm/      (lo que hace check.sh)  -> /home/m/node_modules/jscoq/package.json   (FUERA del repo)
desde analysis/  (lo que hace la sonda)  -> <repo>/analysis/node_modules/jscoq/package.json
```

Sobre la instalación **documentada** —jsCoq sólo en `analysis/node_modules`, que es lo que
crea `analysis/build_coq_web.py`— la sonda da `_MISSING = False`, `check.sh` sale 2 en cada
archivo, y por el punto 1 las 197 pasan. El defecto viejo era una pantalla de `s`; el nuevo
es una pantalla de `.`, que es **estrictamente peor**. La afirmación del docstring nuevo
—«preguntar como pregunta `check.sh` no puede desincronizarse de `check.sh`»— es falsa.

**Qué significa para la corrida de 52 minutos que esta sesión reportó como verde.** En esta
laptop `check.sh` resolvió jsCoq desde `/home/m/node_modules`, así que las 197 compilaron de
verdad —los 4 rojos transitorios y su paso en serie lo prueban: una pasada vacua nunca
falla—. Pero eso es una propiedad de **una** laptop con una instalación global, no del
repositorio. Corregir: sondear con `cwd=wasm/` **y** exigir `returncode == 0`.

### 3. Esas 197 comprobaciones no corren en **ningún** job de CI

`lint-and-test` no fija `LIBERTAD_REQUIRE_COQ` (a propósito), así que el módulo se saltea; el
job `coq-guards` corre `test_coq_native_build.py` y `test_stdlib_name_collisions.py` —
`test_coq_check.py` no está en la lista, y ese contenedor tampoco tiene node. El único
detector de regresión de pruebas del bundle WASM existe sólo en una laptop, bajo un comando
que por 1 y 2 no distingue compilar de no arrancar.

### 4. La guarda de tablas de esta sesión reporta **limpias** las dos tablas que registran qué está demostrado

El detector cuenta pipes sin escapar. Una fila con un `|` interno de más **y** sin `|` de
cierre tiene el mismo conteo de pipes que la cabecera y **una celda más**; GFM descarta la
celda sobrante. Instancias vivas: `coq/TEST_SUMMARY.md` filas 69, 94, 95, 96 y
`sources/coq-verification-table.md` filas 36, 38. La celda que se pierde en la fila 69
—`Proposicion21RuidoPositividad.v`— es su **atribución de arte previo** (Weinberger y
Shayevitz, arXiv:1801.04103, «la mecanización verifica un corolario de arte previo»): el
contenido exacto sobre el que este proyecto tiene una regla de retractación, invisible en el
ledger renderizado. Y `broken_rows` exige `startswith("|")`, así que una tabla indentada
—`sources/cuadro-comparativo-teorias.md:110`— es **enteramente** invisible. Ocho hallazgos
que la guarda no ve, ninguno en el registro.

### 5. Excluir `CubeNoiseOperatorGeneralN.v` del commit dejó cuatro registros apuntando a un archivo que nadie más tiene

El archivo está **sin trackear**, y está registrado en **cuatro** archivos que sí están
commiteados: `coq/_CoqProject.native`, `coq/TEST_SUMMARY.md`, `coq/known-duplicate-names.txt`
y `sources/coq-verification-table.md`. En disco: 38 archivos / 7198 líneas. Trackeado: **37 /
7037**. `paper.md:1546` dice «38 teorías, 7198 líneas». Desde un clon limpio:
`_CoqProject.native` tiene una entrada fantasma, `test_every_native_theory_is_registered`
**falla**, y el conteo del paper es falso. Fue una decisión de esta sesión, tomada para
respetar la superficie de la sesión concurrente, sin mirar lo que arrastraba.

### 6. §5 ítem 11 sigue diciendo que la Observación 16 es lo que falta

`paper.md:1167` dice *«Su mecanización sigue ∅ … lo que falta es la identidad concreta de la
Observación 16»*; `paper.md:1622` dice *«La fila pasa a ⊢»*; `paper.md:4911` dice *«Con la
Observación 16 cerrada»*. Y la celda de §6.4 **no tiene punto** entre la mitad superada y el
veredicto nuevo: se pegó texto sin borrar lo que reemplazaba. Encontrado por dos revisores de
forma independiente. Esta sesión arregló la fila de `sources/` y dijo que la clausura había
llegado a todas las tablas; no había llegado al cuerpo del paper.

### 7. `sources/coq-verification-table.md` da ∅ y ⊢ al mismo objeto

Fila 16: la Definición 7 / el mapa acoplado $F$ «no está instanciado en Coq, todo el trabajo
mecanizado opera sobre el subsistema reducido». Fila 248: ⊢, 17 `Qed`. La afirmación de la
fila 16 la refuta el encabezado del archivo que esta sesión agregó.

---

## P1

### Tres entradas de ledger acreditan al archivo un paso que el archivo hace **por definición**

Es un solo patrón, y es el que produjo el P0 de Corolario 6:

- `fwbexp_list` (`FourierWalshGeneralN.v:342`) es una `Definition` armada desde los términos
  de la expansión, **sin ningún lazo con `fwcubesum`**. Así que
  `prop21iii_mean_dominates_general_n` acota por desigualdad triangular una expresión
  postulada, no la conducta *softmax* real. Delator: a diferencia de la cadena de Obs 16, no
  lleva restricción `length (snd p) = length a`, así que sus subconjuntos no tienen por qué
  vivir en $[n]$ — imposible si fuera de veras la esperanza sobre el cubo.
- `rule_cov` (`Observacion16ClosedForm.v:55`) es igualmente una `Definition` como suma
  término a término: la bilinealidad que invoca la demostración del paper se **asume por
  construcción**. La identidad del lado espectral es ⊢; su identificación con
  $\mathrm{Cov}_w(V,C)_l$ no.
- `obs16_with_key_normalization` es **vacuo respecto de lo que su encabezado dice**: `c` es un
  real arbitrario, `n` no aparece, y la prueba es `rewrite …; ring`. Multiplicar los dos lados
  de una igualdad ya probada por un escalar no mecaniza el $1/\sqrt n$.

Los dos primeros son un lema cada uno. La descripción honesta: la identidad espectral está ⊢,
su identificación con el objeto del paper no.

### La «clasificación completa por argumento de anulador» tiene mecanizada sólo la suficiencia

`MomentOrderDecidesTheSlowField.v` prueba que todo `L` lineal homogéneo muere
(`first_moment_coupling_dies_at_equilibrium`, general y correcto) y que una constante no muere.
La **necesidad** —que *sólo* los homogéneos lineales mueren— vive en un bloque de comentario,
líneas 185–197. El archivo sostiene las dos posiciones: la línea 35 dice que la clasificación
«queda **ABIERTA**», la 194 dice «las dos mitades, mecanizadas» (queriendo decir suficiencia +
el lema de la constante, que no es necesidad + suficiencia). Esta sesión reportó la
clasificación como cerrada y como la evidencia que baja la pregunta de top-4; es suficiencia
mecanizada más una página de anulador a mano.

### La provenance del arreglo disperso, en el mensaje de commit, es falsa

`artifacts/connectome_tc_probe_malecns_block.json` lleva `"path": "sparse-randomized"` en sus
tres filas y está citado en `paper.md:6483`. El mensaje de commit dice «ningún número
publicado cambia —los artefactos salieron por la ruta densa—». Además ese artefacto tiene
`n_pass 2/3`, con `d=4` en `PASS: false`, sobre una matriz de 600×600 —trivialmente
densificable—, así que el cruce contra la ruta densa estaba disponible y no se hizo: el test
lo hace sólo en `worm, d=4`. La **matemática** del arreglo sí se verificó de forma
independiente: las cuatro caras son mutuamente consistentes a $\le5{,}3\cdot10^{-15}$ contra
una `C` densificada.

### 58 líneas de código muerto duplicado dentro de `project_bank_sparse`

La función va de la línea 70 a la 207 con un `return` en 146–149; las líneas **150–207** son
un segundo docstring, un segundo juego completo de `matvec/rmatvec/matmat/rmatmat`, un segundo
`svds` y un segundo `return`, todo inalcanzable. El arreglo se aplicó **pegando** la
implementación nueva delante de la vieja. Los 10 tests pasan y no pueden verlo.

### La guarda de las guardas tiene tres agujeros, y uno de sus cuatro trabajos es falso como está escrito

`ALL_GUARDS` de `test_guards_are_nonvacuous.py` omite tres de los once tests de
`test_guards_are_healthy.py`, entre ellos `test_every_native_theory_is_registered` — el que
por el P0-5 está actualmente **falso** en el árbol commiteado y que nadie mutó. Y «todo `.v`
tiene fila en `TEST_SUMMARY.md`» vale **sólo para `coq/theories`**: **35 de 38** archivos de
`coq/theories_native/` no tienen fila. La afirmación de CLAUDE.md es falsa como está escrita.

### Las tres pruebas de `build_pdf` están condicionadas a una ruta que CI nunca crea

`_VENV_PY = ROOT/".venv"/"bin"/"python"`, pero el workflow corre con
`working-directory: analysis`, así que `uv venv .venv` crea **`analysis/.venv`**. La condición
es permanentemente verdadera en CI, de modo que los tres salteos no son ruido de entorno: son
la única comprobación mecánica de que `build_pdf.py` corre y de que las figuras se regeneran
—la convención «toda figura es regenerable desde analysis/ + data/»—, muerta por construcción.

### El cuarto salteo esconde 10 pruebas, no una

`test_lifegpt_probe.py` saltea a nivel de módulo y oculta **10** funciones: son 13 pruebas no
corridas, no 4. Tiene su propio interruptor `LIBERTAD_REQUIRE_LIFEGPT=1`, que **no** está en
el comando autoritativo documentado. Los números del Apéndice F.6.1 se comparan sólo contra el
JSON commiteado; nada lo re-deriva.

### Conteos de teorías atrasados

`CLAUDE.md:127`, `AGENTS.md:127`, `README.md:132` y `README.md:158` dicen 177/37; el árbol
tiene **197/38**. Los del paper **sí** están guardados
(`test_paper_coq_preamble_side_counts_match_the_tree`); los de CLAUDE.md no.

### Divergencias de estado entre registros (todas verificadas)

| Resultado | §6.4 | `coq-verification-table.md` | otro | veredicto |
|---|---|---|---|---|
| Corolario 6 | ⊢ `:1611` | ◐ `:38` | CHANGELOG ⊢ | **el paper es el error** → ◐ |
| Observación 16 | ⊢ `:1622` | ⊢ | §5 `:1167` dice que falta | §5 atrasado |
| Definición 7 / mapa $F$ | ◐ `:1614` | **∅ `:16` vs ⊢ `:248`** | el `.v` refuta `:16` | tabla auto-contradictoria |
| bloque nativo | 38 / 7198 | cita el archivo | un clon ve 37 / 7037 | archivo sin commitear |
| Definición 11 | ◐ `:1568` | **⊢ `:15` vs ◐ `:224`** | `CliffordModelCl20.v` existe | `:15` atrasada |
| Proposición 1 | ◐, 3 archivos | ∅, sin archivo `:20` | los 3 `.v` existen | tabla atrasada |
| Medida producto ($n=2$) | mecanizada | ⊢ `:136` | encabezado `coq:` dice «no mecanizado» | encabezado atrasado |
| Lema 2 | ∅ | ∅ | `coq/README.md:28,972` dice que `Bisimulation.v` lo prueba | README atrasado |
| Proposición 10 | ∅ | ∅ | `coq/README.md:25,969` idem | README atrasado |

---

## Lo que la revisión CONFIRMÓ, explícitamente

- **La mecanización es real, verificada de forma independiente**: `coqc` nativo, uno por vez,
  los trece archivos compilan y son autocontenidos; `Print Assumptions` sobre los diez
  teoremas cabecera devuelve sólo los axiomas de `Coq.Reals`; cero axiomas del proyecto, cero
  `Admitted` alcanzable; los conteos de `Qed` del mensaje de commit coinciden exactamente; el
  peligro `disc` está manejado (importado después de `Reals`).
- **La cadena del juego lento congelado es correcta y fiel a §2.2 palabra por palabra**,
  general en $d$, en el número de regiones y en $W_q,W_k,W_v$, sin circularidad, con
  `Wv_injective` cargando peso exactamente una vez.
- **21(i) y (ii) en general $n$, sobre el objeto real**; (ii) algo **más general** que el paper.
- **«La derivada discreta no se postula» se sostiene**: el paper define $D_l$ espectralmente y
  `rule_Dl` es exactamente eso.
- **`regime_escape_spectral` es correcto en las dos ramas**, y su tipo cerrado toma exactamente
  las hipótesis de la Proposición 9.
- **`fwchi_xor` necesita de veras `length u = length w`**, y la historia de que la numérica no
  podía verlo se sostiene.
- **La matemática del arreglo disperso es correcta**, cuatro caras consistentes a $5{,}3\cdot10^{-15}$.
- **Registros caros limpios en los dos sentidos**: 197/197 y 38/38 en `_CoqProject`, cero
  fantasmas salvo el P0-5, `result-ids.json` consistente (63 = 63), bibliografía exactamente
  157 sin huecos ni duplicados, `AGENTS.md` idéntico byte a byte a `CLAUDE.md`, cero
  `Admitted.` reales en los 235 archivos.
- **La auditoría de pérdida está limpia** sobre `paper.md`: declarado el renombre de las cuatro
  hipótesis, los 66 fragmentos se ordenan en borrado deliberado de afirmaciones **falsas**,
  reformulación, artefactos del propio mapa de renombre, y la renumeración de la bibliografía.
  Las atribuciones que un árbitro castigaría perder —Balduzzi 2018, la especialización de
  Mazumdar–Ratliff–Sastry, $g\lambda'-\mu'$ como punto del espectro— están todas presentes.

## Lo que NO sobrevivió la verificación

- El «55 %» de la fila de margen espectral más chico: recomputado desde los artefactos **sin
  redondear** da **54,92 %**, o sea el paper tiene razón. Lo que está mal es el otro extremo:
  las siete filas restantes dan **1,71–10,55 %**, no «1,7–11 %».
- «La ruta dispersa no funcionó en ninguna llamada»: el archivo es **nuevo** en `0eb7a3e`, así
  que no hay historia que lo sostenga, y el mecanismo culpado se reproduce sólo con un
  `rmatvec` que no hace `reshape` —una forma que nunca se commiteó—. Queda como plausible, no
  establecido.
- `coq/README.md` no lista `theories_native/`: es cierto, pero el archivo es una narrativa
  curada que sistemáticamente no lista los archivos recientes (110 de 197), así que no es una
  divergencia nueva.

## La lección que se lleva a regla

**§XXI se cumplió al pie y no alcanzó.** Esta sesión convirtió una lección de prosa en guarda
—lo correcto— y la guarda (a) no ve el defecto en las dos tablas que más importan, (b) no ve
las tablas indentadas, y (c) su propio registro congelado no cubre ninguna de las dos cosas.
Al mismo tiempo, el arreglo a la guarda de Coq cambió una pantalla de `s` por una pantalla de
`.`. El patrón común de los cinco P0 es el mismo y no es «faltó una guarda»: es **una guarda
que mide una cosa parecida a la que dice medir**. Un conteo de pipes no es un conteo de
celdas; resolver `jscoq` desde `analysis/` no es resolverlo desde `wasm/`; filtrar `[Error]`
no es leer un código de salida. Corolario operativo, que §XXI no dice: **una guarda nueva se
valida inyectando el defecto que motivó la guarda Y el defecto vecino que ella NO cubre**, y
si el segundo pasa, eso se declara en el registro en vez de descubrirse en la revisión
siguiente.


---

## Qué se arregló en esta misma sesión, y qué quedó

**Arreglado y verificado.**

1. `_compile_errors` ahora exige `returncode == 0` y sintetiza una línea de error cuando
   `check.sh` sale distinto de cero sin emitir `[Error]`. Verificado **no vacuo** simulando un
   `check.sh` que sale 2 con ese mensaje exacto: la guarda falla. Y una teoría real sigue
   compilando, así que el camino feliz no se rompió.
2. La sonda de toolchain pregunta desde `wasm/`, el cwd de `check.sh`.
3. La guarda de tablas cuenta **celdas**, tolera indentación y blockquotes, ignora los bloques
   con *fence*, y reporta la **cabecera** cuando la rota es ella. Validada contra nueve formas,
   cuatro de las cuales la versión por pipes no veía. Al correrla apareció lo que el revisor
   había marcado: `coq/TEST_SUMMARY.md` 69/94/95/96 y `sources/coq-verification-table.md` —
   arregladas fusionando la celda descartada, así que la **atribución de arte previo** de
   `Proposicion21RuidoPositividad.v` (Weinberger y Shayevitz) vuelve a estar visible.
4. **Corolario 6 → ◐** en §6.4 y en los cinco sitios del paper que afirmaban el general $n$,
   más `CHANGELOG.md` y `NUCLEO.md`. La fila ◐ de la tabla detallada **era la correcta** y se
   conserva.
5. §5 ítem 11 dice ahora lo que dice §6.4 sobre la Observación 16, y la celda de §6.4 se
   reescribió sin la mitad superada, con el punto que le faltaba, y **con el alcance que la
   revisión encontró**: lo mecanizado es la identidad del lado espectral; su identificación con
   $\mathrm{Cov}_w(V,C)_l$ pasa por una bilinealidad que la formalización toma por construcción.
6. La fila 16 de la tabla detallada ya no dice que el mapa acoplado $F$ no está instanciado en
   Coq, porque desde el 2026-09-24 lo está.
7. Los dos archivos con nombre de *scratch* tienen nombre significativo:
   `ZZZRuidoCuboScaffold.v` → **`CubeNoiseOperatorGeneralN.v`** (161 líneas, 16 `Qed`, trabajo
   real, ahora commiteado) y `ZZZCliffordGeneralM.v` → **`CliffordGeneralMDerivation.v`** (28
   líneas, **0 teoremas**: una derivación a mano que estaba commiteada con nombre de borrador y
   cuenta como «teoría» en el bloque nativo). Con el primero trackeado, el conteo del paper
   —38 teorías, 7198 líneas— pasa a ser verdadero **para un clon**, que era el defecto.
8. Los conteos 177/37 de `CLAUDE.md`, `AGENTS.md` y `README.md` pasan a 197/38, y la
   afirmación «todo `.v` tiene fila en `TEST_SUMMARY.md`» se corrige: vale para
   `coq/theories/`, y el bloque nativo **no está cubierto** (35 de 38 sin fila).

**Corrección de severidad del P0-3.** «Toda la historia de Coq WASM queda sin verificar» es
demasiado fuerte. `test_coq_native_build.py` lee **los dos** `_CoqProject` y compila las **235**
teorías con `coqc` nativo, y **sí** corre en el job `coq-guards` de CI bajo
`LIBERTAD_REQUIRE_COQ=1`. Entonces la **matemática está verificada en CI**, por el toolchain más
fuerte de los dos. Lo que no está cubierto en CI es que **jsCoq siga pudiendo cargar** los
archivos: un problema del *bundle* que leen los lectores, no de si las pruebas valen. Meter
`test_coq_check.py` a CI pide node y un `npm install` de ~140 MB por corrida, así que queda como
decisión de presupuesto, declarada, no hecha a escondidas.

**P1, cerrados después en la misma sesión.**

- **La bilinealidad ya no se toma por construcción: se demuestra.**
  `rule_cov_is_the_bilinear_covariance` (`Observacion16ClosedForm.v`, ahora 4 `Qed`, ambos
  toolchains código 0) prueba que `rule_cov` **es** la covarianza de la combinación lineal,
  contra las esperanzas de cubo `fwE`. Era el mayor de los tres «acredita un paso hecho por
  definición». **Y la estimación del revisor —«un lema cada uno»— resultó optimista para el
  otro**: lo que queda es que la esperanza de cubo de la regla **entera**, evaluada punto a
  punto, coincida con esa combinación lineal, y como `fwE` está definida **por carácter** eso
  pide primero una esperanza para función arbitraria más el intercambio de dos sumas finitas.
  Es un blanco acotado y con nombre, pero **no es un solo lema**.
- **El corolario del escalar declara ahora que NO mecaniza el $1/\sqrt n$** —`c` es arbitrario,
  `n` no aparece, la prueba es `ring`—. Se conserva porque documenta invariancia por escala, no
  porque cierre un paso.
- `1,7–11\,\%` → **`1,7–10,5\,\%`** en los dos sitios, recomputado desde los artefactos sin
  redondear (1,7117–10,5472 %). El «55 %» del outlier **era correcto** (54,92 %).
- **58 líneas muertas** eliminadas de `project_bank_sparse`, verificadas por AST antes y después.
  **Corrección al revisor**: no vinieron de «pegar la implementación nueva delante de la vieja»
  —el marcador de comentario aparecía **dos veces**, o sea que `str.replace()` sin `count` parcheó
  **las dos copias**; la duplicación era anterior—. Lección propia: en un archivo con cuerpos
  duplicados, un `replace()` sin límite «arregla» código muerto y no avisa.
- **Wolfram 1983** añadido con DOI **verificado contra Crossref**
  (`10.1103/RevModPhys.55.601`), no recordado. Bibliografía 157→158, renumerada 1..158 sin
  huecos, y las **23** citas autor-año del cuerpo resuelven todas.
- `coq/README.md`: `Bisimulation.v` → **Lema 1** (lo dice su propia cabecera) y la forma cerrada
  LQ → **Proposición 9**, las dos con nota `(corrected 2026-09-25, said "…")` al estilo de las
  correcciones del 2026-08-20 del propio archivo.
- Filas corregidas: **Definición 11** (decía ⊢ y «no se exhibe modelo»; `CliffordModelCl20.v` lo
  exhibe), **Proposición 1** (decía ∅ sin archivo mientras el paper citaba tres), y el
  encabezado `coq:` de medida producto (decía «no mecanizado» para una fila ⊢).
- **El gate de `build_pdf`**: resolvía sólo `ROOT/.venv` y CI corre con
  `working-directory: analysis`, así que los tres tests no corrían **nunca en CI**; además
  `test_build_pdf_html_smoke` estaba gateado sin necesitar el venv (importa en proceso). Ahora
  resuelve las dos ubicaciones. Local: de 2 pasando / 3 salteados a **3 pasando / 2 salteados**.
- **`LIBERTAD_REQUIRE_LIFEGPT=1` documentado** en `CLAUDE.md`/`AGENTS.md`: ese único `s` esconde
  **diez** funciones, así que «4 salteados» eran **13 pruebas** sin correr.

**Y el segundo eslabón también se cerró, el 2026-09-26** (`CubeExpectationIsLinear.v`, 12
`Qed`, 0 `Admitted`, ambos toolchains código 0). La estimación «un lema cada uno» era
optimista y la corrección de arriba —«no es un solo lema»— también: fueron **quince**
resultados, porque `fwE` estaba definida **por carácter** y hubo que construir antes la
esperanza de cubo de una función **arbitraria**. El paso que lo desbloqueó es
`fwprodl_gs_factor`: en la parametrización `fwgs`, el peso y el carácter se separan **punto a
punto**, de modo que `fwE_is_fwEf` identifica la esperanza por carácter con la general, y
`fwEf_of_expansion` da $\mathbb E[\varphi]=\sum_U c_U\mathbb E[\chi_U]$ para la regla
entera. La linealidad no pidió condición de no nulidad del denominador: $/D$ es un factor.

Con los dos eslabones, la Observación 16 y la Proposición 21(iii) hablan del **objeto real** y
no de una expresión postulada — que era el fondo de los tres hallazgos «acredita un paso hecho
por definición».

**Abierto.** Sólo la **necesidad** del argumento de anulador (mecanizada la suficiencia; la
necesidad sigue siendo una página en un comentario), y el paso **combinatorio** de 21(iii) —que
existe un vecindario minoritario—, que es el único ∅ que impide marcar la fila ⊢.
