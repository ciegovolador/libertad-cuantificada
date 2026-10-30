src: derivación propia + verificación Coq (parcial)
title: Lectura anti-atada $W_v=-\mu W_q^\top W_k$ — qué cierra de la estabilidad rápida, qué le hace a $\Sigma/A/S_J$, y por qué la Proposición 7 no se toca
o/: Claude Code (sesión 2026-08-01)

# Lectura anti-atada: la estabilidad rápida, $\Sigma/A/S_J$, y Reina Roja rotacional

**Disparador.** Candidato de sesión para cerrar la estabilidad rápida sin cambiar núcleo (Apéndice K.2)
ni cableado (Apéndice K.3): atar el valor a la estructura consulta/clave con signo
**negativo**, $W_v := -\mu\,W_q^{\top}W_k$ con $\mu>0$, en vez de dejarlo libre. El
obstáculo declarado era la Observación 3 ($\nabla_{W_v}\mathcal{F}\equiv0$), que obliga a
**redefinir** $W_v$ como dependiente y por lo tanto a reducir el espacio de reglas a
$\theta=(W_q,W_k)$ — con impacto potencial sobre el Lema 1, $\Sigma$, $A$ y todo
§4.5.5 / Apéndice L.

**Estado de cada afirmación de este archivo, marcado explícitamente:**
**[COQ]** verificado mecánicamente · **[DER]** álgebra derivada aquí, *no* verificada ·
**[ABIERTO]** no resuelto.

---

## 1. La identidad de gradiente (base del candidato) — [DER]

Con $c_j := W_q^{\top}W_k e_j \in \mathbb{R}^{d}$ (usa $d=d_p$ de la Definición 1, que
hace $W_q^{\top}W_k \in \mathbb{R}^{d\times d_e}$ dimensionalmente compatible con $W_v$) y
$$\Psi(p) := T\ln Z(p), \qquad Z(p)=\sum_j e^{\alpha_j/T}, \quad \alpha_j = p^{\top}c_j,$$
se tiene $\nabla_p\Psi = \sum_j w_j c_j$. Bajo la atadura negativa $V_j = W_ve_j = -\mu c_j$:
$$b(p) = \sum_j w_j V_j = -\mu\,\nabla_p\Psi(p),$$
y la recursión aditiva **real** de la Definición 1 pasa a ser descenso de gradiente exacto
sobre $\Psi$:
$$p_{t+1} = p_t - \eta\mu\,\nabla_p\Psi(p_t).$$
$\Psi$ es *log-sum-exp* de funciones lineales de $p$: convexa, con
$\nabla^2_p\Psi = \tfrac1T\mathrm{Cov}_w(c,c)\succeq 0$.

## 2. Qué cierra de la estabilidad rápida, y qué NO — corrección importante al enunciado optimista

Convexidad **no basta**. Los tres pedazos de la estabilidad rápida necesitan exactamente esto: — [DER]

| Pieza de la estabilidad rápida | Bajo la atadura negativa | Condición extra necesaria |
|---|---|---|
| Existencia de $x^*$ | $\nabla\Psi(p)=\sum_jw_jc_j \in \mathrm{conv}\{c_j\}$; hay cero **sólo si** $0$ está en el interior | $0\in\mathrm{int}\,\mathrm{conv}\{c_j\}_{j=1}^{R}$ (⇒ $\Psi$ coerciva) |
| Unicidad | $\Psi$ estrictamente convexa $\iff$ $\{c_j\}$ genera afínmente $\mathbb{R}^d$ | ya implicada por la anterior (exige $R\ge d+1$) |
| $\rho(D_pF)<1$ | autovalores $1-\eta\mu\sigma_i$, $\sigma_i=\mathrm{spec}(\tfrac1T\mathrm{Cov}_w(c))$ | $\eta\mu\,\lambda_{\max}<2$; $\lambda_{\max}$ acotado uniformemente por Popoviciu, $\le\tfrac{1}{4T}\max_{ij}\|c_i-c_j\|^2$ |

