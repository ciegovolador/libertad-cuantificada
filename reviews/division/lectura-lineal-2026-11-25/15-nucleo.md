# Tramo 15 — NUCLEO.md contra el paper (lectura lineal del 2026-11-25)

Lector 15. Leí `NUCLEO.md` entero y en orden (1.551 líneas; las líneas 106–121 tienen entre 4 y 5 mil
caracteres cada una). Antes leí el `README.md` del relevo, el libro mayor entero y los títulos de los
hallazgos altos y medios de los tramos 01–11. Para verificar abrí la Observación 25 reescrita del
paper (líneas 744–758) y `coq/theories/PriceAttention.v`. No corrí pruebas.

Alcance, según el pedido: sólo lo que contradice al paper tal como lo registra el libro mayor, o
repite una afirmación que el relevo encontró falsa o estirada. No anoto estilo ni grasa. Las entradas
de §12 en adelante están fechadas y conservan la numeración de su fecha (NUCLEO.md:15), así que un
número escrito a mano ahí no es defecto; en §0–11 y en la tabla de símbolos sí lo es.

**Cuenta**: 4 altas, 14 medias, 7 bajas.

---

## Altas

### N1 (alta) — NUCLEO.md:119: la Observación 25 con el nombre falso de $|\lambda|_{\text{lenta}}$

> «γ_max·(1−|λ|_lenta) ≤ η mecanizado, = η medido: las dos libertades se encuentran»;
> «1/μ = η/(1−ρ_lenta)».

El paper ya se reescribió (líneas 744–758). El lazo vale siempre con el margen **de un paso** $c$, y
con la tasa asintótica sólo si la rotación $A_G$ anula un modo lento. $1-\eta m_G$ no es el radio
espectral del paso en general: con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ el producto asintótico
llega a $\tfrac{\sqrt{13}}{2}\eta$. NUCLEO conserva la versión vieja y además dice que esto «cierra la
línea 8» del archivo.

**Corrección** (texto entero del título y de la primera frase):
«**γ_max·(1−c) ≤ η para toda contracción de un paso c; con la tasa asintótica, sólo si la rotación
anula un modo lento** (⊢ la cota, `GoalFreedomMeetsContinuation.v`; medido 24/24, donde r_G<0,1) — la
susceptibilidad del equilibrio conjunto es ≤1/m_G, y toda contracción de un paso del mapa cumple
c ≥ 1−ηm_G. En las 24 instancias la rotación casi no toca el modo lento, y el margen asintótico
coincide con ηm_G a 4·10⁻⁴.» Borrar «Cierra la línea 8 … en esta familia» y «Cerca de |λ|→1 el
mundo es infinitamente movible».

**Causa**: la entrada se escribió cuando el `.v` tomaba `rho = 1 - eta*mu` como hipótesis, y nadie la
bajó cuando el paper cambió. Es la clase «retractación que no llega a todas las tablas»: buscar
`ρ_lenta` y `|λ|_lenta` en `sources/` y en `MAPA_CONCEPTUAL.md`.

### N2 (alta) — NUCLEO.md:118: «potencial + retardo = sólo lentitud»

> «**Rotación + retardo = Hopf; potencial + retardo = sólo lentitud.**»

Es la frase que el tramo 08 (A1) encontró falsa. Con el retardo **propio**, $x_{t+1}=x_t-ax_{t-1}$ con
$a\in(1,2)$, un potencial se desestabiliza. Lo mecanizado retarda sólo la lectura **cruzada**, en el
modo de volteo. La misma línea llama «Reina Roja rotacional» a $bc<0$ en bloques de la capa rápida,
que es otro objeto (la Definición 9 habla del $J$ del juego lento).

**Corrección**: «**Con sólo la lectura cruzada retardada: acoplamiento de mismo signo, ningún retardo
cruza antes (⊢ con b₁=b₂; el caso b₁b₂>0 general, por cambio de unidades a mano); signo opuesto,
el retardo puede producir Hopf (raíz exacta 0,9+0,6i). Un retardo de la lectura propia desestabiliza
también un potencial.**» Y donde dice «con `bc<0` (Reina Roja rotacional)», poner «con `bc<0`
(signos cruzados opuestos en la capa rápida)».

**Causa**: el titular resume el teorema sin su canal. El canal mecanizado no es el de la
Definición 1, y la frase lo generaliza a todo retardo.

### N3 (alta) — NUCLEO.md:399: la Observación 6 estirada al régimen

> «`A` (y por tanto `B_A` y el régimen Reina Roja) es **no identificable**»

