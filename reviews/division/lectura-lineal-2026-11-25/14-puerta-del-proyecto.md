# Tramo 14 — la puerta del proyecto: `README.md` y `manuscript/GUIA_DE_LECTURA.md`

Lector 14. Leí entero y en orden, con `Read`: `README.md` (316 líneas) y `manuscript/GUIA_DE_LECTURA.md`
(144). Antes leí el `README.md` del relevo, `libro.md` entero (tramos 01–11) y los títulos de los hallazgos
altos y medios de 01 a 12. Verifiqué cada afirmación contra el paper, los volúmenes o el `.v`.

Probé que existe cada ruta que nombra el README: los 45 archivos y directorios de «Estructura del
repositorio», «Archivos internos», «Más contexto» y la tabla de artefactos. **Ninguna ruta muerta.** Los
conteos del árbol van todos en marcadores (`volumes_es`, `native_theories`, `wasm_theories`,
`bundle_theories`). La voz es tercera persona o impersonal en los dos archivos.

Nota del coordinador: la Observación 25 se reescribió durante el relevo. El lazo de un paso vale siempre; el
asintótico, sólo cuando la rotación respeta un modo lento. Ni el README ni la guía repiten la Observación 25.

## Resumen

Una alta, nueve medias, ocho bajas. Las dos puertas no repiten ninguna de las sobredichas conocidas del paper.
Fallan en tres cosas. La guía define $\lambda$ con el veredicto opuesto al de la Definición 5. Su
procedimiento «de punta a punta» certificaría el ⊢ más ancho que su `.v`. Y las raíces casi no llegan a la
puerta: Lewin aparece una vez en el README y ninguna en la guía.

## 0. Los pendientes del relevo, contra la puerta

| Sobredicha | ¿En la puerta? |
|---|---|
| Obs. 25, el lazo «en todo juego monótono» | No aparece. |
| «Sin rigidez no hay *small-gain*» | No aparece. |
| «El retardo sólo enlentece» | No aparece. |
| «La rotación nunca perjudica a $m=2$» | No aparece. |
| «$V=C$ nunca atractor» | No aparece. |
| Obs. 6 estirada al régimen | No; el volumen 5 se describe como «su medida», que es la Prop. 10. |
| Ecuación lenta leída como juego iterado | **Sí**: README 26, «corrigen sus reglas; tres destinos» (A4). |
| Una medición leída como teorema | No. |
| Las dos lecturas de la linealización mezcladas | **Sí**: guía 62 (A1) y README 91–93 (A3). |

---

## 1. Errores

### A1 (alta) — guía, línea 62: $\lambda$ con el veredicto opuesto al de la Definición 5

> «si su tamaño es menor que 1, la persona se preserva mientras actúa»

La Definición 5 (paper 536–541) dice lo contrario: con $|\lambda|<1$ la persona **se disuelve**. La guía
glosa el $\lambda$ de la Definición 5 con la lectura de la Proposición 4, la de $\rho$ alrededor de una
identidad $p^*\neq0$. La fila enlaza a la Definición 5, así que el lector encuentra el veredicto contrario
en el primer clic.

**Corrección** (fila entera):

> | **λ** | el factor por el que el entorno multiplica a la persona en cada paso. En el caso ideal, con $|\lambda|<1$ se disuelve, con $|\lambda|>1$ explota, y continúa en el filo $|\lambda|=1$. Alrededor de una identidad ya formada se lee otro factor, el de una perturbación, $\rho$: con $\rho<1$ la identidad resiste, y $1-\rho$ es su margen de continuación |

**Causa.** Un glosario de una línea comprimió dos lecturas en un símbolo. Es la clase del tramo 03, A3 (el
glosario del Apéndice A, línea 1293). La memoria del proyecto la nombra «persona contra perturbación». Se
repite donde una tabla da a $\lambda$ un solo veredicto: buscar «menor que 1» junto a «preserva».

### A2 (media) — guía, líneas 103–110: `Print Assumptions` no lista lo que la prueba supone

> «Coq lista todo lo que la prueba supone; después se borra la copia.»

