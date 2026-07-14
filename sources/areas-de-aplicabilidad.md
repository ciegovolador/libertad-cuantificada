src: síntesis (consolidación)
title: Áreas de aplicabilidad — dónde este marco puede ser trabajo fundacional
o/: Claude Code

# Áreas de aplicabilidad

**Propósito de este archivo, distinto de `complejidad-combinatoria.md`:** ese archivo
persigue identificaciones formales (¿es la misma matemática?). Este archivo persigue
**dominios de implementación** (¿dónde se podría construir algo usando este marco como
base?) — no requiere que otro trabajo ya haya llegado a la misma fórmula, sólo que
resuelva un problema que este marco podría formalizar mejor. Estado de cada entrada
marcado explícitamente; nada acá está verificado con el rigor de
`complejidad-combinatoria.md` §7–13 — es una lista de candidatos, no resultados.

## 1. Civilizational Metamaterials (Orban, 2026) — candidato de implementación, no de identificación

**Cita verificada:** Orban, D. (2026). Civilizational Metamaterials: Engineering
Coordination Under Capability Gradients and Structural Turbulence. arXiv:2606.00235.
Aceptado en AGI-26 (Springer LNAI).

**Qué es, verificado leyendo el texto completo (no sólo el resumen):** propone
$R_{\text{eff}}=\beta(1-\rho)(1-\tau)(1-\gamma\rho\tau)$ como ley constitutiva
fenomenológica (los propios autores: "su justificación es empírica, como la ley de
Hooke o la ley de Ohm") para coordinación institucional bajo IA, con umbral
$R_{\text{eff}}=1$ separando régimen "auto-sanador" de "auto-desestabilizante". El
umbral está **heredado explícitamente de teoría de procesos de ramificación /
epidemiología** (Anderson y May, 1991; Hethcote, 2000) — los propios autores dicen que
no es una predicción original. Sin análisis de autovalores, sin radio espectral, sin
Jacobiano, sin conexión a teoría de control ni a atención — ausentes por completo. Sin
validación empírica completada (proponen un piloto futuro, no ejecutado).

**Por qué es candidato de aplicabilidad, no de identificación:** no llega a la misma
matemática que este paper — llega a un ansatz fenomenológico con el mismo *patrón*
cualitativo (umbral en 1) que la epidemiología, aplicado a coordinación institucional
bajo IA. Lo interesante para este proyecto no es la fórmula de Orban, es el
**problema**: "¿cómo diseñar instituciones/protocolos para que la velocidad de
decisión de la IA no supere la capacidad de verificación humana?" — un problema real,
sin resolver rigurosamente, que este paper *sí* tiene la maquinaria para atacar
(Apéndice B, Proposición 4, J.11 con $R_0$ recién agregado) si alguien quisiera
formalizar $\beta,\rho,\tau,\gamma$ de Orban como funciones de $S,C,\gamma,\rho(J)$ de
este marco. No hecho acá — es una dirección de implementación, no un resultado.

**Estado: candidato de implementación, sin desarrollar.**

## 2. Social digital twins — dominio de implementación

Tres candidatos, encontrados por búsqueda (2026-07-13), no leídos en profundidad:

- **"Integrating Social Dimensions into Urban Digital Twins: A Review and Proposed
  Framework for Social Digital Twins."** *Systems*, MDPI, feb. 2025. Paper de revisión
  — mapea el estado del arte en gemelos digitales urbanos que integran dimensión
  social, sin una identificación matemática específica que conectar. Relevante como
  **dominio de aplicación**: un gemelo digital social es literalmente un par
  (persona-vector $p$, entorno-matriz $E$) simulado — el vocabulario de Definición 1
  podría formalizar directamente qué está simulando ese tipo de sistema.
- **"Towards an LLM-Powered Social Digital Twinning Platform."** Springer. Plataforma
  de simulación social con agentes LLM sobre una población sintética. Candidato más
  concreto: si los agentes ya son modelos de atención (Observación 1: la conducta es
  atención), este paper ya tiene la matemática de lo que esos agentes están haciendo
  internamente — implementar la libertad-de-meta/continuación como *métrica de salud
  del gemelo digital* (¿el sistema simulado converge, cicla o escapa?) sería una
  aplicación directa, no especulativa.
- **"Agentic Digital Twins: A Taxonomy of Capabilities for Understanding Possible
  Futures."** arXiv:2601.18799. Taxonomía de gemelos digitales agénticos por tres ejes
  (locus de agencia, acoplamiento, adaptabilidad del modelo) — mismo género que Orban
  (gradientes de capacidad), sin fórmula propia que identificar; útil como mapa de
  dónde encajaría una implementación de este marco dentro del espacio de diseño ya
  mapeado por esa taxonomía.

**Estado: dominio de implementación real, sin prototipo ni formalización específica
todavía.**

## 1b. Orban vs. libertad-de-meta (no vs. J.11/$\rho(J)$) — corrección de blanco

**Hallazgo de esta sesión (2026-07-13):** al comparar la forma algebraica de Orban
($R_{\text{eff}}=\beta(1-\rho)(1-\tau)(1-\gamma\rho\tau)$, producto de fricciones,
umbral en 1) contra las dos cantidades de libertad del proyecto, el mejor blanco
estructural **no es** $\rho(J)$ de la Proposición 4 (criterio espectral/Jacobiano,
J.11 ya lo compara contra $R_0$ epidemiológico) — es **libertad-de-meta**
($\mathcal{L}=1-\gamma$, Definición 4, §3): ambas son de la familia "margen = 1 menos
un producto de fricciones/probabilidades de falla", no de la familia "radio espectral
de una linealización". No verificado si esto es coincidencia de forma superficial o
apunta a algo más profundo — señalado, no reclamado. Ver
`sources/medicion-formal-libertad.md` para el argumento de por qué libertad-de-meta
es de todos modos un objeto distinto (local/dinámico) del resto de la literatura de
medición de libertad.

## 1c. Búsqueda en sociofísica (2026-07-13) — precedentes establecidos, un lead sin verificar

**Precedentes sociofísicos establecidos** (mismo registro "precedente, no
identificación" que J.6/J.7/J.11): modelo de umbral de Granovetter (1978) para acción
colectiva; modelo de mayoría de Galam; dinámica de opinión tipo Ising — todos muestran
transiciones de fase consenso↔polarización al cruzar un parámetro crítico. Ninguno
buscado a texto completo todavía.

**Lead más interesante, no verificable todavía — NO citar sin leer texto completo:**
"Threshold Instability in Large-Scale Human Systems: Quantitative Evidence for
Collapse Beyond Extreme Complexity" (Research Square, preprint, 2026-05-19). Define
una "razón de sobregiro energético-informacional" = presión generativa ÷ capacidad
estabilizadora, contra datos históricos de polities pre-modernas (base Seshat) —
estructuralmente parecido a $(V\cdot N)/C$ de este proyecto. **Bloqueado:** MDPI y
ResearchGate devolvieron 403 en los dos intentos de esta sesión; no hay autores
confirmados ni fórmula exacta verificada — es preprint sin revisión por pares.
Siguiente sesión: intentar Google Scholar cache o Semantic Scholar antes de
considerar esto un candidato real.

## 3. Otros dominios de implementación a explorar (no buscado todavía)

Lista de candidatos a investigar en una sesión futura, ninguno verificado:

- **Moderación de contenido / gobernanza de plataformas**: el mismo problema de Orban
  (verificación humana vs. velocidad de decisión) aparece en moderación de redes
  sociales a escala — candidato de aplicación directa del umbral $\gamma=1$/$R_0=1$.
- **Sistemas multiagente de RL cooperativo/adversarial**: la Reina Roja de reglas
  (§4.5) y el juego lento ya tienen precedente citado en Apéndice J (Balduzzi et al.,
  LOLA/SOS) — buscar implementaciones concretas de MARL donde el criterio de la
  Proposición 8 (umbral $c_0-a_0=2$) sea directamente aplicable como diagnóstico de
  entrenamiento inestable.
- **Sistemas de recomendación / feedback loops de contenido personalizado**: el par
  (persona, entorno) de Definición 1 con auto-destilación (§2.2, $\lambda',\mu'$) se
  parece estructuralmente a un sistema de recomendación con *drift* de preferencias —
  no buscado, candidato de próxima sesión.
- **Redes de confianza/reputación descentralizadas (web3, sistemas de prueba de
  autoridad)**: la "fidelidad de procedencia" $\rho$ de Orban y el criterio de
  controlabilidad de J.10 podrían conectar con diseño de protocolos de confianza — no
  buscado.

**Estado: lista de hipótesis para búsqueda futura, cero verificación.**

**Actualización (2026-07-13, búsqueda parcial antes de límite de herramienta):**
- **Moderación de contenido:** buscado. Existe literatura real (arquitecturas de
  "Governance Gates" con umbrales de confianza escalonados, métricas de velocidad de
  decisión) pero es literatura de industria/*trust & safety*, no teoría de sistemas
  dinámicos — sin formalización espectral/autovalor que citar. Sigue siendo dominio de
  aplicabilidad válido, sin precedente académico encontrado todavía.
- **MARL (inestabilidad de entrenamiento, umbral de autovalor):** búsqueda no
  completada — la herramienta de búsqueda alcanzó su propio límite de sesión a mitad
  de la consulta. Genuinamente sin verificar, no "buscado y vacío". Retomar primero en
  la próxima sesión.
- Sistemas de recomendación y redes de confianza descentralizadas: no buscados.

## 4. Cómo usar este archivo

Ninguna entrada acá se propone todavía para `manuscript/paper.md`. El paper tiene un
lugar natural para esto si se desarrolla — el registro de Apéndice J (identificación
señalada, no desarrollada) sirve para *identificaciones formales*; una sección de
aplicabilidad/implementación sería un tipo de contenido distinto (más cercano a §5,
"problemas abiertos", o a un apéndice nuevo tipo "K" de casos de uso) — no decidido.
Antes de proponer cualquier cosa de este archivo para el paper: (a) leer cada fuente
completa, no sólo el resumen (regla ya aplicada en §1, pendiente en §2 y §3); (b)
distinguir siempre "esto podría implementarse con este marco" (aplicabilidad, lo que
busca este archivo) de "esto ya llegó a la misma matemática" (identificación, lo que
busca `complejidad-combinatoria.md`) — no mezclar los dos registros.
