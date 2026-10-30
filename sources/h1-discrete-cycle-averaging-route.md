src: investigación original (Claude Code, sesión 2026-08-08, "keep exploring" tras el cierre
del pase de source-integration sobre la auditoría de literatura)
title: ¿Se puede relajar la estabilidad rápida permitiendo que la capa rápida cicle en vez de converger a un
punto fijo? — cerrado en sentido negativo para el caso canónico, abierto para N≥3
o/: continuación directa de `sources/umbral-rapido-lento-alternativa-pasos-decrecientes.md`,
`-obstruccion-bola-abierta.md`, `-cierre-regimen-saciado.md` (la trilogía "h1-attack" de
2026-08-06) y del hallazgo de Kwon et al./Shen & Chen de la auditoría de literatura de
2026-08-07 (ver `sources/bibliografia.md` §19/§27)

# ¿La capa rápida necesita un punto fijo, o basta con que cicle?

**Veredicto por adelantado.** Cerrado en sentido negativo para el caso canónico del
paper (Observación 5, $R=2$), con evidencia numérica, no sólo argumental. **No** es una
tercera vía que rescate la estabilidad rápida — el propio texto del paper ya lo descarta estructuralmente
antes de llegar siquiera al caso numérico. Queda una pregunta abierta genuina para
$R\ge3$, sin resolver aquí.

---

## 0. La idea, y por qué parecía prometedora

La sesión anterior identificó dos vías externas para relajar el requisito de pasos
decrecientes (Hecho 5) (Kwon et al. 2024, Shen & Chen 2022 — ver
`sources/bibliografia.md` §19), ambas todavía sin verificar contra la Definición 6 real.
Una tercera vía, **nativa** al aparato que este paper ya tiene en vez de importada de la
literatura de aproximación estocástica, parecía plausible: el propio Hecho 5, tal como
está citado en `manuscript/paper.md` (L2536-2549), dice que la conclusión sobre $\theta_k$
"converge a un conjunto invariante internamente encadenado-transitivo" de la EDO lenta —
una forma que **cubre por diseño** ciclos límite y órbitas cerradas neutras, no sólo
puntos fijos (cita a Benaïm 1999 y Borkar y Meyn 2000). Si esa misma flexibilidad
aplicara también a la **capa rápida**, la estabilidad rápida podría relajarse de "punto fijo único,
globalmente estable" a algo como "el estado rápido cicla de forma acotada y reconocible" —
y el paper ya tiene la maquinaria para clasificar exactamente ese tipo de comportamiento
(Definición 9, los seis destinos cualitativos; la escalera de memoria de Apéndice F: un
autómata en tablero acotado es, por *pigeonhole*, eventualmente periódico).

## 1. Por qué la idea se cae antes de llegar a ningún cálculo