**Con esas dos condiciones (una geométrica, una de paso), la estabilidad rápida se cierra globalmente para
la capa rápida de UN agente, con *softmax* real y recursión aditiva real** — que es
precisamente el escenario donde Observación 5 la probó **falsa**. Ninguna de las dos
rutas existentes (K.2 linealiza el núcleo; K.3 amortigua el cableado) logra eso.

**Pero la estabilidad rápida del Teorema 1 es sobre el estado conjunto $x=(p,p',E,E')$** (Definición 6).
Bajo la atadura cada bloque desciende su **propia** $\Psi_X$, pero el campo conjunto es un
**pseudo-gradiente** (dos funciones distintas), no el gradiente de una sola función:
convexidad de cada $\Psi_X$ **no** da estabilidad global del sistema acoplado. — [ABIERTO]

> **Alcance honesto.** La atadura negativa cierra la estabilidad rápida para la capa rápida **de un
> agente**; para el juego rápido a dos agentes queda abierta, por el mismo motivo
> estructural (pseudo-gradiente) que hace no simétrico a $J$ en la capa lenta.

## 3. Consistencia con lo ya probado en el paper — [COQ] + [DER]

- **Observación 5 ($R=2$, $C_\pm=\pm1$, escalar).** La atadura da $V_\pm = -\mu W_q C_\pm$,
  o sea $V_+=-\mu W_q < V_-=+\mu W_q$ (para $\mu W_q>0$): cae **exactamente** en la rama
  estable $V_+<V_-$ de Observación 5, y satisface su condición de existencia
  $|V_++V_-|=0<|V_+-V_-|=2\mu W_q$. La atadura **anula el contraejemplo** de Observación 5.
- **Observación 6 ($R$ general).** $\mathrm{Cov}_w(V,C)=-\mu W_q\,\mathrm{Var}_w(C)\le0$:
  la atadura **fuerza estructuralmente** el signo que Observación 6 sólo enuncia como
  condición a verificar. Esto es lo verificado en Coq (§5).
- **Autoatención pura $V=C$** (§4.5.10, Hopfield): $\mathrm{Cov}=\mathrm{Var}\ge0$, nunca
  atractor. La atadura negativa es su espejo exacto.

## 4. El costo interpretativo, que hay que declarar — [DER]

$\mathcal{F}_P=-\ln Z_P$ y $\Psi_P=T\ln Z_P$ ⇒ $\mathcal{F}_P = -\Psi_P/T$. Entonces
$$b^P = -\mu\nabla_p\Psi_P = +\mu T\,\nabla_p\mathcal{F}_P.$$
La capa rápida **asciende** su propia energía libre: se aleja de las regiones de valencia
alta. La atadura *positiva* $W_v=+\mu W_q^{\top}W_k$ sí desciende $\mathcal{F}$
(minimización de sorpresa, lectura de Friston del Apéndice C) y es **exactamente el caso
repulsor**. La dicotomía es real y no es un artefacto de la derivación:

> **Dinámica rápida que minimiza sorpresa ⟹ realimentación positiva ⟹ repele.
> Dinámica rápida estable ⟹ evita la valencia alta.**

Es la misma cosa que Observación 6 ya dice ($\mathrm{Cov}_w(V,C)<0$), leída como
enunciado sobre conducta en vez de sobre un signo. La atadura negativa no es un truco:
es la **forma cerrada, a $R$ y $d$ generales, de la condición de covarianza negativa**.

## 5. Verificación en Coq — [COQ]

`coq/theories/FluctuationDissipation.v` (apéndice al final de la sección, 2026-08-01).
Instancia escalar, misma que el resto del archivo. Nuevos resultados, **0 `Admitted`**:

