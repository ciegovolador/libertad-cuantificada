# Las seis biyecciones $(V,N,C)\to(\text{Query},\text{Key},\text{Value})$

Fecha: 2026-09-04. Auditoría independiente (agente sin contexto de la sesión), verificada
después contra los archivos. Estado: **la asignación actual es óptima**; se encontraron
cinco cuestiones en el tratamiento que el paper hace de los roles, una de ellas un error
real.

## Dos operaciones distintas, que dan respuestas distintas

Conviene separarlas antes de nada, porque la pregunta admite las dos lecturas:

- **(A) Reetiquetar** — dejar la ecuación quieta y mover los nombres de ciencia social entre
  las ranuras. Matemáticamente no puede romperse nada; sólo cambian las lecturas y la prosa
  interpretativa.
- **(B) Recablear** — dejar cada nombre pegado a su fórmula de la Definición 1
  ($N:=W_qp$, $C_i:=W_ke_i$, $V_i:=W_ve_i$) y cambiar qué objeto entra en qué ranura. Esto
  sí cambia la ecuación.

Lo interesante está en (B), y es lo que se puntúa abajo.

## Las restricciones estructurales, verificadas primero

De la **Definición 1** (`manuscript/paper.md:191–204`), verbatim:

- $N:=W_qp\in\mathbb R^d$ — **un** vector, del estado de la persona $p$.
- $C_i:=W_ke_i$, $V_i:=W_ve_i$ — **$R$** vectores cada una, de las regiones $e_i$.
- $W_q\in\mathbb R^{d\times d_p}$, $W_k,W_v\in\mathbb R^{d\times d_e}$ — claves y virtudes
  comparten **el mismo** codominio $\mathbb R^d$.
- Se asume $d=d_p$ explícitamente, para que $b$ se pueda sumar a $p$.
- $W_v$ está glosada «**virtudes del entorno**»: la virtud es del lado del entorno **por
  definición**, no del agente.

De ahí, cuatro restricciones derivadas:

1. **Aridad.** La ranura Query toma un vector; Key y Value toman familias indexadas por $R$.
   Como sólo $N$ es no indexada, **$N$ debe ocupar la Query** salvo que se reescriba de
   dónde sale cada cosa. Esto solo degrada cuatro de las seis biyecciones de
   «reetiquetado» a «modelo distinto».
2. **Intercambiabilidad de tipo entre $C$ y $V$.** Ambas son $W\cdot e_i\to\mathbb R^d$. Así
   que $C\leftrightarrow V$ es legal de tipo en la Definición 1, y es exactamente el
   renombre $W_k\leftrightarrow W_v$.
3. **Canal de la persona.** $p$ entra en $b$ **sólo** por la Query. La derivada de
   fluctuación-disipación se toma respecto de esa ranura ($\partial b/\partial N$).
4. **Canal de la acción.** Lo que ocupa la ranura Value es lo que se suma a $p$ — lo que el
   agente **hace**.

Y dos hechos de la Proposición 1 que terminan decidiendo la auditoría entera:

- Fija $C_i=\delta_i\in\mathbb R^m$ y $V_i:=\varphi(i)\in A\subset\mathbb R$: **las claves
  son $m$-dimensionales y las virtudes unidimensionales**. Ver Hallazgo 1.
- Fija $N=\delta_{i^\star}$: **la consulta es un miembro de la familia de claves**,
  alimentada por el mismo codificador. Confirmado por la Proposición 16 (hipótesis
  «consulta $N=C_{i^\star}$») y por la Proposición 15(i), cuyo contenido entero es
  $N\wedge C_{i^\star}=\delta_{i^\star}\wedge\delta_{i^\star}=0$ — cierto **sólo** porque
  $N$ *es* $C_{i^\star}$.

**Consecuencia, y corrige la intuición con que se lanzó la auditoría:** la Proposición 1
**no** ancla $N$ contra $C$. Ancla $V$ contra ambas. El puente con autómatas es invariante
bajo el reetiquetado $N\leftrightarrow C$, y queda destruido por cualquier movida de $V$
fuera de la ranura Value.

## Las seis, en tabla

Notación: (Query ← ·, Key ← ·, Value ← ·).

