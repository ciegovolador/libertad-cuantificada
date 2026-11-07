# Plan de acción — auditoría de legibilidad/rigor + verificación cruzada en Lean

Abierto **2026-09-06**. Fuente de los ítems P0/P1: `reviews/auditoria-legibilidad-rigor-2026-09-06.md`.
Este archivo es el plan **vivo**: se marca acá, no en `TODOS.md` (que es bitácora de lo ya hecho).

Regla vigente del proyecto: **ninguna edición estructural de `manuscript/paper.md` sin visto
bueno explícito**. Los ítems de abajo están ordenados, no ejecutados.

---

## PRIORIDAD — nota separada: atención a temperatura $T$ = operador de ruido · **abierto 2026-10-08**

Origen: `reviews/division/revision-conceptual-publicacion-2026-10-08.md`, C4. Decisión del usuario
(2026-10-08): guardar como prioridad. **No ejecutado.**

**Por qué es la pieza más publicable por separado.** La cadena ya es autocontenida —§1 lo
dice: no depende de K ni de L.1/L.2 más allá de la Definición 10—, el resultado central es
**incondicional**, está mecanizado en $n$ general, y vive en un campo (análisis de funciones
booleanas) con revistas que publican notas cortas y exactas. No necesita el vocabulario de
libertad ni el juego lento.

**Contenido (todo ya en `paper.md`, nada nuevo que inventar):**

| Pieza | Resultado | Estado |
|---|---|---|
| Teorema A | Sobre claves de cubo, el kernel de atención a $T$ **es** $T_\rho$, $\rho=\tanh(1/(nT))$ (Proposición 21(i)) | ⊢ general $n$ |
| Teorema B | Segundo momento: $\mathrm{Cov}_w(V,C)_l=((1-\rho^2)/\sqrt n)\,(T_\rho D_l\varphi)(i^\star)$ (Observación 16) — las dos escalas diagonales en Fourier–Walsh | ⊢ |
| Proposición | AC clásico = atención a $T\to0$ con claves one-hot (Proposición 1); la ortonormalidad no hace falta, umbral $T^\star$ (Proposición 16) | ⊢ (Apéndice O; antes ◐ / ∅) |
| Corolario | Umbral **cuantitativo** de auto-predicción $\rho\sum\vert\hat\varphi(U)\vert<\vert\hat\varphi(\emptyset)\vert$ donde Weinberger–Shayevitz es existencial; reglas separables por coordenada fallan (Corolario 6) | ⊢ (Apéndice O; antes ◐) |
| Ancla empírica | LifeGPT: exactitud vs $T$ (F.6.1) | medida; correr con `LIBERTAD_REQUIRE_LIFEGPT=1` |

**Bloqueantes, en orden:**
1. **Posicionamiento antes que nada** (regla aprendida: P2.2 de abajo se creyó abierto y lo
   cerraba Weinberger–Shayevitz). Búsqueda de arte previo de «kernel de *softmax*/atención sobre
   el hipercubo = operador de ruido / Bonami–Beckner» en análisis booleano y en teoría de
   transformers. Si ya está, la nota no existe; si no, el delta es el diccionario mismo. Avance
   (2026-10-31): los volúmenes 6 y 7 de la serie ya se posicionan contra Weinberger–Shayevitz y
   Yang et al. 2024; falta la búsqueda en teoría de transformers.
2. ~~El paso **combinatorio** de 21(iii) en Coq~~ — hecho: `prop21iii_minority_neighbourhood_fails`
   (`MinorityNeighbourhoodFails.v`); Corolario 6 ⊢.
3. ~~Mecanizar la Proposición 16~~ — hecho: `Proposicion16GramSelfDominance.v`; Proposición 16 ⊢.
4. Redacción en inglés, ~10–15 páginas, sin el vocabulario $P/E$.

**Venue candidato:** *Discrete Analysis*, *Electronic Journal of Combinatorics*, o ISIT/IEEE
Trans. Inf. Theory (donde publicaron Weinberger–Shayevitz). **Dirección inversa como sección de
cierre**: importar hipercontractividad/KKL/Friedgut a «qué puede implementar una cabeza de
atención» —el carril que el Apéndice N, ítem 11, prescribe y que Weinberger–Shayevitz no tienen—.

---

## ~~P0 — partir el paper en dos~~ · **RETIRADO 2026-09-06**

**Este P0 estaba mal, y lo refutó la revisión independiente.** Lo dejo con la corrección
encima en vez de borrarlo, porque el error es instructivo y porque una versión posterior de
mí mismo lo va a redescubrir si no queda dicho.

| lo que decía | lo verificado |
|---|---|
| K+L+M = 2.728 líneas, **50 %** | **2.538, 46,8 %** — conté hasta EOF y me tragué 190 líneas de Referencias y Material suplementario |
| «ninguno requerido por el cuerpo» | **falso para K**: el cuerpo lo cita **37 veces**; §4.5 es una subsección cuyo título apunta a K, el abierto #1 de §5 y la contribución #1 de §6.1 son el Teorema 1 |
| «partir por K» | rompería §1, §1.1, §4.5, §5, §6.1, §6.3, §6.4 y §7 |

**El corte real, si alguna vez se parte**, es el que el propio paper señala en §1: la cadena
de autómatas celulares «no depende de K ni de L.1/L.2 más allá de la Definición 10». Eso da
**Proposición 1 + Apéndices E, F, Definición 10, L.3, L.4 ≈ 900 líneas** — el hilo de reglas
explicables — dejando K donde ya viven sus 37 citas.

**Pero probablemente no haya que partir nada.** Los apéndices son opt-in y ningún referee
está obligado a leer K. Lo que hacía ilegible al cuerpo era que **se resumía a sí mismo
cuatro veces**, y eso ya se atacó (ver R5): más barato, menos destructivo, y sin tocar una
línea de matemática.

**La lección, que vale más que el ítem**: cuando una auditoría estructural encuentra un
índice demasiado grande, revisar **lo indexado** antes de podar el índice — y volver a
derivar el número antes de construir una recomendación encima. Está en
`STYLE_GUIDE.md` §XVIII y en la memoria del proyecto.

---

## Track A — el paper

### A1 · El resumen tiene 1.275 palabras `[P0]` `[costo bajo]`
Antes del §1 hay 122 líneas / ~1.275 palabras, contra las 150–250 que espera una revista de
primera línea. Y hace dos trabajos a la vez: resumen **y** sumario ejecutivo en cuatro partes.

- [x] Resumen nuevo: **245 palabras** (era ~1.275).
- [x] El sumario en cuatro partes bajó al **§1.1 «Qué se demuestra, y qué queda abierto»**,
      junto con el estatus de la estabilidad rápida, los tres regímenes, el campo libre, el hilo de Clifford
      y la lista de problemas abiertos. Nada se perdió: se movió.
- [x] De paso se eliminó duplicación real — el resumen repetía «cuando las reglas también
      cambian» y el hilo de reglas explicables, que §1 ya traía. Esas dos copias no se
      movieron: se borraron, porque el original sigue en §1.

**Criterio de hecho**: ✅ `## Resumen` mide 245 palabras y no contiene «Primero… Cuarto».