| Nombre | Enunciado |
|---|---|
| `weight_pos` | $w_i>0$ |
| `sum_f_R0_nonneg` | sumas de términos $\ge0$ son $\ge0$ |
| `VarV_nonneg` | $\mathrm{Var}_w(V)\ge0$ |
| `anti_tied_read_fdr_is_negative_dispersion` | $C_i=-\kappa V_i \Rightarrow \mathrm{Cov}_w(V,C)=-\kappa\,\mathrm{Var}_w(V)$ |
| `anti_tied_read_unit` | caso $\kappa=1$: $\mathrm{Cov}_w(V,C)=-\mathrm{Var}_w(V)$ — espejo exacto de `tied_read_fdr_is_edge_dispersion` |
| `anti_tied_read_covariance_nonpos` | $\kappa\ge0 \Rightarrow \mathrm{Cov}_w(V,C)\le0$ |
| `anti_tied_read_local_stability` | encadena con `local_stability_from_negative_covariance`: $\kappa>0$, $\mathrm{Var}_w(V)>0$, $\eta\kappa\mathrm{Var}_w(V)<2T$ $\Rightarrow$ $\lvert 1+\eta\,\mathrm{Cov}_w(V,C)/T\rvert<1$ |

Salida real de `./check.sh theories/FluctuationDissipation.v`: código de salida **0**,
cero líneas `[Error]`/`[Exception]`/`Aborted`, cero `Admitted` en el archivo. (Un
`nra` falló en el primer intento — "Cannot find witness" — y se reemplazó por pasos
explícitos; el chequeador sí detecta fallos, no es un sello vacío.)

**Alcance de lo verificado:** el **signo** de la respuesta lineal y la estabilidad
**local** de un punto fijo **dado**, para $R$ general, caso escalar. **No** verifica
existencia, unicidad ni estabilidad global — los dos tercios restantes de la estabilidad rápida, que en
§2 quedan reducidos a la condición geométrica $0\in\mathrm{int}\,\mathrm{conv}\{c_j\}$
pero **sin mecanizar**.

---

## 6. Proposición 7 (§4.5.6): **no se toca**. Respuesta definitiva: opción (a) — [DER]

La Proposición 7 es un **ejemplo autónomo del armazón abstracto de la Definición 6**, no
una instancia de la parametrización $(W_q,W_k,W_v)$ de la Definición 1 reducida a
escalares. Cinco evidencias, todas del texto actual:

1. **La capa rápida es otra.** Prop 7 usa $x_P^{t+1}=\alpha_{\text{fast}}x_E^t+\theta_P$ — el
   juego **afín** de la Proposición 2, con $\theta$ como término independiente. No es
   $p_{t+1}=p_t+\eta b_t$ con $b=\mathrm{softmax}(\cdot)V$. No hay *softmax*, no hay
   pesos, no hay regiones.
2. **Las energías libres son otras.** $\mathcal{F}_P=\tfrac12(x_P^+-x_E)^2$: sorpresa
   gaussiana. El propio preámbulo de §4.5.6 lo dice literalmente: *"el análogo LQ de
   $-\ln Z$, **no la instancia softmax**, que no es cerrada"*.
3. **La dimensión no cierra.** Si Prop 7 fuese Definición 1 con $d=d_p=d_e=1$, entonces
   $\theta_X=(W_q^X,W_k^X,W_v^X)\in\mathbb{R}^3$, no $\theta_X\in\mathbb{R}$. Y
   $\theta_X$ entraría por $\alpha_j$ y por $V_j$, no como sesgo aditivo.
4. **No hay $W_v$ en Prop 7.** No hay nada que atar. La Observación 12(a) lo confirma
   desde otro ángulo: en LQ las conductas $b^P,b^E$ del §2 son **escalares**
   ($\Lambda^2(\mathbb{R}^1)=0$), es decir la lectura de campo del §2 en LQ es degenerada.
5. **El paper las declara independientes.** §4.5.5: *"Tres rutas **independientes**
   cierran la estabilidad rápida ... el caso LQ ... lo cierra dando las reglas como término independiente
   de un juego afín ya resuelto"*, junto a K.2 y K.3, que son instancias distintas.

