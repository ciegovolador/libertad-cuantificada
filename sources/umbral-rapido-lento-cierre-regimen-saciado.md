src: intento de demostración (Claude Code, ataque directo a la estabilidad rápida)
title: Cierre de la estabilidad rápida para la recursión aditiva real — el régimen "saciado" (tied-gradient, Observación 6bis, c<0), más la razón exacta por la que "η chico" no alcanza en general
o/: Claude Code (sesión 2026-08-06)

# Ataque a la estabilidad rápida: ¿contrae el mapa `F(x;θ)=x+η·b(x;θ)` mismo, sin dañar wiring ni núcleo?

**Veredicto por adelantado.** Parcialmente cerrado. La respuesta a la pregunta central del
encargo —¿existe un umbral honesto de `η` que haga a `F` mismo (sin el amortiguamiento de
Krasnoselskii-Mann de K.3) una contracción global?— es **sí, pero sólo dentro de una
subclase estructural genuina** del campo de la Definición 1: la lectura "saciada" de la
Observación 6bis (`V_i = cW_q^\top C_i`, `c<0`, ya nombrada en el paper). Ahí `F` es,
literalmente, un paso de descenso de gradiente sobre una función convexa —y un paso de
descenso de gradiente con `η` bajo el umbral estándar `2/L` **ya es**, por una identidad
algebraica elemental, una iteración de Krasnoselskii-Mann del propio Teorema de Opial que
K.3 usa: no hace falta cablear el amortiguamiento a mano, lo trae puesto la convexidad. Para
el campo **libre** (`V` no ligado a `C`), en cambio, se muestra que ningún umbral de `η`
puede funcionar — es la misma obstrucción de signo de la Observación 5, generalizada aquí a
`R` y `d` cualesquiera dentro de la propia familia saciada (rama `c>0`, "refuerzo" en vez de
"saciedad"): expansividad estricta para **todo** `η,T>0`, sin excepción. El caso
verdaderamente libre (`V_i` arbitrarios, sin ninguna relación con `C_i`) queda abierto —ver
§5 para el diagnóstico exacto de por qué la vía de este documento no lo alcanza.

---

## 0. Notación y lo que se reutiliza sin reprobar

Se usa la Definición 1 del paper tal cual: campo `(p,\{e_i\},W_q,W_k,W_v,T)`,
`N=W_qp\in\mathbb R^d`, `C_i=W_ke_i`, `V_i=W_ve_i`, `\alpha_i=\langle N,C_i\rangle`,
`w_i=e^{\alpha_i/T}/Z`, `b=\sum_iw_iV_i`, `p_{t+1}=p_t+\eta b(p_t)`, `d=d_p` (Wq cuadrada
`d\times d`). Se reutilizan, citadas, tres piezas ya demostradas en el proyecto:

1. **Identidad de fluctuación-disipación** (Apéndice C del paper): `\partial b/\partial
   N=(1/T)\mathrm{Cov}_w(V,C)`, válida para `R,d` generales, con
   `\mathrm{Cov}_w(V,C):=\sum_iw_iV_iC_i^\top-b\langle C\rangle_w^\top`. Se usa aquí también
   su corolario trivial con `V:=C` (sustitución directa en la misma identidad, no una
   derivación nueva): `\partial\bar C/\partial N=(1/T)\mathrm{Cov}_w(C,C)`, con
   `\bar C(N):=\sum_iw_iC_i`.
2. **Observación 6bis** (nombre de cuando se escribió esta nota — hoy es **Observación 8**,
   `manuscript/paper.md` ~línea 3050, tras la renumeración de 2026-08-07, STYLE_GUIDE §XVI):
   con `V_i:=AC_i` para todo `i`,
   `\mathrm{rank}(W_q)=\mathrm{rank}(W_k)=d`, el campo rápido `b` es gradiente en `p`
   (`b=\nabla_p\Psi`) **si y sólo si** `A=cW_q^\top` para un único escalar `c`, y entonces
   `\Psi=cT\ln Z`; `c<0` "sacia la valencia atendida en vez de reforzarla". Esta nota parte
   exactamente de esa rama `c<0`, que el paper nombra pero no explota dinámicamente.
