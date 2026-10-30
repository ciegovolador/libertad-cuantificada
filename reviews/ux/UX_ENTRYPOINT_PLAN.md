# Plan: punto de entrada único y tejido conectivo del sitio

Fecha: 2026-07-11. Documento de decisión y alcance — **no** implementa nada.
Pedido: un solo front door, navegación concepto↔página bidireccional, la
experiencia más fluida posible para un sitio estático `file://` de 9 páginas,
con la pedagogía (que el lector *entienda* las dos libertades) como objetivo.

Parte del estado post-QA 2026-07-11 (`.gstack/qa-reports/qa-report-libertad-pedagogy-2026-07-11.md`):
cada página ya es autocontenida y tiene su callout ELI5, tooltips y link al
glosario. Lo que falta es lo que este documento decide: **el tejido entre páginas**.

---

## 1. Veredicto de arquitectura de navegación

**Recomendación: híbrido rail-liviano + portada — una franja de navegación
persistente y compacta (header, no sidebar) inyectada en las 9 páginas del
registro "fun", más una portada nueva como hub. Ni hub-and-spoke puro, ni
sidebar persistente.**

Evidencia investigada:

- **explorabl.es** (el hub canónico del género) es hub-and-spoke puro y
  *deliberadamente* desordenado ("3 random Explorables", filosofía de juego
  libre). Funciona para un agregador de cientos de piezas ajenas sin orden
  interno. Nuestro caso es el opuesto exacto: 9 páginas propias con un orden
  pedagógico real (el orden de secciones del paper). Copiar el patrón hub-only
  sería importar la desorganización que ellos eligen a propósito.
- **Distill.pub** resuelve navegación *dentro* del artículo (TOC flotante por
  artículo, componentes propios) pero entre artículos sólo tiene el índice de
  la revista — no hay "siguiente artículo recomendado". Nuestro `index.html` ya
  tiene su equivalente (sidebar con scroll-spy, `build_web.py` líneas 13, 460);
  lo que Distill no ofrece —tejido entre piezas— es justo lo que nos falta.
- **3blue1brown.com** es el modelo más cercano al nuestro: índice por temas
  ("Best of" + "All") **más** series ordenadas ("Part 1…"). La lección: el
  lector nuevo necesita una secuencia curada; el lector orientado, un índice
  para saltar. Servir a ambos exige las dos cosas a la vez — por eso híbrido.

Por qué el rail es una franja superior y no un sidebar:

- Los 6 labs usan `.wrap { max-width: ~980–1040px }` con canvas + panel de
  controles (DESIGN.md, "Layout" — explícitamente fuera del alcance de
  rediseño). Un sidebar permanente roba 200–260px horizontales exactamente a
  las páginas que más los necesitan (canvas), y en mobile colapsaría a un
  drawer que duplica trabajo. Una franja de ~48px arriba no toca ningún layout.
- Con 9 páginas, el costo de "¿dónde estoy? ¿qué sigue?" se paga en cada
  página, no sólo en la entrada. Un hub solo obliga al viaje estrella (volver
  al centro para avanzar); el rail da `← anterior · ruta · siguiente →` in situ.
  A esta escala (9, no 90) la franja entera cabe como 9 puntos de progreso +
  dos flechas: no hace falta jerarquía plegable.
- **El paper (`index.html`) queda fuera del rail.** Su registro "legal" es
  decisión de diseño explícita (DESIGN.md, "Two Registers"). Ya tiene su propia
  toolbar (build_web.py:420–433) que lista las 9 herramientas; alcanza con
  sumarle el link a la portada y quitar los `target="_blank"` (ver §5). El
  rail vive en las 8 páginas del registro fun + la portada.

## 2. El punto de entrada único

**Página nueva: `artifacts/web/portada.html`** (script `analysis/build_portada.py`),
registro fun (Fraunces/DM Sans, paleta Chaco). `index.html` **no se toca ni se
renombra**: es el paper, todos los footers existentes ya apuntan ahí, y romper
esos hrefs por un rename no compra nada. La portada se vuelve "la entrada" por
tres vías: README y cualquier link externo apuntan a ella, la toolbar del paper
gana "⌂ Portada" como primer item, y el rail de las 8 páginas fun lleva el
logo-home a ella.

Qué ve el visitante de primera vez (una sola pantalla, sin scroll en desktop):