**Conclusión.** Atar $W_v$ en el caso general de atención **no afecta en absoluto** a la
Proposición 7: no comparten espacio de reglas, ni capa rápida, ni objetivos. La
Proposición 7 sobrevive **sin una línea de álgebra nueva**. Lo que sí cambia es el
*estatus relativo*: la atadura sería una **cuarta ruta** de cierre de la estabilidad rápida, y a diferencia
del LQ (que cambia la capa rápida) y de K.2/K.3 (que cambian núcleo o cableado), es la
única que conserva *softmax* real **y** recursión aditiva real.

---

## 7. $\Sigma$, $A$, $S_J$ bajo $\theta=(W_q,W_k)$ — [DER]

> **CORRECCIÓN 2026-09-24 — las conclusiones de §7.3 y §7.4 no se siguen de $\Sigma\neq0$.**
> $\bar g(\theta)=g(x^\star(\theta),\theta)$ es una **composición**, así que
> $$J=D_\theta\bar g=\nabla^2_{\theta\theta}\mathcal F+\underbrace{\nabla^2_{\theta x}\mathcal F\cdot D_\theta x^\star}_{\Sigma\ \text{de §7.2}}.$$
> Esta sección calcula **sólo** $\Sigma$. El término directo falta, y resulta ser exactamente
> $-\Sigma$: medido por diferencias finitas, los dos valen entre $3$ y $129$ por separado y
> suman $\le10^{-8}$. El total es **cero**, no meramente singular.
>
> Por lo tanto: §7.3 («sin atadura, $J$ es SIEMPRE singular») es cierto pero muy débil —$J=0$—;
> y §7.4 («bajo la atadura $A$ sobrevive y se vuelve más interpretable») **no se sigue**: si
> $J=0$ su parte antisimétrica también es cero. La razón de fondo está en
> `juego-lento-congelado-en-el-equilibrio-2026-09-24.md` y mecanizada en
> `coq/theories/SlowRuleGameFrozenAtFastEquilibrium.v`: en todo punto fijo de $F$ con $W_v$
> inyectiva, $\bar g\equiv0$.
>
> Lo que **sí** sobrevive de esta sección es §7.1, y reforzado: que $\mathcal F=-\ln Z$ no
> dependa de $W_v$ no es una curiosidad de la atadura — es la causa raíz de que todo el juego
> lento se congele. La salvedad que §7.1 pone entre paréntesis (un objetivo de error de
> predicción completo sí generaría términos cruzados) es el arreglo real.


### 7.1 El chain rule por la atadura **no** produce términos cruzados nuevos en $\nabla_\theta\mathcal{F}_X$

Contrariamente a lo esperado. Razón: $\mathcal{F}_X=-\ln Z_X$ **nunca dependió de $W_v$**
(es el contenido de la Observación 3 / G.7: "$Z_X$ no contiene $W_v^X$"). Sustituir
$W_v=-\mu W_q^{\top}W_k$ dentro de $\mathcal{F}_X$ es sustituir en un argumento que no
aparece. Por lo tanto:
$$H^{\text{atado}} = H\big|_{\text{filas/columnas }W_v\text{ borradas}}, \qquad
G^{\text{atado}} = G\big|_{\text{filas }W_v\text{ borradas}}.$$
Ni un término nuevo. (Salvedad: esto depende de que el objetivo lento sea $-\ln Z$. Con un
objetivo de error de predicción completo — el que la propia Observación 3 declara como
"otro objetivo" — la atadura **sí** generaría términos cruzados $W_q$–$W_k$.)

### 7.2 Lo que sí cambia es $D_\theta x^*$, y ahí está todo

$F$ **sí** depende de $W_v$ (la conducta $b=\sum_jw_jW_ve_j$ está literalmente en el mapa
rápido). Con la atadura, por regla de la cadena,
$$D_{W_q}F^{\text{atado}} = D_{W_q}F^{\text{libre}} \;-\;\mu\,D_{W_v}F\cdot\partial_{W_q}\!\big(W_q^{\top}W_k\big),$$
e igual para $W_k$. Es decir: la información que vivía en la **columna $W_v$** de
$\Sigma=G\,(I-D_xF)^{-1}D_\theta F$ **no se pierde: se pliega dentro de las columnas
$(W_q,W_k)$**. $\Sigma^{\text{atado}}$ es una matriz $m_{qk}\times m_{qk}$ con entradas
estrictamente más ricas que el menor $(W_q,W_k)$ de $\Sigma^{\text{libre}}$.