`Print Assumptions` lista axiomas. No lista las premisas del enunciado ni las `Hypothesis` de sección, que
al cerrar la sección pasan a argumentos. `GoalFreedomMeetsContinuation.v` (línea 77) toma
`rho = 1 - eta * mu` como premisa. El procedimiento de la guía la daría por limpia. Es el caso que el tramo
11 llamó «⊢ de fila más ancho que su `.v`» (Obs. 25, Prop. 23(vi) con `Hqs`, Obs. 6, Prop. 7, 11, 15).

**Corrección** (reemplaza la frase y la siguiente):

> Coq lista los axiomas de los que depende la prueba; después se borra la copia. Las premisas no
> aparecen ahí: hay que leer el enunciado con `Check <teorema>.` y las líneas `Hypothesis` de su
> sección, y comparar cada una con las hipótesis del resultado en el paper. Una premisa que el paper no
> declara hace a la marca ⊢ más ancha que la prueba.

**Causa.** El procedimiento verifica la clase de supuesto que el proyecto ya controla (axiomas) y no la
que produjo los ⊢ anchos (premisas). Clase: guarda que mira el objeto equivocado.

### A3 (media) — README, líneas 91–93: la libertad-de-continuación con el umbral de la perturbación

> «si su estado se preserva, se disuelve o explota, con el umbral en el círculo unidad del radio espectral»

El destino del **estado** es la Definición 5 ($|\lambda|$, filo neutro). El radio espectral de una
**perturbación** es la Proposición 4. Con $\rho<1$ la perturbación muere, y eso es disolución si el punto
fijo es degenerado y persistencia si no. La frase pone el destino de una lectura con el umbral de la otra.

**Corrección:**

> - la **libertad-de-continuación** (¿puede seguir siendo uno mismo mientras lo intenta?): si su estado
>   se preserva, se disuelve o explota. Alrededor de una identidad ya formada se decide con el radio
>   espectral, la tasa a la que una perturbación crece o se apaga: por debajo de 1 la identidad resiste,
>   y lo que le falta para llegar a 1 es su margen de continuación.

**Causa y clase:** las de A1.

### A4 (media) — README, línea 26: «corrigen sus reglas; tres destinos posibles»

Los tres destinos de la Proposición 9 (converge, cicla, escapa) son de la **ecuación lenta**. Las
correcciones por pasos, $\theta_{k+1}=\theta_k-\eta_s\bar g$, convierten el ciclo ($\pm i\omega$) en una
espiral que se abre: $|1\mp i\eta_s\omega|>1$. Es la clase dominante del tramo 10 y el A2 del tramo 12.

**Corrección:**

> 4. [volumen 4, *La carrera de las reglas*][v:90e04893]: dos jugadores corrigen sus reglas; en el límite de correcciones chicas, tres destinos posibles.

**Causa.** Una descripción de una línea nombró el algoritmo y dio el resultado del flujo. Buscar
«corrig», «ajust», «paso» junto a «ciclo» o «giran».

### A5 (media) — guía, línea 32: «las reglas dan vueltas sin llegar»

Autovalores complejos de $J$ con parte real positiva dan una espiral que **llega**. «Sin llegar» es el
régimen rotacional de la Definición 9, que además pide que $J$ no sea positivo-estable. La Proposición 9(iv)
tiene las dos espirales: convergente y que escapa.

**Corrección** (celda «Qué es»):

> las reglas dan vueltas alrededor de su punto de asiento; llegan si la espiral se cierra, y no llegan en la Reina Roja rotacional (Definición 9). La parte antisimétrica $A$ es su semilla, no el giro

**Causa.** Se tomó el caso que el volumen 5 destaca por el objeto entero. Clase: ilustración leída como
definición.

### A6 (media) — guía, línea 41: «con el signo y la escala de allá»

La guía dice que el paper usa $\mathcal F$ con la escala de la física, $\varphi=-\mathcal F/T$. El
Apéndice A (paper 1254) y la instancia de la Definición 7 escriben $\mathcal F=-\ln Z$, sin $T$. Las dos
convenciones conviven en el paper (libro, tramo 03, 1254–1255); la guía afirma una sola.

**Corrección** (celda del paper y «Qué es»):

> | log-partición, $\varphi=\ln Z$ | el paper escribe $\mathcal F=-\ln Z$ en el Apéndice A y en la Definición 7, y $\mathcal F=-T\ln Z$, la energía libre de la física, en el Apéndice C; el volumen 6 llama energía libre a $\ln Z$, con el signo opuesto |

