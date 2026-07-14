**Estado: parte 1 ejecutada 2026-07-10 (mover Apéndice F); parte 2 revisada y descartada
tras lectura en contexto — ver "Ejecución" al final.**

# Plan de reordenamiento — `manuscript/paper.md`

Fecha: 2026-07-10. Alcance del pedido: reordenar el paper **sólo donde haga falta**,
con foco en los apéndices, para mejorar legibilidad y reducir carga cognitiva —
construyendo cada concepto sobre los anteriores— y para consolidar preguntas abiertas /
trabajo futuro / notas meta que hoy aparecen dispersas, sin interrumpir el flujo de
lectura. Esto es un **plan**, no una ejecución: nada de `paper.md` se tocó todavía.

## Veredicto

**El cuerpo (§1–§6) no necesita reordenarse.** Ya se corrigió en una sesión anterior
(las antiguas §1.1–1.3 se movieron al final del cuerpo, como §6) y sigue un orden
estrictamente progresivo: Preliminares → libertad-de-meta → libertad-de-continuación →
alcance/problemas abiertos → contribuciones/mapa. Cada sección usa sólo lo que la
anterior ya definió. No hay nada que mover ahí.

**Los apéndices tienen un solo defecto estructural real** (no cosmético: rompe el orden
lógico afirmación→demostración) y una **dispersión de notas de estatus** (abierto/trabajo
futuro/propuesta) que sí conviene consolidar. Todo lo demás en los apéndices —A, B, C,
D→E, G, H, I, J— ya está en el orden de dependencia correcto y **no se toca**.

---

## 1. El defecto real: Apéndice F prueba resultados que todavía no fueron enunciados

**Hallazgo, verificado línea por línea:**

- `F.15` (línea 2020) demuestra el **Lema 1**, cuyo enunciado formal recién aparece en
  `H.1` (línea 2128) — **108 líneas después**.
- `F.16` (línea 2025) demuestra la **Proposición 5**, cuyo enunciado formal recién
  aparece en `I.1` (línea 2234) — **209 líneas después**.
- El propio preámbulo de F ya delata el problema: dice "Apéndice F. Demostraciones
  (§2–§4, **y Apéndices H–I**)" — prueba contenido de apéndices que todavía no llegaron.

Un lector que sigue el paper de punta a punta llega a F.15/F.16 y lee una demostración
de algo que no ha visto enunciado — tiene que sostener en la cabeza una prueba huérfana,
o saltar adelante a H/I y volver. Es exactamente el tipo de fricción que el pedido busca
eliminar: "construir cada concepto sobre los anteriores."

**Por qué D y E no tienen este problema:** D.2 depende sólo de §4.5 (cuerpo, ya leído);
D y E no dependen entre sí más que D→E (ya en el orden correcto); ninguna prueba de D o
E usa contenido de G/H/I. Confirmado con grep: ninguna referencia hacia adelante desde
D/E hacia G/H/I salvo punteros explícitos tipo "ver Apéndice H" (que son señalizadores
normales, no demostraciones huérfanas — un lector puede ignorarlos y seguir leyendo).

### Arreglo propuesto

Mover el **Apéndice F completo** (F.1–F.16) de su posición actual (entre E y G) a
**justo antes del Apéndice J**, es decir, después de I. Nuevo orden de apéndices:

```
Antes:  A · B · C · D · E · F · G · H · I · J
Después: A · B · C · D · E · G · H · I · F · J
```

Justificación de por qué éste es el único lugar correcto, no uno entre varios:

- F.1–F.14 prueban resultados del **cuerpo** (§2–§5): ya están enunciados antes de
  cualquier apéndice, así que F podría en principio ir en cualquier posición sin romper
  ese subconjunto.
- F.15 y F.16 exigen que Lema 1 (H.1) y Proposición 5 (I.1) ya estén enunciados: eso
  fija un **mínimo** — F no puede ir antes de I.
- Nada en G, H, ni I depende de F (son enunciados + prosa interpretativa; sus propias
  demostraciones, cuando las tienen, están en Apéndice F pero el *enunciado* nunca
  necesita la prueba para tener sentido). Por lo tanto F puede ir inmediatamente
  después de I sin crear un nuevo problema.
