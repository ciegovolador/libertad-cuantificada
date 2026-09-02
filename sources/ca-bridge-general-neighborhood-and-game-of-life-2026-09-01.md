src: investigación propia (Claude Code, sesión 2026-09-01), continuando
  `sources/ca-bridge-worked-example-2026-09-01.md` a pedido explícito del usuario
  ("2 and 3 double down in research") tras aprobar sólo la integración #1 (el lab de
  esfuerzo vectorial) y pedir profundizar #2 (el puente AC↔atención) y #3 (reglas
  discretas) sin tocar `paper.md` todavía.
title: El puente AC↔atención generaliza a vecindarios de Moore — Conway's Game of Life
  satisface las Proposiciones 16/17 con margen, y las reglas "lineales" del propio
  paper resultan ser las únicas siempre-robustas
o/: Claude Code (sesión 2026-09-01)
coq: no aplica — verificación numérica en Python puro (`numpy`), no una demostración.

# El puente AC↔atención más allá del caso elemental de 3 bits

## 1. De dónde sale esto

`sources/ca-bridge-worked-example-2026-09-01.md` verificó las Proposiciones 16/17/18 de
Apéndice L.3 contra el caso más simple posible: AC elemental 1D, radio 1, vecindario de
3 bits, `m=8`. Ese documento ya proponía (§7) integrar el resultado a `paper.md`; el
usuario pidió mantenerlo en investigación en vez de integrarlo todavía. Esta nota hace
dos cosas que ese primer documento dejaba sin tocar: (a) deriva la fórmula de `g` para
un vecindario de **cualquier** tamaño `n`, no sólo `n=3`, y (b) la corre contra **el
propio Juego de la Vida de Conway** —el ejemplo ancla del paper en §4/Apéndice F, no un
AC elemental genérico— con vecindario de Moore, `n=9` bits (la celda más sus 8 vecinos).

## 2. La fórmula general de `g`, derivada a mano y verificada

Las `2^n` claves son los vértices del hipercubo `{-1,+1}^n` normalizado. Dos claves
cuyas triplas de bits difieren en `k` posiciones tienen producto interno sin normalizar
`n-2k` (cada bit que difiere resta 2 en vez de sumar 1, generalizando el cálculo de
`ca-bridge-worked-example-2026-09-01.md` §3 de `n=3` a `n` general). Normalizando por
`sqrt(n)`:

    <C_i,C_j> = (n-2k)/n

El máximo sobre `j≠i` ocurre en `k=1` (voltear un solo bit, el vecino más cercano en
distancia de Hamming), dando `(n-2)/n`, y por vértice-transitividad del hipercubo esto
es **uniforme sobre las `2^n` claves** para cualquier `n`, exactamente como en el caso
`n=3`. Por lo tanto:

    g(n) = 1 - (n-2)/n = 2/n     (exacto, uniforme, para todo n≥1)

`g(3)=2/3` recupera el resultado de `ca-bridge-worked-example-2026-09-01.md`. Verificado
por cómputo directo (no sólo por la fórmula) para `n=3` (`g=0.666667`) y `n=9`
(`g=0.222222`), ambos coincidiendo con `2/n` a precisión de máquina, y `g` uniforme
sobre las `2^n` claves confirmado explícitamente en ambos casos (no asumido de la
vértice-transitividad, sino recalculado fila por fila).

## 3. El Juego de la Vida satisface las Proposiciones 16 y 17 con margen

Vecindario de Moore (`n=9`: la celda misma más sus 8 vecinos), `m=2^9=512`
vecindarios posibles, regla = Conway's Game of Life (nace con exactamente 3 vecinos
vivos, sobrevive con 2 o 3). Con `g=2/9`, `V_max=1`, `delta_A=2`:

    T* = g / ln(4·V_max·(m-1)/delta_A) = (2/9) / ln(1022) ≈ 0.032069

Barrido completo sobre las **512** vecindarios (no una muestra) a `T=T*`:
desvío máximo `|b(T)-V_i*| = 0.015553`, cota de la Proposición 16 `= 1.0` — se sostiene
con margen amplio; **0 de 512** vecindarios redondean mal a esa temperatura (la garantía
de la Proposición 16(iii) se cumple exactamente, no al límite). El patrón "cota floja
pero nunca violada" ya visto en Regla 110/30 (`ca-bridge-worked-example-2026-09-01.md`
§4) se repite a una escala 64× más grande.