3. **La cota de norma de operador de K.3**, ya mecanizada en
   `coq/theories_native/OperatorNormAttention.v` (`opnorm2_le_cov`, `varv_centered_le`):
   para cualquier `w` en el símplex y cualquier familia centrada `u_j=We_j`, `\mathrm{Var}_w(u)\le\|W\|_{op}^2R_E^2`
   con `R_E:=\max_j\|e_j\|`. Se instancia aquí con `u=C` (el caso auto-covarianza,
   `v=c=C` en el archivo Coq), que ya está formalizado ahí — no es un caso nuevo, es la
   misma prueba con las dos familias iguales. **La cota de suavidad completa del Lema 4
   (el Hessiano `W_q^\top\mathrm{Cov}_w(C,C)W_q/T^2` y su acotación por
   `L=\|W_q\|_{op}^2\|W_k\|_{op}^2R_E^2/T^2`) también está mecanizada desde 2026-08-08**:
   sección `HessianSmoothness` del mismo archivo, teoremas `hessian_smooth` (enunciado
   exacto del Lema 4) y `hessian_qform_le` (forma cruzada `T^2x^\top\nabla^2\varphi\,x\le
   \|W_q\|_{op}^2\|W_k\|_{op}^2R_E^2\|x\|^2` sin divisiones).

Nada de lo anterior se reprueba; lo nuevo empieza en §1.

## 1. Por qué "`η` chico" no puede ser la respuesta *en general*

Antes de construir el caso positivo, vale la pena precisar —porque decide qué subclase hay
que buscar— exactamente **por qué** un umbral de `η` no puede cerrar la estabilidad rápida para el campo
libre. En un punto fijo `p^\*` (`b(p^\*)=0`), `D_xF(p^\*)=I+\eta\,D_pb(p^\*)`, y por
fluctuación-disipación `D_pb(p^\*)=(1/T)\mathrm{Cov}_w(V,C)W_q`. Para `R=2` (Observación
5/K.23, corregido 2026-08-19 — decía "G.20", número obsoleto tras la renumeración de
2026-08-07), esto es escalar: `F'(p^\*)=1+\eta\,s`, `s\propto(V_+-V_-)`. El signo de `s` es un
dato del campo (`V_+,V_-`), **no** algo que `\eta` pueda mover: si `s>0` (caso
`V_+>V_-`, que incluye la única instancia resuelta en forma cerrada del paper, el denoiser
`V_+=1,V_-=-1`), entonces `F'(p^\*)=1+\eta s>1` para *todo* `\eta>0` sin excepción —
mecanizado en `coq/theories/HopfieldResidualInstability.v`
(`repels_from_zero`: `|F_{\text{residual}}(p)|>|p|` para todo `p\neq0`, todo `\eta,T>0`). El
umbral que sí existe (Observación 6, K.13, corregido 2026-08-19 — decía "G.22":
`0<\eta<-2T/\mathrm{Cov}_w(V,C)`) sólo aparece
cuando el signo **ya** es favorable (`\mathrm{Cov}_w(V,C)<0`); `\eta` nunca genera ese signo,
sólo explota uno que ya estaba. Esto es exactamente el obstáculo estructural: la
estructura residual `x_{t+1}=x_t+\eta b(x_t)` hace que el Jacobiano `D_xF=I+\eta D_pb`
**nunca** pueda cruzar de vuelta hacia el disco unidad si `D_pb` empuja en la dirección
mala — no hay manera de que `\eta` arregle un signo. Por eso la única vía honesta es exigir,
como condición sobre el campo (no sobre `\eta`), que ese signo sea favorable **en todas
partes**, no sólo en el punto fijo — lo cual es exactamente monotonía/disipatividad global
de `b`, la vía de operadores monótonos que el propio paper prescribe en §5, ítem 1b. La
Observación 6bis da, dentro de esa vía, el único caso del paper donde esa monotonía global
es demostrable sin más hipótesis que las suyas: cuando `b` es (proporcional a) un gradiente
de una función **convexa**. Ahí la "dirección favorable en todas partes" deja de ser una
hipótesis añadida y pasa a ser una consecuencia de la convexidad. Ese es el objeto de §2–§4.

## 2. El régimen saciado: `b` es un paso de descenso de gradiente literal

> **Definición (instancia saciada).** Un campo de la Definición 1 es **saciado** si
> `\mathrm{rank}(W_q)=\mathrm{rank}(W_k)=d` y existe `c<0` con `V_i=cW_q^\top C_i` para todo
> `i=1,\dots,R` (es decir, `W_v=cW_q^\top W_k` sobre el generado de `\{e_i\}`).

> **Lema 1 (descenso de gradiente exacto).** En una instancia saciada, con
> `\varphi(p):=\ln Z(W_qp)=\ln\sum_i\exp(\langle W_qp,C_i\rangle/T)`, la recursión de la
> Definición 1 es exactamente
> $$p_{t+1}=p_t-\eta_{\mathrm{eff}}\,\nabla\varphi(p_t),\qquad \eta_{\mathrm{eff}}:=\eta\,|c|\,T>0.$$

*Demostración.* Por la Observación 6bis, `b=\nabla_p\Psi` con `\Psi=cT\ln Z=cT\varphi`, así
que `b=cT\nabla\varphi`. Como `c<0`, escribiendo `c=-|c|`: `b=-|c|T\nabla\varphi`, y
`p_{t+1}=p_t+\eta b(p_t)=p_t-\eta|c|T\nabla\varphi(p_t)`. $\blacksquare$

