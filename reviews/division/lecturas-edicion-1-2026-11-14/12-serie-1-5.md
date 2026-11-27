# 12 — Serie, volúmenes 1 a 5 (lectura en orden)

Lector: tramo 12, en los dos papeles del README. Leí los cinco volúmenes enteros y en orden. Comparé cada fila
de «En el paper» con el enunciado citado del paper, buscado por id, y con su fila del Apéndice O
(`manuscript/paper.md` 6407–6520). Rehice a mano o con un script corto todas las cuentas de los ejemplos.

## Cuentas de los ejemplos: todas verificadas

- **Vol. 1.** Zenón ($c=1,\gamma=\tfrac12$): a 4 m/s da $u=3$, 100 s; a 6 m/s da $u=4$, 50 s. Reina Roja
  ($c=-5,\gamma=2$): a 4 m/s da $u=3$; a 6 m/s da $u=7$ y $\dot s=+1$; a 3 m/s da $u=1$ y $\dot s=-2$.
  $\hat\gamma$ da $\tfrac12$ y $2$. Pasar a km/h da $0{,}5\cdot3{,}6=1{,}8$, y $0{,}5\cdot4=2$. Correctas.
- **Vol. 2.** $0{,}9^{10}=0{,}349$ y $1{,}1^{10}=2{,}594$. El punto de asiento es $v=2/(1-\gamma)=4$, con $u=3$.
  La desviación va $(1,0)\to(0,\gamma)\to(\gamma,0)$. La tabla da $\sqrt{0{,}5}=0{,}71$ y $\sqrt2=1{,}41$.
  El *glider* toca 22 celdas (calculado), como dice §2.3 del paper. Correctas.
- **Vol. 3.** $c^*=1-0{,}5/1{,}5=2/3$, y con $a=0{,}4$ sale $c^*=-0{,}25$. En $c^*$ el multiplicador es
  $1+h(d-a)$, así que la condición es $0<h(a-d)<2$. Con el reloj, $(3,2)\to(6,4)$. Correctas.
- **Vol. 4.** Verifiqué $J$, $\operatorname{tr}J$ y $\det J=2/\Delta$ en forma simbólica. La tabla con
  $\alpha=-\tfrac12$ da las trazas 0,80, 0,1875, 0 y −0,158. El período es $2\pi/\sqrt{2/1{,}75}=5{,}877$.
  Las distancias en $s=20$, con `expm`, son $3{,}4\cdot10^{-4}$, 0,165 y 7,13. El ciclo va de 0,961 a 1,391.
  El juego del vol. 2 da $\operatorname{tr}J=5$. Correctas.
- **Vol. 5.** Con $\beta=0{,}5$ sale $S_J=0{,}4I$. Con $\beta=1{,}5$, $S_J$ tiene autovalores $\pm0{,}404$,
  $\lVert A\rVert=1{,}143$ y $\omega=1{,}069$. La tabla de $\omega$ da 1,41, 1,89 y 7,07, con $\rho=0{,}66$
  y $0{,}98$. El ejemplo da $\det J^{\mathrm{full}}=-0{,}125\cdot0{,}3125\cdot1{,}25=-0{,}049$. Los testigos de
  Prop. 8 dan $\operatorname{tr}J=0{,}5$, y con $(-1{,}1;\,0{,}9)$ dan $\operatorname{tr}J=0$. Correctas.

## Hallazgos

