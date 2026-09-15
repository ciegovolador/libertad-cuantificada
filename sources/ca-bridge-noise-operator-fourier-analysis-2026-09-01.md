src: investigación propia (Claude Code, sesión 2026-09-01), continuando la línea de
  investigación de `ca-bridge-worked-example-2026-09-01.md` y
  `ca-bridge-general-neighborhood-and-game-of-life-2026-09-01.md` a pedido explícito
  del usuario ("keep working be bold", repetido dos veces). Surgió al intentar
  explicar —no sólo reportar— el hallazgo empírico de que las reglas afines (90, 150,
  Apéndice F.4) resultan siempre-robustas frente al redondeo blando.
title: El kernel del puente AC↔atención ES el operador de ruido de Bonami-Beckner —
  una identidad exacta, no una analogía, que explica por qué las reglas afines nunca
  fallan y por qué las reglas no balanceadas necesariamente sí
o/: Claude Code (sesión 2026-09-01)
coq: no aplica — derivación algebraica cerrada, verificada numéricamente (Python puro),
  no mecanizada en Coq.

# El kernel de la Proposición 16 es el operador de ruido de Bonami-Beckner

## 1. La pregunta que llevó acá

`ca-bridge-general-neighborhood-and-game-of-life-2026-09-01.md` §4 reportó, sin
explicarlo, que las reglas 90 y 150 —las que Apéndice F.4 ya nombra "exactamente las
lineales" (aditivas sobre `GF(2)`)— caen dentro del conjunto de 48 reglas que nunca
fallan el redondeo blando incluso muy por encima de `T*`. Ese documento lo dejó como
observación empírica. Esta nota intenta —y logra— explicarlo con una identidad exacta,
no una correlación.

## 2. Hallazgo: las claves de la Proposición 1/16 factorizan por coordenada

El paso clave: `alpha_j := <C_{i*}, C_j>` (Apéndice L.3) no es una cantidad arbitraria —
con las claves de cubo normalizado de `ca_bridge_sweep.py`/`ca_bridge_general_neighborhood.py`,
factoriza exactamente sobre las `n` coordenadas del vecindario:

    exp(alpha_j / T) = prod_{l=1}^{n} exp(theta * s_l(i*) * s_l(j)),   theta := 1/(nT)

donde `s_l(x) ∈ {-1,+1}` es el `l`-ésimo bit de `x` en la codificación `±1`. Esto no es
una aproximación: es álgebra exacta, porque `alpha_j = (1/n) sum_l s_l(i*) s_l(j)` por
construcción (el producto interno del cubo normalizado es, literalmente, el promedio de
los productos coordenada a coordenada).

Con esa factorización, y usando que el peso softmax normaliza por `Z = sum_j
exp(alpha_j/T) = (2cosh theta)^n` (una identidad de suma geométrica-coordenada por
coordenada, verificada), se obtiene —para **cualquier** subconjunto de coordenadas `S`
y su carácter de Walsh `chi_S(x) := prod_{l in S} s_l(x)`— la identidad:

    sum_j w_j(T) * chi_S(j) = tanh(theta)^{|S|} * chi_S(i*)

Verificada numéricamente contra el cómputo directo del kernel softmax, exacta a
precisión de máquina, en `n=3` (afín, todos los `s∈{0,1,2,3}`) y `n=9` (escala del
Juego de la Vida, `s∈{1,3,5,9}`), en ambos casos con varias temperaturas.

## 3. Esto es, literalmente, el operador de ruido de Bonami-Beckner

