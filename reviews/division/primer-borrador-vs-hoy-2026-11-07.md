# El primer borrador contra el paper de hoy (2026-11-07)

**Pregunta del autor:** «siento que perdimos algo, como Lewin». Se leyó entero el primer borrador
(`git show af11d5a:manuscript/paper.md`, 2 de julio, 2.255 palabras) y se lo comparó con el paper de hoy
(109.268 palabras) y los ocho volúmenes. Cobertura: el borrador entero; del paper, el resumen, §1, §2.1,
§7 y los conteos por sección; de los volúmenes, conteos de términos y la apertura del volumen 1.

> **Corrección (2026-11-07, misma tarde).** El «51 %» de texto que habla del texto contaba el resumen, §1,
> el trabajo relacionado y la conclusión. Con la clase estrecha que mide `analysis/essence_check.py`
> (§1.1, §5, §6.1, §6.3, §6.4) es el **33 %** hoy, el **22,5 %** el 9 de julio y el **5,4 %** en el
> primer borrador. El resumen y §1 son la puerta, que tiene que llevar las raíces, y el trabajo relacionado
> habla de otros. La tendencia y la conclusión no cambian; la cifra sí. El seguimiento está en estrategia
> editorial §10 y en `reviews/division/plan-esencia-2026-11-07.md`.


## Las ideas del borrador, una por una

| # | Idea del borrador | Hoy en el paper | Hoy en los volúmenes |
|---|---|---|---|
| 1 | Lewin, $B=f(P,E)$, como marco: el título y la primera frase | fuera del título y del resumen; sobrevive en §2.1 como lista de vocabulario | **cero menciones** de Lewin en los ocho |
| 2 | Cada término de Lewin recibe una forma mínima (valencia, contemporaneidad, tensión, barrera, locomoción) | en §2.1, pero detrás del eslogan $S/C$ y de los *transformers* | ausente |
| 3 | El entorno no es pasivo: es un segundo jugador | §2.2, ampliado | volúmenes 2–4 |
| 4 | Dos inercias: la de la persona (identidad) y la del entorno (norma, cultura) | transformada: socialización y liderazgo pasaron a la libertad-de-continuación ($\lvert\lambda\rvert$) | ausente |
| 5 | La persecución y sus tres regímenes (Zenón, cinta, Reina Roja) | §3.1 | volumen 1, con la misma tabla |
| 6 | La libertad es una derivada: $\mathcal L=dr/dv=1-\beta$ | Definición 4 ($\gamma$); la tesis del README volvió a «la derivada», que es la del borrador | volumen 1 |
| 7 | No se siente; se mide. El test de dos niveles. Medir cuesta (control dual) | §3.2, demostrado (Proposición 2, Corolario 8) | volumen 1 |
| 8 | La barrera es dinámica: no hay muro, el campo cancela el esfuerzo | §3.2 | apenas («barrera», 2 veces) |
| 9 | Descongelar → mover → recongelar es bajar $\beta$ bajo 1, moverse y volver a subirlo | **perdida** | ausente |
| 10 | Alcance: local, relativa, sin carga moral | diluida en un §5 de 2.339 palabras | volumen 1 |
| 11 | «Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el campo» | §7, ampliada con la segunda libertad | no |

Lo que se agregó y no es ruido: la **libertad-de-continuación** («seguir siendo uno mismo»), y las
demostraciones. Las dos refuerzan la tesis del borrador en lugar de cambiarla.

## Dónde está el peso hoy

El cuerpo (hasta el Apéndice A) tiene 20.648 palabras, nueve veces el borrador:

| Parte del cuerpo | Palabras | Parte |
|---|---|---|
| El núcleo del borrador: §2.1, §2.2, §3, §4–4.4 | ≈ 8.000 | 39 % |
| El texto que habla del texto: resumen, §1, §1.1, §5, §6, §7 | ≈ 10.500 | 51 % |
| Autómatas y juego lento: §2.3, §4.5, §4.6 | ≈ 2.100 | 10 % |

Los apéndices suman 88.637 palabras; el más largo es la tabla de verificación (Apéndice O, 9.337).

## Lectura

**La deriva no está en la matemática sino en la puerta de entrada.** En el borrador la atención era
una nota de procedencia al pie de §2. Hoy es la segunda oración del resumen, y los autómatas están en el
título. La tesis del borrador era lewiniana, y el frente de hoy se lee como un paper de aprendizaje
automático y análisis booleano.

**Lewin se perdió justo en la capa que más lo necesita.** $B=f(P,E)$ es la entrada más accesible de
todo el trabajo, y la capa introductoria no lo nombra nunca. El volumen 1 abre con la misma pregunta que
el borrador, pero sin el campo que le daba sentido.

**Una idea se perdió entera.** El ciclo de Lewin descongelar → mover → recongelar como «bajar el
acoplamiento bajo 1, moverse, volver a subirlo» era la lectura más fuerte del borrador. Antes de
devolverla hay que verificarla contra la teoría de hoy: con dos libertades, recongelar podría ser
también recuperar la estabilidad, la libertad-de-continuación.

