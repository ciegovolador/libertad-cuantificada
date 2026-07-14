# Revisión secuencial de `manuscript/paper.md` — 2026-07-10

Lectura completa del paper (2299 líneas), en ventana deslizante de 4 tramos con
solapamiento, desde tres lentes simultáneas en cada pasada: **estudiante de
secundaria** (sin cálculo/álgebra lineal), **revisor de revista matemática top**
(rigor, precisión, consistencia notacional) y **editor de libro** (cumplimiento de
`STYLE_GUIDE.md`, cadencia, carga cognitiva). Objetivo declarado: **máxima cadencia,
mínima barrera de entrada innecesaria**, sin sacrificar rigor.

**Estado: aplicado 2026-07-10.** Todos los hallazgos de esta revisión se corrigieron en
`manuscript/paper.md`, con una excepción deliberada — ver "Acciones aplicadas" al final.

Tramos leídos: L1–620, L600–1100, L1050–1750, L1700–fin (2299).

## Veredicto general

El rigor matemático es sobresaliente y consistente en todo el documento — no se
encontraron huecos lógicos, sobre-reclamos, ni demostraciones incompletas; las
citas están bien atadas a la lista de Referencias (muestreo de ~12, todas
consistentes). El problema real **no es de rigor, es de cadencia y densidad**: el
texto está escrito para un lector que ya sabe adónde va, no para uno que lo
descubre en tiempo real. Los peores puntos de fricción se repiten en un patrón
identificable (ver "Patrones sistémicos" abajo) — arreglar el patrón, no cada
instancia, es la palanca de mayor apalancamiento.

---

## Patrones sistémicos (arreglar una vez, corrige N instancias)

### 1. El Resumen es un solo párrafo de ~50 líneas sin respirar
**[L8–56]** Encadena ocho resultados con punto y coma, sin saltos de párrafo, pese
a que el propio texto ya tiene la estructura "Primero/Segundo/Tercero/Cuarto"
marcada por palabras de transición. **Arreglo de una línea de esfuerzo, alto
impacto:** convertir esas transiciones en saltos de párrafo reales. Cadencia
directa, cero pérdida de contenido.

### 2. Colisión de la letra `S` (y otras) sin renombrar, solo con "aviso de homónimo"
**[L140, L620, y Apéndice A L1075–1076]** `S` nombra tres objetos distintos a lo
largo del paper (numerador del eslogan `S/C`; agregación `Σexp(αᵢ/T)Vᵢ`; parte
simétrica del Jacobiano del juego). Cada colisión está *documentada* con un aviso,
pero un revisor de revista top preguntaría por qué no se renombra al menos uno —
tres colisiones en un mismo símbolo es un problema de higiene notacional, no solo
de documentación. **Arreglo sugerido:** renombrar la parte simétrica del Jacobiano
del juego (la más tardía en aparecer, L620+) a otra letra (p. ej. `Σ_J` o `S_J`),
liberando el símbolo `S` para sus dos usos más tempranos y centrales.

### 3. Falta de ancla de Capa 1 (§VII) al reanudar notación tras una sección larga
Se repite en: **§4.3** (L354, entra directo a Proposición 4 sin prosa previa,
rompiendo el patrón limpio de §3.1/§4.1), **§4.5** (L406, el "ancla" es en
realidad una lista de referencias adelantadas, no una frase intuitiva), **Apéndice
D.3** (L1469, Proposición 14, el peor punto de abandono para un lector no
especialista en todo el documento), y los dos bloques "Nota" de Apéndice G/H
(L1708–1723 empowerment aside, L1950–1969). **Arreglo:** una frase de anclaje de
una o dos líneas, sin símbolos, antes de cada uno de estos cinco puntos —el mismo
patrón que ya funciona en §3.1, Apéndice B y Apéndice E (ver "Ejemplos positivos").

### 4. Términos con `C^1`/citas duras repetidas sin gloss, en vez de gloss-una-vez
`C^1` ("función de clase C¹") aparece sin explicar en L194 y reaparece sin
explicar en L245, L356, L429. Lo mismo con el exponente de Lyapunov (L383,
introducido solo con cita a Oseledets 1968, sin intuición). **Arreglo DRY:**
glosar una vez en la primera aparición (L194 y L383 respectivamente); las
reapariciones heredan el significado sin repetir la explicación ni dejarla vacía.