### 7.3 El hallazgo que va en la dirección **opuesta** a la temida: sin atadura, $J$ es SIEMPRE singular

Estructura de $J$ en la instancia de atención con $W_v$ libre:

- $\bar g_X = \nabla_{\theta_X}\mathcal{F}_X$ tiene componente $W_v^X$ **idénticamente
  nula** sobre todo $\Theta_0$ (Observación 3). Una función idénticamente nula tiene todas
  sus derivadas nulas ⇒ **la banda de filas $W_v$ de $J=D\bar g$ es cero**.
- La banda de **columnas** $W_v$ **no** es cero: $J_{\cdot,W_v}=G\,(I-D_xF)^{-1}D_{W_v}F$
  y $D_{W_v}F\neq0$.

Luego $J=\begin{pmatrix} J_{qk,qk} & J_{qk,v}\\ 0 & 0\end{pmatrix}$ y
$$\mathrm{rank}\,J \le m-m_v \;\Longrightarrow\; 0\in\mathrm{spec}\,J \text{ con multiplicidad}\ge m_v.$$

**Consecuencia:** la **Definición 8 exige $0\notin\mathrm{spec}\,J$**. Por lo tanto, en la
instancia de atención *softmax* con $\theta_X=(W_q^X,W_k^X,W_v^X)$ y objetivo $-\ln Z$,
**el régimen Reina Roja rotacional es estructuralmente inalcanzable** — no por falta de
rotación, sino por la degeneración forzada que introduce la coordenada inerte $W_v$.
(El paper exhibe RR-rotacional sólo en LQ, Proposición 7(v), donde no hay $W_v$; es
consistente, pero la imposibilidad en el caso de atención no está declarada en §4.5.)

Nota lateral: esa misma banda "filas cero / columnas no nulas" es **puramente
antisimétrica**, así que parte de $\|A\|$ en el caso libre era un artefacto de arrastrar
una coordenada que el flujo lento nunca mueve.

### 7.4 Bajo la atadura, $A$ sobrevive — y se vuelve *más* interpretable

Con $\theta=(W_q,W_k)$ desaparecen las filas cero: $J^{\text{atado}}$ **puede** ser no
degenerado, que es justo lo que la Definición 8 pide. Y $A$ no se anula: ordenando
$x=(p,E)$, $\theta=(\theta_P,\theta_E)$, con $c:=\eta\mu T$,
$$D_\theta F=\begin{pmatrix} c\,G_{PP}^{\top} & 0\\ 0 & c\,G_{EE}^{\top}\end{pmatrix},
\qquad
G=\begin{pmatrix} G_{PP} & G_{PE}\\ G_{EP} & G_{EE}\end{pmatrix},$$
donde $G_{PP}=\nabla^2_{\theta_P p}\mathcal{F}_P$, $G_{EE}=\nabla^2_{\theta_E E}\mathcal{F}_E$,
$G_{PE}=\nabla^2_{\theta_P E}\mathcal{F}_P$, $G_{EP}=\nabla^2_{\theta_E p}\mathcal{F}_E$.
La relación de transposición $D_\theta F = c\,G_{\text{diag}}^{\top}$ es **exacta en los
bloques propios** (es la atadura: $F_p=p+\eta\mu T\nabla_p\mathcal{F}_P$) y **falla en los
cruzados** ($D_{\theta_P}F_E=0$ mientras $G_{PE}\neq0$). Por lo tanto, con
$K:=(I-D_xF)^{-1}$:

$$\Sigma^{\text{atado}} = c\,G\,K\,G_{\text{diag}}^{\top}, \qquad
A=\tfrac12\big(\Sigma-\Sigma^{\top}\big) = \tfrac{c}{2}\big(G K G_{\text{diag}}^{\top} - G_{\text{diag}} K^{\top} G^{\top}\big).$$

