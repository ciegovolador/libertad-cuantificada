src: revisión y diseño surgidos en sesión (Claude Code, 2026-09-18), tras releer
     manuscript/paper.md §2.2, §3.2, §5 (tabla de apuestas), K.13 y las filas de §6.4
     marcadas «no probada contra ningún sistema externo», y verificar los artefactos del
     arco contra su prosa
title: Qué puede y qué no puede probar el arco de la mosca — dos diagnósticos estructurales
       y seis experimentos con su falsador
o/: Claude Code
status: diseño + barrido de ganancia, control del atajo (corridos 2026-09-18), medición por perturbación (corrida 2026-09-22) y primera versión de conteo de multiestabilidad y prueba de retardo y signo sobre pares de bancos (corridas 2026-09-23, ver §2); prueba de temperatura crítica en dos cerebros abierta (branch experiment/fly-brain-as-p)
relacionado: sources/fly-brain-as-p-exploration-2026-09-16.md (el arco que esto revisa)

Nombres de los experimentos (los códigos E0–E5 se usan sólo como abreviatura junto al nombre):
E0 = barrido de ganancia · E1 = prueba de temperatura crítica en dos cerebros ·
E2 = conteo de multiestabilidad en cerebros distintos ·
E3 = medición del acoplamiento por perturbación del esfuerzo ·
E4 = control del atajo retina→motora · E5 = prueba de retardo y signo.

# Qué puede y qué no puede probar el arco de la mosca

## 0. Qué es esto

Una revisión del arco «cerebro de mosca como $p$» y el diseño de los experimentos que
seguirían. La ejecución del arco es mejor que su diseño, y este documento existe para
separar las dos cosas: lo medido se sostiene (ver §1.0), pero **el objeto que se instanció
no es el objeto sobre el que el paper tiene huecos abiertos**.

### 0.1 Lo que sí se verificó del arco (contra los artefactos, no contra la prosa)

- `fly_loop_paths.json`: **0** aristas directas retina→motora de 65,947 aristas de salida
  retinianas; primer contacto a 2 saltos (23 de 708), grueso a 3 (700), las 708 a 4;
  aristas directas esperadas bajo el nulo topológico **283.7** (el «~284» citado).
- `fly_loop_probe.json`: `transfer_final` real **3.79e-06**; nulos de pesos permutados
  1.4–3.1e-05; pesos al azar 1.3–3.3e-05; **nulos topológicos 8.7–9.9e-02**. La afirmación
  central —permutar o redibujar los 25.56 M de pesos deja la atenuación dentro de un orden
  de magnitud; redibujar los blancos la rompe por $10^4$— es exactamente lo que dicen los
  datos. `motor_live_frac = 1.000` en las diez topologías: el cero no es saturación.
- Disparo estocástico: Hamming bulk 2,537 menos la contribución retiniana exacta 2,027.8 da
  los **509** volteos río abajo; Hamming motor **0.0** en los 12 ciclos.
- La disciplina epistémica del arco (escalera de afirmaciones de §6, la retractación del
  «32×», el nulo mal rotulado atrapado y propagado, el `0.0000` resuelto a 4.71e-08, la
  pseudoreplicación declarada, el «n=1, no defiendo el 4× como significativo») es correcta
  y poco común. Nada de lo que sigue la contradice.

## 1. Dos diagnósticos estructurales

### 1.1 Se instanció la Definición 1; los huecos abiertos viven en la Definición 7

§2.2 del paper: «El entorno no es pasivo. Tiene sus propias virtudes, necesidades y
condiciones; produce su propia conducta $b^{E}$». El objeto de los problemas abiertos es el
mapa acoplado $F$ sobre $x=(p,p',E,E')$ — cuatro ecuaciones, dos jugadores que se
autodestilan contra sus *teachers* EMA.

Ahora, las filas de §5 que llevan la marca **«no probada contra ningún sistema externo»**
—la que §0 del arco cita como motivación— son **todas de dos jugadores**:

| Fila de §5 | Jugadores | ¿La alcanza CartPole? |
|---|---|---|
| El juego saciado de dos jugadores es multiestable en un abierto | 2 | no |
| Repertorio compartido no implica identidad compartida ($T_c=\sigma_{\min}(C)$) | 2 | no |
| Retardo y signo ($bc>0$ nunca desestabiliza) | 2 | no |
| El acoplamiento cruzado no desplaza la tasa de la brecha | 2 | no |

CartPole no tiene $V$, ni $N$, ni $C$, ni regla propia, y no se adapta: **no es un segundo
jugador**. El arco no podía tocar esas filas ni con un resultado positivo. No es un fallo de
medición, es de alcance — y se arregla cambiando una sola cosa: **que $E$ sea un segundo
cerebro de mosca**.