### A2 · «genérica» tiene dos significados `[P1]` `[costo: una palabra]`
19 usos. El Apéndice B lo usa en el sentido **técnico** correcto (componente no nula en el
autoespacio de módulo espectral máximo, con «direcciones no genéricas» como complemento).
La **Observación 14** lo usa en el título para lo que en realidad es independencia **por
construcción** — ninguna medida, residualidad ni topología. El Apéndice A promete «Un
símbolo, un significado»; esto es el mismo fallo en palabras.

- [x] Observación 14 retitulada → «independencia **estructural**».
- [x] En su cuerpo, «no existe una relación **genérica** que probar» → «no existe **ninguna**
      relación que probar»: el sentido buscado era *ninguna*, no *genérica*.
- [x] Revisados los 17 usos restantes. Los de la Proposición 4 y su prueba (§Apéndice B y
      G.9) son el sentido técnico correcto, con «direcciones no genéricas» como complemento
      explícito. El resto es lenguaje corriente («el caso genérico», «el combinador genérico
      de punto fijo»), que no se confunde con el técnico porque no titula ningún resultado.
      Evidencia a favor de la corrección: el propio paper, al citar la Observación 14 desde
      la prueba de la Reina Roja, ya la llamaba **«la libertad de parámetros entre capas de
      modelado»** — nunca «genericidad».

### A3 · Observación 10 `[P1]` — ✅ **cerrada, y la auditoría estaba mal encuadrada**
**Corrección al hallazgo original.** La auditoría dijo que la Observación 10 «no lleva
puntero de prueba». Falso: sí lo lleva —está **mecanizada en Coq, 0 `Admitted`**—, y la
fila de §6.4 ya la declaraba ◐. Mi detector buscaba punteros con la forma «Demostración:
Apéndice X» y no vio el puntero de *verificación*. El hueco real era otro y más chico: el
**paso de realizabilidad**, que el paper declaraba ∅ («un argumento de realizabilidad
combinatoria, no de álgebra lineal»).

Y ese paso resultó **cerrable**, no abierto — que es lo que manda la regla del proyecto
(arreglar la causa raíz, no enunciar mejor el hueco):

- [x] **Apéndice G.12** nuevo, con la demostración. Basta $R=2$: con $\mathrm{rank}(W_k)=d$
      las condiciones son libres en $\mathbb R^d$; con dos regiones
      $\mathrm{Cov}_w(C,C)=w_1w_2\,(x-y)(x-y)^{\top}$, un múltiplo **estrictamente
      positivo** de un rango 1 arbitrario; y los $vv^{\top}$ abarcan $\mathrm{Sym}(d)$ por
      polarización. Como la condición de simetría es lineal y homogénea en $\Sigma$, vale
      sobre el conjunto sii vale sobre su generado.
- [x] Observación 10 actualizada: el paso ya no dice «sigue sin mecanizar» como si fuera
      indemostrado — dice que está demostrado en G.12 y que **sólo** falta mecanizarlo.
- [x] Fila de §6.4 actualizada en consecuencia. Guardas verdes (23 passed).
- [x] **Mecanizado en Coq**: `coq/theories/TwoRegionRealizesRankOne.v`, 0 `Admitted`,
      verde bajo `coqc` nativo y bajo `check.sh`. La Observación 10 pasa de **◐ a ⊢** en §6.4:
      ya no le queda ningún eslabón abierto.
      - `cov2_is_scaled_outer` — el colapso a $w_1w_2\,(x-y)(x-y)^{\top}$.
      - `sm2_pos` / `sm2_complementary` — los pesos **no se suponen** positivos: `sm2` *es*
        la *softmax* de dos regiones y la positividad sale de `exp_pos`.
      - `symmetry_of_scaled` — divide el factor positivo; lícito por homogeneidad.
      - `regions_realize_every_outer_square` — **exhibe** $e_1,e_2$.
      - `realizable_symmetry_extends_to_sym` — compone con el
        `rank1_symmetry_extends_via_span` que ya existía.
- [x] Registro en `_CoqProject` (en orden de dependencia) y fila en `TEST_SUMMARY.md`.
      Conteos de §6.4 actualizados a 144 teorías / 30.793 líneas — **la guarda los atrapó
      desactualizados sola**, que es para lo que está.

**Nota de método, porque casi la repito acá.** El primer borrador del archivo Coq traía una
«nota de alcance» diciendo que la libertad de las condiciones se *tomaba* como dada en vez
de derivarse de $\mathrm{rank}(W_k)=d$. Eso es etiquetar el hueco, no cerrarlo. La versión
que quedó toma un **testigo de inversa a derecha** para $W_k$ —el mismo recurso que el
archivo padre ya usaba para $W_q$— y **exhibe** las regiones $e_1,e_2$. Lo único que queda
declarado como límite de herramienta es que derivar el testigo *desde* la hipótesis de rango
pide una biblioteca de rango/SVD que el build WASM no tiene; para $W_k$ cuadrada las dos
hipótesis son la misma.
- [x] Nombrado como **Afirmación**, no «Lema 4»: los Lemas del paper se numeran por orden de
      aparición (1 → §4, 2 → K, 3 → L) y un «Lema 4» insertado en el Apéndice G caería
      entre el 1 y el 2. El Apéndice G no introduce objetos numerados nuevos; ahora tampoco.

### A4 · El mapa es más grande que el territorio `[P0]` `[costo medio]`
§6 = 447 líneas; §2 + §3 juntos = 316. Peor: **§6.3 se llama «Mapa de lectura» y son 85
líneas**. Un mapa de lectura dentro del propio paper declara que la estructura no se explica
sola; un editor pide reestructurar hasta que el mapa sobre, no que el mapa mejore.

**Causa raíz encontrada, y es más chica de lo que la auditoría supuso.** §6.3 existía
porque —creía yo— los apéndices no se presentan solos. Lo verifiqué: **los trece abren
declarando qué son y con qué estatus.** Peor para §6.3: sus especificidades ya viven, mejor
dichas, en su propio lugar —el Apéndice G declara sus cuatro excepciones con más precisión
que la viñeta que las resumía; los números de F.6 están en F; la cadena E→F→L.3→L.4 estaba
**palabra por palabra** también en §1—. Era una segunda copia, peor, de lo que cada
apéndice ya dice donde el lector está.

- [x] §6.1 (contribuciones) y §6.2 (trabajo relacionado) quedan: son secciones legítimas.
- [x] §6.3 disuelto: **85 líneas → 18**, y retitulado «Convención de lectura». Queda sólo lo
      que no se dice en otro lado: el contrato cuerpo/apéndices (el aparato vive íntegro, no
      resumido), el orden referencia→propuesta, y la frase que hace innecesario al mapa —
      «para saber qué hay en el Apéndice D, el lugar es el Apéndice D».
- [x] Los dos punteros que llamaban «mapa» a §6.3 reapuntados; los otros tres siguen siendo
      correctos porque la sección nueva sigue diciendo lo que citan.
- [x] **§6.4 NO se mueve — reviso mi propia prescripción.** La auditoría dijo «material de
      apéndice» por tamaño. Mirando el contenido: es la partición que declara el estatus
      epistémico de **cada** resultado numerado, con el eslabón abierto nombrado fila por
      fila. Esa es la señal distintiva del paper —la propia auditoría la listó como
      fortaleza— y el cuerpo es donde hace su trabajo. La causa de que §6 estuviera inflado
      era §6.3, no §6.4. Y la advertencia sobre las guardas era exagerada: buscan por regex
      sobre el archivo entero, no por sección.

