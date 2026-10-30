src: intento de demostración (Claude Code, cierre de un hueco encontrado en el audit de
  2026-08-27 sobre `sources/action-plan-deep-review-2026-08-24.md`)
title: Cerrar `cocoercive_gradient`/`monotone_gradient` (Observación 11, ambas ramas) desde
  el Hessiano concreto de φ, reusando el teorema espectral real general que cerró
  Proposición 14(iv)
o/: Claude Code (sesión 2026-08-27)

# Contexto: el hueco exacto

`coq/theories/BaillonHaddadSatiatedConvergence.v` cierra Observación 11 (rama saciada
`c<0` y rama expansiva `c>0`) **condicional** a dos hipótesis importadas, no derivadas:

- `cocoercive_gradient` (rama `c<0`): la cocoercividad de Baillon–Haddad (1977,
  doi:10.1007/BF03007664) de `\nabla\varphi`, `\varphi(p):=\ln Z(W_qp)`.
- `monotone_gradient` (rama `c>0`): monotonía elemental de `\nabla\varphi` (más débil, sin
  constante `L`).

El propio header del archivo dice por qué: la prueba clásica de Baillon–Haddad integra la
cota del Hessiano a lo largo de un segmento — maquinaria que el proyecto no tenía. Esa
maquinaria SÍ existe ahora (`coq/theories/JacobianSegmentIntegralBound.v`, cerrado
2026-08-24 para un hueco estructuralmente idéntico en `DampedWiringKMConvergence.v`), pero
nadie conectó las dos cosas — encontrado en el audit "full project research"
2026-08-27 (ver `TODOS.md`, entrada del mismo día).

`sources/umbral-rapido-lento-cierre-regimen-saciado.md` (Lema 4, líneas ~165-173) YA tiene
la fórmula concreta del Hessiano: `\nabla^2\varphi(p)=W_q^\top\mathrm{Cov}_{w(p)}(C,C)W_q/T^2`,
ya mecanizada como cota de **forma cuadrática** (`hessian_smooth`/`hessian_qform_le`,
`coq/theories_native/OperatorNormAttention.v`, sección `HessianSmoothness`, cerrado
2026-08-08): `0\le\langle x,\nabla^2\varphi(p)x\rangle\le L\|x\|^2` para todo `x`, con
`L=\|W_q\|_{op}^2\|W_k\|_{op}^2R_E^2/T^2`.

**Lo que falta, con precisión, no en general sino exactamente**: pasar de la cota de forma
cuadrática (Rayleigh) `\langle x,Ax\rangle\le L\|x\|^2` a la cota de norma de operador al
cuadrado `\|Ax\|^2\le L\langle x,Ax\rangle` — la desigualdad "cruzada" que Baillon–Haddad
necesita para el término `\|\nabla\varphi(x)-\nabla\varphi(y)\|^2` de la cocoercividad
(ver §2 abajo). Para una matriz simétrica general esto es, esencialmente, el teorema
espectral (`t^2\le Lt` para `t\in[0,L]`, aplicado autovalor por autovalor) — exactamente el
tipo de maquinaria que este proyecto marcó "pared estructural, no intentada" en varios
lugares... **hasta el 2026-08-24**, cuando se cerró para un problema totalmente distinto
(Proposición 14(iv), autovalores de una matriz antisimétrica) construyendo, como
subproducto necesario, `coq/theories_native/RealSpectralInduction.v`'s
`real_spectral_theorem`: **para CUALQUIER matriz real simétrica, dimensión general,
existe una diagonalización ortogonal explícita** (`B*B^T=1`, `B*S*B^T=diag Dg`). Esa
herramienta general nunca se reusó fuera de Proposición 14(iv) — este documento es esa
reutilización.

# 1. La pieza genérica: `qform_sq_le_qform`

**Enunciado.** Sea `A` una matriz real simétrica, dimensión `n`, `L\ge0`, tal que
`0\le\langle y,Ay\rangle\le L\|y\|^2` para todo `y` (cota de Rayleigh, PSD + acotada por
`L`). Entonces `\|Ax\|^2\le L\langle x,Ax\rangle` para todo `x`.