- Poner F justo antes de J además mejora la cadencia por otra razón, no sólo por la
  dependencia: agrupa "todo lo que afirma y propone" (A–E, G–I) antes de "todo lo que
  prueba en detalle" (F) y antes de "todo lo que mira hacia afuera" (J) — tres bloques
  de lectura con propósitos distintos, en vez de intercalar un bloque de demostraciones
  técnicas en medio de la exposición conceptual.

### Ediciones mecánicas que este movimiento exige (para que quede consistente, no roto)

1. Cortar el bloque `## Apéndice F. Demostraciones...` hasta el final de F.16, pegarlo
   después del final de I.5 (antes de `## Apéndice J`).
2. Reescribir la primera frase del preámbulo de F: hoy dice *"Los Apéndices D y E son
   posteriores y ya siguen esta convención internamente"* — pasa a ser falso (D y E
   quedan **antes**, no después). Reemplazar por algo como: *"Los Apéndices D y E, ya
   leídos, siguen esta convención internamente (afirmación y prueba conviven ahí); sus
   demostraciones no se repiten aquí."*
3. Actualizar el título de F si se quiere reflejar el nuevo alcance visible: sigue
   siendo exacto ("§2–§4, y Apéndices H–I"), no requiere cambio de contenido, sólo de
   posición.
4. Revisar los punteros `*(Demostración: Apéndice F.n.)*` en el cuerpo y en H.1/I.1 —
   siguen siendo válidos como texto (siguen apuntando a "Apéndice F", no a un número de
   línea), así que **no** requieren edición. Verificar de todas formas con un grep tras
   mover, por higiene.
5. Actualizar `NUCLEO.md`/`MAPA_CONCEPTUAL.md`/`coq/README.md` si citan el orden de
   apéndices explícitamente (grep rápido antes de tocar nada — probablemente sólo citan
   "Apéndice F" por nombre, no por posición, y no necesitan cambios).

---

## 2. Consolidar las notas de estatus dispersas (abierto / trabajo futuro / propuesta)

**No confundir con los "Aviso de homónimo" (8 apariciones).** Esos son notas de higiene
notacional ancladas a un símbolo específico en el punto exacto de la colisión — están
bien donde están, cada una es local y necesaria, y **no se tocan**.

**El problema es otro:** dentro de los Apéndices D y E hay al menos cinco asides de
estatus epistémico —"queda abierto", "trabajo futuro", "propuesta, no [resultado]"—
intercalados en medio de la exposición matemática, cada uno cortando el hilo del
argumento para recordarle al lector qué está probado y qué no. Ejemplos localizados:

- D (líneas ~1258, ~1655, ~1662, ~1729): menciones de "trabajo futuro" y "queda abierto"
  repartidas entre D.1 y D.3, en medio de resultados que sí están probados.
- E (línea ~1836 y su propio preámbulo): "propuesta, no demostrada" se repite en el
  preámbulo de E y de nuevo dentro de E.3.