**El ruido es sobre todo autodescripción.** La mitad del cuerpo cuenta lo que el resto demuestra:
cuatro resúmenes (resumen, §1, §1.1, §6.1) dicen los mismos resultados con distintas palabras. Ya se
había medido (memoria «split the paper»): juntar esas cuatro autodescripciones rinde más que cualquier
división.

## Propuestas, para decisión del autor

1. **Lewin vuelve a la puerta:** la primera oración del resumen del paper y la apertura del volumen 1
   parten de $B=f(P,E)$, como el borrador. El título fijado el 2026-10-30 no se toca sin el autor; un
   subtítulo podría llevar a Lewin.
2. **El ciclo de Lewin vuelve**, como lectura rotulada, después de verificarlo con las dos libertades.
3. **Las cuatro autodescripciones se funden en una.** Sin pérdida: auditoría por oraciones antes de
   cortar.
4. **La atención baja de la segunda oración del resumen a su lugar del borrador:** el mecanismo del
   campo, no su presentación.

## Segundo punto de comparación: la versión del 9 de julio

Pedido del autor: comparar también con la segunda versión, la del 9 de julio. Se tomó la última de ese
día, `2ab3148` (25.355 palabras), de la que se generó el PDF de esa fecha. Se leyeron el resumen, §1,
§2.1 y el cierre de §5, y se midieron las secciones.

| | Borrador, 2 de julio | 9 de julio | Hoy |
|---|---|---|---|
| Palabras (cuerpo) | 2.255 (todo) | 11.240 | 20.648 |
| Título | «…la teoría de campo de Lewin y una medida operativa de la libertad» | «Libertad cuantificada: definición, formalización y medida de un acoplamiento dinámico de dos jugadores» | «Libertad cuantificada y reglas de autómatas» |
| El resumen abre con | Lewin, $B=f(P,E)$ | el Teorema 1, el juego lento de reglas; Lewin es la «primera capa» | las dos libertades en palabras llanas; después la atención y el autómata |
| Núcleo del borrador en el cuerpo | casi todo | 28 % (3.147) | 39 % (≈ 8.000) |
| Texto que habla del texto | ≈ 15 % | 33 % (3.744) | 51 % (≈ 10.500) |
| Hilo técnico lateral en el cuerpo | — | **38 %**: §4.5, el juego lento, 4.311 palabras | 10 % |
| Forma del resumen | un párrafo de 150 palabras | **un solo párrafo de 622 palabras** | cinco párrafos y una lista |

**El 9 de julio fue el pico de la deriva técnica, no hoy.** El resumen abría con el Teorema 1, y el
juego lento ocupaba más del cuerpo que las dos libertades juntas. Desde entonces el juego lento bajó al
Apéndice K, y el resumen abre otra vez con la idea en palabras llanas. En su primera oración, hoy está
más cerca del borrador que el 9 de julio.

**Lo que el 9 de julio tenía y hoy falta: la dirección del puente.** El resumen de julio decía «una
formalización mínima de la teoría de campo de Lewin, $B=f(P,E)$, produce como conducta exactamente la
atención». Lewin era el sujeto y la atención la consecuencia. Hoy la frase va al revés: «la regla con
la que alguien reparte su atención se modela con la misma fórmula de atención de los modelos de lenguaje
actuales». Lewin ya no figura, y el lector entra por los modelos de lenguaje. Ésa es la pérdida exacta.

**El ciclo de Lewin no se perdió en una limpieza: se transformó el mismo 2 de julio.** El segundo
borrador (`92e370a`) cambió «descongelar → mover → recongelar» por el **cuasi-equilibrio estacionario
de Lewin**, que es el germen de la libertad-de-continuación. Esa frase sigue en el paper (§4, «el
cuasi-equilibrio estacionario de Lewin»). Lo que se perdió es la imagen del ciclo, no su contenido. El
mismo borrador sacó a Lewin del título. Las inercias de identidad y norma, $\lambda$ y $\mu$, cedieron
sus letras a los autovalores.

**La autodescripción creció las dos veces:** de cerca del 15 % al 33 %, y de ahí al 51 %. Es la única
tendencia que no se corrigió en ningún momento.

### Las propuestas, ajustadas

1. **Devolver la oración de julio al resumen, con Lewin como sujeto:** «Una formalización mínima de la
   teoría de campo de Lewin, $B=f(P,E)$, da como conducta la fórmula de atención…», en lugar de la
   oración que entra por los modelos de lenguaje. Es una oración, y recupera la dirección del puente.
2. **Lewin en la apertura del volumen 1**, que hoy no lo nombra.
3. **El ciclo de Lewin como lectura de las dos libertades:** descongelar es bajar el acoplamiento,
   mover es usar la libertad-de-meta, y recongelar es volver al cuasi-equilibrio de la
   libertad-de-continuación. Antes de escribirla, verificarla contra §4.
4. **Fundir las autodescripciones**, la única deriva que creció sin pausa.
