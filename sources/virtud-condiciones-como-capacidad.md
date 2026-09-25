src: derivación propia + auditoría de alcance sobre `manuscript/paper.md`
title: $V_i$ como $C_i$ ejercida — "virtud" en lugar de "valor", saciedad, y qué cuesta atar $W_v$
o/: Claude Code (sesión 2026-08-01), rama `experiment/virtud-satiation-conditions-as-capabilities`

# $V_i$ = $C_i$ ejercida: formalización, cruce con capacidades, alcance del renombre

**Estatus: escrutinio de una propuesta del autor. Nada aplicado a `manuscript/paper.md`.**
Marcas de estatus, explícitas por afirmación:
**[DER]** álgebra derivada aquí, *no* verificada mecánicamente ·
**[YA]** ya establecido en el corpus (con puntero) ·
**[ABIERTO]** no resuelto ·
**[RIESGO]** costo estructural detectado en esta pasada.

---

## 1. Qué significa exactamente "$V_i$ es $C_i$ ejercida"

### 1.0 El punto de partida real (Definición 1, `manuscript/paper.md` L128–141)

$N:=W_qp$, $C_i:=W_ke_i$, $V_i:=W_ve_i$, $\alpha_i:=\langle N,C_i\rangle$,
$w_i:=e^{\alpha_i/T}/Z$, $b:=\sum_iw_iV_i$, $p_{t+1}=p_t+\eta b_t$, con $d=d_p$.
$W_q,W_k,W_v$ son **datos libres e independientes** del marco — la Observación 11
(L3278–3290) lo dice literalmente y lo usa como premisa de una demostración.
Hoy, **nada** liga $V_i$ a $C_i$. Cualquier lectura de "corresponden" es un enunciado a
agregar, no un teorema a leer.

### 1.1 Hay tres formalizaciones distintas de "corresponden", y sólo una es la buena

Conviene separarlas porque dos de ellas ya están decididas en el paper y una de esas dos
dice lo **contrario** de lo que la propuesta quiere.

**(R1) Identidad: $V_i=C_i$ (o sea $W_v=W_k$).** Es la lectura ingenua de "los valores
corresponden a las condiciones", y **ya está en el paper**: §4.5.10, L1055–1060,
*"cuando $V=C$ (autoatención pura, el valor de una región es su propia clave), la
covarianza se vuelve varianza, siempre no negativa —nunca negativa, que es exactamente lo
que Observación 6 exige para un atractor local—, así que el punto fijo … nunca es un
atractor genuino"*. **[YA]** Bajo (R1) atender a algo **aumenta** su valencia: es
realimentación positiva, el caso repulsor, el puente Hopfield. **(R1) es exactamente el
opuesto de la saciedad.** Si la propuesta se enunciara como "$V$ es $C$", el paper ya la
refuta. Este es el punto más importante de esta sección: la correspondencia buscada
**no** puede ser una identidad.

**(R2) Atadura lineal transportada: $V_i = c\,W_q^{\top}C_i$, o sea
$W_v = c\,W_q^{\top}W_k$, con $c<0$.** Es la lectura anti-atada de
`sources/lectura-anti-atada-umbral-rapido-lento-reina-roja.md` con $c=-\mu$. **[YA]** Es la única de las tres
que produce saciedad, y es lo que cierra la estabilidad rápida para la capa rápida de un agente.

**(R3) Semántica sin álgebra: $W_v$ se *lee* como "el efecto de invocar la región", sin
imponer relación con $W_k$.** Es la opción barata: renombra el rol de $W_v$ en la prosa,
no toca ninguna ecuación, y es compatible con Definición 1 tal cual está (que ya permite
que $V_i$ sea cualquier cosa). No es vacía: nombrar el rol es lo que hace legible el par
firma/retorno.

**(R2) y (R3) no compiten: (R3) es el enunciado semántico y (R2) es su forma fuerte.**
Lo que sigue muestra que (R2) no es *una* manera de realizar (R3) sino, bajo una condición
natural, **la única**.

### 1.2 El transporte $W_q^{\top}$ no es arbitrario: es forzado por tipos [DER]