1. **Título + una frase** (el gancho del Resumen accesible, reescrito a 2
   líneas): "¿Qué significa ser libre, en números? Dos medidas: ¿puedo cambiar
   el mundo? y ¿puedo seguir siendo yo mientras lo intento?"
2. **Tres puertas** (botones grandes, una decisión, no un menú):
   - **"Empezar de cero"** → primera parada de la ruta guiada (§4):
     `campo-lab.html`. Activa el rastro de progreso en localStorage.
   - **"Leer el paper"** → `index.html` (con nota "versión rigurosa; PDF acá").
   - **"Ya conozco esto — llevame al mapa"** → la grilla de abajo.
3. **Grilla de 9 tarjetas** (debajo del pliegue o compacta): una tarjeta por
   página con su frase ELI5 (reusar los textos `.eli5` ya escritos), su número
   en la ruta (①–⑨), y un check de "visitada" leído de localStorage. Coq y
   tabla-periódica marcadas con pill "avanzado"; la de Coq con la advertencia
   `http://` que su docstring ya declara.

La portada es el único lugar donde las tres audiencias (mamá/abuela, lector
3b1b, referee) se bifurcan; después de esa decisión, cada camino tiene su
propio siguiente-paso obvio y no vuelve a preguntar.

## 3. Mapa concepto↔página y huecos actuales

| Concepto (NUCLEO.md) | Sección paper | Página que lo hace tangible |
|---|---|---|
| Conducta `b=(V·N)/C`, campo de Lewin, atención | §2.1–2.2, Def. 1–2 | campo-lab.html |
| Libertad-de-meta, tricotomía Zenón/cinta/Reina Roja, `γ̂` | §3, Def. 3–4, Prop. 2 | meta-lab.html |
| Libertad-de-continuación, `\|λ\|`, 6 destinos del Cor. 1 | §4.1–4.4 | continuacion-lab.html |
| Juego lento LQ, Reina Roja de reglas, `J=S_J+A`, umbral `c₀−a₀=2` | §4.5, Teo. 1, Prop. 7–8 | reglas-lab.html |
| AC duro, clases de Wolfram, Life | Ap. I, H, G | ac-lab.html |
| Puente AC↔atención a `T→0`, bisimulación | Ap. I, Prop. 5/14 | ac-blando-lab.html |
| Los 52 objetos y 69 relaciones | todo | mapa-conceptual.html |
| Regla×destino, estatus ⊢/~/≈/∅/— | Ap. H, Def. 6 | tabla-periodica.html |
| Demostraciones formales | Ap. F | coq/index.html |

Huecos concretos, verificados en el código:

- **Paper→lab: cero enlaces.** `grep -n "lab.html" manuscript/paper.md`
  devuelve vacío; y el autolinker de `analysis/build_web.py`
  (`autolink_xrefs`, líneas 221–248) sólo resuelve referencias *internas*
  (Proposición N → `#prop-N`, §N.M → `sec_map`). Un lector en §3 que lee
  "Reina Roja" no tiene ningún camino a meta-lab salvo la toolbar genérica.
- **Lab→paper: sólo al tope, nunca a la sección.** Los footers apuntan a
  `index.html` a secas (build_meta_lab.py:130, build_reglas_lab.py:139,
  build_continuacion_lab.py:154, build_campo_lab.py:115, build_ac_lab.py:138,
  build_ac_blando_lab.py:123) — pese a que `build_web.py` genera anclas
  estables por sección vía `slugify` (líneas 123–166; el link al glosario
  `index.html#apéndice-k-glosario-de-términos-externos` prueba que el patrón
  ya funciona). meta-lab debería aterrizar en `index.html#3-…`, no en el tope.
- **Enlaces laterales lab↔lab ad-hoc:** cada footer nombra 1–2 vecinos
  elegidos a mano (campo→ac-blando, meta→ac-lab, continuación→reglas…), sin
  criterio uniforme ni noción de "siguiente en la ruta".
- **Toolbar del paper abre 9 pestañas:** todos los `tb-link` llevan
  `target="_blank"` (build_web.py:424–433) — cada salto multiplica ventanas y
  rompe el botón atrás; el peor patrón para "volver de donde vine".