El tramo 07 (A1) y el 09 (A3) lo encontraron: la Observación 6 prueba que $D_\theta x^*$ recorre
todo; de ahí sale que $A$ no se identifica sólo si $G$ tiene rango $m$. El régimen (Definición 9,
sobre autovalores de $J$) no lo prueba ningún archivo.

**Corrección**: «a reglas quietas, `A` (y por tanto `B_A`) es **no identificable** cuando el bloque
`G` tiene rango `m` ([Observación 6][813c0cf1]); que el régimen Reina Roja tampoco se identifique no
está demostrado.»

**Causa**: el paso «$A$ libre ⇒ autovalores libres» se dio por hecho. Es la clase «teorema estirado
más allá de su objeto».

### N4 (alta) — NUCLEO.md:949 y 973–990: el signo de persecución como origen de la rotación

> «| **signo** | $m_{12}m_{21}<0$ | **rotación**, régimen Reina Roja | **persecución** |»

Con velocidades $f(e-p)$, $g(e-p)$ el Jacobiano del par es
$\begin{pmatrix}-f'&f'\\-g'&g'\end{pmatrix}$: determinante cero, espectro real ($0$ y $g'-f'$). El par
de persecución tiene $bc<0$ y **no rota**. El tramo 07 (A2) halló lo mismo en el paper. NUCLEO:913–925
prueba bien que $bc<0$ es necesario, no suficiente; la tabla de 949 y el párrafo de 973 lo vuelven
causa.

**Corrección** de la fila: «| **signo** | $m_{12}m_{21}<0$ | condición **necesaria** de rotación
(suficiente sólo si $-4bc>(a-d)^2$) | **persecución** (que por sí sola da espectro real) | **de orden** |».
En 973–976, cambiar «El origen del eje de signo es la geometría de persecución-huida» por «La
persecución-huida da el signo opuesto; la rotación pide además que la antisimetría supere la
separación diagonal».

**Causa**: se identificó «signo opuesto» con «rotación» al leer `trace_det_rotation_implies_opposite_signs`
al revés. Es la clase «Reina Roja nombra varios objetos».

---

## Medias

### N5 (media) — NUCLEO.md:101 y 103: «Sólo |λ|=1 es vida»

> «Sólo `|λ|=1` es vida.»

El paper tiene dos lecturas (líneas 555–565, 531): alrededor del estado degenerado, continuar es
$|\lambda|=1$; alrededor de una identidad $p^*\neq0$, continuar es $\rho<1$. NUCLEO:127–128 ya lo
corrige, y la línea 103 lo contradice tres renglones arriba.

**Corrección**: «Alrededor del estado degenerado `p=0` sólo `|λ|=1` es vida; alrededor de una identidad
`p*≠0`, sostenerse es `ρ<1` ([Proposición 4][3dcb503c]).»

**Causa**: la corrección del 2026-10-12 se escribió como entrada nueva, no sobre la vieja.

### N6 (media) — NUCLEO.md:116: la Observación 7 leída como inestabilidad sin rama estable

> «sigue, comprobadamente, inestable en el único caso resuelto en forma cerrada»

La Observación 7 tiene una rama estable: $|V_++V_-|<|V_+-V_-|$, $V_+<V_-$, $0<\eta<2/s$. Inestable es
la otra ($V_+>V_-$, y $V_\pm=\pm1$).

**Corrección**: «sigue siendo inestable en la rama `V_+>V_-` del único caso resuelto en forma cerrada
([Observación 7][6e5dc71d]), y estable en la rama `|V_++V_-|<|V_+-V_-|`, `V_+<V_-`, con paso chico».

**Causa**: el resumen tomó la instancia $V=C$ por el resultado.

### N7 (media) — NUCLEO.md:115: *tracking* a pasos constantes sin horizonte ni arranque

> «rastrea la EDO lenta con error `O(ηs/η+ηs)`»

El teorema de K.14 vale en horizonte finito $[0,t_f]$, con $C(t_f)$ que crece como $e^{L_{\bar g}t_f}$, y
con arranque en equilibrio; si no, queda un término que no se apaga. El tramo 11 (A6) halló el mismo
corte en N.1(a).

**Corrección**: «rastrea la EDO lenta en horizonte finito `t_f` con error `C(t_f)(ηs/η+ηs)`, si la capa
rápida arranca en su equilibrio; la uniformidad en `t_f` sigue abierta».

**Causa**: el error $O(\cdot)$ se citó sin su constante, que es donde vive el horizonte.

### N8 (media) — NUCLEO.md:121: la «dicotomía completa» con dos núcleos

> «**dicotomía completa**: `W_v` inyectiva ⇒ `ḡ≡0`; `W_v` singular ⇒ … se **conserva**»

