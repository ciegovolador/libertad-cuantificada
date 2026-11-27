# Tramo 11 — Apéndices M, N, O, Referencias y Material suplementario (paper.md, líneas 5977–6688)

Lector 11 de la lectura lineal del 2026-11-25. Leí el libro mayor entero, el §0 y las clases de los hallazgos
01–10, y los hallazgos que nombran O, N o el Material suplementario (02 §0, 06 A5, 07 A1/A3/A13, 08 A15,
09 A4/A17/A22, 10 entero). Leí las líneas 5977–6688 en orden, en nueve bloques con `Read`.

Para verificar: con un guion propio comprobé que **todo** nombre entre comillas invertidas de O.2 existe como
declaración en `coq/` y vive en un archivo que su propia fila nombra (sin excepciones; `HPD`, `ClassicalChoice`,
`pow_lt_1_zero` y `Pow_x_infinity` son hipótesis o de la biblioteca estándar). Conté las filas de O.2: 75, 66 ⊢ y
9 ◐, como dice O.1. Leí `freedom_product_is_the_step` y `srb_step_multiplier`, las `Hypothesis` de
`ReducedObjectiveUniqueBelowThreshold.v`, la cabecera de `Observacion7GlobalStability.v` y el índice de
`BivectorLagrange.v`. Rehíce a mano la Observación 15(b) desde los objetivos de la Proposición 9. Crucé las 178
referencias contra el cuerpo (apellido y año, sin acentos) y el cuerpo contra las referencias. Crucé el Material
suplementario contra `analysis/`, `artifacts/`, `git ls-files` y `tests/test_paper_numbers_match_artifacts.py`.

**Cuenta**: 1 alta (A1), 10 medias (A2–A9, A16, C1), 13 bajas (A10–A15, A17, A18, C2, G1, G2, F1, F2).

**Verificado y que coincide.** Proposición 19 y su prueba. Proposición 20 (Lagrange) y su prueba. Observación 15(b):
con $\mathcal F_P=\tfrac12((\alpha-1)x_E+\theta_P)^2$ y $\mathcal F_E=\tfrac12((1+\beta)x_P+\theta_E)^2$,
$b^P=-(\alpha-1)\bar g_Pe_2$, $b^E=-(1+\beta)\bar g_Ee_1$ y el coeficiente de $e_1\wedge e_2$ es
$-(\alpha-1)(1+\beta)\bar g_P\bar g_E$; con $\alpha=1$, $B_A=-\tfrac{1+\beta}{2\Delta}e_1e_2$ (Corolario 3). El Corolario 2
de O ($\omega^2\Delta=2$) es el del enunciado, porque $1-\mathrm{sgn}(\alpha\beta)\rho^2=1-\alpha\beta$. La $K/T^2$ de K.3 en O
es $c^2$. Las cifras de N.1(a) (270/294, 3410/3726) están en `sources/umbral-rapido-lento-barrido-numerico.md`. Todas
las referencias se citan en el cuerpo, y toda cita del cuerpo tiene su referencia. Las dos «Wolfram (2026)» se
distinguen por título en el texto.

---

## 0. Los pendientes del relevo

### (1) La Observación 25 en N y O

Llega al tramo dos veces, y las dos con el defecto entero. N.10 (6279, 6283–6287) la pone en la tabla de
ligaduras y además la lee como la pendiente de §3.2. La fila de O (6364) dice «el multiplicador» donde el `.v`
prueba «un». Ver A1. Confirmado en el `.v`: `freedom_product_is_the_step` lleva `rho = 1 - eta * mu` como
argumento, y `srb_step_multiplier` sólo da que $1-\eta m_G$ es multiplicador de **un** modo.

### (2) Las clases dominantes

- **Ecuación lenta leída como juego**: N.1(c) (6198–6200) sugiere que a $m=2$ el caso está cerrado; lo cerrado es la
  ecuación (A5). La fila de O de la Proposición 12 (6353) dice «criterio exacto $m=2$» sin el tiempo (A9). En M, N y
  O no aparecen «nunca desestabiliza» ni «giroscóp».
- **Teorema estirado / hipótesis soltada**: «la deciden … la Proposición 25» (A3), «la Lipschitz global» como
  abierta (A4), K.14 sin horizonte (A6), cuatro filas ⊢ más anchas que su `.v` (A7, A8, A9).
- **Un resultado probado listado como abierto en N**: «calcular $J$ en un estacionario» (A2).

### (3) Nombres con varios objetos

- **«Reina Roja»**: tres apariciones. 6263 (rotacional, bien), 6351 (las dos de la Proposición 8, bien), 6352
  («bivector Reina Roja» para la Proposición 11: el título que 10 A6 corrige; ver A9).
