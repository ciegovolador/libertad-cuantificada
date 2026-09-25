src: investigación propia (Claude Code, sesión 2026-09-02), continuación directa de
  `balanced-nonaffine-robustness-level-distribution-2026-09-02.md` a pedido explícito
  del usuario ("keep working be bold", tras haber ya integrado ese hallazgo como
  conjetura `~` en `manuscript/paper.md` Apéndice L.4). Un segundo intento de encontrar
  el mecanismo, esta vez SÍ cerró para una de las dos direcciones.
title: Media demostración, no sólo conjetura — las reglas balanceadas-no-lineales que
  fallan son exactamente las que factorizan como (coordenada)×(subfunción de 2
  variables no balanceada), y eso las condena por el MISMO mecanismo de la
  Proposición 21(iii)
o/: Claude Code (sesión 2026-09-02)
coq: no aplica todavía — la demostración de la dirección "separable ⟹ falla" es
  elemental (una identidad de factorización + invocar el mecanismo ya probado de la
  Proposición 21(iii)), candidata natural a mecanizar después de la propia Proposición
  21(iii); no intentado en este pase.

# El mecanismo detrás de la conjetura del nivel de Fourier promedio

> **RETRACTACIÓN (2026-09-19).** La recíproca que este documento deja como conjetura
> —«irreducible por coordenada $\Rightarrow$ sobrevive»— es **falsa**. Weinberger y Shayevitz
> (arXiv:1801.04103, Ejemplo 3.3) exhiben una LTF balanceada en $n=11$ con coeficientes
> $(13,43,67,67,67,117,153,165,165,179,179)$ que es $\rho$-SP sólo en
> $[0,0{,}312]\cup(0{,}544,1]$: al tener todos los pesos positivos es monótona, luego no
> separable por coordenada, luego irreducible — y no sobrevive. La dirección **directa** de
> este documento (separable con interna no balanceada $\Rightarrow$ falla) se mantiene, y es
> un corolario de su Proposición 3.9.


## 1. De dónde sale esto

`balanced-nonaffine-robustness-level-distribution-2026-09-02.md` encontró, sin
explicarlo, que las 56 reglas balanceadas-no-lineales de 3 bits se separan en 32
supervivientes y 24 fallas según el nivel de Fourier promedio de sus 4 coeficientes no
nulos (`1.5` sobrevive, `2.0` falla) — persistido como conjetura (`~`) en
`manuscript/paper.md` Apéndice L.4. Este documento reporta un segundo intento,
explícitamente autorizado por el usuario para no detenerse en el primer resultado
parcial, que **sí cerró** para una de las dos direcciones.

## 2. La estructura algebraica exacta detrás de la falla

Las 7 reglas de nivel `(1,2,2,3)` (×8 combinaciones de signo cada una = 24 reglas)
corresponden, sin excepción, exactamente a los **3 subespacios de dimensión 2 de
$\mathbb F_2^3$ que son hiperplanos de coordenada** —$H_i:=\{U\subseteq\{1,2,3\}:
i\notin U\}$ para cada $i\in\{1,2,3\}$— de los 7 subespacios de dimensión 2 totales.
Esto significa, verificado por cómputo directo sobre las 24 reglas, **sin una sola
excepción**: toda regla de este tipo factoriza como

$$\varphi(x_1,x_2,x_3) = s_i(x_i)\cdot g(x_{\{1,2,3\}\setminus i})$$

para algún $i\in\{1,2,3\}$ y alguna función $g$ de las otras dos variables, con
$g$ **necesariamente no balanceada** ($\hat g(\emptyset)\neq0$) — verificado también
sin excepción sobre las 24. (Las 32 reglas supervivientes, en cambio, **no** admiten
esta factorización para ninguna de las 3 coordenadas — verificado sin excepción.)

## 3. La identidad de reducción, y por qué eso basta

Usando la misma factorización de coordenadas de la Proposición 21(i) —el kernel de
atención blanda factoriza exacto por coordenada—, y que
$\chi_U(x)=\chi_{\{i\}}(x)\cdot\chi_{U\setminus\{i\}}(x)$ para $U\ni i$ (multiplicidad
de caracteres), se obtiene una identidad exacta:

$$\frac{b(T)}{\varphi(i^\star)} = \rho(T)\cdot\frac{g_\rho(i^\star_{\text{resto}})}{g(i^\star_{\text{resto}})},
\qquad g_\rho(y):=\sum_{S}\hat g(S)\,\rho(T)^{|S|}\chi_S(y),$$

con $\rho(T):=\tanh(1/(nT))$ el **mismo** parámetro de ruido de la Proposición 21(i)
—no un $\rho$ renormalizado a 2 variables—, verificada exacta (`1e-9`) contra el cómputo
directo del kernel completo para la Regla 30 en tres temperaturas.

