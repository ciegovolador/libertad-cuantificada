# El problema del viaje con destino desconocido y móvil

> Formalización matemática y antecedentes. Documento derivado de una sesión de trabajo (02/07/2026).
> Recorre el problema desde su forma **estática** (destino fijo, distancia desconocida) hasta su forma
> **dinámica** (destino móvil con acoplamiento desconocido), y cierra con la literatura donde cada pieza
> fue formulada.
> Notación alineada al canon del proyecto (2026-07-03): el acoplamiento es $\gamma$ (antes $\beta$;
> $\beta$ queda libre para la β-reducción, ver `NUCLEO.md`) y el coeficiente aerodinámico es $k$
> ($b$ es la conducta).
> **Nota (2026-07-09):** fuente primaria `[P]` per `sources/README.md` — pese a la
> notación ya realineada, **no** es texto candidato al paper: su contenido sustantivo
> (brecha, tricotomía Zenón/cinta/Reina Roja, el estimador `γ̂`, control dual, y la
> literatura citada) ya está absorbido en `NUCLEO.md` §3–4/§9 y `manuscript/paper.md` §3
> y la bibliografía; ante divergencia, valen esas fuentes canónicas. §2/§5 (trasfondo
> estático: eco-driving, jeep problem, cow-path, Breguet) es deliberadamente **no**
> promovido — se conserva sólo como trasfondo (`NUCLEO.md` §9 ya lo marca así).

---

## 1. El problema

Estás en un auto y querés llegar a un destino **lo antes posible**, pero no sabés qué tan lejos está.
Si vas muy rápido te podés quedar sin combustible; si vas lento para estirar la autonomía, podés no
llegar a tiempo. ¿Cuál es la mejor estrategia?

Leído como analogía de la vida, esto es un problema de **maximizar velocidad sujeto a restricciones**,
donde la distancia es desconocida **porque el destino se mueve** — y la forma en que se mueve tampoco se
conoce de antemano.

---

## 2. Formulación estática (destino fijo, distancia $D$ desconocida)

### 2.1 Variables y física del consumo

- $v$ — velocidad (variable de decisión)
- $D$ — distancia al destino (**desconocida**)
- $F$ — combustible total (fijo)
- $g(v)$ — consumo por unidad de distancia (litros/km)
- $R(v) = F / g(v)$ — autonomía
- $T = D / v$ — tiempo de viaje (si se llega)

El consumo por kilómetro tiene **forma de U**: a baja velocidad pesa el ralentí y la baja eficiencia
($\sim c/v$); a alta velocidad pesa la resistencia aerodinámica ($\sim k v^2$).

$$g(v) \approx \frac{c}{v} + a + k v^2, \qquad v^\star = \left(\frac{c}{2k}\right)^{1/3}$$

$v^\star$ es la velocidad de **máxima economía** (el "sweet spot"), empíricamente por debajo del límite de
velocidad (típicamente 50–90 km/h).

**Observación 1.** Por debajo de $v^\star$ todo es peor: vas más lento *y* con menos autonomía. Nunca conviene
$v < v^\star$. La región interesante es $v \ge v^\star$, donde subir la velocidad reduce el tiempo pero reduce la
autonomía. Ese es el trade-off.

### 2.2 Caso con $D$ conocida

$$\min_{v}\; \frac{D}{v} \quad \text{s.a.}\quad R(v) \ge D,\; v \le v_{\max}$$

Como $T$ decrece con $v$, la solución es ir **lo más rápido que el combustible permita**: $v$ es la mayor
velocidad con $R(v) = D$ (o $v_{\max}$). Con $D$ conocida no hay dilema profundo.

### 2.3 Caso con $D$ desconocida: criterios de decisión

No se puede calcular ese $v$ óptimo. Hay que elegir un criterio:

1. **Robusto / minimax.** Garantizar llegar para cualquier $D \le D_{\max}$. Obliga a $R(v) \ge D_{\max}$; cuanto
   más conservador el peor caso, más cerca de $v^\star$ (velocidad lenta). *El precio de la certeza total es ir
   despacio.*
