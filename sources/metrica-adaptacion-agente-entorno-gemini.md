# Vector p en matriz-entorno E: disonancia y métrica de adaptación

> Sesión exportada desde Gemini — 2026-07-27
> Fuente primaria **cruda** `[P]`. No es texto candidato al paper; no ha pasado
> por el proceso creativo→riguroso→adversarial→Coq. Conserva procedencia.
> Notación libre — usa `p`, `E`, `t`, `D`, `L`, `V`, `F` con significados
> **propios de esta sesión**, no los canónicos de `NUCLEO.md` (ver nota de
> conflicto de notación al final).

## Planteo original

> Estoy representando un vector `p` dentro de una matriz-entorno `E`. Quiero
> hacer la equivalencia con frecuencias `t`, medidas de disonancia.

### 1. Transformación (de `p` a frecuencias `t`)

`p` es un estado de `n` dimensiones; `E` (de `m×n`) es un mapeo lineal que lo
traduce a un vector `t` de `m` frecuencias (Hz):

```
t = E · p
```

Si `E` es un "entorno" genuino, sus valores pueden ser dinámicos (cambiar con
variables externas), modificando cómo `p` se traduce en sonido.

### 2. Medida de disonancia (modelo psicoacústico)

Modelo estándar (Plomp & Levelt; parametrizado por Sethares): la disonancia
`d(f₁,f₂)` entre dos frecuencias depende de la interacción física en la banda
crítica del oído — máxima en ~1/4 del ancho de banda crítica, decae a cero en
unísono y en separación grande. Curva típica: resta de dos exponenciales.

Disonancia total del vector `t` (suma sobre todos los pares):

```
D = Σ_{i=1}^{m} Σ_{j=i+1}^{m} d(t_i, t_j)
```

## Pregunta 2: métrica de adaptación de un agente a su entorno

Continuando con `p` (estado del agente) operando dentro de `E` (entorno),
tres formalizaciones estándar, cada una con su propia noción de "adaptado":

### A. Minimización de error/tensión (algebraico)

Si `E` impone una condición ideal `t_ideal`, la función de pérdida es

```
L(p) = ‖E·p − t_ideal‖²
```

Adaptación perfecta ⟺ `L(p) → 0`. Base de descenso de gradiente: el agente
ajusta `p` para reducir este error.

### B. Maximización de recompensa (aprendizaje por refuerzo)

Con recompensa escalar `r_t` emitida por el entorno en cada paso y factor de
descuento `γ`:

```
V(p) = E[ Σ_{t=0}^{∞} γ^t r_t ]
```

Agente adaptado = política que maximiza `V`.

### C. Minimización de energía libre variacional (Friston, inferencia activa)

```
F = E_q[ log q(s) − log p(o,s) ]
```

con `o` observaciones del entorno, `s` estados internos del agente, `q` la
aproximación variacional. Agente adaptado = `F` baja = el entorno es
predecible para el agente.

## Nota de conflicto de notación (sin resolver aquí)

Esta sesión usa `p`, `E`, `F`, `γ` con significados **propios**, distintos de
los canónicos del proyecto:

- Aquí `γ` es el factor de descuento de RL (B); en el proyecto, `γ` es el
  acoplamiento agente↔entorno y `1−γ` es la libertad-de-meta
  (`NUCLEO.md`, `sources/ciencias-sociales-computacionales.md` §3).
- Aquí `F` es energía libre variacional (Friston, C); el proyecto ya tiene
  una `𝓕 = −ln Z` (energía libre, Apéndice C del paper, ver
  `sources/kl-filter-sc.md`) — **misma familia conceptual (Friston/Jaynes),
  pero no verificado que sea el mismo objeto matemático** hasta cotejar
  definiciones línea por línea.
- Aquí `E` es una matriz `m×n` de proyección lineal a un espacio de
  frecuencias; el `E` canónico del proyecto es la matriz/red-entorno de
  `sources/ciencias-sociales-computacionales.md` §1 (`p ↔ E`, individuo↔
  estructura). Ambos usan "p vector, E matriz-entorno" — **posible mismo
  molde conceptual**, no verificado como la misma construcción.

## Integración con el corpus (proceso `source-integration` ejecutado, 2026-07-27)

Pasada completa: 1-4 hechas (barrido del proyecto entero, no sólo lo que esta
nota mencionaba); 5 (Coq) no aplica, esta nota no trae `.v`; 6 — ninguna
conexión llegó al umbral de tocar `manuscript/paper.md`, ver veredicto.

**Corrección a lo escrito antes de correr el proceso.** La última viñeta de
la versión previa de esta sección decía que la disonancia acústica "no tiene
análogo identificado en el corpus actual". **Falso** — existe
`sources/disonancia-reglas.md` (idea del usuario, 2026-07-09, checkpoint
`bibliografia.md §20`), con las **mismas** referencias (Plomp & Levelt 1965,
Sethares 2005) ya verificadas, preguntándose exactamente si la interacción
entre la regla de `P` y la regla de `E` puede leerse como disonancia. Corrijo
aquí en vez de dejarlo pasar (STYLE_GUIDE / disciplina de corrección de
errores in situ).