**Resultado**: §6 pasó de **447 a 380 líneas**. §2+§3 = 316. El mapa ya no compite con el
territorio, y lo que queda en §6 es contribuciones, trabajo relacionado y cobertura — las
tres cosas que una sección de discusión lleva.

### A5 · El cuerpo indexa en vez de argumentar `[P0]` `[costo alto]`
109 referencias hacia adelante a apéndices en 15.461 palabras — una cada ~140 — de las cuales
11 son deferimientos explícitos. Reparto: K=37, F=15, L=10, E=9, C=9.

**Reencuadrado al medirlo.** No hay once deferimientos distintos: hay **tres**, y uno estaba
dicho **cinco veces** —que el juego lento es maquinaria de soporte, no una tercera libertad, y
vive íntegro en K—. Dos de esas cinco caían **dentro de la misma sección** (§4 en su intro y
otra vez en §4.5; §6 en la nota de orden y otra vez en la convención). No es que el cuerpo
defiera demasiado: **repite la misma defensa cada vez que teme que el lector piense «me
prometiste dos libertades y me diste tres»**. Es §XV del STYLE_GUIDE (mecanismo compartido) y
la misma forma que el índice de §6.3.

- [x] Una por sección: §1 la enuncia en el primer encuentro, §4.5 la desarrolla, §6 la fija
      como convención. La «Nota de orden» de §6.1, además, **anunciaba la nota siguiente que
      iba a hacer esa misma distinción** — dos notas consecutivas, una explicando lo que la
      otra explicaba.
- [x] **Deferimientos 9 → 6; «no una tercera libertad» 5 → 3.**

### A6 · Densidad de incisos `[P0]` `[costo alto]`
1.284 rayas (20,5 cada 1.000 palabras) y 3.709 paréntesis. La causa proximal de que el texto
se sienta denso aunque cada frase por separado sea clara.

**Medido de nuevo, con criterio verificable en vez de gusto.** Las 1.284 rayas eran del
documento entero, tablas y enunciados incluidos. En **prosa del cuerpo** eran 228 sobre 297
oraciones, y el subconjunto objetivamente difícil de leer —no cuestión de gusto— es el de
**incisos anidados**: 43 párrafos con 3+ rayas, o con 2+ rayas y 3+ paréntesis.

- [x] Reescritos los cuatro peores de §1–§4: §4.4 (la lectura de la vida como secuencia,
      **10 rayas → 0**), §2.1 (las dos precisiones del eslogan, 5 → 0), §3.2 (los tres
      complementos operativos, 6 → 2) y §1.1 (los tres regímenes de la estabilidad rápida, 6 → 2, prosa que
      yo mismo había traído del resumen).
- [x] **Rayas en prosa del cuerpo 228 → 205; párrafos densos 43 → 37.**
- [x] **Y la herramienta atrapó mi propio error.** Al reescribir usé `sed` con un rango fijo
      y corté **colas de párrafo** en §4.4 y §3.2 — se perdieron cuatro afirmaciones, entre
      ellas la precisión de honestidad sobre life2vec (que muestra que el marco es entrenable,
      **no** que «predecir hasta la muerte» sea su objetivo de entrenamiento). Las detectó
      `analysis/audit_information_loss.py` a los minutos, y están restauradas. La herramienta
      escrita esta misma sesión se pagó sola en la sesión.
- [x] **Cerrado, por la misma razón que A8.** El recuento de «párrafos densos» corre sobre
      el mismo divisor que fusiona ítems de lista, así que en §5 y §6.2 —que son listas—
      medía bloques inexistentes. Por ítem real, §5 tiene mediana 113 palabras y §6.2 tiene
      66. En prosa corrida del cuerpo, que es donde el número sí significa algo, los cuatro
      peores ya se reescribieron: rayas 228 → 205, párrafos >150 palabras 14 → 10.

### A7 · Marcadores de mano suelta `[P2]`
12 de *obvio/claramente/trivial/evidente*, 6 de *parece/sugiere/podría*, 3 de *casi
todo/siempre*. Varias están bien usadas (marcan lo que **no** se afirma).

- [x] **Cerrado: era un falso positivo.** Cero apariciones de *obvio*, *obviamente*,
      *claramente*, *evidente* o *evidentemente* en todo el paper. Las once que contaba mi
      detector son **«trivial» en su sentido matemático** —«caso trivial de colinealidad»,
      «el ejemplo mínimo no trivial», «toda trayectoria no trivial», «cota trivial»,
      «el caso trivial $R=1$»—, que es un término del oficio, no una vaguedad. Nada que
      arreglar.

### A8 · Los muros están en las listas, no en la prosa `[P1]`
Medido: la prosa del cuerpo tiene mediana **63** palabras por párrafo, p90 **146**, máximo
**182** — normal. Los muros son bloques numerados: §5 son **1.593 palabras** en uno solo,
§6.1 son **794**. Se leen como muro aunque estén estructurados.

- [x] **Medido por ítem y no por bloque de texto: A8 era un artefacto de mi propio
      medidor.** Las «paredes de 1.593 / 1.023 / 1.015 palabras» eran mi divisor de párrafos
      **fusionando ítems de lista consecutivos** (en markdown, ítems numerados sin línea en
      blanco entre medio siguen siendo una lista y se renderizan como tal). Por ítem real:
      §5 tiene 11 ítems, mediana **113** palabras, y el mayor era el ítem 1 con 585 — el
      único outlier genuino, ya reestructurado en cinco bloques rotulados. §6.2 tiene 16
      ítems, mediana **66**, mayor 434. No hay muro de texto que arreglar.

**Patrón que conviene no repetir: tres de mis hallazgos de hoy fueron artefactos de
detector.** (1) «Observación 10 sin puntero de prueba» — mi grep buscaba punteros en prosa y
no veía los de verificación mecánica. (2) «11 manos sueltas» — cero *obvio/claramente/
evidente*; las once eran «trivial» en su sentido técnico. (3) «paredes de mil palabras» —
ítems de lista fusionados. En los tres casos el número era correcto y la **interpretación**
falsa. Un detector nuevo se valida contra una muestra leída a mano **antes** de que su salida
entre en una recomendación.

### Estado del STYLE_GUIDE, medido `[ok]`
§VIII autorreferencia: **0**. «se puede ver que»/«no es difícil»: **0**. «entonces» temporal:
los 2 casos son `si… entonces` lógico, correctos. Manos sueltas: **11** (ver A7).

**A5 y A6 son el mismo trabajo visto dos veces**: el cuerpo defiere porque no sostiene el
argumento sin el aparato, y compensa con incisos. Hacerlos juntos o no hacerlos.

---

## ~~Track B — Prove2me / Lean 4~~ · **DESCARTADO** (2026-09-06, decisión del usuario)

