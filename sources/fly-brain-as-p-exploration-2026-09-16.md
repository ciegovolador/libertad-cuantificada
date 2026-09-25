src: nota de exploración (propuesta de instanciación, no integrada al paper)
title: El cerebro de mosca como persona p — mapa del problema y elección del entorno E
o/: Claude Code
status: exploración en curso (branch experiment/fly-brain-as-p)
verificación: DOIs/accessions verificados 2026-09-16 vía web; zip larval descargado y
  explorado (primera sonda `analysis/fly_brain_probe.py` corrida 2026-09-16); mapa de
  proyectos relacionados + tabla de experimentos falsables añadida (§7) el 2026-09-16;
  sonda de transferencia entorno→comando + nulos separados por clase y disparo
  estocástico (§5.5) corridos el 2026-09-17 con `analysis/fly_loop_probe.py`

# Cómo instanciar p con un cerebro real de mosca (Drosophila), y qué entorno E usar

## 0. Por qué esto importa ahora

El §6.4 del paper marca el marco completo como **no probado contra ningún sistema
externo** (la entrada "Repertorio compartido…" nota: "no probada contra ningún sistema
externo"). El Apéndice F y la Proposición 1 establecen el puente AC→atención a $T\to0$
para grillas regulares. Desde el 2024 existe un cerebro completo de mosca adulta a
resolución sináptica (FlyWire): un **grafo real de 139k nodos y ~50M sinapsis**, con
neurotransmisores, tipos celulares (~8.4k) y anotación conductual. Esto permite ensayar
el marco persona–entorno con un sustrato biológico real: $p$ como vector de actividad
sobre el conectoma, $E$ como el mundo al que ese cerebro está acoplado.

## 1. Candidatos de conectoma (verificados)

| Dataset | nodos | sinapsis | cobertura | DOI/accession |
|---|---|---|---|---|
| **Larva completa** (Zheng/FAFB larval) | 3,016 | 548,000 | cerebro entero, resolución sináptica | Winding et al., *Science* 2023, doi:10.1126/science.add9330 |
| **Hemibrain adulto** (Janelia) | ~25k | ~20M | hemisferio derecho del cerebro central + grandes áreas | Scheffer et al., *eLife* 2020, doi:10.7554/eLife.57443 |
| **FlyWire adulto completo** | 139,255 | ~50M+ | cerebro entero hembra adulta + tipos/neurotransmisores | Dorkenwald et al., *Nature* 2024, doi:10.1038/s41586-024-07558-y; ver también Schlegel et al. 2024 doi:10.1038/s41586-024-07686-5 |
| **CNS macho completo** | 166,000+ | 125M | brain + ventral nerve cord + optic lobes + VNC, proofread por humanos (Janelia) | publicado sep-2026: *Sexual dimorphism in the complete connectome of the Drosophila male central nervous system*, *Cell* 2026, doi:10.1016/j.cell.2026.08.015; dataset: janelia.org/project-team/flyem/male-cns-connectome, visor: male-cns.janelia.org |
| **CNS hembra completo** | — | — | cerebro + médula ventral hembra | *Nature* 2026, doi:10.1038/s41586-026-10735-w (referido en el post Google) |

**Elección para p:** el **FlyWire adulto** es el más grande y el único cerebro completo
con anotación de neurotransmisores (ACh=excitatorio, GABA/glut=inhibitorio, monoaminas).
El **larval** (3,016) es el más barato computacionalmente y el único con "cerebro + cuerpo
sensoriomotor" ya modelado como simulador (Winding 2023 construyó el *neuromusculature* y
simuló taxis larval). El hemibrain es el medio pero es parcial (derecho, con regiones
faltantes). **El CNS macho (sept-2026) es un upgrade directo del hemibrain**: cerebro
entero + médula ventral, proofread humano, y es el más grande a la fecha (166k/125M) —
para la fase adulta, es mejor candidato que FlyWire hembra si el dimorfismo no importa
(ver §6: los signos por sinapsis de Eckstein 2024 siguen siendo los del adulto).

## 2. El mapeo teoría→conectoma

Recuerdo del marco (paper.md §2.1, Definición 1): persona $p\in\mathbb R^{d_p}$,
necesidad $N=W_q p$, condiciones $C_i=W_k e_i$, virtudes $V_i=W_v e_i$ (del entorno),
valencia $\alpha_i=\langle N,C_i\rangle$, pesos softmax $w_i$, conducta
$b=\sum_i w_i V_i$, y $p_{t+1}=p_t+\eta b_t$. El Apéndice A llama a $p$ "persona",
$E$ "entorno", $e_i$ "región".

Tres lecturas compatibles (la de menor abuso es la tercera):

1. **$p$ = patrón de actividad neuronal.** Tomar $p_t\in\mathbb R^N$ como el vector de
   actividad (voltaje/tasa de disparo) de $N$ neuronas. El conectoma $W\in\mathbb R^{N\times N}$
   (matriz de pesos sinápticos con signos por neurotransmisor) define el acoplamiento:
   $N_t = W q_t$ (entrada neta a cada neurona), condiciones $C_i$ = columnas de $W$ (la firma
   de entrada postsinaptica de cada neurona), virtudes $V_i$ = filas (la proyección
   eferente que una neurona "ejerce" al ser seleccionada). La conducta $b$ = reasignación de
   actividad — el paso de dinámica neuronal real ($p_{t+1}=p_t+\eta b_t$ es la regla de
   actualización de estado de una red, con $\eta$ = paso de integración/tiempo). Esto es
   **literalmente** la Definición 1 con $T$ = temperatura efectiva del curtido.

2. **$p$ = la mosca entera; $E$ = su campo (mundo+vientre).** $p$ conserva su rol de
   "persona", $e_i$ son las **regiones del mundo** (celdas de una arena virtual, gradientes
   de olor, obstáculos, otro agente), y el cerebro de mosca es el **núcleo de
   cálculo** de $W_q,W_k,W_v$: la lectura de $p$ al mundo (percepción ∝ $W_k e_i$) y del
   mundo a $p$ (acción ∝ $b$) pasan por el sensorio/efector de la mosca. Aquí la mosca es
   el **hardware** y el marco describe el bucle cerrado mosca↔mundo.