- **mapa-conceptual y tabla-periódica**: los nodos/celdas no enlazan a los
  labs que exhiben cada destino (el propio NETLOGO_MODELS_PLAN.md §2 ya pedía
  "cross-linkear cada celda demostrada al modelo que la exhibe" — nunca se hizo).

## 4. Ruta recomendada de lectura

La secuencia sigue el orden del paper (intuición antes de generalización, lo
concreto antes de lo epistémico):

1. **campo-lab** — qué es una conducta; el softmax como campo. (§2)
2. **meta-lab** — la primera libertad; sentir la no-identificabilidad. (§3)
3. **continuacion-lab** — la segunda libertad; absorción/preservación/amplificación. (§4.1–4.4)
4. **reglas-lab** — el resultado central: la Reina Roja de reglas. (§4.5)
5. **ac-lab** — el ejemplo concreto: Conway/Wolfram. (Ap. I/H)
6. **ac-blando-lab** — el puente: el AC como esquina `T=0` de la atención. (Ap. I)
7. **tabla-periodica** — el mapa de todos los casos y su estatus. (Ap. H)
8. **mapa-conceptual** — el grafo completo, ahora legible porque ya se jugó todo.
9. **coq** — para quien quiera ver las pruebas correr. (Ap. F)

El paper no es una parada de la ruta: es la **dimensión perpendicular** —
cada parada enlaza a su sección y cada sección a su parada (§3 y §5).

Cómo se muestra en la UI — las dos cosas, porque cumplen roles distintos:

- **Rail de progreso** (en la franja persistente): 9 puntos ①–⑨, el actual
  resaltado en rust, los visitados rellenos (localStorage), hover = nombre.
  Responde "¿dónde estoy?" sin ocupar espacio.
- **Affordance "siguiente"** explícita: además de la flecha del rail, un
  bloque al pie de cada lab (donde hoy vive el footer ad-hoc) con
  "**Siguiente en la ruta →** continuación: ¿podés seguir siendo vos?" — una
  frase de motivación, no sólo un nombre de archivo. El footer ad-hoc actual
  se reemplaza por: siguiente/anterior en ruta + link a *su* sección del paper
  + glosario. Nada más: tres links con criterio uniforme en vez de 2–3 a mano.

El lector orientado ignora la ruta y usa la grilla de la portada, la toolbar
del paper o el mapa conceptual — jump-anywhere queda intacto.

## 5. Especificación de "fluidez"

Qué significa "suave" para 9 HTML reales servidos por `file://`, sin router:

- **Chrome idéntico y en el mismo lugar.** La franja de navegación se inyecta
  con el mismo HTML/CSS exacto en las 8 páginas fun: misma altura, mismo
  orden de elementos, toggle de tema en la misma esquina. Si el chrome no
  salta entre páginas, una carga completa se percibe como cambio de pestaña.
  Las páginas ya son autocontenidas y pesan decenas de KB: la carga es
  instantánea; lo único que puede "parpadear" es el chrome — eliminarlo como
  variable es el 80% de la suavidad. (`<link rel="prefetch">` es poco fiable
  sobre `file://`; no se usa — no hace falta.)
- **Tema sin flash (FOUC).** El `data-theme` debe aplicarse con un `<script>`
  inline *antes* del CSS del body (leer `localStorage.getItem('libertad-theme')`
  en `<head>`), no al final del documento. Auditar los 8 builders: si alguno
  aplica el tema en el script del pie, un usuario en modo oscuro ve un flash
  crudo-claro en cada navegación — el asesino número uno de la sensación SPA.
- **Estado en localStorage, tres claves:**
  - `libertad-theme` — ya existe, sin cambios.
  - `libertad-visitado` — JSON `{"campo-lab": true, …}`; cada página se marca
    a sí misma al cargar. Alimenta los checks de la portada y los puntos del rail.
  - `libertad-ruta` — última posición en la ruta guiada; permite que la
    portada ofrezca "Continuar donde quedaste (④ reglas)" en visitas
    repetidas. Mismo patrón probado del tema: cero backend, funciona en
    `file://` (mismo origen para todos los archivos de la carpeta).
  - Degradación: si localStorage falla (algunos navegadores lo restringen en
    `file://`), todo sigue funcionando — sólo se pierden checks y "continuar".
- **Navegación en la misma pestaña.** Quitar `target="_blank"` de la toolbar
  del paper y de cualquier link interno: el botón atrás del navegador es el
  mejor "router" que un sitio estático tiene; hoy está anulado. `_blank`
  queda sólo para el PDF.
