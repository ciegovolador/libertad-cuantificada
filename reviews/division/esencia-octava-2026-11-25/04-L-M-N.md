# Tramo 04: Apéndices L, M, N (`manuscript/paper.md` 5332–6457)

Lector del tramo 04, 2026-11-25. Palabras contadas con Python sobre el texto crudo (LaTeX incluido),
sin contar los marcadores `>` de cita. El tramo tiene **11.248** palabras: L 7.118 (L.2 2.540, L.3
2.890 con su prosa), M 1.791, N 2.339. Los números de línea son los de hoy.

## 1. Ideas del origen en el tramo

Siglas de las fuentes: **S** la sesión del 07-02, **B** el primer borrador del 07-02, **Y** la síntesis
del 07-03 (`ae06e4f`). Las líneas de Y son las de `git show ae06e4f:manuscript/paper.md`.

**Seguir jugando, ⟨/s⟩ y las conductas alcanzables (Y 129–141): fortalecida, pero enterrada.** Y dice
que maximizar las conductas alcanzables es mantenerse en el juego. La Observación 13 (5871) lo vuelve
exacto: el techo de un paso es $\ln\#\{V_i\}$, y $\mathfrak{E}$ separa «certeza sin muerte» de
⟨/s⟩. Es la forma más precisa de esa raíz en todo el paper. Vive detrás de Kantorovich y de la
bisimulación, y la *Lectura* de 5903 es la única frase del tramo que dice «sigue jugando».

**La entropía no es la complejidad (Y 430–440): transformada.** Y advertía que más entropía no es
más libre. Hoy la tabla $(H(w),d)$ (5911) lo dice mejor: $H(w)$ lee el foco, $d$ las consecuencias, y
son independientes por la Definición 1. La Observación 12 agrega que $H(w)$ y el grado 2 colapsan
juntos. La métrica «entropía de atención» de S §4 llega aquí como teorema.

**Los tres «unos» (Y 374–383): conservada, con alcance.** N.7 (6349) los lee como la misma frontera a
tres escalas, ahora restringida a la rama $\gamma\ge0$ y a $\Lambda$ hiperbólico. Agrega $\kappa_0=0$
como cuarta lectura no probada. La percolación y el umbral crítico de Y 465–468 sobreviven en N.7
como analogía sin desarrollar (percolación explosiva).

**Las dos rutas de la inferencia activa = las dos libertades (Y 442–459): transformada.** Y ataba
acción a $1-\gamma$ y percepción a $|\lambda|$. N.10 (6376) estudia la región factible de
$(1-\gamma,|\lambda|)$ y muestra dos instancias que atan los ejes. La Observación 14 (6142) prueba
que el marco solo no los ata. La raíz quedó como pregunta abierta, bien planteada.

**El juego adversarial con autodestilación (S §3.3–3.4) y descongelar–mover–recongelar (S §3.6):
enterrada en N.1(b).** «Las copias lentas vivas sobre el par» (6288) son la identidad $\lambda'$ y
la norma $\mu'$ que se autodestilan. Es justo la pieza que recongelar necesita (cuerpo, 898–903). N.1
la deja abierta sin decir que es esa raíz.

**La GAN lewiniana (S §3.3): transformada.** Lo adversarial es hoy la parte antisimétrica $A$ del
Jacobiano del juego de reglas (L.2). La Reina Roja migró de «$\gamma>1$, correr para quedarse» (B §3)
a un espectro complejo (Definición 9). El Corolario 4(iii) conserva la Reina Roja del origen sin
nombrarla: «escalada monótona sin rotación».

**El autómata con el patrón como persona (Y 277–286): ausente del tramo.** M.4 usa «$S=$ regla,
$C=$ forma», y N.3 (6333) pregunta si la dinámica lleva la forma $C$ a una forma-meta y la retiene.
Esa es la pregunta del patrón que sigue siendo él mismo, el *glider* de §1, sin nombrarla. Además,
N.3 reusa «alcanzabilidad», que en B §3 era la curva de reacción bajo la diagonal: otra cosa.

**La irreducibilidad como no-introspección (Y 299–304): fuera del tramo.** Su hogar es F.5 (1966).
N.5 (6340) toma el peldaño Turing-completo hacia Gödel y no hace el puente con «se mide, no se siente».