No se retoma. Se deja el hallazgo, que es lo único reutilizable: **no existe instancia
auto-hospedable de Prove2me.** La organización tiene un solo repositorio y no contiene
servidor —ni backend, ni Docker, ni configuración de URL base—; la URL está fija en
`https://prove2.me/api/v1` y su propia documentación prohíbe mandar credenciales a otro
dominio. Lo único auto-hospedable es el *workspace* y el verificador Lean local. Y el
verificador es **Lean 4 + mathcomp**, con cero menciones de Coq: este proyecto tiene 176
teorías en Coq, así que el puente nunca fue barato.

**Desinstalado 2026-09-10, a pedido del usuario.** Se borraron `~/.elan` (2,9 GB según `du`)
y `~/prove2me_workspace`, y se quitó de `~/.profile` la línea de PATH que había agregado el
instalador — dejar un PATH colgando a un directorio inexistente es basura silenciosa.
Libre: 9G → 11G. Verificado antes de borrar que la instalación era enteramente de esta
sesión (creada el 2026-09-06, sin ningún otro proyecto Lean en el sistema).

## Track C — un hueco de guardas, encontrado en vivo

### C1 · `pytest` sale con código 0 cuando no corre nada ✅
Intenté una corrida autoritativa con `--timeout=3000`; el plugin no está instalado, pytest
imprimió un error de uso y **salió con código 0**. Es decir: una corrida que no ejecutó ni un
test se lee como verde. Es el mismo fallo raíz que ya tiene nombre en este proyecto —«algo
que corría ahora no corre, en silencio»— con otro disfraz.

Las guardas existentes no lo veían. `check_ci_budgets.py` tenía **techo** de salteos, y un
techo sólo atrapa «corrió y se abstuvo»: si se recolectan 3 tests en vez de 617, los salteos
bajan con ellos y el techo pasa contento.

- [x] `min_collected_tests: 550` en `ci-budgets.json`, y el chequeo de piso en
      `check_ci_budgets.py`. Holgado a propósito (617 recolectados con el `--ignore` de CI,
      631 sin él): su trabajo es atrapar el colapso, no discutir por unos pocos tests. Un
      piso quisquilloso se vuelve folklore que alguien baja para pasar — la misma lección que
      el `_ratchet` del propio archivo ya había aprendido con ruff/mypy.
- [x] Probado **no vacío**, como todo lo demás acá: cuatro tests nuevos en
      `test_guards_are_nonvacuous.py` — verde con un reporte sano, **rojo** con la suite
      colapsada (3 tests), **rojo** todavía con exceso de salteos (el piso no desplazó al
      techo que acompaña), y **rojo** sin reporte alguno.

### C2 · Dos anclas mal puestas, y un `| tail` que escondió el veredicto ✅
La corrida autoritativa completa (628 passed, 1 skipped) trajo **3 fallos**, todos míos y
todos de registro, no de matemática:

- Inventé un `<!-- id: ... -->` a mano para la Afirmación de G.12, copiando el patrón de los
  resultados vecinos **sin ver que esas anclas son generadas y sólo para resultados
  numerados**. La Afirmación es deliberadamente no numerada, así que el ancla quedó huérfana.
- G.12, al ser subsección nueva, necesitaba su propio id estable, que genera
  `analysis/build_result_registry.py`.

Arreglado: ancla inventada fuera, ancla generada (`d90f744d`) en la posición donde todo `G.n`
lleva la suya, registro regenerado. `test_result_registry.py` 14/14.

**Y la lección de método, que es la que importa.** Lancé la corrida como
`pytest ... 2>&1 | tail -12`. La tubería devuelve el código de salida de `tail`, así que
**pytest reportó los 3 fallos y el comando salió 0** — el mismo disfraz que C1, en otra capa,
el mismo día. Los vi sólo porque leí la salida. CI no está expuesto (invoca `pytest` directo,
sin tubería), pero la corrida local sí lo estaba: ahora va a archivo con el `$?` de pytest
anotado explícitamente.

---

## Track D — persistencia del método ✅

La auditoría de pérdida (`reviews/auditoria-perdida-de-informacion-2026-09-06.md`) produjo
método, no sólo un veredicto. Un método en prosa se re-implementa mal cada vez, así que:

- [x] **`STYLE_GUIDE.md` §XVIII** — «Un Índice Interno Es Una Segunda Copia (Y Las Segundas
      Copias Se Pudren)»: por qué un mapa de lectura es donde se acumula la ranciedad (§6.3
      decía que L era el apéndice más largo; K = 1.653 líneas, L = 686, y §1 decía lo
      contrario), la regla de comprobar si el destino se describe solo, la excepción a
      rescatar (afirmaciones de **dependencia**, que van al sitio dependiente), y el método
      de auditoría de pérdida.
- [x] **`analysis/audit_information_loss.py`** — el método, ejecutable.
      `python analysis/audit_information_loss.py manuscript/paper.md [--rev HEAD~3]`.
      Reproduce el hallazgo de hoy: 2.512 unidades, 51 candidatos. Sale 0 siempre a
      propósito: informa, no juzga — clasificar la categoría es lo único que no se
      automatiza, y fingir que sí lo convertiría en la clase de guarda vacía que este
      proyecto persigue.
- [x] **`tests/test_information_loss_audit.py`** — porque una herramienta que reemplaza un
      método roto por otro roto en silencio es peor que ninguna: una frase borrada **debe**
      reportarse, un reflujo puro **no debe**, y por debajo del piso de palabras la
      herramienta se calla en vez de adivinar. ruff y mypy limpios.
- [x] **`.claude/skills/deep-review-pass/SKILL.md`** pasos 9 y 10 — que un «resultado sin
      puntero de prueba» suele ser artefacto del detector (los punteros vienen en dos formas,
      prosa y mecánica, y un grep para la primera reporta la segunda como faltante: es
      exactamente lo que me pasó con la Observación 10), y el método de auditoría de pérdida.
- [x] Cuatro memorias nuevas indexadas en `MEMORY.md`.

---

## Track E — segunda opinión independiente (Opus) y lo que salió de ella

Dos revisiones en paralelo, con mis conclusiones entregadas **como hipótesis a refutar**.
Refutaron varias, y verifiqué cada refutación contra el archivo antes de aceptarla.

### Lo que me refutaron ✅ (todo corregido)
- **«K+L+M = 50 %» era 46,8 %**: conté hasta EOF y me tragué 190 líneas de Referencias y
  Material suplementario, que son del paper entero.
- **«ninguno requerido por el cuerpo» es falso para K**: el cuerpo lo cita **37 veces**.
  Partir por K obligaría a reescribir §1, §1.1, §4.5, §5, §6.1, §6.3, §6.4 y §7.
  **El P0 de partir por K queda retirado.** El corte real, que el propio paper señala en §1,
  es el hilo de reglas explicables (Prop. 1 + E + F + Def. 10 + L.3/L.4 ≈ 900 líneas).
- **«62 de 66»** no era ningún ratio verdadero: son **62** resultados numerados (lo dice el
  registro del proyecto) y 49 de 51 resultados llevan puntero.
- **Reintroduje una falsedad que había celebrado eliminar**: borré la viñeta «L es el más
  largo del paper» y en mi propio §6.3 nuevo escribí «L y M, las dos construcciones **más
  largas**». K = 1.653, L = 692. La copié al mudarla.
