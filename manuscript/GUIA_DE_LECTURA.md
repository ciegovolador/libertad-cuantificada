# Guía de lectura

Una página para empezar el paper sin perderse en él: dice por dónde entrar y adónde ir después.

## La idea, en tres frases

Una persona que actúa en un entorno se modela como una **atención**. Mira las regiones del
entorno y pesa cada una según cuánto se parece a lo que busca. Su conducta es el promedio
pesado de lo que cada región le ofrece. Esa fórmula es la de los modelos de lenguaje
([Observación 1][4190e4b7]). Sobre ella se definen y se miden dos libertades: poder cambiar el mundo
([Definición 4][ecba2324]) y poder seguir siendo uno mismo mientras tanto
([Definición 5][a63e28d0]). El paper prueba qué las hace posibles y qué las rompe.

El punto de partida es Kurt Lewin: la conducta es función conjunta de la persona y su entorno,
$B=f(P,E)$, y la atención le da a esa función una fórmula. Libre no es quien no tiene barreras, sino
aquel cuyo esfuerzo no es cancelado por el campo, y que puede seguir jugando sin disolverse ni explotar.

## Si se llega desde la serie

La serie de <!--#volumes_es-->nueve<!--/#--> volúmenes (el README la lista en orden) cuenta este paper en piezas cortas, y para
leer cada pieza sola le cambió nombres a algunos objetos. La tabla los traduce. Los volúmenes se
leen primero; el paper es la referencia, con las demostraciones, el registro de verificación y los
problemas abiertos.

| En la serie | En el paper | Qué es |
|---|---|---|
| consulta | necesidad, $N$ ([Definición 1][66f7e1ad]) | lo que se busca |
| clave | condiciones, $C_i$ | cómo se reconoce cada región |
| valor | virtudes, $V_i$ | lo que cada región aporta si se la elige |
| conducta (volumen [6][v:e4265d85]), lectura (volúmenes [7][v:8b1b0f28]–[9][v:94a8b2bf]) | conducta, $b$ | el promedio de las virtudes con los pesos de la atención |
| punto de asiento | punto fijo; en el volumen [6][v:e4265d85], equilibrio rápido | en los volúmenes [2][v:5e21a45c]–[5][v:ef502799], donde los esfuerzos o las posiciones dejan de moverse; en el [6][v:e4265d85], donde la conducta se anula |
| acoplamiento, $\gamma$ (volúmenes [1][v:dee69cb0] y [2][v:5e21a45c]) | pendiente $\gamma=u'(v)$ ([Definición 3][d3826d50]) | cuánto más responde el entorno a cada unidad extra de esfuerzo |
| giro (volumen [5][v:ef502799]) | rotación del juego lento: autovalores complejos de $J$ | las reglas dan vueltas alrededor de su punto de asiento; llegan si la espiral se cierra, y no llegan en la Reina Roja rotacional ([Definición 9][78a3e7a6]). La parte antisimétrica $A$ es su semilla, no el giro |
| paisaje (volumen [5][v:ef502799]) | parte simétrica $S_J$ de $J$ | la forma, con pozos y lomas, que dibuja la parte simétrica |
| duda (volumen [7][v:8b1b0f28]) | temperatura $T$ | cuánto reparte la atención entre lo que se le parece |
| sensibilidad (volumen [5][v:ef502799]) | sensibilidad del equilibrio ([Lema 2][73652025], [Proposición 11][6ce8a7df]) | cuánto se mueven las posiciones asentadas cuando una regla se mueve un poco |
| libertad de cambiar el mundo, $1-\gamma$ | libertad-de-meta, $1-\gamma$ | cuánto rinde el esfuerzo extra |
| margen de continuación, $1-\rho$ | margen de continuación | cuánto le falta al factor para llegar a 1 |
| $\rho$, radio espectral | radio espectral; **en el paper $\rho$ también es la correlación del ruido** | el factor que decide si un desplazamiento se apaga |
| $\sigma=\tanh\tau$ y $\mathsf R_\sigma$ | $\rho=\tanh(1/(nT))$ y $T_\rho$ | la correlación del ruido y el operador de ruido |
| separación, $g$ | brecha de autodominancia de Gram, $g$ | cuánto más se parece cada clave a sí misma que a otra |
| energía libre, $F=\ln Z$ (volumen [6][v:e4265d85]) | log-partición, $\varphi=\ln Z$ | el paper escribe $\mathcal F=-\ln Z$ en el [Apéndice A][1cd7ec10], y $\mathcal F=-T\ln Z$, la energía libre de la física, en el [Apéndice C][ab92906d]; el volumen [6][v:e4265d85] llama energía libre a $\ln Z$, con el signo opuesto |
| $W_v$ con $V_i=W_vC_i$ (volumen [6][v:e4265d85]) | $W_vW_k$ | el canal que lleva la clave al valor |
| regla (volúmenes [4][v:90e04893] y [5][v:ef502799]) | regla $\theta$ del juego lento | un número que el jugador suma a su respuesta |
| efectos cruzados (volumen [5][v:ef502799]) | $J_{12}$, $J_{21}$, fuera de la diagonal del Jacobiano del juego | lo que la regla de un jugador mueve en la corrección del otro |
| lazo, $W_{qv}=W_qW_v$ (volumen [6][v:e4265d85]) | lazo consulta–valor ([Proposición 24][f642847a]) | **disipa** si su parte simétrica es definida negativa |
| brecha, $s$ (volumen [1][v:dee69cb0]) | brecha $s$ | la distancia que falta a la meta; no es la separación $g$ |
| regla (volúmenes [7][v:8b1b0f28]–[9][v:94a8b2bf]) | regla del autómata, $\varphi$ | la tabla con el valor de cada vecindario |
| Reina Roja (volumen [1][v:dee69cb0]) | Reina Roja escalar, $\gamma>1$ ([Definición 3][d3826d50]) | empujar más aleja la meta más rápido |
| Reina Roja de las reglas (volumen [5][v:ef502799]) | Reina Roja rotacional ([Definición 9][78a3e7a6]) | las reglas giran sin llegar; la [Proposición 8][904a7afe] prueba que las dos Reina Roja son independientes |
| norma (volumen [3][v:7c108629]) | $\mu_{\mathrm{cult}}$, la tasa con que la norma disuelve la cultura adoptada ([§4.6][492e28a6]); **en [§2.2][71c3ff50] la norma es la rigidez del entorno, $\mu'$** | lo que borra lo que el grupo adoptó |