| gravedad | dónde | qué dice | qué está mal | evidencia |
|---|---|---|---|---|
| media | vol. 5:98–99 (y Prop. 8 / K.24, paper 3836, K.24) | «La Reina Roja del volumen 1 … que en este juego es $\beta>1$» | Leer $\gamma=\beta$ vale por la Proposición 3(iv) sólo con $a=1$: la persona traslada el esfuerzo uno a uno. El testigo «escalar sin rotacional» usa $\alpha=0$, fuera de esa hipótesis. La identificación es una elección del modelo, y ningún resultado la sostiene. Lo mismo vale para la Prop. 8 del paper. | Prop. 3(iv), paper ~625: «Si la persona traslada uno a uno el esfuerzo observado ($a = 1$) … $\gamma = c$». K.24: «$\alpha_{\text{fast}}=0,\beta_{\text{fast}}=3/2$ da $\gamma=\beta_{\text{fast}}$». |
| media | vol. 3:76–78 (Resultado 2) | «deja de ser estable exactamente cuando el cociente $R_0=a/d$ supera 1» | Es cierto para la ecuación continua. Pero el volumen mide la estabilidad por pasos (§4, factor $1+h(a-d)$). Con pasos, el estado sin cultura también es inestable si $h(d-a)>2$, aun con $R_0<1$: con $a=0{,}5$, $d=3$ y $h=1$ el factor es $-1{,}5$. La Obs. 21 sólo dice «el multiplicador … supera 1 syss $R_0>1$», no «deja de ser estable exactamente». | Obs. 21, paper 880–888. Cuenta propia. |
| media | vol. 3:93–97, 102 | «Una cuenta apresurada compararía la diferencia $a-d$ con 1» / «hay que dividir, no restar» | El ejemplo pelea contra un hombre de paja. El umbral real de la diferencia es $a-d=0$, que equivale a $R_0=1$, y su signo tampoco cambia con el reloj. Nadie compara $a-d$ con 1. La moraleja «dividir, no restar» es falsa así dicha: restar y comparar con 0 da la misma frontera. | Vol. 3:90: «Ese factor cruza 1 en $a=d$». Obs. 21: «mueve la diferencia $a-m$» (el valor, no el signo). |
| media | vol. 4:12–13, 116–117, 136–137 | «la respuesta es una de tres: … giran para siempre» | El giro perpetuo es la frontera de medida cero entre converger y escapar, y cualquier perturbación fuera de la familia lo destruye. El paper lo dice en el mismo enunciado que el volumen cita, pero el volumen calla esa salvedad. El lector lee tres destinos de igual rango. | Prop. 9(iv), paper ~3930: «régimen de **medida cero** … no es un régimen genérico». |
| media | vol. 5:168–172 (Resultado 5) | «Tómese un juego general … la misma observación es compatible con $A=0$ y con $A\neq0$» | Cae una hipótesis de la Obs. 6: $G\neq0$. Con $G=0$, $A\equiv0$ para todo $K$, y la conclusión es falsa. §8 (línea 200) enumera dos condiciones, pero no ésta. | Obs. 6, paper 4087–4100: «con $G\neq0$ … si $G=0$ entonces $A\equiv0$ para todo $K$». |
| media | vol. 2:64–67 (y paper 552) | «Leído así, el umbral $\lvert\lambda\rvert=1$ es ese cuasi-equilibrio» | En Lewin (1947), el cuasi-equilibrio estacionario es un nivel que las fuerzas restituyen: lo sostiene un gradiente de fuerzas que crece con la distancia al nivel. Eso es estabilidad, $\rho<1$ alrededor de un punto no degenerado (vol. 2 §7, primera lectura), no el filo neutro $\lvert\lambda\rvert=1$. Sin verificar contra el texto de Lewin: el hallazgo sale de cómo se lee habitualmente la fuente. | Vol. 2:169: «$\rho<1$ es seguir siendo uno mismo». Paper §4.1 (552), prosa sin número. |
| media | vol. 1:129–131 | «Con $\hat\gamma<1$, correr más mejora la brecha. Con $\hat\gamma>1$, la empeora» | Afirma con certeza a partir de un estimador con ruido y sesgo de curvatura. Ninguna fila lo respalda en esa forma. El Cor. 8 sólo da el lado con probabilidad, tras repetir, y si el margen supera $M\Delta v$. | Cor. 8, paper 456–466. El vol. 1 mismo dice en 133–147 que hay ruido y sesgo. |
| media (recién llegado) | vol. 3:80 | «Con pasos chicos (que $h\,(a-d)$ quede por debajo de 2)» | Usa $h$ diez líneas antes de definirlo (línea 90: «con $h$ la duración del paso»). Hasta ahí el texto era continuo y no había pasos, así que el lector no puede seguir la condición del Resultado 2. | Vol. 3:61–64 (sólo $\dot c$), 90. |
| baja | vol. 3:56, 70 | «la fracción del grupo que tomó algo de la persona … dos tercios del grupo» | Cambia el objeto. En el paper, $u$ es la fracción de la **cultura del entorno** adoptada de $P$, no una fracción de los miembros. | Paper §4.6, 849–860: «la fracción de la cultura de $E$ adoptada de $P$». |
| baja | vol. 3:124–127 | «El factor … se mide como en el volumen 2: se lo desplaza un poco y se mira» | En el paper la medición es el autovalor del Jacobiano acoplado, no un desplazamiento seguido de espera. Además, $a=g\lambda_{\mathrm{cult}}$ no es un «parámetro del montaje» (línea 125): $g=\lVert b^P\rVert$ es un tamaño del campo. | Paper §4.6: «el autovalor del Jacobiano acoplado coincide con esa predicción»; $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$. |
| baja | vol. 3:46–47 | «Cuando la persona y su copia coinciden … ahí el factor vale exactamente uno» | El autovalor 1 pertenece a la dirección de consenso, donde se conserva $\beta p+\lambda'p'$, no a la diferencia. Así redactado, parece que el factor de la diferencia salta a 1. | Obs. 18, paper 2820–2835. |
| baja | vol. 1:221 | «3, la resta obliga a la misma unidad \| §3.1 ⊢» | La fila del Apéndice O dice que elegir el 1 por la resta es «prosa, no un teorema aparte». La marca ⊢ cubre el si-y-sólo-si y el contraejemplo de signo, no esa oración (vol. 1:164–166). | Apéndice O, fila «§3, ¿está bien definido el umbral $\gamma=1$?». |
| baja | vol. 1:213 | «relativa a una meta: un entorno puede liberar para una y atrapar para otra \| Definición 4 ⊢» | La Def. 4 define $\mathcal L$ «respecto de una meta», pero no afirma esa existencia. Es una lectura, no un enunciado. | Def. 4, paper 386–397. |
| baja | vol. 1:146–147 | «la probabilidad … baja como $1/(k+1)$» | El Cor. 8 da una **cota**, $\sigma^2/((k+1)(\cdot)^2)$, no una tasa. Además cae la hipótesis de varianza acotada por $\sigma^2$. | Cor. 8, paper 456–466. |
| baja | vol. 2:159 | «Con $\rho<1$, $1-\rho$ es el margen de continuación en general» | Vale alrededor de una identidad no degenerada. Con el estado vacío, $\rho<1$ es disolverse, como dice el propio §7. «En general» choca con 171–174. | Paper §4.1, 575–580. |
| baja | vol. 4:155–157 | «Para un juego general vale una versión local con los autovalores de $J$» | Verbo de certeza sin fila. El Teorema 1 está ◐ en el Apéndice O, y el volumen lo matiza recién en la oración siguiente. | Apéndice O, fila «Teorema 1 \| ◐». |
| baja | vol. 5:145 | «Las dos cosas valen salvo en $\beta=1$ o $\alpha=-1$» | Que sea mínimo global vale siempre. Sólo la estrictez cae donde $J_{PP}$ o $J_{EE}$ es 0. | Prop. 9(vi), paper 3953–3962. |
| baja | vol. 5:174–176 | «se reconstruyen $A$ y $S_J$, y con ellas el destino» | La Prop. 10 da el estacionario clasificado por el árbol del Cor. 4 a $m=2$, y local. «El destino» en general depende del Teorema 1 (◐). | Prop. 10, paper 4109–4125. |
| baja (recién llegado) | vol. 2:61–62 | «el umbral tiene dos lados, $1$ y $-1$» | Es confuso. El umbral es uno, $\lvert\lambda\rvert=1$, y se alcanza en $\lambda=\pm1$. «Dos lados» sugiere dos regiones. | — |
| baja (recién llegado) | vol. 2:150, 157; vol. 4:117; vol. 5:75–84 | «número complejo», «$K\,q^t$», «frecuencia angular», «definida positiva» | Un lector de secundaria no conoce los complejos ni las formas cuadráticas, y las letras $K$, $q$ y $\omega$ quedan sin glosa. En el vol. 5 se pierde el hilo en §3. | — |
| baja (recién llegado) | vol. 1:137, 174, 191 | «$\xi$», «variación conjetural», «libertad negativa» | Son términos que el texto usa sin definirlos. | — |
| baja | vol. 1:75; vol. 2:35, 198; vol. 5:192 | Carroll; Carse (1986); Richardson (1960); Van Valen (1973) | Las citas no llevan identificador (ISBN o DOI). | — |
| baja | vol. 2:199–201 | «Theocharis … se sigue del mismo cálculo» | Theocharis (1960) trata la inestabilidad de Cournot con $n\ge3$ firmas y demanda lineal. Atribuirle el criterio del producto de pendientes en el duopolio es impreciso. Sin verificar contra el artículo. | — |
| baja | vol. 4:83–85 | «$\bar q_E=x_E^\ast+x_P^\ast,$ / Cada una …» | Errata: la ecuación termina en coma y el texto sigue en mayúscula. | — |

