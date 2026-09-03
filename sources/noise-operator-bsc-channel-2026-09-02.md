src: investigación propia (Claude Code, sesión 2026-09-02), respondiendo a una pregunta
  explícita del usuario ("can be related to shannon chanels?") tras la Proposición
  21/Corolario 6. Verificada antes de escribir, no asumida por analogía.
title: El kernel de Proposición 21 ES un canal binario simétrico de Shannon — identidad
  exacta, no metáfora, con una lectura natural de capacidad de canal para T*
o/: Claude Code (sesión 2026-09-02)
coq: no aplica — consecuencia directa e inmediata de la Proposición 21(i), ya
  identificada como el operador de ruido T_ρ; esta nota sólo hace explícita la lectura
  operacional de esa identidad, no añade contenido matemático nuevo.

# El puente AC↔atención, leído como un canal ruidoso

## 1. La pregunta y por qué no es una analogía forzada

El operador de ruido de Boole $T_\rho$ (Proposición 21(i)) tiene, en su propia
definición de texto (O'Donnell, 2014), la forma $(T_\rho f)(x):=\mathbb E_y[f(y)]$,
donde $y$ es una copia $\rho$-correlacionada de $x$: cada coordenada de $x$ se
**conserva** con probabilidad $(1+\rho)/2$ y se **voltea** con probabilidad
$(1-\rho)/2$, independiente entre coordenadas. Eso **es**, literalmente, la definición
de un **canal binario simétrico** (BSC, Shannon 1948) con probabilidad de cruce
$p:=(1-\rho)/2$, aplicado $n$ veces de forma independiente (una por coordenada). No es
una analogía: es la misma definición, leída con otro vocabulario.

## 2. Verificado, no sólo citado

$$b(T) = \mathbb E_y\big[\varphi(y)\big], \qquad y = i^\star \text{ corrompido bit a bit, cada uno con prob. } p(T):=\frac{1-\tanh(1/(nT))}{2}.$$

Verificado exacto (`1e-9`) contra el cómputo directo del kernel softmax, para la Regla
110 (ya nombrada en el paper, Apéndice F.2), en tres temperaturas —y contra un muestreo
Monte Carlo independiente de 400 000 corridas, coincidiendo dentro del error esperado—.
`analysis/noise_operator_bsc_channel.py`.

## 3. La lectura de capacidad de canal

La capacidad del BSC es $C(p)=1-H_2(p)$ bits por uso de canal ($H_2$ la entropía
binaria), y con $n$ usos independientes, capacidad total $n\,C(p(T))$. Calculado
directamente (no citado de fórmula genérica):

| $T$ | $p(T)$ | capacidad total (de $n=3$ bits posibles) |
|---|---|---|
| $1.0$ | $0.339$ | $0.23$ |
| $0.5$ | $0.209$ | $0.78$ |
| $0.25$ | $0.065$ | $1.96$ |
| $T^\star\approx0.2526$ | $0.067$ | $1.94$ |

Cuando $T\to0^+$, $p\to0$, capacidad $\to n$ (canal perfecto — coincide exactamente con
el límite duro de la Proposición 1). Cuando $T\to\infty$, $p\to0.5$, capacidad $\to0$
(canal sin capacidad — coincide exactamente con el colapso al sesgo de la Proposición
21(iii)). **Precisión honesta**: $T^\star$ (el umbral de la Proposición 16(iii)) **no**
cae en un punto especial de esta curva de capacidad —no es, por ejemplo, el punto de
media capacidad exacta—; es simplemente un umbral suficiente derivado de otra cota
(exponencial en $g$), que hoy resulta corresponder a una capacidad de canal de $\approx
1.94$ de $3$ bits posibles. No se afirma una relación causal entre ambos, sólo se
reporta el número.

## 4. Qué conecta esto con lo que el paper ya tiene

El paper ya usa vocabulario de Shannon en varios lugares —$H(w)=-\sum_iw_i\ln w_i$
(entropía de la conducta, Observación 13), la cota $\ln|A|$ de Apéndice D/H.8/H.15, y
un laboratorio interactivo dedicado (`analysis/build_shannon_lab.py`)—, pero ninguno de
esos lugares identifica el kernel de atención blanda **como un canal** en el sentido
técnico de Shannon. Esta nota no reemplaza esos usos —$H(w)$ mide la entropía de la
*distribución de salida*, un objeto distinto de la capacidad del canal de
*corrupción de entrada* que $p(T)$ parametriza— pero les da un vecino conceptual
preciso: dos lecturas de Shannon distintas, ambas presentes en la misma construcción, no
confundibles entre sí.

## 5. Qué es esto y qué no es

Esto no es un resultado matemático nuevo —es una **relectura operacional exacta** de la
Proposición 21(i), ya demostrada—, verificada aquí, no sólo argumentada por analogía. No
se afirma ninguna consecuencia nueva más allá de la reinterpretación misma y el cálculo
de capacidad de §3 (que es aritmética directa sobre una fórmula ya conocida, $C(p)=1-H_2(p)$,
no una derivación original).

## 6. Integración a `manuscript/paper.md` — APLICADA (verificado 2026-09-03)
> **Estado: ya aplicada.** La **Nota (lectura de canal ruidoso)** está en
> `manuscript/paper.md`, Apéndice L.4, inmediatamente después de la Proposición 21,
> con la lectura de canal binario simétrico y su capacidad. Lo que sigue es el
> registro del análisis, no trabajo pendiente.


Candidato: una nota corta (`*(...)*`, no una nueva Proposición) inmediatamente después
de la Proposición 21(i) en Apéndice L.4, señalando la lectura de canal binario simétrico
y su capacidad, con un pointer a Material suplementario para la tabla completa. Breve a
propósito —es una relectura, no un resultado, y STYLE_GUIDE.md §IX ya advierte contra el
sprawl de notas—. No aplicado todavía en este documento.
