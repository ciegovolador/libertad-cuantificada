# 16 — Verificación de lo aplicado (lector de verificación, 2026-11-26)

## Cobertura

- `manuscript/paper.md`: cada hunk de `diff paper.lineal.before.md paper.md` (1.433 líneas de
  *word diff*), en orden, y el párrafo vecino en el paper actual donde el hunk tocaba un enunciado o
  una cifra. Los apéndices de prueba (G, K.14–K.26) se leyeron hunk por hunk, sin releer cada prueba
  entera.
- Los nueve volúmenes, `README.md`, `manuscript/GUIA_DE_LECTURA.md` y `NUCLEO.md`: `git diff` contra
  `HEAD`, que incluye la octava pasada. Leídos enteros los diffs; `NUCLEO.md` sólo buscando
  contradicciones con el paper.
- Coq: existen los 40 nombres nuevos que cita el paper (grep en `coq/theories*/`). Se leyeron los
  enunciados de `OneStepContractionTiesTheFreedoms.v`, `own_delay_destabilizes` y
  `proposicion1_no_fixed_temperature`.
- Cuentas rehechas a mano: el contraejemplo de la Observación 25, el de L.1 discreto ($\omega=2$),
  $J_{PP}$ de K.9, la $T^\star$ de la Vida del volumen 8, la prueba nueva de G.11 y la de K.21.

El paper pasó de 93.067 a 97.215 palabras. Casi todo el aumento está en K (+1.526), O (+610), G
(+426) y N (+329): pruebas que faltaban, hipótesis restituidas y filas de Coq. Eso gana su lugar. Lo
que no lo gana es poco: unas 230 palabras, casi todas avisos repetidos. No hay historia del proceso
en el paper: cero «corregido», «antes decía» o fechas en las líneas nuevas.

## Errores

### E1 — media — paper.md:744–745 (Observación 25, el contraejemplo)

Texto: «todo autovalor del paso vale $1-\eta$ y $\gamma_{\max}(1-|\lambda|)\ge\tfrac{\sqrt{13}}{2}\,\eta$».

Con $1<\eta<2$ el autovalor $1-\eta$ es negativo, $1-|\lambda|=2-\eta$, y la desigualdad falla para
$\eta$ cerca de $2$. G.13 sí pide $0<\eta\le1$. El `.v` prueba la cuenta con $1-\lambda$, no con
$1-|\lambda|$ (`cx_tie_fails_for_the_asymptotic_multiplier`), y las dos coinciden sólo con $\eta\le1$.
Es la clase que el relevo vino a cerrar: un enunciado que suelta una hipótesis de su prueba.

Reemplazo:

> $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ es $m_G=1/4$, todo autovalor del paso vale $1-\eta$ y,
> con $0<\eta\le1$, $\gamma_{\max}(1-|\lambda|)\ge\tfrac{\sqrt{13}}{2}\,\eta$. *(Verificación mecánica: Apéndice O.)*

Nota, no error: ahí $\sigma_{\min}(DG)=\tfrac12$ exactamente, así que $\gamma_{\max}=2$ y el producto
vale $2\eta$. El $\sqrt{13}/2$ es el empujón $f=(0,1)$, que no es el peor. La cota es correcta.

### E2 — media — paper.md:3049–3052 (K.4, la auto-destilación)

Texto: «la Proposición 24 da con él estabilidad global de un jugador para todo $\lambda'\ge0$».

Con la copia lenta viva, la Proposición 24(iv) está probada sólo en tiempo continuo
(`proposicion24_iv_flow`). Así lo dicen la tabla de K.10, K.13 (línea 4370) y el volumen 6. Esta
frase es la única que lo suelta. Reemplazo en G3, más abajo.

### E3 — media — NUCLEO.md:399 (la Reina Roja de reglas no se siente)

