src: síntesis (tabla de referencia, pedida por el usuario 2026-07-28)
title: Las dos libertades cruzadas — γ × |λ|, con forma-AC donde el paper ya la valida
o/: Claude Code

# La tabla que el usuario pedía — todas las combinaciones de las dos libertades

Aclaración del usuario (2026-07-28): la tabla pedida no era la de
`sources/wolfram-bugs-ruliology-2026.md §4` (destino de $S$ × brecha) sino ésta —
**libertad-de-meta** ($\gamma$) cruzada con **libertad-de-continuación** ($|\lambda|$),
las dos cantidades centrales del paper (§1, §3, §4) — para usar como referencia y seguir
expandiendo esta línea de trabajo.

## 1. Por qué los dos ejes no son simétricos en cuánto dan de forma-AC

Antes de la tabla, un hallazgo honesto que la determina: **$|\lambda|$ tiene forma-AC
natural; $\gamma$ no la tiene, y no se fuerza una.**

- $|\lambda|$ describe el **destino de una trayectoria** (¿el estado se apaga, se
  preserva o crece sin límite?) — exactamente lo que un patrón de *Life* muestra.
  Apéndice F.3 ya da la correspondencia para dos de los tres valores:
  - $|\lambda|<1$ (**disuelve**): el estado se apaga — **Clase 1 de Wolfram, "vacío"**
    (F.3, línea 1881: "Clase 1 → vacío"; F1, línea 1727: "vacío = regla 128 se apaga").
    Ya validado, no inventado aquí.
  - $|\lambda|=1$ (**preserva**): **still life** ($\lambda=1$, fijo) u **oscilador**
    ($\lambda=-1$, periódico) — ambos ya corregidos y validados en §4.1 del paper esta
    misma sesión (no dos regímenes, dos valores de $\lambda$ dentro del mismo filo).
  - $|\lambda|>1$ (**explota**): **sin forma-AC validada**. Ya se descartó el cañón de
    *gliders* para este rol (F.3: crece en soporte, no en magnitud, "no es
    inestabilidad dinámica") — el mismo hallazgo que ya cerró esta celda en
    `wolfram-bugs-ruliology-2026.md §4`. Se mantiene `∅`, consistente, no se reabre.
- $\gamma$ describe una **pendiente de reacción** ($\gamma=u'(v)$) — cuánto responde el
  entorno por unidad de empuje. No es el destino de una trayectoria; es la ganancia de
  un lazo de realimentación. **Ningún patrón de *Life* en el vocabulario ya validado del
  paper (F.3) representa una ganancia de lazo** — F.3 sólo cataloga formas por lo que
  *les pasa a ellas* (fija, periódica, se apaga), no por cómo responden a una
  perturbación externa graduada. Proponer un objeto nuevo (p. ej. "comedor" o
  "reflector" de *gliders*) sin verificarlo contra una fuente sería exactamente el error
  ya cometido y corregido con el cañón de *gliders* — no se hace. **Esta fila queda sin
  forma-AC propia, a propósito**, y es en sí un hallazgo: la libertad-de-meta no tiene
  hoy una traducción visual en el vocabulario de este paper, la libertad-de-continuación
  sí.

## 2. La tabla

Filas: $\gamma$. Columnas: $|\lambda|$. Glosa de una línea por celda (no prosa —
pointer, no explicación):

| $\gamma$ ＼ $\vert\lambda\vert$ | disuelve | preserva | explota |
|---|---|---|---|
| **libre** | gana y se disuelve | §4.4 caso $a{=}1$, Cor. 1 | Reina Roja §4.1 |
| **cinta** | doble silencio | $\gamma{=}1\Leftrightarrow\vert\lambda\vert{=}1$ (§4.4) | cinta+desborde |
| **cautivo** | doble pérdida | "preso, sigo siendo yo" | peor cuadrante |

## 3. Chequeo riguroso — dos avisos antes de usar esta tabla como referencia

1. **La celda cinta×preserva no es "una celda más".** Fuera del caso lineal $a=1$
   (§4.4), $\gamma=1$ y $|\lambda|=1$ **no** están forzados a coincidir — son ejes
   independientes en general (Proposición 4 no contiene la brecha $s$ como coordenada de
   su Jacobiano). La fila "libre×preserva" y el resto de la tabla tratan $\gamma$ y
   $|\lambda|$ como genuinamente independientes; sólo esa celda central hereda la
   coincidencia del caso lineal, y sólo ahí.
2. **Las celdas de la columna "explota" y toda la fila "$\gamma$" son prosa, no
   resultado.** Ninguna tiene *forma-AC* validada; se describen conceptualmente citando
   objetos ya existentes del paper (Reina Roja de §4.1, régimen cautivo de §3) para no
   inventar contenido nuevo, pero no llevan el símbolo `⊢`.

## 4. Cómo seguir expandiendo esta línea (no hecho aquí)

- **Buscar si $\gamma$ tiene una forma-AC genuina** en una lectura distinta de *Life* —
  no como objeto único sino como **familia de reglas** (un AC cuya propia regla de
  transición, no un patrón dentro de ella, tenga un parámetro de "ganancia" ajustable) —
  candidato: la línea de `analysis/build_reglas_lab.py` (barrido de reglas, ya en el
  repo) en vez de patrones dentro de una regla fija. No explorado.
- **Verificar el signo en la celda libre×preserva** ($\lvert\lambda_\pm\rvert=
  \sqrt{\lvert\gamma\rvert}$, Corolario 1) antes de citarla como el "caso mejor posible"
  fuera de esta nota — es una lectura rápida, no re-derivada acá.
- **Cruzar esta tabla con la de `wolfram-bugs-ruliology-2026.md §4`** (destino de $S$ ×
  brecha): ambas son tablas de "dos ejes del mismo paper, forma-AC donde se pueda" —
  compararlas podría mostrar si el mismo patrón de vacíos (columna/fila sin forma-AC)
  se repite por la misma razón estructural, o por razones distintas. No hecho.

## 5. Doblando la apuesta (2026-07-28): por qué $\gamma$ no tiene forma-AC, no sólo que
no la tiene

### 5.1 Segundo orden: la misma razón que explica las cuatro instancias de "medición por
perturbación" explica el hallazgo de §1

$\gamma=u'(v)$ es una **derivada** — la pendiente de una respuesta, no un estado. $|\lambda|$
es el **destino asintótico** de una trayectoria — un estado. No es casualidad de esta
tabla: es la misma razón por la que $A$ (el bivector, construido desde la sensibilidad
$\Sigma=G\cdot\partial_\theta x^*$, Proposición 12), $\mathrm{Cov}$
(fluctuación-disipación, Apéndice C), la divergencia KL, y el término que Proposición
6(iii) muestra que el gradiente miope omite, **tampoco** tienen forma-AC en ningún lugar
de esta sesión — los cinco son cantidades de **tipo respuesta** (necesitan dos o más
mediciones para existir siquiera), y los cinco son exactamente lo que el **principio de
medición por perturbación** (§3.2) ya existe para medir. La dicotomía **tipo-estado**
(una foto alcanza: $|\lambda|$, los destinos) vs. **tipo-respuesta** (ninguna foto puede,
estructuralmente: $\gamma$, $A$, $\mathrm{Cov}$, KL) no sólo es consistente con las
cuatro instancias ya etiquetadas del principio — es **por qué** existen.

### 5.2 Tercer orden, más fuerte que el hallazgo anterior: "explota" ($|\lambda|>1$) no
es "sin forma todavía" — es imposible por construcción en un AC binario

Chequeo riguroso de por qué específicamente *Life* no puede con $|\lambda|>1$: cada
celda de un AC de **dos estados** (vivo/muerto) es $0$ o $1$, siempre — no existe la
noción de que una celda **crezca en magnitud**. El único crecimiento posible es
**espacial** (más celdas vivas, más área), nunca **de amplitud por celda**. Por eso el
cañón de *gliders* tentaba y fallaba (F.3: crece en soporte, no en magnitud) — no era un
patrón equivocado entre muchos candidatos posibles, era el **único tipo de crecimiento
que un AC binario puede mostrar**, y no es el tipo que $|\lambda|>1$ pide. Generaliza la
corrección puntual de hace dos turnos a una razón categórica, y **acota su alcance con
cuidado**: vale para AC de **2 estados** (Conway *Life*, el caso de este paper) — no para
AC continuos o multi-estado en general, que sí podrían representar amplitud creciente.
No sobre-generalizar más allá de lo verificado.

### 5.3 Candidato para `manuscript/paper.md` (propuesto, no aplicado)

Apéndice F.3 ya tiene el descargo puntual del cañón de *gliders* ("no es inestabilidad
dinámica"). El hallazgo de 5.2 lo generaliza y lo explica; candidato: reemplazar/extender
esa nota puntual con la razón estructural (AC de 2 estados no puede representar amplitud
sin límite, sólo soporte sin límite), acotada explícitamente a AC binarios. Cambio de
una-dos frases, mismo lugar. **No aplicado — pendiente de autorización explícita.**

## 6. Estatus

Hecho: tabla completa, con el hallazgo honesto de que $\gamma$ no tiene forma-AC (§1),
en vez de forzar una — misma disciplina que corrigió el cañón de *gliders* esta sesión;
§5 explica *por qué* (tipo-estado vs. tipo-respuesta) y generaliza el caso "explota" de
anécdota puntual a razón categórica, acotada a AC binarios. No aplicado a
`manuscript/paper.md` (candidato en 5.3, sin autorizar). Sin Coq (no hay afirmación
matemática nueva; la celda que cita Corolario 1 debe releerse, no se tomó como
verificada aquí). Sin chequeo
adversarial independiente.
