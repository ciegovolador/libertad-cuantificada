# La esencia del trabajo: las dos primeras versiones contra hoy (2026-11-07)

**Pedido del autor:** «double down on the review of these two early versions and compare with current…
we want to see the essence of this work». Continúa `primer-borrador-vs-hoy-2026-11-07.md`.

> **Corrección (2026-11-12).** La revisión de la ejecución encontró que el ciclo de Lewin no se puede
> refutar con estos modelos: su norma no tiene contenido. Vale sólo que subir la norma de nuevo no fija lo
> adoptado (Observación 21 y §4.6).

> **Corrección (2026-11-07, misma tarde).** El «51 %» de texto que habla del texto contaba el resumen, §1,
> el trabajo relacionado y la conclusión. Con la clase estrecha que mide `analysis/essence_check.py`
> (§1.1, §5, §6.1, §6.3, §6.4) es el **33 %** hoy, el **22,5 %** el 9 de julio y el **5,4 %** en el
> primer borrador. El resumen y §1 son la puerta, que tiene que llevar las raíces, y el trabajo relacionado
> habla de otros. La tendencia y la conclusión no cambian; la cifra sí. El seguimiento está en estrategia
> editorial §10 y en `reviews/division/plan-esencia-2026-11-07.md`.


## Cobertura

Leído entero:
- el primer borrador (`af11d5a`, 2 de julio, 2.255 palabras);
- las dos notas de origen tal como entraron ese día: `sources/lewin-former-session.md` (la sesión
  exportada de Claude.ai, 933 palabras) y `sources/problema-persecucion-destino-movil.md` (2.198), esta
  última por sus secciones 1, 3.4 y 6.

Leído por partes:
- la versión del 3 de julio (`ae06e4f`), su resumen y §1–2;
- la del 9 de julio (`2ab3148`), su resumen, §1, §1.1, §2.1, §4.4 y el cierre;
- el paper de hoy: resumen, §1, §2.1–2.3, §4.4, §7 y el comienzo del Apéndice J;
- de los volúmenes, sólo conteos de términos y la apertura del volumen 1.

No se leyó el cuerpo de hoy de corrido. Las cifras por sección son conteos de palabras.

## 1. La esencia, en las palabras de origen

Siete ideas sostienen todo lo demás. Están en la sesión de origen y en el primer borrador, antes de
cualquier teorema.

1. **Lewin hecho preciso.** $B=f(P,E)$: la conducta es la persona leyendo su entorno. Formalizado al
   mínimo, eso **es** la atención: la valencia es $QK^\top$, la contemporaneidad es la *softmax*, la
   locomoción es la conexión residual. Lewin es el sujeto, y la atención su consecuencia.
2. **El entorno es un segundo jugador, y la libertad es su respuesta.** Lo que decide no es la
   distancia ni el muro, sino cómo responde el entorno cuando uno empuja. La libertad es una derivada:
   $\mathcal L=dr/dv=1-\gamma$.
3. **No se siente; se mide, y medir cuesta.** A esfuerzo constante la pendiente no está en el dato. Hay
   que perturbarse, y eso gasta progreso (control dual). La consecuencia práctica: si el campo es cautivo,
   **dejar de empujar y cambiar el juego**.
4. **La vida es una secuencia, y el fin es seguir jugando.** Entre un token de nacimiento y uno de
   muerte, el objetivo de cada jugador no es ganar sino seguir jugando: de ahí la segunda libertad, «seguir
   siendo uno mismo», y «sólo $|\lambda|=1$ es vida».
5. **Identidad y cultura son dos autodestilaciones.** Cada jugador se regula contra una copia lenta de
   sí mismo. La rigidez de la persona es su identidad y la del entorno su norma. Su competencia da la
   **socialización** (manda la norma) o el **liderazgo** (manda la identidad). Y el ciclo de Lewin
   *descongelar → mover → recongelar* es aflojar la norma, dejar correr el juego, y volver a fijarla.