- **«persecución»**: una, 6351, el par de velocidades de K.8 (bien: es el objeto de signo, no el de rotación).
- **«lineal»**: un quinto objeto. N.10 (6266, 6270) llama «caso lineal» al bilateral con $a=1$ del Corolario 1, y
  «fuera del caso lineal» a todo $a\neq1$, que sigue siendo lineal (A13).
- **«norma»**: en el tramo sólo como norma matemática. **$\theta$**: ángulo de dos conductas y reglas, a veinte líneas
  (A14).

---

## 1. Errores

### A1 (alta) — líneas 6279, 6283–6287 y 6364: la Observación 25 en N.10 y en O

Citas: «la pendiente de la curva de reacción medida, §3.2— satura»; «y ahí el multiplicador es $1-\eta m_G$».

Tres defectos. Primero, el nombre: $|\lambda|_{\text{lenta}}:=1-\eta m_G$ no es el multiplicador del modo más lento
(tramo 02 §0, dos contraejemplos verificados). Con el margen verdadero, $1-\rho(I-\eta DG)$, la forma de la tabla
falla: con $DG=\bigl(\begin{smallmatrix}1&1{,}5\\0&1\end{smallmatrix}\bigr)$ el producto vale $2\eta$. Segundo, la
identificación: $\gamma_{\max}$ es la susceptibilidad del equilibrio **conjunto**. La pendiente de §3.2 mide al
entorno ante el esfuerzo de la persona sola, y en las 24 instancias llega a $0{,}21/m_G$ (tramo 02, verificado
contra `artifacts/delay_general_softmax.json`). Lo que «satura» no es la pendiente medida. Tercero, la fila de O
marca ⊢ un enunciado cuyo nombre central no está probado: el `.v` toma `rho = 1 - eta * mu` como hipótesis.

Corrección, fila 6279 de la tabla:

> | juego saciado | paso $\eta$ | donde la rotación anula un modo lento, $\gamma_{\max}\bigl(1-\rho(I-\eta DG)\bigr)\le\eta$; sin eso el producto puede pasar de $\eta$ (Observación 25) | linealizado en el punto fijo; en las 24 instancias del juego saciado $r<0{,}1$ y la cota se cumple numéricamente |

Corrección, líneas 6282–6291, desde «La primera las ata»:

> La primera las ata a través del **paso**. En el juego saciado, la susceptibilidad $\gamma_{\max}$ del equilibrio
> conjunto a un empujón constante queda bajo $1/m_G$. No es la pendiente $\gamma$ de §3.2, que mide al entorno ante
> el esfuerzo de la persona sola. Donde la rotación anula un modo lento, $1-\eta m_G$ es un multiplicador del paso,
> el margen de continuación $1-\rho(I-\eta DG)$ no pasa de $\eta m_G$, y $\gamma_{\max}(1-\rho)\le\eta$ (Observación
> 25, §4.4). En las 24 instancias la rotación es chica ($r<0{,}1$) y $\gamma_{\max}m_G$ queda entre $0{,}9996$ y $1$;
> la pendiente del entorno ante la persona sola llega a $0{,}21/m_G$. La segunda las ata a través del **esfuerzo
> compartido**, en el instrumento del Apéndice J (Observación 24, §4.6), y dice lo mismo que el caso bilateral:
> **más libertad-de-meta va con más margen de continuación**. Sigue abierta la región factible **general**, que
> una instancia no determina, y con ella si existe un óptimo conjunto, que aún no tiene enunciado preciso.

Corrección, fila 6364, desde «y ahí el multiplicador»:

> y ahí $1-\eta m_G$ es **un** multiplicador del paso (`srb_step_multiplier`). **◐**: que acote por debajo al radio
> espectral, $\rho(I-\eta DG)\ge1-\eta m_G$, no está mecanizado; `freedom_product_is_the_step` toma
> `rho = 1 - eta * mu` como hipótesis. Con el paso que falta, el producto con el margen verdadero queda
> $\le\eta$ (tramo 02 de la lectura lineal; contraejemplo $2\eta$ sin $A_Gw=0$, para poner dentro del archivo).

Y la marca de la fila pasa a **◐** hasta que el `.v` pruebe $\rho\ge1-\eta m_G$ desde `srb_step_multiplier`. Los
conteos de O.1 son plantilla (`analysis/counts.py`): no se tocan a mano.

Por qué es la causa: el resumen de N.10 y la fila de O copian el nombre del `.v`, no lo que el `.v` prueba. Clase:
**un nombre que afirma** (tramo 01, clase 2), y **pendiente leída como susceptibilidad** (tramo 02 A2).

### A2 (media) — líneas 6181–6182: un cálculo hecho, listado como abierto