- **Anclas profundas bidireccionales.** Lab→paper aterriza en
  `index.html#<slug-de-sección>` (las anclas ya existen); paper→lab: chips
  "▶ probalo en el lab" bajo el heading de cada sección con lab (§2, §3,
  §4.1, §4.5, Ap. H, Ap. I) — generados por `build_web.py` desde el mapa
  único (§6), no escritos a mano en `paper.md` (el markdown queda limpio;
  registro del paper intacto: un chip discreto post-heading no es re-tipografía).
- **Mobile.** La franja colapsa a: logo-home + puntos de ruta comprimidos a
  "④/⑨" + flechas anterior/siguiente + toggle de tema. Sin hamburguesa ni
  drawer: con 9 destinos, la portada *es* el menú y está a un tap del logo.
  El bloque "siguiente en la ruta" del pie queda igual (los pulgares viven abajo).

## 6. Plan de implementación

Referencias de complejidad de la casa: **small** ≈ ac-lab.html;
**large** ≈ build_coq_web.py (integración de motor — nada de esto lo es).

| # | Ítem | Archivos | Tamaño |
|---|---|---|---|
| 1 | **`analysis/nav_map.py`** — fuente única de verdad: lista ordenada de la ruta (slug, título, frase-siguiente, sección del paper con su ancla slugificada, emoji/número). Consumido por todos los demás ítems; ninguna correspondencia concepto↔página vuelve a escribirse a mano en dos lugares. | nuevo | small |
| 2 | **Franja de navegación compartida** — `NAV_HTML(pos)`, `NAV_CSS`, `NAV_JS` en `analysis/lab_theme.py` (mismo patrón que `FONT_LINKS`/`CSS_THEME` ya compartidos): rail ①–⑨, flechas, logo→portada, marca `libertad-visitado`, tema sin FOUC. Inyectarla en los 6 `build_*_lab.py` + `build_mapa.py` + `build_tabla.py`. | lab_theme.py + 8 builders | medium (el snippet es small; el cableado ×8 y el test `tests/test_lab_theme.py` lo suben) |
| 3 | **`analysis/build_portada.py` → `artifacts/web/portada.html`** — hero + tres puertas + grilla de 9 tarjetas con ELI5 y checks; "continuar donde quedaste". Autocontenida, `file://`, sin canvas. | nuevo | small/medium |
| 4 | **Footers uniformes** — reemplazar el "Volver al…" ad-hoc de los 6 labs por el bloque generado desde nav_map: siguiente/anterior + ancla de sección del paper + glosario. | 6 build_*_lab.py | small |
| 5 | **Paper: chips paper→lab + toolbar** — en `build_web.py`: chips "▶ probalo en el lab" post-heading desde nav_map; "⌂ Portada" primero en la toolbar; quitar `target="_blank"` (líneas 424–433) salvo PDF. Sin tocar tipografía ni contenido de `paper.md`. | build_web.py | medium |
| 6 | **Cross-links mapa/tabla → labs** — cada celda demostrada de la tabla periódica y cada nodo del mapa con lab asociado enlaza al lab (deuda ya anotada en NETLOGO_MODELS_PLAN.md §2). | build_tabla.py, build_mapa.py | small |
| 7 | **Cableado y verificación** — `build_all.sh` suma build_portada; QA `file://` con browse: 0 links rotos, 0 errores de consola, FOUC-check en oscuro, mobile 375px. | build_all.sh, tests | small |

Orden: 1 → 2 → 3 → 5 → 4 → 6 → 7 (la fuente de verdad primero; la portada y
los chips son lo que el usuario ve; los footers y cross-links cierran el tejido).

Fuera de alcance, explícitamente: renombrar `index.html`; re-tipografiar el
paper; tocar `coq/` por dentro (sólo recibe una tarjeta en la portada, no el
rail — es UI de herramienta, DESIGN.md la excluye); cualquier SPA/router/JS
de transiciones (View Transitions API cross-document exige mismo-origen http
y navegadores recientes — no vale la pena para páginas que cargan en <50ms).

Fuentes externas consultadas: [explorabl.es](https://explorabl.es),
[Distill.pub guide](https://distill.pub/guide/), [3blue1brown.com](https://www.3blue1brown.com/).