| # | Mapeo | Veredicto matemático | Veredicto de ciencia social | Resumen |
|---|---|---|---|---|
| **M1** | Q←N, K←C, Val←V | **Sano.** Línea base | **Sano.** La persona busca, el entorno gatea, se ejerce la capacidad del entorno | El actual; el único que satisface las cuatro restricciones sin enmienda |
| **M2** | Q←N, K←V, Val←C | Legal de tipo en Def 1, **fatal en Prop 1**: ruptura dimensional y autodominancia $g\le0$ por colisión de claves | **Débil.** «Conducta = promedio ponderado de condiciones»; el lema pasa a ser $/V$ | Renombre puro $W_k\leftrightarrow W_v$; mata el puente y el lema, deja §3–§4 intactas |
| **M3** | Q←C, K←N, Val←V | **Sano como ecuación**; exige re-originar $N$ en el entorno y $C$ en la persona | **Invierte el marco.** La persona porta una condición; las regiones portan necesidades | La casi-simetría: **no rompe ningún teorema**, pero invierte Def 1, el lema y la fila de Friston |
| **M4** | Q←C, K←V, Val←N | **Fatal en Prop 1** (igual que M2) más re-originado completo | **Débil.** «Te volvés las demandas que el entorno presenta»; borra la virtud-como-capacidad | Lo peor de ambos: rompe el puente **e** invierte el marco |
| **M5** | Q←V, K←N, Val←C | **Fatal en Prop 1** (la consulta sería un escalar) | **Contradice la Def 1** («virtudes *del entorno*»): vuelve la virtud del lado del agente | Atractivo en apariencia (C en Value evoca Obs 10/11) — pero ese eco es de ranura, ver abajo |
| **M6** | Q←V, K←C, Val←N | **Fatal en Prop 1**, y además informacionalmente | **Parcialmente coherente** (capacidad↔prestación), pero la virtud pasa al agente y $b$ es una necesidad, no un acto | El **único** otro que conserva $/C$ literal. Ver Hallazgo 3 |

## Qué rompe y qué sobrevive, una por una

### M2 — Q←N, K←V, Val←C

Es exactamente el renombre $W_k\leftrightarrow W_v$.

**Rompe — Definición 2 / Observación 1.** $S:=\sum\exp(\alpha_i/T)V_i$ pasa a
$\sum\exp(\langle N,V_i\rangle/T)C_i$, y $Z$ pasa a $Z(V)$. El lema se lee $(C\cdot N)/V$. La
guarda del propio paper —«las condiciones $C$ intervienen dos veces a través de **un solo**
softmax… y, contraídas a escalar, en el denominador $Z(C)$»— nombra exactamente la
propiedad que M2 destruye: bajo M2 son las **virtudes** las que intervienen dos veces.

**Rompe — Proposición 1, dimensionalmente.** Con $C_i=\delta_i\in\mathbb R^m$ y
$V_i=\varphi(i)$ escalar, la forma intercambiada pide $\langle N,V_i\rangle$ con
$N\in\mathbb R^m$ y $V_i$ escalar: error de tipo. Y $b=\sum w_iC_i$ devuelve un one-hot, no
un estado de celda. La tabla de reglas **tiene** que estar en la ranura Value porque la
**salida** del autómata es la salida de la regla.

**Rompe — Proposición 16(i), por necesidad y no por accidente.** La autodominancia es
$g:=\min_i(\langle C_i,C_i\rangle-\max_{j\ne i}\langle C_i,C_j\rangle)$. Bajo M2 la familia
de claves es $\{\varphi(i)\}$, que para un autómata binario toma sólo $|A|=2$ valores
distintos entre $m=8$ claves. Claves repetidas fuerzan $g\le0$, y la Proposición 16(i) dice
que el puente vale **si y sólo si** $g>0$. Cascada: Proposiciones 15, 17, 18, 21, Corolario
6, y la identidad exacta del Apéndice F.1.

**Rompe — Observación 4.** Su conclusión «el término de transmisión es idénticamente cero…
todo el cambio de $S$ es **selección pura**» descansa en $\Delta V_i=0$, que descansa en que
$W_v$ no la toque el flujo lento. Bajo M2 la matriz intocada es la lectura de
**condiciones**; la de virtudes ahora está dentro de $Z$ y sí se mueve. La transmisión deja
de ser nula y la observación es falsa tal como está escrita.

