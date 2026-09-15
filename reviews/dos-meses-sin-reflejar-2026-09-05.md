# Dos meses de trabajo contra el paper: qué falta y qué está mal representado (2026-09-05)

**Encargo**: buscar todo el trabajo y los hallazgos de los últimos dos meses que **no** estén
reflejados en `manuscript/paper.md`, o que estén **mal representados**.

**Método**: 252 commits desde 2026-07-05; ~135 archivos Coq nuevos; 45 documentos en
`sources/` del último mes. En vez de auditar archivo por archivo (el repo entero es de los
últimos dos meses, así que "nuevo" no discrimina), el filtro fue: (1) los marcadores de estado
que los propios documentos llevan («no aplicado», «pendiente de autorización», «no integrado»),
y (2) verificación concepto por concepto contra el texto vivo del paper — **no** por nombre de
archivo, que es lo que produce falsos positivos.

**Resultado en una línea**: el paper está **mucho más al día de lo que un grep sugiere**. Hay
**un** hallazgo grande de omisión, **dos** entradas obsoletas, **dos** candidatos de
integración que esperan autorización, **un** enlace de 3er orden nunca enunciado, y **un**
fallo de infraestructura que hacía que la suite de tests no corriera.

---

## P0 — la única mala representación real: un compromiso de modelado sin declarar

**El planteo escalar confunde desplazamiento con costo, y el paper no lo dice.**

Con $\dot s = u - v$, el mismo número $v$ es las dos cosas: cuánto se **desplaza** el jugador y
cuánto **paga** por hacerlo. En el caso escalar son indistinguibles. Se separan **exactamente**
cuando un jugador es multi-región — que es el caso que el arco de contención del 2026-09-04
forzó a la superficie:

- si $v$ es **desplazamiento**, mover $R$ regiones a la vez es un solo paso;
- si $v$ es lo que se **paga** (lectura $L^1$), mover $R$ regiones cuesta $R$ veces más y **la
  asimetría desaparece**.

La **Proposición 5** vectoriza $\gamma$ a un Jacobiano $\Gamma:=D\vec u(\vec v)$ **sin declarar
norma sobre $\vec v$** (verificado en el enunciado, línea 1537). Luego la lectura escalar de
$\mathcal L = 1-\gamma$ como *«progreso neto por unidad de esfuerzo»* **no se transfiere** al
caso vectorial sin elegir una, y el paper nunca elige.

Cita literal del registro del proyecto (`TODOS.md`, persistido en `NUCLEO.md` §15 (4septies)):

> **No es un descuido de este arco: es una conflación heredada del planteo escalar, que este
> arco es el primero en forzar a la superficie.** […] hoy una conveniencia técnica (el máximo,
> adoptado porque el *small-gain* es natural ahí) está cargando un compromiso de modelado que
> nunca se pidió justificar.

**Qué cuelga de la decisión**: el eje de **magnitud** entero (techos, `contained_is_the_min`,
la fracción $(R-1)/(R+1)$, el punto (3) de `NUCLEO.md` §15).
**Qué NO cuelga**: el eje de **signo** entero — sale de monotonía sola, sin norma ninguna.

**Estado**: la acción recomendada por el propio registro —**declararlo donde el paper introduce
esa coordenada**— **no se hizo**. Es del autor, no derivable: hay que decidir qué cuenta la
coordenada escalar del entorno. Es el único punto de este informe donde el paper afirma menos
—o menos precisamente— de lo que el trabajo reciente exige.

---

## P1 — entradas obsoletas (información perdida, en el sentido del paso 1 del skill)

### P1.1 — `covarianza-fourier-claves-cubo-2026-09-03.md` §6 dice «Integración propuesta» y ya está integrado

El documento propone *«una Observación nueva en Apéndice K.13 —número al final de la secuencia,
sin renumerar nada»*. **Ya existe**: es la **Observación 16** (línea 3641, «la covarianza, en
forma cerrada, sobre las claves de cubo»), con su corolario de Chow y su alcance. La línea de
estado nunca se actualizó. Cualquiera que lea el doc creerá que hay trabajo pendiente que no lo
hay.

### P1.2 — `corolario6-general-n-2026-09-02.md` dice «No aplicado todavía» y el paper ya es general

El doc pide ampliar el enunciado del Corolario 6 de $n=3$ a un vecindario de $n$ bits. El
**Corolario 6 del paper ya está escrito para $n$ general**: *«Sea
$\varphi(x_1,\dots,x_n)=s_i(x_i)\cdot g(x_{[n]\setminus i})$ […] alguna función $g$ de las
otras $n-1$»* (línea 4889). Y §5 ítem 11(a) ya dice que las demostraciones **no usan $n=3$ en
ningún paso** y que lo que falta es la **mecanización** (laguna de Fourier-Walsh finito). El
estado del doc es obsoleto respecto del texto vivo.

---

## P1 — candidatos de integración que esperan autorización

### P1.3 — La medida producto sobre claves de cubo (`medida-producto-claves-cubo-2026-09-03.md`)