`manuscript/paper.md` L2541-2549 (el propio párrafo "Precisión sobre el alcance del Hecho
5") ya responde esto, explícitamente, y la respuesta es que la flexibilidad "conjunto
encadenado-transitivo, no necesariamente un punto" es **exclusiva de la EDO lenta**, no
transferible a la capa rápida:

> "Lo único que el Hecho 5 exige de la EDO lenta es lo que ya está en las cuatro hipótesis del puente: unicidad
> y estabilidad global de la capa **rápida** (para que $\bar g$ esté bien definida)."

La razón estructural, no sólo la cita: $\bar g(\theta) := g(x^*(\theta),\theta)$ necesita
que $x^*(\theta)$ sea **un punto**, evaluable, Lipschitz en $\theta$ (Lema 1) — es un
argumento de la función $g$, no un promedio sobre un conjunto. Si la capa rápida
convergiera a un ciclo en vez de a un punto para $\theta$ fijo, $\bar g(\theta)$ ni
siquiera estaría bien definida como está escrita: no hay "el" valor de $g$ en un ciclo,
salvo que se lo redefina explícitamente como un promedio temporal — y eso ya no es Hecho
5 tal como está importado, es un teorema **distinto** (la maquinaria clásica de
*averaging* de sistemas singularmente perturbados con dinámica rápida periódica; Khalil
2002 —ya citado en este proyecto, aunque hasta ahora sólo para linealización de
inestabilidad, L2909/L3138, nunca para *averaging*— sí tiene el resultado exacto:
verificado por búsqueda 2026-08-08, no recordado — Cap. 10 "Perturbation Theory and
Averaging" §10.4/§10.6, y Cap. 11 "Singular Perturbations" para el caso de dos escalas
de tiempo específicamente). Importar esa alternativa sería agregar un **Hecho 5b**
paralelo, del
mismo tipo que K.2/K.3 son regímenes paralelos a la instancia *softmax* real — no una
relajación de las hipótesis de las cuatro hipótesis del puente tal como están enunciadas.

**Conclusión de esta sección: la versión "barata" de la idea (reinterpretar el Hecho 5 ya
citado) no funciona — hay que importar un teorema distinto si se quiere seguir esta vía.**
Antes de evaluar si vale la pena importarlo, conviene revisar si hay algo que promediar
en el caso que ya está resuelto.

## 2. El caso canónico ($R=2$, Observación 5): no cicla, escapa

Si la vía de *averaging* fuera a rescatar algo, el candidato más simple para probarla es
el propio caso resuelto en forma cerrada del paper: $R=2$, $C_\pm=\pm1$, $V_+=1,V_-=-1$
(Apéndice C, el denoiser exacto), donde Observación 5 ya prueba que $p^*=0$ repele para
todo $\eta,T>0$ cuando $V_+>V_-$. La pregunta concreta: cuando el punto fijo repele, ¿la
trayectoria $p_{t+1}=p_t+\eta\tanh(p_t/T)$ cicla de forma acotada (candidata a
*averaging*), o escapa sin límite (nada que promediar, mismo destino que ya predice la acotación casi segura
abierta)?

Cálculo cerrado, antes de simular: para $|p|$ grande, $\tanh(p/T)\to\operatorname{sign}(p)$
(satura), así que $p_{t+1}\approx p_t+\eta\operatorname{sign}(p_t)$ — una vez que $p$ sale
de la región donde $\tanh$ todavía es sensible a $p$, cada paso simplemente **suma
$\eta$** en la misma dirección, para siempre. No hay mecanismo de retorno: $b(p)$ nunca
cambia de signo para $p$ del mismo signo (es estrictamente monótona,
$\tanh'>0$ en todas partes), así que no existe ningún $p$ lejano donde la dinámica
"empuje de vuelta". Esto ya es la respuesta —crecimiento **lineal** no acotado, no
ciclo— pero se verificó numéricamente antes de escribirlo:

```python
import numpy as np
def b(p, T): return np.tanh(p / T)
for T, eta in [(1.0, 0.1), (1.0, 0.5), (2.0, 0.2)]:
    p = 1e-3
    traj = [p]
    for t in range(2000):
        p = p + eta * b(p, T)
        traj.append(p)
    print(T, eta, traj[0], traj[100], traj[500], traj[-1])
```

```
T=1.0, eta=0.1: p_0=0.0010 -> p_100=3.45 -> p_500=43.44 -> p_2000=193.44
T=1.0, eta=0.5: p_0=0.0010 -> p_100=42.15 -> p_500=242.15 -> p_2000=992.15
T=2.0, eta=0.2: p_0=0.0010 -> p_100=5.44 -> p_500=85.43 -> p_2000=385.43
```

No scipy/numpy dependency beyond what `analysis/pyproject.toml` already declares (same
as `analysis/h1_exploration.py`); reproducible standalone, no companion script needed —
three parameter combinations, not a sweep.

Crecimiento lineal limpio en los tres regímenes de $(\eta,T)$ probados (la razón
$p_{2000}/p_{500}\approx4$, consistente con $1500/375=4$ pasos adicionales a velocidad
casi constante $\approx\eta$ por paso una vez saturado) — exactamente lo que predice el
cálculo cerrado, no una coincidencia numérica.

**Esto cierra la vía para el caso canónico, en sentido negativo y con evidencia, no sólo
por argumento de plausibilidad.** No hay conjunto encadenado-transitivo acotado que
promediar aquí: el destino es escape (Definición 9), el mismo que la acotación casi segura ya declara
abierto/en riesgo para este caso. Un teorema de *averaging* sobre ciclos no tiene nada
que ofrecer cuando la capa rápida ni siquiera es acotada.

## 3. Lo que queda genuinamente abierto: $R\ge3$

El cálculo de la Sección 2 depende de una propiedad específica del caso $R=2$ simétrico:
$b(p)=\tanh(p/T)$ es **monótona y saturante**, así que la inestabilidad en $p^*=0$ sólo
puede resolverse como escape — no hay otro punto fijo ni estructura donde recircular.
Observación 6 generaliza la inestabilidad de Observación 5 a $R\ge d+1$ regiones
centradas en una bola abierta alrededor de $V=C$, pero **no** caracteriza el destino
global de la trayectoria una vez que escapa de esa bola — sólo la inestabilidad local en
$p^*=0$. Para $R\ge3$, con configuraciones de claves no colineales, $b(p)$ ya no tiene por
qué ser monótona en ninguna dirección fija: es concebible —no mostrado, no refutado
aquí— que exista una configuración donde la región "ganadora" (el índice $i^*(p)$ de
máxima afinidad) cambie de forma que la conducta $b(p)$ efectivamente rote en vez de
saturar en una única dirección, generando una órbita acotada en vez de escape.

**Actualización (misma sesión, tras "keep exploring" — se construyó y probó una
familia concreta).** $R=3$, $d=2$, claves en triángulo equilátero centrado
$C_i=(\cos\theta_i,\sin\theta_i)$, $\theta=\{0°,120°,240°\}$ (centrado: $\sum_iC_i=0$,
dentro del alcance de Observación 6). Familia de valores que interpola entre
**reforzamiento puro** ($V_i=C_i$, exactamente la rama $c>0$ que Observación 5/6 ya
prueba inestable) y **persecución rotacional pura** ($V_i=C_{i+1}$, cíclico):
$$V_i(\kappa) = C_i + \kappa\,(C_{i+1}-C_i), \qquad \kappa\in[0,1].$$
Resultados ($T=1,\eta=0.1$, perturbación inicial $p_0=(10^{-3},0)$):

- $\kappa=0$: $\rho(J(0))=1.050$ (real, como Observación 5) — escape monótono, igual que
  $R=2$.
- $\kappa\in(0,\,{\approx}0.667)$: $\rho(J(0))>1$ pero con **autovalores complejos**
  ($\rho\to1^+$ cuando $\kappa\to0.667^-$) — la torsión rotacional convierte el escape
  radial en un **escape en espiral**: $r(t)$ oscila mientras crece, cualitativamente
  distinto del caso $R=2$ (nunca visto en ese caso, porque ahí $b$ es monótona y no hay
  segunda dimensión para rotar). Es la primera instancia numérica de una espiral
  inestable —autovalores complejos de $D_pF(0)$— para la capa rápida real, análoga en
  espíritu a la Reina Roja rotacional de la capa **lenta** (Definición 8) pero un piso
  más abajo, en la dinámica de estado, no de reglas.
- $\kappa\approx0.667$ (umbral, $\rho(J(0))\approx1$): la espiral es **extremadamente
  lenta** —sobre 5000 pasos parece casi estacionaria (rango $[27,59]$, deriva neta
  $\approx-0.3$)—, lo que sugerido inicialmente una posible **órbita cerrada genuina**.
  Verificado a horizonte largo (500 000 pasos): **no lo es**. Tras el transitorio
  inicial (radio medio $\approx0.02$ en los pasos 0-5k, trivial porque arranca desde la
  perturbación $10^{-3}$), el radio medio sigue creciendo sin asentarse:
  $\approx60$ (pasos 50k-55k) $\to\approx132$ (100k-105k) $\to\approx324$ (200k-205k)
  $\to\approx470$ (300k-305k) $\to\approx495$ (400k-405k) $\to\approx794$ (490k-495k) —
  crecimiento sostenido en cada ventana, sin ningún tramo de estabilización. Es
  desaceleración crítica cerca del umbral de bifurcación (el fenómeno estándar de
  linealización al borde de estabilidad) mal leída, a horizonte corto, como
  estabilidad — no un ciclo límite estable. Ningún régimen de $\kappa$ probado,
  incluido el umbral exacto, produjo una órbita acotada.
- $\kappa\gtrsim0.675$: $\rho(J(0))<1$, converge limpiamente a $p^*=0$.

**Conclusión de esta familia concreta.** La transición de "escapa" a "converge" es
**continua** en $\kappa$ —pasando por escape arbitrariamente lento cerca del umbral,
nunca por un ciclo acotado intermedio—. Es evidencia real, no sólo ausencia de
contraejemplo, en la dirección negativa: al menos para esta familia natural (la más
obvia candidata para inducir rotación —persecución cíclica entre regiones—), no existe
ningún régimen de parámetro con órbita cerrada. **No es una prueba general** —es una
familia entre infinitas configuraciones $R\ge3$ posibles, no una búsqueda exhaustiva—
pero desplaza el peso de la evidencia: de "hueco completamente abierto, sin pistas" a
"probado el candidato más natural, sin éxito". El hallazgo cualitativamente nuevo y
genuino —espirales inestables con autovalores complejos en la capa rápida, ausentes en
$R=2$— sigue de pie y no estaba documentado en `manuscript/paper.md` ni en
Observación 6 (que sólo caracteriza el módulo $\rho$, no si el espectro es real o
complejo).

## 4. Qué NO se tocó

Ni `manuscript/paper.md` ni `coq/` — este archivo es exploración pura, mismo estatus que
la trilogía `h1-attack-*` que lo precede. El hallazgo de la Sección 1 (el propio texto
del paper ya excluye la lectura ingenua) podría eventualmente ir como una nota de una
línea en Apéndice K.10/K.13 si se considera valioso prevenir que alguien más lo intente
sin leer el párrafo "Precisión sobre el alcance del Hecho 5" primero — no aplicado aquí,
a la espera de esa decisión.

## 5. Resumen para continuar

- **Cerrado (negativo, con cálculo cerrado + verificación numérica):** relajar la estabilidad rápida vía
  "la capa rápida cicla en vez de converger" no funciona para el caso canónico $R=2$
  porque (a) el propio Hecho 5 no lo permite estructuralmente sin importar un teorema
  distinto, y (b) aun si se importara ese teorema, no habría nada que promediar — el
  caso canónico escapa, no cicla.
- **Abierto, sin evidencia a favor ni en contra:** si alguna configuración $R\ge3$, no
  centrada, exhibe ciclo acotado del índice ganador en vez de escape. Sin esto, la vía
  de *averaging* (Hecho 5b) no tiene ninguna instancia real donde aplicarse.
- **Recomendación:** dado el resultado negativo de la Sección 2, esta vía tiene prioridad
  más baja que Kwon et al./Shen & Chen (§19 de bibliografia.md) para continuar el ataque
  a la estabilidad rápida — a menos que alguien construya primero el ejemplo $R\ge3$ de la Sección 3.