La identidad de arriba **es** la definición del operador de ruido `T_ρ` sobre funciones
booleanas: para `ρ∈[-1,1]`, `(T_ρ f)(x) := E_y[f(y)]` donde `y` es una copia
`ρ`-correlacionada de `x` (cada coordenada de `y` coincide con la de `x` con
probabilidad `(1+ρ)/2`, independiente entre coordenadas); en el lado de Fourier-Walsh,
`T_ρ` actúa diagonalmente, `(T_ρ f)^(S) = ρ^{|S|} f^(S)` (O'Donnell, *Analysis of
Boolean Functions*, Cambridge University Press, 2014 — la referencia estándar del área;
la desigualdad de hipercontractividad asociada es de Bonami, Gross y Beckner). El kernel
de atención blanda de la Proposición 1/16, evaluado en el vecindario verdadero `i*`, es
exactamente

    b(T) = (T_ρ f)(i*),     ρ = tanh(1/(nT)) ∈ (0,1) para todo T>0,

donde `f` es la regla (embebida en `±1`) vista como función booleana. Verificado
numéricamente de forma general —no sólo para funciones afines de un carácter— tomando
la expansión de Fourier-Walsh completa de la **Regla 110** (ya citada en el propio
paper, Apéndice F.2, Cook 2004, Turing-completa; una regla no simétrica con 7
coeficientes de Fourier no nulos de niveles 0 a 3) y comparando `b(T)` calculado
directamente contra `sum_S f^(S) ρ^{|S|} chi_S(i*)`: coincide exactamente (a `1e-9`) en
las cuatro temperaturas probadas.

**Esto reencuadra por completo la pregunta de la Proposición 16/17**: "¿el redondeo de
`G_att(T)` recupera `F_CA` en el vecindario `i*`?" es exactamente la pregunta de
**estabilidad de ruido puntual** de `f` en `i*` —`sign(f(i*)) = sign((T_ρ f)(i*))`—, un
caso particular (puntual, no promediado) del objeto central de toda un área establecida
del análisis de funciones booleanas (usada en resultados como "Majority Is Stablest",
el teorema de Kahn-Kalai-Linial, y en pruebas de inaproximabilidad).

## 4. Consecuencia 1 (demostrada): las reglas afines nunca fallan, para ningún `T>0`

Una regla `f` es afín (Apéndice F.4, "exactamente las lineales" sobre `GF(2)`) exactamente
cuando su espectro de Fourier-Walsh está concentrado en **un solo** nivel: `f^(S)=±1`
para un único `S` (posiblemente vacío, el caso constante), cero en cualquier otro lado.
Sustituyendo en la identidad de §2:

    b(T)/f(i*) = tanh(1/(nT))^{|S|}   >   0   para todo T>0, todo n, todo i*.

**`tanh(x)>0` para todo `x>0`, sin excepción** — así que el redondeo es correcto **en
cada temperatura positiva**, no sólo por debajo de algún `T*`. Esto es estrictamente más
fuerte que la garantía general de la Proposición 16(iii) (válida sólo para `T<T*`) para
esta subclase: las reglas afines no tienen ningún umbral de temperatura, período.
Verificado numéricamente barriendo `T` de `0.3` a `10^6` para `n=3`, `s=1,2,3`: la razón
decae monótonamente hacia `0` sin cruzar nunca a negativo.

## 5. Consecuencia 2 (demostrada): las reglas no balanceadas fallan necesariamente

Cuando `T→∞`, `theta=1/(nT)→0`, luego `ρ=tanh(theta)→0`, y **todos los términos con
`|S|≥1` se anulan** en la suma de Fourier — sólo sobrevive el término de nivel 0:

    lim_{T→∞} b(T) = f^(∅) = (1/2^n) sum_x f(x)     (el sesgo/promedio de la regla)

Si `f` no es balanceada (`f^(∅)≠0`) ni constante, existe necesariamente algún
vecindario `i*` de **valor minoritario** —donde `f(i*)` tiene signo opuesto a
`f^(∅)`—. En ese vecindario, `b(T)→f^(∅)` mientras `f(i*)` tiene el signo contrario, así
que por un argumento de límite elemental existe un `T` finito (no hace falta llegar al
límite) a partir del cual `sign(b(T))≠sign(f(i*))`: el redondeo **necesariamente**
falla ahí para `T` suficientemente grande. Verificado concretamente con la Regla 1
(`popcount=1`, muy desbalanceada, `f^(∅)=-0.75`): el vecindario minoritario (`i*=0`,
`f(i*)=+1`) empieza a redondear mal entre `T=0.25` y `T=1`, y `b(T)` converge visiblemente
hacia `-0.75` según `T` crece (`-0.7497` en `T=1000`), exactamente como predice la fórmula.