## Siete palabras antes de empezar

Las cinco primeras vienen de la [Definición 1][66f7e1ad], las dos últimas, de las
[Definición 3][d3826d50] y [5][a63e28d0]; el [Apéndice A][1cd7ec10] da cada símbolo en una frase.

| Palabra | Qué es, en llano |
|---|---|
| **necesidad** | lo que la persona busca ahora |
| **condiciones** | la firma de cada región: lo que permite que la necesidad la encuentre |
| **virtudes** | lo que cada región vale para la persona, leído con sus propios pesos: lo que la región aporta a la conducta cuando la atención la elige |
| **temperatura** | cuán repartida está la atención: baja, elige una sola región; alta, las mezcla |
| **conducta** | el paso que da la persona: el promedio de las virtudes, pesado por la atención |
| **γ** | cuánto se aleja la meta por cada empujón extra de la persona; la libertad-de-meta es 1−γ, y sólo se mide sondeando, no a esfuerzo constante |
| **λ** | el factor por el que el entorno multiplica a la persona en cada paso. En el caso ideal, con $\vert\lambda\vert<1$ se disuelve, con $\vert\lambda\vert>1$ explota, y continúa en el filo $\vert\lambda\vert=1$. Alrededor de una identidad ya formada se lee otro factor, el de una perturbación, $\rho$: con $\rho<1$ la identidad resiste, y $1-\rho$ es su margen de continuación ([Proposición 4][3dcb503c]) |

El eslogan del paper, «(V·N)/C», es esa misma cuenta escrita de otra forma
([Definición 2][35dbd699]): virtudes por necesidad, normalizado por las condiciones.
Leído en llano, V·N es **lo que uno quiere y necesita**: las virtudes dicen cuánto vale cada
región para uno, y la necesidad, qué busca uno ahora. Dividir por C reparte la atención entre
todo lo que compite por ella.

Desde la introducción aparecen además «estabilidad rápida», «copia lenta» y «rama saciada»: el
[Apéndice A][1cd7ec10] las define, cada una en una frase.

## Tres caminos

1. **Las dos libertades** (el hilo principal). Leer el cuerpo de corrido: §1 → §2–§4 →
   [§5][e2d1392b] (alcance, qué podría resultar falso y problemas abiertos) → [§7][0034c80c], la
   conclusión. §6 sitúa el trabajo en la literatura y se puede dejar para después. Los apéndices no
   hacen falta para seguir el argumento; qué está demostrado, resultado por resultado, lo dice el
   [Apéndice O][e6c74be4].