**Rompe — Observación 5bis, literalmente.** Dice «si $W_v=0$, $b\equiv0$» y «si los pesos
son uniformes ($T\to\infty$ o $W_k\to0$)… el canal de valor se preserva». Bajo M2 esas dos
cláusulas se pegan a las matrices intercambiadas y la frase se vuelve autocontradictoria:
$W_k\to0$ mataría **y** preservaría $b$.

**Sobrevive — Apéndice C, salvo transposición.** $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$
pasa a $(1/T)\mathrm{Cov}_w(C,V)=[(1/T)\mathrm{Cov}_w(V,C)]^\top$. La derivación es bilineal
en las ranuras Key y Value y simétrica al intercambiarlas salvo transponer. Los enunciados a
nivel traza ($\mathrm{tr}\,\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$ con la lectura atada) son
exactamente invariantes.

**Sobrevive — Observación 3.** $b=\bar V+R\cdot\mathrm{Cov}(w,V)$ vale para lo que sea que
ocupe la ranura Value; está enunciada para «cualquier $w_i\ge0$ con $\sum w_i=1$».

**Sobrevive — Observación 5 como hecho de ranura.** $Z$ nunca contiene la matriz de la
ranura Value; eso es estructural. Sólo se invierte su **lectura**.

**Sobrevive verbatim — Observaciones 9, 10, 11, 11bis; Apéndice K.3.** El umbral de K.3 es
$T>\|W_q\|\|W_k\|\|W_v\|R_E^2$, literalmente invariante bajo $W_k\leftrightarrow W_v$. El
atado de la Observación 10, $V_i=cW_q^\top C_i$, dice que las dos lecturas del entorno son
proporcionales vía $W_q^\top$; sobrevive como $C_i=cW_q^\top V_i$.

**Intacto — todo §3, §4, K.4–K.11, L.5/M.** Definiciones 3/4/5/7/8/9/11, Proposiciones
2–14/19/20, Teorema 1, Lema 2, Corolarios 1/5, Observaciones 14/15. **Por qué son
insensibles**: son enunciados sobre el Jacobiano del mapa acoplado y sobre la curva de
reacción $u(v)$, que ven a $b$ sólo como salida de caja negra. El reetiquetado ocurre
estrictamente **dentro** de $b$.

### M3 — Q←C, K←N, Val←V

Exige re-originar: $N_i=We_i$ (una necesidad por región, del lado del entorno) y $C=Wp$ (una
condición, del lado de la persona). Como ecuación, enteramente sana.

**Rompe — el texto de la Definición 1**, que invierte de dónde sale cada cosa. Es cambio de
definición, no de notación.

**Rompe — NUCLEO §0.** «$C$ = codificación de lo material — lo que el mundo *permite*… las
capacidades / tool-calling»; «$S$ = información, $C$ = física… $C$ = el harness». M3 vuelve
$C$ propiedad de la persona y las necesidades propiedad del mundo. La historia de origen
$S/C$, y con ella el corte de las dos libertades (percepción sobre $S$, acción sobre $C$),
se invierte entera.

**Rompe — Definición 2 / Observación 1.** El lema pasa a $(V\cdot C)/N$, con denominador
$Z(N)$.

**Rompe (lectura) — las filas del Apéndice C**: «necesidad/consulta ↔ prior/predicción» y
«condiciones ↔ hipótesis/datos sensoriales». Bajo M3 el prior es la condición y los datos
son necesidades, invirtiendo el mapeo de Friston sobre el que el apéndice está construido.

**Sobrevive entero — Proposiciones 1, 15, 16, 17, 18, 21; Corolario 6; Apéndice F.** Éste es
el hallazgo sustantivo. En la Prop 1 la consulta es $\delta_{i^\star}$, elemento de
$\{C_i\}=\{\delta_i\}$, alimentada por el mismo codificador que las claves; la Prop 16
**hipotetiza** $N=C_{i^\star}$; la Prop 15(i) **es** la identidad $N\wedge C_{i^\star}=0$,
cierta sólo porque coinciden. Reetiquetar cuál miembro de una misma familia de one-hots se
llama «la necesidad» y cuáles «las condiciones» no cambia ningún símbolo de esas pruebas.

**Sobrevive — Observaciones 5, 5bis, 4, 3; la covarianza del Apéndice C** (ahora
$\partial b/\partial C=(1/T)\mathrm{Cov}_w(V,N)$); **Observaciones 9/10/11/11bis; K.3.** $V$
nunca sale de la ranura Value, así que toda asimetría de esa ranura se preserva.

