# Aplicado — tramos 14 (README y guía) y 15 (NUCLEO), 2026-11-25/26

Cada hallazgo se verificó contra el paper actual (Observación 25 reescrita, Definición 5, Proposiciones
8, 9, 16, 24, 25, Observación 7, Apéndice A, K.14, O) o contra el `.v` antes de editar. Archivos tocados:
`README.md`, `manuscript/GUIA_DE_LECTURA.md`, `NUCLEO.md`. Etiquetas y definiciones re-sincronizadas con
`analysis/doc_refs.py`; `analysis/volume_refs.py --check` al día.

## Tramo 14 — la puerta

| Hallazgo | Decisión | Razón |
|---|---|---|
| A1 (alta) guía, fila λ con el veredicto opuesto | aplicado | Def. 5: con $\lvert\lambda\rvert<1$ se disuelve. Fila nueva: el factor del caso ideal, y $\rho$ de la Prop. 4 (por id) alrededor de una identidad. |
| A2 guía, `Print Assumptions` «lista todo lo que supone» | aplicado | Lista axiomas, no premisas; texto nuevo pide `Check` y las `Hypothesis` de la sección. |
| A3 README, continuación con el umbral de la perturbación | aplicado | Texto del lector: el destino del estado, y el radio espectral sólo alrededor de una identidad. |
| A4 README, volumen 4 «tres destinos» | aplicado | «en el límite de correcciones chicas»: los tres destinos son de la ecuación lenta. |
| A5 guía, «giro»: «sin llegar» | aplicado | Una espiral puede llegar; «no llegan» sólo en la Reina Roja rotacional (Def. 9, por id). |
| A6 guía, convención de $\mathcal F$ | aplicado | Apéndice A, fila $\varphi$: $\varphi=-\mathcal F$ allí, $\varphi=-\mathcal F/T$ con la del Apéndice C. La guía dice las dos. Unificar $\mathcal F$ en el paper: **pendiente, con firma del autor**. |
| A7 README, «parte no demostrada» de la Prop. 25 | aplicado | Fila de O: ◐, falta mecanización, no prueba. |
| A8 guía, camino principal sin §7 | aplicado | §7 tiene id (0034c80c); se agregó «→ §7, la conclusión», y §6 como opcional. |
| A9 guía, «Reina Roja» y «norma» con dos objetos | aplicado | Conteos verificados: Reina Roja 7 usos en vol. 1, 8 en vol. 5; norma 11 en vol. 3. Tres filas nuevas, §4.6 y §2.2 por id. |
| A10 guía, Apéndice N como lista completa de lo abierto | diferido | La raíz está en N (tramo 11, otro aplicador). La frase queda; si N no se completa, la sesión principal decide. |
| C1 README 73–74 contra la caja de la tesis | aplicado | Texto del lector. La caja no se toca (fuente de `serie.html`, elegida en la estrategia §9). La sospecha sobre la dependencia de unidades de $A$ queda para el comité. |
| C2 README «el problema abierto que motivó el marco» | aplicado en el README | «El problema abierto central». El título de §5.1 del paper: **pendiente, con firma del autor**. |
| C3 guía, rangos de volúmenes | aplicado | Conteos: «lectura» 0 en vol. 6, 12/14/2 en 7/8/9; «regla» 2 en vol. 6. Filas: lectura 7–9, regla 4 y 5, regla de autómata 7–9, por id de volumen. |
| C4 guía, «una unidad de esfuerzo» | aplicado | «cuánto más responde … a cada unidad extra». |
| C5 guía, Teorema 1 sin «local» | aplicado | «criterio local, condicional a que los estados se asienten». |
| C6 guía, «de las Definición 4 y 5» | aplicado | $\gamma$ se define en la Def. 3: «de las Definiciones 3 y 5». |
| C7 README, «dos resultados» con tres ítems | aplicado | Los dos de Weinberger–Shayevitz, y la derivada discreta (Obs. 16) como «Además»; «reglas lineales» → «un carácter con signo» (paper, L.4: $\hat\varphi$ concentrado en un $U_0$). |
| G1 README, tabla de artefactos sin la serie | aplicado | Dos filas: `serie.html` + `volumen-*.html`; los PDF de `artifacts/volumenes/` y `artifacts/monografias/` (ignorados por git, verificado). La guarda contra `ls artifacts/web/*.html`: **pendiente** (no se editan pruebas). |
| G2 README, `pandoc`/`typst` con `--html-only` | aplicado | `build_all.sh` sólo los pide sin `--html-only`. |
| G3 texto sobre el texto | aplicado | Cortada «Cada pieza declara su estatus…» del README (su hogar es la guía, «Qué significan ⊢, ◐ y ∅»); la cabecera de la guía queda en una frase. |
| F1 la guía no nombra a Lewin | aplicado | Párrafo con $B=f(P,E)$ y la frase de §7 del paper (lewin, cierre, seguir jugando). |
| F2 el patrón como persona | aplicado | Una frase en el camino de los autómatas (paper §2.3). Extender `tests/test_essence.py` a README y guía: **pendiente para la sesión principal**. |