6. **El autómata es una persona en su tablero.** «El tablero es el entorno, un patrón es la persona y
   las reglas son el acoplamiento» (3 de julio). Un *glider* es locomoción pura; una naturaleza muerta, un
   punto fijo; una semilla, un nacimiento; la extinción, una muerte.
7. **El cierre.** «Libre no es quien no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el
   campo», y después del 3 de julio, «y que puede seguir jugando sin disolverse ni explotar».

## 2. Dónde está cada idea hoy

| Idea | Paper de hoy | Volúmenes | Veredicto |
|---|---|---|---|
| 1. Lewin hecho preciso | §2.1, como lista de vocabulario; en el resumen la frase va al revés (la atención de los modelos de lenguaje modela a la persona) | **0** menciones de Lewin | **invertida en la puerta, ausente en la serie** |
| 2. La libertad es la respuesta, una derivada | Definición 4, §3.1; la tesis del README volvió a «la derivada» | volumen 1 | **conservada y reforzada** |
| 3. Se mide y cuesta; cambiar el juego | §3.2, demostrada (Proposición 2, Corolario 8); «cambiar el juego» aparece una vez | volumen 1 mide y cuesta; «dejar de empujar» o «cambiar el juego», **0** | **demostrada, pero sin su consecuencia práctica en la serie** |
| 4. La vida como secuencia; seguir jugando | §4.4 («sólo $\lvert\lambda\rvert=1$ es vida», con alcance), Apéndice D, §7 | volumen 2 trata la continuación; «seguir jugando», nacimiento y muerte, **0** | **conservada en el paper, sin su imagen en la serie** |
| 5. Identidad y cultura; socialización y liderazgo | §2.2 como «parámetros de diseño» $\lambda',\mu'$. El experimento de origen **se construyó** (el *Lewin-former*, `analysis/lewin_former.py`) y su lectura es $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, la identidad transmitida sobre la norma, en §4.6 (335 palabras) y el Apéndice J | «cultura», **0** | **medida y enterrada; el ciclo de Lewin, perdido** |
| 6. El autómata es una persona | una oración en §2.3 (*glider*, naturaleza muerta, semilla, extinción) | *glider*, **0**; el autómata de la serie es otra pregunta: qué reglas sobreviven al calor | **transformada en otra tesis** |
| 7. El cierre | §7, entero | **no** | **conservado en el paper** |

## 3. Dónde está el peso

**El paper:**

| | 2 de julio | 9 de julio | Hoy |
|---|---|---|---|
| Cuerpo (palabras) | 2.255 | 11.240 | 20.648 |
| Las siete ideas (núcleo) | casi todo | 28 % | 39 % |
| Texto que habla del texto | ≈ 15 % | 33 % | 51 % |
| Hilo técnico en el cuerpo | — | 38 % (el juego lento) | 10 % |
| El resumen abre con | Lewin | el Teorema 1 | las dos libertades en palabras llanas |

**La serie**, que es la cara pública:

| Volúmenes | Tema | Palabras | Parte |
|---|---|---|---|
| 1–2 | las dos libertades | 4.497 | 26 % |
| 3–4 | el juego de las reglas | 4.155 | 24 % |
| 5–8 | la atención, el cubo, el calor y los autómatas | 8.391 | **49 %** |

La serie dedica la mitad a lo que en el origen era el mecanismo (idea 1) y su modelo (idea 6). Las ideas
4 y 5, las más humanas, no tienen volumen.

## 4. Cómo se fue la esencia: cuatro mecanismos

**El puente se dio vuelta.** El 9 de julio el resumen decía «una formalización mínima de la teoría de
campo de Lewin, $B=f(P,E)$, produce como conducta exactamente la atención». Hoy dice que la regla con la
que alguien reparte su atención «se modela con la misma fórmula de atención de los modelos de lenguaje».
El lector entra por la herramienta, no por la pregunta.