Cita: «y calcular $J$ en un estacionario del juego de atención real».

K.6 ya lo hizo, dos veces. Con reglas $\overline W$, una prueba por intervalos certifica sobre $F$ un estacionario
con $J$ positivo-estable, $\kappa_0\approx0{,}033$ (3568–3581). En los 12 estacionarios factorizados, $J$ está
medido: un cero de la órbita y un autovalor negativo (3548–3552). K.1 mide además que el espectro de $J$ relativo
a la hoja es real. Lo que falta no es calcular $J$: es mecanizarlo en Coq (fila de la Definición 7, 6400).

Corrección, 6180–6182, desde «Quedan el campo»:

> Quedan el campo libre **no lineal**, el acoplamiento no recíproco y las copias lentas vivas sobre el par. $J$
> ya está calculado en estacionarios del juego de atención: certificado por intervalos con reglas $\overline W$ y
> medido en los factorizados (Apéndice K.6). Falta su mecanización sobre $F$ (Apéndice O, fila de la Definición 7).

Por qué es la causa: N se escribió antes de K.6 y no se releyó al cerrar el ítem. Clase: **un ítem de N que el
cuerpo ya resolvió**. Buscar en N cada «calcular», «hallar», «falta» contra el libro mayor.

### A3 (media) — líneas 6179–6180, 6367 y 6400: «la decide … la Proposición 25»

Cita: «la deciden la Proposición 24, para un jugador, y la Proposición 25, para el par».

La Proposición 24 decide: el lazo disipativo basta, y el (iii) da la recíproca salvo borde. La 25 no decide. Da,
con $M$, $W_P$, $W_E$ invertibles, encuentro recíproco, copias congeladas y los dos lazos disipativos, que el
$\omega$-límite está hecho de equilibrios, sin unicidad (multiestabilidad 7/24, K.13). No tiene recíproca. Y su paso
al límite (LaSalle) es ∅ en su propia fila (6370), mientras la fila de existencia (6367, ⊢) y la de la Definición 7
(6400) dicen «convergencia global». Es el C1 del tramo 08, en O.

Corrección, 6179–6180:

> Con canal de valor lineal, la Proposición 24 la decide para un jugador: el lazo disipativo basta y, salvo
> borde, hace falta. Para el par con encuentro recíproco, copias congeladas y los dos lazos disipativos, la
> Proposición 25 da que toda órbita va al conjunto de equilibrios, sin unicidad; no da recíproca.

Fila 6367, última frase desde «sobre el mapa acoplado»: «sobre el mapa acoplado, con canal lineal, encuentro
recíproco, copias congeladas y los dos lazos disipativos, toda órbita va al conjunto de equilibrios, sin unicidad
—multiestabilidad saciada— (Proposición 25; su paso al límite es ∅ en su fila); fuera de eso sigue abierta, y es
falsa del lado expansivo del lazo.» Fila 6400, «da convergencia global con acoplamiento recíproco» → «lleva toda
órbita al conjunto de equilibrios con encuentro recíproco».

Por qué es la causa: «decidir» se heredó de la Proposición 24 y se extendió a la 25 por paralelismo. Clase:
**teorema estirado más allá de su objeto**.

### A4 (media) — línea 6172: dos hipótesis refutadas listadas como abiertas

Cita: «la estabilidad rápida global, la Lipschitz global de los campos y la acotación casi segura».

El título de N.1(b) pone las tres como problema abierto. K.4 y la fila del Teorema 1 (6384) dicen otra cosa: las
mitades rápidas son teorema, y las lentas están **refutadas**. La acotación lenta falla sin piso de energía; el
*weight decay* la repara por encima de $\mu>\Vert p\Vert R_E/T$. La Lipschitz global lenta falla también con *weight
decay* (rayo de escala, cociente $\sim n^2$). El cuerpo de (b) sólo trata la estabilidad.

Corrección, 6172–6173:

> **(b) La estabilidad rápida global para la instancia *softmax* libre — falsa en instancias concretas y decidida
> con canal lineal; la local, teorema.** De las otras hipótesis del Hecho 5, las mitades rápidas son teorema y
> las lentas están refutadas: la acotación, sin piso de energía por debajo de $\mu>\Vert p\Vert R_E/T$, y la
> Lipschitz global, también con *weight decay* (Apéndice K.4).

Por qué es la causa: el título resume la tabla de cuatro hipótesis de K.13 sin su columna de estado. Clase:
**alcance que vive en K y en O, no en N** (tramo 06, clase 2).

### A5 (media) — líneas 6192–6194 y 6198–6200: N.1(c) cierra $m=2$ para el juego

Cita: «A $m\ge3$ sigue abierto, y ahí el caos de aprendizaje … que la Proposición 13 ya no descarta».