**Arreglo propuesto (conservador, no agresivo):** no eliminar el contenido — es
información real y honesta que el lector necesita — sino moverlo a **una única
subsección de cierre por apéndice** ("Qué queda abierto" — D ya casi tiene una en la
línea ~1655, sólo hay que consolidar las otras tres ahí; E necesita una análoga al
final de E.4), dejando en el punto original **un solo puntero de una línea** en vez del
párrafo completo (p. ej. "—estatus: abierto, ver 'Qué queda abierto' al final de este
apéndice—"). Esto:

- No pierde ninguna honestidad epistémica (todo sigue estando, sólo que junto).
- Deja que el lector que está siguiendo una demostración la termine sin la interrupción
  de un aside sobre lo que *no* se probó, y decida él mismo si quiere leer el resumen de
  huecos al final del apéndice.
- Es coherente con cómo ya funciona §5 del cuerpo (una única sección "problemas
  abiertos", no dispersa) y con el nuevo Apéndice J (huecos externos consolidados en un
  solo lugar) — extiende un patrón que el paper ya usa bien en otro nivel, en vez de
  inventar uno nuevo.

**No se toca:** §5 (ya es la lista canónica de problemas abiertos del cuerpo, no
dispersa), Apéndice J (ya es, por diseño, la lista canónica de huecos externos), y
cualquier aside de una sola línea que sea genuinamente local (p. ej. una advertencia de
alcance pegada a una fórmula específica que perdería sentido movida a otro lado).

---

## 3. Lo que se revisó y **no** requiere cambio

- **Orden A → B → C → D → E**: cada uno usa sólo lo ya definido en el cuerpo o en el
  apéndice inmediatamente anterior. Sin defectos.
- **G, H, I** (después de mover F): G referencia H hacia adelante, pero como puntero
  normal ("ver Apéndice H"), no como demostración huérfana — es el tipo de forward
  reference que cualquier paper usa sin problema. H y D/E se citan mutuamente por
  contenido (las tablas de H.3 usan resultados de D y de E), y D/E ya preceden a H, así
  que esas referencias son siempre hacia atrás. Sin defectos.
- **Apéndice J**: ya es, por construcción de la sesión anterior, un catálogo consolidado
  de huecos externos con estatus declarado — modelo a imitar en el punto 2, no algo que
  reordenar.
- **§5 vs. Apéndice J**: son dos registros de "lo que falta" con alcance distinto (§5 =
  huecos internos del propio marco; J = puentes con literatura externa) — la separación
  es correcta y no se funde en uno solo.

---

## Ejecución — 2026-07-10

**Paso 1 (mover Apéndice F): hecho.** Nuevo orden confirmado:
`A · B · C · D · E · G · H · I · F · J`. F.15 (Lema 1) y F.16 (Proposición 5) ahora
aparecen después de que H.1 e I.1 enuncian esos resultados — el defecto de
afirmación-después-de-la-prueba está corregido. Se reescribió la frase del preámbulo de
F que decía "Los Apéndices D y E son posteriores" (ahora falsa) por "ya leídos". Grep de
`Apéndice F` en el resto del archivo confirmó que ningún otro punto asumía una posición
relativa — todos los punteros son `*(Demostración: Apéndice F.n.)*`, válidos por nombre,
no por posición. `MAPA_CONCEPTUAL.md`/`NUCLEO.md`/`coq/README.md` no citan el orden de
apéndices, no requirieron cambios. PDF regenerado con `analysis/build_all.sh`, sin
errores, 66→66 páginas (el conteo no cambia, es la misma prosa reordenada).

**Paso 2 (consolidar asides de D/E): revisado y descartado.** Al leer cada aside
marcado en el plan **en su contexto completo** (no sólo el grep de una línea), la
premisa no se sostuvo:

- El aside de apertura de D (línea 1258) es el ancla de Capa 1 exigida por §VII de
  `STYLE_GUIDE.md` — necesaria donde está, no es clutter.
- **D ya tiene** su propia subsección de cierre, `**Qué queda abierto.**` (línea 1655),
  consolidando exactamente lo que el plan proponía crear.
- **E ya tiene** la suya, `**Qué es y qué no es esto.**` (línea 1828) — mismo patrón,
  ya aplicado.
- Los dos asides restantes (línea 1729 en E.3, línea final de la Observación 4 que
  cierra) están pegados a la Observación que los resuelve en el párrafo siguiente
  (Observación 4 y Observación 5 respectivamente) — moverlos rompería el argumento
  local, exactamente el caso que el plan ya marcaba como "no tocar".

Conclusión: D y E ya siguen el patrón de consolidación que este plan iba a introducir.
No había nada que mover sin violar la instrucción de origen ("sólo si hace falta").
Ningún archivo de la parte 2 se tocó.

## Verificación realizada

- `grep -n "^## Apéndice" manuscript/paper.md` → `A,B,C,D,E,G,H,I,F,J` ✓.
- Preámbulo de F ya no dice "D y E son posteriores" ✓.
- F.15/F.16 ahora tienen a Lema 1/Proposición 5 enunciados antes en el documento ✓.
- `analysis/build_all.sh` regeneró `artifacts/paper.pdf` sin errores ✓.