**La herramienta del momento ocupó la puerta.** En julio fue el juego lento: el Teorema 1 abría el
resumen y ocupaba el 38 % del cuerpo. Eso se corrigió y bajó al Apéndice K. En octubre fue el análisis
booleano: los autómatas entraron al título y a cuatro de ocho volúmenes. Eso no se corrigió. Cada vez, el
resultado más difícil de probar terminó presentado como el más importante.

**El rigor movió las lecturas en vez de rotularlas.** Socialización, liderazgo, cultura, nacimiento,
muerte y «cambiar el juego» son lecturas, y la disciplina del proyecto pide decirlo (STYLE_GUIDE
§IX-bis). Se dijo, y además se las mandó al Apéndice J, a §4.6 o a una sola oración. Una lectura
rotulada puede estar en la puerta. Las que se movieron son justo las que dicen por qué importa.

**La autodescripción creció sin pausa:** del 15 % al 33 % y al 51 % del cuerpo. Es la única tendencia
que ninguna revisión corrigió. Cuatro secciones (resumen, §1, §1.1, §6.1) cuentan los mismos resultados.

## 5. Lo que falta, por orden de peso

1. **Lewin como sujeto, en la puerta.** La oración del 9 de julio en el resumen del paper, la apertura
   del volumen 1, y un subtítulo («la teoría de campo de Lewin, hecha medible» o similar). El título fijado
   el 2026-10-30 es decisión del autor.
2. **Un volumen sobre identidad y cultura.** El experimento de origen existe y está medido: $R_0$, la
   identidad transmitida sobre la norma, separa socialización de liderazgo en $R_0=1$. Es el resultado más
   cercano a la pregunta humana del trabajo, y la serie no lo nombra. Alcance que tiene que viajar con él:
   las tres fases son un umbral de lectura sobre $R_0$, no hay transición temporal entre ellas, y el
   instrumento mide el mapa de transmisión con el campo de $P$ ya entrenado (Apéndice J).
3. **La consecuencia práctica en el volumen 1:** si el campo es cautivo, dejar de empujar y cambiar el
   juego. Está en el paper, demostrada en su parte medible, y es la frase que un lector se lleva.
4. **La imagen de la vida en el volumen 2:** un juego que no se gana sino que se sigue jugando, entre un
   nacimiento y una muerte. La matemática ya está en ese volumen; falta la imagen que la motivó.
5. **El autómata como persona.** Un *glider* es alguien que sigue siendo él mismo mientras se mueve:
   la libertad-de-continuación hecha visible, y la portada pensada para el libro (el cañón de Gosper). La
   serie usa los autómatas para otra pregunta, legítima, que hay que nombrar como segundo hilo y no como
   la tesis.
6. **El ciclo de Lewin**, como lectura de $R_0$ y de las dos libertades, verificado antes contra §4 y el
   Apéndice J: descongelar es bajar la norma ($\mu_{\mathrm{cult}}$) hasta que $R_0>1$; recongelar es
   devolver el sistema a un punto fijo estable.
7. **Una sola autodescripción.** Fundir resumen, §1, §1.1 y §6.1, con auditoría por oraciones antes de
   cortar.

## 6. Lo que no hace falta recuperar

- El problema estático del combustible y la velocidad de máxima economía: era el fondo, no la tesis.
- Las correspondencias especulativas de la sesión de origen: varias cabezas de atención como sistemas
  de tensión coexistentes, las capas como diferenciación del espacio vital, las máscaras como barreras.
  Nunca se probaron, y la barrera ya tiene su forma ($w_i\to0$, y la barrera dinámica de §3.2).
- La maquinaria (Teorema 1, Clifford, el cubo): es la demostración, y vive en el lugar correcto, abajo.

## 7. La esencia en una frase, para que el autor la juzgue

Candidata, no decidida: *La conducta es una persona leyendo su entorno, como en Lewin; la libertad es
cuánto de su esfuerzo sobrevive a la respuesta del entorno, y cuánto de ella misma sobrevive al juego.*
Las dos mitades son las dos libertades; «leyendo» es la atención; «sobrevive» es el umbral en 1 de cada
una.