**Causa.** La guía tradujo a la convención que el paper debería tener, no a la que tiene. El arreglo de raíz
es unificar $\mathcal F$ en el paper (con firma del autor); mientras tanto la guía debe decir las dos.

### A7 (media) — README, líneas 33–34: «una parte de su resultado central todavía no está demostrada»

Lo que falta en la Proposición 25 es la **mecanización**: existencia, LaSalle, Morse y Bendixson son ◐ en
el Apéndice O, con prueba en el texto (libro, tramo 08). La guía, línea 93, dice que ∅ «no quiere decir “sin
demostrar”». El README dice lo contrario en la línea 33.

**Corrección:**

> Falta un volumen, *Dos jugadores, una energía libre*: espera a que su resultado central, la
> Proposición 25, esté verificado en Coq entero; hoy lo está en parte.

**Causa.** El criterio del plan («cuando sus núcleos sean ⊢», `plan-volumenes-2026-10-30.md:50`) se
tradujo como «demostrado». Clase: mecanizado leído como demostrado.

### A8 (media) — guía, líneas 75–78: el camino principal termina en §5 y saltea §7

> «Leer el cuerpo de corrido: §1 → §2–§4 → [§5]»

El cuerpo llega a §7. La Conclusión (paper 1236) lleva la raíz del cierre casi textual: «Libre no es quien
no tiene barreras, sino aquel cuyo esfuerzo no es cancelado por el campo». El camino principal la deja
afuera.

**Corrección:**

> 1. **Las dos libertades** (el hilo principal). Leer el cuerpo de corrido: §1 → §2–§4 → [§5][e2d1392b]
>    (alcance, qué podría resultar falso y problemas abiertos) → §7, la conclusión. §6 sitúa el trabajo
>    en la literatura y se puede dejar para después. Los apéndices no hacen falta para seguir el
>    argumento; qué está demostrado, resultado por resultado, lo dice el [Apéndice O][e6c74be4].

(El enlace a §7 necesita su id: `analysis/doc_refs.py` lo genera si §7 está en `result-ids.json`.)

**Causa.** El camino se escribió cuando §5 cerraba el argumento. Clase: estructura copiada a mano en una
puerta.

### A9 (media) — guía, tabla de la serie, líneas 24–47: faltan los dos nombres que la serie usa con dos objetos

La tabla traduce nombres, pero omite los que más confunden. «Reina Roja» es la escalar ($\gamma>1$) en el
volumen 1 (siete usos) y la rotacional (Def. 9) en el volumen 5 (ocho). «Norma» es $\mu_{\mathrm{cult}}$
en el volumen 3 (diez usos); en el paper es también $\mu'$ (tramo 01, C2).

**Corrección** (dos filas nuevas):

> | Reina Roja (volumen [1][v:dee69cb0]) | Reina Roja escalar, $\gamma>1$ (Proposición 8) | empujar más aleja la meta más rápido |
> | Reina Roja de las reglas (volumen [5][v:ef502799]) | Reina Roja rotacional (Definición 9) | las reglas giran sin llegar; la Proposición 8 prueba que las dos son independientes |
> | norma (volumen 3) | $\mu_{\mathrm{cult}}$, la tasa con que la norma disuelve la cultura adoptada (§4.6); **en §2.2 la norma es la rigidez del entorno, $\mu'$** | lo que borra lo que el grupo adoptó |

**Causa.** La tabla se construyó desde los nombres que la serie cambió, no desde los que el paper usa dos
veces. Clase: un nombre, dos objetos (tramos 01–11).

### A10 (media) — guía, líneas 112–113: el Apéndice N como lista completa de lo abierto

> «los problemas abiertos, cada uno con lo que haría falta para cerrarlo, están en el Apéndice N»

El tramo 11 encontró abiertos del cuerpo que N no lista: la constante del cruce, la uniformidad en $t_f$, la
necesidad del margen de retardo, el iterado a $m=2$, la pertenencia del instrumento a la clase de la Obs. 23,
el recongelar. También ítems de N ya resueltos o refutados (11 A2, A4). La puerta promete una completitud que
el apéndice no tiene.

