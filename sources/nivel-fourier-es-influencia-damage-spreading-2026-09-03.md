src: hallazgo de 3er orden de la auditoría full-project del 2026-09-03 — cruzar el
  invariante numérico sin explicar de `balanced-nonaffine-robustness-level-distribution-2026-09-02.md`
  con la ruta discreta nativa (*damage spreading*) de
  `discrete-rules-two-stability-questions-2026-09-01.md`. Ninguno de los dos menciona al otro.
title: El invariante "nivel 1.5 vs 2.0" es la influencia total de la regla — que es
  exactamente la tasa de damage spreading. Candidato a mecanismo, NO demostración.
o/: Claude Code (sesión 2026-09-03)
coq: no aplica todavía — no hay enunciado demostrado que mecanizar.

# El invariante sin nombre tiene nombre: influencia = damage spreading

> **RETRACTACIÓN (2026-09-19).** El criterio que este documento propone —«sobrevive syss la
> influencia total está por debajo de 2»— es **falso** fuera de la familia de 3 bits donde se
> observó. La propiedad se llama *uniform self-prediction* en teoría de la información
> (Weinberger y Shayevitz, arXiv:1801.04103), y su **Teorema 3.5** prueba que *Majority* es USP
> para todo $n$ impar; como $I[\mathrm{Maj}_7]=2{,}1875$ e $I[\mathrm{Maj}_9]=2{,}4609$, el
> umbral cae ya en $n=7$. **Lo que NO cae** es la identificación de este documento —nivel de
> Fourier promedio **es** influencia total, por Parseval—: eso sigue siendo correcto aunque siga
> pendiente de mecanizar. Lo refutado es el umbral, no el observable.


## 1. Las dos puntas

- `sources/balanced-nonaffine-robustness-level-distribution-2026-09-02.md` §3: dentro de
  la familia de 56 reglas balanceadas de 3 bits con cuatro coeficientes de Fourier-Walsh
  equimodulares, **sobrevivir el redondeo ⟺ nivel de Fourier promedio $1.5$**, y
  **fallar ⟺ $2.0$**, sin excepción. §5 de ese documento lista las rutas intentadas para
  explicarlo (grado máximo, clasificación de Dickson, extender la factorización) y
  ninguna es influencia.
- `sources/discrete-rules-two-stability-questions-2026-09-01.md` §2: *damage spreading*
  (Derrida y Weisbuch, 1986) es el método discreto nativo para $\Lambda$, ya nombrado en
  el propio paper (Apéndice F.3, pie de la Figura 2: "no medido en esta figura por
  *damage spreading*").

## 2. La identidad

$$\sum_U |U|\,\hat\varphi(U)^2 \;=\; I[\varphi] \;=\; \text{tasa de damage spreading de un paso}$$

—la influencia total es, por definición, el número esperado de bits del vecindario cuyo
volteo cambia la salida—. **Verificado exactamente para las 256 reglas elementales**
(`analysis/influencia_damage_spreading.py`).

Dentro de la familia equimodular de §1 todos los coeficientes no nulos tienen magnitud
$0.5$, así que el *nivel promedio* reportado ahí **coincide numéricamente** con
$I[\varphi]$. Luego: las reglas que sobreviven tienen tasa de damage $1.5$; las que fallan,
$2.0$. El invariante sin explicar es la sensibilidad del propio AC, en el dialecto
dinámico que el paper ya usa para $\Lambda$.

Que aparezca aquí no es casual: $T_\rho$ **es** un canal binario simétrico (Nota de
Apéndice L.4), y la influencia es precisamente la susceptibilidad a ese canal.

## 3. Alcance honesto — esto NO es el mecanismo, todavía

$I[\varphi]$ **no** es un predictor universal, y conviene decirlo antes que nadie se
entusiasme: la **regla 150** (paridad) tiene $I=3$, el máximo posible a $n=3$, y sobrevive
**incondicionalmente** por la Proposición 21(ii) —es lineal—. Verificado:

| regla | influencia | coef. no nulos | magnitudes |
|---|---|---|---|
| 150 | 3.00 | 1 | 1.0 |
| 90 | 2.00 | 1 | 1.0 |
| 30 | 2.00 | 4 | 0.5 |
| 110 | 1.75 | 8 | 0.25, 0.75 |

Es decir: la identidad nivel-promedio $=I[\varphi]$ vale **sólo** dentro de la familia
equimodular, donde nivel promedio e influencia coinciden por construcción. Fuera de ella
se separan, y la influencia sola no decide.

## 3bis. Por qué la coincidencia es de esa familia, exactamente (medido)

El paper calcula "nivel promedio" como la media **no ponderada** de $|U|$ sobre los
coeficientes no nulos ($6/4=1.5$, $8/4=2.0$). La influencia es la media **ponderada por
Parseval**, $\sum_U|U|\hat\varphi(U)^2$ —y para funciones $\pm1$, $\sum\hat\varphi(U)^2=1$,
así que la influencia *es* el nivel promedio ponderado—. Con $k$ coeficientes
equimodulares de magnitud $1/\sqrt k$ las dos coinciden exactamente; acá $k=4$ y
magnitud $0.5$. Fuera de esa familia se separan.

Luego: **la influencia es la generalización correcta del invariante**, y la prueba de §4
debe hacerse con influencia como eje, no con la media no ponderada.

**Medido, y descarta la forma universal**: sobre las 256 reglas elementales a $T=1$, el
mejor umbral de influencia separa sobrevivientes de fallidas con **68.8%** de exactitud
—no es un predictor—. Los contraejemplos sistemáticos son las 8 reglas **lineales**
(60, 90, 102, 105, 150, 153, 165, 195), que sobreviven incondicionalmente por la
Proposición 21(ii) sin importar su influencia (la 150 tiene la máxima posible, $3.0$).
Es decir: la influencia sola nunca podrá ser el mecanismo, porque la linealidad la
domina. Cualquier enunciado tendrá que ser condicional a *no ser lineal* —que es
justamente la familia donde el invariante se observó—.

## 4. La prueba decisiva, barata

Rehacer el barrido con $I[\varphi]$ como eje **a $n=9$** (vecindario de Moore, Juego de la
Vida), donde la estructura de cuatro coeficientes equimodulares no se sostiene. Dos
resultados posibles, ambos informativos:

- el corte $1.5/2.0$ **sobrevive** con influencia como eje ⟹ es un mecanismo real y hay
  algo que demostrar (ruta: acotar la probabilidad de cambio de signo de $T_\rho\varphi$
  en $i^\star$ por cantidades tipo influencia, vía $1-\mathrm{Stab}_\rho(\varphi)=\sum_U(1-\rho^{|U|})\hat\varphi(U)^2$);
- **no sobrevive** ⟹ el invariante era un artefacto de la equimodularidad, y la conjetura
  de §5 ítem 11(b) del paper queda igual de abierta pero con una ruta menos.

## 5. Estado

**No integrado a `manuscript/paper.md`, a propósito.** El paper ya declara la conjetura
(§5 ítem 11(b), Apéndice L.4) con el estatus correcto. Esto es un candidato a mecanismo
con un contraejemplo conocido a su forma universal; integrarlo antes de correr la prueba
de §4 sería vender una explicación que todavía no lo es —el mismo error que este proyecto
ya corrigió con el coeficiente cúbico de Hopf y con la Proposición 11(i-bis)—.