$C_i\in\mathbb{R}^d$ vive en el espacio donde se compara contra $N$ ("espacio de
emparejamiento"). $V_i$ tiene que vivir en $\mathbb{R}^{d_p}$ para sumarse a $p$. Hace
falta un mapa $\mathbb{R}^d\to\mathbb{R}^{d_p}$. El marco tiene **exactamente un** mapa
entre esos dos espacios ya construido: $W_q:\mathbb{R}^{d_p}\to\mathbb{R}^d$. Su adjunto
$W_q^{\top}$ es el único candidato que no introduce una matriz nueva. Con $d=d_p$
(Definición 1) los tipos cierran. Esto es coherente con
`lectura-anti-atada-umbral-rapido-lento-reina-roja.md` §1, que define $c_j:=W_q^{\top}W_ke_j$.

### 1.3 Lema de unicidad: la atadura de la forma $V_i=A\,C_i$ es un flujo gradiente **si y sólo si** $A=c\,W_q^{\top}$ [DER — nuevo en esta pasada]

*(No está en `lectura-anti-atada-umbral-rapido-lento-reina-roja.md`, que postula la forma $-\mu W_q^\top W_k$
y deriva sus consecuencias, pero no muestra que sea la única.)*

Sea $A\in\mathbb{R}^{d_p\times d}$ y $V_i:=A\,C_i$. Como $\alpha_j=p^{\top}W_q^{\top}C_j$,
$$\partial_p w_j=\tfrac1T\,w_j\big(W_q^{\top}C_j-W_q^{\top}\bar C_w\big),\qquad
\bar C_w:=\sum_jw_jC_j,$$
y por lo tanto
$$D_pb \;=\; \tfrac1T\,A\,\Sigma_C\,W_q,\qquad
\Sigma_C:=\mathrm{Cov}_w(C,C)\in\mathbb{R}^{d\times d}\ \text{simétrica}\succeq0 .$$
El campo $b$ es un gradiente (condición de integrabilidad de Poincaré) syss $D_pb$ es
simétrica para toda configuración, es decir syss $A\,\Sigma\,W_q$ es simétrica para toda
$\Sigma$ simétrica realizable. Tomando $\Sigma=uu^{\top}$: $A\,uu^{\top}W_q=(Au)(W_q^{\top}u)^{\top}$
es de rango 1, y una matriz de rango 1 $xy^{\top}$ es simétrica syss $x\parallel y$; luego
$Au=c(u)\,W_q^{\top}u$ para todo $u$. Si $d\ge2$ y $\mathrm{rank}\,W_q=d$ (o sea
$W_q^{\top}$ inyectiva), el argumento estándar de linealidad sobre pares independientes
fuerza $c(u)\equiv c$ constante. Por lo tanto
$$\boxed{A=c\,W_q^{\top}}\qquad\Longleftrightarrow\qquad b=\nabla_p\big(\text{algo}\big),$$
y ese "algo" es $c\,T\ln Z=c\,\Psi$ (`anti-tied-read` §1). Recíprocamente $A=cW_q^{\top}$
da $D_pb=\tfrac{c}{T}W_q^{\top}\Sigma_CW_q$, simétrica, y semidefinida del signo de $c$.

**Consecuencias, que es lo que la propuesta necesitaba:**

1. **"$V_i$ es $C_i$ ejercida" es formalizable como algo forzado, no poético.** Dentro de
   la familia de todas las ataduras lineales $V=AC$, pedir sólo *una* cosa —que la capa
   rápida sea un flujo gradiente, o equivalentemente que exista un potencial que la
   conducta minimice o maximice— selecciona $A=cW_q^{\top}$ salvo escalar. La "manera de
   ejercer una condición" no es una elección de diseño: es el adjunto de la lectura de
   necesidad, y lo único libre es el escalar $c$.
2. **El signo de $c$ es toda la semántica.** $c>0$ ⇒ ascenso de $\Psi$ ⇒ realimentación
   positiva ⇒ repulsor; con $cW_q^{\top}=I$ es exactamente §4.5.10 ($V=C$), o sea **(R1)
   es el miembro $c>0$ de esta misma familia**. $c<0$ ⇒ descenso ⇒ saciedad ⇒ atractor.
   §4.5.10 y la atadura negativa son las dos ramas de un único objeto. Eso lo dice ya
   `anti-tied-read` §3 ("espejo exacto") **[YA]**; lo nuevo es que la familia es
   **exhaustiva**.
3. **Se cae la lectura "R1 y R2 son dos versiones de la misma idea".** No: son la misma
   *familia* con signos opuestos y consecuencias dinámicas opuestas.

### 1.4 "Atender reduce la necesidad" como enunciado exacto [DER]

Bajo (R2) con $c=-\mu<0$, y con $M:=W_qW_q^{\top}\succeq0$:
$$\Delta N=W_q\,\eta b=-\eta\mu\,M\,\bar C_w,\qquad
\Delta\alpha_i=\langle\Delta N,C_i\rangle=-\eta\mu\;C_i^{\top}M\,\bar C_w .$$
Promediando con los propios pesos,
$$\sum_i w_i\,\Delta\alpha_i=-\eta\mu\;\bar C_w^{\top}M\,\bar C_w\;\le\;0,$$
con igualdad sólo si $\bar C_w\in\ker M$. Es decir: **la valencia media atendida es no
creciente en cada paso — atender descarga**. Su versión global es la ya derivada:
$\Psi=T\ln Z$ es el *soft-máximo* de las valencias ($\Psi\to\max_j\alpha_j$ cuando
$T\to0$) y la recursión es descenso de gradiente exacto sobre $\Psi$
(`anti-tied-read` §1 **[YA]**), luego $\Psi$ decrece monótonamente mientras
$\eta\mu\,\lambda_{\max}(\nabla^2\Psi)<2$.

**Precisión honesta sobre el alcance de la saciedad.** No es "cada región sacia sólo su
propia necesidad". $\Delta\alpha_i<0$ para toda región cuya condición esté
$M$-positivamente alineada con $\bar C_w$, y $\Delta\alpha_i>0$ para las
$M$-anti-alineadas. Atender sacia un **cono entero** de condiciones (los sustitutos) y
**realza** el cono opuesto (los complementos/opuestos). Eso es más rico que el eslogan y
probablemente mejor, pero no es lo que la frase "atender a algo reduce la necesidad de
eso" dice literalmente. Si se escribe en el paper, hay que escribirlo con el cono.

### 1.5 La lectura "llamada a función": dónde funciona y dónde se rompe

Funciona:
- $C_i$ = **firma** (lo que permite encontrar la región: $\alpha_i=\langle N,C_i\rangle$
  es la resolución de nombre); $V_i$ = **valor de retorno** al invocarla.
- El retorno $V_i$ **no depende de $p$**: sólo la firma se compara contra el estado del
  llamador. Eso es exactamente la semántica de una llamada: quién llama determina *cuál*
  se llama, no *qué devuelve*. La atadura (R2) preserva esto (el mapa $C_i\mapsto V_i$ es
  fijo, $p$ no entra).
- $N$ entra sólo por $w_i$: **el despacho** es lo que depende del llamador.
- Encaja con `NUCLEO.md` L33: *"`C` … las **capacidades / tool-calling** de un agente"* —
  una herramienta tiene nombre+esquema (firma = $C_i$) y un retorno ($V_i$). El anclaje
  más fuerte del proyecto para esta lectura es **tool-calling**, no complejidad económica
  (§2 abajo). **[YA]**

Se rompe:
- Una llamada real devuelve algo que depende de sus **argumentos**. Aquí $V_i$ es
  constante por región: es una función **nularia** / un *getter* / un *thunk*, no una
  función general. Bajo (R2) es aún más estrecho: lo único que una capacidad puede hacer
  es descargar exactamente la necesidad que la encontró, transportada por $W_q^{\top}$.
  Sin efectos laterales, sin retorno estructurado.
- Una llamada devuelve; aquí el retorno se **promedia** con los de todas las demás
  ($b=\sum_iw_iV_i$). No es un despacho, es una superposición ponderada. Sólo a $T\to0$
  (Apéndice F.1) se vuelve una llamada única, $b=V_{i^\star}$ — y ahí sí la metáfora es
  exacta. Vale decirlo así: **la lectura de llamada a función es exacta en el límite de
  temperatura cero y aproximada fuera de él.**

---

## 2. Cruce con "capacidades" (complejidad económica) — qué encaja y qué fuerza

### 2.1 La buena noticia: la asignación ya es canon del proyecto **[YA]**

`NUCLEO.md` L33: *"`C` = codificación de lo material — lo que el mundo permite: un world
model, las **capacidades / tool-calling** de un agente"*. `NUCLEO.md` L160: *"Instancia
externa sobre `C`: la **complejidad económica** (Hidalgo–Hausmann 2009) —la riqueza = cómo
se combinan las capacidades (building blocks) en productos—. … Ruta de acción usa la
combinatoria de `C` (capacidades; los tokens)"*. `sources/complejidad-combinatoria.md` §3
lo desarrolla. El hilo J.8 de `TODOS.md` L196–198 lo registra como *"complejidad económica
(ECI, product space) como el anclaje empírico de $C$ (sustrato)"*.

Conclusión: **"$C_i$ es una capacidad" no hay que introducirlo — ya está**. Eso apoya
directamente la afirmación (1) del autor: la lectura es una **recuperación** de intención,
no una invención de sesión. Lo que *no* está en ninguna parte del corpus es la otra mitad:
"$V_i$ es esa capacidad ejercida". Esa sí es nueva.

### 2.2 Dónde la analogía **sí** fuerza, dicho sin suavizar [RIESGO]

**(a) Conjunción vs. sustitución — la fricción principal.** En Hidalgo–Hausmann las
capacidades son **complementos**: un producto exige poseer *todas* sus capacidades a la
vez (la lógica es AND; el ECI mide diversidad×ubicuidad precisamente porque la conjunción
es rara). Aquí la agregación es **convexa**: $b=\sum_iw_iV_i$, con $\sum_iw_i=1$. Las
regiones **compiten** por atención y se **sustituyen** (lógica OR ponderada); agregar
regiones diluye el softmax en vez de habilitar productos nuevos. La combinatoria que hace
interesante a la complejidad económica es exactamente la que el softmax **no** tiene. Esta
es la grieta real y no se cierra con vocabulario.

**(b) Quién posee la capacidad.** En HH las capacidades son del **país** (el agente);
aquí $C_i=W_ke_i$ es del **entorno**. Esto no es contradicción —`NUCLEO.md` define $C$
como "lo que el mundo permite", que es la lectura de affordance, no de posesión— pero
significa que "capacidad" se está usando en el sentido de *affordance disponible*, no en
el de *building block poseído*. Si se escribe en el paper hay que decir cuál de los dos.

**(c) Latencia.** Las capacidades de HH son **latentes**, inferidas del bipartito
país–producto por el método de reflexiones. Aquí $C_i$ es una lectura lineal explícita.
Compatible, pero no es la misma clase de objeto epistémico.

**(d) El corpus ya acotó el alcance de la analogía, y hay que respetarlo.**
`sources/red-de-s-dinamica-subjetividad.md` L152, L170–175, L448 dictaminó (2026-07-30) que
la complejidad económica **sobrevive sólo en el término de transmisión / repertorio**
(H.8/H.10/H.15) y **no explica el $S$ de cada paso**. La propuesta actual usa capacidades
para explicar precisamente el paso a paso ($V_i$ ejercido en cada $b$). **Eso contradice
una decisión ya tomada.** Salida limpia: apoyar el par firma/retorno en **tool-calling**
(que `NUCLEO.md` ya nombra y que no tiene el problema (a): las herramientas *sí* compiten
y se sustituyen por llamada) y dejar Hidalgo–Hausmann donde está, en la combinatoria del
repertorio.

### 2.3 El costo que nadie había marcado: la red de $S$ colapsa sobre la red de $C$ [RIESGO — nuevo]

`NUCLEO.md` L161 (resultado del 2026-07-30): *"la complejidad económica es la red de `C`
(capacidades). La red de `S` mismo: nodos $\{V_a=W_ve_a\}$ … un **esqueleto fijo** sobre
el que fluye la medida de atención"*, aplicado a `paper.md` como Observación 10 (Apéndice
C), el Corolario de Apéndice F.1 y Apéndice H.15 (L2567). Todo el punto de ese resultado
es que **la red de $S$ es un objeto distinto de la red de $C$**.