Texto: «es **no identificable** cuando el bloque `G` tiene rango `m` (que el régimen Reina Roja
tampoco…».

Contradice a la Observación 6 en sus dos mitades. Para $A$ basta $G\neq0$ y $m\ge2$ (K.21). Con $G$
de rango $m$, el paper prueba que **tampoco** el régimen se identifica (`obs6_sigma_surjective`,
`obs6_any_rotation`). Reemplazo del paréntesis entero:

> a reglas quietas, `A` (y por tanto `B_A`) es **no identificable** si `G≠0` y `m≥2`, y con `G` de
> rango `m` tampoco el régimen Reina Roja ([Observación 6][813c0cf1]; con `G` de rango menor el
> régimen puede quedar identificado: ver K.11)

### E4 — media — volumen-4-la-carrera-de-las-reglas.md:150–151

Texto: «en el borde, cada paso multiplica la distancia a $\theta=0$ por $\sqrt{1+h^2\omega^2}$».

$J=\tfrac1\Delta\begin{pmatrix}1-\beta&\alpha-1\\1+\beta&1+\alpha\end{pmatrix}$ no es normal: en el
ejemplo, $\alpha=-\tfrac12$, las entradas cruzadas valen $-1{,}5/\Delta$ y $2{,}5/\Delta$. Entonces la
distancia euclídea no se multiplica por un factor fijo en cada paso. $\sqrt{1+h^2\omega^2}$ es el
módulo de cada autovalor del paso, la tasa media. Reemplazo:

> La órbita cerrada no sobrevive a pasos de duración fija $h$: en el borde, cada autovalor del paso
> tiene módulo $\sqrt{1+h^2\omega^2}>1$, y la distancia a $\theta=0$ crece a esa tasa.

### E5 — media — paper.md:73–75 (§1, el ciclo de Lewin)

Texto: «también tiene forma: mover cuesta lo que costó descongelar (Observación 26).»

La Observación 26 es una cota, no una igualdad, y la hipótesis que carga el peso es la contracción
uniforme (línea 891). El resumen de §1 suelta las dos. Reemplazo:

> El ciclo de Lewin —descongelar, mover, recongelar— también tiene forma: si el estado vuelve con
> una contracción uniforme, lo que se mueve queda acotado por cuánto se lo sacó del equilibrio
> (Observación 26).

La misma clase, más leve, en el volumen 3, línea 122, y en paper.md:889: «finita y proporcional a
ese empujón» dice «proporcional» donde la Observación 26 da «a lo sumo proporcional». Reemplazo en
los dos: «finita y acotada por un múltiplo de ese empujón».

### E6 — baja — paper.md:81 y 1942 (el *glider*)

Texto (81): «y todo empujón de una celda lo deshace.» Texto (1942): «Toda perturbación de una celda
lo deshace».

La medición de §2.3 (línea 321) es sobre «las 22 perturbaciones de una celda que lo tocan». Una
celda lejana no lo toca. El volumen 2 sí dice «de las que lo tocan». Reemplazo en 81: «y todo
empujón de una celda que lo toque lo deshace.» La línea 1942 se resuelve con G2.

### E7 — baja — paper.md:3030 (K.4, la forma por bloques)

Texto: «Con un campo propio disipativo se cumple con $\lambda'=0$».

La instancia saciada la cumple en 4 de 24, no siempre. «Se cumple» dice siempre. Reemplazo en G3.

### E8 — baja — paper.md:891–893 (Observación 26)

Texto: «la Proposición 24 (Apéndice K.13) decide si su equilibrio rápido es globalmente estable».

Para la recursión, la Proposición 24(i) pide además el paso bajo su umbral. Reemplazo: «la
Proposición 24 (Apéndice K.13) decide, con el paso bajo su umbral, si su equilibrio rápido es
globalmente estable».

### E9 — baja — paper.md:26 (resumen)

Texto: «cuya rotación no toca el modo más lento».

La Observación 25 pide que la rotación anule **un** modo lento. Si el menor autovalor de $S_G$ es
múltiple, «el modo más lento» no está definido. Reemplazo: «cuya rotación deja quieto un modo
lento». Igual en NUCLEO.md, línea 118: «sólo si la rotación anula un modo lento» ya está bien.

## Grasa en el paper

Cada propuesta conserva el enunciado y su alcance; el grep de cada aviso muestra que tiene otro
hogar.

### G1 — baja — paper.md:321 — 10 → 0 palabras

Texto: «Es una imagen, no una instancia de la Definición 5.»

El mismo aviso está en 490 (ancla de §4, donde vive la Definición 5), 1846 y 1942. La Definición 5
todavía no se leyó en §2.3. Se corta aquí; el hogar es 490.

### G2 — baja — paper.md:1942 (F.3) — 62 → 32 palabras

Texto: «está el *glider*, locomoción que conserva su forma mientras nada lo toca.»

El *glider* sin margen ya está en §1 (80), §2.3 (321) y el ancla de §4 (490). Reemplazo de las dos
primeras frases y el arranque de la tercera:

> A los patrones del Juego de la Vida (Gardner, 1970) que nombra §2.3 se suma uno: un cañón de
> *gliders* posterga $\langle/s\rangle$ indefinidamente, y crece su **soporte**, no su magnitud. No es
> inestabilidad dinámica.

### G3 — media — paper.md:3028–3036 y 3049–3052 (K.4) — 145 → 112 palabras

La forma por bloques se explica tres veces: 3028, la última frase de la *Lectura* y 3049. Además
3030 sobredice (E7) y 3051 suelta el tiempo continuo (E2). Reemplazo de 3028–3031:

> Es un límite de esa forma, no de la vía. La forma por bloques,
> $\|(1-\lambda')I+\eta D_pb^P\|+\eta\|D_Eb^P\|<1$ para cada jugador, también hace contraer el
> linealizado del par en norma del máximo, y un campo propio disipativo puede cumplirla con
> $\lambda'=0$: la instancia saciada, que no tiene $\lambda'$, la cumple en 4 de 24 (arriba).

Reemplazo de la *Lectura* (3033–3036):

> *Lectura.* $\lambda'$ es la rigidez de la **identidad** (§2.2). En la forma separada no se puede a la
> vez dar pasos grandes en el estado y tener una identidad floja, y la desigualdad da el cambio exacto
> entre una y otra.

Reemplazo de 3049–3052:

> En la forma separada, la auto-destilación pone el único término del lado derecho. Fuera de ella, un
> lazo consulta–valor disipativo cumple el mismo papel: con $W_q$ invertible y regiones admisibles, la
> Proposición 24 da estabilidad global de un jugador, y en tiempo continuo también con la copia lenta,
> para todo $\lambda'\ge0$.

### G4 — baja — paper.md:3230–3231 (K.4, la tensión) — 19 → 0 palabras

Texto: «Perder el certificado no es perder la estabilidad: la rama favorable de la Observación 7…»

Lo dicen ya 3038–3042 y 3044–3046, quince líneas antes. La frase siguiente, «la tensión es una
distancia, no la libertad-de-meta», sí distingue y se queda.

### G5 — baja — paper.md:904–905 (§4.6) — 25 → 13 palabras

Texto: «Una fracción y una norma no comparten unidad, así que aquí el umbral…»

El hogar es el Apéndice J (2756–2760), con la razón precisa: $\gamma$ tiene unidad de tiempo. Las
dos frases dan razones distintas para lo mismo. Reemplazo:

> Esa $\gamma$ tiene unidad de tiempo: su umbral $1$ no tiene lectura (Apéndice J).

### G6 — baja — paper.md:3850–3854 (K.8, el retardo) — 55 → 21 palabras

El párrafo repite K.13 (4792 y siguientes) y la fila de §5. Reemplazo:

> El mismo eje de signo decide, en la capa **rápida**, la robustez al retardo con que cada jugador lee
> al **otro** (Apéndice K.13).

### G7 — baja — paper.md:4247 (K.12) — 7 → 0 palabras

Texto: «El iterado de pasos finitos no está cubierto.»

La frase anterior ya dice «la ecuación lenta». El aviso sobre el iterado vive en la Proposición 13,
en N.1(c) y en el Apéndice I.

### G8 — baja — paper.md:2527–2528 (Apéndice I, Dirac-GAN) — 18 → 1 palabra

Texto: «Ahí su parte simétrica no es nula sino una silla de traza nula…»

§6.2 ya lo dice: «allá es antisimétrico, acá una silla de traza nula más rotación». Reemplazo de la
frase entera: «(§6.2).», pegado al final de la anterior.

### G9 — baja — paper.md:5787–5789 (L.3, antes de la Proposición 16) — 30 → 0 palabras

Texto: «Para claves unitarias, el bivector de conflicto entre dos claves acota esa brecha por debajo…»

La Proposición 16(ii), veinte líneas abajo, dice lo mismo con la misma imagen («claves opuestas
tienen bivector nulo y $g=2$»). El párrafo queda en «…cuando $T\to0$.»

### G10 — baja — paper.md:6381–6385 (N, ítem 1(b)) — 45 → 14 palabras

Texto: «Las otras dos hipótesis del Hecho 5 tienen la mitad lenta refutada…»

Repite la tabla de hipótesis de K.13 y el párrafo de K.12 (4252). Reemplazo:

> Las otras dos hipótesis del Hecho 5 tienen su mitad lenta refutada (tabla de hipótesis del
> Apéndice K.13).

### G11 — baja, opcional — paper.md:61–62 (§1) — 12 → 0 palabras

Texto: «El fin de cada jugador no es ganar sino seguir jugando (Carse, 1986).»

Repite la última frase del resumen (19–20), tres líneas más arriba en la misma puerta. Es una raíz:
antes de cortar, correr `tests/test_essence.py`, que mide la puerta. Si el piso de §1 la pide, se
queda.

### Lo que crece y gana su lugar

Se verificó y no se propone cortar:
- G.13 (la prueba a mano de la Observación 25) y la fila nueva de O: el contraejemplo dentro del
  texto es la regla del proyecto.
- Las filas nuevas del Apéndice A (dueños de $r$, $h$, $\Psi$, $\alpha$, $\mathcal F$): declaran
  colisiones. Ojo: renombrar $f,g$ de la Observación 26 a $h,\Psi$ creó dos colisiones nuevas, con el
  campo rápido de K.4 y el potencial de la Observación 10. Están declaradas; no es un error.
- Las pruebas nuevas en K.15–K.23 y en G.11: cada una cierra un paso que el enunciado
  afirmaba.
- La Nota de §2.2 sobre $\mu'$ y $R_0$: desarma el doble sentido de «norma» en su primera colisión.
- El párrafo nuevo de §7 (Lewin y $R_0$) y las entradas Lewin y Carse del Apéndice I: raíces.
- Los ítems 12 y 13 del Apéndice N: problemas abiertos nuevos, con prescripción.

## Otros archivos

- **Volúmenes.** Los cortes de «Lo que cambia para el lector» y de los puentes entre volúmenes dejan
  la serie más corta (−300 palabras netas). El único error es E4. El volumen 8 (Vida,
  $g=\tfrac29$, $T^\star\approx0{,}032$) y el volumen 6 ($\eta-1>1$ en el escalar) están bien.
- **GUIA_DE_LECTURA.md** (+323). Las filas de «Reina Roja», «norma» y $\lambda$ resuelven nombres
  con dos objetos; el párrafo de `Check` y `Hypothesis` enseña a leer una marca. Todo gana su lugar.
- **README.md.** Sin errores.
- **NUCLEO.md.** E3 es la única contradicción con el paper. Las notas «corregido 2026-11-25» son
  historia, pero `NUCLEO.md` es documento de trabajo y esa historia es su función.