Como $\rho(T)>0$ siempre (Proposición 21(ii)), el signo de $b(T)/\varphi(i^\star)$ es
exactamente el signo de $g_\rho(i^\star_{\text{resto}})/g(i^\star_{\text{resto}})$ —es
decir, **la robustez de $\varphi$ en el vecindario $i^\star$ es exactamente la robustez
de $g$, la subfunción de 2 variables, en el vecindario correspondiente**, usando el
mismo $\rho(T)$.

Y como $g$ es **necesariamente no balanceada** ($\hat g(\emptyset)\neq0$), el argumento
de la Proposición 21(iii) —$g_\rho(y)\to\hat g(\emptyset)$ cuando $T\to\infty$, de signo
fijo, mientras $g$ toma ambos signos en algún vecindario— se aplica **directamente**, sin
modificación, a $g$: existe necesariamente un vecindario donde $g$ falla para $T$
suficientemente grande, y por la identidad de arriba, $\varphi$ falla ahí también.

**Esto no es una nueva demostración — es la Proposición 21(iii) ya probada, invocada una
vez más, sobre la subfunción embebida.** El único contenido nuevo es la identidad de
factorización de §2/§3 que reduce el problema de 3 variables al de 2.

## 4. Verificado, no sólo argumentado

- Las 3 combinaciones $H_i$ = hiperplano-de-coordenada, de los 7 subespacios de
  dimensión 2 de $\mathbb F_2^3$: confirmado por enumeración exhaustiva (hay
  exactamente 7 subespacios de dimensión 2, la fórmula del binomio gaussiano
  $\binom{3}{2}_2=7$; 3 son hiperplanos de coordenada, 4 no).
- **Las 24 reglas de nivel $(1,2,2,3)$ SON, todas, exactamente esta factorización**:
  verificado programáticamente (no muestreado) sobre las 24, sin excepción.
- **Las 32 reglas supervivientes NO admiten esta factorización para ninguna
  coordenada**: verificado sobre las 32, sin excepción.
- La identidad de reducción $b(T)/\varphi(i^\star)=\rho(T)\cdot g_\rho/g$: verificada
  numéricamente contra el cómputo directo, `1e-9`, tres temperaturas, Regla 30.

## 5. Qué queda sin demostrar

La dirección "irreducible (no factoriza) $\Rightarrow$ sobrevive" **sigue sin
demostración** — sólo se ha mostrado que el mecanismo de falla conocido (la
factorización + Proposición 21(iii)) **no aplica** a las 32 reglas irreducibles, lo cual
es necesario pero no suficiente para concluir que sobreviven: podría existir un
mecanismo de falla *distinto*, no descubierto, que sí las alcance a algún $T$ mayor que
$10^5$ (el rango verificado). La pregunta abierta se estrecha, de "48 reglas sin ningún
patrón conocido" (estado previo) a "una propiedad algebraica exacta y verificable
—irreducibilidad frente a las 3 coordenadas— cuya suficiencia para la robustez total
sigue conjeturada, no probada".

## 6. Integración — aplicada (2026-09-02, commit `6bc3f8f`)

Aplicado como Corolario 6, Apéndice L.4, exactamente como se proponía: la dirección
"separable ⟹ falla" con demostración de una línea, dejando sólo "irreducible ⟹
sobrevive" como la conjetura remanente.

## 7. Un intento más sobre la dirección irreducible — aclara por qué es difícil, no la cierra

Pedido explícito del usuario ("go ahead all 1,2,3") de seguir empujando. Verificado: las
56 reglas balanceadas-no-lineales de 3 bits son, **todas**, la misma forma cuadrática de
rango 2 salvo un cambio de variable lineal sobre $\mathrm{GF}(2)$ —$\mathrm{GL}(3,2)$
(orden 168) actúa transitivamente sobre los 7 subespacios de dimensión 2 de
$\mathbb F_2^3$—. Confirmado por cómputo directo: la Regla 27 (superviviente,
irreducible por coordenada en la base estándar) **sí** se vuelve separable por
coordenada bajo un cambio de variable lineal apropiado (encontrado por búsqueda
exhaustiva sobre los 168 elementos de $\mathrm{GL}(3,2)$).

Esto **no** da una demostración para la dirección irreducible —al contrario, aclara por
qué la técnica de Corolario 6 no se extiende directamente—: el kernel de atención
blanda (Proposición 1/16) no es invariante bajo $\mathrm{GL}(3,2)$ completo, sólo bajo
permutaciones de coordenadas ($S_3\subset\mathrm{GL}(3,2)$), porque la geometría
euclídea/Hamming que define los pesos softmax privilegia la base estándar. La
"separabilidad" no es una propiedad algebraica intrínseca de la regla (las 56 son
secretamente la misma, salvo relabeling) — es una propiedad de **cómo esa regla se
alinea con la base que el kernel físico privilegia**. Una demostración para la
dirección irreducible necesitaría, entonces, un argumento genuinamente métrico/analítico
—no sólo algebraico—, ya que el atajo de cambio de base no está disponible aquí. Ningún
mecanismo positivo encontrado; se reporta la aclaración, no un cierre.