Bajo (R2), $V_a=-\mu W_q^{\top}W_ke_a$: la red de $S$ pasa a ser la **imagen lineal** de
la red de $C$ bajo $-\mu W_q^{\top}$. No son dos redes: es una red y su sombra. Además la
métrica de H.15 / *Addendum a H.9*, $c(a,b)=\|V_a-V_b\|=\mu\|W_q^{\top}W_k(e_a-e_b)\|$, es
una **pseudométrica** salvo que $\mathrm{rank}(W_q^{\top}W_k)$ sea plena sobre las
diferencias de tokens (degenera en el núcleo). El enunciado "métrica demostrada
(Wagner–Fischer)" de L2567 requeriría hipótesis extra.

Esto **no** invalida (R2), pero es un costo conceptual de primer orden que
`lectura-anti-atada-umbral-rapido-lento-reina-roja.md` §7 no lista (sólo discute $\Sigma$, $A$, $J$, $\Theta$).
Debe entrar en cualquier decisión sobre la Etapa 2.

---

## 3. Alcance del renombre: censo completo de "valor/valores/$V_i$" en `manuscript/paper.md`

Censo por `grep -n -E "valor(es)?"`: **~76 líneas**. La clasificación pedida:

### 3.1 Clase (a) — usos de $V_i$, renombrables a "virtud" sin tocar matemática