Esto no es una analogía ni una relectura: es la recursión de la Definición 1, sin tocar el
cableado aditivo ni el núcleo *softmax*, evaluada en el subconjunto de campos donde
`W_v=cW_q^\top W_k`. `\varphi` es convexa —es el logarítmico de una suma de exponenciales de
funcionales lineales de `p`, la composición de `\ln\circ\sum\exp` (convexa) con el mapa
lineal `p\mapsto W_qp`, y la composición de convexa con lineal es convexa; de forma
equivalente, por cálculo directo (ver Lema 4 abajo), `\nabla^2\varphi(p)=W_q^\top
\mathrm{Cov}_w(C,C)W_q/T^2\succeq0` en todo punto, porque `\mathrm{Cov}_w(C,C)` es una
covarianza (siempre semidefinida positiva por construcción, sin cómputo) y la conjugación
`W_q^\top(\cdot)W_q` preserva semidefinitud positiva **para cualquier** `W_q`, sin pedirle
signo ni simetría a `W_q`. **Ésta es la razón técnica exacta por la que la lectura ligada
`A=cW_q^\top` de la Observación 6bis —y no la lectura ingenua `V=C` de la "Multiplicidad"
de §4.5.10— es la que permite un argumento global**: en `V=C` puro (`A=I`), el Jacobiano
relevante es `\mathrm{Cov}_w(C,C)W_q`, un producto de una matriz PSD por un `W_q`
*arbitrario a la izquierda pero no a ambos lados*, cuya definitud de signo ya no está
garantizada salvo que `W_q` mismo sea simétrico semidefinido positivo (o la identidad); la
congruencia `W_q^\top(\cdot)W_q` de la lectura transportada es la que hace el signo
incondicional. No se afirma aquí que la claim de "Multiplicidad" (§4.5.10, `V=C`, cualquier
`d`) sea incorrecta — no se revisó su argumento completo—, sólo que el mecanismo que la
sostendría no es el mismo que el de este documento, y conviene no confundirlos.

## 3. Coercividad ⟹ existencia; span afín + `W_q` invertible ⟹ unicidad

> **Lema 2 (coercividad).** Si `0\in\mathrm{int}\big(\mathrm{conv}\{C_1,\dots,C_R\}\big)`,
> entonces existe `\delta>0` (dependiente sólo de `\{C_i\}`) tal que `\varphi(p)\ge
> (\delta/T)\|W_qp\|` para todo `p`; en particular `\varphi(p)\to\infty` si `\|p\|\to\infty` y
> `W_q` es invertible. Como `\varphi` es continua, `\varphi` alcanza un mínimo global en
> `\mathbb R^d`.

*Demostración.* Sea `h(u):=\max_iC_i^\top u` (función soporte de `\mathrm{conv}\{C_i\}`,
positivamente homogénea y continua). Si `0\in\mathrm{int}(\mathrm{conv}\{C_i\})`, entonces
`h(u)>0` para todo `u\neq0`: si `h(u)\le0`, todos los `C_i` viven en el semiespacio cerrado
`\{x:u^\top x\le0\}`, luego `\mathrm{conv}\{C_i\}` también, pero un punto interior de un
conjunto contenido en ese semiespacio no puede tener una bola abierta alrededor —esa bola
contendría el punto `\varepsilon u/\|u\|` con producto `\varepsilon\|u\|>0`—, contradicción
salvo `u=0`. Por homogeneidad y compacidad de la esfera unidad,
`\delta:=\min_{\|u\|=1}h(u)>0`. Para `N=W_qp\neq0`: `\varphi(p)=\ln\sum_i\exp(\langle
N,C_i\rangle/T)\ge\max_i\langle N,C_i\rangle/T=h(N)/T\ge\delta\|N\|/T`. Si `W_q` es
invertible, `\|N\|=\|W_qp\|\ge\sigma_{\min}(W_q)\|p\|\to\infty`. `\varphi` continua y
coerciva en `\mathbb R^d` ⟹ sus conjuntos de subnivel son compactos ⟹ alcanza mínimo.
$\blacksquare$

> **Lema 3 (convexidad estricta ⟹ unicidad).** Si `\{C_i\}_{i=1}^R` **generan afinmente**
> `\mathbb R^d` (equivalentemente, `\mathrm{span}\{C_i-C_j:i,j\}=\mathbb R^d`, lo que exige
> `R\ge d+1`) y `W_q` es invertible, entonces `\mathrm{Cov}_{w(p)}(C,C)\succ0` estrictamente
> para **todo** `p` —no sólo en un punto—, luego `\nabla^2\varphi(p)\succ0` para todo `p`,
> `\varphi` es estrictamente convexa, y su minimizador (si existe) es **único**.