Repite el tramo 06 (A1, A2). La hoja usa $\ker W_v^\top$ (no suprayectiva); «singular» es no inyectiva.
Sólo con $W_v$ cuadrada son complementarias. Y $\bar g\equiv0$ vale sin *weight decay*; con él,
$J=\mu I$.

**Corrección**: «con `W_v` cuadrada, **dicotomía**: inyectiva ⇒ `ḡ≡0` sin *weight decay* (con él,
`J=μI`); singular ⇒ `ℓ·(βp+λ'p')` se conserva para `ℓ∈ker W_vᵀ`. Con `W_v` rectangular, los dos casos
no se complementan.»

**Causa**: «singular» se tomó de matrices cuadradas.

### N9 (media) — NUCLEO.md:120: la Proposición 24 marcada ◐ y su (iv) sin tiempo continuo

> «`FreeEnergyIsFastLyapunov.v` (◐: el paso al límite y la recíproca, numérica)»

El Apéndice O marca la Proposición 24 ⊢, incluida la recíproca (iii) y la recursión de (i). Además
«`φ(p)+(λ'/β)φ(p')` es Lyapunov» vale en tiempo continuo, (iv).

**Corrección**: «(⊢ en el Apéndice O, incluidas la recíproca y la recursión del mapa). La copia EMA no
la rompe en tiempo continuo: `φ(p)+(λ'/β_P)φ(p')` es Lyapunov ([Proposición 24][f642847a](iv)).»

**Causa**: la marca se escribió el día de la entrada y no se volvió a leer contra O.

### N10 (media) — NUCLEO.md:126: la Proposición 25 como convergencia, y «ni siquiera pueden girar»

> «convergencia global, sin órbitas periódicas»; «y ni siquiera pueden girar»

La Proposición 25(ii) da $\omega$-límite de equilibrios, con copias congeladas; la convergencia de cada
órbita (Łojasiewicz) no está mecanizada. El espectro real pide lazos simétricos (iv), y NUCLEO:128 ya
lo dice (`cfe_nonsymmetric_loop_rotates`). El tramo 11 (A3) halló el mismo exceso en N y O.

**Corrección**: «Con los dos lazos disipativos y copias congeladas: existencia (mínimo de Φ), todo
ω-límite hecho de equilibrios, sin órbitas periódicas.» Y la frase: «*dos agentes que se atienden
recíprocamente, con lazos simétricos, no giran; …*».

**Causa**: el titular se escribió antes del alcance del 2026-10-12, y no se rehízo.

### N11 (media) — NUCLEO.md:132 y 786: el sistema de cuatro componentes «estable»

> «las copias EMA en movimiento no desestabilizan»; «el sistema de cuatro componentes es estable 144/144»

El paper dice que las copias vivas sobre el mapa acoplado están abiertas (líneas 2851, 4410–4416).
Lo de 144/144 es medido y local. El tramo 05 (C2) halló la misma frase en K.4.

**Corrección**: «canal escalar ⊢ (`EmaObservationNeverDestabilizes.v`, Jury); el sistema de cuatro
componentes, Schur-estable en el equilibrio en 144/144 instancias medidas. Las copias vivas sobre el
mapa acoplado siguen abiertas.»

**Causa**: un recuento medido se escribió como propiedad del sistema.

### N12 (media) — NUCLEO.md:141: la rotación «nunca desestabiliza» sin decir ecuación lenta

> «la parte rotacional **nunca** desestabiliza sola»

La Proposición 12(a) es de tiempo continuo. En el iterado de la Definición 7 la condición es
$\eta_s<2\mathrm{Re}\lambda/|\lambda|^2$, y la rotación la empeora ($S_J=I$, $\eta_s=\tfrac12$, $\omega=2$;
tramo 10, A1).

**Corrección**: «en la ecuación lenta, la parte rotacional nunca desestabiliza sola; en el iterado a
paso `η_s` sí puede (B.3)».

**Causa**: clase «ecuación lenta leída como juego iterado».

### N13 (media) — NUCLEO.md:142: «tasa fijada por el bivector»

> «la tasa … queda fijada por la norma mínima del bivector de conflicto»

La Proposición 16(ii) da $g\ge\tfrac12\min\lVert C_i\wedge C_j\rVert^2$: una cota inferior, no la tasa.
Claves opuestas tienen bivector nulo y $g=2$ (tramo 10, A5).

**Corrección**: título «ortonormalidad innecesaria; tasa acotada por el bivector», y «la tasa … queda
acotada por debajo por la norma mínima del bivector de conflicto; con claves opuestas el bivector es
cero y la tasa no».