La frase dice bien «ecuación lenta» en 6193, pero el contraste con $m\ge3$ deja leer que a $m=2$ no queda nada. El
juego de la Definición 7 es el iterado de paso $\eta_s$; un mapa del plano puede ser caótico, y la Proposición 13 no
lo cubre (L, 5479–5483). Ese abierto vive sólo en L. Es la clase dominante del tramo 10 (A1, A3), en N.

Corrección, 6192–6194, hasta «Queda el»:

> **(c) La dinámica lenta global — abierto.** A $m=2$ está cerrado sólo para la ecuación lenta: Poincaré–Bendixson
> excluye su caos acotado (Proposición 13, Apéndice L; ◐, mecanizada en el caso lineal). El iterado de paso
> $\eta_s$, que es el juego de la Definición 7, es un mapa del plano y puede ser caótico; a $m=2$ sigue abierto.
> Queda el

Y 6198–6200: «A $m\ge3$ sigue abierto también para la ecuación lenta, y ahí el caos de aprendizaje (Sato y
Crutchfield, 2003) vuelve a ser un candidato genuino.»

Por qué es la causa: el título de la Proposición 13 («a $m=2$, el caos acotado es imposible», tramo 10 A3) es lo que
N resume. Corregido el título, esta frase debe decir de qué tiempo habla. Clase: **ecuación lenta leída como juego**.

### A6 (media) — líneas 6150–6153: K.14 «cerrado» sin horizonte

Cita: «**(a) Pasos constantes — cerrado condicional (⊢ — ver Apéndice O).**»

K.14 prueba el *tracking* sobre un horizonte $[0,t_f]$ fijo, con $C(t_f)$ que crece como $e^{L_{\bar g}t_f}$, y con
contracción en norma euclídea (fila de O, 6393). La uniformidad en $t_f$ —sin la cual no hay pseudo-trayectoria
asintótica ni Benaïm, Thm. 5.7— es abierta, y el propio K.14 lo dice (4893–4898). Ese abierto no está en N. Además,
la contracción euclídea falla en la rama del ciclo de la Proposición 9 (tramo 09 A1).

Corrección, 6150–6153:

> **(a) Pasos constantes — cerrado condicional en horizonte finito (⊢ — ver Apéndice O).** El Hecho 5 exige
> pasos decrecientes; el *tracking* con error $O(\eta_s/\eta+\eta_s)$ para $(\eta,\eta_s)$ constantes es un teorema
> condicional a la estabilidad rápida local y uniforme, con contracción en norma euclídea, sobre un horizonte
> $[0,t_f]$ fijo (Apéndice K.14). *Prescripción:* quedan abiertos la uniformidad en $t_f$, sin la cual no hay
> pseudo-trayectoria asintótica (Benaïm, 1999, Thm. 5.7), y diseñar un *schedule*

(sigue igual desde «$(\eta_k,\eta_{s,k})$»).

Por qué es la causa: el ítem resume el teorema por su conclusión, no por su dominio. Clase: **hipótesis soltada en
la reformulación**.

### A7 (media) — línea 6371: la Proposición 23(vi) ⊢ con una hipótesis de sección no declarada

Cita: «**la convexidad del objetivo reducido y el desborde, en $d$ y número de regiones generales**».

`ReducedObjectiveUniqueBelowThreshold.v`, línea 390: `Hypothesis Hqs : forall Th, rso_eq n d e (th_s Th) (qs Th).`
Es la existencia de la atención de equilibrio para **todo** $\Theta$. `proposicion23_vi_unique_minimizer` y
`proposicion23_vi_minimizer_exists` la usan. El enunciado no la pide, y O.1 (6321–6322) promete declarar en la fila
todo hecho importado. Con el origen interior al casco la existencia sale de `FastEquilibriumNeedsOriginInHull.v`
(nativo), pero esa composición no está escrita. Además, «sube $L$ al menos $tr$» pide $r=\min\Vert e_i\Vert^2>0$, que
no está en las hipótesis (tramo 09 A21).

Corrección, al final de la fila 6371:

> **◐ hasta componer**: la existencia de la atención de equilibrio para todo $\Theta$ entra como hipótesis de
> sección (`Hqs`); con el origen interior al casco la da `FastEquilibriumNeedsOriginInHull.v` (bloque nativo), y
> la composición no está escrita. El desborde pide además $r=\min_i\Vert e_i\Vert^2>0$.

Y la marca pasa a ◐. Por qué es la causa: la fila describe los teoremas, no sus `Hypothesis`. Clase: **una
hipótesis que vive en el `.v` y no en la fila** (tramo 02, clase 1).

### A8 (media) — línea 6391: la Observación 10 ⊢ con un «estrechamiento declarado»

