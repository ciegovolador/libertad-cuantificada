src: síntesis + derivación (libertad negativa: Berlin/Carter/van Hees frente a $\gamma$, $C$, $R$, $H(w)$)
title: Libertad negativa y medición de la libertad de elección — qué conecta de verdad con $S=(V\cdot N)/C$
o/: `sources/freedom-choice-measurement-transcript.md` (transcripción Gemini ELI5, fuente primaria cruda); pedido del usuario 2026-08-01 ("¿hay conexión con la libertad negativa?"). Continúa `medicion-formal-libertad.md` y `demo-genero-dinamico-vs-estatico.md`.

# Libertad negativa y medición de la libertad de elección

**Estatus: no incorporado a `manuscript/paper.md`.** Este archivo (a) corrige tres
errores de la transcripción cruda, (b) verifica/actualiza las citas con DOI real,
(c) aporta cuatro identificaciones nuevas que las notas previas del proyecto **no**
cubren, y (d) da un veredicto de integración acotado. La conclusión corta está en §7.

**Advertencia de proceso.** El pedido original suponía territorio nuevo. No lo es:
`§6.2` del paper **ya cita a los cinco autores**, y el proyecto ya tiene dos notas
(`medicion-formal-libertad.md`, `demo-genero-dinamico-vs-estatico.md`) que cierran
el eje estático-vs-dinámico con una demostración por contraejemplo. Lo que sí falta
es exactamente lo que el usuario preguntó: **el ángulo de libertad negativa**, que
ninguna de las dos notas trata, y el **puente cardinalidad↔$R$/$H(w)$**, que ninguna
de las dos ni siquiera menciona.

---

## 1. Qué dice `paper.md §6.2` hoy (verificado contra el archivo vivo)

Línea 1301–1305 de `manuscript/paper.md`, último ítem de la lista de trabajo
relacionado, transcrito literal:

> *   **Medición formal de la libertad, tradición estática** — Pattanaik y Xu (1990); Carter
>     (1999); Sen (1985, 1992); Sugden (1993); van Hees (1998). Esa literatura rankea o mide
>     conjuntos de oportunidad/capacidades en un instante; $\mathcal{L}(v)=1-\gamma(v)$
>     (Definición 4) es la derivada local de una curva de reacción en un punto de operación
>     de un sistema dinámico acoplado — género distinto, no un refinamiento del mismo objeto.

Estado real, ítem por ítem:

| Aspecto | Estado |
|---|---|
| Las cinco citas existen en §6.2 | ✅ sí, verificado |
| Entradas verificadas en `bibliografia.md §22` | ✅ sí, las cinco (más cinco de otro hilo) |
| Argumento estático-vs-dinámico | ✅ enunciado en §6.2, **demostrado** en `demo-genero-dinamico-vs-estatico.md` (Prop. A y B) |
| Berlin | ❌ **ausente del paper entero** (`grep -ci berlin manuscript/paper.md` → 0) |
| La noción de libertad **negativa**, discutida | ❌ ausente del cuerpo. Única ocurrencia de "negative freedom" en todo el archivo: el **título** de la referencia 125 (van Hees, 1998, "On the analysis of negative freedom") en la lista de Referencias. Nunca se usa como concepto. |
| Conexión con $C$ (denominador de $S/C$) | ❌ ausente |
| Conexión con $R$ y $H(w)$ (cardinalidad / diversidad) | ❌ ausente, y tampoco está en ninguna nota de `sources/` |
| Conexión con $\mathfrak{E}\le\ln\vert\mathcal{A}\vert$ (Apéndice D) | ❌ ausente |

**Una imprecisión concreta de §6.2 que conviene corregir.** La frase "rankea o mide
conjuntos de oportunidad/capacidades" es falsa *para van Hees*. Van Hees (1998)
declara explícitamente que **no** rankea conjuntos de oportunidad: rankea
**situaciones de oportunidad**, pares $(F, X)$ con $F$ el conjunto factible y
$X\subseteq F$ el de oportunidad, precisamente porque —cita del resumen— *"a proper
understanding of (different conceptions of) negative freedom necessitates an
examination of the consequences of changes in the set of feasible alternatives"*. Es
la aproximación **más cercana a lo dinámico** de toda esa literatura, y §6.2 la
aplana. La corrección es barata y §4 de este archivo la aprovecha.

**Cobertura asimétrica en las notas previas.** `demo-genero-dinamico-vs-estatico.md`
formaliza Pattanaik–Xu (§1), Carter (§2) y Sen (§3), y de ahí deriva la "forma común"
$\Phi:\mathsf{Sets}\to(\text{orden o }\mathbb{R})$. **No trata a van Hees ni a
Sugden**, que sí están citados en §6.2 — el patrón exacto que la lección de
cobertura asimétrica (commit `a9f0db5`) manda detectar. Se cierra en §6 abajo.

---

## 2. Bibliografía verificada (sesión 2026-08-01)

Todo lo de abajo se verificó contra Crossref (`api.crossref.org`) o contra la
página del editor esta sesión. **Cinco entradas nuevas o corregidas** respecto de
`bibliografia.md §22`.