**Lewin, la persona: cero menciones** en 11.248 palabras. La única aparición es el símbolo
$B_{\text{Lewin}}$ en un puntero (5366) que se propone cortar. En un apéndice de aparato es
aceptable; la raíz vive en el cuerpo (551, 898).

## 2. Grasa, frase por frase

### Errores encontrados (no son grasa: son falsos o apuntan mal)

1. **N.11, 6447: «(Observación 16, Apéndice L)».** La Observación 16 está en K.13 (línea 4532). Puntero
   errado.
2. **L.4, 6016: «el sándwich de Kantorovich tras la Proposición 16».** La nota sigue a la
   Proposición 17 (5788).
3. **Proposición 17(ii), 5771: «lo que queda abierto es la extensión a … trayectorias completas».** La
   Proposición 18, que viene a continuación, hace esa extensión en tablero acotado. La frase quedó
   vieja.
4. **L.4, 6068: «Falla ya en $n=5$ (no en $n=7$), porque *Majority* es USP…».** El «porque» no se
   sigue. *Majority* refuta la necesidad del umbral en $n=7$; el fallo en $n=5$ es de suficiencia, y
   lo da la LTF.
5. **L.4, 6025: «Para las 32 balanceadas-no-lineales restantes, la mitad de la explicación está
   demostrada».** Las 32 son las que sobreviven; el Corolario 6 explica las 24 que fallan. El referente
   está cruzado.
6. **Apéndice M, 6075–6076: «sus identificaciones candidatas son conjeturas».** M.3 no identifica nada:
   lo niega dos veces y la Observación 15 lo refuta. La Observación 15 (6188) habla de «la identidad
   conjeturada arriba», y arriba dice «no se afirma aquí».
7. **Para el tramo 01:** la fila de $\kappa$ en el Apéndice A (1300) dice «propuesta, no demostrada».
   La Definición 11, las Proposiciones 19–20, el Corolario 5 y la Observación 15 son ⊢ (Apéndice O,
   6500–6545).
8. **Proposición 15, 5679: «esa suma pesada de bivectores unitarios acota la métrica de Kantorovich».**
   Es cierto sólo hasta la constante $d_{\max}\sqrt{m-1}$, que el texto no da. La reescritura dice
   «hasta constante».

### Texto sobre el texto, historia, calificación y punteros

- 5366: frase cuyo único contenido es un puntero al Apéndice A. Los nombres $B_{\text{val}}$,
  $B_{\text{game}}$, $B_{\text{Lewin}}$ ni aparecen en L.1.
- 5439: «(sobre el homónimo $H$, ver Apéndice A)» interrumpe el enunciado de la Proposición 11
  (STYLE_GUIDE §IX). Apéndice A ya lo resuelve (fila $H$, 1275).
- 5517–5520: «Ensamblaje directo… sin insumos nuevos»: calificación. La exclusión de ramas repite la
  demostración.
- 5669–5680: repite la entrada de L.3 (5652–5655), que ya dice «cada término queda cuantizado, y lo
  que se apaga es su peso».
- 5768–5773: historia del proceso («que el Apéndice N (ítem 2) dejaba abierta») y frase vieja (error 3).
- 5792–5797: «No es una coincidencia de notación… no por coincidencia sino porque»: dos calificaciones
  para una sola afirmación.
- 5878–5879: «igual que el Apéndice M marca su acoplamiento de Clifford como capa propuesta»: texto
  sobre otro apéndice, dentro de un enunciado. 5887: «exacta, no sólo citada». 5888: «El punto que
  esto agrega».
- 5918–5924: descarga que nadie pidió sobre GATr. Su hogar es §6, ítem 5 (1108–1113).
- 5992: «Se enuncian acá porque el puente las hace visibles desde la atención»: texto sobre el texto.
- 5997–5999 y 6051–6053: verificación numérica a $n=3,9,15$ de un corolario mecanizado en general $n$.
  La segunda repite lo que ya dice la primera.

### Repeticiones, con sus hipótesis (para cruzar tramos)

