src: revisión editorial propia (con fable como lector independiente)
title: Reconciliación de qué es "el resultado central" del paper
o/: Claude Code (sesión 2026-07-17)

# Estatus

**Aplicado.** Cambios ya hechos en `manuscript/paper.md` §6.1 (ítem 1, línea ~1102) y
en el "Advertencia epistémica" (~línea 1203). Esta nota documenta el porqué, no debe
citarse desde el paper.

# El problema

Una revisión de flujo/coherencia (fable, lectura independiente de todo el documento)
encontró una contradicción real: §6.1 llamaba a Teorema 1 "el resultado central" del
paper, mientras que la misma sección, dos párrafos después, decía "no hay teoremas
profundos nuevos en esta lista; la contribución es el marco" — dos afirmaciones que se
cancelan para un lector. Además, la Introducción y la Conclusión nunca mencionan
Teorema 1 en absoluto; ambas foco exclusivamente en las dos libertades cuantificadas
($\mathcal L=1-\gamma$, $|\lambda|=1$), que es lo que el título ("Libertad
cuantificada") también nombra.

# La resolución (decisión del usuario)

El punto del paper es **la definición cuantificada de libertad** — no Teorema 1. Teorema
1 es la pieza técnica que faltaba para extender esa definición al caso en que ambos
jugadores reescriben sus propias reglas (la "etapa 4"), no el motivo de ser del paper.

# Qué se cambió

- §6.1 ítem 1: "el resultado central" → "el resultado técnico central: la pieza que
  extiende la definición cuantificada de libertad de §3–§4 al caso en que ambos
  jugadores reescriben sus propias reglas."
- "Advertencia epistémica": se acotó "no hay teoremas profundos nuevos en esta lista" a
  "fuera del ítem 1, no hay teoremas...", resolviendo la auto-contradicción literal (el
  ítem 1 de la lista *es* un teorema).
- Introducción y Conclusión no se tocaron: ya estaban alineadas con esta lectura (foco
  en las dos libertades, sin mencionar Teorema 1), así que no hacía falta reescribirlas.

# Qué no se hizo (fuera de alcance de esta pasada)

- Promover §4.5.10 (régimen de atención lineal, que cierra todas las hipótesis
  abiertas como teoremas) para que aparezca inmediatamente después de Teorema 1 en vez
  de en la posición 10 de 12 subsecciones — fable lo señaló como una inversión de
  énfasis real (el resultado que sí cierra las brechas lee como nota al pie del que no
  las cierra). No implementado todavía; requiere mover contenido dentro de §4.5, más
  riesgoso que el cambio de framing de arriba.
- Recortar la digresión individuo↔estructura de §1 (Barabási-Albert, "topocracia",
  Schelling) que fable señaló como carraspeo denso que no hace trabajo de carga en el
  cuerpo — no tocado, es un juicio de estilo distinto al de esta reconciliación.

# Referencias

Ninguna — nota interna de proceso editorial, no de literatura externa.