**Causa**: una desigualdad leída como igualdad.

### N14 (media) — NUCLEO.md:402: el Teorema 1 como «criterio exacto»

> «el [Teorema 1][d3eedbcc] da el criterio exacto de cuándo esa auto-mejora converge»

El Teorema 1 es local y condicional: pide estabilidad rápida local y deja $\kappa_0=0$ inconcluso
(tramos 01 A4, 02 A6).

**Corrección**: «el [Teorema 1][d3eedbcc] da un criterio local, condicional a la estabilidad rápida,
de cuándo esa auto-mejora converge cerca de un estacionario».

**Causa**: «exacto» viene del título viejo del teorema.

### N15 (media) — NUCLEO.md:427: $\gamma$ «presente ya con una regla compartida»

> «presente ya con **una** regla compartida (en Conway `E` reacciona a `P` por la única regla)»

El tramo 04 (C1) halló la misma frase en F contra §2.3: la libertad-de-meta pide que el entorno
reaccione al esfuerzo; con una regla compartida no hay esfuerzo propio que variar.

**Corrección**: «`γ` es lo que la regla induce cuando hay dos jugadores con esfuerzo propio; con una
regla compartida la sensibilidad de `E` a `P` existe, pero no es todavía una curva de reacción».

**Causa**: la imagen «tablero = entorno» se tomó por instancia.

### N16 (media) — NUCLEO.md:429: «no a ningún `T₀>0`, … softmax nunca es exactamente `argmax`»

> «no la igualdad puntual a ningún `T₀>0` fijo, que es falsa»

Falso para la regla constante (tramo 04, A2). Y con redondeo al alfabeto la Proposición 16(iii) da
conjugación exacta para todo $T<T^\star$; NUCLEO:142 lo dice.

**Corrección**: «(no la igualdad puntual sin redondeo a un `T₀>0` fijo, salvo para la regla constante;
con redondeo al alfabeto, exacta para todo `T<T*`, [Proposición 16][4cc3f233](iii))».

**Causa**: el «nunca» se escribió antes de la Proposición 16.

### N17 (media) — NUCLEO.md:751 y 802: el canal de valor como único parámetro, y $1/T^2$

> «El único parámetro que decide la estabilidad del juego acoplado es exactamente»; «decae como $1/T^2$»

El paper (líneas 3103–3111) dice que eso vale para el certificado *small-gain*; la condición exacta
(Proposiciones 24, 25) depende de $W_{qv}=W_qW_v$, y el flujo mueve $W_q$. El enrutamiento decae como
$1/T$, no $1/T^2$, y el «si y sólo si» vale bajo la forma supuesta $K/T^2+c_V$ (tramo 05, A2).

**Corrección**: «El único parámetro que decide el **certificado** *small-gain* del juego acoplado es…»;
y «la cota de enrutamiento decae como `1/T`; la región es no vacía syss `|1−λ'|+ηc_V<1`, bajo la forma
supuesta de la cota».

**Causa**: certificado leído como frontera (el mismo error que NUCLEO:1019–1023 anota para el techo).

### N18 (media) — NUCLEO.md:631: Price «no depende de `Σwᵢ=1`»