*Demostración.* Para `x\neq0`: `x^\top\mathrm{Cov}_w(C,C)x=\sum_iw_i\langle
x,C_i-\bar C\rangle^2`. Como el *softmax* da `w_i>0` estrictamente para todo `i` y todo
`p` finito (nunca hay ceros exactos), esta suma es `0` sólo si `\langle x,C_i-\bar
C\rangle=0` para **todo** `i`, i.e. `x\perp\mathrm{span}\{C_i-\bar C\}=\mathrm{span}\{C_i-C_j\}`;
por la hipótesis de span afín, eso fuerza `x=0`. Luego `\mathrm{Cov}_{w(p)}(C,C)\succ0` para
todo `p`, uniformemente en el sentido de "en cada punto", con `W_q` invertible:
`x^\top\nabla^2\varphi(p)x=(W_qx)^\top\mathrm{Cov}_w(C,C)(W_qx)/T^2>0` para `x\neq0`. Una
función estrictamente convexa tiene a lo sumo un minimizador: si `p_1\neq p_2` fueran ambos
minimizadores con `\varphi(p_1)=\varphi(p_2)=m`, la convexidad estricta da
`\varphi((p_1+p_2)/2)<m`, contradiciendo que `m` es el mínimo. $\blacksquare$

Nota: la condición del Lema 3 depende sólo de `\{C_i\}=\{W_ke_i\}` y de `W_q`, **no** de `p`
—es una condición de diseño del campo, verificable de antemano, no una hipótesis dinámica—.

## 4. Suavidad global (`L`) y el teorema principal

> **Lema 4 (cota de suavidad, reutiliza K.3).** `\nabla^2\varphi(p)=W_q^\top
> \mathrm{Cov}_{w(p)}(C,C)W_q/T^2` para todo `p` (aplicación directa de la identidad de
> fluctuación-disipación con `V:=C`, §0.1), y
> $$\|\nabla^2\varphi(p)\|_{op}\;\le\;L:=\frac{\|W_q\|_{op}^2\,\|W_k\|_{op}^2\,R_E^2}{T^2}\qquad\text{para todo }p,$$
> por la misma cota `\mathrm{Var}_w(C)\le\|W_k\|_{op}^2R_E^2` que
> `coq/theories_native/OperatorNormAttention.v` mecaniza (`opnorm2_le_cov` +
> `varv_centered_le`, instanciada con las dos familias iguales a `C`), compuesta con
> submultiplicatividad de la norma de operador bajo la conjugación por `W_q`.
> (Mecanizado: `hessian_smooth`/`hessian_qform_le`, sección `HessianSmoothness` del mismo
> archivo, 2026-08-08.)

Con esto, el teorema:

> **Teorema (cierre de la estabilidad rápida, la Lipschitz global de los campos y la acotación casi segura para la instancia saciada).** Sea un campo saciado
> (§2) que además satisface: (i) `0\in\mathrm{int}(\mathrm{conv}\{C_i\})` (Lema 2); (ii)
> `\{C_i\}` genera afinmente `\mathbb R^d` (Lema 3). Sea `L` como en el Lema 4 y
> `$$0<\eta<\eta^\*:=\frac{2}{|c|\,T\,L}=\frac{2T}{|c|\,\|W_q\|_{op}^2\|W_k\|_{op}^2R_E^2}.$$`
> Entonces: **(a)** existe un único `p^\*\in\mathbb R^d` con `b(p^\*)=0`; **(b)** desde
> cualquier `p_0`, la recursión `p_{t+1}=p_t+\eta b(p_t)` converge a `p^\*` (estabilidad
> asintótica **global**); **(c)** `\rho(D_pF(p^\*))<1`. Es decir, la estabilidad rápida se cumple sin
> restricción a `R=2` ni a un cableado amortiguado — para la recursión de la Definición 1
> exactamente como está escrita. Además, en la misma instancia: **la Lipschitz global de los campos** `b` es
> globalmente Lipschitz en `\mathbb R^d` (no sólo localmente en compactos), constante
> `|c|TL`; **la acotación casi segura** los iterados son acotados: `\|p_t-p^\*\|` es no creciente en `t` para
> todo `p_0` (monotonía de Fejér, subproducto de la prueba).