**Dónde se aplican.** Las diez entradas ya están **también** en la lista de
Referencias de `manuscript/paper.md` (ver la nota de proceso de `bibliografia.md §22`:
se insertaron ahí por error antes de pasar por el archivo intermedio). Luego las
correcciones de abajo hay que aplicarlas en **dos lugares**, y dos de ellas son
errores hoy visibles en el paper publicado:

- `paper.md` ref. 85 (línea 3476): Pattanaik & Xu, **sin DOI** y con el número
  citado como **56(3)** — debe ser 56(3-4) y lleva doi:10.1017/S0770451800043955.
- `paper.md` ref. 22 (línea 3413): Carter 1999, sin DOI — lleva
  doi:10.1093/0198294530.001.0001.

(La ref. 109, van Hees, sí tiene su DOI correcto en el paper.)

### Correcciones a entradas existentes

| Entrada | En `bibliografia.md §22` | Verificado ahora |
|---|---|---|
| Pattanaik & Xu 1990 | "(sin DOI confirmado)" | **doi:10.1017/S0770451800043955** ✅ y el número es **56(3-4)**, no 56(3) |
| Carter 1999 | sólo ISBN | ISBN ✅ + **doi:10.1093/0198294530.001.0001** |
| Sen 1992 | ISBN 0-19-828334-2 | ⚠ Crossref registra ISBN 0198289286 / 9780198289289 y doi:10.1093/0198289286.001.0001 con fecha 1995 — **son dos ediciones distintas** (Clarendon 1992 vs. reedición OUP). Citar como "(1992)" es correcto; el ISBN de `bibliografia.md` corresponde a la de 1992 y **no** debe reemplazarse por el de Crossref sin decidir qué edición se cita. |
| van Hees 1998 | doi:10.1023/A:1004938512267 | ✅ confirmado. *Theory and Decision* **45**(2), 175–197, oct. 1998 |
| Sugden 1993 | "(sin DOI confirmado; JSTOR 2728383)" | Sigue sin DOI. RePEc `aea:jeclit:v:31:y:1993:i:4:p:1947-62` confirma vol. 31(4), 1947–1962, dic. 1993. El *stable id* de JSTOR **no pudo verificarse** (403 en jstor.org) — dejarlo marcado como no verificado. |

### Entradas nuevas

**`[bg]` Sugden 1998 — The Metric of Opportunity**
- Sugden, R. (1998). The metric of opportunity. *Economics and Philosophy*, 14(2), 307–337.
- id: doi:10.1017/S0266267100003874
- ⚠ *nota de metadatos:* Crossref registra el apellido como "Sudgen" (errata del editor); el autor real es Robert Sugden. No propagar la errata.
- aporta: **este** es el trabajo de Sugden sobre diversidad/valor de las opciones contra la regla de cardinalidad — no el de 1993 (ver §2.3).

**`[bg]` van Hees 2004 — Freedom of choice and diversity of options**
- van Hees, M. (2004). Freedom of choice and diversity of options: some difficulties. *Social Choice and Welfare*, 22(1), 253–266.
- id: doi:10.1007/s00355-003-0285-z
- aporta: el trabajo de van Hees sobre diversidad. El subtítulo importa: **"some difficulties"** — van Hees argumenta *contra* la facilidad de las medidas sensibles a diversidad, no a favor.

**`[bg]` Berlin 1958/2002 — Two Concepts of Liberty**
- Berlin, I. (1958). *Two Concepts of Liberty: An Inaugural Lecture delivered before the University of Oxford on 31 October 1958*. Oxford: Clarendon Press. (Folleto, 57 pp.; OCLC 977132.)
- Reimpresión canónica citable: Berlin, I. (2002). *Liberty*, ed. H. Hardy, Oxford: Oxford University Press, pp. 166–217. ISBN 9780199249893 · doi:10.1093/019924989X.001.0001 (verificado en Crossref, publicado 2002-03-07).
- aporta: el origen de la distinción **libertad negativa** (ausencia de interferencia ajena) vs. **positiva** (autodominio) dentro de la cual trabajan Carter y van Hees. **No citado en ninguna parte del proyecto.** Si el paper va a decir "libertad negativa", esta es la cita de origen; citar el folleto de 1958 por la fecha y la reimpresión de 2002 por la paginación.

### 2.3 Tres errores de la transcripción cruda — no propagar

`sources/freedom-choice-measurement-transcript.md` es un resumen ELI5 de Gemini y
contiene tres distorsiones verificadas. Se documentan aquí porque el archivo crudo
**no se toca** (registro de procedencia) y porque cualquiera que lo lea después
repetiría los errores:

1. **"Sugden (1993) … le respondió a Pattanaik y Xu … la variedad importa" — falso.**
   Sugden 1993 (*JEL* 31(4)) es una **reseña de *Inequality Reexamined* de Sen**: su
   blanco es el enfoque de capacidades y su falta de procedimiento operacional para
   la comparación interpersonal, no la regla de cardinalidad. El trabajo de Sugden
   sobre diversidad es **1998**, *The Metric of Opportunity*. `bibliografia.md §22`
   ya describe correctamente a Sugden 1993; la transcripción, no.
2. **"van Hees (1998) … la calidad y variedad importan" — falso.** Van Hees 1998 es
   sobre **libertad negativa** y rankea pares $(F,X)$; su trabajo sobre diversidad es
   **2004**, y allí levanta *dificultades* para ese programa, no lo defiende.
