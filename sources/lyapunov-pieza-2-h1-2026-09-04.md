# la estabilidad rápida pieza 2: el certificado de Lyapunov

Fecha: 2026-09-04. Estado: `coq/theories/LyapunovGlobalStability.v`, 7 resultados,
0 `Admitted`, `check.sh` código 0.

## La pieza que nunca se había intentado

la estabilidad rápida pide tres cosas sobre el campo rápido $h(x)=F(x)-x$:

1. equilibrio único,
2. **globalmente asintóticamente estable** para $\dot x=h(x)$,
3. $\rho(D_xF)<1$.

La cadena de esta línea cerró 1 y 3 sobre el mapa acoplado. La **2 no se había tocado
nunca**, y no por descuido: el propio cuarto aviso de K.4 anota que mapa y EDO comparten los
equilibrios pero **no**, en general, la globalidad. La contracción del mapa no la regala.

## El argumento

Con $V(x):=\|x-x^\star\|^2$ en la norma de un producto interno donde $F$ contrae con factor
$q<1$, y usando $F(x^\star)=x^\star$:

$$\dot V \;=\; 2\langle x-x^\star,\;F(x)-x\rangle
\;=\; 2\langle x-x^\star,\;F(x)-F(x^\star)\rangle - 2\|x-x^\star\|^2.$$

El término cruzado se acota por Cauchy–Schwarz más la contracción
(`cross_term_bound`): $\langle x-x^\star,F(x)-F(x^\star)\rangle\le q\|x-x^\star\|^2$. Luego

$$\dot V \;\le\; -2(1-q)\,V.$$

Estabilidad exponencial **global** con tasa **explícita** $2(1-q)>0$ — no una existencia.
`lyapunov_strict` da el decrecimiento estricto fuera del equilibrio.

## Qué se prueba y qué se importa

Conviene no confundirlo, y por eso está dicho en el encabezado del archivo, en la fila de la
tabla y acá. Lo mecanizado es la **desigualdad de decrecimiento de Lyapunov**. El paso de ahí
a «globalmente asintóticamente estable» es el **teorema de Lyapunov estándar**, que no se
mecaniza: se importa, igual que este proyecto importa otros hechos estándar como hipótesis
explícitas. Lo que faltaba y ahora existe es el **certificado**; el teorema que lo consume es
de manual.

## Alcance honesto

- Pide contracción en la norma de un **producto interno** (euclídea), no en norma del
  máximo. El small-gain de `CoupledSmallGain.v` contrae en max-norm, así que este
  certificado **no se le aplica directamente**. Se aplica al **régimen amortiguado de K.3**,
  cuyo umbral $T>\|W_q\|\|W_k\|\|W_v\|R_E^2$ da contracción en norma de operador. Ahí es
  donde cierra la pieza 2.
- Trasladarlo al caso max-norm pide derivadas de Dini sobre una norma no suave, y es otro
  trabajo.
- El producto interno es **abstracto**; sus propiedades entran como hipótesis: no
  negatividad, Cauchy–Schwarz, y la bilinealidad junto con $F(x^\star)=x^\star$ en la única
  forma en que se usan. Son hechos estándar, no supuestos ocultos.
- No se afirma unicidad del equilibrio: ésa es la pieza 1 y viene de otro lado.

## Dos lecciones de método, ambas nuevas y ambas al SKILL

**El chequeo de comentarios que el proyecto tenía registrado tiene un hueco.** La regla
anotada era `grep -n '\*)' f.v | grep -v ' \*)$'` para detectar un `*)` que cierre un
comentario antes de tiempo. Falla cuando la línea contiene un `*)` temprano **y además**
termina en ` *)`: el `grep -v` la filtra. Se cayó exactamente en eso escribiendo `F(x*)`
dentro de un comentario, con el síntoma inútil de siempre —`Syntax error: illegal begin of
vernac` apuntando a `ToplevelInput`—. El chequeo correcto marca líneas con **más de un**
`*)`:

```
awk '{n=gsub(/\*\)/,"*)"); if(n>1) print NR": "$0}' archivo.v
```

**`set` y luego `unfold` deja a `lra` con dos átomos distintos.** Si se abrevia con
`set (u := ...)` y después se despliega una definición que vuelve a introducir ese mismo
término sin abreviar, el objetivo queda con `ip (sub x xstar) (sub x xstar)` mientras las
hipótesis tienen `ip u u`: propositionalmente iguales, sintácticamente distintos, y `lra`
responde «Cannot find witness». Hay que **desplegar antes de abreviar**. Es la misma familia
que la lección ya registrada sobre el orden de los nombres en un `unfold` múltiple.

## Qué queda de la estabilidad rápida

- **Pieza 2 en max-norm**: derivadas de Dini. Categoría (a), voluminosa.
- **Pieza 1 y 3 fuera del régimen de pesos uniformes**: sigue pidiendo $D_Eb$, o sea
  diferenciar la *softmax*.
- **Las tres a la vez sobre el mapa acoplado con las EMA descongeladas**: bloqueado por la
  recta de consenso, que no es un problema de técnica sino de que el enunciado de unicidad es
  falso ahí salvo que la conducta rompa la degeneración.