Cita: «la prosa que admite $W_q,W_k$ rectangulares de rango $d$ va un paso más allá de lo mecanizado».

O.1 (6310–6311) fija la regla: la marca es la del enunciado numerado. El enunciado pide rango $d$, y el `.v` pide
matrices cuadradas con inversa bilateral. Por la propia regla, la fila es ◐, con ese eslabón nombrado.

Corrección: marca **◐**; la frase final queda «**◐**: el archivo pide matrices cuadradas con inversa bilateral
(`GradientTiedReadUniqueness.v`); el paso rango $d$ ⟹ testigo inverso, para $W_q,W_k$ rectangulares, pide una
descomposición en valores singulares que el build WASM no tiene.»

Por qué es la causa: la fila declara el hueco y conserva la marca. Clase: **⊢ de fila más ancho que el `.v`** (A9).

### A9 (media) — filas 6345, 6350, 6352, 6353, 6355, 6415: ⊢ más anchos que lo mecanizado

Cita (6311): «La marca es la del enunciado numerado».

Seis filas marcan ⊢ un enunciado que dice más que su `.v`. Cada una la encontró un tramo anterior; aquí se
juntan porque la regla de O.1 las convierte en un solo defecto.

- **6415, Observación 6**: el `.v` concluye sobre $A$; el enunciado sobre «el régimen Reina Roja», falso con $G$
  de rango $<m$ (tramo 07 A1). Agregar: «El régimen, no: $A\neq0$ es etiqueta de unidades (Proposición 7(iii-bis));
  con $G$ de rango $m$, prosa.»
- **6350, Proposición 7**: «en $m=2$ el mínimo se alcanza» y el margen de retardo no están en K.18 ni en el `.v`
  (tramo 07 A3). El «∅ la optimización general» no lo cubre. Corregir el enunciado como dice 07 A3.
- **6352, Proposición 11**: «bivector Reina Roja en dimensión general» → «la parte antisimétrica en dimensión
  general: $\vert\mathrm{Im}\,\lambda\vert\le\Vert A\Vert\le\Vert\Sigma\Vert$, con $\Vert\Sigma\Vert$ como hipótesis
  (`HSig_opnorm`). **∅** el paso por $\sigma_{\min}(I-D_xF)$ y la forma $1-\rho$ con $D_xF$ normal.» (tramo 10 A6, A7).
- **6353, Proposición 12**: «criterio exacto $m=2$» → «identidad exacta a $m=2$, $\det J=\det S_J+\Vert B_A\Vert^2$; la
  lectura dinámica es de la ecuación lenta, bajo el Teorema 1; para el iterado, el cruce de $\delta$
  (`BivectorDiscreteSchurCohn.v`)».
- **6355, Proposición 15**: el enunciado agrega la cota $d_{\min}\le\mathcal K/\Vert\cdot\Vert\le d_{\max}\sqrt{m-1}$, que
  ningún `.v` prueba (`BivectorLagrange.v` da (i) y (ii): `wedge_sq_zero_at_self_hit`, `wedge_sq_unit_at_miss`).
  Con la corrección del tramo 10 A9 la cota pasa a la Observación 12 y la fila queda bien.
- **6345, Observación 9**: el `.v` de K.25 prueba $W_q=1$ y $R=2$; la tabla de `sources/` cita
  `local_stability_from_negative_covariance` con $R$ general, caso escalar. La fila no nombra archivo; ver A18.

Por qué es la causa: la regla de 6311 se escribió para un ∅ **dentro** de una fila; nada la aplica al revés, a un
enunciado que creció después de mecanizado. Guarda propuesta (fuera del paper): cada fila ⊢ cita el teorema que
cubre cada inciso del enunciado.

### A10 (baja) — líneas 6113–6115: el Corolario 5 suelta el vecindario

Cita: «El grado 2 sólo puede activarse cuando los jugadores portan **reglas distintas**».

La hipótesis del corolario es doble: misma regla **y** mismo vecindario. Con la misma regla y vecindarios distintos
las conductas pueden diferir. Corrección: «El grado 2 sólo puede activarse cuando las conductas dejan de ser
proporcionales: reglas distintas, o la misma regla leyendo vecindarios distintos.»

### A11 (baja) — líneas 6087 y 6090: punteros a una conjetura que ya no está

Citas: «la identidad conjeturada arriba»; «Esto cierra, en sentido negativo, la pregunta dejada abierta arriba».

Arriba (6063–6065) no hay conjetura: «Una relación … no se afirma aquí». Corrección, 6086–6087: «Ninguna de las dos
lecturas da una identidad entre $b^P\wedge b^E$ y $B_A$;». Y 6090–6091: «Esto responde que no, al menos en el caso
lineal-cuadrático: el desacuerdo de las conductas y la rotación de las reglas no son el mismo bivector.»

