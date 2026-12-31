src: reviews/division/revision-conceptual-publicacion-2026-10-08.md, ítems C2 (arte previo) y C3 (encuadre de
     «libertad»); pedido del usuario 2026-10-08: «dig deeper in 4 and 3».
title: Arte previo de la Proposición 23 y del par γ/identificabilidad — identificadores verificados, delta
       por resultado, y qué queda del encuadre «libertad»
o/: Claude Code (sesión 2026-10-08)

# 1. Arte previo (C2), verificado en la fuente

Todo identificador de abajo se buscó y se leyó en esta sesión; ninguno es recordado.

| Trabajo | Identificador | Qué prueba | Contra qué resultado nuestro | Delta |
|---|---|---|---|---|
| Du, Hu y Lee (2018), NeurIPS | arXiv:1806.00900 | Flujo de gradiente en modelos homogéneos conserva las diferencias de normas cuadradas entre capas («balanceo automático») | Proposición 23(iii); K.4 escalar («el paso lento conserva —contrae— el desbalance $q^2-k^2$») | Ellos: una pérdida, flujo de gradiente. Nosotros: **juego**, Jacobiano no simétrico, consecuencia sobre Nash diferencial e hiperbolicidad |
| Kunin et al. (2021), ICLR | arXiv:2012.04728 | Noether para redes: simetría ⇒ gradiente ⟂ generador, restricción sobre el Hessiano, ley de conservación bajo flujo de gradiente; *learning rate* finito la rompe | idem | Tratan traslación, escala y re-escala; **no** rotación, **no** juegos, **no** atención (leído en el texto, no en el resumen) |
| Marcotte, Gribonval y Peyré (2025), ICML | arXiv:2506.06194 | Lista **completa** de leyes de conservación de una capa de atención | Proposición 23 | **Ya estaba en Referencias** y en `sources/coq-verification-table.md` como «arte previo, no aporte», pero no junto a la Proposición 23. Corregido: ahora se cita allí y en §6.1 |
| Geshkovski, Letrouit, Polyanskiy y Rigollet (2025), *Bull. AMS* 62, 427–479 | arXiv:2312.10794 | Transformers como sistema de partículas en interacción; *clusters* a tiempo largo, con pesos **fijos** | La capa rápida $p_{t+1}=p_t+\eta b_t$ (Definición 1) | **No citado todavía, a propósito.** Es la referencia matemática actual sobre dinámica de atención y su ausencia se nota; pero la correspondencia exacta (autoatención entre *tokens* allí, atención cruzada a regiones fijas acá; su caso gradiente $V=Q^\top K$ ↔ nuestra rama saciada, Observaciones 10–11) hay que **leerla en sus enunciados** antes de escribirla (STYLE_GUIDE §XVII). Pista concreta: sus resultados de convergencia podrían cerrar regímenes de la estabilidad rápida |
| Mertikopoulos, Papadimitriou y Piliouras (2018), SODA | arXiv:1709.02738 | FTRL en juegos de suma cero es Poincaré-recurrente, robusto al regularizador | Reina Roja rotacional (Proposición 7, Definición 9) | Ellos: recurrencia **global** para suma cero pura. Nosotros: criterio **local** con $J=S_J+A$ mixto. Añadido a §6.1 y a Referencias |
| Zames (1966), *IEEE TAC* 11 | Parte I, pp. 228–238 | Teorema de pequeña ganancia | 20 usos de *small-gain* en el paper | **No añadido**: la búsqueda devolvió dos DOI (…1098316 y …1098356) sin dejar claro cuál es la Parte I. Verificar en IEEE Xplore antes de citar |

**Lo que el arte previo sugiere y nadie verificó (hipótesis, no resultado):** si el campo lento
depende de $(W_q,W_k)$ sólo por $A$, con $\mu=0$ toda la órbita $GL(d)$
$(W_q,W_k)\mapsto(GW_q,G^{-\top}W_k)$ de un estacionario está hecha de estacionarios, lo que
daría hasta $d^2$ direcciones neutras y no sólo las $d(d-1)/2$ de rotación; con $\mu>0$ sobrevive
sólo $O(d)$, que es la (iii) tal como está. Y bajo el flujo miope con $\mu=0$,
$W_qW_q^\top-W_kW_k^\top$ se conservaría (Du–Hu–Lee en versión juego). Ambas cosas son una
cuenta corta; si son ciertas, la Proposición 23(iii) se enuncia por la dimensión de la órbita y
gana una ley de conservación explícita. **Comprobar antes de escribirlo en ningún lado.**

