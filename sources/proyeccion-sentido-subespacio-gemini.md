# Proyección de vectores con sentido opuesto: qué sobrevive en un subespacio

> Sesión exportada desde Gemini — 2026-07-27
> Fuente primaria **cruda** `[P]`. No es texto candidato al paper; no ha pasado
> por el proceso creativo→riguroso→adversarial→Coq. Conserva procedencia.
> Notación libre (no usa los símbolos canónicos de `NUCLEO.md`).

## Pregunta 1

> ¿Pueden dos vectores con sentido opuesto en el hiperespacio tener
> proyecciones con igual dirección en un subespacio?

Sí. Si $u = kv$ con $k<0$ (colineales, sentido opuesto) y $P$ es la
proyección (lineal) sobre un subespacio $W$, entonces por linealidad
$P(u) = kP(v)$ con el mismo $k<0$: $P(u)$ y $P(v)$ siguen siendo colineales
—misma dirección— pero con sentido opuesto (o ambas nulas si $W$ es
ortogonal a la dirección común). Para vectores colineales, la proyección
nunca invierte el sentido.

## Pregunta 2

> ¿Pueden tener proyecciones con igual **sentido**?

Depende de qué se entiende por "sentido opuesto":

- **Estrictamente opuestos (colineales, $u=kv$, $k<0$):** no. La proyección
  lineal preserva el signo de $k$; jamás cambian a mismo sentido.
- **Ángulo obtuso ($u\cdot v<0$, no colineales):** sí, es posible. Ejemplo en
  $\mathbb R^3$ proyectado sobre el plano $XY$ ($z=0$):
  $u=(1,2,10)$, $v=(1,2,-15)$. En 3D: $u\cdot v = 1+4-150=-145<0$ (ángulo
  obtuso). Proyectados: $P(u)=P(v)=(1,2,0)$ — mismo sentido (de hecho el
  mismo vector).

## Pregunta 3

> ¿"Descartar" la componente opuesta es la única forma de lograrlo?

No. Basta con que $\langle P(u),P(v)\rangle>0$. Tres mecanismos:

1. **Descarte total:** el subespacio de proyección es ortogonal a la
   dimensión donde se oponían; esa componente cae en el núcleo de $P$ y
   desaparece.
2. **Atenuación:** no hace falta eliminar la dimensión opuesta, solo que la
   componente coincidente domine. Ejemplo: $u=(10,0,-1)$, $v=(10,0,50)$ →
   $P(u)=P(v)=(10,0,0)$ sobre $XY$; la oposición en $Z$ simplemente pesa menos.
3. **Proyección oblicua (no ortogonal):** cambiar el ángulo de proyección
   (respecto a otro subespacio $V$) puede inclinar ambas sombras hacia el
   mismo lado aunque la proyección ortogonal seguiría dando sentido opuesto.

## Pregunta 4

> ¿Se puede dar el caso inverso?

Sí — de hecho es el caso más común. Dos vectores con **mismo sentido** (o
ángulo agudo) en el hiperespacio pueden terminar con sentido **opuesto** al
proyectarse, si coinciden en las dimensiones descartadas por la proyección
pero se oponen (con mayor peso relativo) en la dimensión retenida.

Ejemplo: $u=(100,100,5)$, $v=(100,100,-5)$ en $\mathbb R^3$. Producto escalar
completo: $u\cdot v = 10000+10000-25=19975>0$ (ángulo casi $0°$, mismo
sentido). Proyectando sobre el eje $Z$: $P(u)=(0,0,5)$, $P(v)=(0,0,-5)$ —
sentido estrictamente opuesto en el subespacio.

Mecanismo: la proyección es pérdida de información. Si el subespacio de
destino es ortogonal a las dimensiones de acuerdo, ese acuerdo se descarta;
si retiene la dimensión de desacuerdo, esa es la única señal que sobrevive.

## Resumen (crudo, sin verificar contra convenciones del proyecto)

- Colineales opuestos ⇒ la proyección lineal nunca invierte el sentido
  relativo (se preserva o se anula, nunca se invierte).
- No colineales: el sentido de la proyección depende de qué componente
  (acuerdo vs. desacuerdo) domina en el subespacio elegido — puede invertirse
  en cualquier dirección, dependiendo de qué dimensiones retiene la
  proyección.
- Generalización: **la proyección puede alterar (revertir o crear) el signo
  del producto escalar entre dos vectores**, porque el producto escalar en
  el subespacio no es más que la restricción del producto escalar completo
  a las componentes retenidas — un promedio ponderado por dimensión que
  puede cambiar de signo al perder términos.

## Integración con el corpus (proceso `source-integration` ejecutado, 2026-07-27)

