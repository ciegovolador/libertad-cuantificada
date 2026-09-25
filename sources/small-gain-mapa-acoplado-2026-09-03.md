# Small-gain sobre el mapa acoplado de dos jugadores

Fecha: 2026-09-03. Estado: `coq/theories/CoupledSmallGain.v`, 30 resultados,
0 `Admitted`, `check.sh` código 0.

## Por qué esto y no otra cosa

El cuarto aviso de la estabilidad rápida (Apéndice K.4) dice dos cosas. Una, que **ninguna** de las
clausuras del apéndice analiza el mapa acoplado $F$ de dos jugadores: todas analizan el
subsistema de un jugador con el entorno congelado. Dos —y esto es lo que se aprovechó
aquí— que *«el candidato natural es un argumento tipo small-gain sobre las sensibilidades
cruzadas $\|D_Eb^P\|,\|D_pb^E\|$»*.

Ese candidato estaba **nombrado y sin intentar**. Aparecía exactamente una vez en el
paper, una vez en `TODOS.md` —donde quedó diferido a «una sesión futura dedicada»— y cero
veces en Coq. Era, con diferencia, el hueco de mayor apalancamiento del proyecto: todo el
Teorema 1 pasa por la estabilidad rápida, y la estabilidad rápida está enunciada sobre $F$, no sobre el subsistema reducido.

Lo que cambió el precio es la cadena de la capa tanh
([`cadena-contraccion-capa-tanh-2026-09-03.md`](cadena-contraccion-capa-tanh-2026-09-03.md)).
Un argumento small-gain necesita dos ingredientes: que cada subsistema aislado contraiga, y
que las sensibilidades **cruzadas** estén acotadas. El primero es exactamente esa cadena.
El segundo necesitaba que $\tanh$ fuera 1-Lipschitz — que sale de $0<1-\tanh^2\le1$, cuya
mitad inferior se probó el mismo día para otra cosa. Sin eso las cruzadas se pueden
postular pero no calcular.

## El argumento

**Núcleo, abstracto.** Si
$$|\mathcal P(p,e)-\mathcal P(p',e')|\le a|p-p'|+b|e-e'|,\qquad
|\mathcal E(p,e)-\mathcal E(p',e')|\le c|p-p'|+d|e-e'|,$$
entonces, con $M:=\max(|p-p'|,|e-e'|)$, cada componente está acotada por $(a+b)M$ y
$(c+d)M$ respectivamente, luego el par contrae en norma del máximo con factor
$$q:=\max(a+b,\;c+d).$$
Aquí $b$ y $c$ **son** las sensibilidades cruzadas del aviso.

**Instanciación sobre el mapa literal de §2.2**, con las copias EMA congeladas:
$p_{t+1}=(1-\lambda')p_t+\lambda'\bar p+\eta\,b^P(p_t,e_t)$, simétrico para $e$. Sale
$$a=|1-\lambda'|+\eta L_{pp},\quad b=\eta L_{pe},\quad
c=\eta L_{ep},\quad d=|1-\mu'|+\eta L_{ee}.$$

**Condición small-gain**, en la forma legible:
$$|1-\lambda'|+\eta(L_{pp}+L_{pe})<1,\qquad |1-\mu'|+\eta(L_{ep}+L_{ee})<1.$$
Cada jugador amortigua su propia desviación **más** la ganancia que le entra del otro.

Bajo ella: contracción estricta, y **a lo sumo un punto fijo conjunto**. Son las piezas 1
y 3 de la estabilidad rápida —unicidad, y el radio espectral, que queda acotado por la norma inducida—,
esta vez sobre el mapa acoplado.

**Testigo de no vacuidad.** La familia separable
$b(p,e)=\beta_1\tanh(p/s)+\beta_2\tanh(e/s)$ cumple las hipótesis con
$L_{pp}=|\beta_1|/s$, $L_{pe}=|\beta_2|/s$ explícitas. La separabilidad es **elección de
modelo declarada**, no derivada de la energía libre de atención; sirve para mostrar que el
juego de hipótesis no es vacío, nada más.

## Alcance honesto — lo que esto NO es

Conviene decirlo antes de que alguien lo cite de más:

- **No es la estabilidad rápida cerrada.** Faltan la pieza 2 —estabilidad asintótica **global** de la EDO,
  que no se sigue de la contracción del mapa— y la verificación de que el abierto
  small-gain sea no vacío para la instancia de atención real, donde $L_{pe}$ y $L_{ep}$
  dependen de $W_q,W_k,W_v$ y de $T$. Esa última es la pregunta interesante que queda.
- **Teachers congelados.** El $x$ de la Definición 7 tiene cuatro componentes
  $(p,p',E,E')$; aquí se mueven dos. Es estrictamente más que el estado del arte previo
  —un jugador, el otro congelado— y estrictamente menos que $F$.
- **Escalar.** Un grado de libertad por jugador. El caso vectorial pide la norma inducida,
  no una reescritura del argumento.

## Qué habilita

1. La pregunta abierta deja de ser «¿cómo se ataca el mapa acoplado?» y pasa a ser
   **«¿es no vacía la región small-gain para la atención?»** — que es una pregunta
   acotada y calculable: hay que acotar $\|D_Eb^P\|$ para $b^P$ la conducta de atención,
   y eso es cota de Jacobiano de softmax, cosa que el proyecto ya tiene trabajada (§1.2,
   Gap 1). Ésa es la continuación natural, categoría (a).
2. Descongelar las EMA: con $\lambda'$ y $\mu'$ como mezcla convexa, las copias lentas
   añaden dos componentes cuya dinámica es afín y contractiva por construcción. El
   argumento small-gain a cuatro componentes debería salir del mismo núcleo abstracto sin
   reescribirlo — sólo cambia la matriz de ganancias, de $2\times2$ a $4\times4$.
   Categoría (a).
3. El caso vectorial, vía norma inducida. Categoría (a), mecánico pero voluminoso.