## Lo que se cumple

Las puertas («Resumen») de los cinco volúmenes prometen lo que cada uno hace. Contrasté cada fila de las
cinco tablas «En el paper» con su enunciado citado. Coinciden en objetos y en hipótesis, salvo en los casos
anotados arriba (vol. 5, Resultado 5; vol. 3, Resultado 2; la identificación $\gamma=\beta$). Ninguna marca
es más fuerte que la del Apéndice O: Def. 3–6 y 9, Obs. 2, 6, 18 y 21, Prop. 2, 3(ii), 3(i, iii–iv), 4, 6–10,
Cor. 1, 2, 7 y 8 y Lema 1 están en ⊢. Los dos «medición» (vol. 2, el *glider*; vol. 3, §4.6) son mediciones
en el paper. Los DOI verificados por forma y contenido (Lewin 1936 y 1947, Bresnahan, Lau, Forssell–Ljung,
Kiefer–Wolfowitz, Krstić–Wang, Kaldor, Pimm, Scheffer, Diekmann, Ratliff, Mazumdar, Bendixson y Balduzzi) son
los conocidos. No los resolví en línea.

**Cobertura:** leí enteros y en orden `manuscript/volumen-1` a `volumen-5`. Del paper leí §3 completo
(339–510), §4.1–§4.3 (540–700), §4.6 con Obs. 21, 23 y 24 (849–945), G.4–G.5, Obs. 18, Prop. 6, 7, 8, 9 (i–vi)
y 10, Cor. 2 y 7, Obs. 6, Def. 9, K.24 y la línea de §2.3 sobre el *glider*. Del Apéndice O leí las filas
citadas. No leí ningún `.v`, no corrí la suite ni `coqc`, y no consulté las fuentes externas.