Pasada completa: 1-4 (conexiones, ubicación, creativo, filtro riguroso) hechas;
5 (Coq) no aplica — esta nota no trae `.v` propio; 6 (paper) — ninguna
conexión llegó al umbral de tocar `manuscript/paper.md`, ver veredicto abajo.

**Conexión confirmada — mecanismo 1 ("descarte total") ya instanciado en el
corpus, con Coq verificado.** `sources/gamma-lambda-zero-diagonal-criterion.md`
§(instancia $N=3$, `ZeroDiagonalFisherDegeneracy.v`) resuelve por qué
$C=(1,-1,0)$ y $V=(1,1,-2)$ cumplen $\mathrm{Cov}_w(C,V)=0$: ambos viven en el
**hiperplano de media cero** de $\mathbb R^3$ — el complemento ortogonal de
$\mathrm{span}(1,1,1)$, que es exactamente $\ker(\Sigma_w)$. Proyectar
cualquier vector sobre ese hiperplano **descarta** su componente en
$\mathrm{span}(1,1,1)$ antes de medir el producto interno — es, literalmente,
el mecanismo 1 de la Pregunta 3 de esta nota ("el subespacio de proyección es
ortogonal a la dimensión donde se oponían; esa componente cae en el núcleo y
desaparece"), ya construido y probado en Coq (0 `Admitted`, confirmado por
ejecución), sin que la nota original lo nombrara así. No es un teorema nuevo:
es la misma verdad geométrica, ya presente, ahora con vocabulario explícito de
"proyección/descarte/núcleo" en vez de sólo "media cero".

**Conexión plausible, 2do orden, no verificada en detalle — mecanismo 2
("atenuación") como versión dinámica.** `sources/caso-autovector-y-general.md`
§2: si $E$ es diagonalizable, $p=\sum c_i v_i$ y $E^n p$ converge en
**dirección** al autovector dominante (*power iteration*) — las componentes
con $|\lambda_i|$ menor se atenúan relativo a la dominante en cada paso. Es
mecanísticamente afín a "atenuación" (mecanismo 2 de la Pregunta 3: no se
descarta la dimensión, sólo pesa cada vez menos), pero aplicada a **iteración
temporal** de un operador, no a una proyección estática de un solo paso. No
se verificó si esto tiene consecuencia real sobre algún signo de interés del
paper (p. ej. si el signo del coeficiente dominante $c_1$ puede diferir del
signo que tendría $p$ leído "en conjunto" antes de iterar) — señalado como
candidato a desarrollo, no desarrollado aquí.

**Rechazado como instancia directa (filtro riguroso, mecanismo distinto).**
Dos candidatos de `algebra-clifford.md` §5 comparten el *sabor* ("el signo
depende de qué se mide"/"el signo no está determinado") pero no el mecanismo
de esta nota (proyección lineal sobre subespacio) y se descartan como
aplicación directa:
- **Observación 4** (independencia de $\langle\kappa\rangle_0$ y $\gamma$):
  para cualquier signo deseado de $\langle b^P,b^E\rangle$ existe una
  instancia con cualquier $\gamma$ — pero esto viene de que $u(\cdot)$ (fija
  $\gamma$) y $W_v$ (fija $b^P,b^E$) son datos **libres e independientes** del
  marco, no de proyectar un vector fijo sobre distintos subespacios. Mismo
  fenómeno superficial ("el signo no está atado"), causa distinta.
- **Proposición 11** (identidad de Lagrange, $\langle\kappa\rangle_0^2+
  \|\langle\kappa\rangle_2\|^2=\|b^P\|^2\|b^E\|^2$): descompone los **mismos**
  $b^P,b^E$ en grado 0 (coseno) y grado 2 (seno) del mismo ángulo — no es una
  proyección a un subespacio de menor dimensión, es una descomposición
  algebraica exacta en el espacio completo.

**Otras conexiones descartadas tras revisar:** el hueco de normas de operador
(Apéndice C / `PopoviciuVarianceBound.v`, ∅ en `sources/coq-verification-table.md`)
comparte maquinaria genérica (proyección lineal, Cauchy-Schwarz) pero no una
pregunta común con esta nota — no es candidato de integración, sólo vecindad
de herramientas.

**Veredicto — no tocar `manuscript/paper.md`.** Nada de esto es un resultado
nuevo del proyecto: es una nota de álgebra lineal de fondo cuyo único valor es
explicar, en prosa, un mecanismo que `ZeroDiagonalFisherDegeneracy.v` ya
prueba sin necesitarla.

**Actualización (2026-07-27, pedido explícito del usuario de integrar lo
repetido):** se agregó el señalador de una línea, apuntando aquí, en
`sources/gamma-lambda-zero-diagonal-criterion.md` (tras la instancia $N=3$).
`manuscript/paper.md` sigue sin tocarse — el veredicto de arriba no cambió,
sólo el enlace entre notas.