**Corrección.** El arreglo de raíz está en N (tramo 11). La frase de la guía queda como está cuando N los
liste; hasta entonces, nada en la puerta.

**Causa.** Una promesa de la puerta sobre un apéndice que nadie compara con el cuerpo. Clase: la puerta
describe la estructura sin guarda.

---

## 2. Coherencia lineal

### C1 (media) — README 4–8 contra 73–74: la tesis de la caja no es la que el README dice que va primero

La línea 73 dice que la tesis son «las dos libertades, con el campo de Lewin del que nacen». La caja de la
tesis (4–8) habla del paisaje y del giro, que son la parte simétrica y la antisimétrica del jacobiano
(volumen 5), y del autómata (volumen 7). Ninguna raíz del origen está en la caja: ni Lewin, ni el entorno que
responde, ni medir. La estrategia editorial (§9) la eligió a propósito, como definición de la que las dos
libertades son lecturas, y el README lo aclara en 11. No propongo cambiar la caja.

**Corrección** (línea 73–74, que hoy promete algo que la caja no da):

> En la serie van primero los volúmenes de las dos libertades, que son las dos lecturas de esa derivada
> que el paper mide, con el campo de Lewin del que nacen. Los que siguen son el segundo hilo: las reglas,
> que dan las imágenes de la tesis (el paisaje y el giro), y los autómatas, que la muestran a escala.

**Causa.** La caja se cambió el 2026-11-07 y el párrafo de las capas siguió describiendo la tesis de antes.
Una alternativa, si el autor quiere a Lewin en la caja, es su firma: no la propongo.

Además, **sospecha** (baja): la partición en parte simétrica y antisimétrica depende de las unidades. Con
$bc>0$, un cambio de unidades anula $A$ (Prop. 7(iii-bis); tramo 03, A6). «La semilla de un giro» es
invariante sólo como condición necesaria: un espectro complejo pide $A\neq0$ en toda unidad. La caja no
promete más que eso, según la estrategia; queda anotada para la próxima ronda del comité.

### C2 (baja) — README 99–101 y paper §5.1: «el problema abierto que motivó el marco»

El marco nació de Lewin (origen, `af11d5a`). La estabilidad rápida apareció después, con el juego lento. El
README copia el título de §5.1 (paper 1029).

**Corrección** (README):

> El problema abierto central —esa estabilidad rápida para la atención *softmax* sin restricciones,
> con los dos jugadores acoplados— queda nombrado como tal.

En el paper, §5.1 «El problema abierto central», con firma del autor. **Clase:** historia del proceso
reescrita como origen.

### C3 (baja) — guía, líneas 29, 43 y 47: rangos de volúmenes que no coinciden con el uso

«Lectura» no aparece en el volumen 6 (cero usos) y sí en el 9 (dos). «Regla» de autómata es de los volúmenes
7–9, no 6–8; el volumen 6 usa «regla» sólo para nombrar los volúmenes 5 y 7. Con eso el volumen 6 queda en
dos filas de «regla» con objetos distintos.

**Corrección:** fila 29, «conducta (volumen 6), lectura (volúmenes 7–9)»; fila 43, «regla (volúmenes 4 y
5)»; fila 47, «regla (volúmenes 7–9)».

**Causa.** Rangos tipeados a mano. Una guarda podría contar el término en cada volumen citado.

### C4 (baja) — guía, línea 31: «cuánto responde el entorno a una unidad de esfuerzo»

$\gamma=u'(v)$ es la respuesta a una unidad **más**, no a una unidad. Leída como nivel, es la confusión
que la Observación 2 prohíbe (tramo 01, A6).

**Corrección:** «cuánto más responde el entorno a cada unidad extra de esfuerzo».

### C5 (baja) — guía, línea 85: «su propio criterio de estabilidad» sin «local»

El Teorema 1 es local y condicional a la estabilidad rápida (tramo 01, A4). El README, línea 96, lo dice
bien; la guía no.

**Corrección:** «aparece un juego más lento con su propio criterio local de estabilidad, condicional a que
los estados se asienten con las reglas quietas ([Teorema 1][d3eedbcc])».

### C6 (baja) — guía, líneas 51–52: «las dos últimas de las Definición 4 y 5»

