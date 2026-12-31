# 09 — Instancia medida y Lecturas (lectura de edición 1, 2026-11-14)

Lector del tramo 09. Leí enteros y en orden, con Read, `artifacts/monografias/instancia-medida.md`
(169 líneas) y `artifacts/monografias/lecturas.md` (407 líneas). Las líneas de «Dónde» son de
`manuscript/paper.md`, salvo que diga «monografía».

## Instancia medida: los números

Las dos tablas del Apéndice J salen de `artifacts/lewin_sweep_lambda_prime.json` y
`artifacts/lewin_sweep_mu_prime.json` (no de los `_v3_`). Recalculé las 13 filas una por una:
$g$, $R_0$, la tasa, $|\lambda_0|$, $1+\eta\cdot$tasa, el residuo y la fase. Todas coinciden al redondeo.
Los derivados también:
- diferencia máxima $|\lambda_0|-(1+\eta\,$tasa$)$ = $2.5\times10^{-5}$ (el texto dice ≤ $3\times10^{-5}$);
- desvío de tasa entre 1,7 % y 10,5 % en 7 filas, y 54,5 % en la fila $(0.9,0.5)$;
- margen $4.12\times10^{-4}$, residuo neutro ≤ $8.7\times10^{-5}$, defecto espejo ≤ $3.8\times10^{-3}$.

Los parámetros $d=16$, $R=8$, $T=2$, $\eta=\tau=0.05$ coinciden con `SweepConfig` en
`analysis/lewin_former.py:106-112`. El estimador $\hat\gamma=0.549134$ contra $0.549659$ da un error
relativo de $9.55\times10^{-4}$ (`sources/gamma-medido-por-perturbacion-2026-09-18.md:63`).

El cruce se comprobó contra `artifacts/lewin_crossing_budget.json`:
- 18 registros y 595 corridas, más 20 de la ventana de traspaso;
- $\mu$ entre $0.1$ y $2.2$, semillas 0–2, los dos ejes y las dos variantes;
- desplazamiento peor $2.31\times10^{-5}$, presupuesto hasta $0.11$;
- cultura adoptada en el cruce entre $1.41$ y $4.16\times10^{-2}$;
- solapamiento entre $0.705$ y $0.727$; en las 13 filas, entre $0.518$ y $0.958$, con segundo ≤ $5.6\times10^{-4}$;
- relectura a $8.2\times10^{-7}$, ventana $5.16\times10^{-6}$, holgura $76.97\times$ (redondeada hacia abajo a propósito, con su guarda en `tests/test_paper_numbers_match_artifacts.py:466`);
- el signo de la tasa es positivo en los 18. En el eje $\mu$, `displacement_axis` es negativo, que también significa «más transmisión».

## Hallazgos