*(Nota interna del arco: §6 ya dice «nada de esto toca el paper todavía», que es correcto;
§0 dice lo contrario. Las dos framings conviven en el mismo archivo.)*

### 1.2 Se midió a esfuerzo constante, que el paper demuestra no identificante

Observación 2 (§3.2): «A esfuerzo constante $v_0$ se observa $\dot s = u(v_0)-v_0$: el
valor de la reacción en un punto, **nada de su pendiente**.»

El protocolo del arco fija el *drive* retiniano y varía **qué patrón** se presenta; nunca
varía la **magnitud** del esfuerzo. Es exactamente el régimen donde el teorema dice que la
pendiente es irrecuperable. El $I(E;B)=0$ reportado no es, entonces, un hecho sobre la
mosca: es la predicción de la Observación 2 sobre el diseño. La Proposición 2 da el diseño
mínimo viable —dos niveles, $\hat\gamma = 1 + \Delta\dot s/\Delta v$— y el arco corrió uno.

## 2. Los experimentos

Cada uno con lo que prueba, el protocolo, la predicción del paper, **qué lo falsaría**, y el
costo. Ordenados por lo que haría correr primero.

### Barrido de ganancia (E0) — **CORRIDO 2026-09-18: el encuadre absoluto se refuta**

**Prueba:** si el titular de §5.5 («la barrera es anatómica, no sináptica») es sobre la
mosca o sobre la normalización.

La columna-normalización **fabrica** $\rho=1$ — el propio arco lo dice en §5.1 y §6. Ganancia
unitaria por salto con promedio de fan-in produce decaimiento geométrico con la profundidad
**por construcción**. Barrer una ganancia global $g$ sobre $W$ en
$\rho\in\{0.5,0.9,1.0,1.1,1.5,2.0\}$ y re-medir `transfer_final`.

- **Predicción si la barrera es anatómica:** la transferencia se mantiene ~$10^{-6}$, o al
  menos no sigue $\rho^{\text{profundidad}}$.
- **Falsador:** transferencia $\approx\rho^{3}\cdot$const. Entonces el titular debe
  reescribirse como «a ganancia unitaria, la profundidad cuesta tres décadas», que es una
  afirmación mucho más débil.

**Resultado (`artifacts/fly_loop_gain.json`):** ni plana ni $g^3$ — **2,382× sobre un rango de
ganancia de 4×**, exponente efectivo $\approx5.6$ (más empinado que $g^3$ porque la densidad
sube 0.188→0.443 y corre el punto de operación de la sigmoide). La regla preregistrada no
dispara en ninguna de sus dos ramas; la lectura que queda es **el nivel absoluto es de la
ganancia**. Detalle en §5.6 del documento del arco.

Ya corrió (veredicto arriba): el titular absoluto de §5.5 no era defendible y se
reescribió —las moscas reales enrutan fotorreceptores a comando motor por esta
misma anatomía, así que «la barrera es anatómica» sin decir a qué ganancia era
la afirmación que contradecían volando.

### Prueba de temperatura crítica en dos cerebros (E1) — repertorio compartido: el test $T_c=\sigma_{\min}(C)$

**El mejor experimento disponible**, porque es la única predicción **sin parámetros libres**
que el paper hace sobre un grafo biológico real.

**Prueba:** «dos agentes con el mismo repertorio centrado $C$ comparten identidad sólo por
debajo de $T_c=\sigma_{\min}(C)$; por encima el equilibrio simétrico es silla y se
diferencian de forma continua, con $\|p-e\|^2/4\approx1-(T_c/T)^2$» (§5, K.13).

**Por qué es el correcto:** dos copias del mismo conectoma dan repertorio compartido **por
construcción** — no hay que argumentarlo. Y $\sigma_{\min}(C)$ se computa del grafo, así que
el paper dice dónde está la transición **antes** de correr el barrido.

**Protocolo:** dos instancias MaleCNS, cada una leyendo la piscina motora de la otra como
*drive* sensorial (ése es $b^E$). Con los *teachers* EMA de §2.2 — no se pueden saltear, son
parte de $F$. Barrer $T$ a través del $\sigma_{\min}$ computado. Medir (a) si el estado
simétrico $p=e$ pierde estabilidad, (b) dónde, (c) el exponente de amplitud.

- **Predice:** umbral en $\sigma_{\min}(C)$; amplitud en $1.95$–$2.15$ veces
  $\sqrt{1-(T_c/T)^2}$.