*Demostración.* Por el Lema 1, la recursión es `p_{t+1}=T_{\eta_{\mathrm{eff}}}(p_t)` con
`T_\eta(p):=p-\eta\nabla\varphi(p)`, `\eta_{\mathrm{eff}}=\eta|c|T`. Por el Lema 4, `\nabla\varphi`
es `L`-Lipschitz (norma de operador del Hessiano acotada globalmente por `L` ⟹ Lipschitz
global del gradiente, cálculo estándar integrando a lo largo del segmento —`\mathbb R^d`
convexo—). `\varphi` es convexa (Lema 1, discusión) y diferenciable. Por el **teorema de
Baillon–Haddad** (Baillon y Haddad, 1977, doi:10.1007/BF03007664: para `\varphi` convexa
diferenciable con gradiente `L`-Lipschitz, `\nabla\varphi` es `(1/L)`-cocoerciva:
`\langle\nabla\varphi(x)-\nabla\varphi(y),x-y\rangle\ge(1/L)\|\nabla\varphi(x)-\nabla\varphi(y)\|^2`
para todo `x,y`), un cálculo directo muestra que para `\eta\in(0,2/L)`, `T_\eta` es
`\theta`-promediado con `\theta:=\eta L/2\in(0,1)`: escribiendo
`T_\eta=(1-\theta)\,\mathrm{id}+\theta\,S`, `S(x):=x-\tfrac2L\nabla\varphi(x)`, se verifica
$$\|S(x)-S(y)\|^2=\|x-y\|^2-\tfrac4L\langle\nabla\varphi(x)-\nabla\varphi(y),x-y\rangle+\tfrac4{L^2}\|\nabla\varphi(x)-\nabla\varphi(y)\|^2\le\|x-y\|^2,$$
usando la cocoercividad en el segundo término; luego `S` es no-expansiva. Por el Lema 2,
`\mathrm{Fix}(S)=\arg\min\varphi\neq\emptyset`; por el Lema 3, `\arg\min\varphi=\{p^\*\}` es un
único punto. El **teorema de Opial** (1967, doi:10.1090/S0002-9904-1967-11761-0 — la misma
pieza citada por K.3) aplicado a la iteración de Krasnoselskii-Mann
`p_{t+1}=(1-\theta)p_t+\theta S(p_t)` de un operador no-expansivo con punto fijo no vacío da
convergencia de `\{p_t\}` a un punto de `\mathrm{Fix}(S)=\{p^\*\}` desde cualquier `p_0` —
esto **es** literalmente `p_{t+1}=T_{\eta_{\mathrm{eff}}}(p_t)` por la identidad algebraica
de arriba, así que no hace falta cablear el amortiguamiento aparte: el paso de descenso de
gradiente **ya es** una iteración KM en disfraz, con `\theta` fijado por `\eta` mismo. Esto
prueba (a)–(b). Para (c): `D_pF(p^\*)=I-\eta_{\mathrm{eff}}\nabla^2\varphi(p^\*)`, y por el
Lema 3 `\nabla^2\varphi(p^\*)\succ0` con autovalores en `(0,L]`; para
`\eta_{\mathrm{eff}}\in(0,2/L)` cada autovalor de `D_pF(p^\*)` es `1-\eta_{\mathrm{eff}}\lambda_i\in(1-2,1)=(-1,1)`,
luego `\rho(D_pF(p^\*))<1`. Para la Lipschitz global de los campos: `D_pb(p)=cT\nabla^2\varphi(p)`, `\|D_pb(p)\|_{op}\le|c|TL`
para todo `p` por el Lema 4, cota global. Para la acotación casi segura: la propiedad estándar de operadores
`\theta`-promediados (consecuencia directa de la no-expansividad de `S` y de que `p^\*` es
punto fijo de ambos) da `\|T_{\eta_{\mathrm{eff}}}(p)-p^\*\|\le\|p-p^\*\|` para todo `p`,
así que `\|p_t-p^\*\|` es no creciente en `t`, en particular acotada por `\|p_0-p^\*\|`.
$\blacksquare$

**Sobre el umbral, honestidad.** `\eta^\*=2T/(|c|\|W_q\|^2\|W_k\|^2R_E^2)` es, en el mismo
espíritu que el umbral de `T` de K.3, "una condición sobre un escalar libre, siempre
satisfacible" — subiendo `T`, bajando `|c|`, o achicando las normas de `W_q,W_k`, `\eta^\*`
crece sin límite, así que no fuerza a `\eta` a valores patológicamente chicos frente al resto
del sistema. Compatibilidad con la separación de dos escalas (`\eta_s\ll\eta`, §4.5.1): como
`\eta^\*` no está acotado por arriba independientemente de los demás parámetros, siempre hay
margen para elegir `\eta` cómodamente dentro de `(0,\eta^\*)` y luego `\eta_s\ll\eta` sin
tensión —a diferencia de un umbral que forzara `\eta\to0` en términos absolutos, que sí
comprimiría el margen para `\eta_s`—.

## 5. Verificación numérica (sanity check, no reemplaza la prueba)

Script descartable en Python/NumPy (`R=6`, `d=3`, matrices `W_q,W_k` aleatorias,
`c=-0.6`), verificado:

- `\nabla\varphi` analítico vs. diferencias finitas: coincide (`<10^{-1}` sólo por el paso de
  diferencias finitas usado, `<10^{-9}` con paso más chico).
- `b(p)=c\,W_q^\top\bar C(p)` y `b(p)=\nabla\Psi(p)` coinciden con el cómputo directo del
  campo (error de punto flotante, `\sim10^{-10}`–`10^{-17}`).
- Autovalores del Hessiano de `\varphi`, muestreados en 200 puntos aleatorios, todos
  positivos y acotados por `L` calculado con la fórmula del Lema 4 (`L\approx10.5`,
  autovalor máximo muestreado `\approx0.98`) — consistente con la cota, no ajustada.
- Chequeo de coercividad: `\min_{\|u\|=1}\max_iC_i^\top u\approx0.071>0` en la instancia
  generada al azar (el `\delta` del Lema 2 es positivo genéricamente, como se espera de
  puntos `C_i` gaussianos centrados en el origen).
- Descenso de gradiente sobre `\varphi` y la recursión original `p_{t+1}=p_t+\eta b(p_t)`
  (con `\eta` ajustado para que `\eta_{\mathrm{eff}}` coincida) **decrecen monótonamente**
  y sus normas de gradiente/`b` caen por debajo de `10^{-2}`–`10^{-3}` en 2000 pasos, pero
  desde arranques distintos **no llegaron al mismo punto** dentro de esa cantidad de pasos
  —hallazgo esperado, no una falla de la prueba—: el autovalor mínimo del Hessiano muestreado
  fue `\approx0.0016`, mucho menor que el máximo `\approx0.98`; `\varphi` es estrictamente
  convexa pero **no fuertemente convexa** de forma uniforme —el Hessiano se acerca a
  singular cuando la atención casi-satura sobre un subconjunto de regiones (`w(p)` casi
  *one-hot*, covarianza de un casi-Dirac tiende a `0`)—, así que Opial garantiza convergencia
  mas no una tasa geométrica uniforme; cerca de valles casi planos la convergencia empírica
  es lenta. Esto no contradice el Teorema: unicidad y convergencia global están probadas
  (Lemas 2–3 más Baillon–Haddad/Opial), sólo la *velocidad* lejos de `p^\*` puede ser
  sub-geométrica cuando el campo tiene regiones de curvatura casi nula. (Cerca de `p^\*`
  mismo, sí hay tasa geométrica: eso es exactamente el ítem (c) del teorema, `\rho(D_pF(p^\*))<1`,
  que sólo depende del Hessiano *en* `p^\*`, no en el resto del dominio.)

*(Verificación mecánica: parcial. **La suavidad global del Lema 4 —el enunciado completo
`W_q^\top\mathrm{Cov}_w(C,C)W_q/T^2` acotado por `L=\|W_q\|_{op}^2\|W_k\|_{op}^2R_E^2/T^2`— está
mecanizada desde 2026-08-08** en `coq/theories_native/OperatorNormAttention.v`
(`hessian_smooth` y `hessian_qform_le`, sección `HessianSmoothness`; incluye la forma
cuadrática `x^\top\mathrm{Cov}_w(C,C)x=\sum_iw_i\langle C_i-\bar C,x\rangle^2` y la
cancelación de `T^2`), que era la pieza que la fila de la tabla de verificación marcaba como
∅ en alcance. **La invocación de Baillon–Haddad/Opial del Teorema principal está
mecanizada desde 2026-08-21** en `coq/theories/BaillonHaddadSatiatedConvergence.v`:
`cocoercive_gradient_gives_nonexpansive` prueba, por primera vez en este proyecto, que la
cocoercividad de Baillon–Haddad implica la no-expansividad de `S(x):=x-\tfrac2L\nabla\varphi(x)`
(álgebra pura, dimensión general), y `satiated_branch_converges` la ensambla con Opial para
la convergencia global completa — con la cocoercividad misma (el contenido real de
Baillon–Haddad, que integra la cota del Hessiano a lo largo de un segmento, fuera del
alcance `Coq.Reals`-only de este proyecto) y la existencia del minimizador único de
`\varphi` importadas como hipótesis explícitas, misma convención que Brouwer/Opial en
`coq/theories/KrasnoselskiiMannConvergence.v`. Lo que sigue sin mecanizar aquí: coercividad
(Lema 2), la identidad de `\theta`-promediado en sí, y la Proposición de la rama `c>0` de
§6. El núcleo algebraico de la convexidad estricta (Lema 3) sí,
en `coq/theories/SatiatedConvexity.v`.)*
> **Actualización 2026-10-29.** `opial_convergence`, `unique_minimizer_is_fixed_point` y `satiated_branch_converges` ya no existen. La Observación 11(a) entera —existencia, unicidad y convergencia geométrica— está demostrada sin Opial y sin suponer el minimizador en `coq/theories/Observacion11FixedPointExists.v` (`observacion11_a`): existencia por Banach sobre la retracción radial a una bola más coercividad en su borde, convergencia por cocoercividad más monotonía fuerte en bolas.