Esto **explica, no sólo describe**, el hallazgo empírico de
`ca-bridge-general-neighborhood-and-game-of-life-2026-09-01.md` §4: el conjunto de
reglas que nunca fallan (48 de 256, con `popcount∈{0,4,8}`, exactamente las
balanceadas o constantes) no es una coincidencia estadística — la condición
"balanceada o constante" es **necesaria**, demostrada arriba, para no fallar en algún
`T` suficientemente alto.

## 6. Lo que queda sin explicar, dicho con precisión

Balance/constancia es **necesaria** (§5, demostrado) pero **no suficiente** (ya sabido
empíricamente: sólo 46 de las 70 reglas balanceadas de 8 bits sobreviven hasta `T=3.0`
sin fallar, no las 70). Afinidad es **suficiente** para robustez **incondicional en
`T`** (§4, demostrado) pero cubre sólo 16 de las 48 reglas nunca-fallan observadas — las
32 restantes son balanceadas, no afines, y robustas al menos hasta `T=3.0` sin que este
documento tenga un mecanismo que lo explique. La sospecha natural —que dependa de
cuánta masa de Fourier tienen en niveles altos versus bajos, ya que niveles altos se
atenúan más rápido (`ρ^{|S|}` decae más rápido para `|S|` grande)— es plausible pero no
se ha verificado ni demostrado acá; queda como pregunta abierta explícita, no resuelta
por exceso de confianza en la explicación parcial ya lograda.

## 7. Qué es esto y qué no es

Esto **sí** es matemática nueva en el sentido de que la identidad `b(T)=(T_ρf)(i*)` y
sus dos consecuencias (afín ⟹ robusto para todo T; desbalanceado ⟹ falla eventualmente)
no estaban escritas en ningún lado del proyecto ni de la literatura citada por el paper
—aunque el operador de ruido en sí es objeto estándar y muy estudiado (O'Donnell 2014),
la identificación de que el kernel de la Proposición 1/16 *es* ese operador, con
`ρ=tanh(1/(nT))`, es la contribución de esta nota—. No es una demostración mecanizada en
Coq (no aplica: es álgebra cerrada de pocos pasos, verificada numéricamente en dos
escalas independientes, `n=3` y `n=9`, sobre reglas simétricas y una no simétrica). No
resuelve la pregunta general de qué predice robustez para reglas balanceadas no-afines
(§6, dejado abierto explícitamente).

## 8. Integración — aplicada (2026-09-02, commit `68b6e47`)

Aplicado como Apéndice L.4 (no "L.3bis" — la numeración global de Proposiciones estaba
ya en 20, así que el enunciado quedó como **Proposición 21**, físicamente al final de
Apéndice L con referencias cruzadas explícitas a la Proposición 16, en vez de insertado
entre las Proposiciones 18 y 19 donde habría colisionado con la numeración existente).
§4 de este documento (afín ⟹ robusto para todo `T>0`) es Proposición 21(ii); §5
(desbalanceado ⟹ falla eventualmente) es 21(iii). Añadido también, en el mismo pase:
una Nota con el peso propio en forma cerrada
(`sources/coq-verification-table.md`/`NUCLEO.md`, sesión 2026-09-02, ver esos archivos).
No mecanizado en Coq todavía —sigue siendo el gap real, categoría (a): acotado, técnica
conocida (`RelaxationGlobalContraction.v` ya tiene la maquinaria de `tanh` reutilizable),
no intentado—.
