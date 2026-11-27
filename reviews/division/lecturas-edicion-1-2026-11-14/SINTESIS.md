# Síntesis de las trece lecturas (2026-11-19)

Las trece lecturas terminaron el 2026-11-19, después de dos cortes por límite de uso. Cada hallazgo alto
se verifica contra el texto vivo antes de arreglarlo; el estado va al lado. Los medios y bajos quedan
en cada archivo `NN-*.md`, y su estado se anota aquí al tratarlos.

## Altos

| # | Tramo | Hallazgo | Verificado | Estado |
|---|---|---|---|---|
| 1 | 02 | Obs. 24 llama margen a la tasa $\eta\mu(R_0-1)$, sin condición de paso; el margen de la Prop. 4 es $1-\vert1-\eta\mu(R_0-1)\vert$ | sí: `margin_inst` no tiene valor absoluto | arreglado: cuatro lemas nuevos en `TwoFreedomsJointLaw.v` (paso chico, paso grande, inestabilidad pasado 2), enunciado y filas |
| 2 | 08 | «90 y 150 son exactamente las lineales»: las lineales son 8, y 16 con sus complementos | sí, contado a mano | arreglado en F.4 y en el comentario a la Prop. 21: las 8 lineales nombradas, 16 afines |
| 3 | 09 | Corolario de H.7: la dimensión de $\mathcal V$ no impide una conjugación de los estados que no respete las virtudes | sí | arreglado: el corolario dice «que lleve virtudes a virtudes», con el contraejemplo $W_v=0$ |
| 4 | 05 | «son instancias del Teorema 1(ii)»: en 7 de 12 estacionarios $\rho_{\text{hoja}}>1$, falla la estabilidad rápida | sí: `scale_ray_no_nash_probe.json` | arreglado: sólo 5 de 12 son instancias |
| 5 | 01 | «repertorio fijo de virtudes»: en el juego acoplado las regiones se leen de $E$, que se mueve | sí: Definición 7 | arreglado en §2.1 y en la Obs. 4: transmisión $W_v\Delta e_i+\Delta W_v e_i$, cero sólo con regiones fijas y sin *weight decay* (cubre también el medio de 03 sobre el *weight decay*) |
| 6 | 03 | G.6/B.4: con $M=[[0,1],[\gamma,0]]$ sobre $(v,u)$ el autovector izquierdo es $(\sqrt\gamma,-1)$ | sí: `Jbil` es $M$ en el orden $(u,v)$, donde $(1,-\sqrt\gamma)$ es correcto | arreglado: B.4 declara el orden y escribe la brecha $u-\sqrt\gamma v$ |
| 7 | 06, 07 | Obs. 7: «syss» de estabilidad global del mapa; Coq y K.23 dan la EDO y el umbral local | sí: `Observacion7GlobalStability.v` es la EDO | arreglado: el enunciado da el criterio local del mapa ($\eta<2/s$) y la global de la EDO; y la global del mapa con $\eta L<2$, mecanizada el 2026-11-19 (`TanhResidualMapConvergence.v`: toda órbita converge, a ritmo geométrico); entre $2/L$ y $2/s$ no se decide |
| 8 | 06 | tabla de K.13 y Prop. 25 leen como probado lo que el Apéndice O marca ∅ | sí: hay demostración en prosa con teoremas clásicos, no mecanizados | arreglado: la nota de verificación nombra las cláusulas no mecanizadas; ◐ en las dos tablas; §5 nombra LaSalle |
| 9 | 07 | apertura de L: el bivector de valencia «resulta ser exactamente» $A$ | sí: el Corolario 3 vive en $\Lambda^2(\Theta)$ | arreglado: mismo objeto algebraico en otro espacio, ningún resultado los ata |
| 10 | 10 | N.10 llama $m$ a la constante que la Obs. 25 llama $\mu$ | sí; $c_G$ también estaba tomado (cocoercividad, K) | arreglado: $m_G$ en la Obs. 25, en N.10 y en su tabla, con fila en el Apéndice A |
| 11 | 04 | «Lo que usa del artículo» del juego lento no define $F$, $\lambda'$, $\mu'$, $\beta$ | sí: los define la prosa de §2.2 | arreglado en el generador: `restates` copia §2.2 entera; guarda `test_a_monograph_restates_the_prose_that_defines_its_objects` |