2. **Autómatas celulares.** El *Juego de la Vida* de Conway es el límite de temperatura
   cero de la misma atención, con el estado reemplazado por la conducta
   ([Proposición 1][b4d563a4]). En esa lectura el tablero es el entorno y un patrón, como un
   *glider*, es la persona. Empieza en [§2.3][4acf3771] y sigue,
   con las demostraciones, en el [Apéndice F][f70f4550].
3. **Cuando las reglas también cambian.** Si cada jugador reescribe su propia regla,
   aparece un juego más lento. Tiene su propio criterio local de estabilidad, condicional a que
   los estados se asienten con las reglas quietas ([Teorema 1][d3eedbcc]). Es el aparato más largo y vive entero en el
   [Apéndice K][c892438e]. Ese apéndice se lee en el orden en que está escrito, no en el
   de su numeración ([K.4][e7bedece] va antes que [K.1][71586fe0]); el propio apéndice lo explica al empezar.

## Qué significan ⊢, ◐ y ∅

Dicen si un resultado está **verificado por computadora** —en Coq, un programa que
revisa una demostración matemática paso a paso—: por completo (⊢), en parte (◐) o no (∅).
**∅ no quiere decir «sin demostrar»**: quiere decir que no hay archivo Coq. La demostración
puede estar en el texto, o puede tratarse de una definición o de algo que no se intentó. Si un resultado está demostrado, es condicional o es una conjetura, se dice
aparte, en su enunciado. La tabla completa, resultado por resultado, es el
[Apéndice O][e6c74be4]; los conteos están en [O.1][b6bb104b].

## Cómo comprobar un resultado

- **Una demostración en Coq**, sin instalar Coq ni opam: `cd coq && ./check.sh theories/FieldTheory.v`.
  Usa el motor de Coq compilado para el navegador (jsCoq), que pide Node.js y se instala una
  sola vez con `python3 analysis/build_coq_web.py`; los detalles, en `coq/README.md`.
- **Un ⊢ del paper, de punta a punta**: la fila del resultado en el [Apéndice O][e6c74be4]
  nombra el archivo y el teorema. El procedimiento: copiar ese archivo a uno nuevo dentro de
  `coq/theories/` (así resuelven sus importaciones y el original queda intacto), agregar al
  final `Print Assumptions <teorema>.` y correr `./check.sh` sobre la copia. Coq lista los
  axiomas de los que depende la prueba; después se borra la copia. Las premisas no aparecen ahí:
  hay que leer el enunciado con `Check <teorema>.` y las líneas `Hypothesis` de su sección, y
  comparar cada una con las hipótesis del resultado en el paper. Una premisa que el paper no
  declara hace a la marca ⊢ más ancha que la prueba. Los que trae la biblioteca de números reales de Coq aparecen siempre
  (`ClassicalDedekindReals.*`, `functional_extensionality_dep`), y muchos archivos suman la
  lógica clásica de la biblioteca estándar (`Classical_Prop.classic`). Un axioma del propio
  proyecto tiene que estar declarado en la fila y en el [O.1][b6bb104b].
