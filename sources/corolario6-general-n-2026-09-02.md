src: investigación propia (Claude Code, sesión 2026-09-02), ítem 1 de "go ahead all
  1,2,3" tras el cierre de Corolario 6 (coordinate-separable rules fail necessarily,
  commit `6bc3f8f`).
title: Corolario 6 nunca usó n=3 — el mismo enunciado, la misma demostración de una
  línea, vale para cualquier vecindario de n bits, verificado hasta n=15
o/: Claude Code (sesión 2026-09-02)
coq: **cerrado el 2026-09-24**. La laguna de Fourier-Walsh finito que esta nota daba por
  bloqueante se construyó ese día (`FourierWalshGeneralN.v`, `fwcube_fubini`), y con ella
  Corolario 6 pasa a ⊢ en general n — no por una instancia, sino por (i)/(ii) generales.

# Corolario 6, generalizado — gratis, no nueva matemática

## 1. La observación

`manuscript/paper.md`'s Corolario 6 (Apéndice L.4) está **enunciado** para $n=3$ (tres
coordenadas nombradas $x_1,x_2,x_3$, el caso elemental de AC), pero su **demostración**
—multiplicatividad de caracteres más la Proposición 21(iii), ambas ya enunciadas para
$n$ general— nunca usa el valor $3$ en ningún paso. El enunciado, tal como está escrito,
es un caso particular de un teorema ya completamente demostrado.

## 2. Verificado, no sólo argumentado

`analysis/corolario6_general_n.py` construye reglas genuinamente separables por
coordenada —$\varphi(x)=s_i(x_i)\cdot g(\text{resto})$, con $g$ explícitamente no
balanceada por construcción— a $n=3$ (línea base, coincide con el Corolario 6 tal como
está escrito), $n=9$ (escala del Juego de la Vida, dos coordenadas de separación
distintas probadas), y $n=15$ (prueba de estrés, muy por encima de cualquier instancia
que el paper use). Las cuatro fallan el redondeo, sin excepción, en el vecindario
minoritario que la demostración predice, en un barrido de temperaturas.

No es una enumeración exhaustiva —a $n=9$, el número de funciones $g$ posibles sobre las
$8$ coordenadas restantes es $2^{256}$, no enumerable—; es una verificación puntual de
que el mecanismo se sostiene fuera de $n=3$, consistente con que la demostración nunca
dependió de $n=3$ en primer lugar.

## 3. Qué es esto y qué no es

No es un resultado nuevo — es el mismo Corolario 6, con el mismo alcance de
demostración, notado explícitamente como válido para $n$ general en vez de sólo $n=3$.
No cambia nada sobre la Proposición 21 ni sobre la conjetura del nivel de Fourier
promedio (que sí es específica del análisis combinatorio de $n=3$, no se ha intentado
generalizar).

## 4. Integración — APLICADA (verificado 2026-09-03)
> **Estado: ya aplicada.** El enunciado de Corolario 6 en `manuscript/paper.md`
> (Apéndice L.4) ya está escrito para $n$ general —$\varphi(x_1,\dots,x_n)$,
> $i\in[n]$, $g$ sobre las otras $n-1$—, exactamente lo que esta propuesta pedía.
> Lo que sigue quedó como registro del razonamiento, no como trabajo pendiente.


Reemplazar, en el enunciado de Corolario 6 (`manuscript/paper.md`, Apéndice L.4), "para
$n=3$" (implícito en $x_1,x_2,x_3$) por un vecindario de $n$ bits general, sin cambiar
la demostración (que ya está escrita en términos generales). Cambio mínimo — no una
reescritura, sólo ampliar el enunciado a lo que la prueba ya cubre. No aplicado todavía
en este documento. **Actualizado 2026-09-05**: verificado contra el texto vivo — el **Corolario 6 del paper ya está enunciado para $n$ general** ($\varphi(x_1,\dots,x_n)$, con $g$ función de las otras $n-1$), y §5 ítem 11(a) ya dice que las demostraciones no usan $n=3$ en ningún paso y que lo que falta es la **mecanización**. No queda nada pendiente de este documento.
