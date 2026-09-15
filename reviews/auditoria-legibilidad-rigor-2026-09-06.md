# Auditoría completa: legibilidad, cohesión y rigor de revista (2026-09-06)

**Encargo**: auditoría del paper entero — legibilidad, cohesión, y revisión matemática
rigurosa al estándar de una revista de primera línea.

**Qué NO es**: no repite las auditorías de ayer (contraria, conceptual, de insights, y la
independiente con Opus). Aquéllas persiguieron *afirmaciones* y *conexiones*. Ésta pregunta
dos cosas distintas: **¿se puede leer de punta a punta?** y **¿aguanta el rigor de un
referee?**

**Método**: métricas estructurales sobre el archivo vivo, más verificación de cada hallazgo
contra el texto. Los conteos son reproducibles.

---

## Lo primero, porque cambia cómo leer todo lo demás

El paper tiene **5.293 líneas**. El cuerpo (§1–§7) son **1.374** — el **26 %**. El
Apéndice K solo tiene **1.653 líneas: más que todo el cuerpo junto, y el 31 % del
documento.**

Eso no es un defecto de estilo: es la forma del paper. Un referee lo verá en la primera
página y el resto de esta auditoría se sigue de ahí.

---

## P0 — Legibilidad

### P0.1 El resumen tiene 1.275 palabras

Antes del §1 hay **122 líneas / ~1.275 palabras**. Una revista de primera línea espera
**150–250** (300 como techo). Esto es **cinco veces** el máximo.

No es sólo longitud: el bloque hace dos trabajos a la vez —resumen y sumario ejecutivo en
cuatro partes («Primero… Segundo… Tercero… Cuarto»)— y ninguno de los dos con su forma
propia. Un referee que lee 1.275 palabras antes del §1 llega a la introducción ya cansado.

**Prescripción**: un resumen de ~220 palabras, y el sumario en cuatro partes movido a §1
como su cierre, que es donde ya vive su gemelo.

### P0.2 El cuerpo indexa en vez de argumentar

En 15.461 palabras de cuerpo hay **109 referencias hacia adelante a apéndices** — una cada
~140 palabras — y **11** son deferimientos explícitos («el desarrollo vive en el Apéndice
X»).

| destino | veces referido desde el cuerpo |
|---|---|
| Apéndice K | **37** |
| Apéndice F | 15 |
| Apéndice L | 10 |
| Apéndice E | 9 |
| Apéndice C | 9 |

Un lector que siga las referencias no lee un argumento: navega un índice. Y el
§1 lo admite —«es el aparato más largo del paper y vive íntegro en el Apéndice K»—, lo cual
es honesto y a la vez es el síntoma.

**Prescripción**: para cada uno de los 11 deferimientos explícitos, decidir si la
**conclusión** puede vivir en el cuerpo en una o dos frases (y el desarrollo quedarse en el
apéndice), que es la convención cuerpo/apéndice que el propio STYLE_GUIDE fija. Si la
respuesta es «no, hace falta el aparato», entonces el resultado no pertenece al cuerpo.

### P0.3 El mapa es más grande que el territorio

**§6 = 447 líneas.** §2 + §3 juntos = **316**. La sección que explica de qué trata el paper
es más larga que las dos secciones donde el paper hace su trabajo.

Peor: **§6.3 se llama «Mapa de lectura», y son 85 líneas**. Un mapa de lectura dentro del propio paper es una
declaración de que la estructura no se explica sola. Un editor pedirá reestructurar hasta
que el mapa sobre, no que el mapa mejore.

**Prescripción**: §6.1 (contribuciones) y §6.2 (trabajo relacionado) son secciones legítimas
y deben quedar. §6.3 debería desaparecer *reestructurando*, y §6.4 (cobertura Coq, 83
líneas) es material de apéndice o de material suplementario, no de cuerpo.

### P0.4 La densidad de incisos es el cuello de botella real

**1.284 rayas (—)**, o sea **20,5 cada 1.000 palabras**, y **3.709 paréntesis**. La frase
típica lleva un inciso dentro de otro inciso.

El propio STYLE_GUIDE §IX advierte contra el *sprawl* de cautelas; esto es su firma
tipográfica. No es un problema de gusto: cada raya es una interrupción, y a 20 por cada
1.000 palabras el lector reconstruye la oración principal varias veces por párrafo. Es,
probablemente, la causa proximal de que el texto se sienta denso aunque cada frase por
separado sea clara.

---

## P1 — Rigor

### P1.1 «genérica» tiene dos significados en el mismo documento

Se usa **19 veces**. En el Apéndice B es el sentido **técnico** y correcto: *«para una
perturbación **genérica** $\delta_0$ —con componente no nula en el autoespacio de módulo
espectral máximo—»*, con su complemento explícito (*«direcciones no genéricas»*).