$\gamma$ se define en la Definición 3; la 4 define $1-\gamma$. Además «de las Definición» no concuerda.

**Corrección:** «las dos últimas, de las Definiciones 3 y 5».

### C7 (baja) — README, líneas 111–116: «dos resultados de Weinberger y Shayevitz» y tres ítems

La lista tiene tres ítems. El tercero, la derivada discreta suavizada, es la Observación 16, propia del
paper. Las «reglas lineales» son los 16 caracteres con signo; el Apéndice F.4 llama lineales a 8 (tramo 10,
A4).

**Corrección:**

> Con eso se leen desde la atención dos resultados de Weinberger y Shayevitz (2018/19): las reglas
> que son un carácter con signo se recuperan a toda temperatura, y las separables por coordenada, con
> el factor restante no balanceado ni constante, fallan en algún vecindario a temperatura alta. Además,
> la respuesta de la conducta a un empujón de la consulta es la derivada discreta de la regla,
> suavizada, que voltear un bit determina (verificado en Coq).

---

## 3. Grasa y estructura vieja

### G1 (baja) — README, tabla de artefactos, líneas 165–184

Falta lo que el build produce hoy: `serie.html`, las nueve páginas de volumen, sus PDF y las monografías
(`build_all.sh` 131 y 135). La tabla dice construir «todo lo publicable». **Corrección:** una fila
«`artifacts/web/serie.html` y `artifacts/web/volumen-*.html` | La serie: la portada de los volúmenes y
cada volumen en la web, con su PDF». **Clase:** lista a mano de lo que un builder genera; candidata a
guarda contra `ls artifacts/web/*.html`.

### G2 (baja) — README, línea 135

«corta con un mensaje claro si falta `uv`, `pandoc` o `typst`»: con `--html-only` no pide `pandoc` ni
`typst` (`build_all.sh` 67–69). **Corrección:** «… si falta `uv`, o `pandoc` o `typst` cuando se construye
el PDF;».

### G3 (baja) — texto sobre el texto

README 95, «Cada pieza declara su estatus —demostrado, condicional, conjetura o vacío— donde se usa»: no
restringe nada y su único hogar real es la guía, 93–95. Cortar. Guía 3–5, «No repite su contenido … se
actualizan solas si el paper se renumera»: la primera frase es falsa (la guía tiene 23 filas de
traducción) y la segunda es mantenimiento. **Corrección:** «Una página para empezar el paper sin perderse
en él: dice por dónde entrar y adónde ir después.»

---

## 4. Lo que falta: las siete raíces en la puerta

| Raíz | README | Guía |
|---|---|---|
| lewin | sólo 73–74, de paso | **ausente** |
| respuesta | 13, «cómo responde el entorno» | 61, $\gamma$ |
| medir | 12–14 | 61 |
| seguir-jugando | **ausente** («seguir siendo uno mismo» es la continuación) | **ausente** |
| identidad-cultura | 25, título del volumen 3 | **ausente** |
| patrón-persona | **ausente** (103–110 da el autómata sin el patrón) | **ausente** |
| cierre | 11, parafraseado | **ausente** (y A8 saltea §7) |

### F1 (media) — la guía no nombra a Lewin

**Corrección** (al final de «La idea, en tres frases»):

> El punto de partida es Kurt Lewin: la conducta es función conjunta de la persona y su entorno,
> $B=f(P,E)$, y la atención le da a esa función una fórmula. Libre no es quien no tiene barreras, sino
> aquel cuyo esfuerzo no es cancelado por el campo, y que puede seguir jugando sin disolverse ni explotar.

Con eso llegan lewin, cierre y seguir-jugando, las tres en palabras del paper (1236).

### F2 (baja) — el patrón como persona, en el camino de los autómatas

**Corrección** (guía 79–82, tras «la conducta»): «En esa lectura el tablero es el entorno y un patrón,
como un *glider*, es la persona.» La imagen está en paper §2.3 (254–257).

**Causa común de F1–F2.** La guía se escribió como mapa del paper y el README como mapa del repositorio.
Ninguna de las dos se midió con `essence_check.py`. **Clase:** puerta fuera del alcance de la guarda de
raíces; extender `tests/test_essence.py` a `README.md` y a la guía.