**El margen de conservadurismo de `T*` es consistente entre escalas.** Búsqueda binaria
del punto real donde el redondeo empieza a fallar (no sólo dónde la Proposición 16(iii)
lo garantiza): para el Juego de la Vida, el fallo real aparece en `T≈0.1072`, es decir
`T*` es conservador por un factor `≈3.34`. Esto cae dentro del rango encontrado para las
256 reglas elementales en `ca-bridge-worked-example-2026-09-01.md` (media `≈2.89`,
rango `1.96`–`4.33`) — el mismo margen de conservadurismo de `T*`, a una escala de
vecindario 64 veces mayor (`m=512` contra `m=8`). Esto no estaba garantizado a priori:
`T*` podría haberse vuelto arbitrariamente más (o menos) conservador al escalar `n`: no
lo hace, al menos en este rango.

## 4. Hallazgo no buscado: las reglas "lineales" del propio paper son las únicas
   siempre-robustas

Al barrer las **256 reglas elementales completas** (no sólo 110/30) buscando la
temperatura de fallo empírico, **48 de 256** reglas nunca fallan el redondeo en el rango
`T∈(T^*,3T^*]` explorado. Esas 48 reglas tienen todas exactamente 4 unos en su tabla de
8 bits (con dos excepciones triviales: la regla `0`, todo-cero, y la regla `255`,
todo-uno) — es decir, son las reglas **balanceadas** (mitad ceros, mitad unos). Entre
esas 48 están, verificado explícitamente, **las reglas 90 y 150** — que Apéndice F.4 del
propio paper ya nombra como *"exactamente las lineales"* (las reglas aditivas sobre
`GF(2)`, ver `manuscript/paper.md`, sección de la interpolación de Lagrange/forma normal
algebraica).

Esto conecta dos objetos del paper que hasta ahora vivían en apéndices distintos sin
vínculo cuantitativo explícito: la **linealidad algebraica** de una regla (F.4, sobre
`GF(2)`) y su **robustez del puente de bisimulación** (L.3, sobre el margen de
temperatura antes de que el redondeo blando deje de recuperar la regla dura). No se
afirma una equivalencia general aquí —el conjunto de 48 reglas balanceadas-nunca-fallan
es más amplio que sólo las 2 reglas lineales (90, 150 son sólo 2 de las 48)—, pero la
inclusión (lineal ⟹ balanceada ⟹ en el conjunto robusto observado) es consistente y no
trivial: no había ninguna razón *a priori* para que las dos reglas que el paper ya elige
nombrar por su linealidad terminaran también siendo parte del conjunto más robusto frente
al redondeo blando.

## 5. Qué es esto y qué no es

Igual que `ca-bridge-worked-example-2026-09-01.md`: **no** es un resultado nuevo sobre
las Proposiciones 16-18, que ya están demostradas en prosa. Es la extensión de su
verificación numérica (a) a vecindarios de tamaño arbitrario, con la fórmula cerrada
`g(n)=2/n` derivada y confirmada, y (b) específicamente al propio ejemplo ancla del
paper —el Juego de la Vida— en vez de sólo autómatas elementales 1D. El hallazgo de la
§4 (reglas balanceadas más robustas, incluyendo las dos reglas lineales ya nombradas) es
genuinamente nuevo como observación empírica, no como teorema — no se ha intentado (ni
se afirma tener) una demostración de por qué el balance de la tabla de regla se
correlaciona con la robustez del redondeo.

## 6. Integración — aplicada (2026-09-02, commit `68b6e47`)

`g(n)=2/n` y el Juego de la Vida como instancia verificada están en Apéndice F.6, como
se proponía. La pregunta abierta de §5 ("¿por qué la linealidad algebraica se
correlaciona con la robustez?") no se cerró —sigue abierta, ahora en el propio cierre de
Apéndice L.4/Proposición 21—, pero dejó de ser sólo una correlación empírica: L.4 prueba
que linealidad **es suficiente** (no sólo correlacionada) para robustez incondicional en
`T`, y que balanceada-o-constante **es necesaria**; lo que queda abierto es más angosto
que lo que este documento dejaba abierto — ver
`sources/ca-bridge-noise-operator-fourier-analysis-2026-09-01.md`.