Pero el título de la **Observación 14** es *«independencia **genérica** de
$\langle\kappa\rangle_0$ y $\gamma$»*, y lo que prueba es independencia **por
construcción** —ninguna definición de §2–§3 liga $u(\cdot)$ con $W_v$—, sin ninguna medida,
residualidad ni topología. Eso no es genericidad; es libertad de parámetros.

El Apéndice A promete, con todas las letras, *«un símbolo, un significado»*. Éste es el
mismo fallo en **palabras** en vez de en símbolos, y es de los que un referee marca porque
«genérico» es término del oficio en este contexto exacto.

**Prescripción**: retitular a «independencia estructural» o «independencia por
construcción». Es una palabra.

### P1.2 La Observación 10 es un bicondicional sin demostración

De ~66 resultados numerados, **4** no llevan puntero a prueba. Dos son legítimos: la
Observación 14 se prueba por inspección de las definiciones y la Observación 15 **es** un
contraejemplo explícito —ambos autocontenidos—. La Proposición 5 deriva su identidad en el
propio enunciado.

Queda la **Observación 10**, que enuncia un **bicondicional** más una **unicidad** («$b$ es
un mapa gradiente **si y sólo si** $A=cI$, con $c$ único») y cierra con un paréntesis que
*esboza* el argumento —«el álgebra… dado que las covarianzas de rango 1 realizables abarcan
$\mathrm{Sym}(d)$»— y declara qué parte sigue sin mecanizar. Un esbozo entre paréntesis no
es una demostración de un bicondicional. Y el resultado no es menor: es el que sostiene la
lectura «$V_i$ es $C_i$ transportada» de la que cuelga toda la rama saciada.

**Prescripción**: una entrada propia en el Apéndice G, aunque sean quince líneas.

### P1.3 Marcadores de mano suelta

12 apariciones de *obvio / claramente / trivial / evidente*, 6 de *parece / sugiere /
podría*, 3 de *casi todo/siempre*. Es poco para 5.300 líneas y varias están correctamente
usadas (marcando lo que **no** se afirma). Pero en un envío a revista, cada una es una
invitación a que el referee pregunte «¿trivial por qué?».

---

## Lo que está bien, y conviene no romperlo al arreglar lo de arriba

Un informe que sólo acusa no sirve:

1. **62 de 66 resultados numerados llevan puntero de prueba o verificación**, y los 4 que no
   son mayormente auto-contenidos por diseño. Para un documento de este tamaño es
   excepcional.
2. **El estatus epistémico está declarado por resultado** (⊢/◐/∅ en §6.4, con el eslabón
   abierto nombrado en cada fila). Muy pocos papers hacen esto y ninguno lo hace tan fino.
3. **Las cautelas son sustantivas, no rituales.** El «cuarto aviso» de (H1) declara que
   ninguna clausura del apéndice analiza el mapa que (H1) realmente nombra. Eso es
   autocrítica que la mayoría de los papers no publica.
4. **§5 enumera once problemas abiertos con prescripción concreta cada uno.** Es la sección
   más fuerte del paper.
5. **La notación no colisiona**: el Apéndice A desambigua $\varphi$, $S_J$ vs $S$, $\Gamma$,
   y el «espacio-J» ajeno vs el $J$ propio. El único fallo encontrado es P1.1, y es en una
   palabra, no en un símbolo.

---

## Plan, por impacto sobre un envío

| | Acción | Costo | Efecto |
|---|---|---|---|
| **P0.1** | Resumen a ~220 palabras; el sumario en cuatro partes baja a §1 | bajo | el primero que ve un editor |
| **P1.1** | Retitular la Observación 14 («estructural», no «genérica») | una palabra | quita una marca de referee |
| **P1.2** | Demostración de la Observación 10 en el Apéndice G | ~15 líneas | cierra el único bicondicional sin prueba |
| **P0.3** | Disolver §6.3; §6.4 a apéndice | medio | el mapa deja de competir con el cuerpo |
| **P0.2** | Los 11 deferimientos explícitos: conclusión al cuerpo o el resultado al apéndice | alto | ataca la causa, no el síntoma |
| **P0.4** | Bajar la densidad de incisos en §1–§4 | alto | el cambio que más se nota al leer |

**El orden importa**: P0.1, P1.1 y P1.2 son baratos y de efecto inmediato. P0.2 y P0.4 son
el trabajo real, y son el mismo trabajo visto dos veces — el cuerpo defiere porque no puede
sostener el argumento sin el aparato, y compensa con incisos.

Nada de esto se aplicó. Todo toca `manuscript/paper.md` y espera aprobación explícita.