**Conexión fuerte, ya construida, con un hueco identificado que esta sesión
NO cierra.** `sources/disonancia-reglas.md` §3-4 explica por qué la
traducción directa no es inmediata: la curva de Plomp–Levelt/Sethares mide
conflicto entre **dos osciladores**, y el paper sólo tiene **una** frecuencia
exacta para el juego lento acoplado en conjunto ($\omega=\sqrt{2/D}$,
Proposición 8(iv)) — no dos frecuencias propias separadas
$\omega_P\neq\omega_E$, una por jugador. El framing de esta sesión
($t=E\cdot p$, un vector de $m$ frecuencias a partir de **un** vector de
estado y **una** matriz) tampoco provee esa segunda frecuencia independiente:
sigue siendo una única transformación lineal, no dos osciladores acoplados
con frecuencias propias distintas. **No cierra el hueco** que
`disonancia-reglas.md §4` señala como lo que falta (ítem 1: generalizar
Proposición 8 a frecuencias propias por jugador antes de preguntar por la
curva de disonancia). Vale la pena, sin embargo, que ambas notas ahora se
referencien: quedó anotado aquí; no se tocó `disonancia-reglas.md` sin pedido
explícito.

**Conexión confirmada, mismo objeto ya canónico — Opción C (energía libre
de Friston).** El proyecto ya tiene $\mathcal{F}=-\ln Z$ (Gibbs/Jaynes 1957,
Friston 2010, ambos verificados en `bibliografia.md §13`), documentado en
`sources/shannon-entropia-informacion.md` y `sources/procesamiento-predictivo.md`,
y con el resultado más fuerte (softmax = minimizador KL-óptimo de un
funcional variacional, Coq-verificado `GibbsVariationalKL.v`) en
`sources/kl-filter-sc.md`. La $F=E_q[\log q(s)-\log p(o,s)]$ de esta sesión
es la forma ELBO estándar del mismo objeto (Friston 2010) — **misma familia
verificada, no un objeto nuevo**. No se cotejó línea por línea si $q,s,o$ de
esta sesión mapean exactamente a $q,w,Z$ de `kl-filter-sc.md` (ejercicio
mecánico, no hecho aquí por no aportar nada nuevo al resultado ya probado).

**Conexión confirmada, candidata a segunda lectura no verificada — Opción B
(valor de RL) frente a `𝔈` (empoderamiento).** `sources/complejidad-combinatoria.md`
§4b/§4c ya tiene una propuesta de lectura para "seguir jugando" (paper §2.3):
el empoderamiento `𝔈:=max I(acción;estado_{t+k})` (Klyubin, Polani & Nehaniv
2005). La función de valor $V(p)=\mathbb E[\sum\gamma^t r_t]$ de esta sesión
es una **propuesta distinta** para el mismo hueco conceptual del paper — ni
reemplaza ni se identifica con `𝔈`; el propio §4b ya se cuida de decir que
"no está probado que `𝔈` gobierne ninguna dinámica del paper", así que
tampoco hay una lectura incumbente que desplazar. Si se desarrolla, debe
presentarse como una **tercera** propuesta de lectura de "seguir jugando"
(junto a `𝔈` y al punto focal de Schelling ya señalado en
`ciencias-sociales-computacionales.md` §1), no como LA métrica.

**Conexión confirmada — framing `p↔E`.** Ya señalado correctamente en la
sección anterior de esta nota: coincide con
`sources/ciencias-sociales-computacionales.md` §1. Confirmado tras leer esa
nota completa — nada que corregir, sólo confirmar.

**Conexión confirmada, misma maquinaria genérica, sin pregunta común —
Opción A.** `L(p)=\|E\cdot p-t_{ideal}\|^2` es la misma familia de objeto
(proyección lineal + norma cuadrática) que el hueco de normas de operador
(`PopoviciuVarianceBound.v`, ∅ en `sources/coq-verification-table.md`) y que
`sources/proyeccion-sentido-subespacio-gemini.md` — vecindad de herramientas,
no una pregunta compartida; no amerita cotejo mayor.

**Veredicto original — no tocar `manuscript/paper.md`.** Cada candidato de
esta sesión, o (a) duplica un objeto ya citado/verificado sin aportar
contenido nuevo (Friston/`𝓕`, framing `p↔E`), o (b) es una lectura
alternativa no demostrada de un problema ya abierto y marcado como tal en el
paper (§2.3 opcionalidad, §5 ítem 6 disonancia) — competir con lecturas ya
igualmente no probadas, sin ventaja añadida. Ninguna pieza de **esta sesión**
pasó el filtro riguroso con contenido nuevo suficiente para "add"/"integrate".

**Actualización (2026-07-27, pedido explícito del usuario: integrar lo
repetido, seguir el hilo abierto, meta = simplificar el paper).** Lo
"repetido" se integró como señaladores de una línea, sin contenido nuevo, en
`sources/kl-filter-sc.md` §6 y `sources/ciencias-sociales-computacionales.md`
(el propio `p↔E`). El hilo "abierto" que sí se siguió no es esta sesión en
sí, sino el disparador que reactivó: revisar por qué exactamente
`disonancia-reglas.md` sigue bloqueado. Ese trabajo (hallazgo estructural:
un sistema $2\times2$ sólo puede dar un par de autovalores conjugados, nunca
dos frecuencias independientes; hace falta $m_P,m_E\ge2$) vive en
`sources/disonancia-reglas.md §6`, no aquí — esta nota no lo produjo, sólo lo
disparó. Ese hallazgo sí se usó para **precisar** (no expandir)
`manuscript/paper.md` §5 ítem 6: mismo contenido, redacción más exacta sobre
por qué la Proposición 8 no alcanza. Ningún otro punto de esta nota se aplicó
al paper.