3. **"Carter … se enfoca en cuántas puertas cerradas o reglas hay en tu camino" —
   invertido.** La medida de Carter cuenta **acciones disponibles** (el valor
   *no-específico* de la libertad), normalizadas contra disponibles-más-impedidas;
   los obstáculos entran como *complemento*, no como el objeto contado. Esta
   distinción es la que hace funcionar §3 abajo, así que el error no es cosmético.

**Consecuencia práctica:** la agrupación "Sugden (1993); van Hees (1998)" como
*el par que defiende la diversidad* es incorrecta. Si el paper alguna vez quiere
apoyarse en el eje diversidad, las citas correctas son **Sugden (1998)** y
**van Hees (2004)**.

---

## 3. Libertad negativa: $\gamma$ sí, $C$ no

Esta es la respuesta directa a la pregunta del usuario.

### 3.1 El encaje con Berlin es real, y es del lado de $\mathcal{L}=1-\gamma$

La libertad negativa de Berlin es **ausencia de interferencia por parte de otros
agentes** — no ausencia de incapacidad natural. Esa cláusula de agencia es la que
Carter hereda y defiende. Ahora bien: el §2.2 del paper define el entorno como un
**segundo jugador** con la misma forma de la Definición 1, con sus propias valencias,
que *reorganiza su respuesta según cómo se mueve la persona*. Y $\gamma(v)=u'(v)$
mide exactamente **cuánto del esfuerzo propio cancela ese otro jugador**.

Es decir: $\gamma$ no es una constricción cualquiera, es **interferencia atribuible a
otro agente** — el requisito exacto que Berlin y Carter le exigen a una medida de
libertad negativa. Ese encaje es más fino que el "género distinto" genérico de §6.2,
y es verificable en el texto del propio paper, no una analogía.

Hay incluso un paralelo de *forma*: la medida de Carter es una **fracción
superviviente**, $\text{disponible}/(\text{disponible}+\text{impedido})\in[0,1]$; y
$\mathcal{L}=1-\gamma$ es la **fracción de cada unidad marginal de esfuerzo que
sobrevive** a la respuesta del entorno. Misma forma —lo que queda sobre lo
intentado—, distinto argumento: Carter integra sobre un conjunto de acciones,
$\mathcal{L}$ deriva un germen. Enunciado en una línea:

> $\mathcal{L}=1-\gamma$ es el **análogo diferencial e intensivo** de la razón
> global y extensiva de Carter. Carter mide qué fracción del repertorio de acciones
> queda sin impedir; $\mathcal{L}$ mide qué fracción del **esfuerzo marginal en el
> punto de operación $v$** queda sin cancelar.

### 3.2 Dónde NO vale: $\gamma$ no es monótono en obstáculos

La afinidad de forma no es identidad, y el paper **ya tiene escrita la refutación**,
sin saber que lo era. §3.2, líneas 311–313:

> **La barrera es dinámica**: $\gamma>1$ no está en el espacio vital —no hay región
> bloqueada— sino en el acoplamiento; el campo cancela el esfuerzo sin ningún muro.

Esa frase es, literalmente, una tesis sobre libertad negativa: **hay cautividad que
ninguna medida de tipo Carter puede ver**. Formalizada:

> **Observación (independencia de ejes).** Sean dos campos con el mismo conjunto de
> regiones $\{e_i\}_{i=1}^R$, ninguna bloqueada ($w_i>0$ para todo $i$ en ambos), y
> por tanto **idéntica cardinalidad de Pattanaik–Xu e idéntica medida de Carter**
> (mismo conjunto de acciones disponibles, mismo conjunto de impedidas: vacío). Las
> instancias 1 y 2 de la Proposición A de `demo-genero-dinamico-vs-estatico.md` dan
> $\gamma_1=\tfrac12$ (libre) y $\gamma_2=2$ (cautivo). Luego **ninguna medida de
> libertad negativa del tipo Carter separa esos dos campos, y $\mathcal{L}$ sí.**

Y la recíproca, que es la parte honesta y ya está reconocida en la nota previa
(*"un preso con $\gamma<1$ frente a una meta trivial tendría alta libertad-de-meta y
un conjunto de oportunidad miserable"*): un campo con $R=1$ —una sola región, cero
opciones, medida de Carter mínima— puede tener $\gamma<0$ y por tanto
$\mathcal{L}>1$, libertad-de-meta máxima. Los dos ejes son **lógicamente
independientes en las cuatro combinaciones**, no uno refinamiento del otro:

|  | Carter alto (pocas barreras) | Carter bajo (muchas barreras) |
|---|---|---|
| $\gamma<1$ | libre en ambos sentidos | preso con meta trivial alcanzable |
| $\gamma>1$ | **cinta de correr sin muros** — el caso que sólo $\mathcal{L}$ ve | cautivo en ambos sentidos |

La celda inferior-izquierda es la aportación conceptual real del paper a la
tradición de libertad negativa, y hoy no está reclamada como tal.

### 3.3 $C$ **no** es el obstáculo de Carter — y es importante decirlo

Tentación evidente: "$S/C$, luego más $C$ es menos libertad, luego $C$ son los
obstáculos". **Es falso**, por tres razones distintas, y conviene bloquearla
explícitamente porque el eslogan la invita.

1. **$C$ como conjunto $\{C_i\}=\{W_k e_i\}$ es el *menú*, no el muro.** Las
   condiciones son las claves que el entorno ofrece a la atención. Eso es el
   **conjunto de oportunidad** de Pattanaik–Xu (o el $F$ factible de van Hees),
   no el conjunto de impedimentos.
2. **La barrera vive en $w_i$, no en $C$.** §2.1 lo dice textual: *"Una barrera es
   una región con $w_i\to0$"*. Es decir, el impedimento es **graduado** (un peso que
   tiende a cero), no binario (un elemento excluido del conjunto). Esa es una
   diferencia sustantiva con Carter, para quien una acción está impedida o no lo
   está. La versión atencional es una libertad negativa **continua**.