## Tramo 15 — NUCLEO

La causa que el lector nombró, «la corrección vive en una entrada nueva y la vieja queda», se atacó
corrigiendo cada entrada vieja en su lugar; en las entradas fechadas (§12 en adelante) la corrección
lleva «(corregido 2026-11-25 …)» para que la fecha siga diciendo qué decía.

| Hallazgo | Decisión | Razón |
|---|---|---|
| N1 (alta) 119, Obs. 25 con $\lvert\lambda\rvert_{\text{lenta}}$ | aplicado | Contra la Obs. 25 reescrita: título y frase con $c$ de un paso, asintótico sólo si la rotación anula un modo lento, contraejemplo $\sqrt{13}/2$, y cita por id. Borradas «infinitamente movible» y «Cierra la línea 8». `ρ_lenta` sobrevive en dos `sources/` (`libertad-de-meta-encuentra-a-la-continuacion-2026-09-12.md`, `variedad-neutra-del-instrumento-2026-09-12.md`): **pendiente para la sesión principal** (no son de este tramo). MAPA: sin apariciones. |
| N2 (alta) 118, «potencial + retardo = sólo lentitud» | aplicado | El canal mecanizado es la lectura cruzada; con retardo propio un potencial se desestabiliza. «Reina Roja rotacional» → «signos cruzados opuestos en la capa rápida». |
| N3 (alta) 399, Obs. 6 estirada al régimen | aplicado | No identificable cuando $G$ tiene rango $m$; el régimen, no demostrado. |
| N4 (alta) 949 y 973, persecución como origen de la rotación | aplicado | $bc<0$ necesario, no suficiente; el par de persecución puro tiene det 0 y espectro real. Fila y párrafo, con nota de corrección. |
| N5 103, «Sólo $\lvert\lambda\rvert=1$ es vida» | aplicado | Las dos lecturas, con la Prop. 4 por id. |
| N6 116, Obs. 7 sin rama estable | aplicado | La Obs. 7 tiene la rama estable $V_+<V_-$; inestable es $V_+>V_-$. |
| N7 115, tracking sin horizonte | aplicado | K.14: $C(t_f)=e^{L t_f}(\dots)$, horizonte finito, arranque en equilibrio. |
| N8 121, «dicotomía completa» | aplicado | Sólo con $W_v$ cuadrada; $\bar g\equiv0$ sin *weight decay*. |
| N9 120, Prop. 24 como ◐ | aplicado | Fila de O: ⊢; (iv) es tiempo continuo. |
| N10 126, Prop. 25 como convergencia | aplicado | (ii) da ω-límite de equilibrios; (iv) pide lazos simétricos. Frase reescrita. |
| N11 132 y 786, el sistema de cuatro componentes «estable» | aplicado | Medido y local; las copias vivas siguen abiertas (paper 2849). |
| N12 141, la rotación «nunca» desestabiliza | aplicado | Ecuación lenta; en el iterado sí puede ([B.3] por id). |
| N13 142, «tasa fijada por el bivector» | aplicado en NUCLEO | (ii) es cota inferior; claves opuestas dan bivector 0 y $g=2$. El título de la Prop. 16 del paper dice «el bivector fija la tasa»: **pendiente para la sesión principal**. |
| N14 402, Teorema 1 «criterio exacto» | aplicado | Local y condicional. |
| N15 427, $\gamma$ con una regla compartida | aplicado | Texto del lector. |
| N16 429, «softmax nunca es argmax» | aplicado | Salvo regla constante; con redondeo, exacta para $T<T^\star$ (Prop. 16(iii), por id). |
| N17 751 y 802, canal de valor y $1/T^2$ | aplicado | «certificado»; enrutamiento $1/T$; el syss bajo la forma supuesta. |
| N18 633, Price sin $\sum w_i=1$ | aplicado | `PriceAttention.v`: `wbar := 1/Rcount` (línea 85) y `Hw1` comentada como no usada: la hipótesis está en la definición. |
| N19 1074, gauge «syss $bc>0$» | aplicado | «o $b=c=0$», y un solo nulo tampoco se quita. |
| N20 1414–1436, números a mano en la tabla de símbolos | aplicado | Def. 11, «Observación 5ter» (es la 18), Prop. 4, Prop. 3, Prop. 9 / K.9, Def. 5 (×2), §2.2, Apéndice J, Apéndice K, todos por id; «Prop. 7» del $\Delta$ era la numeración vieja de la Prop. 9, y la notación `a₀,c₀,D` pasó a `α_fast,β_fast,Δ_fast` (umbral $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$, verificado en la Prop. 9). `doc_refs.py` sólo guarda el hand-typed de §0–11 (`LIVE_END`): **«la guarda debería cubrir la tabla de símbolos», pendiente para la sesión principal**. Hoy la tabla no tiene ninguna cita a mano (comprobado con `hand_written`). |
| N21 105, Borkar sin Lipschitz ni acotación | aplicado | Se agregaron, con el puntero a la entrada de pasos constantes. |
| N22 102, «escalada / Reina Roja» | aplicado | «escalada». |
| N23 101 y 444, «$\lvert\lambda\rvert=1$ necesaria» | aplicado | Paper 1935: sin referente en un autómata no aditivo; $\Lambda\approx0$ tampoco fija la Clase 4. |
| N24 463, entropía intermedia | aplicado | Heurística; Apéndice D por id. |
| N25 513 y 534, $m\ge3$ y Dirac-GAN | aplicado | Nota «corregido 2026-11-25» al pie de cada una (entradas fechadas). |
| N26 118, $b_1=b_2$ | aplicado | «(⊢ con `b₁=b₂`; general, por cambio de unidades a mano)». |
| N27 1425, $\tau$ «rigidez» | aplicado | «tasa». |