2. **Probabilístico / chance-constrained.** Con una distribución sobre $D$: minimizar $\mathbb{E}[T]$ sujeto a
   $P(\text{llegar}) \ge 1-\alpha$. Se elige $v$ tal que $R(v)$ cubra el cuantil $(1-\alpha)$ de $D$. Interpola
   entre rápido (aceptás riesgo) y lento (exigís seguridad).
3. **Adaptativo / online.** Si se puede cambiar la velocidad e ir captando información (cartel, GPS, aguja de
   nafta), es control óptimo con feedback. Con medidor de nafta siempre conocés tu autonomía restante; la
   incógnita es sólo $D$ adelante.

### 2.4 Formulación unificada (control óptimo)

$$\min_{v(t)}\; T = \int dt \quad\text{s.a.}\quad \int g(v)\,v\,dt \le F,\quad \int v\,dt \ge D\ (\text{incierto})$$

Un problema de control óptimo robusto o con restricción de probabilidad.

---

## 3. Formulación dinámica (destino móvil)

Si el destino se mueve, esto deja de ser un problema de **viaje** y pasa a ser uno de **persecución**
(*pursuit problem*). La pregunta ya no es "¿cuándo llego?" sino "¿puedo alcanzarlo, y a qué costo?".

### 3.1 Dinámica de la brecha

Se trabaja con la **brecha** $s(t)$ (distancia al objetivo), no con la posición:

$$\dot{s} = u - v$$

donde $u$ es la velocidad del objetivo. El acoplamiento desconocido es la función $u = u(v)$: cómo responde
el objetivo a tu esfuerzo. Dos cantidades derivadas:

$$r(v) := v - u(v)\ \text{(tasa de cierre)}, \qquad \gamma(v) := \frac{du}{dv}\ \text{(coef. de acoplamiento)}, \qquad \frac{dr}{dv} = 1 - \gamma(v)$$

### 3.2 Alcanzabilidad y la tricotomía

**Alcanzabilidad.** Existe $v$ factible con $v > u(v)$: la curva de reacción $u(v)$ debe cruzar por debajo de
la diagonal de 45°. Si nunca lo hace, ningún esfuerzo alcanza.

**Tricotomía (signo de $1-\gamma$):**

| Régimen | Condición | Efecto de acelerar | Lectura |
|---|---|---|---|
| Zeno | $\gamma < 1$ | cierra más rápido | **alcanzable** (se *siente* asintótico, es finito) |
| Treadmill | $\gamma = 1$ | no cambia nada | brecha constante (filo de cuchillo) |
| Reina Roja | $\gamma > 1$ | cierra más lento / se abre | **empujar es contraproducente** |

### 3.3 Velocidad óptima de persecución

Con $u$ (localmente) constante: $T = s_0/(v-u)$ y combustible $F = g(v)\cdot \frac{v}{v-u}\cdot s_0$.
Minimizando sobre $v > u$:

$$\frac{g'(v)}{g(v)} = \frac{u}{v(v-u)}$$

- Cordura: $u \to 0 \Rightarrow g'(v) = 0 \Rightarrow v^{\star\star} \to v^\star$ (economía estática).
- $u \uparrow \Rightarrow v^{\star\star} \uparrow$, siempre **estrictamente por encima de $u$**.
- Para minimizar *tiempo* se va al máximo; el óptimo interesante es el de **combustible**.

### 3.4 Analogías (ELI5)

- **El umbral.** Alcanzar a un amigo que camina adelante: si vas a su misma velocidad, la distancia nunca
  baja. Hay que ir más rápido que él, no igual. Existe una velocidad mínima ($u$) por debajo de la cual
  *ninguna* gestión de recursos sirve.
- **La ilusión de Zeno.** Aquiles y la tortuga: *sentís* que siempre se te escapa por un pelo, pero la
  alcanzás porque los pasos se achican geométricamente. Una meta móvil puede *sentirse* inalcanzable y ser
  perfectamente alcanzable.
- **Persecución a igual velocidad.** Correr tras alguien que da vueltas a una mesa a tu velocidad: te
  acercás tanto como quieras pero nunca lo tocás. Algunas metas se aproximan asintóticamente: se rozan, no
  se poseen.
- **La Reina Roja / la cinta de correr.** Escalera mecánica que baja mientras subís: corrés y te quedás en
  el mismo lugar. Cuando la velocidad del objetivo está *acoplada a tu esfuerzo*, la velocidad sola no gana;
  la jugada es cambiar el juego.

**Consejo táctico (teoría de control):** para alcanzar algo que se mueve, no persigas dónde *está*,
anticipá dónde *va a estar*. Reaccionar sólo a la posición te estabiliza en un rezago constante; hay que
igualar la *velocidad*, no sólo la posición.

---

## 4. El acoplamiento desconocido: estimación

Observás la trayectoria $s(t)$ (y por ende $\dot s$) y elegís $v(t)$. Esto es **identificación de sistemas
en lazo cerrado**: inferir $u(\cdot)$ mientras la controlás.

### 4.1 Identificabilidad (el hecho clave)

> A velocidad **constante** medís $\dot s = u(v) - v$: aprendés el *valor* $u(v)$ en un punto, pero **nada**
> sobre la pendiente $\gamma$. Una persecución a velocidad fija **no puede distinguir Zeno de Reina Roja**.
> Para identificar $\gamma$ hay que *variar* $v$: la entrada tiene que ser **persistentemente excitante**.

### 4.2 El estimador

Con dos velocidades:

$$\hat{\gamma} = \frac{u(v_2) - u(v_1)}{v_2 - v_1} = 1 + \frac{\dot s_2 - \dot s_1}{v_2 - v_1} = 1 + \frac{\Delta \dot s}{\Delta v}$$

Lectura operativa (el test):

- Acelerás y la brecha cierra más rápido ($\Delta \dot s < 0$) $\Rightarrow \hat\gamma < 1 \Rightarrow$ **Zeno** → seguí hacia $v^{\star\star}$.
- Acelerás y la tasa no cambia ($\Delta \dot s \approx 0$) $\Rightarrow \hat\gamma \approx 1 \Rightarrow$ **treadmill**.
- Acelerás y cierra más lento / se abre ($\Delta \dot s > 0$) $\Rightarrow \hat\gamma > 1 \Rightarrow$ **Reina Roja** → dejá de acelerar, cambiá el juego.

### 4.3 Con ruido: test secuencial

$\dot s_i = u(v_i) - v_i + \varepsilon_i$. Se regresa $y_i := \dot s_i + v_i$ contra $v_i$; la pendiente es
$\hat\gamma$ (con intervalo de confianza). Se testea $H_0: \gamma \ge 1$ vs $H_1: \gamma < 1$ con un **test
secuencial** (SPRT de Wald): se sigue perturbando hasta cruzar el umbral de confianza. Versión bayesiana:
prior sobre $\gamma$ (o un proceso gaussiano sobre toda la función $u(\cdot)$ si es no lineal o depende de la
brecha), se actualiza en línea y se decide cuando $P(\gamma < 1 \mid \text{datos})$ supera la barra.

### 4.4 El costo de saber (control dual)

Cada sonda — desviar $v$ de la persecución codiciosa para medir la respuesta — cuesta progreso/combustible
*ahora* a cambio de información sobre el régimen. Es **exploración–explotación** en forma de control
continuo: la amplitud óptima de sondeo equilibra ganancia de información contra costo de persecución.

---

## 5. Antecedentes (¿se formuló alguna vez así?)

Ningún acertijo clásico es literalmente "perseguir un blanco cuyo acoplamiento de velocidad con la tuya es
desconocido y hay que inferirlo en línea", pero se descompone limpiamente en resultados nombrados:

1. **Juegos diferenciales de persecución-evasión (Isaacs, 1965).** Captura como juego. El resultado de igual
   velocidad — "león y hombre" de Besicovitch, donde el perseguidor se acerca infinitamente pero nunca
   captura — es la frontera $\gamma = 1$. La teoría clasifica blancos como capturables / localmente /
   globalmente capturables: la condición de alcanzabilidad.

2. **Persecución-evasión adaptativa con oponente desconocido.** La formulación moderna *exacta*. Hay trabajo
   donde los jugadores desconocen los parámetros de costo del otro y deben estimarlos en línea, y se
   demuestra que hacen falta **condiciones de excitación** sobre las señales del lazo cerrado para la
   consistencia de las estimaciones. Otros hacen identificación explícita de la estrategia del oponente a
   partir del movimiento observado.

3. **Modelo de carrera armamentista de Richardson (1960).** Par de EDO acopladas de acción-reacción; que el
   sistema converja o **explote** depende de los coeficientes de acoplamiento. Es el umbral $\gamma$ en
   versión bilateral.

4. **Teorema de la telaraña / cobweb (Kaldor, 1934).** El análogo económico más limpio de la tricotomía:
   converge al equilibrio si y sólo si la pendiente de la demanda supera a la de la oferta; con pendientes
   iguales, ciclos de magnitud constante ($\gamma = 1$); diverge del otro lado.

5. **Reina Roja (Van Valen, 1973) y "arms race" de Dawkins–Krebs (1979).** La versión biológica nombrada del
   mundo $\gamma \ge 1$: una adaptación en un linaje cambia la presión selectiva sobre otro, generando una
   contra-adaptación; recíprocamente, escalada inestable. "Correr para quedarse en el mismo lugar".

6. **Identificación en lazo cerrado + control dual (Feldbaum, 1960) + persistencia de excitación.** La
   maquinaria de estimación: el requisito de que la entrada varíe lo suficiente para identificar la dinámica.

### Antecedentes de la forma estática (Sección 2)

- **Eco-driving / control óptimo de velocidad.** Exactamente la formulación: minimizar energía
  $\int V F_w\,dt$ sujeto a distancia $\int V\,dt = S$, $V \le V_{\max}$, $T \le T_{\max}$. Solución óptima
  típicamente "bang-singular-bang".
- **Range anxiety en vehículos eléctricos.** La autonomía restante como variable aleatoria; eco-driving
  robusto con chance constraints resuelto por programación dinámica. La encarnación más cercana del problema
  original.
- **Maximización de alcance (aviación, Breguet).** El análogo continuo de "qué velocidad maximiza la
  distancia con combustible fijo".
- **Cow-path / linear search problem (Beck–Newman; Baeza-Yates–Culberson–Rawlins).** Distancia desconocida
  sobre una recta; estrategia de duplicar excursiones, razón competitiva **9** (determinista), **4.591**
  (aleatoria). Difiere: se puede ir y volver, sin restricción de combustible, métrica de distancia.
- **Jeep / desert-crossing problem (Alcuino s. IX; N. J. Fine, 1947; Gale, 1970; Bellman).** Maximizar
  penetración con depósitos de combustible. Difiere: la distancia es el objetivo, no la incógnita, y se
  permite cachear.

---

## 6. Síntesis: la lección estructural

El problema se sienta en el cruce de tres familias: "minimizar tiempo con recurso agotable" (jeep),
"distancia desconocida" (cow-path) y "trade-off velocidad/consumo" (eco-driving / Breguet). Con destino
móvil y acoplamiento desconocido, su hogar formal es **persecución-evasión adaptativa con identificación en
línea de la curva de reacción**, y el test Zeno-vs-Reina-Roja es la misma condición de pendiente/acoplamiento
que recorre Richardson, la telaraña y las dinámicas de mejor respuesta.

**La lección que comparten todos:** *no podés diagnosticar el régimen mirando la brecha; tenés que perturbar
tu propia velocidad y observar la respuesta.*

---

## Referencias (obras nombradas)

- R. Isaacs, *Differential Games*, 1965.
- A. S. Besicovitch — problema del "león y el hombre" (equal-speed pursuit).
- L. F. Richardson, *Arms and Insecurity*, 1960.
- N. Kaldor, teorema de la telaraña (*cobweb theorem*), 1934.
- L. Van Valen, "A New Evolutionary Law" (hipótesis de la Reina Roja), 1973.
- R. Dawkins & J. R. Krebs, "Arms races between and within species", 1979.
- A. A. Feldbaum, control dual (*dual control theory*), 1960.
- N. J. Fine, "The Jeep Problem", *Amer. Math. Monthly*, 1947; D. Gale, 1970.
- A. Beck & D. J. Newman (linear search); R. Baeza-Yates, J. Culberson, G. Rawlins (cow-path).
- Ecuación de Breguet (max-range flight); literatura de eco-driving y range anxiety (EV).

*Nota: fechas y atribuciones son de referencia general; verificar contra las fuentes primarias antes de citar
en un trabajo formal.*