**Neto: M3 rompe dos definiciones y una tabla interpretativa. Rompe cero teoremas.**

### M4 — Q←C, K←V, Val←N

Re-originado completo **más** la movida de la ranura Value. Rompe la Proposición 1 y toda
L.3/L.4 (igual que M2, la tabla de reglas vuelve a caer en la ranura Key); la Definición 1;
la Definición 2 / Observación 1 (lema $(N\cdot C)/V$); NUCLEO §0; las filas del Apéndice C;
la Observación 4 y el argumento del «repertorio fijo»; la Observación 5bis tal como está
escrita. Sobrevive el mismo conjunto de ranura que en M2, más todo §3/§4.

Lectura social: $b=\sum w_iN_i$ dice «la conducta es el promedio ponderado de las demandas
que el entorno te impone». Es una tesis sociológica legible —un agente puramente
heterónomo— pero borra la movida central del paper: la conducta como **ejercicio de la
capacidad del entorno**, «afín a *tool-calling*: la capacidad es del entorno, no del agente».

### M5 — Q←V, K←N, Val←C

Rompe la Definición 1 en su glosa misma ($W_v$ = «virtudes **del entorno**»): M5 vuelve la
virtud una proyección única del lado de la persona. No es reetiquetar, es reasignar **quién
es dueño de la virtud**. Rompe la Proposición 1 y su cascada (la consulta sería
$\varphi(i^\star)\in A\subset\mathbb R$ y las claves viven en $\mathbb R^m$). Rompe la
Definición 2 / Observación 1, NUCLEO §0, las filas del Apéndice C, la lectura de fijeza de
la virtud de las Observaciones 4/5, la Observación 5bis, y el Apéndice H.8 (la red de $S$
tiene nodos $\{V_a\}$; con una sola $V$ no hay red).

**El argumento tentador, y por qué falla.** M5 pone $C$ en la ranura Value, lo que evoca las
**Observaciones 10/11** —la rama saciada $V_i=cW_q^\top C_i$, $c<0$, que cierra la estabilidad rápida, la Lipschitz global de los campos,
la acotación casi segura sin condiciones—. Pero el contenido de la Observación 10 es **de ranura**: dice que la
capa rápida es campo de gradiente si y sólo si *la familia de la ranura Value es
$cW_q^\top\times$ la familia de la ranura Key*. Con $V_i=AC_i$ sale
$\mathrm{Cov}_w(V,C)=A\,\mathrm{Cov}_w(C,C)$, luego
$D_pb=(1/T)A\,\mathrm{Cov}_w(C,C)W_q$, y la simetría sobre covarianzas de rango 1
realizables fuerza $A=cW_q^\top$. Esa condición está disponible bajo **toda** biyección,
aplicada al par de familias que ocupen las dos ranuras indexadas. **M5 no gana nada
matemático de la Observación 11.**

### M6 — Q←V, K←C, Val←N

Rompe la Proposición 1 dimensional **e informacionalmente**: la consulta sería
$\varphi(i^\star)\in A$, que para un autómata binario toma a lo sumo 2 valores distintos
mientras debe seleccionar entre $m=|A|^{2r+1}=8$ claves. Ninguna condición de autodominancia
rescata eso: la consulta no puede portar información suficiente para identificar un
vecindario. Cascada a Props 15/16/17/18/21 y Corolario 6. Rompe también la Definición 1 (la
virtud pasa al agente), la conclusión de transmisión nula de la Observación 4, y la
Observación 5bis.

**Supervivencia parcial — el lema, y es lo interesante.** M6 deja $C$ en la ranura Key, así
que el denominador sigue siendo $Z(C)$: la «división por las condiciones» sobrevive
literalmente, y el numerador $\sum\exp(\langle V,C_i\rangle/T)N_i$ todavía se puede tipar
$V\cdot N$. Ver Hallazgo 3.

## Conclusión: los tres anclajes

**Matemática y ciencia social coinciden, y M1 es óptima.** Tres restricciones independientes
convergen, y cada una ancla una ranura distinta:

1. **$N$ → Query, anclada por la aridad.** $p$ es un estado único; las regiones son $R$.
   Cualquier otra asignación exige re-originar el canal de la persona en el entorno. Es la
   restricción más barata y más dura.