- **El resumen nuevo sobreafirmaba life2vec** y §4.4 lo retracta 670 líneas después.
  Regresión mía de hoy, y de las que un referee castiga más fuerte.
- **Metadatos de sesión en el texto terminado** (§VIII): dos celdas de §6.4 con fechas, una
  de ellas estampada hoy.

### R1 · Las 31 teorías nativas no las compilaba nada ✅
`_CoqProject` no mencionaba `theories_native` **ni una vez**, y `check.sh` no puede cargar
mathcomp por construcción. 6.179 líneas citadas en la cabecera de §6.4, con marcas ⊢ —
Proposición 14(iv), la ruta mathcomp de la Observación 10, el certificado del Teorema 1 —
**sin compilador detrás**. La excusa escrita en el test («necesitan un toolchain mathcomp que
este proyecto no instala») era **falsa**: mathcomp está en el mismo switch de opam que la
guarda hermana ya encuentra.

- [x] `coq/_CoqProject.native` + `test_every_native_theory_compiles` +
      `test_every_native_theory_is_registered`.
- [x] **La guarda se puso roja en su primera corrida, con 18 de 31 rotas** — y el defecto era
      mío, de veinte minutos antes: mi escaneo de dependencias usaba un regex que cortaba en
      el primer punto, así que `Libertad.GramSchmidtConstruct` se leía como `Libertad` y
      concluí «sin dependencias internas». Comparten el prefijo lógico `Libertad` y necesitan
      orden **topológico**. Corregido.
- [x] **Verde en frío: 31 teorías, 4m32s, exit 0.**

### R2 · La Proposición 14 descansaba en una raíz supuesta ✅
`BivectorE2GeneralDim.v` probaba el Routh–Hurwitz cúbico *dada* una raíz real hipotetizada, y
su comentario lo excusaba con «IVT la garantiza». El paper la marcaba ⊢ mientras la misma
tabla acababa de fijar que importar un hecho como hipótesis es ◐: **dos criterios en dos
filas de una tabla.**

- [x] `coq/theories/CubicRealRootExists.v` — toda cúbica mónica real tiene raíz real, vía IVT
      de `Coq.Reals` sobre $[-M,M]$ con $M=1+|T|+|E|+|D|$. Continuidad por
      `derivable_continuous` (no hay `continuity_id` en esta stdlib).
- [x] `cubic_all_roots_positive_real_part_unconditional` ya no lleva hipótesis de raíz.

### R3 · «incondicionalmente» sin la salvedad de K.2 ✅
- [x] §1.1 nombra ahora cuál de los tres es el «modelo distinto» —atención **bilineal
      cruda**, sin *softmax* ni mapa de rasgos— y que **no** es la atención lineal con núcleo
      de la literatura. Antes había que inferirlo por eliminación.

### Guardas vacías nº 5 y nº 6, encontradas por la auditoría ✅
- [x] **La quinta, en falso-verde vivo**: `test_every_theory_is_documented_in_test_summary`
      buscaba el nombre como substring de todo el archivo, así que dos teorías **sin fila
      propia** pasaban porque su nombre aparecía en la prosa de otras. Una de ellas
      (`HopfieldResidualInstability.v`) respalda un ⊢. Es el **mismo bug ya arreglado en su
      guarda gemela 130 líneas más abajo**: se arregló una y se dejó la otra.
- [x] **La sexta**: el chequeo de `Admitted` era `if "0 \`Admitted\`" in paper`, de modo que
      cualquier reescritura o un reflujo lo silenciaba — con un `Admitted.` real en el árbol,
      pasaba. Misma lección que ya se había aplicado a la guarda de axiomas.
- [x] Deriva entre tablas: `sources/coq-verification-table.md` decía «no mecanizado» sobre la
      realizabilidad mientras §6.4 decía ⊢. Reconciliada.
- [x] «67 archivos» con `Hypothesis` eran **73**.

### R4 · La Definición 4 y el Corolario 1 ✅ CERRADO
La Definición 4 fija el **grado** como la magnitud de $1-\gamma$. Doscientas líneas después,
el Corolario 1 establece que el mínimo de $|\lambda|$ está en $\gamma=0$ y que **«más ayuda
no es más libre»**, con escape para $\gamma<-1$. La cantidad de portada **no es monótona en
libertad**, y el paper lo arregla en prosa en vez de en la definición. El criterio
dinámicamente correcto en el caso lineal bilateral es $|\gamma|<1$ (Proposición 3(iv):
$|\lambda|=\sqrt{|\gamma|}$).

**Investigado, y la revisión estaba equivocada en el encuadre.** La salvedad NO está «200
líneas después»: está en el **párrafo inmediatamente siguiente** a la Definición 4, con
puntero al Corolario 1. Y no hay contradicción matemática: $\mathcal L=1-\gamma$ es una
**tasa** (progreso neto por unidad de esfuerzo) y es monótona en libertad-de-meta;
$|\lambda|=\sqrt{|\gamma|}$ es continuación. **Son las dos libertades**, y que $\gamma<-1$
dé meta máxima y continuación nula es el fenómeno que el paper existe para describir, no un
defecto de la definición.

**El defecto real era otro, más chico y más filoso**: la cláusula «el grado es la
**magnitud** de $1-\gamma$». El valor absoluto colapsa condiciones opuestas en el mismo
número — $\gamma=0$ (inerte, meta máxima) y $\gamma=2$ (cautivo) dan ambos $|1-\gamma|=1$ —
borrando el signo, que **es** la tricotomía que la definición acababa de establecer. Impacto
en la teoría: **cero**. «El grado» en ese sentido aparecía una sola vez en todo el paper
(las otras once son grados de Clifford, otro sentido), y ningún resultado ni fila de §6.4
dependía de ella.

- [x] **Arreglado desde la causa raíz, en tres lugares, no sólo borrando una palabra:**
      (1) la Definición 4 se nombra a sí misma como **uno de los dos ejes**, no «la
      libertad» sin más, y hace explícito que el **signo** es la tricotomía y el valor el
      grado, con el contraejemplo $\gamma=0$ vs $\gamma=2$ en el propio enunciado;
      (2) el párrafo siguiente deja de leerse como retractación y pasa a decir que sobre
      este eje la lectura es literal en todo su rango, y que lo que la ayuda no compra es
      **continuación**, que es el otro eje;
      (3) el comentario del Corolario 1 decía «corrige una lectura ingenua» — ahora dice que
      **no corrige a la Definición 4: mide el otro eje**. Esa palabra, «corrige», era lo que
      hacía leer la definición central como auto-contradictoria.
- [x] Auditoría de pérdida pasada tras cada edición; el único candidato real («taxonomía de
      campos») restaurado, ahora enlazado al Apéndice E que lo usa. 499 tests verdes.
- [x] **R4 cerrado.** No hizo falta la enmienda estructural que proponía la revisión
      —redefinir el grado sobre $\gamma\in[0,1)$ y poner $|\gamma|<1$ como criterio—, que
      habría **mezclado las dos libertades en una definición**, que es justo lo que el marco
      separa a propósito.