Prosa y tablas donde "valores" significa inequívocamente $\{V_i\}$ de la Definición 1:

L108 (ancla intuitiva §2), L131 ($W_v$ "valores del entorno"), **L132 (Definición 1, el
sitio canónico)**, L152 (Definición 2, "agregación de valores"), L188 y L192 ("repertorio
de valores fijo"), L197 (§2.2, el entorno "tiene sus propios valores"), L685 (H4,
"promedios convexos de valores"), L1028 (Observación 5), **L1401 (Apéndice A, fila
`$V_i$ | valores`)**, **L1480 (Apéndice C, fila `valores / contenido`)**, L1484
("evidencia × valor"), L1506, L1524, L1543, L1569, L1572, L1577 ("red de valores"), L1812,
L1860–1861 ("vértice del repertorio de valores"), L1921 ("condición → valor deseado"),
L2015 (G.7, Observación 3), L2177 (G.22), L2488–2489 ("perfiles de valores"), L2504
("tokens de valor"), L2567 (H.15, "tokens de valor"), L2781 (Brouwer/Opial, "casco convexo
de los valores"), L3070, L3106, L3109, L3111 ("valores repetidos"), L3170, L3185,
L3192–3193, L3361, L3364, L3368.

**≈37 sitios.** Todos son glosa de un símbolo que **no cambia**; ninguna ecuación se toca.

### 3.2 Clase (b) — falsos positivos, **no tocar**

- **`autovalor` / `autovalores` (eigenvalue) — ~46 líneas.** L49, 97, 208, 376, 385, 401,
  407, 433, 442, 474, 508, 608, 741, 746, 769, 772, 786, 805, 810, 872, 881, 1210, 1413,
  1431, 1437, 2005, 2029, 2042, 2078, 2100, 2111, 2116, 2288, 2303, 2500, 2512, 2529,
  2537, 2599–2600, 2652, 2664, 2672, 2726, 3003, 3014, 3041. Es el término estándar en
  español y es intocable. **Es también, cuantitativamente, la colisión dominante** (§4).
- "teorema del valor medio": L37, L1207, L1993.
- "el valor de la reacción en un punto": L278.
- "cuándo una cantidad cruza un valor": L619.
- "sin necesitar su valor exacto": L1050.
- "el valor crítico predicho": L1913.
- "para cualquier valor deseado de $\gamma$": L3282.
- "| valor |" como encabezado de columna (el valor del parámetro): L486.
- **Borde:** el verbo *valorar* — L178 (*"qué valora y necesita"*), L346 (*"revisar qué
  valoro y qué necesito"*). Son prosa sobre $S$, no sobre $V_i$. "Virtud" no tiene verbo
  equivalente usable; recomiendo **dejarlos** (o reescribir a "qué le importa y qué
  necesita" si molesta la resonancia), y en ningún caso forzar un derivado de "virtud".

### 3.3 Clase (c) — sitios donde cambiaría la **matemática**, no la palabra, si $V_i$ deja de ser libre

Sólo aplican bajo la Etapa 2 (§5). Fuente de los costos algebraicos ya derivados:
`sources/lectura-anti-atada-umbral-rapido-lento-reina-roja.md` §7 (**no se re-deriva aquí**).

1. **L128–141, Definición 1.** La tupla pierde un elemento libre; $\theta=(W_q,W_k)$ más
   el escalar $\mu$. Consecuencia sobre $\Sigma$, $A$, $J$: `anti-tied-read` §7.1–7.5
   (resumen: $H,G$ pierden filas/columnas $W_v$ sin términos nuevos; $D_\theta x^*$ pliega
   la información de la columna $W_v$ dentro de $(W_q,W_k)$; y $J$, que con $W_v$ libre es
   **estructuralmente singular**, deja de estarlo — la atadura *habilita* la Reina Roja
   rotacional en vez de romperla). **[YA]**
2. **L188–193, §2.1 — "$S$ no es un número recalculado desde cero … repertorio de valores
   fijo … el flujo de reglas nunca toca $W_v$ (Observación 3)".** [RIESGO — no listado en
   `anti-tied-read`] Bajo la atadura, $W_v$ **deja de ser fijo a escala lenta**: se mueve
   cada vez que se mueven $W_q,W_k$. El repertorio sigue fijo *dentro* de un paso rápido,
   pero el argumento tal como está escrito —"fijo … porque el flujo de reglas nunca toca
   $W_v$"— **se cae**. Arrastra a Observación 10 (baricentro sobre esqueleto fijo), al
   Corolario de Apéndice F.1 (salto entre vértices de un repertorio fijo) y a H.15
   (L2567, "esqueleto fijo, medida que fluye"), más el Lema de codimensión de generación
   (L2512, $\mathcal V=\mathrm{span}\{V_a\}$ pasa a ser la imagen de un subespacio fijo
   bajo una matriz **móvil**). Es el costo más caro de la Etapa 2 y hay que resolverlo
   antes, no después.
3. **L2015 / Observación 3 ($\nabla_{W_v}\mathcal F\equiv0$).** Queda vacua como enunciado
   sobre una coordenada que ya no existe; hay que reescribirla como enunciado sobre por
   qué el objetivo lento $-\ln Z$ no ve la atadura (`anti-tied-read` §7.1).
4. **L1055–1060, §4.5.10 ($V=C$).** Debe reescribirse como la **rama $c>0$** de la familia
   del Lema 1.3, no como un caso aparte. Ganancia expositiva, no pérdida.
5. **L3278–3290, Observación 11 (+ Apéndice M).** Su demostración usa explícitamente que
   $W_q,W_k,W_v$ son *"datos libres e independientes"* y construye el contraejemplo con
   $R=1$, $b^X=V_1^X$ elegido a gusto. Bajo la atadura hay que reescribir la construcción
   ($R=1$ da $b^X=cW_q^{X\top}W_k^Xe_1$, que **sigue** siendo libre en signo eligiendo
   $W_q^X,W_k^X$). **Conclusión de Observación 11 sobrevive; su prueba no.** `anti-tied-read`
   §7.5 ítem 1 marca esto como "habría que reescribirlo" — confirmo que es reescritura,
   no refutación.
6. **L2781 (Brouwer/Opial).** La condición de no-expansividad ("$T$ suficientemente grande
   frente a la escala de $W_q,W_k,W_v$") pasa a acoplarse: la escala de $W_v$ es
   $\mu\|W_q\|\|W_k\|$. La escapatoria "subir $T$" sigue funcionando; el enunciado hay que
   reformularlo.
7. **L177–185 y L123–126, la partición $S/C$ misma.** [RIESGO — el más serio, y no está en
   `anti-tied-read`] El paper vende $S$ = lado informacional / subjetividad y $C$ = lado
   material / condiciones, con *"cada libertad mide un lado"*. Bajo la atadura,
   $S=\sum_ie^{\alpha_i/T}V_i$ con $V_i=-\mu W_q^{\top}C_i$: **el numerador pasa a ser
   función del denominador** (más $W_q$). El eslogan $(V\cdot N)/C$ deja de ser un cociente
   entre dos cosas independientes.
   - *A favor de que igual está bien:* $S$ sigue dependiendo de $W_q$ (lo que el agente
     necesita y cómo lee), así que no es función de $C$ **sola**; lo que se pierde es
     $W_v$ como canal **independiente** de subjetividad. Filosóficamente eso es
     defendible, y es justamente la lectura escolástica de *virtus*: la virtud no es una
     preferencia flotante, es la actualización de una potencia relativa a una necesidad.
     El marco diría "los valores de un agente no son libres: están determinados por lo que
     necesita y por lo que el mundo ofrece".
   - *En contra:* es un cambio de **tesis**, no de notación, y afecta al eslogan que
     titula el proyecto. No se decide en una pasada de renombre.

---

## 4. La desambiguación, como argumento independiente

**Sí, la colisión existe hoy, y es peor de lo que sugiere el par valor/valencia.** Tres
términos de raíz "valor" conviven en el documento:

| término | objeto | ocurrencias |
|---|---|---|
| **valores** | $V_i=W_ve_i$ | ~37 |
| **valencia** | $\alpha_i=\langle N,C_i\rangle$ | Definición 1 + Apéndice A |
| **autovalor(es)** | espectro de $M$, $J$, $D_xF$ | ~46 |

Dos observaciones que hacen el caso solo:

1. **La colisión dominante no es valor/valencia: es valores/autovalores.** Y aparecen
   juntas: §4.5.10 (L1050–1060) tiene *"sin necesitar su valor exacto"*, *"los valores
   $V$"* y párrafos vecinos llenos de *"autovalores"*; el Apéndice A (L1401 vs L1413) pone
   la fila `$V_i$ | valores` a doce líneas de `$\lambda,\rho(J)$ | autovalor`. "Autovalor"
   es intocable (término estándar), así que **el único lado móvil de esa colisión es
   $V_i$**.
2. **`STYLE_GUIDE.md` §IX ("un símbolo, una nota, un lugar") no resuelve este caso.** Esa
   regla sirve para colisiones de **símbolo** que un lector consulta en Apéndice A. Ésta
   es una colisión de **palabra** que actúa al pasar la vista: nadie va a Apéndice A a
   preguntarse si "valores" en la línea 1572 es un espectro. Una nota no arregla una
   homofonía de prosa; sólo la arregla cambiar la palabra.

**Recomendación: cambiar la glosa, conservar el símbolo $V_i$.** Argumentos:

- **El símbolo debe quedarse.** $V$ = *values* de Vaswani es la ancla de la Observación 1
  ("la conducta *es* atención"), que es la afirmación de modelado central del paper.
  Cambiar la letra rompe el puente con la literatura sin ganar nada; la tercera columna del
  Apéndice A existe justamente para sostener la equivalencia (`$V_i$ | virtudes |
  *values* $V$ (Vaswani)`).
- **El eslogan sobrevive verbatim.** $S=(V\cdot N)/C$ se lee ahora "virtud por necesidad
  sobre condiciones". En español "virtud" empieza con $V$: el mnemónico no pierde una sola
  letra. Es afortunado, pero es un argumento real — un renombre de glosa que hubiera
  obligado a reescribir el eslogan sería inaceptable, y éste no lo hace.
- **"Virtud" (lat. *virtus*) = potencia para producir un efecto** es la lectura correcta de
  lo que $V_i$ hace mecánicamente: entra a $b$ como un vector de transformación aplicado al
  estado (L147–148, *"la conducta $b$ no es una etiqueta: es un vector de transformación"*),
  no como un peso de preferencia. "Valor" sugiere lo segundo y por eso desorienta.
- **Coste medible y verificable.** ~37 sitios de prosa, cero ecuaciones. El detector de
  `STYLE_GUIDE.md` §XII (*"tras cualquier renombre, `grep -c` del símbolo viejo en todo el
  documento debe dar cero"*) se aplica aquí a la **palabra**: el criterio de aceptación es
  que `grep -n -E "\bvalor(es)?\b"` deje sólo la clase (b) del §3.2 — una lista cerrada y
  auditable de ~10 líneas más los `autovalor`.

**Esta es una victoria separable.** No depende de la saciedad, ni de las capacidades, ni
de la atadura. Si el resto de la propuesta se descarta entero, este cambio sigue siendo
correcto.

---

## 5. Propuesta escalonada y recomendación

### Etapa 0 — renombre de glosa (sin álgebra)

"valores" → "virtudes" en los ~37 sitios de la clase (a); Apéndice A pasa a
`$V_i$ | virtudes | *values* $V$ (Vaswani)`; Apéndice C, fila `virtudes / contenido`.
Símbolo $V_i$ **intacto**. Cero ecuaciones tocadas. Reversible con un `git revert`.
Riesgo: sólo de ejecución (`STYLE_GUIDE.md` §XII: releer cada párrafo completo, no sólo el
patrón). **Justificación: §4, independiente de todo lo demás.**

### Etapa 0.5 — glosa de rol (sin álgebra) — lectura (R3)

Una o dos oraciones en el comentario que sigue a la Definición 1 (donde ya está *"cada
pieza realiza un término de Lewin"*, L143–148): $C_i$ es la **firma** de una región —lo
que permite que la necesidad la encuentre, vía $\alpha_i$— y $V_i$ es esa región
**ejercida** —lo que hace cuando la atención la selecciona—; a $T\to0$ la lectura es
literalmente una llamada (Apéndice F.1). Ancla externa: tool-calling (`NUCLEO.md` L33), no
Hidalgo–Hausmann (§2.2(d)). **No impone ninguna relación entre $W_k$ y $W_v$** — es honesto
porque la Definición 1 ya deja $V_i$ libre y esto sólo nombra su papel. Coste ≈ 0.

### Etapa 1 — el Lema de unicidad como **observación**, no como redefinición

Agregar (§4.5, junto a Observación 6 y §4.5.10) el resultado de §1.3 + §1.4:
entre todas las ataduras $V_i=AC_i$, exactamente una salvo escalar —$A=cW_q^{\top}$— hace
de la capa rápida un flujo gradiente sobre $\Psi=T\ln Z$; $c>0$ es §4.5.10 (autoatención
pura, repulsor), $c<0$ es saciedad y cierra la estabilidad rápida para la capa rápida de **un** agente
(condiciones exactas y alcance: `anti-tied-read` §2). $W_v$ **sigue libre en la Definición
1**; la atadura es una subvariedad distinguida del espacio de parámetros, no una
definición.

Esto entrega **todo el contenido intelectual** de la propuesta del autor —la saciedad es
un teorema, "$V$ es $C$ ejercida" queda forzado y único, la lectura de capacidad/llamada
queda fundada— y **no paga ninguno** de los costos de la clase (c): repertorio sigue fijo,
Observación 3 y 11 intactas, Apéndice M intacto, red de $S$ sigue siendo un objeto propio,
$S$/$C$ siguen independientes. Es además el patrón que el paper **ya** usa para $V=C$
(§4.5.10 es un caso especial discutido, no la definición).

Trabajo real: verificar el Lema 1.3 (está **[DER]**, no mecanizado — candidato natural a
Coq junto a los lemas ya verificados de `FluctuationDissipation.v`), y decidir numeración.

### Etapa 2 — redefinir la Definición 1 con $W_v:=-\mu W_q^{\top}W_k$

Beneficios: la estabilidad rápida cerrada para la capa rápida de un agente con *softmax* real y recursión
aditiva real —la única de las cuatro rutas que conserva ambas—; el signo de Observación 6
pasa de hipótesis a consecuencia estructural; $J$ deja de ser estructuralmente singular y
la Reina Roja rotacional se vuelve alcanzable en la instancia de atención
(`anti-tied-read` §7.3–7.5).
Costos: los siete ítems de §3.3, de los cuales **dos son nuevos de esta pasada y no
triviales** — el repertorio deja de ser fijo a escala lenta (§3.3.2) y la partición $S/C$
deja de ser entre objetos independientes (§3.3.7) — más el colapso de la red de $S$ sobre
la red de $C$ (§2.3).
Sigue **[ABIERTO]**: la estabilidad rápida para el juego rápido a dos agentes (pseudo-gradiente);
mecanización de $0\in\mathrm{int\,conv}\{c_j\}$.

### Recomendación

**Hacer 0 + 0.5 + 1 en esta rama. No hacer la Etapa 2 todavía.**

1. Las Etapas 0 y 0.5 son ganancias netas incondicionales: no dependen de que la saciedad
   ni las capacidades sobrevivan al escrutinio.
2. La Etapa 1 es el movimiento correcto según `CLAUDE.md` ("arreglar la causa raíz, no
   enunciar la brecha con más claridad"): **no** es un descargo de alcance, es el resultado
   matemático que la propuesta necesitaba, enunciado en el lugar donde el paper ya trata
   $V=C$. Y deja la Etapa 2 como una decisión de una línea más adelante ("adoptar la
   atadura distinguida como definición"), no como una bifurcación.
3. La Etapa 2 tiene una **dependencia sin resolver que es previa e independiente**:
   `anti-tied-read` §8 marca **[ABIERTO/PARA EL PAPER]** que la singularidad estructural de
   $J$ con $W_v$ libre afecta a §4.5.5 *tal como está hoy* y *"merece verificación
   adversarial antes de tocar el paper"*. Esa verificación hay que hacerla igual, con o sin
   atadura, y decide parte del argumento a favor de la Etapa 2. Hasta entonces, la Etapa 2
   se decidiría sobre información incompleta.
4. Riesgo de secuencia: si se hiciera la Etapa 2 primero y hubiera que revertirla, el
   renombre de la Etapa 0 quedaría enredado en el revert. Al revés no pasa — 0/0.5/1 son
   independientes de la decisión sobre 2.

### Antes de escribir nada en `manuscript/paper.md`

- Verificar el Lema §1.3 (unicidad de $A=cW_q^{\top}$) de forma adversarial; está **[DER]**
  y es lo único nuevo que sostiene la Etapa 1.
- Confirmar la hipótesis de rango: el lema pide $d\ge2$ y $\mathrm{rank}\,W_q=d$. Nada en
  la Definición 1 lo garantiza hoy — hay que enunciarlo como hipótesis del lema, no
  asumirlo.
- Resolver el conflicto de §2.2(d) con la decisión de `red-de-s-dinamica-subjetividad.md`
  antes de invocar complejidad económica en cualquier prosa nueva.

---

## 6. Integración aplicada — Etapas 0 y 0.5 (2026-08-01)

**Etapa 0 (renombre de glosa).** Censo re-hecho contra el archivo vivo (los números de
línea de §3.1 habían quedado obsoletos tras la restructuración y las inserciones de
libertad negativa de esta misma sesión — re-localizado por contenido, no por línea).
42 sitios de "valor(es)" clasificados como clase (a) y renombrados a "virtud(es)";
verificado que los ~46 `autovalor(es)` y los 11 sitios de clase (b) (teorema del valor
medio, "el valor de la reacción en un punto", el encabezado de columna `| valor |`,
"sin necesitar su valor exacto", "el valor crítico predicho", "de dos valores" —
cuantización binaria, no $V_i$—, "un solo valor posible $w$", "para cualquier valor
deseado de $\gamma$") quedaron intocados. Apéndice A (`$V_i$ | virtudes | *values* $V$
(Vaswani)`) y Apéndice C (`virtudes / contenido`) actualizados según §5.

**Corrección no anticipada por este archivo: concordancia de género.** "Virtud" es
femenino ("la virtud") y "valor" es masculino ("el valor"); el renombre mecánico dejó
15 sitios con artículo/adjetivo en género equivocado ("el virtud", "los virtudes", "un
virtud único", "virtudes repetidos", etc.). Corregidos todos tras un segundo `grep`
dedicado (`\b(el|los|un|unos)\s+virtud` y concordancia de adjetivos) — verificado que no
queda ninguno.

**Etapa 0.5 (glosa de rol).** Dos oraciones agregadas al comentario que sigue a
Definición 1 ("cada pieza realiza un término de Lewin..."): $C_i$ como firma, $V_i$ como
esa región ejercida, ancla en *tool-calling* (no Hidalgo–Hausmann, por la razón de §2.2(d)
de arriba), y el caso $T\to0$ como llamada literal (Apéndice F.1).

**Verificado tras aplicar:** megaparágrafos (vacío), balance de paréntesis (línea base
+1 sin cambio), detector de STYLE_GUIDE §VIII (vacío).

**Etapa 1 — verificación adversarial del Lema §1.3: NECESITA CALIFICACIÓN, no rechazo.**
Cada paso algebraico se re-derivó de forma independiente y se confirmó numéricamente
(~$10^{-15}$); el paso que más se sospechaba (la jugada "para todo $\Sigma_C=uu^\top$" en
§1.3 pasos 3–4) resultó **sólido y más fuerte de lo afirmado** —a $R=2$, $\Sigma_C$ es
*exactamente* rango 1 (no un límite degenerado), y el argumento correcto ni siquiera
necesita realizabilidad puntual: basta que los $\Sigma_C$ realizables **generen**
$\mathrm{Sym}(d)$, cosa que $R=2$ más $W_k$ sobreyectiva ya da—. Pero el enunciado tal
como está en §1.3 es **falso sin dos hipótesis que faltan**, una de ellas genuinamente
necesaria y ausente:

1. **Falta $\mathrm{rank}(W_k)=d$.** Si $W_k$ tiene rango $r<d$, todos los $C_j$ (y por
   tanto $\Sigma_C$) viven en un subespacio de dimensión $r$; $A$ sólo queda fijado ahí,
   y queda **libre** en el complemento ortogonal. Dimensión de la solución para $A$:
   $1+d(d-r)$, confirmado numéricamente en $d=4$ para $r=1,2,3,4$: 13, 9, 5, 1 — sólo
   $r=d$ da la unicidad reclamada. Sin esta hipótesis §1.3 no puede escribirse tal cual.
2. **El cuantificador correcto es sobre entornos, no sobre $p$ dentro de un campo fijo.**
   "$D_pb$ simétrica para toda configuración realizable" tiene que recorrer $(W_k,
   \{e_i\}, R)$, no sólo $p$. A **campo fijo**, el lema colapsa: a $d=3$, $R=2$, el
   espacio de soluciones para $A$ es **de dimensión 7**, no 1 — contraejemplo explícito
   construido con $\|A-cW_q^\top\|/\|A\|=0.90$ y $D_pb$ simétrica en 2000 puntos $p$
   aleatorios (asimetría relativa máxima $5.1\times10^{-15}$). Un lector que aplicara el
   lema a **un** agente en **un** entorno sacaría una conclusión falsa.
3. **$\mathrm{rank}(W_q)=d$ sí es necesaria** (confirmado, no relleno cauteloso):
   contraejemplo con $W_q=\mathrm{diag}(1,0)$, $d=2$, da un espacio de soluciones de
   dimensión 2.
4. **$d\ge2$ es relleno, no hipótesis real.** A $d=1$ la conclusión es trivialmente
   cierta ($A$ y $W_q$ son escalares).
5. **Consecuencia 2 de §1.3 necesita ajuste.** "$c>0$ con $cW_q^\top=I$ es exactamente
   §4.5.10" exige $W_q^\top=c^{-1}I$ —$W_q$ múltiplo escalar de la identidad—, condición
   mucho más fuerte que $\mathrm{rank}(W_q)=d$. (R1) es el miembro $c>0$ de la familia
   **sólo** cuando $W_q$ es conforme, no en general.

**Enunciado corregido** (el contenido matemático, una vez con las hipótesis correctas y
el cuantificador explícito, es correcto y mecánicamente verificable — no es una
retractación, es un ajuste chico al enunciado):

> Sea $A\in\mathbb R^{d\times d}$, $V_i:=AC_i$, y supóngase $\mathrm{rank}(W_q)=d$ y
> $\mathrm{rank}(W_k)=d$. Son equivalentes: (i) para **todo** campo
> $(p,\{e_i\}_{i=1}^R,W_q,W_k,W_v{=}AW_k,T)$ con los mismos $W_q,W_k$ dados —cuantificando
> sobre el conjunto de regiones y sobre $R$—, la capa rápida $b$ es un campo gradiente en
> $\mathbb R^{d_p}$; (ii) $A=cW_q^\top$ para un único escalar $c$, en cuyo caso
> $b=\nabla_p(cT\ln Z)$.
>
> La implicación (i)⇒(ii) falla a campo fijo: ahí la simetría sólo restringe $A$ sobre el
> generado de las diferencias $\{C_j-C_k\}$.

**Decisión de etiquetado, siguiendo el proceso de este proyecto:** no se escribe como
Observación con pointer de verificación mecánica —este proyecto no tiene librería de
rango/SVD (confirmado en varias notas de `sources/`), así que mecanizar esto en Coq no es
rápido—. Se incorpora igual, marcado explícitamente como **derivado en esta sesión, no
verificado mecánicamente** (mismo estatus que otros resultados de Apéndice L/M), no como
un enunciado con `*(Verificación mecánica: §6.4.)*`.

**Aplicado a `manuscript/paper.md`: Observación 6bis**, inmediatamente después de la
Observación 6 en §4.5.10 (mismo lugar que recomendaba la Etapa 1 de §5). Numeración: se
usó el sufijo `bis` aislado en vez de renumerar las Observaciones 7–12 —una sola
inserción, sin dependencia hacia adelante (nada la cita todavía), exactamente el caso que
STYLE_GUIDE §XIII permite—. El enunciado en el paper usa las hipótesis corregidas
($\mathrm{rank}(W_q)=\mathrm{rank}(W_k)=d$, cuantificación sobre entornos) y la
consecuencia 2 ajustada ($V=C$ de §4.5.10 es el caso $c>0$ **con $W_q$ conforme**, no en
general). No se cita ningún archivo de `sources/` desde el cuerpo (STYLE_GUIDE §VIII); el
estatus "cálculo directo, no verificado mecánicamente" queda dicho en la propia oración,
sin apuntar a este archivo. §6.4 (cobertura Coq) no la lista, correctamente.

**Verificado tras aplicar:** megaparágrafos (vacío), balance de paréntesis (línea base +1
sin cambio), detector de STYLE_GUIDE §VIII (vacío), "6bis" no aparece en la lista de
cobertura de §6.4.

**Etapas 0, 0.5 y 1 completas en esta rama.** La Etapa 2 (atar $W_v$ en la Definición 1
misma) sigue **[ABIERTO]**, sin decidir — depende de resolver primero el pseudo-gradiente
del juego a dos agentes y de aceptar los costos de §3.3 (repertorio deja de ser fijo,
partición $S/C$ dejaría de ser entre objetos independientes).