## 6. La rama complementaria, `c>0`: expansividad total, generalización limpia de Observación 5

La Observación 6bis nombra también `c>0` ("refuerza la valencia atendida"), sin explorarla
dinámicamente. Vale la pena cerrarla aquí porque es la generalización exacta, a `R,d`
cualesquiera, del Caso A de Observación 5 (`V_+>V_-`, repulsor para todo `\eta,T>0`) —
información negativa útil para quien ataque la estabilidad rápida por el lado de refutarla en general.

> **Proposición (expansividad total de la rama `c>0`).** En una instancia saciada con
> `c>0` (en vez de `c<0`), para todo `\eta>0`, todo `T>0`, y todo `x\neq y`:
> `\|F(x)-F(y)\|\ge\|x-y\|`, con igualdad sólo si `\nabla\varphi(x)=\nabla\varphi(y)`. En
> particular, si además `\{C_i\}` genera afinmente `\mathbb R^d` y `W_q` es invertible
> (Lema 3), la desigualdad es **estricta** para todo `x\neq y`: ningún punto fijo puede ser
> siquiera localmente estable, para ningún `\eta,T>0`.

*Demostración.* Con `c=|c|>0`, `p_{t+1}=p_t+\eta|c|T\nabla\varphi(p_t)`, i.e.
`F(p)=p+\eta_{\mathrm{eff}}\nabla\varphi(p)`, `\eta_{\mathrm{eff}}=\eta|c|T>0`. La
**monotonía elemental del gradiente de una función convexa** —hecho de primer orden, no
necesita `L`-Lipschitz ni cocoercividad—: `\langle\nabla\varphi(x)-\nabla\varphi(y),x-y\rangle\ge0`
para toda `\varphi` convexa diferenciable. Entonces
$$\|F(x)-F(y)\|^2=\|x-y\|^2+2\eta_{\mathrm{eff}}\langle\nabla\varphi(x)-\nabla\varphi(y),x-y\rangle+\eta_{\mathrm{eff}}^2\|\nabla\varphi(x)-\nabla\varphi(y)\|^2\ge\|x-y\|^2,$$
con el término cruzado `\ge0` (monotonía) y el cuadrático `\ge0` trivialmente. Bajo Lema 3,
`\nabla\varphi(x)=\nabla\varphi(y)\Rightarrow x=y` (convexidad estricta es inyectividad del
gradiente en el sentido de que la desigualdad de monotonía es estricta salvo `x=y` — de la
prueba del Lema 3, `\langle\nabla\varphi(x)-\nabla\varphi(y),x-y\rangle>0` para `x\neq y`
porque el integrando `\int_0^1(x-y)^\top\nabla^2\varphi(y+t(x-y))(x-y)\,dt>0`, Hessiano
`\succ0` en cada punto del segmento), así que la desigualdad de arriba es estricta.
$\blacksquare$

*(Verificación mecánica: desde 2026-08-22, en
`coq/theories/BaillonHaddadSatiatedConvergence.v` (sección `ExpansiveBranch`):
`monotone_gradient_gives_expansive`/`strict_monotone_gradient_gives_strictly_expansive`
mecanizan exactamente esta Proposición, dimensión general, con la monotonía (estricta)
del gradiente importada como hipótesis —mismo tipo de hueco de integración a lo largo de
un segmento que el resto de este documento, no re-derivado.)*

Esto confirma, por un mecanismo enteramente distinto (monotonía de gradientes convexos, no
el cálculo escalar `\tanh` de K.23), que el signo de `c` —no la magnitud de `\eta` ni de
`T`— decide la estabilidad, en toda la familia saciada, para `R,d` arbitrarios: exactamente
la misma dicotomía que Observación 5 encuentra en `R=2` escalar, ahora sin restricción de
dimensión ni de número de regiones, con una prueba de tres líneas apoyada sólo en convexidad.

## 7. Qué queda abierto, con precisión

