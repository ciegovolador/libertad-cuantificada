# La cadena de contracción de la capa tanh (claves-cubo, un jugador)

Fecha: 2026-09-03. Estado: cuatro archivos Coq, todos `check.sh` código 0, 0 `Admitted`.

## Qué es esto

Una cadena de cuatro resultados mecanizados que va desde la geometría de las claves-cubo
del puente con autómatas celulares hasta una afirmación dinámica cuantitativa. Cada
eslabón se apoya en el anterior; ninguno se apoya en el paper, y el paper no se apoya
todavía en ninguno. Se documenta aquí porque hasta hoy la cadena sólo existía repartida en
filas de `coq-verification-table.md`, sin un lugar donde se leyera como una sola cosa.

## Los cuatro eslabones

**1. La medida es de producto** (`ProductMeasureCubeKeysN2.v`). Sobre la familia de
claves-cubo, la función de partición del softmax **factoriza**:
$Z_2(a_1,a_2)=(e^{a_1}+e^{-a_1})(e^{a_2}+e^{-a_2})$ (`Z2_factors`). De ahí que la media de
cada coordenada sea $\tanh$ de su propio argumento y nada más (`mean_coord1_is_tanh`), y
que el comportamiento se escriba en forma cerrada y **desacoplada**
(`behaviour_coord1_closed_form`, `behaviour_coord1_decoupled`).

Consecuencia que vale la pena decir en voz alta: sobre esta familia, **la capa de atención
ES una capa tanh**. No se le parece ni se aproxima por ella — coincide. Eso es lo que hace
que todo lo que sigue, que es análisis real de una variable, se aplique a un objeto que en
principio era un softmax multidimensional.

**2. El signo del transporte decide el destino** (`TransportSignDichotomy.v`). Con
$m<0$ el iterado se mueve hacia el punto fijo; con $m>0$ escapa. La rama $m>0$ ya la tenía
el proyecto (`HopfieldResidualInstability.repels_from_zero`, el resultado negativo del
paper); ésta añade la otra mitad y la enuncia como dicotomía.

**3. La contracción es global** (`TanhBoundGlobalContraction.v`). $|F(p)|<|p|$ para todo
$p\ne0$, vía $\tanh x\le x$ para $x\ge0$ (`mytanh_le_id`), que se prueba mirando
$g(x):=x-\tanh x$: $g(0)=0$ y $g'=\tanh^2\ge0$. La ruta algebraica ingenua
($e^y(2-y)\le2+y$) pide una desigualdad tipo Padé y se evitó.

**4. El punto fijo es único, y se llega a él con tasa**
(`FixedPointUniquenessOrbit.v` + `UniformDecreaseRate.v`). Único: $p$ es fijo $\iff p=0$.
La órbita decrece estrictamente en módulo.

El último paso es el que costó, y por una razón que conviene registrar: la contracción es
estricta pero **no uniforme**. Para $p$ grande, $\tanh(p/s)\to1$, luego $F(p)\to p-\eta c$
y el cociente $|F(p)|/|p|\to1$. No hay factor de contracción uniforme, y por eso el
argumento estándar de Banach no cierra que el límite de la órbita sea 0.

La salida no fue formalizar el argumento asintótico sobre sucesiones, sino probar algo
**más fuerte y más fácil de mecanizar**: fuera de la bola de radio $\varepsilon$, cada paso
baja al menos una cantidad **fija**
$$\delta:=\eta c\tanh(\varepsilon/s)>0,$$
por ambos lados. No hay factor uniforme, pero sí **decremento aditivo** uniforme — y eso
basta, porque el iterado no puede permanecer fuera de la bola más de $|p|/\delta$ pasos.
Se gana una tasa explícita donde se buscaba una existencia.

## La lección de método

Cuando la ruta asintótica pide maquinaria pesada, conviene comprobar si una cota
**cuantitativa más fuerte** no resulta ser más barata de mecanizar. Aquí lo fue, y por un
margen amplio. Es el mismo movimiento que ya había funcionado en este proyecto al cambiar
un argumento de límite por una cota explícita.

Segundo detalle, más técnico pero repetible: hicieron falta tres lemas que no existían en
el proyecto pese a ser elementales — $|\tanh|<1$, $0<1-\tanh^2$, y la monotonía estricta de
$\tanh$. El punto fino es que es la positividad **estricta** de la derivada lo que habilita
`derive_increasing_interv`; el mismo lema no servía en el eslabón 3, donde la derivada
relevante se anula en 0 y hubo que ir por el teorema del valor medio. Registrado en
`attack-coq-gap`.

## Alcance honesto — lo que esto NO es

Conviene ser explícito, porque la cadena suena más general de lo que es:

- **Una coordenada**, transporte diagonal, capa rápida. El caso $M$ no diagonal (sin
  desacople) no está tocado.
- **Un jugador con el entorno congelado.** la estabilidad rápida del paper está enunciada sobre el mapa
  acoplado de **dos** jugadores (Apéndice K.4, aviso del mapa acoplado). Esta cadena no la
  prueba, ni parcialmente: prueba el análogo de una de sus condiciones sobre un sistema más
  simple. Decir «cierra dos de las tres piezas de la estabilidad rápida» sin la coletilla del entorno
  congelado sería sobreafirmar.
- El paso de «el iterado no puede quedarse fuera de la bola» a $\mathrm{orbit}_n(p)\to0$ es
  conteo aritmético de pasos y **no** está formalizado. Categoría (a), menor.

## Qué habilita

Lo genuinamente nuevo no es ninguno de los cuatro archivos por separado, sino que existe
por primera vez en el proyecto un caso donde el lado del **campo libre** de la estabilidad rápida tiene un
objetivo acotado y efectivamente cerrado, en vez de sólo el resultado negativo de Hopfield.
Los objetivos siguientes, en orden de dificultad:

1. $M$ no diagonal — el desacople se pierde, pero la factorización del eslabón 1 podría
   sobrevivir parcialmente. Categoría (a) probable.
2. El mapa acoplado de dos jugadores. Categoría (b): es donde la estabilidad rápida de verdad vive, y no
   hay técnica evidente.