> «No depende de `Σwᵢ=1` (verificado en el script Coq»

`PriceAttention.v` define `wbar := 1/Rcount`, la media de $w$ sólo si $\sum w_i=1$. La hipótesis está
puesta dentro de la definición. El libro (G.2) registra que la prueba usa $\sum w_i=1$.

**Corrección**: «Usa `Σwᵢ=1`: el archivo lo mete en la definición `wbar := 1/R`, y por eso la
`Hypothesis Hw1` no aparece en la prueba.»

**Causa**: «acredita un paso hecho por definición» (NUCLEO:123 ya nombra la clase).

### N19 (media) — NUCLEO.md:1074–1076: el gauge simetrizante «si y sólo si bc>0»

> «existe un gauge que vuelve simétrica la matriz **si y sólo si $bc>0$**»

La Proposición 7(iii-bis) dice «$bc>0$ o $b=c=0$»; el bicondicional viejo es falso en $b=c=0$, y
`DiagonalGaugeSymmetrization.v` lleva el contraejemplo dentro.

**Corrección**: «si y sólo si `bc>0` o `b=c=0`». Y «Con `bc<0` —el eje de signo— ningún gauge la quita»
pasa a «Con `bc<0`, o con uno solo de `b,c` nulo, ningún gauge la quita».

**Causa**: la entrada fechada no recibió la retractación de CLAUDE.md.

### N20 (media) — NUCLEO.md:1414–1436: números de resultado escritos a mano en la tabla canónica

> «(Observación 5ter del paper)»; «el `D=1−a₀c₀` de Prop. 7»; «Proposición 9, paper Apéndice K.9»

La tabla no está fechada: rige la regla de CLAUDE.md. «Observación 5ter» no existe (es la
[Observación 18][e3b30f34]). «Prop. 7» para $\Delta$ es la numeración vieja de la [Proposición 9][fd9648e7].
«Prop. 3» (1432) es la [Proposición 3][08e54d89]; «Def. 11», «Definición 5», «Proposición 4» van por id.

**Corrección**: reemplazar cada uno por `[label][8-hex]` y regenerar con `analysis/doc_refs.py`. En
1424, «no es `λ'` ([Observación 18][e3b30f34])»; en 1436, «el `Δ_fast` de la [Proposición 9][fd9648e7]».

**Causa**: `doc_refs.py` cubre §0–11 y deja fuera la tabla del pie. Ampliar su alcance a la tabla.

---

## Bajas

- **N21 (baja) — NUCLEO.md:105.** «Con capa rápida globalmente estable … y pasos decrecientes, el
  iterado lento sigue la EDO» omite Lipschitz global y acotación, que el paper da refutadas en su mitad
  lenta. Agregar «, Lipschitz global y acotación casi segura (refutadas en su mitad lenta, ver la
  entrada siguiente)». Causa: la entrada siguiente (115) corrige, ésta no.
- **N22 (baja) — NUCLEO.md:102.** «escalada / Reina Roja → `</s>` por explosión» con $|\lambda|>1$ es el
  tercer objeto con ese nombre (tramo 02, C2). Poner «escalada → `</s>` por explosión».
- **N23 (baja) — NUCLEO.md:444 y 101.** «`|λ| = 1` es **necesaria** y no suficiente» para la Clase 4: el
  paper (líneas 1934–1936) dice que $|\lambda|$ no tiene referente en un autómata no aditivo. Poner
  «`|λ|` no tiene referente en un autómata no aditivo; `Λ≈0` tampoco fija la Clase 4 (el *blinker*)».
- **N24 (baja) — NUCLEO.md:463.** «la complejidad … está en entropía **intermedia**» choca con la
  línea 1642 del paper: $H(w)$ sola no distingue vida de muerte (tramo 03, C2). Agregar «(heurística;
  `H(w)` sola no separa vida de muerte, [Apéndice D][27f4b266])».
- **N25 (baja) — NUCLEO.md:513 y 534.** En §12, fechado: «Continuación rica … exige `m≥3`» lee la
  Proposición 13 (ecuación lenta) como el juego iterado; «Prop. 7 = Dirac-GAN» repite lo que el tramo
  04 (A3) halló falso (comparten el espectro en el umbral, no el Jacobiano). Anotar al pie de cada una
  «(corregido 2026-11-25: sólo la ecuación lenta; comparten espectro en el umbral)».
- **N26 (baja) — NUCLEO.md:118.** «“estable en `k=0` ⇒ estable ∀k”» con «ganancias propias
  cualesquiera» está mecanizado con $b_1=b_2$; el caso $b_1b_2>0$ general es a mano. Agregar «(⊢ con
  `b₁=b₂`; general, por cambio de unidades a mano)».
- **N27 (baja) — NUCLEO.md:1425.** «`τ` … la rigidez de la copia lenta» repite el nombre que el tramo
  05 (A7) encontró equivocado: $\tau$ es una tasa, como $\beta$. Poner «la tasa de la copia lenta».

---

## Lo que NUCLEO no repite

- «En todo juego monótono» y «sin rigidez de identidad no hay vía *small-gain*»: no aparecen. NUCLEO:720
  («el margen … es máximo en λ'=1») es del arco del techo y no lo afirman.
- «V=C nunca atractor» sin $W_q=I$: no aparece. La Observación 8 (117) se cita con radios en $(W_q,W_k)$.
- Teorema 1 ◐ (106) coincide con el Apéndice O.
- Proposición 13 (152) se enuncia sobre $\dot\theta=-\bar g$: correcto.

## Clases

1. **La corrección vive en una entrada nueva y la vieja queda** (N1, N5, N10, N21): en un registro
   fechado, cada retractación debe tocar también la entrada que retracta.
2. **Ecuación lenta o certificado leído como el juego o como frontera** (N12, N17, N25).
3. **«Reina Roja» y «persecución» nombran varios objetos** (N2, N4, N22).
4. **El guardián de ids no cubre la tabla del pie** (N20).