3. **El conectoma como regla de autómata celular (la lectura "brain as a cellular
   automaton" que pides).** La Proposición 1 reduce AC clásico → atención a $T\to0$.
   El puente usa vecindarios de grilla; pero `ca_bridge_general_neighborhood.py` ya
   generalizó el argumento de autodominancia a **vecindarios arbitrarios**. Un conectoma
   ES un sistema de vecindarios arbitrarios: cada neurona tiene un vecindario pre/post
   sináptico, no una grilla. Entonces:
   - **el patrón $p$** = la sub-configuración de neuronas que seguimos (la "persona"),
   - **el tablero $E$** = el estado de actividad del conectoma completo (todas las neuronas),
   - **la regla** = la tabla sináptica con signo (ACh+, GABA/glut−) y umbral, per-neurona,
   - **la temperatura** $T$ = la "suavidad" del disparo (determinista a $T\to0$: umbral duro;
     estocástica a $T>0$: disparo probabilístico, la lectura neuromorfa estándar de un
     integrate-and-fire como softmax).
   Esta lectura es la más fiel al Apéndice F (AC = ambiente, patrón = persona) y reutiliza
   TODO el aparato del puente ya mecanizado (Proposición 1/16), extrapolando el vecindario
   de grilla al grafo. La mosca-como-AC fue literalmente propuesta como "redes de neuronas
   booleanas = AC neuronales" (Mordvintsev et al. 2020 — citado en §2.3 del paper).

**Recomendación de lectura para empezar: la (3)**, con el conectoma larval o un
subgrafo del FlyWire, porque es la que hace contacto probado con el aparato del paper sin
inventar dinámica biológica nueva; las lecturas (1) y (2) quedan como fases 2 y 3 (ver §5).

## 3. Elección del entorno $E$

Solicitud: "elegir el entorno E correcto — algo como Minecraft o algo más ligero/más
apropiado a la teoría". Criterio: E debe tener (i) **regiones** $e_i$ con firma $C_i$ y
virtud $V_i$, (ii) un **acoplamiento** $\gamma=u'(v)$ respondiente (no inerte), y
(iii) una escala de cómputo que no domine el experimento. Minecraft (MineRL) es E
legítimo: voxels = regiones, biomas = firmas, mecánica de bloques = virtudes, mobs =
segundo jugador, mundo de 21km³ = $R$ grande. Pero es **pesado** (entornos RL de gym,
control continuo, física) y su capa de observación en imágenes rompe la lectura limpia del
conectoma como tablero.

Candidatos ordenados por adhesión a la teoría y peso:

| Entorno E | regiones $e_i$ | firma/virtud | acoplamiento | peso | nota |
|---|---|---|---|---|---|
| **AC clásico (Life/Regla 30) como mundo** | celdas de grilla | tabla de regla = $V$ indexada por vecindario | $\gamma$ inducido por la regla sobre celdas vecinas | ínfimo | es la instancia ya probada (Prop. 1); el cerebro de mosca es la regla que actualiza |
| **Arena sensoriomotora larval 2D** (gradiente de olor + obstáculos) | puntos de la arena | gradiente local = $C_i$; devenires conductuales = $V_i$ | quimiotaxis (Winding 2023 simula esto con el conectoma larval) | bajo | E biológicamente honesto y ya implementado en la literatura neurolarval |
| **Arena virtual de vuelo (optic flow + downwind)** adulta | vistas locales 1D/2D | patrones de flujo óptico = firmas; giros = virtudes | bucle optomotor (el cerebro de mosca adulta está optimizado para esto) | medio | el entorno canónico para FlyWire (Fig. con loops de heading/goal) |
| **Minecraft/MineRL** | voxels | biome→firma, block→virtud | mundo respondiente + mobs | alto | potente pero el observacional por imágenes tapa el vínculo AC |
| **Entorno clásico Gymnasium (CartPole-v1)** | ninguno (bucle escalar) | firma=estado, virtud=acción (vía lectora), valencia=recompensa→dopamina | cerrado por el grafo completo | bajo | cierra el hueco del ecosistema (§7.3); testea cierre+plasticidad, no geografía |

**Recomendación: comenzar con (1) AC como mundo**, porque ya está mecanizado el puente y
es el entorno donde el cerebro-como-regla se lee sin ruido; y como **más ligero que
Minecraft y más fiel al cerebro real**, la **arena sensoriomotora larval 2D** de la fila
2. Minecraft queda como extensión futura si hace falta un mundo rico con múltiples
virtudes (los lab de juego tienen precedente: `<lab_components>`).

### 3.1 $E$ = Minecraft con el MaleCNS como $p$ (2026-09-16, propuesta concreta)

La búsqueda de §7.2 devolvió el precedente que zanja el coste de Minecraft: existe
**`blendi-remade/fly-brain-minecraft`**, un mod Fabric para Minecraft 1.21.1 que corre el
**CNS macho completo** (Berg et al., *Cell* 2026; neuPrint `male-cns:v1.0`, 176,422
neuronas, 6.29M conexiones ≥5 sinapsis) *dentro de un mob mosca*. Eso sitúa $E$ en
"ya-construido-por-un-tercero", no en el proyecto propio:

| pieza de $E$ | qué es | canal del MaleCNS |
|---|---|---|
| visión | bloques/entidades en el FOV del mob | fotorreceptores R1–R6/R7/R8 → lóbulo óptico |
| olfato | bioma/bloques con olor | antenas → lóbulo antenal → PN→KC |
| mecánica | colisiones/bloques/física | mecanosensorial → VNC |
| motor | movimientos del mob por el mundo | VNC/descending → músculos de pata y ala ★ |

★ El punto que hace a **MaleCNS** el candidato correcto para $E$=Minecraft y no a FlyWire:
incluye la **médula ventral (VNC)**, así que el bucle sensoriomotor está *dentro* del
conectoma — el lazo se cierra por el grafo mismo, sin andamiaje motor externo. En
cualquier entorno cerrado este es el dato físico: la mosca "es" su cerebro+VNC actuando
sobre el mundo.

**Calibración de honestidad.** El repo mantiene una columna "emergent vs hand-built" por
comportamiento (solo algunas conductas emergen del conectoma; el resto usa una capa
REFLEX explícitamente hecha a mano). Eso es exactamente el ledger que este proyecto exige
para no repetir el incidente Eon (tasa de brecha vendida como conectoma cuando venía del
controlador pre-entrenado, §7.2). Regla para nuestro $E$: **todo comportamiento del mob
lleva la etiqueta deriva-del-grafo | silabario-REFLEX**, y un test de §7.1 solo cuenta si
la conducta es del primer tipo; el segundo marca la frontera metodológica.

**Experimentos que $E$=Minecraft habilita y la arena larval no** (fila→experimento de
§7.1): mobs = segundo jugador para el test de doble agente (mundo compartido, atractores
saciados §7.1 fila 3); biomas/bloques = firmas $C_i$ editables que cambian el estímulo
sensorial sin tocar el grafo (para medir $T_c$ con señal controlada); mecánica de
bloques = virtudes $V_i$ con las que la tasa de brecha se puede hacer *coincidir* con
$R_0=1$ manipulable. El precio es la columna 6: la lectura por imágenes tapa el vínculo
AC, pero el mod ya la resuelve alimentando el estado del juego por API, no por píxeles.

### 3.2 $E$ = entorno clásico Gymnasium con el MaleCNS como $p$ (2026-09-17, propuesta concreta)

El hueco documentado en §7.3 ("nadie envolvió MaleCNS en gym") es en realidad **la
instancia $E$ más barata que queda disponible**. `openai/gym` es real (37.2k★, Brockman
et al. arXiv:1606.01540) pero **archivado 2026-04-08**: el fork vivo es
`gymnasium` (Farama). El wrapper propio se escribe contra **gymnasium**, no contra gym.

La pieza que decide si esto es un experimento honesto ($p$=conectoma) o un disfraz del
incidente Eon es **dónde vive cada transformación**. Tres capas, una sola del grafo:

| capa | pieza | estatus |
|---|---|---|
| codificador | estado de CartPole (x, ẋ, θ, θ̇), 4 dims → patrón de brillo sobre un banco de fotorreceptores R1–R6 (patrón de doomfly: 3,335 inputs R1-R6 + 811 R8) | **ingeniería declarada** (el estado del pólo no es el flujo óptico natural de la mosca; se proyecta, como doomfly proyecta frames) |
| **el grafo** | el MaleCNS completo (166,691 neuronas / 25.6M aristas; 164,587 en el grafo de trabajo tras filtro `Traced`, §7.2) como dinámica $p_{t+1}=p_t+\eta b_t$ sobre las sinapsis reales | **el conectoma, sin tocar** (única capa silenciosa) |
| lectora | salida fija de neuronas motoras/descendentes → acción (CartPole: izquierda/derecha por signo de la lectora sobre, p. ej., DNp20; patrón doomfly DNp20+DNpe017) | **ingeniería declarada** (interfaz, no función motora natural) |
| valencia | equilibrar el pólo = mantener la recompensa; caer ⇒ 200 ms aversivo a células dopamina PPL101, plasticidad Hebb en conexiones KC→MBON11 que **ya existen en el grafo** (patrón doomfly) | **el único lugar donde el aprendizaje vive**, y es un experimento, no una garantía |

**Lo que este $E$ prueba distinto de Minecraft (§3.1) y de la arena larval:** no tiene
regiones $e_i$ ni geografía — el mundo es un bucle escalar (estado→acción→recompensa).
Consecuentemente no testea las filas de geografía de §7.1 (T_c, brechas por bioma) sino el
**cierre y la plasticidad**:
1. **Control-nulo por reordenamiento de $W$** — la fila que refuta: el mismo bucle, pero
   con el grafo con aristas barajadas (mismos grados, sin estructura). Si el MaleCNS real
   juega indistinguible del barajado → la estructura del conectoma es irrelevante para la
   decisión → **refuta** "p actividad sobre el conectoma lleva la conducta". Es un
   experimento barato y decisivo; ningún repo del §7.2 lo hace.
2. **Puerta de plasticidad**: ¿la regla dopamina→KC→MBON mejora la curva frente a (a) sin
   plasticidad, (b) dopamina aleatoria? Falla si no hay diferencia — el patrón de fallo
   documentado de doomfly ("v6 failed conditioning gate") es la referencia.
3. **Coherencia temporal**: congelar $p$ en el paso cero (lectura directa codificador→
   salida, sin dinámica por el grafo) debería degradar el desempeño si el grafo aporta
   dinámica, no solo filtrado.

**Coste y datos:** CartPole es ~10³ pasos/época; el grafo completo ya está local en
`data/raw/male-cns-connectome/` (sonda de §5.1 lo carga). doomfly corre el mismo grafo a
frame rate de Doom — se presupuesta factible con sparse (25M aristas, float32 ~200 MB).
La regla de honestidad de §3.1 se hereda: cada conducta lleva la etiqueta
deriva-del-grafo | interfaz-REFLEX, y el control-nulo es la primera fila del ledger.

## 4. Una implementación mínima (para arrancar)

**Hecho 2026-09-16:** descargado y explorado el zip larval
(`Supplementary-Data-S1.zip`, 1.1 MB, respaldo GitHub `brain-networks/larval-drosophila-connectome`,
Winding 2023). El grafo real traído a `data/raw/larval-drosophila-connectome/` es
`all-all_connectivity_matrix.csv` = **2952×2952** (ids 29…21664445; el zip no trae los
3,016 del paper sino la versión procesada de Betzel et al. 2023, drama de provenance
menor: 64 neuronas de diferencia, mismas sinapsis agregadas). Bloques `aa/ad/da/dd`
suman igual que `all-all` (orientación: filas = presináptico, columnas = postsinaptico;
el bloque `ad` = axón→dendrita domina, como en biología). Propiedades medidas: 110,677
aristas dirigidas (81,840 asimétricas), densidad 1.3%, grado entrada/salida mediana 32.
`annotations.csv` = tipos celulares por par de neuronas; `inputs.csv`/`outputs.csv` =
neuronas entrantes/salientes.

**Primera sonda (`analysis/fly_brain_probe.py`) corrida:** lectura (3) sobre el grafo real
— regla de umbral por-grafo ($f_{CA}$: activa si ≥2 entradas activas) vs. atención dura a
$T\to0$ ($g_{att}$: atienda la sinapsis activa más fuerte de cada neurona):
**acuerdo 94.4%** (2,292 vs 2,127 activas de 2,952) en un patrón aleatorio al 10% (semilla
0). Esto es evidencia **extensional preliminar** de que el puente Prop. 1 se mantiene como
*límite* en el grafo (no una demostración: ver §6). Resultado en
`artifacts/fly_brain_probe.json`.

**Segundo resultado (órbita):** a 20 pasos desde 10% activo, la actividad satura a
~92% bajo atención dura (y ~94% bajo umbral k=2): el grafo crudo con k=2 es un
**amplificador/inundante**, no produce dinámica tipo glider. No es una sorpresa: sin signos
de sinapsis (datos larvales sin neurotransmisor), toda la regla es excitatoria y el umbral
2 es débil para 32 vecinos de mediana. El discriminador natural de la siguiente sonda es
el **signo** (ACh/GABA en subgrafo adulto) y un umbral/activación normalizada por el grado
de entrada, para ver si el conectoma exhibe orbes no-triviales o sigue siendo clase-1/2.

Una prueba de principio puede:
1. Bajar un **subgrafo dirigido pequeño** del FlyWire (ej. un circuito conocido: el
   *central complex*, ~1k neuronas, con transiciones predefinidas de Neuroglancer/neuprint)
   o usar el conectoma larval completo (3,016, accesible).
2. Construir $W\in\mathbb R^{N\times N}$ con signo por neurotransmisor. **Precisión
   verificada**: los signos por sinapsis existen para el **adulto** (FlyWire + Eckstein
   2024; ACh excitatorio, GABA/glut inhibitorio). El zip larval (Winding 2023) trae
   **pesos de sinapsis contados, sin signo** — su grafo es el `dd_connectivity_matrix.csv`
   (3016×3016, conteos) + `inputs.csv`/`outputs.csv` (neuronas entrantes/salientes). Para
   la primera corrida: versión **no firmada** (L1 → actividad diagonalizada por conteo), o
   asignar signo a las neuronas larvales cuyo transmisor es conocido (sensoriales ACh,
   motoras colinérgicas/glutamatérgicas) y dejar el resto sin firmar — documentado,
   no adivinado.
3. Correr la dinámica de una lectura (3): $p_{t+1}=F_{CA}(p_t)$ con la actualización tipo
   AC por vecindario grafo, y comparar contra la instancia de atención a $T\to0$
   (Proposición 1) — es decir, **reproducir el puente del paper sobre un grafo real**.
4. Medir $\gamma=u'(v)$ del acoplamiento (la sensibilidad de la actividad de E a la de p),
   y $\rho(J)$ del mapa linealizado (§4) — los invariantes de las dos libertades.

Los datos larvales están en el CATMAID de VFB L1EM
(https://l1em.catmaid.virtualflybrain.org/, API en
https://l1em.catmaid.virtualflybrain.org/apis/) y en el respaldo GitHub
`brain-networks/larval-drosophila-connectome` (Supplementary-Data-S1.zip, Winding et
al. 2023). Los del adulto (FlyWire) se tiran por neuprint/Codex (flywire.ai / codex)
sin descargar el EM completo.
## 5. Pasos siguientes (en este branch)

1. ~~Decidir sustrato~~ → **larval completo** elegido para la primera corrida (ya
   descargado, 2952×2952); para la fase adulta, el **CNS macho (sept-2026, 166k/125M,
   proofread, incluye VNC)** es el mejor candidato — supera al hemibrain (parcial) y
   compite con FlyWire; nota honesta: los signos de Eckstein 2024 provienen del adulto,
   no de los datos larvales ni del visor del CNS (reconciliar fuentes al escalar).
2. ~~Escribir la primera sonda~~ → hecha (`analysis/fly_brain_probe.py`): 94.4% de acuerdo
   umbral-duro vs atención a $T\to0$ sobre el grafo real (lectura 3).
3. **Siguiente**: repetir el acuerdo sobre la clase de patrones del paper (Life/Regla 30
   como mundo, §3), variar el umbral $k$ y la fracción activa para ver el borde del 94.4%,
   y medir $\gamma=u'(v)$ + $\rho(J)$ del mapa linealizado (§4), como predice el paper.
4. Validar contra las predicciones del paper: clases de Wolfram del conectoma (¿el grafo
   hace patrones tipo glider/still-life?).
5. Si funciona: nota de integración (source-integration) para decidir si toca el paper
   (probablemente NO aún; esto es un experimento, no una afirmación mecánica nueva).

### 5.1 Sonda genérica en tres datasets (2026-09-16)

**El signo sináptico es el discriminador.** La sonda se generalizó
(`analysis/connectome_probe.py`, sparse, `--ds larval|worm|malecns [--signed]`) y se corrió
sobre los tres conectomas. Resultados (umbral k=2, 10% activo, semilla 0, 20 pasos, mismo
código para los tres):

| dataset | N | aristas | acuerdo f_CA vs g_att | órbita final | ρ cruda | ρ colnorm |
|---|---|---|---|---|---|---|
| larval (sin signo, Winding 2023) | 2,952 | 110,677 | 0.944 | **0.94** | 297 | 1.000 |
| worm, firmado exc/inh (Cook 2019 mirror) | 299 | 2,279 (200 inh) | 0.803 | **0.81** | 26 | 0.987/0.975 |
| MaleCNS sin signo (Berg 2026) | 164,587 | 25.56 M | 0.975 | **0.998** | 6,032 | 1.000 |
| **MaleCNS firmado** (consensus_nt) | 164,587 | 25.56 M | **0.831** | **0.90** | 4,105 | 1.000 |

Firma del MaleCNS (17.5% de las 164,620 neuronas trazadas con transmisor conocido):
**27,191 neurons inhibitorias de fuente** (gaba 22,055 + histamina 5,910, ≈16.5% de los
164,587 nodos), 5,004,526 aristas inhibitorias de 25.56 M (≈19.6%).

Lectura en tres rayas:

- **Sin signo, el conectoma inunda.** larval y MaleCNS sin signo saturan su órbita al
  94% y 99.8% de activo desde cualquier patrón — amplificador clase-1/2, no dinámica de
  borde. La hipótesis de §4 ("el signo es el discriminador") queda confirmada en las dos
  moscas con signo: worm 0.81, MaleCNS firmado 0.90, con el acuerdo CA-vs-atención cayendo
  a 0.80/0.83. Firmar el MaleCNS (gaba/histamina −, resto +, 164k/165k neuronas con
  transmisor) baja la inundación de 0.998→0.90 y el acuerdo de 0.975→0.831.
- **ρ cruda ≫ 1 en todos: la normalización ES la construcción.** El radio espectral del
  grafo ponderado crudo es 26–6,032 — lejísimos del borde $\rho(J)=1$ que el paper asocia a
  la frontera. Columna-normalizada (la lectura (3) = pesos de atención softmax sumando 1 por
  neurona), ρ cae a **1.000 exacto** en no-negativo por *Perron-Frobenius* (no evidencia
  empírica nueva: normalizar a suma 1 **fabrica** el borde), y a 0.975 en el worm firmado — el
  signo empuja *ligeramente* bajo 1. La conclusión honesta: el borde no "aparece" en los
  datos crudos; es una propiedad de la lectura (3) normalizada. Eso es a la vez bueno (la
  construcción del paper es la que crea la frontera) y un matiz contra cualquier lectura que
  espere ρ≈1 del conectoma crudo.
- **Acuerdo CA-vs-atención sube con el tamaño y cae con el signo.** 0.944 larval < 0.975
  MaleCNS sin signo, pero 0.831 firmado < 0.803 worm. El acuerdo de las dos reglas no es un
  rasgo universal: es ~0.97 en el grafo dominado por peso+densidad y ~0.80–0.83 cuando la
  atención/treshold firman la entrada. Eso cuadra con Prop. 1 como *límite*: la diferencia
  entre las dos DAGs de cómputo es real y medible, no un artefacto numérico.

Resumen de implicación: la versión firme de lectura (3) — el conectoma ES una CA con regla
per-neurona = atención normalizada con signo — no inunda y corre en el borde, igual que
predice el §5. La versión cruda (conteos sin signo, sin normalizar) inunda siempre. Fontana:
el objeto cuya dinámica hay que alinear con el paper es **W firmada y columna-normalizada**,
no el grafo ponderado crudo. Datos en `artifacts/connectome_probe_{larval,worm,malecns}.json`;
provenance worm en `data/raw/c-elegans-connectome/README.md` (mirror de curso; revalidar contra
Cook 2019 antes de citar en el paper).

### 5.2 Primer resultado del piloto Gymnasium (2026-09-17, negativo con mecanismo)

`analysis/fly_loop_env.py` (gymnasium 1.3.0; CartPole-v1; misma `W` firmada y
columna-normalizada de §5.1, ±1; aristas 25.56 M; retina R1-6/R7/R8 real = 4,020 neuronas
clampada, 10% activo inicial, 8 episodios). Cache de lectura: `artifacts/malecns_signed_csr.npz`
(~415 MB; segundos por corrida vs ~110 s del feather 1.05 GB). Resultados cuantitativos:

- **Lectura dura (umbral, el límite T→0 del puente): el grafo NO tiene punto de operación.**
  Bistable: τ≲0.15 inunda a ~0.90 de activo, τ≳0.20 colapsa a ~0.015 — sin densidad
  intermedia en ninguna τ. La columna-normalización no lo suaviza; es la refutación dinámica
  del "filo": el MaleCNS firmado no vive en el borde (ρ=1 lo fabrica la normalización, §5.1).
- **Lectura graduada (T finita, sigmoide, la que el paper sí modela): atractor insensible al
  input.** Para T=0.3 la densidad converge a un punto fijo (~0.67 real, ~0.73 shuffled) idéntico
  desde 8 inits; la divergencia bulk entre dos patrones de retina complementarios queda en
  ~0.03 (L1/n) pero **no llega a los comandos**: piscina `vnc_motor` (708) y lectoras DN
  idénticas para ambos inputs.
- **El discriminador real-vs-null existe, pero NO es grande — fue escritura de semilla**
  (retractado 2026-09-17, revisión metodológica). La asimetría de mandos |DNp20−DNpe017| tiende
  a **0.0320 real** (idéntico en 8 inits — atractor único). El "~0.001 (~32×)" inicial salía de
  una sola semilla del nulo de pesos; medida en **8 semillas** del mismo nulo (mismo protocolo,
  `artifacts/fly_loop_null_dist.json`), el rango es **0.001–0.125** — el real (0.032) **queda
  DENTRO de la distribución del nulo**. El nulo topológico (blancos al azar, out-degree
  preservado) da 0.023 y pesos-al-azar 0.014: el real no es excepcional en ninguna comparación.
  **La "lateralidad estructural genuina" se retracta.** Lo que sí sobrevive: el signo nunca
  alterna con el estado de CartPole ($\langle$cambios$\rangle$=0 en ambos), acciones congeladas
  (action0 ≈ 9.1/9, pasos 9) y sin control de lazo cerrado.
- Densidad bulk: real **0.673/0.744** vs weighed-shuffle 0.735/0.813, nulo topológico 0.813,
  pesos-al-azar 0.837 — el patrón "los nulos inundan más" se mantiene en las tres clases de nulo
  (y en el piloto crudo sin normalizar: real 0.90 vs shuffled 0.98). Es la única señal
  estructural que no depende de una semilla, y apunta a menos concentración, no a una
  propiedad operativa de lo firmado.

**Lectura honesta (ethos doomfly, §6):** el experimento falsable de §3.2 queda respondido en
negativo — en el equilibrio ($p^*$) el lazo MaleCNS es **input-insensible en el comando motor**:
la estructura no hace nada especial con la lateralidad de los DN (dentro del rango del nulo de
pesos, §5.2) y no modula la conducta con el ambiente. Las salidas declaradas engranajes
(encoder/decoder/valencia) son hipótesis no verificadas; lo único que mide el piloto es la capa
silenciosa del grafo, y esa capa no "actúa" como se necesitaba. Las escotillas honestas para un
resultado distinto: (a) dinámica transitoria (muestrear en ciclos tempranos, no en el
equilibrio), (b) spiking/Poisson en vez de clamp DC de la retina, (c) lectora sobre toda la
población motora en vez de 4 DN. Artefactos: `artifacts/fly_loop_pilot.json` (duro),
`artifacts/fly_loop_graded.json` (graduado, 8 eps), `artifacts/fly_loop_null_dist.json`
(distribución de nulos).

### 5.3 La libertad de la mosca en términos de Lewin cuantificados (2026-09-17)

El objeto que queríamos medir no es "¿controla CartPole?" sino **cuánta libertad tiene la
mosca en un entorno**. El vocabulario de Lewin ya está formalizado en el proyecto
(`lewin-former-session.md`, `cuadro-comparativo-teorias.md`; Definición 1: valencia
$\alpha=\langle N,C\rangle$, conducta $b=(V\cdot N)/C$; `lewin-former.py`). El piloto se
traduce pieza a pieza, y cada pieza queda con número:

| Lewin | Cuantificado | Lo medido (lectura graduada T=0.3, real vs shuffled) |
|---|---|---|
| Persona `p` (tensión) | conectoma+dínámica, `N`=necesidad | 164,587 / 25.56 M, W firmada-colnorm |
| Espacio vital `E` | CartPole → bits retina | obs→bits reales R1-6/R7/R8 (4,020) |
| Valencia α_i (Aufforderungscharakter) | señal recompensa→PPL101→KC→MBON11 | capa declarada (§3.2); ahora ACTIVADA (plasticity) |
| Tensión | saldo aversivo al caer (200 ms PPL101) | aprendizaje mecánico SÍ (escalas 1.0→0.735 en 6 episodios, 4,183 sinapsis) |
| Locomoción | grafo de transiciones de conducta | **0**: switches=0, action0≈9.17, 9 pasos, en real y shuffled |
| Barrera | atractor/región que nadie cruza | **100%** de la variación de E no alcanza el comando DN |
| `B=f(P,E)` | varianza conductual atribuible a `E` | **0 bits** real (I(E;B)≈0 en TODOS los ciclos 1–8) |
| Fuerza por región \|Δb/Δe\| | cómo estira cada observación al comando | **0.0000** real; ~**0.0009–0.0013** shuffled |
| Lateralidad estructural α_l/r (barrera P) | cuasi-equilibrio del campo P | **0.032** real; nulo-pesos **0.001–0.125** (8 sem.); nulo-topológico 0.023; azar 0.014 — **indistinguible** (retractado §5.2) |

*Actualización 2026-09-17 (§5.5), tres filas de esta tabla:* la **fuerza por región** del real
no es `0.0000` sino **4.71e-08** (float64; el `~0.0009–0.0013` del *shuffled* es el nulo
**topológico**, no uno de pesos — ver §5.5.6); la **barrera** tiene mecanismo contado — cero
aristas monosinápticas retina→motora, primer contacto a dos saltos — y no es saturación
(ninguna motora saturada); y `B=f(P,E)` pasa de «0 bits» a la razón medida
**I(E;B)/H(B) = 0/0.954 bits**, con el ruido de disparo valiendo ~7× la señal determinista.

**Probe transitorio (la escotilla de §5.2, ahora sí medido):** `artifacts/fly_loop_transient.json`,
7 observaciones × 8 ciclos, mismo init. En el **real**, I(E;B)=0 bits y std(|l−r|)=0.0000 en
*todo* ciclo 1–8: el canal DN está clavado desde el primer paso, no es solo el equilibrio. En el
**shuffled**, la entropía de signo sube a ~0.985 bits (ciclo 3) y se asienta en ~0.59 bits — el
nulo sí "se deja modular" por el ambiente, aunque con fuerza ruidosa (~0.001) y sin dirección.

**Plasticidad (tensión activada):** `artifacts/fly_loop_plastic.json`, 12 episodios, misma
lectura. El aprendizaje mecánico ocurrió y está verificado (escalas KC→MBON11 1.0→0.735) pero
**no tiene consecuencias conductuales**: pasos 9, switches 0, readout 0.0320/0.0007 idénticos al
correr sin plasticidad. La predicción de Lewin "tensión>0 ⇒ locomoción>0" **no se cumple en esta
implementación**: el aversivo modifica `p`, pero el atractor recurrente absorbe el canal del
cuerpo fúngico antes de que alcance el comando.

**Veredicto Lewin cuantificado.** La libertad de Lewin no es "variación" a secas; es movimiento
**dirigido por valencias** dentro del espacio vital. El par real/nulos lo aísla en dos mitades
incompletas: el **real** tiene *estructura sin movilidad* — una barrera lateral estructural que
no destaca frente al nulo (0.032 vs 0.001–0.125 de pesos; retractado como firma, §5.2) y una
fuerza de región nula (0 bits E), como un campo con valencias fijas y cero
tensión→locomoción; el **shuffled** tiene *movilidad sin estructura* — ~0.6 bits de variación
genuina pero de fuerza insignificante y sin dirección (ruido, no valencia). Ninguno tiene
"libertad" completa; lo único que separa al real de los nulos en esta lectura es que **floodea
menos** (densidad 0.67–0.74 vs 0.81–0.84), un patrón de concentración, no una propiedad
operativa de lo firmado.

**Qué haría falta** (escotilla honesta, no cautela de redacción): tensión que alcance el comando
— vale de leer completa la rama motora (los 708 `vnc_motor`, no 4 DNs) y el canal
PLASTICIDAD→comando no debe disolverse en el atractor: o (a) muestreo transitorio de la lectora
(la información sí existe en ciclos 1–3 en el shuffled; si el real también la tiene, hay dónde
medir), o (b) spiking/no-equilibrio donde el atractor no borre la señal. La fórmula para el
eventual número final, enunciada: **libertad = (regiones alcanzables del espacio vital bajo
valencias activas)/(regiones totales)**, con componentes $I(E;B)/H(B)$, fuerza por región, y
barreras = pares (obs, comando) congelados.

### 5.4 La lectora completa (708 motores) cierra el hueco de los 4 DN (2026-09-17)

Objeción de revisor más fuerte: la "decisión" salía de 4 neuronas (DNp20+DNpe017). Cerrada de
raíz: lectora = proyección fija sembrada (Rademacher, semilla 21) sobre **toda la población
motora real** `vnc_motor` (**708 neuronas**), idéntica para los tres controles. Todo con la
misma lectura graduada T=0.3. Artefactos: `artifacts/fly_loop_motor.json` (CartPole, 8 eps) y
`artifacts/fly_loop_motor_transient.json` (probe I(E;B), 15 obs × 3 inits × 8 ciclos).

- **CartPole con lectora motora: decisión constante en ambos.** real y shuffled juegan acción
  fija (margen 0.2187 vs 0.2325, densidad 0.677 vs 0.739, 10 pasos, switches **0.000**). Ojo de
  bitácora: la primera corrida reportó switches 0.104 — era un artefacto de `prev_action=0`
  inicial (el primer paso cuenta como "cambio"); corregido midiendo el cambio entre decisiones
  consecutivas excluyendo la primera.
- **I(E;B) con la lectora completa: el entorno aporta 0 a la decisión real.** Fijado el init,
  variando las observaciones, la proyección motora real da std sobre obs = **0.0000** en todos
  los ciclos — el diseño del hueco no era la lectora. Las tres clases de nulo responden finito
  pero sub-umbral: nulo de pesos (semilla 3) 0.0048, nulo topológico 0.0019, pesos-al-azar
  0.0009 (cada una de una construcción; `artifacts/fly_loop_null_dist.json`): **ninguna cruza
  el umbral de decisión** (entropía de signo 0 bits en las cuatro topologías, ciclos 3 y 8).

**Resultado afilado (y contra-intuitivo para el story naive):** el MaleCNS real es el **más**
insensible al ambiente de los cuatro topologías probadas (0.0000 < 0.0009 < 0.0019 < 0.0048).
Bajo esta lectura, la topología real **clava por completo su comando motor de la retina**.
Lewin cuantificado, tercera vez y ahora con la muestra completa:

  **B = f(P) exactamente para el real** ($I(E;B)=0$), mientras nulos y azar no alcanzan
  dirección (0 bits de decisión) porque su respuesta es fuerza sin umbral. Libertad = 0 en esta
  lectura para las cuatro — pero cero *estructurado* en el real (margen fijo 0.22) y cero *sin
  forma* en los controles.

Caveats que no cambian el veredicto pero sí su alcance: es el equilibrio de la lectura graduada
síncrona — el transitorio de red completa, spiking/LIF o muestreo del transitorio temprano no
están cubiertos; la proyección motora es engranaje declarado, con semilla fija anterior a
cualquier comparación e idéntica para todos los controles; y los tres nulos son construcciones
unitarias (una semilla cada uno) — el orden 0.0000 < 0.0009 < 0.0019 < 0.0048 es direccional,
no de precisión. **[Superado por §5.5, 2026-09-17: el orden entre nulos no sobrevive
—los que conservan la adyacencia son indistinguibles— y el `0.0000` del real se resuelve a
4.71e-08; el nulo rotulado «de pesos» era en realidad topológico.]**

### 5.5 Dónde se detiene el entorno: la anatomía fija el contraste; la ganancia fija el nivel (2026-09-17, título corregido 2026-09-18 por §5.6)

> **El titular original («la barrera es anatómica, no sináptica») quedó refutado por
> E0 en su forma absoluta y se reescribe así: el **contraste** con los nulos
> sí es anatómico —confirmado con el control que faltaba (E4)—, pero el **nivel absoluto** de
> atenuación es de la ganancia, no de la anatomía. Léase esta sección con §5.6 al lado.**

§5.4 cerró la objeción de la lectora (4 neuronas → 708 motoras reales) y dejó tres cosas
abiertas: la escotilla (b) de §5.2 —disparo estocástico, fuera del equilibrio— nunca medida;
unos nulos de **una sola semilla** cuyo orden el propio texto llamó «direccional, no de
precisión»; y, la más grave para el proyecto, que las sondas transitoria y de nulos **no
tenían script**: eran corridas ad-hoc, así que sus artefactos no eran regenerables (la
convención del repo es que toda figura/tabla se regenera desde `analysis/` + `data/`). Las
tres quedan cerradas por `analysis/fly_loop_probe.py` (modos `decay`, `spike`, `paths`) y por
`--stochastic` en `fly_loop_env.py`. Artefactos: `artifacts/fly_loop_probe.json` (10
topologías × 8 observaciones × 12 ciclos; `decay` determinista y `spike` con 8 ensayos) y
`artifacts/fly_loop_paths.json`.

**1. El «0.0000» de §5.4 no es cero: es 4.71e-08, y no es saturación.** Medido en float64,
mismo init, misma lectura graduada (T=0.3, τ=0.5), divergencia = desvío medio entre las 8
observaciones, ciclo 12:

| topología | semillas | divergencia bulk | divergencia motora | transferencia | ciclo de llegada |
|---|---|---|---|---|---|
| **real** (MaleCNS firmado, colnorm) | — | 1.242e-02 | **4.71e-08** | **3.79e-06** | 3 |
| nulo de **pesos** (adyacencia intacta, pesos permutados) | 0,1,2 | 1.248e-02 | 1.75e-07 – 3.86e-07 | 1.4e-05 – 3.1e-05 | 3 |
| nulo de **pesos al azar** (adyacencia intacta, magnitudes y signos redibujados) | 0,1,2 | 1.252e-02 | 1.65e-07 – 4.16e-07 | 1.3e-05 – 3.3e-05 | 3 |
| nulo **topológico** (grados de salida intactos, blancos redibujados) | 0,1,2 | 1.188e-02 | **1.04e-03 – 1.18e-03** | 8.7e-02 – 9.9e-02 | **2** |

`motor_live_frac = 1.000` en las diez topologías: **ninguna** célula motora está saturada —
todas viven estrictamente dentro de (0,1). La orden no está congelada por saturación; está
**atenuada**, y la atenuación ahora tiene número. Cotejo con lo ya escrito: la «fuerza por
región» que §5.3 reportó como ~0.0009–0.0013 para el *shuffled* es exactamente el nulo
topológico de esta tabla (1.04e-03 – 1.18e-03) — la corrida ad-hoc se reproduce bajo el script
comiteable, y lo que cambia es que el `0.0000` del real se resuelve a 4.71e-08.

**2. Los nulos no son tres clases: son dos.** Permutar los 25.56 M de pesos, o redibujarlos
enteros con signo nuevo, deja la atenuación **dentro de un orden de magnitud** del cerebro
real. Redibujar los **blancos** la sube por **2×10⁴**. Bajo esta lectura el discriminador de
la transferencia entorno→orden es el **cableado**, no los pesos ni los signos — una respuesta
distinta de la de §5.1, donde el signo era el discriminador de la *inundación*. Las dos
conviven: el signo decide cuánta actividad hay, la topología decide a dónde llega.

**3. El mecanismo, medido y no inferido: no hay camino monosináptico de la retina al
músculo.** (`--mode paths`, sobre la adyacencia real.)

- aristas directas retina→motora en el MaleCNS: **0** (de 65,947 aristas de salida de las
  4,020 fotorreceptoras);
- primer contacto a **2 saltos**: 23 de 708 motoras; a 3 saltos, 700; a 4, las 708;
- el nulo topológico **fabrica ~284** aristas directas ojo→músculo (65,947 × 708/164,587).

Los ciclos de llegada de la tabla 1 son exactamente eso: el real y los nulos que conservan la
adyacencia recién mueven la orden en el **ciclo 3** (dos saltos, porque los bits de retina
entran al *drive* un ciclo después de fijarse), el nulo topológico en el **ciclo 2** (un
salto). **Los nulos no parecen «más libres» por ser mejores: parecen más libres porque
cortocircuitan la jerarquía sensorio-motora.** La profundidad sináptica que el cerebro real
mantiene entre el ojo y el comando *es* la barrera.

**4. Escotilla (b) cerrada, en negativo, y con el número que la explica.** Con
`--stochastic` la sigmoide se lee como **probabilidad de disparo** (Bernoulli): el estado ya
no cae al punto fijo graduado que absorbía la retina. Con números aleatorios comunes entre
observaciones (así la diferencia aísla la señal, no el ruido), dos observaciones distintas
producen trayectorias que difieren en:

| topología | neuronas bulk que cambian | de ellas, **río abajo** de la retina | motoras que cambian (de 708) |
|---|---|---|---|
| real | 2,537 | **509** | **0.00** |
| nulo de pesos | 2,508 – 2,522 | 481 – 494 | 0.00 |
| nulo de pesos al azar | 2,518 – 2,536 | 490 – 508 | 0.00 – 0.03 |
| nulo topológico | 2,384 – 2,398 | 356 – 370 | 0.78 – 1.71 |

(La columna «río abajo» resta la contribución exacta de la propia retina fijada: 2,027.8 bits
de diferencia por par, calculada del codificador, que es también el valor exacto del ciclo 1
en las diez topologías — el descuento no es una estimación.)

Esto separa las dos explicaciones posibles del cero, que son afirmaciones **distintas** sobre
el cerebro: no es que la entrada sea sub-cuántica y no alcance a voltear una sola neurona —
voltea 509 río abajo, el 0.32 % del cerebro no retiniano— sino que **la avalancha muere antes
del comando**. Ni una de las 708 motoras cambia. Y el ruido sí llega: la entropía de decisión
es 0.954 bits en el real (0.835–1.000 en las diez topologías) con un desvío intra-observación
de 0.416 contra un margen determinista de 0.0569 — **el ruido de disparo vale ~7× la señal**.
El comando varía; nada de esa variación es ambiental.

**5. Lewin cuantificado, cuarta pasada.** $I(E;B)/H(B) = 0 / 0.954$ bits. La orden tiene
variabilidad, y toda es ruido: fuerza sin valencia. Y la distancia a la libertad ahora es un
factor, no un adjetivo — para que el entorno voltee una decisión, la dispersión del margen
entre observaciones tendría que superar el propio margen: en el real es 7.5e-08 contra 0.0569
(**7.6×10⁵ corta**), y hasta en el nulo topológico, el más permeable, queda corta por
**8.9×, 16.7× y 22.2×** en sus tres semillas. Las **diez** topologías juegan la misma acción en las 8
observaciones.

**6. Lo que esto corrige de §5.2 y §5.4.** `null_rewire` —el único nulo del código comiteado,
usado como «shuffled» en todo `fly_loop_env.py`— **redibuja los blancos y además permuta los
pesos**, mientras su docstring afirmaba que conservaba la adyacencia. Es un nulo topológico.
Corregida la docstring; y **todo número de §5.2/§5.4 rotulado «nulo de pesos» que venga de esa
función está mal rotulado**: es topológico. En consecuencia: (a) el orden entre nulos que §5.4
reportó (0.0009 < 0.0019 < 0.0048) **no sobrevive** — los nulos que conservan adyacencia son
indistinguibles entre sí (rangos solapados) y el topológico está cuatro órdenes arriba, no un
escalón; (b) la dirección que §5.4 sí afirmó —el real es el más insensible de las topologías
probadas— **sobrevive**, ahora contra seis nulos de adyacencia y tres topológicos en vez de
contra un sorteo.

**7. Alcance honesto.** El cerebro real es **n=1**: los 4× que lo separan de los nulos de
adyacencia (4.71e-08 contra 1.65e-07–4.16e-07) son un sorteo contra seis, y no los defiendo
como significativos; lo que carga peso es el factor 2×10⁴ contra el nulo topológico, que
además tiene mecanismo contado (punto 3). Todo esto es el régimen síncrono, colnorm, T=0.3,
τ=0.5, un solo init, con codificador y lectora declarados como ingeniería (semillas fijas
anteriores a cualquier comparación, idénticas para las diez topologías). Un par de las 8
observaciones colisiona en el codificador (0 bits de diferencia de 4,020), lo que diluye
levemente las medias de las tablas 1 y 4 sin tocar ningún contraste. Y sigue en pie lo que
§5.4 ya decía: nada de esto cubre integrate-and-fire biofísico ni el transitorio de una red no
sincronizada.

> **Revisión y diseño de continuación (2026-09-18):**
> `sources/fly-arc-diseno-de-experimentos-2026-09-18.md` — dos diagnósticos estructurales
> (se instanció la Definición 1, no la 7; y se midió a esfuerzo constante, que la
> Observación 2 declara no identificante) y seis experimentos con su falsador, ordenados.
> Nada de lo que sigue en §6 se contradice ahí; lo que cambia es el alcance de §0.

### 5.6 Las dos mitades del titular, separadas (E0 y E4, 2026-09-18)

Dos experimentos preregistrados en
`sources/fly-arc-diseno-de-experimentos-2026-09-18.md`, corridos con
`analysis/fly_loop_probe.py` (`--mode gain` y el nulo `shortcut`). Artefactos:
`artifacts/fly_loop_gain.json`, `artifacts/fly_loop_shortcut.json`. Resultado: **uno confirma
el mecanismo, el otro refuta el encuadre**, y por eso valía correr los dos.

#### E4 — el control que faltaba CONFIRMA la lectura de profundidad

La objeción era que el nulo topológico destruye la anatomía **globalmente**, así que atribuir
su transferencia $2\times10^4$ mayor a las aristas monosinápticas retina→motora que fabrica
era un control de menos. El nulo `shortcut` mueve **sólo eso**: retarget de $\sim$284 aristas
de salida retinianas al *pool* motor —el número que el nulo topológico produce en
esperanza—, conservando grados de salida, pesos y todo lo demás.

| topología | $d_{\text{bulk}}$ | $d_{\text{motor}}$ | transferencia | vs. real |
|---|---|---|---|---|
| **real** | 1.241618e-02 | 4.709e-08 | 3.79e-06 | — |
| **shortcut** (3 semillas) | 1.2417e-02 | 8.07e-04 – 1.05e-03 | 6.5e-02 – 8.5e-02 | **17,100× – 22,300×** |
| topológico (3 semillas) | 1.188e-02 | 1.04e-03 – 1.18e-03 | 8.7e-02 – 9.95e-02 | 23,100× – 26,200× |

**Mover 284 aristas de 25.56 M —el 0.001 % del grafo— recupera el 65–97 % de la transferencia
del nulo topológico completo.** Y la comparación está limpia como ninguna otra del arco: la
divergencia *bulk* queda **idéntica a cinco cifras** (1.241618e-02 contra 1.241685e-02),
mientras el nulo topológico sí la movía (1.188e-02). O sea: la dinámica de fondo no cambió,
cambió sólo por dónde llega. **La profundidad sináptica entre el ojo y el comando es el
mecanismo**, y ahora con el control que lo aísla.

#### E0 — el barrido de ganancia REFUTA el encuadre absoluto

La columna-normalización fija la masa $\ell_1$ de cada columna en 1, o sea **fabrica**
$\rho=1$. Reescalando la matriz normalizada por $g$ (de modo que $\rho\approx g$):

| $g$ | transferencia | razón a $g=1$ | $g^3$ | densidad |
|---|---|---|---|---|
| 0.50 | 2.199e-07 | 0.058 | 0.125 | 0.188 |
| 0.90 | 2.229e-06 | 0.588 | 0.729 | 0.212 |
| **1.00** | **3.793e-06** | 1.000 | 1.000 | 0.220 |
| 1.10 | 6.597e-06 | 1.739 | 1.331 | 0.230 |
| 1.50 | 8.074e-05 | 21.29 | 3.375 | 0.299 |
| 2.00 | 5.238e-04 | 138.1 | 8.000 | 0.443 |

La transferencia **no es plana en $g$**: se mueve **2,382×** sobre un rango de ganancia de
$4\times$, con exponente efectivo $\approx5.6$ — **más empinado que el $g^3$** que predeciría
el decaimiento geométrico sobre los tres saltos medidos, porque la densidad también sube
(0.188→0.443) y con ella se corre el punto de operación de la sigmoide, que compone. La regla
de decisión preregistrada («plana ⟹ sobrevive la lectura anatómica; $\propto g^3$ ⟹ es la
ganancia») no dispara limpio en ninguna de sus dos ramas, y la lectura honesta es la que queda
en el medio: **el nivel absoluto de atenuación es una propiedad de la ganancia que la lectura
fija, no de la anatomía.**

#### Síntesis, que es la corrección al título de §5.5

> **La anatomía fija el CONTRASTE; la ganancia fija el NIVEL.**

Lo que es anatómico y está ahora bien controlado es la **brecha entre el cerebro real y sus
nulos** (E4: 284 aristas la explican casi entera). Lo que **no** es anatómico es el número
$3.79\times10^{-6}$ en sí: a $\rho=2$ vale $5.24\times10^{-4}$. Decir «la barrera es
anatómica» sin decir a qué ganancia es la afirmación que las moscas reales contradicen
volando; decir «el real atenúa $2\times10^4$ veces más que un grafo con atajos» es lo que los
datos sostienen.

*(Alcance: los nulos se midieron sólo a $\rho=1$; que el contraste sobreviva en todo el rango
de ganancia no está medido, aunque a $\rho=2$ el real sigue $\sim125\times$ por debajo de los
nulos a $\rho=1$.)*

## 6. Riesgos / honestidad

- El puente del paper es para AC con alfabeto finito y regla única global; un conectoma
  tiene regla **per-neurona** (cada neurona es su propia tabla) y estados continuos
  (o binarios con umbral). Extrapolar la Prop. 1 a eso es **propuesta**, no teorema:
  necesita su propia verificación (mecanización o al menos formalización del mapa). El
  94.4% de la sonda es evidencia preliminar en una configuración (k=2, 10% activo, semilla
  0), no una demostración: cuantifica agreement extendional entre dos reglas de umbral
  sobre el mismo grafo, y el desacuerdo restante es esperable (los vecindarios de grafo se
  solapan de forma arbitraria, al contrario de los one-hot de grilla).
- Los signos de sinapsis no están completos en FlyWire (el mapeo de neurotransmisor por
  sinapsis es de 2024 y cubre la mayoría pero no todo; Eckstein et al., *Cell* 187:2574,
  2024, doi:10.1016/j.cell.2024.03.016 — precisión 87% por sinapsis, 94% por neurona).
  Gap conocido, documentado al usar el signo.
- La naturaleza "booleana" (ACh excitatorio vs GABA/glut inhibitorio) da una primera
  versión dura; la versión con pesos reales requiere el grafo ponderado completo.
- **`null_rewire` es un nulo TOPOLÓGICO, no de pesos** (corregido 2026-09-18; esta viñeta
  afirmaba lo contrario y contradecía a §5.5.6 del propio archivo). Redibuja los blancos
  **y** permuta los pesos, conservando sólo los out-grados; la docstring del módulo ya está
  corregida. Donde esta nota diga "nulo de configuración" o "nulo de pesos" para un número
  que salga de esa función, léase **topológico**. Los tres nulos separados (pesos /
  topología / pesos al azar) los construye `fly_loop_probe.py`. Un resultado que sólo se
  sostiene contra una semilla de nulo no es un resultado.
- **Escalera de afirmaciones (de fuerte a débil):** (1) medido: real input-insensible
  (I(E;B)=0, std 0.0000) en DN y motor, todos los ciclos, determinista — *no depende de
  semillas*; (2) medido condicional a lectura: los nulos floodean más (0.81–0.84 vs 0.67–0.74)
  y responden finito-sub-umbral (0.0009–0.0048, 0 bits de decisión) — *direccional, una
  construcción por clase*; (3) retractado: lateralidad estructural "genuina" (0.032 vs 0.001)
  era semilla-3 — *el real cae dentro de la distribución del nulo (0.001–0.125)*.
- **Pseudoreplicación.** El real tiene punto fijo único ⇒ sus 8 episodios no son 8 muestras
  independientes; n=8 es una sola muestra determinista. No citar episodios como replicación
  para el real.
- **"Libertad=0" es de ESTA métrica.** Operacionalizamos libertad como I(E;B) + márgenes de
  decisión bajo clamp DC. Los objetos de libertad del paper (T_c=σ_min(C), repertorio
  compartido entre agentes) NO se han medido aquí — "libertad=0" no se extrapola al paper.
- El supuesto de signo es fuerte: 82.5% de las fuentes sin neurotransmisor conocido se tratan
  como excitatorias (+1); la columna-normalización l1 sobre |·| fabrica el borde ρ=1 (§5.1).
  Es una asunción de lectura, no un dato.
- Nada de esto toca el paper todavía: es un experimento de conectoma como instancia
  externa, exactamente la clase de prueba que §6.4 dice que falta. (Compatible con §0:
  la *motivación* es esa clase de prueba; el *estatus* es que aún no la da — ver
  `sources/fly-arc-diseno-de-experimentos-2026-09-18.md` §1.)
## 7. Experimentos falsables sobre el conectoma + mapa de proyectos (2026-09-16)

### 7.1 Cómo probar/refutar la teoría sobre el dataset

El paper §5 separa tres clases: teoremas (caen solo por error de prueba), definiciones
(caen por inútiles) y **apuestas sobre el mundo** — las únicas que una medición puede
tumbar. Tres de esas filas dicen literalmente "**no probada contra ningún sistema
externo**"; el conectoma ES el sistema externo que falta. Mapa fila→experimento:

| Apuesta (§5) | Estado en el paper | Experimento sobre conectoma | Qué la refuta |
|---|---|---|---|
| AC = atención a $T\to0$ (Prop. 1) | sostenida (solos LifeGPT) | dinámica-grafo (lectura 3); **calentar/enfriar** la atención del grafo: tolerar enfriar, perder la regla al calentar, colapso en la fusión $T$ | exactitud que no caiga al calentar, o que caiga al enfriar |
| Acoplamiento cruzado no desplaza la tasa de la brecha | sostenida (única instancia softmax propia) | mosca encarnada en bucle cerrado (NeuroMechFly+conectoma: quimiotaxis/optomotor): tasa de cierre de brecha vs espectro de $J$ acoplado; cruce donde $R_0=1$ | tasa cuyos multiplicadores no sean autovalores de $J$; cruce que no coincida con $R_0=1$ |
| Juego saciado multiestable en abierto (7/24) | **no probada externo** | activación del conectoma desde muchos inicios aleatorios (lectura 1); contar atractores | barrido que converja siempre al mismo punto |
| Repertorio compartido ≠ identidad ($T_c=\sigma_{\min}(C)$) | **no probada externo** | dos agentes con igual dinámica-conectoma: onset de diferenciación $>T_c$; amplitud en $1.95$–$2.15\times$ | pareja simétrica estable con $T>T_c$; onset discontinuo; amplitud fuera de rango |
| Retardo y signo ($bc>0$ nunca; $bc<0$ puede) | **no probada externo** | latencia en el canal sensorial; bloques signados (ACh+/GABA−, datos adultos) | $bc>0$ que un retardo desestabilice; $bc<0$ que ninguno lo haga |
| Continuidad en el filo: $\rho(J)=1$ | teorema condicional | radio espectral del $J$ linealizado a ganancia fisiológica (larval sin signo: 92%→satura, sonda) | conectoma a ganancia real con $\rho\ll1$ (disuelve) o $\gg1$ (explota) |

**Lectura preliminar de la sonda (actualizada con §5.1, tres datasets):** el grafo larval
sin signo **inunda** (~92%) y el MaleCNS sin signo también (~99.8%) — no viven en el filo.
La lectura firme (el conectoma como CA de atención **normalizada con signo**) confirma la
hipótesis: worm (0.81) y MaleCNS firmado (0.90) no inundan, y el signo baja ρ colnorm a
0.975 (worm) aunque la normalización ya fabrica el borde (Perron-Frobenius ⇒ 1.000 en
no-negativo). El experimento que decide si la fase adulta signada mantiene el filo queda
**contestado en dirección "el signo es el discriminador"**, con una advertencia honesta:
ρ≈1 viene de la lectura normalizada, no de los conteos crudos.

### 7.2 Proyectos relacionados (búsqueda web, 2026-09-16)

Ciencia real (repos con validación):
- **Lappalainen et al. 2024**, *Nature* doi:10.1038/s41586-024-07939-3 — `TuragaLab/flyvis`:
  red posterior constrainida por conectoma del sistema visual (45,669 neuronas, 64 tipos,
  1.5M conexiones), predice actividad real en 26 estudios. = lectura (1) de §2: $p$=actividad,
  $W$=conectoma, tarea=movimiento (el acoplamiento al entorno).
- **Shiu et al. 2024**, *Nature* doi:10.1038/s41586-024-07763-9 (+ `eonsystemspbc/fly-brain`):
  LIF de cerebro entero adulto (139k/50M), predice feeding/grooming verificado en vivo.
- **FlyGM / flyGNN**, NeurIPS 2025 + arXiv:2602.17997 (`sites.google.com/view/flygm`):
  conectoma entero como GNN recurrente ($M_t=WH_t$) con PPO controlando mosca MuJoCo;
  mejor sample-efficiency que redes no-conectoma (sesgo inductivo estructural). **Es la
  lectura (2) de §2**: mosca como núcleo de cálculo dentro de un mundo.
- **Loihi 2 (Sandia)**, arXiv:2508.16792: FlyWire completo en 12 chips neuromórficos;
  el grafo corre más rápido que vida real, más cuanto más disperso.
- **NeuroMechFly v2** (EPFL): cuerpo biomecánico + sistema visual conectoma-constrainido,
  *chasing* entre moscas.
- **Eon Systems**, mar-2026: FlyWire+LIF+NeuroMechFly en MuJoCo, bucle cerrado
  sensoriomotor, 91% fidelidad conductual — con **crítica seria** (LessWrong, "No, we
  haven't uploaded a fly yet"): los comportamientos dependen de controladores pre-entrenados
  de NeuroMechFly, no del conectoma. Esa disputa = la frontera metodológica que nuestro
  experimento debe navegar.
- **MaleCNS 2026**, Berg et al., *Cell* doi:10.1016/j.cell.2026.08.015:
  **166,691 neuronas** — 11,691 tipos, grafo de **25.6M aristas entre 166,391**
  neuronas (PMC12636603) — brain + nerve cord proofread, con
  `fruitless/doublesex`; trigger de todo lo viral (publicación oficial
  sept-2026, blog Google Research 2026-09-03).
  Tres números conviven y no son el mismo: 166,691 (censo del paper), 166,391
  (nodos del grafo de conectividad), **164,587 / 25,563,197** (grafo de trabajo de
  este arco: sólo extremos con `status='Traced'` —filtro en
  `analysis/fly_loop_env.py`, no en el dataset—).

**Entornos controlados con el MaleCNS (el "último conectoma" inmerso en ambientes)** — lo
diferencio de la lista anterior (que mezclaba todo) porque estos corren el MaleCNS, no
FlyWire, y es exactamente el objeto de §3.1:

- **`nftechie/doomfly`** (2026, MIT, 146★): el MaleCNS **completo** (166,700 neuronas,
  25,582,938 conexiones, "no circuit cropping") controlando un **Doom real (ViZDoom)**:
  frames → 3,335 inputs R1-R6 brillo + 811 R8 color; actividad por las sinapsis reales;
  salida fija DNp20 (giro) + DNpe017 (mover/disparar), declaradas como *interfaz de
  ingeniería, no función motora natural*; daño ⇒ 200 ms aversivo a dos células dopamina
  PPL101, plasticidad adaptada en conexiones KC→MBON11 existentes. **Es el estándar de
  honestidad que nuestra §3.1 exige**: publica resultados negativos ("v6 failed its
  visual, conditioning and survival validation gates"), controles, `data-provenance/`
  con hashes SHA-256 de las 3 entradas MaleCNS y revisión neurocientífica en `docs/`.
  El precedente metodológico directo: qué significa que "funcione" y qué no.
- **`blendi-remade/fly-brain-minecraft`** (2026): el MaleCNS completo dentro de
  Minecraft 1.21.1 (mod Fabric, mob-mosca). Precedente directo de nuestro $E$=Minecraft
  (§3.1); lleva ledger "emergent vs hand-built" con capa REFLEX declarada.
- **`flychess-hq.vercel.app`** (2026, "Chess vs. a Fruit Fly Connectome", GitHub
  `@ErnestoSOFTWARE`): **ajedrez contra el Male CNS v1.0** en el navegador. The wiring is
  never modified and nothing about chess is stored in it — solo se entrena una lectura
  lineal de las neuronas motoras. Es la excepción al patrón reflejo de abajo: el cerebro
  real como sustrato de una tarea cognitiva, con la lectura como única adaptación.
- **`arigony/MaleFlyConnectome`** (2026): el Male CNS v1.0 en **realidad aumentada**
  (browser/AR de mano), prototipo de visualización — el grafo no actúa, solo se mira;
  anota explícitamente "sin IA generativa inventando la biología".
- **`snedea/flybrain`** (2026): FlyWire v783 (139,255 neuronas, 2.7M conexiones) como
  LIF en el navegador (Web Worker), "the fly is not scripted" — sin mundo, solo dinámica.
  No es un entorno; es la línea base de dinámica real-time del hembra.

**Ciencia real (repos con validación), complemento del MaleCNS:**
- **`erojasoficial-byte/fly-brain`** (2026): **FlyWire v783** (139k neuronas, 15.5M
  sinapsis dirigidas ponderadas; adulto hembra) embebida en **NeuroMechFly v2/MuJoCo**
  con arena procedural ("Minecraft-like": cajas y pasillos generados) + visión/olfato/
  gusto/vuelo. El otro extremo del rango de fidelidad física vs juego.

"Flyslop" (memes tras el MaleCNS, sin rigor — pero muestran que el conectoma es un
objeto programable):
- Super Mario 64: `ornata/fly` ("Fly64", autor admite 100% vibe-coded).
- Rubik: @nickwalton00 "trained the fly to solve rubiks cube"; avión: @Henry_J_Brew;
  Beat Saber, Bad Apple, "emotion recognition", etc.
- Los que corren el MaleCNS (Doom, Minecraft, ajedrez) están arriba separados: no son
  slop, son el punto de partida honesto que buscamos.

### 7.3 Verificación de una lista amplia del ecosistema (2026-09-16)

Una fuente externa proponía "la recopilación más exhaustiva" del ecosistema maleCNS. La
verifiqué ítem por ítem (web + repos + papers). Veredicto: en general razonable, con dos
**conflaciones que importan** (hexápodos, ANN de visión) y una entrada **inventada**.

Oficiales/alojamiento — **todos verificados**:
- **NeuPrint** (Janelia, Neo4j): base de grafos de male-cns:v1.0. ✓ (acceso por
  `neuprint-python`, paquete `malecns` de natverse).
- **Neuroglancer** (Google/WebGL): motor de visualización 3D detrás de todo el
  ecosistema. ✓
- **CAVE** (Connectome Annotation Versioning Engine): Dorkenwald et al., *Nat Methods*
  2025, doi:10.1038/s41592-024-02426-z — anotación/proofreading colaborativo por
  materialización temporal (ChunkedGraph). ~2 mil millones de anotaciones, 4 millones de
  ediciones, +500 usuarios. Cliente REST: `caveclient` (PyPI). ✓

Análisis/código — **todos verificados**:
- **natverse (R)**: `malecns`, `neuprintr`, `hemibrainr`; metadata extra (flywireType,
  mancType, hemilineages). ✓
- **Navis (Python)**: morfología + conectividad en notebooks. ✓
- **FlyBrainLab** (Columbia, Lazar): Lazar et al., *eLife* 2021,
  doi:10.7554/eLife.62362 — circuitos ejecutables desde connectome/synaptome, biblioteca
  EOS (olfato adulto/larval), usa Neurokernel como motor de ejecución. ✓

Simulación neuromórfica — **verificado a medias**:
- **Neurokernel** (Givon & Lazar, *PLOS ONE* 2016, doi:10.1371/journal.pone.0146581):
  plataforma GPU/CUDA para emular el cerebro de la mosca; **predata el MaleCNS** (modelos
  basados en hemibrain/larva), no lo corre. "FlySim" como plataforma con ese nombre:
  no verificada. El ejecutor real dentro de FlyBrainLab es Neurokernel.
- **"Robótica hexápoda biomimética con MANC"**: **conflación** (confirmado en segunda
  pasada 2026-09-16). Lo que existe de verdad: (a) el MANC revela los circuitos premotores
  de pata/ala (Cheong et al., eLife 2026, doi:10.7554/eLife.96084: DN→MN directos
  infrecuentes, comunidades por sistema motor; *Nat Neurosci* 2023: 69 MNs de pata con
  212,190 sinapsis de 1,546 preMNs) y, al otro lado, (b) hexápodos con controladores CPG
  de nivel pata (WalkNet/neuroWalknet, basados en datos conductuales de insectos palo y
  Drosophila, tripod/quadruped/pentapod; Ramdya 2017). **Ninguno copia los circuitos
  inhibitorios/excitatorios del MANC**: los CPG son redes osciladoras bio-inspiradas, no
  trasplantes del conectoma a escala sináptica. La predicción del MANC sobre circuitos de
  caminar sí se valida — pero en moscas reales, no en robots (Dallmann et al.,
  bioRxiv 2026.01.04.697356: circuito de caminar hacia adelante predicho por connectoma +
  validación funcional). Camino para robots: FlyGym/FlyGM (simulado, FlyWire) — el robot
  real sigue sin existir. No citar como hecho consumado.
- **ANNs de visión ultra-bajo consumo para drones**: **conflación** (confirmado en
  segunda pasada 2026-09-16). Lo real: (a) el DMN conectoma-constrained del sistema
  visual (Lappalainen et al. 2024, ya en §7.2; Nature 2025, doi:10.1038/s41586-025-08746-0:
  53,000 neuronas, 727 tipos del lóbulo óptico macho); (b) drones neuromórficos con SNN de
  28.8k neuronas desde event-camera, vuelo on-board en Loihi (~7-12 mW activos,
  arXiv:2303.08778). **Pero no existe un trabajo que trasplante la arquitectura exacta del
  conectoma visual al silicio para drones** — (b) es una red espicante diseñada a mano.
- **Loihi 2 (Sandia)** ya en §7.2, arXiv:2508.16792: FlyWire completo en 12 chips. ✓

Juegos/entornos — ya cubiertos en §7.2; dos correcciones a la lista externa:
- **"Gymnasium/OpenAI Gym con MaleCNS"**: distinción clave. **Gym/Gymnasium NO es
  inventado**: es el estándar de facto de la API de RL (Brockman et al., "OpenAI Gym",
  arXiv:1606.01540, 2016; github.com/openai/gym, 37.2k★). Dato de estado: **openai/gym fue
  archivado 2026-04-08** (read-only); el desarrollo vive en
  github.com/Farama-Foundation/Gymnasium (`import gymnasium as gym`, drop-in). **Lo que no
  existe es el *wrapper* de MaleCNS en esa API** — nadie hizo `gym.make("MaleCNS-...")`
  (péndulo/laberinto vs PPO/DQN). El acceso oficial a MaleCNS v1.0 (homepage janelia) es
  `neuprint-python`, `malecns` (natverse R), Neuroglancer, Clio y Cell Type Explorer. Lo
  más cercano es FlyGM, que adapta *flybody* (FlyWire, no MaleCNS) a "gym-like interfaces".
  **Es un hueco real del ecosistema — y una oportunidad de instanciación E (§3.1)**:
  escribir el `Env` de MaleCNS contra **gymnasium** (el fork vivo; no contra gym archivado).
- NeuroCraft/Minecraft = `blendi-remade/fly-brain-minecraft` (MaleCNS real) y
  neurocraft-fly (166.7k), ya documentados.