### 5. §6.1 "Contribuciones" sigue leyendo como spoiler, incluso en su nueva posición
Tras moverse al final del cuerpo (sesión anterior), el objetivo era que ya no
adelantara resultados no definidos. Pero los ítems 6 y 7 (L933–978) **nombran por
primera vez** varios resultados de apéndice (bivector, criterio $m=3$, identidad
de Lagrange) sin haber sido mencionados antes en el cuerpo — para esos ítems
puntuales, §6.1 sigue siendo la primera exposición, no un resumen. **Arreglo:**
o bien mencionar esos objetos de pasada en el §5 (Alcance) que los precede, o
aceptar que esos 2-3 ítems son honestamente "primera mención" y darles un poco
más de anclaje en vez de tratarlos como recuento.

### 6. Prosa en párrafo corrido donde ya existe un patrón de lista que funciona mejor
**[§6.2 Trabajo relacionado, L1005–1025]** y **[§6.3 Mapa de lectura,
L1029–1044]**: ambas son ~20 cláusulas encadenadas por punto y coma en un solo
párrafo. El propio documento ya demuestra, en §4.5.8 (L790–806) y en las tablas de
Apéndice A/H, que el formato de lista/tabla es más rápido de escanear. **Arreglo:**
convertir ambas a listas (una entrada por autor/fuente en 6.2; una entrada por
apéndice en 6.3, como ya insinúa el propio texto con "(A)...(I)").

---

## Hallazgos puntuales de mayor severidad (no cubiertos por un patrón arriba)

