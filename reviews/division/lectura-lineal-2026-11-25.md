# La lectura lineal del proyecto (2026-11-25/26)

El autor: «fix them all from root cause, double check before edit, and persist the learning to prevent
it to happen again, use skills. read the whole project linearly».

**Cobertura.** Quince lectores leyeron en orden, uno después del otro:
- el paper entero, en once tramos;
- los nueve volúmenes, en dos;
- `README.md` y la guía de lectura;
- `NUCLEO.md`, buscando sólo contradicciones con el paper.

Cada lector empezó por un libro mayor compartido (`lectura-lineal-2026-11-25/libro.md`), con cada
resultado y todas sus hipótesis. Así se compararon las reformulaciones con su enunciado, no con la
memoria. Los `.v` y los artefactos se abrieron para verificar cada afirmación sobre ellos. El brief es
`README.md` de ese directorio y el procedimiento de aplicación es `APLICAR.md`.

## Lo que encontró

Unos 13 hallazgos altos, unos 100 medios y unos 250 bajos. Los aplicadores verificaron cada uno contra el
texto antes de editar y registraron 349 aplicados, 8 rechazados con su razón y 11 diferidos
(`APLICADO-*.md`).

El primero fue mío, del mismo día. El resumen decía «en todo juego monótono, $\gamma(1-|\lambda|)\le\eta$».
Es falso: con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ el producto asintótico pasa de $\eta$. El `.v`
tomaba $\rho=1-\eta\mu$ como hipótesis, y su cabecera lo llamaba «el multiplicador del modo más lento».

Lo que vale está en `OneStepContractionTiesTheFreedoms.v`:
- toda contracción de un paso cumple $c\ge1-\eta m_G$ y $\gamma(1-c)\le\eta$, para todo paso;
- el lazo asintótico vale cuando la rotación anula un modo lento;
- los dos contraejemplos están dentro del archivo.

La Observación 25 se reescribió y tiene ahora prueba a mano (G.13).

Los otros altos repiten un mecanismo. Un teorema se cita más allá de su objeto:
- K.4: «sin rigidez de identidad no hay *small-gain*» vale sólo para la forma separada;
- Observación 6: la no-identificabilidad de $A$ se leía como la del régimen, que pide $G$ de rango $m$;
- K.13: «con potencial el retardo sólo enlentece» es falso si un jugador retarda su propia lectura;
- Apéndice L: «el bivector nunca perjudica a $m=2$» vale para la ecuación lenta, no para el juego iterado;
- volumen 5 y `NUCLEO.md` repetían la Observación 6 estirada.

## Las clases, y su guarda

| Clase | Instancias | Guarda o persistencia |
|---|---|---|
| una premisa `x = expr` del `.v` define el objeto de la afirmación | Observación 25 | `obs25_asymptotic` en `test_paper_restated_facts.py`, sobre el paper, la serie y las puertas; skill `attack-coq-gap` §2q |
| un resultado de la ecuación lenta leído como del juego iterado | L, K.12, K.14, N.1(c), volúmenes 4–6 | los enunciados dicen ahora «ecuación lenta»; memoria `a-hypothesis-can-define-the-claim` |
| un resumen o un «Lo que cambia» suelta una hipótesis | §1–§7, los nueve volúmenes, la guía | el libro mayor; las hipótesis restituidas |
| una fila ⊢ más ancha que su `.v` | 8 filas del Apéndice O | 3 cerradas en Coq; 5 en ◐ con el eslabón nombrado (plan, ítems 59–63) |
| una cifra citada sin artefacto | censo de la regla nula, protocolo de K.11 | `test_null_rule_census.py` (con segunda semilla), `test_k11_protocol.py::test_the_paper_quotes_the_artifact` |
| una tabla de símbolos fuera de la guarda | `NUCLEO.md` («Observación 5ter», «Prop. 7») | `doc_refs.live_part` lee la tabla; `test_the_symbol_table_is_read_as_live` |
| un nombre con varios objetos | «Reina Roja» (5+), «lineal» (5), «norma» (2) | declarados donde aparecen y en el Apéndice A; la guía trae las filas |

## Coq de esta pasada

| Archivo | Qué prueba |
|---|---|
| `OneStepContractionTiesTheFreedoms.v` (nuevo) | el lazo de un paso, el asintótico con la rotación quieta en un modo lento, y dos contraejemplos (17 `Qed`) |
| `DelaySignAxis.v` | `own_delay_destabilizes`: con $x'=x-a\,x_{-1}$ y $1<a<2$ la forma $x^2-xy+ay^2$ crece por $a$ en cada paso |
| `ValueChannelCriterion.v` | el enrutamiento decae como $K/T$, no $K/T^2$, porque `opnorm2_le` acota el cuadrado |
| `Lema2EquilibriumSensitivity.v` (nativo) | `obs6_sigma_surjective`, `obs6_any_rotation`: con $G$ de rango $m$, toda $\Sigma$ se alcanza |
| `Definicion9RedQueenGeneralDim.v` (nativo) | `converse_fails_m4`: el contraejemplo $m=4$ del Corolario 3 |
| `Proposicion16GramSelfDominance.v` | `proposicion1_no_fixed_temperature`: la cláusula de $T_0$ fija de la Proposición 1 |

