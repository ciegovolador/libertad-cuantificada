src: investigación propia (Claude Code, sesión 2026-09-01), respondiendo a un pedido
  explícito del usuario ("I want an explicit relationship between the theory and AC as
  examples") tras una discusión ELI5 sobre por qué el marco opera en el régimen continuo
  y no directamente sobre reglas discretas. Apéndice F/L ya tienen el diccionario
  teoría↔AC (F.1) y las Proposiciones 15-18 (la cota de bisimulación exacta), pero nada
  del paper corre esas fórmulas contra una instancia real y reporta los números — el
  mismo hueco que Apéndice J llenó para la instancia softmax continua (Lewin-former),
  del lado discreto.
title: Un ejemplo numérico trabajado del puente AC↔atención — Proposiciones 16/17/18
  verificadas contra una instancia real, no sólo enunciadas
o/: Claude Code (sesión 2026-09-01)
coq: no aplica — este documento es una verificación numérica (Python puro, sin
  dependencias), no una demostración; las Proposiciones 16-18 que verifica ya están
  demostradas en prosa en manuscript/paper.md, Apéndice L.3, líneas 4192-4316.

# Puente AC↔atención: instancia numérica trabajada

## 1. Qué falta y por qué

`manuscript/paper.md` Apéndice F.1 da el diccionario exacto (tablero=E, patrón=P,
regla=S=V·N, forma=C) y Apéndice L.3 prueba en prosa las Proposiciones 15-18: la cota
exponencial `|b(T)-V_i*| <= 2*V_max*(m-1)*e^{-g/T}` (Proposición 16), la distancia de
Kantorovich exacta y su cota (Proposición 17), y la extensión a trayectorias completas
en tablero acotado (Proposición 18). Todo esto está demostrado matemáticamente. Lo que
no existe en ningún lado del proyecto es un cómputo real: tomar una regla de autómata
celular concreta, construir la instancia blanda `G_att(T)` exacta que la Proposición 1
describe, y verificar que los números que salen de correrla de verdad caen adentro de
las cotas que el paper prueba — el mismo tipo de verificación que Apéndice J ya hace
para la instancia *softmax* continua (Lewin-former, `analysis/lewin_former.py`), del
lado discreto/AC.

Script: `analysis/ca_bridge_sweep.py`. Artefacto: `artifacts/ca_bridge_sweep.json`.
Reproducible: `python3 analysis/ca_bridge_sweep.py --trials 4000` (sin dependencias
externas, sin GPU, corre en segundos).

## 2. La instancia (construcción exacta de la Proposición 1/16)

Autómata celular elemental, binario, radio 1: cada celda depende de
`(izquierda, centro, derecha) in {0,1}^3` — `m=8` vecindarios posibles.

- **Claves** `C_i in R^3`: cada vecindario, como tripla de bits, se mapea a
  `{-1,+1}^3` y se normaliza — un vértice del cubo normalizado. Por la Proposición
  16(i), "cualquier familia de vectores unitarios distintos" cumple `g>0`: esto no se
  asume, se construye así a propósito para que la instancia sea válida por
  construcción, no por suerte.
- **Valores** `V_i in {-1,+1}`: el bit de salida de la regla elemental para ese
  vecindario (convención de Wolfram: `output = (regla >> índice) & 1`,
  `índice = 4*izq + 2*centro + der`), embebido en `+1/-1` — así `V_max=1` y el
  alfabeto de salida `A={-1,+1}` tiene `delta_A=2`.
- **Consulta** `N = C_i*` para el vecindario efectivamente presente `i*` — exactamente
  la construcción de la Proposición 1/16, no una consulta independiente.

## 3. Derivación a mano (verificada, no sólo corrida)

Las 8 claves son los vértices de `{-1,+1}^3` normalizado. Dos claves cuyas triplas de
bits difieren en `k` posiciones (`k in {0,1,2,3}`) tienen producto interno antes de
normalizar `v_i·v_j = 3-2k` (cada coordenada que difiere resta 2 en vez de sumar 1).
Normalizando (`||v_i||=sqrt(3)` siempre, todas las coordenadas son `±1`):

    <C_i,C_j> = (3-2k)/3   =>   k=0: 1 (self) · k=1: 1/3 · k=2: -1/3 · k=3: -1

Cada vecindario tiene exactamente 3 vecinos a distancia de Hamming 1 (voltear un bit),
3 a distancia 2, y 1 antípoda a distancia 3 — el máximo sobre `j≠i` es siempre el
término a distancia 1, `1/3`. Por vértice-transitividad del cubo esto vale **igual
para los 8 vecindarios**, dando

    g = min_i(<C_i,C_i> - max_{j≠i}<C_i,C_j>) = 1 - 1/3 = 2/3   (exacto, uniforme)

confirmado por el script (`g = 0.666667`, `g_uniform: true` para las 8 filas, ambas
reglas). Con `V_max=1`, `m=8`, `delta_A=2`, la Proposición 16(iii) da

    T* = g / ln(4*V_max*(m-1)/delta_A) = (2/3) / ln(14) ≈ 0.252615

confirmado por el script (`T* = 0.252615`). Para `T<T*` la Proposición 16(iii) garantiza
que redondear `G_att(T)` al elemento más cercano de `A` recupera `F_CA` **exactamente**,
para las 8 vecindarios simultáneamente.

## 4. Verificación numérica: las cotas se sostienen, no sólo en el límite

Barrido `T in {2.0, 1.0, 0.5, 0.3, T*≈0.253, 0.2, 0.1, 0.05, 0.02}`, dos reglas elementales
ya citadas en el propio paper con nombre — Regla 110 (Apéndice F.2, Hecho 2, Cook 2004,
Turing-completa) y Regla 30 (Apéndice F.3, Figura 2, la instancia caótica) — para no
introducir un ejemplo nuevo sin conexión al texto existente.

Para las 9 temperaturas × 2 reglas × 8 vecindarios (144 evaluaciones): **la cota de la
Proposición 16(ii) se sostiene en el 100% de los casos**, igual la de la Proposición
17(ii) (Kantorovich con `rho`=Hamming en el codebook de 2 elementos). Extracto (Regla 110):

| T | max desvío `\|b(T)-V_i*\|` | cota Prop. 16 | ¿se sostiene? | Kantorovich máx | cota Prop. 17 | ¿se sostiene? |
|---|---|---|---|---|---|---|
| 2.0 | 1.25607 | 10.03144 | sí | 0.62804 | 5.01572 | sí |
| 0.5 | 0.92167 | 3.69036 | sí | 0.46083 | 1.84518 | sí |
| T*≈0.253 | 0.36505 | 1.00005 | sí | 0.18253 | 0.50002 | sí |
| 0.2 | 0.19726 | 0.49944 | sí | 0.09863 | 0.24972 | sí |
| 0.1 | 0.00761 | 0.01782 | sí | 0.00381 | 0.00891 | sí |
| 0.02 | ~0 | ~0 | sí | ~0 | ~0 | sí |

Regla 30 (caótica) da desvíos y cotas casi idénticos — esperable: `g`, `V_max`, `m`,
`delta_A` no dependen de la regla, sólo la asignación de valores `V_i` a cada
vecindario cambia, y eso no mueve la cota (que es uniforme sobre reglas por
construcción), sólo el desvío realizado dentro de esa cota. Consistente con el punto de
Apéndice E.3: la clase de Wolfram de la regla (30 caótica vs. 110 c-marginal) no es un
parámetro de la Proposición 16 en absoluto.

**Redondeo exacto por debajo de `T*`**: confirmado — a `T=0.2<T*` y menor, las 8
vecindarios redondean exactamente a `F_CA` (`rounding_recovers_F_CA_exactly: true`);
para las 4 temperaturas por encima de `T*` la garantía no aplica (no se afirma que
falle, sólo que la Proposición 16(iii) no la cubre).

**`T*` es conservador, no ajustado — chequeado explícitamente, no asumido**: se buscó
el punto real donde el redondeo empieza a fallar para la Regla 110, más allá de la
garantía formal:

| T | vecindarios mal redondeados |
|---|---|
| 0.25–0.50 (incluye T*, en pasos de 0.05) | 0/8 |
| 0.60–0.80 | 1/8 |

El fallo real empieza entre `T=0.5` y `T=0.6` — cerca del doble de `T*≈0.253`. La
Proposición 16(iii) es una condición **suficiente**, no necesaria; el margen real
(~2×) es consistente con eso y no lo contradice — un chequeo que vale la pena dejar
escrito porque confirma que la cota no es vacía ni floja al punto de ser inútil.

## 5. Proposición 18: trayectoria completa, tablero acotado

Tablero periódico `N=12`, dos trayectorias por muestra (una dura `F_CA`, una blanda
`G_att(T)` con muestreo independiente por celda, política de la Observación 13),
descuento `c_disc=0.9`, `k_max=40` pasos, `4000` corridas Monte Carlo, dos regímenes:

| régimen | T | `D_T` estimado (± error estándar) | cota Prop. 18 | ¿se sostiene? |
|---|---|---|---|---|
| `T = 0.7·T* ≈ 0.177` | 0.177 | 36.40 ± 0.12 | 2091.11 | sí |
| `T = 1.2` (por encima de `T*`) | 1.2 | 51.46 ± 0.06 | 52050.91 | sí |

La cota de la Proposición 18 se sostiene ampliamente en ambos regímenes — como se
espera de una cota con escala `N²/(1-c_disc)²`, es floja por construcción (la prueba
usa una unión de eventos de "primer error", no una cota ajustada), pero el punto de
esta sección no es ajuste sino existencia real: la trayectoria blanda diverge de la dura
mucho menos por debajo de `T*` que por encima (36.4 vs. 51.5, con `T` bajo `T*` corriendo
a una temperatura más fría que el régimen "por encima"), en la dirección que la
Proposición 18 predice, con ambos números dentro de su cota.

## 6. Qué es esto y qué no es

Esto **no** es un resultado nuevo — las Proposiciones 16, 17 y 18 ya están demostradas
en prosa en Apéndice L.3. Esto es la verificación numérica que le faltaba al proyecto:
tomar una instancia real, enumerable, con cada cantidad (`g`, `T*`, las cotas) calculada
de manera independiente (a mano primero, luego por script, y los dos coinciden hasta
6 decimales) y confirmar que los números concretos —no sólo la demostración simbólica—
caen adentro de lo que el teorema promete. Es exactamente lo que Apéndice J ya hizo del
lado continuo (softmax/Lewin-former); este documento es su contraparte discreta/AC.

## 7. Integración propuesta a `manuscript/paper.md` (pendiente de autorización)

Candidato natural: una subsección nueva en Apéndice F (p.ej. `F.6`, tras `F.5
Irreducibilidad`) o una nota corta al final de Apéndice L.3, con la tabla condensada de
§4 arriba, la derivación a mano de `g=2/3` y `T*≈0.253`, y un pointer a
`analysis/ca_bridge_sweep.py` + `artifacts/ca_bridge_sweep.json` vía la convención de
`## Material suplementario` (no una ruta de archivo suelta en el cuerpo, por
STYLE_GUIDE.md §VIII). No aplicado todavía — es un cambio estructural al paper y este
proyecto pide autorización explícita antes de tocarlo.