- **La refutación de la recíproca del Corolario 6**: L.4 (6057–6069) y N.11 (6417–6451), casi con las
  mismas cifras. Hipótesis: LTF balanceada, $n=5$, pesos $(8,27,58,8,23)$; Ejemplo 3.3, $n=11$;
  $\rho\in(0,1)$ por el puente. N.11 tiene datos que L.4 no tiene: coeficientes y tramos del Ejemplo
  3.3, el certificado en $x=(1,1,-1,1,1)$, $\rho=1/100$, Parseval, el alcance Coq.
- **$B_A$ y $b^P\wedge b^E$ no se identifican**: dicho en L (5338), M.3 (6159–6165, 6193–6199),
  Observación 15 y Corolario 5 (6220). Hipótesis: espacios distintos; ninguna relación probada sólo en
  el caso lineal-cuadrático.
- **Estado de la estabilidad rápida**: §5.1 (1040–1047), tabla K.4, N.1(b). Hipótesis: Proposición 24 con
  un jugador, $W_q$ invertible, regiones admisibles, salvo el borde semidefinido; Proposición 25 con
  acoplamiento recíproco y copias congeladas. Abierto: canal no lineal, no recíproco, copias vivas.
- **Alcance de la Proposición 18** ($N=\infty$; equivalencia con Ferns, Panangaden y Precup): en su
  enunciado (5819–5821) y en N.2 (6329–6332).
- **SGA de Balduzzi**: N.9 y H.1 (2268, 2276, 2468–2470), donde ya consta «queda abierto».
- **«Más libertad-de-meta va con más margen de continuación»**: resumen (con paso chico, primera instancia
  *softmax* medida), §4.2 (caso lineal, Corolario 1), N.10 (instrumento J, $R_0>1$). Es la misma
  afirmación en tres regímenes; el tramo 00 debería mirar que cada copia lleve el suyo.
- **Ejes independientes por no especificación**: Observación 14, cuerpo 348 y 1078, N.10 (6382–6384).
  Hipótesis: fuera del caso lineal $a=1$.

### Punteros: párrafos con más de tres

N.1(b) (6278–6291) lleva once punteros en catorce líneas. N.10 lleva nueve. La Proposición 11 lleva
siete dentro del enunciado, pero ahí cada uno nombra una hipótesis y se queda.

## 3. Propuestas de corte

Cada «otro hogar» se verificó con grep el 2026-11-25. Las palabras «hoy → después» cuentan sólo el
pasaje tocado.