2. **$C$ → Key, anclada por el lema.** «$/C$» **significa** $/Z(C)$, y $Z$ es función de la
   familia de claves. Sólo M1 y M6 lo preservan.
3. **$V$ → Value, anclada por la Proposición 1 y las Observaciones 5/5bis.** La salida del
   autómata es la salida de la regla, luego la tabla de reglas debe ser lo que se suma.

Socialmente, las mismas tres: la persona es una y el mundo es muchos; las condiciones del
mundo son lo que normaliza lo disponible; y lo que el agente **hace** es ejercer una
capacidad que el entorno posee.

La única casi-simetría genuina es **M3** ($N\leftrightarrow C$), y en su forma fuerte: **no
rompe ningún teorema numerado**. Lo que la excluye es el compromiso de modelado de que la
persona es el lado que consulta —un compromiso lewiniano ($B=f(P,E)$, con $P$ leyendo $E$)—,
**no un teorema**.

## Hallazgos sobre el paper

**Hallazgo 1 — la Proposición 1 no satisface la restricción dimensional de la Definición 1,
y las salvedades del Apéndice F.1 lo omiten. VERIFICADO en esta sesión.** La Definición 1
pide $W_k,W_v\in\mathbb R^{d\times d_e}$ —claves y virtudes comparten un codominio
$\mathbb R^d$, con $d=d_p$—. La Proposición 1 instancia $C_i=\delta_i\in\mathbb R^m$ y
$V_i:=\varphi(i)\in A\subset\mathbb R$: dimensión de clave $m$, de virtud $1$. El Apéndice
F.1 lista exactamente «dos salvedades» —reemplazo en vez de residual, y autodominancia de
Gram— y **no** lista el desdoblamiento dimensional. Importa aquí en concreto: ese
desdoblamiento es el mecanismo por el que mueren M2/M4/M5/M6, de modo que **el argumento más
fuerte del paper a favor de su propia asignación de la ranura Value descansa en una
hipótesis que nunca enuncia**. El arreglo es chico y además coincide con la convención
estándar de *transformers*, donde la dimensión de valor es independiente: dejar
$W_v\in\mathbb R^{d_v\times d_e}$ con $d_v=d_p$, desacoplada de $d$.

**Hallazgo 2 — la consulta de la Proposición 1 es una *condición*, no una *necesidad*, y eso
no se reconcilia.** §2.3 dice que la tabla de reglas es «$V$ indexada por las
**condiciones-vecindario**», luego los vecindarios son $C$. La Proposición 1 pone entonces
$N=\delta_{i^\star}$ con $i^\star$ el vecindario **actual** de la celda: un elemento de la
familia $\{C_i\}$. La Proposición 16 lo vuelve hipótesis; la Proposición 15(i) es su
consecuencia. La reconciliación está implícita en «la codificación configuración →
embeddings que alimenta las consultas **y** claves» —un codificador para ambas— pero la
lectura social que fuerza, «la necesidad de la persona es coincidir con su propia situación
actual», no se enuncia nunca. **Dos consecuencias**: (a) el puente con autómatas **no** puede
citarse como evidencia de que necesidad y condición ocupan roles distinguibles; (b)
cualquier afirmación futura de que la asignación $N$/$C$ está forzada debe venir del
origen de la Definición 1 o de Lewin, **nunca** de la Proposición 1.

**Hallazgo 3 — el lema $(V\cdot N)/C$ subdetermina el corte $V$/$N$.** La convención de la
Definición 2 fija sólo que el denominador es $Z$ de la familia de claves, o sea $C$ → Key.
Cuál de $V$ y $N$ es el contenido agregado y cuál la consulta lo decide la **prosa**, no la
notación. M6 conserva $/Z(C)$ intacto y todavía se puede tipar $V\cdot N$ significando la
agregación opuesta. La defensa del paper —que el ingenuo $(V\cdot Q)/K$ es dimensionalmente
incoherente— protege correctamente el rol de $C$ y no dice nada del rol $V$/$N$. No es un
error: es un límite no enunciado de cuánto restringe la historia de origen.

