src: investigación propia (Claude Code, sesión 2026-09-02), continuando el hilo de
  investigación de `ca-bridge-noise-operator-fourier-analysis-2026-09-01.md` a pedido
  explícito del usuario ("go 1 and 2", donde 1 era mecanizar Proposición 21(ii) en Coq
  —cerrado, commit `dc2faee`— y 2 era perseguir la pregunta abierta que L.4 deja
  explícita: "qué predice la robustez de una regla balanceada-no-lineal".
title: Un invariante numérico exacto, verificado pero NO demostrado, separa las 56
  reglas balanceadas-no-lineales de 3 bits en supervivientes y fallas — sin excepción,
  hasta T=100000
o/: Claude Code (sesión 2026-09-02)
coq: no aplica — hallazgo empírico, no una demostración; se intentó una derivación
  simbólica y no cerró en un intento razonable (ver §5).

# Un patrón exacto, sin explicación todavía

## 1. La pregunta que quedó abierta

`ca-bridge-noise-operator-fourier-analysis-2026-09-01.md` (integrado en `paper.md` como
Proposición 21, Apéndice L.4) demostró que las reglas **lineales** (espectro de
Fourier-Walsh concentrado en un único nivel) nunca fallan el redondeo para ningún
`T>0`, y que las reglas **no balanceadas** fallan necesariamente. Lo que quedó
explícitamente sin resolver, en las propias palabras de esa Proposición: de las 48
reglas de 8 bits que nunca fallan hasta `T=3` (barrido `ca_bridge_general_neighborhood.py`),
sólo 16 son lineales — las 32 restantes son balanceadas-pero-no-lineales, y ningún
mecanismo las explicaba.

## 2. El invariante encontrado

De las 70 reglas elementales balanceadas de 3 bits (`popcount=4`), 14 son lineales (ya
explicadas por la Proposición 21(ii)) y **56 son balanceadas-no-lineales**. Estas 56
tienen, sin excepción, exactamente **4 coeficientes de Fourier-Walsh no nulos, todos de
magnitud exactamente `0.5`** (consistente con Parseval: `4×0.5²=1`). Lo que distingue
supervivencia de fallo no es la magnitud (idéntica en las 56) sino **en qué niveles
`|U|` viven esos 4 coeficientes**:

| distribución de niveles | nivel promedio | cantidad de reglas | ¿sobrevive? |
|---|---|---|---|
| `(1,1,2,2)` | `6/4 = 1.5` | 24 | **sí, las 24** |
| `(1,1,1,3)` | `6/4 = 1.5` | 8 | **sí, las 8** |
| `(1,2,2,3)` | `8/4 = 2.0` | 24 | **no, las 24** |

**Separación perfecta, sin una sola excepción**: nivel promedio `1.5` exacto
`⟺` sobrevive; nivel promedio `2.0` exacto `⟺` falla. No hay reglas con nivel promedio
intermedio en esta familia (las únicas tres distribuciones de niveles que ocurren, entre
las `C(7,4)=35` combinaciones posibles de 4 niveles de `{1,1,1,2,2,2,3}`, son
exactamente estas tres).

## 3. No es un artefacto del corte arbitrario `T=3`

Repetido el barrido a `T∈{3, 10, 100, 1000, 100000}`: **0/24 fallan en `(1,1,2,2)`, 0/8
en `(1,1,1,3)`, 24/24 fallan en `(1,2,2,3)`, en las cinco temperaturas**, sin ningún
cambio. Esto no descarta que exista algún `T` astronómicamente mayor donde el patrón se
rompa, pero cinco órdenes de magnitud de margen sin una sola excepción hace pensar que
esto podría ser, como la Proposición 21(ii), un resultado **incondicional en `T`** —no
sólo "hasta cierto punto"— igual que el caso lineal.

## 4. Verificación, paso a paso

Script (`analysis/balanced_rule_level_distribution.py`, salida en
`artifacts/balanced_rule_level_distribution.json`): para cada
una de las 70 reglas balanceadas, (a) tabla de la regla vía `rule_table_n3` (misma
convención que `ca_bridge_sweep.py`), (b) transformada de Fourier-Walsh directa
(`walsh(values,n) := {U: (1/8)Σ_x f(x)χ_U(x)}`), (c) filtrar coeficientes con
`|coef|>1e-9`, (d) clasificar como lineal si hay exactamente 1 coeficiente no nulo, (e)
para las no lineales, registrar la lista ordenada de `|U|` (niveles) de los 4
coeficientes no nulos, (f) barrer el redondeo (`w=softmax(α/T)`, `b=Σw_iV_i`,
`sign(b)=?=sign(f(i*))` para las 8 vecindarios) a las cinco temperaturas. Confirmado
directamente, no citado de memoria: exactamente 24+8+24=56 reglas no lineales, exactamente
tres distribuciones de nivel, separación perfecta supervivencia/nivel-promedio en las
cinco temperaturas.

## 5. Intento de demostración — no cerrado, reportado honestamente

Se intentó, sin éxito en un tiempo razonable, encontrar el mecanismo detrás de la
separación. Rutas exploradas:

- **Grado de la regla** (el nivel máximo con coeficiente no nulo): `(1,1,2,2)` tiene
  grado 2 (cuadrática pura, sin término de nivel 3), mientras que `(1,1,1,3)` y `(1,2,2,3)`
  **ambas** tienen grado 3 (incluyen el término de paridad completa) — el grado por sí
  solo NO separa los tres grupos (dos de nivel-promedio-1.5 tienen grados distintos, 2 y
  3), así que el invariante real es el nivel promedio, no el grado máximo.
- **Clasificación de formas cuadráticas de Dickson (sobre `GF(2)`)**: las funciones
  booleanas de grado ≤2 tienen una clasificación estándar por rango de su forma
  bilineal asociada — aplicable directamente sólo al grupo `(1,1,2,2)` (grado 2), no a
  los otros dos grupos (grado 3); no se completó una conexión clara antes de que el
  intento se volviera un cálculo simbólico de varias páginas sin garantía de cerrar —
  exactamente el tipo de situación donde este proyecto prefiere reportar el hallazgo
  numérico honesto en vez de forzar una demostración (mismo principio que el coeficiente
  cúbico de Hopf, el otro ejemplo ya establecido de este proyecto).
- **Extender el argumento de factorización de la Proposición 21(i)** a una suma de 4
  términos en vez de 1: la identidad exacta `b(T)=Σ_U f-hat(U)ρ^|U|χ_U(i*)` sigue
  siendo válida (es general, no específica de reglas lineales), pero con 4 términos
  interactuando, la positividad puntual de la suma completa —no de un término aislado—
  exige controlar cancelaciones entre términos de signo variable en cada vecindario
  `i*`, lo cual no se redujo a una desigualdad limpia en el tiempo disponible.

## 6. Qué es esto y qué no es

Esto es un hallazgo empírico genuino, verificado computacionalmente con cuidado (no
citado de memoria, recalculado desde cero, barrido en cinco órdenes de magnitud de
`T`), que **estrecha** la pregunta abierta de la Proposición 21 de "48 reglas sin
explicar, sin ningún patrón" a "un invariante numérico exacto (nivel de Fourier
promedio `1.5` vs. `2.0`) que separa supervivencia de fallo sin excepción, para la
familia específica de reglas balanceadas de 3 bits con exactamente 4 coeficientes
de Fourier-Walsh de igual magnitud". No es un teorema — no hay demostración, y no se
ha verificado si el patrón se extiende más allá de `n=3` o más allá de esta familia de
"4 términos, magnitud igual" (que domina las 56 reglas no lineales de `n=3` de forma
enteramente empírica, no por ninguna razón estructural identificada).

## 7. Integración — APLICADA (verificado 2026-09-03)
> **Estado: ya aplicada.** El hallazgo de nivel-promedio $1.5$ vs $2.0$ está en el
> párrafo de cierre de Apéndice L.4 (`manuscript/paper.md`), con el estatus de
> conjetura acotada que esta propuesta pedía. Lo que sigue es el registro del
> análisis, no trabajo pendiente.


A diferencia de la Proposición 21 (que SÍ tenía una demostración completa lista para
integrar), este hallazgo es correlacional/empírico, no demostrado — la integración
natural, si se decide, es **afinar** (no reemplazar) el párrafo de cierre "Qué (ii)/(iii)
explican y qué no" de Apéndice L.4 en `manuscript/paper.md`, reemplazando "queda como
pregunta abierta, no resuelta aquí" por una versión más precisa que nombre el patrón
exacto encontrado —sin afirmarlo como demostrado—, y el bullet correspondiente de
`NUCLEO.md`. Sigue sin aplicarse — no sólo por la regla de autorización explícita de
este proyecto, sino porque persistir un hallazgo no demostrado como si fuera parte de
una Proposición ya cerrada sería, precisamente, el tipo de sobre-reclamo que
`STYLE_GUIDE.md` §XVII existe para prevenir.