**Demostración (usa `real_spectral_theorem`, sin nueva maquinaria espectral).** Sea
`B,Dg` la diagonalización: `B*B^\top=1`, `B*A*B^\top=\mathrm{diag}(Dg)`, luego
`A=B^\top*\mathrm{diag}(Dg)*B` (multiplicando ambos lados por `B^\top`/`B` y usando que
`B` ortogonal ⟹ `B^\top*B=1` también). Sea `y:=Bx`. La hipótesis de Rayleigh, aplicada a
`y':=B^\top e_i` (la fila `i` de `B`, vía la propia diagonalización) da, para cada
coordenada `i`: `0\le Dg_i\le L` (el autovalor `i`-ésimo cae dentro del rango permitido —
consecuencia directa y elemental de instanciar la hipótesis en la base ortonormal que `B`
ya construye, sin definir "autovalor" de cero: `Dg_i` ES por construcción el valor
`\langle e_i, (B*A*B^\top) e_i\rangle`). Entonces, coordenada a coordenada de `y=Bx`:
`\|Ax\|^2=\|B^\top\mathrm{diag}(Dg)y\|^2=\|\mathrm{diag}(Dg)y\|^2` (`B^\top` ortogonal
preserva norma) `=\sum_iDg_i^2y_i^2`, y `\langle x,Ax\rangle=\langle y,\mathrm{diag}(Dg)y\rangle=\sum_iDg_iy_i^2`.
Como `0\le Dg_i\le L` para cada `i`: `Dg_i^2\le L\cdot Dg_i` (hecho escalar elemental,
`t(L-t)\ge0` en `[0,L]`), así que `\sum_iDg_i^2y_i^2\le L\sum_iDg_iy_i^2`, exactamente
`\|Ax\|^2\le L\langle x,Ax\rangle`. $\blacksquare$

Esto es **puro álgebra + el teorema espectral ya construido** — ningún paso nuevo de
teoría espectral, sólo instanciación. Diseño deliberado: en vez de intentar (de nuevo) una
prueba "sin autovalores" vía Cauchy-Schwarz directo sobre la representación de
`\mathrm{Cov}_w(C,C)` como suma de rango 1 —que también parece factible en principio, mismo
estilo que `weighted_cauchy_schwarz`/`opnorm2_le_cov`, pero exige una desigualdad de
Cauchy-Schwarz **vectorial** nueva y no trivial (`\|\sum w_ja_jd_j\|^2\le(\sum
w_ja_j^2)(\sum w_j\|d_j\|^2)`)—, la ruta espectral reusa una inversión ya pagada por el
proyecto (Proposición 14(iv)) y es estrictamente más corta.

# 2. De `qform_sq_le_qform` a la cocoercividad: el paso de integración de segmento

Con `A:=\nabla^2\varphi(p)` (simétrica — `\mathrm{Cov}_w(C,C)` es simétrica por
construcción, y `W_q^\top(\cdot)W_q` preserva simetría) y `L` del Lema 4, la Parte 1 da,
para **cada punto `p` fijo**: `\|\nabla^2\varphi(p)v\|^2\le L\langle
v,\nabla^2\varphi(p)v\rangle` para todo `v`. Esto es puntual — falta integrarlo a lo largo
del segmento `[x,y]` para obtener la cocoercividad ENTRE `x` e `y`:

1. **TFC vectorial** (`Proposicion20PrincipioC.v`'s `vector_TFC`, ya cerrado): con
   `\mathrm{Hbar}:=\int_0^1\nabla^2\varphi(\mathrm{seg}(t))\,dt`, `\nabla\varphi(y)-
   \nabla\varphi(x)=\mathrm{Hbar}\cdot(y-x)`.
2. **Forma cuadrática conmuta con la integral** (técnica ya usada por
   `JacobianSegmentIntegralBound.v`'s `sum_integrable_gen`/`sum_integral_eq_gen` — sumas
   finitas a través de `RiemannInt`): `\langle v,\mathrm{Hbar}v\rangle=\int_0^1\langle
   v,\nabla^2\varphi(\mathrm{seg}(t))v\rangle\,dt`.
3. **La cota puntual (Parte 1) integrada**: `\int_0^1\|\nabla^2\varphi(\mathrm{seg}(t))v\|^2dt
   \le L\int_0^1\langle v,\nabla^2\varphi(\mathrm{seg}(t))v\rangle dt = L\langle
   v,\mathrm{Hbar}v\rangle` (monotonía de la integral sobre la cota puntual de la Parte 1,
   técnica ya usada en `nsqFi_le_nsq_z`/`integral_nsqFi_le_nsq_z` de
   `JacobianSegmentIntegralBound.v`).
4. **`\|\mathrm{Hbar}v\|^2\le\int_0^1\|\nabla^2\varphi(\mathrm{seg}(t))v\|^2dt`** — la
   MISMA desigualdad de polarización que prueba `gammabar_opnorm2_le`
   (`JacobianSegmentIntegralBound.v`, `nsq_w_le_integral_nsqFi`), reutilizable literalmente
   (es una propiedad de "norma al cuadrado del promedio integral ≤ promedio integral de la
   norma al cuadrado", no depende de la hipótesis `opnorm2_le` de ese archivo, sólo de que
   el integrando sea una familia de imágenes lineales de un `z` fijo — aquí `z:=v`).

Encadenando 4→3: `\|\mathrm{Hbar}v\|^2\le L\langle v,\mathrm{Hbar}v\rangle`, es decir, con
`v:=y-x` y `\mathrm{Hbar}(y-x)=\nabla\varphi(y)-\nabla\varphi(x)` (paso 1):
$$\|\nabla\varphi(y)-\nabla\varphi(x)\|^2\le L\langle y-x,\nabla\varphi(y)-\nabla\varphi(x)\rangle,$$
que es exactamente la cocoercividad de Baillon–Haddad, constante `1/L`. **`monotone_gradient`
es un caso especial más simple**: sólo necesita `\langle
y-x,\nabla\varphi(y)-\nabla\varphi(x)\rangle\ge0`, que sigue de PSD puntual (paso 2 con la
hipótesis `\langle v,\nabla^2\varphi(p)v\rangle\ge0` en vez de la cota superior) integrada
— **no necesita la Parte 1 (el teorema espectral) en absoluto**, sólo pasos 1–2 de esta
sección.

# 3. Plan de mecanización, dos pistas

**Pista A — `monotone_gradient`, WASM, hoy.** Sólo necesita: portar `Hess`/`CCov`/
`qform_CCov` (la parte NO-negativa, no la cota `L`) a la convención `Coq.Reals` de
`coq/theories/` (mismo técnica que `AttentionNonExpansiveGeneralDim.v` ya usó para portar
`OperatorNormAttention.v`), más los pasos 1–2 de §2 (TFC vectorial + forma cuadrática a
través de la integral) — reusa `vector_TFC` y el patrón `sum_integrable_gen` de
`JacobianSegmentIntegralBound.v` directamente. Cero maquinaria nueva más allá de
composición. Bajo riesgo.

**Pista B — `cocoercive_gradient`, native primero.** La Parte 1
(`qform_sq_le_qform`, usa `real_spectral_theorem`) se construye y verifica en
`coq/theories_native/` (requiere mathcomp, no compila bajo `check.sh`/WASM — mismo estatus
que el resto del bloque espectral de Proposición 14(iv)). Una vez verificada nativamente,
§2 completo (pasos 1–4, la integración de segmento) se hace en `coq/theories/` (WASM,
`Coq.Reals`), IMPORTANDO el resultado puntual de la Parte 1 como una constante numérica ya
probada (mismo patrón que este proyecto ya usa para transportar resultados entre los dos
toolchains: la cota se PRUEBA en mathcomp, y su CONSECUENCIA puntual —no la prueba
espectral misma— se re-cita/re-deriva del lado `Coq.Reals` para el punto concreto, exacto
mismo patrón que `AttentionNonExpansiveGeneralDim.v` ya usó al portar `OperatorNormAttention.v`
completo en vez de sólo citarlo).

**Estado 2026-08-27, continuación**: la Parte 1 está **cerrada Y especializada** —
`coq/theories_native/OperatorMonotoneFromSpectral.v` (`qform_sq_le_qform`, genérico) más
`coq/theories_native/HessianOperatorMonotone.v` (`Hess_sym`/`Hess_psd`/
`hess_cross_term_le`, especializado al Hessiano real de la atención). Ambos 0 `Admitted`,
`coqc` nativo limpio. Lo que sigue, en orden:

1. **Portar a WASM** (`Coq.Reals`, técnica ya usada por `AttentionNonExpansiveGeneralDim.v`
   para portar todo `OperatorNormAttention.v`): mecánico, bajo riesgo.
2. **Expresar `Hess` como función genuina del punto `p` del segmento** — hasta ahora `w`
   (los pesos *softmax*) es un parámetro de sección FIJO, no una función de `p`; para que
   `Gamma := Hess(·)` tenga sentido como argumento de `vector_TFC`
   (`Proposicion20PrincipioC.v`), hace falta la fórmula explícita $w_j(p)=e^{\langle
   W_qp,C_j\rangle/T}/Z(p)$ en el lado WASM. Tamaño de este paso **no acotado todavía** —
   es infraestructura nueva, no una aplicación directa de algo ya construido, a diferencia
   de los pasos 1 y 3.
3. **Ensamblar con `vector_TFC` + integral de la forma cuadrática** — más simple que la
   polarización de `JacobianSegmentIntegralBound.v` (sólo hace falta que $\langle
   v,\overline{\mathrm{Hess}}\,v\rangle=\int_0^1\langle v,\mathrm{Hess}(\mathrm{seg}\,t)\,
   v\rangle\,dt$ vía el mismo combinador `sum_integrable_gen`/`sum_integral_eq_gen`, más
   monotonía de la integral —RiemannInt_P19—, sin necesitar la desigualdad de
   polarización que la cota de norma sí exige).

# 4. Qué NO cierra esto

- **`unique_minimizer_is_fixed_point`** (existencia del minimizador único de `φ`) sigue
  sin tocar — Lemas 2–3 de `umbral-rapido-lento-cierre-regimen-saciado.md` no están
  mecanizados (coercividad + convexidad estricta ⟹ existencia/unicidad; necesita
  compacidad de conjuntos de subnivel, fuera de este documento).
- **Brouwer/Opial mismos** (`opial_convergence` en `BaillonHaddadSatiatedConvergence.v`)
  siguen citados como hipótesis clásicas, sin cambios.
- Este documento NO toca `DampedWiringKMConvergence.v`'s `jacobian_bound_implies_nonexpansive`
  (el Jacobiano de la propia atención *softmax*, no el de `φ`) — ese sigue exigiendo
  diferenciar la *softmax*, el hueco genuino y ya señalado en otras partes del proyecto,
  sin relación con este documento (`\nabla^2\varphi` SÍ tiene fórmula concreta porque `φ`
  no involucra la salida completa de la atención, sólo `\ln Z`).
> **Actualización 2026-10-29.** `opial_convergence`, `unique_minimizer_is_fixed_point` y `satiated_branch_converges` ya no existen. La Observación 11(a) entera —existencia, unicidad y convergencia geométrica— está demostrada sin Opial y sin suponer el minimizador en `coq/theories/Observacion11FixedPointExists.v` (`observacion11_a`): existencia por Banach sobre la retracción radial a una bola más coercividad en su borde, convergencia por cocoercividad más monotonía fuerte en bolas.

# 5. Estado 2026-08-27, tarde — dónde queda `cocoercive_gradient` exactamente, y un atajo
   encontrado (no ejecutado)

Con `SatiatedGradientMonotone.v`/`SatiatedMonotoneGradientDischarge.v`/
`SatiatedBranchExpansive.v` cerrando `monotone_gradient` (rama `c>0`) de punta a punta, y
`SatiatedHessianPointwiseBound.v` cerrando el Rayleigh completo puntual (`0<=Susc'(t)<=L`),
lo que falta para `cocoercive_gradient` (rama `c<0`) es precisamente:
$$\langle\nabla\varphi(y)-\nabla\varphi(x),y-x\rangle\ge\frac1L\|\nabla\varphi(y)-\nabla\varphi(x)\|^2.$$
El lado izquierdo ya está cerrado (`monotone_gradient_discharged`, sin el factor `1/L`). El
lado derecho exige $\|\Delta\mathrm{grad}\|^2$ — la norma del vector COMPLETO
$\nabla\varphi(y)-\nabla\varphi(x)\in\mathbb R^d$, no sólo su componente a lo largo de
$u:=y-x$ (que es todo lo que `Susc` mide). Esto es un objeto genuinamente distinto —
$\langle\Delta\mathrm{grad},u\rangle$ (ya cerrado) puede ser mucho más chico que
$\|\Delta\mathrm{grad}\|\cdot\|u\|$ si $\Delta\mathrm{grad}$ no es paralelo a $u$.

**El atajo encontrado, verificado a mano, no implementado**: en vez de construir el
Jacobiano matricial completo y `vector_TFC` (la ruta "pesada" que este documento venía
proponiendo desde el §3), generalizar `Susc` a un vector de prueba `w` LIBRE, no atado a
`u` (`Susc` actual usa `w:=W_qu`, atado a la dirección del segmento). Concretamente:
$$\mathrm{Susc}_w(t):=\frac{\langle w,\bar C(\mathrm{alongu}\,x\,u\,t)\rangle}T
=\frac1T\sum_jw_j(t)\langle w,C_j\rangle,$$
con la MISMA prueba de derivabilidad que `Susc_deriv` (el ingrediente real,
`weight_along_deriv`, no depende en absoluto de qué vector de prueba multiplica los pesos
después — sólo depende de cómo cambian los pesos con `t`, que sigue atado a `u`, la
dirección del segmento). La derivada resulta ser una COVARIANZA cruzada, no una varianza:
$$\mathrm{Susc}_w'(t)=\frac1T\,\mathrm{Cov}_{w(t)}\big(\tilde C,\langle w,C\rangle\big),
\qquad\tilde C_j:=\langle W_qu,C_j\rangle$$
(la misma `Ctilde` de siempre, atada a `u`). Por Cauchy-Schwarz (la MISMA construcción sin
división que `dotv_cauchy_schwarz` de `SatiatedHessianPointwiseBound.v`, aplicada ahora al
producto interno ponderado $\langle\cdot,\cdot\rangle_{w(t)}$ en vez de al euclídeo),
$$|\mathrm{Susc}_w'(t)|\le\frac1T\sqrt{\mathrm{Var}_{w(t)}(\tilde C)\cdot\mathrm{Var}_{w(t)}(\langle
w,C\rangle)}\le\frac1T\sqrt{L\|u\|^2\cdot L'\|w\|^2}$$
usando `Susc_deriv_le` para el primer factor (ya cerrado) y la MISMA técnica para el
segundo (nueva, pero mecánica: `Var_w(\langle w,C\rangle)\le(\text{bound sobre }R_E^2)\cdot
\|w\|^2`, sin ningún `W_q` de por medio esta vez —`w` es libre, no pasa por `W_q`—, así que
es Cauchy-Schwarz DIRECTO sobre $C_j$, más simple que `Susc_deriv_le`, no `hq`). Integrando
en `t` y tomando `w:=\Delta\mathrm{grad}` mismo (el vector cuya norma se quiere acotar) da
$$\langle\Delta\mathrm{grad},\Delta\mathrm{grad}\rangle=\|\Delta\mathrm{grad}\|^2\cdot T
\le\sqrt{L\|u\|^2\cdot L'\|\Delta\mathrm{grad}\|^2}$$
(salvo constantes exactas a re-derivar con cuidado), que tras despejar da exactamente la
cota de Lipschitz $\|\Delta\mathrm{grad}\|\le C\|u\|$ —y de ahí, combinada con
`monotone_gradient_discharged`, la cocoercividad misma vía el argumento estándar
$\theta$-promediado que `sources/umbral-rapido-lento-cierre-regimen-saciado.md` §4 ya usa
en prosa—.

**Por qué no se implementó todavía, dicho con precisión**: (a) usar `w:=\Delta\mathrm{grad}`
dentro de la propia prueba es una elección circular en la ESCRITURA de la demostración
(hay que introducirlo como un `w` genérico primero, probar el lema para `w` arbitrario, y
recién AL FINAL instanciar `w:=\Delta\mathrm{grad}` — mecánico pero exige que toda la
cadena `Susc_w`/`Susc_w_deriv`/`Susc_w_deriv_le` se escriba genérica en `w`, no fue
intentado); (b) la integración en `t` (de la cota puntual `|Susc_w'(t)|\le\ldots` a la
diferencia `Susc_w(1)-Susc_w(0)`) necesita el mismo tipo de argumento de monotonía/1D que
`susc_nondecreasing` ya usa (`derive_increasing_interv_var`), pero aplicado a una función
que NO es monótona esta vez (`Susc_w'` cambia de signo) — hace falta la VERSIÓN de valor
absoluto/Lipschitz de ese lema (`Coq.Reals.MVT`, probablemente `derive_increasing_interv`
combinado con su espejo para `-Susc_w`, o una cota directa vía integral si `RiemannInt` se
trae de vuelta) — no verificado que compile, sólo derivado a mano. Tamaño estimado:
comparable a `SatiatedHessianPointwiseBound.v` (una lema de Cauchy-Schwarz nueva) más
`SatiatedGradientMonotone.v` (la parte de derivada + monotonía/Lipschitz 1D) — es decir,
dos piezas ya construidas una vez, generalizadas, no investigación nueva, pero tampoco un
añadido corto. Próxima sesión: empezar por la versión genérica-en-`w` de `Susc`, verificar
la fórmula de la derivada primero (más barato, similar a `Susc_deriv`), y sólo después
atacar la integración 1D con signo variable.

## §6. Estado 2026-08-27, más tarde — implementado, y el gap real que tenía el plan

Todo lo que §5 pedía se construyó y verificó en `coq/theories/SatiatedCocoercivity.v`
(0 `Admitted`, `check.sh` código 0): `weighted_cauchy_schwarz_gen` ((a) de §5, Cauchy-Schwarz
ponderada sin división), `Susc_w`/`Susc_w_deriv` (la versión genérica en `w`, misma
construcción que `Susc_deriv`), `Susc_w_deriv_signed_bound` (la cota firmada — resultó
necesitar `sqrt`, no la ruta sin raíz cuadrada que se esperaba, porque pasar de una cota
al cuadrado a una cota con signo pasa necesariamente por una raíz en algún punto), y
`susc_w_lipschitz` (la integración 1D con signo variable de (b) — resuelta aplicando
`derive_increasing_interv_var` DOS VECES, a `Susc_w \mp M\cdot t` — cada una de signo fijo
por construcción — en vez de necesitar una variante de MVT genuinamente nueva, como se
temía).

**El plan tenía un hueco real, descubierto sólo al intentar el paso final** (fijar
`w:=\Delta\mathrm{grad}` y combinar con `monotone_gradient_discharged`): eso NO da
cocoercividad. `susc_w_lipschitz` acota `\langle w,\bar C(y)-\bar C(x)\rangle`; la
cocoercividad necesita `\langle\Delta\mathrm{grad},y-x\rangle` acotado por ABAJO por
`\langle\Delta\mathrm{grad},\Delta\mathrm{grad}\rangle/L` — son cantidades distintas,
relacionadas por un paso adjunto `Wq^\top` adicional que cambia cuál vector se eleva al
cuadrado; no son intercambiables por sustitución directa. La ruta correcta (Baillon–Haddad,
argumento "$g$ minimizada en $x$") necesita el LEMA DE DESCENSO en su lugar: integrar la
cota superior del Hessiano de `Susc_deriv_le` (ya probada, dirección general) a lo largo
del segmento para acotar $\varphi(y)-\varphi(x)-\langle\nabla\varphi(x),y-x\rangle$ mismo,
y de ahí el truco estándar — un argumento integral 1D genuinamente distinto (y más difícil)
del atajo algebraico de `Susc_w`, no intentado en este archivo.

Lo que sí quedó, como pieza reutilizable propia: `susc_w_lipschitz_pair_bound` — para
CUALQUIER vector de prueba `w`, `\langle w,\bar C(y)-\bar C(x)\rangle/T` está acotado por
la misma `M`. Contenido nuevo real, sin depender de `cocoercive_gradient`. La hipótesis
`cocoercive_gradient` sigue importada como clásica en `BaillonHaddadSatiatedConvergence.v`.
Próximo intento, si lo hay: la ruta del lema de descenso arriba, reusando `Susc_deriv_le`
(ya probada) en vez de `Susc_w`.

## §7. Cerrado, mismo día — el lema de descenso, construido y verificado

El "próximo intento" de §6 se hizo el mismo día: `coq/theories/SatiatedDescentLemma.v`,
0 `Admitted`, `check.sh` código 0, 494 líneas, 21 lemas/teoremas. `cocoercive_gradient` queda
cerrada, contenido matemático completo, para el campo real de este proyecto.

La observación que lo destrabó: `phi(p):=ln(Zpartvec p)` — el propio log-sum-exp del campo —
tiene a `Susc p0 u t0` (ya construida) EXACTAMENTE como su derivada direccional a lo largo de
`alongu p0 u` (`phi_along_deriv`, regla de la cadena ordinaria vía `Zpart_along_deriv`+`ln`,
nada matemáticamente nuevo). Eso convierte `Susc_deriv_nonneg`/`Susc_deriv_le` (ya probadas)
en convexidad y suavidad de `phi` a lo largo de cada línea — exactamente lo que pide el lema
de descenso.

La cadena: `susc_pointwise_lower`/`susc_pointwise_upper` extienden esas cotas ya probadas a
cada `t\in[0,1]` puntualmente (vía `derive_increasing_interv_var` en el subintervalo `[0,t]`,
no sólo `[0,1]`); `descent_lower`/`descent_upper` las integran SIN `RiemannInt` (el truco
"función lineal-más-cuadrática desplazada", el mismo `derive_increasing_interv_var` aplicado a
`phi(alongu p0 u t)-Susc(0)t\mp(L/2)t^2` — evita el `vector_TFC`/integral-de-segmento que este
mismo archivo señaló como necesario en pases anteriores); `bregman_sharp` aplica el truco
clásico "`g` minimizada en `x`" en el punto auxiliar `w:=b-(1/L)\Delta\mathrm{grad}` (la
identidad algebraica de `g:=phi-\langle\nabla\phi(a),\cdot\rangle`, nunca construida como
objeto Coq) para agudizar la cota `\ge0` a `\ge\|\Delta\mathrm{grad}\|^2/(2L)`;
`satiated_cocoercive` suma esa cota en `(x,y)` y `(y,x)` para la forma EXACTA que
`cocoercive_gradient` pide.

**Alcance honesto, igual que la rama `c>0`**: prueba el contenido matemático exacto, dimensión
y número de regiones generales — no reemplaza literalmente la `Hypothesis` de
`BaillonHaddadSatiatedConvergence.v` (reorganizar ese archivo para tomar `grad`/`L` como
parámetros sigue pendiente, la misma conexión mecánica menor ya señalada para la rama `c>0`).