- **[L92–102, highschool]** Cuatro términos técnicos sin gloss + tres citas en dos
  oraciones ("psicología computacional", "topocracia", "puntos focales de
  Schelling"). Punto de abandono temprano — está en la Introducción, la parte que
  más lectores nuevos van a leer.
- **[L626–632, math]** Definición 9 ("Reina Roja de reglas") es la única
  Definición en el rango revisado que **no lleva puntero** de demostración/
  verificación, rompiendo la consistencia que sí cumplen Proposición 7/8, Corolario
  5, Observación 7 y Proposición 17 alrededor suyo.
- **[L1908–1912, math]** F.14 dice "Apéndice F.3... un piso más abajo" pero F.3
  está *arriba* de F.14 en el archivo — referencia espacial invertida. Menor pero
  confunde a un lector que navega por los punteros.
- **[L1902, editor]** F.13 (Observación 7) es la única entrada de Apéndice F sin
  símbolo de cierre `∎`/`□`, rompiendo la convención tipográfica del resto de la
  sección.
- **[L716–735, editor]** "Qué dice el ejemplo, en tres frases" promete tres
  frases y entrega un párrafo denso multi-cláusula — el señalizador no coincide
  con lo que sigue, lo cual erosiona la confianza en el resto de los
  señalizadores del texto.
- **[L1150–1158, editor]** Nota sobre Odrzywołek 2026 es una digresión de alcance
  (viola YAGNI/KISS): cita un preprint no adoptado solo por "honestidad de fecha".
  Mejor como nota al pie que como párrafo inline interrumpiendo la discusión de
  entropía.

---

## Ejemplos positivos (para replicar el patrón en los puntos débiles)

- **Apéndice B (L1082–1088)** y **Apéndice E (L1566–1573)**: ambos abren con una
  frase de anclaje limpia, sin símbolos, antes de la primera definición formal —
  el molde exacto que falta en §4.3, §4.5 y Apéndice D.3.
- **§4.5.8 (L790–806)** y las tablas de **Apéndice A/H**: formato de lista/tabla
  corta, legible, con estatus epistémico honesto por celda — el modelo a copiar
  para §6.2/6.3.
- **Proposición 16(v) (Apéndice D, ~L1390–1428)**: refuta explícitamente un
  resultado propio anterior (Prop. 13(a)) — rigor auto-crítico raro y valioso, sin
  ningún problema de estilo.
- **§2.4.4 "Estatus, sin inflar" (Apéndice I, L2144–2167)**: honestidad epistémica
  bien escrita, sin sobre-reclamos — modelo de tono para el resto del paper.

---

## Acciones aplicadas — 2026-07-10

Todos los patrones sistémicos (1, 3, 4, 5, 6) y todos los hallazgos puntuales de esta
revisión se corrigieron en `manuscript/paper.md`:

1. **Resumen** partido en párrafos por capa (Primero/Segundo/Tercero/Cuarto), sin tocar
   contenido.
2. **Términos sin gloss en la Introducción** (*preferential attachment*, "topocracia",
   puntos focales de Schelling) — gloses de una frase añadidos inline.
3. **Anclas de Capa 1 añadidas** en los cinco puntos identificados: §4.3 (antes de
   Proposición 4), §4.5 (frase intuitiva antes de la lista de resultados adelantados),
   Apéndice D.3 (antes de Proposición 9 y de nuevo antes de Proposición 14 — el peor
   punto de abandono detectado), el "Aviso de vacuidad" de Apéndice E, y la Nota de
   *empowerment* de Apéndice H (gloss de información mutua añadido).
4. **Gloss-una-vez** añadido en la primera aparición real de `C^1` (Definición 3, §3.1) y
   del exponente de Lyapunov (§4.3); las reapariciones no se tocaron (heredan el
   significado).
5. **§6.1 ítems 6–7** (Apéndice D/E): añadida una marca explícita de "primera mención,
   no resumen" para no fingir que el lector ya conoce esos objetos.
6. **§6.2 y §6.3** convertidas de párrafo corrido a listas — mismo contenido, formato
   que ya se usaba con éxito en §4.5.8 y Apéndices A/H.
7. **Homónimo de `S`** (Proposición 7, §4.5.5): **renombrado — completado 2026-07-10**
   en una pasada dedicada, verificada término a término. La parte simétrica del Jacobiano
   del juego se escribe ahora `S_J` (también `Ŝ_J` para su estimador en §4.5.7) en todas
   sus apariciones: §4.5.5 (Proposición 7 y lectura de juego, Definición 9 y discusión),
   Proposición 8(v), §4.5.7 (protocolo de medición), §6.1, Apéndice A (fila de la tabla
   `J = S_J + A`), Apéndice D (Corolario 2, Proposiciones 12/13/16, Corolario 4) y
   Apéndice F (F.10, F.11 y demostraciones en D). El aviso de homónimo de la Proposición 7
   se reescribió como nota de notación: `S_J` frente a la `S` de la Definición 2
   (numerador de atención) y a la `S` del eslogan `S/C` de §2.1, que conservan su letra.
8. **"Qué dice el ejemplo, en tres frases"** (§4.5.6): renombrado a "de fondo" (ya no
   promete algo que no entrega) y partido en tres párrafos para dar la cadencia que el
   título original prometía.
9. **Nota sobre Odrzywołek 2026**: movida a nota al pie (`[^eml]`), sacándola del flujo
   principal de la discusión de entropía (YAGNI/KISS).
10. **Verificados y descartados como falsos positivos**: Definición 9 sin puntero de
    demostración (correcto — las Definiciones no llevan puntero por regla de
    `STYLE_GUIDE.md` §IV) y F.13 sin `∎` (ya lo tenía; posible desfase de línea en el
    reporte original).

---

## Priorización sugerida (si sólo se ataca un subconjunto)

1. Patrón 1 (Resumen → párrafos) y patrón 6 (§6.2/6.3 → listas): más barato,
   impacto de cadencia inmediato en las dos secciones que todo lector atraviesa.
2. Patrón 3 (anclas faltantes en 5 puntos, especialmente Apéndice D.3/Prop. 14 —
   el peor punto de abandono detectado en todo el documento).
3. Patrón 4 (gloss-una-vez de `C^1` y Lyapunov): trivial, elimina fricción
   repetida.
4. Patrón 2 (renombrar la colisión de `S`): más invasivo (toca notación en varias
   secciones), dejar para una pasada dedicada si se decide hacerlo.
5. Hallazgos puntuales de consistencia (Definición 9 sin puntero, F.13 sin `∎`,
   referencia espacial invertida en F.14): correcciones mecánicas de una línea
   cada una.