| # | Línea | Texto de hoy (≤15 palabras) | Hoy → después | Otro hogar de lo que sale |
|---|---|---|---|---|
| 1 | 5366 | «(Ver Apéndice A — tabla de símbolos — para la distinción entre…» | 18 → 0 | Apéndice A, fila Cl (1302) |
| 2 | 5439 | «(sobre el homónimo $H$, ver Apéndice A)» | 7 → 0 | Apéndice A, fila $H$ (1275) |
| 3 | 5517 | «Las cinco ramas son mutuamente excluyentes y agotan…» | 47 → 9 | la demostración, 5522–5526 |
| 4 | 5669 | «Por lo tanto la Proposición 1 —el puente exacto…» | 172 → 56 | entrada de L.3, 5652–5655 |
| 5 | 5768 | «Esto cierra, para este mapa concreto, la métrica de bisimulación plena…» | 77 → 0 | N.2; Proposición 18 |
| 6 | 5788 | «Nota (la métrica de Kantorovich está sandwicheada por la masa…» | 107 → 52 | — (reescritura) |
| 7 | 5878, 5887–5888 | «igual que el Apéndice M marca…»; «no sólo citada»; «El punto que esto agrega» | 30 → 6 | — |
| 8 | 5903 | «*Lectura.* Con $\mathfrak{E}>0$ el jugador no está en un estado absorbente…» | 22 → 36 | **se agrega** la raíz |
| 9 | 5918 | «Qué queda abierto (L.1–L.3). Lo anterior son isomorfismos…» | 95 → 37 | §6, ítem 5 (1108–1113) |
| 10 | 5992, 5997, 6051 | «Se enuncian acá porque…»; «Hay además verificación numérica…»; «La demostración nunca usa $n=3$…» | 101 → 39 | Apéndice O |
| 11 | 6025 | «Para las 32 balanceadas-no-lineales restantes, la mitad de la explicación…» | 12 → 23 | — (corrige el error 5) |
| 12 | 6057–6069 | «La dirección contraria —irreducible por coordenada ⇒ sobrevive— está refutada…» | 168 → 303 | recibe lo de N.11 |
| 13 | 6411–6457 | N.11 entero | 626 → 128 | L.4 (propuesta 12) |
| 14 | 6074 | «Este apéndice es una propuesta, y ningún resultado de §2–§5…» | 44 → 27 | — (corrige el error 6) |
| 15 | 6151–6156 | «No es que la relación entre $\langle\kappa\rangle_0$ y $\gamma$ sea difícil de probar…» | 73 → 35 | — |
| 16 | 6158, 6193 | «Grado 2, $b^P\wedge b^E$…» y «Por qué no hay identificación canónica…» | 195 → 86 | se funden en uno |
| 17 | 6188, 6190 | «la identidad conjeturada arriba»; «Esto cierra, en sentido negativo…» | 26 → 8 | primera frase de la Obs. 15 |
| 18 | 6217, 6239, 6243 | «Es consistente con que la Reina Roja…»; «Es el observable concreto…»; «El Corolario 5 y la Proposición 20 conectan…» | 145 → 47 | Proposición 9(iv) |
| 19 | 6278–6291 | N.1(b) | 221 → 140 | §5.1 (1040–1047), K.13 (1000, 4869) |
| 20 | 6307 | «que sobre $F$ no lo hay y en la Proposición 9…» | 13 → 7 | la misma N.1(c), 6301–6302 |
| 21 | 6324–6332 | N.2 | 135 → 68 | Proposición 18, 5819–5821 |
| 22 | 6363 | «Aviso de homónimo: ese "espacio-J", sobre activaciones, no es el…» | 23 → 13 | — |
| 23 | 6371–6375 | N.9 | 59 → 25 | H.1 (2268, 2276) |
| 24 | 6393–6410 | prosa de N.10 tras la tabla | 213 → 120 | la tabla, 6388–6391; §4.4, §4.6 |
| 25 | 6333 | N.3, se agrega una cláusula | 0 → 12 | **se agrega** la raíz |

**Total del tramo: 2.629 → 1.277 palabras en los pasajes tocados, −1.352.** El tramo pasa de 11.248 a
9.896. Ningún resultado numerado se borra ni se renumera (STYLE_GUIDE §XIII); ningún ítem de N cambia
de número.

### Reescrituras enteras

**4 (Proposición 15, tras el enunciado):** «Por lo tanto la Proposición 1 vive entera en el grado 0:
generalizar a Clifford no cambia el límite duro. Lo que se anula con $T\to0$ es la suma de esos
bivectores unitarios pesada por los pesos de los errores (Observación 12), y esa suma acota, hasta
constante, la métrica de Kantorovich de la Proposición 17.»

**6 (nota de Kantorovich):** «**Nota (la masa fuera de blanco sandwichea a Kantorovich).** Con
$d_{\min}:=\min_{i\neq i^\star}d_V(V_i,V_{i^\star})$,
$d_{\min}(1-w_{i^\star}(T))\le\mathcal K(T)\le d_{\max}(1-w_{i^\star}(T))$, pues cada
$d_V(V_i,V_{i^\star})$ con $i\neq i^\star$ cae en $[d_{\min},d_{\max}]$. La entropía, el grado 2
agregado (Observación 12) y la distancia de Kantorovich son funcionales de la misma cola
$1-w_{i^\star}(T)$, cada uno con su constante.»

**7 (Observación 13):** borrar el inciso «igual que el Apéndice M… no reemplazo», dejar «lo que hace
**exacta** la cota» y abrir la frase siguiente con «$H(w)\to0$…».

**8 (*Lectura* de la Observación 13):** «*Lectura.* Es la forma de un paso de «seguir jugando»:
mantener abiertas las conductas alcanzables. Con $\mathfrak{E}>0$ el jugador no está en un estado
absorbente: sigue jugando, en el sentido de §4.4. La recíproca no vale.»

**9:** «**Qué queda abierto (L.1–L.3).** Lo anterior son isomorfismos y cancelaciones exactas, no una
dinámica. Falta un flujo lento sobre el grado 2 mismo, o una valencia multivector que alimente la
conducta $b$ y no sólo la decore.»

**10:** cortar «Se enuncian acá porque el puente las hace visibles desde la atención.». Reemplazar
5997–5999 por «Material suplementario la verifica numéricamente a $n=3$ y a $n=9$, con la Regla 110.».
Reemplazar 6051–6055 por «En la mecanización el corolario vale en general $n$ y para cualquier
coordenada de separación (Apéndice O); la instancia Regla 30, $T=2$, está completa aparte.».

**11:** «De las 56 balanceadas no lineales, 32 sobreviven y 24 fallan. La mitad de la explicación, la
de las que fallan, está demostrada:»

**12 (L.4, cierre; recibe lo que sale de N.11).** Tres párrafos:

> La dirección contraria —**irreducible por coordenada $\Rightarrow$ sobrevive**— está **refutada**,
> y con ella la lectura por influencia total $I[f]=\sum_S|S|\,\hat f(S)^2$, en las dos direcciones. Que
> el nivel de Fourier promedio sea $I[f]$ es Parseval (O'Donnell, 2014): el espectro de una función a
> valores $\pm1$ es una distribución de probabilidad. En $n=3$ el criterio vale sin excepción, sobre
> las $56$ balanceadas no lineales y para todo $T>0$. Las $24$ de nivel promedio $2{,}0$ son separables
> por coordenada; de las $32$ de nivel $1{,}5$ ninguna lo es, para ninguna coordenada. La media no
> ponderada sobre el soporte del espectro da el mismo censo, así que los conteos no arbitran entre las
> dos lecturas: arbitra Parseval.
>
> **No es suficiente**, ya en $n=5$. La función umbral lineal (LTF, *linear threshold function*: el
> signo de una suma pesada de los bits) balanceada de pesos $(8,27,58,8,23)$ es no lineal (grado $5$),
> irreducible por coordenada y de $I[f]=11/8<2$, y no sobrevive. Su espectro de grado uno es
> $(1,1,7,1,1)/8$: al enfriar, el operador de ruido la lee como un dictador sobre $x_3$. En
> $x=(1,1,-1,1,1)$ y $\rho=1/100$ vale $f(x)=+1$ y $(T_\rho f)(x)<0$, con certificado exacto (Material
> suplementario). El contraejemplo publicado es mayor: el Ejemplo 3.3 de Weinberger y Shayevitz, una
> LTF balanceada en $n=11$ de pesos $(13,43,67,67,67,117,153,165,165,179,179)$, $\rho$-SP sólo en
> $[0;0{,}312]\cup(0{,}544;1]$. Es monótona, luego no separable: $f=x_i\cdot g$ monótona en $x_i$
> obliga $g\equiv1$.
>
> **Tampoco es necesaria:** *Majority* es USP para todo $n$ impar (su Teorema 3.5), con
> $I[\mathrm{Maj}_7]=2{,}1875$ e $I[\mathrm{Maj}_9]=2{,}4609$. Como $I[\mathrm{Maj}_5]=1{,}875<2$, esa
> familia refuta la necesidad recién en $n=7$; la LTF de $n=5$ es el primer contraejemplo. Lo refutado
> es el umbral, no el observable. Lo mecanizado en general $n$ es el camino de la atención a esos
> coeficientes, la covarianza de dos caracteres y la derivada discreta $D_l$ (Observación 16, Apéndice
> K.13); la identidad de Parseval no tiene archivo Coq.

La definición de *ρ-self-predicting* y USP, con el alcance «sólo $\rho\in(0,1)$ entra por este puente»,
pasa al párrafo de atribución (5989), que hoy nombra USP sin definirlo. Ese inciso suma unas 25 palabras,
ya incluidas en el total de la fila 12. Las cifras de Maj se verificaron:
$I[\mathrm{Maj}_n]=n\binom{n-1}{(n-1)/2}/2^{n-1}$ da $1{,}875$, $2{,}1875$ y $2{,}4609$.

**13 (N.11):** «11. **Qué reglas de autómata celular sobreviven el redondeo, en general.** El caso
general $n$ de la Proposición 21 y del Corolario 6 está cerrado: la pieza que lo decide es que la suma
sobre el hipercubo de un producto por coordenada factoriza (Apéndice O). La recíproca del Corolario 6
y la lectura por influencia total están refutadas (Apéndice L.4). Abierto en la literatura queda el
problema del que esto es un caso, el Problema 8.1 de Weinberger y Shayevitz (2018/19): caracterizar la
familia USP.

*Prescripción:* usar el puente de la Proposición 21(i) en la dirección **contraria**, que
es lo que ellos no tienen, e importar el instrumental de funciones booleanas (hipercontractividad, el
teorema de Kahn–Kalai–Linial, Friedgut) a la pregunta de qué puede implementar una cabeza de
atención.» Con esto el puntero de 6062 «(Apéndice N, ítem 11)» sobra.

**14 (entrada de M):** «Un vocabulario para leer la interacción de las dos conductas del juego de
§2.2: su producto de Clifford. Ningún resultado de otro apéndice lo usa como hipótesis.»

**15 (Observación 14, cierre):** «No hay relación que probar: §2 fija el campo y sus lecturas, §3 fija
aparte la curva de reacción. Un vínculo sólo podría imponerse como hipótesis adicional sobre cómo se
eligen $u(\cdot)$ y $W_v$ juntos.»

**16 (M.3, grado 2).** Antes de la Observación 15: «Grado 2, $b^P\wedge b^E$: el plano orientado de
desacuerdo entre las dos conductas, en el espacio de estados.» Después: «**Por qué no hay
identificación canónica.** $B_A$ vive en $\Lambda^2(\Theta)$, el espacio de reglas, y $b^P\wedge b^E$
en $\Lambda^2(\mathbb{R}^{d_v})$, el de estados, sin mapa canónico entre ellos. Con $d_v=m=2$ los dos
tienen dimensión $1$: un conteo, no una identificación. Que ninguna relación sobreviva está probado
sólo en el caso lineal-cuadrático (Observación 15). La parte antisimétrica de
$\Sigma=G\,\partial_\theta x^*$ (Proposición 11) sí vive en el mismo $\Lambda^2(\Theta)$ que $B_A$.»

**17:** «Ninguna de las dos lecturas produce una identidad;» y cortar la última frase de la Observación 15.

**18 (M.4):** el Corolario 5 termina en «…según se abre el ángulo entre las dos conductas.». El aviso
de vacuidad cierra en «Es el observable que le faltaba a la fila F2/F4 del Apéndice E.3 («interfaz
espacial de dos reglas»).». El cierre de M.4 queda en «Que $\kappa$ gobierne alguna dinámica —un flujo
que lo use para actualizar $p$ o $E$— queda por hacer.».

**19 (N.1(b)):** «**(b) La estabilidad rápida global, la Lipschitz global de los campos y la acotación
casi segura para la instancia *softmax* libre — global, falsa en instancias concretas; local, teorema;
con canal lineal, decidida.** El estado por régimen está en §5.1 y en la tabla del Apéndice K.4; para
dos jugadores saciados, la global falla por multiestabilidad en un abierto de parámetros, con pares
espejo forzados por encima de $T_c$ (Apéndice K.13). Quedan el campo libre **no lineal**, el
acoplamiento no recíproco, las copias lentas vivas sobre el par y calcular $J$ en un estacionario del
juego de atención real.

*Prescripción:* la teoría de operadores monótonos y métricas de Wasserstein ya
cubre la rama saciada, un entorno monótono-no-gradiente de ella (Observación 19) y, con canal lineal,
el cono disipativo (Proposición 24). Falta llevarla a canales no lineales lejos de ese entorno.»
«Pares espejo» sólo vive aquí (grep), por eso se queda. Opcional, +8 palabras: «las copias lentas
vivas sobre el par, la identidad y la norma que se autodestilan», que devuelve S §3.4.

**21 (N.2):** «2. **La métrica de bisimulación a $T>0$** para el puente de la Proposición 1. El kernel de
un paso y su extensión a trayectorias en tablero acotado están resueltos (Proposiciones 17 y 18,
Apéndice L.3), bajo la lectura de política de muestreo de la Observación 13. Abiertos: el tablero **no**
acotado ($N=\infty$) y la equivalencia formal con el operador de punto fijo de Ferns, Panangaden y
Precup (2004).»

**22 (N.8):** «Su «espacio-J» es de activaciones; el $J=S_J+A$ del Apéndice K.8 es de reglas.»

**23 (N.9):** «9. **La Reina Roja rotacional ya tiene maquinaria externa, no explotada:** el
estabilizador SGA de Balduzzi et al. (2018) y la dinámica adaptativa (Apéndice H.1).»

**24 (N.10, tras la tabla):** «Las dos atan los ejes por mecanismos distintos. En el juego saciado, la
susceptibilidad $\gamma_{\max}$ del equilibrio conjunto a un empujón constante —la pendiente de la curva
de reacción medida, §3.2— satura, y el margen de continuación del modo más lento queda acotado por el
paso (Observación 25, §4.4). En las 24 instancias la rotación es chica ($r<0{,}1$) y
$\gamma_{\max}m_G$ queda entre $0{,}9996$ y $1$. En el instrumento del Apéndice J las ata el esfuerzo
compartido (Observación 24, §4.6), y dice lo mismo que el caso lineal: **más libertad-de-meta va con
más margen de continuación**.

Sigue abierta la región factible general, que una instancia no
determina, y con ella si existe un óptimo conjunto, que aún no tiene enunciado preciso.» Sale «es
evidencia más fuerte contra la lectura de independencia…»: es argumento, no resultado.

**25 (N.3):** tras «a una forma-meta como atractor y la retiene?», agregar «—el patrón que sigue
siendo él mismo, como el *glider* de §1—». Devuelve Y 277–286 al único ítem que ya lo pregunta.

### Lo que se queda aunque parezca grasa

La entrada de L (5342–5346) dice qué cae si cae K: delimita. La frase 5368 («Por sí sola, la
Definición 10 re-etiqueta el producto interno») delimita. El paréntesis largo de la Proposición 13 sobre
estacionarios no aislados es alcance; podría pasar a la demostración, con neto cero. El párrafo de Yang
et al. (5744) es atribución con su delta (§IX-bis). El barrido de 720 combinaciones en N.1(a) sólo vive
ahí (grep) y sostiene «relocaliza, no cierra».

## 4. Peso

| Sirve a | Hoy | Después |
|---|---|---|
| la tesis (dos libertades; juego lento como su aparato: L.2, Obs. 13 y su tabla, Obs. 14, N.1, N.10) | 4.605 | 4.332 |
| el segundo hilo (L.1, L.3 sin la Obs. 13, L.4, N.2–N.4, N.11) | 4.456 | 3.721 |
| ninguno (entradas, M salvo la Obs. 14, «Qué queda abierto», N.5–N.9) | 2.187 | 1.843 |
| **total** | **11.248** | **9.896** |

El segundo hilo pierde lo que repetía, no lo que demostraba. «Ninguno» es casi todo M: un vocabulario
correcto y mecanizado, sin dinámica que lo use. Su resultado que sí sirve a la tesis es la Observación
14, que el cuerpo cita dos veces (348, 1078).

## 5. Las tres propuestas que más esencia devuelven por palabra cambiada

1. **La *Lectura* de la Observación 13 nombra la raíz (propuestas 7 y 8, 52 → 42).** «Maximizar las
   conductas alcanzables es seguir jugando» (Y 139) tiene aquí su forma exacta, y hoy no se dice.
   Catorce palabras devuelven una de las siete raíces al único teorema que la mide.
2. **La refutación de la recíproca del Corolario 6 en un solo hogar (propuestas 10–13, 907 → 493).** L.4
   la enuncia y N.11 la repite con más datos. Juntas en L.4, N.11 queda en su problema abierto. De paso
   se corrigen dos errores: el puntero a la Observación 16 y el «porque» de *Majority*.
3. **M dice una vez que no identifica (propuestas 14–18, 483 → 203).** «$B_A$ y $b^P\wedge b^E$ no
   se ligan» aparece cinco veces, y la entrada todavía llama «conjeturas» a lo que M.3 niega. El peso
   «ninguno» baja un 11 % sin tocar un resultado.

---

**Cobertura.** Leí enteros: el brief; la sesión del 07-02, el borrador del 07-02 y la síntesis del 07-03;
`manuscript/paper.md` 1–98 y 5332–6458, en orden; STYLE_GUIDE §IX, §IX-bis y §XXIII. Del resto del paper
leí sólo los pasajes que se citan como otro hogar (348, 546–553, 895–903, 1034–1048, 1106–1114,
1250–1340 por grep, 1966–1985, 2254–2262, 4532), y busqué por grep los demás. No leí el Apéndice O
entero ni los volúmenes. No corrí pruebas ni `coqc`.