- **Todas las pruebas del proyecto**: ver «Cómo correr la suite» en `CONTRIBUTING.md`.
- **Qué falta**: los problemas abiertos, cada uno con lo que haría falta para cerrarlo,
  están en el [Apéndice N][c8ccb8bd].

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:5e21a45c]: volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:7c108629]: volumen-3-identidad-y-cultura.md "vol:7c108629-60e3-4853-93d6-7c61ab4faedd"
[v:8b1b0f28]: volumen-7-empujar-una-regla.md "vol:8b1b0f28-0d38-419a-ad40-24271dac97b1"
[v:90e04893]: volumen-4-la-carrera-de-las-reglas.md "vol:90e04893-b645-40ee-9ce5-2c7215902e52"
[v:94a8b2bf]: volumen-9-el-peso-de-la-clave-correcta.md "vol:94a8b2bf-80f7-40c4-8608-5332b817a790"
[v:dee69cb0]: volumen-1-la-libertad-se-mide.md "vol:dee69cb0-b295-48ff-b3ad-7f90ab779f60"
[v:e4265d85]: volumen-6-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17-4e2e-84b0-a7c0f9b881cb"
[v:ef502799]: volumen-5-la-reina-roja-de-las-reglas.md "vol:ef502799-8b23-444f-9566-57348bad9485"

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[0034c80c]: paper.md#7-conclusión "ref:0034c80c-84e9-44a9-8e5a-d632061388fb"
[1cd7ec10]: paper.md#apéndice-a-símbolos-y-equivalencias "ref:1cd7ec10-d5aa-4155-a4ce-b6055ec167b0"
[35dbd699]: paper.md#21-el-campo-y-la-conducta "ref:35dbd699-649e-49cc-9e73-bf265112f2d8"
[3dcb503c]: paper.md#43-el-criterio-general-linealizado-con-sus-límites "ref:3dcb503c-93d8-4dbb-95cf-871040121ebf"
[4190e4b7]: paper.md#21-el-campo-y-la-conducta "ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c"
[492e28a6]: paper.md#46-la-instancia-softmax-leída "ref:492e28a6-c2ba-49ea-8110-9f4a94250178"
[4acf3771]: paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:4acf3771-9b2c-449f-bbc1-9f7b64d5dc70"
[66f7e1ad]: paper.md#21-el-campo-y-la-conducta "ref:66f7e1ad-36b7-4dce-a70b-c32e2e96a7a8"
[6ce8a7df]: paper.md#l2-el-bivector-es-la-parte-antisimétrica-del-jacobiano-del-juego "ref:6ce8a7df-d279-4db5-b3cf-83ab7ade122b"
[71586fe0]: paper.md#k1-el-juego-lento-sobre-f-congelado-o-con-una-hoja-y-el-cruce-de-hopf-con-l_1-sin-calcular "ref:71586fe0-d00b-4ddf-b708-beeb70010abd"
[71c3ff50]: paper.md#22-dos-jugadores-el-juego-acoplado "ref:71c3ff50-b662-4b20-a910-4687d21959e8"
[73652025]: paper.md#k4-el-sistema-a-dos-escalas "ref:73652025-8216-4bfd-9cf7-0251504aa2e9"
[78a3e7a6]: paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:78a3e7a6-a40a-4aa2-9fe9-3eea127c6366"
[904a7afe]: paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:904a7afe-0941-4139-a577-6d118b197170"
[a63e28d0]: paper.md#41-el-caso-ideal "ref:a63e28d0-0f17-4805-8dc2-1264b499e795"
[ab92906d]: paper.md#apéndice-c-tres-lecturas-de-la-misma-computación "ref:ab92906d-5b40-408a-b2e0-c4d40190b7fa"
[b4d563a4]: paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:b4d563a4-f4b6-4e96-a42d-92019cee816d"
[b6bb104b]: paper.md#o1-cobertura-de-verificación-mecánica-coq "ref:b6bb104b-d67c-4610-8e8c-160c254100ff"
[c892438e]: paper.md#apéndice-k-el-juego-lento-de-las-reglas-teorema-1-y-su-caracterización "ref:c892438e-ab8d-4848-8727-b074e75748be"
[c8ccb8bd]: paper.md#apéndice-n-problemas-abiertos-con-su-prescripción "ref:c8ccb8bd-bf4e-441d-8e03-260b16e452a7"
[d3826d50]: paper.md#31-persecución-y-acoplamiento "ref:d3826d50-5363-4b67-8da6-008ff5eee5ce"
[d3eedbcc]: paper.md#k7-el-teorema-de-estabilidad-local "ref:d3eedbcc-131e-4d62-8af1-cc5caa667c09"
[e2d1392b]: paper.md#5-alcance-limitaciones-y-problemas-abiertos "ref:e2d1392b-3925-4686-b533-e54eed710af3"
[e6c74be4]: paper.md#apéndice-o-verificación-mecánica-resultado-por-resultado "ref:e6c74be4-df72-4f92-848f-f2a48ded379f"
[e7bedece]: paper.md#k4-el-sistema-a-dos-escalas "ref:e7bedece-25c1-477d-af1c-c6d3f7a69a99"
[ecba2324]: paper.md#31-persecución-y-acoplamiento "ref:ecba2324-fd38-45c6-b2a8-36f6a53ed2d0"
[f642847a]: paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:f642847a-f06b-420c-9f9a-ce45ff377422"
[f70f4550]: paper.md#apéndice-f-ejemplo-trabajado-autómatas-celulares-y-atención-a-temperatura-cero "ref:f70f4550-1d54-4342-88d8-60c0ed1937bd"