## Pendientes para la sesión principal

1. `tests/test_doc_refs.py` / `doc_refs.py`: la guarda de citas a mano debería cubrir la tabla de símbolos de NUCLEO.
2. `tests/test_essence.py`: extender la medición de raíces a `README.md` y a la guía.
3. Guarda de la tabla de artefactos del README contra `ls artifacts/web/*.html`.
4. `ρ_lenta` / `|λ|_lenta` en dos `sources/` de 2026-09-12 (marcar como superados por la Obs. 25 reescrita).
5. Paper, con firma del autor: título de la Prop. 16 («fija» → «acota»), título de §5.1, y unificar $\mathcal F$.

## Pruebas

`/usr/bin/python3 -m pytest tests/test_doc_refs.py tests/test_counts.py tests/test_essence.py tests/test_layers.py -q -p no:cacheprovider`
(no hay `tests/test_readme*.py`): 28 pasan, 4 fallan, todas en `test_essence.py` (autodescripción 7,0 % vs
6,9; raíz de la serie 35,3 vs 35,8; frases largas 1,8 vs 1,4; frase media de la serie 19,7 vs 19,6).
`analysis/essence_check.py` lee sólo `manuscript/paper.md` y `manuscript/volumen-*.md`, que este tramo no
tocó y que otros aplicadores están editando en paralelo: **no son de este tramo**; quedan para la sesión
principal, que debe correr la guarda cuando los aplicadores del paper y de la serie terminen.