### A12 (baja) — líneas 6242–6244 y 6362: las tres lecturas de la frontera sin $a=1$

Cita: «leen la misma frontera a tres escalas, con el mismo signo —en la rama $\gamma\ge0$».

$|\lambda|=\sqrt\gamma$ es el caso bilateral, $a=1$ (Proposición 3(iv)); el libro lo registra desde el tramo 03 (A8).
Corrección, 6243: «con el mismo signo —en el caso bilateral ($a=1$), rama $\gamma\ge0$, con $\Lambda$ restringido…—».
Fila 6362: «bajo $\vert\lambda\vert=\sqrt\gamma$ (caso bilateral $a=1$, rama $\gamma\ge0$)». Clase: tramo 09, clase 2.

### A13 (baja) — líneas 6266 y 6270: «caso lineal» es el bilateral con $a=1$

Citas: «En el caso lineal $a=1$ (Corolario 1)»; «Fuera del caso lineal (donde $|\lambda|=1\Leftrightarrow|\gamma|=1$».

Con $a\neq1$ el modelo de la Proposición 3 sigue siendo lineal. Es un quinto objeto de «lineal» (tramo 10, pendiente
2). Corrección: «En el caso bilateral ($a=1$, Corolario 1)», y «Fuera de él (en el caso bilateral,
$|\lambda|=1\Leftrightarrow|\gamma|=1$, …)». Lo mismo en 6289 y 6363: «el caso bilateral».

### A14 (baja) — símbolos con dos dueños dentro del tramo

- $\theta$: ángulo entre conductas (Proposición 20, Corolario 5) y reglas; la Observación 15, entre los dos, usa
  $\theta^*=0$ para las reglas. Usar $\vartheta$ para el ángulo.
- $e_1,e_2$: base de $\mathbb R^2$ (Observación 15) y regiones (Definición 1).
- $b^X:=-\nabla_x\mathcal F_X$ (Observación 15(b)): tercera lectura de $b$; decirlo «$b^X$ leído como gradiente».
- $N$ (6416) para el número de virtudes distintas, que L (5797) llama $d$, y $N$ ya es necesidad y celdas. Usar $d$.
- $\mu$ (6369) $=u^\top W_{qv}u$, junto al *weight decay* $\mu$ de la fila siguiente. Usar $\nu_u$.
- $\gamma$ en «más libertad-de-meta» (6289, 6363) para el instrumento, donde $\gamma$ tiene unidad de tiempo (tramo 05
  A4).

### A15 (baja) — referencias 54, 121 y 68: sin identificador

- **54, Fiez, Chasnov y Ratliff (2020)**: `sources/bibliografia.md` (línea 894) da el identificador. Corrección: agregar
  «proceedings.mlr.press/v119/fiez20a.html».
- **121, Page et al. (1999)**: sin identificador y sin entrada en `sources/bibliografia.md`. Agregar la URL del
  informe en Stanford InfoLab, verificada en la fuente, y su entrada en la bibliografía.
- **68, Hautus (1969)**: la bibliografía dice «sin DOI confirmado; Crossref no lo registra». Aceptable; agregar la URL
  de ScienceDirect si existe, verificada.

Las 175 restantes tienen DOI, arXiv, ISBN, RePEc, Math-Net o URL estable.

### A16 (media) — líneas 6603–6604 y la lista: el Material suplementario no tiene lo que promete

Cita: «Cada número citado como «regenerable» o «verificable» tiene aquí su artefacto y su guion.»

Faltan, verificado con `ls` y `git ls-files`:

- `analysis/equilibrium_max_entropy_check.py` → `artifacts/equilibrium_max_entropy_check.json` (K.1, K.6; tramo 06 A5).
- `analysis/ray_degree_law_probe.py` y `analysis/regularizer_degree_probe.py`, con sus JSON (K.6; tramo 06 A5).
- `analysis/null_rule_fast_stability.py` (K.6, 20 000 sorteos): **no escribe artefacto** (tramo 06 A5).
- `analysis/bank_pairs_probe.py` → `artifacts/bank_pairs_probe.json` (K.13; tramo 08 A15).
- `analysis/reduced_slow_objective_check.py` → `artifacts/reduced_slow_objective_check.json` (K.26; tramo 09 A22).
- **Nuevo**: `analysis/crossing_budget.py` → `artifacts/lewin_crossing_budget.json` (J, 2640–2652). La guarda
  `tests/test_paper_numbers_match_artifacts.py` lo lee; la lista no lo nombra.
- **Nuevo**: `analysis/h1_exploration.py` (N.1(a): 720 combinaciones, 270/294, 3410/3726). No escribe artefacto; las
  cifras viven sólo en `sources/umbral-rapido-lento-barrido-numerico.md`.
- **Nuevo**: la entrada de $\gamma$ (6664–6665) nombra el artefacto y la guarda, no el guion `analysis/gamma_two_level.py`.
- `analysis/k11_protocol.py` está, pero sólo imprime (tramo 07 A13). `analysis/delay_sign_axis_sweep.py` está, pero
  sin seguir en git (`??`).

Corrección, tras la entrada de la Proposición 23 (6686), agregar:

> - **La atención de equilibrio como proyección-I** (Apéndices K.1 y K.6: las 300 configuraciones):
>   `analysis/equilibrium_max_entropy_check.py` → `artifacts/equilibrium_max_entropy_check.json`.
> - **La ley del grado y el contraste de grado uno** (Apéndice K.6): `analysis/ray_degree_law_probe.py` →
>   `artifacts/ray_degree_law_probe.json`; `analysis/regularizer_degree_probe.py` →
>   `artifacts/regularizer_degree_probe.json`.
> - **La regla nula en dimensión general** (Apéndice K.6: los 20 000 sorteos):
>   `analysis/null_rule_fast_stability.py` → `artifacts/null_rule_fast_stability.json`.
> - **Los bancos de conectoma en el juego saciado** (Apéndice K.13: 0 de 24 y el umbral de retardo):
>   `analysis/bank_pairs_probe.py` → `artifacts/bank_pairs_probe.json`.
> - **La Proposición 23(vi), comprobación numérica** (Apéndice K.26): `analysis/reduced_slow_objective_check.py` →
>   `artifacts/reduced_slow_objective_check.json`.
> - **El presupuesto del cruce** (Apéndice J: 18 cruces, la fracción $2\times10^{-4}$): `analysis/crossing_budget.py` →
>   `artifacts/lewin_crossing_budget.json`.
> - **Pasos decrecientes en la capa rápida** (Apéndice N, ítem 1(a): 720 combinaciones):
>   `analysis/h1_exploration.py` → `artifacts/h1_schedule_sweep.json` (nombre propuesto: el guion hoy no
>   escribe artefacto).

Y en 6664: «`analysis/gamma_two_level.py` → `artifacts/gamma_two_level.json`, guarda …». Fuera del paper: que
`null_rule_fast_stability.py`, `h1_exploration.py` y `k11_protocol.py` escriban su JSON, y seguir en git
`delay_sign_axis_sweep.py` y su artefacto.

Por qué es la causa: la lista se arma a mano y nada la compara con lo que el texto cita. Guarda propuesta (fuera del
paper): todo `artifacts/*.json` que lee una prueba del paper, y todo guion que lo escribe, aparece en la lista.

### A17 (baja) — línea 6337: una frase sin antecedente

Cita: «O queda fuera del alcance de `Coq.Reals` por diseño, declarado como tal.»

«O» no nombra nada. Corrección: «Lo que queda fuera del alcance de `Coq.Reals` por diseño —compacidad, topología
planar, el teorema espectral fuera del bloque nativo— se declara en su fila.»

### A18 (baja) — línea 6345: diez observaciones ⊢ sin archivo

Cita: «| Observaciones 1, 2, 3, 4, 5, 7, 9, 14, 17, 18 | ⊢ | —».

Todas las demás filas nombran archivos; ésta no, salvo uno para la 9. El lector no puede comprobar la marca desde el
paper. Los archivos existen (`sources/coq-verification-table.md`): 3 y 4, `PriceAttention.v`; 5,
`Observacion5GradWvZero.v`; 7, `Observacion7GlobalStability.v`, `AttentionStabilityExactCriterionN2.v`,
`HopfieldResidualInstability.v`, `TanhResidualMapConvergence.v`; 9, `FluctuationDissipation.v`; 14,
`Observacion14GenericIndependence.v`; 17, `PlayerAgencyTwoChannels.v`; 18, `SelfDistillationSpectrum.v`. Corrección:
agregar «Archivos:» con esa lista, y los de 1 y 2 tras buscarlos en la tabla.

---

## 2. Coherencia lineal

### C1 (media) — líneas 6056–6061 contra 335 y la Observación 25 (742–754)

Cita: «**no existe ninguna relación que probar**».

La Observación 14 dice que la curva de reacción es un dato libre: nada en §2–§3 la ata a $W_v$. La línea 335 dice
que en un juego de campo monótono el corrimiento del equilibrio **es** la curva de reacción, y la Observación 25 se
titula «el paso ata las dos libertades». N.10 (6271–6273) concilia («independencia por no especificación … una
instancia las ata»), pero sólo si $\gamma_{\max}$ no se llama $\gamma$. Es la tercera copia del C1 del tramo 02
(línea 952); la Observación 14 es la correcta.

Corrección, al final de la Observación 14 (6061): «La susceptibilidad $\gamma_{\max}$ de la Observación 25 no
contradice esto: es la respuesta del equilibrio **conjunto** a un empujón, no la pendiente $u'(v)$ de la
Definición 3.» La raíz se corrige en 335 y en la Observación 25 (tramo 02 A2).

### C2 (baja) — líneas 5980–5981 contra 6097–6098

Cita: «la Observación 15 (M.3) refuta las dos identificaciones canónicas con el bivector del juego».

La entrada dice «refuta», y M.3 dice que «ninguna relación sobreviva está probado sólo en el caso
lineal-cuadrático». Lógicamente cuadra: un contraejemplo refuta una identidad general. Pero el lector de la entrada
no sabe que el contraejemplo es uno. Corrección: «la Observación 15 (M.3) refuta, con un contraejemplo
lineal-cuadrático, las dos identificaciones canónicas con el bivector del juego».

---

## 3. Grasa

### G1 (baja) — filas 6354, 6369, 6370, 6373, 6384: historia del proceso y párrafos de 300 a 700 palabras

Citas: «`proposicion14iv_determinant_identity` suponía esa diagonalización»; «se elimina tipando el teorema en
`n.+1`».

Una celda que cuenta cómo se cerró una prueba habla del proceso. La regla de §XXIII (≤120 palabras) no se cumple en
ninguna de las cinco. Propuesta: cada fila queda con tres frases (qué está ⊢, qué es ◐ o ∅ y por qué, archivos), y
el resto pasa a `sources/coq-verification-table.md`, que ya existe para eso (6606–6608). Nada de lo que se mueve es
enunciado, hipótesis ni alcance: verificar con grep, fila por fila, que cada `Hypothesis` nombrada siga en la fila.

### G2 (baja) — líneas 6239–6241: «se exploró» sin artefacto

Cita: «El caso $m_P=m_E=2$ con capa rápida cuadrática se exploró y no separa frecuencias por estructura».

Afirmación de proceso sin guion ni artefacto. Corrección: cortar la frase, o nombrar su guion en el Material
suplementario. El resto del ítem 6 queda.

---

## 4. Lo que falta

### F1 (baja) — abiertos que viven fuera de N

N dice ser la lista de problemas abiertos; cinco viven sólo en su apéndice. La constante $2\times10^{-4}$ del cruce
(J, 2648: «De dónde sale … queda abierto»). La uniformidad en $t_f$ de K.14 (A6). La necesidad del margen de retardo
$r_S+r_A<1$ (K.13). El iterado a $m=2$ (A5). La pertenencia del instrumento a la clase de la Observación 23 (O,
6366). Propuesta, al final de N: «12. **Abiertos con hogar en su apéndice.** La constante del presupuesto del cruce
(Apéndice J); la necesidad del margen de retardo (Apéndice K.13); la pertenencia del instrumento a la clase de la
Observación 23 (Apéndice O).» Los otros dos entran por A5 y A6.

### F2 (baja) — recongelar, la raíz de Lewin que N no lista

§4.6 (870–876) dice que el instrumento no representa recongelar: «la norma sólo disuelve y no tiene contenido». Es la
tercera fase del ciclo de Lewin, raíz «Lewin hecho preciso», y la Observación 26 sólo cubre mover. N no la lista.
Propuesta, ítem nuevo:

> **Recongelar.** El instrumento del Apéndice J no representa el tercer paso del ciclo de Lewin: la norma disuelve
> y no tiene contenido (§4.6). En el juego de reglas la norma sí lo tiene. *Prescripción:* hallar una instancia
> donde lo adoptado pase a ser la regla del entorno y medir si la Observación 26 vale también de vuelta.

---

## Clases que se repiten (para los tramos siguientes)

1. **⊢ de fila más ancho que su `.v`** (A1, A7, A8, A9): el enunciado creció después de mecanizado, o la fila
   describe teoremas sin sus `Hypothesis`. Para la serie (12–13): cada «mecanizado» de un volumen apunta a una fila
   de O; mirar si la fila es ◐ por estas correcciones.
2. **Un ítem de N que el cuerpo ya resolvió o refutó** (A2, A4) y **un abierto del cuerpo que N no tiene** (F1).
3. **Ecuación lenta leída como juego** (A5) y **«decidir» por convergir** (A3), en los resúmenes.
4. **Material suplementario a mano** (A16): siete faltantes, tres guiones sin artefacto.
5. **«lineal» por «bilateral»** (A12, A13): «con $a=1$» suelto en los resúmenes, como en el tramo 09.