3. **$C$ como escalar $Z(C)=\sum_j e^{\alpha_j/T}$ es una función de partición, y se
   cancela.** Como $b=\sum_i w_i V_i$ con $\sum_i w_i=1$, la conducta es una
   **combinación convexa** de los $V_i$: $Z$ normaliza y desaparece. Sumar una
   constante a todas las valencias deja $b$ **exactamente igual**. Un obstáculo que
   no cambia nada no es un obstáculo. $Z$ es un término de **escala/competencia**,
   no de obstrucción.

   *(Esto no contradice al paper: la Definición 2 ya declara que el eslogan "no
   introduce objetos nuevos" y §2.1 ya advierte que la partición ingenua $(V\cdot
   Q)/K$ es dimensionalmente incoherente. Lo que se agrega acá es que ese cuidado
   **también bloquea la lectura de $C$ como obstáculo**, que es la lectura que un
   lector venido de Carter haría por defecto.)*

**Resumen de §3.** El vínculo con la libertad negativa es con $\gamma$, no con $C$.
$\gamma$ es interferencia-de-otro-agente (Berlin ✅), es una fracción superviviente
(forma de Carter ✅), pero es una **tasa marginal** y no un conteo, y detecta
cautividad sin barreras que una medida de Carter puntúa como libertad plena. $C$
juega el papel del **conjunto de oportunidad**, no el del obstáculo.

---

## 4. Cardinalidad y diversidad: $R$, $H(w)$, y el peso de una opción añadida

Nada de esta sección existe en `sources/` ni en el paper. Es la parte con más
contenido matemático nuevo.

### 4.1 $R$ es la cardinalidad de Pattanaik–Xu, y el campo viola sus axiomas

En la Definición 1 el "menú" es $\{e_i\}_{i=1}^R$, así que $R=|X|$. La regla de
Pattanaik–Xu diría: más $R$, más libertad. El campo atencional **no** obedece:

- **(INS) falla.** El axioma dice que todos los unitarios son indiferentes,
  $\{x\}\sim\{y\}$: sin elección no hay libertad, sea cual sea el contenido. En el
  campo, $R=1$ da $w_1=1$ y $b=V_1$. Dos campos unitarios distintos, $\{e\}$ y
  $\{e'\}$, producen conductas $V\neq V'$, trayectorias distintas, y en general
  $\gamma$ y $\rho(J)$ distintos. **El contenido de la única opción decide la
  libertad**, que es exactamente lo que INS prohíbe.
- **(SM) falla.** Estricta monotonía: $\{x,y\}\succ\{x\}$, añadir una alternativa
  genuina aumenta *estrictamente* la libertad. En el campo, añadir la región
  $e_{R+1}$ da, exactamente,
  $$b' \;=\; (1-\varepsilon)\,b \;+\; \varepsilon\,V_{R+1},
  \qquad \varepsilon \;=\; \frac{e^{\alpha_{R+1}/T}}{Z+e^{\alpha_{R+1}/T}},$$
  de donde
  $$\lVert b'-b\rVert \;=\; \varepsilon\,\lVert V_{R+1}-b\rVert .$$
  Si $\alpha_{R+1}\to-\infty$ entonces $\varepsilon\to0$ y $b'\to b$: la opción
  añadida existe, es genuina, y **no cambia nada**. La monotonía estricta falla en
  el límite; más aún, el efecto es *continuo* en la valencia de la opción nueva, no
  un salto de $+1$.
- **(IND)** no es siquiera bien-tipada acá, porque el campo no produce un *ranking
  de conjuntos*. El eco estructural más cercano es otro: el *softmax* satisface
  **IIA de Luce** —el cociente $w_i/w_j=e^{(\alpha_i-\alpha_j)/T}$ no depende de
  ninguna otra región—. Pero ni $\mathcal{L}$ ni $\rho(J)$ son funcionales de esos
  cocientes (son funcionales de $b$, que sí cambia con $\varepsilon$), así que la
  independencia de Luce **no se transmite** a las dos libertades. Registrado como
  observación, no como violación demostrada.

**Lo que la fórmula de arriba dice, en una línea, y es la respuesta a
Sugden/van Hees:**

> Pattanaik–Xu asignan a toda opción añadida el valor $+1$. El campo atencional le
> asigna $\varepsilon\,\lVert V_{R+1}-b\rVert$: **su propio peso de atención por su
> distancia a la conducta actual.**

Ese producto se anula en los dos casos exactos que la crítica de diversidad quiere
descartar:

- $\varepsilon\to0$ — la opción está disponible *nominalmente* pero no es atendible.
  Es el "helado que no podés pagar" de Sen y la disponibilidad meramente formal.
- $V_{R+1}=b$ — la opción no aporta dirección nueva. Es la "vainilla clara junto a
  la vainilla oscura" de la crítica de diversidad.

El campo, entonces, **ya implementa la corrección que Sugden (1998) y van Hees
(2004) piden**, sin axiomas adicionales: la métrica de diversidad inducida es
$\lVert V_{R+1}-b\rVert$, distancia al comportamiento vigente, y el ponderador es la
valencia. Esto es un resultado, no una analogía: sale de la Definición 1 por álgebra
de dos líneas.

*Salvedad honesta:* lo anterior es exacto **al nivel de $b$**. Que un cambio
$\lVert b'-b\rVert$ induzca un cambio determinado en $\mathcal{L}=1-\gamma$ o en
$\rho(J)$ **no está derivado** — cambiar $b$ cambia la trayectoria y por tanto puede
cambiar el punto de operación y el Jacobiano, pero no por una fórmula que yo tenga.
No reclamar más que el nivel de conducta.

### 4.2 La regla de cardinalidad es el límite de temperatura infinita

$H(w)=-\sum_i w_i\ln w_i$ está definida en el Apéndice C. Su exponencial
$e^{H(w)}$ es la **perplejidad**: el número *efectivo* de regiones atendidas.
Entonces, trivialmente pero de forma diciente:

$$T\to\infty \;\Longrightarrow\; \alpha_i/T\to0 \;\Longrightarrow\; w_i=\tfrac1R
\;\Longrightarrow\; H(w)=\ln R \;\Longrightarrow\; e^{H(w)}=R=|X|.$$

> **La regla de cardinalidad de Pattanaik–Xu es el límite de temperatura infinita
> del conteo efectivo de opciones del campo.** A $T$ finita, $e^{H(w)}<R$: contar
> opciones sobreestima la libertad, en la medida exacta en que la atención está
> concentrada.

Es el mismo tipo de resultado que la Proposición 9 del paper (el AC clásico es
atención a temperatura **cero**), pero en el otro extremo del eje de temperatura.
Esa simetría —Pattanaik–Xu en $T\to\infty$, Wolfram en $T\to0$— es limpia y no está
dicha en ninguna parte. *Salvedad:* el límite $T\to\infty$ es degenerado
dinámicamente ($b\to$ media de los $V_i$, ninguna selección); el enunciado es sobre
el **conteo**, no una afirmación de que el régimen sea interesante.

### 4.3 La corrección por duplicados ya está en el paper (Observación 10)

La objeción de diversidad en su forma más nítida —dos opciones idénticas no deben
contarse dos veces— tiene su respuesta ya escrita en la Observación 10 (Apéndice
L.3, líneas 3160–3180):

> $I(\text{acción};p_{t+1})=H(w)$ cuando los $V_i$ son distintos […]; si hay valores
> repetidos, $I(\text{acción};p_{t+1})<H(w)$ en general […]; y el techo de un paso
> es $\max_p I=\ln\#\{V_i\text{ distintos}\}$.

O sea: $H(w)$ es la cardinalidad efectiva **sensible sólo a la concentración**, y
$I(\text{acción};p_{t+1})$ es la cardinalidad efectiva **sensible además a la
duplicación**. La segunda es literalmente la medida corregida por diversidad que la
crítica a Pattanaik–Xu reclama, y el techo $\ln\#\{V_i \text{ distintos}\}$ es el
conteo de opciones *genuinamente distintas*. La Observación 10 lo demuestra por
desigualdad de procesamiento de datos, sin citar a nadie de esta literatura.

*Salvedad importante:* la Observación 10 se apoya en una **lectura adicional
declarada** ($w$ como política de muestreo, no como promedio determinista), y el
propio paper la marca como *"lectura adicional propuesta, no una consecuencia de las
Definiciones 1–4"*. Cualquier cita a Sugden/van Hees ahí hereda esa condicionalidad
y debe decirlo.

---

## 5. Sen: el hueco es más chico de lo que la nota previa suponía, y está en otro lado

`medicion-formal-libertad.md` dejó abierto (punto 3 de su lista de faltantes) si Sen
conecta con $V\cdot N$. Respuesta:

### 5.1 El conjunto de capacidad tiene un análogo exacto a un paso

Como $b=\sum_i w_iV_i$ con $w$ en el símplex (interior, a $T$ finita) y
$p_{t+1}=p_t+\eta b$, el conjunto de estados alcanzables en un paso es

$$Q_1(p_t) \;=\; p_t \;+\; \eta\cdot\operatorname{conv}\{V_1,\dots,V_R\}$$

(la clausura; el interior relativo se alcanza a $T$ finita, los vértices en
$T\to0^+$). **Esa envolvente convexa del repertorio de valores es el conjunto de
capacidad de Sen**, en el único sentido en que el marco puede tenerlo: el conjunto
de "funcionamientos" —estados— que la persona puede efectivamente alcanzar.

Y el ejemplo canónico de Sen se traduce sin residuo: dos personas que no comen
helado, misma conducta observada $b$, pero una tiene $V_{\text{helado}}$ en su
repertorio y le asigna peso bajo (dieta: elección), y la otra no lo tiene en el
repertorio (pobreza: el vértice no está en $\operatorname{conv}\{V_i\}$). El campo
**sí** las distingue, y las distingue de dos maneras: distinta $Q_1$, y distinta
respuesta bajo el sondeo de dos niveles de la Proposición 1. La intuición de Sen
está soportada por el formalismo.

**Lo que falta en el paper:** $Q_1$ no está definido en ninguna parte. §2.1 dice
*"la atención se redistribuye sobre un repertorio de valores **fijo**"* — ese
repertorio fijo **es** el conjunto de capacidad, y el paper nunca lo nombra ni toma
su envolvente. Es una identificación de una línea que hoy no está.

### 5.2 El análogo dinámico ya existe y se llama $\mathfrak{E}$

Más fuerte todavía. El Apéndice D define el empoderamiento
$\mathfrak{E}=\max_{p(\text{acción})}I(\text{acción}_{1:k};\text{estado}_{t+k})$ con
la cota $\mathfrak{E}\le\ln|\mathcal{A}|$, donde $\mathcal{A}$ es —cita textual— el
*"alfabeto combinatorio de estados alcanzables"*.

Eso es, simultáneamente:
- $|\mathcal{A}|$ = **conjunto de capacidad de Sen a $k$ pasos** (funcionamientos
  alcanzables), no a uno;
- $\ln|\mathcal{A}|$ = **la regla de cardinalidad de Pattanaik–Xu aplicada a ese
  conjunto**, en escala logarítmica;
- $\mathfrak{E}$ = cuánto de esa cardinalidad la persona **puede efectivamente
  ejercer** — que es precisamente la distinción de Sen entre la opción nominalmente
  disponible y la capacidad real de aprovecharla.

Es decir: **$\mathfrak{E}\le\ln|\mathcal{A}|$ es la desigualdad Sen-contra-Pattanaik–Xu,
escrita en teoría de la información y ya presente en el paper**, sin ninguna de las
dos citas. La brecha $\ln|\mathcal{A}|-\mathfrak{E}$ es exactamente "opciones que
existen pero no podés ejercer".

*Salvedad:* el Apéndice D marca $\mathfrak{E}$ como *"propuesta de lectura, no un
resultado"*, y dice explícitamente que no se prueba que coincida con $1-\gamma$ ni
con $|\lambda|$. La identificación con Sen hereda ese estatus: es un puente entre
una propuesta del paper y una idea de Sen, no un teorema.

### 5.3 El hueco real con Sen: los factores de conversión no tienen dónde vivir

Acá sí hay una brecha estructural que conviene nombrar en vez de forzar. El núcleo
de Sen no es sólo "conjunto de funcionamientos": es que **el mismo bien se convierte
en funcionamientos distintos según la persona** (la bicicleta es inútil para quien
no puede pedalear). El factor de conversión es **personal**.

En la Definición 1, el mapa de conversión entorno→valor es $W_v$, y $W_v$ es una
matriz **del entorno**, no de la persona: sólo $W_q$ (qué busca) es de la persona.
Peor: la Observación 3 establece que el flujo de reglas **nunca toca $W_v$** — el
repertorio es fijo y ajeno. Luego:

> **La heterogeneidad de factores de conversión de Sen no tiene representación en el
> formalismo actual.** Dos personas frente al mismo entorno comparten $\{V_i\}$ y se
> diferencian sólo por $N=W_qp$, es decir por *qué necesitan*, no por *en qué se les
> convierte lo que hay*. Sen exige lo segundo.

Esto es un hueco genuino, no un defecto: el marco es de dos jugadores simétricos, no
de poblaciones heterogéneas frente a un entorno común. Pero es lo que hay que
escribir si alguien pregunta "¿y Sen?" — y es más informativo que la afirmación
vaga de que "$N$ podría tener eco en capacidad".

---

## 6. Estático vs. dinámico: el desajuste sigue siendo el mayor, con un matiz nuevo

Esto ya está resuelto en `demo-genero-dinamico-vs-estatico.md` (Proposiciones A y B,
contraejemplos verificables a mano). No lo repito. Dos agregados:

**(a) van Hees es el caso más cercano, y la Proposición A lo cubre igual.** Van Hees
(1998) rankea pares $(F,X)$ *motivado por las consecuencias de cambios en $F$* —
el intento más serio de la literatura por salir del instante. Aun así no llega a una
derivada: sigue siendo un preorden axiomático sobre pares de conjuntos, evaluados a
la vez. Y el contraejemplo de la Proposición A **sobrevive sin modificación**: en las
instancias 1 y 2, el conjunto de esfuerzos factibles es $[0,1]$ en ambas y el
conjunto de tasas de cierre alcanzables es $[0,\tfrac12]$ en ambas, de modo que
*el par* $(F,X)$ es idéntico y $\mathcal{L}$ vale $\tfrac12$ vs. $-1$. Luego:

> **Corolario (extensión de la Proposición A a van Hees).** Ningún funcional
> $\Phi(F,X)$ sobre situaciones de oportunidad coincide con $\mathcal{L}(v)$ en
> todas las instancias de la Definición 3. El paso de conjuntos a *pares* de
> conjuntos no alcanza; lo que hace falta es el jet de primer orden.

Con esto queda cerrada la cobertura asimétrica señalada en §1: van Hees ya está
tratado. **Sugden sigue sin tratar formalmente**, y correctamente — su crítica
(tanto la de 1993 a Sen como la de 1998 a la cardinalidad) es *interna al género*:
discute cómo evaluar el conjunto, no si el objeto es un conjunto. Eso hay que
decirlo una vez, no demostrarlo.

**(b) Búsqueda ligera sobre el caso dinámico.** Existe literatura dinámica en
elección social —elección colectiva intertemporal y consistencia dinámica; elección
social dinámica con preferencias que evolucionan; medidas de libertad sobre
conjuntos de oportunidad restringidos por presupuesto **y tiempo**—, pero: (i)
ninguna de ellas mide libertad como una derivada de una curva de respuesta en un
punto de operación; (ii) las que indexan por tiempo lo hacen para exigir
*consistencia* del ranking a lo largo del tiempo, no para convertir la medida en un
objeto local del tangente. **No encontré contraejemplo al reclamo de género
distinto.** El reclamo de §6.2 se sostiene; con el matiz (a), se sostiene mejor
enunciado.

**Además**: nada en esa literatura tiene análogo del **Teorema 1** (juego lento de
reglas, estabilidad local de la etapa 4). No es que midan la persistencia de otra
manera: no tienen el objeto. Ese sigue siendo el desajuste mayor.

---

## 7. Veredicto de integración

**Sí, hay algo que integrar, pero es acotado — cuatro inserciones, ninguna
estructural.** El paper no necesita una sección nueva y el eje estático-vs-dinámico
ya está bien servido por §6.2 + las dos notas previas. Lo que falta es el ángulo de
libertad negativa y el puente de cardinalidad, y ambos caben en el texto existente.

Por prioridad decreciente:

1. **§3.2, junto a "la barrera es dinámica" (líneas 311–313) — 1 a 2 frases + 2
   citas nuevas.** Máximo valor por palabra. Esa frase ya *es* una tesis sobre
   libertad negativa; sólo hay que decir que lo es: que $\gamma>1$ sin ninguna
   región bloqueada es **cautividad invisible para toda medida de libertad negativa
   basada en obstáculos** (Berlin, 1958/2002; Carter, 1999), y que $\gamma$ califica
   como interferencia-de-otro-agente en el sentido de Berlin porque el entorno es un
   segundo jugador (§2.2). Es la celda inferior-izquierda de la tabla de §3.2 de
   este archivo, y es la contribución conceptual del paper a esa tradición.
   Requiere: entrada de Berlin en `bibliografia.md` y en Referencias.

2. **§6.2, reescritura del ítem existente — mismo largo, más preciso.** Tres arreglos
   en el mismo bullet: (i) "conjuntos de oportunidad/capacidades" es inexacto para
   van Hees, que rankea **situaciones** $(F,X)$ — decir "conjuntos o pares de
   conjuntos"; (ii) añadir a Berlin como origen de la distinción negativa/positiva
   dentro de la cual trabajan Carter y van Hees; (iii) **corregir la implicatura
   sobre Sugden 1993**, que hoy se lee agrupado con la crítica de diversidad cuando
   es una reseña de Sen — o citar además a Sugden (1998) si se quiere el eje
   diversidad.

3. **Apéndice C, donde vive $H(w)$ — 2 a 3 frases.** El resultado de temperatura
   infinita ($e^{H(w)}\to R$, §4.2 acá) y la fórmula del peso de una opción añadida
   ($\varepsilon\lVert V_{R+1}-b\rVert$, §4.1 acá). Esto convierte la relación con
   Pattanaik–Xu de "género distinto" en **"caso límite recuperado"**, que es una
   afirmación más fuerte y más amable, y la deja emparejada con la Proposición 9
   ($T\to0$ da AC clásico). Es el ítem con más contenido matemático nuevo y el que
   más se parece a un resultado.

4. **Apéndice D, junto a $\mathfrak{E}\le\ln|\mathcal{A}|$ — 1 frase.** Nombrar que
   esa desigualdad *es* la distinción de Sen entre opción nominal y capacidad real,
   con $\ln|\mathcal{A}|$ en el papel de la regla de cardinalidad. Hereda el estatus
   de "propuesta de lectura" del propio Apéndice D y debe decirlo.

**Qué NO integrar:**

- **No** hacer una sección "§3.x — relación con la literatura de elección social",
  como contemplaba `medicion-formal-libertad.md` punto 1. El material no lo justifica
  y rompería el criterio del cuerpo (§6.3: el cuerpo lleva sólo lo que el Teorema 1
  necesita).
- **No** incorporar la Proposición A/B ni el corolario de van Hees al paper. Son
  posicionamiento defensivo contra un revisor; su lugar es `sources/`, listo por si
  un referí lo pide.
- **No** reclamar que $C$ sea el obstáculo de Carter (§3.3). Si se toca el tema,
  decir explícitamente que $C$ hace de conjunto de oportunidad y que la barrera vive
  en $w_i\to0$.
- **No** proponer $1-|\lambda|$ como "libertad positiva" de Berlin. La tentación es
  fuerte —continuación = seguir siendo uno mismo = autodominio— pero **rompe
  estructuralmente**: la libertad positiva de Berlin es una cantidad de "más es
  mejor", y §4.4 establece que $|\lambda|$ es un **filo** con muerte a ambos lados,
  máxima en $|\lambda|=1$ y no monótona. Un mapeo así se caería en la primera
  lectura atenta. Dejarlo como está, o mencionarlo sólo para descartarlo.
- **No** propagar las tres distorsiones de la transcripción cruda (§2.3). En
  particular, no citar a "Sugden (1993); van Hees (1998)" como el par de la
  diversidad.

**Trabajo previo requerido antes de tocar el cuerpo de `paper.md`:** añadir a
`bibliografia.md` las tres entradas nuevas (Berlin 1958/2002; Sugden 1998; van Hees
2004), aplicar las correcciones de §2 a las cinco existentes, y resolver la
ambigüedad de edición de Sen 1992. La integración misma va por
`.claude/skills/source-integration/SKILL.md`, en pase aparte.

**Arreglo independiente, hacer aunque se rechace todo lo demás:** las dos erratas de
la lista de Referencias de `manuscript/paper.md` señaladas en §2 —ref. 85 con número
de fascículo equivocado (56(3) → 56(3-4)) y sin DOI, ref. 22 sin DOI— son errores de
cita presentes hoy en el paper, independientes de si se integra algo de este archivo.

---

**Estado: síntesis + derivación, no incorporado a `manuscript/paper.md`. Verificado
esta sesión: 7 identificadores contra Crossref/editor (Pattanaik–Xu DOI nuevo,
van Hees 1998 confirmado, Carter DOI nuevo, Sen 1992 con ambigüedad de edición
señalada, Sugden 1998 nuevo, van Hees 2004 nuevo, Berlin 2002 nuevo); 1 no
verificable (JSTOR de Sugden 1993, 403). Resultados matemáticos nuevos:
$e^{H(w)}\to R$ en $T\to\infty$ (§4.2, elemental ⊢); $b'=(1-\varepsilon)b+\varepsilon
V_{R+1}$ y el fallo de INS/SM (§4.1, elemental ⊢); $Q_1=p_t+\eta\operatorname{conv}
\{V_i\}$ (§5.1, elemental ⊢); corolario de extensión de la Proposición A a pares
$(F,X)$ (§6a, hereda la demostración de `demo-genero-dinamico-vs-estatico.md`).
Identificaciones interpretativas, no demostradas: $\mathfrak{E}\le\ln|\mathcal{A}|$
como desigualdad de Sen (§5.2, hereda el estatus de propuesta del Apéndice D);
$\mathcal{L}$ como análogo diferencial de la razón de Carter (§3.1).**

---

## 8. Integración aplicada (2026-08-01, vía `.claude/skills/source-integration`)

Las cuatro inserciones de §7 se aplicaron a `manuscript/paper.md`, en el orden de
prioridad ahí listado, todas como **add/integrate** (ningún texto existente resultó
falso salvo la imprecisión de §6.2 ya señalada, que se corrigió en el lugar):

1. **§3.2** (tras "la barrera es dinámica") — 2 frases: Berlin/Carter como medida de
   libertad negativa que no ve $\gamma>1$ sin barreras; $\gamma$ como
   interferencia-de-otro-agente en sentido Berlin.
2. **§6.2** — bullet reescrito: Berlin como origen negativa/positiva, van Hees corregido
   a "conjuntos o pares $(F,X)$", Sugden/van Hees desdoblados en sus dos trabajos reales
   (1993 reseña / 1998 diversidad; 1998 libertad negativa / 2004 diversidad) para no
   propagar la agrupación errónea de la transcripción cruda (§2.3 arriba).
3. **Apéndice C** — 2 frases nuevas: $e^{H(w)}\to R$ en $T\to\infty$ como límite de la
   regla de Pattanaik-Xu (simetría con Proposición 9 en $T\to0$); la fórmula
   $\varepsilon\|V_{R+1}-b\|$ del peso de una opción añadida, citando Sen/Sugden 1998/van
   Hees 2004.
4. **Apéndice D** — 1 frase: $\mathfrak{E}\le\ln|\mathcal{A}|$ como la desigualdad
   Sen-contra-Pattanaik-Xu, con el mismo estatus de "propuesta de lectura" que el
   párrafo ya tenía.

**Bibliografía.** `sources/bibliografia.md` §22: DOIs añadidos a Carter 1999 y Pattanaik
& Xu 1990 (más la corrección de fascículo 56(3)→56(3-4)); tres entradas nuevas (Berlin
1958/2002, Sugden 1998, van Hees 2004). `manuscript/paper.md`: mismas dos correcciones
de DOI aplicadas a las refs. 22 y 85 (independiente del resto); lista de Referencias
renumerada de 122 a 125 entradas para insertar las tres nuevas en su lugar alfabético —
verificado primero que ningún punto del cuerpo cita esta lista por número (sólo autor-año
in-body), así que la renumeración no tenía riesgo de cross-reference.

**Verificado tras aplicar:** `awk` de megaparágrafos (vacío), balance de paréntesis (sin
cambio respecto de la línea base +1 preexistente), detector de STYLE_GUIDE §VIII (vacío),
las cuatro citas nuevas resuelven en la lista de Referencias.

**No aplicado, por diseño (ver "Qué NO integrar" en §7):** sección nueva de
posicionamiento contra la literatura, la Proposición A/B ni el corolario de van Hees al
cuerpo, la lectura de $C$ como obstáculo de Carter, o $1-|\lambda|$ como libertad
positiva de Berlin.