1. **El campo libre (`V_i` sin relación con `C_i`) sigue abierto.** Todo lo de este
   documento depende de que `b` sea (proporcional a) un gradiente — la propiedad que hace
   disponible Baillon–Haddad. Sin la atadura `V_i=cW_q^\top C_i`, no hay razón para que
   `\mathrm{Cov}_w(V,C)` tenga una parte simétrica de signo constante en todo `p`; puede
   cambiar de signo región a región (de hecho lo hace en el ejemplo de multiplicidad de
   `R\ge3` citado en §4.5.10, `C=(-1,0,1)`, `V=(-1,10,-1)`, que tiene raíces con
   estabilidades alternantes). Cerrar la estabilidad rápida ahí necesitaría una hipótesis de monotonía
   global de `b` que no se deduce de la Definición 1 sin más estructura —el ítem que el
   agente que explora "un enunciado distinto de teorema" probablemente tenga que asumir
   explícitamente, o acotar por regímenes. **Actualización 2026-08-22**: atacado en
   `sources/campo-libre-ataque-plan-2026-08-22.md`, exactamente por la vía de monotonía que
   este ítem nombra. Sigue abierto para `V` genuinamente libre en general (el ejemplo de
   `R\ge3` de arriba lo sigue refutando), pero se cerró un caso intermedio real: cerca de
   la línea atada `V=cW_q^\top C` (no sobre ella, un **entorno abierto** genuino, tanto en
   `V` como en una región acotada de `p`), la parte simétrica de `D_pb` sigue siendo
   semidefinida negativa aunque `b` deje de ser gradiente apenas se perturba fuera de la
   línea — la hipótesis de monotonía local que este ítem preveía, ahora mecanizada en Coq
   (4 archivos, 0 `Admitted`: `FluctuationDissipationGeneralDim.v`,
   `NearTiedLineLocalStability.v`, `TiedLineMultiRegionInstance.v`,
   `LinearizationImpliesLocalStability.v`), incluyendo que la estabilidad sobrevive para la
   dinámica no lineal real, no sólo la linealización (método indirecto de Lyapunov, Elaydi
   2005, doi:10.1007/0-387-27602-5). Detalle completo en el archivo del plan.
2. **Las dos condiciones geométricas (Lemas 2–3) pueden fallar, y fallan de forma
   verificable, no vacía.** Ejemplo de fallo del Lema 2: `R=2`, `C_+=1,C_-=2` (ambos
   positivos, `0\notin\mathrm{conv}\{C_i\}=[1,2]`) — `\varphi` no es coerciva, `\arg\min`
   puede no alcanzarse. Ejemplo de fallo del Lema 3: `R=d` exactamente (no `d+1`) con los
   `C_i` afinmente independientes pero sin generar —`\mathrm{Cov}_w(C,C)` tiene un núcleo
   fijo, ortogonal a `\mathrm{span}\{C_i-\bar C\}`— entonces `\varphi` es constante a lo
   largo de esas direcciones y el minimizador, si existe, es una variedad afín, no un punto
   —la estabilidad rápida exige unicidad estricta, así que ese caso también queda fuera de este cierre, no
   por un error de la prueba sino porque la hipótesis geométrica genuinamente no se cumple—.
3. **La tasa de convergencia lejos de `p^\*` no es geométrica en general** (§5): Opial da
   convergencia, no una tasa; la tasa geométrica sólo está garantizada *localmente*, vía
   `\rho(D_pF(p^\*))<1`. Si se necesitara una cota de tiempo de mezcla global (relevante,
   por ejemplo, para el error de *tracking* del Hecho 5 en régimen de pasos constantes,
   ítem (a) de §5 del paper, fuera del alcance de este documento), haría falta convexidad
   fuerte, no sólo estricta — una hipótesis genuinamente más fuerte que no se persiguió aquí.
4. **los pasos decrecientes no se tocó**, según el encargo (otro agente lo cubre).

## Referencias citadas en este documento (identificadores verificados)

- Baillon, J.-B. y Haddad, G. (1977). Quelques propriétés des opérateurs angle-bornés et
  n-cycliquement monotones. *Israel Journal of Mathematics*, 26, 137–150.
  doi:10.1007/BF03007664 — cocoercividad del gradiente de una función convexa con
  gradiente Lipschitz; la pieza que reemplaza, en el régimen saciado, al amortiguamiento
  artificial de Krasnoselskii-Mann de K.3.
- Opial, Z. (1967). Weak convergence of the sequence of successive approximations for
  nonexpansive mappings. *Bulletin of the American Mathematical Society*, 73(4), 591–597.
  doi:10.1090/S0002-9904-1967-11761-0 — ya citada por el paper en Apéndice K.3; se reutiliza
  aquí sin cambios en el enunciado importado.
- Bauschke, H. H. y Combettes, P. L. (2017). *Convex Analysis and Monotone Operator Theory
  in Hilbert Spaces* (2.ª ed.). Springer, Cham. doi:10.1007/978-3-319-48311-5 — referencia
  general para el marco de operadores promediados/no-expansivos en el que vive el argumento
  del Teorema principal (§4); no se cita un teorema numerado específico de este libro —el
  argumento de §4 se deriva aquí desde cero a partir de Baillon–Haddad y Opial— para evitar
  citar de memoria un número de proposición sin verificar.
