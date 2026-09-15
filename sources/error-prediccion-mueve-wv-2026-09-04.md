# Qué objetivo mueve $W_v$, y hacia dónde

Fecha: 2026-09-04. Estado: `coq/theories/PredictionErrorMovesWv.v`, 16 resultados,
0 `Admitted`, `check.sh` código 0.

## La pregunta

[`flujo-lento-no-aprende-estabilidad-2026-09-04.md`](flujo-lento-no-aprende-estabilidad-2026-09-04.md)
la dejó con nombre: la estabilidad del juego acoplado depende de $W_v$, y la Observación 5
prueba que la energía libre no lo mueve. La propia Observación 5 nombra el candidato y lo
deja declarado: *«Mover $W_v$ exige otro objetivo (p. ej. un error de predicción completo);
queda declarado»*. Acá se lo instancia y se calcula la dirección.

## Lo que vuelve fácil el cálculo

La conducta es **lineal** en $W_v$:
$$b=\sum_i w_iV_i=\sum_i w_iW_ve_i=W_v\,\bar e,\qquad \bar e:=\sum_i w_ie_i,$$
con $\bar e$ la región promedio ponderada. Y $\bar e$ **no depende de $W_v$** — eso *es* el
contenido de la Observación 5: $Z$ no contiene $W_v$, luego los pesos $w$ tampoco.

De modo que el error de predicción $\mathcal L(W_v)=\tfrac12(W_v\bar e-y)^2$ es
**exactamente cuadrático**, y todo el descenso es lineal-cuadrático resoluble en forma
cerrada. No hace falta ninguna teoría de convergencia.

*Nota de método reutilizable*: el gradiente no se obtiene con maquinaria de derivadas sino
con una **expansión exacta**
$$\mathcal L(W_v+h)-\mathcal L(W_v)=h\cdot\nabla\mathcal L(W_v)+\tfrac12h^2\bar e^2,$$
que `ring` cierra en un paso. Para un cuadrático la expansión finita es más fuerte que el
límite, y evita toda la familia de errores de `derivable_pt_lim` que este proyecto viene
coleccionando.

## La respuesta

**1. El gradiente no es cero.** `gradL_nonzero_iff`: se anula si y sólo si la conducta ya
reproduce el objetivo. Contraste exacto con la Observación 5, donde era *idénticamente*
cero. El objetivo declarado, entonces, efectivamente destraba el parámetro.

**2. La dirección.** El paso es **afín** (`step_affine`):
$$W_v'=(1-\eta_s\bar e^2)\,W_v+\eta_s y\,\bar e,$$
con punto fijo
$$W_v^\star=\frac{y}{\bar e}$$
—el único paso de valor que reproduce exactamente el objetivo
(`Wstar_reproduces_target`)— y contracción **exacta** de razón $1-\eta_s\bar e^2$ hacia él
(`step_contracts_exactly`), bajo $\eta_s\bar e^2<2$.

**3. ¿Llega a la región estable?** `learned_stability_iff`: el $W_v$ aprendido cumple el
criterio del canal de valor **si y sólo si**
$$|1-\lambda'| + \eta\,\frac{|y|}{|\bar e|} < 1.$$

## Lectura

Aprender a predecir **sí** mueve la estabilidad, a diferencia de aprender a reducir sorpresa.
Pero **no la garantiza**. Lleva a $W_v$ al valor que reproduce el objetivo, y ese valor es
estable sólo si **el objetivo es chico frente a la escala del entorno que se lee**.

Dicho en los términos del marco: un jugador que persigue una meta grande respecto de su señal
ambiental aprende un paso de valor grande, y con eso se desestabiliza. La meta no es gratis —
su tamaño relativo al entorno es lo que decide si la relación se asienta. En el caso límite
$y=0$ —predecir que no hay que moverse— el paso de valor aprendido es nulo y la estabilidad
se alcanza siempre (`null_target_always_stable`), y además cada paso ya encoge $|W_v|$
(`null_target_shrinks`).

Es un resultado con forma de compromiso, no de solución: **se puede comprar estabilidad
bajando la ambición**, y el precio está escrito en la desigualdad.

## Alcance honesto

- Escalar, como toda la cadena.
- El objetivo $y$ y la región promedio $\bar e$ se toman **fijos** durante el descenso en
  $W_v$. En el juego real ambos se mueven, porque los pesos dependen de $W_q,W_k$, que el
  flujo lento **sí** reescribe. Lo probado es el análisis de la dirección de $W_v$ a entorno
  congelado, no la dinámica conjunta. Ése es el siguiente hueco de esta línea.
- El error de predicción completo se **declara** en su forma estándar $\tfrac12(b-y)^2$; el
  paper lo nombra sin escribirlo.
- Hereda el alcance del criterio del canal de valor: régimen de pesos uniformes, *teachers*
  congelados.

## Qué queda

1. **La dinámica conjunta**: $y$ y $\bar e$ moviéndose con $W_q,W_k$ mientras $W_v$ desciende.
   Es un sistema acoplado de dos escalas dentro del juego lento, y el aparato de small-gain
   de esta misma línea es el candidato natural para atacarlo. Categoría (a).
2. **Caso vectorial**: $W_v^\star=y\bar e^\top/\|\bar e\|^2$ por mínimos cuadrados; el
   argumento no cambia, sólo el álgebra.
3. Si el objetivo $y$ es a su vez producido por el otro jugador —lo natural en el juego
   acoplado—, la desigualdad $\eta|y|<(1-|1-\lambda'|)|\bar e|$ se vuelve una condición
   **entre** los dos jugadores, no sobre uno. Eso conecta esta línea con el criterio del
   canal de valor de manera que todavía no está explorada, y es la pregunta más interesante
   que abre.
