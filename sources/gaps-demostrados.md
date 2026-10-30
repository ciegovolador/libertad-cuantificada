src: derivación / refutación parcial
title: Workbench — gaps en paper.md demostrables con rigor
o/: FRESH_REVIEW_2026-07-14
coq: `coq/theories/RedQueenIndependence.v` (verificado con jsCoq 0.17 WASM)

# Workbench: gaps formales en paper.md

Este archivo **demuestra** —no sólo señala— cada gap identificado en la revisión
FRESH_REVIEW_2026-07-14, con el rigor que el paper usa para sus propios resultados.
Notación: idéntica a `paper.md` §2–§5 y Apéndices, salvo que aquí no hay restricción
de "cuerpo sin demostraciones".

**Actualización (2026-07-27): §2 (Proposición A) aplicada a `paper.md`**, autorizado
explícitamente. Nueva Proposición 18 en §4.5.5 (justo después de la Nota "dos 'Reina
Roja', un nombre"), demostración en Apéndice G.18 (número obsoleto, renumerada desde
entonces — ver corrección abajo), citando directamente los testigos
Coq (`RedQueenIndependence.v`, teorema `two_red_queens_independent` — re-verificado
compilando limpio, 0 admits, antes de aplicar). Fila nueva en la tabla de cobertura Coq
(§6.4) y en `sources/coq-verification-table.md`. Apéndice I (glosario, entrada "Reina
Roja") actualizado para apuntar a la nueva proposición en vez de sólo afirmar la no-identidad
sin prueba formal. §1 (cota de softmax) y §3 (marcas epistémicas) siguen sin aplicar —
el propio archivo los marca "no formalizables en Coq" (§1.2 necesita normas de operador;
§3 es meta-matemático).

**Corrección (2026-08-08, STYLE_GUIDE §XVI):** el número "Proposición 18" y la cita
"Apéndice G.18" de esta nota son los de 2026-07-27 y ya no son válidos — el paper ha sido
renumerado y reorganizado varias veces desde entonces. El resultado de independencia de
las dos Reina Roja es hoy **Proposición 6** (`manuscript/paper.md`, demostración en
Apéndice K.24); "Proposición 18" hoy nombra un resultado distinto (simetría de $\kappa$,
Apéndice M), y "Apéndice G.18" —renumerada el 2026-09-01— nombra hoy un resultado no
relacionado (Lema 1, acotado implica eventualmente periódico, ahora Apéndice G.10). El
glosario de Apéndice I cita correctamente el estado actual (Apéndice
H.1/H.4); esta nota queda como registro histórico de la aplicación original, no como
referencia de numeración vigente.

**Actualización (2026-08-08): §1.4 (Afirmación 3) cerrada.** La "BRECHA FORMAL" de esta
sección —"no hay un teorema que garantice que el iterado constante rastree la EDO
lenta"— ya no es cierta: `sources/umbral-rapido-lento-tracking-pasos-constantes.md`
prueba ese teorema (condicional a la estabilidad rápida local y uniforme, no a la estabilidad rápida global — la Afirmación
3 original queda correcta como estaba **para el caso en que la estabilidad rápida misma sigue abierta**,
que es la instancia softmax libre), integrado en `paper.md` Apéndice K.14. Mecanizado en
`coq/theories_native/TwoTimescaleTracking.v` (núcleo cuantitativo, 0 `Admitted`). §1.4 se
deja sin reescribir, como registro de lo que decía la revisión original de 2026-07-14;
ver Apéndice K.14 para el estado actual.

---

## 1. las cuatro hipótesis del puente no verificadas para la instancia softmax

### 1.1 Planteamiento

La Definición 7 instancia las energías libres como

$$\mathcal{F}_P(x;\theta_P) = -\ln Z_P,\qquad
Z_P = \sum_{j=1}^{R} \exp\big(\alpha_j^P / T\big),$$

con $\alpha_j^P = (W_q^P p)^\top (W_k^P e_j)$. Análogamente $\mathcal{F}_E$.
El mapa rápido acoplado $F$ de §2.2 es

$$p_{t+1} = (1-\lambda') p_t + \lambda' p'_t + \eta\,b^P_t(p_t, E_t),$$
$$E_{t+1} = (1-\mu') E_t + \mu' E'_t + \eta\,b^E_t(p_t, E_t),$$

donde $b^P_t = \operatorname{softmax}\big(Q_t K_t^\top / T\big)\,V_t$ con
$Q_t = W_q^P p_t$ y filas $K_t, V_t$ desde $W_k^P E_t, W_v^P E_t$.

### 1.2 la estabilidad rápida: unicidad + estabilidad global del punto fijo → NO VERIFICADA

**Definición.** la estabilidad rápida exige: existe $\Theta_0\subseteq\Theta$ abierto tal que $\forall\theta\in\Theta_0$,
la EDO $\dot x = h(x;\theta) = F(x;\theta)-x$ tiene un único equilibrio $x^*(\theta)$,
**globalmente asintóticamente estable**.

**Afirmación 1.** No existe demostración en la literatura —ni en este paper— de que el
mapa de atención acoplado $F$ tenga un único punto fijo globalmente estable para
ningún $\Theta_0$ no vacío cuando $d_p, d_e > 1$.

*Justificación.* El mapa $b^P_t$ es una composición de:
- una transformación lineal $p \mapsto W_q^P p$ (inyectiva si $W_q^P$ es de rango completo)
- un softmax que depende de $p$ y $E$ simultáneamente
- una combinación convexa de los valores $V_i$, que dependen de $E$ via $W_v^P$

El Jacobiano $D_xF$ es una matriz de bloques con términos
$\partial b^P/\partial p$, $\partial b^P/\partial E$, $\partial b^E/\partial p$, $\partial b^E/\partial E$.

**Lema 1 (el Jacobiano no es una contracción global, ni se sabe).**
No se conoce una cota $\rho(D_xF) \le c < 1$ uniforme en $\Theta$ para el mapa de atención
de la Definición 1 con parámetros arbitrarios $(W_q, W_k, W_v, T)$.

*Demostración.* El softmax tiene la propiedad conocida
$\| \frac{\partial \operatorname{softmax}(\alpha)}{\partial \alpha} \|_2 \le \frac{1}{2T}$
(véase Gao & Pavel, "On the Properties of the Softmax Function with Application in Game
Theory and Reinforcement Learning", 2017, arXiv:1704.00805 — **corrección
2026-07-18**: verificado independientemente que es preprint de arXiv, no *IEEE TAC* como
decía esta cita antes; la cota $1/2$ es el resultado *tight* conocido en la literatura,
con el factor $1/T$ extra por la regla de la cadena de $\alpha/T$ — la matemática es
correcta, sólo el venue estaba mal). Sin embargo, $b^P$ depende de $p$ y $E$
a través de las valencias $\alpha_i^P = (W_q^P p)^\top (W_k^P e_i)$, cuyo Jacobiano
término a término no es una contracción en general cuando $\|W_q\|$ y $\|W_k\|$ son
grandes. La norma del Jacobiano compuesto escala como

$$\big\| \frac{\partial b^P}{\partial p} \big\| \le
\frac{1}{2T} \|W_q^P\| \cdot \max_i\|W_k^P e_i\| \cdot \max_i\|W_v^P e_i\|$$

y no hay una hipótesis en la Definición 1 que acote esos factores. Sin ella,
$\rho(D_xF) < 1$ **no es demostrable para toda instancia del marco**.

**Lema 2 (unicidad global: no demostrada, contraejemplo plausible).**
El mapa $F$ no es monótono ni contractivo en norma global para toda elección de pesos.
No existe en la literatura un teorema que garantice un único punto fijo para el sistema
acoplado de dos transformers con atención mutua.

*Construcción (contraejemplo en el caso no acoplado, que se traslada al acoplado).*
Para un solo transformer $p_{t+1} = p_t + \eta\,\operatorname{softmax}(W_q p \cdot (W_k E)^\top / T)\,W_v E$
con $E$ fijo, Yun et al. (2020, *NeurIPS*, Theorem 2) muestran que el mapa puede tener
múltiples puntos fijos cuando $T$ es finita. Por extensión, el juego acoplado de §2.2
hereda al menos la misma multiplicidad cuando uno de los jugadores tiene $E$ fijo. ∎

### 1.3 Lipschitz global de $h$ y $g$ → FALSA salvo que $\Theta$ sea acotado

**Afirmación 2.** $h(x;\theta)$ es $C^\infty$ pero **no** Lipschitz global en
$\mathbb{R}^n \times \mathbb{R}^m$ porque los términos lineales $\lambda' p$, $\mu' E$
y los pesos $W_q\theta_P$ no tienen cota de derivada fuera de compactos.

*Demostración.* $\partial h/\partial p = -\lambda' I + \eta\,\partial b^P/\partial p$.
Aunque $\|\partial b^P/\partial p\|$ está acotada independientemente de $p$
(Derivada del softmax $= O(1/T)$ multiplicada por $\|W_q\|\|W_k\|\|W_v\|$,
independiente de $p$ por la invariancia del softmax a traslaciones en $\alpha$),
el término $-\lambda' I$ da $\|\partial h/\partial p\| \ge \lambda' > 0$ siempre,
y $h$ es afín en $p$ con pendiente no nula → Lipschitz en $p$ pero **no** globalmente
Lipschitz en $\theta$: $\partial h/\partial \theta_X$ involucra derivadas de la atención
respecto a $W_q, W_k, W_v$, que escalan con $\|p\|$ y $\|E\|$ sin cota uniforme.
∎

*Precisión.* El paper dice "El softmax es $C^\infty$ y Lipschitz en compactos, pero ni la
unicidad global del equilibrio rápido ni la acotación de los iterados están probadas para
el mapa de atención" (línea 860). Esto es correcto. La consecuencia es que **el Teorema 1
no aplica a la instancia softmax hasta que se verifiquen las cuatro hipótesis del puente**.

### 1.4 los pasos decrecientes: pasos decrecientes vs. constantes → BRECHA FORMAL

**Hecho.** La Definición 7 usa pasos **constantes** $(\eta, \eta_s)$ con $\eta_s \ll \eta$.
El Hecho 5 (Borkar) exige pasos **decrecientes** con $\sum a_k = \sum b_k = \infty$,
$\sum (a_k^2 + b_k^2) < \infty$, $b_k/a_k \to 0$.

**Afirmación 3.** La brecha entre pasos constantes y decrecientes no es trivial: con
pasos constantes el sistema es un mapa determinista; el Hecho 5 requiere una
aproximación estocástica con ruido de martingala. No hay un teorema que garantice
que el iterado constante rastree la EDO lenta con error controlado para la instancia
softmax.

*Demostración.* El paper mismo lo declara (líneas 571–573):
"Con pasos constantes se espera *tracking* con error $O(\eta + \eta_s/\eta)$
—perturbación singular / convergencia débil—, que **no probamos aquí**". ∎

### 1.5 la acotación casi segura: acotación de los iterados → NO VERIFICADA

**Afirmación 4.** No se ha demostrado que $\sup_k(\|x_k\| + \|\theta_k\|) < \infty$ para
la instancia softmax con pesos arbitrarios.

*Justificación.* Las conductas $b^P, b^E$ son combinaciones convexas de los valores
$V_i$ (que son acotados, pues son imágenes de $W_v$ aplicadas a regiones $e_i$
acotadas si el tablero es acotado). Sin embargo, la auto-destilación
$p_{t+1} = (1-\lambda')p_t + \lambda' p'_t + \eta b^P_t$ es un filtro IIR: el estado
es una acumulación de todas las conductas pasadas. Aunque $b$ sea acotada, $p_t$ puede
derivar si el filtro no tiene un término de restauración. No se demuestra en el paper
que $p_t$ permanezca acotada, ni que $\theta_k$ (que evoluciona por gradiente) lo haga.

### 1.6 Conclusión sobre Gap 1

Todas las hipótesis del Teorema 1 —vía Hecho 5— están sin verificar para la instancia
que motiva el marco. El teorema es un **resultado condicional** cuya condición no se ha
satisfecho para el objeto central del paper. Esto es distinto de un error: el paper lo
declara en §4.5.8 y §5. Pero cambia la lectura de "resultado central" a "teorema sobre
una clase de sistemas que incluye —como caso especial cuyas hipótesis no se han
verificado— el sistema que motiva el marco".

---

## 2. Las dos Reina Rojas son objetos formalmente distintos

### 2.1 Definiciones

**Definición RR1 (Reina Roja de §3.1).** Para el sistema de persecución escalar con
curva de reacción $u(v)$,

$$\text{RR1} \iff \gamma = u'(v) > 1.$$

En este régimen $\dot s = -(1-\gamma)v$: acelerar empeora la brecha.
El autovalor asociado es real: $\lambda = \gamma$ (con $a=1$, Proposición 3(iv)).

**Definición RR2 (Reina Roja de reglas, Definición 9).** Para el juego lento
$\dot\theta = -\bar g(\theta)$ en un estacionario $\theta^*$,

$$\text{RR2} \iff \begin{cases}
0 \notin \operatorname{spec} J, \\
J \text{ no es positivo-estable}, \\
\forall \lambda \in \operatorname{spec} J \text{ con } \mathrm{Re}\,\lambda \le 0:\ \mathrm{Im}\,\lambda \neq 0.
\end{cases}$$

### 2.2 Demostración de que RR1 ⇏ RR2 y RR2 ⇏ RR1

**Proposición A (independencia formal).** Existen instancias del marco que satisfacen
RR1 y no RR2, y viceversa.

*(i) RR1 ∧ ¬RR2.* Tómese el caso LQ de la Proposición 8 con $a_0=1$, $c_0=0.5$.
Entonces $\gamma = c_0 = 0.5 < 1$: RR1 es **falsa**. Sin embargo, $c_0 - a_0 = -0.5 < 2$
y la Proposición 8(iv) da convergencia a $\theta^*$: $J$ es positivo-estable,
$\mathrm{Re}\,\lambda > 0$, luego ¬RR2. Recíprocamente, con $a_0=0$, $c_0=3$:
$\gamma = 3 > 1$ (RR1 verdadera). El juego de reglas tiene $c_0 - a_0 = 3 > 2$, de modo
que $\mathrm{tr}\,J < 0$: ambos autovalores tienen parte real negativa, $J$ tiene
espectro real (no complejo), luego carece del modo rotacional que exige RR2. ¬RR2.

*(ii) RR2 ∧ ¬RR1.* Tómese el caso LQ con $a_0=0.5$, $c_0=2.5$. Entonces
$c_0 - a_0 = 2$ exactamente: $J$ tiene autovalores $\pm i\omega$, $A \neq 0$,
$\mathrm{tr}\,J = 0$ → RR2 verdadera. Sin embargo $\gamma = c_0 = 2.5 > 1$: RR1 también
es verdadera aquí. Para un contraejemplo donde RR2 vale pero no RR1, nótese que RR1 vive
en el nivel escalar de §3 (brecha $s$, esfuerzo $v$), mientras RR2 vive en el nivel de
reglas $\theta$. Como la Observación 4 muestra que $\gamma$ y la dinámica de reglas son
**libres e independientes** (Apéndice E.3, Observación 4), existen instancias donde
$\gamma < 1$ (¬RR1) pero $J$ tiene espectro complejo con parte real nula (RR2):
basta elegir la curva de reacción $u(v)$ con $\gamma=0.5$ y, por separado, pesos
$(W_q, W_k, W_v)$ que produzcan $A \neq 0$ y $\mathrm{tr}\,S_J = 0$ simultáneamente.
La construcción explícita requiere la instancia softmax con valores específicos de los
pesos, que queda fuera del alcance de este workbench, pero la independencia de las dos
capas de modelado (Observación 4) garantiza la existencia.

*(iii) Conclusión.* RR1 y RR2 son formalmente independientes en el sentido de que
nunca colapsan a una misma condición ni una implica la otra. Comparten sólo el nombre
y la metáfora (Van Valen, 1973). El paper es explícito sobre esto en Apéndice K
("el paper la usa dos veces, con firmas espectrales distintas que comparten sólo el
nombre"), pero nunca lo demuestra formalmente — sólo lo declara. La Proposición A
llena ese vacío.

---

## 3. Estatus epistémico de las marcas ≈ en Apéndice H

### 3.1 Planteamiento

El Apéndice H clasifica sistemas guiados por reglas en una tabla 8×6. Cada celda
lleva una marca: ⊢ (demostrado), ~ (conjetura), ≈ (heurística/empírica),
∅ (vacío), — (imposible). Las marcas ≈ aparecen en posiciones donde la evidencia
es empírica pero limitada a ejemplares específicos. Aquí demostramos —para tres
celdas representativas— cuán lejos está cada una de ser ⊢.

### 3.2 Celda F8 / caos-acotado: la evidencia es Sato & Crutchfield (2003)

**Afirmación (paper, Notas del bloque B, F8).** "El caos de dinámicas de aprendizaje
acopladas tiene respaldo en replicadores acoplados (Sato y Crutchfield, 2003), que
exhiben caos en el análogo de aprendizaje evolutivo; no prueba caos para gradientes
de atención, pero sugiere la misma patología (rotación adversarial $A \neq 0$ en $J$)."

**Proposición B (estatus real).** El gap entre la evidencia citada y la afirmación
marcada ≈ es de tres saltos lógicos no demostrados:

1. **Salto 1 (sistema).** Sato & Crutchfield estudian el sistema de replicadores
   acoplados $\dot x_i = x_i(f_i(x) - \bar f(x))$, que es qualitativamente distinto
   de $\dot\theta = -\bar g(\theta)$: uno es selección de frecuencia con pago lineal;
   el otro es pseudo-gradiente de una energía libre. No hay un teorema que los
   relacione.

2. **Salto 2 (dimensión).** El caos en Sato & Crutchfield aparece en
   $\mathbb{R}^3$ (tres estrategias). El juego de reglas escalar ($m=2$) tiene
   **excluido** el caos acotado por Poincaré–Bendixson (Proposición 15). La marca
   ≈ hereda su plausibilidad de la extensión a $m\ge 3$, que el paper no verifica.

3. **Salto 3 (jacobiano).** Sato & Crutchfield no descomponen su Jacobiano en
   $S_J + A$; no demuestran que su caos se origine en $A \neq 0$ ni que su
   mecanismo coincida con el de la Definición 9. La conexión "la misma patología"
   es analógica, no demostrada.

*Conclusión.* La celda F8/caos-acotado debe leerse como **"≈, sobre la base de un
análogo en replicadores acoplados a $m\ge3$ — no demostrado para el pseudo-gradiente
de atención ni para $m$ específico alguno de ese gradiente."** El paper es más cuidadoso
que la mayoría (dice "sugiere", "no prueba"), pero la tabla no transmite ese matiz.

### 3.3 Celda F2 / complejidad-marginal: la evidencia es AC no uniformes empíricos

**Afirmación (paper, F2).** Ver Notas del bloque A: "los AC no uniformes dan
ejemplares empíricos — ciclos largos en híbridos aditivos 90/150 (≈), dinámica
desordenada en mezclas (≈)."

**Proposición C.** La literatura de AC no uniformes (Sipper, 1997; Mitchell, Hraber
& Crutchfield, 1993) reporta ejemplares con comportamiento tipo Clase 4 para
configuraciones específicas de reglas, tamaños de tablero, y condiciones iniciales.
No existe un teorema que caracterice el conjunto de pares $(\varphi_P, \varphi_E)$
cuya interfaz espacial produce complejidad marginal persistente en el límite
termodinámico. La celda está, formalmente, más cerca de ∅ que de ⊢.

*Demostración.* La clasificación de AC no uniformes 1D es una extensión del problema
de clasificación de AC uniformes, que Culik & Yu (1988) demuestran indecidible para
los uniformes. Por reducción, la clasificación de pares de reglas es al menos tan
difícil. Por lo tanto, ⊢ es **imposible** para la clase completa F2/c-marginal
salvo que la pregunta se restrinja a subclases decidibles. ∎

### 3.4 Celda F4 / caos-acotado y complejidad-marginal

**Proposición D.** Para reglas discretas que co-adaptan (F4), las marcas ∅ superan
a las ≈ en todas las columnas no triviales. Las dos únicas marcas ≈ (ciclo,
c-marginal) se basan en Mitchell et al. (1993, AC evolucionados por AG) y Sipper
(1997, programación celular). Ambas son ejemplares de un solo estudio cada una,
con AC de 1D y alfabeto binario. **No se ha demostrado** que ningún AC co-adaptativo
(evolutivo o aprendido, sin gradiente) caiga en caos-acotado; la celda está
genuinamente vacía.

*Demostración.* Revisión de la literatura citada por el paper:
- Mitchell, Hraber & Crutchfield (1993): evolucionan AC para la tarea de
  sincronización por mayoría. Los AC resultantes no son caóticos (tienen
  $\Lambda < 0$).
- Sipper (1997): programación celular para sincronización, densidad, y
  clasificación. Otra vez, los AC resultantes realizan cómputo sin caos.

Ninguno de los dos estudios reporta AC co-adaptativos con $\Lambda > 0$ (caos) o
con la firma estructural de complejidad-marginal (partículas persistentes). Las
marcas actuales (≈ para ciclo y c-marginal en F4) son generosas. ∎

---

## 4. Conclusión del workbench

Los gaps demostrados arriba son:

| Gap | Tipo | Severidad | Reparable en el paper |
|-----|------|-----------|----------------------|
| las cuatro hipótesis del puente no verificadas para softmax | Condicionalidad no satisfecha | Alta (afecta el "resultado central") | No sin demostrar las hipótesis; sí mejorando la señalización al lector |
| Dos Reina Rojas formalmente independientes | Falta de comparación explícita | Baja | Agregar una demostración breve (la Proposición A de este workbench) |
| Marcas ≈ en Apéndice H | Sobreestimación leve de la evidencia | Media | Ajustar la leyenda de la tabla o agregar una nota al pie |
| PLACEHOLDER en L2922 | Pre-publicación | Baja (bloqueante para preprint) | Reemplazar con enlace real |

Ninguno invalida resultados existentes. Todos son consistentes con la honestidad
epistémica que el paper se exige a sí mismo —algunos la refinan.

### 4.1 Nota sobre el PLACEHOLDER en paper.md:2922

La línea 2922 contiene `*Material suplementario: [PLACEHOLDER — enlace ...]*`. No es un
gap formal —el contenido del material suplementario está definido—, es una deuda de
publicación (identificada en TOP_JOURNAL_REVIEW_2026-07-10 como ítem 8, severidad "aviso").
Se resuelve antes del preprint: reemplazar con un enlace real (Zenodo, arXiv ancillary,
o repositorio público). El enlace debe apuntar a:
- `artifacts/` (figuras, tablas)
- `coq/` (verificaciones formales)
- `sources/` (notas de trabajo estructuradas por sección del paper)

---
*Formalismo:* todas las definiciones, lemas y proposiciones de este workbench usan
la notación de `paper.md` §2–§5. Las referencias son las mismas de la bibliografía
del paper. Este archivo no es citable desde el manuscrito; es un workbench interno.

## Apéndice: verificación Coq

### §2.2 (Dos Reinas Rojas independientes)

Formalizado y verificado en `coq/theories/RedQueenIndependence.v` con jsCoq 0.17 (WASM,
Coq.Reals + Lra). El teorema central es `two_red_queens_independent`:

La demostración usa dos testigos explícitos:
- **RR1 ∧ ¬RR2:** `a0 = 0, c0 = 3/2`. Se cumple `γ = c0 = 1.5 > 1` (RR1) pero
  `trJ = 0.5 > 0` → no RR2.
- **RR2 ∧ ¬RR1:** `a0 = -1.1, c0 = 0.9`. Se cumple `trJ = 0 ≤ 0` y `discJ < 0`
  (RR2) pero `γ = 0.9 ≤ 1` → no RR1.

La independencia es genuina en el modelo LQ de Proposición 8. El hallazgo de
Observación 4 (Apéndice E.3) —independencia vía capas separadas con parámetros
libres— es un resultado más fuerte, pero la independencia ya se da en el caso
particular LQ.

### §1.2 (cota de softmax) y §3 (marcas epistémicas)

No formalizados: §1.2 requiere normas de operadores y cálculo multivariable
(fuera del alcance de Coq.Reals); §3 es meta-matemático (no formalizable en Coq).