Si (y sólo si) $G_{PE}=G_{EP}=0$ **y** $K=K^{\top}$, se tiene $A=0$. Ambas fallan en el
modelo real: $G_{PE},G_{EP}\neq0$ es **literalmente la atención mutua** (Definición 6: *"la
dependencia en el otro jugador entra por el estado $x$: esa es la atención mutua, y es lo
que acopla el juego lento"*), y $K$ no es simétrica porque
$D_xF=I+c\big(\begin{smallmatrix}\nabla^2_{pp}\mathcal{F}_P&\nabla^2_{pE}\mathcal{F}_P\\ \nabla^2_{Ep}\mathcal{F}_E&\nabla^2_{EE}\mathcal{F}_E\end{smallmatrix}\big)$
mezcla **dos** funciones distintas ($\mathcal{F}_P\neq\mathcal{F}_E$) fuera de la diagonal.

> **Resultado de compatibilidad.** Bajo la atadura negativa, **toda** la parte
> antisimétrica $A$ proviene de (i) los bloques cruzados de $G$ — atención mutua — y (ii)
> la asimetría de $D_xF$ — objetivos distintos. Es un refinamiento exacto de la
> Proposición 10(i) ("$A$ es retroalimentación pura") un nivel más fino: bajo la atadura,
> $A$ es **adversariedad pura**. La atadura **no** cambia el carácter de $A$ ni lo anula.

### 7.5 Veredicto sobre el trade-off planteado

**No hay trade-off: la atadura no cuesta la Reina Roja rotacional, la habilita.** El
"riesgo" identificado en el planteo (que reducir $\theta$ rompiera §4.5.5/Apéndice L)
resulta invertido: con $W_v$ libre, la Definición 8 era **inalcanzable** en la instancia
de atención por degeneración de $J$; al eliminar la coordenada inerte, $J$ deja de estar
forzado a ser singular. Lo que sí desaparece es una contribución **espuria** a $\|A\|$.

**Lo que sí cuesta la atadura**, y hay que declararlo:
1. $\Theta$ se achica: $\theta=(W_q,W_k)$, y $W_v$ deja de ser un dato libre del marco
   (Observación 11, Apéndice M, apoya explícitamente la independencia libre de $W_v$ —
   ese argumento habría que reescribirlo).
2. La conducta se vuelve evitativa (§4), no aproximativa.
3. Las fórmulas del Lema 1(i) y de la Proposición 10 no cambian de **forma**, pero sus
   ingredientes $D_\theta F$ sí (§7.2): cualquier cálculo numérico previo de $\Sigma$
   habría que rehacerlo. La Proposición 10 en sí, siendo abstracta ($J=H+\Sigma$,
   $A=\tfrac12(\Sigma-\Sigma^{\top})$), **sobrevive intacta**.

---

## 8. Qué queda abierto

- **[ABIERTO]** la estabilidad rápida global para el sistema rápido **acoplado a dos agentes** bajo la
  atadura (pseudo-gradiente, no gradiente). §2.
- **[ABIERTO]** $A\neq0$ genéricamente bajo la atadura: no hay razón estructural para que
  se anule (§7.4), pero falta una **instancia explícita** con $A\neq0$ y $J$ no degenerado
  — el análogo de `TwoPlayerZeroDiagonalInstance.v` para este caso.
- **[ABIERTO]** Mecanizar la condición $0\in\mathrm{int}\,\mathrm{conv}\{c_j\}$ y la
  convergencia global del descenso sobre $\Psi$ (§2). Nada de eso está en Coq.
- **[ABIERTO]** Si el objetivo lento se cambia a error de predicción (para que $W_v$
  aprenda, la alternativa que Observación 3 declara), la atadura genera términos cruzados
  $W_q$–$W_k$ (§7.1) y todo §7 hay que rehacerlo.
- **[ABIERTO/PARA EL PAPER]** La singularidad estructural de $J$ con $W_v$ libre (§7.3) es
  independiente de la atadura y afecta a §4.5.5 **tal como está hoy**. Merece verificación
  adversarial antes de tocar el paper.