Autodeclarado *«Fuerte candidato, pero **no aplicado, pendiente de autorización**»*. Es corto,
exacto, y toca resultados que **ya están** en el paper:

- Con $C_j=s(j)/\sqrt n$ (las claves del puente AC↔atención, Proposición 1/F.6) y consulta
  $N$ **cualquiera**, los pesos softmax **factorizan**: $w(N)=\prod_l P(s_l=\pm1)$ con
  $\mathbb E[s_l]=\tanh(N_l/(T\sqrt n))$ — el softmax es un producto de monedas independientes.
- **Explica la Proposición 21(i) en una línea**: la factorización por coordenada del kernel
  **es** la independencia de coordenadas bajo la medida producto.
- **Explica por qué los vértices son especiales**: ahí todos los $|N_l|$ coinciden, la diagonal
  se vuelve escalar y aparecen las equivalencias limpias.
- Con transporte **diagonal** el sistema **se desacopla**: la capa rápida son $n$ copias
  independientes del sistema de la **Observación 7** — la fórmula de la Observación 7
  ($b(p)=\frac{V_++V_-}2+\frac{V_+-V_-}2\tanh(p/T)$, $R=2$) generalizada a $R=2^n$.

Destino propuesto por el propio doc: **Apéndice F.6 o L.4**. Mecanizado parcialmente **después**
de escribirse el doc: `ProductMeasureCubeKeysN2.v` (instancia $n=2$, 5 resultados).

**Lo que NO debe entrar todavía**, y el doc lo dice: la **herencia de la inestabilidad** de la
Observación 7 al caso diagonal está *«argumentada y verificada numéricamente en el Jacobiano, no
demostrada»*.

### P1.4 — El arco del techo del acuerdo (2026-09-04) — el cuerpo de trabajo más grande fuera del paper

`NUCLEO.md` §15 lo registra como impacto **sobre el núcleo**, no como maquinaria lateral:

> **Las dos libertades pasan a tener una restricción CONJUNTA.** Hasta acá `1−γ` (meta) y `|λ|`
> (continuación) eran cantidades **de un agente**. El *techo del acuerdo* es la primera cantidad
> **de un par** […] Y no es un promedio: es un **mínimo** (`joint_ceiling_is_min`).