- **Falsa:** un par simétrico estable con $T>\sigma_{\min}(C)$; un onset discontinuo; una
  amplitud fuera de esa banda.

**La parte difícil, que hay que declarar en el writeup:** computar $\sigma_{\min}$ sobre una
matriz dispersa $164{,}587^2$ no es gratis (ARPACK con *shift-invert*, o restringir a un
bloque bien definido, p. ej. lóbulo óptico → cerebro central). Y **obliga** a comprometerse
con una de las tres lecturas de §2 sobre qué es $C$. Eso es una ventaja: convierte una
ambigüedad de modelado en un compromiso medible.

### Conteo de multiestabilidad en cerebros distintos (E2) — dos cerebros *distintos* — **CORRIDO 2026-09-23 sobre pares de bancos: 0/8 multiestables, sin conclusión**

**Prueba:** la estabilidad rápida global es falsa — 7 de 24 instancias con repertorios distintos tienen dos
equilibrios estables.

**Protocolo:** aparear conectomas no idénticos (MaleCNS ↔ FlyWire hembra, o hemisferio
izquierdo ↔ derecho del mismo cerebro, o adulto ↔ larval). ~24 apareamientos, 12 inits
aleatorios cada uno, contar puntos fijos estables distintos a residuo $10^{-8}$.

**Resultado (`artifacts/bank_pairs_probe.json`, primera versión del protocolo sobre
bancos: 4 pares × 2 semillas, bancos normalizados a norma de fila unitaria): 0/8 con
$\ge2$ atractores.** Compatible con azar contra la tasa sintética (29 %): sin conclusión
en ningún sentido — ni extiende la refutación ni apoya la estabilidad global. Queda el
barrido a ~24 apareamientos de la prescripción original.

- **Predice:** una fracción no nula con ≥2 atractores.
- **Falsa:** todo apareamiento converge a un punto desde todo init — que sería evidencia *a
  favor* de una estabilidad rápida global que el paper declara falsa, y por lo tanto **el resultado más
  interesante posible**.

Es el que de verdad podría mover el paper, en cualquiera de las dos direcciones.

### Medición del acoplamiento por perturbación del esfuerzo (E3) — **CORRIDA 2026-09-22: pendiente cero robusta, retira «libertad = 0» al revés** (barato; arregla el diagnóstico 1.2)

**Prueba:** la Proposición 2 sobre un sustrato real.

**Protocolo:** definir el esfuerzo $v$ como **magnitud** del *drive* retiniano (no patrón).
Sondear en $v_1$ y $v_2=1.2\,v_1$ con el entorno estacionario. Computar
$\hat\gamma=1+\Delta\dot s/\Delta v$. Barrer el punto de operación.

- **Predice:** una curva $\gamma(v)$ — régimen libre, filo, régimen cautivo.
- **No falsa nada por sí solo**, pero produce la primera medición de la cantidad central del
  paper sobre un grafo biológico, y retira el encuadre «libertad=0», que hoy es un artefacto
  de medir a esfuerzo constante.

Correrlo aunque no se corra nada más: es la prescripción del propio paper y casi no cuesta.

**Resultado (`artifacts/fly_effort_gamma.json`, CORRIDO 2026-09-22): $\hat\gamma\approx0$
robusto.** Tres puntos de operación ($\alpha=0.7,1.0,1.4$), pasos relativos
$0.20/0.10/0.05$, 6 patrones fijos, init apareado: la pendiente es $|\hat\gamma|<0.05$
en los tres puntos y en las tres lecturas (margen, media motora, DN). La perilla llega
al grafo (densidad bulk $0.217\to0.226$ con $\alpha$) pero el comando no la sigue —
ni en transitorio (ciclo 1–2 idénticos a $10^{-4}$ de $\alpha=0.2$ a $3.0$) ni asentado.
Lectura: entorno inerte → $1-\gamma=1$, libertad-de-meta máxima, no cautiverio. Esto
**retira** el encuadre «libertad $=0$» en la dirección contraria a la temida: el cero no
era cautiverio mal medido, era libertad mal leída. Mapeo declarado: P = sensorio
retiniano (esfuerzo = intensidad del drive), E = cerebro río abajo (respuesta =
comando motor). Guardas: `tests/test_fly_effort_gamma.py` (pendiente cero +
perilla-viva + no-vacuidad).

### Control del atajo retina→motora (E4) — el control que faltaba — **CORRIDO 2026-09-18: el mecanismo se CONFIRMA**