| gravedad | dónde | qué dice | qué está mal | evidencia |
|---|---|---|---|---|
| alta | 2375–2378 (H.7, Corolario) | «la dimensión certifica que no hay conjugación **lineal** exacta» | Es falso para los sistemas dinámicos. Contraejemplo, con $d_p=d_v=2$ y $W_q=0$ (pesos uniformes). La instancia A tiene $V_1=e_1$, $V_2=e_2$, así que $\dim\mathcal V_A=2$ y $F_A(p)=p+\eta(e_1+e_2)/2$. La instancia B tiene $R=1$, $V_1=e_1$, así que $\dim\mathcal V_B=1$ y $F_B(p)=p+\eta e_1$. Todo $h$ lineal invertible con $h((e_1+e_2)/2)=e_1$ cumple $h\circ F_A=F_B\circ h$. Que no haya biyección lineal $\mathcal V_A\to\mathcal V_B$ no impide conjugar los mapas de estado: una conjugación sólo tiene que llevar las conductas *alcanzadas* de una a la otra, no $\mathcal V$ entero. Además figura como «demostrado» y no tiene fila en el Apéndice O. | la Definición 1 (líneas 15–52 de la monografía) admite $R=1$, que la Observación 14 usa; mi cuenta de arriba. `grep "H\.7\|conjugación"` no da ninguna fila del Apéndice O. |
| media | 2546; 2574 | «los teoremas sobre el instrumento son las Observaciones 21, 23 y 24»; «Con esta pendiente, $\mathcal L$… no separa… (Observación 23)» | La Observación 23 se aplica al instrumento, y su fila del Apéndice O marca justo esa aplicación como ∅. | 6468: «∅ la pertenencia del instrumento del Apéndice J a esa clase, que se ve de su punto fijo pero no está mecanizada». |
| media | monografía instancia, línea 9 (puerta) | «Promete las dos libertades y R0 medidas sobre un par softmax entrenado» | La pieza dice lo contrario de sí misma. $\gamma$ no se mide en el barrido (2568–2574: es la validación del estimador contra la forma cerrada del propio instrumento). $\vert \lambda_0\vert $ es el multiplicador del estado sin cultura, no el factor de continuación de la persona: la línea 2554 dice que $R_0$ «no es $\vert \lambda\vert $». La puerta promete más de lo que la pieza mide. | 2541–2546, 2568–2574 |
| media | monografía instancia, «Lo que usa» (líneas 11–23) | sólo copia la Observación 21 | La pieza se apoya también en la Observación 2, la Proposición 2, las Observaciones 23 y 24, §4.4 (la restricción que pone a prueba), §2.2 y el Apéndice K, y ninguno está copiado. Un recién llegado no puede saber qué es «la restricción de §4.4», que es el centro de «Qué la restringe». | 2577–2580 citan §4.4 sin enunciado |
| media | monografía lecturas, «Lo que usa» (líneas 11–93) | copia el Corolario 2 y las Definiciones 1–4 | Las entradas se apoyan sobre todo en las Proposiciones 4, 7, 9, 10, 11, 12, 15, 16–18, los Corolarios 1 y 3, las Definiciones 6, 9 y 11 y el Teorema 1, y ninguno está copiado. Las Definiciones 3 y 4 sólo las usa M.3. | H.1–H.4, H.7, M.3–M.4 |
| media | 2323 (H.4) | «La frecuencia del ciclo lento debería **divergir** como $(1-\rho^2)^{-1/2}$» | La predicción falsable pierde la hipótesis de signo. El Corolario 2 da divergencia sólo en la rama $\alpha\beta>0$; con $\alpha\beta<0$ el ciclo se enlentece, $\omega=\sqrt2(1+\rho^2)^{-1/2}$. Leída «para cualquier sistema de dos agentes», la ley es falsa en la otra rama. | el Corolario 2, copiado en la monografía, líneas 19–28 |
| media | 2266, 2288–2290 (H.2) | «el juego lento es la ecuación canónica…»; «es, salvo notación, la ecuación canónica» | Se afirma como identidad, con «es», dentro de un apéndice rotulado como propuesta, y sin argumento. La ecuación canónica (Dieckmann y Law, 1996) es el gradiente de la aptitud de invasión, $\partial_y s(y,x)\vert _{y=x}$, escalado por la tasa y la varianza de mutación. La identificación necesita mostrar que $-\bar g$ es ese gradiente, y eso falta. Lo mismo pasa con «término a término, es la misma descomposición» (H.1, 2276), aunque ahí la identificación sí es estándar. | lectura de H.2; la referencia 45 de la bibliografía (doi:10.1007/BF02409751) |
| media | 2329 (H.5) | «$\mathfrak E\le\ln\lvert\mathcal A\rvert$… **es** esa misma complejidad… son la misma cantidad» | Es una identidad en negrita sin definición de «complejidad» ni argumento. El mismo párrafo dice después que falta «formalizar la combinatoria de tokens como objeto único», así que la identidad presupone el objeto que todavía no existe. | 2329–2331 |
| media | monografía lecturas, línea 9 (puerta) contra H.3 y H.8 | «cada una rotulada como propuesta, con lo que falta para ser resultado» | H.3 (2300–2309) y H.8 (2388–2394) no dicen qué falta para ser resultado. | lectura de las dos entradas |
| media | 2343, 2368 (H.6', H.7) | «Lema (H.6', demostrado)»; «Lema (codimensión de generación, demostrado)» | Se marcan «demostrado», pero la prueba vive sólo en el «Material suplementario» y ninguna fila del Apéndice O los cubre. Sin verificar si `sources/` tiene la prueba. En H.6', «$\bar d\le d_{Ham}$» no dice si $d_{Ham}$ es la distancia entre palabras o entre configuraciones. Con soportes desplazados no es lo mismo, y no pude decidir la desigualdad para configuraciones. | `grep "H\.6\|H\.7"` en paper.md: sólo las líneas del propio texto |
| baja | 2315 (H.4) | «el sistema clásico de Lotka–Volterra» | No tiene referencia en la bibliografía (Lotka 1925; Volterra 1926). Sólo aparece en el glosario, en la línea 2435. | `grep Lotka` desde «## Referencias» (6521): nada |
| baja | M.1, Definición 11 | el producto de Clifford, sin crédito en el texto | Doran y Lasenby (2003, doi:10.1017/CBO9780511807497) está en la bibliografía, pero el Apéndice M no lo cita. | referencia 48 |
| baja | H.6, 2355; H.7 | Luft e Ingham 1955; Hautus 1969; Van Valen 1973 | Las tres referencias no tienen DOI. Son de antes de los DOI, pero el criterio de la edición pide identificador; Van Valen tiene URL. | referencias 106, 71, 166 |
| baja | 2604 | «frontera $R_0=1$ en $\mu_{\mathrm{cult}}\approx1.7$» | Al interpolar $R_0$ entre $1.65$ ($1.064$) y $1.9$ ($0.930$) el cruce cae en $\approx1.77$, y el artefacto biseca $1.761$–$1.763$: sería «≈1.8». | `lewin_crossing_budget.json`, registros del eje mu |
| baja | 2645 | «entre $1.98$ y $2.15\times10^{-4}$» | El máximo de `spent` es $2.1415\times10^{-4}$, que redondea a $2.14$. | `summary.worst_spent` |
| baja | 2661 | «contra un segundo de a lo sumo $0.06$» | El máximo de `overlap_second_at_rate_crossing` es $0.0616$: la cota «a lo sumo» se redondeó a favor. | `summary.worst_overlap_runner_up` |
| baja | 2644 | «escala como $\mu_{\mathrm{cult}}^{0.96}$» | Es el exponente de la variante v3 ($0.9605$); la de registro da $0.9546$. El texto no dice de cuál habla. | `summary.mu_scaling_exponent_*` |
| baja | 2620 frente a 2638 | «acotado más abajo, y no interpolado entre filas» / «el cruce de arriba se lee interpolando entre filas» | Las dos oraciones parecen contradecirse en una sola lectura. La segunda explica la primera, pero el orden confunde. | lectura |
| baja | 2624 | «siete de las ocho filas con $R_0>1$» | Las tablas tienen 9 filas con $R_0>1$; son 8 configuraciones, porque $(3.0,0.5)$ se repite. Decir «configuraciones». | las dos tablas |
| baja | M.4, 2420s | «fila F1 de Apéndice E.3», «F2/F4 y F6/F8» | Son etiquetas de filas que la pieza no define ni copia. | lectura de recién llegado |