Y el techo **se factoriza en los primitivos del propio núcleo como identidad, no como analogía**
($\text{techo} = |\bar e|\,(1-|1-\lambda'|)/\eta$, con el factor del medio **igual** al hueco
espectral del bloque de auto-destilación, `CeilingSpectralGap.v`).

Cero menciones en `paper.md`. Es decisión permanente del usuario mantenerlo fuera, y el eje de
magnitud además **depende del P0 de arriba**. Se registra acá para que la decisión sea
consciente y no por olvido: es el hallazgo más grande de los dos meses que el paper no refleja.

---

## P2 — un enlace de 3er orden que nadie enunció

**Nivel de Fourier ↔ influencia total ↔ *damage spreading*.**

`nivel-fourier-es-influencia-damage-spreading-2026-09-03.md` cruza dos cosas que el paper tiene
por separado y nunca conecta:

- §5 ítem 11(b), *Prescripción*: «decidir si el invariante numérico que separa las dos familias
  —el nivel de Fourier promedio— es **la influencia total de la regla**». Es la **única**
  aparición de «influencia total» en todo el paper (verificado: 1 ocurrencia).
- *Damage spreading* aparece en §5 ítem 1 y en la Figura 2 como **la ruta discreta nativa** del
  proyecto para la estabilidad de una regla fija.

El doc observa que la influencia total **es exactamente** la tasa de *damage spreading* — o sea
que la prescripción abierta de 11(b) y la ruta discreta ya citada en 11 son **el mismo objeto**.
Está etiquetado *«candidato a mecanismo, NO demostración»*, así que su lugar es **afinar la
prescripción de §5 ítem 11(b)**, no un resultado nuevo.

---

## Verificado y correctamente retenido — no son hallazgos

Un informe que sólo acusa no sirve. Esto parecía faltar y no falta:

1. **El cuarto aviso de (H1) (K.4) está al día.** Incluye `CoupledSmallGain.v` con su
   desigualdad *small-gain* explícita, las piezas de unicidad y radio espectral sobre el mapa
   **acoplado**, la imposibilidad de descongelar las copias EMA en norma del máximo **y** en la
   variante ponderada, y el bloque de auto-destilación estocástico con dirección de consenso
   neutra. Todo el arco EMA/canal-de-valor del 2026-09-03 está reflejado, en el cuerpo y en la
   fila de la Definición 7 de §6.4.
2. **La Observación 7 ya tiene las dos mitades** del criterio de signo —existencia
   $|V_++V_-|<|V_+-V_-|$, dirección $V_+<V_-$, y $\eta$ bajo umbral—, no sólo la mitad negativa.
   `AttentionStabilityExactCriterionN2.v` (caso B) no añade nada que la prosa no diga.
3. **El cono simétrico negativo está bien retenido.** Su titular («la rama saciada es un rayo de
   un cono de dimensión $n(n+1)/2$») fue **corregido en alcance una hora después** por el propio
   proyecto: $\mathrm{Cov}=\sigma M$ vale en los **vértices** del cubo, y $p$ **no** vive en los
   vértices, así que «$M$ simétrica $\iff$ sin rotación» **deja de valer** para la dinámica real
   (medido: $\max|A|\approx3\times10^{-2}$ en consultas aleatorias contra $10^{-17}$ en
   vértices). Mantenerlo fuera del paper fue la decisión correcta.
4. **Las biyecciones $(V,N,C)\to$ QKV están cerradas**: de sus cinco hallazgos sobre el paper,
   tres se aplicaron (Definición 1 con $d_v$ independiente de $d$; el párrafo tras la
   Proposición 1 sobre que el puente no distingue necesidad de condición; la atadura de la rama
   saciada en §K) y dos se declinaron con razón escrita.
5. **La cadena de contracción tanh** (`TanhBoundGlobalContraction`, `FixedPointUniquenessOrbit`,
   `UniformDecreaseRate`, `TransportSignDichotomy`) es una coordenada, transporte diagonal,
   entorno congelado — sus propios encabezados dicen **«NO es (H1)»**. Son lemas de apoyo, no
   contenido de paper.

---

## Infraestructura: la suite de tests no corría (encontrado auditando, arreglado)

`pytest tests/` **abortaba en la fase de colección** por un `import torch` sin guardar en
`tests/test_lewin_former.py` (torch no está en el venv). Consecuencia: **ningún** test del
proyecto se ejecutaba con la invocación normal — incluidos los dos guardas que este informe
usa como evidencia: `test_coq_table_drift.py` y el detector de mezcla de familias de pesos
(`test_weight_family_mixing.py`, 127 tests, la guarda que `inventario-de-pesos-2026-09-04.md`
introdujo justamente para que el error de mezclar «pesos» no volviera).

Arreglado con `pytest.importorskip("torch")`. Verificado después, archivo por archivo:

| archivo | resultado |
|---|---|
| `test_weight_family_mixing.py` | 137 pasan |
| `test_lab_html.py` | 167 pasan |
| `test_lab_js_logic.py` | 47 pasan |
| `test_build_web.py` | 26 pasan |
| `test_nav.py` | 22 pasan |
| `test_lab_bdd.py` | 14 pasan (20 s) |
| `test_result_registry.py` | 14 pasan |
| `test_build_orchestrator.py` | 9 pasan |
| `test_build_pdf.py` | 5 pasan |
| `test_lab_theme.py` | 6 pasan |
| `test_coq_table_drift.py` | 3 pasan |
| `test_lewin_former.py` | 1 salteado (sin `torch`) |
| `test_coq_check.py` | **no medido** — ver abajo |

O sea: la afirmación «barrido del corpus: 0 violaciones» del inventario de pesos **se
sostiene**, y ahora además se ejecuta.

**Precisión sobre `test_coq_check.py`, para no dejar una impresión falsa**: no está roto ni
cuelga. Está **parametrizado sobre los 136 archivos de `coq/theories/`** y corre `check.sh`
(WASM) sobre cada uno; a ~1 minuto por archivo son **más de dos horas**. Un intento de correr
la suite completa en esta sesión se mató a los 900 s (código 143) sin llegar a terminarlo, así
que **no hay un resultado verde de la suite entera en este informe** — sólo de los doce
archivos de la tabla. Es, además, el único detector de regresión de pruebas que tiene el
proyecto, y hasta el arreglo de arriba **no corría nunca** bajo `pytest tests/`, porque la
colección moría antes de llegar a él.

---

## Plan sugerido, por riesgo e impacto

| | Acción | Riesgo si no se hace |
|---|---|---|
| **P0** | Decidir qué cuenta la coordenada escalar del entorno (desplazamiento o costo) y **declararlo** donde el paper la introduce; declarar la norma en la Proposición 5 | El paper carga un compromiso de modelado tácito; todo el eje de magnitud del arco reciente queda sin fundamento declarado. **Requiere decisión del autor** |
| **P1.1/P1.2** | Actualizar las dos líneas de estado obsoletas en `sources/` | Trabajo ya hecho se vuelve a hacer |
| **P1.3** | Integrar la medida producto en F.6 o L.4 (sin la herencia de inestabilidad) | Se pierde una explicación de una línea de la Proposición 21(i) y el puente a la Observación 7 |
| **P2** | Afinar la prescripción de §5 ítem 11(b) con el enlace a *damage spreading* | Dos piezas del propio paper siguen sin hablarse |
| **P1.4** | Nada — decisión del usuario, y depende de P0 | — |

Nada de esto se aplicó. P0, P1.3 y P2 tocan `manuscript/paper.md` y esperan aprobación
explícita, por la regla permanente del proyecto.