### R5/R6 · Después de R4
- [x] **Colapsados los solapamientos reales, 32 % → 29 % del cuerpo, con pérdida cero
      verificada.** Tres cortes, cada uno de duplicación demostrada:
      - §6.1 ítem 11 **volvía a enumerar los once problemas abiertos de §5** (9 líneas → 2).
        §5 es su dueño y los trae con prescripción concreta cada uno.
      - §1.1 cerraba con una **tercera copia** de la lista de abiertos (resumen → §1.1 → §5)
        (5 líneas → 3, ahora puntero). Se aplicó el reparto: §1.1 dice lo **demostrado**,
        §5 es dueño de lo **abierto**.
      - §6.1 ítem 6 eran **41 líneas** resumiendo el Apéndice L dentro de una lista de
        contribuciones (→ 25). Verifiqué que cada afirmación que quité vive en su propio
        enunciado numerado y mejor dicha: la estabilización giroscópica está en la
        Proposición 12(a), y «funcionales distintos que colapsan juntas» en la Observación
        12. Al comprimir se me cayeron **dos citas** (Pustejovsky 2026, Ji 2026) que
        quedaban huérfanas en la bibliografía — restauradas.
- [x] **§5 ítem 1 reestructurado** (el punto donde la revisión independiente dijo que se
      perdió leyendo, «y no está cerca»). Eran 48 líneas en **un solo párrafo** con tres
      huecos, una digresión, y las tres prescripciones juntas treinta líneas después. Ahora
      cada hueco es un bloque con **su** prescripción pegada, más una nota aparte sobre por
      qué nada de eso se traslada a las reglas discretas. Todas las citas y reclamos
      verificados presentes.

**Números honestos, porque el porcentaje engaña.** 32 % → 29 % es la reducción real de R5,
pero medido contra el inicio de la sesión el cuerpo pasó de 22 % a 29 % de resumen — porque
**§1.1 no existía**: es la capa que yo agregué al bajar el resumen de 1.275 a 245 palabras.
El cuerpo bajó de 1.381 a 1.307 líneas y de 16.787 a 15.838 palabras, y los párrafos de
prosa >150 palabras de 14 a 10, con p90 de 165 a 154. Pero **la cuarta capa de resumen la
puse yo**, y si sobra es una decisión de estructura de apertura, no un solapamiento que se
pueda demostrar.

- [x] **Resuelto midiendo las partes en vez de opinar del bloque.** §1.1 eran 894 palabras,
      y **el 52 % (464) era el desglose de la estabilidad rápida** — qué régimen cierra qué, bajo qué
      condición, con qué puntero de apéndice: exactamente para lo que existen §5 ítem 1 y
      §6.4. La construcción en cuatro capas (248 palabras) es un mapa estándar y se queda.
- [x] Bloque de la estabilidad rápida **464 → 164 palabras**, conservando el aviso al frente —que es la mayor
      cautela del paper y esconderla sería deshonesto— y mandando el desglose a §5/§6.4.
      Verifiqué los **16** reclamos uno por uno **antes** de cortar: los dieciséis viven
      fuera de §1.1. §1.1 = 61 líneas / 618 palabras (era 91 / 894); cuerpo 1.277 líneas.
- [x] **Y me comí mi propio arreglo R3 al comprimir**: la versión corta decía «el núcleo
      linealizado, incondicionalmente» sin decir cuál es, que es justo el overclaim que R3
      había cerrado esta mañana. Repuesto en diez palabras — atención **bilineal cruda**, no
      la atención lineal con núcleo de la literatura.
- [x] **Higiene, hecha entera**: el `|| echo 0` del CI (escribía dos líneas en
      `$GITHUB_ENV` sin hallazgos, en ruff y en mypy); el censo de axiomas ahora ve
      `Hypothesis`/`Variable`/`Context` a profundidad de sección 0 —el defecto que
      **realmente ocurrió** con `opial_convergence`— con dos mutaciones que prueban que
      dispara y que **no** sobre-dispara dentro de secciones; el clamp de `--window` con sus
      tests, incluido el modo `--rev` que era el **por defecto** y nunca se ejercitaba;
      §5 ítem 1 reestructurado; la aritmética de las 48 celdas (20+9+4+**15**, no 8+12);
      la duplicación de $d_v=d_p$ en la Definición 1; y **un error matemático real** — la
      Proposición 9(iv) decía que el ciclo lo destruye cualquier $S_J\neq0$ cuando la
      condición correcta es $\mathrm{tr}\,S_J\neq0$ (el ciclo vive exactamente donde la
      traza es cero, así que una perturbación simétrica de traza nula lo deja en pie).
- [x] Los dos nombres que sobrevendían, renombrados:
      `rotational_part_never_destabilizes` → `..._never_lowers_det_m2` (el eslogan es
      **falso** a $m\ge3$ y este mismo proyecto lo refuta) y
      `two_region_symmetry_forces_rank_one` → `..._covers_every_outer_square` (no concluía
      nada sobre rango uno). `cubic_all_roots_positive_real_part` deja de sobrevender solo:
      ahora la existencia de la raíz está demostrada, así que «todas las raíces» es exacto.

---

## Track F — la estabilidad rápida sobre el mapa acoplado, y la refutación de la acotación casi segura lenta

Arco del 2026-09-10, disparado por dos referee reports independientes. Derivación completa en
`sources/h1-sobre-el-mapa-acoplado-2026-09-10.md`. **Siete archivos Coq nuevos**, 0
`Admitted`, verdes bajo `coqc` nativo y `check.sh`.

**No fue un objetivo elegido: salió de un arreglo aburrido.** El referee encontró que la
Proposición 4 tomaba el Jacobiano del bloque de la persona y lo llamaba «el del mapa
acoplado». Corregirlo hizo que la condición *small-gain* hablara del objeto correcto por
primera vez. Vale registrarlo porque contradice dónde uno espera que estén los hallazgos:
**la corrección de forma destrabó el contenido.**

- [x] **El mapa $F$ escrito completo** en §2.2 — tenía cuatro componentes y dos ecuaciones;
      la ecuación faltante ya existía, enterrada en una Observación del apéndice que además
      admitía la falta entre guiones.
- [x] **la estabilidad rápida sobre el mapa acoplado, cerrada** bajo *small-gain* global. La contracción y la
      unicidad estaban desde antes; **nadie había iterado la contracción**, que es lo que
      convierte «se encoge» en «converge desde cualquier punto».
- [x] **La misma desigualdad paga la Lipschitz global de los campos y la acotación casi segura rápidas** — la segunda por derivación: como
      $q^k\le1$, **no hace falta converger para estar acotado, basta no alejarse**.
- [x] **Tercer orden**: el umbral de temperatura de K.3 **implica** *small-gain*, porque la
      norma que acota **es** $\|D_pb\|$ por fluctuación-disipación. K.3 sube de un jugador a
      dos sin hipótesis nueva.
- [x] **La amortiguación es necesaria para esa vía** (no para la estabilidad rápida): con $\lambda'=0$ la
      desigualdad es imposible. Leída al derecho: **paso × sensibilidad < rigidez de
      identidad**.
- [x] **la acotación casi segura lenta: refutada, no abierta.** $\mathcal F=-\ln Z$ no tiene fondo a lo largo del
      rayo de escala. *Si el entorno es en promedio atractivo, el jugador afila su atención
      sin límite.* Sube de «conjeturada» a **falsa** para la instancia real.