El nulo topológico destruye la anatomía **globalmente**, no sólo el atajo retina→motora.
Para atribuir el $2\times10^4$ específicamente a la ausencia de aristas monosinápticas, hace
falta un nulo que **inserte ~284 aristas directas retina→motora y no cambie nada más**. El
código existente lo construye en veinte líneas.

- **Predice (si la lectura es correcta):** ese nulo solo recupera la mayor parte del $10^4$.
- **Falsa:** no lo recupera, y la brecha de transferencia es sobre estructura global, no
  sobre el atajo.

**Resultado (`artifacts/fly_loop_shortcut.json`): predicción confirmada.** Retargetear 284
aristas de 25.56 M (el 0.001 % del grafo), conservando grados de salida y pesos, sube la
transferencia de 3.79e-06 a 6.5e-02–8.5e-02: **17,100×–22,300×**, o sea el **65–97 %** de lo
que consigue el nulo topológico completo (23,100×–26,200×). Y la comparación queda limpia como
ninguna otra del arco: la divergencia *bulk* es **idéntica a cinco cifras** (1.241618e-02 vs
1.241685e-02), mientras el topológico sí la movía. La profundidad sináptica **es** el
mecanismo.

### Prueba de retardo y signo (E5) — **CORRIDA 2026-09-23 sobre pares de bancos: umbral preservado k=0..6, sup<1**

Una vez que la prueba de temperatura crítica dé un mapa acoplado genuino, hay bloques cruzados reales $b,c$ entre los dos
agentes. Medir $\mathrm{sign}(bc)$, computar $\rho+\kappa$, agregar retardo de observación
$k$, chequear desestabilización.

**Resultado (`artifacts/bank_pairs_probe.json`): en los 4 pares (8 corridas) el
umbral $k=0$ se preserva idéntico en $k=1..6$, el sup por debajo queda $<1$, el
margen $\rho+\kappa<1$ y el gap de volteo es 0.** Primera confirmación externa
de la mitad «nunca desestabiliza» (para estos acoplamientos).

- **Predice:** 0 desestabilizaciones entre bloques simétricos con $bc>0$; posible con
  $bc<0$; seguridad dentro de $\rho+\kappa<1$.

## 3. Dos arreglos de redacción, independientes de los experimentos

1. **La lectora es la junta más débil del arco.** Una proyección Rademacher fija sobre 708
   motoras no es una conducta; el $b=\sum_i w_i V_i$ del paper tiene estructura que esa
   lectora tira. Usar la organización de neuronas descendentes del propio conectoma, o
   derivar $b$ de los pesos de salida. «Ingeniería declarada con semilla fija anterior» es
   buena defensa contra el *cherry-picking*, pero no contra medir el objeto equivocado.
2. **§6 del arco contradice a §5.5.6 del mismo archivo** sobre qué hace `null_rewire`
   (corregido 2026-09-18 al persistir este documento; la docstring del código ya estaba bien).

## 4. La condición de abandono

El arco no tiene hoy ninguna: puede absorber cualquier resultado. Antes de construir
cualquiera de estos experimentos hay que escribir **qué resultado haría abandonar el mapeo
conectoma-como-$p$**. Propuesta para discutir: si la prueba de temperatura crítica corre limpio y el umbral de
diferenciación **no** cae en $\sigma_{\min}(C)$ dentro de un factor 2, con el par acoplado
genuinamente instanciado y la lectura de $C$ declarada de antemano, entonces la Definición 7
no describe a este sustrato y el mapeo se retira — no se re-parametriza.

## 5. Orden recomendado

1. ~~**barrido de ganancia** y **control del atajo**~~ **HECHOS 2026-09-18.** Veredicto partido: el control **confirma** el mecanismo
   (la brecha con los nulos es anatómica), el barrido **refuta** el encuadre absoluto (el nivel es de
   la ganancia). Título de §5.5 corregido a «la anatomía fija el contraste; la ganancia fija
   el nivel».
2. **Prueba de temperatura crítica**: la única predicción sin parámetros libres sobre un grafo biológico real. Si $T_c$
   cae sobre $\sigma_{\min}(C)$ en un cerebro de mosca, eso es una oración publicable.
3. **Medición por perturbación** en paralelo (barato, y arregla el diagnóstico 1.2).
4. **Conteo de multiestabilidad** y **prueba de retardo y signo** después de la **prueba de temperatura crítica**, porque ambas necesitan el mapa acoplado que ésta construye.

*Lección de secuenciación, para el próximo arco:* la sonda `--mode paths` es anatomía pura,
cuesta segundos, no necesita dinámica, y habría predicho todo el desenlace de §5.2–§5.4 el
primer día. Correr la sonda estructural barata antes que la dinámica cara.