## Medios

Los 55 medios de las lecturas 03 a 13 están tratados abajo, en «Medios (03–13)». Los de 01 y 02 no se tratan en esa sección.

## Medios (03–13)

| tramo | hallazgo | verificado | estado |
|---|---|---|---|
| 03 | B, cuarto umbral: el rastreo de K.14 se usa sin su horizonte finito | sí: K.14 vale para $k\le t_f/\eta_s$ | arreglado: B dice el horizonte y que la contracción es del esquema de Euler; fila de K.14 en la tabla de verificación |
| 03 | C, filtro KL: la prosa enuncia unicidad y descomposición; Coq sólo prueba $\mathrm{KL}\ge0$ con dos puntos | sí: `KL2_nonneg` es lo único | arreglado: la prosa dice qué verifica Coq; la fila pasa a ◐ (también en la tabla y en TEST_SUMMARY). Cerrado el 2026-11-19: `GibbsVariationalGeneralR.v` da identidad, mínimo, descomposición y unicidad con $R$ general, borde del símplex incluido; fila ⊢ |
| 03 | Principio (c): «exacta sólo si $p=q=1$» es falso para $q=1$, $p>1$ | sí: valor medio sobre el segmento | arreglado: «puntual sólo si $q=1$», con $\nabla f(\xi)$ |
| 03 | C, cardinalidad: duplicar una opción $V_i\ne b$ no anula su valor | sí: $b'=(1-\varepsilon)b+\varepsilon V_{R+1}$ | arreglado: el valor se anula sólo si $V_{R+1}=b$; la objeción de los duplicados se recupera sólo ahí |
| 03 | Obs. 4: transmisión nula choca con el *weight decay* | sí | ya arreglado (alto 5) |
| 03 | C: tres «Verificado en Coq» sin fila; el denoiser no prueba Tweedie | sí: `diffusion_denoiser_is_attention` da sólo $\tanh(x/t)$ | arreglado: cada frase dice lo que verifica; fila ◐ nueva en O.2 con los tres archivos. Cerrado el 2026-11-19: `TweediePosteriorIsAttention.v` (la posterior es la atención, $R$ puntos, cualquier dimensión) y `VectorGiniIdentity.v` (traza = varianza = Gini, dimensión general); fila ⊢ |
| 04 | La puerta del juego lento promete el Teorema 1, que aparece mil líneas después | sí | arreglado en `monographs.py`: la puerta dice que el Teorema 1 está en K.7, mecanizado en parte, y que lo anterior arma sus piezas; «Lo que usa» trae las definiciones que cita cada enunciado (guarda nueva) |
| 04 | Regla nula: con *weight decay* sobre $W_v$ el estacionario tiene $W_v=0$ | sí: Prop. 23 toma $\theta_X=(W_q,W_k)$ | arreglado: K.3 dice que la penalización va sobre $(W_q,W_k)$ con $W_v$ fija; la Obs. 5 dice por qué ($W_v=0$ deja un autovalor $1$) |
| 04 | «el lema de comparación (Apéndice O)» se lee como mecanizado | sí: la fila de la Def. 7 dice que no | arreglado: «clásico y sin mecanizar» |
| 04 | K.2 «cierra las tres primeras hipótesis sin pendientes»; SA lineal «sin hipótesis» | sí: el campo rápido es bilineal en $(p,\theta)$; no hay fila de K.2 | arreglado: K.2 nombra lo que cierra (estabilidad rápida, Lipschitz lenta), la rápida en compactos, Borkar con sus límites; la nota de verificación apunta a la Prop. 9. Pendiente: mecanizar la reducción de K.2 a la Prop. 9 |
| 04 | Fila «Pasos constantes» de K.2 pierde el horizonte finito y la uniformidad | sí | arreglado en las dos columnas |
| 05 | K.11: «error $<10^{-10}$, 447 de 447» prueba menos de lo que sugiere | sí: corrí `k11_protocol.py` (441/2/4) | arreglado: el texto dice que la capa es afín (cociente exacto), que $G,H$ son la forma cerrada, y el desglose 441/2/4 |
| 05 | Teorema 1: el texto calla que (ii) en dimensión general no está mecanizado | sí: fila ◐ | arreglado en «Qué es y dónde se aplica»; la puerta de la monografía dice «mecanizado en parte» |
| 05 | Prop. 23(v): «la silla es forzada» a $k$ general con fila ⊢ | sí: el paso a «no es mínimo local» sólo a $k=2$ | arreglado: la fila pasa a ◐ (también en la tabla de verificación) y la demostración dice qué está mecanizado. Mecanizado el 2026-11-19: `ray_degree_law_not_a_local_min` a $k$ y $m$ generales. La fila sigue ◐ por el umbral de (v) con $m=k$, mecanizado sólo con dos regiones |
| 05 | K.9: «miles de casos aleatorios» sin script ni contraejemplo exhibido | sí: no hay script | arreglado: contraejemplo explícito ($A=-I$, $\mathrm{tr}\,J=2/3$, par con parte real $-0{,}14$, calculado); se quita la mezcla con el Teorema 1 |
| 06 | K.13, Lipschitz: atribuye el crecimiento de la derivada a la estructura residual | sí: el residual aporta $I$; con regiones fijas vale la Obs. 11(b) | arreglado: el crecimiento viene de leer las regiones del estado del otro (valencias bilineales en el par) |
| 06 | Cociente de la cota de casi-dureza: $\le0.34$, el artefacto da 0.347 | sí: `lifegpt_probe.json` | arreglado: $\le0.35$ en el paper, NUCLEO, la tabla de verificación y la nota fuente |
| 06 | $\rho$ sin dueño en $\nu=e^{-2L}\rho^2\min w^*$ | sí: el radio definido es $r_C$ | arreglado: $r_C^2$ |
| 06 | «30 % contra 0 de 11 884» sin script en el Material suplementario | sí: sólo en una nota fuente | arreglado: script nuevo `analysis/delay_sign_axis_sweep.py` (semilla fija) que da 30,1 % y 0/11 871; el paper, NUCLEO y el Material suplementario lo citan |
| 07 | K.14 presenta como teorema cerrado el Hecho 5 local que K.4 dice no importado | sí: los dos textos se contradicen | arreglado: K.4 remite al tercer teorema de K.14 como composición de Borkar y Benaïm en prosa, condicional bajo el umbral; la demostración dice que no está mecanizada |
| 07 | K.24: $\gamma=\beta_{\text{fast}}$ pediría $a=1$ por la Prop. 3(iv) | no: $\gamma=u'(v)$ es la pendiente de reacción del entorno (Def. 3), $=c$ para todo $a$; $a=1$ sólo da $\vert\lambda\vert=\sqrt{\vert\gamma\vert}$ | rechazado; aclarado en K.24 y en el vol. 5 que $\beta$ es esa pendiente |
| 07 | Prop. 7(iii-bis) sin demostración en K.18; Coq sólo $b,c>0$ | sí | arreglado: demostración de (iii-bis) en K.18, que cubre también $b,c<0$. Mecanizado el 2026-11-19 en `BendixsonBoundOptimalGauge.v`: AM-GM sin signo y el mínimo con $bc>0$ de cualquier signo |
| 07 | K.14: «constantes globales, sin restringir a compactos» en el caso lineal | sí: $\Vert g\Vert_\infty$ y $M_2$ no son finitas en todo el espacio | arreglado: Lipschitz globales, cotas en un tubo compacto alrededor de la elipse |
| 08 | «sólo 48 sobreviven» para todo $T$ sale de cinco temperaturas | sí: el script muestrea cinco $T$ | arreglado: certificado exacto por Sturm sobre $\rho\in(0,1)$ añadido a `balanced_rule_level_distribution.py` (32 no lineales + 14 lineales + 2 constantes = 48, para todo $T>0$); L.4 y N.11 lo dicen |
| 08 | F.6.1: «tres obstrucciones independientes cubren toda cabeza» | sí: (iii) es sólo claves y valores por estado | arreglado: F.6.1 nombra lo que cubren y lo que no (posición y estado, capas posteriores); la conclusión se acota a esas formas de cabeza |
| 08 | Nota F8: caos excluido en $m=2$ vale para la EDO, no para el iterado | sí: un mapa del plano puede ser caótico (F5) | arreglado: la exclusión es de la ecuación lenta, con sus hipótesis; la marca ~ vive en $m\ge3$ para la ecuación y en todo $m$ para el iterado |
| 08 | L.4: «Sólo (i) es de este trabajo»; la identidad es de libro | sí: par $\rho$-correlacionado (O'Donnell, cap. 2) | arreglado: la atribución da la identidad a O'Donnell y deja como propia la lectura del *softmax* y su mecanización |
| 08 | F.5: «teoremas independientes» y «el cuarto es consecuencia del segundo» | sí: se contradice; Wolfram es un principio | arreglado: se quita «teoremas independientes» y se dice que la irreducibilidad es un principio. La cita de Wolfram (2026) ya tiene URL en Referencias |
| 09 | J: la Obs. 23 se aplica al instrumento; su fila marca ∅ esa aplicación | sí | arreglado: J muestra por qué la curva $u^*$ está en la clase (colapso y techo) y dice que eso no está mecanizado |
| 09 | Puerta de la instancia promete $\gamma$ y $\vert\lambda\vert$ medidas | sí | arreglado: la puerta promete $R_0$ medido y el estimador validado, no las dos libertades medidas |
| 09 | «Lo que usa» de la instancia copia sólo la Obs. 21 | sí | arreglado: las piezas chicas repiten todo resultado del artículo que citan (Obs. 2, 21, 23; Prop. 2) |
| 09 | «Lo que usa» de las lecturas no copia lo que H y M usan | sí | arreglado igual; además el extractor no veía enunciados en cita anidada (Obs. 1) |
| 09 | H.4: divergencia $(1-\rho^2)^{-1/2}$ sin la rama de signo | sí: Corolario 2 | arreglado en H.4 y en la tabla de predicciones: rama $\alpha\beta>0$; la otra se enlentece |
| 09 | H.2: «es, salvo notación, la ecuación canónica», sin argumento | sí | arreglado: «tiene la forma»; dice qué es la ecuación canónica y que falta mostrar $-\bar g$ como gradiente de una aptitud de invasión |
| 09 | H.5: identidad en negrita entre $\mathfrak E$ y una complejidad no definida | sí | arreglado: queda como propuesta de lectura; «definir su complejidad» entra en lo que falta |
| 09 | H.3 y H.8 no dicen qué falta para ser resultado | sí | arreglado: las dos lo dicen; H.8 toma además la condición «regiones fijas» de la Obs. 4 |
| 09 | H.6' y H.7: lemas «demostrados» sin prueba en el paper; $d_{Ham}$ ambiguo | sí | arreglado: las dos demostraciones, cortas, dentro del lema; $d_{Ham}$ entre las palabras de soporte |
| 10 | Apéndice A promete «cada símbolo del cuerpo»; faltan $\eta$ y usos dobles | sí | arreglado: la promesa es para los objetos del marco; fila de $\eta,\eta_s$; la cabecera nombra los usos locales de $N$, $m$, $g$ y $\beta$; el 2026-11-19 la lista quedó completa ($m$ tiene tres usos, $g$ y $\beta$ dos), con su puntero. Renombrar no se hizo: $m$ aparece 32 veces en la Proposición 23 y en nombres de Coq citados; es una decisión de notación del autor |
| 10 | N.1(c): «falta exactamente $l_1$, no el cruce», y el cruce no tiene instancia | sí: K.1 | arreglado: la prescripción es hallar una instancia con cruce y ahí calcular $l_1$; igual en el cierre de K.14 |
| 10 | Glosario: Poincaré–Bendixson «tiene que caer en un ciclo» | sí: faltan conexiones y estacionarios aislados | arreglado: el glosario da la tricotomía con su hipótesis; N.1(c) dice que la Prop. 13 es de la ecuación lenta y ◐ |
| 11 | Fila de K.3: factor $K/T^2$ sin los cuadrados de las normas | sí: `opnorm2_le` acota normas al cuadrado | arreglado: $\Vert\Delta b\Vert^2\le(K/T^2)\Vert\Delta v\Vert^2$ con las normas al cuadrado, igual al factor $c$ del Lema |
| 11 | Prop. 23 ⊢ con el paso a «no es mínimo local» sin mecanizar | sí | ya arreglado (05): fila ◐ |
| 11 | O.1 no dice qué significa un ∅ dentro de una fila ⊢ | sí: en las filas que comprobé (7, 8, 16, 22, 23, 24, 25, §3.2) lo ∅ queda fuera del enunciado | arreglado: la leyenda de O.1 lo dice |
| 12 | Vol. 5 y Prop. 8: $\gamma=\beta$ fuera de $a=1$ | no: igual que el de 07, $\gamma$ es la pendiente de reacción del entorno | rechazado; el vol. 5 dice qué es $\beta$ |
| 12 | Vol. 3, Resultado 2: «exactamente cuando $R_0>1$» ignora el paso | sí: con $h(d-a)>2$ el factor es $<-1$ | arreglado: el Resultado 2 es de la ecuación continua; §4 da la condición de paso de los dos lados |
| 12 | Vol. 3: «comparar $a-d$ con 1» es un hombre de paja; «dividir, no restar» falso | sí: $a-d$ y 0 dan la misma frontera | arreglado: la diferencia da el lado, no un tamaño fijo; el umbral con escala es el que se mueve con el reloj; el cierre dice eso |
| 12 | Vol. 4: tres destinos de igual rango; el giro es de medida cero | sí: Prop. 9(iv) | arreglado: el giro es la frontera entre las dos regiones, y cualquier cambio lo rompe; la entrada dice «en el borde exacto» |
| 12 | Vol. 5, Resultado 5: falta $G\neq0$ | sí: Obs. 6 | arreglado: la hipótesis está en el enunciado, con lo que pasa sin ella |
| 12 | Vol. 2 y §4.1: el cuasi-equilibrio de Lewin no es el filo $\vert\lambda\vert=1$ | en parte: por la lectura habitual de Lewin (1947), no contra el texto | arreglado en los dos: es un nivel al que las fuerzas devuelven, la identidad sostenida de la Prop. 4 |
| 12 | Vol. 1: «con $\hat\gamma<1$ correr más mejora» con certeza | sí: el Cor. 8 da el lado sólo con probabilidad | arreglado: la regla es sobre $\gamma$; en el ejemplo $\hat\gamma=\gamma$; con errores remite al Resultado 2 |
| 12 | Vol. 3: $h$ usada antes de definirla | sí | arreglado: «medida por pasos de duración $h$» |
| 13 | Vol. 9 anuncia dos personas que «ajustan sus matrices»; la Prop. 25 mueve estados | sí | arreglado: matrices fijas, se mueven los estados |
| 13 | Vol. 9 anuncia el volumen 10 como siguiente sin decir que no existe | sí | arreglado: «no está en esta edición» |
| 13 | Vol. 6: «el límite propio es $\eta<2$» sin resultado para la necesidad | sí: la Obs. 11 es sólo suficiente | arreglado: la llegada está garantizada hasta 2, y pasado 2 el origen repele (multiplicador $\eta-1>1$); fila de la tabla ajustada |
| 13 | Vol. 8: «umbral explícito» para las tres familias | sí: sólo la Prop. 21(iii) lo da | arreglado: el umbral es de las no balanceadas |

## Huecos de Coq cerrados el 2026-11-19

| Hueco | Archivo | Qué prueba |
|---|---|---|
| Obs. 7, global del mapa | `TanhResidualMapConvergence.v` | con $\eta L<2$ toda órbita converge, a ritmo geométrico |
| Gibbs/KL con $R$ general | `GibbsVariationalGeneralR.v` | identidad, mínimo, descomposición, unicidad; borde incluido |
| Tweedie, dimensión general | `TweediePosteriorIsAttention.v` | la posterior con $R$ puntos es la atención |
| Traza = varianza, dimensión general | `VectorGiniIdentity.v` | Gini para vectores |
| Prop. 7(iii-bis) con $b,c<0$ | `BendixsonBoundOptimalGauge.v` | AM-GM sin signo; mínimo con $bc>0$ |
| Prop. 23(v), «no es mínimo local» | `RayDegreeLaw.v` | a $k$ y $m$ generales |

La reducción de K.2 a la Proposición 9 no se mecanizó, porque como estaba escrita es falsa. K.2 define la
regla como factor de la consulta, $Q=W_q(\theta)p$. En el equilibrio rápido la conducta es bilineal en
$(p,\theta)$, así que el campo lento no es lineal y el Hessiano no es constante en general. La
Proposición 9 es la instancia escalar en que la regla entra como desplazamiento y cada jugador lee al
otro con pendiente fija. K.2 dice ahora eso, y la tabla limita el $J$ constante y el Hessiano constante a
esa instancia. El autor pidió resolverlo con rigor (2026-11-19): el régimen se define ahora con la regla como
desplazamiento del valor, y la reducción es un teorema, no una definición: `LinearAttentionValueBiasGame.v`
deriva la capa afín y el campo lento $KJK\,\theta$, y prueba que la regla multiplicativa queda fuera.

## Relectura de los cambios (tramo 14, 2026-11-19)

Un lector independiente leyó todos los cambios desde HEAD. Sin altos; 5 medios y 12 bajos.
- **Medios, los cinco arreglados:**
  - K.6 decía «no es mínimo local» sólo para $k=2$;
  - N.9 y NUCLEO decían que el juego lento «es» la dinámica adaptativa;
  - a la Observación 4 le faltaba el término cruzado $\Delta W_v\Delta e_i$;
  - la Observación 7 decía «asintóticamente estable», y ahora dice «linealmente estable»;
  - el contraejemplo de H.7 era falso, y ahora es otro, verificado.
- **Bajos:** diez arreglados, la mayoría copias viejas de arreglos hechos en otro sitio (filas del
  Apéndice O, la tabla, `TEST_SUMMARY`, una nota de `sources/`). Dos rechazados:
  - el «volumen 10» escrito a mano lo exige `test_series_volumes`, y un volumen que no existe no tiene id;
  - la repulsión pasado $\eta=2$ del volumen 6 es una cuenta hecha en el texto, $F'(0)=1-\eta$.

## La lección

Los guardas no ven una fórmula correcta con la condición de alcance perdida (1, 4), ni un conteo
de libro dicho mal (2). Las lecturas sí. Por eso la edición pide las dos lecturas por pieza.