**Comprobado (segunda pasada, mismo día).** La invariancia del conjunto de ceros bajo $GL(d)$
(con $\mu=0$) y bajo $O(d)$ (con $\mu>0$) se sigue de que todo el campo factoriza por $A$; la
conservación de $B=W_qW_q^\top-W_kW_k^\top$ con $\mu=0$ es la identidad $\dot B=-2\mu B$ que el paper
ya tiene (⊢). Lo nuevo: con $\mu>0$ todo estacionario es **balanceado** y el cociente es el juego en
$A$ con penalización **nuclear**, donde la silla del rayo sobrevive. Ver
`reviews/division/revision-conceptual-publicacion-2026-10-08.md` C7–C9 y `analysis/gauge_quotient_check.py`.

# 2. Encuadre de «libertad» (C3), cavado

**Qué es conocido, con nombre:**

1. $\gamma=u'(v)$ es una **variación conjetural** cuando coincide con la reacción efectiva:
   la «conjetura consistente» de Bresnahan (1981, *AER* 71(5)). La tricotomía Zenón / cinta /
   Reina Roja es el signo de $1-\gamma$, el marginal ajustado por la reacción.
2. El par Observación 2 + Proposición 2 —no identificable a esfuerzo constante, identificable
   con dos niveles— es un hecho de **identificación en lazo cerrado**: sin excitación externa el
   lazo no revela su planta (Forssell y Ljung, 1999, *Automatica* 35(7), 1215–1241,
   doi:10.1016/S0005-1098(99)00022-9); y en organización industrial, el concepto de solución de
   un oligopolio se identifica sólo con desplazamientos exógenos (Bresnahan, 1982, *Economics
   Letters* 10, 87–92).
3. El costo del sondeo es control dual (Feldbaum), ya citado.
4. $1-\gamma$ y $\rho(J)=1$ son margen de lazo y frontera de estabilidad estándar.

Las tres citas nuevas (Bresnahan ×2, Forssell–Ljung) entraron en §6.1 ítem 1 **con el delta en
la misma oración** (STYLE_GUIDE §IX-bis), y en Referencias.

**Qué no es conocido, y es lo que el encuadre tiene de propio:**

- **La degeneración de $\mathcal L$ sola** (§6.1 ítem 2; Apéndice J; ⊢, y para la **clase**
  colapso + techo, sin forma cerrada): $\mathcal L=1$ en dos regímenes opuestos —«libre porque el
  campo está muerto» y «libre porque lo domino»— y sólo $R_0$ los separa. Ninguna de las
  literaturas de arriba lo dice, porque ninguna tiene el segundo eje. **Es la frase citable del
  encuadre**: una medida de libertad de un solo número es degenerada, y la degeneración es
  estructural.
- **«Más ayuda compra libertad-de-meta y cuesta libertad-de-continuación»** (Corolario 1, ◐): el
  signo de $\gamma$ moviendo los dos ejes en sentidos opuestos.
- **La lectura**: la libertad está en el acoplamiento, no en el espacio vital; ninguna medida
  basada en obstáculos ve $\gamma>1$.

**Qué haría falta para cada destino:**

| Destino | Qué falta | Estado en el repo |
|---|---|---|
| *Perspective* (Nature Human Behaviour / Nature Machine Intelligence) | Atribución honesta (hecha arriba) + la degeneración como tesis + un ejemplo medido | Ejemplo: el instrumento del Ap. J (sintético). Factible ya |
| *Nature*, artículo de investigación | Un $\hat\gamma$ medido en un sistema acoplado **real**, con una predicción fuera de muestra (p. ej. un cambio de signo de $1-\gamma$ anunciado antes de medirlo) | Nada todavía. El candidato más barato con datos públicos: estimaciones de **parámetro de conducta** de la organización industrial empírica —son $\hat\gamma$ con otro nombre—, o dos agentes LLM en negociación repetida sondeados a dos niveles de esfuerzo. La predicción sin parámetros libres más cercana del repo (Fly E1, $T_c=\sigma_{\min}(C)$) es de la Proposición 22, no de la libertad |

**Recomendación.** El encuadre no se sostiene como **teorema** frente a un matemático, pero sí
como **tesis** frente a ciencias del comportamiento, con dos condiciones: atribuir $\gamma$ y la
identificabilidad a quienes las tienen (hecho), y poner adelante lo que no tienen —el segundo eje
y la degeneración del primero—.