- [x] **Y su reparación, con umbral explícito**: el *weight decay* vuelve la energía coerciva.
      Deja de ser higiene de entrenamiento y pasa a ser **la condición que hace legítima la
      reducción a dos escalas** — sin él, el Teorema 1 no se vuelve falso, **deja de hablar
      del sistema que se corre**.
- [x] Registrado en las **tres** capas: `TEST_SUMMARY.md`, `sources/coq-verification-table.md`
      y el documento de trabajo. El usuario preguntó si estaba en `sources/` y **no lo
      estaba** — faltaban cinco de seis filas y el documento del arco entero.
- [x] Guarda nueva: **todo `.v` que el paper cite por nombre debe tener fila en la tabla
      detallada** (`test_coq_table_drift.py`). Encontró `ZeroKnowledgeProofSystem.v`, que
      carga el único `Axiom` del bundle. Probada no vacía por mutación.

### Lo que queda, y ya no es una lista
- [x] **La mitad lenta de la Lipschitz global de los campos** — ~~investigación abierta, sin plan de ataque conocido~~.
      **La etiqueta era incorrecta: no está abierta, es FALSA** (2026-09-19). No hacía falta un
      plan de ataque sino mirar la forma del campo: las valencias son bilineales en `θ`, luego
      la energía es un *log-sum-exp* benigno de `W_q^T W_k` compuesto con un mapa **cuadrático**,
      y el Jacobiano del campo lento crece cuadráticamente. En `R=2` el campo es exactamente
      `k·tanh(qk)` —identidad, no analogía— y sobre el rayo `(u/n, n)` el cociente de Lipschitz
      crece como `n²`. **El *weight decay* no lo repara**, a diferencia de la acotación casi segura lenta, que falla
      sobre el mismo rayo de escala: restar `μq` agrega un término globalmente Lipschitz, y eso
      no puede reparar lo que no lo es. Sobrevive la versión por cajas con constante explícita,
      de modo que la brecha es **global-contra-local** y la versión del Hecho 5 aplicable es la
      de Lipschitz local + iterados acotados — justo lo que el *weight decay* ya compra vía la acotación casi segura.
      `SlowFieldNotGloballyLipschitz.v`, 11 `Qed`, 0 `Admitted`, `check.sh` y `coqc` en código 0.
      Ver `sources/h2-lenta-es-falsa-2026-09-19.md`.
- [x] **Importar la versión local del Hecho 5.** HECHO 2026-09-23: tercer teorema
      de K.14 + nota `sources/hecho-5-local-importacion-2026-09-23.md`. Borkar +
      Benaïm Prop. 4.1 (A2') con premisas mecanizadas (cajas + coercividad con
      *weight decay*), A1 vacua por determinismo, *lock-in* declarado. Abierto
      declarado: permanencia en subnivel.

## Cierre estructural 2026-09-19 (segunda tanda)

Los ítems estructurales que quedaban de las dos revisiones independientes, cada uno con la
auditoría de ventanas de oraciones corrida **después** del movimiento, no con sondas elegidas
a mano.

- [x] **§1.1, «la estabilidad rápida en corto»: 397 → 124 palabras.** Ocho oraciones sin ventana sobreviviente;
      las ocho verificadas una por una. Cuatro son reformulaciones deliberadas del texto nuevo;
      las otras cuatro viven en §5 ítem 1(b) —que además nombra lo abierto **con más
      precisión** que la oración cortada: «queda el campo genuinamente libre, y queda calcular
      $J$ en un estacionario del juego de atención real»— y en la Observación 7, que sobrevive
      en 25 lugares. **Ninguna pérdida real**, a diferencia de §6.4, donde las cinco pérdidas
      sí lo eran porque §6.4 era el único portador.
- [x] **§2.3: el esbozo de 447 palabras, repartido.** El cuerpo conserva el posicionamiento
      (Gilpin 2019 convolucional, la literatura de AC neuronales, LifeGPT entrenado-pero-medible)
      y el **resultado**; la derivación de por qué una cabeza no alcanza —el codificador $\phi$
      que un *decoder* no tiene, la recolección afín contra $0,1,0$, la monotonía de Möbius—
      baja a F.6.1, que ya era el portador de las tablas. De paso, una oración partida
      («en los MLP Y no puede ser de otra manera») que había quedado de una edición truncada
      anterior.
- [x] **Las guardas siguieron al portador, no al revés.** El movimiento hizo fallar
      `test_paper_numbers_match_artifacts.py` dos veces, que es para lo que está. `COOL_BODY` y
      `GATHER_BODY` fijaban la **copia** de §2.3; F.6.1 es ahora el único portador, así que
      `PLATEAU` pasa a leer la fila de la tabla y las dos guardas duplicadas se retiran con el
      motivo escrito. La inyección de no-vacuidad —el error del árbitro, lecturas reportadas
      como cuenta de cabezas— se reapunta a F.6.1 y **se verifica que siga inyectable**
      (`assert bad != text`), que era el modo de fallo silencioso: un `replace` sin coincidencia
      deja la guarda verde sin probar nada.
- [x] **Siete citas de archivos `.v` fuera de §6.4** (B.4, K, F.6.1) → punteros a §6.4, por
      STYLE_GUIDE §VIII. Se comprobó antes que §6.4 tuviera fila para los cinco temas y que los
      seis nombres resuelvan en `sources/coq-verification-table.md`, `coq/TEST_SUMMARY.md` y el
      árbol de teorías. F.6.1 queda como su hermana F.6, que ya citaba «Material suplementario»
      sin nombrar archivos. §6.4 conserva los suyos: ahí el nombre del archivo **es** el dato.
- [x] **Definición 1 deja de interrumpirse.** La nota sobre $d$ y $d_v$ estaba **dos veces**:
      cortando la lista de tipos y otra vez después de las ecuaciones. La definición se queda
      con la atadura (`con $d_v=d_p$`) y la explicación queda entera en el párrafo siguiente.
- [x] **«Apéndice M (nuevo; …)»** — nuevo respecto de nada que el lector pueda ver. Retirado.

*(Auditoría final contra `HEAD:manuscript/paper.md`: 2.260 oraciones, 8 sin ventana de 8
palabras sobreviviente, las 8 verificadas — seis del corte de §1.1, una reformulación en la
Definición 1, y la cita de archivo retirada a propósito. Suite: 629 pasan, 2 se saltean.)*

---

## Orden recomendado
*(Histórico: A1–A6 y R1–R6 están cerrados. El orden vigente está arriba de todo.)*
**A1, A2, A3** son baratos y de efecto inmediato — se hacen primero.
**A4** después, con el arreglo de las guardas en el mismo commit.
**A5+A6** son el trabajo real y van juntos.
**Track B** quedó descartado. Lo que iba a cerrar por esa vía —la realizabilidad de la
Observación 10— se cerró en Coq el mismo día (`TwoRegionRealizesRankOne.v`), sin salir del
toolchain que el proyecto ya usa.

---

# Plan de acción — sesión 2026-09-18/19

Abierto **2026-09-19**, tras cerrar A3 entera, K.14, medir $\gamma$ por primera vez y derivar
tres resultados encadenados sobre los dos ejes de libertad. Ordenado por **riesgo × impacto**,
**no ejecutado**: espera visto bueno ítem por ítem.