**Hallazgo 4 — la Observación 5 se usa para licenciar una afirmación que presupone.** La
Observación 5 prueba $\nabla_{W_v}\mathcal F=0$ porque $Z$ no contiene $W_v$. Eso es un hecho
sobre *la matriz que ocupe la ranura Value*. §2.1, la Observación 4 y el Apéndice H.8 lo usan
después para concluir que el **repertorio de virtudes** es fijo, y de ahí que «todo el cambio
de $S$ es selección pura». La inferencia es válida **dado** el asignamiento $V$ → Value, que
es una decisión de modelado. No es circular —la Proposición 1 da apoyo independiente— pero
tal como está escrito, la fijeza del repertorio se lee como propiedad derivada cuando es
consecuencia de una decisión de nombres más la Proposición 1. Merece una oración.

**Hallazgo 5 — el cierre de las Observaciones 10/11 es de ranura y debería etiquetarse
así.** La estructura de gradiente de la rama saciada se sigue de «familia de la ranura Value
$=cW_q^\top\times$ familia de la ranura Key», no de nada específico sobre virtud o condición.
Enunciarlo así volvería obvio que **el régimen mejor comportado de todo el paper es aquel en
que la distinción $V$/$C$ colapsa** —hecho real y reportable sobre la teoría, y también la
razón por la que ninguna biyección alternativa puede reclamar la Observación 11 como apoyo—.

## No-hallazgos: verificados y correctos

$\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ — derivación verificada.
$\mathrm{tr}\,\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$ bajo $W_v=W_k$ — verificada.
$D_pb=(1/T)\mathrm{Cov}_w(V,C)W_q$ (Observación 9) — verificada; el $W_q$ final es
$\partial N/\partial p$. El umbral de K.3, $T>\|W_q\|\|W_k\|\|W_v\|R_E^2$, es simétrico en
$W_k,W_v$ — la evidencia más limpia de que el cierre de la estabilidad rápida en régimen amortiguado es
enteramente ciego al etiquetado $C$/$V$.

## Qué se aplicó al paper y qué no (2026-09-04)

**Aplicado.**
- **Hallazgo 1**, en la raíz: la Definición 1 ahora declara
  $W_v\in\mathbb R^{d_v\times d_e}$ con $d_v=d_p$, y dice explícitamente que la dimensión
  de comparación $d$ y la de valor $d_v$ son **independientes** —como en un *transformer*
  estándar—, señalando que no coinciden en la Proposición 1. El Apéndice F.1 pasó de «dos
  salvedades» a **tres**, con el desdoblamiento dimensional como la segunda y con la razón
  por la que importa (es lo que fuerza que la tabla de reglas ocupe la ranura de valor).
  Verificado que el paper no tenía ningún otro sitio con $d=d_p$, y que el cambio no rompe
  nada: la atadura $V_i=cW_q^\top C_i$ tipa mejor que antes
  ($W_q^\top:\mathbb R^d\to\mathbb R^{d_p}=\mathbb R^{d_v}$), y
  $D_pb=(1/T)\mathrm{Cov}_w(V,C)W_q$ da $(d_v\times d)(d\times d_p)$.
- **Hallazgo 2**, como párrafo propio tras la Proposición 1: la consulta es un miembro de la
  familia de claves, el puente **no** distingue necesidad de condición, y quien quiera
  argumentar que esa asignación está forzada debe apoyarse en la Definición 1 o en Lewin, no
  en el puente. Lo que el puente sí fuerza es la ranura de virtud.
- **Hallazgo 5**, en §K: la atadura de la rama saciada dice que la familia que se agrega es
  $cW_q^\top$ por la familia contra la que se compara, o sea que **el régimen mejor
  comportado del marco es aquel en que la distinción virtud/condición colapsa** — y por eso
  su buen comportamiento no puede citarse a favor de ninguna asignación de esos dos roles.

**Deliberadamente NO aplicado**, y por qué:
- **Hallazgo 3** (el lema subdetermina el corte $V$/$N$) no es un error sino un límite no
  enunciado de cuánto restringe la historia de origen. El Hallazgo 2, ya aplicado, cubre la
  consecuencia práctica —de dónde puede venir el anclaje y de dónde no—. Agregar una
  salvedad más sería exactamente el *caveat sprawl* que el STYLE_GUIDE §IX prohíbe.
- **Hallazgo 4** (la Observación 5 licencia la fijeza del repertorio de virtudes) es un
  matiz de presentación, no una circularidad: la propia auditoría concluye que la
  Proposición 1 da apoyo independiente a la asignación. Queda registrado acá por si alguna
  vez se reescribe §2.1, no como deuda.