## Lo que se comprobó y está bien

- Las 13 configuraciones (14 filas) de las tablas coinciden con los JSON de registro. Las fases respetan los umbrales 0.85 y 1.15.
- Las referencias de Balduzzi 2018, Mescheder 2017 (*The numerics of GANs*, consensus optimization), Dieckmann y Law, Geritz, Foerster (LOLA), Letcher (SOS), Achlioptas, Hidalgo y Hausmann, Klyubin, Levenshtein, Wagner y Fischer, Kalman 1960 y 1963 y Vaswani tienen identificador en la bibliografía.
- Las Proposiciones 19 y 20 (Lagrange) están bien demostradas en el texto. La Observación 15, con $\alpha=1$, es consistente con el Corolario 3 ($B_A=0$ syss $\beta=-1$).
- Los dos acoplamientos que fallan tienen su fila ⊢ en el Apéndice O (6478). La Observación 21 es ⊢ (6506).

Cobertura: leí enteros `instancia-medida.md` y `lecturas.md`. Para comprobar, leí `lewin_sweep_*.json` (los cuatro), `lewin_crossing_budget.json` (resumen, registros y filas), `SweepConfig` de `lewin_former.py`, las filas del Apéndice O de las Observaciones 21, 23 y 24 y del instrumento, la bibliografía por autor y el glosario de Lotka–Volterra. No corrí `run_sweep.py` ni leí los `.v`.