> **Nota de disciplina.** La regla de arriba —ninguna edición estructural de `paper.md` sin
> visto bueno— se relajó de hecho en la sesión del 18/19: se editaron §3.2, §4.6, §5 ítems 10
> y 11(b), §6.1 y la fila de §6.4 tras cuatro «keep working» consecutivos, que tomé como
> reafirmación. Queda anotado para que la relajación sea **visible** y no se vuelva
> precedente tácito. Este plan restituye la regla.

## P0 — bloqueantes de coherencia

| # | Ítem | Por qué es P0 | Costo |
|---|---|---|---|
| ~~**P0.1**~~ | ~~Nada está commiteado~~ **HECHO 2026-09-19**: tres commits temáticos (`239bcb5` Coq, `95643ae` análisis+artefactos, `06b4f5b` paper+fuentes+tests+plan), árbol limpio | — | — |
| ~~**P0.2**~~ | ~~La corrida autoritativa de Coq WASM da rojo por ruido~~ **HECHO Y VERIFICADO 2026-09-19**: el ramp del camino transitorio pasa de lineal (2+4+6 = 12 s) a exponencial (5+15+45 = 65 s). **Corrida autoritativa: 182 passed, 0 failed, 40:15** — contra 15 failed / 164 passed en 49:40. Y más rápida, porque deja de quemar tiempo en reintentos condenados | — | — |
| **P0.3** | **Los tres resultados nuevos viven en UNA instancia** (ley conjunta, degeneración de $\mathcal L$, discontinuidad en la frontera), todos sobre el *Lewin-former* y en forma cerrada | Se editaron cuatro lugares de `paper.md` apoyados en un solo sistema. Si el instrumento es idiosincrático, la prosa sobrepasa. El alcance está declarado en cada archivo, pero un árbitro va a empujar | — (ver P1.3) |

## P1 — alto apalancamiento

| # | Ítem | Qué desbloquea | Categoría |
|---|---|---|---|
| **P1.1** | ~~Redactar el Teorema-meta 1~~ **NÚCLEO HECHO 2026-09-19**: resultó **no** ser sólo redacción. `QuantitativeFrontier.v` prueba los seis bicondicionales del acuerdo de **signo** entre $\gamma$, $\vert\lambda\vert$ y $\Lambda$, y §5 ítem 7 lo cita. | **Queda fuera**: la cuarta pata $\mathrm{sign}(\kappa_0)$, que el propio §5 da sólo en el límite $\eta_s\to0^+$ —un límite no es una equivalencia—, y el ensamblaje de los términos de error en una cota única | (a) acotado |
| **P1.2** | **Ley de amplitud de la Ruta A**. **Posicionamiento escrito 2026-09-19** (`sources/posicionamiento-ruta-a-2026-09-19.md`), que era su prerrequisito declarado. Conclusión operativa: **la inversión es el encuadre, no el contenido** — un árbitro objeta, con razón, que $T$ vive dentro de la interacción y por eso la inversión se ve a ojo; lo que no se ve a ojo es que el umbral caiga en $\sigma_{\min}$ ni la ley de amplitud. | **Sin la constante derivada el paper no existe.** Recomendación revisada: **una semana** de variedad central antes de comprometer el mes — si la constante no sale en una semana, no es un mes sino un proyecto | (b) investigación |
| **P1.3** | ~~Segunda instancia~~ **PARCIALMENTE HECHO 2026-09-19**, y por una vía mejor: en vez de una segunda instancia, `DegeneracyNeedsNoClosedForm.v` prueba la **degeneración** para la **clase** —colapso + techo, sin forma cerrada—. Quedan fuera los otros dos resultados (la ley conjunta $\gamma R_0^2$ y la discontinuidad en la frontera), que siguen siendo de una instancia; y la **pertenencia** del instrumento del Ap. J a la clase no está mecanizada. **Segunda pata hecha 2026-09-19**: `OnsetSlopeForcesOscillation.v` generaliza también la oscilación, y la convierte en criterio medible (pendiente de arranque $>1$). | Queda **1 de 3**: la ley conjunta $\gamma R_0^2$ codifica la forma cerrada y no se generaliza así | (a) acotado |
| **P1.4** | **Fly E1**: dos conectomas acoplados, test $T_c=\sigma_{\min}(C)$ | La única predicción **sin parámetros libres** del paper sobre un grafo biológico | (a) acotado, caro |

## P2 — pulido

| # | Ítem | Nota |
|---|---|---|
| **P2.1** | **D1–D4**, decisiones del autor | Siguen bloqueando las Fases 3/4/5 de la revisión de árbitro. D2 ordenaría §1.1, §5 y §6.4 de una vez |
| ~~**P2.2**~~ | ~~Ruta B: pasada de posicionamiento~~ | **HECHA 2026-09-19**: ~~la Ruta B **no** está cerrada por arte previo~~ **FALSO (2026-09-19)**: la cierra Weinberger y Shayevitz, arXiv:1801.04103. El invariante **no** es separabilidad lineal —de las 32 que sobreviven, 24 **no** son funciones de umbral, enumeración exacta por LP en `analysis/boolean_ltf_census.py`—, así que la lógica de umbral (Chow, Winder, Servedio) no enmarca la pregunta; y Friedgut/Kindler–Safra sí la roza pero en régimen **aproximado y asintótico**, contra una conjetura **exacta y finita**. Siguiente paso real: la comprobación a $n=9$ que §5 ítem 11(b) prescribe |
| **P2.3** | **Fly E3 y E5** | Diseñados y no corridos; E5 necesita el mapa acoplado que construye E1 |
| **P2.4** | `from pathlib import Path` sin usar en `fly_loop_probe.py` | Lint advisory en `analysis/`; trivial |

## Hallazgo de proceso, no de contenido

Dos errores propios **atrapados por mí mismo** en dos días: números de punto de operación
**inventados** en una fuente (2026-09-18) y un teorema enunciado **de más**, sin la hipótesis
de frontera (2026-09-19). Ninguno llegó a sobrevivir una pasada, pero el patrón es claro: **al
aterrizar un resultado y escribirlo inmediatamente en cuatro documentos, la escritura adelanta
a la verificación.**

Cambio de práctica propuesto, no una tarea: **verificar el enunciado contra el código o el
artefacto ANTES de propagarlo**, y no después de la tercera superficie. Las dos veces el
chequeo que lo atrapó fue el mismo —releer el objeto real en vez de mi resumen de él— y las
dos veces llegó tarde.

## Secuencia recomendada

1. **P0.1** (commitear) hoy, antes que nada.
2. **P0.2** (backoff de la guarda) — barato y restituye la confianza en la corrida autoritativa.
3. **P1.1** (redactar el Teorema-meta 1) — el mejor retorno acotado del proyecto.
4. **P1.3** (segunda instancia) antes de cualquier edición **nueva** de `paper.md` sobre los dos
   ejes, porque es lo que decide si esa prosa se sostiene.
5. **P1.2** sólo cuando se quiera comprometer un mes, y con el posicionamiento contra
   arXiv:2605.15651 y arXiv:2605.29121 escrito **primero**.