Cuatro cabeceras dejaron de nombrar al paper, y `COQ_NAMING_PAPER_CEILING` bajó de 221 a 219.

## Lo que queda

- Cinco eslabones que se pueden mecanizar, todos con su fila en ◐ (plan, ítems 59–63):
  - Proposición 1, las trayectorias en el límite;
  - Proposición 11(ii), el paso de $\sigma_{\min}$;
  - Observación 10, $W_q,W_k$ rectangulares;
  - Observación 12, la composición de Kantorovich;
  - Proposición 23(vi), componer `Hqs` con la existencia nativa.
- La cola geométrica de K.14 fuera del equilibrio, y sus coordenadas $P^{1/2}$ (ítem 64).
- Identificadores reales para las referencias de Hautus y de Page.
- `delay_sign_axis_sweep.py` y su JSON siguen sin seguimiento en git.
- Renombrar letras en todo el paper quedó fuera, por STYLE_GUIDE §XIII: cada dueño de más se declara
  donde aparece.

El PDF del sitio quedó viejo; se reconstruye con `analysis/build_all.sh`, a pedido del autor.

## Segunda vuelta (2026-11-26)

El autor repitió el pedido. Lo abierto era Coq, y se atacó con `attack-coq-gap`, un archivo por eslabón:

| Eslabón | Archivo | Resultado |
|---|---|---|
| Proposición 1, trayectorias en el límite | `Proposicion1TrajectoryLimit.v` (30 `Qed`) | ⊢, y una hipótesis que el enunciado no tenía: la codificación de tableros reales debe ser continua; sin ella la cláusula es falsa (contraejemplo en el archivo) |
| Proposición 11(ii), el paso de $\sigma_{\min}$ | `Proposicion11SigmaBound.v` (14) | `HSig_opnorm` deja de ser hipótesis; sigue ∅ el teorema espectral para $D_xF$ normal |
| Observación 10, rectangular | `Observacion10Rectangular.v`, nativo (14) | ⊢: no hacía falta la descomposición en valores singulares, basta una inversa a un lado |
| Observación 12, Kantorovich | `Observacion12KantorovichSandwich.v` (16) | ⊢, con la cota de norma que faltaba (el lema citado acotaba el cuadrado) |
| K.14, cola geométrica y $P^{1/2}$ | `ConstantStepTrackingSharp.v` (27) | ⊢ la cota fina en toda norma; queda ∅ la existencia de $P\succ0$ en la rama del ciclo |
| Proposición 23(vi) | — | no se atacó: compone un archivo WASM con uno nativo |

Una lectura lineal de lo que escribió la primera vuelta (`16-verificacion.md`) encontró 9 errores en
unas 4.150 palabras nuevas. Uno estaba dentro de la Observación 25 reescrita: el contraejemplo pide
$0<\eta\le1$. La lectura se volvió paso obligatorio de `APLICAR.md` y del skill `deep-review-pass`.
Aplicación: `APLICADO-16.md`. La guarda de nombres de Coq dejó de contar la numeración de otros papers
(«Corolario 3.9»), y su techo bajó a 217.

## Tercera vuelta (2026-11-26)

Se cerraron los tres eslabones que quedaban, y el Apéndice O pasó de 63 ⊢ / 12 ◐ a 66 ⊢ / 9 ◐. Los nueve ◐
son anteriores a esta pasada.

| Eslabón | Archivo | Qué cerró |
|---|---|---|
| Proposición 11, el paso espectral | `NormalSigmaMinSpectral.v`, nativo (44 `Qed`) | $\sigma_{\min}(I-D)\ge1-\rho(D)$ para $D$ normal; la normalidad hace falta (contraejemplo en el archivo); la costura con la cadena WASM la guarda `tests/test_normal_sigma_min_seam.py` |
| Proposición 23(vi), descargar `Hqs` | `Proposicion23viExistence.v` (31) | existencia del equilibrio dentro del bloque WASM, sin compacidad; no hizo falta portar nada |
| K.14 en el juego plano | `CycleBranchLyapunovTracking.v` (49) | $P$ y su factor de Cholesky en forma cerrada; en la rama del ciclo la norma euclídea no contrae |

Mecanizar K.14 encontró una hipótesis más fuerte que la necesaria: `Hball` pedía la bola rápida en **todo**
paso, y se usa sólo hasta el horizonte. En la rama del ciclo eso podía volver vacío el teorema. Se
debilitó en los tres archivos, y los teoremas quedaron más fuertes con los mismos nombres.

Doce teorías registradas, tres artefactos y dos pruebas que la suite lee no estaban en git, así que un
clon limpio no compilaba. Se dejaron en el área de preparación, sin commit. La guarda nueva es
`test_every_registered_theory_is_tracked_by_git`, y el paso de registro del skill `attack-coq-gap` pide
ahora `git add`.

Las lecturas de verificación de cada vuelta encontraron cada vez menos:
- primera vuelta (`16-verificacion.md`): 9 errores en unas 4.150 palabras;
- segunda (`17-verificacion-2.md`): 16 problemas, ninguno falso en la matemática;
- tercera (`18-verificacion-3.md`): 13, sin altos.

Todos se aplicaron (`APLICADO-16` … `APLICADO-18`). La tercera aplicación la releyó la sesión principal
pasaje por pasaje.
