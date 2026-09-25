src: revisión editorial propia, siguiendo el proceso de `.claude/skills/source-integration/SKILL.md`
title: Bloques de coherencia staged — Prioridades 1, 3, 4 del plan (Prioridad 2 en desarrollo aparte)
o/: Claude Code (sesión 2026-07-18)

# Bloques de coherencia

**Estado: Prioridades 0, 1 y 3 APLICADAS a `manuscript/paper.md`** (autorizado por el
usuario, "ok apply"), y **pulidas tras una lectura adversarial final** (pedida
explícitamente: "check with outside voice... coq... look for previous overlooked ideas").

**Verificación post-aplicación, en dos rondas:**
1. Coq: `coq/theories/Continuation.v` re-verificado limpio (0 errores) — el núcleo
   matemático de Prioridad 0 sigue intacto.
2. Lectura adversarial independiente (Opus) del párrafo ya aplicado en su contexto real
   de §4.4, no del borrador: encontró dos problemas editoriales genuinos que ningún
   chequeo de tipo/cita/Coq anterior podía atrapar — (a) la cláusula de Nowak-Sigmund
   volvía autocontradictoria la frase "no dos analogías" (listaba dos familias de citas
   mientras lo negaba); (b) "como antes" era un eco de proceso de redacción que un lector
   de primera vez no puede seguir (viola la regla de estilo "debe leerse como la primera y
   única versión"). **Corregido**: se quitó la cláusula de Nowak-Sigmund del cuerpo del
   párrafo (la cita completa de Nowak y Sigmund 1992 se retiró de Referencias por quedar
   huérfana — sigue documentada como hallazgo válido en este archivo, sólo no en el
   cuerpo del paper) y se quitó "como antes". Referencias renumerada 1-121 tras el
   retiro, sin huecos, sin fugas a `sources/`. Prioridad 4 sigue siendo sólo una
   convención declarada, sin edición. Prioridad 2 (obras internas de $S$) sigue sin
   aplicar — más grande, en desarrollo aparte.

**Nota sobre "three stage"**: el usuario repitió la misma pregunta ya investigada a fondo
antes en esta sesión (§ más abajo, "Búsqueda de ideas descartadas"). No se encontró
información nueva que cambie el veredicto ya cerrado: revivir las etapas 1-3 en el cuerpo
del paper sigue rechazado (errores de categoría en el mapeo §3/§4.1, y la etapa 3
revive una controversia de Langton que el paper ya cerca correctamente).

Fuente: `reviews/content/COHERENCE_REORGANIZATION_PLAN.md`. Cada bloque documentado con
el mismo proceso usado para las candidatas delta-rule (creativo → rigor → Coq si aplica →
independiente). La Prioridad 2 (obras internas de $S$) es sustancialmente más grande y se
desarrolla en su propio archivo, `sources/subjetividad-obras-internas.md`.

## Prioridad 1 — Resumen, línea 19

**Texto actual**: "el Teorema 1 (§4.5) es el paso **necesario** para extenderla al caso
en que ambos jugadores reescriben sus propias reglas."

**Rigor check**: verificado directamente contra §4.5.10 (paper.md:957-968), que dice
"El Teorema 1 no es un teorema sobre la atención *softmax* real" — ninguna de las cuatro hipótesis del puente
verificada para la instancia que motiva el marco. "Paso necesario" en el Resumen
promete más certeza de la que §4.5.10 admite. No requiere Coq (es una cuestión de
registro epistémico, no una afirmación matemática nueva).

**Texto propuesto**:

> Lo que faltaba era esa formalización misma; el Teorema 1 (§4.5) es el resultado técnico
> que la extiende al caso en que ambos jugadores reescriben sus propias reglas —condicional
> a hipótesis verificadas para el régimen lineal (§4.5.7) y todavía abiertas para
> *softmax* (§4.5.10)—, con protocolo de medición incluido cuando la cantidad no es
> observable en reposo.

**Estado**: listo para aplicar, riesgo mínimo (una frase, no reordena nada).

## Prioridad 3 — Apéndice E, apertura

**Ubicación**: `manuscript/paper.md` línea 1571, inicio del Apéndice E ("La clasificación
teoría-independiente").

**Rigor check**: verificado que Apéndice F ya se autodescribe como ejemplo ("Ejemplo
trabajado", título literal); Apéndice E no tiene una frase equivalente pese a apoyarse
fuertemente en las clases de Wolfram.

**Texto propuesto**, a insertar como primera frase tras el título:

> Esta clasificación se ilustra principalmente con autómatas celulares, pero cubre
> sistemas guiados por reglas en general; no es una segunda teoría corriendo en paralelo
> a §4.5, es un mapa del estado del conocimiento sobre la pregunta que §4.5 resuelve por
> completo sólo para el caso lineal-cuadrático.

**Estado**: listo para aplicar, riesgo mínimo.

## Prioridad 4 — Convención declarada, sin edición a `paper.md`

No hay texto para aplicar. La convención a declarar (ya practicada de facto en
`sources/delta-rule-review-log.md`): cualquier resultado del hilo IA/LLM
(delta-rule/GRPO/DPO/difusión, etc.) que complete el proceso completo (creativo → riguroso
→ Coq si aplica → independiente) tiene como destino por defecto una nueva entrada de
Apéndice H ("Puentes con la literatura externa" → reencuadrado como "áreas de
aplicabilidad" si se aplica la Prioridad 2's reubicación de H.9 fuera de H), no un lugar
nuevo. Ya documentado implícitamente; este bloque sólo lo hace explícito.

**Estado**: sin acción sobre `paper.md`; regla de proceso únicamente.

## Prioridad 0 — el "por lo tanto" entre las dos libertades: YA EXISTE, sólo falta la referencia cruzada

**Pedido del usuario, investigado por separado con una derivación matemática real (no
sólo búsqueda de conexión), sesión continuada.** El plan original dejó esto
explícitamente fuera de alcance ("forzarlo sin prueba sería peor que el problema").
Se investigó de todos modos, con rigor genuino — y el resultado es mejor de lo esperado:
**el puente ya está probado en el cuerpo del paper**, sólo no está señalado donde debería.

**La derivación** (verificada línea por línea contra el paper, no asumida): cerrando el
lazo de persecución con una ley de realimentación $v=v(s)$, la linealización de
$\dot s=u(v(s))-v(s)$ en el punto fijo da $g'(s^\star)=-v'(s^\star)(1-\gamma)$ — el
**umbral** $\gamma=1$ es invariante a la ganancia $v'(s^\star)$, aunque la *magnitud* del
autovalor no lo es (requiere una ley de control que la Definición 3 no fija). Pero el
paper **ya contiene** el caso donde esa ley de realimentación se hace explícita:
**Proposición 3(iv)** (paper.md:385-387): "si la persona traslada uno a uno el esfuerzo
observado ($a=1$)... $|\lambda_\pm|=\sqrt{|\gamma|}$; en particular $|\lambda|=1
\iff|\gamma|=1$" — con **Corolario 1** dando la tabla completa, signo incluido
(paper.md:390-401). Esto **es** la identidad exacta, ya demostrada
(Apéndice G.4/G.5), en el caso lineal bilateral.

**Lo que falta no es matemática nueva — es que §4.4 no la señala.** §4.4 (paper.md:453-467)
presenta $\gamma$ y $|\lambda|$ lado a lado en una tabla (líneas 457-460) sin mencionar
que Proposición 3(iv), dos secciones antes, ya da el puente exacto entre ambos en el caso
$a=1$. El "y" que la revisión ABT marcó como el más débil del paper es honesto en general
(Prop. 4/$\rho(J)$ no contiene $s$ como coordenada — no hay "por lo tanto" general sin una
ley de realimentación añadida) **pero no en el caso particular que el paper ya resolvió**.

**Texto propuesto, versión final (dos pasadas de literatura + refutación + guardrail de
caveat-sprawl aplicado por el propio agente de investigación)**, un párrafo agregado al
final de §4.4 (sin tocar la tabla ni el Ancla intuitiva) — **una sola pieza de prosa**,
no una acumulación de citas: el bloque extenso de ciencias sociales de abajo es rastro de
auditoría, no texto candidato; sólo Nowak-Sigmund (el que sí pasó el chequeo de tipo)
entra a la oración:

> En el caso lineal bilateral ($a=1$, persona traslada uno a uno el esfuerzo observado),
> esta aparente independencia se cierra exactamente: la Proposición 3(iv) da
> $|\lambda_\pm|=\sqrt{|\gamma|}$, así que $\gamma=1$ y $|\lambda|=1$ son **el mismo
> cruce** —el punto de ganancia-de-lazo unitaria de un sistema de realimentación negativa
> (Nyquist, 1932; Black, 1934; generalización multivariable en MacFarlane y Postlethwaite,
> 1977), y la misma pendiente unitaria de las estrategias reactivas de las que *tit-for-tat*
> es el caso extremo determinista (Nowak y Sigmund, 1992)— no dos analogías; el Corolario 1
> tabula el resto del eje. Fuera de ese caso
> lineal, la Proposición 4 no contiene la brecha $s$ como coordenada de su Jacobiano, y la
> relación general queda, como antes, declarada y no derivada.

**Alternativa más completa (mismo agente de investigación, tercer informe — verificada
antes de aceptar, no copiada tal cual)**: un párrafo separado, después del anterior, que
además incorpora la tabla de ejemplos y la nota Berry/TKI en prosa en vez de sólo la
tabla. Útil si se prefiere una sola pieza autocontenida en vez de dos oraciones cortas:

> Fuera del caso $a=1$, las dos libertades se separan, y el eje $a$ admite una lectura de
> estilo de respuesta interpersonal. $0<a<1$ corresponde a variantes generosas o
> acomodaticias, $a=0$ a no reaccionar, y $a<0$ a reacción inversa —una gradación que el
> instrumento de Thomas y Kilmann (1974) captura como analogía de estilo
> (competir/evitar/ceder/colaborar), no como identidad—. Que la pendiente sea *una sola*
> magnitud con signo es también por qué la tipología bicategórica de aculturación de
> Berry (1997), con sus dos ejes binarios de identidad cultural, no aplica aquí: no hay
> segundo eje que recuperar. La separación es concreta: con $\gamma=\tfrac12$, en $a=2$ la
> persona es libre pero el par toca el filo de continuación —sobre-corrige y escapa—; con
> $\gamma=\tfrac32$ y $a\in\{0,\tfrac12\}$ el par es estable pero la persona no puede
> influir. Sólo en $|a|=1$ ambos veredictos colapsan al mismo cruce.

**Bibliografía verificada para cualquiera de las dos versiones** (DOIs confirmados en
vivo, incluido el de Nowak-Sigmund que el propio agente marcó como "completado por
patrón, no verificado" — re-verificado independientemente antes de aceptarlo, coincide):
- Axelrod, R. y Hamilton, W. D. (1981). The Evolution of Cooperation. *Science*
  211(4489):1390-1396. doi:10.1126/science.7466396
- Axelrod, R. (1984). *The Evolution of Cooperation*. Basic Books, Nueva York.
- Nowak, M. y Sigmund, K. (1992). Tit for tat in heterogeneous populations. *Nature*
  355(6357):250-253. doi:10.1038/355250a0 — **re-verificado independientemente vía
  WebSearch, confirmado exacto**.
- Thomas, K. W. y Kilmann, R. H. (1974). *Thomas-Kilmann Conflict Mode Instrument*.
  Xicom, Tuxedo, NY. (instrumento; sin DOI, confirmado que no existe)
- Berry, J. W. (1997). Immigration, Acculturation, and Adaptation. *Applied Psychology:
  An International Review* 46(1):5-34. doi:10.1111/j.1464-0597.1997.tb01087.x — citado
  únicamente para decir que **no** aplica.

**Por qué esta versión es más fuerte, no sólo mejor citada (sesión continuada).** Se pidió
explícitamente intentar generalizar el puente más allá de $a=1$ (usando el criterio de
Nyquist multivariable, que sí relaciona un umbral escalar de ganancia de lazo con
autovalores de una matriz — el mismo tipo de generalización que Proposición 4 necesitaría)
**y también intentar refutarlo**. Resultado, verificado con álgebra explícita, no sólo
argumentado:
- **El nombre generaliza; la identidad, no.** $\rho(J)=1$ **es**, literalmente, la
  frontera de Nyquist generalizada discreta (autovalor de la matriz de ganancia de lazo
  tocando el círculo unitario) — un hallazgo real, citable, que nombra con precisión de
  qué frontera se trata. Pero la ganancia de lazo de Proposición 3 es el **producto**
  $ac$ (Prop. 3(iii): $v_t\mapsto v_{t+2}=ac\,v_t$), mientras que $\gamma=c$ es sólo
  **una pata** del lazo. La coincidencia de umbrales requiere $|a|=1$ exactamente —no es
  una restricción arbitraria del paper, es lo que el propio criterio de Nyquist exige
  para que una pata sola valga como ganancia de lazo completa.
- **Contraejemplo real, dentro de la propia Proposición 3, refutando la generalización.**
  Con $a=2,\ \gamma=c=\tfrac12$: $\gamma=\tfrac12<1$ (libre según la Definición 4), pero
  $ac=1\Rightarrow\rho(M)=1$ (exactamente en el filo de continuación). Los dos umbrales
  cruzan en valores de $\gamma$ distintos —separados por un factor de $a$— para cualquier
  $a\neq\pm1$. La independencia de las dos libertades, fuera de $a=1$, no es sólo "no
  demostrada": es **activamente falsa** como identidad general, con un contraejemplo
  explícito.

**Conclusión**: la Prioridad 0 **no se amplía** más allá de $a=1$ —la ruta de Nyquist
multivariable lo intentó honestamente y no lo logró, con una razón matemática precisa, no
una limitación de tiempo—. Lo que sí gana es una identificación citable de **por qué**
$a=1$ es exactamente la condición correcta (no arbitraria) y una referencia externa sólida
(teoría de control, no sólo economía/dinámica de poblaciones como las citas ya presentes
en Proposición 3). Referencias verificadas en vivo: Nyquist (1932), *Bell System
Technical Journal* 11(1):126-147, doi:10.1002/j.1538-7305.1932.tb02344.x; Black (1934),
*BSTJ* 13(1):1-18, doi:10.1002/j.1538-7305.1934.tb00652.x (la cita AIEE de
`multiplier-feedback-gamma.md` también es real, BSTJ es la más estándar); MacFarlane y
Postlethwaite (1977), *International Journal of Control* 25(1):81-127,
doi:10.1080/00207177708922217.

**Ciencias sociales: Axelrod y acculturation, investigados y verificados en vivo (sesión
continuada).** Pedido explícito del usuario: incorporar tit-for-tat (Axelrod) y la teoría
de aculturación (Berry) como marco social para el eje $a$, y dar más ejemplos de qué pasa
fuera de $a=1$. Misma disciplina que el resto de esta sesión: verificar, no asumir, e
intentar romper la conexión antes de aceptarla.

- **Tit-for-tat (Axelrod): RECHAZADO como identidad directa, ACEPTADO vía una
  generalización real.** Axelrod y Hamilton (1981, *Science* 211(4489):1390-1396,
  doi:10.1126/science.7466396) y Axelrod (1984, *The Evolution of Cooperation*) describen
  una **estrategia discreta** sobre un dilema del prisionero repetido (movidas binarias
  cooperar/desertar, matriz de pago) — un objeto formal distinto de la **pendiente
  continua** $a$ de la Proposición 3. Llamarlos "lo mismo" porque ambos se describen como
  "espejar lo que recibiste" es exactamente la trampa de resemblance verbal que esta
  sesión viene evitando en otros lados. **El puente real** pasa por las
  **estrategias reactivas** (Nowak y Sigmund, 1992, *Nature* 355:250-253): una
  generalización continua de TFT, $(p,q)$=probabilidad de cooperar tras C/D del rival,
  con cooperación esperada $\Pr(C_{t+1})=q+(p-q)x_t$ — una curva de reacción genuina,
  con **pendiente $(p-q)$**. TFT es la esquina $(1,0)$, pendiente $=1$: exactamente
  $a=1$. La cita correcta no es "TFT = $a=1$", es "$a=1$ es la esquina de pendiente
  unitaria de las estrategias reactivas de las que TFT es el caso extremo determinista."
- **Aculturación (Berry) vs. el escalar $a$: RECHAZADO como correspondencia de tipo.**
  Berry (1997, *Applied Psychology: An International Review* 46(1):5-34,
  doi:10.1111/j.1464-0597.1997.tb01087.x) da cuatro estrategias sobre **dos ejes
  binarios independientes** (mantener cultura de origen: sí/no; adoptar cultura
  anfitriona: sí/no) — una **elección categórica de identidad frente a dos culturas
  distintas**. $a$ es un **único escalar continuo con signo**, reaccionando a **un solo**
  entorno. No hay segundo eje que recuperar de una pendiente, y Berry no representa
  $a<0$ (reacción inversa) ni $a>1$ (sobre-reacción/escalada) — sus celdas no están
  ordenadas por magnitud. Se descarta **contra este objeto**.

- **Aculturación (Berry) vs. $\lambda'$ (rigidez de identidad) × $\gamma$/acoplamiento
  con $E$: re-chequeado por separado (pedido del usuario, "influencia de E en
  autovalor") — ACEPTADO MÁS DÉBIL, no rechazado, pero con un límite real, no cosmético.**
  A diferencia de $a$, $\lambda'$ (§2.2, paper.md:206-210: rigidez con que un jugador
  "defiende su dirección," **mantener el propio rumbo**) y $\gamma$ (acoplamiento con el
  entorno, **compromiso con el otro**) sí son dos capas de modelado declaradas
  independientes por el propio paper ("Son capas de modelado distintas") — el objeto
  correcto para probar contra Berry, no el escalar $a$.
  - **Lo que sobrevive**: la asimetría "el entorno anula la intención individual" **sí**
    tiene apoyo matemático real — Definición 5 ($Ep=\lambda p$): un entorno dominante
    (bajo $|\lambda|$ en la dirección de la persona) fuerza disolución
    **independientemente de $\lambda'$**, que ni siquiera entra en esa definición. Es el
    eco fiel de "una sociedad anfitriona asimilacionista anula el intento individual de
    mantener herencia."
  - **Lo que no sobrevive**: en el caso completamente resuelto (Proposición 3/Corolario
    1), el destino queda decidido **únicamente por $\gamma$** — $\lambda'$ no aparece en
    Proposición 3 en absoluto, y la propia tabla de símbolos (paper.md:1369) ya declara
    que "$\lambda'$ no es un hecho espectral... ninguna identidad entre ambos se prueba
    aquí." Consecuencia concreta: **separación** (alto $\lambda'$, bajo compromiso) y
    **marginación** (bajo $\lambda'$, bajo compromiso) —dos celdas distintas de Berry—
    comparten el mismo $|\lambda|$, el mismo punto fijo, la misma estabilidad: son la
    **misma clase dinámica** en las ecuaciones del paper, no dos regímenes distintos.
    Además, el eje que sí sobrevive ($\gamma$) se resuelve en **seis** destinos
    (Definición 6), no cuatro — la rejilla de Berry es a la vez demasiado gruesa (no ve
    vacío/atractor-fijo/ciclo/complejidad-marginal/caos-acotado/escape) y de forma
    incorrecta.
  - **Veredicto**: útil como mapa organizador informal (rigidez-de-identidad ×
    compromiso-con-el-entorno), **no** como identidad estructural — no afirmar que las
    cuatro celdas de Berry son cuatro regímenes de las ecuaciones del paper; $\lambda'$
    no tiene consecuencia espectral demostrada.
- **Thomas-Kilmann (estilos de conflicto): ACEPTADO como analogía útil, mejor
  correspondencia de tipo que Berry.** Thomas y Kilmann (1974, *Thomas-Kilmann Conflict
  Mode Instrument*, Xicom) sitúa cinco modos sobre **dos ejes continuos**
  (asertividad × cooperatividad) — **estilo de respuesta hacia una sola contraparte**,
  el mismo tipo de objeto que una pendiente de reacción. Lectura aproximada sobre un solo
  eje: $a<0$≈competir (reacción contraria), $a=0$≈evitar (sin ajuste),
  $0<a<1$≈acomodar/comprometer (espejo parcial), $a=1$≈colaborar/recíproco,
  $a>1$≈escalada (fuera de la escala cooperativa de TKI). Sigue siendo una proyección de
  un instrumento 2D sobre una sola recta con signo — analogía útil, no identidad — pero
  es la familia correcta (estilo de respuesta interpersonal), a diferencia de Berry.

**Tabla de ejemplos, fuera de $a=1$ (sesión continuada) — dónde influencia e identidad se
separan, en ambas direcciones:**

| $a$ (lectura TKI) | $\gamma=0.5$: ¿estable? / ¿libre? | $\gamma=1.5$: ¿estable? / ¿libre? |
|---|---|---|
| $a=0$ (evitar) | sí / sí — **de acuerdo** | sí / **no** — **DESACUERDO** |
| $a=0.5$ (acomodar) | sí / sí — de acuerdo | sí / no — **DESACUERDO** |
| $a=1$ (colaborar/TFT) | sí / sí — de acuerdo | no / no — de acuerdo (ambos mal) |
| $a=2$ (escalar) | **no** (filo) / sí — **DESACUERDO** (contraejemplo ya conocido) | no / no — de acuerdo |
| $a=-1$ (competir/inverso) | sí / sí — de acuerdo | no / no — de acuerdo |

**Lectura**: en $a=1$ los dos veredictos **siempre** coinciden — es la identidad exacta.
Lejos de $a=1$ se separan en **las dos direcciones posibles**: (1) *libre pero
inestable* ($a=2,\gamma=0.5$: influís, pero escalar empuja al par al filo de
continuación) — generaliza el contraejemplo ya conocido; (2) *estable pero no libre*
($a$ chico, $\gamma>1$: el par se mantiene unido, pero no podés mover al entorno) —
un caso nuevo que la sesión anterior no había encontrado. Fuera de $|a|=1$, influencia y
preservación de identidad son veredictos genuinamente independientes; $a=1$ es el filo
exacto donde colapsan en un solo cruce.

**Nota de verificación**: no se pudo confirmar el ISBN exacto de la primera edición
(1984) de Axelrod ni un DOI para el instrumento TKI (1974, es un manual/folleto sin DOI)
— señalado, no oculto.

**Re-verificación independiente de las cinco citas principales (Claude Code, no delegada
a un agente, sesión continuada — pedido explícito del usuario: "verify instead of
guess").** Un agente de investigación anterior había marcado su propio DOI de
Nowak-Sigmund como "completado por patrón, no verificado" — se re-chequeó y coincidió,
pero eso significa que las otras cinco citas de este bloque **nunca se re-chequearon
independientemente**, sólo se aceptó el reporte del agente. Se corrigió: las cinco se
buscaron de nuevo por separado (`WebSearch`, no recordadas), cada una con su propia
consulta:
- Nyquist (1932): confirmado, *BSTJ* 11(1):126-147, doi:10.1002/j.1538-7305.1932.tb02344.x.
- MacFarlane y Postlethwaite (1977): confirmado, *International Journal of Control*
  25(1):81-127, doi:10.1080/00207177708922217.
- Berry (1997): confirmado, *Applied Psychology: An International Review* 46(1):5-34,
  doi:10.1111/j.1464-0597.1997.tb01087.x — **una fuente secundaria** (Scientific
  Research Publishing) da "5-61" en vez de "5-34"; la revista publica el artículo líder
  más comentarios bajo el mismo número, así que el rango exacto de **sólo el artículo de
  Berry** puede variar según la fuente citante. Mantener "5-34" (la más repetida) pero
  verificar contra la revista misma antes de imprimir si esto llega al paper.
- Axelrod y Hamilton (1981): confirmado, *Science* 211(4489):1390-1396,
  doi:10.1126/science.7466396.
- Black (1934): confirmado, *BSTJ* 13(1):1-18, doi:10.1002/j.1538-7305.1934.tb00652.x.

Las cinco coinciden con lo ya escrito arriba — ningún cambio de contenido, sólo la
disciplina de no aceptar "el agente dijo que lo verificó" como equivalente a verificarlo.

**Corrección relacionada, MAPA_CONCEPTUAL.md.** El nodo `filo` (línea ~45, edges
`γ → filo`, `λ' → filo`, `Λ → filo`) está marcado `⊢` con la nota "la misma frontera
crítica, descrita a tres escalas" — verificado que esto es **defendible sólo como
"mismo umbral abstracto + una identidad exacta en el caso lineal (Prop. 3(iv))"**, no
como derivación general. La nota debería decir explícitamente que la identidad exacta es
Prop. 3(iv)/Corolario 1, no una equivalencia genérica entre las tres escalas — el `⊢`
puede quedarse (Prop. 3(iv) sí está demostrada) pero la nota necesita la cita precisa.

**Riesgo de no tocarlo**: era Prioridad-fuera-de-alcance; ahora, dado que el resultado
matemático ya existe y sólo falta una frase + una cita, sube a **la misma categoría que
la Prioridad 1** — barato, alto valor, cero riesgo de inventar matemática nueva.

## Verificación externa de la Prioridad 0 (sesión continuada: outside voice + Coq + referencias)

**Coq, confirmado, no sólo prosa.** `coq/theories/Continuation.v` ya formaliza
Proposición 3(iv) y Corolario 1 completos —incluida la tabla con signo de $\gamma$—,
verificado vía `./coq/check.sh theories/Continuation.v`: 0 errores, 0 `Admitted`. El
núcleo matemático de la Prioridad 0 no es una lectura de la prosa del paper, es un
resultado ya mecánicamente verificado.

**Referencias, confirmadas.** Langton (1990, doi:10.1016/0167-2789(90)90064-V) y su
objeción (Mitchell, Hraber y Crutchfield, 1993, arXiv:adap-org/9303003) ya están
correctamente citadas y marcadas como controversia en el propio paper (líneas 1232, 1654,
1660-1663, 1811-1815; entradas de bibliografía 60 y 75) — no hace falta agregar nada ahí.

## Búsqueda de ideas descartadas: el marco de cuatro etapas (pedido del usuario, "algo de three stage")

**Encontrado**: `sources/regla-forma-el-puente-ca.md` contiene un marco de **cuatro
etapas** organizado en dos ejes (regla fija↔dinámica, sincronizada↔no): etapa 1 (Conway,
regla fija y compartida), etapa 2 (reglas fijas pero distintas, $\gamma$ en la interfaz),
etapa 3 (regla compartida que cambia en fase, reencuadra a Wolfram/Langton), etapa 4 (la
que sí llegó al paper, §4.5). Verificado con `grep`: "etapa 1", "etapa 2" y "etapa 3" dan
**cero** resultados en `paper.md` — sólo "etapa 4" existe.

**Revisión independiente y adversarial (Opus), pedida explícitamente antes de proponer
nada**: verificó el mapeo directamente contra el paper y lo **rechazó**, con razones
concretas:
1. **§3 ≠ etapa 2.** Definición 3 (paper.md:233-240) define $\gamma$ sin ningún objeto
   "regla" — vive en la capa de esfuerzo/persecución, no en la capa de reglas
   (paper.md:210 ya distingue esto explícitamente). El propio archivo fuente lo admite en
   su §4 (línea 150): "el acoplamiento $\gamma$ existe ya con una regla compartida" — es
   decir, por admisión propia, $\gamma$ es un fenómeno de **etapa 1**, no etapa 2. Mapear
   §3→etapa 2 es un error de categoría.
2. **§4.1 ≠ etapa 1 con precisión.** $Ep=\lambda p$ es un operador único con un
   autovector; etapa 1 es una afirmación de CA de **dos jugadores** con regla compartida.
   Superposición floja, no identidad — coherente con que la tabla de símbolos
   (paper.md:1369) ya se niega a identificar $\lambda'$ con el $\lambda$ de la Definición 5.
3. **Etapa 3 revive una controversia que el paper ya cercó correctamente.** Es
   exactamente el reencuadre de Langton — y el paper ya trata esa idea como objetada
   (arriba). Subirla al cuerpo principal sería revivir un fundamento débil, no agregar una
   contribución — riesgo de "caveat-sprawl" que la sesión de estilo (commit `27e515e`) ya
   combatió.

**Veredicto: dejar las etapas 1-3 sin mencionar en el paper fue la decisión editorial
correcta.** El marco 2×2 es un andamiaje útil para el brainstorming que generó §4.5, no
una narrativa que el paper deba adoptar. **Lo único rescatable**, si se quiere señalar la
progresión sin los mapeos falsos: una frase al inicio de §4.5 —"§3-§4.4 mantienen la regla
fija y preguntan si una forma persiste; §4.5 es el único movimiento donde la regla misma
cambia y no es compartida"— sin nombrar "etapa 1/2/3" en ningún lado. No agregado a la
Prioridad 1-4 dado que su propio peso no lo justifica como bloque independiente; queda
anotado aquí como hallazgo cerrado, no como candidata pendiente.

## Referencia cruzada

Prioridad 2 (Levenshtein/complejidad combinatoria/life2vec como obras internas de $S$) se
desarrolla por separado dado su tamaño — ver `sources/subjetividad-obras-internas.md`.
